extends "action.gd"

const INK=Color("101c32")
const LIGHT=Color("fff3d0")
const GOLD=Color("ffca73")
const MINT=Color("72f5cf")
const RED=Color("ff765d")
const FADE=Color("a0bbcf")
const BLUE=Color("263f59")
const LILAC=Color("c2afff")
var font=preload("res://assets/fusion/fusion-pixel-12px-proportional-zh_hans.ttf")
var atlas=preload("res://scripts/folio.gd").new()
var overflows=[]
func box(x,y,w,h,c):
	draw_rect(Rect2(round(x),round(y),round(w),round(h)),c)

func label(s,x,y,c=LIGHT,size=12,center=false):
	var w=font.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var start=x-w/2 if center else x
	if test_mode and (start<0 or start+w>640) and not s in overflows: overflows.append(s)
	var p=Vector2(round(start),round(y))
	draw_string(font,p+Vector2(0,1),str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,size,INK)
	draw_string(font,p,str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)

func mid(s,y,c=LIGHT,size=12):
	label(s,320,y,c,size,true)

func sprite(id,p,scale_px=1.0,tint=Color.WHITE,flip=false):
	var tex=atlas.get_art(id)
	var size=tex.get_size()*scale_px
	draw_texture_rect(tex,Rect2((p-size*.5).round(),Vector2(-size.x if flip else size.x,size.y)),false,tint)

func panel(x,y,w,h):
	box(x+3,y+4,w,h,Color("091324b8"))
	box(x,y,w,h,INK)
	box(x+1,y+1,w-2,h-2,BLUE)
	box(x+2,y+2,w-4,h-4,INK)
	box(x,y,12,2,GOLD)
	box(x+w-12,y+h-2,12,2,GOLD)

func meter(x,y,w,h,f,c):
	box(x,y,w,h,Color("070e21"))
	box(x+1,y+1,(w-2)*clampf(f,0,1),h-2,c)

func oval(p,r,c,k=.48,seg=36):
	for i in seg:
		var v=Vector2.from_angle(TAU*i/seg)
		var pt=(p+Vector2(v.x,v.y*k)*r).round()
		box(pt.x-1,pt.y,3,2,c)

func dotted(a,b,c):
	var n=int(a.distance_to(b)/7)+1
	for i in n:
		var v=a.lerp(b,(i+.5)/n)
		box(v.x,v.y,3,2,c)

func port():
	sprite("port",Vector2(320,180))
	for i in 19:
		var pos=Vector2(302+((i*43)%320),210+((i*37)%147))
		box(pos.x+sin(clock+i)*10,pos.y,6+i%13,1,Color("ffdc8970"))
	sprite("pilot"+str(int(clock*2)%2),Vector2(448,258+sin(clock*2)*3),1.55)
	for i in data.port:
		sprite(["mark_moon","mark_wave","mark_bottle"][i],Vector2(518+29*i,307+sin(clock+i)*3),1.2)
	label("H O O K   /   T H E   I M P O S S I B L E",30,38,GOLD)
	label("借 潮",27,94,LIGHT,48)
	label("把海里的东西钓走，海会记得。",31,122,MINT)
	label("图鉴 %02d / 11    贝壳 %d    归潮 %d"%[data.records.size(),data.shells,data.wins],31,152,FADE)
	var options=["启航    /    ENTER","航海图鉴    /    TAB","海况记忆    "+mode_name(data.memory)+"   Q","港灯  %d / 3    "%data.port+("已点亮" if data.port==3 else "耗 %d 贝壳   B"%[2,4,6][data.port])]
	for i in 4:
		var y=174+i*25
		var focus=get_local_mouse_position().x<270 and absf(get_local_mouse_position().y-(y+10))<11
		box(30,y,213,21,GOLD if i==0 or focus else BLUE)
		label(options[i],41,y+15,INK if i==0 or focus else LIGHT)
	label("T 指定开局器具   "+(GEAR[data.pick] if data.pick>=0 else "随机"),31,292,GOLD)
	label("H 宽容模式 "+("开" if assist else "关")+"   M 声音 "+("关" if data.mute else "开"),31,309,FADE)
	label("F11 全屏    ·    Esc 航行帮助",31,325,FADE)
	label("首海记忆只改变海况，不赠送武器。",31,342,MINT)
	if data.memory!=0:
		panel(297,279,312,42)
		label(["月影缺席 · 暗海，容易找到夜光藻","潮流缺席 · 平静航行，失去顺流加速","雷云缺席 · 免遭天雷，敌人仍能放电"][[1,2,4].find(data.memory)],453,305,GOLD,12,true)

