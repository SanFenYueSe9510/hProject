# GES-Master-Context
## v1.17 — 《血色觉醒》GES 能力地图、Combat Stability 阶段收敛与 DT-001 原型基线

> 文档性质：GES 理论研究上下文，不是软件版本。
> 当前阶段：Theory / Architecture / Research（理论研究 / 架构探索阶段）
> 当前游戏案例：《血色觉醒》
> 开发引擎：Godot
> 计划开发语言：Node.js
> 持久化数据库：PostgreSQL（当前方向）

---

# 0.1 Current Canon Override / 当前共识覆盖说明

由于本文件保留了 v1.3～v1.11 的完整研究轨迹，部分旧章节仍会出现历史术语或历史结构。为避免歧义：

- **Human Decision Gate / 人工决策闸门**：保留为历史阶段术语；当前正式表述升级为 **Human Direction Loop / 人类方向循环**。
- 当前 GES 不是“AI 推荐 → 人审批”的单向流程，而是“AI 探索 ↔ 人类方向控制”的循环。
- 旧章节中的“Current / 当前”描述若与 v1.12 Capability Map 冲突，以本版本的 **Capability Map、Core Boundary 与 Strategic Definition** 为准。
- Research Model / 研究模型不自动等于 Core Capability / 核心能力，更不自动等于软件模块。

---

# 0. 当前阶段

GES 目前仍处于：

- 理论研究
- 架构设计
- 游戏/战斗考古
- 压力测试
- 设计实验模型

尚未进入正式软件开发阶段。

当前正在逐步把 GES 理论用于《血色觉醒》的真实战斗设计问题，以验证理论是否能够指导实际设计。

---

# 1. GES 核心目标

GES（Game Experience System，游戏体验系统）的目标不是自动替设计师制作游戏，也不是复制某一个游戏。

核心目标：

> 帮助设计师探索“游戏体验的答案空间”。

核心原则：

> AI 负责理解、分析、翻译、生成候选、评价和帮助探索；人负责定义方向、判断实际体验、做结构性决策和最终确认。

核心人机关系：

```text
Analysis / 分析
    ↓
Recommendation / 系统推荐
    ↓
Human Decision Gate / 人工决策闸门
    ↓
Designer Direction / 设计师方向
    ↓
Optimization / 围绕方向继续优化
```

重要原则：

> AI 可以推荐，但结构性游戏设计必须由人决定。

> System Optimal（系统最优）不等于 Desired（设计师期望）。

---

# 2. 当前战斗系统总结构

```text
Combat Experience / 战斗体验
│
├── Attack / 单次攻击
│
├── Combat Flow / 战斗流
│
└── Combat Rhythm / 战斗节奏
```

三者相互约束，而非严格上下级。

---

# 3. Attack / 单次攻击

单次攻击主要描述：

- Input / 输入
- Timing / 时间
- Body / 身体动作
- Movement / 位移
- Weapon / 武器
- Hit / 命中
- Enemy Reaction / 敌人反应
- VFX / 特效
- Camera / 镜头
- Audio / 音频
- Environment / 环境

---

# 4. Combat Flow / 战斗流

重点解决：

> 一个动作如何进入、离开、取消、连接、分支到另一个动作。

主要概念：

- Input Buffer / 输入缓冲
- Cancel / 取消
- Transition / 衔接
- Chain / 连锁
- Branch / 分支
- Recovery / 恢复
- Control / 控制权
- Action Graph / 动作关系图
- Transition Contract / 衔接契约
- Action Neighborhood / 动作邻域

---

# 5. Combat Rhythm / 战斗节奏

当前定义：

> Combat Rhythm 描述玩家对一组具有心理关联的游戏事件，在时间、状态变化、预期和兑现上的感知组织。

它不是简单的：

> 动作序列。

也不是：

> 帧数/速度曲线。

而是：

> 玩家如何感受到一个节奏单元正在建立、发展、变化、兑现和结束。

---

# 6. Combat Rhythm Grammar / 战斗节奏语法

当前候选基础 Grammar States / 节奏状态：

- Build / 建立
- Pulse / 脉冲
- Escalate / 递进
- Contrast / 对比
- Sustain / 持续
- Delay / 延迟
- Peak / 峰值
- Release / 释放
- Reset / 重置

当前 Rhythm Operator / 节奏操作符：

- Branch / 分支

原则：

> Grammar 是结构语言，不是最终体验。

> Grammar 不规定具体使用剑、拳、枪、法术或其他机制。

> Grammar 可潜在跨游戏、跨武器、跨技能类型成立，但必须通过逐级证据验证，不能预设为行业标准。

---

# 7. Rhythm Pattern / 战斗节奏模式

Grammar 是基础语法元素的集合；Pattern 是具体组合。

当前候选 Pattern：

### P01 — Escalation / 递进

```text
Build → Escalate → Peak
```

典型近战形式：

```text
Fast → Fast → Heavy
```

### P02 — Burst / 爆发

```text
Build → Peak → Release
```

### P03 — Contrast / 对比

```text
Build → Contrast → Release
```

### P04 — Punctuated / 节奏锚点

```text
Pulse → Pulse → Peak → Reset
```

### P05 — Sustain / 持续

```text
Pulse → Sustain → Release
```

### P06 — Reset Loop / 重置循环

```text
Build → Peak → Release → Reset → Build
```

### P07 — Branch / 分支

```text
Build → {Peak / Sustain / Reset}
```

### P08 — Delayed Payoff / 延迟兑现

```text
Build → Delay → Peak → Release
```

### P09 — Deferred Trigger / 延后触发

```text
Setup → Delay → Trigger → Payoff
```

以上为 GES 内部研究模型，不代表行业标准分类。

---

# 8. Rhythm Event / 节奏事件

在延迟世界事件压力测试后，确认：

> Rhythm 的基本分析单位不应限制为 Attack。

Rhythm Event 可以来自：

- Player / 玩家
- Enemy / 敌人
- World / 世界
- VFX / 视觉特效
- Audio / 音频
- Camera / 镜头

例如：

```text
Cast
→ Telegraph
→ Zone Formation
→ Trigger
→ Explosion
→ Reaction
```

这些都可以被分析为 Rhythm Events。

---

# 9. Rhythm Segment / 节奏段

Rhythm Segment 是一组被玩家心理上理解为同一个节奏单元的 Rhythm Events 容器。

重要原则：

> Rhythm Segment 不应该单纯依据固定时间阈值切割。

需要考虑：

- Perceptual Continuity / 感知连续性
- Expectation State / 预期状态
- Active Relation / 事件关系是否仍在
- Major Interruption / 是否出现重大打断
- Attention Shift / 玩家注意力是否完全转移
- Payoff Completion / 是否完成兑现

重要结论：

> 时间很长不等于节奏断裂；真正重要的是玩家心理模型是否仍然连续。

---

# 10. Perception Layer / 节奏感知层

当前不把以下概念放入 Grammar：

- Expectation / 预期
- Anticipation / 期待
- Tension / 紧张
- Payoff / 兑现

这些属于 Perception Layer / 感知层。

原因：

> Grammar 描述结构；Perception 描述玩家对结构的心理响应。

---

# 11. Grammar 与 Experience 的严格区分

重要原则：

> Same Grammar ≠ Same Experience

同一个 Grammar 可以产生不同：

- Mechanic / 机制
- Flow / 战斗流
- Agency / 能动性
- Presentation / 表现
- Experience / 最终体验

因此当前模型区分：

### Structural Similarity / 结构相似度

Grammar / Pattern 是否相似。

### Behavioral Similarity / 行为相似度

Mechanic / Flow / Agency 是否相似。

### Presentation Similarity / 表现相似度

Animation / VFX / Audio / Camera 是否相似。

### Experiential Similarity / 体验相似度

玩家最终体验是否相似。

---

# 12. Cross-Instantiation / 跨实例化

定义：

> 将抽象 Rhythm Grammar 在目标游戏的 Mechanic / Flow / Agency / Presentation / Context 下重新实例化，而不是复制原游戏参数。

基本链条：

```text
Grammar
↓
Pattern
↓
Context
↓
Instantiation
↓
Mechanic + Flow + Agency + Presentation
↓
Perception
↓
Experience
```

原则：

> Structure is transferable; Implementation is replaceable; Experience is emergent.

中文：

> 结构可以迁移；实现可以替换；体验是最终涌现出来的结果。

---

# 13. Candidate / 候选方案

Candidate 不只是参数集合。

完整结构：

```text
Candidate
│
├── Hypothesis / 设计假设
├── Objective / 目标
├── Context / 上下文
├── Strategy / 策略
├── Flow Role / 战斗流角色
├── Parameter Changes / 参数变化
├── Expected Effects / 预期效果
└── Risk / 风险
```

原则：

> Candidate 应尽可能能够回答“为什么值得测试”。

---

# 14. Experiment / 设计实验

Experiment 是一次完整的知识生产过程。

```text
Question
↓
Hypothesis
↓
Candidate
↓
Execution
↓
Observation
↓
AI Evaluation
+
Human Evaluation
↓
Decision
```

Candidate 是一个可能答案；Experiment 是一次完整实验。

---

# 15. Evaluation / 评价

AI Evaluation 与 Human Evaluation 保持独立。

### AI Evaluation

负责：

- 分析候选
- 输出维度评价
- 指出偏差
- 给出原因
- 给出置信度

### Human Evaluation

负责：

- 实际体验
- 打分/排序/标签
- 选择
- 否决
- 提供“不满意描述”

### Human Decision Gate / 人工决策闸门

适用于：

- Combo Length / 连击段数
- Rhythm Philosophy / 战斗节奏哲学
- Flow Structure / 战斗流结构
- Resource Philosophy / 资源哲学
- Skill Ecosystem / 技能生态
- 其他高层结构性设计

原则：

> AI 可以把利弊和后果讲清楚，但最终决定权属于设计师。

---

# 16. 《血色觉醒》当前实际战斗设计方向

当前三个核心战斗能力：

```text
Basic Combo / 普通连击
Ranged Spell / 远程法术
Burst Skill / 爆发技能
```

---

# 17. Basic Combo / 普通连击

已经经过 3 / 4 / 5 段对比与完整战斗场景推演。

设计师已经作出正式当前决策：

> **采用 4 段普通连击。**

这不是 AI 单方面决定，而是：

```text
3 / 4 / 5 候选
↓
Attack + Flow + Rhythm 分析
↓
技能生态分析
↓
完整战斗场景比较
↓
GES Recommendation：4段
↓
Human Decision：接受4段
↓
Structural Decision Locked
```

---

# 18. 四段普通连击的当前角色

```text
A1 = Opener / 起手
A2 = Extender / 延展
A3 = Extender + Setup / 延展 + 峰值准备
A4 = Finisher / 收尾
```

目标节奏：

```text
Fast
↓
Fast
↓
Prepare
↓
Heavy Peak
```

注意：

> Prepare / 峰值准备暂时不是新的 Grammar Element，而是 Pattern 中的具体表现阶段。

---

# 19. Basic Combo 的核心定位

> **Primary Combat Rhythm / 核心基础战斗节奏**

> **Rhythm Backbone / 节奏骨架**

普通攻击不是为了垄断玩家时间，而是提供一个稳定的基础节奏，让其他技能可以：

- Interrupt / 打断
- Shift / 转换
- Resolve / 结算
- Re-enter / 重新进入

---

# 20. Basic Attack Backbone Principle / 普攻节奏骨架原则

定义：

> 普通攻击不应被设计成孤立的固定连招，而应成为玩家可以随时进入、退出、打断、重新进入，并与其他技能交织的核心基础战斗节奏。

三种 Combo 长度代表三种可能设计哲学：

```text
3段 = Freedom-first / 自由优先
4段 = Balance-first / 平衡优先
5段 = Depth-first / 深度优先
```

当前设计师选择：

> 4段。

---

# 21. Ranged Spell / 远程法术

当前定位：

> **Rhythm Shift / 节奏转换**

主要职责：

- 改变距离
- 改变节奏
- 中断普通攻击
- 改变空间关系
- 消耗能量

当前资源设计假设：

> Ranged Spell 不作为主要能量来源。

---

# 22. Burst Skill / 爆发技能

当前定位：

> **Rhythm Resolution / 节奏结算**

> **Impact Peak / 冲击峰值**

> **Reset / 节奏重置工具**

主要作用：

- 提前结算当前节奏
- 普攻后完整结算
- 高能量高回报
- 重置并重新进入战斗节奏

当前资源设计假设：

> Burst Skill 消耗能量。

---

# 23. 当前《血色觉醒》的核心资源战斗假设

用户提出并认可的方向：

> **能量主要通过近战普通攻击获取，而不是由远程攻击稳定产生。**

核心逻辑：

```text
近战
↓
承担风险
↓
积累能量
↓
获得更高技能回报
```

简称：

> **Risk → Energy → Reward / 风险 → 能量 → 回报**

---

# 24. 高能量的核心设计假设

高能量不应只是“蓝条很满”。

它应该代表：

> 玩家已经深入战斗并承担了一定风险。

因此理想关系：

```text
Combo Depth ↑
↓
Commitment ↑
↓
Risk ↑
↓
Energy Reward ↑
```

但必须防止：

> Energy Farming / 能量刷取。

也必须防止：

> 玩家一次高风险获取资源后，可以安全囤积很长时间，从而让 Risk 与 Reward 脱钩。

---

# 25. Energy / 能量与四段普通连击

普通连击不只是攻击序列，同时可能成为资源生成曲线：

```text
A1
↓
少量 Energy

A2
↓
更多 Energy

A3
↓
更高 Energy
+ 更高 Risk

A4
↓
最大 Energy Reward
+ 最大 Commitment
+ Heavy Peak
```

暂不锁定具体数字。

---

# 26. Energy Gain / 能量获取方式候选

尚未决定：

### A — Hit-based / 命中型

只有攻击命中时获得能量。

优点：

- 清晰
- 防止空挥刷资源

缺点：

- 空挥完全没有资源意义

### B — Action-based / 动作型

完成攻击动作即可获得能量。

优点：

- 鼓励主动进攻

风险：

- 可能产生无脑刷能量

### C — Risk-weighted / 风险加权型

随着普通连击深入、动作承诺提高，能量收益提高。

当前倾向：

> **C — Risk-weighted / 风险加权型**

但尚未锁定。

---

# 27. Energy Expiration / 能量过期机制

尚未决定。

候选：

### Model A — Continuous Decay / 持续衰减

经过一定时间开始逐渐减少。

### Model B — Step Decay / 分段衰减

达到若干时间节点时逐步减少。

### Model C — Hard Expiration / 到期清空

达到时间阈值直接清零。

尚未决定：

> 是否通过“持续有效战斗行为”刷新资源稳定性。

当前更偏向：

> 能量生命周期应与持续参与战斗相关，而不只是单纯与绝对时间相关。

---

# 28. Energy Expiration 的设计目标

它不应只是 Punishment / 惩罚。

更希望形成：

> **Temporal Resource Pressure / 时间资源压力**

玩家需要在：

- 继续积累
- 使用能量
- 重新组织节奏
- 离开危险

之间做决策。

---

# 29. 当前三个 Energy Economy / 能量经济模型候选

### A — Strict Resource Model / 严格资源型

```text
Basic Combat
→
Generate Energy

Ranged Spell
→
Consume

Burst
→
Consume

最终必须回到近战获取资源
```

特点：

- 近战是绝对主要资源来源
- 战斗鼓励接近敌人
- 资源风险最强

风险：

- 远程状态下可能感觉资源断裂
- 若接近成本过高，可能压制远程玩法

---

### B — Limited Sustain Model / 有限维持型

```text
Basic
→
Generate

Spell
→
Consume

Remote State
→
Low-cost sustain / re-engage support
```

特点：

- 远程可以帮助维持战斗
- 仍然不让远程成为主要资源来源

风险：

- 如果维持能力过强，可能削弱 Risk → Energy

---

### C — Risk Conversion Model / 风险转换型

```text
Melee
→
High-rate Energy

Ranged / Special Conditions
→
Small Energy Return
```

特点：

- 近战仍然是最高效资源来源
- 远程存在有限资源回转能力
- 允许特殊玩法

风险：

- 规则更复杂
- 如果收益控制不好，会出现远程绕开近战风险

当前没有最终选择。

最终必须经过 Human Decision Gate / 人工决策闸门。

---

# 30. 当前核心战斗循环候选

```text
Approach / 接近
↓
Basic Combo / 普通攻击
↓
Energy Generation / 能量积累
↓
Risk / 风险上升
↓
Decision / 决策
├── Continue Basic
├── Ranged Spell
└── Burst
        ↓
Rhythm Shift / Resolution
↓
Energy Consumption
↓
Reset / Re-entry
↓
Basic Combo
```

这是当前设计假设，不是最终定案。

---

# 31. 当前《血色觉醒》的三个技能系统角色

```text
Basic Combo
= Rhythm Backbone
= Resource Generator

Ranged Spell
= Rhythm Shift
= Resource Consumer

Burst Skill
= Rhythm Resolution
= Impact Peak
= Resource Consumer
```

用户提出的重要设计方向：

> 普攻生成资源，技能消费资源；高能量意味着更高潜在回报，同时承担更高风险。

---

# 32. 远程技能当前资源定位

当前暂定：

> Ranged Spell 不产生主要能量。

原因：

如果远程持续产生同等资源，则可能形成：

```text
远程
↓
资源
↓
继续远程
```

玩家无需承担近战资源获取风险。

这会削弱：

> Risk → Energy → Reward

因此远程当前更偏向：

> **Spend / 消费资源 + Change Rhythm / 改变节奏**

---

# 33. Resource Opportunity Cost / 资源机会成本

玩家选择：

### 继续普攻

获得更多能量，但承担更多风险。

### 现在释放 Spell

放弃后续能量收益，但获得：

- 距离
- 控制
- 节奏转换

### 现在释放 Burst

放弃继续积累，换取：

- 立即高回报
- Impact Peak
- 可能的 Reset

核心：

> 玩家不是“能量够了就自动放技能”，而是在判断当前节奏什么时候应该转换或结算。

---

# 34. Energy Farming / 能量刷取风险

必须持续监控：

> 普攻是否成为“最安全、最高效、几乎没有机会成本”的能量刷取手段。

如果出现：

```text
Basic → Basic → Basic → Basic
```

长期成为绝对最优答案，则：

- Spell 价值下降
- Burst 价值下降
- 技能生态被普通攻击支配
- Risk → Reward 关系被破坏

---

# 35. External Competition / 外部技能竞争

普通攻击与 Spell / Burst 会竞争玩家相同的决策窗口。

系统需要关注：

> 外部技能是否长期支配普通攻击？

反方向也需要关注：

> 普通攻击是否长期支配外部技能？

目标不是某个技能永远最优，而是：

> **多个路径都有合理价值，但最终由场景和玩家判断决定。**

---

# 36. Rhythm Re-entry / 节奏重新进入

例如：

```text
A1 → A2 → Spell → A3
```

Spell 不应该被视为单纯打断。

成功的 Re-entry：

> 玩家感觉“只是换了一个节拍”，而不是“连招完全断掉重新开始”。

Re-entry Quality / 重新进入质量 是未来重要评价维度。

---

# 37. 当前《血色觉醒》技能生态第一版

```text
                        Ranged Spell
                        远程法术
                            │
                       Rhythm Shift
                            ↓
Basic Backbone ───────── Decision ───────── Burst
普通节奏骨架             玩家决策              爆发结算
      │                                           │
      └──────────────── Re-entry ─────────────────┘
```

概念职责：

```text
Basic = 建立/积累
Spell = 转换
Burst = 结算
```

---

# 38. 当前普通攻击设计原则

### Combo Length

不是简单内容数量。

它实际分配：

> 玩家时间、注意力、风险与决策预算。

### 每个 Combo Step 必须有意义

每增加一个攻击段，最好增加至少一种：

- 新节奏信息
- 新战斗功能
- 新玩家选择
- 新风险
- 新预期
- 新峰值价值

否则视为 Redundant Step / 冗余段风险。

### Combo Depth ≠ Combat Depth

即：

> 连击越长，不代表整个战斗越深。

---

# 39. Current Human Decision / 当前人工决策

已决定：

> **《血色觉醒》普通连击 = 4段。**

尚未决定：

- 能量获取模型
- 能量衰减/过期模型
- 远程是否允许有限维持
- 最终资源哲学

这些都应经过：

> AI 分析 → 候选 → 场景推演 → System Recommendation → Human Decision

---

# 40. 当前下一步研究

下一步进行：

# Energy Economy / 能量经济模型 A/B/C 压力测试

重点比较：

```text
A Strict Resource
B Limited Sustain
C Risk Conversion
```

评价重点：

- Player Behavior / 玩家行为
- Risk / 风险
- Reward / 回报
- Skill Interleaving / 技能穿插
- Ranged Viability / 远程可用性
- Burst Frequency / 爆发频率
- Resource Hoarding / 资源囤积
- Resource Farming / 资源刷取
- Flow Quality / 战斗流质量
- Rhythm Quality / 节奏质量
- Re-entry Quality / 重新进入质量

最终由设计师选择。

---

# 41. GES 当前核心流程

```text
Reference / 游戏参考
↓
Observation / 观察
↓
Inference / 推断
↓
Grammar / 结构语法
↓
Pattern / 模式
↓
Context / 上下文
↓
Objective / 目标
↓
Search Routes / 搜索路线
↓
Candidate / 候选
↓
Experiment / 实验
↓
Godot Simulation / Godot演绎
↓
AI Evaluation + Human Evaluation
↓
Human Decision
↓
Knowledge
```

---

# 42. 当前状态标签

## ✅ 已确认

