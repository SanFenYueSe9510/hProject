# GES-Master-Context
## v0.5 Update — Combat Flow as Skill-System Architecture

### 更新时间
2026-09-01

---

# 一、本次核心设计升级

经过高速连招型战斗参数考古，确认：

> **Combat Flow（战斗流）不是单纯用于“保证连招流畅”的技术模块，而是《破咒剑士》整个技能组、攻击方式和玩家战斗选择空间的设计基础设施。**

因此：

```text id="k71r2u"
Attack（单次攻击）
        +
Combat Flow（战斗流）
        ↓
Combat Experience（整体战斗体验）
```

---

# 二、Attack 与 Combat Flow 的职责正式区分

## Attack / 单次攻击

回答：

> “这一招本身打起来怎么样？”

主要关注：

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

> “这一招如何进入下一招，以及玩家在整个战斗过程中有哪些连续选择？”

主要关注：

- Input Buffer / 输入缓冲
- Cancel / 取消
- Transition / 状态衔接
- Chain / 连锁
- Branch / 分支
- Control / 控制权
- Recovery / 恢复
- Action Priority / 动作优先级
- Target Correction / 目标修正
- Combo Graph / 连招图
- Action Graph / 动作关系图

---

# 三、重要设计原则

## Attack Feel ≠ Combat Feel

单独的一招可以很好，但：

> A → B → C

仍然可能不流畅。

因为真正影响体验的可能不是 A、B、C 自身，而是：

> A 如何进入 B  
> B 如何进入 C  
> 玩家何时能够输入  
> 玩家在过程中保留多少控制权

因此：

```text id="yr6k9x"
Attack Feel
=
Local Experience
局部体验

Combat Flow
=
Relational Experience
关系体验
```

最终：

```text id="a7v81f"
Combat Experience
=
Attack Feel
+
Flow Feel
```

---

# 四、Combo 的重新定义

当前不再把 Combo / 连招简单视为：

> 普攻1 → 普攻2 → 普攻3

而更倾向：

> **Combo 是 Action Graph / 动作图的一种运行结果。**

例如：

```text id="8x5sqp"
Attack A
│
├── Attack B
├── Attack C
├── Dodge
└── Skill X
```

因此系统更上层的对象可能是：

> Action Graph / 动作关系图

而不是单独存在一个完全孤立的 Combo System / 连招系统。

---

# 五、Transition Contract / 衔接契约

每个 Action / 动作不仅描述：

> 自己如何执行。

还描述：

> 可以如何进入其他动作。

例如：

```text id="z6d4u2"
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

该概念已经确认有必要，但正式数据结构尚未确定。

---

# 六、Combat Flow 对整个技能组的意义

这次形成一个重要设计发现：

> **技能不是孤立设计，而应该同时设计“技能关系”。**

例如：

```text id="v9re73"
Fast Attack
      ↓
Heavy Attack
      ↓
Dash
      ↓
Skill
      ↓
