extends "res://scripts/encounter.gd"

const LINK := 0.38
var link_open := false
var practice := false
var pulse := 0.0
var notice := ""
var notice_left := 0.0
var slash := 0.0
var slash_kind := 0
var slash_dir := Vector2.RIGHT
var slash_pos := Vector2.ZERO
var mode := "mouse"
var twin := false
var pad := 0
var cycling := false
var lock := false
var assist := true
var focus: Dictionary = {}
var reserved := false
var reserved_time := 0.0
var held := false
var charging := 0.0
var injected := false
var pending := ""
var buffered_time := 0.0
var aim := Vector2.RIGHT
var saved := Vector2.RIGHT
var combo_time := 0.0
var next_step := 1
var thrust := 0.0
var thrust_bonus := false
var source := ""
var binds := {"mouse":[1,2,KEY_SPACE,MOUSE_BUTTON_MIDDLE],"keys":[KEY_J,KEY_K,KEY_SPACE,KEY_TAB],"classic":[JOY_BUTTON_X,JOY_BUTTON_Y,JOY_BUTTON_A,104],"twin":[105,JOY_BUTTON_RIGHT_SHOULDER,104,JOY_BUTTON_RIGHT_STICK]}
var attacker: Dictionary = {}
var checking_guard: Dictionary = {}
var axes := {}
var mapping := -1
var settings := ConfigFile.new()
const FILE := "user://blade.cfg"

func room_title() -> String:
	return "DT-004.4  /  " + super()

func _ready() -> void:
	if settings.load(FILE)==OK:
		twin = settings.get_value("pad","twin",false)
		assist = settings.get_value("pad","assist",true)
		for device in binds:
			binds[device] = settings.get_value("controls",device,binds[device]).duplicate()
	_save()
	super()

func _reset_arena() -> void:
	super()
	link_open=false
	pulse=0
	notice_left=0
	slash=0
	if practice:
		player_energy=100
		guards.clear()
		boss.position=player.position+Vector2(145,0)
	hold_to_combo = false
	burst_range = 170
	dash_requested = false
	since_dash = 3
	_clear_press()
	next_step = 1
	combo_time = 0
	thrust = 0
	thrust_bonus = false
	lock = false
	focus = {}
	attacker={}
	_show_banner("F9 进入练习 · 长按攻击蓄力 · 满 40 能量按剑技注入")

func _clear_press() -> void:
	held = false
	reserved = false
	reserved_time = 0
	source = ""
	charging = 0
	pending = ""
	injected = false
	queued = ""

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
		_clear_press()
		dash_requested = false

func _save() -> void:
	settings.set_value("pad","twin",twin)
	settings.set_value("pad","assist",assist)
	for device in binds:
		settings.set_value("controls",device,binds[device].duplicate())
	settings.save(FILE)

