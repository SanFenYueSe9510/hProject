extends "res://scripts/form_lab.gd"

const POSES=[15,16,17,18,19,15,19]
const AT=[0,2,5,8,13,18,22]
const STEP=[-8,1,8,10,9,4,0]
const TITLES=["挥空","木桩命中","破甲"]
var f=-1
var kind=1
var gap=20
var freeze=0
var fx=true
var mute=false
var clips=[]
var times=0
var review=false

func _ready():
	super()
	var bank=preload("res://scripts/impact_lab.gd").new()
	bank.make_audio()
	clips=bank.sounds.duplicate()
	bank.free()
	review="--review" in OS.get_cmdline_user_args()
	if review:
		demo=false
		f=6
		pause=true
	set_lab_title()

func set_lab_title():
	get_window().title="DT0063  ·  斜拔 / 刀光研究"

func sound(n,pitch=1.0):
	if mute or DisplayServer.get_name()=="headless":return
	var a=AudioStreamPlayer.new()
	a.stream=clips[n]
	a.pitch_scale=pitch
	a.volume_db=[-17,-6,-5,-16][n]
	add_child(a)
	a.finished.connect(a.queue_free)
	a.play()

func begin_cut():
	f=0
	gap=0
	freeze=0
	sound(0,0.91)

func attack():
	demo=false
	pause=false
	if f<0:begin_cut()
	else:queued=true

func _input(e):
	if review:return
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed:attack()
	if not (e is InputEventKey and e.pressed and not e.echo):return
	match e.keycode:
		KEY_ESCAPE:get_tree().quit()
		KEY_1,KEY_2,KEY_3:
			demo=false
			kind=e.keycode-KEY_1
			queued=false
			pause=false
			begin_cut()
		KEY_J:attack()
		KEY_A,KEY_D:facing=1 if e.keycode==KEY_D else -1
		KEY_S:slow=!slow
		KEY_SPACE:pause=!pause
		KEY_TAB:zoom=!zoom
		KEY_F:fx=!fx
		KEY_M:mute=!mute
		KEY_R:
			demo=true
			times=0
			slow=false
			pause=false
			fx=true
			kind=0
			facing=1
			queued=false
			begin_cut()
		KEY_LEFT,KEY_RIGHT:
			pause=true
			freeze=0
			f=posmod(maxi(0,f)+(1 if e.keycode==KEY_RIGHT else -1),27)
	queue_redraw()

func advance():
	if freeze>0:
		freeze-=1
		return
	if f<0:
		gap+=1
		frame=int(gap/9)%8
		if demo and gap>=42:
			kind=times%3
			facing=1 if times%6<3 else -1
			begin_cut()
		return
	f+=1
	if f==3:sound(1,1.13)
	if f==5 and kind:
		freeze=2 if kind==1 else 4
		sound(2,1.06 if kind==1 else 0.72)
		if kind==2:sound(0,1.39)
	if f==22 and not queued:sound(3,0.92)
	if f>=27:
		f=-1
		times+=1
		frame=0
		if queued:
			queued=false
			begin_cut()

func stroke(a,b,w,c):
	draw_line(a,b,c,w,true)

func dummy():
	if not kind:return
	var t=maxf(0,f-5)
	var kick=sin(t*0.68)*exp(-t*0.19)*15
	var wood=Color("844235")
	draw_set_transform_matrix(world*Transform2D(kick*0.007,Vector2(210,0)))
	for i in 5:
		draw_rect(Rect2(-29+i*12,-216,12,216),wood.lightened(0.22*sin(i*1.1)))
	for y in [-195,-94,-28]:
		for j in 4:stroke(Vector2(-32,y+j*4),Vector2(32,y+j*4-3),4,Color("cb995a").darkened(0.13*j))
	for y in [-166,-146,-126]:stroke(Vector2(-8,y),Vector2(9,y-9),3,Color("42252a"))
	if kind==2 and f<6:
		for j in 3:
			var h=-181+27*j
			draw_rect(Rect2(-36,h,72,26),Color("303d55"))
			stroke(Vector2(-36,h),Vector2(35,h),4,Color("adbcd1"))
			for side in [-1,1]:draw_circle(Vector2(side*27,h+10),3,GOLD)
	if f in [5,6]:draw_rect(Rect2(-29,-216,58,216),Color(1,0.85,0.58,0.69))
	draw_set_transform(Vector2.ZERO)

