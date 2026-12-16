extends "voyage.gd"
const INK=Color("102c40")
const MILK=Color("fff0c9")
const SUN=Color("ffc66c")
const ICE=Color("7be4cc")
const RED=Color("ff7865")
const LILAC=Color("cdadff")
const PALETTE=[ICE,RED,SUN,LILAC,Color("ffa87b"),Color("9cd6ff")]
var font=preload("res://assets/fusion/fusion-pixel-12px-proportional-zh_hans.ttf")
var atlas=preload("pixels.gd").new()
func stamp(i,x,scale_px,dim=false,step=1,tint=Color.WHITE,flip=false):
	var tex=atlas.sprite(i,dim,step)
	var size=tex.get_size()*scale_px
	draw_texture_rect(tex,Rect2((x-size*.5).round(),Vector2(-size.x if flip else size.x,size.y)),false,tint)
var folio=preload("folio.gd").new()
func paint(id,x,s=1.0,col=Color.WHITE,flip=false):
	var tex=folio.get_art(id)
	var size=tex.get_size()*s
	draw_texture_rect(tex,Rect2((x-size*.5).round(),Vector2(-size.x if flip else size.x,size.y)),false,col)
func reef(x,r):
	paint("reef"+str(int(x.x)%3),x,r/26.0)
func merch(x,id,s=1.0):
	if id==-5:
		at(x,s)
		for j in [-1,0,1]:
			box(j*6-2,-8+abs(j)*2,5,5,INK)
			box(j*6-1,-7+abs(j)*2,3,3,MILK)
		for j in 8:
			var w=8-absi(j-5)
			box(-w,j-1,w*2,2,INK)
			box(1-w,j,w*2-2,1,SUN)
		reset()
		return
	if id>=32:
		var n=id-32
		var color=[ICE,SUN,LILAC,RED,Color("98bff4"),Color("fcab78")][n/6]
		at(x.round(),s)
		for j in range(-10,11):
			var w=mini(10,15-abs(j))
			box(-w,j,w*2,1,Color("10192d"))
			box(-w+1,j,w*2-2,1,color if abs(j)==9 else Color("31405b"))
		for j in range(-6,7):
			var r=roundi(sqrt(36-j*j))
			match n%6:
				0: box(-r,j,2*r+1,1,color); box(-r+2,j,maxi(1,r-1),1,INK)
				1: box(-j-2,j,4,1,color); box(j,j,2,1,MILK)
				2: box(-5,j,2,1,color); box(4,j,2,1,color); box(-5,abs(j),10,1,color)
				3: box(-r,j,2,1,color); box(r,j,2,1,color); box(-1,j/2,2,1,MILK)
				4: box(-6,j,12-abs(j),1,color if j%3 else INK)
				5: box(-6+abs(j),j,13-2*abs(j),1,color)
		for k in 1+n/6: box(-8+3*k,7,2,2,MILK)
		reset()
		return
	if id in [29,30,31]:
		at(x.round(),s)
		if id==31:
			for j in 15:
				var w=7-absi(j-7)
				box(-w,j-10,2*w+1,1,INK)
				if w>1:
					box(-w+1,j-10,w-1,1,ICE)
					box(0,j-10,w,1,LILAC)
			box(0,4,2,4,MILK)
			box(2,7,3,2,SUN)
		else:
			box(-2,-10,5,4,INK)
			for j in 10:
				var w=5 if id==29 else 2+int(j*.5)
				box(-w-1,j-6,2*w+3,1,INK)
				box(-w,j-6,2*w+1,1,Color("c46942") if id==30 else Color("478f97"))
				box(-w+1,j-6,2,1,SUN)
			box(-8,4,17,3,INK)
			box(-7,4,15,1,SUN)
			box(-1,7,3,2,SUN)
			if id==29: sparkle(Vector2(1,-1),5,MILK)
		reset()
		return
	if id in [26,27,28]:
		at(x.round(),s)
		if id==26:
			for j in 8:
				box(3-j,-11+2*j,5,6,INK)
				box(4-j,-10+2*j,2,5,SUN)
			box(-6,5,10,4,INK)
			box(-5,5,8,2,ICE)
			box(-4,-5,11,3,ICE)
			box(-2,-7,2,7,MILK)
		elif id==27:
			for j in 8:
				box(-10+j,j-6,17-2*j,8,INK)
				box(-9+j,j-5,15-2*j,5,Color("d56861"))
			for j in 14:
				var b=Vector2.from_angle(j*.49)*(8-j*.42)
				box(b.x-2,b.y-3,4,3,SUN if j<7 else MILK)
		else:
			for j in 9:
				var k=absi(4-j)
				box(-9+k,j*2-9,18-k*2,2,INK)
				box(-8+k,j*2-9,15-k*2,2,LILAC)
				box(-4+k,j*2-9,12-k*2,2,INK)
			sparkle(Vector2(4,-3),5,MILK)
		reset()
		return
	if id==25:
		at(x,s)
		box(-9,-10,18,20,INK)
		box(-8,-9,16,18,Color("ae583f"))
		for j in [-7,-2,3]: box(j,-9,2,18,Color("eb954f"))
		for j in [-7,4]: box(-9,j,18,3,SUN)
		box(-4,-2,8,4,MILK)
		box(3,-3,2,6,MILK)
		box(-3,-1,2,2,INK)
		reset()
		return
	paint("item"+str(id),x,s)
