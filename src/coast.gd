extends Node2D

const INK=Color("101d32")
const DEEP=Color("162c42")
const TEAL=Color("63e3c6")
const PAPER=Color("fff0c7")
const GOLD=Color("ffc76a")
const FADE=Color("a3c8cc")
const RED=Color("ff8467")
const FONT=preload("res://art/font/fusion-pixel-12px-proportional-zh_hans.ttf")
var clock=0.0

func box(x,y,w,h,c):
	draw_rect(Rect2(round(x),round(y),round(w),round(h)),c)

func dot(p,r,c):
	draw_circle(p.round(),r,c)

func seg(a,b,c,w=1):
	draw_line(a.round(),b.round(),c,w)

func loop(p,r,c,w=1):
	draw_arc(p.round(),maxf(1,r),0,TAU,40,c,w)

func poly(a,c):
	draw_colored_polygon(PackedVector2Array(a),c)

const Words=preload("words.gd")
var english=false
var font_size=12
var cache_words={}
func local(s):
	if not english: return s
	if cache_words.has(s): return cache_words[s]
	var out=s
	if Words.EN.has(s): out=Words.EN[s]
	else:
		for key in Words.EN:
			if key in out: out=out.replace(key,Words.EN[key])
	if cache_words.size()>2048: cache_words.clear()
	cache_words[s]=out
	return out

func label(s,x,y,c=PAPER,center=false,size=12):
	s=local(s)
	if size==12 and s.length()<11: size=font_size
	if english and size>12 and s.length()>12: size=16
	if english and size==12 and s.length()>22: size=10
	var w=FONT.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	draw_string(FONT,Vector2(round(x-w*.5 if center else x),round(y)),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)

func sparkle(x,y,c):
	box(x-2,y,5,1,c)
	box(x,y-2,1,5,c)

func water(start,a,b):
	box(0,start,640,360-start,a)
	for i in 260:
		var x=fmod(i*73+clock*(2+i%6),660)-12
		var y=start+int(i*89.7)%(360-start)
		box(x,y,3+i%13,1,b if i%4 else Color("ffffff14"))
		if i%13==0: box(x+3,y+2,6,1,b)

func rock(p,r=18):
	dot(p+Vector2(0,4),r+3,Color("227381"))
	seg(p+Vector2(-r,14),p+Vector2(r,14),FADE)
	var k=float(r)/18
	poly([p+Vector2(-19,11)*k,p+Vector2(-14,-6)*k,p+Vector2(-2,-20)*k,p+Vector2(10,-16)*k,p+Vector2(19,10)*k,p+Vector2(2,15)*k],INK)
	poly([p+Vector2(-16,6)*k,p+Vector2(-12,-5)*k,p+Vector2(-2,-18)*k,p+Vector2(9,-14)*k,p+Vector2(1,-5)*k,p+Vector2(-3,6)*k],Color("53838a"))
	seg(p+Vector2(-12,-5)*k,p+Vector2(-2,-18)*k,FADE,2)
	seg(p+Vector2(3,-4)*k,p+Vector2(10,-12)*k,Color("2a505f"),4)

func cat(p,col):
	var x=p.x
	var y=p.y
	box(x-6,y-8,12,9,INK)
	box(x-5,y-7,10,7,col)
	for dx in [-5,3]:
		box(x+dx,y-10,3,4,col)
		box(x+dx+1,y-5,1,2,INK)
	box(x-1,y-3,2,1,INK)
	box(x-4,y,8,5,col)
	box(x+4,y+2,5,2,col)
	box(x+8,y+sin(clock*3),2,4,col)

func vessel(p,lit=false):
	p=p.round()
	var x=p.x
	var y=p.y
	box(x-19,y+7,38,3,Color("8acdc9"))
	box(x-13,y+11,21,1,FADE)
	box(x-10,y-12,17,14,INK)
	box(x-8,y-10,14,10,Color("e8af64"))
	box(x-5,y-9,9,6,DEEP)
	box(x-3,y-20,2,10,INK)
	box(x-2,y-20,10,4,RED)
	box(x-13,y-14,24,3,Color("da563e"))
	cat(Vector2(x+9,y-3),PAPER)
	for i in 9:
		box(x-18+i,y+i,38-i*2,1,INK)
		if i<6: box(x-16+i,y+i,34-i*2,1,RED if i<2 else Color("963846"))
	box(x-19,y-1,40,2,PAPER)
	if lit: sparkle(x-8,y-7,GOLD)

