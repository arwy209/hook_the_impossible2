extends RefCounted

var z=1
func rand_index(n):
	z=(z*1664525+1013904223)&4294967295
	return int(float(z)/4294967296*n)

func shuffle(a):
	a=a.duplicate()
	for i in range(a.size()-1,0,-1):
		var j=rand_index(i+1)
		var t=a[i]
		a[i]=a[j]
		a[j]=t
	return a

static func near(i):
	var a=[]
	for j in [i-4,i+4,i-1,i+1]:
		if j>=0 and j<16 and (abs(i-j)==4 or (i>>2)==(j>>2)): a.append(j)
	return a

func chart(sea,key,track=-1,first=false):
	z=(key+1000003*sea)&4294967295
	var boss=[2,7,3,2,7,3][sea]
	var land=[9,5,6,10,5,6][sea]
	var pool=range(16)
	for i in [12,8,13,land,boss]: pool.erase(i)
	for attempt in 256:
		var cells=[12,8,13,land]+shuffle(pool).slice(0,5)
		var dist={12:0}
		var q=[12]
		var links={}
		for i in cells: links[i]=near(i).filter(func(j): return j in cells)
		var n=0
		while n<q.size():
			var i=q[n]
			for j in links[i]:
				if not dist.has(j):
					q.append(j)
					dist[j]=dist[i]+1
			n+=1
		if q.size()!=9: continue
		var branch=[8]
		n=0
		while n<branch.size():
			for j in links[branch[n]]:
				if j!=12 and not j in branch: branch.append(j)
			n+=1
		if branch.size()!=8: continue
		var options=near(boss).filter(func(j): return j in cells and dist[j]<=6)
		if not options: continue
		var prev=options[rand_index(options.size())]
		links[boss]=[prev]
		links[prev].append(boss)
		var rest=shuffle(cells.slice(4))
		var mid=rest.filter(func(i): return dist[i]<=3).slice(0,2)
		if mid.size()<2: continue
		for i in mid: rest.erase(i)
		for i in 3:
			for j in range(2-i):
				if dist[rest[j]]>dist[rest[j+1]]:
					var tmp=rest[j]
					rest[j]=rest[j+1]
					rest[j+1]=tmp
		if dist[rest[0]]>4 or dist[rest[2]]<3: continue
		var nodes=[12,8,13,land]+mid+rest+[boss]
		var b=shuffle([0,1,2]).slice(0,2)
		var f=shuffle([0,1,2]).slice(0,2)
		if first:
			b=[0,2]
			f=[0,1]
		var a=sea*8
		var species=[-1,a+b[0],a+b[1],-1,a+3+f[0],a+3+f[1],-1,-1,a+6+key%2,48+sea]
		if track>=a and track<a+8 and track not in species:
			species[1 if track-a<3 else (4 if track-a<6 else 8)]=track
		return {"nodes":nodes,"links":links,"fish":species,"event":rand_index(6),"weather":rand_index(3),"key":key}
	return chart(sea,1,track,first)

static func direction(i,j):
	return Vector2((j%4)-(i%4),(j>>2)-(i>>2))
static func entrance(dir):
	return Vector2(320,180)+dir*Vector2(295,146)

static func terrain(role,k):
	# Keep a cross of navigable water between mouths, clear of hard rocks.
	var patterns=[
		[[-214,-92],[205,76]], [[-155,-87],[136,72]], [[-188,76],[155,-80],[215,-80]],
		[[-142,-66],[145,-68]], [[-155,-85],[-87,-108],[86,85],[160,110]],
		[[-95,85],[96,-85]], [[-167,85],[222,-98]], [[-156,-88],[170,68]],
		[[-208,-74],[202,70],[-168,104]], [[-160,84],[161,-84]],
		[[-128,72],[147,-72],[215,96]], [[-180,-95],[144,98],[205,-74]]]
	var t=[0,1,2,3,4,5,6,7,8,9][role]
	if role in [4,5,8] and k%3==0: t=10+role%2
	var out=[]
	for p in patterns[t]: out.append(Vector2(320+p[0]*(-1 if k%2 else 1),180+p[1]))
	return out
