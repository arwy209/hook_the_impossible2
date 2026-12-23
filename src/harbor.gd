extends "catalog.gd"

const SAVE = "user://harbor_v1.cfg"
var path = SAVE
var d = {
	"forged":[false,false,false,false,false,false],"trophy":-1, "storms":[0,0,0,0,0,0],"version":2, "bond":[0,0,0], "kills":[0,0,0,0,0,0], "wins":[0,0,0,0,0,0], "echo":[false,false,false,false,false,false], "coins":0, "days":0, "rod":false, "boat":false,
	"seen":[0,0,0,0,0,0,0], "goods":[0,0,0,0,0,0,0],
	"tools":[0,0,0], "moon":false, "mirror":false,
	"cats":[false,false,false], "crew":[], "wreck":[], "place":-1,
	"open":[true,false,false,false], "blueprint":false
}
var failed=false
var pack=[]
var contract=[]
var imprint=-1
var tempest=false
var visit=0
var last=""

func _init():
	upgrade()

func upgrade():
	for entry in [["seen",FISH.size(),0],["goods",FISH.size(),0],["open",WATERS.size(),false],["tools",TOOLS.size(),0]]:
		while d[entry[0]].size()<entry[1]: d[entry[0]].append(entry[2])
	for i in 3:
		if d.cats[i]: d.bond[i]=3
	d.crew=[]
	d.version=2

func restore():
	var cfg=ConfigFile.new()
	if cfg.load(path)==OK:
		if path==SAVE and not cfg.has_section_key("port","version") and not FileAccess.file_exists("user://before_tide_hunts.cfg"):
			cfg.save("user://before_tide_hunts.cfg")
		for k in d:
			d[k]=cfg.get_value("port",k,d[k])
	upgrade()
	refresh()

func save():
	refresh()
	var cfg=ConfigFile.new()
	for k in d: cfg.set_value("port",k,d[k])
	failed=cfg.save(path)!=OK

func refresh():
	if d.seen.size()-d.seen.count(0)>=2: d.open[1]=true
	if d.rod: d.open[2]=true
	if d.seen[3]>0 and (d.moon or d.mirror): d.open[3]=true

	if d.mirror and d.kills.slice(0,4).min()>0: d.open[4]=true
	if d.kills[4]>0 and d.seen[20]>0: d.open[5]=true

func condition(i):
	return ["","记录两种鱼获","在工坊装上强韧竿","钓获响雷鳗，并钓走月影","完成还月，捕获前四海之主","捕获碎冰独角与白脊鳐"][i]

func reflected():
	return d.storms.count(0)<=3 and d.mirror and d.kills.min()>0

func goal():
	if reflected() and not d.seen[31]: return "在平静的芦苇湾，右键钓起船下的倒影"

	if not d.open[1]: return "记录两种鱼获，打开红礁滩航道"
	if not d.rod: return "存 12 金，在工坊换一根强韧竿"
	if not d.seen[3]: return "去鸣雷岬，带一条响雷鳗上船"
	if not d.open[3]: return "在海上寻找月影，右键将它钓起"
	if not d.mirror and not d.moon: return "右键钓起海上的月影，才能见到镜中鱼"
	if not d.mirror: return "在沉月海寻找镜中鱼，带回工坊还月"
	for i in 6:
		if not d.open[i]: return condition(i)+"，解锁"+WATERS[i][0]
		if not d.kills[i]: return "去"+WATERS[i][0]+"猎取"+FISH[25+i][0]+" · 海图查看条件"
	return "风暴潮 %d/6 · 胜过三海再回芦苇湾寻找倒影"%(6-d.storms.count(0)) if d.storms.min()==0 else "风暴潮全制霸 · 六座灯塔为你而亮"

func depart(i):
	if i<0 or i>=WATERS.size() or not d.open[i]: return false
	if d.coins<WATERS[i][1]: return false
	for t in pack:
		if d.tools[t]<1: return false
	for c in contract:
		if d.goods[c]<1 or d.bond[c]<3: return false
	if imprint>=0:
		if not d.echo[imprint] or d.coins<WATERS[i][1]+4: return false
		d.coins-=4
	d.crew=contract.duplicate()
	for cat in d.crew: d.goods[cat]-=1
	contract.clear()
	d.coins-=WATERS[i][1]
	for t in pack: d.tools[t]-=1
	d.days+=1
	visit=i
	save()
	return true

