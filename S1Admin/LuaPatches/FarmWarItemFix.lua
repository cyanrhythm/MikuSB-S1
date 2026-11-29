local FILOG = [[D:/DSH/.tools/fwitem.log]]
local function filog(s)
	local f = io.open(FILOG, [[a]])
	if f then
		f:write(os.date([[%H:%M:%S]]) .. [[ ]] .. tostring(s))
		f:write(string.char(10))
		f:close()
	end
end

local fiBusy = false

local function fiAct()
	local A = _G.FarmWarActivity
	if type(A) ~= [[table]] then
		return nil
	end
	local ok, id = pcall(A.GetActivityId)
	if ok and type(id) == [[number]] and id ~= 0 then
		return id
	end
	return nil
end

local function fiSer(t)
	if type(t) ~= [[table]] then
		return tostring(t)
	end
	local out = [[{]]
	for _, cond in ipairs(t) do
		out = out .. [[(]]
		if type(cond) == [[table]] then
			for _, v in ipairs(cond) do
				out = out .. tostring(v) .. [[,]]
			end
		else
			out = out .. tostring(cond)
		end
		out = out .. [[)]]
	end
	return out .. [[}]]
end

local function fiItems(act)
	local C = _G.FarmWarActivityCfg
	if type(C) ~= [[table]] then
		return 0
	end
	if type(C.tbItem) ~= [[table]] then
		return 0
	end
	local tb = C.tbItem[act]
	if type(tb) ~= [[table]] then
		return 0
	end
	local map = {}
	for s, rows in pairs(C.tbItem) do
		if type(rows) == [[table]] then
			for _, r in pairs(rows) do
				if type(r) == [[table]] and r.nTeamOrNot == 1 and type(r.sName) == [[string]] then
					map[r.sName] = 1
				end
			end
		end
	end
	local n = 0
	for _, r in pairs(tb) do
		if type(r) == [[table]] and r.nTeamOrNot == nil and type(r.sName) == [[string]] and map[r.sName] == 1 then
			r.nTeamOrNot = 1
			n = n - -1
		end
	end
	return n
end

