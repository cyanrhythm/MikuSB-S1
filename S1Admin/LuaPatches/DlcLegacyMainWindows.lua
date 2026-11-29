local now = GetTime()
local off1 = 3600
local off2 = -2592000
local wS = now - off1
local wE = now - off2
local function lwOver(e)
	if type(e) ~= [[number]] or e == 0 or e == -1 then
		return false
	end
	return math.max(e, now) == now
end
local function lwRow(t)
	if type(t) ~= [[table]] then
		return t
	end
	if type(t.OpenTime) == [[number]] and lwOver(t.CloseTime) then
		t.OpenTime = wS
		t.CloseTime = wE
	end
	if type(t.nStartTime) == [[number]] and lwOver(t.nEndTime) then
		t.nStartTime = wS
		t.nEndTime = wE
		if type(t.nAwardTime) == [[number]] and t.nAwardTime ~= 0 then
			t.nAwardTime = wE
		end
	end
	return t
end
local function lwDead(s, e)
	if type(e) ~= [[number]] then
		return false
	end
	if e == -1 then
		return false
	end
	if e == 0 then
		return true
	end
	local started = math.max(s or 0, now) == now
	local live = math.max(e, now) == e and e ~= now
	return not (started and live)
end
local function lwList(tb)
	if type(tb) ~= [[table]] then
		return tb
	end
	for _, t in pairs(tb) do
		lwRow(t)
	end
	return tb
end
local function lwRowGet(cls, name, flag)
	if not cls or type(cls[name]) ~= [[function]] or cls[flag] then
		return
	end
	cls[flag] = true
	local old = cls[name]
	cls[name] = function(...)
		return lwRow(old(...))
	end
end
local function lwListGet(cls, name, flag)
	if not cls or type(cls[name]) ~= [[function]] or cls[flag] then
		return
	end
	cls[flag] = true
	local old = cls[name]
	cls[name] = function(...)
		return lwList(old(...))
	end
end
local function lwPairGet(cls, name, flag)
	if not cls or type(cls[name]) ~= [[function]] or cls[flag] then
		return
	end
	cls[flag] = true
	local old = cls[name]
	cls[name] = function(...)
		local s, e = old(...)
		if lwDead(s, e) then
			return wS, wE
		end
		return s, e
	end
end
local function lwfix()
	lwRowGet(DLC_Chapter, [[GetChapterCfg]], [[bMikuLegacyCh]])
	lwRowGet(Online, [[GetConfig]], [[bMikuLegacyCfg]])
	lwListGet(Online, [[GetGroupConfig]], [[bMikuLegacyGrp]])
	lwRowGet(OnlineBoss, [[GetConfig]], [[bMikuLegacyBoss]])
	lwPairGet(DefendLogic, [[GetDlcActTime]], [[bMikuLegacyDef]])
	lwPairGet(GachaTry, [[GetTimeConf]], [[bMikuLegacyTry]])
	if VirCaptureConfig and type(VirCaptureConfig.GetTimeConfig) == [[function]] then
		if not VirCaptureConfig.bMikuLegacyVc then
			VirCaptureConfig.bMikuLegacyVc = true
			local oldVc = VirCaptureConfig.GetTimeConfig
			VirCaptureConfig.GetTimeConfig = function(self, ...)
				return lwRow(oldVc(self, ...))
			end
		end
	end
	if BagRogueConfig and type(BagRogueConfig.GetTimeConfig) == [[function]] then
		if not BagRogueConfig.bMikuLegacyRg then
			BagRogueConfig.bMikuLegacyRg = true
			local oldRg = BagRogueConfig.GetTimeConfig
			BagRogueConfig.GetTimeConfig = function(self, ...)
				return lwRow(oldRg(self, ...))
			end
		end
	end
	if Repression_Chapter and type(Repression_Chapter.tbActivity) == [[table]] then
		lwList(Repression_Chapter.tbActivity)
	end
	if UI and UI.tbWidget then
		for _, w in pairs(UI.tbWidget) do
			if w and type(w.tbBtnInfo) == [[table]] and type(w.tbBtnInfo.Rogue) == [[table]] then
				local b = w.tbBtnInfo.Rogue
				if type(b.tbTime) == [[table]] then
					b.tbTime[1] = wS
					b.tbTime[2] = wE
				end
				b.bOver = false
			end
		end
	end
end
lwfix()
if DLC_Logic and type(DLC_Logic.InitFuncObj) == [[function]] and not DLC_Logic.bMikuLegacyHook then
	DLC_Logic.bMikuLegacyHook = true
	local oldInit = DLC_Logic.InitFuncObj
	DLC_Logic.InitFuncObj = function(...)
		local r = oldInit(...)
		lwfix()
		return r
	end
end
