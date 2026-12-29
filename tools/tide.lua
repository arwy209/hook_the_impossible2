-- Original pixel masters. Run in Aseprite batch mode from project root.
local ink="10162f"
local palette={ink,"21234a","3d3059","85405a","c3524d","f58548","ffc868","fff2bf","fff9eb","75e7cd","34b3b2","207799","234a77","182d53","a0bace","59618b","493049","9e644a","de9451","ffdf88","ab3658","f64946","f89786","75b058","397361","255163","65337a","b86d99","e6a3a0","513965","2b426c","ec6b4e"}
local C={0}
for _,h in ipairs(palette) do C[#C+1]=app.pixelColor.rgba(tonumber(h:sub(1,2),16),tonumber(h:sub(3,4),16),tonumber(h:sub(5,6),16),255) end
local s,I,w,h,ox,oy,dir
local fl=math.floor
local function begin(x,y)
 w,h=x,y;s=Sprite(w,h,ColorMode.RGB);I=s.cels[1].image;s.layers[1].name="Shapes";ox,oy,dir=0,0,1
 local pal=Palette(#C);for i=1,#C do pal:setColor(i-1,Color(C[i])) end;s:setPalette(pal)
end
local function layer(name)
 local l=s:newLayer();l.name=name;I=s:newCel(l,1,Image(w,h,ColorMode.RGB)).image
end
local function save(name)
 local root=app.params["root"]
 s:saveAs(root.."/art_source/tide/"..name..".aseprite")
 s:saveCopyAs(root.."/slice/"..name..".png")
 s:close()
end
local function p(x,y,c)
 x=fl(ox+dir*x+.5);y=fl(oy+y+.5)
 if x>=0 and x<w and y>=0 and y<h then I:drawPixel(x,y,C[c+1]) end
end
local function r(x,y,a,b,c)
 for i=x,x+a-1 do for j=y,y+b-1 do p(i,j,c) end end
end
local function l(x,y,a,b,c)
 local n=math.max(1,math.abs(a-x),math.abs(b-y))
 for i=0,n do p(x+(a-x)*i/n,y+(b-y)*i/n,c) end
end
local function e(x,y,a,b,c)
 for j=-b,b do local k=fl(math.sqrt(1-j*j/(b*b))*a+.45);r(x-k,y+j,2*k+1,1,c) end
end
local function poly(c,...)
 local v={...};local mi,ma=999,-999
 for i=2,#v,2 do mi=math.min(mi,v[i]);ma=math.max(ma,v[i]) end
 for y=mi,ma do
  local m={};local j=#v-1
  for i=1,#v,2 do
   if (v[i+1]>y)~=(v[j+1]>y) then m[#m+1]=v[i]+(v[j]-v[i])*(y-v[i+1])/(v[j+1]-v[i+1]) end
   j=i
  end
  table.sort(m)
  for i=1,#m,2 do for x=math.ceil(m[i]),fl(m[i+1]) do p(x,y,c) end end
 end
 for i=1,#v,2 do l(v[i],v[i+1],v[i%#v+2] or v[1],v[i+3] or v[2],c) end
end
local function eye(x,y)
 e(x,y,3,3,1);e(x+1,y-1,1,1,8);p(x-1,y+1,11)
end
-- Four distinct poses, from ears to feet. The gunwale sits over the paws.
begin(256,48)
for f=0,3 do
 ox=f*64+31;oy=31
 poly(1,-26,-4,-9,-9,20,-8,29,-5,24,5,11,11,-16,10,-26,4)
 poly(17,-25,-3,-7,-7,18,-7,26,-4,21,3,-20,3)
 poly(4,-25,0,26,-2,21,5,8,9,-14,8,-23,4)
 poly(18,-23,1,23,0,19,4,8,6,-16,6)
 for j=-17,20,8 do l(j,1,j+2,5,17) end
 l(-24,2,22,1,19);l(-16,7,14,7,17)
 for j=-17,17,3 do p(j,4,19) end
 r(-23,-6,3,9,1);r(-22,-6,1,8,19)
 l(-26,-7,-10,-10,7);l(12,-9,27,-7,7)
end
layer("Skipper")
for f=0,3 do
 ox=f*64+31;oy=25
 local a=({0,1,3,-2})[f+1]
 local u=({0,0,4,-3})[f+1]
 for j=0,20 do
  local x=-6-j;local y=3-fl(j*.42)-fl(math.sin(j*.25)*3)+fl((j/20)*(a-2))
  e(x,y,3,3,1)
 end
 for j=0,20 do
  local x=-6-j;local y=3-fl(j*.42)-fl(math.sin(j*.25)*3)+fl((j/20)*(a-2))
  e(x,y,2,2,j<15 and (fl(j/4)%2==0 and 6 or 5) or 8)
 end
 e(-3,0,10,7,1);e(-3,-1,9,6,6);e(1,1,6,5,8)
 ox=ox+u;oy=oy+a
 poly(1,-12,-16,-12,-23,-5,-19,3,-20,10,-24,11,-15,14,-11,13,-6,8,-3,-6,-3,-12,-7,-13,-11)
 poly(8,-11,-16,-11,-21,-6,-18,4,-19,9,-22,10,-14,13,-11,12,-7,7,-4,-5,-4,-11,-7,-12,-11)
 poly(6,-11,-16,-11,-21,-6,-18,2,-18,0,-13,-4,-10,-11,-9)
 poly(6,4,-18,9,-22,10,-13,8,-14)
 poly(23,6,-18,9,-20,9,-16);poly(5,-10,-19,-7,-17,-10,-16)
 l(-5,-17,-5,-15,5);l(-2,-17,-2,-16,5)
 if f==1 then l(-4,-10,-1,-10,1);l(7,-10,9,-10,1)
 else
  for _,x in ipairs({-3,8}) do r(x,-13,3,5,1);p(x,-13,9);p(x+1,-9,12) end
  if f==2 then l(-4,-14,0,-12,1);l(7,-12,11,-14,1) end
 end
 r(3,-10,3,1,4);p(4,-9,4);l(3,-8,5,-8,17)
 r(-7,-9,2,1,23);r(11,-9,2,1,23)
 l(-9,-10,-15,-11,1);l(-9,-8,-14,-7,1);l(12,-10,15,-11,1)
 poly(1,-11,-6,-4,-4,9,-5,8,-1,-4,1,-12,-3,-20,-1,-17,-5,-21,-8)
 poly(22,-11,-5,-3,-3,8,-4,7,-2,-4,0,-12,-4,-18,-3,-16,-5,-19,-7)
 r(-6,-3,7,1,6);r(5,-3,2,2,7)
 oy=31;ox=f*64+31
 r(-18,-3,36,3,1);r(-18,-3,35,1,7);r(-18,-2,35,1,6)
 for _,x in ipairs({0,10}) do e(x,-4,3,2,1);e(x,-4,2,1,9) end
 r(19,-13,2,16,1);r(18,-11,6,2,1);r(21,-9,1,2,1);r(18,-7,7,7,1);r(19,-6,5,4,6);r(20,-6,3,3,8);p(21,-8,7)
end
save("skipper")
-- Creature sheet: 7 creatures, 4 tail phases
begin(7*48,4*32)
for kind=0,6 do for phase=0,3 do
 ox=kind*48+24;oy=phase*32+16
 local dy=({0,2,0,-2})[phase+1]
 local main=({10,6,22,12,7,16,5})[kind+1]
 local shadow=({12,5,4,13,6,13,21})[kind+1]
 if kind==2 or kind==6 then
  for _,d in ipairs({-1,1}) do dir=d
   for j=1,3 do
    local y=-4+j*3
    l(6,y,14,y+dy+j,1);l(14,y+dy+j,12,y+dy+j+3,1);l(7,y-1,13,y+dy+j-1,6)
   end
   e(15,-5+dy,7,6,1);e(15,-5+dy,6,5,main)
   poly(1,12,-6+dy,16,-13+dy,14,-7+dy,10,-4+dy)
   r(15,-9+dy,4,2,7)
  end;dir=1
  e(0,0,11,8,1);e(0,0,10,7,shadow);e(0,-2,9,5,main)
  l(-7,-3,0,-6,7);l(0,-6,7,-3,6)
  for _,x in ipairs({-5,5}) do eye(x,-3) end
  l(-2,2,2,2,1);p(0,4,7)
 elseif kind==1 then
  for j=0,5 do e(-13+j*5,-4+fl((j-3)^2/2)+fl(dy*(5-j)/5),4,5,1) end
  for j=0,5 do e(-13+j*5,-4+fl((j-3)^2/2)+fl(dy*(5-j)/5),3,4,main);l(j*3-5,1,j*3-7,6+dy,7) end
  poly(6,-12,2,-21,2+dy,-17,9+dy);l(11,-5,20,-12+dy,8);l(12,-4,22,-6+dy,7);eye(11,-5)
  l(-8,-5,-4,-10,10);l(-4,-10,-4,-6,9);l(-4,-6,0,-11,10)
 else
  local b=kind==4 and 10 or (kind==0 and 5 or 7)
  poly(1,-10,0,-22,-8+dy,-19,dy,-22,8+dy);poly(shadow,-11,0,-20,-6+dy,-18,dy,-20,6+dy)
  poly(1,-9,-4,-6,-13,4,-5,2,-3);poly(main,-8,-4,-6,-11,1,-5)
  if kind==4 then for j=0,11 do local a=j*math.pi/6; l(0,0,fl(math.cos(a)*17),fl(math.sin(a)*14),7) end end
  e(1,0,16,b+1,1);e(1,0,15,b,shadow);e(3,0,13,b-1,main)
  poly(8,-10,2,3,b-1,13,3,15,1,6,2)
  l(-6,-b+2,6,-b+2,8);l(-10,-b+3,-7,-b+3,10)
  for j=0,2 do l(-8+j*4,-3,-6+j*4,-1,shadow) end
  poly(shadow,-1,0,-7,6,4,2);eye(10,-2)
  if kind==3 then l(14,-1,23,-3,8);l(15,0,22,-2,1) end
  if kind==5 then l(6,-6,11,-4,1);r(9,2,8,2,1);for j=10,16,2 do p(j,2,9) end end
 end
end end
save("shoal")

math.randomseed(736)
local rnd=math.random
local function pine(x,y,z,t)
 l(x,y-z,x,y,t)
 for j=3,z-3,2 do
  local b=fl(j*.26)
  l(x,y-z+j-2,x-b-rnd(0,1),y-z+j+1,t)
  l(x,y-z+j-2,x+b,y-z+j+1,t)
 end
end
local function island(x,y,z,t)
 for j=-z,z do
  local q=math.abs(j)/z
  local a=fl((1-q)*z*(.54+.08*math.sin(j/5)+.08*math.cos(j/14)))+rnd(0,2)
  r(x+j,y-a,1,a+1,t)
  if rnd()<.17 then pine(x+j,y-a+3,rnd(5,fl(z*.33)),t) end
 end
end
local function lamp(x,y)
 poly(1,x-9,y,x-6,y-31,x+6,y-31,x+9,y)
 poly(3,x-7,y,x-5,y-31,x+4,y-31,x+4,y)
 r(x-6,y-40,13,10,1);r(x-5,y-39,10,7,6);r(x-4,y-39,7,6,8);r(x,y-39,1,7,4)
 poly(1,x-11,y-40,x-4,y-45,x,y-51,x+4,y-45,x+11,y-40)
 l(x-9,y-41,x-3,y-45,6);r(x-10,y-31,21,3,1)
 r(x-4,y-24,2,5,7);r(x+2,y-12,2,4,6);r(x,y-59,1,10,1)
 poly(22,x+1,y-59,x+12,y-57,x+8,y-55,x+1,y-55)
end
begin(640,360)
local grad={1,14,14,31,31,26,26,25,15}
for y=0,178 do local i=math.min(9,1+fl(y/20));r(0,y,640,1,grad[i])
 if y%20<4 and i>1 then for j=1,32 do r(rnd(0,639),y,rnd(2,11),1,grad[i-1]) end end end
for j=1,135 do local x,y=rnd(0,639),rnd(1,105);p(x,y,8);if j%12==0 then l(x-2,y,x+2,y,8);l(x,y-2,x,y+2,8) end end
for j=1,58 do local x,y=rnd(-40,660),rnd(75,168)
 local c=y<116 and 14 or 31
 for k=1,5 do e(x+rnd(-32,32),y,rnd(7,31),rnd(1,6),c) end
 r(x-36,y+6,67,1,26)
end
e(463,98,60,60,26);e(463,98,56,56,15);e(463,98,54,54,8)
e(445,85,47,47,31);e(443,84,46,46,14)
for i=1,10 do local y=rnd(105,151);r(rnd(354,501),y,rnd(32,94),rnd(1,2),26) end
for i=1,3 do l(346+i*8,80-i*4,349+i*8,82-i*4,15);l(349+i*8,82-i*4,353+i*8,79-i*4,15) end
layer("Distant headlands")
for j=0,7 do island(j*92,179,rnd(36,88),14) end
island(35,179,123,2);island(306,179,43,3);island(625,179,98,2)
lamp(563,148)
for j=0,32 do local x=rnd(0,140);r(x,rnd(154,173),rnd(1,3),2,7) end
r(0,179,640,181,13)
for y=179,359 do
 local z=y-179
 local c=z<20 and 26 or (z<75 and 31 or 14)
 r(0,y,640,1,c)
 for j=1,15 do r(rnd(0,640),y,rnd(1,32),1,({14,14,31,26})[rnd(1,4)]) end
 local b=fl(35+z*.55)
 for j=1,6 do r(450+rnd(-b,b),y,rnd(2,35),1,z<55 and ({15,26,8})[rnd(1,3)] or ({31,26,15})[rnd(1,3)]) end
end
layer("Near shore")
for _,x in ipairs({0,640}) do
 island(x,345,97,14);island(x,362,138,1)
 for j=1,20 do pine(x+rnd(-60,60),310,rnd(23,102),1) end
end
save("dusk")
begin(128,96)
for _,d in ipairs({-1,1}) do
 ox=(d==-1 and 48 or 79);oy=68;dir=d
 for j=1,4 do
  local a=34-j*5
  poly(1,0,4,a,-16+j*6,a+8,3+j*5,a+4,5+j*5,a-2,-8+j*6,0,10)
  l(1,4,a,-15+j*6,5);l(a,-14+j*6,a+6,1+j*5,4)
 end
end
ox=64;oy=66;dir=1
e(0,0,38,19,1);e(0,-2,36,16,3)
for i=0,7 do l(-25+i*7,10,-21+i*6,14,4) end
poly(1,-35,2,-44,-12,-35,-10,-33,-22,-19,-19,-16,-27,0,-22,16,-27,19,-19,33,-22,35,-10,44,-12,35,2,19,9,0,11,-19,9)
poly(21,-34,0,-41,-10,-33,-8,-32,-20,-19,-17,-15,-25,0,-20,15,-25,19,-17,32,-20,33,-8,41,-10,34,0,15,7,0,8,-15,7)
poly(5,-31,-5,-31,-19,-18,-15,-15,-24,0,-17,15,-24,18,-15,31,-19,31,-5,11,0,-12,0)
for _,d in ipairs({-1,1}) do
 dir=d
 poly(1,4,-6,26,-13,23,-2,9,0);poly(7,10,-5,23,-10,21,-5,13,-3)
 r(15,-7,3,4,1);l(19,-16,30,-20,7);l(1,-16,14,-24,7)
 l(0,6,17,3,1);r(8,6,3,3,8);r(3,7,3,4,7)
end
dir=1
poly(1,-14,-16,-10,-32,-14,-28,-10,-49,9,-48,14,-28,9,-31,14,-16)
r(-8,-46,17,27,17);r(-6,-45,12,25,4)
r(-10,-41,21,14,1);r(-8,-39,17,10,6);r(-6,-38,12,7,8)
for x=-4,4,8 do r(x,-40,2,12,4) end
poly(1,-18,-42,-7,-49,0,-59,7,-49,18,-42)
l(-15,-43,-6,-49,7);l(-6,-49,0,-57,7);r(-13,-27,27,2,7)
r(-2,-62,5,5,7)
save("keeper")
begin(128,48)
for i=0,1 do
 ox=i*64+32;oy=25
 local q=i*7
 poly(1,-25,-4,-24,-14,-13,-20,6,-21,20,-17,29,-7-q,27,-2-q,8,-8-q,-1,-4,4,3,16,2+q,29,0+q,18,13+q,-6,16,-19,11)
 poly(21,-24,-4,-23,-13,-13,-18,6,-19,20,-15,27,-7-q,25,-5-q,8,-10-q,-4,-4,4,5,16,4+q,26,2+q,17,11+q,-6,14,-18,10)
 poly(5,-22,-6,-20,-13,-9,-18,8,-18,19,-14,0,-12,-10,-5,-12,6,-17,7)
 poly(6,-20,-11,-12,-17,4,-18,-11,-14,-17,-6)
 l(-18,-14,-9,-18,8);l(-9,-18,7,-19,7)
 for j=0,2 do poly(8,5+j*6,-8-q,9+j*6,-7-q,8+j*6,-4-q) end
end
save("pincer")
begin(160,48)
for i=0,3 do
 ox=20+i*40;oy=27
 local x=11+i*2
 e(0,7,x+2,7,11);e(0,6,x+1,6,1)
 poly(14,-x,5,-x+3,-7,-2,-12,x-6,-10,x,2,6,9,-8,8)
 poly(31,-x+1,3,-x+4,-7,-3,-11,0,-7,-6,4)
 poly(16,-x+4,-7,-4,-12,x-6,-10,x-2,-4,1,-6,-6,-4)
 l(-x+3,-7,-4,-12,15);l(-x+3,8,0,10,10)
 for j=1,12 do local a=rnd(-7,7);local b=rnd(-17,-10);l(a,-6,a+rnd(-4,4),b,25);p(a,b,24) end
 if i==3 then lamp(0,-8) end
end
save("reef")
-- Marginal reed shoals, wreck, dock and drowned posts
begin(640,80)
for k=0,4 do
 ox=k*128+64;oy=49
 e(0,7,60,13,12);e(0,5,55,12,11);e(0,5,53,11,14)
 for j=1,36 do
  local x=rnd(-47,47);local y=rnd(-4,6)
  e(x,y+3,rnd(4,8),rnd(2,5),14);e(x,y,rnd(4,7),rnd(2,4),rnd(25,26))
 end
 for j=1,85 do
  local x=rnd(-48,48);local y=rnd(-4,8);local a=rnd(2,16)
  if k==0 or math.abs(x)>32 then
   local c=({24,25,25,26,14})[rnd(1,5)]
   l(x,y,x+fl(a*.35),y-a,c)
   if a>13 then l(x+4,y-a,x+6,y-a-5,19);p(x+5,y-a-4,20) end
  end
 end
 for j=1,14 do local x=rnd(-58,45);local y=rnd(15,21);r(x,y,rnd(2,11),1,12) end
end
layer("Structures")
ox=64;oy=49
for i=-1,1 do
 local x=i*20
 r(x,1,6,9,1);e(x+3,1,3,2,18);r(x+1,3,1,5,19)
 if i<1 then l(x+4,3,x+12,7,3);l(x+12,7,x+21,3,3) end
end
ox=192
poly(1,-37,-16,16,-7,31,-12,25,4,0,9,-26,1)
for i=0,3 do l(-33+i*3,-13+i*4,0,-6+i*4,18);l(0,-6+i*4,27-i,-9+i*4,17) end
l(-34,-15,2,-7,20);l(4,-7,31,-12,19)
for i=0,2 do l(-8+i,-2,3+i,-40,1) end
l(-6,-9,4,-40,18);l(1,-37,-26,-13,16);l(4,-38,26,-11,16)
poly(21,3,-40,17,-37,14,-35,19,-31,2,-33)
poly(15,0,-30,-7,-13,-10,-20,-15,-16,-15,-20)
ox=320
for i=-29,29,6 do
 r(i,-9,6,21,1);r(i,-8,5,16,18);r(i,-8,1,16,19);p(i+3,4,1)
end
for i=-1,1,2 do r(i*27,-20,5,33,1);r(i*27+1,-19,2,29,17);e(i*27+2,-20,3,2,19) end
poly(1,-26,-29,25,-29,33,-12,31,-6,-31,-6,-33,-12)
for i=0,7 do
 local x=i*6-24
 poly(i%2==0 and 22 or 7,x,-28,x+5,-28,x*1.25+6,-13,x*1.25,-13)
 r(fl(x*1.25),-12,7,4,i%2==0 and 5 or 19)
end
r(-5,-6,10,9,17);r(-4,-5,8,7,7);r(-2,-4,4,5,8)
ox=448
for i=-1,1 do
 local x=i*20
 local y=math.abs(i)*10
 r(x-5,-35+y,12,37-y,1);r(x-4,-35+y,6,31-y,3);r(x-4,-34+y,2,21-y,16)
 e(x,-35+y,7,3,16);l(x-4,-36+y,x+3,-36+y,15)
end
ox=576
lamp(0,10)
save("shore")

-- Six fathoms. Five new silhouettes in two poses. Left facing.
begin(640,192)
for f=0,1 do
 oy=48+f*96;ox=64
 local h=f*6
 poly(1,-14,-8,3,-43,27,-37+h,17,-23,34,-26+h,24,-7,44,-26+h,42,-5,59,-13,46,1,56,18,34,8,7,14,-10,29,-5,14,-39,6,-60,3,-31,0)
 poly(12,-10,-6,4,-39,22,-35+h,11,-17,27,-20+h,15,-5)
 for j=0,3 do l(-9+j*6,-8,4+j*4,-38+j*4+h,11) end
 poly(15,-55,3,-24,-3,6,-10,37,-1,50,-7,42,1,48,11,30,4,0,10,-18,8)
 poly(13,-26,-1,7,-10,33,-2,7,2)
 poly(8,-48,4,-12,4,22,2,-1,10,-24,6)
 poly(12,1,1,27,14,8,12,-4,4)
 l(-19,0,22,-3,10);eye(-17,1)
 ox=192
 for j=0,19 do local a=j*math.pi/10;local x,y=math.cos(a),math.sin(a)
 local u,v=fl(x*(39+h)),fl(y*(37+h))
 poly(1,u,v,fl(x*24-y*6),fl(y*24+x*6),fl(x*24+y*6),fl(y*24-x*6))
 l(u,v,fl(x*22),fl(y*22),7)
 end
 e(0,0,30,28,1);e(0,0,28,26,5);e(-4,-3,24,22,6);e(-4,8,24,13,20)
 for j=1,20 do local x,y=rnd(-18,20),rnd(-21,-3);if x*x+y*y<435 then e(x,y,2,2,4);p(x,y,7) end end
 for _,d in ipairs({-1,1}) do e(13*d,0,6,8,1);e(13*d,0,4,6,8);e(12*d,1,2,4,1);l(19*d,-8,8*d,-4,1) end
 poly(1,-7,8,7,8,0,16);l(-5,9,5,9,8)
 ox=320
 for _,v in ipairs({-1,1}) do dir=v
 poly(1,0,-18,15,-14,58,-32+h,49,1+h,39,12,16,18,0,32)
 poly(12,2,-15,17,-10,54,-27+h,42,2,24,12,0,25)
 poly(14,0,-10,15,-5,44,-17+h,28,0,0,16)
 poly(10,3,14,15,4,27,5,50,-15+h,29,10,14,8)
 for j=1,4 do e(16+6*j,-10+j%2*4,1,1,8) end
 eye(8,3);l(4,0,13,-3,7)
 end
 dir=1;l(0,-12,7,-33,1);l(7,-33,-3,-43,10)
 ox=448
 poly(1,-55,-2,-27,-12,-6,-13,9,-35,16,-14,40,-4,58,-27+h,52,-3,60,16+h,37,8,10,14,-3,29,-19,17,-39,19,-48,12,-27,8)
 poly(16,-51,-2,-24,-10,-3,-11,8,-30,14,-11,39,-2,55,-20+h,48,0,54,12+h,32,5,0,9,-27,3)
 poly(31,-44,0,-12,-4,24,0,3,11,-16,10)
 poly(15,-45,12,-17,7,29,4,4,12,-4,24,-19,15,-35,17)
 poly(4,-43,5,-12,4,-23,11,-43,11)
 for j=0,5 do poly(8,-45+j*4,4,-41+j*4,4,-42+j*4,7+j%2) end
 for j=0,2 do l(-11+j*4,-4,-14+j*4,4,1) end
 eye(-29,-3);l(-34,-6,-26,-3,22)
 ox=576
 for _,v in ipairs({-1,1}) do dir=v
 for j=1,4 do
  local a,b=6*j,13+5*j+h
  poly(1,a-7,4,a+4,2,b+9,26-j*6+h,b+1,36-j*5+h,b-10,32-j*5+h,b,29-j*6+h)
  l(a,7,b+5,26-j*6+h,28);l(b+5,26-j*6+h,b,33-j*5+h,29)
 end
 poly(1,0,-44,16,-21,31,-13,23,9,0,17)
 poly(27,0,-39,12,-19,26,-11,19,6,0,13)
 poly(28,0,-36,8,-18,13,-10,0,-4)
 for j=1,4 do l(2,-28+j*4,j*3,-23+j*4,29) end
 e(10,2,8,8,1);e(10,2,6,5,7);e(9,3,2,5,1);l(3,0,19,-6,1)
 end
 dir=1
end
save("abyss")

-- Three predators. Four frames, 48x32.
begin(144,128)
for j=0,3 do
 ox=24;oy=14+32*j
 local f=({0,1,2,1})[j+1]
 for k=-2,2 do
  for i=0,10 do local x=k*5+fl(math.sin(i*.65+j*1.57+k)*2)
   r(x-1,i+4,3,2,1);p(x,i+4,28);if i==10 then p(x,i+5,10) end
 end end
 e(0,0,15-f,9+f,1);e(0,0,13-f,8+f,27);e(-2,-2,10-f,6+f,28)
 poly(29,-9,-3,-5,-7,3,-7,-3,-5,-6,-2)
 e(0,3,12-f,4,2)
 for k=-1,1,2 do e(5*k,3,2,2,7);p(5*k,2,8) end
 ox=72
 for _,d in ipairs({1,-1}) do dir=d
 poly(1,0,-6,8,-2,19,-9+f,12,5,0,12)
 poly(13,0,-4,8,0,16,-5+f,11,4,0,10)
 l(2,7,13,0,10);l(6,7,12,4,11);e(4,2,2,1,7)
 end
 dir=1;l(0,-4,4,-12,1);l(4,-12,7,-10,10)
 ox=120
 for i=-17,13 do local y=fl(3*math.sin(i*.28+j*1.57))
 e(i,y,3,4,1);e(i,y,2,2,25);p(i,y-1,24)
 if i%5==0 then l(i,y-2,i-2,y-6,7) end end
 poly(1,6,-5,14,-6,21,-1,13,7,6,6)
 poly(24,7,-4,13,-4,19,-1,12,5,7,4)
 l(12,2,18,-1,1);p(12,0,1);p(13,-1,8)
end
save("predators")
begin(288,24)
oy=12
for i=0,11 do
 ox=12+i*24
 if i==0 then
 for j=-2,2 do l(j*3,-6,j*4,5,11);l(-7,j*3,7,j*3,10) end
 l(-8,-8,8,-8,7);l(-8,-7,1,9,6)
 elseif i==1 or i==11 then
 for j=0,2 do e(j*4-4,j*4-4,4,4,1);e(j*4-4,j*4-4,3,3,i==1 and 7 or 10);e(j*4-4,j*4-4,1,1,1) end
 if i==11 then r(-2,-6,5,13,22);r(-6,-2,13,5,22) end
 elseif i==2 then
 e(0,-6,4,4,7);e(0,-6,2,2,1);r(-1,-3,3,11,15)
 poly(8,-9,0,-4,2,-6,3,0,7,6,3,4,2,9,0,6,7,0,10,-6,7)
 elseif i==3 or i==9 then
 for j=1,8 do local a=j*math.pi/4;l(fl(5*math.cos(a)),fl(5*math.sin(a)),fl(9*math.cos(a+.5)),fl(9*math.sin(a+.5)),i==3 and 7 or 10) end
 e(0,0,6,6,i==3 and 15 or 11);e(0,0,3,3,1);p(0,0,8)
 elseif i==4 then
 e(0,-6,3,4,1);e(0,-6,2,2,7);e(0,6,3,3,6);e(0,0,6,6,7);r(-8,3,17,3,19);l(-4,1,-2,-4,8)
 elseif i==5 or i==10 then
 for k=0,2 do for x=-8,8 do p(x,fl(math.sin(x*.48)*2)+k*5-5,k==0 and 8 or 10) end end
 if i==10 then e(0,0,4,5,11);e(-1,-1,2,3,10) end
 elseif i==6 then poly(7,4,-10,-7,1,-1,1,-4,10,7,-2,1,-2);l(3,-9,-5,0,8)
 elseif i==7 then e(0,0,8,9,10);e(0,0,6,7,12);l(-4,0,1,-5,8);l(-2,3,4,-3,8)
 else poly(8,-8,-7,8,-7,5,1,-5,10,-3,1);l(7,-6,-5,10,15);r(-8,-8,16,3,22) end
end
save("tackle")


-- Painted depths, six coastal palettes. Break up shoal contours at the native grid.
local ramps={
 {"102c48","113f58","185568","206974","2f807e","549b8e","7db4a0"},
 {"161f40","182e52","234360","315a72","3b7088","6591a0","94b4b1"},
 {"112d46","154354","16565e","197170","338c79","70a67d","bdc795"},
 {"161c3b","222849","2e3859","404c70","575b7e","88799a","b99fa8"},
 {"201a3b","2a2342","403451","54405a","76516a","966575","bf8181"},
 {"10162f","131f40","15284d","1f385e","2a5271","408197","6cb3ad"}}
local function mixhash(x,y)
 return math.sin(x*.038+y*.054)+math.cos(y*.105-x*.009)+.7*math.sin(y*.154+x*.058)
end
begin(640,1680)
for k=0,5 do
 for j,col in ipairs(ramps[k+1]) do C[33+j]=app.pixelColor.rgba(tonumber(col:sub(1,2),16),tonumber(col:sub(3,4),16),tonumber(col:sub(5,6),16),255) end
 oy=k*280
 for y=0,279 do
  for x=0,639,2 do
   local q=mixhash(x+k*60,fl(y/2)*2)*.24
   local a=math.sin(x*.012+k+y*.014)+.36*math.sin(y*.03-x*.01)+.26*math.sin(.025*x+1.5*k)
   local shore=(math.abs(x-320)/320)^4+(math.abs(y-139)/140)^6
   local z=2.7+a*.87+q+.12*math.sin((y+x*.08)*.43)+shore*1.35
   local i=math.max(1,math.min(7,fl(z+.45)))
   if z>4.6 and z<4.76 then i=6 end
   r(x,y,2,1,32+i)
  end
 end
 for j=1,38 do
  local x,y=rnd(0,639),rnd(20,265)
  if x<85 or x>555 or y<45 or y>240 then
   for i=1,17 do
    local xx,yy=rnd(x-26,x+26),rnd(y-7,y+6)
    e(xx,yy,rnd(4,12),rnd(2,5),34)
    e(xx,yy-2,rnd(3,9),rnd(1,4),35)
    r(xx-2,yy-4,5,1,37)
   end
   for i=1,13 do
    local xx=x+rnd(-14,14)
    for t=0,rnd(6,23) do r(xx+fl(math.sin(t*.25+i)*3+t*.36),y-t,2,1,i%3+34) end
   end
  end
 end
 -- Cross-light on breaking waves
 for i=1,350 do
  local x,y=rnd(0,640),rnd(2,276)
  if math.sin((x+y*.52)/60+k)>.48 then
   local len=rnd(3,19)
   r(x,y,len,1,37)
   if i%4==0 then r(x+len-3,y-2,7,1,38);p(x+len+4,y-2,39) end
  end
 end
end
save("depths")


-- Trophy atlas. Reserve the belly and the tail as independent read shapes.
begin(288,128)
for j=0,3 do
 local f=({0,2,4,2})[j+1]
 oy=16+32*j;ox=24
 poly(1,-21,-7,-13,0,-20,8,-8,4,10,5,21,-1,11,-6,-2,-5,-16,-15,-9,-3)
 poly(12,-18,-4,-10,0,-16,5,13,2,19,-1,6,-5,-9,-2)
 l(-12,1,13,2,8);l(-7,-1,16,-2,10)
 for _,d in ipairs({1,-1}) do
 poly(1,7,0,-5,2*d,-13,d*(14-f),-5,d*(12-f))
 poly(10,4,0,-4,2*d,-10,d*(12-f),-4,d*(10-f));l(3,0,-5,d*(10-f),8)
 end
 eye(13,-2)
 ox=72
 for i=-3,3 do
  local x=i*4
  poly(1,x-5,-14+f,x-3,-3,x+3,-2);l(x-4,-12+f,x,-3,7)
  poly(1,x-3,13-f,x-2,2,x+3,1);l(x-2,11-f,x,3,6)
 end
 e(0,0,15,8,1);e(0,0,14,7,5)
 poly(5,-9,-1,-20,-7,-19,7)
 for i=-2,2 do l(i*5-4,-6,i*5,6,8);l(i*5-3,-5,i*5+1,6,20) end
 eye(10,-2);l(10,3,16,2,1)
 ox=120
 poly(1,-11,0,-21,-8,-19,8)
 e(0,2,15,11,1);e(-1,1,13,9,27)
 poly(1,16,-2,2,2,12,10,18,8)
 for i=0,3 do poly(8,6+i*3,2-i,8+i*3,2-i,7+i*3,5-i) end
 eye(3,-2);l(0,-7,4,-13,10);l(4,-13,17,-12+f,10);e(17,-10+f,3,3,7);e(17,-10+f,1,1,8)
 ox=168
 for x=-22,16 do
  local y=fl(4*math.sin(x*.19+j*1.57))
  r(x,y-5,1,9,1);r(x,y-4,1,3,22);r(x,y-1,1,4,15);r(x,y,1,2,8)
  if x%4==0 then p(x,y+2,3) end
 end
 e(16,0,6,5,15);l(13,-4,8,-12+f,22);l(14,-4,16,-13+f,22);eye(18,-1)
 ox=216
 poly(1,-9,-5,-6,-15,3,-7,8,6,-8,14)
 e(0,0,14,11,1);e(0,0,13,10,12);e(4,3,9,6,15)
 for i=1,20 do p(rnd(-9,6),rnd(-6,4),11) end
 eye(9,-3);l(1,1,-7,5+f,8);l(13,2,16,2,15)
 ox=264
 poly(1,-23,-10+f,-10,-3,-5,-3,0,-10,5,-5,15,-5,22,-1,22,4,4,7,-4,13,-2,6,-13,4,-20,10-f,-17,0)
 poly(12,-20,-7+f,-10,-2,0,-4,16,-4,21,0,20,3,-12,2,-18,6-f,-15,0)
 poly(15,-13,2,20,4,2,6,-2,10,-1,5)
 for x=-10,16,4 do p(x,-1,8);p(x+1,1,10);p(x+2,-3,15) end
 l(16,1,22,1,1);p(14,0,1)
end
save("rarities")
-- Key art: a tiny skiff fishing inside the lure's reflection.
begin(640,360)
for y=0,359 do
 local v=({1,1,14,14,31,26,25,11,10})[1+math.min(8,fl(y/22))]
 if y>184 then v=({12,13,14,14,1})[1+math.min(4,fl((y-184)/32))] end
 r(0,y,640,1,v)
end
for n=1,125 do local x,y=rnd(0,639),rnd(1,123);p(x,y,15);if n%15==0 then l(x-2,y,x+2,y,8);l(x,y-2,x,y+2,8) end end
for i=1,70 do local x,y=rnd(0,639),rnd(111,180);local a=rnd(4,44)
 r(x,y,a,1,26);r(x-7,y+2,a,1,26) end
for n=1,12 do island(n*54,184,rnd(18,41),31) end
island(16,185,158,14);island(631,185,105,14)
for i=1,2000 do local x,y=rnd(0,639),rnd(185,359)
 r(x,y,rnd(2,27),1,({1,14,31,13})[rnd(1,4)])
 if x>376 and x<491 and y<262 then r(x,y,rnd(4,26),1,({11,15,10})[rnd(1,3)]) end
end
layer("The bait is a moon")
-- dorsal sail and crown
for i=0,9 do local x=431+25*i;local y=144-fl(math.sin(i*.27)*52)
 poly(1,x,y+50,x+18,y-25-rnd(4,29),x+27,y+20)
 l(x+2,y+40,x+17,y-28,11)
end
e(609,254,169,160,1);e(609,254,163,155,13);e(596,244,148,142,14)
for i=1,130 do local x,y=rnd(511,640),rnd(120,288)
 if (x-609)^2+(y-254)^2<136^2 then
  local z=rnd(2,8);e(x,y,z,z,31);e(x+1,y-2,z,z,14) end end
for i=0,3 do
 poly(1,599+i*14,154,621+i*14,197,598+i*14,253,608+i*14,198)
 l(610+i*14,205,600+i*14,244,11)
end
-- jaw silhouette and inner gums
poly(1,477,144,375,133,458,90,527,108,563,191,529,262,408,318,303,268,285,252,385,255,488,239,513,216)
poly(31,389,127,460,95,513,109,527,139,475,119,433,125)
poly(12,390,132,463,111,506,123,537,182,511,154,468,133)
poly(4,390,135,463,128,503,161,519,203,509,238,440,267,328,259,427,255,501,229,504,188,464,145)
for i=0,8 do local x=388+i*11;local y=134+fl((i-3)^2*.65)
 poly(1,x,y,x+11,y,x+3,y+22);poly(15,x+2,y,x+9,y,x+3,y+15);l(x+2,y,x+3,y+12,8) end
for i=0,13 do local x=319+i*13;local y=257-fl((i-5)^2*.26)
 local z=rnd(12,34);poly(1,x,y,x+12,y,x+8,y-z-3);poly(15,x+2,y,x+10,y,x+8,y-z);l(x+2,y,x+8,y-z+1,8) end
poly(12,291,254,403,269,500,239,539,211,493,263,407,295,338,280)
poly(11,292,253,401,264,478,247,411,274,350,267)
for i=1,18 do local x=rnd(356,475);p(x,rnd(269,276),10) end
e(540,151,35,34,1);e(540,151,29,28,5);e(540,151,26,25,7);e(532,151,18,22,1);e(523,142,6,6,8);e(545,157,2,2,8)
poly(1,500,120,569,138,592,114,550,127);l(510,119,570,134,10)
-- long bent angler spine
for t=0,119 do local x=fl(531-t*1.29);local y=fl(112-75*math.sin(t*.023)-t*.41)
 e(x,y,4,4,1);e(x,y,2,2,11);p(x,y-3,10) end
e(377,71,35,35,1);e(377,71,32,32,6);e(376,70,30,30,7);e(371,66,23,23,8)
for i=1,8 do e(rnd(354,389),rnd(58,85),3,1,20) end
layer("Foam")
for j=1,76 do local x,y=rnd(284,639),rnd(279,355)
 if x<338 or x>481 or y>299 then
 r(x,y,rnd(5,32),2,11);r(x+1,y-2,rnd(3,14),1,10)
 if j%4==0 then p(x-2,y-5,8);p(x+1,y-6,10) end end end
-- reserve left side for the wordmark
for y=0,359 do
 local edge=fl(244+math.sin(y*.037)*13+math.cos(y*.071)*4)
 for x=0,edge+56 do
  local t=x-edge
  if t<0 or (t<18 and (x+y)%2==0) or (t<36 and (x+2*y)%4==0) or (x+3*y)%13==0 then p(x,y,1) end
 end
 if y>180 and y%3==0 then r(edge-16,y,rnd(12,65),1,1) end
end
save("maw")
