extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var room = load("res://scenes/Encounter.tscn").instantiate()
	root.add_child(room)
	room.set_physics_process(false)
	var archer = room.guards[1]
	room._tick_guard(archer, 2.1)
	var hp = room.player_hp
	room.player.position.x -= 100
	room._tick_guard(archer, 1.2)
	assert(room.player_hp == hp)
	room._tick_guard(archer, 3.3)
	room._tick_guard(archer, 1.2)
	assert(room.player_hp == hp - 7)
	room.player.position = room.guards[0].pos + Vector2(160, 0)
	room.strike.emit(room.burst_range, 35)
	assert(room.guards.size() == 1 and room.guards[0].ranged)
	room.state.resolve_pressure("Boss", "Burst", 180, "test")
	assert(room.won)
	room._reset_arena()
	assert(not room.won and room.guards.size() == 2 and room.enemy_hp == 180)
	room.player_hp = 1
	var melee = room.guards[0]
	melee.pos = room.player.position
	room._tick_guard(melee, 1)
	room._tick_guard(melee, 1)
	assert(room.defeat)
	room._reset_arena()
	assert(not room.defeat and room.player_hp == hp)
	var key := InputEventKey.new()
	key.physical_keycode = KEY_SPACE
	key.pressed = true
	assert(InputMap.event_is_action(key, "exit"))
	room._input(key)
	room._handle_combat_input()
	assert(room.state.player_stability == 90 and room.player_energy == 0)
	assert(room.recovery_remaining == 0)
	room._try_dash(Vector2.RIGHT)
	assert(room.state.player_stability == 90)
	var shot = room.guards[1]
	shot.wind = 0.01
	shot.target = room.player.position
	room._tick_guard(shot, 0.02)
	assert(room.player_hp == hp)
	assert(room.state.player_stability == 100 and room.evade_time > 0)
	assert(room._evaded() and room.state.player_stability == 100)
	var origin = room.player.position
	room._tick_player_action(0.18)
	assert(is_equal_approx(origin.distance_to(room.player.position), 150.0))
	room.since_dash = 0.5
	room._try_dash(Vector2.RIGHT)
	assert(room.state.player_stability == 85)
	room.since_dash = 0.5
	room._try_dash(Vector2.RIGHT)
	assert(room.state.player_stability == 65)
	room.since_dash = 1.5
	assert(room._dash_cost() == 10)
	room.state.player_stability = 4
	room._try_dash(Vector2.RIGHT)
	assert(room.state.player_stability == 1 and room.state.player_can_act)
	room.since_dash = 0.5
	room._try_dash(Vector2.RIGHT)
	assert(room.since_dash == 0.5)
	for sample in [[102, 6, 10], [103, 0, 0], [150, 0, 0], [151, 0, 0]]:
		room._reset_arena()
		room._start_next_attack(1)
		room.boss.position = room.player.position + Vector2(sample[0], 0)
		room._tick_player_action(room.action_duration)
		assert(room.player_energy == sample[1])
		assert(room.enemy_hp == 180 - sample[2])
		assert((room.impact_time > 0) == (sample[2] > 0))
		assert(room.state.boss_stability == 100 - sample[2])
	for distance in [103, 170, 171]:
		room._reset_arena()
		room.player_energy = 40
		room.boss.position = room.player.position + Vector2(distance, 0)
		room._request_skill("Burst", 40, 35, room.burst_range)
		room._tick_player_action(room.burst_windup)
		assert(room.player_energy == 0)
		assert(room.enemy_hp == (145 if distance <= 170 else 180))
	for attack in ["Heavy", "Heavy Followup", "Sweep"]:
		var radius := 210.0 if attack == "Sweep" else 170.0
		for sample in [[radius * 0.60, 0.0, true], [radius * 0.60 + 1, 0.0, false], [radius, 0.099, false], [radius, 0.10, false], [radius, 0.159, false], [radius, 0.16, true], [radius + 1, 0.07, false]]:
			room._reset_arena()
			room.boss.position = room.player.position - Vector2(sample[0], 0)
			room.sweep_direction = Vector2.RIGHT
			room.since_dash = sample[1]
			if attack == "Sweep":
				room._apply_boss_sweep()
			else:
				room._apply_boss_pressure(attack, 32, "test")
			assert((room.player_hp < hp) == sample[2])
			if sample[2]:
				var expected := (22.0 if attack == "Sweep" else 32.0) * (1.25 if sample[0] <= radius * 0.6 else 1.0)
				assert(room.player_hp == hp - expected and room.state.player_stability == 100 - expected)
			assert((room.state.player_stability < 100) == sample[2])
	room._reset_arena()
	room.sweep_direction = Vector2.RIGHT
	room.boss.position = room.player.position + Vector2(50, 0)
	room._apply_boss_sweep()
	assert(room.player_hp == hp)
	for mode in ["A", "B"]:
		room._reset_arena()
		room.spell_mode = mode
		room.boss_phase = "Telegraph"
		room.boss_attack = "Heavy"
		room.boss.position = room.player.position + Vector2(220, 0)
		var start = room.boss.position
		origin = room.player.position
		room.player_energy = 20
		room._request_skill("Spell", 20, 8, 520)
		assert(room.player.position == origin and room.player_energy == 0)
		assert(room.spell_reentry_remaining > 0)
		room._tick_boss(0.1)
		assert(room.boss.position.x < start.x)
	room._reset_arena()
	room.boss.position = room.player.position + Vector2(140, 0)
	room._try_dash(Vector2.UP)
	room._apply_boss_pressure("Heavy", 32, "test")
	assert(room.player_hp == hp and room.counter_left == 1.2)
	assert(is_equal_approx(room._combat_delta(0.08), 0.016))
	assert(is_equal_approx(room.counter_left, 1.12) and room.slow_left > 0)
	room.state.resolve_pressure("Boss", "Spell", 8, "test")
	assert(room.enemy_hp == 168 and room.state.boss_stability == 92)
	assert(room.counter_left == 0 and room.crit_left > 0)
	room.state.resolve_pressure("Boss", "Spell", 8, "test")
	assert(room.enemy_hp == 160)
	room._reset_arena()
	room._try_dash(Vector2.UP)
	assert(room._evaded())
	room._combat_delta(1.21)
	assert(room.counter_left == 0)
	room._reset_arena()
	assert(room.crit_left == 0 and room.slow_left == 0)
	room.boss.position = room.player.position + Vector2(320, 0)
	room.counter_left = 1.2
	room._start_counter()
	for i in 10:
		room._tick_player_action(0.016)
	assert(room.enemy_hp == 156 and room.player_energy == 0 and room.counter_left == 0)
	assert(room.player.position.distance_to(room.boss.position) <= 102)
	room._reset_arena()
	room.boss.position = room.player.position + Vector2(341, 0)
	room.counter_left = 1.2
	room._start_counter()
	assert(room.rush == 0)
	room.boss.position.x -= 1
	room.since_dash = 0.05
	var press := InputEventAction.new()
	press.action = "attack"
	press.pressed = true
	room._input(press)
	room._handle_combat_input()
	press.pressed = false
	assert(room.queued == "attack" and room.rush == 0)
	room.since_dash = 0.19
	room._handle_combat_input()
	assert(room.rush > 0)
	room._reset_arena()
	assert(room.rush == 0 and room.queued == "")
	for delay in [0.083, 0.10, 0.15, 0.17]:
		room._reset_arena()
		room.boss.position = room.player.position + Vector2(155, 0)
		room._try_dash(Vector2.LEFT)
		room.since_dash = delay
		room.player.position.x -= 100
		room._apply_boss_pressure("Heavy", 32, "test")
		assert((room.counter_left > 0) == (delay < 0.10))
		assert(room.player_hp == hp)
	room._reset_arena()
	room._try_dash(Vector2.LEFT)
	room.since_dash = 0.12
	assert(room._evaded() and room.counter_left == 0 and room.state.player_stability == 90)
	for inside in [true, false]:
		room._reset_arena()
		room.sweep_direction = Vector2.RIGHT
		room.boss.position = room.player.position - Vector2(180 if inside else -180, 0)
		room._try_dash(Vector2.DOWN)
		room.player.position = room.boss.position + Vector2(0, 170)
		room._apply_boss_sweep()
		assert((room.counter_left > 0) == inside)
		room._reset_arena()
		var guard = room.guards[1]
		guard.wind = 0.01
		guard.target = room.player.position + Vector2(0 if inside else 120, 0)
		room._try_dash(Vector2.LEFT)
		room.player.position.x -= 80
		room._tick_guard(guard, 0.02)
		assert((room.counter_left > 0) == inside)
	print("Encounter PASS")
	quit()
