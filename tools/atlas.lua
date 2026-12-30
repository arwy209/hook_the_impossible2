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

-- Cardinal outline from the silhouette, never stack a second stroke at a corner.
local function edge()
 local raw=I:clone()
 for y=1,h-2 do for x=1,w-2 do
 if raw:getPixel(x,y)==0 and (raw:getPixel(x-1,y)~=0 or raw:getPixel(x+1,y)~=0 or raw:getPixel(x,y-1)~=0 or raw:getPixel(x,y+1)~=0) then I:drawPixel(x,y,C[2]) end
 end end
end
local function stamp(x,y,rows)
 local map={A=6,B=5,C=7,D=8,W=9,S=29,K=1,P=23,R=22,L=10,T=12,M=4}
 for j,row in ipairs(rows) do for i=1,#row do local k=map[row:sub(i,i)];if k then p(x+i-1,y+j-1,k) end end end
end
local function cat(f)
 stamp(0,0,{
 "..B...............B..",
 "..AB.............BA..",
 "..ACB...........BCA..",
 "..APABCCCCCCCCCBAAA..",
 "..APPACCAACCAAAAPPA..",
 "..ABACCCAAACAAACBPA..",
 ".AACCCCCACCCACCCCAAB.",
 ".ACCCCCCCCCWWCCCCAAB.",
 ".ACCCKKCCCWWWWKKCCAB.",
 "AACCCKKCCWWWWWKKCCAA.",
 "BAACCWWWWWMWWWWWWAAB.",
 "BAPPPWWWWKKKWWWWPPPB.",
 ".BAWWWWWWWWWWWWWWAB..",
 "..BSSWWWWWWWWWWWSSB..",
 "....BSSSSSSSSSSSB....",
 ".....MRRRRRRRRRM.....",
 "......MMMMCCMMM......"})
 if f==2 then r(5,8,2,1,7);r(14,8,2,1,7) end
 if f==3 then r(5,8,2,2,7);r(14,8,2,2,7);r(4,9,3,1,1);r(14,9,3,1,1) end
end
begin(256,48)
for f=0,3 do
 ox=64*f;oy=0
 poly(17,5,24,18,19,45,19,58,24,53,33,45,38,19,38,10,34)
 poly(18,6,24,18,20,45,20,57,24,46,29,17,29)
 poly(3,10,24,20,21,44,21,53,24,43,27,19,27)
 poly(4,6,26,19,29,44,29,57,26,52,33,43,37,19,37,11,33)
 poly(12,10,30,20,32,43,32,54,30,48,35,42,36,20,36,14,34)
 r(19,33,25,2,13);r(19,32,25,1,10)
 for _,x in ipairs({18,29,40}) do r(x,30,3,6,17);r(x,30,2,5,19);p(x,31,8) end
 l(6,25,19,28,7);r(19,28,25,1,7);l(44,28,57,25,7)
 r(47,20,4,10,17);r(48,20,2,8,19);r(46,19,6,2,7);r(47,23,4,2,8)
 poly(21,24,21,12,17+f,8,18+f,12,22+f,25,24)
 poly(22,24,20,14,18+f,11,19+f,17,21+f)
end
edge();layer("Pilot - ears, scarf and mitts")
for f=0,3 do
 ox=64*f+23;oy=6+(f==1 and 1 or 0)
 cat(f);r(2,17,16,5,12);r(5,17,2,5,10);r(13,17,2,5,10)
 oy=6
 for _,x in ipairs({1,14}) do r(x,20,5,3,29);r(x+1,19,4,3,9) end
end
edge();save("skipper")
begin(64,32)
for f=0,1 do ox=f*32+5;oy=7;cat(f*2);if f==1 then r(5,8,2,2,7);r(14,8,2,2,7);l(4,8,7,10,1);l(14,10,17,8,1) end end
edge();save("watch")
local function eye(x,y)
 r(x-1,y-2,3,5,1);r(x-2,y-1,5,3,1);r(x-1,y-1,3,3,8);r(x,y-1,2,3,1);p(x+1,y-1,9)
