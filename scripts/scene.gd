extends "art.gd"
func world():
	sea()
	atmosphere()
	if room.get("shortcut",false) and room.clear and not shoal:
		spiral(CENTER,47)
		hint(CENTER,"E  伏击守门者")
	if not shoal:
		for f in room.spots: ripple(f)
	marketplace()
	channels()
	for rock in reefs: terrain(rock)
	for w in ([] if shoal else wonders):
		if w.core==7:
			if enemies: current_art({k="whirl",r=106,p=w.p})
			else: spiral(w.p,55)
		if w.core==8: cloud(w.p,1)
		if w.core==9:
			dot(w.p.x,w.p.y,48,Color(.7,.7,1,.16))
			draw_circle(w.p,31,MILK)
			for i in 14:
				box(w.p.x-26+sin(i+clock)*8,w.p.y+4*i,53,1,Color("50638d"))
		sparkle(w.p-Vector2(0,39),6+sin(clock*3)*2,LILAC)
	for x in room.stars: sparkle(x,12,SUN)
	for o in drops:
		at(o.p+Vector2(0,sin(clock*4)))
		if o.has("gate"):
			reset()
			if not room.clear or shoal: continue
			spiral(o.p,46)
			hint(o.p,"E  打开镜海暗道")
			continue
		if o.has("coin"):
			dot(0,0,4,SUN)
			box(-1,-2,2,4,MILK)
		else:
			box(-11,-8,22,16,INK)
			box(-10,-7,20,13,Color("ba6745"))
			for j in [-8,6]: box(j,-7,2,13,SUN)
			box(-10,-2,20,2,SUN)
			box(-2,-2,4,4,MILK)
		reset()
	for h in hazards:
		match h.k:
			"pull","whirl","sinkhole": current_art(h)
			"pulse": wave_art(h)
			"oil","ink","shock": pool_art(h)
			"shot": pass
			"glob":
				draw_circle(h.p,8,Color("5b204f"))
				arc(h.p,9,RED,2)
				line(h.p,h.p-h.v*.04,Color("cc5778"),4)
			"storm","smash": warning(h)
	if shoal: fish_view()
	if anchor_set:
		var charged=anchor_age>=.36
		var tone=SUN if charged else ICE
		for mob in latched:
			if mob.h>0:
				arc(mob.p,mob.r+5,SUN,2,clock*5,clock*5+4.7)
				line(mob.p,Geometry2D.get_closest_point_to_segment(mob.p,p,anchor_at),Color(ICE,.55),1)
		for end in strands():
			line(p,end,INK,4)
			line(p,end,tone,2)
			for k in 9:
				var bead=end.lerp(p,fmod(time*1.45+k/9.0,1.0))
				box(bead.x-1,bead.y-1,3,3,MILK)
			arc(end,11+sin(time*8),tone,2)
			sparkle(end,7,tone)
			for mob in enemies:
				if near(mob.p,p,end)<mob.r+strand_width():
					arc(mob.p,mob.r+4,tone,2,PI*.23,PI*.77)
	for beam in line_burst:
		line(beam.a,beam.b,Color(SUN,beam.t*1.6),beam.t*39)
		line(beam.a,beam.b,Color(MILK,beam.t*3.7),beam.t*14)

	if friend_ready() and enemies: minnow(p+Vector2(30*cos(time*3),21*sin(time*3)),return_fish,true)
	for e in enemies:
		if intro>0 and intro_boss and e.i>=11: continue
		if e.born<=0 and e.t<tune["warn"] and e.stun<=0 and (e.lost<0 or e.i==3 or e.i>=11):
			var danger=Color(1,.42,.32,.84)
			if e.has("species"):
				if e.lost<0: tell(e)
			elif e.get("mirror",false): muzzle(e)
			elif e.i in [2,8]:
				var ray=e.p.direction_to(e.mark)
				for j in 3:
					var r=18+fmod((tune["warn"]-e.t)*47+j*12,36)
					arc(e.p,r,RED,3,ray.angle()-.73,ray.angle()+.73)
					if e.i==8: arc(e.p,r,RED,3,ray.angle()+PI-.73,ray.angle()+PI+.73)
			elif e.i in [1,7]: spine_tell(e,9 if e.i==1 else 5)
			elif e.i==3:
				pincer(bounds(e.p+e.p.direction_to(e.mark)*46),.76)
			elif e.i in [0,6] or e.i==11 and e.n%4==1 or e.i==14 and e.n%2==0 and e.lost!=1:
				charge_art(e)
			elif e.i==5:
				for j in 7:
					var a=Vector2.from_angle(j*TAU/7+time*.66)
					pixel_ray(e.p+a*14,e.p+a*(28+8*sin(j+time*11)),RED,2)
			elif e.i in [4,10,15]:
				if e.lost!=3:
					arc(e.mark,41 if e.i==15 else 32,danger,2)
					if e.i==10 or e.i==15 and phase(e)>0: arc(CENTER*2-e.mark,38,danger,2)
				if e.i==15 and e.lost!=4:
					var reflection=CENTER*2-e.p
					portrait(reflection,15,.68,Color(.72,.84,1,.7))
					for j in 9:
						var mote=reflection+Vector2.from_angle(TAU*j/9+time)*30
						box(mote.x-2,mote.y-2,5,5,RED)
			elif e.i>=11:
				for j in 6:
					var q=e.p+Vector2.from_angle(j*TAU/6+time)*(37+e.t*22)
					box(q.x-2,q.y-2,4,4,SUN)
			else: arc(e.p,61 if e.i==5 else e.r+10,danger,2)
		if e.get("rush",0)>0:
			var tail=e.v.normalized()
			for side in [-1,1]:
				for j in 7:
					var foam=e.p-tail*j*6+tail.orthogonal()*side*(e.r+j)
					box(foam.x,foam.y,6,3,Color(RED,1-j*.11))
		if e.get("mirror",false):
			skipper(e.p,1.45,captain,Color("baa2e9") if e.flash<=0 else MILK)
			merch(e.p-Vector2(0,34),echo_item,1.1)
			if memory_fish>=0: minnow(e.p+Vector2(32*cos(clock*3),22*sin(clock*3)),memory_fish,true)
		else: beast(e)
		if e.get("molt",0)>0:
			for j in 16:
				var bit=e.p+Vector2.from_angle(j*2.4)*(33+(.65-e.molt)*68)
				box(bit.x,bit.y,6,3,Color(SUN,e.molt))
		if e.get("mirror",false) and e.h<e.get("max_hp",LIFE[e.i]):
			var y=maxf(38,e.p.y-e.r-9)
			box(e.p.x-13,y,26,3,INK)
			box(e.p.x-13,y,26*clampf(float(e.h)/e.get("max_hp",LIFE[e.i]),0,1),2,RED)
		if e.i>=11 and e.born<=0 and e.stun<=0 and e.t<tune["warn"]:
			var k=e.n%4
			if e.i==13 and k%2==0 and e.lost!=5:
				for j in 4:
					var end=bounds(e.mark+Vector2.from_angle(TAU*j/4)*54)
					for step in range(1,10):
						var pt=e.p.lerp(end,step*.1)
						box(pt.x,pt.y,3,2,Color("fb8468"))
			if e.i==12 and k==2 and e.lost!=5:
				for j in 5:
					var q=Vector2(e.mark.x,65+52*j)
					for side in [-1,1]: line(q+Vector2(16*side,-4),q+Vector2(16*side,4),RED,2)
		if e.guard>0:
			for j in 6: arc(e.p,47,ICE,3,j*TAU/6+time,j*TAU/6+time+.83)
			arc(e.p,50,MILK,1,-PI/2,-PI/2+TAU*e.guard/1.95)
		if e.i>=11 and e.open>0 and e.lost<0:
			var parts=PART[e.i]
			for j in parts.size(): icon(e.p+Vector2(-36+(j+.5)*72/parts.size(),-29),parts[j],8)
	if vel.length()>10:
		for i in 7: arc(p-vel.normalized()*(i*5+fmod(time*32,5)),i+4,Color(1,1,1,.38-i*.05))
	var a=p.direction_to(target.p) if target else (p.direction_to(shoal[catch_id].p) if catch_id>=0 else aim)
	var tip=p+a*(23-8*recoil/.14 if recoil>0 else 23)+Vector2(0,-3)
	if dragged:
		line(tip,dragged.p,INK,4)
		line(tip,dragged.p,MILK,2)
		arc(dragged.p,16,ICE,2)
		for j in 4: draw_circle(dragged.p.lerp(tip,fmod(time*3+j*.25,1)),2,SUN)
	for h in hooks:
		var col=SUN if h.bright else (MILK if h.back else ICE)
		if not h.main and hooks.size()>4: col.a=.63
		var mid=(p+h.p)*.5+Vector2(0,4*sin(clock*11+h.id))
		if not h.minor:
			if not h.main or anchor_set: col.a=.4
			var path=PackedVector2Array([tip,mid,h.p])
			draw_polyline(path,Color("09273999"),3)
			draw_polyline(path,col,1.6)
			if 0 in cores:
				for j in 3: draw_circle(tip.lerp(h.p,fmod(time*2+j*.33,1)),1.4,MILK)
		if h.get("seal_id",0)>0:
			for j in 4:
				var fleck=h.p-h.a*(7+j*5)+h.a.orthogonal()*sin(clock*29+j)*5
				box(fleck.x,fleck.y,3,3,[MILK,LILAC,ICE,SUN][h.seal_id])
		if h.main:
			var tangent=h.a.orthogonal()
			var sign_dir=-1 if h.back else 1
			var stem=h.p-h.a*11*sign_dir
			for side in [-1,1]:
				var end=stem-h.a*6*sign_dir+tangent*side*5
				pixel_ray(stem,end,INK,4)
				pixel_ray(stem,end,Color("ffda61") if h.back else Color("71ffeb"),2)
		if h.main and h.bait>=0:
			var spark=[ICE,Color("ffa852"),SUN,LILAC,ICE,Color("ffb8df"),MILK][h.bait%7]
			var bead=h.p-h.a*10
			box(bead.x-3,bead.y-3,6,6,INK)
			box(bead.x-2,bead.y-2,4,4,spark)
		draw_line(h.p,h.p-h.a*13,Color(1,1,1,.35),2)
		at(h.p,.72 if h.minor else 1+has(6)*.5,h.a.angle())
		arc(Vector2.ZERO,4,col,2,-PI/2,PI*.8)
		box(-7,-5,8,2,col)
		if h.bait==9 and h.back:
			poly([-8,-23,3,-14,9,0,3,14,-8,23,-2,9,0,0,-2,-9],SUN)
			poly([-7,-21,0,-11,4,0,0,11,-7,21,-3,6,-2,-6],MILK)
		if h.bait==12 and not h.back:
			poly([-15,-4,14,0,-15,4,-7,0],ICE)
			box(-9,-1,18,2,MILK)
		if 1 in cores or has(4): poly([-4,3,-6,-2,-1,2],ICE)
		if 6 in cores: poly([0,-7,9,-5,3,0,10,4,0,7],ICE)
		reset()
	if inv>0: arc(p,20+sin(clock*9),ICE,2)
	if 2 in cores and shield<=0: arc(p,17,SUN,2)
	if 8 in cores and not stalls: cloud(p-Vector2(0,32),.43)
	if 9 in cores: draw_circle(p+Vector2.from_angle(clock)*25,6,MILK)
	boat(p+Vector2(0,age*22 if mode=="sink" else 0))
	if lure()>=0:
		var emblem=p+Vector2(-14,-9)
		if lure()==9:
			for side in [-1,1]:
				line(p+Vector2(side*11,2),p+Vector2(side*22,-6),SUN,3)
		elif lure()==12:
			line(p+a*9,p+a*24,ICE,3)
		else: box(emblem.x,emblem.y,5,4,PALETTE[lure()%6])
	if 0 in cores:
		for side in [-1,1]:
			var bead=p+Vector2(side*15,-4)
			box(bead.x-2,bead.y-2,5,5,ICE)
			if int(time*5)%2: sparkle(bead,4,MILK)
	var joint=p+a*10+Vector2(0,-10 if target else -5)
	if not stalls:
		line(p,joint,SUN,2)
		line(joint,tip,MILK)
	if target:
		var end=tip.lerp(target.p,minf(1,progress*7))
		var tension=tip.lerp(end,.55)+a.orthogonal()*sin(time*42)*3
		var rope=PackedVector2Array([tip,tension,end])
		draw_polyline(rope,INK,5)
		draw_polyline(rope,SUN if progress<.91 else MILK,2.5)
		arc(end,24,SUN)
		arc(end,27,MILK,3,-PI/2,-PI/2+TAU*clampf(progress,.001,1))
		hint(end,("松开右键！" if progress>=.91 else "按住右键  ")+CORE[line_id]+"  −%d 格"%[2*cost(line_id,target)])
	elif mode=="play" and not stalls and not shoal and not inlet:
		var e=choose(mouse)
		if counter and hazards.any(func(h):return h.k in ["storm","smash"] and mouse.distance_to(h.p)<h.r+8 and p.distance_to(h.p)<=238):
			hint(mouse,"亮金后右键  ·  反钓破盾并消弹")
		elif e:
			var i=part(e,mouse)
			var why=reason(e,i)
			var title=enemy_name(e) if e.has("i") else "漂浮物"
			var desc="右键免费牵引 · 拉近并打断" if e.has("i") else "右键免费拉近"
			if i>=0:
				title=CORE[i]
				desc="按住右键 · %d → %d 格"%[cells(energy),cells(energy)-cost(i,e)*2]
			if why: desc=why
			elif i>=0 and i in cores: desc+=" · "+("满级换2金" if bonus_rank(i)==2 else BOOST[i])
			hint(mouse,title+"   "+desc)
		arc(mouse,6,MILK)
		draw_circle(mouse,1.4,SUN)
	for f in effects:
		var z=1-f.t/f.life
		var x=f.p
		if f.k=="catch": minnow(x.lerp(p,z)-Vector2(0,34*sin(z*PI)),f.r,true)
		elif f.k=="num":
			label(x.x+7,x.y-z*28,f.label,14 if f.r>8 else 10,SUN if f.r>8 else MILK,true)
		elif f.k=="wound":
			for j in 12:
				var ray=Vector2.from_angle(j*2.4)
				line(x+ray*z*24,x+ray*(z*36+3),RED,3)
		elif f.k in ["cut","snap"]:
			for j in range(-6,7):
				box(round(x.x+2*j),round(x.y-j*2+z*4),4 if f.k=="snap" else 2,3,Color(MILK,1-z))
				if f.k=="snap": box(round(x.x+j*3),round(x.y+j+z*9),3,2,Color(SUN,1-z))
		elif f.k=="salvage":
			var trophy=x.lerp(p,z)-Vector2(0,sin(PI*z)*38)
			pixel_ray(p,trophy,INK,4)
			pixel_ray(p,trophy,MILK,2)
			if f.r==8: cloud(trophy,.64)
			else: pincer(trophy,1-z*.5)
			for e in enemies:
				if e.i>=11:
					var returning=p.lerp(e.p,minf(z*2,1))
					pixel_ray(returning,returning.lerp(e.p,.12),SUN,5)
		elif f.k=="loot": icon(x.lerp(p,z),f.r)
		else:
			var c=RED if f.k in ["red"] else (ICE if f.k=="foam" else SUN)
			c.a=1-z
			if f.k in ["bolt","zap"]: lightning(x,34 if f.k=="zap" else 75,z,false)
			else: arc(x,f.r*z,c,2)
			for j in (3 if f.k in ["foam","zap"] else 7):
				var pos=(x+Vector2.from_angle(j*2.4)*f.r*z).round()
				box(pos.x-1,pos.y-1,3,3,c)
	for h in hazards:
		if h.k=="wall": wall_art(h)
		if h.k=="shot":
			for j in h.get("trail",[]).size():
				var dot_at=h.trail[j]
				box(dot_at.x-2,dot_at.y-2,4,4,Color(RED,.65-j*.06))
			if "电击" in h.source:
				for j in 6:
					var spark=h.p-h.v.normalized()*j*4
					box(spark.x,spark.y+sin(j+time*32)*3,4,3,RED)
			projectile(h)
	for s in strikes: impact(s)
	if damage_time>1.55 and impact_trace.size()==2:
		var from=impact_trace[0]
		var to=impact_trace[1]
		var alpha=clampf((damage_time-1.55)*2,0,1)
		arc(to,11+(2.15-damage_time)*19,Color(RED,alpha),3)
		for j in 9:
			var fleck=from.lerp(to,j/9.0)
			box(fleck.x-2,fleck.y-2,4,4,Color(SUN,alpha))
	if not inlet and not shoal and mode=="play" and not target and not choose(mouse):
		for r in reefs:
			if mouse.distance_to(r.p)<r.r: hint(r.p,["矮礁   挡敌弹，可越礁抛钩","尖礁   挡敌弹，也挡出钩","海草   敌我减速，无法挡弹"][r.get("kind",0)])
