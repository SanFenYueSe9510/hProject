extends "res://scripts/prototype_arena.gd"

const MAX_HP := 180.0
var enemy_hp := MAX_HP
var guards: Array[Dictionary] = []
var won := false

const DASH_TIME := 0.18
const DASH_RANGE := 150.0
const INVULNERABLE := 0.16
const PERFECT := 0.10
var boss_at_dash := Vector2.ZERO
var normal_time := 0.0
const INNER_RATIO := 0.60
const CLOSE_RANGE := Config.BOSS_ATTACK_RANGE * INNER_RATIO
const INNER_MULT := 1.25
var dash_chain := 0
var impact_time := 0.0
var impact_pos := Vector2.ZERO
var impact_heavy := false
var guard_hit := false
var paid := 0.0
var enemy_rate := 1.0
var queued := ""
var rush := 0.0
var origin := Vector2.ZERO
var trail := 0.0
var slow_left := 0.0
var counter_left := 0.0
var crit_left := 0.0
var crit_pos := Vector2.ZERO
var crit_damage := 0.0
var evade_time := 0.0
var dash_start := Vector2.ZERO
var refunded := false
var exhausted := false
var since_dash := 3.0
var dash_dir := Vector2.ZERO
var dash_requested := false

func _uses_dodge() -> bool:
	return true

func _spell_retreat_distance() -> float:
	return 0.0

func _input(event: InputEvent) -> void:
	if counter_left > 0 and rush <= 0 and not won and not defeat:
		for key in ["attack", "spell", "burst"]:
			if event.is_action_pressed(key):
				queued = key
	if event.is_action_pressed("exit") and not won and not defeat:
		dash_requested = true

func _handle_combat_input() -> void:
	if rush > 0:
		return
	if counter_left > 0:
		if queued != "":
			if since_dash >= DASH_TIME and hit_stop_remaining <= 0 and current_action == "" and state.player_can_act:
				var choice := queued
				queued = ""
				if choice == "attack":
					_start_counter()
				elif choice == "spell":
					_request_skill("Spell", 20, 8, Config.SPELL_INTERACTION_RANGE)
				else:
					_request_skill("Burst", 40, 35, burst_range)
			return
	else:
		queued = ""
	if hit_stop_remaining > 0 and dash_requested:
		return
	if dash_requested:
		dash_requested = false
		_try_dash(Input.get_vector("move_left", "move_right", "move_up", "move_down"))
	if since_dash >= DASH_TIME:
		super()

func _dash_cost() -> int:
	return 10 if since_dash >= 1.5 else mini(20, 10 + 5 * dash_chain)

func _can_player_recover() -> bool:
	return since_dash >= DASH_TIME and super()

func _try_dash(direction: Vector2) -> void:
	if since_dash < 0.45 or state.player_stability <= 1 or exhausted or not state.player_can_act:
		return
	if current_action != "" and not Config.ATTACKS.has(current_action):
		return
	if recovery_remaining > 0 or (current_action == "A4" and action_committed):
		return
	_end_action()
	state.set_exposure("Normal")
	state.boss_recovery_locked = false
	dash_dir = direction.normalized() if direction.length() > 0 else boss.position.direction_to(player.position)
	if dash_dir == Vector2.ZERO:
		dash_dir = Vector2.LEFT
	var cost := _dash_cost()
	paid = minf(cost, state.player_stability - 1)
	dash_chain = 1 if since_dash >= 1.5 else mini(2, dash_chain + 1)
	state.player_stability = maxf(1, state.player_stability - cost)
	exhausted = state.player_stability <= 1
	refunded = false
	state.changed.emit()
	since_dash = 0
	dash_start = player.position
	boss_at_dash = boss.position
	_play_tone(720, 0.06)

func _counter_point() -> Vector2:
	return boss.position

func _start_counter() -> void:
	if player.position.distance_to(boss.position) > 340:
		_show_banner("追击距离不足 · 靠近或用 K")
		return
	origin = player.position
	rush = 0.14
	spell_reentry_remaining = 0
	_play_tone(580, 0.10)

