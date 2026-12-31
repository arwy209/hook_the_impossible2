extends "res://slice/combat.gd"
const TRINKETS=preload("res://slice/tackle.png")
const MAW=preload("res://slice/leviathan.png")
const RARE=preload("res://slice/rarities.png")
const DEPTHS=preload("res://slice/depths.png")
const HUNTERS=preload("res://slice/predators.png")
func piece(k,p):
 if k<12:
  sprite(TRINKETS,p,24,24,k);return
 dot(p,11,INK)
 match k:
  12:
   for i in [-1,0,1]:
    line(p+Vector2(0,7),p+Vector2(i*6,-1),SEA,2)
    fin(p+Vector2(i*6,-3),Vector2(i*.45,-1).normalized(),10,4,SEA)
  13:
   dot(p,7,Color("207799"));wheel(p,10);pearl(p,3,SEA)
  14:
   line(p-Vector2(7,-7),p,SUN,3);fin(p+Vector2(3,-3),Vector2(1,-1).normalized(),16,6,SUN)
  15:
   for i in 6:dot(p+Vector2.from_angle(i*TAU/6)*8,2,Color("ff90c2"))
   pearl(p,5,Color("f599c8"))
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
 draw_set_transform(framing+p.round(),0,Vector2.ONE*a)
 rect(-5,-4,10,7,INK);rect(-4,-5,8,7,BLOOD);rect(-3,-6,6,9,BLOOD)
 rect(-3,-3,2,2,INK);rect(1,-3,2,2,INK);rect(-1,0,2,1,INK)
 for i in [-2,0,2]:rect(i,2,1,2,PAPER)
 draw_set_transform(framing)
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
 r=roundf(r)
 var center=ship.round()
 var c=Color(1,1,1,gloom)
 draw_texture_rect(veil,Rect2(center-Vector2.ONE*r,Vector2.ONE*r*2),false,c)
 var dark=Color("04071ae2")*c
 for side in [-1,1]:
  var x=center.x+side*r
  if x>0 and x<640:rect(x if side>0 else 0,0,640-x if side>0 else x,360,dark)
  var y=center.y+side*r
  if y>0 and y<360:rect(center.x-r,y if side>0 else 0,r*2,360-y if side>0 else y,dark)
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
const PILOTS=preload("res://slice/deck.png")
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
 draw_set_transform(framing+Vector2(roundf(x),roundf(y)),0,Vector2.ONE*z)
 if z>1:draw_string(FONT,Vector2(0,12),str(v),HORIZONTAL_ALIGNMENT_LEFT,-1,12,INK)
 draw_string(FONT,Vector2(0,11),str(v),HORIZONTAL_ALIGNMENT_LEFT,-1,12,c)
 draw_set_transform(framing)
func mid(y,v,c=PAPER,z=1):label(320,y,v,c,z,true)
const WATCH=preload("res://slice/crew_watch.png")
const WARES=preload("res://slice/wares.png")
const TAR=Color("111929")
const ENAMEL=Color("1a3645")
const BRASS=Color("be8550")
func cut(x,y,w,h,c):
 rect(x+4,y,w-8,h,c);rect(x+2,y+1,w-4,h-2,c);rect(x+1,y+2,w-2,h-4,c);rect(x,y+4,w,h-8,c)
func plate(x,y,w,h,c=TAR,edge=Color("547081")):
 cut(x,y+2,w,h,Color("080f20"))
 cut(x,y,w,h,INK);cut(x+1,y+1,w-2,h-2,edge);cut(x+2,y+2,w-4,h-4,c)
func panel(x,y,w,h,edge=Color("50758a")):
 cut(x-2,y+3,w+4,h,Color("030b17a9"))
 plate(x,y,w,h,ENAMEL,BRASS)
 cut(x+5,y+5,w-10,h-10,TAR)
 rect(x+11,y+7,w-22,1,edge)
 rect(x+11,y+h-8,w-22,1,Color("37536a"))
 for a in [x+9,x+w-10]:
  for b in [y+8,y+h-9]:
   dot(Vector2(a,b),4,INK);dot(Vector2(a,b),3,BRASS);rect(a-1,b-2,3,1,SUN);rect(a-1,b,3,1,INK)
 for side in [-1,1]:
  var a=x+w*.5+side*94
  for i in 3:
   var px=a+side*9*i
   rect(px-3,y+24,7,1,BRASS);rect(px-1,y+23,3,3,SUN if i==0 else BRASS)
  rect(minf(a+side*25,a+side*64),y+24,39,1,Color("547081"))
