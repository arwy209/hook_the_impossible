extends "foes.gd"
var LINKS=[]
var MAP=[]
var stalls=[]
var contract=-1
var door_delay=0.0
const WIND=[Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]
# 随机生长海域，首领和暗湾均只通过月影水道进入。
var double_tide=false
const REEF_MAP="双环潮道"
func archipelago():
	if double_tide and available("market") and zone==0:
		discover(REEF_MAP)
		MAP=[]
		LINKS=[]
		var flip=Vector2(1 if rng.randi()%2 else -1,1 if rng.randi()%2 else -1)
		for pos in [[3,-1],[0,0],[0,-1],[1,-1],[1,0],[1,1],[0,1],[2,0],[2,1],[2,-1],[3,0],[4,0],[3,1]]:
			MAP.append(Vector2(pos[0],pos[1])*flip)
			LINKS.append([])
		for pair in [[1,4],[4,7],[7,10],[10,11],[10,12],[1,2],[2,3],[3,9],[9,7],[9,0],[1,6],[6,5],[5,8],[8,7]]:
			connect_rooms(pair[0],pair[1])
		return
	MAP=[]
	LINKS=[]
	for j in 13:
		MAP.append(Vector2.INF)
		LINKS.append([])
	MAP[1]=Vector2.ZERO
	var built=[1]
	for id in [4,7,10,11,12,2,5,3,6,8,9,0]:
		var options=[]
		for parent in built:
			if parent in [11,12] or (id in [4,7,10,11,12] and parent!={4:1,7:4,10:7,11:10,12:10}[id]): continue
			if id==0 and parent==1: continue
			for d in WIND:
				var x=MAP[parent]+d
				if x in MAP: continue
				if id in [4,7,10] and x.length_squared()<=MAP[parent].length_squared(): continue
				options.append([parent,x])
		if not options:
			archipelago()
			return
		var pick=options[rng.randi_range(0,options.size()-1)]
		MAP[id]=pick[1]
		connect_rooms(id,pick[0])
		built.append(id)
	# 部分相邻舱格打通回环
	for i in range(1,10):
		for j in range(i+1,10):
			if MAP[i].distance_to(MAP[j])==1 and j not in LINKS[i] and rng.randf()<tune["loop"]: connect_rooms(i,j)
func connect_rooms(i,j):
	LINKS[i].append(j)
	LINKS[j].append(i)
func gate(d):
	return Vector2(320,176)+d*Vector2(296,128)
func accessible(j):
	return j!=12 or wake_zone==zone or sky or dark or 7 in cores or 8 in cores or rooms[12].visited
func known(j):
	if not accessible(j): return false
	if rooms[j].visited: return true
	for n in LINKS[j]:
		if rooms[n].visited and rooms[n].clear: return true
	return false
func passage(dir):
	if not room.clear or target or door_delay>0: return false
	for j in LINKS[index]:
		var d=MAP[j]-MAP[index]
		if accessible(j) and dir.dot(d)>.5 and p.distance_to(gate(d))<29 and (p-gate(d)).dot(d)>-9:
			enter(j,gate(-d)+d*39,true)
			play("foam")
			return true
	return false
const SEAS=["珊瑚浅湾","暮灯浮汊","裂帆沙洲","蓝墨剧场","无底回廊","风暴沉船海"]
const EVENTS=["灯塔医师","海妖的交易","许愿井"]
var rooms=[]
var room={}
var waves=0
var next_wave=0.0
var run_seed=0
var winning_lure=-1
var profile={"finales":[],"recipes":[],"crossings":[],"marks":[],"version":2,"flags":[],"seen":[],"runs":0,"best":0,"tutorial":false,"wins":0}
var file="user://voyage.cfg"
var fresh=[]

var start_item=-1
var resolution=720
var fullscreen=false
var save_ok=true
func save_game():
	if lab!=null: return
	var f=ConfigFile.new()
	f.set_value("sea","profile",profile)
	f.set_value("sea","settings",config)
	f.set_value("sea","resolution",resolution)
	f.set_value("sea","fullscreen",fullscreen)
	save_ok=f.save(file)==OK
func read_game():
	var f=ConfigFile.new()
	if f.load(file)!=OK: return
	var data=f.get_value("sea","profile",{})
	if typeof(data)==TYPE_DICTIONARY and data.get("version") in [1,2]:
		for k in profile:
			if typeof(data.get(k))==typeof(profile[k]): profile[k]=data[k]
		for old in ["沉船寄居蟹","风暴之主"]:
			if old in profile.seen:
				profile.seen.erase(old)
				var title=MOB[11 if old=="沉船寄居蟹" else 12]
				if title not in profile.seen: profile.seen.append(title)
		if data.version==1:
			if CORE.any(func(n):return n in profile.seen) or MOB[10] in profile.seen or MOB[4] in profile.seen or ITEMS[8][1] in profile.seen: profile.flags.append("ink")
			if profile.wins or MOB[12] in profile.seen or MOB[10] in profile.seen or CORE[9] in profile.seen or ITEMS[12][1] in profile.seen: profile.flags.append("deep")
			if profile.wins or data.get("gear",false) or ITEMS[1][1] in profile.seen: profile.flags.append("crown")
		profile.version=2
	resolution=1080 if f.get_value("sea","resolution",720)==1080 else 720
	fullscreen=f.get_value("sea","fullscreen",false)==true
	var opts=f.get_value("sea","settings",{})
	if typeof(opts)==TYPE_DICTIONARY:
		for k in config:
			if typeof(opts.get(k))==TYPE_INT: config[k]=clampi(opts[k],0,100)
	config["自动收竿"]=int(config["自动收竿"]>0)
func discover(s):
	if debug_run: return
	if s not in profile.seen: profile.seen.append(s); fresh.append(s)
