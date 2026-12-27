extends "sea_view.gd"
const Sound=preload("sounds.gd")
var sound=Sound.new()
var buttons=[]
var focus=0
var leaf=0
var slot=0
const NARRATIVE=[
	["缃 · 断桅","小时候这座风车只照得见船。","你再看，水下有道影子，上面没有船。"],
	["缃 · 借招","你钓走的是它刚才那一下。","再看，它已经做不出来了。"],
	["阿迟 · 守灯","灯灭后，虾群会把回家的路照亮。","你想把光带在身边，还是留给海上别的船？"],
	["墨禾 · 芦苇湾","蟹钳里夹着风车的铜针。","风车转过半圈，东边露出了一排引雷塔。"],
	["墨禾 · 红礁滩","断桥的碎镜上刻着一道长钩痕。","月亮也许早就被谁钓过一次。"],
	["缃 · 鸣雷岬","双鳍暗下去，两座塔却还对着海底闪。","它们在回应同一条裂缝。"],
	["阿迟 · 沉月海","乌王吐出了失落的星盘。","北边的冰层下面，有人在敲钟。"],
	["墨禾 · 碎冰湾","听。冻钟里每一声木响，都和你的船吻合。","可这信号，是从你还没去过的星坠渊传来的。"],
	["阿迟 · 星坠渊","巨鲸躯壳里睡着失踪的灯芯。","你愿意让谁来照亮下一条航道？"],
	["自己 · 无风处","风车下那条空船影是你自己。","你从那条还没走过的航线上，先回来了。"]]
var port="port"
var back_to="port"
var tip=""
var ttl=0.0
var list=[]
var pad=false
var selected=-1
var waiting=false
var test_path=""
var restart=0.0
var armed=""
const BINDS=[KEY_W,KEY_S,KEY_A,KEY_D,KEY_SPACE,KEY_E,KEY_X,KEY_Q,KEY_F,KEY_I,KEY_B,KEY_R,KEY_T,KEY_TAB,KEY_1,KEY_2,KEY_3,KEY_SHIFT]
const ACTIONS=["上移","下移","左移","右移","闪避","调查","脱钩","破浪","选饵","鱼舱","装备","快捷钩","快夺","海图","锚","鱼链","装备","强拉"]
var recording=-1
var revert=0.0
var original={}
var details=0
var saved_leaf=0
func binding(k):
	return home.opt.keys.get(k,k)
func mapped(k):
	for a in BINDS:
		if binding(a)==k: return a
	return 0 if k in BINDS else k
func key_down(k):
	return Input.is_key_pressed(binding(k))

var config_path="user://tides_settings.cfg"
var slide=0
var erase_slot=-1

func path(i):
	return test_path if test_path else "user://tides_R1_%d.save"%i

func _ready():
	get_tree().auto_accept_quit=false
	add_child(sound)
	Input.joy_connection_changed.connect(func(_device,on):
		if not on and page=="sea": go("pause"))
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	home=H.new()
	var cfg=ConfigFile.new()
	if cfg.load(config_path)==OK:
		home.opt.merge(cfg.get_value("r1","options",{}),true)
		slot=cfg.get_value("r1","slot",0)
	apply_options()
	queue_redraw()

func apply_options():
	english=home.opt.en
	font_size=home.opt.font
	sound.muted=home.opt.quiet
	if DisplayServer.get_name()!="headless":
		get_window().mode=Window.MODE_FULLSCREEN if home.opt.full else Window.MODE_WINDOWED
	var cfg=ConfigFile.new()
	resize()
	cfg.set_value("r1","options",original if revert>0 else home.opt)
	cfg.set_value("r1","slot",slot)
	cfg.save(config_path)

func toast(t):
	tip=t
	ttl=2.3

func go(dst):
	page=dst
	buttons.clear()
	focus=0
	leaf=0
	armed=""
	ttl=0
	if v: v.held=false
	queue_redraw()

func btn(x,y,w,title,action,hot=false,disabled=false):
	var rect=Rect2(x,y,w,24)
	var hov=(rect.has_point(get_local_mouse_position()) and not pad) or (pad and buttons.size()==focus)
	var c=Color("314657") if disabled else (PAPER if hov else (GOLD if hot else Color("22435a")))
	box(x-1,y-1,w+2,27,INK)
	box(x,y,w,24,c)
	box(x,y+23,w,2,c.darkened(.24))
	box(x,y,w,1,c.lightened(.18))
	if hov or hot:
		box(x+3,y+8,2,8,INK)
		box(x+6,y+10,2,4,INK)
	label(title,x+w*.5,y+17,FADE if disabled else (INK if hov or hot else PAPER),true)
	if not disabled: buttons.append([rect,action])

func panel(title,back=true):
	box(0,0,640,360,Color("07152ac8"))
	box(28,19,584,322,INK)
	draw_rect(Rect2(31,22,578,316),Color("4a7680"),false)
	label(title,49,49,GOLD,false,18)
	label("%d 金"%home.d.coins,430,48,GOLD)
	if back: btn(516,31,76,"返回","back")
	seg(Vector2(49,62),Vector2(591,62),Color("406178"))

