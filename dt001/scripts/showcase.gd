extends "res://scripts/arts.gd"
var frame := 0
func _ready()->void:
	practice=true
	super()
	mode="keys"
	binds.keys=[KEY_J,KEY_K,KEY_SPACE,KEY_TAB]
	assist=true
	player.facing=Vector2.RIGHT
	_show_banner("01    连续轻点 · 四段剑术")
func press(code:int, down:=true)->void:
	var e:=InputEventKey.new()
	e.keycode=code
	e.pressed=down
	_input(e)
func _physics_process(delta:float)->void:
	frame+=1
	if frame>=661:
		get_tree().quit()
		return
	var f:=(frame-1)%220
	if f==0:
		Input.action_release("move_right")
		_reset_arena()
		style=1+int((frame-1)/220.0)
		assist=false
		player.facing=Vector2.RIGHT
		_show_banner(ARTS[style]+" · 满蓄注入")
	if f==12:
		press(KEY_J)
	if f==49:
		press(KEY_K)
		press(KEY_K,false)
	if f==70:
		press(KEY_J,false)
	if f==112 and style==3:
		Input.action_press("move_right")
	if f==168:
		Input.action_release("move_right")
	super(delta)
