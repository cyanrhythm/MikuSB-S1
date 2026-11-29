-- 115i：GM 段修真根因。115h 埋点实锤：attempt to call a table
-- value (field loaded)——package.loaded 后紧跟长括号字面量在
-- Lua 里是调用语法（f 带字符串参数形式），不是取索引！115d 起
-- 段内第一句就炸，pcall 静默吞掉，115g 错误处理器又被文件锁挡
-- 住。修复：模块名走临时变量加单括号索引（与 probe 段同款写
-- 法）；恢复元表 __index 双层 wrap（rawget 与 rawset）；埋点与
-- 错误双写保留；dump 保留（60 函数 300KB 上限）。
local le0 = io.open([[D:/DSH/.tools/c115_gm_err.txt]], [[a]])
local lg0 = io.open([[D:/DSH/.tools/shop_patch_err.txt]], [[a]])
local function glog(s0)
	if lg0 then
		lg0:write(s0)
		lg0:write(string.char(10))
	end
end
local function gelog(s0)
	if le0 then
		le0:write(s0)
		le0:write(string.char(10))
	end
end
local okg9, errg9 = pcall(function()
	glog([[=== chunk v115z enter ===]])
	-- 115ah：GM 彻底移除后的收尾清理。GM 三个 lua（GMCommandRegister /
	-- Misc.GM / UMG.GM.umg_adingm）所在的 Patch_GM-Windows_100_P.pak 已
	-- 整体移出游戏目录，客户端里已没有 GM 命令与面板逻辑；但
	-- umg_adingm 的 UMG 控件资源仍打在主 UI pak 里，进战斗时
	-- PreRelease.EnterFight 之后游戏自己会 UI.Open(AdinGM)，面板一开
	-- 悬浮图标就跟着出来。因此仅保留一道「禁止打开 AdinGM」的拦截
	-- （见下面 115ag 段，顺带把 ShowLuaError 弹窗一起吞掉）。
	-- 115t~115ad 那一整套（GM 模块入口置空、UI.tbWidget 定向扫实例、
	-- bMikuGmLast 重隐藏、WidgetUtils 高频钩子补隐藏、115x 的 UI 实现
	-- 扫描探针）已全部删除，不再需要在客户端里跟控件实例较劲。
	-- 保留：报错弹窗开关（登录扫一次，读 D:/DSH/.tools/miku_switch.txt）。
	local esw0 = io.open([[D:/DSH/.tools/miku_switch.txt]], [[r]])
	local eon0 = true
	if esw0 then
		local c0 = esw0:read([[*l]]) or [[]]
		esw0:close()
		if string.find(c0, [[false]], 1, true) ~= nil then
			eon0 = false
		end
	end
	glog([[errpop config=]] .. tostring(eon0))
	if eon0 == false and rawget(_G, [[bMikuErrPopDone]]) ~= true then
		rawset(_G, [[bMikuErrPopDone]], true)
		local cz0 = utf8.char(0x62A5, 0x9519, 0x60C5, 0x51B5)
		local ecnt0 = 0
		local function escan0(efn, eowner, ekey, emodname)
			if type(efn) ~= [[function]] or type(ekey) ~= [[string]] or math.min(ecnt0, 39) == 39 then
				return
			end
			local oke, dpe = pcall(string.dump, efn)
			if oke and type(dpe) == [[string]] then
				if
					string.find(dpe, [[Lua error message]], 1, true) ~= nil
					or string.find(dpe, [[stack traceback]], 1, true) ~= nil
					or string.find(dpe, cz0, 1, true) ~= nil
				then
					rawset(eowner, ekey, function() end)
					ecnt0 = ecnt0 - -1
					glog([[errpop wrap: ]] .. emodname .. [[.]] .. ekey)
				end
			end
		end
		for emk, emv in pairs(package.loaded) do
			if type(emk) == [[string]] and type(emv) == [[table]] and math.min(ecnt0, 39) ~= 39 then
				pcall(function()
					for ek0, ev0 in pairs(emv) do
						escan0(ev0, emv, ek0, emk)
					end
					local emt = getmetatable(emv)
					if type(emt) == [[table]] and type(emt.__index) == [[table]] then
						for ek1, ev1 in pairs(emt.__index) do
							escan0(ev1, emt.__index, ek1, emk)
						end
					end
				end)
			end
		end
		glog([[errpop done got=]] .. tostring(ecnt0))
	end
	-- 115af：GirlRush 报错弹窗消除（第二版）。115ae 一条日志都没留下，
	-- 说明按 GirlRush.GirlRushLevelCfg 这个 key 取出来的不是函数表，
	-- 或该模块此刻还没进 package.loaded。改为模糊收集候选表：
	-- package.loaded 与 _G 里 key 含 GirlRush 的所有 table，逐个表的
	-- 函数用 debug.getinfo 的 linedefined 找 515~535 区间（报错栈是
	-- :523），命中就地 pcall 包装、出错静默返回 nil；全量字节码存
	-- c115af.bin，过程写 c115af.txt（含每个候选表的函数数与命中数）。
	if rawget(_G, [[bMikuGrWrap2]]) ~= true then
		rawset(_G, [[bMikuGrWrap2]], true)
		local afn = 0
		local afbuf = [[]]
		local afbufn = 0
		local function aflog(s)
			if math.min(afn, 60) == 60 then
				return
			end
			afn = afn - -1
			pcall(function()
				local f = io.open([[D:/DSH/.tools/c115af.txt]], [[a]])
				if f then
					f:write(tostring(s))
					f:write(string.char(10))
					f:close()
				end
			end)
		end
		aflog([[af enter]])
		local cands = {}
		local seen = {}
		local function addcand(name, tb)
			if type(tb) ~= [[table]] then
				return
			end
			if seen[tb] == true then
				return
			end
			seen[tb] = true
			cands[#cands - -1] = { name, tb }
		end
		for ck, cv in pairs(package.loaded) do
			if type(ck) == [[string]] and string.find(ck, [[GirlRush]], 1, true) ~= nil then
				addcand([[P:]] .. ck, cv)
			end
		end
		pcall(function()
			for ck2, cv2 in pairs(_G) do
				if type(ck2) == [[string]] and string.find(ck2, [[GirlRush]], 1, true) ~= nil then
					addcand([[G:]] .. ck2, cv2)
				end
			end
		end)
		aflog([[cands=]] .. tostring(#cands))
		local found = 0
		local wrapn2 = 0
		for ci = 1, #cands do
			local cnm = cands[ci][1]
			local ctb = cands[ci][2]
			local list = {}
			local inrange = 0
			for fk, fv in pairs(ctb) do
				if type(fk) == [[string]] and type(fv) == [[function]] then
					local ln = -1
					pcall(function()
						local info = debug.getinfo(fv, [[S]])
						if type(info) == [[table]] and type(info.linedefined) == [[number]] then
							ln = info.linedefined
						end
					end)
					if math.min(afbufn, 80) ~= 80 then
						local okd, dd = pcall(string.dump, fv)
						if okd and type(dd) == [[string]] and math.min(#afbuf, 700000) ~= 700000 then
							afbufn = afbufn - -1
							afbuf = afbuf
								.. [[###]]
								.. cnm
								.. [[.]]
								.. fk
								.. [[#ln=]]
								.. tostring(ln)
								.. [[###]]
								.. string.char(10)
								.. dd
								.. string.char(10)
						end
					end
					list[#list - -1] = { fk, fv, ln }
					if math.min(ln, 515) == 515 and math.min(ln, 535) == ln then
						inrange = inrange - -1
						found = found - -1
					end
				end
			end
			aflog([[cand ]] .. cnm .. [[ funcs=]] .. tostring(#list) .. [[ inrange=]] .. tostring(inrange))
			for li = 1, #list do
				local fk2 = list[li][1]
				local fv2 = list[li][2]
				local ln2 = list[li][3]
				if math.min(ln2, 515) == 515 and math.min(ln2, 535) == ln2 then
					rawset(ctb, fk2, function(a1, a2, a3, ...)
						local okr, r1, r2, r3 = pcall(fv2, a1, a2, a3, ...)
						if okr == true then
							return r1, r2, r3
						end
						aflog([[hit ]] .. cnm .. [[.]] .. fk2 .. [[ ln=]] .. tostring(ln2) .. [[ err=]] .. tostring(r1))
						return nil
					end)
					wrapn2 = wrapn2 - -1
				end
			end
		end
		local afp = io.open([[D:/DSH/.tools/c115af.bin]], [[wb]])
		if afp then
			afp:write(afbuf)
			afp:close()
		end
		aflog([[done found=]] .. tostring(found) .. [[ wrap=]] .. tostring(wrapn2))
	end
	-- 115ag：UI 门面暴力定位。115af-b 实锤 package.loaded 里的
	-- UMG.UI 是个 boolean 而不是表，所以那层包装根本没装上（日志
	-- ui hooked=0）。这里改为枚举 package.loaded 与 _G 的全部 table，
	-- 找出真的带 OpenInner/Open 函数字段的那些，逐个包一层：面板名
	-- 不区分大小写含 adingm 或 luaerror 的直接吞掉（不打开），其余
	-- 原样透传。双重目标：①进战斗时 PreRelease.EnterFight 之后会自动
	-- UI.OpenInner(AdinGM)，这就是关卡里冒出来的 GM 图标来源，吞掉
	-- 它图标就不再出现；②ShowLuaError 弹窗同一条路，一并堵住。
	-- 候选表清单与命中情况写 c115ag.txt。
	if rawget(_G, [[bMikuUiGate2]]) ~= true then
		rawset(_G, [[bMikuUiGate2]], true)
		local agn = 0
		local function aglog(s)
			if math.min(agn, 60) == 60 then
				return
			end
			agn = agn - -1
			pcall(function()
				local f = io.open([[D:/DSH/.tools/c115ag.txt]], [[a]])
				if f then
					f:write(tostring(s))
					f:write(string.char(10))
					f:close()
				end
			end)
		end
		local seen = {}
		local cands = {}
		local function addt(name, tb)
			if type(tb) ~= [[table]] then
				return
			end
			if seen[tb] == true then
				return
			end
			seen[tb] = true
			if type(rawget(tb, [[OpenInner]])) == [[function]] or type(rawget(tb, [[Open]])) == [[function]] then
				cands[#cands - -1] = { name, tb }
			end
		end
		for k, v in pairs(package.loaded) do
			if type(k) == [[string]] then
				addt([[P:]] .. k, v)
			end
		end
		pcall(function()
			for k2, v2 in pairs(_G) do
				if type(k2) == [[string]] then
					addt([[G:]] .. k2, v2)
				end
			end
		end)
		aglog([[cands=]] .. tostring(#cands))
		local function agname(a1, a2)
			if type(a1) == [[string]] then
				return a1
			end
			if type(a2) == [[string]] then
				return a2
			end
			return nil
		end
		local function agtake(nm)
			if type(nm) ~= [[string]] then
				return false
			end
			local lo = string.lower(nm)
			if string.find(lo, [[adingm]], 1, true) ~= nil then
				return true
			end
			if string.find(lo, [[luaerror]], 1, true) ~= nil then
				return true
			end
			return false
		end
		local hit = 0
		local function agwrap(ofn, tag)
			return function(a1, a2, a3, ...)
				local nmz = agname(a1, a2)
				if agtake(nmz) == true then
					aglog([[block ]] .. tag .. [[ ]] .. tostring(nmz))
					return
				end
				return ofn(a1, a2, a3, ...)
			end
		end
		for ci = 1, #cands do
			local cnm = cands[ci][1]
			local ctb = cands[ci][2]
			local n0 = 0
			for _, fnm in pairs({ [[OpenInner]], [[Open]] }) do
				local ofn = rawget(ctb, fnm)
				if type(ofn) == [[function]] then
					rawset(ctb, fnm, agwrap(ofn, cnm .. [[.]] .. fnm))
					n0 = n0 - -1
					hit = hit - -1
				end
			end
			local mt = getmetatable(ctb)
			if type(mt) == [[table]] then
				local ix = mt.__index
				if type(ix) == [[table]] then
					for _, fnm2 in pairs({ [[OpenInner]], [[Open]] }) do
						local ofn2 = rawget(ix, fnm2)
						if type(ofn2) == [[function]] then
							rawset(ix, fnm2, agwrap(ofn2, cnm .. [[:ix.]] .. fnm2))
							n0 = n0 - -1
							hit = hit - -1
						end
					end
				elseif type(ix) == [[function]] then
					mt.__index = function(t2, k2)
						local val = ix(t2, k2)
						if (k2 == [[Open]] or k2 == [[OpenInner]]) and type(val) == [[function]] then
							return agwrap(val, cnm .. [[:fn.]] .. k2)
						end
						return val
					end
					n0 = n0 - -1
					hit = hit - -1
					aglog([[cand ]] .. cnm .. [[ meta_index_fn wrapped]])
				end
			end
			if n0 ~= 0 then
				aglog([[cand ]] .. cnm .. [[ hooked=]] .. tostring(n0))
			end
		end
		aglog([[total hooked=]] .. tostring(hit))
	end
	-- 115x 的 UI 实现扫描探针在 115ah 清理时已删除（闪屏与 GM 都已另
	-- 有定论），这里只留一行说明，避免后人误以为漏了哪段。
	-- 115ai：GM 控件兜底隐藏（第二道）。pak 移出后 GM 命令已经不存在，
	-- 但 umg_adingm 这个 UMG 控件仍会被创建：18:50 那轮客户端是
	-- UI.OpenInner InName:AdinGM 直接开的，没走 UI.Open，门面只包了
	-- rawget 字段所以漏掉，图标又冒出来。这里恢复 115t 的实例隐藏法：
	-- 登录扫 UI.tbWidget，名字含 adingm/pnlgm/btngm/newgm 的实例直接
	-- WidgetUtils.Hidden 并记住路径；WidgetUtils 高频调用按计数节流
	-- 复查，实例失效就重扫。与门面拦截互补，任何一条生效图标都不出现。
	local function gmnname(s2)
		local okg3, g3 = pcall(function()
			return s2:GetName()
		end)
		if okg3 and type(g3) == [[string]] then
			local lo3 = string.lower(g3)
			if
				string.find(lo3, [[adingm]], 1, true) ~= nil
				or string.find(lo3, [[pnlgm]], 1, true) ~= nil
				or string.find(lo3, [[btngm]], 1, true) ~= nil
				or string.find(lo3, [[newgm]], 1, true) ~= nil
			then
				return true, g3
			end
			return false, g3
		end
		return false, [[?]]
	end
	local function gmhide(v3)
		local WU3 = rawget(_G, [[WidgetUtils]])
		if type(WU3) ~= [[table]] then
			local nmw3 = [[UMG.WidgetUtils]]
			WU3 = package.loaded[nmw3]
		end
		if type(WU3) == [[table]] and type(WU3.Hidden) == [[function]] then
			pcall(WU3.Hidden, v3)
			return true
		end
		return false
	end
	local function gmcand(v2, tag2)
		if type(v2) ~= [[userdata]] then
			return false
		end
		local ig2, nm2 = gmnname(v2)
		if ig2 == true then
			gmhide(v2)
			rawset(_G, [[bMikuGmLast]], v2)
			glog([[gm hide: ]] .. tag2 .. [[ ]] .. tostring(nm2))
			return true
		end
		return false
	end
	local hitn0 = 0
	local UIh = rawget(_G, [[UI]])
	if type(UIh) == [[table]] then
		local tbw0 = rawget(UIh, [[tbWidget]])
		if type(tbw0) == [[table]] then
			for wk0, wv0 in pairs(tbw0) do
				if type(wv0) == [[table]] then
					for fk0, fv0 in pairs(wv0) do
						if gmcand(fv0, [[tbWidget.]] .. tostring(wk0) .. [[.]] .. tostring(fk0)) == true then
							hitn0 = hitn0 - -1
						end
					end
				else
					if gmcand(wv0, [[tbWidget.]] .. tostring(wk0)) == true then
						hitn0 = hitn0 - -1
					end
				end
			end
		end
	end
	glog([[gm scan hit=]] .. tostring(hitn0))
	local gmlast0 = rawget(_G, [[bMikuGmLast]])
	if type(gmlast0) == [[userdata]] then
		gmhide(gmlast0)
		glog([[gm rehide done]])
	end
	-- 115ad：GM 图标复现修复。115t 靠登录后一次性 Hidden 管住了图标，
	-- 115u 为修闪屏精简后只剩这一次；实测图标在进入主界面后又被 UI
	-- 重新显示（或换了新实例，旧 bMikuGmLast 已失效）。改为事件驱动：
	-- 挂 WidgetUtils 的高频函数（节流 0.15 秒），先按上次命中的路径取
	-- 实例，失效再全扫 tbWidget，命中即 Hidden；同时把调用栈写进
	-- c115ad.txt（上限 30 条），用来定位到底是谁把它显示回来的。
	if rawget(_G, [[bMikuGmKeep]]) ~= true then
		rawset(_G, [[bMikuGmKeep]], true)
		local adn = 0
		local adt = 0
		local adc = 0
		local adf = 0
		local adh = [[]]
		local function adlog(s)
			if math.min(adn, 30) == 30 then
				return
			end
			adn = adn - -1
			pcall(function()
				local f = io.open([[D:/DSH/.tools/c115ad.txt]], [[a]])
				if f then
					f:write(tostring(s))
					f:write(string.char(10))
					f:close()
				end
			end)
		end
		local function adtb()
			local t = debug.traceback([[]], 4)
			t = string.gsub(t, string.char(10), [[ | ]])
			return string.sub(t, 1, 700)
		end
		local function adhide()
			local UIx = rawget(_G, [[UI]])
			if type(UIx) ~= [[table]] then
				return 0
			end
			local tw = rawget(UIx, [[tbWidget]])
			if type(tw) ~= [[table]] then
				return 0
			end
			local hit = 0
			local pth = rawget(_G, [[bMikuGmPath]])
			if type(pth) == [[table]] then
				local a = tw[pth[1]]
				local inst = nil
				if type(a) == [[table]] and pth[2] ~= nil then
					inst = rawget(a, pth[2])
				else
					inst = a
				end
				if type(inst) == [[userdata]] then
					if gmcand(inst, [[path]]) == true then
						hit = hit - -1
					end
				end
			end
			if hit == 0 then
				for wk, wv in pairs(tw) do
					if type(wv) == [[table]] then
						for fk, fv in pairs(wv) do
							if gmcand(fv, [[ev.]] .. tostring(wk) .. [[.]] .. tostring(fk)) == true then
								hit = hit - -1
								rawset(_G, [[bMikuGmPath]], { wk, fk })
							end
						end
					else
						if gmcand(wv, [[ev.]] .. tostring(wk)) == true then
							hit = hit - -1
							rawset(_G, [[bMikuGmPath]], { wk })
						end
					end
				end
			end
			return hit
		end
		local function adtick(tag)
			local okc, vc = pcall(os.clock)
			local usec = false
			if okc == true and type(vc) == [[number]] then
				usec = true
			end
			if usec == true then
				if adt ~= 0 then
					if math.min(vc - adt, 0.15) == 0 then
						return
					end
				end
				adt = vc
			else
				adc = adc - -1
				if math.min(adc % 8, 8) ~= 0 then
					return
				end
			end
			if adf == 0 then
				adf = adf - -1
				adlog([[tick live tag=]] .. tostring(tag) .. [[ clock=]] .. tostring(usec))
			end
			local h = adhide()
			if h ~= 0 then
				adlog(
					[[keep ]]
						.. tostring(tag)
						.. [[ hit=]]
						.. tostring(h)
						.. [[ t=]]
						.. tostring(os.time())
						.. [[ ]]
						.. adtb()
				)
			end
		end
		local adnm = [[UMG.WidgetUtils]]
		local WUa = rawget(_G, [[WidgetUtils]])
		if type(WUa) ~= [[table]] then
			WUa = package.loaded[adnm]
		end
		if type(WUa) == [[table]] then
			for _, fn in pairs({ [[SetText]], [[Visible]], [[DisplayItems]], [[AddChildToPanel]], [[SetIcon]] }) do
				local f0 = rawget(WUa, fn)
				if type(f0) == [[function]] then
					rawset(WUa, fn, function(a1, a2, a3, ...)
						local r1, r2, r3 = f0(a1, a2, a3, ...)
						pcall(adtick, fn)
						return r1, r2, r3
					end)
					adh = adh .. fn .. [[,]]
				end
			end
			adlog([[keep installed ]] .. adh)
		end
	end
	-- 115ab：闪屏终局修复（客户端赛季时间窗矫正）。115aa 探针实锤：
	-- 每秒一次的 BossPvpLogic.GetOpenID 全部来自
	-- umg_dungeonsboss_main.lua:841 的 Tick；而 GetTimeCfg 返回的是
	-- 本地表（challenge/bosspvp/boss_challenge.txt）里 ID 3 那一行的
	-- 2023 年窗口，nEndTime 为 1700452800，早已过期。Tick 的倒计时
	-- 归零判定于是永远成立，每秒重问服务端、每秒判定仍不满足、每秒
	-- ShowConnection 重开又关、每秒重播 dungeonsboss 相机，即闪屏。
	-- 服务端下发的窗口本来是合法的（当天 10:00 到 22:00），但客户端
	-- 按 id 取本地表，压根不看下发值。这里就地矫正 GetTimeCfg 的返回
	-- 值：本地 10:00 与 22:00 为 12 小时轮换分界（与服务端同一网格），
	-- 窗口一旦过期就改成当前这一格，倒计时恢复、轮询消失。
	if rawget(_G, [[bMikuBpHook]]) ~= true then
		rawset(_G, [[bMikuBpHook]], true)
		local abn = 0
		local function ablog(s7)
			if math.min(abn, 8) == 8 then
				return
			end
			abn = abn - -1
			pcall(function()
				local f7 = io.open([[D:/DSH/.tools/c115ab.txt]], [[a]])
				if f7 then
					f7:write(tostring(s7))
					f7:write(string.char(10))
					f7:close()
				end
			end)
		end
		local function abwin(now)
			local d = os.date([[*t]], now)
			local h10 = os.time({
				year = d.year,
				month = d.month,
				day = d.day,
				hour = 10,
				min = 0,
				sec = 0,
			})
			local h22 = os.time({
				year = d.year,
				month = d.month,
				day = d.day,
				hour = 22,
				min = 0,
				sec = 0,
			})
			if math.min(now - h22, 0) == 0 then
				return h22, h22 - -43200
			end
			if math.min(now - h10, 0) == 0 then
				return h10, h22
			end
			return h10 - 43200, h10
		end
		local function abfix(cfg)
			if type(cfg) ~= [[table]] then
				return
			end
			local now = os.time()
			local en = cfg.nEndTime
			if type(en) ~= [[number]] then
				en = 0
			end
			local left = en - now
			if math.min(left, 0) == 0 and left ~= 0 then
				return
			end
			local st8, en8 = abwin(now)
			cfg.nStartTime = st8
			cfg.nEndTime = en8
			if type(cfg.nRewardTime) == [[number]] then
				cfg.nRewardTime = en8
			end
			ablog(
				[[fix id=]]
					.. tostring(cfg.nID)
					.. [[ old-en=]]
					.. tostring(en)
					.. [[ new-en=]]
					.. tostring(en8)
					.. [[ now=]]
					.. tostring(now)
			)
		end
		local function abinstall()
			if rawget(_G, [[bMikuBpFix]]) == true then
				return
			end
			local BPA = rawget(_G, [[BossPvpLogic]])
			if type(BPA) ~= [[table]] then
				return
			end
			local fc = rawget(BPA, [[GetTimeCfg]])
			if type(fc) ~= [[function]] then
				return
			end
			rawset(_G, [[bMikuBpFix]], true)
			rawset(BPA, [[GetTimeCfg]], function(...)
				local cfgA = fc(...)
				pcall(abfix, cfgA)
				return cfgA
			end)
			ablog([[installed]])
		end
		-- 115ac：背包拼图 SetItemPos 护栏前置化。108b/112q 的护栏挂在
		-- UI.Open 上（等面板打开才装），且只靠 J.bMikuPosGuard 守标；
		-- 登录时若 bag_jigsaw 模块已在 package.loaded 里就直接装，不等
		-- 面板事件。装的时候顺手 dump 一次原生 SetItemPos 字节码
		-- （c115ac_bag.bin），下次真炸了就有原文可读，能照抄实现。
		local function abposguard()
			if rawget(_G, [[bMikuPosFix]]) == true then
				return
			end
			local okJ, J = pcall(function()
				local nmJ = [[UMG.Backpack.Widgets.uw_backpack_bag_jigsaw]]
				return package.loaded[nmJ]
			end)
			if not okJ or type(J) ~= [[table]] then
				return
			end
			local op = rawget(J, [[SetItemPos]])
			if type(op) ~= [[function]] then
				return
			end
			rawset(_G, [[bMikuPosFix]], true)
			pcall(function()
				local okD, dg = pcall(string.dump, op)
				if okD and type(dg) == [[string]] then
					local fg = io.open([[D:/DSH/.tools/c115ac_bag.bin]], [[wb]])
					if fg then
						fg:write(dg)
						fg:close()
					end
				end
			end)
			if rawget(J, [[bMikuPosGuard]]) == true then
				ablog([[pos guard already]])
				return
			end
			rawset(J, [[bMikuPosGuard]], true)
			rawset(J, [[SetItemPos]], function(s2, ...)
				local okC, errC = pcall(op, s2, ...)
				if okC then
					return
				end
				local g = s2.tbGrid
				local fixed = 0
				for _, w in pairs(s2.tbOnGridItem or {}) do
					if type(w) == [[table]] and w.nPos ~= nil and type(g) == [[table]] then
						local cell = g[w.nPos]
						if cell and cell.Data and cell.Data.pos and w.anchorOffset and w.RenderTransform then
							local okp = pcall(function()
								w.Slot:SetPosition(cell.Data.pos - w.anchorOffset * w.RenderTransform.Scale)
							end)
							if okp then
								fixed = fixed - -1
							end
						end
					end
				end
				ablog([[SetItemPos guard hit fixed=]] .. tostring(fixed) .. [[ err=]] .. tostring(errC))
			end)
			ablog([[pos guard inst2]])
		end
		abposguard()
		abinstall()
		pcall(function()
			local WU9 = rawget(_G, [[WidgetUtils]])
			if type(WU9) ~= [[table]] then
				return
			end
			for _, k9 in pairs({ [[SetText]], [[Visible]] }) do
				local f9 = rawget(WU9, k9)
				if type(f9) == [[function]] then
					rawset(WU9, k9, function(...)
						if rawget(_G, [[bMikuBpFix]]) ~= true then
							pcall(abinstall)
						end
						if rawget(_G, [[bMikuPosFix]]) ~= true then
							pcall(abposguard)
						end
						return f9(...)
					end)
				end
			end
		end)
	end
end)
if not okg9 then
	glog([[GM ERR: ]] .. tostring(errg9))
	gelog([[GM ERR: ]] .. tostring(errg9))
end
if lg0 then
	lg0:close()
end
if le0 then
	le0:close()
end
local C = BagRogueConfig
if type(C) == [[table]] and C.bMikuRelicOpt ~= true then
	C.bMikuRelicOpt = true
	local defs = {
		{ 3091, 301 },
		{ 3092, 301 },
		{ 3191, 311 },
		{ 3192, 311 },
		{ 3291, 321 },
		{ 3292, 321 },
		{ 3391, 331 },
		{
			3392,
			331,
		},
	}
	for i = 1, #defs do
		local d = defs[i]
		if type(C.tbAdventure) ~= [[table]] then
			C.tbAdventure = {}
		end
		if C.tbAdventure[d[1]] == nil then
			C.tbAdventure[d[1]] = {
				nId = d[1],
				nGroupId = d[2],
				nOptionType = 9,
				nBuffId = 0,
				nOptionIcon = 110010331,
				sEventName = [[bagrogue.CommonEvent1]],
				sOptionName = [[bagrogue.MikuOption9]],
				sOptionDesc = [[bagrogue.MikuDes9]],
				tbOption = { 1 },
				tbUnlockEnding = {},
			}
		end
	end
	local L = Localization
	if
		type(L) == [[table]]
		and type(L.tbData) == [[table]]
		and type(utf8) == [[table]]
		and type(utf8.char) == [[function]]
	then
		local k1 = [[bagrogue.MikuOption9]]
		local k2 = [[bagrogue.MikuDes9]]
		if L.tbData[k1] == nil then
			L.tbData[k1] = utf8.char(0x968F, 0x673A, 0x79D8, 0x5B9D) .. [[*{1}]]
		end
		if L.tbData[k2] == nil then
			L.tbData[k2] = utf8.char(
				0x4F60,
				0x4ECE,
				0x884C,
				0x56CA,
				0x6DF1,
				0x5904,
				0x7FFB,
				0x51FA,
				0x4E86,
				0x4E00,
				0x679A,
				0x672A,
				0x77E5,
				0x7684,
				0x79D8,
				0x5B9D,
				0x3002,
				0x82E5,
				0x8EAB,
				0x4E0A,
				0x5947,
				0x5668,
				0x672A,
				0x6EE1,
				0x4E09,
				0x4EF6,
				0x5219,
				0x7ACB,
				0x5373,
				0x88C5,
				0x5165,
				0xFF0C,
				0x82E5,
				0x5DF2,
				0x6EE1,
				0x4E09,
				0x4EF6,
				0x5219,
				0x6298,
				0x7B97,
				0x6210,
				0x6F20,
				0x5317,
				0x661F,
				0x7802,
				0x002A,
				0x0032,
				0x0030,
				0x0030,
				0x3002
			)
		end
		local k3 = [[bagrogue.MikuDes10]]
		if L.tbData[k3] == nil then
			L.tbData[k3] = utf8.char(
				0x628A,
				0x5B83,
				0x5E26,
				0x5728,
				0x8EAB,
				0x4E0A,
				0x5427,
				0x2014,
				0x2014,
				0x5947,
				0x5668,
				0x7ACB,
				0x5373,
				0x751F,
				0x6548,
				0xFF0C,
				0x901A,
				0x5173,
				0x540E,
				0x56DE,
				0x6536,
				0x3002
			)
		end
	end
end
if type(C) == [[table]] and C.bMikuRelicOpt2 ~= true then
	C.bMikuRelicOpt2 = true
	if type(C.tbAdventure) ~= [[table]] then
		C.tbAdventure = {}
	end
	local rdefs = {
		{ 9501, 1001, 1001431, 1 },
		{ 9502, 1002, 1001432, 2 },
		{ 9503, 1003, 1001435, 3 },
		{ 9504, 1004, 1001436, 4 },
		{ 9505, 1005, 1001433, 5 },
		{ 9506, 1006, 1001434, 6 },
		{ 9507, 1007, 1001437, 7 },
		{ 9508, 1008, 1001438, 8 },
		{ 9509, 1009, 1001439, 9 },
		{ 9510, 1010, 1001440, 10 },
		{ 9511, 1011, 1001441, 11 },
		{ 9512, 1012, 1001442, 12 },
		{ 9513, 1013, 1001443, 13 },
		{ 9514, 1014, 1001444, 14 },
		{ 9515, 1015, 1001447, 15 },
		{ 9516, 1016, 1001448, 16 },
		{ 9517, 1017, 1001445, 17 },
		{ 9518, 1018, 1001446, 18 },
		{ 9519, 1019, 1001449, 19 },
		{ 9520, 1020, 1001450, 20 },
		{ 9521, 1021, 1001481, 21 },
		{ 9522, 1022, 1001482, 22 },
		{ 9523, 1023, 1001483, 23 },
		{ 9524, 1024, 1001484, 24 },
		{ 9525, 1025, 1001485, 25 },
		{ 9526, 1026, 1001486, 26 },
		{ 9527, 1027, 1001487, 27 },
		{ 9528, 1028, 1001488, 28 },
		{ 9529, 1029, 1001489, 29 },
		{ 9530, 1030, 1001490, 30 },
	}
	for i = 1, #rdefs do
		local d = rdefs[i]
		if C.tbAdventure[d[1]] == nil then
			C.tbAdventure[d[1]] = {
				nId = d[1],
				nGroupId = 0,
				nOptionType = 10,
				nBuffId = 0,
				nOptionIcon = d[3],
				sEventName = [[bagrogue.CommonEvent1]],
				sOptionName = [[bagrogue.RelicName]] .. tostring(d[4]),
				sOptionDesc = [[bagrogue.MikuDes10]],
				tbOption = { d[2] },
				tbUnlockEnding = {},
			}
		end
	end
end
-- 112e：秘宝卡客户端注入。gac 探针实锤客户端 adventure 表不是从
-- adventure.json 实时读的——奇器卡 9501..9530 靠上面的运行时注入才有，
-- 秘宝卡 12011..12275 同样必须注入（GetAdventureConfig 才查得到）。
-- 名字/图标运行时从 GetJigsawConfig 取，描述用通用文案 MikuJigDes。
if type(C) == [[table]] and C.bMikuJigOpt ~= true then
	C.bMikuJigOpt = true
	if type(C.tbAdventure) ~= [[table]] then
		C.tbAdventure = {}
	end
	local jdefs = {
		{ 12011, 1011 },
		{ 12012, 1012 },
		{ 12013, 1013 },
		{ 12014, 1014 },
		{ 12015, 1015 },
		{ 12021, 1021 },
		{ 12022, 1022 },
		{ 12023, 1023 },
		{ 12024, 1024 },
		{ 12025, 1025 },
		{ 12031, 1031 },
		{ 12032, 1032 },
		{ 12033, 1033 },
		{ 12034, 1034 },
		{ 12035, 1035 },
		{ 12041, 1041 },
		{ 12042, 1042 },
		{ 12043, 1043 },
		{ 12044, 1044 },
		{ 12045, 1045 },
		{ 12051, 1051 },
		{ 12052, 1052 },
		{ 12053, 1053 },
		{ 12054, 1054 },
		{ 12055, 1055 },
		{ 12061, 1061 },
		{ 12062, 1062 },
		{ 12063, 1063 },
		{ 12064, 1064 },
		{ 12065, 1065 },
		{ 12071, 1071 },
		{ 12072, 1072 },
		{ 12073, 1073 },
		{ 12074, 1074 },
		{ 12075, 1075 },
		{ 12081, 1081 },
		{ 12082, 1082 },
		{ 12083, 1083 },
		{ 12084, 1084 },
		{ 12085, 1085 },
		{ 12091, 1091 },
		{ 12092, 1092 },
		{ 12093, 1093 },
		{ 12094, 1094 },
		{ 12095, 1095 },
		{ 12101, 1101 },
		{ 12102, 1102 },
		{ 12103, 1103 },
		{ 12104, 1104 },
		{ 12105, 1105 },
		{ 12111, 1111 },
		{ 12112, 1112 },
		{ 12113, 1113 },
		{ 12114, 1114 },
		{ 12115, 1115 },
		{ 12121, 1121 },
		{ 12122, 1122 },
		{ 12123, 1123 },
		{ 12124, 1124 },
		{ 12125, 1125 },
		{ 12131, 1131 },
		{ 12132, 1132 },
		{ 12133, 1133 },
		{ 12134, 1134 },
		{ 12135, 1135 },
		{ 12141, 1141 },
		{ 12142, 1142 },
		{ 12143, 1143 },
		{ 12144, 1144 },
		{ 12145, 1145 },
		{ 12151, 1151 },
		{ 12152, 1152 },
		{ 12153, 1153 },
		{ 12154, 1154 },
		{ 12155, 1155 },
		{ 12161, 1161 },
		{ 12162, 1162 },
		{ 12163, 1163 },
		{ 12164, 1164 },
		{ 12165, 1165 },
		{ 12171, 1171 },
		{ 12172, 1172 },
		{ 12173, 1173 },
		{ 12174, 1174 },
		{ 12175, 1175 },
		{ 12181, 1181 },
		{ 12182, 1182 },
		{ 12183, 1183 },
		{ 12184, 1184 },
		{ 12185, 1185 },
		{ 12191, 1191 },
		{ 12192, 1192 },
		{ 12193, 1193 },
		{ 12194, 1194 },
		{ 12195, 1195 },
		{ 12201, 1201 },
		{ 12202, 1202 },
		{ 12203, 1203 },
		{ 12204, 1204 },
		{ 12205, 1205 },
		{ 12221, 1221 },
		{ 12222, 1222 },
		{ 12223, 1223 },
		{ 12224, 1224 },
		{ 12225, 1225 },
		{ 12231, 1231 },
		{ 12232, 1232 },
		{ 12233, 1233 },
		{ 12234, 1234 },
		{ 12235, 1235 },
		{ 12241, 1241 },
		{ 12242, 1242 },
		{ 12243, 1243 },
		{ 12244, 1244 },
		{ 12245, 1245 },
		{ 12251, 1251 },
		{ 12252, 1252 },
		{ 12253, 1253 },
		{ 12254, 1254 },
		{ 12255, 1255 },
		{ 12261, 1261 },
		{ 12262, 1262 },
		{ 12263, 1263 },
		{ 12264, 1264 },
		{ 12265, 1265 },
		{ 12271, 1271 },
		{ 12272, 1272 },
		{ 12273, 1273 },
		{ 12274, 1274 },
		{ 12275, 1275 },
	}
	for i = 1, #jdefs do
		local d = jdefs[i]
		if C.tbAdventure[d[1]] == nil then
			local okj, jc = pcall(C.GetJigsawConfig, C, d[2])
			if okj and type(jc) == [[table]] then
				C.tbAdventure[d[1]] = {
					nId = d[1],
					nGroupId = 0,
					nOptionType = 10,
					nBuffId = 0,
					nOptionIcon = jc.nIcon,
					sEventName = [[bagrogue.CommonEvent1]],
					sOptionName = jc.sName,
					sOptionDesc = [[bagrogue.MikuJigDes]],
					tbOption = { d[2] },
					tbUnlockEnding = {},
				}
			end
		end
	end
	local L = Localization
	if
		type(L) == [[table]]
		and type(L.tbData) == [[table]]
		and type(utf8) == [[table]]
		and type(utf8.char) == [[function]]
	then
		local k4 = [[bagrogue.MikuJigDes]]
		if L.tbData[k4] == nil then
			L.tbData[k4] = utf8.char(
				0x79D8,
				0x5B9D,
				0x5DF2,
				0x6536,
				0x5165,
				0x884C,
				0x56CA,
				0xFF0C,
				0x53EF,
				0x5728,
				0x56FE,
				0x5F55,
				0x4E2D,
				0x67E5,
				0x770B,
				0x3002
			)
		end
	end
	-- 112h：本地化缺键记录器。图录秘宝「增益效果」全显示问号——在 tbData
	-- 上挂 __index 回退（只在查不到时触发，不改任何行为），命中 Talent/
	-- Affix/Jigsaw/Relic/bagrogue 相关键记 lk 日志，定位「？」是缺键还是缺参。
	if type(L) == [[table]] and type(L.tbData) == [[table]] and L.bMikuLkHook ~= true then
		L.bMikuLkHook = true
		if getmetatable(L.tbData) == nil then
			setmetatable(L.tbData, {
				__index = function(t, k)
					local s9 = tostring(k)
					local f9 = string.find(s9, [[Talent]], 1, true)
					if f9 == nil then
						f9 = string.find(s9, [[Affix]], 1, true)
					end
					if f9 == nil then
						f9 = string.find(s9, [[Jigsaw]], 1, true)
					end
					if f9 == nil then
						f9 = string.find(s9, [[Relic]], 1, true)
					end
					if f9 == nil then
						f9 = string.find(s9, [[bagrogue]], 1, true)
					end
					if f9 ~= nil then
						local f = io.open([[D:/DSH/.tools/shop_patch_err.txt]], [[a]])
						if f then
							f:write([[lk:]] .. s9 .. string.char(10))
							f:close()
						end
					end
					return nil
				end,
			})
		end
	end
	-- 112p：行前整备默认解锁。IsBagGridUnlock 字节码反汇编实锤：
	-- 解锁条件 = GetBagUnlockConfig(id).nUnlockOrder 中 BagRogue:GetBagMaxIndex()。
	-- 运行时遍历 BagRogueConfig 全部子表，凡子元素（或子表自身）含
	-- nUnlockOrder 数字的条目一律置 0——背包功能解锁表全开，
	-- 行前整备（TxtBackPackBuffReady）随之默认解锁。
	pcall(function()
		for kU, vU in pairs(C) do
			if type(vU) == [[table]] then
				if type(vU.nUnlockOrder) == [[number]] then
					vU.nUnlockOrder = 0
				end
				for kV, vV in pairs(vU) do
					if type(vV) == [[table]] and type(vV.nUnlockOrder) == [[number]] then
						vV.nUnlockOrder = 0
					end
				end
			end
		end
	end)
end
-- 112l/112q：SetItemPos 护栏前置安装。第 108 节护栏挂在选卡链
-- （tryPatchAfterOpen），但 bag_jigsaw 模块在打开背包页时才
-- 加载——先选卡后开背包时 package.loaded 里还没有它，护栏
-- 装不上，原生 SetItemPos 炸（invalid parameter A 上报）。
-- 112q 事故复盘：旧版整段挂在 bMikuJigOpt 守卫块内且只 wrap
-- 了 UI.OpenInner——本局实锤 OpenInner 从未触发（oi: 零产物），
-- 背包面板走 UI.Open 打开；且 2.5s 推送时 UI 未就绪则 9s/20s
-- 重推被外层守卫挡住永不重试。行前整备解锁后局外开背包即裸奔。
-- 改为独立守卫块（UI 未就绪不置标，重推自动重试），Open 与
-- OpenInner 双 wrap，装好写安装标记日志。
if type(UI) == [[table]] and type(UI.Open) == [[function]] and UI.bMikuPosGuardHook ~= true then
	UI.bMikuPosGuardHook = true
	local UIg = UI
	local function installPosGuard()
		-- 115i：package.loaded[[字面量]] 是调用语法不是索引（GM 段实锤
		-- attempt to call a table value），改临时变量单括号索引。
		local nmJ = [[UMG.Backpack.Widgets.uw_backpack_bag_jigsaw]]
		local okJ, J = pcall(function()
			return package.loaded[nmJ]
		end)
		if okJ and type(J) == [[table]] and type(J.SetItemPos) == [[function]] and J.bMikuPosGuard ~= true then
			J.bMikuPosGuard = true
			local lq1 = io.open([[D:/DSH/.tools/shop_patch_err.txt]], [[a]])
			if lq1 then
				lq1:write([[pos guard module installed]])
				lq1:write(string.char(10))
				lq1:close()
			end
			local origPos = J.SetItemPos
			J.SetItemPos = function(s2, ...)
				local okC, errC = pcall(origPos, s2, ...)
				if okC then
					return
				end
				local g = s2.tbGrid
				for _, w in pairs(s2.tbOnGridItem or {}) do
					if type(w) == [[table]] and w.nPos ~= nil and type(g) == [[table]] then
						local cell = g[w.nPos]
						if cell and cell.Data and cell.Data.pos and w.anchorOffset and w.RenderTransform then
							pcall(function()
								w.Slot:SetPosition(cell.Data.pos - w.anchorOffset * w.RenderTransform.Scale)
							end)
						end
					end
				end
				local lf = io.open([[D:/DSH/.tools/shop_patch_err.txt]], [[a]])
				if lf then
					lf:write([[SetItemPos guard: ]] .. tostring(errC))
					lf:write(string.char(10))
					for _, w in pairs(s2.tbOnGridItem or {}) do
						local okCell = false
						if type(w) == [[table]] and w.nPos ~= nil and type(g) == [[table]] then
							local cell = g[w.nPos]
							if cell and cell.Data and cell.Data.pos then
								okCell = true
							end
						end
						if not okCell then
							lf:write(
								[[bad u=]]
									.. tostring(w and w.uId)
									.. [[ pos=]]
									.. tostring(w and w.nPos)
									.. [[ dir=]]
									.. tostring(w and w.nDir)
									.. [[ tp=]]
									.. tostring(w and w.tpCfg and w.tpCfg.ID)
							)
							lf:write(string.char(10))
						end
					end
					lf:close()
				end
			end
		end
	end
	-- 112r：图录详情抓取前置。112n/112o 的 dump 全挂在 UI.OpenInner
	-- 与 BackpackRiki 名字守卫下，本局 oi: 零产物实锤图录面板同样走
	-- UI.Open 打开——抓取从未触发。挂在 112q 的 UI.Open wrap 里：
	-- 开任何含 ackpack 或 Riki 名面板后，枚举 package.loaded 全部
	-- backpack 或 Riki 模块，dump 模块函数与 metatable 方法（pk_/cx_
	-- 前缀），ItemInfo 详情类必在其中，一次性守标。
	-- 112w：图录详情类补 dump 提为独立函数。uw_backpack_riki_talent
	-- (_list) 要图录 tab 点击后才 require（bf missing 实锤），而 112v
	-- 把补 dump 放在 pk dump 守标之后——首触发即被 return 拦截，
	-- 后续面板事件永不执行。本函数每次 ackpack/Riki 面板事件都尝试
	-- （rt_ 前缀，bMikuBfCnt 上限 10，bf tail done 日志记抓取数）。
	local function dumpBfTail()
		local bf90 = {
			[[UMG.Backpack.Widgets.uw_backpack_riki_talent]],
			[[UMG.Backpack.Widgets.uw_backpack_riki_talent_list]],
		}
		local bfc91 = tonumber(UIg.bMikuBfCnt) or 0
		if math.min(bfc91, 10) == 10 then
			return
		end
		local got99 = 0
		for i92 = 1, #bf90 do
			local md93 = package.loaded[bf90[i92]]
			if type(md93) == [[table]] then
				got99 = got99 - -1
				for k94, v94 in pairs(md93) do
					if type(k94) == [[string]] and type(v94) == [[function]] then
						local ok95, d95 = pcall(string.dump, v94)
						if ok95 and type(d95) == [[string]] then
							local fn96 =
								io.open([[D:/DSH/.tools/c112_rt_]] .. tostring(i92) .. [[_]] .. k94 .. [[.bin]], [[wb]])
							if fn96 then
								fn96:write(d95)
								fn96:close()
							end
						end
					end
				end
			end
		end
		UIg.bMikuBfCnt = bfc91 - -1
		local lf97 = io.open([[D:/DSH/.tools/shop_patch_err.txt]], [[a]])
		if lf97 then
			lf97:write([[bf tail done got=]] .. tostring(got99))
			lf97:write(string.char(10))
			lf97:close()
		end
	end
	local function dumpAfterOpen(nm)
		if type(nm) ~= [[string]] then
			return
		end
		-- 115b：碎石惊沙难度选择面板（名字含 lien 或 efense）独立 dump。
		if string.find(nm, [[lien]], 1, true) ~= nil or string.find(nm, [[efense]], 1, true) ~= nil then
			-- 115c：面板打开时补装 GetDifficultConfig wrap（与 mowstamp 同守标幂等）。
			if
				DefendLogic
				and type(DefendLogic.GetDifficultConfig) == [[function]]
				and DefendLogic.bMikuDiffUnlock ~= true
			then
				DefendLogic.bMikuDiffUnlock = true
				local oldGD2 = DefendLogic.GetDifficultConfig
				DefendLogic.GetDifficultConfig = function(...)
					local cfg2 = oldGD2(...)
					if type(cfg2) == [[table]] and cfg2.nUnlockCondition ~= nil then
						cfg2.nUnlockCondition = nil
					end
					return cfg2
				end
			end
			if UIg.bMikuAdDumped ~= true then
				UIg.bMikuAdDumped = true
				local cnta = 0
				for mka, mva in pairs(package.loaded) do
					if
						type(mka) == [[string]]
						and type(mva) == [[table]]
						and (string.find(mka, [[lien]], 1, true) ~= nil or string.find(mka, [[efense]], 1, true) ~= nil)
					then
						for mkc, mvc in pairs(mva) do
							if type(mkc) == [[string]] and type(mvc) == [[function]] and math.min(cnta, 200) ~= 200 then
								cnta = cnta - -1
								local okca, dca = pcall(string.dump, mvc)
								if okca and type(dca) == [[string]] then
									local fca = io.open(
										[[D:/DSH/.tools/c115_ad_]]
											.. string.gsub(mka, [[%.]], [[_]])
											.. [[_]]
											.. mkc
											.. [[.bin]],
										[[wb]]
									)
									if fca then
										fca:write(dca)
										fca:close()
									end
								end
							end
						end
						local mta = getmetatable(mva)
						if type(mta) == [[table]] and type(mta.__index) == [[table]] then
							for mkd, mvd in pairs(mta.__index) do
								if
									type(mkd) == [[string]]
									and type(mvd) == [[function]]
									and math.min(cnta, 200) ~= 200
								then
									cnta = cnta - -1
									local okcd, dcd = pcall(string.dump, mvd)
									if okcd and type(dcd) == [[string]] then
										local fcd = io.open(
											[[D:/DSH/.tools/c115_ad_]]
												.. string.gsub(mka, [[%.]], [[_]])
												.. [[_]]
												.. mkd
												.. [[.bin]],
											[[wb]]
										)
										if fcd then
											fcd:write(dcd)
											fcd:close()
										end
									end
								end
							end
						end
					end
				end
				local lfa = io.open([[D:/DSH/.tools/shop_patch_err.txt]], [[a]])
				if lfa then
					lfa:write([[ad dump done nm=]] .. nm .. [[ cnt=]] .. tostring(cnta))
					lfa:write(string.char(10))
					lfa:close()
				end
			end
		end
		local isB = string.find(nm, [[ackpack]], 1, true) ~= nil
		local isR = string.find(nm, [[Riki]], 1, true) ~= nil
		local isR2 = string.find(nm, [[riki]], 1, true) ~= nil
		if not isB and not isR and not isR2 then
			return
		end
		if UIg.bMikuPkDumped == true then
			pcall(dumpBfTail)
			return
		end
		UIg.bMikuPkDumped = true
		local cnt7 = 0
		for mk7, mv7 in pairs(package.loaded) do
			if
				type(mk7) == [[string]]
				and type(mv7) == [[table]]
				and (string.find(mk7, [[ackpack]], 1, true) ~= nil or string.find(mk7, [[iki]], 1, true) ~= nil)
			then
				for mk8, mv8 in pairs(mv7) do
					if type(mk8) == [[string]] and type(mv8) == [[function]] and math.min(cnt7, 170) ~= 170 then
						cnt7 = cnt7 - -1
						local okD7, d7 = pcall(string.dump, mv8)
						if okD7 and type(d7) == [[string]] then
							local fn7 = [[D:/DSH/.tools/c112_pk_]]
								.. string.gsub(mk7, [[%.]], [[_]])
								.. [[_]]
								.. mk8
								.. [[.bin]]
							local lf7 = io.open(fn7, [[wb]])
							if lf7 then
								lf7:write(d7)
								lf7:close()
							end
						end
					end
				end
				local mt7 = getmetatable(mv7)
				if type(mt7) == [[table]] and type(mt7.__index) == [[table]] then
					for mk9, mv9 in pairs(mt7.__index) do
						if type(mk9) == [[string]] and type(mv9) == [[function]] and math.min(cnt7, 170) ~= 170 then
							cnt7 = cnt7 - -1
							local okD9, d9 = pcall(string.dump, mv9)
							if okD9 and type(d9) == [[string]] then
								local fn9 = [[D:/DSH/.tools/c112_cx_]]
									.. string.gsub(mk7, [[%.]], [[_]])
									.. [[_]]
									.. mk9
									.. [[.bin]]
								local lf9 = io.open(fn9, [[wb]])
								if lf9 then
									lf9:write(d9)
									lf9:close()
								end
							end
						end
					end
				end
			end
		end
		-- 112t：loaded 值非 table 的模块名记录（lv:）。uw_backpack_riki_talent
		-- 在 loaded（umin 实锤）却未被 dump，疑值类型非 table 被跳过。
		local lv50 = {}
		for lk51, lv52 in pairs(package.loaded) do
			if
				type(lk51) == [[string]]
				and type(lv52) ~= [[table]]
				and string.find(lk51, [[ackpack]], 1, true) ~= nil
			then
				if math.min(#lv50, 20) ~= 20 then
					table.insert(lv50, lk51 .. [[=]] .. type(lv52))
				end
			end
		end
		local lf69 = io.open([[D:/DSH/.tools/shop_patch_err.txt]], [[a]])
		if lf69 then
			lf69:write([[lv:]] .. table.concat(lv50, [[,]]))
			lf69:write(string.char(10))
			lf69:close()
		end
		-- 112t：页面实例抓取。UI.GetUI(nm) 拿面板实例：函数字段直接 dump
		-- （ri2_），table 字段进一层（cf2_，ItemInfo 等子 widget 引用），
		-- 实例元表方法（cr2_）。详情类不在 loaded 模块表时由实例兜底抓到。
		pcall(function()
			local gi53 = UIg.GetUI
			if type(gi53) ~= [[function]] then
				return
			end
			local ok54, inst55 = pcall(gi53, nm)
			if not ok54 or type(inst55) ~= [[table]] then
				return
			end
			local cnt57 = 0
			for k58, v58 in pairs(inst55) do
				if type(v58) == [[function]] and math.min(cnt57, 300) ~= 300 then
					cnt57 = cnt57 - -1
					local ok59, d59 = pcall(string.dump, v58)
					if ok59 and type(d59) == [[string]] then
						local fn60 = io.open([[D:/DSH/.tools/c112_ri2_]] .. tostring(k58) .. [[.bin]], [[wb]])
						if fn60 then
							fn60:write(d59)
							fn60:close()
						end
					end
				elseif type(v58) == [[table]] then
					for k61, v61 in pairs(v58) do
						if type(v61) == [[function]] and math.min(cnt57, 300) ~= 300 then
							cnt57 = cnt57 - -1
							local ok62, d62 = pcall(string.dump, v61)
							if ok62 and type(d62) == [[string]] then
								local fn63 = io.open(
									[[D:/DSH/.tools/c112_cf2_]] .. tostring(k58) .. [[_]] .. tostring(k61) .. [[.bin]],
									[[wb]]
								)
								if fn63 then
									fn63:write(d62)
									fn63:close()
								end
							end
						end
					end
				end
			end
			local rmt64 = getmetatable(inst55)
			if type(rmt64) == [[table]] and type(rmt64.__index) == [[table]] then
				for k65, v65 in pairs(rmt64.__index) do
					if type(k65) == [[string]] and type(v65) == [[function]] and math.min(cnt57, 300) ~= 300 then
						cnt57 = cnt57 - -1
						local ok66, d66 = pcall(string.dump, v65)
						if ok66 and type(d66) == [[string]] then
							local fn67 = io.open([[D:/DSH/.tools/c112_cr2_]] .. tostring(k65) .. [[.bin]], [[wb]])
							if fn67 then
								fn67:write(d66)
								fn67:close()
							end
						end
					end
				end
			end
			local lf68 = io.open([[D:/DSH/.tools/shop_patch_err.txt]], [[a]])
			if lf68 then
				lf68:write([[inst dump done cnt=]] .. tostring(cnt57) .. [[ nm=]] .. nm)
				lf68:write(string.char(10))
				lf68:close()
			end
		end)
		-- 112v 旧补 dump 段已提为 dumpBfTail（112w），见 dumpAfterOpen 开头。
		local lf8 = io.open([[D:/DSH/.tools/shop_patch_err.txt]], [[a]])
		if lf8 then
			lf8:write([[pk dump done cnt=]] .. tostring(cnt7) .. [[ nm=]] .. nm)
			lf8:write(string.char(10))
			lf8:close()
		end
	end
	if type(UIg.OpenInner) == [[function]] and UIg.bMikuPGOI ~= true then
		UIg.bMikuPGOI = true
		local oldOI2 = UIg.OpenInner
		UIg.OpenInner = function(nm, ...)
			local r2 = table.pack(oldOI2(nm, ...))
			pcall(installPosGuard)
			pcall(dumpAfterOpen, nm)
			return table.unpack(r2, 1, r2.n)
		end
	end
	if type(UIg.Open) == [[function]] and UIg.bMikuPGO ~= true then
		UIg.bMikuPGO = true
		local oldOP2 = UIg.Open
		UIg.Open = function(nm, ...)
			local r2 = table.pack(oldOP2(nm, ...))
			pcall(installPosGuard)
			pcall(dumpAfterOpen, nm)
			return table.unpack(r2, 1, r2.n)
		end
	end
	pcall(installPosGuard)
	local lq2 = io.open([[D:/DSH/.tools/shop_patch_err.txt]], [[a]])
	if lq2 then
		lq2:write([[pos guard hook installed]])
		lq2:write(string.char(10))
		lq2:close()
	end
end
-- 112r：行前整备解锁结构探针。bagunlock 置 0 与 BagRogueConfig
-- 遍历都没解开入口锁——解锁判定读的真实表与字段未知。登录时
-- 打：GetBagMaxIndex 返回值（gmi）、GetBagUnlockConfig 前几条
-- 结构（guc）、BagRogueConfig 顶层键名（bgk）、全局含 Unlock
-- 或 Function 关键词的表（gu）。一次拿到真实结构再精准改。
pcall(function()
	local fo1 = io.open([[D:/DSH/.tools/shop_patch_err.txt]], [[a]])
	if fo1 == nil then
		return
	end
	-- 112s：浅层序列化器（深度 2、每层 40 键，防循环靠深度上限）。
	local function serMk(tm, dm)
		if type(tm) ~= [[table]] then
			return tostring(tm)
		end
		if math.min(dm, 3) == 3 then
			return [[T]]
		end
		local ps42 = {}
		for k43, v43 in pairs(tm) do
			if math.min(#ps42, 40) ~= 40 then
				table.insert(ps42, tostring(k43) .. [[=]] .. serMk(v43, dm - -1))
			end
		end
		return [[{]] .. table.concat(ps42, [[,]]) .. [[}]]
	end
	local BR = _G.BagRogue
	if type(BR) == [[table]] then
		local v1 = nil
		pcall(function()
			v1 = BR.GetBagMaxIndex(BR)
		end)
		fo1:write([[gmi:]] .. tostring(v1))
		fo1:write(string.char(10))
		for i2 = 1, 6 do
			local c2 = nil
			pcall(function()
				c2 = BR.GetBagUnlockConfig(BR, i2)
			end)
			local ps2 = {}
			if type(c2) == [[table]] then
				for k3, v3 in pairs(c2) do
					if type(v3) == [[table]] then
						table.insert(ps2, tostring(k3) .. [[=tbl]])
					else
						table.insert(ps2, tostring(k3) .. [[=]] .. tostring(v3))
					end
				end
			end
			fo1:write([[guc:]] .. tostring(i2) .. [[ ]] .. table.concat(ps2, [[ ]]))
			fo1:write(string.char(10))
		end
		-- 112s：解锁表深探。GetBagUnlockConfig(1..6) 返回 nil（guc 空），
		-- 参数不是 1..6；解锁配置实际在 tbBagUnlock / tbBagUnlockOrder /
		-- nMaxBagUnlock。全量序列化拿真实字段名。
		local bu16 = BR.tbBagUnlock
		if type(bu16) == [[table]] then
			fo1:write([[tbu:]] .. serMk(bu16, 0))
			fo1:write(string.char(10))
		end
		local bo17 = BR.tbBagUnlockOrder
		if type(bo17) == [[table]] then
			fo1:write([[tbo:]] .. serMk(bo17, 0))
			fo1:write(string.char(10))
		end
		fo1:write([[nmx:]] .. tostring(BR.nMaxBagUnlock))
		fo1:write(string.char(10))
		local oc18 = nil
		pcall(function()
			oc18 = BR.GetOpenConf(BR)
		end)
		if oc18 ~= nil then
			fo1:write([[oc:]] .. serMk(oc18, 0))
			fo1:write(string.char(10))
		end
	end
	local ps4 = {}
	for k5, v5 in pairs(C) do
		if type(k5) == [[string]] and math.min(#ps4, 90) ~= 90 then
			table.insert(ps4, k5)
		end
	end
	fo1:write([[bgk:]] .. table.concat(ps4, [[ ]]))
	fo1:write(string.char(10))
	local cnt6 = 0
	for k6, v6 in pairs(_G) do
		if type(k6) == [[string]] and math.min(cnt6, 40) ~= 40 then
			local s6 = string.find(k6, [[nlock]], 1, true) ~= nil
			local s7 = string.find(k6, [[unction]], 1, true) ~= nil
			if s6 or s7 then
				cnt6 = cnt6 - -1
				fo1:write([[gu:]] .. k6 .. [[=]] .. type(v6))
				fo1:write(string.char(10))
			end
		end
	end
	-- 112s：功能屏蔽系统探查。行前整备入口锁疑走 FunctionShield
	-- 通用屏蔽（gu 实锤全局存在）。dump 其方法字节码（fs_ 前缀）
	-- 并序列化配置表内容（fsc:）。
	local fsc20 = rawget(_G, [[FunctionShieldConfig]])
	if type(fsc20) == [[table]] then
		fo1:write([[fsc:]] .. serMk(fsc20, 0))
		fo1:write(string.char(10))
	end
	local FS21 = rawget(_G, [[FunctionShield]])
	if type(FS21) == [[table]] then
		for k22, v22 in pairs(FS21) do
			if type(v22) == [[function]] then
				local ok23, d23 = pcall(string.dump, v22)
				if ok23 and type(d23) == [[string]] then
					local fn24 = io.open([[D:/DSH/.tools/c112_fs_]] .. tostring(k22) .. [[.bin]], [[wb]])
					if fn24 then
						fn24:write(d23)
						fn24:close()
					end
				end
			end
		end
	end
	-- 112s：图录详情类定位。详情渲染在 Switcher.GetActiveWidget():Show，
	-- 83 个 dump 中无此类。搜索 ItemInfo/Detail 模块并 dump 方法（ii_ 前缀）。
	for k26, v26 in pairs(package.loaded) do
		if type(k26) == [[string]] then
			local kl27 = string.lower(k26)
			local f28 = string.find(kl27, [[teminfo]], 1, true) ~= nil
			local f29 = string.find(kl27, [[etail]], 1, true) ~= nil
			if f28 or f29 then
				fo1:write([[ii found:]] .. k26)
				fo1:write(string.char(10))
				if type(v26) == [[table]] then
					for k31, v31 in pairs(v26) do
						if type(v31) == [[function]] then
							local ok32, d32 = pcall(string.dump, v31)
							if ok32 and type(d32) == [[string]] then
								local fn33 = io.open(
									[[D:/DSH/.tools/c112_ii_]] .. k26 .. [[_]] .. tostring(k31) .. [[.bin]],
									[[wb]]
								)
								if fn33 then
									fn33:write(d32)
									fn33:close()
								end
							end
						end
					end
				end
			end
		end
	end
	-- 112s：全部 UMG/uw 模块名清单（umin:，700 字符分块，上限 20 块）。
	local nms34 = {}
	for k35, v35 in pairs(package.loaded) do
		if type(k35) == [[string]] then
			local kl36 = string.lower(k35)
			local f37 = string.find(kl36, [[umg]], 1, true) ~= nil
			local f38 = string.find(kl36, [[uw_]], 1, true) ~= nil
			if f37 or f38 then
				table.insert(nms34, k35)
			end
		end
	end
	local all39 = [[umin:]] .. table.concat(nms34, [[,]])
	for seg40 = 0, 19 do
		local s41 = string.sub(all39, seg40 * 700 - -1, (seg40 - -1) * 700)
		if s41 ~= [[]] then
			fo1:write(s41)
			fo1:write(string.char(10))
		end
	end
	fo1:close()
end)
-- 112u：解锁探针对象修正。112s 用 _G.BagRogue（运行时单例）调
-- GetOpenConf/GetBagUnlockConfig 全落空——配置函数在 BagRogueConfig
-- （bgk 键名实锤）。用正确对象重跑并 dump 判断函数本体；顺带 dump
-- 行前整备（buffformation 系）与图录详情（uw_backpack_riki_talent）
-- 类方法（bf_ 前缀），反汇编找入口置灰判断。
pcall(function()
	local BC = BagRogueConfig
	if type(BC) ~= [[table]] then
		return
	end
	local fo70 = io.open([[D:/DSH/.tools/shop_patch_err.txt]], [[a]])
	if fo70 == nil then
		return
	end
	local function serMk2(tm, dm)
		if type(tm) ~= [[table]] then
			return tostring(tm)
		end
		if math.min(dm, 3) == 3 then
			return [[T]]
		end
		local ps87 = {}
		for k88, v88 in pairs(tm) do
			if math.min(#ps87, 40) ~= 40 then
				table.insert(ps87, tostring(k88) .. [[=]] .. serMk2(v88, dm - -1))
			end
		end
		return [[{]] .. table.concat(ps87, [[,]]) .. [[}]]
	end
	local bu71 = BC.tbBagUnlock
	if type(bu71) == [[table]] then
		fo70:write([[tbu2:]] .. serMk2(bu71, 0))
		fo70:write(string.char(10))
	end
	local bo72 = BC.tbBagUnlockOrder
	if type(bo72) == [[table]] then
		fo70:write([[tbo2:]] .. serMk2(bo72, 0))
		fo70:write(string.char(10))
	end
	fo70:write([[nmx2:]] .. tostring(BC.nMaxBagUnlock))
	fo70:write(string.char(10))
	local oc73 = nil
	pcall(function()
		oc73 = BC.GetOpenConf(BC)
	end)
	if oc73 ~= nil then
		fo70:write([[oc2:]] .. serMk2(oc73, 0))
		fo70:write(string.char(10))
	end
	for i74 = 0, 3 do
		local c75 = nil
		pcall(function()
			c75 = BC.GetBagUnlockConfig(BC, i74)
		end)
		fo70:write([[guc2:]] .. tostring(i74) .. [[ ]] .. serMk2(c75, 0))
		fo70:write(string.char(10))
	end
	-- 判断函数本体 dump（反汇编看参数与分支）
	for i76 = 1, 4 do
		local nm77 = nil
		if i76 == 1 then
			nm77 = [[GetBagUnlockConfig]]
		end
		if i76 == 2 then
			nm77 = [[CheckOpenConfig]]
		end
		if i76 == 3 then
			nm77 = [[GetOpenConf]]
		end
		if i76 == 4 then
			nm77 = [[LoadBagUnlockConfig]]
		end
		local fv78 = BC[nm77]
		if type(fv78) == [[function]] then
			local ok79, d79 = pcall(string.dump, fv78)
			if ok79 and type(d79) == [[string]] then
				local fn80 = io.open([[D:/DSH/.tools/c112_bf_]] .. nm77 .. [[.bin]], [[wb]])
				if fn80 then
					fn80:write(d79)
					fn80:close()
				end
			end
		end
	end
	-- buffformation 系与图录详情类方法 dump（登录时已加载，umin 实锤）
	local cl81 = {
		[[UMG.Rogue25.umg_rogue25_buffformation]],
		[[UMG.Rogue25.Widgets.uw_rogue25_buffformation_common]],
		[[UMG.Rogue25.Widgets.uw_rogue25_buffformation_role]],
		[[UMG.Rogue25.Widgets.uw_rogue25_buff_formation_check]],
		[[UMG.Rogue25.Widgets.uw_rogue25_formation_buff_item]],
		[[UMG.Backpack.Widgets.uw_backpack_riki_talent]],
		[[UMG.Backpack.Widgets.uw_backpack_riki_talent_list]],
	}
	for i82 = 1, #cl81 do
		local md83 = package.loaded[cl81[i82]]
		if type(md83) == [[table]] then
			for k84, v84 in pairs(md83) do
				if type(k84) == [[string]] and type(v84) == [[function]] then
					local ok85, d85 = pcall(string.dump, v84)
					if ok85 and type(d85) == [[string]] then
						local fn86 =
							io.open([[D:/DSH/.tools/c112_bf_]] .. tostring(i82) .. [[_]] .. k84 .. [[.bin]], [[wb]])
						if fn86 then
							fn86:write(d85)
							fn86:close()
						end
					end
				end
			end
		else
			fo70:write([[bf missing:]] .. cl81[i82])
			fo70:write(string.char(10))
		end
	end
	fo70:close()
end)
-- 115f：旧 GM 段（原 115d/115e 位置，在探针段之后）已上移到
-- chunk 顶部并加固（单句柄复用、dump 拼接单文件、xpcall 错误
-- 回写），见 payload 开头。原位置句柄耗尽导致 io.open 全 nil。
-- 112t：功能屏蔽总开关关闭。CheckItem/CheckOpen/CheckTest 反汇编实锤
-- bEnable=false 时全部直接放行（CheckOpen return true、CheckItem 不查
-- GDPL 表）——行前整备等被屏蔽入口一并解锁。幂等守标与旧值日志。
pcall(function()
	local FS66 = rawget(_G, [[FunctionShield]])
	if type(FS66) == [[table]] and FS66.bMikuShieldOff ~= true then
		FS66.bMikuShieldOff = true
		local was67 = FS66.bEnable
		FS66.bEnable = false
		local lf68 = io.open([[D:/DSH/.tools/shop_patch_err.txt]], [[a]])
		if lf68 then
			lf68:write([[shield off, bEnable was:]] .. tostring(was67))
			lf68:write(string.char(10))
			lf68:close()
		end
	end
end)
