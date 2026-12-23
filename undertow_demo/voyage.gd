extends Node2D

const SAVE="user://undertow_v1.cfg"
const AREA=["珊瑚门","逆流浅滩","沉星峡"]
const NAME=["飞针鲱","抱礁蟹","灯尾鳗","雾墨章","银帆鲨","巡夜母","潮汐鲸","镜中客","折浪王","百眼司灯","吞星者"]
const ART=["0_0","3_0","2_0","4_0","6_0","5_0","whale","pilot1","3_0","abyss0","whale"]
const SKILL=["穿刺","破甲","连电","缚足","穿刺","连电","破甲","缚足"]
const LORE=["出水后会猛冲。","总向礁石一侧逃。","翻身时突然回游。","喷出墨雾后会折返。","破浪比船还快。","平静片刻后再加速。","用鱼作饵可寻到它。","暗水无流时才肯接近。","珊瑚门下磨甲。","照亮无月的浅滩。","在沉星峡等下一场雷。"]
const TRAIT=[0,1,2,1,0,2,0,1,0,2,1]
const BASE=[24,33,48,65,94,76,260,130,310,470,840]
const GEAR=["快轮","倒刺","长竿","软线","船甲","双钩"]
const DESC=["收鱼快 22%，回钩快 23%","每次命中多造成 4 点伤害","射程加 80，收鱼快 10%","绷断和松脱更慢，钩头加宽","生命上限加 2，立即修复 2","额外发出一枚斜钩"]
const MEM=["月影","潮流","雷云"]
const EFFECT=["海面变暗 · 钩尖发光，钩击 +3","水流停止 · 钩击可拖慢敌人","雷暴平息 · 命中引发连锁电击"]
const FOES=["断鳍鲨","回潮鳐","响雷鳗"]
const SKY=Vector2(326,86)
const DOCK=Vector2(70,83)
var rng=RandomNumberGenerator.new()
var data={"records":{},"wins":0,"runs":0,"relics":0,"memory":0,"shells":0,"port":0,"pick":-1,"mute":false}
var audio
var file=SAVE
var page="port"
var overlay=""
var clock=0.0
var tm=0.0
var sector=0
var hp=8
var maxhp=8
var coins=0
var bait=4
var energy=2
var active=0
var borrowed=0
var archive=0
var cargo=-1
var gear=[]
var stock=[]
var spots=[]
var rocks=[]
var foes=[]
var shots=[]
var fx=[]
var sea=0
var boat=Vector2.ZERO
var vel=Vector2.ZERO
var face=1
var aim=Vector2.ZERO
var holding=false
var cove=0
var bays=[]
var marked=[false,false]
var damage_taken=0
var dash=0.0
var cooldown=0.0
var guard=0.0
var blink=0.0
var reload=0.0
var storm=0.0
var strike=Vector2.ZERO
var note=""
var notice=0.0
var hurt_by=""
var caught=0
var count=0
var win=false
var reason=""
var fishing={}
var boss=false
var reward=false
var intro=0.0
var windward=false
var test_mode=false
var assist=false
var finished=false
var leaving=false
var save_error=false
var last_seed=0
var newly=0
var last_landed=""

func _ready():
	_reload()
	if not test_mode and DisplayServer.get_name()!="headless":
		get_tree().auto_accept_quit=false
		audio=preload("res://scripts/music.gd").new()
		add_child(audio)
		if "--wide" in OS.get_cmdline_user_args():
			get_window().mode=Window.MODE_FULLSCREEN
	queue_redraw()

func _reload():
	var cfg=ConfigFile.new()
	if cfg.load(file)==OK:
		for k in data:
			var v=cfg.get_value("harbor",k,data[k])
			if typeof(v)==typeof(data[k]): data[k]=v
	data.memory=int(data.memory)&int(data.relics)&7
	if not data.memory in [0,1,2,4]: data.memory=0
	data.port=clampi(data.port,0,3)
	data.pick=clampi(data.pick,-1,2*data.port-1)

func save():
	if test_mode and file==SAVE: return
	var cfg=ConfigFile.new()
	for k in data: cfg.set_value("harbor",k,data[k])
	save_error=cfg.save(file)!=OK

