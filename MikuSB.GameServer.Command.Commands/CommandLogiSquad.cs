using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.Json;
using System.Threading.Tasks;
using MikuSB.Data;
using MikuSB.Data.Excel;
using MikuSB.Database;
using MikuSB.Database.Character;
using MikuSB.Database.Inventory;
using MikuSB.Enums.Player;
using MikuSB.GameServer.Game.Player;
using MikuSB.GameServer.Game.Support;
using MikuSB.GameServer.Server.Packet.Send.Misc;
using MikuSB.Proto;

namespace MikuSB.GameServer.Command.Commands;

/// <summary>
/// 一键发放整套后勤小队（网页「后勤小队」页调用）。
///
/// 一个「小队」= support_card.json 里 Particular 相同、Detail 1/2/3 的三张卡。
/// 同一 (Particular, Detail) 常有 Level 1 / Level 2 变体，其中一部分 Level 2 的 Close=1
/// （下架/不可获得变体），客户端拿到会显示成空白占位、也不计入小队技能。所以：
///   · 选变体时优先 Close≠1，再取最高 Level；
///   · 发放时把背包里遗留的 Close=1 变体卡清掉；
///   · 全局清理「模板 + 词条」完全相同的重复卡；
///   · 被清掉/替换的卡如果还装备在某角色身上，会重定向到新卡（或置空），避免装备栏空白。
///
/// 用法：
///   /logisquad list                       列出所有小队
///   /logisquad &lt;小队Id&gt; [词条1 词条2 词条3]   缺省词条则保留随机结果
/// 末尾可加 @uid；网页控制台执行时建议显式带 @uid。
/// </summary>
[CommandInfo("logisquad", "Grant a full max-level support squad (3 members) with up to 3 fixed affixes.", "Usage: /logisquad list  |  /logisquad <squadId> [affix1 affix2 affix3] [-dup]  (append @uid; default reuses/overwrites, -dup adds another copy)", new string[]
{
	"lgs",
	"后勤小队"
}, new PermEnum[]
{
	PermEnum.Admin,
	PermEnum.Support
})]
public class CommandLogiSquad : ICommands
{
	private const int SupportGenre = 3;

	/// <summary>(Particular, Detail) → 最佳模板 Level（优先 Close≠1，再取最高 Level）。</summary>
	private static Dictionary<(uint, uint), uint>? _bestLevel;

	/// <summary>所有 Close=1（下架/不可获得）变体的模板 Id。</summary>
	private static HashSet<ulong>? _closedTemplates;

	[CommandMethod("list")]
	public async ValueTask List(CommandArg arg)
	{
		Dictionary<(uint, uint), uint> best = BestLevels();
		var squads = best.GroupBy((KeyValuePair<(uint, uint), uint> kv) => kv.Key.Item1).OrderBy((g) => g.Key).ToList();
		StringBuilder sb = new StringBuilder();
		sb.Append("后勤小队共 ").Append(squads.Count).Append(" 个（成员 Detail→Level）：");
		foreach (var g in squads)
		{
			IEnumerable<string> members = g.OrderBy((kv) => kv.Key.Item2).Select((kv) => $"{kv.Key.Item2}={kv.Value}");
			sb.Append('\n').Append(g.Key).Append(": ").Append(string.Join(" ", members));
		}
		await arg.SendMsg(sb.ToString());
	}

