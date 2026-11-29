-- DonoDuelGuide64107（第 466/467 节）：让星级提升教程等到首通奖励到账之后
local function ddgfirst()
	local v = 0
	pcall(function()
		v = me:GetAttribute(185, 602)
	end)
	return v ~= 0
end
local function ddgcheck()
	if type(GuideLogic) ~= [[table]] then
		return
	end
	local fun = GuideLogic.tbCheckFun
	if type(fun) ~= [[table]] then
		return
	end
	fun.MikuDonoFirstReward = ddgfirst
end
local function ddgcfg()
	if type(GuideLogic) ~= [[table]] then
		return
	end
	local tb = GuideLogic.tbConfig
	if type(tb) ~= [[table]] then
		return
	end
	local c = tb[64107]
	if type(c) ~= [[table]] then
		return
	end
	if c.bMiku64107Fix == true then
		return
	end
	c.bMiku64107Fix = true
	c.tbCheckEx = { { [[MikuDonoFirstReward]], {} } }
end
local function ddgopen()
	if type(GuideLogic) ~= [[table]] or type(GuideLogic.OpenAppointGuide) ~= [[function]] then
		return
	end
	if GuideLogic.bMikuAppointGate == true then
		return
	end
	GuideLogic.bMikuAppointGate = true
	local old = GuideLogic.OpenAppointGuide
	GuideLogic.OpenAppointGuide = function(id, ...)
		if tonumber(id) == 64107 and not ddgfirst() then
			return
		end
		return old(id, ...)
	end
end
local function ddgdrop()
	if type(UI) ~= [[table]] or type(UI.Open) ~= [[function]] then
		return
	end
	if UI.bMikuDropHook == true then
		return
	end
	UI.bMikuDropHook = true
	local oldOpen = UI.Open
	UI.Open = function(a, ...)
		local r = table.pack(oldOpen(a, ...))
		pcall(function()
			local n = tostring(type(a) == [[table]] and a.sName or a)
			if n == [[DonoduelDrop]] then
				local w = UI.GetUI and UI.GetUI([[DonoduelDrop]])
				if type(w) == [[table]] and type(w.OnClose) == [[function]] and w.bMikuDropClose ~= true then
					w.bMikuDropClose = true
					local oc = w.OnClose
					w.OnClose = function(self, ...)
						local rr = oc(self, ...)
						pcall(function()
							if ddgfirst() and GuideLogic.CanOpenGuide(64107) then
								GuideLogic.OpenAppointGuide(64107)
							end
						end)
						return rr
					end
				end
			end
		end)
		return table.unpack(r, 1, r.n)
	end
end
local function ddgall()
	ddgcheck()
	ddgcfg()
	ddgopen()
	ddgdrop()
end
ddgall()
if type(GuideLogic) == [[table]] and type(GuideLogic.LoadConf) == [[function]] and _G.bMiku64107Hook ~= true then
	_G.bMiku64107Hook = true
	local oldLoad = GuideLogic.LoadConf
	GuideLogic.LoadConf = function(...)
		local r = oldLoad(...)
		pcall(ddgall)
		return r
	end
end
