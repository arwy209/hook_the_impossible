extends Node2D

const CORE=["电鳗电囊","鲨鱼牙齿","寄居蟹甲壳","章鱼墨囊","海星分裂","水母触须","巨蟹之钳","漩涡核心","雷云核心","月亮核心","河豚棘刺"]
const INFO=["鱼线每0.24秒放电","撕裂并增加4回伤","每12秒格挡一次","回程布下减速墨雾","命中分裂两枚小钩","停钩触须刺击","末端夹击拖拽","每5投吸聚敌群","每3投引雷","每投追加镜钩","每4投收钩向两侧甩刺"]
const MOB=["银色食人鱼","刺球河豚","电鳗","铁甲蟹","喷墨章鱼","漂流水母","冲锋鲨鱼","分裂海星","雷暴电鳗","深海巨蟹","镜像章鱼","锈港 · 拾船公","风暴之主 · 无昼","灯母 · 守更人","裂帆 · 砺齿","千面 · 砚姬","漩庭 · 逆鳞"]
const LIFE=[14,26,36,32,28,25,44,22,112,130,105,790,2520,1020,1290,1560,1980]
const PART=[[],[],[0],[2],[3],[5],[1],[4],[0],[6],[3],[6,2],[8,7,5],[5,0],[1,6],[3,4],[7,8]]
const ITEMS=[
["twin","双生鱼钩","+1钩，单钩×0.78",20],
["fork","三叉鱼钩","+2钩，单钩×0.62",28],
["long","加长鱼线","射程+30%",12],
["fast","高速卷线轮","回速+40%",12],
["barb","锐利倒刺","回伤+4",12],
["jump","弹性鱼线","命中弹射一次",20],
["lead","铅制鱼坠","钩径+3，击退翻倍",12],
["magnet","磁性鱼饵","吸引58内敌人",12],
["echo","回声卷轴","30%延迟重复",28],
["bomb","爆裂鱼饵","每4投爆炸16伤",20],
["wire","导电铜线","电线伤+1，落雷+9",20],
["deck","绝缘甲板","50%免疫雷击",12],
["storm","暴风罗盘","风雷周期缩短1投",20],
["pearl","珍珠吊坠","高级权重翻倍",12],
["coin","幸运硬币","击杀20%+1金，每房限1",12],
["cell","深海蓄电池","潮能上限+2格",12],
["tide","潮汐水晶","清房额外+1格",20],
["life","救生圈","免死一次，回2血",20],
["repair","修船工具箱","清房18%回1血",12],
["mirror","破碎镜片","40%追加镜钩",20],
["paw","猫爪手套","强钓耗时-30%",12],
["anchor","深海锚","牵引距离×2，夹击+8",20],
["curve","旋转线轮","弧线回钩",12],
["fever","狂热渔夫","≤2血攻速翻倍",20],
["glass","镜面鱼钩","解锁月影，出伤+2",18],
["brine","盐渍桶","卖鱼额外 +2 金",12],
["rod","引雷针","回钩截一弹，原地落雷",20],
["throat","吞潮螺","每四投生成吞弹涡",28],
["eclipse","反月轮","每三投从对面夹击",28],
["lantern","引魂灯","击败失能者留下消弹区",20],
["bell","回声铜铃","白钩拉敌时震伤周围",20],
["kite","夜航风筝","高速移动时每三投补钩",20],
["gear0","轻木舵","航速 +18",12],
["gear1","铜绞盘","攻速 +13%",15],
["gear2","逆齿轮","回伤 +3",14],
["gear3","石英尖","暴击 +10%",14],
["gear4","鲸须丝","射程 +38",10],
["gear5","弹簧轴","出钩速度 +25%",10],
["gear6","鱼油罐","回速 +30%",10],
["gear7","潮纹浮标","潮能上限 +1 格",10],
["gear8","窄舷","满血出伤 +3",15],
["gear9","斜帆","移动时攻速 +20%",15],
["gear10","压舱石","静止出伤 +4",14],
["gear11","救生索","残血航速 +28",9],
["gear12","晨星锚","每五投从背后夹击",20],
["gear13","海燕翼","高速时每四投散射",20],
["gear14","红珊瑚","对流血目标 +5 伤",18],
["gear15","磨砂轮","回钩暴击率 +22%",20],
["gear16","逆风旗","迎着船尾抛钩 +6 伤",18],
["gear17","双月镜","每六投环射八钩",28],
["gear18","空舱鼓","未挂饵攻速 +32%",18],
["gear19","电容线","满潮回伤 +6",18],
["gear20","潮汐剪","每三投回钩截弹",20],
["gear21","裂壳针","首领护盾内伤害翻倍",20],
["gear22","猎灯","对失能目标造成双倍伤害",28],
["gear23","碎金齿","少于 5 金时暴击 +20%",18],
["gear24","鲸骨钟","回钩击杀充一爪，每房一次",0],
["gear25","盐血冠","受击清除全部飞弹",0],
["gear26","海葬经","击杀时炸伤附近敌人",0],
["gear27","空月壳","潮能耗尽时追加镜钩",0],
["gear28","潮母铃","夺取后恢复一点生命",0],
["gear29","夜幕纱","每两投延时重复",0]]
const CENTER=Vector2(320,180)
var p=CENTER
var vel=Vector2.ZERO
var aim=Vector2.RIGHT
var hp=6
var energy=100
var gold=0
var bonus=0
var cat=0
var med=0
var inv=0.0
var shield=0.0
var cd=0.0
var slow=0.0
var freeze=0.0
var shake=0.0
var time=0.0
var clock=0.0
var age=0.0
var shots=0
var killed=0
var bosses=0
var stolen=0
var peak=0
var cause=""
var zone=0
var index=0
var mode="title"
var bag=[]
var cores=[]
var enemies=[]
var hooks=[]
var hazards=[]
var drops=[]
var effects=[]
var wonders=[]
var target={}
var progress=0.0
var ranks={}
const BOOST=["线伤 +1","回伤 +2","格挡冷却 −3秒","墨雾半径 +10","分裂钩 +1","触须伤害 +5","夹击伤害 +6","吸附半径 +18","落雷伤害 +10","倒影钩 +1","甩刺 +2"]
func bonus_rank(id):
	return ranks.get(id,0) if id in cores else 0
