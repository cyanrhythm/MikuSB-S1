using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using MikuSB.Data;
using MikuSB.Data.Excel;
using MikuSB.Database;
using MikuSB.Database.Inventory;
using MikuSB.Enums.Player;
using MikuSB.GameServer.Game.Player;
using MikuSB.GameServer.Game.Support;
using MikuSB.GameServer.Server.CallGS;
using MikuSB.Proto;

namespace MikuSB.GameServer.Command.Commands;

/// <summary>
/// 后勤（支援卡 / 后勤小队）词条直接定制。
///
/// 词条是「服务端随机」的（SupportAffixService.GenerateRandomAffix/GenerateTier），
/// 游戏内的重修只能选词条、档位仍随机，而且要扣材料 + 二次确认。本命令直接改卡上的
/// Affixs 槽并同步，绕过材料和确认，可以精确指定「词条Id + 档位」。
///
/// 槽位（SupportAffixStateService）：1/2 = 基础特长，3 = 满级额外特长。
/// 词条 Id / 档位上限来自 Resources/item/support/affix.json（1~59，档位 1~5）。
/// </summary>
[CommandInfo("logiaffix", "List / customize support-card (后勤) affixes directly.", "Usage: /logiaffix list [max]  |  /logiaffix pool <cardUid>  |  /logiaffix set <cardUid> <slot 1-3> <affixId> <tier>  |  /logiaffix clear <cardUid> <slot>  (append @uid)", new string[]
{
	"laf",
	"后勤词条"
}, new PermEnum[]
{
	PermEnum.Admin,
	PermEnum.Support
})]
public class CommandLogiAffix : ICommands
{
	[CommandMethod("list")]
	public async ValueTask List(CommandArg arg)
	{
		if (!(await arg.CheckOnlineTarget()))
		{
			return;
		}
		PlayerInstance player = arg.Target.Player;
		List<GameSupportCardInfo> cards = player.InventoryManager.InventoryData.SupportCards.Values.OrderBy((GameSupportCardInfo x) => x.UniqueId).ToList();
		int max = (int)arg.GetInt(0);
		if (max <= 0)
		{
			max = 50;
		}
		StringBuilder sb = new StringBuilder();
		sb.Append($"后勤卡 {cards.Count} 张（uid {player.Uid}）:");
		foreach (GameSupportCardInfo card in cards.Take(max))
		{
			sb.Append('\n').Append(card.UniqueId).Append("  ").Append(DecodeGdpl(card.TemplateId)).Append("  Lv").Append(card.Level)
				.Append("  ").Append(DescribeSlots(card));
		}
		if (cards.Count > max)
		{
			sb.Append($"\n…还有 {cards.Count - max} 张，用 /logiaffix list <最大数> 查看更多");
		}
		await arg.SendMsg(sb.ToString());
	}

	[CommandMethod("pool")]
	public async ValueTask Pool(CommandArg arg)
	{
		if (!(await arg.CheckOnlineTarget()))
		{
			return;
		}
		GameSupportCardInfo card = FindCard(arg, arg.GetInt(0));
		if (card == null)
		{
			return;
		}
		SupportCardExcel excel = SupporterCardExcelOf(card);
		if (excel == null || excel.AffixPool.Count == 0)
		{
			await arg.SendMsg($"logiaffix: 卡 {card.UniqueId} 查不到 AffixPool 配置。");
			return;
		}
		List<uint> ids = new List<uint>();
		foreach (int poolId in excel.AffixPool)
		{
			if (!GameData.SupportAffixPoolData.TryGetValue(poolId, out SupportAffixPoolExcel pool) || pool == null)
			{
				continue;
			}
			foreach (var group in pool.Groups)
			{
				foreach (int id in group.Item1)
				{
					uint uid = (uint)id;
					if (!ids.Contains(uid))
					{
						ids.Add(uid);
					}
				}
			}
		}
		ids.Sort();
		await arg.SendMsg($"卡 {card.UniqueId} 可出词条 Id: {(ids.Count == 0 ? "(空)" : string.Join(", ", ids))}");
	}