- GES 当前仍处于理论研究阶段
- Attack / Combat Flow / Combat Rhythm 三层模型
- Flow Role
- Contextual Objective
- Composite Parameter = Search Target
- Objective Graph
- Search Route
- Modification Cost
- Candidate Hypothesis
- Experiment
- AI / Human 双轨评价
- Human Decision Gate
- Combat Rhythm Pattern
- Combat Rhythm Grammar
- Rhythm Event
- Rhythm Segment
- Perceptual Continuity
- Same Grammar ≠ Same Experience
- Cross-Instantiation
- 《血色觉醒》作为实际测试游戏
- Basic Combo 已决定采用4段
- Basic Combo = Rhythm Backbone
- Ranged Spell = Rhythm Shift
- Burst Skill = Rhythm Resolution
- 近战为主要能量来源这一方向
- Risk → Energy → Reward 核心假设

## 🔒 已锁定（当前阶段）

- 《血色觉醒》普通连击 = 4段

## 🔄 当前研究

- Energy Economy / 能量经济模型
- Energy Gain / 能量获取方式
- Energy Expiration / 能量过期
- 近战资源获取与远程玩法之间的平衡

## ⏳ 尚未完成

- Attack Language v1
- Combat Flow Language v1
- Rhythm Grammar Schema
- Objective Graph Schema
- Candidate Schema
- Experiment Schema
- Solver Model
- Evaluation Model
- Godot Runtime Contract
- Energy System正式规则
- 《血色觉醒》完整技能组

## ⏳ 尚未开始

- 正式代码开发
- PostgreSQL正式Schema
- Godot Plugin
- Node.js服务
- AI API接入
- 自动批量演绎
- 自动AI评价
- 多游戏扩展
- 多引擎扩展

---

# 43. 断点恢复

推荐恢复语句：

> **继续 GES-Master-Context v1.3。**

或更具体：

> **继续《血色觉醒》的 Energy Economy / 能量经济模型 A/B/C 压力测试。**

恢复原则：

1. 视 v1.3 为当前理论共识。
2. 不重复已经明确解决的问题。
3. 明确区分“已确认 / 锁定 / 研究中 / 未完成”。
4. 未经人工决策不要把候选模型当作最终设计。
5. 系统推荐不是设计结论。
6. 新证据可以修改已锁定内容，但必须明确记录为“解锁/修正”。
7. 理论研究阶段不提前进入正式代码实现。

---

# 44. 版本历史

v0.1 — 核心概念

v0.2 — 技术路线与持久化

v0.3 — 高速连招型参数考古

v0.4 — Attack / Combat Flow

v0.5 — Combat Flow 成为技能组设计基础设施

v0.6 — Flow Role + Composite Parameter

v0.7 — Composite Parameter = Search Target

v0.8 — Contextual Objective + Search Prior

v0.9 — Objective Graph + Search Route + Modification Cost

v1.0 — Experiment 成为核心对象，高速型阶段性冻结

v1.1 — Combat Rhythm Grammar + Ranged Cross-domain Validation

v1.2 — Delayed World Event 压力测试；Rhythm Event / Rhythm Segment / Perceptual Continuity

v1.3 — 《血色觉醒》实际技能生态 + 4段普通连击人工决策 + 近战资源循环 + Energy Economy 候选模型

---

# 45. Weak Point / Vulnerability Research Expansion

## 45.1 核心概念升级

经过《血色觉醒》多轮实验与网络考古，当前不再把 Weak Point / 弱点简单视为“固定部位 + 数值倍率”，而更倾向抽象为：

> **Vulnerability → Opportunity → Decision → Outcome → Recovery → Learning**
>
> 脆弱 → 机会 → 决策 → 结果 → 恢复 → 学习

Weak Point / 弱点是 Vulnerability / 脆弱状态的一种具体实现，而不是最底层抽象。

## 45.2 Vulnerability / 脆弱状态

可由多种原因产生：

- Enemy Mistake / 敌人失误
- Player Pressure / 玩家施压
- Positional Condition / 空间条件
- Timing Condition / 时机条件
- 其他未来可验证的状态变化

当前重点验证：

> A — Enemy Mistake / 敌人失误
> B — Player Pressure / 玩家施压

C/D 作为 Position / Timing 等扩展方式，不预设为固定全局规则。

## 45.3 Opportunity / 战斗机会

Vulnerability 不等于自动奖励。

> **Vulnerability 应转化为玩家可以利用、也可以放弃的 Combat Opportunity / 战斗机会。**

玩家拥有选择权，是 Agency / 能动性成立的重要条件。

---

# 46. Weak Point Reward Research / 弱点奖励研究

初始候选：

- Bonus Energy / 额外能量
- Stagger / 强硬直
- Damage Amplification / 伤害放大
- Rhythm Advantage / 节奏优势
- Defense Break / 防御破坏
- Combo Opportunity / 连段机会

当前方向：

> 第一优先不是固定数字奖励，而是 **Combat Opening / 战斗机会**。

Stagger / 强硬直、Rhythm Advantage / 节奏优势可作为优先实现方向。

Bonus Energy / 额外能量保留为候选，不作为所有弱点的默认奖励，以避免 Weak Point 逐渐吞掉 A 型核心资源经济。

Damage Amplification / 纯伤害放大暂时降级为非核心候选，因为容易退化为传统“打亮点倍率更高”。

## 46.1 核心原则

> **Weak Point ≠ Mandatory Optimization / 弱点不应变成强制最优解。**

> **玩家不会利用弱点时，基础战斗也必须成立；会利用弱点时，才获得额外深度。**

---

# 47. Weak Point Behavior / 弱点行为设计

WP-01 / WP-02 已完成初步实验。

## 47.1 A — Enemy Mistake / 敌人失误型

典型结构：

```text
Boss Attack
↓
Player Response
↓
Enemy Mistake
↓
Vulnerability
↓
Opportunity
```

主要学习：

> Enemy Reading / 敌人阅读

核心优点：因果关系直观，玩家容易理解“因为我正确处理，所以出现机会”。

## 47.2 B — Player Pressure / 玩家施压型

典型结构：

```text
持续近战施压
↓
Boss State Shift
↓
Vulnerability
↓
Opportunity
```

主要学习：

> Pressure Control / 施压控制

重要约束：不能退化成固定计数器（如“攻击 N 次必出弱点”）。

> **Weak Point 应是战斗状态的结果，而不是单纯计数器的结果。**

## 47.3 C — Positional / 空间型

玩家通过改变位置获得机会或接近机会。

主要学习：

> Spatial Awareness / 空间意识
> Position Control / 位置控制

风险：容易退化为固定“绕后即正确答案”。

## 47.4 D — Timing / 时机型

弱点在特定动作时机暴露。

主要学习：

> Timing / 时机
> Enemy Reading / 敌人阅读

风险：学习负荷高，不建议作为早期默认弱点语言。

---

# 48. A/B/C/D 不是固定难度模板

重要结论：

> A/B/C/D 更适合作为 **Recovery / Vulnerability Behavior Archetype / 行为原型词汇库**，而不是强制的“新手→中期→后期→最终”模板。

可以出现：

- A+C
- B+D
- A+B
- B+C
- A+B+C+D
- 其他经过实验验证的组合

关键原则：

> **组合旧知识，而不是不断增加新规则。**

因此：

> **Final Boss / 最终 Boss 不一定需要新规则更多；可以通过更高的组合密度、决策密度和执行压力来形成难度。**

---

# 49. Failure Cost / 失败代价研究

WP-03 已完成初步实验。

核心原则：

> **失败不必扣血。**

失败代价可以是：

- Health Cost / 生命损失
- Energy Cost / 能量损失
- Position Cost / 位置损失
- Opportunity Cost / 机会损失
- Rhythm Cost / 节奏损失

当前方向：

## D — Opportunity Cost / 机会损失

作为基础失败成本。

典型：

```text
Weak Point
↓
追击失败
↓
Opportunity Close
↓
Boss 恢复
```

优势：失败柔和、可理解、保留再次尝试意愿。

## C — Position Cost / 位置损失

根据 Boss 战斗语言情境化使用。

典型：

```text
追击失败
↓
玩家被击退 / 丢失有效距离
↓
重新争取位置
```

优势：直接教 Space / 空间纪律。

## C + D

可用于高级 Boss，但必须控制强度，避免 Penalty Stacking / 惩罚堆叠。

---

# 50. Failure Recovery / 失败恢复

WP-04 / WP-04B 已完成理论和模拟研究。

核心原则：

> **Failure should bend the Rhythm, not break the Rhythm.**
>
> 失败应该让节奏弯曲，而不是把节奏掰断。

## 50.1 Recovery ≠ Reset

Recovery / 恢复：

> 让玩家从暂时偏离状态重新获得控制与节奏。

Reset / 重置：

> 回到新的战斗起点。

当前方向不是完整 Reset，而是 Soft Reset / 柔性重置。

## 50.2 Recovery 四种原型

### A — Immediate Re-entry / 即时重返

失败 → 机会关闭 → 玩家马上继续。

适合：轻量失败、新手教学、普通战斗。

### B — Neutral Beat / 中性节拍

失败 → Boss 完成当前动作 → Neutral Beat → 玩家重新组织 → Basic。

当前推荐：

> **默认 Recovery Framework / 默认恢复框架。**

### C — Position Re-entry / 位置重返

失败 → 位置损失 → 重新接近 → Basic。

适合：重量型、空间型 Boss。

### D — Counter Recovery / 反击恢复

失败 → Boss 反击 → 玩家处理 → Re-entry。

适合：高级 Boss / 高张力场景。

不建议作为所有战斗的默认恢复。

## 50.3 Recovery Quality / 恢复质量

当前评价维度：

- Agency Restoration / 能动性恢复
- Rhythm Restoration / 节奏恢复
- Error Recognition / 错误识别
- Recovery Debt / 恢复债

> **Recovery should restore Agency before restoring Advantage.**
>
> 恢复应先恢复玩家能动性，而不是立即恢复刚才失去的优势。

> **Recovery Debt should remain proportional to Failure Cost.**
>
> 恢复成本应与失败代价保持合理比例。

## 50.4 Effective Recovery Time / 有效恢复时间

不能只看系统计时器。

定义倾向：

> 从失败发生，到玩家重新获得稳定控制并重新进入有效 Rhythm Backbone 所经历的主观/实际总成本。

包含：

- 等待
- 重新移动
- 重新接近
- 重新锁定
- 重新组织动作
- 重新获得可读状态

---

# 51. Recovery → Re-entry → Learning

WP-05 已完成初步实验，结论为 PASS。

核心定义：

> **真正的 Re-entry / 重新进入，不只是“又能攻击了”，而是玩家重新获得稳定行动能力、节奏和更新后的战斗认知。**

三个条件：

```text
Control Restored
控制恢复
↓
Rhythm Restored
节奏恢复
↓
Knowledge Retained
经验保留
```

## 51.1 四种恢复对应的 Learning Signal / 学习信号

A：Opportunity Recognition / 机会识别

B：Rhythm Segmentation / 节奏分段

C：Spatial Discipline / 空间纪律

D：Opponent Modeling / 对手建模

## 51.2 Learning Load / 学习负荷

定义：

> 玩家一次失败需要同时理解多少个因果关系。

当前倾向：

- A：低
- B：低～中
- C：中
- D：高

因此难度不应简单通过不断加入新机制提升。

---

# 52. Boss Complexity / Boss 复杂度与玩家适配

网络考古与内部推演后，当前形成以下原则：

## 52.1 Complexity ≠ Difficulty ≠ Depth

Complexity / 复杂度：玩家需要理解多少规则。

Difficulty / 困难度：执行这些规则有多困难。

Depth / 深度：已有规则之间产生多少有意义决策。

目标不是三者同步上升。

## 52.2 Complexity Budget / 复杂度预算

随着游戏进度：

> 新概念逐渐减少；旧概念组合逐渐增加。

## 52.3 Knowledge Curve / 知识曲线

健康方向：

```text
Early
新知识增加

Mid
新知识增加放缓
旧知识开始组合

Late
新知识少
组合密度高

Final
新知识接近 0
综合组合密度最高
```

> **Final Boss / 最终 Boss 的核心难度，可以来自旧知识的高密度组合，而不是大量新规则。**

## 52.4 Boss Combat Curriculum / Boss 战斗课程

当前假设：

- A：学习敌人基本攻击特性与机会
- B：学习节奏与持续施压
- C：学习空间、距离、位置承诺
- D：学习对手反制与综合风险决策

但这不是固定流程模板。

Boss 可以根据教学目标组合这些原型。

---

# 53. Opportunity Value / 机会价值

WP-06 正在进行。

核心结论：

> **Opportunity Value / 机会价值 ≠ Reward Value / 奖励价值。**

Reward Value：成功后得到多少。

Opportunity Value：在当前上下文里，这个机会是否值得玩家改变行为并承担风险。

## 53.1 当前机会价值维度

- Immediate Reward / 即时收益
- Strategic Value / 战略价值
- Continuation Value / 延续价值
- Opportunity Denial / 放弃机会的代价
- Risk Cost / 风险成本
- Recovery Debt / 恢复债
- Alternative Cost / 替代选择成本

当前作为分析维度，而非固定公式。

## 53.2 当前抽象

```text
Opportunity Value
=
Reward
+
State Transition
+
Continuation
+
Strategic Advantage
-
Risk
-
Recovery Debt
-
Alternative Cost
```

该表达是分析框架，不是最终 Solver Formula / 求解器公式。

## 53.3 Opportunity Quality / 机会质量

机会价值与机会质量需要分离。

高奖励机会不一定是高质量机会。

机会质量需要考虑：

- 可读性
- 窗口有效长度
- 玩家实际能否到达
- 空间条件
- 时机条件
- 执行可行性

## 53.4 OV-01 待进行

实验：

> **Same Weak Point, Different Context / 同一弱点，不同上下文**

固定同一 Boss、同一弱点、同一奖励，只改变：

- HP / 生命
- Energy / 能量
- Position / 位置
- Boss 即将发生的行为
- 战斗阶段

重点比较：

```text
Basic
vs
Spell
vs
Weak Point
vs
Burst
```

在不同 Context / 上下文下的相对价值变化。

目标：验证《血色觉醒》是否已经进入 Contextual Decision / 上下文决策层。

---

# 54. 重要设计原则新增汇总

1. **Weak Point ≠ Mandatory Optimization / 弱点不应成为强制最优解。**

2. **Vulnerability → Opportunity → Decision / 脆弱 → 机会 → 决策。**

3. **Failure should bend the Rhythm, not break the Rhythm.**

4. **Recovery should restore Agency before restoring Advantage.**

5. **失败代价优先表达错误类型，而不是默认扣血。**

6. **Recovery Debt should remain proportional to Failure Cost.**

7. **Final Boss should combine learned knowledge before adding new rules.**

8. **Complexity ≠ Difficulty ≠ Depth.**

9. **Opportunity Value ≠ Reward Value.**

10. **玩家感受到复杂决策，而不是被迫计算复杂数据。**

---

# 55. Current Human Decisions / 当前人工决策

已锁定：

- Basic Combo = 4 Hit
- Basic = Rhythm Backbone
- Ranged Spell = Rhythm Shift
- Burst = Rhythm Resolution
- 近战作为主要能量来源的方向
- D Opportunity Cost 作为弱点基础失败成本方向
- C Position Cost 根据 Boss 战斗语言情境化
- Recovery Framework 倾向 B Neutral Beat；A/C/D 按场景使用

仍未最终锁定：

- Energy Economy A/B/C 最终模型
- Energy Gain 具体规则
- Energy Expiration 具体规则
- Weak Point 的最终具体实现
- Opportunity Value 的 Solver 形式
- Boss Complexity 具体生成规则
- 完整技能组

所有结构性结论继续遵守：

> **AI Recommendation → Human Decision Gate → Optimization**

---

# 56. Current Research Queue / 当前研究队列

### 当前进行

> **OV-01：Same Weak Point, Different Context / 同一弱点，不同上下文**

### OV-01 完成后

根据实验结果决定是否进入：

> Opportunity Value → Decision Density / 决策密度

### 之后

继续推进：

> **WP-06 Opportunity Value**
> **Boss Complexity / Boss复杂度**
> **Energy Economy A/B/C**
> **最终形成 Combat Experience Model / 战斗体验模型**

---

# 57. Version History Addendum

v1.4 — Weak Point / Vulnerability 系统扩展 + WP-01～WP-05 实验沉淀 + 网络考古结论 + Boss Complexity / Learning Load / Recovery Quality / Opportunity Value 初步模型。

文档性质仍为：

> **GES 理论研究上下文，不是软件版本。**

---

# v1.5 增补：Vulnerability / Opportunity / Decision Budget 研究阶段

> 文档性质：GES 理论研究上下文，不是软件版本。
> 本版本在 v1.4 基础上继续沉淀《血色觉醒》的弱点/脆弱机会体系与机会决策研究。

## 45. Weak Point / Vulnerability 体系升级

当前不再把 Weak Point / 弱点理解为单纯“高倍率攻击部位”。
更准确的 GES 抽象为：

> Vulnerability → Opportunity → Decision → Outcome → Recovery → Re-entry → Learning

其中：

- Vulnerability / 脆弱状态：敌人防御、姿态、动作、部位或战斗状态出现可利用变化。
- Opportunity / 战斗机会：玩家可以利用该脆弱状态获得战斗优势。
- Weak Point / 弱点：Vulnerability 的一种直观实现形式，而不是最低层抽象。
- Opportunity Value / 机会价值：当前上下文下，该机会相对于风险与替代行动是否值得追求。

核心原则：

> Weak Point 应优先成为 Opportunity，而不是 Mandatory Optimization。

即：不会利用弱点，基础战斗仍然成立；会利用弱点，可以获得更高层次优势。

## 46. Vulnerability 行为原型

当前研究形成四种 Recovery / Vulnerability 行为原型词汇：

### A — Enemy Mistake / 敌人失误型

玩家正确应对敌人行为后，敌人产生脆弱窗口。

核心教学：

> Enemy Reading / 敌人阅读

### B — Player Pressure / 玩家施压型

玩家持续承担近战风险并施压，使敌人逐步进入脆弱状态。

核心教学：

> Pressure / 施压、主动制造机会

重要约束：

> Vulnerability 不应退化为简单的“攻击次数计数器”。

### C — Positional / 空间型

机会与玩家位置、距离、方向、场地关系相关。

核心教学：

> Spatial Discipline / 空间纪律

### D — Timing / 时机型 / Counter Recovery 关联型

机会或失败后果强调精确时机、敌人回应与风险判断。

核心教学：

> Timing / 时机、Opponent Modeling / 对手建模

重要原则：

> A/B/C/D 不是固定的新手→高手模板，而是 Boss Combat Language / Boss 战斗语言词汇库。

允许组合：

- A + C
- B + D
- A + B
- B + C
- A + B + C + D

Boss 可按 Combat Objective / 战斗目标与玩家学习状态选择、组合、重排这些原型。

## 47. Failure Cost / 失败代价研究结论

当前基础方向：

> D — Opportunity Cost / 机会损失，作为基础失败成本。

玩家追击弱点失败后：

> Weak Point Close → 当前机会结束 → 战斗继续。

C — Position Cost / 位置损失：

> 根据 Boss Combat Language / Boss 战斗语言情境化加入。

失败可能导致：

- 被击退
- 失去有利攻击位置
- 重新接近 Boss
- 失去一部分战斗节奏

C 与 D 的区别：

- C 主要训练 Spatial Awareness / 空间意识。
- D 主要训练 Temporal / Rhythm Awareness / 时间与节奏意识。

C + D 可以作为高级组合，但必须避免 Penalty Stacking / 惩罚堆叠。

原则：

> 一次错误最好有一个明确的 Single Dominant Failure Cost / 单一主导失败成本。

## 48. Failure Recovery / 失败恢复结论

核心原则：

> Failure should bend the Rhythm, not break the Rhythm.
> 失败应该让节奏发生偏转，而不是直接破坏节奏。

> Recovery should restore Agency before restoring Advantage.
> 恢复首先恢复玩家能动性，而不是立刻恢复刚才的优势。

> Recovery Debt should remain proportional to Failure Cost.
> 恢复债应与失败代价保持合理比例。

### Recovery Archetype / 恢复原型

A — Immediate Re-entry / 即时重返

- 轻量失败
- 普通敌人/教学阶段
- Recovery Debt 极低

B — Neutral Beat / 中性节拍

- 默认 Recovery Framework / 默认恢复框架
- 机会结束后进入短暂、可读的中性状态
- 玩家重新组织后进入 Basic Backbone

C — Position Re-entry / 位置重返

- Boss 特定战斗语言
- 恢复过程中重新夺回有利空间

D — Counter Recovery / 反击恢复

- 高级 Boss / 高张力场景
- 失败后产生新的敌人行动
- 玩家通过正确响应重新进入 Backbone

B 是恢复思想的核心框架；C/D 是具体战斗语言实现，不是简单的互斥方案。

## 49. Boss Complexity / Boss 复杂度与学习曲线

明确区分：

- Complexity / 复杂度：需要理解多少规则与信息。
- Difficulty / 困难度：执行这些规则需要多高压力。
- Depth / 深度：已有知识之间能够产生多少有效决策。

核心方向：

> 深度可以上升，但新规则复杂度不应无限同步上升。

后期 Boss 应更多复用旧知识、提高组合密度，而不是不断引入新规则。

### Complexity Budget / 复杂度预算

Boss 设计应考虑：

- New Concepts / 新概念数量
- Reused Concepts / 已学知识复用量
- Combination Density / 组合密度
- Execution Pressure / 执行压力
- Decision Density / 决策密度

### Learning Load / 学习负荷

定义：

> 一次失败需要玩家同时理解的因果关系数量与复杂度。

### Knowledge Curve / 知识曲线

健康方向：

> Early：增加新概念
> Mid：新概念减少，组合增加
> Late：更多调用已知概念
> Final Boss：新概念接近 0，组合密度最高

### Boss Combat Curriculum / Boss 战斗课程

可能形成：

- A：学习敌人机会
- B：学习节奏与主动施压
- C：学习空间与承诺
- D：学习敌人回应与综合风险
- A+C / B+D：组合旧知识
- A+B+C+D：最终综合掌握

