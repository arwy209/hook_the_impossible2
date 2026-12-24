extends "hunt_ai.gd"
const MOON=55
const NATURE=56
func nearest(p):
	var best=null
	for a in room.pools:
		if a.done or a.p.distance_to(ship)>minf(235,visibility()): continue
		if best==null or p.distance_to(a.p)<p.distance_to(best.p): best=a
	return best

func primary(p):
	if pending or halt>0: return
	if fish:
		if fish.stage=="broken":
			var e=fish.enemy
			attach(e.id,e.p,-1,e)
			held=true
		elif fish.stage=="bite":
			if fish.b==-1: s.bait-=1
			else:
				if active_id()!=fish.b or selected_item().get("serial",-1)!=fish.get("serial",-1):
					fish={}
					aiming_bait=false
					return say("挂饵已变更，请重新抛竿")
				remove_item()
			var a=fish.pool
			a.done=true
			var b=fish.b
			aiming_bait=false
			attach(a.id,a.p,b)
			persist()
			held=true
		elif fish.stage=="wait":
			fish={}
			say("还没咬稳 · 等鱼漂沉下")
		else: held=true
		return
	held=true
	if room.foes:
		attack()
		return
	var a=nearest(p)
	if not a:
		say("靠近水纹再抛竿 · 沿金色浪口驶入邻湾")
		return
	if obstructed(ship,a.p): return say("礁石挡住鱼线 · 换个角度")
	if a.id==30 and not s.moon and ship.x>290:
		return say("镜中鱼 · 从左侧暗礁背光面抛竿")
	if a.id==28 and s.moon and s.light<=0 and not room.get("lamp",false):
		return say("月帆鲸游向深处 · 中央按 E 点船灯")
	if a.id>=48 and aiming_bait: return say("海主不吃活饵 · 按 F 卸饵再挑战")
	if a.id>=48:
		if a.id<54 and not d.marks[s.sea]: return say("先调查航标 · "+LAND[s.sea])
		a.done=true
		var j=a.id-48
		intro=j
		halt=2.5
		spawn(KING[j],a.p,1.2,true,a.id,STRAIN[j])
		cue.emit("boss")
		persist()
		return
	var b=active_id() if aiming_bait else -1
	if b<0 and s.bait<=0: return say("饵已用尽 · F 挂活饵或 B 返港")
	if not accepts(a.id,b): return say("拒食，活饵已保留 · 换水域或按 F 卸饵")
	fish={"id":a.id,"b":b,"pool":a,"p":a.p,"stage":"wait","serial":selected_item().get("serial",-1) if b>=0 else -1,"left":rng.randf_range(.62,1.48)}
	held=false
	cue.emit("cast")

func take_shadow(p):
	if fish or hook or halt>0: return
	if room.foes:
		var e=target(p)
		if e: steal(e)
		else: say("敌人收招露出金钩时 · 靠近右键夺取")
		return
	if not env_here(): return say("在航标或风眼寻找影核")
	var moon=role()==3 and s.sea==3 and not s.moon and p.distance_to(marker())<52
	var cost=2 if moon else 1
	if not moon and (s.env_used or (env_id()==1 and not d.seen[50])): return say("影核沉寂 · 雷云需先收服鸣雷双鳍")
	if s.tide<cost: return say("需要 %d 格潮能 · 钓起一条补一格"%cost)
	if ship.distance_to(Vector2(320,180))>170: return say("驶近航标")
	s.tide-=cost
	attach(MOON if moon else NATURE,marker() if moon else Vector2(320,180),-1)
	held=false

func attach(id,p,b=-1,e=null):
	var ty=1 if id>=55 else tier(id)
	var r=11 if id==MOON else (6 if id==NATURE else rhythm(id))
	var angle=ship.direction_to(p)
	if angle.length()<.1: angle=Vector2.RIGHT
	var bonus=FAMILY[b] if b>=0 and ty==2 else -1
	fish={"id":id,"stage":"fight","p":p,"b":b,"enemy":e,"T":45.0,"P":0.0,"lo":0.0,"hi":0.0,"wear":0.0,"surface":false,
	"pattern":r,"tier":ty,"step":0,"dir":angle,"left":PATTERNS[r][0][1],"cross":false,"side":0.0,"trick":false,
	"bonus":bonus,"next_step":0,"oil":s.rope>0,"cm":roundi(cm(id)*rng.randf_range(.8,1.2)) if id<55 else 0}
	if s.rope: s.rope-=1
	if bonus==4:
		fish.p=Vector2(320,180)
		fish.dir=Vector2.UP
	if bonus==1: fish.dir=aim.normalized()
	if bonus==3: timers.trail=5
	s.active=true
	cue.emit("bite")