func sparks():
	if kind==0 or f<5 or f>=20:return
	var t=float(f-5)
	var p=Vector2(181,-151)
	var c=Color("ffc478") if kind==2 else Color("ffe8bb")
	if t<4:
		for j in 8:draw_circle(p,(9+j*6)*(1-t/5),Color(1,0.78,0.38,0.09))
		for j in 6:stroke(p,p+Vector2.from_angle(0.29+j*PI/3)*(68-13*t),5-t,Color.WHITE)
	for j in (24 if kind==2 else 11):
		var v=Vector2.from_angle(j*2.4-0.49)*(5+j%8*1.7)
		var a=p+v*(t+1)+Vector2(0,t*t*0.47)
		var b=a-v*(1.8-t/9)
		if kind==2 and j%3==1:
			stroke(a,b,11-t*0.65,Color("5f7695"))
			stroke(a,b,3-t*0.18,Color("c2e3ff"))
		else:stroke(a,b,maxf(0.4,4-t*0.28),Color(c,1-t/15))

func trail(hand,tip):
	if not fx or f<4 or f>15:return
	var age=f-4
	var power=[0.28,0.87,1.0,1.0,0.94,0.76,0.61,0.45,0.3,0.18,0.1,0.04][age]
	var head=tip if f<9 else Vector2(162,-330)
	var base=Vector2(64,-77)
	var tail=Vector2(94,-50)
	var outer=Vector2(363,-74)
	if age==0:
		outer=Vector2(190,-65)
		tail=Vector2(110,-48)
	elif age<4:outer=Vector2(277,-51)
	for j in 5:
		var pts=PackedVector2Array()
		var col=[Color("365bbf"),Color("43bfed"),Color("a0f9ff"),Color.WHITE,Color("fff8d6")][j]
		col.a=power*[0.23,0.52,0.83,1.0,0.86][j]
		for n in range(57):
			var t=lerpf(maxf(0,(age-4)*0.058)+0.028*j,1.0,n/56.0)
			var a=tail.bezier_interpolate(outer,Vector2(head.x+54,head.y+86),head,t)
			var normal=(a-base).normalized()
			var width=pow(sin(PI*minf(t,0.999)),0.8)
			var r=[13,4,0,-3,17][j]
			var w=[121,91,65,42,3][j]*width*power*(0.9+0.09*sin(17*t+age))
			var b=a+normal*r
			if n>0:
				var lastp=pts[0]
				draw_colored_polygon(PackedVector2Array([lastp,b,b-normal*w,pts[1]]),col)
			pts=PackedVector2Array([b,b-normal*w])
	if f<=8:
		var d=(tip-hand).normalized()
		var side=d.orthogonal()
		for j in 4:
			var width=[55,38,21,9][j]*power
			var color=[Color("65dfff49"),Color("90efff88"),Color("cffbffd9"),Color.WHITE][j]
			var blade=PackedVector2Array([hand-side*3,tip+d*5,tip-d*12+side*width*0.70,tip-d*45+side*width,hand+d*21+side*7,hand+side*3])
			draw_colored_polygon(blade,color)
	for i in 14:
		var a=Vector2(100+i*61%198,-55-i*31%130)-Vector2(1.2,5+i%6)*age
		stroke(a,a+Vector2(-6,14)*power,1.8,Color(0.78,0.95,1,power*0.86))

