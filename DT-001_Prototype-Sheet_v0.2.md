# DT-001 Prototype Sheet v0.2

> **文档角色：** 当前有效 · 原型契约（Prototype Contract）  
> **当前版本：** v0.2（2026-11-03）  
> **上游：** `GES-Current-Canon.md`；`docs/archive/DT-001_Prototype-Sheet_v0.1.md`（已被本版取代）  
> **下游：** `DT-001-Implementation-Notes.md`；`DT-001-Playtest-Log.md`；`dt001/README.md`  
> **状态：** Current / Implementation Baseline

**项目：**《血色觉醒》  
**实验任务：** Boss Phase 2：通过非数值手段提高 Pressure，同时保持 Player Agency  
**实验核心：** Combat Stability（战斗稳定性）  
**状态：** Implementation Baseline / 实现基准  
**版本变更：** v0.1 → v0.2；已完成多轮参数一致性 / 反向压力测试  
**对应 GES：** GES-Master-Context-v1.17  

---

## 0. 实验目的

本原型不是《血色觉醒》正式战斗系统 v1，而是一个最小可运行实验，用于验证：

> Pressure → Stability → Instability → Break → Opportunity → Decision → Recovery → Re-entry

以及：

> Commitment → Exposure → Pressure

是否能够在实际操作中形成可理解、可决策、可恢复的战斗循环。

### 本轮明确不验证

- 完整 Energy Economy（能量经济）
- Future Pressure（未来压力债务）
- 独立 Stability Volatility（稳定性波动）变量
- 多层 Boss 特殊 AI
- 复杂 Weak Point（弱点）系统
- 大量 UI
- 最终数值平衡

---

# 1. 最小实体

原型只需要：

```text
Player
Boss
Basic Combo A1-A4
Stability
Exposure
Heavy Pressure
Break
Opportunity
Recovery / Re-entry
Debug UI
```

建议场景：

```text
PrototypeArena
├── Player
├── Boss
├── CombatSystem
│   ├── StabilityController
│   ├── ExposureController
│   ├── PressureResolver
│   ├── BreakController
│   └── RecoveryController
└── DebugHUD
```

以上节点名称只是实现建议，不是 GES Core 架构强制命名。

---

# 2. Combat Stability（战斗稳定性）

## 2.1 核心定义

**Pressure（压力）：** 促使战斗实体失去当前稳定状态的作用力。

**Combat Stability（战斗稳定性）：** 一个战斗实体继续维持当前行动计划与战斗主动权的能力。

**Break（失稳）：** 当前战斗计划无法继续维持。

**Opportunity（机会）：** 失稳或主动权转移后形成的可利用窗口。

**Recovery / Re-stabilization（恢复 / 重新稳定）：** 恢复继续战斗与竞争主动权的能力，而不是自动恢复此前全部优势。

---

## 2.2 Stability 参数

| 参数 | Player | Boss | 说明 |
|---|---:|---:|---|
| Stability Max | 100 | 100 | 原型统一上限 |
| Stable | 36–100 | 36–100 | 稳定 |
| Unstable | 1–35 | 1–35 | 不稳定；仍然可行动 |
| Break | 0 | 0 | 当前计划中断 |

### 重要规则

- Unstable 不是硬控状态。
- Unstable 时仍可以继续、Shift、Resolve、Exit。
- Stability 改变的是**选择的相对成本与价值**，不是直接删除选择。
- Break 转移主动权，但不等于战斗失败。

---

# 3. Exposure（暴露）

Exposure 是 Commitment（承诺）在战斗中的风险表达，不直接扣 Stability。

| Exposure | Multiplier | 作用 |
|---|---:|---|
| Normal | ×1.00 | 普通暴露 |
| High | ×1.35 | 高暴露 |
| Deep | ×1.60 | 深度暴露 |

### 计算

```text
Effective Stability Pressure
= Base Pressure × Exposure Multiplier
```

### Exposure 生命周期

Exposure 只存在于当前 Commitment 的危险动作区间，且必须持续到 Commitment / Action 真正结束：

```text
Action Start
    ↓
Commitment Threshold
    ↓
Exposure becomes High / Deep
    ↓
Attack / Recovery / Exit
    ↓
Exposure returns to Normal
```

