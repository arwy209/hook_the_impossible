extends "main.gd"
# Standalone voyage. Only the mixer is shared with the sleeping title screen.
var harbor
var stage=""
var paused=false
var phase_age=0.0
var pool=0
var prize=-1
var gamble=false
var echo_bait=false
var freed=-1
var signed=false
var assist=false
var receipts=[]
var last_contact={}
const POOLS=[Vector2(255,147),Vector2(462,207)]
const MENU=["market","pact","end","loss","take","fork","choice"]

func _ready():
	font.antialiasing=TextServer.FONT_ANTIALIASING_NONE
	sound=harbor.sound
	config=harbor.config.duplicate()
	start_trip()

func save_game():
	pass

func start_trip(sd=0):
	charter=0
	conditions=0
	captain=0
	profile.tutorial=true
	begin(sd)
	debug_run=true
	bag=[2]
	tune["guard"]=.62
	tune["shield"]=.32
	tune["period2"]=2.48
	tune["period3"]=2.2
	tune["spread"]=.145
	tune["dist"]=276
	tune["open"]=2.4
	tune["window"]=2.25
	rate=1.0
	sailing=132
	hp=5
	gold=0
	energy=100
	paused=false
	signed=false
	freed=-1
	prize=-1
	gamble=false
	echo_bait=false
	last_contact={}
	receipts=[]
	rooms[1].kind="海战"
	index=1
	room=rooms[1]
	room.spots=[]
	room.stars=[]
	room.clear=false
	inlet=false
	shoal=[]
	catch_id=-1
	intro=0
	waves=0
	wonders=[]
	stalls=[]
	drops=[]
	p=Vector2(107,201)
	reset_sea()
	switch("water")

func reset_sea():
	enemies=[]
	reefs=[]
	hazards=[]
	effects=[]
	strikes=[]
	hooks=[]
	target={}
	dragged={}
	vel=Vector2.ZERO
	tug=0
	shake=0
	freeze=0
	damage_time=0
	hit_pause=0
	ttl=0
	age=0
	cd=0
	inv=.75
	mode="play"

func switch(s):
	stage=s
	phase_age=0
	buttons.clear()
	suppress=true
	cancel()
	if s=="eel" or s=="shoal_run" or s=="boss":
		reset_sea()
		p=Vector2(105,180)
		if s=="eel":
			var eel=spawn(2,Vector2(325,180))
			eel.t=1.55
			eel.h=65
			eel.max_hp=65
			spawn(0,Vector2(489,181))
		elif s=="shoal_run":
			index=4
			var flip=1 if run_seed%2 else -1
			reefs=[{p=Vector2(258,180+flip*65),r=23,kind=0},{p=Vector2(389,180-flip*68),r=21,kind=1}]
			for i in 5:
				spawn([0,1,3,0,1][i],Vector2(465+60*(i%2),72+i*53))
		else:
			index=11
			LIFE[11]=510
			spawn(11,Vector2(481,175))
			for dy in [-43,43]: spawn(3,Vector2(378,179+dy))
			play("roar")
	if s=="market":
		reset_sea()
		p=Vector2(132,180)
		gold=6
		play("coin")
	if s=="return":
		reset_sea()
		p=Vector2(107,201)
		play("win")

func combat_now():
	return stage in ["eel","shoal_run","boss"]

func channels():
	pass

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and (combat_now() or stage=="fight_line"):
		pause_trip()

func pause_trip():
	paused=true
	cancel()
	buttons.clear()
	suppress=true

func _input(ev):
	if ev is InputEventKey and ev.pressed and not ev.echo:
		if ev.keycode==KEY_F11:
			harbor.apply_display(not actual_full(),harbor.resolution)
		elif ev.keycode==KEY_ESCAPE:
			if paused: decide("resume")
			else: pause_trip()
		elif not paused and ev.keycode==KEY_SPACE:
			if stage=="fight_line": strike()
			elif combat_now() and energy>=100 and not target:
				energy-=100
				inv=2.3
				play("block")
				hazards=hazards.filter(func(h):return h.k!="shot")
				fx(p,"foam",75,.4)
		return
	if not ev is InputEventMouseButton: return
	mouse=ev.position-position
	if ev.button_index==MOUSE_BUTTON_LEFT:
		if not ev.pressed:
			suppress=false
			return
		if paused or stage in MENU or stage=="water":
			for b in buttons:
				if b[0].has_point(mouse):
					decide(b[1])
					return
			if not paused and stage=="water":
				for i in 2:
					if mouse.distance_to(POOLS[i])<64:
						pool=i
						switch("cast_line")
						play("cast")
						return
		elif stage=="fight_line":
			strike()
		elif combat_now() and freeze<=0:
			suppress=false
			cast(aim_dir())
	elif not paused and combat_now() and ev.button_index==MOUSE_BUTTON_RIGHT:
		if ev.pressed: lock_on(mouse)
		else: release_line()