func ocean():
	sprite("sound1" if has(0) else "sound0",Vector2(320,180))
	if sector==1: box(0,0,640,360,Color("24387744"))
	if sector==2: box(0,0,640,360,Color("52235e55"))
	if cove==1: box(0,0,640,360,Color("38236438"))
	for i in 90:
		var x=fposmod(i*79+tm*(4+i%4),640)
		var y=45+(i*37)%270+sin(tm*2+i)*2
		box(x,y,4+i%8,1,Color("d4f6f643"))
	if not has(1):
		for i in 38:
			var x=fposmod(i*31+(tm*58 if sector!=1 else -tm*73)*(1 if cove==0 else -1.4),640)
			var y=220+24*sin(x*.014)+((i*3)%33)-16
			var dir=(1 if sector!=1 else -1)*(1 if cove==0 else -1)
			box(x,y,8,1,Color("89f8e585"))
			box(x+4+dir*5,y-1,2,3,Color("a7f9f284"))
	for i in 4:
		sprite("bank"+str((sector+i)%3),[Vector2(6,13),Vector2(629,24),Vector2(1,301),Vector2(633,336)][i],.86,Color.WHITE,i%2==1)
	for r in rocks:
		oval(r.p+Vector2(0,9),r.r+6,Color("b3f7ee84"))
		sprite("reef"+str(sector),r.p,(r.r+6)/32.0)
	if not has(0):
		var moon=SKY+Vector2(0,sin(tm*2)*2)
		for j in 5:
			var c=Color("fff3bf")
			c.a=.055
			draw_circle(moon,48-6*j,c)
		draw_circle(moon,15,Color("ffedbd"))
		draw_circle(moon+Vector2(-5,-4),12,Color("35778f"))
		for i in 7:
			box(moon.x-10+sin(tm*1.7+i)*6,moon.y+12+i*3,21-i*2,1,GOLD)
	elif idle():
		oval(SKY,16,Color("7992af"))
	if idle():
		sprite("shop",DOCK+Vector2(0,sin(tm)*2),.57)
		label("B 补给",70,117,LIGHT,12,true)
		sprite("mark_wave",Vector2(590,72),1.3,MINT)
		label("G "+("外湾" if cove else "内湾"),586,99,MINT,12,true)
		sprite("mark_skull",Vector2(590,273),1.5,GOLD if charted() else FADE)
		label("E 海峡" if charted() else "未开",586,302,GOLD if charted() else FADE,12,true)
		if not has(0):
			label("右键 · 钩月 -1",326,64,GOLD,12,true)
			if aim.distance_to(SKY)<45:
				panel(201,108,250,25)
				label("本航程暗海 · 钩击 +3，耗潮能 1",326,125,GOLD,12,true)
		for i in spots.size():
			var sp=spots[i]
			if sp.done: continue
			var p=sp.p
			var glow=LILAC if sp.id==7 else MINT
			for n in 3:
				var t=fposmod(tm*.54+n*.333,1)
				var c=glow
				c.a=1.0-t
				oval(p,9+t*28,c)
			for n in 6:
				var angle=tm*1.5+n*TAU/6
				var xy=p+Vector2(sin(angle)*14,cos(angle)*7)
				box(xy.x,xy.y,4,2,glow)
			draw_circle(p,3,LIGHT)
			if p.distance_to(aim)<43:
				label("抛竿",p.x,p.y-20,LIGHT,12,true)
	if storm<=1.25 and foes and not has(2):
		risk(strike,34,1-storm/1.25)

func risk(p,r,t):
	oval(p,r,RED,1.0,48)
	oval(p,r*clampf(t,0,1),GOLD,1.0)
	for i in 3:
		var q=p+Vector2.from_angle(TAU*i/3+tm)*r
		draw_line(q,q.move_toward(p,8),LIGHT,2)

