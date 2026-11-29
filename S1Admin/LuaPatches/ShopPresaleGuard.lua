local M = IBLogic
if type(M) == [[table]] and M.bMikuPresaleFix ~= true then
	M.bMikuPresaleFix = true
	local fnOld = M.CheckPreSellItem
	if type(fnOld) == [[function]] then
		M.CheckPreSellItem = function(...)
			local ok, a, b = pcall(fnOld, ...)
			if ok then
				return a, b
			end
			return false
		end
	end
end