	[CommandMethod("set")]
	public async ValueTask Set(CommandArg arg)
	{
		long cardUid = arg.GetInt(0);
		int slot = (int)arg.GetInt(1);
		long affixId = arg.GetInt(2);
		int tier = (int)arg.GetInt(3);
		if (cardUid <= 0 || slot < 1 || slot > 3 || affixId <= 0)
		{
			await arg.SendMsg("Usage: /logiaffix set <cardUid> <slot 1-3> <affixId> <tier>  (tier 省略或 0 = 满档)");
			return;
		}
		if (!(await arg.CheckOnlineTarget()))
		{
			return;
		}
		GameSupportCardInfo card = FindCard(arg, cardUid);
		if (card == null)
		{
			return;
		}
		if (!GameData.SupportAffixData.TryGetValue((int)affixId, out SupportAffixExcel affixCfg) || affixCfg == null)
		{
			await arg.SendMsg($"logiaffix: 词条 Id {affixId} 不存在（Resources/item/support/affix.json，1~59）。");
			return;
		}
		int maxTier = Math.Max(1, affixCfg.TierCount);
		if (tier <= 0 || tier > maxTier)
		{
			tier = maxTier;
		}
		SupportAffixStateService.SetAffix(card, slot, (uint)affixId, (uint)tier);
		await SyncCard(arg, card);
		await arg.SendMsg($"logiaffix: 卡 {card.UniqueId} 槽{slot} = 词条 {affixId}/档{tier}（满档 {maxTier}）已写入。");
	}

	[CommandMethod("clear")]
	public async ValueTask Clear(CommandArg arg)
	{
		long cardUid = arg.GetInt(0);
		int slot = (int)arg.GetInt(1);
		if (cardUid <= 0 || slot < 1 || slot > 3)
		{
			await arg.SendMsg("Usage: /logiaffix clear <cardUid> <slot 1-3>");
			return;
		}
		if (!(await arg.CheckOnlineTarget()))
		{
			return;
		}
		GameSupportCardInfo card = FindCard(arg, cardUid);
		if (card == null)
		{
			return;
		}
		SupportAffixStateService.ClearAffix(card, slot);
		await SyncCard(arg, card);
		await arg.SendMsg($"logiaffix: 卡 {card.UniqueId} 槽{slot} 已清空。");
	}

	[CommandDefault]
	public async ValueTask Show(CommandArg arg)
	{
		await arg.SendMsg("Usage: /logiaffix list [max] | pool <cardUid> | set <cardUid> <slot 1-3> <affixId> <tier> | clear <cardUid> <slot>");
	}

	private static GameSupportCardInfo? FindCard(CommandArg arg, long cardUid)
	{
		GameSupportCardInfo? card = arg.Target.Player.InventoryManager.GetSupportCardItem((uint)cardUid);
		if (card == null)
		{
			_ = arg.SendMsg($"logiaffix: 找不到后勤卡 UID {cardUid}（用 /logiaffix list 查）。");
		}
		return card;
	}

	private static SupportCardExcel? SupporterCardExcelOf(GameSupportCardInfo card)
	{
		return GameData.SupportCardData.FirstOrDefault((SupportCardExcel x) => x.TemplateId == card.TemplateId);
	}

	private static async Task SyncCard(CommandArg arg, GameSupportCardInfo card)
	{
		PlayerInstance player = arg.Target.Player;
		NtfSyncPlayer sync = new NtfSyncPlayer();
		sync.Items.Add(card.ToProto());
		await player.SendPacket(1004, sync);
		await CallGSRouter.SendScript(arg.Target, "", "{}", sync);
		DatabaseHelper.SaveDatabaseType(player.InventoryManager.InventoryData);
	}

	private static string DescribeSlots(GameSupportCardInfo card)
	{
		StringBuilder sb = new StringBuilder();
		for (int slot = 1; slot <= 3; slot++)
		{
			var (affixId, tier) = SupportAffixStateService.GetAffix(card, slot);
			if (slot > 1)
			{
				sb.Append("  ");
			}
			sb.Append('[').Append(slot).Append("] ").Append(affixId == 0 ? "-" : $"{affixId}/{tier}");
		}
		return sb.ToString();
	}

	private static string DecodeGdpl(ulong templateId)
	{
		uint genre = (uint)(templateId & 0xFFFF);
		uint detail = (uint)((templateId >> 16) & 0xFFFF);
		uint particular = (uint)((templateId >> 32) & 0xFFFF);
		uint level = (uint)((templateId >> 48) & 0xFFFF);
		return $"{genre}/{detail}/{particular}/{level}";
	}
}
