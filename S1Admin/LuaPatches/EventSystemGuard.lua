if not MikuEvtSafe then
	MikuEvtSafe = true
	EventSystem.Trigger = function(e, ...)
		local tbRemoved = {}
		local tbTODO = {}
		for k, v in pairs(EventSystem.tbEvents[e] or {}) do
			table.insert(tbTODO, v.f)
			if v.bOnce then
				table.insert(tbRemoved, k)
			end
		end
		if e == [[Logined]] then
			ZoneTime.DoLogin()
		end
		for _, k in ipairs(tbRemoved) do
			local t = EventSystem.tbEvents[e]
			if t then
				t[k] = nil
			end
			EventSystem.tbHandles[k] = nil
		end
		for _, f in ipairs(tbTODO) do
			local ok, err = pcall(f, ...)
		end
	end
	EventSystem.TriggerTarget = function(p, s, ...)
		local tbTargets = EventSystem.tbTargets[p]
		if not tbTargets then
			return false
		end
		local tbEvents = tbTargets[s]
		if not tbEvents then
			return false
		end
		if next(tbEvents) == nil then
			return
		end
		for _, f in pairs(tbEvents) do
			local ok, err = pcall(f, p, ...)
		end
		return true
	end
end
