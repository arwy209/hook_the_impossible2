extends "voyage.gd"
const TRAIT=["硬壳","突袭","射刺","缠绕","导电","巨浪","镜像","穿刺","吸血","冰冻"]
const EFFECT=["挡下 1 秒内的一击，冷却 5 秒","再咬一口，多打 3 点","左右各射出 1 根飞刺","减速 1.5 秒，拉近小怪","电击周围最多 3 个目标","发出一道推开敌人的浪","额外发射镜像钩","钩线上所有敌人多受 3 点","船体 ≤3 时重击，清两场回 1 血","打断片刻，减速 2 秒"]
var beats=[]
var freeze=0.
var shake=0.
var reeling=0.
func beat(kind,p,t=-1,from=Vector2.ZERO,word="",duration=.55):
	beats.append({"kind":kind,"p":p,"t":t,"from":from,"word":word,"life":duration,"span":duration})
	if beats.size()>22:beats.pop_front()
func unique_mods(id,mods):
	var out=[]
	for m in mods:
		if m!=native(id) and m not in out:out.append(m)
	return out
func essence(e):
	var out=[]
	for t in [e.kind]+e.get("mods",[]):
		if not t in out and not t in s.traits:out.append(t)
	return out
func price(e):
	return 2 if e.king else 1
func preview(e):
	var ts=essence(e)
	if not ts:return "已有这招 · 不消耗潮能"
	var names=[]
	for t in ts:names.append(TRAIT[t])
	return "右键夺取   "+" + ".join(names)+"  −%d 潮"%price(e)
func pulse():
	if not room.foes or fish or pull or halt>0:return
	if s.tide<=0:return say("缺潮能 · 捕获危险鱼或每层首次空钩清场")
	s.tide-=1
	for b in effects.duplicate():
		if not b.good and ship.distance_to(b.p)<118:effects.erase(b)
	for e in room.foes:
		if ship.distance_to(e.p)<118:
			if not e.king:shove(e,ship.direction_to(e.p)*55)
			e.stun=maxf(e.stun,.46)
	safe=maxf(safe,.58)
	beat("burst",ship,5)
	cue.emit("breakwater")
	persist()
func strike(e,n):
	if pull and e==pull.e:return
	if not e in room.foes:return
	super.strike(e,n)
	if e.hp<=0:
		beat("break",e.p,e.kind)
		freeze=.075
		shake=.11
	elif n>=6:
		freeze=maxf(freeze,.033)
func hurt(kind,n=1):
	var before=s.hp
	super.hurt(kind,n)
	if s.hp<before:
		shake=.26
		freeze=.085
		beat("blood",ship,kind)
func start_tell(e):
	super.start_tell(e)
	if e.lost>=0 and not e.king:
		e.attack=1 if e.lost==0 else 0
		e.wait=1.15
	if e.king:
		e.wait*=.95 if s.floor==3 else 1.
		if e.attack==7:e.wait=1.75
		if e.rage and e.id in [48,50,51,52]:e.wait+=.13
	e.wind=e.wait
var pull={}
var marker_enemy={}
var tug=false
var tips=""
var mark_time=0.
func enter(node,old=-1):
	fixed_catch=-1
	s.node=node
	beats.clear()
	for a in s.bag:a.mods=unique_mods(a.id,a.mods)
	var k=role()
	if k!=9 and s.bait_kind==-4:s.bait_kind=-1
	if not s.rooms.has(node):
		var pools=[]
		if k in [1,2,3,4,5,8,9,10,11,12] or (k==0 and s.floor==1):
			var id=s.sea*8+(0 if k in [0,2] else (6 if k in [8,12] else 4))
			if k==9:id=s.sea+48
			pools.append({"p":Vector2(390,162),"id":id,"done":false})
		if k==13 and s.floor==1 and d.end and not s.storm and d.storms.count(0)<=3:
			pools.append({"p":Vector2(390,162),"id":54,"done":false})
		s.rooms[node]={"pools":pools,"foes":[],"used":false,"paid":true,"env":false,"t":0.0,"tries":0,"closed":false,"reward":false,"first":true}
	room=s.rooms[node]
	rocks=Atlas.terrain(k%10,node+s.map.key)
	if old>=0:
		marker_enemy={}
		mark_time=0
		var dir=Atlas.direction(node,old)
		ship=Atlas.entrance(dir)-dir*35
		aim=-dir
		vel=Vector2.ZERO
		safe=.7
		effects.clear()
		fx.clear()
		trace.clear()
		hook={}
		held=false
		exit_hold=0
		for a in s.bag: a.p=ship
		say(room_hint())
		persist()
