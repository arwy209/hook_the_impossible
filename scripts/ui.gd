extends "scene.gd"
var buttons=[]
var hover=""
var page=0
var previous="title"
var select_e=0
var select_c=0
var select_b=0
var last_mode=""
const PRESETS=["雷电渔网","漩涡绞杀","雷暴中心","月光倒影","巨兽捕获"]
const NIGHT=Color("101d32")
const BRASS=Color("ba9062")
const PAPER=Color("fff0cd")
func plate(x,y,w,h,c=NIGHT):
	box(x+3,y,w-6,h,c)
	box(x,y+3,w,h-6,c)
func button(x,y,w,t,id,h=24,active=false):
	var r=Rect2(x,y,w,h)
	var over=r.has_point(mouse)
	var focus=active or over
	if over and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): y+=1
	plate(x,y+2,w,h,Color("100f20"))
	plate(x,y,w,h,Color("ffcf7f") if focus else Color("223b50"))
	box(x+4,y,w-8,1,PAPER if focus else Color("497175"))
	if over:
		for j in [-1,1]:
			var q=Vector2(x+w*.5+j*(w*.5-7),y+h*.5)
			sparkle(q,3,NIGHT)
	fit_label(x+w*.5,y+h*.5+4,t,w-15,NIGHT if focus else PAPER,true)
	buttons.append([r,str(id)])
func fit_label(x,y,t,w,col,center=false):
	var sz=12
	while sz>8 and font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>w: sz-=1
	if sz<12: sz=mini(9,sz)
	var q=Vector2(x,y)
	if center: q.x-=font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x*.5
	draw_string(font,q.round(),t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)
func panel(t):
	box(0,0,640,360,Color(.025,.03,.09,.76))
	plate(57,19,526,322,Color("090e20"))
	plate(60,22,520,316,BRASS)
	plate(61,23,518,314,NIGHT)
	for x in [71,569]:
		for y in [33,327]:
			sparkle(Vector2(x,y),5,BRASS)
	box(88,63,464,1,Color("5b4451"))
	label(320,53,t,17,PAPER,true)
func back():
	button(245,295,150,"返回   Esc","back")
func title():
	paint("port",Vector2(320,180))
	for i in 15:
		var x=365+fmod(i*51+clock*9,143)
		box(x,195+i*9,5+i%7,1,Color(1,.86,.58,.45+.4*sin(clock*3+i)))
	for j in 5:
		var q=Vector2(339+fmod(clock*6+21*j,164),61+sin(j*13.8)*21)
		for d in [-1,1]: line(q,q+Vector2(5*d,-2+sin(clock*3+j)*2),NIGHT,1.6)
	var q=Vector2(434,248+round(sin(clock*2)*2))
	for i in 5: box(382+sin(clock*2+i)*6,272+i*3,98-i*14,2,Color("201a39"))
	paint("pilot"+str(int(fmod(clock,4)<.16)),q,2.85)
	line(q+Vector2(27,0),q+Vector2(67,-51),NIGHT,3)
	arc(q+Vector2(84,-6),48,PAPER,1,4.34,6.99)
	sparkle(q+Vector2(120,25),5,SUN)
	label(44,58,"H O O K    T H E",13,SUN)
	label(45,106,"IMPOSSIBLE",30,Color("883c46"))
	label(43,103,"IMPOSSIBLE",30,PAPER)
	box(44,123,194,1,BRASS)
	for j in 4:
		var y=153+j*38
		var rect=Rect2(43,y,195,29)
		var focus=rect.has_point(mouse) or (j==0 and not Rect2(43,153,195,145).has_point(mouse))
		if focus:
			plate(44,y,191,29,Color("853d47"))
			arc(Vector2(60,y+14),5,SUN,2,0,PI)
			box(64,y+7,2,8,SUN)
		label(78,y+20,["开始航行","海洋图鉴","航行设置","退出游戏"][j],14,PAPER if focus else Color("bcabb0"))
		buttons.append([rect,["dock","book","settings","exit"][j]])
	label(45,332,"六海航程     /     01 — 06",10,BRASS)
