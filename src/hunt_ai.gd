extends "deck.gd"
const TELL=[.80,.85,.95,.9,.9,1.0,.8]
const SWING=[.24,.42,.12,.20,.3,.2,.3]

func spawn(kind,p,delay=1.0,king=false,body=-1,hp=18):
	var idx=body-48
	if king: hp=STRAIN[idx]
	var e={"p":p,"kind":kind,"id":body,"king":king,"maxhp":hp,"hp":hp,"wait":delay,"state":"swim",
	"angle":0.0,"dest":ship,"from":p,"flash":0.0,"turn":0,"lost":-1,"rage":false,"hit":false,
	"slow":0.0,"attack":kind,"stun":0.0,"mirror":[]}
	room.foes.append(e)
	room.paid=false
	s.active=true
	return e

func add_fx(pos,kind,n=0):
	fx.append({"p":pos,"kind":kind,"n":n,"life":.38})

func hurt(kind,n=1):
	if safe>0 or damage>0 or not alive: return
	if dash>.05 and dash<=.21:
		timers.graze=3.0
		cue.emit("shield")
		return
	if timers.has("under") and kind in [2,5]: return
	if anchor and kind==1:
		timers.anchor=4.0
		safe=.4
		cue.emit("shield")
		return
	if timers.has("shield"):
		timers.erase("shield")
		if source>1:
			source-=1
			timers.shield=1.5
		safe=.4
		cue.emit("shield")
		return
	s.hp=maxi(0,s.hp-n)
	damage=1.1
	s.last_hit=["合钳","冲撞","飞刺","触腕","电弧","浪尖","镜钩","鲸口"][kind]
	damage_log=s.last_hit+"  −"+str(n)
	cue.emit("hurt")
	add_fx(ship,"hurt",n)
	exit_hold=0
	if s.hp<=0:
		alive=false
		h.finish(true)

func strike(e,n):
	if e.hp<=0 or e not in room.foes: return
	e.hp-=n
	e.flash=.095
	add_fx(e.p,"hit",n)
	cue.emit("hit")
	if e.hp>0: return
	room.foes.erase(e)
	add_fx(e.p,"kill")
	cue.emit("kill")
	if e.king:
		room.foes.clear()
		effects.clear()
		hook={}
		fish={"id":e.id,"stage":"broken","p":e.p,"enemy":e}
		say("已破势 · 点击尾波抛钩，亲手收服")
		held=false
	elif not room.foes and not room.paid:
		s.earn+=1 if room.get("fight",false) else (4 if s.storm else 2)
		room.paid=true
		effects.clear()

func bolt(p,dir,kind,speed,dist,friendly=false,n=1):
	effects.append({"p":p,"v":dir*speed,"kind":kind,"life":dist/speed,"good":friendly,"power":n,"hit":[]})

func puddle(p,good,r,l):
	effects.append({"p":p,"v":Vector2.ZERO,"kind":3,"life":l,"good":good,"r":r,"hit":[]})

func tick_shots(dt):
	for a in effects.duplicate():
		a.life-=dt
		a.p+=a.v*dt
		if a.life<=0 or (a.kind!=3 and obstacle(a.p)):
			effects.erase(a)
			continue
		if a.kind==3:
			if a.good:
				for e in room.foes.duplicate():
					if a.p.distance_to(e.p)<a.r:
						e.slow=.4
						if not e in a.hit:
							a.hit.append(e)
							strike(e,6)
			elif ship.distance_to(a.p)<a.r: slow=.25
			continue
		if a.good:
			for e in room.foes.duplicate():
				if e in a.hit: continue
				var delta=e.p-a.p
				if delta.length()<18 or (a.kind==5 and abs(delta.dot(a.v.normalized()))<12 and delta.length()<52):
					a.hit.append(e)
					strike(e,a.power)
					if a.kind==5: shove(e,a.v.normalized()*45,8)
					else:
						effects.erase(a)
						break
		else:
			var delta=ship-a.p
			if a.kind==5:
				if abs(delta.dot(a.v.normalized()))<14 and abs(delta.dot(a.v.normalized().orthogonal()))>16 and delta.length()<56:
					hurt(5)
					move_ship(a.v*dt)
			elif delta.length()<14:
				hurt(a.kind)
				effects.erase(a)
			if not alive: return