Exposure 不形成永久 Debuff（持续负面状态）。

### v0.2 生命周期规则

单纯松开输入不会立即把 Exposure 清为 Normal。Exposure 要在当前 Commitment / Action 完成、进入可重新稳定的 Recovery / Neutral 状态后才恢复为 Normal。

---

# 4. Basic Combo（普通连击）

## 4.1 A1

| 参数 | 数值 |
|---|---:|
| Duration | 0.45s |
| Free Exit Window | 0–0.25s |
| Commitment Threshold | 无 |
| Exposure | Normal |
| Energy Gain | +5 |
| Enemy Stability Pressure | 8 |

角色：**Opener（起手）**

---

## 4.2 A2

| 参数 | 数值 |
|---|---:|
| Duration | 0.50s |
| Free Exit Window | 0–0.24s |
| Commitment Threshold | 无 |
| Exposure | Normal |
| Energy Gain | +7 |
| Enemy Stability Pressure | 10 |

角色：**Extender（延展）**

---

## 4.3 A3

| 参数 | 数值 |
|---|---:|
| Duration | 0.65s |
| Free Exit Window | 0–0.30s |
| Commitment Threshold | 0.36s |
| Threshold 后 Exposure | High ×1.35 |
| Late Exit | 0.52s |
| Energy Gain | +12 |
| Enemy Stability Pressure | 16 |

角色：**Extender + Setup（延展 + 峰值准备）**

### 规则

- 0–0.36s：普通 Commitment。
- 跨过 0.36s 后：进入 High Exposure。
- 0.52s 后的退出不等于“不可取消”；只是退出成本更高/回到中性状态更慢。

---

## 4.4 A4

| 参数 | 数值 |
|---|---:|
| Duration | 0.80s |
| Free Exit Window | 0–0.28s |
| Commitment Threshold | 0.34s |
| Threshold 后 Exposure | Deep ×1.60 |
| Late Exit | 0.66s |
| Energy Gain | +18 |
| Enemy Stability Pressure | 26 |

角色：**Finisher（收尾）**

### 规则

- A4 不直接减少 Player Stability。
- A4 通过提高 Exposure 增加后续 Pressure 的有效强度。
- A4 不是“必错答案”，也不是“必优答案”。

---

# 5. Basic Combo 完整压力关系

完整 A1 → A4：

```text
Boss Stability
100
 ↓ A1 -8
92
 ↓ A2 -10
82
 ↓ A3 -16
66
 ↓ A4 -26
40
```

因此完整 Basic Combo：

```text
Boss Stability Pressure = 60
```

不会自动造成 Break。

这保证玩家需要继续判断是否：

- 继续施压
- Shift
- Resolve
- Reposition

而不是单纯背完整连招。

---

# 6. Heavy Boss（第一种 Boss 压力原型）

Heavy Boss 用于第一轮正式实验。

| 参数 | 数值 |
|---|---:|
| Base Stability Pressure | 25 |
| Frequency | Low / 低频 |
| Follow-up | Low / 低追击 |
| Boss Stability Recovery | 12/s |
| Boss Break Recovery | 删除（v0.2 不单独建模） |
| Break Opportunity | 1.20s |

### 压力例子

Player Exposure = Deep：

```text
25 × 1.60 = 40
```

因此：

```text
Player Stability 60
↓ Heavy Pressure at Deep Exposure
20
↓
Unstable
```

---

# 7. Boss Stability

Boss 初始：

```text
Stability = 100
```

受到 Basic Combo：

```text
A1 = -8
A2 = -10
A3 = -16
A4 = -26
```

恢复：

```text
Boss Stability Recovery = 12/s
```

### Recovery Lock Rule（回复锁定规则）

Boss 在玩家主动 Pressure Sequence（压力序列）期间不恢复 Stability。

```text
Player actively applying pressure
→ Boss Stability Recovery = 0

Player exits / pauses / changes flow
→ Boss Stability Recovery resumes at 12/s
```

这样完整 A1 → A4 的 Stability 递减不会被 Boss 自身回复抵消。

Break 后：

```text
Boss Stability Recovery locked during Opportunity
→ Opportunity Ends
→ Recovery resumes
```

