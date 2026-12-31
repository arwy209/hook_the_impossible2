extends SceneTree
# Grid clearance check in physical coordinates, independent of graph connectivity.
func _initialize():
 call_deferred("run")
func run():
 var g=load("res://slice/bay.tscn").instantiate()
 g.test=true;root.add_child(g)
 var fails=0
 var layouts={}
 var checks=0
 for seed_id in 48:
  g.trip(seed_id)
  g.s.level=seed_id%6;g.build_sea()
  for i in g.s.rooms.size():
   g.enter(i);layouts[g.layout_id]=true
   var grid=AStarGrid2D.new()
   grid.region=Rect2i(0,0,57,23);grid.cell_size=Vector2(10,10)
   grid.offset=Vector2(40,70);grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER;grid.update()
   for obstacle in g.rocks+g.shoals:
    for x in range(maxi(0,int((obstacle.x-40)/10)-4),mini(57,int((obstacle.x-40)/10)+5)):
     for y in range(maxi(0,int((obstacle.y-70)/10)-4),mini(23,int((obstacle.y-70)/10)+5)):
      if obstacle.distance_to(Vector2(40+10*x,70+10*y))<34:grid.set_point_solid(Vector2i(x,y))
   for n in g.exits():
    var goal=Vector2i(((g.gate(n)-grid.offset)/10.).round()).clamp(Vector2i.ZERO,Vector2i(56,22))
    checks+=1
    if grid.get_id_path(Vector2i(23,12),goal).is_empty():
     fails+=1;print("blocked ",seed_id," ",i," ",n)
 print("Routes ",checks," layouts ",layouts.size()," failures ",fails)
 g.free();quit(int(fails>0 or layouts.size()!=8))
