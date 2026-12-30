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


-- Native 96 x 156. No input image. IDs are stable save slots.
local function star(x,y,c)
 r(x-1,y,3,1,c);r(x,y-2,1,5,c)
end
local function moon(x,y,radius,bg)
 e(x,y,radius,radius,37);e(x,y-1,radius-1,radius-1,38)
 e(x+2,y-2,radius-1,radius-1,bg)
end
-- Rows of pixel clusters for the head, 3/4 view. One cell per character.
local function sailor(id,f)
 local red=id==0 or id==2
 local boy=id==1 or id==3
 local snow=id==5
 local d,m,b,h=33,34,35,36
 if boy then d,m,b,h=56,2,13,48 elseif snow then d,m,b,h=44,52,53,54 elseif id==4 then d,m,b,h=56,2,44,45 end
 local wave=({0,1,0,-1})[f+1]
 if red then
  e(5,6,5,5,d);e(4,5,4,4,b);r(2,3,4,1,h)
  poly(d,5,5,0,6,-3,11+wave,-3,17+wave,0,14+wave,-1,18+wave,5,13,6,7)
  poly(b,4,6,0,7,-2,13+wave,2,10,1,14,4,10)
  l(6,4,8,7,14)
 elseif id==4 then
  poly(44,8,9,3,16,-2,20+wave,5,19,0,23+wave,12,22,22,17,21,10)
  l(5,15,0,20+wave,46);l(6,17,3,20,45)
 end
 local keys={D=d,M=m,B=b,H=h,K=56,F=snow and 41 or 42,S=40,R=39,W=9,T=id==4 and 37 or 50}
 local rows={
 "......DDDDDDD.....",
 "....DMMBBBBBBDD...",
 "...DMBBHHHBBBBMD..",
 "..DMBBHHBBBBMBBMD.",
 ".DMBHHBBMBBBMBBMD.",
 ".DMBBBMBBMBBBMBBMD",
 "DMBMBBMBBSMBBMSBMD",
 "DMBMBBMBSFSMBFSBMD",
 "DMBMBMSFFFSFMSFSM.",
 "DMMBMSFFFFFFFFSFD.",
 "DMMBMSKKKKFFFKKKD.",
 "DMDBMSFWKKFFFWKKD.",
 ".DSDMSFKKKFFFKKKD.",
 ".DFDMSFTTTFFFTTFD.",
 "..RDMFSSFFFFFFFFD.",
 "...DMSFFFFFRFFFD..",
 "....DDSSFFFFFFD...",
 "......DDSSSSDD...."}
 for j,row in ipairs(rows) do for k=1,#row do
  local t=row:sub(k,k)
  if f==3 and j>=11 and j<=14 and (k>=7 and k<=10 or k>=14 and k<=16) then t=j==13 and "K" or "F" end
  if keys[t] then p(k+6,j+1,keys[t]) end
 end end
 if boy then
  local cap=id==3 and 49 or 34
  r(6,5,18,3,cap);r(8,3,14,3,cap);r(11,2,9,1,cap);r(8,7,16,1,37);r(9,8,16,1,56);r(16,5,2,3,38)
 elseif snow then
  poly(22,9,6,3,2,4,5,8,7,2,8,8,9)
  r(7,6,16,2,21)
  for _,x in ipairs({14,21}) do e(x,6,3,3,37);e(x,6,2,2,13);r(x-1,5,2,1,51);p(x-1,6,9) end
 elseif red then
  l(8,10,12,7,38);l(9,11,12,9,9)
  if id==2 then moon(9,7,3,33) end
 else
  l(14,3,20,10,54);l(15,3,19,7,9);l(7,13,7,8,46)
  r(9,16,1,3,38);r(10,18,2,1,37)
 end
 local cloth=({54,34,44,13,2,56})[id+1]
 local trim=({22,38,50,37,38,22})[id+1]
 poly(cloth,10,18,15,20,19,19,24,24,22,25,7,25,8,21)
 l(10,18,17,21,trim);l(17,21,20,19,trim)
 if id==2 then poly(49,7,19,17,22,21,19,22,25,7,25);l(8,19,16,22,51) end
 if id==0 or snow then poly(trim,14,20,7,18,2,19+wave,6,21+wave,4,20+wave,12,22) end
 r(16,21,2,2,37);r(10,21,3,3,id==2 and 45 or 9)
 r(13,23,5,2,40);r(14,23,4,1,42);r(21,22,3,2,42)
end
begin(64,192)
for i=0,5 do for f=0,1 do ox=5+32*f;oy=i*32+2;sailor(i,f*3) end end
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

end end
edge();layer("Crew")
for i=0,5 do for f=0,3 do
 ox=64*f+16;oy=i*48+2+(f==1 and 1 or 0);sailor(i,f)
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