func begin(sd=0):
	if lab!=null: lab.clear_events()
	diving=false
	marks_on_fish=[]
	return_fish=-1
	released_at=-1
	rescue_used=false
	deep_count=0
	assists=0
	last_hit={}
	flotsam=[]
	find_count=0
	wake_zone=-1
	catch_flash=0
	held_prize=-1
	net_used=0
	net_hits=0
	shoals_found=0
	memory_fish=-1
	echo_won=false
	echo_item=-1
	dock_find=-1
	serial=0
	rig=false
	run_seed=sd if sd else randi()
	rng.seed=run_seed
	migration=posmod(run_seed,8)
	strain=posmod(run_seed*37+17,64)
	delta_text=""
	hp=6
	gold=tune["cash"]
	energy=tune["start"]*50
	cat=0
	winning_lure=-1
	paw_debt=0
	paw_id=0
	feast=0
	sky=0
	abyss_run=false
	ending="归港"
	counter=0
	counter_hits=0
	paw_time=0
	med=0
	debug_run=lab!=null
	opened=[]
	basket=[]
	equipped=-1
	noisy=false
	bonus_casts=0
	if not charter_open(charter): charter=0
	if profile.wins==0: conditions=0
	companion=false
	eddies=0
	damage_log=[]
	selected_fish=0
	time=0
	killed=0
	stolen=0
	bosses=0
	peak=0
	shots=0
	cause=""
	god=false
	dark=false
	key=false
	shield=0
	bag=[]
	cores=[]
	ranks={}
	pledged=0
	fresh=[]
	outfit()
	energy=mini(energy,cap())
	region(0)
	profile.tutorial=true
const BIOMES=["碎壳滩","灯火汊","猎潮沟"]
# Each current carries one species of each pair into the normal encounters.
# An absent species' organ can still be taken from a guardian or whale.
var migration=0
const FAMILIES=[[3,6],[4,5],[7,1]]
func migrant(id,flip=0):
	for j in FAMILIES.size():
		var family=FAMILIES[j]
		if id in family:
			var pick=family[((migration^flip)>>j)&1]
			if not available(mob_flag(pick)): return family[1]
			return pick
	return id
func current_school():
	return " · ".join(FAMILIES.map(func(pair):return MOB[migrant(pair[0])]))
const SCHOOLS=[[0,3,7,1],[1,2,5,4],[0,6,5,3]]
var biome=0
func region(z):
	zone=z
	rescue_used=false
	sold=0
	key=false
	fishing_rights=tune["rights"]
	intro=0
	biome=[posmod(run_seed,3),1,2,1,0,2][zone]
	barbs=available("market")
	discover(SEAS[z])
	archipelago()
	rooms=[]
	var kinds=["鲸契","海战","宝藏","精英","海战","商店","奇遇","海战","精英","渔场","海战","首领","秘境"]
	for j in [2,5,8]:
		if rng.randf()<tune["swap"]:
			var tmp=kinds[j]
			kinds[j]=kinds[j+1]
			kinds[j+1]=tmp
	for i in kinds.size():
		var w=-1
		if i==4: w=7 if zone in [0,3] else 8
		if i==7 and sky&1 and zone>=2: w=7
		elif i==7 and zone in [0,2,4]: w=8 if not zone else 7
		if zone in [1,3,5] and i==10 and not sky&2: w=9
		if sky&1 and w==8: w=7
		rooms.append({kind=kinds[i],clear=false,used=false,visited=false,goods=[],roll=tune["roll"],layout=rng.randi_range(0,3),event=rng.randi_range(0,2),water=[],stars=[],spots=[],drops=[],w=w})
	enter(1,Vector2(117,180),true)
	start_scene(false)
func source_pool(kind):
	if kind in pool_override: return pool_override[kind]
	match kind:
		"商店": return [2,3,6,7,11,13,14,15,18,20,22,25,30]+range(32,44)
		"首领": return [1,8,12,16,17,19,24,29,31,49,53,54]
		"鲸契": return range(56,62)
		"奇遇": return [5,9,17,21,23,30,46,48,50,55]
		_: return [0,4,5,9,10,19,21,23,29,31,36,37,44,45,46,47,48,50,51,52,55]
func offer(n,exclude=[]):
	var pool=[]
	var chosen=[]
	for i in source_pool(room.kind):
		if i in exclude: continue
		if not available(item_flag(i)): continue
		if i in bag: continue
		if i==10 and not (0 in cores or 8 in cores): continue
		if i==12 and not (7 in cores or 8 in cores): continue
		if GRADES[i]==4 and zone<2: continue
		for j in weights[GRADES[i]]*(1+has(13) if GRADES[i]>=3 else 1): pool.append(i)
	while pool and chosen.size()<n:
		var pick=pool[rng.randi_range(0,pool.size()-1)]
		if chosen.is_empty() and lure()>=0 and room.kind=="宝藏" and rng.randf()<tune["matchrate"]:
			var fits=pool.filter(func(id):return id in KITS[lure()])
			if fits: pick=fits[rng.randi_range(0,fits.size()-1)]
		chosen.append(pick)
		pool=pool.filter(func(v):return v!=pick)
	return chosen
