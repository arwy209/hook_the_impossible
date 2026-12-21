extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var g=load("res://sea.tscn").instantiate()
	g.file="user://dueltest.cfg"
	root.add_child(g)
	g.set_process(false)
	for moving in [false,true]:
		var lost=[]
		for z in 6:
			g.begin(544)
			g.region(z)
			g.enter(11)
			g.intro=0
			g.p=Vector2(193,180)
			for j in 720:
				var dir=Vector2(cos(j*.036),sin(j*.036)) if moving else Vector2.ZERO
				g.tick(1.0/45,dir,g.enemies[0].p,false)
				g.effects.clear()
				if g.hp==0: break
			lost.append(6-g.hp)
		print("16s no fire, moving=",moving," HP lost ",lost)
	for choice in 3:
		var frames=0
		var wounds=0
		var wins=0
		for sd in range(1,21):
			g.begin(sd)
			g.intro=0
			g.fish_click(g.shoal[choice].p)
			g.drift(1.8)
			g.enter(4)
			g.intro=0
			for j in 1350:
				var x=g.enemies[0].p if g.enemies else g.p
				if j%104==1: g.set_tether(x)
				if j%104==33: g.snap_tether()
				g.tick(1.0/45,Vector2(cos(j*.041),sin(j*.041)),x,true)
				g.effects.clear()
				frames+=1
				if g.room.clear or g.hp==0: break
			wins+=int(g.room.clear)
			wounds+=6-g.hp
		print("choice ",choice," won ",wins," frames ",frames," wounds ",wounds)
	print("PASS duel")
	g.queue_free()
	await process_frame
	await create_timer(.9).timeout
	quit()