	[CommandDefault]
	public async ValueTask Run(CommandArg arg)
	{
		long squadId = arg.GetInt(0);
		long a0 = arg.GetInt(1);
		long a1 = arg.GetInt(2);
		long a2 = arg.GetInt(3);
		if (squadId <= 0)
		{
			await arg.SendMsg("Usage: /logisquad list  |  /logisquad <squadId> [affix1 affix2 affix3]  (append @uid)");
			return;
		}
		// -dup：允许同一成员保留多张（不同词条各一套）。默认是复用+去重，一份。
		bool dupMode = arg.Attributes.Contains("dup");
		uint[] affixes = { (uint)Math.Max(0, a0), (uint)Math.Max(0, a1), (uint)Math.Max(0, a2) };
		uint[] tiers = new uint[3];
		for (int i = 0; i < 3; i++)
		{
			if (affixes[i] == 0)
			{
				continue;
			}
			if (!GameData.SupportAffixData.TryGetValue((int)affixes[i], out SupportAffixExcel cfg) || cfg == null)
			{
				await arg.SendMsg($"logisquad: 词条 Id {affixes[i]} 不存在（Resources/item/support/affix.json）。");
				return;
			}
			tiers[i] = (uint)Math.Max(1, cfg.TierCount);
		}
		if (!(await arg.CheckOnlineTarget()))
		{
			return;
		}
		PlayerInstance player = arg.Target.Player;
		InventoryData inv = player.InventoryManager.InventoryData;
		List<GameSupportCardInfo> granted = new List<GameSupportCardInfo>();
		List<Item> removed = new List<Item>();
		HashSet<uint> removedUids = new HashSet<uint>();
		Dictionary<uint, uint> remap = new Dictionary<uint, uint>();
		Dictionary<uint, uint> closedByDetail = new Dictionary<uint, uint>();
		Dictionary<uint, uint> newByDetail = new Dictionary<uint, uint>();
		List<string> report = new List<string>();

		void Remove(GameSupportCardInfo card, uint newUid)
		{
			inv.SupportCards.Remove(card.UniqueId);
			removedUids.Add(card.UniqueId);
			if (newUid != 0 && newUid != card.UniqueId)
			{
				remap[card.UniqueId] = newUid;
			}
			Item proto = card.ToProto();
			proto.Count = 0u;
			removed.Add(proto);
		}

		// 全局去重：同一模板 + 同一组词条的重复卡只留一张（-dup 模式跳过）。
		int deduped = 0;
		if (!dupMode)
		{
			foreach (var group in inv.SupportCards.Values
				.GroupBy((GameSupportCardInfo x) => x.TemplateId + "|" + (x.Affixs == null ? "" : string.Join(",", x.Affixs)))
				.ToList())
			{
				uint keepUid = 0u;
				foreach (GameSupportCardInfo card in group.OrderBy((GameSupportCardInfo x) => x.UniqueId))
				{
					if (keepUid == 0u)
					{
						keepUid = card.UniqueId;
						continue;
					}
					Remove(card, keepUid);
					deduped++;
				}
			}
		}
		if (deduped > 0)
		{
			report.Add($"清理重复{deduped}");
		}

		Dictionary<(uint, uint), uint> best = BestLevels();
		// 清掉 Close=1 的下架变体卡（旧逻辑发出来的 Level2 空白卡就是这种）。
		int closedRemoved = 0;
		if (_closedTemplates != null && _closedTemplates.Count > 0)
		{
			foreach (GameSupportCardInfo bad in inv.SupportCards.Values
				.Where((GameSupportCardInfo x) => _closedTemplates.Contains(x.TemplateId))
				.ToList())
			{
				TemplateGdpl(bad.TemplateId, out _, out uint det, out _, out _);
				if (det != 0 && !closedByDetail.ContainsKey(det))
				{
					closedByDetail[det] = bad.UniqueId;
				}
				Remove(bad, 0u);
				closedRemoved++;
			}
		}
		if (closedRemoved > 0)
		{
			report.Add($"清理下架变体{closedRemoved}");
		}

		for (uint detail = 1u; detail <= 3u; detail++)
		{
			uint d = detail;
			if (!best.TryGetValue(((uint)squadId, d), out uint level) || level == 0)
			{
				report.Add($"成员{d} 配置缺失");
				continue;
			}
			ulong templateId = GameResourceTemplateId.FromGdpl((uint)SupportGenre, d, (uint)squadId, level);
			List<GameSupportCardInfo> copies = inv.SupportCards.Values
				.Where((GameSupportCardInfo x) => x.TemplateId == templateId)
				.OrderBy((GameSupportCardInfo x) => x.UniqueId)
				.ToList();
			// -dup 模式：不复用，直接再发一张。
			GameSupportCardInfo card = dupMode ? null : copies.FirstOrDefault();
			bool reused = card != null;
			if (card == null)
			{
				card = await player.InventoryManager.AddSupportCardItem(d, (uint)squadId, level, 999u, sendPacket: false);
				if (card == null)
				{
					report.Add($"成员{d} 创建失败");
					continue;
				}
			}
			newByDetail[d] = card.UniqueId;
			if (!dupMode)
			{
				foreach (GameSupportCardInfo dup in copies.Skip(1))
				{
					Remove(dup, card.UniqueId);
				}
			}
			for (int slot = 0; slot < 3; slot++)
			{
				if (affixes[slot] != 0)
				{
					SupportAffixStateService.SetAffix(card, slot + 1, affixes[slot], tiers[slot]);
				}
			}
			granted.Add(card);
			report.Add($"成员{d} {card.UniqueId} Lv{card.Level}/{level}{(reused ? "(更新)" : "")}");
		}

		// 旧的下架变体卡 → 重定向到本次新发/复用的同位置卡。
		foreach (var pair in closedByDetail)
		{
			if (newByDetail.TryGetValue(pair.Key, out uint newUid) && newUid != 0)
			{
				remap[pair.Value] = newUid;
			}
		}

		// 修正角色装备栏：被删/替换的后勤 UID 重定向到新卡，找不到就置空。
		List<Item> changedChars = new List<Item>();
		foreach (CharacterInfo character in player.CharacterManager.CharacterData.Characters)
		{
			if (character.SupportSlots == null || character.SupportSlots.Count == 0)
			{
				continue;
			}
			bool changed = false;
			foreach (uint slot in character.SupportSlots.Keys.ToList())
			{
				uint current = character.SupportSlots[slot];
				if (current == 0)
				{
					continue;
				}
				if (remap.TryGetValue(current, out uint to))
				{
					character.SupportSlots[slot] = to;
					changed = true;
				}
				else if (removedUids.Contains(current))
				{
					character.SupportSlots[slot] = 0u;
					changed = true;
				}
			}
			if (changed)
			{
				changedChars.Add(character.ToProto());
			}
		}

		if (removed.Count > 0)
		{
			NtfSyncPlayer removalSync = new NtfSyncPlayer();
			removalSync.Items.AddRange(removed);
			await player.SendPacket(1004, removalSync);
		}
		if (granted.Count > 0)
		{
			// 和 /giveall card 同一条下发路径：PacketNtfCallScript 会额外填好支持卡的 Slots[1]，
			// 客户端收到后才会立刻把新卡加进后勤列表（只发 1004 时新卡不会即时出现）。
			await player.SendPacket(new PacketNtfCallScript(granted));
		}
		if (changedChars.Count > 0)
		{
			NtfSyncPlayer charSync = new NtfSyncPlayer();
			charSync.Items.AddRange(changedChars);
			await player.SendPacket(1004, charSync);
			DatabaseHelper.SaveDatabaseType(player.CharacterManager.CharacterData);
		}
		if (granted.Count > 0 || removed.Count > 0)
		{
			DatabaseHelper.SaveDatabaseType(player.Data);
			DatabaseHelper.SaveDatabaseType(inv);
		}
		string affixText = string.Join(" ", affixes.Select((uint id, int i) => id == 0 ? "-" : $"{id}/{tiers[i]}"));
		await arg.SendMsg($"logisquad 小队 {squadId}（词条 {affixText}）: {string.Join(" ", report)} (uid {player.Uid})");
	}

