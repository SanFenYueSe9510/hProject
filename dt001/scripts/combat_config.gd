class_name DTCombatConfig
extends RefCounted

const MAX_STABILITY := 100.0
const PLAYER_MAX_HP := 100.0
const STABLE_THRESHOLD := 36.0
const PRESSURED_THRESHOLD := 26.0
const PLAYER_RECOVERY_RATE := 8.0
const PLAYER_BREAK_RECOVERY := 0.90
const PLAYER_BREAK_CONTROL_LOSS := 0.45
const PLAYER_RESTART_STABILITY := 45.0

const BOSS_RECOVERY_RATE := 12.0
const BOSS_OPPORTUNITY_DURATION := 1.20
const BOSS_RESTART_STABILITY := 35.0
const BOSS_OPPORTUNITY_BONUS_RESTART := 20.0
const BOSS_HEAVY_PRESSURE := 32.0
const BOSS_FOLLOWUP_PRESSURE := 20.0
const BOSS_HEAVY_PRESSURE_SOFT := 25.0
const BOSS_FOLLOWUP_PRESSURE_SOFT := 15.0
const BOSS_SWEEP_PRESSURE := 22.0
const BOSS_SWEEP_WINDUP := 0.55
const BOSS_SWEEP_RANGE := 210.0
const BOSS_SWEEP_HALF_ANGLE := 60.0
const BOSS_ATTACK_RANGE := 170.0
const BOSS_IDLE_DURATION := 1.70
const BOSS_TELEGRAPH_DURATION := 0.75
const BOSS_FOLLOWUP_DELAY := 0.42
const BOSS_ACTIVE_DURATION := 0.12
const BOSS_RECOVERY_DURATION := 0.90
const BOSS_MOVE_SPEED := 120.0
const BOSS_LUNGE_SPEED := 150.0

const BASIC_INTERACTION_RANGE := 230.0
const SPELL_INTERACTION_RANGE := 520.0
const BURST_INTERACTION_RANGE := 260.0
const HIT_PROGRESS := 0.55
const NEUTRAL_RECOVERY := 0.10
const LATE_EXIT_RECOVERY := 0.18
const SKILL_RECOVERY := 0.22
const BURST_WINDUP := 0.28
const BURST_OPPORTUNITY_WINDUP := 0.12
const BURST_RECOVERY := 0.42
const SPELL_RETREAT_DISTANCE := 120.0
const SPELL_REENTRY_WINDOW := 1.60
const SPELL_TELEGRAPH_STRETCH := 0.35
const REENTRY_DASH_DURATION := 0.16
const REENTRY_DASH_SPEED := 900.0
const REENTRY_TARGET_RANGE := 200.0
const PROJECTILE_SPEED := 680.0
const PLAYER_SPEED := 235.0
const RETREAT_SPEED := 360.0
const ARENA_RECT := Rect2(120, 180, 1040, 440)

const EXPOSURE_MULTIPLIERS := {
	"Normal": 1.0,
	"High": 1.35,
	"Deep": 1.60,
}

const ATTACKS := {
	"A1": {
		"duration": 0.45,
		"free_exit": 0.25,
		"chain_at": 0.25,
		"threshold": -1.0,
		"late_exit": -1.0,
		"exposure": "Normal",
		"energy": 5,
		"pressure": 8.0,
		"role": "Opener",
	},
	"A2": {
		"duration": 0.50,
		"free_exit": 0.24,
		"chain_at": 0.24,
		"threshold": -1.0,
		"late_exit": -1.0,
		"exposure": "Normal",
		"energy": 7,
		"pressure": 10.0,
		"role": "Extender",
	},
	"A3": {
		"duration": 0.65,
		"free_exit": 0.30,
		"chain_at": 0.36,
		"threshold": 0.36,
		"late_exit": 0.52,
		"exposure": "High",
		"energy": 12,
		"pressure": 16.0,
		"role": "Extender + Setup",
	},
	"A4": {
		"duration": 0.80,
		"free_exit": 0.28,
		"chain_at": 0.34,
		"threshold": 0.34,
		"late_exit": 0.66,
		"exposure": "Deep",
		"energy": 18,
		"pressure": 26.0,
		"role": "Finisher",
	},
}

static func stability_label(value: float) -> String:
	if value <= 0.0:
		return "Break"
	if value < PRESSURED_THRESHOLD:
		return "Unstable"
	if value < STABLE_THRESHOLD:
		return "Pressured"
	return "Stable"


static func decision_context(player_stability: float, boss_stability: float) -> String:
	var player := stability_label(player_stability)
	var boss := stability_label(boss_stability)
	var labels := {
		"Stable|Stable": "Setup",
		"Stable|Pressured": "Pressure Advantage",
		"Stable|Unstable": "Aggression Window",
		"Pressured|Stable": "Recovery Bias",
		"Pressured|Pressured": "Contested",
		"Pressured|Unstable": "Conditional Commit",
		"Unstable|Stable": "Recovery Pressure",
		"Unstable|Pressured": "Defensive / Gamble",
		"Unstable|Unstable": "Break Race",
	}
	return labels.get(player + "|" + boss, "Re-entry / Break")
