extends RefCounted

signal cue(kind)
const REEFS=[
	[Vector2(206,161),Vector2(419,252)],
	[Vector2(141,214),Vector2(318,132),Vector2(465,202)],
	[Vector2(195,159),Vector2(380,207),Vector2(485,130)],
	[Vector2(154,201),Vector2(312,119),Vector2(440,232),Vector2(241,273)]
]
const POOLS=[Vector2(102,114),Vector2(245,219),Vector2(379,101),Vector2(539,248),Vector2(556,156)]
const MOON=Vector2(312,63)
const BOX=Vector2(80,264)
const BEHAVIOR=["0100","0010","1010","1101","0110","1110","0101","1011"]
const POWERS=["甲壳","引雷","缚足","浪涌"]
var h
var ship=Vector2(318,258)
var speed=Vector2.ZERO
var aim=Vector2(320,100)
var hp=8
var max_hp=8
var bait=5
var cargo=[]
var slot=0
var limit=4
var coins=0
var tide=1
var power=-1
var charges=0
var pools=[]
var rocks=[]
var fish={}
var foes=[]
var lines=[]
var bursts=[]
var hold=false
var guard=0.0
var dodge=0.0
var cool=0.0
var reload=0.0
var flash=0.0
var notice=""
var timer=0.0
var elapsed=0.0
var shield=false
var fought=false
var lantern=0.0
var shoal=0.0
var rng=RandomNumberGenerator.new()

func _init(home,seed_value):
	h=home
	rng.seed=seed_value
	rocks=REEFS[h.visit]
	if h.d.boat:
		limit+=2
		max_hp+=2
	hp=max_hp
	if 0 in h.d.crew: bait+=1
	shield=1 in h.pack
	var ids=h.WATERS[h.visit][3].duplicate()
	for i in range(ids.size()-1,0,-1):
		var j=rng.randi_range(0,i)
		var tmp=ids[i]
		ids[i]=ids[j]
		ids[j]=tmp
	if h.visit==0 and ids[0]>=2:
		ids[0]=ids[1]
		ids[1]=2
	for i in ids.size(): pools.append({"pos":POOLS[i],"id":ids[i],"done":false})
	if h.d.moon and h.visit==3: pools.append({"pos":MOON,"id":6,"done":false})
	say("点击水纹抛竿 · 细纹平静，尖浪有动静")

func say(s):
	notice=s
	timer=2.6

func quiet():
	return not fish and not foes

func calm(id):
	return id<2 or id==6

func visible_pool(s):
	return not h.d.moon or lantern>0 or s.id==6 or s.pos.distance_to(ship)<=(290 if 1 in h.d.crew else 195)

func nearest(p):
	var best=-1
	var dist=INF
	for i in pools.size():
		if not pools[i].done and visible_pool(pools[i]) and pools[i].pos.distance_to(p)<dist:
			best=i
			dist=pools[i].pos.distance_to(p)
	return best

func take_cargo():
	var id=cargo.pop_at(slot)
	slot=0
	return id

func cast(index,big=false):
	if not quiet(): return
	if index<0 or index>=pools.size() or pools[index].done:
		say("靠近微光才能看清水纹" if h.d.moon else "此处水纹已散，换个位置或返港")
		return
	if not big and cargo.size()>=limit:
		say("鱼舱已满 · F 用一条鱼作饵，或 B 返港")
		return
	var id=pools[index].id
	if big:
		if not cargo:
			say("鱼舱空着，先钓一条鱼")
			return
		var lure=take_cargo()
		id=clampi(maxi(id,2+lure),2,mini(5,2+h.visit))
	elif bait<=0:
		say("饵已用完 · F 用活鱼作饵，或返港")
		return
	else: bait-=1
	pools[index].done=true
	begin(id,pools[index].pos)

func begin(id,p):
	hold=false
	timer=0
	fish={"id":id,"origin":p,"pos":p,"time":0.0,"left":.55,"beat":-1,"out":false,
		"tension":.5,"progress":0.0,"matched":0.0,"surface":false,"cm":int([24,15,41,82,103,475,63,0][id]*rng.randf_range(.8,1.3))}
	cue.emit("cast")

func spawn(id,p,delay):
	var life=12+id*3
	foes.append({"id":id,"pos":p,"hp":life,"max":life,"state":"seek","time":delay,"target":ship,
		"spent":false,"glow":0.0,"hit":false,"dir":Vector2.ZERO})
	fought=true

