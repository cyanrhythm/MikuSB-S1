local function afqfix()
	if not Activityface or not Activityface.CheckDateTime then
		return
	end
	if Activityface.bQuietPatched then
		return
	end
	Activityface.bQuietPatched = true
	local oldCheck = Activityface.CheckDateTime
	Activityface.CheckDateTime = function(InId)
		local raw = MikuRawIsInTime
		if not raw then
			return false
		end
		local cfg = Activityface.GetConfig(InId)
		if not cfg then
			return false
		end
		if not raw(cfg.tStarttime, cfg.tEndtime, GetTime()) then
			return false
		end
		return oldCheck(InId)
	end
	Activityface.tbPopFaceId = {}
	Activityface.bLoginFirst = false
end
afqfix()
