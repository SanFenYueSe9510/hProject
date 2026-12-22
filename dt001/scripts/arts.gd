extends "res://scripts/blade.gd"

const ARTS := ["居合","回旋斩","剑气龙卷","环绕刀刃"]
var style := 0
var cast := 0
var effects: Array[Dictionary] = []

func room_title() -> String:
	return "DT-004.5  /  %s   ·   首领 %d   护卫 %d" % [("胜利 · R 重开" if won else ARTS[style]),enemy_hp,guards.size()]

func _reset_arena() -> void:
	super()
	effects.clear()
	cast=0
	if practice:
		for offset in [Vector2(-110,0),Vector2(70,-90),Vector2(76,98),Vector2(307,0)]:
			guards.append({pos=player.position+offset,ranged=offset.y<0,hp=26.0,delay=0.0,wind=0.0})
	for i in guards.size():
		guards[i].id=i
	_show_banner("1 居合   2 回旋斩   3 剑气龙卷   4 环绕刀刃   ·   F9 练习")

func _tick_guard(g:Dictionary,dt:float)->void:
	if not practice:
		super(g,dt)

func _input(e:InputEvent)->void:
	if mapping<0 and not won and not defeat:
		var pick := -1
		if e is InputEventKey and e.pressed and not e.echo and e.keycode>=KEY_1 and e.keycode<=KEY_4:
			pick=e.keycode-KEY_1
		if e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_DPAD_RIGHT:
			pick=(style+1)%4
		if pick>=0:
			style=pick
			_show_banner(ARTS[style]+" · 长按攻击，亮起后按剑技注入，再松开攻击")
			return
	super(e)

func _request_skill(skill:String,cost:int,pressure:float,reach:float)->void:
	super(skill,cost,pressure,reach)
	if skill=="Burst" and current_action=="Burst":
		cast=style if cost==40 else 0

func _tick_skill()->void:
	if cast==0 or current_action!="Burst":
		super()
		return
	if action_hit or action_elapsed<burst_windup:
		return
	action_hit=true
	var fx:Dictionary={kind=cast,at=player.position,dir=aim,age=0.0,power=action_pressure,hit={},life=[0,0.34,1.25,3.2][cast]}
	effects.append(fx)
	_sound([0,205,330,495][cast],0.36,true)
	_note(ARTS[cast])
	_resolve(fx)

func _cut(kind:int)->void:
	if kind==7 and cast!=0:
		return
	super(kind)

func _blade(fx:Dictionary,i:int)->Vector2:
	return player.position+Vector2.from_angle(fx.age*5.3+i*TAU/3)*112

func _touch(fx:Dictionary,target:Vector2)->bool:
	if fx.kind==3:
		for i in 3:
			if target.distance_to(_blade(fx,i))<=32:
				return true
		return false
	return target.distance_to(fx.at)<= (170 if fx.kind==1 else 81)

func _resolve(fx:Dictionary)->void:
	for g in guards.duplicate()+[{"boss":true,"pos":boss.position}]:
		var is_boss:bool=g.has("boss")
		var id:String="boss" if is_boss else str(g.id)
		if fx.age<fx.hit.get(id,0.0) or not _touch(fx,g.pos):
			continue
		var factor:float=[0,0.85,0.27,0.15][fx.kind]
		if is_boss and state.boss_stability<=0 and state.boss_opportunity_remaining<=0:
			continue
		fx.hit[id]=fx.age+[0,1.0,0.20,0.32][fx.kind]
		if is_boss:
			state.resolve_pressure("Boss",ARTS[fx.kind],fx.power*factor,"注入剑技")
		else:
			g.hp-=fx.power*factor*1.25
			_impact(g.pos,true)
			if g.hp<=0:
				guards.erase(g)

func _physics_process(dt:float)->void:
	if not defeat and not won and mapping<0 and hit_stop_remaining<=0:
		for fx in effects.duplicate():
			fx.age+=dt
			if fx.age>=fx.life:
				effects.erase(fx)
				continue
			if fx.kind==2:
				fx.at+=fx.dir*dt*300
			if fx.kind!=1:
				_resolve(fx)
			if won:
				_show_banner("胜利 · R 再战")
				break
	super(dt)

func _draw()->void:
	super()
	if not is_node_ready():
		return
	if not has_method("paint_enemy"):
		draw_string(font,Vector2(125,649),"1  居合      2  回旋斩      3  剑气龙卷      4  环绕刀刃       |       手柄方向键 → 切换      ·      注入消耗 40",0,-1,16,Color("ffe4ae"))
	for fx in effects:
		var t:float=fx.age/fx.life
		var fade:=minf(1,(1-t)*5)
		var col:Color=[Color.WHITE,Color("ff9958"),Color("5cf4de"),Color("c4a0ff")][fx.kind]
		for i in 3:
			var a:float=fx.age*(5.3 if fx.kind==3 else 15.0)+i*TAU/3
			if fx.kind==3:
				var p:=_blade(fx,i)
				var v:=Vector2.from_angle(a)
				draw_arc(player.position,112,a-1.2,a,24,Color(col,0.45*fade),4,true)
				draw_colored_polygon(PackedVector2Array([p-v*7,p+v.orthogonal()*30,p+v*7,p-v.orthogonal()*12]),Color(col,fade))
				draw_line(p,p+v.orthogonal()*28,Color(Color.WHITE,fade),3,true)
			else:
				for j in 7:
					var r:=170.0-t*14-j*3 if fx.kind==1 else 78.0-j*8
					var center:Vector2=fx.at+Vector2(0,j*7-21) if fx.kind==2 else fx.at
					var line:=PackedVector2Array()
					for k in 25:
						var point:=Vector2.from_angle(a+j*0.29+k*0.081)*r
						if fx.kind==2:
							point.y*=0.58
						line.append(center+point)
					draw_polyline(line,Color(Color.WHITE if j==0 else col,fade*(1-j*0.125)),3,true)
