# GES / Awakening in Blood 项目状态

> DT-004.3 当前入口为 Blade.tscn，控制详见仓库根目录 DT-004.3.md。轻点连击、长按蓄力、剑技注入取代 L 和自动连击。腰间刀鞘全程保留，世界观与夺舍设定未定。以下旧版按键仅供回顾。

> 2026-12-16　DT-003 试玩已确认玩家会主动切入内圈、退到外圈结算并等待再次进场。DT-003.1 新增完美闪避及对首领的限时反击，待试玩。详见 DT-003.md。

> **DT-003 正式规则**　空格闪避消耗自身稳定性，取消独立精力条。J 仅在 102 像素内命中，命中首领蓄能。K 保留远程，L 距离 170。首领内圈伤害和压力提高 25%。详见 [DT-003](DT-003.md)。旧记录冲突处以此为准。

> **2026-12-15 决策更新**　正式引擎为 Godot 4.7.2，旧 Unity / URP 方案仅供历史参考。负责人已试玩 K 的 A、B 两种模式并认可两者，保留 A 默认、T 切换。DT-002 已进入混合遭遇试玩阶段。实验 7 复验和 F4/F5 仍待人工确认。下文冲突处以本更新为准。

> **文档角色：** 当前有效 · 项目状态总览（最高层工作入口）  
> **当前版本：** 2026-11-03 状态基线  
> **上游：** `HANDOFF-NEXT-SESSION.md`  
> **下游：** `DT-001-Implementation-Notes.md`；`DT-001-Playtest-Log.md`；`DOCS-INDEX.md`  
> **状态：** Current

> 状态基线日期：2026-11-03  
> 当前工作区：`E:\gitProject\hProject`  
> 当前最高优先级：**第二轮原型实验（K 模式 A/B）待人工试玩；理论扩张仍冻结。**

## 0. 当前接续入口

换新窗口后，按以下顺序阅读，不要重新从全量历史档案推导：

1. `HANDOFF-NEXT-SESSION.md`（接续摘要）
2. `GES-Project-Status.md`（本文件）
3. `DT-001-Implementation-Notes.md`
4. `DT-001-Playtest-Log.md`
5. `dt001/README.md`（工程运行说明）
6. `DOCS-INDEX.md`（文档索引与归档清单）

需要理论背景时，再读：

- `GES-Current-Canon.md`
- `DT-001_Prototype-Sheet_v0.2.md`

当前工作区中已有 **6 份当前有效文档、2 份入口文档（`HANDOFF-NEXT-SESSION.md`、`DOCS-INDEX.md`）、1 个 Godot 原型工程、`docs/archive/` 下 25 份历史档案（含已被取代的 v0.1 原型表）、2 个 Godot 可执行文件**。

---

## 1. 项目定位

本工作区目前包含两条并行主线：

### 1.1 GES
GES 当前不是成品软件，而是：

**Intent-Guided, Explainable Design Space Exploration / 意图引导、可解释的游戏设计空间探索系统。**

核心原则：

- 不是 Auto-Designer；
- 不是玩家模拟器；
- 不是唯一最优参数求解器；
- 不是复刻参考游戏内部参数的工具；
- **Human owns Direction; AI assists Search.**

当前 GES 的八项核心能力方向：

1. Intent Understanding
2. Design-space Modeling
3. Design-space Compression
4. Candidate Generation
5. Evaluation & Trade-off Analysis
6. Explainable Exploration
7. Human Direction Loop
8. Historical Learning + Exploration Preservation

### 1.2 Awakening in Blood
《血色觉醒》是 GES 当前的真实设计实验场，不是一次性证明 GES 全部正确的样板。

当前阶段重点不是完整游戏 GDD，而是：

- 真实设计问题；
- 实现约束；
- 游玩证据；
- 反例；
- 最小原型反馈。

---

## 2. 当前有效基线

### 2.1 当前文档基线
当前直接接续文档：

- `GES-Project-Status.md`（本文件）
- `DT-001-Implementation-Notes.md`
- `DT-001-Playtest-Log.md`
- `dt001/README.md`

理论背景文档：

- `GES-Current-Canon.md`
- `DT-001_Prototype-Sheet_v0.2.md`

已被取代的原型表（存于 `docs/archive/`，不再作为实现依据）：

- `docs/archive/DT-001_Prototype-Sheet_v0.1.md` → 由 v0.2 取代

历史档案（全部位于 `docs/archive/`）：