func aim_dir():
	var cursor=mouse
	if assist and enemies:
		var nearest=INF
		for e in enemies:
			var d=mouse.distance_to(e.p)
			if d<nearest:
				nearest=d
				cursor=e.p
	return p.direction_to(cursor) if cursor!=p else Vector2.RIGHT

func tension():
	return .5-.5*cos(phase_age*3.35)

func strike():
	if stage!="fight_line": return
	if absf(tension()-.55)<.21:
		prize=9 if pool==0 else 12
		echo_bait=posmod(run_seed+pool,3)!=1
		play("rare")
	else:
		prize=-1
		play("miss")
	switch("take")

func decide(id):
	play("click")
	if paused:
		match id:
			"resume": paused=false; buttons.clear(); suppress=true
			"home": go_home()
			"again": start_trip(run_seed)
			"assist": assist=not assist
		return
	match stage:
		"water":
			if id=="assist": assist=not assist
			if id=="skip": switch("eel")
		"choice":
			if id=="keep": switch("take")
			elif id=="risk":
				gamble=true
				switch("fight_line")
				play("haul")
		"take":
			if id!="sail": return
			if prize>=0:
				basket=[prize]
				equipped=0
				receipts.append((("回声" if echo_bait else "潮汐") if gamble else "")+FISH[prize])
			else: receipts.append("空钩")
			switch("eel")
		"fork":
			if id=="swim" and lure()>=0:
				freed=lure()
				basket=[]
				equipped=-1
				receipts.append("放生")
				play("foam")
			elif id!="carry": return
			switch("shoal_run")
			if freed>=0:
				energy=mini(cap(),energy+100)
				say("潮能 +2 格 · 鱼沿暗流游走了")
		"market":
			match id:
				"sell":
					if lure()<0: return
					basket=[]
					equipped=-1
					gold+=4
					receipts.append("售鱼")
				"repair":
					if gold<4 or hp>=6: return
					hp=mini(6,hp+3)
					gold-=4
					receipts.append("修船")
				"twin":
					if gold<6 or has(0): return
					bag.append(0)
					gold-=6
					receipts.append("双钩")
				"leave": switch("pact"); return
				_: return
			play("buy")
		"pact":
			if id=="blood" and hp>2:
				hp-=2
				signed=true
				receipts.append("献血")
			elif id=="trade" and 0 in cores:
				cores.erase(0)
				signed=true
				receipts.append("献电")
			elif id!="pass": return
			if signed: bag.append(1)
			switch("boss")
		"end","loss":
			if id=="again": start_trip(run_seed)
			elif id=="fresh": start_trip()
			elif id=="home": go_home()

func go_home():
	harbor.visible=true
	harbor.set_process(true)
	harbor.set_process_input(true)
	harbor.buttons.clear()
	harbor.suppress=true
	queue_free()

func hurt(src,n=1,origin=Vector2.INF):
	var before=hp
	super.hurt(src,n,origin)
	if hp<before:
		last_contact={origin=origin,boat=p,source=src,damage=before-hp,when=time}
		if hp<=0:
			mode="play"
			switch("loss")

func release_line():
	var before=stolen
	super.release_line()
	if stolen>before:
		receipts.append(CORE[line_id])
		say(CORE[line_id]+" · "+INFO[line_id])

func tick(dt,dir,_cursor,fire):
	if not combat_now(): return
	time+=dt
	age+=dt
	cd-=dt
	inv-=dt
	shield-=dt
	recoil-=dt
	damage_time-=dt
	hit_pause-=dt
	aim=aim_dir()
	vel=vel.move_toward(dir*ship_speed(),dt*(tune["brake"] if dir.dot(vel)<=0 else tune["accel"]))
	p=slide_reef(p+vel*dt,9)
	if fire: cast(aim)
	fishing(dt)
	foes(dt)
	if stage=="loss": return
	if stage=="boss" and not enemies.any(func(e):return e.i==11):
		switch("return")
	elif not enemies:
		switch("fork" if stage=="eel" else "market")
		play("clear")