重要原则：

> Final Boss 应尽量考察玩家已经学会的系统组合，而非第一次引入一整套全新语言。

## 50. Opportunity Value / 机会价值

定义：

> Opportunity Value / 机会价值 = 当前战斗上下文中，玩家利用一个机会相对于风险、替代行动与未来状态的综合价值判断。

确认：

> Opportunity Value ≠ Reward Value

> Opportunity Value is Contextual / 机会价值依赖上下文。

机会价值分析维度：

- Immediate Reward / 即时收益
- Strategic Value / 战略价值
- State Transition Value / 状态转换价值
- Continuation Value / 延续价值
- Risk Cost / 风险成本
- Recovery Debt / 恢复债
- Alternative Value / 替代行动价值
- Opportunity Cost / 放弃机会成本

GES 内部可使用一个分析维度集合，而不是固定公式：

> Opportunity Value ≈ Reward + State Transition + Continuation + Strategic Advantage − Risk − Recovery Debt − Alternative Cost

注意：

> Composite Parameter / 复合参数仍然被视为 Search Target / 搜索目标，不是固定公式。

## 51. OV-01：Same Weak Point, Different Context

实验状态：✅ PASS

实验目的：

> 验证同一个弱点，在不同玩家状态与 Boss 上下文下，其主观机会价值是否变化。

结论：

> 同一个 Weak Point 可以因为 Energy、HP、Position、Boss State、即将发生的 Phase Transition 等上下文而拥有完全不同的 Opportunity Value。

确认：

- 机会价值具有 Contextual Value / 上下文价值。
- 机会价值必须与其他可选行动比较。
- State Transition Value 可以远高于纯伤害奖励。
- Future Value / 未来价值影响机会价值。

新增概念：

### Alternative Value / 替代行动价值

> 玩家不抓当前机会时，可以做什么；这些替代行动本身也有价值。

因此：

> Opportunity Value is Relative / 机会价值具有相对性。

## 52. OV-02：Opportunity Perception / 机会价值感知

实验状态：✅ PASS

核心结论：

> 系统内部的 Opportunity Value 必须通过玩家可读信号被感知，不能只存在于后台数值中。

### Opportunity Perception Signal Layers / 机会感知信号层

1. State Signal / 状态信号
   - Boss 是否进入脆弱/失衡/暴露状态

2. Reward Signal / 收益信号
   - 成功后获得什么战斗优势

3. Risk Signal / 风险信号
   - 继续追击的危险是什么

4. Context Signal / 上下文信号
   - Energy、HP、Position、Rhythm、Boss Phase 等

5. Transition Signal / 状态转换信号
   - 成功后战斗状态将如何改变

### Signal Hierarchy / 信号层级

原则：

> Not All Information Should Be Simultaneously Loud.
> 不是所有信息都应该在同一时刻以同等强度发声。

玩家感知应分层：

> State → Reward/Risk → Context → Transition

而不是五种信息同时高强度出现。

### OV-02A 实验结论

A — State Only：适合基础教学。

B — State + Reward：建立“机会值得追”的基础认知。

C — State + Reward + Risk：当前最健康的核心信息模型。

D — + Context：适合高级 Boss / 高水平玩家，需要避免过度显性化。

E — Multi-signal 全部强化：存在高 Signal Saturation / 信号饱和与 Decision Overload / 决策过载风险。

因此当前推荐：

> Core Opportunity Perception = State + Reward + Risk

Context 与 Transition 可作为高级层，不必在所有场景同时强化。

## 53. OV-03：Decision Budget / 决策预算

实验状态：✅ PASS

核心问题：

> 玩家能否在复杂机制下完成“发现 → 决策 → 执行”？

结论：

> 可以，但前提不是单纯延长弱点窗口，而是把认知准备前移、减少临时认知负担、让动作语义清晰。

### Decision Pipeline / 决策链

```text
Pre-Decision / 决策前准备
        ↓
Recognition / 识别
        ↓
Decision / 决策
        ↓
Execution / 执行
```

### Decision Demand / 决策需求

可由以下维度组成：

- Recognition / 识别
- Context Processing / 上下文处理
- Choice / 选择
- Spatial Adjustment / 空间调整
- Commitment / 动作承诺
- Execution / 执行

### Decision Budget / 决策预算

可由以下维度组成：

- Preparation Time / 准备时间
- Prior Knowledge / 既有知识
- Pattern Familiarity / 模式熟悉度
- Signal Clarity / 信号清晰度
- Choice Simplicity / 选择简洁度
- Commitment Affordance / 承诺余量
- Execution Margin / 执行余量

重要原则：

> Decision Window 不应承担全部认知负荷。

> 复杂机制优先增加有效的 Pre-Decision Information / 决策前信息，而不是简单延长动作前摇。

> Challenge 应更多来自 Decision Quality / 决策质量，而不仅是 Reaction Speed / 反应速度。

### 时间结构

Opportunity Window 应拆成三个不同时间概念：

- Preparation Window / 准备窗口
- Decision Window / 决策窗口
- Execution Window / 执行窗口

此外：

> Effective Decision Window ≠ Vulnerability Duration

玩家在机会真正出现之前已经获得的信息，会显著改变实际决策能力。

### Mastery Compression / 熟练压缩

玩家越熟悉 Boss Pattern / Boss 模式：

- Prior Knowledge ↑
- Decision Demand ↓
- 可接受的 Decision/Execution Window 可以缩短

因此后期难度不应简单依靠：

> Boss 速度无限提高。

而可以依靠：

> 在玩家已知规则的前提下，提高组合密度、决策压力与执行精度。

### Dead Telegraph / 死预警

定义：

> 看似给予玩家大量时间，但没有提供新的有效信息，只产生等待。

原则：

> Telegraph Time 可以长，但必须是 Useful Telegraph / 有效预警，而不是 Dead Time / 死时间。

## 54. 当前 Vulnerability → Opportunity → Decision 完整链

```text
Enemy Mistake / 敌人失误
        +
Player Pressure / 玩家施压
        ↓
Vulnerability / 脆弱状态
        ↓
Opportunity / 战斗机会
        ↓
Signal Hierarchy / 信息层级
        ↓
Opportunity Perception / 机会感知
        ↓
Decision Budget / 决策预算
        ↓
Player Decision / 玩家决策
        ↓
Commitment / 动作承诺
        ↓
Execution / 执行
        ↓
Success / Failure
     ↙           ↘
Reward       Failure Cost
                 ↓
              Recovery
                 ↓
              Re-entry
                 ↓
              Learning
                 ↓
          Behavior Change
                 ↓
          Greater Mastery
```

## 55. 当前方法论原则新增

### Principle — Failure is Feedback

> 失败的价值不仅在于惩罚，更在于告诉玩家“刚才哪一种判断错了”。

### Principle — Recovery is Learning Infrastructure

> Recovery 不是纯粹的战斗恢复过程，也是玩家重新组织知识、节奏与行为的基础设施。

### Principle — Contextual Opportunity

> 机会不是静态奖励，而是与当前玩家状态、Boss 状态、空间、节奏和替代行动相关的上下文事件。

### Principle — Decision Budget

> 挑战应通过控制“有效准备 + 选择压力 + 执行压力”实现，而不是单纯依靠缩短时间。

### Principle — Knowledge Reuse over Rule Explosion

> 后期深度优先来自已知规则的组合，而不是无限增加新规则。

## 56. 当前《血色觉醒》核心战斗生态（研究阶段）

```text
Basic Combo / 普通连击
= Rhythm Backbone / 节奏骨架
= 主要 Energy Generation / 主要能量来源

Weak Point / Vulnerability
= Combat Opportunity / 战斗机会
= 非强制优化层

Ranged Spell / 远程法术
= Rhythm Shift / 节奏转换
= 消耗能量

Burst Skill / 爆发技能
= Rhythm Resolution / 节奏结算
= 消耗能量
```

核心循环研究方向：

```text
Approach
↓
Basic
↓
Risk
↓
Energy
↓
Vulnerability / Opportunity
↓
Decision
├── Continue Basic
├── Ranged Spell
└── Burst
↓
Success / Failure
↓
Recovery
↓
Re-entry
↓
Basic Backbone
```

注意：Energy Economy 的正式规则仍未最终锁定。

## 57. 当前状态标签（v1.5）

### ✅ 已确认 / 已验证

- GES 仍处于 Theory / Research 阶段，不进入正式代码实现。
- Attack / Combat Flow / Combat Rhythm 三层模型。
- Flow Role / Contextual Objective / Composite Parameter / Objective Graph / Search Route / Modification Cost。
- Experiment 作为核心对象。
- AI Evaluation + Human Evaluation 双轨评价。
- Human Decision Gate。
- Combat Rhythm Grammar / Pattern / Event / Segment / Perceptual Continuity。
- Same Grammar ≠ Same Experience。
- Cross-Instantiation。
- 《血色觉醒》作为实际测试游戏。
- Basic Combo = 4段，已由设计师锁定。
- Basic Combo = Rhythm Backbone。
- Ranged Spell = Rhythm Shift。
- Burst = Rhythm Resolution。
- 近战为主要能量来源的方向。
- Risk → Energy → Reward 核心假设。
- Vulnerability / Opportunity / Failure / Recovery / Learning 链条已经形成。
- D Opportunity Cost 作为基础失败代价方向。
- C Position Cost 情境化。
- B Neutral Beat 作为默认 Recovery Framework 的推荐方向。
- A/B/C/D 为 Boss Combat Language / 恢复与机会行为词汇，而非固定难度模板。
- Boss Complexity ≠ Difficulty ≠ Depth。
- Complexity Budget / Learning Load / Knowledge Curve。
- Opportunity Value is Contextual。
- Opportunity Value ≠ Reward Value。
- Alternative Value。
- Opportunity Perception 五类信号与 Signal Hierarchy。
- Decision Budget / Decision Demand。
- Preparation / Decision / Execution 三阶段窗口模型。
- Mastery Compression。
- Dead Telegraph 为负面模式。

### 🔒 当前锁定

- 《血色觉醒》普通连击 = 4段。

### 🔄 当前研究但尚未最终锁定

- Energy Economy / 能量经济正式规则。
- Energy Gain / 能量获取具体模型。
- Energy Expiration / 能量过期模型。
- Weak Point / Vulnerability 的具体 Boss 数据与参数。
- Opportunity Value 的具体 Solver 形式。
- Opportunity Perception 的最终 Signal Layer 配置。
- Decision Budget 的实际数值区间。
- Boss Complexity 的实际生产规则。
- Boss Combat Curriculum 的关卡级配置。
- 《血色觉醒》完整 Boss 生态。

### ⏳ 尚未完成

- Attack Language v1。
- Combat Flow Language v1。
- Rhythm Grammar Schema。
- Objective Graph Schema。
- Candidate Schema。
- Experiment Schema。
- Solver Model。
- Evaluation Model。
- Godot Runtime Contract。
- Energy System 正式规则。
- Weakness/Vulnerability Runtime Contract。
- Boss Design Schema。
- Decision Budget Schema。

### ⏳ 尚未开始

- 正式代码开发。
- PostgreSQL 正式 Schema。
- Godot Plugin。
- Node.js 服务。
- AI API 接入。
- 自动批量演绎。
- 自动 AI 评价。
- 多游戏扩展。
- 多引擎扩展。

## 58. Opportunity Value / 机会价值体系

### 58.1 核心定义

> Opportunity Value / 机会价值 = 在当前战斗上下文中，利用一个 Vulnerability / 脆弱窗口所能获得的综合战斗价值，相对于继续承担风险、放弃机会或采取其他行动的价值差。

原则：

- Opportunity Value 不是固定奖励值。
- Opportunity Value 是 Contextual / 上下文性的。
- Opportunity Value ≠ Reward Value / 奖励价值。
- Opportunity Value 是 Relative / 相对性的，必须与 Alternative Value / 替代行动价值比较。

### 58.2 机会价值分析维度

```text
Opportunity Value
│
├── Immediate Reward / 即时收益
├── Strategic Value / 战略价值
├── State Transition Value / 状态转换价值
├── Continuation Value / 延续价值
├── Opportunity Denial / 放弃机会的损失
├── Risk Cost / 风险成本
├── Recovery Debt / 恢复债
└── Alternative Value / 替代行动价值
```

这些是分析维度集合，不是固定求和公式。

### 58.3 OV-01：Same Weak Point, Different Context

实验目标：同一个 Boss、同一个弱点、同一个奖励，只改变战斗上下文。

结果：

- 低 Energy / 低能量：机会可能不值得追，Basic 可能更有价值。
- 高 Energy / 高能量：弱点价值上升，尤其可能形成 Weak Point → Burst。
- 高 Energy + 差 Position + Counter Risk：虽然机会奖励高，但玩家可能转向 Spell，先改善上下文。
- 高 Energy + 好 Position + Phase Transition：机会的 Strategic / Continuation Value 显著上升。

结论：

> Opportunity Value 会随着 Energy、Position、Boss State、Rhythm State 等 Context 动态变化。

---

## 59. Opportunity Perception / 机会价值感知

### 59.1 五类玩家可感知信号

```text
Opportunity Perception
│
├── State Signal / 状态信号
├── Reward Signal / 收益信号
├── Risk Signal / 风险信号
├── Context Signal / 上下文信号
└── Transition Signal / 状态转换信号
```

玩家不需要知道系统内部价值计算，但需要通过这些信息形成可靠的 Perceived Opportunity Value / 感知机会价值。

### 59.2 OV-02 / OV-02A

核心结论：

- State：让玩家知道“发生了什么”。
- State + Reward：让玩家知道“为什么值得”。
- State + Reward + Risk：形成目前最健康的核心信息模型，足以支持“敢不敢贪”。
- 加入 Context：适合高级 Boss 与高熟练玩家，但必须保持层级化。
- 五类信号全部高强度同时出现可能产生 Signal Saturation / 信号饱和。

### 59.3 Signal Hierarchy / 信号层级

原则：

> Not All Information Should Be Simultaneously Loud / 不是所有信息都应该在同一时刻以同等强度发声。

理想感知顺序：

```text
State
↓
Reward / Risk
↓
Context
↓
Transition
```

不要求严格固定 UI 顺序，而要求玩家能够快速建立主次关系。

---

## 60. Decision Budget / 决策预算体系

### 60.1 核心定义

> Decision Budget / 决策预算 = 玩家在一次机会中，凭借提前获得的信息、既有知识、熟练度与操作余量，能够承担的认知与执行需求。

对应：

> Decision Demand / 决策需求 = 本次机会要求玩家完成的识别、理解、选择、空间调整、承诺与执行工作量。

核心关系：

```text
Decision Budget
      VS
Decision Demand
      ↓
Decision Quality
```

### 60.2 时间结构

将 Opportunity Window 拆为：

```text
Preparation Window / 准备窗口
        ↓
Recognition / 识别
        ↓
Decision Window / 决策窗口
        ↓
Execution Window / 执行窗口
```

重要原则：

> Decision Window 不应该承担玩家全部认知负荷。

> 复杂机制优先增加 Pre-Decision Information / 决策前信息，而不是单纯延长动作前摇。

> Challenge / 挑战应更多来自 Decision Quality，而不只是 Reaction Speed。

### 60.3 OV-03：Decision Budget 实验

验证：

- 短窗口可以成立，但前提是大量认知工作已经在机会出现前完成。
- Dead Telegraph / 死预警虽然表面给了更多时间，实际可能没有增加有效决策预算。
- 减少 Choice Demand / 选择需求，往往比单纯增加时间更有效。
- 熟练度会通过 Prior Knowledge / 既有知识降低 Decision Demand。

新增概念：

> Mastery Compression / 熟练压缩：玩家越熟练，同样的信息需要越少的实时认知预算，因此后期可以通过压缩窗口增加挑战，而不必无止境增加新规则。

---

## 61. OV-04：Opportunity Value → Player Choice

### 61.1 实验目标

验证：

> Opportunity Value 的变化是否真的会改变 Player Choice / 玩家选择。

固定条件：同一个 Boss、同一个弱点、同一个奖励；改变 Context。

可选行动：

```text
Continue Basic / 继续普攻
Ranged Spell / 节奏转换
Commit Weak Point / 追弱点
Burst / 立即结算
```

### 61.2 实验结果

- 低 Energy 时，玩家更可能选择 Basic，优先 Build / 积累。
- 高 Energy 时，Weak Point → Burst 的价值明显上升。
- 高 Risk / 差 Position 时，玩家可能放弃当前高价值机会，使用 Spell 改善 Future Context / 未来上下文。
- 高 Energy + 完美 Position + Boss 临近 Phase Transition 时，Weak Point 的 Strategic Value 与 Continuation Value 显著提高。

### 61.3 核心结论

> Opportunity is not a Reward; it is a Choice.

机会的作用不是强迫玩家领取奖励，而是创建一个值得比较的 Decision Node / 决策节点。

### 61.4 Choice Alignment / 选择对齐

需要区分：

- System Opportunity Value / 系统机会价值
- Perceived Opportunity Value / 感知机会价值
- Desired Opportunity Value / 设计师期望的机会价值

三者不必完全一致。

这与 GES 原有原则一致：

> System Optimal ≠ Desired / 系统最优不等于设计师期望。

### 61.5 Choice Elasticity / 选择弹性

定义：

> 当 Context 改变时，Player Choice 改变的程度。

高 Choice Elasticity 表示玩家在读取上下文，而不是机械执行固定最优解。

如果无论 Context 如何变化，玩家几乎总选择同一方案，则可能存在 One Dominant Strategy / 单一主导策略，表面选择不等于真实选择。

---

## 62. OV-05：Decision Pattern / 决策模式

### 62.1 核心问题

连续多次决策后，玩家是否形成稳定、可学习、可更新的行为倾向。

### 62.2 当前 Decision Pattern Candidates / 决策模式候选

```text
Build Pattern / 积累模式
    低 Energy → Basic

Greed Pattern / 贪取模式
    高 Energy + 高 Opportunity + 好 Position → 继续追击

Shift Pattern / 转换模式
    高 Risk + 差 Position → Spell

Resolve Pattern / 结算模式
    高 Energy + 高 Opportunity + 高 Boss Vulnerability → Burst

Pressure Pattern / 施压模式
    接近敌人失衡阈值时继续承担风险并施压
```

暂不把以上模式视为固定玩家类型。

### 62.3 Decision Pattern 的成立条件

必须同时具备：

1. Repetition / 重复：类似 Context 下出现相似选择。
2. Context Sensitivity / 上下文敏感：改变 Context 后能够切换选择。
3. Stability / 稳定性：经过多轮后仍能观察到关系。

因此：

> Decision Pattern ≠ Habit / 决策模式不等于无条件习惯。

更准确的是：

> Context-Conditional Pattern / 条件式决策模式。

### 62.4 Strategy / 战斗策略

Decision Pattern 可以进一步聚合为 Contextual Combat Policy / 上下文战斗策略。

```text
Context
↓
Decision
↓
Repeated Decisions
↓
Decision Pattern
↓
Strategy
↓
Adaptation
```

真正高手不应只是形成固定套路，而应能够在 Boss 行为改变时重写自己的 Pattern。

---

## 63. Combat Rhythm Grammar × Decision Pattern / 节奏语法 × 决策模式

### 63.1 两套体系保持独立

Combat Rhythm Grammar / 战斗节奏语法回答：

> **事件如何在时间、状态、峰值、释放与重置中被组织。**

Decision Pattern / 决策模式回答：

> **玩家面对当前上下文为什么选择某条行动路径。**

因此：

> 两者不是上下级关系，也不直接合并为一套 Grammar。

暂时定义为：

> **两个正交但可双向耦合的结构体系。**

### 63.2 正交关系

```text
Combat Experience / 战斗体验
        │
   ┌────┴────┐
   ↓         ↓
Rhythm      Decision
Grammar     Pattern
节奏语法     决策模式
   │         │
   ↓         ↓
Event       Choice
Organization Organization
事件组织      选择组织
```

### 63.3 Coupling Layer / 耦合层

当前研究模型暂命名：

> **Rhythm-Decision Coupling Model / 决策—节奏耦合模型**

不要过早将其定义为第三套 Grammar。

核心关系：

```text
Rhythm State
↓
Context
↓
Opportunity
↓
Decision Pattern
↓
Choice
↓
Rhythm Transformation
↓
New Context
```

### 63.4 Decision 可以反向改变 Rhythm

例如：

```text
Opportunity
├── Greed
│   → Sustain / Escalate
│
├── Shift
│   → Contrast / Delay / Re-entry
│
└── Resolve
    → Peak / Release / Reset
```

因此：

> Rhythm → Decision

同时：

> Decision → Rhythm

这构成双向耦合。

### 63.5 与 Action Graph 的关系

暂时保持三层职责：

- Action Graph / 动作关系图：解决“能去哪 / 能连接什么”。
- Decision Pattern / 决策模式：解决“为什么走这条路径”。
- Combat Rhythm Grammar / 战斗节奏语法：解决“这条路径在节奏结构上意味着什么”。

因此不建议让其中任何一层吞并其他层。

### 63.6 Decision Node / 决策节点

Opportunity 可以成为真实的 Decision Node：

```text
Rhythm Node
│
├── State
├── Opportunity
├── Context
├── Available Actions
├── Value Distribution
├── Risk Distribution
└── Player Decision
```

Player Decision 之后产生 Rhythm Transformation / 节奏变换。

---

## 64. Same Structure + Different Decision Policy

这是前面 Cross-Instantiation / 跨实例化思想的进一步推论。

同一个 Rhythm Structure：

```text
Build → Escalate → Opportunity
```

可能导向：

```text
Greed → Peak → Release
```

或：

```text
Shift → Contrast → Re-entry
```

或：

```text
Resolve → Peak → Release → Reset
```

因此：

> **Same Combat Structure + Different Decision Policy → Potentially Different Experience**

这再次支持：

> Same Grammar ≠ Same Experience。

