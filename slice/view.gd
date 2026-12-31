extends "res://slice/paint.gd"
func chart_pos(n,big):
 return (Vector2(167,100)+grid(n)*Vector2(54,33)) if big else Vector2(560,8)+grid(n)*Vector2(10,5)
func atlas_chart():
 cut(49,82,542,171,Color("152f40"))
 for j in 5:
  for i in 7:
   var x=167+i*54;var y=100+j*33
   rect(x-2,y,5,1,Color("295062"));rect(x,y-2,1,5,Color("295062"))
 for j in 18:
  var px=70+(j*157)%488
  var py=90+(j*77)%150
  for t in 2:
   rect(px+t*6,py,4,1,Color("285165"))
   rect(px+t*6+4,py+1,2,1,Color("285165"))
 var c=Vector2(551,123)
 arc(c,22,Color("557480"));arc(c,17,Color("35586b"))
 for i in 4:
  var d=Vector2.UP.rotated(i*PI*.5)
  for u in 15:
   var at=c+d*(u+3)
   line(at-d.orthogonal()*int((15-u)*.25),at+d.orthogonal()*int((15-u)*.25),SUN if i==0 else FADE)
 dot(c,3,BRASS);label(551,88,"N",PAPER,1,true)
 for j in 2:
  var p=Vector2(69,208+j*22)
  if not j:skull(p)
  else:dot(p,3,SUN)
  label(103,p.y-7,tr2("海主","Boss") if not j else tr2("遗留物","Loot"),FADE)
 chart(true)
func chart(big):
 for n in s.rooms.size():
  var here=s.rooms[str(n)]
  var p=chart_pos(n,big)
  if not here.seen and n!=7 and n not in exits():continue
  if here.seen:
   for j in s.rooms.size():
    if grid(n).distance_to(grid(j))==1 and (s.rooms[str(j)].seen or j in exits()):line(p,chart_pos(j,big),Color("53748a"),2 if big else 1)
 for n in s.rooms.size():
  var p=chart_pos(n,big)
  var here=s.rooms[str(n)]
  if not here.seen and n!=7 and n not in exits():continue
  var r=11 if big else 2
  if big:
   var rim=Color("89c6bd") if here.seen else Color("506979")
   dot(p,13,TAR);arc(p,12,rim);dot(p,10,Color("285964") if here.seen else Color("16283a"))
   if n==12 and here.seen and 7 in here.list:whirl(p,10)
  else:rect(p.x-r,p.y-r,2*r+1,2*r+1,Color("517888") if here.seen else Color("30415a"))
  if n==7:skull(p,big)
  elif not here.seen and big:label(p.x,p.y-7,"?",FADE,1,true)
  elif here.seen and big and n in [2,4,5]:landmark(n,p)
  if marked(n):
   var at=p+Vector2(9,-7) if big else p+Vector2(3,-1)
   dot(at,4 if big else 2,SUN)
  if s.node==n:
   if big:
    arc(p,15,SEA);boat(p-Vector2(0,5),false,.5)
   elif n==7:arc(p,5,SEA)
   else:rect(p.x-3,p.y-2,5,5,SEA)
const NUMERAL=["7555557","2622227","7117447","7117117","5557111","7447117","7447557","7111222","7557557","7557117"]
func digits(x,y,value,c,z=2):
 for ch in str(value):
  var rows=NUMERAL[int(ch)]
  for i in 7:
   for j in 3:
    if int(rows[i]) & (4>>j):rect(x+j*z,y+i*z,z,z,c)
  x+=z*4
func keycap(x,y,k):
 rect(x-1,y+1,17,15,Color("846440"));rect(x,y,15,14,Color("ffdda0"))
 label(x+8,y,k,INK,1,true)
func slots():
 for i in 3:
  var x=7+i*58
  var c=SUN if pick==i+1 else (SEA if s.chain==i else FADE)
  plate(x,319,54,36,ENAMEL if i<s.bag.size() else TAR,c if i<s.bag.size() else Color("415367"))
  if i>=s.bag.size():
   sprite(WARES,Vector2(x+27,337),32,32,2,0,false,.5,Color(.45,.63,.75,.53))
  if i<s.bag.size():
   var a=s.bag[i]
   fish(a.id,Vector2(x+26,336))
   bar(x+6,350,42,float(a.hp)/a.max,c,3)
   if a.extra>=0:glyph(a.extra,Vector2(x+45,342))
   if s.chain==i or pick==i+1:label(x+39,320,tr2("饵","B") if pick==i+1 else tr2("链","C"),c)
   if pending_swap==i:arc(Vector2(x+26,336),14,SUN)
   for j in a.gen:rect(x+3,345-4*j,4,2,SUN)
  digits(x+4,324,i+1,c,1)
