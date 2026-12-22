extends Node2D

func block(x: float, y: float, w: float, h: float, hex: String) -> void:
	draw_rect(Rect2(x,y,w,h), Color(hex))

func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 401
	block(0,0,1280,720,"080e1b")
	for x in range(0,1280,64):
		block(x,84,62,578,"141e30")
		block(x+5,86,52,572,"0b1424")
	for x in range(128,1160,128):
		for side in [-1,1]:
			var p := Vector2(x,400+side*238)
			for i in range(6,0,-1):
				draw_circle(p,i*19,Color(0.2,0.58,1,0.048))
			for j in [-1,0,1]:
				var h := 54 if j == 0 else 40
				block(x+j*14-4,p.y-h,8,h,"4a90b4")
				block(x+j*14-2,p.y-h,4,h,"bdeeff")
				block(x-20,p.y-23,40,3,"203c58")
	block(112,172,1056,456,"806348")
	block(114,174,1052,452,"0d1725")
	for row in 14:
		for col in 33:
			var x := 120+col*32
			var y := 180+row*32
			var w := 16 if col==32 else 32
			var h := 24 if row==13 else 32
			var c := Color("1b2b40").lightened(rng.randf_range(0,0.045))
			draw_rect(Rect2(x,y,w-1,h-1),c)
			block(x+2,y,w-4,1,"36485c")
			if rng.randf()<0.3:
				block(x+5,y+6,6,2,"192638")
	for y in [188,594]:
		block(126,y,1028,18,"31303c")
		for i in 64:
			block(130+i*16,y+7,5,5,"746048")
	for x in [190,1090]:
		for i in 8:
			draw_circle(Vector2(x,400),180-i*18,Color(0.2,0.6,1,0.019))
	var center := Vector2(640,400)
	for r in [80,87,144,159,164]:
		draw_arc(center,r,0,TAU,96,Color("645949"),2)
	for i in 48:
		var d := Vector2.from_angle(i*TAU/48)
		draw_line(center+d*148,center+d*155,Color("887353"),2)
		if i%6==0:
			var v := d.orthogonal()*26
			draw_polyline(PackedVector2Array([center+d*30,center+d*80+v,center+d*140,center+d*80-v,center+d*30]),Color("695c48"),2)
	for x in [85,1195]:
		for y in [210,390,570]:
			for b in [[-32,-72,64,130,"080f1d"],[-28,-69,56,122,"354860"],[-22,-62,44,110,"172538"],[-12,-62,6,110,"526781"],[4,-62,10,110,"344960"],[-34,36,68,10,"857357"],[-36,48,72,8,"3b4856"],[-32,-70,64,8,"ad905d"]]:
				block(x+b[0],y+b[1],b[2],b[3],b[4])
			for i in 7:
				draw_circle(Vector2(x,y),54-i*7,Color(0.27,0.73,1,0.09))
			block(x-3,y-21,6,39,"d0fbff")
			block(x-12,y-9,24,5,"d0fbff")

	block(0,82,1280,94,"060c19c9")
