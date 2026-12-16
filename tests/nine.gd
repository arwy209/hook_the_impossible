extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var g=load("res://sea.tscn").instantiate()
	g.file="user://nine-only.cfg"
	root.add_child(g)
	g.set_process(false)
	g.profile.tutorial=true
	g.profile.flags=g.FLAGS.duplicate()
	var diversity={}
	var unique={}
	for seed_num in range(731,741):
		g.begin(seed_num)
		var current=[]
		for z in 6:
			g.region(z)
			current.append(g.variant(z))
			g.enter(4)
			assert(g.enemies.any(func(e):return e.get("species",-1)==g.variant(z)))
			for e in g.enemies.duplicate():
				if e.has("species"):
					unique[e.species]=true
					e.mark=g.p
					g.attack(e)
					g.hit(e,10000)
					assert(g.enemy_name(e) in g.profile.seen)
			var shop=g.rooms.find_custom(func(r):return r.kind=="商店")
			g.enter(shop)
			g.gold=500
			for j in 5:
				var old=g.room.goods.duplicate()
				assert(old.size()==3)
				for id in old: assert(id in g.source_pool("商店") and id<56)
				g.buy(-4,g.room.roll)
				assert(g.room.goods.all(func(n):return n not in old))
		diversity[str(current)]=true
	assert(diversity.size()==10 and unique.size()==12)
	g.bag=range(62)
	g.arrange()
	var coins=g.gold
	g.buy(-4,4)
	assert(g.gold==coins)
	g.begin(733)
	g.enter(g.rooms.find_custom(func(r):return r.kind=="商店"))
	g.gold=55
	g.basket=[4,4]
	g.mode="map"
	g.use_fish(true)
	assert(g.gold==58 and g.basket.size()==1)
	g.use_fish(true)
	assert(g.gold==58 and g.basket.size()==1)
	g.mode="play"
	var skill=g.room.skill
	g.buy(-5,8)
	assert(g.paw_id==skill and g.room.skill==-1)
	for i in 6:
		g.paw_id=i
		g.cat=g.paw_limit()
		g.inv=0
		g.cat_skill()
		assert(g.cat==0 and g.inv>0)
		g.cat_skill()
		assert(g.PAWS[i] in g.msg and g.PAW_HELP[i] in g.msg)
	for i in range(8,16):
		g.begin(74)
		g.enter(4)
		g.basket=[i]
		g.equipped=0
		g.cores=[g.PAIRS[i]]
		g.bag=[g.KITS[i][0]]
		assert(g.build_stage(i)==3)
		for j in 6:
			g.cd=0
			g.cast(Vector2.RIGHT)
			for n in 45: g.move_hooks(.016)
		g.mode="map"
		g.use_fish(false)
		assert(g.feast==8 and not g.basket)
	g.begin(734)
	g.sky=7
	g.region(4)
	g.enter(12)
	assert(g.drops.any(func(o):return o.has("gate")))
	g.interact()
	g.interact()
	assert(g.index==11 and g.abyss_run and g.enemies[0].open>0)
	g.profile.finales=[]
	for mask in [0,1,2,4,7]:
		g.sky=mask
		g.finish(true)
	assert(g.profile.finales.size()==5)
	g.profile.finales=[]
	g.read_game()
	assert(g.profile.finales.size()==5)
	print("PASS 300 restocks, sold limit, 6 paw skills, 10 migrations, 12 enemies, 8 builds, shortcut, 5 finale flags")
	g.sound.silence()
	await create_timer(.32).timeout
	g.queue_free()
	await process_frame
	quit()