func room_hint():
	if role()==1 and s.floor==1 and not room.closed and s.bag:return "F 选活鱼作饵 · 破水后按 X 可放出猎物"
	if role()==6:return "E  商船 · 买装备或交鱼"
	if role()==13 and room.pools and not room.closed:return "水里还有一条船 · 左键钓自己的倒影"
	if role() in [7,13]:return "E  打捞 · 消耗一枚锚" if not room.used else "残骸已捞空"
	if role()==9:return "F 选饵 · 空手也能挑战海主"
	if role()==3:return "发亮的水面可以钓 · F 选饵"
	if room.closed or not room.pools:return "顺着金色浪口驶向下一片水域"
	return "左键抛钩  ·  F 换饵  ·  可直接驶离"
func bait():
	for a in s.bag:
		if a.serial==s.bait_kind:return a
	return {}
func active_id():
	return -1
func choose(i):
	if not fish and s.bag: s.slot=posmod(s.slot+i,s.bag.size())
func armed(a):
	return a.serial in s.mounted
func mount(a):
	if armed(a):s.mounted.erase(a.serial)
	else:
		if s.mounted.size()>=(2 if 3 in s.gear else 1):s.mounted.pop_front()
		s.mounted.append(a.serial)
		if bait()==a:s.bait_kind=-1
func eat(a):
	s.mounted.erase(a.serial)
	s.bag.erase(a)
	s.slot=0
	if s.bait_kind==a.serial:s.bait_kind=-1
func new_fish(id,f):
	var a=item_for(id)
	var hp=[4,8,12,16][tier(id)]
	if 8 in f.mods:hp+=3
	if f.get("fusion",false):hp+=3
	a.merge({"hp":maxi(1,hp-f.wounds),"max":hp,"mods":unique_mods(id,f.mods),"kind":native(id),"p":ship,"cd":.35,"immune":.65,"cm":f.cm})
	return a
func native(id):
	if id>=55:return -1
	if id>=48:return KING[id-48]
	return [7,0,4][id%8] if tier(id)==0 else FAMILY[id]
func quality(a):
	return 2 if a.hp*10>=7*a.max else (1 if a.hp*10>=3*a.max else 0)
var fixed_catch=-1 # Set only by the in-memory practice voyage.
func sample_id(a,blood):
	if fixed_catch>=0:return fixed_catch
	var k=role()
	var first=s.floor==1 and d.days==0
	if k==9:return 48+s.sea
	if k==0 and first and not a and not blood:return 0
	var r=RandomNumberGenerator.new()
	r.seed=s.map.key*91+s.node*31+room.tries*13
	if k==3:
		var chance=40 if a else 15
		if s.sea==3: chance=75 if a else 45
		if 5 in s.gear:chance+=20
		if r.randi_range(0,99)<chance and not blood:return MOON if s.sea==3 else NATURE
	if k in [0,2] and not blood and not a:
		if s.track>=s.sea*8 and s.track<s.sea*8+3 and r.randf()<.55:return s.track
		return s.sea*8+r.randi_range(0,2)
	if k==1 and first and a and a.id==0:return 22
	var base=s.sea*8
	if s.track>=base and s.track<base+8 and r.randf()<.45:
		if tier(s.track)==1 and not blood:return s.track
		if tier(s.track)==2 and (a or blood or k in [8,12]):return s.track
	var big=90 if blood else (70 if k in [8,12] else 7)
	if a:big+=20+35*tier(a.id)
	if 5 in s.gear:big+=12
	if r.randi_range(0,99)<big:return base+r.randi_range(6,7)
	return base+r.randi_range(3,5)
func commit(a,blood,id):
	var mods=[]
	var grade=1
	var fusion=false
	if blood:
		s.hp-=1
		s.blood+=1
		mods=[8]
	elif a:
		grade=quality(a)
		fusion=a.kind==native(id) or native(id) in a.mods
		for t in [a.kind]+a.mods:
			if t!=native(id) and not t in mods and mods.size()<(2 if tier(id)>1 else 1):mods.append(t)
		beat("feed",room.pools[0].p,a.kind,ship,TRAIT[a.kind]+(" 同源 · 强化" if fusion else " 已传入"),1.1)
		beats.back().food=a.id
		cue.emit("gulp")
		eat(a)
	elif role()!=9:s.bait-=1
	s.bait_kind=-1
	room.tries+=1
	return {"mods":mods,"grade":grade,"fusion":fusion}