func shove(e,off,bonus=0):
	if e.king or e.hp<=0: return
	var p=bounded(e.p+off)
	if obstacle(p) or obstructed(e.p,p):
		e.stun=.6
		if bonus: strike(e,bonus)
	elif ship.distance_to(p)>29: e.p=p

func start_tell(e):
	var kind=e.kind
	var boss=e.id-48
	if e.king:
		var order=[[0,0,1],[2,0],[4,1],[3,3,0],[1,0,1],[7,5,4],[6,1]][boss]
		kind=order[e.turn%order.size()]
		if e.rage and boss==4: kind=1
	if e.lost==kind: kind=0 if kind!=0 else 1
	if e.king and e.rage and boss<6 and e.turn%3==2 and e.lost<0:
		kind=[1,2,4,3,1,7][boss]
	if e.king and boss<6 and s.storm and e.turn%3==2:
			kind=[1,2,4,3,1,7][boss]
			if e.lost==kind: kind=0 if kind!=0 else 1
	e.attack=kind
	e.state="tell"
	e.wait=(.78 if e.rage else .94) if e.king else TELL[kind]
	if kind==7: e.wait=2.2
	e.from=e.p
	e.dest=ship
	e.angle=e.p.direction_to(ship).angle()
	e.hit=false
	e.turn+=1
	if e.king and e.id==51 and e.rage:
		add_fx(Vector2(640,360)-e.p,"false_eye")
	if kind==3:
		puddle(ship,false,40,2)
		if e.rage: puddle(ship+Vector2(70,0),false,35,2)
	cue.emit(["shell","rush","spikes","ink","electric","wave","rush","wave"][kind])

func launch(e):
	e.state="swing"
	var k=e.attack
	var u=Vector2.RIGHT.rotated(e.angle)
	e.wait=SWING[k] if k<7 else .2
	if k==2:
		var count=7 if e.king else 5
		for i in count:
			var a=(i-(count-1)*.5)*.24
			if e.king and e.rage and i==3:continue
			if e.rage and e.turn%2: a+=.43
			if s.storm and e.king: bolt(e.p,u.rotated(a+.22),2,84,180)
			bolt(e.p,u.rotated(a),2,100,200)
	elif k==5:
		bolt(e.p,u,k,86,310)
	elif k==4 and e.rage:
		e.wait=.55
	elif k==6: e.wait=.35

func touch(e,dt):
	var k=e.attack
	var u=Vector2.RIGHT.rotated(e.angle)
	var span=110 if e.king else 75
	var hit=false
	if k==1:
		var next=bounded(e.p+u*dt*(450 if e.id==52 else (360 if e.king else 329)))
		if obstacle(next) or next==e.p:
			e.state="rest"
			e.wait=1.8
			strike(e,24 if e.id==52 else 18)
			return
		e.p=next
		hit=ship.distance_to(next+u*10)<17
	elif k==0 or k==7:
		hit=ship.distance_to(e.p)<(55 if k==7 or e.king else 46) and absf(wrapf(e.angle-e.p.direction_to(ship).angle(),-PI,PI))<.8
	elif k in [3,4,6]:
		if k==4: span=225
		if k==6: span=150
		var point=Geometry2D.get_closest_point_to_segment(ship,e.p,e.p+u*span)
		hit=ship.distance_to(point)<(17 if k==4 else 15) and not obstructed(e.p,point)
	if k in [3,4] and e.king and e.rage and e.lost<0 and not hit:
		var arm=u.rotated(.72 if e.turn%2 else -.72)
		var point=Geometry2D.get_closest_point_to_segment(ship,e.p,e.p+arm*span)
		hit=ship.distance_to(point)<(17 if k==4 else 15) and not obstructed(e.p,point)
	if hit and not e.hit:
		e.hit=true
		hurt(k,2 if k==7 or (k==1 and e.id==52) else 1)

