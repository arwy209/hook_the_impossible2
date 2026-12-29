extends "res://slice/combat.gd"
const TRINKETS=preload("res://slice/tackle.png")
const MAW=preload("res://slice/maw.png")
const RARE=preload("res://slice/rarities.png")
const DEPTHS=preload("res://slice/depths.png")
const HUNTERS=preload("res://slice/predators.png")
func piece(k,p):
 sprite(TRINKETS,p,24,24,k)
func landmark(n,p):
 if n==2 or n==4:
  sprite(BANK,p-Vector2(0,6),128,80,1 if n==2 else 2,0,false,.5)
  if n==2 and s.rooms["2"].taken:line(p-Vector2(10,9),p+Vector2(10,9),BLOOD,2)
 elif n==7:
  sprite(BANK,p-Vector2(0,3),128,80,4,0,false,.5)
  dot(p-Vector2(0,14),3,BLOOD)
 elif n==5:
  dot(p,10,PAPER);dot(p-Vector2(4,3),9,BOARD)
 elif n==0:boat(p,false,.5)
 else:
  for i in [-1,1]:
   var q=p+Vector2(i*7,i*3)
   draw_colored_polygon(PackedVector2Array([q+Vector2(-9,2),q+Vector2(3,-9),q+Vector2(6,2)]),INK)
   line(q-Vector2(10,-4),q+Vector2(3,-9),FADE)
   line(q-Vector2(11,-2),q+Vector2(8,2),SEA)
func skull(p,big=false):
 var a=2 if big else 1
 draw_set_transform(p.round(),0,Vector2.ONE*a)
 rect(-5,-4,10,7,INK);rect(-4,-5,8,7,BLOOD);rect(-3,-6,6,9,BLOOD)
 rect(-3,-3,2,2,INK);rect(1,-3,2,2,INK);rect(-1,0,2,1,INK)
 for i in [-2,0,2]:rect(i,2,1,2,PAPER)
 draw_set_transform(Vector2.ZERO)
const ABYSS=preload("res://slice/abyss.png")
var veil
func nightfall():
 if gloom<=0:return
 if not veil:
  veil=GradientTexture2D.new();veil.width=512;veil.height=512
  veil.fill=GradientTexture2D.FILL_RADIAL
  veil.fill_from=Vector2(.5,.5);veil.fill_to=Vector2(1.,.5)
  veil.gradient=Gradient.new()
  veil.gradient.offsets=PackedFloat32Array([0.,.21,.38,.55,.72,.91,1.])
  veil.gradient.colors=PackedColorArray([Color("05082000"),Color("05082004"),Color("05092036"),Color("05092088"),Color("04071abb"),Color("04071add"),Color("04071ae2")])
 var r=(304 if 5 in s.gear else 219)+sin(now*2)*4+(1.-gloom)*194
 var c=Color(1,1,1,gloom)
 draw_texture_rect(veil,Rect2(ship-Vector2.ONE*r,Vector2.ONE*r*2),false,c)
 var dark=Color("04071ae2")*c
 for side in [-1,1]:
  var x=ship.x+side*r
  if x>0 and x<640:rect(x if side>0 else 0,0,640-x if side>0 else x,360,dark)
  var y=ship.y+side*r
  if y>0 and y<360:rect(ship.x-r,y if side>0 else 0,r*2,360-y if side>0 else y,dark)
func glyph(t,p):
 var c=TINT[t]
 dot(p,9,INK);arc(p,8,c)
 match t:
  0:
   for j in [-1,1]:line(p+Vector2(j*4,-4),p+Vector2(j*3,2),c,2);line(p+Vector2(j*3,2),p+Vector2(0,5),c,2)
  1:line(p+Vector2(3,-5),p+Vector2(-3,0),c,2);line(p-Vector2(3,0),p+Vector2(3,0),c,2);line(p+Vector2(3,0),p+Vector2(-2,5),c,2)
  2:line(p-Vector2(4,4),p+Vector2(4,4),c,2);line(p+Vector2(4,4),p+Vector2(4,-1),c,2)
  3:
   for j in [-1,0,1]:line(p+Vector2(0,4),p+Vector2(5*j,-4),c,2)
  4:
   for j in [-1,1]:line(p+Vector2(4*j,-4),p+Vector2(j,4),c,2)
func king_sprite(i,p,z=1,mod=Color.WHITE):
 if not i:sprite(LORD,p,128,96,0,0,false,z,mod)
 else:sprite(ABYSS,p,128,96,i-1,int(clock*3)%2,p.x<ship.x,z,mod)
