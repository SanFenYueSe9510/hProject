# GES-Master-Context
## Game Experience System / 游戏体验系统
### Context Version: v0.2
### Project: 《破咒剑士》
### Status: 概念设计 / 架构讨论阶段

---

# 0. 项目状态总览

## 当前阶段

**Concept / Architecture Discovery（概念与架构探索阶段）**

目前尚未进入正式代码开发。

当前主要任务：

> 从系统的真实可行性、弊端、工程成本和 AI 成本出发，逐步推导出可以真正落地的系统形态。

当前最高优先级：

> **Combat Language / Attack Language（战斗语言 / 攻击语言）**

当前最重要的未解决问题：

> **Evaluation Model（评价模型）——如何判断不同实现方式的攻击，在体验层面是否接近参考。**

---

# 1. 已经确定的核心理念

## 1.1 系统不是“AI 模仿游戏”

目标不是：

> AI 复制某个游戏。

而是：

> **参考图片 / 视频 → 理解设计语言 → 提取可感知特征 → 转换成独立、可编辑的数据 → 应用到《破咒剑士》。**

核心概念：

> **AI 帮助探索答案空间，而不是替设计者决定答案。**

---

# 2. 核心工作循环

目前已经基本确定：

```text id="t9v5sq"
Reference
参考

↓

AI Analysis
AI分析

↓

Reference Model
参考表现模型

↓

Candidate Generation
候选方案生成

↓

Godot Runtime
实际演绎

↓

Evaluation
评价

├── AI Evaluation
└── Human Evaluation

↓

Human Decision
人工最终决定

↓

Accept
或

Reject → Next Iteration
否决 → 下一轮探索
```

核心不是一次得到正确答案，而是：

> **不断探索答案空间。**

---

# 3. 系统的核心哲学

### 人负责：

- 定义设计目标
- 指定变化
- 评价实际体验
- 最终选择
- 最终否决

### AI负责：

- 理解参考
- 提取特征
- 理解自然语言
- 生成候选
- 提出建议
- 独立评价
- 帮助扩大答案空间

### Solver负责：

- 计算
- 依赖处理
- 约束验证
- 候选搜索
- 候选优化
- 候选重组

### Godot负责：

- 真实执行
- 动画
- 移动
- 战斗
- VFX
- Camera
- Environment
- Runtime

### Database负责：

- 长期记忆
- 实验历史
- AI历史
- 人工评价
- 方案血缘
- 成本记录
- 知识积累

---

# 4. 当前确认的技术路线

## Game

**Godot**

用于《破咒剑士》的真实游戏运行。

---

## Experience System / 游戏体验系统

**Node.js**

负责：

- API
- AI编排
- Candidate Generation
- Solver
- Evaluation
- 数据管理
- 实验管理

---

## Database / 数据库

**PostgreSQL**

原因：

- 强关系模型
- 事务
- 复杂查询
- JSONB
- pgvector
- 适合实验历史与版本关系
- Node.js生态成熟

---

## Dynamic Data / 动态数据

使用：

**JSONB**

用于：

- Intent
- Constraints
- Timeline
- Tracks
- Parameters
- 不稳定或领域专属的分析结果

稳定、频繁查询、统计、关联的数据使用结构化字段。

---

## Vector Search / 向量搜索

未来考虑：

**pgvector**

用于：

- 相似攻击检索
- 历史高分方案检索
- 相似参考资料
- 相似设计特征

第一阶段不是必须。

---

## Large Files / 大型文件

不直接存 PostgreSQL：

- 视频
- 图片
- 音频
- 大型资源

数据库保存：

- 路径
- Hash
- Metadata
- 关联关系

---

# 5. Godot 与体验系统的关系

已经确定：

> **两个项目物理分离。**

### 项目 A

《破咒剑士》

```text id="z7avtq"
Godot Project
```

负责真实游戏。

### 项目 B

Game Experience System

