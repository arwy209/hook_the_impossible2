extends "coast.gd"
const H=preload("harbor.gd")
const Atlas=preload("atlas.gd")
const Voyage=preload("voyage.gd")
var home
var v
var page="title"
var pointer=Vector2(390,162)

func meter(x,y,w,n,c):
	box(x-1,y-1,w+2,6,INK)
	box(x,y,w,4,DEEP)
	box(x,y,w*clampf(n,0,1),4,c)

func species(p,id,hit=false):
	if id<0:
		box(p.x-6,p.y-6,13,12,GOLD)
		return
	if id>=48:
		creature(p,31 if id==54 else 25+id-48,hit)
		return
	if id==22:
		var c=PAPER if hit else Color("5e93c6")
		poly([p+Vector2(-17,0),p+Vector2(-7,-6),p+Vector2(-4,-14),p+Vector2(1,-6),p+Vector2(12,-2),p+Vector2(17,-8),p+Vector2(16,6),p+Vector2(10,2),p+Vector2(-7,6)],INK)
		box(p.x-12,p.y-4,21,7,c)
		box(p.x-15,p.y-2,26,4,c)
		box(p.x-10,p.y+2,15,2,PAPER)
		box(p.x-10,p.y-3,3,2,INK)
		box(p.x-5,p.y-8,3,5,c)
		box(p.x+12,p.y-2,4,4,c)
		return
	var fam=H.FAMILY[id]
	var base=[0,8,1,2,13,10,4,3,5][fam+3]
	if id in [6,14,23,31,38]: base=12
	creature(p,base,hit)
	var col=Color(H.ACCENT[int(id/8)])
	for i in 1+int(id/8)%3: box(p.x-5+3*i,p.y-2,1,4,col)

func atlas_at(x,y,gap,big=false):
	var m=v.s.map
	var seen=v.s.rooms
	var next=m.links[v.s.node]
	var loc={}
	for i in m.nodes:
		loc[i]=Vector2(x+(i%4)*gap,y+(i>>2)*gap)
	for i in seen:
		for j in m.links[i]:
			if j<i and j in seen: continue
			seg(loc[i],loc[j],Color("729492") if j in seen else Color("556979"),2 if big else 1)
	for i in m.nodes:
		var p=loc[i]
		var k=m.nodes.find(i)
		if i not in seen and not m.links[i].any(func(j):return j in seen): continue
		var c=PAPER if i in seen else FADE
		if i==v.s.node:
			dot(p,9 if big else 5,GOLD)
			dot(p,5 if big else 2,INK)
		elif i not in seen: loop(p,4 if big else 2,c)
		else: dot(p,4 if big else 2,c)
		if k in [3,6,7,9,13] and i!=v.s.node:
			sparkle(p.x,p.y,RED if k==9 else (TEAL if k==6 else (PAPER if k==3 else GOLD)))

func landmark(p,idx):
	var x=p.x
	var y=p.y
	var a=Color(H.ACCENT[idx])
	for j in 3: box(x-25+j*5,y+18+j*2,50-j*9,2,Color("284454"))
	for i in [-1,1]:
		var h=[32,17,42,20,23,15][idx]
		box(x+i*18-6,y+14-h,12,h,INK)
		box(x+i*18-3,y+14-h,5,h,Color("aa8769"))
		dot(p+Vector2(i*18,12-h),4,a)
	if idx==0:
		for i in 4: seg(p,p+Vector2.RIGHT.rotated(clock*.6+i*PI*.5)*29,PAPER,4)
	elif idx==1: box(x-22,y-6,44,6,RED)
	elif idx==2: lightning(p+Vector2(-18,-29),p+Vector2(18,-29),a)
	elif idx==3: loop(p,22,a,2); loop(p,15,GOLD)
	elif idx==4: dot(p,14,a); box(x-17,y+5,34,4,GOLD)
	else: vessel(p,true)

