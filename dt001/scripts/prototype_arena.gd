extends Node2D

const Config = preload("res://scripts/combat_config.gd")
const State = preload("res://scripts/combat_state.gd")
const Actor = preload("res://scripts/combat_actor.gd")
const CombatLogger = preload("res://scripts/event_logger.gd")

var state = State.new()
var event_logger = CombatLogger.new()
signal strike(radius: float, power: float)

var basic_range := Config.BASIC_INTERACTION_RANGE
var burst_range := Config.BURST_INTERACTION_RANGE
var return_range := Config.REENTRY_TARGET_RANGE

var player: Node2D
var boss: Node2D
var hud: CanvasLayer
var hud_script: CanvasItem
var font: Font
var audio_player: AudioStreamPlayer
var banner := ""
var banner_remaining := 0.0
var elapsed := 0.0
var last_state_label := "Stable"
var last_boss_label := "Stable"

var current_action := ""
var action_elapsed := 0.0
var action_duration := 0.0
var action_hit := false
var action_committed := false
var action_pressure := 0.0
var combo_step := 0
var buffered_attack := false
var recovery_kind := ""
var recovery_remaining := 0.0
var player_energy := 0
var infinite_energy := false
var hold_to_combo := true
var hit_stop_remaining := 0.0
var camera_shake := 0.0
var visual_offset := Vector2.ZERO
var spell_reentry_remaining := 0.0
var burst_windup := Config.BURST_WINDUP
var feedback_text := ""
var feedback_remaining := 0.0
var feedback_position := Vector2.ZERO
var test_number := 1
var spell_projectile_active := false
var spell_projectile_position := Vector2.ZERO
var spell_projectile_direction := Vector2.RIGHT
var spell_projectile_distance := 0.0
var player_hp := Config.PLAYER_MAX_HP
var defeat := false
var spell_mode := "A"
var boss_lunge := true
var hard_damage := true
var spell_read := false
var boss_telegraph_stretch := 0.0
var reentry_target := Vector2.ZERO
var break_ring_position := Vector2.ZERO
var break_ring_remaining := 0.0

var boss_phase := "Idle"
var boss_phase_elapsed := 0.0
var boss_hit_done := false
var boss_attack := "Heavy"
var sweep_direction := Vector2.RIGHT


func room_title() -> String:
	return "DT-001  /  战斗稳定性原型"


func _ready() -> void:
	font = load("res://assets/fonts/MicrosoftYaHei.ttc")
	audio_player = AudioStreamPlayer.new()
	add_child(audio_player)
	player = Actor.new()
	player.is_player = true
	player.position = Vector2(535, 420)
	add_child(player)
	boss = Actor.new()
	boss.is_player = false
	boss.position = Vector2(730, 400)
	add_child(boss)
	hud = CanvasLayer.new()
	add_child(hud)
	hud_script = load("res://scripts/debug_hud.gd").new()
	hud_script.arena = self
	hud_script.font = font
	hud.add_child(hud_script)
	state.pressure_resolved.connect(_on_pressure_resolved)
	state.break_started.connect(_on_break_started)
	state.recovery_completed.connect(_on_recovery_completed)
	event_logger.open()
	_reset_arena()
	print("DT-005.5 · 遗忘庭院" if has_method("paint_enemy") else "DT-004.5 · 范围剑技" if has_method("_touch") else "DT-004.4 · 轻点出刀，长按蓄力，F8 改键" if has_method("_direction") else "DT-004 · 空格闪避，K 原地施法，R 重置" if _uses_dodge() else "DT-001 已启动：J 普攻，可按住连击；K 法术；L 爆发；空格退出；R 重置；1～5 测试场景")


func _physics_process(delta: float) -> void:
	elapsed += delta
	banner_remaining = maxf(0.0, banner_remaining - delta)
	feedback_remaining = maxf(0.0, feedback_remaining - delta)
	camera_shake = maxf(0.0, camera_shake - delta)
	_handle_global_input()
	if defeat:
		hud_script.queue_redraw()
		queue_redraw()
		return
	_handle_combat_input()
	spell_reentry_remaining = maxf(0.0, spell_reentry_remaining - delta)
	break_ring_remaining = maxf(0.0, break_ring_remaining - delta)
	if hit_stop_remaining > 0.0:
		hit_stop_remaining = maxf(0.0, hit_stop_remaining - delta)
		hud_script.queue_redraw()
		queue_redraw()
		return
	_tick_player_action(delta)
	_tick_recovery(delta)
	_tick_player_break()
	_tick_boss(delta)
	_tick_spell_projectile(delta)
	_update_facing()
	state.tick(delta, _can_player_recover())
	_sync_presentation()
	hud_script.queue_redraw()
	queue_redraw()


func _exit_tree() -> void:
	event_logger.close()


