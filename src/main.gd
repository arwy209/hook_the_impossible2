extends "sea_view.gd"
const Harbor=preload("harbor.gd")
const Voyage=preload("voyage.gd")
const Sound=preload("sounds.gd")
const MAP=[Vector2(114,190),Vector2(201,112),Vector2(282,190),Vector2(364,112),Vector2(448,190),Vector2(524,112)]
var leaf=0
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
	leaf=0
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
	if home.d.kills.min()>0: btn(219,37,213,"风暴潮 · 落雷 / 双倍悬赏" if home.tempest else "普通海况 · 点击切换风暴潮","storm",home.tempest)
	box(55,78,530,183,Color("19455b"))
	for i in 23:
		box(56+i*23,78,1,183,Color("b0fff60c"))
	for i in 8: box(55,80+23*i,530,1,Color("b0fff60c"))
	for i in 125:
		var x=61+(i*169)%503
		box(x,85+(i*111)%164,7,1,Color("78b5bf38"))
	for i in 5:
		for j in 12: dot(MAP[i].lerp(MAP[i+1],j/12.0),1,FADE)
	for i in 6:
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
			4:
				for j in 4: seg(p+Vector2(-12+j*6,0),p+Vector2(-9+j*5,-14-j*3),PAPER,4)
			5:
				for j in 4: sparkle(p.x-12+j*8,p.y-18+sin(j)*6,GOLD)
		var locked=not home.d.open[i]
		if selected==i: loop(p,27,GOLD,2)
		if home.d.storms[i]: loop(p,23,TEAL,2)
		if home.d.kills[i]: sparkle(p.x+20,p.y-14,GOLD)
		btn(p.x-48,p.y+19,96,home.WATERS[i][0]+(" · 锁" if locked else (" · 免费" if i==0 else " %d金"%home.WATERS[i][1])),"map"+str(i),selected==i,locked)
		buttons.append([Rect2(p-Vector2(30,19),Vector2(60,38)),"map"+str(i)])
	var cost=home.WATERS[selected][1]
	var ok=home.d.open[selected]
	label(home.WATERS[selected][0]+" · "+str(cost)+"金/次  "+home.WATERS[selected][2],61,279,PAPER)
	var req=home.hunting(selected)
	label(("海主 · "+(req if req else "可挑战 "+home.FISH[25+selected][0])) if ok else "解锁 · "+home.condition(selected),61,303,TEAL if ok else GOLD)
	if home.imprint>=0: label("仿招另收 4 金",480,276,GOLD)
	btn(367,281,83,"行囊","pack")
	btn(462,281,114,"出航" if ok else "尚未解锁","sail",true,not ok or home.d.coins<cost+(4 if home.imprint>=0 else 0))

func news():
	panel("灯 塔 潮 报")
	var d=home.d
	label("守灯人  ·  第 %d 次归航"%d.days,66,103,GOLD)
	var lines=[]
	if d.seen[31]:
		lines=["你在船上，它也在船上。","船下却再也看不到你的倒影。","每第四次挥钩，另一个你也会出手。"]
	elif home.reflected():
		lines=["风暴停了，水面却没有恢复平静。","芦苇湾的倒影比你早一步抬起了竿。","切回普通海况，右键钓它。"]
	elif d.mirror:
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
	label("同行 %d/2    已记录 %d/32    %s"%[home.contract.size(),d.seen.size()-d.seen.count(0),"强韧竿" if d.rod else "木竿"],66,295,FADE)

func pages(count):
	btn(404,294,46,"‹","left")
	label("%d / %d"%[leaf+1,count],488,312,FADE,true)
	btn(531,294,46,"›","right")

func shop():
	var d=home.d
	var market=page=="market"
	panel("渔 市" if market else "海 洋 图 鉴")
	var ids=[]
	for i in home.FISH.size():
		if not market or d.goods[i]>0: ids.append(i)
	var count=maxi(1,ceili(ids.size()/6.0))
	leaf=clampi(leaf,0,count-1)
	if not ids: label("仓库还空着。把鱼带回港后，在这里出售。",320,168,FADE,true)
	for j in 6:
		if j+leaf*6>=ids.size(): break
		var i=ids[j+leaf*6]
		var y=90+j*35
		var f=home.FISH[i]
		if d.seen[i] or d.goods[i]:
			creature(Vector2(79,y),i)
			label(f[0],105,y+4,GOLD)
			label("存 %d"%d.goods[i] if market else "%d cm"%d.seen[i],178,y+4)
			label(f[3] if market or i>=25 else home.PASSIVE[f[2]]+" / "+f[3],238,y+4,FADE)
			if market: btn(475,y-13,102,"卖一条  %d金"%f[1],"sell"+str(i),false,i in home.contract and d.goods[i]==1)
		else:
			label("？   尚未发现",72,y+4,FADE)
			if i==31: label("三海风暴后，故乡的水面",240,y+4,FADE)
			elif i>=25: label(home.WATERS[i-25][0]+"之主",240,y+4,FADE)
			else:
				for area in home.WATERS:
					if i in area[3] or i==area[4] or (i==6 and area[0]=="沉月海"):
						label(area[0]+(" · 偶数潮或活饵" if i==area[4] else ""),240,y+4,FADE)
						break
	label("仅显示库存 · 已预约的猫粮不可卖" if market else "最大纪录 · 持有加成 / 消耗效果",65,310,TEAL)
	pages(count)

