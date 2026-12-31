extends "res://slice/waters.gd"
const SEA=Color("70f9df")
const SUN=Color("ffca5e")
const BLOOD=Color("ff544f")
const PAPER=Color("fff3cb")
const INK=Color("111731")
const TINT=[Color("a3d6ff"),Color("ffe152"),Color("5dffd1"),Color("ffb5d6"),Color("ff8353")]

var chain_end=MID
# Delayed undertow at the last known ship position, visible for the full warning.
func undertow(boss):
 if not cd("undertow") and not cd("surge_mark") and not boss.lost:
  timer.undertow=(3.35 if not half else 2.64)-s.level*.13
  timer.surge_mark=.92
  boss.sink=ship
  cue("strain")
 if boss.has("sink") and not cd("surge_mark"):
  var at=boss.sink
  boss.erase("sink")
  fx(at,6,BLOOD,.37,Vector2.UP);cue("breakwater")
  if ship.distance_to(at)<35:hurt(at,king(s.level)+tr2(" · 逆潮"," / Undertow"),2)
  if half and s.level>1:
   for j in 6:fire(at,Vector2.from_angle(j*PI/3+boss.a*.24)*119,4)


func spawn(k,p,extra=-1,rank=1):
 serial+=1
 var hp=[9,12,24,17,21,33,[205,283,389,496,618,756][s.level],20,27,19,22,29,33,45,51,63][k]+(5+s.level*6 if k!=6 else 0)+(5 if s.phase and k!=6 else 0)+(7*rank+3 if extra>=0 else 0)
 if k==6:
  cue("abyss"+str(s.level));timer.fanfare=2.35
  boss_mode=true;timer.undertow=3.12;timer.intro=2.35;timer.rise=2.35;cue("breakwater");p=Vector2(366,119);vel=Vector2.ZERO;hook={};bullets=[]
 elif p.distance_to(ship)<76:p=clamp_sea(ship+ship.direction_to(p)*103.)
 enemies.append({"id":k,"p":p,"old":p,"hp":hp,"max":hp,"extra":extra,"rank":rank,"growth":0,"genes":[],"sn":serial,"mode":"swim","t":.49+.19*enemies.size(),"a":0,"lost":false,"aim":ship,"hurt":0.,"dur":1.,"act":0,"v":Vector2.ZERO})
func end_run(ok):
 focus=0;held=false;right=false
 if ok:
  if final_landed:unlock(6+s.level,roundi(rng.randf_range(563,812))+s.level*83)
  if s.level<5:
   s.gold+=2
   page="pass";s.pending_pass=true;s.selection=pick;meta.slot=s.duplicate(true);store_meta();cue("victory");return
  meta.wins+=1
 won=ok;page="end";meta.slot={}
 cue("victory" if won else "loss");store_meta()
func next_sea():
 if page!="pass":return
 s.erase("pending_pass");s.level+=1
 if focus==0 and s.hp<9:s.hp=mini(9,s.hp+1)
 else:s.tide=mini(3,s.tide+1);s.bait+=1
 final_landed=false;final_pull=0.;pause_hit=0.;build_sea();cue("in")
func hurt(p,why,amount=1):
 if cd("safe") or page!="play":return
 if shield:
  shield=false;timer.safe=.65;cue("shield");fx(ship,1,SEA);return
 combo=0;s.hp=maxi(0,s.hp-amount);timer.safe=1.06;flash=.42;from_hit=p;last=why
 fx(ship,2,BLOOD,.84,Vector2.ZERO,why.get_slice(" · ",0)+"  -"+str(amount))
 cue("hurt");hitstop(.30);pause_hit=.075;recoil=p.direction_to(ship)*4.;fx(ship,6,BLOOD,.42,p.direction_to(ship))
 if s.hp<=0:end_run(false)
