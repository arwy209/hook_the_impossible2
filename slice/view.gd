extends "res://slice/paint.gd"
func chart_pos(n,big):
 return (Vector2(153,100)+grid(n)*Vector2(55,33)) if big else Vector2(554,6)+grid(n)*Vector2(10,6)
func chart(big):
 for n in s.rooms.size():
  var here=s.rooms[str(n)]
  var p=chart_pos(n,big)
  if not here.seen and n!=7 and n not in exits():continue
  if big and here.seen:
   for j in s.rooms.size():
    if grid(n).distance_to(grid(j))==1 and (s.rooms[str(j)].seen or j in exits()):line(p,chart_pos(j,true),Color("53748a"),2)
 for n in s.rooms.size():
  var p=chart_pos(n,big)
  var here=s.rooms[str(n)]
  if not here.seen and n!=7 and n not in exits():continue
  var r=11 if big else 2
  if big:
   dot(p,12,Color("0a1a2e"));arc(p,11,Color("5a8492") if here.seen else Color("324e68"))
   if here.seen:dot(p,7,Color("386575"))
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
  rect(x,320,54,36,Color("1b3851") if i<s.bag.size() else Color("11263a"))
  rect(x,320,54,2,c if i<s.bag.size() else Color("33445a"))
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
 var hint=""
 if enemies:
  hint=tr2("左键 出钩    右键 夺取    空格 闪避","LMB hook    RMB steal    Space dash")
  if snag and cd("rip"):hint=tr2("松手 · 猛拉","Release · yank")
  if right:hint=tr2("锁定 · 等它收招","Locked · dodge")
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
 if not pad and not right and not snag and enemies:
  mousecap(195,false);label(217,330,tr2("出钩","Hook"));mousecap(264,true);label(286,330,tr2("夺招","Steal"));label(341,330,tr2("空格  闪避","Space  Dash"),SEA)
 elif not pad and pools and not enemies and hint.begins_with(tr2("按住","Hold")):
  label(195,330,tr2("按住左键钓鱼","Hold to fish"),PAPER);keycap(288,330,"F");label(309,330,tr2("换饵","Bait"));keycap(357,330,"B");label(378,330,tr2("血饵 −2","Blood -2"),Color("ff9585"))
 else:label(193,329,hint,PAPER)
 for i in s.mods.size():piece(s.mods[i],Vector2(621-i*24,338))
