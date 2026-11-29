local now = GetTime()
local off1 = 3600
local off2 = -2592000
AchievementDLC.LoadTimeConf()
AchievementDLC.nMaxLoadId = 0
AchievementDLC.LoadConf()
for _, t in pairs(AchievementDLC.tbTiemConf) do
	t.nStartTime = now - off1
	t.nEndTime = now - off2
end
for _, cfg in pairs(AchievementDLC.tbConfig) do
	cfg.nStartTime = math.min(cfg.nStartTime or 0, now - off1)
	cfg.nEndTime = math.max(cfg.nEndTime or 0, now - off2)
end