func primary(p):
	if pending or halt>0 or pull:return
	if fish:
		if fish.stage=="broken":
			var e=fish.enemy
			attach(e.id,e.p,-1,e)
			fish.mods=e.mods if e.lost<0 else []
			fish.grade=1
			fish.fusion=e.get("fusion",false)
			fish.wounds=0
			held=true
		elif fish.stage=="bite":
			var f=fish
			var meta=f.meta if f.meta else commit(bait(),false,f.id)
			attach(f.id,f.p)
			fish.merge(meta,true)
			fish.wounds=0
			held=true
			persist()
		elif fish.stage=="fight":held=true
		else:say("等鱼漂沉下，再按住左键")
		return
	if room.foes:
		held=true
		attack()
		return
	if room.closed or not room.pools:return say(room_hint())
	var pt=room.pools[0].p
	if ship.distance_to(pt)>235:return say("靠近水纹再抛竿")
	if obstructed(ship,pt):return say("礁石挡住鱼线了")
	ttl=0
	if role()==13:
		room.closed=true
		room.used=true
		room.pools[0].done=true
		var twin=spawn(6,pt,1.3,true,54)
		enhance(twin,{"mods":[],"grade":1})
		cue.emit("boss")
		persist()
		return
	var a=bait()
	var blood=s.bait_kind==-2
	if room.tries>=3 or s.bait_kind==-3:
		if role()!=9:
			room.closed=true
			room.fight=true
			room.pools[0].done=true
			s.bait_kind=-1
			spawn(1,pt,1.1)
			spawn(2,Vector2(150,160),1.6)
			say("空钩引来了掠食者")
			persist()
			return
	if blood and s.hp<=1:return say("至少需要 2 格生命")
	if not a and not blood and not s.bait and role()!=9:return say("没饵了 · F 选空钩或血饵")
	var id=sample_id(a,blood)
	if role()==9:
		var moonmeal=s.bait_kind==-4
		var meta=commit(a,blood,id)
		if moonmeal:s.copied=true
		room.closed=true
		room.pools[0].done=true
		intro=id-48
		halt=2.3
		var e=spawn(KING[intro],pt,1.3,true,id)
		enhance(e,meta)
		if s.floor>=2:
			spawn([2,1,3,2,4,1][s.sea],Vector2(125,110),2.1)
		if s.floor==4 and s.storm:spawn(2,Vector2(475,255),3.2)
		cue.emit("boss")
	else:
		fish={"stage":"wait","id":id,"p":pt,"b":-1,"left":rng.randf_range(.55,1.25),"meta":commit(a,true,id) if blood else {}}
		cue.emit("cast")
	persist()
func reveal(f):
	room.closed=true
	room.pools[0].done=true
	super.reveal(f)
	beat("splash",f.p)
	if f.id<55 and f.tier>0:shake=.13
	if f.id<48 and f.tier>0:
		if s.blood>=2 and room.foes.size()<5:spawn(2,Vector2(80,160),2.)
		if f.mods:say("吞下了"+TRAIT[f.mods[0]]+" · X 放出它，或继续收线")
func drop_line(reason="主动放线"):
	if not fish or fish.stage=="broken":return
	var f=fish
	if f.stage!="fight":
		fish={}
		held=false
	elif f.enemy:
		super.drop_line(reason)
	elif f.id<48 and f.surface and f.tier>0:
		fish={}
		held=false
		var e=spawn(FAMILY[f.id],f.p,1,false,f.id,42 if f.tier==2 else 24)
		enhance(e,f)
		e.hp=maxf(e.maxhp*.6,e.hp-f.wounds*2)
		say("猎物反扑！躲过攻击再按住右键")
	else:
		fish={}
		held=false
		say(reason+" · 饵已用掉")
	persist()
func enhance(e,meta):
	e.fusion=meta.get("fusion",false)
	if e.fusion:
		e.maxhp+=8
		e.hp=e.maxhp
	e.mods=meta.mods
	e.grade=meta.grade
	if 8 in e.mods:
		e.maxhp=ceili(e.maxhp*1.25)
		e.hp=e.maxhp