func _handle_global_input() -> void:
	if Input.is_action_just_pressed("reset"):
		_reset_arena()
	if Input.is_action_just_pressed("toggle_hud"):
		hud_script.visible = not hud_script.visible
	if Input.is_action_just_pressed("toggle_energy"):
		infinite_energy = not infinite_energy
	if Input.is_action_just_pressed("toggle_log"):
		hud_script.show_log = not hud_script.show_log
	if not has_method("_direction") and Input.is_action_just_pressed("toggle_combo"):
		hold_to_combo = not hold_to_combo
		_show_banner("按住 J 自动连击：" + ("开启" if hold_to_combo else "关闭，请逐次按攻击"))
	if Input.is_action_just_pressed("toggle_spell_mode"):
		spell_mode = "B" if spell_mode == "A" else "A"
		_show_banner("K 模式：" + ("A 读招转换（仅 Boss 前摇期可重返）" if spell_mode == "A" else "B 冲回重返（随时可冲回第三段）"))
	if Input.is_action_just_pressed("toggle_lunge"):
		boss_lunge = not boss_lunge
		_show_banner("Boss 前摇追踪：" + ("开启" if boss_lunge else "关闭"))
	if Input.is_action_just_pressed("toggle_damage"):
		hard_damage = not hard_damage
		_show_banner("重击伤害：" + ("硬（32 / 20）" if hard_damage else "软（25 / 15）"))
	if Input.is_action_just_pressed("quit"):
		get_tree().quit()
	for index in range(1, 6):
		if Input.is_action_just_pressed("test_" + str(index)):
			_load_test(index)


func _reset_arena() -> void:
	state.reset()
	player.position = Vector2(535, 420)
	boss.position = Vector2(730, 400)
	current_action = ""
	action_elapsed = 0.0
	action_duration = 0.0
	action_hit = false
	action_committed = false
	action_pressure = 0.0
	combo_step = 0
	buffered_attack = false
	recovery_kind = ""
	recovery_remaining = 0.0
	player_energy = 0
	player_hp = Config.PLAYER_MAX_HP
	defeat = false
	boss_phase = "Idle"
	boss_phase_elapsed = 0.0
	boss_hit_done = false
	boss_attack = "Heavy"
	sweep_direction = Vector2.RIGHT
	boss_telegraph_stretch = 0.0
	spell_read = false
	spell_projectile_active = false
	spell_projectile_distance = 0.0
	hit_stop_remaining = 0.0
	camera_shake = 0.0
	visual_offset = Vector2.ZERO
	spell_reentry_remaining = 0.0
	burst_windup = Config.BURST_WINDUP
	player.draw_offset = Vector2.ZERO
	boss.draw_offset = Vector2.ZERO
	last_state_label = "Stable"
	last_boss_label = "Stable"
	test_number = 1
	_show_banner("测试一：安全连击｜按住 J，观察四段攻击")


func _load_test(number: int) -> void:
	_reset_arena()
	test_number = number
	match number:
		1:
			_show_banner("测试一：安全连击｜按住 J")
		2:
			state.debug_set_stability("Player", 50.0)
			state.debug_set_stability("Boss", 70.0)
			_show_banner("测试二：危险承诺｜我方 50，敌方 70")
		3:
			state.debug_set_stability("Player", 24.0)
			state.debug_set_stability("Boss", 24.0)
			_show_banner("测试三：绝境选择｜继续 A4，还是 L 爆发？")
		4:
			state.debug_set_stability("Player", 15.0)
			_show_banner("测试四：我方失稳｜留在红圈等待重击")
		5:
			state.debug_set_stability("Boss", 28.0)
			_show_banner("测试五：敌方失稳｜J 接招，L 尝试结算")


func _uses_dodge() -> bool:
	return false


func _spell_retreat_distance() -> float:
	return Config.SPELL_RETREAT_DISTANCE


func _handle_combat_input() -> void:
	if Input.is_action_just_pressed("attack"):
		buffered_attack = true
	if Input.is_action_just_pressed("spell"):
		_request_skill("Spell", 20, 8.0, Config.SPELL_INTERACTION_RANGE)
	if Input.is_action_just_pressed("burst"):
		_request_skill("Burst", 40, 35.0, burst_range)
	if not _uses_dodge() and Input.is_action_just_pressed("exit"):
		_request_exit()
	if buffered_attack and _can_start_action():
		_start_next_attack()
		buffered_attack = false


func _can_start_action() -> bool:
	if not state.player_can_act or recovery_remaining > 0.0:
		return false
	if current_action == "":
		return true
	if not Config.ATTACKS.has(current_action):
		return false
	var data: Dictionary = Config.ATTACKS[current_action]
	return combo_step < 4 and action_elapsed >= float(data.chain_at)


