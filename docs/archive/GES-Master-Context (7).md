# GES-Master-Context
## v1.0 — Combat Experience Exploration Framework

### 项目
《破咒剑士》

### 系统
Game Experience System（游戏体验系统，GES）

### 当前阶段
**Concept / Architecture / Combat Parameter Archaeology**
概念设计 / 架构研究 / 战斗参数考古

### 当前状态
**高速连招型核心模型基本收敛，准备进入重量冲击型交叉验证。**

---

# 0. 项目根本目标

GES 的目标不是：

> 让 AI 自动制作游戏。

也不是：

> 让 AI 复制某一个游戏。

而是：

> **建立一个帮助游戏设计者探索“游戏体验答案空间”的系统。**

第一应用对象：

> 《破咒剑士》

第一研究领域：

> Combat / 战斗

当前重点：

> Attack / 单次攻击 + Combat Flow / 战斗流

---

# 1. 核心哲学

## 1.1 AI 不负责最终设计

AI：

- 理解
- 分析
- 翻译
- 提出候选
- 解释
- 评价
- 帮助探索

人：

- 定义目标
- 给出方向
- 判断实际表现
- 接受
- 否决
- 最终决定

核心原则：

> **AI 帮助探索答案空间，而不是替设计师决定答案。**

---

# 2. GES 的完整闭环

```text id="sj7x9p"
Reference
参考

↓

Analysis
分析

↓

Representation
表现表示

↓

Context
上下文

↓

Objective
目标

↓

Search
搜索

↓

Candidate
候选

↓

Godot Simulation
Godot演绎

↓

AI Evaluation
AI评价

+

Human Evaluation
人工评价

↓

Human Decision
人工决定

↓

Experiment Result
实验结果

↓

Knowledge
知识

↓

Next Search
下一轮探索
```

---

# 3. Attack 与 Combat Flow 双层架构

正式确定：

```text id="n4w8a1"
Combat System
│
├── Attack
│   单次攻击
│
└── Combat Flow
    战斗流
```

---

## Attack / 单次攻击

回答：

> **“这一招本身打起来怎么样？”**

主要包含：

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

## Combat Flow / 战斗流

回答：

> **“这一招如何进入下一招，以及整个战斗中玩家有哪些连续选择？”**

主要包含：

- Input Buffer / 输入缓冲
- Cancel / 取消
- Transition / 状态衔接
- Chain / 连锁
- Branch / 分支
- Control / 控制权
- Recovery / 恢复
- Action Priority / 动作优先级
- Target Correction / 目标修正
- Action Graph / 动作关系图
- Transition Contract / 衔接契约

---

# 4. Attack Feel 与 Combat Feel

核心原则：

> **Attack Feel ≠ Combat Feel**

单个技能优秀，不代表：

> A → B → C

整体流畅。

因此：

```text id="qj0kvi"
Combat Experience
=
Attack Feel
+
Combat Flow
```

---

# 5. Combo 的重新定义

当前不把 Combo / 连招视为完全独立系统。

定义倾向：

> **Combo 是 Action Graph / 动作关系图的一种运行结果。**

重点对象：

> Action Graph / 动作关系图

而不是固定连招表。

---

# 6. Transition Contract / 衔接契约

Action 除了定义自身：

> 如何执行。

还需要定义：

> **可以怎样进入其他动作。**

例如：

```text id="u6s8m9"
Attack A

Can Transition To:
- Attack B
- Attack C
- Dodge
- Skill X

Conditions:
- minimum time
- hit confirm
- input buffer
- resource
- state
```

正式数据结构尚未确定。

---

# 7. Action Neighborhood / 动作邻域

Solver / 求解器不默认搜索整个 Combat Graph。

例如：

```text id="1f4q7e"
A
├── B
├── C
└── Dodge
```

修改 A：

> 优先只检查 A 周围直接受影响的动作。

如果影响进一步传播，再扩大范围。

目标：

> 防止全局组合爆炸。

---

# 8. Dependency / 依赖

当前采用三级概念：

## Hard Dependency / 硬依赖

必须满足。

例如：

