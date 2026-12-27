extends "atelier.gd"
const Pixels = preload("estuary_pixels.gd")
var pix=Pixels.new()
var estuary
var jitter=Vector2.ZERO
var facing=1
var grip=Vector2.ZERO
var rod_end=Vector2.ZERO
var previous_ship=Vector2.ZERO
var foam=[]
var last_clock=-1.

func stamp(key,p,mirror=false,color=Color.WHITE,flip=false):
	var tex=pix.tiles[key]
	var sz=tex.get_size()
	var a=(p-sz*.5).round()
	if mirror:sz.x*=-1
	if flip:sz.y*=-1
	draw_texture_rect(tex,Rect2(a,sz),false,color)

func surface_maker():
	# Paint indexed bands of depth at native size once. Keep the four channels open.
	var im=Image.create(640,360,false,Image.FORMAT_RGB8)
	var inks=[]
	for s in ["0d3156","0c4261","094e69","065c78","067284","0c868c","109f92","1cbba0","51d4a6","9ee29d"]:
		inks.append(Color(s))
	for y in 360:
		var yy=float(y-180)/176
		var bias=sin(y*.16)*.023+sin(y*.046)*.07+sin(y*.491)*.009
		for x in 640:
			var xx=float(x-320)/320
			var d=xx*xx*.64+yy*yy*.59+xx*yy*.17+bias+sin(x*.044+y*.08)*.043+cos(x*.013-y*.035)*.077+sin(x*.15+y*.19)*.006
			var j=clampi(int(1.1+d*2.35+maxf(0,d-.37)*9.9),0,9)
			im.set_pixel(x,y,inks[j])
	return ImageTexture.create_from_image(im)

func ripple(p,r,c,phase=0.):
	for j in 3:
		var a=phase+j*2.1
		var prev=p+Vector2(cos(a)*r,sin(a)*r*.45)
		for n in 6:
			a+=.18
			var q=p+Vector2(cos(a)*r,sin(a)*r*.45)
			seg(prev,q,c)
			prev=q

func reef(p,i):
	var c=Color("95efd6")
	for j in 2:
		var a=0.5+0.5*sin(clock*2+i+j*3)
		ripple(p+Vector2(0,2),17+5*a,Color(c,.76-a*.37),i+clock*.3+j)
	box(p.x-14,p.y+2,29,5,Color("103053"))
	box(p.x-10,p.y+7,22,2,Color("10415a"))
	stamp("rock",p-Vector2(0,3),i%2==0)
	stamp("mussel",p+Vector2(6,0))
	match i%3:
		0:
			stamp("reed",p+Vector2(-3,-14),sin(clock*1.5)>.94)
			stamp("grass",p+Vector2(6,-10))
		1:
			stamp("star",p+Vector2(-6,-5))
			stamp("mussel",p+Vector2(1,2))
			stamp("kelp",p+Vector2(10,-10))
		2:
			stamp("grass",p+Vector2(-1,-11))
			stamp("post",p+Vector2(-4,-14))
			stamp("buoy",p+Vector2(13,5+sin(clock*3)))
	box(p.x-12,p.y+6,8,1,PAPER)
	box(p.x+5,p.y+7,6,1,TEAL)

func jetty(p):
	var x=p.x
	var y=p.y
	box(x,y,86,17,Color("154753"))
	box(x,y-4,83,14,INK)
	for j in 14:
		var q=x+6*j
		var t=y-3+(j*5)%3
		box(q,t,5,10,Color("945641"))
		box(q,t,5,7,Color("c98253"))
		box(q,t,4,2,Color("eab770"))
		box(q+2,t+3,1,3,Color("b36142"))
	for i in 4:stamp("post",p+Vector2(3+i*25,5))
	stamp("crate",p+Vector2(42,-7))
	stamp("crate",p+Vector2(52,-6))
	stamp("crate",p+Vector2(47,-16))
	seg(p+Vector2(72,-5),p+Vector2(72,-24),INK,2)
	for j in 13:
		box(x+72+j,y-24+round(sin(j*.42-clock*4)),1,6-int(j/3.),Color("fe7044") if j<6 or j>8 else PAPER)