func _start_next_attack(forced_step: int = 0) -> void:
	if forced_step == 0 and current_action == "" and spell_reentry_remaining > 0.0 and spell_mode == "B":
		_begin_reentry_dash()
		return
	var step := forced_step
	if step == 0:
		if current_action == "":
			step = 3 if spell_reentry_remaining > 0.0 else 1
		else:
			step = mini(combo_step + 1, 4)
	if spell_reentry_remaining > 0.0:
		spell_reentry_remaining = 0.0
		_show_banner("法术读招 → 第三段重返" if spell_mode == "A" else "法术转换 → 第三段重返")
	combo_step = step
	current_action = "A" + str(combo_step)
	action_elapsed = 0.0
	action_duration = float(Config.ATTACKS[current_action].duration)
	action_hit = false
	action_committed = false
	action_pressure = 0.0
	state.boss_recovery_locked = false
	player.facing = (boss.position - player.position).normalized()
	if _within(boss.position, basic_range):
		player.position += player.facing * (6.0 if combo_step < 4 else 10.0)


func _begin_reentry_dash() -> void:
	var to_boss: Vector2 = boss.position - player.position
	var distance := to_boss.length()
	reentry_target = player.position
	if distance > return_range:
		reentry_target = boss.position - to_boss.normalized() * return_range
	reentry_target.x = clampf(reentry_target.x, Config.ARENA_RECT.position.x + 24.0, Config.ARENA_RECT.end.x - 24.0)
	reentry_target.y = clampf(reentry_target.y, Config.ARENA_RECT.position.y + 24.0, Config.ARENA_RECT.end.y - 24.0)
	spell_reentry_remaining = 0.0
	current_action = "Reentry"
	action_elapsed = 0.0
	action_duration = Config.REENTRY_DASH_DURATION
	action_hit = false
	action_committed = false
	action_pressure = 0.0
	state.set_exposure("Normal")
	_show_banner("冲回：贴近后接第三段")


func _request_skill(skill: String, cost: int, pressure: float, reach: float) -> void:
	if not state.player_can_act or recovery_remaining > 0.0:
		return
	if current_action == "Reentry":
		return
	if not infinite_energy and player_energy < cost:
		_show_banner("能量不足：先普攻命中积攒能量")
		return
	if not infinite_energy:
		player_energy -= cost
	var commitment := "已承诺" if action_committed else "动作中"
	if current_action != "" and not action_committed:
		commitment = "自由退出"
	_end_action()
	player.facing = (boss.position - player.position).normalized()
	current_action = skill
	burst_windup = Config.BURST_OPPORTUNITY_WINDUP if state.boss_stability < Config.STABLE_THRESHOLD else Config.BURST_WINDUP
	action_duration = Config.SKILL_RECOVERY if skill == "Spell" else burst_windup + Config.BURST_RECOVERY
	action_elapsed = 0.0
	action_hit = false
	action_committed = false
	action_pressure = pressure
	recovery_kind = ""
	state.set_exposure("Normal")
	spell_reentry_remaining = 0.0
	if skill == "Spell":
		_resolve_spell_mode()
		spell_projectile_active = true
		spell_projectile_position = player.position + player.facing * 34.0
		spell_projectile_direction = player.facing
		spell_projectile_distance = 0.0
		player.position -= player.facing * _spell_retreat_distance()
		_play_tone(650.0, 0.12)
	else:
		_play_tone(145.0, 0.20)


func _resolve_spell_mode() -> void:
	spell_read = boss_phase == "Telegraph"
	spell_reentry_remaining = 0.0
	if spell_mode == "B":
		spell_reentry_remaining = Config.SPELL_REENTRY_WINDOW
		return
	if spell_read:
		boss_telegraph_stretch = Config.SPELL_TELEGRAPH_STRETCH
		spell_reentry_remaining = Config.SPELL_REENTRY_WINDOW
		_show_banner("读招成功：Boss 前摇延长 0.35 秒，按攻击 回第三段")
	else:
		_show_banner("空转换：不在 Boss 前摇期，法术不提供第三段重返")


func _within(p: Vector2, radius: float) -> bool:
	return player.position.distance_to(p) <= radius

func _tick_skill() -> void:
	if current_action != "Burst" or action_hit:
		return
	if action_elapsed < burst_windup:
		return
	action_hit = true
	strike.emit(burst_range, action_pressure)
	var can_hit: bool = state.boss_stability > 0.0 or state.boss_opportunity_remaining > 0.0
	if _within(boss.position, burst_range) and can_hit:
		state.boss_recovery_locked = true
		var in_opportunity: bool = state.boss_opportunity_remaining > 0.0
		if in_opportunity:
			state.boss_restart_stability = Config.BOSS_OPPORTUNITY_BONUS_RESTART
		state.resolve_pressure("Boss", "Burst", action_pressure, "技能承诺")
		boss.hit_pulse = 0.24
		boss.flash_remaining = 0.20
		hit_stop_remaining = 0.10
		camera_shake = 0.26
		feedback_text = "机会结算！敌方重返稳定 -20" if in_opportunity else "蓄力命中"
		feedback_remaining = 0.75
		feedback_position = boss.position + Vector2(-78, -82)
		_play_tone(85.0, 0.28)
	else:
		_show_banner("未命中首领 · 检查方向与距离")


