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
	print("ROUTE checks ",checks," pass=",not bad)
	quit(1 if bad else 0)

func run():
	var a=A.new()
	var m=a.chart(2,17)
	print("6 seas x 10000 seeds")
	ok(m.nodes==[12,8,13,6,9,5,1,2,0,3],"map17")
	for sea in 6:
		for key in range(1,10001):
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