func pages(total,n):
	if total<=n: return
	btn(46,299,62,"<","prev")
	label("%d / %d"%[leaf+1,ceili(float(total)/n)],140,316,FADE,true)
	btn(177,299,62,">","next")

func start(i,old=false):
	var opts=home.opt
	slot=i
	home=H.new(path(i))
	home.opt=opts
	apply_options()
	if home.error:
		toast("存档异常 · 已阻止覆盖")
		return
	if home.s:
		launch(true)
	elif FileAccess.file_exists(home.file): go("story" if home.d.stories else ("ending" if home.d.story else "port"))
	elif old and home.migrate(): go("port")
	elif home.sail(0): launch()
	else: toast("无法保存")

func launch(resume=false):
	v=Voyage.new(home)
	v.cue.connect(on_audio)
	pointer=Vector2(390,162)
	go("sea")
	if resume: restart=3.0
	sound.play("open")

func finish_port(lost=false):
	v=null
	go("lost" if lost else ("story" if home.d.stories else ("ending" if home.d.story else "port")))
	sound.play("loss" if lost else "victory")

func display_mode():
	panel("显示设置")
	var o=home.opt
	for i in 3:
		var res=[Vector2i(1280,720),Vector2i(1600,900),Vector2i(1920,1080)][i]
		btn(56+i*180,84,168,str(res.x)+" × "+str(res.y),"res"+str(i),o.res==i)
	btn(56,131,244,"VSync   "+("开" if o.vsync else "关"),"vsync")
	btn(315,131,249,"FPS   "+str(o.fps),"fps")
	btn(56,172,244,"全屏   "+("开" if o.full else "关"),"full")
	btn(315,172,249,"震动   "+("开" if o.rumble else "关"),"rumble")
	btn(56,213,244,"收线   "+("切换" if o.toggle else "按住"),"toggle")
	btn(315,213,249,"UI  "+str(o.font)+" px","large")
	if revert>0: btn(56,270,508,"确认 "+str(ceili(revert)),"acceptDisplay",true)

func resize():
	if DisplayServer.get_name()=="headless": return
	var o=home.opt
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if o.vsync else DisplayServer.VSYNC_DISABLED)
	Engine.max_fps=o.fps
	if not o.full:
		var extent=DisplayServer.screen_get_usable_rect()
		var want=[Vector2i(1280,720),Vector2i(1600,900),Vector2i(1920,1080)][o.res]
		get_window().size=want.min(extent.size-Vector2i(10,48))
		get_window().position=extent.position+(extent.size-get_window().size)/2

func on_audio(k):
	sound.play(k)
	if home.opt.rumble and pad and k in ["bite","hurt","catch","snap"]:
		Input.start_joy_vibration(0,.35,.55,.16)

func book_trait(i):
	return H.trait_name(i)

func log_detail():
	var d=home.d
	var id=details
	panel(H.NAMES[id] if d.seen[id] else "未知猎物")
	if d.seen[id]: species(Vector2(82,110),id)
	else: sparkle(82,110,GOLD)
	var location=H.SEA[int(id/8)] if id<48 else H.SEA[id-48 if id<54 else 0]
	label(location,119,108,TEAL)
	if d.seen[id]:
		label("%d cm    ×%d"%( [d.best[id],d.seen[id]]),310,108)
		label(H.trait_name(id),58,154,GOLD)
		if id<48:
			label("金冠" if d.crowns[id] else str(ceili(H.cm(id)*1.16))+" cm",449,154,FADE)
			if H.tier(id)==1:
				for j in 3:
					if j==id%8-3: continue
					var b=id-id%8+j
					label(("？" if not d.seen[b] else H.NAMES[b])+"   →   "+Voyage.INHERIT[j]+" · "+H.trait_name(id),60,178+j*26)
			elif H.tier(id)==2:
				label(H.LARGE[H.rhythm(id)-9]+"  ·  "+["侧向截击","绕开礁角","盯住气泡","制动稳住"][H.rhythm(id)-9],58,205)
			else: label(H.BITE[id%8],58,205)
			if d.captures.has(id):
				var last=d.captures[id]
				label(H.RODS[last[2]]+" / "+H.SHIPS[last[3]]+"   #"+str(last[1]),58,265,FADE)
	else: label("发现踪迹",57,151)
	if id<48 and (d.clue[id] or d.seen[id]): btn(360,270,193,"取消" if d.track==id else "追踪","track"+str(id),d.track==id)

func draw_title():
	box(0,0,640,35,Color("0d1e36c8"))
	label("HOOK  THE  IMPOSSIBLE",22,23,GOLD)
	label("美术试航   /   R4",580,23,PAPER,true)
	box(45,64,270,115,Color("111e35d9"))
	label("钓起不可能",66,117,PAPER,false,36)
	label("连月亮的倒影，也会咬钩。",68,150,GOLD)
	stamp("bobbin",Vector2(33,235))
	box(207,223,380,24,Color("101b33e1"))
	label("F6  银梭    F7  虾饵与盾蟹    F8  海主    F9  退出试航",216,240,PAPER)
	btn(48,274,151,"继续航行" if FileAccess.file_exists(path(slot)) else "第一次抛竿","start",true)
	btn(48,223,151,"美术试航  F7", "study")
	btn(208,274,104,"航海档案","slots")
	btn(321,274,84,"设置","settings")
	btn(414,274,90,"制作名单","credits")
	btn(513,274,75,"退出","quit")
	label("WASD 驾船     左键抛竿与收线     空格闪避     Esc 暂停",320,331,PAPER,true)