func land(f):
	fish={}
	held=false
	room.closed=true
	room.pools[0].done=true
	cue.emit("catch")
	if f.id>=55:
		var kind=[0,1,2,3,4,5][s.sea]
		s.nature.append(kind)
		if kind==3:s.moon=true
		if kind==2:give_trait(4)
		if kind==1:give_trait(5)
		if kind==0:
			timers.calm=9999
			give_trait(5)
		if kind==4:give_trait(9)
		if kind==5:give_trait(6)
		say(["海流停了 · 回钩推浪","钓走海浪 · 命中推浪","雷云入竿 · 钩头导电","月光消失 · 获得镜钩","冻潮入竿 · 钩击冻结","倒影入竿 · 双钩"][kind])
		ttl=4
	else:
		var record=not d.seen[f.id] or d.best[f.id]<f.cm
		beat("catch",ship,f.id,f.p,("%s  %d cm"%[NAMES[f.id],f.cm])+("  初获" if not d.seen[f.id] else ("  新纪录" if record else "")),1.6)
		if record:cue.emit("record")
		beat("splash",ship)
		size_record(f.id,f.cm)
		if f.id<48 and f.cm>=ceili(cm(f.id)*1.16):
			d.crowns[f.id]=1
			cue.emit("record")
		if d.best[f.id]==f.cm:d.captures[f.id]=[s.sea,s.map.key,d.rod,d.boat,-1,s.weather,s.moon]
		s.stats+=1
		if f.tier>0:
			s.tide=mini(3,s.tide+1)
			room.recovered=true
		if f.tier==2:d.high=maxi(2,d.high)
		var a=new_fish(f.id,f)
		if f.id>=48:boss_win()
		if s.bag.size()==3:pending=a
		else:
			s.bag.append(a)
			if not s.mounted:mount(a)
		say(NAMES[f.id]+"  "+str(f.cm)+" cm  ·  "+("已挂链" if armed(a) else "I 查看鱼舱")+("  +"+TRAIT[a.mods[0]] if a.mods else ""))
		if role()==0 and armed(a):
			say(NAMES[f.id]+"已挂链 · 往上走，按 F 选它做饵")
			ttl=5
	persist()
func boss_win():
	s.earn+=3
	if role()==13:
		s.offer=h.pool(s.map.key+53,3)
		s.menu="loot"
		room.reward=true
		return
	s.won=true
	s.run_wins+=1
	if s.storm:d.storms[s.sea]=1
	s.menu="prize"
	s.offer=h.pool(s.map.key+37,3,"boss")
	room.reward=true
func force():
	if fish and fish.stage=="fight" and fish.get("forced",0)<2:
		fish.forced=fish.get("forced",0)+1
		fish.wounds+=[1,2,2,3][fish.tier]
		fish.P+=15
		cue.emit("rush")
func give_trait(k):
	if k in s.traits:return
	else:s.traits.append(k)
	if k not in d.rods:d.rods.append(k)
func attack():
	if pull or hook or lock>0:return
	super.attack()
	if hook and (6 in s.traits or (s.moon and not s.copied)):
		bolt(ship,aim.rotated(.23),2,355,160,true,4)
func on_impact(p,e):
	if not e or hook.proc:return
	hook.proc=true
	marker_enemy=e
	mark_time=1.4
	var extra=2*int(15 in s.gear)+4*int(12 in s.gear and not s.mounted)+4*int(9 in s.gear and e.hp<=e.maxhp*.5)
	if extra:strike(e,extra)
	for t in s.traits:
		if t!=6:proc(t,e,1)
	if 8 in s.gear and e.hp<=0 and not timers.has("discharge"):
		timers.discharge=.25
		proc(4,e,2)
	if 10 in s.gear and e.state=="tell":e.slow=1.8;e.wait+=.14
	if 19 in s.gear and not timers.has("salvo"):
		timers.salvo=2.
		for j in 5:bolt(ship,aim.rotated((j-2)*.24),2,200,190,true,3)
	if 16 in s.gear and not e.king:shove(e,e.p.direction_to(ship)*20)