func _process(dt):
	mouse=get_local_mouse_position()
	clock+=dt
	if not paused:
		phase_age+=dt
		ttl-=dt
		freeze-=dt
		shake-=dt
		if stage=="cast_line" and phase_age>=1.05:
			prize=12 if pool==0 else 9
			switch("choice")
			play("ready")
		elif stage=="fight_line" and phase_age>3.75:
			prize=-1
			switch("take")
			play("miss")
		elif stage=="return" and phase_age>3.2:
			switch("end")
		elif combat_now() and freeze<=0:
			var dir=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized()
			slow-=dt
			var left=minf(dt,.15)*(.64 if target and slow>0 else 1.0)
			var fire=not suppress and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
			while left>0 and combat_now() and freeze<=0:
				var step=minf(.012,left)
				tick(step,dir,mouse,fire)
				left-=step
		for f in effects.duplicate():
			f.t-=dt
			if f.t<=0: effects.erase(f)
	position=Vector2.from_angle(clock*100)*maxf(shake,0)*config["震动"]*.14
	sound.danger(hp<=2 and combat_now() and not paused,0,stage=="boss" and enemies and phase(enemies[0])==2)
	sound.mix(config,0 if paused or not combat_now() else (2 if stage=="boss" else 1))
	queue_redraw()

func cast(a,repeat=false):
	var old=shots
	super.cast(a,repeat)
	if gamble and not echo_bait and lure()>=0 and shots!=old and shots%5==0 and energy<cap():
		energy=mini(cap(),energy+50)
		fx(p,"foam",30,.3)
		play("ready")
	if echo_bait and lure()>=0 and shots!=old and shots%3==0:
		field(p,"echo",0,.16,a)
		fx(p,"star",21,.24)
		play("rare")

func attack(e):
	super.attack(e)
	if e.i==11 and e.lost<0:
		e.open=maxf(e.open,1.45)
		if e.n%4==2: e.t+=.55

func hook_radius(h):
	return 23 if h.back and h.bait==9 else super.hook_radius(h)

func pierces(h):
	return h.bait==12 and p.distance_to(h.p)>=110

func projectile(h):
	if h.source=="电鳗电击":
		for j in 6:
			var a=h.p-h.v.normalized()*j*5
			box(a.x-2,a.y+sin(j*5+clock*25)*3,5,3,RED)
	super.projectile(h)

func hook_art():
	for h in hooks:
		if h.bait==9 and h.back:
			at(h.p,1,h.a.angle())
			poly([-8,-24,3,-14,9,0,3,14,-8,24,-2,9,0,0,-2,-9],SUN)
			poly([-7,-21,0,-11,4,0,0,11,-7,21,-3,6,-2,-6],PAPER)
			reset()
		if h.bait==12 and not h.back:
			at(h.p,1,h.a.angle())
			poly([-15,-4,14,0,-15,4,-7,0],ICE)
			box(-9,-1,18,2,MILK)
			reset()
		if 0 in cores:
			for j in 7:
				var a=p.lerp(h.p,j/7.0)
				var b=p.lerp(h.p,(j+1)/7.0)
				line(a,a.lerp(b,.5)+Vector2(0,3*sin(j+clock*24)),ICE,1.5)

func shoal_art():
	for j in 2:
		var q=POOLS[j]
		for k in 4:
			var t=fmod(clock*.7+k*.25,1)
			at(q,1,0)
			draw_set_transform(q,0,Vector2(1,.45))
			arc(Vector2.ZERO,10+t*49,Color(ICE,.85-t*.7),2,.7*k,.7*k+4.3)
			reset()
		for k in 6:
			var u=clock*(1+j*.85)+k*1.73
			var a=q+Vector2(cos(u)*(18+k*3),sin(u)*13)
			box(a.x,a.y,8,3,Color("11566e"))
			box(a.x+1,a.y-1,4,1,MILK)
		if stage=="water":
			label(q.x,q.y+51,["细纹沿直线游走","鱼群突然散开"][j],12,PAPER,true)
			if mouse.distance_to(q)<64: arc(q,52,SUN,2)
	if stage=="return":
		if freed>=0:
			var q=POOLS[pool].lerp(Vector2(554,114),clampf(phase_age*.45,0,1))
			minnow(q,freed)
			sparkle(q-Vector2(0,15),5,SUN)
			if phase_age>1.1: spiral(Vector2(554,114),28*minf(1,phase_age-1))
		return
	if stage=="water": return
	var tip=POOLS[pool]
	if stage=="cast_line": tip=p.lerp(tip,minf(1,phase_age*2.4))
	if stage=="fight_line": tip+=Vector2(21*sin(phase_age*8),6)
	line(p,tip,INK,4)
	line(p,tip,SUN,2)
	arc(tip,6,MILK,2)
	if stage=="choice" or stage=="fight_line":
		var q=tip+Vector2(36+15*sin(clock*3),14)
		at(q,1)
		poly([-26,0,-12,-7,9,-5,21,-1,33,-8,31,8,20,3,4,6,-13,6],Color("0c344d"))
		reset()
		minnow(tip,prize)
	if stage=="take" and prize>=0:
		minnow(tip-Vector2(0,17+5*sin(clock*5)),prize,true)
		for i in 8: sparkle(tip+Vector2.from_angle(i*TAU/8+clock)*34,3,SUN)

