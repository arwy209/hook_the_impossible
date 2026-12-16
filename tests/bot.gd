extends SceneTree
func _initialize():
	call_deferred("test")
func test():
	var g=load("res://sea.tscn").instantiate()
	g.file="user://bot.cfg"
	root.add_child(g)
	g.profile.tutorial=true
	for sd in [31,72,100]:
		g.begin(sd)
		g.god=true
		
		for z in 6:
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
				if i!=g.index:
					var d=g.MAP[i]-g.MAP[g.index]
					g.p=g.gate(d)
					g.door_delay=0
					assert(g.passage(d))
				assert(g.index==i)
				if g.shoal:
					g.fish_click(g.shoal[0].p)
					for n in 58: g.tick(1.0/45,Vector2.ZERO,g.p,false)
					assert(g.inlet and not g.enemies and g.basket)
					g.interact()
				var t=0
				while not g.room.clear and t<18000:
					t+=1
					if not g.enemies:
						g.tick(1.0/45,Vector2.ZERO,g.p,false)
						continue
					var e=g.enemies[0]
					for a in g.enemies:
						if a.p.distance_to(g.p)<e.p.distance_to(g.p): e=a
					var dir=g.p.direction_to(e.p)
					var d=g.p.distance_to(e.p)
					if d<148: dir=dir.orthogonal()
					if g.target and g.progress>=1: g.release_line()
					if e.open>1.5 and d<200 and g.energy>=100 and e.lost<0 and g.part(e,e.p) not in g.cores: g.lock_on(e.p)
					g.tick(1.0/45,dir,e.p,true)
					g.effects.clear()
				assert(g.room.clear)
				if i==11: print("Boss ",z," sec ",t/45.0)
				if g.room.kind=="商店":
					for a in g.stalls.duplicate():
						if a.id>=0: g.p=a.p; g.interact()
				elif i!=0:
					g.interact()
					if g.mode=="reward": g.action("item"+str(g.room.goods[0]))
					if g.mode=="event": g.back_action()
				if i==11 and g.index==11:
					print(sd," zone ",z," total sec ",int(g.time)," gold ",g.gold," bag ",g.bag," cores ",g.cores," kills ",g.killed)
					g.interact()
		assert(g.mode=="win")
	print("PASS bot")
	g.queue_free()
	await process_frame
	await create_timer(.3).timeout
	quit()