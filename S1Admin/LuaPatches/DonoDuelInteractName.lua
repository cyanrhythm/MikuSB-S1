-- DonoDuelInteractName（第 458/459 节修订）：多诺功能点提示名 和 进入关卡返回值
-- SendOverlapMsg 取 CheckFunctionOpen(id).sName 当提示文案；功能 101 走特殊分支
-- 只回占位表，没有 sName，这里按 id 从 tbFunctionList 补回名字。
-- 同时必须保留第二个返回值：Req_EnterLevel 用 b（完整配置行）判断能否发进入关卡请求。
local function ddname()
	if type(DonoDuelConfig) ~= [[table]] then
		return
	end
	if type(DonoDuelConfig.CheckFunctionOpen) ~= [[function]] then
		return
	end
	if DonoDuelConfig.bMikuFuncNameFix == true then
		return
	end
	DonoDuelConfig.bMikuFuncNameFix = true
	local old = DonoDuelConfig.CheckFunctionOpen
	DonoDuelConfig.CheckFunctionOpen = function(self, id, ...)
		local a, b, c = old(self, id, ...)
		local list = DonoDuelConfig.tbFunctionList
		local conf = list and list[id]
		if type(a) == [[table]] and a.sName == nil and type(conf) == [[table]] then
			if conf.sName then
				a.sName = conf.sName
			end
			if a.sDescription == nil then
				a.sDescription = conf.sDescription
			end
		end
		if b == nil and type(conf) == [[table]] then
			b = conf
		end
		return a, b, c
	end
end
ddname()
if type(UI) == [[table]] and type(UI.Open) == [[function]] and _G.bMikuDdNameHook ~= true then
	_G.bMikuDdNameHook = true
	local o = UI.Open
	UI.Open = function(...)
		pcall(ddname)
		local r = table.pack(o(...))
		pcall(ddname)
		return table.unpack(r, 1, r.n)
	end
end
