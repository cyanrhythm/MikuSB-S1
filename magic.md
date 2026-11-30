# 后勤词条修改记录

数据表：`Game/Content/Settings/item/support/affix.txt`（mod：`Patch_Miku_SupportAffix_100_P.pak`）

每个词条有 3 个多档变体（对应不同 piece）；下表「最高档」= 第 5 档，按这 3 行列出。

| 词条 | 属性列 | 原始最高档 | 现在最高档 | 状态 |
|---|---|---|---|---|
| 爆发能量获取率 | CharacterEnergyEfficiency | 9.2 / 11.3 / 14.1 | 9.2 / 11.3 / 14.1 | 未修改 |
| 暴击伤害增幅 | CriticalDamageAddtion | 6.9 / 8.5 / 10.6 | 106 / 106 / 106 | 已修改 |
| 同调指数 | SkillMastery | 68.9 / 84.8 / 106 | 1060 / 1060 / 1060 | 已修改 |
| 最大生命 | HealthPer | 6.5 / 8 / 10 | 100 / 100 / 100 | 已修改 |
| 攻击力 | AttackPer | 6.5 / 8 / 10 | 20 / 20 / 20 | 已修改 |
| 防御力 | DefencePer | 6.5 / 8 / 10 | 6.5 / 8 / 10 | 未修改 |
| 射击暴击率 | CriticalValue | 3.4 / 4.2 / 5.3 | 99 / 99 / 99 | 已修改 |
| 技能急速 | SkillCDQuick | 12.5 / 15.4 / 19.3 | 19100 / 19100 / 19100 | 已修改 |
| 常规能量回复速度 | NormalEnergySpeedPer | 9.2 / 11.3 / 14.1 | 14100 / 14100 / 14100 | 已修改 |
| 治疗加成 | HealBonus | 6.9 / 8.5 / 10.6 | 106 / 106 / 106 | 已修改 |
| 高热类型伤害 | FireDamageBonus | 5.5 / 6.8 / 8.5 | 100 / 100 / 100 | 已修改 |
| 电击类型伤害 | ThunderDamageBonus | 5.5 / 6.8 / 8.5 | 100 / 100 / 100 | 已修改 |
| 低温类型伤害 | IceDamageBonus | 5.5 / 6.8 / 8.5 | 100 / 100 / 100 | 已修改 |
| 特异类型伤害 | SuperpowersDamageBonus | 5.5 / 6.8 / 8.5 | 100 / 100 / 100 | 已修改 |
| 动能类型伤害 | EntityBulletDamageBonus | 5.5 / 6.8 / 8.5 | 100 / 100 / 100 | 已修改 |

## 单值变体（未修改）

这些行是单值（权重 10000），当前未改动：

| ID | 词条 | 属性列 | 值 |
|---|---|---|---|
| 55 | 攻击力 | AttackPer | {{10,10000}} |
| 56 | 同调指数 | SkillMastery | {{106,10000}} |
| 57 | 攻击力 | AttackPer | {{10,10000}} |
| 58 | 同调指数 | SkillMastery | {{106,10000}} |
| 59 | 攻击力 | AttackPer | {{7,10000}} |
| 60 | 同调指数 | SkillMastery | {{74.2,10000}} |
| 61 | 防御力 | DefencePer | {{7,10000}} |
| 62 | 最大生命 | HealthPer | {{7,10000}} |

---

## 伤害计算公式

> 以下为通用伤害模型结构；「加算 / 乘算」的精确归类由客户端 C++ 结算决定，不同技能 / 武器可能有差异。暴击部分以游戏属性说明为准。

### 1. 攻击力（`AttackPer` / 攻击力提升）

$$
\text{最终攻击力} = \text{基础攻击力} \times \left(1 + \sum \text{攻击力提升\%}\right) + \text{固定攻击力}
$$

- 同类「攻击力提升 %」来源**加算**到同一百分比。

### 2. 基础伤害

$$
\text{基础伤害} = \text{最终攻击力} \times \text{技能倍率\%} + \text{固定值}
$$

例：`攻击力 33% + 48` 即倍率 $0.33$、固定值 $48$。

### 3. 属性伤害（类型伤害提升：高热 / 低温 / 电击 / 特异 / 动能）

只对对应类型生效，同一增伤乘区内**加算**：

$$
\text{增伤乘区} = 1 + \sum \left( \text{该类型伤害提升\%} + \text{相关通用 / 射击 / 技能增伤\%} \right)
$$

不同类型增伤、易伤等通常属于不同乘区，**乘算**。

### 4. 暴击 / 暴击伤害 / 暴击伤害增幅

- 暴击率 $P_{\text{crit}}$（`CriticalValue`）：按概率判定暴击，一般封顶 $100\%$。
- 暴击伤害 $D_{\text{crit}}$（`CriticalDamage`）：暴击时**额外**造成的伤害。
- 暴击伤害增幅 $A_{\text{crit}}$（`CriticalDamageAddtion`）：按比例提升暴击伤害。

$$
D_{\text{crit}}^{\text{eff}} = D_{\text{crit}} \times \left(1 + A_{\text{crit}}\right)
$$

$$
\text{暴击乘区} =
\begin{cases}
1 + D_{\text{crit}}^{\text{eff}}, & \text{暴击} \\[4pt]
1, & \text{未暴击}
\end{cases}
$$

### 5. 最终伤害

$$
\text{最终伤害} = \text{基础伤害} \times \text{增伤乘区} \times \text{暴击乘区} \times \text{防御 / 抗性 / 弱点 / 易伤等其它乘区}
$$

### 6. 词条生效对照

| 词条 | 属性列 | 进入的乘区 | 作用 |
|---|---|---|---|
| 攻击力% | `AttackPer` | 攻击乘区 | $1 \to 1 + \sum \text{攻击力提升\%}$ |
| 暴击率 | `CriticalValue` | 判定 | 按 $P_{\text{crit}}$ 概率暴击 |
| 暴击伤害增幅 | `CriticalDamageAddtion` | 暴击乘区 | $D_{\text{crit}}^{\text{eff}} = D_{\text{crit}}(1 + A_{\text{crit}})$ |
| 属性伤害（类型伤害提升） | `Fire/Thunder/Ice/Superpowers/EntityBulletDamageBonus` | 增伤乘区 | 对应类型 $+$% |

---

## 常规能量回复计算

> 常规能量（NormalEnergy）是常规技 / 支援技使用的资源，随时间自动回复；具体回复 tick 由客户端 C++（`UNormalEnergyRecoverBuffer`）驱动。

### 1. 回复速度

$$
\text{常规能量回复速率} = \text{基础回复速率} \times \left(1 + \sum \text{常规能量回复速度\%}\right)
$$

- 「常规能量回复速度加成 %」（`NormalEnergySpeedPer`）各来源之间**加算**。

### 2. 每秒实际回复量

$$
\text{每秒回复量} = \text{基础每秒回复} \times \left(1 + \frac{\sum \text{NormalEnergySpeedPer}}{100}\right)
$$

- 例：`NormalEnergySpeedPer` 合计 $14100$ 时，速率为基础值的 $1 + 14100/100 = 142$ 倍。

### 3. 相关但不同的属性

- 爆发能量获取率 `CharacterEnergyEfficiency`：影响**爆发能量**的获取，不是常规能量回复。
- `PauseAutoRecoverNormalEnergy`：某些状态下会暂停常规能量的自动回复。
- 常规能量消耗类（如 `NormalEnergyCostAddtion`）影响的是**技能消耗**，不是回复。

