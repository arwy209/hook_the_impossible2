extends "res://slice/paint.gd"
func chart_pos(n,big):
 var g=grid(n)
 return Vector2(98,166)+g*Vector2(89,54) if big else Vector2(548,18)+g*Vector2(14,8)
func chart(big):
 if big:
  for i in 8:
   var p=chart_pos(i,true)
   for j in ADJ[i]:
    if j>i:
     for step in range(2,8):
      var q=p.lerp(chart_pos(j,true),step/9.)+Vector2(0,5*sin(step*.5))
      dot(q,1,FADE)
   landmark(i,p)
   if i==s.node:arc(p,26,SUN)
   elif i in exits():arc(p,21,SEA,1,.75,clock)
 else:
  for i in 8:
   var p=chart_pos(i,false)
   dot(p,4 if i==s.node else 2,SUN if i==s.node else (SEA if i in exits() else Color("495978")))
func slots():
 for i in 3:
  var x=7+i*58
  var c=SUN if pick==i+1 else (SEA if s.chain==i else FADE)
  rect(x,320,54,36,BOARD)
  rect(x,320,54,2,c if i<s.bag.size() else Color("33445a"))
  if i<s.bag.size():
   var a=s.bag[i]
   fish(a.id,Vector2(x+26,336))
   bar(x+6,350,42,float(a.hp)/a.max,c,3)
   if a.extra>=0:glyph(a.extra,Vector2(x+46,337))
   if s.chain==i or pick==i+1:label(x+39,319,tr2("饵","B") if pick==i+1 else tr2("链","C"),c)
   if pending_swap==i:arc(Vector2(x+26,336),14,SUN)
  label(x+3,321,str(i+1),c)
func hud2():
 slots()
 var a=nearest_prize()
 if enemies:
  var hint=tr2("左键出钩 · 金线松手猛拉   右键按住夺招   空格闪避","LMB hook    Hold RMB steal    Space dash")
  if snag and cd("rip"):hint=tr2("现在松左键 · 猛拉！","Release left now to yank!")
  if right:hint=tr2("锁定猎物 · 躲开这次攻击，收招自动拉取","Locked · dodge first, keep holding")
  label(194,320,hint,SUN)
  label(194,339,tr2("滚轮换链    Q 震浪","Wheel swap   Q pulse")+("  FREE" if s.get("free_wave",false) else "  -1"),FADE)
 else:
  var hint=tr2("左键点水纹 · 漂沉再按住","Click ripples · hold again on bite") if pools else tr2("沿水流驶出边界","Follow the current past the edge")
  if s.node==0 and s.offers:hint=tr2("上方三件装备 · 悬停看效果，点击拿取","Hover a relic above, click to take")
  if s.node==2 and not room().taken:hint=tr2("E 打捞 · 拿走后失去猎场额外奖励","E salvage · forfeits hunting bonus")
  if s.node==4:hint=tr2("E 登上商船","E visit the shop")
  if s.node==7:hint=tr2("向漩涡抛竿 · 收满破甲，X 提前迎战","Cast at the whirlpool · reel or cut")
  if near_gate()>=0:hint=tr2("顺流驶出或按 E","Sail through or press E")
  if a>=0:hint="E  "+mod_title(s.offers[a])+"  "+effect(s.offers[a])
  label(189,321,hint,SUN)
  label(189,339,tr2("1–3 换链   F 换饵   WASD 航行   Tab 海图","1-3 swap   F bait   WASD sail   Tab chart"),FADE)
 if not f:
  if surge_bank>0:label(458,335,"+"+str(surge_bank),SUN)
  for i in s.mods.size():piece(s.mods[i],Vector2(621-i*24,347))