func _tick_spell_projectile(delta: float) -> void:
	if not spell_projectile_active:
		return
	var travel := Config.PROJECTILE_SPEED * delta
	spell_projectile_position += spell_projectile_direction * travel
	spell_projectile_distance += travel
	if spell_projectile_position.distance_to(boss.position) <= 38.0 and state.boss_stability > 0.0:
		spell_projectile_active = false
		state.boss_recovery_locked = true
		state.resolve_pressure("Boss", "Spell", 8.0, _spell_commitment_label())
		boss.hit_pulse = 0.18
		boss.flash_remaining = 0.12
		feedback_text = "法术命中" if _spell_retreat_distance() == 0 else "法术命中 · 已拉开距离"
		feedback_remaining = 0.65
		feedback_position = boss.position + Vector2(-85, -75)
		_play_tone(510.0, 0.13)
	elif spell_projectile_distance >= Config.SPELL_INTERACTION_RANGE:
		spell_projectile_active = false


func _request_exit() -> void:
	if current_action == "" or not state.player_can_act:
		return
	if current_action == "Spell" or current_action == "Burst" or current_action == "Reentry":
		_show_banner("技能收招中：观察 Boss，再决定下一步")
		return
	var data: Dictionary = Config.ATTACKS[current_action]
	var can_exit := action_elapsed <= float(data.free_exit)
	if float(data.late_exit) >= 0.0:
		can_exit = can_exit or action_elapsed >= float(data.late_exit)
	if not can_exit:
		_show_banner("已深入承诺：等后段退出窗口，或按 K / L 转换")
		return
	var exit_time := Config.NEUTRAL_RECOVERY
	if action_elapsed >= float(data.late_exit) and float(data.late_exit) >= 0.0:
		exit_time = Config.LATE_EXIT_RECOVERY
	_end_action()
	recovery_kind = "Exit"
	recovery_remaining = exit_time
	player.position -= player.facing * 45.0


func _end_action() -> void:
	current_action = ""
	action_elapsed = 0.0
	action_duration = 0.0
	action_hit = false
	action_committed = false
	action_pressure = 0.0
	combo_step = 0
	buffered_attack = false


func _basic_miss() -> String:
	return "落空：再靠近一些"


func _basic_rewards(data: Dictionary) -> void:
	action_pressure = float(data.pressure)
	player_energy = mini(100, player_energy + int(data.energy))


func _tick_player_action(delta: float) -> void:
	if current_action == "":
		return
	action_elapsed += delta
	if current_action == "Reentry":
		player.position = player.position.move_toward(reentry_target, Config.REENTRY_DASH_SPEED * delta)
		player.facing = (boss.position - player.position).normalized()
		if action_elapsed >= action_duration:
			_end_action()
			_start_next_attack(3)
		return
	if current_action == "Spell" or current_action == "Burst":
		_tick_skill()
		if action_elapsed >= action_duration:
			_end_action()
			recovery_kind = ""
			state.set_exposure("Normal")
			state.boss_recovery_locked = false
		return
	var data: Dictionary = Config.ATTACKS[current_action]
	var threshold := float(data.threshold)
	if has_method("_direction") and threshold >= 0:
		threshold = minf(threshold,action_duration*0.45)
	if threshold >= 0.0 and action_elapsed >= threshold and not action_committed:
		action_committed = true
		state.set_exposure(str(data.exposure))
		player.commit_pop = 0.22
		player.hit_pulse = 0.18
		_play_tone(330.0 if current_action == "A3" else 235.0, 0.09)
		_play_tone(660.0 if current_action == "A3" else 470.0, 0.14)
	if not action_hit and action_elapsed >= action_duration * Config.HIT_PROGRESS:
		action_hit = true
		strike.emit(basic_range, float(data.pressure))
		if _within(boss.position, basic_range) and state.boss_stability > 0.0:
			state.boss_recovery_locked = true
			_basic_rewards(data)
			state.resolve_pressure("Boss", current_action, action_pressure, _commitment_label())
			boss.hit_pulse = 0.18
			boss.flash_remaining = 0.12
			hit_stop_remaining = 0.045 if combo_step < 4 else 0.095
			camera_shake = 0.08 if combo_step < 4 else 0.16
			feedback_text = "命中 · 稳定 -%d" % int(action_pressure)
			feedback_remaining = 0.65
			feedback_position = boss.position + Vector2(-48, -74)
			_play_tone(410.0 + combo_step * 55.0, 0.06)
		else:
			feedback_text = _basic_miss()
			feedback_remaining = 0.65
			feedback_position = player.position + Vector2(-48, -64)
	if action_elapsed >= action_duration:
		var keep_combo := combo_step < 4 and (buffered_attack or (hold_to_combo and Input.is_action_pressed("attack")))
		_end_action()
		recovery_kind = "连击中" if keep_combo else "收招"
		recovery_remaining = 0.0 if keep_combo else Config.NEUTRAL_RECOVERY
		if keep_combo:
			_start_next_attack()