func lightning(a,b,c):
	var last=a
	for i in range(1,10):
		var cur=a.lerp(b,i/9.0)
		if i!=9: cur+=(b-a).normalized().orthogonal()*sin(i*17+floor(clock*16))*5
		seg(last,cur,c,3)
		seg(last,cur,PAPER)
		last=cur

func shoreline(base,rim,k):
	# Layer shallows and cliff tops around passable water rather than screen-aligned walls.
	var water_foam=Color(rim,.46)
	var sand=base.lerp(rim,.42)
	var reed=v.s.sea==0
	var big=Color("2a4252").lerp(base,.25)
	for y in range(28,334,3):
		var amp=sin(.022*y+v.s.node)*.5+.5
		for x in range(0,640,8):
			var field=sin(x*.018+y*.021+v.s.node)*cos(y*.034-x*.006+k)
			if field>.58: box(x,y,8,3,Color(rim,.05+field*.035))
			elif field<-.56: box(x,y,8,3,Color(INK,.12))
	for side in 4:
		var u=Vector2.RIGHT.rotated(side*PI*.5).round()
		var open=v.s.map.links[v.s.node].any(func(j):return Atlas.direction(v.s.node,j)==u)
		var start=Vector2(320,180)+u*Vector2(320,157)
		var lim=159 if side%2==0 else 321
		for x in range(-lim,lim+4,3):
			var edge=1.0 if not open else clampf((abs(x)-41)/48.0,0,1)
			if edge==0: continue
			var h=round((18+sin(x*.023+side*7+k)*10+cos(x*.089+side)*5+sin(x*.151)*2)*edge)
			var p=start+u.orthogonal()*x
			var step=Vector2(0,3) if side%2==0 else Vector2(3,0)
			var ends=p-u*h
			for layer in [[16+sin(x*.021+clock)*3,Color(rim,.12)],[7,water_foam],[5,sand],[0,big],[-6,INK]]:
				var top=ends-u*layer[0]
				var rect=Rect2(top,p-top+step).abs()
				draw_rect(rect,layer[1])
			if x%4==0:
				box(ends.x-2,ends.y-1,5,2,rim)
				if reed:
					for j in 3:
						var off=Vector2(j*3,-8-abs(sin(x+j))*10)
						seg(ends,ends+off,Color("abb972"),2)
						box(ends.x+off.x,ends.y+off.y-3,2,4,Color("f9d895"))
			if x%11==0: box(ends.x-1,ends.y+3,4,1,PAPER)
	for j in 24:
		var p=Vector2(64+posmod(j*167+v.s.node*36,510),52+posmod(j*89,262))
		var w=2+sin(j+clock)
		for n in 3:
			var q=p+Vector2(n*6,j%4*n)
			box(q.x,q.y,w*2,2,Color(INK,.20))
			box(q.x+2,q.y-1,2,1,Color(rim,.3))
	for j in range(12):
		var p=Vector2(44+posmod(j*107+v.s.node*53,520),67+posmod(j*71,232))
		if v.s.sea==0 and j%2==0:
			for n in 3:
				var q=p+Vector2(n*6,sin(n*51+clock)*4)
				dot(q,5,Color("193f47"))
				dot(q-Vector2(0,1),4,Color("78a765"))
				box(q.x-3,q.y-3,3,1,Color("b1cc70"))
			dot(p-Vector2(1,4),2,PAPER)
		else:
			box(p.x,p.y,8,1,Color(rim,.48))

func wake():
	var dir=-v.vel.normalized()
	var speed=minf(1,v.vel.length()/100)
	for i in 12:
		var n=fmod(clock*2.7+i*.12,1)
		for side in [-1,1]:
			var p=v.ship+Vector2(0,8)+dir*(12+n*34)*speed+dir.orthogonal()*side*(13+n*8)
			box(p.x,p.y,4,1,Color(PAPER,speed*(1-n)))
	if not v.fish:
		var start=v.ship+Vector2(5,-9)
		var tip=start+v.aim*20+Vector2(0,-5)
		seg(start,tip,INK,3)
		seg(start,tip,GOLD)
		if not v.hook: seg(tip,tip+Vector2(0,7),PAPER)