func small(p,i,glow=false):
	var col=[Color("88e4e4"),GOLD,RED,Color("9ee454"),Color("d88ce4"),Color("64bffc"),PAPER, GOLD][i]
	if glow: col=PAPER
	var x=round(p.x)
	var y=round(p.y)
	if i==2:
		for s in [-1,1]:
			for k in 3: seg(p+Vector2(s*5,k*2),p+Vector2(s*(10+k),k*3+2),col,2)
			dot(p+Vector2(s*11,-5),4,col)
			box(x+s*11-1,y-10,2,4,INK)
	elif i==4:
		for k in 5:
			seg(p+Vector2(k*4-8,1),p+Vector2(k*5-9+sin(clock*6+k)*3,10),col,3)
	elif i==3:
		for k in 14: dot(p+Vector2(8-k*1.9,sin(clock*5+k*.5)*4),4-k*.16,col)
	else:
		poly([p+Vector2(-5,0),p+Vector2(-14,6),p+Vector2(-14,-6)],col)
		box(x-7,y-4,13,9,col)
	var r=10 if i==5 else (8 if i==4 else 6)
	dot(p+Vector2(2,0),r+1,INK)
	dot(p+Vector2(2,0),r,col)
	box(x+3,y-3,3,4,INK)
	box(x+4,y-3,1,1,PAPER)
	box(x-3,y+3,7,1,PAPER)
	if i==5:
		box(x-12,y-4,14,10,col)
		box(x-4,y-15,2,6,FADE)
		box(x-7,y-17,8,2,PAPER)

func hut(x,y,w,tall,roof):
	var top=y-tall
	box(x-2,top,w+4,tall+2,INK)
	box(x,top,w,tall,Color("65394a"))
	for k in range(0,w,5): box(x+k,top,2,tall,Color("87474a"))
	box(x+w*.67,top-24,8,21,INK)
	for k in 5:
		dot(Vector2(x+w*.67+k*4,top-28-k*5+sin(clock+k)*2),3+k,Color("ffe8cb26"))
	for j in 22:
		var left=x-5+j*.8
		box(left,top-j,w+10-j*1.6,1,roof if j%4 else Color("803547"))
	box(x-6,top,w+12,4,INK)
	box(x+12,top-22,w-24,2,GOLD)
	for i in range(6,w-12,18):
		box(x+i,top+10,12,17,INK)
		box(x+i+2,top+12,8,12,GOLD)
		box(x+i+5,top+12,2,12,Color("a35144"))
		box(x+i,top+17,11,2,INK)
	box(x+w-19,y-23,15,23,INK)
	box(x+w-15,y-20,7,7,GOLD)

func harbor(dark):
	var sky=[Color("293356"),Color("734c70"),Color("c66569"),Color("fc9b65"),Color("ffdb88")]
	if dark: sky=[Color("091729"),Color("142344"),Color("253961"),Color("375073"),Color("546485")]
	for y in range(0,198,2):
		var t=y/52.0
		box(0,y,640,2,sky[int(t)].lerp(sky[int(t)+1],fmod(t,1)))
	for k in 54:
		box((k*171)%640,36+(k*43)%92,1,1,PAPER)
	if not dark:
		dot(Vector2(378,112),48,Color("ffdb7933"))
		dot(Vector2(378,112),35,Color("ffe49c"))
	for k in 48:
		var x=fmod(k*133+clock*2,720)-80
		var y=54+(k*71)%92
		box(x,y,16+k%48,2+k%4,Color("fdb29238"))
	for layer in 2:
		for x in range(0,640,3):
			var y=148+layer*28+sin(x*.033+layer*4)*14+sin(x*.113)*4+sin(x*.018)*13
			box(x,y,3,202-y,Color("895269") if layer==0 and not dark else Color("383856"))
	for k in 6:
		var p=Vector2(260+k*22+sin(clock*.31+k)*25,86+cos(k*4+clock*.5)*9)
		for side in [-1,1]: seg(p,p+Vector2(side*4,-2+sin(clock*3+k)*2),INK)
	water(192,Color("18405a"),Color("29627a"))
	for k in 74:
		var w=5+k%24
		box(377+sin(k*31+clock*1.5)*(24+k*.5)-w/2,193+2*k,w,1,Color("e2936b88") if not dark else Color("517ba488"))
	for x in range(0,270,7):
		var y=180-26*sin(x*.012)-10*cos(x*.025)
		box(x,y,8,204-y,DEEP)
	for x in [29,51,139,160,222,265,460,614]:
		var y=163+int(x)%21
		for k in 24:
			box(x-k*.5,y-49+k*2,k+1,3,INK)
	poly([Vector2(51,182),Vector2(69,145),Vector2(111,143),Vector2(134,181)],DEEP)
	for k in 5: box(69-k*3,148+k*3,47+k*6,3,Color("593950"))
	for i in 71:
		var s=i*.084
		box(83-s,81+i,20+2*s,1,Color("f4c18b") if i<24 or i>42 else RED)
		box(83-s,81+i,7+s,1,Color("472e45"))
	box(76,79,34,5,INK)
	box(81,62,24,17,INK)
	box(84,65,18,12,GOLD)
	box(89,65,2,12,INK)
	poly([Vector2(75,63),Vector2(93,49),Vector2(111,63)],INK)
	poly([Vector2(93,70),Vector2(285,87+sin(clock)*18),Vector2(285,106+sin(clock)*18)],Color("ffde8044"))
	dot(Vector2(95,71),14,Color("ffdc7844"))
	hut(141,201,83,48,Color("c55645"))
	hut(467,205,74,45,Color("427879"))
	hut(530,209,90,66,Color("c05243"))
	for x in range(0,640,22):
		if x>266 and x<438: continue
		box(x,200,21,10,Color("875053"))
		box(x,200,21,2,Color("d49768"))
		box(x,210,22,6,INK)
		if x%44==0:
			box(x,188,7,46,INK)
			box(x,188,7,3,Color("df9360"))
			box(x,236,12,2,Color("5e7993"))
	for i in 7:
		var x=24+i*32
		box(x,218,2,5,Color("ffc67685"))
		box(x-4,225+sin(clock+i)*2,9,1,Color("ffca7355"))
	for i in 3: cat(Vector2(485+i*21,196),[PAPER,GOLD,FADE][i])
	for i in 9: box(156,215+i*4,27,3,Color("92595a"))
	for i in 12:
		var x=118+i*13
		box(x,246,13,15,Color("794148"))
		box(x,246,12,3,Color("bc7054"))
		box(x,261,13,6,INK)
	for x in [118,248]:
		box(x,233,9,51,INK)
		box(x,232,9,3,GOLD)
	vessel(Vector2(319,244+sin(clock*2)*2),true)
	seg(Vector2(253,239),Vector2(301,244+sin(clock*2)*2),PAPER)