```text id="g3r9lw"
Node.js
PostgreSQL
AI
Solver
Evaluation
```

负责体验探索。

两者通过：

> **Game Schema / API（游戏数据协议 / 接口）**

连接。

---

# 6. AI与Godot的边界

AI不直接：

- 修改Godot源代码
- 操作Godot内部逻辑
- 作为数据传输层
- 代替确定性程序

AI负责：

- 理解
- 分析
- 翻译
- 候选生成
- 建议
- 评价

API和程序负责：

- 数据同步
- 文件传输
- 参数应用
- 约束
- Solver
- Godot执行

核心比喻：

> **AI是大脑，API是神经，Godot是身体。**

---

# 7. Attack Language / 攻击语言

当前第一核心领域。

目标：

> 建立一种可以描述、分析、修改、演绎和评价“攻击感觉”的中间语言。

攻击不是：

```text id="t2bxv0"
HeavySlash()
DashSlash()
```

而是：

```text id="8t6pkz"
ExecuteAttack(AttackDefinition)
```

其中：

**Attack Definition（攻击定义）**

包含：

```text id="0ic1n4"
Intent
Constraints
Timeline
Tracks
Parameters
Dependencies
```

---

# 8. Attack / 攻击的轨道

当前基础划分：

```text id="a4cmud"
Attack
│
├── Body
│   身体
│
├── Movement
│   移动
│
├── Weapon
│   武器
│
├── Energy / VFX
│   能量 / 特效
│
├── Hit
│   命中
│
├── Feedback
│   反馈
│
└── Environment
    环境
```

目前原则：

> 这些轨道彼此解耦，但最终表现必须重新耦合。

---

# 9. Timeline / 时间轴

所有轨道共享时间基准。

例如：

```text id="lwcfpg"
0.00 Attack Start
0.08 Body Compression
0.12 Weapon Acceleration
0.18 Charge Peak
0.21 Release
0.24 Hit Window
0.24 Camera Impulse
0.24 VFX Burst
0.27 Hit Stop
0.32 Recovery
```

重要发现：

> 单纯时间点不足以完整描述攻击感觉。

还需要：

- 速度变化
- 加速度
- Motion Curve / 动作曲线
- Energy Curve / 能量曲线
- Camera Curve / 镜头曲线
- 相对时间关系

---

# 10. Intent / Constraints / Parameters

三层结构已确认。

## Intent / 意图

表示想要：

- 力量感
- 爆发感
- 流畅
- 速度感
- 压迫感
- 可读性

---

## Constraints / 约束

表示不能破坏：

- 最大攻击时长
- 最大移动速度
- 动作连续性
- 角色能力范围
- 视觉风格
- 战斗可读性

---

## Parameters / 参数

表示具体改变：

```text id="ry3tch"
Charge +0.1s
Arc +15°
Dash +0.3m
HitStop +0.02s
```

原则：

> Parameters 在 Constraints 范围内变化，并尽可能保持 Intent。

---

# 11. Dependency / 依赖

参数解耦，但最终结果不能解耦。

例如：

```text id="zq5hqn"
Charge Time
↓
Animation
↓
Energy Compression
↓
Body Compression
↓
Release Contrast
↓
Total Duration
```

依赖类型可以包括：

- Technical Dependency / 技术依赖
- Visual Dependency / 视觉依赖
- Gameplay Dependency / 游戏性依赖
- Experience Dependency / 体验依赖

仍未确定最终依赖数据结构。

---

# 12. Solver / 求解器

已经明确：

> Solver不是唯一答案计算器。

它更像：

> **候选解搜索、验证、重平衡和优化系统。**

例如：

用户：

```text id="h4t4la"
Charge +0.1s
```

Solver可生成多种：

