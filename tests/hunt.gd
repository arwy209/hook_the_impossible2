extends SceneTree
const H=preload("res://src/harbor.gd")
const V=preload("res://src/voyage.gd")
var count=0
var bad=[]
func check(ok,k):
	count+=1
	if not ok: bad.append(k)

func run():
	for i in 48:
		var h=H.new()
		h.d.days=1
		var sea=int(i/8)
		h.d.open[sea]=true
		h.d.track=i
		h.sail(sea)
		var v=V.new(h)
		v.enter(v.s.map.nodes[v.s.map.fish.find(i)])
		v.attach(i,Vector2(390,160))
		for j in 2900:
			if not v.fish: break
			var f=v.fish
			v.held=H.PATTERNS[f.pattern][f.step][0]!=0 and f.T<77
			if v.dash_cd<=0 and v.room.foes.any(func(e): return e.state=="tell" and e.wait<.14):
				v.evade(Vector2.UP if v.ship.y>=180 else Vector2.DOWN)
			v.step(1./60,Vector2.ZERO)
			if not v.alive: break
		check(h.d.seen[i]>0,"catch "+str(i)+" "+v.msg)
		if H.tier(i)==1:
			for j in 3:
				var b=sea*8+j
				check(H.accepts(i,b)==(j!=i%8-3),"diet")
				if H.accepts(i,b):
					v.room.foes.clear()
					v.attach(i,Vector2(390,160),b)
					v.land(v.fish)
					check(v.selected_item().trait==j,"trait")
					v.use_fish()
					check(v.aiming_bait,"bait")
					v.aiming_bait=false
			v.attach(i,Vector2(390,160))
			v.reveal(v.fish)
			v.drop_line()
			check(v.room.foes.any(func(e):return e.id==i),"release")
	for k in 6:
		var h=H.new()
		h.sail(0)
		var v=V.new(h)
		var e=v.spawn(k,Vector2(370,180))
		e.state="rest"
		v.steal(e)
		check(e.lost==k and v.s.tide==0 and v.s.uses==2,"steal")
		v.use_power()
		check(v.s.uses==1,"uses")
		for i in 300: v.step(1./60,Vector2.ZERO)
		v.s.hp=8
		v.damage=0
		v.safe=0
		v.hurt(1)
		v.hurt(2)
		check(v.s.hp==7,"invulnerability")
	print("HUNT ",count," failed ",bad)
	quit(0 if bad.is_empty() else 1)
func _initialize(): run()