```text id="v8t0s4"
Recovery >= 0
Hit Window <= Attack Duration
```

由确定性程序处理。

---

## Soft Dependency / 软依赖

属于建议和搜索倾向。

例如：

```text id="p2w5k7"
Charge ↑
→ Energy Compression 建议 ↑
```

主要由 Solver 处理。

---

## Experience Relationship / 体验关系

例如：

```text id="u8m5d2"
Hit Stop ↑
→ Weight ↑
→ Flow 可能 ↓
```

主要结合：

- AI
- Evaluation
- Historical Knowledge
- Human Feedback

处理。

---

# 9. Combat Parameter Archaeology / 战斗参数考古

目标：

> **不是找到所有游戏内部变量，而是找到所有可能影响玩家可感知体验的变量。**

参数必须优先经过：

### P-C-R Test

**Perceptibility / 可感知性**

玩家是否能明显感受到？

**Controllability / 可控性**

系统能否稳定修改？

**Relevance / 相关性**

是否经常影响目标体验？

三个维度都高：

> 才有资格成为 Design Control / 设计控制。

---

# 10. 参数层级

当前采用：

```text id="m2n8ra"
Experience Intent
体验意图
        ↓
Contextual Objective
上下文目标
        ↓
Flow Role / Search Prior
战斗流角色 / 搜索先验
        ↓
Design Control Parameter
设计控制参数
        ↓
Runtime Parameter
运行时参数
        ↓
Godot Implementation
Godot实现
```

重要原则：

> **设计语言不应被底层实现绑架。**

---

# 11. Composite Parameter / 复合参数

经过多轮压力测试后正式重新定义：

> **Composite Parameter 不是固定底层参数集合，而是高层语义控制/搜索入口。**

它不是：

- 固定公式
- 固定权重
- 一对一映射
- 固定底层参数列表

核心原则：

> **Composite Parameter 是 Search Target / 搜索目标，而不是固定公式。**

---

# 12. Contextual Objective / 上下文目标

这是当前对 Composite Parameter 更准确的抽象。

定义：

> **在特定上下文中，希望某个体验或设计维度朝特定方向变化。**

完整表达：

```text id="8r2y1m"
Objective
+
Context
+
Flow Role
+
Constraints
+
Current State
```

例如：

```text id="l7q5c9"
Objective:
Transition Responsiveness ↑

Context:
Role = Extender
Action = Ground Melee

Constraints:
Recovery >= 0.20s
```

---

# 13. Context / 上下文分层

防止 Context Explosion / 上下文爆炸。

## 必要 Context

- Action
- Flow Role
- Current State

## Relevant Context / 相关上下文

仅在确实影响搜索时加入：

- Weapon
- Enemy
- Environment
- Resource

## Optional Context / 可选上下文

只有高级搜索才加入。

原则：

> **不是知道得越多越好，而是只加入与当前目标有关的信息。**

---

# 14. Objective Priority / 目标优先级

多个目标可能同时存在。

例如：

```text id="q7w4p3"
Transition = Priority 1
Impact = Priority 1
Readability = Priority 2
```

系统必须允许：

> 多个目标处于同一优先级。

同时支持：

- Priority / 优先级
- Target / 目标
- Range / 范围
- Tolerance / 容忍度
- Locked Parameters / 锁定参数

---

# 15. Search Prior / 搜索先验

Flow Role 不是固定参数模板。

而是：

> **告诉 Solver 应该优先探索什么区域。**

例如：

```text id="b4u9e7"
Extender
```

可能偏向：

- Transition 高
- Recovery Efficiency 高
- Control 高
- Branching 中高
- Impact 中

但这些不是硬规则。

---

# 16. Flow Role / 战斗流角色

当前基础角色：

- Opener / 起手
- Extender / 延展
- Finisher / 收尾
- Mobility / 机动
- Defensive / 防御
- Counter / 反击

支持：

```text id="3q7t2n"
Primary Role
+
Secondary Role
```

例如：

```text id="w4p8k3"
Primary:
Extender

Secondary:
Mobility
```

---

# 17. Flow Role 的设计意义

