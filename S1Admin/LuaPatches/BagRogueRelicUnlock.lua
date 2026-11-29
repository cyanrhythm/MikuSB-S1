local M = BagRogueConfig
if type(M) == [[table]] and M.bMikuRelicFix ~= true then
	M.bMikuRelicFix = true
	local fnOld = M.GetCurTimeConfig
	if type(fnOld) == [[function]] then
		local tbPool = {
			{ 1001, 1002, 1003, 1004, 1005, 1006, 1007, 1008, 1009, 1010 },
			{ 1011, 1012, 1013, 1014, 1015, 1016, 1017, 1018, 1019, 1020 },
			{ 1021, 1022, 1023, 1024, 1025, 1026, 1027, 1028, 1029, 1030 },
		}
		M.GetCurTimeConfig = function(...)
			local cfg = fnOld(...)
			if type(cfg) == [[table]] then
				local ru = cfg.tbRelicUnlock
				if type(ru) ~= [[table]] or #ru == 0 then
					cfg.tbRelicUnlock = tbPool
				end
				-- 112v：行前整备入口解锁。CheckOpenConfig 第三道关实锤
				-- Condition.Check(tbCondition)（{1={1=1,2=30}}，类型1参数30，
				-- error.condition_limit 的来源）。清空条件判定恒过。
				cfg.tbCondition = {}
			end
			return cfg
		end
	end
end
