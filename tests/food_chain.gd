extends "res://tests/glass.gd"
func run():
 g=load("res://slice/bay.tscn").instantiate();g.test=true;root.add_child(g)
 for tier in 4:
  for place in 4:
   var pool=g.pool_for(tier,place)
   check(not pool.is_empty(),"habitat")
   if tier==3:check(pool.min()>=12,"high only")
 g.trip(67)
 check(g.marked(0),"starting prize")
 g.offer(0);check(not g.marked(0),"gone")
 g.enter(2);check(g.marked(2),"wreck")
 g.use_action();g.focus=2;g.confirm();check(not g.marked(2),"wreck emptied")
 g.trip(18);g.blood_bait();g.cast(g.pools[0])
 check(g.f.id>=12 and g.f.tier==3,"blood pool")
 g.drop();check(g.s.hp==4 and g.blood,"cancel")
 fish(0,2,true)
 check(g.s.hp==2 and not g.blood and g.s.bait==3,"pay only once")
 check(g.enemies.back().genes==[4],"blood enemy")
 g.trip(83);g.s.hp=2;g.blood_bait();check(not g.blood,"lethal")
 var species={}
 var sizes={}
 for i in 100:
  g.trip(i);g.blood_bait();g.cast(g.pools[0])
  species[g.f.id]=1;sizes[roundi(g.f.weight*100)]=1
 print("blood species ",species.keys()," sizes ",sizes.size())
 check(species.size()==4 and sizes.size()>35,"variance")
 # Repeat with normal HP first. A lost fish is only acceptable on actual defeat.
 for i in 12:
  g.trip(i);fish(1);g.enter(9);g.cycle()
  var landed=fish()
  if not landed:print("seed ",i," page ",g.page," hp ",g.s.hp)
  check(landed or (g.page=="end" and g.s.hp<=0),"unexplained failed catch")
 for i in 12:
  g.trip(i);fish(1)
  for tier in range(1,4):
   # Isolate inheritance from deaths while reeling. Blood payment uses actual starting HP above.
   g.s.hp=9
   g.enter(8+tier);g.cycle()
   check(g.grade()==tier and not g.chain(),"tier")
   var old=g.s.bait
   var taken=fish()
   check(taken and g.s.bag.size()==1 and g.s.bait==old,"consume")
   if not taken:break
   var a=g.s.bag[0]
   check(a.gen==mini(3,tier+1) and a.genes[0]==1 and a.genes.size()<=2 and a.genes.find(1)==a.genes.rfind(1),"traits")
 g.trip(135)
 check(not g.outfit_open(3) or g.meta.records.slice(6,12).max()>0,"outfit gate")
 g.meta.records[6]=600
 check(g.outfit_open(3),"admiral")
 for i in 6:g.meta.records[i]=40
 check(g.outfit_open(2),"eclipse")
 g.s.bag=[{"lineage":3,"gen":3,"genes":[1,2],"extra":1,"id":5,"hp":9,"max":9,"uid":1,"uses":0,"weight":1.0}]
 g.s.chain=-1;g.pick=1
 var future=g.next_traits(g.s.bag[0])
 g.cast(g.pools[0])
 check(g.f.genes==future and g.f.lineage==4 and g.f.rank==5,"mature preview")
 g.drop()
 g.s.bag[0].lineage=4;g.s.bag[0].uses=2;g.pick=0;g.s.chain=0
 g.aim=Vector2.RIGHT;g.attack()
 g.timer.fish_cost=.25;g.timer.chain=.179;g.dt=.016;g.weapon()
 check(g.bullets.size()==3,"echo burst")
 g.trip(613);g.s.skills=[0,3];g.dash()
 check(g.bullets.size()==4 and g.build_notes().size()==1,"dash fan")
 g.trip(614);g.s.skills=[1,2];g.dash()
 check(g.bullets.is_empty() and g.build_notes().size()==1,"arc build has no fan")
 g.trip(1);g.s.skills=[1,3];g.s.mods=[7];g.s.moon=true
 g.fracture(g.ship+Vector2.RIGHT*80,Vector2.RIGHT)
 check(g.bullets.size()==12,"reflection")
 print("FOOD ",checks," FAILED ",failures)
 g.free();quit(int(failures>0))
