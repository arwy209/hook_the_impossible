extends "voyage.gd"

func spark(a,col,n=8):
	for i in n:
		fx.append({"p":a,"v":Vector2.from_angle(randf()*TAU)*randf_range(20,84),"t":randf_range(.15,.42),"c":col})

func keep_in(a):
	return Vector2(clampf(a.x,24,615),clampf(a.y,53,306))

func steer(d,dt):
	if d.length_squared()>1: d=d.normalized()
	if absf(d.x)>.15: face=signi(int(sign(d.x)))
	if dash<=0:
		vel=vel.move_toward(d*133,dt*(750 if d!=Vector2.ZERO else 1020))
	var flow=Vector2.ZERO
	if not has(1) and absf(boat.y-220-24*sin(boat.x*.014))<25: flow.x=(36 if sector!=1 else -52)*(1 if cove==0 else -1.4)
	boat=keep_in(boat+(vel+flow)*dt)
	for r in rocks:
		var delta=boat-r.p
		if delta.length()<r.r+12:
			boat=r.p+delta.normalized()*(r.r+12)
	if vel.length()>50 and int(tm*25)!=int((tm-dt)*25):
		fx.append({"p":boat-vel.normalized()*9,"v":-vel*.15,"t":.24,"c":Color("b7ece8")})

func evade(d):
	if cooldown>0: return
	if d.length()<.1: d=boat.direction_to(aim)
	if d==Vector2.ZERO: d=Vector2.RIGHT
	vel=d.normalized()*330
	dash=.18
	guard=maxf(guard,.32)
	cooldown=1.18
	sound("foam")

func hurt(src,amount=1):
	if guard>0 or page!="sea": return
	damage_taken+=mini(amount,hp)
	hp=maxi(hp-amount,0)
	guard=1.1
	blink=.34
	hurt_by=src
	sound("hurt")
	spark(boat,Color("ff654d"),16)
	say(src+"   船体 -"+str(amount),1.35)
	if hp<=0: end_run(false,"船体破损 · "+src)

func enemy(type,at,king=false):
	var life=([116,172,230][sector] if king else 24+sector*6)
	var e={"type":type,"p":at,"hp":life,"max":life,"king":king,"st":"track","t":1.3,"dest":boat,"v":Vector2.ZERO,"used":false,"open":0.0,"flash":0.0,"slow":0.0,"size":24 if king else 12,"hit":false,"rage":false,"seq":0}
	foes.append(e)
	return e

func approach_boss():
	if not idle(): return
	if not charted():
		say("内外湾各钓起一条鱼 · G 切换海湾")
		return
	boss=true
	notice=0
	holding=false
	intro=2.1
	shots.clear()
	enemy([1,2,0][sector],Vector2(552,111) if boat.x<320 else Vector2(86,240),true)
	sound("roar")

func pursuit(i):
	if i==0 or i==7: return
	var typ=TRAIT[i]
	var side=1 if boat.x<320 else -1
	var start=Vector2(570 if side==1 else 55,140 if boat.y>177 else 253)
	enemy(typ,start)
	if sector>0 or i==6 or windward:
		var extra=enemy((typ+1)%3,Vector2(start.x,296-start.y*.7))
		extra.t=2.2
	sound("warn")

func release_fish(accident=false):
	if fishing.is_empty(): return
	var f=fishing
	fishing={}
	holding=false
	sound("miss")
	if f.spot<0:
		var e=enemy([1,2,0][sector],f.p,true)
		e.hp=int(e.max*.28)
		e.used=f.get("stripped",false)
		guard=.9
		say("巨物挣脱 · 再击破它的架势")
		return
	if f.surf:
		spots[f.spot].done=true
		say("鱼线断了 · 现在可反击" if accident else "脱钩 · 鱼竿已空，左键反击")
		if foes.is_empty(): resolve()
	else:
		var i=f.id
		if i<6: spots[f.spot].id=(i+1+rng.randi_range(0,4))%6
		say("脱钩 · 水下的鱼群散开了" if accident else "收回空钩 · 饵已用掉，水下换了一群鱼")
	reopen()

func reopen():
	if nearest()<0 and not marked[cove] and not boss:
		spots[0].done=false
		spots[0].id=rng.randi_range(0,2)

