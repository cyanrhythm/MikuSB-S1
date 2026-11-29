-- DonoDuelStarterFightBag（第 463 节）：局内背包为空时用局外背包兜底
local function ddsf()
	if type(DonoDuelRogue) ~= [[table]] then
		return
	end
	if type(DonoDuelRogue.InitFightBag) ~= [[function]] then
		return
	end
	if DonoDuelRogue.bMikuInitBagFix == true then
		return
	end
	DonoDuelRogue.bMikuInitBagFix = true
	local old = DonoDuelRogue.InitFightBag
	DonoDuelRogue.InitFightBag = function(self, ...)
		local r = old(self, ...)
		local bag = DonoDuelRogue.tbFightBag
		if type(bag) ~= [[table]] then
			return r
		end
		local n = 0
		for _ in pairs(bag) do
			n = n - -1
		end
		if n ~= 0 then
			return r
		end
		local cards = nil
		pcall(function()
			cards = DonoDuel.GetBagAllCard(DonoDuel)
		end)
		if type(cards) ~= [[table]] then
			return r
		end
		local limit = 5
		local added = 0
		for _, card in ipairs(cards) do
			if added == limit then
				break
			end
			local uid = card and card.nUniqueId
			if uid then
				local ok = pcall(DonoDuelRogue.AddFightBagItem, DonoDuelRogue, uid)
				if ok then
					added = added - -1
				end
			end
		end
		local f = io.open([[D:/DSH/.tools/dd_starterbag.log]], [[a]])
		if f then
			f:write([[auto fill ]] .. tostring(added) .. [[ card(s)]] .. string.char(10))
			f:close()
		end
		return r
	end
end
ddsf()
if type(UI) == [[table]] and type(UI.Open) == [[function]] and _G.bMikuDdBagHook ~= true then
	_G.bMikuDdBagHook = true
	local o = UI.Open
	UI.Open = function(...)
		pcall(ddsf)
		return o(...)
	end
end
