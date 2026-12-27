extends "main.gd"
const Port=preload("run_home.gd")
const Run=preload("expedition.gd")
func book_kind(i):
	return H.KING[i-48] if i>=48 else ([7,0,4][i%8] if H.tier(i)==0 else H.FAMILY[i])
func book_trait(i):
	return Run.TRAIT[book_kind(i)]
func log_detail():
	var i=details
	var d=home.d
	panel(H.NAMES[i] if d.seen[i] else "未知猎物")
	label(H.SEA[int(i/8) if i<48 else (i-48 if i<54 else 0)],130,112,TEAL)
	if d.seen[i]:
		species(Vector2(82,110),i)
		label("最大 %d cm    捕获 %d 次"%[d.best[i],d.seen[i]],300,112)
		if i<48:label("金冠" if d.crowns[i] else "金冠 %d cm"%ceili(H.cm(i)*1.16),476,112,GOLD)
		label("挂链   每击 %d 点，出击消耗 1 血"%[4,6,9,12][H.tier(i)],62,162)
		label("活饵   "+book_trait(i)+"  ·  "+Run.EFFECT[book_kind(i)],62,192,GOLD)
		label(["浅滩用普通饵","在猎场试试普通饵","险滩用活饵或血饵","收服破势的海主"][H.tier(i)] if i!=54 else "三处风暴海域通关后，在平潮暗礁寻找",62,222,TEAL)
	if i<48:
		label("追踪提高在适合水域的咬钩机会",62,290,FADE)
		btn(395,270,160,"取消追踪" if d.track==i else "追踪","track"+str(i),d.track==i)
func path(i):
	return test_path if test_path else "user://tide_r3_%d.save"%i
func _ready():
	config_path="user://r2_display.cfg"
	if not test_path:
		for i in 3:
			import_slot("user://expedition_%d.save"%i,path(i))
	super._ready()
func import_slot(src,dst):
	if FileAccess.file_exists(dst) or FileAccess.file_exists(dst+".bak") or FileAccess.file_exists(dst+".imported"):return
	if not FileAccess.file_exists(src) and not FileAccess.file_exists(src+".bak"):return
	var previous=Port.new(src)
	if previous.error:return
	previous.file=dst
	if previous.save():
		var marker=FileAccess.open(dst+".imported",FileAccess.WRITE)
		if marker:marker.store_string("R2")
func start(i,old=false):
	var opts=home.opt
	slot=i
	home=Port.new(path(i))
	home.opt=opts
	home.init_meta()
	apply_options()
	if home.error:return toast("读档失败，原档已保留")
	if home.s:
		launch(true)
	elif home.d.days:go("port")
	else:depart()
func depart():
	home.begin(randi()%10000000)
	if home.s:launch()
func launch(resume=false):
	v=Run.new(home)
	v.cue.connect(on_audio)
	pointer=Vector2(390,162)
	go("sea")
	restart=2. if resume else 0.
	sound.play("open")
	if not resume and v.s.floor>1:
		v.halt=1.65
		v.say("进入 "+H.SEA[v.s.sea])
func finish_port(lost=false):
	if study:
		atelier_run(study)
		return
	v=null
	sound.play("loss" if lost else "victory")
	go("defeat" if lost else "win")
var gallery=0
func collection(d):
	var ids=d.get("arrivals",[]).duplicate()
	for i in 55:
		if d.seen[i] and not i in ids:ids.append(i)
	return ids
func draw_port():
	var d=home.d
	box(0,0,640,34,INK)
	label("拾潮港     /     完成 %d 航    ·    通关 %d"%( [d.days,d.wins]),18,22,GOLD)
	btn(532,5,92,"设置","settings")
	box(32,60,267,166,Color("101d32ea"))
	label("选一名钓手",50,88,GOLD,false,18)
	for j in 4:
		btn(48+j%2*120,102+int(j/2)*34,112,Port.HERO[j] if home.unlocked(j) else "未解锁","hero"+str(j),d.hero==j)
	label(["随机装备与船体","重绞盘开局","潮能 2 · 生命 7","初始幸运鳞"][d.hero],52,198,PAPER)
	var ids=collection(d)
	tank(324,64,270,121,ids.slice(0,7),ids.size())
	btn(323,193,272,"潮汐水族馆    %d / 55"%ids.size(),"museum")
	btn(44,245,126,"海洋图鉴","book")
	btn(181,245,126,"研究委托","contracts")
	btn(319,245,126,"同行猫","crew")
	if not d.end:btn(457,245,126,"船体彩绘","paint")
	if d.end:btn(457,245,126,"风暴" if d.storm_mode else "平潮","storm")
	btn(44,288,401,"开始四层远征","depart",true)
	btn(457,288,126,"回标题","title")
