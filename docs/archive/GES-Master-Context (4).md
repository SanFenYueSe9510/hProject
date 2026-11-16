# GES-Master-Context
## v0.6 Update — Flow Role & Composite Parameter

### 项目
《破咒剑士》 / Game Experience System

### 当前阶段
概念设计 / 架构研究 / Combat Parameter Archaeology

---

# 一、本次核心升级

高速连招型研究进一步确认：

> 单个 Skill / 技能不能只由“它本身的攻击表现”定义。

一个完整技能至少需要：

```text id="p2x9sl"
Skill
│
├── Attack Definition
│   攻击定义
│
├── Flow Role
│   战斗流角色
│
└── Transition Contract
    衔接契约
```

其中：

### Attack Definition / 攻击定义

回答：

> 这招本身怎么运行、怎么表现。

### Flow Role / 战斗流角色

回答：

> 这招在整个战斗流中为什么存在、承担什么职责。

### Transition Contract / 衔接契约

回答：

> 这招可以怎样进入其他动作、在什么条件下进入。

---

# 二、Flow Role / 战斗流角色

Flow Role 不是简单标签，而是：

> **一个技能在 Combat Flow / 战斗流中的设计职责。**

当前候选角色：

### Opener / 起手型

主要职责：

- 发起战斗
- 接近目标
- 建立战斗节奏
- 提供稳定入口

常见特征：

- 较容易命中
- 较高接近能力
- 较低进入门槛
- 较多后续出口

---

### Extender / 延展型

主要职责：

- 延长攻击链
- 保持战斗连续性
- 将前一个动作继续导向其他动作

常见特征：

- 较低 Transition Cost / 衔接成本
- 较多取消窗口
- 多个后续出口
- 较高 Flow Compatibility / 战斗流兼容性

---

### Finisher / 收尾型

主要职责：

- 提供明确的结束
- 形成强烈反馈
- 结束当前攻击循环

常见特征：

- 高 Impact / 冲击
- 较明显 Recovery / 恢复
- 较少后续出口
- 较高资源或风险成本

---

### Mobility / 机动型

主要职责：

- 改变空间位置
- 接近 / 脱离 / 重新定位

关注：

- Distance / 距离
- Direction / 方向
- Target Correction / 目标修正
- Turn Control / 转向控制

---

### Defensive / 防御型

主要职责：

- 规避
- 化解攻击
- 重建战斗节奏

可能涉及：

- Invulnerability / 无敌窗口
- Dodge Cancel / 闪避取消
- Counter Window / 反击窗口
- Recovery Control / 恢复控制

---

### Counter / 反击型

主要职责：

- 响应敌方行为
- 利用特定时机获得优势

关注：

- Reaction Window / 反应窗口
- Timing Precision / 时机精度
- Counter Reward / 反击收益

---

# 三、Flow Role 不一定是互斥标签

一个技能可以拥有：

```text id="9lxx3f"
Primary Role
主角色

Secondary Role
次角色
```

例如：

```text id="z8y7lr"
Skill A

Primary:
Opener

Secondary:
Mobility
```

另一个：

```text id="6s72bj"
Skill B

Primary:
Extender

Secondary:
Mobility
```

这样一个技能可以：

> 既负责延展连招，又承担空间调整。

不应强制一个技能只能属于一个角色。

---

# 四、Flow Role 的真正作用

Flow Role 不只是用于分类。

它可以参与：

### Candidate Generation / 候选生成

系统可以生成：

> “我现在缺一个 Extender / 延展型技能。”

然后围绕这一职责生成候选。

---

### Flow Validation / 战斗流验证

例如当前：

```text id="q9t4nk"
Opener
Opener
Opener
Finisher
```

系统可能发现：

> 缺少稳定的 Extender。

这不是“错误”，而是：

> 设计结构上的观察结果。

---

### Skill Set Design / 技能组设计

系统可以反向分析：

> 当前技能组有哪些职责？

例如：

```text id="dm8z5a"
Opener × 5
Extender × 1
Finisher × 4
Mobility × 0
Counter × 0
```

可能提示：

> 战斗流可能缺乏中间连接和空间调整。

但系统只能提出建议，不能自动决定设计。

---

# 五、Flow Role 进一步产生一个新的设计概念

## Flow Role Coverage / 战斗流角色覆盖度

不是说：

> 技能越多越好。

而是看：

> **整个技能组的不同战斗职责是否得到合理覆盖。**

例如：

```text id="5v0l9r"
Opening
████████
Extension
██
Finishing
██████
Mobility
█
Defense
██
Counter
█
```

这可以帮助你从：

> “我还缺什么技能？”

转变成：

> **“我还缺什么战斗能力？”**

这个概念暂时属于设计工具层，尚未定为强规则。

---

# 六、Flow Role 与 Attack Definition 的关系

两者不能混。

例如同一个：

> Heavy Slash / 重斩

可以有不同 Flow Role。

### 版本 A

```text id="f4y9wp"
Heavy Slash

Role:
Finisher
```

设计重点：

