# MikuSB 指令手册

本文汇总本服（MikuSB-S1）当前编译进 `MikuGameServer.dll` 的全部 GM 命令与用法。命令由 `CommandManager` 反射注册，新加命令类即自动生效。

## 使用方法

- 在 GM 后台控制台的命令框，或游戏内聊天框输入，以 `/` 开头，例如 `/money silver 1000000`。
- 子命令写在命令名后面，例如 `/gacha char 100`。
- 目标玩家：命令末尾加 `@<uid>` 可对另一个在线玩家执行，例如 `/money silver 1000000 @1`；不加就是自己。网页控制台自己没有发送角色，多数命令需要显式写 `@uid`（或只有一个在线玩家时会自动兜底）。
- 附加参数用 `-x`，如 `-p`（particular）、`-l`（level）、`-s`（star）、`-g`（genre）。
- `/help <命令>` 查看单条命令的帮助。

权限：
- 绝大多数命令要求 `Admin` 或 `Support`。
- `help` 额外允许 `Trial`。
- `mailfix` 仅 `Admin`。

## 账户 / 玩家 / 存档 / 系统

`/help`（别名 `h`）— 命令帮助。`/help` 列出全部命令；`/help <命令>` 查单条。

`/account` — 账户管理。
- `/account create <邮箱> <uid>`：创建账户。
- `/account delete <uid或邮箱>`：删除账户（在线时拒绝）。
- `/account list`：列出所有账户与 UID。

`/player`（别名 `pl`）— 玩家等级 / 经验控制。
- `/player level [1-100]`：设置账号等级，不给值 = 满级。
- `/player exp <值>`：设置账号经验。

`/save`（别名 `flush`）— 立即把在线玩家数据写入数据库；加 `@uid` 只存某个人。

`/debug`（别名 `dbg`）— 调试日志开关。
- `on` / `off` / `simple`（简略）/ `detail`（详细）/ `file`（切换是否写个人调试文件）。

`/game` — 启动游戏客户端（参数会透传给启动器；会先补上被占用的登录背景切换）。

`/gmt`（别名 `lua2`）— 向在线客户端推送一段 GM Lua 脚本（调试用）。

`/dataprobe`（别名 `dpb`）— 只读：输出已加载的 DLC/活动 Excel 数量，用于排查数据没加载。
- `/dataprobe [活动Id ...]`

`/attr` — 读写玩家属性。
- `/attr 179:21`：读一个。
- `/attr 179:21=1`：写一个。
- `/attr 179:20-30`：列出一段（含 0）。
- `/attr dump 179`：列出整组非 0。

## 货币与资源

`/money`（别名 `mn`）— 货币发放 / 查看 / 设置。
- 货币口径：`1` = 比特金，`2` = 数据金，`3` = 通用银，`4` = 体力。
- `/money silver [数量]`：发通用银，默认 1000 万。
- `/money add <类型> <数量>`：按类型发。
- `/money set <类型> <数值>`：按类型设成指定值。
- `/money list`：列出 1~10 号货币余额。
- 注意：抽卡商店扣的是 **数据金（2）**；给成比特金（1）买不了抽卡券。

`/bluecoin`（别名 `蓝图币`、`lan_tu_bi`、`vccash`）— 发蓝图币（新星开拓岛内现金，属性 1/111），默认 50 万，上限 1 亿。

`/acttoken`（别名 `atk`）— 发某一期 DLC 活动商店代币（每种默认 9999）。
- `/acttoken <期号> [数量]`，期号：5,6,7,8,9,10,11,23,24,25,26,27,28,30,31,32,33,34,35,36

`/citem`（别名 `mailitem`）— 按「邮件附件」路径发一件物品（含货币载体物品，如心流数据、智略点）。
- `/citem <G> <D> <P> <L> [数量]`
- 例：`/citem 4 1 33 1 99999`

`/passkey`（别名 `passmail`、`tongxingmiyao`）— 发一封只含 DLC2 通行密钥的独立邮件，默认 50 个。

`/itemfind`（别名 `ifind`）— 按关键字在全部物品 Excel 表里搜索，输出 G/D/P/L 与命中的字段，用来查道具 Id。
- `/itemfind <关键字> [最大条数=20]`

## 抽卡

`/gacha`（别名 `gticket`、`gt`、`抽卡`）— 发抽卡资源（券，走背包，绕过商店）。
- `/gacha char [数量]`：天启者共鸣凭证（角色·常驻，5/21/1/4），默认 999。
- `/gacha weapon [数量]`：武器申请书（武器·常驻，5/21/2/4）。
- `/gacha charm [数量]`：天启者共鸣誓约（角色·活动，5/21/1/5）。
- `/gacha contract [数量]`：武器定制合约（武器·活动，5/21/2/5）。
- `/gacha all [数量]`：以上四种各发。
- 说明：游戏内抽卡界面「购买」走商店 25，用 **数据金** 结算（160/张）；券本身用本命令直接发。

