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
	g.file="user://input_test.cfg"
	root.add_child(g)
	g.profile.tutorial=false
	g.config["自动收竿"]=0
	await tap(160,163)
	assert(g.mode=="dock")
	await tap(483,255)
	assert(g.mode=="voyages")
	await process_frame
	await process_frame
	key(KEY_ESCAPE)
	assert(g.mode=="dock")
	await tap(320,255)
	assert(g.mode=="play" and g.intro>0)
	await process_frame
	assert(g.mode=="play" and g.intro>0)
	key(KEY_SPACE)
	assert(g.shoal.size()==3 and g.enemies.is_empty())
	var catch_type=g.shoal[0].loot
	await tap(g.shoal[0].p.x,g.shoal[0].p.y)
	assert(g.catch_id==0)
	await create_timer(1.1).timeout
	assert(g.bite_hold and g.basket.is_empty())
	await tap(320,191)
	assert(g.inlet and not g.enemies and g.lure()==catch_type)
	key(KEY_B)
	assert(g.mode=="map" and g.pack)
	g.basket.append(3)
	await tap(130,148)
	await tap(319,128)
	assert(g.lure()==3)
	await tap(503,203)
	assert(g.basket.size()==2)
	await tap(503,203)
	assert(g.basket==[catch_type])
	key(KEY_B)
	key(KEY_F)
	assert(g.lure()==catch_type)
	key(KEY_E)
	assert(g.basket==[catch_type] and g.index==1 and g.enemies.size()==1)
	key(KEY_TAB)
	assert(g.mode=="map")
	key(KEY_TAB)
	assert(g.index==1 and g.mode=="play")
	var eel=g.enemies[0]
	await tap(273,180)
	assert(g.hooks.size()>0)
	right(eel.p,true)
	right(eel.p,false)
	assert(g.dragged==eel and g.energy==100)
	g.fishing(.55)
	g.attack(eel)
	right(eel.p,true)
	assert(g.target==eel)
	g.fishing(.95)
	right(eel.p,false)
	assert(g.energy==0 and eel.lost==0)
	key(KEY_ESCAPE)
	assert(g.mode=="pause")
	await tap(320,98)
	assert(g.mode=="play")
	key(KEY_F1)
	await tap(138,149)
	assert(g.index==10 and g.zone==1)
	print("PASS input")
	g.queue_free()
	await process_frame
	await create_timer(.3).timeout
	quit()