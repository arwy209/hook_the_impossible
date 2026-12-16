extends Node
var bank={}
var pool=[]
var songs=[]
var last={}
var current=""
var mix_hash=0
var cadence
var drums=[]
var urgent
var accents=[]
var accent_step=-1
var fades=[]
var heartbeat
var alarm=false
var impact
var sea
const RATE=16000
const TONES={"cast":520,"whizz":870,"return":650,"hit":158,"crit":720,"zap":1250,"pull":132,"boom":72,"bolt":88,"lock":396,"ready":990,"miss":186,"coin":1174,"chest":588,"buy":782,"rare":1318,"cat":670,"hurt":110,"kill":240,"bossdown":83,"fail":196,"win":523,"hover":820,"click":470,"steal":880,"clear":740,"open":697,"block":312,"claw":124,"foam":270,"haul":295,"slice":385}
func make(data,loop=false):
	var w=AudioStreamWAV.new()
	w.format=AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate=RATE
	w.data=data
	if loop:
		w.loop_mode=AudioStreamWAV.LOOP_FORWARD
		w.loop_end=data.size()/2
	return w
func player(bus):
	var a=AudioStreamPlayer.new()
	add_child(a)
	a.bus=bus
	return a
func _ready():
	for bus in ["Music","SFX","Ambience"]:
		if AudioServer.get_bus_index(bus)<0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,bus)
	impact=player("SFX")
	cadence=player("SFX")
	for j in 4: drums.append(player("Music"))
	var bell=PackedByteArray()
	bell.resize(RATE*2)
	for i in RATE:
		var t=i/float(RATE)
		var w=TAU*293.66*t
		var v=(sin(w)+.33*sin(2.01*w)+.16*sin(3.91*w))*exp(-5*t)
		v+=.39*sin(w*.5)*exp(-2.5*t)
		bell.encode_s16(i*2,int(9300*v*minf(1,90*t)*minf(1,12*(1-t))))
	for j in 3:
		var bell_player=player("Music")
		bell_player.stream=make(bell)
		accents.append(bell_player)
	urgent=player("SFX")
	heartbeat=player("SFX")
	for i in 12: pool.append(player("SFX"))
	for k in TONES:
		var data=PackedByteArray()
		var n=10000 if k in ["win","fail","bossdown","steal","cat","rare"] else (900 if k in ["hover","hit","coin"] else 3000)
		if k=="hurt": n=6400
		data.resize(n*2)
		var phase=0.0
		for i in n:
			var u=float(i)/n
			var f=TONES[k]*(1-u*.64)
			if k in ["steal","rare","win","coin","ready"]: f=TONES[k]*pow(2,int(u*4)*.25)
			if k=="cat": f=500+sin(u*4)*190
			phase+=TAU*f/RATE
			var noise=.8 if k in ["boom","whizz","foam","hit","bolt","bossdown"] else .04
			data.encode_s16(i*2,int(6800*lerpf(sin(phase),randf_range(-1,1),noise)*minf(1,u*35)*(1-u)*(1-u)))
		if k=="hurt":
			# 甲板开裂声加低频双击，单独通道不被攻击淹没
			for j in n:
				var t=j/float(RATE)
				var pulse=sin(TAU*(205*t-165*t*t))*exp(-10*t)
				var u=maxf(0,t-.104)
				pulse+=.72*sin(TAU*111*u)*exp(-14*u)+randf_range(-.6,.6)*exp(-55*t)
				data.encode_s16(j*2,clampi(int(pulse*17800),-32000,32000))
		bank[k]=make(data)
	for key in ["horn","wake","roar","crack","warn","snarl","spine","bite","inkjet","charge","heart","bolt","slice","hit","cast","return"]:
		bank[key]=voice(key)
	for k in ["kill","bossdown","clear","molt","steal","block","cat","tom","brush","wood","clang","catch","sale"]:
		bank[k]=resonance(k)
	heartbeat.stream=bank["heart"]
	heartbeat.volume_db=-7
	for j in 4:
		var a=player("Ambience" if j==3 else "Music")
		a.stream=score(j)
		a.volume_db=-30 if j<3 else -4
		a.play()
		if j<3: songs.append(a)
		else: sea=a