func land():
	var f=fishing
	fishing={}
	holding=false
	record(f.id,f.size)
	spark(f.p,Color("ffda86"),15)
	if f.spot<0:
		bank()
		coins+=4
		boss=false
		count+=1
		if sector==2:
			end_run(true,"吞星者上岸 · 三海归潮")
		else:
			page="after"
			sound("bossdown")
		return
	spots[f.spot].done=true
	marked[cove]=true
	coins+=(2 if f.id<4 else 3)+(2 if windward else 0)
	energy=mini(3,energy+1)
	if cargo<0: cargo=f.id
	else:
		coins+=1
		say(last_landed+" · 旧鱼留舱，新鱼换 1 金",3)
	if foes.is_empty(): resolve()

func resolve():
	if not foes.is_empty() or boss or not fishing.is_empty(): return
	if reward:
		coins+=1
		if rng.randf()<.32:
			bait+=1
			say("追兵退去 · 金币 +1，拾得鱼饵 +1")
		reward=false
	reopen()

func line_tick(dt):
	var f=fishing
	f.age+=dt
	f.left-=dt
	if f.left<=0:
		if f.step>=0 and f.correct<.06:
			f.progress=maxf(.0,f.progress-.085)
			f.missed+=1
			if f.missed>=2:
				release_fish(true)
				say("两次错过变向 · 外冲要松开，回游要按住")
				return
		f.correct=0
		f.step+=1
		var pattern=["0110","0101","1010","1001","1100","0011","1011","1000","1101","1010","1110"][f.id]
		f.out=pattern[f.step%4]=="1"
		f.left=rng.randf_range(.82,1.18) if f.out else rng.randf_range(.78,1.16)
		f.beat=f.left
		f.phase="外冲 · 松开左键" if f.out else "回游 · 按住左键"
		sound("pull" if f.out else "ready")
	if f.step<0: return
	var multiplier=(.73 if 3 in gear else 1.0)*(.74 if assist else 1.0)
	var level=1.0+(.24 if f.id>=6 else .035*f.id)
	var good=holding!=f.out
	if f.spot<0 and f.out:
		var pull=boat.direction_to(f.p)
		var drift=pull*dt*(38+sector*14)
		var valid=true
		for r in rocks:
			if (boat+drift).distance_to(r.p)<r.r+12: valid=false
		if valid: boat=keep_in(boat+drift)
	var desired=keep_in(f.origin+Vector2(sin(f.age*2.6)*36,cos(f.age*2.1)*14))
	f.p=f.p.move_toward(desired,dt*(110 if f.out else 50))
	if good:
		f.correct+=dt
		f.load=move_toward(f.load,.52,dt*.58)
		var speed=.157*(1.22 if 0 in gear else 1.0)*(1.1 if 2 in gear else 1.0)
		if f.id>=8: speed*=.75
		elif f.id>=4: speed*=.86
		if f.id in [1,3,6,7,8,9,10] and f.out and vel.length()>45: speed*=1.33
		f.progress+=dt*speed*(.59 if f.out else 1.22)
	else:
		f.load+=dt*(.56 if f.out else -.42)*level*multiplier
		f.progress=maxf(0,f.progress-dt*.044)
	if (f.load<.19 or f.load>.81) and not f.warn:
		f.warn=true
		sound("warn")
	elif f.load>.27 and f.load<.73: f.warn=false
	if f.load>=1 or f.load<=0:
		var why="绷断 · 外冲时松开左键" if f.load>=1 else "松脱 · 回游时按住左键"
		release_fish(true)
		say(why,2.1)
		return
	if not f.surf and f.progress>=.43:
		f.surf=true
		sound("haul")
		spark(f.p,Color("85ffff"))
		pursuit(f.id)
	if f.progress>=1: land()

