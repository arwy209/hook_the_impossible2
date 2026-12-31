extends "res://slice/view.gd"
func _ready():
 if not test:add_child(snd)
 else:
  snd.music_slot.free();snd.sea_slot.free();snd.free()
 if not test:
  get_tree().auto_accept_quit=false
  load_meta()
  if meta.full:screen()
func screen():
 if DisplayServer.get_name()!="headless":
  DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if meta.full else DisplayServer.WINDOW_MODE_WINDOWED)
func _draw():
 if page=="crew":crew_screen();return
 if page=="title":title();return
 if page in ["play","hold","replace","wreck","pause","map","shop","cross","help"] or (page=="options" and previous=="pause"):
  framing=drift.round() if page=="play" else Vector2.ZERO
  if page=="play" and meta.shake:
   framing+=(recoil+Vector2(sin(clock*154),cos(clock*111))*maxf(0,shake)*7.).round()
  draw_set_transform(framing);arena()
  framing=Vector2.ZERO;draw_set_transform(framing);hud()
  if page=="play":return
 else:
  position=Vector2.ZERO;dusk()
 rect(0,0,640,360,Color("091022ab"))
 if page=="archive":archive();return
 if page in ["shop","replace","hold"]:cards();return
 if page=="map":
  panel(30,36,580,288)
  mid(49,tr2("海图","CHART"),SUN,2);atlas_chart()
  mid(262,sea_name()+"    "+str(s.level+1)+" / 6",PAPER)
  mid(286,"TAB",FADE);return
 if page=="help":
  panel(51,28,538,305)
  mid(45,tr2("航行指南","FIELD NOTES"),SUN,2)
  var lines=tr2(["朝水纹按住左键，外冲时松手，线松就收。","抓底时按亮起的任一方向。鱼破水后可按 X 放线，它会加入敌群。","上船的鱼可以挂链战斗。每次出击损命，耗尽就消失。","F 换饵，B 用 2 血换最高级饵。活饵传两招，残血降级。","瞄准按住右键，躲过攻击后自动夺招。反向移船更快。","夺招消耗潮能。凶鱼上船恢复 1 格。Q 清弹也要花 1 格。","顺着水流驶过边界。1–3 或滚轮换链，F 选饵立即卸链。","平静水域自动保存。沉船只保留纪录。F11 全屏。"],["Hold on ripples. Ease off on surges.","Strafe when anchored. X after breach sends the catch against you.","Equip landed fish. Chain attacks cost life until spent.","F bait. B spends 2 hull on bite for tier III. Keep two traits.","Hold RMB through recovery. Back away for speed.","Steals cost tide. Land a predator for 1. Q clears shots for 1.","Follow currents. 1-3 or wheel to swap. F for bait.","Calm water autosaves. Records survive death. F11 fullscreen."])
  for i in lines.size():mid(90+24*i,lines[i],PAPER if i%2==0 else SEA)
  button(0,245,294,150,tr2("返回","Back"));return
 panel(90,36,460,288)
 var caption={"wreck":tr2("遗舟","WRECK"),"pass":tr2("海域平定","SEA CLEAR"),"options":tr2("航行设置","OPTIONS"),"pause":tr2("暂停","PAUSED"),"cross":tr2("越过钳门","OUTER SEA"),"confirm":tr2("覆盖旧航程？","REPLACE SAVE?"),"end":tr2("归灯" if won else "沉船","HOME" if won else "SUNK")}
 mid(49,caption.get(page,""),SUN,2)
 if page=="wreck":
  mid(95,tr2("船舱进水了，只来得及拿一样。","The hold is flooding. Save one thing."),FADE)
  mid(130,tr2("船体 %d / 9      普饵 %d      金币 %d","Hull %d / 9     Bait %d     Gold %d")%[s.hp,s.bait,s.gold],SEA)
 if page=="pass":
  mid(88,sea_name()+"   "+str(s.level+1)+" / 6    >    "+tr2(SEAS[s.level+1],ZONES[s.level+1]),SUN)
  mid(116,tr2("船体 %d / 9      普饵 %d      潮能 %d / 3","Hull %d / 9     Bait %d     Tide %d / 3")%[s.hp,s.bait,s.tide])
  mid(151,tr2("海主赏金 +2 金    ·    选一份补给","Bounty +2 gold   /   Choose one supply"),FADE)
 if page=="end":
  sprite(GALLERY,Vector2(157,225),64,80,crew_id())
  var echo=tr2("风停了。海底那盏灯还在等我。","That light still waits.") if crew_id() in [1,3] else tr2("下次，我要把月亮还给它。","Next time I return the moon.")
  if won:echo=tr2("我在灯芯里，找到了一枚鱼鳞。","A scale inside the lamp.") if crew_id() in [1,3] else tr2("倒影先我一步回到了港口。","My reflection got home first.")
  if crew_id() in [5,7]:echo=tr2("下次，换我追着它跑。","Next time I chase it.")
  mid(288,echo,FADE)
  mid(91,(tr2("港灯亮了。水面再没有第二盏。","The lamp burns alone.") if s.moon else tr2("港灯亮了，月光送你回家。","Moonlight carries you home.")) if won else tr2("最后一击  ","Last hit  ")+last)
  mid(116,tr2("上船 %d   夺招 %d   航次 %d","Landed %d   Stolen %d   Seed %d")%[s.catch,s.steals,s.seed],SEA)
  for i in mini(6,s.bag.size()):fish(s.bag[i].id,Vector2(320+(i-(s.bag.size()-1)*.5)*55,155))
 if won and page=="end":mid(167,tr2("海主入馆" if final_landed else "海主放归","Archived" if final_landed else "Released"),SUN)
 if page=="cross":
  mid(113,tr2("浅湾还有免费装备，回头可取。","A free relic waits in the shallows.") if s.offers else tr2("下一站是夜市。现有 %d 金。","Market ahead. Wallet %d.")%s.gold)
  mid(148,tr2("潮水单行。过门后不能回头。","The current is one-way."),SEA)
 if page=="pause":mid(121,"   ".join(build_notes()),SUN)
 if page=="pause":mid(100,tr2("返回标题将回到最近一次平静水域","Title restores your last calm checkpoint"),FADE)
 if page=="options":mid(292,tr2("左右调整   回车切换","Left / Right adjust   Enter toggle"),FADE)
 for i in menu().size():button(i,215,top_y()+i*28,210,menu()[i])
