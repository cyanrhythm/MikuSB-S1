local MGRNAME = [[Level.FarmWar.FarmWarMgr]]
local POTNAME = [[Level.FarmWar.Actors.FarmWarPlantPotV2]]
local MENUNAME = [[UMG.FarmWar.umg_farmwar_fight_menu]]
local LOGICNAME = [[Level.FarmWar.FarmWarLogic]]
local LOG = [[D:/DSH/.tools/fwplant.log]]
local PL = package.loaded
local function lg(s)
  local f = io.open(LOG, [[a]])
  if f then f:write(tostring(s)) f:write(string.char(10)) f:close() end
end
local function mod(name)
  local m = PL[name]
  if type(m) == [[table]] then return m end
  return nil
end
local function act()
  local a = _G.FarmWarActivity
  if type(a) == [[table]] then return a end
  return nil
end
local function ensure()
  local L = _G.FarmWarLogic
  if type(L) ~= [[table]] then return false, 0, 0 end
  local A = act()
  local uv, n = nil, 0
  if A ~= nil then
    local ok, t = pcall(A.GetUnlockVegetables)
    if ok and type(t) == [[table]] then uv = t n = #t end
  end
  local nc = 0
  if type(L.UnLockVegetables) == [[table]] then nc = #L.UnLockVegetables end
  if nc == 0 and n ~= 0 then
    local cp = {}
    for i, v in ipairs(uv) do cp[i] = v end
    L.UnLockVegetables = cp
    nc = n
  end
  local nb = 0
  if type(L.UnLockBaseVegetables) == [[table]] then nb = #L.UnLockBaseVegetables end
  if nb == 0 then
    local out = {}
    if A ~= nil then
      local ok2, form = pcall(A.GetFormation)
      if ok2 and type(form) == [[table]] and type(form[2]) == [[table]] then
        for _, id in ipairs(form[2]) do
          local okc, cfg = pcall(A.GetPlantCfg, id)
          if okc and type(cfg) == [[table]] and cfg.nVegetablesID ~= nil then
            out[#out - (-1)] = cfg.nVegetablesID
          end
        end
      end
    end
    if #out == 0 and nc ~= 0 then
      local cnt = 0
      for _, id in ipairs(L.UnLockVegetables) do
        cnt = cnt - (-1)
        if math.max(cnt, 3) == 3 then out[#out - (-1)] = id end
      end
    end
    L.UnLockBaseVegetables = out
    nb = #out
  end
  if type(L.VegBattleInfo) ~= [[table]] then
    pcall(L.ResetVegBattleInfo)
  end
  return true, nc, nb
end
local function resetCounters(L)
  if type(L) ~= [[table]] then return end
  local keys = {[[LevelPlantNum]], [[LevelUpgradeNum]], [[VegKill]], [[CharKill]], [[FieldSkillCastNum]]}
  for _, k in ipairs(keys) do L[k] = 0 end
  if type(L.VegBattleInfo) == [[table]] then
    for _, v in pairs(L.VegBattleInfo) do
      if type(v) == [[table]] then
        v.PlantNum = 0 v.KillNum = 0 v.EliminateNum = 0 v.KilledNum = 0
        v.AttackDamage = 0 v.DefendDamage = 0 v.GenerateEnergy = 0
      end
    end
  end
end
local function installMgr()
  local M = mod(MGRNAME)
  if M == nil then return false end
  if rawget(M, [[bMikuPlantFix]]) == nil then
    rawset(M, [[bMikuPlantFix]], true)
    local oldInit = M.OnInit
    M.OnInit = function(self, ...)
      rawset(_G, [[_MikuFarmWarMgr]], self)
      if type(self) == [[table]] then
        rawset(self, [[OpenPlantPlane]], function(inst, tb)
          local ui = inst and inst.PlantUI
          if ui == nil or not IsValid(ui) then return false end
          return pcall(function() ui:OpenPlantPlane(tb) end)
        end)
      end
      local r = nil
      if type(oldInit) == [[function]] then r = oldInit(self, ...) end
      local ok, nc, nb = ensure()
      pcall(resetCounters, _G.FarmWarLogic)
      lg([[mgr init ensure=]] .. tostring(ok) .. [[ unlock=]] .. tostring(nc) .. [[ base=]] .. tostring(nb))
      return r
    end
    local oldRefresh = M.RefreshPlantPlane
    if type(oldRefresh) == [[function]] then
      M.RefreshPlantPlane = function(self, ...)
        pcall(ensure)
        return oldRefresh(self, ...)
      end
    end
    lg([[mgr hooked]])
  end
  return true
end
local function installPot()
  local P = mod(POTNAME)
  if P == nil then return false end
  if rawget(P, [[bMikuSafe]]) == nil then
    rawset(P, [[bMikuSafe]], true)
    local old = P.TriggerInteract
    if type(old) == [[function]] then
      P.TriggerInteract = function(self, ...)
        pcall(ensure)
        local ok = pcall(old, self, ...)
        if ok then return true end
        local mgr = self and self.FarmWarMgr
        local ui = mgr and mgr.PlantUI
        if ui ~= nil and IsValid(ui) then
          local ok2 = pcall(function() ui:OpenPlantPlane({ Pot = self }) end)
          if ok2 then
            pcall(self.ResetInteractState, self)
            return true
          end
        end
        local c = nil
        pcall(function()
          local pc = UE4.UGameplayStatics.GetPlayerController(GetGameIns(), 0)
          c = pc:Cast(UE4.AGamePlayerController)
        end)
        if c ~= nil and IsValid(c) then
          pcall(c.UnLockControlAndUpdateUI, c, UE4.ELockCtrlReason.Interact)
        end
        pcall(RuntimeState.ChangeInputMode, false)
        return false
      end
    end
    lg([[pot hooked]])
  end
  return true
end
local function installMenu()
  local W = mod(MENUNAME)
  if W == nil then return false end
  if rawget(W, [[bMikuMenuFix]]) == nil then
    rawset(W, [[bMikuMenuFix]], true)
    local oldRefresh = W.RefreshPlane
    if type(oldRefresh) == [[function]] then
      W.RefreshPlane = function(self, ...)
        local ok, nc, nb = ensure()
        local r = oldRefresh(self, ...)
        local n = -1
        local arr = self and self.ItemArr
        if type(arr) == [[table]] then n = #arr end
        lg([[menu refresh ensure=]] .. tostring(ok) .. [[ unlock=]] .. tostring(nc) .. [[ base=]] .. tostring(nb) .. [[ items=]] .. tostring(n))
        return r
      end
    end
    local oldOpen = W.OpenPlantPlane
    if type(oldOpen) == [[function]] then
      W.OpenPlantPlane = function(self, ...)
        pcall(ensure)
        return oldOpen(self, ...)
      end
    end
    lg([[menu hooked]])
  end
  return true
end
local function installLogic()
  local L = mod(LOGICNAME)
  if L == nil then return false end
  if rawget(L, [[bMikuLogicFix]]) == nil then
    rawset(L, [[bMikuLogicFix]], true)
    local oldReset = L.ResetAllLevelCache
    if type(oldReset) == [[function]] then
      L.ResetAllLevelCache = function(...)
        local r = oldReset(...)
        local ok, nc, nb = ensure()
        lg([[logic reset ensure=]] .. tostring(ok) .. [[ unlock=]] .. tostring(nc) .. [[ base=]] .. tostring(nb))
        return r
      end
    end
    local oldUnlock = L.ResetAllUnLockVegetables
    if type(oldUnlock) == [[function]] then
      L.ResetAllUnLockVegetables = function(self, ...)
        local ok0 = pcall(oldUnlock, self, ...)
        local ok, nc, nb = ensure()
        if ok0 ~= true then
          lg([[logic unlockfail ensure=]] .. tostring(ok) .. [[ unlock=]] .. tostring(nc) .. [[ base=]] .. tostring(nb))
        end
      end
    end
    lg([[logic hooked]])
  end
  return true
end
local function installBuff()
  local A = _G.FarmWarActivity
  if type(A) ~= [[table]] then return false end
  if rawget(A, [[bMikuBuffIcon]]) == true then return true end
  local old = A.GetBuffState
  if type(old) ~= [[function]] then return false end
  rawset(A, [[bMikuBuffIcon]], true)
  A.GetBuffState = function(x)
    local v = old(x)
    if type(v) ~= [[number]] then return 0 end
    local info = debug.getinfo(2, [[S]])
    if info ~= nil then
      local src = info.source
      if type(src) == [[string]] then
        if string.find(src, [[itembuff]]) then
          if v ~= 0 then return 2 end
        end
      end
    end
    return v
  end
  lg([[buff icon hooked]])
  return true
end
local function installByName(name)
  if name == MGRNAME then return installMgr() end
  if name == POTNAME then return installPot() end
  if name == MENUNAME then return installMenu() end
  if name == LOGICNAME then return installLogic() end
  return nil
end
local function hookRequire()
  if rawget(_G, [[bMikuReqPlant]]) == true then return end
  local old = _G.require
  if type(old) ~= [[function]] then return end
  rawset(_G, [[bMikuReqPlant]], true)
  _G.require = function(name, ...)
    local r = old(name, ...)
    if type(name) == [[string]] then installByName(name) end
    if type(name) == [[string]] then if string.find(name, [[FarmWarActivity]]) then installBuff() end end
    return r
  end
  lg([[require hooked]])
end
local frames = 0
local tick
local function tryAll()
  hookRequire()
  local a = installMgr()
  local b = installPot()
  local c = installMenu()
  local d = installLogic()
  local e = installBuff()
  return a, b, c, d, e
end
tick = function()
  frames = frames - (-1)
  local a, b, c, d, e = tryAll()
  local done = a and b and c and e
  if done or math.max(frames, 3600) == frames then
    lg([[install frames=]] .. tostring(frames) .. [[ done=]] .. tostring(done) .. [[ mgr=]] .. tostring(a) .. [[ pot=]] .. tostring(b) .. [[ menu=]] .. tostring(c) .. [[ logic=]] .. tostring(d) .. [[ buff=]] .. tostring(e))
    return
  end
  if UE4 ~= nil and UE4.Timer ~= nil and type(UE4.Timer.NextFrame) == [[function]] then
    UE4.Timer.NextFrame(tick)
  else
    lg([[install no timer frames=]] .. tostring(frames))
  end
end
local M0 = _G.Map
if type(M0) == [[table]] and rawget(M0, [[bMikuPlantOpen]]) == nil and type(M0.Open) == [[function]] then
  rawset(M0, [[bMikuPlantOpen]], true)
  local oldMapOpen = M0.Open
  M0.Open = function(...)
    local r = oldMapOpen(...)
    frames = 0
    tick()
    return r
  end
end
tick()