func _input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		if mapping<0 and e.relative.length()>2 and not held:
			mode = "mouse"
		return
	var code := -1
	var device := mode
	var down := false
	if e is InputEventKey:
		if e.echo:
			return
		code = e.keycode
		down = e.pressed
		if down and code==KEY_F9:
			practice=not practice
			mapping=-1
			_reset_arena()
			_show_banner("练习 · 能量自动补满 · F9 返回战斗" if practice else "实战")
			return
		if down and code==KEY_F6 and mapping<0:
			mapping=-1
			twin = not twin
			mode = "twin" if twin else "classic"
			_clear_press()
			_save()
			return
		if down and code==KEY_F7 and mapping<0:
			assist = not assist
			_save()
			return
		if down and code==KEY_F8:
			if mapping>=0 and settings.has_section_key("controls",mode):
				binds[mode]=settings.get_value("controls",mode).duplicate()
			mapping = 0 if mapping<0 else -1
			_clear_press()
			return
		if code in binds["keys"] and (mode!="mouse" or code not in binds.mouse):
			device = "keys"
		elif code in binds.mouse:
			device = "mouse"
		elif code in [KEY_W,KEY_A,KEY_S,KEY_D] and mode in ["classic","twin"]:
			mode = "keys"
	elif e is InputEventMouseButton:
		code = e.button_index
		down = e.pressed
		device = "mouse"
	elif e is InputEventJoypadButton or e is InputEventJoypadMotion:
		pad = e.device
		device = "twin" if twin else "classic"
		if e is InputEventJoypadMotion:
			if e.axis<4:
				if lock and e.axis>=2:
					if not cycling and absf(e.axis_value)>0.65:
						focus={}
						cycling=true
					elif _stick(2).length()<0.25:
						cycling=false
				if mapping<0 and absf(e.axis_value)>0.35 and not held:
					mode = device
				return
			code = 100 + e.axis
			down = e.axis_value > 0.45
			if axes.get(code,false)==down:
				return
			axes[code]=down
		else:
			code = e.button_index
			down = e.pressed
	else:
		return
	if mapping>=0:
		if e is InputEventMouseButton and code in [4,5,6,7]:
			return
		if down and ((mode=="keys" and e is InputEventKey) or (mode=="mouse" and (e is InputEventMouseButton or e is InputEventKey)) or (mode in ["classic","twin"] and device==mode and not e is InputEventKey)):
			if e is InputEventKey and code in [KEY_W,KEY_A,KEY_S,KEY_D,KEY_ESCAPE,KEY_R,KEY_T,KEY_H,KEY_F1,KEY_F2,KEY_F3,KEY_F4,KEY_F5]:
				return
			var old: int = binds[mode].find(code)
			if old>=0:
				binds[mode][old]=binds[mode][mapping]
			binds[mode][mapping]=code
			mapping+=1
			if mapping==4:
				mapping=-1
				_save()
		return
	var token := e.get_class()+str(code)
	if not down and token==source and held:
		_release()
		return
	if down and (won or defeat) and device in ["classic","twin"] and code==JOY_BUTTON_START:
		_reset_arena()
		return
	if not down or won or defeat or not state.player_can_act:
		return
	var index: int = binds[device].find(code)
	if index<0:
		return
	mode=device
	match index:
		0:
			if held or rush>0 or thrust>0 or pending=="charge":
				return
			if (link_open and since_dash<LINK) or dash_requested or counter_left>0:
				queued="attack"
			else:
				held=true
				source=token
				charging=0
		1:
			link_open=false
			if held:
				if charging>=0.16 and (player_energy>=40 or infinite_energy):
					injected=true
					pulse=0.24
					_sound(810,0.42,false)
					_sound(270,0.42,false)
				else:
					_note("能量不足 %d / 40" % player_energy if charging>=0.16 else "等亮起后再注入")
			else:
				if pending=="charge":
					return
				pending="spell"
				buffered_time=0.32
				saved=_direction()
		2:
			dash_requested=true
		3:
			lock=not lock
			focus={}

func _move_input() -> Vector2:
	if mode in ["classic","twin"]:
		return _stick(0)
	return Input.get_vector("move_left","move_right","move_up","move_down")

func _stick(axis: int) -> Vector2:
	var v := Vector2(Input.get_joy_axis(pad,axis),Input.get_joy_axis(pad,axis+1))
	return v.limit_length() if v.length()>0.24 else Vector2.ZERO

func _direction() -> Vector2:
	var v := _move_input()
	if mode=="mouse":
		v=get_global_mouse_position()-player.position
		if v.length()<6:
			v=player.facing
	elif mode in ["classic","twin"] and _stick(2)!=Vector2.ZERO:
		v=_stick(2)
	v=v.normalized()
	if not lock and (mode=="mouse" or not assist or (since_dash<DASH_TIME and v!=Vector2.ZERO)):
		return player.facing if v==Vector2.ZERO else v
	if lock and not focus.is_empty() and (focus.has("boss") or guards.has(focus)):
		return player.position.direction_to(boss.position if focus.has("boss") else focus.pos)
	var best := INF
	var result := v
	for target in guards + [{"boss":true}]:
		var diff: Vector2 = (boss.position if target.has("boss") else target.pos)-player.position
		if v!=Vector2.ZERO and v.dot(diff.normalized()) < (0.45 if lock else 0.97):
			continue
		if diff.length()<best:
			best=diff.length()
			result=diff.normalized()
			if lock:
				focus=target
	return player.facing if result==Vector2.ZERO else result

func _release() -> void:
	held=false
	source=""
	saved=_direction()
	reserved = injected
	reserved_time = charging
	injected = false
	charging = 0
	pending="charge" if reserved_time>=0.16 else "tap"
	buffered_time=0.35