func enter(i,landing=Vector2(117,180),fish_first=false):
	diving=false
	bite_hold=false
	insured=false
	reset_tether()
	angling=false
	catch_flash=0
	intro=0
	inlet=false
	paw_bonus=false
	eclipse_clock=4.5
	strikes=[]
	scar=0
	shoal=[]
	catch_id=-1
	haul=0
	stalls=[]
	contract=-1
	door_delay=.38
	index=i
	room=rooms[i]
	p=landing
	vel=Vector2.ZERO
	age=0
	swell=3.8
	bonus=0
	next_wave=0
	ttl=0
	inv=1.1
	cd=0
	tug=0
	dragged={}
	damage_time=0
	impact_trace=[]
	gain_time=0
	stolen_time=0
	recoil=0
	generate_reefs(run_seed+zone*173+i*7919,(tune["bossrock"] if i==11 else (tune["rocks"]+room.layout%2)) if room.kind in ["海战","精英","首领"] and (i!=1 or zone>0) else 0)
	reefs=reefs.filter(func(r):
		for d in WIND:
			if r.p.distance_to(gate(d)+d*-38)<r.r+45: return false
		return true)
	shake=0
	freeze=0
	mode="play"
	target={}
	hooks=[]
	enemies=[]
	hazards=[]
	effects=[]
	drops=room.drops
	wonders=room.water
	waves=0
	if room.visited and room.clear:
		if room.kind=="商店":
			for u in room.goods.size():
				if room.goods[u] in bag: room.goods[u]=-99
		arrange()
		return
	room.visited=true
	if room.w>=0 and wonders.is_empty() and not room.get("placed",false): wonders.append({core=room.w,p=Vector2(378,168),t=3.0})
	room.placed=true
	match room.kind:
		"海战","精英","首领":
			waves=0 if i==11 or i==1 and zone==0 else (extra_waves[zone])
			if fish_first and i==1 and not zone:
				inlet=true
				prepare_fish()
			else: wave()
		_:
			room.clear=true
			if room.kind=="商店":
				room.goods=offer(3)
				room.skill=1+posmod(run_seed+zone*3,5)
				if room.skill==paw_id: room.skill=1+room.skill%5
			if room.kind=="宝藏":
				if zone in [0,1,3,5]: drops.append({p=CENTER,box=true})
				else: add_spot(CENTER,season_fish())
			if room.kind=="秘境":
				var drifted=flotsam.filter(func(v):return v not in bag)
				if companion and not echo_won and zone>=1 and drifted:
					room.reflection=drifted[0]
					room.surveyed=true
					add_spot(Vector2(294,178),7,true)
					room.spots.back().mirror=true
				elif drifted:
					room.salvage=drifted
					drops.append({p=CENTER,box=true})
				if sky and not abyss_run: drops.append({p=Vector2(475,172),gate=true})
				else: drops.append({p=CENTER,coin=true})
			if room.kind=="渔场": lagoon()
			if room.kind=="奇遇": drops.append({p=CENTER,event=true})
	arrange()
	if room.clear: expose()
	if room.kind=="商店" and basket and not sold: say("B 卖鱼 · 限 %d 尾"%tune["sales"],1.7)
	if room.kind=="奇遇": say(EVENTS[room.event]+" · E 查看，驶出海峡离开",5)
	
func wave():
	if index==11:
		spawn(LORDS[zone],Vector2(451,168))
		start_scene(true)
		if abyss_run: enemies[0].open=tune["portal"]
	elif index==1 and zone==0:
		var first=spawn(2,Vector2(273,180))
		first.t=1.15
		if noisy: spawn(1,Vector2(474,125))
		elif rig: spawn(1,Vector2(350,119))
		reefs=[{p=Vector2(193,126),r=23,kind=0},{p=Vector2(362,236),r=24,kind=1}]
		say("礁石能挡电波，绷紧三条线能拦鱼刺" if rig else "躲到礁石后挡电波，横移收线反击",1.8)
	else:
		if room.kind=="精英" and waves==extra_waves[zone]:
			var chief=[9,8,10][biome]
			if chief==10 and migrant(4)!=4: chief=8
			if chief==9 and migrant(3)!=3: chief=8
			if chief==10 and not (available("deep") and available("ink")): chief=9
			spawn(chief,Vector2(440,172))
			if charter==1: spawn(8 if chief!=8 else 9,Vector2(199,111))
		for j in tune["count"]+int(zone>=1)+int(index>6)+int(zone>=4):
			var x=Vector2(320,176)+Vector2.from_angle(j*2.27+time)*119
			match room.layout:
				1: x=Vector2(490,65+52*j)
				2: x=Vector2(140+j*86,72+204*(j%2))
				3: x=Vector2(90+450*(j%2),80+48*j)
			if p.distance_to(x)<100: x=CENTER*2-x
			x=bounds(x)
			var id=SCHOOLS[biome][rng.randi_range(0,3)]
			if zone and j==0: id=[0,5,6,4,7,2][zone]
			id=migrant(id)
			var species=-1
			if j==0 or j==2 and zone>=1 or j==4 and zone>=4:
				species=variant(zone) if j==0 else variant(zone)^1
				id=[0,1,2,3,6,6,4,3,1,5,5,2][species]
			if not available(mob_flag(id)): id=0; species=-1
			var foe=spawn(id,x)
			if species>=0:
				foe.species=species
				foe.h=roundi(foe.h*(1+.07*zone))
				foe.t+=.38*j
			foe.t+=.33*j
			foe.h=roundi(foe.h*(zone_hp[zone]+index*tune["slope"]))
			foe.max_hp=foe.h