func strike(e,n,col=PAPER):
 if e.hp<=0 or cd("final"):return
 if e.id==6:
  if e.mode=="rest":n=ceili(n*1.24)
  elif e.mode=="tell" or e.mode=="strike":n=maxi(1,floori(n*.58))
  # Rapid overlapping procs glance off the shell. A heavy single hook stays valuable.
  if not cd("shell_window"):
   timer.shell_window=.62;e.burst_damage=0
  if e.get("burst_damage",0)>=13+s.level and e.mode!="rest":
   n=maxi(1,roundi(n*.20));timer.deflect=.17
  e.burst_damage=e.get("burst_damage",0)+n
 var lethal=e.hp<=n
 var dir=ship.direction_to(e.p)
 if dir==Vector2.ZERO:dir=aim
 var strong=n>=9 or lethal
 # Merge simultaneous strikes on a target. A multihit build must not freeze every frame.
 var fresh_hit=e.hurt<.048
 if fresh_hit or lethal:
  e.hurt=.115
  if e.id!=6 and e.mode in ["swim","rest"]:
   e.push=dir*minf(195,77+n*9)
  fx(e.p,5 if not lethal else 6,col,.25 if not lethal else .48,dir)
  if not cd("impact") or lethal:
   hitstop(.21 if strong else .095)
   recoil=-dir*(3. if strong else 1.5)
   pause_hit=maxf(pause_hit,.067 if lethal else (.044 if strong else .024))
   timer.impact=.105
   cue("kill" if lethal else ("crack" if strong else "hit"))
 var floating=e.get("number",{})
 if floating and floating.t>.24:
  floating.damage+=n;floating.word=str(floating.damage);floating.color=SUN if floating.damage>=10 else col
 else:
  fx(e.p,2,col,.56,Vector2.ZERO,str(n))
  e.number=motes.back();e.number.damage=n
 e.hp-=n
 if e.id==6 and e.hp<=0 and enemies.size()>1:
  e.hp=1;say("护卫还在 · 先清掉小鱼","Kill the escorts first")
 if e.id==6 and e.hp<=0 and enemies.size()==1:
  e.erase("sink");e.hp=1;timer.final=4.5;final_pull=0.;held=false;hook={};pull={};bullets=[];cue("lockon");return
 if e.hp<=0:fx(e.p,1,SUN,.36)
func rip():
 if not snag or not cd("rip") or pull or f or page!="play":return
 var e=snag;snag={}
 if e.hp<=0 or cd("final") or cd("intro") or blocked(ship,e.p):return
 if e.id==6:
  if e.mode!="rest":return
  strike(e,7,SUN)
 else:
  var to=e.p.move_toward(ship,clampf(ship.distance_to(e.p)-54,0,81))
  var crash=blocked(e.p,to) or to.distance_to(clamp_sea(to))>4
  if not crash:e.p=to
  strike(e,13 if crash else 4,SUN)
  if e.mode=="tell" and not e.lost:
   e.t=1.28;e.mode="rest";cue("lockon")
 fx(ship,0,SUN,.14,e.p);cue("chomp");hitstop(.145);timer.swing=.10
func pulse(id):
 timer["lit"+str(id)]=.27
func attack():
 if hook or pull or cd("castlock") or cd("chain") or cd("swing") or f or cd("intro"):return
 timer.castlock=.61 if modded(14) else .26;hook_tail=[];draw_count+=1
 hook={"p":ship,"dir":aim,"back":false,"ids":[],"d":0.,"mirror":{}}
 cue("cast");vel-=aim*(79 if modded(14) else 44)
 if modded(14):pulse(14)
 if modded(12):
  pulse(12)
  for side in [-1,1]:
   fire(ship,aim.rotated(side*.31)*440,3,true)
   bullets.back().life=.49
 if chain():
  var a=chain()
  chain_end=ship+aim*141.
  timer.chain=.32
  var best=45.
  for e in enemies:
   var d=e.p.distance_to(Geometry2D.get_closest_point_to_segment(e.p,ship,ship+aim*173.))
   if d<best and not blocked(ship,e.p):best=d;chain_end=e.p
  if enemies:timer.fish_cost=.28