func pose_cut():
	var k=0
	while k<6 and f>=AT[k+1]:k+=1
	var i=POSES[k]
	var edge=[0,266,539,845,1110,1402]
	var rect=Rect2(edge[i-15],815,edge[i-14]-edge[i-15],307)
	var off=Vector2(STEP[k],0)
	var a=Vector2(X[i],Y[i])
	draw_texture_rect_region(SHEET,Rect2(rect.position-a+off,rect.size),rect)
	if CAP[i].size():
		var cap=Vector2(CAP[i][0],CAP[i][1])-a+off
		var end=cap+Vector2(-70,15)
		stroke(cap,end,13,Color("171427"))
		stroke(cap+Vector2(0,-4),end+Vector2(0,-4),2,Color("b2a4a1"))
		draw_circle(end,6,GOLD)
	if k in [1,2,3]:
		var root=[Vector2(406,1024),Vector2(767,913),Vector2(987,865)][k-1]-a+off
		var tip=root+Vector2.from_angle([-0.15,-0.645,-0.44][k-1])*178
		stroke(root,tip,8,Color("352e43"))
		stroke(root,tip,5,Color("e1e4f2"))
		trail(root,tip)
	elif k==4:
		var u=(f-13)/5.0
		var wrist=Vector2(68,-127).lerp(Vector2(31,-112),u)
		var dir=Vector2.from_angle(0.48+u*0.85)
		stroke(wrist,wrist+dir*(144-88*u),8,Color("363143"))
		stroke(wrist,wrist+dir*(144-88*u),4,Color("d8d7e6"))
		stroke(wrist-dir*24,wrist+dir*7,10,Color("331d29"))
		stroke(Vector2(-14,-124),wrist,21,Color("392335"))
		stroke(Vector2(-14,-127),wrist,13,Color("754843"))
		draw_circle(wrist,9,Color("eeb485"))
		draw_circle(wrist+dir*10,5,GOLD)
		trail(wrist,wrist)
	elif k==0 and fx:draw_circle(Vector2(25,-112),4,GOLD)

var world=Transform2D.IDENTITY
func _draw():
	var z=1.04 if zoom else 0.65
	var at=Vector2(640-facing*69*z,533 if zoom else 465)
	if f in [5,6] and kind:at.x+=facing*kind*(2 if f==5 else -2)
	world=Transform2D(0,Vector2(facing*z,z),0,at)
	draw_set_transform_matrix(world.scaled_local(Vector2(1,0.17)))
	draw_circle(Vector2.ZERO,115,Color("120f20a0"))
	if kind:draw_circle(Vector2(210,0),55,Color("120f20aa"))
	dummy()
	draw_set_transform_matrix(world)
	if f<0:draw_hero(at,z)
	else:
		pose_cut()
		if fx:sparks()
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(0,0,1280,75),Color("101823f7"))
	label(42,46,"DT 006.3    /    斜拔",24,GOLD)
	label(415,46,TITLES[kind]+"     "+("自动轮播" if demo else "手动")+"     "+("刀光开" if fx else "刀光关")+"     "+("静音" if mute else "有声"),18,Color("dae6e8"))
	label(1000,46,("暂停" if pause else "0.25 ×" if slow else "1 ×")+"     "+("%02d / 26"%f if f>=0 else "待机"),18,GOLD)
	draw_rect(Rect2(0,607,1280,113),Color("101823f7"))
	for j in 27:
		draw_rect(Rect2(43+j*44,620,39,7),GOLD if j==f else Color("79c7d0") if j in [4,5,6,7,8] else Color("384658"))
	label(43,660,"J / 左键  斜拔       1  挥空       2  木桩       3  破甲       A / D  转向       F  刀光       M  声音       R  轮播",18,Color("e8dfd2"))
	label(43,696,"空格  暂停      ← / →  逐帧      S  慢放      Tab  放大      Esc  退出",17,Color("a9bbcc"))

