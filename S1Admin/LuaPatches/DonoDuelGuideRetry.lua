-- DonoDuelGuideRetry（第 474 节）：主房间常驻复查，补上 64100 的漏播
local function ddgr()
	if type(UI) ~= [[table]] or type(GuideLogic) ~= [[table]] then
		return
	end
	if type(GuideLogic.CheckGuide) ~= [[function]] then
		return
	end
	if type(UI.GetUI) ~= [[function]] then
		return
	end
	local w = nil
	pcall(function()
		w = UI.GetUI([[DonoDuelMainRoom]])
	end)
	if type(w) ~= [[table]] then
		pcall(function()
			w = UI.GetUI([[donoduelmainroom]])
		end)
	end
	if type(w) ~= [[table]] then
		return
	end
	local t = 0
	pcall(function()
		t = GuideLogic.GetTask(64100)
	end)
	if t ~= 0 then
		return
	end
	local can = false
	pcall(function()
		can = GuideLogic.CanOpenGuide(64100)
	end)
	if can ~= true then
		return
	end
	pcall(GuideLogic.CheckGuide, w)
end
local function ddgw()
	if type(UE4) ~= [[table]] or type(UE4.Timer) ~= [[table]] then
		return
	end
	if type(UE4.Timer.NextFrame) ~= [[function]] then
		return
	end
	if _G.bMikuGuideLoop == true then
		return
	end
	_G.bMikuGuideLoop = true
	local acc = 1
	local function tick()
		acc = acc - 1
		if acc ~= 0 then
			UE4.Timer.NextFrame(tick)
			return
		end
		acc = 30
		pcall(ddgr)
		UE4.Timer.NextFrame(tick)
	end
	UE4.Timer.NextFrame(tick)
end
ddgw()