func hint(x,t):
	var y=clampf(x.y-46 if x.y>105 else x.y+53,56,298)
	var w=font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+18
	var l=clampf(x.x-w/2,4,636-w)
	box(l,y-14,w,20,INK)
	label(l+w/2,y,t,11,SUN,true)
# 低分辨率径向流场。角度随半径扭转，泡沫带、暗槽与漏斗分层。
var tide_frames={}
func spiral(x,r):
	var frame=int(time*14)%16
	if not tide_frames.has(frame):
		var im=Image.create(84,72,false,Image.FORMAT_RGBA8)
		var ramp=[Color("0a1a35"),Color("113256"),Color("10517a"),Color("147694"),Color("28a6ae"),Color("69d8c2"),Color("caf7d8")]
		for y in 72:
			for u in 84:
				var v=Vector2((u-41.5)/40.0,(y-35.5)/32.0)
				var d=v.length()
				if d>1.04: continue
				var a=v.angle()
				var phase=frame*TAU/16
				var flow=a*3+11*d-phase+.34*sin(a*5+4*d-phase)
				var crest=sin(flow)+.3*cos(flow*2+2)+.16*sin(a*13+d*31-phase)
				var edge=.94+.07*sin(flow)+.022*cos(a*11+phase)
				if d>edge: continue
				var depth=int(1.3+d*3.1+crest*1.25)
				if d<.19: depth=0
				elif d<.29: depth=1+int(crest>.55)
				elif crest>.95 or d>edge-.035: depth=6 if crest>.7 else 4
				var col=ramp[clampi(depth,0,6)]
				if d>.78: col.a=clampf((edge-d)*8+.24,0,1)
				im.set_pixel(u,y,col)
		tide_frames[frame]=ImageTexture.create_from_image(im)
	draw_texture_rect(tide_frames[frame],Rect2(x-Vector2(r,r*.86),Vector2(r*2,r*1.72)),false)
	for j in 22:
		var t=fmod(time*.47+j*.137,1)
		var a=j*2.4+t*4.6
		var q=(x+Vector2(cos(a),sin(a)*.8)*r*(1.46-t*1.21)).round()
		box(q.x,q.y,2+j%4,2,Color(.82,1,.94,sin(PI*t)))