func drop_line(reason="主动放线"):
	if not fish or fish.stage=="broken": return
	var f=fish
	fish={}
	held=false
	if f.stage!="fight": return
	if f.enemy:
		f.enemy.hp=f.enemy.maxhp*.25
		f.enemy.state="swim"
		f.enemy.wait=1.2
		room.foes.append(f.enemy)
	elif f.id<48 and f.surface and f.tier>0:
		if s.retry:
			s.retry=false
			attach(f.id,f.p,f.b)
			return say("鲸契 · 再搏一次")
		spawn(FAMILY[f.id],f.p,1,false,f.id,54 if f.tier==2 else 24)
		reason+=" · 猎物反扑"
	cue.emit("snap")
	say(reason)

func reveal(f):
	f.surface=true
	cue.emit("splash")
	if f.tier==0 or f.id>=48: return
	var type=FAMILY[f.id]
	var round_id=room.get("hunts",0)
	room.hunts=round_id+1
	var count=2+int(s.sea>=2)+int(f.tier==2)+int(s.sea>=4 or round_id>0)-int(f.bonus in [0,2])
	count=clampi(count,2,5)
	var pattern=posmod(s.map.key+round_id+f.id,3)
	var escort=[[2,1,3],[0,2,4],[1,3,0],[1,5,2],[0,1,5],[2,4,1]][type]
	for i in count:
		var k=type if i==0 else escort[(pattern+i-1)%3]
		var heavy=f.tier==2 and i==count-1
		if i==4: k=(type+3)%6
		if heavy: k=[0,1,2,3][rhythm(f.id)-9]
		var side=(i%2==0)==(ship.x<320)
		var p=Vector2(572 if side else 68,[146,233,272,75,60][i])
		if obstacle(p): p.x=604 if side else 36
		spawn(k,p,1.1+.55*i,false,-1,(32 if heavy else 18)+2*s.sea+int(s.storm)*8)
	if not d.seen[f.id]: say("继续收线或 X 放线迎战 · 可闪避")
	if not d.get("surface",false):
		d.surface=true
		halt=1.2
	if f.bonus==3: puddle(f.p,true,50,5)
	if f.bonus==5: timers.calm=7

func land(f):
	fish={}
	held=false
	var id=f.id
	add_fx(ship,"gold")
	cue.emit("catch")
	if id>=55:
		if id==MOON:
			s.moon=true
			s.taken=true
			d.phen[3]=1
			say("月光离海 · 安全返港后可留在灯塔")
		else:
			room.env=true
			s.env_used=true
			s.env=env_id()
			s.charges=2
			d.phen[s.env]=1
			say(ENV[s.env]+"已夺取 · 3 使用")
	else:
		var first=not d.seen[id]
		size_record(id,f.cm)
		if id>=48:
			won=true
			s.won=true
			s.first=first
			d.trophy=id
			if s.storm and id<54: d.storms[s.sea]=1
			say("已收服 "+NAMES[id]+" · B 返港")
			cue.emit("victory")
		else:
			s.tide=mini(3,s.tide+1)
			var t=f.b%8 if f.b>=0 and f.tier==1 else -1
			if t>=0:
				var j=id%8-3
				d.recipes[s.sea*6+j*2+t-int(t>j)]=1
			if id==s.track and f.tier==2: s.hunt=true
			var a=item_for(id,t)
			if f.b>=0: a.bait_from=f.b
			if f.cm>=cm(id)*1.16:
				a.crown=true
				d.crowns[id]=1
			if d.best[id]==f.cm: d.captures[id]=[s.sea,s.map.key,d.rod,d.boat,f.b,s.weather,s.moon]
			if s.bag.size()>=s.cap: pending=a
			else:
				s.bag.append(a)
				s.slot=s.bag.size()-1
			say(("%s  %d cm · 潮能 +1 · "%[NAMES[id],f.cm])+(BAIT[t] if t>=0 else "")+trait_name(id))
			if f.b>=0:
				say(NAMES[f.b]+" −1  →  "+NAMES[id]+" +1 · "+(INHERIT[t] if t>=0 else "活饵诱捕"))
				ttl=4.0
	persist()