func draw_port():
	var d=home.d
	box(0,0,640,32,INK)
	label("拾潮港   /   第 %d 航后"%d.days,12,21,GOLD)
	label("%d 金   ·   图鉴 %d / 55"%[d.coins,55-d.seen.count(0)],197,21)
	btn(421,4,91,"海洋图鉴","book")
	btn(521,4,105,"设置与退出","settings")
	btn(9,237,86,"日记","journal")
	btn(42,112,92,"灯塔","moon")
	btn(137,151,98,"船具工坊","forge")
	btn(417,122,91,"鱼市","shop")
	btn(518,148,91,"猫舍","cats")
	box(0,269,640,91,Color("0a1a31ec"))
	label(d.report,20,288,PAPER)
	label(H.RODS[d.rod]+" · "+H.SHIPS[d.boat]+"    工具 "+str(d.pack.size())+"/2   ·   同行 "+str(d.crew.size())+"/2",20,312,TEAL)
	label(home.goal(d.last),20,336,FADE)
	if d.wreck: btn(457,279,153,"免票救捞","rescue")
	btn(457,309,153,"选海出发   →","chart",true)

func draw_chart():
	panel("海域图   /   选择航区")
	var d=home.d
	for i in 6:
		var x=48+(i%3)*182
		var y=78+int(i/3)*86
		box(x,y,172,78,Color(H.PALETTE[i]).darkened(.42))
		for j in 17: box(x+5+j*9,y+8+(j*17)%30,10,1,Color("ffffff24"))
		label(H.LAND[i] if d.marks[i] else "未调查",x+8,y+18)
		label(("已收服" if d.seen[48+i] else ("首航免费" if not d.paid[i] else str(H.FEE[i])+" 金")) if d.open[i] else "未开放",x+8,y+38,FADE)
		btn(x+4,y+49,164,H.SEA[i],"zone"+str(i),d.last==i)
	label("追踪  "+track_text(),53,269,TEAL)
	btn(49,293,124,"风暴潮  "+("开" if d.tempest else "关"),"storm",false,not d.end)
	btn(190,293,118,"图鉴追踪","book")
	label("本航天气与费用在启程前确认",330,311,FADE)

func track_text():
	var t=home.d.track
	if t<0: return "无"
	return (H.NAMES[t] if home.d.seen[t] else "未知")+ " · "+H.SEA[int(t/8)]

func draw_confirm():
	var d=home.d
	panel(H.SEA[selected])
	var i=selected
	var m=Atlas.new().chart(i,d.batch[i],d.track)
	label(home.goal(i),54,92,GOLD)
	if not d.open[i]: return
	label("海况   "+("风暴潮" if d.tempest else ["平潮","侧流","薄雾"][m.weather])+"    追踪   "+track_text(),54,128)
	label("线轮   "+H.RODS[d.rod]+"    船具   "+H.SHIPS[d.boat]+"   工具 "+str(d.pack.size())+"/2",54,161)
	label("船票  %d 金    出发后  %d 金   ·   同行猫 %d"%( [home.price(i),d.coins-home.price(i),d.crew.size()]),54,195,TEAL)
	if d.wreck: label("驶往新海域将放弃上一航的沉箱",54,230,RED)
	elif d.coins<H.FEE[i] and d.paid[i]: label("救济航次 · 奖金先抵船票，不欠债",54,230,GOLD)
	elif d.track>=0 and int(d.track/8)!=i: label("追踪目标不在此海域",54,230,RED)
	else: label("追踪大型猎物并带着纪录回来，可返本航船费",54,230,FADE)
	btn(60,272,124,"整备","forge")
	btn(370,272,191,"确认出航","sail",true)

func catalog():
	var d=home.d
	panel("海洋图鉴   %d / 55"%(55-d.seen.count(0)))
	for j in 8:
		var i=leaf*8+j
		if i>=55: break
		var x=45+j%2*274
		var y=73+int(j/2)*54
		box(x,y,268,50,DEEP)
		if d.seen[i]: species(Vector2(x+22,y+24),i)
		else: label("?" if not d.clue[i] else "≈",x+22,y+31,FADE,true,18)
		if i<48 and d.crowns[i]: sparkle(x+14,y+9,GOLD)
		label(H.NAMES[i] if d.seen[i] else ("发现踪迹" if d.clue[i] else "？？？"),x+46,y+18,PAPER)
		label((str(d.best[i])+" cm · "+book_trait(i)) if d.seen[i] else ("观察猎场的碎浪" if d.clue[i] else "还没遇见"),x+46,y+39,FADE)
		if d.seen[i] or d.clue[i]:
			var area=Rect2(x,y,195,50)
			if (pad and focus==buttons.size()) or (not pad and area.has_point(pointer)): draw_rect(area,GOLD,false)
			buttons.append([area,"details"+str(i)])
		if i<48 and (d.clue[i] or d.seen[i]): btn(x+201,y+12,59,"取消" if d.track==i else "追踪","track"+str(i),d.track==i)
	pages(55,8)
	label(H.SEA[leaf] if leaf<6 else "海主与倒影",257,316,TEAL)
	btn(423,298,150,"水族馆","powers")