---

# 8. Break（失稳）规则

## 8.1 Boss Break

触发条件：

```text
Boss Stability = 0
```

结果：

```text
Boss enters Break
↓
Normal attack disabled
↓
Boss Stability locked
↓
Opportunity Window = 1.20s

Opportunity 期间不进行 Boss Stability Recovery。
Opportunity 结束后，Boss 重新进入正常战斗；若玩家不再持续施压，则恢复以 12/s 开始。
```

### Opportunity 内玩家可做

- Basic
- Burst
- Reposition / Shift

### 禁止自动发生

- 自动造成额外伤害
- 自动恢复玩家 Stability
- 自动恢复 Energy
- 自动给予额外 Buff
- 自动判定“正确答案”

原则：

> **Break grants opportunity, not victory.**

---

# 9. Player Break（玩家失稳）

触发：

```text
Player Stability = 0
```

时序：

```text
0.00s
Player Break
↓
0.00–0.45s
Control Loss
↓
0.45–0.90s
Recovery / Re-entry phase
↓
0.90s
Control Restored
↓
Player Stability = 45
```

### 重要规则

恢复后：

- 不自动恢复 HP
- 不自动恢复 Energy
- 不自动获得 Opportunity
- 不自动回到原先的有利位置

只优先恢复：

> **Agency（能动性）**

---

# 10. Commitment（承诺）实现规则

Commitment Threshold 不是“硬锁定开关”。

### Threshold 前

```text
Free Exit
→ 低成本退出
```

### Threshold 后

```text
Still Exit-able
→ 仍可退出
→ 但不能立即无成本回到 Neutral
```

这样表达的是：

> **承诺越深，退出代价越高；但玩家始终保留一定程度的主动选择。**

---

# 11. Spell（远程法术）占位实现

本轮只作为 Shift（节奏/空间转换）工具，不验证 Energy Economy。

| 参数 | 数值 |
|---|---:|
| Energy Cost | 20 |
| Enemy Stability Pressure | 8 |
| Exposure Reset | Normal |
| Combo Interaction | Ends current combo |
| Core Role | Shift |

实验时 Energy 可直接使用 Debug 无限能量，因此不让经济系统干扰 Stability 结论。

---

# 12. Burst（爆发技能）占位实现

| 参数 | 数值 |
|---|---:|
| Energy Cost | 40 |
| Enemy Stability Pressure | 35 |
| Combo Interaction | Ends current combo |
| Core Role | Resolve |
| Unstable Bonus | None |

本轮不因为 Boss Unstable 自动给 Burst 额外倍率。

真正要验证的是：

> 玩家是否会把 Burst 视为一次高价值的 Opportunity Conversion（机会转化）。

---

# 13. Decision Context（决策上下文）

原型中不需要单独建立复杂 Decision System。

测试者只需要能观察以下两项：

```text
Player Stability
Boss Stability
```

形成基本关系：

| Player | Boss | 主要观察 |
|---|---|---|
| Stable | Stable | Setup / 建立 |
| Stable | Pressured | Pressure Advantage / 压力优势 |
| Stable | Unstable | Aggression Window / 进攻窗口 |
| Pressured | Stable | Recovery Bias / 恢复倾向 |
| Pressured | Pressured | Contested / 对抗 |
| Pressured | Unstable | Conditional Commit / 条件性承诺 |
| Unstable | Stable | Recovery Pressure / 恢复压力 |
| Unstable | Pressured | Defensive / Gamble |
| Unstable | Unstable | Break Race / 失稳竞赛 |

这个表只作为测试分析语言，不要直接做成 AI 或行为树规则。

---

# 14. Causal Signal（因果信号）

需要让玩家能感受到 Stability 的因果关系，但不依赖数字 UI。

## Signal 1：Commitment Signal

触发：A3 / A4 跨过 Commitment Threshold

表现：

- 轻微动作强调
- 特征声音
- 轻微反馈变化

目的：让玩家理解“我现在真的承诺进去了”。

## Signal 2：Instability Signal

触发：Player 或 Boss 进入 Unstable

表现：

- 姿态变化
- 音效变化
- 动作节奏或反馈变化