func creature(p,i,glow=false):
	if i<7:
		small(p,i,glow)
		return
	if i==31:
		draw_set_transform(p,0,Vector2(.55,-.55))
		vessel(Vector2.ZERO,true)
		draw_set_transform(Vector2.ZERO)
		return
	if i>=25:
		beast(i-25,0,glow,p,.45)
		draw_set_transform(Vector2.ZERO)
		return
	var palette=["96ca77","e66c5e","ffb54e","ff8151","42e4d2","94b8ff","a2b9da","fff1b3","ab82de","8cc5eb","7dd8fa","94e0f4","5e95f1","ccf5fc","ffa774","f45453","a397fa","958bd9"]
	var c=PAPER if glow else Color(palette[i-7])
	if i in [8,14]:
		for j in 5: seg(p+Vector2(0,6),p+Vector2.RIGHT.rotated(3.85+j*.43)*10,c,3)
		dot(p,3,PAPER)
	elif i in [12,20]:
		for side in [-1,1]:
			poly([p+Vector2(0,-6),p+Vector2(14*side,-1+3*sin(clock*4)),p+Vector2(0,6)],c)
		seg(p,p+Vector2(-4,13),c,2)
		dot(p,3,DEEP)
	elif i in [10,17]:
		for j in 9: seg(p,p+Vector2.RIGHT.rotated(j*TAU/9)*10,c,2)
		dot(p,7,c)
		dot(p+Vector2(3,-2),2,INK)
	else:
		small(p, [0,0,0,0,1,0,0,0,4,0,0,2,0,0,3,2,3,5][i-7],glow)
		box(p.x-5,p.y-4,7,4,c)
		if i in [9,13,19,24]: poly([p+Vector2(-7,-4),p+Vector2(-4,-12),p+Vector2(2,-4)],c)
		if i==19: seg(p,p+Vector2(16,0),PAPER,2)
		if i in [11,16,21,23]: sparkle(p.x+6,p.y-8,GOLD)
		if i==16: seg(p,p+Vector2(6,-8),c)

