# GES Current Canon

> DT-004.3 当前入口为 Blade.tscn，控制详见仓库根目录 DT-004.3.md。轻点连击、长按蓄力、剑技注入取代 L 和自动连击。腰间刀鞘全程保留，世界观与夺舍设定未定。以下旧版按键仅供回顾。

> **DT-003 正式规则**　空格闪避消耗自身稳定性，取消独立精力条。J 仅在 102 像素内命中，命中首领蓄能。K 保留远程，L 距离 170。首领内圈伤害和压力提高 25%。详见 [DT-003](DT-003.md)。旧记录冲突处以此为准。

> **2026-12-15 决策更新**　正式引擎为 Godot 4.7.2，旧 Unity / URP 方案仅供历史参考。负责人已试玩 K 的 A、B 两种模式并认可两者，保留 A 默认、T 切换。DT-002 已进入混合遭遇试玩阶段。实验 7 复验和 F4/F5 仍待人工确认。下文冲突处以本更新为准。

> **文档角色：** 当前有效 · 理论结论层（优先级高于全部历史档案）  
> **当前版本：** 2026-11-03 修订  
> **上游：** 历史 GES 主档案（`docs/archive/GES-Master-Context*.md`）  
> **下游：** `DT-001_Prototype-Sheet_v0.2.md`；`GES-Project-Status.md`  
> **状态：** Current

> 版本日期：2026-11-03  
> 本文件目的：把当前仍然有效的高层结论，从累积研究档案中单独提取出来，供后续实现与讨论直接使用。  
> 规则：**如果历史档案与本文件冲突，以本文件为准。**

---

## 1. GES 当前定义

GES 当前是：

**Intent-Guided, Explainable Design Space Exploration / 意图引导、可解释的游戏设计空间探索系统。**

它用于帮助设计师：

- 理解模糊设计问题；
- 组织设计空间；
- 压缩无意义搜索；
- 保留 Novel / Wildcard 可能；
- 生成可比较候选；
- 解释候选与取舍；
- 让人类不断改变方向并重新搜索。

GES 当前不是：

- Auto-Designer；
- Player Simulator；
- Preference Predictor；
- 唯一最优参数求解器；
- 自动替设计师做最终结构决策的工具。

---

## 2. 人机关系

当前核心原则：

**Human owns Direction; AI assists Search.**

这意味着：

- AI 可以分析、翻译、生成候选、解释与评价；
- 人保留方向控制、结构决策和最终确认；
- 人的反馈不只是“打分”，还可以用于：
  - Select
  - Reject
  - Modify
  - Reframe
  - Inspect
  - Expand

“Human Decision Gate”是历史术语，当前更高层框架是 **Human Direction Loop**。

---

## 3. GES 核心能力地图

当前收敛出的八项核心能力方向：

1. **Intent Understanding**
2. **Design-space Modeling**
3. **Design-space Compression**
4. **Candidate Generation**
5. **Evaluation & Trade-off Analysis**
6. **Explainable Exploration**
7. **Human Direction Loop**
8. **Historical Learning + Exploration Preservation**

重要边界：

- 研究模型不自动等于 GES Core；
- 新概念进入 Core 前必须证明其能改善决策、降低有效搜索成本、提升解释或转向能力，并保留探索空间。

---

## 4. 压缩原则

压缩对象不是“候选数量”，而是：

**Design Decision Search Cost / 设计决策搜索成本。**

目标是减少：

- 无意义参数搜索；
- 重复机制表达；
- 与意图无关的探索；
- 违反硬约束的方案；
- 低机制区分度候选。

同时保留：

- Novelty
- Diversity
- Discovery Value
- Designer Curiosity
- Serendipitous Directions

核心原则：

**Compress the Search, Preserve the Possibility.**

---

## 5. 战斗体验当前主干模型

战斗体验由三层组成：

**Combat Experience = Attack + Combat Flow + Combat Rhythm**

### 5.1 Attack
单次攻击由输入、时间、动作、位移、命中、敌人反应、视听反馈等共同构成。

### 5.2 Combat Flow
研究动作如何进入、退出、取消、连接和分支。

关键概念包括：

- Input Buffer
- Cancel
- Transition
- Chain
- Recovery
- Action Graph
- Transition Contract
- Action Neighborhood

### 5.3 Combat Rhythm
节奏是玩家对事件、状态变化、预期与兑现的时间组织，不是简单动作序列或帧数曲线。

关键概念包括：

- Rhythm Grammar
- Rhythm Pattern
- Rhythm Event
- Rhythm Segment
- Perception Layer

当前认知原则：

- 相同 Grammar 不保证相同 Experience；
- 结构可迁移，实现需替换；
- 节奏与决策正交但双向耦合。

---

## 6. 机会、失败与恢复

当前高阶战斗循环：

**Vulnerability → Opportunity → Decision → Outcome/Failure → Recovery → Re-entry → Learning**

当前核心解释：

- 弱点只是 Vulnerability 的一种实现；
- Opportunity 是可选择、可放弃的窗口；
- 失败不必默认扣血；
- 失败成本可以是 HP、Energy、Position、Opportunity、Rhythm；
- 失败应“弯曲节奏”，而不是每次都彻底打断；
- Recovery 优先恢复 Agency，不自动恢复全部优势；
- Re-entry 应保留知识、节奏与控制；
- Break 是主动权转移，不是自动胜负。

---

## 7. 决策模型

当前研究中的条件式决策模式：

- Build
- Greed
- Shift
- Resolve
- Pressure

当前解释：

