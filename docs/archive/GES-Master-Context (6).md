# GES-Master-Context
## v0.8 — Contextual Objective / Search Prior Architecture

### 项目
《破咒剑士》

### 系统
Game Experience System（游戏体验系统，GES）

### 当前技术路线
- Game：Godot
- Experience System：Node.js
- Database：PostgreSQL
- Dynamic Data：JSONB
- Future Vector Search：pgvector
- Game ↔ Experience System：Game Schema / API（游戏数据协议 / 接口）

### 当前阶段
**概念设计 / 架构研究 / Combat Parameter Archaeology（战斗参数考古）**

目前尚未进入正式代码开发。

---

# 0. 当前总状态

GES 的核心目标：

> **不是让 AI 替设计师设计游戏，而是让 AI 帮助设计师探索游戏设计答案空间。**

核心闭环：

```text id="e2x81m"
Reference
参考
↓
Understand
理解
↓
Represent
表示
↓
Explore
探索
↓
Simulate
演绎
↓
Evaluate
评价
↓
Human Decide
人工决定
↓
Learn
积累
↓
Explore Again
继续探索
```

当前第一应用对象：

> 《破咒剑士》

当前第一研究领域：

> Combat / 战斗

当前第一重点：

> Attack + Combat Flow

---

# 1. 最核心的设计哲学

## 1.1 AI 的定位

AI 是：

- 参考解释器
- 自然语言解释器
- 候选生成器
- 设计研究助手
- AI评价器
- 搜索空间探索助手

AI 不是：

- 最终设计者
- 最终裁判
- Godot代码修改器
- 唯一答案计算器

核心原则：

> **AI 可以建议，但人拥有最终设计权。**

---

# 2. Experience System 的真正目标

不是：

> AI复制一个游戏。

而是：

```text id="u0k5r8"
参考图片 / 视频
↓
理解“为什么会有这种表现”
↓
提取设计语言
↓
结构化
↓
生成多个可验证候选
↓
在自己的游戏里实际演绎
↓
比较
↓
继续探索
```

因此：

> **系统的最终产物不是“复制品”，而是可探索的设计空间。**

---

# 3. Attack 与 Combat Flow 两层架构

正式确认：

```text id="7m15t5"
Combat System
│
├── Attack
│   单次攻击
│
└── Combat Flow
    战斗流
```

## Attack / 单次攻击

回答：

> “这一招本身打起来怎么样？”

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

> “这一招怎么进入下一招，以及玩家在整个战斗中有哪些连续选择？”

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

单个技能可以优秀，但：

```text id="9m7q6p"
A → B → C
```

仍然可能：

- 不流畅
- 断裂
- 卡顿
- 控制感差
- 选择空间差

因此：

```text id="4n8r2f"
Combat Experience
=
Attack Feel
+
Combat Flow
```

Combat Flow 是系统级体验，而非单个攻击参数。

---

# 5. Combo / 连招的重新定义

当前不把 Combo 当成完全独立的系统。

更倾向：

> **Combo 是 Action Graph / 动作图的一种运行结果。**

例如：

```text id="1g6h92"
A
├── B
├── C
├── Dodge
└── Skill
```

因此未来重点是：

> Action Graph / 动作关系图

而不是仅设计固定连招表。

---

# 6. Transition Contract / 衔接契约

一个 Action / 动作不仅描述：

> 自己怎么执行。

还需要描述：

> 可以怎么进入其他动作。

例如：