func _tick_recovery(delta: float) -> void:
	if recovery_remaining <= 0.0:
		return
	recovery_remaining = maxf(0.0, recovery_remaining - delta)
	if recovery_remaining <= 0.0:
		recovery_kind = ""
		state.set_exposure("Normal")
		state.boss_recovery_locked = false


func _tick_player_break() -> void:
	if state.player_break_remaining > 0.0:
		_end_action()
		recovery_kind = ""
		recovery_remaining = 0.0
		state.boss_recovery_locked = false


func _can_player_recover() -> bool:
	return current_action == "" and recovery_remaining <= 0.0 and state.player_break_remaining <= 0.0


func _tick_boss(delta: float) -> void:
	if not state.boss_can_attack:
		boss_phase = "Idle"
		boss_phase_elapsed = 0.0
		boss_hit_done = false
		return
	if state.player_break_remaining > 0.0:
		# 玩家失稳期间：Boss 继续逼近；恢复前 0.40s 允许起手重击前摇，让玩家醒来即有威胁
		_move_boss_toward(player.position, Config.BOSS_MOVE_SPEED, delta)
		if state.player_break_remaining <= 0.40 and boss_phase == "Idle":
			boss_phase = "Telegraph"
			boss_phase_elapsed = 0.0
			boss_hit_done = false
		return
	boss_phase_elapsed += delta
	if boss_phase == "Idle" or boss_phase == "Recover":
		_tick_boss_approach(delta)
	elif boss_phase == "Telegraph" and boss_lunge:
		_tick_boss_lunge(delta)
	if boss_phase == "Idle" and boss_phase_elapsed >= Config.BOSS_IDLE_DURATION:
		boss_attack = "Sweep" if boss_attack == "Heavy" else "Heavy"
		boss_phase = "Telegraph"
		boss_phase_elapsed = 0.0
		boss_hit_done = false
		boss_telegraph_stretch = 0.0
		if boss_attack == "Sweep":
			sweep_direction = (player.position - boss.position).normalized()
	elif boss_phase == "Telegraph" and boss_phase_elapsed >= _boss_windup():
		boss_phase = "Active"
		boss_phase_elapsed = 0.0
		boss_telegraph_stretch = 0.0
	elif boss_phase == "Active":
		if not boss_hit_done:
			boss_hit_done = true
			if boss_attack == "Heavy":
				_apply_boss_pressure("Heavy", _heavy_pressure(), "受到重击")
			else:
				_apply_boss_sweep()
		if boss_phase_elapsed >= Config.BOSS_ACTIVE_DURATION:
			boss_phase = "Followup" if boss_attack == "Heavy" else "Recover"
			boss_phase_elapsed = 0.0
	elif boss_phase == "Followup" and boss_phase_elapsed >= Config.BOSS_FOLLOWUP_DELAY:
		_apply_boss_pressure("Heavy Followup", _followup_pressure(), "追压 · 第二段")
		boss_phase = "Recover"
		boss_phase_elapsed = 0.0
	elif boss_phase == "Recover" and boss_phase_elapsed >= Config.BOSS_RECOVERY_DURATION:
		boss_phase = "Idle"
		boss_phase_elapsed = 0.0
		boss_attack = "Sweep" if boss_attack == "Heavy" else "Heavy"


func _boss_windup() -> float:
	if boss_attack == "Sweep":
		return Config.BOSS_SWEEP_WINDUP
	return Config.BOSS_TELEGRAPH_DURATION + boss_telegraph_stretch


func _apply_boss_sweep() -> void:
	var to_player: Vector2 = player.position - boss.position
	var distance := to_player.length()
	if distance > Config.BOSS_SWEEP_RANGE:
		_show_banner("横扫落空：贴身侧移即可躲开")
		return
	var angle := rad_to_deg(sweep_direction.angle_to(to_player))
	if absf(angle) > Config.BOSS_SWEEP_HALF_ANGLE:
		return
	if not _take_boss_hit("Sweep", Config.BOSS_SWEEP_PRESSURE, Config.BOSS_SWEEP_RANGE):
		return
	if player_hp <= 0.0:
		_end_action()
		defeat = true
		_show_banner("战败：血量耗尽 · 按 R 重新开始")
	player.hit_pulse = 0.18
	player.flash_remaining = 0.15
	hit_stop_remaining = 0.075
	camera_shake = 0.22
	feedback_text = "横扫命中 · 暴露 ×%s" % str(Config.EXPOSURE_MULTIPLIERS[state.player_exposure])
	feedback_remaining = 0.8
	feedback_position = player.position + Vector2(-74, -70)
	_play_tone(130.0, 0.18)


func _tick_boss_approach(delta: float) -> void:
	_move_boss_toward(player.position, Config.BOSS_MOVE_SPEED, delta)


