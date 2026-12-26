extends "coast.gd"
const TINT=["81ead2","ff9764","ffcb67","c498ff","fff17b","64c5ff","e4aeff","afffe4","ff7281","a4e7ff"]
const DYE=["ffb95d","e48750","70c4d2","f6c95d","45c5bb","f7e278","f2be58","d78458","e1b5ff","ef606b","80e3fa","fff09e","79bde4","55dfc8","ef6878","bbcee7","9bc5d5","daecce","ff9963","fbb097"]
func tint(t):
	return Color(TINT[t])
func mark(p,t,c):
	var u=Vector2.RIGHT
	var a=Vector2.DOWN
	match t:
		0:
			for j in 5:box(p.x-5+j,p.y-4+j*2,11-2*j,2,c)
			seg(p-a*3,p+a*2,INK)
		1,7:
			for j in (2 if t==1 else 1):
				var q=p+u*(j*5-2)
				seg(q-Vector2(3,5),q+u*2,c,2)
				seg(q+u*2,q+Vector2(-3,5),c,2)
			if t==7:seg(p-u*6,p+u*5,c,2)
		2,9:
			for j in (6 if t==9 else 3):seg(p,p+u.rotated(TAU*j/(6 if t==9 else 3)-1.57)*6,c,2)
		3,6:
			loop(p-u*2,4,c,2)
			loop(p+u*2,4,c,2)
			if t==6:seg(p-a*6,p+a*6,INK,2)
		4:
			seg(p+Vector2(2,-6),p-u*3,c,3)
			seg(p-u*3,p+u*3,c,2)
			seg(p+u*3,p+Vector2(-2,6),c,3)
		5:
			for j in 11:box(p.x+j-5,p.y+sin(j*.55)*2,2,3,c)
		8:
			dot(p+a*2,4,c)
			seg(p-a*5,p,c,3)
func relic(p,i):
	var c=Color(DYE[i])
	var dark=c.darkened(.5)
	var up=Vector2.UP
	var rt=Vector2.RIGHT
	var sl=Vector2(1,-1)
	dot(p+Vector2.DOWN*3,14,Color("071526"))
	match i:
		0,6,15,16:
			loop(p+Vector2(0,4),7,c,3)
			box(p.x-6,p.y-5,10,9,INK)
			seg(p+rt*7+up*11,p+rt*7-up*4,c,3)
			loop(p+rt*7+up*11,3,PAPER,2)
			if i==16:
				seg(p-up*11,p+up*11,c,3)
				seg(p-rt*10+up*5,p+rt*10+up*5,c,2)
			elif i==6:
				seg(p-rt*7-up*5,p-rt*7+up*10,c,3)
				seg(p-rt*7+up*10,p+up*4,PAPER,2)
			else:
				poly([p+Vector2(-9,3),p+Vector2(-6,-9),p+Vector2(-1,1)],PAPER)
				if i==0:seg(p-rt*3,p+up*6,RED,3)
		1,2,10,12:
			for j in (8 if i==10 else 4):seg(p,p+rt.rotated(TAU*j/(8 if i==10 else 4))*14,c,4)
			dot(p,11,dark)
			loop(p,10,c,3)
			loop(p,6,PAPER if i==1 else c,2)
			if i!=12:dot(p,3,PAPER)
			if i==2:seg(p,p+Vector2(10,-10),GOLD,3)
			if i==1:seg(p,p+Vector2(-14,8),c,2)
		3,18:
			for j in [-1,1]:
				loop(p+sl*j*4,7,c,4)
				seg(p+sl*j*4+up*7,p+sl*j*4+up*7+rt*3,PAPER,2)
			if i==18:mark(p,1,PAPER)
		7,17:
			if i==7:
				for j in 4:
					seg(p+Vector2(-12+j*6,10),p+Vector2(-8+j*6,-10),c,5)
					dot(p+Vector2(-9+j*6,-7),1,INK)
				seg(p-rt*11,p+rt*12,dark,4)
			else:
				seg(p+up*14,p-up*12,GOLD,2)
				for j in 17:box(p.x-j*.66,p.y-10+j,j*.66,1,c)
				poly([p+Vector2(3,-7),p+Vector2(12,6),p+Vector2(3,6)],TEAL)
				seg(p-rt*10-up*10,p+rt*10-up*10,c,3)
		11,13:
			loop(p+up*8,5,c,2)
			box(p.x-9,p.y-5,19,15,dark)
			box(p.x-6,p.y-4,13,12,c)
			box(p.x-4,p.y-2,4,8,PAPER)
			box(p.x-8,p.y-8,17,3,GOLD)
			if i==13:mark(p,5,DEEP)
			else:box(p.x-10,p.y+9,21,3,GOLD)
		9,14:
			for j in [-1,1] if i==9 else [0]:
				var q=p+rt*j*5
				poly([q+Vector2(-6,-9),q+Vector2(5,-8),q+Vector2(1,4),q+Vector2(-7,12)],PAPER)
				seg(q+Vector2(-4,-8),q+Vector2(4,-8),c,6)
			if i==14:mark(p+Vector2(7,6),8,c)
		19:
			for j in 6:dot(p+Vector2(9-j*3,j*2-6),3+j,c.darkened(j*.075))
			loop(p-rt*5,7,PAPER,2)
			dot(p-rt*5,3,INK)
		_:
			for j in 13:box(p.x-j*.82,p.y-12+j,j*1.6+1,2,c.lerp(dark,j*.055))
			for j in 12:box(p.x-10+j*.8,p.y+j,21-j*1.6,1,dark)
			mark(p,[0,0,0,0,5,9,0,0,4][i],PAPER)
