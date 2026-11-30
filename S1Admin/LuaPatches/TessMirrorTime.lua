if _G.bMikuTessMirror == true then
	return
end
_G.bMikuTessMirror = true
local frame = 0
local seenT = {}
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
							m = ch.Ability:FindModifierByID(1117401)
						end)
						if m ~= nil then
							local last = seenT[ch]
							if last == nil then
								last = -100
							end
							local gap = frame - last
							seenT[ch] = frame
							if math.max(gap, 6) == gap then
								pcall(function()
									m:FreshRemainingTime(999)
								end)
							end
						end
					end
				end
			end
		end
	end
	pcall(UE4.Timer.Add, 0.5, tick)
end
pcall(UE4.Timer.Add, 0.5, tick)
