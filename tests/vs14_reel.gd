extends SceneTree
var g
var n=0
func _initialize():call_deferred("run")
func shot():
 g.queue_redraw()
 await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://")+"../take14/demo%04d.png"%n)
 n+=1
func run():
 g=load("res://slice/bay.tscn").instantiate();g.test=true
 root.add_child(g);g.set_process(false);g.meta.crew=0
 g.sound_cued.connect(func(k):print("SFX ",n," ",k))
 var bank=load('res://src/sounds.gd').new()
 root.add_child(bank)
 for k in bank.sounds:bank.sounds[k].save_to_wav(ProjectSettings.globalize_path('res://')+'../clipfx/'+k+'.wav')
 g.trip(831)
 for j in 470:
  g.clock+=1./60.
  if j==13:g.offer(0)
  if j==20:g.cast(g.pools[1])
  if g.f and g.f.mode=="bite" and g.f.t>.21:g.hook_in()
  if g.f and g.f.mode=="fight":g.held=(g.f.kind!=0 and g.f.T<72) or g.f.T<26
  g.tick(1./60.,Vector2.ZERO)
  if j%2==0:await shot()
 print("BAIT ",n," ",g.s.bag)
 g.enter(3);g.cycle()
 for j in 662:
  g.clock+=1./60.
  var move=Vector2.ZERO
  if j==32:g.cast(g.pools[0])
  if g.f and g.f.mode=="bite" and g.f.t>.21:g.hook_in()
  if g.f and g.f.mode=="fight":
   g.held=(g.f.kind!=0 and g.f.T<72) or g.f.T<26
   if g.f.kind==2 and not g.f.locked:move=g.prompt_axis
   if g.f.breach and g.f.prog>53:print("DROP ",n," ",g.f.id);g.drop()
  elif g.enemies:
   g.target=g.enemies.back().p
   if g.pull:
    move=g.pull.e.p.direction_to(g.ship)
    if g.pull.v>=1:g.resolve()
   elif g.enemies.back().mode=="rest" and g.enemies.back().extra==1 and not g.enemies.back().lost:g.steal()
   elif j>501:g.held=true
  g.tick(1./60.,move)
  if j%2==0:await shot()
 print("POWER ",n," ",g.s.skills)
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
  if j%2==0:await shot()
  if g.reveal and g.timer.reveal<.65:break
 print("BLOOD ",n," ",g.s.bag)
 g.enter(3);g.spawn(2,g.ship+Vector2(154,0));g.enemies[0].t=.3
 for j in 128:
  g.clock+=1./60.;g.target=g.enemies[0].p if g.enemies else g.ship
  if j==23:g.held=true
  if j==53:g.rip();g.held=false
  g.tick(1./60.,Vector2.ZERO)
  if j%2==0:await shot()
 g.enter(6);g.s.level=3;g.s.skills=[1,3,2];g.s.mods=[3,6,9,7];g.s.moon=true;g.s.hp=9
 for k in [7,8,9,10]:g.spawn(k,Vector2(120+(k-7)*133,95+(k-7)*54))
 for j in 307:
  g.clock+=1./60.;g.target=g.enemies.back().p if g.enemies else g.ship;g.held=j>35;g.tick(1./60.,Vector2.from_angle(j*.027))
  if j%2==0:await shot()
 print("MOON ",n)
 g.trip(25);g.enter(5)
 for j in 870:
  g.clock+=1./60.
  if j==0:g.cast(g.pools[0])
  if g.f and g.f.mode=="bite":g.hook_in()
  if g.f and g.f.mode=="fight":g.held=(g.f.kind!=0 and g.f.T<72) or g.f.T<26
  g.tick(1./60.,Vector2.ZERO)
  if j%2==0:await shot()
  if g.gloom>=1.:break
 for j in 60:
  g.clock+=1./30.;g.tick(1./30.,Vector2.ZERO);await shot()
 print("DARK ",n," ",g.s.moon)
 for j in 78:
  g.clock+=1./30.;g.aim=Vector2.RIGHT;g.target=g.ship+Vector2.RIGHT*180
  if j%21==0:g.attack()
  g.tick(1./30.,Vector2.ZERO);await shot()
 print("LAND ",n)
 g.trip(831)
 for j in 470:
  g.clock+=1./60.
  if j==13:g.offer(0)
  if j==20:g.cast(g.pools[1])
  if g.f and g.f.mode=="bite" and g.f.t>.21:g.hook_in()
  if g.f and g.f.mode=="fight":g.held=(g.f.kind!=0 and g.f.T<72) or g.f.T<26
  g.tick(1./60.,Vector2.ZERO)
  if j%2==0:await shot()
 g.enter(3);g.cycle()
 for j in 662:
  g.clock+=1./60.
  var move=Vector2.ZERO
  if j==32:g.cast(g.pools[0])
  if g.f and g.f.mode=="bite" and g.f.t>.21:g.hook_in()
  if g.f and g.f.mode=="fight":
   g.held=(g.f.kind!=0 and g.f.T<72) or g.f.T<26
   if g.f.kind==2 and not g.f.locked:move=g.prompt_axis

  elif g.enemies:
   g.target=g.enemies.back().p
   move=g.ship.direction_to(g.target) if g.ship.distance_to(g.target)>113 else Vector2.ZERO
   g.held=true
  g.tick(1./60.,move)
  if j%2==0:await shot()

 print("CHAIN ",n," ",g.s.bag)
 print("DONE ",n)
 bank.sea_slot.stop();bank.sea_slot.stream=null;bank.tracks.clear();bank.queue_free()
 g.free();await process_frame;await create_timer(.3).timeout;quit()