func tool_line(t,y):
	var mat=home.MATERIAL[t]
	var gate=home.GATE[t]
	var req=""
	if gate>=0 and not home.d.kills[gate]: req="捕获"+home.FISH[25+gate][0]
	if t==2 and not home.d.blueprint: req="击退追兵"
	label(home.TOOLS[t]+" ×"+str(home.d.tools[t]),62,y+5,GOLD)
	label(home.DESCRIPTION[t],160,y+5)
	if page=="craft":
		var price=home.FISH[mat][0]+" + %d金"%home.COST[t]
		btn(435,y-12,142,req if req else price,"make"+str(t+2 if t<3 else t+3),false,req!="")
	else: btn(454,y-12,119,"卸下" if t in home.pack else "装船","tool"+str(t),t in home.pack,home.d.tools[t]==0)

func workshop():
	var d=home.d
	panel(["船 坞 工 坊","渔 具 配 方","深 海 配 方"][leaf])
	if leaf==0:
		for i in 3:
			var y=93+i*34
			label(["强韧竿","扩建船舱","重造月影"][i],62,y+5,GOLD)
			label(["收线更快，钓线更稳","鱼舱 +2，船体 +2","恢复月光，永久钩伤 +2"][i],160,y+5)
			btn(435,y-12,142,["已安装" if d.rod else "12 金","已安装" if d.boat else "18 金","已完成" if d.mirror else "镜中鱼 ×1"][i],"make"+str([0,1,5][i]))
		for t in 3: tool_line(t,195+t*34)
	else:
		for j in 6:
			var t=3+(leaf-1)*6+j
			if t<home.TOOLS.size(): tool_line(t,92+j*34)
	if d.moon: btn(62,291,191,"归还月影 · 放弃加成","give")
	else: label("器具放进行囊才生效 · 每件用一航",62,309,TEAL)
	pages(3)

func loadout():
	var d=home.d
	if page=="cats":
		panel("猫 屋")
		label("先赠鱼三次培养好感。以后每航再送一条，出发才扣。",63,94,FADE)
		for i in 3:
			var y=133+i*58
			cat(Vector2(80,y),[PAPER,GOLD,FADE][i])
			label(home.SKIPPER[i]+"  %d/3"%d.bond[i],107,y+4,GOLD)
			label(home.JOBS[i],200,y+4)
			label("存 %d"%d.goods[i],370,y+4,FADE)
			var name=("赠 " if d.bond[i]<3 else "邀请 · ")+home.FISH[i][0]
			btn(431,y-13,142,"取消预约" if i in home.contract else name,"cat"+str(i),i in home.contract)
		label("本航预约 %d/2 · 归港或沉船后离船"%home.contract.size(),65,304,TEAL)
		return
	panel(["随 船 器 具","进 阶 器 具","仿 制 夺 招","海 主 遗 物"][leaf])
	for i in 6:
		var y=92+34*i
		if leaf<2: tool_line(leaf*6+i,y)
		elif leaf==3:
			label(home.TROPHY[i],66,y+5,GOLD)
			label(home.BOON[i],156,y+5)
			btn(432,y-12,146,("卸下" if d.trophy==i else ("装备" if d.forged[i] else "铸造 %d 金"%home.FORGE[i])) if d.kills[i] else "捕获"+home.FISH[25+i][0],"relic"+str(i),d.trophy==i,not d.kills[i])
		else:
			label(home.POWERS[i],66,y+5,GOLD)
			label(home.EFFECT[i]+" / "+home.LINK[i],157,y+5)
			btn(439,y-12,137,("取消仿招" if home.imprint==i else "仿制 4 金") if d.echo[i] else "尚未夺过","echo"+str(i),home.imprint==i,not d.echo[i])
	label("海主遗物 · 永久持有，限装一件" if leaf==3 else ("同系活鱼 F 合技 · 仿招限一次" if leaf==2 else "已选 %d/2 · 3 仿招 4 遗物"%home.pack.size()),64,311,TEAL)
	btn(298,295,77,"去海图","chart",true)
	pages(4)

