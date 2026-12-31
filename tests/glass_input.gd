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
 verify(g.page=="crew","crew")
 press(KEY_DOWN);press(KEY_ENTER)
 verify(g.focus==4 and g.page=="crew","Mira locked costume")
 press(KEY_UP);press(KEY_RIGHT)
 click(Vector2(503,185),true);click(Vector2(503,185),false)
 verify(g.focus==6 and g.owner_slot()==1,"Selene own outfit")
 press(KEY_LEFT);press(KEY_LEFT);press(KEY_DOWN)
 verify(g.focus==5 and g.owner_slot()==3,"Ren uniform")
 click(Vector2(293,190),true);click(Vector2(293,190),false)
 verify(g.focus==3,"back to original")
 for i in [0,1,2]:
  var at=g.crew_cell(i).get_center()
  click(at,true);click(at,false)
  verify(g.focus==i and g.page=="crew","preview "+str(i))
 click(Vector2(424,309),true);click(Vector2(424,309),false)
 verify(g.page=="play" and g.crew_id()==5,"diver sets sail")
 # Straight sailing tests need a fixed clear lane. vs11_routes covers reef navigation.
 g.trip(15)
 click(g.pools[0],true);click(g.pools[0],false)
 for j in 290:
  if g.f and g.f.mode=="bite":click(g.pools[0],true)
  g.tick(1./60.,Vector2.ZERO)
 click(Vector2.ZERO,false)
 verify(g.s.bait==2 and g.s.bag.size()==1,"mouse first land")
 press(KEY_F);verify(g.s.chain==-1 and g.pick==1,"bait unchains now")
 press(KEY_1);verify(g.s.chain==0 and g.pick==0,"hotkey returns bait to chain")
 click(Vector2(22,340),true);click(Vector2(22,340),false)
 verify(g.s.chain==-1,"click slot unmount")
 press(KEY_1);press(KEY_I);press(KEY_F)
 verify(g.s.chain==-1 and g.pick==1,"hold bait also exclusive")
 var chosen=g.s.offers[1]
 click(g.prize(1),true);click(g.prize(1),false)
 verify(g.s.mods==[chosen] and not g.f,"take selected equipment")

 press(KEY_TAB);press(KEY_ENTER)
 verify(g.s.node==0 and g.page=="play","map cannot travel")
 var dest=g.exits()[0]
 for j in 290:
  if g.s.node==dest:break
  var p=g.gate(dest)
  g.tick(1./60.,g.ship.direction_to(p))
 verify(g.s.node==dest,"sail")
 press(KEY_ESCAPE);press(KEY_DOWN);press(KEY_DOWN);press(KEY_ENTER)
 press(KEY_LEFT);press(KEY_ESCAPE);press(KEY_DOWN);press(KEY_DOWN);press(KEY_DOWN);press(KEY_ENTER)
 verify(g.page=="title","return")
 g.free()
 g=load("res://slice/bay.tscn").instantiate();root.add_child(g)
 press(KEY_ENTER)
 verify(g.crew_id()==5 and g.s.node==dest and g.s.bait==2 and g.s.bag.size()==1 and int(g.meta.music)==46 and g.pick==1 and g.s.chain==-1 and g.s.mods==[chosen],"disk resume")
 for slot in [4,5,6,7]:
  g.page="crew";g.focus=[0,3,1,2][slot-4]
  g.meta.records.fill(1)
  click(Vector2(503,185),true);click(Vector2(503,185),false)
  var wanted=[2,3,6,7][slot-4]
  verify(g.focus==slot and g.outfit_open(wanted),"wardrobe "+str(wanted))
  press(KEY_ENTER);g.save_calm()
  g.free();g=load("res://slice/bay.tscn").instantiate();root.add_child(g)
  press(KEY_ENTER)
  verify(g.page=="play" and g.crew_id()==wanted,"saved outfit "+str(wanted))
 g.free();quit(failed)
