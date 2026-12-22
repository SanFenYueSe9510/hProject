# 《血色觉醒》GDD · 08 · 技术选型、AI 资产管线与里程碑

> **2026-12-15 决策更新**　正式引擎为 Godot 4.7.2，旧 Unity / URP 方案仅供历史参考。负责人已试玩 K 的 A、B 两种模式并认可两者，保留 A 默认、T 切换。DT-002 已进入混合遭遇试玩阶段。实验 7 复验和 F4/F5 仍待人工确认。下文冲突处以本更新为准。

> 版本：v1.2（Unity 6 定案 + 数据驱动补全 01 三态/结局字段） · 关联：`00-master.md` §3（D6）/§11、`07-procedural.md`
> 本文件论证「怎么做出来」：引擎选型、数据驱动架构、AI 资产管线，以及开发期 AI 参与率 70~80% 的落地证据。
> 最终拍板权在负责人；本文件为推荐方案。

---

## 1. 引擎选型（定案：Unity 6）

> **决策依据（负责人拍板）**：本项目优先保证美术成功——上一个项目因美术失败。Unity 的 Asset Store 在像素风 / 黑暗宗教哥特素材（Blasphemous 质感同类）的即用资产、参考图、教程资源远超 Godot，AI 资产管线能直接吸收平台沉淀的美术模板与风格参考。引擎特性排在美术生态之后。

| 引擎 | 优点 | 缺点 | 结论 |
|------|------|------|------|
| **Unity 6** | ✅ 美术生态最强（Asset Store 像素/哥特/2D 特效充足）、C# 手感调优资料最全、2D 管线成熟（Tilemap/2D Animation/URP 2DRenderer）、Steam 发行成熟 | 需处理 URP 2D 配置；授权条款（Runtime Fee 已取消，改用基于安装量的订阅门槛，个人/小团队无影响） | ✅ **首选（定案）** |
| Godot 4.x | 免费开源、特性够用 | 美术资产生态弱——「不好找参考美术」是致命短板（上一项目教训） | 弃用 |
| 自研 Web 原型 | 最快验证手感 | 非最终方案 | 仅 M1 可行性用 |

### 选 Unity 的理由（针对本作，按优先级）
1. **美术生态（决定性）**：Asset Store 有成熟的像素风瓦片集、黑暗哥特场景包、Boss 素材、2D 特效（受击/剑气/断层）。AI 出图 + 商店购图 + 程序量化三路并行，「找参考美术」覆盖面最大，直接对冲上一项目的美术失败风险。
2. **2D 管线成熟**：Tilemap / 2D Animation（骨骼）/ Particle System / 2D Lights（URP 2D Renderer）全部内置，弹幕与俯视角战斗是 Unity 2D 的经典赛道。
3. **C# 手感调优资料最全**：hit-stop、震屏、连段取消的实现范例与 Asset Store 插件（如 Feel、Juice）丰富，手感工程有现成参照。
4. **时间缩放**：`Time.timeScale` + 协程/Unscaled Time 直接实现 hit-stop 与慢动作。

### 风险与规避
| 风险 | 规避 |
|------|------|
| URP 2D 配置复杂度 | M1 切片用默认 2D 模板起步，URP 按需后加（光照换幕用 Global Light 2D / Post-processing Color Grading） |
| 2D 粒子性能 | 单屏弹幕 ≤300 实体 + 对象池 + GPU Instancing（见 §7 风险表） |
| 授权条款变化 | 小团队收入低于订阅门槛，无 Runtime Fee 负担；条款锁定期复查 |

### 依赖选型（Unity 6）
| 用途 | 选型 |
|------|------|
| 瓦片地图 | Tilemap + Tilemap Renderer（Isometric 可选） |
| 骨骼动画 | 2D Animation（SkinnedMesh2D）/ Sprites-Default |
| 粒子 | Particle System（URP 2D） |
| 光照/换幕 | Global Light 2D + Post-processing Volume（Color Grading 换色温） |
| 音频 | AudioSource 多轨 + 心跳独立轨 + AudioMixer |
| 存档 | JSON 序列化 + ScriptableObject（配置文件） |
| 本地化 | Localization 包 / 自建 languageKey 层（双名刷替） |
| 图集 | Sprite Atlas / TexturePacker（可选） |
| 手感反馈 | 可选 Feel / Juice 插件（或自研参数系统，02-combat 已定义） |

---

## 2. 数据驱动架构

### 目录结构