func build():
	panel("甲 板 搭 配")
	if home.d.trophy>=0: label(home.TROPHY[home.d.trophy]+" · "+home.BOON[home.d.trophy],280,95,GOLD)
	var tag=" / ".join(home.pack.map(func(t):return home.TOOLS[t]))
	label("器具   "+(tag if tag else "空装 · 返港工坊制作"),66,94,GOLD)
	for j in home.pack.size(): label(home.DESCRIPTION[home.pack[j]],120,114+j*17,FADE)
	label("活鱼   "+(home.FISH[v.cargo[v.slot]][0]+"   "+home.PASSIVE[v.style()]+"   F "+home.FISH[v.cargo[v.slot]][3] if v.cargo else "空舱"),66,155,TEAL)
	label("Q  "+(home.POWERS[v.power]+" ×%d  "%v.charges+home.EFFECT[v.power] if v.power>=0 else "金钩亮时对敌人按右键，消耗一格潮能"),66,184)
	label("C  "+("切换 "+home.POWERS[v.spare]+" ×%d"%v.spare_uses if v.spare>=0 else "下一次夺招可保留一招备用"),66,205,FADE)
	if v.linked(): label("合技 F · "+home.LINK[v.power]+"  "+home.COMBO[v.power],66,234,GOLD)
	elif v.power>=0 and v.foes: label("配合"+home.PASSIVE[home.MATCHES[v.power]]+"的活鱼，按 F 联动，消耗一条鱼和一招。",66,234)
	else: label("本海 · "+home.BAIT[home.visit]+"作饵可引出深水猎物，也可在偶数潮寻找。",66,234)
	label("海主 · "+("已捕获" if v.landed else (home.hunting(home.visit) if home.hunting(home.visit) else "平静时按 H 挑战")),66,258,GOLD)
	label("三处用过可 T 换潮，耗尽自动换潮。V 切鱼换两枚饵。",66,288,FADE)
	label("Tab 换鱼  /  平静时 F 作饵  /  战斗时 F 消耗  /  I 继续",66,312,TEAL)

func help():
	panel("航 行 手 记")
	var tips=["点击水纹抛竿。圆泡常有小鱼，尖浪会引来危险。","外冲松开左键，回游按住。张力满或空都会脱钩。","挂鱼时只能驾船躲闪。破水后 X 脱钩，猎物留下反扑。","WASD 驾船，空格闪避。按住左键挥钩，I 看搭配，H 挑战海主。","敌人出招后右键夺招，耗 1 格潮能。钓获补 1 格，Q 施放。","Tab 换鱼。战斗 F 消耗鱼获，平静时 F 用鱼诱大物。","右键钓走月影，钩伤 +4，远处水纹变暗。返港可归还。","T 换潮，V 切鱼补饵，B 返港。沉船回原海域西南 E 打捞。","F11 全屏    M 静音    Esc 返回    航行中退出游戏会丢失本航货物"]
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
		"build": build()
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
	elif id=="left" or id=="right":
		var n=4 if page=="pack" else 3
		if page=="book": n=6
		if page=="market": n=maxi(1,ceili((25-home.d.goods.slice(0,25).count(0))/6.0))
		leaf=posmod(leaf+(1 if id=="right" else -1),n)
	elif id=="storm": home.tempest=not home.tempest
	elif id.begins_with("relic"):
		var i=int(id.right(1))
		toast(home.equip(i))
	elif id.begins_with("echo"):
		var i=int(id.right(1))
		if home.d.echo[i]: home.imprint=-1 if home.imprint==i else i
		else: toast("先在海上夺取一次")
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
	elif id.begins_with("sell"): toast(home.sell(int(id.substr(4))))
	elif id.begins_with("make"): toast(home.craft(int(id.substr(4))))
	elif id.begins_with("cat") and id!="cats": toast(home.invite(int(id.right(1))))
	elif id.begins_with("tool"):
		var i=int(id.substr(4))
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
		if page!="sea" or v.ending or v.intro>0: return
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
		KEY_I:
			if page=="build": go("sea")
			elif page=="sea": go("build")
		KEY_ENTER:
			if v and v.ending:
				v.ending=false
				return
			if page=="port": go("chart")
			elif page=="chart": start()
	if page!="sea": return
	if v.ending and e.keycode!=KEY_B: return
	match e.keycode:
		KEY_H: v.challenge()
		KEY_V: v.provision()
		KEY_C: v.swap()
		KEY_T: v.change_tide()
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
	if page=="sea" and not v.ending:
		v.tick(minf(dt,.04),direction())
		if v.hp<=0: dock(true)
	queue_redraw()
