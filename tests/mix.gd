extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var g=load("res://sea.tscn").instantiate()
	g.file="user://mix08.cfg"
	root.add_child(g)
	g.profile.tutorial=true
	g.begin(73)
	g.region(5)
	g.enter(11)
	g.god=true
	g.sound.mix(g.config,2)
	DirAccess.make_dir_recursive_absolute("user://oct")
	var tap=AudioEffectCapture.new()
	tap.buffer_length=12.0
	AudioServer.add_bus_effect(0,tap)
	for j in 18:
		await create_timer(.45).timeout
		if j==7:
			g.cast(Vector2.RIGHT)
			g.play("charge")
		if j==10: g.play("bolt")
		if j==12:
			g.god=false
			g.inv=0
			g.hurt("声场回测",4)
			g.god=true
			g.enemies[0].h=620
		if j>12: g.cast(Vector2.RIGHT)
	var data=tap.get_buffer(tap.get_frames_available())
	var stream=AudioStreamWAV.new()
	var bytes=PackedByteArray()
	bytes.resize(data.size()*2)
	var peak=0.0
	var rms=0.0
	for i in data.size():
		var x=(data[i].x+data[i].y)*.5
		peak=maxf(peak,absf(x))
		rms+=x*x
		bytes.encode_s16(i*2,clampi(int(x*32767),-32768,32767))
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate=int(AudioServer.get_mix_rate())
	stream.data=bytes
	print("mix seconds ",data.size()/AudioServer.get_mix_rate()," peak ",peak," rms ",sqrt(rms/maxi(1,data.size()))," dropped ",tap.get_discarded_frames())
	assert(data.size()>stream.mix_rate*7 and peak>.01 and peak<1 and tap.get_discarded_frames()==0)
	assert(stream.save_to_wav("user://oct/boss.wav")==OK)
	AudioServer.remove_bus_effect(0,AudioServer.get_bus_effect_count(0)-1)
	g.set_process(false)
	g.sound.silence()
	await create_timer(.4).timeout
	g.queue_free()
	await process_frame
	print("PASS mix")
	quit()
