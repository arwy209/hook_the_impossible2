extends RefCounted

signal cue(kind)
const REEFS=[
	[Vector2(206,161),Vector2(419,252)],
	[Vector2(141,214),Vector2(318,132),Vector2(465,202)],
	[Vector2(195,159),Vector2(380,207),Vector2(485,130)],
	[Vector2(154,201),Vector2(312,119),Vector2(440,232),Vector2(241,273)],
	[Vector2(151,167),Vector2(325,192),Vector2(466,119),Vector2(422,275)],
	[Vector2(161,250),Vector2(271,169),Vector2(413,232),Vector2(465,91)]
]
const POOLS=[Vector2(102,114),Vector2(245,219),Vector2(379,101),Vector2(539,248),Vector2(556,156)]
const MOON=Vector2(312,63)
const BOX=Vector2(80,264)
const AI=preload("hunt_ai.gd")
const MOON_ID=99
const POWERS=preload("catalog.gd").POWERS
var h
var round_no=0
var casts=0
var hits=0
var spines=[]
var twin=0.0
var wind=0.0
var boss=false
var shadow=false
var rounds=0
var echo_clock=2.4
var landed=false
var broke=-1
var intro=0.0
var ending=false
var surge=0.0
var gift=true
var storm_clock=4.0
var surges=[]
var spare=-1
var spare_uses=0
var trauma=""
var ship=Vector2(318,258)
var speed=Vector2.ZERO
var aim=Vector2(320,100)
var hp=8
var max_hp=8
var bait=12
var cargo=[]
var slot=0
var limit=8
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
	if 0 in h.d.crew: bait+=3
	if h.imprint>=0:
		power=h.imprint
		charges=1
	shield=1 in h.pack
	refresh()
	say("圆泡平静，尖浪有敌 · I 查看搭配，H 查看海主")

func refresh():
	round_no+=1
	gift=true
	pools.clear()
	var ids=h.WATERS[h.visit][3].duplicate()
	if round_no%2==0:
		ids[3]=h.WATERS[h.visit][4]
		ids[0]=h.WATERS[h.visit][3][0]
	elif round_no>=3:
		ids[4]=[9,7,10,12,16,20][h.visit]
	for i in range(ids.size()-1,0,-1):
		var j=rng.randi_range(0,i)
		var tmp=ids[i]
		ids[i]=ids[j]
		ids[j]=tmp
	if h.visit==0 and round_no==1 and not calm(ids[0]):
		var j=ids.find(0)
		ids[j]=ids[0]
		ids[0]=0
	for i in ids.size(): pools.append({"pos":POOLS[i],"id":ids[i],"done":false})
	if (h.d.moon or h.d.mirror) and h.visit==3: pools.append({"pos":MOON,"id":6,"done":false})
	if round_no>1: say("第 %d 潮 · 鱼群回来了，偶数潮有深水猎物"%round_no)

func change_tide():
	if not quiet(): return
	if pools.filter(func(s):return s.done).size()<3:
		say("本潮钓过三个点后可提前换潮")
		return
	refresh()

func provision():
	if not quiet() or not cargo: return
	var id=take_cargo()
	bait+=2
	say("将"+h.FISH[id][0]+"分成两份鱼饵")

func drift(p,amount):
	var next=within(ship+ship.direction_to(p)*amount)
	for r in rocks:
		if next.distance_to(r)<30: return
	ship=next

func reflection():
	return h.visit==0 and h.reflected() and not h.d.seen[31] and not landed and not h.tempest

func shadow_pos():
	return within(ship+Vector2(0,32 if ship.y<255 else -32))

func challenge():
	if not quiet(): return
	if landed:
		say("本航已捕获海主，可返港铸造遗物")
		return
	var missing=h.hunting(h.visit)
	if missing:
		say(missing)
		return
	boss=true
	intro=1.9
	timer=0
	hold=false
	lines.clear()
	spawn(h.PATTERNS[h.visit][0],Vector2(540 if ship.x<320 else 95,126),1.1,true)
	cue.emit("boss")

func say(s):
	notice=s
	timer=2.6

func quiet():
	return not fish and not foes

func calm(id):
	return id<25 and h.BEAST[id]==0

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
		if h.FISH[lure][0]==h.BAIT[h.visit]:
			id=h.WATERS[h.visit][4]
		else: id=h.WATERS[h.visit][3][2]
	elif bait<=0:
		say("饵已用完 · F 用活鱼作饵，或返港")
		return
	else: bait-=1
	casts+=1
	pools[index].done=true
	begin(id,pools[index].pos)