func fire(p,v,k,friendly=false):
 bullets.append({"p":p,"v":v,"k":k,"good":friendly,"life":3.})
func perk(e,t,strength,source=null):
 var p=e.p
 match t:
  0:
   if not cd("shell"):
    shield=true;timer.shell=5.;cue("shield");fx(ship,1,TINT[0])
  1:
   cue("electric");fx(ship if source==null else source,0,TINT[1],.21,p);fx(p,1,TINT[1],.31);strike(e,1+strength,TINT[1])
   for b in enemies:
    if b!=e and b.p.distance_to(p)<(265 if modded(6) else 160):
     fx(p,0,TINT[1],.27,b.p);strike(b,3+strength,TINT[1])
  2:
   strike(e,1+strength,TINT[2]);fx(p,0,SEA,.18,p+aim*53.)
  3:
   for side in [-1,1]:fire(p,aim.rotated(side*1.14)*300,3,true)
   strike(e,1+strength,TINT[3])
  4:strike(e,(5 if s.hp<=4 else 2)+strength,TINT[4]);fx(p,1,TINT[4])
func fracture(p,d):
 if cd("shards") or bullets.size()>=92:return
 timer.shards=.12;cue("glass")
 var spokes=6 if 3 in s.skills or modded(3) else 3
 for j in spokes:
  fire(p,d.rotated((j-(spokes-1)*.5)*.49)*298,3,true)
  bullets.back().life=.49
  if s.moon and modded(7):
   var mirror=ship*2-p
   if mirror.x>15 and mirror.x<625 and mirror.y>42 and mirror.y<310:
    fire(mirror,-d.rotated((j-(spokes-1)*.5)*.49)*298,3,true);bullets.back().life=.54
 fx(p,1,SEA,.28)