func sound(k):
	if audio and not data.mute: audio.play(k)

func say(s,t=2.4):
	note=s
	notice=t

func has(t):
	return (sea & (1<<t))!=0

func owned(t):
	return (active & (1<<t))!=0

func mode_name(bits):
	var names=PackedStringArray()
	for i in 3:
		if bits & (1<<i): names.append(MEM[i])
	return "、".join(names) if names.size()>0 else "无"

func select_memory():
	for i in 4:
		data.memory={0:1,1:2,2:4,4:0}[data.memory]
		if data.memory==0 or data.relics&data.memory: break
	save()
	sound("click")
	if data.relics==0: say("击败海域首领，将本海域夺得的记忆带回港。")

func build():
	if data.port>=3: return
	var price=[2,4,6][data.port]
	if data.shells<price:
		say("每次完整钓获留下 1 枚贝壳，首领留下 2 枚。")
		return
	data.shells-=price
	data.port+=1
	save()
	sound("buy")

func begin(seed_number=0):
	if seed_number==0: seed_number=randi_range(1,999999)
	rng.seed=seed_number
	last_seed=seed_number
	coins=0
	maxhp=8
	hp=8
	bait=4
	energy=2
	cargo=-1
	sector=0
	caught=0
	count=0
	damage_taken=0
	active=0
	archive=0
	newly=0
	gear=[]
	windward=false
	var pin=clampi(data.pick,-1,mini(5,data.port*2-1))
	gear_add(pin if pin>=0 else rng.randi_range(0,5))
	gear_add((gear[0]+rng.randi_range(1,5))%6)
	data.runs+=1
	save()
	finished=false
	hurt_by=""
	win=false
	reason=""
	zone()

func pick():
	if data.port<=0:
		say("B 点亮港灯后，可指定一件开局器具。")
		return
	data.pick+=1
	if data.pick>=data.port*2: data.pick=-1
	save()
	sound("click")

func gear_add(i):
	if i in gear: return
	gear.append(i)
	if i==4:
		maxhp+=2
		hp+=2

func zone():
	page="sea"
	overlay=""
	holding=false
	boat=Vector2(290,196)
	face=1
	vel=Vector2.ZERO
	sea=active | (int(data.memory) if sector==0 else 0)
	borrowed=sea & ~active
	tm=0.0
	storm=14.0 if sector==0 else 9.0
	boss=false
	reward=false
	cove=0
	bays=[]
	marked=[false,false]
	guard=0
	dash=0
	cooldown=0
	reload=0
	blink=0
	intro=0
	fishing={}
	shots=[]
	fx=[]
	foes=[]
	rocks=[]
	var layouts=[
		[Vector2(176,175),Vector2(422,166),Vector2(304,274)],
		[Vector2(202,146),Vector2(365,228),Vector2(490,99),Vector2(111,250)],
		[Vector2(145,198),Vector2(375,135),Vector2(476,250),Vector2(251,279)]]
	for x in layouts[sector]:
		rocks.append({"p":x+Vector2(rng.randi_range(-11,11),rng.randi_range(-7,7)),"r":rng.randi_range(17,23)})
	spots=[]
	for i in 3:
		var id=(i+sector*2+rng.randi_range(0,1))%6
		var v=[Vector2(198,92),Vector2(525,185),Vector2(132,293)][i]
		spots.append({"p":v+Vector2(rng.randi_range(-10,10),0),"id":(rng.randi_range(3,5) if windward and i==0 else id),"done":false})
	bays.append({"rocks":rocks,"spots":spots})
	var other={"spots":[],"rocks":[]}
	for v in [Vector2(198,98),Vector2(468,194),Vector2(163,260)]:
		other.spots.append({"p":v+Vector2(rng.randi_range(-15,15),0),"id":rng.randi_range(1,5),"done":false})
	for v in [Vector2(120,161),Vector2(249,245),Vector2(379,154),Vector2(528,240),Vector2(466,102)]:
		other.rocks.append({"p":v+Vector2(rng.randi_range(-12,12),rng.randi_range(-10,10)),"r":rng.randi_range(16,24)})
	bays.append(other)
	stock=[]
	var pool=[]
	for i in 6:
		if i not in gear: pool.append(i)
	for j in mini(2,pool.size()):
		stock.append(pool.pop_at(rng.randi_range(0,pool.size()-1)))
	reveal()
	say("点水纹抛竿   ·   WASD 驾船   ·   Tab 查装备" if sector==0 else ("险流 · 不修船，饵 +1，每鱼多 2 金" if windward else "顺流 · 修船 +2，鱼饵 +2"),3.8)
	sound("horn")