func hud():
	if catch_flash>0 and held_prize>=0 and catch_id<0: surface_prize()
	if inlet:
		if catch_id<0:
			plate(15,12,292,44)
			merch(Vector2(38,34),start_item,1.1)
			label(59,30,ITEMS[start_item][1],12,SUN)
			fit_label(59,46,ITEMS[start_item][2],241,PAPER)
			if dock_find>=0:
				plate(410,12,215,44)
				merch(Vector2(431,35),dock_find,1.0)
				label(452,30,ITEMS[dock_find][1],12,SUN)
				label(452,46,"空钩收线时发射三钩并拦弹",10,PAPER)
			if lure()>=0 and catch_flash<=0:
				plate(410,12,215,44)
				minnow(Vector2(431,35),lure())
				label(452,30,fish_name(equipped),12,ICE)
				fit_label(452,46,LURES[lure()],168,PAPER)
		return
	if room.clear and room.spots.any(func(f):return mouse.distance_to(f.p)<40) and catch_id<0 and ttl<=0:
		hint(Vector2(320,320),"左键下钩    右键直接深钓")
	if not inlet and index!=11:
		plate(156,8,152,23)
		label(232,24,"B  "+(BUILDS[lure()]+"  %d/3"%build_stage(lure()) if lure()>=0 else "剪网  三钩拦弹" if rig else "未挂鱼饵"),10,ICE,true)
		plate(315,8,118,23)
		label(322,24,"%d / 6    %s"%[zone+1,SEAS[zone]],11,PAPER)
		if feast>0 or bonus_casts>0: label(440,24,"强化剩%d投"%feast if feast else "爆炸剩%d投"%bonus_casts,10,SUN)
	if index==11 and not inlet:
		plate(464,7,82,23)
		label(505,23,"B "+(fish_name(equipped) if lure()>=0 else "背包"),10,ICE,true)
	if room.kind=="渔场" and room.spots and not shoal and ttl<=0 and not room.spots.any(func(f):return f.p.distance_to(mouse)<40):
		hint(Vector2(320,323),"潮间带     选一处落钩，其他水纹会消散")
	if enemies and not target and (ttl<=0 or anchor_set) and (net_used==0 or anchor_set or anchor_wait>0 or age<3):
		var hot=anchor_set and anchor_age>=.36
		plate(190,288,260,22,Color("09182cda"))
		var help="长按左键，横移扫过敌人再松手" if net_used==0 else "Shift   "+technique(lure())+"    "+tether_tip()
		if anchor_set: help=technique(anchor_lure)+"   扫过 %d    松手收线"%latched.size() if hot else "绷紧鱼线…"
		elif anchor_wait>0: help=technique(lure())+"   %.1f"%anchor_wait
		label(320,303,help,10,SUN if hot else ICE,true)
		if anchor_set: box(198,307,244*minf(1,anchor_age/.36),2,SUN)
	if damage_time>0 or hp<=2:
		var strength=maxf(clampf((damage_time-.66)*1.9,0,1),.21+.09*sin(clock*5) if hp<=2 else 0)
		for j in 7:
			draw_rect(Rect2(j*3,j*3,640-j*6,360-j*6),Color(1,.15,.1,(7-j)*strength*.0014*config["闪光"]),false,3)
		if damage_time>0:
			box(14,37,236,37,INK)
			box(14,37,3,37,RED)
			fit_label(23,52,"%s   失去%d点生命"%[cause,damage_amt],220,RED)
			label(23,68,impact_note,10,PAPER)
			if damage_dir.length()>0:
				var q=p+damage_dir*26
				poly_arrow(q,damage_dir)
		elif hp<=2:
			box(14,38,116,20,INK)
			label(20,52,"危险   Q 修补 +2" if med else "危险   寻找商店",11,RED)
	plate(11,7,136,26)
	for i in 6:
		var x=23+14*i
		var c=Color("ff6a57") if i<hp else Color("4d4156")
		box(x-5,16,10,5,c)
		for j in [-4,1]: box(x+j,14,4,2,c)
		for j in 4: box(x-4+j,21+j,8-2*j,1,c)
		if i<hp: box(x-3,16,2,2,PAPER)
	label(104,24,"%d/6"%hp+(" 甲" if 2 in cores and shield<=0 else ""),10,PAPER)
	plate(553,7,74,25)
	merch(Vector2(568,19),14,.66)
	label(582,24,str(gold),12,SUN)
	mini_chart()
	plate(11,320,158,32)
	label(19,333,"空格 %s %d/%d"%[PAWS[paw_id],cat,paw_limit()],10,SUN if cat==paw_limit() else PAPER)
	label(19,346,["无敌 2.2 秒","冲撞","冻结 2 秒","清弹电击","回血反钓","聚怪连爆"][paw_id] if paw_time<=0 else "护身 %.1f 秒"%paw_time,10,ICE)
	box(112,326,1,20,BRASS)
	label(120,334,"Q 药" if med else "B",10,PAPER)
	label(120,346,"+2 血" if med else "鱼舱",9,ICE if med else BRASS)
	if mouse.y>=319 and mouse.x<165: hint(Vector2(127,307),"每清一间战斗房充一格   "+PAW_HELP[paw_id])
	if counter and not inlet and not shoal:
		var cy=90 if damage_time>0 or hp<=2 else 49
		plate(11,cy-12,174,17,Color("101d32dc"))
		label(18,cy,"反钓 ×%d  ·  亮金时右键落点"%counter,10,SUN)
	plate(471,320,157,32)
	label(481,334,"潮能  %d/%d 格"%[cells(energy),cells(cap())],10,ICE)
	for j in cells(cap()):
		box(481+11*j,339,9,7,ICE if j<cells(energy) else Color("474662"))
		if j<cells(energy): box(482+11*j,340,7,1,MILK)
	label(574,334,"C 属性",10,PAPER)
	if gain_time>0 and not shoal and ttl<=0 and catch_flash<=0 and not enemies: hint(Vector2(513,350),gain_text)
	elif not room.clear and not inlet: label(574,347,"清场 +%d 格"%cells(charge_gain(room.kind)),9,ICE)
	if cores and not shoal:
		var w=cores.size()*24
		plate(312-w*.5,320,w+16,32)
		for i in cores.size():
			var q=Vector2(320+(i-(cores.size()-1)*.5)*24,335)
			var id=cores[i]
			icon(q,id,10)
			for k in bonus_rank(id): box(q.x-4+k*5,q.y+12,4,2,SUN)
			if mouse.distance_to(q)<13: hint(q,CORE[id]+"  "+INFO[id]+("   "+BOOST[id]+" ×"+str(bonus_rank(id)) if bonus_rank(id)>0 else ""))
	if stolen_time>0:
		arc(p,25+sin(clock*7)*3,SUN,2)
		if room.get("scattered",false): label(320,52,"守兽退散   ·   减少一波",11,SUN,true)
	for e in enemies:
		if e.i>=11:
			plate(183,7,274,27)
			box(189,26,262,4,Color("522840"))
			box(189,26,262*float(e.h)/LIFE[e.i],4,RED)
			for f in [tune["p2"],tune["p1"]]: box(189+262*f,25,2,6,NIGHT)
			label(320,21,MOB[e.i]+"    "+["初潮","巨浪","狂潮"][phase(e)]+(("   潮盾 · 夺取可破" if e.lost<0 else "   潮盾 %.1f"%e.guard) if e.guard>0 else ""),11,PAPER,true)
	if room.clear and not shoal and not room.spots.any(func(f):return mouse.distance_to(f.p)<40) and ttl<=0 and not target and not stalls and not room.kind=="鲸契":
		if drops.any(func(o):return o.has("box")): hint(Vector2(320,295),"E  开启宝箱")
		elif index==11: hint(Vector2(320,295),"E  "+("归港结算" if zone==5 else "驶向"+SEAS[zone+1]))
		elif room.kind=="奇遇" and drops: hint(Vector2(320,295),"E  查看奇遇")
