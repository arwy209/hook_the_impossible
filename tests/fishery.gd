extends SceneTree
func _initialize():
	call_deferred("test")
func test():
	var g=load("res://sea.tscn").instantiate()
	g.file="user://qa_fish.cfg"
	root.add_child(g)
	g.profile={"marks":[],"version":2,"flags":[],"seen":[],"tutorial":true,"runs":0,"best":0,"wins":0}
	g.config["自动收竿"]=0
	var total=0
	for list in g.catalogs(): total+=list.size()
	assert(total==128)
	var gear={}
	var stats={}
	for sd in range(1,201):
		g.begin(sd)
		assert(g.shoal.size()==2 and not g.enemies and g.bag.size()==1)
		assert(g.energy==100 and g.gold==0 and not g.med and not g.cat)
		assert(g.start_item not in [1,8,12,24,25,26,27,28,29,30,31])
		gear[g.start_item]=true
		stats[str([g.sailing,g.rate])]=true
		for i in g.offer(30): assert(i not in [1,8,12,24,25,26,27,28,29,30,31])
		g.enter(4)
		for e in g.enemies: assert(e.i not in [4,10,12])
		g.enter(0)
		assert(3 not in g.room.goods)
	assert(gear.size()>10 and stats.size()>100)
	print("200 starts, items ",gear.size()," stats ",stats.size())
	g.begin(77)
	g.shoal[1].loot=1
	g.fish_click(g.shoal[1].p)
	for j in 56: g.tick(1.0/60,Vector2.ZERO,g.p,false)
	g.land_fish()
	assert(g.basket==[1] and g.lure()==1 and not g.enemies)
	g.interact()
	assert(g.enemies.size()==2)
	g.mode="map"
	g.use_fish(true)
	assert(g.basket==[1] and not g.gold)
	g.use_fish(false)
	assert(g.energy==200 and not g.basket)
	g.begin(78)
	g.action("opt6")
	assert(g.config["自动收竿"]==1)
	g.shoal[0].loot=0
	g.fish_click(g.shoal[0].p)
	for j in 55: g.tick(1.0/60,Vector2.ZERO,g.p,false)
	assert(g.basket==[0] and not g.enemies)
	g.interact()
	assert(g.enemies.size()==1)
	g.enter(g.rooms.find_custom(func(r):return r.kind=="商店"))
	g.mode="map"
	g.use_fish(true)
	assert(g.gold==3 and g.available("market"))
	g.action("route")
	g.begin(79)
	assert(g.MAP.size()==13 and g.LINKS[1].size()==3 and g.REEF_MAP in g.profile.seen)
	assert(g.parts_for(1)==[10])
	g.enter(1)
	g.attack(g.enemies[0])
	g.lock_on(g.enemies[0].p)
	g.fishing(1)
	assert(g.cores==[0] and g.energy==0 and g.crew_ok(1))
	g.captain=1
	g.begin(80)
	assert(g.bag==[6] and g.sailing==112)
	g.enter(11)
	g.hit(g.enemies[0],5000)
	g.cleared()
	assert(g.crew_ok(2))
	g.captain=2
	g.begin(81)
	assert(g.bag==[3] and g.sailing==139)
	g.enter(4)
	g.reefs=[{p=g.p+Vector2(44,0),r=16,kind=1}]
	g.cast(Vector2.RIGHT)
	for j in 5: g.move_hooks(.016)
	assert(g.hooks.front().back)
	g.reefs[0].kind=2
	assert(g.kelp(g.reefs[0].p)<.5 and not g.protected_by_reef(g.reefs[0].p,5))
	for j in 20: g.field(Vector2(24*j,150),"ink",38,1)
	assert(g.hazards.filter(func(h):return h.k=="ink").size()<=3)
	for j in 4:
		var k=g.config.keys()[j]
		g.config[k]=100
		g.action("opt"+str(j))
		assert(AudioServer.is_bus_mute(AudioServer.get_bus_index(k)))
		g.action("opt"+str(j))
		assert(is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(k)),linear_to_db(.2)))
	g.action("opt4")
	g.action("opt5")
	assert(g.shake>0 and g.preview>0)
	g.profile.flags=[]
	g.read_game()
	assert(g.available("market") and g.available("deep") and g.available("ink"))
	var f=ConfigFile.new()
	f.set_value("sea","profile",{"version":1,"runs":8,"gear":true,"seen":["章鱼墨囊","镜像章鱼"],"sand":72})
	f.save(g.file)
	g.profile.flags=[]
	g.read_game()
	assert(g.profile.version==2 and g.profile.runs==8 and g.profile.seen.size()==2 and g.available("crown") and not g.available("market"))
	print("PASS fishery 128 records, gates, catch, sell, bait, reef, ink, audio, migration")
	g.queue_free()
	await process_frame
	await create_timer(.3).timeout
	quit()