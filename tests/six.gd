extends SceneTree
func _initialize():
	call_deferred("test")
func test():
	var g=load("res://sea.tscn").instantiate()
	g.file="user://eight-qa.cfg"
	root.add_child(g)
	g.profile.tutorial=true
	g.begin(981)
	g.set_process(false)
	assert(g.intro>0)
	assert(g.ITEMS.size()==g.GRADES.size())
	for i in 5: assert(i in g.GRADES)
	for sd in 100:
		g.begin(44+sd)
		for i in g.offer(4): assert(g.GRADES[i]<4)
	g.profile.flags=["ink","market"]
	var schools={}
	for sd in range(1,9):
		g.begin(sd)
		schools[g.current_school()]=true
		var before_school=g.current_school()
		g.fish_click(g.shoal[1].p)
		g.drift(1.5)
		assert(g.current_school()!=before_school)
		g.leave_cove()
		assert(g.enemies.size()==2)
	assert(schools.size()==8)
	for f in 7:
		g.basket=[f]
		g.equipped=0
		g.bag=[]
		g.cores=[]
		assert(g.build_stage(f)==1)
		g.cores=[g.PAIRS[f]]
		assert(g.build_stage(f)==2)
		g.bag=[g.KITS[f][0]]
		assert(g.build_stage(f)==3)
		g.remove_slot(0)
		assert(g.build_stage(g.lure())==0)
	g.begin(114)
	g.config["自动收竿"]=0
	g.fish_click(g.shoal[0].p)
	g.drift(.73)
	g.fish_click(g.p)
	assert(g.counter==1 and g.bonus_casts==3)
	g.enter(11)
	var boss=g.enemies[0]
	g.attack(boss)
	var h=g.hazards[0]
	g.lock_on(h.p)
	assert(g.counter==1 and g.hazards.has(h))
	g.foes(.51)
	boss.guard=1
	var before=boss.h
	g.inv=0
	g.field(g.p+Vector2(0,33),"shot",4,3)
	g.lock_on(h.p)
	assert(g.inv>=.84 and not g.hazards.any(func(b):return b.k=="shot"))
	assert(g.counter==0 and not g.hazards.has(h) and boss.guard<=0 and boss.h<before)
	g.cat=3
	g.enter(0)
	g.p=g.stalls[1].p
	g.interact()
	g.action("sign")
	assert(g.paw_limit()==5 and g.cat==0)
	g.region(1)
	assert(g.paw_limit()==5)
	g.cat=3
	g.inv=0
	g.cat_skill()
	assert(g.inv==0)
	g.cat=5
	g.cat_skill()
	assert(g.inv==2.2 and g.cat==0)
	g.begin(123)
	assert(g.paw_limit()==3 and g.counter==0)
	for z in 6:
		g.region(z)
		assert(g.intro>0 and not g.intro_boss)
		g.enter(11)
		assert(g.intro>0 and g.intro_boss)
		var e=g.enemies[0]
		assert(e.i==g.LORDS[z])
		for k in [-1]+g.PART[e.i]:
			e.lost=k
			for phase in [1.0,.5,.2]:
				e.h=g.LIFE[e.i]*phase
				for j in 4:
					g.hazards.clear()
					g.attack(e)
					if k==8: assert(g.hazards.all(func(hz):return hz.k!="storm"))
					if k==7: assert(g.hazards.all(func(hz):return hz.k!="whirl"))
					if k==3: assert(g.hazards.all(func(hz):return hz.k!="glob"))
					if k==6: assert(g.hazards.all(func(hz):return hz.k!="smash"))
		for n in 120: g.foes(.016)
	g.cores=[0,2,3,4,6,9]
	g.basket=[1]
	g.equipped=0
	assert(g.cost(1,{i=6})==1 and g.cost(7,{i=9})==3 and g.cost(8,{i=12})==1 and g.cost(4,{i=7})==1)
	g.bag=[4]
	g.cores.append(1)
	g.on_kill(12)
	g.finish(true)
	g.profile.recipes=[]
	g.read_game()
	assert(1 in g.profile.recipes)
	g.sound.danger(true,5,true)
	assert(g.sound.heartbeat.playing and g.sound.songs[2].pitch_scale>1.1)
	g.sound.danger(false,0,false)
	assert(not g.sound.heartbeat.playing)
	print("PASS counter, 7 recipes, grades, claw debt, six intros, phase and removal, audio states")
	g.sound.silence()
	await create_timer(.32).timeout
	g.queue_free()
	await process_frame
	quit()
