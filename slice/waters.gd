extends Node2D
# Slice state is independent of R4. Autosaves are made at calm water only.
const Sound=preload("res://src/sounds.gd")
const SAVE="user://lantern_04.json"
const MOD_CN=["拦潮网","活索","碎礁锚","逆刃轮","共生铃","浪脊","落雷针","镜鳞","鲨牙扣","风眼","引潮石","回生绳","燕尾叉","潮轮","鲸枪","爆珠"]
const MOD_EN=["Net","Lash","Anchor","Saw","Bond","Wake","Coil","Scale","Fang","Eye","Tide","Mend","Swallow","Rotor","Lance","Pearl"]
const MOD_TEXT=["回钩扫掉飞弹，每挡一枚下钩多打 2 点","链鱼隔次不耗命，挥击横扫一片","收钩拖拽小敌，撞礁再打 12 点","回钩穿过的敌人再受 5 点伤害","链鱼每打中三次，补 1 命并放电","冲刺留浪，沿途打击敌人并清弹","电弧跳得更远。没有电也能每三钩放电","失月后镜钩强化，碎棘也会镜射","近身出钩翻倍，远处少打 2 点","每第四次出钩，把附近小敌卷向钩尖","夺招后震退周围敌人，下次震浪免费","连中八钩修船 1 格，每海区限一次","出钩时两侧各射一根飞刺，近身可全中","回钩时旋刃扫过两侧，每个目标切一次","重钩贯穿整排，距离更远，出手稍慢","钩尖折返时炸出一圈碎珠，拉开距离散射"]
const MOD_ALT=["Return erases shots. +2 next hit per shot","Wide fish sweep, half wear","Drag foes back. +12 on reef impact","Returning hook hits for 5","Every third chain hit heals fish and arcs","Dash leaves a damaging wave","Longer arcs, shock every 3rd cast","Mirror hook. Dark: +6 and mirror shards","Double at close range. -2 far","Every fourth cast pulls foes inward","Steal repels. Next wave free","8 hits unhurt repair 1 once per room","Two side darts. Hit all three up close","Broad cutting wheel on the return","Long piercing hook, slower recovery","A ring of shards bursts at the turning point"]
var blood=false
var reveal={}
var logbook=0
var prompt_axis=Vector2.UP
var snag={}
var pending_swap=-2
var draw_count=0
var surge_bank=0
var combo=0
var aimed=-1
var reef_traps=[]
func build_notes():
 var notes=[]
 if 2 in s.skills and 3 in s.skills:notes.append(tr2("穿刺碎裂","Splinter"))
 if 1 in s.skills and 2 in s.skills:notes.append(tr2("回钩放电","Arc return"))
 if 0 in s.skills and 4 in s.skills:notes.append(tr2("持盾近咬","Guard bite"))
 if 3 in s.skills and (modded(5) or 0 in s.skills):notes.append(tr2("闪避飞棘","Dash fan"))
 if 4 in s.skills and 1 in s.skills:notes.append(tr2("链鱼放电","Chain arc"))
 if modded(0) and modded(6):notes.append(tr2("拦弹蓄雷","Net coil"))
 return notes
func mod_title(i):return tr2(MOD_CN[i],MOD_EN[i])
func effect(i):return tr2(MOD_TEXT[i],MOD_ALT[i])
func modded(i):return i in s.mods
func offer(i):
 if i<0 or i>=s.offers.size():return
 var k=s.offers[i]
 s.mods.append(k);s.offers=[];cue("record");say(mod_title(k)+" · "+effect(k),mod_title(k)+" · "+effect(k),3)
 save_calm()
func prize(i):return Vector2(190+130*i,103)
func nearest_prize():
 if s.node!=0 or f or enemies:return -1
 for i in s.offers.size():
  if ship.distance_to(prize(i))<52:return i
 return -1
