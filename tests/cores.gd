extends SceneTree
func _initialize():
	call_deferred("test")
func test():
	var g=load("res://sea.tscn").instantiate()
	g.file="user://core_test.cfg"
	root.add_child(g)
	g.profile.tutorial=true
	g.begin(3)
	g.god=true
	g.bag=[]
	g.enter(4)
	for id in 10:
		g.acquire(id)
		assert(g.cores.size()==id+1 and g.mode=="play")
	for id in 10:
		g.acquire(id)
		g.acquire(id)
		assert(g.bonus_rank(id)==2)
	var before=g.gold
	g.acquire(1)
	assert(g.gold==before+2)
	g.cast(Vector2.RIGHT)
	assert(g.hooks.size()==4)
	g.god=false
	g.inv=0
	g.hurt("test")
	assert(g.shield==6 and g.hp==6)
	g.begin(4)
	assert(not g.cores and not g.ranks)
	for z in [0,5]:
		g.region(z)
		g.enter(11)
		var boss=g.enemies.front()
		g.hit(boss,300)
		assert(boss.guard>0 and boss.open>0)
		var health=boss.h
		g.hit(boss,100)
		assert(health-boss.h<15)
		g.p=Vector2(300,180)
		g.energy=300
		g.lock_on(boss.p)
		g.fishing(1.55)
		g.release_line()
		assert(boss.guard==0 and boss.lost>=0)
		boss.lost=-1
		var last=5.0
		for f in [1.0,.60,.20]:
			boss.h=g.LIFE[boss.i]*f
			g.attack(boss)
			assert(boss.t<last)
			last=boss.t
		assert(g.phase(boss)==2)
		boss.lost=6 if z==0 else 8
		g.hazards.clear()
		for j in 4: g.attack(boss)
		assert(g.hazards.all(func(h):return h.k!=("smash" if z==0 else "storm")))
	print("PASS cores & phases")
	g.queue_free()
	await process_frame
	await create_timer(.3).timeout
	quit()