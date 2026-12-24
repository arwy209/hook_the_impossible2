extends SceneTree
const H=preload("res://src/harbor.gd")
const V=preload("res://src/voyage.gd")
func _initialize():
	var bad=[]
	for t in 3:
		var h=H.new()
		h.sail(0)
		var v=V.new(h)
		v.s.bag.append(v.item_for(3 if t!=0 else 4,t))
		var target=v.spawn(0,v.ship+[Vector2(70,20),Vector2(150,33),Vector2(0,39)][t],4)
		target.stun=1
		v.aim=Vector2.RIGHT
		if t==2:
			v.dash=.13
			v.hurt(1)
		v.held=true
		v.attack()
		for i in 35: v.step(1./60,Vector2.ZERO)
		print("trait ",t," damage ",18-target.hp)
		if target.hp>=18 or not v.timers.has("pulse"+str(t)): bad.append(t)
	print("TRAITS ",bad)
	quit(1 if bad else 0)