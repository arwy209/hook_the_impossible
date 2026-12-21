extends "base.gd"
func spawn(i,x):
	serial+=1
	var e={uid=serial,i=i,p=x,h=LIFE[i],r=34 if i>=11 else (17 if i>=8 else 11),t=1.6+rng.randf(),mark=p,n=0,open=0.0,lost=-1,flash=0.0,v=Vector2.ZERO,bleed=0.0,ice=0.0,wounded=false,born=.46,stun=0.0,resist=0.0,guard=0.0,pressure=0,partial=0.0}
	e.p=slide_reef(x,e.r)
	if e.p.distance_to(p)<78:
		e.p=slide_reef(CENTER*2-e.p,e.r)
		if e.p.distance_to(p)<78: e.p=slide_reef(Vector2(530 if p.x<320 else 90,160),e.r)
	enemies.append(e)
	fx(e.p,"spawn",e.r+6,.46)
	return e
func hurt(src,n=1,origin=Vector2.INF):
	if inv>0 or god or hp<=0: return
	if 2 in cores and shield<=0:
		shield=12-3*bonus_rank(2)
		inv=.65
		play("block")
		say("甲壳格挡 · 未扣血",.9)
		return
	if has(57): hazards=hazards.filter(func(b):return b.k!="shot")
	last_hit={source=src,origin=origin,boat=p,at=time,amount=mini(hp,n)}
	hp=maxi(0,hp-n)
	cause=src
	damage_time=2.15
	impact_note="横移躲开，或让礁石挡下它"
	if "落雷" in src or "砸" in src or "重砸" in src or "夹击" in src or "咬" in src or "拍击" in src: impact_note="在落下前驶出标记区域"
	if "墨池" in src: impact_note="避开落墨后冒泡的水面"
	if "冲撞" in src or "扑" in src: impact_note="横移避开，也能引它撞礁"
	if "放电" in src or "电波" in src: impact_note="用礁石挡住电波"
	impact_trace=[origin if origin!=Vector2.INF else p,p]
	damage_log.push_front("%s  −%d   %02d:%02d"%[src,n,int(time/60),int(time)%60])
	if damage_log.size()>3: damage_log.pop_back()
	damage_amt=last_hit.amount
	damage_dir=p.direction_to(origin) if origin!=Vector2.INF else Vector2.ZERO
	vel-=damage_dir*87
	freeze=.068
	fx(p,"wound",32,.38)
	inv=tune["inv"]
	shake=.24
	cancel()
	play("hurt")
	if lab and hp>0: lab.trigger(7)
	fx(p,"red",26)
	if hp<=0:
		if has(17):
			bag.erase(17)
			hp=2
		else:
			mode="sink"
			age=0
			play("fail")
func hit(e,n,kick=Vector2.ZERO):
	if e.h<=0: return
	if e.get("brittle",false) and e.ice>0:
		e.brittle=false
		n+=18
		fx(e.p,"snap",28,.28)
		play("crack")
	if e==target and e.i<11: n=minf(n,maxi(0,e.h-1))
	if n<=0: return
	if has(54) and e.lost>=0: n*=2
	if has(46) and e.bleed>0: n+=5
	if e.i in [3,11] and e.lost!=2: n*=.68
	n=maxi(1,roundi(n))
	# 每失去约一成生命，首领短暂收拢潮盾。小数累加，保留高频伤害。
	if e.i>=11:
		if e.guard>0:
			e.partial+=n*tune["shield"]*(1+has(53))
			n=floori(e.partial)
			e.partial-=n
			if n==0: return
		else:
			e.pressure+=n
			if e.pressure>=LIFE[e.i]*tune["pressure"]:
				e.pressure=0
				e.guard=tune["finalguard"] if e.i==12 else tune["guard"]
				if e.lost<0: e.open=maxf(e.open,e.guard)
				e.t=minf(e.t,.97)
				fx(e.p,"foam",46,.36)
				play("block")
	if lab!=null: lab.damage+=mini(e.h,n)
	e.h-=n
	# 火力超过敌人前摇时也允许从残血目标夺取；不强制锁血。
	if e.lost<0 and e.i<11 and parts_for(e.i) and not e.wounded and e.h>0 and e.h<=e.get("max_hp",LIFE[e.i])*.5:
		e.wounded=true
		e.open=maxf(e.open,tune["open"])
		play("open")
	# 第一条电鳗留出完整教学窗口
	if index==1 and zone==0 and (age<3.4 or target==e) and e.i==2 and e.lost<0 and e.h<=0:
		e.h=1
		e.open=maxf(e.open,1.25)
	e.flash=.09
	e.v+=kick*(.13 if e.i>=11 else 1.0)
	peak=maxi(peak,n)
	fx(e.p,"num",n,.46,str(n))
	if e.h<=0:
		if e.has("species"): discover(enemy_name(e))
		else: on_kill(e.i)
		if has(29) and e.lost>=0: field(e.p,"sinkhole",62,2.4)
		killed+=1
		if lab: lab.trigger(1)
		if e.i>=11: bosses+=1
		if e.i==7 and e.lost<0:
			for a in [-1,1]:
				var small=spawn(0,e.p+Vector2(12*a,0))
				small.h=6
				small.r=7
		if has(14) and bonus<1 and rng.randf()<.2: gold+=1; bonus+=1
		fx(e.p,"star",e.r*2,.39)
		fx(e.p,"foam",e.r*1.4,.24)
		if e.i>=8: shake=.22; freeze=.065
		play("bossdown" if e.i>=11 else "kill")
		enemies.erase(e)
		if has(58) and not blasted:
			blasted=true
			blast(e.p,48,11,"foam")
			blasted=false