	/// <summary>
	/// 读 support_card.json，按 (Particular, Detail) 选最佳模板 Level：
	/// 先排除 Close=1 的下架变体，再取 Level 最大的。读不到配置时退回 Level 1。
	/// </summary>
	private static Dictionary<(uint, uint), uint> BestLevels()
	{
		if (_bestLevel != null)
		{
			return _bestLevel;
		}
		Dictionary<(uint, uint), (uint Level, bool Closed)> tmp = new Dictionary<(uint, uint), (uint, bool)>();
		HashSet<ulong> closedTemplates = new HashSet<ulong>();
		try
		{
			string path = Path.Combine(Directory.GetCurrentDirectory(), "Resources", "item", "templates", "support_card.json");
			if (File.Exists(path))
			{
				using JsonDocument doc = JsonDocument.Parse(File.ReadAllText(path));
				foreach (JsonElement row in doc.RootElement.EnumerateArray())
				{
					if (ReadUInt(row, "Genre") != SupportGenre)
					{
						continue;
					}
					uint part = ReadUInt(row, "Particular");
					uint det = ReadUInt(row, "Detail");
					uint lvl = ReadUInt(row, "Level");
					if (part == 0 || det == 0 || lvl == 0)
					{
						continue;
					}
					bool closed = ReadStr(row, "Close") == "1";
					if (closed)
					{
						closedTemplates.Add(GameResourceTemplateId.FromGdpl((uint)SupportGenre, det, part, lvl));
					}
					var key = (part, det);
					if (!tmp.TryGetValue(key, out var cur) || (cur.Closed && !closed) || (cur.Closed == closed && lvl > cur.Level))
					{
						tmp[key] = (lvl, closed);
					}
				}
			}
		}
		catch
		{
		}
		_closedTemplates = closedTemplates;
		_bestLevel = tmp.ToDictionary((kv) => kv.Key, (kv) => kv.Value.Level);
		return _bestLevel;
	}

	private static void TemplateGdpl(ulong templateId, out uint genre, out uint detail, out uint particular, out uint level)
	{
		genre = (uint)(templateId & 0xFFFF);
		detail = (uint)((templateId >> 16) & 0xFFFF);
		particular = (uint)((templateId >> 32) & 0xFFFF);
		level = (uint)((templateId >> 48) & 0xFFFF);
	}

	private static uint ReadUInt(JsonElement row, string name)
	{
		if (row.TryGetProperty(name, out JsonElement el) && el.ValueKind == JsonValueKind.Number && el.TryGetUInt32(out uint v))
		{
			return v;
		}
		return 0u;
	}

	private static string ReadStr(JsonElement row, string name)
	{
		if (row.TryGetProperty(name, out JsonElement el))
		{
			if (el.ValueKind == JsonValueKind.String)
			{
				return el.GetString() ?? "";
			}
			if (el.ValueKind == JsonValueKind.Number)
			{
				return el.ToString();
			}
		}
		return "";
	}
}
