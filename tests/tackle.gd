extends SceneTree
var g
var failures=0
var checks=0
func _initialize():call_deferred("run")
func check(v,why):
 checks+=1
 if not v:
  failures+=1
  if failures<12:print("FAIL ",why)
func frame(move=Vector2.ZERO):
 g.tick(1./60,move)
func fish(i=0,style=2,cut=false):
 var old=g.s.catch
 g.cast(g.pools[i])
 if not g.f:return false
 for j in 1450:
  if not g.f or g.page!="play":break
  var move=Vector2.ZERO
  if g.f.mode=="bite":g.hook_in()
  if g.f.mode=="fight":
   if cut and g.f.breach:g.drop();return true
   if style==2:
    g.held=(g.f.kind!=0 and g.f.T<72) or g.f.T<26
    if g.f.kind==2 and not g.f.locked:move=g.ship.direction_to(g.f.p).orthogonal()
   else:g.held=style==0 or j%60<30
  frame(move)
 return g.s.catch>old or g.s.moon or g.boss_mode
func fight():
 for j in 5400:
  if not g.enemies or g.page!="play":break
  if g.cd("final"):g.held=true;frame();continue
  var e=g.enemies[0]
  if g.boss_mode and g.s.hp<=5 and e.mode=="tell" and e.t<.09 and not g.cd("safe") and g.s.tide>0:g.surge()
  var dir=g.ship.direction_to(e.p)
  g.target=e.p;g.held=true
  var delta=g.ship.distance_to(e.p)
  var move=dir if delta>148 else dir.orthogonal()*(1 if j%192<96 else -1)
  if e.mode=="tell" and e.t<.15 and not g.cd("dash"):g.dash()
  frame(move)
 if g.page=="replace":g.back()
func run():
 g=load("res://slice/bay.tscn").instantiate();g.test=true;root.add_child(g)
 for k in [0,1,2,3]:
  g.trip(44);g.s.mods=[k]
  if k==1:fish()
  g.enter(3);g.rocks=[];g.ship=Vector2(185,167);g.target=Vector2(285,167);g.aim=Vector2.RIGHT
  g.spawn(2,g.target);var e=g.enemies[0];e.t=10
  if k==0:
   g.attack();g.hook.p=Vector2(266,167);g.hook.back=true
   g.fire(Vector2(214,167),Vector2.ZERO,1);frame()
   check(g.surge_bank==2 and not g.bullets,"erase")
   for j in 35:frame()
   g.target=e.p;g.aim=g.ship.direction_to(e.p);g.attack()
   for j in 20:frame()
   check(e.max-e.hp==7,["banked damage",e.hp,g.surge_bank])
  if k==1:
   var before=g.chain().hp
   for j in 2:
    g.attack()
    for i in 45:frame()
   check(g.chain().hp==before-1,"half wear")
  if k==2:
   g.rocks=[Vector2(236,187)]
   g.attack()
   for j in 24:frame()
   check(e.max-e.hp==17,["impact",e.hp])
  if k==3:
   g.attack()
   for j in 30:frame()
   check(e.max-e.hp==10,"saw")
 g.trip(88);fish();fish()
 g.enter(1);g.spawn(3,g.ship+Vector2(104,0));g.attack();g.quick(1)
 for j in 30:frame()
 check(g.s.chain==1 and g.pending_swap==-2,"buffered")
 g.enter(3);g.spawn(3,g.ship+Vector2(120,0));g.steal()
 for i in 250:frame()
 check(g.s.skills==[2] and g.s.tide==0,"early lock")
 g.trip(81);g.enter(1);g.finish_room()
 check(g.s.gold==4 and g.s.rooms["2"].taken,"salvage race")
 g.trip(242);g.enter(1);g.rocks=[];g.spawn(2,g.ship+Vector2(161,0))
 var foe=g.enemies[0];foe.mode="tell";foe.dur=1.;foe.t=.95;foe.act=2
 g.target=foe.p;g.held=true
 for i in 20:
  frame()
  if g.snag:break
 check(not g.snag.is_empty(),"gold timing")
 var before_rip=foe.hp
 g.rip();g.held=false
 check(before_rip-foe.hp==4 and foe.mode=="rest" and g.ship.distance_to(foe.p)<95,"rip stagger")
 g.rip();check(before_rip-foe.hp==4,"no double yank")
 print("mechanic checks ",checks," failures ",failures)
 g.free();quit(failures)


