extends "res://tests/glass.gd"
func run():
 g=load("res://slice/bay.tscn").instantiate();g.test=true;root.add_child(g)
 g.trip(25);g.enter(12)
 var d=g.ship.distance_to(g.pools[0])
 for i in 45:frame()
 check(g.ship.distance_to(g.pools[0])<d,"sea pulls")
 fish()
 check(g.s.get("vortex",false) and not g.s.moon and not g.pools and g.s.bait==2,"steal vortex")
 g.meta.slot=JSON.parse_string(JSON.stringify(g.meta.slot));g.resume_trip()
 check(g.s.vortex and not g.pools,"resume")
 g.enter(3);g.spawn(3,g.ship+Vector2(95,50));g.aim=Vector2.RIGHT;g.attack()
 var e=g.enemies[0];var y=e.p.y
 for i in 8:g.dt=.016;g.weapon()
 check(e.p.y<y,"pull")
 g.enter(5);fish();check(g.s.vortex and g.s.moon,"stack")
 g.trip(25);check(not g.s.get("vortex",false),"reset")
 print("VORTEX ",checks," failures ",failures)
 g.free();quit(failures)
