-- Original pixel masters. Run in Aseprite batch mode from project root.
local ink="10162f"
local palette={ink,"21234a","3d3059","85405a","c3524d","f58548","ffc868","fff2bf","fff9eb","75e7cd","34b3b2","207799","234a77","182d53","a0bace","59618b","493049","9e644a","de9451","ffdf88","ab3658","f64946","f89786","75b058","397361","255163","65337a","b86d99","e6a3a0","513965","2b426c","ec6b4e"}
for col in ("4d2040 9e3046 de493c ff783d ffb653 ffe597 b85c65 ec8977 ffb492 ffd4ad fff0cd 302249 594277 9676ad e5b9c9 245683 359da5 62dfcf c1faff 7182ab acbada dfe6ff 351c37 140f2a"):gmatch("%x+") do table.insert(palette,col) end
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
local function pilot(id)
 local ginger=id==0 or id==2
 local boy=id==1 or id==3
 local moon=id==4
 local ice=id==5
 local d,m,b,h=33,34,35,36
 if boy then d,m,b,h=56,14,13,48 elseif moon then d,m,b,h=56,44,45,46 elseif ice then d,m,b,h=45,52,53,54 end
 local coat=({54,34,48,13,44,33})[id+1]
 local trim=({35,37,50,38,38,22})[id+1]
 local skin=ice and 41 or 42
 if ginger then
  e(13,17,10,13,d);e(13,16,9,11,b);e(12,14,7,7,h)
  poly(d,5,16,2,26,2,39,5,35,2,48,13,41,20,23)
  poly(b,6,14,2,27,3,34,8,26,5,42,12,33,15,16)
  l(7,12,11,8,38);r(11,8,4,2,38)
  e(18,19,5,6,14);l(14,18,20,13,50)
 elseif moon then
  poly(d,12,31,8,47,2,59,8,57,5,72,55,74,61,61,56,47,53,28)
  poly(m,13,38,7,56,13,53,9,68,20,54,22,37)
  l(13,40,9,56,b);l(54,41,57,60,b)
 elseif ice then
  poly(33,18,19,3,6,6,19,2,22,19,26);poly(22,17,20,6,10,9,19,4,21)
 end
 e(32,28,23,22,d);e(32,27,22,20,m)
 poly(d,9,27,7,43,12,40,11,49,19,43,24,51,44,49,53,45,58,48,55,31)
 poly(m,11,29,10,41,15,38,13,45,30,37,49,44,54,42,50,26)
 -- little boots, flared coat and sailor collar
 for _,x in ipairs({25,37}) do
  r(x,66,7,10,56);r(x+1,67,5,6,53);r(x-1,73,10,4,56);r(x+1,74,6,1,48)
 end
 poly(56,23,46,39,46,48,53,45,61,48,68,39,71,22,71,15,67,20,57,16,54)
 poly(coat,24,47,39,47,46,54,42,59,46,67,38,69,22,69,17,66,22,57,18,54)
 poly(14,24,49,40,49,34,59,31,59)
 l(23,51,33,58,trim);l(33,58,43,51,trim)
 if id==0 or ice then
  poly(33,16,49,32,52,44,49,38,55,30,56,20,53,9,56)
  poly(22,11,52,21,49,32,53,41,51,32,55,19,51)
  poly(35,31,54,35,55,30,63,26,62)
 elseif id==2 then
  poly(44,22,57,31,61,42,56,49,68,37,71,16,69)
  poly(48,21,59,32,63,45,57,51,68,35,72,14,68);l(15,68,32,71,51);l(32,71,50,68,51);l(18,67,46,67,50);crescent(33,60,4,44)
 elseif moon then
  poly(54,15,50,21,51,28,64,16,62);l(19,52,25,62,37);r(31,56,3,6,37)
 elseif boy then
  for j=0,1 do r(27+10*j,60,2,2,37);r(27+10*j,65,2,2,37) end
  if id==3 then r(16,51,9,3,37);r(41,51,7,3,37) end
 end
 -- Three-quarter face
 e(34,32,19,17,39);e(35,33,18,15,skin);e(35,35,17,13,skin)
 e(15,35,4,5,39);e(15,35,3,4,41)
 for _,x in ipairs({22,42}) do
  local y=moon and 33 or 32
  r(x-2,39,6,2,40);p(x,39,43);p(x+2,39,43)
  if ice and x==42 then
   l(x,36,x+6,33,56);l(x,37,x+6,34,56)
  else
   local c=moon and 37 or 50
   r(x-1,y,9,6,9);e(x+3,y+1,4,5,56)
   r(x-1,y-3,9,2,56);r(x,y+3,7,2,c);r(x+2,y+2,3,2,56)
   r(x,y+1,7,3,moon and 19 or 48);r(x+1,y+3,6,2,c);r(x+2,y,3,3,56);r(x,y-2,3,3,9);p(x+5,y+2,9);p(x+1,y+3,9)
   if x==22 then l(x-3,y-4,x,y-2,56);l(x-2,y-1,x,y-1,56)
   else l(x+7,y-2,x+9,y-4,56) end
  end
 end
 if id==0 or ice then
  r(32,41,7,2,33);r(33,43,5,2,39);r(34,43,3,2,40);r(33,41,4,1,9)
 else l(33,41,35,42,39);l(35,42,38,41,39) end
 -- Fringe with a continuous highlight on the light side
 poly(d,12,24,19,13,36,9,49,15,54,27,55,35,49,26,44,24,46,29,35,22,37,28,32,32,33,24,28,28,21,28,24,24,19,31,18,41,13,32)
 poly(m,11,24,21,11,36,8,48,14,53,27,44,21,42,24,34,19,34,26,30,21,24,26,26,21,19,28,17,35,14,26)
 poly(b,12,23,18,13,29,9,38,10,47,14,35,13,40,18,29,15,18,24,22,18)
 poly(h,15,20,20,14,30,11,26,15,30,14,24,18,22,17)
 if ginger then
  l(14,25,22,21,38);l(15,27,22,24,9);r(13,35,2,2,38)
  if id==2 then crescent(15,20,5,33) end
 elseif moon then
  poly(54,31,8,34,8,41,16,44,25,38,16)
  l(13,37,13,43,37);crescent(13,45,4,44)
 elseif ice then
  r(11,14,42,4,21)
  for _,x in ipairs({25,43}) do
   e(x,15,9,8,56);e(x,15,8,7,37);e(x,15,7,6,13)
   l(x-5,16,x+1,10,50);l(x-3,17,x+3,11,9)
  end
 else
  e(32,12,22,9,56);e(32,12,21,8,coat);r(13,13,39,4,coat);r(13,16,39,2,37)
  poly(56,13,18,51,18,57,22,32,21,15,20);e(34,15,4,4,37);e(34,14,2,2,38)
 end
 -- Hook, brass reel, raised hand
 l(41,65,56,23,56);l(42,65,57,23,19);l(57,23,60,12,37)
 r(59,12,2,2,38);l(60,14,60,40,53)
 r(59,40,2,4,37);r(57,43,3,1,37);r(57,41,1,2,37)
 e(43,61,4,4,56);e(43,61,3,3,37);e(43,61,2,2,13)
 e(46,54,5,5,56);e(46,54,4,4,40);e(47,53,3,3,skin)
 if id==0 then r(37,60,6,5,48);r(38,61,4,1,53);l(21,65,41,65,52) end
 if moon then poly(54,41,56,46,55,49,66,33,69);l(40,66,47,62,37) end
 e(18,58,5,5,56);e(18,58,4,4,coat);e(17,60,3,3,skin);r(15,61,4,1,41);r(16,58,3,1,43)
