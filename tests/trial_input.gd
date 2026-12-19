extends SceneTree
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
func key(k):
	var ev=InputEventKey.new()
	ev.keycode=k
	ev.pressed=true
	root.push_input(ev,true)
	ev.pressed=false
	root.push_input(ev,true)
func test():
	var home=load("res://sea.tscn").instantiate()
	home.file="user://ui_trial.cfg"
	root.add_child(home)
	for i in 2:
		await tap(122,317)
		var game=root.get_child(-1)
		assert(game!=home and game.stage=="water")
		await tap(98,66)
		assert(game.assist)
		await tap(255,147)
		await create_timer(1.2).timeout
		assert(game.stage=="choice")
		await tap(180,318)
		await tap(300,319)
		assert(game.stage=="eel" and game.lure()==12)
		await tap(340,185)
		assert(game.hooks.size()>0)
		key(KEY_SPACE)
		assert(game.energy==0)
		key(KEY_ESCAPE)
		assert(game.paused)
		await tap(315,201)
		assert(game.stage=="water" and not game.paused and game.energy==100)
		await tap(536,65)
		assert(game.stage=="eel" and game.lure()==-1)
		key(KEY_ESCAPE)
		await tap(300,255)
		await process_frame
		assert(home.visible and home.mode=="title")
	await tap(108,167)
	assert(home.mode=="dock")
	home.sound.silence()
	await create_timer(.4).timeout
	home.queue_free()
	await process_frame
	print("PASS trial_input x2 and dock")
	quit()
