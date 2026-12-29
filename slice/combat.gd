extends "res://slice/waters.gd"
const SEA=Color("70f9df")
const SUN=Color("ffca5e")
const BLOOD=Color("ff544f")
const PAPER=Color("fff3cb")
const INK=Color("111731")
const TINT=[Color("a3d6ff"),Color("ffe152"),Color("5dffd1"),Color("ffb5d6"),Color("ff8353")]

var chain_end=MID
var pause_hit=0.
func spawn(k,p,extra=-1,rank=1):
 serial+=1
 var hp=[9,12,24,17,21,33,[114,154,192,232,272,332][s.level]][k]+(s.level*3 if k!=6 else 0)+(5 if s.phase and k!=6 else 0)+(7*rank+3 if extra>=0 else 0)
 if k==6:
  boss_mode=true;timer.intro=2.1;cue("boss");p=Vector2(366,119)
 elif p.distance_to(ship)<76:p=clamp_sea(ship+ship.direction_to(p)*103.)
 enemies.append({"id":k,"p":p,"old":p,"hp":hp,"max":hp,"extra":extra,"rank":rank,"sn":serial,"mode":"swim","t":.83+.28*enemies.size(),"a":0,"lost":false,"aim":ship,"hurt":0.,"dur":1.,"act":0,"v":Vector2.ZERO})
func end_run(ok):
 focus=0;held=false;right=false
 if ok:
  if final_landed:unlock(6+s.level,roundi(rng.randf_range(563,812))+s.level*83)
  if s.level<5:
   page="pass";s.pending_pass=true;s.selection=pick;meta.slot=s.duplicate(true);store_meta();cue("victory");return
  meta.wins+=1
 won=ok;page="end";meta.slot={}
 cue("victory" if won else "loss");store_meta()
func next_sea():
 if page!="pass":return
 s.erase("pending_pass");s.level+=1
 if focus==0 and s.hp<9:s.hp=mini(9,s.hp+2)
 else:s.tide=mini(3,s.tide+1);s.bait+=2
 final_landed=false;final_pull=0.;pause_hit=0.;build_sea();cue("in")
func hurt(p,why):
 if cd("safe") or page!="play":return
 if shield:
  shield=false;timer.safe=.65;cue("shield");fx(ship,1,SEA);return
 s.hp-=1;timer.safe=1.24;flash=.42;from_hit=p;last=why
 fx(ship,2,BLOOD,.84,Vector2.ZERO,why+"  -1")
 cue("hurt");hitstop(.26)
 if s.hp<=0:end_run(false)
func strike(e,n,col=PAPER):
 if e.hp<=0 or cd("final"):return
 e.hp-=n
 if e.id==6 and e.hp<=0 and enemies.size()>1:
  e.hp=1;say("护卫还在 · 先清掉小鱼","Kill the escorts first")
 if e.id==6 and e.hp<=0 and enemies.size()==1:
  e.hp=1;timer.final=4.5;final_pull=0.;held=false;hook={};pull={};bullets=[];cue("lockon");return
 e.hurt=.108
 if col==PAPER:
  hitstop(.105);fx(e.p,4,PAPER,.16,e.p.direction_to(ship))
 fx(e.p,2,col,.42,Vector2.ZERO,str(n))
 if e.hp<=0:
  fx(e.p,1,SUN,.54);cue("kill");hitstop(.12)
 else:
  cue("hit");pause_hit=.048 if col==PAPER else .022
func attack():
 if hook or pull or cd("chain") or cd("swing") or f or cd("intro"):return
 hook={"p":ship,"dir":aim,"back":false,"ids":[],"d":0.,"mirror":{}}
 cue("cast");vel-=aim*44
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
    if b!=e and b.p.distance_to(p)<160:
     fx(p,0,TINT[1],.27,b.p);strike(b,3+strength,TINT[1])
  2:
   strike(e,1+strength,TINT[2]);fx(p,0,SEA,.18,p+aim*53.)
  3:
   for side in [-1,1]:fire(p,aim.rotated(side*.53)*300,3,true)
   strike(e,1+strength,TINT[3])
  4:strike(e,(5 if s.hp<=4 else 2)+strength,TINT[4]);fx(p,1,TINT[4])