- `GES-Master-Context-v1.17(1).md`
- `GES-Master-Context-v1.16(1).md`
- `GES-Master-Context-v1.15.md`
- `GES-Master-Context-v1.14(1).md`
- `GES-Master-Context-v1.13(1).md`
- `GES-Master-Context-v1.12.md`
- `GES-Master-Context-v1.11.md`
- `GES-Master-Context-v1.10.md`
- `GES-Master-Context-v1.9.md`
- `GES-Master-Context-v1.8.md`
- `GES-Master-Context-v1.7.md`
- `GES-Master-Context-v1.6.md`
- `GES-Master-Context-v1.5.md`
- `GES-Master-Context-v1.4.md`
- `GES-Master-Context-v1.3.md`
- `GES-Master-Context (1).md` ~ `GES-Master-Context (8).md`
- `GES-Master-Context.md`

### 2.2 当前原型工程
当前原型工程：

- `dt001/project.godot`
- 主场景：`dt001/scenes/PrototypeArena.tscn`
- 规则测试：`dt001/tests/combat_rules_test.gd`
- 技能交互测试：`dt001/tests/skill_interactions_test.gd`
- 中文运行说明：`dt001/README.md`

### 2.3 当前工程已实现内容
当前原型已实现：

- 中文 Debug HUD；
- 玩家移动；
- 普攻 A1～A4；
- 按住 `J` 自动连击；
- 主动退出 / 后撤；
- `K` 法术转换：后撤、远程飞行物、1.6 秒内按 `J` 回 A3；第三轮试玩后新增 `T` 切换的 A/B 两种重返机制（A 读招转换 / B 冲回重返）；
- `L` 爆发结算：近身蓄力，敌方受压或不稳定时蓄力更快；能量默认可耗尽（F2 为无限调试开关）；
- 玩家 HP 100 无回复，受击损失 = 有效压力，清零即战败定格（R 重开）；
- Boss 当前为“重击 → 追压 → 收招”节奏；
- Stability / Exposure / Break / Opportunity / Recovery；
- 占位视觉、合成音效、顿帧、震屏与 CSV Event Log。

### 2.4 当前验证状态
当前验证状态：

- 18 项核心规则测试通过；
- 53 项技能交互测试通过（含第二轮 K 模式 A/B）；
- Godot 图形模式启动通过；
- 已完成 3 轮实际试玩；
- 第二轮 K 模式实验（A/B 可切换）已实现，尚未试玩。

当前真实状态是：

> **原型已可玩，并且已回收真实体验反馈；玩法不是最终版，但可作为下一轮讨论的当前基线。**

实现约定见 `DT-001-Implementation-Notes.md`，游玩记录见 `DT-001-Playtest-Log.md`。

---

## 3. 当前研究阶段结论

### 3.1 当前最高优先级
当前最高优先级不是继续扩理论，而是：

1. 建立最小可运行原型；
2. 实机测试；
3. 回收证据；
4. 根据证据决定参数、结构或理论是否修改。

当前方法论主轴：

**GES → Game → Evidence → GES**

即：

> 先做游戏，再让游戏教育 GES。

### 3.2 理论扩张冻结
当前暂停以下内容：

- CS-09/CS-10/CS-11；
- 新增独立 Stability 子系统；
- 仅为理论完整性增加的新变量；
- 复杂 Volatility 参数；
- Future Pressure Debt；
- 多层 Desperate 系统；
- 复杂 Conversion 层级。

只有当真实原型暴露出“现有模型无法解释的重要问题”时，才恢复理论扩张。

---

## 4. 当前战斗基线

## 4.1 已明确锁定的结构
普通攻击采用四段连击：

- A1：Opener
- A2：Extender
- A3：Extender + Setup / Commitment Entry
- A4：Finisher / Deep Commitment

技能生态方向：

- **Basic** = 节奏骨架 + 主要产能
- **Spell** = 节奏/空间转换 + 耗能
- **Burst** = 峰值/结算 + 耗能

资源方向：

**Risk → Energy → Reward**

注意：

- 这只是资源哲学方向；
- 具体能量获取、衰减、远程维持、经济模型仍未最终定案。

## 4.2 当前核心原型假设
DT-001 当前要验证的核心因果链：

```text
Commitment → Exposure → Pressure → Stability → Break
→ Opportunity → Decision/Conversion → Recovery → Re-entry
```

关键解释：

- 高承诺不直接扣 Stability；
- 高承诺提高 Exposure；
- Exposure 放大随后受到的压力；
- Unstable 是 Decision State，不是硬控；
- Break 是主动权转移，不是自动胜负；
- Opportunity 是可选择、可放弃、需兑现的窗口。