func store_page():
	var d=home.d
	var shop=page=="shop"
	panel("鱼市   /   入仓鱼获" if shop else "船具工坊   /   制作与换装")
	list=[]
	if shop:
		for i in 48:
			if d.goods[i]: list.append(i)
	else: list=range(H.CRAFT.size())
	if not list: label("鱼舱是空的。安全返港才能留下鱼获。",320,176,FADE,true)
	for j in 6:
		if leaf*6+j>=list.size(): break
		var i=list[leaf*6+j]
		var y=75+j*36
		box(46,y,547,32,DEEP)
		if shop:
			species(Vector2(72,y+14),i)
			label(H.NAMES[i]+"   ×"+str(d.goods[i]),103,y+21)
			label("单价 "+str(H.PRICE[i])+" 金",272,y+21,GOLD)
			btn(474,y+4,108,"确认售出" if armed=="sell"+str(i) else "卖一条","sell"+str(i))
		else:
			var a=H.CRAFT[i]
			var done=d.made[i] if i<11 else d.stock[i-11]
			label(a[0],53,y+21,GOLD)
			label(("已制作" if i<11 else "库存 "+str(done)) if done else ("%s · %d 金"%[H.NAMES[a[1]] if d.seen[a[1]] else "？",a[2]]),121,y+21,FADE)
			label(a[3],240,y+21)
			var used=(i<5 and d.rod==i+1) or (i>=5 and i<9 and d.boat==i-4)
			btn(493,y+4,92,("卸下" if i-11 in d.pack or used else "装备") if done else "制作","make"+str(i),used or i-11 in d.pack)
	pages(list.size(),6)
	if not shop: label("工具 %d/2  ·  点击已装备器具可卸下"%d.pack.size(),286,316,FADE)