func _handle_combat_input() -> void:
	if hit_stop_remaining>0 or rush>0 or thrust>0:
		return
	if dash_requested:
		dash_requested=false
		_try_dash(_move_input())
		if since_dash==0:
			link_open=true
			combo_time=0
			thrust_bonus=false
			held=false
			charging=0
			injected=false
			pending=""
	if not state.player_can_act:
		_clear_press()
		return
	if queued=="attack":
		if counter_left>0:
			link_open=false
			if since_dash>=DASH_TIME and current_action=="":
				queued=""
				_start_counter()
			return
		if since_dash < PERFECT + 0.001:
			return
		queued=""
		if state.player_stability<=10:
			_note("稳定不足 · 突进需 10")
			return
		if (link_open or since_dash<DASH_TIME) and since_dash<LINK:
			link_open=false
			_note("突进斩")
			_sound(370,0.16,true)
			state.player_stability-=10
			thrust=maxf(0,220-player.position.distance_to(dash_start))
			aim=_direction()
			origin=player.position
			since_dash=maxf(since_dash,DASH_TIME)
			return
	if since_dash<DASH_TIME or current_action!="" or recovery_remaining>0 or pending=="":
		return
	var command := pending
	pending=""
	aim=saved
	player.facing=aim
	if command=="tap":
		var step := next_step if combo_time>0 else 1
		if spell_reentry_remaining>0:
			step=3
			spell_reentry_remaining=0
			if spell_mode=="B":
				_begin_reentry_dash()
				reentry_target=player.position+aim*minf(144,maxf(0,player.position.distance_to(boss.position)-84))
				return
		_start_next_attack(step)
	elif command=="spell":
		_request_skill("Spell",20,8,Config.SPELL_INTERACTION_RANGE)
		if current_action=="Spell":
			spell_projectile_direction=aim
			spell_projectile_position=player.position+aim*25
	else:
		var tier := 3 if reserved_time>=0.85 else (2 if reserved_time>=0.45 else 1)
		injected = reserved
		burst_range=340 if injected else (135 if tier==1 else 170)
		_request_skill("Burst",40 if injected else 0, [0,12,19,26][tier]+(16 if injected else 0),burst_range)
		burst_windup=0.12
		action_duration=0.36
	reserved = false
	injected=false

func _start_next_attack(forced_step: int=0) -> void:
	var before := player.position
	super(forced_step)
	player.position=before
	player.facing=aim
	action_duration=[0.0,0.22,0.20,0.28,0.40][combo_step]

func _within(p: Vector2,radius: float) -> bool:
	var diff:=p-player.position
	return diff.length()<=radius and (diff.length()<1 or aim.dot(diff.normalized())>=(-0.3 if combo_step==3 else 0.34))

func _tick_player_action(delta: float) -> void:
	if rush>0 and not attacker.is_empty():
		if not guards.has(attacker):
			rush=0
			return
		var to_enemy: Vector2=player.position.direction_to(attacker.pos)
		player.position=player.position.move_toward(attacker.pos-to_enemy*55,delta*2100)
		rush=maxf(0,rush-delta)
		trail=0.16
		if rush==0 and player.position.distance_to(attacker.pos)<=basic_range:
			attacker.hp-=24
			_impact(attacker.pos,true)
			if attacker.hp<=0:
				guards.erase(attacker)
			counter_left=0
			hit_stop_remaining=0.09
		return
	if thrust>0:
		var step:=minf(thrust,delta*1100)
		player.position+=aim*step
		thrust-=step
		trail=0.16
		if thrust<=0:
			_cut(5)
			_cleave(basic_range,6)
			var boss_hit: bool = _within(boss.position,basic_range) and state.boss_stability>0
			if boss_hit:
				state.resolve_pressure("Boss","Dash",6,"突进")
			if boss_hit or guard_hit:
				next_step=2
				combo_time=0.40
				thrust_bonus=true
			else:
				recovery_remaining=0.16
		return
	var prev_hit:=action_hit
	var prev_action:=current_action
	var step_before:=combo_step
	super(delta)
	if not prev_hit and action_hit and (step_before>0 or prev_action=="Burst"):
		_cut(step_before if step_before>0 else (7 if burst_range>170 else 6))
	if step_before>0 and current_action=="" and state.player_can_act:
		next_step=step_before%4+1
		combo_time=0.36
		recovery_remaining=0.0 if step_before<4 else 0.12
		state.set_exposure("Normal")
		state.boss_recovery_locked=false

func _basic_rewards(data: Dictionary) -> void:
	action_pressure=roundf(float(data.pressure)*0.85)
	player_energy=mini(100,player_energy+int(data.energy))
	if thrust_bonus and combo_step in [2,3]:
		state.player_stability=minf(100,state.player_stability+5)
		if combo_step==3:
			thrust_bonus=false

