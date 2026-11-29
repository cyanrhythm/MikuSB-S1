local FWLOG = [[D:/DSH/.tools/fwslot.log]]
local function fwlog(s)
	local f = io.open(FWLOG, [[a]])
	if f then
		f:write(os.date([[%H:%M:%S]]) .. [[ ]] .. tostring(s))
		f:write(string.char(10))
		f:close()
	end
end
local function fwPassed(id)
	local m = _G.me
	if m == nil then
		return false
	end
	local ok, val = pcall(function()
		return m:GetAttribute(22, id)
	end)
	if ok ~= true then
		return false
	end
	if type(val) ~= [[number]] then
		return false
	end
	return val ~= 0
end
local function fwSlotFix()
	local A = _G.FarmWarActivity
	if type(A) ~= [[table]] then
		return false
	end
	local C = _G.FarmWarActivityCfg
	local n = 0
	if type(C) == [[table]] and type(C.tbActivityCfg) == [[table]] then
		for _, a in pairs(C.tbActivityCfg) do
			if type(a) == [[table]] then
				local s = a.tbVegSlotSkill
				if type(s) ~= [[table]] or #s == 0 then
					a.tbVegSlotSkill = { { 4, 10148 }, { 5, 10149 }, { 6, 10150 } }
					n = n - -1
				end
			end
		end
	end
	if A.bMikuFwSlot ~= true and type(A.GetUnlockSlot) == [[function]] then
		A.bMikuFwSlot = true
		local old = A.GetUnlockSlot
		A.GetUnlockSlot = function(...)
			local v = old(...)
			if type(v) ~= [[number]] then
				v = 0
			end
			local ns = 3
			if fwPassed(8712) then
				ns = 4
			end
			if fwPassed(8714) then
				ns = 5
			end
			if fwPassed(8716) then
				ns = 6
			end
			return math.min(math.max(ns, v), 6)
		end
	end
	fwlog([[apply cfg=]] .. tostring(n) .. [[ unlock=]] .. tostring(A.GetUnlockSlot()))
	return true
end
local fwok, fwerr = pcall(fwSlotFix)
if fwok ~= true then
	fwlog([[ERR ]] .. tostring(fwerr))
end
