local FWLOG = [[D:/DSH/.tools/fwlevel.log]]
local function fwllog(s)
	local f = io.open(FWLOG, [[a]])
	if f then
		f:write(os.date([[%H:%M:%S]]) .. [[ ]] .. tostring(s))
		f:write(string.char(10))
		f:close()
	end
end

local function fwlIsFarmLevel(id)
	if type(id) ~= [[number]] then
		return false
	end
	local L = _G.FarmWarLevel
	if type(L) ~= [[table]] then
		return false
	end
	local tb = L.tbLevel
	if type(tb) ~= [[table]] then
		return false
	end
	if tb[id] == nil then
		return false
	end
	return true
end

local function fwlInstall()
	local M = _G.Map
	if type(M) ~= [[table]] then
		return false
	end
	if M.bMikuFwLevelFix == true then
		return true
	end
	M.bMikuFwLevelFix = true
	local old = M.IsCanOpen
	if type(old) ~= [[function]] then
		return false
	end
	M.IsCanOpen = function(id, ...)
		if fwlIsFarmLevel(id) then
			fwllog([[canopen ]] .. tostring(id))
			return true
		end
		return old(id, ...)
	end
	fwllog([[install]])
	return true
end

local ok, v = pcall(fwlInstall)
fwllog([[boot ]] .. tostring(ok) .. [[/]] .. tostring(v))
