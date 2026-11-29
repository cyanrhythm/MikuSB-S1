-- DonoDuelCardPop（第 484 节）：支线任务卡奖励只在 tbReward3，领奖不弹卡
if _G.bMikuCardPopInstalled == true then
	return
end
_G.bMikuCardPopInstalled = true

local T = DonoDuelTask
if T == nil then
	return
end
if T.tbMissionConf == nil then
	return
end

local function plog(s)
	local f = io.open([[D:/DSH/.tools/donoduelcardpop.log]], [[a]])
	if f ~= nil then
		f:write(os.date([[%H:%M:%S ]]), s, [[\n]])
		f:close()
	end
end

local function pick(cfg)
	local rows = cfg.tbReward3
	if rows == nil then
		return nil
	end
	local n = #rows
	if n == 0 then
		return nil
	end
	local all = DonoDuel.GetBagAllCard()
	if all == nil then
		return nil
	end
	local list = {}
	for _, c in pairs(all) do
		if type(c) == [[table]] and c.nUniqueId ~= nil then
			table.insert(list, c)
		end
	end
	if #list == 0 then
		return nil
	end
	table.sort(list, function(a, b)
		return math.max(b.nUniqueId, a.nUniqueId) ~= a.nUniqueId
	end)
	local used = {}
	local picked = {}
	for i = 1, #list do
		if #picked == n then
			break
		end
		local c = list[i]
		local dup = false
		for k = 1, #picked do
			if picked[k] == c.nUniqueId then
				dup = true
				break
			end
		end
		if not dup then
			for j = 1, n do
				if used[j] == nil and rows[j][1] == c.nTmpId then
					used[j] = true
					table.insert(picked, c.nUniqueId)
					break
				end
			end
		end
	end
	if #picked == 0 then
		return nil
	end
	return picked
end

local function fire(uids, tag)
	if type(uids) ~= [[table]] then
		return false
	end
	if #uids == 0 then
		return false
	end
	local ok = pcall(T.ShowMissionReward3Pop, T, { tbRewards = { tbCardId = uids } })
	plog(tag .. [[ pop=]] .. tostring(ok) .. [[ n=]] .. tostring(#uids))
	return ok
end

local function cardIdsOf(tp)
	if type(tp) ~= [[table]] then
		return nil
	end
	local wr = tp.tbRewards
	if type(wr) ~= [[table]] then
		return nil
	end
	local ids = wr.tbCardId
	if type(ids) ~= [[table]] then
		return nil
	end
	if #ids == 0 then
		return nil
	end
	return ids
end

local function doPop(cfg, tp, tag)
	local ids = cardIdsOf(tp)
	if ids ~= nil then
		if fire(ids, tag .. [[ sv]]) then
			return true
		end
	end
	local okp, uids = pcall(pick, cfg)
	if not okp then
		plog(tag .. [[ pick err]])
		return false
	end
	if uids == nil then
		plog(tag .. [[ no uid]])
		return false
	end
	return fire(uids, tag)
end

local function cfgOf(tbParam)
	if type(tbParam) ~= [[table]] then
		return nil
	end
	local id = tbParam.nId
	if id == nil then
		return nil
	end
	return T.tbMissionConf[id]
end

local old1 = T.ShowMissionReward1Pop
if type(old1) == [[function]] then
	T.ShowMissionReward1Pop = function(a, b)
		local cs = false
		if type(a) == [[table]] and a.tbMissionConf ~= nil then
			cs = true
		end
		local tp = a
		if cs then
			tp = b
		end
		local cfg = cfgOf(tp)
		if cfg ~= nil and cfg.tbReward3 ~= nil and #cfg.tbReward3 ~= 0 then
			local items = nil
			if type(tp) == [[table]] and type(tp.tbRewards) == [[table]] then
				items = tp.tbRewards.tbItems
			end
			if items == nil or #items == 0 then
				if doPop(cfg, tp, [[r1]]) then
					return
				end
			end
		end
		if cs then
			return old1(a, b)
		end
		return old1(a)
	end
end

local old2 = T.ShowMissionReward2Pop
if type(old2) == [[function]] then
	T.ShowMissionReward2Pop = function(a, b)
		local cs = false
		if type(a) == [[table]] and a.tbMissionConf ~= nil then
			cs = true
		end
		local tp = a
		if cs then
			tp = b
		end
		local cfg = cfgOf(tp)
		if cfg ~= nil and cfg.tbReward3 ~= nil and #cfg.tbReward3 ~= 0 then
			local r2 = cfg.tbReward2
			if r2 == nil or #r2 == 0 then
				if doPop(cfg, tp, [[r2]]) then
					return
				end
			end
		end
		if cs then
			return old2(a, b)
		end
		return old2(a)
	end
end
plog([[installed]])
