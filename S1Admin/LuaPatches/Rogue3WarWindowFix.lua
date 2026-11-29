local function mikuWarWin()
	if type(_G.Rogue3DScoreModel) ~= [[table]] then
		return
	end
	local M = _G.Rogue3DScoreModel
	if type(M.tbScoreBattle) ~= [[table]] then
		return
	end
	local now = GetTime()
	if type(now) ~= [[number]] or now == 0 then
		return
	end
	local bChanged = false
	for _, c in pairs(M.tbScoreBattle) do
		if type(c) == [[table]] then
			if tonumber(c.nCloseTime) ~= 4102444800 then
				c.nOpenTime = now - 31536000
				c.nCloseTime = 4102444800
				bChanged = true
			end
		end
	end
	if bChanged then
		M.bMikuWarWin = true
	end
end
pcall(mikuWarWin)
if type(_G.Rogue3DScoreModel) == [[table]] and _G.bMikuWarWinHooked ~= true then
	_G.bMikuWarWinHooked = true
	local M = _G.Rogue3DScoreModel
	local oldLoad = M.LoadScoreBattle
	if type(oldLoad) == [[function]] then
		M.LoadScoreBattle = function(...)
			local r = oldLoad(...)
			pcall(mikuWarWin)
			return r
		end
	end
	local oldInit = M.OnInit
	if type(oldInit) == [[function]] then
		M.OnInit = function(...)
			local r = oldInit(...)
			pcall(mikuWarWin)
			return r
		end
	end
end
if type(UI) == [[table]] and type(UI.Open) == [[function]] and _G.bMikuWarWinUI ~= true then
	_G.bMikuWarWinUI = true
	local oldOpen = UI.Open
	UI.Open = function(...)
		pcall(mikuWarWin)
		local r = table.pack(oldOpen(...))
		pcall(mikuWarWin)
		return table.unpack(r, 1, r.n)
	end
end