Flow Role 不只是分类。

它可以用于：

### Candidate Generation / 候选生成

“我需要一个 Extender。”

### Flow Analysis / 战斗流分析

“当前技能组是不是缺少 Extender？”

### Skill Set Design / 技能组设计

“当前技能职责是否失衡？”

因此：

> **Flow Role 可以成为技能组设计的基本组织方式。**

---

# 18. Flow Role Coverage / 战斗流角色覆盖

系统未来可以统计：

```text id="j3x9v7"
Opener × 4
Extender × 2
Finisher × 5
Mobility × 1
Defensive × 0
Counter × 0
```

然后提醒：

> 当前技能组可能缺少某类战斗职责。

注意：

> 这是 Advisory / 建议，不是 Hard Constraint / 硬约束。

---

# 19. Flow Role 与 Objective 的关系

经过压力测试确认：

> **Flow Role 与 Contextual Objective 是 Many-to-Many / 多对多关系。**

同一个 Objective 在不同角色下：

> 可以对应完全不同的底层实现。

同一个 Role：

> 也可以使用多个不同 Objective。

---

# 20. Search Route / 搜索路线

一个 Objective 可以有多条实现路线。

例如：

```text id="e4q8v7"
Transition Responsiveness
│
├── Timing Route
├── Input Route
├── Animation Route
└── State Route
```

其中：

### Timing Route

- Recovery
- Cancel Window
- Transition Time

### Input Route

- Input Buffer
- Queue Window
- Acceptance Window

### Animation Route

- Blend
- Pose Transition
- Blend Curve

### State Route

- Partial Cancel
- Conditional Transition
- Earlier State Transition

Solver 可以：

- 单独搜索一条路线
- 多路线组合

---

# 21. Modification Cost / 修改代价

参数具有“改变其他设计的潜在成本”。

例如：

```text id="7w4f6q"
Input Buffer      低
Cancel Window     低
Blend             中
Recovery          中高
Motion Speed      高
Attack Identity   极高
```

这里的成本不是金钱。

指：

> **参数变化可能影响已有设计多少。**

Solver 应优先使用：

> 低 Modification Cost 的方案。

---

# 22. Forbidden Route / 禁止搜索路线

设计者可以明确：

> 某些实现方式不允许进入搜索空间。

例如：

```text id="k8m5p4"
Extender

Transition ↑

Forbidden:
Global Input Buffer
```

Solver 不得使用该路线。

---

# 23. Design Tension / 设计张力

多个 Objective 可能冲突。

例如：

```text id="x6y0b2"
Transition ↑
Impact ↑
```

可能产生：

```text id="n4j8c9"
Transition ↑
→ Recovery ↓

Impact ↑
→ Hit Stop ↑
→ Recovery 可能 ↑
```

这不是 Solver 错误。

系统应该识别为：

> **Design Tension / 设计张力**

然后生成不同权衡候选。

---

# 24. Candidate / 候选方案

Candidate 不再只是参数集合。

完整对象：

```text id="m7c1p9"
Candidate
│
├── Hypothesis
│   设计假设
├── Objective
│   目标
├── Context
│   上下文
├── Strategy
│   策略
├── Flow Role
│   战斗流角色
├── Parameter Changes
│   参数变化
├── Expected Effects
│   预期效果
└── Risk
    风险
```

核心原则：

> **Candidate 必须能够说明“为什么值得尝试”。**

---

# 25. Hypothesis / 设计假设

新增核心概念：

> 每个 Candidate 最好带有一个可验证的设计假设。

例如：

> “通过增加 Buffer，而不是大幅缩短 Recovery，可以提高衔接，同时更好保留重量感。”

流程：

```text id="v7x2c8"
Hypothesis
↓
Implementation
↓
Godot Result
↓
Evaluation
↓
Human Decision
```

---

# 26. Experiment / 设计实验

新增正式核心对象。

Candidate ≠ Experiment。

Candidate 是：

> 一个可能答案。

Experiment 是：

> **一次完整的知识生产过程。**

Experiment 结构：