---

## 5. 当前 DT-001 原型基线

## 5.1 原型目的
DT-001 是 Boss Phase 2 最小实验，目标是：

- 提高压迫感；
- 保持玩家 Agency；
- 禁止只依赖 HP、Damage、Raw Attack Speed 来制造 Phase 2 压力；
- 验证当前 Stability / Exposure / Break / Opportunity 模型是否可理解、可决策、可恢复。

## 5.2 原型关键值
以 `DT-001_Prototype-Sheet_v0.2.md` 为准：

- Stability 上限：100
- Stable：36～100
- Unstable：1～35
- Break：0
- Exposure 倍率：
  - Normal：×1.00
  - High：×1.35
  - Deep：×1.60
- Heavy Base Pressure：25
- Boss Stability Recovery：12/s
- Boss Break Opportunity：1.20s
- Player Break 后恢复控制时间：0.90s
- Player 恢复后 Stability：45

Boss 回复锁规则：

- 玩家主动施压期间：Boss Stability Recovery = 0
- 玩家退出、暂停或中断压力流后：恢复 12/s
- Opportunity 期间：锁定恢复
- Opportunity 结束后：若玩家不再施压，则恢复 12/s

---

## 6. 当前明确的实现前待澄清项

以下在首个原型阶段已用实现约定先行收口，后续若要改回正式规则，需要重新确认：

1. `Pressured` 当前只是观察标签：26～35 显示为“受压”，1～25 显示为“不稳定”；
2. Spell / Burst 的 Exposure 在技能动作中立即转为 Normal，本轮按原型假设执行；
3. Boss Break 结束后，先以 Stability 35 重返，再按 12/s 自然回复；
4. 回复锁由有效攻击动作开启，动作链终止后解除；
5. Player 非 Break 时在空闲状态下以 8/s 恢复 Stability；
6. Heavy Boss 当前不追击，采用“重击 → 追压 → 收招”节奏；
7. 中文 Debug HUD、占位视觉、合成音效、顿帧、震屏已作为最小可观察性实现；
8. Event Log 已按 CSV 输出，默认写到 `user://dt001_events.csv`。

---

## 7. 当前推荐推进顺序

### Step 1：整理当前入口文档
保留当前 6 份有效文档，优先维护：

- `GES-Project-Status.md`
- `GES-Current-Canon.md`
- `DT-001_Prototype-Sheet_v0.2.md`
- `DT-001-Implementation-Notes.md`
- `DT-001-Playtest-Log.md`
- `dt001/README.md`

进度（2026-11-03）：文档内容层已整理完成——修正 v0.2 标题版本号、Canon §12 过期状态、入口文档书目不一致、实现约定与试玩记录的按键/能量缺漏；统一 6 份文档头部格式；`DT-001_Prototype-Sheet_v0.1.md` 标记为 Superseded；新增 `DOCS-INDEX.md` 作为索引。未移动或重命名任何文件。

### Step 2：整理归档
已完成（2026-11-03）：历史 GES 主档案与 v0.1 原型表已移入 `docs/archive/`，根目录只保留当前有效文档与工程入口。

当前结构：

- `docs/archive/`：25 份历史/被取代文档；
- 根目录：6 份当前有效文档 + 2 份入口文档 + `dt001/` 工程 + Godot 可执行文件。

若之后还要进一步分层（如 `docs/current/`），需同步修改 `dt001/README.md` 等相对路径引用；当前未做此层迁移。

### Step 3：暂停玩法修改，先固定证据链
已完成：3 轮试玩记录、实现约定、归档与索引均已成文。

### Step 4：第二轮原型实验（进行中）
第一轮实验已固定为“K 模式 A/B”对照，只改 K 的重返条件与方式：

- A 读招转换（默认）：仅 Boss 前摇期可按 J 重返 A3，并延长该段前摇 0.35s；其他时机为“空转换”；
- B 冲回重返：随时可重返，按 J 先 0.16s 冲回贴身再进 A3。

下一步是人工试玩这两种模式，再决定保留哪一个、回退哪一个，之后才考虑：

- Boss 是否继续加压迫；
- 是否开始扩展成更完整的战斗原型。

---

## 8. 当前判定

截至 2026-11-03，当前项目状态可归纳为：

> **DT-001 已可运行，三轮试玩已回收反馈；文档与归档已整理完毕，当前处于第二轮 K 模式实验（A/B）的待试玩阶段。**

当前最重要的事不是继续加机制，而是：

> **先用人工试玩判断 A 还是 B 更成立，再把结论写回证据链。**
