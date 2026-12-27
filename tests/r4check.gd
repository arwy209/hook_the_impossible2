extends SceneTree
var g
var failures=[]
var n=0
var frames=0
func _initialize():call_deferred("run")
func check(ok,name):
	n+=1
	if not ok:
		failures.append(name)
		print("FAIL ",name)

func push(k):
	var event=InputEventKey.new()
	event.pressed=true
	event.keycode=k
	root.push_input(event,true)
	event.pressed=false
	root.push_input(event,true)

func render(name=""):
	g.clock=frames/30.
	g.queue_redraw()
	await RenderingServer.frame_post_draw
	frames+=1
	if name:
		var im=root.get_texture().get_image()
		check(im.get_size()==Vector2i(640,360),name+" dimensions")
		im.save_png("user://r2_r4_"+name+".png")

func frames_of(num,move=Vector2.ZERO):
	for k in num:
		if g.v:
			for tick in 2:g.v.step(1./60,move)
		await render()

func run():
	g=load("res://port.tscn").instantiate()
	g.test_path="user://art_test_%d.tmp"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	g.set_process(false)
	await render("title")
	await frames_of(28)
	push(KEY_F6)
	check(g.study==1 and g.v and not g.home.file,"isolated silver")
	await frames_of(13,Vector2.RIGHT)
	await render("silver")
	g.v.primary(g.pointer)
	check(g.v.fish and g.v.fish.id==0,"silver selected")
	push(KEY_F7)
	var r=g.v
	check(g.study==2 and r.role()==1 and r.bait().id==2 and r.s.mounted.size()==1,"seed loadout")
	check(r.inside_cape(Vector2(35,61),0) and not r.obstacle(Vector2(319,74)),"headland")
	for dir in [Vector2.RIGHT,Vector2.LEFT,Vector2.UP,Vector2.DOWN]:
		check(not r.obstacle(r.Atlas.entrance(dir)),"exit")
	var at=r.ship
	r.ship=Vector2(40,67)
	check(not r.obstacle(r.ship+Vector2.RIGHT) and r.obstacle(r.ship+Vector2.LEFT),"escape old shoreline save")
	r.ship=at
	check(g.pix.tiles.size()==28,"asset count")
	for key in g.pix.tiles:
		var im=g.pix.tiles[key].get_image()
		var clean=true
		for x in im.get_width():
			for y in im.get_height():
				if im.get_pixel(x,y).a not in [0.,1.]:clean=false
		check(clean,key+" hard alpha")
	check(g.pix.tiles.ch_skiff_cat.get_size()==Vector2(256,32),"cat sheet")
	await frames_of(18,Vector2.RIGHT)
	await render("trail")
	r.primary(g.pointer)
	check(r.fish and r.fish.id==3,"crab selected")
	for i in 60:
		if not r.fish or r.fish.stage=="bite":break
		await frames_of(1)
	r.primary(g.pointer)
	check(r.fish and r.fish.stage=="fight" and 4 in r.fish.mods and r.s.bag.size()==1,"shrimp spent")
	await render("feed")
	for i in 240:
		if not r.fish or r.fish.surface:break
		r.held=r.PATTERNS[r.fish.pattern][r.fish.step][0]!=0 and r.fish.T<77
		await frames_of(1)
	check(r.fish and r.fish.surface,"crab emerged")
	await render("breach")
	r.drop_line()
	check(not r.fish and r.room.foes.back().id==3 and 4 in r.room.foes.back().mods,"released crab keeps lightning")
	await frames_of(16)
	await render("released")
	var crab=r.room.foes.back()
	r.ship=crab.p+Vector2(-82,0)
	r.halt=0
	crab.state="rest"
	crab.wait=1.5
	g.pointer=crab.p
	r.take_shadow(crab.p)
	check(r.pull and r.pull.e==crab,"lock")
	for j in 60:
		if not r.pull or r.pull.ready>0:break
		r.tick_pull(1./30,Vector2.LEFT)
		await render()
	r.release()
	check(crab.lost==0 and 0 in r.s.traits and 4 in r.s.traits and r.s.tide==2,"transfer")
	await frames_of(9)
	await render("stolen")
	await frames_of(17)
	r.aim=Vector2.RIGHT
	r.primary(crab.p)
	await frames_of(5)
	await render("recast")
	await frames_of(10)
	push(KEY_F8)
	r=g.v
	check(g.study==3 and r.role()==9 and not g.home.file,"boss entrance")
	g.pointer=Vector2(390,162)
	r.primary(g.pointer)
	check(r.room.foes.size()==1 and r.room.foes[0].id==48 and 4 in r.room.foes[0].mods,"boss bite")
	await render("king")
	await frames_of(38)
	r.halt=0
	r.intro=-1
	var boss=r.room.foes[0]
	r.ship=Vector2(290,180)
	boss.p=Vector2(359,162)
	r.start_tell(boss)
	for j in 75:
		if j==18:await render("windup")
		if j==29:await render("slam")
		await frames_of(1)
	for k in 3:
		var a=r.spawn(0,Vector2(160+k*135,130),2.,false,[3,11,39][k])
		a.state="swim"
	await render("species")
	push(KEY_F9)
	check(g.study==0 and g.v==null and g.page=="title" and not FileAccess.file_exists(g.test_path),"exit no save")
	print("R4 checks ",n," / ",failures," frames ",frames)
	g.sound.music_slot.stop()
	g.sound.sea_slot.stop()
	g.queue_free()
	await process_frame
	await create_timer(.25).timeout
	quit(1 if failures else 0)
