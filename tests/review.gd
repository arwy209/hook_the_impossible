extends SceneTree
func _initialize():
	call_deferred("test")
var attempt=0
func test():
	var g=load("res://sea.tscn").instantiate()
	g.file="user://review07.cfg"
	root.add_child(g)
	g.profile.tutorial=true
	var angler="--angler" in OS.get_cmdline_user_args()
	var tether=angler and "--no-tether" not in OS.get_cmdline_user_args()
	var explore="--explore" in OS.get_cmdline_user_args()
	var retain="--retain" in OS.get_cmdline_user_args()
	var rotate="--rotate" in OS.get_cmdline_user_args()
	var series="--series" in OS.get_cmdline_user_args()
	var elapsed=0.0
	var stats=[[0,0],[0,0],[0,0],[0,0]]
	var seeds=[31,72,100,31,72,100]
	if series:
		seeds=range(731,901)
		attempt=3
	for sd in seeds:
		if "--ten" in OS.get_cmdline_user_args() and sd>=741: break
		if "--paired" in OS.get_cmdline_user_args() and sd>=755: break
		if "--paired" not in OS.get_cmdline_user_args() and elapsed>=(21600 if "--long" in OS.get_cmdline_user_args() else 7200): break
		if not series or sd==731:
			g.profile.recipes=[]
			g.profile.seen=[]
			g.profile.flags=[]
			g.profile.marks=[]
			g.profile.crossings=[]
			g.profile.wins=0
		attempt+=1
		if explore:
			g.captain=(sd-731)%3
			g.double_tide=g.available("market") and sd%2==0
		if rotate:
			g.captain=int((sd-731)/4)%3
			var next=(sd-731)%4
			g.charter=next if sd>731 and g.charter_open(next) else 0
		if "--weather" in OS.get_cmdline_user_args(): g.conditions=1+((sd-731)%7)
		g.begin(sd)
		if "--immortal" in OS.get_cmdline_user_args(): g.god=true
		var casts=0
		var hits=[]
		
		for z in 6:
			if g.hp<=0: break
			var route=[1]
			for goal in [2,3,4,5,6,0,7,8,9,10,11]:
				var paths=[[route.back()]]
				var seen=[]
				while paths:
					var path=paths.pop_front()
					var at=path.back()
					if at==goal:
						route.append_array(path.slice(1))
						break
					if at in seen: continue
					seen.append(at)
					for child in g.LINKS[at]: paths.append(path+[child])
			for i in route:
				if g.hp<=0: break
				if i!=g.index:
					var d=g.MAP[i]-g.MAP[g.index]
					g.p=g.gate(d)
					g.door_delay=0
					assert(g.passage(d))
				assert(g.index==i)
				if g.shoal:
					casts+=1
					g.fish_click(g.shoal[int("--rough" in OS.get_cmdline_user_args())].p)
					for n in (66 if "--rough" in OS.get_cmdline_user_args() else 58):
						g.tick(1.0/45,Vector2.ZERO,g.p,false)
						if angler and g.catch_id>=0 and g.haul>=.74: g.fish_click(g.p)
					assert(g.inlet and not g.enemies and g.basket)
					g.interact()
				if attempt>3 and g.room.spots and g.room.spots[0].get("sign_id","")=="hunter":
					assert(g.try_pool(g.room.spots[0].p))
					g.drift(1.8)
					casts+=1
				var steer=Vector2.ZERO
				var t=0
				while not g.room.clear and t<18000:
					t+=1
					if g.hp<=0: break
					if g.hp<=4 and g.med: g.med=0; g.hp+=2
					if g.cat>=g.paw_limit() and g.inv<=0 and g.hp<=3: g.cat_skill()
					if not g.enemies:
						g.tick(1.0/45,Vector2.ZERO,g.p,false)
						continue
					var e=g.enemies[0]
					for a in g.enemies:
						if a.p.distance_to(g.p)<e.p.distance_to(g.p): e=a
					var dir=g.p.direction_to(e.p)
					var d=g.p.distance_to(e.p)
					if d<148: dir=dir.orthogonal()
					if attempt>3:
						if t%5==1: steer=dodge(g,e)
						dir=steer
					if g.target and g.progress>=1: g.release_line()
					if (not explore or not g.cores or i==11 or "--hunter" in OS.get_cmdline_user_args()) and e.open>1.5 and d<200 and g.energy>=100*g.cost(g.part(e,e.p),e) and e.lost<0 and g.part(e,e.p) not in g.cores: g.lock_on(e.p)
					if angler and "--no-return" not in OS.get_cmdline_user_args() and g.counter and t%6==0 and not g.target:
						for hazard in g.hazards:
							if hazard.k in ["storm","smash"] and hazard.t<.42 and g.p.distance_to(hazard.p)<225:
								g.lock_on(hazard.p)
								break
					var hp=g.hp
					if tether and t%98==1: g.set_tether(e.p)
					if tether and t%98==22: g.snap_tether()
					g.tick(1.0/45,dir,e.p,true)
					if hp>g.hp: hits.append(g.cause)
					g.effects.clear()
				if g.hp<=0: break
				assert(g.room.clear)
				if explore and g.wonders:
					if g.room.w==9:
						for star in g.room.stars.duplicate():
							g.p=star
							g.collect(.016)
					var w=g.wonders[0]
					g.p=g.slide_reef(w.p-Vector2(78,0),9)
					if g.energy>=100*g.cost(w.core,w):
						g.lock_on(w.p)
						for tick in 95:
							g.tick(1.0/60,Vector2.ZERO,w.p,false)
							if g.progress>=1:
								g.release_line()
								break
						g.expose()
				if attempt>3 and g.room.spots and not g.room.spots[0].has("mirror") and g.room.spots[0].get("sign_id","")!="hunter":
					if g.try_pool(g.room.spots[0].p):
						for n in 66:
							g.tick(1.0/45,Vector2.ZERO,g.p,false)
							if angler and g.catch_id>=0 and g.haul>=.74: g.fish_click(g.p)
						casts+=1
				if attempt>3 and g.basket and (not retain or g.basket.size()>=g.storage()):
					g.selected_fish=g.basket.size()-1 if retain else 0
					g.mode="map"
					if "--forge" in OS.get_cmdline_user_args() and g.basket[g.selected_fish] in [4,5,6] and g.gold>=8: g.forge()
					else: g.use_fish(g.room.kind=="商店" and (not explore or not g.available("market")))
					g.mode="play"
				if angler:
					for slot in g.basket.size():
						if g.build_stage(g.basket[slot])>g.build_stage(g.lure()): g.equip_slot(slot)
				if not series and i==11: print("Boss ",z," sec ",t/45.0)
				if g.room.kind=="商店":
					if attempt>3 and g.hp<5: g.buy(-2,9)
					for a in g.stalls.duplicate():
						if a.id>=0: g.p=a.p; g.interact()
				elif i!=0:
					g.interact()
					if g.mode=="reward": g.action("item"+str(g.room.goods[0]))
					if g.mode=="event": g.back_action()
				if i==11 and g.index==11:
					if not series: print(sd," zone ",z," total sec ",int(g.time)," gold ",g.gold," bag ",g.bag," cores ",g.cores," kills ",g.killed)
					g.interact()
		stats[g.charter][0]+=1
		stats[g.charter][1]+=int(g.mode=="win")
		elapsed+=g.time
		if series:
			print("audit ",sd," strain ",g.strain," gear ",g.bag," fish ",g.basket," path ",g.sky," school ",g.migration," ending ",g.ending)
			print("voyage ",sd-730," z ",g.zone+1," room ",g.index," gold ",g.gold," items ",g.bag.size()," cores ",g.cores.size()," hp ",g.hp," returns ",g.counter_hits," build ",g.build_stage(g.lure())," simulated seconds ",int(elapsed)," seen ",g.profile.seen.size()," victory ",g.mode=="win")
			continue
		print(sd," sec ",int(g.time)," zone ",g.zone," room ",g.index," HP ",g.hp," casts ",casts," seen ",g.profile.seen.size()," damage ",hits)
	if series: print("unseen ",g.catalogs().reduce(func(a,b):return a+b,[]).filter(func(n):return n not in g.profile.seen))
	print("PASS review ",stats," marks ",g.profile.marks.size()," weather ",g.profile.crossings.size()," sec ",int(elapsed)," seen ",g.profile.seen.size())
	g.queue_free()
	await process_frame
	await create_timer(.3).timeout
	quit()
func dodge(g,enemy):
	var best=INF
	var result=Vector2.ZERO
	for i in 8:
		var a=Vector2.from_angle(i*TAU/8)
		var q=g.slide_reef(g.p+a*42,9)
		var score=absf(q.distance_to(enemy.p)-138)*.55+q.distance_to(g.CENTER)*.11
		if q.distance_to(g.p)<27: score+=47
		for e in g.enemies:
			var d=q.distance_to(e.p)
			score+=maxf(0,68+e.r-d)*3
			if e.t<.78 and e.i in [0,2,3,6,7,8,11]:
				score+=maxf(0,e.r+30-g.near(q,e.p,e.p+e.p.direction_to(e.mark)*245))*3
		for h in g.hazards:
			if h.k=="shot":
				score+=maxf(0,22-g.near(q,h.p+h.v*.17,h.p+h.v*.44))*6
			elif h.k in ["smash","storm","oil","shock","glob"]: score+=maxf(0,h.r+19-q.distance_to(h.p))*5
		if score<best:
			best=score
			result=a
	return result