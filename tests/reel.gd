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
 if FileAccess.file_exists("user://lantern_04.json") or FileAccess.file_exists("user://lantern_04.json.bak"):quit(3);return
 g=load("res://slice/bay.tscn").instantiate();root.add_child(g)
 press(KEY_ENTER)
 verify(g.page=="play","title")
 click(g.pools[0],true)
 for i in 190:g.tick(1./60.,Vector2.ZERO)
 verify(g.f and g.f.mode=="fight","early hold")
 print("held from cast, bag ",g.s.bag.size()," f ",g.f.get("mode","none"))
 click(g.ship,false);g.trip(121)
 click(g.pools[0],true);click(g.ship,false)
 for i in 180:
  if g.f.mode=="bite":break
  g.tick(1./60.,Vector2.ZERO)
 click(g.ship,true)
 var start=g.f.T
 for i in 60:g.tick(1./60.,Vector2.ZERO)
 print("60 frames T ",start," > ",g.f.T)
 verify(g.f.T-start>8,"visible tension")
 g.free();quit(failed)