const SYMBOLS=["tent","box","bottle","tail","fang","skull","key","moon"]
const TITLES=["鱼市","宝藏","奇遇","鲸契","精英","首领","秘境","月影"]
var pack=false
var release_slot=-1
func cargo_view():
	panel("船舱背包     /     %d 枚金币"%gold)
	label(87,84,"活鱼 %d/%d   F 切换"%[basket.size(),storage()],11,ICE)
	for i in 3:
		var y=94+i*40
		var q=Vector2(108,y+17)
		plate(85,y,179,35,Color("365361") if i==selected_fish and i<basket.size() else Color("242b44"))
		if i>=basket.size():
			label(174,y+21,"封舱" if i>=storage() else "空位",10,BRASS,true)
			continue
		minnow(q,basket[i])
		label(129,y+22,fish_name(i),10,PAPER)
		if i==equipped: label(232,y+22,"挂饵",10,ICE)
		buttons.append([Rect2(85,y,179,35),"fish"+str(i)])
	if basket:
		var id=basket[selected_fish]
		fit_label(282,84,LURES[id],268,SUN)
		if fish_mark(selected_fish): fit_label(282,188,SIGN_INFO[fish_mark(selected_fish)],264,SUN)
		fit_label(282,104,"绷线   "+NET_TIP[id],271,ICE)
		button(282,117,126,("卸饵用三钩" if rig else "已挂钩") if selected_fish==equipped else "换上活饵","equip",24,selected_fish==equipped)
		button(416,117,138,"消耗 · "+bait_text(id),"bait")
		button(282,148,126,("卖出 " if room.kind=="商店" else "鱼市可卖 ")+"%d 金"%price_fish(id),"sell")
		if id in [4,5,6] and id+22 not in bag:
			button(416,148,138,"锻造 "+ITEMS[id+22][1]+" −%d金"%tune["forgeprice"],"forge")
			if not fish_mark(selected_fish) or Rect2(416,148,138,24).has_point(mouse):
				box(279,174,278,22,NIGHT)
				fit_label(282,190,ITEMS[id+22][2],263,ICE)
		label(282,210,"吃掉后，接下来%d投的主钩多造成%d点伤害"%[tune["eat"],tune["buff"]],9,BRASS)
		var names=KITS[id].map(func(n):return ITEMS[n][1])
		fit_label(320,287,"搭配"+CORE[PAIRS[id]]+"和以下任一装备，可"+FINISHERS[id]+"    "+" / ".join(names),470,SUN if build_stage(id)==3 else ICE,true)
		button(461,195,93,"确认放流" if release_slot==selected_fish and ttl>0 else "放流","free",21)
	else:
		label(282,121,"卸下鱼饵可用三钩拦弹。" if rig else "点水纹钓鱼，第一尾自动挂上鱼钩。",12,PAPER)
		label(282,149,"夺走敌人能力，清场后找回逃散的鱼群。",11,ICE)
	label(86,234,"装备  ◆0–4 品质   /   本局常驻",10,PAPER)
	label(396,234,"夺取匹配能力只需2格",10,PAPER)
	for i in bag.size():
		var q=Vector2(97+i%16*18,250+20*int(i/16))
		merch(q,bag[i],.73)
		if mouse.distance_to(q)<10: hint(q,grade(bag[i])+"  "+ITEMS[bag[i]][2])
	for i in cores.size():
		var q=Vector2(406+i%6*25,250+22*int(i/6))
		icon(q,cores[i],9)
		if mouse.distance_to(q)<11: hint(q,CORE[cores[i]]+"  "+INFO[cores[i]])
	button(121,297,167,"Tab  海图","chart")
	button(346,297,167,"B  返回航行","back")
