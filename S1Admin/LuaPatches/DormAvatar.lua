local function dmResName(img)
	local ok, br = pcall(function()
		return img.Brush
	end)
	if not ok or br == nil then
		return [[]]
	end
	local ok2, res = pcall(function()
		return br.ResourceObject
	end)
	if not ok2 or res == nil then
		return [[]]
	end
	local ok3, n = pcall(function()
		return res:GetName()
	end)
	if not ok3 or type(n) ~= [[string]] then
		return [[]]
	end
	return n
end
local function dms(f, d)
	local ok, r = pcall(f)
	if ok then
		return r
	end
	return d
end
local function dmName(w)
	local n = dms(function()
		return w:GetName()
	end, nil)
	if type(n) == [[string]] then
		return n
	end
	return [[?]]
end
local function dmCls(w)
	local c = dms(function()
		return w:GetClass()
	end, nil)
	if c == nil then
		return [[]]
	end
	local n = dms(function()
		return c:GetName()
	end, nil)
	if type(n) == [[string]] then
		return n
	end
	return [[]]
end
local function dmTintA(w)
	local sc = dms(function()
		return w.Brush.TintColor.SpecifiedColor
	end, nil)
	if sc == nil then
		return nil
	end
	return sc.A
end
local function dmColor()
	local c = nil
	pcall(function()
		c = UE4.FLinearColor(1, 1, 1, 1)
	end)
	if c == nil then
		pcall(function()
			c = UE.FLinearColor(1, 1, 1, 1)
		end)
	end
	return c
end
local tbDmList = {}
local tbDmSet = {}
local function dmRemember(it)
	if type(it) ~= [[table]] then
		return
	end
	if tbDmSet[it] ~= nil then
		return
	end
	if #tbDmList == 96 then
		return
	end
	tbDmSet[it] = true
	table.insert(tbDmList, it)
end
local nDmFix = 0
local function dmBump()
	nDmFix = nDmFix - -1
end
local nGLog = 0
local function dmG(s)
	if nGLog == 200 then
		return
	end
	nGLog = nGLog - -1
	local h = io.open([[D:/DSH/.tools/_ghost3.txt]], [[a]])
	if h ~= nil then
		h:write(tostring(s) .. string.char(10))
		h:close()
	end
end
local function dmSelf(it, tag)
	local ro = dms(function()
		return it.RenderOpacity
	end, nil)
	if ro == nil or ro == 1 or ro == 0 then
		return 0
	end
	pcall(function()
		it:StopAllAnimations()
	end)
	pcall(function()
		it:SetRenderOpacity(1)
	end)
	local co0 = dms(function()
		return it.ColorAndOpacity
	end, nil)
	if co0 ~= nil and co0.A ~= nil and co0.A ~= 1 and co0.A ~= 0 then
		local cc0 = dmColor()
		if cc0 ~= nil then
			pcall(function()
				it:SetColorAndOpacity(cc0)
			end)
		end
	end
	dmG([[SELF ]] .. tag .. [[ cls=]] .. dmCls(it) .. [[ nm=]] .. dmName(it) .. [[ ro=]] .. tostring(ro))
	return 1
end
local function dmAnc(it, tag)
	local w = it
	for i = 0, 12 do
		local p = dms(function()
			return w:GetParent()
		end, nil)
		if p == nil then
			break
		end
		local ro = dms(function()
			return p.RenderOpacity
		end, nil)
		if ro ~= nil and ro ~= 1 and ro ~= 0 then
			pcall(function()
				p:StopAllAnimations()
			end)
			pcall(function()
				p:SetRenderOpacity(1)
			end)
			dmG(
				[[ANC ]]
					.. tag
					.. [[ lv=]]
					.. tostring(i)
					.. [[ cls=]]
					.. dmCls(p)
					.. [[ nm=]]
					.. dmName(p)
					.. [[ ro=]]
					.. tostring(ro)
			)
		end
		local co = dms(function()
			return p.ColorAndOpacity
		end, nil)
		if co ~= nil and co.A ~= nil and co.A ~= 1 and co.A ~= 0 then
			local cc = dmColor()
			if cc ~= nil then
				pcall(function()
					p:SetColorAndOpacity(cc)
				end)
				dmG(
					[[ANC-CO ]]
						.. tag
						.. [[ lv=]]
						.. tostring(i)
						.. [[ cls=]]
						.. dmCls(p)
						.. [[ nm=]]
						.. dmName(p)
						.. [[ A=]]
						.. tostring(co.A)
				)
			end
		end
		w = p
	end