- 它们不是固定玩家类型；
- 它们是随上下文变化的策略模式；
- 策略转换不能简单写成单阈值状态机；
- Position / Risk 更像强驱动；
- Energy 更像替代策略价值修正项；
- Window 更影响 Resolve；
- Recovery Debt 使策略更保守；
- Knowledge / Belief 属于内部模型变量。

这些仍主要是理论模型，不能当作已被真实玩家数据验证的定律。

---

## 8. 《血色觉醒》当前有效战斗设定

## 8.1 普攻
当前唯一明确锁定的具体战斗结构：

**四段普通连击**

- A1：Opener
- A2：Extender
- A3：Extender + Setup
- A4：Finisher

当前节奏目标：

**Fast → Fast → Prepare → Heavy Peak**

## 8.2 技能生态
当前长期角色关系：

- **Basic** = Primary Combat Rhythm / Rhythm Backbone / 主要产能
- **Spell** = Rhythm Shift / 距离与节奏转换 / 耗能
- **Burst** = Rhythm Resolution / Impact Peak / Reset / 耗能

## 8.3 资源方向
当前资源哲学：

**Risk → Energy → Reward**

即：

- 通过近战承担风险积累能量；
- 通过 Spell / Burst 消耗能量换取空间转换或结算峰值；
- 必须防止安全刷能量和资源长期囤积。

注意：

- 具体能量获取公式未锁定；
- 能量衰减规则未锁定；
- 能量经济 A/B/C 未最终选定。

---

## 9. Combat Stability 当前有效解释

当前最重要的原型层概念链：

**Pressure → Stability → Break → Opportunity → Decision → Conversion → Recovery → Re-entry**

### 9.1 Pressure
Pressure 是使实体更难维持当前行动计划与主动权的作用因素。

### 9.2 Stability
Stability 是维持当前行动计划与主动权的能力。

它：

- 不是第二血条；
- 不等于 HP；
- 不等于 Energy；
- 不等于 DPS；
- 不等于胜负本身。

### 9.3 Unstable
Unstable 是 **Decision State**，不是硬控。（DT-001 Test B/C 验收通过，已验证。）

玩家在 Unstable 中仍应能：

- Continue
- Shift
- Resolve
- Stabilize
- Reposition
- Exit

### 9.4 Break
Break 表示：

- 当前计划被打断；
- 主动权转移；
- 出现可利用的 Opportunity。

（DT-001 Test D/E 验收未通过：当前实现下 Break 更像系统奖励/惩罚动画。**"主动权转移"降级为待验证假设**——其成立条件是恢复/窗口瞬间存在真实威胁与真实选择。待复验。）

### 9.5 Opportunity
Opportunity 是：

- 可进入的兑现窗口；
- 不一定自动产生奖励；
- 需要玩家决策与 Conversion 才变成 Advantage。

### 9.6 Recovery
Recovery 的第一目标是恢复：

- Mechanical Agency
- Tactical Agency
- Rhythmic Agency

而不是自动归还：

- 血量优势
- 能量优势
- 位置优势
- 原有战术领先

### 9.7 补充原则（DT-001 验收产生，状态：待复验）

1. **节奏后果优先**：HP 管生死、Stability 管节奏；只有节奏层有真实后果，HP 的代价才会被感知（证据：玩家失稳恢复后压力真空，失稳无重量）。
2. **信号独立原则**：因果链每一环（承诺、暴露、Break、Opportunity）都需要不依赖 HUD 的独立视听信号，否则"可解释"只是"可计算"。
3. **独占价值原则**：选择窗口（Opportunity）必须提供窗口外无法获得的收益，否则退化为输出动画（证据：窗口内无脑 J 优于 L）。

---

## 10. 当前方法约束

当前阶段限制：

1. 不新增 CS-09 等理论扩展，除非原型暴露现有模型无法解释的重要问题；
2. 不把理论研究复杂度自动带入游戏核心；
3. 不让理论完整性压过游戏实测反馈；
4. 不允许 Future Pressure 默认成为 DT-001 基础模型；
5. 不允许复杂 Volatility、多层 Desperate、复杂 Conversion 进入第一版原型；
6. 不允许 AI / 行为树直接读取“A4”这样的专属动作标签，原型重点是共享状态语言。

---

## 11. 当前最高优先级

当前最高优先级：

**真实 Prototype Evidence**

即：

- 做 DT-001 最小 Godot 原型；
- 实机运行；
- 观察体验；
- 记录证据；
- 根据证据决定参数、结构或理论去留。

当前核心方法论：

**GES → Game → Evidence → GES**

中文概括：

**先做游戏，再让游戏教育 GES。**

---

## 12. 当前状态判断

截至 2026-11-03：

- 理论研究已经收敛，并已冻结新增扩张；
- DT-001 原型契约收敛于 `DT-001_Prototype-Sheet_v0.2.md`；
- Godot 4.7.2 原型工程已建立且可运行（`dt001/project.godot`）；
- 18 项核心规则测试与 53 项技能交互测试通过；
- 已完成 3 轮人工试玩并回收体验反馈；
- 文档内容与归档已整理（历史档案位于 `docs/archive/`）；
- 已实现第二轮 K 模式实验（A 读招转换 / B 冲回重返，`T` 切换），待人工试玩；
- 所以项目当前处于：

> **原型可玩，证据已回收，理论与机制扩张仍冻结，只对单个假设做对照实验。**

当前最关键任务：

> **用人工试玩判断 K 的 A/B 两种重返机制哪一个更成立，再决定保留与回退。**

注意：规则测试通过不等于体验验收通过。`K` 的战略价值仍待本轮实验判定，`L` 是当前最成立的技能方向。