const BANK=preload("res://slice/shore.png")
const FONT=preload("res://art/font/fusion-pixel-12px-proportional-zh_hans.ttf")
const CAT=preload("res://slice/skipper.png")
const SKY=preload("res://slice/dusk.png")
const SEAFOOD=preload("res://slice/shoal.png")
const ROCK=preload("res://slice/reef.png")
const LORD=preload("res://slice/keeper.png")
const CLAW=preload("res://slice/pincer.png")
const FADE=Color("91b6c7")
const BOARD=Color("1a2948")
func rect(x,y,w,h,c):draw_rect(Rect2(roundf(x),roundf(y),roundf(w),roundf(h)),c)
func line(a,b,c,w=1):draw_line(a.round(),b.round(),c,w)
func dot(p,r,c):draw_circle(p.round(),r,c)
func arc(p,r,c,squash=1.,part=1.,start=0.):
 var prev=p+Vector2.from_angle(start)*Vector2(r,r*squash)
 for i in 30:
  var q=p+Vector2.from_angle(start+TAU*(i+1)*part/30.)*Vector2(r,r*squash)
  line(prev,q,c);prev=q
func label(x,y,v,c=PAPER,z=1,center=false):
 if pad and v is String:v=v.replace("左键","A").replace("右键","RB").replace("空格","B").replace("方向键","十字键").replace("回车","A").replace("Esc","B").replace("LMB","A").replace("RMB","RB").replace("Space","B")
 if center:x-=FONT.get_string_size(str(v),HORIZONTAL_ALIGNMENT_LEFT,-1,12).x*z*.5
 draw_set_transform(Vector2(roundf(x),roundf(y)),0,Vector2.ONE*z)
 draw_string(FONT,Vector2(0,12),str(v),HORIZONTAL_ALIGNMENT_LEFT,-1,12,INK)
 draw_string(FONT,Vector2(0,11),str(v),HORIZONTAL_ALIGNMENT_LEFT,-1,12,c)
 draw_set_transform(Vector2.ZERO)
func mid(y,v,c=PAPER,z=1):label(320,y,v,c,z,true)
func panel(x,y,w,h,edge=Color("517589")):
 rect(x+2,y+3,w,h,Color("0a0e23be"));rect(x,y+3,w,h-6,INK);rect(x+3,y,w-6,h,INK)
 rect(x+2,y+2,w-4,h-4,edge);rect(x+3,y+3,w-6,h-6,BOARD)
 for i in [x+2,x+w-5]:
  for j in [y+2,y+h-5]:rect(i,j,3,3,SUN)
func bar(x,y,w,v,c,h=5):
 rect(x-1,y-1,w+2,h+2,INK);rect(x,y,w,h,Color("3d455d"));rect(x,y,w*clampf(v,0,1),h,c)
func sprite(tex,p,w,h,i=0,j=0,flip=false,z=1,mod=Color.WHITE):
 draw_set_transform(p.round(),0,Vector2(-z if flip else z,z))
 draw_texture_rect_region(tex,Rect2(-w*.5,-h*.5,w,h),Rect2(i*w,j*h,w,h),mod)
 draw_set_transform(Vector2.ZERO)
