extends "catalog.gd"
const Atlas=preload("atlas.gd")
signal cue(name)
var h
var d
var s
var room
var rocks=[]
var ship=Vector2(320,180)
var aim=Vector2.RIGHT
var vel=Vector2.ZERO
var held=false
var brake=false
var dash=0.0
var dash_cd=0.0
var safe=0.0
var lock=0.0
var exit_hold=0.0
var age=0.0
var fade=0.0
var fish={}
var hook={}
var fx=[]
var effects=[]
var msg=""
var ttl=0.0
var halt=0.0
var alive=true
var timers={}
var trace=[]
var pending={}
var source=0
var buff=false
var gate=-1
var rng=RandomNumberGenerator.new()
var aiming_bait=false
var intro=-1
var anchor=false
var damage_log=""
var slow=0.0
var damage=0.0
var won=false

func _init(home):
	h=home
	d=h.d
	s=h.s
	rng.seed=s.map.key*12345+s.sea
	enter(s.node)
	if s.has("snapshot"):
		for prop in s.snapshot: set(prop,s.snapshot[prop])
		rng.state=s.random_state
		held=false
		s.erase("snapshot")
		say("航程已恢复")
	elif d.days==0: say("指向水纹抛竿 · 鱼漂沉没再按一次" if h.opt.toggle else "指向水纹抛竿 · 漂沉后按住收线")

func persist():
	if not s or not alive: return
	s.snapshot={}
	for prop in ["ship","aim","vel","dash","dash_cd","safe","lock","age","fish","hook","effects","timers","trace","pending","source","buff","intro","halt","slow","damage","won","buff_echo","aiming_bait"]:
		s.snapshot[prop]=get(prop)
	s.random_state=rng.state
	h.save()
	s.erase("snapshot")

func say(t):
	msg=t
	ttl=2.2

func role():
	return s.map.nodes.find(s.node)

func ready_for_port():
	return not (fish or room.foes or pending or halt>0 or hook)

func dark():
	return s.moon and s.light<=0

func enter(node,old=-1):
	s.node=node
	var k=role()
	if not s.rooms.has(node):
		var id=s.map.fish[k]
		var pools=[]
		var count=[0,4,4,0,3,3,0,0,2,1][k]
		if k==0 and s.sea==0:
			id=54 if d.end and d.storms.count(0)<=3 and not s.storm else 0
			count=1 if id==54 or d.days==0 else 0
		var spots=[Vector2(246,148),Vector2(410,216),Vector2(186,221),Vector2(448,138)]
		if count==1: spots=[Vector2(390,162)]
		for i in count:
			pools.append({"p":spots[i],"id":id,"done":false})
		if k in [1,2]:
			var prey=s.map.fish[4] if accepts(s.map.fish[4],id) else s.map.fish[5]
			pools.append({"p":Vector2(320,92),"id":prey,"done":false})
		s.rooms[node]={"pools":pools,"foes":[],"used":false,"paid":true,"refill":false,"env":false,"t":0.0}
		if id>=0 and count: d.clue[id]=1
		if d.receipts.has(s.sea) and d.receipts[s.sea][0]==s.map.key and node in d.receipts[s.sea][1]:
			s.rooms[node].used=true
		if s.rescue and s.rescue.rooms.has(node):
			var prior=s.rescue.rooms[node]
			s.rooms[node].used=prior.used
			s.rooms[node].env=prior.env
	room=s.rooms[node]
	if old>=0 and not room.refill and k in [1,2,4,5] and room.pools.all(func(a):return a.done):
		room.refill=true
		for i in 2: room.pools[i].done=false
	rocks=Atlas.terrain(k,node+s.map.key)
	if old>=0:
		var dir=Atlas.direction(node,old)
		ship=Atlas.entrance(dir)-dir*32
		aim=-dir
		vel=Vector2.ZERO
		safe=1
		lock=.12
		effects.clear()
		fx.clear()
		trace.clear()
		hook={}
		held=false
		dash=0
		exit_hold=0
		say(room_hint())
		persist()