var mouse=Vector2.ZERO
func box(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),c)
func dot(x,y,r,c):
	draw_circle(Vector2(x,y),r,c)
func line(a,b,c,w=1):
	draw_line(a,b,c,w)
func arc(x,r,c,w=1,a=0.0,b=TAU):
	draw_arc(x,r,a,b,clampi(int(r*.7),10,36),c,w)
func poly(a,c):
	var pts=PackedVector2Array()
	for i in range(0,a.size(),2): pts.append(Vector2(a[i],a[i+1]))
	draw_colored_polygon(pts,c)
func at(x,s=1.0,a=0.0):
	draw_set_transform(x,a,Vector2.ONE*s)
func reset():
	at(Vector2.ZERO)
func label(x,y,t,size=11,c=MILK,center=false):
	var q=Vector2(x,y).round()
	if size>=10 and size<=14: size=12
	if center: q.x-=font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x*.5
	draw_string(font,q,t,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)
func sparkle(x,r,c):
	at(x,r)
	poly([0,-1,.2,-.2,.72,0,.2,.2,0,1,-.2,.2,-.72,0,-.2,-.2],c)
	reset()
func sea(menu=false):
	var night=(zone in [1,3,4,5] or dark) and not menu
	var market=not menu and mode!="dock" and room.get("kind")=="商店"
	var abyss=not menu and room.get("kind")=="鲸契"
	if menu: paint("sound0",CENTER)
	else: painted_tide()
	if dark: box(0,0,640,360,Color("150d3e66"))
	if market: box(0,0,640,360,Color("65384647"))
	if abyss: box(0,0,640,360,Color("411445cb"))
	for i in 135:
		var x=fmod(i*119.7+clock*(3+i%6),680)-20
		var y=fmod(i*73.21,360)+sin(clock*1.4+i)*2
		var a=sin(i*2.7+clock)
		box(round(x),round(y),3+i%12,1,Color(.76,1,1,.05+.17*maxf(a,0)))
		if i%7==0: box(x-5,y+1,6,1,Color(.8,1,1,.18))
	for i in 4:
		var pos=Vector2(15 if i in [0,3] else 625,31 if i<2 else 328)
		at(pos,1,PI*.5*i)
		paint("bank"+str((i+index)%3),Vector2.ZERO,1.35,Color(.56,.56,.88) if night or abyss else Color.WHITE)
		reset()
	if night and zone==5:
		for j in 78:
			var x=Vector2(fmod(j*97+10000-clock*59,640),fmod(j*173+clock*223,360))
			line(x,x+Vector2(-3,8),Color(.6,.85,1,.23))