const SEAS=["苇灯湾","刀背海峡","星砂环礁","沉雷港","噬船沟","无月海"]
const ZONES=["Reed Bay","Razor Strait","Star Atoll","Storm Port","Maw Trench","Black Tide"]
const KINGS=["背灯侯","银帆剑王","万针球","引雷鳐","断桅鲨","吞月乌贼"]
const LORDS=["Lantern Lord","Sail King","Spine Sun","Storm Ray","Mastbreaker","Moon Squid"]
const NATIVE=[0,2,3,1,4,1]
const PATTERNS=[[2,4,8,2],[3,5,3,4],[4,9,4,3],[1,10,3,1],[5,11,5,4],[10,9,11,1,3]]
var gloom=0.
var receipt=""
var inherited=-1
var receipt_time=0.
var wake_boost=0.
func sea_name():return tr2(SEAS[s.level],ZONES[s.level])
func king(i):return tr2(KINGS[i],LORDS[i])
const MID=Vector2(320,183)
const FISH=["银梭","雷虾","盾蟹","剑鱼","刺鲀","青鲨","背灯侯","锚水母","鼓浪鳐","针鳗","飞鱼","狮子鱼","灯笼鮟鱇","皇带鱼","翻车鱼","鲸鲨"]
const EN=["Silverside","Spark prawn","Reef crab","Swordfish","Puffer","Blue shark","Lantern Lord","Medusa","Skate","Eel","Glider","Lionfish","Angler","Oarfish","Sunfish","Whale shark"]
const TINT_SAFE=[Color("a3d6ff"),Color("ffe152"),Color("5dffd1"),Color("ffb5d6"),Color("ff8353")]
const POWER=[2,1,0,2,3,4,0,1,3,2,2,3,1,2,0,4]
const SIZE=[19,12,51,140,38,213,572,1,1,1,39,47,105,436,230,774]
const LIFE=[5,5,9,7,8,10,14,1,1,1,7,8,11,14,15,19]
const TOWN=["芦花渡","碎银滩","遗舟","钳门","夜市","镜月池","断桅角","灯塔巢"]
const TOWN_EN=["Reed Wharf","Shallows","Wreck","Pincer Pass","Night Market","Moonglass","Cape","Beacon"]
const ADJ=[[1,2],[0,3],[0,3],[1,2,4],[5,6],[4,6],[4,5,7],[6]]
const SITE=[Vector2(0,0),Vector2(1,-1),Vector2(1,1),Vector2(2,0),Vector2(3,0),Vector2(4,-1),Vector2(4,1),Vector2(5,0)]
const POWER_CN=["硬壳","导电","穿刺","射棘","撕咬"]
const POWER_EN=["Guard","Spark","Pierce","Spines","Fang"]
const GEAR=["回线轮","养鱼铃","空钩刃","长柄钳","救生结","夜航灯","补船板","饵罐","潮瓶"]
const ITEMS=["Reel","Fish bell","Bare barb","Pliers","Lifeline","Deck lamp","Patch","Bait tin","Tide flask"]
const PRICE=[5,5,5,5,7,4,4,3,4]
const DESC=["回钩可再次命中，每次 3 点","链鱼隔次出击不损命","未挂鱼时出钩伤害 +4","反拉夺招快一倍","立即修复 4 格船体","失月后扩大灯光范围","修复 2 格船体","补充 2 枚普饵","恢复 1 格潮能"]
const HELP_EN=["Return hit deals 3","Chain wear every other attack","+4 hit with no fish","Steal twice as fast","Restore 4 hull now","Wider lantern radius","Heal 2","Two bait","Restore 1 tide"]
const ACTION=["命中挡下一击，冷却 5 秒","电弧跳向邻敌，单体也触电","沿钩线贯穿目标","向钩两侧射出棘刺","撕咬，残血时更强"]
const DO_EN=["Block one hit, 5s cooldown","Arc to nearby targets","Pierce along the line","Fire two spines","Bite harder at low hull"]
var snd=Sound.new()
var rng=RandomNumberGenerator.new()
var meta={"records":[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],"wins":0,"voyages":0,"music":56,"fx":70,"en":false,"shake":true,"full":false,"assist":false,"slot":{}}
var s={}
var page="title"
var previous="title"
var clock=0.0
var now=0.0
var dt=0.0
var ship=MID
var vel=Vector2.ZERO
var aim=Vector2.RIGHT
var target=MID
var course=Vector2.RIGHT
var rocks=[]
var shoals=[]
var layout_id=0
var recoil=Vector2.ZERO
var drift=Vector2.ZERO
var hook_tail=[]
var pause_hit=0.
# Paired islands, diagonal channels, banks, sheltered coves. Keep entry lanes open.
const BANKS=[
 [[129,108],[163,141],[193,161],[445,226],[479,247],[511,267]],
 [[157,124],[155,158],[153,192],[429,100],[431,134],[433,168],[445,258]],
 [[153,118],[187,117],[219,120],[345,246],[381,245],[417,247]],
 [[100,132],[195,101],[226,127],[373,240],[457,204],[534,134]],
 [[186,98],[221,99],[221,131],[440,185],[475,186],[474,220],[148,271]],
 [[92,121],[124,125],[229,257],[262,270],[455,130],[490,111],[529,113]],
 [[194,184],[164,161],[136,138],[386,102],[424,102],[426,134],[484,263]],
 [[124,249],[149,274],[238,113],[371,119],[479,110],[492,144],[506,178]]]
