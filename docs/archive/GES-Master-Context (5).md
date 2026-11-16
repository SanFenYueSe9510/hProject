# GES-Master-Context
## v0.7 Update — Composite Parameter as Search Target

### 项目
《破咒剑士》 / Game Experience System

### 当前阶段
概念设计 / 架构研究 / Combat Parameter Archaeology

---

# 一、本次正式确认

## Composite Parameter / 复合参数

正式定义为：

> **高层设计控制目标，用于指导 Solver 在底层参数空间中寻找多个可能实现。**

它不是：

- 固定公式
- 参数平均值
- 一对一映射
- 固定权重表
- 必然对应同一组底层参数

核心关系：

```text id="1yq3v8"
Composite Parameter
复合参数
        ↓
Search Objective
搜索目标
        ↓
Solver
求解器
        ↓
Candidate Implementations
候选实现
```

---

# 二、正式确认的新原则

> **高层参数不能强行一对一映射到底层参数。**

例如：

```text id="4ss8w7"
Transition Responsiveness +10
```

不能固定规定：

```text id="h1f5z8"
Cancel Window +5%
Recovery -5%
Blend -5%
```

每一个 Action / 动作都可以根据：

- Flow Role / 战斗流角色
- Intent / 意图
- Constraints / 约束
- 当前参数状态
- Action Neighborhood / 动作邻域
- Dependencies / 依赖
- Historical Knowledge / 历史知识

产生不同的底层实现。

---

# 三、Composite Parameter 的正确理解

例如：

> Transition Responsiveness / 衔接响应

不是：

```text id="p8r1su"
一个数值
```

而是：

```text id="g6w8jq"
目标：
提高动作衔接的响应程度

允许：
修改多个相关参数

禁止：
破坏核心动作

目标：
保持当前Flow Role

搜索：
多个可行实现
```

因此更接近：

> **Semantic Search Target / 语义搜索目标**

而不是普通游戏参数。

---

# 四、Composite Parameter 支持两种表达方式

当前暂定：

## Continuous / 连续型

例如：

```text id="0qf9e7"
Transition Responsiveness
0.0 ───────── 1.0
```

适合：

- 响应
- 自由度
- 爆发
- 流畅
- 控制感

---

## Discrete / 离散型

例如：

```text id="mz7f69"
Motion Style

Slow
Medium
Fast
Burst
```

适合：

- 设计原型
- 动作风格
- Flow Role
- 候选策略

---

## 最终采用 Hybrid / 混合模式

同一个高层概念可以：

> 用离散 Design Archetype / 设计原型确定搜索方向，再用连续 Composite Parameter 调整程度。

例如：

```text id="3j2d9a"
Archetype:
Fast Burst

+
Motion Burst:
0.72
```

---

# 五、Flow Role / 战斗流角色正式定位

Flow Role 不是简单标签。

它是：

> **技能在 Combat Flow / 战斗流中承担的职责。**

当前基础角色：

- Opener / 起手
- Extender / 延展
- Finisher / 收尾
- Mobility / 机动
- Defensive / 防御
- Counter / 反击

支持：

```text id="h9q0h1"
Primary Role
主要角色

Secondary Role
次要角色
```

---

# 六、Flow Role 不直接决定参数

例如：

```text id="ue1m9e"
Extender
```

不是固定：

```text id="g8u7b4"
Recovery = 0.2
Cancel = 0.4
```

而是提供：

> **Prior / 搜索先验**

例如：

```text id="v5l0qc"
Extender
→
倾向：
高Transition
低Recovery
多个Exit
较高Control
```

Solver 仍然可以产生不同实现。

---

# 七、Flow Role 与 Skill Design / 技能设计的关系

未来：

```text id="1d5b3f"
Skill
│
├── Identity
│   技能身份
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

这样设计者可以从：

> “我需要一个什么技能？”

升级为：

> **“我的战斗系统需要一个承担什么职责的技能？”**

---

# 八、Flow Role 可能不是完整封闭集合

当前倾向：

> **基础内置角色 + Secondary Role + 未来允许自定义角色。**

未来可能出现：

```text id="ph5i4m"
Launcher
启动型

Gap Closer
接近型

Reset
重置型

Resource Builder
资源构建型