func creature(e):
	var p=e.p
	var radius=e.size
	var c=Color.WHITE
	if e.used: c=Color("8899ad")
	if e.flash>0: c=Color(2.4,2.4,2.4)
	if e.st=="tell":
		c=Color(1.4,.7,.57)
		if e.move==0:
			var v=p.direction_to(e.dest)
			var tail=p+v*(118 if e.used and e.type==0 else 245)
			for i in [-1,1]: dotted(p+v.orthogonal()*radius*i,tail+v.orthogonal()*radius*i,Color("ffac7566"))
			for i in (2 if e.used and e.type==0 else 4):
				var q=p+v*(26+i*39+fposmod(tm*58,32))
				draw_line(q-v.rotated(.7)*7,q,RED,2)
				draw_line(q-v.rotated(-.7)*7,q,RED,2)
		elif e.move==1:
			for i in 3: oval(p,24+fposmod(tm*27+i*10,31),RED,1.0)
		else: risk(e.dest,36,1-e.t/1.06)
	if e.st=="attack":
		match e.move:
			0:
				for i in [-1,1]: draw_line(p,p-e.v.normalized().rotated(.31*i)*39,RED,3)
			1:
				for i in 3: oval(p,maxf(1,(1.58-e.t)*180-i*3),[LIGHT,RED,Color("ec63598a")][i],1.0,80)
			2:
				var a=e.dest
				for i in 10:
					var b=e.dest+Vector2(sin(i*5+floor(tm*12))*10,-11*(i+1))
					draw_line(a,b,RED,6)
					draw_line(a,b,LIGHT,2)
					a=b
				oval(e.dest,35,RED,1)
	var id=ART[sector+8] if e.king else ["6_0","5_0","2_0"][e.type]
	var zoom=[1.75,.64,.54][sector] if e.king else 1.07
	sprite(id,p+Vector2(0,sin(tm*5)*2),zoom,c,p.x<boat.x)
	meter(p.x-radius,p.y-radius-6,2*radius,4,e.hp/float(e.max),RED)
	if can_take(e):
		oval(p,radius+5,GOLD,.87)
		sprite("item0",p+Vector2(0,-radius-12),.7)
		var x=clampf(p.x,76,564)
		label("右键夺"+MEM[power(e)]+" -1",x,p.y+radius+10 if p.y<106 else p.y-radius-24,GOLD if energy>0 else FADE,12,true)

func rope(a,b,c,sag=0.0):
	var prev=a
	for i in range(1,10):
		var t=i/9.0
		var next=a.lerp(b,t)+Vector2(0,sin(PI*t)*sag)
		draw_line(prev,next,INK,3)
		draw_line(prev,next,c,1)
		prev=next

func playfield():
	ocean()
	for e in foes: creature(e)
	var tip=boat+Vector2(face*9,-10)
	for h in shots:
		rope(tip,h.p,MINT)
		if owned(0): draw_circle(h.p,10,Color("ffeb9f60"))
		sprite("item0",h.p,.65)
	if not fishing.is_empty():
		var f=fishing
		var q=boat.lerp(f.p,minf(1,f.age*4))
		rope(tip,q,RED if f.warn else LIGHT,24*(1-f.load))
		oval(q,14+sin(tm*9)*4,RED if f.out else MINT)
		if f.surf:
			var zoom=.45 if f.id in [6,10] else (.59 if f.id==9 else (1.55 if f.id==8 else 1.0))
			sprite(ART[f.id],q+Vector2(0,sin(tm*8)*4),zoom,Color.WHITE,q.x<boat.x)
		else:
			box(q.x-2,q.y-8,4,9,GOLD)
			box(q.x-2,q.y-9,4,4,RED)
		if f.step>=0:
			var cx=clampf(q.x,44,596)
			var cy=clampf(q.y+29,87,301)
			box(cx-23,cy-12,46,15,INK)
			label("松开" if f.out else "按住",cx,cy,GOLD if f.out else MINT,12,true)
			meter(cx-19,cy+2,38,4,f.load,RED if f.warn else LIGHT)
		for i in [-1,1]:
			var u=q+Vector2(i*(28+(sin(tm*8)*4 if f.out else 0)),0)
			var sign_dir=i*(1 if f.out else -1)
			for j in [-1,1]: draw_line(u,u+Vector2(-6*sign_dir,5*j),GOLD if f.out else MINT,2)
	if guard>0: oval(boat,24,MINT,.73)
	sprite("pilot"+str(int(tm*4)%2),boat+Vector2(0,sin(tm*4)*1.4),.78,Color("ff977d") if blink>0 else Color.WHITE,face<0)
	for a in fx:
		box(a.p.x,a.p.y,3,2,a.c)
	if blink>0:
		for y in [0,351]: box(0,y,640,9,RED)
		for x in [0,632]: box(x,0,8,360,RED)
	hud()
	if intro>0:
		panel(118,127,404,88)
		mid("第 %d 海    /    %s"%[sector+1,AREA[sector]],149,FADE)
		mid(NAME[8+sector],178,GOLD,24)
		mid(["它护住了最后一道潮门。","满身雷光，唯独眼底没有月亮。","它腹中的星，比天上还多。"][sector],201)