func tick_fish(dt):
	var f=fish
	if f.stage=="broken": return
	f.left-=dt
	if f.stage=="wait":
		if f.left<=0:
			f.stage="bite"
			f.left=(1.0 if tier(f.id)<2 else .72)*(1.5 if h.opt.assist else 1.0)
			cue.emit("bite")
		return
	if f.stage=="bite":
		if f.left<=0:
			fish={}
			say("错过咬口 · 再点水纹")
		return
	var seq=PATTERNS[f.pattern]
	if f.left<=0:
		f.step=(f.step+1)%seq.size()
		if f.id==53 and f.P>50: f.pattern=11; seq=PATTERNS[11]; f.step%=seq.size()
		f.left=seq[f.step][1]
		f.dir=f.dir.rotated(rng.randf_range(-1.25,1.25))
		if f.pattern==9 and f.step==0: f.dir=Vector2(-1 if f.p.x>320 else 1,0)
		f.side=0
		f.cross=false
	var k=seq[f.step][0]
	if f.pattern==10 and f.bonus!=4 and k==2 and f.P<65:
		var near_rock=rocks[0]
		for a in rocks:
			if a.distance_to(f.p)<near_rock.distance_to(f.p): near_rock=a
		f.dir=f.dir.lerp(ship.direction_to(near_rock),minf(1,dt*.58)).normalized()
	if f.pattern==12 and k==0 and brake and d.rod==3: k=3
	var toward=ship.direction_to(f.p)
	var advance=0 if dash>0 else vel.dot(toward)
	var rate=[32,-18,4,-10][k]
	if k==0 and anchor: rate*=.5
	if k==0 and not held and d.rod==2 and not f.trick:
		f.trick=true
		timers.trick=.9
		safe=.4
	f.T=clampf(f.T+dt*(rate+(22 if held else -26)-clampf(advance/10.5,-12,12)),0,100)
	f.hi=f.hi+dt if f.T>=100 else 0
	f.lo=f.lo+dt if f.T<=0 else 0
	var factor=1.5 if h.opt.assist else 1.0
	if f.hi>=(.35+(.2 if f.oil else 0.0))*factor:
		if s.cat:
			s.cat=false
			f.T=70
			say("阿灰托住了线！")
		else: return drop_line("拉断了 · 外冲松手")
	if f.lo>=.65*factor: return drop_line("松脱了 · 及时收线")
	if held and f.T>=18 and f.T<=82:
		f.P+=[0,40,18,32][k]*[1.25,.85,.32,.55][f.tier]*dt
	elif not held and not h.opt.assist: f.P=maxf(0,f.P-2*dt)
	f.side+=vel.dot(f.dir.orthogonal())*dt
	if abs(f.side)>=(24 if d.rod==4 else 36) and not f.cross:
		f.cross=true
		f.P+=8
		if d.rod==5: timers.mirror=5
		timers.erase("trick")
	f.p=f.p.move_toward(bounded(ship+f.dir*maxf(24,178-f.P*1.54)),dt*(195 if f.P>=95 else 82))
	if obstructed(ship,f.p) and f.P<98:
		f.wear+=dt
		if f.wear>.45 and 2 in s.tools:
			s.tools.erase(2)
			f.wear=-1
		if f.wear>.8: return drop_line("礁角割线 · 横移绕开")
	else: f.wear=maxf(0,f.wear-dt*2)
	if f.P>=45 and not f.surface: reveal(f)
	if f.P>=100 and ship.distance_to(f.p)<37: land(f)

func attack():
	if hook or lock>0 or fish: return
	hook={"p":ship,"u":aim,"t":0.0,"back":false,"hits":[],"line":[],"again":[],"proc":false,"from":ship,"paused":0.0}
	cue.emit("cast")
	if active_id()>=0 and selected_item().trait==2 and timers.has("graze"): inherited(2,ship)

func on_impact(p,e):
	var id=active_id()
	if id<0 or hook.proc or timers.has("proc"): return
	var t=selected_item().trait
	if t==0 and not hook.get("release",false): return
	if t==1 and hook.paused<.3: return
	if t==2 and not hook.get("release",false): return
	if t==2: p=ship; timers.erase("graze")
	hook.proc=true
	timers.proc=1.5
	var k=FAMILY[id]
	if k<0:
		if k==-2 and hook.paused>0: timers.shield=1
		if e and k==-1 and timers.has("graze"): strike(e,3)
		return
	add_fx(p,"gold")
	var targets=[]
	for x in room.foes:
		var cp=Geometry2D.get_closest_point_to_segment(x.p,ship,p) if t==0 else p
		if x.p.distance_to(cp)<(30 if t==0 else 55): targets.append(x)
	if k==0: timers.shield=1; source=1
	if k==1 and vel.dot(aim)>=0 and not targets.any(func(x):return ship.distance_to(x.p)<40): move_ship(aim*20)
	if k==2:
		for side in [-1,1]: bolt(p,aim.rotated(.65*side),2,180,90,true,3)
	if k==3:
		puddle(p,true,36,1.8)
		if t==0:
			for j in range(1,4): puddle(ship.lerp(p,j*.25),true,25,1.8)
	for x in targets:
		if k==1: strike(x,4)
		if k==4:
			fx.append({"p":x.p,"kind":"arc","start":ship,"life":.35})
			strike(x,5 if t>=0 or targets.size()>1 else 2)
		if k==5: shove(x,ship.direction_to(x.p)*22,5)

