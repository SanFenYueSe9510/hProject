extends "res://scripts/motion_lab.gd"
const ART=preload("res://assets/cuts.png")
const NAMES=["拔刀横斩","反手上挑","转身扫斩","终结下劈"]
const LENGTH=[13,12,17,24]
const START=[4,3,4,9]
const CX=[214,590,1006,215,590,1040,214,610,1020]
const CY=[373,373,374,800,800,800,1220,1220,1220]
var fx=true
var tick=0
var limit=4
func _ready():
	super()
	extended=false
func _process(delta):
	if paused:return
	timer+=delta*60*speed
	while timer>=1:
		timer-=1
		tick=(tick+1)%period()
	queue_redraw()
func period():
	var n=68
	for i in limit:n+=LENGTH[i]
	return n
func _unhandled_key_input(e):
	if not e.pressed or e.echo:return
	match e.keycode:
		KEY_ESCAPE:get_tree().quit()
		KEY_SPACE:paused=!paused
		KEY_LEFT,KEY_RIGHT:
			paused=true
			tick=posmod(tick+(1 if e.keycode==KEY_RIGHT else -1),period())
		KEY_S:speed=0.25 if speed==1 else 1.0
		KEY_F:fx=!fx
		KEY_TAB:field=!field
		KEY_1,KEY_2,KEY_3,KEY_4:
			limit=e.keycode-KEY_1+1
			tick=0
			paused=false
	queue_redraw()
func actor(i:int,offset:Vector2,tint:Color):
	var row=int(i/3)
	var col=i%3
	var edges=[[0,422,842,1280],[0,420,822,1280],[0,413,834,1280]][row]
	var r=Rect2(edges[col],[0,420,829][row],edges[col+1]-edges[col],[386,390,408][row])
	draw_texture_rect_region(ART,Rect2(offset+(r.position-Vector2(CX[i],CY[i]))*0.8,r.size*0.8),r,tint)
func sweep(k,t,behind):
	var u=clampf(t/[9.0,9.0,13.0,15.0][k],0,1)
	var head=minf(1,0.24+u*1.45)
	var tail=pow(u,1.65)
	var center=[Vector2(76,-133),Vector2(72,-149),Vector2(0,-126),Vector2(48,-188)][k]
	var radius=[Vector2(225,74),Vector2(222,106),Vector2(278,90),Vector2(240,93)][k]
	var tilt=[-0.09,-0.78,0.08,0.64][k]
	for layer in 4:
		var prev=Vector2.ZERO
		for j in 81:
			var v=j/80.0
			var a=lerpf(-1.54,1.54,lerpf(tail,head,v))
			if k==1:a=-a
			if k==2:a=a*1.92-0.65
			var dir=Vector2(cos(a),sin(a))
			var q=center+(dir*(radius+Vector2.ONE*[0,0,3,19][layer])).rotated(tilt)
			if j>0 and (k==2 and dir.y<0)==behind:
				var c=Color(["78baff35","9beaffbe","fffef4","e0ffff"][layer])
				c.a*=minf(1,(1-u)*2.8)
				var w=[62,33,21,2][layer]*pow(maxf(0.001,sin(PI*v)),0.7)*(1-u*0.65)
				draw_line(prev,q,c,maxf(1,w*(1.4 if k==3 else 1.0)),true)
			prev=q
func render_at(p,z,k,t):
	var d=t-START[k] if k<4 else -1
	var move=Vector2(0,0)
	if k<4:move.x=[-42,-22,-10,8][k]+(22 if d>=0 else 0)
	var at=p+move*z
	if k==4:
		var i=12 if t<12 else (8 if t<18 else (13 if t<32 else 0))
		pose(i,p,z)
		draw_set_transform(p,0,Vector2.ONE*z)
		if i==12:
			draw_colored_polygon(PackedVector2Array([Vector2(123,-170),Vector2(192,-170),Vector2(224,-176),Vector2(214,-168),Vector2(193,-165),Vector2(123,-165)]),Color("d9e5ff"))
		elif i!=8:
			var a=Vector2(-55,-119) if i==0 else Vector2(-57,-130)
			var b=a+Vector2(-41,17)
			draw_line(a+Vector2(9,-4),b,Color("171525"),14)
			draw_line(b,b+Vector2(-5,2),Color("ddad72"),11)
		draw_set_transform(Vector2.ZERO)
		return
	draw_ellipse_shadow(at,z)
	draw_set_transform(at,0,Vector2.ONE*z)
	var i=[0,2,4,6][k] if d<0 else [1,3,5,7][k]
	if k==0 and d>=7:i=2
	if k==3 and d>=5:i=8
	if fx and d>=0:
		if k==2:sweep(k,d-1 if d==3 else d,true)
		if d<5:actor(i,Vector2(-38,0),Color(0.5,0.8,1,0.28-d*0.05))
	actor(i,Vector2.ZERO,Color.WHITE)
	if fx and d>=0:
		sweep(k,d-1 if d==3 else d,false)
		if d>=2 and d<10:
			var point=Vector2(255,[-137,-175,-106,-59][k])
			for j in 12:
				var dir=Vector2.from_angle(j*2.4)
				var dist=(0 if d==3 else d-2)*(5+j%5)
				draw_line(point+dir*dist,point+dir*(dist+(10-d)*(2+j%4)),Color(1,0.9,0.62,(10-d)/8.0),3)
	draw_set_transform(Vector2.ZERO)
func _draw():
	var t=tick-28
	var k=0
	if t<0:
		k=4
		t=38
	else:
		while k<limit and t>=LENGTH[k]:
			t-=LENGTH[k]
			k+=1
		if k==limit:k=4
	var gold=Color("ecc78b")
	draw_rect(Rect2(0,0,1280,84),Color("0a1220"))
	label(45,52,"DT 005.3    /    刀光与连击",24,gold)
	label(800,52,"%d 段    /    %03d 帧    /    "%[limit,tick]+("暂停" if paused else str(speed)+" ×"),20)
	if field:render_at(Vector2(620,400),0.21,k,t)
	else:
		draw_rect(Rect2(0,84,798,468),Color("111c2b"))
		draw_line(Vector2(42,486),Vector2(750,486),Color("394961"))
		render_at(Vector2(330,486),1.12,k,t)
		render_at(Vector2(1030,380),0.21,k,t)
		label(960,185,"场景比例    /    1×",17)
	draw_rect(Rect2(0,552,1280,168),Color("0a1220"))
	for j in 4:
		var x=50+303*j
		if j==k:draw_rect(Rect2(x,572,240,3),gold)
		label(x,617,"0%d    "%[j+1]+NAMES[j],21,gold if j==k else Color("8596ac") if j<limit else Color("404e61"))
	label(48,676,"1–4  连击段数      空格  暂停      ← →  逐帧      S  慢放      F  刀光      Tab  场景比例      Esc  退出")


