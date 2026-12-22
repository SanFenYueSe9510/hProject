class_name DTCombatActor
extends Node2D

var illustration := false
var is_player := true
var exposure := "Normal"
var stability_label := "Stable"
var action := ""
var action_progress := 0.0
var action_duration := 1.0
var facing := Vector2.RIGHT
var flash_remaining := 0.0
var hit_pulse := 0.0
var commit_pop := 0.0
var draw_offset := Vector2.ZERO


func _process(delta: float) -> void:
	flash_remaining = maxf(0.0, flash_remaining - delta)
	hit_pulse = maxf(0.0, hit_pulse - delta)
	commit_pop = maxf(0.0, commit_pop - delta)
	queue_redraw()


func _draw() -> void:
	if illustration and get_parent().has_method("paint_enemy"):
		if not is_player:
			var room=get_parent()
			room.paint_enemy(self,draw_offset,0,facing,room.boss_phase_elapsed/room._boss_windup() if room.boss_phase=="Telegraph" else 0.0,flash_remaining>0)
		return
	if illustration:
		if is_player:
			var room = get_parent()
			var move := action
			var t := action_progress / maxf(action_duration,0.01)
			if room.has_method("_direction") and move=="Burst":
				t = minf(1.0,action_progress*0.55/room.burst_windup)
			if room.state.player_break_remaining > 0:
				move = "Break"
			elif room.has_method("_direction") and room.thrust>0:
				move="Rush"
			elif room.rush > 0:
				move = "Rush"
			elif room.since_dash < room.DASH_TIME:
				move = "Dash"
			elif flash_remaining > 0.07:
				move = "Hurt"
			elif move=="" and room.has_method("_direction"):
				move="Charge" if room.held else ("Stride" if room._move_input()!=Vector2.ZERO else "Sheath")
			elif move == "" and Input.get_vector("move_left","move_right","move_up","move_down").length() > 0.1:
				move = "Walk"
			preload("res://scripts/swordsman.gd").pose(self,draw_offset,facing,move,t,room.elapsed)
			return
		var swing := 0.0
		if is_player and action != "":
			swing = clampf(action_progress / maxf(action_duration,0.01),0,1)
		elif not is_player and get_parent().boss_phase == "Telegraph":
			swing = get_parent().boss_phase_elapsed / get_parent()._boss_windup()
		preload("res://scripts/knight.gd").paint(self,draw_offset,0 if is_player else 1,facing,get_parent().elapsed,swing,flash_remaining > 0,stability_label == "Break")
		return
	draw_set_transform(draw_offset)
	var base_color := Color("5bc0eb") if is_player else Color("da655f")
	if is_player and exposure == "High":
		base_color = base_color.lerp(Color("ffc857"), 0.38)
	elif is_player and exposure == "Deep":
		base_color = base_color.lerp(Color("ff6b5f"), 0.55)
	if stability_label == "Unstable" or stability_label == "Pressured":
		base_color = base_color.lerp(Color("f3d46a"), 0.42)
	if stability_label == "Break":
		base_color = Color("f7f1df")
	if flash_remaining > 0.0:
		base_color = base_color.lerp(Color.WHITE, 0.8)
	var radius := 22.0 if is_player else 35.0
	if hit_pulse > 0.0:
		radius += 5.0 * hit_pulse / 0.18
	if commit_pop > 0.0:
		radius += 8.0 * commit_pop / 0.22
	if not is_player:
		draw_arc(Vector2.ZERO, DTCombatConfig.BOSS_ATTACK_RANGE, 0.0, TAU, 96, Color(0.85, 0.40, 0.37, 0.09), 1.0, true)
	draw_circle(Vector2(4, 9), radius + 3.0, Color(0.0, 0.0, 0.0, 0.35))
	draw_circle(Vector2.ZERO, radius, base_color.darkened(0.32))
	var outline := Color("ecf4ff") if is_player else Color("ffc2a8")
	if exposure == "High":
		outline = Color("ffc857")
	elif exposure == "Deep":
		outline = Color("ff6b5f")
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 64, outline, 3.0 if exposure == "Normal" else 5.0, true)
	var direction := facing.normalized() if facing.length() > 0.1 else Vector2.RIGHT
	var side := direction.orthogonal()
	var weapon_length := 48.0 if is_player else 30.0
	if action != "" and is_player:
		var progress := clampf(action_progress / action_duration, 0.0, 1.0)
		var swing := sin(progress * PI)
		var step := action.to_int()
		var sweep_start := direction.angle() - 1.65
		var sweep_end := direction.angle() + 1.05
		if step % 2 == 0:
			sweep_start = direction.angle() + 1.65
			sweep_end = direction.angle() - 1.05
		var blade_direction := Vector2.from_angle(lerpf(sweep_start, sweep_end, progress))
		weapon_length = 58.0 + 28.0 * swing
		draw_line(blade_direction * 14.0, blade_direction * weapon_length, outline, 8.0, true)
		if progress > 0.30 and progress < 0.80:
			var arc_color := Color("fff0bd") if step < 4 else Color("ff907c")
			draw_arc(Vector2.ZERO, weapon_length, minf(sweep_start, blade_direction.angle()), maxf(sweep_start, blade_direction.angle()), 24, Color(arc_color, 0.75), 8.0 if step == 4 else 5.0, true)
			draw_arc(Vector2.ZERO, weapon_length - 12.0, minf(sweep_start, blade_direction.angle()), maxf(sweep_start, blade_direction.angle()), 24, Color(arc_color, 0.25), 10.0, true)
	else:
		draw_line(direction * 14.0, direction * weapon_length, outline, 4.0, true)
	if stability_label == "Unstable" or stability_label == "Pressured":
		draw_arc(Vector2.ZERO, radius + 9.0, -PI * 0.8, PI * 0.2, 32, Color(1.0, 0.76, 0.35, 0.65), 2.0, true)
	if stability_label == "Break":
		draw_arc(Vector2.ZERO, radius + 20.0, 0.0, TAU, 64, Color("fff0a6"), 4.0, true)
