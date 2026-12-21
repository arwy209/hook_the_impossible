extends "combat.gd"
func ring(x,count,s,source="河豚棘刺"):
	for j in count: field(x,"shot",4,5,Vector2.from_angle(TAU*j/count+time)*s,source)
func phase(e):
	if e.i<11: return 0
	return 2 if e.h<=LIFE[e.i]*tune["p2"] else (1 if e.h<=LIFE[e.i]*tune["p1"] else 0)
func fan(e,count,angle):
	var aim_at=e.p.direction_to(e.mark)
	for j in count: field(e.p,"shot",4,4,aim_at.rotated((j-(count-1)*.5)*angle)*tune["fan"],MOB[e.i]+"扇射")
func attack(e):
	var i=e.i
	if e.get("mirror",false):
		e.t=1.95
		e.n+=1
		e.open=1.15
		play("whizz")
		if e.lost<0:
			var aim=e.p.direction_to(e.mark)
			var source="影船 · "+ITEMS[echo_item][1]
			var count=2 if echo_item==0 else 5 if echo_item in [1,45] else 3
			if echo_item in [9,10,51]: field(e.mark,"storm",39,1.28)
			if echo_item in [21,46]: e.v=aim*343
			if echo_item in [19,44,49]:
				for j in 8: field(e.p,"shot",4,4,aim.rotated(j*PI*.25)*105,source)
			else:
				for j in count:
					var angle=(j-(count-1)*.5)*(.35 if count==2 else .27)
					field(e.p,"shot",7 if echo_item in [4,6,36] else 5,4,aim.rotated(angle)*135,source)
			if echo_item in [23,47,55]: e.t=1.32
		else: e.v=e.p.direction_to(e.mark)*530
		return
	play("roar" if i>=11 else ["bite","spine","zap","crack","inkjet","charge","bite","spine","zap","crack","inkjet"][i])
	var a=e.p.direction_to(e.mark)
	var stage=phase(e)
	var rage=stage>0
	var k=e.n%4
	e.n+=1
	e.t=( tune["period"] if not rage else 2.25)+rng.randf()*.65
	if i<11: e.t-=zone*tune["faster"]
	if e.has("species"):
		if e.lost>=0: return
		match e.species:
			0: e.v=a*540
			1: ring(e.p,8,73,"海胆飞棘")
			2: field(e.p,"shock",77,1.12)
			3: field(e.p,"shot",7,2,a*237,"枪虾气泡")
			4: e.v=a*1070
			5: e.v=a*690; e.sweep=1
			6: squid(e.p,e.mark,41); e.v=-a*360
			7: field(e.p,"whirl",87,2.4)
			8:
				for j in 7: field(e.p,"shot",4,4,a.rotated((j-3)*.29)*117,"狮子鱼棘刺")
			9: field(e.mark,"whirl",90,2.4); field(e.mark,"smash",32,1.48,Vector2.ZERO,"鮟鱇吞咬")
			10:
				for side in [-1,1]:
					for j in 3: field(e.p+a.orthogonal()*side*(14+j*13),"shot",4,4,a*141,"鬼蝠魟翼浪")
			11:
				for side in [-1,0,1]: field(e.p,"shot",5,3,a.rotated(side*.38)*156,"海蛇毒牙")
		return
	if charter==3 and i>=11: field(bounds(CENTER*2-e.mark),"smash",35,1.35)
	if i>=11: e.t=[tune["period1"],tune["period2"],tune["period3"]][stage]+rng.randf()*.2
	if e.lost<0 and parts_for(i):
		e.open=tune["window"]
		play("open")
	match i:
		0: e.v=a*290
		1:
			if e.lost<0: ring(e.p,9,67)
		2,8:
			if e.lost<0:
				for j in (3 if i==8 else 1): field(e.p,"shot",6,3,a.rotated((j-1)*.25 if i==8 else 0)*184,"雷暴电鳗电击" if i==8 else "电鳗电击")
				play("zap")
		3,6:
			if e.lost<0 or i==3: e.v=a*810
		4,10:
			if e.lost<0:
				squid(e.p,e.mark,32)
				if i==10:
					squid(CENTER*2-e.p,CENTER*2-e.mark,38)
					e.p=slide_reef(CENTER*2-e.p,e.r)
		5:
			if e.lost<0: field(e.p,"shock",61,.88)
		7: e.v=a*360
		9,11:
			if (i==9 or k==0) and e.lost!=6:
				field(e.mark,"smash",48,.72)
				if i==9 or rage: field(e.mark+Vector2(63,0),"smash",44,1.2)
			elif k==1: e.v=a*1160
			elif k==3 and enemies.size()<6: spawn(3,bounds(e.p+Vector2(42,0)))
			else: ring(e.p,14,95,"寄居蟹环射")
			if i==11 and rage and k!=1: fan(e,3+2*(stage-1),.32)
			if i==11 and stage==2 and k==1 and e.lost!=6: field(e.mark,"smash",40,.93)
		13:
			if e.lost!=5 and k%2==0:
				for j in 4: field(bounds(e.mark+Vector2.from_angle(TAU*j/4)*54),"shock",38,1.25)
			if e.lost!=0 and not sky&1: field(e.mark,"storm",34,1.35)
			if k%2 or rage: fan(e,3+stage*2,.37)
		14:
			if k%2==0 and e.lost!=1: e.v=a*1330
			else:
				e.v=a.orthogonal()*540
				if e.lost not in [1,6]: field(e.mark,"smash",34,1.0)
			if e.lost!=6:
				for j in [-1,1]: field(bounds(e.mark+a.orthogonal()*54*j),"smash",39,1.2)
		15:
			if e.lost!=3:
				squid(e.p,e.mark,41)
				if rage: squid(CENTER*2-e.p,CENTER*2-e.mark,38)
			if e.lost!=4:
				var mirror=CENTER*2-e.p
				for j in 9+stage*2:
					var ray=Vector2.from_angle(TAU*j/(9+stage*2)+time)
					if mirror.distance_to(p)<57 and ray.dot(mirror.direction_to(p))>.12: continue
					field(mirror+ray*25,"shot",4,4,ray*83,"镜像飞刺")
			if k%2 and p.distance_to(CENTER*2-e.p)>82: e.p=slide_reef(CENTER*2-e.p,e.r); e.touch_at=time+.56
			else: fan(e,3,.42)
		16:
			if e.lost!=7 and k%2==0: field(bounds(e.mark+a*32),"whirl",112,4.2)
			if e.lost!=8 and not sky&1:
				for j in 3: field(bounds(e.mark+Vector2.from_angle(j*2.1+time)*44),"storm",38,1+j*.25)
			ring(e.p,9+stage*2,84,"逆鳞刃")
		12:
			if sky&2 and k==1: fan(e,5,.28)
			if (k==0 or rage) and e.lost!=8 and not sky&1:
				for j in 3: field(e.mark+Vector2((j-1)*65,0),"storm",32,.7+.31*j)
			if k==1 and e.lost!=7: field(e.mark,"whirl",92,6)
			elif k==2 and e.lost!=5:
				for j in 5: field(Vector2(e.mark.x,65+52*j),"smash",29,.55+.15*j)
			else: ring(e.p,14+stage*2,88+stage*8,"风暴环射")
			if stage==2 and e.lost!=7 and k==3: field(bounds(e.mark+a*45),"whirl",76,3.8)
