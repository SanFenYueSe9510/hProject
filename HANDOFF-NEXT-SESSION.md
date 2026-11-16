# 下窗口接续摘要

> **文档角色：** 入口 · 接续摘要（最先读）  
> **当前版本：** 2026-11-03  
> **上游：** —（顶层入口，无上游文档）  
> **下游：** `GES-Project-Status.md`；`DT-001-Implementation-Notes.md`；`DT-001-Playtest-Log.md`；`DOCS-INDEX.md`  
> **状态：** Current

> 日期：2026-11-03  
> 目的：换到新窗口后，先读这份文件，不要从全量历史档案重新推导。

## 当前结论

当前项目已进入：

> **DT-001 原型可运行，三轮试玩完成；文档与归档已整理，正在做第二轮 K 模式实验（A/B），等待人工试玩。**

## 最重要的先读文件

1. `GES-Project-Status.md`
2. `DT-001-Implementation-Notes.md`
3. `DT-001-Playtest-Log.md`
4. `dt001/README.md`
5. `DOCS-INDEX.md`（文档与归档清单）

需要理论背景时再读：

- `GES-Current-Canon.md`
- `DT-001_Prototype-Sheet_v0.2.md`

## 当前已建立的内容

### Godot 工程

- 工程：`dt001/project.godot`
- 主场景：`res://scenes/PrototypeArena.tscn`
- 规则测试：`res://tests/combat_rules_test.gd`（18 项）
- 技能交互测试：`res://tests/skill_interactions_test.gd`（28 项，含 K 模式 A/B）

### 已实现原型

- 中文界面；
- 玩家移动；
- 普攻 A1～A4；
- 按住 `J` 自动连击；
- Boss“重击 → 追压 → 收招”；
- `K` 法术转换：后撤 + 远程飞行物 + 1.6s 内 `J` 回 A3；`T` 切换 A 读招转换 / B 冲回重返（第二轮实验）；
- `L` 爆发结算：近身蓄力，敌方受压/不稳定时蓄力更快；
- Stability / Exposure / Break / Opportunity / Recovery；
- 中文 HUD、占位视听反馈、顿帧、震屏、CSV 日志。

## 三轮试玩结论

### 第一轮

- 连击顺畅；
- 能看懂什么时候停手；
- Boss 威胁性一般；
- 技能没有区分。

### 第二轮

- Boss“重击 → 追压 → 收招”更有节奏；
- 但 `K` / `L` 仍没有明显不同的选择。

### 第三轮

- `K → J → J` 顺畅，但策略表现一般；
- `L` 有明显兑现时机，体验较好。

## 第二轮原型实验（2026-11-03，待试玩）

假设：K 的战略价值弱不是因为数值，而是因为它**无条件**有效——永远是连击捷径，所以不存在“什么时候不该按 K”。

实现（只改 K 的重返条件与方式，`T` 切换）：

- **A 读招转换（默认）**：仅 Boss 重击前摇期按 K 才开启 1.6s 重返窗口，并延长该段前摇 0.35s；其他时机是“空转换”，只有后撤 + 8 压力；
- **B 冲回重返**：随时可重返，按 J 先 0.16s 冲回贴身（至 200px）再自动进 A3，省掉手动走回。

验证：规则测试 18 项、技能交互测试 53 项全部通过；图形/无头启动正常。

第四轮快速验证（2026-11-03）：模式 A 成立，K 的“远程 + 反推脱离红圈”让策略更灵活、连招更舒适，保留为默认；第三轮实验（Boss 逼近 + 墙）用户试玩后判定成立。

下一步：复验实验 7（重跑 Test A / D / E + 双攻击模式试玩，观察表在 Playtest-Log"实验 7 复验"），通过后再更新 Canon 转正；第四/五轮实验（F4/F5）开关保留待试。

## 当前不要做

- 不要同时改多个变量：本轮只验证 K 的重返条件，不同步调 Boss 压迫或数值；
- 不要继续扩 GES 理论；
- 不要重新整理全部历史论证。

## 下窗口建议

已完成（2026-11-03）：

1. ✅ 文档内容整理：修正 v0.2 标题版本号、Canon §12 过期结论、入口文档书目不一致；
2. ✅ 统一 6 份当前有效文档的头部格式（角色 / 版本 / 上游 / 下游 / 状态）；
3. ✅ 标记 `DT-001_Prototype-Sheet_v0.1.md` 为 Superseded；
4. ✅ 新建 `DOCS-INDEX.md` 作为文档与归档清单；
5. ✅ 将 24 份历史 GES 主档案与 v0.1 原型表移入 `docs/archive/`，并同步更新全部引用路径。

下一步（进行中）：第二轮原型实验，优先解决 `K` 战略价值偏弱的问题。

暂不处理：

1. 两个 Godot 可执行文件保留在工作区根目录；若后续根目录找不到它们，再提示重新放置；
2. 尚未初始化 Git（如需版本管理再另开一步）。

## 工作区重点文件

### 当前有效

- `GES-Project-Status.md`
- `GES-Current-Canon.md`
- `DT-001_Prototype-Sheet_v0.2.md`
- `DT-001-Implementation-Notes.md`
- `DT-001-Playtest-Log.md`
- `dt001/README.md`

文档索引：`DOCS-INDEX.md`（含有效文档、已被取代文档与历史归档清单）

### 已被取代

- `docs/archive/DT-001_Prototype-Sheet_v0.1.md` → 由 v0.2 取代，仅保留追溯用途

### 历史档案

全部位于 `docs/archive/`：

- `GES-Master-Context-v1.3.md` 至 `GES-Master-Context-v1.17(1).md`
- `GES-Master-Context.md`
- `GES-Master-Context (1).md` 至 `GES-Master-Context (8).md`

### 工具

- `Godot_v4.7.2-stable_win64_console.exe`（工作区根目录）
- `Godot_v4.7.2-stable_win64.exe`（工作区根目录）