func try_steal(pos):
	if not fishing.is_empty(): return
	var choice=null
	var best=INF
	for e in foes:
		var d=e.p.distance_to(pos)
		if can_take(e) and d<best:
			best=d
			choice=e
	if choice!=null:
		if energy<1:
			say("潮能不足 · 钓起一条鱼恢复 1 格")
			return
		var t=power(choice)
		if acquire(t):
			choice.used=true
			choice.open=0
			choice.st="track"
			choice.t=1.25
			if choice.type==0:
				choice.st="recover"
				choice.t=2.4
			spark(choice.p,Color("fff292"),20)
			link_fx(choice.p)
		return
	if idle() and not has(0) and pos.distance_to(SKY)<52:
		if acquire(0): link_fx(SKY)
		else: say("潮能不足 · 钓起一条鱼恢复 1 格")
	else: say("等敌人出招后，金钩亮起时按右键" if foes else "靠近月影标记，右键钓走月光" if not has(0) else "月影已随潮远去")

func link_fx(where):
	for i in 17: fx.append({"p":boat.lerp(where,i/16.0),"v":Vector2(0,-13),"t":.46,"c":Color("ffdc76")})

func power(e):
	return 1 if e.type==0 else e.type

func can_take(e):
	return e.open>0 and not e.used and not owned(power(e))

func tell(e):
	e.st="tell"
	e.seq+=1
	e.dest=boat
	e.hit=false
	if e.used: e.move=0
	elif e.king and e.rage and e.seq%2==0: e.move=[0,1,2][sector]
	else: e.move=e.type
	e.t=.84 if not e.rage else .71
	if e.move==2: e.t+=.22
	if e.move==1: e.t+=.12
	if e.used and e.type==0: e.t+=.2
	sound("snarl")

func threat(e,dt):
	e.flash=maxf(0,e.flash-dt)
	e.slow=maxf(0,e.slow-dt)
	e.open=maxf(0,e.open-dt)
	if e.king and e.hp*2<e.max and not e.rage:
		e.rage=true
		sound("roar")
		say("怒潮 · 它会加速转向",1.5)
	e.t-=dt
	match e.st:
		"track":
			var v=e.p.direction_to(boat)
			var dist=e.p.distance_to(boat)
			if dist>(45 if e.used and e.type==0 else 85):
				e.p+=v*dt*(74 if e.king else 62)*(.45 if e.slow>0 else 1.0)
			else: e.p+=v.rotated(PI/2)*dt*30
			e.p=keep_in(e.p)
			if e.t<=0 and (dist<(105 if e.used and e.type==0 else 280) or e.type==2): tell(e)
		"tell":
			if e.t<=0:
				e.st="attack"
				e.v=e.p.direction_to(e.dest)*(135 if e.used and e.type==0 else (325 if e.king else 275))
				e.t=[.92,1.58,.29][e.move]
				sound(["whizz","wake","bolt"][e.move])
		"attack":
			var touch=false
			if e.move==0:
				e.p=keep_in(e.p+e.v*dt)
				for r in rocks:
					if e.p.distance_to(r.p)<r.r+e.size*.66:
						e.t=0
						spark(e.p,Color("fffac1"),4)
						break
				touch=e.p.distance_to(boat)<e.size+9 and e.t>0
			elif e.move==1:
				touch=absf(e.p.distance_to(boat)-(1.58-e.t)*180)<11
			else: touch=e.dest.distance_to(boat)<36
			if touch and not e.hit:
				e.hit=true
				hurt(["撞击","浪脊","落雷"][e.move],(3 if e.rage else 2) if e.king else (2 if sector>=1 and e.move==2 else 1))
			if e.t<=0:
				e.open=1.65
				e.st="recover"
				e.t=1.25 if e.rage else 1.68
				if can_take(e): sound("lock")
		"recover":
			if e.t<=0:
				e.st="track"
				e.t=.28 if e.rage else .55

func hit(e,n):
	if not e in foes: return
	e.hp-=n
	e.flash=.13
	if owned(1): e.slow=1.3
	sound("hit")
	spark(e.p,Color("ffe8ac"),5)
	if e.hp<=0:
		foes.erase(e)
		spark(e.p,Color("ff9065"),14)
		if e.king:
			start_line(8+sector,e.p,-1)
			fishing.stripped=e.used
			sound("molt")
		else:
			sound("kill")
			reward=true
			resolve()

func shoot(angle=0.0):
	var v=boat.direction_to(aim).rotated(angle)
	if v==Vector2.ZERO: v=Vector2.RIGHT
	shots.append({"p":boat,"v":v*510,"age":0.0,"back":false,"seen":[]})
	sound("cast")