func strip(text):
	plate(29,319,582,31)
	label(320,339,text,12,PAPER,true)

func status_bar():
	plate(10,6,620,29)
	for j in 6:
		box(20+j*12,14,9,12,RED if j<hp else Color("493447"))
	label(103,25,"潮能",11,ICE)
	for j in 6: box(133+j*10,14,7,12,ICE if j<cells(energy) else Color("304d64"))
	var loadout=FISH[lure()] if lure()>=0 else "长线轮"
	if gamble and lure()>=0: loadout+=(" · 回声" if echo_bait else " · 潮汐")
	if 0 in cores: loadout+=" · 导电"
	if has(0): loadout+=" · 双钩"
	if signed: loadout+=" · 鲸牙"
	label(210,25,loadout,11,PAPER)
	label(487,25,"%d 金   Esc 暂停"%gold,11,SUN)

func battle_ui():
	hook_art()
	for e in enemies:
		var w=68 if e.i==11 else 32
		var pos=e.p-Vector2(w*.5,e.r+13)
		pos.y=maxf(pos.y,39)
		box(pos.x,pos.y,w,4,INK)
		box(pos.x,pos.y,w*clampf(float(e.h)/e.get("max_hp",LIFE[e.i]),0,1),3,RED)
		if e.open>0 and e.lost<0 and parts_for(e.i):
			arc(e.p,e.r+6,SUN,2)
			sparkle(e.p-Vector2(0,e.r+18),5,SUN)
	status_bar()
	var tip="WASD 移动    按住左键抛钩    空格耗 2 格清弹护身"
	if stage=="shoal_run": tip="矮礁挡敌弹   尖礁也挡去钩   空格耗 2 格护身"
	if stage=="boss": tip=MOB[11]+"   ·   避开钳击，横移躲冲锋"
	for e in enemies:
		if e.lost<0 and e.open>0 and parts_for(e.i) and energy>=100:
			tip="金环破绽   靠近瞄准，按住右键再松开夺取   −2 格"
			break
	if stage=="boss" and enemies and enemies[0].i==11 and enemies[0].guard>0: tip="潮盾减伤   ·   留意下次出钳"
	if target: tip="亮白松开！" if progress>=.91 else "按住右键收紧鱼线"
	elif ttl>0: tip=msg
	if damage_time>0:
		tip="受伤  −%d    %s"%[damage_amt,cause]
		if damage_dir!=Vector2.ZERO:
			line(p+damage_dir*21,p+damage_dir*37,RED,4)
		for x in [0,634]: box(x,0,6,360,Color(RED,minf(.85,damage_time)))
	strip(tip)

func draw_market():
	panel("浮舟鱼市     %d 金     船体 %d / 6"%[gold,hp])
	for j in 3:
		var x=164+156*j
		plate(x-72,77,144,156,Color("193348"))
		if j==0: merch(Vector2(x,115),0,1.5)
		if j==1: boat(Vector2(x,115),1.45)
		if j==2 and lure()>=0: minnow(Vector2(x,115),lure(),true)
		label(x,156,["双生钩","补船板",FISH[lure()] if lure()>=0 else "鱼舱已空"][j],14,PAPER,true)
		label(x,182,["双线 · 单钩减伤","恢复 3 点船体","卖出失去鱼饵招式"][j],11,ICE,true)
		if [not has(0) and gold>=6,hp<6 and gold>=4,lure()>=0][j]:
			button(x-57,196,114,["买下  −6 金","修船  −4 金","售鱼  +4 金"][j],["twin","repair","sell"][j])
		else: label(x,213,"已装备" if j==0 and has(0) else "不可交易",11,BRASS,true)
	label(320,263,"只此一站  ·  余钱不带回港口",11,BRASS,true)
	button(228,288,184,"离开鱼市","leave")

