local function mikuApply()
	local M = BagRogue
	if type(M) ~= [[table]] then
		return
	end
	if M.bMikuEndNodeFix ~= true then
		M.bMikuEndNodeFix = true
		local fnOld = M.IsEndNode
		if type(fnOld) == [[function]] then
			M.IsEndNode = function(self)
				local okOld, vOld = pcall(fnOld, self)
				if okOld and vOld then
					return true
				end
				local nMapId = M.GetCurLevelNode(self)
				local nNodeId = M.GetCurWalkNode(self)
				local tbMap = BagRogueConfig.tbMapNode[nMapId]
				if type(tbMap) ~= [[table]] then
					return false
				end
				local cfg = tbMap[nNodeId]
				if type(cfg) ~= [[table]] then
					return false
				end
				if cfg.nEventType ~= 5 then
					return false
				end
				for _, other in pairs(tbMap) do
					local pres = other.tbPreNode
					if type(pres) == [[table]] then
						for _, p in pairs(pres) do
							if tonumber(p) == nNodeId then
								return false
							end
						end
					end
				end
				return true
			end
		end
	end
	if M.bMikuSettleFix ~= true and type(s2c) == [[table]] and type(s2c.tbCmds) == [[table]] then
		local fnSettle = s2c.tbCmds.BagRogue_LevelSettlement
		if type(fnSettle) == [[function]] then
			M.bMikuSettleFix = true
			s2c.tbCmds.BagRogue_LevelSettlement = function(tbParam)
				pcall(fnSettle, tbParam)
				local bEnd = false
				local nMap = M.GetCurLevelNode(M)
				if nMap == 0 or nMap == nil then
					bEnd = true
				end
				if not bEnd then
					local okEnd, vEnd = pcall(M.IsEndNode, M)
					if okEnd and vEnd then
						bEnd = true
					end
				end
				if bEnd then
					M.bMikuEnded = true
					M.bClickNode = false
					M.bMikuPick = nil
				else
					local kPick = [[tbRelicChoose]]
					if
						type(tbParam) == [[table]]
						and type(tbParam[kPick]) == [[table]]
						and tbParam[kPick][1] ~= nil
					then
						M.bMikuPick = true
					end
				end
			end
		end
	end
	if M.bMikuPickHook ~= true and type(UI) == [[table]] then
		M.bMikuPickHook = true
		local fnCheck = function()
			if BagRogue.bMikuPick ~= true then
				return
			end
			local bSettled = true
			if type(UI.IsOpen) == [[function]] then
				local okIs, vIs = pcall(UI.IsOpen, [[backpacksettlement]])
				if okIs and vIs then
					bSettled = false
				end
			end
			if bSettled then
				BagRogue.bMikuPick = nil
				pcall(UI.Open, [[backpackchoose]])
			end
		end
		for _, fnName in ipairs({ [[Close]], [[CloseByName]], [[CloseTop]], [[CloseAll]], [[PopUI]] }) do
			local fnRaw = UI[fnName]
			if type(fnRaw) == [[function]] then
				UI[fnName] = function(...)
					local rs = table.pack(pcall(fnRaw, ...))
					pcall(fnCheck)
					if rs[1] then
						return table.unpack(rs, 2, rs.n)
					end
					return nil
				end
			end
		end
	end
end
mikuApply()
if _G.bMikuOpenHooked ~= true and type(UI) == [[table]] and type(UI.Open) == [[function]] then
	_G.bMikuOpenHooked = true
	local fnOpen = UI.Open
	UI.Open = function(sName, ...)
		mikuApply()
		if
			type(sName) == [[string]]
			and type(BagRogue) == [[table]]
			and BagRogue.bMikuEnded == true
			and string.lower(sName) == [[backpackmap]]
		then
			BagRogue.bMikuEnded = nil
			return fnOpen([[BackpackMain]])
		end
		return fnOpen(sName, ...)
	end
end
