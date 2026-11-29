local A283LOG = [[D:/DSH/.tools/_act283.log]]
local function a283log(s)
	local f = io.open(A283LOG, [[a]])
	if f then
		f:write(tostring(s))
		f:write(string.char(10))
		f:close()
	end
end
local function a283clear()
	local A = _G.Activity
	if type(A) ~= [[table]] then
		return 0
	end
	local n = 0
	if type(A.tbConfig) == [[table]] then
		local c = A.tbConfig[283]
		if type(c) == [[table]] and type(c.tbCondition) == [[table]] then
			c.tbCondition = {}
			n = n - -1
		end
	end
	if type(A.tbClassConfig) == [[table]] and type(A.tbClassConfig.free_items) == [[table]] then
		for _, r in ipairs(A.tbClassConfig.free_items) do
			if type(r) == [[table]] and tonumber(r.nId) == 283 and type(r.tbCondition) == [[table]] then
				r.tbCondition = {}
				n = n - -1
			end
		end
	end
	return n
end
local function a283hook()
	local A = _G.Activity
	if type(A) ~= [[table]] or type(A.IsOpen) ~= [[function]] then
		return 0
	end
	if A.bMiku283 == true then
		return 0
	end
	local a283Prev = A.IsOpen
	A.IsOpen = function(nId, ...)
		if tonumber(nId) == 283 then
			return true
		end
		return a283Prev(nId, ...)
	end
	A.bMiku283 = true
	return 1
end
local function a283pin(obj)
	if type(obj) ~= [[table]] then
		return 0
	end
	obj.sFuncName = [[Nita]]
	obj.sFuncKey = [[dlc27Nita]]
	obj.GetFuncConfigId = function(o)
		return 283
	end
	obj.OnGetFuncConfigId = function(o)
		return 283
	end
	obj.CheckIsUnlock = function(o)
		return 0
	end
	obj.OnCheckIsUnlock = function(o)
		return true
	end
	obj.GetTimeInfo = function(o)
		local now = os.time()
		return { now - 86400, now - -5184000, now - -5184000 }
	end
	obj.OnGetTimeInfo = function(o)
		local now = os.time()
		return { now - 86400, now - -5184000, now - -5184000 }
	end
	return 1
end
local function a283obj()
	local Dl = _G.DLC_Logic
	if type(Dl) ~= [[table]] then
		return 0
	end
	local o = Dl.Nita
	if type(o) ~= [[table]] then
		o = {}
		Dl.Nita = o
	end
	a283pin(o)
	local n = 1
	local N = _G.DlcFuncNita
	if type(N) == [[table]] then
		N.GetFuncConfigId = function(obj)
			return 283
		end
		N.OnGetFuncConfigId = function(obj)
			return 283
		end
		N.OnGetTimeInfo = function(obj)
			local now = os.time()
			return { now - 86400, now - -5184000, now - -5184000 }
		end
		if type(N.OnOpenFunc) == [[function]] and N.bMiku283Wrap ~= true then
			N.bMiku283Wrap = true
			local prevOpen = N.OnOpenFunc
			N.OnOpenFunc = function(self, ...)
				a283pin(self)
				return prevOpen(self, ...)
			end
			n = n - -1
		end
	end
	return n
end
local function a283win()
	local now = os.time()
	return now - 86400, now - -5184000
end
local function a283unlock()
	local N = _G.DlcFuncNita
	if type(N) ~= [[table]] then
		return 0
	end
	if N.bMiku283Open == true then
		return 0
	end
	N.bMiku283Open = true
	local prevU = N.OnCheckIsUnlock
	if type(prevU) == [[function]] then
		N.OnCheckIsUnlock = function(obj, a2)
			if type(obj) ~= [[table]] then
				return true
			end
			if obj.sFuncName == [[Nita]] or obj.sFuncKey == [[dlc27Nita]] then
				return true
			end
			return prevU(obj, a2)
		end
	end
	local prevT = N.OnGetTimeInfo
	if type(prevT) == [[function]] then
		N.OnGetTimeInfo = function(obj, a2)
			if type(obj) == [[table]] and (obj.sFuncName == [[Nita]] or obj.sFuncKey == [[dlc27Nita]]) then
				local st, et = a283win()
				return { st, et, et }
			end
			return prevT(obj, a2)
		end
	end
	return 1
