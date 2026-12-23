extends "sea_view.gd"
const Harbor=preload("harbor.gd")
const Voyage=preload("voyage.gd")
const Sound=preload("sounds.gd")
const MAP=[Vector2(136,198),Vector2(259,141),Vector2(395,216),Vector2(503,113)]
var home=Harbor.new()
var sound=Sound.new()
var v
var page="port"
var prev="port"
var buttons=[]
var selected=0
var tip=""
var ttl=0.0

func _ready():
	home.restore()
	add_child(sound)
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST

func toast(s):
	tip=s
	ttl=2.8

func go(dest):
	buttons.clear()
	ttl=0
	page=dest
	if v: v.hold=false
	queue_redraw()

func btn(x,y,w,s,id,hot=false,off=false):
	var rect=Rect2(x,y,w,25)
	var hover=rect.has_point(get_local_mouse_position()) and not off
	box(x-1,y-1,w+2,29,INK)
	box(x,y,w,25,Color("293a4b") if off else (PAPER if hover else (GOLD if hot else DEEP)))
	box(x+1,y+24,w-2,1,FADE if off else (RED if hot else TEAL))
	label(s,x+w*.5,y+17,FADE if off else (INK if hover or hot else PAPER),true)
	buttons.append([rect,id])

func pin(x,y,s,id):
	seg(Vector2(x,y+25),Vector2(x,y+39),GOLD)
	sparkle(x,y+40,GOLD)
	btn(x-41,y,82,s,id)

func panel(title):
	box(0,0,640,360,Color("07142bb8"))
	box(39,27,562,307,INK)
	draw_rect(Rect2(42,30,556,301),Color("56858b"),false,1)
	label(title,61,58,GOLD,false,24)
	label("%d 金"%home.d.coins,470,53,GOLD)
	btn(520,37,64,"返回","back")
	seg(Vector2(59,69),Vector2(580,69),Color("39566b"))

func draw_port():
	var d=home.d
	box(0,0,640,33,INK)
	label("拾潮港",14,22,GOLD)
	label("第 %d 航后"%d.days if d.days else "初次靠岸",93,22,FADE)
	label("仓存 %d"%total_goods(),219,22)
	label("%d 金"%d.coins,313,22,GOLD)
	btn(408,3,72,"图鉴","book")
	btn(490,3,72,"潮报","news")
	btn(572,3,60,"帮助","help")
	pin(180,113,"渔市","market")
	pin(553,92,"工坊","craft")
	pin(471,149,"猫屋","cats")
	btn(264,267,114,"展开海图  ›","chart",true)
	box(0,313,640,47,INK)
	label(home.goal(),17,333,PAPER)
	label("沉船货物在"+home.WATERS[d.place][0]+"西南边" if d.place>=0 else ("月影离海 · 工坊可归还" if d.moon else "沿岸免费出航，带鱼回来卖钱或制作工具。"),17,350,FADE)
	btn(485,324,135,"出航行囊  %d/2"%home.pack.size(),"pack")

func total_goods():
	var n=0
	for x in home.d.goods: n+=x
	return n