func blast(x,r,n,k):
	fx(x,k,r)
	play(k)
	for e in enemies.duplicate():
		if x.distance_to(e.p)<r+e.r: hit(e,n)
func field(x,k,r,t,v=Vector2.ZERO,source=""):
	if not source and k=="shot": source="飞弹"
	if k=="ink":
		for old in hazards.duplicate():
			if old.k=="ink" and old.p.distance_to(x)<r*.72: hazards.erase(old)
		var pools=hazards.filter(func(a):return a.k=="ink")
		if pools.size()>=3: hazards.erase(pools[0])
	if k in ["storm","smash"]:
		t=maxf(tune["blast"],t)
		play("charge" if k=="storm" else "crack")
	if hazards.size()<120: hazards.append({p=x,k=k,r=r,t=t,v=v,life=t,source=source,start=x,trail=[]})
# 次级钩只结算直接伤害，不触发新一代
func hook(x,a,minor=false,main=false,reach=78):
	if hooks.size()<36:
		hooks.append({p=x,a=a,left=reach if minor else reach_px(),back=false,seen=[],minor=minor,main=main,tick=0.0,wait=0.0,bounce=false,id=shots,bait=lure(),seal_id=fish_mark(equipped),charged=feast>0,reverse=reverse_cast(),bright=bonus_casts>0})
func cast(a,repeat=false):
	if not repeat:
		if cd>0 or target or hooks.filter(func(h):return h.main).size()>=3: return
		cd=1.0/speed()
		shots+=1
		if lab: lab.trigger(6)
		var fish=lure()
		if not inlet and enemies:
			if fish_mark(equipped)==1 and shots%3==0:
				field(p,"echo",0,.16,a)
				fx(p,"star",20)
			if fish_mark(equipped)==2 and shots%6==0 and energy<cap():
				energy=mini(cap(),energy+50)
				fx(p,"foam",26)
				play("ready")
		if shots%5==0 and has(44): hook(bounds(p+a*185),-a)
		if shots%6==0 and has(49) or fish==15 and build_stage(15)==3 and vel.length()<15 and shots%4==0:
			for j in 8: hook(p,a.rotated(j*TAU/8),true,false,125)
		if has(45) and vel.length()>82 and shots%4==0 or fish==14 and reverse_cast() and build_stage(14)==3:
			for side in [-1,1]: hook(p,a.rotated(side*.27))
		if has(59) and energy==0: hook(p+a.orthogonal()*24,a)
		if has(61) and shots%2==0: field(p,"echo",0,.17,a)
		if fish==8 and vel.length()>48 and shots%(2 if paired(8) else 3)==0:
			hook(p+a.orthogonal()*30,a)
			if build_stage(8)==3: hook(p-a.orthogonal()*30,a)
		if fish==15 and vel.length()<15 and shots%(2 if paired(15) else 3)==0: hook(bounds(p+a*180),-a)
		if build_stage(fish)==3 and shots%3==0:
			if fish==0:
				for angle in [-.38,.38]: hook(p,a.rotated(angle))
			if fish==6: hook(bounds(p+a*218),-a)
		if has(31) and vel.length()>=96 and shots%3==0:
			hook(bounds(p-vel.normalized()*32),a)
		if fish==0 and (shots%2==0 or paired(fish)):
			for side in [-1,1]: hook(p,a.rotated(.24*side),true,false,154)
		if fish==6 and (shots%2==0 or paired(fish)):
			hook(bounds(p+a.orthogonal()*31),a.rotated(-.13))
		if has(28) and shots%3==0:
			var other=bounds(p+a*220)
			hook(other,-a)
			fx(other,"star",20)
		if companion and shots%3==0:
			var ghost=shadow_pos()
			hook(ghost,ghost.direction_to(p+a*146))
			fx(ghost,"foam",17)
		if eddies>0:
			field(bounds(p+a*112),"pull",86,2.1)
			eddies-=1
		vel-=a*tune["recoil"]
		recoil=.14
		if has(8) and rng.randf()<.3: field(p,"echo",0,.2,a)
	var count=1+has(0)+2*has(1)
	for j in count: hook(p,a.rotated((j-(count-1)*.5)*tune["spread"]),false,j==0 and not repeat)
	if 9 in cores:
		for j in 1+bonus_rank(9): hook(p+a.orthogonal()*(20-j*16),a.rotated(-.08+j*.09))
	if has(19) and rng.randf()<.4: hook(p-a.orthogonal()*20,a.rotated(.09))
	if not repeat and feast>0 and not inlet: feast-=1
	if not repeat and bonus_casts>0: bonus_casts-=1
	play("cast")
	play("whizz")