end
local function a283state()
	local Dl = _G.DLC_Logic
	if type(Dl) ~= [[table]] or type(Dl.CheckIsUnlock) ~= [[function]] then
		return 0
	end
	if Dl.bMiku283State == true then
		return 0
	end
	Dl.bMiku283State = true
	local prevS = Dl.CheckIsUnlock
	Dl.CheckIsUnlock = function(a, b)
		local key = a
		if type(a) == [[table]] then
			key = a.sFuncName
		end
		if key == [[Nita]] then
			local fs = Dl.FuncState
			if type(fs) == [[table]] and fs.Open ~= nil then
				return fs.Open
			end
			return 0
		end
		return prevS(a, b)
	end
	return 1
end
local function a283open()
	local Dl = _G.DLC_Logic
	if type(Dl) ~= [[table]] or type(Dl.OpenFunc) ~= [[function]] then
		return 0
	end
	if Dl.bMiku283OpenFn == true then
		return 0
	end
	Dl.bMiku283OpenFn = true
	local prevO = Dl.OpenFunc
	Dl.OpenFunc = function(a, ...)
		if a == [[Nita]] then
			a283obj()
			if type(Dl.Nita) == [[table]] then
				a283pin(Dl.Nita)
			end
		end
		return prevO(a, ...)
	end
	return 1
end
local function a283base()
	local B = _G.DlcFuncBase
	if type(B) ~= [[table]] or type(B.CheckIsUnlock) ~= [[function]] then
		return 0
	end
	if B.bMiku283Base == true then
		return 0
	end
	B.bMiku283Base = true
	local prevC = B.CheckIsUnlock
	B.CheckIsUnlock = function(self, a2)
		if type(self) == [[table]] and (self.sFuncName == [[Nita]] or self.sFuncKey == [[dlc27Nita]]) then
			local Dl = _G.DLC_Logic
			local fs = nil
			if type(Dl) == [[table]] then
				fs = Dl.FuncState
			end
			if type(fs) == [[table]] and fs.Open ~= nil then
				return fs.Open, nil
			end
			return 0, nil
		end
		return prevC(self, a2)
	end
	return 1
end
local function a283gate()
	local B = _G.DlcFuncBase
	if type(B) ~= [[table]] or type(B.OpenFunc) ~= [[function]] then
		return 0
	end
	if B.bMiku283Gate == true then
		return 0
	end
	B.bMiku283Gate = true
	local prevO = B.OpenFunc
	B.OpenFunc = function(self, ...)
		local k = [[ ]]
		local nm = [[ ]]
		pcall(function()
			k = tostring(self.sFuncKey)
		end)
		pcall(function()
			nm = tostring(self.sFuncName)
		end)
		if k == [[dlc27Nita]] or nm == [[Nita]] then
			pcall(a283pin, self)
			local Dl = _G.DLC_Logic
			if type(Dl) == [[table]] and type(Dl.SetFirstCheck) == [[function]] then
				pcall(Dl.SetFirstCheck, self.sFuncKey)
			end
			if type(self.OnOpenFunc) == [[function]] then
				return self:OnOpenFunc(...)
			end
			return
		end
		return prevO(self, ...)
	end
	return 1
end
local function a283btn()
	local B = _G.uw_dlc27_main_btn
	if type(B) ~= [[table]] or type(B.Init) ~= [[function]] then
		return 0
	end
	if B.bMiku283Btn == true then
		return 0
	end
	B.bMiku283Btn = true
	local prevI = B.Init
	B.Init = function(self, ...)
		local r = prevI(self, ...)
		if type(self) == [[table]] and self.sFuncName == [[Nita]] then
			local W = _G.WidgetUtils
			if type(W) == [[table]] then
				pcall(function()
					if self.Lock then
						W.Collapsed(self.Lock)
					end
				end)
				pcall(function()
					if self.PanelContent then
						W.SetWidgetGray(self.PanelContent, false)
					end
				end)
				pcall(function()
					if self.Tips then
						W.Collapsed(self.Tips)
					end
				end)
			end
		end
		return r
	end
	return 1
