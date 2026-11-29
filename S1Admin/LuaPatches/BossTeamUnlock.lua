local LOG = [[F:/OfflineLibrary/SnowBreakS1/S1/Client_User_Data/Saved/Logs/miku_bossteam.log]]
local function lg(s)
	local f = io.open(LOG, [[a]])
	if f then
		f:write(tostring(s))
		f:write(string.char(10))
		f:close()
	end
end
local seen = {}
local function lockable(B)
	B.CheckCardIsLock = function()
		return false
	end
	B.CanFight = function()
		return true
	end
	B.CheckCard = function()
		return false
	end
	B.CheckWeapon = function()
		return false
	end
	B.CheckSupporter = function()
		return false
	end
end
local function patch()
	local names = { [[BossLogic]], [[BossPvpLogic]], [[SeasonBossLogic]] }
	for i = 1, #names do
		local nm = names[i]
		local B = _G[nm]
		if type(B) == [[table]] then
			lockable(B)
			if seen[nm] ~= B then
				seen[nm] = B
				lg([[bossteamunlock | patched ]] .. nm)
			end
		end
	end
end
local function tick()
	pcall(patch)
	pcall(UE4.Timer.Add, 1.0, tick)
end
pcall(patch)
pcall(UE4.Timer.Add, 1.0, tick)
lg([[bossteamunlock | installed]])