func reel(h):
	h.back=true
	h.wait=tune["hold"] if not h.minor else 0.0
	h.seen.clear()
	fx(h.p,"foam")
	if h.minor: return
	if h.main:
		play("foam")
		if h.bright: blast(h.p,32,4,"zap")
		match h.bait:
			11:
				if h.id%3==0:
					blast(h.p,70 if paired(11) else 35,19,"boom")
					if build_stage(11)==3: blast(h.p-h.a*60,48,14,"boom")
			2:
				if h.id%3==0:
					fx(h.p,"star",76,.45)
					for foe in enemies:
						if foe.lost<0 and foe.i<11 and parts_for(foe.i) and h.p.distance_to(foe.p)<76:
							foe.open=maxf(foe.open,1.8)
					if paired(2): blast(h.p,76,5,"zap")
			3:
				if h.id%3==0: field(h.p,"sinkhole",46,1.2 if paired(3) else .6)
			4:
				if h.id%(2 if paired(4) else 3)==0: blast(h.p,54,11,"bolt")
			5:
				if h.id%3==0: field(h.p,"pull",105 if paired(5) else 68,1.15)
	if h.main and 10 in cores and h.id%4==0:
		for side in [-1,1]:
			for k in 1+bonus_rank(10): hook(h.p,h.a.rotated(side*(1.3+k*.42)),true)
	if 3 in cores and h.main:
		var ink_origin=p if h.bait in [3,10,15] else h.p
		field(ink_origin,"ink",38+10*bonus_rank(3),1.45)
		if h.bait in [3,10,15]:
			hazards=hazards.filter(func(shot):return shot.k!="shot" or shot.p.distance_to(p)>46)
	if 5 in cores and h.main:
		h.wait=.22
		blast(h.p,45,6+5*bonus_rank(5),"zap")
	if 6 in cores and h.main:
		for e in enemies:
			if e.p.distance_to(h.p)<49: e.v=e.p.direction_to(p)*340*(1+has(21))
		blast(h.p,40,9+8*has(21)+6*bonus_rank(6),"claw")
	if h.main:
		if has(27) and h.id%4==0:
			field(h.p,"sinkhole",60,1.2)
			play("pull")
		if 7 in cores and h.id%(5-has(12))==0:
			field(h.p,"pull",90+18*bonus_rank(7),3)
			if h.bait in [4,5,11] and 0 in cores: blast(h.p,90,17,"bolt")
			play("pull")
		if 8 in cores and h.id%(3-has(12))==0: blast(h.p,65,21+9*has(10)+10*bonus_rank(8),"bolt")
		if has(9) and h.id%4==0: blast(h.p,52,16,"boom")
func hook_radius(_h):
	if _h.bait==9 and _h.back: return 22+3*has(6)
	return tune["radius"]+3*has(6)
func pierces(_h):
	return _h.bait==12 and not _h.minor and p.distance_to(_h.p)>102