func misc():
	var d=home.d
	var s=home.s
	match page:
		"slots":
			panel("航海档案")
			for i in 3:
				var has=FileAccess.file_exists(path(i))
				btn(60,85+i*54,286,"航海档 %d   ·   "%(i+1)+("继续" if has else "新航程"),"file"+str(i))
				if has: btn(390,85+i*54,155,"再次确认封存" if erase_slot==i else "封存重开","reset"+str(i))
			if config_path!="user://r2_display.cfg" and FileAccess.file_exists("user://harbor_v1.cfg"): btn(61,275,326,"导入旧版记录至首个空档","migrate")
		"credits":
			panel("制作名单")
			label("Hook the Impossible    /    拾潮港",67,113,GOLD)
			label("主创  arwy209     开发协作  Codex     引擎  Godot 4.7",67,159)
			label("Fusion Pixel Font   ·   SIL Open Font License",67,203,FADE)
			label("许可证见 art/font 及随附文件",67,233,FADE)
		"settings":
			panel("设置")
			btn(59,83,225,"全屏   "+("开" if home.opt.full else "关"),"full")
			btn(59,121,225,"静音   "+("开" if home.opt.quiet else "关"),"quiet")
			btn(59,159,225,"辅助收线   "+("开" if home.opt.assist else "关"),"assist")
			btn(59,197,225,"自动瞄准   "+("开" if home.opt.aim else "关"),"aim")
			btn(59,275,225,"中文  /  English","en")
			btn(325,275,248,"按键设置","keys")
			btn(59,235,225,"受伤闪光   "+("开" if home.opt.flash else "关"),"flash")
			btn(325,83,248,"音效  "+str(home.opt.fx)+"%","vol")
			btn(325,121,118,"音乐 "+str(home.opt.music)+"%","music")
			btn(450,121,123,"环境 "+str(home.opt.env)+"%","env")
			btn(325,159,118,"操作指南","help")
			btn(450,159,123,"显示设置","display")
			btn(325,197,248,"保存并返回标题","title")
			btn(325,235,248,"保存并退出","quit")
		"keys":
			panel("请按新键" if recording>=0 else "按键设置")
			for i in BINDS.size():
				var x=44+i%3*184
				var y=75+int(i/3)*36
				btn(x,y,172,local(ACTIONS[i])+"  ·  "+OS.get_keycode_string(binding(BINDS[i])),"bind"+str(i),recording==i)
			btn(318,298,180,"恢复默认","defaults")
		"cats":
			panel("猫舍    /    同行 %d / 2"%d.crew.size())
			for i in 3:
				var y=89+i*70
				cat(Vector2(81,y+19),[PAPER,GOLD,TEAL][i])
				label(H.CAT[i]+"   "+str(d.bond[i])+"/3 · "+H.NAMES[H.FOOD[i]]+" ×"+str(d.goods[H.FOOD[i]]),110,y+8,GOLD)
				label(["提示未记录的鱼群","扩大暗海视野","断线前稳住一次"][i],110,y+31)
				btn(398,y,152,"送一条" if d.bond[i]<3 else ("取消预约" if i in d.crew else "预约一航"),"cat"+str(i),i in d.crew)
			label("每只每航一条指定鱼，或两条同体型鱼。启航扣除。",52,310,FADE)
		"powers":
			panel("已学夺招与钓法")
			for i in 6:
				label(H.MOVES[i]+"   "+H.SKILL[i] if d.powers[i] else "？？？",62,96+i*30,TEAL if d.powers[i] else FADE)
				var a=d.recipes.slice(i*6,i*6+6)
				label(H.SEA[i]+"   活饵反应 %d / 6"%(6-a.count(0)),312,96+i*30)
			label("自然现象 %d / 4    海主来源 %d / 7"%[4-d.phen.count(0),7-d.powers.slice(6).count(0)],62,300,GOLD)
		"moon":
			panel("灯塔   /   "+("无月" if d.moon else "有月"))
			label("水中倒影能离开本体。灯塔能将它留下。",55,106)
			label("有月看鲸迹，无月循虾光。两种海况都能穿过沉月海。",55,146)
			label("镜中鱼藏在天文台的阴影里。归还月光后，月棱镜能保留一次照明。",55,187,FADE)
			if d.moon: btn(56,250,201,"把月光还给海面","returnMoon",true)
			if d.trophy>=48: label("陈列   "+H.NAMES[d.trophy],342,266,GOLD)
		"map":
			panel("本航海图")
			atlas_at(91,96,59,true)
			label(H.SEA[s.sea]+" · "+H.LAND[s.sea],330,100,GOLD)
			label(home.goal(s.sea),330,132)
			label("浅纹找饵，碎浪有追兵",330,171)
			label("航标开海主，深沟寻巨物",330,197)
			label("金圈是你 · 空圈还没去过",330,223,FADE)
			label("沿金色浪口驾船穿行",330,249,TEAL)
			btn(329,289,220,"回到船上","back",true)
		"pause","bag":
			panel("航程暂停" if page=="pause" else "活鱼舱")
			if page=="pause":
				label(H.SEA[s.sea]+"    耐久 %d/%d    潮能 %d/3    鱼饵 %d"%[s.hp,s.maxhp,s.tide,s.bait],57,93)
				label(H.RODS[d.rod]+" · "+H.SHIPS[d.boat]+" · 钩伤 "+str(5 if d.rod==4 else 6)+"    最近受伤 "+s.last_hit,57,125,FADE)
				for i in 6:
					btn(58+i%2*262,158+int(i/2)*45,241,["继续","活鱼舱","操作指南","设置","安全返港","保存回标题"][i],["back","bag","help","settings","dock","title"][i],i==0)
			else:
				for j in s.bag.size():
					var a=s.bag[j]
					var x=50+(j%2)*271
					var y=78+int(j/2)*39
					species(Vector2(x+16,y+12),a.id)
					btn(x+33,y,221,("货物" if a.id<0 else H.NAMES[a.id]+" · "+("货物" if a.saved else (v.INHERIT[a.trait] if a.trait>=0 else H.trait_name(a.id)))),"bag"+str(j),s.slot==j)
				if not s.bag: label("空舱 · 去浅水区抛竿",320,166,FADE,true)
				if v.active_id()>=0:
					var item=v.selected_item()
					var info=H.trait_name(item.id)
					if item.trait>=0: info=H.NAMES[item.get("bait_from",item.trait)]+"  →  "+info+" · "+v.GUIDE[item.trait]
					elif H.tier(item.id)==0: info+=" · 喂给中鱼可传性 · "+v.GUIDE[item.id%8]
					elif H.tier(item.id)==1: info+=" · 可作巨物的活饵"
					label(info,320,280,TEAL,true)
				btn(48,293,154,"卸下活饵" if v.aiming_bait else "挂作活饵","baitFish",v.aiming_bait)
				btn(210,293,154,"吃恢复鱼","eat")
				btn(372,293,180,"放生选中鱼" if armed!="drop" else "确认放生","drop")
		"pending":
			panel("舱满 · "+H.NAMES[v.pending.id],false)
			for j in s.bag.size():
				var id=s.bag[j].id
				btn(53+264*(j%2),82+int(j/2)*40,248,"换下  "+(H.NAMES[id] if id>=0 else "货物"),"replace"+str(j))
			btn(62,292,200,"放回刚钓的鱼","discard")
		"event":
			panel("修船台" if v.role()==6 else H.EVENTS[s.map.event])
			var a=[["沉箱占一格，带回可得 8 金"],["花 4 金买补船板","两条小鱼换 3 饵"],["耐久上限 −2，脱钩重搏一次","舱位 −2，普通夺招多一次"],["回船，右键影核"],["交补船板换线索"],["寄回当前选中实物"]][s.map.event]
			if v.role()==6: a=["修复船体 2","补充鱼饵 3"]
			for i in a.size(): btn(105,120+i*60,410,a[i],"deal"+str(i))
		"help":
			panel("航海手册")
			var lines=["WASD 驾船 · 空格闪避 · Shift 制动 · 金色浪口通往下一片水域",
				"左键抛竿，漂沉再按。回游按住，外冲松开。线碰礁石会磨断。",
				"破水后可继续收线，或 X 脱钩迎战。松掉的猎物会反扑。",
				"战斗按住左键挥钩。敌人收招露金影时右键夺取，Q 施放。",
				"每钓一条补一格潮能。航标右键取自然影，3 使用。月影耗两格。",
				"滚轮换鱼。F 挂活饵再抛，战时 F 消耗当前鱼。1 / 2 使用工具。",
				"E 调查与补给 · I 鱼舱 · Tab 海图 · B 回港 · Esc 暂停 · F11 全屏",
				"手柄  左杆移动  右杆瞄准  RT 钩  LT 夺  B 闪  X 脱  Y 鱼  LB 施放"]
			for i in lines.size(): label(lines[i],51,89+i*29,TEAL if i in [1,3,6] else PAPER)
		"dock":
			panel("准备靠岸")
			label("带回 %d 件货物 · 鱼卸钩后成为工坊材料"%s.bag.size(),57,104,GOLD)
			label("本航夺招和临时效果会消散，图鉴与捕获纪录保留。",57,145)
			if s.rescue: label("尚未打捞的货物将丢失",57,180,RED)
			btn(64,238,238,"留下月光并返港" if s.taken else "确认返港","land",true)
			if s.taken: btn(329,238,238,"归还月光并返港","free")
		"lost":
			panel("沉船",false)
			label(d.report,320,119,RED,true)
			label("图鉴与装备保留。重新出海可以取回漂箱，二次沉船会失去旧货。",320,165,PAPER,true)
			btn(85,243,216,"再去一次","rescue",true)
			btn(338,243,210,"返回港口","port")
		"story","journal":
			var pending=page=="story"
			if d.lore:
				var scene=NARRATIVE[d.stories.front() if pending else d.lore[leaf%d.lore.size()]]
				panel(scene[0],not pending)
				label(scene[1],320,133,PAPER,true)
				label(scene[2],320,179,GOLD,true)
				if pending: btn(216,260,208,"继续","turnpage",true)
				else:
					btn(56,280,120,"<","lastnote")
					btn(446,280,120,">","newnote")
			else:
				panel("日记")
				label("还没遇见",320,158,FADE,true)
		"ending":
			panel("归航 · 星光之后",false)
			label(d.story,320,122,GOLD,true)
			label("你的航海志已经记录了 %d 种生物。"%(55-d.seen.count(0)),320,163,PAPER,true)
			label("在三片海战胜风暴，回芦苇湾看看船下的倒影。",320,205,TEAL,true)
			btn(210,266,220,"继续航行","port",true)