end
local function shell(x,y,rows,a,b,c)
 for j,t in ipairs(rows) do
  local m,n=t[1],t[2]
  r(x+m,y+j-1,n-m+1,1,j<=#rows*.46 and a or (j<=#rows*.73 and b or c))
 end
end
local function tail(x,y,b,a,c)
 poly(c,x,y,x-9,y-b,x-7,y,x-9,y+b,x+3,y)
 poly(a,x,y-1,x-8,y-b+2,x-5,y-1)
 l(x-7,y+b-2,x-2,y+2,a)
end
local function swimmer(k,f)
 local t=({0,1,0,-1})[f+1]
 if k==1 then
  -- electric prawn, stepped carapace
  poly(5,5,21,4,15,12,18,15,23,7,24)
  for n=0,3 do local x=9+n*4;local y=17+({3,0,-2,-3})[n+1]
   e(x,y,4,4,4);e(x,y-1,3,3,6);l(x-2,y-2,x,y-3,8);l(x+1,y+3,x,y+6+t,19)
  end
  poly(6,22,10,31,9,40,12,35,13,31,18,22,18)
  r(23,10,8,2,7);eye(31,13)
  poly(10,30,9,35,5,39,5,37,7,43,7,35,10,36,8)
  l(28,18,34,21+t,6);l(34,21+t,39,19+t,7)
 elseif k==2 then
  for s0=-1,1,2 do
   for j=0,2 do local a=24+s0*(6+j*3);l(a,19,a+s0*3,22+j,5);l(a+s0*3,22+j,a+s0*2,25+j,19) end
   local x=24+s0*15;local y=12+t*s0
   e(x,y,6,5,21);e(x,y-1,6,4,22);r(x-3,y-5,6,2,6)
   poly(1,x+s0*6,y-3,x,y,x+s0*6,y)
   l(x,y+5,24+s0*10,20,5)
  end
  shell(24,11,{{-5,5},{-8,8},{-9,9},{-10,10},{-11,11},{-11,11},{-11,11},{-10,10},{-9,9},{-7,7},{-4,4}},22,21,4)
  for _,x in ipairs({19,29}) do eye(x,12) end
  poly(7,20,16,28,16,27,19,24,21,21,19);r(22,17,5,1,8)
 elseif k==4 or k==14 then
  if k==4 then
   for _,q in ipairs({{14,9,11,5},{21,7,20,3},{29,7,31,3},{35,10,39,7},{15,22,12,26},{24,24,23,28},{32,22,34,26}}) do poly(19,q[1]-2,q[2],q[3],q[4],q[1]+2,q[2]) end
   tail(13,16,5+t,7,6)
  else
   poly(12,16,10,24,2,28,2,25,12);poly(13,16,22,25,28,28,28,24,20)
   poly(15,13,10,9,13,10,17,9,20,15,23)
  end
  local a=k==4 and 6 or 12
  shell(11,7,{{10,17},{7,20},{5,22},{3,23},{2,24},{1,25},{1,26},{0,26},{0,27},{0,27},{1,26},{1,25},{2,25},{3,24},{5,23},{7,21},{10,18}},a,k==4 and 7 or 11,k==4 and 8 or 15)
  for _,q in ipairs({{19,11},{24,9},{26,13},{16,14}}) do r(q[1],q[2],2,2,k==4 and 4 or 10) end
  eye(32,14);r(36,17,4,2,19);poly(13,23,16,16,16+t,19,19+t)
 elseif k==12 then
  tail(13,17,6+t,28,27)
  e(24,17,13,9,30);e(24,15,12,7,27)
  l(22,9,23,5,28);l(23,5,27,3,28);r(27,3,8,1,28);l(35,3,39,7,28)
  e(39,8,3,3,7);r(38,6,3,3,8)
  poly(1,26,18,37,14,38,23,32,24)
  for j=0,2 do r(30+3*j,17-j,1,2+j,9);r(31+3*j,21,1,2,8) end
  eye(26,13);poly(28,20,18,13,21+t,18,22+t)
 elseif k==13 then
  for x=3,38 do
   local y=math.floor(16+4*math.sin((x+f*2)/6)+.5)
   local b=x<11 and 2 or 4
   r(x,y-b,1,b+3,15);r(x,y-b,1,2,22);r(x,y-b+2,1,2,9)
  end
  local y=math.floor(16+4*math.sin((38+f*2)/6)+.5)
  e(38,y,5,3,15);r(35,y-2,8,3,9);eye(39,y-1)
  for i=0,1 do l(37+i*3,y-3,32+i*3,y-9,22) end
 else
  local a=({[0]=12,[3]=13,[5]=14,[10]=11,[11]=21,[15]=13})[k]
  local b=({[0]=10,[3]=12,[5]=16,[10]=10,[11]=6,[15]=12})[k]
  tail(13,16,(k==0 and 5 or 7)+t,b,a)
  if k==11 then
   for i=0,4 do poly(5,14+i*4,12,10+i*4,4+(i%2)*2,18+i*4,12);l(14+i*4,10,11+i*4,5,7) end
  elseif k==10 then poly(12,31,14,8,3,14,10,21,14);l(12,5,28,12,10)
  elseif k~=15 then poly(a,16,13,k==3 and 12 or 21,k==0 and 8 or 4,25,7,29,13)
  else poly(12,16,12,22,6,25,6,27,12) end
  if k==3 then r(32,15,13,2,15);r(33,15,12,1,9) end
  if k==0 or k==3 then
   shell(11,12,{{9,17},{6,20},{3,23},{0,25},{0,27},{2,25},{5,22},{9,18},{12,15}},a,b,9)
   r(19,13,9,1,10);eye(32,15)
  else
   shell(10,10,{{11,20},{8,24},{6,27},{4,29},{2,31},{0,32},{0,32},{2,32},{4,31},{6,29},{9,26},{12,22},{15,19}},a,b,15)
   if k==11 then for i=0,3 do poly(8,16+4*i,12,18+4*i,11,20+4*i,19,19+4*i,19) end end
   if k==15 then for j=0,1 do for i=0,4-j do r(18+4*i+2*j,12+j*3,2,1,10) end end end
   if k==5 then poly(1,32,17,42,17,37,20);r(36,17,2,2,8);r(39,17,1,1,8);for x=26,30,2 do l(x,14,x-1,17,13) end end
   eye(36,14)
  end
  if k==10 then poly(12,30,17,9,28+t,15,20,23,17);poly(10,26,18,12,26+t,18,20)
  else poly(a,26,17,18,21+t,22,17);l(21,18,25,17,b) end
 end
end
for n=0,1 do
 begin(288,128)
 for f=0,3 do for i=0,5 do ox=i*48;oy=f*32;swimmer(i+10*n,f) end end
 edge();save(n==0 and "shoal" or "rarities")
end

begin(144,128)
for f=0,3 do
 local t=({0,1,0,-1})[f+1];ox=0;oy=f*32
 for i=-1,1 do
  local x=24+i*8
  r(x-1,15,3,9,27);r(x,18,1,7,28)
  l(x,24,x+4+t,27,28);l(x,24,x-4+t,27,28)
  r(x+3+t,25,2,2,7);r(x-4+t,25,2,2,7)
 end
 shell(24,5+t,{{-3,3},{-6,6},{-8,8},{-10,10},{-11,11},{-12,12},{-13,13},{-13,13},{-14,14},{-14,14},{-14,14},{-13,13}},28,27,30)
 r(18,8+t,6,2,29);r(12,15+t,25,1,23)
 for x=18,30,12 do r(x,13+t,2,4,7) end
 ox=48
 poly(13,4,8+t,18,12,24,10,30,12,43,8+t,37,19,24,25,11,19)
 poly(12,5,9+t,22,17,24,23,11,18)
 poly(12,42,9+t,26,17,24,23,37,18)
 poly(10,9,13+t,23,19,38,13+t,30,19,24,21,17,19)
 l(24,12,25+t,6,11);l(25+t,6,29+t,3,11)
 for x=19,27,8 do r(x,14,3,2,7) end
 ox=96
 for x=4,34 do
  local y=fl(16+math.sin((x+f*2)/5)*5)
  local a=math.min(4,fl((x-2)/4))
  r(x,y-a,1,2*a+1,25);r(x,y-a,1,2,24);r(x,y+a,1,1,7)
 end
 local y=fl(16+math.sin((34+f*2)/5)*5)
 poly(24,30,y-4,36,y-6,42,y-3,45,y,40,y,37,y+4,30,y+4)
 poly(1,35,y,43,y,40,y+2,37,y+2);eye(36,y-3);r(39,y,1,3,8)
end
edge();save("predators")
local function glare(x,y,z)
 e(x,y,7,7,1);e(x,y,6,6,6);e(x,y,5,5,7);e(x+z,y,2,5,1);r(x-3,y-4,3,2,9)
end
local function sides(x,fn)
 local u=ox
 for _,a in ipairs({-1,1}) do ox=u+x;dir=a;fn(a) end
 ox=u;dir=1
end
begin(128,96)
sides(64,function()
 for j=0,2 do
  local x=34+j*9;local y=68-j*5
  poly(17,x-8,y,x+2,y-4,x+7,y+6,x+2,y+19,x,y+7)
  poly(21,x-4,y,x+1,y-2,x+6,y+5,x+4,y+9)
  r(x+2,y+6,4,2,6)
 end
end)
e(64,58,48,21,17);e(64,55,47,19,21);e(64,51,43,14,5)
poly(17,18,48,32,49,45,38,83,38,96,49,110,48,101,63,78,70,50,70,27,63)
sides(64,function()
 poly(4,1,55,31,49,45,48,35,60,9,65)
 glare(24,58,1)
 poly(22,4,54,31,46,46,47,26,53,9,59)
 l(7,54,34,47,7)
 for j=0,2 do r(5+6*j,69-j,3,3,8) end
end)
layer("Breakwater lantern")
r(45,34,39,12,3);r(49,20,31,16,19);r(51,21,27,13,7);r(60,22,9,11,9)
for x=48,78,10 do r(x,20,3,16,17) end
r(44,34,41,3,5);r(46,34,37,1,7);r(53,38,23,6,4)
poly(13,43,19,57,12,63,6,71,12,85,19)
poly(12,44,19,63,7,57,18);r(42,19,45,2,17);r(45,18,37,1,7);e(64,6,3,3,7)
edge();s.layers[1].name="Crab";I=s.layers[1]:cel(1).image;edge();save("keeper")
begin(128,48)
for j=0,1 do
 ox=64*j
 local t=6*j
 poly(4,5,20,13,11,26,6,43,6,55,11,60,18-t,47,15-t,32,15,24,23,30,30,47,30+t,56,26+t,50,35+t,29,39+t,12,35,6,28)
 poly(22,6,20,14,12,27,7,43,7,56,13-t,38,12,25,16,16,26,12,31)
 poly(5,15,33,23,25,30,31,47,31+t,36,35+t,22,36)
 l(13,15,25,9,7);r(26,9,10,2,7)
 for x=32,48,8 do poly(8,x,15-t,x+4,15-t,x+1,19-t) end
end
edge();save("pincer")
begin(640,192)
for f=0,1 do
 local t=f*4;oy=f*96;ox=0
 -- Broad cloth sail and silver sword
 poly(13,40,47,49,27,58,15,71,9+t,93,7+t,85,21,84,38,91,47)
 poly(12,45,44,57,20,70,12+t,88,9+t,80,31,81,39)
 for j=0,3 do l(52+8*j,40,62+7*j,17-j*2+t,11) end
 poly(13,79,49,117,25+t,109,48,120,68+t,87,58)
 poly(12,89,48,115,29+t,104,46)
 poly(13,24,50,47,41,67,38,99,48,94,55,63,63,43,61,23,55)
 poly(11,26,51,52,43,71,42,95,50,59,48)
 poly(15,5,53,55,49,91,52,67,59,44,60)
 poly(9,4,53,52,51,64,54,40,56)
 poly(13,46,53,75,56,91,76-t,66,69);poly(12,52,55,72,57,83,70-t)
 e(42,48,6,5,14);e(42,48,5,4,10);r(39,47,5,3,1);p(40,47,9)
 poly(13,33,42,52,43,48,48);l(34,42,49,44,10)
 ox=128
 for i=0,15 do local a=i*math.pi/8;local b=42+t-2
  local function at(v,r) return fl(.5+v*r) end
  poly(19,64+at(math.cos(a-.14),29),47+at(math.sin(a-.14),29),64+at(math.cos(a),b),47+at(math.sin(a),b),64+at(math.cos(a+.14),29),47+at(math.sin(a+.14),29))
 end
 e(64,47,33+f,32+f,5);e(64,44,31,29,6);e(64,52,29,23,7);e(64,58,25,16,8)
 for _,z in ipairs({{54,26},{61,20},{73,25},{83,30},{45,33}}) do e(z[1],z[2],3,3,5);r(z[1]-1,z[2]-2,3,2,7) end
 sides(64,function()
 e(14,44,6,7,4);e(14,44,5,6,8);e(12,45,3,4,1);r(11,42,2,2,9)
 poly(4,5,39,13,33,22,32,14,35)
 poly(6,23,49,39,43+t,38,55+t,26,59)
 end)
 e(64,59,8,6,5);e(64,59,6,3+f,1);r(61,56,6,2,9)
 ox=256
 l(63,38,54,22,11);l(54,22,62,15,11);l(62,15,55,6,11)
 sides(64,function()
 poly(13,0,31,13,36,33,34,57,19+t,53,43,44,58,18,69,0,79)
 poly(12,0,43,19,41,44,32,55,23+t,44,49,22,62,0,73)
 poly(10,5,59,28,47,23,54,46,42,30,56,26,55,13,63)
 poly(14,0,37,13,39,43,30,21,44,8,56,0,55)
 poly(1,5,45,25,38,19,49,10,50);poly(10,9,46,21,41,16,47);r(13,45,3,2,9)
 for i=0,2 do r(32+4*i,36-i*2,2,2,7) end
 end)
 ox=384
 poly(14,45,43,62,14,74,9,71,22,78,19,77,40)
 poly(16,54,36,69,15,64,35)
 poly(14,79,45,102,37,120,16+t,115,44,122,66,95,54,82,57)
 poly(13,90,46,115,32,109,46,115,58)
 poly(13,6,48,17,40,40,33,65,33,97,44,98,53,64,66,33,69,17,65,9,60,18,56)
 poly(16,7,48,22,40,47,34,68,35,90,45,56,43)
 poly(15,10,60,45,50,90,51,64,63,33,67,18,64)
 poly(1,8,51,44,51,33,60+t,18,60+t)
 for j=0,5 do local x=13+j*5;poly(9,x,51,x+4,51,x+2,55+j%2);if j<4 then poly(8,x+4,60+t,x+7,60+t,x+5,57+t) end end
 for i=0,2 do l(50+4*i,43,47+4*i,51,14) end
 e(31,43,5,4,1);e(30,43,3,3,22);r(29,42,2,3,8)
 poly(14,21,37,40,39,36,43);l(35,34,28,47,15)
 poly(14,49,56,68,53,95,73-t,74,72);poly(16,53,56,66,55,85,69-t)
 ox=512
 poly(30,64,5,83,24,95,36,87,47,64,56,41,47,33,36,45,24)
 e(64,40,23,28,27);e(64,35,17,20,28);e(64,32,10,10,8);e(68,29,9,9,27)
 sides(64,function()
 poly(27,4,57,16,49,29,64,45,64-t,54,54-t,52,69,42,76-t,24,73,9,64)
 poly(28,16,61,30,68,47,65-t,39,71-t,28,71)
 poly(30,1,57,11,59,27,78-t,37,79-t,30,86-t,18,83,6,70)
 for j=0,2 do r(20+j*4,78-t+j,3,2,23) end
 end)
 e(64,53,23,13,30);e(64,53,19,10,1)
 for _,x in ipairs({54,74}) do e(x,53,7,8,28);e(x,53,6,7,8);r(x-5,52,11,3,1);r(x-2,51,4,5,1);p(x+1,51,9) end
end
edge();save("abyss")

begin(288,32)
for i=0,8 do
 ox=16+i*32;oy=16
 if i==0 then
  e(0,0,11,11,18);e(0,-1,10,9,7);e(0,0,8,8,13);e(0,0,6,6,11);e(0,0,4,4,13);r(-1,-2,3,4,8);l(0,1,9,7,17);e(9,7,2,2,6)
 elseif i==1 then
  e(0,-9,3,3,19);e(0,8,3,3,18);e(0,0,8,9,6);e(-2,0,6,8,7);r(-10,5,21,3,18);r(-9,5,19,1,8);r(-5,-5,2,5,8)
 elseif i==2 then
  e(-2,2,9,9,15);e(-2,1,6,7,1);r(-11,-9,3,12,9);r(-8,-8,17,7,0);poly(8,5,4,8,-7,11,1);r(-12,-10,5,4,6)
 elseif i==3 then
  for _,v in ipairs({-1,1}) do dir=v;poly(16,0,0,6,-11,8,-10,6,-4,3,0,8,10,5,11);l(2,2,6,10,22);l(3,0,7,10,6) end;dir=1;e(0,0,3,3,7)
 elseif i==4 then
  e(0,0,11,11,21);e(0,-1,10,9,22);r(-3,-10,7,21,8);r(-10,-3,21,7,8);e(0,0,6,6,17);e(0,0,5,5,0)
 elseif i==5 then
  e(0,-8,5,5,19);e(0,-8,4,4,0);r(-7,-6,15,16,18);r(-5,-5,11,12,6);r(-3,-3,7,9,7);r(-1,0,3,5,9);r(-8,8,17,3,19);r(-8,-7,17,3,7)
 elseif i==6 then
  for j=-1,1 do local y=j*6;poly(18,-11,1+y,9,y-5,11,y, -9,y+6);l(-10,1+y,9,y-4,7);p(-6,y+3,1);p(6,y,1) end
 elseif i==7 then
  r(-9,-7,19,16,12);e(0,8,9,2,13);r(-8,-5,17,11,11);e(0,-7,9,3,15);e(0,-7,7,2,17);e(0,0,5,3,8);poly(8,-4,0,-7,-3,-7,3);p(3,0,1)
 else
  e(0,3,9,9,12);e(-1,2,7,7,11);r(-4,-9,9,7,15);r(-5,-10,11,4,19);r(-4,-5,9,2,7);r(-6,0,3,5,9);r(0,7,5,1,10)
 end
end
edge();save("wares")