func squid(start,goal,r):
	field(start,"glob",r,.48,(goal-start)/.48)
func foes(dt):
	for s in strikes.duplicate():
		s.t-=dt
		if s.t<=0: strikes.erase(s)
	for e in enemies.duplicate():
		e.flash-=dt
		e.molt=e.get("molt",0.0)-dt
		if e.get("sweep",0)>0 and e.v.length()<210:
			e.v=e.v.orthogonal().normalized()*530
			e.sweep=0
		e.guard-=dt
		e.born-=dt
		if e.born>0: continue
		e.resist-=dt
		e.stun-=dt
		if e.stun>0: continue
		e.open-=dt
		e.ice-=dt
		if e.bleed>0:
			e.bleed-=dt
			if e.bleed<=0: hit(e,4)
		if e.h<=0: continue
		if phase(e)>e.get("stage",0):
			e.stage=phase(e)
			e.molt=.65
			play("molt")
			e.stun=tune["molt"]
			say(["","外壳碎裂","最后一潮"][e.stage],.85)
			e.t=minf(e.t,1.05)
			fx(e.p,"star",60,.44)
			play("bolt")
		if e.t>tune["warn"]:
			e.mark=p
			if e.t-dt<=tune["warn"]: play("snarl" if e.i in [0,3,6,7,11,14] else "warn")
		e.t-=dt
		if e.t<=0: attack(e)
		var a=e.p.direction_to(p)
		var s=mob_speed[e.i]
		if e.i<11: s*=1+zone*tune["mobrate"]
		if e.i in [2,4,8,10,12,13,15,16] and e.p.distance_to(p)<135: a=a.orthogonal()
		if e.t<tune["warn"] or e.t>3.5: s=0
		if e==target:
			a=e.p.direction_to(p)
			s=(28+sin(time*26)*43) if e.p.distance_to(p)>62 else 0
		# 绕开近侧岩壁，冲锋仍由石头挡下。
		for rock in reefs:
			if rock.get("kind",0)==2: continue
			var n=rock.p.direction_to(e.p)
			if e.p.distance_to(rock.p)<rock.r+e.r+6 and a.dot(n)<-.15:
				a=n.orthogonal()*(1 if n.orthogonal().dot(a)>=0 else -1)+n*.12
		e.p=slide_reef(e.p+(a*s*kelp(e.p)*(.32 if e.ice>0 else 1.0)+e.v)*dt,e.r)
		e.v*=exp(-5.2*dt)
		var gap=p.distance_to(e.p)-e.r
		if gap>15: e.touching=false
		if gap<6:
			var normal=e.p.direction_to(p)
			if normal==Vector2.ZERO: normal=Vector2.RIGHT
			if not e.get("touching",false) and time>=e.get("touch_at",0.0):
				hurt(enemy_name(e)+("冲撞" if e.v.length()>150 else "接触"),2 if e.i>=11 and e.v.length()>200 else 1,e.p)
				e.touch_at=time+tune["touch"]
				e.touching=true
				e.v=-normal*167
				fx(e.p+normal*e.r,"foam",15,.22)
			p=slide_reef(p+normal*(7-gap)*.55,9)
			e.p=slide_reef(e.p-normal*(7-gap)*.55,e.r)
	for w in wonders:
		if w.core==7:
			attract(w.p,106,dt,true)
			for coin in drops:
				if coin.has("coin") and coin.p.distance_to(w.p)<114:
					coin.p=w.p+(coin.p-w.p).rotated(dt*1.85)*exp(-dt*.38)
		if w.core==8 and enemies:
			w.t-=dt
			if w.t<=0: field(p,"storm",35,1); w.t=3.8
	if hazards.any(func(h):return h.k=="sinkhole"):
		for pool in hazards:
			if pool.k=="sinkhole":
				for bolt in hazards:
					if bolt.k=="shot" and bolt.p.distance_to(pool.p)<pool.r:
						bolt.t=0
						fx(bolt.p,"foam",8,.18)
		hazards=hazards.filter(func(h):return h.t>0)
	for h in hazards.duplicate():
		h.t-=dt
		h.p+=minf(dt,maxf(0,h.t+dt))*h.v
		var d=p.distance_to(h.p)
		match h.k:
			"shot":
				if protected_by_reef(h.p,h.r): h.t=0; fx(h.p,"foam",9,.18)
				elif d<h.r+7: hurt(h.source,1,h.p-h.v); h.t=0
			"glob":
				if h.t<=0: field(h.p,"oil",h.r,1.38); play("foam")
			"oil","shock":
				var active=h.life-h.t
				if active>=(.64 if h.k=="shock" else tune["oil"]) and d<h.r and not h.get("spent",false):
					h.spent=true
					hurt("章鱼墨池" if h.k=="oil" else "水母放电",1,h.p)
			"ink":
				for e in enemies:
					if e.p.distance_to(h.p)<h.r: e.ice=.5
			"pull","whirl": attract(h.p,h.r,dt,h.k=="whirl")
			"storm","smash":
				if h.t<=0:
					var thunder=h.k=="storm"
					strikes.append({p=h.p,r=h.r,k=h.k,t=.38})
					if thunder and index!=11: blast(h.p,h.r,tune["storm"],"bolt")
					else:
						fx(h.p,"bolt" if thunder else "red",h.r)
						play("bolt" if thunder else "boom")
					if d<h.r and not (thunder and has(11) and rng.randf()<.5): hurt(h.source if h.source else "雷云落雷" if thunder else ("巨浪拍击" if index==11 and zone==5 else ("裂帆咬合" if index==11 and zone==2 else "蟹钳重砸")),2 if index==11 else 1,h.p)
			"echo":
				if h.t<=0: cast(h.v,true)
		if h.t<=0: hazards.erase(h)
func attract(x,r,dt,hostile):
	if hostile and p.distance_to(x)<r: p=slide_reef(p.move_toward(x,58*dt),9)
	for e in enemies:
		if e.p.distance_to(x)<r: e.p=slide_reef(e.p.move_toward(x,(38 if hostile else 103*(1+has(21)))*dt),e.r)
