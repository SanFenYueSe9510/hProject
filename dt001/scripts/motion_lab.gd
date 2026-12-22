extends Node2D
const SHEET=preload("res://assets/motion.png")
const FONT=preload("res://assets/fonts/MicrosoftYaHei.ttc")
const TITLES=["待机","奔跑","拔刀出击","接续下切","低身闪避","收刀"]
const X=[181,497,794,1088,169,472,795,1090,149,431,781,1048,130,462,746,1090]
const Y=[309,309,308,309,605,607,605,607,909,909,909,908,1236,1236,1232,1232]
const CUTS=[[0,320,640,930,1280],[0,320,640,930,1280],[0,305,638,925,1280],[0,324,610,912,1280]]
const TOP=[0,320,620,925]
const CLIPS=[
 [[0,22],[1,22],[0,22],[1,22]],
 [[4,5],[5,5],[6,5],[7,5]],
 [[2,5],[3,4],[8,3],[9,10]],
 [[10,6],[11,11]],
 [[2,4],[14,4],[15,7],[14,4],[2,5],[0,9]],
 [[12,15],[8,6],[13,15],[0,18]]]
const ORDER=[0,1,1,1,2,3,5,4]
var timeline=[]
var cursor=0
var timer=0.0
var speed=1.0
var paused=false
var mode=-1
var field=false
func _ready():
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	var room=preload("res://scripts/cloister.gd").new()
	room.z_index=-1
	add_child(room)
	build(-1)
func build(m):
	mode=m
	timeline.clear()
	for c in (ORDER if m<0 else [m]):
		for f in CLIPS[c]:
			timeline.append([c,f[0],f[1]])
	cursor=0
	timer=0
	queue_redraw()
func step(d):
	cursor=posmod(cursor+d,timeline.size())
	queue_redraw()
func _process(delta):
	if paused:return
	timer+=delta*60*speed
	while timer>=timeline[cursor][2]:
		timer-=timeline[cursor][2]
		step(1)
func _unhandled_key_input(e):
	if not e.pressed or e.echo:return
	match e.keycode:
		KEY_ESCAPE:get_tree().quit()
		KEY_SPACE:paused=!paused
		KEY_LEFT,KEY_RIGHT:
			paused=true
			timer=0
			step(1 if e.keycode==KEY_RIGHT else -1)
		KEY_S:speed=0.25 if speed==1 else 1.0
		KEY_W:extended=!extended
		KEY_TAB:field=!field
		KEY_0,KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6:
			build(e.keycode-KEY_1)
			paused=false
	queue_redraw()
func label(x,y,t,size=18,color=Color("aabbd1")):
	draw_string(FONT,Vector2(x,y),t,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)
func pose(i,p,s):
	var row=int(i/4)
	var col=i%4
	var left=CUTS[row][col]
	var src=Rect2(left,TOP[row],CUTS[row][col+1]-left,Y[i]-TOP[row]+2)
	draw_ellipse_shadow(p,s)
	draw_texture_rect_region(SHEET,Rect2(p+(src.position-Vector2(X[i],Y[i]))*s,src.size*s),src)
	if extended:
		draw_set_transform(p-Vector2(X[i],Y[i])*s,0,Vector2.ONE*s)
		var tip=ENDS[i]
		if tip.size():
			var point=Vector2(tip[0],tip[1])
			var axis=Vector2(-1,tip[2]).normalized()
			var start=point-axis*10
			var end=point+axis*12
			var normal=axis.orthogonal()
			draw_line(start,end,Color("100e17"),15)
			draw_line(start,end,Color("242037"),10)
			draw_line(start-normal*4,end-normal*4,Color("868099"),2)
			draw_line(end-axis*3,end+axis*3,Color("100e17"),15)
			draw_line(end-axis*3,end+axis,Color("ba844d"),10)
			draw_line(end-axis*3-normal*3,end-normal*3,Color("ffe3a0"),3)
		if BLADES.has(i):
			var b=BLADES[i]
			var cut=Rect2(b[0],b[1],b[2],b[3])
			draw_texture_rect_region(SHEET,Rect2(cut.position+Vector2(b[4],b[5]),cut.size),cut)
		draw_set_transform(Vector2.ZERO)

# End fittings follow the projected axis of each visible scabbard.
const ENDS=[[116,190,0.46],[430,190,0.46],[725,209,0.28],[1016,223,0.06],
	[107,472,0.03],[415,476,0.25],[726,472,0.09],[1036,472,0.06],
	[77,797,0.15],[],[719,798,0.4],[],[],[405,1105,0.34],[683,1149,0.11],[1014,1141,-0.04]]
# Render the original blade tip beyond the cell boundary without sampling adjacent poses.
const BLADES={9:[574,737,60,22,14,0],10:[832,627,50,22,15,0],
	11:[1204,874,44,31,13,6],12:[255,1058,63,21,14,0]}
var extended=true
func draw_ellipse_shadow(p,s):
	draw_set_transform(p,0,Vector2(s,s*0.15))
	draw_circle(Vector2.ZERO,90,Color("00000066"))
	draw_set_transform(Vector2.ZERO)
func _draw():
	var f=timeline[cursor]
	var gold=Color("f4cd91")
	draw_rect(Rect2(0,0,1280,88),Color("0a1220"))
	label(44,53,"DT 005.2a    /    "+("佩刀微调" if extended else "原版佩刀"),24,gold)
	label(815,53,("连续演示" if mode<0 else "单项循环")+"    ·    "+("暂停" if paused else str(speed)+" ×")+"    /    %02d"%[f[1]+1],20)
	if field:pose(f[1],Vector2(640,410),0.21)
	else:
		draw_rect(Rect2(0,88,825,460),Color("111c2b"))
		draw_line(Vector2(64,493),Vector2(760,493),Color("394961"))
		pose(f[1],Vector2(384,492),1.16)
		label(55,140,"放大观察",17)
		label(960,188,"场景比例   /   1×",17)
		pose(f[1],Vector2(1040,380),0.21)
	draw_rect(Rect2(0,548,1280,172),Color("0a1220"))
	for i in 6:
		var x=42+i*203
		if i==f[0]:draw_rect(Rect2(x,567,170,3),gold)
		label(x,610,str(i+1)+"    "+TITLES[i],20,gold if i==f[0] else Color("8293ab"))
	label(42,678,"0  连播      1–6  单项      空格  暂停      ← →  逐帧      S  慢放      Tab  场景比例      W  对比    Esc  退出")