Air Attack
```

即使只有少量基础技能，也可以通过：

- 分支
- 取消
- 输入窗口
- 控制权
- 状态条件
- 位移关系

形成大量不同玩法路径。

因此：

> **Combat Flow 可以反向指导技能组设计。**

不必先设计几十个技能，再考虑如何连接。

可以先定义：

> 玩家应该拥有哪些战斗选择。

再反向确定：

> 需要哪些技能实现这些选择。

---

# 七、Combat Flow 是系统级设计对象

未来评估一个新技能时，需要同时考虑：

### Attack Evaluation / 单招评价

这一招本身：

- 动作
- 时间
- 命中
- 位移
- VFX
- Camera
- Audio
- Impact

### Flow Evaluation / 战斗流评价

这个技能加入现有系统后：

- 是否容易进入
- 是否容易退出
- 是否造成 Flow Bottleneck / 流瓶颈
- 是否产生死路
- 是否造成选择过载
- 是否破坏已有技能节奏
- 是否改变玩家控制权
- 是否改变连招窗口
- 是否产生新的有效路径

---

# 八、Action Neighborhood / 动作邻域

Solver 不应默认重新搜索整个 Combat Graph。

修改一个动作时：

```text id="q1c7w5"
Attack A
├── B
├── C
└── Dodge
```

首先只检查：

```text id="n5v7cj"
A → B
A → C
A → Dodge
```

即：

> Action Neighborhood / 动作邻域

只有明确需要时才扩展搜索范围。

目的：

> 控制组合爆炸。

---

# 九、Dependency / 依赖关系继续采用三级概念

## Hard Dependency / 硬依赖

必须满足：

```text id="rj1jfr"
Recovery >= 0
Attack Duration >= Hit Window
```

由确定性程序处理。

---

## Soft Dependency / 软依赖

系统建议：

```text id="b51pd6"
Charge ↑
→ Energy Compression 建议 ↑
```

由 Solver 生成候选。

---

## Experience Relationship / 体验关系

例如：

```text id="1ksxmw"
Hit Stop ↑
→ Weight ↑
→ Flow 可能 ↓
```

由：

- AI
- Evaluation
- Historical Knowledge
- Human Decision

辅助处理。

---

# 十、高速连招型的核心参数发现

本轮外部资料进一步支持：

### Input / 输入

- Input Buffer
- Buffer Window
- Queue Window
- Input Priority
- Input Acceptance

### Transition / 衔接

- Cancel
- Cancel Window
- Cancel Priority
- Chain
- Transition
- Interruptibility
- Blend

### Timing / 时间

- Startup
- Active
- Recovery
- Chain Window
- Follow-up Window
- Hit Confirm Window

### Motion / 动作

- Speed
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

### Feedback / 反馈

- Hit Stop
- Enemy Reaction
- VFX Timing
- Camera
- Audio

### Control / 控制权

- Move Allowed
- Turn Allowed
- Dash Cancel
- Jump Cancel
- Attack Cancel
- Control Recovery

公开开发资料支持这些机制确实会影响高速、连招、响应与流畅体验。例如 God of War 战斗设计资料详细区分了不同 Cancel（取消）类型和 Buffer（缓冲）方式；Arc System Works 直接强调 combo 游戏中的 control response（控制响应）；PlatinumGames 的 Bayonetta 设计则展示了攻击与闪避、空间移动之间如何重新组合。

---

# 十一、新的高层概念：Flow Parameter / 战斗流参数

现在区分：

## Local Parameter / 局部参数

只影响单个 Action。

例如：

```text id="gb73rv"
Charge Time
Swing Speed
Hit Stop
```

---

## Relational Parameter / 关系参数

主要定义 Action 与 Action 之间的关系。

例如：

```text id="lq1ds6"
Cancel Window
Transition Time
Input Buffer
Branch Condition
Control Recovery
```

---

# 十二、高速连招型的新理解

高速连招型不是：

> “把动画播放得更快。”

更准确的定义：

> **提高玩家意图到下一动作之间的连续响应能力，并降低状态转换摩擦，同时保持动作可读性。**

因此：

```text id="a4k9gy"
Speed Feeling
=
Animation Speed
+
Input Responsiveness
+
Transition Speed
+
Control Freedom
+
Flow Continuity
```

这只是概念表达，不是数学公式。

---

# 十三、重要发现：VFX 不是越强越好

Bayonetta 2 的开发者明确提出：

> 战斗特效不能遮挡玩家动作。

因此：

> Visual Feedback / 视觉反馈

必须和：

> Readability / 可读性

同时考虑。

所以未来 Evaluation 不能简单：

```text id="hymtfv"
VFX ↑
→ Feel ↑
```

而应该考虑：

```text id="5h9s9a"
VFX
+
Motion Visibility
+
Readability
```

之间的平衡。

---

# 十四、重要发现：同一个参数在不同 Combat Archetype 中意义可能不同

例如：

```text id="kg6a7y"
Hit Stop ↑
```

可能：

### Weight-oriented / 重量型

增强：

> Weight / Impact

### Fast Combo / 高速连招型

可能降低：

> Flow / Continuity

因此：

> **参数不是绝对好坏，而是相对于 Combat Archetype 的意义。**

这会影响后续 Solver 和 Evaluation Profile。

---

# 十五、Candidate Generation / 候选生成

高速连招型候选不应只是参数随机扰动。

应该：

```text id="i5bcg9"
Design Strategy
设计策略
↓
Candidate Family
候选族
↓
Specific Candidate
具体候选
```

例如：

- High Responsiveness / 高响应
- High Freedom / 高自由
- Strict Execution / 严格执行
- High Mobility / 高机动
- High Continuity / 高连续
- Hybrid / 混合
- Exploratory / 探索

---

# 十六、Evaluation / 评价

未来候选需要至少区分：

### Reference Similarity / 参考相似度

> 与参考表现有多接近。

### Attack Quality / 单招质量

> 这一招本身是否表现良好。

### Flow Compatibility / 战斗流兼容性

> 加入当前技能体系后是否保持整体流畅。

### Novelty / 新颖性

> 是否探索到与现有方案不同的方向。

这些指标不是互相替代。

最终仍由 Human Decision / 人工决策决定。

---

# 十七、当前项目状态

## ✅ 已完成 / 已形成设计共识

- 项目核心定位
- AI探索答案空间
- Attack Language
- Attack Definition
- Intent / Constraints / Parameters
- Timeline / Tracks
- Dependency概念
- Solver定位
- 多候选机制
- 多来源候选
- AI / 人工双轨评价
- 人工最终决策
- 多轮迭代
- 失败记忆
- 历史高分
- 受控探索
- 特征重组
- Godot独立项目
- Node.js体验系统
- PostgreSQL
- JSONB
- pgvector未来方向
- AI最小必要原则
- AI成本缓存
- 高速连招型参数考古
- Attack / Combat Flow 两层架构
- Action Graph概念
- Transition Contract概念
- Action Neighborhood概念
- Combat Flow作为技能组设计基础设施

---

# 十八、🔄 当前正在研究

## Combat Parameter Archaeology / 战斗参数考古

当前已完成：

> Round 1 — 高速连招型

接下来：

> **整理高速连招型完整 Parameter Matrix / 参数矩阵。**

重点不是继续无上限增加参数，而是：

> 从大量候选参数中筛选“真正值得成为 Design Control Parameter / 设计控制参数”的变量。

筛选原则：

```text id="j4v7k1"
Perceptibility
可感知

