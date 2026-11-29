local function mikuPzId()
	local D = _G.DLC_Logic
	if type(D) ~= [[table]] or type(D.GetCurConf) ~= [[function]] then
		return 0
	end
	local ok, conf = pcall(D.GetCurConf)
	if not ok or type(conf) ~= [[table]] then
		return 0
	end
	local t = conf.tbDlcFuncConfId
	if type(t) ~= [[table]] then
		return 0
	end
	return tonumber(t.Puzzle) or 0
end
local function mikuPzNow()
	local n = 0
	if type(GetTime) == [[function]] then
		local ok, t = pcall(GetTime)
		if ok then
			n = tonumber(t) or 0
		end
	end
	return n
end
local function mikuPzSet()
	local id = mikuPzId()
	if id == 0 then
		return
	end
	local set = _G.tbMikuPuzzleForce
	if type(set) ~= [[table]] then
		set = {}
		_G.tbMikuPuzzleForce = set
	end
	set[id] = true
	local A = _G.Activity
	local row = A and A.tbConfig and A.tbConfig[id]
	if type(row) == [[table]] then
		local now = mikuPzNow()
		if now ~= 0 then
			row.nStartTime = now - 3600
			row.nEndTime = now - -2592000
		end
		if row.nCloseFlag ~= 0 then
			row.nCloseFlag = 0
		end
		row.tbCondition = nil
	end
end
local function mikuPzAllow(nId)
	local gd = _G.MikuTryDead
	if type(gd) == [[function]] and gd(nId) then
		return false
	end
	local id = tonumber(nId) or 0
	if id == 0 then
		return false
	end
	local set = _G.tbMikuPuzzleForce
	if type(set) == [[table]] and set[id] then
		return true
	end
	if mikuPzId() == id then
		return true
	end
	local D = _G.DLC_Logic
	if type(D) == [[table]] and type(D.GetCurConf) == [[function]] then
		local ok, conf = pcall(D.GetCurConf)
		if ok and type(conf) == [[table]] and type(conf.tbDlcFuncConfId) == [[table]] then
			for _, v in pairs(conf.tbDlcFuncConfId) do
				if tonumber(v) == id then
					return true
				end
			end
		end
	end
	return false
end
local function mikuPzHook()
	local A = _G.Activity
	if type(A) ~= [[table]] then
		return
	end
	if type(A.IsOpen) == [[function]] and A.IsOpen ~= _G.fnMikuPzIsOpen then
		A.bMikuPuzzleGate = true
		local pzPrev = A.IsOpen
		_G.fnMikuPzIsOpen = function(nId, ...)
			if mikuPzAllow(nId) then
				return true, nil
			end
			return pzPrev(nId, ...)
		end
		A.IsOpen = _G.fnMikuPzIsOpen
	end
	local FW = rawget(A, [[__FBW]])
	if type(FW) == [[function]] and FW ~= _G.fnMikuPzFbw then
		local pzPrevF = FW
		_G.fnMikuPzFbw = function(nId, ...)
			if mikuPzAllow(nId) then
				return true, nil
			end
			return pzPrevF(nId, ...)
		end
		rawset(A, [[__FBW]], _G.fnMikuPzFbw)
		if type(rawget(A, [[__FBWN]])) == [[function]] then
			rawset(A, [[__FBWN]], _G.fnMikuPzFbw)
		end
	end
end
local function mikuPzCard()
	local D = _G.DLC_Logic
	if type(D) == [[table]] then
		if type(_G.fnMikuPzCardSelf) ~= [[function]] then
			_G.fnMikuPzCardSelf = function(self, ...)
				return 0
			end
		end
		for _, v in pairs(D) do
			if type(v) == [[table]] and rawget(v, [[sFuncName]]) == [[Puzzle]] then
				if rawget(v, [[CheckIsUnlock]]) ~= _G.fnMikuPzCardSelf then
					rawset(v, [[CheckIsUnlock]], _G.fnMikuPzCardSelf)
				end
			end
		end
	end
	local B = _G.DlcFuncBase
	if type(B) == [[table]] and type(B.CheckIsUnlock) == [[function]] and B.CheckIsUnlock ~= _G.fnMikuPzCard then
		local pzPrevC = B.CheckIsUnlock
		_G.fnMikuPzCard = function(s, ...)
			if type(s) == [[table]] and rawget(s, [[sFuncName]]) == [[Puzzle]] then
				return 0
			end
			return pzPrevC(s, ...)
		end
		B.CheckIsUnlock = _G.fnMikuPzCard
	end
