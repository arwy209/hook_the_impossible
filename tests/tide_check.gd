extends SceneTree
var g
var failures=[]
var checks=0
const DT=1.0/60

func _initialize():
	call_deferred("run")

func expect(ok,why):
	checks+=1
	if not ok:
		failures.append(why)
		if failures.size()<12: print("FAIL ",why)

func frame(d=Vector2.ZERO):
	g.step(DT,d)

func test_line(kind,method):
	g.begin(123+kind)
	g.start_line(kind,g.spots[0].p,0)
	for t in 1200:
		if not g.fishing: break
		match method:
			0: g.holding=false
			1: g.holding=true
			2: g.holding=not g.fishing.out
			3:
				if t%16==0: g.holding=not g.fishing.out
		frame()
	return g.caught==1

func autoplay(n,novice=false,still=false):
	g.begin(n)
	var slow_frames=0
	var memories=0
	for t in 12000:
		if g.page=="result": break
		if g.page=="after":
			g.press(KEY_ENTER if n%2==0 else KEY_W)
			continue
		var direction=Vector2(cos(t*DT*1.87),sin(t*DT*1.87))
		if g.fishing:
			if t%(20 if novice else 9)==0: g.holding=not g.fishing.out
		elif g.foes:
			g.aim=g.foes[0].p
			if not novice and g.can_take(g.foes[0]) and g.energy:
				g.click(g.aim,true)
				memories+=1
			if g.boss and g.cargo>=0: g.press(KEY_F)
			else: g.holding=true
			if not novice and not still and g.foes and g.foes[0].st=="attack" and g.cooldown<=0: g.evade(direction)
		elif g.idle():
			if not g.has(0) and g.energy>0: g.click(g.SKY,true)
			if not g.charted():
				if g.marked[g.cove]: g.press(KEY_G)
				if g.bait==0: g.buy(1)
				g.press(KEY_R)
			else:
				if g.coins>=3 and g.hp<g.maxhp-2: g.buy(0)
				g.press(KEY_E)
		frame(Vector2.ZERO if novice or still else direction)
		slow_frames=t
	expect(g.page=="result","stuck seed "+str(n)+" "+str(g.page)+" "+str(g.foes))
	return [g.win,slow_frames/60.0,g.hp,memories]