func acquire(id):
	if id not in cores:
		cores.append(id)
		ranks[id]=0
		say(CORE[id]+"  ·  "+INFO[id])
	elif bonus_rank(id)<2:
		ranks[id]=bonus_rank(id)+1
		say(CORE[id]+"  ×%d   "%(1+ranks[id])+BOOST[id])
	else:
		gold+=2
		say("能力已满级  +2 金")

var god=false
var dark=false
var key=false
var rng=RandomNumberGenerator.new()
var msg=""
var ttl=0.0
var sound
var config={"Master":80,"Music":55,"SFX":75,"Ambience":40,"震动":60,"闪光":60,"自动收竿":0}
func play(id):
	if sound: sound.play(id)
func say(s,d=2.4):
	msg=s
	ttl=d
func fx(x,kind,r=12,d=.28,label=""):
	if effects.size()<180: effects.append(dict_fx(x,kind,r,d,label))
func dict_fx(x,k,r,d,label):
	return {p=x,k=k,r=r,t=d,life=d,label=label}
func has(i):
	return int(i in bag)
var pledged=0
func cap():
	return 300+100*has(15)+50*has(39)-pledged
var rate=1.0
var sailing=124
var feast=0
var paw_id=0
var sold=0
var blasted=false
var paw_bonus=false
var sky=0
var ending="归港"

var abyss_run=false

var strain=0
func variant(z):
	return z*2+(((strain>>z)&1)^int(noisy))
func sticker(i):
	return ITEMS[i][3]+2*GRADES[i]+zone
func stamp_stats():
	return [power(),back_power(),speed(),ship_speed(),critical()*100,reach_px(),cells(cap())]
var delta_text=""
func changes(before):
	var after=stamp_stats()
	var tags=[]
	for j in after.size():
		if not is_equal_approx(float(before[j]),float(after[j])):
			tags.append(["出伤","回伤","攻速","船速","暴击%","射程","潮格"][j]+" %.2f → %.2f"%[before[j],after[j]])
	delta_text="   ".join(tags)
const PAWS=["护身","冲浪","定潮","雷网","回时","诱潮"]
const PAW_HELP=["无敌 2.2 秒 · 收物","闪向准星 · 撞伤","冻结群敌 2 秒","清弹 · 电击全场","回血 1 · 反钓 +1","聚怪 · 连爆"]
const FINNS=["飞鱼","海胆","电鳐","枪虾","剑鱼","锤头鲨","乌贼","鹦鹉螺","狮子鱼","鮟鱇","鬼蝠魟","海蛇"]
func reverse_cast():
	return vel.length()>30 and vel.dot(aim)<-18
func ship_speed():
	return sailing+18*has(32)+28*has(43)*int(hp<=2)
func reach_px():
	return 190+57*has(2)+38*has(36)
func back_power():
	return 4+has(4)*4+4*int(1 in cores)+2*bonus_rank(1)+3*has(34)+6*has(51)*int(energy==cap())