func proc(t,e,g,chain=false):
	if t==0 and timers.has("block"):return
	beat("chain" if chain else "rod",e.p,t,ship)
	if not chain:cue.emit("sigil")
	match t:
		0:
			if not timers.has("block"):
				timers.shield=1.
				timers.block=5.
				source=1
		1: strike(e,2+g)
		2:
			for side in [-1,1]:bolt(e.p,aim.rotated(.48*side),2,170,100,true,3+g)
		3:
			e.slow=1.5
			if not e.king:shove(e,e.p.direction_to(ship)*18)
		4:
			var left=2+g
			for x in room.foes.duplicate():
				if left>0 and x.p.distance_to(e.p)<135:
					fx.append({"p":x.p,"kind":"arc","start":ship,"life":.32})
					strike(x,3+g)
					left-=1
		5:bolt(ship,aim,5,220,155,true,4+g)
		6:bolt(ship,aim.rotated(-.24),2,310,175,true,4)
		7:
			for x in room.foes.duplicate():
				if x.p.distance_to(Geometry2D.get_closest_point_to_segment(x.p,ship,ship+aim*150))<24:strike(x,2+g)
		8: strike(e,2 if s.hp>3 else 6)
		9: e.slow=2.;e.stun=maxf(e.stun,.23)
func launch(e):
	super.launch(e)
	var u=Vector2.RIGHT.rotated(e.angle)
	if e.lost<0:
		if e.king and e.rage:
			if e.id==48 and e.attack==0:
				for side in [-1,1]:bolt(e.p,u.rotated(.88*side),2,126,126)
			if e.id==52 and e.attack==1:
				for side in [-1,1]:bolt(e.p,u.rotated(1.35*side),2,118,158)
			if e.id==53 and e.attack==7:bolt(e.p,u,5,111,270)
		if e.get("mods",[]):beat("cast",e.p,e.mods[0],e.dest)
		for t in e.get("mods",[]):
			match t:
				0:e.hp=mini(e.maxhp,e.hp+2)
				1,7:bolt(e.p,u,2,145+15*e.grade,185)
				2,4,6:
					for side in [-1,1]:bolt(e.p,u.rotated(.38*side),2,118,180)
				3,9:puddle(e.dest,false,40,2)
				5:bolt(e.p,u,5,90,200)
				8:
					if e.hp<e.maxhp*.4:e.wait+=.08
	if e.id==53 and s.copied and e.lost<0:bolt(e.p,-u.rotated(PI-.32),5,65,240)
func tick_chain(dt):
	mark_time-=dt
	for a in s.bag.duplicate():
		if not armed(a):continue
		a.cd-=dt
		a.immune-=dt
		var side=1 if s.mounted.front()==a.serial else -1
		var goal=bounded(ship-aim*31+aim.orthogonal()*side*(22+sin(age*4)*6))
		var prey=null
		if not fish and not pull and room.foes:
			if mark_time>0 and marker_enemy in room.foes:prey=marker_enemy
			else:
				for x in room.foes:
					if x.p.distance_to(ship)<84:prey=x;break
		if prey and a.cd<=0 and not obstructed(ship,prey.p):
			goal=prey.p
			if a.p.distance_to(goal)<20:
				a.cd=(1.65 if mark_time>0 else 2.45)*(.7 if 18 in s.gear else 1.)
				strike(prey,[4,6,9,12][tier(a.id)]+(3 if a.get("fusion",false) else 0))
				cue.emit("chomp")
				proc(a.kind,prey,1,true)
				for t in a.mods:proc(t,prey,quality(a),true)
				if 1 in s.gear and a.kind!=4 and 4 not in a.mods:proc(4,prey,0,true)
				add_fx(a.p,"gold")
				a.hp-=1
		a.p=a.p.move_toward(goal,dt*252)
		if a.immune<=0:
			for b in effects.duplicate():
				if not b.good and b.kind!=3 and a.p.distance_to(b.p)<13:
					effects.erase(b)
					a.hp-=1
					a.immune=1.
					add_fx(a.p,"hurt",1)
					break
		if a.hp<=0:
			eat(a)
			say(NAMES[a.id]+" 已耗尽 · I 换鱼")
func take_shadow(p):
	if pull or fish or halt>0:return
	var e=target(p)
	if not e:return say("等敌人收招露出金环，靠近后按住右键")
	if timers.has("slip"):return say("等鱼钩收回")
	if not essence(e):return say(preview(e))
	if s.tide<price(e):return say("潮能不足 · 危险捕获或每层首次空钩清场 +1")
	held=false
	hook={}
	tug=true
	pull={"e":e,"progress":0.0,"time":0.0,"stun":0.0,"ready":0.0,"loose":0.0}
	e.stun=5
func release():
	tug=false
	if pull and pull.ready>0:resolve_pull(true)
