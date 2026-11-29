local function mikuRbNoCb()
	local P = package
	if type(P) ~= [[table]] or type(P.loaded) ~= [[table]] then
		return
	end
	if type(UI) ~= [[table]] or type(UI.Open) ~= [[function]] then
		return
	end
	if _G.MikuRbNoCbFn == UI.Open then
		return
	end
	local NEEDLE = string.char(229, 176, 134, 232, 162, 171, 233, 135, 141, 228, 191, 174)
	local prev = UI.Open
	local wrap = function(w, a1, a2, ...)
		if type(a1) == [[string]] and type(a2) == [[function]] then
			if string.find(a1, NEEDLE, 1, true) then
				local okw, nm = pcall(tostring, w)
				if okw and nm == [[MessageBox]] then
					local ok = pcall(a2)
					if ok then
						return
					end
				end
			end
		end
		return prev(w, a1, a2, ...)
	end
	_G.MikuRbNoCbFn = wrap
	UI.Open = wrap
end
mikuRbNoCb()
