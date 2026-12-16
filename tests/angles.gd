extends SceneTree
var g
func _initialize():
	call_deferred("test")
func click(q,down):
	var ev=InputEventMouseButton.new()
	ev.button_index=MOUSE_BUTTON_LEFT
	ev.position=q
	ev.pressed=down
	root.push_input(ev,true)
func step(seconds,fps):
	for j in roundi(seconds*fps):
		g.tick(1.0/fps,Vector2.ZERO,g.p,false)
func test():
	g=load("res://sea.tscn").instantiate()
	g.file="user://timing07.cfg"
	root.add_child(g)
	g.profile.tutorial=true
	g.config["自动收竿"]=0
	g.set_process(false)
	for fps in [15,30,60,120]:
		for gesture in ["hold","tap","twice"]:
			var got=0
			for i in 2:
				for delay in [.2,.35,.5,.7,.85,1.0,1.2,1.5,2.0]:
					g.begin(332)
					click(Vector2(37,78),true)
					click(Vector2(37,78),false)
					assert(g.intro==0)
					var q=g.shoal[i].p
					click(q,true)
					if gesture!="hold": click(q,false)
					step(delay,fps)
					if gesture=="twice": click(q,true)
					if gesture!="tap": click(q,false)
					step(2.2,fps)
					got+=int(g.basket.size()==1)
			assert(got==18)
			print(fps," ",gesture," ",got,"/18")
	g.queue_free()
	await process_frame
	await create_timer(.2).timeout
	quit()