func room_hint():
	if has_box(): return "沉箱在灯标附近 · E 打捞"
	match role():
		0:return "泊口 · B 返港"
		1,2:return "浅纹钓小鱼 · 按 F 挂饵，再钓背鳍"
		3:return LAND[s.sea]+" · 靠近中心 E 观测"
		4,5:return "碎浪 · 破水后有追兵，X 放线迎战"
		6:return "修船台 · 中央按 E"
		7:return EVENTS[s.map.event]+" · 中央按 E"
		8:return "深沟 · F 装中型活饵，或直接搏鱼"
	return "向尾波抛钩，唤醒海主" if d.marks[s.sea] else "先去航标处调查"

func has_box():
	return s.rescue and s.rescue.node==s.node

func interact(which):
	if not ready_for_port(): return
	if ship.distance_to(Vector2(320,180))>95: return say("驶近水域中央的浮标")
	if has_box():
		var a=s.rescue.bag
		while a and s.bag.size()<s.cap:
			var item=a.pop_front()
			item.saved=true
			item.trait=-1
			s.bag.append(item)
		if not a: s.rescue={}
		say("回收沉箱 · 货物只能带回港")
	elif role() in [4,5] and s.moon and s.map.fish[role()]==28:
		room.lamp=true
		s.light=16
		say("灯光把鲸引回近岸")
	elif role()==3:
		if s.sea==3 and not d.marks[3] and not room.get("guided",false):
			room.guiding=true
			return say("循光点驾驶，校准星盘")
		d.marks[s.sea]=1
		if s.sea==0: h.report_story(0)
		if s.sea==3: h.report_story(2)
		h.unlock()
		say(["风车下面，竟有一条没有船的船影","断桥上刻着一道穿过月面的钩痕","双塔在回应同一条裂缝的电流","随虾光校准星盘" if s.moon else "沿鲸影校准星盘 · 下方月影可钓","钟声里传来自己小船的响声","灯船指向深渊"][s.sea])
		s.active=true
	elif room.used: return say("浮台已收帆")
	elif role()==6:
		if which==0:
			if s.hp>=s.maxhp: return say("船体完好 · 改选补饵")
			s.hp=mini(s.maxhp,s.hp+2)
		else: s.bait+=3
		room.used=true
		say("补给已领取")
	elif role()==7:
		match s.map.event:
			0:
				if s.bag.size()>=s.cap: return say("鱼舱已满")
				s.bag.append(item_for(-1))
			1:
				if which==0:
					if d.coins<4 or s.tools.size()>=2: return say("需要 4 金与工具位")
					d.coins-=4
					s.tools.append(0)
				else:
					var a=s.bag.filter(func(x):return x.id>=0 and tier(x.id)==0 and not x.saved)
					if a.size()<2: return say("需要两条小鱼")
					for n in 2: s.bag.erase(a[n])
					s.bait+=3
			2:
				if which==0:
					if s.maxhp<=2: return
					s.maxhp-=2
					s.hp=mini(s.hp,s.maxhp)
					s.retry=true
				else:
					if s.bag.size()>s.cap-2: return say("需要两个空格")
					s.cap-=2
					s.bonus=1
			3: return say("瞄准影核 · 右键钓走")
			4:
				if not 0 in s.tools: return say("需要补船板")
				s.tools.erase(0)
				var unknown=d.clue.find(0)
				if unknown>=0:
					d.clue[unknown]=1
					say("航海笔记有了新线索")
				else: s.earn+=6
			5:
				if not selected_item() or selected_item().saved: return say("先选择一件本航货物")
				h.unload(remove_item())
		room.used=true
		say("已完成 · "+EVENTS[s.map.event])
	else: return say(room_hint())
	persist()

func item_for(id,t=-1):
	s.counter+=1
	return {"id":id,"trait":t,"saved":false,"serial":s.counter}

const INHERIT=["沿线穿刺","停钩震荡","闪避反击"]
const GUIDE=["钩到尽头，沿线追加 4 点伤害","按住停钩 0.3 秒，震击附近敌人两次","闪过攻击后 3 秒内挥钩，船边反击 9 点"]
func selected_item():
	if not s.bag: return {}
	s.slot=posmod(s.slot,s.bag.size())
	return s.bag[s.slot]

func active_id():
	var a=selected_item()
	return a.id if a and not a.saved else -1