func _draw():
	buttons.clear()
	world()
	if stage in ["water","cast_line","choice","fight_line","take","return"]: shoal_art()
	if combat_now(): battle_ui()
	elif stage=="water":
		status_bar()
		button(36,53,122,"辅助瞄准 "+("开" if assist else "关"),"assist")
		button(491,53,111,"空钩出海","skip")
		strip("珊瑚浅湾    左键点一处水纹抛竿   ·   潮水只够一次")
	elif stage=="cast_line": strip("线在动……")
	elif stage=="choice":
		plate(63,264,514,87)
		label(320,288,FISH[prize]+" 已咬钩  ·  有大鱼追来，赌稀有饵，失手丢鱼",12,PAPER,true)
		button(93,303,209,"收起  ·  "+("远投贯穿" if prize==12 else "回收宽刃"),"keep",32)
		button(332,303,213,"放线  ·  金区点左键","risk",32)
	elif stage=="fight_line":
		plate(100,257,440,92)
		label(320,282,"指针进入金区时点左键或按空格",13,PAPER,true)
		box(152,298,336,13,INK)
		box(152+336*.34,298,336*.42,13,SUN)
		box(150+336*tension(),293,4,23,MILK)
		box(152,329,336*maxf(0,1-phase_age/3.75),3,ICE)
	elif stage=="take":
		plate(74,262,492,89)
		var t="空钩  ·  还可以靠夺取敌人的能力翻盘"
		if prize==12: t="针尾鱼   远投穿透敌阵，拉开距离增伤"
		if prize==9: t="刀背鲭   回钩展开宽刃，贴船收钩伤害更高"
		if gamble and prize>=0: t+="   ·   "+("每三投再抛一次" if echo_bait else "每五投回一格潮能")
		label(320,289,t,12,PAPER,true)
		button(211,302,218,"挂饵出航" if prize>=0 else "继续出航","sail",32)
	elif stage=="fork":
		panel("浅滩退潮")
		label(320,107,"海峡另一边，礁群间有鱼影。",14,PAPER,true)
		if lure()>=0:
			minnow(Vector2(320,156),lure(),true)
			label(320,202,FISH[lure()]+"  ·  放生会失去当前攻击形态",12,ICE,true)
			button(110,249,188,"保留活饵","carry",32)
			button(340,249,188,"放生   +2 格潮能","swim",32)
		else: button(227,215,186,"穿过海峡","carry",32)
	elif stage=="market": draw_market()
	elif stage=="pact":
		panel("鲸契   /   裂齿")
		merch(Vector2(320,105),1,1.55)
		label(320,154,"鲸牙使每投多出两钩，单钩威力降低",14,PAPER,true)
		label(320,183,"抵押物本航次无法取回   ·   船体 %d / 6"%hp,12,SUN,true)
		if hp>2: button(105,210,197,"献出 2 点船体","blood",30)
		else: label(202,230,"船体不足",12,BRASS,true)
		if 0 in cores: button(336,210,197,"失去电鳗电囊","trade",30)
		else: label(435,230,"没有电囊",12,BRASS,true)
		button(218,266,204,"拒绝并挑战拾船公","pass",30)
	elif stage=="return": strip("退潮的水声里，有什么在往回游……" if freed>=0 else "拾船公沉入海底。小船回到了浅湾。")
	elif stage in ["loss","end"]:
		panel("沉船  /  "+cause if stage=="loss" else "浅湾归航")
		label(320,102,"  ·  ".join(receipts) if receipts else "空钩航行",12,SUN,true)
		label(320,140,"出钩 %d 次     夺取 %d 次     航次 %d"%[shots,stolen,run_seed],12,PAPER,true)
		var recap="放生的"+FISH[freed]+"游进了暗流" if freed>=0 else "水纹下还有别的可能"
		if stage=="loss": recap="最后一击  "+cause+"  −%d   ·   "%damage_amt+("横移避开冲锋" if "冲" in cause else "留两格潮能，空格护身")
		label(320,184,recap,12,ICE,true)
		button(95,244,140,"同局重试","again",30)
		button(250,244,140,"新航次","fresh",30)
		button(405,244,140,"回标题","home",30)
	if paused:
		buttons.clear()
		panel("试航暂停")
		button(217,89,206,"继续航行","resume",30)
		button(217,140,206,"辅助瞄准  "+("开" if assist else "关"),"assist",30)
		button(217,191,206,"重试同一开局","again",30)
		button(217,242,206,"返回标题","home",30)
