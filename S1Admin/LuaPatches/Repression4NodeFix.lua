-- Repression4NodeFix：复施黎明战幕地图上「临时阵地」小节点不显示。
-- 现象：地图只有 3 个大图标（闪击/驻防/重装战线），Dot*_* 小节点恒为 Collapsed，
--       看起来像缺关卡；其实右侧面板能正常打开，功能没坏。
-- 真因（第 413 节实测）：节点显隐由 umg_repression4_main.UpdateInfo 负责，
--       它对每格调 WidgetUtils.Visible(Dot..i.._..j)；本构建里这些
--       GameCanvasPanel 容器带进场动画，Visible 走了动画事件分支后直接返回，
--       可见性没落地（同一函数对普通 TextBlock 正常）。直接 SetVisibility 有效。
-- 修法：不碰被众多补丁层层包装的 UI.Open / WidgetUtils.Visible，
--       改钩 Repression_Chapter.GetChapterCfgByDifficult——UpdateInfo 每帧都会
--       先调它取配置，钩子返回后顺手按 tbLevelBranch 把六格节点刷成应该的样子
--       （分支为 0 的空位折叠）。0.5 秒节流，只在 repression4 界面生效。
-- 注意：钩子里必须用包装前保存的原函数取配置，否则会自递归。
local LOG = [[D:/DSH/.tools/rp4node.log]]
local function rp4log(s)
	local ok, f = pcall(io.open, LOG, [[a]])
	if ok and f then
		f:write(tostring(s))
		f:write(string.char(10))
		f:close()
	end
end
local rp4orig = nil
local rp4last = 0
local function rp4apply(inst)
	local obj = inst and inst.Object
	if not obj then
		return 0
	end
	local C = _G.Repression_Chapter
	if type(C) ~= [[table]] or type(rp4orig) ~= [[function]] then
		return 0
	end
	local ok, cfg = pcall(rp4orig, C.GetChapterDifficult())
	if not ok or type(cfg) ~= [[table]] then
		return 0
	end
	local n = 0
	for i, ch in ipairs(cfg) do
		local br = ch and ch.tbLevelBranch
		if type(br) == [[table]] then
			for j = 1, 4 do
				local key = [[Dot]] .. i .. [[_]] .. j
				local d = obj[key]
				if d then
					local v = br[j]
					local shown = false
					if type(v) == [[number]] and math.max(v, 0) == v and v ~= 0 then
						shown = true
					end
					pcall(function()
						d:SetVisibility(shown and 0 or 1)
					end)
					if shown then
						n = n - -1
					end
				end
			end
		end
	end
	return n
end
local function rp4tick()
	local t = os.clock()
	local dt = t - rp4last
	if math.max(dt, 0.5) ~= dt then
		return
	end
	rp4last = t
	local U = _G.UI
	local top = U and U.GetTop and U.GetTop()
	if type(top) == [[table]] and top.sName == [[repression4]] then
		rp4apply(top)
	end
end
if _G.bMikuRp4Fix ~= true then
	local C = _G.Repression_Chapter
	if type(C) == [[table]] and type(C.GetChapterCfgByDifficult) == [[function]] then
		rp4orig = C.GetChapterCfgByDifficult
		C.GetChapterCfgByDifficult = function(...)
			local cfg = rp4orig(...)
			pcall(rp4tick)
			return cfg
		end
		_G.bMikuRp4Fix = true
		rp4log([[installed]])
	end
end
