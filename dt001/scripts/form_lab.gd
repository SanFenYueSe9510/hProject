extends Node2D
const SHEET=preload("res://assets/hero62.png")
const FONT=preload("res://assets/fonts/MicrosoftYaHei.ttc")
const GOLD=Color("f4cd95")
const LABELS=["待机","疾行","斜拔"]
# Foot pivots and scabbard fittings in atlas coordinates.
const X=[190,453,715,980,1242,167,438,715,984,1249,169,440,716,989,1247,145,419,694,986,1262]
const Y=[278,278,278,278,278,546,544,541,546,545,809,810,804,811,808,1110,1110,1110,1110,1109]
const CAP=[[119,168],[381,168],[644,168],[907,168],[1169,168],[96,427],[372,423],[640,416],[908,418],[1174,420],[103,689],[370,688],[643,681],[918,696],[1176,695],[67,1026],[],[615,1020],[913,1012],[1192,1008]]
const SEQ=[[0,1,2,3,4,3,2,1],[5,6,7,8,9,10,11,12,13,14],[15,16,17,18,17,16,15,19]]
const TIME=[[9,8,8,10,9,8,8,10],[4,4,4,4,4,4,4,4,4,4],[2,3,3,5,3,3,3,5]]
var mode=0
var frame=0
var sub=0
var tick=0
var x=310.0
var facing=1
var pause=false
var slow=false
var demo=true
var zoom=false
var queued=false
var clock=0.0
var loop=-1
func _ready():
	var garden=preload("res://scripts/garden.gd").new()
	garden.z_index=-1
	add_child(garden)
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
func start(m):
	mode=m
	frame=0
	sub=0
func manual():
	demo=false
	pause=false
	loop=-1
func _input(e):
	if "--showcase" in OS.get_cmdline_user_args():return
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed:
		attack()
	if not (e is InputEventKey and e.pressed and not e.echo):return
	match e.keycode:
		KEY_ESCAPE:get_tree().quit()
		KEY_J:attack()
		KEY_A,KEY_D:manual()
		KEY_S:slow=!slow
		KEY_SPACE:pause=!pause
		KEY_TAB:zoom=!zoom
		KEY_LEFT,KEY_RIGHT:
			pause=true
			frame=posmod(frame+(1 if e.keycode==KEY_RIGHT else -1),SEQ[mode].size())
			sub=0
		KEY_1,KEY_2,KEY_3:
			manual()
			queued=false
			loop=e.keycode-KEY_1
			start(loop)
			x=615
		KEY_R:
			manual()
			demo=true
			tick=0
			x=310
			facing=1
			queued=false
			start(0)
	queue_redraw()
func attack():
	manual()
	if mode==2:queued=true
	else:start(2)
func _process(dt):
	clock+=minf(dt,0.1)*(15 if slow else 60)
	while clock>=1:
		clock-=1
		if not pause:advance()
	queue_redraw()
func advance():
	if demo:
		tick+=1
		if tick in [71,241]:
			facing=1 if tick==71 else -1
			start(1)
		if tick in [151,201,321,371]:start(2)
		if tick==420:tick=0
	elif loop<0 and mode!=2:
		var axis=int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A))
		if axis:facing=axis
		if axis!=0 and mode!=1:start(1)
		if axis==0 and mode==1:start(0)
	if loop<0:
		var dx=5.2 if mode==1 else (4.0 if mode==2 and frame in [1,2] else 0.0)
		x=clampf(x+dx*facing,232,1030)
	sub+=1
	if sub>=TIME[mode][frame]:
		frame+=1
		sub=0
		if frame==SEQ[mode].size():
			frame=0
			if mode==2 and loop<0:
				if queued:queued=false
				else:start(0)
func draw_hero(at,z):
	var i=SEQ[mode][frame]
	var row=int(i/5)
	var col=i%5
	var edges=[[0,295,556,825,1085,1402],[0,295,551,847,1090,1402],[0,288,568,850,1090,1402],[0,266,539,845,1110,1402]][row]
	var top=[0,292,557,815][row]
	var rect=Rect2(edges[col],top,edges[col+1]-edges[col],[287,553,814,1122][row]-top)
	var anchor=Vector2(X[i],Y[i])
	draw_set_transform(at,0,Vector2(z,z*0.19))
	draw_circle(Vector2.ZERO,100,Color("09081669"))
	var step=[0,0,0,0,0,0,0,0]
	if mode==2:step=[-8,1,8,10,8,5,2,0]
	draw_set_transform(at+Vector2(facing*step[frame%8]*z,0),0,Vector2(facing*z,z))
	draw_texture_rect_region(SHEET,Rect2(rect.position-anchor,rect.size),rect)
	if CAP[i].size():
		var a=Vector2(CAP[i][0],CAP[i][1])-anchor
		var dir=Vector2(-1,0.33 if row==0 else (0.045 if row<3 else 0.21)).normalized()
		var b=a+dir*(84 if row==0 else 73)
		var start_point=a-dir*10
		draw_line(start_point,b,Color("150f1e"),15)
		draw_line(start_point,b,Color("2e293c"),9)
		draw_line(start_point+Vector2(0,-4),b+Vector2(0,-4),Color("a39aac"),2)
		draw_line(b,b+dir*7,Color("dca956"),11)
	if i in [16,17,18]:
		var a=[Vector2(457,1018),Vector2(803,889),Vector2(1046,834)][i-16]-anchor
		var dir=Vector2.from_angle([-0.15,-0.645,-0.44][i-16])
		var n=dir.orthogonal()
		var end=a+dir*[109,83,79][i-16]
		var points=PackedVector2Array([a-n*6,end-n*5,end+dir*20+n*4,end+n*6,a+n*6])
		draw_colored_polygon(points,Color("cbc5dd"))
		draw_polyline(points,Color("201828"),3)
		draw_line(a-n*4,end-n*3,Color.WHITE,3)
	draw_set_transform(Vector2.ZERO)
func _draw():
	var ink=Color("0d1421")
	draw_rect(Rect2(0,0,1280,67),ink)
	label(42,43,"DT 006.2    /    斜拔",23,GOLD)
	label(760,42,("演示" if demo else "单项" if loop>=0 else "手动")+"      "+LABELS[mode]+"    %02d / %02d      "%[frame+1,SEQ[mode].size()]+("暂停" if pause else "0.25 ×" if slow else "1 ×"),19,GOLD)
	draw_hero(Vector2(round(x),435),0.31)
	if zoom:
		draw_rect(Rect2(0,67,1280,579),Color("202734"))
		draw_line(Vector2(170,553),Vector2(1110,553),Color("666572"))
		draw_hero(Vector2(610,552),1.45)
	draw_rect(Rect2(0,646,1280,74),ink)
	label(32,691,"A / D  移动    J / 左键  拔刀    1–3  单项    空格  暂停    ← →  逐帧    S  慢放    Tab  放大    R  演示    Esc  退出",17,Color("ccd5df"))
func label(xp,yp,msg,size,c):
	draw_string(FONT,Vector2(xp,yp),msg,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)
