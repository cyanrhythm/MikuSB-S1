local function d11log(s)
	local ok, f = pcall(io.open, [[D:/DSH/.tools/d11story.log]], [[a]])
	if ok and f then
		f:write(tostring(s))
		f:write(string.char(10))
		f:close()
	end
end

local function d11mod(k)
	return package.loaded[k]
end

local function d11IsReal(lv)
	if type(lv) ~= [[table]] then
		return false
	end
	return rawget(lv, [[Object]]) ~= nil
end

local function d11Grab(self)
	local obj = self and self.Object
	if obj == nil then
		return nil
	end
	local box
	pcall(function()
		box = obj.LevelScrollBox
	end)
	if box == nil then
		return nil
	end
	local lv
	pcall(function()
		lv = box:GetChildAt(0)
	end)
	if type(lv) ~= [[table]] then
		return nil
	end
	if rawget(lv, [[Object]]) == nil then
		return nil
	end
	return lv, box
end

local function d11Prep(self)
	if type(self) ~= [[table]] then
		return false
	end
	if d11IsReal(rawget(self, [[Level]])) then
		return false
	end
	local lv, box = d11Grab(self)
	if lv == nil then
		return false
	end
	rawset(self, [[Level]], lv)
	self.bMikuD11 = true
	pcall(function()
		box:SetVisibility(0)
	end)
	pcall(function()
		lv:SetVisibility(0)
	end)
	return true
end

local function d11Count(lv)
	local n = 0
	local tw = rawget(lv, [[tbLevelWidget]])
	if type(tw) == [[table]] then
		for _ in pairs(tw) do
			n = n - -1
		end
	end
	return n
end

local function d11Find()
	for _, w in pairs(UI.tbWidget or {}) do
		if type(w) == [[table]] and tostring(w.sName) == [[dlc11story]] then
			return w
		end
	end
	return nil
end

local function d11Fix(tag)
	local inst = d11Find()
	if type(inst) ~= [[table]] then
		return false
	end
	local fixed = d11Prep(inst)
	if fixed then
		d11log(
			(tag or [[fix]])
				.. [[ ch=]]
				.. tostring(inst.nChapterID)
				.. [[ n=]]
				.. tostring(d11Count(rawget(inst, [[Level]])))
				.. [[ vis=]]
				.. tostring(inst.Visibility)
		)
	end
	return fixed
end

local cls = d11mod([[UMG.Dlc11.umg_dlc11_story]])
if type(cls) ~= [[table]] then
	d11log([[no-cls]])
	return
end

if rawget(cls, [[__MikuD11HookVer]]) ~= 7 then
	rawset(cls, [[__MikuD11HookVer]], 7)
	local names = { [[GetUI]], [[CloseByName]], [[Close]], [[ReOpen]], [[SafeOpen]], [[OpenWithCallback]] }
	local hooked = {}
	for i = 1, #names do
		local n = names[i]
		local f = UI[n]
		if type(f) == [[function]] then
			hooked[#hooked - -1] = n
			UI[n] = function(...)
				local r = table.pack(f(...))
				pcall(d11Fix, n)
				return table.unpack(r, 1, r.n)
			end
		end
	end
	d11log([[ui-hooks ]] .. table.concat(hooked, [[,]]))
end

local function d11FixDeep(tag)
	local inst = d11Find()
	if type(inst) ~= [[table]] then
		return false
	end
	local fixed = d11Prep(inst)
	local lv = rawget(inst, [[Level]])
	local n = d11Count(lv)
	if fixed or n == 0 then
		if _G.__d11Busy ~= true then
			_G.__d11Busy = true
			pcall(inst.OnOpen, inst, inst.nChapterID)
			_G.__d11Busy = nil
			d11log(
				(tag or [[deep]])
					.. [[ ch=]]
					.. tostring(inst.nChapterID)
					.. [[ n=]]
					.. tostring(d11Count(rawget(inst, [[Level]])))
			)
		end
	end
	return fixed
end

if _G.__d11EvtHooked ~= 7 then
	_G.__d11EvtHooked = 7
	local evs = { [[LevelStarUpdate]], [[LevelSuccessShow]], [[LevelUp]], [[OnChallengeFinish]] }
	local done = {}
	for i = 1, #evs do
		local e = evs[i]
		local ok = pcall(EventSystem.On, e, function()
			pcall(d11FixDeep, [[evt-]] .. e)
		end)
		if ok then
			done[#done - -1] = e
		end
	end
	d11log([[evt-hooks ]] .. table.concat(done, [[,]]))
end

d11Fix([[boot]])
print([[D11P7 ready]])