func hud():
 rect(0,0,640,36,INK);rect(0,35,640,1,FADE)
 for x in [110,210,312,435,532]:rect(x,6,1,24,Color("34415b"))
 label(10,3,tr2("船体","Hull")+"   "+str(s.hp)+"/9",BLOOD if s.hp<4 else PAPER)
 for i in 9:rect(10+i*10,20,8,7,(BLOOD if s.hp<=3 else Color("eb8765")) if i<s.hp else BOARD)
 label(122,3,tr2("潮能","Tide"),SEA)
 for i in 3:rect(123+i*13,20,11,7,SEA if i<s.tide else BOARD)
 dot(Vector2(179,17),5,SUN);dot(Vector2(179,17),2,INK);label(187,10,s.gold,SUN)
 label(222,2,tr2("鱼饵   F","Bait  F"),FADE)
 label(222,17,bait_name(),SUN)
 label(322,2,str(s.level+1)+" / 6   "+sea_name(),PAPER)
 label(322,17,tr2("失月","Dark") if s.moon else tr2("近海" if not s.phase else "外海","Inshore" if not s.phase else "Offshore"),SEA)
 for i in s.skills.size():glyph(s.skills[i],Vector2(446+i*18,17))
 if not s.skills:label(447,10,tr2("竿印  —","No skills"),FADE)
 chart(false)
 rect(0,316,640,44,INK);rect(0,316,640,1,FADE)
 if boss_mode:
  for e in enemies:
   if e.id==6:
    bar(190,45,260,float(e.hp)/e.max,BLOOD,6);label(119,41,king(s.level),SUN,1,true)
    var opening=e.mode=="rest"
    label(460,41,tr2("破绽 · 追击","Open · hit") if opening else (tr2("硬甲 · 躲避","Guard · dodge") if e.mode in ["tell","strike"] else ""),SEA if opening else SUN)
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
  mid(321,tr2("保持右键 · 向后移船加速","Hold RMB · back away to speed up"),SUN)
  bar(215,342,210,pull.v,SUN,6)
 else:hud2()
 if cd("dash"):bar(ship.x-14,ship.y+22,28,1.-timer.dash/1.04,SEA,2)
 if pad:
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
  rect(0,128,640,90,Color("10172fdc"));mid(141,king(s.level),SUN,2)
  mid(183,tr2("破甲了。它的出手更快了。","Enraged · faster attacks") if half else tr2(["那盏引你回家的灯，正踩着海床走来。","剑吻划开水面。横过它的冲锋线。","它吸饱了水。找两根刺之间的缺口。","闪电要落三次。离开金圈。","两道浪墙之间，留着一条船的空隙。","它记得你穿过的每一片海。"][s.level],"Watch the water before it strikes."))
 elif notice_time>0 or (entry>0 and s.node==0 and not s.catch):
  var st=msg if notice_time>0 else tr2("港灯灭了。沿银路去找那座会走的灯塔。","The wharf has gone dark. Find the walking light.")
  var w=FONT.get_string_size(st,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x+24
  rect(320-w/2,61 if boss_mode else 44,w,19,Color("0d192cee"))
  mid(64 if boss_mode else 47,st,SUN)
 if receipt_time>0 and not cd("intro") and not boss_mode:
  rect(9,43,98,20,INK);label(15,46,receipt,SUN)
  if inherited>=0 and f:
   glyph(inherited,Vector2(21,77));label(35,70,tr2("吞入 ","Ate ")+power(inherited),TINT[inherited])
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
 dusk()
 label(41,27,"H O O K    T H E    I M P O S S I B L E",PAPER)
 label(38,51,tr2("偷月湾","MOON BAY"),PAPER,4 if not meta.en else 3)
 label(43,116,tr2("海里有第二个月亮。","A second moon sleeps below."),SUN)
 for i in menu().size():button(i,48,178+i*28,156,menu()[i])
 label(14,337,"VS 03     /     GLASSWATER",FADE)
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
 if page=="wreck":return [tr2("饵篓   +2 普饵","Basket    +2 bait"),tr2("木板   +2 船体","Planks   +2 hull") if s.hp<9 else tr2("船体已满","Already repaired"),tr2("钱袋   +2 金","Purse    +2 gold")]
 if page=="pass":return [tr2("修船   +2 船体","Repair  +2 hull") if s.hp<9 else tr2("船体已满 · 改拿补给","Full hull · take supplies"),tr2("补给   +2 饵   +1 潮","Stock  +2 bait  +1 tide")]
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
 for i in 12:
  var p=Vector2(95+i%6*89,109+int(i/6)*73+sin(clock*1.5+i)*4)
  if meta.records[i]:
   if i>=6:king_sprite(i-6,p-Vector2(0,5),.5)
   else:fish(i,p,sin(clock+i)<0)
   rect(p.x-43,p.y+14,86,17,INK)
   label(p.x,p.y+16,(king(i-6) if i>=6 else namefish(i)).left(7)+" "+str(int(meta.records[i])),PAPER,1,true)
  else:label(p.x,p.y-10,"?",FADE,2,true)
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