func weapon():
 var was=chain_pos
 if cd("chain"):
  chain_pos=ship.lerp(chain_end,sin(PI*timer.chain/.32))
  if timer.chain<=.18 and timer.chain+dt>.18 and chain():
   var a=chain()
   if cd("fish_cost"):
    a.uses+=1
    if int(a.uses)%2 or (1 not in s.gear and not modded(1)):a.hp-=1
   for e in enemies:
    if e.p.distance_to(chain_end)<(82 if modded(1) else 43) and not blocked(ship,e.p):
     if modded(1):pulse(1)
     if modded(4) and a.uses%3==0 and not cd("bond"):
      pulse(4);a.hp=mini(a.max,a.hp+1);perk(e,1,2,chain_pos);timer.bond=.25
     strike(e,2+int(a.get("gen",1))+int(a.get("weight",1.)>=1.55)*3,SEA);perk(e,POWER[a.id],1,chain_pos)
     if a.extra>=0 and a.extra!=POWER[a.id]:
      perk(e,a.extra,a.rank,chain_pos);fx(e.p,2,TINT[a.extra],.48,Vector2.ZERO,power(a.extra))
     for gene in a.get("genes",[]):
      if int(gene)!=a.extra and int(gene)!=POWER[a.id]:perk(e,int(gene),a.rank,chain_pos)
   if 4 in s.skills and 1 in s.skills and a.uses%2==0 and cd("fish_cost"):
    for prey in enemies:
     if prey.hp>0 and prey.p.distance_to(chain_end)<95:
      perk(prey,1,2,ship);break
   # Echo launches a fan even if the spent fish misses.
   if cd("fish_cost") and int(a.get("lineage",0))>=4 and a.uses%3==0 and a.extra>=0:
    for j in [-1,0,1]:fire(chain_end,aim.rotated(j*.48)*318,3,true)
    fx(chain_end,2,TINT[a.extra],.55,Vector2.ZERO,tr2("返潮","Echo"))
   fx(chain_end,1,SEA,.22)
   if a.hp<=0:
    eat(s.chain);say("链鱼耗尽","Chain spent",1.)
 else:chain_pos=was.lerp(ship-aim*38+Vector2(0,8+sin(now*5)*4),minf(1,dt*11))
 if not hook:return
 var h=hook
 var returning=h.back
 var before=h.p
 hook_tail.push_front(before)
 if hook_tail.size()>5:hook_tail.pop_back()
 if not h.back:
  h.p+=h.dir*dt*825;h.d+=dt*825
  if blocked(before,h.p) and (3 in s.skills or modded(2)):
   fracture(before,-h.dir)
  if blocked(before,h.p) or h.d>=(283 if modded(14) else 210) or h.p.x<14 or h.p.x>626 or h.p.y<40 or h.p.y>319:
   h.back=true;h.ids=[];cue("out")
 else:h.p=h.p.move_toward(ship,dt*1060)
 if h.back and modded(0):
  for b in bullets.duplicate():
   if not b.good and Geometry2D.get_closest_point_to_segment(b.p,ship,h.p).distance_to(b.p)<15:
    pulse(0);bullets.erase(b);surge_bank=mini(12,surge_bank+2);cue("shield");fx(b.p,1,SEA)
 if modded(9) and draw_count%4==0 and not h.back:pulse(9)
 if (s.get("vortex",false) or (modded(9) and draw_count%4==0)) and not h.back:
  for z in enemies:
   if z.id!=6 and z.p.distance_to(h.p)<(142 if modded(9) and s.get("vortex",false) else 108):z.p=clamp_sea(z.p.move_toward(h.p,dt*295))
 for e in enemies:
  var rad=33 if e.id==6 else 17
  if h.back and (s.moon or modded(7)) and not h.mirror.has(e.sn) and (ship*2-h.p).distance_to(e.p)<rad+7:
   strike(e,15 if modded(7) and s.moon else 9,SEA);h.mirror[e.sn]=true
   if s.get("moon_gift",-1)>=0:perk(e,int(s.moon_gift),1)
  if h.back and modded(13):rad+=20
  if e.sn in h.ids or e.p.distance_to(Geometry2D.get_closest_point_to_segment(e.p,before,h.p))>rad:continue
  h.ids.append(e.sn)
  if h.back:
   if modded(13):strike(e,4,Color("81eecc"))
   if 1 in s.skills and 2 in s.skills:perk(e,1,1)
   if 0 in s.gear or s.moon or modded(3):strike(e,(3 if 0 in s.gear else 0)+(5 if modded(3) else 0)+(2 if s.moon else 0),SEA)
   if (0 in s.gear or modded(3)) and 1 in s.skills and 2 not in s.skills:perk(e,1,1)
   if modded(3) and (3 in s.skills or modded(6)):fracture(e.p,-h.dir)
   continue
  var dmg=(9 if modded(14) else 5)+(4 if 2 in s.gear and not chain() else 0)+surge_bank
  if modded(6) and modded(0) and surge_bank>0:perk(e,1,mini(surge_bank,5))
  if modded(8) and e.p.distance_to(ship)<92:pulse(8)
  if modded(8):dmg=dmg*2 if e.p.distance_to(ship)<92 else maxi(1,dmg-2)
  surge_bank=0;combo+=1
  if modded(11) and combo%8==0 and not room().get("mended",false) and s.hp<9:pulse(11);room().mended=true;s.hp=mini(9,s.hp+1);fx(ship,1,SEA)
  strike(e,dmg)
  if (2 in s.skills and 3 in s.skills) or (modded(2) and modded(3)):fracture(e.p,h.dir)
  if 0 in s.skills and 4 in s.skills and shield and ship.distance_to(e.p)<92:
   strike(e,4,TINT[4]);fx(e.p,1,TINT[4],.2)
  if held and e.hp>0 and (e.id!=6 or e.mode=="rest"):
   snag=e;timer.rip=.34
  if modded(2) and e.id!=6:
   pulse(2)
   var dest=e.p.move_toward(ship,minf(64,maxf(0,e.p.distance_to(ship)-43)))
   if blocked(e.p,dest) or dest.distance_to(clamp_sea(dest))>3:strike(e,12,SUN);cue("shell")
   else:e.p=dest
   fx(h.p,0,SUN,.19,e.p)
  if modded(6) and draw_count%3==0 and 1 not in s.skills:pulse(6);perk(e,1,1)
  for t in s.skills:perk(e,t,2)
  if 2 not in s.skills and not modded(14):h.back=true;h.ids=[];break
 if h.back and not returning:
  for id in [3,7,13]:
   if modded(id):pulse(id)
 if h.back and not returning and modded(15):
  pulse(15)
  var center=before if blocked(before,h.p) else h.p
  fx(center,6,Color("f5a1ce"),.31,h.dir);cue("crack")
  for j in 7:
   fire(center,h.dir.rotated(j*TAU/7.)*293,3,true)
   bullets.back().life=.34;bullets.back().pearl=true
 if h.back and h.p.distance_to(ship)<5:
  hook={};timer.swing=.065;cue("ratchet")