func move_hooks(dt):
	for h in hooks.duplicate():
		h.tick-=dt
		h.wait-=dt
		if h.wait>0:
			if h.get("latched",{}) in enemies:
				h.p=h.latched.p
			continue
		var old=h.p
		var done=false
		if h.back:
			if h.main and (has(26) or has(52) and h.id%3==0 or h.bait==9 and build_stage(9)==3 or h.bait==13 and h.id%(2 if paired(13) else 4)==0 or h.bait==3 and build_stage(3)==3) and not h.get("intercepted",false):
				for bolt in hazards:
					if bolt.k=="shot" and near(bolt.p,p,h.p)<bolt.r+4:
						h.intercepted=true
						hazards.erase(bolt)
						blast(bolt.p,47,14,"bolt")
						break
			var step=tune["in"]*(1+.4*has(3)+.3*has(38))*dt
			done=p.distance_to(old)<=step
			h.a=old.direction_to(p).rotated(.47*has(22) if not done else 0)
			h.p=p if done else old+h.a*step
		else:
			h.p+=h.a*tune["out"]*(1+.25*has(37))*dt
			h.left-=tune["out"]*(1+.25*has(37))*dt
			for rock in reefs:
				if rock.get("kind",0)==1 and near(rock.p,old,h.p)<rock.r+2:
					h.p=old
					reel(h)
					break
			if h.back: continue
		for e in enemies.duplicate():
			if has(7) and h.p.distance_to(e.p)<58: e.p=e.p.move_toward(h.p,42*dt)
			if e.born>.28: continue
			if not h.minor and 0 in cores and h.tick<=0 and near(e.p,p,h.p)<e.r+3:
				hit(e,1+has(10)+bonus_rank(0))
				fx(e.p,"zap")
			if e==target and e.h<=8 and e.i<11: continue
			if e.h<=0 or e in h.seen or near(e.p,old,h.p)>e.r+hook_radius(h): continue
			h.seen.append(e)
			var crit=rng.randf()<critical(h.back)
			var dmg=back_power() if h.back else power()
			if h.reverse and has(48): dmg+=6
			if h.charged and h.main: dmg+=tune["buff"]
			if h.back and h.bait==1 and paired(1): dmg+=3
			if h.main and h.bait in [1,9,13] and h.back and 0 in cores and not h.get("snap_charge",false):
				h.snap_charge=true
				blast(h.p,43,6+bonus_rank(0)*2,"zap")
			if h.main and h.bait in [12,8,14] and not h.back and 0 in cores and p.distance_to(h.p)>125 and not h.get("arc_jump",false):
				h.arc_jump=true
				for other in enemies:
					if other!=e and h.p.distance_to(other.p)<115:
						fx(other.p,"zap")
						hit(other,12+3*bonus_rank(0))
						break
			if h.main and h.bait==9 and h.back and h.p.distance_to(p)<110: dmg+=10 if paired(9) else 6
			if h.main and h.bait==10 and h.back:
				e.ice=1.45 if paired(10) else .65
				if build_stage(10)==3: blast(e.p,45,7,"foam")
			if h.main and h.bait==12 and h.p.distance_to(p)>130:
				dmg+=11 if paired(12) else 7
				if build_stage(12)==3: crit=true
			if h.main and h.bait==13 and h.back and build_stage(13)==3 and h.id%2==0: blast(e.p,40,9,"bolt")
			if h.main and h.back and build_stage(h.bait)==3:
				match h.bait:
					1: dmg+=7
					2,4,5:
						if not h.get("burst",false) and (h.bait!=2 or h.id%3==0):
							h.burst=true
							blast(h.p,74,15,"red" if h.bait==5 else "bolt")
			if h.main and h.back and hit_pause<=0:
				hit_pause=.24
				freeze=maxf(freeze,tune["stop"])
				shake=maxf(shake,.065)
				fx(h.p,"snap",16,.18)
			hit(e,dmg*(tune["mul"] if crit else 1)*(.5 if h.minor else 1),h.a*70*(1+has(6)))
			if h.back and e.h<=0 and h.get("seal_id",0)==3 and not h.minor:
				blast(e.p,47,13,"foam")
			if lab and h.back and e.h<=0: lab.trigger(2)
			if h.back and e.h<=0 and has(56) and not paw_bonus:
				paw_bonus=true
				cat=mini(paw_limit(),cat+1)
			if not h.minor:
				fx(e.p,"cut" if h.back else "foam",18 if h.back else 11,.17)
				if h.back and e.i<8: e.v+=e.p.direction_to(p)*92
			play("crit" if crit else ("slice" if h.back else "hit"))
			if crit: freeze=maxf(freeze,.035); shake=maxf(shake,.12)
			if (1 in cores or h.back and h.bait==1) and e.bleed<=0: e.bleed=1.1
			if not h.back and not h.minor:
				if 4 in cores:
					for j in 2+bonus_rank(4): hook(h.p,h.a.rotated(-.8+1.6*j/(1+bonus_rank(4))),true)
				if pierces(h): continue
				if has(5) and not h.bounce and enemies.size()>1:
					h.bounce=true
					h.a=h.p.direction_to(enemies.back().p if enemies.back()!=e else enemies.front().p)
					h.left=120
				else:
					h.left=0
					if e.h>0: h.latched=e
		if h.tick<=0: h.tick=.24
		if not h.back and (h.left<=0 or bounds(h.p)!=h.p): reel(h)
		if done:
			hooks.erase(h)
			fx(p,"foam",7)
			if h.main: play("return")
