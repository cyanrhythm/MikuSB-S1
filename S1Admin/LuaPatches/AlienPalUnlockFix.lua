local function mpuInstall()
	local A = _G.AlienDefense
	local C = _G.AlienDefenseConfig
	local L = _G.AlienDefenseLevel
	if type(A) ~= [[table]] then
		return
	end
	if A.bMikuPalUnlock == true then
		return
	end
	if type(C) ~= [[table]] or type(L) ~= [[table]] then
		return
	end
	if type(A.GetPalUnlockState) ~= [[function]] then
		return
	end
	A.bMikuPalUnlock = true
	local function mpuPass(id)
		local okl, cfg = pcall(L.GetLevelConfig, id)
		if not okl or type(cfg) ~= [[table]] then
			return 0
		end
		local okp, v = pcall(function()
			return cfg:GetPassTime()
		end)
		if not okp then
			return 0
		end
		return tonumber(v) or 0
	end
	local function mpuCfg(idx, girl)
		local act = A.GetActId()
		if girl and type(C.GetGirlConfigByIdx) == [[function]] then
			local okg, cg = pcall(C.GetGirlConfigByIdx, act, idx)
			if okg and type(cg) == [[table]] then
				return cg
			end
		end
		local ok, c = pcall(C.GetPalConfigByIdx, act, idx)
		if ok and type(c) == [[table]] then
			return c
		end
		return nil
	end
	local mpuOld = A.GetPalUnlockState
	A.GetPalUnlockState = function(idx, a, b, girl)
		local ok, r = pcall(mpuOld, idx, a, b, girl)
		if ok and r == true then
			return true
		end
		local cfg = mpuCfg(idx, girl)
		if type(cfg) ~= [[table]] then
			return false
		end
		local cond = cfg.tbCondition
		if type(cond) ~= [[table]] or #cond == 0 then
			return true
		end
		local lv = tonumber(cond[2])
		if not lv then
			return false
		end
		return math.max(mpuPass(lv), 0) ~= 0
	end
end
pcall(mpuInstall)
if type(require) == [[function]] and _G.bMikuPalUnlockReq ~= true then
	_G.bMikuPalUnlockReq = true
	local mpuReq = require
	require = function(name, ...)
		local r = mpuReq(name, ...)
		if type(_G.AlienDefense) == [[table]] then
			pcall(mpuInstall)
		end
		return r
	end
end