```text id="g8m2q6"
Experiment
│
├── Question
│   问题
├── Hypothesis
│   假设
├── Candidates
│   候选
├── Execution
│   执行
├── Observation
│   观察
├── AI Evaluation
│   AI评价
├── Human Evaluation
│   人工评价
└── Decision
    决策
```

核心原则：

> **候选是答案尝试，实验是知识生产。**

---

# 27. Feedback / 人工反馈

人工不一定需要打分。

可以：

- Score / 分数
- Ranking / 排序
- Preference / 偏好
- Tag / 标签
- Decision / 决策
- Rejection Reason / 否决原因

例如：

```text id="c2m5e8"
Too Light
太轻

Too Sticky
太黏

Identity Lost
技能身份丢失

Too Automatic
自动感过强

Too Far
空间距离不合理
```

---

# 28. Feedback → Search Update

人工反馈可以改变：

> **下一轮搜索空间。**

但不能：

> 修改历史 AI Evaluation。

例如：

```text id="p5z1y8"
A：
Too Light

B：
Too Sticky

C：
Control Good

```

下一轮：

```text id="q9m3d4"
保留：
C 的 Control

加强：
Transition

保护：
Impact

避免：
A 的 Weight Loss
B 的 Sticky 感
```

---

# 29. Evaluation 与 Optimization 的边界

正式确认：

### Evaluation / 评价

回答：

> “现在是什么状态？”

### Optimization / 优化

回答：

> “下一步值得尝试什么？”

### Human Decision / 人工决策

回答：

> “最终要不要它？”

三者不能混为一谈。

---

# 30. Evaluation 不是“好坏裁判”

主要评价：

> Candidate 与 Reference / Objective 的关系。

至少可以区分：

- Reference Similarity / 参考相似度
- Attack Quality / 单招质量
- Flow Compatibility / 战斗流兼容性
- Novelty / 新颖性
- Readability / 可读性

Reference Similarity 高：

> 不代表一定更适合《破咒剑士》。

---

# 31. AI Evaluation / AI评价

AI提供：

- 维度表现
- 偏差
- 原因
- 置信度
- 参考关系

不能替代 Human Decision。

---

# 32. Human Evaluation / 人工评价

人工可以完全独立：

- 看候选
- 比较候选
- 打分
- 标签
- 选择
- 全部否决

第一阶段：

> 人工观看是正式流程，不是临时补丁。

---

# 33. Reference Analysis / 参考分析

目标：

> **不是还原原游戏真实底层实现。**

而是：

> 找到能够解释参考表现、并能迁移到自己的游戏中的多个候选方案。

分析区分：

### Observation / 观察

视频直接可见。

### Inference / 推断

根据观察得到。

### Confidence / 置信度

表示可信程度。

---

# 34. Reference Error Diagnosis / 参考误差诊断

如果 AI 初始分析错误：

```text id="h6z3n1"
Reference
↓
AI Analysis
↓
Candidate
↓
Observed Difference
↓
Error Diagnosis
```

可能定位：

- Timing
- Motion
- Movement
- Impact
- Camera
- VFX
- Audio
- Flow

然后调整搜索空间。

不要求第一次分析正确。

---

# 35. 参数考古：五类战斗范式

当前确定：

1. High-Speed Combo / 高速连招型
2. Heavy Impact / 重量冲击型
3. Precision Reaction / 精准反应型
4. High Mobility / 高机动位移型
5. High Visual Feedback / 高视觉反馈型

用途：

> 研究不同 Combat Archetype / 战斗范式下的参数和关系。

不是定义游戏类型。

---

# 36. 高速连招型研究状态

## 已基本收敛

核心：

```text id="q8h1s4"
Response
Transition
Recovery
Motion
Control
Flow Structure
```

核心理解：

> 高速连招不等于“动画更快”。

更准确：

> **高输入响应 + 低状态转换摩擦 + 连续动作衔接 + 较高控制权 + 高信息密度下的可读性。**

---

# 37. 高速连招型 Flow 核心

重点：

- Input Buffer
- Cancel
- Transition
- Chain
- Recovery
- Control
- Branching
- Readability

新发现：

