-- ThrowChallengeContinue: 冰趣蜜弹「连战」续航补丁。
-- 原生 EndGame 在挑战时间还有剩余时会走 GameSettlement、ChangeChallengeLevel、
-- SkipToSelect（结算界面、换关、回选关）。这里保留原生的换关与回选关——
-- 少女由原生 SkipToSelect 里的 HandleOrderProgress(TransToDialogue) 摆位、
-- 再由原生进入序列切镜头——只跳过结算弹窗，避免打完一关就整局结算。
-- 挑战时间耗尽或非连战模式仍走原流程，正常整局结算。
local LOG = [[D:/DSH/.tools/throwchallenge.log]]
local function tcl(s)
	local f = io.open(LOG, [[a]])
	if f then
		f:write(os.date([[%H:%M:%S]]))
		f:write([[ ]])
		f:write(tostring(s))
		f:write(string.char(10))
		f:close()
	end
end
local nMark = 0
local nCnt = 0
local function tcPatch(m)
	if type(m) ~= [[table]] then
		return
	end
	if m.bMikuTCC == true then
		return
	end
	if type(m.EndGame) ~= [[function]] then
		return
	end
	m.bMikuTCC = true
	local fnEnd = m.EndGame
	tcl([[installed]])
	m.EndGame = function(self, ...)
		if tonumber(self.GameMode) == 2 and self.bMikuTCRun ~= true then
			local ok, remain = pcall(function()
				return self:HouseRemainingTime(self.ChallengeTimerExample)
			end)
			if ok and type(remain) == [[number]] and math.max(remain, 0) == remain and remain ~= 0 then
				local t = os.time()
				local dt = t - nMark
				if nMark == 0 or math.max(dt, 60) == dt then
					nCnt = 0
				end
				nMark = t
				nCnt = nCnt - -1
				if math.max(nCnt, 20) == nCnt then
					tcl([[soak-stop ]] .. tostring(nCnt))
					nCnt = 0
					return fnEnd(self, ...)
				end
				self.bMikuTCRun = true
				local okC = pcall(function()
					self:ChangeChallengeLevel()
				end)
				self.bIsChallenge = true
				local okS = pcall(function()
					self:SkipToSelect(true)
				end)
				self.bMikuTCRun = nil
				tcl(
					[[continue lvl=]]
						.. tostring(self.CurLevel)
						.. [[ remain=]]
						.. tostring(remain)
						.. [[ girl=]]
						.. tostring(self.ChallengeGirlNum)
						.. [[ gid=]]
						.. tostring(self.CurGirlData and self.CurGirlData.GirlID)
						.. [[ chg=]]
						.. tostring(okC)
						.. [[ skip=]]
						.. tostring(okS)
				)
				return
			end
		end
		nCnt = 0
		local okr, rv = pcall(function()
			return self:HouseRemainingTime(self.ChallengeTimerExample)
		end)
		tcl([[normal-end mode=]] .. tostring(self.GameMode) .. [[ remain=]] .. tostring(rv))
		return fnEnd(self, ...)
	end
end
local function tcApply()
	local E = _G.HouseMiniGameEntrence
	if type(E) ~= [[table]] then
		return
	end
	if type(E.GetCurGameMgr) == [[function]] then
		local ok, m = pcall(E.GetCurGameMgr, E)
		if ok then
			tcPatch(m)
		end
	end
	tcPatch(E.CurGameMgr)
end
pcall(tcApply)
if _G.bMikuTCOpen ~= true and type(UI) == [[table]] and type(UI.Open) == [[function]] then
	_G.bMikuTCOpen = true
	local fnOpen = UI.Open
	UI.Open = function(...)
		local r = table.pack(fnOpen(...))
		pcall(tcApply)
		return table.unpack(r, 1, r.n)
	end
end
if _G.bMikuTCCall ~= true and type(UI) == [[table]] and type(UI.Call2) == [[function]] then
	_G.bMikuTCCall = true
	local fnCall2 = UI.Call2
	UI.Call2 = function(...)
		local r = table.pack(fnCall2(...))
		pcall(tcApply)
		return table.unpack(r, 1, r.n)
	end
end
