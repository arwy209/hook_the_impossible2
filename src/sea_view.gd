extends "coast.gd"

func show_sea(v):
	var d=v.h.d
	var a=[Color("165966"),Color("344562"),Color("1b3855"),Color("243255"),Color("275775"),Color("241d49")][v.h.visit]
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
	for z in v.surges:
		loop(z[0],44,RED,2)
		loop(z[0],44*z[1]/1.3,GOLD,2)
		sparkle(z[0].x,z[0].y,GOLD)
	if v.reflection() and v.quiet():
		var p=v.shadow_pos()
		draw_set_transform(p,0,Vector2(1,-.75))
		vessel(Vector2.ZERO)
		draw_set_transform(Vector2.ZERO)
		box(p.x-21,p.y-12,43,31,Color("386a98aa"))
		sparkle(p.x,p.y,GOLD)
		label("右键 · 倒影",clamp(p.x+60,64,592),p.y+5,GOLD,true)
	for b in v.spines:
		if b.get("warning",0)>0:
			for j in 5: dot(b.pos+b.v.normalized()*(35+18*j),2,GOLD)
			continue
		seg(b.pos,b.pos-b.v.normalized()*11,RED,4)
		dot(b.pos,2,PAPER)
	for e in v.foes:
		var m=e.move
		if e.state=="tell":
			var t=1-e.time/e.wind
			if m==3:
				for p in e.zones:
					loop(p,35,RED,2)
					loop(p,35*(1-t),GOLD)
					for k in 3: sparkle(p.x+12*k-12,p.y-41+sin(clock*13+k)*5,GOLD)
			elif m in [4,5]:
				loop(e.pos,19+t*21,RED,2)
				loop(e.pos,24+t*21,RED)
				for k in 19:
					var ray=Vector2.RIGHT.rotated(k*.331)
					seg(e.pos+ray*(92-47*t),e.pos+ray*(78-47*t),FADE,2)
			elif m==6:
				var count=11 if e.king else 5
				for k in count:
					var dir=e.dir.rotated((k-(count-1)*.5)*.23)
					seg(e.pos+dir*25,e.pos+dir*(40+t*24),RED,2)
			else:
				for j in (13 if m==7 else 7):
					var p=e.pos+e.dir*(19+j*31+fmod(clock*50,18))
					for side in [-1,1]: seg(p,p-e.dir.rotated(side*.65)*7,RED,2)
		elif e.state=="attack":
			if m==3:
				for z in e.zones:
					var p=z
					for j in 7:
						var q=p+Vector2(sin(clock*55+j)*14,-18)
						seg(p,q,GOLD,5)
						seg(p,q,PAPER,2)
						p=q
					loop(z,35,RED,3)
			elif m in [4,5]:
				var r=(1.3-e.time)*204
				loop(e.pos,r,RED,5)
				loop(e.pos,r+4,PAPER,2)
				if e.rage and r>82: loop(e.pos,r-82,RED,5)
			else: seg(e.pos,e.pos-e.dir*30,RED,5)
		if e.king:
			if v.shadow:
				draw_set_transform(e.pos,0,Vector2(1.45,-1.45))
				vessel(Vector2.ZERO,true)
				draw_set_transform(Vector2.ZERO)
				loop(e.pos,29,RED if e.glow<=0 else PAPER,2)
			else: beast(v.h.visit,1 if e.state=="tell" else 0,e.glow>0,e.pos)
		else:
			creature(e.pos,[0,0,2,3,4,5,10,19][e.id],e.glow>0)
			box(e.pos.x-12,e.pos.y-17,24,3,INK)
			box(e.pos.x-12,e.pos.y-17,24.0*e.hp/e.max,2,RED)
		if e.state=="rest" and not e.spent and m>=2 and not v.fish:
			loop(e.pos,33 if e.king else 18,GOLD)
			label("右键夺"+v.POWERS[m-2],clamp(e.pos.x,40,600),minf(301,e.pos.y+32),GOLD,true)
		elif e.state=="stun" or e.crash: sparkle(e.pos.x,e.pos.y-24,GOLD)
		elif e.slow>0: loop(e.pos,17,TEAL)
	for l in v.lines:
		seg(v.ship,l.p,TEAL)
		loop(l.p,4,GOLD,2)
	for b in v.bursts:
		for k in 9: dot(b[0]+Vector2.RIGHT.rotated(k*.7)*(1-b[1]*4)*24,2,GOLD)
	vessel(v.ship,v.guard>0)
	if v.guard>0: loop(v.ship,23,TEAL)
	if v.flash>0:
		draw_rect(Rect2(3,3,634,354),RED,false,6)
		label(v.trauma,clamp(v.ship.x,42,592),maxf(65,v.ship.y-26),RED,true)
	if v.fish:
		var f=v.fish
		seg(v.ship,f.pos,INK,3)
		seg(v.ship,f.pos,RED if abs(f.tension-.5)>.31 else GOLD)
		loop(f.pos,16+sin(clock*5)*3,TEAL)
		if f.surface:
			if f.id==v.MOON_ID: sparkle(f.pos.x,f.pos.y,GOLD)
			elif v.shadow: creature(f.pos,31)
			elif v.boss: beast(v.h.visit,0,false,f.pos,.8)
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
		label("水下未知" if not f.surface else ("月影" if f.id==v.MOON_ID else v.h.FISH[f.id][0]+"  %d cm"%f.cm),249,330,GOLD)
		label("回游按住左键，外冲松开",249,348)
		label("X 脱钩 · 猎物将反扑" if f.surface and not v.calm(f.id) and f.id!=v.MOON_ID else "X 放弃本次钓获",482,337,RED)
	else:
		label("左键挥钩  空格闪避  右键夺招  Q 施放  C 换招" if v.foes else "第%d潮   R 抛竿   T %s   V 切饵   H 海主"%[v.round_no,"可换潮" if v.pools.filter(func(s):return s.done).size()>=3 else "换潮"],14,329)
		label("Tab 换鱼   F "+("消耗鱼获" if v.foes else "用鱼作饵")+"   I 搭配   Esc 帮助",14,348,FADE)
		if v.cargo:
			var id=v.cargo[v.slot]
			creature(Vector2(403,335),id)
			label(v.h.FISH[id][0]+" · "+v.h.PASSIVE[v.style()],425,329,GOLD)
			if v.linked() and v.foes: label("F 合技 · "+v.h.LINK[v.power]+"  鱼和招各耗一",413,347,GOLD)
			else: label(v.h.FISH[id][3],425,347,FADE)
		else: label("完整收鱼后可用作武器或大饵",420,339,FADE)
	if v.timer>0 and not v.fish:
		box(112,281,416,23,INK)
		label(v.notice,320,297,GOLD,true)
	if v.boss and v.foes:
		var king=v.foes[0]
		var title=v.h.FISH[31 if v.shadow else 25+v.h.visit][0]
		if v.intro>0:
			box(0,99,640,146,Color("081626ec"))
			if v.shadow:
				draw_set_transform(Vector2(175,165),0,Vector2(2.3,-2.3))
				vessel(Vector2.ZERO,true)
				draw_set_transform(Vector2.ZERO)
			else: beast(v.h.visit,.6,false,Vector2(175,171),1.65)
			label(title,286,161,GOLD,false,24)
			label("它也会挥钩。看准金色弹道再闪。" if v.shadow else ["引它撞上礁石","利用礁石挡刺","离开闪光的水面","穿过浪壁，别忘了第二道","侧向闪过冰角","逆流划船，躲开巨浪"][v.h.visit],286,194)
			label("击破后，还要把它钓上来",286,218,FADE)
		else:
			box(137,33,366,25,INK)
			label(title,142,49,GOLD)
			box(202,42,202,6,DEEP)
			box(202,42,202.0*king.hp/king.max,6,RED if king.rage else GOLD)
			label(v.h.MOVES[king.move]+(" · 防御" if king.rage else "") if king.state=="tell" else ("撞礁 · 重击" if king.crash else ("怒潮" if king.rage else "破甲")),415,50,RED)
	if v.ending:
		box(55,103,530,131,INK)
		label("水 中 的 我" if v.shadow else "六 海 归 航",320,148,GOLD,true,24)
		label("倒影离开海面，登上了船。每第四次挥钩，它也会出手。" if v.shadow else "深渊归于平静。六位海主的记录已留在港口。",320,181,PAPER,true)
		label("按 B 返港，或按 Enter 继续垂钓",320,212,TEAL,true)