func terrain(q):
 rocks=[];shoals=[]
 layout_id=(int(q.rolled)+s.node*3+s.level)%BANKS.size()
 var mirror=int(q.rolled/11)%2==1
 if s.node==7:
  rocks=[[Vector2(164,220),Vector2(480,122)],[Vector2(167,114),Vector2(465,242)],[Vector2(145,145),Vector2(465,136),Vector2(361,250)],[Vector2(206,96),Vector2(490,200),Vector2(187,267)],[Vector2(169,110),Vector2(430,248)],[Vector2(129,228),Vector2(506,245),Vector2(201,85)]][s.level]
  return
 if s.node not in [0,2,4,5,12]:
  if pools:pools[0]=[Vector2(410,161),Vector2(369,214),Vector2(350,132),Vector2(424,196)][layout_id%4]
  if pools.size()>1:pools[1]=[Vector2(193,222),Vector2(202,146),Vector2(159,180),Vector2(206,250)][layout_id%4]
 var offset=Vector2(int(q.rolled)%17-8,int(q.rolled/23)%13-6)
 for v in BANKS[layout_id]:
  var pos=Vector2(640-v[0] if mirror else v[0],v[1])+offset
  if pos.distance_to(ship)<81 or pos.distance_to(Vector2(380,184))<51:continue
  if pools.any(func(pool):return Geometry2D.get_closest_point_to_segment(pos,ship,pool).distance_to(pos)<42):continue
  if s.node==0 and (pos.y<144 or pos.distance_to(Vector2(183,235))<63):continue
  if exits().any(func(n):return pos.distance_to(gate(n))<69):continue
  rocks.append(pos)
 if rocks.size()<2:rocks.append_array([Vector2(112,127),Vector2(529,245)])
 if s.node not in [0,2,4] and rocks.size()>3:
  shoals.append(rocks.pop_back())

var pools=[]
var enemies=[]
var bullets=[]
var motes=[]
var f={}
var hook={}
var pull={}
var pick=0
var timer={}
var msg=""
var note=""
var last=""
var from_hit=MID
var flash=0.0
var space=false
var held=false
var right=false
var focus=0
var test=false
var chain_pos=MID
var pending={}
var final_pull=0.
var final_landed=false
var shield=false
var fresh=[]
var serial=0
var hint_time=0.
var half=false
var boss_mode=false
var earned=0
var entry=0.
var wind=0.
var last_attack=-1
var hold_gate=-1
var wake=[]
var notice_time=0.
var won=false
var trigger=0.
var shake=0.
var freepass=false
var crossing=-1
var pad=false
var bind={}
func tr2(c,e):return e if meta.en else c
func namefish(k):return king(s.level) if k==6 and s else tr2(FISH[k],EN[k])
func power(t):return POWER_EN[t] if meta.en else POWER_CN[t]
func port(k):
 if k>=8:return tr2("深水","Deep")
 if k==7:return king(s.level)
 if k==5 and s.moon:return tr2("暗流","Rift")
 return TOWN_EN[k] if meta.en else TOWN[k]
func item(k):return ITEMS[k] if meta.en else GEAR[k]
func chain():
 if not s or s.chain<0 or s.chain>=s.bag.size():return {}
 return s.bag[s.chain]
signal sound_cued(key)
func cue(k):
 if test:sound_cued.emit(k)
 if not test:snd.play(k)
func say(c,e,life=2.0):
 msg=tr2(c,e);notice_time=life
func cd(k):return timer.get(k,0.)>0.
func fx(p,kind,col,t=.32,to=Vector2.ZERO,word=""):
 motes.append({"p":p,"k":kind,"color":col,"t":t,"life":t,"end":to,"word":word})
 if motes.size()>72:motes.pop_front()
func hitstop(z):
 if meta.shake:shake=maxf(shake,z)
func _exit_tree():
 if is_instance_valid(snd):
  snd.music_slot.stop();snd.sea_slot.stop()
  snd.music_slot.stream=null;snd.sea_slot.stream=null
  for player in snd.players:
   if is_instance_valid(player):player.stop();player.stream=null
  snd.tracks.clear()
func store_meta():
 if test:return
 var file=FileAccess.open(SAVE+".tmp",FileAccess.WRITE)
 if file:
  file.store_string(JSON.stringify(meta));file.close()
  if FileAccess.file_exists(SAVE):DirAccess.copy_absolute(ProjectSettings.globalize_path(SAVE),ProjectSettings.globalize_path(SAVE+".bak"))
  DirAccess.rename_absolute(ProjectSettings.globalize_path(SAVE+".tmp"),ProjectSettings.globalize_path(SAVE))
func load_meta():
 for suffix in ["",".bak"]:
  if not FileAccess.file_exists(SAVE+suffix):continue
  var value=JSON.parse_string(FileAccess.get_file_as_string(SAVE+suffix))
  if value is Dictionary and value.has("records") and value.records.size()==18:
   meta.merge(value,true);break
func save_calm():
 if s and not enemies and not f and not pending and page in ["play","shop","hold"]:
  s.selection=pick
  s.blood=blood;meta.slot=s.duplicate(true);store_meta()
func route_key(n):return str(int(n))
func room():
 return s.rooms[route_key(s.node)]
func crew_id():
 return clampi(int(s.get("crew",0) if s and page!="title" else meta.get("crew",0)),0,7)