func hud():
	box(0,0,640,38,INK)
	box(0,37,640,1,BLUE)
	label("船体",9,15)
	for i in maxhp: box(39+i*9,6,7,10,RED if i<hp else BLUE)
	label("潮能",9,31,MINT)
	for i in 3: box(39+i*18,22,15,8,MINT if i<energy else BLUE)
	label("饵 "+str(bait)+"   金 "+str(coins),145,15,GOLD)
	label("闪避",145,31,FADE)
	meter(174,23,49,7,1-cooldown/1.18,MINT)
	label("%d %s · %s"%[sector+1,AREA[sector],"内湾" if cove else "外湾"],247,15,LIGHT)
	label("能力 · "+mode_name(active),247,31,MINT)
	label("鱼舱 · "+("空" if cargo<0 else NAME[cargo]),400,15)
	label("记忆 "+mode_name(borrowed) if borrowed else ("险流   /   鱼价 +2" if windward else "Tab  图鉴 / 装备"),400,31,FADE)
	for i in 3:
		if i<2: box(536+i*36,17,32,1,FADE)
		box(532+i*36,13,9,9,GOLD if i==sector else (MINT if i<sector else BLUE))
		if i==sector: box(534+i*36,15,5,5,INK)
	if boss and foes:
		var e=foes[0]
		panel(196,41,248,28)
		mid(NAME[sector+8]+"  /  "+("怒潮" if e.rage else "击破后收竿"),54,GOLD)
		meter(207,58,226,6,float(e.hp)/e.max,RED)
	box(0,314,640,46,INK)
	box(0,314,640,1,BLUE)
	if not fishing.is_empty():
		var f=fishing
		label("收回",12,332,MINT)
		meter(46,323,136,11,f.progress,MINT)
		label("线力",12,350,GOLD)
		meter(46,341,136,10,f.load,RED if f.warn else GOLD)
		label(f.phase,204,341,GOLD if f.out else MINT)
		label("X 松手再战" if f.spot<0 else ("X 脱钩反击" if f.surf else "X 弃钩"),532,341,FADE)
		label(NAME[f.id]+" "+str(f.size)+"cm" if f.surf else "水下未明",370,341)
	elif foes:
		mid("按住左键瞄准抛钩     空格闪避     金钩亮起时右键夺取  /  1 格潮能",333)
		mid("F 释放 "+NAME[cargo]+" · "+SKILL[cargo]+"（消耗）" if cargo>=0 else "钓起鱼获可装上鱼竿    ·    出招后有机会夺取能力",351,GOLD)
	else:
		mid(("左键点水纹  /  R 就近抛竿     " if nearest()>=0 else "")+("E 进入首领海峡" if charted() else ("G 换湾 · 两湾各钓一条" if marked[cove] else "在本湾钓起一条鱼"))+"     B 补给",333)
		mid("F 用"+NAME[cargo]+"作大饵    ·    保留它也可在战斗中用 F "+SKILL[cargo] if cargo>=0 and nearest()>=0 else "外冲松开左键，回游按住左键   ·   G 换湾",351,FADE)
	if hp<=2 and blink<.1:
		box(1,39,3,274,RED)
		box(636,39,3,274,RED)

func journal():
	panel(35,18,570,324)
	mid("潮  汐  手  记      /      "+str(data.records.size())+" 份记录",41,GOLD)
	for i in 11:
		var x=54+int(i/6)*268
		var y=62+(i%6)*32
		box(x,y-13,258,30,BLUE)
		if data.records.has(i):
			sprite(ART[i],Vector2(x+22,y+1),.2 if i in [6,10,9] else .66)
			label(NAME[i]+"   "+str(data.records[i])+"cm",x+45,y,MINT)
			label(LORE[i],x+45,y+14)
		else:
			label("?     未收录",x+14,y+6,FADE)
	if page!="port":
		var names=PackedStringArray()
		for i in gear: names.append(GEAR[i])
		mid("装备   "+" / ".join(names),257,GOLD)
		for j in gear.size():
			label(GEAR[gear[j]]+"  "+DESC[gear[j]],50+int(j/3)*273,275+j%3*15)
	else:
		mid("已带回的海况记忆   /   "+mode_name(data.relics),266,GOLD)
		mid("有些大鱼只吃鱼，有些只在没有月光与水流的海里出现。",291)
	mid("Tab 返回     ·     图鉴保留最大尺寸，使用鱼获不会删除记录",330,FADE)

