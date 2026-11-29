local function mikuTryNow()
	local t = 0
	pcall(function()
		t = GetTime()
	end)
	if type(t) ~= [[number]] then
		t = 0
	end
	return t
end
local tbMikuEraGate = {}
tbMikuEraGate[33] = { 2 }
tbMikuEraGate[34] = { 2 }
tbMikuEraGate[100] = { 7 }
tbMikuEraGate[101] = { 7 }
tbMikuEraGate[102] = { 7 }
tbMikuEraGate[390] = { 33, 36 }
tbMikuEraGate[602] = { 33, 36 }
tbMikuEraGate[283] = { 27 }
tbMikuEraGate[69] = {}
tbMikuEraGate[71] = { 27 }
tbMikuEraGate[80] = {}
tbMikuEraGate[88] = {}
tbMikuEraGate[108] = {}
tbMikuEraGate[112] = {}
tbMikuEraGate[120] = {}
tbMikuEraGate[148] = {}
tbMikuEraGate[150] = {}
tbMikuEraGate[164] = {}
tbMikuEraGate[171] = {}
tbMikuEraGate[172] = {}
tbMikuEraGate[38] = {}
local function mikuTryEra()
	local e = tonumber(_G.MikuDmEra)
	if e ~= nil then
		return e
	end
	return 0
end
local function mikuTryDead(nId)
	local id = tonumber(nId)
	if id == nil then
		return false
	end
	local list = tbMikuEraGate[id]
	if list == nil then
		return false
	end
	local era = mikuTryEra()
	for i = 1, #list do
		if list[i] == era then
			return false
		end
	end
	return true
end
_G.MikuTryDead = mikuTryDead
local function mikuTryAllowed(nId)
	local id = tonumber(nId)
	if id == nil then
		return false
	end
	if tbMikuEraGate[id] == nil then
		return false
	end
	return not mikuTryDead(id)
end
local function mikuTryFixRow(row, now)
	if type(row) ~= [[table]] then
		return
	end
	row.nStartTime = now - 3600
	row.nEndTime = now - -2592000
	if (tonumber(row.nCloseFlag) or 0) ~= 0 then
		row.nCloseFlag = 0
	end
	row.tbCondition = nil
end
local function mikuTryFixCfg()
	local A = _G.Activity
	if type(A) ~= [[table]] then
		return
	end
	local now = mikuTryNow()
	if now == 0 then
		return
	end
	for id, _ in pairs(tbMikuEraGate) do
		if not mikuTryDead(id) then
			local tb = A.tbConfig
			if type(tb) == [[table]] and type(tb[id]) == [[table]] then
				mikuTryFixRow(tb[id], now)
			end
			local mg = A.tbModelGroup
			if type(mg) == [[table]] and type(mg[id]) == [[table]] then
				for _, row in pairs(mg[id]) do
					if type(row) == [[table]] and tonumber(row.nId) == id then
						mikuTryFixRow(row, now)
					end
				end
			end
		end
	end