func bar(x,y,w,v,c,h=5):
 rect(x-1,y-1,w+2,h+2,INK);rect(x,y,w,h,Color("3d455d"));rect(x,y,w*clampf(v,0,1),h,c)
func sprite(tex,p,w,h,i=0,j=0,flip=false,z=1,mod=Color.WHITE):
 draw_set_transform(framing+p.round(),0,Vector2(-z if flip else z,z))
 draw_texture_rect_region(tex,Rect2(-w*.5,-h*.5,w,h),Rect2(i*w,j*h,w,h),mod)
 draw_set_transform(framing)
func fish(k,p,flip=false,z=1,mod=Color.WHITE):sprite(RARE if k>=10 else SEAFOOD,p,48,32,k-10 if k>=10 else k,int(clock*7)%4,flip,z,mod)
func boat(p,flip,z=1,pilot=-1):sprite(PILOTS,p+Vector2(0,roundf(sin(clock*2.8)*1.3)*z),64,64,[0,0,0,0,1,1,1,1,0,0,0,0,2,3,2,0,0,0,1,1,1,1,0,0][int(clock*8)%24],crew_id() if pilot<0 else pilot,flip,z)
const LAGOON=preload("res://slice/lagoons.png")
const SURF=preload("res://slice/breakers.png")
const BARBS=preload("res://slice/barbs.png")
func surf(p,row,t=0.,color=Color.WHITE):
 sprite(SURF,p,96,48,int(now*8+t)%8,row,false,1,color)
func barb(p,v,row):
 sprite(BARBS,p,32,32,posmod(roundi(v.angle()*8/PI),16),row)
func whirl(at,r):
 dot(at,9,INK)
 for i in 4:
  for j in 34:
   var u=float(j)/34
   var q=at+Vector2.from_angle(i*PI*.5+u*2.7-now*5)*r*(.14+.86*u)*Vector2(1,.57)
   rect(q.x,q.y,4-u*2,3-u*2,SEA if j%7<2 else (Color("2d99ac") if j>11 else PAPER))
var framing=Vector2.ZERO
# Hollow crescent, with a rippled reflection while still in the water.
func lunar_disc(at,r,ripple=false):
 for k in 5:dot(at,r+4+6*k,Color("ffce6f0d"))
 for y in range(-r,r+1):
  var outer=sqrt(maxf(0.,r*r-y*y))
  var inner=sqrt(maxf(0.,.79*r*r-(y+r*.36)*(y+r*.36)))
  var left=maxf(-outer,inner-r*.38) if inner>0 else -outer
  if left>=outer:continue
  var drift_x=sin(y*.8+now*3)*3 if ripple else 0.
  var c=PAPER if y<r*.6 else SUN
  rect(at.x+left+drift_x,at.y+y,outer-left+1,1,Color(c,.52 if ripple and y%4==0 else 1.))
 for j in 7:
  var v=Vector2.from_angle(now*.63+j*2.4)
  dot(at+v*(r+4+j%3*4),1 if j%2 else 1.6,SUN if j%2 else PAPER)
