local LOG = [[D:/DSH/.tools/wishyears.log]]
local function wy(s)
	local ok, f = pcall(io.open, LOG, [[a]])
	if ok and f then
		f:write(tostring(s))
		f:write(string.char(10))
		f:close()
	end
end
local B = _G.BirthdayMail
if type(B) ~= [[table]] then
	local ld = package.loaded
	if type(ld) == [[table]] then
		local t = ld([[Activity.BirthdayMail]])
		if type(t) == [[table]] then
			B = t
		end
	end
end
if type(B) ~= [[table]] then
	wy([[no BirthdayMail module]])
	return
end
local function wyFill()
	local conf = rawget(B, [[tbWishMailConf]])
	if type(conf) ~= [[table]] then
		return 0
	end
	local base = rawget(conf, 2026)
	if type(base) ~= [[table]] then
		return 0
	end
	local n = 0
	for y = 2027, 2126 do
		if rawget(conf, y) == nil then
			local row = {}
			for k, v in pairs(base) do
				row[k] = v
			end
			row.Id = y
			row.nStartTime = os.time({
				year = y,
				month = 1,
				day = 1,
				hour = 0,
				min = 0,
				sec = 0,
			})
			row.nEndTime = os.time({
				year = y - -1,
				month = 1,
				day = 1,
				hour = 0,
				min = 0,
				sec = 0,
			})
			row.nPeriodTime = 90
			row.nIcon = 110100013
			rawset(conf, y, row)
			n = n - -1
		end
	end
	return n
end
if rawget(B, [[bMikuWishYears]]) ~= true then
	rawset(B, [[bMikuWishYears]], true)
	local oldInit = rawget(B, [[Init]])
	if type(oldInit) == [[function]] then
		local fnInit = function(...)
			local r1, r2, r3 = oldInit(...)
			pcall(wyFill)
			return r1, r2, r3
		end
		rawset(B, [[Init]], fnInit)
	end
end
local okf, nf = pcall(wyFill)
wy([[fill ok=]] .. tostring(okf) .. [[ n=]] .. tostring(nf))
local c2 = rawget(B, [[tbWishMailConf]])
local r27 = rawget(c2, 2027)
local r126 = rawget(c2, 2126)
wy([[2027=]] .. tostring(r27 and r27.Id) .. [[ 2126=]] .. tostring(r126 and r126.Id))