func atmosphere():
	if room.kind=="渔场" or inlet: shallows()
	if conditions&4 and enemies:
		var shift=-52*cos(age*PI/5)
		for j in 23:
			var q=Vector2(69+(j*131)%487+shift,58+(j*73)%231)
			line(q,q+Vector2(current_force()*.54,0),Color(.68,.95,1,.45),2)
		label(310,309,"横流向右  ＞" if current_force()>0 else "＜  横流向左",10,MILK,true)
	if biome==0:
		for i in 18:
			var q=Vector2(39+i*32,63+(i%2)*217+8*sin(i*5))
			box(q.x,q.y,6,2,Color("e8b98855"))
			box(q.x+1,q.y-2,3,2,Color("ffdb9860"))
	elif biome==1:
		for i in 18:
			var q=Vector2(42+i*32,68+(i%2)*217+12*sin(i*5+time))
			draw_circle(q,6,Color(1,.8,.37,.12))
			box(q.x,q.y,2,3,Color(1,.8,.3,.6+.35*sin(time*3+i)))
	else:
		for i in 20:
			var q=Vector2(fmod(i*109+time*36,620),55+(i*53)%246)
			box(q.x,q.y,13+i%9,1,Color("66c1df66"))
	if room.w==7 and not wonders and room.visited:
		var bed=Vector2(378,168)
		for i in 19:
			var pos=bed+Vector2.from_angle(i*2.4)*Vector2(1,.68)*(36+sin(i*7)*14)
			at(pos.round())
			box(-5,-2,11,5,Color("185066"))
			box(-3,-4,7,5,Color("438885"))
			box(-2,-4,3,1,Color("87c1a3"))
			if i%4==0:
				box(-1,-11,2,9,Color("f88562"))
				box(-5,-8,9,2,Color("fa9476"))
				box(2,-12,2,6,Color("ffb394"))
			reset()
	if room.w==8 and not wonders:
		for i in 9:
			var q=Vector2(374+i*26,56)
			for j in 4: line(q+Vector2(-20+j*6,0),q+Vector2(-128,224),Color(.99,.89,.59,.035),8)
	if room.w==8 and wonders:
		box(0,0,640,360,Color("17194454"))
		for j in 76:
			var q=Vector2(fmod(31*j+time*86,650),fmod(79*j+time*206,360))
			line(q,q+Vector2(3,7),Color(.69,.91,1,.34))
	if scar>0 and room.w>=7 and not wonders:
		var u=1-scar/1.35
		for j in 3:
			arc(Vector2(378,168),8+u*(115+33*j),Color(.82,1,.89,1-u),3)
	if dark or charter==3:
		if charter==3 and not dark: box(0,0,640,360,Color("33225e55"))
		for j in 36:
			var q=Vector2((j*53)%640,45+(j*83)%254)
			box(q.x,q.y,2,2,Color(.78,.91,1,.52+.36*sin(time*2+j)))
	if companion and not room.get("duel",false):
		var q=shadow_pos()+Vector2(0,sin(time*4)*2)
		skipper(q,.69,captain,Color(.65,.89,1,.66))
		for j in 3: box(q.x-15+j*4,q.y+9+j*3,30-7*j,1,ICE)
