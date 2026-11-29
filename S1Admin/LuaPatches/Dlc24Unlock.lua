local function d24fix()
	local ui = UI
	if not ui or type(ui.Open) ~= [[function]] then
		return
	end
	local tbDone = tbMikuD24Done
	if type(tbDone) ~= [[table]] then
		tbDone = {}
		tbMikuD24Done = tbDone
	end
	local tbAllow = tbMikuD24Allow
	if type(tbAllow) ~= [[table]] then
		tbAllow = { Dorm = true, Online = true, Sevendays = true, Dive = true }
		tbMikuD24Allow = tbAllow
	end
	local tbTarget = tbMikuD24Target
	if type(tbTarget) ~= [[table]] then
		tbTarget = { Dorm = [[rolefestivalmain]] }
		tbMikuD24Target = tbTarget
	end
	local oldOpen = tbMikuD24Open
	if type(oldOpen) ~= [[function]] then
		oldOpen = ui.Open
		tbMikuD24Open = oldOpen
	end
	ui.Open = oldOpen
	local function d24log(s)
		local f = io.open([[D:/DSH/.tools/_d24click.txt]], [[a]])
		if f then
			f:write(s)
			f:write([[
]])
			f:close()
		end
	end
	local function d24wrap(inst)
		if type(inst) ~= [[table]] then
			return
		end
		if tbDone[inst] then
			return
		end
		local oldO = inst.OnClickAct
		if type(oldO) ~= [[function]] then
			return
		end
		tbDone[inst] = true
		inst.OnClickAct = function(self, key, ...)
			if tbAllow[key] then
				local tgt = tbTarget[key]
				d24log([[CLICK ]] .. tostring(key) .. [[ target=]] .. tostring(tgt))
				if tgt then
					local ok, err = pcall(oldOpen, tgt)
					d24log([[  open ]] .. tostring(tgt) .. [[ ok=]] .. tostring(ok) .. [[ err=]] .. tostring(err))
				end
				return true
			end
			return oldO(self, key, ...)
		end
	end
	local function d24scan()
		if type(ui.tbWidget) ~= [[table]] then
			return
		end
		for _, v in pairs(ui.tbWidget) do
			if type(v) == [[table]] and type(v.sName) == [[string]] and string.lower(v.sName) == [[dlc24main]] then
				d24wrap(v)
			end
		end
	end
	ui.Open = function(sName, ...)
		local r = table.pack(oldOpen(sName, ...))
		d24scan()
		return table.unpack(r, 1, r.n)
	end
	d24scan()
end
pcall(d24fix)
