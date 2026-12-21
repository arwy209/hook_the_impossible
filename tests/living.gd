extends SceneTree
var g
func _initialize():
	call_deferred("test")
func key(code):
	var ev=InputEventKey.new()
	ev.keycode=code
	ev.pressed=true
	root.push_input(ev,true)
	ev.pressed=false
	root.push_input(ev,true)
func click(x,right=false):
	var ev=InputEventMouseButton.new()
	ev.position=x+g.position
	ev.button_index=MOUSE_BUTTON_RIGHT if right else MOUSE_BUTTON_LEFT
	ev.pressed=true
	root.push_input(ev,true)
	ev.pressed=false
	root.push_input(ev,true)
func shot(id):
	if DisplayServer.get_name()=="headless": return
	g.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var pic=root.get_texture().get_image()
	pic.resize(800,450,Image.INTERPOLATE_LANCZOS)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://screens"))
	assert(pic.save_png("user://screens/"+id+".png")==OK)
func start():
	g.begin(515)
	g.intro=0
	g.config["自动收竿"]=0
func bite(x):
	click(x)
	g.drift(1.2)
	assert(g.bite_hold and g.catch_id>=0 and not g.diving)
func test():
	g=load("res://sea.tscn").instantiate()
	g.file="user://waters_qa.cfg"
	root.add_child(g)
	g.set_process(false)
	start()
	await shot("first")
	bite(g.shoal[0].p)
	await shot("bite")
	var original=g.shoal[0].loot
	g.energy=100
	key(KEY_SPACE)
	assert(g.insured and g.diving and g.energy==50)
	g.drift(3.5)
	assert(g.lure()==original and g.fish_mark(0)==0)
	start()
	bite(g.shoal[0].p)
	key(KEY_E)
	assert(g.catch_id<0 and g.shoal.size()==2 and g.basket.is_empty())
	bite(g.shoal[1].p)
	click(g.p)
	assert(g.dock_find in g.bag and not g.basket)
	key(KEY_E)
	assert(g.enemies and not g.inlet)
	start()
	bite(g.shoal[0].p)
	click(g.p,true)
	g.drift(.45)
	click(g.p)
	assert(g.fish_mark(0)>0)
	await shot("haul")
	g.enter(0)
	g.contract=0
	g.mode="pledge"
	var item=g.room.goods[0]
	var old_cap=g.cap()
	await shot("gift")
	g.action("gift")
	assert(g.basket.is_empty() and g.lure()==-1 and item in g.bag and g.cap()==old_cap)
	g.action("gift")
	assert(g.bag.count(item)==1)
	for z in 6:
		for tag in ["shoal","wreck","hunter","fail"]:
			start()
			g.region(z)
			var i=8 if g.rooms[8].kind=="渔场" else 9
			g.enter(i)
			assert(g.room.spots.size()==3)
			if z==0 and tag=="shoal": await shot("lagoon")
			var f=g.room.spots.filter(func(x):return x.sign_id==("hunter" if tag=="fail" else tag))[0]
			if tag=="shoal":
				g.basket.resize(g.storage())
				click(f.p)
				assert(g.catch_id==-1 and g.room.spots.size()==3)
				g.basket=[]
			var count=g.bag.size()
			bite(f.p)
			if tag=="fail":
				click(g.p,true)
				g.drift(3.5)
				assert(g.room.clear and not g.enemies and not g.basket)
			else: click(g.p)
			assert(not g.room.spots and not g.shoal)
			if tag=="shoal": assert(g.basket.size()==1)
			if tag=="wreck": assert(g.bag.size()==count+1)
			if tag=="hunter":
				assert(not g.room.clear and g.enemies.size()==1 and g.enemies[0].open>0)
				g.hit(g.enemies[0],9999)
				g.cleared()
				assert(g.room.clear and g.room.drops.size()>=3)
			g.enter(1)
			g.enter(i)
			assert(g.room.clear and not g.room.spots and not g.enemies)
	start()
	g.region(1)
	g.companion=true
	g.sky=4
	g.flotsam=[0]
	g.bag=[]
	g.enter(12)
	bite(g.room.spots[0].p)
	click(g.p)
	assert(g.enemies[0].mirror and not g.room.clear)
	await shot("echo")
	g.attack(g.enemies[0])
	assert(g.hazards.size()==2)
	g.hit(g.enemies[0],9999)
	g.cleared()
	assert(g.echo_won and 0 in g.bag and not g.flotsam)
	g.enter(1)
	g.enter(12)
	assert(not g.room.spots and not g.enemies)
	for id in 16:
		if id==7: continue
		g.enter(1)
		g.enemies=[]
		g.p=Vector2(100,180)
		g.basket=[id]
		g.equipped=0
		g.bag=[0,7,10]
		g.cores=[0]
		var m=g.spawn(2,Vector2(215,180))
		m.born=0
		m.h=500
		var n=g.spawn(2,Vector2(215,101))
		n.born=0
		n.h=500
		g.set_tether(Vector2(300,180))
		g.tension_tick(.4)
		assert(m in g.latched)
		g.p=Vector2(112,270)
		assert(g.near(m.p,g.p,g.anchor_at)>m.r+13)
		if id==4: await shot("wire")
		g.snap_tether()
		assert(m.h<500 and n.h<500 and g.line_burst.size()>=3 and g.anchor_wait>0)
		g.set_tether(g.p)
		assert(not g.anchor_set)
		g.tension_tick(2)
		assert(g.anchor_wait==0 and not g.line_burst)
	start()
	assert(not g.echo_won and not g.net_used and not g.shoals_found and not g.anchor_set)
	g.queue_free()
	await process_frame
	await create_timer(.3).timeout
	print("PASS living: bites, gear, sacrifice, 24 lagoons, reflection, 15 baits, conduction, restart")
	quit()