func hooks(dt):
	if holding and fishing.is_empty() and foes and reload<=0:
		reload=.31 if 0 in gear else .42
		shoot()
		if 5 in gear: shoot(.23)
	for h in shots.duplicate():
		if not h in shots: continue
		h.age+=dt
		var prev=h.p
		if h.back:
			h.p=h.p.move_toward(boat,dt*(665 if 0 in gear else 540))
			if h.p.distance_to(boat)<5 or h.age>1.6:
				shots.erase(h)
				continue
		else:
			h.p+=h.v*dt
			if h.age>(.66 if 2 in gear else .5) or h.p!=keep_in(h.p):
				h.back=true
				h.seen=[]
		for e in foes.duplicate():
			if e in h.seen: continue
			if Geometry2D.get_closest_point_to_segment(e.p,prev,h.p).distance_to(e.p)<e.size+(13 if 3 in gear else 7):
				h.seen.append(e)
				h.back=true
				hit(e,6+(4 if 1 in gear else 0)+(3 if owned(0) else 0))
				if owned(2) and fishing.is_empty():
					for other in foes.duplicate():
						if other!=e:
							link_fx(other.p)
							hit(other,4)
					if e in foes: hit(e,2)
				break

func use_fish():
	if cargo<0:
		say("先钓鱼带上船")
		return
	if idle():
		if nearest()<0:
			say("此处已无水纹 · G 换湾")
			return
		cast(nearest(),true)
		return
	if not fishing.is_empty() or not foes: return
	var id=cargo
	cargo=-1
	var kind=SKILL[id]
	sound("boom")
	var target=foes[0]
	for e in foes:
		if e.p.distance_to(aim)<target.p.distance_to(aim): target=e
	link_fx(target.p)
	for e in foes.duplicate():
		if kind=="缚足":
			e.st="recover"
			e.t=3.2
		if kind=="连电" or kind=="缚足" or target==e:
			hit(e,{"穿刺":32,"连电":23,"缚足":15,"破甲":40}[kind]+(14 if id>=6 else 0))
	say(NAME[id]+" · "+kind+"   已离船")

func drive():
	return Input.get_vector("ui_left","ui_right","ui_up","ui_down")+Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))

func step(dt,d):
	tm+=dt
	if intro>0:
		intro-=dt
		return
	for a in fx.duplicate():
		a.t-=dt
		a.p+=a.v*dt
		if a.t<=0: fx.erase(a)
	guard=maxf(0,guard-dt)
	cooldown=maxf(0,cooldown-dt)
	dash=maxf(0,dash-dt)
	blink=maxf(0,blink-dt)
	reload-=dt
	steer(d,dt)
	if not fishing.is_empty(): line_tick(dt)
	if page!="sea": return
	for e in foes.duplicate():
		threat(e,dt)
		if page!="sea": return
	if not has(2) and not foes.is_empty():
		var was=storm
		storm-=dt
		if was>1.25 and storm<=1.25:
			strike=boat
			sound("warn")
		if storm<=0:
			spark(strike,Color("ff8480"),20)
			if strike.distance_to(boat)<34: hurt("天雷",2)
			sound("bolt")
			storm=9
	else: storm=maxf(2.0,storm)
	if page=="sea": hooks(dt)

func _process(dt):
	clock+=dt
	notice=maxf(0,notice-dt)
	if page=="sea" and overlay=="":
		if not test_mode: aim=get_local_mouse_position()
		var left=minf(.1,dt)
		while left>0 and page=="sea":
			var tick=minf(left,1.0/60)
			step(tick,drive())
			left-=tick
	if audio:
		audio.mix({"Master":0 if data.mute else 74,"Music":47,"SFX":82,"Ambience":50},2 if boss and page=="sea" else (1 if page=="sea" else 0))
		audio.danger(hp<=2 and page=="sea",sector,not foes.is_empty() and foes[0].rage)
	queue_redraw()

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and audio and not leaving:
		leaving=true
		set_process(false)
		set_process_input(false)
		audio.silence()
		await get_tree().create_timer(.25).timeout
		get_tree().quit()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and page=="sea" and not test_mode:
		holding=false
		if overlay=="": overlay="pause"

