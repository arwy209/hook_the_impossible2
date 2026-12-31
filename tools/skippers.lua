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

local function style(i)
 local who=({0,1,0,1,2,3,2,3})[i+1]
 local a=({{33,34,35,36},{56,14,13,48},{56,44,45,46},{45,52,53,54}})[who+1]
 return who,a[1],a[2],a[3],a[4],({54,34,48,13,44,33,54,49})[i+1],({35,37,50,38,38,22,46,37})[i+1]
end
local function card(i)
 local who,d,m,b,h,coat,trim=style(i)
 local skin=who==3 and 41 or 42
 if who==0 then

  e(14,12,8,9,d);e(14,12,7,8,b)
  poly(m,9,11,15,7,15,18,6,28,8,22)
  poly(h,7,13,10,6,16,5,11,8)
  poly(21,18,13,6,7,10,16,4,21,16,18)
  poly(d,13,8,6,18,7,27,3,36,8,34,6,40,15,32,17,14)
  poly(b,13,9,8,19,9,26,6,34,12,29,12,34,16,17)
  l(9,19,14,8,h);r(13,7,5,2,37);l(18,8,21,14,14)
 elseif who==2 then
  poly(d,18,19,14,39,4,55,9,54,6,61,22,57,34,50,47,61,52,56,46,38,44,18)
  poly(m,19,25,15,43,9,52,17,48,12,56,27,47,37,39,45,54,39,26)
  l(18,30,14,47,b);l(41,27,46,51,b)
 elseif who==3 then
  poly(21,21,14,9,6,11,15,5,18,19,19)
  poly(22,18,15,11,10,13,15,8,17)
 end
 -- Offset stance, knees and boots
 for j=0,1 do
  local x=24+j*11
  local dx=j==0 and (who==2 and 4 or -2) or (who==3 and 4 or 0)
  poly(56,x,52,x+6,52,x+dx+5,74,x+dx,74)
  poly(who==1 and 13 or 41,x+1,53,x+5,53,x+dx+4,67,x+dx+1,66)
  r(x+dx,65,6,9,14);r(x+dx,65,6,2,trim);r(x+dx+1,68,2,5,48)
  r(x+dx,68,3,1,19);r(x+dx,70,3,1,19)
  r(x+dx-1,73,9,4,56);r(x+dx+2,73,5,2,18);r(x+dx+5,74,3,1,37)
 end
 poly(56,22,34,30,31,40,34,42,41,38,46,40,54,22,54,24,45,20,40)
 poly(coat,23,35,30,33,39,35,40,40,36,48,26,48,23,40)
 poly(14,26,35,36,35,32,43)
 l(24,36,31,43,trim);l(31,43,38,36,trim)
 r(25,47,13,3,17);r(31,47,4,3,37);r(32,48,2,1,17)
 if who==1 or i==5 or i==7 then
  poly(14,24,50,38,50,41,59,34,59,32,55,29,59,23,59)
  for j=0,2 do r(28,39+j*3,2,1,37);r(35,39+j*3,2,1,37) end
 else
  local hem=i==2 and 62 or 59
  poly(14,25,50,37,50,44,hem-1,34,hem,18,hem-2)
  poly(i==0 and 48 or coat,26,50,36,50,42,hem-2,31,hem-2,20,hem-3)
  l(20,hem-3,34,hem-1,trim);l(34,hem-1,43,hem-2,trim)
  for j=0,2 do l(26+j*4,51,23+j*6,hem-4,14) end
 end
 poly(coat,21,35,16,44,17,51,21,51,21,45,25,39)
 r(16,49,6,3,trim);e(19,54,2,3,skin)
 poly(coat,39,35,44,43,48,40,49,44,43,49,37,42)
 if i==0 or i==5 then
  poly(21,21,34,10,39,15,40,9,45,18,43,25,36,32,41,38,35)
  l(13,39,22,35,22);poly(22,29,38,33,39,29,46)
 elseif i==2 then crescent(32,41,4,48);l(21,35,14,51,50)
 elseif i==6 then poly(45,24,34,12,49,9,61,20,52,23,39);l(11,58,23,35,54)
 elseif i==7 then r(25,42,12,3,37);r(27,42,8,2,13)
 elseif i==4 then poly(54,20,34,16,45,22,50,26,38);r(31,40,2,5,37)
 elseif i==3 then r(19,35,7,3,37);r(37,35,5,3,37) end
 if i==7 then
  for _,x in ipairs({24,35}) do r(x,56,5,9,14);r(x+1,59,3,2,49) end
  r(23,50,5,6,19);r(24,51,3,3,38)
 elseif i==6 then
  poly(54,25,48,38,49,43,58,45,64,33,61,22,63)
  l(24,60,39,51,45);l(24,61,42,58,46)
 elseif i==0 then
  r(21,49,7,6,17);r(22,50,5,3,19);r(24,51,2,1,38)
  l(24,37,36,47,17);l(24,38,35,47,19)
 elseif i==3 then
  r(27,39,2,2,38);r(35,39,2,2,38);r(27,44,2,2,38);r(35,44,2,2,38)
  r(19,35,7,2,37);r(37,35,5,2,37)
 end

 -- Face planes, asymmetric fringe and iris glints.
 e(30,19,16,15,d);e(30,18,15,14,m)
 poly(d,14,17,12,33,16,30,14,39,23,34,27,30,43,38,42,30,46,34,45,17)
 poly(b,15,16,14,29,18,26,16,35,22,30,20,19)
 e(32,22,13,12,40);e(33,23,12,11,skin)
 e(20,26,3,3,41);r(19,29,2,2,38)
 poly(43,23,22,33,16,44,20,44,27,39,32,32,34,24,30)
 for _,x in ipairs({25,37}) do
  local y=who==2 and 22 or 21
  local a=who==2 and 19 or (who==3 and 45 or 48)
  local z=who==2 and 37 or (who==3 and 47 or 50)
  if who==3 and x==37 then l(x,y+3,x+5,y,56);r(x+3,y,3,1,56)
  else
   r(x-1,y,7,6,9);r(x,y-1,6,2,56);r(x-1,y,8,1,56)
   r(x+1,y,5,6,56);r(x+1,y+3,5,2,a);r(x+2,y+5,3,1,z);r(x+3,y+2,2,2,56)
   r(x+1,y,2,2,9);p(x+5,y+4,9)
   local outer=x==25 and x-2 or x+6
   r(outer,y-1,2,1,56);p(outer,y-2,56)
  end
  r(x+(x==25 and -2 or 2),28,5,1,41);p(x,29,40);p(x+2,29,40)
 end
 if who==0 or who==3 then r(32,29,4,2,39);r(33,30,2,2,40)
 else r(33,30,2,1,39);p(35,29,39) end
 poly(m,15,16,22,7,35,5,44,12,46,23,42,18,42,20,32,14,35,21,29,16,23,19,25,15,21,21,22,32,17,26)
 poly(b,15,19,17,11,27,5,35,6,43,12,35,10,40,16,29,10,31,15,26,12,20,20,21,15)
 poly(h,16,15,21,8,30,6,24,10,26,10,23,12,21,11)
 r(35,9,4,1,h);r(39,10,2,1,h);r(20,12,2,1,43)
 if who==2 then
  poly(m,19,17,25,9,38,7,44,15,44,19,38,17,38,19,29,18,30,15,26,19,21,19,22,32,19,29)
  r(24,13,6,1,b);r(35,14,5,1,b)
 elseif who==3 then
  poly(b,16,19,10,28,15,27,11,34,19,30,21,20)
  poly(h,17,22,13,27,18,25,15,30,20,26)
 end
 if who==0 then
  e(16,16,3,3,37);e(16,16,2,2,21);r(15,15,2,2,9);l(18,20,22,17,38)
  if i==2 then crescent(18,14,4,33) end
 elseif who==2 then
  poly(54,29,6,32,6,38,17,34,12)
  l(18,27,18,34,37);crescent(17,35,3,44)
  if i==6 then e(17,16,4,4,46);e(15,14,2,2,54);r(17,15,2,2,37) end
 elseif who==3 then
  r(15,12,29,3,i==7 and 49 or 21)
  for _,x in ipairs({24,37}) do e(x,12,6,5,56);e(x,12,5,4,37);e(x,12,4,3,13);l(x-2,13,x+1,10,51) end
 else
  e(30,10,15,6,56);e(30,10,14,6,coat);r(17,12,27,2,37);r(20,14,28,3,56);e(32,12,3,3,38)
 end
 l(41,54,55,13,56);l(42,54,56,13,19);l(56,13,59,6,37);l(59,7,59,34,53)
 r(58,33,2,4,37);r(56,36,3,1,37);p(56,35,37)
 e(44,49,4,4,56);e(44,49,3,3,37);e(44,49,2,2,13)
 e(47,40,3,3,39);e(47,39,2,2,skin)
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
  e(1,6,5,5,d);e(0,5,4,4,b);r(-2,3,4,1,h)
  poly(d,-1,5,-6,11,-10,13+a,-7,14,-10,18+a,-1,15,3,7)
  poly(b,0,6,-5,12,-8,13+a,-4,13,-6,16+a,0,12)
 elseif who==2 then
  poly(44,4,8,-1,17,-7,22+a,-3,22,-6,26,9,21,15,14)
  l(3,13,-4,21+a,45)
 end
 poly(c,5,16,14,16,13,22,17,28,2,28,5,22)
 r(4,23,11,2,17);r(10,23,3,2,37)
 poly(t,3,15,15,17,10,20,1,17,-6,20+a,-3,17,-7,16+a)
 e(10,9,9,9,d);e(10,8,8,8,m)
 e(12,11,7,6,40);e(13,11,6,6,who==3 and 41 or 42)
 for _,x in ipairs({9,16}) do
  if f==3 then r(x,12,3,1,56)
  else r(x-1,10,4,1,56);r(x,10,3,4,56);r(x,10,2,2,9);r(x+1,13,2,1,who==2 and 37 or 50) end
 end
 r(13,15,3,1,39);p(14,16,40);r(17,14,2,1,40);r(8,14,2,1,40)
 poly(b,2,9,5,3,11,1,16,4,19,9,14,6,15,10,11,7,6,11,6,15,2,12)
 l(4,7,9,3,h)
 if who==0 then
  e(4,8,2,2,37);r(3,7,2,2,43);if i==2 then crescent(4,6,3,33) end
 elseif who==1 then
  e(10,4,9,4,c);r(2,5,17,1,37);r(5,6,17,2,56);r(12,4,2,2,38)
 elseif who==2 then
  l(9,1,15,8,54);r(4,13,1,4,37);r(5,16,2,1,38)
  if i==6 then e(4,7,2,2,46);p(4,7,38) end
 else
  r(1,4,18,3,i==7 and 49 or 21)
  for _,x in ipairs({9,16}) do e(x,5,3,3,37);e(x,5,2,2,13);r(x-1,4,2,1,9) end
 end
 poly(i==4 and 54 or c,5,19,8,19,11,23,15,23,15,26,8,26,5,23)
 if i==2 then crescent(8,21,3,48) elseif i==7 then r(7,20,6,2,13) end
 r(13,23,2,4,t);r(15,23,5,3,41);r(16,23,3,1,43);r(18,21,3,2,42)
end
for i=0,7 do for f=0,3 do
 ox=f*64+21;oy=i*64+6+(f==1 and 1 or 0);aboard(i,f)
end end
edge();save("deck")
begin(64,256)
for i=0,7 do for f=0,1 do ox=f*32+10;oy=i*32+2;aboard(i,f*3) end end
-- Circular HUD inset, leave one pixel for each frame's ink.
for y=0,255 do for x=0,63 do
 if (x%32-15.5)^2+(y%32-15.5)^2>13.5^2 then I:drawPixel(x,y,0) end
end end
edge();save("crew_watch")
