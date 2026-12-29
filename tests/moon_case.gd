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
  var dir=g.ship.direction_to(e.p)
  g.target=e.p;g.held=true
  var delta=g.ship.distance_to(e.p)
  var move=dir if delta>148 else dir.orthogonal()*(1 if j%192<96 else -1)
  if e.mode=="tell" and e.t<.15 and not g.cd("dash"):g.dash()
  frame(move)
 if g.page=="replace":g.back()
func run():
 g=load("res://slice/bay.tscn").instantiate();g.test=true;root.add_child(g)
 for choice in 3:
  g.trip(100);fish(1)
  if choice==1:g.cycle()
  g.enter(5)
  if choice==2:g.cycle()
  print("pre ",choice," pick ",g.pick," bait ",g.s.bait," fish ",g.s.bag.size())
  fish()
  print("post moon ",g.s.moon," bait ",g.s.bait," fish ",g.s.bag.size())
 g.free();quit()