func _update_facing() -> void:
	var v:=_move_input()
	if since_dash<DASH_TIME:
		player.facing=dash_dir
	elif rush>0:
		player.facing=player.position.direction_to(boss.position if attacker.is_empty() else attacker.pos)
	elif current_action!="" or thrust>0:
		player.facing=aim
	else:
		var speed:=1.0 if state.player_can_move else 0.0
		if held and state.player_can_act:
			speed=0.25 if charging>=0.85 else (0.4 if charging>=0.45 else 0.65)
			player.facing=_direction()
		elif v!=Vector2.ZERO:
			player.facing=v.normalized()
		player.position+=v*Config.PLAYER_SPEED*speed*get_physics_process_delta_time()
	var bounds:=Config.ARENA_RECT.grow(-24)
	player.position=player.position.clamp(bounds.position,bounds.end)
	boss.facing=boss.position.direction_to(player.position)

func _physics_process(delta: float) -> void:
	pulse=maxf(0,pulse-delta)
	notice_left=maxf(0,notice_left-delta)
	slash=maxf(0,slash-delta)
	if practice:
		player_energy=100
		enemy_hp=MAX_HP
		won=false
	if mapping>=0:
		hud_script.queue_redraw()
		return
	hold_to_combo=false
	if not defeat and not won and hit_stop_remaining<=0:
		if held and current_action=="" and since_dash>=DASH_TIME:
			var old:=_tier()
			charging+=delta*(2 if state.boss_opportunity_remaining>0 else 1)
			if old!=_tier():
				pulse=0.21
				_sound([0,330,495,660][_tier()],0.26,false)
		combo_time=maxf(0,combo_time-delta)
		if combo_time==0 and current_action=="":
			thrust_bonus=false
		buffered_time-=delta
		if buffered_time<0 and pending!="":
			pending=""
			injected=false
			charging=0
	super(delta)

func _draw() -> void:
	super()
	if not is_node_ready():
		return
	var p: Vector2=player.position
	var d:=_direction()
	var c:=_color()
	_fx(p,d,c)
	if held and charging>=0.16:
		var tier := 3 if charging >= 0.85 else (2 if charging >= 0.45 else (1 if charging >= 0.16 else 0))
		draw_string(font,p+Vector2(-68,-66),("已注入  " if injected else "")+["","一段","二段","满蓄 · 松开斩"][tier],HORIZONTAL_ALIGNMENT_LEFT,-1,19,c)
		if injected and has_method("_touch") and get("style") in [1,3]:
			draw_arc(p,170 if get("style")==1 else 112,0,TAU,80,Color(c,0.6),2)
		else:
			draw_line(p+d*26,p+d*(340 if injected else (135 if charging<0.45 else 170)),Color(c,0.6),2)
		draw_arc(p,33,-PI/2,-PI/2+TAU*minf(1,charging/0.85),48,c,4)
	if mode=="mouse":
		draw_arc(get_global_mouse_position(),8,0,TAU,5,c,2)
	if lock and not focus.is_empty():
		var marker: Vector2 = boss.position if focus.has("boss") else focus.pos
		draw_arc(marker, 36, 0, TAU, 4, Color("ffbe86"),2)
		draw_arc(p+d*45,7,0,TAU,4,Color("ff6283"),3)

func _on_break_started(actor: String) -> void:
	if actor=="Player":
		_clear_press()
		thrust=0
		combo_time=0
	super(actor)

func _tick_guard(g: Dictionary, delta: float) -> void:
	checking_guard=g
	super(g,delta)
	checking_guard={}

func _evaded() -> bool:
	var was:=refunded
	var result:=super()
	if not was and refunded:
		attacker=checking_guard
	return result

func _counter_point() -> Vector2:
	return attacker.pos if guards.has(attacker) else boss.position

func _start_counter() -> void:
	if not guards.has(attacker):
		attacker={}
		super()
	elif player.position.distance_to(attacker.pos)<=340:
		origin=player.position
		rush=0.14

func _tick_spell_projectile(delta: float) -> void:
	if spell_projectile_active:
		var dest:=spell_projectile_position+spell_projectile_direction*Config.PROJECTILE_SPEED*delta
		for g in guards:
			if Geometry2D.get_closest_point_to_segment(g.pos,spell_projectile_position,dest).distance_to(g.pos)<=23:
				g.hp-=8
				_impact(g.pos,false)
				if g.hp<=0:
					guards.erase(g)
				spell_projectile_active=false
				return
	super(delta)

func _can_player_recover() -> bool:
	return not held and thrust<=0 and rush<=0 and super()

func _key_name(code: int) -> String:
	if mode=="mouse" and code>=0 and code<10:
		return ["","左键","右键","中键","滚上","滚下","滚左","滚右","侧键1","侧键2"][code]
	if mode in ["classic","twin"]:
		return {0:"A",1:"B",2:"X",3:"Y",8:"R3",9:"LB",10:"RB",104:"LT",105:"RT"}.get(code,"#"+str(code))
	return OS.get_keycode_string(code)