func outfit_open(i):
 if i in [0,1,4,5]:return true
 if i in [2,6,7]:return meta.records.filter(func(cm):return cm>0).size()>={2:6,6:4,7:8}[i]
 return meta.records.slice(6,12).any(func(cm):return cm>0)
func trip(k):
 won=false;shield=false;final_landed=false;final_pull=0.
 rng.seed=k
 s={"crew":int(meta.get("crew",0)),"mods":[],"offers":[],"level":0,"selection":0,"seed":k,"hp":4,"bait":3,"chain":-1,"bag":[],"tide":1,"gold":0,"skills":[],"gear":[],"moon":false,"node":0,"rooms":{},"shop":[],"catch":0,"steals":0,"flip":rng.randi_range(0,1),"start":0,"uid":0,"lamp":false,"phase":0,"fast":false}
 pick=0;blood=false;gloom=0.;meta.voyages+=1
 build_sea()
func build_sea():
 rng.seed=int(s.seed)+s.level*91009
 var stock=[]
 for i in 12:
  if not modded(i):stock.append(i)
 # Preserve world RNG consumption and legacy save IDs.
 if s.level==0:stock=[12,13,14,15]
 s.offers=[]
 for j in 3:
  var id=stock[rng.randi_range(0,stock.size()-1)]
  stock.erase(id);s.offers.append(id)
 s.flip=rng.randi_range(0,1);s.rooms={};s.shop=[]
 var items=[0,1,2,3,4,5]
 for owned in s.gear:items.erase(owned)
 if s.moon==false and s.level==0:items.erase(5)
 while s.shop.size()<3 and items:
  s.shop.append(items.pop_at(rng.randi_range(0,items.size()-1)))
 while s.shop.size()<3:s.shop.append(6+s.shop.size())
 if s.level==0 and 7 not in s.shop:s.shop[2]=7
 var cells=archipelago()
 for n in cells.size():
  var ids=[]
  match n:
   0:ids=[0,1] if not s.level else [rng.randi_range(0,1)]
   1:ids=[rng.randi_range(2,4),rng.randi_range(1,3)]
   3:ids=[[2,3,4,4,5,5][s.level],rng.randi_range(2,5)]
   5:ids=[7] if not s.moon else [rng.randi_range(3,5)]
   6:ids=[rng.randi_range(3,5),rng.randi_range(2,5)]
   7:ids=[6]
   _:if n!=2 and n!=4:ids=[rng.randi_range(0,5),rng.randi_range(0,5)]
  if n==12 and not s.get("vortex",false):ids=[7]
  s.rooms[str(n)]={"xy":[cells[n].x,cells[n].y],"reef":rng.randi_range(0,3),"pack":rng.randi_range(0,3),"stash":n>=8 and rng.randf()<.18,"list":ids,"taken":false,"seen":false,"rolled":rng.randi_range(1,999999),"layout":rng.randi_range(0,2)}
 enter(0)
func archipelago():
 # Random expanding frontier, farthest reachable cell is reserved for the sea lord.
 var cells=[Vector2(1,2)]
 var front=[Vector2(1,1),Vector2(1,3),Vector2(2,2),Vector2(0,2)]
 for i in 12+s.level:
  var cell=front.pop_at(rng.randi_range(0,front.size()-1))
  cells.append(cell)
  for v in [Vector2.RIGHT,Vector2.LEFT,Vector2.UP,Vector2.DOWN]:
   var q=cell+v
   if q.x>=0 and q.x<=6 and q.y>=0 and q.y<=4 and q not in cells and q not in front:front.append(q)
 var dist={cells[0]:0}
 var queue=[cells[0]]
 var far=cells[0]
 while queue:
  var a=queue.pop_front()
  for b in cells:
   if not dist.has(b) and a.distance_to(b)==1:
    dist[b]=dist[a]+1;queue.append(b);far=b
 var dest=cells.find(far)
 cells[dest]=cells[7];cells[7]=far
 return cells
func randomize_trip():
 trip(int(Time.get_unix_time_from_system())%10000000+int(meta.voyages)*31)
func resume_trip():
 s=meta.slot.duplicate(true)
 blood=s.get("blood",false);pick=int(s.selection);gloom=float(s.moon)
 for key in ["level","node","hp","seed","bait","chain","tide","gold","flip","catch","steals","phase"]:s[key]=int(s[key])
 for arr in [s.mods,s.offers,s.gear,s.shop,s.skills]:
  for j in arr.size():arr[j]=int(arr[j])
 for a in s.bag:
  for key in ["id","hp","max","cm","extra","rank","uses","gen"]:a[key]=int(a[key])
 for a in s.rooms.values():
  if a.has("sold"):
   for j in a.sold.size():a.sold[j]=int(a.sold[j])
  a.layout=int(a.layout);a.reef=int(a.reef);a.pack=int(a.pack)
  for j in a.list.size():a.list[j]=int(a.list[j])
 if s.get("pending_pass",false):
  page="pass";focus=0;return
 if s.chain==pick-1:s.chain=-1
 enter(s.node)