func water():
 var night=s.node>=4
 rect(-6,-6,652,372,INK)
 sprite(LAGOON,Vector2(320,176),640,280,0,s.level,layout_id%2==1)
 for i in 48:
  var y=46+(i*173)%266
  var x=fposmod(i*88.32+sin(i*28)*87+now*(3 if i%3 else -2),692)-25
  surf(Vector2(x,y),2,i*3,Color(1,1,1,.08+.14*(1.+sin(i*2+now*1.3))))
 if night:rect(0,36,640,280,Color("060d304f"))
 if s.node==7 and pools and not enemies:
  var eye0=pools[0]
  if not f:skull(eye0-Vector2(0,59),true)
  for i in 8:
   var radius=22+i*6+sin(now*1.6+i)*3
   arc(eye0,radius,Color("86b2b766") if i%2 else Color("071933af"),.5,.65,now*.83+i*.52)
  king_sprite(s.level,eye0+Vector2(0,5),1,Color("1b293e88"))
 if night and not s.moon:
  for j in 14:
   var x=(401 if s.node==5 else 509)+sin(j*3+now*.7)*(8+j)
   surf(Vector2(x,46+j*20),3,3*j,Color(1,1,1,.55-.024*j))
 var shore_tint=[Color("f4f4ea"),Color("bbd2f6"),Color("caffc9"),Color("cfadff"),Color("ff979a"),Color("888cd9")][s.level]
 for i in 4:
  var p=Vector2([18,138,492,617][i],[40,31,33,45][i]+sin(s.node*3+i*37)*6)
  sprite(BANK,p,128,80,0 if i%2 else [0,0,1,3,2,3,1,3][s.node%8],0,i==3,1,shore_tint)
 for i in 3:
  var p=Vector2([8,330,610][i],335+cos(i*33+s.node)*12)
  sprite(BANK,p,128,80,[0,1,4,0,4,3,1,3][s.node%8] if i!=1 else 0,0,false,1,shore_tint)
 for i in 16:
  var p=Vector2(7 if i%2 else 632,69+i*15)
  if i%4==0 or i%4==3:sprite(ROCK,p,40,48,i%3,0,false,1,shore_tint)
 for a in shoals:
  for j in 3:
   arc(a,15+j*4,Color("79dec078"),.54,.75,j+.34*now)
  for j in 9:
   var kelp=a+Vector2(j*4-16,sin(j*5)*5)
   for t in 12:
    var leaf=kelp+Vector2(sin(t*.21+now+j)*t*.44,-t)
    rect(leaf.x,leaf.y,3 if t<9 else 2,2,Color("296b71") if j%2 else Color("53ba97"))
 for j in rocks.size():
  var a=rocks[j]
  for depth in 4:
   var shadow=a+Vector2(3+depth*2,8+depth)
   rect(shadow.x-16+depth,shadow.y,32-depth*2,5,Color("07132954"))
  surf(a+Vector2(0,10),1,j*3,Color(1,1,1,.65))
  sprite(ROCK,a,40,48,(s.node+j)%4,0,false,1,shore_tint)
 if s.node in [2,4] and not room().taken:
  var p=Vector2(393,178+sin(clock*2)*2)
  sprite(BANK,p,128,80,1 if s.node==2 else 2)
  label(p.x+39,p.y-7,"E",SUN)
 for i in pools.size():
  if f and i==f.i:continue
  var p=pools[i]
  if s.node==12 and room().list[i]==7:
   whirl(p,53);continue
  surf(p,0,i*3)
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
  if s.node==5 and not s.moon and (not f or not f.breach):lunar_disc(p,21,true)
 if gloom>0:nightfall()
 elif night:
  for i in 6:
   var light=ship+Vector2(19 if aim.x>=0 else -19,0)
   dot(light,42-i*6,Color("ffcc7208"))
 for patch in reef_traps:
  var r=32 if patch.age>.45 else 32*patch.age/.45
  hazard(patch.p,r,patch.age/.45)
  for j in 3:
   var a=Vector2.from_angle(now*2+j*TAU/3)
   bolt(patch.p,patch.p+a*r,SUN if patch.age>.45 else BLOOD,2)
 if not enemies and not f:
  for n in exits():
   var p=gate(n)
   var d=grid(n)-grid(s.node)
   var near=ship.distance_to(p)<85
   var tone=Color(PAPER if near else SEA,.92 if near else .55)
   if n==7:skull(p,true)
   else:
    for side in [-1,1]:
     var q=p+d.orthogonal()*side*12
     dot(q,3,INK);rect(q.x-1,q.y-3,3,4,tone);rect(q.x-1,q.y-4,2,1,PAPER)
     line(q+Vector2(-3,4),q+Vector2(3,4),tone)
    if near:
     for side in [-1,1]:line(p+d*4,p-d*2+d.orthogonal()*side*5,tone,2)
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
func cable(a,b,c,sag):
 var count=clampi(int(a.distance_to(b)/7),4,36)
 for pass_id in 2:
  var left=a
  for j in range(1,count+1):
   var u=float(j)/count
   var q=a.lerp(b,u)+Vector2(0,4*u*(1-u)*sag)
   line(left,q,INK if pass_id==0 else c,3 if pass_id==0 else 1)
   left=q