func shallows(t,node,loc):
	if not estuary:estuary=surface_maker()
	draw_texture(estuary,Vector2.ZERO)
	# Broken shafts on the seabed, painted in a lower value than surface foam.
	var wreck=Vector2(102+(node*37)%104,264)
	var sun=Color("0b384d88")
	for j in 8:
		var b=wreck+Vector2(j*8,-j*3)
		seg(b,b+Vector2(-6,-11-j%4*2),sun,3)
		seg(b,b+Vector2(5,-7),sun,2)
	seg(wreck,wreck+Vector2(64,-24),sun,4)
	seg(wreck+Vector2(30,-13),wreck+Vector2(17,-58),sun,3)
	seg(wreck+Vector2(10,-47),wreck+Vector2(36,-54),sun,2)
	for i in 99:
		var x=(i*127+node*9)%644
		var y=(i*i*7+i*23+29)%350
		var a=sin(t*1.8+i*4.)
		var w=4+i%8
		box(x+a*4,y,w,1,Color("4fceca",.10+.065*a))
		if i%4==0:box(x+a*4+w,y-1,3,1,Color("71d5ba33"))
	for j in 3:
		var p=Vector2(fposmod(t*11+j*227,800)-65,74+j*96+sin(t*.57+j)*11)
		for n in 9:
			var q=p+Vector2(-n*4+sin(n*5)*13,sin(n*1.86+t*.8)*9)
			var col=Color("85ecdb9c") if j!=1 else Color("09294487")
			box(q.x,q.y,5,1,col)
			box(q.x+2,q.y-1,4,1,col)
			box(q.x-1,q.y+(1 if sin(t*10+n)>0 else -1),2,1,col)
	cape(node,t)
	for j in 28:
		var pos=Vector2(82+(j*69)%201,28+(j*79)%112)
		if pos.x+1.18*pos.y<168 or pos.x+1.18*pos.y>258:continue
		if j%2==0:pos=Vector2(640,360)-pos
		var k=sin(t*2+j)*3
		box(pos.x+k,pos.y,6,1,Color("94efc794"))
		box(pos.x+k+5,pos.y-1,5,1,Color("baffd67e"))
		if j%3==0:sparkle(pos.x+k,pos.y,Color("fff1c3b3"))
	for j in 4:
		stamp("gull",Vector2(401+j*11+sin(t*.4)*44,47+abs(2-j)*4+sin(t*2+j)*2))

func windmill(p,t):
	var x=p.x
	var y=p.y
	reef(p+Vector2(0,14),0)
	for j in 29:
		var r=8+int(j/6.)
		box(x-r,y-15+j,2*r,1,INK)
		box(x-r+1,y-15+j,2*r-2,1,Color("c8875e"))
		box(x-r+1,y-15+j,r+3,1,Color("ffda97"))
	box(x-3,y+3,6,10,INK)
	box(x-9,y-5,4,5,INK)
	for j in 12:
		box(x-j,y-26+j,j*2+2,1,Color("982439"))
		box(x-j,y-26+j,j+4,1,Color("ee533d"))
	var o=p+Vector2(-3,-11)
	for i in 4:
		var u=Vector2.RIGHT.rotated(t*.58+PI*.5*i)
		var n=u.orthogonal()
		seg(o,o+u*26,INK,3)
		for k in 16 if i!=1 else 5:
			seg(o+u*(8+k)+n,o+u*(8+k)+n*6,PAPER if k%5!=4 else Color("d68b4b"))
	dot(o,4,INK)
	dot(o,2,GOLD)
func animal(p,id,hit=false,face=1,wind=0.,lost=false,mods=[]):
	var kind={0:"swift",2:"prawn",3:"shield",39:"whale",-10:"needle",48:"shield"}.get(id,"")
	if kind=="":return false
	var tm=int(clock*8+id)%4
	var dy=[0,-1,0,1][tm]
	var color=Color("d9ecff") if hit else (Color("898a9d") if lost else Color.WHITE)
	var q=p+Vector2(0,dy)
	var inv=face<0
	if kind=="swift":
		stamp("fin",q+Vector2(-face*3,-3+dy*2),inv,Color("83d7ec"),tm==3)
	if kind=="whale":
		box(q.x-12,q.y+5,19,1,Color("459ebe"))
	if kind in ["swift","whale","needle"]:
		var tex=pix.tiles[kind]
		var sz=tex.get_size()
		var step=4
		for x in range(0,int(sz.x),step):
			var part=mini(step,int(sz.x)-x)
			var shift=round(sin(int(clock*10)*.85+x*.19)*maxf(0,1-x/sz.x*1.6)*2)
			var offset=x if not inv else sz.x-x-part
			draw_texture_rect_region(tex,Rect2((q-sz*.5+Vector2(offset,shift)).round(),Vector2(-part if inv else part,sz.y)),Rect2(x,0,part,sz.y),color)
	else:
		stamp(kind,q,inv,color)
	if kind=="shield" and not lost:
		var claw=q+Vector2(-face*10,-5-wind*5+dy)
		seg(q+Vector2(-face*7,1),claw,Color("a93133"),3)
		for side in [-1,1]:
			var b=claw+Vector2(side*(2+wind*3),-3-wind*3)
			seg(claw,b,INK,5)
			seg(claw,b,GOLD,3)
			box(b.x-1,b.y-1,2,2,PAPER)
	if kind=="prawn":seg(q+Vector2(6*face,-4),q+Vector2(14*face,-9+dy),TEAL)
	if hit:box(p.x-5,p.y,10,2,PAPER)
	if not lost:socket(q,mods,face)
	return true