```text id="r1ldmh"
A:
Charge +0.10
Release Speed +10%
HitStop +0.02

B:
Charge +0.10
Energy Compression +15%
Camera Impulse +8%

C:
Charge +0.10
Body Compression +12%
Recovery -0.04

D:
Charge +0.10
VFX Acceleration +20%
```

最终不由Solver决定哪组是“正确答案”。

---

# 13. Candidate / 候选方案

候选必须具有：

> **不同的设计意义。**

不能只是参数随机抖动。

候选来源目前确定有：

### ① Reference-driven
当前参考驱动

### ② External Reference
外部同类游戏参考

### ③ Historical High Score
历史高分

### ④ Failure Memory
失败记忆

### ⑤ Controlled Exploration
受控探索

### ⑥ Cross Combination
特征重组

### ⑦ User-directed Exploration
人工指定探索方向

---

# 14. Design Archetype / 设计原型

候选可以通过设计思想进行区分：

- Heavy / 重量型
- Fast / 高速型
- Burst / 爆发型
- Rush / 突进型
- Charge / 蓄力型
- Combo / 连续型
- Pressure / 压迫型
- Hybrid / 混合型

未来可增加。

---

# 15. Reference Analysis / 参考分析

重要原则：

> AI不负责还原原游戏真实内部参数。

因为：

> 同一种表现可以由不同底层实现产生。

真正目标：

> **找到能够产生与参考表现相近结果的候选解。**

---

# 16. Observation / Inference / Confidence

AI分析结果应区分：

### Observation / 观察

直接从视频看到的事实。

### Inference / 推断

根据观察得出的解释。

### Confidence / 置信度

表示判断可靠程度。

例如：

```text id="i4f7k4"
Charge Time = 0.20s
Type = Observation
Confidence = 0.93
```

```text id="u3p8fh"
Hit Stop = 0.05s
Type = Inference
Confidence = 0.41
```

---

# 17. Reference Analysis 的问题与修正机制

当前已经确认：

> AI第一次分析可能存在较大误差。

因此不能：

```text id="2cygav"
分析一次
→ 直接执行
```

更合理：

```text id="m47kx6"
AI初步观察
↓
建立参数空间
↓
生成多组候选
↓
实际演绎
↓
评价误差
↓
诊断偏差来源
↓
调整搜索空间
↓
生成新候选
```

可能偏差来源：

- 动作
- 位移
- 速度变化
- Hit Stop
- Camera
- VFX
- Weapon Trail
- 输入响应

未来需要建立 Error Diagnosis / 误差诊断机制。

---

# 18. AI Evaluation / AI评价

AI评价独立存在。

不应该只有一个总分。

应该说明：

- 哪些维度接近
- 哪些维度偏差
- 为什么评分
- Confidence / 置信度

例如：

```text id="u5q17d"
A

Timing = 91
Impact = 83
Motion = 72
VFX = 78
Camera = 84

优点：
命中反馈接近参考。

问题：
速度变化偏弱。
```

---

# 19. Human Evaluation / 人工评价

人工评价完全独立。

人工可以：

- 打分
- 排序
- 标记喜欢
- 标记不喜欢
- 指定最接近参考
- 指定最终采用
- 全部否决

人工最终拥有设计权。

---

# 20. AI评价与人工评价关系

已确认：

> **两者不互相影响。**

AI不能因为人工最终选择C，就修改以前自己的评价。

保留：

```text id="lo3fxa"
AI Preference
Human Preference
Final Decision
```

三种信息。

未来可分析：

> AI判断与设计者选择之间的偏差。

---

# 21. Iteration / 迭代

如果所有候选都不满意：

```text id="zcv7ns"
Round 1
A
B
C
D

↓

全部拒绝

↓

Round 2
E
F
G
H
```

第二轮不能简单随机修改。

应该利用上一轮信息：

- 哪些维度有效
- 哪些维度无效
- 哪些候选部分优秀
- 哪些区域已经证明无价值

然后继续搜索。

---

# 22. Blind Evaluation / 盲评价

