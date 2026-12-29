extends "res://slice/paint.gd"
func chart_pos(n,big):
 var g=grid(n)
 return Vector2(98,166)+g*Vector2(89,54) if big else Vector2(548,18)+g*Vector2(14,8)
func chart(big):
 for i in 8:
  for j in ADJ[i]:
   if j>i:line(chart_pos(i,big),chart_pos(j,big),Color("526584"),2 if big else 1)
 if s.moon:line(chart_pos(5,big),chart_pos(7,big),SEA)
 for i in 8:
  var p=chart_pos(i,big)
  var c=SUN if s.node==i else (SEA if i in exits() else FADE if s.rooms[str(i)].seen else Color("576283"))
  dot(p,13 if big else 3,c);dot(p,11 if big else 1,INK)
  if big:
   label(p.x,p.y-7,["~","~","+","~","$","*","~","!"][i],c,1,true)
   label(p.x,p.y+16,port(i),c,1,true)
   if i==exits()[focus%exits().size()]:arc(p,17,PAPER)
func hud():
 rect(0,0,640,36,INK);rect(0,35,640,1,FADE)
 label(10,3,tr2("船体","Hull"),PAPER)
 for i in 9:rect(11+i*10,21,8,7,(BLOOD if s.hp<=3 else Color("ff8765")) if i<s.hp else BOARD)
 label(114,3,tr2("潮能","Tide"),SEA)
 for i in 3:rect(114+i*16,21,13,7,SEA if i<s.tide else BOARD)
 label(185,3,"F   "+bait_name(),SUN)
 label(185,18,tr2("金币 ","Gold ")+str(s.gold))
 label(295,3,port(s.node),PAPER)
 label(295,18,(tr2("月已失","Moonless") if s.moon else tr2("上弦","Waxing"))+"   "+str(s.phase+1)+"/2",FADE)
 label(397,3,tr2("竿印","Rod")+"   "+str(s.skills.size()),SEA)
 for i in s.skills.size():label(396+i*29,18,power(s.skills[i]).left(4),TINT[s.skills[i]])
 chart(false)
 rect(0,316,640,44,INK);rect(0,316,640,1,FADE)
 if boss_mode:
  for e in enemies:
   if e.id==6:
    bar(190,45,260,float(e.hp)/e.max,BLOOD,6);label(126,41,tr2("背灯侯","Lord"),SUN)
 if f:
  if f.mode=="fight":
   if f.kind==2 and not f.locked:
    for i in [-1,1]:
     var d=ship.direction_to(f.p).orthogonal()*i
     var p=ship+d*(42+sin(clock*12)*3)
     line(p-d*13,p,SUN,3)
     for j in [-1,1]:line(p,p-d.rotated(j*.64)*9,SUN,3)
   var hint=tr2("按住收线","Hold to reel")
   if f.kind==2 and not f.locked:hint=tr2("沿箭头移船！","Strafe now!")
   elif f.kind==0 or f.T>75:hint=tr2("松开！泄力","Release!")
   elif f.kind==3:hint=tr2("即将外冲","Brace for surge")
   if f.T<18 and f.kind!=2:hint=tr2("快收线！","Reel now!")
   if f.wear>.08:hint=tr2("绕开礁石！","Clear reef!")
   label(13,328,hint,BLOOD if f.T>80 or f.wear>.08 else SUN)
   label(160,320,tr2("线紧度","Strain"))
   bar(210,324,199,f.T*.01,SEA if f.T<83 else BLOOD,6)
   for i in [.12,.86]:rect(210+199*i,322,2,10,PAPER)
   label(160,339,tr2("上船","Land"));bar(210,342,199,f.prog*.01,SUN)
   label(429,329,tr2("X 松线反扑" if f.breach and f.id in [2,3,4,5,6] else "X 弃钩","X Cut line")+"   "+tr2("空格 闪避","Space dash"))
  else:mid(327,tr2("咬了！再按住左键","Bite! Hold again") if f.mode=="bite" else tr2("等浮漂沉下去…","Wait for the dip..."),SUN)
 elif pull:
  mid(321,tr2("背向猎物移动 · 按住右键","Move away · hold right") if pull.v<1 else tr2("现在松开右键！","Release now!"),SUN)
  bar(215,342,210,pull.v,SUN,6)
 elif enemies:
  mid(320,tr2("左键 出钩     空格 闪避     Q 震浪耗 1 潮能","Hold LMB attack    Space dash    Q wave costs 1 tide"))
  mid(338,tr2("金环出现时，按住右键反向拉船，蓄满松开","Gold ring · hold RMB, move away, release when full"),SUN)
 else:
  var hint=tr2("点水纹抛竿 · 漂沉再按住左键","Click ripples · hold again at bite") if pools else tr2("Tab 选择下一片水域","Tab to set course")
  if s.node==4:hint=tr2("E 登船逛夜市","E Shop")
  if s.node==2 and not room().taken:hint=tr2("E 打捞遗舟","E Salvage")
  if near_gate()>=0:hint="E  "+port(near_gate())
  mid(320,hint,SUN)
  mid(338,tr2("WASD 行船    F 换饵    I 鱼舱    Tab 海图    Esc 暂停","WASD move    F bait    I hold    Tab chart    Esc pause"),FADE)
 if cd("dash"):bar(ship.x-14,ship.y+22,28,1.-timer.dash/1.34,SEA,2)
 if pad:
  if not f and not enemies:
   rect(0,317,640,43,INK)
   mid(320,tr2("A 抛竿或收线   X 换饵   Y 鱼舱   R3 互动","A fish    X bait    Y hold    R3 interact"),SUN)
   mid(338,tr2("左摇杆行船   右摇杆瞄准   Back 航图","Left move    Right aim    Back chart"))
  elif enemies and not f and not pull:
   rect(0,317,640,43,INK)
   mid(320,tr2("A 出钩   B 闪避   LB 震浪   RB 反向夺招","A attack    B dash    LB wave    RB steal"),SUN)
   mid(338,tr2("金环亮起，按 RB 反向拉船，蓄满松开","Hold RB at gold ring, move away and release at full"))
 if cd("final"):
  rect(0,316,640,44,INK)
  mid(320,tr2("按住左键钓上海主，收入水族馆 · 松手放归","Hold to land the Lord for your tank · wait to release"),SUN)
  bar(212,342,216,final_pull/1.15,SEA)
 elif cd("intro"):
  rect(0,128,640,90,Color("10172fdc"));mid(141,tr2("背 灯 侯","LANTERN LORD"),SUN,2)
  mid(183,tr2("灯罩碎裂。避开第二次冲锋。","The lens shatters. It charges faster.") if half else tr2("那盏引你回家的灯，正踩着海床走来。","The light guiding you home begins to walk."))
 elif notice_time>0 or (entry>0 and s.node==0 and not s.catch):
  var st=msg if notice_time>0 else tr2("港灯灭了。沿银路去找那座会走的灯塔。","The wharf has gone dark. Find the walking light.")
  var w=FONT.get_string_size(st,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+24
  rect(320-w/2,61 if boss_mode else 44,w,19,Color("0d192cee"))
  mid(64 if boss_mode else 47,st,SUN)
func dusk():
 draw_texture(SKY,Vector2.ZERO)
 for i in 69:
  var x=458+sin(i*647+clock*.8)*57
  rect(x,186+i*2,6+sin(i*172+clock*2)*6,1,PAPER if i%3 else SUN)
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
 dusk()
 label(41,27,"H O O K    T H E    I M P O S S I B L E",PAPER)
 label(38,51,tr2("偷月湾","MOON BAY"),PAPER,4 if not meta.en else 3)
 label(43,116,tr2("海里有第二个月亮。","A second moon sleeps below."),SUN)
 for i in menu().size():button(i,48,178+i*28,156,menu()[i])
 label(14,337,"VS 01     /     GLASSWATER",FADE)
 label(458,337,tr2("方向键选择   回车确认","Arrows   /   Enter"),PAPER)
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
 if page=="cross":return [tr2("前往外海","Leave"),tr2("留在近岸","Stay")]
 if page=="confirm":return [tr2("保留旧航程","Keep save"),tr2("重新出航","Replace save")]
 return [tr2("再来一局","Sail again"),tr2("水族馆","Aquarium"),tr2("标题","Title")]
func archive():
 panel(32,23,576,309)
 mid(36,tr2("渡口水族馆","TIDE ARCHIVE"),SUN,2)
 rect(49,78,542,149,Color("103855"))
 for i in 25:
  rect(51+i*21,80,17,2,SEA)
  arc(Vector2(65+i*21,218-fmod(i*43+clock*12,128)),2,Color("47909a"))
 for i in 5:sprite(BANK,Vector2(104+i*108,204),128,80,3 if i==2 else 0)
 for i in 7:
  var p=Vector2(91+i*76,133+sin(clock*1.5+i)*12)
  if meta.records[i]:
   if i==6:sprite(LORD,p-Vector2(0,6),128,96,0,0,false,.5)
   else:fish(i,p,sin(clock+i)<0)
   label(p.x,162,namefish(i),PAPER,1,true)
   label(p.x,178,str(int(meta.records[i]))+" cm",SUN,1,true)
  else:label(p.x,125,"?",FADE,2,true)
 mid(241,tr2("出航 %d 次    点亮港灯 %d 次","Voyages %d    Victories %d")%[meta.voyages,meta.wins])
 mid(264,tr2("上船即记最长纪录。最后一竿拉上海主才能收录。","Best lengths persist. Land the Lord for the final entry."),FADE)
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
   label(123,y+6,item(k),SUN)
   label(123,y+25,tr2(DESC[k],HELP_EN[k]))
   label(510,y+15,tr2("售出","Sold") if k in s.gear else (tr2("满血","Full") if k==4 and s.hp>=9 else str(PRICE[k])+tr2(" 金"," gold")),SUN if s.gold>=PRICE[k] else FADE)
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
  for k in s.gear:items.append(item(k))
  mid(268,tr2("装备   ","Gear   ")+"   ".join(items),FADE)
 mid(295,tr2("上下选择    回车确认    Esc 返回","Up / Down    Enter select    Esc back"),SEA)