end
local function mikuTryFilterCases(A, gid, rows)
	local out = {}
	local gateGroup = gid ~= nil and tbMikuEraGate[gid] ~= nil
	for i = 1, #rows do
		local row = rows[i]
		local rid = nil
		if type(row) == [[table]] then
			rid = tonumber(row.nId)
		end
		if rid == nil and type(row) == [[table]] then
			rid = tonumber(row.id)
		end
		local drop = false
		if rid ~= nil and mikuTryDead(rid) then
			drop = true
		end
		if gateGroup and (rid == nil or tbMikuEraGate[rid] == nil) then
			drop = true
		end
		if not drop then
			out[#out - -1] = row
		end
	end
	if #out ~= 0 then
		return out
	end
	if gid ~= nil and tbMikuEraGate[gid] ~= nil then
		local mg = A.tbModelGroup
		if type(mg) == [[table]] and type(mg[gid]) == [[table]] then
			for _, row in pairs(mg[gid]) do
				local rid = tonumber(type(row) == [[table]] and row.nId)
				if rid ~= nil and mikuTryAllowed(rid) then
					out[#out - -1] = row
				end
			end
		end
	end
	return out
end
local function mikuTryHide()
	pcall(mikuTryFixCfg)
	local A = _G.Activity
	if type(A) ~= [[table]] then
		return
	end
	if type(A.IsOpen) == [[function]] and (_G.fnMikuTryIsOpen == nil or A.IsOpen ~= _G.fnMikuTryIsOpen) then
		local prevIsOpen = A.IsOpen
		local fnOpen = function(nId, ...)
			if mikuTryAllowed(nId) then
				return true
			end
			if mikuTryDead(nId) then
				return false
			end
			return prevIsOpen(nId, ...)
		end
		_G.fnMikuTryIsOpen = fnOpen
		A.IsOpen = fnOpen
	end
	local FW = rawget(A, [[__FBW]])
	if type(FW) == [[function]] and (_G.fnMikuTryFbw == nil or FW ~= _G.fnMikuTryFbw) then
		local prevFbw = FW
		local fnFbw = function(nId, ...)
			if mikuTryAllowed(nId) then
				return true
			end
			if mikuTryDead(nId) then
				return false
			end
			return prevFbw(nId, ...)
		end
		_G.fnMikuTryFbw = fnFbw
		rawset(A, [[__FBW]], fnFbw)
		if type(rawget(A, [[__FBWN]])) == [[function]] then
			rawset(A, [[__FBWN]], fnFbw)
		end
	end
	if type(A.GetCaseByGroup) == [[function]] and (_G.fnMikuTryCase == nil or A.GetCaseByGroup ~= _G.fnMikuTryCase) then
		local prevCase = A.GetCaseByGroup
		local fnCase = function(nId, ...)
			local gid = tonumber(nId)
			if gid ~= nil and tbMikuEraGate[gid] ~= nil and mikuTryDead(gid) then
				return {}
			end
			local r = prevCase(nId, ...)
			if type(r) ~= [[table]] then
				return r
			end
			return mikuTryFilterCases(A, gid, r)
		end
		_G.fnMikuTryCase = fnCase
		A.GetCaseByGroup = fnCase
	end
	if
		type(A.GetSortAllGroup) == [[function]] and (_G.fnMikuTrySort == nil or A.GetSortAllGroup ~= _G.fnMikuTrySort)
	then
		local prevSort = A.GetSortAllGroup
		local fnSort = function(...)
			pcall(mikuTryHide)
			local r = prevSort(...)
			if type(r) ~= [[table]] then
				return r
			end
			local now = mikuTryNow()
			local out = {}
			local have = {}
			for i = 1, #r do
				local e = r[i]
				local id = e
				if type(e) == [[table]] then
					id = e[1]
				end
				local gid = tonumber(id)
				local keep = true
				if gid ~= nil and tbMikuEraGate[gid] ~= nil then
					if mikuTryDead(gid) then
						keep = false
					end
				else
					local cfg = A.GetActivityConfig(id)
					if type(cfg) == [[table]] and cfg.sClass == [[gacha_try]] and now ~= 0 then
						local dead = false
						if math.max(now - (cfg.nEndTime or 0), 0) ~= 0 then
							dead = true
						end
						local okg, rows = pcall(A.GetCaseByGroup, gid)
						if okg and type(rows) == [[table]] and #rows ~= 0 then
							local alive = false
							for j = 1, #rows do
								local rj = rows[j]
								local ej = 0
								if type(rj) == [[table]] then
									ej = tonumber(rj.nEndTime) or 0
								end
								if ej == 0 or math.max(now - ej, 0) == 0 then
									alive = true
								end
							end
							if alive then
								dead = false
							end
						end
						if dead then
							keep = false
						end
					end
				end
				if keep then
					out[#out - -1] = e
					if gid ~= nil then
						have[gid] = true
					end
				end
			end
			for id, _ in pairs(tbMikuEraGate) do
				if mikuTryAllowed(id) then
					local cfg = A.GetActivityConfig(id)
					local gid = id
					local idx = 0
					if type(cfg) == [[table]] then
						gid = tonumber(cfg.nGroupId) or id
						idx = tonumber(cfg.nIndex) or 0
					end
					if not have[gid] then
						have[gid] = true
						out[#out - -1] = { gid, idx }
					end
				end
			end
			return out
		end
		_G.fnMikuTrySort = fnSort
		A.GetSortAllGroup = fnSort
	end
end
local function mikuTryHideGT()
	local G = _G.GachaTry
	if type(G) ~= [[table]] or type(G.IsGachaTryAvalible) ~= [[function]] then
		return
	end
	if _G.fnMikuTryAval ~= nil and G.IsGachaTryAvalible == _G.fnMikuTryAval then
		return
	end
	local prevAval = G.IsGachaTryAvalible
	local fnAval = function(nId, ...)
		if mikuTryAllowed(nId) then
			return true
		end
		if mikuTryDead(nId) then
			return false
		end
		return prevAval(nId, ...)
	end
	_G.fnMikuTryAval = fnAval
	G.IsGachaTryAvalible = fnAval
end
mikuTryHide()
mikuTryHideGT()
local function mikuTryHookOpen()
	if type(UI) ~= [[table]] or type(UI.Open) ~= [[function]] then
		return
	end
	if _G.fnMikuTryUiOpen ~= nil and UI.Open == _G.fnMikuTryUiOpen then
		return
	end
	local prevUiOpen = UI.Open
	local fnUi = function(...)
		pcall(mikuTryHide)
		pcall(mikuTryHideGT)
		local r = table.pack(prevUiOpen(...))
		pcall(mikuTryHide)
		return table.unpack(r, 1, r.n)
	end
	_G.fnMikuTryUiOpen = fnUi
	UI.Open = fnUi
end
mikuTryHookOpen()