func chart():
	panel("航 海 图")
	box(55,78,530,183,Color("19455b"))
	for i in 23:
		box(56+i*23,78,1,183,Color("b0fff60c"))
	for i in 8: box(55,80+23*i,530,1,Color("b0fff60c"))
	for i in 125:
		var x=61+(i*169)%503
		box(x,85+(i*111)%164,7,1,Color("78b5bf38"))
	for i in 3:
		for j in 12: dot(MAP[i].lerp(MAP[i+1],j/12.0),1,FADE)
	for i in 4:
		var p=MAP[i]
		for j in 3: dot(p+Vector2(12*j-13,sin(i+j)*7),12-j,Color("4e897e"))
		rock(p,15)
		match i:
			0:
				for j in 6: seg(p+Vector2(-20+j*2,6),p+Vector2(-24+j*3,-10-j%3*5),TEAL,2)
			1:
				for j in 4:
					var stem=p+Vector2(-16+j*5,6)
					seg(stem,stem+Vector2(0,-16+j%2*6),RED,3)
					seg(stem,stem+Vector2(6,-7),RED,2)
			2:
				seg(p+Vector2(9,-27),p+Vector2(-4,-12),GOLD,3)
				seg(p+Vector2(-4,-12),p+Vector2(6,-12),GOLD,3)
				seg(p+Vector2(6,-12),p+Vector2(-6,2),GOLD,3)
			3:
				dot(p+Vector2(10,-13),10,PAPER)
				dot(p+Vector2(14,-17),9,Color("19455b"))
		var locked=not home.d.open[i]
		if selected==i: loop(p,27,GOLD,2)
		if locked: label("%d金/次"%home.WATERS[i][1],p.x+48,p.y-8,FADE,true)
		btn(p.x-48,p.y+19,96,home.WATERS[i][0]+(" · 锁" if locked else (" · 免费" if i==0 else " %d金"%home.WATERS[i][1])),"map"+str(i),selected==i,locked)
		buttons.append([Rect2(p-Vector2(30,19),Vector2(60,38)),"map"+str(i)])
	var cost=home.WATERS[selected][1]
	var ok=home.d.open[selected]
	label(home.WATERS[selected][2],61,282,PAPER)
	label(("船费 %d 金 / 次   ·   行囊 %d/2"%( [cost,home.pack.size()])) if ok else "解锁条件 · "+home.condition(selected),61,306,TEAL if ok else GOLD)
	btn(367,281,83,"行囊","pack")
	btn(462,281,114,"出航" if ok else "尚未解锁","sail",true,not ok or home.d.coins<cost)

func news():
	panel("灯 塔 潮 报")
	var d=home.d
	label("守灯人  ·  第 %d 次归航"%d.days,66,103,GOLD)
	var lines=[]
	if d.mirror:
		lines=["昨晚，海上又有月光了。","你看船头那面小镜子，里面还有一轮。","潮镜让每次挥钩多造成 2 点伤害。"]
	elif d.moon:
		lines=["天上的月亮还在，海里的那轮却不见了。","返航的船只能跟着塔灯走，柚子也守了一整夜。","听说沉月海的静水里，有一条鱼还藏着倒影。"]
	elif d.seen[3]:
		lines=["那条鸣雷岬的鳗，带电的时候连影子都亮了。","它曾经照见一条鱼，躲在月亮的倒影后面。","等海面安静，右键试试那轮水月。"]
	elif d.open[1]:
		lines=["岸边的螃蟹守着礁洞，尖浪一起，船就得动了。","红礁滩能钓到雾墨章，它的墨能让追兵停下。","要到更远的海岬，工坊的师傅可以帮你换竿。"]
	else:
		lines=["老船长说，海里凡有倒影的，都能钓上来。","头一回去芦苇湾，找圆圆的水泡，那里安静。","先带些鱼回来，渔市、工坊和猫屋都用得上。"]
	for i in lines.size(): label(lines[i],66,144+i*30,PAPER)
	label(home.goal(),66,257,TEAL)
	label("同行 %d/2    已记录 %d/7    %s"%[d.crew.size(),7-d.seen.count(0),"强韧竿" if d.rod else "木竿"],66,295,FADE)

func shop():
	var d=home.d
	var market=page=="market"
	panel("渔 市" if market else "海 洋 图 鉴")
	for i in 7:
		var y=90+i*31
		var f=home.FISH[i]
		if d.seen[i] or d.goods[i]:
			creature(Vector2(79,y),i)
			label(f[0],104,y+4,GOLD)
			label("存 %d"%d.goods[i] if market else "%d cm"%d.seen[i],170,y+4)
			label(f[3],233,y+4,FADE)
			if market: btn(475,y-13,102,"卖一条  %d金"%f[1],"sell"+str(i),false,d.goods[i]==0)
		else: label("？    尚未发现",75,y+4,FADE)
	label("售出后将不能用于制作或赠送" if market else "记录最大尺寸 · 完整钓起即可登记",65,318,TEAL)