目的：让玩家知道“当前状态已经危险”。

## Signal 3：Break Signal

触发：Stability = 0

表现：

- 强视觉反馈
- 独特音效
- 明确状态变化

目的：让玩家理解主动权已转移。

### Debug HUD

开发测试期间可以显示：

```text
Player Stability
Player Exposure
Boss Stability
Boss State
Current Action
Current Commitment
Current Pressure
```

正式游戏不以这些数字作为玩家主要认知入口。

---

# 15. 核心事件流

```text
Player starts Action
        ↓
Commitment Threshold?
   ┌────┴────┐
  No        Yes
   │          │
Normal     Exposure ↑
   │          │
   └────┬─────┘
        ↓
Boss applies Pressure
        ↓
Effective Pressure calculated
        ↓
Player Stability changes
        ↓
Stable / Unstable / Break
        ↓
if Break
        ↓
Opportunity / Recovery
        ↓
Decision
        ↓
Conversion / Re-entry
        ↓
New Stability Relation
```

---

# 16. First Prototype Test Scenarios

## Test A — Safe Commitment

初始：

```text
Player Stability = 100
Boss Stability = 100
```

行为：

```text
A1 → A2 → A3 → A4
```

观察：

- 玩家是否自然理解 A3/A4 的风险递增
- A4 是否具有足够价值
- 玩家是否愿意继续推进
- 完整 Basic 是否不会变成固定答案

---

## Test B — Risk Commitment

初始制造：

```text
Player Stability ≈ 40–55
Boss Stability > 60
```

行为：

```text
尝试 A3 / A4
```

观察：

- Player 是否仍有继续 Commit 的选择
- 是否明显感受到风险提升
- 是否会根据上下文改变选择
- 是否会出现“只要 Unstable 就必须逃跑”的现象

---

## Test C — Desperate Commitment

初始：

```text
Player = Unstable
Boss = Unstable
```

行为：

```text
尝试 A4 / Burst
```

观察：

- 玩家是否把这理解为 Gamble（赌博式承诺）
- 是否存在 Break Race
- 成功高 Commitment 后是否真正改变 Stability Relation
- 是否出现“无论什么情况下都 A4”的最优解

---

## Test D — Player Break

故意让 Player：

```text
Stability → 0
```

观察：

- Break 是否明确
- 0.90s 是否让玩家重新获得足够 Agency
- 恢复后是否仍有压力
- 是否感觉像真正的“重新进入战斗”，而不是简单清 Debuff

---

## Test E — Boss Break

故意让 Boss：

```text
Stability → 0
```

观察：

- 1.20s 是否足够形成 Opportunity
- 玩家是否需要做转换选择
- Basic / Burst / Reposition 是否呈现不同价值
- Break 是否成为“决策窗口”而不是“自动奖励动画”

---

# 17. Acceptance Criteria（通过条件）

## A. 因果可理解

玩家经过数次交互后能够理解：

```text
Commitment
→ Exposure
→ Pressure
→ Stability
→ Break
```

不需要读数字才能理解基本因果。

## B. A4 不成为永久错误答案

A4：

- 不能在所有情境中都明显错误
- 不能在所有情境中都明显最优

## C. Stability 改变经济学，而不是删除选择

```text
Stable
→ Broad Choice

Unstable
→ Narrower / Riskier Choice

Break
→ Current Plan Ends
```

而不是：

```text
Unstable → forced retreat
```

## D. Break = 主动权转移

Break 必须感觉像：

> “现在轮到对方了。”

而不是：

> “系统自动奖励对方一次。”

## E. Recovery 优先恢复 Agency

玩家恢复后应该仍然可能处于不利状态，但能够重新做有意义的选择。

## F. Generic State Response

Boss 不需要读取：

```text
玩家现在是不是 A4
```

而只需要读取：

```text
Player Stability
Player Exposure
Player State
```

这是验证 Shared Combat Language（共享战斗语言）的关键标准。

---

# 18. Debug Logging

建议每次 Pressure Resolution（压力结算）记录：

```text
Timestamp
Actor
Action
Commitment State
Exposure
Base Pressure
Effective Pressure
Stability Before
Stability After
Result State
Break Triggered?
Opportunity Created?
```