func _tick_player_action(delta: float) -> void:
	if rush > 0:
		var target := boss.position + boss.position.direction_to(player.position) * 84
		player.position = player.position.move_toward(target, delta * 2100)
		rush = maxf(0, rush - delta)
		trail = 0.16
		if rush == 0 and player.position.distance_to(boss.position) <= basic_range:
			state.resolve_pressure("Boss", "Counter", 16, "闪避追击")
			boss.flash_remaining = 0.18
			hit_stop_remaining = 0.09
			camera_shake = 0.23
			_play_tone(155, 0.15)
			if Input.is_action_pressed("attack") and hold_to_combo and not won:
				_start_next_attack(1)
		return
	if since_dash < DASH_TIME and state.player_can_act:
		var step := minf(delta, DASH_TIME - since_dash)
		var bounds := Config.ARENA_RECT.grow(-24)
		player.position = (player.position + dash_dir * DASH_RANGE * step / DASH_TIME).clamp(bounds.position, bounds.end)
	else:
		super(delta)

func _update_facing() -> void:
	if rush > 0:
		player.facing = player.position.direction_to(boss.position)
		return
	if since_dash >= DASH_TIME:
		super()
	else:
		player.facing = dash_dir
		boss.facing = boss.position.direction_to(player.position)

func _evaded() -> bool:
	if since_dash >= INVULNERABLE - 0.000001:
		return false
	if since_dash >= PERFECT - 0.000001:
		if not refunded:
			normal_time = 0.35
		return true
	if not refunded:
		state.player_stability = minf(Config.MAX_STABILITY, state.player_stability + paid)
		refunded = true
		evade_time = 0.52
		slow_left = 0.30
		counter_left = 1.2
		hit_stop_remaining = 0.08
		player.flash_remaining = 0.14
		exhausted = false
		buffered_attack = false
		_play_tone(980, 0.09)
		state.changed.emit()
	return true

# Reward leaving a threatened area, without overriding an actual inner hit.
func _check_departure(radius: float, sweep: bool) -> void:
	if since_dash >= PERFECT or refunded:
		return
	var start := dash_start - boss_at_dash
	var now := player.position - boss.position
	var half := deg_to_rad(Config.BOSS_SWEEP_HALF_ANGLE)
	if start.length() > radius or (sweep and absf(sweep_direction.angle_to(start)) > half):
		return
	if now.length() > radius or (sweep and absf(sweep_direction.angle_to(now)) > half):
		_evaded()

func _apply_boss_pressure(action: String, pressure: float, label: String) -> void:
	_check_departure(Config.BOSS_ATTACK_RANGE, false)
	super(action, pressure, label)

func _apply_boss_sweep() -> void:
	_check_departure(Config.BOSS_SWEEP_RANGE, true)
	super()

func _take_boss_hit(action: String, pressure: float, radius: float) -> bool:
	if player.position.distance_to(boss.position) <= radius * INNER_RATIO:
		pressure *= INNER_MULT
	elif _evaded():
		return false
	return super(action, pressure, radius)

func _basic_miss() -> String:
	if guard_hit:
		return "命中护卫"
	if player.position.distance_to(boss.position) > basic_range:
		return "落空 · 注意朝向与距离"
	return "首领失稳 · 蓄力结算"

func _basic_rewards(data: Dictionary) -> void:
	action_pressure = roundf(float(data.pressure) * INNER_MULT)
	player_energy = mini(100, player_energy + roundi(float(data.energy) * INNER_MULT))

func _on_break_started(actor: String) -> void:
	if actor == "Player":
		rush = 0
		queued = ""
	super(actor)

func _draw_floor() -> void:
	pass