func weapon():
 var was=chain_pos
 if cd("chain"):
  chain_pos=ship.lerp(chain_end,sin(PI*timer.chain/.32))
  if timer.chain<=.18 and timer.chain+dt>.18 and chain():
   var a=chain()
   if cd("fish_cost"):
    a.uses+=1
    if 1 not in s.gear or int(a.uses)%2:a.hp-=1
   for e in enemies:
    if e.p.distance_to(chain_end)<43 and not blocked(ship,e.p):
     strike(e,3,SEA);perk(e,POWER[a.id],1,chain_pos)
     if a.extra>=0 and a.extra!=POWER[a.id]:
      perk(e,a.extra,a.rank,chain_pos);fx(e.p,2,TINT[a.extra],.48,Vector2.ZERO,power(a.extra))
   fx(chain_end,1,SEA,.22)
   if a.hp<=0:
    eat(s.chain);say("链鱼耗尽","Chain spent",1.)
 else:chain_pos=was.lerp(ship-aim*38+Vector2(0,8+sin(now*5)*4),minf(1,dt*11))
 if not hook:return
 var h=hook
 var before=h.p
 if not h.back:
  h.p+=h.dir*dt*735;h.d+=dt*735
  if blocked(before,h.p) or h.d>=210 or h.p.x<14 or h.p.x>626 or h.p.y<40 or h.p.y>319:
   h.back=true;h.ids=[];cue("out")
 else:h.p=h.p.move_toward(ship,dt*925)
 for e in enemies:
  var rad=33 if e.id==6 else 17
  if h.back and s.moon and not h.mirror.has(e.sn) and (ship*2-h.p).distance_to(e.p)<rad+7:
   strike(e,9,SEA);h.mirror[e.sn]=true
   if s.get("moon_gift",-1)>=0:perk(e,int(s.moon_gift),1)
  if e.sn in h.ids or e.p.distance_to(Geometry2D.get_closest_point_to_segment(e.p,before,h.p))>rad:continue
  h.ids.append(e.sn)
  if h.back:
   if 0 in s.gear or s.moon:strike(e,3 if 0 in s.gear else 2,SEA)
   if 0 in s.gear and 1 in s.skills:perk(e,1,1)
   continue
  strike(e,5+(4 if 2 in s.gear and not chain() else 0))
  for t in s.skills:perk(e,t,2)
  if 2 not in s.skills:h.back=true;h.ids=[];break
 if h.back and h.p.distance_to(ship)<5:
  hook={};timer.swing=.095;cue("ratchet")
func dash():
 if cd("dash") or cd("intro"):return
 timer.dash=1.04;timer.burst=.155;timer.safe=maxf(.27,timer.get("safe",0.))
 course=vel.normalized() if vel.length()>20 else aim
 cue("rush")
func surge():
 if s.tide<1 or cd("wave") or not enemies:return
 s.tide-=1;timer.wave=1.;timer.safe=.74;cue("wave")
 fx(ship,3,SEA,.45)
 bullets.clear()
 for e in enemies:
  if e.p.distance_to(ship)<116:strike(e,6)
func gift(e):return e.extra if e.extra>=0 else (NATIVE[s.level] if e.id==6 else POWER[e.id])
func price(e):return 2 if e.id==6 else 1
func available(e):return not e.lost and gift(e) not in s.skills
func steal():
 if f or pull or not enemies or cd("intro"):return
 var best=1000.
 var foe={}
 for e in enemies:
  if e.mode!="rest" or not available(e):continue
  var d=target.distance_to(e.p)
  if d<best:best=d;foe=e
 if not foe:
  say("等它出招后露出金环 · 已有招式不能重复夺","Wait for a gold ring · no duplicate skills",1.4);return
 if s.tide<price(foe):
  say("潮能不足 · 拉上凶鱼可恢复","Need tide · land a predator");return
 if ship.distance_to(foe.p)>210 or blocked(ship,foe.p):
  say("靠近金环 · 避开礁石","Move closer · clear the reef");return
 hook={};held=false;right=true;pull={"e":foe,"v":0.,"t":0.};cue("lockon")
func resolve():
 if not pull:return
 var e=pull.e
 if pull.v>=1 and e.hp>0:
  s.tide-=price(e);s.skills.append(gift(e));s.steals+=1
  e.lost=true;e.t=.82
  fx(e.p,0,SUN,.42,ship);fx(ship,1,SUN,.62);cue("steal")
  say(power(gift(e))+" 上竿 · "+tr2(ACTION[gift(e)],DO_EN[gift(e)]),"Stolen "+power(gift(e))+" · "+DO_EN[gift(e)],3.)
 else:cue("snap");say("松早了 · 金环闭合再松手","Too early · fill the ring")
 right=false;pull={}
