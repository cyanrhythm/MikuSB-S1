local function ddspawn()
	if not DonoDuel or not DonoDuel.LoadForStarPos then
		return
	end
	if DonoDuel.bSpawnPatched then
		return
	end
	DonoDuel.bSpawnPatched = true
	local LOG = [[D:/DSH/.tools/dd_spawn.log]]
	local function lg(s)
		local f = io.open(LOG, [[a]])
		if f then
			f:write(os.date([[%H:%M:%S ]]) .. s .. string.char(10))
			f:close()
		end
	end
	local function ddok(p)
		if type(p) ~= [[table]] then
			return false
		end
		if type(p.tbPos) ~= [[table]] then
			return false
		end
		if p.tbPos[1] == nil then
			return false
		end
		if p.tbPos[3] == nil then
			return false
		end
		return true
	end
	local function ddkey()
		local k = nil
		pcall(function()
			k = string.format([[Dono_PlayerPos_%d_%d]], me:Id(), DonoDuel:GetActId())
		end)
		return k
	end
	local function ddread()
		local k = ddkey()
		if not k then
			return nil
		end
		local s = nil
		pcall(function()
			s = UE4.UUserSetting.GetString(k)
		end)
		if type(s) ~= [[string]] then
			return nil
		end
		local t = nil
		pcall(function()
			t = json.decode(s)
		end)
		if ddok(t) then
			return t
		end
		return nil
	end
	local function ddlvl()
		local v = 0
		pcall(function()
			v = DonoDuel:GetLevelID() or 0
		end)
		return v
	end
	local function dddef()
		DonoDuel.tbInitPlayerPos = { tbPos = { -1705, 0, 168 }, tbRot = { 0, 0, 0 } }
		return DonoDuel.tbInitPlayerPos
	end
	local function ddwrap(t, n, fn)
		if type(t) ~= [[table]] then
			return
		end
		local old = t[n]
		if type(old) ~= [[function]] then
			return
		end
		t[n] = function(...)
			return fn(old, ...)
		end
	end
	ddwrap(DonoDuel, [[SaveInitPlayerPos]], function(old, self, tb)
		if ddlvl() ~= 0 then
			return
		end
		if type(tb) == [[table]] then
			DonoDuel.tbMikuBasePos = tb
		end
		return old(self, tb)
	end)
	ddwrap(DonoDuel, [[DoEnterDonoMap]], function(old, ...)
		if ddlvl() == 0 and ddok(DonoDuel.tbInitPlayerPos) then
			DonoDuel.tbMikuBasePos = DonoDuel.tbInitPlayerPos
			lg([[enter rogue base=]] .. tostring(json.encode(DonoDuel.tbMikuBasePos)))
		end
		DonoDuel.bMikuExitRogue = false
		return old(...)
	end)
	ddwrap(DonoDuelRogue, [[Req_EnterLevel]], function(old, ...)
		DonoDuel.bMikuExitRogue = false
		return old(...)
	end)
	ddwrap(DonoDuelRogue, [[Req_LevelSettlement]], function(old, ...)
		DonoDuel.bMikuExitRogue = true
		lg([[req settlement lvl=]] .. tostring(ddlvl()))
		return old(...)
	end)
	ddwrap(DonoDuel, [[LoadForStarPos]], function(old, self, ...)
		local lvl = ddlvl()
		if lvl ~= 0 and not DonoDuel.bMikuExitRogue then
			lg([[star skip lvl=]] .. tostring(lvl))
			return old(self, ...)
		end
		DonoDuel.bMikuExitRogue = false
		local p = DonoDuel.tbMikuBasePos
		if not ddok(p) then
			p = ddread()
		end
		if ddok(p) then
			DonoDuel.tbInitPlayerPos = p
		end
		if not ddok(DonoDuel.tbInitPlayerPos) then
			dddef()
		end
		lg([[star base lvl=]] .. tostring(lvl) .. [[ pos=]] .. tostring(json.encode(DonoDuel.tbInitPlayerPos)))
		return old(self, ...)
	end)
	ddwrap(DonoDuel, [[LoadInitPlayerPos]], function(old, self, ...)
		pcall(old, self, ...)
		if not ddok(DonoDuel.tbInitPlayerPos) then
			local p = ddread()
			if ddok(p) then
				DonoDuel.tbInitPlayerPos = p
			end
		end
		if not ddok(DonoDuel.tbInitPlayerPos) then
			return dddef()
		end
		return DonoDuel.tbInitPlayerPos
	end)
	lg([[spawn patch ready]])
end
ddspawn()
