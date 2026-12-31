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
    if g.f.kind==2 and not g.f.locked:move=g.prompt_axis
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
func go(n):
 var q=[g.s.node]
 var via={g.s.node:-1}
 while q:
  var a=q.pop_front()
  for i in g.s.rooms.size():
   if not via.has(i) and g.grid(i).distance_to(g.grid(a))==1:
    via[i]=a;q.append(i)
 var path=[]
 while n!=g.s.node:
  path.push_front(n);n=via[n]
 for i in path:g.travel(i)
func run():
 g=load("res://slice/bay.tscn").instantiate();g.test=true;root.add_child(g)
 for seed_id in 1000:
  g.trip(seed_id)
  check(g.s.shop.size()==3 and g.s.shop[0]!=g.s.shop[1] and g.s.shop[0]!=g.s.shop[2] and g.s.shop[1]!=g.s.shop[2],"shop")
  g.s.level=seed_id%6;g.build_sea()
  check(g.s.rooms.size()==13+g.s.level,"count")
  for n in g.s.rooms.size():
   go(n)
   check(g.s.node==n,"reachable")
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
 g.trip(831);fish(1);g.cycle();go(1);go(3);go(4);g.confirm();go(5)
 check(g.pick==1,"retain shrimp")
 g.meta.slot=JSON.parse_string(JSON.stringify(g.meta.slot));g.resume_trip()
 check(g.pick==1,"pick survives save")
 var budget=g.s.bait
 check(fish() and g.s.bag.is_empty() and g.s.bait==budget and g.s.chain==-1,"live moon")
 g.trip(1);g.enter(5);g.cast(g.pools[0]);g.drop()
 check(g.s.bait==3,"pre cancel")
 check(fish() and g.s.bait==2,"ordinary moon")
 check(g.gloom==0,"before fade")
 for i in 45:frame()
 check(g.gloom>0 and g.gloom<1,"fade")
 for i in 60:frame()
 check(g.gloom==1,"after fade")
 g.trip(831);fish(1);g.cycle();g.enter(3);fish(0,2,true)
 var e=g.enemies.back()
 check(e.extra==1 and g.s.bag.is_empty(),"ate")
 for i in 300:
  frame()
  if e.mode=="rest":break
 check(e.act==1,"inherited attack")
 g.target=e.p;g.steal()
 for i in 41:frame(e.p.direction_to(g.ship))
 g.resolve();check(g.s.skills==[1] and e.lost and g.s.tide==0,"steal")
 g.trip(831);fish(1);g.cycle();g.enter(3);fish()
 check(g.chain().extra==1 and g.chain().rank==2,"landing with electric")
 g.trip(8);g.enter(2);g.use_action();g.focus=2;g.confirm()
 check(g.s.gold==2 and g.s.bait==3 and g.room().taken,"one salvage")
 g.enter(2);g.use_action();check(g.s.gold==2,"no salvage farming")
 g.enter(4);g.s.shop=[0,1,7];g.s.gold=5;g.buy(0);g.buy(1)
 check(g.s.gold==0 and g.s.gear==[0],"buy one")
 g.s.gold=6;g.buy(0);check(g.s.gold==6,"no duplicate")
 g.buy(2);g.buy(2);check(g.s.gold==3 and g.s.bait==5,"once supplies")
 g.trip(19);g.s.gear=[0,1,2,3,4,5];g.s.level=4;g.build_sea()
 check(g.s.shop==[6,7,8],"late shop")
 g.trip(36);g.enter(7);g.spawn(6,g.ship,1,2);g.strike(g.enemies[0],380)
 for i in 300:
  if g.page=="play":frame()
 check(g.page=="pass" and not g.won and not g.final_landed,"release proceeds")
 var wins=0
 var audit="--economy" in OS.get_cmdline_user_args()
 var seeds=range(10,40) if audit else range(10)
 for seed_id in seeds:
  g.trip(seed_id)
  var trace=[]
  for stage in 6:
   if g.page!="play":break
   check(g.s.level==stage and not g.won,"level")
   g.offer(seed_id%3)
   if stage==0:fish(1)
   else:fish()
   go(2);g.use_action();g.focus=0 if g.s.bait<2 else 2;g.confirm();go(3)
   if stage==0:
    g.cycle();fish(0,2,true)
    if not g.enemies:check(false,"missing prey");break
    var foe=g.enemies.back()
    for i in 300:
     frame()
     if foe.mode=="rest":break
    g.target=foe.p;g.steal()
    for i in 40:frame(foe.p.direction_to(g.ship))
    g.resolve();fight()
   if g.page!="play":break
   go(4);g.confirm()
   g.use_action()
   for item in [4,6,0,2,1,3,7,8,5]:
    if item in g.s.shop and (item not in [4,6] or g.s.hp<=6):g.buy(g.s.shop.find(item))
   g.back()
   if stage==0:go(5);fish();go(7)
   else:go(6);go(7)
   if g.s.node!=7:break
   fish(0,2,true);fight()
   trace.append([g.s.level,g.s.hp,g.page,g.s.bait,g.s.gold,g.s.gear.size()])
   if stage<5 and g.page=="pass":
    var saved=g.s.duplicate(true)
    g.meta.slot=JSON.parse_string(JSON.stringify(g.meta.slot));g.resume_trip()
    check(g.page=="pass" and g.s.level==stage,"save pass")
    g.focus=0;g.confirm()
    check(g.s.moon and g.s.skills==saved.skills and g.s.gold==saved.gold and g.s.bait>=saved.bait and g.s.bag.size()==saved.bag.size(),"carry")
   else:break
  print(seed_id," ",trace)
  if g.won and g.s.level==5:wins+=1
 print("six sea wins ",wins)
 check(wins>0 and wins<seeds.size(),"seed suite needs both defeat and full voyage")
 g.trip(72);g.enter(7);g.s.bait=0;fish(0,2,true);check(g.boss_mode,"empty")
 for j in 14000:
  frame()
  if g.page=="end":break
 check(g.page=="end" and not g.won and not g.meta.slot,"death")
 g.confirm();check(g.s.level==0 and g.s.hp==4 and not g.s.moon,"reset")
 print("TOTAL ",checks," FAILED ",failures)
 g.free();quit(int(failures>0))
