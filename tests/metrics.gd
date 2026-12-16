extends SceneTree
func _initialize():
	call_deferred("test")
func test():
	var g=load("res://sea.tscn").instantiate()
	g.file="user://metrics.cfg"
	root.add_child(g)
	g.profile.tutorial=true
	g.begin(4321)
	g.sailing=124
	g.enter(0); g.stalls=[]
	var step=1.0/120
	var n=0
	while g.vel.x<114.99 and n<60:
		g.tick(step,Vector2.RIGHT,g.p+Vector2.RIGHT,false)
		n+=1
	print("to115 ms ",roundi(n*step*1000))
	var start=g.p
	n=0
	while g.vel.length()>0 and n<60:
		g.tick(step,Vector2.ZERO,g.p+Vector2.RIGHT,false)
		n+=1
	print("stop ms ",roundi(n*step*1000)," drift ",g.p.distance_to(start))
	g.cast(Vector2.RIGHT)
	n=0
	while g.hooks and n<200:
		g.move_hooks(step)
		n+=1
	print("empty ms ",roundi(n*step*1000))
	for i in [0,3,6,11,12]:
		var samples=[]
		for sd in [31,72,100]:
			g.begin(sd)
			g.god=true
			g.enter(0); g.stalls=[]
			if i>=11:
				g.bag=[0,4]
				g.cores=[0]
			var e=g.spawn(i,Vector2(261,180))
			n=0
			while e.h>0 and n<120*120:
				g.tick(step,Vector2.ZERO,e.p,true)
				g.effects.clear()
				n+=1
			samples.append(snappedf(n*step,.01))
		print(i," TTK ",samples)
	print("PASS metrics")
	g.queue_free()
	await process_frame
	await create_timer(.3).timeout
	quit()