func cross():
	if not idle(): return
	cove=1-cove
	spots=bays[cove].spots
	rocks=bays[cove].rocks
	boat=Vector2(310,188)
	vel=Vector2.ZERO
	shots.clear()
	fx.clear()
	sound("horn")
	say("内湾 · 鱼群会引来追兵" if cove else "外湾 · 月光照不到暗涌下方")
	reveal()

func charted():
	return marked[0] and marked[1]

func reveal():
	if has(0) and has(1) and cove==0 and spots.size()==3:
		spots.append({"p":Vector2(415,296),"id":7,"done":false})
		say("暗水停流，夜光藻在东南聚成了一圈。",4)
		sound("rare")

func acquire(t):
	if energy<1 or owned(t): return false
	energy-=1
	active|=1<<t
	sea|=1<<t
	borrowed &= ~(1<<t)
	sound("steal")
	say("夺取"+MEM[t]+"  /  "+EFFECT[t],3.4)
	reveal()
	return true

func idle():
	return page=="sea" and not boss and fishing.is_empty() and foes.is_empty()

func nearest():
	var best=-1
	var d=INF
	for i in spots.size():
		if spots[i].done: continue
		var z=boat.distance_to(spots[i].p)
		if z<d:
			d=z
			best=i
	return best

func cast(i,big=false):
	if not idle() or i<0 or i>=spots.size() or spots[i].done: return
	if big and cargo<0: return
	if not big and bait<=0:
		say("没有饵了 · B 找商船，免费领一枚素饵")
		return
	if big: cargo=-1
	else: bait-=1
	start_line(6 if big else spots[i].id,spots[i].p,i)

func start_line(id,at,idx):
	holding=false
	var size_cm=int(BASE[id]*rng.randf_range(.82,1.36))
	fishing={"id":id,"p":at,"origin":at,"spot":idx,"size":size_cm,"progress":0.0,"load":.43,"age":0.0,"surf":idx<0,"step":-1,"beat":0.0,"out":false,"left":.65,"missed":0,"phase":"落钩","warn":false,"correct":0.0}
	if idx<0:
		fishing.progress=.18
		guard=1.1
	shots.clear()
	notice=0
	sound("cast")

func record(id,n):
	var best=int(data.records.get(id,0))
	data.records[id]=maxi(n,best)
	data.shells+=2 if id>=8 else 1
	var tag="新发现" if best==0 else ("新纪录" if n>best else "钓获")
	last_landed="%s  %s  %d cm"%[tag,NAME[id],n]
	if best==0: newly+=1
	caught+=1
	save()
	say(last_landed,2.6)
	sound("catch")

func bank():
	data.relics|=active
	archive=active
	save()

func end_run(victory,why):
	if finished: return
	finished=true
	holding=false
	page="result"
	overlay=""
	win=victory
	reason=why
	if victory: data.wins+=1
	save()
	notice=0
	sound("win" if victory else "fail")

func buy(i):
	if not idle(): return
	if i==0:
		if hp==maxhp:
			say("船体完好")
			return
		if coins<3:
			say("需要 3 枚金币")
			return
		coins-=3
		hp=mini(maxhp,hp+3)
	elif i==1:
		if bait>0:
			if coins<2:
				say("需要 2 枚金币")
				return
			coins-=2
			bait+=2
		else: bait=1
	elif i>=2:
		if i-2>=stock.size() or stock[i-2]<0: return
		if coins<5:
			say("需要 5 枚金币")
			return
		coins-=5
		gear_add(stock[i-2])
		stock[i-2]=-1
	sound("buy")
	say("补给已装船")

func return_home():
	page="port"
	overlay=""
	notice=0
	holding=false
	sound("open")