未来可以支持：

人工评价时不显示：

- AI分数
- AI排名
- AI推荐

评价完成后再显示AI结果。

目的是减少机器评价对人的心理影响。

---

# 23. AI经济模型

原则已经确定：

> **AI Minimum Necessary Principle / AI最小必要原则**

能不用AI的地方不用AI。

### Level 0：无AI

- 数学
- 参数计算
- 依赖
- 约束
- 数据库查询
- 历史高分检索
- Godot执行
- 基础Solver

### Level 1：廉价模型

- 自然语言解析
- 参数转换
- 标签
- 数据整理

### Level 2：中等模型

- 视频阶段识别
- 动作识别
- 时间结构分析
- 特征提取

### Level 3：高级模型

- 复杂参考理解
- 高级设计分析
- 高质量候选生成
- 复杂AI评价

---

# 24. AI成本控制

比寻找便宜模型更重要：

> **减少调用次数。**

高级模型完成一次参考分析后：

> 保存为 Reference Model / Reference Knowledge Cache。

以后：

- 参数变化
- Solver
- 候选生成
- 多轮测试

尽量复用。

只有：

> 怀疑之前分析错误

才重新调用高级模型。

---

# 25. 数据持久化设计方向

数据库不是普通存档，而是：

> **Game Experience Knowledge Base / 游戏体验知识库**

保存：

- Reference
- Analysis
- Observation
- Inference
- Candidate
- Candidate Lineage
- Solver Run
- AI Evaluation
- Human Evaluation
- Human Decision
- Change Request
- Iteration
- Historical High Score
- Failure Memory
- AI Model
- Prompt Version
- Token Usage
- Cost
- Version

核心理念：

> 保存“探索过程”，而不只是保存“最终参数”。

---

# 26. 推荐数据库分层

### Game State / 游戏事实

```text id="f3b4jd"
Project
Character
Weapon
Skill
Attack
```

### Knowledge / 知识

```text id="o7z2h4"
Reference
Reference Analysis
Design Archetype
Dependencies
Constraints
Historical Knowledge
```

### Experiment / 实验

```text id="x2oj7m"
Iteration
Candidate
Solver Run
Evaluation
Change Request
Human Decision
```

### AI Operations / AI运行

```text id="w6pk0a"
AI Model
AI Task
Usage
Cost
Prompt Version
```

---

# 27. 数据结构原则

## Structured / 结构化

适合：

- 高频查询
- 排序
- 聚合
- 关联
- 版本
- 状态
- ID
- 时间
- 成本

## JSONB / 半结构化

适合：

- Intent
- Constraints
- Timeline
- Tracks
- Parameters
- Analysis Result
- AI Evaluation Detail
- Solver Search Space

原则：

> **稳定、高价值、高频使用的数据逐渐结构化；不稳定、领域专属、变化快的数据保留JSONB。**

---

# 28. Candidate Lineage / 候选血缘

必须追踪候选的来源和演化。

例如：

```text id="ye5imc"
Reference
↓
A
↓
E
↓
K
↓
Final
```

或者：

```text id="b4dly6"
B ──┐
    ├── F
D ──┘
```

这样未来可以做：

> 优秀特征重组。

---

# 29. Human Change Request / 人工修改请求

用户输入：

> “蓄力增加0.1秒。”

保存：

### 原始自然语言

### AI解释

### Parameter Change

### Intent

### Constraints

### Solver候选

### 最终是否接受

目标：

> 保留完整的人 → AI → Solver → Godot → Human Decision 链路。

---

# 30. Visual Language / 美术语言

美术不是 Combat 的同一个分析模型。

但遵循同一个上层思想：

```text id="c26t0y"
Reference
↓
Analysis
↓
Representation
↓
Intent
↓
Constraints
↓
Parameters
↓
Dependencies
↓
Generation
↓
Evaluation
↓
Optimization
↓
Human Decision
```