func fish(k,p,flip=false,z=1,mod=Color.WHITE):sprite(RARE if k>=10 else SEAFOOD,p,48,32,k-10 if k>=10 else k,int(clock*7)%4,flip,z,mod)
func boat(p,flip,z=1):sprite(CAT,p+Vector2(0,roundf(sin(clock*2.8)*1.3)*z),64,48,int(clock*3)%4,0,flip,z)
func water():
 var night=s.node>=4
 rect(-6,-6,652,372,INK)
 sprite(DEPTHS,Vector2(320,176),640,280,0,s.level,s.node%2==1)
 if night:rect(0,36,640,280,Color("060d304f"))
 for i in 145:
  var y=40+(i*173)%272
  var x=fposmod(i*88.32+sin(i*28)*87+now*(6 if i%3 else -4),677)-25
  rect(x,y,3+(i*13)%16,1,Color("b8f5de35") if i%4 else Color("00133633"))
  if sin(now*2+i*12)>.95:rect(x+3,y-2,4,1,Color("f5efc792"))
 for k in 4:
  var a=Vector2(fposmod(now*23+k*213,780)-85,87+k*56)
  for j in 5:
   var p=a+Vector2(-j*14,sin(j*37+now*2)*7)
   rect(p.x,p.y,7,2,Color("113f6088"));rect(p.x-2,p.y-1,2,4,Color("113f6088"))
 rect(0,36,640,280,[Color("516c520e"),Color("17477841"),Color("219d792c"),Color("49307043"),Color("69253539"),Color("08093265")][s.level])
 if s.node==7 and pools and not enemies:
  var eye0=pools[0]
  if not f:skull(eye0-Vector2(0,59),true)
  for i in 8:
   var radius=22+i*6+sin(now*1.6+i)*3
   arc(eye0,radius,Color("86b2b766") if i%2 else Color("071933af"),.5,.65,now*.83+i*.52)
  king_sprite(s.level,eye0+Vector2(0,5),1,Color("1b293e88"))
 if night and not s.moon:
  for j in 96:
   var x=(401 if s.node==5 else 509)+sin(j*33+now*2)*26
   var w=5+21*(1+sin(j*51+now*3))
   rect(x-w/2,41+j*3,w,1,Color("ffe8a9" if j%5==0 else "759aa4"))
 for i in 4:
  var p=Vector2([18,138,492,617][i],[40,31,33,45][i]+sin(s.node*3+i*37)*6)
  sprite(BANK,p,128,80,0 if i%2 else [0,0,1,3,2,3,1,3][s.node%8],0,i==3)
 for i in 3:
  var p=Vector2([8,330,610][i],335+cos(i*33+s.node)*12)
  sprite(BANK,p,128,80,[0,1,4,0,4,3,1,3][s.node%8] if i!=1 else 0)
 for i in 16:
  var p=Vector2(7 if i%2 else 632,69+i*15)
  if i%4==0 or i%4==3:sprite(ROCK,p,40,48,i%3)
 for j in rocks.size():
  var a=rocks[j]
  arc(a+Vector2(0,10),23+sin(clock*2+j)*3,Color("7ec5bf"),.36,.72,clock+j)
  sprite(ROCK,a,40,48,(s.node+j)%4)
 if s.node in [2,4] and not room().taken:
  var p=Vector2(393,178+sin(clock*2)*2)
  sprite(BANK,p,128,80,1 if s.node==2 else 2)
  label(p.x+39,p.y-7,"E",SUN)
 for i in pools.size():
  if f and i==f.i:continue
  var p=pools[i]
  for j in 4:arc(p,fposmod(9*j+now*9,37),SEA if j%2 else PAPER,.42,.61,now*1.7+j*12)
  for j in 8:dot(p+Vector2.from_angle(j*2.4+now*1.8)*Vector2(20,8),1.5,PAPER if j%2 else SEA)
  if s.node!=7 and (s.node!=5 or s.moon):
   var tone=[Color("9effab"),Color("79ddff"),Color("ffbb84"),Color("d4adff")][room().reef]
   for j in 3:
    var peak=p+Vector2(-13+j*13,13+sin(now*3+j)*2)
    if j<grade():line(peak-Vector2(3,0),peak+Vector2(3,0),SUN,2)
    var q=p+Vector2(-27+j*6,7)
    if room().reef==0:line(q,q+Vector2(sin(j+now*3)*3,-6-j*2),tone,2)
    elif room().reef==1:line(q,q-Vector2(6,0),tone)
    elif room().reef==2:dot(q+Vector2(0,-j*3),2,tone)
    else:arc(q-Vector2(0,fposmod(now*7+j*5,18)),2,tone)
  if s.node==5 and not s.moon:dot(p,11,SUN);dot(p-Vector2(4,3),10,Color("183d64"))
 if gloom>0:nightfall()
 for patch in reef_traps:
  var r=32 if patch.age>.45 else 32*patch.age/.45
  arc(patch.p,r,BLOOD)
  for j in 6:
   var a=Vector2.from_angle(now*2+j*TAU/6)
   line(patch.p+a*r,patch.p+a.rotated(1.95)*r,SUN if patch.age>.45 else BLOOD)
 if not enemies and not f:
  for n in exits():
   var p=gate(n)
   var d=grid(n)-grid(s.node)
   for j in 3:
    var at=p-d*(12+fposmod(j*15-clock*18,45))
    for k in [-1,1]:line(at,at-d.rotated(k*.68)*6,PAPER if n==7 else Color("8ec5c8"),2)
   if n==7:skull(p,true)
   elif s.rooms[str(n)].seen:arc(p,7,SEA)
   else:label(p.x,p.y-7,"?",FADE,1,true)
  if room().stash and not room().taken:
   var chest=Vector2(380,190+sin(now*2)*2)
   dot(chest,14,INK);piece(4,chest);label(399,183,"E",SUN)
  if s.node==0:
   for j in s.offers.size():
    var q=prize(j)+Vector2(0,roundf(sin(clock*3+j)*2))
    arc(q+Vector2(0,11),19,SEA,.26)
    dot(q,15,INK);arc(q,15,SUN if j==nearest_prize() else FADE)
    piece(s.offers[j],q)
    label(q.x,q.y+17,mod_title(s.offers[j]),PAPER,1,true)