func bolt(a,b,c,seed_id=0):
 var count=clampi(int(a.distance_to(b)/10),3,24)
 var axis=a.direction_to(b).orthogonal()
 var phase=floor(now*15)+seed_id+floor(a.x*.09)
 var points=[a]
 for i in range(1,count):
  points.append(a.lerp(b,float(i)/count)+axis*(sin(i*39.13+phase)*5+cos(i*9.047+phase*.6)*4+sin(i*.66+phase)*4))
 points.append(b)
 for i in range(1,count+1):
  var q=points[i]
  var last=points[i-1]
  line(last,q,Color(c,.35),5)
  line(last,q,c,3)
  line(last,q,PAPER)
  if i%4==2:
   var fork=q+axis*sin(phase+i)*17+(b-a).normalized()*5
   line(q,fork,c);line(fork,fork+axis*4+(b-a).normalized()*6,c)
# Taper from the base of a fin to the point. No projected trajectory.
func fin(p,d,length,w,c):
 var a=d.orthogonal()*w
 var base=p-d*length*.62
 var tip=p+d*length*.54
 draw_colored_polygon(PackedVector2Array([tip,base+a,base+d*length*.25,base-a]),c)
 draw_colored_polygon(PackedVector2Array([tip,base+a,base+d*length*.25]),PAPER)
func pearl(p,r,c):
 dot(p,r+1,INK);dot(p,r,c);dot(p+Vector2(-.24,-.29)*r,r*.51,PAPER)
func crest(p,r,angle,span,width,c):
 for j in 24:
  var u=j/23.
  var d=Vector2.from_angle(angle+span*(u-.5))
  var k=sin(u*PI)*width
  dot(p+d*(r-k*.4),maxf(.7,k*.6),c)
  if k>1.7:dot(p+d*r,1,PAPER)
func lance(p,d):
 var w=d.orthogonal()
 line(p-d*21,p,INK,7);line(p-d*21,p,SUN,4)
 for side in [-1,1]:
  var a=p-d*10+w*side*7
  draw_colored_polygon(PackedVector2Array([p+d*16,p-d*3+w*side*7,a,p-d*3]),SUN)
  dot(a,2,PAPER)
 fin(p+d*4,d,27,5,Color("ef7349"))
 pearl(p-d*13,4,SEA)
func wheel(p,r):
 for i in 3:crest(p,r,(clock if r<11 else now)*18+i*TAU/3,1.8,r*.21,SEA)
func hazard(q,r,t):
 dot(q,r,Color(BLOOD,.12+.16*t))
 crest(q,r,now*2,3.35,3,BLOOD)
 crest(q,r,now*2+PI,3.35,3,BLOOD)
 if t<.95:arc(q,r*(1.-t),SUN,.95)
