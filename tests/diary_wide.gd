extends SceneTree
var g
var n=2300
func _initialize():call_deferred("run")
func shot():
 g.clock+=1./30.
 g.queue_redraw()
 await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://")+"../take14/demo%04d.png"%n)
 n+=1
func run():
 g=load("res://slice/bay.tscn").instantiate();g.test=true
 root.add_child(g);g.set_process(false);g.meta.crew=0
 g.sound_cued.connect(func(k):print("SFX ",n," ",k))
 for item in [12,14,15]:
  var seed_id=[831,43,25][[12,14,15].find(item)]
  g.trip(seed_id)
  while item not in g.s.offers:
   seed_id+=1;g.trip(seed_id)
  print("TAKE ",n," ",seed_id," ",g.s.offers)
  g.page="map"
  for i in 45:
   if i%3==0 and i<39:g.s.rooms[str(i/3)].seen=true
   await shot()
  g.page="play"
  for i in 60:
   g.target=g.prize(g.s.offers.find(item)) if i<35 else Vector2(510,192)
   if i==35:g.offer(g.s.offers.find(item))
   g.tick(1./30.,Vector2.ZERO)
   await shot()
  g.enter(3)
  for k in 3:g.spawn(k+2,Vector2(380+k*63,192))
  for i in 90:
   g.target=Vector2(520,192);g.held=true
   g.tick(1./30.,Vector2.ZERO)
   await shot()
 g.trip(23);g.s.level=4;g.build_sea();g.enter(7)
 g.s.mods=[15,6,7];g.s.skills=[1,3];g.s.hp=7
 for i in 288:
  if i==1:g.cast(g.pools[0])
  if g.f and g.f.mode=="bite":g.hook_in()
  if g.f and g.f.mode=="fight":
   g.held=g.f.T<68
   if g.f.kind==2 and not g.f.locked:g.tick(1./30.,g.prompt_axis);await shot();continue
  if g.enemies:g.target=g.enemies[0].p;g.held=true
  g.tick(1./30.,Vector2.from_angle(i*.045) if g.enemies else Vector2.ZERO)
  await shot()
 print("TANK ",n)
 g.page="archive";g.meta.voyages=12
 for i in 180:
  if i==0:g.meta.records=[24,17,32,0,0,0,0,0,0,0,0,0,0,43,0,0,0,0]
  if i==54:g.meta.records=[32,20,38,79,47,145,184,0,0,0,0,0,29,45,38,0,0,0];g.meta.voyages=18
  if i==105:g.meta.records=[36,21,40,89,47,168,190,221,180,259,0,0,29,47,40,150,98,0];g.meta.voyages=26
  await shot()
 for stage in [1,5]:
  g.trip(83);g.s.level=stage;g.build_sea();g.enter(7)
  g.s.mods=[15,6,7];g.s.skills=[1,3];g.s.hp=7
  g.spawn(6,Vector2(350,120))
  for j in 216:
   g.target=g.enemies[0].p if g.enemies else Vector2.RIGHT
   g.held=j>70
   g.tick(1./30.,Vector2.from_angle(j*.05) if j>70 else Vector2.ZERO)
   await shot()
 print("DONE ",n)
 g.free();quit()
