extends SceneTree
var failures=0
func _initialize():call_deferred("run")
func check(ok,label):
 if not ok:
  failures+=1;printerr("FAIL ",label)
func run():
 var g=load("res://slice/bay.tscn").instantiate()
 g.test=true;root.add_child(g);g.set_process(false)
 var found={}
 for k in 96:
  g.trip(k)
  var ids=[]
  for id in g.s.offers:
   check(id>=12 and id<=15 and id not in ids,"opening")
   ids.append(id);found[id]=k
 check(found.size()==4,"coverage")
 for id in found:
  g.trip(found[id]);g.offer(g.s.offers.find(id))
  g.meta.slot=JSON.parse_string(JSON.stringify(g.meta.slot));g.resume_trip()
  check(g.s.mods==[id] and not g.s.offers,"save")
  g.enter(3);g.ship=Vector2(140,170);g.rocks=[];g.shoals=[]
  g.spawn(2,Vector2(258,170));g.spawn(2,Vector2(361,170))
  var first=g.enemies[0];var second=g.enemies[1]
  g.aim=Vector2.RIGHT;g.attack()
  var peak=g.bullets.size()
  for i in 70:
   g.dt=1./60.;g.weapon()
   peak=maxi(peak,g.bullets.size())
   if not g.hook:break
  check(not g.hook,"return")
  check(peak=={12:2,13:0,14:0,15:7}[id],"projectiles")
  check(first.max-first.hp==(9 if id in [13,14] else 5),"direct hit")
  check(second.max-second.hp==(9 if id==14 else 0),"pierce")
  print(id," shots ",peak," primary ",first.max-first.hp," secondary ",second.max-second.hp)
 print("VS13 failures ",failures)
 g.free();quit(int(failures>0))
