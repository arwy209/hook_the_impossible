extends SceneTree
func _initialize():
	call_deferred("test")
func test():
	var g=load("res://sea.tscn").instantiate()
	g.file="user://undertow_test.cfg"
	root.add_child(g)
	g.profile.tutorial=true
	g.profile.seen=[]
	g.profile.flags=[]
	g.config["自动收竿"]=0
	var fish={}
	for sd in 90:
		g.begin(sd+1)
		fish[g.shoal[0].loot]=true
		g.interact()
		assert(g.enemies.size()==1 and not g.shoal)
		g.enter(4,Vector2(117,180),true)
		assert(g.enemies and not g.shoal)
	assert(fish.size()==3)
	g.enter(4)
	g.enemies=[]
	g.waves=0
	g.cleared()
	assert(not g.room.spots)
	g.energy=300
	g.p=Vector2(270,168)
	g.lock_on(g.wonders[0].p)
	g.fishing(1.6)
	g.release_line()
	g.tick(.02,Vector2.ZERO,g.p,false)
	assert(not g.wonders and g.room.spots[0].loot==5)
	var q=g.room.spots[0].p
	assert(g.try_pool(q))
	g.drift(.25)
	g.interact()
	assert(not g.basket and g.try_pool(q))
	g.drift(.94)
	g.land_fish()
	assert(27 not in g.bag and not g.available("drain"))
	assert(g.basket==[5] and not g.room.spots)
	g.mode="map"
	g.gold=7
	g.forge()
	assert(g.gold==7 and g.basket==[5])
	g.gold=8
	g.action("forge")
	assert(g.gold==0 and not g.basket and 27 in g.bag and g.available("drain"))
	g.basket=[5]
	g.use_fish(false)
	assert(g.eddies==3)
	var box_id=g.rooms.find_custom(func(r):return r.kind=="宝藏")
	g.enter(box_id)
	assert(g.try_pool(g.room.spots[0].p))
	g.haul=.81
	g.land_fish()
	assert(g.companion and not g.room.spots)
	g.bag=[]
	g.shots=2
	g.cast(Vector2.RIGHT)
	assert(g.hooks.size()==2 and g.eddies==2)
	g.enter(4)
	assert(not g.room.spots and not g.wonders)
	g.enter(box_id)
	assert(not g.room.spots)
	g.region(1)
	for pair in [[4,4],[10,6]]:
		g.enter(pair[0])
		g.waves=0
		g.enemies=[]
		g.cleared()
		g.key=true
		g.energy=300
		g.p=Vector2(271,168)
		g.lock_on(g.wonders[0].p)
		g.fishing(1.6)
		g.release_line()
		g.tick(.016,Vector2.ZERO,g.p,false)
		assert(not g.wonders and g.room.spots[0].loot==pair[1])
		g.basket=[0,0,1]
		assert(g.try_pool(g.room.spots[0].p))
		g.haul=.8
		g.land_fish()
		assert(pair[1]+22 not in g.bag)
		assert(g.basket==[0,0,1] and g.room.spots.size()==1)
		g.basket=[]
		assert(g.try_pool(g.room.spots[0].p))
		g.haul=.8
		g.land_fish()
		g.mode="map"
		g.gold=8
		g.forge()
		assert(pair[1]+22 in g.bag and not g.basket and g.gold==0)
	assert(g.dark)
	g.begin(31)
	assert(not g.companion and g.eddies==0)
	g.enter(0)
	g.inv=0
	g.bag=[]
	g.field(g.p,"smash",45,.55)
	g.foes(.86)
	assert(g.hp==6 and not g.strikes)
	g.foes(.11)
	assert(g.hp==5 and g.strikes and g.cause=="蟹钳重砸")
	g.inv=0
	g.squid(g.p+Vector2(95,0),g.p,32)
	g.foes(.49)
	g.foes(.46)
	assert(g.hp==5)
	g.foes(.04)
	assert(g.hp==4 and g.cause=="章鱼墨池")
	g.inv=0
	g.foes(.3)
	assert(g.hp==4)
	g.hazards=[]
	g.field(g.p,"storm",32,.7)
	g.p+=Vector2(60,0)
	g.foes(1)
	assert(g.hp==4)
	var e=g.spawn(11,g.p+Vector2(100,0))
	e.born=0
	e.p=g.p
	g.foes(.01)
	var hp=g.hp
	assert(hp==4) # Passive overlap is safe, even on a boss.
	g.inv=0
	g.time+=2
	e.p=g.p
	g.foes(.01)
	assert(g.hp==hp)
	g.enter(0)
	g.bag=[26,27,28]
	g.shots=2
	g.cast(Vector2.RIGHT)
	assert(g.hooks.size()==2)
	g.hooks.clear()
	g.cd=0
	g.cast(Vector2.RIGHT)
	var h=g.hooks[0]
	h.p=g.p+Vector2(100,0)
	g.reel(h)
	h.wait=0
	g.field(g.p+Vector2(18,0),"shot",4,1)
	g.move_hooks(.01)
	assert(h.intercepted and g.hazards[0].k=="sinkhole")
	g.field(g.hazards[0].p,"shot",4,1)
	g.foes(.02)
	assert(g.hazards.size()==1)
	print("PASS undertow: hidden catches ",fish.size()," skip, environment, retry, reflection, reset, impact timing, escape, separation")
	g.queue_free()
	await process_frame
	await create_timer(.3).timeout
	quit()