func panel(title,back=true):
	box(0,0,640,360,Color("060d1ebd"))
	box(27,21,586,322,Color("050f20"))
	box(30,18,580,320,Color("142b40"))
	box(33,21,574,314,Color("0c1c30"))
	box(34,22,572,40,Color("17344a"))
	box(36,24,3,36,GOLD)
	box(34,62,572,1,Color("52808a"))
	for x in [32,603]:
		for y in [20,330]:box(x,y,5,5,GOLD)
	label(title,51,48,PAPER,false,18)
	if back:btn(516,30,76,"返回","back")
	if v:
		box(414,29,92,27,INK)
		label(str(v.s.earn)+" 金",443,48,GOLD)
func line(a):
	var names=[Run.TRAIT[a.kind]+(" +3攻击" if a.get("fusion",false) else "")]
	for t in a.mods:names.append(Run.TRAIT[t])
	return " / ".join(names)
func misc():
	var s=home.s
	var d=home.d
	match page:
		"pending":
			panel("鱼舱已满    /    留下哪条？",false)
			var f=v.pending
			species(Vector2(81,99),f.id)
			label("新鱼  "+H.NAMES[f.id]+"   "+line(f)+"    %d/%d 血"%[f.hp,f.max],118,103,GOLD)
			for j in s.bag.size():
				var a=s.bag[j]
				var y=149+j*43
				species(Vector2(81,y),a.id)
				label(H.NAMES[a.id]+"   "+line(a)+"    %d/%d 血"%[a.hp,a.max],118,y+5,TEAL)
				btn(434,y-12,142,"换掉它","replace"+str(j))
			btn(62,282,514,"放弃新鱼，保留原来的三条","discard")
		"map":
			panel("第 %d 层    %s"%[s.floor,H.SEA[s.sea]])
			atlas_at(93,100,59,true)
			label("金圈是你 · 空圈还没去过",331,109,GOLD)
			label("红星  海主     青星  商船",331,148)
			label("白星  异象     黄星  打捞",331,176)
			label("顺着金色浪口开船，可以绕开猎场。",331,220)
			label("猎物破水后，清掉追兵才能走。",331,245)
			btn(331,286,216,"回船","back",true)
		"pause":
			panel("暂停   /   第 %d 层"%s.floor)
			label("船体 %d/%d    潮能 %d/3    打捞锚 %d    最近受伤 %s"%[s.hp,s.maxhp,s.tide,s.anchors,s.last_hit],53,98)
			for i in 6:btn(55+i%2*265,126+int(i/2)*47,250,["继续","鱼舱","竿与道具","设置","操作","保存回标题"][i],["back","bag","build","settings","help","title"][i],i==0)
			btn(55,276,515,"结束本局" if armed!="endrun" else "再按一次放弃本局装备","endrun")
		"help":
			panel("怎么打")
			var info=["左键点水纹，漂沉再按住。外冲松开。Shift 强拉会伤鱼。","破水后 X 放怪，或躲着追兵收线。空格闪避。","按住左键挥钩。敌人收招露金环，靠近按住右键。","往后拉，金圈合上就松开。成功后本局每次出钩都带这招。","F 换饵。I 挂鱼上链，钩中敌人它会跟着打，每次攻击耗 1 血。","Q 花 1 潮清弹。捕获危险鱼或每层首次空钩清场 +1 潮。","海主破势后，左键收服或 E 拿奖励。B 看本局道具。"]
			for i in info.size():label(info[i],55,94+31*i)
		"bag","bait":
			var bag=page=="bag"
			panel("战斗鱼链   /   每次出击耗 1 血" if bag else "这次用什么饵？")
			for j in 3:
				var y=77+j*58
				box(46,y,545,52,DEEP)
				if j>=s.bag.size():
					label("空位",65,y+30,FADE)
					continue
				var a=s.bag[j]
				species(Vector2(70,y+25),a.id)
				label(H.NAMES[a.id]+"    %d/%d  ·  "%[a.hp,a.max]+["虚弱","受伤","健壮"][v.quality(a)],95,y+20,GOLD)
				mark(Vector2(96,y+36),a.kind,tint(a.kind))
				label(line(a),108,y+40,TEAL)
				if bag:
					btn(347,y+14,105,"卸下" if v.armed(a) else "挂上链","mount"+str(j),v.armed(a))
					btn(462,y+14,113,"交付" if v.role()==6 else "用作饵",("send" if v.role()==6 else "feed")+str(j),false,not v.room.foes.is_empty())
				else:btn(391,y+14,168,"喂给海主" if v.role()==9 else "当活饵","feed"+str(j))
			if bag:
				label("出击耗 1 血。喂同源饵，敌人多 8 血，钓获后多 3 血和 3 攻。",55,275,TEAL)
				btn(55,291,240,"看鱼竿与道具","build")
				btn(318,291,245,"回船","back",true)
			else:
				btn(46,262,162,"免费引出海主" if v.role()==9 else "普通饵 ×"+str(s.bait),"plain",true)
				btn(220,262,163,"血饵  −1 生命","blood",false,s.hp<2)
				if v.role()!=9:btn(395,262,195,"空钩引战 · 没有鱼获","empty")
				elif s.sea==5 and s.moon:btn(395,262,195,"喂月影 · 失去镜钩","feedmoon")
				label("提竿消耗整条活鱼。血饵抛竿扣血。空钩本层首次清场 +1 潮。", 50,312,FADE)
		"build":
			panel("鱼竿与装备")
			var cards=[]
			for t in s.traits:cards.append(["竿技",t,Run.TRAIT[t],Run.EFFECT[t]])
			for t in s.gear:cards.append(["装备",t,Port.ITEMS[t],Port.INFO[t]])
			for t in s.nature:cards.append(["异象",t,["无流","无浪","无雷","无月","冰潮","倒影"][t],"本航生效"])
			for j in mini(6,cards.size()-6*leaf):
				var r=cards[j+6*leaf]
				var y=90+j*36
				box(46,y-17,548,34,DEEP)
				if r[0]=="装备":relic(Vector2(71,y),r[1])
				else:mark(Vector2(71,y),r[1],tint(r[1]))
				label(r[0],100,y+5,GOLD if r[0]=="装备" else TEAL)
				label(r[2],160,y+5)
				label(r[3],267,y+5,FADE)
			list=cards
			pages(cards.size(),6)
		"trade","prize","loot":
			var shop=page=="trade"
			panel("海上集市" if shop else "选一件带走",shop)
			var offers=s.store if shop else s.offer
			for j in offers.size():
				var i=offers[j]
				var x=49+j*183
				var cost=home.price_for(i)
				var bought=i in s.gear
				box(x,74,175,148,DEEP)
				box(x,74,175,2,Color(DYE[i]))
				var q=Vector2(x+87,102+sin(clock*3+j)*2)
				dot(q,22,Color("0b2031"))
				loop(q,21,Color(DYE[i],.42))
				relic(q,i)
				label(Port.ITEMS[i],x+87,143,GOLD,true)
				label(Port.INFO[i].left(13),x+87,163,PAPER,true)
				label(Port.INFO[i].substr(13),x+87,178,PAPER,true)
				btn(x+10,189,155,("已买" if bought else str(cost)+" 金") if shop else "装上",("buy" if shop else "pick")+str(j),false,bought or (shop and s.earn<cost))
			if not offers:label("这片海的装备已收齐",320,145,GOLD,true)
			if shop:
				for j in 3:btn(45+184*j,231,173,["饵 +1   3 金","修船 +1   5 金","锚 +1   5 金"][j],"supply"+str(j),false,j in s.stocked)
				btn(45,279,259,"研究所交鱼","bag")
				var fee=2+s.get("roll",0)*2
				btn(321,279,270,"换一批   %d 金"%fee,"roll",false,s.earn<fee or not home.available())
			else:btn(50,273,535,"全都放弃，拿 3 金","cash")
		"cross":
			panel("海主已破   /   选择下一段航道",false)
			var paths=home.routes()
			for j in paths.size():
				var k=paths[j]
				box(57+j*262,93,250,110,Color(H.PALETTE[k]))
				beast(k,clock*4,false,Vector2(182+j*262,143),1.25)
				btn(57+j*262,212,250,H.SEA[k],"nextsea"+str(k),j==0)
			if paths.size()==1:label("图鉴里记录的猎物会打开新的航道。",58,267,FADE)
			btn(57,287,250,"层末交付","deliver")
		"deliver":
			panel("本层可送走一条委托鱼")
			for j in s.bag.size():btn(58,99+j*50,500,H.NAMES[s.bag[j].id],"send"+str(j))
			label("需要银梭、盾蟹、响雷鳗，各一条。", 60,292)
		"win","defeat":
			panel("港灯重燃" if page=="win" else "船沉了",false)
			label(d.cause if page=="win" else "最后一击   "+d.cause,70,121,GOLD,false,18)
			label(d.report,70,166)
			label("水族馆新增 %d 种   ·   已捕获 %d / 55"%[d.get("arrivals",[]).size(),collection(d).size()],70,204,TEAL)
			btn(70,219,206,"去看新鱼","museum")
			btn( 60,266,242,"再来一局","depart",true)
			btn(320,266,242,"回港","port")
		"museum":
			var ids=collection(d)
			panel("潮汐水族馆    %d / 55"%ids.size())
			var order=[]
			for i in mini(10,ids.size()):order.append(ids[(gallery+i)%ids.size()])
			tank(52,78,536,151,order,ids.size())
			if order:
				var k=order.front()
				species(Vector2(81,263),k)
				label(H.NAMES[k]+"   "+str(d.best[k])+" cm",111,256,GOLD)
				label("捕获 %d 次   ·   "%d.seen[k]+book_trait(k),111,276,TEAL)
				if k<48:btn(245,248,94,"取消追踪" if d.track==k else "下航追踪","track"+str(k),d.track==k)
				btn(348,248,110,"上一条","prevfish")
				btn(470,248,110,"下一条","nextfish")
			else:label("第一次钓到的鱼会在这里展出。",320,260,FADE,true)
			btn(52,295,250,"图鉴与体长纪录","book")
			btn(319,295,266,"研究委托与解锁","contracts")
		"contracts":
			panel("研究所    /    航海成就")
			for j in 3:
				var i=[0,3,20][j]
				species(Vector2(90+j*165,107),i)
				label(H.NAMES[i],113+j*165,106,GOLD)
				label("已交付" if i in d.delivered else "未交付",113+j*165,125,TEAL)
			label("商船或层末交付。交齐三种解锁研究员。",62,161)
			label("鸣雷岬   近海鱼种 %d / 2      碎冰湾   巨物 %d / 1"%[mini(2,8-d.seen.slice(0,8).count(0)),int(d.high>=2)],62,197,TEAL)
			label("老渔夫   海主 %d / 2          偷潮者   竿技 %d / 3"%[mini(2,6-d.seen.slice(48,54).count(0)),mini(3,d.rods.size())],62,228)
			label("水族馆收集 3 种长出珊瑚，8 种点亮沉灯。",62,261,GOLD)
			btn(63,290,245,"水族馆","museum")
			btn(319,290,245,"船体彩绘","paint")
		"paint":
			panel("船坞   /   收藏彩绘")
			for j in 4:
				var y=96+j*61
				paint_ship(Vector2(96,y),j)
				label(["夕照","金冠","深渊","镜海"][j],149,y+4,GOLD)
				label(["初始船体","钓到一条金冠鱼","钓起三种海主","钓起自己的倒影"][j],227,y+4)
				btn(426,y-13,142,"已装备" if d.paint==j else ("换上" if home.liveries()[j] else "未解锁"),"hull"+str(j),d.paint==j,not home.liveries()[j])
		"crew":
			panel("同行猫")
			for j in 3:btn(60,88+53*j,520,H.CAT[j]+"   "+["寻找鱼群","照亮黑暗","断线时救回一次"][j],"pet"+str(j),d.pet==j,d.days<=j)
			label("每完成一航多开放一只。再点一次取消。",62,283)
		_:super.misc()
