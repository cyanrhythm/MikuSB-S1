local function nfs()
	local SL = _G.ShopLogic
	if type(SL) ~= [[table]] then
		return
	end
	local o = rawget(SL, [[__MikuNfsOrig]])
	local cur = rawget(SL, [[GetFormerActivityOpenTab]])
	if type(o) == [[function]] and cur ~= nil and rawget(SL, [[__MikuNfsFn]]) == cur then
		return
	end
	if type(o) ~= [[function]] and type(cur) == [[function]] then
		rawset(SL, [[__MikuNfsOrig]], cur)
		o = cur
	end
	local function native(a)
		local g = SL.GetDlcOpenTab
		if type(g) == [[function]] then
			local ok, r = pcall(g)
			if ok and type(r) == [[table]] and #r ~= 0 then
				return r
			end
		end
		if type(o) == [[function]] then
			local ok2, r2 = pcall(o, a)
			if ok2 and type(r2) == [[table]] then
				return r2
			end
		end
		return {}
	end
	local f = function(a)
		return native(a)
	end
	rawset(SL, [[__MikuNfsFn]], f)
	rawset(SL, [[GetFormerActivityOpenTab]], f)
	print([[NFSOK]])
end
pcall(nfs)
if type(UI) == [[table]] and type(UI.Open) == [[function]] and _G.bMikuNfsHook ~= true then
	_G.bMikuNfsHook = true
	local oldOpenN = UI.Open
	UI.Open = function(...)
		pcall(nfs)
		return oldOpenN(...)
	end
end
