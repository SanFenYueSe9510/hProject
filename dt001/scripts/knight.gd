extends RefCounted

const HELM := [
"......ggg......",
"....ossssso....",
"...oshhhhsdo...",
"...ohhhsshdo...",
"...osssgsddo...",
"..oogggggggoo..",
"...ooowgwooo...",
"...osdogodso...",
"....osogodo....",
"..ggorrrrrogg..",
".ghsgrrrrrogsg.",
"ohssdogggoossdo",
"osddoshgsdoddso",
".oo.ossgsdo.oo.",
"...rogsgsdo....",
"...rogggggo....",
"..rrossossor...",
"..rroddoddorr..",
".rroodo.odoorr."]

static func paint(n: Node2D, p: Vector2, kind: int, face: Vector2, clock: float, swing: float, flash: bool, broken: bool) -> void:
	var scale_px := 4 if kind==1 else (3 if kind==0 else 2)
	var accent := Color(["b52d48","722435","c15b2b","975ae2"][kind])
	var gold := Color("ffd68a") if kind<2 else accent.lightened(0.45)
	var steel := Color("a7c8dc") if kind==0 else Color("52627c")
	var palette := {"g":gold,"r":accent,"s":steel,"d":Color("33425e"),"h":steel.lightened(0.36),"o":Color("090e1e"),"w":Color("8cffff") if kind==0 else Color("ff634b")}
	n.draw_set_transform(p+Vector2(0,18),0,Vector2(1,0.4))
	n.draw_circle(Vector2.ZERO,scale_px*9,Color("03070caa"))
	var bob := sin(clock*3.4+kind)*1.3
	n.draw_set_transform(p+Vector2(0,bob),0,Vector2(scale_px,scale_px))
	if kind==1:
		n.draw_arc(Vector2(0,-5),9,0,TAU,48,gold,0.5)
		for i in [-4,0,4]:
			n.draw_rect(Rect2(i-0.5,-13+abs(i)*0.5,1,6),gold)
	if kind==0:
		n.draw_line(Vector2(0,-9),Vector2(-6,-12+bob),accent,2)
	for y in HELM.size():
		for x in 15:
			var k: String = HELM[y][x]
			if k==".":
				continue
			var c: Color = palette[k]
			if broken:
				c = c.darkened(0.38)
			if flash:
				c = c.lerp(Color.WHITE,0.74)
			n.draw_rect(Rect2(x-7.5,y-10,1,1),c)
	var angle := face.angle()
	var arc := -0.7 + swing*1.8
	var length := 15 if kind==1 else 13
	n.draw_set_transform(p,angle,Vector2(scale_px,scale_px))
	if swing>0:
		n.draw_arc(Vector2.ZERO,length+3,-1.2,arc,28,Color(gold,0.8),1.2,true)
	n.draw_set_transform(p,angle+arc,Vector2(scale_px,scale_px))
	n.draw_rect(Rect2(5,-0.6,length,1.2),gold)
	if kind==3:
		n.draw_circle(Vector2(17,0),3,accent)
		n.draw_circle(Vector2(17,0),1.6,Color.WHITE)
	elif kind==2:
		n.draw_rect(Rect2(13,-4,5,8),gold)
		n.draw_rect(Rect2(16,-5,3,10),steel.lightened(0.5))
	else:
		n.draw_rect(Rect2(8,-3,1.5,6),gold)
		n.draw_rect(Rect2(10,-1.3,length-4,2.6),steel)
		n.draw_rect(Rect2(10,-1.3,length-4,0.9),Color.WHITE)
	n.draw_set_transform(Vector2.ZERO)