func workshop():
	var d=home.d
	panel("船 坞 工 坊")
	var titles=["强韧竿","扩建船舱","线轮油","补船板","鱼灯","重造月影"]
	var details=["收线更快，钓线更稳，开通鸣雷岬","鱼舱 +2，船体 +2"]+home.DESCRIPTION+["献出镜中鱼，恢复月光，永久钩伤 +2"]
	for i in 6:
		var y=91+i*36
		var price=["已安装" if d.rod else "12 金","已安装" if d.boat else "18 金","","","","已完成" if d.mirror else "镜中鱼 ×1"][i]
		if i>=2 and i<=4:
			price=home.FISH[home.MATERIAL[i-2]][0]+" + %d金"%home.COST[i-2]
			if i==4 and not d.blueprint: price="需击退追兵"
		label(titles[i],62,y+5,GOLD)
		label(details[i],149,y+5)
		btn(444,y-12,130,price,"make"+str(i))
	if d.moon: btn(62,291,212,"归还月影 · 放弃钩伤加成","give")
	else: label("成品记得在出航行囊中装船",62,308,TEAL)

func loadout():
	var cats=page=="cats"
	var d=home.d
	panel("猫 屋" if cats else "出 航 行 囊")
	label("赠鱼结识，最多两只同行" if cats else "最多选两件，启航消耗，效果持续一航",64,94,FADE)
	for i in 3:
		var y=130+i*58
		if cats:
			cat(Vector2(85,y),[PAPER,GOLD,FADE][i])
			label(["米粒","柚子","阿灰"][i],113,y+4,GOLD)
			label(["备饵 · 出航多带一枚饵","听线 · 减轻张力偏差，照亮暗海","寻宝 · 每场战斗多得一金"][i],190,y+4)
			btn(452,y-13,120,("让它休息" if i in d.crew else "邀请同行") if d.cats[i] else "赠 "+home.FISH[i][0],"cat"+str(i),i in d.crew)
		else:
			label("%s ×%d"%[home.TOOLS[i],d.tools[i]],67,y+4,GOLD)
			label(home.DESCRIPTION[i],190,y+4)
			btn(452,y-13,120,"卸下" if i in home.pack else "装船","tool"+str(i),i in home.pack,d.tools[i]<=0)
	if not cats: btn(433,285,139,"去海图","chart",true)
	label("已同行 %d/2"%d.crew.size() if cats else "鱼饵和空舱无需另购",65,305,TEAL)

func help():
	panel("航 行 手 记")
	var tips=["点击水纹抛竿。圆泡常有小鱼，尖浪会引来危险。","外冲松开左键，回游按住。张力满或空都会脱钩。","挂鱼时只能驾船躲闪。破水后 X 脱钩，猎物留下反扑。","WASD 驾船，空格闪避。空竿按住左键向鼠标挥钩。","敌人出招后右键夺招，耗 1 格潮能。钓获补 1 格，Q 施放。","Tab 换鱼。战斗 F 消耗鱼获，平静时 F 用鱼诱大物。","右键钓走月影，钩伤 +4，远处水纹变暗。返港可归还。","平静时 B 返航，去渔市卖鱼。沉船后原海域西南 E 打捞。","F11 全屏    M 静音    Esc 返回    航行中退出游戏会丢失本航货物"]
	for i in tips.size(): label(tips[i],63,92+i*25,TEAL if i in [1,2,6] else PAPER)
	if v: btn(446,297,132,"弃船返港","abandon")

func _draw():
	buttons.clear()
	if v:
		show_sea(v)
		if page=="sea": btn(531,3,97,"返港  B","dock",true,not v.quiet())
	else: harbor(home.d.moon)
	match page:
		"port": draw_port()
		"chart": chart()
		"book","market": shop()
		"craft": workshop()
		"news": news()
		"cats","pack": loadout()
		"help": help()
		"confirm":
			panel("弃 船")
			label("鱼舱会掉进海里，已有漂流箱时新货物将丢失。",320,150,PAPER,true)
			btn(255,203,130,"确认弃船","lost",true)
	if ttl>0 or home.failed:
		var y=37 if page=="port" else 330
		box(110,y,420,25,INK)
		label("无法写入存档，请检查目录权限" if home.failed else tip,320,y+17,GOLD,true)