func _draw():
	buttons.clear()
	if v: show_sea()
	elif page=="title":
		shallows(clock,12,0)
		cover_cat()
	else: harbor(home.d.moon)
	match page:
		"title": draw_title()
		"port": draw_port()
		"sea": pass
		"chart": draw_chart()
		"zone": draw_confirm()
		"book": catalog()
		"shop","forge": store_page()
		"display": display_mode()
		"detail": log_detail()
		_: misc()
	if buttons: focus=posmod(focus,buttons.size())
	if restart>0:
		box(200,158,240,41,INK)
		label("继续  "+str(ceili(restart)),320,185,GOLD,true)
	if ttl>0 or home.error:
		box(45,333,550,25,INK)
		label("存档异常 · 请检查磁盘与权限" if home.error else tip,320,350,RED if home.error else GOLD,true)

func back():
	if page in ["pending","ending","story"]: return
	if page=="title": return
	if page=="sea": go("pause")
	elif page=="settings": go(back_to)
	elif page=="detail": go("book"); leaf=saved_leaf
	elif page in ["keys","display"]: go("settings")
	elif page=="help": go("pause" if v else "settings")
	elif page=="lost": go("port")
	elif v: go("sea")
	elif page=="zone": go("chart")
	elif page=="powers": go("book")
	elif page in ["slots","credits"]: go("title")
	elif page=="port": go("title")
	else: go("port")

func stop_game():
	if v: v.persist()
	if not home.error:
		sound.music_slot.stop()
		sound.sea_slot.stop()
		get_tree().quit()

