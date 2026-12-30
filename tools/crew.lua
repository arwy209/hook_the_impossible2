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

-- Four costumes. Portrait and deck sprite share hair, jacket, scarf and trim.
local function palette_for(i)
 local boy=i%2==1
 return boy and 14 or 4,boy and 13 or 5,boy and 16 or 6,({12,5,27,25})[i+1],({7,10,10,7})[i+1]
end
begin(384,112)
for i=0,3 do
 ox=i*96;oy=0
 local dark,base,lit,coat,trim=palette_for(i)
 local girl=i%2==0
 -- windward hair and loose ribbon
 if girl then
  poly(dark,37,22,19,34,16,57,7,69,19,66,8,81,36,76,46,58)
  poly(base,29,35,20,57,11,66,24,61,16,74,30,66,36,49)
  poly(lit,25,47,20,60,24,57,21,66,29,55)
 else
  poly(dark,30,29,14,36,22,38,11,52,21,50,16,61,24,60,22,72,43,59)
 end
 poly(coat,10,108,15,87,32,78,42,70,57,70,73,78,83,88,89,108)
 poly(14,12,108,19,85,33,80,43,106,67,82,76,82,87,108)
 poly(coat,29,109,29,86,44,80,65,82,75,109)
 poly(29,38,57,56,60,59,80,51,91,37,79)
 poly(8,49,69,56,69,58,80,52,85)
 -- turned cheek
 poly(29,26,31,39,19,65,22,72,35,71,48,71,52,71,54,69,63,59,71,54,72,38,65,30,52)
 poly(8,37,36,60,29,70,37,70,49,70,52,70,54,68,62,59,69,54,69,43,62,38,52)
 e(31,51,5,7,29);r(29,48,4,2,5);r(30,50,3,4,23);r(30,57,2,7,7);r(29,61,4,3,trim)
 -- gaze
 for j=0,1 do
  local x=j==0 and 44 or 63
  local y=girl and 44 or 46
  local w=j==0 and 11 or 6
  r(x,y,w,6,9);r(x+w-5,y,5,6,1);r(x+w-4,y+3,3,3,girl and 11 or 19);p(x+w-2,y+4,trim)
  r(x-1,y-1,w+2,2,1);r(x+2,y-2,w-3,1,1);r(x+w-5,y,2,2,9)
  if girl then r(x-2,y-2,3,2,1);r(x,y+8,6,2,29)
  else r(x,y+5,w,2,8);l(x,y-6,x+w,y-4,dark) end
 end
 r(59,53,2,2,29)
 if girl then
  r(52,59,3,1,4);r(55,60,5,1,4);r(60,59,2,1,4);r(55,61,4,1,23)
  for x=43,49,3 do p(x,55,23) end
  r(47,44,3,2,9);r(64,44,2,2,9)
 else
  poly(29,35,59,46,66,57,69,69,62,62,71,51,73,39,67)
  poly(8,42,60,55,65,66,63,60,69,51,69)
  r(54,61,8,1,17);l(42,53,47,57,23);l(44,53,48,56,23)
  poly(14,38,43,42,40,54,43,54,44,43,42)
 end
 -- fringe in three large locks
 poly(dark,22,47,21,30,27,18,39,11,56,9,68,14,78,26,80,42,71,37,64,30,66,40,54,30,43,39,37,41,35,59,26,46)
 poly(base,22,39,25,25,36,15,56,12,68,16,76,27,77,36,63,24,63,34,55,26,39,38,34,36,33,51,28,39)
 poly(lit,25,31,32,20,48,16,40,21,54,18,37,26,41,22)
 l(27,34,31,28,lit);r(42,18,8,2,trim)
 if girl then
  poly(dark,33,37,41,32,39,54,45,65,35,60)
  poly(base,34,39,39,35,37,53,40,59,36,55)
  -- crescent hair clasp
  e(27,35,7,7,7);e(30,32,6,6,base);r(23,32,2,4,8);r(31,35,5,1,8);r(33,33,1,5,8)
 else
  poly(coat,18,29,19,19,29,11,46,6,65,9,73,16,74,22,50,19,34,24)
  poly(14,17,28,42,18,66,16,83,20,89,24,72,26,54,23,21,35)
  l(22,28,46,20,trim);r(47,19,18,2,trim);e(35,24,5,5,19);r(32,23,7,2,8);r(35,21,1,7,8)
 end
 if girl then
  poly(dark,42,30,62,21,56,32,49,38,42,40,49,33)
  poly(base,42,30,56,22,53,32,45,38,50,31)
  poly(lit,56,15,66,20,72,28,62,22)
  l(26,43,28,49,lit);l(35,42,37,53,lit)
 else
  poly(13,32,27,54,23,46,35,36,40,40,33,30,38)
  poly(14,52,23,66,24,71,34,58,29,61,36,51,29)
  l(28,17,51,12,6);l(53,12,64,14,6)
 end
 -- sailor collar, coat and clasps
 poly(coat,14,86,28,68,41,75,47,98,32,91,30,102)
 poly(coat,59,78,69,69,80,83,71,83,63,97)
 poly(trim,29,68,48,77,64,72,60,83,49,90,35,81)
 poly(17,32,76,48,83,62,77,54,86,48,87)
 poly(trim,50,86,56,85,68,106,59,102)
 l(16,86,27,73,8);l(27,73,38,79,8);l(68,74,76,82,8)
 r(45,88,9,7,18);r(46,88,7,5,7);r(48,89,3,3,12)
 for y=98,106,7 do r(45,y,4,3,19);r(45,y,3,1,8) end
 if girl then
  poly(13,31,83,40,99,36,105,30,88)
  l(20,87,30,78,10);l(68,79,73,84,10)
 else
  poly(17,38,87,43,96,41,108,33,94)
  poly(14,62,86,77,90,73,108,57,109)
  r(63,94,10,2,7);r(65,98,6,2,7)
 end
 if i>=2 then
  for j=0,2 do poly(7,18+j*3,87,23+j*3,82,27+j*3,86,24+j*3,96) end
  r(63,90,11,3,7);r(67,88,3,8,8)
 end
end
edge();save("portraits")
local function face(i,f)
 local d,b,h,c,t=palette_for(i)
 if i%2==0 then
  poly(d,4,5,0,11,-3,15,3,15,6,11);r(0,10,3,4,b)
 end
 r(3,5,14,10,d);r(5,3,10,13,d);r(6,6,11,8,29);r(8,7,9,6,8);r(9,13,6,2,8)
 r(4,4,11,4,b);r(3,6,4,6,b);r(6,3,8,2,h)
 poly(b,6,7,8,11,11,6,14,8,13,5)
 if i%2==1 then r(3,3,15,4,c);r(6,1,9,3,c);r(6,6,14,2,d);r(5,5,10,1,t)
 else r(4,7,3,3,t);r(7,4,4,1,7) end
 for _,x in ipairs({10,15}) do r(x,10,2,f==3 and 1 or 3,1) end
 r(4,15,12,5,c);r(5,15,11,2,t);r(10,16,3,3,t)
end
begin(64,128)
for i=0,3 do for f=0,1 do ox=6+32*f;oy=i*32+5;face(i,f*3) end end
edge();save("crew_watch")
begin(256,192)
for i=0,3 do
for f=0,3 do
 ox=64*f;oy=i*48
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

end
edge();layer("Crew")
for i=0,3 do for f=0,3 do
 ox=64*f+22;oy=i*48+7+(f==1 and 1 or 0);face(i,f)
 oy=i*48;for _,x in ipairs({3,15}) do r(x,26,4,3,29);r(x,26,4,2,8) end
end end
edge();save("crew")
