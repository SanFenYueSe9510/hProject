extends Node2D

# The figure, the slash and the strike cue share one 60 Hz clock.
const HERO = preload("res://assets/ink64.png")
const FX = preload("res://assets/sweep64.png")
var ui_font = SystemFont.new()
const Garden = preload("res://scripts/garden.gd")
const GOLD = Color("f0c898")
const PALE = Color("e5e4dc")
const DIM = Color("a9b1bc")
const INK = Color("10131bf5")
enum { IDLE, RUN, CUT }
const LENGTH = [48,16,26]
const NAMES = ["待机","疾行","横切"]
const KEY_POSE = [0,2,4,7,12,18]
const STRIKE = 4
const SHEATHE = 19
const SWEEP_START = 2
const PIVOT = Vector2(45,52)
const STAND = Vector2(41,0)
const CONTACT = Vector2(36,-16)
const COURT_ZOOM = 1.2
const VIEW_CENTER = Vector2(640,360)
var court_scale = COURT_ZOOM
var stage = IDLE
var age = 0
var x = 532
var facing = 1
var automatic = true
var single = -1
var elapsed = 0
var tick = 0
var hold = 0
var paused = false
var slow = false
var zoom = false
var queued = false
var glow = true
var target = false
var muted = false
var clock = 0.0
var hits = 0
var sheaths = 0
var clips = []
var voices = []
var garden
var closing = false
var movie = false
var pos = Vector2.ZERO
var unit = 1.0

func _ready():
	ui_font.font_names = PackedStringArray(["Microsoft YaHei", "PingFang SC", "Noto Sans CJK SC"])
	get_tree().auto_accept_quit = false
	get_window().title = "DT0064    /    斜拔"
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	garden = Garden.new()
	garden.z_index = -1
	add_child(garden)
	garden.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	set_court_scale(COURT_ZOOM)
	var args = OS.get_cmdline_user_args()
	movie = "--film64" in args
	if DisplayServer.get_name() != "headless":
		bake_audio()
		for j in 6:
			var voice = AudioStreamPlayer.new()
			add_child(voice)
			voices.append(voice)
	if "--detail" in args:
		zoom = true
	if "--contact" in args:
		target = true

func set_court_scale(value):
	court_scale = value
	garden.scale = Vector2.ONE * value
	garden.position = VIEW_CENTER * (1.0-value)
	queue_redraw()

func court_label():
	return "庭院   ×1.2" if court_scale == COURT_ZOOM else "庭院   ×1"

func begin(action):
	stage = action
	age = 0
	hold = 0
	if stage == CUT:
		sound(0)

func pose_id():
	if stage == IDLE:
		return int(age/12)
	if stage == RUN:
		return 4+int(age/2)
	var i = 0
	while i<5 and age>=KEY_POSE[i+1]:
		i+=1
	return 12+i

func manual():
	automatic = false
	single = -1

func attack():
	movie = false
	manual()
	paused = false
	if stage == CUT:
		queued = true
	else:
		begin(CUT)

func reset_demo():
	queued = false
	paused = false
	slow = false
	automatic = true
	single = -1
	x = 532
	facing = 1
	elapsed = 0
	target = false
	begin(IDLE)

func preview(action):
	manual()
	single = action
	if action==RUN:target = false
	paused = false
	queued = false
	begin(action)

func scrub(step):
	if automatic:manual()
	paused = true
	queued = false
	hold = 0
	age = posmod(age+step,LENGTH[stage])

func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		close_lab()

func close_lab():
	if closing:return
	closing=true
	set_process(false)
	set_process_input(false)
	for voice in voices:
		voice.stop()
		voice.stream=null
	await get_tree().create_timer(0.08).timeout
	get_tree().quit()

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode!=KEY_M:movie=false
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		attack()
	if not (event is InputEventKey and event.pressed and not event.echo):return
	match event.keycode:
		KEY_ESCAPE:close_lab()
		KEY_A,KEY_D:
			if paused:
				facing = 1 if event.keycode==KEY_D else -1
			else:
				manual()
		KEY_J:attack()
		KEY_1,KEY_2,KEY_3:preview(event.keycode-KEY_1)
		KEY_S:slow = not slow
		KEY_TAB:zoom = not zoom
		KEY_C:set_court_scale(1.0 if court_scale == COURT_ZOOM else COURT_ZOOM)
		KEY_F:glow = not glow
		KEY_T:
			target = not target
			hold = 0
			if not paused:
				manual()
				queued = false
				begin(CUT)
		KEY_M:
			muted = not muted
			if muted:
				for voice in voices:voice.stop()
		KEY_SPACE:
			if paused and automatic:
				manual()
			paused = not paused
		KEY_LEFT,KEY_RIGHT:scrub(1 if event.keycode==KEY_RIGHT else -1)
		KEY_R:reset_demo()
		KEY_V:
			reset_demo()
			set_court_scale(COURT_ZOOM)
			zoom = false
			target = false
			glow = true
			movie = true
	queue_redraw()