func run():
	g=load("res://undertow_demo/game.tscn").instantiate()
	g.test_mode=true
	g.file="user://undertow_test_"+str(Time.get_ticks_usec())+".cfg"
	root.add_child(g)
	g.set_process(false)
	g.press(KEY_ENTER)
	expect(g.page=="sea" and g.gear.size()==2 and g.gear[0]!=g.gear[1],"start")
	g.click(g.spots[0].p)
	expect(g.fishing and g.bait==3,"cast")
	g.press(KEY_X)
	expect(g.idle() and g.foes.size()==0 and g.bait==3,"abort")
	g.bait=0
	g.press(KEY_B)
	g.press(KEY_2)
	g.press(KEY_B)
	expect(g.bait==1 and g.overlay=="","bait recovery")
	g.coins=10
	var i=g.stock[0]
	g.buy(2)
	g.buy(2)
	expect(g.coins==5 and i in g.gear,"no double buy")
	g.begin(26)
	g.spots[0].id=4
	g.cast(0)
	for t in 260:
		g.holding=not g.fishing.out
		frame()
		if g.fishing and g.fishing.surf: break
	g.press(KEY_X)
	expect(g.foes.size()==1 and g.fishing.is_empty(),"surface threat")
	g.aim=g.foes[0].p
	g.holding=true
	frame()
	expect(g.shots.size()>0,"release to fire")
	g.begin(49)
	g.cargo=3
	g.press(KEY_F)
	expect(g.fishing.id==6 and g.cargo<0 and g.bait==4,"big bait")
	g.press(KEY_X)
	g.begin(4)
	var e=g.enemy(2,Vector2(420,165))
	g.click(e.p,true)
	expect(g.active==0,"no early steal")
	e.open=1
	g.click(e.p,true)
	g.click(e.p,true)
	expect(g.active==4 and e.used and g.energy==1,"steal once")
	g.energy=0
	var x=g.enemy(1,Vector2(200,165))
	x.open=1
	g.click(x.p,true)
	expect(not x.used and g.active==4,"no free steal")
	g.hp=1
	g.hurt("test")
	expect(g.page=="result" and not g.win and g.data.relics==0,"death no bank")
	g.press(KEY_R)
	expect(g.hp==g.maxhp and g.active==0,"retry fresh")
	for state in 8:
		for zone in 3:
			g.sector=zone
			g.active=state
			g.zone()
			expect(g.sea==state and g.spots.size()==(4 if (state&3)==3 else 3),"combo")
			expect(g.nearest()>=0,"valid spot")
	for order in [[0,1,2],[0,2,1],[1,0,2],[1,2,0],[2,0,1],[2,1,0]]:
		g.begin(33)
		g.energy=3
		for j in order: g.acquire(j)
		expect(g.spots.size()==4 and g.energy==0 and g.active==7,"order")
	g.bank()
	g.record(0,55)
	g.record(0,25)
	g.data.shells=12
	for j in 3: g.build()
	g.pick()
	g.select_memory()
	g.save()
	g.data.memory=0
	g._reload()
	expect(g.data.records[0]==55 and g.data.memory==1 and g.data.relics==7 and g.data.port==3,"persistence")
	g.begin(12)
	expect(g.sea==1 and g.active==0 and g.gear[0]==0,"bounded starting memory")
	g.sector=1
	g.zone()
	expect(g.sea==0 and g.active==0,"no leak")
	g.data.memory=0
	g.data.pick=-1
	var rates=[0,0,0,0]
	for j in 8:
		for m in 4:
			if test_line(j,m): rates[m]+=1
	print("Catch results /8 idle, hold, read, delayed: ",rates)
	expect(rates[2]==8 and rates[0]==0 and rates[1]<3,"input matters")
	var wins=0
	var duration=0.0
	var steals=0
	for n in range(1,13):
		var result=autoplay(n)
		wins+=int(result[0])
		duration+=result[1]
		steals+=result[3]
		print("voyage ",n," ",result)
	expect(wins>0,"no victory")
	var novice_wins=0
	for n in range(1,13):
		var sample=autoplay(n,true)
		novice_wins+=int(sample[0])
	print("No movement, no enemy steal wins ",novice_wins)
	var fixed=0
	for n in range(1,13): fixed+=int(autoplay(n,false,true)[0])
	print("stationary fast wins ",fixed)
	g.begin(33)
	g.marked[0]=true
	g.press(KEY_E)
	expect(not g.boss,"gate one")
	g.spots[0].done=true
	g.press(KEY_G)
	g.marked[1]=true
	g.press(KEY_G)
	expect(g.spots[0].done and g.cove==0,"revisit")
	g.press(KEY_E)
	expect(g.boss,"gate two")
	g.intro=0
	g.foes[0].used=true
	g.hit(g.foes[0],1000)
	g.press(KEY_X)
	expect(g.boss and g.foes.size()==1 and g.foes[0].used and g.fishing.is_empty(),"boss escapes")
	g.hit(g.foes[0],1000)
	g.land()
	g.press(KEY_W)
	expect(g.sector==1 and g.windward and g.bait==5,"risk route")
	for n in range(1,101):
		g.begin(n)
		for k in 3:
			g.sector=k
			g.zone()
			for side in 2:
				for r in g.rocks:
					expect(g.boat.distance_to(r.p)>r.r+12,"boat overlap")
					for s in g.spots:
						expect(s.p.distance_to(r.p)>r.r+4,"spot overlap")
				g.cross()

	print("Wins ",wins,"/12 mean seconds ",duration/12," steal attempts ",steals)
	print("checks ",checks," failures ",failures.size())
	g.queue_free()
	await process_frame
	quit(1 if failures else 0)