func enemy(e):
 var p=e.p+Vector2(0,sin(now*5+e.sn)*2)
 var king=e.id==6
 var h=48 if king else 19
 var tele=e.mode=="tell"
 var go=e.mode=="strike"
 var amount=clampf(1.-e.t/e.dur,0,1)
 var tint=Color(2.5,2.5,2.5) if e.hurt>0 else Color.WHITE
 var dest=e.aim
 var d=p.direction_to(dest)
 if king and half:
  arc(p,44,BLOOD,.84,.16,now*3);arc(p,44,BLOOD,.84,.16,now*3+PI)
 if king and cd("rise"):
  var u=clampf(1.-timer.rise/1.7,0.,1.)
  arc(p,40+u*53,PAPER,.32,.82,now*1.3);arc(p,42+u*68,SEA,.3,.76,-now*1.7)
  p.y+=30*(1-u);tint=Color(1,1,1,u)
  for j in 28:
   var angle=j*TAU/28+s.level*.51
   var rad=(39+u*(56+13*(j%3)))
   var at=p+Vector2(cos(angle)*rad,sin(angle)*rad*.37-sin(PI*u)*(14+j%6*5))
   if u>.08 and u<.94:
    line(at,at+Vector2(cos(angle)*7,-cos(PI*u)*6),TINT[NATIVE[s.level]],2)
    dot(at,1,PAPER)
 if tele or go:
  if e.act==12:
   arc(dest,32,BLOOD);arc(dest,34,SUN,1,amount)
   for i in 6:dot(dest+Vector2.from_angle(i*TAU/6+now)*32,2,BLOOD)
  elif e.act==13:
   for side in [-1,1]:
    for j in 4:
     var q=p+d.orthogonal()*side*(19+j*14)
     line(q,q+d*amount*32,BLOOD,2)
  elif e.act==14:
   for j in 18:
    var t=j/18.
    dot(e.old.lerp(dest,t)+e.old.direction_to(dest).orthogonal()*sin(PI*t)*51,2,BLOOD)
  elif e.act==9:
   for j in 18:
    var v=Vector2.from_angle(j*TAU/18+e.a)
    line(p+v*34,p+v*(39+amount*23),BLOOD,2)
  elif e.act==10:
   for i in [-1,0,1]:
    var at=clamp_sea(e.aim+Vector2(i*104,0))
    arc(at,29,BLOOD);arc(at,29,SUN,1,amount)
    line(at-Vector2(0,70),at-Vector2(0,70*(1.-amount)),SUN,2)
  elif e.act==11:
   for i in [-1,1]:
    for j in 9:
     var at=Vector2(28+j*73,dest.y+43*i)
     line(at,at+Vector2(i*(10+amount*20),0),BLOOD,3)
     dot(at,4,PAPER)
  elif e.act==8:
   var reach=71 if tele else 42
   for side in [-1,1]:
    var x=dest.x+side*reach
    for j in 12:
     rect(x,48+j*22,3,14,BLOOD)
     if j%3==0:sprite(CLAW,Vector2(x,69+j*22),64,48,int(tele),0,side>0)
  elif e.act==2:
   var r=38 if king else 23
   arc(dest,r,BLOOD);arc(dest,r+2,PAPER,1,amount)
   for i in [-1,1]:
    var a=dest+Vector2(i*(r+8-amount*7),0)
    line(a+Vector2(i*4,-7),a,BLOOD,3);line(a,a+Vector2(i*4,7),BLOOD,3)
    if not king:sprite(CLAW,dest+Vector2(i*(12 if go else 31),0),64,48,int(tele),0,i>0,.5)
  elif e.act in [3,5]:
   for j in range(8,int(dest.distance_to(p)),16):
    var q=p+d*(j+fmod(now*28,15))
    for i in [-1,1]:line(q-d.rotated(i*.65)*6,q,BLOOD,2)
  else:
   var count=(11 if half else 7) if king else 5
   for j in count:
    var dir=d.rotated((j-(count-1)*.5)*.29)
    line(p+dir*(h+3),p+dir*(h+7+amount*14),BLOOD,3)
  if tele:bar(p.x-16,p.y-h-11,32,amount,BLOOD,3)
 if gloom>0 and not tele and not go and e.mode!="rest" and e.hurt<=0:
  tint=Color.WHITE.lerp(Color("54617a"),gloom*smoothstep(83.,217.,ship.distance_to(p)))
 if king and s.level>0:
  king_sprite(s.level,p,1,tint)
 elif king:
  for side in [-1,1]:
   var arm=p+Vector2(side*(58+sin(now*3)*5),29)
   if e.act==2 and (tele or go):arm=arm.lerp(dest+Vector2(side*(24 if go else 53),0),1. if go else amount*.87)
   line(p,arm,INK,14);line(p,arm,Color("913657"),7)
   sprite(CLAW,arm,64,48,int(tele or e.mode=="rest"),0,side>0,1,tint)
  sprite(LORD,p,128,96,0,0,false,1,tint)
  if half:
   dot(p-Vector2(0,16),5,BLOOD)
   line(p+Vector2(-13,-9),p+Vector2(-4,6),SUN,2);line(p+Vector2(-4,6),p+Vector2(-11,14),SUN,2)
 else:
  if e.id>=7 and e.id<10:sprite(HUNTERS,p,48,32,e.id-7,int(clock*6)%4,p.x>ship.x,1,tint)
  else:fish(e.id,p,p.x>ship.x,1,tint)
  bar(p.x-15,p.y-h,30,float(e.hp)/e.max,BLOOD,3)
 if e.extra>=0 and not e.lost:
  glyph(e.extra,p+Vector2(26,-15))
  if e.genes.size()>1:glyph(int(e.genes[1]),p+Vector2(26,3))
  if tele and e.a%2==1:label(p.x,p.y+h+3,tr2("继承 · ","Ate ")+power(int(e.genes[int(e.a/2)%e.genes.size()]) if e.genes else e.extra),TINT[e.extra],1,true)
  arc(p,26,TINT[e.extra],.8,.87,now*3)
  if e.extra==1:
   var q=p+Vector2(-26,-13)
   line(q+Vector2(4,-8),q-Vector2(3,0),SUN,3);line(q-Vector2(3,0),q+Vector2(3,0),SUN,3);line(q+Vector2(3,0),q+Vector2(-3,9),SUN,3)
 if right and aimed==e.sn:
  arc(p,h+8,SUN);line(ship,p,SUN,2)
 if not f and e.mode=="rest" and available(e) and not cd("final"):
  arc(p,h+5,SUN,1,minf(1.,e.t/1.68))
  glyph(gift(e),p+Vector2(0,-h-9))
  if aimed==e.sn or target.distance_to(e.p)<56:
   label(clampf(p.x,54,584),minf(299,p.y+h+2),power(gift(e))+" "+str(price(e))+" "+tr2("右键","RMB"),SUN if s.tide>=price(e) else FADE,1,true)
