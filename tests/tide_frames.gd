extends SceneTree
var g
func _initialize():
	call_deferred("run")

func shot(id):
	g.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	img.resize(800,450,Image.INTERPOLATE_NEAREST)
	var name="user://tide_"+id+".png"
	print(ProjectSettings.globalize_path(name)," -> ",img.save_png(name))

func run():
	g=load("res://undertow_demo/game.tscn").instantiate()
	g.test_mode=false
	g.file="user://tide_frames.cfg"
	root.add_child(g)
	g.set_process(false)
	await shot("port")
	var key=InputEventKey.new()
	key.keycode=KEY_ENTER
	key.pressed=true
	root.push_input(key,true)
	await process_frame
	assert(g.page=="sea")
	g.begin(11)
	g.notice=0
	g.aim=Vector2(20,20)
	await shot("bay")
	g.start_line(3,g.spots[0].p,0)
	for i in 300:
		g.holding=not g.fishing.out
		g.step(1.0/60,Vector2.ZERO)
	await shot("pull")
	g.press(KEY_X)
	if g.foes:
		g.tell(g.foes[0])
		g.foes[0].t=.4
	await shot("attack")
	g.begin(1)
	g.press(KEY_G)
	await shot("inner")
	g.press(KEY_B)
	await shot("shop")
	g.overlay=""
	g.sector=2
	g.zone()
	g.acquire(0)
	g.acquire(1)
	g.notice=0
	await shot("night")
	g.marked=[true,true]
	g.approach_boss()
	g.intro=0
	await shot("boss")
	for i in 11: g.data.records[i]=g.BASE[i]
	g.gear=[0,1,2,3,4,5]
	g.overlay="journal"
	await shot("log")
	print("Overflow ",g.overflows)
	g.audio.silence()
	await create_timer(.35).timeout
	g.queue_free()
	await process_frame
	quit()