func top_y():return {"title":182,"options":86,"pause":147}.get(page,194)
func _process(delta):
 clock+=delta
 if not test and DisplayServer.get_name()!="headless":
  var key="port"
  if page in ["end","pass"]:key="end"
  elif s and page not in ["title","archive","confirm","crew"] and (page!="options" or previous=="pause"):
   key=("boss" if half else "king"+str(s.level)) if boss_mode else ("fight" if enemies else ("night" if s.moon else ("sail" if s.level==0 else "sea"+str(s.level))))
  snd.levels=meta;snd.duck=maxf(0,snd.duck-delta)
  if snd.current!=key:
   snd.music_slot.volume_db=move_toward(snd.music_slot.volume_db,-60,delta*100)
   if snd.music_slot.volume_db<=-58 or not snd.music_slot.playing:
    snd.current=key;snd.music_slot.stream=snd.get_track(key);snd.music_slot.volume_db=-40
    if snd.music_slot.stream:snd.music_slot.play()
  else:snd.music_slot.volume_db=move_toward(snd.music_slot.volume_db,linear_to_db(maxf(.0001,meta.music*.005))-minf(1,snd.duck*6)*8.,delta*50)
  snd.sea_slot.volume_db=linear_to_db(maxf(.0001,meta.fx*.002))
 queue_redraw()
func _physics_process(delta):
 if page!="play" or test:return
 var move=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
 var stick=Vector2(Input.get_joy_axis(0,JOY_AXIS_LEFT_X),Input.get_joy_axis(0,JOY_AXIS_LEFT_Y))
 if stick.length()>.2:move=stick;pad=true
 var look=Vector2(Input.get_joy_axis(0,JOY_AXIS_RIGHT_X),Input.get_joy_axis(0,JOY_AXIS_RIGHT_Y))
 if look.length()>.25:target=ship+look*160;pad=true
 elif pad:
  var list=pools if not enemies else enemies.map(func(e):return e.p)
  var dist=1000.
  for p in list:
   if p.distance_to(ship)<dist:target=p;dist=p.distance_to(ship)
 tick(delta,move.limit_length())