func begin(id,p):
	hold=false
	timer=0
	fish={"id":id,"origin":p,"pos":p,"time":0.0,"left":.55,"beat":-1,"out":false,
		"tension":.5,"progress":0.0,"matched":0.0,"surface":false,"cm":0 if id==MOON_ID else int(h.CM[id]*rng.randf_range(.8,1.3))}
	cue.emit("cast")

func spawn(id,p,delay,king=false):
	var life=[176,238,320,405,490,620][h.visit] if king else 19+id*2+h.visit*5
	if king and shadow: life=565
	foes.append({"id":id,"pos":p,"hp":life,"max":life,"state":"seek","time":delay,"target":ship,
		"king":king,"move":id,"stripped":-1,"slow":0.0,"crash":false,"rage":false,"wind":1.0,"index":0,"zones":[],"spent":false,"glow":0.0,"hit":false,"dir":Vector2.ZERO})
	fought=true

func release(manual):
	if not fish: return
	var id=fish.id
	if boss:
		spawn(h.PATTERNS[h.visit][0],fish.pos,.9,true)
		var e=foes[0]
		e.hp=ceili(e.max*.26)
		e.stripped=broke
		e.spent=broke>=0
		say("巨物挣脱 · 再次击破架势")
	elif fish.surface and not calm(id) and id!=MOON_ID:
		spawn(h.BEAST[id],fish.pos,1.15)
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
		f.out=h.BEAT[f.id%10][f.beat%4]=="1"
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
		if f.id==5 or boss: gain*=.78
		if boss and f.out and speed.length()>65: gain*=1.45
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
		if hard and f.id!=MOON_ID and not boss:
			var origin=Vector2(54 if ship.x>320 else 585,140)
			spawn(h.BEAST[f.id],origin,.8)
			if f.id==5 or h.visit>=4 or f.id==h.WATERS[h.visit][4]:
				spawn(2+(h.BEAST[f.id]+1)%6,Vector2(306,68),1.8)
			cue.emit("danger")
	if f.progress<1: return
	fish={}
	hold=false
	cue.emit("catch")
	if boss:
		boss=false
		landed=true
		fought=false
		if shadow:
			h.land(31,f.cm)
			ending=true
			cue.emit("victory")
			return
		h.d.kills[h.visit]+=1
		if h.tempest: h.d.storms[h.visit]+=1
		h.land(f.id,f.cm)
		coins+=(6+2*h.visit)*(2 if h.tempest else 1)
		ending=h.visit==5 and not h.tempest
		say(h.FISH[f.id][0]+" 已入图鉴 · 海主赏金与新配方")
		cue.emit("victory")
		return
	if f.id==MOON_ID:
		h.d.moon=true
		h.save()
		say("月影离海 · 钩击 +4，远处水纹隐入夜色")
		return
	h.land(f.id,f.cm)
	cargo.append(f.id)
	slot=cargo.size()-1
	tide=mini(3,tide+(2 if gift and h.d.trophy==3 else 1))
	gift=false
	if f.id==0:
		shoal=3.0
		say("银梭 %d cm · 鱼群跃出水面，潮能 +1"%f.cm)
	elif f.id==1:
		lantern=22.0
		say("灯笼虾 %d cm · 虾群照亮平静钓点 22 秒"%f.cm)
	else:
		say("钓获 %s   %d cm · 潮能 +1"%[h.FISH[f.id][0],f.cm])

func right_click(p):
	if fish or intro>0: return
	if not foes:
		if reflection() and p.distance_to(shadow_pos())<26:
			shadow=true
			challenge()
			return
		if not h.d.moon and not h.d.mirror and p.distance_to(MOON)<38:
			begin(MOON_ID,MOON)
		return
	var target=null
	for e in foes:
		if e.state=="rest" and not e.spent and e.move>=2 and (target==null or e.pos.distance_to(p)<target.pos.distance_to(p)): target=e
	if target==null:
		say("躲开出招，等金钩亮起再右键")
	elif tide==0: say("钓获一条鱼可补 1 格潮能")
	else:
		tide-=1
		target.spent=true
		target.stripped=target.move
		if target.king: broke=target.move
		if power>=0 and charges>0:
			spare=power
			spare_uses=charges
		power=target.move-2
		charges=3 if 7 in h.pack else 2
		h.d.echo[power]=true
		h.save()
		cue.emit("catch")
		say("夺得"+POWERS[power]+" · Q 使用，C 换招 · 工坊已记录")

func within(p):
	return p.clamp(Vector2(22,52),Vector2(618,293))

func style():
	return -1 if not cargo else h.FISH[cargo[slot]][2]