```text id="4x9g3j"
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

正式数据结构：

**尚未确定。**

---

# 7. Action Neighborhood / 动作邻域

Solver / 求解器不应默认修改整个 Combat Graph。

例如：

```text id="3x1h9q"
A
├── B
├── C
└── Dodge
```

修改 A 时优先检查：

```text id="6m3c9j"
A → B
A → C
A → Dodge
```

如果影响继续向外传播，再扩展。

目标：

> 防止整个技能网络发生组合爆炸。

---

# 8. Dependency / 依赖关系

当前暂定三种类型。

## Hard Dependency / 硬依赖

必须满足。

例如：

```text id="7j2d0v"
Recovery >= 0
Hit Window <= Attack Duration
```

由确定性代码处理。

---

## Soft Dependency / 软依赖

系统建议。

例如：

```text id="f4q8h1"
Charge ↑
→ Energy Compression 建议 ↑
```

由 Solver 产生候选。

---

## Experience Relationship / 体验关系

例如：

```text id="w1x5p2"
Hit Stop ↑
→ Weight ↑
→ Flow 可能 ↓
```

主要由：

- AI
- Evaluation
- Historical Knowledge
- Human Decision

辅助处理。

---

# 9. 高速连招型 Combat Archetype

当前研究定义：

> **以高输入响应、低状态转换摩擦、连续动作衔接和较高玩家控制权为核心，同时保持高信息密度下动作可读性的战斗范式。**

核心变量：

```text id="w4m9t0"
Response
响应

Transition
衔接

Recovery
恢复

Motion
动作

Control
控制

Flow Structure
战斗流结构
```

---

# 10. 高速连招型参数池

目前候选参数包括：

### Input / 输入
- Input Delay
- Input Buffer
- Buffer Window
- Queue Window
- Input Acceptance
- Input Priority

### Transition / 衔接
- Cancel
- Cancel Window
- Cancel Priority
- Chain
- Transition Time
- Interruptibility
- Blend Duration

### Timing / 时间
- Startup
- Active Window
- Recovery
- Chain Window
- Hit Confirm Window
- Follow-up Window

### Motion / 动作
- Motion Speed
- Acceleration
- Deceleration
- Peak Speed
- Speed Curve
- Pose Compression
- Pose Expansion

### Spatial Control / 空间控制
- Distance
- Direction
- Turn Rate
- Target Correction
- Movement Lock
- Air Control
- Dodge Offset
- Root Motion

### Weapon / 武器
- Arc
- Reach
- Swing Speed
- Acceleration
- Deceleration
- Trajectory
- Trail

### Hit / 命中
- Hit Timing
- Hitbox
- Hit Confirm
- Hit Stop
- Hit Direction
- Impact Force
- Knockback
- Hit Stun

### Enemy Reaction / 敌人反应
- Reaction Type
- Reaction Delay
- Reaction Timing
- Reaction Direction
- Stagger
- Knockback
- Recovery

### VFX / 特效
- Spawn Timing
- Density
- Burst
- Trail
- Impact Flash
- Energy Build-up
- Energy Release

### Camera / 镜头
- Camera Impulse
- Shake
- FOV
- Zoom
- Offset
- Follow Lag

### Audio / 音频
- Attack Timing
- Impact Timing
- Charge
- Release
- Volume
- Pitch
- Layer Count

### Control / 控制权
- Move Permission
- Turn Permission
- Dash Cancel
- Jump Cancel
- Attack Cancel
- Control Recovery

---

# 11. Design Control Map / 设计控制图

高速连招型第一版不直接暴露所有 Runtime Parameter / 运行参数。

目前核心设计控制域：

```text id="9t7h3m"
Response
Transition
Recovery
Motion
Control
```

其中 Flow Structure 属于：

> Structural Layer / 结构层

而非普通数字控制参数。

---

# 12. Parameter Scope / 参数作用范围

当前确认四级：

### Local / 局部
影响单个 Action。

### Transition / 衔接
影响 A → B。

### Neighborhood / 邻域
影响某个 Action 周围相关动作。

### Global / 全局
影响整个 Combat System。

Solver 应优先选择最小作用范围解决问题。

---

# 13. Composite Parameter / 复合参数

最初定义：

> 高层设计控制变量。

经过压力测试后，定义进一步升级：

> **Composite Parameter 不应被理解为固定底层参数组合。**

它不是：

- 固定公式
- 固定权重
- 一对一映射
- 固定参数列表

而是：

> **一个高层语义搜索入口。**

---

# 14. Contextual Objective / 上下文目标

当前正式引入更准确的概念：

> **Contextual Objective / 上下文复合目标**

它描述：

> 在当前上下文中，希望某个体验/设计维度向什么方向变化。

结构概念：

```text id="v6g8c4"
Objective
目标
+
Context
上下文
+
Flow Role
战斗流角色
+
Constraints
约束
+
Current State
当前状态
```

例如：

```text id="m3p9q2"
Objective:
Transition Responsiveness ↑

