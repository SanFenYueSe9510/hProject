extends "res://scripts/cut_lab.gd"

const TARGET=760.0
const GOLD=Color("efc681")
var x=548.0
var stage=4
var age=40
var held=false
var queued=false
var stopped=0
var recoil=0.0
var impact=100
var weight=1.0
var count=0
var note="准备"
var shake=true
var muted=false
var demo=false
var walking=0
var sounds=[]
var last=0
var sheathed=true
var slow=false
var sheath_count=0

func _ready():
	super()
	make_audio()
	demo="--demo" in OS.get_cmdline_user_args()

func make_audio():
	var rng=RandomNumberGenerator.new()
	rng.seed=54
	for kind in 4:
		var data=PackedByteArray()
		var low=0.0
		var mid=0.0
		for n in 17640:
			var t=n/44100.0
			var noise=rng.randf_range(-1,1)
			low+=0.065*(noise-low)
			mid+=0.49*(noise-mid)
			var v=0.0
			match kind:
				0:v=((mid-low)*0.3+0.17*sin(TAU*(2010*t-500*t*t))+0.09*sin(TAU*3204*t))*exp(-12*t)
				1:v=(low*1.6+0.23*mid)*exp(-pow((t-0.028)/0.024,2))
				2:v=(0.59*sin(TAU*(103*t+3*(1-exp(-49*t))))+0.23*sin(TAU*411*t))*exp(-21*t)+noise*0.61*exp(-66*t)
				3:v=(0.34*sin(TAU*967*t)+mid*0.7)*exp(-48*t)+0.14*sin(TAU*2830*t)*exp(-21*t)
			data.resize(data.size()+2)
			data.encode_s16(n*2,int(clampf(v,-1,1)*26000*min(1,t*1100,(0.4-t)*50)))
		var clip=AudioStreamWAV.new()
		clip.format=AudioStreamWAV.FORMAT_16_BITS
		clip.mix_rate=44100
		clip.data=data
		sounds.append(clip)

func play_sound(kind,pitch=1.0):
	if muted:return
	var player=AudioStreamPlayer.new()
	add_child(player)
	player.stream=sounds[kind]
	player.pitch_scale=pitch
	player.volume_db=[-20,-7,-4,-17][kind]
	player.finished.connect(player.queue_free)
	player.play()

func begin(k):
	stage=k
	age=0
	queued=false
	walking=0
	sheathed=false

func attack():
	if stage==4:
		if last==3 and age<7:queued=true
		else:begin(last+1 if last<3 and age<21 else 0)
	else:queued=true

func reset_room():
	x=548
	last=0
	walking=0
	sheathed=true
	sheath_count=0
	recoil=0
	stage=4
	age=40
	stopped=0
	queued=false
	held=false
	count=0
	impact=100
	tick=0
	note="准备"

func _unhandled_key_input(e):
	if e.echo or not e.pressed:return
	match e.keycode:
		KEY_ESCAPE:get_tree().quit()
		KEY_R,KEY_P:
			demo=e.keycode==KEY_P
			reset_room()
		KEY_S:slow=!slow
		KEY_V:shake=!shake
		KEY_M:muted=!muted
		KEY_J:
			if not demo:attack()

func _unhandled_input(e):
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and e.pressed and not demo:attack()

func _process(delta):
	timer+=minf(delta,0.1)*(15 if slow else 60)
	while timer>=1:
		timer-=1
		advance()
	queue_redraw()

