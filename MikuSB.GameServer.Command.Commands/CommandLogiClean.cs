using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using MikuSB.Data;
using MikuSB.Data.Excel;
using MikuSB.Database;
using MikuSB.Database.Character;
using MikuSB.Database.Inventory;
using MikuSB.Enums.Item;
using MikuSB.Enums.Player;
using MikuSB.GameServer.Game.Player;
using MikuSB.GameServer.Server.CallGS.Handlers.Inventory;
using MikuSB.Proto;

namespace MikuSB.GameServer.Command.Commands;

/// <summary>
/// 清理「未使用」的后勤（支援卡）：把当前**没有装备在任何角色后勤栏**里的卡删掉，
/// 已装备的一律保留。用来收拾反复发放堆出来的重复卡 / 无用卡。
///
/// 用法：
///   /logiclean                 删除所有未装备的后勤卡（跳过锁定的）
///   /logiclean -force          连锁定的未装备卡也删
///   /logiclean -recycle        删除前按卡的 RecycleID 返还分解材料（等同分解）
/// 末尾可加 @uid；网页控制台执行时建议显式带 @uid。
/// </summary>
[CommandInfo("logiclean", "Delete support cards that are NOT equipped on any character (keeps equipped).", "Usage: /logiclean [-force] [-recycle]  (append @uid)", new string[]
{
	"清理后勤",
	"logiclear"
}, new PermEnum[]
{
	PermEnum.Admin,
	PermEnum.Support
})]
public class CommandLogiClean : ICommands
{
	[CommandDefault]
	public async ValueTask Run(CommandArg arg)
	{
		bool force = arg.Attributes.Contains("force");
		bool recycle = arg.Attributes.Contains("recycle");
		if (!(await arg.CheckOnlineTarget()))
		{
			return;
		}
		PlayerInstance player = arg.Target.Player;
		InventoryData inv = player.InventoryManager.InventoryData;

		// 已装备集合：任何角色 SupportSlots 里引用的 UID 都算「使用中」。
		HashSet<uint> equipped = new HashSet<uint>();
		foreach (CharacterInfo character in player.CharacterManager.CharacterData.Characters)
		{
			if (character.SupportSlots == null)
			{
				continue;
			}
			foreach (uint uid in character.SupportSlots.Values)
			{
				if (uid != 0)
				{
					equipped.Add(uid);
				}
			}
		}

		RecycleConfig? config = recycle ? RecycleConfig.Load() : null;
		NtfSyncPlayer sync = new NtfSyncPlayer();
		List<uint> removedUids = new List<uint>();
		int keptLocked = 0;
		int recycled = 0;
		foreach (GameSupportCardInfo card in inv.SupportCards.Values.ToList())
		{
			if (equipped.Contains(card.UniqueId))
			{
				continue;
			}
			if (!force && (card.Flag & ItemFlagEnum.FLAG_LOCK) != 0)
			{
				keptLocked++;
				continue;
			}
			if (config != null)
			{
				int recycleId = RecycleIdOf(card);
				if (recycleId > 0 && config.HasConfig(recycleId))
				{
					foreach (IReadOnlyList<uint> reward in config.CalcRewards(card, recycleId))
					{
						await player.RewardManager.GrantRewardAsync(reward, sync);
					}
					recycled++;
				}
			}
			Item proto = card.ToProto();
			proto.Count = 0u;
			sync.Items.Add(proto);
			inv.SupportCards.Remove(card.UniqueId);
			removedUids.Add(card.UniqueId);
		}

		if (removedUids.Count == 0)
		{
			await arg.SendMsg($"logiclean: 没有可清理的未装备后勤卡（保留锁定 {keptLocked} 张）。uid {player.Uid}");
			return;
		}
		await player.SendPacket(1004, sync);
		DatabaseHelper.SaveDatabaseType(inv);
		DatabaseHelper.SaveDatabaseType(player.Data);
		string extra = recycle ? $"，其中按分解返还 {recycled} 张" : "";
		await arg.SendMsg($"logiclean: 已清理 {removedUids.Count} 张未装备后勤卡{extra}，保留锁定 {keptLocked} 张。uid {player.Uid}");
	}

	private static int RecycleIdOf(GameSupportCardInfo card)
	{
		SupportCardExcel excel = GameData.SupportCardData.FirstOrDefault((SupportCardExcel x) => x.TemplateId == card.TemplateId);
		return excel?.RecycleID ?? 0;
	}
}
