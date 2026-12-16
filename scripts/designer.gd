extends Node2D
# Separate scene instance. The suspended voyage is never used as a parameter store.
var host
var g
var paused=true
var panel=true
var group=0
var page=0
var tabs=["试航","船与钩","夺取","鱼与潮","经济","关卡","首领","生物","装备","掉落池","鱼获","组合","核心","海域","方案"]
var actions=[]
var item=0
var enemy=0
var fish=0
var kit=0
var core=0
var sea=0
var slot=0
var seed_id=731
var note="先调参数，再按 F3 运行"
var defaults={}
var pool_names=["商店","宝藏","首领","奇遇","鲸契"]
var fields=["tune","LIFE","mob_speed","GRADES","ITEMS","KITS","VALUE","PAIRS","BAIT","pool_override","weights","extra_waves","zone_hp","lab_rules"]
var start=0.0
var damage=0
var anchor=false
var selected=-1
var meters=[]
var resetting=false
const PAPER=Color("f4ebcd")
const GOLD=Color("ffcc76")
const GREEN=Color("83e8ca")
const DARK=Color("112935")
static func launch(owner_game):
	var child=load("res://sea.tscn").instantiate()
	var tool=load("res://scripts/designer.gd").new()
	tool.host=owner_game
	tool.g=child
	child.file="user://designer-transient.cfg"
	child.lab=tool
	owner_game.cancel()
	owner_game.hide()
	owner_game.set_process(false)
	owner_game.set_process_input(false)
	owner_game.sound.silence()
	owner_game.get_parent().add_child(child)
	var layer=CanvasLayer.new()
	layer.layer=20
	child.add_child(layer)
	layer.add_child(tool)
	tool.setup()
	return tool

func setup():
	for key in pool_names: g.pool_override[key]=g.source_pool(key).duplicate()
	for j in 8: g.lab_rules.append([0,0,1,100,0,1,0])
	defaults=snapshot()
	g.config=host.config.duplicate()
	g.profile.tutorial=true
	g.profile.flags=g.FLAGS.duplicate()
	g.profile.wins=1
	restart()
func snapshot():
	var data={}
	for key in fields: data[key]=g.get(key).duplicate(true)
	return data
func restore(data):
	for key in fields: g.set(key,data[key].duplicate(true))
	restart()
func restart():
	g.begin(seed_id)
	g.suppress=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	g.intro=0
	g.debug_run=true
	anchor=false
	paused=true
	reset_stats()
func reset_stats():
	start=g.time
	damage=0
func exit_lab():
	g.sound.silence()
	g.set_process_input(false)
	g.set_process(false)
	host.sound.queue_free()
	host.sound=load("res://scripts/music.gd").new()
	host.add_child(host.sound)
	host.suppress=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	host.show()
	host.set_process(true)
	host.set_process_input(true)
	host.queue_redraw()
	g.queue_free()
func over_panel():
	return panel and get_viewport().get_mouse_position().x<260