> **攻击速度只是局部变量，真正的高速感很大程度来自 Action Transition / 动作衔接。**

---

# 38. 高速连招型 Design Control 初步收敛

核心设计控制：

- Response / 响应
- Transition / 衔接
- Recovery / 恢复
- Motion / 动作
- Control / 控制

Flow Structure 作为：

> Structural Layer / 结构层

单独处理。

---

# 39. 高速连招型 Flow Role

已研究：

- Opener
- Extender
- Finisher
- Mobility

并初步覆盖：

- Defensive
- Counter

其中 Extender 已完成较完整推演。

---

# 40. Extender / 延展型案例核心模型

案例目标：

> **让 Extender 更顺、更容易连接，但不能明显失去重量感，同时保留方向控制。**

Input：

```text id="e3q6w2"
Role:
Extender

Secondary:
Mobility
```

Context：

```text id="p6r2n9"
Ground Combat
Entry:
Attack / Dodge

Exit:
Normal / Heavy / Skill
```

Objectives：

```text id="m8k3y6"
Transition Responsiveness ↑
Control Freedom ↑
Impact Preservation ≈
Readability ≥
Choice Preservation ↑
Identity Preservation ↑
```

---

# 41. Extender 候选策略

已验证：

### Timing Route
通过时间窗口改善衔接。

### Motion Route
通过动作连续性改善体验。

### Mobility Route
通过空间关系改善衔接。

### Control Route
通过增加玩家控制权改善体验。

### Hybrid Route
多路线组合。

---

# 42. Extender 的关键发现

Extender 不只是：

> “更容易接下一招。”

还必须考虑：

### Choice Preservation / 选择保留

不要让：

```text id="v5x8m2"
Extender
→
Heavy
```

变成几乎唯一最优路径。

否则可能出现：

> 技能流畅了，但玩家选择变少。

因此：

> **流畅性不能以牺牲选择空间为代价。**

---

# 43. 高速型当前核心结构

```text id="r8p3t2"
Skill
│
├── Attack Definition
│   单次攻击定义
│
├── Flow Role
│   战斗流角色
│
└── Transition Contract
    衔接契约
```

然后：

```text id="q7s5m9"
Attack + Flow Role + Context
↓
Contextual Objective
↓
Search Routes
↓
Solver
↓
Candidate Hypothesis
↓
Experiment
↓
Godot
↓
Evaluation
↓
Human Decision
```

---

# 44. 当前最重要的新架构认识

系统内部虽然复杂：

> Objective Graph / 目标图  
> Dependency / 依赖  
> Search Route / 搜索路线  
> Candidate / 候选  
> Experiment / 实验  
> Evaluation / 评价

但设计者使用的语言应该简单。

例如：

> “这个 Extender 接起来还是有点黏，但重量感不要动。”

系统负责：

```text id="k9p4s2"
理解
→
定位问题
→
形成Objective
→
搜索多个实现
→
实际演绎
→
让人判断
```

核心原则：

> **系统内部复杂，设计者表达必须简单。**

---

# 45. 当前项目阶段状态

## ✅ 已形成稳定共识

- AI探索答案空间
- Attack / Combat Flow双层架构
- Attack Definition
- Timeline / Tracks
- Intent / Constraints
- Dependency
- Flow Role
- Contextual Objective
- Search Prior
- Search Route
- Composite Parameter
- Objective Graph
- Modification Cost
- Forbidden Route
- Design Tension
- Candidate Hypothesis
- Experiment
- AI / Human双轨评价
- Action Graph
- Transition Contract
- Action Neighborhood
- PostgreSQL
- Node.js
- Godot独立项目
- 数据持久化
- AI成本分层
- 高速连招型核心模型

---

# 46. 🔒 暂时冻结

高速连招型核心抽象暂时冻结。

不再继续无限增加概念。

冻结内容：

```text id="m5v7z2"
Response
Transition
Recovery
Motion
Control
Flow Structure
Flow Role
Contextual Objective
Search Route
Candidate Hypothesis
Experiment
```

原因：

> 避免继续理论膨胀。

---

# 47. 🔄 当前工作

进入：

