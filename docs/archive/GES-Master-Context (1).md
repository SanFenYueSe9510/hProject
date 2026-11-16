# GES-Master-Context
## v0.3 Update — Combat Parameter Archaeology / Round 1

## 当前工作

### ✅ 高速连招型参数考古第一轮完成

研究目标：

> 找出成熟高速连招/角色动作游戏中，能够影响玩家可感知表现的参数与关系。

本轮研究不用于直接确定《破咒剑士》的最终参数，仅用于建立：

> Universal Combat Parameter Map / 通用战斗参数地图

---

# 高速连招型：阶段性模型

当前暂定义为：

> 以高输入响应、低状态转换摩擦、连续动作衔接和较高玩家控制权为核心，同时保持高信息密度下动作可读性的战斗范式。

---

# 新发现：高速连招不等于“动作播放更快”

更准确的核心是：

```text
Input Response
+
Low Transition Cost
+
Cancel / Chain
+
Control Freedom
+
Motion Continuity
```

因此高速感主要来自：

> **Player Intent → Game Response → Next Action 的连续低摩擦循环。**

---

# 一级参数域

当前候选参数池：

## 1. Input / 输入响应

- Input Delay
- Input Buffer
- Buffer Window
- Queue Window
- Input Acceptance Window
- Input Priority

---

## 2. Transition / 状态衔接

- Cancel Type
- Cancel Start
- Cancel Window
- Cancel Priority
- Chain Rule
- Transition Rule
- Blend Duration
- Interruptibility

这一层的重要性已经被提升。

---

## 3. Timing / 时间结构

- Startup
- Active Window
- Recovery
- Chain Window
- Cancel Window
- Hit Confirm Window
- Follow-up Window

注意：

> Attack Duration ≠ Action Availability。

---

## 4. Motion / 动作

- Motion Speed
- Acceleration
- Deceleration
- Peak Speed
- Speed Curve
- Pose Compression
- Pose Expansion
- Animation Blend
- Blend Out

---

## 5. Spatial Control / 空间控制

- Attack Movement
- Distance
- Direction
- Forward Correction
- Target Correction
- Turn Rate
- Turn Permission
- Movement Lock
- Air Control
- Dodge Offset
- Root Motion

---

## 6. Weapon / 武器

- Arc
- Reach
- Swing Speed
- Acceleration
- Deceleration
- Trajectory
- Trail Length
- Trail Width
- Trail Persistence

---

## 7. Hit / 命中

- Hit Timing
- Hitbox
- Hit Confirm
- Hit Stop
- Hit Direction
- Impact Force
- Knockback
- Hit Stun

注意：

> Hit Stop 与 Hit Stun 必须保持独立概念。

---

## 8. Enemy Reaction / 敌人反应

- Reaction Type
- Reaction Delay
- Reaction Timing
- Reaction Direction
- Stagger
- Knockback
- Recovery

高速连招型尤其需要研究：

> 不同攻击是否应该对应不同敌人反应。

---

## 9. VFX / 视觉特效

- Spawn Timing
- Density
- Burst
- Trail
- Impact Flash
- Energy Build-up
- Energy Release
- Fade

新增重要 Constraint：

> VFX 不应遮挡核心玩家动作。

---

## 10. Camera / 镜头

- Camera Impulse
- Shake Amplitude
- Shake Frequency
- Shake Duration
- FOV Change
- Zoom
- Offset
- Follow Lag

注意：

> Camera Feedback 与高速连续动作之间可能存在冲突。

---

## 11. Audio / 音频

- Attack SFX Timing
- Impact SFX Timing
- Charge SFX
- Release SFX
- Volume
- Pitch
- Layer Count

重点：

> Audio 与动作/命中的时间关系。

---

## 12. Control / 玩家控制

新增为正式候选轨道：

- Move Allowed
- Turn Allowed
- Dash Cancel
- Jump Cancel
- Attack Cancel
- Control Recovery
- Direction Control
- Target Control

理由：

