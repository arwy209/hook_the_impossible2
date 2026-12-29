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
 g.drop();check(g.s.hp==9 and g.blood,"cancel")
 fish(0,2,true)
 check(g.s.hp<=7 and not g.blood and g.s.bait==4,"pay only once")
 check(g.enemies.back().genes==[4],"blood enemy")
 g.trip(83);g.s.hp=2;g.blood_bait();check(not g.blood,"lethal")
 var species={}
 var sizes={}
 for i in 100:
  g.trip(i);g.blood_bait();g.cast(g.pools[0])
  species[g.f.id]=1;sizes[roundi(g.f.weight*100)]=1
 print("blood species ",species.keys()," sizes ",sizes.size())
 check(species.size()==4 and sizes.size()>35,"variance")
 for i in 12:
  g.trip(i);fish(1)
  for tier in range(1,4):
   g.enter(8+tier);g.cycle()
   check(g.grade()==tier and not g.chain(),"tier")
   var old=g.s.bait
   var taken=fish()
   check(taken and g.s.bag.size()==1 and g.s.bait==old,"consume")
   if not taken:break
   var a=g.s.bag[0]
   check(a.gen==mini(3,tier+1) and a.genes[0]==1 and a.genes.size()<=2 and a.genes.find(1)==a.genes.rfind(1),"traits")
   g.s.hp=9
 g.trip(1);g.s.skills=[1,3];g.s.mods=[7];g.s.moon=true
 g.fracture(g.ship+Vector2.RIGHT*80,Vector2.RIGHT)
 check(g.bullets.size()==12,"reflection")
 print("FOOD ",checks," FAILED ",failures)
 g.free();quit(int(failures>0))
