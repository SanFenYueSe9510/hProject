extends Node2D
const MAP=preload("res://assets/court.png")
var time=0.0
func _process(dt):
	time+=dt
	queue_redraw()
func _draw():
	draw_texture_rect(MAP,Rect2(0,0,1280,720),false)
	for p in [Vector2(313,148),Vector2(521,133),Vector2(770,133),Vector2(979,141),Vector2(1098,286)]:
		for i in 9:
			draw_circle(p,5+i*4,Color(1,0.58,0.16,0.023+0.012*sin(p.x+time*6.2)))
	for i in 68:
		var u=fposmod(time*(0.047+i%4*0.017)+i*0.618,1)
		var pos=Vector2(fposmod(i*137+u*156+sin(time+i)*21,1280),120+540*u)
		var leaf=i%4==0
		draw_line(pos,pos+Vector2.from_angle(time*2+i)*(6 if leaf else 2),Color(1,0.52 if leaf else 0.87,0.32,sin(PI*u)*0.65),2)
	for p in [Vector2(47,407),Vector2(119,468),Vector2(207,633),Vector2(255,692)]:
		for j in 8:
			var u=fposmod(time*0.88+j*0.37,1)
			var q=p+Vector2(j*4-14+u*10,u*18)
			draw_line(q,q+Vector2(5,1),Color(0.8,0.93,1,sin(PI*u)*0.36),1.3)
