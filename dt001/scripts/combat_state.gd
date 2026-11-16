class_name DTCombatState
extends RefCounted

signal changed
signal pressure_resolved(entry: Dictionary)
signal break_started(actor: String)
signal recovery_completed(actor: String)

var player_stability := DTCombatConfig.MAX_STABILITY
var boss_stability := DTCombatConfig.MAX_STABILITY
var player_exposure := "Normal"
var boss_recovery_locked := false
var player_break_remaining := 0.0
var boss_opportunity_remaining := 0.0
var player_can_act := true
var player_can_move := true
var boss_can_attack := true
var boss_restart_stability := DTCombatConfig.BOSS_RESTART_STABILITY


func reset() -> void:
	player_stability = DTCombatConfig.MAX_STABILITY
	boss_stability = DTCombatConfig.MAX_STABILITY
	player_exposure = "Normal"
	boss_recovery_locked = false
	player_break_remaining = 0.0
	boss_opportunity_remaining = 0.0
	player_can_act = true
	player_can_move = true
	boss_can_attack = true
	boss_restart_stability = DTCombatConfig.BOSS_RESTART_STABILITY
	changed.emit()


func tick(delta: float, allow_player_recovery: bool) -> void:
	if player_break_remaining > 0.0:
		player_break_remaining = maxf(0.0, player_break_remaining - delta)
		player_can_act = false
		player_can_move = player_break_remaining <= DTCombatConfig.PLAYER_BREAK_RECOVERY - DTCombatConfig.PLAYER_BREAK_CONTROL_LOSS
		if player_break_remaining <= 0.0:
			player_stability = DTCombatConfig.PLAYER_RESTART_STABILITY
			player_can_act = true
			player_can_move = true
			recovery_completed.emit("Player")
	elif allow_player_recovery:
		player_stability = minf(DTCombatConfig.MAX_STABILITY, player_stability + DTCombatConfig.PLAYER_RECOVERY_RATE * delta)

	if boss_opportunity_remaining > 0.0:
		boss_opportunity_remaining = maxf(0.0, boss_opportunity_remaining - delta)
		boss_can_attack = false
		if boss_opportunity_remaining <= 0.0:
			boss_stability = boss_restart_stability
			boss_can_attack = true
			recovery_completed.emit("Boss")
	elif boss_stability > 0.0 and not boss_recovery_locked:
		boss_stability = minf(DTCombatConfig.MAX_STABILITY, boss_stability + DTCombatConfig.BOSS_RECOVERY_RATE * delta)
	changed.emit()


func set_exposure(value: String) -> void:
	player_exposure = value
	changed.emit()


func resolve_pressure(target: String, action: String, base_pressure: float, commitment: String) -> void:
	var exposure := player_exposure if target == "Player" else "Normal"
	var multiplier: float = DTCombatConfig.EXPOSURE_MULTIPLIERS[exposure]
	var effective := snappedf(base_pressure * multiplier, 0.01)
	var before := player_stability if target == "Player" else boss_stability
	var after := maxf(0.0, before - effective)
	if target == "Player":
		player_stability = after
	else:
		boss_stability = after
	var break_triggered := after <= 0.0 and before > 0.0
	var opportunity_created := false
	if break_triggered and target == "Player":
		player_break_remaining = DTCombatConfig.PLAYER_BREAK_RECOVERY
		player_can_act = false
		player_can_move = false
		player_exposure = "Normal"
	elif break_triggered:
		boss_opportunity_remaining = DTCombatConfig.BOSS_OPPORTUNITY_DURATION
		boss_can_attack = false
		boss_restart_stability = DTCombatConfig.BOSS_RESTART_STABILITY
		opportunity_created = true
	var entry := {
		"timestamp": Time.get_ticks_msec() / 1000.0,
		"actor": target,
		"action": action,
		"commitment": commitment,
		"exposure": exposure,
		"base_pressure": base_pressure,
		"effective_pressure": effective,
		"stability_before": before,
		"stability_after": after,
		"result_state": DTCombatConfig.stability_label(after),
		"break_triggered": break_triggered,
		"opportunity_created": opportunity_created,
	}
	pressure_resolved.emit(entry)
	changed.emit()
	if break_triggered:
		break_started.emit(target)


func debug_set_stability(target: String, value: float) -> void:
	if target == "Player":
		player_stability = clampf(value, 0.0, DTCombatConfig.MAX_STABILITY)
	else:
		boss_stability = clampf(value, 0.0, DTCombatConfig.MAX_STABILITY)
	changed.emit()