func boat(x,s=1.0):
	var b=sin(clock*2.8)
	if mode!="sink":
		var q=x+Vector2(0,round(b*1.4))
		var tint=Color(1,1,1,.5) if damage_time>0 and inv>0 and int(clock*15)%2 and s==1 else Color.WHITE
		skipper(q,s*.87,captain,tint)
		at(q.round(),s)
		for j in 6:
			var w=15-j
			box(-w,3+j,2*w,1,[INK,SUN,Color("a6523e"),Color("733955"),Color("513054"),INK][j])
		for j in [-8,0,8]: box(j-1,5,3,2,ICE)
		box(-7,9,16,1,Color("71d5c5"))
		reset()
		if target: label(q.x+8,q.y-17,"!",13,SUN)
		return
	at(x+Vector2(0,b*1.4),s,b*.04+vel.x*.0006)
	arc(Vector2(0,7),12,Color(0,.1,.22,.36),5,0,PI)
	poly([-16,-4,16,-4,12,7,5,11,-9,10,-15,4],INK)
	poly([-14,-2,14,-2,10,6,3,9,-8,8,-13,4],Color("ad5041"))
	box(-11,3,22,2,Color("ef8255"))
	poly([-16,-4,-9,-8,10,-8,16,-4,12,0,-11,0],SUN)
	box(-11,-5,22,3,Color("754334"))
	box(-16,-2,31,2,MILK)
	for j in 3: box(-8+j*7,4,3,2,INK)
	line(Vector2(-11,-5),Vector2(-11,-22),INK,1.4)
	poly([-11,-22,-21,-21+b,-17,-18+b,-21,-15+b,-11,-16],RED)
	dot(-11,-22,1,SUN)
	if mode=="sink": at(x+Vector2(0,-age*24),s,b*.2)
	var happy=target or freeze>0 or enemies.any(func(e):return e.open>0)
	var off=-2 if happy else 0
	box(-5,-9,11,7,MILK)
	poly([-7,-8,-7,-18,-2,-15,2,-15,6,-18,6,-7,3,-5,-4,-5],INK)
	poly([-6,-8,-6,-17,-2,-14,2,-14,5,-17,5,-8,3,-6,-4,-6],MILK)
	box(-5,-14,4,3,SUN)
	for j in [-4,2]: box(j,-11+off,1.6,1 if fmod(clock,4)<.19 else 2,INK)
	box(-1,-9,1.5,1,RED)
	box(-5,-5,10,2,Color("198483"))
	box(3,-5,6+b*2,1,ICE)
	reset()
func icon(x,i,r=10):
	if i==10:
		paint("1_0",x,r*.045)
		return
	if i>=11:
		merch(x,i-10,r/12.0)
		return
	var c=PALETTE[i%6]
	at(x,r/10.0)
	dot(0,0,10,INK)
	arc(Vector2.ZERO,9,c)
	if i<10:
		match i:
			0: poly([-1,-7,5,-7,0,-1,5,-1,-4,7,-1,1,-5,1],SUN)
			1: poly([-6,-5,5,-5,-2,7],MILK)
			2:
				poly([-6,-4,0,-7,6,-4,5,3,0,7,-5,3],SUN)
				line(Vector2(0,-5),Vector2(0,5),INK)
			3:
				dot(0,1,5,LILAC)
				poly([0,-7,4,0,-4,0],LILAC)
			4:
				for j in 5: line(Vector2.ZERO,Vector2.from_angle(j*TAU/5-1.57)*7,RED,3)
			5:
				arc(Vector2.ZERO,5,ICE,3,PI,TAU)
				for j in [-4,0,4]: line(Vector2(j,0),Vector2(j+1,5),MILK)
			6: poly([-6,-6,0,0,6,-6,5,4,0,7,-5,4],RED)
			7:
				for j in 3: arc(Vector2.ZERO,2+j*2,LILAC,1,j*2,j*2+4)
			8:
				dot(0,-3,4,LILAC)
				box(-6,-3,12,4,LILAC)
				line(Vector2(2,1),Vector2(-2,6),SUN,2)
			9:
				dot(0,0,6,MILK)
				dot(3,-2,5,INK)
		reset()
		return
	var n=3+int(i/6)%5
	for j in n:
		var a=Vector2.from_angle(TAU*j/n+i*.63)
		line(a*2,a*6,c,2)
		dot(a.x*6,a.y*6,1.25,MILK)
	dot(0,0,2.5,c)
	reset()