```
BloodAwakening/                # Unity 项目根（Assets/ 内）
├─ Assets/
│  ├─ Scenes/         # 主流程/房间/Boss 场景
│  ├─ Scripts/
│  │  ├─ Player/      # 玩家控制器/招式状态机
│  │  ├─ Enemies/     # 小怪/词缀系统
│  │  ├─ Bosses/      # 8 个 Boss 状态机
│  │  ├─ Systems/     # 反转引擎/结局状态机/难度导演
│  │  ├─ Procedural/  # 词缀生成/房间重排/符文变体
│  │  └─ Data/        # ScriptableObject 定义
│  ├─ Data/            # JSON/ScriptableObject（符文/NPC/Boss/房间/结局）
│  │  ├─ Runes.json   # 12 符文全表（01-runes 数据源）
│  │  ├─ Bosses.json  # 8 Boss 招式表
│  │  ├─ Rooms.json   # 房间模板表
│  │  ├─ Npc.json     # 营地对话表（06-npc 数据源）
│  │  └─ Endings.json # 结局判定状态机（05-endings 数据源）
│  ├─ Art/
│  │  ├─ Tiles/       # 32px 瓦片（Sprite Atlas）
│  │  ├─ Sprites/     # 角色 48x48 八方向
│  │  ├─ Fx/          # 粒子/特效
│  │  └─ Audio/       # BGM/SFX/心跳
│  └─ Tools/            # AI 资产管线脚本（Editor 扩展 + Python）
├─ Packages/           # Unity 包管理（URP 2D/2D Animation/Localization）
└─ ProjectSettings/    # Unity 工程配置
```

### 数据驱动铁律
- 符文双名、NPC 对话、Boss 招式、房间参数全部存数据文件，零硬编码。
- 反转引擎只消费 `languageKey`（saint/true）切换显示层。
- 结局判定只消费 `sealed / optDevoured / memories` 三变量（v1.2 口径，见 05-endings §2）。
- 异化层是全局状态机，所有视觉/音频反馈订阅它（污染度含 R1，与结局判定解耦，见 01 §5）。

---

## 3. AI 资产管线（人工定风格 + AI 量产）

### 3.1 流程总览（人工定 → AI 出 → 程序处理 → 人工微调）

```
① 人工（2~3 天）：
   - 概念图 3~5 张（定风格/气质参照 Blasphemous+Hades）
   - 24 色调色板（JSON 文件）
   - 32px 瓦片网格规范 / 48x48 角色规格
② AI（几小时~几天）：
   - 以概念图为参考，LoRA/参考图批量出资产（瓦片/角色/Boss/物品/UI）
③ 程序（自动化脚本, Tools/）：
   - 降采样到 32px → 量化到 24 色调色板 → 对齐网格裁切
   - 输出 Unity 可直接导入的 Sprite Atlas + 碰撞形状（Editor 导入器）
④ 人工（每批 10~20%）：
   - Aseprite 微调关键帧/个别格子
⑤ 运行时：
   - 程序化四件套消费数据，动态拼装（07-procedural）
```

### 3.2 24 色调色板（草案，负责人审）

| 色族 | 颜色 | 用途 |
|------|------|------|
| 冷蓝白 | `#E0F2FF` `#9BB8FF` `#7A4DFF` | 第一幕圣洁/剑气 |
| 暗红黑 | `#8B0000` `#C0392B` `#2C0E0E` | 觉醒/血雾/魔气 |
| 金 | `#FFD700` `#C9A227` `#8B6914` | 圣痕/破盾/Boss 金光 |
| 灰阶 | `#1F2329` `#3A3F47` `#646A73` `#D0D3D9` `#F5F6F7` | 结构/轮廓/UI |
| 紫 | `#7D3C98` `#4A235A` | 异化中期 |
| 绿（限定）| `#27AE60` `#145A32` | 药剂/回复（唯一绿源） |

> 规则：绿色系仅用于「回复/生命」语义；红黑是魔王语义；金是圣痕语义——三套语义色不混用。

### 3.3 提示词模板（资产批次）

```
[后缀模板 - 建筑/瓦片]
"top-down 32px pixel art tile, <风格参照>, <对象>,
  24 color limited palette, symmetrical grid, no outline bleeding,
  game asset, stone/metal/bone texture"

[后缀模板 - 角色/怪物]
"top-down 3/4 view 48x48 pixel art, <风格参照>, <对象>,
  8-direction idle/walk/attack frames,
  24 color limited palette, dark gothic religious horror,
  clean silhouette, no background, game sprite"

[角色 主角]  ← 人类定案后
"nameless knight in battered silver armor, cold blue longsword,
  white plume, religious crusader, solemn"
```

### 3.4 程序处理脚本（tools/）

| 脚本 | 功能 |
|------|------|
| `downscale.py` | 1024→32px 降采样（Lanczos） |
| `quantize.py` | 量化到 24 色调色板（最近邻 + 抖动可选） |
| `slice_tiles.py` | 按 32px 网格裁切瓦片并命名 |
| `gen_atlas.py` | 拼图集 + 输出 Unity Sprite Atlas 元数据（sprite 索引/切片） |
| `check_palette.py` | 校验资产是否溢出调色板（CI 检查） |