func dash():
 if cd("dash") or cd("intro"):return
 if 3 in s.skills and (modded(5) or 0 in s.skills):
  for side in [-1,1]:
   for offset in [-.25,.25]:fire(ship,aim.orthogonal().rotated(offset)*side*300,3,true)
  cue("glass")
 timer.dash=1.04;timer.burst=.155;timer.safe=maxf(.27,timer.get("safe",0.))
 course=vel.normalized() if vel.length()>20 else aim
 cue("rush")
func surge():
 if (s.tide<1 and not s.get("free_wave",false)) or pull or cd("wave") or not enemies:return
 if not s.get("free_wave",false):s.tide-=1
 s.free_wave=false;timer.wave=1.;timer.safe=.74;cue("wave")
 fx(ship,3,SEA,.45)
 bullets.clear()
 for e in enemies:
  if e.p.distance_to(ship)<116:strike(e,6)
func gift(e):
 if e.lost:return e.get("stolen",0)
 for t in e.genes:
  if int(t) not in s.skills:return int(t)
 return e.extra if e.extra>=0 else (NATIVE[s.level] if e.id==6 else POWER[e.id])
func price(e):return 2 if e.id==6 else 1
func available(e):return not e.lost and gift(e) not in s.skills
func steal():
 if f or pull or not enemies or cd("intro"):return
 var best=9999.
 var foe={}
 for e in enemies:
  if not available(e) or e.hp<=0:continue
  var d=target.distance_to(e.p)
  if e.mode=="rest":d-=66
  if d<best:best=d;foe=e
 if not foe:say("已掌握","All traits known",1.3);return
 if s.tide<price(foe):
  say("潮能不足 · %d"%price(foe),"Need %d tide"%price(foe));return
 if ship.distance_to(foe.p)>254 or blocked(ship,foe.p):
  say("太远或受阻","Get closer · clear the reef");return
 held=false;snag={};right=true;aimed=foe.sn;hook={}
 latch(foe)
func latch(e):
 if not right or pull or e.sn!=aimed or e.mode!="rest" or e.hp<=0:return
 if ship.distance_to(e.p)>262 or blocked(ship,e.p):return
 pull={"e":e,"v":0.,"t":0.};cue("lockon")
func resolve():
 aimed=-1;right=false
 if not pull:return
 var e=pull.e
 if pull.v>=1 and e.hp>0:
  e.stolen=gift(e);s.tide-=price(e);s.skills.append(e.stolen);s.steals+=1
  e.lost=true;e.t=.82
  if modded(10):
   pulse(10)
   s.free_wave=true
   for z in enemies:
    if z.id!=6:z.p=clamp_sea(z.p+ship.direction_to(z.p)*50)
  fx(e.p,0,SUN,.42,ship);fx(ship,1,SUN,.62);cue("steal")
  say(power(gift(e))+" 上竿 · "+tr2(ACTION[gift(e)],DO_EN[gift(e)]),"Stolen "+power(gift(e))+" · "+DO_EN[gift(e)],3.)
 else:cue("snap");say("过早松手","Too early · fill the ring")
 right=false;pull={}