func enemy(e):
 var p=e.p+Vector2(0,sin(now*5+e.sn)*2)
 if e.hurt>0:p+=ship.direction_to(e.p)*4*sin(e.hurt/.115*PI)
 var king=e.id==6
 var h=48 if king else 19
 var tele=e.mode=="tell"
 var go=e.mode=="strike"
 var amount=clampf(1.-e.t/e.dur,0,1)
 var tint=Color(8.,8.,8.) if e.hurt>0 else Color.WHITE
 var dest=e.aim
 var d=p.direction_to(dest)
 if king and e.has("sink"):
  var at=e.sink
  var t=clampf(1.-timer.surge_mark/.92,0,1)
  hazard(at,35,t)
  surf(at,1,0,Color(1,.45,.45,.9))
  if t>.7:sprite(SURF,at,96,48,mini(7,int(t*7)),4)
 if king and cd("deflect"):arc(p,42,Color("c4e6f9"),.86,.42,p.direction_to(ship).angle()-1.32)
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
    dot(at,3.5*(1-u),TINT[NATIVE[s.level]])
    dot(at,1,PAPER)
 if tele or go:
  if e.act==12:
   hazard(dest,32,amount)
   for i in 6:dot(dest+Vector2.from_angle(i*TAU/6+now)*32,2,BLOOD)
  elif tele and e.act in [3,5,14]:
   p-=d*(amount*6)
   surf(p-d*16,4,int(amount*5))
   crest(p,h+4,d.angle()+(.55 if e.act==14 else 0.),2.35,3+amount*5,BLOOD)
  elif tele and e.act in [9,13]:
   if e.act==9:
    for j in 3:crest(p,h+6,now*4+j*TAU/3,1.95,3+amount*4,BLOOD)
   else:
    for side in [-1,1]:
     crest(p+d.orthogonal()*side*36,21,d.angle(),2.8,3+amount*4,BLOOD)
  elif e.act==10:
   for i in [-1,0,1]:
    var at=clamp_sea(e.aim+Vector2(i*104,0))
    hazard(at,29,amount)
    if tele:pearl(at-Vector2(0,48-amount*44),3+amount*4,SUN)
  elif e.act==11:
   for i in [-1,1]:
    if tele:
     for x in range(0,672,48):surf(Vector2(x,dest.y+43*i),1,x%7,Color(1,.36,.33,.84))
  elif e.act==8:
   var reach=71 if tele else 42
   for side in [-1,1]:
    var x=dest.x+side*reach
    for j in 12:
     if j%2==0:surf(Vector2(x,48+j*22),1,j,Color(1,.42,.39,.8))
     if j%3==0:sprite(CLAW,Vector2(x,69+j*22),64,48,int(tele),0,side>0)
  elif e.act==2:
   var r=38 if king else 23
   hazard(dest,r,amount)
   for i in [-1,1]:
    var a=dest+Vector2(i*(r+8-amount*7),0)
    crest(a,7,PI if i<0 else 0.,2.7,4,BLOOD)
    if not king:sprite(CLAW,dest+Vector2(i*(12 if go else 31),0),64,48,int(tele),0,i>0,.5)
  elif tele and e.act in [1,4]:
   p-=d*amount*4
   crest(p,h+6,d.angle(),1.3 if not king else 2.4,3+amount*5,BLOOD)
   pearl(p+d*(h+4),3+amount*6,BLOOD)
  if go and e.act in [3,5,14]:surf(p,4,int(amount*6))
  if tele and e.hurt<=0:tint=Color.WHITE.lerp(Color(1.6,.56,.5),amount*amount)
 if gloom>0 and not tele and not go and e.mode!="rest" and e.hurt<=0:
  tint=Color.WHITE.lerp(Color("54617a"),gloom*smoothstep(83.,217.,ship.distance_to(p)))
 if king and s.level>0:
  king_sprite(s.level,p,1,tint)
 elif king:
  for side in [-1,1]:
   var arm=p+Vector2(side*(58+sin(now*3)*5),29)
   if e.act==2 and (tele or go):arm=arm.lerp(dest+Vector2(side*(24 if go else 53),0),1. if go else amount*.87)
   var steps=ceili(p.distance_to(arm)/17.)+1
   for j in steps:
    var u=float(j)/steps
    barb(p.lerp(arm,u)+Vector2(0,sin(u*PI)*14),arm-p+Vector2(0,44*cos(u*PI)),4)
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
  arc(p,26,TINT[e.extra],.8,.87,now*3)
  if e.extra==1:
   var q=p+Vector2(-26,-13)
   line(q+Vector2(4,-8),q-Vector2(3,0),SUN,3);line(q-Vector2(3,0),q+Vector2(3,0),SUN,3);line(q+Vector2(3,0),q+Vector2(-3,9),SUN,3)
 if right and aimed==e.sn:
  arc(p,h+8,SUN);cable(ship,p,SUN,6)
 if not f and e.mode=="rest" and available(e) and not cd("final"):
  arc(p,h+5,SUN,1,minf(1.,e.t/1.68))
  glyph(gift(e),p+Vector2(0,-h-9))
  if aimed==e.sn or target.distance_to(e.p)<56:
   label(clampf(p.x,54,584),minf(299,p.y+h+2),tr2("右键","RMB")+"  "+str(price(e)),SUN if s.tide>=price(e) else FADE,1,true)