func socket(p,mods,face):
	if 4 in mods:
		var at=p+Vector2(-7*face,-11)
		stamp("fork",at)
		if int(clock*8)%3==1:sparkle(at.x+3,at.y-4,TEAL)
	if 7 in mods:
		for j in 2:
			var a=p+Vector2((6-j*4)*face,-4)
			seg(a,a+Vector2(face*3,-5),GOLD,2)
			box(a.x+3*face,a.y-6,1,2,PAPER)

func breaker(p,e):
	# The shield opens along the locked angle. The end of the sweep is the real hit radius.
	var charge=0.
	var active=false
	var spent=false
	var col=Color.WHITE
	var mods=[]
	var dir=Vector2(-.7,.7)
	var rush=false
	if e:
		dir=Vector2.RIGHT.rotated(e.angle) if e.state in ["tell","swing","rest"] else e.p.direction_to(e.dest)
		if dir.length()<.4:dir=Vector2.DOWN
		if e.state=="tell":charge=clampf(1.-e.wait/e.wind,0,1)
		active=e.state=="swing"
		rush=e.attack==1
		spent=e.lost>=0
		if e.flash>0:col=Color(2,2,2)
		mods=e.get("mods",[])
	var lead=1 if dir.x>=0 else -1
	var root=p+Vector2(0,round(sin(clock*3)*1.5))
	ripple(p+Vector2(0,6),37+2*sin(clock*3),Color("73ddcb"),clock*.5)
	ripple(p+Vector2(0,6),33,Color("3ca9b9"),-clock*.3)
	for side in [-1,1]:
		for i in 3:
			var h=root+Vector2(side*19,i*4-4)
			var knee=h+Vector2(side*(14-i*2),-8+i*5+sin(clock*7+i*2)*2)
			var toe=knee+Vector2(side*7,9+sin(clock*7+i*2)*4)
			for w in [6,4,2]:
				var tint_c=INK if w==6 else (Color("be2e40") if w==4 else Color("ff8644"))
				seg(h,knee,tint_c,w)
				seg(knee,toe,tint_c,w-1)
			seg(toe,toe+Vector2(-3*side,4),GOLD,2)
	for side in [-1,1]:
		stamp("keel",root+Vector2(side*14.5,-4),side>0,col)
		var eye=root+Vector2(side*12,1)+dir*2
		box(eye.x-2,eye.y-2,4,4,INK)
		box(eye.x-1,eye.y-1,1,1,PAPER)
	var h=root+Vector2(-lead*24,9+sin(clock*4)*2)
	var m=h+Vector2(-lead*3,-3)
	seg(h,m+Vector2(-lead*6,-6),INK,8)
	seg(h,m+Vector2(-lead*6,-6),Color("f84935"),5)
	seg(m+Vector2(-lead*6,-6),m+Vector2(-lead*10,-4),GOLD,3)
	seg(h,h+Vector2(-lead*9,-1),RED,4)
	var d=dir if active or charge>0 else Vector2(lead*.87,.5)
	var reach=27+charge*5
	if active:reach=37
	if spent:reach=19
	var a=root+d*reach
	var elbow=root+Vector2(lead*27,9)
	seg(elbow,a,INK,12)
	seg(elbow,a,Color("b83438"),9)
	seg(elbow,a-Vector2(0,3),Color("ff9440"),3)
	var open=2.+charge*9 if not active and not spent and not rush else 0.
	var base_angle=d.angle()
	var jaw_tint=Color("876680") if spent else col
	# Quantise the wrist to avoid vibrating outlines in the anticipation hold.
	var ang=round(base_angle*16/PI)*PI/16
	draw_set_transform(jitter+a.round(),ang)
	stamp("pinch",Vector2(2,-5-open),false,jaw_tint)
	stamp("jaw",Vector2(3,4+open),false,jaw_tint)
	draw_set_transform(jitter)
	if not spent:socket(a,mods,lead)
	if active and not rush:
		for j in 7:
			var u=d.rotated((j-3)*.18)
			seg(p+u*47,p+u*55,PAPER,2)
	if charge>.62 and not spent:
		sparkle(a.x+dir.x*13,a.y+dir.y*13,PAPER)