func terrain():
	var s=v.s
	var base=Color(H.PALETTE[s.sea])
	var rim=Color(H.ACCENT[s.sea])
	var k=v.role()
	if v.dark(): base=base.darkened(.47)
	water(0,base.darkened(.18),base.lightened(.09))
	shoreline(base,rim,k)
	for i in 38:
		var p=Vector2((i*179+31)%650,(i*131+18)%360)
		var w=16+sin(clock+i)*8
		box(p.x,p.y,w,2,Color(rim,.15))
		if s.sea==5 or v.dark(): sparkle(p.x,p.y,Color(rim,.43))
	if v.weather()==1 and not v.room.env:
		for i in 27:
			var p=Vector2(fmod(i*113+clock*35,650),155+i*29%54)
			seg(p,p+Vector2(8,0),Color("dceef64d"))
			seg(p+Vector2(10,0),p+Vector2(7,-2),FADE)
	for i in 4:
		var u=Vector2.RIGHT.rotated(i*PI*.5).round()
		var open=s.map.links[s.node].any(func(j):return Atlas.direction(s.node,j)==u)
		var center=Atlas.entrance(u)
		if open:
			var p=center-u*(9+sin(clock*3)*3)
			if i==1 or i==3: p-=u*13
			for side in [-1,1]:
				seg(p,p-u*8+u.orthogonal()*side*7,GOLD,3)
				seg(p-u*7,p-u*15+u.orthogonal()*side*7,PAPER)
			if v.gate>=0: loop(p,10,TEAL)
	for p in v.rocks:
		rock(p)
		for j in 4:
			var q=p+Vector2(j*6-10,-9)
			seg(q,q+Vector2(j-2,-6-abs(sin(j+p.x))*7),rim,2)
	if k==3: landmark(Vector2(320,180),s.sea)
	if v.room.get("guiding",false):
		var q=v.guide_point()
		loop(q,18+sin(clock*6)*4,GOLD,2)
		species(q,2 if s.moon else 28)
		seg(v.ship,q,Color("f7bf5c82"))
	if v.env_here():
		if k==3 and s.sea==3 and not s.moon:
			dot(v.marker(),15,PAPER)
			for i in 6: box(244,220+i*5,32,1,base)
		if not s.env_used: sparkle(320,155,GOLD)
	if v.has_box() or k in [6,7] or (k==13 and not v.room.pools):
		box(290,169,60,22,INK)
		for i in 7: box(292+i*8,170,7,18,Color("a57453"))
		box(304,142,3,32,INK)
		if not v.room.used: poly([Vector2(307,142),Vector2(337,152),Vector2(307,159)],GOLD if k==7 else TEAL)
		if v.has_box(): species(Vector2(321,170),-1)
	for a in v.room.pools:
		if a.done or a.p.distance_to(v.ship)>v.visibility(): continue
		var p=a.p
		var heavy=H.tier(a.id)
		var c=FADE if heavy==0 else Color(H.ACCENT[s.sea])
		for j in 3:
			var t=fmod(clock*.62+j*.33,1)
			for h in range(0,16):
				var u=Vector2.RIGHT.rotated(TAU*h/16+clock*.4)
				var q=p+u*Vector2(1,.52)*(9+heavy*7+t*16)
				box(q.x,q.y,3,1,Color(c,1-t))
		for j in 4: dot(p+Vector2(sin(j*2.7+clock)*10,-fmod(clock*10+j*4,15)),1,PAPER)
		if heavy>0:
			var n=sin(clock*2)*9
			poly([p+Vector2(n-8,3),p+Vector2(n+3,-6-heavy*2),p+Vector2(n+7,3)],INK)
		if a.id==54: creature(p,31)
		if a.id==s.track or (0 in v.d.crew and v.d.seen[a.id]==0): sparkle(p.x,p.y-22,GOLD)