func _process(delta):
	garden.set_process(not paused)
	if paused:
		clock = 0.0
	else:
		clock += minf(0.1,delta)*(15 if slow else 60)
		while clock>=1.0:
			clock-=1.0
			advance()
	queue_redraw()

func advance():
	tick+=1
	if hold>0:
		hold-=1
		return
	if automatic:
		elapsed+=1
		var beat = elapsed%180
		# Playback capture only switches the same inspection controls as Tab, T, S.
		if movie:
			if elapsed==180:zoom=true
			if elapsed==360:
				slow=true
				target=true
				elapsed=104
				beat=104
				x=639
				facing=1
				automatic=false
				single=-1
				begin(CUT)
				return
		if beat==36 or beat==144:
			facing = 1 if elapsed%360<180 else -1
			begin(RUN)
		if beat==108:
			begin(CUT)
			return
		if beat==0:begin(IDLE)
	if not automatic and single<0 and stage!=CUT:
		var d = int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A))
		if d:
			target = false
			facing = d
			if stage!=RUN:begin(RUN)
		elif stage!=IDLE:
			begin(IDLE)
	if stage==RUN and single<0:
		x=clampi(x+facing*2,180,1100)
	age+=1
	if stage==CUT:
		if age==2:sound(1)
		if age==STRIKE and target:
			hits+=1
			hold=2
			sound(2)
		if age==SHEATHE and not queued:
			sheaths+=1
			sound(3)
	if age>=LENGTH[stage]:
		if queued:
			queued = false
			begin(CUT)
		elif single>=0:begin(single)
		elif stage==CUT:begin(IDLE)
		else:age=0

func bake_audio():
	var rng=RandomNumberGenerator.new()
	rng.seed=6401
	for k in 4:
		var clip=AudioStreamWAV.new()
		clip.mix_rate=44100
		clip.format=AudioStreamWAV.FORMAT_16_BITS
		var data=PackedByteArray()
		var samples=[8500,13230,11025,6174][k]
		data.resize(2*samples)
		var low=0.0
		var high=0.0
		for i in samples:
			var t=i/44100.0
			var noise=rng.randf_range(-1,1)
			low+=0.045*(noise-low)
			high+=0.41*(noise-high)
			var v=0.0
			match k:
				0:v=(high-low+0.19*sin(TAU*2270*t)+0.09*sin(TAU*3031*t))*exp(-29*t)
				1:v=(low*2.1+high*0.28)*exp(-pow((t-0.032)/0.032,2))+low*0.7*exp(-14*t)
				2:v=(0.61*sin(TAU*(124*t+2.4*(1-exp(-78*t))))+0.24*sin(TAU*329*t))*exp(-24*t)+noise*0.47*exp(-65*t)
				3:v=(high*0.9+0.46*sin(TAU*720*t))*exp(-62*t)+0.22*sin(TAU*1760*t)*exp(-31*t)
			data.encode_s16(2*i,int(clampf(v,-1,1)*28000*minf(1,t*1800)*minf(1,(samples/44100.0-t)*135)))
		clip.data=data
		clips.append(clip)

func sound(k):
	if muted or not voices:return
	for voice in voices:
		if not voice.playing:
			voice.stream=clips[k]
			voice.volume_db=[-17,-5,-4,-17][k]
			voice.play()
			return

func _exit_tree():
	for voice in voices:
		if is_instance_valid(voice):
			voice.stop()
			voice.stream=null

func label(at,txt,size,col=PALE):
	draw_string(ui_font,at,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,size,col)

func pole():
	# Fixed-distance rehearsal prop, never used as a real combat hitbox.
	if not target or stage==RUN:return
	var t=age-STRIKE if stage==CUT else -1
	var kick=0.0 if t<0 else sin(t*0.68)*exp(-t*0.22)*0.14
	var pivot=pos+Vector2(facing*unit*STAND.x,0)
	draw_set_transform(pivot,0,Vector2(unit,unit*0.24))
	draw_circle(Vector2.ZERO,10,Color("170f2099"))
	draw_set_transform(pivot,kick*facing,Vector2(unit*facing,unit))
	draw_rect(Rect2(-6,-31,12,31),Color("2b1d27"))
	var boards=["644039","945340","ae6949","8c4c3a","703e32"]
	for i in 5:
		draw_rect(Rect2(-5+i*2,-30,2,29),Color(boards[i]))
	draw_rect(Rect2(-5,-31,10,2),Color("e9ac72"))
	for y in [-25,-8]:
		draw_rect(Rect2(-6,y,12,4),Color("52302c"))
		for i in 3:draw_rect(Rect2(-5,y+i,10,1),Color(["e4bb76","a27345","d4a265"][i]))
	for i in 4:
		draw_rect(Rect2(i-2,-15-i,2,1),Color("51272a"))
	if t in [0,1]:draw_rect(Rect2(-6,-31,12,31),Color(1,0.74,0.39,0.69))
	draw_set_transform(Vector2.ZERO)

