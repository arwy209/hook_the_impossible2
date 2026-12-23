extends SceneTree

const Harbor=preload("res://src/harbor.gd")
const Trip=preload("res://src/voyage.gd")
var errors=0
var checks=0
var h=Harbor.new()
var dt=1.0/60
func check(ok,why):
	checks+=1
	if not ok:
		errors+=1
		if errors<18: print("FAIL ",why)

func haul(v,style=0,break_off=false):
	for i in 1200:
		if not v.fish: break
		if break_off and v.fish.surface:
			v.release(true)
			break
		if style==1: v.hold=true
		elif style==2: v.hold=false
		elif i%10==0: v.hold=not v.fish.out
		v.tick(dt,Vector2.ZERO)

func fight(v):
	for i in 1800:
		if not v.foes or not v.hp: break
		var d=Vector2.from_angle(i*.028)
		v.aim=v.foes[0].pos
		v.hold=true
		if v.foes[0].state=="attack": v.dash(d)
		v.tick(dt,d)
	check(v.quiet() and v.hp>0,"fight clear")
	v.hold=false

func _initialize():
	call_deferred("run")

func run():
	h.path="user://qa_%d.cfg"%Time.get_ticks_usec()
	check(not h.depart(1) and h.d.coins==0 and h.d.days==0,"lock")
	check(h.depart(0),"free start")
	var v=Trip.new(h,88)
	for i in 5:
		if v.pools[i].id<2:
			v.cast(i)
			haul(v)
			check(not v.foes and v.cargo.size()>0,"quiet")
	check(v.cargo.size()==4,"full hold")
	v.limit=4
	v.cast(v.nearest(v.ship))
	check(not v.fish and v.bait==8,"capacity")
	h.return_to_port(v.cargo,0,false)
	check(h.d.open[1] and not h.depart(1),"unlock without fare")
	for i in 2:
		for j in 2: h.sell(i)
	check(h.d.coins==16,"sales")
	h.craft(0)
	check(h.d.open[2] and h.d.coins==4 and not h.depart(2),"workshop")
	h.depart(0)
	v=Trip.new(h,89)
	for i in 5:
		if v.pools[i].id==2:
			v.cast(i)
			haul(v,0,true)
			check(v.foes.size()==2 and not v.cargo,"release into attack")
			for k in 360:
				v.tick(dt,Vector2.ZERO)
				if v.foes[0].state=="rest":
					v.right_click(v.foes[0].pos)
					break
			check(v.power==0 and v.tide==0 and v.foes[0].spent,"take")
			v.use_power()
			check(v.charges==1 and v.guard>0,"skill")
			fight(v)
	for i in 5:
		if not v.pools[i].done:
			v.cast(i)
			haul(v)
	h.return_to_port(v.cargo,v.coins,false)
	check(h.d.blueprint,"blueprint")
	for j in 2:
		for i in 2: h.sell(j)
	var money=h.d.coins
	check(h.depart(1) and h.d.coins==money-5,"fare")
	v=Trip.new(h,77)
	v.cast(0)
	haul(v)
	fight(v)
	h.return_to_port(v.cargo,v.coins,true)
	check(h.d.wreck.size()==1 and h.d.place==1,"wreck")
	check(h.depart(1) and h.d.coins==money-10,"fare repeated")
	v=Trip.new(h,99)
	v.salvage()
	check(not v.cargo,"too far")
	v.ship=v.BOX
	v.salvage()
	v.salvage()
	check(v.cargo.size()==1 and h.d.place==-1,"salvage exactly once")
	h.return_to_port(v.cargo,0,false)
	for i in 2:
		h.depart(0)
		v=Trip.new(h,55+i)
		for j in 5:
			if v.pools[j].id<2:
				v.cast(j)
				haul(v)
		h.return_to_port(v.cargo,0,false)
		for j in 2:
			for k in 2: h.sell(j)
	check(h.depart(2),"storm")
	v=Trip.new(h,6)
	for j in 5:
		if v.pools[j].id==3:
			v.cast(j)
			haul(v)
			fight(v)
			break
	v.right_click(v.MOON)
	haul(v)
	check(h.d.moon and h.d.open[3],"moon unlock")
	h.return_to_port(v.cargo,v.coins,false)
	check(h.depart(3),"abyss fare")
	v=Trip.new(h,7)
	check(v.pools.size()==6,"hidden")
	v.cast(5)
	haul(v)
	h.return_to_port(v.cargo,0,false)
	h.craft(5)
	var stored=Harbor.new()
	stored.path=h.path
	stored.restore()
	check(stored.d.mirror and not stored.d.moon and stored.d.goods[6]==0 and stored.d.open[3],"persist ritual")
	h.d.goods.fill(6)
	h.d.coins=70
	for i in 3:
		for j in 3: h.invite(i)
		check(h.d.bond[i]==3 and h.contract.is_empty(),"bond gate")
	for i in 3: h.invite(i)
	check(h.contract.size()==2,"crew")
	h.craft(2)
	h.pack=[0]
	h.depart(0)
	v=Trip.new(h,8)
	check(h.d.tools[0]==0 and v.bait==15,"tools cats")
	v.cast(0)
	haul(v)
	var expected=7 if v.cargo[0]==1 else 0
	v.use_fish()
	check(v.fish.id==expected and not v.cargo,"big bait")
	haul(v)
	if not v.foes: v.spawn(2,Vector2(120,100),1)
	v.use_fish()
	check(not v.cargo and not v.fish,"fish weapon")
	h=Harbor.new()
	h.path=stored.path
	var counts=[0,0,0]
	for i in 7:
		for mode in 3:
			v=Trip.new(h,10+i)
			v.begin(i,Vector2(400,140))
			haul(v,mode)
			if v.cargo: counts[mode]+=1
	check(counts[0]==7 and counts[1]==0 and counts[2]==0,"fishing input")
	for seed_id in 100:
		for area in 6:
			h.visit=area
			v=Trip.new(h,seed_id)
			for p in v.rocks:
				check(p.distance_to(v.ship)>30,"spawn")
				for s in v.pools: check(p.distance_to(s.pos)>29,"shoal")
	print("haul delayed / hold / idle ",counts)
	print("checks ",checks," failures ",errors)
	quit(1 if errors else 0)
