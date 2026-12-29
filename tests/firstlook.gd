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
 if FileAccess.file_exists("user://lantern_03.json") or FileAccess.file_exists("user://lantern_03.json.bak"):quit(3);return
 g=load("res://slice/bay.tscn").instantiate();root.add_child(g)
 press(KEY_ENTER)
 verify(g.page=="play","title")
 click(g.pools[0],true);click(g.pools[0],false)
 for j in 290:
  if g.f and g.f.mode=="bite":click(g.pools[0],true)
  g.tick(1./60.,Vector2.ZERO)
 click(Vector2.ZERO,false)
 verify(g.s.bait==3 and g.s.bag.size()==1,"mouse first land")
 press(KEY_F)
 verify(g.pick==1 and g.s.chain==-1,"bait unhook")
 press(KEY_1);verify(g.pick==0 and g.s.chain==0,"key 1")
 g.enter(3);g.spawn(3,g.ship+Vector2(184,0))
 var e=g.enemies[0]
 for i in 200:
  g.tick(1./60.,Vector2.ZERO)
  if e.mode=="rest":break
 var ev=InputEventMouseButton.new()
 ev.position=e.p;ev.button_index=2;ev.pressed=true;g._input(ev)
 for i in 110:g.tick(1./60.,Vector2.ZERO)
 verify(g.s.skills==[2] and not g.pull,"auto latch")
 g.enter(7);g.cast(g.pools[0])
 for j in 900:
  if g.f and g.f.mode=="bite":g.hook_in()
  if not g.f:break
  if g.f.breach:
   verify(g.enemies.is_empty(),"no escort");press(KEY_X);break
  g.held=g.f.kind!=0
  g.tick(1./60.,Vector2.DOWN if g.f.kind==2 else Vector2.ZERO)
 verify(g.boss_mode and g.enemies.size()==1,"single boss");g.free();quit(failed)