func enemies(dt):
	var limit=[2,2,3,3,3,4][s.sea]
	if fish: limit=maxi(1,limit-1)
	if h.opt.assist: limit=maxi(1,limit-1)
	var busy=room.foes.filter(func(e):return e.state in ["tell","swing"]).size()
	for e in room.foes.duplicate():
		e.flash=maxf(0,e.flash-dt)
		e.slow=maxf(0,e.slow-dt)
		e.stun=maxf(0,e.stun-dt)
		if e.stun>0: continue
		e.wait-=dt
		var dist=ship.distance_to(e.p)
		if timers.has("current"): shove(e,aim*dt*50)
		if e.king and not e.rage and e.hp<=e.maxhp*.5:
			e.rage=true
			e.state="swim"
			e.wait=.8
			halt=1.1
			effects.clear()
			if e.id!=54:
				var guard=[[2,1],[1,0],[0,2],[4,1],[5,3],[2,4]][s.sea]
				var count=2 if s.storm or s.sea>=3 else 1
				for j in count:
					var side=(ship.x<320)==(j==0)
					spawn(guard[j],Vector2(605 if side else 35,110+140*j),1.2+j*.8,false,-1,18+2*s.sea)
				say("护卫入场 · 击破海主可驱散护卫")
			else: say("船影反转 · 留意镜钩")
			cue.emit("rage")
			return
		if e.state=="swim":
			var goal=[36,122,135,60,130,148,115][e.kind]
			if e.king and e.id!=54 and e.lost<0: goal=[38,108,116,76,108,48][e.id-48]
			if e.lost>=0 or e.kind==0: goal=36
			if e.kind==3 and e.king: goal=82
			if e.king and e.id==48 and e.turn%3==2:goal=123
			if e.king and e.id==49 and e.turn%2==1:goal=40
			var u=e.p.direction_to(ship)
			var speed=(79+s.sea*7)*(.5 if e.slow>0 else 1.0)
			if e.lost>=0 and not e.king: speed*=.72
			if dist>goal:
				var next=e.p+u*speed*dt
				if obstacle(next):
					var p=rocks[0]
					for a in rocks:
						if a.distance_to(next)<p.distance_to(next): p=a
					next=e.p+(e.p-p).normalized().rotated(1.32)*dt*speed
				e.p=bounded(next)
			if e.id==54 and e.lost<0:
				if trace.size()>=120:
					var pos=Vector2(640-trace.front().x,trace.front().y) if e.rage else Vector2(640,360)-trace.front()
					if not obstacle(pos): e.p=bounded(pos)
				while e.mirror and e.mirror[0].at<age-.20: e.mirror.pop_front()
				if busy<limit and e.mirror and e.mirror[0].at<=age:
					var shot=e.mirror.pop_front()
					var reflected=Vector2(-shot.u.x,shot.u.y) if e.rage else -shot.u
					e.state="tell"
					e.attack=6
					e.wait=.8
					e.hit=false
					e.angle=reflected.angle()
					e.dest=e.p+reflected*150
					cue.emit("rush")
					busy+=1
				continue
			if busy<limit and e.wait<=0 and dist<goal+22 and safe<=0:
				start_tell(e)
				busy+=1
		elif e.state=="tell":
			if e.attack==7:
				move_ship(ship.direction_to(e.p)*dt*(-68 if s.storm and e.wait>1.1 else 68))
			if e.wait>(.38 if e.rage else .46) and e.attack!=6:
				e.dest=ship
				e.angle=e.p.direction_to(ship).angle()
			if e.wait<=0: launch(e)
		elif e.state=="swing":
			touch(e,dt)
			if not alive: return
			if e.wait<=0:
				e.state="rest"
				e.wait=1.5 if h.opt.assist else 1.0
				if e.king and s.storm: e.wait*=.84
				if e.king and e.attack==1:e.wait+=.25
		elif e.wait<=0:
			e.state="swim"
			e.wait=(.26 if e.rage else .48) if e.king else .62
	tick_shots(dt)

func target(p):
	var best=null
	for e in room.foes:
		if e.state!="rest" or e.lost>=0 or e.p.distance_to(ship)>160 or obstructed(ship,e.p): continue
		if e.p.distance_to(p)>32 and not h.opt.aim: continue
		if best==null or p.distance_to(e.p)<p.distance_to(best.p): best=e
	return best

