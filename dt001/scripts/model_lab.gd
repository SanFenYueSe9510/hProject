extends Node2D

const F = preload("res://assets/fonts/MicrosoftYaHei.ttc")
const GOLD = Color("edc78d")
const MUTED = Color("98abc1")
var grid := false
var full := false
var light := false
var selected := 3
const atlas = preload("res://assets/hero_A_96.png")
var pos := Vector2(640,400)
var names := ["正面","右侧","背面","右前 · 备刀"]

func _ready():
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	var floor_art=preload("res://scripts/cloister.gd").new()
	floor_art.z_index=-1
	add_child(floor_art)

func _unhandled_key_input(e):
	if not e.pressed or e.echo:
		return
	match e.keycode:
		KEY_ESCAPE: get_tree().quit()
		KEY_SPACE: full=not full
		KEY_G: grid=not grid
		KEY_B: light=not light
		KEY_1,KEY_2,KEY_3,KEY_4: selected=e.keycode-KEY_1
	queue_redraw()

func _physics_process(delta):
	if full:
		var v:=Input.get_vector("move_left","move_right","move_up","move_down")
		if v!=Vector2.ZERO:
			pos=(pos+v*delta*180).clamp(Vector2(162,250),Vector2(1118,610))
			queue_redraw()

func label(at:Vector2,s:String,size:int,c:Color):
	draw_string(F,at,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)

func hero(x:float,y:float,i:int,z:float):
	var at:=Vector2(x-48*z,y-80*z)
	if grid:
		draw_rect(Rect2(at,Vector2.ONE*96*z),Color("668eaa"),false,1)
		draw_line(Vector2(x,y-70*z),Vector2(x,y+5*z),MUTED)
	draw_texture_rect_region(atlas,Rect2(at,Vector2.ONE*96*z),Rect2(i*96,0,96,96))

func _draw():
	draw_rect(Rect2(0,0,1280,82),Color("0c1422"))
	label(Vector2(52,49),"DT-005.1     /     长刀母版     ·     A",24,GOLD)
	label(Vector2(870,48),"96 × 96 px     /     站高约 60 px",18,MUTED)
	if full:
		hero(pos.x,pos.y,selected,1)
	else:
		draw_rect(Rect2(0,82,1280,402),Color("b6bbbe") if light else Color("131f31"))
		draw_rect(Rect2(0,484,1280,156),Color("040b1833"))
		for i in 4:
			var x:=184+304*i
			draw_line(Vector2(x-134,403),Vector2(x+134,403),Color("637389"))
			hero(x,402,i,4)
			label(Vector2(x-96,449),"%02d    %s"%[i+1,names[i]],18,Color("152335") if light else GOLD)
			hero(x,586,i,1)
		label(Vector2(26,124),"4×",18,MUTED)
		label(Vector2(26,540),"1×",18,GOLD)
	draw_rect(Rect2(0,640,1280,80),Color("0c1422"))
	label(Vector2(52,687),"空格  切换预览       1–4  选姿势       WASD  场内移位       G  锚点       B  切换底色       Esc  退出",18,MUTED)

