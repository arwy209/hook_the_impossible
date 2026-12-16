extends SceneTree
var g
func _initialize():
	call_deferred("test")
func shot(s):
	g.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	img.resize(800,450,Image.INTERPOLATE_LANCZOS)
	DirAccess.make_dir_recursive_absolute("user://nine")
	print(s,img.save_png("user://nine/"+s+".png"))
func test():
	g=load("res://sea.tscn").instantiate()
	g.file="user://nine08.cfg"
	root.add_child(g)
	g.profile.tutorial=true
	g.begin(427)
	g.set_process(false)
	g.clock=2.2
	g.intro=0
	await shot("harbor")
	for z in 6:
		g.region(z)
		g.intro=1.1
		await shot("sea"+str(z))
		g.enter(11)
		var e=g.enemies[0]
		e.born=0
		g.intro=1.1
		await shot("entry"+str(z))
		g.intro=0
		g.counter=1
		g.p=Vector2(254,183)
		e.mark=Vector2(202,147)
		g.attack(e)
		for h in g.hazards:
			if h.k=="shot": h.p+=h.v*.57
			else: h.t-=.54
		await shot("fight"+str(z))
		if z==5:
			g.strikes=[{p=Vector2(202,147),r=34,k="storm",t=.29}]
			g.hazards.clear()
			await shot("lightning")
			g.strikes.clear()
			g.field(Vector2(209,185),"storm",35,1)
			g.hazards.back().t=.27
			g.lock_on(Vector2(209,185))
			for ef in g.effects: ef.t=ef.life*.6
			await shot("counter")
	g.region(2)
	g.enter(4)
	g.enemies=[]
	g.p=g.CENTER
	g.intro=0
	for r in g.rooms: r.visited=true
	g.basket=[4,0,3]
	g.equipped=0
	g.bag=[0,1,3,5,10,12,27]
	g.cores=[0,1,2,8,7]
	g.cat=3
	g.hp=3
	g.gold=14
	g.counter=1
	await shot("chart")
	g.mode="map"
	g.pack=true
	await shot("cargo")
	g.mode="stats"
	await shot("stats")
	g.enter(4)
	g.enemies=[]
	g.reefs=[]
	g.p=Vector2(68,184)
	for j in 12:
		var beast=g.spawn([0,1,2,3,6,6,4,3,1,5,5,2][j],Vector2(172+j%4*124,94+j/4*83))
		beast.species=j
		beast.born=0
	await shot("shoals")
	g.enter(g.rooms.find_custom(func(r):return r.kind=="商店"))
	g.room.goods=[35,39,42]
	g.room.skill=4
	g.arrange()
	await shot("shop")
	g.enter(0)
	g.p=g.stalls[1].p
	g.interact()
	await shot("contract")
	g.mode="settings"
	await shot("settings")
	g.sound.silence()
	await create_timer(.43).timeout
	g.queue_free()
	await process_frame
	print("PASS six rendered")
	quit()