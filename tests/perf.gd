extends SceneTree
func _initialize():
	call_deferred("test")
func test():
	var g=load("res://sea.tscn").instantiate()
	g.file="user://perf.cfg"
	root.add_child(g)
	g.profile.tutorial=true
	g.begin(31)
	g.region(5)
	g.enter(11)
	g.intro=0
	g.god=true
	g.cores=range(10)
	for i in 10: g.ranks[i]=2
	g.bag=[1,2,10,8,22]
	for j in 9: g.spawn(j,Vector2(420,164)+Vector2.from_angle(j*TAU/9)*90)
	var start=Time.get_ticks_usec()
	var peak=0
	var worst=0
	var frames=[]
	var prev=start
	var cpu=0.0
	var focused=0
	for j in 900:
		g.cast(Vector2.from_angle(j*.03))
		peak=maxi(peak,g.hooks.size())
		worst=maxi(worst,g.hazards.size())
		cpu+=Performance.get_monitor(Performance.TIME_PROCESS)
		focused+=int(root.has_focus())
		await process_frame
		var now=Time.get_ticks_usec()
		frames.append(now-prev)
		prev=now
	frames.sort()
	print("p95 ms ",frames[855]/1000.0," p99 ms ",frames[891]/1000.0)
	print("BENCH ",root.size," avg fps ",900000000.0/(Time.get_ticks_usec()-start)," peak hooks ",peak," hazards ",worst," focused ",focused," process ms ",cpu*1000/900)
	g.set_process(false)
	g.sound.silence()
	await create_timer(.45).timeout
	g.queue_free()
	await process_frame
	await create_timer(.3).timeout
	quit()