func start():
	if not home.depart(selected):
		toast(home.condition(selected) if not home.d.open[selected] else "金币不足，芦苇湾免费")
		return
	v=Voyage.new(home,randi())
	v.cue.connect(sound.play)
	go("sea")

func dock(lost=false):
	if not lost and not v.quiet():
		v.say("先结束钓鱼并摆脱追兵")
		return
	home.return_to_port(v.cargo,v.coins,lost)
	v=null
	go("port")
	toast(home.last)
	sound.play("loss" if lost else "catch")

func act(id):
	sound.play("tap")
	if id=="back": go("sea" if v else ("chart" if page=="pack" and prev=="chart" else "port"))
	elif id=="dock": dock()
	elif id=="lost": dock(true)
	elif id=="abandon": go("confirm")
	elif id=="sail": start()
	elif id=="give":
		home.d.moon=false
		home.save()
		toast("月影已经归海")
	elif id.begins_with("map"):
		selected=int(id.right(1))
		ttl=0
	elif id.begins_with("sell"): toast(home.sell(int(id.right(1))))
	elif id.begins_with("make"): toast(home.craft(int(id.right(1))))
	elif id.begins_with("cat") and id!="cats": toast(home.invite(int(id.right(1))))
	elif id.begins_with("tool"):
		var i=int(id.right(1))
		if i in home.pack: home.pack.erase(i)
		elif home.d.tools[i]==0: toast("请先在工坊制作")
		elif home.pack.size()>=2: toast("先卸下一件工具")
		else: home.pack.append(i)
	else:
		prev=page
		go(id)

func _input(e):
	if e is InputEventMouseMotion and v: v.aim=e.position
	if e is InputEventMouseButton:
		if not e.pressed:
			if v and e.button_index==MOUSE_BUTTON_LEFT: v.hold=false
			return
		if e.button_index==MOUSE_BUTTON_LEFT:
			for item in buttons:
				if item[0].has_point(e.position):
					act(item[1])
					return
		if page!="sea": return
		v.aim=e.position
		if e.button_index==MOUSE_BUTTON_RIGHT: v.right_click(e.position)
		elif e.button_index==MOUSE_BUTTON_LEFT:
			if v.quiet():
				var i=v.nearest(e.position)
				if i>=0 and v.pools[i].pos.distance_to(e.position)<36: v.cast(i)
				else: v.say("请点击水纹，或按 R 在最近的水纹抛竿")
			else: v.hold=true
	if not (e is InputEventKey and e.pressed and not e.echo): return
	match e.keycode:
		KEY_F11:
			var w=get_window()
			w.mode=Window.MODE_WINDOWED if w.mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
		KEY_M:
			sound.muted=not sound.muted
			toast("静音" if sound.muted else "声音已开")
		KEY_ESCAPE:
			if page in ["sea","port"]: go("help")
			else: act("back")
		KEY_ENTER:
			if page=="port": go("chart")
			elif page=="chart": start()
	if page!="sea": return
	match e.keycode:
		KEY_R: v.cast(v.nearest(v.ship))
		KEY_X: v.release(true)
		KEY_B: dock()
		KEY_SPACE: v.dash(direction())
		KEY_Q: v.use_power()
		KEY_E: v.salvage()
		KEY_F: v.use_fish()
		KEY_TAB:
			if v.cargo: v.slot=(v.slot+1)%v.cargo.size()

func direction():
	return Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))

func _process(dt):
	clock+=dt
	ttl-=dt
	if page=="sea":
		v.tick(minf(dt,.04),direction())
		if v.hp<=0: dock(true)
	queue_redraw()