func cancel():
	anchor_set=false
	if target:
		target={}
		say("断线了 · 潮能保留",1)
		play("miss")
func choose(m):
	var best={}
	var dist=48
	for e in enemies+wonders+drops:
		var d=e.p.distance_to(m)
		if d<dist:
			best=e
			dist=d
	return best
func part(e,m):
	if e.has("core"): return e.core
	if not e.has("i") or e.lost>=0 or not parts_for(e.i): return -1
	if e.i<8 and e.open<=0: return -1
	var a=parts_for(e.i)
	return a[clampi(int((m.x-e.p.x+36)*a.size()/72),0,a.size()-1)]
func cost(i,e={}):
	if i>=0 and e.has("i"):
		if e.i>=11 or i in cores or lure()>=0 and PAIRS[lure()]==i: return tune["discount"]*0.5
		return tune["new"]*0.5+int(cores.size()>=tune["first"])+int(cores.size()>=tune["second"])
	return 0 if i<0 else (tune["moon"]*0.5 if i==9 else (tune["weather"]*0.5 if i>=7 else 1))
func reason(e,i):
	if i<0 and e.get("resist",0)>0: return "牵引冷却 %.1f 秒"%e.resist
	if e.has("i") and e.i>=8 and e.lost>=0: return "已失能 · 无法牵引"
	if p.distance_to(e.p)>tune["dist"]: return "距离太远，靠近目标"
	if i==9 and not key and not has(24): return "先驶向两处星点"
	if i>=0 and e.has("i") and e.open<=0 and e!=target: return "等招式结束后收钓"
	if cap()<cost(i,e)*100 and e.has("i"): return "上限不足 · 换对应活饵后只需两格"
	if energy<cost(i,e)*100: return "潮能不足 %d / %d 格"%[cells(energy),cost(i,e)*2]
	return ""
var line_id=-1
var duration=1.0
var tug=0.0
func lock_on(m):
	if shoal or inlet: return
	if not target and counter_at(m): return
	var e=choose(m)
	if not e:
		say("瞄准白钩牵引，金钩亮起时按住夺取",1.4); return
	if target: return
	if tug>0: say("收线中",.35); return
	var i=part(e,m)
	if i<0:
		if e.get("resist",0)>0: say(reason(e,i),.7); return
		if p.distance_to(e.p)>tune["dist"]: say("超出牵引范围"); return
		if e.has("i") and e.i>=8: say("已夺取过"); return
		dragged=e
		pull_from=e.p
		tug=.48
		if e.has("i"):
			interrupt_attack(e)
			e.stun=tune["stun"]
			e.resist=tune["resist"]
			e.v=Vector2.ZERO
			e.t=maxf(.85,e.t)
			say("免费牵引 · 打断蓄力，趁僵直回钩",1.1)
			if has(30): blast(e.p,65,10,"boom")
		else: say("免费牵引 · 拉近物品",1)
		play("haul")
		fx(e.p,"foam")
		return
	var why=reason(e,i)
	if why: say(why,1.2); play("miss"); return
	target=e
	slow=.32
	line_id=i
	progress=0
	duration=(tune["special"] if i in [7,8,9] else tune["normal"])*(1-.3*has(20))
	play("lock")