local function fiSegs()
	local C = _G.FarmWarActivityCfg
	local ids = {}
	if type(C) ~= [[table]] or type(C.tbLevel) ~= [[table]] then
		return {}
	end
	for id, cfg in pairs(C.tbLevel) do
		if type(id) == [[number]] then
			ids[#ids - -1] = id
		end
	end
	table.sort(ids)
	local segs = {}
	local cur = nil
	local prev = nil
	for _, id in ipairs(ids) do
		if cur == nil or id - prev ~= 1 then
			cur = {}
			segs[#segs - -1] = cur
		end
		cur[#cur - -1] = id
		prev = id
	end
	return segs
end

local function fiMapCond(act, cond)
	if type(cond) ~= [[table]] then
		return cond
	end
	if cond[1] ~= 1 then
		return cond
	end
	local lid = cond[2]
	if type(lid) ~= [[number]] then
		return cond
	end
	local segs = fiSegs()
	local si = nil
	local pos = nil
	for i, seg in ipairs(segs) do
		for j, id in ipairs(seg) do
			if id == lid then
				si = i
				pos = j
			end
		end
	end
	if si == nil or pos == nil then
		return cond
	end
	local dst = segs[act]
	if dst == nil then
		return cond
	end
	local tid = dst[pos]
	if type(tid) ~= [[number]] then
		return cond
	end
	if tid == lid then
		return cond
	end
	return { cond[1], tid }
end

local function fiFixSkill(act, sid)
	local C = _G.FarmWarActivityCfg
	if type(C) ~= [[table]] or type(C.tbSkill) ~= [[table]] then
		return 0
	end
	if type(C.tbSkill[act]) ~= [[table]] then
		C.tbSkill[act] = {}
	end
	local row = C.tbSkill[act][sid]
	if type(row) ~= [[table]] then
		return 0
	end
	if row.nSchedule == act and row.bMikuCondFix == true then
		return 0
	end
	local cp = {}
	for k, v in pairs(row) do
		cp[k] = v
	end
	cp.nSchedule = act
	local uc = {}
	for _, cond in ipairs(row.tbUnlockCondition or {}) do
		uc[#uc - -1] = fiMapCond(act, cond)
	end
	cp.tbUnlockCondition = uc
	cp.bMikuCondFix = true
	local mt = getmetatable(row)
	if mt ~= nil then
		setmetatable(cp, mt)
	end
	C.tbSkill[act][sid] = cp
	return 1
end

local function fiExtreme(act)
	local C = _G.FarmWarActivityCfg
	if type(C) ~= [[table]] then
		return 0
	end
	if type(C.tbExtreme) ~= [[table]] then
		return 0
	end
	local n = 0
	local ss = nil
	local src = nil
	for s, rows in pairs(C.tbExtreme) do
		if type(rows) == [[table]] and s ~= act then
			src = rows
			ss = s
		end
	end
	if C.tbExtreme[act] == nil then
		if src == nil then
			return 0
		end
		local dst = {}
		for _, r in ipairs(src) do
			local ids = {}
			for _, v in ipairs(r.tbSkillID or {}) do
				ids[#ids - -1] = v
			end
			dst[#dst - -1] = {
				nId = r.nId,
				nSchedule = act,
				tbSkillID = ids,
			}
		end
		C.tbExtreme[act] = dst
		if type(C.tbSkill) ~= [[table]] then
			C.tbSkill = {}
		end
		if type(C.tbSkill[act]) ~= [[table]] then
			C.tbSkill[act] = {}
		end
		for _, r in ipairs(dst) do
			for _, sid in ipairs(r.tbSkillID) do
				if C.tbSkill[act][sid] == nil and type(C.tbSkill[ss]) == [[table]] then
					C.tbSkill[act][sid] = C.tbSkill[ss][sid]
				end
			end
		end
		n = n - -1
	end
	if type(C.tbSkill) ~= [[table]] then
		C.tbSkill = {}
	end
	if type(C.tbSkill[act]) ~= [[table]] then
		C.tbSkill[act] = {}
	end
	for _, r in ipairs(C.tbExtreme[act]) do
		for _, sid in ipairs(r.tbSkillID or {}) do
			local ok, v = pcall(fiFixSkill, act, sid)
			if ok and type(v) == [[number]] then
				n = n - -v
			end
		end
	end
	return n
end

local function fiWork(act)
	local C = _G.FarmWarActivityCfg
	local nItem = 0
	local nExt = 0
	local o1, v1 = pcall(fiItems, act)
	if type(v1) == [[number]] then
		nItem = v1
	end
	local o2, v2 = pcall(fiExtreme, act)
	if type(v2) == [[number]] then
		nExt = v2
	end
	local a = nil
	if type(C.tbActivityCfg) == [[table]] then
		a = C.tbActivityCfg[act]
	end
	if type(a) == [[table]] then
		local before = fiSer(a.tbExtremeUnlockTime)
		local dst = fiSegs()[act]
		local tgt = nil
		if dst ~= nil then
			tgt = dst[10]
		end
		if tgt ~= nil then
			a.tbExtremeUnlockTime = { { 1, tgt } }
		else
			local tb = {}
			for _, cond in ipairs(a.tbExtremeUnlockTime or {}) do
				tb[#tb - -1] = fiMapCond(act, cond)
			end
			a.tbExtremeUnlockTime = tb
		end
		local after = fiSer(a.tbExtremeUnlockTime)
		if before ~= after then
			filog([[condmap act=]] .. tostring(act) .. [[ ]] .. before .. [[ to ]] .. after)
		end
	end
	if nItem ~= 0 or nExt ~= 0 then
		filog([[apply act=]] .. tostring(act) .. [[ items=]] .. tostring(nItem) .. [[ extreme=]] .. tostring(nExt))
	end
	return true
end

local function fiApply(act)
	if fiBusy then
		return false
	end
	if type(act) ~= [[number]] then
		act = fiAct()
	end
	if type(act) ~= [[number]] then
		return false
	end
	fiBusy = true
	local ok, r = pcall(fiWork, act)
	fiBusy = false
	return ok
end

local function fiApplyAll()
	if fiBusy then
		return false
	end
	local C = _G.FarmWarActivityCfg
	if type(C) ~= [[table]] then
		return false
	end
	if type(C.tbActivityCfg) ~= [[table]] then
		return false
	end
	fiBusy = true
	for act, a in pairs(C.tbActivityCfg) do
		if type(act) == [[number]] then
			pcall(fiWork, act)
		end
	end
	fiBusy = false
	return true
end

local function fiInstall()
	local U = _G.FarmWarActivityUtils
	if type(U) == [[table]] and U.bMikuItemFix ~= true then
		U.bMikuItemFix = true
		local oldSort = U.GetSortItems
		if type(oldSort) == [[function]] then
			U.GetSortItems = function(a, ...)
				local act = a
				if type(act) ~= [[number]] then
					act = fiAct()
				end
				if type(act) == [[number]] then
					pcall(fiApply, act)
				end
				return oldSort(a, ...)
			end
		end
	end
	local A = _G.FarmWarActivity
	if type(A) == [[table]] and A.bMikuItemFixV2 ~= true then
		A.bMikuItemFixV2 = true
		local oldEx = A.GetExtremeCfg
		if type(oldEx) == [[function]] then
			A.GetExtremeCfg = function(...)
				pcall(fiApplyAll)
				return oldEx(...)
			end
		end
		local oldCk = A.CheckExtremeSkillOpen
		if type(oldCk) == [[function]] then
			A.CheckExtremeSkillOpen = function(...)
				pcall(fiApplyAll)
				return oldCk(...)
			end
		end
	end
	return true
end

local ok2, v2 = pcall(fiInstall)
local ok1, v1 = pcall(fiApply)
filog(
	[[boot v2 fix=]]
		.. tostring(ok1)
		.. [[/]]
		.. tostring(v1)
		.. [[ install=]]
		.. tostring(ok2)
		.. [[/]]
		.. tostring(v2)
)
