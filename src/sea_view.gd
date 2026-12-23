extends "coast.gd"

func show_sea(v):
	var d=v.h.d
	var a=[Color("165966"),Color("344562"),Color("1b3855"),Color("243255")][v.h.visit]
	if d.moon: a=Color("0d2036")
	water(0,a,a.lightened(.067))
	for k in 19:
		var p=Vector2(k*141%640,k*77%360)
		for j in 5: box(p.x+sin(clock+j)*2,p.y-j*3,2,3,Color("72ca9822"))
	if v.h.visit==0:
		for k in 28:
			var x=3+k%7*5+(595 if k>=14 else 0)
			var y=164+sin(k*23)*11+floor(k/7.0)*18
			seg(Vector2(x,y),Vector2(x+sin(clock+k)*4,y-22+k%8),Color("51a28a"),2)
			box(x+sin(clock+k)*4,y-25+k%8,2,6,Color("e0955e"))
	if v.h.visit==2:
		for i in 45:
			var p=Vector2(fmod(i*137-clock*40+64000,640),fmod(i*147+clock*130,360))
			seg(p,p+Vector2(-2,6),Color("b4e6ff70"))
	if v.shoal>0:
		for i in 8:
			var t=fmod(3-v.shoal+i*.18,1.1)
			var p=Vector2(40+i*72+t*38,191+cos(i*3)*58-25*sin(t*2.85))
			if t<1: seg(p,p+Vector2(7,-5*cos(t*2.85)),TEAL,3)
	if v.lantern>0:
		for i in 10:
			var p=v.ship+Vector2.RIGHT.rotated(i*1.8+clock)*float(24+i*2)
			dot(p,3,Color("ffdf7950"))
			dot(p,1,GOLD)
	for p in v.rocks: rock(p)
	if not d.moon and not d.mirror:
		dot(v.MOON,13,PAPER)
		dot(v.MOON+Vector2(-5,-4),11,a)
		for i in 4: box(305+sin(clock+i)*4,78+i*3,15-i*2,1,GOLD)
		if v.quiet(): label("右键 · 月影",311,103,GOLD,true)
	if d.place==v.h.visit:
		box(70,258,20,13,GOLD)
		box(70,262,20,3,INK)
		label("E 打捞",80,252,GOLD,true)
	for s in v.pools:
		if s.done: continue
		if not v.visible_pool(s):
			dot(s.pos,2,FADE)
			continue
		var light=v.calm(s.id)
		var c=GOLD if light and (2 in v.h.pack or v.lantern>0) else (TEAL if light else Color("ffad82"))
		if s.id==6: c=PAPER
		for j in 3:
			var rad=fmod(clock*9+j*8+s.pos.x,24)
			draw_set_transform(s.pos,0,Vector2(1,.45))
			draw_arc(Vector2.ZERO,maxf(rad,1),.4+j,5.7+j,24,Color(c,1-rad/28))
			draw_set_transform(Vector2.ZERO)
		for j in 3:
			var p=s.pos+Vector2((j-1)*7,sin(clock*3+j)*3)
			if light: dot(p,2,c)
			else: poly([p+Vector2(-4,2),p+Vector2(3,-6),p+Vector2(4,2)],c)
		if s.pos.distance_to(v.aim)<34: loop(s.pos,24,GOLD)
	for e in v.foes:
		var m=0 if e.spent else e.id
		if e.state=="tell":
			var t=1.05-e.time
			if m==3:
				loop(e.target,35,RED,2)
				loop(e.target,35*(1-t/1.05),GOLD)
				for k in 3: sparkle(e.target.x+12*k-12,e.target.y-48+sin(clock*13+k)*5,GOLD)
			elif m>=4:
				loop(e.pos,12+t*21,RED,2)
				loop(e.pos,18+t*21,RED)
			else:
				for j in 6:
					var p=e.pos+e.dir*(19+j*31+fmod(clock*50,18))
					for s in [-1,1]: seg(p,p-e.dir.rotated(s*.65)*7,RED,2)
		elif e.state=="attack":
			if m==3:
				var p=e.target
				for j in 6:
					var q=p+Vector2(sin(clock*55+j)*14,-18)
					seg(p,q,GOLD,4)
					seg(p,q,PAPER,2)
					p=q
				loop(e.target,35,RED,3)
			elif m>=4:
				var r=(1.2-e.time)*185
				loop(e.pos,r,RED,5)
				loop(e.pos,r+4,PAPER,2)
			else: seg(e.pos,e.pos-e.dir*30,RED,5)
		creature(e.pos,e.id,e.glow>0)
		box(e.pos.x-12,e.pos.y-17,24,3,INK)
		box(e.pos.x-12,e.pos.y-17,24.0*e.hp/e.max,2,RED)
		if e.state=="rest" and not e.spent and not v.fish:
			loop(e.pos,18,GOLD)
			label("右键夺"+v.POWERS[e.id-2],clamp(e.pos.x,40,600),e.pos.y+28,GOLD,true)
		elif e.spent: label("失能",e.pos.x,e.pos.y+22,FADE,true)
	for l in v.lines:
		seg(v.ship,l.p,TEAL)
		loop(l.p,4,GOLD,2)
	for b in v.bursts:
		for k in 9: dot(b[0]+Vector2.RIGHT.rotated(k*.7)*(1-b[1]*4)*24,2,GOLD)
	vessel(v.ship,v.guard>0)
	if v.guard>0: loop(v.ship,23,TEAL)
	if v.flash>0:
		draw_rect(Rect2(3,3,634,354),RED,false,6)
		label("受击",v.ship.x,v.ship.y-26,RED,true)
	if v.fish:
		var f=v.fish
		seg(v.ship,f.pos,INK,3)
		seg(v.ship,f.pos,RED if abs(f.tension-.5)>.31 else GOLD)
		loop(f.pos,16+sin(clock*5)*3,TEAL)
		if f.surface:
			if f.id==7: sparkle(f.pos.x,f.pos.y,GOLD)
			else: creature(f.pos,f.id)
		else: dot(f.pos,4,RED)
		var hint="咬钩…" if f.beat<0 else ("外冲  松开" if f.out else "回游  按住")
		var x=clamp(f.pos.x,46,594)
		box(x-40,f.pos.y-37,80,17,INK)
		label(hint,x,f.pos.y-24,GOLD if f.out else TEAL,true)
	box(0,0,640,33,INK)
	label(v.h.WATERS[v.h.visit][0],12,21,GOLD)
	label("船体 %d/%d   饵 %d   潮能 %d/3"%[v.hp,v.max_hp,v.bait,v.tide],79,21,RED if v.hp<=2 else PAPER)
	label("鱼舱 %d/%d"%[v.cargo.size(),v.limit],313,21)
	label("Q "+v.POWERS[v.power]+" ×"+str(v.charges) if v.power>=0 else "空竿可夺招",410,21,TEAL)
	box(0,309,640,51,INK)
	if v.fish:
		var f=v.fish
		label("收线",13,329)
		label("张力",13,347)
		for k in 2: box(52,320+k*18,182,7,Color("304859"))
		box(52,320,182*f.progress,7,TEAL)
		for x in [52,211]: box(x,338,23,7,Color("b04c4f"))
		box(52+f.tension*179,335,3,13,GOLD)
		label("水下未知" if not f.surface else ("月影" if f.id==7 else v.h.FISH[f.id][0]+"  %d cm"%f.cm),249,330,GOLD)
		label("回游按住左键，外冲松开",249,348)
		label("X 脱钩 · 猎物将反扑" if f.surface and not v.calm(f.id) and f.id!=7 else "X 放弃本次钓获",482,337,RED)
	else:
		label("WASD 航行   空格闪避   左键挥钩   右键夺招" if v.foes else "WASD 航行    点击水纹抛竿    R 最近水纹    E 打捞",14,329)
		label("Tab 换鱼   F "+("消耗鱼获" if v.foes else "用鱼作饵")+"   Esc 帮助",14,348,FADE)
		if v.cargo:
			var id=v.cargo[v.slot]
			creature(Vector2(403,335),id)
			label(v.h.FISH[id][0],425,329,GOLD)
			label(v.h.FISH[id][3],425,347,FADE)
		else: label("完整收鱼后可用作武器或大饵",420,339,FADE)
	if v.timer>0 and not v.fish:
		box(112,281,416,23,INK)
		label(v.notice,320,297,GOLD,true)
