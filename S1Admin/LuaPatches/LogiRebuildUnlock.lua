local function mikuLogiRbUnlock()
	local P = package
	if type(P) ~= [[table]] or type(P.loaded) ~= [[table]] then
		return
	end
	local key = [[UMG.Support.LogisRebuild.Widgets.uw_logistics_rebuilditem]]
	local mod = P.loaded[key]
	if type(mod) ~= [[table]] then
		return
	end
	if mod.bMikuRbUnlock == true then
		return
	end
	local old = mod.UpdateState
	if type(old) ~= [[function]] then
		return
	end
	mod.bMikuRbUnlock = true
	mod.UpdateState = function(self, bLock, bSelected, nFixedId)
		local r = table.pack(pcall(old, self, false, bSelected, nFixedId))
		if r[1] then
			return table.unpack(r, 2, r.n)
		end
		return nil
	end
end
mikuLogiRbUnlock()
if type(UI) == [[table]] and type(UI.Open) == [[function]] and _G.bMikuRbUnlockHook ~= true then
	_G.bMikuRbUnlockHook = true
	local oldOpen = UI.Open
	UI.Open = function(...)
		pcall(mikuLogiRbUnlock)
		local q = table.pack(oldOpen(...))
		pcall(mikuLogiRbUnlock)
		return table.unpack(q, 1, q.n)
	end
end
