local now = GetTime()
local off1 = 3600
local off2 = -2592000
local function grstamp()
	if not GirlRushConfig then
		return
	end
	local function fix(tb)
		if type(tb) ~= type({}) then
			return
		end
		for _, cfg in pairs(tb) do
			if type(cfg) == type({}) then
				cfg.nStartTime = now - off1
				cfg.nEndTime = now - off2
			end
		end
	end
	fix(GirlRushConfig.tbRushList)
	fix(GirlRushConfig.tbRushLevel)
end
grstamp()
if GirlRushConfig and not GirlRushConfig.bGrWindowPatched then
	GirlRushConfig.bGrWindowPatched = true
	local oldList = GirlRushConfig.LoadGirlRushListCfg
	if oldList then
		GirlRushConfig.LoadGirlRushListCfg = function(...)
			local r = oldList(...)
			grstamp()
			return r
		end
	end
	local oldLevel = GirlRushConfig.LoadGirlRushLevelCfg
	if oldLevel then
		GirlRushConfig.LoadGirlRushLevelCfg = function(...)
			local r = oldLevel(...)
			grstamp()
			return r
		end
	end
end
if DLC_Logic and not DLC_Logic.bGrFuncStamp then
	DLC_Logic.bGrFuncStamp = true
	local oldInit = DLC_Logic.InitFuncObj
	DLC_Logic.InitFuncObj = function(...)
		local r = oldInit(...)
		grstamp()
		return r
	end
end