func _tick_boss_lunge(delta: float) -> void:
	_move_boss_toward(player.position, Config.BOSS_LUNGE_SPEED, delta)


func _move_boss_toward(target: Vector2, speed: float, delta: float) -> void:
	var to_target: Vector2 = target - boss.position
	var distance := to_target.length()
	if distance <= Config.BOSS_ATTACK_RANGE:
		return
	var step := minf(speed * delta, distance - Config.BOSS_ATTACK_RANGE)
	boss.position += to_target.normalized() * step
	boss.position.x = clampf(boss.position.x, Config.ARENA_RECT.position.x + 40.0, Config.ARENA_RECT.end.x - 40.0)
	boss.position.y = clampf(boss.position.y, Config.ARENA_RECT.position.y + 40.0, Config.ARENA_RECT.end.y - 40.0)


func _heavy_pressure() -> float:
	return Config.BOSS_HEAVY_PRESSURE if hard_damage else Config.BOSS_HEAVY_PRESSURE_SOFT


func _followup_pressure() -> float:
	return Config.BOSS_FOLLOWUP_PRESSURE if hard_damage else Config.BOSS_FOLLOWUP_PRESSURE_SOFT


func _take_boss_hit(action: String, pressure: float, _radius: float) -> bool:
	var exposure: String = state.player_exposure
	state.resolve_pressure("Player", action, pressure, _commitment_label())
	var damage := pressure * float(Config.EXPOSURE_MULTIPLIERS[exposure if _uses_dodge() else state.player_exposure])
	player_hp = maxf(0.0, player_hp - damage)
	return true


func _apply_boss_pressure(action: String, pressure: float, label: String) -> void:
	if player.position.distance_to(boss.position) > Config.BOSS_ATTACK_RANGE:
		return
	if not _take_boss_hit(action, pressure, Config.BOSS_ATTACK_RANGE):
		return
	if player_hp <= 0.0:
		_end_action()
		defeat = true
		_show_banner("战败：血量耗尽 · 按 R 重新开始")
	player.hit_pulse = 0.18
	player.flash_remaining = 0.15
	hit_stop_remaining = 0.075
	camera_shake = 0.22
	feedback_text = label + " · 暴露 ×%s" % str(Config.EXPOSURE_MULTIPLIERS[state.player_exposure])
	feedback_remaining = 0.8
	feedback_position = player.position + Vector2(-74, -70)
	_play_tone(95.0, 0.18)


func _update_facing() -> void:
	var movement := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var speed := Config.PLAYER_SPEED
	if recovery_kind == "Exit":
		speed = Config.RETREAT_SPEED
	if state.player_can_move and current_action == "":
		player.position += movement * speed * get_physics_process_delta_time()
	player.position.x = clampf(player.position.x, Config.ARENA_RECT.position.x + 24.0, Config.ARENA_RECT.end.x - 24.0)
	player.position.y = clampf(player.position.y, Config.ARENA_RECT.position.y + 24.0, Config.ARENA_RECT.end.y - 24.0)
	if movement.length() > 0.1 and current_action == "":
		player.facing = movement.normalized()
	elif current_action != "":
		player.facing = (boss.position - player.position).normalized()
	boss.facing = (player.position - boss.position).normalized()
	if camera_shake > 0.0:
		visual_offset = Vector2(sin(elapsed * 93.0), cos(elapsed * 77.0)) * 3.5
	else:
		visual_offset = Vector2.ZERO
	player.draw_offset = visual_offset
	boss.draw_offset = visual_offset


func _sync_presentation() -> void:
	player.exposure = state.player_exposure
	player.stability_label = Config.stability_label(state.player_stability)
	player.action = current_action
	player.action_progress = action_elapsed
	player.action_duration = action_duration
	boss.stability_label = "Break" if state.boss_opportunity_remaining > 0.0 else Config.stability_label(state.boss_stability)
	if last_state_label != Config.stability_label(state.player_stability):
		last_state_label = Config.stability_label(state.player_stability)
		if last_state_label != "Stable":
			_play_tone(160.0, 0.14)
	last_boss_label = boss.stability_label


func _on_pressure_resolved(entry: Dictionary) -> void:
	event_logger.record(entry)


func _on_break_started(actor: String) -> void:
	_show_banner("我方失稳：先恢复行动，再寻找机会" if actor == "Player" else "敌方失稳：选择连击、爆发，或调整位置")
	if actor == "Player":
		player.flash_remaining = 0.28
		boss_phase = "Idle"
		boss_phase_elapsed = 0.0
		boss_telegraph_stretch = 0.0
		boss_hit_done = false
	else:
		boss.flash_remaining = 0.35
	break_ring_position = player.position if actor == "Player" else boss.position
	break_ring_remaining = 0.55
	camera_shake = 0.28
	_play_tone(70.0, 0.30)
	_play_tone(140.0, 0.22)


func _on_recovery_completed(actor: String) -> void:
	_show_banner("我方恢复行动：稳定值 45" if actor == "Player" else "机会窗口关闭：Boss 恢复行动")
	_play_tone(440.0, 0.12)


