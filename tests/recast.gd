extends SceneTree
var g
func _initialize():
	call_deferred("test")
func mouse_event(q,right):
	var ev=InputEventMouseButton.new()
	ev.position=q
	ev.button_index=MOUSE_BUTTON_RIGHT if right else MOUSE_BUTTON_LEFT
	ev.pressed=true
	root.push_input(ev,true)
	ev.pressed=false
	root.push_input(ev,true)
func shot(id):
	if DisplayServer.get_name()=="headless": return
	g.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var pic=root.get_texture().get_image()
	pic.resize(800,450,Image.INTERPOLATE_LANCZOS)
	pic.save_png("user://"+id+".png")
func test():
	g=load("res://sea.tscn").instantiate()
	g.file="user://recast_qa.cfg"
	root.add_child(g)
	g.set_process(false)
	g.config["自动收竿"]=0
	var signs={}
	for sd in range(1,25):
		g.begin(sd)
		g.intro=0
		assert(g.mode=="play" and not g.diving and g.shoal.size()==3)
		mouse_event(g.shoal[sd%2].p,true)
		assert(g.diving and not g.basket)
		g.drift(.45)
		if sd==1: await shot("line")
		mouse_event(g.p,false)
		assert(g.basket.size()==1 and g.fish_mark(0)>0 and not g.diving)
		signs[g.fish_mark(0)]=true
		if sd==1: await shot("prize")
		g.basket.append(1)
		g.remove_slot(0)
		assert(g.fish_mark(0)==0)
	assert(signs.size()==3)
	g.begin(42)
	g.intro=0
	mouse_event(g.shoal[0].p,true)
	g.drift(3.5)
	assert(not g.shoal and not g.basket and not g.diving)
	g.interact()
	assert(not g.inlet and g.enemies)
	for z in 6:
		g.region(z)
		g.enter(1)
		g.enemies=[]
		g.waves=0
		g.cleared()
		if z>0: assert(g.room.spots)
		g.enter(11)
		assert(g.enemies[0].i==g.LORDS[z])
	g.begin(11)
	g.intro=0
	g.leave_cove()
	g.basket=[9]
	g.equipped=0
	g.mode="map"
	g.action("free")
	g.action("free")
	assert(g.return_fish==9 and not g.basket)
	g.region(1)
	g.hp=3
	g.age=1.3
	g.tick(.01,Vector2.ZERO,g.p,false)
	assert(g.hp==4 and g.return_fish<0 and g.assists==1 and g.accessible(12))
	g.enter(g.rooms.find_custom(func(r):return r.kind=="宝藏"))
	g.interact()
	assert(g.mode=="reward")
	var ignored=g.room.goods[1]
	g.action("item"+str(g.room.goods[0]))
	g.enter(12)
	g.interact()
	assert(g.mode=="reward" and ignored in g.room.goods)
	g.action("item"+str(ignored))
	assert(ignored in g.bag and g.find_count==1)
	g.enter(0)
	g.hp=2
	g.mode="pledge"
	g.contract=1
	g.sign_contract()
	assert(not g.room.used)
	g.hp=5
	g.sign_contract()
	assert(g.room.used and g.hp==3)
	g.action("retry")
	assert(g.run_seed==11 and g.hp==6 and not g.flotsam and not g.marks_on_fish and g.return_fish==-1)
	g.leave_cove()
	g.bag=[2]
	g.p=Vector2(90,180)
	for bait in [12,9]:
		g.enemies=[]
		g.hooks=[]
		g.basket=[bait]
		g.equipped=0
		g.cd=0
		var a=g.spawn(1,Vector2(250,180))
		var b=g.spawn(1,Vector2(302,180) if bait==12 else Vector2(198,208))
		a.born=0
		b.born=0
		g.cast(Vector2.RIGHT)
		for i in 110: g.move_hooks(.01)
		assert(a.h<26 and b.h<26)
	g.sound.silence()
	await create_timer(.35).timeout
	g.queue_free()
	await process_frame
	print("PASS recast 24 starts, 3 traits, 6 seas, 6 bosses, release, salvage, pledge, retry, pierce, blade")
	quit()