func control_hint() -> String:
	var labels: Array=[]
	for code in binds[mode]:
		labels.append(_key_name(code))
	return str({"mouse":"鼠标","keys":"键盘","classic":"手柄","twin":"双摇杆"}[mode])+"   %s 攻击    %s 剑技    %s 闪避    %s 锁定" % labels

func _tick_boss(delta:float)->void:
	if not practice:
		super(delta)

func _tier()->int:
	return 3 if charging>=0.85 else (2 if charging>=0.45 else (1 if charging>=0.16 else 0))

func _color()->Color:
	if injected:
		return Color("ff465e")
	return [Color("ffe5b4"),Color("67eaff"),Color("be95ff"),Color("ffd25c")][_tier()]

func _note(msg:String)->void:
	notice=msg
	notice_left=0.48

func _sound(hz:float,seconds:float,swish:bool)->void:
	if DisplayServer.get_name()=="headless":
		return
	var data:=PackedByteArray()
	var size:=int(seconds*22050)
	data.resize(size*2)
	for i in size:
		var f:=float(i)/size
		var a:=TAU*hz*i/22050.0
		var sound:=sin(a)+0.4*sin(2.01*a)+0.18*sin(3*a)
		if swish:
			sound=sin(a*(1.4-0.6*f))+0.55*sin(a*8.3+sin(a*13)*14)
		data.encode_s16(i*2,int(sound*5200*minf(1,f*35)*pow(1-f,2)))
	var wave:=AudioStreamWAV.new()
	wave.mix_rate=22050
	wave.format=AudioStreamWAV.FORMAT_16_BITS
	wave.data=data
	var speaker:=AudioStreamPlayer.new()
	add_child(speaker)
	speaker.stream=wave
	speaker.finished.connect(speaker.queue_free)
	speaker.play()

func _cut(kind:int)->void:
	slash_kind=kind
	slash_dir=aim
	slash_pos=player.position
	slash=0.19
	_sound([0,510,630,390,175,480,230,110][kind],0.21,true)

func _fx(p:Vector2,d:Vector2,c:Color)->void:
	if practice:
		draw_string(font,Vector2(330,610),"练习  ·  F9 返回实战     闪避后立刻按攻击 → 突进斩",0,-1,18,Color.WHITE)
	if held and _tier()>0:
		for i in 18:
			var u:=fposmod(charging*1.9+i*0.618,1.0)
			var ray:=Vector2.from_angle(i*2.4+charging*1.6)
			draw_line(p+ray*(18+u*55),p+ray*(25+u*58),Color(c,1-u),2,true)
		for i in 4:
			draw_circle(p,29+i*6,Color(c,0.055))
		draw_arc(p,30+80*pulse,0,TAU,56,Color(c,clampf(pulse*4,0,1)),3,true)
		if injected:
			draw_arc(p,41,-elapsed*6,TAU-elapsed*6,6,c,3,true)
			draw_line(p-d*35,p+d*35,Color.WHITE,2)
		elif player_energy>=40:
			draw_string(font,p+Vector2(-48,59),"剑技可注入",0,-1,16,c)
	elif notice_left>0:
		draw_string(font,p+Vector2(-50,-52),notice,0,-1,18,Color("ffe687"))
	elif link_open and since_dash<LINK and counter_left<=0:
		draw_string(font,p+Vector2(-52,-56),"攻击 → 突进",0,-1,16,Color("80f5ff"))
	if slash<=0 or (has_method("paint_enemy") and slash_kind in [1,2,3,4]):
		return
	var fade:=slash/0.19
	var tint:=Color("ff3d56") if slash_kind in [4,7] else (Color("ffd373") if slash_kind==6 else Color("92ebff"))
	var radius:=float(burst_range) if slash_kind>=6 else 98.0
	var sweep:=1.83 if slash_kind==3 else 1.19
	for i in 35:
		var u:=float(i)/35
		var a:=slash_dir.angle()-sweep+2*sweep*u
		var width:=sin(PI*u)*fade*(19 if slash_kind>=6 else 11)
		var r:=radius*(1-0.17*fade)
		draw_arc(slash_pos,r,a,a+2*sweep/35,3,Color(tint,fade*0.68),maxf(0.1,width),true)
		draw_arc(slash_pos,r+width*0.4,a,a+2*sweep/35,3,Color(Color.WHITE,fade),2,true)
	var ray:=slash_dir.rotated([0,0.04,-0.6,0.67,0.51,0,-0.22,0][slash_kind])
	draw_line(slash_pos-ray*20,slash_pos+ray*radius,Color(tint,fade),4*fade,true)
