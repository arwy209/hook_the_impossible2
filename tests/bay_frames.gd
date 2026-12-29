extends SceneTree
var g
func _initialize():call_deferred("run")
func snap(key):
 g.queue_redraw()
 await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://")+"../"+key+".png")
func run():
 g=load("res://slice/bay.tscn").instantiate();g.test=true
 root.add_child(g);g.set_process(false);g.clock=1.5
 await snap("dawn")
 g.trip(15);await snap("coast")
 g.cast(g.pools[0])
 for i in 120:
  if g.f and g.f.mode=="bite":g.hook_in()
  g.tick(.016,Vector2.ZERO)
 await snap("hook")
 g.enter(4);g.page="shop";await snap("shop")
 g.enter(5);g.page="map";await snap("chart")
 g.enter(7);g.pools=[];g.spawn(6,g.ship);g.spawn(4,Vector2(161,168))
 for i in 239:g.tick(.016,Vector2.ZERO)
 await snap("lord")
 g.s.moon=true;await snap("dark")
 g.won=true;g.meta.records=[18,42,44,0,0,0,641];g.page="end";await snap("recap")
 g.page="archive";await snap("tank")
 g.free();await process_frame;quit()