end
local function dmWant(nm, rn)
	if string.find(nm, [[ImgIcon]], 1, true) then
		return true
	end
	if nm == [[Role]] then
		return true
	end
	if nm == [[Image_199]] then
		return true
	end
	if rn ~= [[]] and string.find(string.lower(rn), [[icon_girl]], 1, true) then
		return true
	end
	return false
end
local function dmNorm(w, d, bAll)
	if w == nil or d == nil then
		return
	end
	local nm = dmName(w)
	local rn = dmResName(w)
	if bAll or dmWant(nm, rn) then
		local ro = dms(function()
			return w.RenderOpacity
		end, nil)
		if ro ~= nil and ro ~= 1 and ro ~= 0 then
			pcall(function()
				w:SetRenderOpacity(1)
			end)
			dmBump()
		end
		local co = dms(function()
			return w.ColorAndOpacity
		end, nil)
		if co ~= nil and co.A ~= nil and co.A ~= 1 and co.A ~= 0 then
			local cc = dmColor()
			if cc ~= nil then
				pcall(function()
					w:SetColorAndOpacity(cc)
				end)
				dmBump()
			end
		end
		local ta = dmTintA(w)
		if ta ~= nil and ta ~= 1 and ta ~= 0 then
			local cc2 = dmColor()
			if cc2 ~= nil then
				pcall(function()
					w:SetBrushTintColor(cc2)
				end)
				dmBump()
			end
		end
	end
	if d ~= 0 then
		local c = dms(function()
			return w:GetChildrenCount()
		end, nil)
		if c ~= nil then
			for i = 0, c - 1 do
				local ch = dms(function()
					return w:GetChildAt(i)
				end, nil)
				if ch ~= nil then
					dmNorm(ch, d - 1, bAll)
				end
			end
		end
	end
end
local function dmAreaWidget()
	local ui = UI
	if type(ui) ~= [[table]] or type(ui.tbWidget) ~= [[table]] then
		return nil
	end
	for _, v in pairs(ui.tbWidget) do
		if type(v) == [[table]] and v.Object ~= nil then
			local cn = dmCls(v.Object)
			if cn ~= [[]] and string.find(cn, [[drag_area]], 1, true) then
				return v.Object
			end
		end
	end
	return nil
end
local function dmAreaRoot()
	local o = dmAreaWidget()
	if o == nil then
		return nil
	end
	local wt = dms(function()
		return o.WidgetTree
	end, nil)
	if wt == nil then
		return nil
	end
	return dms(function()
		return wt.RootWidget
	end, nil)
end
local function dmDragActive()
	local o = dmAreaWidget()
	if o == nil then
		return false
	end
	local v = dms(function()
		return o.Visibility
	end, nil)
	if v == nil then
		return false
	end
	return v ~= 1
end
local function dmItemRoot(it)
	local wt = dms(function()
		return it.WidgetTree
	end, nil)
	if wt == nil then
		return nil
	end
	return dms(function()
		return wt.RootWidget
	end, nil)
