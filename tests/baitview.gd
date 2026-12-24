extends SceneTree
var g
func _initialize(): call_deferred("run")
func snap(tag):
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://v3_"+tag+".png")
func run():
	g=load("res://port.tscn").instantiate()
	g.test_path="user://b%d.dat"%Time.get_ticks_usec()
	root.add_child(g)
	g.start(0)
	g.set_physics_process(false)
	var v=g.v
	v.s.bag.append(v.item_for(0))
	v.enter(8,12)
	v.ship=Vector2(320,180)
	g.run_action("baitFish")
	g.pointer=Vector2(320,92)
	v.ttl=0
	await snap("bait")
	v.primary(g.pointer)
	v.step(1.6,Vector2.ZERO)
	v.primary(g.pointer)
	for i in 1300:
		if not v.fish: break
		var f=v.fish
		v.held=v.PATTERNS[f.pattern][f.step][0]!=0 and f.T<77
		v.step(1./60,Vector2.ZERO)
	await snap("land")
	g.go("bag")
	await snap("bag")
	g.sound.music_slot.stop()
	g.sound.sea_slot.stop()
	g.queue_free()
	await process_frame
	await create_timer(.2).timeout
	quit()