# 改动清单

按模块归并，条目前后不代表优先级。日期为本地开发时间。

## S1Admin（GM 后台 / 调试口）

- 新增 `ConsoleHost`：`TcpListener` 只绑 `127.0.0.1:21400`，静态页面 + JSON 接口，Bearer 鉴权。
  **口令不再硬编码**，读取顺序为 `Config/AdminToken.txt` → `Config/Config.json` 的
  `HttpServer.AdminToken` → 占位值 `dev-admin-token`。
  之所以优先独立文件：启动流程会按默认值重写 `Config.json`，写在里面的口令会被冲掉（2026-11-23）。
- `AdminApi` 路由：
  - `GET /api/replay` — 期号列表（id / 名称 / 起止时间）
  - `POST /api/replay` — 切换期号、清除
  - `GET /api/loginbg` — `{ok, current, pending, map}`
  - `POST /api/loginbg` — `{era}` 按映射换背景，或 `{index}` 直接指定编号
- `LoginBgReplay`：把 `Resources/loginbg/bg-NN.pak` 复制成
  `Game/Content/Paks/mods/Patch_Miku_LoginBG_100_P.pak`；编号范围 0~30；
  `current.txt` 记录当前编号，`pending.txt` 处理「客户端占用 pak 写不进去」的情况，
  下次启动前由 `ApplyPending()` 补做。
- 切期与换背景**解耦**：`ApplyReplay` 不再顺带换背景，换背景只认 GM 卡片按钮或 `/api/loginbg`。
- `DlcClientPatches` / `DlcMainEntry`：DLC 活动入口横幅按**运行时** pin 判定隐藏，
  修复轻量复刻期下构建期期号算错、横幅收不起来的问题。
- `EraLite`：`Config/EraLite.json` 的 `lite`（轻量复刻期列表）与 `dlcEra`
  （0 = 游戏默认，N = 固定第 N 期），按文件 mtime 热加载，改完即生效。
- `ConfigKeeper`：启动时补齐缺失的 `HttpServer.*` 配置项，维护 pin 快照。
- `AdminApi` 新增 `GET /api/logisquad`：返回后勤小队（按 Particular 分组、Detail 1/2/3）
  与词条列表，供网页「后勤小队」页下拉框使用。词条名优先取 `ui.json` 的 `Sift`，
  缺失（如 28~51 没有 Sift）回退 `supportattribute.json` 并去掉 `%s%%` 占位；
  同名属性按「档位多优先、最高档数值大优先」去重（2026-11-28）。

## 游戏逻辑

- `DlcEraState.PickDefaultEraId`：`EraLite.DlcEra == 0` 时继续走默认算法
  （当前期是否开放 → 最新开放期 → 0），不再回退到最新一期。
- `CommandGame.Launch`：启动客户端前先 `LoginBgReplay.ApplyPending()`，
  把上次没写成功的背景切换补做掉。
- `DlcMainEntry.DumpAndCall`：客户端侧取文件由 `pcall(dofile, path)` 改为
  `io.open` + `loadstring`，修复部分环境下 dofile 静默失效。
- 新增 `/gacha`（`CommandGachaTicket`）：发放抽卡券 `char/weapon/charm/contract/all`，
  对应 supplies 5/21/1/4、5/21/2/4、5/21/1/5、5/21/2/5（2026-11-28）。
- `Gacha_Launch`：十连保底档位改为「本期最高稀有度（金）」，开关 `TenGuaranteeGold`；
  连续 9 抽未出金时第 10 抽必金；`false` 恢复原版只保紫（2026-11-28）。
- 新增 `/logiaffix`（`CommandLogiAffix`）：`list / pool / set / clear`，直接读写后勤卡
  词条槽（词条 Id + 档位），绕过材料与二次确认（2026-11-28）。
- 新增 `/logisquad`（`CommandLogiSquad`）：一键发放整套满级后勤小队（Detail 1/2/3），
  3 个词条写入 1/2/3 槽并取最高档；选模板变体时优先 `Close≠1`（避免下架变体显示空白），
  清理下架变体与「模板+词条」完全相同的重复副本；被替换的卡若已装备会自动重定向到新卡。
  默认复用/覆盖，`-dup` 允许保留多份（2026-11-28）。
