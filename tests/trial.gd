extends SceneTree
var g
var harbor
var failed=0
func _initialize():
	call_deferred("test")
func verify(ok,note):
	if not ok:
		failed+=1
		print("FAIL ",note)
func click(pos,right=false,down=true):
	var e=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_RIGHT if right else MOUSE_BUTTON_LEFT
	e.pressed=down
	e.position=pos+g.position
	g._input(e)
func shot(id):
	if DisplayServer.get_name()=="headless": return
	g.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var image=root.get_texture().get_image()
	image.resize(800,450,Image.INTERPOLATE_LANCZOS)
	image.save_png("user://trial_"+id+".png")
func fight():
	var old=g.stage
	for frame in 6000:
		if not g.combat_now() or old!=g.stage: return
		var e=g.enemies[0]
		for mob in g.enemies:
			if mob.p.distance_to(g.p)<e.p.distance_to(g.p): e=mob
		g.mouse=e.p
		var v=g.p.direction_to(e.p)
		var dist=g.p.distance_to(e.p)
		var dir=v.orthogonal()*(1 if frame%160<80 else -1)
		if dist>185: dir=v
		if dist<105: dir=-v
		dir=(dir+(Vector2(320,180)-g.p)*.002).normalized()
		g.freeze=0
		g.tick(.016,dir,e.p,true)
	verify(false,"stuck "+old)
func test():
	harbor=load("res://sea.tscn").instantiate()
	harbor.file="user://trial_check.cfg"
	root.add_child(harbor)
	await shot_title()
	var keep=harbor.profile.duplicate(true)
	g=harbor.launch_trial()
	g.set_process(false)
	g.start_trip(72)
	await shot("water")
	click(g.POOLS[0])
	g._process(1.1)
	verify(g.stage=="choice","bite")
	await shot("choice")
	g.decide("risk")
	g._process(.5)
	await shot("risk")
	click(Vector2.ZERO)
	verify(g.prize==9,"risk")
	g.decide("sail")
	g._process(.1)
	await shot("eel")
	var eel=g.enemies[0]
	eel.open=2.0
	click(eel.p,true)
	for i in 59: g.tick(.016,Vector2.ZERO,eel.p,false)
	click(eel.p,true,false)
	verify(0 in g.cores and eel.lost==0 and g.energy==0,"steal")
	fight()
	print("eel ",g.stage," hp ",g.hp)
	g.decide("swim")
	verify(g.energy==100 and g.lure()==-1,"release")
	fight()
	print("shoal ",g.stage," hp ",g.hp)
	g.switch("market")
	g.equipped=0
	g.basket=[9]
	g.hp=2
	await shot("market")
	g.decide("sell")
	g.decide("sell")
	g.decide("twin")
	g.decide("repair")
	verify(g.hp==5 and g.gold==0 and g.lure()==-1,"shop")
	g.decide("leave")
	await shot("pact")
	g.decide("blood")
	verify(g.signed and g.hp==3 and g.has(1),"deal")
	for i in 64: g.tick(.016,Vector2.DOWN,g.p,false)
	await shot("boss")
	g.inv=0
	g.hurt("冲撞",6,g.p)
	verify(g.stage=="loss" and g.last_contact.damage==3,"death")
	await shot("loss")
	g.decide("again")
	verify(g.run_seed==72 and not g.signed and not g.cores and g.stage=="water" and not g.damage_log,"retry")
	click(g.POOLS[1])
	g._process(1.1)
	g.decide("risk")
	g._process(4)
	verify(g.stage=="take" and g.prize<0,"timeout")
	var wins=[0,0]
	var reached=[0,0]
	for sd in range(1,13):
		for path in 2:
			g.start_trip(sd)
			click(g.POOLS[path])
			g._process(1.1)
			g.decide("keep")
			g.decide("sail")
			verify(g.lure()==[12,9][path],"lure")
			fight()
			g.decide("carry")
			fight()
			if g.stage!="market": continue
			reached[path]+=1
			if g.hp<4: g.decide("repair")
			else: g.decide("twin")
			g.decide("leave")
			g.decide("pass")
			fight()
			if g.stage=="return":
				wins[path]+=1
				g._process(4)
				verify(g.stage=="end","end")
	verify(reached==[12,12] and wins[0]>0 and wins[1]>0,"both builds can finish")
	print("24 bot attempts: market ",reached," wins ",wins)
	g.start_trip(5)
	g.switch("eel")
	g.enemies=[]
	g.p=Vector2(90,180)
	g.basket=[12]
	g.equipped=0
	var a=g.spawn(1,Vector2(250,180))
	var b=g.spawn(1,Vector2(302,180))
	a.born=0
	b.born=0
	g.cast(Vector2.RIGHT)
	for i in 33: g.move_hooks(.01)
	verify(a.h<26 and b.h<26,"pierce")
	g.start_trip(23)
	g.switch("eel")
	g.basket=[9]
	g.equipped=0
	g.enemies=[]
	var victim=g.spawn(1,g.p+Vector2(82,28))
	victim.born=0
	g.cast(Vector2.RIGHT)
	for i in 115: g.move_hooks(.01)
	verify(victim.h<26,"wide blade")
	g.gamble=true
	g.echo_bait=true
	g.shots=2
	g.cd=0
	g.cast(Vector2.RIGHT)
	verify(g.hazards.any(func(h):return h.k=="echo"),"echo")
	g.echo_bait=false
	g.shots=4
	g.cd=0
	g.cast(Vector2.RIGHT)
	verify(g.energy==150,"tide")
	g.switch("market")
	g.decide("leave")
	g.cores=[0]
	g.decide("trade")
	verify(g.signed and not g.cores and g.hp==5,"trade")
	g.inv=0
	g.field(g.p,"smash",44,.8)
	g.foes(.1)
	verify(g.hp==5,"no preview damage")
	g.hazards[0].t=.01
	g.foes(.015)
	verify(g.hp==3 and g.strikes and g.last_contact.source=="蟹钳重砸","impact")
	g.freed=9
	g.switch("return")
	g._process(2.3)
	await shot("return")
	g._process(1)
	await shot("end")
	g.go_home()
	await process_frame
	verify(harbor.profile==keep and harbor.visible and harbor.is_processing(),"save isolation")
	harbor.sound.silence()
	await create_timer(.4).timeout
	harbor.queue_free()
	await process_frame
	print("TRIAL failures=",failed)
	quit(failed)
func shot_title():
	if DisplayServer.get_name()=="headless": return
	g=harbor
	await shot("title")