func beast(e):
	var i=e.i
	var k=[0,1,2,3,4,5,6,7,2,3,4,3,5,5,6,4,5][i]
	var b=sin(time*5+e.p.x*.02)
	var x=e.p+Vector2(0,round(b*1.8))
	var s=3.8 if i>=11 else (2.55 if i>=8 else (1 if e.r<10 else 1.75))
	var step=roundi(b)+1
	var tint=Color.WHITE*(1+config["闪光"]*.024) if e.flash>0 else Color.WHITE
	if e.born>.12 and intro<=0: tint.a=.65
	box(x.x-e.r,x.y+e.r*.58,2*e.r,4,Color("08284084"))
	if i==1 and e.t<tune["warn"]: s+=.55*(1-e.t/tune["warn"])
	if k==7: at(x,1,time*.9)
	if e.lost>=0: tint*=Color(.59,.64,.78)
	if i>=11:
		var windup=clampf(1-e.t/tune["warn"],0,1)
		x-=e.p.direction_to(e.mark)*round(windup*5)
		regalia(x,i,windup,phase(e),e.lost)
	if e.has("species"): marine(x,e.species,1,tint,p.x>x.x)
	elif i>=13: portrait(x,i,1,tint,e.lost)
	elif i==11: paint("wreck1" if e.lost==2 else "wreck0",x,1,tint)
	elif i==12: paint("abyss"+str(int(time*4)%2),x,1,tint)
	else: paint(str(k)+"_"+str(step-1),Vector2.ZERO if k==7 else x,s*.59,tint,k in [0,2,6] and p.x>x.x)
	reset()
	if not e.has("species") and k==3 and i!=11 and e.lost!=2: stamp(9,x-Vector2(0,4*s),s*.94)
	if i in [9,11] and e.lost!=6:
		stamp(12,x+Vector2(-e.r-5,-7+b*4),s*.87,false,1,tint)
	if not e.has("species") and k==2 and e.lost<0:
		at(x+Vector2(0,-9),1.1)
		poly([-1,-8,6,-8,1,-2,6,-2,-4,7,-1,1,-6,1],SUN)
		reset()
	if i==12:
		if e.lost!=8 and not sky&1: cloud(x-Vector2(0,37),.58)
		if e.lost!=7: arc(x,36,LILAC,2,clock,clock+4)
	if i>=8 and i<=10:
		for j in [-1,0,1]: sparkle(x+Vector2(10*j,-21+abs(j)*4),3,SUN)
	if i>=11:
		for j in phase(e): sparkle(x+Vector2(-9+j*18,29),4,RED)
	if i in [8,9,10]: arc(e.p,e.r+6,SUN,1,time,time+2)
	if e.stun>0: sparkle(x-Vector2(0,e.r+8),6,SUN)
	if e.i<11 and e.h<e.get("max_hp",LIFE[e.i]):
		box(x.x-11,x.y+e.r+5,22,3,INK)
		box(x.x-10,x.y+e.r+6,20*e.h/e.get("max_hp",LIFE[e.i]),1.5,RED)
	var point=x-Vector2(0,e.r+13)
	if parts_for(i) and e.lost<0 and e.open>0:
		arc(point,4,SUN,2,0,PI)
		line(point+Vector2(4,0),point+Vector2(4,-6),SUN,2)
		arc(x,e.r+6+sin(time*9),SUN)
	elif i<8 and e.stun<=0 and e.resist<=0:
		arc(point,2.5,MILK,1,0,PI)
		line(point+Vector2(2.5,0),point+Vector2(2.5,-4),MILK)

