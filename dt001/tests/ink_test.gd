extends SceneTree
var lab
func _initialize():
	call_deferred("run")

func key(k):
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	lab._input(e)

func step(n):
	for i in n:lab.advance()

func run():
	lab=load("res://scenes/InkLab.tscn").instantiate()
	root.add_child(lab)
	lab.set_process(false)
	lab.muted=true
	assert(lab.court_scale==1.2)
	assert((lab.garden.transform*Vector2(640,360)).is_equal_approx(Vector2(640,360)))
	for edge in [180,1100]:
		var px=(lab.garden.transform*Vector2(edge,425)).x
		assert(px>=64 and px<=1216)
	key(KEY_C)
	assert(lab.garden.transform.is_equal_approx(Transform2D.IDENTITY))
	key(KEY_C)
	assert(lab.court_scale==1.2 and lab.age==0)
	assert(lab.HERO.get_size()==Vector2(768,192))
	assert(lab.FX.get_size()==Vector2(1792,768))
	for i in 3:
		key(KEY_1+i)
		var ids={}
		for j in lab.LENGTH[i]:
			ids[lab.pose_id()]=true
			step(1)
		assert(ids.size()==[4,8,6][i])
		assert(lab.stage==i and lab.age==0)
	assert(lab.hits==0)
	key(KEY_SPACE)
	assert(lab.paused)
	key(KEY_LEFT)
	assert(lab.age==25 and lab.pose_id()==17)
	key(KEY_RIGHT)
	assert(lab.age==0)
	key(KEY_A)
	assert(lab.facing==-1)
	key(KEY_TAB)
	key(KEY_S)
	key(KEY_F)
	assert(lab.zoom and lab.slow and not lab.glow)
	key(KEY_R)
	key(KEY_T)
	assert(lab.stage==2)
	step(3)
	assert(lab.hits==0)
	step(1)
	assert(lab.hits==1 and lab.age==4)
	step(2)
	assert(lab.hits==1 and lab.age==4)
	step(22)
	assert(lab.hits==1 and lab.stage==0)
	var prev=lab.sheaths
	key(KEY_J)
	step(5)
	key(KEY_J)
	step(51)
	assert(lab.stage==0 and lab.hits==3 and lab.sheaths==prev+1)
	key(KEY_R)
	var x=lab.x
	step(108)
	assert(lab.stage==2 and lab.age==0)
	step(180)
	assert(lab.stage==2 and lab.facing==-1)
	step(72)
	assert(lab.x==x)
	key(KEY_V)
	step(360)
	assert(lab.target and lab.zoom and lab.slow and lab.age==0)
	step(28)
	assert(lab.stage==0 and lab.hits==4)
	print("PASS DT0064 4 idle / 8 run / 6 cut, 12 FX, mirror, queue, sheath, hit stop, demo")
	lab.free()
	quit()

