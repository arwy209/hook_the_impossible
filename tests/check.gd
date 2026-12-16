extends SceneTree
var g
func _initialize():
	call_deferred("test")
func test():
	g=load("res://sea.tscn").instantiate()
	g.file="user://test_only.cfg"
	root.add_child(g)
	g.profile.tutorial=true
	for sd in range(1,101):
		g.begin(sd)
		var seen=[0]
		var j=0
		while j<seen.size():
			for i in g.LINKS[seen[j]]:
				if i not in seen: seen.append(i)
			j+=1
		assert(seen.size()==13)
	g.enter(1)
	g.bag=[]
	var e=g.enemies[0]
	e.born=0
	g.tick(.05,Vector2.RIGHT,e.p,true)
	assert(g.p.x>117 and g.hooks.size()==1)
	for j in 55: g.tick(.016,Vector2.ZERO,e.p,false)
	assert(g.hooks.is_empty() and e.h<30)
	g.attack(e)
	g.lock_on(e.p)
	g.release_line()
	assert(g.energy==100)
	g.lock_on(e.p)
	g.fishing(1)
	g.release_line()
	assert(g.energy==0 and e.lost==0 and g.cores==[0])
	g.hazards.clear()
	g.attack(e)
	assert(g.hazards.is_empty())
	g.hit(e,100)
	g.cleared()
	assert(g.room.clear)
	g.gold=60
	g.room.goods=[0]
	g.buy(0,20)
	g.buy(-4,2)
	assert(g.gold==38 and g.room.roll==4)
	g.buy(-4,99)
	assert(g.gold==38)
	g.cast(Vector2.RIGHT)
	assert(g.hooks.size()==2)
	for i in [4,7,10]:
		if i==10: g.region(1)
		g.enter(i)
		g.energy=300
		g.p=Vector2(245,175)
		g.key=true
		g.lock_on(g.wonders[0].p)
		g.fishing(2)
		g.release_line()
		assert(g.wonders.is_empty())
	assert(g.dark and g.cores==[0,7,8,9] and g.mode=="play")
	for z in 6:
		g.region(z)
		g.enter(11)
		g.p=Vector2(300,180)
		e=g.enemies[0]
		g.attack(e)
		g.energy=300
		g.lock_on(e.p-Vector2(22,0))
		g.fishing(2)
		g.release_line()
		assert(e.lost==[6,5,1,3,7,8][z])
		g.hit(e,5000)
		g.cleared()
		g.drops.clear()
		g.interact()
	assert(g.mode=="win")
	g.begin(73)
	assert(g.hp==6 and g.bag.size()==1 and not g.cores and g.gold==0)
	g.inv=0
	g.hurt("test",6)
	assert(g.mode=="sink")
	g.finish(false)
	var n=g.profile.runs
	g.profile.runs=0
	g.read_game()
	assert(g.profile.runs==n)
	g.action("dock")
	g.action("start")
	g.action("resume")
	g.back_action()
	assert(g.mode=="pause")
	g.back_action()
	assert(g.mode=="play")
	g.debug_action("dbg8",8)
	assert(g.zone==1 and g.room.stars.size()==2)
	for x in g.room.stars.duplicate():
		g.p=x
		g.collect(.1)
	assert(g.key)
	g.cores=[1,2,4]
	g.p=Vector2(300,180)
	g.lock_on(g.wonders[0].p)
	g.fishing(2)
	g.release_line()
	assert(g.cores==[1,2,4,9] and g.dark)
	for j in 5:
		g.debug_action("set"+str(j),j)
		g.hooks.clear()
		g.cd=0
		g.cast(Vector2.RIGHT)
		for frame in 65: g.fishing(.016)
		assert(g.hooks.size()<36)
	assert(g.sound.bank.size()>=28)
	print("PASS voyage")
	g.queue_free()
	await process_frame
	await create_timer(.3).timeout
	quit()