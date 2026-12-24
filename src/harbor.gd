extends "catalog.gd"
const Atlas=preload("atlas.gd")
var d={}
var s={}
var file=""
var error=false
var notice=""
var opt={"assist":false,"music":65,"fx":85,"env":55,"quiet":false,"full":false,"res":0,"vsync":true,"fps":120,"font":12,"toggle":false,"rumble":true,"en":false,"flash":true,"aim":true,"keys":{}}

func array(n,v=0):
	var a=[]
	a.resize(n)
	a.fill(v)
	return a

func _init(path=""):
	file=path
	d={"schema":3,"coins":0,"days":0,"stories":[],"crowns":array(48),"captures":{},"lore":[],"receipts":{},"seen":array(55),"best":array(55),"goods":array(48),
	"open":[true,false,false,false,false,false],"paid":array(6),"marks":array(6),"storms":array(6),
	"clue":array(55),"recipes":array(36),"powers":array(13),"phen":array(4),"made":array(11),"stock":array(6),
	"rod":0,"boat":0,"pack":[],"crew":[],"bond":array(3),"moon":false,"returned":false,"wreck":{},
	"batch":[1,13,17,91,5,21],"track":-1,"tempest":false,"last":0,"end":false,"story":"","cause":"","report":"","trophy":-1}
	if file and FileAccess.file_exists(file):
		if not read_data(file) and not read_data(file+".bak"): error=true

func read_data(p):
	if not FileAccess.file_exists(p): return false
	var f=FileAccess.open(p,FileAccess.READ)
	if not f or f.get_length()<12: return false
	var a=f.get_var(false)
	if not a is Dictionary or not a.has("d") or a.d.get("schema")!=3 or not a.has("s"): return false
	d.merge(a.d,true)
	s=a.s
	return true

func save():
	if not file: return true
	var f=FileAccess.open(file+".next",FileAccess.WRITE)
	if not f:
		error=true
		return false
	f.store_var({"d":d,"s":s},false)
	f.flush()
	var ok=f.get_error()==OK
	f.close()
	var dir=DirAccess.open(file.get_base_dir())
	var name=file.get_file()
	if ok and dir.file_exists(name):
		ok=DirAccess.copy_absolute(ProjectSettings.globalize_path(file),ProjectSettings.globalize_path(file+".bak"))==OK
	if ok: ok=dir.rename(name+".next",name)==OK
	error=not ok
	return ok

func migrate():
	var old=ConfigFile.new()
	if old.load("user://harbor_v1.cfg")!=OK: return false
	var a=old.get_value("port","seen",[])
	var b=old.get_value("port","goods",[])
	for i in mini(32,a.size()):
		var k=NAMES.find(OLD[i])
		d.seen[k]=int(a[i])
		if k<48 and i<b.size(): d.goods[k]=b[i]
	d.coins=old.get_value("port","coins",0)
	var tools=old.get_value("port","tools",[])
	for i in mini(12,tools.size()): d.coins+=tools[i]*[4,3,4,6,7,9,8,10,12,10,14,18][i]
	d.open=old.get_value("port","open",d.open)
	d.moon=old.get_value("port","moon",false)
	d.bond=old.get_value("port","bond",d.bond)
	d.made[9]=int(old.get_value("port","boat",false))
	d.days=1
	d.report="旧图鉴、仓鱼、航区和好感已导入 · 旧工具折金，旧档仍保留"
	unlock()
	return save()

func report_story(k):
	if k not in d.lore:
		d.lore.append(k)
		d.stories.append(k)

func unlock():
	var n=0
	for i in 6:
		if d.seen[48+i]: n+=1
		if i==2 and n>=2 and d.marks[1] and d.marks[2]: d.open[3]=true
	if d.seen.slice(0,8).count(0)<=6: d.open[1]=true
	if d.seen[48] or d.marks[1]: d.open[2]=true
	if d.seen[51] and d.marks[3]: d.open[4]=true
	if not d.seen.slice(48,53).has(0) and d.marks[4]: d.open[5]=true

func goal(i):
	if not d.open[i]: return ["","在芦苇湾捕获两种鱼","收服芦甲将或调查断脊石桥","调查红礁与雷岬航标，收服前三区任意两位海主","校准天文台，收服吞月乌王","前五位海主全部捕获，敲响冻钟"][i]
	if not d.marks[i]: return "寻找"+LAND[i]+"，靠近航标按 E 调查"
	if not d.seen[48+i]: return "沿深色潮沟找到海主，向尾波抛钩"
	if d.end and d.storms.count(0)<=3 and not d.seen[54]: return "平潮芦苇湾 · 泊口船影"
	if d.end: return "风暴潮 · 三海获胜后回到最初的泊口"
	return "可重访追纪录，或探索新海域"

func select_track(i):
	if i>=48 or not (d.seen[i] or d.clue[i]): return false
	d.track=-1 if d.track==i else i
	return save()

func crew_cost():
	var a=d.goods.duplicate()
	for c in d.crew:
		if a[FOOD[c]]>0: a[FOOD[c]]-=1
		else:
			var need=2
			for i in 48:
				if tier(i)==tier(FOOD[c]):
					var n=mini(need,a[i])
					a[i]-=n
					need-=n
			if need: return []
	return a