- 高冲击
- 高击退
- 较长 Recovery

### 版本 B

```text id="n6r2qv"
Heavy Slash

Role:
Extender
```

设计重点：

- 较短 Recovery
- 更宽 Transition
- 更多后续出口

也就是说：

> **Attack 的“动作”相同或相似，不代表它在 Combat Flow 中的功能相同。**

---

# 七、Composite Parameter / 复合参数正式进入架构

核心定义：

> **Composite Parameter / 复合参数，是由多个底层 Runtime Parameter / 运行参数共同形成的高层设计控制变量。**

它不是单一的数值来源。

例如：

### Flow Responsiveness / 战斗流响应度

可能由：

```text id="j2ot0b"
Input Buffer
+
Activation Delay
+
Cancel Window
+
Recovery
+
Transition Time
```

共同构成。

---

# 八、Composite Parameter 的意义

设计者不应该被迫理解所有底层参数。

例如设计者只需要：

> “我要这个技能接得更顺。”

系统可以理解为：

```text id="4k0r7a"
Flow Responsiveness ↑
```

然后 Solver 生成多个具体实现：

### Candidate A

```text id="x3hzq8"
Cancel Window +0.03
Recovery -0.02
```

### Candidate B

```text id="z7wq2j"
Input Buffer +0.02
Blend Duration -0.01
```

### Candidate C

```text id="p4j0mt"
Transition Window +0.04
但保持原Recovery
```

这些都是不同实现。

---

# 九、Composite Parameter 不是简单数学平均

例如：

```text id="8tp2v7"
Flow Responsiveness
```

不能简单：

```text id="c5f7q3"
(Buffer + Cancel + Recovery) / 3
```

因为不同参数的影响：

- 方向不同
- 强度不同
- 上下文不同
- 可能互相冲突

因此 Composite Parameter 更接近：

> **一个高层语义控制器 / Semantic Control（语义控制）。**

而不是简单公式。

---

# 十、当前候选 Composite Parameter

高速连招型暂时考虑：

### Response / 响应

可能关联：

- Input Buffer
- Activation
- Queue

### Transition Responsiveness / 衔接响应

可能关联：

- Cancel Window
- Transition Time
- Blend
- Recovery

### Control Freedom / 控制自由度

可能关联：

- Move Permission
- Turn Permission
- Dash Cancel
- Target Correction

### Motion Burst / 动作爆发

可能关联：

- Acceleration
- Peak Speed
- Speed Curve
- Pose Expansion

### Impact Feel / 命中冲击

可能关联：

- Hit Timing
- Hit Stop
- Enemy Reaction
- Camera
- VFX
- Audio

### Readability / 可读性

可能关联：

- VFX Density
- Camera Shake
- Motion Visibility
- Enemy Visibility

以上均属于候选，不代表最终都要实现。

---

# 十一、Composite Parameter 应该允许“展开”

例如设计者看到：

```text id="y6z1ct"
Transition Responsiveness = 0.75
```

点击展开后看到：

```text id="k1r9x4"
Cancel Window
+0.03

Recovery
-0.02

Blend Duration
-0.01
```

这样既提供：

> 高层设计控制

又提供：

> 底层透明度。

---

# 十二、Composite Parameter 应该支持“锁定”

这是一个非常重要的新需求。

例如：

```text id="up8m0k"
Transition Responsiveness ↑

但：

Recovery
LOCKED
```

那么 Solver 只能从：

```text id="19f0e6"
Cancel
Buffer
Blend
```

里面寻找方案。

这会避免：

> Solver 为了优化一个目标而随意修改设计者不希望改变的参数。

---

# 十三、Composite Parameter 也应该支持范围

不是：

```text id="w3a6km"
Flow = 0.83
```

就结束。

更合理：

```text id="6x6j3a"
Flow Responsiveness

Target:
High

Allowed Range:
0.70 - 0.90

Locked:
Recovery

Priority:
High
```

然后 Solver 在范围里搜索。

---

# 十四、Composite Parameter 会直接降低 Candidate Search 的组合爆炸

以前：

```text id="lo6rj7"
10个参数
×
5个取值
=
9,765,625
```

有高层 Composite Parameter 后：

```text id="2l3xk0"
Flow Responsiveness
Motion Burst
Control Freedom
Impact
```

Solver 先在高层空间搜索：

```text id="y8z1dp"
High / Medium / Low
```

然后只对真正相关的底层参数展开。

这会显著减少搜索空间。

这是 Composite Parameter 进入系统的一个核心理由。

---

# 十五、Composite Parameter 还可以成为 AI 的主要沟通语言

AI 不一定直接说：

```text id="4dr5c9"
Cancel +0.032
Blend -0.018
Recovery -0.021
```

更适合：

> “这个方案主要提高了 Transition Responsiveness / 衔接响应，同时尽量保持 Recovery / 收招时间。”

然后系统再生成精确参数。

这样：

> AI 在语义层工作。

> Solver 在参数层工作。

---

# 十六、目前可以形成新的层级结构