func rig():
 for j in wake.size():
  var p=wake[j]
  for i in [-1,1]:rect(p.x+i*(12+j)-4,p.y,9-j*.6,1,Color("87cfcc"))
 if chain():
  var a=chain()
  if modded(1) and cd("chain"):arc(chain_pos,73,SEA,.82,.39,aim.angle()-1.23)
  for i in 11:
   var p=ship.lerp(chain_pos,i*.09)
   dot(p,2,INK);dot(p,1,SUN)
  fish(a.id,chain_pos,aim.x<0,2 if a.weight>=1.55 or a.id==15 else 1)
  if a.extra>=0:glyph(a.extra,chain_pos+Vector2(18,-12));arc(chain_pos,17,TINT[a.extra],.81,.65,clock*3)
  bar(chain_pos.x-12,chain_pos.y+13,24,float(a.hp)/a.max,SEA,2)
 if cd("safe") or shield:arc(ship,29,TINT[0],.83)
 boat(ship,aim.x<0)
 var tip=ship+Vector2(aim.x*32,aim.y*21-12)
 var hand=ship+Vector2(aim.sign().x*8,2)
 line(hand,tip,INK,3);line(hand,tip,SUN)
 if snag and cd("rip"):
  line(tip,snag.p,SUN,2);arc(snag.p,25,SUN,1,timer.rip/.34)
 if cd("final"):
  line(tip,enemies[0].p,SUN,3);arc(enemies[0].p,49,SUN,1,final_pull/1.15)
 if f or hook or pull:
  var p=f.p if f else (hook.p if hook else pull.e.p)
  var col=SUN if pull else (BLOOD if f and (f.wear>.1 or f.T>84) else PAPER)
  if f and f.mode=="fly":p=tip.lerp(p,f.t/.26)-Vector2(0,34*sin(PI*f.t/.26))
  line(tip,p,INK,3);line(tip,p,col)
  if f:
   if cd("transfer") and f.extra>=0:
    var at=ship.lerp(p,1.-timer.transfer/.64)
    glyph(f.extra,at);arc(at,12,TINT[f.extra])
   if f.extra>=0 and f.mode=="fight":glyph(f.extra,p+Vector2(22,-13));arc(p,21,TINT[f.extra],.72,.8,clock*5)
   arc(p,12+sin(clock*9)*3,SEA,.4)
   if f.breach:
    if f.id==6:king_sprite(s.level,p,.5)
    elif f.id==7:dot(p,10,PAPER)
    else:fish(f.id,p,p.x>ship.x,2 if f.weight>=1.55 or f.id in [13,15] else 1)
   else:
    rect(p.x-2,p.y-9,5,10,PAPER);rect(p.x-2,p.y-9,5,5,BLOOD)
   if f.mode=="bite":label(p.x-5,p.y-36,"!",SUN,2)
  if hook:
   if modded(9) and draw_count%4==0:arc(p,85,SEA,.67,.67,now*19)
   if modded(2):piece(2,p)
   arc(p,7,INK,1,.79,0);arc(p,6,SUN,1,.79,0);line(p-aim*13,p,PAPER,3)
   if modded(3) and hook.back:arc(p,14,SUN,1,.74,now*38)
   if modded(0) and hook.back:line(ship,p,SEA,5)
   if (s.moon or modded(7)) and hook.back:line(ship,2*ship-p,SEA,2);arc(2*ship-p,6,SEA)
  if pull:arc(ship,32,SUN,1,minf(1,pull.v));arc(ship,33,SUN,1,minf(1,pull.v))
