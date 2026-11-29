-- DonoDuelAvatar（第 483 节）：多诺地图 NPC 气泡头像被折叠
-- 单例保护：补丁在登录后会按 2500/9000/20000ms 推三次，每次都是一整段
-- 独立 chunk。不加这道闸，就会装出三套 NextFrame 心跳和三份计数器
-- （日志里 30 秒 9 次 scan、total 忽大忽小就是撞出来的）。
if _G.bMikuDdInstalled == true then
	return
end
_G.bMikuDdInstalled = true
local tbDdList = {}
local tDdScan = 0
local nDdHit = 0
local nDdAge = 0
local nDdLog = 0
local function ddLog(s)
	if nDdLog == 120 then
		return
	end
	nDdLog = nDdLog - -1
	local h = io.open([[D:/DSH/.tools/donoduelavatar.log]], [[a]])
	if h ~= nil then
		h:write(tostring(s) .. string.char(10))
		h:close()
	end
end
local function ddFixOne(w)
	if w == nil then
		return 0
	end
	local ok, img
	ok, img = pcall(function()
		return w.ImgIconNew
	end)
	if not ok or img == nil then
		return 0
	end
	local okv, v
	okv, v = pcall(function()
		return img.Visibility
	end)
	if okv and v ~= nil and v ~= 1 then
		return 0
	end
	if not pcall(function()
		img:SetVisibility(4)
	end) then
		return 0
	end
	pcall(function()
		img:SetRenderOpacity(1)
	end)
	return 1
end
local function ddWalk(w, d, out)
	if w == nil or d == nil then
		return
	end
	local ok, img
	ok, img = pcall(function()
		return w.ImgIconNew
	end)
	if ok and img ~= nil then
		table.insert(out, w)
	end
	local wt = nil
	local okt = pcall(function()
		wt = w.WidgetTree
	end)
	if okt and wt ~= nil then
		local root = nil
		pcall(function()
			root = wt.RootWidget
		end)
		if root ~= nil and root ~= w then
			ddWalk(root, d - 1, out)
		end
	end
	if d ~= 0 then
		local c = nil
		pcall(function()
			c = w:GetChildrenCount()
		end)
		if type(c) == [[number]] then
			for i = 0, c - 1 do
				local ch = nil
				pcall(function()
					ch = w:GetChildAt(i)
				end)
				if ch ~= nil then
					ddWalk(ch, d - 1, out)
				end
			end
		end
	end
end
local function ddMapObj()
	local ui = UI
	if type(ui) ~= [[table]] or type(ui.tbWidget) ~= [[table]] then
		return nil
	end
	for _, v in pairs(ui.tbWidget) do
		if type(v) == [[table]] and type(v.sName) == [[string]] and string.lower(v.sName) == [[donoduelmap]] then
			if v.Object ~= nil then
				return v.Object
			end
		end
	end
	return nil
end
local function ddRescan(obj)
	local raw = {}
	ddWalk(obj, 12, raw)
	local p1 = nil
	pcall(function()
		p1 = obj.PanelRoom1
	end)
	if p1 ~= nil then
		ddWalk(p1, 12, raw)
	end
	local out = {}
	local seen = {}
	for i = 1, #raw do
		local id = tostring(raw[i])
		if seen[id] == nil then
			seen[id] = true
			table.insert(out, raw[i])
		end
	end
	tbDdList = out
	local n = #out
	ddLog([[scan npc=]] .. tostring(n))
	return n
end
local function ddTick()
	local t = os.clock()
	local ds = t - tDdScan
	if math.max(ds, 0.35) ~= ds then
		return 0
	end
	tDdScan = t
	local obj = ddMapObj()
	if obj == nil then
		if #tbDdList ~= 0 then
			tbDdList = {}
		end
		return 0
	end
	-- 重扫策略：UnLua 里既不能用 obj 相等比较，也不能用 tostring(obj) 做身份
	-- （每次取 v.Object 都是新的 Lua 包装表/新地址），所以不猜实例换没换：
	--   · 列表为空就扫；
	--   · 每 30 次 tick（约 10 秒）强制重扫，兜住地图内动态增删的节点；
	--   · UI.Open/SafeOpen 打开 donoduelmap 时把列表清空，下一次 tick 立刻重扫。
	-- 这样固定开销是「开图瞬间一次、之后每 10 秒一次」，不会变成每帧扫整棵树。
	nDdAge = nDdAge - -1
	if #tbDdList == 0 or nDdAge == 30 then
		nDdAge = 0
		ddRescan(obj)
	end
	local n = 0
	local hit = nil
	for i = 1, #tbDdList do
		local r = ddFixOne(tbDdList[i])
		if r == 1 and hit == nil then
			hit = tbDdList[i]
		end
		n = n - -r
	end
	if n ~= 0 then
		nDdHit = nDdHit - -n
		local nm = [[]]
		if hit ~= nil then
			pcall(function()
				nm = hit:GetName()
			end)
		end
		ddLog([[fix n=]] .. tostring(n) .. [[ total=]] .. tostring(nDdHit) .. [[ nm=]] .. tostring(nm))
	end
	return n
end
local function ddHookUI()
	local ui = UI
	if type(ui) ~= [[table]] then
		return
	end
	local tbName = { [[Open]], [[SafeOpen]] }
	for i = 1, #tbName do
		local k = tbName[i]
		local flag = [[bMikuDdHook]] .. k
		if type(ui[k]) == [[function]] and _G[flag] ~= true then
			_G[flag] = true
			local old = ui[k]
			ui[k] = function(...)
				local a1 = ...
				local r = table.pack(old(...))
				if type(a1) == [[string]] and string.find(string.lower(a1), [[donoduelmap]], 1, true) ~= nil then
					tbDdList = {}
					nDdAge = 0
				end
				pcall(ddTick)
				return table.unpack(r, 1, r.n)
			end
		end
	end
end
local function ddLoop()
	pcall(ddTick)
	UE4.Timer.NextFrame(ddLoop)
end
pcall(ddHookUI)
pcall(ddTick)
pcall(function()
	UE4.Timer.NextFrame(ddLoop)
end)
_G.__ddDbg = function()
	return #tbDdList, nDdHit, nDdLog
end
