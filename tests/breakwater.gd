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
func arena():
	start()
	g.enter(1)
	g.inv=0
	g.bag=[]
	g.reefs=[]
	g.enemies=[]
	g.ttl=0
	g.p=Vector2(125,180)
	g.mouse=Vector2(510,310)
func test():
	g=load("res://sea.tscn").instantiate()
	g.file="user://breakwater_qa.cfg"
	root.add_child(g)
	g.set_process(false)
	start()
	await shot("choice")
	bite(g.shoal[2].p)
	click(g.p)
	assert(g.rig and g.lure()==-1 and g.dock_find in g.bag)
	await shot("rig")
	key(KEY_E)
	g.set_tether(Vector2(305,180))
	g.tension_tick(.4)
	assert(g.strands().size()==3)
	g.field(Vector2(231,180),"shot",5,2)
	g.tension_tick(.02)
	assert(g.hazards.is_empty() and g.anchor_set)
	g.snap_tether()
	assert(g.hazards.is_empty() and g.hooks.size()==3)
	g.basket=[1]
	key(KEY_F)
	assert(g.lure()==1)
	key(KEY_F)
	assert(g.lure()==-1 and g.basket==[1])
	for fps in [30,60,120]:
		for id in 8:
			arena()
			var e=g.spawn(id,Vector2(233,180))
			e.t=1.4
			e.born=0
			g.rush(e,Vector2.LEFT,800)
			g.lock_on(e.p)
			assert(g.dragged==e and e.rush==0)
			for n in fps:
				g.fishing(1.0/fps)
				g.foes(1.0/fps)
			assert(g.hp==6)
			e.p=g.p
			e.stun=0
			g.foes(.02)
			assert(g.hp==6)
		for cover in [true,false]:
			arena()
			var eel=g.spawn(2,Vector2(304,180))
			eel.born=0
			eel.mark=g.p
			if cover: g.reefs=[{p=Vector2(205,180),r=23,kind=0}]
			g.attack(eel)
			for j in int(1.25*fps):
				g.foes(1.0/fps)
				if j==int(.82*fps) and fps==60:
					g.field(Vector2(216,180),"pull",100,2)
					await shot("cover" if cover else "attack")
			assert(g.hp==(6 if cover else 5))
			if not cover:
				assert(g.cause=="电鳗电波")
				if fps==60: await shot("hurt")
			arena()
			var shark=g.spawn(6,Vector2(261,180))
			shark.born=0
			shark.mark=g.p
			shark.t=.45
			if cover: g.reefs=[{p=Vector2(194,180),r=21,kind=1}]
			if fps==60: await shot("dodge" if not cover else "rock")
			for j in int(.85*fps): g.foes(1.0/fps)
			if cover: assert(g.hp==6 and shark.stun>0 and shark.h<g.LIFE[6])
			else: assert(g.hp==5 and "冲撞" in g.cause)
	arena()
	g.room.goods=[14,0,50]
	g.mode="reward"
	await shot("loot")
	g.mode="map"
	g.pack=true
	g.basket=[5,1,8]
	g.equipped=0
	g.bag=[14,0,5]
	await shot("cargo2")
	for j in g.ITEMS.size():
		assert(g.ITEMS[j][2].length()>6)
		g.discover(g.ITEMS[j][1])
	g.mode="book"
	g.section=2
	g.page=1
	g.mouse=Vector2(133,188)
	await shot("glossary")
	arena()
	for i in [1,5,6,3]:
		var e=g.spawn(i,[Vector2(230,145),Vector2(370,111),Vector2(322,233),Vector2(507,176)][g.enemies.size()])
		e.born=0
		e.mark=g.p
		e.t=.41
	g.field(Vector2(250,170),"pull",110,3)
	await shot("tells")
	for i in 50: g.foes(.016)
	await shot("swarm")
	for path in ["hold","gap","reef"]:
		arena()
		g.p=Vector2(240,180)
		var boss=g.spawn(11,Vector2(550,85))
		g.breaker_wave(boss)
		var wall=g.hazards.back()
		g.enemies.clear()
		if path=="reef": g.reefs=[{p=Vector2(368,180),kind=0,r=27}]
		for n in 240:
			if path=="gap" and n<50: g.p.y=move_toward(g.p.y,wall.p.y,2)
			g.foes(1.0/60)
			if n==173 and path=="reef": await shot("wall")
		assert(g.hp==(5 if path=="hold" else 6))
	arena()
	var eel=g.spawn(2,Vector2(258,180))
	eel.born=0
	g.attack(eel)
	assert(g.hazards[0].k=="pulse")
	g.lock_on(eel.p)
	g.fishing(1)
	g.release_line()
	assert(eel.lost==0 and g.hazards.is_empty())
	g.queue_free()
	await process_frame
	await create_timer(.9).timeout
	print("PASS breakwater: 24 interrupted pulls, overlap, cover/damage, dash, wreck, 62 descriptions")
	quit()