func run_action(a):
	var i=a.to_int()
	var d=home.d
	var s=home.s
	sound.play("tap")
	if a.begins_with("bind"): recording=i; return
	if a=="defaults": home.opt.keys.clear(); apply_options(); return
	if a.begins_with("details"):
		details=i
		saved_leaf=leaf
		return go("detail")
	if a in ["vsync","fps","toggle","large","rumble","acceptDisplay","res0","res1","res2"]:
		if a=="acceptDisplay": revert=0
		elif a.begins_with("res"):
			if revert<=0: original=home.opt.duplicate(true)
			revert=12
			home.opt.full=false
			home.opt.res=i
		elif a=="fps":
			var rates=[60,90,120,144,0]
			home.opt.fps=rates[(rates.find(home.opt.fps)+1)%rates.size()]
		elif a=="large": home.opt.font=14 if home.opt.font==12 else 12
		else: home.opt[a]=not home.opt[a]
		apply_options()
		return
	if a=="back": recording=-1; return back()
	if a=="turnpage":
		d.stories.pop_front()
		home.save()
		return go("story" if d.stories else ("ending" if d.story else "port"))
	if a in ["lastnote","newnote"]:
		leaf=posmod(leaf+(1 if a=="newnote" else -1),d.lore.size())
		return
	if a=="quit": return stop_game()
	if a=="title":
		if v: v.persist()
		if home.error: return
		v=null
		return go("title")
	if a=="start": return start(slot)
	if a=="migrate":
		for j in 3:
			if not FileAccess.file_exists(path(j)): return start(j,true)
		return toast("没有空档")
	if a.begins_with("file"): return start(i)
	if a.begins_with("reset"):
		if erase_slot!=i:
			erase_slot=i
			return
		var dest=path(i)+".archive"+str(Time.get_ticks_usec())
		if DirAccess.rename_absolute(ProjectSettings.globalize_path(path(i)),ProjectSettings.globalize_path(dest))==OK:
			erase_slot=-1
			toast("已封存")
		return
	if a in ["full","quiet","assist","aim","flash","vol","music","env","en"]:
		if a=="vol": home.opt.fx=(home.opt.fx+10)%110
		elif a in ["music","env"]: home.opt[a]=(home.opt[a]+10)%110
		else: home.opt[a]=not home.opt[a]
		apply_options()
		return
	if a=="settings": back_to=page
	if a=="port":
		d.story=""
		home.save()
	if a=="storm":
		d.tempest=not d.tempest
		return
	if a.begins_with("zone"):
		selected=i
		return go("zone")
	if a in ["sail","rescue"]:
		var dest=selected if a=="sail" else d.wreck.sea
		if home.sail(dest,a=="rescue"): launch()
		else: toast(home.notice)
		return
	if a in ["prev","next"]:
		var n=7 if page=="book" else ceili(float(list.size())/6)
		leaf=posmod(leaf+(1 if a=="next" else -1),maxi(1,n))
		return
	if a.begins_with("track"):
		home.select_track(i)
		return
	if a.begins_with("cat"): return toast(home.reserve(i))
	if a.begins_with("make"):
		if i<5 and d.rod==i+1: d.rod=0; home.save()
		elif i>=5 and i<9 and d.boat==i-4: d.boat=0; home.save()
		else: toast(home.craft(i))
		return
	if a.begins_with("sell"):
		if armed!=a:
			armed=a
			return toast("售出后无法用于制作或猫粮，再点一次确认")
		if d.goods[i]>0:
			d.goods[i]-=1
			d.coins+=H.PRICE[i]
			armed=""
			home.save()
			leaf=0
		return
	if a=="returnMoon":
		d.moon=false
		d.returned=true
		home.save()
		return
	if a=="dock" and not v.ready_for_port(): return toast("先结束搏鱼或驶入邻湾脱战")
	if a in ["land","free"]:
		home.finish(false,a=="free")
		return finish_port()
	if a=="baitFish":
		if v.fish or v.room.foes: return toast("先结束搏鱼或脱战")
		if v.active_id()<0: return toast("请选择活鱼")
		v.use_fish()
		return go("sea")
	if a in ["eat","drop"] and v.fish: return toast("请先结束搏鱼")
	if a.begins_with("bag") and a!="bag":
		if v.fish: return toast("请先结束搏鱼")
		if s.slot!=i: v.aiming_bait=false
		s.slot=i
		return
	if a=="eat":
		v.use_fish(true)
		return go("sea")
	if a=="drop":
		if armed!=a: armed=a; return
		v.remove_item()
		armed=""
		return
	if a=="discard" or a.begins_with("replace"):
		if a!="discard": s.bag[i]=v.pending
		v.pending={}
		v.persist()
		return go("sea")
	if a.begins_with("deal"):
		go("sea")
		v.interact(i)
		return
	go(a)

func movement():
	var move=Vector2(float(key_down(KEY_D))-float(key_down(KEY_A)),float(key_down(KEY_S))-float(key_down(KEY_W)))
	if pad:
		var stick=Vector2(Input.get_joy_axis(0,JOY_AXIS_LEFT_X),Input.get_joy_axis(0,JOY_AXIS_LEFT_Y))
		if stick.length()>.23: move=stick
	return move.limit_length()