func _ready() -> void:
	var floor_art = preload("res://scripts/garden.gd").new() if has_method("paint_enemy") else preload("res://scripts/cloister.gd").new()
	floor_art.z_index = -2
	add_child(floor_art)
	basic_range = CLOSE_RANGE
	burst_range = Config.BOSS_ATTACK_RANGE
	return_range = 100.0
	super()
	player.illustration = true
	boss.illustration = true
	strike.connect(_cleave)

func room_title() -> String:
	if won:
		return "弃圣长廊 /   胜利！按 R 再战"
	return "弃圣长廊 /   击败首领     HP %d / %d    ·    护卫 %d" % [enemy_hp, MAX_HP, guards.size()]

func _reset_arena() -> void:
	super()
	won = false
	normal_time = 0
	enemy_rate = 1.0
	queued = ""
	rush = 0
	trail = 0
	impact_time = 0
	evade_time = 0
	slow_left = 0
	counter_left = 0
	crit_left = 0
	guard_hit = false
	feedback_remaining = 0
	dash_chain = 0
	refunded = false
	exhausted = false
	since_dash = 3
	dash_requested = false
	enemy_hp = MAX_HP
	guards = [
		{pos = Vector2(250, 490), ranged = false, hp = 34.0, delay = 0.6, wind = 0.0},
		{pos = Vector2(1000, 290), ranged = true, hp = 26.0, delay = 2.0, wind = 0.0}
	]
	_show_banner("外圈看白光按空格 · 完美闪避后按 攻击追击")

func _load_test(_number: int) -> void:
	pass # Number presets belong to the original lab.

func _cleave(radius: float, power: float) -> void:
	guard_hit = false
	for guard in guards.duplicate():
		if _within(guard.pos, radius):
			guard_hit = true
			_impact(guard.pos, current_action == "Burst")
			guard.hp -= power
			_play_tone(530, 0.05)
			if guard.hp <= 0:
				guards.erase(guard)

func _impact(at: Vector2, heavy: bool) -> void:
	impact_time = 0.16
	impact_pos = at
	impact_heavy = heavy

func _on_pressure_resolved(entry: Dictionary) -> void:
	super(entry)
	if entry.actor == "Boss":
		_impact(boss.position, entry.action in ["Burst", "A4"])
		var damage := float(entry.effective_pressure)
		if counter_left > 0:
			counter_left = 0
			damage *= 1.5
			crit_damage = damage
			crit_pos = boss.position
			crit_left = 0.48
			impact_heavy = true
			_play_tone(245, 0.12)
		enemy_hp = maxf(0, enemy_hp - damage)
		won = enemy_hp <= 0

func _tick_boss(delta: float) -> void:
	if not won:
		super(delta * enemy_rate)

func _combat_delta(delta: float) -> float:
	var slowed := minf(delta, slow_left)
	slow_left -= slowed
	counter_left = maxf(0, counter_left - delta)
	return delta - slowed * 0.8

func _physics_process(delta: float) -> void:
	normal_time = maxf(0, normal_time - delta)
	crit_left = maxf(0, crit_left - delta)
	trail = maxf(0, trail - delta)
	if not won and not defeat and hit_stop_remaining <= 0:
		enemy_rate = _combat_delta(delta) / delta
	impact_time = maxf(0, impact_time - delta)
	evade_time = maxf(0, evade_time - delta)
	if won:
		_handle_global_input()
		hud_script.queue_redraw()
		queue_redraw()
		return
	var frozen := hit_stop_remaining > 0
	if not frozen and not defeat:
		since_dash += delta
		if state.player_stability >= _dash_cost():
			exhausted = false
	super(delta)
	if won:
		_show_banner("胜利 · 首领已倒下，按 R 再战")
		_play_tone(880, 0.3)
		return
	if frozen or defeat or hit_stop_remaining > 0:
		return
	for guard in guards:
		_tick_guard(guard, delta * enemy_rate)
		if defeat:
			break

