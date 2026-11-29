local MOD = [[Task.Extend.ShootScoreMgr]]
local LOG = [[D:/DSH/.tools/_ss_unlock.log]]

local function slog(s)
	local f = io.open(LOG, [[a]])
	if f then
		f:write(tostring(s))
		f:write(string.char(10))
		f:close()
	end
end

local function getMod()
	local m = package.loaded[MOD]
	if type(m) == [[table]] then
		return m
	end
	return nil
end

local function install(m)
	if _G.__ssW == nil then
		_G.__ssW = {}
	end
	local W = _G.__ssW
	if W.mod ~= nil and W.mod ~= m then
		W.lock = nil
	end
	if W.lock == nil then
		local orig = rawget(m, [[LockPlayer]])
		if type(orig) ~= [[function]] then
			return
		end
		local w = function(self, b, ...)
			local r = orig(self, b, ...)
			if b == true then
				_G.__ssPend = 1
			end
			return r
		end
		rawset(m, [[LockPlayer]], w)
		W.lock = w
		W.mod = m
		_G.__ssPend = 1
		slog([[wrap installed]])
	end
end

local function probe()
	local m = getMod()
	if m == nil then
		return
	end
	install(m)
	if _G.__ssPend == 1 and _G.__ssW ~= nil and _G.__ssW.lock ~= nil then
		_G.__ssPend = 0
		local ok = pcall(_G.__ssW.lock, nil, false)
		slog([[unlock ok=]] .. tostring(ok))
	end
end

local function safeProbe()
	pcall(probe)
end

safeProbe()

if _G.__ssHooked == nil then
	_G.__ssHooked = {}
end
local names = {
	[[GetUI]],
	[[OpenInner]],
	[[CloseByName]],
	[[Close]],
	[[ReOpen]],
	[[SafeOpen]],
	[[OpenWithCallback]],
	[[ActiveTop]],
}
if type(UI) == [[table]] then
	for i = 1, #names do
		local nm = names[i]
		local cur = rawget(UI, nm)
		local prev = _G.__ssHooked[nm]
		if prev == nil or cur ~= prev then
			if type(cur) == [[function]] then
				local fn = cur
				local nw = function(...)
					local r = fn(...)
					safeProbe()
					return r
				end
				_G.__ssHooked[nm] = nw
				rawset(UI, nm, nw)
			end
		end
	end
end
