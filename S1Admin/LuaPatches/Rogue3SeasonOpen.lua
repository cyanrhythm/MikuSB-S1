local function mikuSeasonFix()
	if type(_G.Rogue3DLogic) ~= [[table]] then
		return
	end
	local L = Rogue3DLogic
	if type(L.tbSeason) ~= [[table]] then
		return
	end
	local pick = L.tbSeason[#L.tbSeason]
	if type(pick) ~= [[table]] then
		pick = nil
		for _, v in pairs(L.tbSeason) do
			if type(v) == [[table]] and v.nType == L.SeasonType.ScoreModel then
				pick = v
			end
		end
	end
	if type(pick) ~= [[table]] then
		return
	end
	local now = GetTime()
	if type(now) ~= [[number]] or now == 0 then
		return
	end
	local off1 = 86400
	local off2 = -2592000
	pick.nStartTime = now - off1
	pick.nEndTime = now - off2
	_G.MikuSeasonPick = pick
	if type(_G.MikuSeasonOrig) ~= [[function]] then
		_G.MikuSeasonOrig = L.CheckSeasonOpenConfig
	end
	local orig = _G.MikuSeasonOrig
	if type(orig) == [[function]] and L.CheckSeasonOpenConfig ~= _G.MikuSeasonWrap then
		local wrapped = function()
			local cfg, tip = orig()
			if cfg ~= nil then
				return cfg, tip
			end
			return _G.MikuSeasonPick, tip
		end
		L.CheckSeasonOpenConfig = wrapped
		_G.MikuSeasonWrap = wrapped
	end
end
pcall(mikuSeasonFix)
if type(UI) == [[table]] and type(UI.Open) == [[function]] and _G.bMikuSeasonHook ~= true then
	_G.bMikuSeasonHook = true
	local oldOpen = UI.Open
	UI.Open = function(...)
		pcall(mikuSeasonFix)
		local r = table.pack(oldOpen(...))
		pcall(mikuSeasonFix)
		return table.unpack(r, 1, r.n)
	end
end
