local function dlcwinfix()
	if not DLC_Logic or not DLC_Logic.GetCurConf then
		return
	end
	if DLC_Logic.bCurWinPatched then
		return
	end
	DLC_Logic.bCurWinPatched = true
	local oldGet = DLC_Logic.GetCurConf
	DLC_Logic.GetCurConf = function(...)
		local conf = oldGet(...)
		if conf then
			local now = GetTime()
			local off1 = 3600
			local off2 = -2592000
			conf.nEnterStartTime = now - off1
			conf.nCloseEndTime = now - off2
		end
		return conf
	end
end
dlcwinfix()