func back():
	if page in ["prize","cross","loot","win","defeat"]:return
	if page=="deliver":return go("cross")
	super.back()
func run_action(a):
	if a=="study":return atelier_run(2)
	if study and a in ["title","port","restart","start","quitrun"]:
		return atelier_run(0)
	var i=a.to_int()
	var s=home.s
	var d=home.d
	if a in ["powers","museum"]:
		gallery=0
		return go("museum")
	if a in ["contracts","paint"]:return go(a)
	if a.begins_with("hull"):
		if home.liveries()[i]:
			d.paint=i
			home.save()
		return
	if a in ["prevfish","nextfish"]:
		gallery=posmod(gallery+(1 if a=="nextfish" else -1),maxi(1,collection(d).size()))
		return
	if page=="pending" and a=="back":return
	if a=="depart":return depart()
	if a=="port":return go("port")
	if a=="storm":
		d.storm_mode=not d.storm_mode
		home.save()
		return
	if a.begins_with("hero"):
		if not home.unlocked(i):return toast(Port.REQUIRE[i])
		d.hero=i
		home.save()
		return
	if a.begins_with("pet"):
		d.pet=i if d.pet!=i else -1
		home.save()
		return
	if a in ["museum","crew","deliver","build","bag","help"]:return go(a)
	if page=="build" and a in ["prev","next"]:
		leaf=posmod(leaf+(1 if a=="next" else -1),ceili(list.size()/6.))
		return
	if a=="endrun":
		if armed!=a:armed=a;return
		s.last_hit="主动结束"
		home.finish(true)
		return finish_port(true)
	if a.begins_with("nextsea"):
		home.advance(i)
		return launch()
	if a.begins_with("pick") or a=="cash":
		if a=="cash":s.earn+=3
		else:home.give(s.offer[i])
		if page=="prize" and s.floor==4:
			home.finish()
			return finish_port()
		s.menu="cross" if page=="prize" else ""
		v.persist()
		return go("cross" if s.menu else "sea")
	if a.begins_with("send"):
		var fish=s.bag[i]
		if s.gifted:return toast("本层已经送过一条")
		if not fish.id in [0,3,20] or fish.id in d.delivered:return toast("还需银梭、盾蟹、响雷鳗，各一条，不重复收")
		s.gifted=true
		d.delivered.append(fish.id)
		v.eat(fish)
		v.persist()
		go("cross" if s.menu else "sea")
		return toast("交付完成")
	if a.begins_with("supply"):
		var cost=[3,5,5][i]
		if s.earn<cost:return toast("金币不足")
		if i==0 and s.bait>=8 or i==1 and s.hp>=s.maxhp:return toast("已满")
		s.earn-=cost
		s.stocked.append(i)
		if i==0:s.bait+=1
		if i==1:s.hp+=1
		if i==2:s.anchors+=1
		v.persist()
		return
	if a=="roll":
		var cost=2+s.get("roll",0)*2
		if s.earn<cost or not home.available():return
		s.earn-=cost
		s.roll=s.get("roll",0)+1
		s.store=home.pool(s.map.key+s.roll*17,3,"reroll")
		v.persist()
		return
	if a.begins_with("buy"):
		var cost=home.price_for(s.store[i])
		if s.earn<cost or s.store[i] in s.gear:return
		s.earn-=cost
		home.give(s.store[i])
		v.persist()
		return
	if a in ["plain","blood","empty","feedmoon"] or a.begins_with("feed"):
		if v.fish or v.room.foes:return toast("战斗结束再换饵")
		s.bait_kind={"plain":-1,"blood":-2,"empty":-3,"feedmoon":-4}.get(a,0)
		if s.bait_kind==0:
			s.bait_kind=s.bag[i].serial
			s.mounted.erase(s.bait_kind)
		go("sea")
		v.persist()
		return
	if a.begins_with("mount"):
		if v.fish or v.pull:return toast("先收线")
		if v.timers.has("swap"):return toast("换鱼冷却中")
		v.mount(s.bag[i])
		v.timers.swap=2.
		v.persist()
		return go("sea")
	if a=="discard" or a.begins_with("replace"):
		if a!="discard":
			v.eat(s.bag[i])
			s.bag.append(v.pending)
			v.mount(v.pending)
		v.pending={}
		v.persist()
		return go("sea")
	super.run_action(a)
