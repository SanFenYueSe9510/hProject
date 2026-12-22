extends Node2D
const HERO=preload("res://assets/hero61.png")
const FONT=preload("res://assets/fonts/MicrosoftYaHei.ttc")
const LABELS=["待机","奔跑","急停","拔刀"]
const OFF=[0,8,18,26]
const FRAMES=[8,10,8,14]
const DURATION=[12,3,4,3]
const CUT=[3,3,2,2,1,1,2,2,3,4,4,4,3,4]
const GOLD=Color("f0c58a")
var state=0
var frame=0
var sub=0
var clock=0.0
var x=270.0
var side=1
var paused=false
var slow=false
var auto=true
var full=false
var cycle=0
var queued=false
var travel=0.0
func _ready():
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	var room=preload("res://scripts/garden.gd").new()
	room.z_index=-1
	add_child(room)
func enter(s):
	state=s
	frame=0
	sub=0
func _input(e):
	if "--showcase" in OS.get_cmdline_user_args():return
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		manual_attack()
	if not (e is InputEventKey and e.pressed and not e.echo):return
	match e.keycode:
		KEY_ESCAPE:get_tree().quit()
		KEY_J:manual_attack()
		KEY_A,KEY_D:
			auto=false
			paused=false
		KEY_SPACE:paused=!paused
		KEY_S:slow=!slow
		KEY_TAB:full=!full
		KEY_LEFT,KEY_RIGHT:
			paused=true
			frame=posmod(frame+(1 if e.keycode==KEY_RIGHT else -1),FRAMES[state])
			sub=0
		KEY_1,KEY_2,KEY_3,KEY_4:
			auto=false
			paused=true
			enter(e.keycode-KEY_1)
		KEY_R:
			auto=true
			paused=false
			x=270
			side=1
			cycle=0
			queued=false
			enter(0)
	queue_redraw()
func manual_attack():
	auto=false
	paused=false
	if state!=3:enter(3)
	else:queued=true
	queue_redraw()
func _process(dt):
	clock+=minf(dt,0.1)*(15 if slow else 60)
	while clock>=1:
		clock-=1
		if not paused:advance()
	queue_redraw()
func advance():
	var axis=int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A))
	if auto:
		axis=1 if cycle>=75 and cycle<197 else 0
		if cycle==249 or cycle==329:enter(3)
		cycle+=1
		if cycle==430:
			x=270
			cycle=0
	if state!=3:
		if axis:
			side=axis
			if state!=1:enter(1)
		elif state==1:enter(2)
	# Each planted ankle travels 8 source pixels over three ticks.
	var dx=0.0
	if state==1 and sub==2:dx=8.0
	if state==2 and sub==3:dx=[3,2,1,1,1,0,0,0][frame]
	if state==3 and sub==CUT[frame]-1:dx=[0,0,0,4,3,1,0,0,0,0,0,0,0,0][frame]
	x=clampf(x+dx*side*1.5,225,1030)
	travel+=dx*side
	sub+=1
	if sub>=(CUT[frame] if state==3 else DURATION[state]):
		sub=0
		frame+=1
		if frame>=FRAMES[state]:
			frame=0
			if state>=2:
				enter(3 if queued else 0)
				queued=false
func label(p,t,size=18,c=Color("adbdce")):
	draw_string(FONT,p,t,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)
func hero(p,z):
	draw_set_transform(p,0,Vector2(z,0.20*z))
	draw_circle(Vector2.ZERO,15,Color("06091466"))
	draw_set_transform(p,0,Vector2(side*z,z))
	draw_texture_rect_region(HERO,Rect2(-50,-72,112,80),Rect2((OFF[state]+frame)*112,0,112,80))
	draw_set_transform(Vector2.ZERO)
func _draw():
	var ink=Color("0e1420")
	draw_rect(Rect2(0,0,1280,74),ink)
	label(Vector2(44,47),"DT 006.1     /     动作研究",23,GOLD)
	label(Vector2(790,46),("自动演示" if auto else "手动")+"     ·     "+("暂停" if paused else ("0.25 ×" if slow else "1 ×"))+"     /     "+LABELS[state]+"    %02d / %02d"%[frame+1,FRAMES[state]],19)
	if full:hero(Vector2(x,440),1.5)
	else:
		draw_rect(Rect2(0,74,1280,388),Color("202b38"))
		draw_line(Vector2(52,423),Vector2(1228,423),Color("526174"))
		for i in 15:
			var a=posmod(i*96-roundi(travel*5),1440)-70
			draw_line(Vector2(a,424),Vector2(a,432),Color("899eba"),2)
		hero(Vector2(610,423),5)
		for i in 4:
			label(Vector2(46,159+65*i),"%02d     "%[i+1]+LABELS[i],19,GOLD if state==i else Color("889baa"))
		label(Vector2(1060,128),"5×   /   原始像素",16)
		hero(Vector2(x,607),1.5)
	draw_rect(Rect2(0,646,1280,74),ink)
	label(Vector2(38,690),"A / D  移动     J / 左键  拔刀     1–4  定格     ← →  逐帧     空格  暂停     S  慢放     Tab  庭院     R  演示     Esc  退出",17)


