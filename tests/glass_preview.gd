extends SceneTree
var g
var n=0
func _initialize():call_deferred("run")
func shot():
 g.queue_redraw()
 await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://")+"../deep_frames/demo%04d.png"%n)
 n+=1
func run():
 g=load("res://slice/bay.tscn").instantiate();g.test=true
 root.add_child(g);g.set_process(false)
 for i in 18:
  g.clock+=.1;await shot()
 g.trip(831)
 for j in 470:
  g.clock+=1./60.
  if j==13:g.offer(0)
  if j==20:g.cast(g.pools[1])
  if g.f and g.f.mode=="bite" and g.f.t>.21:g.hook_in()
  if g.f and g.f.mode=="fight":g.held=(g.f.kind!=0 and g.f.T<72) or g.f.T<26
  g.tick(1./60.,Vector2.ZERO)
  if j%6==0:await shot()
 g.enter(3);g.cycle()
 for j in 662:
  g.clock+=1./60.
  var move=Vector2.ZERO
  if j==32:g.cast(g.pools[0])
  if g.f and g.f.mode=="bite" and g.f.t>.21:g.hook_in()
  if g.f and g.f.mode=="fight":
   g.held=(g.f.kind!=0 and g.f.T<72) or g.f.T<26
   if g.f.kind==2 and not g.f.locked:move=g.prompt_axis
   if g.f.breach and g.f.prog>53:g.drop()
  elif g.enemies:
   g.target=g.enemies.back().p
   if g.pull:
    move=g.pull.e.p.direction_to(g.ship)
    if g.pull.v>=1:g.resolve()
   elif g.enemies.back().mode=="rest" and g.enemies.back().extra==1 and not g.enemies.back().lost:g.steal()
   elif j>501:g.held=true
  g.tick(1./60.,move)
  if j%6==0:await shot()
 g.trip(43);g.blood_bait()
 for j in 690:
  g.clock+=1./60.
  if j==2:g.cast(g.pools[0])
  var axis=Vector2.ZERO
  if g.f and g.f.mode=="bite":g.hook_in()
  if g.f and g.f.mode=="fight":
   g.held=(g.f.kind!=0 and g.f.T<72) or g.f.T<26
   if g.f.kind==2 and not g.f.locked:axis=g.prompt_axis
  if g.enemies and not axis:axis=Vector2.from_angle(j*.027)
  g.tick(1./60.,axis)
  if j%6==0 and (j%18==0 or g.reveal):await shot()
  if g.reveal and g.timer.reveal<.65:break
 g.enter(3);g.spawn(2,g.ship+Vector2(154,0));g.enemies[0].t=.3
 for j in 128:
  g.clock+=1./60.;g.target=g.enemies[0].p if g.enemies else g.ship
  if j==23:g.held=true
  if j==53:g.rip();g.held=false
  g.tick(1./60.,Vector2.ZERO)
  if j%4==0:await shot()
 g.enter(6);g.s.level=3;g.s.skills=[1,3,2];g.s.mods=[3,6,9,7];g.s.moon=true;g.s.hp=9
 for k in [7,8,9,10]:g.spawn(k,Vector2(120+(k-7)*133,95+(k-7)*54))
 for j in 307:
  g.clock+=1./60.;g.target=g.enemies.back().p if g.enemies else g.ship;g.held=j>35;g.tick(1./60.,Vector2.from_angle(j*.027))
  if j%6==0:await shot()
 g.trip(25);g.enter(5)
 for j in 870:
  g.clock+=1./60.
  if j==0:g.cast(g.pools[0])
  if g.f and g.f.mode=="bite":g.hook_in()
  if g.f and g.f.mode=="fight":g.held=(g.f.kind!=0 and g.f.T<72) or g.f.T<26
  g.tick(1./60.,Vector2.ZERO)
  if (g.gloom>0 or j%18==0) and j%6==0:await shot()
  if g.gloom>=1.:break
 for stage in [0,2,5]:
  g.s.level=stage;g.enter(7);g.spawn(6,g.ship);g.pools=[];g.timer.intro=1.65;g.timer.rise=1.65
  for j in 255:
   g.clock+=1./60.;g.target=g.enemies[0].p if g.enemies else g.ship
   if j==148:g.dash()
   g.tick(1./60.,Vector2.LEFT if j>=135 and j<167 else Vector2.ZERO)
   if j%6==0:await shot()
 g.free();await process_frame;quit()

