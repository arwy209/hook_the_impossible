extends "ui.gd"
var suppress=false
func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode=="play" and file=="user://voyage.cfg":
		cancel()
		mode="pause"
func _ready():
	font.antialiasing=TextServer.FONT_ANTIALIASING_NONE
	font.generate_mipmaps=false
	read_game()
	if file=="user://voyage.cfg":
		if "--wide" in OS.get_cmdline_user_args(): fullscreen=true
		if fullscreen or resolution==1080: apply_display.call_deferred(fullscreen,resolution)
	sound=preload("music.gd").new()
	add_child(sound)
var display_pending=false
func actual_full():
	return get_window().mode in [Window.MODE_FULLSCREEN,Window.MODE_EXCLUSIVE_FULLSCREEN]
func apply_display(wide,res):
	if display_pending: return
	display_pending=true
	var win=get_window()
	display_note=""
	win.mode=Window.MODE_FULLSCREEN if wide else Window.MODE_WINDOWED
	await get_tree().process_frame
	await get_tree().process_frame
	if not wide and not actual_full():
		var usable=DisplayServer.screen_get_usable_rect(win.current_screen).size
		var height=mini(res,mini(usable.y-54,int(usable.x*.5625)))
		win.size=Vector2i(roundi(height*16.0/9),height)
		win.move_to_center()
		resolution=res
	fullscreen=actual_full()
	if fullscreen!=wide or wide and win.size.x<DisplayServer.screen_get_size(win.current_screen).x-4:
		display_note="编辑器可能接管窗口 · 在 Godot 游戏面板关闭嵌入或用独立启动器"
	else: save_game()
	display_pending=false
func resume():
	profile.tutorial=true
	mode="play"
	save_game()
func back_action():
	match mode:
		"pledge": contract=-1; mode="play"
		"settings": mode=previous; save_game()
		"book","dock": mode="title"
		"voyages": mode="dock"
		"weather": mode="voyages"
		"help": resume()
		"reward","sink","win","dead","title": return
		"play": cancel(); mode="pause"
		_: mode="play"
func _input(e):
	if e is InputEventKey and e.keycode==KEY_SHIFT and not e.echo and mode=="play" and intro<=0 and not shoal and not inlet and not lab:
		if e.pressed: set_tether(get_local_mouse_position())
		else: snap_tether()
		return
	if lab!=null:
		if lab.capture(e): return
	elif OS.is_debug_build() and e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_F2:
		preload("designer.gd").launch(self)
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if mode=="play" and bite_hold and e.keycode==KEY_SPACE:
			if energy>=50 and not insured and can_dive():
				insured=true
				energy-=50
				push_deep()
			return
		if mode=="play" and diving and e.keycode!=KEY_ESCAPE:
			if e.keycode==KEY_SPACE: resolve_deep()
			return
		if e.keycode==KEY_F11 or e.keycode==KEY_ENTER and e.alt_pressed:
			apply_display(not actual_full(),resolution)
			return
		if intro>0 and mode=="play":
			if e.keycode in [KEY_SPACE,KEY_ESCAPE,KEY_E,KEY_ENTER]: intro=0
			return
		match e.keycode:
			KEY_ESCAPE: back_action()
			KEY_TAB,KEY_B:
				release_slot=-1
				var cargo=e.keycode==KEY_B
				if mode=="play" or mode=="map" and cargo!=pack:
					cancel()
					ttl=0
					pack=cargo
					mode="map"
				elif mode in ["shop","map"]: mode="play"
			KEY_C:
				if mode=="play": mode="stats"; cancel()
				elif mode=="stats": mode="play"
			KEY_F:
				if mode=="play" and basket:
					if rig and equipped==basket.size()-1: equip_slot(-1)
					else: equip_slot((equipped+1)%basket.size())
			KEY_F1:
				if OS.is_debug_build() and mode in ["play","debug"]: mode="debug" if mode=="play" else "play"
			KEY_E:
				if mode=="play": ttl=0; interact()
			KEY_Q:
				if mode=="play" and med and hp<6: med=0; hp=mini(6,hp+2); play("block")
			KEY_SPACE:
				if mode=="play" and not shoal and not inlet: cat_skill()
	if e is InputEventMouseButton:
		mouse=e.position-position
		if mode=="play" and intro>0:
			if e.pressed:
				intro=0
				suppress=e.button_index==MOUSE_BUTTON_LEFT
			return
		if e.button_index==MOUSE_BUTTON_LEFT:
			if not e.pressed:
				suppress=false
				left_age=0
				if auto_anchor and mode=="play": snap_tether()
				if mode=="play" and not diving and catch_id>=0 and haul>=.48 and not config["自动收竿"]: land_fish()
			elif mode=="play":
				if shoal: fish_click(mouse); suppress=true
				elif not stalls and not suppress and freeze<=0:
					if try_pool(mouse): suppress=true
					else: cast(cast_aim(p.direction_to(mouse) if mouse!=p else aim,mouse))
				if catch_id>=0 and not diving: angling=true
			else:
				suppress=true
				for b in buttons:
					if b[0].has_point(mouse):
						play("click")
						action(b[1])
						buttons.clear()
						break
		elif e.button_index==MOUSE_BUTTON_RIGHT:
			if mode=="play":
				if e.pressed:
					if catch_id>=0: push_deep()
					elif shoal:
						fish_click(mouse)
						push_deep()
					elif try_pool(mouse): push_deep()
					else: lock_on(mouse)
				else: release_line()
			elif not e.pressed: cancel()