func ripple(f):
	var q=f.p
	var rough=f.rough
	if rough and not f.has("sign_id") and not f.has("mirror"):
		for j in 8:
			var qx=q.x-22+j*6
			var qy=q.y-12-fmod(time*18+j*13,17)
			arc(Vector2(qx,qy),2+j%3,Color("9adfdabb"),1)
	if f.get("sign_id","")=="wreck":
		for j in 9:
			var dx=(j-4)*7
			var y=q.y+round(3*sin(time+j*.6)+dx*.23)
			var span=15-abs(j-4)*2
			box(q.x+dx-4,y-span*.5,8,span,Color("0a213cbb"))
			box(q.x+dx-3,y-span*.5,4,span-2,Color("b6865066"))
			box(q.x+dx-4,y-span*.5,7,2,Color("ffcf769a"))
		for j in 3:
			var glimmer=q+Vector2(j*21-22,-11+sin(time*2+j)*7)
			sparkle(glimmer,7+sin(time*4+j)*3,SUN)
			box(glimmer.x-2,glimmer.y-2,4,4,MILK)
	if f.get("sign_id","")=="hunter":
		for j in 26:
			var y=q.y+round(5*sin(time*3+j*.23))
			var span=round(11*sin(PI*float(j)/26.0)) if j<21 else (j-20)*2
			box(q.x-39+j*3,y-span,3,span*2,Color("041b35b3"))
		var pulse=fmod(time*.65,1)
		for j in 7:
			var dart=q+Vector2.from_angle(j*TAU/7)*pulse*58
			box(dart.x,dart.y,7,2,Color(ICE,1-pulse))
	if f.get("mirror",false):
		for j in 5: arc(q,14+5*j,LILAC,1,time+j,time+j+1.6)
	for j in (7 if rough else 3):
		var turn=time*(1.9 if rough else .78)+j*2.4
		var fin=q+Vector2(cos(turn)*(19+j*3),sin(turn)*9)
		box(fin.x-3,fin.y,7,2,Color("103550a0"))
		if sin(turn)>.5: box(fin.x-3,fin.y-1,4,1,ICE)
	draw_set_transform(q,0,Vector2(1,.43))
	for k in (3 if rough else 2):
		var u=fmod(time*.81+k*.37,1)
		arc(Vector2.ZERO,14+u*22,Color(.74,1,.91,1-u),2,.22,5.25)
	reset()
	for j in (7 if rough else 3):
		var t=fmod(j*.39+time,1)
		box(q.x-10+j*5,q.y-19*t,2,2,Color(.88,1,1,1-t))
	if mouse.distance_to(q)<38 and catch_id<0: arc(q,34,Color(SUN,.66),1.5)
func pincer(x,fade):
	at(x.round(),1.65)
	var edge=Color(Color("3a1733"),fade)
	var red=Color(Color("c53c49"),fade)
	var light=Color(Color("fc8450"),fade)
	var gold=Color(Color("ffe190"),fade)
	for k in 9:
		var w=10-abs(4-k)
		box(-w,-12+k,w*2,1,edge)
		box(-w+2,-12+k,w*2-4,1,red)
	box(-6,-13,12,3,light)
	box(-3,-12,5,2,gold)
	for side in [-1,1]:
		for i in 16:
			var dx=side*(10+int(sin(i*.26)*3)-maxi(0,i-10))
			var width=5-int(i/4)
			box(dx-width,i-7,2*width+1,2,edge)
			box(dx-width+1,i-7,2*width-1,1,red if side>0 else light)
			if i<11: box(dx+side*(width-1),i-7,1,1,gold)
			if i in [4,8,12]: box(dx-side*width-1,i-7,3,2,gold)
	reset()
