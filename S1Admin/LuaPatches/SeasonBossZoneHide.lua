-- SeasonBossZoneDual（第 422 正式版）：噬神斗场「塑界一/塑界二」两块名称牌错开显示。
-- 421d 反汇编 uw_seasonboss_zone.UpdateUIPos：牌 X = Boss 世界位置投影X 减 BtnZone 宽/2，
-- Y = BtnZone 槽位Y；两个 Boss 场景配置 17/18 的 BossPosition 只差 30cm Z，投影几乎重合，
-- 两牌完全叠死。本节实测：对 PanelZone1/PanelZone2 的 CanvasSlot SetPosition 立即渲染生效
-- （zone 牌的原生定位机制就是 SetPosition，421 会话「SetPosition 无视觉效果」结论是对象错误）。
-- 做法：包装主实例 UpdateUIPos/MoveUIPos/Tick，每次调用后把 PanelZone2 相对 PanelZone1
-- 当前槽位右移 800px 同高摆放（以 P1 为基准，幂等不漂移；图 1 样式左右分开）。PanelZone1/PanelZone2 是主实例字段
-- （UpdateZoneInfo 里 self[PanelZone..nZoneID]:Init 创建），vis=4 为渲染可见魔术值。
local function mikuSbApply(inst)
	if type(inst) ~= [[table]] then
		return
	end
	local Z1 = inst.PanelZone1
	local Z2 = inst.PanelZone2
	local E = _G.UE4
	if type(Z1) ~= [[table]] or type(Z2) ~= [[table]] or type(E) ~= [[table]] then
		return
	end
	local U = E.UWidgetLayoutLibrary
	local F = E.FVector
	if type(U) ~= [[table]] or type(F) ~= [[table]] then
		return
	end
	pcall(function()
		local sl1 = U.SlotAsCanvasSlot(Z1)
		local p1 = sl1:GetPosition()
		if not p1 then
			return
		end
		local sl2 = U.SlotAsCanvasSlot(Z2)
		sl2:SetPosition(F(p1.X - -800, p1.Y, 0))
	end)
end
local function mikuSbWrapInst(w)
	if type(w) ~= [[table]] or w.bMikuSbW22 == true then
		return
	end
	w.bMikuSbW22 = true
	for _, fn in ipairs({ [[UpdateUIPos]], [[MoveUIPos]], [[Tick]] }) do
		local old = w[fn]
		if type(old) == [[function]] then
			w[fn] = function(s, ...)
				local r = old(s, ...)
				pcall(function()
					mikuSbApply(s)
				end)
				return r
			end
		end
	end
end
local function mikuSbEach()
	for _, w in pairs(_G.UI.tbWidget or {}) do
		if type(w) == [[table]] and tostring(w.sName) == [[dungeonsseasonboss]] then
			mikuSbWrapInst(w)
		end
	end
end
local function mikuSbInstall()
	local K = [[UMG.DungeonsSeasonBoss.umg_dungeonsseasonboss_main]]
	local M = package.loaded[K]
	if type(M) == [[table]] then
		mikuSbWrapInst(M)
	end
end
local function mikuSbEntry()
	local T = _G.DLC_Logic and _G.DLC_Logic.Teamboss
	if type(T) ~= [[table]] or T.bMikuSbEntry22 == true then
		return
	end
	T.bMikuSbEntry22 = true
	local oldOF = T.OnOpenFunc
	if type(oldOF) == [[function]] then
		T.OnOpenFunc = function(s, ...)
			local r = oldOF(s, ...)
			mikuSbInstall()
			mikuSbEach()
			return r
		end
	end
end
mikuSbInstall()
mikuSbEach()
mikuSbEntry()
local DL = _G.DLC_Logic
if type(DL) == [[table]] and type(DL.InitFuncObj) == [[function]] and DL.bMikuSbZoneHook22 ~= true then
	DL.bMikuSbZoneHook22 = true
	local oldInit = DL.InitFuncObj
	DL.InitFuncObj = function(...)
		local r = oldInit(...)
		mikuSbInstall()
		mikuSbEach()
		mikuSbEntry()
		return r
	end
end
if type(_G.UI) == [[table]] and type(_G.UI.Open) == [[function]] and _G.bMikuSbOpenHook22 ~= true then
	_G.bMikuSbOpenHook22 = true
	local oldOpen = _G.UI.Open
	_G.UI.Open = function(a, ...)
		local r = oldOpen(a, ...)
		mikuSbInstall()
		mikuSbEach()
		return r
	end
end