func enemy_step(e):
 e.hurt=maxf(0,e.hurt-dt)
 if pull and pull.e==e:
  pull.t+=dt
  var back=vel.dot(e.p.direction_to(ship))>17
  pull.v+=dt*(1.85 if back or meta.assist else .34)*(2 if 3 in s.gear else 1)
  if pull.t>1.65 or ship.distance_to(e.p)>267 or blocked(ship,e.p):
   pull={};right=false;cue("snap");say("断开 · 反拉时别绕礁或离太远","Broken · keep close and clear")
  elif pull.v>=1 and meta.assist:resolve()
  return
 e.t-=dt
 var boss=e.id==6
 var dir=e.p.direction_to(ship)
 if boss and not half and e.hp<=e.max*.5:
  half=true;timer.intro=1.42;cue("rage");bullets.clear();e.mode="swim";e.t=.45
 var step=e.p
 match e.mode:
  "swim":
   var stop=123 if e.id in [3,4,5,6] else 58
   var speed=(62 if not boss else 37)+s.level*4
   step+=(dir*clampf((e.p.distance_to(ship)-stop)/52.,-1.,1.)+dir.orthogonal()*sin(now*2+e.sn)*.54)*speed*dt
   if e.t<=0:
    e.mode="tell";e.old=e.p;e.a+=1
    e.act=(PATTERNS[s.level][int(e.a-1)%PATTERNS[s.level].size()] if boss else e.id)
    if e.extra>=0 and not e.lost and e.a%2==1:
     e.act=[2,1,3,4,5][e.extra];fx(e.p,1,TINT[e.extra],.37)
    if e.lost and e.extra<0:e.act=3 if boss or e.id==2 else 2
    if boss and e.lost and e.extra<0:e.act=4 if s.level!=2 else 3
    e.dur=(.79 if not boss else (.72 if half else 1.12))*(1.4 if e.lost else 1.)
    e.dur-=s.level*.024
    e.t=e.dur
    e.aim=e.p+dir*minf(235 if e.act!=2 or boss else 97,e.p.distance_to(ship)+17)
    cue("shell" if e.act==2 else "danger")
  "tell":
   if e.t<=0:
    e.mode="strike";e.t=.28;e.dur=.28
    if e.act==9:
     for i in 18:fire(e.p,Vector2.from_angle(i*TAU/18+e.a)*132,4)
     cue("spikes")
    elif e.act==10:
     for i in [-1,0,1]:
      var at=clamp_sea(e.aim+Vector2(i*104,0))
      fx(at,0,SUN,.36,at-Vector2(7,146))
      if ship.distance_to(at)<29:hurt(at,king(s.level)+tr2(" · 雷击"," / Bolt"))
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
   if e.act==8:
    if a>.38 and a<.82 and absf(ship.x-e.aim.x)<73:hurt(e.aim,namefish(e.id)+tr2(" · 封航"," / Clamp"))
   elif e.act==2:
    if a>.34 and a<.81 and ship.distance_to(e.aim)<(38 if boss else 23):hurt(e.aim,namefish(e.id)+tr2(" · 合钳"," / Crush"))
   elif e.act in [3,5]:
    step=e.old.lerp(e.aim,a)
    if blocked(e.p,step):step=e.p;e.t=0
    if step.distance_to(ship)<(37 if boss else 21):hurt(step,namefish(e.id)+tr2(" · 冲撞"," / Rush"))
   if e.t<=0:
    e.mode="rest";e.t=1.45 if available(e) else .71
    if available(e):cue("sigil")
  "rest":
   if e.t<=0:e.mode="swim";e.t=(.34 if half else .72)+(.7 if e.lost else 0.)
 e.p=clamp_sea(step,32 if boss else 14)
func tick(delta,move):
 dt=minf(.04,delta)
 if pause_hit>0:pause_hit-=dt;return
 gloom=move_toward(gloom,float(s.moon),dt*.68);receipt_time-=dt
 now+=dt;entry-=dt;notice_time-=dt;flash-=dt;shake-=dt
 for k in timer:timer[k]-=dt
 for a in motes.duplicate():
  a.t-=dt
  if a.t<=0:motes.erase(a)
 if timer.has("final"):
  if held:final_pull+=dt
  if final_pull>=1.15 or not cd("final"):
   final_landed=final_pull>=1.15;end_run(true)
  return
 if cd("intro"):return
 vel=vel.move_toward(move*147,dt*1310)
 ship=clamp_sea(ship+(course*425 if cd("burst") else vel)*dt)
 if not cd("wake") and vel.length()>12:
  wake.push_front(ship+Vector2(0,12));timer.wake=.058
  if wake.size()>11:wake.pop_back()
 elif vel.length()<=12 and wake:wake.pop_back()
 if (target-ship).length()>2:aim=ship.direction_to(target)
 progress_fish()
 if held and not f and enemies:attack()
 weapon()
 for e in enemies:
  if cd("final"):return
  if e.hp>0:enemy_step(e)
 for b in bullets.duplicate():
  b.life-=dt
  var p=b.p+b.v*dt
  if blocked(b.p,p) or b.life<=0 or p.x<6 or p.x>634 or p.y<34 or p.y>317:
   bullets.erase(b);continue
  b.p=p
  if b.good:
   for e in enemies:
    if p.distance_to(e.p)<18:strike(e,3,SEA);bullets.erase(b);break
  elif p.distance_to(ship)<13:
   hurt(p,tr2("飞棘" if b.k==4 else "放电","Spine" if b.k==4 else "Shock"));bullets.erase(b)
 if page!="play":return
 var active=enemies.size()
 enemies=enemies.filter(func(e):return e.hp>0)
 if pull and pull.e.hp<=0:pull={}
 if boss_mode and enemies.size()==1 and enemies[0].id!=6:boss_mode=false;s.fast=true
 if active and not enemies and not f:
  if boss_mode or s.fast:end_run(true)
  else:finish_room()