func critical(back=false):
	return .05+.1*has(35)+.22*has(47)*int(back)+.2*has(55)*int(gold<5)
func enemy_name(e):
	return FINNS[e.species] if e.has("species") else MOB[e.i]

var captain=0
func speed():
	return rate*(1+.13*has(33)+.20*has(41)*int(vel.length()>65)+.32*has(50)*int(lure()<0)+(.45 if paired(14) else .30)*int(lure()==14 and reverse_cast()))*(5.6 if hp<=2 and has(23) else 3.05)
func power():
	return (6+2*has(24)+3*has(40)*int(hp==6)+4*has(42)*int(vel.length()<15))*pow(.78,has(0))*pow(.62,has(1))
func bounds(x):
	return x.clamp(Vector2(21,45),Vector2(619,307))
func near(x,a,b):
	return x.distance_to(Geometry2D.get_closest_point_to_segment(x,a,b))
var reefs=[]
var dragged={}
var pull_from=Vector2.ZERO
var damage_time=0.0
var damage_dir=Vector2.ZERO
var damage_amt=0
var gain_text=""
var gain_time=0.0
var stolen_time=0.0
var recoil=0.0
# 礁石按房间单独播种，生成不改变装备掉落序列。避开出生、月影、星点和交互处。
func generate_reefs(sd,count):
	reefs=[]
	var local=RandomNumberGenerator.new()
	local.seed=sd
	var variant=local.randi_range(0,2)
	for j in 160:
		if reefs.size()>=count: break
		var x=Vector2(local.randi_range(76,559),local.randi_range(92,258))
		var r=local.randi_range(16,24)
		var valid=true
		for keep in [Vector2(117,180),Vector2(378,168),Vector2(205,97),Vector2(469,259),Vector2(292,205),Vector2(451,168)]:
			if x.distance_to(keep)<r+52: valid=false
		for rock in reefs:
			if x.distance_to(rock.p)<rock.r+r+91: valid=false
		if valid: reefs.append({p=x,r=r,kind=(variant+reefs.size())%3})
func slide_reef(x,r):
	x=bounds(x)
	for rock in reefs:
		if rock.get("kind",0)==2: continue
		var delta=x-rock.p
		if delta.length_squared()<(rock.r+r)*(rock.r+r):
			x=rock.p+(delta.normalized() if delta!=Vector2.ZERO else Vector2.RIGHT)*(rock.r+r+.2)
	return bounds(x)
func protected_by_reef(x,r):
	for rock in reefs:
		if rock.get("kind",0)==2: continue
		if x.distance_squared_to(rock.p)<pow(rock.r+r,2): return true
	return false
func kelp(x):
	for rock in reefs:
		if rock.get("kind",0)==2 and x.distance_to(rock.p)<rock.r+9: return .48
	return 1.0
func charge_gain(kind):
	var base={"海战":1,"精英":2,"首领":3}.get(kind,0)
	if kind=="海战" and conditions&2: return has(16)*50
	return (base+has(16))*50 if base else 0
func cells(n):
	return int(n/50)
var shoal=[]
var catch_id=-1
var haul=0.0
var basket=[]
var debug_run=false
const FISH=["银鳞鲹","赤尾鲷","灯芯鱼","铁背鳐","风铃鳗","涡眼螺","月盏水母","自己的倒影","风筝魟","刀背鲭","霜花虾","炮口螺","针尾鱼","归灯鱿","帆旗鱼","石鼓鲈"]
const HABITAT=["浅水细纹","深水浪花","浅湾 · 细纹","沉船海 · 细纹","平息雷云后","抽走漩涡后","偷月后的海面","平静水面上的异动","浅湾回游","浅湾回游","暮灯回游","裂帆回游","蓝墨回游","蓝墨回游","回廊回游","终海回游"]
const VALUE=[3,3,3,3,3,3,3,0,2,2,2,3,3,3,3,3]
const BAIT=[1,2,1,1,3,2,4,0,1,1,1,1,1,1,1,1]
const USE=["补潮","补潮","修船 +1","猫爪充满","补潮","吸聚 3 次","补潮","每三投助钓","过载 8 投","过载 8 投","过载 8 投","过载 8 投","过载 8 投","过载 8 投","过载 8 投","过载 8 投"]
var companion=false
var eddies=0
var scar=0.0
var strikes=[]
var damage_log=[]
func shadow_pos():
	return bounds(p+Vector2(-42 if p.x>70 else 42,27 if p.y<265 else -27))
func bait_text(i):
	return USE[i] if USE[i]!="补潮" else "潮能 +%d 格"%BAIT[i]

var barbs=false
func parts_for(i):
	return [10] if i==1 and barbs else PART[i]
