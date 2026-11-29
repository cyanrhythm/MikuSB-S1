local GWLOG = [[D:/DSH/.tools/fwgrow.log]]
local function gwlog(s)
	local f = io.open(GWLOG, [[a]])
	if f then
		f:write(os.date([[%H:%M:%S]]) .. [[ ]] .. tostring(s))
		f:write(string.char(10))
		f:close()
	end
end
local function gwFix()
	local C = _G.FarmWarActivityCfg
	if type(C) ~= [[table]] then
		return 0
	end
	local tb = C.tbDevelop
	if type(tb) ~= [[table]] then
		return 0
	end
	local n = 0
	for _, rows in pairs(tb) do
		if type(rows) == [[table]] then
			for _, r in pairs(rows) do
				if type(r) == [[table]] and r.nVegOrNot == nil then
					if r.nType == 1 then
						r.nVegOrNot = 2
					else
						r.nVegOrNot = 1
					end
					n = n - -1
				end
			end
		end
	end
	return n
end
local function gwInstall()
	local gname = [[UMG.FarmWar.umg_farmwar_grow]]
	local G = package.loaded[gname]
	if type(G) ~= [[table]] then
		return false
	end
	if G.bMikuGrow == true then
		return true
	end
	G.bMikuGrow = true
	local oldOpen = G.OnOpen
	if type(oldOpen) == [[function]] then
		G.OnOpen = function(self, ...)
			pcall(gwFix)
			return oldOpen(self, ...)
		end
	end
	local oldGet = G.GetGrowPlants
	if type(oldGet) == [[function]] then
		G.GetGrowPlants = function(self, ...)
			pcall(gwFix)
			return oldGet(self, ...)
		end
	end
	return true
end
local a, b = pcall(gwFix)
local c, d = pcall(gwInstall)
gwlog([[fix=]] .. tostring(a) .. [[/]] .. tostring(b) .. [[ install=]] .. tostring(c) .. [[/]] .. tostring(d))
