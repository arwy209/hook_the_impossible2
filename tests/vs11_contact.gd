extends SceneTree
var failures=0
func check(ok,msg):
 print(msg," ",ok)
 if not ok:failures+=1
func _initialize():call_deferred("run")
func run():
 var g=load("res://slice/bay.tscn").instantiate()
 g.test=true;root.add_child(g);g.trip(112)
 g.rocks=[Vector2(350,180)];g.shoals=[Vector2(440,180)]
 check(g.blocked(Vector2(315,180),Vector2(385,180)),"reef blocks line")
 check(not g.blocked(Vector2(395,180),Vector2(485,180)),"kelp passes line")
 check(g.clamp_sea(Vector2(440,180)).distance_to(Vector2(440,180))>=32,"kelp blocks hull")
 g.fire(Vector2(331,180),Vector2(400,0),4)
 g.fire(Vector2(421,180),Vector2(400,0),4)
 g.tick(.025,Vector2.ZERO)
 check(g.bullets.size()==1 and g.bullets[0].p.x>420,"reef stops enemy fire")
 g.spawn(2,Vector2(405,230))
 var e=g.enemies[0]
 var before=e.p
 g.strike(e,6);g.strike(e,4,g.SEA)
 check(e.number.damage==10 and e.hurt>0 and g.pause_hit>0,"batch and flash")
 g.tick(.016,Vector2.ZERO)
 check(e.p==before,"hitstop")
 for j in 5:g.tick(.016,Vector2.ZERO)
 check(e.p.distance_to(g.ship)>before.distance_to(g.ship),"recoil")
 g.strike(e,100)
 check(g.motes.any(func(m):return m.k==6),"finish")
 g.enter(7);g.spawn(6,g.ship)
 g.timer.intro=0;g.timer.undertow=0
 g.tick(.016,Vector2.ZERO)
 var hp=g.s.hp
 for j in 45:g.tick(.016,Vector2.ZERO)
 check(g.s.hp==hp and g.enemies[0].has("sink"),"no undertow damage during tell")
 for j in 15:g.tick(.016,Vector2.ZERO)
 check(g.s.hp==hp-2,"undertow resolves")
 g.free();quit(int(failures>0))