func voyage_view():
	panel("航海日志   /   "+CREW[captain]+"    "+str(profile.marks.size())+" / 12")
	for j in 4:
		var y=78+j*47
		var open=charter_open(j)
		button(85,y,106,VOYAGES[j] if open else "尚未开放","tide"+str(j),30,charter==j)
		label(205,y+12,RULES[j],11,PAPER)
		label(205,y+29,("已完成" if captain*4+j in profile.marks else "本船长未完成") if open else ("完成猎群或荒港开放" if j==3 else "首次通关后开放"),10,ICE if open else BRASS)
	label(320,262,"流派航印  %d / 15   ·   用三件联动击败无昼"%profile.recipes.size(),10,ICE,true)
	label(320,279,"首次通关开放装备   "+ITEMS[29+captain][1]+"   ·   "+ITEMS[29+captain][2],10,BRASS,true)
	button(100,295,208,"海况   "+weather_name() if profile.wins else "通关后可自选海况","weather")
	button(333,295,192,"返回选择船长","todock")
func weather_view():
	panel(CREW[captain]+"   /   "+VOYAGES[charter]+"    ·    叠加海况")
	for i in 3:
		var y=86+i*47
		var active=bool(conditions&(1<<i))
		button(86,y,108,WEATHER[i]+("   开" if active else "   关"),"wind"+str(i),31,active)
		label(210,y+20,CONSEQUENCES[i],11,MILK)
	for mask in range(1,8):
		var x=114+mask*49
		plate(x-20,241,40,20,SUN if mask==conditions else Color("353550"))
		for bit in 3:
			box(x-14+bit*10,249,8,5,INK if mask&(1<<bit) else BRASS)
		if seal()*8+mask in profile.crossings: sparkle(Vector2(x,269),5,ICE)
	label(320,228,"下方三点依次代表独舱、枯潮和横流，通关组合会点亮星标",10,ICE,true)
	button(206,291,228,"返回航志    "+weather_name(),"voyages")
func chart():
	if pack: cargo_view(); return
	panel((REEF_MAP if double_tide and not zone else SEAS[zone])+"    /    "+BIOMES[biome])
	label(234,77,"已航行 %d 处   ·   未收线 %d 处"%[rooms.filter(func(r):return r.visited).size(),rooms.filter(func(r):return r.visited and not r.spots.is_empty()).size()],10,ICE,true)
	var lo=Vector2.ZERO
	var hi=lo
	for i in MAP.size():
		if known(i): lo=lo.min(MAP[i]); hi=hi.max(MAP[i])
	var cell=Vector2(minf(39,floor(299/(hi.x-lo.x+1))),minf(30,floor(126/(hi.y-lo.y+1))))
	var origin=Vector2(232,146)-(lo+hi)*cell*.5
	for i in MAP.size():
		if not known(i): continue
		var x=(origin+MAP[i]*cell).round()
		var c=Color("267d80") if rooms[i].clear else Color("514257")
		if i==index: c=Color("b26842")
		var a=x-cell*.5
		box(a.x,a.y,cell.x,cell.y,NIGHT)
		box(a.x+1,a.y+1,cell.x-2,cell.y-2,c)
		box(a.x+1,a.y+1,cell.x-2,1,c.lightened(.26))
		for j in LINKS[i]:
			if not known(j) or not (rooms[i].visited or rooms[j].visited): continue
			var d=MAP[j]-MAP[i]
			var b=x+d*cell*.5
			var size=Vector2(8,8)-d.abs()*4
			draw_rect(Rect2(b-size*.5,size),PAPER)
		var scale_icon=minf(.91,cell.y/23)
		if rooms[i].visited and rooms[i].spots: sparkle(a+Vector2(6,6),4,ICE)
		if i==index: skipper(x,.5*scale_icon,captain)
		else: glyph(i,x,scale_icon)
		if Rect2(a,cell).has_point(mouse): label(234,208,rooms[i].kind+("   已清" if rooms[i].clear else "   未清"),10,PAPER,true)
	for i in 8:
		var q=Vector2(405+i%2*80,82+int(i/2)*25)
		paint("mark_"+SYMBOLS[i],q,.86)
		label(q.x+15,q.y+4,TITLES[i],11,PAPER)
	label(392,181,"双波纹   潮间渔场",10,ICE)
	label(392,197,"青色已清   紫色未清",10,BRASS)
	label(87,225,"新核心 %d / %d / %d 格   ·   持有 %d / %d 种后涨价   ·   同饵、强化和首领 %d 格"%[tune["new"],tune["new"]+2,tune["new"]+4,tune["first"],tune["second"],tune["discount"]],10,ICE)
	for i in cores.size():
		var q=Vector2(103+i*27,244)
		icon(q,cores[i],9)
		if mouse.distance_to(q)<11: hint(q,CORE[cores[i]]+"  "+INFO[cores[i]]+"  等级 "+str(1+bonus_rank(cores[i])))
	for i in bag.size():
		var x=Vector2(98+i%16*18,265+20*int(i/16))
		merch(x,bag[i],.73)
		if mouse.distance_to(x)<11: hint(mouse,grade(bag[i])+"  "+ITEMS[bag[i]][2])
	label(392,247,"鱼篓   %d / %d"%[basket.size(),storage()],11,PAPER)
	for i in basket.size():
		var q=Vector2(469+28*i,243)
		minnow(q,basket[i])
		if i==selected_fish: box(q.x-9,251,19,2,SUN)
		buttons.append([Rect2(q-Vector2(13,10),Vector2(26,21)),"fish"+str(i)])
	if basket:
		button(392,256,157,FISH[basket[selected_fish]]+"  "+bait_text(basket[selected_fish]),"bait",22)
		button(392,280,157,("出售" if room.kind=="商店" else "到鱼市出售")+"  %d 金"%(price_fish(basket[selected_fish])),"sell",22)
		var held=basket[selected_fish]
		if held in [4,5,6] and held+22 not in bag:
			button(392,304,157,"锻造 "+ITEMS[held+22][1]+"  −%d 金"%tune["forgeprice"],"forge",21)
			if Rect2(392,304,157,21).has_point(mouse): hint(Vector2(470,274),"消耗鱼获   "+ITEMS[held+22][2])
	else: label(392,270,"点击水纹收鱼",10,BRASS)
	button(85,303,141,"B  船舱背包","pack")
	button(236,303,142,"合上海图    Tab","back")
