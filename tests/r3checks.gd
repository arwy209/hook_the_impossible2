extends SceneTree
const Port=preload("res://src/run_home.gd")
const Run=preload("res://src/expedition.gd")
var checks=0
var bad=[]
func expect(value,tag):
	checks+=1
	if not value and bad.size()<8:bad.append(tag)
func _initialize():
	var h=Port.new()
	h.begin(125)
	var v=Run.new(h)
	var s=h.s
	var a=v.new_fish(4,{"mods":[1,1,7,7],"cm":12,"wounds":0})
	expect(a.mods==[7],"dedup")
	s.bag.append(a)
	var meta=v.commit(a,false,4)
	expect(meta.fusion and meta.mods==[7] and not s.bag,"fusion")
	meta.merge({"cm":18,"wounds":0})
	var grown=v.new_fish(4,meta)
	expect(grown.hp==11 and grown.mods==[7],"growth")
	var e=v.spawn(1,v.ship+Vector2.RIGHT*40)
	v.enhance(e,meta)
	expect(e.hp==26,"fed foe")
	v.give_trait(1)
	v.give_trait(7)
	e.state="rest"
	v.take_shadow(e.p)
	expect(not v.pull and s.tide==1,"dup steal")
	v.bolt(v.ship,Vector2.RIGHT,2,100,100)
	v.bolt(v.ship,Vector2.RIGHT,2,100,100,true)
	v.pulse()
	expect(s.tide==0 and v.effects.size()==1 and v.effects[0].good,"breakwater")
	v.pulse()
	expect(s.tide==0,"no overdraft")
	s.bag.append(grown)
	v.mount(grown)
	e.p=v.ship+Vector2.RIGHT*40
	grown.p=e.p
	grown.cd=0
	v.tick_chain(.02)
	expect(grown.hp==10 and e.hp<=14,"chain")
	v.room.foes.clear()
	for k in 6:
		var b=v.spawn(v.KING[k],Vector2(200,150),1.,true,k+48)
		b.rage=true
		for turn in 6:
			v.start_tell(b)
			expect(b.wait>=.6,"windup")
			v.launch(b)
			b.lost=b.kind
			v.start_tell(b)
			expect(b.attack!=b.lost,"stolen")
			b.lost=-1
		v.room.foes.clear()
	for seed_id in 200:
		s.offered=[]
		s.gear=[0,5,11]
		s.store=h.pool(seed_id,3,"shop")
		var next=h.pool(seed_id+1,3,"reroll")
		expect(next.size()==3 and not next.any(func(i):return i in s.store or i in s.gear),"roll")
		var choices=h.pool(seed_id+2,3,"boss")
		expect(choices.size()==3 and not choices.any(func(i):return i in s.store or i in s.gear or choices.count(i)>1),"boss pool")
	var file="user://reef%d.dat"%Time.get_ticks_usec()
	h=Port.new(file)
	h.begin(87)
	v=Run.new(h)
	v.size_record(0,20)
	h.finish(true)
	h=Port.new(file)
	expect(h.d.arrivals==[0] and h.d.best[0]==20 and not h.s,"museum")
	var game=load("res://port.tscn").instantiate()
	var copy=file+"r3"
	game.import_slot(file,copy)
	var migrated=Port.new(copy)
	expect(migrated.d.seen[0]==1 and migrated.d.best[0]==20,"import")
	migrated.begin(12)
	game.home=migrated
	game.v=Run.new(migrated)
	game.page="trade"
	game.v.s.earn=2
	var old=game.v.s.store.duplicate()
	game.run_action("roll")
	expect(game.v.s.earn==0 and not game.v.s.store.any(func(i):return i in old),"shop charge")
	game.run_action("buy0")
	expect(game.v.s.earn==0 and game.v.s.gear.size()==1,"no debt")
	game.v.s.earn=14
	var cost=migrated.price_for(game.v.s.store[0])
	game.run_action("buy0")
	game.run_action("buy0")
	expect(game.v.s.earn==14-cost and game.v.s.gear.size()==2,"buy once")
	migrated.finish(true)
	expect(Port.new(file).d.days==1 and Port.new(copy).d.days==2,"isolation")
	game.sound.sea_slot.free()
	game.sound.music_slot.free()
	game.sound.free()
	game.free()
	print("R3 checks ",checks," failures ",bad)
	quit(0 if bad.is_empty() else 1)
