extends SceneTree
var g
var failures=[]
func _initialize(): call_deferred("test")
func check(b,name):
	if not b: failures.append(name)
func key(code,on=true):
	var e=InputEventKey.new()
	e.keycode=code
	e.pressed=on
	Input.parse_input_event(e)
	Input.flush_buffered_events()
func press(code):
	key(code)
	key(code,false)
func click(p,on=true):
	var e=InputEventMouseButton.new()
	e.pressed=on
	e.button_index=1
	e.position=p
	root.push_input(e,true)
func test():
	g=load("res://port.tscn").instantiate()
	g.test_path="user://buttonQA%d.dat"%Time.get_ticks_usec()
	root.add_child(g)
	await process_frame
	await process_frame
	click(Vector2(102,285))
	await process_frame
	if g.v==null:
		print("failed click ",g.page)
		quit(1)
		return
	g.set_physics_process(false)
	click(Vector2(390,162))
	click(Vector2(390,162),false)
	print(g.page,g.pointer,g.v.fish)
	for j in 94:
		g._physics_process(1./60)
		if g.v.fish and g.v.fish.stage=="bite": break
	click(Vector2(390,162))
	print("after bite ",g.v.fish)
	for j in 160: g._physics_process(1./60)
	click(Vector2(390,162),false)
	print(g.page,g.v.msg,g.v.fish,g.v.s.bag)
	check(g.v.s.bag.size()==1,"reel")
	key(KEY_W)
	for j in 78: g._physics_process(1./60)
	key(KEY_W,false)
	print("travel ",g.v.ship,g.v.s.node,g.v.s.map)
	check(g.v.s.node==8,"up")
	press(KEY_TAB)
	check(g.page=="map","map")
	press(KEY_TAB)
	key(KEY_S)
	for j in 65: g._physics_process(1./60)
	key(KEY_S,false)
	check(g.v.s.node==12,"back")
	press(KEY_B)
	check(g.page=="build","build")
	press(KEY_ESCAPE)
	press(KEY_F)
	check(g.page=="bait","bait")
	g.run_action("feed0")
	check(g.v.bait().id==0,"feed")
	print("INPUT ",failures)
	quit(0 if not failures else 1)