func inherited(t,p):
	if not hook or timers.has("proc") or hook.proc: return
	hook.release=true
	var origin=ship
	on_impact(p,null)
	var amount=[4,5,9][t]
	fx.append({"p":p,"start":origin,"kind":"inherit","n":t,"life":.38})
	timers["pulse"+str(t)]=.8
	if t==1: puddle(p,true,40,1.0)
	for e in room.foes.duplicate():
		var point=Geometry2D.get_closest_point_to_segment(e.p,origin,p) if t==0 else p
		if e.p.distance_to(point)<[27,40,60][t] and not obstructed(point,e.p): strike(e,amount)
	cue.emit("steal")

func tick_hook(dt):
	var l=hook
	l.t+=dt
	var dist=130 if d.rod==5 else 150
	if l.t<.07: return
	if l.t>=.22:
		l.paused+=dt
		if held and l.paused>=.3 and not l.back:
			if active_id()>=0 and selected_item().trait==1: inherited(1,l.p)
			else: on_impact(l.p,null)
			if not hook: return
	if not l.back:
		var p=ship+l.u*dist*minf(1,(l.t-.07)/.15)
		if obstacle(p) or (not held and l.t>=.20) or l.paused>=.45 or (held and l.paused>=.03 and (active_id()<0 or selected_item().trait!=1)):
			if active_id()>=0 and selected_item().trait==0:
				inherited(0,l.p)
				if not hook: return
			l.back=true
			l.from=l.p
			l.t=.07
		else: l.p=bounded(p)
	else:
		var r=minf(1,(l.t-.07)/(.30 if d.rod==3 else .18))
		l.p=l.from.lerp(ship,r)
		if d.rod==1: l.p+=l.u.orthogonal()*sin(r*PI)*32
		if d.rod==4 and not l.has("fork") and l.p.distance_to(ship)<65:
			l.fork=true
			for side in [-1,1]: bolt(l.p,-l.u.rotated(.35*side),2,220,85,true,3)
		if r>=1:
			if room.foes and room.foes[0].id==54 and trace:
				var boss=room.foes[0]
				if boss.lost<0: boss.mirror.append({"at":age+1.2,"u":l.u})
			hook={}
			lock=.1
			return
	for e in room.foes.duplicate():
		var radius=29 if e.king else 16
		if l.p.distance_to(e.p)<radius:
			if not e in l.hits:
				l.hits.append(e)
				strike(e,5 if d.rod==4 else 6)
				if not hook: return
				if timers.has("mirror"):
					timers.erase("mirror")
					strike(e,3)
				if not hook: return
				on_impact(l.p,e)
				if not hook: return
				if not e.king and e.hp>0:
					shove(e,e.p.direction_to(ship)*32)
					e.stun=.16
			elif l.back and e not in l.again and (d.rod==1 or active_id()>=0 and FAMILY[active_id()]==-3):
				l.again.append(e)
				strike(e,3 if d.rod==1 else 2)
		elif e not in l.hits and e not in l.line and e.p.distance_to(Geometry2D.get_closest_point_to_segment(e.p,ship,l.p))<radius*.68:
			l.line.append(e)
			strike(e,3)
		if not hook: return

func step(dt,input):
	if not alive or pending: return
	ttl-=dt
	if halt>0:
		halt-=dt
		if halt<=0: intro=-1
		return
	s.time+=dt
	age+=dt
	room.t+=dt
	for k in timers.keys():
		timers[k]-=dt
		if timers[k]<=0:
			timers.erase(k)
			if k=="echo": perform(buff_echo)
			if k=="trick" and fish and fish.stage=="fight": fish.P=maxf(0,fish.P-10)
	for a in fx.duplicate():
		a.life-=dt
		if a.life<=0: fx.erase(a)
	dash_cd-=dt
	dash-=dt
	lock-=dt
	safe-=dt
	slow-=dt
	damage-=dt
	s.light-=dt
	trace.append(ship)
	if trace.size()>120: trace.pop_front()
	drive(dt,input)
	if timers.has("lure"):
		for a in room.pools:
			if not a.done: a.p=a.p.move_toward(ship-aim*32,dt*50)
	if fish: tick_fish(dt)
	if held and room.foes and not fish: attack()
	if hook: tick_hook(dt)
	if not pending and halt<=0: enemies(dt)
	if alive and room.foes and s.time>=s.get("autosave",0):
		s.autosave=s.time+10
		persist()