```text id="7p6zkn"
Experience Intent
体验意图
      ↓
Flow Role / Composite Parameter
战斗流角色 / 复合参数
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

例如：

```text id="q9i3rl"
“我要更容易连起来”
        ↓
Transition Responsiveness
衔接响应
        ↓
Cancel Window
Recovery
Buffer
Blend
        ↓
Godot
```

---

# 十七、Flow Role 与 Composite Parameter 可以互相影响

例如：

### Extender / 延展型

通常可能偏向：

```text id="72olhy"
Transition Responsiveness ↑
Recovery ↓
Control Freedom ↑
```

### Finisher / 收尾型

通常可能偏向：

```text id="f6r9oe"
Impact ↑
Recovery ↑
Transition Freedom ↓
```

这些只是设计趋势，不应作为绝对规则。

真正数值仍需要通过：

> Constraint + Solver + Evaluation + Human Decision

确定。

---

# 十八、这会让 Skill Design / 技能设计变得非常清晰

设计一个新技能时，可以按：

```text id="u5gbqk"
1. Flow Role
   我为什么需要它？

2. Intent
   我要玩家感觉什么？

3. Transition Contract
   它能从哪里来、去哪里？

4. Attack Definition
   它本身怎么表现？

5. Composite Parameters
   我主要控制哪些高层变量？

6. Runtime Parameters
   最终具体怎么执行？
```

这样技能开发就从：

> “我要做一个技能。”

变成：

> **“我在战斗系统中需要一个承担 X 职责的技能。”**

---

# 十九、当前仍然不能过度确定的部分

以下尚未定案：

### Flow Role 是否只有：

- Opener
- Extender
- Finisher
- Mobility
- Defensive
- Counter

还是应该允许：

> 用户自定义角色。

目前倾向：

> **内置基础角色 + 允许组合/扩展。**

---

### Composite Parameter 是否有固定公式？

目前倾向：

> **不是简单固定公式。**

可以由：

- 权重
- 规则
- Dependency
- Solver
- 历史数据

共同形成。

---

### Experience Metric 是否直接控制 Composite Parameter？

目前倾向：

> 不直接绑定。

例如：

```text
Explosiveness ↑
```

不是：

```text
Acceleration +20%
HitStop +10%
```

固定映射。

而是：

> 提供目标，Solver 产生多个可能实现。

---

# 二十、当前高速连招型的三个核心层级

已经逐渐形成：

```text id="b64hpv"
Attack Level
单次攻击

Flow Level
战斗流

Design Space Level
设计空间
```

其中：

### Attack

描述：

> “怎么打。”

### Flow

描述：

> “怎么连接。”

### Design Space

描述：

> “可以有哪些不同打法。”

这第三层并不是一个游戏运行层，而是体验系统进行探索的层。

---

# 二十一、本轮重要设计结论

> **Flow Role 定义技能的战斗职责。**

> **Composite Parameter 定义设计者真正应该控制的高层旋钮。**

> **Runtime Parameter 负责具体执行。**

三者分别回答：

```text id="jy6e2f"
为什么存在？
        ↓
怎么控制？
        ↓
怎么执行？
```

---

# 二十二、当前项目状态

## ✅ 已形成共识

- Attack / Combat Flow 两层
- Flow Role / 战斗流角色
- Transition Contract / 衔接契约
- Action Graph / 动作关系图
- Action Neighborhood / 动作邻域
- Design Control Map / 设计控制图
- Parameter Pool / 参数池
- Composite Parameter / 复合参数
- Local / Transition / Neighborhood / Global Scope
- Hard / Soft / Synergy / Conflict Dependency
- Candidate Family / 候选族
- AI Evaluation / AI评价
- Human Evaluation / 人工评价
- 多轮 Candidate Search / 候选搜索
- AI 最小必要原则
- Node.js + PostgreSQL + Godot 分离架构

---

# 二十三、🔄 当前正在研究

## 高速连招型

重点：

- Flow Parameter
- Flow Role
- Composite Parameter
- Action Graph
- Transition Contract
- Design Control Map
- Flow Relationship Map
- Candidate Search

---

# 二十四、⏳ 尚未完成

- 高速型完整 Parameter Matrix
- 高速型 Flow Relationship Matrix
- Composite Parameter 正式计算方式
- Flow Role 正式 Schema
- Action Graph 正式 Schema
- Transition Contract 正式 Schema
- Evaluation Model
- Solver Model
- 《破咒剑士》最终参数筛选
- Attack Language v1

---

# 二十五、下一步

高速连招型进入最后一轮收敛。

重点不再继续增加概念，而是：

> **确定哪些 Flow Role、Composite Parameter 和底层 Control Parameter 真正应该进入《破咒剑士》的第一版战斗系统。**

之后再进入第二类：

> **Heavy Impact / 重量冲击型**

通过第二种范式反向验证：

- 哪些是 Universal Combat Parameter / 通用战斗参数
- 哪些是 Fast Combo-specific Parameter / 高速连招专属参数
- 哪些参数作用方向会发生反转
- 哪些 Composite Parameter 可以跨范式存在