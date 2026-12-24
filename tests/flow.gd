extends SceneTree
const H=preload("res://src/harbor.gd")
const V=preload("res://src/voyage.gd")
const A=preload("res://src/atlas.gd")
var checks=0
var bad=false
func ok(cond,why):
	checks+=1
	if not cond:
		printerr("FAIL ",why)
		bad=true

func _initialize():
	run()
	print("FLOW checks ",checks," pass=",not bad)
	quit(1 if bad else 0)

func run():
	var a=A.new()
	var m=a.chart(2,17)
	print(m)
	ok(m.nodes==[12,8,13,6,9,5,1,2,0,3],"map17")
	for sea in 6:
		for key in range(1,151):
			var map=a.chart(sea,key,sea*8+5)
			var walked=[12]
			var count=0
			var n=0
			while n<walked.size():
				for j in map.links[walked[n]]:
					count+=1
					if j not in walked: walked.append(j)
				n+=1
			ok(walked.size()==10 and count>=20 and map.links[map.nodes[9]].size()==1,"chart")
			ok(sea*8+5 in map.fish and map.fish[4]!=map.fish[5],"track")
			for k in [4,5]: ok(H.accepts(map.fish[k],map.fish[1]) or H.accepts(map.fish[k],map.fish[2]),"bait")
	var file="user://verify%d.dat"%Time.get_ticks_usec()
	var h=H.new(file)
	ok(h.sail(0),"start")
	var v=V.new(h)
	v.primary(Vector2(390,162))
	for i in 200:
		v.step(1./60,Vector2.ZERO)
		if v.fish and v.fish.stage=="bite": break
	ok(v.fish.stage=="bite","bite")
	v.primary(Vector2(390,162))
	v.persist()
	var r=H.new(file)
	var resume=V.new(r)
	ok(resume.fish.stage=="fight" and resume.s.bait==11,"resume")
	v.held=true
	for i in 180: v.step(1./60,Vector2.ZERO)
	ok(h.d.seen[0]==1 and h.s.bag.size()==1,"land")
	v.enter(8,12)
	ok(v.room.pools.size()==5 and v.room.pools.slice(0,4).all(func(a):return H.tier(a.id)==0) and H.accepts(v.room.pools[4].id,v.room.pools[0].id) and v.s.rooms[12].pools[0].done,"travel")
	v.s.hp=1
	v.safe=0
	v.hurt(0)
	ok(h.d.wreck and not h.s and not h.d.goods[0],"wreck")
	ok(h.sail(0,true),"rescue")
	v=V.new(h)
	v.enter(8)
	v.interact(0)
	ok(h.s.bag.size()==1 and v.active_id()==-1,"salvage")
	h.finish()
	ok(h.d.goods[0]==1,"cargo")
	h.d.goods[0]=4
	for j in 4: h.reserve(0)
	ok(h.d.crew==[0],"bond")
	h.sail(0)
	ok(h.d.goods[0]==0,"food")
	h.finish()
	ok(not h.sail(0),"food guard")
	h.d.crew=[]
	h.d.goods[3]=1
	h.d.coins=12
	h.craft(2)
	ok(h.d.rod==3 and h.d.coins==6 and h.d.goods[3]==0,"craft")
	h.d.open[3]=true
	h.sail(3)
	v=V.new(h)
	v.enter(v.s.map.nodes[3])
	v.s.tide=2
	v.take_shadow(v.marker())
	ok(v.fish.id==55,"moon")
	v.land(v.fish)
	h.finish()
	ok(h.d.moon,"keep moon")