var section=0
func catalogs():
	return [MOB+FINNS,CORE,ITEMS.map(func(a):return a[1]),FISH,CREW,SEAS+[REEF_MAP]]
func pages():
	return ceili(catalogs()[section].size()/10.0)
func journal():
	var lists=catalogs()
	var total=0
	var found=0
	for data in lists:
		total+=data.size()
		found+=data.filter(func(n):return n in profile.seen).size()
	panel("海洋图鉴    %d / %d"%[found,total])
	for j in 6:
		var count=lists[j].filter(func(n):return n in profile.seen).size()
		button(74+j*82,72,80,["生物","能力","道具","鱼获","船长","海域"][j]+" %d/%d"%[count,lists[j].size()],"section"+str(j),22,section==j)
	var detail=""
	var entries=lists[section]
	for j in 10:
		var i=page*10+j
		if i>=entries.size(): break
		var x=100+j%2*245
		var y=115+int(j/2)*34
		var q=Vector2(x,y)
		plate(x-18,y-15,234,31,Color("222640"))
		var flag=[mob_flag(i),core_flag(i),item_flag(i),"",{1:"ink",2:"deep"}.get(i,""),{1:"deep",6:"market"}.get(i,"")][section]
		if entries[i] not in profile.seen:
			label(x,y+5,"?",16,BRASS,true)
			label(x+22,y+4,"%02d    "%(i+1)+(HABITAT[i] if section==3 else ("击败后记录" if section==0 else "尚未发现") if available(flag) else GOALS[FLAGS.find(flag)]+" 解锁"),10,BRASS)
			continue
		var line2=""
		match section:
			0:
				if i>=17: marine(q,i-17,.8,Color.WHITE)
				elif i>=13: portrait(q,i,.34)
				elif i>=11: paint("wreck0" if i==11 else "abyss0",q,.34)
				else: paint(str([0,1,2,3,4,5,6,7,2,3,4][i])+"_0",q,.61)
				line2=SEAS[(i-17)/2] if i>=17 else "首领" if i>=11 else ("精英" if i>=8 else "近海生物")
			1: icon(q,i); line2=INFO[i]
			2: merch(q,i); line2="◆%d "%GRADES[i]+ITEMS[i][2]
			3:
				if i==7: skipper(q,.54,captain,ICE)
				else: minnow(q,i)
				line2=bait_text(i)+("   鱼市 %d 金"%VALUE[i] if i!=7 else "")+("   可锻造" if i in [4,5,6] else "")
			4: skipper(q,.57,i); line2=["随机装备","铅制鱼坠","高速卷线轮"][i]
			5: paint("mark_wave",q)
		label(x+22,y-1,entries[i],11,PAPER)
		var summary=line2
		while summary.length()>1 and font.get_string_size(summary,HORIZONTAL_ALIGNMENT_LEFT,-1,9).x>177: summary=summary.left(-1)
		label(x+22,y+11,summary+("…" if summary!=line2 else ""),9,ICE)
		if Rect2(x-18,y-15,234,31).has_point(mouse): detail=FIELD_GUIDE[i] if section==0 else LURES[i] if section==3 else line2
	if detail:
		plate(68,270,502,23,INK)
		fit_label(320,286,detail,490,SUN,true)
	if pages()>1:
		button(85,301,103,"上一页","prev")
		button(450,301,103,"下一页","next")
	button(239,301,162,"返回    %d / %d"%[page+1,pages()],"back")
