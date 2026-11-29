local function mikuS2cNoiseRec(k)
	if type(_G.tbMikuS2cNoise) ~= [[table]] then
		_G.tbMikuS2cNoise = {}
	end
	local s = tostring(k)
	_G.tbMikuS2cNoise[s] = (_G.tbMikuS2cNoise[s] or 0) - -1
end
local function mikuS2cMount(tb)
	if type(tb) ~= [[table]] then
		return
	end
	local mt = getmetatable(tb)
	if type(mt) ~= [[table]] then
		mt = {}
		setmetatable(tb, mt)
	end
	if _G.fnMikuS2cIndex ~= nil and mt.__index == _G.fnMikuS2cIndex then
		return
	end
	local fn = function(t, k)
		local noop = function() end
		rawset(t, k, noop)
		pcall(mikuS2cNoiseRec, k)
		return noop
	end
	mt.__index = fn
	_G.fnMikuS2cIndex = fn
end
local function mikuS2cSilent()
	if type(s2c) ~= [[table]] then
		return
	end
	mikuS2cMount(s2c.tbCmds)
	if type(s2c.Register) ~= [[function]] then
		return
	end
	if s2c.Register == _G.fnMikuS2cReg then
		return
	end
	local prevReg = s2c.Register
	local fnReg = function(cmd, fn)
		if type(cmd) == [[string]] and type(fn) == [[function]] then
			mikuS2cMount(s2c.tbCmds)
			rawset(s2c.tbCmds, cmd, fn)
			return
		end
		return prevReg(cmd, fn)
	end
	_G.fnMikuS2cReg = fnReg
	s2c.Register = fnReg
end
mikuS2cSilent()
