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
		end
	end
end
local function tick()
	pcall(patch)
	pcall(UE4.Timer.Add, 1.0, tick)
end
pcall(patch)
pcall(UE4.Timer.Add, 1.0, tick)
