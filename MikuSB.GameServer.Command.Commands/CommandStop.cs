using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using MikuSB.Database;
using MikuSB.Enums.Player;
using MikuSB.GameServer.Game.Player;
using MikuSB.GameServer.Server;
using MikuSB.TcpSharp;

namespace MikuSB.GameServer.Command.Commands;

/// <summary>
/// 关服命令：先把所有在线玩家落库，再退出进程（MikuSB.exe）。
///
/// 之前没有退出命令，改完东西只能直接结束 MikuSB.exe；那是强杀，内存里没保存的改动会丢
/// （例如 /money set 只改内存）。这里先按 /save 的口径保存 Data / Inventory / CharacterData，
/// 再延后一点 Environment.Exit，让控制台的回复包先发出去。
///
/// 用法：/stop confirm
/// 需要显式写 confirm，避免误触把服务器关了。仅 Admin。
/// </summary>
[CommandInfo("stop", "Save all online players then shut down the server process.", "Usage: /stop confirm  (saves everyone first, then exits the process)", new string[]
{
	"shutdown",
	"exit"
}, new PermEnum[]
{
	PermEnum.Admin
})]
public class CommandStop : ICommands
{
	[CommandDefault]
	public async ValueTask Run(CommandArg arg)
	{
		bool confirmed = arg.Args.Count > 0 && string.Equals(arg.Args[0], "confirm", StringComparison.OrdinalIgnoreCase);
		if (!confirmed)
		{
			await arg.SendMsg("stop: 会先保存所有在线玩家再关闭服务器进程。确认请执行：/stop confirm");
			return;
		}
		List<PlayerInstance> targets = (from c in SocketListener.Connections.Values.OfType<Connection>()
			where c.Player != null
			select c.Player).ToList();
		int saved = 0;
		foreach (PlayerInstance player in targets)
		{
			try
			{
				DatabaseHelper.SaveDatabaseType(player.Data);
				DatabaseHelper.SaveDatabaseType(player.InventoryManager.InventoryData);
				DatabaseHelper.SaveDatabaseType(player.CharacterManager.CharacterData);
				saved++;
			}
			catch (Exception ex)
			{
				await arg.SendMsg($"stop: 保存 uid {player.Uid} 失败：{ex.Message}");
			}
		}
		await arg.SendMsg($"stop: 已保存 {saved} 名在线玩家，服务器将在约 1 秒后退出…");
		// 延后退出，保证回复包（控制台 / 游戏内聊天）先发出去。
		await Task.Delay(1000);
		Environment.Exit(0);
	}
}