同时说明体验差异不仅来自 Mechanic / Presentation，也可能来自 Player Decision Policy。

---

## 65. Boss Combat Curriculum / Boss 战斗课程

A/B/C/D 不定义固定难度等级，而是 Recovery / Opportunity / Combat Language 的词汇库。

示例：

```text
A
→ 教玩家读取敌人机会

B
→ 教玩家管理节奏

C
→ 教玩家管理空间

D
→ 教玩家理解并处理敌人反制
```

Boss 可以组合：

- A + C
- B + D
- A + B
- A + B + C + D

不要把 A→B→C→D 固定成线性模板。

正确的 Difficulty Curve / 难度曲线方向：

> 新规则逐渐减少；旧知识复用与组合增加；执行压力与决策密度提高。

Final Boss 更适合：

> 少新增概念，多调用玩家已学习的概念，并通过组合提高系统复杂度。

---

## 66. GES 新增核心原则

### Principle 01 — Opportunity is Choice

> 机会不是奖励，机会是选择。

### Principle 02 — Failure bends Rhythm

> 失败应该让节奏发生偏转，而不是直接掰断节奏。

### Principle 03 — Recovery restores Agency

> 恢复首先恢复玩家能动性，而不是立即恢复此前所有优势。

### Principle 04 — Complexity should become Composition

> 后期复杂度优先来自已知知识的组合，而不是无限增加新规则。

### Principle 05 — Information must be Hierarchical

> 信息应有层级，不应所有信号同时以最高强度发声。

### Principle 06 — Challenge is not Reaction Speed

> 挑战不应主要依赖反应速度；应综合识别、决策、空间、执行与恢复。

### Principle 07 — System Optimal ≠ Desired

> GES 可以给出系统最优建议，但不替代设计师的结构性判断。

---

## 67. 当前状态标签

### ✅ 已确认 / 已通过实验

- Attack / Combat Flow / Combat Rhythm 三层模型。
- Flow Role。
- Contextual Objective。
- Composite Parameter = Search Target。
- Objective Graph / Search Route / Modification Cost。
- Candidate / Experiment / AI-Human 双轨评价。
- Human Decision Gate。
- Combat Rhythm Grammar / Pattern / Event / Segment。
- Perceptual Continuity。
- Cross-Instantiation。
- 《血色觉醒》4段普通连击。
- Basic Combo = Rhythm Backbone。
- Ranged Spell = Rhythm Shift。
- Burst = Rhythm Resolution。
- 近战是主要能量来源的方向。
- Risk → Energy → Reward 核心假设。
- Vulnerability → Opportunity → Decision → Failure → Recovery → Re-entry → Learning 链路。
- A/B/C/D Recovery / Opportunity 行为词汇可组合使用。
- Opportunity Value is Contextual。
- Opportunity Value ≠ Reward Value。
- Opportunity Perception / Signal Hierarchy。
- Decision Budget / Decision Demand。
- Preparation / Decision / Execution 三阶段窗口。
- Mastery Compression。
- Decision Pattern 的初步存在条件。
- Rhythm-Decision Coupling 作为研究模型成立。

### 🔒 当前锁定

- 《血色觉醒》普通连击 = 4段。

### 🔄 当前研究中但尚未最终锁定

- Energy Economy 正式规则。
- Energy Gain / Energy Expiration 具体规则。
- Vulnerability 的具体 Boss 参数。
- Opportunity Value Solver 形式。
- Opportunity Perception 的最终信号配置。
- Decision Budget 的实际数值区间。
- Decision Pattern 的数据验证与玩家行为模型。
- Rhythm-Decision Coupling 的正式 Schema。
- Boss Complexity / Learning Load 的生产规则。
- Boss Combat Curriculum 的关卡配置。
- 《血色觉醒》完整 Boss 生态。

### ⏳ 尚未完成

- Attack Language v1。
- Combat Flow Language v1。
- Rhythm Grammar Schema。
- Objective Graph Schema。
- Candidate Schema。
- Experiment Schema。
- Solver Model。
- Evaluation Model。
- Godot Runtime Contract。
- Energy System 正式规则。
- Vulnerability Runtime Contract。
- Boss Design Schema。
- Decision Budget Schema。
- Decision Pattern Schema。
- Rhythm-Decision Coupling Schema。

### ⏳ 尚未开始

- 正式代码开发。
- PostgreSQL 正式 Schema。
- Godot Plugin。
- Node.js 服务。
- AI API 接入。
- 自动批量演绎。
- 自动 AI 评价。
- 多游戏扩展。
- 多引擎扩展。

## 68. 下一研究队列

### DP-02B — Cross Isolation / 交叉隔离

研究：

- Primitive Driver / 原始驱动因素
- Mediating Variable / 中介变量
- Trigger / 触发条件
- Minimal Sufficient Condition / 最小充分条件

重点验证：

- Position + Risk
- Position + Opportunity
- Risk + Opportunity
- Knowledge + Risk
- Energy + Opportunity

### OV-06 — Opportunity Quality / 机会质量

继续研究 Opportunity Value 与 Opportunity Quality 的差异：

- 是否可利用。
- 是否可读。
- 是否具有足够执行余量。
- 是否与玩家当前位置、技能和节奏匹配。

## 69. 版本历史更新

v1.3 — 《血色觉醒》实际技能生态 + 4段普通连击人工决策 + 近战资源循环 + Energy Economy 候选。

v1.4 — Vulnerability / Failure / Recovery / Learning / Opportunity Value 阶段。

v1.5 — Decision Budget 阶段；完成 OV-01、OV-02、OV-02A、OV-03；建立 Opportunity Perception、Signal Hierarchy、Decision Demand、Decision Budget、Preparation/Decision/Execution 三阶段窗口、Mastery Compression；扩展 Boss Complexity / Learning Curve；形成 Vulnerability → Opportunity → Decision → Failure → Recovery → Re-entry → Learning 完整链。

v1.6 — Opportunity → Player Choice 与 Decision Pattern 阶段；完成 OV-04、OV-05；建立 Choice Alignment、Choice Elasticity、Decision Pattern Candidates、Combat Decision Trajectory、Rhythm-Decision Coupling Model；明确 Combat Rhythm Grammar 与 Decision Pattern 保持独立但双向耦合；扩展 Boss Combat Curriculum 与 Complexity-as-Composition 原则。


## 70. DP-02A — Pattern Transition Variable Isolation / 模式转换变量隔离实验

研究目标：锁定 Greed → Shift / 贪取 → 转换这一核心 Pattern Transition，并通过单变量改变，区分：

- Transition Driver / 转换驱动因素
- Value Modifier / 价值修正因素
- Context Variable / 上下文变量
- Trigger / 触发条件
- Knowledge Variable / 知识变量

### 70.1 Baseline / 基准

固定基准：

- Energy = 60
- Position = Good
- Opportunity = High
- Risk = Low
- Boss State = Vulnerable
- Window Remaining = Medium
- Recovery Debt = 0
- Player Knowledge = High
- Alternative Value of Shift = Medium

Baseline 行为：

```text
Build → Greed
```

在基准中，继续 Greed 的当前收益仍高于 Shift，因此不发生 Greed → Shift。

### 70.2 E1 — Energy Isolation / 能量隔离

唯一变化：

```text
Energy 60 → 20
```

其余变量保持 Baseline。

模拟结果：玩家不会因为 Energy 降低而直接退出 Greed；由于当前 Opportunity 仍高、Position 良好、Risk 低，继续 Greed 仍然具有足够价值。低 Energy 更可能影响后续 Resolve 的可行性，而非直接触发 Shift。

结论：

> Energy 当前表现为 Value Modifier / 价值修正因素，而不是 Greed → Shift 的直接 Trigger。

### 70.3 E2 — Position Isolation / 位置隔离

唯一变化：

```text
Position Good → Bad
```

其余变量保持 Baseline。

模拟结果：玩家倾向停止继续追逐当前机会，转而使用 Shift 改善位置。

```text
Greed → Shift
```

结论：

> Position 是强 Transition Driver / 强转换驱动因素。

但尚不能证明 Position 是最终 Primitive Trigger；它可能通过提高 Risk、降低可兑现性、提高 Recovery Cost 间接改变 Relative Value / 相对价值。

### 70.4 E3 — Risk Isolation / 风险隔离

唯一变化：

```text
Risk Low → High
```

其余变量保持 Baseline。

模拟结果：Greed 的预期收益下降，玩家倾向 Shift。

```text
Greed → Shift
```

结论：

> Risk 是强 Transition Driver / 强转换驱动因素。

进一步假设：Risk 很可能不是独立规则，而是 Relative Value / 风险修正中的核心组成。

### 70.5 E4 — Opportunity Isolation / 机会隔离

唯一变化：

```text
Opportunity High → Medium
```

其余变量保持 Baseline。

模拟结果：玩家仍可能保持 Greed，而不会仅因 Opportunity 从 High 降到 Medium 就立刻 Shift。其行为更接近“降低贪取强度/缩短承诺”，而不是立即切换 Pattern。

结论：

> Opportunity 更符合 Continuous Value Driver / 连续价值驱动因素，而不是简单的二元 Trigger。

只有当 Opportunity 进一步下降，或 Risk/Position 同时恶化时，Greed → Shift 才更稳定。

### 70.6 E5 — Window Isolation / 窗口隔离

唯一变化：

```text
Window Remaining Medium → Very Short
```

Opportunity 仍然保持 High。

模拟结果：玩家不会优先 Shift，而更倾向进入 Resolve，因为当前机会仍然很值钱，但兑现时间正在快速减少。

```text
Greed → Resolve
```

结论：

> Window Remaining 更像 Resolve-oriented Driver / 面向结算的驱动因素，而不是 Greed → Shift 的主要驱动因素。

它描述的是“机会还能不能被兑现”，而不是“是否值得离开当前策略”。

### 70.7 E6 — Recovery Debt Isolation / 恢复债隔离

唯一变化：

```text
Recovery Debt 0 → High
```

其余变量保持 Baseline。

模拟结果：玩家对继续 Greed 更谨慎。由于失败后的恢复成本变高，玩家更容易选择 Shift 或较保守的重新定位。

结论：

> Recovery Debt 是 Context Modifier / 上下文修正因素，并具有中等强度的 Transition Influence / 转换影响。

它不像 Position/Risk 那样稳定直接，但会改变玩家对“继续赌是否值得”的评估。

### 70.8 E7 — Knowledge Isolation / 知识隔离

唯一变化：

```text
Player Knowledge High → Low
```

当前客观战斗状态保持不变。

模拟结果：玩家对未知 Counter / 后续状态的预测不确定性增加，因此更偏向 Shift、观察、重构上下文，而不是直接继续 Greed。

结论：

> Knowledge / 知识状态会直接改变 Policy Evaluation / 策略评估，但它不是普通战斗 State；它属于玩家内部模型变量。

这意味着 GES 的 Decision Pattern 模型至少需要允许 External State / 外部状态 与 Internal Belief / 内部信念同时存在。

### 70.9 E1–E7 结果矩阵

| Experiment | 唯一变化 | 模拟结果 | 当前分类 |
|---|---|---|---|
| E1 | Energy ↓ | 通常不触发 Shift | Value Modifier |
| E2 | Position ↓ | Greed → Shift | Strong Transition Driver |
| E3 | Risk ↑ | Greed → Shift | Strong Transition Driver |
| E4 | Opportunity ↓至 Medium | 倾向继续 Greed | Continuous Value Driver |
| E5 | Window ↓ | Greed → Resolve 更明显 | Resolve Driver |
| E6 | Recovery Debt ↑ | 更保守，偏 Shift | Context Modifier |
| E7 | Knowledge ↓ | 更偏 Shift / Re-evaluate | Internal Model Variable |

### 70.10 第一版解释

当前证据不支持：

```text
if X > Threshold:
    Transition
```

更支持：

```text
Current Pattern Value
        ↓
Alternative Pattern Values
        ↓
Risk / Cost / Opportunity / Context / Knowledge
        ↓
Relative Value Re-evaluation
        ↓
Pattern Transition
```

因此，Greed → Shift 暂时可以表述为：

> 当继续 Greed 的相对价值下降到低于一个或多个替代策略（尤其是 Shift）时，玩家重新评估当前策略并发生 Pattern Transition。

### 70.11 当前最重要的研究假设

> Pattern Transition 更可能是 Policy Re-evaluation / 策略重新评估，而不是 State Threshold / 状态阈值触发。

当前仍未证明以下变量之间的因果层级：

```text
Position → Risk → Opportunity Value
Position → Recovery Cost
Knowledge → Risk Perception
Energy → Resolve Value
```

因此不能过早将它们编码为固定 Transition Rule。

### 70.12 下一步 DP-02B

继续进行交叉隔离（Cross Isolation）实验：

- Position + Risk
- Position + Opportunity
- Risk + Opportunity
- Knowledge + Risk
- Energy + Opportunity

目标：区分 Primitive Driver / 原始驱动因素、Mediating Variable / 中介变量、Trigger / 触发条件，并寻找 Greed → Shift 的 Minimal Sufficient Condition / 最小充分条件。

## 71. 版本历史更新

v1.7 — DP-02A Variable Isolation 阶段；完成 E1–E7 完整单变量模拟；初步区分 Energy、Position、Risk、Opportunity、Window、Recovery Debt、Knowledge 在 Pattern Transition 中的不同作用；提出 Policy Re-evaluation / 策略重新评估模型，暂不采用固定阈值状态机。

## 72. DP-02B/C/D 研究更新：交叉隔离、时间序列与迟滞

### 72.1 DP-02B Cross Isolation / 交叉变量隔离

继续以 Greed → Shift 为目标 Transition，对 Position、Risk、Opportunity、Knowledge、Energy 做双变量组合模拟。

当前初步结果：

- Position 更像 Context Variable / 上下文变量，本身不总是直接触发 Shift；它可能通过 Risk、Execution Difficulty、Recovery Cost 等改变策略价值。
- Risk 是 Strong Value Driver / 强价值驱动因素之一，Risk 上升会明显压低继续 Greed 的相对吸引力。
- Opportunity 是连续 Value Driver / 连续价值驱动因素，不适合简单二值化。
- Energy 更像 Alternative Value Modifier / 替代策略价值修正器，例如提高 Resolve 的吸引力，但不直接决定 Resolve。
- Knowledge 属于 Belief / Internal Model Variable / 信念与内部模型变量；相同客观 State 在不同 Knowledge 下可能产生不同 Pattern。

当前候选结构：

```text
Game Context
    ↓
Situation
    ↓
Opportunity / Risk / Resource / Alternative Value
    ↑
Knowledge / Belief / Prediction
    ↓
Expected Value
    ↓
Policy Re-evaluation
    ↓
Pattern Transition
```

### 72.2 DP-02C Temporal Transition / 时间序列转换

将战斗从静态 State 改为连续事件序列进行模拟。

得到以下候选机制：

- Pattern Inertia / 模式惯性：当前 Pattern 具有持续性，小变化不必立即导致转换。
- Re-evaluation Trigger / 重新评估触发：玩家通常在显著事件或累积证据达到意义阈值时重新评估，而非持续每帧重算策略。
- Transition Pressure / 转换压力：转换可能由多种变化累积产生，也可能由单一高显著事件立即产生。
- Anticipatory Transition / 预期型转换：玩家可以因为预计机会即将消失而提前 Resolve，而不是等机会实际结束。
- Temporal Belief Update / 时间信念更新：过去的结果会改变下一次相似情境中的 Pattern 选择。
- Pattern Adaptation / 模式适应：即使客观 State 接近不变，Prediction Error / 预测误差也可能造成策略改变。
- False Alarm Learning / 假警报学习：玩家会学习“信号不一定等于实际风险”，从而修正 Pattern 选择。

因此 Pattern 应被视为 Decision Trajectory / 决策轨迹中的动态策略，而非静态 State。

### 72.3 DP-02D Hysteresis & Transition Lag / 迟滞与转换滞后

DP-02D 用方向相反的转换进行模拟，核心观察是：

```text
Greed → Shift
```
与
```text
Shift → Greed
```
不一定共享同一个临界条件。

例如：玩家从 Greed 转向 Shift 可能需要风险明显上升；但进入 Shift 后，即使风险刚刚下降，也可能不会立即 Greed，而是需要更充分的安全证据、机会确认或 Context 恢复。

这构成 Hysteresis / 迟滞：

```text
Greed → Shift 可能需要 High Risk
Shift → Greed 可能需要 Low Risk + Opportunity Confirmation
```

因此 Pattern Transition 不是简单的无记忆阈值状态机。

同时存在 Transition Lag / 转换滞后：

```text
State Change
    ↓
Perception / Evidence
    ↓
Re-evaluation
    ↓
Decision
    ↓
Pattern Transition
```

这个延迟可能来自识别、预测更新、行动承诺或执行时机，而不是单纯的系统 Timer。

### 72.3A DP-02D Detailed Simulations / 详细模拟

#### D1 — Upward Risk / 风险上升

基准：Greed，Opportunity High，Energy 60，Position Good，Risk Low。

Risk 从 Low → Medium → High 逐步上升。

模拟结果：玩家不会在第一次上升时立即 Shift；存在继续当前 Pattern 的惯性。当风险证据累计到足以重新改变相对价值判断后，才更可能：

```text
Greed → Re-evaluation → Shift
```

#### D2 — Downward Risk / 风险下降

玩家已经进入 Shift。

Risk 从 High → Medium → Low。

模拟结果：即使 Risk 回到与原始 Greed 状态接近的水平，也不一定立即 Greed。玩家还需要 Position、Opportunity 或 Boss 行为确认。

这表现出：

```text
Greed → Shift：较高风险阈值
Shift → Greed：较低风险 + 上下文确认
```

即 Hysteresis / 迟滞。

#### D3 — Same State, Different Direction / 同状态不同方向

设置两个几乎相同的客观状态：

```text
Risk = Medium
Opportunity = Medium-High
Position = Recoverable
```

但前一时刻 Pattern 不同：

```text
Case A: Current Pattern = Greed
Case B: Current Pattern = Shift
```

模拟结果：两者并不会必然得到相同的下一 Pattern。

因此 Pattern Transition 具有历史依赖（history dependence），当前 State 不能完全解释 Transition。

#### D4 — Immediate Re-entry / 快速重返

玩家从 Shift 状态重新发现明确 Opportunity，且 Position Good、Risk Low。

模拟结果：如果证据足够明确，可快速 Shift → Greed；但仍可能存在一个短暂的 Re-evaluation Lag / 重新评估滞后。

#### D5 — Slow Re-entry / 慢速重返

玩家经历 Failure 后进入 Shift / Recovery。

即使外部 Context 很快恢复，玩家仍可能暂时保持保守 Pattern，直到 Knowledge / Confidence 恢复。

说明 Transition Lag 可以来自：

```text
State Recovery
≠
Decision Recovery
```

即客观状态已经恢复，不意味着策略立即恢复。

#### D6 — Chattering Test / 抖动测试

让 Risk 在转换边界附近反复波动：

```text
Medium-High → High → Medium-High → High → Medium
```

如果模型每次都立即切换：

```text
Greed ↔ Shift ↔ Greed ↔ Shift
```

体验会产生明显策略抖动。

因此需要 Pattern Inertia / 模式惯性，或更一般的 Re-evaluation Gate / 重新评估闸门，让小幅波动不足以触发重新决策。

这与控制系统中的 Hysteresis 思想在结构上相似：不同方向使用不同切换条件，可以抑制边界附近的高频切换（chattering）。这一点是跨领域类比，而非声称游戏设计直接采用控制理论公式。 

#### DP-02D 结论

> Pattern Transition 是有方向、有历史依赖、有时间滞后的策略变化，而不是无记忆的 State Threshold。

当前最合理的抽象为：

```text
Current Pattern
      ↓
Pattern Commitment / Inertia
      ↓
State & Event Stream
      ↓
Re-evaluation Trigger
      ↓
Belief / Value Update
      ↓
Directional Comparison
      ↓
Pattern Transition
```

### 72.4 Network Archaeology / 网络考古：多时间尺度的外部校正

网络研究发现，Micro/Meso/Macro 不是一个统一、正式、全行业一致的标准术语体系，因此当前 GES 不应把它伪装成行业标准。

但游戏研究对“游戏中的时间由多个彼此相关的时间框架构成”已有较成熟论述。Zagal & Mateas 将游戏时间分析拆为 real-world time、gameworld time、coordination time、fictive time，并强调多个时间框架可以重叠、顺序发生或相互作用。这支持 GES 将战斗分析从单一瞬间扩展到事件关系与时间结构。 

Kalmanlehto 对 gameplay rhythm / agency 的研究进一步指出，玩家能动性不是单个孤立动作所定义，而是在连续、重复、变化中的行动序列里形成；rhythm 可以同时表现为稳定结构与持续变化中的 flow。这与 GES 当前的 Micro / Meso / Macro、Rhythm Segment、Decision Trajectory 研究方向具有较强一致性，但不意味着二者术语完全等价。

近期游戏设计研究也存在直接使用 multi-timescale / micro-meso-macro 来分析 gameplay loop 的实践案例；例如将微循环定义为秒级瞬时行动、中循环定义为更长的战斗/决策循环，并让不同时间尺度互相影响。但这些属于具体分析框架，不应直接当作行业统一标准。

因此当前结论是：

> Micro / Meso / Macro 在 GES 中应保留为内部研究 vocabulary / 研究词汇，而不是宣称其为通用标准；真正需要保留的是“同一战斗体验同时存在多个时间尺度，且这些尺度彼此耦合”的思想。

### 72.5 DP-02 当前阶段结论

DP-02A：PASS — 单变量隔离。
DP-02B：PASS — 初步识别 Context、Value、Belief 的不同层级。
DP-02C：PASS — 初步发现 Pattern Inertia、Transition Pressure、Temporal Belief Update。
DP-02D：初步 PASS — 模拟支持 Hysteresis / 迟滞与 Transition Lag / 转换滞后这一候选机制，但仍属于理论模拟，不是玩家实测。