end
local function dmLogDrag(it)
	if it == nil then
		it = dmAreaRoot()
	end
	local o = {}
	local nMax = 300
	local function W(s)
		if #o ~= nMax then
			table.insert(o, tostring(s))
		end
	end
	local function tree(w, d, path)
		if w == nil or d == nil then
			return
		end
		local nm = dmName(w)
		local p2 = path .. [[/]] .. nm
		local ro = dms(function()
			return w.RenderOpacity
		end, nil)
		local co = dms(function()
			return w.ColorAndOpacity
		end, nil)
		local ca = [[nil]]
		if co ~= nil and co.A ~= nil then
			ca = tostring(co.A)
		end
		local rn = dmResName(w)
		local ta = [[-]]
		if rn ~= [[]] then
			local t = dmTintA(w)
			if t ~= nil then
				ta = tostring(t)
			end
		end
		W(
			p2
				.. [[ cls=]]
				.. dmCls(w)
				.. [[ vis=]]
				.. tostring(dms(function()
					return w.Visibility
				end, nil))
				.. [[ ro=]]
				.. tostring(ro)
				.. [[ cOA=]]
				.. ca
				.. [[ tintA=]]
				.. ta
				.. (rn ~= [[]] and ([[ res=]] .. rn) or [[]])
		)
		if d ~= 0 then
			local c = dms(function()
				return w:GetChildrenCount()
			end, nil)
			if c ~= nil then
				for i = 0, c - 1 do
					local ch = dms(function()
						return w:GetChildAt(i)
					end, nil)
					if ch ~= nil then
						tree(ch, d - 1, p2)
					end
				end
			end
		end
	end
	local bIt = (it ~= nil)
	if bIt then
		W([[### item cls=]] .. dmCls(it) .. [[ vis=]] .. tostring(dms(function()
			return it.Visibility
		end, nil)) .. [[ ro=]] .. tostring(dms(function()
			return it.RenderOpacity
		end, nil)))
	end
	if bIt then
		local wp = it
		for i = 0, 12 do
			local pp = dms(function()
				return wp:GetParent()
			end, nil)
			if pp == nil then
				break
			end
			W(
				[[P]]
					.. tostring(i)
					.. [[ cls=]]
					.. dmCls(pp)
					.. [[ nm=]]
					.. dmName(pp)
					.. [[ ro=]]
					.. tostring(dms(function()
						return pp.RenderOpacity
					end, nil))
			)
			wp = pp
		end
	end
	if bIt then
		tree(dmItemRoot(it), 8, [[I]])
	end
	W([[### drag area cls=]] .. tostring(dmAreaWidget() ~= nil))
	tree(dmAreaRoot(), 10, [[A]])
	local h = io.open([[D:/DSH/.tools/_draglog.txt]], [[w]])
	if h ~= nil then
		h:write(table.concat(o, string.char(10)))
		h:close()
	end
end
local function dmRoomOne(it)
	dmRemember(it)
	local ok, v = pcall(function()
		return it.Visibility
	end)
	local okpre, ipre = pcall(function()
		return it.InDrag
	end)
	if not (okpre and ipre == true) then
		if not ok or v == nil or v == 1 then
			return 0
		end
	end
	local ok2, img = pcall(function()
		return it.ImgIconNew
	end)
	if not ok2 or img == nil then
		return 0
	end
	local nm = dmResName(img)
	local okd, ind = pcall(function()
		return it.InDrag
	end)
	if okd and ind == true then
		pcall(function()
			it:StopAllAnimations()
		end)
		pcall(function()
			it:SetRenderOpacity(1)
		end)
		pcall(function()
			img:SetRenderOpacity(1)
		end)
		local okv2 = pcall(function()
			img:SetVisibility(4)
		end)
		pcall(dmLogDrag, it)
		if okv2 then
			return 1
		end
		return 0
	end
	if not string.find(nm, [[_130_]], 1, true) then
		return 0
	end
	local okr, op = pcall(function()
		return img.RenderOpacity
	end)
	local okt, iop = pcall(function()
		return it.RenderOpacity
	end)
	if (okr and op ~= nil and op ~= 1) or (okt and iop ~= nil and iop ~= 1) then
		pcall(function()
			it:StopAnimation(it.ani_Drag_in)
		end)
		pcall(function()
			it:SetRenderOpacity(1)
		end)
		pcall(function()
			img:SetRenderOpacity(1)
		end)
		pcall(dmLogDrag, it)
		return 1
	end
	local okc, cur = pcall(function()
		return img.Visibility
	end)
	if okc and cur ~= nil and cur ~= 1 then
		return 1
	end
	local ok3 = pcall(function()
		img:SetVisibility(4)
	end)
	if ok3 then
		return 1
	end
	return 0
end
local tbPanelName = {
	[[PanelRoom]],
	[[PanelRoom2]],
	[[PanelRoom3]],
	[[PanelHealthRoom]],
	[[PanelHotSpring]],
	[[PanelPub]],
	[[PanelBeach]],
	[[PanelArcade]],
	[[GridPanel]],
	[[GridPanel2]],
	[[GridPanel3]],
}
local function dmRooms()
	local ui = UI
	if type(ui) ~= [[table]] or type(ui.tbWidget) ~= [[table]] then
		return 0
	end
	local tbCount = {}
	for _, v in pairs(ui.tbWidget) do
		if type(v) == [[table]] and type(v.sName) == [[string]] then
			local sn = string.lower(v.sName)
			if sn == [[dormmap]] or sn == [[dormroom]] then
				local obj = v.Object
				if obj ~= nil then
					for _, pn in ipairs(tbPanelName) do
						local okp, panel = pcall(function()
							return obj[pn]
						end)
						if okp and panel ~= nil then
							for i = 1, 8 do
								local nam = [[Item]] .. i
								local oki, it = pcall(function()
									return panel[nam]
								end)
								if oki and type(it) == [[table]] then
									if dmRoomOne(it) == 1 then
										table.insert(tbCount, true)
									end
								end
							end
						end
					end
				end
			end
		end
	end
	return #tbCount
end
local function dmNpc()
	local ui = UI
	if type(ui) ~= [[table]] or type(ui.tbWidget) ~= [[table]] then
		return 0
	end
	local inst = nil
	for _, v in pairs(ui.tbWidget) do
		if type(v) == [[table]] and type(v.sName) == [[string]] and string.lower(v.sName) == [[dormmap]] then
			inst = v
		end
	end
	if type(inst) ~= [[table]] then
		return 0
	end
	local nw = inst.tbNpcWidgets
	if type(nw) ~= [[table]] then
		return 0
	end
	local tbCount = {}
	for _, e in pairs(nw) do
		if type(e) == [[table]] and e.Object and e.IconPath then
			local img = e.Object.ImgIconNew
			if img then
				local okr, op = pcall(function()
					return img.RenderOpacity
				end)
				local okc, cur = pcall(function()
					return img.Visibility
				end)
				local need = true
				if okr and op ~= nil and op ~= 1 then
					need = false
				end
				if okc and cur ~= nil and cur ~= 1 then
					need = false
				end
				if need then
					local ok = pcall(function()
						img:SetVisibility(4)
					end)
					if ok then
						table.insert(tbCount, true)
					end
				end
			end
		end
	end
	return #tbCount
end
local tbMikuRi = {}
local tMikuRi = 0
local function dmRiScan()
	local list = {}
	local rm = nil
	local ui = UI
	if type(ui) ~= [[table]] or type(ui.tbWidget) ~= [[table]] then
		return list
	end
	for _, v in pairs(ui.tbWidget) do
		if type(v) == [[table]] and type(v.sName) == [[string]] and string.lower(v.sName) == [[dormroom]] then
			rm = v
		end
	end
	if type(rm) ~= [[table]] or rm.Object == nil then
		return list
	end
	local okw, wt = pcall(function()
		return rm.Object.WidgetTree
	end)
	if not okw or wt == nil then
		return list
	end
	local okr, root = pcall(function()
		return wt.RootWidget
	end)
	if not okr or root == nil then
		return list
	end
	local function seek(w, d)
		if w == nil or d == nil then
			return
		end
		local okc, cn = pcall(function()
			return w:GetClass()
		end)
		if okc and cn ~= nil then
			local okn, nm = pcall(function()
				return cn:GetName()
			end)
			if okn and type(nm) == [[string]] and string.find(nm, [[uw_dorm_roomitem]], 1, true) then
				table.insert(list, w)
				dmRemember(w)
			end
		end
		if d ~= 0 then
			local okcc, c = pcall(function()
				return w:GetChildrenCount()
			end)
			if okcc and c ~= nil then
				for i = 0, c - 1 do
					local okch, ch = pcall(function()
						return w:GetChildAt(i)
					end)
					if okch and ch ~= nil then
						seek(ch, d - 1)
					end
				end
			end
		end
	end
	seek(root, 12)
	return list
end
local function dmRiOne(it)
	local ok, op = pcall(function()
		return it.RenderOpacity
	end)
	if not ok or op == nil or op == 1 then
		return 0
	end
	pcall(function()
		it:StopAnimation(it.ani_Drag_in)
	end)
	pcall(function()
		it:SetRenderOpacity(1)
	end)
	pcall(dmLogDrag, it)
	return 1
end
local function dmRiTick()
	local t = os.clock()
	local ds = t - tMikuRi
	if math.max(ds, 2) == ds then
		tMikuRi = t
		tbMikuRi = dmRiScan()
	end
	local tb = {}
	for i = 1, #tbMikuRi do
		if dmRiOne(tbMikuRi[i]) == 1 then
			table.insert(tb, true)
		end
	end
	return #tb
end
local bDmDragging = false
local tDmWatch = 0
local function dmDragWatch()
	local t = os.clock()
	local ds = t - tDmWatch
	if math.max(ds, 0.15) ~= ds then
		return 0
	end
	tDmWatch = t
	local bAct = dmDragActive()
	if not bAct then
		bDmDragging = false
		return 0
	end
	nDmFix = 0
	if not bDmDragging then
		bDmDragging = true
		for i = 1, #tbDmList do
			pcall(function()
				tbDmList[i]:StopAllAnimations()
			end)
		end
		local pick = nil
		for i = 1, #tbDmList do
			local ro = dms(function()
				return tbDmList[i].RenderOpacity
			end, nil)
			if ro ~= nil and ro ~= 1 then
				pick = tbDmList[i]
			end
		end
		pcall(dmLogDrag, pick)
	end
	for i = 1, #tbDmList do
		dmNorm(dmItemRoot(tbDmList[i]), 8, false)
	end
	dmNorm(dmAreaRoot(), 10, false)
	return nDmFix
end
-- dmGhostProbe removed: the GetAll* native interface triggers a process-level
-- EXCEPTION_ACCESS_VIOLATION on this client; pcall cannot catch it.
local tbDmPar = {}
local function dmDragFix()
	local n = 0
	for i = 1, #tbDmList do
		local it = tbDmList[i]
		local bHit = false
		if dmSelf(it, [[item]]) == 1 then
			bHit = true
		end
		local par = dms(function()
			return it:GetParent()
		end, nil)
		if par ~= nil then
			local oldp = tbDmPar[it]
			if oldp ~= nil and oldp ~= par then
				bHit = true
				dmG([[REPARENT cls=]] .. dmCls(it) .. [[ newp=]] .. dmCls(par) .. [[/]] .. dmName(par))
			end
			tbDmPar[it] = par
		end
		if bHit then
			dmAnc(it, [[item]])
			dmNorm(dmItemRoot(it), 8, true)
			if n == 0 then
				pcall(dmLogDrag, it)
			end
			n = n - -1
		end
	end
	return n
end
local tbPar2 = {}
local tScan = 0
local nScan = 0
local function dmWalkInst(w, d, out)
	if w == nil then
		return
	end
	local cn = dmCls(w)
	local lc = string.lower(cn)
	if string.find(lc, [[dorm_roleitem]], 1, true) or string.find(lc, [[dorm_roomitem]], 1, true) then
		table.insert(out, w)
	end
	if d ~= 0 then
		local c = dms(function()
			return w:GetChildrenCount()
		end, nil)
		if c ~= nil then
			for i = 0, c - 1 do
				local ch = dms(function()
					return w:GetChildAt(i)
				end, nil)
				if ch ~= nil then
					dmWalkInst(ch, d - 1, out)
				end
			end
		end
	end
end
local function dmRoots()
	local out = {}
	local ui = UI
	if type(ui) ~= [[table]] or type(ui.tbWidget) ~= [[table]] then
		return out
	end
	for _, v in pairs(ui.tbWidget) do
		if type(v) == [[table]] and v.Object ~= nil then
			local wt = dms(function()
				return v.Object.WidgetTree
			end, nil)
			if wt ~= nil then
				local r = dms(function()
					return wt.RootWidget
				end, nil)
				if r ~= nil then
					table.insert(out, r)
				end
			end
		end
	end
	return out
end
local function dmScanAll()
	local t = os.clock()
	local ds = t - tScan
	if math.max(ds, 1.0) ~= ds then
		return 0
	end
	tScan = t
	nScan = nScan - -1
	local roots = dmRoots()
	local inst = {}
	for i = 1, #roots do
		dmWalkInst(roots[i], 12, inst)
	end
	for i = 1, #inst do
		local it = inst[i]
		local par = dms(function()
			return it:GetParent()
		end, nil)
		local pn = dmName(par)
		local old = tbPar2[it]
		local ro = dms(function()
			return it.RenderOpacity
		end, nil)
		if old == nil then
			if nScan ~= 1 then
				dmG([[NEW cls=]] .. dmCls(it) .. [[ par=]] .. pn .. [[ ro=]] .. tostring(ro))
			end
			if ro ~= nil and ro ~= 1 and ro ~= 0 then
				pcall(function()
					it:StopAllAnimations()
				end)
				pcall(function()
					it:SetRenderOpacity(1)
				end)
			end
		elseif old ~= pn then
			dmG([[MOVE cls=]] .. dmCls(it) .. [[ from=]] .. tostring(old) .. [[ to=]] .. pn .. [[ ro=]] .. tostring(ro))
			dmAnc(it, [[move]])
			dmNorm(dmItemRoot(it), 8, true)
			pcall(dmLogDrag, it)
		end
		tbPar2[it] = pn
		dmRemember(it)
	end
	return #inst
end
local tbDeepSeen = {}
local nDeepLog = 0
local function dmDeepLog(s)
	if nDeepLog == 400 then
		return
	end
	nDeepLog = nDeepLog - -1
	local h = io.open([[D:/DSH/.tools/_ghost4.txt]], [[a]])
	if h ~= nil then
		h:write(tostring(s) .. string.char(10))
		h:close()
	end
end
local function dmDeepOne(w, tag)
	if w == nil then
		return 0
	end
	local ro = dms(function()
		return w.RenderOpacity
	end, nil)
	local co = dms(function()
		return w.ColorAndOpacity
	end, nil)
	local ca = nil
	if co ~= nil then
		ca = co.A
	end
	local bFix = false
	if ro ~= nil and ro ~= 1 and ro ~= 0 then
		bFix = true
	end
	if ca ~= nil and ca ~= 1 and ca ~= 0 then
		bFix = true
	end
	local okd, ind = pcall(function()
		return w.InDrag
	end)
	local bDrag = false
	if okd == true and ind == true then
		bDrag = true
	end
	local okimg, img = pcall(function()
		return w.ImgIconNew
	end)
	local ivis = nil
	local inm = [[]]
	local bIcon = false
	if okimg == true and img ~= nil then
		ivis = dms(function()
			return img.Visibility
		end, nil)
		inm = dmResName(img)
		if string.find(inm, [[_130_]], 1, true) ~= nil then
			bIcon = true
		end
		if bDrag == true and ivis ~= nil and ivis == 1 then
			bFix = true
		end
	end
	if bFix == false and bDrag == false then
		return 0
	end
	pcall(function()
		w:StopAllAnimations()
	end)
	if ro ~= nil and ro ~= 1 and ro ~= 0 then
		pcall(function()
			w:SetRenderOpacity(1)
		end)
	end
	if ca ~= nil and ca ~= 1 and ca ~= 0 then
		local cc = dmColor()
		if cc ~= nil then
			pcall(function()
				w:SetColorAndOpacity(cc)
			end)
		end
	end
	if bIcon == true then
		pcall(function()
			img:SetRenderOpacity(1)
		end)
		pcall(function()
			img:SetVisibility(4)
		end)
	end
	if tbDeepSeen[w] == nil then
		tbDeepSeen[w] = 1
		local par = dms(function()
			return w:GetParent()
		end, nil)
		dmDeepLog(
			[[FIX ]]
				.. tostring(tag)
				.. [[ ro=]]
				.. tostring(ro)
				.. [[ cA=]]
				.. tostring(ca)
				.. [[ ivis=]]
				.. tostring(ivis)
				.. [[ res=]]
				.. inm
				.. [[ drag=]]
				.. tostring(bDrag)
				.. [[ par=]]
				.. dmName(par)
				.. [[/]]
				.. dmCls(par)
		)
	end
	return 1
end
local tDeep = 0
local function dmDeepScan()
	local t = os.clock()
	local ds = t - tDeep
	if math.max(ds, 0.3) ~= ds then
		return 0
	end
	tDeep = t
	local roots = dmRoots()
	local n = 0
	local function walk(w, d)
		if w == nil or d == nil then
			return
		end
		local cn = dmCls(w)
		if cn ~= [[]] then
			if string.find(string.lower(cn), [[dorm_roleitem]], 1, true) ~= nil then
				if dmDeepOne(w, [[scan]]) == 1 then
					n = n - -1
				end
			end
		end
		if d ~= 0 then
			local c = dms(function()
				return w:GetChildrenCount()
			end, nil)
			if c ~= nil then
				for i = 0, c - 1 do
					local ch = dms(function()
						return w:GetChildAt(i)
					end, nil)
					walk(ch, d - 1)
				end
			end
		end
	end
	for i = 1, #roots do
		walk(roots[i], 16)
	end
	return n
end
local function dmGhostHook(w, tag)
	if w == nil then
		return
	end
	local ro = dms(function()
		return w.RenderOpacity
	end, nil)
	local par = dms(function()
		return w:GetParent()
	end, nil)
	dmDeepLog(
		[[HOOK ]] .. tostring(tag) .. [[ cls=]] .. dmCls(w) .. [[ ro=]] .. tostring(ro) .. [[ par=]] .. dmName(par)
	)
	pcall(dmDeepOne, w, [[hook]])
end
local tbHookMod = { [[UMG.House.Widgets.uw_dorm_roleitem]], [[UMG.House.Widgets.uw_dorm_roomitem]] }
local tbHookFn = { [[DealDragItem]], [[OnDragBegin]], [[OnDragCancel]], [[OnDragOff]] }
local function dmHookCls()
	local n = 0
	for i = 1, #tbHookMod do
		local mn = tbHookMod[i]
		local m = package.loaded[mn]
		if type(m) == [[table]] then
			for j = 1, #tbHookFn do
				local k = tbHookFn[j]
				local key = mn .. [[.]] .. k
				if _G[key] == nil and type(m[k]) == [[function]] then
					_G[key] = 1
					local old = m[k]
					m[k] = function(self, a, b, c, d)
						pcall(old, self, a, b, c, d)
						pcall(dmGhostHook, self, k)
					end
					n = n - -1
				end
			end
		end
	end
	return n
end
local function dmHookArea()
	local mn = [[UMG.House.Widgets.uw_room_drag_area]]
	local m = package.loaded[mn]
	if type(m) ~= [[table]] then
		return 0
	end
	local n = 0
	if _G.bMikuAreaEnter == nil and type(m.OnDragEnter) == [[function]] then
		_G.bMikuAreaEnter = 1
		local old = m.OnDragEnter
		m.OnDragEnter = function(self, op, a, b)
			pcall(old, self, op, a, b)
			local dv = nil
			if op ~= nil then
				pcall(function()
					dv = op.DefaultDragVisual
				end)
			end
			if dv ~= nil then
				pcall(dmGhostHook, dv, [[enter]])
			end
		end
		n = n - -1
	end
	return n
end
local function dmHooks()
	local a = dmHookCls()
	local b = dmHookArea()
	return a, b
end
local nDmWU = 0
local function dmWULog(s)
	if nDmWU == 120 then
		return
	end
	nDmWU = nDmWU - -1
	local h = io.open([[D:/DSH/.tools/_ghost5.txt]], [[a]])
	if h ~= nil then
		h:write(tostring(s) .. string.char(10))
		h:close()
	end
end
-- Wrapper on WidgetUtils.SetCollapsedOrSelfHitTestInvisible.
-- This is a pure-Lua module function, so wrapping it takes effect immediately
-- (unlike UFunction-bound class methods, whose pointers UnLua caches at bind time).
-- During drag, RoomDisplay collapses the avatar (ImgIconNew) through this call,
-- which is why the drag ghost showed only the ring and the heart.
-- IMPORTANT: another bundled Lua module also wraps this same function and
-- rawset()s its own wrapper on top, turning the b flag into false for any name
-- ending with the New suffix. Our wrapper would then never see b == true. So we
-- must stay on the OUTERMOST layer, which is why the marker below is re-checked
-- every tick instead of being a one-shot flag.
local tbWUFn = {}
local nDmWUInst = 0
local nDmWUCall = 0
local function dmWUSame(f)
	if type(f) ~= [[function]] then
		return false
	end
	if tbWUFn[f] == true then
		return true
	end
	return false
end
local function dmWU()
	nDmWUCall = nDmWUCall - -1
	if nDmWUCall == 300 then
		dmWULog([[HEARTBEAT]])
	end
	local W = WidgetUtils
	if type(W) ~= [[table]] then
		return 0
	end
	local old = W.SetCollapsedOrSelfHitTestInvisible
	if type(old) ~= [[function]] then
		return 0
	end
	if dmWUSame(old) then
		return 0
	end
	local nf = function(obj, b, c)
		if b == true and obj ~= nil then
			local okn, nm = pcall(function()
				return obj:GetName()
			end)
			if okn and type(nm) == [[string]] and nm == [[ImgIconNew]] then
				pcall(function()
					obj:SetVisibility(4)
				end)
				pcall(function()
					obj:SetRenderOpacity(1)
				end)
				dmWULog([[BLOCK ]] .. nm)
				return
			end
		end
		return old(obj, b, c)
	end
	tbWUFn[nf] = true
	W.SetCollapsedOrSelfHitTestInvisible = nf
	nDmWUInst = nDmWUInst - -1
	if nDmWUInst == 1 then
		dmWULog([[INSTALLED]])
	else
		dmWULog([[REINSTALL n=]] .. tostring(nDmWUInst))
	end
	return 1
end
local function dmForce()
	local ok1, r1 = pcall(dmNpc)
	local ok2, r2 = pcall(dmRooms)
	local ok3, r3 = pcall(dmRiTick)
	local ok9, r9 = pcall(dmWU)
	return ok1, r1, ok2, r2, ok3, r3, ok9, r9
end
local function dmWrap()
	local ui = UI
	if type(ui) ~= [[table]] or type(ui.tbWidget) ~= [[table]] then
		return
	end
	for _, v in pairs(ui.tbWidget) do
		if
			type(v) == [[table]]
			and type(v.sName) == [[string]]
			and string.lower(v.sName) == [[dormmap]]
			and not v.__mikuDormAvatar
		then
			v.__mikuDormAvatar = true
			local oldShow = v.ShowFloor
			if type(oldShow) == [[function]] then
				v.ShowFloor = function(self, ...)
					local r = table.pack(oldShow(self, ...))
					pcall(dmForce)
					return table.unpack(r, 1, r.n)
				end
			end
		end
	end
end
local dmLastT = 0
local dmBusy = false
local function dmTick()
	if dmBusy then
		return
	end
	if _G.MikuPlotToken ~= nil then
		return
	end
	dmBusy = true
	local t = os.clock()
	local dt = t - dmLastT
	if math.max(dt, 0.05) == dt then
		dmLastT = t
		pcall(dmForce)
	end
	dmBusy = false
end
local function dmArm()
	if _G.bMikuDmTick == true then
		return
	end
	_G.bMikuDmTick = true
	local ES = _G.EventSystem
	if type(ES) ~= [[table]] or type(ES.Trigger) ~= [[function]] then
		return
	end
	local oldTrig = ES.Trigger
	ES.Trigger = function(e, ...)
		local r = table.pack(oldTrig(e, ...))
		pcall(dmTick)
		return table.unpack(r, 1, r.n)
	end
end
local function dmHook(name, flag)
	local ui = UI
	if type(ui) ~= [[table]] then
		return
	end
	if type(ui[name]) ~= [[function]] then
		return
	end
	if _G[flag] then
		return
	end
	_G[flag] = true
	local old = ui[name]
	ui[name] = function(...)
		local r = table.pack(old(...))
		pcall(dmWrap)
		pcall(dmForce)
		pcall(dmArm)
		return table.unpack(r, 1, r.n)
	end
end
local function dmFix()
	dmHook([[Open]], [[bMikuDormAvatarOpen]])
	dmHook([[SafeOpen]], [[bMikuDormAvatarSafe]])
	dmWrap()
	dmForce()
	dmArm()
end
pcall(dmFix)
_G.__dmDbg = function()
	return #tbDmList, nDmFix, nScan, nDeepLog
end