func show_page(n):
 page=n;focus=0;held=false;right=false;pull={};aimed=-1;snag={};cue("tap")
func back():
 match page:
  "play":show_page("pause")
  "pause","hold","shop","cross","map","wreck":show_page("play")
  "replace":pending={};show_page("play");save_calm()
  "help":show_page("pause")
  "options":store_meta();show_page(previous)
  "archive":show_page(previous)
  "end","confirm","crew":show_page("title")
func option(d):
 match focus:
  0:meta.music=clampi(int(meta.music)+d*10,0,100)
  1:meta.fx=clampi(int(meta.fx)+d*10,0,100)
  2:meta.full=not meta.full;screen()
  3:meta.shake=not meta.shake
  4:meta.assist=not meta.assist
  5:meta.en=not meta.en
  6:back()
 cue("tap");store_meta()
func confirm():
 match page:
  "crew":
   if not outfit_open(ROSTER[focus]):cue("loss");return
   meta.crew=ROSTER[focus]
   randomize_trip()
  "title":
   match focus-int(not meta.slot.is_empty()):
    -1:resume_trip()
    0:
     if meta.slot:show_page("confirm")
     else:show_page("crew")
    1:previous="title";show_page("archive")
    2:previous="title";show_page("options")
    3:close_game()
  "confirm":
   if focus:show_page("crew")
   else:back()
  "pause":
   match focus:
    0:back()
    1:show_page("help")
    2:previous="pause";show_page("options")
    3:show_page("title")
  "options":option(1)
  "wreck":salvage()
  "pass":next_sea()
  "map":back()
  "shop":buy(focus)
  "hold":assign(focus)
  "replace":
   s.bag[focus]=pending;pending={};pick=0;show_page("play");save_calm()
  "archive","help":back()
  "cross":
   if focus:back()
   else:travel(4)
  "end":
   if focus==0:randomize_trip()
   elif focus==1:previous="end";show_page("archive")
   else:show_page("title")
func count_menu():
 if page=="crew":return 8
 if page=="map":return exits().size()
 if page in ["hold","replace","shop"]:return 3
 if page in ["help","archive"]:return 1
 return menu().size()
func hover(p):
 if page=="crew":
  for i in 4:
   if crew_cell(i).has_point(p):return i
  if Rect2(248,174,355 if outfit_slot()<0 else 173,36).has_point(p):return owner_slot()
  if crew_cell(4).has_point(p):return outfit_slot()
  if SAIL_RECT.has_point(p):return focus
  return -1
 if page=="map":
  for i in exits().size():
   if p.distance_to(chart_pos(exits()[i],true))<25:return i
 elif page in ["hold","replace","shop"]:
  if p.x>49 and p.x<591 and p.y>=102 and p.y<261:return int((p.y-102)/53)
 elif page in ["archive","help"]:
  if absf(p.x-320)<78 and p.y>=294 and p.y<320:return 0
 else:
  var x=41 if page=="title" else 215
  if p.x>=x and p.x<=x+(156 if page=="title" else 210) and p.y>=top_y() and p.y<top_y()+count_menu()*28:return int((p.y-top_y())/28)
 return -1
func close_game():
 snd.muted=true;snd.music_slot.stop();snd.sea_slot.stop()
 for pl in snd.players:pl.stop()
 set_process(false);set_physics_process(false)
 await get_tree().create_timer(.2).timeout
 get_tree().quit()
