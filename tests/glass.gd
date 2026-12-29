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
 for seed_id in 1000:
  g.trip(seed_id)
  check(g.s.shop.size()==3 and g.s.shop[0]!=g.s.shop[1] and g.s.shop[0]!=g.s.shop[2] and g.s.shop[1]!=g.s.shop[2],"shop")
  for n in 8:
   g.enter(n)
   check(g.ship==g.clamp_sea(g.ship),[seed_id,n,"spawn"])
   for p in g.pools:check(not g.blocked(g.ship,p),[seed_id,n,"cast"])
   for a in g.exits():check(g.clamp_sea(g.gate(a))==g.gate(a),"gate")
 print("layout checks ",checks," fails ",failures)
 for style in 3:
  var count=[0,0]
  for j in 10:
   g.trip(j)
   if fish(0,style):count[0]+=1
   g.enter(3)
   if fish(0,style):count[1]+=1
  print("reel style ",style," silver / crab ",count)
  check(count[0]==10 if style==0 else true,"silver")
  check(count[1]==10 if style==2 else count[1]==0,"crab")
 g.trip(831);g.cast(g.pools[0]);g.drop();check(g.s.bait==5,"cancel")
 check(fish(1),"shrimp")
 g.travel(1);g.travel(3);g.cycle()
 check(fish(0,2,true),"cut")
 check(g.enemies.size()==2 and g.enemies.back().extra==1 and not g.s.bag and g.pools.size()==1,"bait")
 var e=g.enemies.back()
 for i in 300:
  frame()
  if e.mode=="rest":break
 check(e.mode=="rest" and e.act==1,"electric")
 g.target=e.p;g.s.tide=0;g.steal();check(not g.pull,"expensive")
 g.s.tide=2;g.steal();g.resolve();check(g.s.tide==2,"early")
 g.steal()
 for i in 40:frame(e.p.direction_to(g.ship))
 g.resolve();check(g.s.skills==[1] and g.s.tide==1 and e.lost,"stolen")
 fight()
 check(not g.enemies,"fight")
 g.travel(4);check(g.page=="cross","cross confirm");g.confirm()
 check(g.s.node==4 and g.s.skills==[1],"carry")
 g.meta.slot=JSON.parse_string(JSON.stringify(g.meta.slot));g.resume_trip()
 check(g.s.node==4 and g.s.skills==[1],"resume")
 g.s.gold=8;g.buy(0);var x=g.s.gold;g.buy(0);check(x==g.s.gold and g.s.gear.size()==1,"no duplicate")
 g.travel(5);check(fish() and 7 in g.exits(),"shortcut")
 g.travel(7);g.s.bait=0;check(fish(0,2,true),"empty tackle")
 fight()
 print("empty win ",g.won," hp ",g.s.hp," page ",g.page)
 check(g.won and g.final_landed and g.meta.records[6]>0,"terminal catch")
 g.trip(252);g.hurt(g.ship,"test");g.hurt(g.ship,"test");check(g.s.hp==8,"grace")
 for i in 8:
  for j in 90:frame()
  g.hurt(g.ship,"test")
 check(g.page=="end" and not g.meta.slot,"death")
 g.confirm();check(g.page=="play" and g.s.hp==9 and not g.s.skills and not g.s.moon,"reset")
 var wins=0
 for j in 10:
  g.trip(j)
  fish(0);fish(0);g.travel(1);g.travel(3)
  g.cycle();fish(0);fight()
  g.travel(4);g.confirm()
  g.travel(6);g.travel(7)
  if g.pools:fish(0,2,true)
  fight()
  if g.won:wins+=1
  else:print("unfinished ",j," node ",g.s.node," hp ",g.s.hp," page ",g.page)
 print("10 route wins ",wins)
 check(wins==10,"routes")
 g.trip(72);fish(0);fish(0)
 g.enter(3);fish(0);fight()
 check(g.s.bag.size()==3,"third landed")
 g.enter(6)
 if g.chain():g.assign(g.s.chain)
 fish(0);fight()
 check(g.s.bag.size()==3 and g.s.catch==4 and not g.pending,"overflow safe")
 g.enter(4);g.s.shop=[0,1,2];g.s.gold=4;g.buy(0);g.buy(1)
 check(g.s.gold==0 and g.s.gear==[0],"limited spending")
 g.enter(5);fish()
 g.meta.slot=JSON.parse_string(JSON.stringify(g.meta.slot));g.resume_trip()
 check(g.s.moon and 7 in g.exits() and g.s.bag.size()==3,"mirror resume")
 g.trip(34);g.enter(7);g.spawn(6,g.ship,1,2)
 check(g.price(g.enemies[0])==2 and g.gift(g.enemies[0])==1,"boss transfer")
 g.strike(g.enemies[0],250)
 for j in 290:frame()
 check(g.won and not g.final_landed,"release ending")
 print("TOTAL ",checks," FAILED ",failures)
 g.free();quit(int(failures>0))