## Heavy Impact / 重量冲击型

目标不是从零开始。

需要使用高速型已经建立的模型进行交叉验证。

重点研究：

- Weight / 重量感
- Impact / 冲击感
- Hit Stop
- Enemy Reaction
- Acceleration
- Deceleration
- Motion
- Camera
- Audio
- VFX
- Recovery
- Flow

关键问题：

> **哪些是 Universal Combat Parameters / 通用战斗参数？**

> **哪些只属于高速型？**

> **哪些参数在重量型中的作用方向发生变化？**

---

# 48. ⏳ 尚未完成

- Heavy Impact 参数考古
- Precision Reaction 参数考古
- High Mobility 参数考古
- High Visual Feedback 参数考古
- Universal Combat Parameter Matrix
- Combat Parameter Evidence Matrix
- 《破咒剑士》最终参数筛选
- Attack Language v1
- Combat Flow Language v1
- Objective Graph 正式 Schema
- Action Graph 正式 Schema
- Transition Contract 正式 Schema
- Solver Model
- Evaluation Model
- Godot Runtime Contract

---

# 49. ⏳ 尚未开始

- Node.js正式代码
- PostgreSQL正式Schema
- Godot Plugin
- API实现
- AI API接入
- Solver代码
- Evaluation代码
- UI
- 自动批量演绎
- 自动AI评价
- pgvector
- 多游戏
- 多引擎

---

# 50. 当前禁止提前做

暂时不要：

- 为所有战斗类型建立完整参数系统
- 为所有游戏建立Universal Schema
- 一开始实现全自动Solver
- 一开始实现全自动AI评价
- 一开始实现跨游戏
- 一开始实现跨引擎
- 一开始建立复杂Agent系统
- 一开始把全部底层参数结构化
- 一开始让AI直接控制Godot
- 因为模型复杂而删除真实设计关系

---

# 51. 下一阶段

## Round 2 — Heavy Impact / 重量冲击型

研究顺序：

```text id="a3k8p5"
Reference
↓
Weight / Impact表现
↓
参数考古
↓
External Evidence
外部证据
↓
Parameter Pool
参数池
↓
Design Control Map
设计控制图
↓
Relationship Map
关系图
↓
与高速连招型比较
↓
提炼 Universal Parameters
```

重点不是增加更多参数。

而是：

> **比较高速型与重量型，寻找真正跨范式成立的规律。**

---

# 52. Version History

### v0.1
核心概念建立。

### v0.2
项目状态、技术路线、持久化体系。

### v0.3
高速连招型参数考古第一轮。

### v0.4
Attack / Combat Flow 双层架构。

### v0.5
Combat Flow 提升为技能组设计基础设施。

### v0.6
Flow Role + Composite Parameter。

### v0.7
Composite Parameter 确认为 Search Target。

### v0.8
Contextual Objective / Search Prior / Priority / Context 建立。

### v0.9
Objective Graph / Search Route / Modification Cost / Design Tension / Candidate Hypothesis。

### v1.0
Experiment / 设计实验正式成为核心对象；高速连招型核心抽象阶段性冻结；准备进入 Heavy Impact 交叉验证。

---

# 53. Context Recovery

恢复方式：

> **“继续 GES-Master-Context v1.0。”**

恢复时：

1. 将 v1.0 已确认内容视为当前共识。
2. 将“当前工作”作为默认下一步。
3. 不重复已经解决的问题。
4. 不把“正在研究”误认为“已经完成”。
5. 不把“冻结”理解成永远不能修改；新证据可以解冻。
6. 新设计必须区分：
   - 新建议
   - 对现有模型的修正
   - 尚未决策
7. 重大架构变化升级版本。
8. 每轮重大研究后更新：
   - 已确认
   - 🔒 冻结
   - 🔄 当前工作
   - ⏳ 尚未完成
   - ⏳ 尚未开始
9. 始终从：
   - 实际问题
   - 外部证据
   - 可验证性
   - 工程复杂度
   - AI成本
   - 人工使用成本
   倒推设计。
10. 不因为系统理论上可以做到，就默认第一阶段必须实现。