func mousecap(x,right_button):
 rect(x,329,15,16,FADE);rect(x+2,327,11,20,FADE);rect(x+1,330,13,14,INK)
 rect(x+2,328,11,17,INK);rect(x+8 if right_button else x+2,329,5,7,SUN)
func hud2():
 slots()
 var rows=s.mods.size()>8
 if s.mods:plate(621-24*(mini(8,s.mods.size())-1)-14,318,29+24*(mini(8,s.mods.size())-1),39)
 plate(186,322,245,30)
 var hint=""
 if enemies:
  hint=tr2("松手猛拉","Yank") if snag and cd("rip") else (tr2("锁定","Locked") if right else "")
 elif near_gate()>=0 and (nearest_prize()<0 or ship.distance_to(gate(near_gate()))<=ship.distance_to(prize(nearest_prize()))):hint=tr2("E  穿过","E  Sail")
 elif nearest_prize()>=0:hint="E   "+mod_title(s.offers[nearest_prize()])
 elif room().stash and not room().taken:hint=tr2("E  拾取","E  Collect")
 elif s.node==2 and not room().taken:hint=tr2("E  打捞","E  Salvage")
 elif s.node==4:hint=tr2("E  交易","E  Trade")
 elif near_gate()>=0:hint=tr2("E  穿过","E  Sail")
 elif s.node==7:hint=tr2("海主  ·  抛竿挑战","Boss · cast to challenge")
 elif blood:hint=tr2("血饵 III     咬钩 −2      B 取消","Blood III     -2 on bite     B cancel")
 elif pools:hint=tr2("按住左键钓鱼     F 换饵     B 血饵 −2","Hold LMB    F bait    B blood -2")
 else:hint=tr2("WASD 航行    Tab 海图","WASD sail    Tab chart")
 if enemies and not hint:
  for i in 3:
   var x=207+i*75
   var ready=not cd("castlock") if i==0 else (s.tide>0 if i==1 else not cd("dash"))
   var tone=SEA if ready else FADE
   if pad:keycap(x,330,["A","RB","B"][i])
   elif i<2:mousecap(x,i==1)
   else:
    rect(x-3,331,22,12,FADE);rect(x-2,332,20,9,INK);rect(x+1,338,14,1,PAPER)
   if i==0:barb(Vector2(x+35,337),Vector2.RIGHT,3)
   elif i==1:
    arc(Vector2(x+35,337),7,tone)
    dot(Vector2(x+35,337),3,SUN if ready else FADE)
   else:
    for j in 2:
     var tip=Vector2(x+36+j*6,337)
     for side in [-1,1]:line(tip,tip+Vector2(-5,side*5),tone,2)
 elif not pad and pools and not enemies and hint.begins_with(tr2("按住","Hold")):
  label(195,330,tr2("按住左键钓鱼","Hold to fish"),PAPER);keycap(288,330,"F");label(309,330,tr2("换饵","Bait"));keycap(357,330,"B");label(378,330,tr2("血饵 −2","Blood -2"),Color("ff9585"))
 else:label(193,329,hint,PAPER)
 for i in s.mods.size():
  var pos=Vector2(621-(i%8)*24,(328+int(i/8)*18) if rows else 338)
  var key="lit"+str(s.mods[i])
  if cd(key):
   pos.y-=roundf(4*sin(PI*timer[key]/.27))
   dot(pos,13,SUN)
  piece(s.mods[i],pos)
