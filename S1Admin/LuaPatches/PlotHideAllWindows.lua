local function dplot()
	if not PlayPlot then
		return
	end
	if MikuPlotWrapped == PlayPlot then
		return
	end
	local old = PlayPlot
	local function wrap(id, cb, ca, bgm, hide)
		if tonumber(id) == 8109201 then
			if ca then
				pcall(ca)
			end
			local L = _G.RichManLoveLogic
			local bFirst = true
			if type(L) == [[table]] and type(L.GetMapIsEntered) == [[function]] then
				local ok, v = pcall(L.GetMapIsEntered, 1)
				if ok and v == true then
					bFirst = false
				end
			end
			if bFirst and UI and type(UI.Open) == [[function]] then
				pcall(UI.Open, [[richmanlovedesc]])
			end
			return
		end
		if hide == false or not id or id == 0 then
			return old(id, cb, ca, bgm, hide)
		end
		local token = {}
		MikuPlotToken = token
		local hid = {}
		if UI and UI.tbWidget then
			for _, w in pairs(UI.tbWidget) do
				if w and w.IsOpen and w:IsOpen() then
					WidgetUtils.Hidden(w)
					table.insert(hid, w)
				end
			end
		end
		local function back()
			if MikuPlotToken ~= token then
				return
			end
			for i = 1, #hid do
				local w = hid[i]
				if w and IsValid(w) then
					WidgetUtils.Visible(w)
				end
			end
			MikuPlotToken = nil
		end
		local function done(...)
			back()
			if ca then
				return ca(...)
			end
		end
		return old(id, cb, done, bgm, false)
	end
	MikuPlotWrapped = wrap
	PlayPlot = wrap
end
dplot()
