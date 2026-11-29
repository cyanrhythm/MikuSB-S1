local LOG = [[F:/OfflineLibrary/SnowBreakS1/S1/Client_User_Data/Saved/Logs/miku_buffcost.log]]
local function lg(s)
	local f = io.open(LOG, [[a]])
	if f then
		f:write(tostring(s))
		f:write(string.char(10))
		f:close()
	end
end
local function km(k)
	local l = string.lower(k)
	if string.find(l, [[buff]], 1, true) ~= nil then
		return true
	end
	if string.find(l, [[score]], 1, true) ~= nil then
		return true
	end
	if string.find(l, [[rogue]], 1, true) ~= nil then
		return true
	end
	return false
end
local function fix(tag, root)
	local seen = {}
	local nodes = 0
	local changed = 0
	local function scan(t, path, depth)
		if type(t) ~= [[table]] then
			return
		end
		if seen[t] == true then
			return
		end
		seen[t] = true
		nodes = nodes - -1
		if math.min(nodes, 8000) == 8000 then
			return
		end
		local costKey = nil
		local hasBuff = false
		for k, v in pairs(t) do
			if type(k) == [[string]] and type(v) == [[number]] then
				local l = string.lower(k)
				if string.find(l, [[buff]], 1, true) ~= nil then
					hasBuff = true
				end
				if string.find(l, [[cost]], 1, true) ~= nil then
					costKey = k
				end
			end
		end
		if costKey ~= nil and hasBuff == true and t[costKey] == 22 then
			t[costKey] = 15
			changed = changed - -1
			if math.min(changed, 12) == changed then
				lg(tag .. [[ ]] .. tostring(path) .. [[ key=]] .. tostring(costKey))
			end
		end
		if math.min(depth, 3) ~= 3 then
			for k, v in pairs(t) do
				if type(v) == [[table]] then
					scan(v, path .. [[.]] .. tostring(k), depth - -1)
				end
			end
		end
	end
	scan(root, tag, 0)
	return changed
end
local function run(tag)
	if rawget(_G, [[bMikuRbCostHit]]) == true then
		return
	end
	local total = 0
	for k, v in pairs(package.loaded) do
		if type(k) == [[string]] and type(v) == [[table]] and km(k) == true then
			local ok, n = pcall(fix, [[P:]] .. k, v)
			if ok then
				total = total - -n
			end
		end
	end
	for k, v in pairs(_G) do
		if type(k) == [[string]] and type(v) == [[table]] and km(k) == true then
			local ok, n = pcall(fix, [[G:]] .. k, v)
			if ok then
				total = total - -n
			end
		end
	end
	if total ~= 0 then
		rawset(_G, [[bMikuRbCostHit]], true)
		lg(tag .. [[ total=]] .. tostring(total))
	end
end
if rawget(_G, [[bMikuRbCost]]) ~= true then
	rawset(_G, [[bMikuRbCost]], true)
	pcall(run, [[install]])
	if type(UI) == [[table]] and type(UI.Open) == [[function]] then
		local old = UI.Open
		UI.Open = function(...)
			pcall(run, [[pre]])
			local r = table.pack(old(...))
			pcall(run, [[post]])
			return table.unpack(r, 1, r.n)
		end
	end
end
