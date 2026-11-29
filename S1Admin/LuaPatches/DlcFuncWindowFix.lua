local now = GetTime()
local off1 = 3600
local off2 = -2592000
local nWinStart = now - off1
local nWinEnd = now - off2
local function dfwTable(v)
	return type(v) == type({})
end
local function dfwFunc(v)
	return type(v) == [[function]]
end
local function dfwRun(sName, fn, ...)
	local bOk, v1 = pcall(fn, ...)
	if not bOk then
		print([[DlcFuncWindowFix failed:]], sName, v1)
	end
	return v1
end
local tbForceAct = tbDfwForceAct
if not dfwTable(tbForceAct) then
	tbForceAct = {}
	tbDfwForceAct = tbForceAct
end
local tbDlcIds = tbDfwIds
if not dfwTable(tbDlcIds) then
	tbDlcIds = {}
	tbDfwIds = tbDlcIds
end
local tbDone = tbDfwDone
if not dfwTable(tbDone) then
	tbDone = {}
	tbDfwDone = tbDone
end
local function dfwGroupOfId(nId)
	if not (Online and dfwTable(Online.tbOnlineList)) then
		return nil
	end
	for _, row in pairs(Online.tbOnlineList) do
		if dfwTable(row) and row.nId == nId and type(row.nGroup) == [[number]] then
			return row.nGroup
		end
	end
end
if Online and dfwFunc(Online.GetGroupConfig) and not Online.bDfwGroupAlias then
	Online.bDfwGroupAlias = true
	local fnOldGroup = Online.GetGroupConfig
	Online.GetGroupConfig = function(nGroup, ...)
		local tbRows = fnOldGroup(nGroup, ...)
		if dfwTable(tbRows) then
			return tbRows
		end
		local nReal = dfwGroupOfId(nGroup)
		if nReal and nReal ~= nGroup then
			local tbAlt = fnOldGroup(nReal, ...)
			if dfwTable(tbAlt) then
				return tbAlt
			end
		end
		return tbRows
	end
end
local function dfwGroup(nId)
	if not (Online and dfwFunc(Online.GetGroupConfig)) then
		return
	end
	local tbRows = Online.GetGroupConfig(nId)
	if not dfwTable(tbRows) then
		return
	end
	for _, row in pairs(tbRows) do
		if dfwTable(row) then
			row.nStartTime = nWinStart
			row.nEndTime = nWinEnd
			row.nAwardTime = nWinEnd
			row.tbCondition = nil
			row.tbOpenHour = {}
			row.nHide = 0
		end
	end
end
local function dfwActivity(nId)
	tbForceAct[nId] = true
	local cfg = Activity and Activity.tbConfig and Activity.tbConfig[nId]
	if not dfwTable(cfg) and Activity and dfwFunc(Activity.GetActivityConfig) then
		cfg = Activity.GetActivityConfig(nId)
	end
	if not dfwTable(cfg) then
		return
	end
	cfg.nStartTime = nWinStart
	cfg.nEndTime = nWinEnd
	if (cfg.nCloseFlag or 0) ~= 0 then
		cfg.nCloseFlag = 0
	end
end
local function dfwWorldboss(nId)
	if not (WorldBossLogic and dfwTable(WorldBossLogic.tbBossListCfg)) then
		return
	end
	local tbActs = WorldBossLogic.tbBossListCfg[nId]
	if not dfwTable(tbActs) then
		return
	end
	for _, cfg in pairs(tbActs) do
		if dfwTable(cfg) then
			cfg.nStartTime = nWinStart
			cfg.nEndTime = nWinEnd
			cfg.nAwardTime = nWinEnd
			if dfwTable(WorldBossLogic.tbRankTimeCfg) and type(cfg.nReferRank1) == [[number]] then
				for _, rt in pairs(WorldBossLogic.tbRankTimeCfg) do
					if dfwTable(rt) and rt.nID == cfg.nReferRank1 then
						rt.nStartTime = nWinStart
						rt.nEndTime = nWinEnd
						rt.nAwardTime = nWinEnd
						rt.nAwardEndTime = nWinEnd
					end
				end
			end
		end
	end
