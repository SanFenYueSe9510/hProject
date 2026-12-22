extends RefCounted

const INK := Color("100f21")
const COAT := Color("353045")
const STEEL := Color("8d9bae")
const SILVER := Color("edf6ff")
const GOLD := Color("edb969")
const RED := Color("cf2b45")
const WINE := Color("67152f")

static func stroke(n: Node2D, a: Vector2, b: Vector2, c: Color, w: float) -> void:
	n.draw_line(a,b,INK,w+3)
	n.draw_line(a,b,c,w)

static func pose(n: Node2D, pos: Vector2, face: Vector2, move: String, t: float, clock: float) -> void:
	var side := -1.0 if face.x < -0.01 else 1.0
	var dir := Vector2(absf(face.x),face.y)
	var back := dir.y < -0.4
	var phase := clock*15
	var walk := sin(phase) if move in ["Walk","Stride"] else 0.0
	var lift := absf(walk)*3
	var low := 0.0
	var lean := 2.0 + absf(walk)*4
	var spread := 11.0
	var angle := 2.75
	var reach := 0.0
	var cut := smoothstep(0.39,0.59,t)
	var load_up := smoothstep(0,0.23,t)
	var weight := smoothstep(0.32,0.54,t)*(1-smoothstep(0.7,1,t))
	var edge := Color("b4edff")
	var attack := true
	if move=="Charge":
		low=7
		lean=8
	var reverse := false
	match move:
		"A1":
			angle = 2.75 + 1.18*load_up + 2.56*cut
			lean += 15*weight
			low = 5*weight
			reach = 14*weight
		"A2":
			angle = 0.20 + 0.69*load_up - 1.85*cut
			lean += 5*weight
			low = 2*cut
			reach = 12*weight
			reverse = true
		"A3":
			angle = 1.8 - 0.3*load_up - 3.1*cut
			low = 7*(1-cut)
			lift = 14*weight
			lean += 6*weight
			reverse = true
		"A4", "Burst":
			angle = -1.4 - 0.94*load_up + 3.36*cut
			lean += 11*cut
			low = 12*cut
			reach = 9*cut
			edge = Color("ff4159")
		"Dash", "Reentry", "Rush":
			low = 9
			lean = 14
			angle = 2.98 if move=="Dash" else -0.13
			reach = 14 if move!="Dash" else 0
			attack = false
		"Break", "Hurt":
			low = 13 if move=="Break" else 4
			lean = 7 if move=="Break" else -8
			angle = 0.96
			attack = false
		"Spell":
			angle = -0.2
			reach = 14
			edge = Color("bea0ff")
		_:
			attack = false
	if attack:
		spread += 8*weight
		angle = lerpf(angle,2.75+TAU*roundf((angle-2.75)/TAU),smoothstep(0.77,1,t))
	n.draw_set_transform(pos+Vector2(0,23),0,Vector2(1,0.26))
	n.draw_circle(Vector2.ZERO,21,Color("050913aa"))
	n.draw_set_transform(pos,0,Vector2(side,1))
	var hip := Vector2(0,2+low-lift)
	var shoulder := hip+Vector2(lean,-17+low*0.35+sin(clock*3))
	var head := shoulder+Vector2(2,-10)
	for i in [-1,1]:
		var foot: Vector2 = Vector2(i*spread,23-lift)+dir*i*walk*11
		foot.y -= maxf(0,walk*i)*8
		if move=="A3" and i==1:
			foot.y -= lift
		var knee := hip.lerp(foot,0.5)+Vector2(4+low*0.4,0)
		stroke(n,hip,knee,COAT,8)
		stroke(n,knee,foot,Color("805655"),6)
		n.draw_line(foot-Vector2(3,1),foot+Vector2(6,1),INK,5)
		n.draw_line(knee,knee+Vector2(4,1),STEEL,3)
	for strand in 2:
		var a := shoulder
		for i in range(1,10):
			var b := shoulder+Vector2(-i*(4.3+lean*0.1),sin(clock*6-i*0.67+strand)*i*0.53+i*(strand*0.9+0.35)-lean*i*0.083)
			if absf(dir.x)<0.2 and move=="Walk":
				b.x += i*3
				b.y -= dir.y*i*3
			n.draw_line(a,b,WINE if strand else RED,8-i*0.67)
			a = b
	stroke(n,hip+Vector2(-4,7),shoulder,COAT,15)
	n.draw_line(shoulder+Vector2(6,1),hip+Vector2(-6,0),Color("976547"),3)
	n.draw_line(hip-Vector2(9,0),hip+Vector2(8,-2),GOLD,3)
	var hand := shoulder + Vector2(6,10)+dir*reach
	if attack:
		hand += Vector2.from_angle(angle)*7
	if move=="Dash":
		hand = hip-Vector2(6,2)
	stroke(n,shoulder+Vector2(4,2),hip+Vector2(-12,2),COAT,5)
	stroke(n,shoulder,hand,STEEL,6)
	n.draw_circle(shoulder-Vector2(4,0),7,STEEL)
	n.draw_arc(shoulder-Vector2(4,0),7,PI,TAU,8,SILVER,2)
	n.draw_line(shoulder-Vector2(7,4),shoulder+Vector2(9,-2),RED,6)
	n.draw_circle(head,9,INK)
	n.draw_circle(head,8,Color("eab393"))
	n.draw_rect(Rect2(head+Vector2(2,0),Vector2(6,2)),INK)
	n.draw_circle(head+Vector2(-2,-5),8,SILVER)
	for j in 5:
		var root := head+Vector2(3-j*2,-11+j*2)
		n.draw_line(root+Vector2(4,1),root+Vector2(-12-j,2+j),SILVER if j<3 else STEEL,4)
	if back:
		n.draw_circle(head,8,STEEL)
		n.draw_line(head-Vector2(7,3),head+Vector2(6,-6),SILVER,4)
	if attack or move=="Rush":
		angle += dir.angle()*0.78
	if move in ["Sheath","Stride","Charge"]:
		var hilt:=hip+Vector2(7,-3)
		stroke(n,hip+Vector2(2,-1),hip+Vector2(-30,10),COAT,4)
		stroke(n,hilt-Vector2(6,-2),hilt+Vector2(8,-3),WINE,3)
		n.draw_line(hilt-Vector2(5,3),hilt-Vector2(2,-7),GOLD,2)
		if move=="Charge":
			stroke(n,shoulder,hilt,STEEL,5)
			n.draw_circle(hilt,3,Color.WHITE)
		n.draw_set_transform(Vector2.ZERO)
		return
	var blade := Vector2.from_angle(angle)
	var cross := blade.orthogonal()
	if attack and t>0.32 and t<0.76:
		for i in 14:
			var a := angle + (1 if reverse else -1)*i*0.105
			var c := edge
			c.a = (1-i/14.0)*(1-smoothstep(0.59,0.76,t))
			n.draw_arc(hand,43,a-0.06,a+0.06,3,c,6-i*0.36,true)
	stroke(n,hand-blade*6,hand+blade*7,Color("794636"),3)
	var guard := hand+blade*6
	n.draw_line(guard-cross*6,guard+cross*6,GOLD,3)
	n.draw_colored_polygon(PackedVector2Array([guard-cross*2,hand+blade*46,guard+cross*3]),SILVER)
	n.draw_line(guard+cross*2,hand+blade*46,edge,2)
	n.draw_set_transform(Vector2.ZERO)