func cloud(x,s):
	at(x.round(),s)
	for j in range(-15,16):
		var h=roundi(max(4,12-abs(j+9)*1.4,19-abs(j)*1.4,11-abs(j-10)*1.35))
		var y=8-h
		box(j*2,y-2,2,h+4,Color("171930"))
		box(j*2,y,2,h,Color("504472"))
		box(j*2,y,2,3,Color("b7aad2"))
		box(j*2,3-abs(j)%3,2,5,Color("383053"))
	for j in 12:
		var u=-j if j<6 else 7-j
		box(u-3,7+j*2,7,2,SUN)
		box(u-1,7+j*2,3,2,MILK)
	reset()
func skipper(q,s,id,tint=Color.WHITE):
	paint("pilot"+str(int(fmod(clock,4.0)<.18)),q,s,tint*[Color.WHITE,Color("ffc595"),Color("adeeff")][id])
	if id==0: return
	at(q,s)
	var shade=Color("221935")*tint
	if id==1:
		# 铜铃的潜水盔和双侧铆钉
		box(-10,-17,20,9,shade)
		box(-7,-20,14,4,shade)
		box(-8,-16,16,7,Color("cb5c2d")*tint)
		box(-6,-19,12,6,Color("f6943f")*tint)
		box(-4,-18,6,2,MILK*tint)
		box(-11,-12,22,2,SUN*tint)
		for side in [-1,1]:
			box(side*10-2,-11,5,7,shade)
			box(side*10-1,-10,3,4,SUN*tint)
		box(-4,-17,8,8,shade)
		box(-3,-16,6,6,ICE*tint)
		box(-2,-16,3,3,MILK*tint)
	else:
		# 夜航的高帽、月牙和风巾
		for j in 7:
			var x=-10+j*2
			box(x,-11-2*j,21-2*j,3,shade)
			box(x+2,-11-2*j,17-2*j,2,Color("644693")*tint)
		box(-12,-11,25,3,shade)
		box(-10,-11,21,2,LILAC*tint)
		box(-1,-17,5,5,SUN*tint)
		box(1,-18,4,4,shade)
		for j in 6: box(-9-j*3,-3+round(sin(clock*6+j)*1.5),4,3,ICE*tint)
	reset()
# Broken horizontal brush clusters. One cached canvas for each sea.
var waters={}
const RAMPS=[
	["113151","17546a","1a6978","23848a","44a196","91c5a2","f3cc90"],
	["221e45","353061","44416e","615172","a06779","eb9171","ffcf83"],
	["193247","24495b","296173","427f80","84a484","e4b676","ffe1a2"],
	["131938","202854","2c396b","38527b","59598b","b07fa2","f6b4b4"],
	["10192e","122c46","143d55","235568","20787b","6fbd99","d0e9b4"],
	["111532","202343","28395c","384c74","546488","9698ba","ebc6c4"]]