func _notification(what):
 if what==NOTIFICATION_WM_CLOSE_REQUEST and not test:close_game()
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT and page=="play" and not test:show_page("pause")
func _input(ev):
 if test:return
 if ev is InputEventMouseMotion or ev is InputEventMouseButton:
  pad=false;target=ev.position
  if page=="play" and ev.position.y<317:target-=drift.round()
  if page!="play":
   var j=hover(target)
   if j>=0 and (page!="crew" or (ev is InputEventMouseButton and ev.pressed)):focus=j
   if ev is InputEventMouseButton and ev.pressed:
    if ev.button_index==2:back()
    elif ev.button_index==1 and j>=0:
     if page=="crew" and not SAIL_RECT.has_point(target):cue("tap")
     elif page=="options" and focus<2 and target.x<320:option(-1)
     else:confirm()
   return
  if ev is InputEventMouseMotion:return
 var code=0
 if ev is InputEventMouseButton:code=-ev.button_index
 elif ev is InputEventKey:
  if ev.echo:return
  code=ev.keycode
 elif ev is InputEventJoypadButton:
  pad=true
  code={JOY_BUTTON_A:-1 if page=="play" else KEY_ENTER,JOY_BUTTON_B:KEY_SPACE if page=="play" else KEY_ESCAPE,JOY_BUTTON_X:KEY_X if f else (KEY_R if enemies else KEY_F),JOY_BUTTON_Y:KEY_I,JOY_BUTTON_RIGHT_SHOULDER:-2,JOY_BUTTON_LEFT_SHOULDER:KEY_Q,JOY_BUTTON_START:KEY_ESCAPE,JOY_BUTTON_BACK:KEY_TAB,JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN,JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT,JOY_BUTTON_LEFT_STICK:KEY_B,JOY_BUTTON_RIGHT_STICK:KEY_E}.get(ev.button_index,0)
 else:return
 if not ev.pressed:
  if code in [-1,KEY_J]:
   if held:rip()
   held=false
  if code in [-2,KEY_K]:right=false;resolve()
  return
 if code==KEY_F11:meta.full=not meta.full;screen();store_meta();return
 if code==KEY_ESCAPE:back();return
 if page!="play":
  if code in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_W,KEY_S]:
   var d=1 if code in [KEY_DOWN,KEY_RIGHT,KEY_S] else -1
   if page=="crew":
    if code in [KEY_UP,KEY_DOWN,KEY_W,KEY_S]:
     focus=outfit_slot() if focus<4 and outfit_slot()>=0 else owner_slot()
    else:focus=posmod(owner_slot()+d,4)
    cue("tap")
   elif page=="options" and code in [KEY_LEFT,KEY_RIGHT]:option(d)
   else:focus=posmod(focus+d,count_menu());cue("tap")
  elif code in [KEY_ENTER,KEY_SPACE,KEY_E,KEY_J]:confirm()
  elif code==KEY_TAB and page=="map" or code==KEY_I and page=="hold":back()
  elif code==KEY_F and page=="hold" and focus<s.bag.size():select_bait(focus+1);back();save_calm()
  elif code==KEY_R and page=="end":randomize_trip()
  return
 if cd("intro"):
  if code in [KEY_SPACE,KEY_ENTER]:timer.intro=0.;timer.rise=0.
  return
 if cd("final"):
  if code in [-1,KEY_J]:held=true
  return
 if code in [KEY_1,KEY_2,KEY_3]:quick(code-KEY_1);return
 if code in [-4,-5]:rotate_chain(-1 if code==-4 else 1);return
 if code in [-1,-2] and not f and target.y>=317 and target.x>=7 and target.x<181:
  var i=int((target.x-7)/58)
  if i<s.bag.size():
   if code==-1:quick(i)
   else:select_bait(0 if pick==i+1 else i+1)
  return
 if code==-1 and not f and not enemies and s.node==0:
  for j in s.offers.size():
   if target.distance_to(prize(j))<=21:offer(j);return
 match code:
  -1,KEY_J:
   if code==KEY_J:pad=true
   if f:hook_in();held=true
   elif enemies and not right:
    held=true
    if target!=ship:aim=ship.direction_to(target)
    attack()
   elif not enemies:
    cast(target)
    if f:held=true
  -2,KEY_K:steal()
  KEY_R:rotate_chain()
  KEY_Q:surge()
  KEY_X:drop()
  KEY_B:blood_bait()
  KEY_F:cycle()
  KEY_SPACE:dash()
  KEY_E:use_action()
  KEY_TAB,KEY_I:
   if not enemies and not f:show_page("map" if code==KEY_TAB else "hold")
   else:say("先解决眼前的鱼","Finish this encounter first")
