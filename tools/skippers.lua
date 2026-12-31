-- Original pixel masters. Run in Aseprite batch mode from project root.
local ink="10162f"
local palette={ink,"21234a","3d3059","85405a","c3524d","f58548","ffc868","fff2bf","fff9eb","75e7cd","34b3b2","207799","234a77","182d53","a0bace","59618b","493049","9e644a","de9451","ffdf88","ab3658","f64946","f89786","75b058","397361","255163","65337a","b86d99","e6a3a0","513965","2b426c","ec6b4e"}
for col in ("692a46 ab3d50 e76755 ff9b6c ffb653 ffe597 b85c65 ec8977 ffb492 ffd4ad fff3e3 292043 49406e 786fa7 e5b9c9 245683 359da5 62dfcf c1faff 7182ab acbada dfe6ff 351c37 140f2a"):gmatch("%x+") do table.insert(palette,col) end
local C={0}
for _,h in ipairs(palette) do C[#C+1]=app.pixelColor.rgba(tonumber(h:sub(1,2),16),tonumber(h:sub(3,4),16),tonumber(h:sub(5,6),16),255) end
local s,I,w,h,ox,oy,dir
local fl=math.floor
local function begin(x,y)
 w,h=x,y;s=Sprite(w,h,ColorMode.RGB);I=s.cels[1].image;s.layers[1].name="Shapes";ox,oy,dir=0,0,1
 local pal=Palette(#C);for i=1,#C do pal:setColor(i-1,Color{r=app.pixelColor.rgbaR(C[i]),g=app.pixelColor.rgbaG(C[i]),b=app.pixelColor.rgbaB(C[i]),a=i==1 and 0 or 255}) end;s:setPalette(pal)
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



-- Illustrated crew cards at native 64 x 80. Save slots 2 and 3 are costumes.
local function crescent(x,y,k,bg)
 e(x,y,k,k,37);e(x,y-1,k-1,k-1,38);e(x+2,y-2,k-1,k-1,bg)
end

local function style(i)
 local who=({0,1,0,1,2,3,2,3})[i+1]
 local a=({{33,34,35,36},{56,14,13,48},{56,44,45,46},{45,52,53,54}})[who+1]
 return who,a[1],a[2],a[3],a[4],({54,34,48,13,44,33,54,49})[i+1],({35,37,50,38,38,22,46,37})[i+1]
end
local function path(c,a)
 -- cardinal spline, sampled directly on the native grid
 local pts={}
 local function get(j) return a[(j-1)%#a+1] end
 for i=1,#a,2 do
  for k=0,9 do local t=k/10
   for j=i,i+1 do
    local u,v,w,b=get(j-2),get(j),get(j+2),get(j+4)
    pts[#pts+1]=fl(.5+.5*(2*v+(w-u)*t+(2*u-5*v+4*w-b)*t*t+(3*v-u-3*w+b)*t*t*t))
   end
  end
 end
 poly(c,table.unpack(pts))
end
local function card(i)
 local who,d,m,b,h,c,t=style(i)
 local light=({38,50,47,9})[who+1]
 -- Back locks and loose ends. Head 43px, foot to crown 70px.
 if who==0 then
  path(d,{24,17,17,6,7,8,4,20,8,39,4,50,12,48,18,35,17,24})
  path(b,{21,15,14,7,6,13,7,25,11,37,7,46,15,39,14,22})
  path(h,{6,19,8,11,15,9,11,13,9,23,12,32,8,27})
  l(8,14,13,10,light)
 elseif who==2 then
  path(d,{12,25,10,43,4,56,8,65,21,64,33,57,47,63,54,58,50,46,50,21})
  path(m,{13,31,12,47,7,56,11,63,23,57,31,50,49,61,50,54,46,41})
  path(b,{15,36,8,56,11,60,10,55,18,47})
  l(46,41,50,55,b)
 elseif who==3 then
  path(21,{19,19,6,9,8,20,3,26,18,28})
  path(22,{18,21,8,13,11,21,6,24})
 end
 -- Boots, sailor collar, tide pin
 for j=0,1 do
  local x=23+10*j
  local y=j==0 and 1 or 0
  r(x,58,7,14+y,39);r(x+1,59,5,9,who==1 and 14 or 43)
  r(x,67+y,7,6,14);r(x,67+y,7,2,t)
  e(x+4,72+y,5,3,56);r(x,70+y,6,3,c);r(x+4,72+y,5,2,48)
  r(x+5,71+y,2,1,38)
 end
 path(14,{25,42,38,42,43,51,38,54,43,62,33,64,18,62,23,53,18,52})
 poly(c,23,44,38,44,39,50,36,55,41,61,21,61,25,54)
 if who~=1 then
  for j=0,3 do poly(48,24+j*4,56,27+j*4,56,24+j*6,61,20+j*6,61) end
  r(21,61,20,1,t)
 else r(24,56,14,8,14) end
 path(c,{22,44,17,49,15,56,21,57,25,48})
 e(18,58,3,3,41);r(17,57,4,3,43);r(15,54,7,2,t)
 poly(14,22,44,39,44,31,53)
 l(25,46,31,51,t);l(38,45,31,51,t)
 r(24,54,14,2,17);r(30,54,4,2,37)
 e(31,50,2,2,37);p(31,49,9)
 if i==0 or i==5 then
  path(21,{28,45,13,44,5,49,13,49,8,54,19,51})
  l(10,48,21,45,23);poly(22,28,48,34,48,31,53)
 elseif i==2 then crescent(31,51,4,48)
 elseif i==6 then poly(54,23,45,13,55,11,65,21,61,27,48);l(14,62,21,58,45)
 elseif i==7 then r(23,56,6,6,19);r(24,57,4,3,37)
 elseif i==3 then r(21,46,4,3,37);r(36,46,4,3,37) end
 -- Rounded silhouette and warm half tones
 e(30,25,21,20,d);e(30,24,20,18,m);e(31,21,18,15,b)
 e(34,32,16,13,39);e(34,32,16,12,41);e(35,32,15,12,43)
 r(25,43,18,1,42);r(29,44,11,1,41)
 e(18,36,4,4,41);r(18,35,2,3,40)
 for _,x in ipairs({24,40}) do
  local y=who==2 and 30 or 29
  local iris=({48,13,18,45})[who+1]
  local glow=({50,49,37,47})[who+1]
  if who==3 and x==40 then
   l(x,y+5,x+5,y+2,55);l(x,y+5,x+5,y+6,55)
  else
   e(x+3,y+4,5,4,9)
   r(x,y,7,8,55);r(x-1,y,9,2,56);r(x+1,y-1,5,1,55)
   r(x+1,y+4,6,3,iris);r(x+1,y+7,5,1,glow);r(x+2,y+6,2,1,glow)
   r(x+2,y+2,3,4,56);r(x,y+1,3,2,9);r(x,y+3,2,1,9);p(x+5,y+5,9)
   r(x==24 and x-2 or x+7,y-1,2,1,55)
   r(x+1,y-4,5,1,m)
  end
  r(x-1,38,6,2,41);r(x,38,4,1,40);p(x+2,38,42)
 end
 r(34,40,3,1,39)
 if who==0 or who==3 then r(34,41,3,1,40);p(37,39,39) end
 -- Side swept fringe with locks crossing at unequal heights
 path(m,{10,27,14,15,31,10,46,15,51,30,45,23,38,17,29,25,21,29,19,41,14,38})
 path(b,{11,28,16,13,30,7,41,11,35,18,26,24,18,28,15,36})
 path(h,{12,24,18,12,31,8,37,10,26,12,18,17})
 path(h,{18,24,26,15,36,12,31,17,26,19})
 path(m,{26,27,36,16,38,13,37,20,32,25})
 path(b,{30,24,37,14,36,19})
 path(b,{37,13,40,10,48,17,50,25,46,21,43,22})
 l(40,13,46,18,h);l(14,26,17,21,h)
 r(16,17,3,2,light);r(19,15,4,2,light);r(24,14,2,1,light)
 r(27,15,3,1,light);r(44,17,2,1,light)
 if who==0 then
  poly(49,12,21,5,16,6,24,4,28,14,26,18,20,18,14)
  poly(51,11,22,6,18,8,23,6,26)
  e(13,23,3,3,37);e(13,23,2,2,9);p(13,23,50)
  if i==2 then crescent(16,22,5,34) end
 elseif who==2 then
  path(b,{17,21,29,13,41,11,45,20,46,26,42,23,42,26,35,26,33,22,32,26,22,26,18,34})
  path(m,{19,23,18,36,22,47,17,44,15,34})
  l(25,18,26,24,h);l(36,14,41,21,h);r(22,18,7,1,h);r(32,18,3,1,h)
  crescent(14,24,5,44);r(17,38,1,6,37);e(17,44,1,2,38)
  if i==6 then e(14,22,4,4,46);e(14,21,2,2,54) end
 elseif who==3 then
  path(b,{12,24,10,34,6,40,13,39,10,45,18,41,17,32})
  r(11,15,38,4,i==7 and 49 or 21)
  for _,x in ipairs({24,41}) do
   e(x,16,8,7,56);e(x,16,7,6,37);e(x,16,6,5,13);e(x,15,5,3,48)
   l(x-4,17,x,13,51);l(x-2,18,x+2,14,50)
  end
 else
  e(29,12,20,9,56);e(29,12,19,8,c);r(11,14,37,4,14);r(12,14,35,1,37)
  path(56,{19,18,48,17,54,20,43,22,25,21});l(27,21,49,21,37)
  e(35,13,4,4,37);l(35,10,35,15,14);r(33,14,5,1,14)
 end
 -- Bamboo rod held clear of the face
 l(41,63,59,19,56);l(42,63,60,19,19);l(60,19,60,40,50)
 r(58,39,3,3,37);p(58,38,37)
 e(43,59,4,4,14);e(43,59,3,3,37);e(43,59,2,2,48)
 e(45,52,4,4,39);e(45,51,3,3,43)
end
begin(512,80)
for i=0,7 do ox=i*64;card(i) end
edge();app.command.ChangePixelFormat{format="indexed",dithering="none"};save("skippers")
begin(256,512)
for i=0,7 do
for f=0,3 do
 ox=64*f;oy=i*64+8
 poly(17,5,24,18,19,45,19,58,24,53,33,45,38,19,38,10,34)
 poly(18,6,24,18,20,45,20,57,24,46,29,17,29)
 poly(3,10,24,20,21,44,21,53,24,43,27,19,27)
 poly(4,6,26,19,29,44,29,57,26,52,33,43,37,19,37,11,33)
 poly(12,10,30,20,32,43,32,54,30,48,35,42,36,20,36,14,34)
 r(19,33,25,2,13);r(19,32,25,1,10)
 for _,x in ipairs({18,29,40}) do r(x,30,3,6,17);r(x,30,2,5,19);p(x,31,8) end
 l(6,25,19,28,7);r(19,28,25,1,7);l(44,28,57,25,7)
 r(47,20,4,10,17);r(48,20,2,8,19);r(46,19,6,2,7);r(47,23,4,2,8)

end end


edge();layer("Crew")
local function aboard(i,f)
 local who,d,m,b,h,c,t=style(i)
 local a=({0,1,0,-1})[f+1]
 if who==0 then
  e(0,7,6,6,d);e(0,6,5,5,b)
  poly(m,-5,6,-7,17,-11,21+a,-4,20+a,1,14)
  l(-4,6,-1,3,h);l(-4,11,-6,17+a,b)
 elseif who==2 then
  path(44,{1,9,-4,20,-8,26,3,24,20,24,19,10})
  l(0,15,-4,22,b)
 end
 poly(c,3,18,16,18,16,25,19,29,1,29,4,24)
 r(3,26,13,2,14);r(10,26,3,2,37)
 poly(t,4,19,15,21,9,24,2,21,-7,24+a,-4,21,-8,19+a)
 e(9,10,12,10,d);e(9,9,11,9,m);e(10,8,10,8,b)
 e(12,14,9,7,40);e(13,14,8,7,43)
 for _,x in ipairs({8,16}) do
  if f==3 then r(x,15,4,1,55);p(x-1,14,55)
  else
   r(x-1,12,5,1,56);r(x,12,4,5,55)
   r(x,15,4,2,who==2 and 18 or 48);r(x+1,16,2,1,who==2 and 37 or 50)
   r(x,12,2,2,9);p(x+3,15,9)
  end
  r(x-1,17,3,1,40)
 end
 r(13,18,2,1,39)
 path(m,{-1,9,4,4,14,4,19,8,21,12,14,7,10,11,11,8,6,12,5,18,1,16})
 path(b,{0,10,5,3,13,1,17,5,12,5,7,9,4,10,3,14})
 l(1,8,6,3,h);r(6,3,6,1,h);r(4,5,3,2,43);r(9,5,2,1,43)
 if who==0 then
  poly(49,0,10,-4,7,-4,13,3,12,4,7)
  e(1,11,2,2,37);p(1,10,9)
  if i==2 then crescent(2,9,3,33) end
 elseif who==1 then
  e(8,5,11,5,c);r(-2,6,21,2,14);r(4,8,19,2,56);r(10,5,4,2,38)
 elseif who==2 then
  r(6,8,12,3,b);r(6,8,4,1,h);crescent(1,10,3,44);r(3,16,1,4,37)
  if i==6 then e(1,9,2,2,46);p(1,9,38) end
 else
  r(-2,5,22,3,i==7 and 49 or 21)
  for _,x in ipairs({6,16}) do e(x,6,5,4,37);e(x,6,4,3,13);l(x-2,7,x+1,4,51) end
 end
 poly(i==4 and 54 or c,5,22,8,22,11,25,16,25,16,28,8,28,5,25)
 if i==2 then crescent(8,24,3,48) elseif i==7 then r(7,23,6,2,13) end
 r(13,24,2,4,t);r(15,24,5,3,41);r(16,24,3,1,43);r(18,22,3,2,42)
end
for i=0,7 do for f=0,3 do
 ox=f*64+21;oy=i*64+4+(f==1 and 1 or 0);aboard(i,f)
end end
edge();save("deck")
begin(64,256)
for i=0,7 do for f=0,1 do ox=f*32+6;oy=i*32+2;aboard(i,f*3) end end
-- Circular HUD inset, leave one pixel for each frame's ink.
for y=0,255 do for x=0,63 do
 if (x%32-15.5)^2+(y%32-15.5)^2>13.5^2 then I:drawPixel(x,y,0) end
end end
edge();save("crew_watch")