func strike(e,n):
	if e not in foes: return
	if e.crash: n+=17 if h.d.trophy==0 else 5
	if 6 in h.pack and (e.slow>0 or e.state=="stun" or e.crash): n+=8
	if e.king and e.state=="tell" and e.rage: n=maxi(1,int(n*.5))
	e.hp-=n
	e.glow=.13
	bursts.append([e.pos,.24])
	cue.emit("hit" if e.hp>0 else "kill")
	if e.hp>0: return
	foes.erase(e)
	if not foes:
		surges.clear()
		spines.clear()
		lines.clear()
	if e.king:
		begin(31 if shadow else 25+h.visit,e.pos)
		fish.progress=.16
		fish.surface=true
		cue.emit("open")

func swap():
	if spare<0: return
	var p=power
	var c=charges
	power=spare
	charges=spare_uses
	spare=p
	spare_uses=c

func use_power():
	if fish or not foes or intro>0: return
	if charges<=0:
		say("C 换招或在敌人出招后右键夺招")
		return
	charges-=1
	if h.d.trophy==5: hp=mini(max_hp,hp+2)
	if 11 in h.pack: twin=5
	if power==0: guard=3.0
	if power==4:
		for i in 7: shoot((i-3)*.17)
	if power==5:
		guard=.85
		dash(aim-ship)
	for e in foes.duplicate():
		if power==1: strike(e,28 if 5 in h.pack else 22)
		if power==2:
			e.state="stun"
			e.time=1.6 if e.king else 4.0
		if power==3:
			e.pos=within(e.pos+ship.direction_to(e.pos)*110)
			strike(e,20)
		if power==5 and ship.distance_to(e.pos)<210: strike(e,40)
	cue.emit("cast")

func linked():
	return power>=0 and charges>0 and style()==h.MATCHES[power]

func link_attack(kind):
	cue.emit("open")
	if kind==0: guard=3
	if kind==1 or kind==4:
		for i in 7: shoot((i-3)*.21)
	if kind==2: hp=mini(max_hp,hp+2)
	if kind==5: cool=0
	for e in foes.duplicate():
		if kind==5 and ship.distance_to(e.pos)>180: continue
		if kind!=4: strike(e,[18,26,18,34,0,45][kind])

func use_fish():
	if fish or not cargo or intro>0: return
	if quiet():
		cast(nearest(ship),true)
		return
	var k=style()
	var fuse=linked()
	var id=take_cargo()
	var n=h.FISH[id][4]
	if 9 in h.pack: hp=mini(max_hp,hp+2)
	if 7 in h.pack and power>=0: charges=mini(4,charges+1)
	if k==1: hp=mini(max_hp,hp+n)
	if k==7: tide=mini(3,tide+n)
	if k==8:
		for j in 5: shoot((j-2)*.23,n)
	if k==0:
		var t=foes[0]
		for e in foes:
			if ship.distance_to(e.pos)<ship.distance_to(t.pos): t=e
		strike(t,n)
	for e in foes.duplicate():
		if k==2 or k==4:
			e.state="stun"
			e.time=(4.0 if k==4 else 1.6)*(.45 if e.king else 1.0)
		if k==2 or k==5: e.pos=within(e.pos+ship.direction_to(e.pos)*120)
		if k==9: e.slow=4
		if k in [2,3,4,5,6,9]: strike(e,n+(6 if k==3 and 5 in h.pack else 0))
	if fuse and foes:
		charges-=1
		link_attack(power)
		say("合技 · "+h.LINK[power]+"   "+h.COMBO[power])
	else: say("消耗"+h.FISH[id][0]+" · "+h.FISH[id][3])

func dash(d):
	if cool>0: return
	if not d: d=ship.direction_to(aim)
	speed=d.normalized()*345
	dodge=.19
	guard=maxf(guard,.36)
	cool=.72 if 10 in h.pack else 1.15
	if 10 in h.pack: wind=.72
	if h.d.trophy==1 and foes and not fish:
		shoot(-.36)
		shoot(.36)

func hurt(e,move):
	if e.hit: return
	e.hit=true
	if guard>0: return
	guard=1.0
	if shield:
		shield=false
		say("补船板挡下了这次攻击")
		return
	var n=(3 if e.rage else 2) if e.king else (2 if move in [3,5,7] or h.visit>=3 else 1)
	hp=maxi(0,hp-n)
	flash=.4
	trauma=h.MOVES[move]+" -"+str(n)
	cue.emit("hurt")
	say(trauma)

