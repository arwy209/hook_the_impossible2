extends SceneTree
const Harbor=preload("res://src/run_home.gd")
const V=preload("res://src/expedition.gd")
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
		var dir=v.ship.direction_to(Vector2(320,180)) if v.ship.distance_to(Vector2(320,180))>40 else Vector2.ZERO
		if abs(v.ship.x-320)>85 and (v.ship.y<131 or v.ship.y>230):dir=Vector2(0,-sign(v.ship.y-180)) if abs(v.ship.x-320)>165 else Vector2(-sign(v.ship.x-320),0)
		if abs(v.ship.x-320)>165 and abs(v.ship.x-320)<202 and abs(v.ship.y-180)>79:dir=Vector2(sign(v.ship.x-320),0)
		v.step(dt,dir)
		if not v.alive: break

func _initialize():
	h.begin(125)
	for i in ([0,2,4,5] if "alt" in OS.get_cmdline_user_args() else [0,1,3,5]):
		if i:h.advance(i)
		if "bare" in OS.get_cmdline_user_args():
			h.s.gear=[]
			h.s.bag=[]
			h.s.mounted=[]
			h.d.rod=0
		var v=V.new(h)
		go(v,9)
		v.primary(Vector2(390,162))
		for j in 10800:
			if v.fish:
				reel(v)
				if v.s.won:break
			if not v.alive or not v.room.foes: break
			var e=v.room.foes[0]
			v.aim=v.ship.direction_to(e.p)
			v.held=true
			if e.state=="tell" and e.wait<.14 and v.dash_cd<=0:v.evade(v.aim.orthogonal())
			var dir=v.aim if v.ship.distance_to(e.p)>90 else Vector2.ZERO
			if e.state=="swing":dir=v.aim.orthogonal()
			if v.obstructed(v.ship,e.p):dir=v.aim.rotated(.95)
			v.step(dt,dir)
		print(i," won ",v.s.won," hp ",v.s.hp)
		if not v.s.won:
			print(v.ship,v.msg,v.fish, v.room.foes, v.s.menu)
			return quit(1)
		if "bare" not in OS.get_cmdline_user_args() and v.s.offer:h.give(v.s.offer[0])
	h.finish()
	print("END ",h.d.wins)
	quit()