func figure(at,z):
	var id=pose_id()
	draw_set_transform(at,0,Vector2(z,z*0.24))
	draw_circle(Vector2.ZERO,16,Color("110e1d70"))
	draw_circle(Vector2.ZERO,11,Color("100d1b68"))
	draw_set_transform(at,0,Vector2(facing*z,z))
	var src=Rect2((id%8)*96,int(id/8)*64,96,64)
	draw_texture_rect_region(HERO,Rect2(-PIVOT,Vector2(96,64)),src)
	if stage==CUT:
		if glow:
			if age<2:
				var p=Vector2(5,-17)
				draw_line(p-Vector2(3,0),p+Vector2(3,0),Color("f8c582"),0.7)
				draw_line(p-Vector2(0,3),p+Vector2(0,3),Color("fff6cc"),0.7)
			var j=age-SWEEP_START
			if j>=0 and j<12:
				var cell=Rect2(j%4*448,int(j/4)*256,448,256)
				draw_texture_rect_region(FX,Rect2(-PIVOT,Vector2(112,64)),cell)
			if age in [18,19] and not queued:
				draw_line(Vector2(4,-18),Vector2(9,-19),GOLD,0.8)
			if target and age>=STRIKE:chips(age-STRIKE)
		if age<9:
			for n in 6:
				var a=Vector2(-9-n*2-age*0.81,-1-n%3*0.42-age*0.4)
				draw_line(a,a+Vector2(n%3+1,0),Color(0.86,0.75,0.6,(9-age)*0.038),0.68)
	draw_set_transform(Vector2.ZERO)

func chips(t):
	if t>=12:return
	var alpha=1.0-t/12.0
	if t<=2:
		for j in 6:
			draw_circle(CONTACT,3+j*1.9,Color(1,0.62,0.24,0.10*alpha))
		for j in 6:
			var to=Vector2.from_angle(0.26+j*PI/3)*(11-t*2)
			draw_colored_polygon(PackedVector2Array([CONTACT-to.orthogonal()*0.12,CONTACT+to,CONTACT+to.orthogonal()*0.12]),Color("fffbda"))
	for j in 15:
		var v=Vector2.from_angle(2.39*j-1.3)*(1+j%6*0.55)
		var a=CONTACT+v*(t+1)+Vector2(0,t*t*0.098)
		draw_line(a,a-v*alpha,Color(1,0.76,0.35,alpha),1.15*alpha)

func footer():
	draw_rect(Rect2(0,622,1280,98),INK)
	var count=LENGTH[stage]
	var step=1200.0/count
	for i in count:
		var c=Color("39404e")
		if stage==CUT and i>=2 and i<8:c=Color("66aeb9")
		if stage==CUT and i==STRIKE:c=Color("db674a")
		if i==age:c=GOLD
		draw_rect(Rect2(40+step*i,636,step-3,4 if i!=age else 8),c)
	label(Vector2(40,674),"A / D   移动       J / 左键   斜拔       1   待机       2   疾行       3   连续练习       T   木桩       F   刀光       Tab   放大       C   镜头对比",17)
	label(Vector2(40,704),"空格   暂停        ←  →   逐帧        S   慢放        M   声音        R   轮播        V   分镜演示        Esc   退出",16,DIM)
	label(Vector2(1000,702),("木桩" if target else "挥空")+"   ·   "+("刀光开" if glow else "刀光关")+"   ·   "+("静音" if muted else "有声"),16,GOLD)

func _draw():
	if zoom:
		# Magnify the same atlas cells; no secondary high-resolution poses.
		draw_rect(Rect2(0,0,1280,720),Color("111522d9"))
		draw_line(Vector2(112,484),Vector2(1168,484),Color("656473"),1)
		pos=Vector2(640-32*facing,484)
		unit=6.0
		pole()
		figure(pos,unit)
		draw_rect(Rect2(1018,99,190,114),Color("11131d88"))
		draw_rect(Rect2(1018,99,190,114),Color("555263"),false,1)
		label(Vector2(1030,124),court_label(),14,DIM)
		pos=Vector2(1113,190)
		unit=court_scale
		pole()
		figure(pos,unit)
	else:
		pos=(garden.transform * Vector2(x,425)).round()
		unit=court_scale
		pole()
		figure(pos,unit)
	draw_rect(Rect2(0,0,1280,62),INK)
	draw_colored_polygon(PackedVector2Array([Vector2(39,42),Vector2(63,14),Vector2(51,36)]),Color("e74b43"))
	label(Vector2(78,40),"斜拔",24,GOLD)
	label(Vector2(159,39),"DT 006.4     /     "+("动作放大   ×6" if zoom else court_label()),17,DIM)
	label(Vector2(750,39),("自动轮播" if automatic else "单项循环" if single>=0 else "手动练习")+"     ·     "+NAMES[stage]+"     %02d / %02d"%[age,LENGTH[stage]-1],18,PALE)
	label(Vector2(1108,39),("已暂停" if paused else "慢放   ×¼" if slow else "正常   ×1"),17,GOLD)
	footer()