func score(j):
	var beat=[6400,4900,3480,4200][j]
	var notes=[[0,7,12,14,15,12,7,5,-2,5,10,12,14,10,7,5],[0,3,7,12,10,7,3,7,5,8,12,15,14,10,7,3],[0,0,7,3,0,12,7,3,-2,5,10,5,-4,3,8,3],[0]][j]
	var data=PackedByteArray()
	data.resize(beat*32*2)
	var wave=0.0
	for n in 32:
		var f=TAU*146.83*pow(2,(notes[n%notes.size()]+(5 if n>=16 else 0))/12.0)
		var bass=TAU*73.415*pow(2,(notes[(n/8*8)%notes.size()]+(5 if n>=16 else 0))/12.0)
		for i in beat:
			var t=float(i)/RATE
			var u=float(i)/beat
			var y=(sin(f*t)+.32*sin(f*2*t))*exp(-5*u)*minf(u*40,1)+.52*sin(bass*t)*sin(PI*u)
			if j>0 and n%2==0: y+=sin(520*t-370*t*t)*exp(-10*u)
			if j==2:
				# Low tom, fifth pedal and syncopated eighths
				var fall=TAU*(102*t-112*t*t)
				y=.56*y+.54*sin(73.415*TAU*t)*sin(PI*u)
				if n%8 in [0,3,6]: y+=1.36*sin(fall)*exp(-6*u)
				if n%8 in [2,7]: y+=randf_range(-.48,.48)*exp(-17*u)
				y+=.33*sin(f*.5*t)*sin(PI*u)
			if j==3:
				wave=.96*wave+.04*randf_range(-1,1)
				y=wave*(1.7+sin((n+u)*PI/8))
			data.encode_s16((n*beat+i)*2,int(y*(1600 if j==2 else 5600)))
	return make(data,true)
func mix(config,j):
	if mix_hash!=config.hash():
		mix_hash=config.hash()
		for k in ["Master","Music","Ambience","SFX"]:
			var idx=AudioServer.get_bus_index(k)
			AudioServer.set_bus_mute(idx,config[k]==0)
			AudioServer.set_bus_volume_db(idx,linear_to_db(maxf(.001,config[k]*.01)))
	if current==str(j): return
	current=str(j)
	for tween in fades:
		if tween.is_valid(): tween.kill()
	fades.clear()
	for i in 3:
		var tween=create_tween()
		fades.append(tween)
		tween.tween_property(songs[i],"volume_db",-3 if i==j else -60,.55)
func silence():
	for a in get_children():
		if a is AudioStreamPlayer:
			a.stop()
			a.stream=null
func play(k):
	if not bank.has(k) or Time.get_ticks_msec()-last.get(k,-500)<(280 if k in ["open","snarl","warn","bite","charge"] else 65): return
	last[k]=Time.get_ticks_msec()
	if k in ["kill","clear","bossdown","molt","steal","cat"]:
		var weight={"kill":1,"cat":2,"clear":3,"molt":4,"steal":4,"bossdown":5}
		if cadence.playing and weight[k]<cadence.get_meta("priority",0): return
		cadence.set_meta("priority",weight[k])
		cadence.volume_db=-5 if k=="kill" else -2
		cadence.pitch_scale=randf_range(.92,1.12) if k=="kill" else 1
		cadence.stream=bank[k]
		cadence.play()
		return
	if k in ["warn","snarl","charge","horn","wake","roar"]:
		if urgent.playing and k in ["warn","snarl"]: return
		urgent.stream=bank[k]
		urgent.volume_db=-4
		urgent.play()
		return
	if k=="hurt":
		if songs:
			for song in songs: song.volume_db-=5
			mix_hash=0
			current=""
		impact.stream=bank[k]
		impact.play()
		return
	for a in pool:
		if not a.playing:
			a.stream=bank[k]
			a.pitch_scale=randf_range(.95,1.05)
			a.volume_db=-8 if k in ["hover","whizz","hit","slice","foam","cast","return","open"] else -3
			a.play()
			return
func voice(k):
	var count=int(RATE*{"horn":1.45,"wake":1.1,"heart":.86,"bolt":.58,"roar":.7,"charge":.72,"warn":.34,"snarl":.42,"slice":.11,"hit":.09,"cast":.14,"return":.16}.get(k,.25))
	var data=PackedByteArray()
	data.resize(2*count)
	var lp=0.0
	var rng=RandomNumberGenerator.new()
	rng.seed=913
	for i in count:
		var t=i/float(RATE)
		var u=i/float(count)
		var n=rng.randf_range(-1,1)
		lp=lp*.87+.13*n
		var a=TAU*t
		var v=0.0
		match k:
			"horn","wake":
				var f=97.99 if k=="horn" else 196.0
				v=(sin(a*f)+.58*sin(a*f*1.503)+.32*sin(a*f*2.01))*.55*sin(PI*u)
			"heart":
				for beat in [0.0,.157]:
					var z=maxf(0,t-beat)
					v+=sin(TAU*z*(84-74*z))*exp(-18*z)
			"roar","snarl": v=(sin(a*(107-51*u)+.76*sin(97*t))+lp*2)*sin(PI*u)*.59
			"charge","warn": v=(sin(a*(230+160*u))*.48+lp)*sin(PI*u)
			"crack","bolt": v=(lp*2.2+sin(a*(135-89*u))*.61+n*.45*exp(-35*u))*exp(-3*u)
			"spine","slice": v=(n*.72+sin(a*(960-346*u))*.39)*exp(-4*u)
			"inkjet": v=lp+sin(a*(210+80*sin(t*39)))*.42
			"bite","hit": v=(sin(a*(235-128*u))+n*.7)*exp(-5*u)
			"cast","return": v=(lp*1.6+.39*sin(a*(335+u*(220 if k=="return" else -116))))*sin(PI*u)
		data.encode_s16(i*2,int(13200*clampf(v,-1,1)*minf(1,i/28.0)*minf(1,(count-i)/100.0)))
	return make(data,k=="heart")