综合候选模型：

```text
                Current Context
                       ↓
                Player Belief
                       ↓
                 Value Model
                       ↓
                Current Pattern
                       ↓
             Decision Commitment
                       ↓
                Combat Events
                       ↓
           Re-evaluation Pressure
                       ↓
                Policy Re-evaluation
                       ↓
              Pattern Transition
                       ↓
                    Outcome
                       ↓
               Knowledge Update
                       ↓
                 Next Decision
```

### 72.6 GES 架构意义

上述模型属于 GES Research Layer / 研究层，不要求全部成为 GES Core / 核心系统模块。

研究层的目的：帮助 GES 更准确地理解设计意图、战斗上下文、玩家决策轨迹与时间结构，从而压缩需要设计师人工认真判断的候选探索空间。

核心原则：

> Complexity Must Serve Exploration / 复杂度必须服务于探索。

> GES can be complex internally, but must remain strategically simple for the designer. / GES 内部可以复杂，但设计决策层必须保持清晰。

## 73. 版本历史更新

v1.8 — 完成 DP-02B/C/D 的阶段性研究；从变量关系、时间序列、Pattern Inertia、Re-evaluation Trigger、Transition Pressure、Temporal Belief Update、Hysteresis 与 Transition Lag 等方向扩展 Pattern Transition Model；同时完成 Micro/Meso/Macro 时间尺度的网络考古校正，并明确其属于内部研究 vocabulary，而非行业统一标准。


### 72.7 DP-03：Rhythm–Decision Coupling / 节奏—决策耦合

研究目的：验证 Combat Rhythm Grammar 与 Decision Pattern 是否真正存在双向耦合，而非把一方简单视为另一方的输出。

#### DP-03A — Same Rhythm → Different Decision
固定 Rhythm 结构与战斗上下文，仅改变玩家决策。研究显示，同一 Rhythm Backbone 下，Greed / Shift / Resolve 可以导向不同的后续 Rhythm Path。

初步结论：
> Rhythm Grammar 是 Potential Temporal Structure / 潜在时间结构，而不是固定脚本。

#### DP-03B — Same Decision Pattern → Different Rhythm
固定玩家 Pattern（例如 Greed），改变 Rhythm Structure。相同 Pattern 可以实例化为不同的 Sustain、Escalation、Pulse、Peak 结构，因此 Pattern 本身不能定义最终 Rhythm Experience。

#### DP-03C — Decision → Rhythm Transformation
玩家选择 Basic、Spell、Weak Point Commit、Burst 等不同策略，会把当前 Rhythm 导向不同结构：

```text
Decision
   ↓
Rhythm Transformation
   ↓
New Rhythm
```

因此 Decision Node 可以同时被理解为 Rhythm Branch Point / 节奏分支点，但不应将 Decision Pattern 与 Rhythm Grammar 合并。

#### DP-03D — Rhythm Constraint → Decision Bias
在保持玩家、资源、机会与风险等条件尽量不变时，改变 Rhythm Structure，可以系统性改变：

- Choice Availability / 决策可达性
- Choice Cost / 决策成本
- Choice Urgency / 决策紧迫性
- Choice Persistence / 决策持续性
- Decision Meaning / 决策意义

典型结果：长 Sustain Window 提高 Greed 倾向；短 Peak Window 提高 Resolve 倾向；高 Commitment 与高 Branch Cost 提高当前 Pattern 持续性；Rhythmic Context 会改变同一 Opportunity 的决策意义。

当前结论：
> Rhythm Structure can systematically bias the relative accessibility, cost, urgency, persistence and meaning of decisions.
> 节奏结构可以系统性地改变决策的可达性、成本、紧迫性、持续性与意义，从而产生决策偏向。

这仍属于理论模拟得到的强初步证据，而不是玩家实测定律。

### 72.8 Rhythm Constraint 研究分类

为避免把“节奏”简化为 Tempo，当前研究将 Rhythm Constraint 初步拆为：

```text
Temporal Window / 时间窗口
Density / 事件密度
Commitment Structure / 承诺结构
Interruptibility / 可中断性
Branch Cost / 分支成本
Rhythmic Context / 节奏上下文
```

这些变量的作用是改变玩家面对选择时的 affordance、成本、紧迫性与持续性，而非直接规定玩家必须选择某一 Pattern。

### 72.9 Rhythm–Decision Loop / 节奏—决策循环（候选研究模型）

当前候选结构：

```text
        Rhythm State
             ↓
     Decision Affordances
             ↓
        Decision Node
             ↑
     Decision Pattern
             ↓
           Choice
             ↓
    Rhythm Transformation
             ↓
        New Rhythm
             ↓
      New Decision Context
             ↓
          Decision
```

更长时间尺度上：

```text
Rhythm ↔ Decision
        ↓
      Outcome
        ↓
 Knowledge / Learning
        ↓
 Future Decision
        ↓
 Future Rhythm
```

暂时不将其实现为独立软件模块；它属于 Research Model / 研究模型。

### 72.10 GES Research Vocabulary：时间尺度

Micro / Meso / Macro 继续保留为 GES 内部研究 vocabulary，而非宣称为游戏设计行业统一标准。

当前工作定义：

```text
Micro Rhythm
→ Action / Event / Immediate Feedback

Meso Rhythm
→ Rhythm Segment / Pattern / Opportunity / Decision

Macro Rhythm
→ Knowledge Update / Adaptation / Strategy Trajectory
```

网络考古对多时间框架与 gameplay rhythm / agency 的研究提供了外部校正：游戏时间可以由多个相互作用的时间框架构成；玩家能动性与节奏感会在连续、重复和变化中的行动序列里形成。

重要限制：上述 Micro/Meso/Macro 映射是 GES 的内部分析框架，不是外部标准术语。

### 72.11 GES Complexity Boundary / GES 复杂度边界

近期研究确认：GES 可以在 Research Layer / 研究层保持较高复杂度，但不应把所有研究概念都强制实现为 Core Feature / 核心功能。

长期原则：

> Complexity Must Serve Exploration / 复杂度必须服务于探索。

> GES can be complex internally, but must remain strategically simple for the designer. / GES 内部可以复杂，但设计决策层必须保持清晰。

研究层复杂度应服务于：

```text
Intent Understanding
→ Design-space Structuring
→ Candidate Compression
→ Evidence-backed Evaluation
→ Human Decision
```

“压缩探索空间”不是简单减少答案数量，而是减少设计师需要人工认真比较的无意义搜索，使候选空间更符合设计意图、上下文与体验目标。

### 72.12 当前双向研究模型

目前 GES 对 Rhythm 与 Decision 的最稳妥抽象为：

```text
Designer Intent
      ↓
Desired Experience / Desired Decision Bias
      ↓
Rhythm Structure + Decision Affordances
      ↓
Player Choice / Pattern
      ↓
Rhythm Transformation
      ↓
Outcome
      ↓
Knowledge / Context Update
      ↓
Future Decision + Future Rhythm
```

核心关系：

> Rhythm → Decision Bias
> Decision → Rhythm Transformation
> Outcome → Knowledge Update

该模型目前应视为 GES Research Model，而不是已经确定的 GES Runtime Architecture。

### 74. 版本历史更新

v1.9 — 完成 DP-03A/B/C/D，确认 Rhythm–Decision Coupling 具备较强理论模拟证据；新增 Rhythm Constraint、Decision Affordance、Choice Cost/Urgency/Persistence、Rhythmic Context 与 Rhythm–Decision Loop 等研究模型；明确 Micro/Meso/Macro 为内部研究 vocabulary；进一步建立 Research Layer / GES Core 的复杂度边界，并将“通过多能力压缩探索空间”明确为 GES 的核心方向之一。

---

# 73. DP-04：Intent → Design Space Compression / 意图 → 设计空间压缩

## 73.1 核心研究问题

GES 不应只追求“找到最佳答案”，而应验证：

> 能否把一个巨大、模糊、充满低价值尝试的设计问题，转换成一个更小、更有意义、可解释且仍保留创新可能性的设计空间。

核心方向：

> **Intent-Guided Design Space Exploration / 意图引导的设计空间探索**

这里的 Compression / 压缩不是简单减少候选数量，而是减少：

- 与意图无关的搜索
- 重复表达同一机制的候选
- 违反硬约束的候选
- 缺乏机制区分度的候选
- 需要设计师亲自承担、但价值较低的参数级探索

目标是让设计师更快抵达“值得判断”的地方，而不是让 GES 代替设计师做最终决定。

## 73.2 Intent Decomposition / 意图分解

设计师意图应先被拆分为：

- Desired Experience / 期望体验
- Desired Decision Bias / 期望决策偏向
- Mechanism Families / 机制族
- Explicit Constraints / 明确约束
- Preserved Qualities / 必须保留的体验性质

示例：

> “让 Boss 第二阶段更有压迫感，但不要单纯提高伤害、生命值或攻击速度，同时保留玩家主动权。”

可分解为：

Pressure
├── Decision Urgency
├── Opportunity Compression
├── Space Pressure
├── Commitment Pressure
└── Rhythm Density

同时排除：

- Raw Damage Scaling
- Raw HP Scaling
- Raw Attack Speed Scaling

并保护：

- Player Agency / 玩家能动性

## 73.3 Mechanism-level Compression / 机制级压缩

GES 不应直接从大量参数组合中挑 Top-N，而应先把候选组织成不同 Mechanism Family / 机制族，例如：

- Temporal Pressure / 时间压力
- Spatial Pressure / 空间压力
- Commitment Pressure / 承诺压力
- Rhythmic Pressure / 节奏压力

这样设计师首先比较“设计方向”，再比较具体参数。

这是一种更高抽象层级的搜索空间压缩。

## 73.4 Explainable Design Space / 可解释设计空间

候选不应只附带评分，而应至少回答：

- Why Included / 为什么进入候选空间
- Why Excluded / 为什么被排除
- What Intent It Serves / 服务意图的哪一部分
- What Mechanism It Uses / 通过什么机制实现
- What Trade-off It Introduces / 引入什么代价

> **Explanation ≠ 为结果找理由。**
>
> Explanation 应解释候选与设计意图、约束、机制之间的关系。

## 73.5 Human Evaluation / 人类评价

AI Evaluation 与 Human Evaluation 必须保持逻辑独立。

AI 可以认为：

> Candidate A = High Confidence

但设计师可以拒绝并给出原因，例如：

> “A 让玩家感觉 Boss 在控制玩家，而不是玩家主动做选择。”

此反馈不是简单的低分，而可能是 Search Direction Update / 搜索方向更新：

Human Rejection
→ Reason
→ Intent Refinement
→ Search Direction Update
→ Regeneration

因此 Human Feedback 不只是评分，也可以是对 Intent Representation / 意图表示本身的修正。

---

# 74. DP-04B：Compression Boundary / 压缩边界实验

## 74.1 核心问题

> GES 应该把设计空间压缩到什么程度，才能既减少无意义搜索，又不把真正有价值的未知一起删除？

核心原则：

> **Compress the Search, Preserve the Possibility / 压缩搜索成本，保留可能性。**

## 74.2 三层探索空间

GES 候选空间不应使用单纯的“好 / 中 / 坏”标签，而应按探索角色划分：

### Core Space / 核心空间

- 高置信
- 高意图符合度
- 有较强历史/机制依据
- 适合作为默认候选

### Novel Space / 新颖空间

- 有依据但偏离常规
- 与既有高频方案存在明显机制差异
- 用于避免局部最优与历史路径依赖

### Wildcard / 野生卡

- 低置信或证据不足
- 但未违反核心意图和硬约束
- 机制上具独立性
- 可能拥有较高 Discovery Value / 发现价值

三类不是“质量等级”，而是三种不同的探索角色。

## 74.3 Exploration Preservation / 探索保留机制

随着历史数据、成功案例和模型能力增加，GES 存在明显的 Historical Convergence Risk / 历史收敛风险：

> 数据越多、模型越准确，并不自动意味着设计空间越健康。

如果系统持续按历史成功样本提高置信度并过滤未知候选，可能导致：

Historical Data
→ High Confidence
→ Candidate Filtering
→ More Historical-like Candidates
→ Less Novelty
→ Further Historical Bias

这会形成：

> **Historical Convergence / 历史收敛**

最终 GES 可能从“设计探索系统”退化成“历史经验压缩器”。

因此：

> **未知不能仅仅因为低置信而被视为低价值。**

只要候选满足核心硬约束，并具有足够机制独立性，就应存在保留进入 Novel / Wildcard 的路径。

## 74.4 Compression Experiment

理论实验比较三种压缩方式：

### Aggressive Compression / 激进压缩

Raw Space
→ Intent Filter
→ High Confidence
→ 少量候选

优点：搜索成本最低。
缺点：最容易丢失 Novelty / Discovery。

### Balanced Compression / 平衡压缩

Raw Space
→ Intent Filter
→ Mechanism Grouping
→ Core + Novel + Wildcard
→ Human Decision

当前方向最合理。

### Low Compression / 低压缩

只做基础约束过滤，保留大量候选，让设计师自行筛选。

优点：探索空间广。
缺点：重新把搜索成本交还给设计师。

## 74.5 Exploration Quality Dimensions / 探索质量维度

比较 Compression 策略时，不只看“最佳候选质量”，还应至少观察：

- Exploration Cost / 探索成本
- Intent Coverage / 意图覆盖
- Candidate Diversity / 候选多样性
- Discovery Value / 发现价值
- Explainability / 可解释性
- Novelty Preservation / 新颖性保留

## 74.6 Discovery Value / 发现价值

一个低置信候选，即使当前 AI 预测质量不高，也可能帮助设计师发现原本未想到的设计路径。

因此：

> **Novelty ≠ Quality**
>
> **Low Confidence ≠ Low Value**
>
> **Discovery Value ≠ Predicted Optimality**

这三个维度必须分离。

## 74.7 Exploration Profile / 探索配置

未来可考虑允许设计师控制探索风格，例如：

- Safe / 保守
- Balanced / 平衡
- Experimental / 实验型

这些不是候选质量等级，而是 Search Portfolio / 搜索组合的控制方式。

设计师决定愿意承担多少 Novelty / Uncertainty；GES 不应自动替设计师决定探索边界。

---

# 75. GES Complexity Boundary / GES 复杂度边界补充

DP-04 进一步明确：

> GES 可以在 Research Layer 中高度复杂，但 Core 的战略交互应保持简单。

Research Layer 可使用：

- Rhythm Grammar
- Decision Pattern
- Opportunity Value
- Transition Model
- Knowledge / Belief
- Design Space Compression
- Candidate Diversity
- Novelty / Discovery

但这些概念不必全部成为暴露给设计师的独立产品模块。

核心工作流仍然保持：

Intent
→ Understand
→ Organize
→ Compress
→ Generate
→ Explain
→ Human Decision
→ Iterate

原则：

> **Complexity Must Serve Exploration / 复杂度必须服务于探索。**

进一步扩展为：

> **Compress the Search, Preserve the Possibility / 压缩搜索成本，保留可能性。**

---

# 76. DP-04 当前研究状态

### DP-04A — PASS（初步）

理论模拟支持：

Intent
→ Intent Decomposition
→ Mechanism Families
→ Candidate Families
→ Concrete Candidates

能够减少低相关、重复、违反约束的搜索，并提升设计师比较不同设计方向的效率。

同时，Explainable Design Space 具备明显价值。

### DP-04B — PASS（初步）

当前结论：

> 设计空间压缩必须是“有边界的压缩”，不能以最大限度减少候选数量为唯一目标。

Core / Novel / Wildcard 三层结构可同时承担效率、创新与探索保护职责。

当前仍需后续真实设计数据验证：

- Compression Ratio / 压缩程度
- Novelty Preservation / 新颖性保留程度
- Discovery Value / 发现价值
- Human Search Cost / 人类搜索成本

暂不把以上内容直接固化为产品规则。

---

# 77. 网络考古校正：创造系统中的搜索与探索

已有创造性系统研究区分在既定概念空间内进行的 Search / 搜索，以及改变、扩展或重构概念空间的 Exploration / 探索。这支持 GES 不应把“最像历史成功案例”误认为唯一健康的搜索目标。

相关研究也指出，Human-AI co-creative systems 的价值不仅来自生成质量，还涉及设计空间覆盖、可解释性以及用户能否检查和理解系统为何提出某个方案（Scrutability）。

这些外部研究只用于支持 GES 当前方向，不被解释为 GES 自身模型的外部标准证明。

---

# 78. 版本变更记录

v1.9 → v1.10：

- 完成 DP-04A：Intent → Design Space Compression 初步研究
- 完成 DP-04B：Compression Boundary 初步研究
- 建立 Core / Novel / Wildcard 三层探索空间
- 明确 Historical Convergence / 历史收敛风险
- 增加 Exploration Preservation / 探索保留机制
- 增加 Discovery Value / 发现价值
- 明确 Novelty ≠ Quality，Low Confidence ≠ Low Value
- 增加 Explainable Design Space / 可解释设计空间
- 明确 Human Feedback 可用于 Intent Refinement / 意图修正，而不仅是评分
- 强化 GES Complexity Boundary
- 新增原则：**Compress the Search, Preserve the Possibility**
- 明确 Intent-Guided Design Space Exploration 为 GES 核心研究方向之一

---

# 79. GES Architecture Synthesis / GES 认知架构综合

## 79.1 综合目的

经过 Attack / Combat Flow / Combat Rhythm / Vulnerability / Opportunity / Decision Pattern / Pattern Transition / Rhythm–Decision Coupling / Design Space Compression / Human-in-the-Loop 等阶段研究，GES 已积累大量研究概念。

本节不新增理论模块，而是对已有研究进行一次架构综合，回答三个问题：

1. GES 到底需要“理解什么”？
2. GES 到底需要“具备什么能力”？
3. 哪些研究概念不应该直接进入 GES Core？

核心结论：

> **GES 的核心不是拥有越来越多模块，而是拥有越来越强的 Intent Understanding / 意图理解、Design-space Structuring / 设计空间组织、Candidate Exploration / 候选探索与 Explainability / 可解释能力。**

## 79.2 GES 的最终工作目的（当前综合定义）

GES 的目标不是自动生成“正确游戏”，也不是寻找唯一最优参数。

更准确的定义：

> **GES = Intent-Guided, Explainable Design Space Exploration / 意图引导、可解释的设计空间探索系统。**

其核心价值：

```text
模糊设计问题
    ↓
理解设计意图
    ↓
组织设计空间
    ↓
压缩无意义搜索
    ↓
保留 Novel / Wildcard 可能性
    ↓
生成可比较候选
    ↓
解释候选与取舍
    ↓
设计师探索与判断
    ↓
根据人类方向重新搜索
```

## 79.3 GES Cognitive Backbone / GES 认知骨架

当前最稳妥的高层结构：

```text
                         DESIGNER
                            │
                  Intent / Direction
                            ↓
                    ┌──────────────┐
                    │     GES      │
                    └──────────────┘
                            │
         ┌──────────────────┼──────────────────┐
         ↓                  ↓                  ↓
   Understand           Explore             Explain
      理解                探索                 解释
         │                  │                  │
         └──────────────────┼──────────────────┘
                            ↓
                    Design Space
                            ↓
             Core / Novel / Wildcard
                            ↓
                 Human Direction Loop
                            ↕
                       Re-search
                            ↓
                    Human Decision
                            ↓
                         Game
```

该图是认知架构，而不是 Runtime Architecture / 运行时软件架构。

## 79.4 GES 需要“理解什么”？

### A. Intent / 意图

包括：
- Desired Experience / 期望体验
- Desired Decision Bias / 期望决策偏向
- Desired Rhythm / 期望节奏方向
- Hard Constraints / 硬约束
- Soft Preferences / 软偏好
- Designer Reframing / 设计师在探索中重新定义的问题

### B. Combat Structure / 战斗结构

包括：
- Attack Structure
- Combat Flow
- Rhythm Grammar
- Rhythm Pattern
- Rhythm Event / Segment
- Rhythm Constraint
- Action Neighborhood / Transition Contract

### C. Decision Context / 决策上下文

包括：
- Opportunity
- Risk
- Position
- Resource
- Window
- Recovery Debt
- Alternative Value
- Decision Pattern
- Pattern Transition

### D. Player-facing Dynamic Model / 玩家侧动态模型

包括：
- Perception / 感知
- Expectation / 预期
- Knowledge / 知识
- Prediction / 预测
- Prediction Error / 预测误差
- Decision Commitment
- Pattern Inertia

这些概念目前主要用于 Research Layer / 研究层的理解与分析，不意味着全部需要成为显式软件模块。

## 79.5 GES 需要“具备什么能力”？

将现有研究压缩成能力视角后，当前候选能力主要为：

### Capability 01 — Intent Understanding / 意图理解

把自然语言、设计目标与约束转换为结构化设计问题。

### Capability 02 — Reference & Combat Analysis / 参考与战斗分析

从视频、图片、既有游戏、历史案例中提取结构性规律，而不是复制皮肤。

### Capability 03 — Design-space Structuring / 设计空间组织

把模糊问题拆成 Mechanism Family / 机制族、Rhythm Constraint、Decision Dimension 等可以比较的维度。

### Capability 04 — Design-space Compression / 设计空间压缩

减少无意义、重复、违规和低相关探索，同时保持创新可能性。

### Capability 05 — Candidate Generation / 候选生成

生成不同机制路径，而不仅仅是相邻参数变化。

### Capability 06 — Candidate Evaluation / 候选评价

进行 AI Evaluation / AI 评价、约束检查、机制分析、Trade-off / 取舍分析等。

### Capability 07 — Explainable Design Space / 可解释设计空间

回答：
- Why Included / 为什么保留
- Why Excluded / 为什么排除
- Which Intent / 服务哪部分意图
- What Mechanism / 通过什么机制实现
- What Trade-off / 牺牲什么
- What Evidence / 依据是什么

