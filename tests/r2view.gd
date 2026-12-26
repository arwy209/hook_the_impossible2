extends SceneTree
var g
func _initialize():call_deferred("run")
func snap(tag):
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://r2_"+tag+".png")
func run():
	g=load("res://port.tscn").instantiate()
	g.test_path="user://r2view%d.dat"%Time.get_ticks_usec()
	root.add_child(g)
	g.start(0)
	g.set_physics_process(false)
	await snap("start")
	var v=g.v
	v.primary(Vector2(390,162))
	v.step(1.6,Vector2.ZERO)
	v.primary(Vector2(390,162))
	for i in 168:v.step(.01667,Vector2.ZERO)
	for tag in ["bag","bait","map","build","trade","pause"]:
		g.go(tag)
		await snap(tag)
	g.run_action("feed0")
	v.enter(8,12)
	v.ship=Vector2(320,180)
	v.primary(v.ship)
	v.step(1.6,Vector2.ZERO)
	v.primary(v.ship)
	for i in 1400:
		if not v.fish:break
		var f=v.fish
		v.held=v.PATTERNS[f.pattern][f.step][0]!=0 and f.T<77
		v.step(.01667,Vector2.ZERO)
		if f.surface:break
	await snap("break")
	v.drop_line()
	await snap("battle")
	v.s.moon=true
	await snap("moon")
	v.boss_win()
	g.go("prize")
	await snap("prize")
	g.go("cross")
	await snap("cross")
	g.home.finish()
	g.finish_port()
	for tag in ["win","port","book","museum","crew"]:
		g.go(tag)
		await snap(tag)
	g.details=0
	g.go("detail")
	await snap("detail")
	g.sound.music_slot.stop()
	g.sound.sea_slot.stop()
	g.queue_free()
	await process_frame
	await create_timer(.2).timeout
	quit()
