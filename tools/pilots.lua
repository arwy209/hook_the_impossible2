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
local function legacy(i,f)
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
local function face(i,f)
 if i==1 or i==3 then legacy(i,f);return end
 local x=ox;local y=oy
 local tint=i==5 and 23 or 29
 local blink=f==3
 local d,b,h=4,6,7
 if i==4 then d=1;b=2;h=30 elseif i==5 then d=16;b=15;h=9 end
 if i==0 or i==2 then
  -- ponytail, rising behind the collar
  local a=({0,1,0,-1})[f+1]
  e(2,5,5,5,d);e(1,4,4,4,b)
  poly(d,2,3,-5,6,-7-a,14,-4,12,-6,16,1,12)
  poly(b,1,4,-4,7,-6-a,12,-3,10,-3,13,1,9)
  r(-2,2,4,1,h);r(-3,3,2,2,h);r(3,3,3,4,1)
 elseif i==4 then
  poly(1,5,7,1,13,-3,17,0,17,-4,20,12,18,18,14)
  poly(30,5,10,2,15,-1,17,5,15)
 end
 r(3,5,16,9,d);r(5,3,12,13,d);r(7,2,8,1,d)
 r(4,5,14,8,b);r(6,3,10,11,b)
 r(7,7,11,7,tint);r(9,14,7,2,tint)
 r(8,8,10,5,i==5 and 29 or 8);r(10,13,6,2,i==5 and 29 or 8)
 for _,q in ipairs({9,15}) do
  if blink or (i==5 and q==15) then r(q,11,3,1,1)
  else r(q,9,3,1,1);r(q+1,10,2,3,1);p(q+1,10,9);r(q+1,12,2,1,i==4 and 7 or 12) end
 end
 r(8,12,2,1,23);r(13,14,2,1,4)
 r(5,5,13,2,b);r(7,3,9,2,b)
 poly(b,4,5,8,5,7,14,5,12)
 poly(b,7,6,10,9,12,6,14,8,15,6,18,7,16,4)
 r(8,4,5,1,h);r(6,5,3,1,h)
 if i==4 then
  l(10,3,14,8,9);l(11,3,14,7,9);r(7,3,3,1,15);l(3,6,6,3,16);r(3,7,1,4,16)
  r(5,12,2,5,8);r(5,14,2,1,22)
  r(6,16,11,4,2);r(6,16,5,4,8);r(14,16,2,4,7);r(16,16,2,3,9)
 elseif i==5 then
  r(7,16,10,4,21);r(10,16,4,4,1);r(6,17,3,3,22)
  poly(22,2,4,-2,1,4,1,6,3,9,0,8,4)
  r(4,3,14,2,22);r(4,5,3,5,21)
  for _,q in ipairs({9,15}) do e(q,4,3,2,19);r(q-2,3,5,3,13);r(q-1,3,2,1,9) end
  r(3,8,2,5,9);r(5,12,2,3,9);r(17,12,2,3,9)
 else
  r(4,7,3,1,8);r(5,6,3,1,8);r(5,9,2,1,9)
  r(6,16,10,4,9);r(8,16,3,4,i==2 and 27 or 12)
  r(6,15,9,2,i==2 and 10 or 22);r(9,18,2,1,7)
 end
end
begin(64,192)
for i=0,5 do for f=0,1 do ox=10+32*f;oy=i*32+5;face(i,f*3) end end
edge();save("crew_watch")
begin(256,288)
for i=0,5 do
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
 poly(i==4 and 27 or 21,24,21,12,17+f,8,18+f,12,22+f,25,24)
 poly(i==4 and 7 or (i==2 and 10 or 22),24,20,14,18+f,11,19+f,17,21+f)
end

end
edge();layer("Crew")
for i=0,5 do for f=0,3 do
 ox=64*f+22;oy=i*48+7+(f==1 and 1 or 0);face(i,f)
 oy=i*48;for _,x in ipairs({3,15}) do r(x,26,4,3,29);r(x,26,4,2,8) end
end end
edge();save("crew")

-- Offline palette projection: sample the centre of each logical pixel, no alpha or filtering in game.
local src=app.open(app.params["root"].."/art_source/audition.png")
local raw=src.cels[1].image:clone()
src:close()
local ramps="100f21 20172e 30213b 4b3154 705078 9f7590 161b35 23335a 354778 536793 807faa bdb1d1 e0d6e1 fff8e9 492038 7a2e40 a33b40 d14a44 f36546 ff8d4e ffc579 893844 ac5655 d97869 f99a81 ffb398 ffd1af ffe4c7 d29c88 a97972 743f43 56303b 0e2940 144764 196588 208499 47b5ba 81d8d4 397fca 66b6ec a4d5ff d8eeff 762847 bd2945 ef3450 f88782 f1b0aa ecb594 ffe89b b77748 815843 546482 3a4058"
local pal={}
local pc=app.pixelColor
for hex in ramps:gmatch("%x%x%x%x%x%x") do
 local a,b,c=tonumber(hex:sub(1,2),16),tonumber(hex:sub(3,4),16),tonumber(hex:sub(5,6),16)
 table.insert(pal,{a,b,c,pc.rgba(a,b,c,255)})
end
begin(768,312)
local sw=Palette(#pal)
for j,c in ipairs(pal) do sw:setColor(j-1,Color(c[4])) end
s:setPalette(sw)
for j=0,2 do
 for y=0,311 do for x=0,191 do
  local px=fl((j+(x+.5)/192)*raw.width/3)
  local py=fl((y+.5)*raw.height/312)
  local a,b,c=0,0,0
  for dy=-1,1 do for dx=-1,1 do
   local v=raw:getPixel(px+dx,py+dy)
   a=a+pc.rgbaR(v);b=b+pc.rgbaG(v);c=c+pc.rgbaB(v)
  end end
  a=a/9;b=b/9;c=c/9
  local best,out=1e9,0
  for _,k in ipairs(pal) do
   local dist=(a-k[1])^2*2+(b-k[2])^2*3+(c-k[3])^2
   if dist<best then best=dist;out=k[4] end
  end
  I:drawPixel(j*192+x,y,out)
  if j==0 then
   local n=out
   local R,G,B=pc.rgbaR(out),pc.rgbaG(out),pc.rgbaB(out)
   if x<105 and y>126 and y<214 and R>G*1.8 and R>B*1.5 then
    n=R>215 and pal[38][4] or (R>165 and pal[37][4] or pal[35][4])
   elseif y>161 and x>45 and B>R*1.24 and G<B*.85 then
    n=B>130 and pal[6][4] or pal[4][4]
   elseif y<150 and b>a*1.5 then
    n=b>200 and pal[9][4] or pal[33][4]
   end
   I:drawPixel(576+x,y,n)
  end
 end end
end
save("audition")