func _tick_guard(g: Dictionary, delta: float) -> void:
	var radius := 76.0 if g.ranged else 94.0
	if g.wind > 0:
		g.wind = maxf(0, g.wind - delta)
		if g.wind > 0:
			return
		g.delay = 3.2 if g.ranged else 2.1
		if player.position.distance_to(g.target) > radius:
			if since_dash < PERFECT and dash_start.distance_to(g.target) <= radius:
				_evaded()
			return
		if not _evaded():
			var power := 7.0 if g.ranged else 9.0
			var damage := power * float(Config.EXPOSURE_MULTIPLIERS[state.player_exposure])
			state.resolve_pressure("Player", "Volley" if g.ranged else "Slash", power, _commitment_label())
			player_hp = maxf(0, player_hp - damage)
			player.flash_remaining = 0.15
			_play_tone(130, 0.1)
			if player_hp <= 0:
				_end_action()
				defeat = true
				_show_banner("战败 · 按 R 重新挑战")
		return
	g.delay -= delta
	if not g.ranged and player.position.distance_to(g.pos) > 70:
		g.pos = g.pos.move_toward(player.position, 105 * delta)
	elif g.delay <= 0:
		g.target = player.position if g.ranged else g.pos
		g.wind = 1.1 if g.ranged else 0.65

func _flash_at(pos: Vector2) -> void:
	draw_arc(pos, 42, 0, TAU, 48, Color("fff9cb"), 4, true)
	for i in 4:
		var ray := Vector2.from_angle(PI * 0.25 + i * PI * 0.5)
		draw_line(pos + ray * 32, pos + ray * 57, Color.WHITE, 3, true)