func draw_enemy(e):
	var p=e.p
	var u=Vector2.RIGHT.rotated(e.angle)
	var t=e.attack
	var swing=e.state=="swing"
	if swing or e.state=="tell":
		var length=[45,138,120,110,225,100,150,55][t]
		if e.king and t==0: length=55
		if not e.king and t==3: length=75
		if e.king and t==1: length=190 if e.id==52 else 150
		var q=p+u*length
		if t in [1,3,4,6]:
			for i in range(18):
				var a=p.lerp(q,i/18.0)
				if t in [3,4,6] and v.obstructed(p,a): break
				if swing and t==4: lightning(a,a+u*length/18.,RED)
				elif swing and t in [3,6]: seg(a,a+u*length/18.,RED,13)
				elif not swing and t==6: loop(a,3,RED)
				elif not swing: dot(a,2,RED)
		elif t in [0,7]:
			for i in 19:
				var r=u.rotated(-.8+.088*i)
				if swing: seg(p,p+r*length,RED,4)
				else: dot(p+r*length,2,RED)
		else:
			for j in range(-2,3): seg(p+u.rotated(j*.24)*15,p+u.rotated(j*.24)*29,RED,2)
	if e.king:
		if e.id==54: vessel(p,false)
		else: beast(e.id-48,clock*5,e.flash>0,p,1.22 if e.rage else 1.05)
	else:
		if e.id>=0:species(p,e.id,e.flash>0)
		else:creature(p,[2,13,10,4,3,5,0][e.kind],e.flash>0)
		meter(p.x-13,p.y-18,26,float(e.hp)/e.maxhp,RED)
	if e.lost>=0: seg(p+Vector2(-7,-7),p+Vector2(7,7),FADE,2)
	elif e.state=="rest":
		loop(p,23+sin(clock*10)*2,GOLD,2)
		sparkle(p.x,p.y-24,GOLD)
	elif e.state=="tell":
		dot(p+u*12,4,RED)
		box(p.x-1,p.y-30,3,7,GOLD)
		box(p.x-1,p.y-21,3,2,GOLD)

func draw_line_to(p,c):
	var prev=v.ship+Vector2(3,-9)
	for j in range(1,11):
		var q=(v.ship+Vector2(3,-9)).lerp(p,j*.1)
		q.y+=sin(j*PI*.1)*(1 if v.held else 6)
		seg(prev,q,INK,3)
		seg(prev,q,c)
		prev=q
	loop(p,4,GOLD,2)