func tank(x,y,w,h,ids,level):
	box(x-3,y-3,w+6,h+7,Color("8b613e"))
	box(x-1,y-1,w+2,h+2,GOLD)
	for j in 32:box(x,y+h*j/32.,w,h/32.+1,Color("20858e").lerp(Color("0b223e"),j/31.))
	for j in 5:
		var q=Vector2(x+20+(w-80)*j/5.+sin(clock+j)*9,y)
		poly([q,q+Vector2(16,0),q+Vector2(54,h),q+Vector2(22,h)],Color("93efdd12"))
	for j in 30:
		var b=fmod(j*23+clock*(7+j%7),h-10)
		var q=Vector2(x+6+fmod(j*71,w-16)+sin(b*.11)*3,y+h-6-b)
		if j%4:box(q.x,q.y,2,1,Color("b8f1e487"))
		else:loop(q,2,Color("b9ebf594"))
	for j in range(0,w,6):
		var z=6+round(3*sin(j*.074)+2*cos(j*.15))
		box(x+j,y+h-z,mini(6,w-j),z,Color("447477"))
		box(x+j,y+h-z,mini(6,w-j),2,Color("80bd9d"))
		if j>6 and (j%78==0 or j%114==0 or j==18):
			for m in 3:
				for k in 4+j%9:
					box(x+j-m*3+sin(k*.6+clock+m)*3,y+h-z-k*2,3,3,Color(["296061","42a78d","81c78d"][m]))
	for j in 11:
		var q=Vector2(x+10+fmod(j*101,w-24),y+h-9)
		var r=4+j%4
		dot(q,r,Color("224658"))
		box(q.x-3,q.y-r,5,2,Color("638793"))
	if level>=3:
		for j in 7: box(x+30+j*5,y+h-8-j*4,6,5+j*4,Color("426793"))
		for j in 4:box(x+49+j*5,y+h-38+j*4,3,12,Color("ff9881"))
	if level>=8:
		box(x+w-65,y+h-55,9,47,Color("789ba1"))
		box(x+w-71,y+h-59,21,5,GOLD)
		sparkle(x+w-60,y+h-67+sin(clock)*2,PAPER)
	for j in ids.size():
		var id=ids[j]
		var phase=clock*(.32+.045*(id%6))+j*2.4
		var p=Vector2(x+32+(w-64)*(.5+.48*sin(phase)),y+22+fmod(j*33+id*9,h-48)+sin(clock*1.8+j)*6)
		call("species",p,id)
		if j==0 and w>300:
			loop(p,18+sin(clock*3)*2,Color(GOLD,.64))
		if id in get("home").d.get("arrivals",[]):sparkle(p.x+12,p.y-11,GOLD)
	box(x,y,w,2,Color("c2fff1"))
	for j in 8:box(x+3+j,y+3,1,h-6,Color("c2fff10a"))

# Palette-indexed silhouettes. Left-facing, mirrored at draw time.
const CUT=[
["...2.........2...","..34..4...4..43..",".33..131.131..33.","1333.1111111.3331",".122134444431221.","...13333333331...","..1222323232221..","..1.122222221.1..",".21.2.11111.2.12.","...21.......12..."],
["........3.......4","......133......33","....122331....131","..1333444331.132.",".13414333333132..","13311143322221...",".14444442221132..","...11223311..133.",".......12......14"],
[".....4...4.....","..4..23.32..4..","...233443332...","..13433333331..","413411332323314",".1331133333321.","..14444443221..",".4.124442221.4.","..3..11111..3..",".....3...3....."],
[".....13331.....","....1344331....","...133333331...","..13233332331..","..11143234111..","...142222241...","...233333332...","..32.32.23.23..",".23..23.32..32.","..3.23...32.3.."],
[".........4....4..","....4...32...32..","...132133321322..","..1344433233221..",".13311332222321..","1334442211.12231.","..122211....12331","..............121"],
["....3.......3....","...133.....331...","..1333311133331..",".134334333343331.","13331143334113331","13223333333332231",".112244444442211.","....112222211....",".......121.......","........1........"],
[".....4.....4.....","...33.13331.33...","..1344311134431..",".122143333341221.","..1333444443331..","...12223332221...","......11211......"]
]
func predator(p,k,face,flash,armed,wind):
	var palette=["f0754e","77bfda","f9b344","ad75cc","6cc669","577cda","e696c7"]
	var col=PAPER if flash else Color(palette[k])
	if not armed:col=col.lerp(FADE,.72).darkened(.38)
	var colors=[INK,INK,col.darkened(.44),col,col.lightened(.55)]
	var rows=CUT[k]
	var side=-1 if face>0 else 1
	var y0=p.y-rows.size()
	for y in rows.size():
		var wave=0.
		if k==3 and y>6:wave=sin(clock*6+y*.65)*2
		for x in rows[y].length():
			var n=rows[y].unicode_at(x)-48
			if n<1:continue
			var offset=sin(clock*9+x*.6)*2 if x>11 and k in [1,4] else 0.
			if k==0 and (x<4 or x>12):offset-=wind*4
			box(p.x+(x-rows[y].length()*.5)*2*side+wave,y0+2*y+offset,2,2,colors[n])
	if wind>.58:box(p.x+side*(-6),p.y-2,4,2,GOLD)
