extends "res://scripts/impact_lab.gd"
var body
var arena
var side=1
var angle=0.0
var idle_time=2.0
var foot=Vector2(0,75)
func _ready():
	body=get_parent()
	arena=body.get_parent()
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	extended=false
	make_audio()
func _unhandled_input(_e):pass
func _unhandled_key_input(_e):pass
func _process(dt):
	if body.action!="":idle_time=0
	else:
		if idle_time<0.66 and idle_time+dt>=0.66:play_sound(3,0.85)
		idle_time+=dt
	var dir=body.facing
	if abs(dir.x)>0.04:side=sign(dir.x)
	angle=atan2(dir.y,abs(dir.x))
	scale=Vector2(side*0.35,0.35)
	position=body.draw_offset
	modulate=Color(2.2,1.3,1.3) if body.flash_remaining>0.04 else Color.WHITE
	queue_redraw()
func blade_fan(k,d,hand,fade):
	var pivot=Vector2(0,-126)
	var offset=smoothstep(-float(START[k]),2.0,float(d))*26-12
	draw_set_transform(foot+Vector2(offset,0)*0.82+(pivot-pivot.rotated(angle))*0.82,angle,Vector2.ONE*0.82)
	super(k,d,hand,fade)
func _draw():
	var t=arena.elapsed
	if arena.state.player_break_remaining>0 or arena.defeat:
		pose(14,foot,0.82)
	elif arena.since_dash<arena.DASH_TIME or arena.rush>0 or arena.thrust>0:
		pose(15,foot,0.82)
	elif body.action.begins_with("A") or body.action=="Burst":
		stage=3 if body.action=="Burst" else clampi(int(body.action.substr(1))-1,0,3)
		var f=clampf(body.action_progress/maxf(0.01,body.action_duration),0,1)
		var split=0.5 if body.action!="Burst" else 0.55
		age=roundi(START[stage]*f/split) if f<split else START[stage]+1+roundi((LENGTH[stage]-START[stage]-2)*(f-split)/(1-split))
		fighter(foot)
	elif arena.held or body.action!="":
		pose(3 if arena.charging>0.42 else 2,foot,0.82)
	elif arena._move_input()!=Vector2.ZERO:
		pose(4+int(t*12)%4,foot,0.82)
	elif idle_time<0.85:
		render_at(foot,0.82,4,clampi(int(idle_time*60)-21,0,35))
	else:
		var i=int(t*2)%2
		pose(i,foot,0.82)
		draw_set_transform(foot,0,Vector2.ONE*0.82)
		var start=Vector2(-54,-123)
		var end=Vector2(-169,-98)
		draw_line(start,end,Color("140e19"),15)
		draw_line(start,end,Color("343041"),9)
		draw_line(start-Vector2(0,4),end-Vector2(0,4),Color("9f92a5"),2)
		draw_line(end,end+Vector2(-7,1),Color("eeb475"),12)
		draw_line(Vector2(56,-172),Vector2(91,-184),Color("241527"),13)
		draw_circle(Vector2(91,-184),5,Color("d39959"))
		draw_set_transform(Vector2.ZERO)

func play_sound(kind,pitch=1.0):
	if DisplayServer.get_name()!="headless":
		super(kind,pitch)