func beast(i,pulse,flash,origin,scale_v=1.0):
	pulse=sin(pulse)
	var c=Color(["dd6554","e08048","558be2","ab6ac0","68b6cd","5871be"][i])
	if flash: c=PAPER
	var rim=c.lightened(.44)
	var dark=c.darkened(.47)
	var wave=sin(clock*4)*3
	for side in [-1,1]:
		draw_set_transform(origin,0,Vector2(side,1)*scale_v)
		match i:
			0:
				for k in 3:
					seg(Vector2(9,1),Vector2(28-k*3,7+k*4+wave),dark,4)
				dot(Vector2(27,-6-pulse*5),10,c)
				seg(Vector2(25,-6-pulse*5),Vector2(29,-17-pulse*5),INK,4)
			1:
				for k in 6:
					var v=Vector2.UP.rotated(k*.52)
					seg(v*13,v*(26+pulse*6),dark,5)
					seg(v*17,v*(28+pulse*6),GOLD,2)
			2:
				poly([Vector2(5,-17),Vector2(41,-10+wave),Vector2(20,13),Vector2(3,19)],dark)
				seg(Vector2(5,-15),Vector2(39,-9+wave),rim,3)
				seg(Vector2(12,-2),Vector2(26,-4+wave),GOLD,2)
			3:
				for k in 4:
					var elbow=Vector2(7+k*5,18-k*3+wave)
					seg(Vector2(5,0),elbow,dark,6)
					seg(elbow,elbow+Vector2(k*2+2,10+sin(clock*4+k)*6),c,4)
			4:
				poly([Vector2(5,-6),Vector2(30,-26+wave),Vector2(24,10),Vector2(5,16)],c)
				seg(Vector2(18,8),Vector2(29,-25+wave),rim,2)
			5:
				poly([Vector2(9,-9),Vector2(38,2+wave),Vector2(28,17),Vector2(4,9)],dark)
				seg(Vector2(8,-6),Vector2(34,4+wave),TEAL,3)
				for k in 3: dot(Vector2(24-k*5,k*3),1,PAPER)
	draw_set_transform(origin,0,Vector2.ONE*scale_v)
	match i:
		0:
			box(-20,-12,40,24,INK)
			box(-18,-11,36,20,c)
			for k in 4: box(-15+k*8,-15,5,5,rim)
			for s in [-1,1]:
				box(s*11-4,-6,8,10,dark)
				box(s*11-2,-4,4,4,GOLD)
				seg(Vector2(s*17,4),Vector2(s*6,8),rim,2)
			box(-6,-2,12,11,dark)
			box(-3,0,6,6,PAPER)
		1:
			dot(Vector2.ZERO,18,INK)
			dot(Vector2.ZERO,16,c)
			for k in 11: dot(Vector2.RIGHT.rotated(k*.57)*13,2,dark)
			dot(Vector2.ZERO,10,dark)
			dot(Vector2.ZERO,7,GOLD)
			box(-2,-6,4,12,INK)
			box(-1,-4,2,3,PAPER)
		2:
			poly([Vector2(-15,-14),Vector2(0,-22),Vector2(15,-14),Vector2(10,8),Vector2(0,25),Vector2(-11,8)],c)
			for s in [-1,1]:
				seg(Vector2(0,3),Vector2(s*15,-8),INK,6)
				seg(Vector2(s*4,1),Vector2(s*12,-6),GOLD,2)
				seg(Vector2(s*5,-13),Vector2(s*10,-16),rim,2)
				seg(Vector2(s*4,16),Vector2(s*8,25+wave),TEAL,2)
			sparkle(0,-11,PAPER)
		3:
			dot(Vector2(0,-7),18,INK)
			dot(Vector2(0,-8),16,c)
			for k in 5:
				var p=Vector2((k-2)*7,1-abs(k-2)*4)
				dot(p,5,INK)
				dot(p,3,PAPER)
				dot(p,2,dark)
			for k in 3: box(-7+k*5,-20-k%2*3,3,5,GOLD)
			poly([Vector2(-6,6),Vector2(6,6),Vector2(1,16)],GOLD)
		4:
			poly([Vector2(-19,-7),Vector2(0,-16),Vector2(19,-7),Vector2(10,20),Vector2(-9,20)],c)
			poly([Vector2(-7,-6),Vector2(0,-36),Vector2(6,-6)],PAPER)
			for s in [-1,1]:
				seg(Vector2(s*12,-6),Vector2(s*8,6),dark,5)
				dot(Vector2(s*10,0),2,RED)
				seg(Vector2(s*6,16),Vector2(s*10,23),PAPER,3)
			box(-7,9,14,4,INK)
		5:
			dot(Vector2.ZERO,25,INK)
			dot(Vector2(0,-1),23,c)
			dot(Vector2(0,3),19,dark)
			for j in 7: box(j*4-13,8,2,10-abs(3-j),rim)
			for s in [-1,1]:
				dot(Vector2(s*17,-4),5,INK)
				seg(Vector2(s*19,-5),Vector2(s*14,-3),GOLD,2)
			seg(Vector2(-17,3),Vector2(17,3),INK,3)
			for j in 4: sparkle(j*6-9,-13+cos(clock+j)*3,PAPER)
			dot(Vector2(0,-4),5,TEAL)
			dot(Vector2(2,-6),4,dark)
	draw_set_transform(Vector2.ZERO)