func _commitment_label() -> String:
	if current_action == "":
		return "无"
	if current_action == "Spell":
		return "原地施法" if _spell_retreat_distance() == 0 else "转换 / 后撤"
	if current_action == "Burst":
		return "蓄力结算" if not action_hit else "爆发收招"
	if current_action == "Reentry":
		return "冲回"
	if action_committed:
		return "已承诺"
	return "动作中"


func _spell_commitment_label() -> String:
	if spell_mode == "B":
		return "冲回转换"
	return "读招转换" if spell_read else "空转换"


func _show_banner(text: String) -> void:
	banner = text
	banner_remaining = 1.5


func _play_tone(frequency: float, duration: float) -> void:
	if audio_player == null or DisplayServer.get_name() == "headless":
		return
	var generator := AudioStreamGenerator.new()
	generator.mix_rate = 22050.0
	generator.buffer_length = 0.5
	audio_player.stream = generator
	audio_player.play()
	var playback: AudioStreamGeneratorPlayback = audio_player.get_stream_playback()
	var count := int(22050.0 * duration)
	for index in range(count):
		var envelope := 1.0 - float(index) / float(count)
		var sample := sin(TAU * frequency * float(index) / 22050.0) * 0.16 * envelope
		playback.push_frame(Vector2(sample, sample))


func _draw() -> void:
	_draw_floor()
	_draw_attacks()

func _draw_floor() -> void:
	draw_style_box(_panel_style(Color("111824"), Color("29364a")), Config.ARENA_RECT)
	_draw_walls()
	for x in range(int(Config.ARENA_RECT.position.x) + 24, int(Config.ARENA_RECT.end.x) - 8, 40):
		draw_line(Vector2(x, Config.ARENA_RECT.position.y + 16), Vector2(x, Config.ARENA_RECT.end.y - 16), Color(0.25, 0.32, 0.42, 0.08), 1.0)
	for y in range(int(Config.ARENA_RECT.position.y) + 24, int(Config.ARENA_RECT.end.y) - 8, 40):
		draw_line(Vector2(Config.ARENA_RECT.position.x + 16, y), Vector2(Config.ARENA_RECT.end.x - 16, y), Color(0.25, 0.32, 0.42, 0.08), 1.0)

