# 文档索引（Docs Index）

> **文档角色：** 入口 · 文档与归档清单  
> **当前版本：** 2026-11-03  
> **上游：** `GES-Project-Status.md`  
> **下游：** 全部当前有效文档  
> **状态：** Current

本文件只负责一件事：说明哪些文档现在有效、哪些已被取代、哪些只是历史档案，避免下个窗口在 33 份 `.md` 里重新翻找。

---

## 1. 阅读顺序

新窗口按此顺序阅读，不需要从历史档案重新推导：

1. `HANDOFF-NEXT-SESSION.md` —— 接续摘要
2. `GES-Project-Status.md` —— 项目状态总览
3. `DT-001-Implementation-Notes.md` —— 实现约定
4. `DT-001-Playtest-Log.md` —— 三轮试玩证据
5. `dt001/README.md` —— 工程运行与操作
6. `DOCS-INDEX.md` —— 本文件

需要理论背景时再读：

- `GES-Current-Canon.md` —— 当前有效理论结论（优先级高于全部历史档案）
- `DT-001_Prototype-Sheet_v0.2.md` —— 原型契约基线

---

## 2. 当前有效文档（6 份）

| 文档 | 角色 | 主要内容 |
|---|---|---|
| `GES-Project-Status.md` | 状态总览 | 项目定位、当前基线、冻结项、推进顺序 |
| `GES-Current-Canon.md` | 理论结论层 | GES 定义、能力地图、战斗体验主干模型、Stability 解释 |
| `DT-001_Prototype-Sheet_v0.2.md` | 原型契约 | Stability / Exposure / Combo / Boss / Break 规则与验收条件 |
| `DT-001-Implementation-Notes.md` | 实现约定 | 输入、动作结算、技能、回复锁、日志等可替换实现假设 |
| `DT-001-Playtest-Log.md` | 试玩证据 | 第一～三轮试玩结论与待补的人工观察表 |
| `DT-001-GES-Recovery.md` | GES 回收 | 已回收证据 E1～E4 与 Test A～E 验收清单 |
| `dt001/README.md` | 工程说明 | 启动方式、按键、目标、日志位置、范围边界 |

入口文档（2 份，不参与理论结论）：`HANDOFF-NEXT-SESSION.md`、`DOCS-INDEX.md`。

---

## 3. 已被取代（1 份，位于 `docs/archive/`）

| 文档 | 取代者 | 说明 |
|---|---|---|
| `docs/archive/DT-001_Prototype-Sheet_v0.1.md` | `DT-001_Prototype-Sheet_v0.2.md` | v0.2 是完整超集，新增 Recovery Lock 与 Exposure 生命周期修订；v0.1 只用于追溯变更理由 |

---

## 4. 历史档案（24 份，全部位于 `docs/archive/`）

GES 主上下文历史版本，仅作追溯与理论来源，**不作为当前实现依据**：

- `GES-Master-Context-v1.3.md` ～ `GES-Master-Context-v1.17(1).md`（15 份）
- `GES-Master-Context.md`（1 份）
- `GES-Master-Context (1).md` ～ `GES-Master-Context (8).md`（8 份）

合计 24 份。加上已被取代的 v0.1 原型表，历史类文档共 25 份。

---

## 5. 工程入口

| 路径 | 说明 |
|---|---|
| `dt001/project.godot` | Godot 4.7.2 工程文件 |
| `dt001/scenes/PrototypeArena.tscn` | 主场景 |
| `dt001/scripts/prototype_arena.gd` | 战斗流程与输入 |
| `dt001/scripts/combat_config.gd` | 全部原型数值常量 |
| `dt001/scripts/combat_state.gd` | Stability / Exposure / 状态判定 |
| `dt001/scripts/debug_hud.gd` | 中文调试 HUD |
| `dt001/scripts/event_logger.gd` | CSV 事件日志 |
| `dt001/tests/combat_rules_test.gd` | 18 项核心规则测试 |
| `dt001/tests/skill_interactions_test.gd` | 53 项技能交互测试（含 K 模式 A/B） |

工具：`Godot_v4.7.2-stable_win64.exe`、`Godot_v4.7.2-stable_win64_console.exe`（位于工作区根目录）。

---

## 6. 文档规则

1. 冲突优先级：`GES-Current-Canon.md` > 历史档案。
2. 规则测试 PASS ≠ 体验 PASS；体验结论只能来自 `DT-001-Playtest-Log.md` 的人工记录。
3. 当前冻结：继续改玩法、扩张 GES 理论、重排全部历史论证。
4. 新增文档前先确认它属于“当前有效 / 已被取代 / 历史档案”哪一类，并在文件头部标注。
5. 历史与已被取代文档统一放在 `docs/archive/`，根目录只保留有效文档与工程入口。
6. 本工作区**已初始化 Git**（2026-11-16），远程：`https://github.com/SanFenYueSe9510/hProject.git`（`main` 分支）；两个 Godot 可执行文件不入库（见 `.gitignore`），保留在本地根目录。
