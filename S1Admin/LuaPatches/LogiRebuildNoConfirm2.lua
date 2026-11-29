local function mikuRbNoConfirm2()
	local function install()
		local U = rawget(_G, [[UI]])
		if type(U) ~= [[table]] or type(U.Open) ~= [[function]] then
			return false
		end
		local myFn = rawget(_G, [[MikuRbNoConfirm2Fn]])
		if myFn ~= nil and U.Open == myFn then
			return true
		end
		local N1 = string.char(229, 176, 134, 232, 162, 171, 233, 135, 141, 228, 191, 174)
		local N2 = string.char(
			229,
			143,
			150,
			230,
			182,
			136,
			229,
			183,
			178,
			229,
			174,
			154,
			229,
			144,
			145,
			233,
			128,
			137,
			230,
			139,
			169
		)
		local prev = U.Open
		local wrap = function(w, a1, a2, ...)
			local okw, nm = pcall(tostring, w)
			if okw and nm == [[MessageBox]] and type(a1) == [[string]] and type(a2) == [[function]] then
				if string.find(a1, N1, 1, true) or string.find(a1, N2, 1, true) then
					local ok = pcall(a2)
					if ok then
						return
					end
				end
			end
			return prev(w, a1, a2, ...)
		end
		rawset(_G, [[MikuRbNoConfirm2Fn]], wrap)
		U.Open = wrap
		return true
	end
	if install() then
		return
	end
	local UE4 = rawget(_G, [[UE4]])
	if type(UE4) ~= [[table]] or type(UE4.Timer) ~= [[table]] then
		return
	end
	local tries = 0
	local function tick()
		if install() then
			return
		end
		tries = tries - (0 - 1)
		if tries == 300 then
			return
		end
		pcall(function()
			UE4.Timer.Add(1.0, tick)
		end)
	end
	pcall(function()
		UE4.Timer.Add(1.0, tick)
	end)
end
mikuRbNoConfirm2()
return [[ok]]
