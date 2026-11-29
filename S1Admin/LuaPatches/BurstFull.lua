local LOG = [[F:/OfflineLibrary/SnowBreakS1/S1/Client_User_Data/Saved/Logs/miku_burst.log]]
local function lg(s)
	local f = io.open(LOG, [[a]])
	if f then
		f:write(tostring(s))
		f:write(string.char(10))
		f:close()
	end
end
local function localAbility()
	local ab = nil
	pcall(function()
		local gi = GetGameIns()
		local pc = gi and UE4.UGameplayStatics.GetPlayerController(gi, 0)
		local ch = pc and pc:K2_GetPawn()
		ab = ch and ch.Ability
	end)
	if ab == nil then
		pcall(function()
			local gi = GetGameIns()
			local ch = gi and UE4.UGameplayStatics.GetPlayerCharacter(gi, 0)
			ab = ch and ch.Ability
		end)
	end
	if ab == nil then
		pcall(function()
			local gi = GetGameIns()
			local p = gi and UE4.UGameplayStatics.GetPlayerPawn(gi, 0)
			ab = p and p.Ability
		end)
	end
	return ab
end
local function tick()
	local ab = localAbility()
	if ab ~= nil then
		local attr = nil
		pcall(function()
			attr = ab:GetAbilityAttributeFromString([[CharacterEnergy]])
		end)
		if attr ~= nil then
			local mx = nil
			local cur = nil
			pcall(function()
				mx = ab:GetMaxAttributeValue(attr)
			end)
			pcall(function()
				cur = ab:GetCurrentValue(attr)
			end)
			if type(mx) == [[number]] and type(cur) == [[number]] and math.max(mx, 0) == mx and mx ~= 0 then
				if math.max(mx, cur) == mx and cur ~= mx then
					local cv = UE4.FAttributeChangeValue()
					cv.AttributeClass = attr
					cv.ChangeType = UE4.EAttributeChangeType.Add
					cv.Value = mx - cur
					pcall(function()
						ab:ApplyAttributeChange(ab, cv)
					end)
				end
			end
		end
	end
	pcall(UE4.Timer.Add, 0.3, tick)
end
pcall(UE4.Timer.Add, 0.3, tick)
lg([[burstfull | installed]])