func land(id,cm):
	d.seen[id]=max(d.seen[id],cm)
	save()

func return_to_port(cargo,loot,lost):
	if lost:
		if cargo.size() and d.place<0:
			d.wreck=cargo.duplicate()
			d.place=visit
			last="沉船 · 鱼舱漂在"+WATERS[visit][0]+"，下次可打捞"
		elif d.place>=0: last="沉船 · 旧漂流箱保留，本次货物损失"
		else: last="沉船 · 船已修好，图鉴仍保留"
	else:
		for i in cargo: d.goods[i]+=1
		d.coins+=loot
		last="平安靠岸 · 入库 %d 条，带回 %d 金"%[cargo.size(),loot]
	pack.clear()
	d.crew=[]
	tempest=false
	imprint=-1
	save()

func sell(i):
	if d.goods[i]<=int(i in contract): return "没有可售余量，已预约的猫粮不能卖"
	if d.goods[i]<=0: return "仓里没有这条鱼"
	d.goods[i]-=1
	d.coins+=FISH[i][1]
	save()
	return "售出"+FISH[i][0]+"  +%d 金"%FISH[i][1]

func craft(i):
	if i==5:
		if d.mirror: return "潮镜已嵌入船头"
		if not d.moon or d.goods[6]<1: return "带着失去的月影和镜中鱼回来"
		d.goods[6]-=1
		d.moon=false
		d.mirror=true
	elif i<2:
		var key=["rod","boat"][i]
		if d[key]: return "已经安装"
		var price=[12,18][i]
		if d.coins<price: return "金币不足，去渔市卖鱼"
		d.coins-=price
		d[key]=true
	else:
		var t=i-2 if i<5 else i-3
		if t>=TOOLS.size(): return "未知配方"
		if GATE[t]>=0 and d.kills[GATE[t]]==0: return "捕获"+FISH[25+GATE[t]][0]+"可解锁"
		if t==2 and not d.blueprint: return "击退一次追兵，获得鱼灯图纸"
		if d.goods[MATERIAL[t]]<=int(MATERIAL[t] in contract) or d.coins<COST[t]: return "材料或金币不足"
		d.goods[MATERIAL[t]]-=1
		d.coins-=COST[t]
		d.tools[t]+=1
	save()
	return "月光回到海上，潮镜留在船头" if i==5 else "工坊已完成制作"

func invite(i):
	if i in contract:
		contract.erase(i)
		return "取消邀请，鱼仍在仓库"
	if d.goods[i]<1: return "仓库需要一条"+FISH[i][0]
	if d.bond[i]<3:
		d.goods[i]-=1
		d.bond[i]+=1
		d.cats[i]=d.bond[i]==3
		save()
		return "信任已满，再备一条鱼可邀请一航" if d.cats[i] else "亲近了一些 · 好感 %d/3"%d.bond[i]
	if contract.size()>=2: return "船上只有两个同伴席位"
	contract.append(i)
	return "已预约一航 · 出航时扣一条"+FISH[i][0]

func equip(i):
	if not d.kills[i]: return "尚未钓起"+FISH[25+i][0]
	if not d.forged[i]:
		if d.coins<FORGE[i]: return "金币不足，打造后永久保留"
		d.coins-=FORGE[i]
		d.forged[i]=true
	d.trophy=-1 if d.trophy==i else i
	save()
	return "已卸下" if d.trophy<0 else "已装备"+TROPHY[i]

func hunting(i):
	var known=0
	var counted=[]
	for id in WATERS[i][3]+[WATERS[i][4]]:
		if id in counted: continue
		counted.append(id)
		if d.seen[id]>0: known+=1
	var need=2 if i<2 else 3
	if known<need: return "记录本地鱼获 %d/%d"%[known,need]
	if d.wins[i]==0: return "击退本海追兵一次"
	if i>=2 and not d.seen[WATERS[i][4]]: return "用"+BAIT[i]+"作饵，钓起深水猎物"
	return ""