func cleared():
	if room.clear: return
	shoal=[]
	catch_id=-1
	if waves>0:
		if next_wave==0:
			next_wave=time+tune["pause"]
			say("下一波正在靠近 · 剩余 %d 波"%waves,.7)
		if time<next_wave: return
		next_wave=0
		waves-=1
		wave()
		return
	room.clear=true
	if lab: lab.trigger(4)
	expose()
	if index==11 and zone in [0,5]: unlock("crown" if zone else "deep")
	hazards.clear()
	cat=mini(paw_limit(),cat+1)
	if cat==paw_limit(): play("ready")
	var elite=room.kind=="精英"
	var before=energy
	energy=mini(cap(),energy+charge_gain(room.kind))
	gain_time=3.4
	gain_text="清场 +%d 格  ·  %d/%d"%[cells(energy-before),cells(energy),cells(cap())]
	var coins=room.get("bounty",0) if room.has("bounty") else tune["kingcoin"] if index==11 else (tune["elitecoin"] if elite else tune["coin"] if index in [4,10] else 0)
	if charter==2 and room.kind=="海战": coins=0
	for j in coins: drops.append({p=bounds(p+Vector2.from_angle(j*2.4)*rng.randf_range(10,61)),coin=true})
	if (has(18) and rng.randf()<.18) or index==11: hp=mini(6,hp+1)
	if rng.randf()<tune["med"]: med=1
	if index==11 and zone==4: drops.append({p=Vector2(292,205),box=true})
	if room.has("duel"):
		echo_won=true
		if echo_item>=0 and echo_item not in bag:
			bag.append(echo_item)
			flotsam.erase(echo_item)
			discover(ITEMS[echo_item][1])
			say("失物归船   "+ITEMS[echo_item][1],3)
		play("rare")
	elif room.w==9 and wonders:
		room.stars=[Vector2(205,97),Vector2(469,259)]
		say("驶过两枚星点，再用六格潮能拉起月影",6)
	elif room.get("taken",false) and room.spots: say("守兽失能 · 鱼群回来了，点水纹下钩",2.4)
	elif index==11: say("守门者沉入海底   ·   E 清点战利品并继续",1.8)
	elif index==1 and zone==0: say("驶向两座浮标之间",1.3)
	play("clear")
func collect(dt):
	for o in drops.duplicate():
		if o.has("coin"):
			if o.p.distance_to(p)<85: o.p=o.p.move_toward(p,225*dt)
			if o.p.distance_to(p)<11: drops.erase(o); gold+=1; play("coin")
	for x in room.stars.duplicate():
		if x.distance_to(p)<20:
			room.stars.erase(x)
			play("ready")
			if not room.stars: key=true; say("月影已解封")
func interact():
	if diving: return
	if bite_hold:
		var f=shoal[catch_id]
		bite_hold=false
		angling=false
		catch_id=-1
		haul=0
		if inlet: shoal.erase(f)
		else:
			room.spots.erase(f)
			shoal=[]
		play("return")
		say("松线了   这一处水纹已散",1)
		return
	if inlet:
		if catch_id<0: leave_cove()
		return
	if shoal:
		if not room.clear: skip_cast()
		else: shoal[0].p=shoal[0].home; shoal=[]; catch_id=-1
		return
	if not room.clear: say("清场后潮门开启",1); return
	if target: cancel()
	if room.kind in ["商店","鲸契"]:
		trade()
		return
	for o in drops.duplicate():
		if o.has("coin"):
			gold+=1
			drops.erase(o)
	if index==12 and room.get("shortcut",false) and drops.is_empty():
		enter(11,Vector2(260,180))
		return
	if index==11 and drops.is_empty():
		if zone==5: finish(true)
		else: region(zone+1)
		return
	for o in drops.duplicate():
		if o.has("gate"):
			if drops.any(func(h):return h.has("box")): continue
			drops.erase(o)
			abyss_run=true
			play("horn")
			room.shortcut=true
			say("暗道已开 · E 潜入守门者背后")
			return
		if o.has("box"):
			drops.erase(o)
			gold+=1 if room.kind=="秘境" else 0
			if room.has("salvage"):
				room.goods=room.salvage.filter(func(v):return v not in bag).slice(0,3)
				for old in room.goods: flotsam.erase(old)
				if room.goods: find_count+=1
				else: gold+=2; say("沉箱里只剩两枚金币")
			else: room.goods=offer(3)
			play("chest")
			if room.goods: mode="reward"
			return
		if o.has("event"): mode="event"; return
	say("驶向海面边缘的双浮标，穿过潮门")
func buy(i,price):
	if gold<price: say("金币不足"); return
	if (i==-1 or i==-2) and hp>=6 or i==-3 and energy>=cap(): say("已经满了"); return
	if i>=0 and (i not in room.goods or i in bag): return
	var old_stats=stamp_stats()
	var replacements=[]
	if i==-4:
		replacements=offer(3,room.goods)
		if not replacements: say("无新货 · 未扣金"); return
	if i==-5 and room.get("skill",-1)<=0: return
	gold-=price
	play("buy")
	match i:
		-1,-2: hp=mini(6,hp-i)
		-3: energy=mini(cap(),energy+100)
		-4: room.goods=replacements; room.roll+=tune["step"]
		-5: paw_id=room.skill; room.skill=-1; cat=0; discover("猫爪·"+PAWS[paw_id])
		_:
			bag.append(i)
			if room.kind=="商店": room.goods[room.goods.find(i)]=-99
			else: room.goods.erase(i)
			discover(ITEMS[i][1])
			if ITEMS[i][3]>=20: play("rare")
			changes(old_stats)
			if mode=="reward":
				if room.kind=="宝藏":
					for lost in room.goods:
						if lost>=0 and lost not in bag and lost not in flotsam: flotsam.append(lost)
				mode="play"
				say(ITEMS[i][1]+"   "+(delta_text if delta_text else ITEMS[i][2]))
func finish(win):
	mode="win" if win else "dead"
	if debug_run: return
	if win:
		ending="倒影替我靠岸" if abyss_run and sky==7 else ("永夜灯港" if sky&2 else ("无雷的清晨" if sky&1 else ("双船归港" if sky&4 else "归港")))
		if find_count>=2 and assists and not (abyss_run and sky==7): ending="洄游者的灯火"
		if echo_won: ending="两艘船的清晨"
		if ending not in profile.finales: profile.finales.append(ending)
	profile.runs+=1
	profile.wins+=int(win)
	if win and winning_lure>=0 and winning_lure not in profile.recipes:
		profile.recipes.append(winning_lure)
	if win and conditions and seal()*8+conditions not in profile.crossings:
		profile.crossings.append(seal()*8+conditions)
	if win and seal() not in profile.marks:
		profile.marks.append(seal())
		unlock(["milk","brass","night"][captain])
	profile.best=maxi(profile.best,killed)
	save_game()
	play("win" if win else "fail")