func pixel_ray(a,b,c,size):
	var count=maxi(1,ceili(a.distance_to(b)/2))
	for j in count:
		var q=(a.lerp(b,j/float(count))*.5).round()*2
		box(q.x-size/2,q.y-size/2,size,size,c)
func lightning(q,height,u,hostile):
	var rim=Color("ff573e" if hostile else "2c93b2")
	var points=[0,-6,3,-8,6,0,8,-2,4,-6,3,0]
	for layer in [0,1,2]:
		var c=Color([rim,SUN if hostile else ICE,MILK][layer],(1-u)*(.43 if layer==0 else 1.0))
		if u>.65 and layer==0: continue
		var a=q
		for k in range(1,points.size()):
			var b=q+Vector2(points[k]*height/114.0,-height*k/11)
			pixel_ray(a,b,c,[10,6,2][layer])
			if k in [3,7] and layer>0:
				var side=-1 if k==3 else 1
				pixel_ray(b,b+Vector2(side*21,-16),c,4 if layer==1 else 2)
				pixel_ray(b+Vector2(side*21,-16),b+Vector2(side*16,-26),c,2)
			a=b
func breaker(q,u):
	for j in range(-13,14):
		var h=roundi(5+(1+sin(j*.39+u*3))*6+u*10)
		box(q.x+2*j,q.y-h,2,h,Color("23476e"))
		box(q.x+2*j,q.y-h,2,h*.72,Color("398899"))
		box(q.x+2*j,q.y-h,2,5,ICE)
		box(q.x+2*j,q.y-h-1,2,3,MILK)
func warning(h):
	var q=h.p.round()
	var u=clampf(1-h.t/h.life,0,1)
	var grab=counter>0 and h.t<=tune["parry"] and p.distance_to(q)<=238
	for j in range(-int(h.r),int(h.r),3):
		var w=floor(sqrt(maxf(0,h.r*h.r-j*j)))
		box(q.x-w,q.y+j,w*2,3,Color(.9,.15,.14,.09+.12*u))
	for j in 48:
		var a=Vector2.from_angle(j*TAU/48)
		var b=(q+a*h.r).round()
		var warm=SUN if grab else Color("ff7951")
		box(b.x-2,b.y-2,5,5,Color("70213d"))
		box(b.x-1,b.y-1,3,3,MILK if j/48.0<u else warm)
		if j%4==0:
			var v=(q+a*h.r*(1-u)).round()
			box(v.x-2,v.y-2,4,4,warm)
	if h.k=="storm":
		cloud(q-Vector2(0,59-u*24),.7)
		if h.t<.42: lightning(q-Vector2(0,13),24,.2,true)
		for j in 8:
			var v=q+Vector2(sin(j*17)*17,-fmod(37*j+clock*86,36))
			box(round(v.x),round(v.y),2,5,SUN)
	elif index==11 and zone==5: breaker(q,u)
	elif index==11 and zone==2:
		for side in [-1,1]:
			for k in range(-3,4):
				var y=q.y+side*(10+h.t*19+absi(k)*2)
				for j in 6: box(q.x+6*k+j*.5,y-side*j,6-j,2,MILK if j<4 else RED)
				box(q.x+6*k,y+side*2-2,6,4,Color("a93e52"))
	else: pincer(q-Vector2(0,13+40*minf(1,h.t/.36)),1.0)
	if grab:
		box(q.x-9,q.y-9,19,20,INK)
		box(q.x+4,q.y-7,3,13,SUN)
		box(q.x-5,q.y+4,10,3,SUN)
		box(q.x-6,q.y-1,3,7,SUN)
		box(q.x-6,q.y-2,6,3,SUN)
func impact(s):
	var q=s.p
	var u=clampf(1-s.t/.38,0,1)
	if s.k=="storm": lightning(q,124,u,true)
	elif index==11 and zone==5: breaker(q+Vector2(0,u*19),1-u)
	elif index==11 and zone==2:
		for j in [-1,1]: pixel_ray(q+Vector2(j*24,-16),q+Vector2(-j*24,16),Color(MILK,1-u),5)
	else: pincer(q-Vector2(0,7+u*21),1-u)
	for j in 32:
		var a=Vector2.from_angle(j*2.4)
		var v=(q+a*s.r*(.4+u)-Vector2(0,sin(u*PI)*(j%4)*6)).round()
		box(v.x-2,v.y-3,4,7,Color(RED if j%2 else ICE,1-u))
		box(v.x-2,v.y-4,4,3,Color(MILK,1-u))
func glyph(j,x,s=1.0):
	if rooms[j].kind=="渔场":
		draw_set_transform(x,0,Vector2(s,s*.55))
		for r in [6,11]: arc(Vector2.ZERO,r,ICE,2)
		reset()
		return
	if rooms[j].kind=="海战" and rooms[j].w!=9: return
	var keyname="moon" if rooms[j].w==9 else {"海战":"wave","精英":"fang","首领":"skull","鲸契":"tail","商店":"tent","宝藏":"box","秘境":"key","奇遇":"bottle"}[rooms[j].kind]
	paint("mark_"+keyname,x,s)
func channels():
	if inlet:
		cove()
		return
	for j in LINKS[index]:
		if not accessible(j): continue
		var d=MAP[j]-MAP[index]
		var x=gate(d)
		var c=RED if not room.clear else (SUN if not rooms[j].visited else ICE)
		for side in [-1,1]:
			var b=x+d.orthogonal()*30*side
			at(b)
			box(-6,3,13,4,INK)
			box(-4,-6,9,10,Color("bf5340"))
			box(-4,-3,9,3,MILK)
			box(-2,-10,5,5,c)
			dot(0,-9,6,Color(c,.22+.16*sin(clock*4)))
			reset()
		if j==12 and wake_zone==zone and room.clear:
			for k in 6:
				sparkle(x-d*(15+fmod(time*32+k*14,84)),3,ICE)
		if not room.clear:
			for k in range(-24,25,6):
				var b=x+d.orthogonal()*k
				box(b.x-2,b.y-2,4,4,RED)
		else:
			for k in 2:
				var v=x-d*(11+k*7-fmod(clock*13,7))
				for m in [-1,1]: line(v,v-d*4+d.orthogonal()*5*m,c,2)
			var t=x-d*(37 if d.x else 26)
			if d==Vector2.UP and room.kind in ["商店","鲸契"]: t=x+Vector2(62,1)
			glyph(j,t)