func steal(e):
	if not e or e.lost>=0 or e.state!="rest" or fish: return
	if s.tide<=0: return say("潮能不足 · 每钓起一条补 1 格")
	s.tide-=1
	e.lost=e.kind
	e.mirror.clear()
	s.power=e.kind
	buff=e.king
	h.report_story(1)
	s.uses=1 if e.king else 2+s.bonus
	d.powers[6+e.id-48 if e.king else e.kind]=1
	d.powers[e.kind]=1
	add_fx(e.p,"gold")
	cue.emit("steal")
	say("夺得"+MOVES[e.kind]+" · Q "+SKILL[e.kind]+" ×"+str(s.uses))

func perform(k,m=1.0):
	match k:
		0:
			timers.shield=1.5
			source=ceili(m)
		1:
			var p=ship
			for j in 12: move_ship(aim*8)
			for e in room.foes.duplicate():
				if Geometry2D.get_closest_point_to_segment(e.p,p,ship).distance_to(e.p)<34: strike(e,int(12*m))
			safe=.22
		2:
			for i in range(-2,3): bolt(ship,aim.rotated(i*.22),2,245,190,true,int(5*m))
		3: puddle(ship+aim*40,true,55,3*m)
		4:
			var a=room.foes.duplicate()
			a.sort_custom(func(x,y):return x.p.distance_to(ship)<y.p.distance_to(ship))
			var p=ship
			for e in a.slice(0,3):
				fx.append({"kind":"arc","p":e.p,"start":p,"life":.32})
				strike(e,int((14 if p==ship else 8)*m))
				p=e.p
		5: bolt(ship,aim,k,200,260,true,int(8*m))
		6: timers.mirror=3.0
	cue.emit("steal")

func use_power():
	if fish or s.uses<=0 or timers.has("power"): return
	s.uses-=1
	timers.power=1.0
	perform(s.power)

func use_fish(emergency=false):
	var id=active_id()
	if id<0 or fish: return
	if not room.foes and not emergency:
		if tier(id)==2: return say("巨物不能挂饵 · 选小鱼钓中鱼，中鱼钓巨物")
		aiming_bait=not aiming_bait
		return say("已挂 "+NAMES[id]+" · 提竿时消耗 1 条" if aiming_bait else "已换回基础饵")
	var k=FAMILY[id]
	if (k==-2 and s.hp>=s.maxhp) or (k==-1 and s.tide>=3): return say("已经满了")
	if not room.foes and k not in [-2,-1]: return
	remove_item()
	if k==-1: s.tide+=1
	elif k==-2: s.hp=mini(s.maxhp,s.hp+2)
	elif k==-3: bolt(ship,aim,2,300,220,true,15)
	else:
		perform(k,1.5)
		if tier(id)==2:
			if k==0: source=3
			else: timers.echo=.35; buff_echo=k
var buff_echo=-1

func tool(i):
	if i>=s.tools.size() or fish: return
	var k=s.tools[i]
	match k:
		0:
			if room.foes or s.hp>=s.maxhp: return say("平静时修船")
			s.hp=mini(s.maxhp,s.hp+3)
		1: s.light=40.0
		2: return say("挂礁时自动使用")
		3: timers.lure=6.0
		4:
			if s.uses>=2 or s.power<0 or buff: return
			s.uses+=1
		5: s.rope=2
	s.tools.remove_at(i)
	cue.emit("catch")

func nature():
	if fish: return
	if (s.moon or s.prism) and not timers.has("moon"):
		s.light=4
		for e in room.foes:
			if e.state=="swim": e.wait=minf(e.wait,.25)
		timers.moon=16.0
		if not s.moon: s.prism=false
	elif s.charges>0:
		s.charges-=1
		if s.env==0:
			perform(5)
			timers.current=3.0
		if s.env==1: perform(4,1.3)
		if s.env==2:
			s.light=6
			for e in room.foes:
				e.state="swim"
				e.wait=4
	else: say("尚无可用现象")
