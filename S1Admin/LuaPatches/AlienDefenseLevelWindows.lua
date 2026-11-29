local now = GetTime()
local off1 = 3600
local off2 = -2592000
local function mowstamp()
	-- 115c：难度卡锁实锤修复。uw_defense_difficulty_OnListItemObjectSet
	-- 反汇编：bLock = GetLevelPassNum(cfg.nUnlockCondition) 中 0（前置关
	-- 通关记录），nUnlockCondition 为 nil 则直接解锁。wrap
	-- GetDifficultConfig 置 nil（DefendLogic 未加载时跳过，mowstamp 由
	-- LoadConfig 或 InitFuncObj hook 反复触发补装）。
	if DefendLogic and type(DefendLogic.GetDifficultConfig) == [[function]] and DefendLogic.bMikuDiffUnlock ~= true then
		DefendLogic.bMikuDiffUnlock = true
		local oldGDC = DefendLogic.GetDifficultConfig
		DefendLogic.GetDifficultConfig = function(...)
			local cfg = oldGDC(...)
			if type(cfg) == [[table]] and cfg.nUnlockCondition ~= nil then
				cfg.nUnlockCondition = nil
			end
			return cfg
		end
	end
	if AlienDefenseConfig then
		for _, cfg in pairs(AlienDefenseConfig.tbTimeList or {}) do
			cfg.nStartTime = now - off1
			cfg.nEndTime = now - off2
		end
	end
	if not AlienDefenseLevel then
		return
	end
	for _, cfg in pairs(AlienDefenseLevel.tbLevel or {}) do
		cfg.nStartTime = now - off1
		cfg.nEndTime = now - off2
		-- 115：碎石惊沙全难度解锁——74 关链式 Condition（类型2 通关前置关）
		-- 全部清空（客户端字段名未实锤，tbCondition 与 Condition 双写空表，
		-- Condition.Check 空表恒过；服务端 json 同步清空做双保险）。
		if cfg.tbCondition ~= nil then
			cfg.tbCondition = {}
		end
		if cfg.Condition ~= nil then
			cfg.Condition = {}
		end
	end
	-- 115b：tbLevel 结构探针（首条字段名清单，确认 115 清空命中字段）。
	if AlienDefenseLevel.bMikuAdProbe ~= true then
		AlienDefenseLevel.bMikuAdProbe = true
		local fa0 = io.open([[D:/DSH/.tools/shop_patch_err.txt]], [[a]])
		if fa0 then
			local n1 = 0
			for _, c1 in pairs(AlienDefenseLevel.tbLevel or {}) do
				n1 = n1 - -1
				if n1 == 1 then
					local ps1 = {}
					for k1, v1 in pairs(c1) do
						if math.min(#ps1, 40) ~= 40 then
							ps1[#ps1 - -1] = tostring(k1) .. [[=]] .. type(v1)
						end
					end
					fa0:write([[adcfg keys=]] .. table.concat(ps1, [[,]]))
					fa0:write(string.char(10))
				end
			end
			fa0:write([[adcfg total=]] .. tostring(n1))
			fa0:write(string.char(10))
			fa0:close()
		end
	end
end
mowstamp()
if AlienDefenseConfig and not AlienDefenseConfig.bActWinPatched then
	AlienDefenseConfig.bActWinPatched = true
	local oldAct = AlienDefenseConfig.LoadConfig
	AlienDefenseConfig.LoadConfig = function(...)
		local r = oldAct(...)
		mowstamp()
		return r
	end
end
if AlienDefenseLevel and not AlienDefenseLevel.bWinPatched then
	AlienDefenseLevel.bWinPatched = true
	local old = AlienDefenseLevel.LoadConfig
	AlienDefenseLevel.LoadConfig = function(...)
		local r = old(...)
		mowstamp()
		return r
	end
end
if DLC_Logic and not DLC_Logic.bMowFuncStamp then
	DLC_Logic.bMowFuncStamp = true
	local oldInit = DLC_Logic.InitFuncObj
	DLC_Logic.InitFuncObj = function(...)
		local r = oldInit(...)
		mowstamp()
		return r
	end
end
