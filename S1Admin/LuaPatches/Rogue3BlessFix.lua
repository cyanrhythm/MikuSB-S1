local function mikuR3Log(s)
	local ok, f = pcall(io.open, [[D:/DSH/.tools/r3bless.log]], [[a]])
	if ok and f then
		f:write(tostring(s))
		f:write(string.char(10))
		f:close()
	end
end
local function mikuR3Ensure()
	local S = _G.Rogue3DSave
	if type(S) ~= [[table]] then
		return
	end
	if type(S.tbSaveData) ~= [[table]] then
		S.tbSaveData = {}
	end
	if type(S.tbSaveData.cache) ~= [[table]] then
		S.tbSaveData.cache = {}
	end
end
local function mikuR3WrapLoad()
	local S = _G.Rogue3DSave
	if type(S) ~= [[table]] then
		return
	end
	if type(S.Load) ~= [[function]] or _G.bMikuR3LoadWrap == true then
		return
	end
	_G.bMikuR3LoadWrap = true
	local old = S.Load
	S.Load = function(...)
		local r = table.pack(pcall(old, ...))
		mikuR3Ensure()
		if r[1] ~= true then
			mikuR3Log([[Load err: ]] .. tostring(r[2]))
			return nil
		end
		return table.unpack(r, 2, r.n)
	end
end
local function mikuR3WrapGetters()
	local S = _G.Rogue3DSave
	if type(S) ~= [[table]] then
		return
	end
	local names = { [[GetChaosRefreshBuffTotalCount]], [[GetChaosRefreshBuffCurCount]] }
	for _, n in ipairs(names) do
		local key = [[MikuR3G_]] .. n
		if type(S[n]) == [[function]] and _G[key] ~= true then
			_G[key] = true
			local old = S[n]
			S[n] = function(...)
				local ok, v = pcall(old, ...)
				if not ok then
					mikuR3Log(n .. [[ err: ]] .. tostring(v))
					return nil
				end
				return v
			end
		end
	end
end
local function mikuR3BlessHook()
	if type(UI) ~= [[table]] or type(UI.Open) ~= [[function]] or _G.bMikuR3BlessHook == true then
		return
	end
	_G.bMikuR3BlessHook = true
	local oldOpen = UI.Open
	UI.Open = function(...)
		mikuR3Ensure()
		local r = table.pack(oldOpen(...))
		pcall(function()
			local u = UI.GetUI and UI.GetUI([[FightRogueBless]])
			if type(u) ~= [[table]] then
				return
			end
			if u.TotalCount == nil then
				local S = _G.Rogue3DSave
				local n = nil
				if type(S) == [[table]] and type(S.GetChaosRefreshBuffTotalCount) == [[function]] then
					local ok, v = pcall(S.GetChaosRefreshBuffTotalCount, S)
					if ok then
						n = v
					end
				end
				u.TotalCount = n or 1
				mikuR3Log([[TotalCount fallback ]] .. tostring(u.TotalCount))
			end
			if type(u.OnBtnClickGO) == [[function]] and u.bMikuGO ~= true then
				u.bMikuGO = true
				local oldGO = u.OnBtnClickGO
				u.OnBtnClickGO = function(self, ...)
					local ok, err = pcall(oldGO, self, ...)
					if not ok then
						mikuR3Log([[GO err: ]] .. tostring(err))
					end
					return nil
				end
			end
		end)
		return table.unpack(r, 1, r.n)
	end
end
pcall(mikuR3WrapLoad)
pcall(mikuR3WrapGetters)
pcall(mikuR3BlessHook)
mikuR3Ensure()