func marketplace():
	var whale=room.kind=="鲸契"
	if not whale and room.kind!="商店": return
	if whale:
		for k in 5:
			var r=58+fmod(clock*12+k*24,120)
			at(Vector2(320,118))
			draw_set_transform(Vector2(320,118),0,Vector2(1,.27))
			arc(Vector2.ZERO,r,Color(.85,.6,1,.18*(1-(r-58)/120)),2,.17,2.95)
			reset()
		paint("whale",Vector2(320,98+round(sin(clock)*3)),1.43)
		for j in 28:
			var x=Vector2(80+j*18,80+sin(j*14+clock*.4)*38)
			sparkle(x,1.9+sin(clock*2+j),LILAC)
	else:
		paint("shop",Vector2(320,82+round(sin(clock*1.7))),1)
		for d in [-1,1]:
			for j in 5:
				var x=Vector2(320+d*(60+j*36),58+round(sin(j*.8)*18))
				line(x,x+Vector2(d*36,round(sin((j+1)*.8)*18)-round(sin(j*.8)*18)),INK)
				draw_circle(x,13,Color(1,.68,.3,.13))
				box(x.x-3,x.y,7,9,RED)
				box(x.x-2,x.y+1,5,6,SUN)
	if room.used:
		hint(Vector2(320,242),"鲸群已收下誓言 · 驶离潮门")
		return
	var focus=nearby()
	for a in stalls:
		var x=a.p
		var near_ship=a==focus
		if a.p.distance_to(mouse)<30 and not focus: focus=a
		at(x)
		box(-25,2,50,14,Color("09173999"))
		for k in 3:
			box(-24,-5+k*5,48,5,Color("523248"))
			box(-23,-5+k*5,46,3,Color("bc764f") if not whale else Color("9465a7"))
		for m in [-21,19]: box(m,-7,3,18,SUN if a==focus else INK)
		if near_ship: arc(Vector2.ZERO,28,SUN,1)
		reset()
		var point=x+Vector2(0,-13+round(sin(clock*3+x.x)*2))
		if whale: merch(point,a.id,1.55)
		else: merch(point,a.id,1.35)
		var t=("押潮能上限" if a==stalls[0] else "献血 + 爪债") if whale else str(a.price)+" 金"
		var w=68 if whale else 40
		box(x.x-w*.5,x.y+14,w,16,INK)
		label(x.x,x.y+26,t,10,SUN if whale or gold>=a.price else RED,true)
	if focus:
		var q=focus.p
		var fee=("抵押 %d 格上限"%tune["pledge"] if focus==stalls[0] else "−2 血 · 猫爪需求 +%d"%tune["debt"]) if whale else "%d 金"%focus.price
		hint(Vector2(q.x,q.y-2),focus.desc+"   "+fee+("   E 交易" if nearby() else "   靠近购买"))
	elif ttl<=0:
		hint(Vector2(320,333),("鲸契  /  只可签一次" if whale else "灯火鱼市  /  靠近浮台或悬停查看")+"   ·   E 交易")
func minnow(x,id,under=false):
	var c=[ICE,Color("ff854f"),SUN,LILAC,Color("9defff"),Color("ff90a6"),Color("e7dafa")][id%7]
	var low=Color("105468") if under else INK
	at(x.round(),1.45 if under else 1.0)
	if id>=8:
		for j in range(2+id%5): box(-4+j*2,-6-j%3,2,5,PALETTE[id%6])
	if id==2:
		box(-6,-9,6,1,c)
		box(-8,-10,3,3,MILK)
	if id==3:
		for k in 7: box(k-4,k-8,3,16-2*k,c)
	if id==4:
		for k in 5: box(6+2*k,sin(k*1.5)*3,3,3,c)
	if id in [5,6]:
		if id==5: spiral(Vector2.ZERO,10)
		else:
			for k in [-5,0,5]: box(k,0,2,8,c)
			arc(Vector2.ZERO,6,c,5,PI,TAU)
		reset()
		return
	for j in 9:
		var w=[4,10,14,16,17,16,14,10,5][j]
		box(-w*.5,j-4,w,1,low)
		if j>0 and j<8: box(1-w*.5,j-4,w-2,1,c if j<5 else MILK)
	for j in 5:
		box(7+j,-1-j,2,3+j*2,low)
		if j>0: box(7+j,-j,1,j*2,c)
	box(-6,-2,3,3,INK)
	box(-6,-2,1,1,MILK)
	box(-1,-3,4,1,MILK)
	box(1,-6,4,2,c)
	reset()
func fish_view():
	for j in shoal.size():
		var x=shoal[j].p
		if catch_id>=0 and j!=catch_id: continue
		if catch_id<0: ripple(shoal[j])
		if j==catch_id:
			draw_circle(x,6,Color("123955aa"))
			var end=p.lerp(x,minf(1,dive_time*5 if diving else haul*4))
			if diving: end+=Vector2(14*sin(dive_time*9),5*sin(dive_time*18))
			var tip=p+p.direction_to(x)*23+Vector2(0,-3)
			var cord=PackedVector2Array([tip,(tip+end)*.5+Vector2(0,8*sin(haul*23)),end])
			draw_polyline(cord,INK,4)
			draw_polyline(cord,MILK,2)
			box(end.x-3,end.y-12,6,11,MILK)
			box(end.x-3,end.y-12,6,6,RED)
	if catch_id<0:
		if ttl<=0:
			var guide="钓鱼可以学新招，捞装备能用三钩拦弹   ·   只能选一处"
			for spot in shoal:
				if spot.p.distance_to(mouse)>40: continue
				if spot.get("sign_id","")=="wreck": guide="金属反光    捞起一件装备。空钩收线能射出三钩，拦截敌弹"
				elif spot.rough: guide="水下在冒泡    鱼饵能改变攻击，动静也会引来敌人"
				else: guide="平静水纹    挂上鱼饵改变攻击，也能把鱼留下来吃或卖"
			hint(Vector2(320,335),guide if inlet else "左键下钩")
		return
	if bite_hold:
		var x=shoal[catch_id].p
		var big=x+Vector2(71-32*minf(1,bite_age/1.6),12*sin(time*4))
		at(big,1+sin(time*6)*.04)
		if shoal[catch_id].get("sign_id","")=="wreck":
			for j in 4: sparkle(Vector2(-21+j*11,4*sin(j+time*4)),5,SUN)
		else: poly([-34,0,-24,-9,-9,-11,2,-19,1,-9,21,-3,33,-11,30,0,33,11,20,4,-8,10,-27,7],Color("062940bd"))
		reset()
		for j in 8:
			var ring=fmod(bite_age*1.7+j*.127,1)
			box(x.x-13+sin(j*7)*14,x.y-ring*28,3,3,Color(ICE,1-ring))
		box(137,248,366,61,INK)
		label(320,267,"线绷紧了！    左键收起    右键放深    E 放弃",12,MILK,true)
		label(320,287,"空格花 1 格保底放深    ·    直接放深可能脱钩" if energy>=50 else "放线失手会脱钩",11,SUN,true)
		box(149,298,342*(1-bite_age/2.6),2,ICE)
		return
	var t=deep_meter() if diving else minf(1,haul/1.16)
	var a=.36 if diving else tune["goldlow"]/1.16
	var b=.72 if diving else tune["goldhigh"]/1.16
	box(176,250,288,55,INK)
	box(194,283,252,7,Color("354862"))
	box(194+252*a,283,252*(b-a),7,SUN)
	box(192+252*t,279,4,15,MILK)
	if diving: box(194,298,252*maxf(0,1-dive_time/3.45),2,ICE)
	label(320,270,("金区点左键或空格  ·  已保底" if insured else "金区点左键或空格  ·  失手脱钩") if diving else ("自动收线" if config["自动收竿"] else "等鱼咬钩…"),11,MILK,true)
