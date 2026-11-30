local snowAttr = nil
local lastAb = nil
local prev = nil
local function localAbility()
	local ab = nil
	local ch = nil
	pcall(function()
		local gi = GetGameIns()
		local pc = gi and UE4.UGameplayStatics.GetPlayerController(gi, 0)
		ch = pc and pc:K2_GetPawn()
		ab = ch and ch.Ability
	end)
	if ab == nil then
		pcall(function()
			local gi = GetGameIns()
			ch = gi and UE4.UGameplayStatics.GetPlayerCharacter(gi, 0)
			ab = ch and ch.Ability
		end)
	end
	if ab == nil then
		pcall(function()
			local gi = GetGameIns()
			ch = gi and UE4.UGameplayStatics.GetPlayerPawn(gi, 0)
			ab = ch and ch.Ability
		end)
	end
	return ab, ch
end
local function resolveAttr(ab)
	if snowAttr ~= nil then
		return snowAttr
	end
	local info = UE4.FEmitterInfo()
	local ok = false
	pcall(function()
		UE4.UAbilityComponentBase.LoadEmitterStatic(110210501, info, ab)
		ok = true
	end)
	if ok ~= true then
		return nil
	end
	local g = nil
	pcall(function()
		g = info.AttibuteChangeGrowup
	end)
	if g == nil then
		return nil
	end
	local n = 0
	pcall(function()
		n = g:Num()
	end)
	if n == 0 then
		return nil
	end
	local e = nil
	pcall(function()
		e = g:Get(1)
	end)
	if e == nil then
		return nil
	end
	local a = nil
	pcall(function()
		a = e.AttributeClass
	end)
	if a == nil then
		return nil
	end
	snowAttr = a
	return a
end
local function readAttr(ab, a, bMax)
	local v = nil
	if bMax then
		pcall(function()
			v = ab:GetMaxAttributeValue(a)
		end)
	else
		pcall(function()
			v = ab:GetCurrentValue(a)
		end)
	end
	if type(v) ~= [[number]] then
		return nil
	end
	return v
end
local function addAttr(ab, a, want)
	local cv = UE4.FAttributeChangeValue()
	cv.AttributeClass = a
	cv.ChangeType = UE4.EAttributeChangeType.Add
	cv.Value = want
	local ok = false
	pcall(function()
		ab:ApplyAttributeChange(ab, cv)
		ok = true
	end)
	return ok
end
local function tick()
	local ab, ch = localAbility()
	if ab == nil then
		lastAb = nil
		prev = nil
		snowAttr = nil
		pcall(UE4.Timer.Add, 0.1, tick)
		return
	end
	if ab ~= lastAb then
		lastAb = ab
		prev = nil
		snowAttr = nil
	end
	local tid = nil
	pcall(function()
		tid = ch and ch:GetTemplateID()
	end)
	if tid ~= 1102 then
		prev = nil
		pcall(UE4.Timer.Add, 0.1, tick)
		return
	end
	local a = resolveAttr(ab)
	if a == nil then
		pcall(UE4.Timer.Add, 0.1, tick)
		return
	end
	local cur = readAttr(ab, a, false)
	local mx = readAttr(ab, a, true)
	if cur == nil then
		pcall(UE4.Timer.Add, 0.1, tick)
		return
	end
	if prev ~= nil then
		local d = cur - prev
		if math.max(d, 0) == d and d ~= 0 and math.max(d, 60) ~= d then
			local add = d * 4
			if mx ~= nil and math.max(mx, 0) == mx and mx ~= 0 then
				local room = mx - cur
				if math.max(add, room) == add and add ~= room then
					add = room
				end
			end
			if math.max(add, 0) == add and add ~= 0 then
				addAttr(ab, a, add)
				local cur2 = readAttr(ab, a, false)
				if cur2 ~= nil then
					prev = cur2
				else
					prev = cur
				end
				pcall(UE4.Timer.Add, 0.1, tick)
				return
			end
		end
	end
	prev = cur
	pcall(UE4.Timer.Add, 0.1, tick)
end
pcall(UE4.Timer.Add, 0.1, tick)