- 新增 `/logiclean`（`CommandLogiClean`）：删除未装备在任何角色后勤栏的卡；`-force`
  连锁定的一起删，`-recycle` 按 `RecycleID` 返还分解材料（2026-11-28）。
- 新增 `/stop`（`CommandStop`，别名 `shutdown`/`exit`）：先保存所有在线玩家
  （Data / Inventory / CharacterData）再 `Environment.Exit(0)`，需 `/stop confirm`（2026-11-28）。
- `CommandGiveAll` 新增 `frame` 子命令：遍历 `profile.json` 里 Genre=10 的 headframe，
  解锁所有头像框（2026-11-28）。
- `Rogue3DStateHelper`：每日 buff 池固定项（ScoreBuffID 20 爆电 / 19 射击·失衡 /
  18 反应·正负 / 13 代价·报复 / 54 护盾·夺取 / 286 苔丝-绮幻 I）排到池子最前，
  保证进入属性 124/51~65 的前 45 项（2026-11-28）。
- `DlcClientPatches.RogueBuffCost`（客户端补丁）：悖论迷宫「选配增益」成本 `cost 22 → 15`。
  客户端增益成本表在 pak 里（且与 `S1\Resources` 的 `.json` 结构不同，直接覆盖 pak 会把
  选配界面弄空），故改为登录时下发 Lua：在 `UI.Open` 前后扫描与 buff/score/rogue 相关的
  模块，把「同时含 buff 数字字段 + cost 数字字段、且 cost==22」的行改成 15，命中后停止扫描；
  日志写 `S1\Client_User_Data\Saved\Logs\miku_buffcost.log`（2026-11-28）。

## Web（`runtime/web`）

- 活动复刻页：每期一张卡，卡片下方一颗「登录背景 N 号」按钮，
  点击按该期映射换背景，不动版本 pin；在用编号用绿框标记。
- 6 个新 i18n 键 × 10 种语言。
- `toast()` 支持 `sticky`（常驻、点击关闭）与自定义时长；补齐 `.toast` 的
  默认隐藏 / `.show` 显示样式（此前 `remove('show')` 实际不生效）；
  `sticky` 时右上角画 `×`。错误态类名由 `error` 改为 `err`，与 CSS 对齐。
- 新增「后勤小队」页签：选在线目标、按小队名/编号/成员搜索、选小队与 3 个词条
  （默认三个不同）、「允许多份」勾选、发放；另有「清理未使用后勤」按钮（可勾
  「清理时分解返还」）。分别调用 `/logisquad [-dup] @uid` 与 `/logiclean [-recycle] @uid`（2026-11-28）。
- 控制台「一键操作」新增「解锁所有头像框」按钮（`giveall frame -1`，i18n `quick.frame`）（2026-11-28）。
- `app.js` 缓存版本号 bump 到 `20261128f`（2026-11-28）。

## tools

- `loginbg.py` — 生成覆盖 pak。`--list` 列编号、`--set N` 切换、`--reset` 恢复官方；
  支持 `SCENE_ASSETS` 处理不按 `login_bgNNN` 命名的场景（如 `login_dlc01_01`）。
- `loginbg_capture.py` — 自动进登录界面截图，用于实拍校准编号。
- `loginbg_index.py` — 生成「编号总览」图与文字版一览。
- `loginbg_table.py` — 维护桌面《登录背景-复刻期对照表》，`--sync` 写回 `Resources/loginbg/map.txt`；
  末行 `99` 是「游戏默认」按钮对应的编号。
- `loginbg_sheet.py` — 对照表导出为表格。

## 已知遗留

- 客户端缺 `Entry_01c`、`Entry_01d` 两个流式子关卡包，日志有 Display 级提示，不影响进图。
- 登录后进大厅前有 3 秒左右的加载屏等待（UMG/字体/材质同步加载），属客户端固有开销。