func rig():
 for j in wake.size():
  var p=wake[j]
  if j%3==0:surf(p,1,j,Color(1,1,1,.4-j*.032))
 surf(ship+Vector2(0,12),1,3,Color(1,1,1,.6))
 if chain():
  var a=chain()
  if modded(1) and cd("chain"):arc(chain_pos,73,SEA,.82,.39,aim.angle()-1.23)
  for i in 11:
   var p=ship.lerp(chain_pos,i*.09)
   dot(p,2,INK);dot(p,1,SUN)
  fish(a.id,chain_pos,aim.x<0,2 if a.weight>=1.55 or a.id==15 else 1)
  if a.get("genes",[]).size()>1:glyph(int(a.genes[1]),chain_pos+Vector2(-18,-12))
  if a.extra>=0:glyph(a.extra,chain_pos+Vector2(18,-12));arc(chain_pos,17,TINT[a.extra],.81,.65,clock*3)
  bar(chain_pos.x-12,chain_pos.y+13,24,float(a.hp)/a.max,SEA,2)
 if cd("safe") or shield:arc(ship,29,TINT[0],.83)
 for i in 5:
  dot(ship+Vector2(0,3),40-i*7,Color("77e7d50b"))
 boat(ship,aim.x<0)
 if cd("moon_lift"):
  var u=1.-timer.moon_lift/1.1
  var moon_at=ship+Vector2(23*(1-u),-19-52*sin(PI*u))
  lunar_disc(moon_at,maxi(2,roundi(20*(1-u*u))))
  crest(ship,20+u*55,PI*u,4.7,4*(1-u),SUN)
 var side=1 if aim.x<0 else -1
 # Gear alters the stern silhouette. Keep the bow clear for the hook.
 if modded(0) or modded(1) or modded(6):
  var mast=ship+Vector2(side*23,-3)
  rect(mast.x-1,mast.y-22,3,26,INK);rect(mast.x,mast.y-21,1,25,SUN)
  for j in 12:
   var span=roundi((12-j)*.9)
   rect(mast.x+min(0,side*span),mast.y-21+j,span+1,1,SEA if modded(0) else BLOOD)
  if modded(6):glyph(1,mast-Vector2(0,21))
 if modded(3) or modded(8):
  for i in 4:
   var a=ship+Vector2(-side*(12+i*4),10-i)
   for j in 4:rect(a.x-1,a.y+j,4-j,1,PAPER if i%2 else SUN)
 if s.skills:
  for i in s.skills.size():
   var a=ship+Vector2(-12+6*i,11)
   rect(a.x-2,a.y-2,5,5,INK);rect(a.x-1,a.y-1,3,3,TINT[int(s.skills[i])])
 var sweep=(sin(PI*timer.castlock/.26)*.56 if cd("castlock") else 0.)
 var swing=aim.rotated(sweep*side)
 var tip=ship+Vector2(swing.x*34,swing.y*23-12)
 var hand=ship+Vector2(aim.sign().x*8,2)
 var bend=hand.lerp(tip,.53)+Vector2(0,-sweep*12)
 line(hand,bend,INK,3);line(bend,tip,INK,3);line(hand,bend,SUN);line(bend,tip,PAPER)
 if snag and cd("rip"):
  cable(tip,snag.p,SUN,3);arc(snag.p,25,SUN,1,timer.rip/.34)
 if cd("final"):
  cable(tip,enemies[0].p,SUN,5);arc(enemies[0].p,49,SUN,1,final_pull/1.15)
 if f or hook or pull:
  var p=f.p if f else (hook.p if hook else pull.e.p)
  var col=SUN if pull else (BLOOD if f and (f.wear>.1 or f.T>84) else PAPER)
  if f and f.mode=="fly":p=tip.lerp(p,f.t/.26)-Vector2(0,34*sin(PI*f.t/.26))
  cable(tip,p,col,(1.-f.T*.01)*24 if f else (4 if pull else (13 if hook.back else 6)))
  if f:
   if cd("transfer") and f.extra>=0:
    var at=ship.lerp(p,1.-timer.transfer/1.05)
    glyph(f.extra,at);arc(at,12,TINT[f.extra])
   if f.genes.size()>1 and f.mode=="fight":glyph(int(f.genes[1]),p+Vector2(22,6))
   if f.extra>=0 and f.mode=="fight":glyph(f.extra,p+Vector2(22,-13));arc(p,21,TINT[f.extra],.72,.8,clock*5)
   surf(p,1,0,Color(1,1,1,.65))
   if f.breach and f.prog<62:surf(p,4,int((f.prog-44)*.3))
   if f.breach:
    if f.id==6:king_sprite(s.level,p,.5)
    elif f.id==7 and s.node==12:whirl(p,33)
    elif f.id==7:lunar_disc(p-Vector2(0,15),19)
    else:fish(f.id,p,p.x>ship.x,2 if f.weight>=1.55 or f.id in [13,15] else 1)
   else:
    rect(p.x-2,p.y-9,5,10,PAPER);rect(p.x-2,p.y-9,5,5,BLOOD)
   if f.mode=="bite":label(p.x-5,p.y-36,"!",SUN,2)
  if hook:
   if s.get("vortex",false) or (modded(9) and draw_count%4==0):whirl(p,55)
   if modded(2):piece(2,p)
   if hook.back and 1 in s.skills and 2 in s.skills:bolt(ship,p,TINT[1])
   if modded(3):
    for tooth in 5:
     var at=p+Vector2.from_angle(now*19+TAU*tooth/5)*8
     rect(at.x-1,at.y-1,3,3,SUN)
   var dir=p.direction_to(ship) if hook.back else hook.dir
   for i in hook_tail.size():
    var at=hook_tail[i]+dir.orthogonal()*sin(i*.76)*3
    dot(at,4-i*.65,Color(SEA if hook.back else SUN,.68-i*.13))
   if modded(13):wheel(p,34 if hook.back else 12)
   if modded(14):lance(p,dir)
   elif modded(15):pearl(p,9,Color("ff92bc"))
   else:barb(p,dir,3)
   if modded(3) and hook.back:arc(p,14,SUN,1,.74,now*38)
   if modded(0) and hook.back:cable(ship,p,SEA,13);cable(ship,p,SEA,-13)
   if (s.moon or modded(7)) and hook.back:cable(ship,2*ship-p,SEA,-13);barb(2*ship-p,-hook.dir,3)
  if pull:arc(ship,32,SUN,1,minf(1,pull.v));arc(ship,33,SUN,1,minf(1,pull.v))