func press(k):
	if k==KEY_F11:
		var w=get_window()
		w.mode=Window.MODE_WINDOWED if w.mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
		return
	if k==KEY_M:
		data.mute=not data.mute
		save()
		return
	if overlay!="":
		if overlay=="shop" and k>=KEY_1 and k<=KEY_4: buy(k-KEY_1)
		elif overlay=="pause" and k==KEY_Q: end_run(false,"主动返航")
		elif overlay=="pause" and k==KEY_H: assist=not assist
		elif k in [KEY_ESCAPE,KEY_TAB,KEY_B,KEY_ENTER,KEY_J,KEY_SPACE]:
			overlay=""
			holding=false
			notice=0
		return
	if k in [KEY_J,KEY_TAB]:
		overlay="journal"
		holding=false
		return
	if page=="port":
		if k in [KEY_ENTER,KEY_SPACE]: begin()
		elif k==KEY_Q: select_memory()
		elif k==KEY_T: pick()
		elif k==KEY_ESCAPE: overlay="help"
		elif k==KEY_B: build()
		elif k==KEY_H: assist=not assist
	elif page=="result":
		if k in [KEY_R,KEY_ENTER]: begin()
		if k in [KEY_ESCAPE,KEY_B]: return_home()
	elif page=="after":
		if k in [KEY_ENTER,KEY_E,KEY_SPACE,KEY_W]:
			windward=k==KEY_W
			sector+=1
			if not windward: hp=mini(maxhp,hp+2)
			bait+=1 if windward else 2
			energy=mini(3,energy+1)
			zone()
		elif k==KEY_B: end_run(false,"带着收获返港")
	elif k==KEY_ESCAPE:
		overlay="pause"
		holding=false
	elif intro>0: intro=0
	elif k==KEY_SPACE: evade(drive())
	elif k==KEY_X: release_fish()
	elif k==KEY_F: use_fish()
	elif k==KEY_E: approach_boss()
	elif k==KEY_G: cross()
	elif k==KEY_B and idle():
		overlay="shop"
		notice=0
	elif k==KEY_R and idle(): cast(nearest())

func click(at,right=false):
	aim=at
	if overlay!="":
		if overlay=="shop" and at.y>=102 and at.y<262 and at.x>=112 and at.x<528:
			buy(int((at.y-102)/40))
		else: press(KEY_ESCAPE)
		return
	if page=="port":
		if at.x<280 and at.y>=170 and at.y<201: begin()
		elif at.x<280 and at.y>=201 and at.y<226: press(KEY_TAB)
		elif at.x<280 and at.y>=226 and at.y<251: select_memory()
		elif at.x<280 and at.y>=251 and at.y<277: build()
		elif at.x<280 and at.y>=277 and at.y<300: pick()
		return
	if page=="result":
		press(KEY_ENTER if at.x<320 else KEY_B)
		return
	if page=="after":
		press(KEY_W if at.y>=208 and at.y<=241 else (KEY_ENTER if at.x<320 else KEY_B))
		return
	if intro>0:
		intro=0
		return
	if right:
		try_steal(at)
		return
	if idle():
		if at.distance_to(Vector2(590,79))<33:
			cross()
			return
		if at.distance_to(DOCK)<36:
			press(KEY_B)
			return
		if at.distance_to(SKY)<32 and not has(0):
			say("右键钩月 · 耗 1 格潮能 / 海面变暗，钩击 +3",3)
			return
		if at.distance_to(Vector2(590,279))<36:
			approach_boss()
			return
		for i in spots.size():
			if not spots[i].done and spots[i].p.distance_to(at)<44:
				cast(i)
				holding=true
				return
		say("点发光的波纹 · R 抛到最近的鱼点")
	else: holding=true

func _input(ev):
	if ev is InputEventKey and ev.pressed and not ev.echo: press(ev.keycode)
	if ev is InputEventMouseButton:
		if ev.button_index==MOUSE_BUTTON_LEFT:
			if ev.pressed: click(get_local_mouse_position())
			else: holding=false
		elif ev.button_index==MOUSE_BUTTON_RIGHT and ev.pressed: click(get_local_mouse_position(),true)