func release_line():
	if not target: return
	if progress<.91 or reason(target,line_id) or not (target in enemies or target in wonders):
		cancel()
		return
	energy-=roundi(100*cost(line_id,target))
	stolen_time=1.3
	gain_time=2.6
	gain_text="夺取 −%d 格  ·  剩余 %d 格"%[2*cost(line_id,target),cells(energy)]
	stolen+=1
	on_steal(line_id)
	if has(60): hp=mini(6,hp+1)
	if target.has("i"):
		target.lost=line_id
		target.guard=0
		target.pressure=0
		target.open=0
		interrupt_attack(target)
		target.stun=.82
		if target.i==2 and index==1 and zone==0: target.h=maxi(18,target.h)
		target.v=Vector2.ZERO
	else:
		scar=1.35
		wonders.erase(target)
	if line_id==8 and not target.has("i"): sky|=1
	if line_id==9: sky|=2
	if line_id==8: hazards=hazards.filter(func(h):return h.k!="storm")
	if line_id==7: hazards=hazards.filter(func(h):return h.k!="whirl")
	if line_id==9: dark=true
	fx(target.p,"loot",line_id,.45)
	target={}
	play("steal")
	shake=.28
	freeze=.075
	acquire(line_id)
	if lab: lab.trigger(3)
func fishing(dt):
	tug-=dt
	if dragged:
		if tug<=.16 or not (dragged in enemies or dragged in drops):
			dragged={}
		else:
			var q=clampf((.48-tug)/.32,0,1)
			var stop=43 if dragged.has("i") else 0
			var dest=pull_from.move_toward(p,minf(tune["drag"]*(1+has(21)),maxf(0,p.distance_to(pull_from)-stop)))
			dragged.p=slide_reef(pull_from.lerp(dest,1-pow(1-q,3)),dragged.get("r",4))
	if target:
		if target.has("i"): target.open=maxf(.1,target.open)
		if not (target in enemies or target in wonders) or reason(target,line_id): cancel(); return
		progress+=dt/duration
		if progress>1.0+1.5/duration: cancel(); return
		if progress>=1 and progress-dt/duration<1: play("ready")
		if config["自动收竿"] and progress>=1: release_line()
	move_hooks(dt)
func on_kill(_id):
	pass
func on_steal(_id):
	pass
func counter_at(x):
	if not counter: return false
	var found=hazards.filter(func(h):return h.k in ["storm","smash"] and x.distance_to(h.p)<=h.r+8 and p.distance_to(h.p)<=238)
	found.sort_custom(func(a,b):return (a.t<=tune["parry"] if (a.t<=tune["parry"])!=(b.t<=tune["parry"]) else x.distance_to(a.p)<x.distance_to(b.p)))
	for h in found:
		if h.t>tune["parry"]:
			say("等金色倒钩合拢再按右键",.5)
			return true
		hazards.erase(h)
		counter-=1
		counter_hits+=1
		if lab: lab.trigger(5)
		inv=maxf(inv,.85)
		hazards=hazards.filter(func(b):return b.k!="shot" or b.p.distance_to(p)>88)
		fx(h.p,"salvage",8 if h.k=="storm" else 6,.42)
		fx(p,"foam",88,.22)
		play("steal")
		for e in enemies.duplicate():
			if e.i>=11 or e.p.distance_to(h.p)<110:
				e.guard=0
				e.pressure=0
				hit(e,tune["riposte"]+zone*12)
				e.guard=0
				e.pressure=0
				fx(e.p,"bolt",33,.27)
		say("反钓  ·  破盾、消弹、护身",1)
		freeze=.065
		return true
	return false
func discover(_s):
	pass
func set_tether(x):
	if anchor_set or anchor_wait>0 or target or not enemies or hp<=0: return
	var a=p.direction_to(x)
	if a==Vector2.ZERO: a=Vector2.RIGHT
	anchor_at=bounds(p+a*clampf(p.distance_to(x),70,reach_px()+54))
	for rock in reefs:
		if rock.kind==1 and near(rock.p,p,anchor_at)<rock.r:
			anchor_at=p.move_toward(anchor_at,maxf(0,p.distance_to(rock.p)-rock.r))
	anchor_age=0
	anchor_lure=lure()
	anchor_set=true
	latched=[]
	play("haul")
	fx(anchor_at,"foam",21)

