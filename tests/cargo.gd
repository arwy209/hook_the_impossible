extends SceneTree
var g
func _initialize():
	call_deferred("test")
func reset_fish(i):
	g.begin(141)
	g.interact()
	g.bag=[]
	g.enemies=[]
	g.basket=[i]
	g.equip_slot(0)
	g.shots=2
	g.cd=0
	g.hooks=[]
func test():
	g=load("res://sea.tscn").instantiate()
	g.file="user://qa_cargo07.cfg"
	root.add_child(g)
	g.profile.tutorial=true
	g.profile.flags=[]
	g.profile.marks=[]
	g.profile.crossings=[]
	g.profile.wins=0
	g.charter=3
	g.begin(11)
	assert(g.charter==0)
	for i in 7:
		reset_fish(i)
		var enemy=g.spawn(3,g.p+Vector2(100,0))
		enemy.born=0
		if i==0 or i==6: g.shots=1
		g.cast(Vector2.RIGHT)
		var main=g.hooks.filter(func(h):return h.main)[0]
		assert(main.bait==i)
		if i==0: assert(g.hooks.size()==3)
		if i==6: assert(g.hooks.size()==2)
		for n in 35: g.move_hooks(.016)
		if i==1: assert(enemy.bleed>0)
		if i==2: assert(enemy.open>0)
		if i==3: assert(g.hazards.any(func(h):return h.k=="sinkhole"))
		if i==4: assert(enemy.h<24)
		if i==5: assert(g.hazards.any(func(h):return h.k=="pull"))
		g.cores=[g.PAIRS[i]]
		assert(g.paired(i))
		g.mode="map"
		g.p=Vector2(100,180)
		g.basket.append((i+1)%7)
		g.equip_slot(1)
		g.remove_slot(0)
		assert(g.lure()==(i+1)%7)
		g.remove_slot(0)
		assert(g.lure()==-1)
	reset_fish(0)
	g.cores=[4]
	g.shots=0
	g.cast(Vector2.RIGHT)
	assert(g.hooks.size()==3)
	g.bag=[29,30,31]
	var a=g.spawn(0,g.p+Vector2(140,0))
	g.lock_on(a.p)
	assert(a.h<14)
	a.lost=0
	g.hit(a,50)
	assert(g.hazards.any(func(h):return h.k=="sinkhole"))
	g.hooks=[]
	g.basket=[]
	g.shots=2
	g.cd=0
	g.vel=Vector2(112,0)
	g.cast(Vector2.RIGHT)
	assert(g.hooks.size()==2)
	g.enter(4)
	var waves=g.waves
	g.target=g.enemies.front()
	g.on_steal(0)
	assert(g.waves==waves-1)
	g.on_steal(1)
	assert(g.waves==waves-1)
	g.target={}
	g.waves=0
	g.enemies.clear()
	g.cleared()
	assert(g.room.spots.size()==1)
	g.profile.flags=["ink","deep"]
	for id in 3:
		g.captain=id
		for j in 4:
			g.charter=j
			g.begin(100+j)
			assert(g.charter==j)
			if j==1:
				g.enter(g.rooms.find_custom(func(r):return r.kind=="精英"))
				assert(g.enemies.filter(func(e):return e.i>=8).size()==2)
			if j==2:
				g.enter(1)
				g.enemies.clear()
				g.cleared()
				assert(g.price_fish(0)==6 and not g.drops.any(func(o):return o.has("coin")))
			if j==3:
				g.enter(11)
				g.eclipse_clock=0
				g.tick(.016,Vector2.ZERO,g.p,false)
				assert(g.hazards.any(func(h):return h.k=="storm"))
			g.finish(true)
		assert(g.available(g.item_flag(29+id)))
	g.profile.marks=[]
	g.read_game()
	assert(g.profile.marks.size()==12)
	g.finish(true)
	assert(g.profile.marks.size()==12)
	for mask in range(1,8):
		g.conditions=mask
		g.begin(mask)
		assert(g.storage()==(1 if mask&1 else 3))
		assert(g.charge_gain("海战")== (0 if mask&2 else 50))
		g.age=2.5
		assert(is_equal_approx(g.current_force(),33.0 if mask&4 else 0.0))
		g.finish(true)
	g.profile.crossings=[]
	g.read_game()
	assert(g.profile.crossings.size()==7)
	print("PASS weather capacity, current, charge, persistence")
	print("PASS 7 live baits, 3 captain items, voyage rules and 12 persistent marks")
	g.queue_free()
	await process_frame
	await create_timer(.25).timeout
	quit()