# 活饵与船舱
var inlet=false
var noisy=false
var equipped=-1
var bonus_casts=0
const LURES=["双翼 · 每两投分出两枚小钩","撕咬 · 回程命中造成流血","引灯 · 每三投使周围敌人暴露","背甲 · 每三投在钩尖生成消弹涡","导雷 · 每三投在钩尖放电","卷潮 · 每三投把敌人卷向钩尖","映月 · 每两投从侧面补一钩","","移动时每三投侧翼抛钩","近身回钩 +6 伤","主钩回程减速","每三投末端爆炸","飞出超过 130 后 +7 伤","每四投回钩消弹","逆向抛钩攻速 +30%","静止时每三投夹击"]
const PAIRS=[4,1,0,2,8,7,9,0,4,1,3,6,0,2,7,5]
const COMBO=["海星使侧钩每投触发","鲨牙使回钩再加 3 伤","电囊让灯光同时放电","甲壳使消弹涡持续翻倍","雷云将放电改为每两投","漩涡让卷潮范围扩大","月亮使侧钩每投触发","","分裂使侧翼每两投触发","鲨牙令近身回伤再加 4","墨囊使减速延长","蟹钳令爆炸半径翻倍","电囊使远射再加 4","甲壳改为每两投","旋涡追加 15% 逆投攻速","触须令夹击每两投触发"]
func lure():
	return basket[equipped] if equipped>=0 and equipped<basket.size() else -1
func paired(f):
	return f>=0 and PAIRS[f] in cores
func equip_slot(slot):
	if slot<0 or slot>=basket.size(): return
	equipped=slot
	play("lock")
	say(FISH[lure()]+"   "+LURES[lure()])
func remove_slot(slot):
	basket.remove_at(slot)
	if equipped==slot: equipped=-1
	elif equipped>slot: equipped-=1

var charter=0
var conditions=0
const WEATHER=["独舱","枯潮","横流"]
const CONSEQUENCES=["只能存一尾鱼，换饵前必须先处理旧鱼","普通海战不补基础潮能，每战后都有鱼群","战斗时海流推动船身，每五秒反向"]
func storage():
	return 1 if conditions&1 else 3
func current_force():
	return 33.0*sin(age*PI/5.0) if conditions&4 else 0.0
func weather_name():
	var tags=[]
	for j in 3:
		if conditions&(1<<j): tags.append(WEATHER[j])
	return " · ".join(tags) if tags else "平潮"
const VOYAGES=["归潮","猎群","荒港","月蚀"]
const RULES=["击退风暴之主，夺回归航的潮路","精英成双，夺取后多留一处水纹","海战不掉金币，渔场增多，鱼市收购价翻倍","倒影定时引雷，首领在镜面位置追加浪击"]
var eclipse_clock=0.0
const LORDS=[11,13,14,15,16,12]
const GRADES=[3,4,1,1,2,3,1,1,4,2,2,0,3,1,1,2,3,3,2,3,1,2,0,2,3,0,3,4,4,3,2,3,1,2,2,2,1,1,1,1,2,2,2,0,3,3,2,3,2,4,2,2,3,3,4,2,3,4,4,3,4,4]
const BUILDS=["双翼潮网","绯红回锯","灯塔脉冲","鳐盾反潮","风暴渔线","涡心猎场","镜月潮网","","踏浪","贴身斩","冻网","螺炮","长针","夜巡","逆帆","定锚"]
const KITS=[[0,1,5,19],[3,4,22,23],[10,16,20,29],[6,11,17,18,27],[10,12,26],[7,9,21,30],[8,19,24,28,31],[],[32,41,45],[3,34,46],[7,39,52],[6,9,44],[2,36,37],[17,38,52],[32,41,48],[6,42,44]]
const FINISHERS=["每三投齐射","主钩回程斩伤 +7","引灯追加电网","回程截弹","回程引雷","回钩聚爆","每三投镜像夹击","","追击补钩","回程截弹","霜爆","双响","远射必暴","回钩反雷","逆投双翼","静止环射"]
func build_stage(f):
	if f<0: return 0
	return 1+int(paired(f))+int(KITS[f].any(func(id):return id in bag))
func grade(i):
	return "◆%d "%GRADES[i]+ITEMS[i][1]
var paw_debt=0
func paw_limit():
	return 3+paw_debt
var intro=0.0
var intro_boss=false
var counter=0
var counter_hits=0
var paw_time=0.0
var hit_pause=0.0
var swell=0.0
var fishing_rights=0
func start_scene(boss):
	intro_boss=boss
	intro=2.8 if boss else 2.15
	play("horn" if boss else "wake")

var display_note=""