func danger(low,zone,rage):
	if not heartbeat or not songs[2].stream: return
	if low!=alarm:
		alarm=low
		if low: heartbeat.play()
		else: heartbeat.stop()
	urgent.pitch_scale=[.88,1.22,.96,1.12,.78,.91][zone]
	songs[2].pitch_scale=[.93,1.08,1.14,.98,.9,1.04][zone]*(1.12 if rage else 1.0)

	if current!="2":
		accent_step=-1
		return
	var tick=int(songs[2].get_playback_position()*RATE/3480.0)%32
	if tick==accent_step: return
	accent_step=tick
	var phrase=LEADS[zone]
	var beat=GROOVE[zone][tick%16]
	if beat!="." or rage and tick%2==1:
		var drum=drums[tick%4]
		drum.stream=bank[{"T":"tom","s":"brush","x":"wood","C":"clang",".":"brush"}[beat]]
		drum.volume_db=-6 if beat=="T" else -12
		drum.pitch_scale=1+zone*.04
		drum.play()
	if tick%4==0 or (rage and tick%4==2) or tick%8 in [[3],[6],[3,5],[7],[1,6],[2,5]][zone]:
		var note=phrase[(tick/4)%8]+(5 if tick>=16 else 0)
		if tick%4==2: note-=5
		var voice_player=accents[(tick/2)%3]
		voice_player.pitch_scale=songs[2].pitch_scale*pow(2,note/12.0)
		voice_player.volume_db=-7 if tick%4==0 else -12
		voice_player.play()
const LEADS=[
	[-12,-5,-12,-9,-14,-7,-16,-9],
	[12,7,15,10,14,5,8,3],
	[0,3,0,7,5,-2,3,-4],
	[7,3,10,7,5,10,3,8],
	[0,7,3,12,10,5,8,3],
	[-12,0,7,12,10,5,3,-4]]
const GROOVE=["T..x..x.T.x.C.x.","T..sC...T.s...C.","Tx.Ts.x.Tx.Ts.x.","T...x..CT..x..s.","T.s..T.s..T.s..C","TC.sTx.sTC.sT.xs"]
func resonance(id):
	var tones={"kill":[216,444],"bossdown":[82,123,164,246,329],"clear":[294,440,587],"molt":[110,103,73],"steal":[220,330,493,659],"block":[523,784],"cat":[587,880,1175],"tom":[111],"brush":[1900],"wood":[408],"clang":[683],"catch":[392,493,784],"sale":[880,1175]}[id]
	var gap=.042 if id=="kill" else (.158 if id=="bossdown" else .088)
	var tail=.17 if id in ["kill","wood","brush"] else (.79 if id in ["bossdown","clear","molt"] else .33)
	var length=int(RATE*(tail+gap*(tones.size()-1)))
	var data=PackedByteArray()
	data.resize(length*2)
	var low=0.0
	for i in length:
		var y=0.0
		var noise=randf_range(-1,1)
		low=low*.87+.13*noise
		for j in tones.size():
			var t=i/float(RATE)-gap*j
			if t<0 or t>tail: continue
			var phase=TAU*tones[j]*t
			var body=sin(phase)+.28*sin(2.012*phase)+.13*sin(3.94*phase)
			match id:
				"kill","tom","bossdown": body=sin(phase*(1-.39*t/tail))+.56*sin(phase*.5)+low*2.2
				"brush": body=noise*.71
				"wood","block": body=.8*sin(phase)+.4*sin(phase*1.51)+noise*.16
				"molt": body=low*2.4+sin(phase+sin(74*t))
				"catch": body=sin(phase*(.88+.71*t))*.74+low
			y+=(body+.24*noise*exp(-125*t))*minf(t*560,1)*exp(-5*t/tail)
		data.encode_s16(i*2,int(13600*tanh(y)))
	return make(data)