func hud():
 for y in [0,316]:
  rect(0,y,640,36 if y==0 else 44,Color("0d2332"))
  for j in (2 if y==0 else 3):
   rect(0,y+j*15,640,1,Color("1c3b4b"))
   for i in 12:
    var px=(i*163+j*76)%640
    rect(px,y+4+j*15,8+i%6*4,1,Color("183444"))
    rect(px+26,y+8+j*15,8+i%3*3,1,Color("091e30"))
 rect(0,34,640,2,Color("385865"));rect(0,316,640,2,Color("385865"))
 plate(12,2,130,31)
 dot(Vector2(22,18),18,INK);dot(Vector2(22,18),16,BRASS);dot(Vector2(22,18),15,ENAMEL)
 sprite(WATCH,Vector2(22,18),32,32,int(s.hp<=3),crew_id())
 for i in 9:
  var x=43+i*10
  var c=(BLOOD if s.hp<4 else Color("fa7059")) if i<s.hp else Color("493849")
  rect(x+1,8,3,1,c);rect(x+5,8,3,1,c);rect(x,9,9,4,c)
  for j in 4:rect(x+1+j,13+j,7-j*2,1,c)
  if i<s.hp:rect(x+1,9,2,2,Color("ffe2b7"));rect(x+3,14,3,1,Color("cc4844"))
 for i in 3:
  var x=43+i*30
  cut(x,20,28,8,Color("284854"))
  if i<s.tide:
   cut(x,20,28,8,Color("2d9d9c"));rect(x+2,21,24,4,SEA);rect(x+4,21,12,1,PAPER)
 plate(145,4,49,26)
 dot(Vector2(158,17),7,BRASS);dot(Vector2(158,16),6,SUN);rect(157,13,2,7,BRASS);digits(169,10,s.gold,SUN)
 plate(198,2,130,31,TAR,BLOOD if blood else (SUN if pick else Color("547081")))
 if pick>0:fish(s.bag[pick-1].id,Vector2(222,17))
 elif blood:
  for i in 8:rect(222-i*.5,9+i,i+1,1,BLOOD)
  dot(Vector2(222,19),5,BLOOD);rect(219,18,2,3,PAPER)
 else:sprite(WARES,Vector2(220,17),32,32,7 if s.bait else 2)
 label(245,10,bait_name(),Color("ff9981") if blood else PAPER)
 plate(332,2,80,30,ENAMEL,BRASS)
 digits(338,8,s.level+1,SUN)
 label(377,9,sea_name(),PAPER,1,true)
 var badges=s.skills.size()+int(s.moon)+int(s.get("vortex",false))
 if badges:
  var x0=533-18*(badges-1)
  plate(x0-11,3,22+18*(badges-1),28)
  if s.moon:
   dot(Vector2(x0,17),6,SEA);dot(Vector2(x0+3,15),5,TAR);x0+=18
  if s.get("vortex",false):
   whirl(Vector2(x0,18),7);x0+=18
  for i in s.skills.size():glyph(s.skills[i],Vector2(x0+i*18,17))
 plate(548,0,86,36,TAR,BRASS)
 chart(false)
 if f or pull or cd("intro"):plate(4,317,632,40)
 if boss_mode:
  for e in enemies:
   if e.id==6:
    cut(59,38,522,20,TAR)
    bar(190,45,260,float(e.hp)/e.max,BLOOD,6);label(119,41,king(s.level),SUN,1,true)
    var opening=e.mode=="rest"
    label(460,41,tr2("逆潮","Undertow · move") if e.has("sink") else tr2("破绽","Open · hit") if opening else (tr2("硬甲","Guard · dodge") if e.mode in ["tell","strike"] else ""),BLOOD if e.has("sink") else SEA if opening else SUN)
 if f:
  if f.mode=="fight":
   var hint=tr2("收线","Reel") if held else tr2("按住左键","Hold")
   if f.kind==2 and not f.locked:
    var vertical=prompt_axis.y!=0
    var keys=["S","W"] if vertical else ["A","D"]
    for i in [-1,1]:
     var d=prompt_axis*i
     var at=(ship+d*(42+sin(clock*12)*2)).clamp(Vector2(14,48),Vector2(626,301))
     dot(at,10,INK);arc(at,10,SUN);label(at.x,at.y-6,keys[0 if i<0 else 1],SUN,1,true)
    hint=tr2("W 或 S" if vertical else "A 或 D","W or S" if vertical else "A or D")
    bar(77,332,58,absf(f.side)/19,SUN)
   elif f.kind==0 or f.T>75:hint=tr2("松开！泄力","Release!")
   elif f.kind==3:hint=tr2("即将外冲","Brace for surge")
   if f.T<18 and f.kind!=2:hint=tr2("快收线！","Reel now!")
   if f.wear>.08:hint=tr2("绕开礁石！","Clear reef!")
   label(13,328,hint,BLOOD if f.T>80 or f.wear>.08 else SUN)
   label(173,320,tr2("张力","Strain"))
   bar(210,324,199,f.T*.01,SEA if f.T<83 else BLOOD,6)
   for i in [.12,.86]:rect(210+199*i,322,2,10,PAPER)
   label(173,339,tr2("上船","Land"));bar(210,342,199,f.prog*.01,SUN)
   label(429,329,tr2("X 放线" if f.breach and f.id>=2 and f.id!=7 else "X 弃钩","X Cut line")+"   "+tr2("空格 闪避","Space dash"))
  else:mid(327,tr2("咬钩 · 按住","Bite · hold") if f.mode=="bite" else tr2("等浮漂沉下去…","Wait for the dip..."),SUN)
 elif cd("intro"):
  mid(328,tr2("空格 跳过","Space skip"),FADE)
 elif pull:
  mid(321,tr2("右键 · 反拉","Hold RMB · back away to speed up"),SUN)
  bar(215,342,210,pull.v,SUN,6)
 else:hud2()
 if cd("dash"):bar(ship.x-14,ship.y+22,28,1.-timer.dash/1.04,SEA,2)
 if pad and not cd("intro"):
  if not f and not enemies:
   rect(0,317,640,43,INK)
   mid(320,tr2("A 抛竿或收线   X 换饵   Y 鱼舱   R3 互动","A fish    X bait    Y hold    R3 interact"),SUN)
   mid(338,tr2("左摇杆行船   右摇杆瞄准   Back 航图","Left move    Right aim    Back chart"))

 if cd("final"):
  rect(0,316,640,44,INK)
  mid(320,tr2("按住收服  /  松开放归","Hold to land the Lord for your tank · wait to release"),SUN)
  bar(212,342,216,final_pull/1.15,SEA)
 elif cd("intro") and half:
  mid(70,tr2("怒潮  ·  连攻","FRENZY"),BLOOD)
 elif cd("intro"):
  rect(0,263,640,52,Color("10172fdc"));mid(272,king(s.level),SUN,2)
  mid(298,"◆   "+str(s.level+1)+" / 6   ◆",FADE)
 elif notice_time>0 and (not cd("reveal") or enemies):
  var st=msg.split(" · ")[0] if enemies else msg if notice_time>0 else tr2("港灯灭了。沿银路去找那座会走的灯塔。","The wharf has gone dark. Find the walking light.")
  var w=FONT.get_string_size(st,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+24
  rect(320-w/2,61 if boss_mode else 44,w,19,Color("0d192cee"))
  mid(64 if boss_mode else 47,st,SUN)
 if reveal and cd("reveal") and not f and not enemies:
  var prize_fish=reveal.a
  var rare=prize_fish.weight>=1.55 or prize_fish.id>=13
  panel(178,52,284,54,SUN if rare else FADE)
  fish(prize_fish.id,Vector2(230,77),false,2 if rare else 1)
  label(284,60,namefish(prize_fish.id)+"  "+str(prize_fish.cm)+" cm",SUN if rare else PAPER)
  label(284,81,tr2("传代 ","Gen ")+str(int(prize_fish.get("lineage",0)))+ (tr2("  返潮","  Echo") if prize_fish.get("lineage",0)>=4 else ""),SEA)
  for j in prize_fish.genes.size():glyph(int(prize_fish.genes[j]),Vector2(415+j*21,88))
 if receipt_time>0 and not enemies and not cd("intro") and not boss_mode:
  rect(9,43,98,20,INK);label(15,46,receipt,SUN)
 if not enemies and not f and page=="play":
  var m=get_local_mouse_position()
  var id=-1
  if s.node==0:
   for j in s.offers.size():
    if m.distance_to(prize(j))<24:id=s.offers[j]
  if m.y>318 and m.x>609-24*(mini(8,s.mods.size())-1):
   var k=roundi((621-m.x)/24)+(8 if s.mods.size()>8 and m.y>337 else 0)
   if k>=0 and k<s.mods.size():id=s.mods[k]
  if id>=0:
   panel(103,207,434,46);mid(212,mod_title(id),SUN);mid(230,effect(id))
   if id>=12:sample_cast(id)
  elif s.node==0 and nearest_prize()>=0 and s.offers[nearest_prize()]>=12:
   sample_cast(s.offers[nearest_prize()])
# Silent preview only. Never spawns projectiles or consumes fish.
func sample_cast(id):
 var t=fmod(clock*.72,1.)
 var start=Vector2(248,278)
 var tip=start+Vector2((155 if id==14 else 110)*(1.-absf(t*2-1)),0)
 panel(202,253,236,54)
 piece(id,start-Vector2(26,0))
 cable(start,tip,PAPER,5)
 if id==12 and t<.65:
  for i in [-1,1]:
   var d=Vector2.RIGHT.rotated(.24*i)
   fin(start+d*155*t,d,14,4,SEA)
 if id==13:wheel(tip,19 if t>.5 else 9)
 if id==14:lance(tip,Vector2.RIGHT)
 elif id==15:
  pearl(tip,6,Color("ff92bc"))
  if t>.5 and t<.84:
   for i in 7:pearl(start+Vector2(110,0)+Vector2.from_angle(TAU*i/7)*(t-.5)*66,3,Color("ff92bc"))
 else:barb(tip,Vector2.RIGHT if t<.5 else Vector2.LEFT,3)
func dusk():
 draw_texture(SKY,Vector2.ZERO)
 for i in 69:
  var x=458+sin(i*647+clock*.8)*57
  rect(x,186+i*2,6+sin(i*172+clock*2)*6,1,FADE if i%3 else PAPER)
 for i in 6:
  var p=Vector2(fmod(i*35+clock*9,775)-65,76+sin(i*103)*23+sin(clock+i)*3)
  for j in [-1,1]:line(p,p+Vector2(4*j,roundf(-2+sin(clock*4+i)*2)),INK,2)
 var boat_p=Vector2(405,248)
 arc(boat_p+Vector2(0,25),71+sin(clock*2)*4,Color("80c9c3"),.19,.85,clock)
 boat(boat_p,false,2)
 var p=boat_p+Vector2(12,0)
 for j in range(1,13):
  var q=boat_p+Vector2(12+8*j,-j*10+j*j*.32+sin(clock)*j*.27)
  line(p,q,INK,5);line(p,q,SUN,2);p=q
 var bob=Vector2(540,267+sin(clock*3)*2)
 line(p,bob,PAPER);arc(bob,15+sin(clock*4)*3,PAPER,.28)
 rect(bob.x-3,bob.y-8,6,10,BLOOD);rect(bob.x-3,bob.y-4,6,3,PAPER)
func button(i,x,y,w,v):
 var hot=focus==i
 if hot:
  plate(x,y,w,23,Color("f4c679"),BRASS)
  rect(x+7,y+10,5,3,INK);rect(x+9,y+8,1,7,INK)
 else:cut(x,y,w,23,ENAMEL)
 label(x+w*.5,y+4,v,TAR if hot else PAPER,1,true)
const DAWN_FISH=preload("res://slice/sunfish.png")
const FOAM=preload("res://slice/foam_front.png")
func title():
 draw_texture(MAW,Vector2.ZERO)
 var lift=roundf(9*sin(clock*2.6))
 sprite(DAWN_FISH,Vector2(496,163+lift),288,224,int(clock*5)%4)
 draw_texture(FOAM,Vector2(0,roundf(sin(clock*2.6)*2)))
 for j in 18:
  var t=fposmod(clock*1.6+j*.37,1.)
  var spray=Vector2(461+j*9+t*7,224+sin(j*1.7)*12-sin(t*PI)*(12+j%5*5))
  rect(spray.x,spray.y,2,3,Color(PAPER,1.-t))
 for j in 9:
  var q=Vector2(431+sin(j*3+clock)*51,229+j*8)
  sprite(SURF,q,96,48,int(clock*6+j)%8,3,false,1,Color(1,1,1,.6))
 var p=Vector2(305,246+sin(clock*2)*2)
 sprite(SURF,p+Vector2(0,14),96,48,int(clock*8)%8,1)
 boat(p,false)
 var a=p+Vector2(8,0)
 for j in range(1,19):
  var b=p+Vector2(8+j*2,-j*6+j*j*.148)
  line(a,b,INK,4);line(a,b,SUN,2);a=b
 cable(a,Vector2(384,171+lift),PAPER,6)
 for i in 2:
  var dy=3 if not i else 0
  var c=Color("763853") if not i else PAPER
  for pos in [26,67,182]:
   rect(pos,34+dy,12,58,c)
   for y0 in [33,88]:rect(pos-4,y0+dy,20,5,c)
  rect(38,59+dy,32,8,c)
  for pos in [105,155]:
   for k in range(-30,31):
    var w=roundi(23*sqrt(1.-pow(k/31.,2)))
    var inside=roundi(11*sqrt(maxf(0,1.-pow(k/24.,2))))
    rect(pos-w,63+k+dy,w-inside,1,c)
    rect(pos+inside,63+k+dy,w-inside,1,c)
  for k in 59:
   var edge=absf(k-25.)*.69
   rect(191+edge,k+34+dy,10 if k<25 else 13,1,c)
  rect(206,33+dy,22,5,c);rect(208,88+dy,22,5,c)
  label(27,128+dy,"IMPOSSIBLE",c,3)
 mid_word()
 dot(Vector2(105,62),6,SUN);dot(Vector2(108,60),5,INK)
 barb(Vector2(155,62),Vector2.DOWN,3)
 for i in menu().size():
  var y=182+i*28
  if i==focus:
   plate(44,y,150,23,Color("f4c679"),BRASS)
   sprite(WARES,Vector2(59,y+11),32,32,2,0,false,.5)
  label(119,y+4,menu()[i],TAR if i==focus else PAPER,1,true)
func mid_word():
 label(101,102,"T H E",SUN,2)
 for side in [-1,1]:
  var x=127+side*47
  for i in 52:rect(x+side*i,114,1,2 if i<6 else 1,SUN)
  dot(Vector2(x-side*6,113),2,SUN)
func menu():
 if page=="title":
  var a=[tr2("出航","Sail"),tr2("水族馆","Aquarium"),tr2("航行设置","Options"),tr2("退出","Quit")]
  if meta.slot:a.push_front(tr2("继续航程","Continue"))
  return a
 if page=="pause":return [tr2("继续","Resume"),tr2("航行指南","Field notes"),tr2("航行设置","Options"),tr2("返回标题","Title")]
 if page=="options":
  var a=[tr2("音乐  ","Music  ")+str(meta.music),tr2("音效  ","Effects  ")+str(meta.fx)]
  for i in 3:a.append(tr2(["全屏","震动","宽松钓鱼"][i],["Fullscreen","Shake","Assist"][i])+"   "+(tr2("开","On") if [meta.full,meta.shake,meta.assist][i] else tr2("关","Off")))
  return a+["中文  /  EN",tr2("返回","Back")]
 if page=="wreck":return [tr2("饵篓   +2 普饵","Basket    +2 bait"),tr2("木板   +2 船体","Planks   +2 hull") if s.hp<9 else tr2("船体已满","Already repaired"),tr2("钱袋   +2 金","Purse    +2 gold")]
 if page=="pass":return [tr2("修船   +1 船体","Repair  +1 hull") if s.hp<9 else tr2("船体已满 · 改拿补给","Full hull · take supplies"),tr2("补给   +1 饵   +1 潮","Stock  +1 bait  +1 tide")]
 if page=="cross":return [tr2("前往外海","Leave"),tr2("留在近岸","Stay")]
 if page=="confirm":return [tr2("保留旧航程","Keep save"),tr2("重新出航","Replace save")]
 return [tr2("再来一局","Sail again"),tr2("水族馆","Aquarium"),tr2("标题","Title")]
func archive():
 panel(32,23,576,309)
 mid(34,tr2("渡口水族馆","TIDE ARCHIVE"),SUN,2)
 var count=meta.records.filter(func(v):return v>0).size()
 digits(508,43,count,SEA);label(529,44,"/ 18",FADE)
 for j in 3:
  var y=69+j*57
  rect(48,y,544,56,Color("23485a"))
  rect(49,y+1,542,54,Color("0b283e"))
  for i in 6:
   var x=52+i*89
   rect(x,y+3,86,33,Color("144159") if meta.records[j*6+i] else Color("102f46"))
   rect(x,y+3,86,1,Color("438599"))
   for t in 3:
    var px=x+76+t*3
    var u=4+(j*17+i*3+t*5)%9
    rect(px,y+36-u,2,u,Color("1c5964"));rect(px-1,y+36-u,2,3,Color("337880"))
   rect(x+2,y+4,17,1,Color("559298"));rect(x+3,y+5,6,1,Color("438599"))
   for k in 3:
    var h0=fmod(i*13+k*17+clock*7,27)
    arc(Vector2(x+6+k*3,y+33-h0),1+k%2,Color("39758c"))
 for i in 18:
  var p=Vector2(95+i%6*89,90+int(i/6)*57+sin(clock*1.5+i)*2)
  if meta.records[i]:
   var k=i if i<12 else i-2
   if i>=6 and i<12:king_sprite(i-6,p-Vector2(0,1),.40625)
   else:fish(k,p,sin(clock+i)<0)
   p.y=90+int(i/6)*57
   rect(p.x-43,p.y+15,86,16,INK)
   var title_text=king(i-6) if i>=6 and i<12 else namefish(k)
   if meta.en:title_text=["Silver","Prawn","Crab","Sword","Puffer","Shark","Lantern","Sail","Spine","Storm","Mast","Moon","Glider","Lion","Angler","Oar","Sun","Whale"][i]
   label(p.x,p.y+16,title_text+" "+str(int(meta.records[i])),PAPER,1,true)
  else:
   dot(p,12,Color("10263e"));label(p.x,p.y-6,"?",FADE,1,true)
 mid(246,tr2("出航 %d 次    点亮港灯 %d 次","Voyages %d    Victories %d")%[meta.voyages,meta.wins])
 mid(267,tr2("上船即记最长纪录。最后一竿拉上海主才能收录。","Best lengths persist. Land the Lord for the final entry."),FADE)
 button(0,245,294,150,tr2("返回","Back"))
func cards():
 var shop=page=="shop"
 var swap=page=="replace"
 panel(27,27,586,301)
 mid(40,tr2("夜市","MARKET") if shop else tr2("鱼舱","HOLD"),SUN,2)
 if shop:mid(76,tr2("金币  ","Gold  ")+str(s.gold))
 elif swap:mid(76,namefish(pending.id)+tr2(" 等待入舱 · 选旧鱼放走或 Esc 放掉新鱼"," waiting · replace one or Esc to discard"))
 else:mid(76,tr2("确认挂链或卸下    F 选为下次活饵","Enter equip / detach    F set live bait"))
 for i in 3:
  var y=102+53*i
  plate(49,y,542,48,ENAMEL if focus==i else Color("18263a"),SUN if focus==i else Color("344657"))
  if focus==i:
   for j in 9:rect(55,y+20+j,6-abs(j-4),1,SUN)
  rect(111,y+7,1,34,Color("526071"))
  if shop:
   var k=s.shop[i]
   var p=Vector2(88,y+23)
   dot(p,19,TAR)
   sprite(WARES,p,32,32,k)
   cut(496,y+10,82,27,TAR)
   label(123,y+6,item(k),SUN)
   label(123,y+25,tr2(DESC[k],HELP_EN[k]))
   label(510,y+15,tr2("售出","Sold") if k in s.gear or k in room().get("sold",[]) else (tr2("已满","Full") if (k in [4,6] and s.hp>=9) or (k==8 and s.tide>=3) else str(PRICE[k])+tr2(" 金"," gold")),SUN if s.gold>=PRICE[k] else FADE)
  elif i<s.bag.size():
   var a=s.bag[i]
   fish(a.id,Vector2(87,y+24))
   label(125,y+6,namefish(a.id)+"  "+str(a.cm)+" cm",PAPER)
   bar(254,y+11,44,float(a.hp)/a.max,SEA)
   label(304,y+6,str(a.hp)+"/"+str(a.max),SEA)
   label(125,y+25,tr2(ACTION[POWER[a.id]],DO_EN[POWER[a.id]]))
   label(355,y+6,tr2("挂链  ","Chain  ")+power(POWER[a.id])+((" + "+power(a.extra)) if a.extra>=0 and a.extra!=POWER[a.id] else (tr2(" 命+3"," HP+3") if a.extra>=0 else "")),SUN)
   var tier=clampi(int(a.gen)-int(quality(a)==0),1,3)
   label(355,y+25,tr2("作饵 ","Bait ")+"I".repeat(tier)+"  "+tr2("第","G")+str(int(a.get("lineage",0)))+tr2("代","")+(tr2(" 返潮"," Echo") if a.get("lineage",0)>=4 else ""),SEA)
   if s.chain==i or pick==i+1:
    cut(509,y+10,71,27,TAR)
    label(545,y+16,tr2("已挂链","Linked") if s.chain==i else tr2("待下竿","Baited"),SUN,1,true)
  else:label(80,y+15,"—",FADE)
 if not shop and focus<s.bag.size():
  var picked=s.bag[focus]
  var n=int(picked.get("lineage",0))
  mid(260,tr2("下一条鱼继承  ","Next catch inherits  ")+trait_names(picked),SUN)
  mid(276,tr2("返潮  ·  链鱼每出击三次，射出三枚飞棘","Echo fires three spines every third swing") if n>=4 else tr2("再传 %d 次，链鱼解锁三连飞棘","%d transfers to unlock Echo")%(4-n),FADE)
 elif not shop:
  var items=[]
  for mod_id in s.mods:items.append(mod_title(mod_id))
  for k in s.gear:items.append(item(k))
  mid(259,"  ".join(items.slice(0,6)),SUN)
  mid(275,"  ".join(items.slice(6,12)),FADE)
 mid(295,tr2("上下选择    回车确认    Esc 返回","Up / Down    Enter select    Esc back"),SEA)


const GALLERY=preload("res://slice/skippers.png")
# Display order is independent of saved crew IDs (0..3 in VS08).
const ROSTER=[0,4,5,1,2,3,6,7]
const SAIL_RECT=Rect2(267,292,326,35)
# Four people; costumes are scoped to their owner and never act as character buttons.
func owner_slot():
 return [0,1,2,3,0,3,1,2][focus]
func outfit_slot():
 return [4,6,7,5][owner_slot()]
func crew_cell(k):
 if k<4:return Rect2(248+k*91,65,86,94)
 return Rect2(433,174,173,36)
func face_crop(id,x,y,w,h):
 draw_texture_rect_region(GALLERY,Rect2(x,y,w,h),Rect2(id*64+32-w/4,30-h/4,w/2,h/2))
func crew_screen():
 draw_texture(SKY,Vector2.ZERO);rect(0,0,640,360,Color("051123ba"))
 var id=ROSTER[focus]
 var who=owner_slot()
 var alt=outfit_slot()
 var known=outfit_open(id)
 var names=tr2(["澄音","望舒","绯帆","岑舟","月蚀礼服","远洋制服","雪汐羽织","潜潮服"],["Mira","Selene","Rika","Ren","Eclipse","Admiral","Snowtide","Reef suit"])
 var accent=[Color("ffc769"),Color("93ede1"),Color("ff9b80"),SUN][who]
 plate(16,19,202,322,TAR,accent)
 cut(21,24,192,312,ENAMEL)
 for j in 6:
  dot(Vector2(117,149),93-j*6,Color(accent,.04))
 dot(Vector2(117,149),62,Color(accent,.13))
 for j in 7:
  var bubble=Vector2(34+27*j,273-fposmod(j*47+clock*14,229))
  arc(bubble,2+j%3,Color(accent,.32))
 sprite(GALLERY,Vector2(117,155+roundf(sin(clock*2)*2)),64,80,id,0,false,3)
 label(117,278,names[who],accent,2,true)
 label(117,310,names[focus] if focus>=4 else tr2("初始装束","Original"),PAPER,1,true)
 plate(232,19,391,322,TAR,Color("537383"))
 label(250,30,tr2("选择领航员","CHOOSE PILOT"),PAPER,2)
 for k in 4:
  var box=crew_cell(k)
  var x=box.position.x
  var hot=who==k
  plate(x,65,86,94,accent if hot else ENAMEL,accent if hot else Color("38536a"))
  cut(x+3,68,80,68,TAR)
  face_crop(id if hot else ROSTER[k],x+5,69,76,66)
  label(x+43,140,names[k],TAR if hot else PAPER,1,true)
 plate(248,174,355 if alt<0 else 173,36,accent if focus<4 else ENAMEL,accent if focus<4 else FADE)
 label(425 if alt<0 else 334,185,tr2("初始装束","Original"),TAR if focus<4 else PAPER,1,true)
 if alt>=0:
  plate(433,174,173,36,accent if focus==alt else ENAMEL,accent if focus==alt else FADE)
  label(519,185,names[alt],TAR if focus==alt else PAPER,1,true)
  if not outfit_open(ROSTER[alt]):
   rect(578,190,8,6,BRASS);arc(Vector2(582,189),3,BRASS)
 cut(248,222,80,61,ENAMEL)
 surf(Vector2(288,267),1);boat(Vector2(288,255),false,1,id)
 label(342,229,tr2(["逐浪钓手","拾月人","深海猎手","守灯人"],["Angler","Moon thief","Diver","Keeper"])[who],accent)
 label(342,252,tr2(["快看！这条比我的船还长。","海里那轮月亮，今晚归我了。","线给我。你可别松手啊！","港灯是我点的。海底那盏是谁点的？"],["Look! It is longer than the boat!","That moon in the water is mine.","Pass the line. Don't let go!","Who lit the lamp under the waves?"])[who],PAPER)
 var unlock_hint=tr2("收录一位海主后解锁","Land a sea lord")
 if id==2:unlock_hint=tr2("收录 6 种鱼获后解锁","Collect six entries")
 if id==6:unlock_hint=tr2("收录 4 种鱼获后解锁","Collect four entries")
 if id==7:unlock_hint=tr2("收录 8 种鱼获后解锁","Collect eight entries")
 plate(267,292,326,35,accent if known else ENAMEL,accent)
 label(430,303,tr2("确认出航","Set sail") if known else unlock_hint,TAR if known else PAPER,1,true)