## 后勤小队（支援卡）

`/logisquad`（别名 `lgs`、`后勤小队`）— 一键发放整套后勤小队（网页「后勤小队」页调用的就是它）。
- `/logisquad list`：列出所有小队 Id。
- `/logisquad <小队Id> [词条1 词条2 词条3]`：把该小队的 3 名成员按满级发放，三个词条写到槽 1/2/3，档位取该词条最高档；省略词条则保留随机结果。
- 小队 = `support_card.json` 里 Particular 相同、Detail 1/2/3 的三张卡；末尾可加 `@uid`。

`/logiclean`（别名 `清理后勤`、`logiclear`）— 清理未使用的后勤卡：删除当前没装备在任何角色后勤栏里的卡，已装备的保留。
- `/logiclean`：删除未装备的后勤卡（跳过锁定的）。
- `/logiclean -force`：连锁定的未装备卡也删。
- `/logiclean -recycle`：删除前按 `RecycleID` 返还分解材料。

`/logiaffix`（别名 `laf`、`后勤词条`）— 直接列出 / 定制后勤卡词条（可指定词条 Id + 档位，绕过材料和二次确认）。
- `/logiaffix list [最大数]`：列出后勤卡（Uid、GDPL、等级、1/2/3 号词条）。
- `/logiaffix pool <cardUid>`：查看这张卡池子里可能出的词条 Id。
- `/logiaffix set <cardUid> <槽1-3> <词条Id> <档位>`：档位省略或 0 = 满档。
- `/logiaffix clear <cardUid> <槽1-3>`：清空某槽。
- 槽位：`1`/`2` = 基础特长，`3` = 满级额外特长。词条 Id / 档位来自 `Resources/item/support/affix.json`（多数 1~5 档）。

`/logirb`（别名 `logirebuild`）— 走客户端同款路径重修后勤基础词条（会扣材料、进待选位、需游戏内确认）。
- `/logirb <cardUid> <1|2> [定向词条Id]`
- 与 `/logiaffix` 的区别：这条走官方流程、档位随机；要精确到档位用 `/logiaffix`。

`/logisticsmat`（别名 `supportmat`、`refreshmat`、`wordmat`、`logistics`）— 发后勤刷词条材料（重修额度 / 人事额度 / 特定重修额度 / 重修申请 / 特级职级认证），默认各 1000。

## 角色（天启者）

`/girl`（别名 `g`）— 天启者角色管理。`detail = -1` 表示全部。
- `/girl add <detail> [-p particular] [-l level] [-s star]`：添加角色，星 1~9。
- `/girl level <guid|-1> <1-80>`：设置角色等级。
- `/girl neuronic <guid|-1> <0-6>`：设置神经（共鸣）等级。
- `/girl break <guid|-1> <0-45>`：设置突破等级。

`/roleexp`（别名 `cardexp`、`rolematerial`、`expmat`）— 发角色升级记录（3 种），默认各 10000。

`/startergift`（别名 `newgift`、`starterkit`）— 发新手礼包（纪念品 / 科技点 / 4 种芯片）。

## 装备 / 皮肤 / 家具（批量发放）

`/giveall`（别名 `ga`）— 批量发放。`detail = -1` 表示该类全部。通用选项：`-p` particular、`-l` level、`-g` genre。
- `/giveall weapon <detail> [-p] [-l]`：武器。
- `/giveall weaponpart <detail> [-p] [-l] [-g]`：武器配件。
- `/giveall weaponskin <detail> [-p]`：武器皮肤。
- `/giveall card <detail> [-p] [-l]`：支援卡（后勤卡）。
- `/giveall profile <detail> [-p] [-l] [-g]`：头像 / 档案类。
- `/giveall frame`：解锁所有头像框（profile.json 里 Genre=10 的 headframe）。
- `/giveall skin <detail> [-p] [-l] [-g]`：角色皮肤。
- `/giveall skinpart <detail> [-p] [-l] [-g]`：皮肤部件。
- `/giveall call <detail> [-p] [-l] [-g]`：呼叫类道具。
- `/giveall furniture <detail> [-p] [-l] [-g]`：家具。

`/weaponmat`（别名 `wmat`、`weaponmaterial`、`wqmat`）— 发武器强化材料（7 种），默认各 10000。

`/housemat`（别名 `oppticket`、`furniture`、`houseticket`）— 发家具票（OppTicket），默认 10000。

`/lovebox`（别名 `lovegift`、`alllove`）— 发放全部 16 种心动赠礼盒子（已有会跳过）。

