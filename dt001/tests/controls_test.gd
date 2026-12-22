extends SceneTree
var r
func _initialize():
	call_deferred("run")

func key(code:int, down:=true):
	var e:=InputEventKey.new()
	e.keycode=code
	e.pressed=down
	r._input(e)

func click(code:int, down:=true):
	var e:=InputEventMouseButton.new()
	e.button_index=code
	e.pressed=down
	r._input(e)

func run():
	r=load("res://scenes/Blade.tscn").instantiate()
	root.add_child(r)
	r.set_physics_process(false)
	r.assist=false
	r.player.facing=Vector2.RIGHT
	key(KEY_J)
	key(KEY_J,false)
	r._handle_combat_input()
	assert(r.current_action=="A1" and r.mode=="keys")
	assert(r._within(r.player.position+Vector2(102,0),102))
	assert(not r._within(r.player.position-Vector2(50,0),102))
	assert(not r._within(r.player.position+Vector2(103,0),102))
	r._tick_player_action(0.23)
	key(KEY_J)
	key(KEY_J,false)
	r._handle_combat_input()
	assert(r.current_action=="A2")
	r._reset_arena()
	key(KEY_L)
	r._handle_combat_input()
	assert(r.current_action=="")
	r.player_energy=50
	click(1)
	r._physics_process(0.9)
	click(2)
	assert(r.injected and r.player_energy==50)
	click(1,false)
	r._handle_combat_input()
	assert(r.current_action=="Burst" and r.player_energy==10 and r.burst_range==340)
	r._reset_arena()
	r.player_energy=50
	key(KEY_J)
	r._physics_process(0.5)
	key(KEY_K)
	key(KEY_SPACE)
	r._handle_combat_input()
	assert(r.since_dash==0 and not r.held and r.player_energy==50)
	key(KEY_J)
	r.since_dash=0.08
	r._handle_combat_input()
	assert(r.thrust==0)
	r.since_dash=0.12
	r._handle_combat_input()
	assert(r.thrust>0)
	r._reset_arena()
	r.twin=false
	var e:=InputEventJoypadButton.new()
	e.button_index=JOY_BUTTON_X
	e.pressed=true
	r._input(e)
	assert(r.held and r.mode=="classic")
	e.pressed=false
	r._input(e)
	r._handle_combat_input()
	assert(r.current_action=="A1")
	r._reset_arena()
	r.twin=true
	var axis:=InputEventJoypadMotion.new()
	axis.axis=JOY_AXIS_TRIGGER_RIGHT
	axis.axis_value=1
	r._input(axis)
	assert(r.mode=="twin" and r.held)
	axis.axis_value=0
	r._input(axis)
	r._handle_combat_input()
	assert(r.current_action=="A1")
	r._reset_arena()
	r.guards[0].pos = r.player.position + Vector2(65,0)
	r.aim = Vector2.RIGHT
	r.thrust = 2
	r._tick_player_action(0.016)
	assert(r.guards[0].hp == 28 and r.next_step == 2)
	r._reset_arena()
	r.assist = true
	r.mode = "keys"
	r.guards[0].pos = r.player.position + Vector2(0,65)
	r.lock = true
	assert(r._direction() == Vector2.DOWN)
	r.guards.erase(r.guards[0])
	assert(r._direction().x > 0)
	r._reset_arena()
	key(KEY_J)
	r._physics_process(0.5)
	key(KEY_J,false)
	r._handle_combat_input()
	assert(r.current_action=="Burst" and r.burst_range==170 and r.player_energy==0)
	r._reset_arena()
	key(KEY_F9)
	assert(r.practice and r.player_energy==100 and r.guards.is_empty())
	key(KEY_J)
	for expected in [1,2,3]:
		r._physics_process([0,0.17,0.3,0.4][expected])
		assert(r._tier()==expected)
	key(KEY_K)
	assert(r.injected)
	key(KEY_J,false)
	r._handle_combat_input()
	r._tick_player_action(0.13)
	assert(r.slash_kind==7)
	key(KEY_F9)
	assert(not r.practice and r.guards.size()==2)
	key(KEY_SPACE)
	r._handle_combat_input()
	r.since_dash=0.31
	key(KEY_J)
	r._handle_combat_input()
	assert(r.thrust>0 and r.notice=="突进斩")
	print("Controls PASS")
	quit()