func action(id):
	if id!="free" or ttl<=0: release_slot=-1
	ttl=0
	var j=id.to_int()
	match id:
		"exit": get_tree().quit()
		"start": pack=false; begin()
		"assist": aim_help=not aim_help
		"retry":
			pack=false
			begin(run_seed)

		"pack": pack=true
		"chart": pack=false
		"equip": equip_slot(-1 if rig and equipped==selected_fish else selected_fish)
		"free":
			if mode!="map" or not basket: return
			if release_slot==selected_fish:
				release_friend(basket[selected_fish])
				say(FISH[basket[selected_fish]]+" 游回了海里")
				remove_slot(selected_fish)
				selected_fish=0
				release_slot=-1
				play("foam")
			else:
				release_slot=selected_fish
				say("再次点击放流 "+FISH[basket[selected_fish]]+" ，不返还金币",2.5)
		"voyages": mode="voyages"
		"weather": mode="weather"
		"todock": mode="dock"
		"route":
			if available("market"): double_tide=not double_tide
			else: say("在鱼市卖一尾鱼解锁双环潮道")
		"title": mode="title"; save_game()
		"resume": resume()
		"settings": previous=mode; mode=id
		"dock","help","book","map": mode=id
		"back": back_action()
		"next": page=(page+1)%pages()
		"prev": page=posmod(page-1,pages())
		"forge": forge()
		"sell","bait": use_fish(id=="sell")
		"full": apply_display(not actual_full(),resolution)
		"720","1080": apply_display(false,j)
		"skip": mode="play"
		"gift": sign_contract(true)
		"sign": sign_contract()
		"accept":
			match room.event:
				0: hp=mini(6,hp+2); med=1
				1:
					var a=offer(1)
					if hp<=1 or not a: say("无法交易"); return
					hp-=1
					bag.append(a[0])
					discover(ITEMS[a[0]][1])
					say("获得 "+ITEMS[a[0]][1])
				2:
					if gold<3: say("金币不足"); return
					gold-=3
					energy=cap()
			drops.clear()
			mode="play"
		_:
			if id.begins_with("wind"):
				if profile.wins>0: conditions=conditions^(1<<j)
				else: say("首次通关后可自选海况")
			elif id.begins_with("tide"):
				if charter_open(j): charter=j; mode="dock"
				else: say("先完成猎群或荒港" if j==3 else "先击败风暴之主")
			elif id.begins_with("fish") and mode=="map" and j<basket.size(): selected_fish=j
			elif id.begins_with("section"): section=j; page=0
			elif id.begins_with("crew"):
				if crew_ok(j): captain=j
				else: say(GOALS[j-1]+" 后解锁")
			elif id.begins_with("opt"):
				var k=config.keys()[j]
				config[k]=1-int(config[k]>0) if j==6 else (0 if config[k]>=100 else mini(100,config[k]+20))
				sound.mix(config,0)
				if j==0 or j==2: play("ready")
				if j==4: shake=.42
				if j==5: preview=1.0
				save_game()
			elif id.begins_with("item") and mode=="reward": buy(j,0)
			elif OS.is_debug_build(): debug_action(id,j)
