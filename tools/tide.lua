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