func enter(n):
 s.node=n
 snag={};pending_swap=-2;aimed=-1;reef_traps=[];draw_count=0;surge_bank=0;combo=0
 reveal={};s.phase=int(n>=4)
 var q=room()
 rng.seed=int(q.rolled)
 ship=Vector2(270,192)
 vel=Vector2.ZERO;aim=Vector2.RIGHT
 chain_pos=ship-Vector2(30,0)
 enemies=[];bullets=[];motes=[];wake=[];timer={};pull={};hook={};f={};pending={};fresh=[]
 if pick>s.bag.size():pick=0
 focus=0;receipt_time=0.;shield=false;msg="";note="";entry=1.9;notice_time=0.;now=0.;wind=0.
 trigger=0.;shake=0.;flash=0.;last="";held=false;right=false;boss_mode=false;half=false;hold_gate=-1;freepass=false
 page="play"
 pools=[Vector2(373,164),Vector2(183,235)]
 if q.list.size()==1:pools=[Vector2(375,169)]
 if n==5:pools=[Vector2(401,152)]
 if not q.list:pools=[]
 terrain(q)
 pause_hit=0.;drift=Vector2.ZERO;recoil=Vector2.ZERO;hook_tail=[]
 q.seen=true
 if n==4:s.lamp=true
 save_calm()
func grid(n):
 var a=s.rooms[str(n)].xy
 return Vector2(a[0],a[1])
func gate(n):
 var v=grid(n)-grid(s.node)
 return Vector2(320+v.x*273,183+v.y*113)
func exits():
 var result=[]
 for i in s.rooms.size():
  if grid(i).distance_to(grid(s.node))==1:result.append(i)
 return result
func marked(n):
 var q=s.rooms[str(n)]
 return q.seen and ((n==0 and s.offers.size()>0) or (n==2 and not q.taken) or (q.stash and not q.taken))
func near_gate():
 for n in exits():
  if ship.distance_to(gate(n))<49:return n
 return -1
func travel(n):
 if enemies or f or n not in exits() or page not in ["play","map","cross"]:return
 var d=grid(n)-grid(s.node)
 enter(n);timer.port=.8;cue("in")
 ship=clamp_sea(Vector2(270,192)-d*22);chain_pos=ship
func clamp_sea(p,rad=16.0):
 p=p.clamp(Vector2(32,66),Vector2(608,300))
 for a in rocks+shoals:
  if a.distance_to(p)<rad+16:p=a+((p-a).normalized() if a!=p else Vector2.DOWN)*(rad+16)
 return p
func blocked(a,b):
 for z in rocks:
  if z.distance_to(Geometry2D.get_closest_point_to_segment(z,a,b))<15:return true
 return false
func unlock(id,cm):
 var better=meta.records[id]<cm
 meta.records[id]=max(cm,meta.records[id])
 if better:fresh.append(id)
 return better
func use_action():
 if page!="play" or enemies or f:return
 var n=near_gate()
 if nearest_prize()>=0 and (n<0 or ship.distance_to(prize(nearest_prize()))<ship.distance_to(gate(n))):offer(nearest_prize());return
 if n>=0:travel(n);return
 if room().stash and not room().taken:
  room().taken=true;s.bait+=1;s.gold+=1;cue("record");say("+1 饵    +1 金","+1 bait    +1 gold");save_calm();return
 if s.node==4:
  focus=0;page="shop";cue("open")
 elif s.node==2 and not room().taken:
  focus=0;page="wreck";cue("open")
 elif s.node==0 and s.offers:say("靠近漂浮的装备再按 E","Sail to a relic and press E")
func salvage():
 if room().taken:return
 if focus==1 and s.hp>=9:cue("loss");return
 if focus==0:s.bait+=2
 elif focus==1:s.hp=mini(9,s.hp+2)
 else:s.gold+=2
 room().taken=true;page="play";cue("record");save_calm()
func assign(i):
 if i<0 or i>=s.bag.size():return
 s.chain=i if s.chain!=i else -1
 if pick==i+1:pick=0
 chain_pos=ship;cue("in");save_calm()
func select_bait(slot):
 if f or enemies or slot<0 or slot>s.bag.size():return
 pick=slot;blood=false
 if pick>0 and s.chain==pick-1:
  s.chain=-1;pending_swap=-2;timer.chain=0.
 save_calm()
func quick(i):
 if i<0 or i>=s.bag.size() or pull:return
 if f:
  say("先收完这一竿","Finish the cast");return
 if cd("chain"):
  pending_swap=i;return
 assign(i)