func painted_tide():
	if not waters.has(zone):
		var img=Image.create(320,180,false,Image.FORMAT_RGB8)
		var ramp=RAMPS[zone].map(func(h):return Color(h))
		var dice=RandomNumberGenerator.new()
		dice.seed=431+zone*113
		img.fill(ramp[1])
		for n in 14500:
			var x=dice.randi_range(0,319)
			var y=dice.randi_range(0,179)
			var light=absf(x-85-zone*21-11*sin(y*.14+zone)-7*cos(y*.25))
			var glint=maxf(0,1-light/(17+y*.21))
			var coast=maxf(0,1-minf(minf(x,320-x),minf(y,180-y)*1.7)/39)
			var v=1.87+.43*sin(y*.23+sin(x*.053+zone)*2)+.31*cos(x*.07+y*.095)+glint*1.2+coast*1.7
			var w=dice.randi_range(4,18) if n<8700 else dice.randi_range(1,8)
			var h=dice.randi_range(2,5) if n<8700 else 1
			if n>12500: v+=dice.randf_range(-.85,.94)+glint*1.8
			var c=ramp[clampi(roundi(v),0,6)]
			img.fill_rect(Rect2i(x,y,w,h),c)
			if n<8700: img.fill_rect(Rect2i(x+3,y-1,w/2,h+2),c)
		waters[zone]=ImageTexture.create_from_image(img)
	draw_texture_rect(waters[zone],Rect2(0,0,640,360),false)
	for j in 59:
		var y=fmod(j*21.31,164)
		var x=85+zone*21+11*sin(y*.14+zone)+7*cos(y*.25)+sin(j*45+clock*.4)*14
		box(2*round(x),2*round(y),2*(j%6+1),2,Color(Color(RAMPS[zone][6]),.16+.15*sin(clock*2+j)))
func portrait(x,id,sz=1.0,tint=Color.WHITE,lost=-1):
	at(x.round(),sz*2)
	var shade=Color("131635")*tint
	var a=Color(["8e3963","28406a","572968","124565"][id-13])*tint
	var b=Color(["e56e6c","377797","a45394","228988"][id-13])*tint
	var c=Color(["ffc27f","8be0ce","eb94a3","82c68a"][id-13])*tint
	var shine=Color("fff2bd")*tint
	var beat=roundi(2*sin(clock*4))
	if id==14:
		sawfish(shade,b,c,shine,beat,lost)
		reset()
		return
	if id==16:
		for i in 52:
			var v=i/51.0
			var angle=v*TAU*1.3+clock*.7
			var q=(Vector2.from_angle(angle)*(31-v*12)*Vector2(1,.79)).round()
			var r=2+roundi(v*4)
			box(q.x-r-1,q.y-r-1,r*2+2,r*2+2,shade)
			box(q.x-r,q.y-r,r*2,r*2,a if i%4 else c)
			box(q.x-r+1,q.y-r,r*2-2,r,b)
			box(q.x-r+1,q.y-r,r,1,c)
			if i%5==0: box(q.x,q.y-2,2,2,shine)
	if id==13:
		for i in range(-3,4):
			for j in 21:
				var q=Vector2(4*i+roundi(3*sin(j*.32+clock*3+i)),6+j+beat)
				box(q.x-1,q.y,3,2,shade)
				box(q.x,q.y,1,1,c if j%4 else shine)
	if id==15:
		for side in [-1,1]:
			for i in 22:
				var v=Vector2(side*(15+i*.65),-13+sin(i*.27+clock*2)*6)
				box(v.x-1,v.y,3,19-i*.4,shade)
				box(v.x-1,v.y,2,16-i*.4,b if i%5 else c)
				box(v.x-1,v.y,2,2,shine)
				if i%6==0: box(v.x-1,v.y+20-i*.4,3,4,SUN)
	# Pendant veil, dorsal blade, theatre curtains, spiral fins.
	for side in [-1,1]:
		for j in 13:
			var w=roundi(7*sin(j*PI/13))
			var y=j-9
			var u=side*(12+j)
			if id==13:
				u=side*(5+j%3*5+roundi(2*sin(clock*4+j*.42)))
				y=6+j+beat
				w=2
			elif id==15: y=6+roundi(8*sin(j*.37+clock))+j/3
			else: y=-10+j*2+beat
			box(u-2,y-w,4,2*w+2,shade)
			box(u-1,y-w+1,2,w*2,b if j<9 else c)
			if j%3==0: box(u-1,y-w,2,2,shine)
	for j in range(-16,16):
		var w=roundi(sqrt(256-j*j))
		if id==13: w=roundi(sqrt(324-mini(324,(j+1)*(j+1)))) if j<=3 else 13-j/2
		if id==15: w=16-maxi(0,j-3)
		box(-w-1,j,2*w+3,2,shade)
		box(-w,j,2*w+1,1,b if j<2 else a)
		box(-w,j,2+int(j<0)*2,1,c)
		if w>6: box(w-4,j,4,1,a)
		if j%5==0 and w>6: box(-w+4,j,4,1,shine)
	if id==13:
		for j in 9:
			box(-17+4*j,2+int(j%2),3,4,c)
			box(-17+4*j,7+int(j%2),3,1,shine)
		for j in 7:
			box(-3,-23+j,7,1,shade)
			box(-2,-22+j,5,1,shine if j<4 else SUN)
	elif id==15:
		for side in [-1,1]:
			for j in 17:
				var w=mini(j+2,17-j)
				box(side*(9-j/3)-w,-10+j,2*w,1,shine if j<11 else c)
				box(side*(12+j/3)-1,-8-j/2,3,2,SUN)
		box(-2,7,5,2,SUN)
	else:
		for j in 85:
			var q=(Vector2.from_angle(clock+j*.167)*(2+.155*j)).round()
			box(q.x-1,q.y-1,3,3,c if j<62 else shine)
	for side in [-1,1]:
		var u=side*7
		box(u-4,-5,9,5,shade)
		box(u-2,-4,5,3,RED if id==15 else SUN)
		box(u-1,-4,2,3,shade)
		box(u-2,-4,2,1,shine)
		for j in 7: box(u+side*(j-3),-5-j/2,2,2,shade)
	if lost<0:
		for j in 5: box(-j/2,-13+j,j+1,1,shine if j<3 else SUN)
	reset()

