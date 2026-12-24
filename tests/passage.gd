extends SceneTree
const H=preload("res://src/harbor.gd")
const V=preload("res://src/voyage.gd")
const A=preload("res://src/atlas.gd")
func _initialize():
	var h=H.new()
	h.sail(0)
	var v=V.new(h)
	var bad=[]
	for role in 10:
		for variant in 6:
			v.enter(v.s.map.nodes[role])
			v.rocks=A.terrain(role,variant)
			var start=Vector2(320,180)
			var q=[start]
			var known={start:true}
			var i=0
			while i<q.size():
				var p=q[i]
				i+=1
				for d in [Vector2.RIGHT,Vector2.LEFT,Vector2.UP,Vector2.DOWN]:
					var n=p+d*8
					if known.has(n) or v.bounded(n)!=n or v.obstacle(n): continue
					known[n]=true
					q.append(n)
			var targets=[Vector2(24,180),Vector2(616,180),Vector2(320,36),Vector2(320,324)]
			for pool in v.room.pools: targets.append(pool.p)
			if role==3:
				v.s.sea=3
				for moon in [false,true]:
					v.s.moon=moon
					targets.append(v.marker())
					for j in 3:
						v.room.guide_step=j
						targets.append(v.guide_point())
				v.s.sea=0
			for p in targets:
				if not known.has(start+((p-start)/8).round()*8): bad.append([role,variant,p])
	print("60 terrain cases, inaccessible targets ",bad)
	quit(0 if bad.is_empty() else 1)