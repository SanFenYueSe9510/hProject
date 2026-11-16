# GES-Master-Context
## v0.4 Update — Attack & Combat Flow Architecture

---

# 本次核心架构升级

## Attack（单次攻击）与 Combat Flow（战斗流）正式确认为两个不同层级。

核心原则：

> **Attack Feel（单招手感）与 Combat Feel（整体战斗体验）不是同一个概念。**

```text id="s0t6m7"
Combat Experience
│
├── Attack Feel
│   单次攻击体验
│
└── Combat Flow
    战斗流体验
```

---

# 1. Attack Level / 单次攻击层

回答：

> “这一招本身打起来怎么样？”

包含：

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

# 2. Combat Flow Level / 战斗流层

回答：

> “这一招如何进入下一招，以及整个战斗系统如何持续保持流畅？”

包括：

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
- Action Graph / 动作图

---

# 3. 新核心原则

> **Combat Experience = Attack Feel + Combat Flow**

单个攻击可以很好，但整个战斗仍然可能不流畅。

原因可能存在于：

> 动作之间的关系，而不是动作自身。

---

# 4. Combo 不再被视为完全独立的系统

当前更倾向：

> **Combo / 连招是 Action Graph / 动作图的一种运行结果。**

例如：

```text id="6lrq87"
Attack A
   │
   ├── Attack B
   ├── Attack C
   └── Dodge
```

复杂连招：

```text id="y3fj27"
A
↓
B
├── C
├── D
└── Skill
```

因此未来系统可能需要：

> Action Graph / 动作关系图

而不是只存在：

> Combo System / 连招系统。

---

# 5. Transition Contract / 衔接契约

一个 Action 除了描述自己：

> 如何执行。

还需要描述：

> 可以如何进入其他 Action。

例如：

```text id="smh7pp"
Attack A

Can Transition To:
- Attack B
- Attack C
- Dodge
- Skill X

Conditions:
- t >= 0.23s
- Hit Confirm
- Input Buffer
- Resource >= required
```

该概念目前已建立，但正式数据结构尚未确定。

---

# 6. Solver Scope / Solver作用范围

新增重要限制：

> **Solver 不应默认搜索整个 Combat Graph。**

需要优先采用：

> **Action Neighborhood / 动作邻域**

例如：

```text id="3g04m6"
A
├── B
├── C
└── Dodge
```

修改 A 时主要重新计算：

```text
A → B
A → C
A → Dodge
```

而不是全游戏全局搜索。

原因：

> 防止组合空间爆炸。

---

# 7. Dependency / 依赖关系的三级划分

## Hard Dependency / 硬依赖

程序必须遵守。

例如：

```text
Recovery >= 0
Attack Duration >= Hit Window
```

---

## Soft Dependency / 软依赖

Solver 可以提出调整建议。

例如：

```text
Charge ↑
→ Energy Compression 建议 ↑
```

---

## Experience Relationship / 体验关系

例如：

```text
Hit Stop ↑
→ Weight ↑
→ Flow 可能下降
```

主要交给：

- AI
- Evaluation
- Historical Knowledge
- Human Decision

处理。

---

# 8. Combat Flow 是跨 Attack 的系统属性

例如：

```text id="0v7l5l"
Recovery -0.05s
```

可能影响：

- 下一攻击
- 闪避
- 技能
- 输入缓冲
- 连招窗口
- 控制权恢复

因此：

> 单个参数可能属于一个 Attack，但它的影响可能属于 Combat Flow。

---

# 9. Evaluation 更新

未来 Candidate Evaluation 至少区分：

### Attack Evaluation / 单招评价

- Timing
- Motion
- Movement
- Hit
- VFX
- Camera
- Audio
- Impact

### Flow Evaluation / 战斗流评价

- Responsiveness / 响应
- Flow / 流畅
- Control / 控制
- Transition Quality / 衔接质量
- Combo Continuity / 连招连续性
- Readability / 可读性
- Choice Freedom / 选择自由度

---

# 10. Reference Analysis 更新

未来 AI 分析参考攻击时，可以分别进行：

### Action Analysis
动作分析

回答：

> “这一招本身是什么样？”

### Transition Analysis
衔接分析

回答：

> “这一招如何进入下一招？”

### Flow Analysis
战斗流分析

回答：

> “整个动作链为什么感觉连续？”

这三者不应强行混成一份分析结果。

---

# 11. 当前阶段复杂度控制原则

虽然 Attack + Combat Flow 增加了系统复杂度，但属于：

> **必要复杂度，而不是功能堆叠。**

控制复杂度的原则：

1. Attack 与 Flow 分层。
2. Solver 优先局部搜索。
3. 不默认全局重算。
4. Hard / Soft / Experience Dependency 分离。
5. 第一阶段人工演绎。
6. 第一阶段不做全自动 Combat Optimization。
7. 先服务《破咒剑士》。
8. 不提前做跨游戏全局抽象。

---

# 12. 当前可行性判断

## 《破咒剑士》内部版本

可行性：

> **高**

---

## AI参考分析 + 多候选探索

可行性：

> **中高**

主要风险：

> Reference Analysis / 参考分析误差。

应通过：

- 多候选
- 置信度
- 多模型/多模板
- 实际演绎
- AI评价
- 人工评价
- 多轮搜索

解决。

---

## 全自动、大规模、跨游戏版本

可行性：

> **中等，需要长期迭代。**

主要风险：

- 参数组合爆炸
- Action Graph 规模
- 不同游戏机制
- 不同体验语义
- 自动评价
- AI成本

暂不作为第一阶段目标。

---

# 13. 当前核心设计哲学更新

> **系统不是保证“正确答案”，而是降低设计探索的成本。**

更具体：

```text
Human Intent
        ↓
AI Understanding
        ↓
Candidate Space
        ↓
Godot Simulation
        ↓
AI Evaluation
+
Human Evaluation
        ↓
Human Decision
        ↓
Next Search
```

目标：

> 用系统减少设计师在无意义试错、重复调参和跨系统协调上的时间。

而不是：

> 用AI取代设计师。

---

# 14. 当前新增关键概念

```text id="yv3x2w"
Attack Feel
Combat Feel

Attack Level
Flow Level

Action Graph
Transition Contract
Action Neighborhood

Attack Evaluation
Flow Evaluation
```

以上部分已进入当前架构讨论。

---

# 15. 当前状态

✅ Attack / Combat Flow 两层确认

✅ Combat Flow 成为正式架构层

✅ Combo Graph / Action Graph 概念确认

✅ Transition Contract 概念确认

✅ Action Neighborhood 概念确认

✅ Solver 局部搜索原则确认

✅ Dependency 三级划分形成

✅ Evaluation 拆分为 Attack Evaluation / Flow Evaluation

🔄 Action Graph 正式数据结构待设计

🔄 Transition Contract 正式数据结构待设计

🔄 Flow Parameter Map 待考古

🔄 高速连招型完整参数矩阵待完成

⏳ 尚未进入Godot实现

---

# 16. 下一步

继续 Combat Parameter Archaeology / 战斗参数考古。

当前仍处于：

> 高速连招型研究阶段。

下一步重点不再继续无限增加参数，而是研究：

> **高速连招型的 Flow Parameters / 战斗流参数到底应该有哪些，以及哪些参数真正值得进入《破咒剑士》的控制层。**

随后进入第二类：

> **重量冲击型**