extends SceneTree
var g
func _initialize():call_deferred("run")
func snap(key):
 g.queue_redraw()
 await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://")+"../pilot11-"+key+".png")
func run():
 g=load("res://slice/bay.tscn").instantiate()
 root.add_child(g);g.snd.muted=true;g.test=true;g.set_process(false);g.clock=1.5
 await snap("dawn")
 g.page="crew"
 for i in 6:
  g.page="crew";g.test=false
  var click=InputEventMouseButton.new()
  if i>=4:
   click.position=g.crew_cell(0 if i==4 else 3).get_center();click.button_index=1;click.pressed=true;g._input(click);click.pressed=false;g._input(click)
  click.position=g.crew_cell(i).get_center();click.button_index=1;click.pressed=true
  g._input(click);click.pressed=false;g._input(click);g.test=true
  if g.focus!=i or g.page!="crew":quit(1);return
  await snap("pilot"+str(i))
  g.meta.crew=g.ROSTER[i];g.trip(15);await snap("deck"+str(i))
 g.meta.crew=4
 for j in 6:
  g.trip(15);g.s.level=j;g.enter(3);await snap("sea"+str(j))
 g.trip(15);await snap("coast")
 g.page="options";await snap("options");g.page="play"
 g.cast(g.pools[0])
 for i in 120:
  if g.f and g.f.mode=="bite":g.hook_in()
  g.tick(.016,Vector2.ZERO)
 await snap("hook")
 g.f={};g.spawn(7,Vector2(146,164));g.spawn(8,Vector2(417,171));g.spawn(9,Vector2(330,239))
 for i in 124:g.tick(.016,Vector2.ZERO)
 await snap("hunters")
 g.f={};g.strike(g.enemies[0],11);await snap("impact")
 for n in 10:g.tick(.016,Vector2.ZERO)
 await snap("impact2")
 g.enter(4);g.page="shop";await snap("shop")
 g.enter(5);g.page="map";await snap("chart")
 g.enter(7);g.pools=[];g.spawn(6,g.ship);await snap("rise")
 for i in 239:g.tick(.016,Vector2.ZERO)
 await snap("lord")
 g.s.moon=true;g.gloom=1.;await snap("dark")
 for i in range(1,6):
  g.s.level=i;g.enemies[0].act=[0,3,9,10,11,1][i];await snap("boss"+str(i))
 g.won=true;g.meta.records=[18,42,44,0,0,0,641,728,754,820,972,1025,32,55,67,458,132,1083];g.page="end";await snap("recap")
 g.page="archive";await snap("tank")
 g.trip(345)
 g.s.bag=[]
 for i in [3,12,15]:
  g.s.bag.append({"id":i,"lineage":5,"gen":3,"hp":9,"max":11,"cm":1024,"extra":2,"genes":[1,2],"weight":1.5,"rank":2,"uid":i,"uses":0})
 g.s.chain=0;g.pick=2;g.s.mods=range(12);g.s.skills=range(5);g.s.hp=2;g.s.tide=3;g.s.moon=true;g.s.vortex=true
 for en in [false,true]:
  g.meta.en=en
  for v in ["play","hold","help","archive","map"]:
   g.page=v;await snap(v+str(int(en)))
 g.snd.sea_slot.stop();g.snd.music_slot.stop();await create_timer(.25).timeout
 g.test=false;g.free();await create_timer(.25).timeout;quit()