func advance():
	tick+=1
	if demo:
		if tick==1:x=385
		if tick in [22,107,263]:attack()
		held=(tick>=107 and tick<182) or (tick>=263 and tick<341)
		if tick>=420:reset_room()
	else:held=Input.is_key_pressed(KEY_J) or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	impact+=1
	recoil=weight*sin(impact*0.37)*exp(-impact*0.12)*24 if impact<40 else 0
	if stopped>0:
		stopped-=1
		return
	age+=1
	if stage==4:
		
		var axis=float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A))
		if demo:axis=1 if tick>=58 and tick<99 else 0
		x=clampf(x+axis*4,250,610)
		walking=walking+1 if axis!=0 else 0
		if age>=7 and (held or queued):
			begin(0)
		elif age>=37 and not sheathed:
			sheathed=true
			sheath_count+=1
			play_sound(3,0.85)
		return
	if age==[1,1,1,6][stage]:play_sound(1,[1.17,1.27,0.90,0.70][stage])
	if age==START[stage]+1:
		if TARGET-x<=[249,245,251,262][stage]:
			count+=1
			weight=[0.85,0.74,1.0,1.55][stage]
			stopped=[2,2,3,5][stage]
			impact=0
			note="命中"
			play_sound(2,[1.02,1.16,0.89,0.72][stage])
		else:note="挥空"
	if age>=LENGTH[stage]:
		last=stage
		if stage<3 and (held or queued):begin(stage+1)
		else:
			stage=4
			age=0

func dummy(p):
	draw_set_transform(p,0,Vector2.ONE)
	draw_ellipse_shadow(p,0.87)
	draw_set_transform(p,-recoil*0.006,Vector2.ONE)
	var flash=impact<4
	for part in [[-39,-18,78,18],[-13,-217,26,204],[-74,-146,148,17],[-33,-169,66,103],[-26,-231,52,51]]:
		var r=Rect2(part[0],part[1],part[2],part[3])
		draw_rect(r,Color("532e25"))
		draw_rect(r.grow(-3),Color.WHITE if flash else Color("b87043"))
		draw_rect(Rect2(r.position+Vector2(4,3),Vector2(5,r.size.y-6)),Color("f8cf8a"))
	for y in [-220,-211,-158,-150,-93,-85,-77]:
		draw_rect(Rect2(-33,y,66,6),Color.WHITE if flash else Color("e1b26f"))
	for radius in [25,19,12,5]:
		draw_circle(Vector2(0,-121),radius,Color.WHITE if flash else (Color("922f33") if radius in [25,12] else GOLD))
	draw_set_transform(Vector2.ZERO)

func fighter(p):
	var z=0.82
	if stage==4:
		if walking:pose(4+int(walking/5)%4,p,z)
		else:render_at(p,z,4,clampi(age-19,0,40))
		return
	var d=age-START[stage]
	var k=stage
	var offset=smoothstep(-float(START[k]),2.0,float(d))*26-12
	var at=p+Vector2(offset,0)
	draw_ellipse_shadow(at,z)
	draw_set_transform(at,0,Vector2.ONE*z)
	var i=[0,2,4,6][k] if d<0 else [1,3,5,7][k]
	if k==0 and d>=7:i=2
	if k==3 and d>=5:i=8
	if k==3 and d< -6:i=5
	if k==2 and d< -2:i=3
	if k==0 and d< -2:
		draw_set_transform(Vector2.ZERO)
		pose(2,at,z)
		return

	if k==2 and d>=0:sweep(k,d,true)
	if d>=0 and d<5:actor(i,Vector2(-36,0),Color(0.56,0.82,1,0.23-d*0.045))
	actor(i,Vector2.ZERO,Color.WHITE)
	if i!=0:
		var hand=GRIP[i]
		var dir=Vector2.from_angle(ANGLE[i])
		var glow=clampf(1.0-float(d)/[9,9,13,15][k],0,1) if d>=0 else 0.0
		var length=lerpf(122.0,52.0,glow)
		if i==8 or i==2:length=minf(length,92)
		if i==6:dir=Vector2(-0.96,0.28)
		var side=dir.orthogonal()
		var tip=hand+dir*length+side*7
		var base=hand+dir*9
		draw_colored_polygon(PackedVector2Array([base+side*4,hand+dir*length*0.81+side*6,tip,hand+dir*length*0.86-side*2,base-side*4]),Color(0.86,0.94,1,1.0-smoothstep(0.0,0.32,glow)))
		if glow>0:blade_fan(k,d,hand,glow)
	draw_set_transform(Vector2.ZERO)

# Hand anchors in the local coordinates of the nine attack poses.
const GRIP=[Vector2.ZERO,Vector2(160,-164),Vector2(127,-33),Vector2(83,-245),Vector2(113,-151),Vector2(129,-190),Vector2(0,-282),Vector2(103,-100),Vector2(100,-42)]
const ANGLE=[0,-0.58,0.30,-0.76,-0.41,-0.58,0,0.35,0.36]