func act(key):
	if page!="sea" or restart>0:return
	var s=v.s
	match key:
		KEY_B:go("build")
		KEY_F:
			if v.fish:return
			if v.room.foes:go("bag")
			else:go("bait")
		KEY_1:
			if s.anchors>0 and v.room.foes:
				s.anchors-=1
				for e in v.room.foes:e.stun=1.5
				v.say("锚链定住了敌人")
		KEY_E:
			if v.fish and v.fish.stage=="broken":
				v.fish={}
				v.boss_win()
				v.persist()
			elif v.ready_for_port():
				if v.role()==6:go("trade")
				if v.role() in [7,13] and not v.room.used and not v.room.pools:
					if s.anchors==0:return v.say("需要打捞锚 · 去商船补给")
					s.anchors-=1
					v.room.used=true
					s.offer=home.pool(s.map.key+s.node+21,3)
					s.menu="loot"
					v.persist()
		KEY_Q:v.pulse()
		KEY_2:go("bag")
		KEY_3:go("build")
		KEY_SHIFT:v.force()
		_:super.act(key)
var study=0
func atelier_run(mode):
	if not study and page!="title":return
	var opts=home.opt
	home=Port.new()
	home.opt=opts
	foam.clear()
	study=mode
	if mode==0:
		v=null
		go("title")
		return
	home.begin(1732)
	launch()
	var s=v.s
	if mode==1:
		v.say("银梭 · 点水纹抛竿，漂沉后再按左键")
		return
	v.enter(s.map.nodes[1 if mode==2 else 9])
	v.ship=Vector2(219,185)
	v.aim=Vector2.RIGHT
	var shrimp=v.new_fish(2,{"mods":[],"cm":12,"wounds":0})
	s.bag.append(shrimp)
	s.bait_kind=shrimp.serial
	var fish=v.new_fish(0,{"mods":[],"cm":15,"wounds":0})
	s.bag.append(fish)
	v.mount(fish)
	fish.p=v.ship+Vector2(-30,15)
	v.fixed_catch=3 if mode==2 else 48
	s.tide=3
	v.say("虾饵已装好 · 左键抛竿试试")
func _input(e):
	if e is InputEventKey and e.pressed and not e.echo and recording<0:
		if (page=="title" or study) and e.keycode in [KEY_F6,KEY_F7,KEY_F8,KEY_F9]:
			atelier_run({KEY_F6:1,KEY_F7:2,KEY_F8:3,KEY_F9:0}[e.keycode])
			return
		if study and e.keycode==KEY_ESCAPE:
			atelier_run(0)
			return
	if e is InputEventKey and e.pressed and not e.echo and ((page=="build" and mapped(e.keycode)==KEY_B) or (page=="bait" and mapped(e.keycode)==KEY_F)):return back()
	if page=="sea" and v and restart<=0:
		if (e is InputEventMouseButton and e.button_index==2 and not e.pressed) or (e is InputEventKey and mapped(e.keycode)==KEY_T and not e.pressed) or (e is InputEventJoypadMotion and e.axis==JOY_AXIS_TRIGGER_LEFT and e.axis_value<.2):v.release()
	super._input(e)
func _physics_process(dt):
	super._physics_process(dt)
	if v and page=="sea" and v.s.menu:go(v.s.menu)
