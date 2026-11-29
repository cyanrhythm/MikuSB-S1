-- DonoDuelAcceptStoryRetry（第 470 节）：接取剧情被培养界面挡住时排队补播
local function ddsr()
	if type(DonoDuelTask) ~= [[table]] or type(DonoDuel) ~= [[table]] then
		return
	end
	if type(DonoDuel.CheckMainUI) ~= [[function]] then
		return
	end
	if type(DonoDuelTask.PlayAcceptStory) ~= [[function]] then
		return
	end
	if _G.bMikuDdStoryRetry == true then
		return
	end
	_G.bMikuDdStoryRetry = true
	_G.MikuDdPendingStory = nil
	local oldPlay = DonoDuelTask.PlayAcceptStory
	DonoDuelTask.PlayAcceptStory = function(self, tb)
		if type(tb) == [[table]] and tb.sAcceptStory and DonoDuel.CheckMainUI(true) ~= true then
			_G.MikuDdPendingStory = tb
			return
		end
		_G.MikuDdPendingStory = nil
		return oldPlay(self, tb)
	end
	local function flush()
		local tb = _G.MikuDdPendingStory
		if not tb then
			return
		end
		if DonoDuel.CheckMainUI(true) ~= true then
			return
		end
		_G.MikuDdPendingStory = nil
		pcall(DonoDuelTask.PlayAcceptStory, DonoDuelTask, tb)
	end
	_G.MikuDdFlushStory = flush
	if type(UI) == [[table]] and type(UI.Close) == [[function]] and _G.bMikuDdStoryCloseHook ~= true then
		_G.bMikuDdStoryCloseHook = true
		local oldClose = UI.Close
		UI.Close = function(...)
			local r = table.pack(oldClose(...))
			pcall(flush)
			return table.unpack(r, 1, r.n)
		end
	end
	if type(UI) == [[table]] and type(UI.Open) == [[function]] and _G.bMikuDdStoryOpenHook ~= true then
		_G.bMikuDdStoryOpenHook = true
		local oldOpen = UI.Open
		UI.Open = function(...)
			local r = table.pack(oldOpen(...))
			pcall(flush)
			return table.unpack(r, 1, r.n)
		end
	end
end
ddsr()
if type(UI) == [[table]] and type(UI.Open) == [[function]] and _G.bMikuDdStoryBoot ~= true then
	_G.bMikuDdStoryBoot = true
	local o = UI.Open
	UI.Open = function(...)
		pcall(ddsr)
		return o(...)
	end
end