func tick(dt,dir,mouse,fire):
	time+=dt
	tension_tick(dt)
	catch_flash-=dt
	paw_time-=dt
	hit_pause-=dt
	swell-=dt
	if not room.clear and not inlet and enemies and index!=11 and swell<=0:
		swell=[8,7,7,8,9,6][zone]
		if zone==1 and not sky&1: field(bounds(p+Vector2(30,0)),"storm",34,1.5)
		if zone==3 and not companion: squid(CENTER*2-p,p,30)
		if zone==4 and not sky&2: field(CENTER,"whirl",108,3.5)
		if zone==5 and not sky&1: field(p,"storm",36,1.24)
	age+=dt
	door_delay-=dt
	inv-=dt
	cd-=dt
	shield-=dt
	aim=p.direction_to(mouse)
	if aim==Vector2.ZERO: aim=Vector2.RIGHT
	vel=vel.move_toward(dir*ship_speed()*kelp(p),dt*(tune["brake"] if dir==Vector2.ZERO or dir.dot(vel)<0 else tune["accel"]))
	var current=Vector2(current_force()+(35*sin(age*1.3) if zone==2 else 0.0),0) if not inlet and enemies else Vector2.ZERO
	p=slide_reef(p+(vel+current)*dt,9)
	recoil-=dt
	damage_time-=dt
	stolen_time-=dt
	gain_time-=dt
	scar-=dt
	if friend_ready() and enemies and hp<=3 and age>1.2:
		var guest=return_fish
		memory_fish=guest
		return_fish=-1
		rescue_used=true
		assists+=1
		wake_zone=zone
		hp=mini(6,hp+1)
		inv=maxf(inv,1.55)
		fx(p+Vector2(80,-45),"catch",guest,.9)
		hazards=hazards.filter(func(h):return h.k!="shot")
		play("catch")
		say(FISH[guest]+" 游回来了   +1 血",1.6)
	if room.clear:
		expose()
		if catch_id<0:
			for f in room.spots:
				if f.loot==7 and not f.has("mirror"):
					f.p=Vector2(p.x+sin(time*2)*3,p.y+39 if p.y<265 else p.y-39)
					f.home=f.p
	if inlet:
		if catch_id<0 and p.x>575 and absf(p.y-180)<51:
			leave_cove()
			return
		if shoal: drift(dt)
		elif fire: cast(aim)
		move_hooks(dt)
		return
	if catch_id<0 and passage(dir): return
	if charter==3 and not room.clear and enemies:
		eclipse_clock-=dt
		if eclipse_clock<=0:
			eclipse_clock=4.5
			field(p,"storm",36,1.12)
	if shoal:
		drift(dt)
		return
	if fire and not stalls: cast(cast_aim(aim,mouse))
	fishing(dt)
	if mode!="play": return
	
	for i in cores: discover(CORE[i])
	foes(dt)
	if mode!="play": return
	if not enemies and not room.clear: cleared()
	if index==1 and not zone and enemies and enemies[0].i==2 and enemies[0].open>0 and enemies[0].lost<0 and not target and energy>=cost(0,enemies[0])*100 and p.distance_to(enemies[0].p)<=tune["dist"]:
		say("金钩已亮 · 瞄准电鳗按住右键，提示后松开  %d → %d 格"%[cells(energy),cells(energy)-roundi(2*cost(0,enemies[0]))],.2)
	collect(dt)
func cast_aim(direction,cursor):
	if not aim_help or not enemies: return direction
	var best=INF
	var point=cursor
	for mob in enemies:
		var d=cursor.distance_to(mob.p)+p.distance_to(mob.p)*.36
		if d<best:
			best=d
			point=mob.p
	return p.direction_to(point) if point!=p else direction
func cat_skill():
	if cat<paw_limit(): say("%s · 还需 %d 战 · %s"%[PAWS[paw_id],paw_limit()-cat,PAW_HELP[paw_id]]); return
	inv=2.2 if paw_id==0 else .52
	paw_time=inv
	match paw_id:
		1:
			var old=p
			for j in 18: p=slide_reef(p+aim*8,9)
			for foe in enemies.duplicate():
				if near(foe.p,p,old)<foe.r+18: hit(foe,55)
		2:
			for foe in enemies: foe.stun=tune["freeze"]
		3:
			hazards=hazards.filter(func(b):return b.k!="shot")
			blast(p,710,tune["zap"],"bolt")
		4: hp=mini(6,hp+1); counter=mini(2,counter+1)
		5: field(p,"pull",180,3); eddies+=3; bonus_casts+=3
	cat=0
	play("cat")
	if lab: lab.trigger(10)
	for o in drops: o.p=p
	fx(p,"star",75,.7)
func arrange():
	stalls=[]
	if room.kind=="商店":
		for j in room.goods.size():
			var id=room.goods[j]
			if id>=0: stalls.append({id=id,p=Vector2(196+124*j,140),price=sticker(id),desc=grade(id)+"  "+ITEMS[id][2]})
		for j in 4:
			stalls.append({id=-1-j,p=Vector2(158+108*j,234),price=[tune["heal"],tune["heal2"],tune["pot"],room.roll][j],desc=["船板 · 恢复 1 血","修船包 · 恢复 2 血","潮瓶 · 潮能 +2 格","摇铃 · 更换三件商品"][j]})
		if room.get("skill",-1)>0:
			var skill=room.skill
			stalls.append({id=-5,p=Vector2(542,140),price=tune["pawprice"],desc="替换猫爪 · "+PAWS[skill]+" "+PAW_HELP[skill]})
	if room.kind=="鲸契" and not room.used:
		if not room.goods:
			var relics=source_pool("鲸契").filter(func(v):return v not in bag)
			for j in mini(2,relics.size()):
				var id=relics[posmod(run_seed+zone+j,relics.size())]
				room.goods.append(id)
				relics.erase(id)
		for j in room.goods.size():
			var id=room.goods[j]
			stalls.append({id=id,p=Vector2(231+178*j,192),price=0,desc=grade(id)+" · "+ITEMS[id][2]})
