extends SceneTree
func _initialize():
	call_deferred("check")
func check():
	var lab=load("res://scenes/ImpactLab.tscn").instantiate()
	root.add_child(lab)
	lab.set_process(false)
	lab.muted=true
	lab.x=370
	lab.attack()
	for i in 28:lab.advance()
	assert(lab.count==0 and lab.note=="挥空" and lab.stopped==0)
	lab.reset_room()
	lab.attack()
	for i in 3:
		var k=lab.stage
		lab.attack()
		while lab.stage==k:lab.advance()
	for i in 60:lab.advance()
	assert(lab.count==4 and lab.stage==4)
	lab.reset_room()
	lab.demo=true
	for i in 418:lab.advance()
	print("demo hits: ",lab.count)
	assert(lab.count==8 and lab.sheath_count==3)
	lab.reset_room()
	lab.demo=false
	lab.attack()
	for i in 4:lab.advance()
	assert(lab.count==0)
	lab.advance()
	assert(lab.count==1)
	for i in 25:lab.advance()
	lab.attack()
	assert(lab.stage==1 and lab.sheath_count==0)
	for i in 65:lab.advance()
	assert(lab.sheathed and lab.sheath_count==1)
	print("PASS impact")
	quit()