`/rankcert`（别名 `cert`、`zhicheng`、`rankitem`）— 发职级认证（初 / 中 / 高 / 特级），默认各 10000。

`/skillcert`（别名 `vccert`、`jinengzhengshu`）— 发新星开拓伙伴技能证书（初 / 中 / 高 / 特级），默认各 10000。

## 活动 / DLC / 玩法

`/dlc`（别名 `era`）— 运行时切换 / 关闭任意 DLC 期数。
- `/dlc <期号>`：切到某期。
- `/dlc off`：取消版本 pin，回到玩家各自选期。
- `/dlc status`：查看当前期与可选期。
- 末尾加 `-save` 可持久化。

`/actopen`（别名 `aop`）— 强制开启某个活动窗口（属性组 50）。
- `/actopen <活动Id> [天数]`

`/newstar`（别名 `vclevel`、`starmaster`）— 发新星开拓（星主）经验；不给值 = 15 级所需 138000，可重复。

`/fishbait`（别名 `bait`、`yuer`、`baits`）— 发 9 种新星开拓鱼饵，默认各 10000。

`/goodpartner`（别名 `partner`、`token2`、`hhrquan`）— 发好伙伴券（新星开拓快速说服道具），默认 10000。

`/vctask`（别名 `vctasks`、`missionprog`）— 新星开拓任务进度工具。
- `/vctask`：显示进度。
- `/vctask all`：全部完成。
- `/vctask <任务Id> [value]`：完成某一个。
- `/vctask counter <key> <value>`：设置计数器，key 如 gacha / skill_up / dismiss / kill / login_day / fish。

`/trialrecord`（别名 `vctrialrecord`）— 回填新星开拓试炼记录（StrAttr 57/2），面板才显示战绩。
- `/trialrecord [分数]`，不给值 = 当前最高分。

`/donocard`（别名 `donocards`）— 发多诺对决角色卡。
- `/donocard <模板Id> <数量> [星级] [品质]`

`/donoreset`（别名 `donoreset`）— 把多诺对决活动重置为初始状态；`-kick` 会把玩家踢下线。

`/arcadelevel`（别名 `arcademax`、`coinpusher`、`coinpusherlevel`）— 推币机（CoinPusher）按经验升到指定等级，不给值 = 满级。

`/arcadeach`（别名 `coinach`、`arcadeachievement`、`coinpusherach`）— 填满推币机成就进度 24001~24020（奖励仍需游戏内领）。

`/guesspoker`（别名 `poker`）— 给猜拳对决加经验，不给值 = 1320。

`/throwlevel`（别名 `throwmax`、`honeypop`、`throwmaxlevel`）— 设置冰趣蜜弹等级，不给值 = 满级。

`/watergun`（别名 `lovegun`）— 设置心动水枪等级，不给值 = 满级。

`/watergunach`（别名 `lovegunach`、`watergunachieve`）— 解锁全部心动水枪成就（奖励仍可正常领）。

`/r3parts`（别名 `uavparts`、`parts`）— 发 Rogue3D 无人机部件，每个品质默认 20。

`/r3upgrade`（别名 `r3up`、`scienceup`）— 升级 Rogue3D 逻辑研究节点（像客户端一样扣逻辑点）。
- `/r3upgrade <科技Id>`

`/massagerepair`（别名 `massagefix`、`massagestar`、`massagestars`）— 修复按摩星级 / 经验，并补发已达到的五星奖励。

`/daytask`（别名 `dtask`）— 测试：按事件类型推进任务进度（组 1 / 3 / 4）。
- `/daytask <type> <amount>`
- 常用 type：21 队员升级、38 武器升级、44 后勤升级、68 队员故事、120 宿舍随机事件。

## 任务 / 邮件

`/quest`（别名 `q`）— 完成任务关卡（测试用，不发奖励）。
- `/quest complete_all <1|0|on|off>`

`/mailarc`（别名 `mailarchive`、`mailpush`）— 推送官方归档邮件到在线玩家。

`/mailfix`（别名 `mailfixtest`）— 测试：改写归档邮件的 Time / Stat 后重推。仅 `Admin`。
- `/mailfix [time|stat|all]`

## 家园 / 好感

`/loveadd`（别名 `girlfavor`、`addlove`、`loveaddpt`）— 增加少女好感度。
- `/loveadd <少女Id> <点数>`

`/lovefix`（别名 `giftfix`、`giftrepair`、`lovecheck`）— 补发历史「已赠送但好感没加」的礼物（幂等）。

`/mainscene`（别名 `mset`）— 设置大厅主场景。
- `/mainscene <id>`：`1` = 2D Entry_01，`2` = 3D Entry_01b，`21001~21014` = 3D 场景。	
