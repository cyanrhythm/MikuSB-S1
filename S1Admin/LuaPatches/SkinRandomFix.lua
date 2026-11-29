-- 第 519 续 5（2026-11-22 22:55）：时装随机池自愈 v3 —— 修复"补一半"问题
--
-- v2 实测（22:51:42）：heal ok=true pool=117，预期 174 ——
--   自愈触发时道具仍在同步，Init 只建出部分池子；v2 只在池子为空时补，
--   117 非空即认为完成，缺的皮肤直到下次重登。
-- v3 策略：
--   1) 池子空 → 尝试自愈（属性全 0 = 玩家清空，不补）；
--   2) 自愈结果不完整（pool < 属性非零勾选数）→ 置 __skinPartial 粘滞标记，
--      后续每次调用都重试，直到补满才清除；
--   3) 3 秒 os.clock 节流 + __healing 防递归 + 全 pcall；
--   4) __skinOrigGetTb 存原始函数，v3 直接替换 v2 包装，避免双重包装；
--   5) 日志 _skinheal.log 记录每次自愈与 partial 状态。
pcall(function()
    local RG = rawget(_G, "RandomShowGirl")
    if type(RG) ~= "table" then return end
    if (RG.__skinRandomHealV3 or 0) >= 1 then return end
    local orig = RG.__skinOrigGetTb
    if not orig then
        orig = RG.GetRandomGirlSkinInLevelTb
        RG.__skinOrigGetTb = orig
    end
    if type(orig) ~= "function" then return end
    RG.__skinRandomHealV3 = 1
    RG.__skinRandomHealV2 = 3   -- 封住 v2 的包装检查，防旧版再包一层
    RG.__skinRandomHeal = true
    local lastTry = 0
    local function log(fmt, ...)
        local f = io.open("D:/DSH/.tools/_skinheal.log", "a")
        if f then f:write(string.format("%s " .. fmt .. "\n", os.date("%H:%M:%S"), ...)) f:close() end
    end
    local function attrCount()
        local M = rawget(_G, "me")
        if not M then return 0 end
        local gid = RG.GID or 139
        local s0 = RG.SID_RandomGirlSkinInLevelStart or 600
        local s1 = RG.SID_RandomGirlSkinInLevelEnd or 900
        local n = 0
        for sid = s0, s1 do
            local ok, v = pcall(M.GetAttribute, M, gid, sid)
            if ok and v and v > 0 then n = n + 1 end
        end
        return n
    end
    RG.GetRandomGirlSkinInLevelTb = function(...)
        local tb = orig(...)
        local n = (type(tb) == "table") and #tb or 0
        if (n == 0 or RG.__skinPartial) then
            local now = os.clock()
            if now - lastTry >= 3 then
                lastTry = now
                local ac = attrCount()
                if ac > 0 and type(RG.Init) == "function" and not RG.__healing then
                    RG.__healing = true
                    local ok2 = pcall(function() RG:Init() end)
                    RG.__healing = nil
                    tb = RG.tbRandomGirlSkinInLevel
                    local m = (type(tb) == "table") and #tb or -1
                    if m >= ac then
                        RG.__skinPartial = nil
                        log("heal ok=%s attr=%d pool=%d", tostring(ok2), ac, m)
                    else
                        RG.__skinPartial = true
                        log("heal ok=%s attr=%d pool=%d partial(重试中)", tostring(ok2), ac, m)
                    end
                elseif ac == 0 then
                    RG.__skinPartial = nil  -- 属性全 0 = 玩家主动清空，不再重试
                end
            end
        end
        return tb
    end
end)