func rotate_chain(direction=1):
 if not s.bag:return
 var idx=pending_swap if pending_swap>=0 else s.chain
 quick(posmod(idx+direction,s.bag.size()) if idx>=0 else 0)
func eat(i):
 s.bag.remove_at(i)
 if s.chain==i:s.chain=-1
 elif s.chain>i:s.chain-=1
 if pick==i+1:pick=0
 elif pick>i+1:pick-=1
 if pending_swap==i:pending_swap=-2
 elif pending_swap>i:pending_swap-=1
func buy(j):
 if j>=s.shop.size():return
 var id=s.shop[j]
 if id in s.gear or id in room().get("sold",[]) or s.gold<PRICE[id] or (id in [4,6] and s.hp>=9) or (id==8 and s.tide==3):
  cue("loss");return
 s.gold-=PRICE[id]
 if id<6:s.gear.append(id)
 else:
  if not room().has("sold"):room().sold=[]
  room().sold.append(id)
 if id in [4,6]:s.hp=mini(9,s.hp+(4 if id==4 else 2))
 if id==7:s.bait+=2
 if id==8:s.tide+=1
 cue("record");save_calm()
func quality(a):return 2 if a.hp*10>=a.max*7 else (1 if a.hp*10>=a.max*3 else 0)
# One resolver serves the hold preview, bait selector and actual cast.
func next_traits(a):
 var traits=[]
 for value in a.get("genes",[])+[a.extra,POWER[a.id]]:
  if int(value)>=0 and int(value) not in traits:traits.append(int(value))
 if traits.size()>2:traits=[traits[0],traits.back()]
 var stage=int(a.get("lineage",0))+1
 if stage>3 and stage%2==0:traits.reverse()
 return traits
func trait_names(a):
 var words=[]
 for gene in next_traits(a):words.append(power(gene))
 return " + ".join(words)
func grade():
 if blood:return 3
 if not pick:return 0
 return clampi(s.bag[pick-1].get("gen",1)-(1 if quality(s.bag[pick-1])==0 else 0),1,3)
func blood_bait():
 if f or enemies:return
 if not blood and s.hp<=2:say("至少保留 1 格船体","Keep 1 hull");return
 blood=not blood;pick=0;cue("chomp" if blood else "tap");save_calm()
func bait_name():
 if blood:return tr2("血饵 III","Blood III")
 if pick>0:return namefish(s.bag[pick-1].id)+" "+["","I","II","III"][grade()]
 return tr2("普饵","Bait")+" ×"+str(s.bait) if s.bait else tr2("空钩","Bare")
func pool_for(tier,habitat):
 var base=[[0,1,2,3,4,10],[2,3,4,5,10,11,12],[5,11,12,13,14],[12,13,14,15]][tier]
 var habitat_ids=[[0,1,2,4,10,11,14,15],[0,1,3,5,10,13,15],[1,2,4,11,12,14,15],[0,3,5,10,12,13,15]][habitat]
 return base.filter(func(k):return k in habitat_ids)
func cycle():
 if f or enemies:return
 select_bait((pick+1)%(s.bag.size()+1));cue("tap")
 if pick:
  var a=s.bag[pick-1]
  say(namefish(a.id)+"  →  "+trait_names(a)+" · 咬实消耗",namefish(a.id)+"  →  "+trait_names(a)+" · spent on bite")
func cast(p):
 if f or enemies or not pools:
  if not f:attack()
  return
 var i=0
 if pools.size()>1 and pools[1].distance_to(p)<pools[0].distance_to(p):i=1
 var pt=pools[i]
 if ship.distance_to(pt)>259 or blocked(ship,pt):
  say("靠近水纹，绕开礁石","Move closer, clear the reef");return
 var id=room().list[i]
 var extra=-1
 var rank=1
 var tier=grade()
 var lineage=0
 var genes=[]
 if blood:
  if s.hp<=2:say("船体不足","Not enough hull");return
  extra=4;rank=3;genes=[4]
 elif pick:
  var a=s.bag[pick-1]
  lineage=int(a.get("lineage",0))+1
  rank=quality(a)+tier-1
  genes=next_traits(a)
  extra=int(genes[0])
  rank+=clampi(lineage-3,0,3)
 if id not in [6,7] and (tier>0 or s.node>=8):
  var pool=pool_for(tier,room().reef)
  id=pool[rng.randi_range(0,pool.size()-1)]
 var weight=.66+rng.randf()*.68+tier*.12
 if rng.randf()<.075+tier*.045:weight+=rng.randf_range(.62,1.32)
 if not blood and not pick and not s.bait and id!=6:
  say("F 选鱼 · B 血饵 · 海主可空钩","No bait · F for live bait or head to the boss");return
 f={"lineage":lineage,"blood":blood,"tier":tier,"genes":genes,"weight":weight,"id":id,"i":i,"center":pt,"p":pt,"t":0.,"mode":"fly","T":37.,"prog":0.,"hi":0.,"lo":0.,"extra":extra,"rank":rank,"turn":0,"debt":0.,"next":rng.randf_range(.88,1.48),"side":0.,"breach":false,"wear":0.,"ang":(pt-ship).angle(),"kind":0,"locked":false}
 hook={};cue("cast")
