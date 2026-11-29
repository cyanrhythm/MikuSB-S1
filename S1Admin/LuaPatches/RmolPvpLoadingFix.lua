-- RmolPvpLoadingFix（第 454 节）：模拟对抗首次进入的加载遮罩。
-- 转圈来自 UI 的 connection 遮罩，不是场景流送；进房时 rmol 房间脚本调了
-- ShowConnection 却没清掉标记，遮罩就一直挂着。
-- 房间脚本还会叠开一层标准 formation 备战界面，等的是角色预览动画的加载完成通知，
-- 而那个角色的预览待机动画在本客户端里缺失，那层永远空白。这里一并处理。
local LOG = [[D:/DSH/.tools/rmolpvp.log]]
local function mpvLog(s)
	local ok, f = pcall(io.open, LOG, [[a]])
	if ok and f then
		f:write(os.date([[%H:%M:%S]]))
		f:write([[ ]])
		f:write(tostring(s))
		f:write(string.char(10))
		f:close()
	end
end
local function mpvFrom(needle)
	if type(debug) ~= [[table]] then
		return false
	end
	for lv = 3, 12 do
		local ok, info = pcall(debug.getinfo, lv, [[S]])
		if not ok or not info then
			break
		end
		local s = tostring(info.short_src or [[ ]])
		if string.find(s, needle, 1, true) then
			return true
		end
	end
	return false
end
if type(UI) == [[table]] then
	local U = UI
	if type(U.ShowConnection) == [[function]] and _G.bMikuMpvConn ~= true then
		_G.bMikuMpvConn = true
		local mpvShow = U.ShowConnection
		U.ShowConnection = function(...)
			if mpvFrom([[rmol]]) then
				mpvLog([[skip connection overlay]])
				pcall(U.CloseConnection)
				return
			end
			return mpvShow(...)
		end
		mpvLog([[connection hook installed]])
	end
end