美术重点分析：

- 色彩
- 构图
- 材质
- 光照
- 轮廓
- 比例
- 视觉密度
- 造型语言
- 视觉层级

不是简单照搬资产。

---

# 31. 当前已完成的“设计工作”

截至 Context v0.2：

### ✅ 已确认

- 核心目标
- AI探索答案空间的定位
- Attack Language方向
- Attack Definition基本概念
- Intent / Constraints / Parameters
- 参数解耦、结果重新耦合
- Timeline / Tracks方向
- Solver定位
- 多候选机制
- 多种候选来源
- AI评价/人工评价双轨
- 人工最终决策权
- 多轮迭代
- 失败记忆
- 历史高分
- 受控探索
- 特征重组
- Godot与体验系统分离
- Node.js
- PostgreSQL
- JSONB
- pgvector未来方向
- AI最小必要原则
- AI成本缓存思路
- 数据持久化原则

---

# 32. 当前“正在讨论但尚未完成”的工作

### 🔄 进行中

## 1. Evaluation Model / 评价模型

核心问题：

> 不同实现方式下，如何判断两个攻击在体验层面是否足够接近？

---

## 2. Candidate Search / 候选搜索

需要定义：

> 怎样产生真正有设计意义的候选。

---

## 3. Reference Error Diagnosis / 参考误差诊断

需要定义：

> AI分析偏差以后，怎样定位偏差来自哪个维度，并自动调整下一轮搜索空间。

---

## 4. Dependency Model / 依赖模型

需要定义：

> 参数关系如何表达、计算，以及如何避免循环依赖。

---

## 5. Experience Metrics / 体验指标

需要研究：

> 爆发感、力量感、流畅度等概念，哪些可以转化成辅助指标。

暂不要求完全客观量化。

---

## 6. Godot Candidate Playback / Godot候选演绎

第一阶段暂接受：

> 人工观看候选。

未来再研究：

- 一键切换
- 固定场景
- 批量回放
- 自动录制
- 自动评价

---

## 7. AI Model Routing / AI模型路由

需要确定：

> 哪类任务由无模型、廉价模型、中等模型、高级模型完成。

---

## 8. Knowledge Learning / 知识积累

需要研究：

> 怎样从历史高分和失败方案中真正提炼出可复用知识，而不是简单保存记录。

---

# 33. 当前还未开始的工作

以下暂时不进入正式开发：

### ⏳ 暂未开始

- Node.js代码
- PostgreSQL实际Schema
- Godot插件
- Game Schema API具体定义
- AI API接入
- Solver代码
- Evaluation代码
- 前端UI
- 自动批量演绎
- pgvector接入
- 多游戏支持
- Unity/Unreal Adapter

---

# 34. 暂时明确不做

当前阶段不要做：

- 一开始支持所有游戏
- 一开始支持所有引擎
- 一开始自动生成完整游戏
- 一开始完全自动评价
- 一开始让AI决定最终方案
- 一开始建立过度复杂的AI Agent系统
- 一开始把所有参数拆成数据库字段
- 一开始追求还原原游戏真实底层参数

---

# 35. 当前优先级

优先级从高到低：

```text id="8o7y4w"
P0
Evaluation Model
评价模型

P0
Attack Representation
攻击表示

P0
Candidate Search
候选搜索

P0
Reference Error Diagnosis
参考误差诊断

P1
Dependency Model
依赖模型

P1
Godot Candidate Playback
候选演绎

P1
AI Model Routing
模型路由

P2
Knowledge Extraction
知识提炼

P2
Visual Language
美术语言

P3
Cross-game / Cross-engine
跨游戏 / 跨引擎
```

---

# 36. 当前讨论停留点

最后一次讨论已经确认：

> **AI Evaluation（AI评价）与 Human Evaluation（人工评价）必须保持独立。**

AI应该告诉：

