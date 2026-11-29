local function mikuSignWrap(name)
	local S = _G.Sign
	if type(S) ~= [[table]] then
		return
	end
	if type(S[name]) ~= [[function]] then
		return
	end
	local key = [[fnMikuNoPop_]] .. name
	if _G[key] ~= nil and S[name] == _G[key] then
		return
	end
	local fn = function(...)
		return false
	end
	_G[key] = fn
	S[name] = fn
end
mikuSignWrap([[CheckShortPop]])
mikuSignWrap([[CheckSignPop]])
