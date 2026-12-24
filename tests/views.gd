extends SceneTree
var g
func _initialize(): call_deferred("run")
func snap(tag):
	await process_frame
	await RenderingServer.frame_post_draw
	var p="user://r1_"+tag+".png"
	print(ProjectSettings.globalize_path(p),root.get_texture().get_image().save_png(p))

func run():
	g=load("res://port.tscn").instantiate()
	g.test_path="user://qa%d.dat"%Time.get_ticks_usec()
	root.add_child(g)
	await snap("title")
	g.start(0)
	g.set_physics_process(false)
	await snap("first")
	g.v.primary(Vector2(390,162))
	g.v.step(1.6,Vector2.ZERO)
	await snap("bite")
	g.v.primary(Vector2(390,162))
	await snap("fight")
	for i in 200: g.v.step(1.0/60,Vector2.ZERO)
	g.home.finish()
	g.finish_port()
	await snap("port")
	for p in ["chart","book","forge","settings","cats"]:
		g.go(p)
		await snap(p)
	g.home.d.open[2]=true
	g.home.d.marks[2]=1
	g.home.sail(2)
	g.launch()
	g.v.enter(3)
	g.v.primary(Vector2(390,162))
	g.v.halt=0
	g.v.intro=-1
	g.v.start_tell(g.v.room.foes[0])
	await snap("boss")
	g.go("map")
	await snap("map")
	g.english=true
	g.go("settings")
	await snap("english")
	g.go("keys")
	await snap("bindings")
	g.sound.music_slot.stop()
	g.sound.sea_slot.stop()
	g.queue_free()
	await process_frame
	await create_timer(.2).timeout
	quit()