func _draw() -> void:
	super()
	var ready_now: bool = state.player_can_act and not exhausted and state.player_stability > 1 and since_dash >= 0.45
	var tint := Color("64e4d1") if ready_now else Color("8f9baa")
	var distance := player.position.distance_to(boss.position)
	var band := "内圈 · 普攻蓄能" if distance <= basic_range else ("外圈 · 蓄力可达" if distance <= Config.BOSS_ATTACK_RANGE else "远距")
	if not has_method("paint_enemy"):
		draw_string(font, Vector2(335, 136), "空格闪避  稳定 −%d      距离 %d   %s" % [_dash_cost(), ceili(distance), band], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, tint)
	if boss_phase not in ["Telegraph", "Active", "Followup"]:
		draw_arc(boss.position, burst_range, 0, TAU, 96, Color("ffce7555"), 1.5, true)
	if since_dash < DASH_TIME and state.player_can_act:
		for i in range(1, 5):
			var ghost := player.position.lerp(dash_start, i * 0.20)
			draw_circle(ghost, 21 - i, Color(0.3, 1, 0.92, (5 - i) * 0.075))
		draw_arc(player.position, 35, 0, TAU, 48, Color("64e4d1"), 3)
	if boss_phase in ["Telegraph", "Active", "Followup"]:
		var sweep := boss_attack == "Sweep" and boss_phase != "Followup"
		var radius := Config.BOSS_SWEEP_RANGE if sweep else Config.BOSS_ATTACK_RANGE
		var center := sweep_direction.angle() if sweep else 0.0
		var half := deg_to_rad(Config.BOSS_SWEEP_HALF_ANGLE) if sweep else PI
		var core := PackedVector2Array([boss.position])
		for i in 65:
			core.append(boss.position + Vector2.from_angle(center - half + 2 * half * i / 64.0) * radius * INNER_RATIO)
		if sweep:
			draw_colored_polygon(core, Color("ef39404d"))
		else:
			draw_circle(boss.position, radius * INNER_RATIO, Color("ef39404d"))
		draw_arc(boss.position, radius * INNER_RATIO, center - half, center + half, 64, Color("ff665d"), 3, true)
		draw_arc(boss.position, radius, center - half, center + half, 64, Color("ffde98"), 2, true)
	draw_arc(boss.position, CLOSE_RANGE, 0, TAU, 80, Color("6ffff0") if distance <= basic_range else Color("64e4d188"), 2.5, true)
	if not won and not defeat:
		var frame := get_physics_process_delta_time() * enemy_rate
		var warn := boss_phase == "Telegraph" and _boss_windup() - boss_phase_elapsed + frame <= PERFECT + 0.000001
		warn = warn or (boss_phase == "Followup" and Config.BOSS_FOLLOWUP_DELAY - boss_phase_elapsed <= PERFECT + 0.000001)
		if warn or (boss_phase == "Active" and not boss_hit_done):
			_flash_at(boss.position)
		for guard in guards:
			if guard.wind > 0 and guard.wind <= PERFECT + 0.000001:
				_flash_at(guard.pos)
	if normal_time > 0 and evade_time <= 0:
		draw_string(font, player.position + Vector2(-36, -63), "普通闪避", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("87d4ff"))
	if trail > 0:
		draw_line(origin, player.position, Color(1, 0.64, 0.2, trail * 2), 15, true)
		draw_line(origin, player.position, Color(1, 0.97, 0.72, trail * 6), 4, true)
	if slow_left > 0:
		draw_rect(Config.ARENA_RECT, Color(0.04, 0.03, 0.15, slow_left * 0.8))
		draw_arc(player.position, 35 + (0.30 - slow_left) * 440, 0, TAU, 64, Color(1, 0.9, 0.6, slow_left * 3), 4)
	if counter_left > 0 and not defeat and not won:
		draw_string(font, _counter_point() + Vector2(-60, -78), "◆ 攻击追击" if player.position.distance_to(_counter_point()) <= 340 else "靠近追击", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("ffdf75"))
		draw_arc(player.position, 43, -PI/2, TAU * counter_left / 1.2 - PI/2, 48, Color("ffdc80"), 4, true)
		draw_string(font, Vector2(824, 136), "反击  ×1.5   %.1fs" % (ceilf(counter_left * 10) / 10), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("ffdc80"))
	if crit_left > 0:
		var alpha := minf(1, crit_left * 4)
		draw_string(font, crit_pos + Vector2(-65, -108 + 60 * crit_left), "暴击  %s" % str(crit_damage), HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(1, 0.42, 0.28, alpha))
	if evade_time > 0:
		draw_string(font, player.position + Vector2(-62, -95 + 40 * evade_time), "完美闪避 · 全额返还", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("82ffed"))
	if impact_time > 0:
		var progress := 1.0 - impact_time / 0.16
		var reach := 83.0 if impact_heavy else 54.0
		var spark := Color("ffb44c") if impact_heavy else Color("ffedac")
		spark.a = 1.0 - progress
		for i in 10:
			var ray := Vector2.from_angle(i * TAU / 10 + 0.25) * reach * (1.0 if i % 2 else 0.76)
			draw_line(impact_pos + ray * (0.24 + progress * 0.6), impact_pos + ray * (0.7 + progress * 0.4), spark, 3.5 if impact_heavy else 2.0, true)
	for g in guards:
		var color := Color("cf97ff") if g.ranged else Color("ffae61")
		if g.wind > 0 and not won and not defeat:
			var radius := 76.0 if g.ranged else 94.0
			draw_line(g.pos, g.target, color, 1.5)
			draw_circle(g.target, radius, Color(color, 0.14))
			draw_arc(g.target, radius, 0, TAU, 64, color, 2)
			draw_arc(g.target, radius * g.wind / (1.1 if g.ranged else 0.65), 0, TAU, 64, color, 3)
		if has_method("paint_enemy"):
			call("paint_enemy",self,g.pos,2 if g.ranged else 1,g.pos.direction_to(player.position),1.0 if g.wind>0 else 0.0,impact_time>0.09 and impact_pos.distance_to(g.pos)<16)
		else:
			preload("res://scripts/knight.gd").paint(self,g.pos,3 if g.ranged else 2,g.pos.direction_to(player.position),elapsed,0.0,false,false)
		draw_rect(Rect2(g.pos + Vector2(-21,-62 if has_method("paint_enemy") else -32), Vector2(42 * g.hp / (26 if g.ranged else 34), 4)), color)