func blade_fan(k,d,hand,fade):
	var reach=[291,284,280,298][k]
	var center=[Vector2(74,-134),Vector2(80,-136),Vector2(0,-119),Vector2(65,-157)][k]
	var spread=[78,144,87,155][k]
	var progress=1.0-fade
	var start=-1.0+1.6*progress*progress
	var finish=minf(1.0,0.25+progress*3.4)
	var prior=[]
	var prior_colors=[]
	for j in 49:
		var v=j/48.0
		var u=lerpf(start,finish,v)
		if k==1:u=-u
		var angle=u*(1.96 if k==2 else 1.37)
		var edge=center+Vector2((reach-center.x)*cos(angle),spread*sin(angle))
		edge.x+=u*[4,34,0,-38][k]
		var power=pow(sin(v*PI),0.65)*minf(1,fade*2.6)
		var width=power*(0.44 if k==3 else 0.32)
		var ring=[]
		var colors=[]
		for r in [0.0,1-width,1-width*0.35,1.0,1.045]:
			ring.append(hand.lerp(edge,r))
		for c in [Color("c3ebff"),Color("80d5ff"),Color("edfcff"),Color("fffbe4"),Color("86ccff")]:
			c.a=power*[0.22,0.33,0.94,1.0,0.0][colors.size()]
			colors.append(c)
		if j>0 and power>0.001:
			for n in 4:
				var a=prior[n]
				var b=prior[n+1]
				var h=ring[n+1]
				if abs((b-a).cross(h-a))>0.01:
					draw_polygon(PackedVector2Array([a,b,h]),PackedColorArray([prior_colors[n],prior_colors[n+1],colors[n+1]]))
				if n>0 and abs((h-a).cross(ring[n]-a))>0.01:
					draw_polygon(PackedVector2Array([a,h,ring[n]]),PackedColorArray([prior_colors[n],colors[n+1],colors[n]]))
			if j%7==0:
				draw_line(edge+Vector2(8,-5),edge+Vector2(18,-9),Color(0.85,0.97,1,power),2)
		prior=ring
		prior_colors=colors
	draw_circle(hand,14,Color(0.9,0.98,1,fade*0.5))

func _draw():
	var jitter=Vector2(sin(impact*4+1),cos(impact*3))*weight*4*exp(-impact*0.26) if shake and impact<14 else Vector2.ZERO
	var base=Vector2(0,492)+jitter
	draw_rect(Rect2(0,0,1280,720),Color("080e1d55"))
	draw_line(Vector2(188,493),Vector2(1092,493),Color("cdb89a55"),2)
	dummy(base+Vector2(TARGET,0))
	fighter(base+Vector2(x,0))
	if impact<17:
		var p=base+Vector2(TARGET-23,-120)
		for j in 26:
			var dir=Vector2.from_angle(j*2.4)
			var a=p+dir*(impact*(3+j%7)*weight)+Vector2(0,impact*impact*0.29)
			draw_line(a,a+dir*(17-impact)*(1+j%3),Color(1,0.76+j%2*0.2,0.46,1-impact/17.0),2.5)
	draw_rect(Rect2(0,0,1280,88),Color("0b1321"))
	label(48,54,"DT 005.4a    /    "+("自动演示" if demo else "打击训练"),24,GOLD)
	label(730,53,"距离  %03d       %s       累计命中  %02d"%[TARGET-x,note,count],20)
	draw_rect(Rect2(0,562,1280,158),Color("0b1321"))
	for j in 4:
		var c=GOLD if stage==j else Color("91a1b6")
		label(56+j*302,613,"0%d     "%[j+1]+NAMES[j],21,c)
		if j==stage:draw_rect(Rect2(56+j*302,628,236*age/LENGTH[j],3),GOLD)
	label(48,683,"A / D  移动    左键 / J  攻击 · 按住连斩    S  慢放    V  震动"+("开" if shake else "关")+"    M  声音"+("关" if muted else "开")+"    P  演示    R  重置训练    Esc  退出",17)

