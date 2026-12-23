extends RefCounted

# Enemy intent is frozen before the damaging frame. The view reads the same points.
static func fan(v,e,count,spread,damage):
	var base=e.dir.angle()
	for k in count:
		var a=base+(k-(count-1)*.5)*spread
		v.spines.append({"pos":e.pos,"v":Vector2.from_angle(a)*(147+9*v.h.visit),"life":3.5,"power":damage})

static func tick(v,e,dt):
	e.time-=dt
	e.glow=maxf(0,e.glow-dt)
	e.slow=maxf(0,e.slow-dt)
	var rank=5 if v.shadow else v.h.visit
	if e.king and e.hp*2<=e.max and not e.rage:
		e.rage=true
		v.cue.emit("rage")
		v.say("怒潮 · 加快出招，留意第二波")
	match e.state:
		"seek":
			var aim=e.pos.direction_to(v.ship)
			var speed=(76+rank*9)*(.4 if e.slow>0 else 1.0)
			if e.pos.distance_to(v.ship)>95: e.pos+=aim*dt*speed
			else: e.pos=v.within(e.pos+aim.rotated(PI/2)*dt*46)
			var m=e.id
			if e.king:
				var seq=[7,6,3,4] if v.shadow else v.h.PATTERNS[rank]
				m=seq[e.index%seq.size()]
				if e.rage and e.index%2==1: m=[6,4,3,7,6,5][rank]
			if m==e.stripped: m=0
			if e.time<=0 and (e.pos.distance_to(v.ship)<215 or m in [3,6,7]):
				e.index+=1
				e.move=m
				e.target=v.ship
				e.dir=e.pos.direction_to(v.ship)
				if not e.dir: e.dir=Vector2.RIGHT
				e.state="tell"
				e.wind=(.78 if e.rage else 1.03)+(.2 if m==3 else 0.0)
				e.time=e.wind
				e.hit=false
				e.zones=[v.ship]
				if m==3 and e.king:
					for x in [-1,1]:
						e.zones.append(v.within(v.ship+Vector2(82*x,35*x)))
					if e.rage: e.zones.append(v.within(v.ship+Vector2(0,-68)))
				v.cue.emit("danger")
		"tell":
			if e.move==5 and e.king:
				v.drift(e.pos,dt*(110 if e.rage else 82))
			if e.time<=0:
				e.state="attack"
				e.time=[.64,0,.74,.23,1.3,1.3,.38,1.05][e.move]
				if e.move==6: fan(v,e,11 if e.king else 5,.23,2 if e.king else 1)
				v.cue.emit("out")
		"attack":
			var m=e.move
			if m==3:
				for p in e.zones:
					if v.ship.distance_to(p)<35: v.hurt(e,m)
			elif m==4 or m==5:
				var r=(1.3-e.time)*204
				var dist=v.ship.distance_to(e.pos)
				if absf(dist-r)<10 or (e.rage and r>82 and absf(dist-r+82)<10): v.hurt(e,m)
			elif m!=6:
				var next=v.within(e.pos+e.dir*(160 if m==0 else (410 if m==7 else 313))*dt)
				var stopped=false
				for rock in v.rocks:
					if rock.distance_to(next)<26:
						e.time=0
						stopped=true
						e.crash=true
						v.bursts.append([e.pos,.24])
						break
				if not stopped:
					var prev=e.pos
					e.pos=next
					if Geometry2D.get_closest_point_to_segment(v.ship,prev,next).distance_to(v.ship)<(27 if e.king else 19):
						v.hurt(e,m)
			if e.time<=0:
				if e.rage and m==6: fan(v,e,8,.27,2)
				e.state="rest"
				e.time=2.25 if e.crash else (1.08 if e.rage else 1.52)
				if not e.spent: v.cue.emit("open")
		_:
			if e.time<=0:
				e.state="seek"
				e.time=.24 if e.rage else .46
				e.crash=false

static func fly(v,dt):
	for b in v.spines.duplicate():
		if b.get("warning",0)>0:
			b.warning-=dt
			continue
		b.life-=dt
		b.pos+=b.v*dt
		var blocked=false
		for p in v.rocks:
			if b.pos.distance_to(p)<19: blocked=true
		if blocked or b.life<0 or b.pos!=v.within(b.pos):
			v.spines.erase(b)
		elif b.pos.distance_to(v.ship)<13:
			v.spines.erase(b)
			v.hurt({"hit":false,"king":b.power==2,"rage":false},6)