func cove():
	for j in 2:
		var x=Vector2(584,118+124*j)
		at(x)
		box(-15,5,30,6,INK)
		box(-10,-18,20,24,Color("65384a"))
		box(-7,-17,14,22,Color("cd8055"))
		box(-12,-22,24,6,INK)
		box(-6,-35,12,14,SUN)
		box(-3,-33,4,11,MILK)
		for i in 6: box(-2-i*2,-42+i,4+i*4,1,Color("9f3940"))
		draw_circle(Vector2(0,-28),17,Color(1,.73,.22,.21))
		reset()
	for i in 3:
		var q=Vector2(557+i*13+fmod(time*16,9),179)
		for j in [-1,1]: line(q-Vector2(5,6*j),q,SUN,2)
	if catch_id>=0: return
	box(486,198,119,20,INK)
	label(546,212,"E  出港",10,MILK,true)
	if not shoal and catch_flash<=0:
		hint(Vector2(320,332),"按住左键试钩    B 鱼舱    E 出港")
func terrain(rock):
	var x=rock.p
	var kind=rock.get("kind",0)
	if kind!=2:
		reef(x,rock.r)
		if kind==1:
			at(x)
			for k in [-1,0,1]:
				var y=-14+abs(k)*6
				for j in 6:
					box(k*10-j,y+j*2,2*j+2,2,Color("422738"))
					if j>0: box(k*10-j+1,y+j*2,2*j,2,Color("e17a46"))
				box(k*10,y+2,2,6,MILK)
			reset()
		return
	at(x)
	for j in range(-4,5):
		var h=8-abs(j)+j%2
		for k in h:
			var u=j*5+round(sin(clock*2+k*.6+j)*2)
			box(u-2,14-k*4,5,5,Color("0a4456"))
			box(u-1,13-k*4,3,4,Color("58b582") if k<h-1 else Color("cde780"))
	reset()
func pool_art(h):
	var safe=h.k=="ink"
	var active=not safe and h.life-h.t>=(.64 if h.k=="shock" else tune["oil"]) and not h.get("spent",false)
	var c=ICE if safe else (Color("ff594b") if active else Color("cf91ac"))
	if h.k=="shock":
		for j in 9:
			var a=Vector2.from_angle(j*TAU/9+time*.6)
			if screened(h.p,h.p+a*h.r): continue
			var b=h.p+a*h.r*.58+a.orthogonal()*sin(j+time*32)*11
			pixel_ray(h.p,b,c,2)
			pixel_ray(b,h.p+a*h.r,MILK if active else c,2)
	if h.k=="oil":
		for j in 12:
			var q=h.p+Vector2.from_angle(j*2.4+time)*h.r*(.4+.035*j)
			box(q.x-4,q.y-2,9,5,Color("842b59") if active else Color("90548366"))
	var r=h.r
	var n=16 if safe else 24
	for j in n:
		var a=Vector2.from_angle(TAU*j/n)
		var x=(h.p+a*r).round()
		if h.k=="shock" and screened(h.p,x): continue
		box(x.x-2,x.y-1,4,3,c)
		if j%3==0:
			var u=(h.p+a*(r*.62+sin(clock*3+j)*4)).round()
			box(u.x-3,u.y,7,2,Color(c,.72))
			box(u.x-1,u.y-2,2,2,c)
	if not safe:
		if h.k=="oil":
			for k in 5:
				var pos=h.p+Vector2.from_angle(k*2.4+time*.5)*r*.33
				box(pos.x-5,pos.y-3,10,6,Color("6329568c"))
				box(pos.x-3,pos.y-5,6,10,Color("772c6d68"))
		draw_circle(h.p,r,Color(.87,.12,.23,.12))
		for j in 4:
			var a=Vector2.from_angle(j*PI*.5)
			var x=h.p+a*(r-6)
			line(x+a.orthogonal()*4,x-a*4,c,2)
			line(x-a.orthogonal()*4,x-a*4,c,2)
func projectile(h):
	if "棘" in h.source or "回旋" in h.source or "毒牙" in h.source:
		var a=h.v.normalized()
		var q=h.p.round()
		for j in range(-4,5):
			var center=q+a*j*1.6
			var side=a.orthogonal()*(4-abs(j)*.82)
			line(center-side,center+side,Color("58172f"),4)
			line(center-side,center+side,RED,2)
		line(q-a*4,q+a*6,MILK,2)
		return
	if "气泡" in h.source:
		draw_circle(h.p,h.r,Color("872d56"))
		arc(h.p,h.r,RED,3)
		arc(h.p,h.r-3,MILK,2,PI,PI*1.5)
		return
	at(h.p.round(),h.r*.25)
	for k in 6:
		box(-k,-6+k,2*k+1,1,Color("591437"))
		box(-k,5-k,2*k+1,1,Color("591437"))
	for k in 5:
		box(-k,-5+k,2*k+1,1,Color("ff352f"))
		box(-k,4-k,2*k+1,1,Color("ff352f"))
	box(-2,-3,4,5,Color("ffac3c"))
	box(-1,-2,2,3,MILK)
	reset()