func reserve(i):
	if i in d.crew: d.crew.erase(i)
	elif d.bond[i]<3:
		if d.goods[FOOD[i]]<=0: return "需要 "+NAMES[FOOD[i]]
		d.goods[FOOD[i]]-=1
		d.bond[i]+=1
	elif d.crew.size()<2: d.crew.append(i)
	else: return "同行至多两只"
	save()
	return "已更新 · 启航才扣同行口粮"

func craft(i):
	var a=CRAFT[i]
	if i<11 and d.made[i]:
		if i<5: d.rod=i+1
		elif i<9: d.boat=i-4
		else: return "已安装"
	elif i>=11 and i-11 in d.pack: d.pack.erase(i-11)
	elif i>=11 and d.stock[i-11]:
		if d.pack.size()>=2: return "工具已满，先卸下一件"
		d.pack.append(i-11)
	else:
		if i==6 and not d.powers[1]: return "先夺取突袭"
		if i>=14 and not d.seen[[49,51,52][i-14]]: return "海主图纸未解锁"
		if d.goods[a[1]]<1 or d.coins<a[2]: return "材料或金币不足"
		d.coins-=a[2]
		d.goods[a[1]]-=1
		if i<11:
			d.made[i]=1
			if i<5: d.rod=i+1
			elif i<9: d.boat=i-4
		else:
			d.stock[i-11]+=1
			if d.pack.size()<2: d.pack.append(i-11)
	save()
	return "已更新 · "+a[0]

func price(i):
	if not d.paid[i] or d.coins<FEE[i]: return 0
	return FEE[i]

func sail(i,rescue=false):
	if s or not d.open[i] or error: return false
	if rescue and (not d.wreck or i!=d.wreck.sea): return false
	var left=crew_cost()
	if not left and rescue:
		d.crew=[]
		left=d.goods.duplicate()
	if not left:
		notice="口粮不足 · 取消预约或准备同体型两条"
		return false
	var old=d.duplicate(true)
	var aid=d.paid[i] and d.coins<FEE[i] and not rescue
	var cost=0 if rescue else price(i)
	var chart=d.wreck.chart.duplicate(true) if rescue else Atlas.new().chart(i,d.batch[i],d.track,d.days==0 and i==0)
	d.goods=left
	d.last=i
	d.coins-=cost
	d.paid[i]=1
	var pack=d.pack.duplicate()
	for t in pack: d.stock[t]-=1
	d.pack.clear()
	s={"sea":i,"map":chart,"node":12,"rooms":{},"cost":cost,"aid":aid,"storm":d.tempest and d.end,
	"cargo_bonus":0,"gift":false,"hp":8,"maxhp":8,"tide":1,"bait":12,"cap":10 if d.made[9] else 8,"bag":[],"slot":0,"tools":pack,
	"power":-1,"uses":0,"bonus":0,"env":-1,"charges":0,"light":0.0,"moon":d.moon,"taken":false,
	"earn":0,"first":false,"hunt":false,"won":false,"active":false,"cat":2 in d.crew,
	"rescue":d.wreck if rescue else {},"rope":0,"retry":false,"counter":0,"time":0.0,"track":d.track,
	"last_hit":"","env_used":false,"prism":d.made[10] and d.returned,"new":[],"sent":[],"weather":chart.weather}
	d.wreck={}
	d.cause=""
	if not save():
		d=old
		s={}
		return false
	return true

func unload(item):
	if item.id==-1: d.coins+=8
	elif item.id<=-2: d.stock[-2-item.id]+=1
	else:
		d.goods[item.id]+=1
		if item.get("crown",false): d.coins+=2

func finish(lost=false,release_moon=false):
	if not s: return
	var i=s.sea
	var cash=d.coins
	for t in s.tools: s.bag.append({"id":-2-t,"trait":-1,"saved":false})
	if lost:
		d.cause=s.last_hit
		var box=s.bag.filter(func(a):return not a.saved)
		d.wreck={"sea":i,"node":s.node if s.map.nodes.find(s.node)!=9 else s.map.links[s.node][0],"bag":box,"chart":s.map,"rooms":s.rooms}
		d.report="沉船 · "+d.cause+" · 原海域可免费救捞一次"
	else:
		for a in s.bag: unload(a)
		var reward=maxi(s.cost if s.hunt else 0,(FEE[i]+10 if s.first else 6) if s.won else 0)
		d.coins+=maxi(0,s.earn+reward-(FEE[i] if s.aid else 0))
		if s.taken:
			d.moon=not release_moon
			if release_moon: d.returned=true
		if s.won: report_story(3+i)
		if s.won and d.seen[54]: report_story(9)
		d.report="返港 · 新纪录 %d  ·  到账 %d 金  ·  货物 %d"%[s.new.size(),d.coins-cash,s.bag.size()]
		if s.won and i==5 and not d.end:
			d.end=true
			d.story="灯芯重燃 · "+("发光的鱼群接过了引航的工作" if d.moon else "潮头重新映出了银色的航道")
	if s.active: d.batch[i]+=1
	else:
		var receipt=[]
		for node in s.rooms:
			if s.rooms[node].used: receipt.append(node)
		d.receipts[i]=[s.map.key,receipt]
	d.days+=1
	s={}
	unlock()
	save()