-- Build four independent indexed files. Protect features, hair tips and glints.
local root=app.params["root"]
local sw=Palette(#pal+1)
sw:setColor(0,Color{r=0,g=0,b=0,a=0})
for j,c in ipairs(pal) do sw:setColor(j,Color{r=c[1],g=c[2],b=c[3],a=255}) end
local function group(n)
 if n<=2 then return 1 end
 if n==14 or n==49 then return 5 end
 if n>=22 and n<=32 then return 3 end
 if n>=33 and n<=42 then return 2 end
 return 4
end
local gallery=Sprite(768,312,ColorMode.INDEXED)
gallery:setPalette(sw)
local function panel(j)
 local tile=Image(192,312,ColorMode.INDEXED)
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
  for idx,k in ipairs(pal) do
   local dist=(a-k[1])^2*2+(b-k[2])^2*3+(c-k[3])^2
   if dist<best then best=dist;out=idx end
  end

  tile:drawPixel(x,y,out)
 end end
 local clean=tile:clone()
 for y=1,310 do for x=1,190 do
  if y>145 or y<38 or x<45 or x>158 then
   local counts={}
   local n=tile:getPixel(x,y)
   for yy=y-1,y+1 do for xx=x-1,x+1 do
    local q=tile:getPixel(xx,yy);counts[q]=(counts[q] or 0)+1
   end end
   if counts[n]==1 then for q,v in pairs(counts) do
    if v>=5 and math.abs(pal[n][2]-pal[q][2])<95 then clean:drawPixel(x,y,q) end
   end end
  end
 end end
 return clean
end
local function eclipse(base)
 -- Tailored garment over the original silhouette. Face, arm and fish stay untouched.
 local prev=C;C={}
 for i=0,#pal do C[i+1]=i end
 I=Image(192,312,ColorMode.INDEXED);ox=0;oy=0;w=192;h=312;dir=1
 local cloth={[14]=12,[28]=10,[27]=9,[29]=8,[30]=7,[31]=2,[32]=1,[6]=8,[12]=9,[11]=8,[13]=10,[47]=9,[48]=9,[5]=7,[4]=2}
 for y=132,275 do for x=1,183 do
  local q=base:getPixel(x,y)
  if (x<69 and y<192 or y<151 and x<116) and (q>=43 and q<=46 or q>=16 and q<=21) then
   I:drawPixel(x,y,({[43]=8,[44]=35,[45]=37,[46]=38,[16]=8,[17]=9,[18]=35,[19]=36,[20]=37,[21]=38})[q])
  end
 end end
 poly(1,44,194,92,152,116,148,132,154,150,179,178,216,183,234,164,277,156,276,141,221,130,218,114,228,108,242,45,220)
 for y=147,278 do for x=43,184 do
  if I:getPixel(x,y)==1 then local q=base:getPixel(x,y);I:drawPixel(x,y,cloth[q] or 0) end
 end end
 for v=0,1 do
  l(96,205+v,118,188+v,37+v);l(118,188+v,129,185+v,37+v);l(129,185+v,145,191+v,37+v)
  l(108,235+v,116,221+v,49);l(116,221+v,136,208+v,49);l(136,208+v,153,213+v,49)
 end
 for k=0,5 do e(101+4*k,205-3*k,1,1,14) end
 e(123,174,10,10,2);e(123,174,8,8,49);e(126,171,7,7,8)
 star(128,171,14);star(119,185,38);star(161,226,38)
 C=prev;return I
end
local source={}
for slot,id in ipairs({0,4,5,2}) do
 local j=slot-1
 local base=id==2 and source[0] or panel(j)
 source[id]=base
 local doc=Sprite(192,312,ColorMode.INDEXED);doc:setPalette(sw)
 local layers={}
 for a,name in ipairs({"Ink","Ocean and cyan","Warm tones","Hair and fabric","Highlights","Eclipse garment"}) do
  local ly=a==1 and doc.layers[1] or doc:newLayer();ly.name=name
  layers[a]=a==1 and doc.cels[1].image or doc:newCel(ly,1,Image(192,312,ColorMode.INDEXED)).image
 end
 local dress=id==2 and eclipse(base)
 for y=0,311 do for x=0,191 do
  local n=base:getPixel(x,y)
  layers[group(n)]:drawPixel(x,y,n)
  if dress and dress:getPixel(x,y)>0 then n=dress:getPixel(x,y);layers[6]:drawPixel(x,y,n) end
  gallery.cels[1].image:drawPixel(192*j+x,y,n)
 end end
 if not dress then doc:deleteLayer(doc.layers[6]) end
 doc:saveAs(root.."/art_source/tide/pilot_"..id..".aseprite");doc:close()
end
s=gallery;save("audition")