func capture(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_F1: return true
		match e.keycode:
			KEY_F2: panel=not panel
			KEY_F3: paused=not paused
			KEY_F4: exit_lab()
			KEY_F5: restart()
			KEY_ESCAPE:
				if not paused and not panel: return false
				panel=false
				paused=false
			_: return paused
		return true
	if e is InputEventMouseButton:
		if not e.pressed:
			selected=-1
			if e.button_index==MOUSE_BUTTON_LEFT: g.suppress=false
			return paused
		if panel and e.position.x<260:
			if e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
				page=maxi(0,page+(1 if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1))
				return true
			for i in actions.size():
				var a=actions[i]
				if a[0].has_point(e.position):
					if a.size()==3:
						if e.button_index==MOUSE_BUTTON_RIGHT: a[2].call()
						else:
							selected=i
							a[1].call(e.position.x)
					else: a[1].call()
					break
			queue_redraw()
			return true
	if e is InputEventMouseMotion and selected>=0 and selected<actions.size() and actions[selected].size()==3:
		actions[selected][1].call(e.position.x)
		return true
	return paused
func _process(_dt):
	queue_redraw()
func txt(x,y,s,c=PAPER,size=11):
	draw_string(g.font,Vector2(x,y),str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)
func button(x,y,w,s,cb,on=false,h=20):
	var rect=Rect2(x,y,w,h)
	draw_rect(rect,Color("346b69") if on else (Color("365769") if rect.has_point(get_viewport().get_mouse_position()) else Color("203e4d")))
	txt(x+4,y+h-5,s,GOLD if on else PAPER)
	actions.append([rect,cb])
func row(y,n,v,lo,hi,step,cb,base=null):
	var set_value=func(z):
		var val=clampf(z,lo,hi)
		cb.call(int(round(val)) if step>=1 else snappedf(val,.001))
		g.energy=mini(g.energy,g.cap())
		g.cat=mini(g.cat,g.paw_limit())
		if g.room.kind=="商店": g.arrange()
	txt(7,y+13,n)
	txt(101,y+13,str(snappedf(v,.001)),GOLD if base!=null and base!=v else GREEN)
	button(153,y,19,"−",func():set_value.call(v-step))
	button(233,y,19,"+",func():set_value.call(v+step))
	draw_rect(Rect2(175,y+8,55,4),Color("476372"))
	draw_rect(Rect2(175,y+8,55*clampf((v-lo)/maxf(hi-lo,.001),0,1),4),GREEN)
	var drag=func(x):set_value.call(lo+snappedf(clampf((x-175)/55,0,1)*(hi-lo),step))
	actions.append([Rect2(173,y,59,20),drag,func():set_value.call(base if base!=null else v)])
func picker(y,key,labels):
	var v=get(key)
	button(7,y,25,"◀",func():set(key,posmod(v-1,labels.size())))
	txt(40,y+15,str(v)+"  "+str(labels[v]),GREEN)
	button(226,y,26,"▶",func():set(key,(v+1)%labels.size()))
func toggle(a,id):
	if id in a: a.erase(id)
	else: a.append(id)
func launch_room(kind):
	g.region(sea)
	reset_stats()
	var i=g.rooms.find_custom(func(r):return r.kind==kind)
	if kind=="海战": i=4
	g.enter(i,Vector2(308,180))
	g.intro=0
	g.inv=1.1
	anchor=false
	reset_stats()
	note="已生成 "+kind+" · F3 运行"
func target_dummy():
	g.enter(0,Vector2(295,180))
	g.inlet=false
	g.room=g.room.duplicate(true)
	g.room.kind="训练"
	g.room.drops=[]
	g.drops=[]
	g.wonders=[]
	g.room.clear=false
	g.stalls=[]
	g.waves=0
	g.enemies=[]
	g.hazards=[]
	g.reefs=[]
	g.hooks=[]
	var e=g.spawn(enemy,g.p+Vector2(140,0))
	e.born=0
	if anchor: e.stun=999999.0
	g.intro=0
	reset_stats()
func save_slot():
	var cfg=ConfigFile.new()
	cfg.set_value("lab","rules",snapshot())
	cfg.set_value("lab","seed",seed_id)
	note="已保存调参和种子" if cfg.save("user://designer%d.cfg"%slot)==OK else "保存失败"
func load_slot():
	var cfg=ConfigFile.new()
	if cfg.load("user://designer%d.cfg"%slot)!=OK: note="此槽暂无方案"; return
	var data=cfg.get_value("lab","rules",{})
	if not valid(data): note="版本或参数不匹配"; return
	seed_id=clampi(int(cfg.get_value("lab","seed",731)),1,999999)
	restore(data)
	note="方案已载入 · 同种子重开"
func valid(data):
	if not data is Dictionary or not data.get("lab_rules") is Array: return false
	for k in fields:
		if not data.has(k) or typeof(data[k])!=typeof(defaults[k]) or data[k].size()!=defaults[k].size(): return false
	for a in g.TUNING:
		var v=data.tune.get(a[1])
		if not (v is float or v is int) or not is_finite(v) or v<a[4] or v>a[5]: return false
	for a in data.lab_rules:
		if not a is Array or a.size()!=7: return false
		for i in 7:
			if not a[i] is int or a[i]<[0,0,1,0,0,-20,0][i] or a[i]>[11,14,30,100,9,20,61][i]: return false
		if a[1] in [11,12] and a[6]>[10,15][a[1]-11]: return false
	for k in pool_names:
		if not data.pool_override.get(k) is Array: return false
		for i in data.pool_override[k]:
			if not i is int or i<0 or i>=g.ITEMS.size(): return false
	return true
func _draw():
	actions=[]
	var secs=maxf(0.001,g.time-start)
	draw_rect(Rect2(262,36,373,21),DARK)
	txt(267,51,"试航  "+("暂停" if paused else "运行")+"  F2 面板  F3 停走  F4 退出  %.1fs  伤%d  DPS %.1f"%[secs,damage,damage/secs],GREEN)
	if not panel: return
	draw_rect(Rect2(0,0,259,360),DARK)
	for j in tabs.size():
		button(5+(j%5)*50,4+int(j/5)*21,48,tabs[j],func():group=j;page=0;resetting=false,group==j)
	var heading=tabs[group] if group<15 else ""
	var labels=g.ITEMS.map(func(t):return t[1])
	match group:
		0:
			row(70,"航程种子",seed_id,1,999999,1,func(v):seed_id=v,731)
			picker(94,"sea",g.SEAS)
			for j in 8:
				var k=["海战","精英","首领","商店","宝藏","奇遇","鲸契","秘境"][j]
				button(7+j%4*62,119+int(j/4)*23,59,k,func():launch_room(k))
			row(168,"生命",g.hp,1,6,1,func(v):g.hp=v)
			row(191,"潮能",g.cells(g.energy),0,g.cells(g.cap()),1,func(v):g.energy=v*50)
			row(214,"金币",g.gold,0,500,1,func(v):g.gold=v)
			row(237,"反钓",g.counter,0,2,1,func(v):g.counter=v)
			row(260,"猫爪充能",g.cat,0,g.paw_limit(),1,func(v):g.cat=v)
			button(7,284,72,"无敌",func():g.god=not g.god,g.god)
			button(82,284,90,"清空装备",func():g.bag.clear();g.cores.clear();g.ranks.clear();g.energy=mini(g.energy,g.cap()))
			button(175,284,77,"统计清零",reset_stats)
		1,2,3,4,5,6:
			var rows=g.TUNING.filter(func(a):return a[0]==heading)
			page=clampi(page,0,int((rows.size()-1)/9))
			for j in mini(9,rows.size()-page*9):
				var r=rows[page*9+j]
				var k=r[1]
				row(70+j*23,r[2],g.tune[k],r[4],r[5],r[6],func(v):g.tune[k]=v,r[3])
			button(7,283,66,"上一页",func():page-=1)
			txt(102,298,"%d / %d"%[page+1,ceili(rows.size()/9.0)])
			button(182,283,70,"下一页",func():page+=1)
			note="右键滑条还原 · 开局项需 F5"

		7:
			picker(72,"enemy",g.MOB)
			row(103,"基础生命",g.LIFE[enemy],1,8000,1,func(v):
				var old=g.LIFE[enemy]
				g.LIFE[enemy]=v
				for e in g.enemies:
					if e.i==enemy:
						e.h=maxi(1,roundi(e.h*float(v)/old))
						if e.has("max_hp"): e.max_hp=maxi(1,roundi(e.max_hp*float(v)/old))
				,defaults.LIFE[enemy])
			row(130,"移动速度",g.mob_speed[enemy],0,200,1,func(v):g.mob_speed[enemy]=v,defaults.mob_speed[enemy])
			button(7,160,119,"静止靶 · 140",func():anchor=true;target_dummy())
			button(130,160,122,"实战单挑",func():anchor=false;target_dummy())
			button(7,187,120,"增援一只",func():g.spawn(enemy,Vector2(490,120));g.room.clear=false)
			txt(9,229,"静靶只冻结行动，仍吃伤害与护盾。")
			txt(9,251,"首领阶段测试请用试航 → 首领。")
		8,9:
			picker(72,"item",labels)
			if group==8:
				row(101,"品质",g.GRADES[item],0,4,1,func(v):g.GRADES[item]=v,defaults.GRADES[item])
				row(126,"底价",g.ITEMS[item][3],0,99,1,func(v):g.ITEMS[item][3]=v,defaults.ITEMS[item][3])
				button(7,153,242,g.ITEMS[item][2],func():
					toggle(g.bag,item)
					g.energy=mini(g.energy,g.cap())
					if g.room.kind=="商店": g.arrange()
					,item in g.bag)
				txt(8,195,"点效果装卸 · 当前 "+("已装备" if item in g.bag else "未装备"),GOLD)
				for j in 5: row(202+j*21,"品质%d权重"%j,g.weights[j],1,50,1,func(v):g.weights[j]=v,defaults.weights[j])
			else:
				for j in 5:
					var k=pool_names[j]
					var a=g.pool_override[k]
					button(7,100+j*26,240,k+"   "+str(a.size())+" 件   "+("已加入" if item in a else "可加入"),func():toggle(a,item),item in a)
				button(7,240,240,"重新生成商店",func():launch_room("商店"))
				txt(8,281,"修改候选池 · 仍受品质和持有条件限制")
		10,11:
			picker(70,"fish",g.FISH)
			if fish==7: txt(8,116,"倒影是影船，不能装入鱼篓。")
			elif group==10:
				row(98,"基础售价",g.VALUE[fish],0,15,1,func(v):g.VALUE[fish]=v,defaults.VALUE[fish])
				row(122,"补潮格数",g.BAIT[fish],0,9,1,func(v):g.BAIT[fish]=v,defaults.BAIT[fish])
				button(7,148,240,"加入并挂饵（满时替换末尾）",func():
					if g.basket.size()>=g.storage():g.remove_slot(g.basket.size()-1)
					g.basket.append(fish)
					g.equip_slot(g.basket.size()-1)
					g.selected_fish=g.equipped)
				button(7,174,240,"清空鱼篓",func():g.basket=[];g.selected_fish=0;g.equipped=-1)
				txt(7,219,g.LURES[fish])
				txt(7,245,"食用 · "+g.bait_text(fish))
				txt(7,270,"补潮只对食用补潮型有效")
			else:
				picker(106,"core",g.CORE)
				button(7,131,240,"配对核心 · "+g.CORE[g.PAIRS[fish]],func():g.PAIRS[fish]=core)
				picker(170,"kit",labels)
				button(7,198,240,"切换装备配方 · "+labels[kit],func():toggle(g.KITS[fish],kit),kit in g.KITS[fish])
				txt(8,247,"满套 · "+g.FINISHERS[fish],GREEN)
				txt(8,271,"上方选候选，点下方按钮应用")
		12:
			picker(72,"core",g.CORE)
			row(101,"能力等级",1+g.bonus_rank(core) if core in g.cores else 0,0,3,1,func(v):
				if v==0:g.cores.erase(core)
				elif not core in g.cores:g.cores.append(core)
				g.ranks[core]=maxi(0,v-1))
			txt(8,145,g.INFO[core])
			txt(8,170,"每级 · "+g.BOOST[core])
			row(193,"猫爪编号",g.paw_id,0,5,1,func(v):g.paw_id=v)
			txt(8,237,g.PAWS[g.paw_id]+"  "+g.PAW_HELP[g.paw_id])
			button(8,257,237,"充满猫爪",func():g.cat=g.paw_limit())
		13:
			picker(72,"sea",g.SEAS)
			row(102,"生命倍率",g.zone_hp[sea],0.5,8,0.05,func(v):g.zone_hp[sea]=v,defaults.zone_hp[sea])
			row(128,"追加波数",g.extra_waves[sea],0,6,1,func(v):g.extra_waves[sea]=v,defaults.extra_waves[sea])
			for j in 3:
				button(7+j*82,155,79,["雷云","月影","倒影"][j],func():
					g.sky=g.sky^(1<<j)
					g.dark=bool(g.sky&2)
					g.companion=bool(g.sky&4)
					,bool(g.sky&(1<<j)))
				button(7+j*82,180,79,g.WEATHER[j],func():g.conditions=g.conditions^(1<<j),bool(g.conditions&(1<<j)))
			row(210,g.VOYAGES[g.charter],g.charter,0,3,1,func(v):g.charter=v)
			row(234,g.CREW[g.captain],g.captain,0,2,1,func(v):g.captain=v)
			button(7,263,241,"按当前天象重新生成所选海域",func():g.region(sea);g.intro=0;reset_stats())
			txt(7,302,"船长起装按 F5 重开生效")
		14:
			picker(74,"slot",["方案 A","方案 B","方案 C"])
			button(7,105,117,"保存参数",save_slot)
			button(129,105,121,"读取并重开",load_slot)
			button(7,140,243,"回到原航程   F4",exit_lab)
			txt(8,188,"方案保留规则和种子，不保存战斗现场。")
			txt(8,212,"原始值内置，恢复不删除方案。")
			txt(8,236,"F2 隐藏面板   F3 暂停或运行")
			txt(8,260,"F5 以当前参数重开")
			button(7,280,242,"编辑条件规则  ·  8 条",func():group=15)
		15: rules_view()
	txt(7,322,note,GOLD)
	button(6,330,66,"F3 运行" if paused else "F3 暂停",func():paused=not paused)
	button(75,330,74,"F5 重开",restart)
	button(152,330,100,"确认恢复？" if resetting else "恢复初始值",func():
		if resetting:
			seed_id=731
			g.captain=0
			g.charter=0
			g.conditions=0
			restore(defaults)
			note="初始规则已恢复"
		resetting=not resetting,resetting)

var rule_id=0
var rolls=RandomNumberGenerator.new()
var counts=[]
const EVENTS=["关闭","击杀","回钩杀","夺取","清房","反钓","正投","受伤存活","完美起鱼","卖鱼","放爪","食用"]
const CHECK=["总是","血量≤2","满血","空潮","满潮","有活饵","无活饵","首领房","海战房","精英房","有装备","有核心","挂指定鱼","速度>65","已夺天象"]
const RESULTS=["潮格","金币","爪充能","生命","反钓次数","过载投数","爆钩投数","聚敌投数","修补剂","无敌秒数"]
func clear_events():
	counts=[0,0,0,0,0,0,0,0]
	rolls.seed=seed_id
func trigger(event):
	for j in g.lab_rules.size():
		var a=g.lab_rules[j]
		if a[0]!=event: continue
		var id=a[6]
		if not [true,g.hp<=2,g.hp==6,g.energy==0,g.energy>=g.cap(),g.lure()>=0,g.lure()<0,g.index==11,g.room.kind=="海战",g.room.kind=="精英",id in g.bag,id in g.cores,g.lure()==id,g.vel.length()>65,g.sky!=0][a[1]]: continue
		counts[j]+=1
		if counts[j]%a[2]!=0 or rolls.randi_range(1,100)>a[3]: continue
		var n=a[5]
		match a[4]:
			0: g.energy=clampi(g.energy+n*50,0,g.cap())
			1: g.gold=maxi(0,g.gold+n)
			2: g.cat=clampi(g.cat+n,0,g.paw_limit())
			3: g.hp=clampi(g.hp+n,1,6)
			4: g.counter=clampi(g.counter+n,0,2)
			5: g.feast=clampi(g.feast+n,0,16)
			6: g.bonus_casts=clampi(g.bonus_casts+n,0,9)
			7: g.eddies=maxi(0,g.eddies+n)
			8: g.med=clampi(g.med+n,0,1)
			9: g.inv=maxf(0,maxf(0,g.inv)+n)
		note="规则 %d · %s %s"%[j+1,RESULTS[a[4]],n]
func rules_view():
	var a=g.lab_rules[rule_id]
	row(69,"规则序号",rule_id+1,1,8,1,func(v):rule_id=v-1)
	row(94,EVENTS[a[0]],a[0],0,EVENTS.size()-1,1,func(v):a[0]=v;counts[rule_id]=0,0)
	row(119,CHECK[a[1]],a[1],0,CHECK.size()-1,1,func(v):a[1]=v;a[6]=0;counts[rule_id]=0,0)
	if a[1] in [10,11,12]:
		var options=[g.ITEMS.map(func(t):return t[1]),g.CORE,g.FISH][a[1]-10]
		row(143,options[a[6]],a[6],0,options.size()-1,1,func(v):a[6]=v)
	row(166,"每几次",a[2],1,30,1,func(v):a[2]=v,1)
	row(189,"概率 %",a[3],0,100,1,func(v):a[3]=v,100)
	row(212,RESULTS[a[4]],a[4],0,RESULTS.size()-1,1,func(v):a[4]=v,0)
	row(235,"变化量",a[5],-20,20,1,func(v):a[5]=v,1)
	button(7,264,111,"关闭此规则",func():a[0]=0;counts[rule_id]=0)
	button(123,264,128,"返回方案",func():group=14)
	txt(8,303,"事件 → 条件 → 频率 → 效果 · 追加结算")
