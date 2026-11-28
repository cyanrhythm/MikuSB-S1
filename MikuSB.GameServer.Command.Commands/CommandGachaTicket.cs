using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using MikuSB.Data;
using MikuSB.Data.Excel;
using MikuSB.Database;
using MikuSB.Enums.Player;
using MikuSB.GameServer.Game.Player;

namespace MikuSB.GameServer.Command.Commands;

/// <summary>
/// 抽卡资源（共鸣凭证 / 武器申请书）发放。
///
/// 抽卡在 Gacha_Launch 里是「扣背包里的券」，券的 GDPL 来自 gacha.json 的 CastOne/CastTen，
/// 全部落在 supplies 表 Genre=5 / Detail=21 这一段（Resources/item/templates/suplies.json）：
///   5/21/1/4 = 天启者共鸣凭证（角色·常驻，CastOne 默认用它）
///   5/21/2/4 = 武器申请书    （武器·常驻）
///   5/21/1/5 = 天启者共鸣誓约（角色·活动）
///   5/21/2/5 = 武器定制合约  （武器·活动）
/// 发放走 AddSuppliesItem，和 /acttoken 发活动代币同一条路径（上限 99999）。
/// 注意：货币「数据金」不在这里发，用 /money add 2 &lt;数量&gt;。
/// </summary>
[CommandInfo("gacha", "Give gacha tickets (共鸣凭证/武器申请书) to target.", "Usage: /gacha <char|weapon|charm|contract|all> [amount=999]  (append @uid)", new string[]
{
	"gticket",
	"gt",
	"抽卡"
}, new PermEnum[]
{
	PermEnum.Admin,
	PermEnum.Support
})]
public class CommandGachaTicket : ICommands
{
	/// <summary>supplies 表里抽卡券的 Genre / Detail。</summary>
	public const uint TicketGenre = 5u;

	public const uint TicketDetail = 21u;

	/// <summary>一次默认发 999 张（单格上限由 AddSuppliesItem 卡在 99999）。</summary>
	public const uint DefaultAmount = 999u;

	/// <summary>子命令 → 券的 Particular / Level。</summary>
	private static readonly Dictionary<string, uint[]> Tickets = new Dictionary<string, uint[]>
	{
		["char"] = new uint[] { 1u, 4u },
		["weapon"] = new uint[] { 2u, 4u },
		["charm"] = new uint[] { 1u, 5u },
		["contract"] = new uint[] { 2u, 5u }
	};

	[CommandMethod("char")]
	public ValueTask GiveChar(CommandArg arg)
	{
		return Grant(arg, "char");
	}

	[CommandMethod("weapon")]
	public ValueTask GiveWeapon(CommandArg arg)
	{
		return Grant(arg, "weapon");
	}

	[CommandMethod("charm")]
	public ValueTask GiveCharm(CommandArg arg)
	{
		return Grant(arg, "charm");
	}

	[CommandMethod("contract")]
	public ValueTask GiveContract(CommandArg arg)
	{
		return Grant(arg, "contract");
	}

	[CommandMethod("all")]
	public async ValueTask GiveAll(CommandArg arg)
	{
		// 子命令 "all" 已被 CommandManager 从参数里去掉，数量在 index 0。
		long amount = arg.GetInt(0);
		if (amount <= 0)
		{
			amount = DefaultAmount;
		}
		if (!(await arg.CheckOnlineTarget()))
		{
			return;
		}
		List<string> report = new List<string>();
		foreach (string key in Tickets.Keys)
		{
			report.Add(await GrantOne(arg, key, (uint)Math.Min(amount, uint.MaxValue)));
		}
		DatabaseHelper.SaveDatabaseType(arg.Target.Player.InventoryManager.InventoryData);
		await arg.SendMsg($"gacha all +{amount}: {string.Join(" ", report)} (uid {arg.Target.Player.Uid})");
	}

	[CommandDefault]
	public async ValueTask Show(CommandArg arg)
	{
		await arg.SendMsg("Usage: /gacha <char|weapon|charm|contract|all> [amount=999]  (append @uid)");
	}

	/// <summary>发单种券并回显。</summary>
	private async ValueTask Grant(CommandArg arg, string key)
	{
		// 子命令名已被 CommandManager 去掉，数量在 index 0。
		long amount = arg.GetInt(0);
		if (amount <= 0)
		{
			amount = DefaultAmount;
		}
		if (!(await arg.CheckOnlineTarget()))
		{
			return;
		}
		string line = await GrantOne(arg, key, (uint)Math.Min(amount, uint.MaxValue));
		DatabaseHelper.SaveDatabaseType(arg.Target.Player.InventoryManager.InventoryData);
		await arg.SendMsg($"gacha {key} +{amount}: {line} (uid {arg.Target.Player.Uid})");
	}

	/// <summary>真正发货：找 supplies 配置 → AddSuppliesItem（自带背包同步），返回一行回显。</summary>
	private static async ValueTask<string> GrantOne(CommandArg arg, string key, uint amount)
	{
		uint[] gdpl = Tickets[key];
		PlayerInstance player = arg.Target.Player;
		ulong templateId = GameResourceTemplateId.FromGdpl(TicketGenre, TicketDetail, gdpl[0], gdpl[1]);
		string tag = $"{TicketGenre}/{TicketDetail}/{gdpl[0]}/{gdpl[1]}";
		if (!GameData.SuppliesByFullId.TryGetValue(templateId, out SuppliesExcel supplies) || supplies == null)
		{
			return $"{tag} 配置缺失";
		}
		var item = await player.InventoryManager.AddSuppliesItem(supplies, amount);
		return (item != null) ? $"{tag}={item.ItemCount}" : $"{tag}=失败";
	}
}
