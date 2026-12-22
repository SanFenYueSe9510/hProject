extends Node2D
func _draw():
	var names = ["Idle","Walk","Dash","Rush","A1","A2","A3","A4"]
	draw_rect(Rect2(0,0,1280,720),Color("101928"))
	for i in 8:
		var p := Vector2(140+315*(i%4),182+348*floori(i/4.0))
		draw_string(ThemeDB.fallback_font,p+Vector2(-28,126),names[i],HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("ffdb98"))
func _ready():
	var names = ["Idle","Walk","Dash","Rush","A1","A2","A3","A4"]
	for i in 8:
		var item := Node2D.new()
		add_child(item)
		item.position=Vector2(140+315*(i%4),182+348*floori(i/4.0))
		item.scale=Vector2(2,2)
		item.draw.connect(func(): preload("res://scripts/swordsman.gd").pose(item, Vector2.ZERO, Vector2.RIGHT,names[i],0.56,0.5))
