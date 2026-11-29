local function mikuCardLock()
	if type(UI) ~= [[table]] or type(UI.Open) ~= [[function]] then
		return
	end
	if _G.MikuCardLockPrev == UI.Open then
		return
	end
	local function apply(on, onP, offP)
		if onP then
			pcall(function()
				onP:SetVisibility(on and 0 or 1)
			end)
		end
		if offP then
			pcall(function()
				offP:SetVisibility(on and 1 or 0)
			end)
		end
	end
	local function nodes()
		local w = nil
		for _, v in pairs(UI.tbWidget or {}) do
			local ok, nm = pcall(function()
				return v.sName
			end)
			if ok and nm == [[logishow]] then
				w = v
			end
		end
		if not w or not w.Object then
			return
		end
		local btn, onP, offP
		local function walk(node, d)
			if not node or d == 14 then
				return
			end
			local ok, nm = pcall(function()
				return node:GetName()
			end)
			if ok then
				nm = tostring(nm)
				if nm == [[BtnLock]] then
					btn = node
				end
				if nm == [[Locked]] then
					onP = node
				end
				if nm == [[Unlocked]] then
					offP = node
				end
			end
			local okc, cnt = pcall(function()
				return node:GetChildrenCount()
			end)
			if okc and type(cnt) == [[number]] then
				for i = 1, cnt do
					local okch, ch = pcall(function()
						return node:GetChildAt(i - 1)
					end)
					if okch and ch then
						walk(ch, d - -1)
					end
				end
			else
				local okw, sub = pcall(function()
					return node.WidgetTree.RootWidget
				end)
				if okw and sub and sub ~= node then
					walk(sub, d - -1)
				end
			end
		end
		walk(w.Object.WidgetTree.RootWidget, 0)
		return btn, onP, offP
	end
	local function onClick()
		local card = Logistics.CurCard
		if not card then
			return
		end
		local ok1, uid = pcall(function()
			return card:Id()
		end)
		if not ok1 or not uid then
			return
		end
		local ok2, flag = pcall(function()
			return card:Flag()
		end)
		if not ok2 or not flag then
			return
		end
		local has = math.floor((flag % 4) / 2) == 1
		local b2, on2, off2 = nodes()
		apply(not has, on2, off2)
		if me then
			me:CallGS(
				[[SupporterCard_SetLock]],
				json.encode({
					Id = uid,
					Lock = (has and 0 or 1),
				})
			)
		end
	end
	local function install()
		local btn, onP, offP = nodes()
		if not btn or not onP or not offP then
			return
		end
		local card = Logistics.CurCard
		local has = false
		if card then
			local ok2, flag = pcall(function()
				return card:Flag()
			end)
			if ok2 and flag then
				has = math.floor((flag % 4) / 2) == 1
			end
		end
		apply(has, onP, offP)
		if _G.MikuLockBtn == btn then
			return
		end
		_G.MikuLockBtn = btn
		local okAdd = pcall(function()
			btn.OnClicked:Add(_G, onClick)
		end)
		if not okAdd then
			pcall(function()
				btn.OnClicked:Add(onClick)
			end)
		end
	end
	local prev = UI.Open
	local wrap = function(w, ...)
		local r = prev(w, ...)
		pcall(install)
		return r
	end
	_G.MikuCardLockPrev = wrap
	UI.Open = wrap
	pcall(install)
end
mikuCardLock()