func release(manual):
	if not fish: return
	var id=fish.id
	if fish.surface and not calm(id) and id!=7:
		spawn(id,fish.pos,1.15)
		say(h.FISH[id][0]+"反扑！左键攻，金钩亮起后右键夺取")
		if manual: guard=maxf(guard,.6)
	else: say("收回空钩" if manual else ("线绷断了 · 外冲时松开左键" if fish.tension>=1 else "线松脱了 · 回游时按住左键"))
	cue.emit("loss")
	fish={}
	hold=false

func tug(dt):
	var f=fish
	f.time+=dt
	f.left-=dt
	if f.left<=0:
		if f.beat>=0 and f.matched<.04:
			f.progress=maxf(0,f.progress-.23)
			f.tension+=.35 if f.out else -.35
		f.matched=0.0
		f.beat+=1
		f.out=BEHAVIOR[f.id][f.beat%4]=="1"
		f.left=rng.randf_range(.85,1.2) if calm(f.id) else rng.randf_range(.72,1.02)
		cue.emit("out" if f.out else "in")
	if f.beat<0: return
	var hard=not calm(f.id)
	var correct=hold!=f.out
	f.pos=f.origin+Vector2(sin(f.time*3)*18,cos(f.time*2)*8)
	if correct:
		f.matched+=dt
		f.tension=move_toward(f.tension,.5,dt*.48)
		var gain=(.164 if hard else .26)*(1.22 if h.d.rod else 1.0)*(1.24 if 0 in h.pack else 1.0)
		if f.id==5: gain*=.78
		f.progress+=gain*dt*(.68 if f.out else 1.18)
	else:
		var stress=(.51 if hard else .34)*(.82 if h.d.rod else 1.0)*(.84 if 1 in h.d.crew else 1.0)
		f.tension+=dt*stress*(1.0 if f.out else -1.0)
		f.progress=maxf(0,f.progress-.045*dt)
	if f.tension<=0 or f.tension>=1:
		release(false)
		return
	if f.progress>=.44 and not f.surface:
		f.surface=true
		if hard and f.id!=7:
			var origin=Vector2(54 if ship.x>320 else 585,140)
			spawn([0,0,2,3,4,5][f.id],origin,.8)
			if f.id==5: spawn(3,Vector2(306,68),1.8)
			cue.emit("danger")
	if f.progress<1: return
	fish={}
	hold=false
	cue.emit("catch")
	if f.id==7:
		h.d.moon=true
		h.save()
		say("月影离海 · 钩击 +4，远处水纹隐入夜色")
		return
	h.land(f.id,f.cm)
	cargo.append(f.id)
	slot=cargo.size()-1
	tide=mini(3,tide+1)
	if f.id==0:
		shoal=3.0
		say("银梭 %d cm · 鱼群跃出水面，潮能 +1"%f.cm)
	elif f.id==1:
		lantern=22.0
		say("灯笼虾 %d cm · 虾群照亮平静钓点 22 秒"%f.cm)
	else:
		say("钓获 %s   %d cm · 潮能 +1"%[h.FISH[f.id][0],f.cm])

func right_click(p):
	if fish: return
	if not foes:
		if not h.d.moon and not h.d.mirror and p.distance_to(MOON)<38:
			begin(7,MOON)
		return
	var target=null
	for e in foes:
		if e.state=="rest" and not e.spent and (target==null or e.pos.distance_to(p)<target.pos.distance_to(p)): target=e
	if target==null:
		say("躲开出招，等金钩亮起再右键")
	elif tide==0: say("钓获一条鱼可补 1 格潮能")
	else:
		tide-=1
		target.spent=true
		power=target.id-2
		charges=2
		cue.emit("catch")
		say("夺得"+POWERS[power]+"，按 Q 使用两次 · 它失去了原招")

func within(p):
	return p.clamp(Vector2(22,52),Vector2(618,293))

func strike(e,n):
	e.hp-=n
	e.glow=.13
	bursts.append([e.pos,.24])
	cue.emit("hit" if e.hp>0 else "kill")
	if e.hp<=0: foes.erase(e)

func use_power():
	if fish or charges<=0 or not foes: return
	charges-=1
	if power==0: guard=3.0
	for e in foes.duplicate():
		if power==1: strike(e,17)
		if power==2:
			e.state="stun"
			e.time=4
		if power==3:
			e.pos=within(e.pos+ship.direction_to(e.pos)*110)
			strike(e,12)
	cue.emit("cast")

