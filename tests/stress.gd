extends SceneTree
func _initialize():
	call_deferred("test")
func test():
	var g=load("res://sea.tscn").instantiate()
	g.file="user://stress.cfg"
	root.add_child(g)
	g.profile.tutorial=true
	for j in 5:
		g.begin(98)
		g.enter(11)
		g.god=true
		g.debug_action("set"+str(j),j)
		var max_hooks=0
		var max_fx=0
		var max_fields=0
		for frame in 3600:
			if g.enemies.size()<8: g.spawn(frame%11,Vector2(300,155)+Vector2.from_angle(frame)*150)
			g.tick(1.0/60,Vector2.from_angle(frame*.011),g.enemies[0].p,true)
			for f in g.effects.duplicate():
				f.t-=1.0/60
				if f.t<=0: g.effects.erase(f)
			max_hooks=maxi(max_hooks,g.hooks.size())
			max_fx=maxi(max_fx,g.effects.size())
			max_fields=maxi(max_fields,g.hazards.size())
			assert(g.hooks.size()<=36 and g.effects.size()<=180 and g.hazards.size()<=120)
		print(j," peak hooks/FX/hazards ",[max_hooks,max_fx,max_fields]," kills ",g.killed)
	print("PASS stress")
	g.queue_free()
	await process_frame
	await create_timer(.3).timeout
	quit()