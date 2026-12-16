extends SceneTree
var g
func _initialize():
	call_deferred("test")
func tap(x,y):
	await process_frame
	await RenderingServer.frame_post_draw
	var ev=InputEventMouseButton.new()
	ev.button_index=MOUSE_BUTTON_LEFT
	ev.position=Vector2(x,y)
	ev.pressed=true
	root.push_input(ev,true)
	ev.pressed=false
	root.push_input(ev,true)
func right(pos,down):
	var ev=InputEventMouseButton.new()
	ev.button_index=MOUSE_BUTTON_RIGHT
	ev.pressed=down
	ev.position=pos+g.position
	root.push_input(ev,true)
func key(k):
	var ev=InputEventKey.new()
	ev.keycode=k
	ev.pressed=true
	root.push_input(ev,true)
	ev.pressed=false
	root.push_input(ev,true)
func test():
	g=load("res://sea.tscn").instantiate()
	g.file="user://display08.cfg"
	root.add_child(g)
	g.fullscreen=false
	g.action("settings")
	for j in 2:
		await tap(415,214)
		await create_timer(.46).timeout
		print("request ",g.fullscreen," mode ",root.mode," size ",root.size," screen ",DisplayServer.screen_get_size())
		assert((root.mode in [Window.MODE_FULLSCREEN,Window.MODE_EXCLUSIVE_FULLSCREEN])==(j==0))
	key(KEY_F11)
	await create_timer(.3).timeout
	assert(g.actual_full() and root.size==DisplayServer.screen_get_size(root.current_screen))
	key(KEY_F11)
	await create_timer(.3).timeout
	assert(not g.actual_full())
	await tap(414,258)
	await create_timer(.32).timeout
	print("1080 ",root.size)
	assert(root.size.x>1280)
	await tap(149,256)
	await create_timer(.32).timeout
	assert(root.size==Vector2i(1280,720))
	print("PASS display F11 and sizes")
	g.sound.silence()
	await create_timer(.3).timeout
	g.queue_free()
	await process_frame
	quit()