---

## 4. 开发期 AI 参与率（达成 70~80% 的环节证据）

| 环节 | 工作量占比 | AI 参与度 | 替代内容 | 人工保留 |
|------|:---:|:---:|------|------|
| 美术资产 | 30% | ~80% | 瓦片/角色/Boss/UI/图标概念+量产 | 风格终审+微调 |
| 代码 | 25% | ~70% | 状态机/弹幕/房间制/UI/存档/输入缓冲 | 手感验收+Review |
| 文本/叙事 | 15% | ~90% | 双名表/NPC 对话/Boss 台词/石板/结局文本 | 调性定案 |
| 关卡变体 | 10% | ~60% | 房间参数/怪组/光照/贴花播种 | 模板设计 |
| 音频 | 10% | ~50% | BGM 生成/SFX 合成/心跳曲线 | 混音终审 |
| 手感/Boss 招式结构 | 10% | ~20% | 参数搜索工具 | 【必须人工】 |

> **加权估测**：0.3×0.8 + 0.25×0.7 + 0.15×0.9 + 0.1×0.6 + 0.1×0.5 + 0.1×0.2 ≈ **70.5%**。
> 手感与风格两个「必须人工」环节恰好是决定性的少数，因此 70% 是可持续的真实值而非口号。

---

## 5. 里程碑细化（M0~M6）

| 里程碑 | 周期（估） | 内容 | 交付物 | 验收（负责人试玩） |
|:---:|:---:|------|------|------|
| M0 | 1 周 | GDD 定稿（本系列 9 文档） | 文档 | 评审通过 |
| M1 | 2~3 周 | 垂直切片：1 战斗房 + 主角三招式 + 闪避 + 2 小怪 + B1 | 可运行原型 | 「手感合格 + 有爽感」 |
| M2 | 3~4 周 | 核心系统：符文系统/反转引擎四件套/房间制关卡/存档/Boss 框架 | 系统可演示 | 反转演出可复现 |
| M3 | 3~4 周 | 内容流水线：AI 资产工具 + 第一幕全内容 | 第一幕玩通 | 「完全体」期待感 |
| M4 | 4~6 周 | 全量内容：四幕 + 8 Boss + 三结局 + 营地 + 幻觉层 + 信物/支线 | 完整可玩 | 12h+ 全流程通关 |
| M5 | 3~4 周 | NG+ + 四件套 + 手感调参 + 平衡 | NG+ 周目 | NG+ 一周期可玩 |
| M6 | 3~4 周 | 发布：商店页/试玩版/BGM 授权/打包 | Steam 页面 | 可上架 |

> 总计约 **20~27 周（5~7 个月）**。1 人（负责人）+ AI 主生产力可承担；2 人则压缩 30%。
> 每里程碑末尾都产出「可运行、可试玩」状态，负责人随时上手验证，不做黑盒交付。

---

## 6. 已齐备的系统规格（GDD 全文档引用表）

| 系统 | 引用文档 |
|------|----------|
| 符文双名/套装/异化层 | 01-runes.md |
| 手感六支柱/招式/配色 | 02-combat.md |
| 8 Boss 招式表/演出脚本 | 03-bosses.md |
| 五类房间/四层解剖/换幕/幻觉层 | 04-locations.md |
| 结局判定状态机/三结局演出 | 05-endings.md |
| 营地 NPC 三次暗示/残响 | 06-npc-camp.md |
| 程序化四件套/NG+ | 07-procedural.md |
| 本次：引擎/架构/管线/里程碑 | 08（本文件） |

---

## 7. 风险与应对

| 风险 | 等级 | 应对 |
|------|:---:|------|
| 手感不合格（M1 验收失败） | 高 | M1 迭代不设上限，直到「想继续玩」；手感是全游戏生命线 |
| AI 出图风格漂移 | 中 | 人工概念锁定 + LoRA + 24 色调色板 CI 校验 |
| 圣洁线 E2 周期过长 | 中 | E2 是三结局里最贵的，可在 M4 后作为「补丁级」追加（E1 先上线） |
| 弹幕系统性能 | 低 | Unity 2D 弹幕量控制（单屏 ≤300 实体）+ 对象池 + GPU Instancing |
| 叙事与玩法冲突（玩家不看文本） | 低 | 反转主要靠氛围/UI/音效，文本是补充不依赖 |
| 体量超出单人负荷 | 中 | 里程碑制 + 随时试玩，发现超支立即砍支线不砍主线 |

---

## 8. GDD 系列收尾语

本系列 9 份文档（00~08）从「一句话高概念」到「可上架的工程方案」全部就位。
下一步（M1 垂直切片）将在你评审 GDD 通过后启动。

*GDD 系列完 · 等待负责人评审*