end
local function dfwFarmwar(nId)
	local cfg = FarmWarActivityCfg and FarmWarActivityCfg.tbActivityCfg and FarmWarActivityCfg.tbActivityCfg[nId]
	if not dfwTable(cfg) then
		return
	end
	cfg.nStartTime = nWinStart
	cfg.nEndTime = nWinEnd
end
local function dfwCelebrate(nId)
	local cfg = StarWishConfig and StarWishConfig.tbTimeList and StarWishConfig.tbTimeList[nId]
	if not dfwTable(cfg) then
		return
	end
	cfg.nStartTime = nWinStart
	cfg.nEndTime = nWinEnd
end
local function dfwClimb(nId)
	local tb = ClimbTower and ClimbTower.tbSeason and ClimbTower.tbSeason[nId]
	if not dfwTable(tb) then
		return
	end
	tb.nOpenTime = nWinStart
	tb.nCloseTime = nWinEnd
end
local function dfwRogue(nId)
	if not (Rogue3DLogic and dfwFunc(Rogue3DLogic.GetSeasonConfig)) then
		return
	end
	local cfg = Rogue3DLogic.GetSeasonConfig(nId)
	if not dfwTable(cfg) then
		return
	end
	cfg.nStartTime = nWinStart
	cfg.nEndTime = nWinEnd
end
local function dfwMow(nId)
	if not (AlienDefenseConfig and dfwFunc(AlienDefenseConfig.GetTimeConfig)) then
		return
	end
	local cfg = AlienDefenseConfig.GetTimeConfig(nId)
	if not dfwTable(cfg) then
		return
	end
	cfg.nStartTime = nWinStart
	cfg.nEndTime = nWinEnd
end
local function dfwRmol(nId)
	if not (DLC_RMOL and dfwFunc(DLC_RMOL.GetSession)) then
		return
	end
	local cfg = DLC_RMOL.GetSession(nId)
	if not dfwTable(cfg) then
		return
	end
	cfg.StartTime = nWinStart
	cfg.EndTime = nWinEnd
	cfg.IsOpen = function(self)
		return true
	end
end
local tbRoute = {
	Rush = dfwGroup,
	Event = dfwGroup,
	Event2 = dfwGroup,
	Onlinesea = dfwGroup,
	Onlinepurge = dfwGroup,
	Towerrush = dfwGroup,
	Assaultops = dfwGroup,
	Dive = dfwGroup,
	Puzzle = dfwActivity,
	Former = dfwActivity,
	Nita = dfwActivity,
	Worldboss = dfwWorldboss,
	Farmwar = dfwFarmwar,
	Celebrate = dfwCelebrate,
	ClimbTower = dfwClimb,
	Rogue = dfwRogue,
	Mow = dfwMow,
	Rmol = dfwRmol,
}
local function dfwStamp()
	if not (DLC_Logic and dfwFunc(DLC_Logic.GetCurConf)) then
		return
	end
	local conf = DLC_Logic.GetCurConf()
	local tbIds = conf and conf.tbDlcFuncConfId
	if not dfwTable(tbIds) then
		return
	end
	for sKey, nId in pairs(tbIds) do
		if type(nId) == [[number]] then
			tbDlcIds[nId] = true
			local fnFix = tbRoute[sKey]
			if dfwFunc(fnFix) then
				fnFix(nId)
			end
		end
	end
end
local function dfwGuards()
	if not dfwTable(DLC_Logic) then
		return
	end
	local tbNames = { [[GetTimeInfo]], [[CheckIsUnlock]], [[GetSubTitle]], [[CheckRed]] }
	for _, sFn in ipairs(tbNames) do
		local fnOld = DLC_Logic[sFn]
		if dfwFunc(fnOld) and not tbDone[sFn] then
			tbDone[sFn] = true
			DLC_Logic[sFn] = function(...)
				local bOk, v1, v2 = pcall(fnOld, ...)
				if bOk then
					return v1, v2
				end
				return nil
			end
		end
	end