func hook_in():
 if not f or f.mode!="bite":return
 receipt=("-1 "+namefish(s.bag[pick-1].id)+"   "+str(s.bag[pick-1].cm)+" cm") if pick else (tr2("普饵 ","Bait ")+str(s.bait)+" > "+str(s.bait-1) if s.bait else tr2("空钩","Bare"))
 inherited=f.extra;receipt_time=2.
 if f.blood:
  s.hp-=2;blood=false;receipt=tr2("血饵  -2","Blood -2");cue("hurt");fx(ship,1,Color("ff6856"))
 elif pick:
  fx(chain_pos if s.chain==pick-1 else ship,0,TINT_SAFE[f.extra],.48,f.p);eat(pick-1)
 elif s.bait>0:s.bait-=1
 f.mode="fight";f.t=0.;held=true
 if f.weight>1.5:cue("dive")
 f.kind=1;cue("chomp")
 if f.extra>=0:
  timer.transfer=1.05;cue("gulp");fx(f.p,1,Color("69f7ff"),.5)
  var traits=[]
  for gene in f.genes:traits.append(power(int(gene)))
  var names=" + ".join(traits)
  say("吞饵  →  "+names+("  ·  返潮" if f.lineage>=4 else ""),"Inherits  "+names+("  + Echo" if f.lineage>=4 else ""),2.)
func drop(reason=""):
 if not f:return
 var old=f;f={};held=false;cue("snap")
 if old.breach and old.id>=2 and old.id!=7:
  room().list.remove_at(old.i);pools.remove_at(old.i)
  spawn(old.id,old.p,old.extra,old.rank)
  feed_enemy(enemies.back(),old)
  say(namefish(old.id)+" 调头反扑！",namefish(old.id)+" joins the fight!")
 elif old.mode=="fight":
  say(reason if reason else "已放弃 · 饵不退还","Lost catch · bait spent")
 else:say("松钩 · 饵还在","Bait kept")
 save_calm()
func feed_enemy(e,old):
 e.genes=old.genes.duplicate()
 e.growth=old.tier
 e.lineage=old.get("lineage",0)
 if old.blood:e.hp+=16;e.max+=16
func progress_fish():
 if not f:return
 f.t+=dt
 if f.mode=="fly":
  if f.t>.26:f.mode="wait";cue("in")
  return
 if f.mode=="wait":
  if f.t>=f.next:
   f.mode="bite";f.t=0.;cue("bite");fx(f.p,1,Color("ffda60"))
  return
 if f.mode=="bite":
  if held and f.t>=.18:hook_in();return
  if f.t>1.18+(0.6 if meta.assist else 0.):
   f={};say("漂沉再按一次左键 · 没有损失饵","Click again when it dips · bait kept")
  return
 var k=f.id
 var pace=[1.35,1.56,2.4,1.8,2.15,1.68,2.35,2.9,1.,1.,1.4,1.91,2.23,1.51,2.54,1.89][k]
 if k==6:pace=[2.35,1.58,2.52,1.83,1.44,2.08][s.level]
 pace*=clampf(1.05-.08*(f.weight-1),.85,1.1)
 var beat=fmod(f.t,pace)/pace
 var rush=beat>.63 and k!=0
 var anchored=k in [2,14] or (k==6 and s.level in [0,3,5])
 var side=anchored and beat>.34 and beat<.65 and f.prog<76
 f.kind=2 if side else (0 if rush else (3 if beat>.48 and k else 1))
 if beat<.2:f.locked=false
 var dir=(f.p-ship).normalized()
 if not side:prompt_axis=Vector2.UP if absf(dir.x)>=absf(dir.y) else Vector2.RIGHT
 f.side+=vel.dot(prompt_axis)*dt
 if not side:f.side=0.
 if side and absf(f.side)>19 and not f.locked:
  f.locked=true;f.turn+=1;f.prog+=10;cue("lockon")
 var rate=((-9 if held else -32) if k==0 else ((46 if held else -31) if rush else (17 if held else -31)))
 if k==0 and held:rate=11+4*sin(f.t*4)
 if held and k>0:rate+=maxf(0,f.weight-1)*5
 if side and not f.locked and held:rate=34
 if (k==4 or (k==6 and s.level==2)) and rush and held:rate=65
 f.T=clampf(f.T+rate*dt*(.76 if meta.assist else 1.),0,100)
 f.hi=f.hi+dt if f.T>=99.99 else 0.
 f.lo=f.lo+dt if f.T<=.01 else 0.
 if f.t>18 and anchored and f.turn==0:
  drop("抓底时按提示移船");return
 if f.hi>.45 or f.lo>.78:
  drop("线断了 · 外冲时松手" if f.hi else "线松脱了 · 及时收线");return
 if held and f.T>12 and f.T<86 and (not side or f.locked):
  f.prog+=dt*[39,26,21,23,22,19,17,15,1,1,27,22,20,20,18,17][k]/clampf(.88+f.weight*.12,.91,1.26)*(.22 if rush else 1.)
  if not cd("tick"):cue("ratchet");timer.tick=.24
 if f.T>86:f.debt=minf(3,f.debt+dt*1.8)
 if f.T>84 and not cd("strain"):cue("strain");timer.strain=.68
 if blocked(ship,f.p):f.wear+=dt
 else:f.wear=maxf(0,f.wear-dt*2)
 if f.wear>1.35:drop("礁石磨断了线");return
 f.ang+=sin(f.t*4.5)*dt*(1.9 if k==5 or (k==6 and s.level in [1,4]) else .65)
 f.p=f.p.move_toward(ship+Vector2.from_angle(f.ang)*(132-f.prog*1.1),dt*142.).clamp(Vector2(24,56),Vector2(616,295))
 if anchored and f.turn==0:f.prog=minf(f.prog,39)
 if f.prog>=44 and not f.breach:
  f.breach=true;cue("splash");fx(f.p,1,Color("fff7da"),.56)
  if k==6:
   say(king(s.level)+" · 收满可破甲，X 放线开战","Land to break armor · X to fight")
  elif k>=2 and k!=7:
   var teams=[[3,7,4,9],[2,8,3,7],[4,9,2,8],[5,7,8,4]]
   var team=teams[(room().pack+k+f.tier)%4]
   for j in mini(4,1+int(s.level>=1 or s.node>=6)+int(s.level>=3)+int(s.level>=5 or f.tier>=2)):
    var spot=[Vector2(501,219),Vector2(118,101),Vector2(126,262),Vector2(480,95)][j]
    spawn(team[j],clamp_sea(spot))
    enemies.back().t+=j*.21
 if f.prog>=100:
  if k==6:
   room().list.remove_at(f.i);pools.remove_at(f.i)
   spawn(6,f.p,f.extra,f.rank);feed_enemy(enemies.back(),f);enemies.back().hp-=28
   f={};held=false
  else:land()
