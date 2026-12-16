extends SceneTree
func _initialize():
	call_deferred("test")
func test():
	var g=load("res://sea.tscn").instantiate()
	g.file="user://tides.cfg"
	root.add_child(g)
	g.profile.tutorial=true
	var layouts={}
	for sd in range(1,301):
		g.begin(sd)
		layouts[str(g.MAP)]=true
		var seen=[1]
		var pos=0
		while pos<seen.size():
			var i=seen[pos]
			pos+=1
			for j in g.LINKS[i]:
				assert((g.MAP[i]-g.MAP[j]) in g.WIND and i in g.LINKS[j])
				if j not in seen and j!=12: seen.append(j)
		assert(seen.size()==12)
		assert(g.LINKS[12]==[10] and g.LINKS[11]==[10])
	print("layouts ",layouts.size())
	g.begin(703)
	g.enter(1)
	var other=g.LINKS[1][0]
	var d=g.MAP[other]-g.MAP[1]
	g.p=g.gate(d)
	g.door_delay=0
	assert(not g.passage(d))
	g.room.clear=true
	g.tick(.016,d,g.p,false)
	assert(g.index==other)
	g.room.clear=true
	g.p=g.gate(-d)
	g.door_delay=0
	assert(g.passage(-d) and g.index==1)
	var market=g.rooms.find_custom(func(r):return r.kind=="商店")
	g.enter(market)
	g.gold=100
	var a=g.stalls[0]
	g.p=a.p
	g.interact()
	assert(a.id in g.bag and g.gold==100-a.price)
	g.enter(1)
	g.enter(market)
	assert(a.id not in g.room.goods)
	g.p=g.stalls.filter(func(a):return a.id==-4)[0].p
	g.interact()
	assert(g.room.roll==4 and g.gold==98-a.price)
	g.enter(0)
	g.p=g.stalls[0].p
	g.interact()
	g.back_action()
	assert(g.pledged==0 and not g.room.used)
	g.interact()
	g.action("sign")
	assert(g.cap()==200 and g.room.used and g.bag.back()>=56)
	g.enter(1)
	g.enter(0)
	assert(not g.stalls)
	g.region(1)
	assert(g.cap()==200)
	g.enter(0)
	g.cat=3
	g.p=g.stalls[1].p
	g.interact()
	g.action("sign")
	assert(g.cat==0 and g.room.used)
	g.begin(918)
	g.cores=[0,1,2]
	g.enter(0)
	g.p=g.stalls[0].p
	g.interact()
	g.action("sign")
	assert(g.room.used and g.cores==[0,1,2] and g.bag.back()>=56 and g.pledged==100)
	g.region(1)
	assert(g.cap()==200)
	g.enter(0)
	g.p=g.stalls[0].p
	g.interact()
	g.action("sign")
	assert(g.cap()==100 and g.energy<=100)
	g.begin(21)
	assert(g.cap()==300)
	print("PASS tides")
	g.queue_free()
	await process_frame
	await create_timer(.3).timeout
	quit()