-- LoginGuard: the stock login flow opens umg_common_connection (full screen
-- spinner over the lobby) and closes it when the async preload finishes. If a
-- preloaded package is missing from the paks, that callback never fires and the
-- spinner stays forever over an otherwise usable lobby.
-- Guard: once the lobby widget (main) is open and the connection overlay has
-- stayed open for 8 seconds, close it with UI.CloseByName and log the event.
local LOG = [[D:/DSH/.tools/loginguard.log]]
local function lg(s)
	local f = io.open(LOG, [[a]])
	if f then
		f:write(os.date([[%H:%M:%S]]))
		f:write([[ ]])
		f:write(tostring(s))
		f:write(string.char(10))
		f:close()
	end
end
local lgAt = 0
local function lgScan()
	local U = UI
	if type(U) ~= [[table]] then
		return
	end
	local tb = U.tbWidget
	if type(tb) ~= [[table]] then
		return
	end
	local conn = nil
	local bMain = false
	for _, w in pairs(tb) do
		if type(w) == [[table]] then
			local sn = w.sName
			if type(sn) == [[string]] then
				if sn == [[connection]] and w.__bOpen == true then
					conn = w
				end
				if sn == [[main]] and w.__bOpen == true then
					bMain = true
				end
			end
		end
	end
	if conn == nil then
		return
	end
	if bMain ~= true then
		return
	end
	local t = os.clock()
	if type(conn.nMikuSeen) ~= [[number]] then
		conn.nMikuSeen = t
		return
	end
	local dt = t - conn.nMikuSeen
	if math.max(dt, 8) ~= dt then
		return
	end
	conn.nMikuSeen = nil
	if type(U.CloseByName) == [[function]] then
		pcall(U.CloseByName, [[connection]])
	end
	lg([[closed connection overlay after ]] .. tostring(math.floor(dt)) .. [[s]])
end
local function lgTick()
	local t = os.clock()
	local dt = t - lgAt
	if math.max(dt, 1) ~= dt then
		return
	end
	lgAt = t
	pcall(lgScan)
end
local tbLgHk = {}
local function lgHook()
	local oh, om, oc = debug.gethook()
	if type(oh) == [[function]] and tbLgHk[oh] == true then
		return
	end
	local n = oc
	if type(n) ~= [[number]] then
		n = 20000
	end
	if n == 0 then
		n = 20000
	end
	local m = om
	if type(m) ~= [[string]] then
		m = [[]]
	end
	local chain = function()
		if type(oh) == [[function]] then
			pcall(oh)
		end
		lgTick()
	end
	tbLgHk[chain] = true
	pcall(debug.sethook, chain, m, n)
end
pcall(lgScan)
pcall(lgHook)