func bend(start,finish,bow,c,w):
	var prev=start
	for j in range(1,13):
		var t=j/12.
		var q=start.lerp(finish,t)+bow*(4*t*(1-t))
		seg(prev,q,c,w)
		prev=q

func skipper(p,flip,lean):
	var frame=Pixels.pose(int(clock*1000),lean)
	var pos=p+Vector2(4 if flip else -4,-16)
	draw_texture_rect_region(pix.tiles.ch_skiff_cat,Rect2((pos-Vector2(16,16)).round(),Vector2(-32 if flip else 32,32)),Rect2(frame*32,0,32,32))

func cover_cat():
	var y=160+round(sin(clock*3)*2)
	ripple(Vector2(402,y+13),85,Color("55c1c0"),clock)
	draw_set_transform(Vector2(402,y),0,Vector2(4,4))
	stamp("hull",Vector2.ZERO)
	skipper(Vector2.ZERO,false,false)
	stamp("spool",Vector2(11,-4))
	bend(Vector2(6,-11),Vector2(39,-25),Vector2(-1,-8),INK,3)
	bend(Vector2(6,-11),Vector2(39,-25),Vector2(-1,-8),Color("ff6542"),2)
	draw_set_transform(Vector2.ZERO)
	var tip=Vector2(558,y-100)
	var bobber=Vector2(573+round(sin(clock)*4),182+round(cos(clock*4)*2))
	bend(tip,bobber,Vector2(13,3),PAPER,1)
	ripple(bobber+Vector2(0,5),14,Color("76ddd5"),clock)
	stamp("float",bobber)
	stamp("shad",bobber+Vector2(14+sin(clock*2)*11,18),false,Color("3099af99"))

func boat(run):
	var p=run.ship
	var target=p+run.aim*90
	var taut=0.
	if run.pull:
		target=run.pull.e.p
		taut=.92
	elif run.fish:
		target=run.fish.p
		taut=clampf(run.fish.get("T",10)*.011,.12,1.)
	elif run.hook:
		target=run.hook.p
		taut=.45
	if absf(target.x-p.x)>6:facing=sign(target.x-p.x)
	var flip=facing<0
	var bob=round(sin(clock*3.5)*1.4)
	var lean=taut>.56 or not run.pull.is_empty()
	var q=p+Vector2(0,bob)
	var dir=p.direction_to(target)
	grip=q+Vector2(6*facing,-11-(2 if lean else 0))
	rod_end=grip+dir*minf(27,grip.distance_to(target)*.57)+Vector2(0,-12+taut*7)
	if run.hook or run.pull or run.fish:
		var slack=1 if run.held or run.pull else 5
		bend(rod_end,target,Vector2(0,slack),INK,2)
		bend(rod_end,target,Vector2(0,slack),Color("ffbc5f") if taut>.88 else PAPER,1)
	if last_clock!=clock:
		last_clock=clock
		if previous_ship.distance_to(p)>64:foam.clear()
		if previous_ship.distance_to(p)>3:
			foam.push_back([p,run.vel.normalized(),clock])
			previous_ship=p
		while foam and clock-foam[0][2]>.46:foam.pop_front()
	for point in foam:
		var t=(clock-point[2])/.46
		for side in [-1,1]:
			var edge=point[0]+point[1].orthogonal()*side*(8+t*10)+Vector2(0,6)
			seg(edge,edge-point[1]*5,Color("83e7ea",.76*(1-t)),3)
			seg(edge,edge-point[1]*3,Color(PAPER,1-t))
	ripple(q+Vector2(0,4),21+sin(clock*5)*2,Color("94e6e1"),clock)
	box(q.x-15,q.y+4,31,5,Color("11273f"))
	var hue=[Color.WHITE,Color("ffdc8d"),Color("e5baff"),Color("baffff")][run.d.get("paint",0)]
	if run.damage>0 and int(clock*12)%2==0:hue=Color(2.,1.6,1.45)
	stamp("hull",q,flip,hue)
	skipper(q,flip,lean)
	stamp("spool",q+Vector2(facing*11,-4),flip)
	var curve=Vector2(-dir.y,dir.x)*(-facing)*(3+taut*6)
	bend(grip,rod_end,curve,INK,3)
	bend(grip,rod_end,curve,Color("ff6542"),2)
	for j in [0.2,.55,.84,1.]:
		var r=grip.lerp(rod_end,j)+curve*(4*j*(1-j))
		box(r.x-1,r.y-1,2,2,PAPER)
	if not run.hook and not run.pull and not run.fish:
		seg(rod_end,rod_end+Vector2(0,6),PAPER)
		box(rod_end.x-1,rod_end.y+6,3,2,GOLD)
	if 4 in run.s.traits: stamp("fork",q+Vector2(11*facing,-8))
	if run.d.get("paint",0)>0:
		box(q.x-14,q.y+3,20,2,[RED,GOLD,Color("858aff"),TEAL][run.d.paint])

