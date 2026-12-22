extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var room=load("res://scenes/Arts.tscn").instantiate()
	root.add_child(room)
	room.set_physics_process(false)
	for kind in [1,2,3]:
		room._reset_arena()
		room.style=kind
		room.player_energy=40
		room.reserved=true
		room.reserved_time=1
		room.saved=Vector2.RIGHT
		room.pending="charge"
		room._handle_combat_input()
		room.boss.position=room.player.position-Vector2(145,0)
		room.guards[0].pos=room.player.position+Vector2(45,0)
		room._tick_player_action(0.13)
		assert(room.effects.size()==1 and room.player_energy==0)
		var fx=room.effects[0]
		if kind==1:
			assert(room.guards.size()==1 and room.enemy_hp<180)
		if kind==2:
			var hp=room.guards[0].hp
			room.guards[0].pos.x+=3
			room._resolve(fx)
			assert(room.guards[0].hp==hp and hp<34)
			room._physics_process(0.10)
			assert(fx.at.x>room.player.position.x)
		if kind==3:
			var point=room._blade(fx,0)
			assert(room._touch(fx,point) and not room._touch(fx,room.player.position))
			room.player.position.x+=75
			assert(room._blade(fx,0).x==point.x+75)
		room._reset_arena()
		assert(room.effects.is_empty())
		room.pending="charge"
		room.reserved_time=1
		room._handle_combat_input()
		room._tick_player_action(0.13)
		assert(room.effects.is_empty())
	print("Arts PASS")
	quit()
