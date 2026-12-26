extends "harbor.gd"
const ITEMS=["倒刺","铜线","绞盘","双环扣","引潮石","幸运鳞","金钩夹","厚船板","叉电","撕裂","急冻轮","鱼灯","空竿轮","回潮壶","血牙","利钩","锚链","逆流帆","快扣","炮螺"]
const INFO=["回程再打 3 点","挂鱼命中会导电","收线速度提高 25%","两条鱼同时出击","夺取后立刻补一格潮能","稀有猎物更常咬钩","夺取时多给半秒","船体上限和当前值都加 2","命中后电击附近两敌","猎物半血后多打 4 点","钩中后减速","黑暗中照亮更远","不挂鱼时多打 4 点","清场多得 1 枚饵","每清两场战斗回 1 血","每钩多打 2 点","回钩把敌人拉得更远","闪避更快恢复","挂鱼出击更快","命中射出两根飞刺"]
const ZONE=["启航","猎场","浅滩","异象","猎场","猎场","商船","沉船","险滩","海主","猎场","猎场","险滩","暗礁"]
const HERO=["漂流者","老渔夫","偷潮者","研究员"]
const REQUIRE=["随机初始装备","捕获两位不同海主","夺取三种招式","交付银梭、盾蟹、响雷鳗"]
func init_meta():
	d.merge({"hero":0,"pet":-1,"delivered":[],"records":[],"wins":0,"high":0,"quests":[],"rods":[],"storm_mode":false})
func unlocked(i):
	return [true,d.seen.slice(48,54).count(0)<=5,d.rods.size()>=3,d.delivered.size()>=3][i]
func routes():
	if s.floor==1: return [1,2] if d.seen.slice(0,8).count(0)<=6 else [1]
	if s.floor==2: return [3,4] if d.high>=2 else [3]
	return [5]
func chart_for(i,key):
	var r=RandomNumberGenerator.new()
	r.seed=key
	var base=[12,8,13]
	var free=[]
	var boss=[2,7,3,2,7,3][i]
	for j in 16:
		if j not in base and j!=boss: free.append(j)
	for j in range(free.size()-1,0,-1):
		var k=r.randi_range(0,j)
		var a=free[k]
		free[k]=free[j]
		free[j]=a
	var nodes=base+free.slice(0,10)
	nodes.insert(9,boss)
	var links={}
	var reached=[12]
	for n in nodes:
		links[n]=Atlas.near(n).filter(func(x):return x in nodes and x!=boss)
	var pos=0
	while pos<reached.size():
		var n=reached[pos]
		pos+=1
		for j in links[n]:
			if j not in reached: reached.append(j)
	if reached.size()!=13 or not links[boss]: return chart_for(i,key+1)
	var from=links[boss][r.randi_range(0,links[boss].size()-1)]
	links[boss]=[from]
	links[from].append(boss)
	return {"nodes":nodes,"links":links,"event":0,"key":key,"weather":r.randi_range(0,2)}
func begin(key):
	init_meta()
	if s or error:return
	d.crew=[] if d.pet<0 else [d.pet]
	d.rod=3 if d.hero==1 else 0
	d.boat=0
	d.coins=0
	if not sail(0): return
	var hp=7 if d.hero==2 else (8 if d.days==0 or d.hero!=0 else 7+key%3)
	s.merge({"base_seed":key,"floor":0,"gear":[],"traits":[],"anchors":1,"mounted":[],"bait_kind":-1,"gifted":false,"darkness":false,"stats":0,"blood":0,"anchor_time":0,"kills":0,"menu":"","flee":false,"hp":hp,"maxhp":hp,"bait":12-hp,"tide":2 if d.hero==2 else 1,"cap":3,"storm":d.storm_mode,"run_wins":0,"mirror":false,"copied":false,"nature":[]},true)
	give([0,5,7,15][key%4] if d.days>0 else 0)
	if d.hero==3: give(5)
	advance(0)
func give(i):
	if i in s.gear: return
	s.gear.append(i)
	if i==0:d.rod=1
	if i==7:
		s.maxhp+=2
		s.hp+=2
func advance(i):
	s.floor+=1
	if s.floor>1:
		s.bait=mini(8,s.bait+2)
		s.tide=maxi(1,s.tide)
	var m=chart_for(i,s.base_seed+101*s.floor+i)
	s.merge({"sea":i,"map":m,"rooms":{},"node":12,"won":false,"menu":"","weather":0 if d.days==0 and i==0 else m.weather,"gifted":false,"blood":0,"env_used":false,"store":pool(m.key,3),"stocked":[],"bait_kind":-1,"encounters":0},true)
	s.erase("snapshot")
	save()
func pool(key,count):
	var out=[]
	for j in ITEMS.size():
		var k=posmod(key+j*7,ITEMS.size())
		if not k in s.gear: out.append(k)
		if out.size()==count: break
	return out
func finish(lost=false,release_moon=false):
	if not s:return
	d.days+=1
	if not lost:
		d.wins+=1
		d.end=true
	d.report="第 %d 层 · %s    捕获 %d    夺招 %d    道具 %d"%[s.floor,SEA[s.sea],s.stats,s.traits.size(),s.gear.size()]
	d.cause=s.last_hit if lost else ("吞月鲸吐出了星图" if s.copied else ("虾光照亮归路" if s.moon else "灯芯回到港口"))
	d.coins=0
	s={}
	save()