func arena():
 water()
 for e in enemies:enemy(e)
 rig()
 for b in bullets:
  var c=SEA if b.good else BLOOD
  if b.good:
   line(b.p,b.p-b.v.normalized()*19,Color("3eafb7"),3)
   line(b.p,b.p-b.v.normalized()*12,PAPER,1)
  var d=b.v.normalized()
  if b.k==1:
   var tail=b.p-d*22
   var elbow=tail+d*12+d.orthogonal()*4
   for color in [INK,BLOOD,SUN]:
    var w=5 if color==INK else (3 if color==BLOOD else 1)
    line(tail,elbow,color,w);line(elbow,b.p-d*10-d.orthogonal()*3,color,w);line(b.p-d*10-d.orthogonal()*3,b.p,color,w)
   dot(b.p,4,BLOOD);dot(b.p,2,PAPER)
  else:
   draw_colored_polygon(PackedVector2Array([b.p+d*6,b.p-d*8+d.orthogonal()*5,b.p-d*8-d.orthogonal()*5]),c)
   line(b.p-d*5,b.p+d*3,PAPER,2)
 for a in motes:
  var z=1.-a.t/a.life
  if a.k==2:label(a.p.x,a.p.y-21-z*25,a.word,a.color,1,true)
  elif a.k==4:
   for j in [-1,1]:
    var d=a.end.rotated(j*.94)
    line(a.p+d*z*14,a.p+d*(28-z*8),PAPER,2)
  elif a.k==0:
   var x=a.p
   for i in range(1,9):
    var b=a.p.lerp(a.end,i/8.)+Vector2(0,0 if i==8 else sin(i*44+now*48)*7)
    line(x,b,a.color,2);x=b
  else:
   for j in 14:
    var v=Vector2.from_angle(j*TAU/14)
    var q=a.p+v*z*(118 if a.k==3 else 33)
    line(q,q+v*7*(1-z),a.color,2)
 if flash>0:
  var c=Color(BLOOD,flash*1.7)
  rect(0,35,640,6,c);rect(0,311,640,5,c);rect(0,35,5,280,c);rect(635,35,5,280,c)
  line(ship,ship+ship.direction_to(from_hit)*42,BLOOD,3)