Punisher
惩罚型
```

暂时不加入第一版。

---

# 九、Flow Role Coverage / 战斗流角色覆盖

未来系统可分析当前技能组：

```text id="4kx9o6"
Opener × 4
Extender × 2
Finisher × 5
Mobility × 1
Defensive × 0
Counter × 0
```

系统可提示：

> 当前技能组可能缺少防御或反击型出口。

但这只是：

> Advisory / 建议

不是 Constraint / 硬约束。

---

# 十、Composite Parameter 第一批候选

高速连招型暂定：

### Response / 响应度

关联：

- Input Buffer
- Input Acceptance
- Queue
- Activation

---

### Transition Responsiveness / 衔接响应

关联：

- Cancel Window
- Recovery
- Blend
- Transition Time

---

### Control Freedom / 控制自由度

关联：

- Move Permission
- Turn Permission
- Dash Cancel
- Target Correction

---

### Motion Burst / 动作爆发

关联：

- Acceleration
- Peak Speed
- Speed Curve
- Pose Expansion

---

### Impact Feel / 冲击感

关联：

- Hit Timing
- Hit Stop
- Enemy Reaction
- Camera
- VFX
- Audio

---

### Readability / 可读性

关联：

- VFX Density
- Camera
- Motion Visibility
- Enemy Visibility

注意：

> 以上不是固定公式。

它们是：

> **可能相关的参数集合 + 搜索关系。**

---

# 十一、Composite Parameter 必须支持 Lock / 锁定

例如：

```text id="s4d0yw"
Transition Responsiveness ↑

Locked:
Recovery

Allowed:
Cancel
Buffer
Blend
```

这表示：

> 设计者可以控制 Solver 的搜索边界。

---

# 十二、Composite Parameter 必须支持 Scope / 作用范围

例如：

```text id="3f9w8a"
Local
局部

Neighbor
动作邻域

Flow
战斗流

Global
全局
```

这决定 Solver 是否能够扩大影响范围。

---

# 十三、Candidate Generation / 候选生成的新层级

当前正式采用：

```text id="j8y3tu"
Design Intent
设计意图
        ↓
Flow Role / Archetype
战斗流角色 / 设计原型
        ↓
Composite Parameters
复合参数
        ↓
Search Space
搜索空间
        ↓
Specific Candidates
具体候选
```

而不是：

```text id="0q8n6v"
AI直接猜几十个参数
```

---

# 十四、Solver 的新定位

Solver 不是：

> 从 Composite Parameter 直接计算唯一 Runtime Parameter。

而是：

> **根据高层搜索目标，在约束、依赖和现有状态下寻找多个可行底层实现。**

形式上：

```text id="qj7zq3"
Search Target
+
Constraints
+
Dependencies
+
Current State
+
History
        ↓
Solver
        ↓
Candidate A
Candidate B
Candidate C
...
```

---

# 十五、一个新的重要原则

## Same Intent, Multiple Implementations

同一个高层目标允许多个实现。

例如：

```text id="5o8w3h"
目标：
Transition Responsiveness ↑
```

可能得到：

```text id="z4e5ay"
A：
提前Cancel

B：
缩短Blend

C：
增加Input Buffer

D：
减少Recovery

E：
组合A+B

F：
保持Recovery不变，只提高输入响应
```

最终人工选择。

---

# 十六、这会直接降低系统耦合

设计层：

```text id="d9r8s0"
“我要更顺”
```

不需要知道：

```text id="sp0k3q"
Godot AnimationTree
具体状态
具体Node
具体Blend
具体代码
```

Solver 负责翻译。

因此：

> **Experience Language / 体验语言**

和：

> **Godot Runtime / Godot运行时**

继续保持独立。

---

# 十七、当前高速连招型状态

## ✅ 已确认

- Parameter Pool / 参数池
- Design Control Map / 设计控制图
- Flow Relationship Map / 战斗流关系图
- Action Level / 单招层
- Flow Level / 战斗流层
- Response
- Transition
- Recovery
- Motion
- Control
- Flow Structure
- Flow Role
- Composite Parameter
- Search Target
- Action Neighborhood
- Hard / Soft / Synergy / Conflict
- Local / Neighbor / Flow / Global Scope
- Candidate Family
- Candidate Search
- AI / Human 独立评价

---

## 🔄 正在收敛

- Flow Role 最终集合
- Composite Parameter 最终集合
- Search Space 表达
- Flow Relationship
- Action Graph
- Transition Contract
- Evaluation
- Solver

---

## ⏳ 尚未完成

- 高速型最终参数矩阵
- 《破咒剑士》实际参数筛选
- Attack Language v1
- Combat Flow Language v1
- Godot Runtime Contract
- Godot Candidate Playback
- AI Model Routing

---

# 十八、当前最重要的原则

> **高层设计语言不应该被底层实现绑架。**

因此：

```text id="7m2r4c"
Intent
≠
Composite Parameter
≠
Runtime Parameter
≠
Godot Implementation
```

它们之间通过：

> **Solver + Dependency + Constraints**

进行转换。

---

# 十九、下一步

继续高速连招型收敛。

下一重点：

> **Flow Role + Composite Parameter 的真实组合关系。**

需要研究：

1. 一个 Flow Role 应该拥有哪些默认搜索倾向？
2. 哪些 Composite Parameter 是所有角色共享的？
3. 哪些 Composite Parameter 只适合某些角色？
4. 一个角色同时拥有两个高层目标时，Solver 如何处理冲突？
5. 怎样避免 Composite Parameter 数量重新膨胀？
6. 最终哪些东西应该进入《破咒剑士》第一版？

完成后，再进入第二类：

> **Heavy Impact / 重量冲击型**

用第二种范式验证目前提取出的通用模型。