> 高速连招的“快”不仅来自动画，也来自玩家在动作过程中拥有多少控制权。

---

# 新增体验指标

高速连招型重点关注：

- Responsiveness / 响应感
- Flow / 流畅度
- Freedom / 自由度
- Precision / 精准感
- Readability / 可读性
- Combo Continuity / 连招连续性

这些不是底层参数，而是 Experience Metrics / 体验指标。

---

# 新发现：Parameter ≠ Experience

例如：

```text
Input Buffer
→ Combo Continuity
→ Flow
```

```text
Cancel Window
→ Transition Friction
→ Responsiveness
```

```text
VFX Density
→ Information Density
→ Readability
```

参数通过行为和关系影响最终体验。

---

# 新发现：同一个参数在不同 Combat Archetype 中作用可能相反

例如：

```text
Hit Stop ↑
```

可能：

重量型：
→ Weight / Impact ↑

高速连招型：
→ Flow 可能下降
→ Continuity 可能下降

因此：

> 参数没有脱离 Combat Archetype 的绝对价值。

---

# 新发现：需要 Combo Graph / 连招图

单个 Attack Definition 不足以描述高速连招系统。

需要研究：

```text
Attack A
   ↓
Cancel
   ↓
Attack B
   ↓
Branch
   ├── C
   ├── D
   └── E
```

因此未来可能存在：

> Attack Definition / 攻击定义

与：

> Combo Graph / 连招图

两个不同层级。

---

# Candidate Generation 更新

高速连招型的候选不能只是改变单个参数。

应该支持：

```text
Combo Strategy / 连招策略
        ↓
Candidate Family / 候选族
        ↓
具体参数化方案
```

例如：

- Fast Chain / 高速连续型
- Strict Execution / 严格执行型
- High Freedom / 高自由型
- High Mobility / 高机动型
- Responsive / 高响应型
- Hybrid / 混合型
- Exploratory / 探索型

以上仅为候选设计原型，尚未定案。

---

# 证据等级

本轮已经明确使用 Evidence Level / 证据等级：

- E1：开发者直接说明
- E2：公开技术/设计资料
- E3：可从视频/帧数据观测
- E4：设计推断
- E5：项目自身实验假设

本轮主要外部证据集中支持：

- Input Buffer
- Input Windows
- Cancel
- Chain
- Control Response
- Motion Response
- Enemy Reaction
- VFX Legibility
- Hit Stop
- Combo Structure

具体参数数值暂不作为行业事实。

---

# 参考资料方向

本轮主要参考：

- Capcom：Devil May Cry 5 开发者访谈
- PlatinumGames：Bayonetta / Bayonetta 2 开发者文章
- PlatinumGames：Metal Gear Rising 开发者文章
- Arc System Works 开发者访谈
- Hades 开发者采访
- GameDeveloper 战斗系统设计拆解

---

# 当前状态

✅ 五类 Combat Archetype / 战斗范式已经确定

✅ Round 1：高速连招型参数考古完成

✅ 一级参数域初步建立

✅ Input / Transition / Timing / Motion / Spatial Control 被确认是高速连招核心

✅ Control Track / 玩家控制轨道被提升为正式候选

✅ Combo Graph / 连招图概念产生

✅ 参数与体验指标进一步分离

🔄 其他四类尚未研究

⏳ 尚未完成完整 Combat Parameter Matrix

⏳ 尚未筛选《破咒剑士》真正需要的参数

⏳ 尚未设计 Attack Language v1

---

# 下一步

进入：

## Combat Parameter Archaeology — Round 2

### 第二类：重量冲击型

重点调查：

> Weight / 重量、Impact / 冲击、Hit Stop、Enemy Reaction、Acceleration、Deceleration、Camera、Audio、VFX、Environment，以及这些因素之间如何共同产生“重”的感觉。

原则：

> 不直接采用高速连招型的参数权重。

需要研究：

> 同一个参数进入不同 Combat Archetype 后，作用是否改变。