### Capability 08 — Human Direction Loop / 人类方向循环支持

支持：
- Explore
- Select
- Reject
- Modify
- Reframe
- Inspect
- Expand

重点：Human Feedback / 人类反馈用于改变 Search Direction / 搜索方向，而不只是更新 Preference Score / 偏好分数。

### Capability 09 — Historical Learning with Exploration Preservation / 保留探索性的历史学习

利用历史决策、评价与结果，但防止历史数据导致 Historical Convergence / 历史收敛。

## 79.6 Research Model ≠ Core Feature / 研究模型不等于核心功能

当前应明确以下边界：

```text
Research Layer
────────────────────────────────────────────
Combat Rhythm Grammar
Decision Pattern
Opportunity Value
Pattern Transition
Hysteresis
Transition Lag
Knowledge / Belief
Micro / Meso / Macro
Discovery Value
...

                ↓ 经过验证与筛选

GES Core
────────────────────────────────────────────
Intent Understanding
Design-space Structuring
Candidate Generation
Candidate Evaluation
Explainability
Human Direction Loop
Historical Learning + Exploration Preservation
```

Research Layer 可以持续增长；GES Core 必须通过实际设计价值证明后才允许扩展。

原则：

> **研究概念不是待完成的软件清单。**

## 79.7 Current Research Models / 当前研究模型的定位

### Rhythm–Decision Model

```text
Rhythm
  ↕
Decision
  ↓
Outcome
  ↓
Knowledge / Context Update
  ↓
Future Decision + Future Rhythm
```

### Pattern Transition Model

```text
Context
   +
Player Belief
   ↓
Expected Value
   ↓
Policy Re-evaluation
   ↓
Pattern Transition
```

### Design-space Compression Model

```text
Raw Design Space
       ↓
Intent / Constraints
       ↓
Mechanism Grouping
       ↓
Compression
       ↓
Core / Novel / Wildcard
       ↓
Human Exploration
```

### Human Direction Loop

```text
AI Proposal
     ↓
Human Judgment
     ↓
Select / Reject / Modify / Reframe / Inspect / Expand
     ↓
Search Direction Update
     ↓
Re-search
```

四者目前应视为相互连接的 Research Model，而不是四个独立的软件系统。

## 79.8 Core / Novel / Wildcard 的战略定位

三者不是“好 / 中 / 坏”，也不是质量等级。

### Core Space / 核心空间

高置信、高意图符合度、已有较强依据的设计方向。

### Novel Space / 新颖空间

有依据、有机制合理性，但明显偏离常规或历史高频方案的方向。

### Wildcard / 野生卡

证据较弱、模型无法充分证明价值，但没有违反核心约束，且具有潜在 Discovery Value / 发现价值的方向。

重要关系：

> **Low Confidence ≠ Low Value**

> **Novelty ≠ Quality**

> **Historical Frequency ≠ Correctness**

## 79.9 Exploration Preservation / 探索保留原则

只要候选满足核心硬约束，并具有足够机制独立性，就应存在进入 Novel / Wildcard 的路径。

GES 不得仅因为：
- 历史样本少
- 模型置信度低
- 与常见成功案例相似度低

就直接删除候选。

这用于防止：

```text
更多数据
 ↓
更强预测
 ↓
更强历史偏置
 ↓
更少创新
```

## 79.10 Human Direction Loop 的最终定位

Human-in-the-Loop 不应理解为：

```text
AI 做完
 ↓
Human Approve / Reject
```

而应理解为：

```text
AI proposes
 ↓
Human interprets
 ↓
Human changes direction
 ↓
GES updates search space
 ↓
AI explores again
```

核心原则：

> **Human owns Direction; AI assists Search.**

中文：

> **人类拥有方向，AI 辅助搜索。**

## 79.11 Explainability 的重新定位

GES 的 Explainability 不只是“解释 AI 为什么这么想”。

更重要的是：

> **Explainability makes the design space inspectable and steerable. / 解释能力使设计空间可探查、可干预、可转向。**

设计师通过解释可以发现：
- 我真正想解决的问题是什么
- GES 把意图理解成了什么
- 候选之间到底差在哪里
- 哪个候选改变了什么机制
- 哪个约束导致某个方向被排除
- 我的不喜欢究竟对应哪一个隐藏设计目标

因此 Explainability 与 Human Direction Loop 是耦合的。

## 79.12 GES 的“压缩”究竟压缩什么？

不是：

> 把候选数量压到最低。

而是：

> **压缩 Design Decision Search Cost / 设计决策搜索成本。**

目标是减少：
- 无意义参数搜索
- 重复机制表达
- 与意图无关的探索
- 违反硬约束的方案
- 低机制区分度候选

同时保留：
- Novelty
- Diversity
- Discovery Value
- Designer Curiosity
- Serendipitous Directions

因此：

> **Compress the Search, Preserve the Possibility / 压缩搜索，保留可能性。**

## 79.13 GES Core 的战略评价标准

以后任何新能力想进入 GES Core，至少应回答：

1. **Does it improve design decisions? / 是否改善设计决策？**
2. **Does it reduce meaningful search cost? / 是否降低真正有价值的搜索成本？**
3. **Does it improve explanation or steering? / 是否提升解释或方向控制能力？**
4. **Does it preserve exploration? / 是否保留必要的新颖性与未知空间？**
5. **Can its complexity remain mostly invisible to the designer? / 能否让复杂度主要留在系统内部？**

如果只能增加理论解释，但不能提高设计探索效率或质量，则优先留在 Research Layer。

## 79.14 GES 当前最高层架构（认知层）

最终综合为：

```text
                         HUMAN
                   Intent / Judgment
                          │
                          ↓
               ┌────────────────────┐
               │  Intent Understanding │
               └──────────┬─────────┘
                          ↓
               ┌────────────────────┐
               │ Design-space Model │
               │ Rhythm + Decision │
               │ Context + History │
               └──────────┬─────────┘
                          ↓
               ┌────────────────────┐
               │ Space Compression  │
               └──────────┬─────────┘
                          ↓
              Core / Novel / Wildcard
                          ↓
               Candidate Generation
                          ↓
                 Evaluation + Explain
                          ↓
                  Human Exploration
                          ↓
          Select / Reject / Modify / Reframe
                          ↓
                 Search Direction Update
                          ↺

                         ↓
                  Human Final Decision
                         ↓
                        Game
```

这个结构是当前 GES 理论研究阶段最重要的综合结果之一。

## 79.15 长期架构警戒线

GES 不应因为研究能力增长而自动变成：

```text
巨大 Rule Engine
巨大 Player Simulator
巨大 Preference Predictor
巨大 Auto-Designer
```

尤其禁止以下错误方向成为默认目标：

- 用历史最优替代设计师方向
- 用评分替代体验判断
- 用阈值替代决策理解
- 用预测替代探索
- 用自动化替代人工方向
- 用更多模块解决每一个理论问题

长期原则：

> **GES is a design-space exploration system, not a designer replacement system.**

> **GES should become better at understanding the problem, not more eager to own the answer.**

## 79.16 Architecture Synthesis 状态

### 已较强支持的研究方向

- Intent-Guided Design Space Exploration
- Research Layer / Core Boundary
- Rhythm–Decision Coupling（理论模拟）
- Pattern Transition Model（理论模拟）
- Core / Novel / Wildcard
- Exploration Preservation
- Explainable Design Space
- Human Direction Loop

### 仍属于候选/假设，需要未来真实设计数据验证

- Pattern Transition 的具体因果关系
- Knowledge / Belief 对 Pattern 的定量影响
- Rhythm Constraint 对 Choice Bias 的真实效应量
- Compression Ratio 的最佳范围
- Wildcard 的最佳保留比例
- Exploration Profile 的具体参数
- Human Direction Loop 的最佳主动权分配策略

## 79.17 当前研究状态判定

> **GES Architecture Synthesis — PASS（研究阶段）**

这不是“软件架构已经最终确定”，而是：

> **当前研究结果已经足以形成一套相互一致的认知架构，用于指导下一阶段研究与未来核心功能取舍。**

---

# 80. GES Capability Map v1 / GES 能力地图

## 80.1 Capability Map 目的

本节不新增游戏设计理论，而是对截至 v1.11 的研究成果进行第二次体系收敛，将“研究概念”映射为 GES 的能力边界。

核心问题：

> GES 到底需要具备哪些能力，才能真正帮助设计师更快、更有依据地探索游戏体验答案空间？

## 80.2 GES 最小认知能力集合

当前暂定 8 个核心能力方向：

1. **Intent Understanding / 意图理解**
   - 理解设计师想解决的问题
   - 区分目标、约束、偏好与隐含意图
   - 支持 Intent Reframing / 意图重定义

2. **Design-space Modeling / 设计空间建模**
   - 将模糊设计问题拆成机制、节奏、决策、上下文等有意义的维度
   - 组织候选之间的结构关系

3. **Design-space Compression / 设计空间压缩**
   - 压缩无意义搜索成本
   - 不以最小候选数量为目标
   - 需要同时保护多样性、新颖性与未知可能

4. **Candidate Generation / 候选生成**
   - 生成机制级候选与具体参数候选
   - 支持 Core / Novel / Wildcard 三层探索
   - 候选应包含 Hypothesis / Objective / Context / Strategy / Expected Effects / Risk

5. **Evaluation & Trade-off Analysis / 评价与取舍分析**
   - AI Evaluation 与 Human Evaluation 保持独立
   - 分析预期效果、风险、约束、机制差异与取舍
   - 不把 System Optimal 当作 Desired

6. **Explainable Exploration / 可解释探索**
   - 解释候选为什么出现、服务什么意图、改变什么机制、承担什么代价
   - 支持 Inspect / 探查
   - 让设计空间可探查、可理解、可干预

7. **Human Direction Loop / 人类方向循环**
   - Human owns Direction; AI assists Search
   - 支持 Select / Reject / Modify / Reframe / Inspect / Expand
   - 人类反馈应更新搜索方向，而不仅是更新偏好分数

8. **Historical Learning + Exploration Preservation / 历史学习与探索保留**
   - 使用历史实验、评价和成功案例
   - 防止 Historical Convergence / 历史收敛
   - 保留 Novel / Wildcard 空间

## 80.3 Research Models / 研究模型

以下模型目前是 GES 的“认知工具”，不自动等于 Core Feature：

```text
Combat Experience
├── Attack
├── Combat Flow
└── Combat Rhythm

Decision / Player Model
├── Opportunity
├── Risk
├── Decision Pattern
├── Pattern Transition
├── Knowledge / Belief
└── Temporal Decision Dynamics

Rhythm–Decision Model
├── Rhythm ↔ Decision
├── Decision Node
├── Rhythm Transformation
├── Rhythm Constraint → Decision Bias
└── Temporal Coupling
```

这些模型用于帮助 GES 理解、组织、解释和生成候选。只有经过真实设计任务验证后，才考虑把某一部分固化为 Core Capability。

## 80.4 Validated Principles / 当前较强支持原则

- **AI Recommendation ≠ Human Decision**
- **System Optimal ≠ Desired**
- **Grammar ≠ Experience**
- **Pattern ≠ Fixed Player Type**
- **Opportunity ≠ Reward**
- **Novelty ≠ Quality**
- **Low Confidence ≠ Low Value**
- **Compression ≠ Elimination of Creativity**
- **Human-in-the-loop ≠ Approval Gate**
- **Pattern Transition is not necessarily a simple state threshold**
- **Rhythm can bias decision affordances and choice costs**
- **Historical data can improve prediction while simultaneously increasing convergence risk**

## 80.5 Open Hypotheses / 开放假设

尚未通过真实玩家/设计师数据验证：

- Rhythm–Decision Coupling 的实际效应量
- Pattern Transition 的真实因果结构
- Knowledge / Belief 对 Decision Pattern 的定量影响
- Hysteresis / Decision Commitment 在不同战斗类型中的稳定性
- Design-space Compression 的最佳强度
- Core / Novel / Wildcard 的最佳配比
- Discovery Value 的可测量方式
- Human Direction Loop 的最佳主动权分配
- 不同解释深度对设计效率和创造性的实际影响

## 80.6 Core Boundary / 核心边界

任何新研究概念进入 GES Core 前，至少需要回答：

```text
Does it improve design decisions?
        ↓
Does it reduce meaningful search cost?
        ↓
Does it improve explanation or steering?
        ↓
Does it preserve exploration?
        ↓
Can its complexity remain mostly invisible to the designer?
```

原则：

> **Core complexity should be earned, not inherited. / 核心复杂度必须经过价值证明，而不是从研究层继承。**

## 80.7 GES Strategic Definition / GES 当前战略定义

> **GES = Intent-Guided, Explainable Design Space Exploration**

中文：

> **GES = 意图引导、可解释的游戏设计空间探索系统。**

其核心不是自动产生最终答案，而是：

```text
模糊设计问题
↓
理解意图
↓
组织设计空间
↓
压缩无意义搜索
↓
保留新颖与未知
↓
生成候选
↓
解释与比较
↓
设计师探索
↓
设计师改变方向
↓
重新搜索
↓
最终设计决策
```

长期原则：

> **Compress the Search, Preserve the Possibility.**

> **压缩搜索成本，保留可能性。**

> **GES should become better at understanding the problem, not more eager to own the answer.**

> **GES 应该越来越擅长理解问题，而不是越来越急于拥有答案。**

## 80.8 当前阶段判断

> **GES Capability Map v1 — PASS（研究阶段）**

该 Capability Map 用于指导下一阶段研究与未来 Core/Feature 筛选，不视为最终软件模块划分。


# 81. 版本变更记录

v1.10 → v1.11：

- 完成 GES Architecture Synthesis / GES 认知架构综合
- 将已有研究从“概念集合”提升为“认知能力集合”视角
- 明确 GES 高层定义：Intent-Guided, Explainable Design Space Exploration
- 建立 GES Cognitive Backbone / GES 认知骨架
- 明确 GES 需要理解的四类对象：Intent、Combat Structure、Decision Context、Player-facing Dynamic Model
- 明确 GES 候选核心能力：Intent Understanding、Reference/Combat Analysis、Design-space Structuring、Compression、Candidate Generation、Evaluation、Explainability、Human Direction Loop、Historical Learning with Exploration Preservation
- 强化 Research Model ≠ Core Feature 的边界
- 综合 Rhythm–Decision、Pattern Transition、Design-space Compression、Human Direction Loop 四组研究模型
- 正式定位 Core / Novel / Wildcard 为三种探索角色，而非质量等级
- 强化 Exploration Preservation / 探索保留原则
- 明确 Explainability 与 Human Direction Loop 的耦合关系
- 明确“压缩”的对象是 Design Decision Search Cost，而非单纯候选数量
- 新增 GES Core Strategic Evaluation Criteria / GES 核心战略评价标准
- 增加长期架构警戒线，防止 GES 演化为 Auto-Designer / Designer Replacement

新增长期原则：

> **GES should become better at understanding the problem, not more eager to own the answer.**
>
> **GES 应该越来越擅长理解问题，而不是越来越急于拥有答案。**



## v1.11 → v1.12：

- 完成 GES Capability Map v1 / GES 能力地图
- 将研究成果划分为 Core Capability、Research Model、Validated Principle、Open Hypothesis 四类
- 明确 8 个当前核心能力方向：Intent Understanding、Design-space Modeling、Design-space Compression、Candidate Generation、Evaluation & Trade-off Analysis、Explainable Exploration、Human Direction Loop、Historical Learning + Exploration Preservation
- 明确研究模型不自动等于 Core Feature
- 强化 Core Boundary / 核心边界
- 新增原则：Core complexity should be earned, not inherited
- 综合 GES 当前战略定义：Intent-Guided, Explainable Design Space Exploration
- 进一步明确“压缩的是设计决策搜索成本，而不是创造空间本身”

# 82. DT-001 / CS-01 / CS-02 整理归档

## 82.1 DT-001 — 第一个真实设计任务

设计任务：

> Boss Phase 2：提高 Pressure / 压迫感，同时保持 Player Agency / 玩家能动性；禁止单纯通过 HP、Damage、Raw Attack Speed 制造压力。

该任务用于第一次完整验证 GES 从理论研究进入真实游戏设计问题时的工作流。

核心工作流：

```text
Design Problem
↓
Intent Understanding
↓
Design-space Modeling
↓
Compression
↓
Core / Novel / Wildcard
↓
Candidate Generation
↓
Evaluation / Trade-off
↓
Human Direction
↓
Re-search
↓
Design Hypothesis
```

DT-001 当前定位：真实设计探索任务，尚未完成实际 Prototype / Playtest 验证。

---

## 82.2 DT-001 的主要候选方向

初始 Candidate Set：

- C — Commitment Pressure：玩家更深地投入 Basic Combo 时，承担更高未来风险。
- E — Delayed Consequence：玩家当前行为影响之后的战斗节奏。
- B — Spatial Pressure：通过空间与站位制造压力。
- CE — Commitment + Delayed Consequence：玩家自己的高 Commitment 塑造后续战斗压力。

随后通过网络/设计考古发现：成熟动作游戏的 Risk / Reward 通常更偏向“当前决策 → 近期后果”，完全隐藏、延迟较远的 Future Pressure Debt 较少见，因此 DT-001 不再直接锁定长期延迟惩罚。

当前更稳妥的研究方向是：

> Commitment 应首先改变 Player 自身的 Combat Stability / Exposure，而不是直接给 Boss 增加一个隐藏 Buff。

---

## 82.3 Shared Combat Language / 共享战斗语言

重要研究结论：

> 不同 Boss 可以拥有完全不同的战斗个性，但应尽可能共享一套底层 Combat Language / 战斗语言。

当前候选底层语言：

```text
Pressure
↓
Stability
↓
Break
↓
Vulnerability
↓
Opportunity
↓
Decision
↓
Rhythm
```

共享的是语义，不是所有参数、AI、动作或表现。

核心原则：

> **Shared Core + Diverse Expression / 共享核心 + 多样表达**

Boss 个性主要通过以下维度表达：

- Pressure Source / 压力来源
- Rhythm Grammar / 节奏语法
- Break Expression / 失稳表现
- Opportunity Type / 机会类型
- Recovery Pattern / 恢复模式

这意味着 Boss 不必为每种玩家行为单独编写一套压力逻辑，而可以更多响应通用 Combat State。

---

## 82.4 Player Pressure 与 Enemy Pressure

当前结论：

> Player Pressure 与 Enemy Pressure 不应被定义成完全相同的数值变量，也不应是两套完全割裂的系统。

更合适的抽象是：

```text
                 Combat Stability
                /                \
               /                  \
      Player Stability       Enemy Stability
            ↑                      ↑
   Player-specific          Enemy-specific
   Pressure Sources         Pressure Sources
```

更准确地说：

- **Pressure / 压力**：促使战斗实体失去当前稳定状态的作用力。
- **Combat Stability / 战斗稳定性**：一个战斗实体继续维持当前行动计划与战斗主动权的能力。
- **Break / 失稳**：当前战斗计划无法继续维持。

因此 Stability 是状态，Pressure 更接近导致状态变化的作用因素。

---

## 82.5 Combat Stability 的当前定义

当前最认可的候选定义：

> **Combat Stability = 一个战斗实体继续维持当前行动计划与战斗主动权的能力。**

它不是 HP 的替代品，也不应自动成为第二条 HP。

职责暂时区分为：

```text
HP
= 长期生存

Energy
= 能力经济

Combat Stability
= 当前战斗状态与主动权的稳定程度
```

重要警戒线：

> Stability 不应成为万能变量，不应吸收 HP、Energy、Position、Damage、胜负等不同语义。

---

# 83. CS-01 — Combat Stability 极简模型实验

## 83.1 实验目的

验证：

> 如果 Player 与 Boss 共享 Combat Stability 语义，是否仍能通过不同 Pressure Source / Rhythm / Break / Opportunity 表达明显不同的 Boss 个性，同时具有潜在复杂度复用收益？

结果：

> **CS-01 — Strong Initial PASS**

该 PASS 属于理论/结构实例化验证，不代表已经完成实际工程或玩家验证。

---

## 83.2 三种 Boss 实例化

### Heavy Boss / 重型 Boss

- Pressure Source：Impact / 冲击
- Rhythm：Delay → Peak → Recovery
- Break：较长 Vulnerability
- Opportunity：Damage Opportunity
- 核心体验：是否敢承担正面交换

### Fast Boss / 高速 Boss

- Pressure Source：Density / 密度
- Rhythm：Pulse → Pulse → Pulse
- Break：短 Vulnerability
- Opportunity：Tempo Opportunity
- 核心体验：能否在高密度节奏中保持稳定

### Counter Boss / 反击型 Boss

- Pressure Source：Exposure / 暴露
- Rhythm：Build → Delay → Counter
- Break：Position Opportunity
- Opportunity：空间/重新占位机会
- 核心体验：是否敢做深 Commitment，以及如何利用对手 Commitment

结论：

> 同一 Stability → Break → Opportunity 语义目前能够容纳明显不同的 Boss 战斗哲学。

---

# 84. CS-02 — Stability State Transition Test

## 84.1 最小状态模型

```text
Stable
↓
Pressured
↓
Unstable
↓
Break
↓
Recovering
↓
Stable
```

真正的 Stability State 暂定只有四个：

- Stable / 稳定
- Pressured / 受压
- Unstable / 不稳定
- Break / 失稳

Recovering / 恢复中定义为恢复过程，而不是新的 Stability 等级。

---

## 84.2 状态语义

### Stable
当前战斗计划可以正常执行。

### Pressured
当前计划仍可执行，但继续执行开始需要重新评估风险。

### Unstable
当前计划仍可执行，但继续维持已经明显暴露于 Break 风险。

### Break
当前战斗计划无法继续维持，主动权短暂转移并产生 Vulnerability / Opportunity。

### Recovering
通过重新建立控制、节奏、空间等条件恢复到可持续战斗状态。

---

## 84.3 Player State Transition

