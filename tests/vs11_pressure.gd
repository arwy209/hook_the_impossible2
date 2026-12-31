extends SceneTree
func _initialize():call_deferred("run")
func run():
 var g=load("res://slice/bay.tscn").instantiate()
 g.test=true;root.add_child(g)
 for kind in 3:
  var scores=[]
  for stage in 6:
   g.trip(113)
   g.s.level=stage;g.build_sea();g.enter(7)
   g.s.hp=9
   g.s.skills=[1,2,3];g.s.gear=[0,2];g.s.mods=[3,6,7];g.s.moon=true
   g.spawn(6,g.ship)
   var e=g.enemies[0]
   var time=0
   for j in 5400:
    if g.page!="play" or g.cd("final"):break
    time+=1
    g.target=e.p;g.held=kind>0
    var d=g.ship.direction_to(e.p)
    var motion=Vector2.ZERO
    if kind==2:
     motion=d if g.ship.distance_to(e.p)>141 else d.orthogonal()*(1 if j%192<96 else -1)
     if e.mode=="tell" and e.t<.15 and not g.cd("dash"):g.dash()
    g.tick(1./60.,motion)
   scores.append([snappedf(time/60.,.1),e.a,g.s.hp])
  print(["idle","turret","dodge"][kind],scores)
 g.free();quit()
