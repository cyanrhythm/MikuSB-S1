local function gtry()
	if not Activity or not Activity.tbConfig then
		return
	end
	if not DLC_Logic or not DLC_Logic.GetCurConf then
		return
	end
	local floor = MIKU_ACT_FLOOR
	local era = MIKU_ACT_ERA
	if MikuTryWin2 and MikuTryWinFloor == floor and MikuTryWinEra == era then
		return
	end
	local conf = DLC_Logic.GetCurConf()
	if not conf or not conf.tbTryID then
		return
	end
	local now = GetTime()
	local off1 = 3600
	local off2 = -2592000
	for _, group in pairs(conf.tbTryID) do
		local rows = Activity.GetTemplateCase(group)
		if rows then
			for _, row in pairs(rows) do
				local nEnd = row.nEndTime
				if nEnd and nEnd ~= -1 and math.max(nEnd, floor) == nEnd then
					local srv = nil
					if Activity.GetOpenTime then
						srv = Activity.GetOpenTime(row.nId)
					end
					if srv and srv ~= 0 then
						row.nStartTime = srv
					else
						row.nStartTime = now - off1
					end
					row.nEndTime = now - off2
					row.tbCondition = {}
				end
			end
		end
	end
	MikuTryWin2 = true
	MikuTryWinFloor = floor
	MikuTryWinEra = era
end
MikuTryApply = gtry
gtry()
if not MikuTryHooked2 then
	MikuTryHooked2 = true
	if DLC_Logic and DLC_Logic.InitFuncObj then
		local oldInit = DLC_Logic.InitFuncObj
		DLC_Logic.InitFuncObj = function(...)
			local r = oldInit(...)
			if MikuTryApply then
				MikuTryApply()
			end
			return r
		end
	end
	if Activity and Activity.LoadActivitiesConfig then
		local oldLoad = Activity.LoadActivitiesConfig
		Activity.LoadActivitiesConfig = function(...)
			MikuTryWin2 = nil
			local r = oldLoad(...)
			if MikuTryApply then
				MikuTryApply()
			end
			return r
		end
	end
end
