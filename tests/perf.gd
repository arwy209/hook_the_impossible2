extends SceneTree
var g
func _initialize(): call_deferred("run")
func run():
	g=load("res://port.tscn").instantiate()
	g.test_path="user://perf%d.dat"%Time.get_ticks_usec()
	root.add_child(g)
	g.start(0)
	g.set_physics_process(false)
	root.size=Vector2i(1920,1080)
	for n in 6:
		g.v.spawn(n,Vector2(310,180)+Vector2.RIGHT.rotated(TAU*n/6)*105,.4+n*.1)
	var samples=[]
	var last=Time.get_ticks_usec()
	for i in 480:
		g.v.s.hp=8
		if i%10==0:
			for j in 12: g.v.bolt(Vector2(320,180),Vector2.RIGHT.rotated(i*.07+TAU*j/12),2,160,220)
		g.v.step(1./60,Vector2.ZERO)
		await RenderingServer.frame_post_draw
		var t=Time.get_ticks_usec()
		if i>=60: samples.append((t-last)/1000.)
		last=t
	samples.sort()
	print("window ",root.size," samples ",samples.size()," median ms ",samples[210]," p95 ",samples[399]," worst ",samples.back())
	g.sound.music_slot.stop()
	g.sound.sea_slot.stop()
	g.queue_free()
	await process_frame
	await create_timer(.2).timeout
	quit()