- A参考了什么维度
- A为什么得到这个分数
- B为什么不同
- 各方案分别接近参考的哪些部分

人工不必参考AI结论，可独立评价。

人工最终：

- 选择一个
- 或者全部否决

全部否决则：

> 进入下一轮候选探索。

---

# 37. 当前下一步

下一步继续讨论：

# Evaluation Model / 评价模型

重点研究：

> **如何评价“不同实现方式、不同参数组合”的攻击，在体验层面是否接近同一个参考。**

尤其讨论：

- 观察指标
- AI评价维度
- 人工评价维度
- 参考与候选的对应关系
- 哪些可以自动比较
- 哪些只能由人判断
- 如何给下一轮候选提供有效反馈
- 如何避免评价模块反过来限制游戏设计

不要直接进入代码。

---

# 38. 项目核心公式

当前最核心的认知：

```text id="7xz31a"
Reference
↓
Understand
↓
Represent
↓
Explore
↓
Simulate
↓
Evaluate
↓
Decide
↓
Learn
↓
Explore Again
```

浓缩为：

> **AI帮助探索答案空间。**

而整个系统不是在寻找：

> 唯一正确答案。

而是在寻找：

> **值得尝试、能够被实际验证、最终由设计者选择的答案。**

---

# 39. 设计边界

当前默认：

- 第一阶段只服务《破咒剑士》
- 第一阶段只重点解决Combat / Attack
- 第一阶段采用Godot
- 体验系统与Godot项目分离
- AI不直接修改Godot源代码
- AI不拥有最终设计权
- AI与人工评价独立
- 数据必须持久化
- 大型资源不直接放数据库
- 高级AI结果必须可缓存
- 不要求AI还原原游戏内部真实参数
- 不要求第一次生成即正确
- 允许多轮探索
- 允许受控的不合理候选
- 失败数据有价值
- 历史高分有价值

---

# 40. Context Recovery / 上下文恢复

以后新会话可以直接说：

> **“继续 GES-Master-Context v0.2。”**

并提供本文件。

新会话默认：

1. 不重复从项目概念开始。
2. 上述“已确认”内容视为现阶段共识。
3. “正在讨论但尚未完成”不得被假装成已解决。
4. “暂未开始”不得假装已经开发。
5. 新建议必须明确属于：
   - 新建议
   - 对现有设计的修正
   - 尚未决策
6. 优先继续当前下一步，而不是重新讨论已经解决的问题。
7. 如果新的讨论推翻已有结论，应记录原因，并提高 Context Version。
8. 每形成重要决策，更新：
   - 已确认
   - 已完成
   - 待完成
   - 当前讨论点
9. 不为了“完整”而提前设计不存在的数据或功能。
10. 始终优先从真实失败点、工程限制、成本和可验证性倒推架构。

---

# 41. Version Rule / 版本规则

当发生重大设计改变时：

```text id="vp9e9e"
v0.2
↓
v0.3
↓
v0.4
```

普通讨论不一定升版本。

只有以下情况升级：

- 核心架构改变
- 核心原则改变
- 技术栈改变
- Evaluation框架重大改变
- Attack Language重大改变
- AI经济模型重大改变
- Godot连接方式重大改变

每次版本升级应记录：

```text id="ft1h27"
Version
Date
Change
Reason
Impact
```

---

# 42. 当前状态结论

目前项目已经从最初的：

> “AI能不能分析游戏手感？”

演变为：

> **建立一个以《破咒剑士》为第一应用、以Godot为执行环境、以Node.js + PostgreSQL为体验系统基础，通过Game Schema / API连接，通过AI理解参考与意图，通过Solver探索候选，通过AI/人工双轨评价，并通过历史数据不断缩小/扩展答案空间的游戏体验探索系统。**

当前不是开发阶段。

当前最重要工作：

> **继续把Evaluation、Candidate Search、Reference Error Diagnosis这三个核心问题讨论透。**