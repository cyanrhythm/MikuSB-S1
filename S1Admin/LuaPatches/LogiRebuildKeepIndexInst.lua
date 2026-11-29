-- 第 568 节：后勤基础重修「修完跳回第1条」实例级修复
-- 根因：第 304 节补丁挂在 package.loaded 模块表上，UnLua 实例 self 用的是
-- 创建时拷贝到实例表的旧函数，模块表改动到不了实例。实测一次重修触发两次
-- 刷新：第一次 UpdateRebuildState(2) 正确；第二次 UpdateAffixPanel(card) 无
-- 第二参，走 SetAffixPanelState(1) 再 UpdateRebuildState() 无参，AffixIndex
-- 被 index or 1 兜成 1，紫框跳回第1条。
-- 修法：Req 发出时从回调闭包 upvalue=self 抓真正实例，在实例上包
-- UpdateRebuildState：无参刷新来时把 index 补回并清标记，只纠正这一次。
local function mikuRbKeepIdxInst()
	if type(debug) ~= [[table]] or type(debug.getupvalue) ~= [[function]] then
		return
	end
	local function looksLikePanel(t)
		if type(t) ~= [[table]] then
			return false
		end
		if rawget(t, [[AffixIndex]]) ~= nil then
			return true
		end
		if rawget(t, [[LogiCard]]) ~= nil then
			return true
		end
		if type(rawget(t, [[UpdateRebuildState]])) == [[function]] then
			return true
		end
		return false
	end
	local function scanFn(fn, seen)
		if type(fn) ~= [[function]] or seen[fn] then
			return nil
		end
		seen[fn] = true
		for i = 1, 64 do
			local n, v = debug.getupvalue(fn, i)
			if not n then
				break
			end
			if looksLikePanel(v) then
				return v
			end
			if type(v) == [[function]] then
				local inst = scanFn(v, seen)
				if inst then
					return inst
				end
			end
		end
		return nil
	end
	local function wrapPanel(inst)
		if type(inst) ~= [[table]] then
			return false
		end
		if rawget(inst, [[__MikuRbKeepInst]]) == true then
			return true
		end
		local old = inst.UpdateRebuildState
		if type(old) ~= [[function]] then
			return false
		end
		inst.UpdateRebuildState = function(self, idx)
			local keep = rawget(_G, [[MikuRbKeepInstIdx]])
			local pend = rawget(_G, [[MikuRbKeepInstPend]])
			if idx == nil and pend == true and (keep == 1 or keep == 2) then
				idx = keep
				rawset(_G, [[MikuRbKeepInstPend]], false)
			end
			return old(self, idx)
		end
		rawset(inst, [[__MikuRbKeepInst]], true)
		return true
	end
	local L = rawget(_G, [[Logistics]])
	if type(L) ~= [[table]] or type(L.Req_ResetInitialAffix) ~= [[function]] then
		return
	end
	if rawget(_G, [[MikuRbKeepInstReq]]) == L.Req_ResetInitialAffix then
		return
	end
	local oreq = L.Req_ResetInitialAffix
	local rq = function(card, index, fixedId, cb)
		rawset(_G, [[MikuRbKeepInstIdx]], index)
		rawset(_G, [[MikuRbKeepInstPend]], true)
		local inst = scanFn(cb, {})
		if inst then
			wrapPanel(inst)
		end
		return oreq(card, index, fixedId, cb)
	end
	rawset(_G, [[MikuRbKeepInstReq]], rq)
	L.Req_ResetInitialAffix = rq
end
mikuRbKeepIdxInst()