func tether(p,q):
	var count=maxi(2,int(p.distance_to(q)/5))
	var prev=p
	for j in range(1,count+1):
		var a=p.lerp(q,float(j)/count)
		seg(prev,a,INK,3)
		seg(prev,a,GOLD,1)
		if j%2:
			box(a.x-1,a.y-1,4,3,GOLD)
			box(a.x,a.y,2,1,INK)
		prev=a
func fringe(p,t,side):
	# Double strands of hawser and timber over the shallows.
	for j in 4:
		var q=p+Vector2(11*j,round(3*sin(j*1.1+t)))
		stamp("buoy",q)
		if j:seg(q-Vector2(10,1),q,PAPER)
	for k in 2:
		var q=p+Vector2(36*k,-3)
		stamp("post",q,side)

func cape(node,t):
	for side in [0,1]:
		var x0=640 if side else 0
		var sign_x=-1 if side else 1
		var y0=360 if side else 0
		for j in range(0,142,2):
			var w=maxi(0,142-int(j*1.18)+roundi(sin(j*.13)*4+sin(j*.43)*2))
			var y=y0+j*sign_x
			if w>0:
				box(x0,y,sign_x*(w+22),2,Color("49c698"))
				box(x0,y,sign_x*(w+13),2,Color("7ed99b"))
				box(x0,y,sign_x*(w+6),2,Color("baf4c9"))
				box(x0,y,sign_x*w,2,Color("3e7084"))
				var top=maxi(0,w-22+int(sin(j*.29)*5))
				box(x0,y,sign_x*top,2,Color("368965"))
				box(x0,y,sign_x*maxi(0,top-7),2,Color("83b952"))
				box(x0,y,sign_x*maxi(0,top-13),2,Color("b9cb53"))
				if sin(t*2+j*.5)>.5:box(x0+(w+12)*sign_x,y,sign_x*(6+j%5),1,PAPER)
		for j in 12:
			var pos=Vector2(x0+sign_x*(6+j*13),y0+sign_x*(114-j*11+sin(j*2)*3))
			stamp("rock",pos,j%2==0)
			if j%2==1:stamp("mussel",pos+Vector2(3,2))
			if j%4==1:stamp("star",pos+Vector2(-8,-4))
		for j in 56:
			var x=absi((j*57+13)%127)
			var y=abs(105-x*.78-sin(j*13)*4)-(j%4)*9
			var pos=Vector2(x0+x*sign_x,y0+y*sign_x)
			stamp("grass",pos,j%2==0)
			if j%5==0: stamp("reed",pos-Vector2(4,3))
			if j%7==0: stamp("mussel",pos+Vector2(5,2))
			if j%3==0: box(pos.x-1,pos.y-3,3,2,GOLD)
	if node%2==0 or node==12:
		windmill(Vector2(33,64),t)
		jetty(Vector2(-22,87))
	else:
		jetty(Vector2(4,59))
		stamp("reed",Vector2(17,89))
	fringe(Vector2(569,305),t,true)