Player 进入更高风险状态的来源不只有 Enemy Pressure，还包括自身：

```text
Enemy Pressure
+
Commitment
+
Exposure / Position
↓
Player Stability ↓
```

重要原则：

> **Unstable 不等于不能行动。**

在 Unstable 状态中，Continue / Exit / Shift / Resolve 仍可存在，但它们的相对风险与价值发生变化。

因此 Unstable 是一个重要的 **Decision State / 决策状态**，而不仅是一个警告状态。

---

## 84.4 Break 与 Recovery

Break 不等于死亡。

更合适的通用语义：

```text
Break
↓
Vulnerability
↓
Opportunity Transfer
↓
Recovery
↓
Re-entry
```

沿用既有研究原则：

> **Recovery restores Agency before Advantage / 恢复优先恢复能动性，再恢复优势。**

Recovery 不应简单等价于“等待 X 秒”，而应包含重新建立战斗状态的过程。

---

# 85. High Commitment → Low Stability 的当前研究结论

原始问题：

> 一个玩家在 High Commitment → Low Stability 状态下，应该发生什么，才能让风险真实存在，而不变成单纯数值惩罚？

当前较强结论：

> Low Stability 的主要价值应体现在“决策空间发生变化”，而不是简单增加受到伤害的倍率。

因此：

```text
High Commitment
↓
Exposure ↑
↓
Stability ↓
↓
当前策略的安全维持成本 ↑
↓
需要 Re-evaluation
```

Low Stability 允许玩家继续行动，但：

- 继续 Commitment 的风险提高
- Recovery / Stabilize 的价值提高
- Shift / Reposition 的价值提高
- Break 的临近性提高

同时不应让 A4 变成绝对错误。

更合理的状态语义：

```text
Stable:
A4 = Risky

Pressured:
A4 = More Risky

Unstable:
A4 = Dangerous / Potentially Desperate
```

高风险 Commitment 仍可能通过高即时价值创造翻盘可能。

---

# 86. A4 与 Commitment 的当前定位

Basic Combo 保持：

```text
A1 → A2 → A3 → A4
```

暂定语义：

- A1：Opener，低 Commitment
- A2：Extender，低到中 Commitment
- A3：Extender + Setup，开始进入 Commitment Zone
- A4：Finisher，Deep Commitment

重要原则：

> Commitment Depth ≠ Combo Hit Count。

Commitment 更准确地描述：

> 玩家主动进入一个越来越难安全退出、越来越暴露于失稳风险的行动阶段的程度。

因此未来可以跨 Basic / Spell / Burst 等不同 Mechanic 实例化。

---

# 87. Future Pressure / 未来压力的地位调整

经过网络考古与 CS-01 / CS-02 讨论，原先的：

```text
A4
↓
Future Pressure
↓
Boss 下一拍更紧
```

不再作为当前默认基础模型。

它保留为 **Novel / Experimental Extension**。

当前更基础的候选路径是：

```text
A4
↓
High Commitment
↓
Player Stability / Exposure 下降
↓
Boss 根据自己的 Pressure Language 响应
```

这能减少 Boss 特殊逻辑，并让不同 Boss 利用同一 Player State 产生不同的后果。

Future Pressure 仍可作为后续实验，但不应在没有验证的情况下成为系统底层硬规则。

---

# 88. 复杂度控制的新原则

在 DT-001 / CS-01 / CS-02 中形成的当前原则：

> **One Variable → One Consequence → One Learning Loop**
>
> **一个中间变量 → 一个主要后果 → 一个学习闭环。**

相关原则：

> **Complexity Must Serve Exploration / 复杂度必须服务于探索。**

以及：

> **Shared Core + Diverse Expression / 共享核心 + 多样表达。**

系统设计应优先复用语义与状态契约，而不是为每个 Boss 创建独立规则。

---

# 89. 当前开放问题

以下内容仍未锁定：

1. Stability 是否最终采用 Gauge、分级状态、纯表现状态，或混合表达。
2. Player Stability 的恢复速度与恢复方式。
3. Boss 与 Player 是否共享完全一致的 Threshold 结构，还是仅共享状态语义。
4. Break 后 Opportunity 与 Recovery 的具体时序。
5. A4 的高 Commitment 是否需要直接改变 Stability、Exposure，或通过某个轻量中间状态表达。
6. Future Pressure 是否值得保留为短时“Commitment Consequence / 承诺余波”。

以上均属于后续 CS-03 / DT-001 Prototype 阶段的研究问题，不视为当前正式实现规则。

---

# 90. 当前阶段判断

### DT-001
**Active / In Progress**

### SC-01 Shared Combat Language
**Strong Initial PASS**

### CS-01 Combat Stability
**Strong Initial PASS**

### CS-02 Stability State Transition
**PASS，出现关键结构**

当前最重要的理论收敛为：

```text
Shared Combat Language
        ↓
Combat Stability
        ↓
Break
        ↓
Opportunity
        ↓
Decision
        ↓
Rhythm
```

Player 与 Boss 共享的是战斗稳定性语义，而不是完全相同的数值与行为。

Boss 的个性主要来自：

```text
How Pressure is Created
+
How Instability is Exploited
+
How Opportunity is Given
```

下一阶段研究方向：

> **CS-03 Recovery / Re-stabilization Test**

重点验证 Break → Recovery → Re-entry → Stable 是否能够形成真正有效的战斗循环，并与已有 WP-04B Recovery 理论合并。


---

# 91. v1.15 Current Canon Override / 当前共识覆盖说明

v1.15 在保留 v1.12～v1.14 历史研究轨迹的基础上，对 DT-001 以及 CS-01～CS-05 的当前共识进行阶段性收敛。后续阅读本文件时：

- 本节及后续新增章节代表 v1.15 的当前研究状态。
- v1.14 及更早章节中的“下一阶段 / 下一步研究”属于历史时间点描述，不应覆盖 v1.15 的当前状态。
- **Combat Stability / 战斗稳定性**目前仍是《血色觉醒》的候选核心战斗语言，不等于已经正式锁定的最终实现规则。
- **Pressure / 压力**与 **Stability / 稳定性**必须区分：Pressure 更接近导致稳定性下降的作用力；Stability 是战斗实体当前维持行动计划与战斗主动权的能力状态。
- Player 与 Enemy 共享的是 Stability / Break / Opportunity 的高层语义，不要求双方使用相同数值、阈值、UI 或行为。
- Research Model / 研究模型、Prototype Hypothesis / 原型假设、Implementation Rule / 实现规则仍保持分层，不能因为理论连续通过而提前固化实现。

---

# 92. DT-001 阶段性整理 / Phase 2 Pressure Design Task

## 92.1 Design Task

**DT-001 — Boss Phase 2 Pressure / Agency**

设计问题：

> 在不单纯提高 HP、Damage、Raw Attack Speed 的情况下，提高 Boss Phase 2 的 Pressure，同时保持 Player Agency。

当前任务状态：**Active / In Progress**。

## 92.2 原始 CE 假设的调整

早期候选：

```text
Player Commitment
↓
Future Pressure
↓
Boss 下一拍更紧
```

经过网络考古以及 CS-01～CS-05 后，该模型**不再作为基础默认模型**，保留为 Novel / Experimental Extension。

当前更基础的方向为：

```text
Player Commitment
↓
Player Exposure / Stability 改变
↓
Boss 根据自身 Pressure Language 响应
```

这样可以避免每个 Boss 都实现一套“读取 A4 / 读取玩家上一轮行为”的特殊逻辑。

## 92.3 当前 Prototype 设计原则

- A4 不应成为固定错误答案。
- High Commitment 应提高风险，同时保留高潜在价值。
- Stability 主要改变 Choice Economics / 选择经济，而不是简单改变 Choice Set / 可选动作集合。
- Unstable 不应等同于“禁止进攻”；仍应允许 Continue、Shift、Resolve、Stabilize 等不同方向。
- Recovery 应恢复 Agency 后，再恢复竞争优势。

---

# 93. Shared Combat Language / 共享战斗语言

## 93.1 核心假设

当前候选战斗底色：

```text
Pressure
↓
Stability ↓
↓
Break
↓
Opportunity
↓
Decision
↓
Rhythm
```

更完整地描述：

> 战斗双方通过不同来源的 Pressure 改变自身或对手的 Combat Stability；当稳定性无法维持时进入 Break，并发生 Opportunity 的主动权转移；玩家再通过 Decision 改变下一阶段的 Rhythm 与 Context。

## 93.2 Shared Semantics, Different Dynamics

Player 与 Enemy 不要求完全镜像。

```text
Shared Semantics
├── Stability
├── Break
├── Opportunity
└── Recovery / Re-stabilization

Different Dynamics
├── Pressure Sources
├── Thresholds
├── Break Consequences
├── Recovery Expression
└── Opportunity Expression
```

原则：

> **共享战斗语言，不共享全部数值。**

> **Shared Core + Diverse Expression / 共享核心 + 多样表达。**

## 93.3 Boss Identity

Boss 的个性优先来自：

```text
How Pressure is Created
+
How Instability is Exploited
+
How Opportunity is Given
+
How Recovery is Expressed
```

因此不同 Boss 可以共享 Stability 语义，同时保留明显不同的战斗体验。

---

# 94. Combat Stability / 战斗稳定性模型

## 94.1 当前定义

> **Combat Stability = 一个战斗实体继续维持当前行动计划与战斗主动权的能力。**

它不是 HP 的替代物，也不天然等于一条必须显示给玩家的数值条。

## 94.2 Pressure 的位置

当前推荐区分：

> **Pressure = 促使战斗实体失去当前稳定状态的作用力。**

于是：

```text
Pressure Sources
↓
Stability ↓
```

不同角色可以拥有不同 Pressure Source。

### Player 可能的 Pressure Source

- Enemy Attack
- Commitment / Exposure
- Position Risk
- Recovery Debt
- 特定 Boss Pressure

### Enemy 可能的 Pressure Source

- Basic Attack
- Sustained Pressure
- Weak Point / Vulnerability exploitation
- Position pressure
- Specific skills

这些是研究候选，不是完整实现清单。

---

# 95. CS-01 — Shared Combat Language

**状态：Strong Initial PASS**

核心发现：

1. Player 与 Boss 可以共享 Stability / Break / Opportunity 的高层语义。
2. Heavy / Fast / Counter 三种不同 Boss 可以实例化同一底层语义，同时保持不同战斗体验。
3. 统一底层状态有潜在开发复杂度优势：Boss 可以响应通用 Player State，而不必分别监听大量具体玩家行为。
4. Shared Core 不应扩展为完全镜像的 Boss / Player 系统。

关键原则：

> **底色一致不等于行为一致。**

---

# 96. CS-02 — Stability State Transition Test

**状态：PASS，出现关键结构。**

## 96.1 最小状态模型

```text
Stable
↓
Pressured
↓
Unstable
↓
Break
↓
Recovering
↓
Stable
```

其中：

- Stable：可以正常维持当前战斗计划。
- Pressured：计划仍可执行，但需要开始重新评估。
- Unstable：计划仍可执行，但继续执行已具有明显失稳风险，是核心 Decision State。
- Break：当前战斗计划无法维持，主动权发生转移。
- Recovering：重新建立稳定性的过程，不视为新的长期 Stability Tier。

## 96.2 关键原则

> **Unstable 是决策状态，不是禁行动状态。**

Unstable 仍允许：

- Continue
- Shift
- Resolve
- Reposition
- Stabilize

不同选项的相对价值发生变化，但不应机械地全部关闭。

## 96.3 Stability 的含义边界

Stability 不直接表示：

- HP
- Energy
- DPS
- Position
- Victory / Defeat

这些变量可以影响 Stability，也可能被 Stability 的变化影响，但它们不是同一个概念。

---

# 97. CS-03 — Recovery / Re-stabilization Test

**状态：Strong Initial PASS**

## 97.1 Recovery 的重新定义

> **Recovery ≠ 回满 Stability。**

当前更准确的定义：

> **Recovery = Re-stabilization / 重新建立战斗稳定性。**

并区分：

```text
Mechanical Recovery
→ 恢复可行动能力

Tactical Recovery
→ 恢复合理决策能力

Rhythmic Recovery
→ 恢复可持续战斗节奏
```

## 97.2 Recovery Contract

当前基础候选：

**B — Neutral Recovery**

```text
Break
↓
Boss 完成当前 Pressure Sequence
↓
Neutral Beat
↓
Player Re-entry
```

其定位是默认 Recovery Contract / 默认恢复契约。

其他 Recovery 形式：

- A Immediate Recovery：适合轻量敌人或低惩罚场景。
- C Position Recovery：可由空间型 / 重型 Boss 具体化。
- D Counter Recovery：适合高级 Boss，但复杂度明显更高。

## 97.3 Recovery Principle

> **Recovery restores Agency before Advantage / 恢复应先恢复能动性，再考虑恢复优势。**

进一步：

> **Break transfers initiative; Recovery restores the ability to compete for it again.**

Break 转移主动权；Recovery 让玩家重新获得争夺主动权的能力。

## 97.4 Effective Recovery Time

> 从 Break 发生，到玩家重新获得正常战斗 Agency 与 Rhythm 的主观时间。

不能简单等同于一个固定动画计时。

---

# 98. CS-04 — Stability ↔ Commitment Equilibrium Test

**状态：Strong PASS，形成关键选择原则。**

## 98.1 核心发现

Stability 不应该主要决定：

> “现在能不能做 A4。”

而应该改变：

> **“现在做 A4 是否值得承担这个风险。”**

## 98.2 Commitment 与 Stability

当前候选关系：

```text
Commitment ↑
↓
Exposure ↑
↓
Player Stability ↓
```

A4 的具体表现仍未最终锁定。

## 98.3 No Dominant Safe Strategy

目标不是让 A4 永远优于 A2，也不是让 A2 / Exit 永远优于 A4。

理想状态是：

```text
Stable
→ A4 可接受

Pressured
→ A4 风险上升

Unstable
→ A4 高风险，但在某些 Context 下仍可能高价值

Boss Critical
→ A4 / Burst 可能出现高价值兑现窗口
```

## 98.4 Choice Economics Principle

> **Stability changes choice economics, not choice existence.**

Stability 改变选择的相对经济性，而不是直接删除选择。

---

# 99. CS-05 — Stability Differential / Stability Relation Test

**状态：Strong PASS。**

## 99.1 Differential 的局限

单纯：

```text
ΔStability = Player Stability - Enemy Stability
```

不足以完整描述战斗状态。

例如：

```text
Player 90 / Enemy 50
```

与：

```text
Player 50 / Enemy 10
```

拥有相同差值，但它们不是相同的 Decision Context。

## 99.2 当前推荐概念：Stability Relation

当前更完整的研究概念：

```text
Stability Relation
├── Player Stability
├── Enemy Stability
├── Relative Advantage
└── Break Proximity
```

其中 Differential / 差值仍然是一个研究维度，而不是完整模型。

## 99.3 Stability Relation 的角色

Stability Relation 不直接决定玩家行动，而是：

> **改变不同选择的相对价值与决策偏向。**

当前典型状态：

```text
Player Stable / Enemy Unstable
→ Aggression Bias

Player Unstable / Enemy Stable
→ Recovery / Shift Bias

Player Unstable / Enemy Unstable
→ Break Race / 高张力失稳竞赛
```

这些是设计语义与研究标签，不是固定 AI 行为。

---

# 100. CS-02～CS-05 的阶段性理论收敛

当前研究链：

```text
Shared Combat Language
        ↓
Combat Stability
        ↓
Stability State Transition
        ↓
Break / Opportunity
        ↓
Recovery / Re-stabilization
        ↓
Commitment ↔ Stability
        ↓
Stability Relation
        ↓
Decision Context
        ↓
Rhythm / Context Update
```

更简化地：

```text
Pressure
↓
Stability
↓
Break
↓
Opportunity
↓
Decision
↓
Rhythm
↓
New Context
```

当前重要的战斗底层假设：

> **《血色觉醒》的战斗可以尝试围绕“双方如何维持、破坏、恢复战斗稳定性”建立共享战斗语言。**

---

# 101. 当前已确认、当前研究中、尚未锁定

## 101.1 ✅ 当前已形成强初步共识

- Shared Combat Language 具有研究价值。
- Player / Enemy 可以共享 Stability / Break / Opportunity 的高层语义。
- Boss 个性应主要来自 Pressure Source、Instability Exploitation、Opportunity Expression 与 Recovery Expression。
- Unstable 是 Decision State，而不是禁行动状态。
- Break 的核心意义是主动权转移，而非单纯 HP 惩罚。
- Recovery 的核心是 Re-stabilization，而非简单回满数值。
- Recovery 应先恢复 Agency，再恢复 Advantage。
- Stability Relation 比单独 Stability Differential 更适合作为研究概念。
- Stability Relation 应影响 Choice Economics，而不是直接决定 Choice。
- Commitment 可以作为 Player Stability 的重要影响因素。
- Stability 应作为状态语义，而不是默认的一条“第二血条”。

## 101.2 🔄 当前研究中

- Stability 的具体表达：Gauge / Tier / 表现状态 / 混合。
- Player 与 Enemy 是否共享完全相同的 Transition Contract，还是只共享语义。
- Pressure 的可量化模型与恢复模型。
- Break 的具体机会窗口与恢复时序。
- A4 如何具体映射到 Commitment / Exposure / Stability。
- Stability Relation 如何与 Energy、Position、Opportunity、Rhythm 联动。
- Stability Volatility / 稳定性波动是否具有独立设计价值。
- Stability 是否最终成为《血色觉醒》的核心战斗底层。

## 101.3 ⏳ 尚未锁定 / 不应提前实现

- Stability Gauge 的最终 UI。
- 具体数值、阈值与恢复速度。
- Player Break 的精确控制损失时间。
- Enemy Break 的具体表现模板。
- A4 的最终风险与收益参数。
- Future Pressure 是否保留为实验性 Extension。
- 任何特定 Boss 的最终 Pressure Profile。

---

# 102. 当前设计与研究原则新增整理

### Principle 08 — Shared Combat Language

> **底层语义可以共享，Boss 表达可以差异化。**

### Principle 09 — Stability is State, Pressure is Force

> **Stability 是状态，Pressure 是导致状态变化的作用力。**

### Principle 10 — Break Transfers Initiative

> **Break 的主要系统意义是主动权转移，而不只是伤害惩罚。**

### Principle 11 — Stability Changes Choice Economics

> **稳定性改变选择的相对价值，而不是直接删除选择。**

### Principle 12 — Recovery Restores Agency Before Advantage

> **恢复首先恢复竞争主动权，不保证恢复此前全部优势。**

### Principle 13 — No Dominant Safe Strategy

> **长期健康的战斗设计不应让“永远保守”成为所有上下文下的绝对优势。**

### Principle 14 — Shared Semantics, Different Dynamics

> **共享语义，不要求相同动力学、数值和表现。**

这些原则目前属于 GES / 《血色觉醒》研究原则；除非后续实测继续支持，否则不自动等同于正式产品规则。

---

# 103. 下一阶段研究方向

### CS-06 — Stability Volatility / 稳定性波动实验

核心问题：

> 相同的 Stability Level 是否因为“进入这一状态的速度、持续时间、最近变化方向”不同，而产生不同的玩家体验和决策倾向？

重点比较：

```text
Stable → Unstable（快速失稳）

vs.

Stable → Pressured → Unstable（渐进失稳）
```

以及：

```text
长期 Unstable
vs.
刚刚进入 Unstable
```

研究目标不是增加一个新的资源，而是判断：

> **Stability Level + Stability Relation 是否还需要一个 Temporal / 动态维度。**

---

# 104. 版本变更记录

### v1.14 → v1.15

本版本完成一次 DT-001 / Combat Stability 阶段性整理：

1. 将 DT-001 从单一 Boss Phase 2 方案研究，整理为 Shared Combat Language → Combat Stability 的连续研究链。
2. 将 Pressure 与 Stability 的语义边界正式分开：Pressure = 作用力；Stability = 战斗状态。
3. 整理并纳入 CS-03 Recovery / Re-stabilization、CS-04 Stability ↔ Commitment Equilibrium、CS-05 Stability Relation。
4. 将 Recovery 从“恢复数值”提升为 Re-stabilization / Agency Restoration 问题。
5. 将 Stability Relation 确认为比单纯 Stability Differential 更完整的研究概念。
6. 明确 Unstable 是 Decision State，而不是禁止行动状态。
7. 明确 Stability 改变 Choice Economics，而非直接删除 Choice。
8. 明确 A4 → Future Pressure → Boss 下一拍更紧不再是当前基础模型，仅保留为 Novel / Experimental Extension。
9. 新增 Shared Combat Language、Stability is State, Pressure is Force、Break Transfers Initiative、No Dominant Safe Strategy 等阶段性原则。
10. 下一研究方向更新为 **CS-06 Stability Volatility**。

---

# 105. 当前恢复语句

推荐恢复语句：

> **继续 GES-Master-Context v1.15，进入 CS-06 Stability Volatility。**

或更具体：

> **继续《血色觉醒》的 Combat Stability 研究，从 CS-06 开始。**

如果需要回到 DT-001 原型设计：

> **继续 DT-001，在 Combat Stability 语言下重新定义 A4 的 Commitment / Exposure / Reward。**

---

# 106. v1.16 Current Milestone / 当前阶段里程碑

本版本不再继续扩展 Combat Stability 的研究维度，而是对 CS-01～CS-08 做阶段性收口，并将研究结果压回 DT-001。

当前研究链：

```text
DT-001
↓
Shared Combat Language
↓
Combat Stability
↓
CS-01 Shared Combat Language Instantiation
↓
CS-02 Stability State Transition
↓
CS-03 Recovery / Re-stabilization
↓
CS-04 Stability ↔ Commitment Equilibrium
↓
CS-05 Stability Relation
↓
CS-06 Stability Volatility / Dynamics
↓
CS-07 Unstable Commitment Success
↓
CS-08 Opportunity Conversion
↓
DT-001 Stability-Driven Combat Loop Prototype
```

