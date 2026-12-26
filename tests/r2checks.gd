extends SceneTree
const Port=preload("res://src/run_home.gd")
const Run=preload("res://src/expedition.gd")
var bad=[]
var checks=0
func check(b,name):
	checks+=1
	if not b and bad.size()<12:bad.append(name)
func _initialize():
	var path="user://exp%d.dat"%Time.get_ticks_usec()
	var h=Port.new(path)
	for i in 6:
		for key in 1000:
			var m=h.chart_for(i,key)
			var q=[12]
			var j=0
			while j<q.size():
				for k in m.links[q[j]]:
					if k not in q:q.append(k)
				j+=1
			check(q.size()==14 and m.links[m.nodes[9]].size()==1,"route")
	h.begin(125)
	var v=Run.new(h)
	var p=Vector2(390,162)
	v.primary(p)
	v.step(1.6,Vector2.ZERO)
	v.primary(p)
	for i in 170:v.step(1./60,Vector2.ZERO)
	check(v.s.bag.size()==1 and v.s.mounted.size()==1,"landing")
	v.s.bait_kind=v.s.bag[0].serial
	v.s.mounted.clear()
	v.enter(8,12)
	v.ship=Vector2(320,180)
	v.primary(p)
	v.step(1.6,Vector2.ZERO)
	v.primary(p)
	check(v.s.bag.is_empty() and v.s.bait==3 and v.fish.mods==[7],"bait")
	h=Port.new(path)
	v=Run.new(h)
	check(v.fish.mods==[7] and v.s.bag.is_empty(),"restore")
	v.force()
	v.force()
	v.fish.P=60
	v.step(.02,Vector2.ZERO)
	v.drop_line()
	var e=v.room.foes.back()
	check(e.id==22 and e.mods==[7],"release")
	v.ship=e.p+Vector2(35,0)
	e.state="rest"
	v.halt=0
	v.take_shadow(e.p)
	for i in 90:
		if not v.pull or v.pull.ready>0:break
		v.tick_pull(.01667,Vector2.RIGHT)
	v.release()
	check(v.s.traits.has(7) and e.lost==e.kind and v.s.tide==0,"steal")
	v.enter(13)
	v.ship=Vector2(320,180)
	v.s.bait_kind=-2
	v.primary(p)
	check(v.s.hp==7 and v.fish.meta.mods==[8],"blood")
	v.drop_line()
	v.s.bait=0
	v.s.bait_kind=-3
	v.primary(p)
	check(v.room.foes.size()==2,"empty")
	for a in v.room.foes.duplicate():v.strike(a,100)
	v.step(.01667,Vector2.ZERO)
	for i in 12:v.step(.01667,Vector2.ZERO)
	check(v.s.earn==1 and v.s.tide==1,"empty reward")
	h.finish(true)
	h.begin(134)
	check(h.s.traits.is_empty() and h.d.seen[0]==1 and h.s.bag.is_empty(),"reset")
	h.d.end=true
	h.d.storms=[1,1,1,0,0,0]
	v=Run.new(h)
	v.enter(h.s.map.nodes[13])
	v.primary(p)
	var twin=v.room.foes[0]
	check(twin.id==54,"twin")
	v.strike(twin,999)
	v.primary(p)
	v.land(v.fish)
	check(v.s.menu=="loot" and not v.s.won and h.d.seen[54]==1,"twin captured")
	v.s.menu=""
	var a=v.s.bag[0]
	a.hp=1
	a.cd=0
	a.p=v.ship
	var enemy=v.spawn(0,v.ship,1)
	v.tick_chain(.02)
	check(enemy.hp<18 and not v.s.mounted and not v.s.bag,"consume")
	print("R2 ",checks," failures ",bad)
	quit(0 if bad.is_empty() else 1)