示例：

```text
12.42
Player
A4
Committed
Deep
25
40
60
20
Unstable
No
No
```

另一个：

```text
13.10
Player
A4
Committed
Deep
25
40
20
0
Break
Yes
No
```

这样原型不仅能“玩”，还能为 GES 回收 Evidence（证据）。

---

# 19. 本轮禁止的扩展

在没有实际 Prototype Evidence 前，不新增：

- CS-09 之后的 Stability 子理论
- 更多 Stability 状态
- Stability Volatility 独立参数
- Stability Score 总分
- Boss 专用稳定性条
- Future Pressure Debt
- 多层 Opportunity 类型
- 多层 Commitment 类型
- AI 自动平衡
- 自动 Solver 调参

发现问题时，优先问：

> “这个问题是真的来自游戏体验，还是来自模型想象？”

---

# 20. 实现优先级

### P0 — 必须可运行

```text
Player
Boss
A1-A4
Stability
Exposure
Heavy Pressure
Break
Recovery
Opportunity
```

### P1 — 必须可观察

```text
Debug HUD
Event Log
Commitment Signal
Instability Signal
Break Signal
```

### P2 — 占位即可

```text
Spell
Burst
Energy
```

### P3 — 本轮不做

```text
复杂 AI
复杂 Weak Point
完整 UI
最终 VFX
完整数值经济
```

---

# 21. 原型完成后的 GES 回收格式

Prototype 完成后，不直接把结果写成“理论正确 / 理论错误”。

使用：

```text
Observed Experience
↓
Observed Failure / Success
↓
Likely Cause
↓
Parameter or Structural Change
↓
Retest
↓
Evidence
↓
GES Update
```

重点记录：

1. 玩家是否真正理解 Commitment → Exposure → Pressure。
2. Unstable 是否仍然保留决策感。
3. Break 是否形成主动权转移感。
4. Opportunity 是否真的要求玩家做选择。
5. Recovery 是否真的恢复 Agency。
6. 不同 Boss 压力是否能够复用同一 Stability 语言。

---

# 22. 当前锁定结论

> **Combat Stability 是状态，不是第二条 HP。**

> **Pressure 是作用力，Stability 是状态。**

> **Exposure 不直接扣 Stability，而是改变 Pressure 的有效强度。**

> **Commitment 不取消 Agency，而是提高退出与承压成本。**

> **Unstable 是 Decision State，不是纯粹的 Control Loss。**

> **Break 转移主动权，不等于自动胜负。**

> **Opportunity 是选择窗口，不是自动奖励。**

> **Recovery 首先恢复 Agency，而非 Advantage。**

> **Boss 个性通过 Pressure Source、Break Expression、Opportunity Expression、Recovery Expression 表达，而共享 Stability 语义。**

> **本轮停止理论扩张，以真实 Prototype Evidence 作为下一阶段 GES 更新入口。**

---

## 当前版本状态

**DT-001 Prototype Sheet v0.2 = Ready for Implementation**

v0.2 已完成多轮参数一致性与反向压力测试。

### 本轮确认

- Player Stability 曲线：PASS
- Player Recovery：PASS
- Commitment → Exposure → Pressure：PASS
- A4 情境差异：PASS
- Boss Stability 递减逻辑：补充 Recovery Lock Rule 后通过
- Boss Break Recovery：删除独立变量，避免与 Opportunity 重叠
- Exposure 生命周期：正式锁定为“持续至 Commitment / Action 真正结束”
- Stability 边界体验：留待 Godot 实机验证

### v0.1 → v0.2 变更摘要

1. **Boss Recovery Lock**：玩家主动施压期间，Boss Stability 不恢复；退出压力序列后恢复 12/s。
2. **移除 Boss Break Recovery = 0.70s**：Boss Break 只使用 1.20s Opportunity 作为核心窗口。
3. **Clarify Exposure Lifetime**：Exposure 不因松开输入立即清除，而是在当前 Commitment / Action 真正结束后恢复 Normal。

> 本次修改属于 Prototype Contract（原型契约）修正，不改变 Combat Stability（战斗稳定性）的核心模型。

下一阶段：**Godot Prototype → Playtest → Evidence → GES**
