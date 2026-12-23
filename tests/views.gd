extends SceneTree
var g
func _initialize():
	call_deferred("run")

func snap(tag):
	await process_frame
	await RenderingServer.frame_post_draw
	var file="user://"+tag+".png"
	print(ProjectSettings.globalize_path(file),root.get_texture().get_image().save_png(file))

func click(x,y):
	var e=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.position=Vector2(x,y)
	e.pressed=true
	root.push_input(e,true)
	e.pressed=false
	root.push_input(e,true)
	await process_frame

func run():
	g=load("res://port.tscn").instantiate()
	g.home.path="user://viewtest_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	await snap("port")
	await click(306,275)
	await snap("map")
	await click(510,293)
	await snap("sea")
	if not g.v:
		quit(1)
		return
	await click(102,114)
	g.set_process(false)
	while not g.v.fish.is_empty() and not g.v.fish.surface:
		g.v.hold=not g.v.fish.out
		g.v.tick(1.0/60,Vector2.ZERO)
	g.queue_redraw()
	await snap("pull")
	if not g.v.fish or not g.v.fish.surface:
		quit(2)
		return
	g.v.release(true)
	g.v.begin(3,Vector2(379,101))
	while not g.v.fish.surface:
		g.v.hold=not g.v.fish.out
		g.v.tick(1.0/60,Vector2.ZERO)
	g.v.release(true)
	for i in 90: g.v.tick(1.0/60,Vector2.ZERO)
	g.queue_redraw()
	await snap("fight")
	g.dock(true)
	g.home.d.open.fill(true)
	g.home.d.coins=900
	g.home.d.seen.fill(30)
	g.home.d.goods.fill(3)
	g.home.d.wins.fill(2)
	g.home.d.echo.fill(true)
	g.home.d.tools.fill(10)
	for i in 6:
		g.home.pack=[3,5]
		g.selected=i
		g.start()
		g.v.cargo=[3,1,12]
		g.v.challenge()
		g.queue_redraw()
		if i==2: await snap("intro")
		for j in 320:
			g.v.tick(1.0/60,Vector2.ZERO)
			if g.v.foes[0].state=="tell" and g.v.foes[0].time<.3: break
		g.queue_redraw()
		await snap("boss"+str(i))
		g.go("build")
		if i==0: await snap("build")
		g.dock(true)
	g.home.d.kills.fill(1)
	g.home.d.mirror=true
	g.home.d.storms.fill(1)
	g.home.d.seen[31]=0
	g.selected=0
	g.start()
	g.queue_redraw()
	await snap("return")
	g.v.right_click(g.v.shadow_pos())
	g.queue_redraw()
	await snap("shadow")
	g.dock(true)
	for k in ["craft","pack","cats","market","help","news","book"]:
		g.go(k)
		await snap(k)
		if k in ["craft","pack","book"]:
			for leaf in (4 if k=="pack" else (6 if k=="book" else 3)):
				g.leaf=leaf
				g.queue_redraw()
				await snap(k+str(leaf+1))
	for p in g.sound.players: p.stop()
	g.queue_free()
	await create_timer(.55).timeout
	quit()