func enemy_step(e):
 latch(e)
 e.hurt=maxf(0,e.hurt-dt)
 if e.id==6 and e.has("sink") and pull and pull.e==e:undertow(e)
 if pull and pull.e==e:
  pull.t+=dt
  var back=vel.dot(e.p.direction_to(ship))>17
  pull.v+=dt*(2.85 if back or meta.assist else 1.52)*(2 if 3 in s.gear else 1)
  if pull.t>1.65 or ship.distance_to(e.p)>305 or blocked(ship,e.p):
   pull={};right=false;aimed=-1;cue("snap");say("脱钩","Broken · keep close and clear")
  elif pull.v>=1:resolve()
  return
 e.t-=dt
 var boss=e.id==6
 if boss:undertow(e)
 var dir=e.p.direction_to(ship)
 if boss and not half and e.hp<=e.max*.5:
  e.erase("sink");timer.surge_mark=0;timer.undertow=.81;half=true;timer.intro=.62;cue("rage");bullets.clear();e.mode="swim";e.t=.31;hook={};held=false
  fx(e.p,1,BLOOD,.5)
 var step=e.p
 if e.has("push") and e.mode in ["swim","rest"]:
  step+=e.push*dt;e.push=e.push.move_toward(Vector2.ZERO,dt*1100.)
 match e.mode:
  "swim":
   var stop=123 if e.id in [3,4,5,6] else 58
   var speed=(79 if not boss else 58)+s.level*6
   step+=(dir*clampf((e.p.distance_to(ship)-stop)/52.,-1.,1.)+dir.orthogonal()*sin(now*2+e.sn)*.54)*speed*dt
   if blocked(e.p,ship):
    step+=dir.orthogonal()*(1 if e.sn%2 else -1)*speed*dt
   if e.t<=0:
    e.mode="tell";e.old=e.p;e.a+=1
    e.act=(PATTERNS[s.level][int(e.a-1)%PATTERNS[s.level].size()] if boss else e.id)
    if boss and half:
     e.act=[[8,2,13,4],[14,3,13,5],[9,4,12,3],[10,1,14,10],[11,3,13,5],[9,10,13,11,14]][s.level][(e.a-1)%(5 if s.level==5 else 4)]
    if e.id>=7:e.act=[12,13,14,14,9,12,3,8,11][e.id-7]
    if e.extra>=0 and not e.lost and e.a%2==1:
     var gene=e.extra if e.genes.is_empty() else int(e.genes[int(e.a/2)%e.genes.size()])
     e.act=[2,1,3,4,5][gene];fx(e.p,1,TINT[gene],.37)
    if e.lost and e.extra<0:e.act=3 if boss or e.id==2 else 2
    if boss and e.lost:e.act=[3,4,2,13][(e.a+s.level)%4]
    e.dur=(.79 if not boss else (.76 if half else .95))*(1.4 if e.lost else 1.)
    e.dur-=s.level*.024
    if boss and half and e.act in [9,10,11]:e.dur+=.16
    e.t=e.dur
    e.aim=e.p+dir*minf(235 if e.act!=2 or boss else 97,e.p.distance_to(ship)+17)
    cue("shell" if e.act==2 else "danger")
  "tell":
   if e.t<=0:
    e.mode="strike";e.t=.28;e.dur=.28
    if e.act==12:
     reef_traps.append({"p":e.aim,"life":3.4,"age":0.});cue("electric")
    elif e.act==13:
     for side in [-1,1]:
      for j in 4:fire(e.p+e.p.direction_to(e.aim).orthogonal()*side*(19+j*14),e.p.direction_to(e.aim)*151,4)
     cue("wave")
    elif e.act==14:
     e.aim=clamp_sea(e.aim);cue("rush")
    elif e.act==9:
     for i in 18:fire(e.p,Vector2.from_angle(i*TAU/18+e.a)*132,4)
     cue("spikes")
    elif e.act==10:
     for i in [-1,0,1]:
      var at=clamp_sea(e.aim+Vector2(i*104,0))
      fx(at,0,SUN,.36,at-Vector2(7,146))
      if ship.distance_to(at)<29:hurt(at,king(s.level)+tr2(" · 雷击"," / Bolt"),2)
     cue("electric")
    elif e.act==11:
     for i in [-1,1]:
      var at=e.aim+Vector2(0,43*i)
      for j in 9:fire(Vector2(28+j*73,at.y),Vector2(i*149,0),4)
     cue("wave")
    elif e.act in [4,1]:
     cue("electric" if e.act==1 else "spikes")
     var count=(11 if half else 7) if boss else 5
     for j in count:
      fire(e.p,e.p.direction_to(e.aim).rotated((j-(count-1)*.5)*.29)*(137 if e.act==4 else 203),e.act)
    else:cue("rush" if e.act!=2 else "chomp")
  "strike":
   var a=clampf(1.-e.t/e.dur,0,1)
   if boss and half and s.level>=2 and e.act==9 and not cd("eddy") and a>.2:
    timer.eddy=2.3
    for j in 8:fire(e.p,Vector2.from_angle(j*PI/4+e.a)*97,4)
   if e.act==8:
    if a>.38 and a<.82 and absf(ship.x-e.aim.x)<73:hurt(e.aim,namefish(e.id)+tr2(" · 封航"," / Clamp"),2)
   elif e.act==2:
    if a>.34 and a<.81 and not blocked(e.p,ship) and ship.distance_to(e.aim)<(38 if boss else 23):hurt(e.aim,namefish(e.id)+tr2(" · 合钳"," / Crush"),2 if boss else 1)
   elif e.act in [3,5,14]:
    step=e.old.lerp(e.aim,a)
    if e.act==14:step+=e.old.direction_to(e.aim).orthogonal()*sin(PI*a)*51
    if blocked(e.p,step) or step.distance_to(clamp_sea(step,32 if boss else 14))>3:
     step=e.p;e.t=0;fx(step,5,SUN,.25,dir);cue("shell")
    if not blocked(step,ship) and step.distance_to(ship)<(37 if boss else 21):hurt(step,namefish(e.id)+tr2(" · 冲撞"," / Rush"),2 if boss else 1)
   if e.t<=0:
    if boss and (half or s.level>=3) and e.a%2==1:
     e.mode="swim";e.t=.13
    else:
     e.mode="rest";e.t=(1.15 if not half else .93) if boss else (1.29 if available(e) else .65)
    if available(e) and e.mode=="rest":cue("sigil")
  "rest":
   if e.t<=0:e.mode="swim";e.t=maxf(.19,(.30 if half else .59)-.06*s.level)+(.7 if e.lost else 0.)
 e.p=clamp_sea(step,32 if boss else 14)
 if boss and e.mode=="swim" and ship.distance_to(e.p)<70:e.p=clamp_sea(e.p+ship.direction_to(e.p)*dt*100.,30)
