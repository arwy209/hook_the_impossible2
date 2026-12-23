extends "res://tests/hunt.gd"

# Knows species IDs and incoming attacks. No grants or writes to the economy.
func take(v,id):
	for i in v.pools.size():
		var p=v.pools[i]
		if not p.done and p.id==id:
			if not v.visible_pool(p):
				for k in 250:
					v.tick(DT,p.pos-v.ship)
					if v.visible_pool(p): break
			if not v.visible_pool(p): return false
			v.cast(i)
			play(v,2)
			return v.hp>0 and v.quiet()
	return false

func voyage(home,area,seed_id):
	var v=Trip.new(home,seed_id)
	var list=home.WATERS[area][3]
	for k in [0,1,2,3,4]:
		if not take(v,list[k]):
			if not v.hp: break
	if v.hp and area==3 and not home.d.mirror: take(v,6)
	if v.hp and v.round_no==1: v.change_tide()
	if v.hp and area>=2 and not home.d.seen[home.WATERS[area][4]]:
		take(v,home.WATERS[area][4])
	if v.hp and area==2 and not home.d.moon:
		v.right_click(v.MOON)
		play(v,2)
	if v.hp:
		for id in [3,19,9,0,12,2]:
			if id in v.cargo:
				v.slot=v.cargo.find(id)
				break
		v.challenge()
		play(v,2)
	if v.hp and v.landed and home.d.kills[area]>0:
		home.equip(area)
	home.return_to_port(v.cargo,v.coins,v.hp<=0)
	if home.d.goods[6] and home.d.moon: home.craft(5)
	for id in 25:
		var keep=1 if id in [2,3,9] else 0
		while home.d.goods[id]>keep: home.sell(id)
	return v.elapsed

func run():
	for n in 3:
		var h=fresh()
		var seconds=0.0
		for j in 22:
			if h.d.kills.min()>0: break
			if not h.d.rod: h.craft(0)
			if not h.d.boat and h.d.coins>33: h.craft(1)
			var area=h.d.kills.find(0)
			if h.d.coins<h.WATERS[area][1] or not h.d.open[area]: area=0
			for t in [4,5,1]:
				if h.d.coins<h.WATERS[area][1]+h.COST[t] or h.pack.size()>=2: continue
				h.craft(t+3 if t>2 else t+2)
				if h.d.tools[t]: h.pack.append(t)
			check(h.depart(area),"fare")
			seconds+=voyage(h,area,100*n+j)
			print(n," trip ",j," area ",area," funds ",h.d.coins," kings ",h.d.kills," mirror ",h.d.mirror)
		print("Campaign ",n," trips ",h.d.days," seconds ",roundi(seconds))
		check(h.d.kills.min()>0,"finish from empty")
	print("checks ",checks," failures ",fails)
	quit(1 if fails else 0)
