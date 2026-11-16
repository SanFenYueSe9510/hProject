extends SceneTree

var arena: Node
var failures := 0


func _initialize() -> void:
	call_deferred("run")


func check(condition: bool, description: String) -> void:
	if condition:
		print("通过：", description)
	else:
		failures += 1
		push_error("失败：" + description)


func run() -> void:
	var packed: PackedScene = load("res://scenes/PrototypeArena.tscn")
	arena = packed.instantiate()
	root.add_child(arena)
	arena.event_logger.close()
	arena._reset_arena()
	arena.infinite_energy = true
	arena._request_skill("Burst", 40, 35.0, arena.Config.BURST_INTERACTION_RANGE)
	check(arena.current_action == "Burst", "爆发正确进入技能动作")
	check(not arena._can_start_action(), "爆发期间按 J 不会访问普攻参数")
	arena.buffered_attack = true
	arena._handle_combat_input()
	check(arena.current_action == "Burst", "爆发期间按 J 不会打断技能")
	arena.action_elapsed = 0.27
	arena._tick_skill()
	check(not arena.action_hit, "普通状态的爆发仍有蓄力时间")
	arena.action_elapsed = 0.28
	arena._tick_skill()
	check(arena.action_hit, "达到蓄力时间后爆发结算")
	check(arena.state.boss_stability == 65.0, "爆发造成 35 点压力")

	arena._reset_arena()
	arena.state.debug_set_stability("Boss", 30.0)
	arena._request_skill("Burst", 40, 35.0, arena.Config.BURST_INTERACTION_RANGE)
	check(arena.burst_windup == arena.Config.BURST_OPPORTUNITY_WINDUP, "敌方受压时爆发更快兑现")
	arena.action_elapsed = arena.burst_windup
	arena._tick_skill()
	check(arena.state.boss_stability == 0.0, "爆发可结算敌方失稳")

	arena._reset_arena()
	arena.spell_mode = "B"
	var before: Vector2 = arena.player.position
	arena._request_skill("Spell", 20, 8.0, arena.Config.SPELL_INTERACTION_RANGE)
	check(arena.player.position.x < before.x, "法术明确后撤")
	check(arena.spell_projectile_active, "法术创建远程飞行物")
	check(arena.spell_reentry_remaining > 0.0, "模式 B 随时开启重返窗口")
	for index in range(60):
		arena._tick_spell_projectile(1.0 / 60.0)
	check(not arena.spell_projectile_active, "法术飞行物命中后消失")
	check(arena.state.boss_stability == 92.0, "法术只造成 8 点压力")
	arena._tick_player_action(0.23)
	check(arena.current_action == "", "法术可正常完成收招")
	arena._start_next_attack()
	check(arena.current_action == "Reentry", "模式 B 按 J 先进入冲回")
	var dash_distance: float = arena.player.position.distance_to(arena.boss.position)
	arena._tick_player_action(arena.Config.REENTRY_DASH_DURATION)
	check(arena.current_action == "A3", "冲回结束后进入第三段")
	check(arena.player.position.distance_to(arena.boss.position) < dash_distance, "冲回缩短了与 Boss 的距离")
	check(arena.player.position.distance_to(arena.boss.position) <= arena.Config.REENTRY_TARGET_RANGE + 1.0, "冲回停在交互距离内")

	arena._reset_arena()
	arena.spell_mode = "A"
	arena._request_skill("Spell", 20, 8.0, arena.Config.SPELL_INTERACTION_RANGE)
	check(not arena.spell_read, "Boss 未前摇时法术不算读招")
	check(arena.spell_reentry_remaining == 0.0, "空转换不提供重返窗口")
	arena._tick_player_action(0.23)
	arena._start_next_attack()
	check(arena.current_action == "A1", "空转换后按 J 只能从第一段开始")

	arena._reset_arena()
	arena.spell_mode = "A"
	arena.boss_phase = "Telegraph"
	arena.boss_phase_elapsed = 0.40
	arena._request_skill("Spell", 20, 8.0, arena.Config.SPELL_INTERACTION_RANGE)
	check(arena.spell_read, "Boss 前摇期出手判定为读招")
	check(arena.boss_telegraph_stretch == arena.Config.SPELL_TELEGRAPH_STRETCH, "读招延长 Boss 前摇")
	check(arena.spell_reentry_remaining > 0.0, "读招成功开启重返窗口")
	arena._tick_player_action(0.23)
	arena._start_next_attack()
	check(arena.current_action == "A3", "读招后按 J 直接回到第三段")
	check(arena.current_action != "Reentry", "模式 A 不会自动冲回")

	arena._reset_arena()
	arena.boss_phase = "Telegraph"
	arena.boss_phase_elapsed = 0.70
	arena.boss_telegraph_stretch = arena.Config.SPELL_TELEGRAPH_STRETCH
	arena._tick_boss(0.06)
	check(arena.boss_phase == "Telegraph", "前摇延长后 0.76 秒仍处于前摇")
	arena._tick_boss(0.40)
	check(arena.boss_phase == "Active", "超过延长后的前摇才进入第一段")

	arena._reset_arena()
	var start_distance: float = arena.boss.position.distance_to(arena.player.position)
	arena._tick_boss(0.50)
	check(arena.boss.position.distance_to(arena.player.position) < start_distance, "等待阶段 Boss 向玩家逼近")
	var moved: float = start_distance - arena.boss.position.distance_to(arena.player.position)
	check(moved <= arena.Config.BOSS_MOVE_SPEED * 0.50 + 0.01, "逼近速度不超过 120px/s")
	for index in range(40):
		arena._tick_boss(0.10)
	var settled: float = arena.boss.position.distance_to(arena.player.position)
	check(settled >= arena.Config.BOSS_ATTACK_RANGE - 0.01, "逼近停在攻击半径边缘，不进入圈内")
	check(arena.boss_phase == "Telegraph" or arena.boss_phase == "Active" or arena.boss_phase == "Followup" or arena.boss_phase == "Recover" or arena.boss_phase == "Idle", "逼近循环保持 Boss 阶段状态")
	arena.player.position = Vector2(arena.Config.ARENA_RECT.end.x - 24.0, arena.player.position.y)
	arena.boss.position = arena.player.position + Vector2(400, 0)
	arena.boss_phase = "Idle"
	arena.boss_phase_elapsed = 0.0
	for index in range(60):
		arena._tick_boss(0.10)
	check(arena.boss.position.x <= arena.Config.ARENA_RECT.end.x - 40.0 + 0.01, "Boss 逼近不会越出场地边界")

	arena._reset_arena()
	arena.hard_damage = true
	arena.player.position = arena.boss.position + Vector2(100, 0)
	arena.boss_phase = "Telegraph"
	arena.boss_phase_elapsed = 0.74
	arena._tick_boss(0.01)
	arena._tick_boss(0.01)
	check(arena.state.player_stability == 100.0 - arena.Config.BOSS_HEAVY_PRESSURE, "硬伤害模式重击为 32")
	arena._reset_arena()
	arena.hard_damage = false
	arena.player.position = arena.boss.position + Vector2(100, 0)
	arena.boss_phase = "Telegraph"
	arena.boss_phase_elapsed = 0.74
	arena._tick_boss(0.01)
	arena._tick_boss(0.01)
	check(arena.state.player_stability == 100.0 - arena.Config.BOSS_HEAVY_PRESSURE_SOFT, "软伤害模式重击为 25")
	arena.hard_damage = true

	arena._reset_arena()
	arena.player.position = arena.boss.position + Vector2(400, 0)
	arena.boss_phase = "Telegraph"
	arena.boss_phase_elapsed = 0.0
	var lunge_start: float = arena.boss.position.distance_to(arena.player.position)
	arena._tick_boss(0.20)
	var lunge_moved: float = lunge_start - arena.boss.position.distance_to(arena.player.position)
	check(lunge_moved > arena.Config.BOSS_MOVE_SPEED * 0.20 + 1.0, "前摇追踪速度快于缓慢逼近")
	check(lunge_moved <= arena.Config.BOSS_LUNGE_SPEED * 0.20 + 0.01, "前摇追踪速度不超过 150px/s")
	arena.boss_lunge = false
	var frozen: float = arena.boss.position.distance_to(arena.player.position)
	arena._tick_boss(0.20)
	check(absf(arena.boss.position.distance_to(arena.player.position) - frozen) < 0.01, "F4 关闭后前摇不再追踪")
	arena.boss_lunge = true

	arena._reset_arena()
	arena.state.resolve_pressure("Player", "Heavy", 200.0, "Test")
	check(arena.boss_phase == "Idle", "玩家失稳后 Boss 阶段重置")
	var d_break_start: float = arena.boss.position.distance_to(arena.player.position)
	arena.state.tick(0.30, false)
	arena._tick_boss(0.001)
	check(arena.boss.position.distance_to(arena.player.position) < d_break_start, "玩家失稳期间 Boss 继续逼近")
	arena.state.tick(0.25, false)
	arena._tick_boss(0.001)
	check(arena.boss_phase == "Telegraph", "恢复前 0.40 秒 Boss 已起手前摇")
	check(arena.state.player_break_remaining <= 0.40 + 0.001, "前摇起手发生在恢复窗口末尾")

	arena._reset_arena()
	arena.state.resolve_pressure("Boss", "Test", 200.0, "Test")
	check(arena.state.boss_opportunity_remaining > 0.0, "敌方进入机会窗口")
	arena._request_skill("Burst", 40, 35.0, arena.Config.BURST_INTERACTION_RANGE)
	arena.action_elapsed = arena.burst_windup
	arena._tick_skill()
	check(arena.state.boss_restart_stability == arena.Config.BOSS_OPPORTUNITY_BONUS_RESTART, "窗口内爆发结算压低重返稳定")
	arena.state.tick(arena.state.boss_opportunity_remaining, false)
	check(arena.state.boss_stability == arena.Config.BOSS_OPPORTUNITY_BONUS_RESTART, "窗口结束后以 20 稳定重返")
	arena._reset_arena()
	arena.state.resolve_pressure("Boss", "Test", 200.0, "Test")
	arena.state.tick(arena.state.boss_opportunity_remaining, false)
	check(arena.state.boss_stability == arena.Config.BOSS_RESTART_STABILITY, "无爆发结算时仍以 35 重返")

	arena._reset_arena()
	arena.buffered_attack = true
	arena._start_next_attack()
	arena._start_next_attack()
	arena._start_next_attack()
	arena.action_elapsed = 0.36
	arena._tick_player_action(0.01)
	check(arena.player.commit_pop > 0.0, "A3 跨承诺阈值触发角色爆点")
	arena._sync_presentation()
	check(arena.player.exposure == "High", "高暴露同步到角色变色")

	arena._reset_arena()
	check(arena.boss_attack == "Heavy", "初始为重击")
	arena.boss_phase = "Recover"
	arena.boss_phase_elapsed = arena.Config.BOSS_RECOVERY_DURATION
	arena._tick_boss(0.001)
	check(arena.boss_attack == "Sweep", "重击后交替为横扫")
	arena.boss_phase = "Recover"
	arena.boss_phase_elapsed = arena.Config.BOSS_RECOVERY_DURATION
	arena._tick_boss(0.001)
	check(arena.boss_attack == "Heavy", "横扫后交替回重击")

	arena._reset_arena()
	arena.boss_attack = "Sweep"
	arena.boss_phase = "Telegraph"
	arena.boss_phase_elapsed = 0.54
	arena.player.position = arena.boss.position + Vector2(150, 0)
	arena._tick_boss(0.02)
	arena._tick_boss(0.01)
	check(arena.state.player_stability == 100.0 - arena.Config.BOSS_SWEEP_PRESSURE, "扇形内被横扫命中")
	arena._reset_arena()
	arena.boss_attack = "Sweep"
	arena.boss_phase = "Telegraph"
	arena.boss_phase_elapsed = 0.54
	arena.player.position = arena.boss.position + Vector2(120, 100)
	arena._tick_boss(0.02)
	check(arena.state.player_stability == 100.0, "侧移出扇形躲过横扫")
	arena.boss_attack = "Sweep"
	arena.boss_phase = "Telegraph"
	arena.boss_phase_elapsed = 0.54
	arena.player.position = arena.boss.position + Vector2(250, 0)
	arena._tick_boss(0.02)
	check(arena.state.player_stability == 100.0, "距离超过横扫范围安全")

	arena._reset_arena()
	arena.infinite_energy = false
	arena.player_energy = 39
	arena._request_skill("Burst", 40, 35.0, arena.Config.BURST_INTERACTION_RANGE)
	check(arena.current_action == "", "能量 39 时无法释放爆发")
	arena.player_energy = 40
	arena._request_skill("Burst", 40, 35.0, arena.Config.BURST_INTERACTION_RANGE)
	check(arena.current_action == "Burst", "能量 40 时可以释放爆发")
	arena.infinite_energy = true

	arena._reset_arena()
	check(arena.player_hp == arena.Config.PLAYER_MAX_HP and not arena.defeat, "重置后血量回满且未战败")
	arena.player.position = arena.boss.position + Vector2(100, 0)
	arena.player_hp = 10.0
	arena._apply_boss_pressure("Heavy", arena.Config.BOSS_HEAVY_PRESSURE, "受到重击")
	check(arena.defeat, "血量清零进入战败")
	check(arena.current_action == "", "战败后清空当前动作")
	arena._reset_arena()
	check(not arena.defeat and arena.player_hp == arena.Config.PLAYER_MAX_HP, "战败后按 R 重置恢复")

	if failures == 0:
		print("技能交互测试：全部通过")
	else:
		print("技能交互测试：", failures, " 项失败")
	arena.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