func tell(e):
	var a=e.p.direction_to(e.mark)
	var id=e.species
	if id in [2,7,6,9]:
		arc(e.mark if id in [6,9] else e.p,[77,87,41,32][[2,7,6,9].find(id)],RED,2)
		return
	if id in [0,4,5]:
		charge_art(e)
		return
	if id==1:
		spine_tell(e,8)
		return
	if id in [3,8,10,11]:
		muzzle(e)
		return

func shallows():
	# Broken caustics and submerged rock shelves, kept outside the casting lanes.
	for side in [-1,1]:
		for j in 27:
			var x=16+j*24
			var y=180+side*(134+12*sin(j*.71+zone))
			var col=Color("1131506b")
			for k in 5:
				box(x-14+k*2,y+side*k*6,35,7,col)
			for k in 3:
				box(x+sin(j*5+k)*6,y-side*k*3,10+k*3,2,Color("73d1bf66"))
			if j%4==0:
				for k in 6:
					var frond=Vector2(x+k*3,y)
					var tip=frond+Vector2(3*sin(time*2+k),-side*(5+k%3*5))
					line(frond,tip,Color("f27f6990") if zone%2==0 else Color("78d6aa88"),2)
					box(tip.x-1,tip.y-2,3,3,Color("ffdf98b0"))
	for j in 14:
		var phase=fmod(time*.11+j*.072,1)
		var x=phase*730-45
		var y=85+19*(j%11)+sin(phase*19+j)*7
		var direction=1 if j%2 else -1
		if direction<0: x=640-x
		box(x-4,y,10,3,Color("10355366"))
		box(x-6*direction,y-1,2,5,Color("10355366"))

func current_art(h):
	var c=Color("ff795b") if h.k=="whirl" else Color("5de6c5") if h.k=="pull" else Color("83b5fc")
	for arm in 3:
		for j in 9:
			var u=fmod(j/9.0+time*.9,1)
			var point=h.p+Vector2.from_angle(arm*TAU/3+u*2.65-time*1.55)*h.r*(1-u*.82)
			box(point.x-2,point.y-1,5,2,Color(c,.65))
			if j%3==0: box(point.x,point.y-2,3,1,Color(MILK,.64))
	for j in 6: arc(h.p,h.r,Color(c,.55),1,j*PI/3,j*PI/3+.44)
func wave_art(h):
	var radius=h.r*(1-h.t/h.life)
	var old=Vector2.INF
	for j in 49:
		var ray=h.v.rotated(-.73+1.46*j/48)
		var end=(h.p+ray*radius).round()
		if screened(h.p,end):
			old=Vector2.INF
			continue
		var tip=end+ray*round(3*sin(j*2.8+time*28))
		if old!=Vector2.INF:
			line(old,tip,Color("661037"),7)
			line(old,tip,RED,5)
			line(old,tip,MILK,2)
		if j%4==0: box(end.x-ray.x*9,end.y-ray.y*9,3,3,SUN)
		old=tip
func spine_tell(e,count):
	var a=e.p.direction_to(e.mark)
	for j in count:
		var v=a.rotated(TAU*j/count)
		var end=e.p+v*(e.r+18-12*e.t)
		pixel_ray(e.p+v*e.r,end,RED,4)
		box(end.x-2,end.y-2,4,4,MILK)
func muzzle(e):
	var a=e.p.direction_to(e.mark)
	var x=e.p+a*(e.r+5)
	for j in 5:
		var q=x+Vector2.from_angle(j*TAU/5+time*5)*(5+13*e.t)
		box(q.x-2,q.y-2,4,4,RED)
	sparkle(x,5+2*sin(time*21),SUN)
func charge_art(e):
	var a=e.p.direction_to(e.mark)
	var reach={0:56,6:177,11:208,14:242}.get(e.i,130)
	if e.has("species"): reach={0:95,4:190,5:124}.get(e.species,reach)
	var end=e.p
	for d in range(8,reach,5):
		if protected_by_reef(e.p+a*d,e.r): break
		end=e.p+a*d
	for j in 3:
		var pos=e.p.lerp(end,fmod(j*.333+time*1.8,1))
		for side in [-1,1]:
			var wing=pos-a*7+a.orthogonal()*side*6
			pixel_ray(wing,pos,Color("741c33"),5)
			pixel_ray(wing,pos,Color("ff925b"),2)
	for side in [-1,1]:
		var offset=a.orthogonal()*side*(e.r+4)
		line(e.p+offset,end+offset,Color(RED,.45),2)

func wall_art(h):
	var side=signf(h.v.x)
	var charging=h.life-h.t<=.88
	var x=h.p.x
	if x<0 or x>640: return
	for y in range(42,313,4):
		if wave_safe(h,Vector2(x,y)): continue
		var ripple=round(4*sin(y*.15+clock*11))
		var front=x+ripple
		var width=12+round(5*sin(y*.21+time*6)+5*cos(y*.12-time*9))
		for j in 6:
			var dx=round(3+width*j*.34)
			box(front-side*dx-3,y,6,4,Color(.07,.19,.39,.78-j*.1))
			if j==1 or (y/4+j)%5==0:
				box(front-side*dx-2,y,5,2,Color("58c2d2ad"))
		if y%20==2:
			for k in 5:
				var crest=front-side*(5+k*3)
				box(crest,y+round(sin(k*.92)*6),4,3,Color("b4f3eb"))
		box(front-5,y,11,4,Color("801f42"))
		box(front-3,y,7,4,Color("ff774e"))
		box(front-1,y,3,3,MILK)
		var foam=front-side*(9+4*sin(clock*16+y))
		box(foam,y,4,2,RED)
	for k in [-1,1]:
		var edge=h.p+Vector2(0,k*h.r)
		for j in 4:
			var pt=edge+Vector2(side*(10+j*12),0)
			box(pt.x-3,pt.y,6,2,ICE)
	if charging:
		for y in range(58,310,37):
			if wave_safe(h,Vector2(x,y)): continue
			var q=Vector2(x+side*(13+fmod(clock*40,28)),y)
			for k in [-1,1]: pixel_ray(q,q+Vector2(-side*6,k*5),RED,3)
		hint(Vector2(320,112),"巨浪将至   穿过缺口，或躲到礁石背后")