func show_sea():
	terrain()
	var s=v.s
	var f=v.fish
	for a in v.effects:
		var c=TEAL if a.good else RED
		if a.kind==3:
			for j in 9: dot(a.p+Vector2.RIGHT.rotated(j*1.7)*a.r*.65,a.r*.33,Color("53fac540") if a.good else Color("100d403b"))
		elif a.kind==5:
			for j in range(-5,6):
				if not a.good and abs(j)<2: continue
				var p=a.p+a.v.normalized().orthogonal()*j*10
				seg(p,p+a.v.normalized().orthogonal()*10,c,6)
				box(p.x,p.y,5,2,PAPER)
		else:
			seg(a.p-a.v.normalized()*12,a.p,INK,7)
			seg(a.p-a.v.normalized()*10,a.p,c,5)
			dot(a.p,2,PAPER)
	for e in v.room.foes:
		draw_enemy(e)
		if e.get("mods",[]) and e.lost<0:
			label(v.TRAIT[e.mods[0]],e.p.x,e.p.y-32,GOLD,true)
	if v.dark():
		var r=v.visibility()
		for y in range(27,326,3):
			var half=sqrt(maxf(0,r*r-pow(y-v.ship.y,2)))
			box(0,y,maxf(0,v.ship.x-half),3,Color("060d1b"))
			box(v.ship.x+half,y,maxf(0,640-v.ship.x-half),3,Color("060d1b"))
		for e in v.room.foes:
			if e.p.distance_to(v.ship)>r:
				var pos=v.ship+v.ship.direction_to(e.p)*(r-8)
				sparkle(pos.x,pos.y,RED if e.state=="tell" else FADE)
		for a in v.effects:
			if not a.good and a.p.distance_to(v.ship)>r and a.kind!=3:dot(v.ship+v.ship.direction_to(a.p)*(r-6),3,RED)
		for j in s.map.links[s.node]:
			var u=Atlas.direction(s.node,j)
			var pos=Atlas.entrance(u)-u*17
			sparkle(pos.x,pos.y,GOLD)
	for a in s.bag:
		if not v.armed(a):continue
		for j in 10:
			var q=v.ship.lerp(a.p,j*.1)
			box(q.x-1,q.y-1,3,3,INK)
			box(q.x,q.y,2,2,TEAL)
		species(a.p,a.id,a.immune>.75)
		meter(a.p.x-13,a.p.y+13,26,float(a.hp)/a.max,TEAL)
		if a.mods:sparkle(a.p.x+12,a.p.y-8,GOLD)
	if v.pull:
		draw_line_to(v.pull.e.p,GOLD)
		loop(v.pull.e.p,14+maxf(0,100-v.pull.progress)*.24,GOLD,2)
		meter(213,273,214,clampf(v.pull.progress*.01,0,1),GOLD)
	if f:
		var p=f.p
		draw_line_to(p,GOLD)
		if f.stage in ["wait","bite"]:
			var hit=f.stage=="bite"
			dot(p,5,RED if hit else FADE)
			if hit: sparkle(p.x,p.y-10,PAPER)
		elif f.stage=="broken":
			species(p,f.id)
			loop(p,24,GOLD)
		elif f.surface and f.id<55: species(p,f.id)
		else:
			dot(p,6,INK)
			loop(p,11,FADE)
	if v.hook: draw_line_to(v.hook.p,TEAL)
	wake()
	if v.damage<=0 or int(clock*18)%3: vessel(v.ship,s.moon)
	if v.anchor: loop(v.ship,20,PAPER)
	if v.dash>0 or v.timers.has("shield"): loop(v.ship,23,TEAL,2)
	for a in v.fx:
		if a.kind=="inherit":
			var radius=(.4-a.life)*[70,105,155][a.n]
			if a.n==0:
				for j in 14: dot(a.start.lerp(a.p,j/13.),2,TEAL)
			else: loop(a.p,radius,GOLD if a.n==1 else TEAL,3)
			label(v.INHERIT[a.n],a.p.x,a.p.y-18-radius*.4,GOLD,true)
		elif a.kind=="false_eye": beast(3,clock,false,a.p,.75)
		elif a.kind=="arc": lightning(a.start,a.p,TEAL)
		else:
			var c=RED if a.kind=="hurt" else (GOLD if a.kind=="gold" else TEAL)
			loop(a.p,(.4-a.life)*48,c)
			if a.n: label(str(a.n),a.p.x,a.p.y-18-(.4-a.life)*28,PAPER,true)
	if v.damage>.15:
		if home.opt.flash: draw_rect(Rect2(2,2,636,356),RED,false,5)
		label(v.damage_log,v.ship.x,v.ship.y-27,RED,true)
	if not f:
		loop(pointer,6,PAPER)
		var a=v.nearest(pointer)
		if a and not v.room.foes: loop(a.p,17,GOLD)
		if v.aiming_bait and not v.room.foes:
			for candidate in v.room.pools:
				if candidate.done or v.ship.distance_to(candidate.p)>minf(235,v.visibility()): continue
				if H.accepts(candidate.id,v.active_id()):
					loop(candidate.p,21,TEAL,2)
					sparkle(candidate.p.x+22,candidate.p.y-12,TEAL)
	box(0,0,640,27,INK)
	for i in s.maxhp: box(10+i*10,8,8,11,(RED if s.hp<3 else Color("ff9368")) if s.hp>i else DEEP)
	label("潮",103,18,FADE)
	for i in 3:
		var p=Vector2(128+13*i,14)
		dot(p,5,TEAL if i<s.tide else DEEP)
		if i<s.tide: box(p.x-2,11,2,2,PAPER)
	label(str(s.floor)+" / "+H.SEA[s.sea]+"  ·  "+["平潮","侧流","薄雾"][v.weather()],185,18,GOLD)
	label("普饵 %d   舱 %d/%d   金 %d"%( [s.bait,s.bag.size(),s.cap,s.earn]),395,18)
	label("Tab 海图",566,18,TEAL)
	box(552,32,82,80,Color("101d32d5"))
	atlas_at(563,44,19)
	for e in v.room.foes:
		if e.king:
			meter(175,40,290,float(e.hp)/e.maxhp,RED)
			label(H.NAMES[e.id],320,61,PAPER,true)
	var txt=""
	if f:
		match f.stage:
			"wait": txt="等鱼漂下沉…"
			"bite": txt="咬住了！再按左键提竿"
			"broken": txt="左键收服  /  E 放弃捕获，直接领奖"
			"fight":
				var k=H.PATTERNS[f.pattern][f.step][0]
				txt=["外冲 · 松手","回游 · 按住收线","盘旋 · 看张力","歇息 · 收线"][k]
				if f.T>82: txt="线绷紧了 · 松开"
				if f.T<18: txt="快要跑了 · 按住"
				if f.wear>.05: txt="磨线 · 横移绕开礁角"
				if f.surface and f.tier>0: txt+="    X 脱钩"
				box(209,268,222,25,INK)
				box(220,274,200,7,Color("884150"))
				box(256,274,128,7,Color("267f75"))
				box(218+2*f.T,271,4,13,PAPER)
				meter(220,285,200,f.P*.01,GOLD)
	elif v.room.foes:
		txt="按住左键挥钩 · 躲开攻击后右键钩金环"
		if v.target(pointer): txt="对准金环按住右键，向后拉"
	elif v.role() in [3,6,7,13,9] or v.has_box(): txt=v.room_hint()
	elif v.nearest(pointer): txt="背鳍 · 破水后有追兵" if H.tier(v.nearest(pointer).id)>0 else "浅纹 · 左键抛竿，等漂沉再提竿"
	else: txt="WASD 驶向金色浪口   ·   B 查看装备"
	if v.ttl>0 and (not f or v.halt>0): txt=v.msg
	if v.room.get("guiding",false): txt="跟随金色光点"
	if v.gate>=0 and v.room.foes: txt="清场后才能离开"
	if v.pull:txt="现在松开右键！" if v.pull.ready>0 else "按住右键，向后拉  ·  金环合上再松开"
	var w=minf(620,FONT.get_string_size(txt,0,-1,12).x+22)
	box(320-w/2,299,w,21,Color("101d32ed"))
	label(txt,320,314,PAPER,true)
	box(0,326,640,34,INK)
	var b=v.bait()
	var name_bait=H.NAMES[b.id] if b else {-1:"普通饵",-2:"血饵  −1",-3:"空钩",-4:"月影"}.get(s.bait_kind,"普通饵")
	label("F  "+name_bait,12,348,GOLD)
	label("I  鱼链",139,348,PAPER)
	var j=0
	for a in s.bag:
		if v.armed(a):
			species(Vector2(214+j*57,342),a.id)
			label(str(a.hp),232+j*57,348,TEAL)
			j+=1
	label("1 锚 ×"+str(s.anchors),340,348,FADE)
	label("B 装备 "+str(s.gear.size()),436,348)
	label("夺取 "+str(s.traits.size()),555,348,TEAL)
	if s.bait_kind!=-1 and not f:label("下次抛竿 · "+name_bait,12,46,GOLD)
	if v.intro>=0:
		box(0,130,640,83,Color("0c162ce0"))
		label(H.INTRO[v.intro],320,169,GOLD,true)
		label("空格跳过",320,190,FADE,true)
