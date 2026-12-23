extends SceneTree
const Home=preload("res://src/harbor.gd")
const Trip=preload("res://src/voyage.gd")
var fails=0
var checks=0
var path="user://trial_%d.cfg"%Time.get_ticks_usec()
const DT=1.0/60

func _initialize():
	call_deferred("run")

func check(ok,msg):
	checks+=1
	if not ok:
		print("FAIL ",msg)
		fails+=1

func fresh():
	var h=Home.new()
	h.path=path
	return h

func play(v,mode,seconds=100):
	var worst=v.hp
	for i in range(seconds*60):
		if v.hp==0 or v.quiet(): break
		var d=Vector2.ZERO if mode==0 else Vector2.from_angle(i*DT*1.76)
		if v.fish:
			if i%10==0: v.hold=not v.fish.out
		elif v.foes:
			var e=v.foes[0]
			v.aim=e.pos
			v.hold=true
			if mode>=1 and e.state=="tell" and e.time<.14: v.dash(d)
			if mode>=2:
				if e.state=="rest" and not e.spent and v.tide>0: v.right_click(e.pos)
				if e.state=="tell" and v.charges>0 and e.time<.45: v.use_power()
		v.tick(DT,d)
		worst=mini(worst,v.hp)
	v.hold=false
	return [v.hp,v.elapsed,worst]

func run():
	var h=fresh()
	var old=ConfigFile.new()
	old.set_value("port","cats",[false,true,false])
	old.set_value("port","crew",[1])
	old.set_value("port","seen",[20,21,0,0,0,0,0])
	old.set_value("port","goods",[3,4,5,0,0,0,0])
	old.set_value("port","tools",[3,1,2])
	old.set_value("port","open",[true,true,false,false])
	old.save(path)
	h.restore()
	check(h.d.bond==[0,3,0] and not h.d.crew and h.d.seen.size()==32 and h.d.goods[2]==5,"v1 migration")
	h.invite(1)
	check(not h.depart(5) and h.d.goods[1]==4,"no charge on failure")
	h.depart(0)
	check(h.d.goods[1]==3 and h.d.crew==[1],"cat fare")
	h.return_to_port([],0,true)
	h.depart(0)
	check(not h.d.crew and h.d.goods[1]==3,"one trip")
	var v=Trip.new(h,211)
	v.challenge()
	check(not v.boss,"boss locked")
	for i in 16:
		if v.cargo.size()>=4: v.provision()
		v.cast(v.nearest(v.ship))
		check(not v.fish.is_empty(),"cast %d"%i)
		play(v,2)
		if v.hp==0: break
	check(v.casts==16 and v.round_no>=4,"renewal")
	print("renewed ",v.casts," hp ",v.hp)
	h=fresh()
	for i in 25:
		v=Trip.new(h,11+i)
		v.begin(i,Vector2(380,145))
		play(v,2)
		check(h.d.seen[i]>0,"record "+str(i))
		v=Trip.new(h,i)
		v.cargo=[i]
		v.spawn(2,Vector2(360,200),1)
		v.use_fish()
		check(v.cargo.is_empty(),"consume")
	h.d.wins.fill(1)
	h.d.coins=999
	h.d.goods.fill(20)
	h.d.kills.fill(1)
	h.d.blueprint=true
	for i in 12:
		h.craft(i+2 if i<3 else i+3)
		check(h.d.tools[i]==1,"craft "+str(i))
	for i in 6:
		v=Trip.new(h,4)
		v.spawn(2+i,Vector2(356,255),0)
		var e=v.foes[0]
		e.state="rest"
		v.right_click(e.pos)
		check(v.power==i and h.d.echo[i] and e.stripped==2+i,"steal")
		v.use_power()
		check(v.charges==1,"power used")
	h.pack=[5,7]
	v=Trip.new(h,19)
	v.cargo=[3]
	v.spawn(3,Vector2(381,260),3)
	v.foes[0].state="rest"
	v.right_click(v.foes[0].pos)
	check(v.charges==3,"shell")
	v.use_fish()
	check(v.charges==4 and not v.foes,"thunder combo")
	h.pack=[]
	for i in 6:
		h.visit=i
		v=Trip.new(h,21)
		v.challenge()
		v.strike(v.foes[0],1000)
		check(v.boss and v.fish.id==25+i and not v.landed,"boss must land")
		v.release(true)
		check(v.foes[0].hp<v.foes[0].max*.3,"boss escape")
		v.strike(v.foes[0],1000)
		play(v,1)
		check(v.landed and h.d.seen[25+i]>0,"land boss")
		for mode in 3:
			h.pack=[5,4] if mode==2 else []
			v=Trip.new(h,i+1)
			if mode==2: v.cargo=[3]
			v.challenge()
			var result=play(v,mode)
			print("king ",i," mode ",mode," hp/sec/low ",result)
			check(v.landed or v.hp==0,"no stall")
			if mode==2: check(v.landed,"prepared "+str(i))
	for i in 6:
		h.visit=i
		h.tempest=true
		v=Trip.new(h,55)
		v.challenge()
		v.cargo=[[2,3,4,5,10,13][i]]
		v.power=i
		v.charges=2
		v.intro=0
		check(v.linked(),"link")
		v.use_fish()
		check(v.cargo.is_empty() and v.charges==1,"link resources")
		v.storm_clock=.1
		for j in 12: v.tick(DT,Vector2.ZERO)
		check(v.surges.size()==1,"storm mark")
		v.strike(v.foes[0],10000)
		play(v,1)
		check(h.d.storms[i]==1 and v.coins==(6+2*i)*2,"double bounty")
		var cash=h.d.coins
		h.equip(i)
		h.equip(i)
		h.equip(i)
		check(h.d.trophy==i and h.d.coins==cash-h.FORGE[i],"forge once")
	h.tempest=false
	h.imprint=2
	h.pack=[]
	var money=h.d.coins
	check(h.depart(0) and h.d.coins==money-4,"imprint fee")
	v=Trip.new(h,44)
	check(v.power==2 and v.charges==1,"imprint")
	v.spawn(3,Vector2(210,110),0)
	v.foes[0].state="rest"
	v.right_click(v.foes[0].pos)
	v.swap()
	check(v.spare==1 and v.power==2,"two slots")
	h.d.mirror=true
	h.d.storms=[1,1,0,0,0,0]
	h.visit=0
	v=Trip.new(h,86)
	check(not v.reflection(),"third storm required")
	h.d.storms[2]=1
	check(v.reflection(),"reflection visible")
	v.right_click(v.shadow_pos())
	check(v.shadow and v.boss and v.foes.size()==1,"mirror fight")
	v.cargo=[3]
	h.pack=[4,5]
	print("mirror ",play(v,2))
	check(v.ending and h.d.seen[31]>0,"reflection caught")
	v=Trip.new(h,11)
	check(not v.reflection(),"no twin")
	v.volley()
	v.volley()
	v.volley()
	var num=v.lines.size()
	v.volley()
	check(v.lines.size()==num+2,"twin fires")
	print("checks ",checks," failures ",fails)
	quit(1 if fails else 0)