func nearby():
	for a in stalls:
		if p.distance_to(a.p)<49: return a
	return {}
func trade():
	var a=nearby()
	if not a: say("靠近浮台查看物品，按 E 交易"); return
	if room.kind=="商店":
		var before=gold
		buy(a.id,a.price)
		if before>gold: say((delta_text if a.id>=0 and delta_text else a.desc)+"  −%d 金"%a.price,1.3)
		arrange()
	else:
		contract=room.goods.find(a.id)
		mode="pledge"
func sign_contract(offering=false):
	if mode!="pledge" or room.used or contract<0: return
	var id=room.goods[contract]
	if id in bag: return
	if offering:
		if fish_mark(equipped)<=0: return
		remove_slot(equipped)
		selected_fish=0
		complete_deal(id,true)
		return
	if contract==0 and cap()-tune["pledge"]*50<100: say("至少保留两格潮能"); return
	if contract==1 and hp<=2: say("至少保留一滴血"); return
	if contract==1 and paw_debt>=4: say("猫爪契约已达上限"); return
	complete_deal(id)
func complete_deal(id,offering=false):
	if offering: play("rare")
	elif contract==0:
		pledged+=tune["pledge"]*50
		energy=mini(cap(),energy)
	else:
		hp-=2
		paw_debt+=tune["debt"]
		cat=0
	room.used=true
	stalls=[]
	mode="play"
	bag.append(id)
	discover(ITEMS[id][1])
	play("steal")
	contract=-1
	say("鲸契成立 · "+grade(id))
const CREW=["奶油","铜铃","夜航"]
const FLAGS=["ink","deep","crown","market","spark","drain","eclipse","milk","brass","night"]
const GIFTS=["铜铃 · 章鱼与墨囊 · 回声卷轴","暮灯浮汊 · 夜航 · 暴风罗盘","镜面鱼钩 · 三叉鱼钩","双环潮道 · 河豚棘刺 · 盐渍桶","引雷针","吞潮螺","反月轮","引魂灯","回声铜铃","夜航风筝"]
const GOALS=["第一次夺取","击败拾船公","击败风暴之主","在鱼市卖出一尾鱼","用雷云下的鱼获锻造","用涡底鱼获锻造","用月影鱼获锻造","奶油通关","铜铃通关","夜航通关"]
var opened=[]
var selected_fish=0
func available(flag):
	return flag=="" or flag in profile.flags
func unlock(flag):
	if debug_run or available(flag): return
	profile.flags.append(flag)
	opened.append(flag)
	save_game()
func on_steal(id):
	room.scattered=false
	if target.has("i") and not room.get("taken",false):
		room.taken=true
		if room.kind=="海战" and waves>0:
			waves-=1
			room.scattered=true
	discover(CORE[id])
	unlock("ink")
func item_flag(i):
	return {1:"crown",8:"ink",24:"crown",12:"deep",25:"market",26:"spark",27:"drain",28:"eclipse",29:"milk",30:"brass",31:"night"}.get(i,"")
func mob_flag(i):
	return {4:"ink",10:"deep",12:"deep"}.get(i,"")
func core_flag(i):
	return {3:"ink",9:"deep",10:"market"}.get(i,"")
func crew_ok(i):
	return available(["","ink","deep"][i])
func outfit():
	if not crew_ok(captain): captain=0
	var pool=[2,3,4,5,6,7,9,13,14,18,19,20,21,22,23]
	for i in [1,8,24,25,26,27,28,29,30,31]:
		if available(item_flag(i)) and GRADES[i]<4: pool.append(i)
	start_item=[pool[rng.randi_range(0,pool.size()-1)],6,3][captain]
	sailing=[rng.randi_range(110,138),112,139][captain]
	rate=[rng.randi_range(90,110)*.01,1.1,.92][captain]
	bag.append(start_item)
	discover(ITEMS[start_item][1])
	discover(CREW[captain])
func on_kill(id):
	if id==12 and zone==5 and index==11 and build_stage(lure())==3: winning_lure=lure()
	discover(MOB[id])
func add_spot(pos,id,rough=false):
	room.spots.append({p=pos,home=pos,loot=id,rough=rough})
func season_fish():
	return [[8,9],[10,8],[11,9],[12,13],[14,12],[15,13]][zone][posmod(run_seed+index+sold,2)]
func expose():
	if not room.clear or room.get("surveyed",false): return
	var tide=room.w
	if tide>=7 and (room.get("taken",false) and fishing_rights>0 or conditions&2) and not room.get("rescued",false):
		add_spot(Vector2(205,97),season_fish())
		room.rescued=true
		fishing_rights=maxi(0,fishing_rights-1)
	if tide>=7 and wonders: return
	room.surveyed=true
	if charter==1 and room.get("taken",false): add_spot(Vector2(469,259),3 if zone else 1)
	var dice=RandomNumberGenerator.new()
	dice.seed=run_seed+index*531+zone*799
	if index==1 and zone>0 and fishing_rights>0:
		add_spot(Vector2(325,176),season_fish(),zone%2==1)
		fishing_rights-=1
		return
	if tide>=7:
		if tide==7:
			for o in drops:
				if o.has("coin"): o.p=p
		add_spot(Vector2(378,168),{7:5,8:4,9:6}[tide],true)
	elif room.kind=="宝藏" and not companion:
		add_spot(Vector2(455,183),7)
	elif room.kind in ["海战","精英","秘境"] and (room.kind=="秘境" or charter==2 or (conditions&2) or fishing_rights>0 and (room.get("taken",false) or room.kind=="精英")):
		fishing_rights=maxi(0,fishing_rights-1)
		var x=Vector2(205,97)
		var rare=room.kind=="秘境" or dice.randf()<tune["rare"]
		add_spot(x,season_fish() if rare else dice.randi_range(0,3))
