local function mikuRbKeepIdx()
	local P = package
	if type(P) ~= [[table]] or type(P.loaded) ~= [[table]] then
		return
	end
	local KEY = [[UMG.Support.LogisRebuild.Widgets.uw_logistics_rebuildoriginal]]
	local function installPanel()
		local mod = P.loaded[KEY]
		if type(mod) ~= [[table]] then
			return
		end
		local old = mod.UpdateRebuildState
		if type(old) ~= [[function]] then
			return
		end
		if _G.MikuKeepIdxWrap == old then
			return
		end
		local wrap = function(self, idx)
			if idx == nil and _G.MikuKeepPend == true then
				_G.MikuKeepPend = false
				local k = _G.MikuKeepIdx
				if k == 1 or k == 2 then
					idx = k
				end
			end
			return old(self, idx)
		end
		_G.MikuKeepIdxWrap = wrap
		mod.UpdateRebuildState = wrap
	end
	installPanel()
	if
		type(Logistics) == [[table]]
		and type(Logistics.Req_ResetInitialAffix) == [[function]]
		and _G.MikuKeepReqWrap ~= Logistics.Req_ResetInitialAffix
	then
		local oreq = Logistics.Req_ResetInitialAffix
		local rw = function(card, index, fixedId, cb)
			_G.MikuKeepIdx = index
			_G.MikuKeepPend = true
			installPanel()
			return oreq(card, index, fixedId, cb)
		end
		_G.MikuKeepReqWrap = rw
		Logistics.Req_ResetInitialAffix = rw
	end
end
mikuRbKeepIdx()