func use_fish():
	if fish or not cargo: return
	if quiet():
		cast(nearest(ship),true)
		return
	var id=take_cargo()
	if id==1: hp=mini(max_hp,hp+2)
	if id==0:
		var t=foes[0]
		for e in foes:
			if ship.distance_to(e.pos)<ship.distance_to(t.pos): t=e
		strike(t,23)
	for e in foes.duplicate():
		if id==2 or id==4:
			e.state="stun"
			e.time=4.0 if id==4 else 1.6
			if id==2: e.pos=within(e.pos+ship.direction_to(e.pos)*120)
		if id>=2: strike(e,[0,0,10,21,8,38,28][id])
	say("消耗"+h.FISH[id][0]+" · "+h.FISH[id][3])

func dash(d):
	if cool>0: return
	if not d: d=ship.direction_to(aim)
	speed=d.normalized()*345
	dodge=.19
	guard=maxf(guard,.36)
	cool=1.15

func hurt(e,move):
	if e.hit: return
	e.hit=true
	if guard>0: return
	guard=1.15
	if shield:
		shield=false
		say("补船板挡下了这次攻击")
		return
	var n=2 if move in [3,5] else 1
	hp=maxi(0,hp-n)
	flash=.36
	cue.emit("hurt")
	say(["轻撞","", "蟹钳撞击","落雷","墨浪","鲸浪"][move]+"  船体 -"+str(n))

func enemy_tick(e,dt):
	e.time-=dt
	e.glow=maxf(0,e.glow-dt)
	var move=0 if e.spent else e.id
	match e.state:
		"seek":
			if e.pos.distance_to(ship)>74: e.pos+=e.pos.direction_to(ship)*dt*70
			if e.time<=0 and (e.pos.distance_to(ship)<185 or move==3):
				e.target=ship
				e.dir=e.pos.direction_to(ship)
				e.state="tell"
				e.time=1.05
				e.hit=false
				cue.emit("danger")
		"tell":
			if e.time<=0:
				e.state="attack"
				e.time=1.2 if move>=4 else (.22 if move==3 else .72)
				cue.emit("out")
		"attack":
			if move==3:
				if ship.distance_to(e.target)<35: hurt(e,move)
			elif move>=4:
				if absf(ship.distance_to(e.pos)-(1.2-e.time)*185)<11: hurt(e,move)
			else:
				e.pos=within(e.pos+e.dir*(155 if e.spent else 300)*dt)
				for r in rocks:
					if r.distance_to(e.pos)<25: e.time=0
				if e.time>0 and ship.distance_to(e.pos)<21: hurt(e,move)
			if e.time<=0:
				e.state="rest"
				e.time=1.7
		_:
			if e.time<=0:
				e.state="seek"
				e.time=.55

func salvage():
	if h.d.place!=h.visit or not quiet(): return
	if ship.distance_to(BOX)>54:
		say("靠近西南漂流箱，再按 E")
		return
	while h.d.wreck and cargo.size()<limit: cargo.append(h.d.wreck.pop_front())
	if not h.d.wreck: h.d.place=-1
	h.save()
	say("已打捞入舱" if h.d.place<0 else "舱已满，剩余货物留在箱中")

func tick(dt,d):
	elapsed+=dt
	lantern-=dt
	shoal-=dt
	timer-=dt
	guard-=dt
	cool-=dt
	dodge-=dt
	flash-=dt
	reload-=dt
	if dodge<=0: speed=speed.move_toward(d.normalized()*144,dt*900)
	var pull=ship.direction_to(fish.pos)*48 if fish and fish.id==5 and fish.out else Vector2.ZERO
	ship=within(ship+(speed+pull)*dt)
	for r in rocks:
		if ship.distance_to(r)<30: ship=r+r.direction_to(ship)*30
	if fish: tug(dt)
	for e in foes: enemy_tick(e,dt)
	if hold and foes and not fish and reload<=0:
		lines.append({"p":ship,"v":ship.direction_to(aim)*505,"age":0.0,"back":false})
		reload=.39
		cue.emit("cast")
	for l in lines.duplicate():
		l.age+=dt
		if l.back:
			l.p=l.p.move_toward(ship,610*dt)
			if l.p.distance_to(ship)<5: lines.erase(l)
		else:
			l.p+=l.v*dt
			if l.age>.68 or within(l.p)!=l.p: l.back=true
			for e in foes:
				if l.p.distance_to(e.pos)<17:
					strike(e,6+(4 if h.d.moon else (2 if h.d.mirror else 0)))
					l.back=true
					break
	for b in bursts.duplicate():
		b[1]-=dt
		if b[1]<=0: bursts.erase(b)
	if fought and not foes and not fish:
		fought=false
		coins+=3 if 2 in h.d.crew else 2
		if not h.d.blueprint:
			h.d.blueprint=true
			h.save()
			say("获得鱼灯图纸 · 回港工坊可制作")
		else: say("追兵退去 · 获得 %d 金"%(3 if 2 in h.d.crew else 2))
