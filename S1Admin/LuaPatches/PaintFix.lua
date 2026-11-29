local function p8fix()
	local R = Resource
	if type(R) ~= [[table]] then
		return
	end
	local P = R.tbPainting
	if type(P) ~= [[table]] then
		return
	end
	if P[1210008] ~= nil then
		return
	end
	P[1210008] = {
		id = 1210008,
		define = 12,
		logo = 130010000,
		p1 = 130010001,
		p2 = 130010002,
		p3 = 130010003,
		p4 = 130010004,
		p5 = 130010005,
		p11 = 130010005,
		p6 = 130010006,
	}
end
pcall(p8fix)
if type(UI) == [[table]] and type(UI.Open) == [[function]] and _G.bMikuP8Hook ~= true then
	_G.bMikuP8Hook = true
	local old8 = UI.Open
	UI.Open = function(...)
		pcall(p8fix)
		return old8(...)
	end
end
