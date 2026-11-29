local now = GetTime()
local off1 = 3600
local off2 = -2592000
local function ftfmt(t)
	local s = os.date([[%Y%m%d%H%M]], t)
	if s and #s == 12 then
		return s
	end
	return t
end
local function ftstamp()
	if not FunTimed then
		return
	end
	if FunTimed.tbSession then
		for _, s in pairs(FunTimed.tbSession) do
			s.tbOpenTime = { ftfmt(now - off1), ftfmt(now - off2) }
		end
	end
	if FunTimed.tbLevels then
		for _, l in pairs(FunTimed.tbLevels) do
			l.tbTimeLimit = { ftfmt(now - off1), ftfmt(now - off2) }
		end
	end
end
ftstamp()
if FunTimed and not FunTimed.bWinPatched then
	FunTimed.bWinPatched = true
	local oldLoad = FunTimed.Load
	FunTimed.Load = function(...)
		local r = oldLoad(...)
		ftstamp()
		return r
	end
end
if DLC_Logic and not DLC_Logic.bFtFuncStamp then
	DLC_Logic.bFtFuncStamp = true
	local oldInit = DLC_Logic.InitFuncObj
	DLC_Logic.InitFuncObj = function(...)
		local r = oldInit(...)
		ftstamp()
		return r
	end
end
