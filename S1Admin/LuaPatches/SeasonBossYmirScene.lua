-- SeasonBossYmirScene（第 445 节）：第 24 期噬神斗场「塑界一」尤弥尔大厅预览只显示两根黑色巨柱。
-- 根因：关卡 2501/2511/2521/2531/2541 的场景配置 nSceneData=1，那份 scenedata 是给
-- 尼亚尔（600120603）按 Scale=0.42 调好的；尤弥尔(600120301) 是游戏里体型最大的泰坦，
-- 0.42 渲染直接顶出镜头，只剩两条腿的黑色剪影（2026-11-03 四十一节的「纯观感」结论作废）。
-- 对照：同一只尤弥尔在第 3 期塑界一（2721~2725）用 scenedata 7（Scale 0.032），
-- 第 30 期塑界二（3011~3015）用 13，两处都是完整泰坦。
-- 修法：把这 5 关的 nSceneData 改成 7（原生尤弥尔取景），并在关卡/场景表加载后再补一刀。
-- 注意：upvalue 名不能叫 old/oldOpen/r（DlcMainEntry 切期剥层会按这些名字剥包装）。
local LOG = [[D:/DSH/.tools/sbymir.log]]
local function sbylog(s)
    local ok, f = pcall(io.open, LOG, [[a]])
    if ok and f then
        f:write(tostring(s))
        f:write(string.char(10))
        f:close()
    end
end
local IDs = { 2501, 2511, 2521, 2531, 2541 }
local SCENE = 7
local function sbyfix()
    local L = _G.SeasonBossLogic
    if type(L) ~= [[table]] then return 0 end
    local t = L.tbLevelCfg
    if type(t) ~= [[table]] then return 0 end
    local sd = L.tbSceneDataCfg
    if type(sd) ~= [[table]] or type(sd[SCENE]) ~= [[table]] then return 0 end
    local n = 0
    for i = 1, #IDs do
        local e = t[IDs[i]]
        if type(e) == [[table]] and e.nSceneData ~= SCENE then
            e.nSceneData = SCENE
            n = n - (-1)
        end
    end
    if n ~= 0 then sbylog([[fix scene ]] .. tostring(n)) end
    return n
end
local function sbywrap(name)
    local L = _G.SeasonBossLogic
    if type(L) ~= [[table]] then return end
    if type(L[name]) ~= [[function]] then return end
    local key = [[bMikuSbYmir_]] .. name
    if _G[key] == true then return end
    _G[key] = true
    local sbyPrevFn = L[name]
    L[name] = function(...)
        local sbyPk = table.pack(sbyPrevFn(...))
        pcall(sbyfix)
        return table.unpack(sbyPk, 1, sbyPk.n)
    end
    sbylog([[wrap ]] .. name)
end
pcall(sbyfix)
pcall(sbywrap, [[LoadBossLevelCfg]])
pcall(sbywrap, [[LoadSceneDataCfg]])
pcall(sbywrap, [[LoadCfg]])
if type(_G.UI) == [[table]] and type(_G.UI.Open) == [[function]] and _G.bMikuSbYmirOpen ~= true then
    _G.bMikuSbYmirOpen = true
    local sbyPrevOpen = _G.UI.Open
    _G.UI.Open = function(...)
        pcall(sbywrap, [[LoadBossLevelCfg]])
        pcall(sbywrap, [[LoadSceneDataCfg]])
        local sbyPk2 = table.pack(sbyPrevOpen(...))
        pcall(sbyfix)
        return table.unpack(sbyPk2, 1, sbyPk2.n)
    end
end
return [[ok]]