func resolve_pull(success):
	var e=pull.e
	pull={}
	e.stun=.35
	e.state="swim"
	e.wait=.55
	if not success:
		timers.slip=1.2
		cue.emit("snap")
		return say("脱手了 · 等下一次收招")
	e.lost=e.kind
	s.tide-=2 if e.king else 1
	if 4 in s.gear and not s.get("refund",false):
		s.refund=true
		s.tide+=1
	var names=[]
	for t in essence(e):
		give_trait(t)
		names.append(TRAIT[t])
		beat("steal",ship,t,e.p,"",.82)
	shake=.14
	freeze=.09
	say("入竿  "+" + ".join(names)+"  ·  "+EFFECT[s.traits.back()])
	ttl=3
	cue.emit("steal")
	add_fx(ship,"gold")
	persist()
func tick_pull(dt,input):
	var e=pull.e
	if not e in room.foes or obstructed(ship,e.p) or ship.distance_to(e.p)>232:return resolve_pull(false)
	pull.time+=dt
	if pull.ready>0:
		pull.ready-=dt
		if pull.ready<=0:resolve_pull(false)
		return
	var away=input.dot(e.p.direction_to(ship))
	var opposing=fmod(pull.time,.95)>.68
	if tug:
		pull.loose=0.
		var rate=52 if e.king else 96
		pull.progress+=dt*rate*((-.28 if opposing else .95)+away*.72)
		if away<.25 and not h.opt.assist:pull.progress=minf(78,pull.progress)
		move_ship(ship.direction_to(e.p)*dt*(85 if opposing else 26))
	else:
		pull.loose+=dt
		if pull.loose>.44:return resolve_pull(false)
	if pull.progress>=100:
		cue.emit("lockon")
		pull.ready=.55+(.5 if 6 in s.gear else 0.)
	if pull.time>5:resolve_pull(false)
func evade(dir):
	super.evade(dir)
	if 17 in s.gear:dash_cd=minf(.9,dash_cd)
func step(dt,input):
	if s.menu or not alive or pending:return
	for b in beats.duplicate():
		b.life-=dt
		if b.life<=0:beats.erase(b)
	shake=maxf(0,shake-dt)
	if freeze>0:
		freeze-=dt
		return
	if pull:tick_pull(dt,input)
	if fish and fish.stage=="fight":
		reeling-=dt
		if held and reeling<=0:
			cue.emit("strain" if fish.T>80 else "ratchet")
			reeling=.24 if fish.T>80 else .16
		if fish.T>90 and not fish.get("hurt",false):
			fish.wounds+=1
			fish.hurt=true
		if fish.T<80:fish.hurt=false
		if 2 in s.gear and held:fish.P+=dt*3
		if 4 in fish.mods and fish.T>83 and not fish.get("spark",false) and fish.hi>.22:
			fish.spark=true
			hurt(4)
			if not alive:return
	super.step(dt,input)
	if not alive or halt>0:return
	tick_chain(dt)
	if not room.foes and not fish and not room.paid:room.paid=true
	if room.closed and not room.foes and not fish and not room.reward and role()!=9:
		room.reward=true
		if room.has("hunts") or room.get("fight",false):
			if room.get("fight",false) and not s.get("salvaged",false):
				s.salvaged=true
				s.tide=mini(3,s.tide+1)
			s.kills+=1
			if s.kills%2==0 and (14 in s.gear or 8 in s.traits):s.hp=mini(s.maxhp,s.hp+1)
			if not room.get("fight",false) and (s.kills%4==0 or (13 in s.gear and s.kills%2==0)):s.bait=mini(8,s.bait+1)
			if role() in [8,12] and not room.get("fight",false):
				s.earn+=1
				s.offer=h.pool(s.map.key+s.node+5,2,"reef")
				s.menu="loot"
		persist()
func weather():
	if s.sea in s.nature:return 0
	return super.weather()
func visibility():
	if dark():return 180 if 11 in s.gear or 1 in d.crew else 114
	return super.visibility()

# The two headlands use convex half-planes. The rest of the route remains open.
func inside_cape(p,margin):
	if s.sea!=0:return false
	var d=p.x+p.y*1.18
	return minf(d,640+360*1.18-d)<144+margin

func obstacle(p):
	if super.obstacle(p):return true
	if not inside_cape(p,12):return false
	# An older save can start inside the new headland. Permit motion toward open water.
	return absf(p.x-320+(p.y-180)*1.18)>=absf(ship.x-320+(ship.y-180)*1.18)

func obstructed(a,b):
	return inside_cape(a,0) or inside_cape(b,0) or super.obstructed(a,b)
