extends "res://scripts/arts.gd"
const FOES=preload("res://assets/foes.png")
var hero
var preview=false
var sequence=0
func _ready():
	super()
	hero=preload("res://scripts/court_hero.gd").new()
	player.add_child(hero)
	player.z_index=3
	preview="--demo" in OS.get_cmdline_user_args()
	if preview:
		mode="keys"
		binds.keys=[KEY_J,KEY_K,KEY_SPACE,KEY_TAB]
		assist=true
	_show_banner("遗忘庭院")
func room_title()->String:
	return "遗忘庭院   /   "+("胜利 · R 再战" if won else ARTS[style]+"    首领 %d    护卫 %d"%[enemy_hp,guards.size()])
func _draw_walls():pass
func _impact(at:Vector2,heavy:bool)->void:
	super(at,heavy)
	if hero:hero.play_sound(2,0.76 if heavy else 1.0)
func _start_next_attack(forced_step:int=0)->void:
	super(forced_step)
	if hero and combo_step>0:hero.play_sound(1,[1,1.17,1.27,0.9,0.7][combo_step])
func paint_enemy(canvas,p,kind,face,wind,flash):
	var r=[Rect2(0,0,870,716),Rect2(875,180,570,536),Rect2(1500,0,652,716)][kind]
	var z=[0.17,0.132,0.121][kind]
	var origin=[Vector2(459,685),Vector2(320,507),Vector2(348,684)][kind]
	var side=1 if face.x<=0 else -1
	var foot=p+Vector2(0,26 if kind==0 else 17)
	canvas.draw_set_transform(foot,0,Vector2(1,0.24))
	canvas.draw_circle(Vector2.ZERO,47 if kind==0 else 28,Color("08070aba"))
	canvas.draw_set_transform(foot,side*wind*0.13,Vector2(side*z,z*(1+0.017*sin(elapsed*4+kind)-wind*0.08)))
	var tint=Color(2.8,2.4,2.1) if flash else Color(1.18+wind*0.55,1.1,1.06)
	canvas.draw_texture_rect_region(FOES,Rect2(-origin,r.size),r,tint)
	canvas.draw_set_transform(Vector2.ZERO)
func key(code,down):
	var e=InputEventKey.new()
	e.keycode=code
	e.pressed=down
	_input(e)
func _physics_process(dt:float)->void:
	if preview:
		sequence+=1
		var f=sequence
		if f==25:Input.action_press("move_right")
		if f==50:Input.action_release("move_right")
		if f in [74,91,109,129,210,320]:key(KEY_J,true)
		if f in [77,94,112,132,269,324]:key(KEY_J,false)
		if f in [158,302]:key(KEY_SPACE,true)
		if f in [160,304]:key(KEY_SPACE,false)
	super(dt)
