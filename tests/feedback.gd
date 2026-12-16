extends SceneTree
func _initialize():
	call_deferred("test")
func test():
	var g=load("res://sea.tscn").instantiate()
	g.file="user://qa02.cfg"
	root.add_child(g)
	g.profile.tutorial=true
	g.begin(48)
	g.enter(1)
	g.bag=[]
	assert(g.index==1 and g.enemies[0].i==2)
	var eel=g.enemies[0]
	for j in 125: g.tick(1.0/60,Vector2.ZERO,eel.p,false)
	assert(eel.open>0)
	g.lock_on(eel.p)
	g.inv=0
	g.hurt("雷",1,eel.p)
	assert(not g.target and g.energy==100 and g.damage_time>1 and g.sound.impact.playing)
	g.hurt("雷",1,eel.p)
	assert(g.hp==5)
	g.lock_on(eel.p)
	g.fishing(.9)
	g.release_line()
	assert(eel.lost==0 and g.energy==0)
	g.hit(eel,100)
	g.cleared()
	assert(g.energy==50)
	assert(not g.drops.any(func(i):return i.has("box")))
	g.enter(0)
	var e=g.spawn(0,g.p+Vector2(150,0))
	e.born=0
	e.t=.2
	g.lock_on(e.p)
	assert(g.energy==50 and e.stun>0 and e.t>.8)
	for j in 20: g.tick(.016,Vector2.ZERO,e.p,false)
	assert(e.p.distance_to(g.p)<50 and e.stun>0 and e.n==0)
	print("pull displacement ",150-e.p.distance_to(g.p))
	g.reefs=[{p=Vector2(200,180),r=20}]
	g.enemies.clear()
	g.field(Vector2(250,180),"shot",4,2,Vector2(-180,0))
	for j in 60: g.tick(.016,Vector2.RIGHT,g.p,false)
	assert(g.p.x<=171 and g.hazards.is_empty())
	var n=0
	var total=0
	for sd in 100:
		g.begin(sd+1)
		for z in 6:
			g.region(z)
			for i in range(2,12):
				g.enter(i)
				if g.room.clear: continue
				assert(not g.protected_by_reef(g.p,9))
				for mob in g.enemies: assert(not g.protected_by_reef(mob.p,mob.r))
				for rock in g.reefs:
					for other in g.reefs:
						if rock!=other: assert(rock.p.distance_to(other.p)>rock.r+other.r+85)
				n+=1
				total+=g.reefs.size()
	print("reef rooms ",n," reefs ",total)
	g.begin(12)
	g.energy=0
	g.enter(4)
	g.p=Vector2(295,170)
	g.lock_on(g.wonders[0].p)
	assert(not g.target)
	g.bag=[16]
	assert(g.charge_gain("海战")==100 and g.charge_gain("精英")==150 and g.charge_gain("首领")==200)
	g.region(5)
	g.enter(11)
	g.p=Vector2(320,180)
	var lord=g.enemies[0]
	g.attack(lord)
	g.energy=100
	g.lock_on(lord.p-Vector2(24,0))
	g.fishing(1.5)
	g.release_line()
	assert(g.energy==0 and lord.lost==8)
	g.begin(39)
	g.enter(1)
	g.bag=[]
	var first=g.enemies[0]
	g.hit(first,20)
	assert(first.open>0)
	g.lock_on(first.p)
	g.fishing(.95)
	g.release_line()
	assert(g.energy==0)
	g.hit(first,100)
	g.cleared()
	assert(g.energy==50)
	print("PASS feedback")
	g.queue_free()
	await process_frame
	await create_timer(.3).timeout
	quit()