end
local function a283tpl()
	local T = _G.uw_activity_template31
	if type(T) ~= [[table]] then
		return 0
	end
	if T.bMiku283Tpl == true then
		return 0
	end
	T.bMiku283Tpl = true
	local prevL = T.ShowLock
	if type(prevL) == [[function]] then
		T.ShowLock = function(self, ...)
			if type(self) == [[table]] and tonumber(self.nActivityId) == 283 then
				self.nReceiveTime = 0
			end
			return prevL(self, ...)
		end
	end
	local prevO = T.ShowOpen
	if type(prevO) == [[function]] then
		T.ShowOpen = function(self, ...)
			if type(self) == [[table]] and tonumber(self.nActivityId) == 283 then
				self.nReceiveTime = 0
			end
			return prevO(self, ...)
		end
	end
	return 1
end
local function a283init()
	local Dl = _G.DLC_Logic
	if type(Dl) ~= [[table]] or Dl.bMikuNita283 == true then
		return 0
	end
	Dl.bMikuNita283 = true
	if type(Dl.InitFuncObj) == [[function]] then
		local prevI = Dl.InitFuncObj
		Dl.InitFuncObj = function(...)
			local r = prevI(...)
			a283obj()
			a283clear()
			a283open()
			a283base()
			a283gate()
			return r
		end
	end
	return 1
end
local function a283load()
	local A = _G.Activity
	if type(A) ~= [[table]] or A.bMiku283Load == true then
		return 0
	end
	A.bMiku283Load = true
	if type(A.LoadActivitiesConfig) == [[function]] then
		local prevL = A.LoadActivitiesConfig
		A.LoadActivitiesConfig = function(...)
			local r = prevL(...)
			a283clear()
			a283obj()
			a283open()
			a283base()
			a283gate()
			return r
		end
	end
	return 1
end
local a283oc, a283nc = pcall(a283clear)
local a283oh, a283nh = pcall(a283hook)
local a283oo, a283no = pcall(a283obj)
local a283ou, a283nu = pcall(a283unlock)
local a283os, a283ns = pcall(a283state)
local a283ox, a283nx = pcall(a283base)
local a283og, a283ng = pcall(a283gate)
local a283of, a283nf = pcall(a283open)
local a283ob, a283nb = pcall(a283btn)
local a283ot, a283nt = pcall(a283tpl)
local a283oi, a283ni = pcall(a283init)
local a283ol, a283nl = pcall(a283load)
a283log(
	[[enter clear=]]
		.. tostring(a283oc)
		.. [[/]]
		.. tostring(a283nc)
		.. [[ hook=]]
		.. tostring(a283oh)
		.. [[/]]
		.. tostring(a283nh)
		.. [[ obj=]]
		.. tostring(a283oo)
		.. [[/]]
		.. tostring(a283no)
		.. [[ unlock=]]
		.. tostring(a283ou)
		.. [[/]]
		.. tostring(a283nu)
		.. [[ state=]]
		.. tostring(a283os)
		.. [[/]]
		.. tostring(a283ns)
		.. [[ base=]]
		.. tostring(a283ox)
		.. [[/]]
		.. tostring(a283nx)
		.. [[ gate=]]
		.. tostring(a283og)
		.. [[/]]
		.. tostring(a283ng)
		.. [[ open=]]
		.. tostring(a283of)
		.. [[/]]
		.. tostring(a283nf)
		.. [[ btn=]]
		.. tostring(a283ob)
		.. [[/]]
		.. tostring(a283nb)
		.. [[ tpl=]]
		.. tostring(a283ot)
		.. [[/]]
		.. tostring(a283nt)
		.. [[ init=]]
		.. tostring(a283oi)
		.. [[/]]
		.. tostring(a283ni)
		.. [[ load=]]
		.. tostring(a283ol)
		.. [[/]]
		.. tostring(a283nl)
)