Context:
Role = Extender
Action = Ground Melee

Constraints:
Recovery >= 0.20s
```

Solver 根据这个目标寻找多个具体实现。

---

# 15. Composite Parameter 的正式原则

> **Composite Parameter 是 Search Target / 搜索目标，而不是固定公式。**

同一个目标可以有：

```text id="j8r2v5"
Candidate A
Cancel ↑

Candidate B
Buffer ↑

Candidate C
Blend ↓

Candidate D
Recovery ↓

Candidate E
多项组合
```

它们都可能实现：

> Transition Responsiveness ↑

但具体实现完全不同。

---

# 16. Flow Role / 战斗流角色

Flow Role 不是简单技能分类，而是：

> **技能在 Combat Flow 中承担的设计职责。**

当前基础角色：

- Opener / 起手
- Extender / 延展
- Finisher / 收尾
- Mobility / 机动
- Defensive / 防御
- Counter / 反击

支持：

```text id="q2j8y5"
Primary Role
+
Secondary Role
```

---

# 17. Flow Role 的正确定位

Flow Role：

> **Search Prior / 搜索先验**

不是：

> 固定参数模板。

例如：

```text id="f7t2c8"
Extender
```

可能倾向：

- Transition 高
- Recovery Efficiency 高
- Branching 中高
- Control 高
- Impact 中

但不能强制这些参数。

Flow Role 只告诉 Solver：

> **优先往哪个设计区域探索。**

---

# 18. Flow Role 与 Composite Parameter 的关系

经过压力测试确认：

> **二者是 Many-to-Many / 多对多关系。**

不是：

```text id="y7k4w9"
Extender → Transition
Finisher → Impact
```

这么简单。

正确关系：

```text id="s3k8p2"
             Response
            ↙        ↘
        Opener      Extender

          Transition
         ↙    ↓      ↘
     Opener Extender Mobility

             Impact
             ↘    ↘
           Finisher Counter
```

同一个 Composite / Objective：

> 在不同 Flow Role 和不同 Context 下，可以通过不同底层参数实现。

---

# 19. Context / 上下文

当前新增非常重要的认识：

> **Composite Objective 必须是 Contextual / 上下文相关的。**

影响因素按必要性分层：

### 必要 Context
- Action
- Flow Role
- Current State

### Relevant Context / 相关上下文
只在确实影响搜索时加入：
- Weapon
- Enemy
- Environment
- Resource

### Optional Context / 可选上下文
高级搜索时使用。

原则：

> 不允许无止境加入上下文。

目标：

> 防止 Context Explosion / 上下文爆炸。

---

# 20. Objective Priority / 目标优先级

多个目标同时存在时：

```text id="g2x5s8"
Transition = Priority 1
Impact = Priority 2
```

表示：

> 如果无法全部满足，优先保护 Transition。

同时支持：

- Priority / 优先级
- Target / 目标
- Range / 范围
- Tolerance / 容忍度
- Locked Parameters / 锁定参数

---

# 21. Candidate / 候选方案的新定义

Candidate 不再只是“一套参数”。

而是：

```text id="m6w9x4"
Candidate
│
├── Objective
│   目标
├── Context
│   上下文
├── Strategy
│   设计策略
├── Flow Role
│   战斗流角色
├── Parameter Changes
│   参数变化
└── Expected Effects
    预期效果
```

---

# 22. Candidate Generation / 候选生成

正式采用：

```text id="u5z2b8"
Design Intent
设计意图
↓
Flow Role / Archetype
角色 / 原型
↓
Contextual Objective
上下文目标
↓
Search Space
搜索空间
↓
Candidate Family
候选族
↓
Specific Candidates
具体候选
```

候选来源：

1. 当前参考
2. 外部同类游戏
3. 历史高分
4. 失败记忆
5. 受控探索
6. 特征重组
7. 人工指定探索方向

---

# 23. Evaluation / 评价

评价模块保持两条完全独立路线：

```text id="r9f5c2"
AI Evaluation
AI评价

