extends SceneTree
func _initialize():
	call_deferred("test")
func test():
	var main=load("res://sea.tscn").instantiate()
	main.file="user://lab-test-owner.cfg"
	root.add_child(main)
	main.profile.tutorial=true
	main.begin(119)
	main.gold=47
	var button=InputEventKey.new()
	button.keycode=KEY_F2
	button.pressed=true
	main._input(button)
	var g=root.get_child(root.get_child_count()-1)
	var lab=g.lab
	assert(lab and g!=main)
	assert(lab.valid(lab.snapshot()))
	for j in lab.tabs.size()+1:
		lab.group=j
		for k in 2:
			lab.page=k
			lab.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			assert(lab.actions.size()>18)
			if k==0 and j in [1,8]:
				var img=root.get_texture().get_image()
				img.resize(800,450)
				img.save_png("user://designcheck%d.png"%j)
			if j==1 and k==0:
				var click=InputEventMouseButton.new()
				click.button_index=MOUSE_BUTTON_LEFT
				click.position=Vector2(240,78)
				click.pressed=true
				g._input(click)
				assert(g.tune.power==7)
	g.lab_rules[0]=[6,0,2,100,1,3,0]
	var before=g.gold
	lab.trigger(6)
	lab.trigger(6)
	assert(g.gold==before+3)
	g.tune.power=15
	g.bag=[]
	g.bag=[39]
	g.pledged=200
	g.contract=0
	g.mode="pledge"
	g.room.goods=[56]
	g.sign_contract()
	assert(g.cap()==150 and not 56 in g.bag)
	g.pledged=0
	g.bag=[]
	assert(g.power()==15)
	g.GRADES[0]=1
	g.ITEMS[0][3]=33
	g.KITS[0].clear()
	lab.slot=99
	lab.save_slot()
	lab.restore(lab.defaults)
	assert(g.tune.power==6 and g.GRADES[0]==3 and g.ITEMS[0][3]==20 and g.KITS[0].size()==4)
	lab.load_slot()
	assert(g.tune.power==15 and g.GRADES[0]==1 and g.ITEMS[0][3]==33 and g.KITS[0].is_empty())
	for z in 6:
		lab.sea=z
		for kind in ["海战","精英","首领","商店","宝藏","奇遇","鲸契","秘境"]:
			lab.launch_room(kind)
			assert(g.room.kind==kind)
	lab.anchor=true
	lab.target_dummy()
	g.cast(Vector2.RIGHT)
	for j in 100: g.tick(.01,Vector2.ZERO,Vector2(435,180),false)
	assert(lab.damage>0)
	lab.exit_lab()
	assert(main.visible and main.gold==47 and main.run_seed==119)
	await process_frame
	main.sound.silence()
	await create_timer(.4).timeout
	main.queue_free()
	await process_frame
	print("PASS designer")
	quit()