func tension_tick(dt):
	anchor_wait=maxf(0,anchor_wait-dt)
	for beam in line_burst.duplicate():
		beam.t-=dt
		if beam.t<=0: line_burst.erase(beam)
	if not anchor_set: return
	anchor_age+=dt
	if anchor_age>=.36 and anchor_age-dt<.36: play("ready")
	if anchor_age>=.36:
		for point in strands():
			if rig and anchor_lure<0:
				for shot in hazards.duplicate():
					if shot.k=="shot" and near(shot.p,p,point)<shot.r+4:
						hazards.erase(shot)
						fx(shot.p,"star",14,.2)
						play("block")
			for mob in enemies:
				if mob.born>.28 or mob in latched: continue
				if near(mob.p,p,point)<=mob.r+strand_width():
					latched.append(mob)
					fx(mob.p,"star",11,.16)
	if has(7):
		for mob in enemies:
			var closest=Geometry2D.get_closest_point_to_segment(mob.p,p,anchor_at)
			if mob.i<11 and mob.p.distance_to(closest)<58: mob.v+=mob.p.direction_to(closest)*dt*460
	if anchor_age>=1.8 or p.distance_to(anchor_at)>reach_px()+148: snap_tether()

func snap_tether():
	auto_anchor=false
	if not anchor_set: return
	anchor_set=false
	var kind=technique(anchor_lure)
	var charged=anchor_age>=.36
	var end=anchor_at
	anchor_wait=1.75 if charged else .75
	var span=p.distance_to(end)
	var mid=(p+end)*.5
	var radius=strand_width()
	var wires=strands()
	net_used+=1
	var marked=[]
	for point in wires:
		line_burst.append({a=p,b=point,t=.26})
		if rig and anchor_lure<0 and charged:
			hook(point,point.direction_to(p),true,false,point.distance_to(p))
			fx(point,"star",12)
		if kind=="鳞盾" or rig and anchor_lure<0 or has(26):
			for h in hazards.duplicate():
				if h.k=="shot" and near(h.p,p,point)<45:
					hazards.erase(h)
					fx(h.p,"foam",10)
		for mob in enemies.duplicate():
			if mob in marked or mob.born>.28: continue
			if mob not in latched and near(mob.p,p,point)>mob.r+radius: continue
			marked.append(mob)
			var n=10+back_power()+has(4)*4
			if kind=="穿刺": n+=int(span/12)
			if rig and anchor_lure<0: n+=9
			if 0 in cores: n+=6+has(10)*6
			if kind=="引灯" and mob.lost<0: mob.open=maxf(2.1,mob.open)
			if kind=="冰裂":
				mob.ice=2
			if kind=="涡心" or 6 in cores:
				mob.v=mob.p.direction_to(mid)*470
			hit(mob,n if charged else 6)
			if kind=="冰裂" and charged: mob.brittle=true
			fx(mob.p,"zap" if 0 in cores else "cut",21)
	latched=[]
	net_hits+=marked.size()
	if charged:
		if 0 in cores:
			var links=0
			for conductive in marked:
				for other in enemies.duplicate():
					if other in marked or other.p.distance_to(conductive.p)>88+has(10)*36: continue
					if links>=3: break
					links+=1
					line_burst.append({a=conductive.p,b=other.p,t=.19})
					hit(other,8+has(10)*5)
					fx(other.p,"zap",20)
		if kind=="鱼群":
			for j in 5:
				var origin=p.lerp(end,(j+1)/6.0)
				var closest={}
				for e in enemies:
					if not closest or origin.distance_to(e.p)<origin.distance_to(closest.p): closest=e
				if closest:
					hook(origin,origin.direction_to(closest.p),true,false,145)
					fx(origin,"star",12)
		if kind=="风暴" or 8 in cores:
			for j in 3: blast(p.lerp(end,(j+1)/3.0),32,12,"bolt")
		if kind=="重炮" or has(9): blast(end,66,26,"boom")
		if kind=="涡心" or 7 in cores: field(mid,"pull",100,1.6)
		if kind=="鳞盾": inv=maxf(inv,.48)
		if marked:
			freeze=maxf(freeze,.052)
			shake=maxf(shake,.15)
	play("slice" if marked else "return")
	fx(end,"foam",25)

func interrupt_attack(e):
	e.follow=false
	e.rush=0
	e.sweep=0
	for h in hazards.duplicate():
		if h.get("maker",-1)==e.uid and h.k in ["pulse","shock","smash","glob"]:
			hazards.erase(h)
			fx(h.p,"foam",15,.21)