func _draw_attacks() -> void:
	if boss_phase == "Telegraph":
		if boss_attack == "Heavy":
			var ratio := clampf(boss_phase_elapsed / _boss_windup(), 0.0, 1.0)
			draw_circle(boss.position, Config.BOSS_ATTACK_RANGE, Color(0.94, 0.34, 0.26, 0.07 + ratio * 0.10))
			draw_arc(boss.position, Config.BOSS_ATTACK_RANGE * (1.0 - ratio * 0.45), 0.0, TAU, 96, Color(1.0, 0.48, 0.32, 0.5 + ratio * 0.5), 3.0, true)
			draw_string(font, boss.position + Vector2(-100, -Config.BOSS_ATTACK_RANGE - 16), "重击准备 · 离开红圈", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("ffb07c"))
		else:
			var ratio := clampf(boss_phase_elapsed / _boss_windup(), 0.0, 1.0)
			var base_angle := sweep_direction.angle()
			var half := deg_to_rad(Config.BOSS_SWEEP_HALF_ANGLE)
			var points := PackedVector2Array([boss.position])
			var arc_points := 24
			for i in range(arc_points + 1):
				var a := base_angle - half + (2.0 * half) * float(i) / float(arc_points)
				points.append(boss.position + Vector2.from_angle(a) * Config.BOSS_SWEEP_RANGE)
			draw_colored_polygon(points, Color(0.32, 0.85, 0.45, 0.05 + ratio * 0.09))
			var sweep_angle := base_angle - half + 2.0 * half * ratio
			draw_line(boss.position, boss.position + Vector2.from_angle(sweep_angle) * Config.BOSS_SWEEP_RANGE, Color(0.55, 1.0, 0.6, 0.6 + ratio * 0.4), 4.0, true)
			draw_arc(boss.position, Config.BOSS_SWEEP_RANGE, base_angle - half, base_angle + half, 48, Color(0.45, 0.95, 0.55, 0.5 + ratio * 0.5), 3.0, true)
			draw_string(font, boss.position + Vector2(-110, -Config.BOSS_SWEEP_RANGE - 14), "横扫将至 · 侧移出扇形", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("9fe6a0"))
	elif boss_phase == "Active":
		if boss_attack == "Heavy":
			draw_circle(boss.position, Config.BOSS_ATTACK_RANGE, Color(1.0, 0.78, 0.4, 0.22))
			draw_arc(boss.position, Config.BOSS_ATTACK_RANGE, 0.0, TAU, 96, Color("fff2b0"), 6.0, true)
		else:
			var base_angle := sweep_direction.angle()
			var half := deg_to_rad(Config.BOSS_SWEEP_HALF_ANGLE)
			var points := PackedVector2Array([boss.position])
			for i in range(25):
				var a := base_angle - half + (2.0 * half) * float(i) / 24.0
				points.append(boss.position + Vector2.from_angle(a) * Config.BOSS_SWEEP_RANGE)
			draw_colored_polygon(points, Color(0.5, 1.0, 0.55, 0.20))
			draw_arc(boss.position, Config.BOSS_SWEEP_RANGE, base_angle - half, base_angle + half, 48, Color("c8ffbe"), 5.0, true)
	elif boss_phase == "Followup":
		var ratio := clampf(boss_phase_elapsed / Config.BOSS_FOLLOWUP_DELAY, 0.0, 1.0)
		draw_arc(boss.position, Config.BOSS_ATTACK_RANGE - 12.0, -PI * 0.5, -PI * 0.5 + TAU * ratio, 72, Color("ffbb72"), 5.0, true)
		draw_string(font, boss.position + Vector2(-78, -Config.BOSS_ATTACK_RANGE - 16), "追压将至 · 第二段", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("ffbb72"))
	elif boss_phase == "Recover":
		var ratio := clampf(boss_phase_elapsed / Config.BOSS_RECOVERY_DURATION, 0.0, 1.0)
		draw_arc(boss.position, 51.0, -PI * 0.5, -PI * 0.5 + TAU * ratio, 40, Color("8ac6ad"), 4.0, true)
		draw_string(font, boss.position + Vector2(-98, -68), "Boss 收招 · 反击窗口", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("a5e2bd"))
	if spell_projectile_active:
		draw_line(spell_projectile_position - spell_projectile_direction * 38.0, spell_projectile_position, Color(0.44, 0.82, 1.0, 0.55), 9.0, true)
		draw_circle(spell_projectile_position, 12.0, Color("82d9ff"))
		draw_arc(spell_projectile_position, 19.0, 0.0, TAU, 28, Color("dcf5ff"), 2.0, true)
	if break_ring_remaining > 0.0:
		var ring_ratio := 1.0 - break_ring_remaining / 0.55
		var ring_alpha := 1.0 - ring_ratio
		draw_arc(break_ring_position, 30.0 + 150.0 * ring_ratio, 0.0, TAU, 64, Color(1.0, 0.94, 0.65, ring_alpha), 7.0, true)
		draw_circle(break_ring_position, 26.0, Color(1.0, 1.0, 1.0, ring_alpha * 0.5))
	if current_action == "Burst" and not action_hit:
		var ratio := clampf(action_elapsed / burst_windup, 0.0, 1.0)
		draw_arc(player.position, 48.0, -PI * 0.5, -PI * 0.5 + TAU * ratio, 40, Color("ffcb66"), 6.0, true)
		draw_string(font, player.position + Vector2(-48, -65), "爆发蓄力", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("ffdb8f"))
	elif current_action == "Burst":
		draw_arc(boss.position, 80.0, 0.0, TAU, 64, Color(1.0, 0.55, 0.27, 0.55), 9.0, true)
	if banner_remaining > 0.0:
		var text_width := font.get_string_size(banner, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
		draw_string(font, Vector2((1280.0 - text_width) * 0.5, 105), banner, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("f7d58a"))
	if feedback_remaining > 0.0:
		draw_string(font, feedback_position + visual_offset, feedback_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("fff0b5"))


func _draw_walls() -> void:
	var rect := Config.ARENA_RECT
	var wall_color := Color("3d4f6b")
	var accent := Color("6f8fb8")
	var thickness := 10.0
	var offset := 5.0
	draw_rect(Rect2(rect.position.x - offset, rect.position.y - offset, rect.size.x + offset * 2.0, thickness), wall_color)
	draw_rect(Rect2(rect.position.x - offset, rect.end.y + offset - thickness, rect.size.x + offset * 2.0, thickness), wall_color)
	draw_rect(Rect2(rect.position.x - offset, rect.position.y - offset, thickness, rect.size.y + offset * 2.0), wall_color)
	draw_rect(Rect2(rect.end.x + offset - thickness, rect.position.y - offset, thickness, rect.size.y + offset * 2.0), wall_color)
	for x in range(int(rect.position.x), int(rect.end.x), 32):
		draw_line(Vector2(x, rect.position.y - offset + thickness), Vector2(x + 16, rect.position.y - offset), accent, 1.5)
		draw_line(Vector2(x, rect.end.y + offset - thickness), Vector2(x + 16, rect.end.y + offset), accent, 1.5)
	for y in range(int(rect.position.y), int(rect.end.y), 32):
		draw_line(Vector2(rect.position.x - offset + thickness, y), Vector2(rect.position.x - offset, y + 16), accent, 1.5)
		draw_line(Vector2(rect.end.x + offset - thickness, y), Vector2(rect.end.x + offset, y + 16), accent, 1.5)


func _panel_style(background: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	return style

