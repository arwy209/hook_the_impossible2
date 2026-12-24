extends SceneTree
const Harbor=preload("res://src/harbor.gd")
const V=preload("res://src/voyage.gd")
var h=Harbor.new()
var dt=1./60
var wins=0

func go(v,k):
	var dest=v.s.map.nodes[k]
	var start=v.s.node
	var q=[start]
	var prev={start:-1}
	var n=0
	while n<q.size():
		var i=q[n]
		for j in v.s.map.links[i]:
			if not j in prev:
				prev[j]=i
				q.append(j)
		n+=1
	var route=[]
	while dest!=start:
		route.push_front(dest)
		dest=prev[dest]
	for j in route:
		v.enter(j,v.s.node)
		for t in 170:
			var dir=v.ship.direction_to(Vector2(320,180))
			v.step(dt,dir if v.ship.distance_to(Vector2(320,180))>10 else Vector2.ZERO)
			if v.ship.distance_to(Vector2(320,180))<15 and v.safe<=0: break

func reel(v):
	for j in 2900:
		if not v.fish: break
		var f=v.fish
		if f.stage=="bite": v.primary(f.p)
		elif f.stage=="fight":
			var state=Harbor.PATTERNS[f.pattern][f.step][0]
			v.held=state!=0 and f.T<77
		elif f.stage=="broken": v.primary(f.p)
		v.step(dt,Vector2.ZERO)
		if not v.alive: break

func run_sea(i,storm,shadow=false):
	h.d.tempest=storm
	if not h.sail(i): return false
	var v=V.new(h)
	if h.d.days==0:
		v.primary(Vector2(390,162))
		reel(v)
		go(v,2)
		v.primary(Vector2(246,148))
		reel(v)
		if not h.d.open[1]: return false
	if not shadow:
		go(v,3)
		v.interact(0)
		if i==3 and not h.d.marks[3]:
			for step in 480:
				if not v.room.get("guiding",false): break
				v.step(dt,v.ship.direction_to(v.guide_point()))
			v.interact(0)
		go(v,9)
	var id=54 if shadow else i+48
	var before=h.d.seen[id]
	v.primary(Vector2(390,162))
	if not v.room.foes: return false
	for j in 10800:
		if v.fish:
			reel(v)
			if h.d.seen[id]>before: break
		if not v.alive or not v.room.foes: break
		var e=v.room.foes[0]
		v.aim=v.ship.direction_to(e.p)
		v.held=true
		if e.state=="rest" and e.lost<0 and v.s.tide: v.steal(e)
		if v.s.uses and e.state=="tell": v.use_power()
		if e.state=="tell" and e.wait<.14 and v.dash_cd<=0: v.evade(v.aim.orthogonal())
		var dist=v.ship.distance_to(e.p)
		var dir=v.aim if dist>95 else (Vector2.ZERO if dist<12 else -v.aim*.35)
		if e.state=="swing": dir=v.aim.orthogonal()
		if v.obstructed(v.ship,e.p): dir=v.aim.rotated(.95)
		v.step(dt,dir)
	if not v.alive or h.d.seen[id]==before:
		print("failed hunt ",i," ",storm," ",v.msg," ",v.s.hp," ",v.ship," ",v.room.foes.slice(0,1))
		return false
	print("hunt ",id," storm ",storm," time ",snapped(v.s.time,.1)," hp ",v.s.hp)
	h.finish()
	wins+=1
	return true

func _initialize():
	for i in 6:
		if not run_sea(i,false): break
	if wins==6:
		for i in 3:
			if not run_sea(i,true): break
	if wins==9: run_sea(0,false,true)
	print("CAMPAIGN ",wins,"/10  end ",h.d.end)
	quit(0 if wins==10 else 1)