func market():
	panel(90,52,460,253)
	mid("海 上 商 船     /     金币 "+str(coins),82,GOLD)
	for i in 4:
		var y=102+i*40
		box(111,y,418,36,BLUE)
		label(str(i+1),120,y+23,GOLD)
		if i<2:
			sprite("item-1" if i==0 else "item-2",Vector2(151,y+18))
			label(("修船  +3    /    3 金币" if i==0 else ("应急素饵  +1    /    免费" if bait==0 else "鱼饵  +2    /    2 金币")),181,y+23)
		elif stock.size()<=i-2 or stock[i-2]<0: label("已售完",184,y+23,FADE)
		else:
			var g=stock[i-2]
			sprite("item"+str([3,4,2,5,11,0][g]),Vector2(151,y+18))
			label(GEAR[g]+"  /  5 金币",181,y+15,MINT)
			label(DESC[g],181,y+30)
	mid("按数字或点击购买    ·    B 返回",284,FADE)

func between():
	sprite("port",Vector2(320,180),1,Color("8196b2"))
	panel(78,42,484,273)
	var onward=page=="after"
	mid(("钓起了"+NAME[sector+8]) if onward else ("三海归潮" if win else "航程结束"),85,GOLD,24)
	mid(last_landed if onward else reason,114,LIGHT)
	mid("本航程钓获 %d    新发现 %d    已过海峡 %d / 3"%[caught,newly,count],139,MINT)
	mid("本航程带回的海况记忆   "+mode_name(archive),164)
	mid("本次损伤 %d  ·  图鉴与贝壳已留港  ·  航程种子 %d"%[damage_taken,last_seed],185,FADE)
	mid("W 走险流 · 不修船，饵 +1，外湾首点换鱼群，每鱼多 2 金" if onward else ("无月的海上，港灯替鱼群引路。" if owned(0) and win else "涨潮会归还能力。港灯记得你曾钓走的东西。"),219,GOLD)
	box(103,253,210,34,GOLD)
	box(327,253,210,34,BLUE)
	label("Enter 顺流 · 修船 +2  饵 +2" if onward else "R  再次出航",207,275,INK,12,true)
	label("B  返回港口" if not onward else "B  结束航程",432,275,LIGHT,12,true)

func pause_panel():
	panel(72,30,496,300)
	mid("暂 停 航 行",67,GOLD,24)
	for i in 9:
		label(["WASD 移动  /  空格闪避    ·    点击水纹或 R 抛竿","回游按住左键，外冲松开。线力满或空都会脱钩。","水下 X 放弃，破水后 X 放鱼反击。追兵会继续追。","战斗按住左键。敌人出招后，右键钓金钩，耗 1 格潮能。","钓起鱼获补 1 格。F 消耗鱼获攻击，平静时 F 当大饵。","右键点月影换暗海和钩伤。夺潮停流，夺雷止天雷。","B 补给，G 换湾。两湾各钓一条，E 找首领，击破再钓。","H 宽容模式 "+("开启" if assist else "关闭")+"    M 声音 "+("关" if data.mute else "开")+"    F11 全屏","Q 结束并返航     ·     Esc 继续" if overlay=="pause" else "Esc 返回港口"][i],100,99+i*24,FADE if i==7 else LIGHT)

func _draw():
	match page:
		"port": port()
		"sea": playfield()
		_: between()
	if overlay!="":
		box(0,0,640,360,Color("071424aa"))
		match overlay:
			"pause","help": pause_panel()
			"shop": market()
			"journal": journal()
	if notice>0 and overlay in ["","shop"] and intro<=0:
		var y=68 if page=="sea" and boss else (310 if overlay=="shop" else (134 if page=="port" else 39))
		if page=="port": y=6
		var w=minf(624,font.get_string_size(note,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+26)
		box(320-w/2,y,w,21,INK)
		mid(note,y+15,RED if blink>0 else GOLD)
	if save_error:
		mid("存档写入失败 · 请检查可写空间",310,RED)