end
begin(384,80)
for id=0,5 do ox=64*id;pilot(id) end
edge()
app.command.ChangePixelFormat{format="indexed",dithering="none"}
save("skippers")

-- Larger on-deck chibi, no scaled sprites in the combat viewport.
begin(256,384)
for i=0,5 do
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
for i=0,5 do for f=0,3 do
 ox=f*64+20;oy=i*64+4+(f==1 and 1 or 0)
 local d,m,b,h=33,34,35,36
 local red=i==0 or i==2
 local boy=i==1 or i==3
 if boy then d,m,b,h=56,2,13,48 elseif i==5 then d,m,b,h=44,52,53,54 elseif i==4 then d,m,b,h=56,44,45,46 end
 local swing=({0,1,0,-1})[f+1]
 if red then
  e(2,7,6,6,d);e(1,6,5,5,b);r(-2,3,5,2,h)
  poly(d,2,5,-5,9,-9,19+swing,-6,17,-7,22+swing,0,17,4,9)
  poly(b,2,5,-4,10,-7,17+swing,-3,14,-4,18,1,13)
 elseif i==4 then
  poly(44,3,10,-1,20,-8,25+swing,-3,25,-6,28,16,26,22,20,20,13)
  l(3,15,-4,24,b);l(4,17,0,23,h)
 end
 e(12,12,11,11,d);e(12,11,10,9,m)
 e(14,15,9,8,40);e(15,15,8,7,i==5 and 41 or 42)
 for _,x in ipairs({9,18}) do
  if f==3 or (i==5 and x==18) then l(x,16,x+3,15,56)
  else
   r(x,13,4,5,56);r(x-1,13,6,1,56);r(x,14,2,2,9);r(x+1,17,3,1,i==4 and 37 or 50)
  end
 end
 r(8,18,3,1,40);r(15,19,2,1,33)
 poly(b,2,10,6,5,12,2,19,5,23,12,17,8,17,12,13,9,10,12,11,8,6,14,6,19,3,15)
 l(5,8,10,4,h);r(8,5,5,1,h)
 if red then
  l(4,12,9,9,38);l(4,14,8,11,9)
  if i==2 then crescent(5,8,3,d) end
 elseif i==4 then
  l(10,2,17,10,9);l(11,2,15,6,54);l(2,9,2,14,46);r(5,17,1,4,38);r(6,20,2,1,37)
 elseif boy then
  e(12,6,11,5,i==3 and 49 or 34);r(3,7,20,2,37);r(4,9,22,2,56);r(14,5,3,3,38)
 else
  poly(22,6,6,-3,1,1,7,-4,8,7,9)
  r(2,6,20,2,21);for _,x in ipairs({10,19}) do e(x,6,4,3,37);e(x,6,3,2,13);r(x-1,5,2,1,9) end
 end
 local cloth=({54,34,48,13,44,33})[i+1]
 local trim=({35,37,50,38,38,22})[i+1]
 poly(cloth,7,21,14,23,20,22,24,29,20,30,4,30)
 l(7,21,14,24,trim);l(14,24,19,22,trim)
 if i==0 or i==5 then poly(trim,14,22,4,21,-4,23+swing,0,24+swing,-3,26+swing,11,24) end
 if i==2 then crescent(8,25,3,48) end
 r(14,25,2,3,37);r(9,27,5,3,9);r(13,28,5,2,41);r(20,27,4,2,42)
end end
edge();save("deck")