func debug_action(id,j):
	if not id.begins_with("cycle") and id!="dbg11": debug_run=true
	if id=="whale": enter(0)
	elif id.begins_with("cycle"):
		if j==0: select_e=(select_e+1)%MOB.size()
		if j==1: select_c=(select_c+1)%CORE.size()
		if j==2: select_b=(select_b+1)%ITEMS.size()
	elif id.begins_with("add"):
		if j==0: spawn(select_e,Vector2(411,160)); room.clear=false; mode="play"
		if j==1 and select_c not in cores:
			ranks[select_c]=0
			cores.append(select_c)
		if j==2 and select_b not in bag: bag.append(select_b)
	elif id=="remove": cores.erase(select_c)
	elif id.begins_with("set"):
		ranks={}
		cores=[[0],[7],[7,8],[9,4],[6]][j].duplicate()
		bag=[[1,10,2],[4,0],[10,12],[19],[21,6]][j].duplicate()
		mode="play"
	elif id.begins_with("dbg"):
		match j:
			0: god=not god
			1: hp=6
			2: gold+=50
			3: energy=cap()
			4:
				enemies.clear()
				waves=0
				if not room.clear: cleared()
				mode="play"
			5: region((zone+1)%6)
			6,7:
				for i in rooms.size():
					if rooms[i].kind==("商店" if j==6 else "宝藏"): enter(i); break
			8:
				region(1)
				enter(10)
				enemies.clear()
				waves=0
				cleared()
				energy=cap()
			9:
				room.visited=false
				room.clear=false
				room.drops=[]
				room.water=[]
				room.placed=false
				room.spots=[]
				room.surveyed=false
				room.taken=false
				room.rescued=false
				room.scattered=false
				enter(index)
			10: begin(run_seed)
			11: mode="play"
var preview=0.0
func _process(dt):
	if lab!=null and lab.paused:
		queue_redraw()
		return
	preview-=dt
	clock+=dt
	mouse=get_local_mouse_position()
	ttl-=dt
	shake-=dt
	freeze-=dt
	if mode=="play" and intro>0:
		intro-=dt
		suppress=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	elif mode=="play" and freeze<=0:
		var dir=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized()
		slow-=dt
		# 低帧率分步推进，避免冲刺、回钩穿透及整局变慢。
		var remaining=minf(.15,dt)*(.64 if target and slow>0 else 1.0)
		var held=(lab==null or not lab.over_panel()) and not suppress and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
		if held and not shoal and not inlet and enemies and not target:
			left_age+=remaining
			if left_age>=.22 and left_age-remaining<.22 and not anchor_set:
				set_tether(mouse)
				auto_anchor=anchor_set
		else:
			left_age=0
			if auto_anchor: snap_tether()
		while remaining>0 and mode=="play" and intro<=0:
			var step=minf(remaining,.018)
			tick(step,dir,mouse,held)
			remaining-=step
		for f in effects.duplicate():
			f.t-=dt
			if f.t<=0: effects.erase(f)
	elif mode=="sink":
		age+=dt
		if age>1.05: finish(false)
	position=Vector2.from_angle(clock*100)*maxf(shake,0)*config["震动"]*.14
	var now=""
	for b in buttons:
		if b[0].has_point(mouse): now=b[1]
	if now!=hover and now: play("hover")
	hover=now
	var fighting=mode=="play" and not inlet and not room.get("clear",true)
	var boss_music=fighting and index==11 and not enemies.is_empty()
	sound.danger(hp<=2 and fighting,zone,boss_music and phase(enemies[0])==2)
	sound.mix(config,2 if boss_music else int(fighting))
	queue_redraw()
func _draw():
	buttons.clear()
	if mode in ["title","book","dock","settings","voyages","weather"]: title()
	else: world()
	if mode=="play" and intro>0:
		cinematic()
		return
	if mode=="play": hud()
	elif mode!="title" and mode!="sink":
		buttons.clear()
		menu()
	if mode=="settings" and preview>0:
		box(84,277,472,6,Color(1,.85,.52,preview*config["闪光"]*.01))
	if ttl>0 and not target:
		if mode=="play" and catch_id<0 and catch_flash<=0 and not anchor_set: hint(Vector2(320,112 if stalls else 295),msg)
		elif mode in ["event","pledge","dock","map","voyages","weather"]:
			box(120,2,400,17,INK)
			label(320,15,msg,11,SUN,true)
	if not save_ok: label(320,353,"存档写入失败",11,RED,true)
