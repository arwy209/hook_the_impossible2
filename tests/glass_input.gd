extends SceneTree
# Run with dedicated APPDATA only. Decline to touch an existing save.
var g
var failed=0
func _initialize():call_deferred("run")
func press(k):
 var ev=InputEventKey.new()
 ev.keycode=k;ev.pressed=true;g._input(ev)
 ev.pressed=false;g._input(ev)
func click(p,on):
 var ev=InputEventMouseButton.new()
 ev.position=p;ev.button_index=1;ev.pressed=on;g._input(ev)
func verify(value,title):
 print(title,": ",value)
 if not value:failed+=1
func run():
 if FileAccess.file_exists("user://lantern_02.json") or FileAccess.file_exists("user://lantern_02.json.bak"):quit(3);return
 g=load("res://slice/bay.tscn").instantiate();root.add_child(g)
 press(KEY_ENTER)
 verify(g.page=="play","title")
 click(g.pools[0],true);click(g.pools[0],false)
 for j in 290:
  if g.f and g.f.mode=="bite":click(g.pools[0],true)
  g.tick(1./60.,Vector2.ZERO)
 click(Vector2.ZERO,false)
 verify(g.s.bait==3 and g.s.bag.size()==1,"mouse first land")
 press(KEY_I);press(KEY_ENTER);press(KEY_ESCAPE)
 verify(g.s.chain==-1,"unmount")
 press(KEY_TAB);press(KEY_ENTER)
 verify(g.s.node==1,"sail")
 press(KEY_ESCAPE);press(KEY_DOWN);press(KEY_DOWN);press(KEY_ENTER)
 press(KEY_LEFT);press(KEY_ESCAPE);press(KEY_DOWN);press(KEY_DOWN);press(KEY_DOWN);press(KEY_ENTER)
 verify(g.page=="title","return")
 g.free()
 g=load("res://slice/bay.tscn").instantiate();root.add_child(g)
 press(KEY_ENTER)
 verify(g.s.node==1 and g.s.bait==3 and g.s.bag.size()==1 and int(g.meta.music)==46,"disk resume")
 g.free();quit(failed)


