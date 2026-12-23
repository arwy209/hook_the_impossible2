extends RefCounted

# Permanent inventory. A voyage never writes cargo directly into the warehouse.
const FISH = [
	["银梭", 3, "平静", "抛出银梭，击中最近的敌人"],
	["灯笼虾", 5, "平静", "放出冷光，修复 2 点船体"],
	["盾蟹", 9, "护巢", "撞退敌群，并震晕它们"],
	["响雷鳗", 13, "放电", "电击场上所有敌人"],
	["雾墨章", 16, "墨潮", "喷出墨汁，敌群停顿 4 秒"],
	["月帆鲸", 30, "巨浪", "掀起巨浪，重创所有敌人"],
	["镜中鱼", 45, "静水", "无月之海的倒影，可用于还月仪式"]
]
const WATERS = [
	["芦苇湾",0,"近岸 · 轻柔水纹适合练竿",[0,1,0,2,1]],
	["红礁滩",5,"礁群 · 礁洞里有护巢的生物",[1,2,4,0,2]],
	["鸣雷岬",10,"雷雨 · 留意电光，竿线容易绷断",[3,1,3,4,2]],
	["沉月海",16,"深海 · 巨物会把船拖向礁岸",[5,3,4,5,1]]
]
const TOOLS = ["线轮油","补船板","鱼灯"]
const COST = [4,3,4]
const MATERIAL = [0,2,1]
const DESCRIPTION = ["全程收线更快","自动抵挡首次伤害","平静的鱼点会泛金光"]
const SAVE = "user://harbor_v1.cfg"
var path = SAVE
var d = {
	"coins":0, "days":0, "rod":false, "boat":false,
	"seen":[0,0,0,0,0,0,0], "goods":[0,0,0,0,0,0,0],
	"tools":[0,0,0], "moon":false, "mirror":false,
	"cats":[false,false,false], "crew":[], "wreck":[], "place":-1,
	"open":[true,false,false,false], "blueprint":false
}
var failed=false
var pack=[]
var visit=0
var last=""

func restore():
	var cfg=ConfigFile.new()
	if cfg.load(path)==OK:
		for k in d:
			d[k]=cfg.get_value("port",k,d[k])
	refresh()

func save():
	refresh()
	var cfg=ConfigFile.new()
	for k in d: cfg.set_value("port",k,d[k])
	failed=cfg.save(path)!=OK

func refresh():
	if d.seen.count(0)<=5: d.open[1]=true
	if d.rod: d.open[2]=true
	if d.seen[3]>0 and (d.moon or d.mirror): d.open[3]=true

func condition(i):
	return ["","记录两种鱼获","在工坊装上强韧竿","钓获响雷鳗，并钓走月影"][i]

func goal():
	if not d.open[1]: return "记录两种鱼获，打开红礁滩航道"
	if not d.rod: return "存 12 金，在工坊换一根强韧竿"
	if not d.seen[3]: return "去鸣雷岬，带一条响雷鳗上船"
	if not d.open[3]: return "在海上寻找月影，右键将它钓起"
	if not d.mirror and not d.moon: return "右键钓起海上的月影，才能见到镜中鱼"
	if not d.mirror: return "在沉月海寻找镜中鱼，带回工坊还月"
	return "潮镜已点亮 · 继续寻找未见过的鱼，刷新纪录"

func depart(i):
	if i<0 or i>=WATERS.size() or not d.open[i]: return false
	if d.coins<WATERS[i][1]: return false
	for t in pack:
		if d.tools[t]<1: return false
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
	save()

func sell(i):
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
		var t=i-2
		if t==2 and not d.blueprint: return "击退一次追兵，获得鱼灯图纸"
		if d.goods[MATERIAL[t]]<1 or d.coins<COST[t]: return "材料或金币不足"
		d.goods[MATERIAL[t]]-=1
		d.coins-=COST[t]
		d.tools[t]+=1
	save()
	return "月光回到海上，潮镜留在船头" if i==5 else "工坊已完成制作"

func invite(i):
	if not d.cats[i]:
		if d.goods[i]<=0: return "需要送它一条"+FISH[i][0]
		d.goods[i]-=1
		d.cats[i]=true
	if i in d.crew: d.crew.erase(i)
	elif d.crew.size()<2: d.crew.append(i)
	else:
		save()
		return "它喜欢这份礼物！先让一位船员休息"
	save()
	return "船员安排已保存"