Human Evaluation
人工评价
```

二者不互相覆盖。

---

## AI Evaluation

主要回答：

> “这个候选在各个表现维度上与目标/参考有什么关系？”

包括：

- Timing
- Motion
- Impact
- Flow
- Readability
- VFX
- Camera
- Audio

并输出：

- 评分
- 分维度结果
- 原因
- 偏差
- Confidence / 置信度

---

## Human Evaluation

回答：

> “我是否真的喜欢这个结果？”

可以：

- 打分
- 排序
- 标签
- 选择
- 否决
- 全部拒绝

最终设计权属于人。

---

# 24. Evaluation 与 Optimization 的区别

正式确认：

> **Evaluation 评价现状。**

> **Optimization 探索下一步。**

Evaluation：

> “A 与参考的命中反馈相似度较高。”

Optimization：

> “下一轮可以尝试保持命中，同时提高动作响应。”

Human Decision：

> “我最终选不选？”

三者不可混为一谈。

---

# 25. Reference Analysis / 参考分析

AI 不寻找原游戏真实底层参数。

目标：

> 找出能够产生相近表现的多个候选解释。

流程：

```text id="h8y2m4"
Reference Video
↓
Observation
观察
↓
Inference
推断
↓
Reference Model
参考表现模型
↓
Candidate Space
候选空间
```

---

# 26. Observation / Inference / Confidence

必须区分：

### Observation
视频直接观察到的事实。

### Inference
基于观察进行的推断。

### Confidence
AI对判断的置信度。

允许：

> 人工纠正 AI 推断。

---

# 27. Error Diagnosis / 误差诊断

如果第一轮候选整体偏差较大：

```text id="7k8q4f"
Reference
↓
Candidate
↓
Evaluation
↓
Error Diagnosis
↓
定位：
Timing?
Motion?
Movement?
Impact?
Camera?
VFX?
```

然后重新调整搜索空间，而不是简单重新随机生成。

---

# 28. Evaluation Model 当前设计原则

评价参考：

### Observable Metrics / 可观察指标
- 时间
- 位移
- 速度
- 加速度
- 轨迹
- VFX时序
- Camera变化

### Structural Relationship / 结构关系
例如：

```text id="u4x5p6"
Charge
↓
Build-up
↓
Release
↓
Impact
↓
Recovery
```

### Relational Metrics / 相对关系
例如：

> 蓄力与释放比例。

### Curve Similarity / 曲线相似度
例如：

> 速度曲线形状。

### Perceptual Features / 感知特征
例如：

- 爆发
- 重量
- 流畅
- 冲击
- 响应

最后一层不能假装是绝对客观真理。

---

# 29. Reference Similarity 不等于 Quality

未来评价允许至少区分：

### Reference Similarity
参考相似度

### Attack Quality
单招质量

### Flow Compatibility
战斗流兼容性

### Novelty
新颖性

一个候选可能：

```text id="c4h8y0"
Reference Similarity = 80
Flow Compatibility = 95
Novelty = 90
```

仍然可能比：

```text id="1n6q7v"
Reference Similarity = 95
Flow Compatibility = 70
```

更适合《破咒剑士》。

---

# 30. Design Space / 设计空间

这是当前越来越核心的概念。

系统不是寻找：

> 唯一正确答案。

而是在：

> **可行设计空间内探索多个值得测试的答案。**

因此：

```text id="n0j7v2"
Safe Search
保守探索

Exploratory Search
探索性搜索

