extends SceneTree
var g
func _initialize():
	call_deferred("test")
func shot(s):
	await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	img.resize(800,450,Image.INTERPOLATE_LANCZOS)
	DirAccess.make_dir_recursive_absolute("user://screens")
	print(s,img.save_png("user://screens/"+s+".png"))
func test():
	g=load("res://sea.tscn").instantiate()
	g.file="user://screens.cfg"
	root.add_child(g)
	await shot("title")
	g.profile.seen=[]
	g.profile.flags=[]
	g.config["自动收竿"]=0
	g.action("dock")
	await shot("crew")
	g.profile.flags=["ink","deep","market"]
	await shot("skippers")
	g.profile.flags=[]
	g.begin(72)
	g.action("resume")
	g.intro=0
	await shot("shoal")
	g.fish_click(g.shoal[0].p)
	g.drift(.71)
	await shot("catch")
	g.land_fish()
	await shot("haven")
	g.mode="map"
	g.pack=true
	g.ttl=0
	await shot("hold")
	g.pack=true
	g.basket=[0,3,4]
	g.cores=[4,0,2]
	g.bag.append_array([29,30,31])
	await shot("cargo")
	g.cores=[]
	g.bag=[g.start_item]
	g.basket=[0]
	g.pack=false
	g.action("voyages")
	await shot("voyages")
	g.profile.wins=1
	g.conditions=5
	g.mode="weather"
	await shot("weather")
	g.conditions=0
	g.profile.wins=0
	g.action("book")
	await shot("journal")
	g.action("section2")
	await shot("items")
	g.action("settings")
	await shot("settings")
	g.mode="help"
	await shot("help")
	g.enter(1)
	await shot("entry")
	g.cast(Vector2.RIGHT)
	g.attack(g.enemies[0])
	await shot("combat")
	g.lock_on(g.enemies[0].p)
	g.progress=.64
	await shot("tug")
	g.progress=1.0
	g.release_line()
	await shot("stolen")
	g.enter(4)
	g.enemies.clear()
	for i in 8:
		var e=g.spawn(i,Vector2(130+130*(i%4),100+130*int(i/4)))
		e.born=0
	g.p=Vector2(75,174)
	g.inv=0
	g.hp=3
	g.hurt("冲锋鲨鱼",1,Vector2(170,190))
	await shot("damage")
	g.lock_on(g.enemies[0].p)
	await shot("drag")
	g.damage_time=.0
	g.enter(7)
	g.god=true
	g.bag=[0,1,10]
	g.cores=[0,7,8]
	g.cast(Vector2.RIGHT)
	for j in 14: g.move_hooks(.015)
	g.field(Vector2(275,165),"ink",46,2)
	g.field(Vector2(389,112),"oil",32,2)
	g.ring(Vector2(410,185),10,95)
	await shot("net")
	g.debug_action("dbg6",6)
	g.gold=32
	g.hp=5
	g.p=g.stalls[0].p+Vector2(-37,14)
	await shot("shop")
	g.enter(0)
	g.p=Vector2(190,205)
	await shot("whale")
	g.enter(4)
	g.enemies.clear()
	g.waves=0
	g.cleared()
	g.ttl=0
	await shot("gates")
	g.energy=300
	g.p=Vector2(237,170)
	g.lock_on(g.wonders[0].p)
	g.fishing(1.55)
	g.release_line()
	g.expose()
	assert(not g.wonders and g.room.spots.size()==1)
	g.scar=.76
	await shot("drained")
	g.scar=0
	await shot("still")
	g.basket=[5]
	g.ttl=0
	g.mode="map"
	await shot("forge")
	g.enter(g.rooms.find_custom(func(r):return r.kind=="宝藏"))
	await shot("reflection")
	g.try_pool(g.room.spots[0].p)
	g.haul=.8
	g.land_fish()
	await shot("mirror")
	g.enter(11)
	g.intro=0
	g.god=false
	g.inv=0
	g.attack(g.enemies[0])
	g.enemies[0].born=0
	await shot("boss")
	g.foes(.48)
	g.foes(.53)
	await shot("impact")
	g.god=true
	g.hit(g.enemies[0],290)
	await shot("guard")
	g.region(5)
	g.intro=0
	g.enter(11)
	g.enemies[0].born=0
	g.intro=0
	await shot("lord")
	g.debug_action("dbg8",8)
	await shot("moon")
	g.cores=range(11)
	g.bag.append_array([25,26,27,28])
	g.ranks={0:2,4:1}
	for r in g.rooms: r.visited=true; r.clear=true
	await shot("full")
	g.ttl=0
	g.mode="map"
	await shot("map")
	g.finish(false)
	await shot("dead")
	g.queue_free()
	await process_frame
	await create_timer(.3).timeout
	quit()