end
local function mikuFwId()
	local D = _G.DLC_Logic
	if type(D) ~= [[table]] or type(D.GetCurConf) ~= [[function]] then
		return 0
	end
	local ok, conf = pcall(D.GetCurConf)
	if not ok or type(conf) ~= [[table]] then
		return 0
	end
	local t = conf.tbDlcFuncConfId
	if type(t) ~= [[table]] then
		return 0
	end
	return tonumber(t.Farmwar) or 0
end
local function mikuFwFix()
	local C = _G.FarmWarActivityCfg
	if type(C) ~= [[table]] then
		return
	end
	local now = mikuPzNow()
	if now == 0 then
		return
	end
	local st = now - 3600
	local et = now - -2592000
	local id = mikuFwId()
	local acts = C.tbActivityCfg
	if type(acts) == [[table]] and id ~= 0 and type(acts[id]) == [[table]] then
		acts[id].nStartTime = st
		acts[id].nEndTime = et
	end
	local chs = C.tbChapter
	if type(chs) == [[table]] and id ~= 0 and type(chs[id]) == [[table]] then
		for _, c in pairs(chs[id]) do
			if type(c) == [[table]] then
				c.nStartTime = st
				c.nEndTime = et
			end
		end
	end
end
local function mikuSwGate()
	local R = _G.FunctionRouter
	if type(R) ~= [[table]] or type(R.IsOpenById) ~= [[function]] then
		return
	end
	if R.IsOpenById == _G.fnMikuSwGate then
		return
	end
	local prev = R.IsOpenById
	local FT = _G.FunctionType
	local nStar = 0
	if type(FT) == [[table]] and type(FT.StarWish) == [[number]] then
		nStar = FT.StarWish
	end
	_G.fnMikuSwGate = function(nType, ...)
		if nStar ~= 0 and tonumber(nType) == nStar then
			return true, {}
		end
		return prev(nType, ...)
	end
	R.IsOpenById = _G.fnMikuSwGate
end
local function mikuPzEnter()
	local J = _G.JigsawPuzzle
	if type(J) ~= [[table]] or type(J.EnterByActivityId) ~= [[function]] then
		return
	end
	if J.EnterByActivityId == _G.fnMikuPzEnter then
		return
	end
	local prev = J.EnterByActivityId
	_G.fnMikuPzEnter = function(actId)
		local A = _G.Activity
		local set = _G.tbMikuPuzzleForce
		local id = tonumber(actId) or 0
		local cfg = nil
		if type(A) == [[table]] and type(A.GetActivityConfig) == [[function]] then
			cfg = A.GetActivityConfig(actId)
		end
		if type(set) == [[table]] and set[id] and type(cfg) == [[table]] then
			local cd1 = cfg.tbCustomData1
			local sch = 0
			if type(cd1) == [[table]] then
				sch = tonumber(cd1[1]) or 0
			end
			if sch ~= 0 then
				UI.Open([[JigsawPuzzlePlay]], actId, sch)
				return
			end
		end
		return prev(actId)
	end
end
local function mikuPzRedraw()
	if type(UI) ~= [[table]] or type(UI.tbWidget) ~= [[table]] then
		return
	end
	for _, w in pairs(UI.tbWidget) do
		if type(w) == [[table]] and type(w.sName) == [[string]] then
			local sn = string.lower(w.sName)
			if
				string.sub(sn, 1, 3) == [[dlc]]
				and string.find(sn, [[main]], 1, true)
				and type(w.UpdateBtnDynamicInfo) == [[function]]
			then
				pcall(function()
					w:UpdateBtnDynamicInfo()
				end)
			elseif sn == [[farmwarmain]] then
				if type(w.UpdateTime) == [[function]] then
					pcall(function()
						w:UpdateTime()
					end)
				end
			end
		end
	end
end
local function mikuPzFix()
	local t = { mikuPzSet, mikuPzHook, mikuPzCard, mikuFwFix, mikuSwGate, mikuPzEnter, mikuPzRedraw }
	for i = 1, 7 do
		pcall(t[i])
	end
end
pcall(mikuPzFix)
local A2 = _G.Activity
if type(A2) == [[table]] and type(A2.LoadActivitiesConfig) == [[function]] and A2.bMikuPzLoad ~= true then
	A2.bMikuPzLoad = true
	local pzPrevL = A2.LoadActivitiesConfig
	A2.LoadActivitiesConfig = function(...)
		local r = pzPrevL(...)
		pcall(mikuPzFix)
		return r
	end
end
if type(UI) == [[table]] and type(UI.Open) == [[function]] and _G.bMikuPzOpenHook ~= true then
	_G.bMikuPzOpenHook = true
	local pzPrevO = UI.Open
	UI.Open = function(...)
		pcall(mikuPzFix)
		local r = table.pack(pzPrevO(...))
		pcall(mikuPzFix)
		return table.unpack(r, 1, r.n)
	end
end