func sawfish(shade,b,c,shine,beat,lost):
	# Broken mast and a notched sail breaking the water
	for j in 18:
		box(5-j,-22+j,j+4,1,shade)
		if j>1 and j not in [6,11]: box(7-j,-22+j,j,1,b if j>9 else c)
	for j in 22:
		var h=absi(11-j)
		box(17+j/2,j-11+beat,h+2,2,shade)
		box(18+j/2,j-11+beat,h,1,b if j%6 else c)
	for j in range(-10,12):
		var w=22-absi(j)
		box(-w-3,j,w*2+3,2,shade)
		box(-w-2,j,w*2+1,1,b if j<1 else c)
		if j<0: box(-w-2,j,4,1,shine)
	var gap=5+beat
	for j in range(-21,7):
		var h=roundi(gap*(7-j)/28.0)
		box(j,3-h,1,2*h+1,shade)
		if lost!=1 and j%4==0:
			box(j,3-h,2,3,shine)
			box(j,2+h,2,2,shine)
	box(-12,-7,9,4,shade)
	box(-11,-6,6,2,RED)
	box(-11,-6,2,2,shine)
	for j in 3:
		box(5+3*j,-5,1,8,shade)
		box(4+3*j,-4,1,4,c)
	for j in 5:
		box(-30+j*4,10+absi(2-j),7,2,shine)