const FIELD_GUIDE=["蓄力后向前扑咬。横移或把它引向礁石。","鼓起身体后射出弯曲的棘刺。离远些从缝里穿过去。","朝锁定的方向放出扇形电波。躲到礁石背面。","抬钳后夹击前方水面。绕到它身后。","墨团落水后才会伤人。趁还没冒泡驶出去。","触须亮起后向四周放电。离开它身边的水域。","锁定船位后直冲。让它撞礁，再趁眩晕收线。","旋转抛出五枚弯刺，死后还会分裂。","同时向前后放电。留在它侧面。","连续砸击两处水面。别沿着第二处落点躲。","在两侧同时喷墨，随后换位。往侧边走。","躲开蟹钳，诱它撞礁。巨浪可以从缺口穿过。","落雷封路后会掀浪。提前找好退路。","在你身边布下电场。趁合围前穿出缺口。","冲撞时两翼也会被咬。别只挪一小步。","镜像会发射飞刺，注意船另一侧的水面。","漩涡把船拉向雷区。逆着吸力往外开。","短距离扑向船头。横移躲开。","向周围射出八根弯刺。拉开距离找空隙。","身体周围会通电。先退到远处。","射出一颗大气泡。礁石能挡住它。","冲锋距离长。朝侧面躲。","冲完会转向再撞一次。等第二次冲完再靠近。","喷墨后向后逃。绕开墨池追它。","漩涡只会把你拉近。小心附近的敌人。","向前散射七根棘刺。绕到身后。","先把船往里吸，再合嘴。立刻向外加速。","从两翼发射两排飞弹。中间留有空隙。","吐出三颗毒牙。横向躲到礁石后。"]
func goods():
	panel("沉船失物   /   取回一件" if room.has("salvage") else "潮汐宝箱   /   任选其一")
	label(320,264,"选一件带走，剩下的会沉入海底",11,BRASS,true)
	for j in room.goods.size():
		var i=room.goods[j]
		var y=75+j*58
		var rect=Rect2(90,y,460,51)
		var focus=rect.has_point(mouse)
		plate(90,y,460,51,Color("385572") if focus else Color("223b50"))
		merch(Vector2(117,y+25),i,1.3)
		label(144,y+19,ITEMS[i][1],12,SUN)
		label(426,y+19,("适合当前鱼饵  " if lure()>=0 and i in KITS[lure()] else "")+"品质 %d"%GRADES[i],9,ICE)
		fit_label(144,y+39,ITEMS[i][2],396,PAPER)
		buttons.append([rect,"item"+str(i)])
	button(245,285,150,"放弃奖励","skip")
func debug_ui():
	panel("开发航标   /   种子 "+str(run_seed))
	label(320,75,"FPS %d   钩 %d   敌 %d   伤 %.1f   频率 %.1f   %s"%[Engine.get_frames_per_second(),hooks.size(),enemies.size(),power(),speed()," ".join(cores.map(func(i):return CORE[i]))],10,ICE,true)
	button(424,169,110,"鲸契","whale",23)
	var names=["无敌 "+str(god),"满血","+50金","满潮","清场","换海域","商店","宝藏","钓月","重建房间","同种重开","返回"]
	for j in 12: button(82+120*(j%4),84+27*int(j/4),113,names[j],"dbg"+str(j),22)
	for j in 3:
		button(82,169+27*j,215,"切换  "+[MOB[select_e],CORE[select_c],ITEMS[select_b][1]][j],"cycle"+str(j),23)
		button(305,169+27*j,110,["生成","装配","添加"][j],"add"+str(j),23)
	button(423,196,110,"移除核心","remove")
	for j in 5: button(82+j*96,264,90,PRESETS[j],"set"+str(j))
	label(320,312,"被动  "+" ".join(bag.slice(0,7).map(func(i):return ITEMS[i][1])),10,MILK,true)