func try_pool(x):
	if not room.clear or target: return false
	for spot in room.spots:
		if spot.p.distance_to(x)<=34:
			if basket.size()>=storage() and spot.loot!=7 and spot.get("sign_id","shoal")=="shoal":
				say("鱼舱已满   B 整理后再钓",1.6)
				return true
			shoal=[spot]
			fish_click(x)
			return true
	return false
func seal():
	return captain*4+charter
func charter_open(n):
	if n==0: return true
	if n in [1,2]: return profile.wins>0
	return lab!=null or profile.marks.any(func(m):return m%4 in [1,2])
func price_fish(id):
	return mini(VALUE[id],tune["sellcap"])*(2 if charter==2 else 1)+2*has(25)
func leave_cove():
	if not inlet: return
	enter(1)
	play("foam")
func skip_cast():
	if inlet: leave_cove()
func prepare_fish():
	var dice=RandomNumberGenerator.new()
	dice.seed=run_seed+9137
	shoal=[]
	for i in 2:
		var home=Vector2(248+149*i,147+58*i)
		var pick=dice.randi_range(0,3)
		var id=([12,0,2,12] if i==0 else [9,1,3,9])[pick]
		shoal.append({p=home,home=home,loot=id,rough=i==1})
	ttl=0
	var glint=Vector2(477,108)
	shoal.append({p=glint,home=glint,loot=1,rough=false,sign_id="wreck"})
func lagoon():
	# One tide, three signs. The seed fixes the contents even on a revisit.
	room.surveyed=true
	room.visits_left=1
	var dice=RandomNumberGenerator.new()
	dice.seed=run_seed+zone*1171+551
	var start=dice.randi_range(0,2)
	for j in 3:
		var pos=[Vector2(150,136),Vector2(315,222),Vector2(485,125)][j]
		var sign_id=(j+start)%3
		var kind=["shoal","wreck","hunter"][sign_id]
		var id=[season_fish(),dice.randi_range(0,3),dice.randi_range(8,15)][sign_id]
		add_spot(pos,id,sign_id==2)
		room.spots.back().sign_id=kind

func drain_water(f):
	if f.has("sign_id"):
		room.spots.clear()
		room.visits_left=0
	else: room.spots.erase(f)

func try_salvage(f):
	if not f.has("sign_id"): return false
	shoals_found+=1
	if f.sign_id=="shoal": return false
	var big=f.has("mark")
	drain_water(f)
	catch_id=-1
	shoal=[]
	haul=0
	if f.sign_id=="wreck":
		rig=true
		var pool=[0,5,9,19,45,50,52] if not big else [44,49,48,55,8,1]
		var relics=pool.filter(func(id):return id not in bag and available(item_flag(id)))
		if not relics: relics=source_pool("奇遇").filter(func(id):return id not in bag and available(item_flag(id)))
		if relics:
			var id=relics[posmod(run_seed+zone*331,relics.size())]
			bag.append(id)
			discover(ITEMS[id][1])
			if inlet: dock_find=id
			play("chest")
			fx(f.p,"star",55,.55)
			say(ITEMS[id][1]+"   "+ITEMS[id][2],3.4)
		else:
			gold+=5
			say("沉船钱匣   +5 金")
		return true
	# Pulling a predator out of hiding opens its weak point before the first attack.
	room.clear=false
	room.hunted=true
	waves=0
	var beast_id=[2,3,6,5,0,2][zone]
	if big: beast_id=8 if zone%2==0 else 9
	var hunter=spawn(beast_id,f.home)
	hunter.h=roundi(hunter.h*(1.7+.34*zone))
	hunter.max_hp=hunter.h
	hunter.t=1.45
	hunter.open=2.25
	room.bounty=6 if big else 3
	inv=1.15
	fx(hunter.p,"foam",56,.5)
	play("roar")
	say(enemy_name(hunter)+"  ·  出水了！",1.1)
	return true

func push_deep():
	if not can_dive(): return
	bite_hold=false
	diving=true
	dive_time=0
	play("haul")
func resolve_deep():
	if not diving or catch_id<0: return
	var f=shoal[catch_id]
	diving=false
	if dive_time<3.45 and absf(deep_meter()-.54)<=.18:
		var roll=posmod(run_seed+zone*43+index*7+int(f.home.x),6)
		f.mark=1+roll%3
		if f.loot!=7: f.loot=([9,12,8,10,11,13] if zone<3 else [12,9,14,15,13,11])[posmod(roll+int(run_seed/7),6)]
		deep_count+=1
		haul=tune["goldlow"]
		land_fish(true)
		play("rare")
	else:
		if insured:
			insured=false
			haul=.5
			land_fish(false)
			return
		if not inlet: drain_water(f)
		else: noisy=f.rough
		shoal=[]
		catch_id=-1
		haul=0
		play("miss")
		say("脱钩了",1)
func fish_click(x):
	if diving:
		resolve_deep()
		return
	if catch_id>=0:
		if bite_hold:
			land_fish(true)
			return
		if not config["自动收竿"] and haul>=.48: land_fish(true)
		return
	for j in shoal.size():
		if shoal[j].p.distance_to(x)<42:
			catch_id=j
			angling=false
			insured=false
			bite_age=0
			bite_hold=false
			haul=0
			play("cast")
			ttl=0
			return
	say("点水纹钓鱼  ·  E 穿过潮门",1.2)
