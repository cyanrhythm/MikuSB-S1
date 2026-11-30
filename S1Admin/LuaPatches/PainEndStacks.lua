if _G.bMikuPainEndDriver == true then
	return
end
_G.bMikuPainEndDriver = true
local frame = 0
local lastSeen = -100
local cnt = 0
local function tick()
	frame = frame - -1
	local pc = nil
	pcall(function()
		pc = UE4.UGameplayStatics.GetPlayerController(GetGameIns(), 0)
	end)
	if pc ~= nil then
		local chars = nil
		pcall(function()
			chars = pc:GetPlayerCharacters()
		end)
		if chars ~= nil then
			local tb = nil
			pcall(function()
				tb = chars:ToTable()
			end)
			if type(tb) == [[table]] then
				for i = 1, #tb do
					local ch = tb[i]
					if ch ~= nil and ch.Ability ~= nil then
						local m = nil
						pcall(function()
							m = ch.Ability:FindModifierByID(1104303)
						end)
						if m ~= nil then
							if math.max(frame - lastSeen, 6) == (frame - lastSeen) then
								cnt = 0
							end
							lastSeen = frame
							pcall(function()
								m:SetMaxOverlaid(99999)
							end)
							cnt = cnt - -1
							local target = cnt * 20
							if math.min(target, 99999) ~= target then
								target = 99999
							end
							pcall(function()
								m:SetCurOverlaid(target)
							end)
						end
					end
				end
			end
		end
	end
	pcall(UE4.Timer.Add, 0.1, tick)
end
pcall(UE4.Timer.Add, 0.1, tick)