func land():
 var k=f.id
 if k==7 and s.node==12:
  s.vortex=true;cue("wave");say("潮眼上钩 · 出钩卷住小敌","Whirlpool · hooks pull prey",3.)
 elif k==7:
  timer.moon_lift=1.1;receipt_time=4.;s.moon=true;s.moon_gift=f.extra;cue("steal");say("银路熄灭 · 回程多一道镜钩","Moonlight taken · mirror on return",3.)
 else:
  var cm=roundi(SIZE[k]*f.weight)
  s.catch+=1
  var record=unlock(k if k<6 else k+2,cm)
  var maxlife=LIFE[k]+f.tier*2+int(f.weight*2)+(4 if f.blood else 0)+(3 if f.extra==POWER[k] else 0)
  s.uid=int(s.get("uid",0))+1
  var a={"lineage":f.get("lineage",0),"gen":mini(3,f.tier+1),"genes":f.genes,"weight":f.weight,"uid":s.uid,"id":k,"hp":maxlife-int(f.debt),"max":maxlife,"extra":f.extra,"rank":f.rank,"cm":cm,"uses":0}
  reveal={"a":a,"record":record};timer.reveal=2.15
  if s.bag.size()<3:
   s.bag.append(a)
   if s.chain<0 or a.extra>=0:
    s.chain=s.bag.size()-1;chain_pos=f.p
  else:pending=a
  var label=tr2("入舱 · 数字键换链","Hold · I equip") if chain()!=a else tr2("已上链","Equipped")
  if pending:label=tr2("舱满 · 选替换","Hold full")
  say(namefish(k)+"  "+str(cm)+" cm   "+label,namefish(k)+"  "+str(cm)+" cm   "+label,2.5)
  cue("trophy" if f.weight>1.55 else ("record" if record else "catch"))
  if k>=2:
   if s.tide<3:fx(ship,2,Color("70f9df"),.92,Vector2.ZERO,tr2("潮能 +1","Tide +1"))
   s.tide=mini(3,s.tide+1)
 room().list.remove_at(f.i);pools.remove_at(f.i)
 fx(f.p,1,Color("ffd267"),.62)
 f={};held=false
 if not enemies:finish_room(k>=2 and k!=7)
func finish_room(fought=true):
 bullets=[];hook={};pull={};held=false;snag={}
 if fought:
  var amt=1
  s.gold+=amt
  say("水域平静  +%d 金"%amt,"Clear  +%d gold"%amt)
 if pending:page="replace";focus=0
 else:save_calm()
func attack():pass
func spawn(_k,_p,_extra=-1,_rank=1):pass
