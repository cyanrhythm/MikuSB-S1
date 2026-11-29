local now = GetTime()
local off1 = 3600
local off2 = -2592000
local function ddfix()
	if not DonoDuelConfig then
		return
	end
	for _, c in pairs(DonoDuelConfig.tbSeasonList or {}) do
		c.nOpenTime = now - off1
		c.nCloseTime = now - off2
		c.tbCondition = {}
	end
	for _, f in pairs(DonoDuelConfig.tbFunctionList or {}) do
		f.nOpenTime = now - off1
		f.nCloseTime = now - off2
	end
	if DonoDuelArena and DonoDuelArena.tbArenaBattle then
		for _, cfg in pairs(DonoDuelArena.tbArenaBattle) do
			cfg.nOpenTime = now - off1
			cfg.nCloseTime = now - off2
		end
	end
end
ddfix()
if DonoDuelConfig and not DonoDuelConfig.bWinPatched then
	DonoDuelConfig.bWinPatched = true
	local oldF = DonoDuelConfig.LoadFunctionConfig
	DonoDuelConfig.LoadFunctionConfig = function(...)
		local r = oldF(...)
		ddfix()
		return r
	end
	local oldC = DonoDuelConfig.LoadConfig
	DonoDuelConfig.LoadConfig = function(...)
		local r = oldC(...)
		ddfix()
		return r
	end
end
if DLC_Logic and not DLC_Logic.bDonoFuncStamp then
	DLC_Logic.bDonoFuncStamp = true
	local oldInit = DLC_Logic.InitFuncObj
	DLC_Logic.InitFuncObj = function(...)
		local r = oldInit(...)
		ddfix()
		return r
	end
end