Hybrid Search
混合探索
```

可以作为未来 Solver 策略。

---

# 31. Flow Role Stress Test 结果

对：

- Opener
- Extender
- Finisher
- Mobility

分别测试：

Response / Transition / Recovery / Control / Motion / Impact 等目标。

验证结果：

> 同一个高层目标，在不同 Flow Role 下可能对应完全不同的底层实现。

因此确认：

> **Flow Role 是 Search Prior，而不是固定参数模板。**

---

# 32. Composite Parameter Stress Test 结果

验证：

> 同一个 Composite Parameter / Contextual Objective 可以在不同 Role、不同 Context 下对应不同底层实现。

因此确认：

> **Composite Parameter 不能绑定固定底层参数。**

进一步升级为：

> **Contextual Objective + Search Prior + Constraints → Solver → Candidate**

---

# 33. 当前推荐的层级

```text id="m7x2ca"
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
Godot具体实现
```

注意：

> Contextual Objective 不等于固定 Composite Parameter。

Composite Parameter 是高层搜索概念的一种表现形式。

---

# 34. 数据持久化

数据库：

> PostgreSQL

数据库的核心定位：

> **Game Experience Knowledge Base / 游戏体验知识库**

保存：

- Reference
- Analysis
- Observation
- Inference
- Candidate
- Candidate Lineage
- Solver Run
- Evaluation
- Human Decision
- Change Request
- Iteration
- Historical Knowledge
- Failure Memory
- AI Model
- Prompt Version
- Token Usage
- Cost
- Version

大型文件存文件系统/对象存储，数据库存路径、Hash、Metadata和关系。

---

# 35. AI 成本原则

> **AI Minimum Necessary Principle / AI最小必要原则**

### 无AI
- 参数运算
- 依赖
- 约束
- 数据库查询
- Godot执行
- 基础Solver

### 廉价模型
- 自然语言解析
- 参数转换
- 标签
- 数据整理

### 中等模型
- 视频阶段识别
- 动作识别
- 特征提取

### 高级模型
- 深层参考理解
- 复杂候选生成
- 复杂AI评价

原则：

> 一次昂贵分析应尽量形成长期可复用资产。

---

# 36. Godot 与 Experience System

两个项目物理分离：

```text id="9w7a2k"
Game Experience System
        ↓
Game Schema / API
        ↓
Godot Adapter / Plugin
        ↓
