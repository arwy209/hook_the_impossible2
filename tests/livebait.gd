extends SceneTree
const H=preload("res://src/harbor.gd")
const V=preload("res://src/voyage.gd")
var bad=[]
var checks=0
func check(b,name):
	checks+=1
	if not b: bad.append(name)
func _initialize():
	for sea in 6:
		for j in 3:
			for b in 3:
				var h=H.new()
				h.d.open[sea]=true
				h.d.days=1
				h.d.track=sea*8+j+3
				h.sail(sea)
				var v=V.new(h)
				var s=v.s
				var bait=v.item_for(sea*8+b)
				s.bag.append(bait)
				v.use_fish()
				var target=s.map.nodes[s.map.fish.find(h.d.track)]
				v.enter(target,s.map.links[target][0])
				check(v.aiming_bait,"cross")
				if not v.aiming_bait: continue
				v.ship=Vector2(320,180)
				var p=v.room.pools[0].p
				v.primary(p)
				if b==j:
					check(not v.fish and s.bag.size()==1 and s.bait==12,"refuse")
					continue
				v.step(1.6,Vector2.ZERO)
				v.primary(p)
				check(s.bag.is_empty() and s.bait==12 and v.fish.b==bait.id,"cost")
				for frame in 1300:
					if not v.fish: break
					var f=v.fish
					v.held=H.PATTERNS[f.pattern][f.step][0]!=0 and f.T<77
					v.step(1./60,Vector2.ZERO)
				check(s.bag.size()==1 and s.bag[0].serial!=bait.serial and s.bag[0].trait==b,"catch")
				check(v.room.foes.size()>=2,"pack")
	print("LIVE ",checks," errors ",bad)
	quit(1 if bad else 0)