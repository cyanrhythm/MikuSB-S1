-- 第 565 节：第 34 期「心愿栽培」准备星祈树 3/4 不推进
-- 现象：102（神经调理）正常，103（返回基地大厅1层）永远 0/1，走到大厅也没反应；
--       103 过掉之后 104（查看星祈树）点树同样没反应。
-- 原因（客户端 140 版没跟上活动改版，三处死代码）：
--   ① House.House.OnPlayerTrans / OnElevatorArrived / HouseTalk.CompleteBackToHallQuest
--      的完成钩子写死老任务号 51/101，本期的 103 没有任何代码路径去上报。
--   ② HouseFurniture.OnInteractedHallStarWishFurniture 第一行就是
--      `if StarWishLogic:GetActId() ~= 127 then return false end`，
--      本期 GetActId(=180/1) 是 1，点树直接 return，什么都不做。
--   ③ StarWishLogic.CheckCondition 里 `if HouseTaskGuide:GetCurrentTask() == nil then return false`，
--      而 GetCurrentTask 只在「遇到已完成的家园指引任务」时才返回非 nil，
--      11 条指引全未完成 → 恒 nil → 所有星祈任务的 CheckCondition 恒 false。
-- 做法：盯住「人在基地大厅」这个状态，103 或 104 在进行中就替客户端补一次
--       StarWishLogic:SetStoryQuestCompleted(id, 1)，等价于正常流程那次上报。
--       走的是官方接口，服务端写 180/(100+3*id) 并 sync 回来。
-- 幂等：__MikuSwHallV2 标记 + done[id] 标记 + 12 秒节流。

local LOG = "D:/DSH/.tools/_swhall.log"
local function log(...)
  local f = io.open(LOG, "a")
  if not f then return end
  local t = {}
  for i = 1, select("#", ...) do t[i] = tostring((select(i, ...))) end
  f:write(string.format("[%d] ", os.time()), table.concat(t, " "), "\n")
  f:close()
end

if rawget(_G, "__MikuSwHallV2") == true then
  return "ok"
end
rawset(_G, "__MikuSwHallV2", true)

local HL = rawget(_G, "HouseLogic")
local SL = rawget(_G, "StarWishLogic")
local UE4 = rawget(_G, "UE4")
local GI = rawget(_G, "GetGameIns")
if type(HL) ~= "table" or type(SL) ~= "table" or type(UE4) ~= "table" or type(GI) ~= "function" then
  log("skip: missing deps", type(HL), type(SL), type(UE4), type(GI))
  return "ok"
end

-- 本补丁负责的房内任务：103 走进大厅、104 查看星祈树（101/102 客户端自己能报）
local TARGETS = { 103, 104 }
local done = {}
local lastAct = 0
local lastState = ""
local ticks = 0

local function state()
  local gm = nil
  pcall(function() gm = HL:GetGameMode() end)
  local level = "?"
  local tags = -1
  pcall(function()
    local gi = GI()
    level = UE4.UGameplayStatics.GetCurrentLevelName(gi, true)
    local arr = UE4.UGameplayStatics.GetAllActorsOfClassWithTag(gi, UE4.AActor, "StarWish_interact")
    tags = arr and arr:Length() or -1
  end)
  local prog = {}
  for _, id in ipairs(TARGETS) do
    local v = nil
    pcall(function() v = SL:CheckInProgress(id) end)
    prog[#prog + 1] = tostring(v)
  end
  local cur = nil
  pcall(function() cur = SL:GetCurStoryQuest() end)
  return level, (gm ~= nil), tostring(HL.nAreaId), tags, table.concat(prog, ","), tostring(cur)
end

local function tick()
  ticks = ticks + 1
  if ticks > 3600 then return end -- 最多看 1 小时（4s 一次）
  pcall(function()
    local level, inHouse, areaId, tags, prog, cur = state()
    local sig = table.concat({ level, tostring(inHouse), areaId, tostring(tags), prog, cur }, "|")
    if sig ~= lastState then
      lastState = sig
      log("state", sig)
    end
    if (os.time() - lastAct) > 12 then
      -- 只在「确实在大厅」时补，避免在作战/主界面误触发
      local inHall = (tags > 0) or (inHouse and tostring(areaId) == "0")
      if inHall then
        for _, id in ipairs(TARGETS) do
          if not done[id] then
            local p = nil
            pcall(function() p = SL:CheckInProgress(id) end)
            if p == true then
              local ok, err = pcall(function() return SL:SetStoryQuestCompleted(id, 1) end)
              log("complete" .. id, tostring(ok), tostring(err), "level=" .. level, "tags=" .. tostring(tags), "area=" .. areaId)
              lastAct = os.time()
              done[id] = ok
              break
            end
          end
        end
      end
    end
  end)
  pcall(function() UE4.Timer.Add(4.0, tick) end)
end

log("install v2", TARGETS[1], TARGETS[2])
pcall(function() UE4.Timer.Add(4.0, tick) end)
return "ok"