×
Controllability
可控制

×
Relevance
相关性
```

---

# 十九、⏳ 尚未完成

- 高速连招型完整参数证据矩阵
- 高速连招型 Flow Parameter 完整模型
- Action Graph 正式数据结构
- Transition Contract 正式数据结构
- Evaluation Model
- Candidate Search
- Reference Error Diagnosis
- Experience Metrics
- 《破咒剑士》参数筛选
- Attack Language v1
- Godot Candidate Playback
- AI Model Routing
- Knowledge Extraction

---

# 二十、下一步

继续高速连招型参数考古，但进入下一阶段：

> **从“参数有哪些”转向“哪些参数值得控制”。**

重点回答：

1. 哪些变量玩家真正明显感知？
2. 哪些变量是设计师真正需要调节的？
3. 哪些参数应该隐藏在 Solver 内部？
4. 哪些参数应该暴露为 Control Parameter？
5. 哪些参数其实应该上升为 Composite Parameter？
6. 哪些参数实际上属于 Combat Flow，而不是 Attack？
7. 哪些参数需要同时影响多个 Action？
8. 哪些关系需要形成 Hard / Soft / Experience 三种依赖？

完成后再进入：

> Round 2 — 重量冲击型。

---

# 二十一、当前最重要的新设计原则

> **技能设计不是只设计“技能是什么”，还要设计“技能可以去哪里”。**

因此：

```text id="ifd90e"
Skill Design
=
Attack Design
+
Flow Design
```

而：

```text id="16fzwy"
Combat System
=
Collection of Attacks
+
Network of Relationships
```

---

# 二十二、当前核心目标

最终不是：

> AI替设计者生成技能。

而是：

> **让设计者可以快速探索整个战斗动作空间。**

设计者可以：

```text id="w7j4e8"
从一个想法出发
↓
产生多个技能候选
↓
产生多个Flow候选
↓
在Godot实际演绎
↓
AI独立分析
↓
人工判断
↓
保留/否决
↓
继续探索
```

因此整个系统真正探索的是：

> **Combat Design Space / 战斗设计空间**