func act(key):
	if page!="sea" or restart>0: return
	match key:
		KEY_SPACE:
			if v.intro>=0: v.intro=-1; v.halt=0
			else: v.evade(movement())
		KEY_TAB: go("map")
		KEY_I: go("bag")
		KEY_B: run_action("dock")
		KEY_X: v.drop_line()
		KEY_Q: v.use_power()
		KEY_F: v.use_fish()
		KEY_R: v.primary(pointer)
		KEY_T: v.take_shadow(pointer)
		KEY_1: v.tool(0)
		KEY_2: v.tool(1)
		KEY_3: v.nature()
		KEY_LEFT: v.choose(-1)
		KEY_RIGHT: v.choose(1)
		KEY_E:
			if v.ready_for_port() and not v.has_box() and v.role() in [6,7] and not v.room.used and v.ship.distance_to(Vector2(320,180))<=95: go("event")
			else: v.interact(0)

func _input(e):
	if not home: return
	if e is InputEventMouseMotion:
		pad=false
		pointer=e.position
		return
	var key=0
	if e is InputEventKey:
		if e.echo: return
		key=e.keycode
		if recording>=0:
			if not e.pressed: return
			if key not in [KEY_ESCAPE,KEY_ENTER,KEY_F11,KEY_M,KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
				var old=binding(BINDS[recording])
				var other=mapped(key)
				if other in BINDS: home.opt.keys[other]=old
				home.opt.keys[BINDS[recording]]=key
				apply_options()
			recording=-1
			return
		if page in ["sea","map","bag"]: key=mapped(key)
		if not e.pressed:
			if key==KEY_R and v: v.held=false
			return
	elif e is InputEventJoypadMotion:
		if abs(e.axis_value)>.28: pad=true
		if e.axis in [JOY_AXIS_TRIGGER_RIGHT,JOY_AXIS_TRIGGER_LEFT]:
			var b=e.axis==JOY_AXIS_TRIGGER_RIGHT
			if e.axis_value>.45 and not waiting:
				act(KEY_R if b else KEY_T)
				waiting=true
			if e.axis_value<.2:
				waiting=false
				if b and v: v.held=false
		return
	elif e is InputEventJoypadButton:
		if not e.pressed: return
		pad=true
		if page!="sea":
			key={0:KEY_ENTER,1:KEY_ESCAPE,11:KEY_UP,12:KEY_DOWN,13:KEY_LEFT,14:KEY_RIGHT,6:KEY_ESCAPE}.get(e.button_index,0)
		else:
			key={0:KEY_E,1:KEY_SPACE,2:KEY_X,3:KEY_F,4:KEY_TAB,6:KEY_ESCAPE,8:KEY_3,9:KEY_Q,10:KEY_I,11:KEY_1,12:KEY_2,13:KEY_LEFT,14:KEY_RIGHT}.get(e.button_index,0)
	elif e is InputEventMouseButton:
		pointer=e.position
		pad=false
		if not e.pressed:
			if v and e.button_index==1 and not (home.opt.toggle and v.fish and v.fish.stage=="fight"): v.held=false
			return
		if page=="sea":
			if restart>0: return
			v.aim=v.ship.direction_to(pointer)
			if e.button_index==1:
				if home.opt.toggle and v.fish and v.fish.stage=="fight": v.held=not v.held
				else: v.primary(pointer)
			if e.button_index==2: v.take_shadow(pointer)
			if e.button_index==4: v.choose(-1)
			if e.button_index==5: v.choose(1)
		elif e.button_index==1:
			for b in buttons:
				if b[0].has_point(pointer): return run_action(b[1])
		elif e.button_index==2: back()
		return
	else: return
	if key==KEY_F11: return run_action("full")
	if key==KEY_M: return run_action("quiet")
	if key==KEY_ESCAPE or (page=="map" and key==KEY_TAB) or (page=="bag" and key==KEY_I): return back()
	if page!="sea":
		if not buttons: return
		if key in [KEY_LEFT,KEY_UP,KEY_RIGHT,KEY_DOWN,KEY_TAB]:
			pad=true
			focus=posmod(focus+(-1 if key in [KEY_LEFT,KEY_UP] else 1),buttons.size())
		if key in [KEY_ENTER,KEY_SPACE]: run_action(buttons[focus%buttons.size()][1])
	else: act(key)

func _physics_process(dt):
	if page!="sea" or not v: return
	if restart>0: restart-=dt; return
	if pad:
		var stick=Vector2(Input.get_joy_axis(0,JOY_AXIS_RIGHT_X),Input.get_joy_axis(0,JOY_AXIS_RIGHT_Y))
		if stick.length()>.2: pointer=v.ship+stick.normalized()*110
		elif v.room.foes: pointer=v.room.foes.front().p
		elif v.nearest(v.ship): pointer=v.nearest(v.ship).p
	if pointer.distance_to(v.ship)>1: v.aim=v.ship.direction_to(pointer)
	v.brake=key_down(KEY_SHIFT) or Input.is_joy_button_pressed(0,JOY_BUTTON_LEFT_STICK)
	v.step(dt,movement())
	if not v.alive: finish_port(true)
	elif v.pending: go("pending")

func _process(dt):
	if revert>0:
		revert-=dt
		if revert<=0:
			home.opt=original
			apply_options()
	sound.mix_for(page,v,home.opt,dt)
	clock+=dt
	ttl-=dt
	queue_redraw()

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST: stop_game()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and page=="sea": go("pause")
