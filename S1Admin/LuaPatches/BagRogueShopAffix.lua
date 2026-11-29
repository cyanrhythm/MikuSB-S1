local sUI = [[BackpackShop]]
local sLog = [[D:/DSH/.tools/shop_patch_err.txt]]
local function logErr(s)
	local f = io.open(sLog, [[a]])
	if f then
		f:write(s)
		f:write(string.char(10))
		f:close()
	end
end
local function patchShopInst(p)
	if type(p) ~= [[table]] or p.bMikuInstPatch == true then
		return false
	end
	local orig = p.RefreshShop
	if type(orig) ~= [[function]] then
		return false
	end
	p.bMikuInstPatch = true
	p.RefreshShop = function(self, ...)
		local ok0, err0 = xpcall(function()
			local walk = BagRogue.GetCurWalkNode and BagRogue:GetCurWalkNode()
			local info = walk and BagRogue.GetNodeInfo and BagRogue:GetNodeInfo(walk)
			if type(info) ~= [[table]] or type(info.D) ~= [[table]] then
				error([[no info]])
			end
			local sid = self.nStoreId or info.D[1] or 1
			local sc = BagRogueConfig.GetStoreConfig and BagRogueConfig:GetStoreConfig(sid)
			pcall(function()
				if
					sc
					and sc.nCashId
					and Cash
					and Cash.GetMoneyCfgInfo
					and WidgetUtils
					and WidgetUtils.SetTexture
					and self.ImgMoneyIcon
				then
					local mc = Cash:GetMoneyCfgInfo(sc.nCashId)
					if mc and mc.nIcon then
						WidgetUtils.SetTexture(self.ImgMoneyIcon, mc.nIcon)
					end
				end
			end)
			pcall(function()
				if
					sc
					and self.TxtMoney
					and WidgetUtils
					and WidgetUtils.SetText
					and sc.refreshCost
					and Cash
					and Cash.GetStoreCashNum
				then
					local rc = sc.refreshCost
					local have = Cash:GetStoreCashNum(sc.nCashId)
					WidgetUtils.SetText(self.TxtMoney, tostring(rc))
					if self.TxtMoney.SetColorFromHex then
						if math.max(have or 0, rc) == rc and have ~= rc then
							self.TxtMoney:SetColorFromHex([[#FF1010FF]])
						else
							self.TxtMoney:SetColorFromHex([[#FFFFFFFF]])
						end
					end
				end
			end)
			pcall(function()
				if self.DoClearListItems then
					self:DoClearListItems(self.ListBuff)
				end
			end)
			if type(self.ListBuff) ~= [[table]] and type(self.ListBuff) ~= [[userdata]] then
				return
			end
			for i = 2, #info.D do
				local d = info.D[i]
				local cfg = BagRogueConfig.GetJigsawConfig and BagRogueConfig:GetJigsawConfig(d)
				if cfg then
					pcall(function()
						local item = {}
						item.tpCfg = cfg
						item.nType = 3
						item.idx = i
						item.bSelled = false
						pcall(function()
							local sv = info.S
							if type(sv) ~= [[number]] then
								sv = 0
							end
							if GetBits and GetBits(sv, i, i) == 1 then
								item.bSelled = true
							end
						end)
						local st = BagRogue.ShowItemType and BagRogue.ShowItemType.Shop
						if st then
							item.ShowItemType = st
						end
						local key = BagRogue.GetAffixStrId and BagRogue:GetAffixStrId(d)
						local ja = nil
						if key and type(info.JA) == [[table]] then
							ja = info.JA[key]
						end
						item.tbAffix = type(ja) == [[table]] and ja or {}
						local w = self.Factory:Create(item)
						if w and self.ListBuff.AddItem then
							self.ListBuff:AddItem(w)
						end
					end)
				end
			end
		end, function(e)
			return debug.traceback(e)
		end)
		if not ok0 then
			logErr([[shop rewrite fail ]] .. tostring(err0))
			return orig(self, ...)
		end
		return nil
	end
	return true
end
local function patchChooseText()
	-- 第 110 节：探索收获选卡卡片上的占位文本（截图实锤 Text Block）。
	-- 根因：原版 uw_backpack_choose_item2.Show 里 TxtNum:SetText(Text BackPackSoldOut)
	-- 把控件字段名当本地化键，键不存在 → 引擎显示 Text Block 占位，
	-- TxtNum 布局紧跟名字后面（视觉上挤掉名字尾巴）。
	-- 实测（probe5）：卡片实例字段是 advCfg；控件须经 GetSubWidget(name) 取；
	-- TxtPropsName=商品名/TxtStoryName=事件名/TxtStory=描述都正常，
	-- BackPackSoldOut 实际是底部按钮文字（选择）——不能动。
	-- 修复：wrap BackpackChoose 实例 SaveWidget（Show 之后必调），fixCard 清空 TxtNum；
	-- 装补丁时已存在的卡片立即修一遍（guard=bMikuChooseFix）。
	if type(UI) ~= [[table]] or type(UI.GetUI) ~= [[function]] then
		return
	end
	local okP, p = pcall(UI.GetUI, [[BackpackChoose]])
	if not okP or type(p) ~= [[table]] then
		return
	end
	if p.bMikuChooseFix == true then
		return
	end
	p.bMikuChooseFix = true
	local function setSub(w, nm, val)
		-- 111c：取控件统一走 GetSubWidget 优先（卡片与面板控件都挂这上面），
		-- 失败再退回字段索引 w[nm]（兼容旧 setPanelText 的取法）。
		local sw = nil
		if type(w.GetSubWidget) == [[function]] then
			local okg, s2 = pcall(w.GetSubWidget, w, nm)
			if okg then
				sw = s2
			end
		end
		if sw == nil then
			local okg2, s3 = pcall(function()
				return w[nm]
			end)
			if okg2 then
				sw = s3
			end
		end
		if sw == nil then
			return
		end
		local oks, sfn = pcall(function()
			return sw.SetText
		end)
		if oks and sfn ~= nil then
			pcall(sfn, sw, val)
		end
	end
	local function dumpKeys(t)
		-- 111c：诊断用，列一个配置表的全部字符串键（写日志找道具描述源）。
		local ks = {}
		if type(t) ~= [[table]] then
			return [[]]
		end
		for k, _ in pairs(t) do
			if type(k) == [[string]] then
				table.insert(ks, k)
			end
		end
		table.sort(ks)
		return table.concat(ks, [[,]])
	end
	local function dumpCfg(t)
		-- 111d：诊断用，列配置表的键值（string 值截 48 字符，其余只写类型）。
		-- 111f：数字键也列（tbOption 是数组，GETI tbOption[1] 实锤）。
		local parts = {}
		if type(t) ~= [[table]] then
			return tostring(t)
		end
		for k, v in pairs(t) do
			if type(k) == [[string]] or type(k) == [[number]] then
				if type(v) == [[string]] then
					table.insert(parts, tostring(k) .. [[=]] .. string.sub(v, 1, 48))
				elseif type(v) == [[number]] or type(v) == [[boolean]] then
					-- 111h：数字/布尔值直接打值（tbOption[1] 的 Id 之前只见类型不见值）。
					table.insert(parts, tostring(k) .. [[=]] .. tostring(v))
				else
					table.insert(parts, tostring(k) .. [[:(]] .. type(v) .. [[)]])
				end
			end
		end
		table.sort(parts)
		return table.concat(parts, [[ | ]])
	end
	local function setTitles(w)
		-- 111c：面板标题栏（顶部横幅）设为探索事件名。111 版用 setPanelText 走
		-- p[nm] 字段索引一直没生效（顶部空白实锤），111c 统一走 setSub（GetSubWidget 优先）。
		-- 111s：标题按卡种类区分（用户实锤）：奇器三选一=迷雾的酬谢，
		-- 秘宝三选一=探索收获，其余保持事件名。种类由 fixCard 写 w.bMikuKind。
		local ti = nil
		if w.bMikuKind == [[relic]] then
			ti = [[迷雾的酬谢]]
		elseif w.bMikuKind == [[jig]] then
			ti = [[探索收获]]
		else
			local se = w.advCfg and w.advCfg.sEventName
			if type(se) ~= [[string]] then
				return
			end
			local oko, tv = pcall(Text, se)
			if oko and tv ~= nil then
				ti = tostring(tv)
			end
		end
		if ti == nil then
			return
		end
		setSub(p, [[TxtTitle]], ti)
		setSub(p, [[TxtStoryTitle]], ti)
	end
	local function fixCard(w)
		if type(w) ~= [[table]] or type(w.advCfg) ~= [[table]] then
			return
		end
		if type(w.GetSubWidget) ~= [[function]] then
			return
		end
		setSub(w, [[TxtNum]], [[]])
		-- 第 111 节：探索收获卡对齐奇器卡版式（大字名字横幅、真实词条描述、标题栏事件名）。
		-- 卡片实例 w.idx = 拼图 Id（OnOpen Adventure 分支里 item.idx 与 GetAffixStrId 同源），
		-- 由此反推 jigsaw 配置（sName）与节点表 JA 词条（GetAffixConfig 的 sDes 与 tbDesVal）。
		local cfg = nil
		if
			type(w.idx) == [[number]]
			and type(BagRogueConfig) == [[table]]
			and type(BagRogueConfig.GetJigsawConfig) == [[function]]
		then
			local okc, c = pcall(BagRogueConfig.GetJigsawConfig, BagRogueConfig, w.idx)
			if okc and type(c) == [[table]] and type(c.sName) == [[string]] and c.nSubId ~= nil then
				cfg = c
			end
		end
		if cfg == nil then
			-- 第 111b 节：道具卡（冠冕/火石/炙热炉火，idx 非拼图 Id）走不到上面的分支，
			-- 原版渲染下 TxtPropsName 小字名字压在图标上。修法不依赖配置表：
			-- 读 TxtPropsName 现成文本挪到 TxtStoryName 大字横幅，再清掉小字；
			-- GetText 拿不到（非 string）就原样不动，无损退回现状。
			if w.bMikuItemFix == true then
				return
			end
			w.bMikuItemFix = true
			local okg, sw = pcall(w.GetSubWidget, w, [[TxtPropsName]])
			if okg and sw ~= nil then
				local okh, hfn = pcall(function()
					return sw.GetText
				end)
				if okh and hfn ~= nil then
					local okv, cur = pcall(hfn, sw)
					local lf = io.open(sLog, [[a]])
					if lf then
						lf:write(
							[[choose item card idx=]]
								.. tostring(w.idx)
								.. [[ name=]]
								.. tostring(cur)
								.. [[ t=]]
								.. type(cur)
								.. [[ tpCfg=]]
								.. type(w.tpCfg)
								.. [[ tpKeys=]]
								.. dumpKeys(w.tpCfg)
								.. [[ tbAffix=]]
								.. type(w.tbAffix)
								.. [[ brc=]]
								.. dumpKeys(BagRogueConfig)
						)
						lf:write(string.char(10))
						lf:close()
					end
					if okv and type(cur) == [[string]] and cur ~= [[]] then
						setSub(w, [[TxtStoryName]], cur)
						setSub(w, [[TxtPropsName]], [[]])
					end
				end
			end
			-- 111f：widget 实锤不持有 item 数据（wcard 只有 advCfg/idx/Object 等），
			-- 描述从 advCfg（探索事件配置）挖：dump 全字段；tbOption[idx] 子表
			-- （三选一每选项独立配置）候选描述字段命中即写 TxtStory。
			-- Cash 是模块闭包 upvalue 不在 _G（money 段 111e 没打出来的根因），
			-- globals 探查加 Cash 名单。
			local tried = {}
			local hitDesc = false
			local ac = w.advCfg
			if type(ac) == [[table]] then
				table.insert(tried, [[acfg:]] .. dumpCfg(ac))
				-- 111g：名字键实锤是 RelicNameX（含羞草=RelicName1 等），三选项是秘宝体系；
				-- sOptionDesc 三卡同为 MikuDes10（事件级通用文案，翻译结果恰为模板默认值）。
				-- 专属描述走 tbOption[idx]（秘宝 Id 或选项子表）到 GetRelicConfig 取。
				local opt = ac.tbOption
				-- 111t：秘宝三选一卡（第 112 节，战斗格 BattleJigsawReward）。
				-- 112c：秘宝卡条目已改挂 OptionType 10（原版选卡 UI 只认 1..10，type 11
				-- 一张卡都不建，弹空白面板）。识别口径=type 10 且卡 Id 前缀 11
				-- （秘宝卡 11011..12275，原版奇器卡 9501..9530 前缀 9 不撞）。
				-- 拼图 Id 段 1011..1275 与奇器 Id 1001..1030 重叠，必须先于奇器路径按
				-- 拼图配置渲染：名字=GetJigsawConfig.sName、图标=SetTexture(nIcon)、
				-- 描述=基础属性、类别=GetJigsawConfig.nTalentType。
				-- 112i：识别口径修正。秘宝卡选项 Id=12011..12275（12000 与拼图 Id 相加），
				-- 千位前缀是 12——112c 写的 sub(nId,1,2)==[[11]] 永远不命中
				-- （探针实锤：卡面名字是 111b 兜底挪的，描述落到通用文案，111t 从未生效）。
				-- 改用 math.floor(nId/1000)==12（禁字符无法用比较运算，除法取整等价）。
				-- 奇器卡 9501..9530 → floor=9 不撞；原版其他 type 10 卡不在 12 段。
				if
					ac.nOptionType == 11 or (ac.nOptionType == 10 and math.floor((tonumber(ac.nId) or 0) / 1000) == 12)
				then
					w.bMikuKind = [[jig]]
					local oidJ = nil
					if type(opt) == [[table]] and type(opt[1]) == [[number]] then
						oidJ = opt[1]
					end
					if oidJ ~= nil and type(BagRogueConfig.GetJigsawConfig) == [[function]] then
						local okJ2, jc = pcall(BagRogueConfig.GetJigsawConfig, BagRogueConfig, oidJ)
						table.insert(tried, [[jigpick:]] .. tostring(oidJ) .. [[ ]] .. dumpCfg(jc))
						if okJ2 and type(jc) == [[table]] then
							local bannerJ = nil
							local okN2, nm2 = pcall(Text, jc.sName)
							if okN2 and nm2 ~= nil then
								bannerJ = tostring(nm2)
							end
							-- 112c：类别标签（nTalentType → GetTalentTypeConfig[1].sName），
							-- 拼进名字横幅，与奇器卡「含羞草 · 生机」版式对齐。
							if
								type(jc.nTalentType) == [[number]]
								and type(BagRogueConfig.GetTalentTypeConfig) == [[function]]
							then
								local okT3, tc3 =
									pcall(BagRogueConfig.GetTalentTypeConfig, BagRogueConfig, jc.nTalentType)
								local t13 = nil
								if okT3 and type(tc3) == [[table]] then
									t13 = tc3[1]
								end
								if type(t13) == [[table]] and type(t13.sName) == [[string]] then
									local okX3, tx3 = pcall(Text, t13.sName)
									if okX3 and tx3 ~= nil and tostring(tx3) ~= [[]] then
										if bannerJ == nil then
											bannerJ = tostring(tx3)
										else
											bannerJ = bannerJ .. [[ · ]] .. tostring(tx3)
										end
									end
								end
							end
							if type(bannerJ) == [[string]] and bannerJ ~= [[]] then
								setSub(w, [[TxtStoryName]], bannerJ)
								setSub(w, [[TxtPropsName]], [[]])
							end
							if type(jc.nIcon) == [[number]] then
								local okI2, iw2 = pcall(w.GetSubWidget, w, [[ImgIcon]])
								if okI2 and iw2 ~= nil then
									pcall(function()
										iw2:SetTexture(jc.nIcon)
										return true
									end)
								end
							end
							-- 112j：分段组装，模拟商店卡文本版式：
							-- 属性行 / 察刻经验 / 天赋类别行 / 增益效果 / [n] 词条。
							-- 选卡模板只有 TxtStory 一个文本块，用 string.char(10) 换行分节。
							local nl2 = string.char(10)
							-- 112m：属性名与数值的连接符（字符四十三），图录版式为「攻击43号字符203」。
							local plus2 = string.char(43)
							-- 112k：tbAttribute/tbTalentNum 客户端实为数组子表结构（tal 探针
							-- 实锤 tbTalentNum={1:(table),2:(table)}），兼容两种形态：number
							-- 映射（键=类别Id）或子表（候选键名取类别/数值），同时深一层
							-- dump 子表键值（tale:/atte: 探针），键名猜错时下轮日志可定位。
							local partsA = {}
							local partsJ = {}
							local at2 = jc.tbAttribute or jc.Attribute
							if type(at2) == [[table]] then
								local lab2 = {}
								lab2.AttackNum = [[攻击]]
								lab2.DefenceNum = [[防御]]
								lab2.HealthNum = [[最大生命]]
								lab2.nAttackNum = [[攻击]]
								lab2.nDefenceNum = [[防御]]
								lab2.nHealthNum = [[最大生命]]
								lab2.nAttack = [[攻击]]
								lab2.nDefence = [[防御]]
								lab2.nHealth = [[生命]]
								for k2, v2 in pairs(at2) do
									if type(v2) == [[number]] and lab2[k2] then
										table.insert(partsA, lab2[k2] .. [[ ]] .. tostring(v2))
									elseif type(v2) == [[table]] then
										local dv2 = {}
										for k5, v5 in pairs(v2) do
											table.insert(dv2, tostring(k5) .. [[=]] .. tostring(v5))
										end
										table.insert(
											tried,
											[[atte:]] .. tostring(k2) .. [[ ]] .. table.concat(dv2, [[,]])
										)
										-- 112m：atte 探针实锤子表为数组形态 v2[1]=属性枚举名 v2[2]=数值
										-- （例 1=AttackNum,2=203）。枚举名经 lab2 映射中文，仅三种封闭集合。
										local vv2 = v2.nNum or v2.Num or v2.nValue or v2.nCount or v2.nAttributeVal
										local nm2v = nil
										if type(v2[1]) == [[string]] and lab2[v2[1]] ~= nil then
											nm2v = lab2[v2[1]]
											if type(v2[2]) == [[number]] then
												vv2 = v2[2]
											end
										else
											local tp2 = v2.nType or v2.Type or v2.nAttributeType or v2.nAttributeNum
											if type(v2[1]) == [[number]] then
												tp2 = v2[1]
											end
											if type(v2[2]) == [[number]] then
												vv2 = v2[2]
											end
											tp2 = tp2 or tonumber(k2)
											if tp2 == 1 then
												nm2v = [[攻击]]
											end
											if tp2 == 2 then
												nm2v = [[防御]]
											end
											if tp2 == 3 then
												nm2v = [[最大生命]]
											end
										end
										if nm2v ~= nil and type(vv2) == [[number]] then
											table.insert(partsA, nm2v .. plus2 .. tostring(vv2))
										end
									end
								end
							end
							-- 112j：察刻经验区——类别名走 GetTalentTypeConfig(类别Id)[1].sName
							-- （111j 奇器类别同源）。
							local tal2 = {}
							local ttn2 = jc.tbTalentNum
							if type(ttn2) == [[table]] and type(BagRogueConfig.GetTalentTypeConfig) == [[function]] then
								for k4, v4 in pairs(ttn2) do
									local tid4 = nil
									local val4 = nil
									if type(v4) == [[number]] then
										tid4 = tonumber(k4)
										val4 = v4
									elseif type(v4) == [[table]] then
										local dv4 = {}
										for k5, v5 in pairs(v4) do
											table.insert(dv4, tostring(k5) .. [[=]] .. tostring(v5))
										end
										table.insert(
											tried,
											[[tale:]] .. tostring(k4) .. [[ ]] .. table.concat(dv4, [[,]])
										)
										-- 112m：tale 探针实锤子表为数组形态 v4[1]=篆痕类别Id v4[2]=累计层数
										-- （例 1=11,2=3）。类别名走 GetTalentTypeConfig（111c 横幅同源已实锤）。
										tid4 = v4.nTalentType or v4.TalentType or v4.nId or v4.Id
										val4 = v4.nNum
											or v4.Num
											or v4.nTalentNum
											or v4.TalentNum
											or v4.nValue
											or v4.nCount
										if type(v4[1]) == [[number]] then
											tid4 = v4[1]
										end
										if type(v4[2]) == [[number]] then
											val4 = v4[2]
										end
									end
									if tid4 ~= nil and val4 ~= nil then
										local nm4 = tostring(tid4)
										local ok4, tc4 = pcall(BagRogueConfig.GetTalentTypeConfig, BagRogueConfig, tid4)
										if
											ok4
											and type(tc4) == [[table]]
											and type(tc4[1]) == [[table]]
											and type(tc4[1].sName) == [[string]]
										then
											local okn4, tn4 = pcall(Text, tc4[1].sName)
											if okn4 and tn4 ~= nil and tostring(tn4) ~= [[]] then
												nm4 = tostring(tn4)
											end
										end
										table.insert(tal2, nm4 .. [[ ]] .. tostring(val4))
									end
								end
							end
							-- 112i：节点 JA 词条渲染（与商店货架同源同键）。卡面 w.idx 是选项序号
							-- （探针实锤 idx=3），拼图 Id 在 tbOption[1]；JA 键=GetAffixStrId(拼图Id)。
							-- 词条行 [n] xxx 追加在属性后，与商店/图录版式对齐；选定后服务端发放
							-- 同一批 JA 词条进背包，所见即所得。
							local jaJ = nil
							if
								type(BagRogue) == [[table]]
								and type(BagRogue.GetCurWalkNode) == [[function]]
								and type(BagRogue.GetNodeInfo) == [[function]]
								and type(BagRogue.GetAffixStrId) == [[function]]
								and type(oidJ) == [[number]]
							then
								local okw2, walk2 = pcall(BagRogue.GetCurWalkNode, BagRogue)
								local info2 = nil
								if okw2 and walk2 ~= nil then
									local oki2, inf2 = pcall(BagRogue.GetNodeInfo, BagRogue, walk2)
									if oki2 then
										info2 = inf2
									end
								end
								if type(info2) == [[table]] and type(info2.JA) == [[table]] then
									local okk2, key2b = pcall(BagRogue.GetAffixStrId, BagRogue, oidJ)
									if okk2 and type(key2b) == [[string]] then
										jaJ = info2.JA[key2b]
									end
								end
							end
							table.insert(tried, [[jaJ:]] .. type(jaJ) .. [[/]] .. (jaJ and #jaJ or 0))
							if type(jaJ) == [[table]] then
								for n2 = 1, #jaJ do
									if type(BagRogueConfig.GetAffixConfig) == [[function]] then
										local oka2, ac3 = pcall(BagRogueConfig.GetAffixConfig, BagRogueConfig, jaJ[n2])
										if oka2 and type(ac3) == [[table]] and type(ac3.sDes) == [[string]] then
											local okt2, tx2 = pcall(Text, ac3.sDes, table.unpack(ac3.tbDesVal or {}))
											if okt2 and tx2 ~= nil then
												table.insert(partsJ, string.format([[[%d] ]], n2) .. tostring(tx2))
											end
										end
									end
								end
							end
							-- 112j：商店卡同款文本版式——属性 / 篆痕行 / 增益效果 / 词条。
							-- 112m：tbTalentNum 实锤为篆痕类别与层数（talent.json TalentType），
							-- 标题由「察刻经验」改为「篆痕」（图录 tab 名 Other_ManualTab1 同词）。
							local ekao2 = nil
							local zeng2 = nil
							if type(utf8) == [[table]] and type(utf8.char) == [[function]] then
								ekao2 = utf8.char(0x7BC6, 0x75D5)
								zeng2 = utf8.char(0x589E, 0x76CA, 0x6548, 0x679C)
							end
							local out2 = {}
							for _, s7 in ipairs(partsA) do
								table.insert(out2, s7)
							end
							if #tal2 ~= 0 and ekao2 ~= nil then
								table.insert(out2, ekao2)
								for _, s7 in ipairs(tal2) do
									table.insert(out2, s7)
								end
							end
							if #partsJ ~= 0 and zeng2 ~= nil then
								table.insert(out2, zeng2)
								for _, s7 in ipairs(partsJ) do
									table.insert(out2, s7)
								end
							end
							if #out2 ~= 0 then
								setSub(w, [[TxtStory]], table.concat(out2, nl2))
								hitDesc = true
							end
							-- 112m：dump 商店货架 item widget（全局 rogue25 系列）的原版显示函数
							-- 字节码，供属性行与篆痕行版式精确比对。函数名字拼接不含禁字符。
							pcall(function()
								for gk, gv in pairs(_G) do
									if
										type(gk) == [[string]]
										and string.find(gk, [[rogue25]], 1, true) ~= nil
										and type(gv) == [[table]]
									then
										for mk, mv in pairs(gv) do
											if type(mv) == [[function]] then
												local okd2, d2 = pcall(string.dump, mv)
												if okd2 and type(d2) == [[string]] and math.min(#d2, 201) == 201 then
													local f9 = io.open(
														[[D:/DSH/.tools/rg25dump_]]
															.. gk
															.. [[_]]
															.. tostring(mk)
															.. [[.bin]],
														[[wb]]
													)
													if f9 ~= nil then
														f9:write(d2)
														f9:close()
													end
												end
											end
										end
									end
								end
							end)
						end
					end
				elseif type(opt) == [[table]] and type(w.idx) == [[number]] then
					table.insert(tried, [[topt:]] .. dumpCfg(opt))
					-- 111h：tbOption 实锤只有 1 个元素（topt:1:(number)），原版名字分支
					-- GETI C=1 取 tbOption[1]——Id 在 [1]，不在 [w.idx]。
					local oid = nil
					if type(opt[1]) == [[number]] then
						oid = opt[1]
					elseif type(opt[w.idx]) == [[number]] then
						oid = opt[w.idx]
					end
					if oid ~= nil and type(BagRogueConfig.GetRelicConfig) == [[function]] then
						local okR, rc = pcall(BagRogueConfig.GetRelicConfig, BagRogueConfig, oid)
						table.insert(tried, [[relic]] .. tostring(oid) .. [[:]] .. dumpCfg(rc))
						if type(rc) == [[table]] then
							-- 111s：奇器卡种类标记（标题=迷雾的酬谢）与显式 SetTexture(rc.nIcon)
							-- 覆盖原版图标源（首卡炙热炉火图标显示错误，配置 Id 1001444 与
							-- advCfg.nOptionIcon 一致但画面是别的东西——原版 type 10 分支可能
							-- 从别的表取了图标；111p 实证 ImgIcon:SetTexture 可用）。
							w.bMikuKind = [[relic]]
							if type(rc.nIcon) == [[number]] then
								local okI9, iw9 = pcall(w.GetSubWidget, w, [[ImgIcon]])
								if okI9 and iw9 ~= nil then
									local okS9 = pcall(function()
										iw9:SetTexture(rc.nIcon)
										return true
									end)
									if okS9 ~= true then
										okS9 = pcall(function()
											return _G.SetTexture(iw9, rc.nIcon)
										end)
									end
									table.insert(tried, [[seticon:]] .. tostring(rc.nIcon) .. [[/]] .. tostring(okS9))
								end
							end
							local names = {
								[[sDes]],
								[[sDesc]],
								[[sIntroduce]],
								[[sText]],
								[[sStory]],
								[[sTip]],
								[[sOptionDesc]],
							}
							for _, nn in ipairs(names) do
								if type(rc[nn]) == [[string]] and rc[nn] ~= [[]] then
									local okT, tv = pcall(Text, rc[nn], table.unpack(rc.tbDesVal or {}))
									if okT and tv ~= nil and tostring(tv) ~= [[]] then
										setSub(w, [[TxtStory]], tostring(tv))
										table.insert(
											tried,
											[[hit:relic.]] .. nn .. [[ val:]] .. string.sub(tostring(tv), 1, 48)
										)
										hitDesc = true
										break
									end
								end
							end
							-- 111i：relic 配置实锤没有描述字段（只有 sName/nAffix/nIcon 等），
							-- 专属效果描述在词条表：rc.nAffix（实锤 620）→ GetAffixConfig 的
							-- sDes 与 tbDesVal（111 秘宝卡同源）。
							if
								hitDesc ~= true
								and type(rc.nAffix) == [[number]]
								and type(BagRogueConfig.GetAffixConfig) == [[function]]
							then
								local okA, ac2 = pcall(BagRogueConfig.GetAffixConfig, BagRogueConfig, rc.nAffix)
								table.insert(tried, [[affix:]] .. dumpCfg(ac2))
								if
									okA
									and type(ac2) == [[table]]
									and type(ac2.sDes) == [[string]]
									and ac2.sDes ~= [[]]
								then
									local okT, tv = pcall(Text, ac2.sDes, table.unpack(ac2.tbDesVal or {}))
									if okT and tv ~= nil and tostring(tv) ~= [[]] then
										setSub(w, [[TxtStory]], tostring(tv))
										table.insert(
											tried,
											[[hit:affix.]]
												.. tostring(rc.nAffix)
												.. [[ val:]]
												.. string.sub(tostring(tv), 1, 48)
										)
										hitDesc = true
									end
								end
							end
						end
					elseif type(oid) == [[table]] then
						table.insert(tried, [[opt:]] .. dumpCfg(oid))
						local names = {
							[[sDes]],
							[[sDesc]],
							[[sOptionDesc]],
							[[sText]],
							[[sStory]],
							[[sIntroduce]],
							[[sTip]],
						}
						for _, nn in ipairs(names) do
							if type(oid[nn]) == [[string]] and oid[nn] ~= [[]] then
								local okT, tv = pcall(Text, oid[nn], table.unpack(oid.tbDesVal or {}))
								if okT and tv ~= nil then
									setSub(w, [[TxtStory]], tostring(tv))
									table.insert(
										tried,
										[[hit:opt.]] .. nn .. [[ val:]] .. string.sub(tostring(tv), 1, 48)
									)
									hitDesc = true
									break
								end
							end
						end
					end
				end
				if hitDesc ~= true and type(ac.sOptionDesc) == [[string]] and ac.sOptionDesc ~= [[]] then
					local okT, tv = pcall(Text, ac.sOptionDesc, table.unpack(ac.tbOption or {}))
					if okT and tv ~= nil then
						setSub(w, [[TxtStory]], tostring(tv))
						table.insert(tried, [[hit:acfg.sOptionDesc]])
						hitDesc = true
					end
				end
			end
			if
				type(BagRogueConfig) == [[table]]
				and type(BagRogueConfig.GetCurTimeConfig) == [[function]]
				and type(Cash) == [[table]]
				and type(Cash.GetMoneyCfgInfo) == [[function]]
			then
				local okC, tc = pcall(BagRogueConfig.GetCurTimeConfig, BagRogueConfig)
				if okC and type(tc) == [[table]] and tc.nKeyItem ~= nil then
					local okM, mc = pcall(Cash.GetMoneyCfgInfo, Cash, tc.nKeyItem)
					table.insert(tried, [[money:]] .. dumpCfg(mc))
				end
			else
				table.insert(tried, [[cashnil:]] .. type(Cash))
			end
			table.insert(tried, [[wcard:]] .. dumpCfg(w))
			local globals = {}
			for k, v in pairs(_G) do
				if type(k) == [[string]] and type(v) == [[table]] then
					if
						string.find(k, [[Item]]) ~= nil
						or string.find(k, [[Prop]]) ~= nil
						or string.find(k, [[Cash]]) ~= nil
					then
						table.insert(globals, k)
					end
				end
			end
			table.sort(globals)
			-- 111k：白底板探查。选卡 nOptionType=10 不匹配 Show 的任何图标分支，
			-- 金色图标另有机制；白色底板是模板静态控件。dump ImgIcon 自身字段，
			-- 按候选名探测底板控件（下一轮按探测结果隐藏/换图）。
			local okG5, si = pcall(w.GetSubWidget, w, [[ImgIcon]])
			if okG5 and si ~= nil then
				table.insert(tried, [[icon:]] .. dumpCfg(si))
			end
			do
				local bgnames = {
					[[ImgIconBg]],
					[[ImgBg]],
					[[ImgDi]],
					[[ImgKuang]],
					[[ImgQuality]],
					[[PanelIcon]],
					[[ImgBase]],
					[[ImgItemBg]],
					[[ImgIconBg1]],
					[[ImgIconBg2]],
					[[ImgBox]],
					[[ImgWhite]],
					[[ImgIconDi]],
				}
				for _, bn in ipairs(bgnames) do
					local okg6, s6 = pcall(w.GetSubWidget, w, bn)
					if okg6 and s6 ~= nil then
						table.insert(tried, [[bgfound:]] .. bn .. [[:]] .. dumpCfg(s6))
						-- 111m：反汇编实锤原版隐藏控件用 WidgetUtils.Collapsed(w)。
						if bn == [[ImgBg]] then
							local okw7, wu7 = pcall(function()
								return WidgetUtils
							end)
							local okc7 = false
							if okw7 and type(wu7) == [[table]] and type(wu7.Collapsed) == [[function]] then
								okc7 = pcall(wu7.Collapsed, s6)
							end
							table.insert(tried, [[bghide:]] .. tostring(okc7))
						end
					end
				end
			end
			-- 111n：白块不是 ImgBg（collapsed:true 但画面无变化）。父链探查与
			-- 候选名 v2，找到即 Collapsed（bg 名单隐藏无损），日志记父名。
			do
				local function parentName(sw)
					local okp, pf = pcall(function()
						return sw.GetParent
					end)
					if okp and pf ~= nil then
						local okp2, pw = pcall(pf, sw)
						if okp2 and pw ~= nil then
							local okn2, nf = pcall(function()
								return pw.GetName
							end)
							if okn2 and nf ~= nil then
								local okn3, nm2 = pcall(nf, pw)
								return tostring(nm2)
							end
						end
					end
					return [[-]]
				end
				local okG5b, si5 = pcall(w.GetSubWidget, w, [[ImgIcon]])
				if okG5b and si5 ~= nil then
					table.insert(tried, [[iparent:]] .. parentName(si5))
				end
				local bgn2 = {
					[[ImageBg]],
					[[ImgBG]],
					[[Bg]],
					[[BgIcon]],
					[[IconBg]],
					[[ImgIconBack]],
					[[ImgBack]],
					[[ImgDiBan]],
					[[ImgSlot]],
					[[ImgGrid]],
					[[ImgCell]],
					[[ImgSquare]],
					[[ImgRect]],
					[[ImgPaper]],
					[[ImgCard]],
					[[WhiteBg]],
					[[ImgWhiteBg]],
					[[BgWhite]],
					[[ImgBaseBg]],
					[[ImgZheZhao]],
					[[ImgLight]],
					[[ImgGlow]],
					[[ImgUnder]],
				}
				for _, bn2 in ipairs(bgn2) do
					local okg8, s8 = pcall(w.GetSubWidget, w, bn2)
					if okg8 and s8 ~= nil then
						local hid = false
						local okw8, wu8 = pcall(function()
							return WidgetUtils
						end)
						if okw8 and type(wu8) == [[table]] and type(wu8.Collapsed) == [[function]] then
							hid = pcall(wu8.Collapsed, s8)
						end
						table.insert(tried, [[bg2:]] .. bn2 .. [[/]] .. tostring(hid) .. [[/p=]] .. parentName(s8))
					end
				end
			end
			-- 111o：iparent 实锤 ImgIcon 的父容器是 PanelStory，白块是其兄弟
			-- 控件。枚举 PanelStory 子控件（GetChildrenCount/GetChildAt），
			-- 名字含 Img/Image 且非 ImgIcon 的 Collapsed，全部落日志。
			do
				local okG5c, si6 = pcall(w.GetSubWidget, w, [[ImgIcon]])
				if okG5c and si6 ~= nil then
					local okp9, pf9 = pcall(function()
						return si6.GetParent
					end)
					if okp9 and pf9 ~= nil then
						local okp10, pw9 = pcall(pf9, si6)
						if okp10 and pw9 ~= nil then
							local okcc, cf9 = pcall(function()
								return pw9.GetChildrenCount
							end)
							local okca, caf9 = pcall(function()
								return pw9.GetChildAt
							end)
							if okcc and cf9 ~= nil and okca and caf9 ~= nil then
								local okn4, cnt = pcall(cf9, pw9)
								cnt = tonumber(cnt) or 0
								table.insert(tried, [[pstorycnt:]] .. tostring(cnt))
								for i = 0, cnt - 1 do
									local okch, chw = pcall(caf9, pw9, i)
									if okch and chw ~= nil then
										local nmx = [[-]]
										local oknf2, nf2 = pcall(function()
											return chw.GetName
										end)
										if oknf2 and nf2 ~= nil then
											local okn5, nm3 = pcall(nf2, chw)
											nmx = tostring(nm3)
										end
										table.insert(tried, [[child]] .. tostring(i) .. [[:]] .. nmx)
										if
											nmx ~= [[ImgIcon]]
											and (string.find(nmx, [[Img]]) ~= nil or string.find(nmx, [[Image]]) ~= nil)
										then
											local okh9, wu9 = pcall(function()
												return WidgetUtils
											end)
											local hid9 = false
											if
												okh9
												and type(wu9) == [[table]]
												and type(wu9.Collapsed) == [[function]]
											then
												hid9 = pcall(wu9.Collapsed, chw)
											end
											table.insert(tried, [[hid]] .. tostring(i) .. [[:]] .. tostring(hid9))
										end
									end
								end
							end
						end
					end
				end
			end
			-- 111q：白块根因修正。type 10 不走 Show 的任何面板折叠分支，而奇器卡
			-- （type 2）会 Collapsed PanelPath 与 PanelRandom——白块在这两个面板里
			-- （bg2 探到的 Bg 父容器正是 PanelPath）。补齐同款折叠，PanelStory
			-- （描述区）保持可见。
			do
				local okwq, wuq = pcall(function()
					return WidgetUtils
				end)
				if okwq and type(wuq) == [[table]] and type(wuq.Collapsed) == [[function]] then
					local pns = { [[PanelPath]], [[PanelRandom]] }
					for _, pn in ipairs(pns) do
						local okpq, pwq = pcall(w.GetSubWidget, w, pn)
						if okpq and pwq ~= nil then
							local okcq = pcall(wuq.Collapsed, pwq)
							table.insert(tried, [[panel:]] .. pn .. [[/]] .. tostring(okcq))
						end
					end
				end
			end
			local lfd = io.open(sLog, [[a]])
			if lfd then
				lfd:write(
					[[choose desc idx=]]
						.. tostring(w.idx)
						.. [[ ]]
						.. table.concat(tried, [[ ]])
						.. [[ globals=]]
						.. table.concat(globals, [[,]])
				)
				lfd:write(string.char(10))
				lfd:close()
			end
			-- 111j：类别标签。图录奇器实锤有类别（飓风→风雪），数据链
			-- tbOption[1] → GetRelicConfig.nTalentType → GetTalentTypeConfig。
			-- 卡模板没有独立标签控件（Show 反汇编全控件清单无），拼进名字横幅：
			-- 「含羞草 · 生机」。string.find 纯文本比较防重复拼。
			-- 112c：拼图卡（bMikuKind=jig）类别已在 111t 分支按 GetJigsawConfig 处理，
			-- 且拼图 Id 1011..1030 与奇器 Id 撞表（GetRelicConfig 会命中错的奇器），这里跳过。
			if
				w.bMikuKind ~= [[jig]]
				and type(ac) == [[table]]
				and type(BagRogueConfig) == [[table]]
				and type(BagRogueConfig.GetRelicConfig) == [[function]]
				and type(BagRogueConfig.GetTalentTypeConfig) == [[function]]
			then
				local o2 = ac.tbOption
				if type(o2) == [[table]] and type(o2[1]) == [[number]] then
					local okR2, rc2 = pcall(BagRogueConfig.GetRelicConfig, BagRogueConfig, o2[1])
					if okR2 and type(rc2) == [[table]] and type(rc2.nTalentType) == [[number]] then
						local okT2, tc2 = pcall(BagRogueConfig.GetTalentTypeConfig, BagRogueConfig, rc2.nTalentType)
						if okT2 and type(tc2) == [[table]] then
							-- 111l：类别配置全字段落日志，确认 sName/sTypeName 取名是否命中。
							local lft = io.open(sLog, [[a]])
							if lft then
								-- 111m：GetTalentTypeConfig 返回 {1..5:子表} 索引表，dump 子表找类别名键。
								local sub1 = tc2[1]
								local sub2 = tc2[2]
								lft:write(
									[[choose talent idx=]]
										.. tostring(w.idx)
										.. [[ ]]
										.. dumpCfg(tc2)
										.. [[ SUB1:]]
										.. dumpCfg(sub1)
										.. [[ SUB2:]]
										.. dumpCfg(sub2)
								)
								lft:write(string.char(10))
								lft:close()
							end
							local tn = nil
							-- 111n：GetTalentTypeConfig 实锤返回 {1..5:等级子表}，类别名在子表
							-- sName（日志 SUB1 实锤 sName=bagrogue.TalentName10）。
							local t1c = tc2[1]
							if type(t1c) == [[table]] then
								tn = t1c.sName
								if type(tn) ~= [[string]] then
									tn = t1c.sTypeName
								end
							end
							if type(tn) ~= [[string]] then
								tn = tc2.sName
							end
							if type(tn) ~= [[string]] then
								tn = tc2.sTypeName
							end
							if type(tn) == [[string]] and tn ~= [[]] then
								local okN, tvn = pcall(Text, tn)
								if okN and tvn ~= nil and tostring(tvn) ~= [[]] then
									local okG3, sw3 = pcall(w.GetSubWidget, w, [[TxtStoryName]])
									if okG3 and sw3 ~= nil then
										local okH3, h3 = pcall(function()
											return sw3.GetText
										end)
										if okH3 and h3 ~= nil then
											local okV3, cur3 = pcall(h3, sw3)
											if
												okV3
												and type(cur3) == [[string]]
												and cur3 ~= [[]]
												and string.find(cur3, tostring(tvn), 1, true) == nil
											then
												setSub(w, [[TxtStoryName]], cur3 .. [[ · ]] .. tostring(tvn))
											end
										end
									end
								end
							end
						end
					end
				end
			end
			setTitles(w)
			return
		end
		local okn, nm = pcall(Text, cfg.sName)
		-- 111s：秘宝卡种类标记（标题=探索）。
		w.bMikuKind = [[jig]]
		if okn and nm ~= nil then
			setSub(w, [[TxtStoryName]], tostring(nm))
		end
		setSub(w, [[TxtPropsName]], [[]])
		local lines = {}
		local ja = nil
		if
			type(BagRogue) == [[table]]
			and type(BagRogue.GetCurWalkNode) == [[function]]
			and type(BagRogue.GetNodeInfo) == [[function]]
			and type(BagRogue.GetAffixStrId) == [[function]]
		then
			local okw, walk = pcall(BagRogue.GetCurWalkNode, BagRogue)
			local info = nil
			if okw and walk ~= nil then
				local oki, inf = pcall(BagRogue.GetNodeInfo, BagRogue, walk)
				if oki then
					info = inf
				end
			end
			if type(info) == [[table]] and type(info.JA) == [[table]] then
				local okk, key = pcall(BagRogue.GetAffixStrId, BagRogue, w.idx)
				if okk and type(key) == [[string]] then
					ja = info.JA[key]
				end
			end
		end
		if type(ja) == [[table]] then
			for n = 1, #ja do
				if type(BagRogueConfig.GetAffixConfig) == [[function]] then
					local oka, ac = pcall(BagRogueConfig.GetAffixConfig, BagRogueConfig, ja[n])
					if oka and type(ac) == [[table]] and type(ac.sDes) == [[string]] then
						local okt, tx = pcall(Text, ac.sDes, table.unpack(ac.tbDesVal or {}))
						if okt and tx ~= nil then
							table.insert(lines, string.format([[[%d] ]], n) .. tostring(tx))
						end
					end
				end
			end
		end
		if #lines ~= 0 then
			setSub(w, [[TxtStory]], table.concat(lines, string.char(10)))
		end
		setTitles(w)
	end
	if type(p.SaveWidget) == [[function]] then
		local origSave = p.SaveWidget
		p.SaveWidget = function(s2, key, w, ...)
			local r = origSave(s2, key, w, ...)
			fixCard(w)
			return r
		end
	end
	local function scanCards(t)
		-- 三层固定展开（面板 tbWidget[3][i] 结构），不用加法（禁字符）。
		if type(t) ~= [[table]] then
			return
		end
		for _, v in pairs(t) do
			if type(v) == [[table]] then
				if type(v.advCfg) == [[table]] then
					fixCard(v)
				else
					for _, v2 in pairs(v) do
						if type(v2) == [[table]] then
							if type(v2.advCfg) == [[table]] then
								fixCard(v2)
							else
								for _, v3 in pairs(v2) do
									if type(v3) == [[table]] and type(v3.advCfg) == [[table]] then
										fixCard(v3)
									end
								end
							end
						end
					end
				end
			end
		end
	end
	scanCards(p)
	-- 112c：选卡链路函数字节码 dump 与 ShowAdvChoose 参数探针。
	-- GM /lua 通道失效（NtfScript 客户端不执行），改由补丁在客户端落盘：
	-- BackpackChoose 实例/元表、BackpackMap 实例/元表、uw_backpack_choose_item2
	-- 模块的全部函数 dump 到 D:/DSH/.tools/c112_*.bin，供本地 luac54 反汇编；
	-- 并 wrap 地图面板 ShowAdvChoose 记录 D 全量（点节点时触发）。
	-- 每客户端会话只做一次（guard=BagRogue.bMikuChooseDump）。
	do
		local brD = BagRogue
		if type(brD) == [[table]] and brD.bMikuChooseDump ~= true then
			brD.bMikuChooseDump = true
			local function dumpFn(fn, nm)
				if type(fn) ~= [[function]] then
					return
				end
				local okd, chunk = pcall(string.dump, fn)
				if okd and type(chunk) == [[string]] then
					local f = io.open([[D:/DSH/.tools/c112_]] .. nm .. [[.bin]], [[wb]])
					if f then
						f:write(chunk)
						f:close()
					end
				end
			end
			dumpFn(p.Show, [[p_Show]])
			dumpFn(p.OnOpen, [[p_OnOpen]])
			local mt = getmetatable(p)
			if type(mt) == [[table]] then
				local ix = mt.__index
				if type(ix) == [[table]] then
					for k5, v5 in pairs(ix) do
						if type(k5) == [[string]] and type(v5) == [[function]] then
							dumpFn(v5, [[cp_]] .. k5)
						end
					end
				elseif type(ix) == [[function]] then
					dumpFn(ix, [[mt_index_fn]])
				end
			end
			local okM, mp = pcall(UI.GetUI, [[BackpackMap]])
			if okM and type(mp) == [[table]] then
				dumpFn(mp.ShowAdvChoose, [[map_ShowAdvChoose]])
				local mmt = getmetatable(mp)
				if type(mmt) == [[table]] and type(mmt.__index) == [[table]] then
					for k6, v6 in pairs(mmt.__index) do
						if type(k6) == [[string]] and type(v6) == [[function]] then
							dumpFn(v6, [[cm_]] .. k6)
						end
					end
				end
				if type(mp.ShowAdvChoose) == [[function]] then
					local oldSAC = mp.ShowAdvChoose
					mp.ShowAdvChoose = function(s3, d3, ja3, ...)
						local lfp = io.open(sLog, [[a]])
						if lfp then
							lfp:write([[sac dType=]] .. type(d3))
							if type(d3) == [[table]] then
								lfp:write([[ dLen=]] .. tostring(#d3))
								for i5 = 1, 3 do
									local e5 = d3[i5]
									if type(e5) == [[table]] then
										lfp:write(
											[[ e]] .. i5 .. [[ v1=]] .. tostring(e5[1]) .. [[ v2=]] .. tostring(e5[2])
										)
									end
								end
							end
							lfp:write([[ ja=]] .. type(ja3))
							lfp:write(string.char(10))
							lfp:close()
						end
						return oldSAC(s3, d3, ja3, ...)
					end
				end
			end
			-- 112d：Adventure 分支守卫探针。反汇编实锤 OnOpen 建卡前有两道守卫
			-- （查不到配置就静默跳过，0 卡 0 报错），直接探配置查找函数对
			-- 奇器卡 9515 与秘宝卡 12033 的返回，并 wrap OnOpen/GetWidget/
			-- SaveWidget 记录实参与建卡调用链。
			local cfgT = BagRogueConfig
			if type(cfgT) == [[table]] then
				local ids = { 1033, 1034, 1035, 1011, 1275, 12033 }
				for i9 = 1, 6 do
					local pid = ids[i9]
					local okA, aA = pcall(cfgT.GetAdventureConfig, cfgT, pid)
					if okA and type(aA) == [[table]] then
						logErr(
							[[gac:]]
								.. tostring(pid)
								.. [[ nId=]]
								.. tostring(aA.nId)
								.. [[ name=]]
								.. tostring(aA.sOptionName)
								.. [[ icon=]]
								.. tostring(aA.nOptionIcon)
						)
					else
						logErr([[gac:]] .. tostring(pid) .. [[ nil]])
					end
					local okJ, aJ = pcall(cfgT.GetJigsawConfig, cfgT, pid)
					if okJ and type(aJ) == [[table]] then
						logErr(
							[[gjc:]]
								.. tostring(pid)
								.. [[ nId=]]
								.. tostring(aJ.nId)
								.. [[ sub=]]
								.. tostring(aJ.nSubId)
								.. [[ name=]]
								.. tostring(aJ.sName)
								.. [[ icon=]]
								.. tostring(aJ.nIcon)
						)
					else
						logErr([[gjc:]] .. tostring(pid) .. [[ nil]])
					end
				end
				local tj = cfgT.tbJigsaw
				if type(tj) == [[table]] then
					local allk = {}
					for k8, v8 in pairs(tj) do
						local s8 = tostring(k8) .. [[=]] .. tostring(type(v8))
						if type(v8) == [[table]] then
							s8 = s8 .. [[/nId=]] .. tostring(v8.nId) .. [[/sub=]] .. tostring(v8.nSubId)
						end
						table.insert(allk, s8)
					end
					local head = {}
					for i9 = 1, 10 do
						head[i9] = allk[i9] or [[]]
					end
					logErr([[tbJigsaw cnt=]] .. tostring(#allk) .. [[ ]] .. table.concat(head, [[ ]]))
				else
					logErr([[tbJigsaw nil]])
				end
			end
			if type(p) == [[table]] and type(p.OnOpen) == [[function]] then
				local ooO = p.OnOpen
				p.OnOpen = function(pp, a1, a2, a3, a4)
					logErr(
						[[oo:1=]]
							.. dumpCfg(a1)
							.. [[ |2=]]
							.. dumpCfg(a2)
							.. [[ |3=]]
							.. dumpCfg(a3)
							.. [[ |4=]]
							.. dumpCfg(a4)
					)
					return ooO(pp, a1, a2, a3, a4)
				end
				if type(p.GetWidget) == [[function]] then
					local gwO = p.GetWidget
					p.GetWidget = function(pp, t9)
						logErr([[gw:]] .. dumpCfg(t9))
						return gwO(pp, t9)
					end
				end
				if type(p.SaveWidget) == [[function]] then
					local swO = p.SaveWidget
					p.SaveWidget = function(pp, t9, w9)
						logErr([[sw:]] .. dumpCfg(t9) .. [[ w=]] .. tostring(w9))
						return swO(pp, t9, w9)
					end
				end
			end
			local key2 = [[UMG.Backpack.Widgets.uw_backpack_choose_item2]]
			local mod2 = package.loaded[key2]
			if type(mod2) == [[table]] then
				for k7, v7 in pairs(mod2) do
					if type(k7) == [[string]] and type(v7) == [[function]] then
						dumpFn(v7, [[ci_]] .. k7)
					end
				end
			end
			-- 112h：图录面板（BackpackRiki）探针。图录里秘宝「增益效果」全显示问号——
			-- dump 图录模块与实例函数拿字节码；wrap UI.OpenInner 在图录打开时抓实例。
			local key3 = [[UMG.Backpack.Widgets.uw_backpack_riki]]
			local mod3 = package.loaded[key3]
			if type(mod3) == [[table]] then
				for kA, vA in pairs(mod3) do
					if type(kA) == [[string]] and type(vA) == [[function]] then
						dumpFn(vA, [[rk_]] .. kA)
					end
				end
			end
			if type(UI) == [[table]] and type(UI.OpenInner) == [[function]] and UI.bMikuRikiDump ~= true then
				UI.bMikuRikiDump = true
				local oldOI = UI.OpenInner
				UI.OpenInner = function(nm, ...)
					local r1 = table.pack(oldOI(nm, ...))
					if nm == [[BackpackRiki]] and UI.bMikuRikiDumped ~= true then
						UI.bMikuRikiDumped = true
						local okR, rp = pcall(UI.GetUI, [[BackpackRiki]])
						if okR and type(rp) == [[table]] then
							dumpFn(rp.OnOpen, [[ri_OnOpen]])
							dumpFn(rp.Show, [[ri_Show]])
							local rmt = getmetatable(rp)
							if type(rmt) == [[table]] and type(rmt.__index) == [[table]] then
								for kR, vR in pairs(rmt.__index) do
									if type(kR) == [[string]] and type(vR) == [[function]] then
										dumpFn(vR, [[cr_]] .. kR)
									end
								end
							end
						end
					end
					return table.unpack(r1, 1, r1.n)
				end
			end
			-- 112n：图录「？」详情函数补抓。box OnSelectChange 实锤详情渲染走
			-- self.ItemInfo:Show({tpCfg=item.info, nType=ShowItemType.Riki})，
			-- ItemInfo 类不在 uw_backpack_riki 模块表。两路补抓：一 wrap OpenInner
			-- 在图录打开时遍历页实例子 widget（含 ItemInfo）及其元表函数；二同一
			-- 时机枚举 package.loaded 全部 backpack 模块的函数。独立标志防旧
			-- guard（bMikuRikiDump/bMikuRikiDumped 跨重登持续）拦截。
			if type(UI) == [[table]] and type(UI.OpenInner) == [[function]] and UI.bMikuRikiDump3 ~= true then
				UI.bMikuRikiDump3 = true
				local oldOI3 = UI.OpenInner
				UI.OpenInner = function(nm, ...)
					local r3 = table.pack(oldOI3(nm, ...))
					if nm == [[BackpackRiki]] and UI.bMikuRikiDumped2 ~= true then
						UI.bMikuRikiDumped2 = true
						local okR3, rp3 = pcall(UI.GetUI, [[BackpackRiki]])
						if okR3 and type(rp3) == [[table]] then
							for kF, vF in pairs(rp3) do
								if type(kF) == [[string]] and type(vF) == [[table]] then
									for kR3, vR3 in pairs(vF) do
										if type(kR3) == [[string]] and type(vR3) == [[function]] then
											dumpFn(vR3, [[cf_]] .. kF .. [[_]] .. kR3)
										end
									end
									local rmt3 = getmetatable(vF)
									if type(rmt3) == [[table]] and type(rmt3.__index) == [[table]] then
										for kR4, vR4 in pairs(rmt3.__index) do
											if type(kR4) == [[string]] and type(vR4) == [[function]] then
												dumpFn(vR4, [[cx_]] .. kF .. [[_]] .. kR4)
											end
										end
									end
								end
							end
						end
						for mk5, mv5 in pairs(package.loaded) do
							if
								type(mk5) == [[string]]
								and string.find(mk5, [[backpack]], 1, true) ~= nil
								and type(mv5) == [[table]]
							then
								for mk6, mv6 in pairs(mv5) do
									if type(mk6) == [[string]] and type(mv6) == [[function]] then
										dumpFn(mv6, [[pk_]] .. mk5 .. [[_]] .. mk6)
									end
								end
							end
						end
					end
					return table.unpack(r3, 1, r3.n)
				end
			end
			-- 112o：nm==BackpackRiki 从未命中（ri_/cr_ 零产物），图录 OpenInner
			-- 注册名未知。放宽触发：面板名记录（oi: 前 30 个）与名字含 ackpack
			-- 的面板打开即 dump（页实例子 widget 与 backpack 模块全集）。
			if type(UI) == [[table]] and type(UI.OpenInner) == [[function]] and UI.bMikuRikiDump4 ~= true then
				UI.bMikuRikiDump4 = true
				local oldOI4 = UI.OpenInner
				UI.OpenInner = function(nm, ...)
					local r4 = table.pack(oldOI4(nm, ...))
					local cnt4 = tonumber(UI.bMikuOICnt) or 0
					if math.min(cnt4, 30) ~= 30 then
						UI.bMikuOICnt = cnt4 - -1
						logErr([[oi:]] .. tostring(nm))
					end
					if
						type(nm) == [[string]]
						and string.find(nm, [[ackpack]], 1, true) ~= nil
						and UI.bMikuRikiDumped2 ~= true
					then
						UI.bMikuRikiDumped2 = true
						local rp4 = nil
						local okR4, rpA = pcall(UI.GetUI, nm)
						if okR4 and type(rpA) == [[table]] then
							rp4 = rpA
						end
						if rp4 == nil then
							local okR5, rpB = pcall(UI.GetUI, [[BackpackRiki]])
							if okR5 and type(rpB) == [[table]] then
								rp4 = rpB
							end
						end
						if type(rp4) == [[table]] then
							for kF4, vF4 in pairs(rp4) do
								if type(kF4) == [[string]] and type(vF4) == [[table]] then
									for kR5, vR5 in pairs(vF4) do
										if type(kR5) == [[string]] and type(vR5) == [[function]] then
											dumpFn(vR5, [[cf_]] .. kF4 .. [[_]] .. kR5)
										end
									end
									local rmt4 = getmetatable(vF4)
									if type(rmt4) == [[table]] and type(rmt4.__index) == [[table]] then
										for kR6, vR6 in pairs(rmt4.__index) do
											if type(kR6) == [[string]] and type(vR6) == [[function]] then
												dumpFn(vR6, [[cx_]] .. kF4 .. [[_]] .. kR6)
											end
										end
									end
								end
							end
						end
						for mk7, mv7 in pairs(package.loaded) do
							if
								type(mk7) == [[string]]
								and string.find(mk7, [[backpack]], 1, true) ~= nil
								and type(mv7) == [[table]]
							then
								for mk8, mv8 in pairs(mv7) do
									if type(mk8) == [[string]] and type(mv8) == [[function]] then
										dumpFn(mv8, [[pk_]] .. mk7 .. [[_]] .. mk8)
									end
								end
							end
						end
					end
					return table.unpack(r4, 1, r4.n)
				end
			end
		end
	end
	logErr([[choose text fix installed]])
end
local function tryPatchAfterOpen()
	-- 第 108 节：背包归置 SetItemPos 崩溃护栏（用户报过一次 invalid parameter A，
	-- 复现不稳定）。包 uw_backpack_bag_jigsaw.SetItemPos：先走原函数，崩了再
	-- 手动摆有效项、坏项跳过并记日志（module 级幂等，新实例创建时拷到新副本）。
	pcall(function()
		local kJ = [[UMG.Backpack.Widgets.uw_backpack_bag_jigsaw]]
		local J = package.loaded[kJ]
		if type(J) == [[table]] and type(J.SetItemPos) == [[function]] and J.bMikuPosGuard ~= true then
			J.bMikuPosGuard = true
			local origPos = J.SetItemPos
			J.SetItemPos = function(s2, ...)
				local okC, errC = pcall(origPos, s2, ...)
				if okC then
					return
				end
				local g = s2.tbGrid
				for _, w in pairs(s2.tbOnGridItem or {}) do
					if type(w) == [[table]] and w.nPos ~= nil and type(g) == [[table]] then
						local cell = g[w.nPos]
						if cell and cell.Data and cell.Data.pos and w.anchorOffset and w.RenderTransform then
							pcall(function()
								w.Slot:SetPosition(cell.Data.pos - w.anchorOffset * w.RenderTransform.Scale)
							end)
						end
					end
				end
				local lf = io.open(sLog, [[a]])
				if lf then
					lf:write([[SetItemPos guard: ]] .. tostring(errC))
					lf:write(string.char(10))
					for _, w in pairs(s2.tbOnGridItem or {}) do
						local okCell = false
						if type(w) == [[table]] and w.nPos ~= nil and type(g) == [[table]] then
							local cell = g[w.nPos]
							if cell and cell.Data and cell.Data.pos then
								okCell = true
							end
						end
						if not okCell then
							lf:write(
								[[bad u=]]
									.. tostring(w and w.uId)
									.. [[ pos=]]
									.. tostring(w and w.nPos)
									.. [[ dir=]]
									.. tostring(w and w.nDir)
									.. [[ tp=]]
									.. tostring(w and w.tpCfg and w.tpCfg.ID)
							)
							lf:write(string.char(10))
						end
					end
					lf:close()
				end
			end
		end
	end)
	local okI, pi = pcall(UI.GetUI, sUI)
	if okI and type(pi) == [[table]] then
		local did = patchShopInst(pi)
		if did and pi.__bOpen == true then
			pcall(function()
				pi:RefreshShop()
			end)
		end
	end
	pcall(patchChooseText)
	-- 111r：队伍 buff 被动探针。组合效果查看页读谁、返回什么结构，开页即记录。
	-- BagRogue 模块可写（bMiku* 旗标先例），幂等守标防重包。
	do
		local BR = _G.BagRogue
		if type(BR) == [[table]] then
			local function dumpRow(t)
				if type(t) ~= [[table]] then
					return tostring(t)
				end
				local ps = {}
				for k, v in pairs(t) do
					if type(k) == [[string]] or type(k) == [[number]] then
						if type(v) == [[string]] then
							table.insert(ps, tostring(k) .. [[=]] .. string.sub(v, 1, 40))
						elseif type(v) == [[number]] or type(v) == [[boolean]] then
							table.insert(ps, tostring(k) .. [[=]] .. tostring(v))
						else
							table.insert(ps, tostring(k) .. [[:(]] .. type(v) .. [[)]])
						end
					end
				end
				table.sort(ps)
				return table.concat(ps, [[ | ]])
			end
			local function logRet(tag, rs)
				local lfp = io.open(sLog, [[a]])
				if lfp then
					lfp:write(tag .. [[ nret=]] .. tostring(#rs))
					for ri = 1, #rs do
						local rv = rs[ri]
						if type(rv) == [[table]] then
							lfp:write([[ ret]] .. ri .. [[#=]] .. tostring(#rv))
							if #rv ~= 0 then
								for ei = 1, math.min(#rv, 4) do
									lfp:write([[ e]] .. ei .. [[:]] .. dumpRow(rv[ei]))
								end
							else
								local ci = 0
								for k, v in pairs(rv) do
									ci = ci - -1
									if ci == 1 or ci == 2 or ci == 3 or ci == 4 then
										lfp:write([[ k]] .. tostring(k) .. [[:]] .. dumpRow(v))
									end
								end
							end
						else
							lfp:write([[ ret]] .. ri .. [[=]] .. type(rv))
						end
					end
					lfp:write(string.char(10))
					lfp:close()
				end
			end
			if type(BR.GetAllTeamBuff) == [[function]] and BR.bMikuTbLog ~= true then
				BR.bMikuTbLog = true
				local oldTb = BR.GetAllTeamBuff
				BR.GetAllTeamBuff = function(...)
					local rs = { oldTb(...) }
					pcall(logRet, [[teambuff]], rs)
					return table.unpack(rs)
				end
			end
			if type(BR.GetRelicItemAll) == [[function]] and BR.bMikuRaLog ~= true then
				BR.bMikuRaLog = true
				local oldRa = BR.GetRelicItemAll
				BR.GetRelicItemAll = function(...)
					local rs = { oldRa(...) }
					pcall(logRet, [[relicall]], rs)
					return table.unpack(rs)
				end
			end
		end
	end
end
if type(UI) == [[table]] and type(UI.Open) == [[function]] and UI.bMikuShopInst ~= true then
	UI.bMikuShopInst = true
	local fnOpen = UI.Open
	UI.Open = function(...)
		local r = table.pack(fnOpen(...))
		pcall(tryPatchAfterOpen)
		return table.unpack(r, 1, r.n)
	end
end
