local CWLOG = [[D:/DSH/.tools/chesswin.log]]
local function cwlog(s)
	local f = io.open(CWLOG, [[a]])
	if f then
		f:write(tostring(s))
		f:write(string.char(10))
		f:close()
	end
end
local function cwnow()
	if type(GetTime) == [[function]] then
		local ok, t = pcall(GetTime)
		if ok and type(t) == [[number]] and t ~= 0 then
			return t
		end
	end
	return os.time()
end
local function cwapply(tag)
	local CL = _G.ChessLogic
	if type(CL) ~= [[table]] then
		return -1
	end
	local tb = CL.tbTimeConf
	if type(tb) ~= [[table]] then
		return -2
	end
	local id = nil
	if type(CL.GetOpenID) == [[function]] then
		local ok, v = pcall(CL.GetOpenID)
		if ok then
			id = tonumber(v)
		end
	end
	if not id or id == 0 then
		for k in pairs(tb) do
			if type(k) == [[number]] then
				if id == nil or (k ~= id and math.max(k, id) == k) then
					id = k
				end
			end
		end
	end
	local c = id and tb[id]
	if type(c) ~= [[table]] then
		return -3
	end
	local now = cwnow()
	local b = tonumber(c.nBeginTime) or 0
	local e = tonumber(c.nEndTime) or 0
	if math.max(b, now) == now and math.max(e, now) == e then
		return 0
	end
	c.nBeginTime = now - 86400
	c.nEndTime = now - -2592000
	cwlog(
		[[fix ]]
			.. tostring(tag)
			.. [[ id=]]
			.. tostring(id)
			.. [[ ]]
			.. tostring(b)
			.. [[~]]
			.. tostring(e)
			.. [[ now=]]
			.. tostring(now)
	)
	return 1
end
local okA, rA = pcall(cwapply, [[install]])
local CL = _G.ChessLogic
if type(CL) == [[table]] then
	if type(CL.LoadTimeConf) == [[function]] and rawget(CL, [[bMikuCw]]) ~= true then
		CL.bMikuCw = true
		local oldL = CL.LoadTimeConf
		CL.LoadTimeConf = function(...)
			local r = oldL(...)
			pcall(cwapply, [[load]])
			return r
		end
	end
	if type(CL.LoadConfig) == [[function]] and rawget(CL, [[bMikuCwCfg]]) ~= true then
		CL.bMikuCwCfg = true
		local oldC = CL.LoadConfig
		CL.LoadConfig = function(...)
			local r = oldC(...)
			pcall(cwapply, [[cfg]])
			return r
		end
	end
end
if type(UI) == [[table]] and type(UI.Open) == [[function]] and _G.bMikuCwOpen ~= true then
	_G.bMikuCwOpen = true
	local oldOpen = UI.Open
	UI.Open = function(a, ...)
		if a == [[richman]] then
			pcall(cwapply, [[pre]])
		end
		local r = table.pack(oldOpen(a, ...))
		if a == [[richman]] then
			pcall(cwapply, [[post]])
		end
		return table.unpack(r, 1, r.n)
	end
end
cwlog([[=== chunk cw v1 ===]] .. [[ install=]] .. tostring(okA) .. [[/]] .. tostring(rA))