func menu():
	match mode:
		"voyages": voyage_view()
		"weather": weather_view()
		"dock":
			panel("选择船长   ·   "+weather_name())
			for j in 3:
				var x=102+j*151
				skipper(Vector2(x+66,105),1.24,j,Color.WHITE if crew_ok(j) else Color("51455b"))
				button(x,137,133,CREW[j] if crew_ok(j) else "？","crew"+str(j),26,j==captain)
				label(x+66,181,["随机道具与属性","铅制鱼坠","高速卷线轮"][j] if crew_ok(j) else GOALS[j-1],10,ICE,true)
			label(320,210,["每次抽取一件已开放道具   船速 110–138   攻速 ±10%","船速 112    攻速 +10%    重钩击退","船速 139    攻速 −8%    快速回钩"][captain],11,PAPER,true)
			button(96,295,130,"辅助瞄准  "+("开" if aim_help else "关"),"assist",24,aim_help)
			button(98,242,115,("双环潮道" if double_tide else "随机海图") if available("market") else "海图 ？","route",32)
			button(427,242,115,"航志 · "+VOYAGES[charter],"voyages",32)
			button(222,242,196,"带上"+CREW[captain]+"，出海","start",32,true)
			back()
		"help":
			panel("航海课")
			for j in 7: label(320,86+j*25,["咬钩后左键收，右键加码，空格保底放深。放深后金区收线","WASD 移动，长按左键或 Shift 布线，横移后松手切开敌群","金钩 · 招式后或小怪半血时按住右键，看到松手提示再放开","夺取 2–6 格，搭配活饵只需 2 格。风雷 4 格，月影 6 格","清场补充潮能   海战 +1 格   精英 +2 格   首领 +3 格","B 背包    F 换饵    C 船况    Tab 海图","清场 +1 爪，满后空格释放猫爪    Q 修补"][j],12,ICE if j in [1,4] else MILK,true)
			button(225,272,190,"明白了","resume",30,true)
		"pause":
			panel("抛锚   /   "+VOYAGES[charter]+"  ·  "+weather_name())
			label(76,85,"最近受伤",11,SUN)
			for j in damage_log.size(): label(76,111+j*28,damage_log[j],9,RED)
			for j in 5: button(220,85+j*44,200,["继续航行","航海课","设置","重新开始","放弃本局回主菜单"][j],["resume","help","settings","start","title"][j],30)
		"book": journal()
		"settings":
			panel("航行设置     /     F11  全屏")
			label(320,241,"自动收竿辅助夺取，跳过金区奖励  ·  点击调节",9,ICE,true)
			label(320,286,display_note if display_note else "实际窗口    %d × %d"%[get_window().size.x,get_window().size.y],10,RED if display_note else ICE,true)
			for j in config.size():
				var k=config.keys()[j]
				button(107+j%2*220,82+int(j/2)*40,205,["总音量","音乐","音效","海浪","震动","闪光","自动收竿"][j]+"     "+(("开" if config[k] else "关") if j==6 else str(config[k])+"%"),"opt"+str(j),28)
			button(327,202,205,"全屏   "+("开" if get_window().mode in [Window.MODE_FULLSCREEN,Window.MODE_EXCLUSIVE_FULLSCREEN] else "关"),"full",28)
			button(107,246,205,"1280 × 720","720",24,not fullscreen and resolution==720)
			button(327,246,205,"1920 × 1080","1080",24,not fullscreen and resolution==1080)
			back()
		"stats":
			panel("船况    /    C 返回")
			var data=[["出钩伤害", "%.1f"%power()],["回钩伤害",str(back_power())],["抛钩频率","每秒%.2f次"%speed()],["船速",str(ship_speed())],["出钩暴击","%d%%"%roundi(100*critical())],["回程暴击","%d%%"%roundi(100*critical(true))],["射程",str(reach_px())],["回钩速度",str(roundi(tune["in"]*(1+.4*has(3)+.3*has(38))))]]
			for j in data.size():
				var x=94+j%2*233
				var y=92+j/2*30
				label(x,y,data[j][0],12,PAPER)
				label(x+108,y,data[j][1],12,ICE)
			fit_label(320,213,delta_text if delta_text else "这里不含吃鱼和针对特定敌人的伤害加成",465,BRASS,true)
			fit_label(320,239,"空格  "+PAWS[paw_id]+"   "+PAW_HELP[paw_id]+"    本海域还可卖%d条鱼"%maxi(0,tune["sales"]-sold),475,ICE,true)
			label(320,263,"Shift  "+technique(lure())+"   "+tether_tip(),11,SUN,true)
			label(320,280,synergy(lure()),10,PAPER,true)
			back()
		"map": chart()
		"debug": debug_ui()
		"reward": goods()
		"pledge":
			panel("鲸落契约   /   仅可选择一次")
			var id=room.goods[contract]
			merch(Vector2(320,100),id,2)
			label(320,150,grade(id)+"   ·   "+ITEMS[id][2],14,MILK,true)
			label(320,180,"本局潮能上限 −%d 格，跨海域保留，重开恢复"%tune["pledge"] if contract==0 else "失去2点生命和全部猫爪充能，充满从%d战增至%d战"%[paw_limit(),paw_limit()+tune["debt"]],12,SUN,true)
			label(320,204,"超出上限的潮能会流失，钓月要%d格潮能"%tune["moon"] if contract==0 else "每清完一间战斗房充一格，本局一直有效",11,RED,true)
			button(155,244,150,"签下鲸契","sign",30)
			button(335,244,150,"放弃交易","back",30)
			if fish_mark(equipped)>0:
				button(165,286,310,"改献 "+fish_name(equipped)+"   失去活饵，免除代价","gift",25)
			else: label(320,302,"挂上带印记的鱼，可用活饵抵契",11,ICE,true)
		"event":
			panel(EVENTS[room.event])
			label(320,133,["赠你一瓶修补剂，再修复两点船体","献出一点生命，换取一件随机装备","投入 3 枚金币，将潮能补满"][room.event],13,MILK,true)
			button(211,185,218,"接受","accept",30)
			button(211,231,218,"离开","back")
		"win","dead":
			panel(ending if mode=="win" else "小船被拖回码头")
			label(320,80,"取潮 %d   ·   深钓 %d   ·   洄游相助 %d   ·   "%[shoals_found,deep_count,assists]+("最后一击   "+cause if mode=="dead" else weather_name()),11,ICE,true)
			var rows=[CREW[captain]+" · "+VOYAGES[charter]+("  航印已录   " if mode=="win" and not debug_run else "   ")+SEAS[zone]+"   %02d:%02d    "%[int(time/60),int(time)%60]+cause,"击败 %d     首领 %d     夺取 %d     最高单击 %d"%[killed,bosses,stolen,peak],"本局核心  %d   /   强化  %d   /   反钓  %d"%[cores.size(),ranks.values().reduce(func(a,b):return a+b,0),counter_hits],"布线命中 %d   深钓 %d   新发现 %d"%[net_hits,deep_count,fresh.size()]+("    试验航行不计进度" if debug_run else "")]
			for j in 4: label(320,106+j*32,rows[j],13,ICE if j==3 else MILK,true)
			for j in opened.size(): label(202+236*(j%2),207+int(j/2)*12,"解锁   "+GIFTS[FLAGS.find(opened[j])],10,SUN,true)
			for j in 4: button(78+122*j,268,116,["新航次","同局重试","返回码头","主菜单"][j],["start","retry","dock","title"][j],32,j==0)