上述链条代表研究轨迹，不代表每个概念都必须成为独立软件模块。

---

# 107. Combat Stability 阶段性总模型

当前最重要的语义模型为：

```text
Pressure / 压力作用
        ↓
Combat Stability / 战斗稳定性
        ↓
Instability / 不稳定
        ↓
Break / 失稳、破防
        ↓
Opportunity / 战斗机会
        ↓
Decision / 决策
        ↓
Conversion / 机会转化
        ↓
Recovery / 重新稳定
        ↓
Re-entry / 重返战斗
        ↓
New Context / 新上下文
```

进一步区分：

```text
Pressure = 导致战斗稳定性下降的作用力
Stability = 当前战斗状态
Break = 当前战斗计划/战斗稳定性无法继续维持
Opportunity = 主动权转移后可被利用的战斗窗口
Recovery = 重新获得参与、决策和竞争主动权的过程
```

当前不将 Stability 解释为第二条 HP。

---

# 108. Player / Enemy Shared Combat Language

当前阶段性结论：

> Player 与 Enemy 应共享 Combat Stability / Break / Opportunity 的高层语义，但不要求共享完全相同的数值、阈值、来源、动力学或表现。

结构：

```text
                 Combat Stability
                   /          \\
                  /            \\
             Player            Enemy
                ↓                 ↓
       Player-specific      Enemy-specific
       Pressure Sources     Pressure Sources
                ↓                 ↓
           Stability State / Transition
                ↓                 ↓
               Break → Opportunity
```

核心原则：

> **Shared Semantics, Different Dynamics / 共享语义，不同动力学。**

Boss 的主要个性来源暂定为：

1. **How Pressure is Created / 如何制造压力**
2. **How Instability is Exploited / 如何利用失稳**
3. **How Opportunity is Expressed / 如何表达机会**
4. **How Recovery is Expressed / 如何表达恢复**

---

# 109. CS-03 — Recovery / Re-stabilization 阶段性结论

CS-03 研究了 Break 后如何恢复。

当前结论：

> **Recovery should restore Agency before Advantage / 恢复应该先恢复能动性，而不是恢复此前全部优势。**

Recovery 的三个层级：

```text
Mechanical Recovery / 机械恢复
→ 恢复基本控制能力

Tactical Recovery / 战术恢复
→ 恢复可行的行动与决策空间

Rhythmic Recovery / 节奏恢复
→ 重新进入可理解的战斗节奏
```

当前基础 Recovery Contract 倾向：

```text
Break
↓
Opponent completes immediate pressure
↓
Neutral Beat / 中性拍
↓
Player Re-entry / 玩家重返
```

Position Recovery / 位置恢复、Counter Recovery / 反击恢复可作为 Boss-specific Expression / Boss 特定表达，而不是默认全局规则。

阶段性状态：**Strong Initial PASS**。

---

# 110. CS-04 — Stability ↔ Commitment Equilibrium 阶段性结论

CS-04 研究稳定性下降后，玩家是否仍有多个合理选择。

当前核心结论：

> **Stability 应改变 Choice Economics / 选择的相对价值，而不是直接删除 Choice / 选择。**

因此：

```text
Stable
→ 多种选择都较合理

Pressured
→ Commitment 风险开始明显上升

Unstable
→ 安全解减少，但高风险高价值选择仍应存在

Break
→ 当前行动计划终止，主动权转移
```

尤其：

> **Unstable ≠ 只能撤退。**

在合适的 Enemy State / Opponent Context / 对手上下文中，继续 Commitment 或 Burst 可以成为合理选择。

阶段性状态：**Strong Initial PASS**。

---

# 111. CS-05 — Stability Relation 阶段性结论

CS-05 研究 Player 与 Enemy 稳定性之间的关系。

当前结论：

> 单纯的 Stability Differential / 稳定性差值不足以描述完整战斗上下文。

需要至少区分：

```text
Player Stability / 玩家稳定状态
Enemy Stability / 敌方稳定状态
Stability Relation / 双方稳定性关系
Break Proximity / 接近失稳程度
```

典型关系：

| Player | Enemy | 倾向性语境 |
|---|---|---|
| Stable | Stable | Setup / 建立 |
| Stable | Pressured | Pressure Advantage / 施压优势 |
| Stable | Unstable | Aggression Window / 进攻窗口 |
| Pressured | Stable | Recovery Bias / 恢复偏向 |
| Pressured | Unstable | Conditional Commitment / 条件性承诺 |
| Unstable | Stable | Recovery Pressure / 恢复压力 |
| Unstable | Unstable | Break Race / 失稳竞赛 |

以上描述的是 Decision Context / 决策上下文与偏向，不是自动决策规则。

阶段性状态：**Strong Initial PASS**。

---

# 112. CS-06 — Stability Volatility / Dynamics 阶段性结论

CS-06 验证：

> 相同的当前 Stability Level，如果形成路径不同，可能产生不同的感知和决策意义。

研究对比：

```text
Gradual Erosion / 渐进侵蚀
Sudden Shock / 突然冲击
Oscillation / 反复波动
Recovery Trend / 恢复趋势
```

阶段性结论：

> **Stability is not only a state; it has a trajectory / 稳定性不仅是状态，也具有变化轨迹。**

但为控制复杂度：

> **Volatility / 波动率、Amplitude / 幅度、Frequency / 频率、Trend / 趋势等不作为第一版独立核心变量。**

更适合作为：

> **Transition History / 状态变化历史的分析属性。**

当前核心层仍保持：

```text
Current State + State Transition
```

阶段性状态：**Strong Initial PASS**。

---

# 113. CS-07 — Unstable Commitment Success 阶段性结论

CS-07 研究玩家处于 Unstable / 不稳定状态时，继续 High Commitment / 高承诺并成功的意义。

当前结论：

> **成功的绝境承诺不应主要通过额外资源奖励来表达，而应通过改变 Stability Relation / 稳定性关系来表达。**

典型结构：

```text
Player Unstable
+
Enemy Unstable / Critical
        ↓
High Commitment
        ↓
Successful Conversion
        ↓
Enemy Break
        ↓
Opportunity
```

因此：

> **Desperate Commitment / 绝境承诺 = 在自身稳定性已经不足时，为改变对手状态并重新夺回主动权而主动承担高 Commitment。**

当前避免：

- 独立 Desperate Meter / 绝境计量条
- 独立 Desperate Buff / 绝境增益
- 自动大量恢复 Stability
- 自动巨额资源奖励

核心原则：

> **High Risk should convert into State Advantage, not arbitrary reward / 高风险更适合兑换状态优势，而不是凭空奖励。**

阶段性状态：**Strong Initial PASS**。

---

# 114. CS-08 — Opportunity Conversion 阶段性结论

CS-08 研究 Break 后获得的 Opportunity 如何转化为真正收益。

当前结论：

> **Break grants opportunity, not victory / 破防给予机会，而不是胜利。**

以及：

> **Opportunity grants access, not automatic reward / 机会给予兑现资格，而不是自动奖励。**

基本结构：

```text
Break
↓
Opportunity
↓
Player Decision
↓
Conversion
↓
Advantage
```

不同 Boss 可以拥有不同 Opportunity Expression：

```text
Heavy Boss
→ Damage Opportunity / 伤害机会

Fast Boss
→ Tempo Opportunity / 节奏机会

Counter Boss
→ Position Opportunity / 位置机会
```

因此 Opportunity 继续作为 Shared Semantic / 共享语义，而具体兑现方式属于 Boss 表达层。

阶段性状态：**Strong Initial PASS**。

---

# 115. Combat Stability 的复杂度边界

经过 CS-01～CS-08，当前明确不继续增加理论变量。

第一版 Core / 核心只保留：

```text
Combat Stability
├── State / 当前状态
├── State Transition / 状态变化
└── Relation / 双方关系
```

以下保持为 Research Analysis / 研究分析维度，而不是必须独立实现的系统：

- Volatility / 波动
- Trend / 趋势
- Amplitude / 幅度
- Frequency / 频率
- Differential / 差值
- Belief / 信念
- Prediction / 预测
- Knowledge / 知识

原则：

> **Research Layer can describe more than Core implements / 研究层可以比核心实现更复杂。**

以及：

> **Core complexity should be earned, not inherited / 核心复杂度必须通过实际价值获得，而不能继承研究层复杂度。**

---

# 116. DT-001 当前收敛模型

DT-001 原始问题：

> Boss Phase 2 如何提高 Pressure / 压迫感，同时保持 Agency / 玩家能动性，并且不依赖简单提高 HP、Damage、Raw Attack Speed？

经过 Combat Stability 阶段研究后，当前更基础的设计假设变为：

```text
Player Commitment
↓
Exposure
↓
Player Stability becomes more vulnerable
↓
Enemy Pressure interacts with that state
↓
Player / Enemy Stability Relation changes
↓
Break
↓
Opportunity
↓
Decision / Conversion
↓
Recovery / Re-entry
```

这里的关键变化：

> **不再默认通过“玩家上一轮贪得越深 → Boss 下一拍直接获得隐藏压力”制造 Phase 2。**

原来的：

```text
A4
↓
Future Pressure
↓
Boss 下一拍更紧
```

仍保留为：

> **Novel / Experimental Extension / 新颖实验扩展**

而当前 Core Candidate / 核心候选为：

```text
A4
↓
High Commitment
↓
High Exposure
↓
Player Stability risk ↑
```

Boss 不需要监听“A4”这一具体动作，而可以根据通用 Player State / 玩家状态进行响应。

---

# 117. DT-001 第一版原型的边界

为了防止研究继续膨胀，DT-001 Prototype v0.x 暂时只验证：

### A1 / A2 / A3 / A4

```text
A1 = Opener / 起手
A2 = Extender / 延展
A3 = Commitment Entry / 进入承诺
A4 = Deep Commitment + Finisher / 深度承诺 + 收尾
```

### 玩家层

```text
Commitment
→ Exposure
→ Stability Context
```

### 敌方层

```text
Pressure Source
→ Enemy Stability
→ Break
→ Opportunity
```

### 决策层

```text
Continue
Shift
Resolve
Stabilize / Reposition
```

### 原型暂不实现

- 多套独立 Pressure 系统
- 长期 Future Pressure
- 独立 Desperate 系统
- 复杂 Volatility 参数
- 大量 Boss-specific Exceptions / Boss 特例
- 自动化 AI 调参系统
- 完整 Energy Economy 平衡

---

# 118. Combat Stability 研究阶段总原则

本阶段形成的核心原则汇总：

### Principle 08 — Shared Combat Language

> **底层语义可以共享，Boss 表达可以差异化。**

### Principle 09 — Stability is State, Pressure is Force

> **Stability 是状态，Pressure 是导致状态变化的作用力。**

### Principle 10 — Break Transfers Initiative

> **Break 的主要系统意义是主动权转移，而不只是伤害惩罚。**

### Principle 11 — Stability Changes Choice Economics

> **稳定性改变选择的相对价值，而不是直接删除选择。**

### Principle 12 — Recovery Restores Agency Before Advantage

> **恢复首先恢复竞争主动权，不保证恢复此前全部优势。**

### Principle 13 — No Dominant Safe Strategy

> **长期健康的战斗设计不应让“永远保守”成为所有上下文下的绝对优势。**

### Principle 14 — Shared Semantics, Different Dynamics

> **共享语义，不要求相同动力学、数值和表现。**

### Principle 15 — Break Grants Opportunity, Not Victory

> **破防给予机会，而不是直接给予胜利。**

### Principle 16 — Risk Changes State, Not Merely Number

> **高风险应优先改变战斗状态与决策结构，而不只是增加或减少一个数字。**

以上原则目前属于研究阶段原则，不自动等同于最终产品规则。

---

# 119. Combat Stability 研究阶段状态

### ✅ Strong Initial PASS / 强初步通过

- CS-01 Shared Combat Language
- CS-03 Recovery / Re-stabilization
- CS-04 Stability ↔ Commitment Equilibrium
- CS-05 Stability Relation
- CS-06 Stability Volatility / Dynamics
- CS-07 Unstable Commitment Success
- CS-08 Opportunity Conversion

### ✅ PASS / 通过，出现关键结构

- CS-02 Stability State Transition

### ⚠️ 尚未完成真实玩家验证

上述 PASS 均属于：

> 理论推演、设计模拟与概念压力测试层面的结果。

尚未等价于：

> 实际玩家实验、可玩性验证或最终产品成立。

---

# 120. Combat Stability 阶段正式收口

经过 CS-01～CS-08，当前决定：

> **暂停继续扩展 Combat Stability Research Tree / Combat Stability 研究树。**

原因：

1. Shared Combat Language 已完成初步跨 Boss 实例化验证。
2. Player / Enemy Stability 的共同语义已形成。
3. Recovery、Commitment、Stability Relation、Dynamics、Opportunity Conversion 已形成闭环。
4. 继续增加独立理论维度的边际价值开始下降。
5. 当前最重要的未知已经从“理论是否能解释”转向“原型是否真正好玩、是否降低实际开发复杂度”。

因此下一阶段不新增 CS-09 等理论模块。

---

# 121. 下一阶段：DT-001 Prototype Specification

下一阶段正式回到真实设计任务：

> **DT-001 — Stability-Driven Combat Loop Prototype / 以战斗稳定性驱动的战斗循环原型**

原型将围绕：

```text
Basic Combo
→ Commitment
→ Exposure
→ Stability
→ Break
→ Opportunity
→ Decision
→ Recovery
→ Re-entry
```

重点验证四件事：

1. A1/A2/A3/A4 的 Commitment 曲线是否自然。
2. Exposure → Stability 的关系是否比直接扣数值更有意义。
3. Player / Enemy Shared Combat Language 是否真的减少 Boss 特殊逻辑。
4. Stability 是否创造“聪明地冒险”，而不是单纯训练玩家保守。

### Prototype 成功标准

> 玩家能够理解：深度 Commitment 会把自己放入更高风险状态；在不同 Stability Relation / Context 下，不同 Commitment、Shift、Resolve 选择具有不同的合理性；Break 后玩家失去的是主动权而不是整个战斗资格，并能够通过 Recovery 重新参与竞争。

---

# 122. 当前最新恢复语句

推荐恢复语句：

> **继续 GES-Master-Context v1.16，进入 DT-001 Prototype Specification。**

或：

> **继续《血色觉醒》的 Stability-Driven Combat Loop Prototype。**

当前研究原则：

> **不再继续扩张 Combat Stability 理论，先把已有结论做成可测试原型。**

---

# 123. 研发方法论阶段转折：Game ↔ GES 双向校正

经过 DT-001 与 Combat Stability 连续研究，本阶段正式形成新的研发方法论共识：

> **GES 不应只由理论向游戏输出；真实游戏原型、实现限制与实际游玩结果必须反过来教育 GES。**

原有单向理解：

```text
GES Theory
↓
Game Design
```

升级为双向循环：

```text
              GES Research
                   ↓
             Design Hypothesis
                   ↓
            《血色觉醒》Prototype
                   ↓
              Playtest / Play
                   ↓
             Real Evidence
                   ↓
        Confirm / Reject / Modify
                   ↓
              GES Knowledge
                   ↓
             新一轮设计假设
```

这不是单纯的“测试阶段”，而是 GES 知识生产方式的正式变化。

---

# 124. Research Expansion Freeze / 研究扩张暂冻

当前决定：

> **暂时停止继续扩展 Combat Stability Research Tree。**

原因不是 Combat Stability 已被证明为最终正确，而是其理论研究已经足够支持第一版原型；继续增加抽象概念的边际价值暂时低于实际验证价值。

现阶段不主动新增：

- CS-09
- CS-10
- CS-11
- 新的 Stability 子系统
- 为理论完整性而增加的额外状态变量

除非实际原型暴露出：

> **现有模型无法解释的重要设计问题。**

---

# 125. Theory Complexity ≠ Game Complexity / 理论复杂度不等于游戏复杂度

正式区分：

### GES Research Layer / GES 研究层

可以包含复杂概念，用于：

- 比较
- 解释
- 分析
- 搜索
- 假设生成

### Game Core / 游戏核心

只保留经过实际设计价值验证、且值得增加实现复杂度的内容。

原则：

> **Research Layer 可以复杂；Game Core 必须被实际价值证明。**

因此，研究中出现：

- Stability Relation
- Stability Dynamics
- Desperate Commitment
- Opportunity Conversion
- Future Pressure

并不意味着《血色觉醒》必须全部实现。

---

# 126. Need Before Abstraction / 先有需求，再做抽象

新的 GES 研发原则：

> **不要因为一个理论概念漂亮、完整或具有泛化潜力，就自动把它加入 GES Core 或游戏 Core。**

推荐路径：

```text
Real Design Problem
↓
Repeated / Important Need
↓
Useful Abstraction
↓
Experiment
↓
Evidence
↓
GES Core / Game Core（视结果决定）
```

而不是：

```text
Interesting Idea
↓
Add Module
```

---

# 127. Evidence-driven Growth / 证据驱动增长

GES 后续发展原则正式调整为：

> **GES 应由真实设计问题和真实证据驱动增长，而不是由理论自身不断繁殖驱动增长。**

其中：

- 理论提出可验证假设。
- 游戏原型暴露现实约束。
- 实际体验发现理论遗漏、错误或过度抽象。
- 只有经过验证的知识才逐步进入更稳定的 GES 知识层。

这意味着：

> **游戏不是 GES 的被测试对象，同时也是 GES 的知识来源。**

---

# 128. 《血色觉醒》作为第一实验场的重新定位

《血色觉醒》当前不承担：

> “一次性证明 GES 全部正确”。

而承担：

> **为 GES 提供真实设计问题、实现约束、游玩证据与反例。**

因此其价值包括两部分：

1. 作为 GES 的设计实验场。
2. 作为 GES 理论的现实校正器。

未来加入其他游戏时，重点不是为了填满 GES 的理论目录，而是寻找：

> 哪些知识在不同游戏中仍然稳定成立。

---

# 129. Game First Feedback / 游戏优先反馈原则

未来研发出现理论与实际冲突时，默认流程：

```text
Theory Prediction
↓
Prototype Result
↓
Conflict
↓
Investigate
```

不能因为：

> 理论已经写得很完整

就强迫游戏按照理论实现。

可能的结果包括：

- 理论正确，但实现方式不合理。
- 理论过度抽象。
- 理论遗漏重要上下文。
- 理论只在部分游戏成立。
- 游戏出现了新的、值得加入 GES 的现象。

因此：

> **反例不是失败，而是 GES 的重要知识来源。**

---

# 130. 当前 GES × 《血色觉醒》研发阶段

当前阶段正式调整为：

```text
Theory / Architecture / Research
        ↓
DT-001 Design Hypothesis
        ↓
Minimal Prototype
        ↓
Actual Play
        ↓
Evidence
        ↓
Theory Re-evaluation
```

GES 当前重点不再是继续扩大理论覆盖面，而是验证：

> **已有理论是否真的能够降低设计探索成本、提高解释能力，并帮助形成更有效的游戏原型。**

---

# 131. DT-001 当前收口状态

DT-001 已从：

> Boss Phase 2 Pressure 机制研究

升级为：

> **Stability-Driven Combat Loop Prototype / 以战斗稳定性驱动的战斗循环原型。**

当前候选核心循环：

```text
Commitment
↓
Exposure
↓
Pressure
↓
Stability
↓
Break
↓
Opportunity
↓
Decision
↓
Conversion
↓
Recovery
↓
Re-entry
↓
New Context
```

当前并不要求全部机制同时实现。

Prototype 的原则：

> **以最小可验证闭环为目标，而不是一次实现全部理论。**

---

# 132. DT-001 下一阶段任务

下一阶段不再新增 Combat Stability 理论模块。

直接进入：

> **DT-001 Prototype Specification / DT-001 原型规格定义**

优先确定：

1. Basic Combo A1/A2/A3/A4 的 Commitment 结构。
2. Commitment → Exposure 的最小表达。
3. Stability → Break 的最小可感知实现。
4. Break → Opportunity 的最小转化规则。
5. Recovery → Re-entry 的最小闭环。
6. 玩家是否能够在不同 Context 下产生不同合理选择。

所有内容优先以：

> **最少规则 + 可观察结果 + 可实际测试**

为原则。

---

# 133. Current Research Boundary / 当前研究边界

### 已有较强理论支持，但仍需游戏验证

- Shared Combat Language
- Combat Stability
- Player / Enemy Stability 共享语义
- Stability Relation
- Recovery restores Agency before Advantage
- Commitment → Exposure
- Break → Opportunity
- Opportunity is Choice
- Desperate Commitment
- Stability Dynamics

### 暂不进入核心实现

- 显式 Stability Volatility 数值
- 复杂 Future Pressure 系统
- 为每个 Boss 定制独立 Stability 系统
- 多层 Desperate 系统
- 复杂 Opportunity Conversion 子系统

### 当前最高优先级

> **真实 Prototype Evidence / 真实原型证据**

---

# 134. 阶段总结

从 GES-Master-Context v1.12 至当前阶段，研究已经从：

> GES 能做什么？

逐步进入：

> GES 如何真正帮助一款游戏？

又进一步进入：

> **一款真实游戏如何反过来塑造 GES？**

当前正式形成：

> **GES → Game → Evidence → GES**

这一闭环作为后续研发方法论的核心方向。

最终目标不是让 GES 理论越来越大，而是：

> **让 GES 在真实设计问题中越来越有用，同时让游戏保留不被理论绑架的自由。**

---

# 135. 当前恢复语句

推荐恢复语句：

> **继续 GES-Master-Context v1.17，进入 DT-001 Prototype Specification。**

或：

> **开始《血色觉醒》的 Stability-Driven Combat Loop 最小原型设计。**

当前明确原则：

> **先做游戏，再让游戏教育 GES；除非真实原型提出新的重大问题，否则暂不继续扩张 Combat Stability 理论。**