func remove_item():
	var a=selected_item()
	if a: s.bag.pop_at(s.slot)
	s.slot=0
	aiming_bait=false
	return a

func choose(i):
	if not s.bag or fish: return
	s.slot=posmod(s.slot+i,s.bag.size())
	aiming_bait=false
	var a=selected_item()
	say("沉箱" if a.id<0 else NAMES[a.id]+" · "+("货物" if a.saved else trait_name(a.id)))

func weather():
	return 1 if s.storm else s.weather

func obstacle(p):
	for a in rocks:
		if a.distance_to(p)<28: return true
	return false

func obstructed(a,b):
	for p in rocks:
		if Geometry2D.get_closest_point_to_segment(p,a,b).distance_to(p)<18: return true
	return false

func bounded(p):
	return p.clamp(Vector2(19,31),Vector2(621,329))

func move_ship(off):
	var next=bounded(ship+off)
	if not obstacle(next): ship=next
	elif not obstacle(Vector2(ship.x,next.y)): ship.y=next.y
	elif not obstacle(Vector2(next.x,ship.y)): ship.x=next.x

func evade(dir):
	if dash_cd>0 or anchor: return
	if dir.length()<.1: dir=aim
	var side=d.boat==2 and fish and fish.has("dir")
	if side:
		var cross=fish.dir.orthogonal()
		dir=cross if cross.dot(dir)>=0 else -cross
	vel=dir.normalized()*(350 if side else 283)
	dash=.24
	dash_cd=1.15
	cue.emit("rush")

func drive(dt,dir):
	anchor=brake and d.boat==1 and not timers.has("anchor")
	if brake and d.boat==4 and not timers.has("dive"):
		timers.dive=6.0
		timers.under=.7
		dash_cd=maxf(dash_cd,1.1)
	if dash<=0:
		var speed=126.0*(.75 if slow>0 else 1.0)*(.35 if brake else 1.0)
		if role()==7 and s.map.event==3 and not room.env:
			var flow=ship-Vector2(320,180)
			if flow.length()<115: move_ship(flow.orthogonal().normalized()*dt*45)
		if d.boat==3 and weather()==1: speed*=1.3 if dir.x>0 else .85
		vel=vel.move_toward(dir*speed,dt*(900 if dir.length() else (420 if s.sea==4 else 700)))
	if not anchor:
		var current=24 if not timers.has("calm") and weather()==1 and abs(ship.y-180)<34 and not room.env else 0
		move_ship((vel+Vector2(current,0))*dt)
	if room.get("guiding",false):
		if ship.distance_to(guide_point())<26:
			room.guide_step=room.get("guide_step",0)+1
			cue.emit("tap")
			if room.guide_step==3:
				room.guiding=false
				room.guided=true
				say("星盘已对准 · 回浮标按 E")
	gate=-1
	for j in s.map.links[s.node]:
		var to=Atlas.direction(s.node,j)
		if ship.distance_to(Atlas.entrance(to))<32 and dir.dot(to)>.45:
			gate=j
			if room.foes and s.has("floor"):return
			if fish or pending: return say("先结束这次搏鱼")
			exit_hold+=dt
			if exit_hold>=(1.0 if room.foes else .12):
				for e in room.foes:
					if e.king: e.hp=e.maxhp
					e.state="swim"
					e.wait=1.0
				enter(j,s.node)
			return
	exit_hold=0

func guide_point():
	var pts=[Vector2(368,217),Vector2(310,252),Vector2(262,201)]
	var point=pts[room.get("guide_step",0)]
	if not s.moon: point.y=360-point.y
	return point

func env_id():
	return [0,0,1,2,2,1][s.sea]

func env_here():
	return role()==3 or (role()==7 and s.map.event==3)

func visibility():
	if s.light>0 or room.env: return 1000
	if dark(): return 260 if 1 in d.crew else 180
	return 240 if weather()==2 else 1000

func size_record(id,cm_now):
	if not d.seen[id] or cm_now>d.best[id]: s.new.append(id)
	d.seen[id]+=1
	d.best[id]=maxi(d.best[id],cm_now)
	s.active=true
	h.unlock()

func marker():
	if role()==3 and s.sea==3 and not s.moon: return Vector2(260,232)
	return Vector2(320,180)
