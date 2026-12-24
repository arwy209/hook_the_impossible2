extends SceneTree
const H=preload("res://src/harbor.gd")
const V=preload("res://src/voyage.gd")
var bad=[]
var checks=0
func check(cond,k):
	checks+=1
	if not cond: bad.append(k)
func _initialize():
	for i in 6:
		var h=H.new()
		h.d.days=1
		h.d.open[i]=true
		h.sail(i)
		var v=V.new(h)
		v.s.map.event=i
		v.enter(v.s.map.nodes[7])
		v.s.tools=[0]
		v.s.bag=[v.item_for(0),v.item_for(1)]
		h.d.coins=12
		v.interact(0)
		if i!=3: check(v.room.used,"event"+str(i))
		v.enter(v.s.map.nodes[6])
		v.interact(1)
		check(v.s.bait==15,"supply")
		v.interact(1)
		check(v.s.bait==15,"double")
		h.finish()
		h.sail(i)
		v=V.new(h)
		v.enter(v.s.map.nodes[6])
		check(v.room.used,"refresh")
	for i in 17:
		var h=H.new()
		h.d.coins=90
		h.d.powers[1]=1
		h.d.seen.fill(1)
		var a=H.CRAFT[i]
		h.d.goods[a[1]]=1
		h.craft(i)
		check(h.d.goods[a[1]]==0 and h.d.coins==90-a[2],"shop")
	for k in 6:
		var h=H.new("user://battle%d_%d.dat"%[Time.get_ticks_usec(),k])
		h.sail(0)
		var v=V.new(h)
		v.spawn(k,Vector2(385,150))
		v.held=true
		for i in 24: v.step(.016,Vector2.ZERO)
		v.persist()
		var h2=H.new(h.file)
		var w=V.new(h2)
		check(w.room.foes.size()==1 and w.room.foes[0].hp==v.room.foes[0].hp,"save")
		for i in 100: w.step(.016,Vector2.ZERO)
	for moon in [false,true]:
		var h=H.new()
		h.d.moon=moon
		h.d.open[3]=true
		h.sail(3)
		var v=V.new(h)
		v.enter(v.s.map.nodes[3])
		v.interact(0)
		for n in 600:
			if not v.room.guiding: break
			v.step(1./60,v.ship.direction_to(v.guide_point()))
		v.interact(0)
		check(h.d.marks[3],"star")
		h.finish()
		check(h.d.moon==moon,"world")
	print("STATE ",checks," failures ",bad)
	quit(0 if not bad else 1)
