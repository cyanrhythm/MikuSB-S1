local function applyAll()
	local pc = nil
	pcall(function()
		pc = UE4.UGameplayStatics.GetPlayerController(GetGameIns(), 0)
	end)
	if pc == nil then
		return
	end
	local chars = nil
	pcall(function()
		chars = pc:GetPlayerCharacters()
	end)
	if chars == nil then
		return
	end
	local tb = nil
	pcall(function()
		tb = chars:ToTable()
	end)
	if type(tb) ~= [[table]] then
		return
	end
	local L = UE4.FVector(0, 0, 0)
	for i = 1, #tb do
		local ch = tb[i]
		if ch ~= nil and ch.Ability ~= nil then
			local has = false
			pcall(function()
				has = ch.Ability:IsModifierExist(3205004)
			end)
			if has ~= true then
				pcall(function()
					UE4.UModifier.MakeModifier(3205004, ch.Ability, ch.Ability, ch.Ability, nil, L, L)
				end)
			end
		end
	end
end
local function tick()
	pcall(applyAll)
	pcall(UE4.Timer.Add, 1.0, tick)
end
pcall(UE4.Timer.Add, 1.0, tick)
