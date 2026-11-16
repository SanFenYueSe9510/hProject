extends SceneTree

const State = preload("res://scripts/combat_state.gd")
const Config = preload("res://scripts/combat_config.gd")

var checks := 0
var failures := 0


func _initialize() -> void:
	test_combo_pressure()
	test_exposure_pressure()
	test_boss_recovery_lock()
	test_boss_opportunity_and_recovery()
	test_player_break_recovery()
	if failures == 0:
		print("DT-001 RULE TESTS: PASS (", checks, " assertions)")
		quit(0)
	else:
		push_error("DT-001 RULE TESTS: FAIL (" + str(failures) + "/" + str(checks) + ")")
		quit(1)


func check(condition: bool, description: String) -> void:
	checks += 1
	if condition:
		print("PASS: ", description)
	else:
		failures += 1
		push_error("FAIL: " + description)


func near(a: float, b: float) -> bool:
	return absf(a - b) < 0.001


func test_combo_pressure() -> void:
	var state = State.new()
	for attack in ["A1", "A2", "A3", "A4"]:
		state.resolve_pressure("Boss", attack, Config.ATTACKS[attack].pressure, "Test")
	check(near(state.boss_stability, 40.0), "A1-A4 applies exactly 60 boss pressure")
	check(state.boss_opportunity_remaining <= 0.0, "One full combo does not automatically break boss")


func test_exposure_pressure() -> void:
	var state = State.new()
	state.debug_set_stability("Player", 60.0)
	state.set_exposure("Deep")
	state.resolve_pressure("Player", "Heavy", 25.0, "Committed")
	check(near(state.player_stability, 20.0), "Deep exposure turns 25 base pressure into 40")
	check(state.player_break_remaining <= 0.0, "Unstable player retains agency")
	state.reset()
	state.resolve_pressure("Player", "Heavy", 25.0, "Test")
	check(near(state.player_stability, 75.0), "Normal exposure preserves base pressure")


func test_boss_recovery_lock() -> void:
	var state = State.new()
	state.debug_set_stability("Boss", 40.0)
	state.boss_recovery_locked = true
	state.tick(1.0, false)
	check(near(state.boss_stability, 40.0), "Boss recovery is locked during pressure sequence")
	state.boss_recovery_locked = false
	state.tick(1.0, false)
	check(near(state.boss_stability, 52.0), "Boss recovery resumes at 12 per second after lock")


func test_boss_opportunity_and_recovery() -> void:
	var state = State.new()
	state.resolve_pressure("Boss", "Test", 100.0, "Test")
	check(state.boss_opportunity_remaining == 1.20, "Boss break creates 1.20 second opportunity")
	check(not state.boss_can_attack, "Boss cannot attack during opportunity")
	state.tick(0.60, false)
	check(near(state.boss_stability, 0.0), "Boss stability remains locked during opportunity")
	state.tick(0.60, false)
	check(near(state.boss_stability, 35.0), "Boss exits break at prototype restart value 35")
	check(state.boss_can_attack, "Boss agency restored after opportunity")
	state.tick(1.0, false)
	check(near(state.boss_stability, 47.0), "Boss naturally recovers after re-entry")


func test_player_break_recovery() -> void:
	var state = State.new()
	state.resolve_pressure("Player", "Test", 100.0, "Test")
	check(not state.player_can_move, "Player loses control during first break phase")
	state.tick(0.45, false)
	check(state.player_can_move, "Player can reposition during re-entry phase")
	check(not state.player_can_act, "Player cannot attack before full recovery")
	state.tick(0.45, false)
	check(near(state.player_stability, 45.0), "Player recovers at 45 stability")
	check(state.player_can_act and state.player_can_move, "Player agency restored after 0.90 seconds")
