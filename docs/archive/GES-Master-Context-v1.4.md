# GES-Master-Context
## v1.3 — 《血色觉醒》核心战斗生态与能量经济候选

> 文档性质：GES 理论研究上下文，不是软件版本。
> 当前阶段：Theory / Architecture / Research（理论研究 / 架构探索阶段）
> 当前游戏案例：《血色觉醒》
> 开发引擎：Godot
> 计划开发语言：Node.js
> 持久化数据库：PostgreSQL（当前方向）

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