func arena():
 water()
 for e in enemies:enemy(e)
 rig()
 for b in bullets:
  var d=b.v.normalized()
  if b.has("pearl"):pearl(b.p,4,Color("ff92bc"))
  elif b.good:fin(b.p,d,16,5,SEA)
  else:
   for j in 6:dot(b.p-d*j*1.7,5-j*.63,Color("9c2848"))
   if b.k==1:
     var tail=b.p-d*14
     if b.p.distance_to(tail)>1:bolt(b.p,tail,SUN)
     pearl(b.p,5,BLOOD)
   else:
    barb(b.p,d,1)
    dot(b.p,2,Color("ffdd9b"))
 for a in motes:
  var z=1.-a.t/a.life
  if a.k==2:
   var scale_px=2 if a.get("damage",0)>=10 and z<.55 else 1
   var pos=Vector2(clampf(a.p.x,30,610),maxf(47,a.p.y-23-sqrt(z)*29))
   label(pos.x+1,pos.y+2,a.word,INK,scale_px,true);label(pos.x,pos.y,a.word,a.color,scale_px,true)
  elif a.k in [5,6]:
   var heavy=a.k==6
   var dist=(48 if heavy else 27)*sqrt(z)
   if z<.18:dot(a.p,(9 if heavy else 5)*(1-z*4),PAPER)
   if z<.68:
    for j in 2:crest(a.p,dist,j*PI+z,2.35,4-z*4,Color(a.color,.85-z))
   for j in (15 if heavy else 8):
    var dir=a.end.rotated(j*2.4)
    var point=a.p+dir*dist*(.62+(j%4)*.22)+Vector2(0,z*z*15)
    var c=Color([PAPER,a.color,SUN][j%3],1.-z)
    dot(point,(4 if heavy else 3)*(1-z),c)
    if z<.6:dot(point-Vector2(1,1),1,PAPER)

  elif a.k==4:
   for j in [-1,1]:
    var d=a.end.rotated(j*.94)
    for i in 12:
     var point=a.p+d*(6+z*9+i*1.6)+d.orthogonal()*(i*i*.035)
     var width=4-int(i/3)
     rect(point.x-width*.5,point.y-width*.5,width,width,PAPER if i<7 else SUN)
   if z<.4:dot(a.p,5-z*9,PAPER)
  elif a.k==0:
   bolt(a.p,a.end,a.color)
  else:
   if a.k==1 and a.color==Color("fff7da"):sprite(SURF,a.p,96,48,mini(7,int(z*8)),4)
   for j in 14:
    var v=Vector2.from_angle(j*TAU/14)
    var q=a.p+v*z*(118 if a.k==3 else 33)
    dot(q,1+(1-z)*2,a.color)
    if j%3==0:rect(q.x-1,q.y-2,2,2,PAPER)
 if flash>0:
  var c=Color(BLOOD,flash*1.7)
  rect(0,35,640,6,c);rect(0,311,640,5,c);rect(0,35,5,280,c);rect(635,35,5,280,c)
  barb(ship+ship.direction_to(from_hit)*35,ship.direction_to(from_hit),1)