end
local function dfwOnlineOpen()
	if not (dfwTable(Online) and dfwFunc(Online.CheckOpen)) then
		return
	end
	if Online.bDfwOpen then
		return
	end
	Online.bDfwOpen = true
	local fnOld = Online.CheckOpen
	Online.CheckOpen = function(tbConf, bSkip, bAward)
		local bOk, sTip = fnOld(tbConf, bSkip, bAward)
		if bOk then
			return bOk, sTip
		end
		if dfwTable(tbConf) and (tbDlcIds[tbConf.nId] or tbDlcIds[tbConf.nGroup]) then
			return true
		end
		return bOk, sTip
	end
end
local function dfwRouter()
	if not (dfwTable(FunctionRouter) and dfwFunc(FunctionRouter.IsOpenById)) then
		return
	end
	if FunctionRouter.bDfwOpen then
		return
	end
	FunctionRouter.bDfwOpen = true
	local fnOld = FunctionRouter.IsOpenById
	FunctionRouter.IsOpenById = function(nType, ...)
		local bOk, tbMsg = fnOld(nType, ...)
		if bOk then
			return bOk, tbMsg
		end
		if next(tbDlcIds) ~= nil then
			return true, {}
		end
		return bOk, tbMsg
	end
end
local function dfwUnlock()
	local tbBase = DlcFuncBase
	if not dfwTable(tbBase) then
		return
	end
	if tbBase.bDfwUnlock then
		return
	end
	tbBase.bDfwUnlock = true
	local nOpen = 0
	if DLC_Logic and dfwTable(DLC_Logic.FuncState) then
		nOpen = DLC_Logic.FuncState.Open or 0
	end
	tbBase.CheckIsUnlock = function(obj)
		return nOpen
	end
	tbBase.OpenFunc = function(obj, ...)
		if DLC_Logic and dfwFunc(DLC_Logic.SetFirstCheck) then
			pcall(DLC_Logic.SetFirstCheck, obj.sFuncKey)
		end
		local fnOpen = obj.OnOpenFunc
		if dfwFunc(fnOpen) then
			fnOpen(obj, ...)
		end
	end
end
local function dfwForceActivity()
	if not (dfwTable(Activity) and dfwFunc(Activity.IsOpen)) then
		return
	end
	if Activity.bDfwForceOpen then
		return
	end
	Activity.bDfwForceOpen = true
	local fnOldOpen = Activity.IsOpen
	Activity.IsOpen = function(nId, ...)
		if tbForceAct[nId] then
			return true, {}
		end
		return fnOldOpen(nId, ...)
	end
end
local function dfwHooks()
	if dfwTable(DLC_Logic) and not DLC_Logic.bDfwStamp then
		local fnInit = DLC_Logic.InitFuncObj
		if dfwFunc(fnInit) then
			DLC_Logic.bDfwStamp = true
			DLC_Logic.InitFuncObj = function(...)
				dfwRun([[unlock]], dfwUnlock)
				local r = fnInit(...)
				dfwRun([[unlock]], dfwUnlock)
				dfwRun([[stamp]], dfwStamp)
				return r
			end
		end
	end
	if dfwTable(Activity) and not Activity.bDfwStamp and dfwFunc(Activity.LoadActivitiesConfig) then
		Activity.bDfwStamp = true
		local fnActs = Activity.LoadActivitiesConfig
		Activity.LoadActivitiesConfig = function(...)
			local r = fnActs(...)
			dfwRun([[stamp]], dfwStamp)
			return r
		end
	end
	if dfwTable(Online) and not Online.bDfwStamp and dfwFunc(Online.LoadConfig) then
		Online.bDfwStamp = true
		local fnOnl = Online.LoadConfig
		Online.LoadConfig = function(...)
			local r = fnOnl(...)
			dfwRun([[stamp]], dfwStamp)
			return r
		end
	end
end
dfwRun([[guards]], dfwGuards)
dfwRun([[onlineopen]], dfwOnlineOpen)
dfwRun([[router]], dfwRouter)
dfwRun([[activity]], dfwForceActivity)
dfwRun([[unlock]], dfwUnlock)
dfwRun([[stamp]], dfwStamp)
dfwRun([[hooks]], dfwHooks)
