local c = DLC_Logic.GetCurConf() or {}
local now = GetTime()
local off1 = 3600
local off2 = -2592000
local t = ShopLogic.tbShopTabConf
setmetatable(t, {
	__index = function(tt, k)
		return rawget(tt, tonumber(k))
	end,
})
for _, id in ipairs(c.tbShopId or {}) do
	local info = t[id]
	info.nBegin = now - off1
	info.nEnd = now - off2
end