func drift(dt):
	if catch_id>=0 and bite_hold and not diving:
		bite_age+=dt
		if bite_age>2.6: land_fish(false)
		return
	if diving:
		dive_time+=dt
		if dive_time>=3.45: resolve_deep()
		return
	for j in shoal.size():
		var f=shoal[j]
		if j!=catch_id:
			f.p=f.home+Vector2(16*sin(time*1.8+j),6*sin(time*3+j))
			continue
		var span=tune["rough"] if f.rough else tune["fine"]
		haul+=dt/span
		if haul<.25: f.p=f.home
		else:
			if haul-dt/span<.25: play("haul")
			f.p=f.home.lerp(p,clampf((haul-.25)*.97,0,.77))+Vector2(0,sin(haul*32)*9)
			if haul>=tune["goldlow"] and haul-dt/span<tune["goldlow"]: play("ready")
			if angling and haul>=.65 and not config["自动收竿"]:
				bite_hold=true
				f.p=f.home.lerp(p,.27)
				haul=.72
				play("haul")
			elif haul>=1.16 or config["自动收竿"] and haul>=.83: land_fish(false)
		return
func land_fish(manual=true):
	if diving: return
	if catch_id<0: return
	var f=shoal[catch_id]
	var j=f.loot
	if haul<.48: return
	bite_hold=false
	insured=false
	if f.has("mirror"):
		if f.has("mark"): energy=mini(cap(),energy+100)
		shoal=[]
		catch_id=-1
		room.spots.clear()
		room.clear=false
		room.duel=true
		echo_item=room.reflection
		waves=0
		var echo=spawn(8,Vector2(475,174))
		echo.mirror=true
		echo.h=230+72*zone
		echo.max_hp=echo.h
		echo.t=1.6
		inv=1.1
		play("horn")
		say("另一艘船  ·  "+ITEMS[echo_item][1],2)
		return
	if try_salvage(f): return
	var perfect=manual and haul>=tune["goldlow"] and haul<=tune["goldhigh"]
	var overflow=basket.size()>=storage()
	var first=FISH[j] not in profile.seen
	var x=f.p
	shoal=[]
	catch_id=-1
	if inlet:
		noisy=f.rough
		if noisy:
			biome=(biome+2)%3
			migration=migration^7
	elif not overflow or j==7: drain_water(f)
	else: f.p=f.home
	if perfect and (not overflow or j==7):
		if lab: lab.trigger(8)
		bonus_casts=mini(9,bonus_casts+3)
		counter=mini(2,counter+1)
	if not overflow or j==7: discover(FISH[j])
	if first and not overflow: save_game()
	fx(x,"foam",25)
	if j==7:
		if f.has("mark"): energy=mini(cap(),energy+100)
		companion=true
		sky|=4
		play("steal")
		say("倒影 · 每三投补钩"+("   +2 格潮能" if f.has("mark") else ""),2.6)
		return
	if overflow:
		say("鱼舱已满   B 整理后再钓",1.6)
		return
	while marks_on_fish.size()<basket.size(): marks_on_fish.append(0)
	marks_on_fish.append(f.get("mark",0))
	basket.append(j)
	if equipped<0: equipped=basket.size()-1
	selected_fish=basket.size()-1
	catch_flash=1.75
	held_prize=j
	held_sign=f.get("mark",0)
	play("catch")
	fx(x,"catch",j,.62)
	var effect=LURES[j] if equipped==basket.size()-1 else "B 背包装饵"
	if j in [4,5,6]: effect+="  ·  可锻造"
	say(fish_name(selected_fish)+"   "+(SIGN_INFO[f.mark] if f.get("mark",0) else effect)+("  ✦" if perfect else ""),2.35)
func forge():
	if mode!="map" or not basket: return
	var fish=basket[selected_fish]
	if fish not in [4,5,6]: return
	var id=fish+22
	if id in bag: say("已经装备"); return
	if gold<tune["forgeprice"]: say("锻造需 %d 金，鱼获已保留"%tune["forgeprice"]); return
	gold-=tune["forgeprice"]
	bag.append(id)
	remove_slot(selected_fish)
	selected_fish=0
	discover(ITEMS[id][1])
	unlock(item_flag(id))
	play("rare")
	say("锻成 "+ITEMS[id][1]+"   "+ITEMS[id][2])
func use_fish(sell):
	if mode!="map" or not basket: return
	var j=basket[selected_fish]
	if sell:
		if room.kind!="商店": say("到鱼市打开海图出售"); return
		if sold>=tune["sales"]: say("本海域已售鱼 · 下个鱼市再收"); return
		play("sale")
		if lab: lab.trigger(9)
		sold+=1
		gold+=price_fish(j)
		if not available("market"): say("解锁双环潮道、河豚棘刺、盐渍桶")
		unlock("market")
		barbs=available("market")
	elif j>=8:
		counter=mini(2,counter+1)
		say("接下来%d钩伤害提高，获得一次反钓机会"%tune["eat"])
	elif j==2:
		if hp>=6: say("船体完好"); return
		hp+=1
		say("灯芯鱼 · 修船 +1")
	elif j==3:
		if cat==paw_limit(): say("猫爪已满"); return
		cat=paw_limit()
		say("铁背鳐 · 猫爪已充满")
	elif j==5:
		eddies+=3
		say("涡眼螺 · 接下来三投形成旋涡")
	else:
		if energy>=cap(): say("潮能已满"); return
		var before=energy
		energy=mini(cap(),energy+50*BAIT[j])
		say("恢复了%d格潮能，现有%d格，上限%d格"%[cells(energy-before),cells(energy),cells(cap())])
	if lab and not sell: lab.trigger(11)
	if not sell: feast=mini(16,feast+tune["eat"])
	remove_slot(selected_fish)
	selected_fish=0
	play("coin")