func tick(delta,move):
 dt=minf(.04,delta)
 if pause_hit>0:pause_hit-=dt;return
 gloom=move_toward(gloom,float(s.moon),dt*.68);receipt_time-=dt
 now+=dt;entry-=dt;notice_time-=dt;flash-=dt;shake-=dt
 for k in timer:timer[k]-=dt
 for a in motes.duplicate():
  a.t-=dt
  if a.t<=0:motes.erase(a)
 if snag and (not cd("rip") or snag.hp<=0 or not held):snag={}
 if timer.has("final"):
  if held:final_pull+=dt
  if final_pull>=.89 and not cd("finish"):
   timer.finish=5.;fx(enemies[0].p,6,SUN,.45,aim);hitstop(.34);cue("crack");pause_hit=.09
  if final_pull>=1.15 or not cd("final"):
   final_landed=final_pull>=1.15;end_run(true)
  return
 if cd("intro"):return
 if pending_swap>=0 and not cd("chain"):
  var choice=pending_swap;pending_swap=-2;quick(choice)
 if right and not pull and enemies.all(func(e):return e.sn!=aimed or e.hp<=0):
  aimed=-1;right=false
 recoil=recoil.move_toward(Vector2.ZERO,dt*26)
 drift=drift.lerp((MID-ship)*.009,1.-exp(-dt*6.))
 vel=vel.move_toward(move*158,dt*(1610 if move==Vector2.ZERO or vel.dot(move)<0 else 1420))
 ship=clamp_sea(ship+(course*425 if cd("burst") else vel)*dt)
 if s.node==12 and 7 in room().list and not f and pools and ship.distance_to(pools[0])<173:
  ship=clamp_sea(ship.move_toward(pools[0],dt*26))
 if not enemies and not f and not cd("port") and not cd("burst"):
  var near=near_gate()
  if near>=0 and move.dot(grid(near)-grid(s.node))>.25 and ship.distance_to(gate(near))<21:
   travel(near);return
 if cd("burst") and modded(5):
  pulse(5)
  fx(ship,1,SEA,.2)
  for z in enemies:
   if ship.distance_to(z.p)<58 and not cd(str(z.sn)):
    strike(z,11,SEA);timer[str(z.sn)]=.5
  for b in bullets.duplicate():
   if ship.distance_to(b.p)<53:bullets.erase(b)
 for patch in reef_traps.duplicate():
  patch.age+=dt
  if patch.age>patch.life:reef_traps.erase(patch)
  elif patch.age>.45 and ship.distance_to(patch.p)<32:hurt(patch.p,tr2("水母 · 电网","Shock pool"))
 if not cd("wake") and vel.length()>12:
  wake.push_front(ship+Vector2(0,12));timer.wake=.058
  if wake.size()>11:wake.pop_back()
 elif vel.length()<=12 and wake:wake.pop_back()
 if (target-ship).length()>2:aim=ship.direction_to(target)
 progress_fish()
 if held and not f and enemies and not right:attack()
 weapon()
 for e in enemies:
  if cd("final"):return
  if e.hp>0:enemy_step(e)
 for b in bullets.duplicate():
  b.life-=dt
  if b.good and (1 in s.skills or modded(6)) and enemies:
   var closest=140.
   var seek=b.v
   for z in enemies:
    var dist=z.p.distance_to(b.p)
    if dist>16 and dist<closest and z.hp>0:closest=dist;seek=b.p.direction_to(z.p)*300
   b.v=b.v.lerp(seek,dt*6)
  var p=b.p+b.v*dt
  if blocked(b.p,p) and not cd("chip"):
   timer.chip=.08;fx(b.p,5,SEA,.15,-b.v.normalized())
  if blocked(b.p,p) or b.life<=0 or p.x<6 or p.x>634 or p.y<34 or p.y>317:
   bullets.erase(b);continue
  b.p=p
  if b.good:
   for e in enemies:
    if p.distance_to(e.p)<(34 if e.id==6 else 18):
     strike(e,1 if b.has("pearl") else 3,SEA)
     if 1 in s.skills and not cd("relay"):
      timer.relay=.16;perk(e,1,1,p)
     bullets.erase(b);break
  elif p.distance_to(ship)<13:
   hurt(p,tr2("飞棘" if b.k==4 else "放电","Spine" if b.k==4 else "Shock"),2 if boss_mode and s.level>=2 else 1);bullets.erase(b)
 if page!="play":return
 var active=enemies.size()
 enemies=enemies.filter(func(e):return e.hp>0)
 if pull and pull.e.hp<=0:pull={}
 if boss_mode and enemies.size()==1 and enemies[0].id!=6:boss_mode=false;s.fast=true
 if active and not enemies and not f:
  reef_traps=[];right=false;aimed=-1
  if boss_mode or s.fast:end_run(true)
  else:finish_room()