func shoot(angle,bonus=0):
	var k=style()
	var damage=6+(4 if h.d.moon else (2 if h.d.mirror else 0))
	damage+=3 if k==0 else 0
	damage+=6 if wind>0 else 0
	if 3 in h.pack: damage-=2
	lines.append({"p":ship,"v":Vector2.RIGHT.rotated((aim-ship).angle()+angle)*505,
		"age":0.0,"back":false,"k":k,"dmg":damage+bonus,"again":false,"pierced":false})

func volley():
	rounds+=1
	if h.d.seen[31] and rounds%4==0: shoot(-.095,4)
	var k=style()
	shoot(0)
	if 3 in h.pack: shoot(.16)
	if twin>0 or k==6 or (8 in h.pack and tide==3):
		shoot(-.23)
		shoot(.29)
	reload=.27 if k==4 else .39
	cue.emit("cast")

func hook_hit(e,l):
	hits+=1
	if l.k==1 and hits%4==0: hp=mini(max_hp,hp+1)
	if l.k==2 or (h.d.trophy==4 and ship.distance_to(e.pos)<125): e.slow=1.4
	if l.k==7 and hits%3==0: tide=mini(3,tide+1)
	var dmg=l.dmg
	if l.k==9 and ship.distance_to(e.pos)<120: dmg+=9
	if h.d.trophy==2 and hits%5==0: dmg+=5
	if l.k==3 or (h.d.trophy==2 and hits%5==0):
		if 5 in h.pack: dmg+=4 if l.k==3 else 7
		for other in foes.duplicate():
			if other!=e: strike(other,4)
	strike(e,dmg)

func hooks(dt):
	for l in lines.duplicate():
		if l not in lines: continue
		l.age+=dt
		var old=l.p
		var back=l.back
		if back:
			l.p=l.p.move_toward(ship,610*dt)
			if l.p.distance_to(ship)<5: lines.erase(l)
			if l.again or (4 not in h.pack and l.k!=8): continue
		else:
			l.p+=l.v*dt
			if l.age>(.98 if l.k==5 else .68) or within(l.p)!=l.p: l.back=true
			if l.pierced: continue
		for e in foes:
			if Geometry2D.get_closest_point_to_segment(e.pos,old,l.p).distance_to(e.pos)<(26 if e.king else 16):
				if back: l.dmg=roundi(l.dmg*.65)
				hook_hit(e,l)
				if not back and (4 in h.pack or l.k==8): l.pierced=true
				else: l.back=true
				l.again=back
				break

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
	if intro>0:
		intro-=dt
		return
	wind-=dt
	twin-=dt
	lantern-=dt
	shoal-=dt
	timer-=dt
	guard-=dt
	cool-=dt
	dodge-=dt
	flash-=dt
	reload-=dt
	if dodge<=0: speed=speed.move_toward(d.normalized()*144,dt*900)
	var pull=ship.direction_to(fish.pos)*48 if fish and (fish.id==5 or boss) and fish.out else Vector2.ZERO
	ship=within(ship+(speed+pull)*dt)
	for r in rocks:
		if ship.distance_to(r)<30: ship=r+r.direction_to(ship)*30
	if fish: tug(dt)
	for e in foes: AI.tick(self,e,dt)
	if shadow and foes:
		echo_clock-=dt
		if echo_clock<=0:
			# The double locks on before releasing the volley. Telegraph from the bow.
			echo_clock=1.85 if foes[0].rage else 2.55
			var source=foes[0].pos
			var dir=source.direction_to(ship)
			for angle in [-.25,0,.25]:
				spines.append({"pos":source,"v":dir.rotated(angle)*182,"life":3.0,"power":2,"warning":.66})
			cue.emit("danger")
	AI.fly(self,dt)
	if h.tempest and foes:
		storm_clock-=dt
		if storm_clock<=0:
			surges.append([ship,1.3])
			storm_clock=3.2
			cue.emit("danger")
		for zone in surges.duplicate():
			zone[1]-=dt
			if zone[1]<=0:
				if ship.distance_to(zone[0])<44: hurt({"king":true,"hit":false,"rage":false},3)
				bursts.append([zone[0],.24])
				surges.erase(zone)
	else: surges.clear()
	if hold and foes and not fish and reload<=0: volley()
	hooks(dt)
	for b in bursts.duplicate():
		b[1]-=dt
		if b[1]<=0: bursts.erase(b)
	if fought and not foes and not fish:
		fought=false
		h.d.wins[h.visit]+=1
		coins+=4 if 2 in h.d.crew else 2
		h.save()
		if not h.d.blueprint:
			h.d.blueprint=true
			h.save()
			say("获得鱼灯图纸 · 回港工坊可制作")
		else: say("追兵退去 · 获得 %d 金"%(4 if 2 in h.d.crew else 2))
	if quiet() and pools.all(func(s):return s.done): refresh()