func marine(q,n,z,tint,flip=false):
	draw_set_transform(q.round(),0,Vector2(-z if flip else z,z))
	var rim=Color("16172f")*tint
	var hue=[ICE,SUN,LILAC,RED,Color("72c4de"),Color("c792ad")][n/2]*tint
	var beat=roundi(sin(clock*6+n)*2)
	var w=[10,8,11,9,12,12,8,9,9,10,14,13][n]
	for j in range(-w,w+1):
		var r=roundi(sqrt(1.0-j*j/float(w*w))*[5,8,7,5,4,6,8,9,7,9,7,3][n])
		var y=roundi(3*sin(j*.38+clock*5)) if n==11 else 0
		box(j,y-r-1,1,r*2+3,rim)
		box(j,y-r,1,r*2+1,hue.darkened(.34))
		box(j,y-r,1,r+1,hue)
		if j<1: box(j,y-r,1,2,MILK)
		if j%4==0: box(j,y-r+2,1,3,rim)
	if n in [0,2,10]:
		for signum_y in [-1,1]:
			for k in 10:
				box(k-2,signum_y*(5+k*.8+beat),11-k,2,hue)
				box(k-2,signum_y*(6+k*.8+beat),2,1,MILK)
	if n in [1,8]:
		for k in 12:
			var a=Vector2.from_angle(k*TAU/12)
			for t in 6:
				var v=(a*(7+t)).round()
				box(v.x,v.y,2,2,RED if t<4 else MILK)
	if n==3: box(-14,2,10,5,RED); box(-14,2,4,2,MILK)
	if n==4: box(-20,0,13,2,MILK)
	if n==5: box(-12,-10,5,20,hue)
	if n==6:
		for j in 4: box(4,3*j-5,8+beat+j%2*3,2,hue)
	if n==7:
		for j in 40:
			var v=(Vector2.from_angle(j*.28)*j*.17).round()
			box(v.x,v.y,2,2,MILK)
	if n==9: box(-4,-15,2,8,rim); box(-12,-15,9,2,rim); box(-14,-16,5,5,SUN)
	if n in [0,4,5,11]:
		for j in 5: box(w+j-2,-j+beat,2,2*j+1,hue)
	box(-w+2,-4,5,5,rim)
	box(-w+3,-3,3,2,RED)
	box(-w+3,-3,1,1,MILK)
	reset()

func regalia(q,id,w,stage,lost):
	var ink=Color("11152d")
	var glint=[Color("f2ad60"),Color("ffe69b"),Color("f98c71")][stage]
	var beat=clock*3
	for side in [-1,1]:
		match id:
			11:
				if lost==6: continue
				for j in 14:
					var v=(q+Vector2(side*(24+j*1.8),13-2*j-w*j)).round()
					box(v.x-4,v.y-4,9,8,ink)
					box(v.x-3,v.y-3,6,6,RED if j%4 else glint)
				for j in 11:
					var v=q+Vector2(side*(47+j),-14-w*14-j*2)
					box(v.x-6,v.y,12-j,3,RED)
					box(v.x-5,v.y,3,2,glint)
			13:
				if lost==5: continue
				for branch in 3:
					for j in 18:
						var v=(q+Vector2(side*(25+branch*7+5*sin(j*.37+beat+branch)),2+j*2+sin(beat+branch)*5-w*j)).round()
						box(v.x-2,v.y,5,4,ink)
						box(v.x-1,v.y,3,3,glint if (j+int(clock*9))%7==0 else Color("ed857e"))
			14:
				for j in 14:
					var v=q+Vector2(13+j*2,side*(7+j*1.3+sin(beat)*3))
					box(v.x,v.y,3,side*0+5,ink)
					box(v.x,v.y,2,3,glint)
			15:
				for j in 21:
					var v=(q+Vector2(side*(20+1.8*j),6+sin(j*.25+beat)*10+j*1.2)).round()
					box(v.x-4,v.y-5,8,10,ink)
					box(v.x-3,v.y-4,6,7,Color("ac5684"))
					if j%3==0: box(v.x-2,v.y+2,4,3,glint)
			16:
				for j in 14:
					var v=(q+Vector2(side*(14+2*j),-20-j*1.9)).round()
					box(v.x-3,v.y,7,6,ink)
					box(v.x-2,v.y,4,4,glint)
					if j%4==0: box(v.x,v.y-6,2,7,glint)
			12:
				for j in 24:
					var v=(q+Vector2(side*(19+2*j),-10+sin(beat+j*.24)*6-j*.68)).round()
					var h=roundi((24-j)*1.5*(1+w*.35))
					box(v.x-2,v.y-h,5,h+8,ink)
					box(v.x-1,v.y-h,3,h,Color("675994") if j%4 else glint)
					if j%4==0: box(v.x-1,v.y+4,3,9,ICE)
