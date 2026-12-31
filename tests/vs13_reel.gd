extends SceneTree
var g
var ix=0
func _initialize():call_deferred("run")
func frame():
 g.clock=ix/24.
 g.queue_redraw()
 await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://")+"../reel13/%04d.png"%ix)
 ix+=1
func run():
 g=load("res://slice/bay.tscn").instantiate();g.test=true
 root.add_child(g);g.set_process(false)
 for j in 48:await frame()
 for k in [0,4,1,6,2,7,3,5]:
  g.page="crew";g.focus=k
  for j in 16:await frame()
 for id in range(12,16):
  g.meta.crew=0;g.trip(15)
  for seed_id in 64:
   g.trip(seed_id)
   if id in g.s.offers:break
  g.offer(g.s.offers.find(id))
  g.enter(3);g.rocks=[];g.shoals=[];g.ship=Vector2(160,169)
  g.spawn(2,Vector2(322,169));g.spawn(4,Vector2(395,169));g.spawn(5,Vector2(357,103))
  for j in 72:
   for t in (3 if j%2 else 2):
    g.target=Vector2(442,169);g.held=true;g.tick(1./60.,Vector2.ZERO)
   await frame()
 g.meta.crew=5;g.trip(12);g.enter(3)
 g.spawn(2,Vector2(417,199));g.spawn(5,Vector2(130,100));g.spawn(8,Vector2(452,246))
 for j in 115:
  for t in (3 if j%2 else 2):
   g.target=g.enemies[0].p if g.enemies else g.ship
   g.held=true;g.tick(1./60.,Vector2.from_angle(j*.054))
  await frame()
 g.trip(113);g.s.level=5;g.build_sea();g.enter(7)
 g.s.hp=9;g.s.skills=[1,2,3];g.s.gear=[0,2];g.s.mods=[12,3,6,7];g.s.moon=true
 g.spawn(6,g.ship)
 var e=g.enemies[0]
 var step=0
 for j in 390:
  for t in (3 if j%2 else 2):
   if g.page!="play":break
   g.target=e.p;g.held=true
   var d=g.ship.direction_to(e.p)
   var motion=d if g.ship.distance_to(e.p)>141 else d.orthogonal()*(1 if step%192<96 else -1)
   if e.mode=="tell" and e.t<.15 and not g.cd("dash"):g.dash()
   g.tick(1./60.,motion);step+=1
  await frame()
 g.free();quit()