《破咒剑士》
```

AI不直接修改Godot源代码。

第一阶段：

> 人工观看候选。

第二阶段：

> 自动候选演绎。

---

# 37. 当前已完成 / 已形成共识

✅ 项目核心定位  
✅ AI探索答案空间  
✅ Attack Language  
✅ Attack Definition  
✅ Attack / Combat Flow 双层架构  
✅ Timeline / Tracks  
✅ Intent / Constraints / Parameters  
✅ Dependency三级模型  
✅ Solver定位  
✅ Candidate机制  
✅ 多候选来源  
✅ AI/人工双轨评价  
✅ 人工最终决策  
✅ 多轮迭代  
✅ 失败记忆  
✅ 历史高分  
✅ 受控探索  
✅ 特征重组  
✅ Flow Role  
✅ Composite Parameter  
✅ Contextual Objective  
✅ Search Prior  
✅ Objective Priority  
✅ Action Graph  
✅ Transition Contract  
✅ Action Neighborhood  
✅ Node.js + PostgreSQL + Godot架构  
✅ AI成本分层  
✅ 数据持久化  
✅ 高速连招型参数考古第一阶段

---

# 38. 当前正在研究 / 🔄

## 高速连招型最后收敛

- Flow Role 最终集合
- Contextual Objective 最终集合
- Design Control Parameter
- Runtime Parameter
- Flow Relationship
- Action Graph
- Transition Contract
- Solver Search Space
- Evaluation Model

---

# 39. 尚未完成 / ⏳

- 高速型最终 Parameter Matrix
- 高速型 Flow Relationship Matrix
- Contextual Objective 正式数据表达
- Composite Parameter 正式数据表达
- Flow Role 正式 Schema
- Action Graph 正式 Schema
- Transition Contract 正式 Schema
- Evaluation Model
- Solver Model
- 《破咒剑士》最终参数筛选
- Attack Language v1
- Combat Flow Language v1
- Godot Runtime Contract
- Godot Candidate Playback
- AI Model Routing

---

# 40. 尚未开始 / ⏳

- Node.js正式代码
- PostgreSQL正式Schema
- Godot Plugin
- API具体实现
- AI API接入
- Solver代码
- Evaluation代码
- UI
- 自动批量演绎
- 自动AI评价
- pgvector
- 跨游戏
- 跨引擎

---

# 41. 当前下一步

进入：

## 高速连招型 — 最终压力测试与落地验证

下一案例：

> **Extender / 延展型技能**

完整走：

```text id="q3r6z1"
Flow Role
↓
Context
↓
Contextual Objective
↓
Candidate Strategy
↓
Runtime Parameters
↓
Godot演绎
↓
AI Evaluation
+
Human Evaluation
↓
Human Decision
```

重点验证：

> **从高层语义目标，到实际Godot参数的完整链路是否真的可用。**

如果链路成立，再继续：

> Opener / 起手型

> Finisher / 收尾型

> Mobility / 机动型

最终完成高速连招型第一版设计控制模型。

---

# 42. 关键禁区

当前不应：

- 强迫 Composite Parameter 使用固定公式
- 强迫一个 Flow Role 对应固定参数
- 用AI总分代替人工决策
- 用 Reference Similarity 代替设计质量
- 让Solver修改设计者锁定的参数
- 让Solver无条件扩大到全局Combat Graph
- 让AI直接修改Godot源码
- 为了“完整”提前建立大量没有实际验证的参数
- 因为系统变复杂，就删除真实存在的设计关系

---

# 43. 当前项目最重要的一句话

> **复杂的是系统内部的探索过程，简单的应该是设计者表达意图的方式。**

设计者最终应该能够表达：

> “我要这个技能更容易接下一招，但不要牺牲它的重量感。”

而系统负责：

```text id="e6q2yk"
理解
↓
形成Contextual Objectives
↓
识别冲突
↓
搜索多个实现
↓
真实演绎
↓
评价
↓
让人选择
```

而不是让设计者自己理解所有底层参数。

---

# 44. 当前核心公式

```text id="w3m7yq"
Human Intent
人类意图
      ↓
Contextual Objective
上下文目标
      ↓
Flow Role / Search Prior
战斗流角色 / 搜索先验
      ↓
Constraints + Dependencies
约束 + 依赖
      ↓
Candidate Search
候选搜索
      ↓
Godot Simulation
Godot演绎
      ↓
AI Evaluation + Human Evaluation
AI评价 + 人工评价
      ↓
Human Decision
人工决定
      ↓
Historical Knowledge
历史知识
      ↓
Next Search
下一轮探索
```

---

# 45. Context Recovery

新会话恢复方式：

> **“继续 GES-Master-Context v0.8。”**

恢复时必须默认：

- v0.8之前的“已形成共识”有效。
- “正在研究”不得假装完成。
- “尚未完成”不得假装实现。
- “尚未开始”不得假装存在代码。
- 新方案必须明确是：
  - 新建议
  - 对现有设计的修正
  - 尚未决策
- 不重新讨论已经确定的问题，除非出现明确的新证据或反例。
- 重大设计变化必须升级版本号。
- 每次重大讨论后更新：
  - 已确认
  - 正在研究
  - 尚未完成
  - 尚未开始
  - 当前下一步

---

# 46. Version History

### v0.1
核心概念建立。

### v0.2
项目状态、技术路线、持久化体系加入。

### v0.3
高速连招型参数考古第一轮。

### v0.4
Attack / Combat Flow 双层架构建立。

### v0.5
Combat Flow 提升为技能组设计基础设施。

### v0.6
Flow Role + Composite Parameter。

### v0.7
Composite Parameter 正式定义为 Search Target，而非固定公式。

### v0.8
压力测试后正式引入：

- Contextual Objective / 上下文目标
- Search Prior / 搜索先验
- Objective Priority / 目标优先级
- Relevant Context / 相关上下文
- Candidate Expected Effects / 候选预期效果

并确认：

> **Composite Parameter 不绑定固定底层参数，而是在上下文中作为搜索目标使用。**