func hud():
 rect(0,0,640,36,Color("091728"));rect(0,35,640,1,Color("366077"))
 for i in 9:
  var x=11+i*10
  var c=(BLOOD if s.hp<4 else Color("ff7963")) if i<s.hp else Color("34394b")
  rect(x,7,8,7,c);rect(x+1,14,6,2,c);rect(x+3,16,2,1,c)
  if i<s.hp:rect(x+1,8,5,1,Color("ffceb1"))
 for i in 3:
  var x=11+i*30
  rect(x,21,28,6,Color("203d51"))
  if i<s.tide:rect(x,21,28,6,SEA);rect(x+2,21,24,1,PAPER)
 dot(Vector2(119,17),7,Color("ac7033"));dot(Vector2(119,16),6,SUN);rect(118,13,2,7,Color("b7782f"));digits(131,10,s.gold,SUN)
 rect(167,5,125,25,Color("192f48"))
 if pick>0:fish(s.bag[pick-1].id,Vector2(188,17))
 elif blood:
  for i in 8:rect(188-i*.5,10+i,i+1,1,BLOOD)
  dot(Vector2(188,19),4,BLOOD)
 else:barb(Vector2(188,18),Vector2.DOWN,3)
 label(210,11,bait_name(),Color("ff9981") if blood else PAPER)
 digits(310,10,s.level+1,SUN)
 label(320,11,"/6",FADE);label(345,11,sea_name(),PAPER)
 if s.moon:dot(Vector2(416,17),7,SEA);dot(Vector2(419,15),6,INK)
 if s.get("vortex",false):whirl(Vector2(433,18),10)
 for i in s.skills.size():glyph(s.skills[i],Vector2(454+i*18,17))
 chart(false)
 rect(0,316,640,44,Color("091728"));rect(0,316,640,1,Color("366077"))
 if boss_mode:
  for e in enemies:
   if e.id==6:
    bar(190,45,260,float(e.hp)/e.max,BLOOD,6);label(119,41,king(s.level),SUN,1,true)
    var opening=e.mode=="rest"
    label(460,41,tr2("破绽 · 追击","Open · hit") if opening else (tr2("硬甲 · 躲避","Guard · dodge") if e.mode in ["tell","strike"] else ""),SEA if opening else SUN)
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
  mid(321,tr2("保持右键 · 向后移船加速","Hold RMB · back away to speed up"),SUN)
  bar(215,342,210,pull.v,SUN,6)
 else:hud2()
 if cd("dash"):bar(ship.x-14,ship.y+22,28,1.-timer.dash/1.04,SEA,2)
 if pad and not cd("intro"):
  if not f and not enemies:
   rect(0,317,640,43,INK)
   mid(320,tr2("A 抛竿或收线   X 换饵   Y 鱼舱   R3 互动","A fish    X bait    Y hold    R3 interact"),SUN)
   mid(338,tr2("左摇杆行船   右摇杆瞄准   Back 航图","Left move    Right aim    Back chart"))
  elif enemies and not f and not pull:
   rect(0,317,640,43,INK)
   mid(320,tr2("A 出钩   B 闪避   X 换链   LB 震浪   RB 反向夺招","A attack    B dash    LB wave    RB steal"),SUN)
   mid(338,tr2("按住 RB 等金环出现，背向猎物加速","Hold RB through recovery · back away for speed"))
 if cd("final"):
  rect(0,316,640,44,INK)
  mid(320,tr2("按住左键钓上海主，收入水族馆 · 松手放归","Hold to land the Lord for your tank · wait to release"),SUN)
  bar(212,342,216,final_pull/1.15,SEA)
 elif cd("intro") and half:
  mid(70,tr2("怒潮  ·  连攻","FRENZY"),BLOOD)
 elif cd("intro"):
  rect(0,263,640,52,Color("10172fdc"));mid(272,king(s.level),SUN,2)
  mid(298,"◆   "+str(s.level+1)+" / 6   ◆",FADE)
 elif notice_time>0 and not cd("reveal"):
  var st=msg if notice_time>0 else tr2("港灯灭了。沿银路去找那座会走的灯塔。","The wharf has gone dark. Find the walking light.")
  var w=FONT.get_string_size(st,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+24
  rect(320-w/2,61 if boss_mode else 44,w,19,Color("0d192cee"))
  mid(64 if boss_mode else 47,st,SUN)
 if reveal and cd("reveal") and not f:
  var prize_fish=reveal.a
  var rare=prize_fish.weight>=1.55 or prize_fish.id>=13
  panel(178,52,284,54,SUN if rare else FADE)
  fish(prize_fish.id,Vector2(230,77),false,2 if rare else 1)
  label(284,60,namefish(prize_fish.id)+"  "+str(prize_fish.cm)+" cm",SUN if rare else PAPER)
  label(284,81,("★ " if reveal.record else "")+tr2("饵阶 ","Tier ")+"I".repeat(int(prize_fish.gen)),SEA)
  for j in prize_fish.genes.size():glyph(int(prize_fish.genes[j]),Vector2(415+j*21,88))
 if receipt_time>0 and not cd("intro") and not boss_mode:
  rect(9,43,98,20,INK);label(15,46,receipt,SUN)
 if not enemies and not f and page=="play":
  var m=get_local_mouse_position()
  var id=-1
  if s.node==0:
   for j in s.offers.size():
    if m.distance_to(prize(j))<24:id=s.offers[j]
  if m.y>329 and m.x>609-24*(s.mods.size()-1):
   var k=roundi((621-m.x)/24)
   if k>=0 and k<s.mods.size():id=s.mods[k]
  if id>=0:
   panel(103,207,434,46);mid(212,mod_title(id),SUN);mid(230,effect(id))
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
 rect(x,y,w,23,INK)
 rect(x+2,y+2,w-4,19,Color("7c463a") if hot else BOARD)
 if hot:
  rect(x,y,3,23,SUN);rect(x+w-3,y,3,23,SUN)
 label(x+w*.5,y+4,v,SUN if hot else PAPER,1,true)
func title():
 draw_texture(MAW,Vector2.ZERO)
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
 cable(a,Vector2(369,136),PAPER,6)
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
   for j in 19:rect(53+abs(j-9),y+2+j,132-abs(j-9)*2,1,Color("263956"))
   barb(Vector2(63,y+12),Vector2.RIGHT,3)
   dot(Vector2(172,y+11),2,SUN)
  label(119,y+4,menu()[i],SUN if i==focus else PAPER,1,true)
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
 if page=="pass":return [tr2("修船   +2 船体","Repair  +2 hull") if s.hp<9 else tr2("船体已满 · 改拿补给","Full hull · take supplies"),tr2("补给   +2 饵   +1 潮","Stock  +2 bait  +1 tide")]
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
   for k in 3:
    var h0=fmod(i*13+k*17+clock*7,27)
    arc(Vector2(x+6+k*3,y+33-h0),1+k%2,Color("39758c"))
 for i in 18:
  var p=Vector2(95+i%6*89,90+int(i/6)*57+sin(clock*1.5+i)*2)
  if meta.records[i]:
   var k=i if i<12 else i-2
   if i>=6 and i<12:king_sprite(i-6,p-Vector2(0,4),.5)
   else:fish(k,p,sin(clock+i)<0)
   p.y=90+int(i/6)*57
   rect(p.x-43,p.y+15,86,16,INK)
   label(p.x,p.y+16,(king(i-6) if i>=6 and i<12 else namefish(k)).left(7)+" "+str(int(meta.records[i])),PAPER,1,true)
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
  rect(49,y,542,48,INK if focus==i else Color("203855"))
  if focus==i:rect(49,y,3,48,SUN)
  if shop:
   var k=s.shop[i]
   var p=Vector2(88,y+23)
   dot(p,18,BOARD);arc(p,18,SUN)
   match k:
    0:arc(p,10,SEA);arc(p,7,SUN);line(p,p+Vector2(10,-7),PAPER,3)
    1:dot(p,9,SUN);rect(p.x-12,p.y+5,24,4,SUN);dot(p+Vector2(0,11),3,PAPER)
    2:line(p-Vector2(0,13),p,PAPER,3);arc(p,9,SEA,1,.55)
    3:
     for j in [-1,1]:line(p+Vector2(j*7,11),p-Vector2(j*5,8),SEA,4)
     dot(p,3,SUN)
    4:dot(p,12,BLOOD);dot(p,7,INK);arc(p,9,PAPER,1,.2)
    5:rect(p.x-8,p.y-9,16,20,SUN);rect(p.x-4,p.y-7,8,14,PAPER);rect(p.x-10,p.y-11,20,4,BLOOD)
    6,7,8:label(p.x,p.y-12,["+","B","~"][k-6],SEA,2,true)
   label(123,y+6,item(k),SUN)
   label(123,y+25,tr2(DESC[k],HELP_EN[k]))
   label(510,y+15,tr2("售出","Sold") if k in s.gear or k in room().get("sold",[]) else (tr2("已满","Full") if (k in [4,6] and s.hp>=9) or (k==8 and s.tide>=3) else str(PRICE[k])+tr2(" 金"," gold")),SUN if s.gold>=PRICE[k] else FADE)
  elif i<s.bag.size():
   var a=s.bag[i]
   fish(a.id,Vector2(87,y+24))
   label(125,y+6,namefish(a.id)+"  "+str(a.cm)+" cm   "+str(a.hp)+"/"+str(a.max)+"   "+power(POWER[a.id])+((" + "+power(a.extra)) if a.extra>=0 and a.extra!=POWER[a.id] else (tr2(" 命+3"," HP+3") if a.extra>=0 else "")),SUN)
   label(125,y+25,tr2(ACTION[POWER[a.id]],DO_EN[POWER[a.id]]))
   label(386,y+25,tr2("传","Pass ")+power(a.extra if a.extra>=0 else POWER[a.id])+" "+["I","II","III"][quality(a)],SEA)
   label(478,y+14,(tr2("链","Chain") if s.chain==i else "")+("  "+tr2("饵","Bait") if pick==i+1 else ""),SEA)
  else:label(80,y+15,"—",FADE)
 if not shop:
  var items=[]
  for mod_id in s.mods:items.append(mod_title(mod_id))
  for k in s.gear:items.append(item(k))
  mid(259,"  ".join(items.slice(0,6)),SUN)
  mid(275,"  ".join(items.slice(6)),FADE)
 mid(295,tr2("上下选择    回车确认    Esc 返回","Up / Down    Enter select    Esc back"),SEA)