func poly_arrow(q,a):
	at(q,1,a.angle())
	poly([7,0,-4,-6,-1,0,-4,6],RED)
	reset()
func mini_chart():
	var lo=MAP[index]
	var hi=lo
	for j in MAP.size():
		if known(j):
			lo=lo.min(MAP[j])
			hi=hi.max(MAP[j])
	var scale_px=minf(13,minf(104/(hi.x-lo.x+1),68/(hi.y-lo.y+1)))
	var mid=Vector2(573,75)
	if p.x>497 and p.y<131: mid.y=267
	var origin=mid-(lo+hi)*.5*scale_px
	var area=(hi-lo+Vector2.ONE)*scale_px+Vector2(12,12)
	plate(mid.x-area.x/2,mid.y-area.y/2,area.x,area.y,Color("0b1935d6"))
	for j in MAP.size():
		if not known(j): continue
		var q=(origin+MAP[j]*scale_px).round()
		for n in LINKS[j]:
			if j<n and known(n): line(q,origin+MAP[n]*scale_px,Color("769599"),2)
	for j in MAP.size():
		if not known(j): continue
		var q=(origin+MAP[j]*scale_px).round()
		var r=floor(scale_px*.33)
		box(q.x-r,q.y-r,r*2,r*2,SUN if j==index else (Color("426076") if rooms[j].visited else Color("798695")))
		if rooms[j].visited and rooms[j].spots: box(q.x-r,q.y-r,3,3,ICE)
		if j==index: box(q.x-1,q.y-1,3,3,NIGHT)
		elif rooms[j].kind!="海战" or rooms[j].w==9: glyph(j,q,scale_px/24.0)
const SCENE_LINES=["潮水退了，船却一艘也没有回来。","一千盏灯在等一声迟到的钟响。","帆布下埋着风，水流会将你推离航道。","镜中的船，先一步驶进了黑夜。","听见回音，就别往涡心靠了。","再往前，海面上就没有明天了。"]
const WORDS=["你的船小，刚好补我屋顶的洞。","别熄灯。水下还有人没回家。","听，风在我的牙缝里唱歌。","镜里那艘船，谁在掌舵？","海底没有出口。倒着走，试试看。","你把我的风、我的月亮，都还回来。"]
const READS=["横移避冲撞，夺走钳子封住重砸","穿过电场缺口，夺走电囊阻止雷击","侧闪咬合，夺牙截断冲刺","留意倒影的飞刺，夺走墨囊","绕开吸流，反钓成簇落雷","雷、涡、巨浪，夺一招封一招"]
func cinematic():
	var t=(1.75 if intro_boss else 1.05)-intro
	var u=clampf(minf(t*4,intro*4),0,1)
	var y=round(63*u)
	box(0,0,640,360,Color(.03,.07,.17,.23*u))
	box(0,0,640,y,NIGHT)
	box(0,360-y,640,y,NIGHT)
	if u<.25 and not intro_boss: return
	var drift=round(28*(1-u))
	var x=224-drift if intro_boss else 320
	if intro_boss and enemies:
		var foe=enemies[0]
		var q=foe.p
		foe.p=Vector2(464,177)+Vector2(170*pow(maxf(0,1-t/.68),2),sin(t*3)*3).lerp(q-Vector2(464,177),clampf(1-intro/.42,0,1))
		beast(foe)
		foe.p=q
	if u<.25: return
	plate(x-150,125,300,103,Color("101d32ef"))
	for k in [-1,1]: sparkle(Vector2(x+126*k,144),4,SUN)
	label(x,148,("守门者" if intro_boss else "航路")+"    /    0%d"%(zone+1),10,ICE,true)
	label(x,181,MOB[LORDS[zone]] if intro_boss else SEAS[zone],23,PAPER,true)
	label(x,210,("偷走我的雷，还想带走黑夜？" if sky&1 and zone==5 else "你身后的影子，已经学会握钩。" if companion and zone==3 else WORDS[zone]) if intro_boss else SCENE_LINES[zone],11,SUN,true)
	if intro_boss and sky&1 and zone in [1,4,5]: label(320,333,"雷声消失了。",11,ICE,true)
	label(578,35,"空格  跳过",10,BRASS,true)
func surface_prize():
	var u=1-clampf(catch_flash/1.75,0,1)
	var q=Vector2(320,138-23*sin(PI*minf(1,u*3)))
	var accent=[ICE,LILAC,ICE,SUN][held_sign]
	for j in 14:
		var ray=Vector2.from_angle(j*TAU/14+u*.55)
		var a=q+ray*(18+minf(1,u*4)*25)
		if u<.52: line(a,a+ray*(1-u*1.85)*12,Color(accent,1-u),2)
	plate(193,166,254,72,Color("0c1c30ed"))
	box(206,166,228,2,accent)
	minnow(q,held_prize,true)
	label(320,188,SIGNS[held_sign]+FISH[held_prize],15,accent,true)
	fit_label(320,207,LURES[held_prize],245,PAPER,true)
	fit_label(320,226,technique(held_prize)+"  ·  "+NET_TIP[held_prize],245,SUN,true)
