local function gtwfix()
	if not IsInTime then
		return
	end
	local floor = MIKU_ACTIVATION_FLOOR
	local era = MIKU_ACT_ERA
	if MikuGlobalTimePatched and MikuGlobalEraFloor == floor and MikuGlobalEraId == era then
		return
	end
	MikuGlobalTimePatched = true
	MikuGlobalEraFloor = floor
	MikuGlobalEraId = era
	local old = MikuRawIsInTime or IsInTime
	MikuRawIsInTime = old
	IsInTime = function(nStart, nEnd, nNow)
		if old(nStart, nEnd, nNow) then
			return true
		end
		if not nEnd or nEnd == -1 or nEnd == 0 then
			return false
		end
		if floor ~= 0 and math.max(nEnd, floor) ~= nEnd then
			return false
		end
		local t = nNow or GetTime()
		if old(-1, nEnd, t) then
			return false
		end
		return true
	end
	if Activity and Activity.LoadActivitiesConfig and Activity.bMikuEraReset ~= era then
		Activity.bMikuEraReset = era
		Activity.LoadActivitiesConfig()
	end
end
gtwfix()
