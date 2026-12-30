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

math.randomseed(514)
local rnd,sin,cos,tau=math.random,math.sin,math.cos,math.pi*2
local function star(x,y,z,c)
 l(x-z,y,x+z,y,c);l(x,y-z-1,x,y+z+1,c)
 if z>2 then e(x,y,1,1,c) end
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
begin(640,360)
for y=0,359 do
 local c=({1,14,31,16,30,28,23,20,7,12,13,14,1})[1+math.min(12,fl(y/23))]
 r(0,y,640,1,c)
end
for j=1,130 do local x,y=rnd(249,639),rnd(1,111);if j%15==0 then star(x,y,2,8) else p(x,y,15) end end
layer("Moon")
e(442,133,117,117,7);e(442,133,114,114,20);e(442,133,110,110,8)
for j=1,27 do local t=rnd()*tau;local d=rnd(81,102)
 e(442+d*cos(t),133+d*sin(t),rnd(3,8),rnd(1,5),20) end
layer("Cloud banks")
for _,b in ipairs({{306,91,31,16},{615,104,31,16},{323,156,30,28},{595,170,30,23},{386,186,28,7}}) do
 local x,y,c,d=table.unpack(b)
 for i=1,32 do local t=rnd(-89,89);local a=rnd(4,23)
 local v=y-fl((1-math.abs(t)/90)*rnd(7,40));e(x+t,v,a,a,d);e(x+t,v+3,a,a,c);r(x+t-a,v+4,2*a+1,y-v,c) end
 for i=1,14 do local a=rnd(-112,83);r(x+a,y+rnd(-2,6),rnd(12,48),2,c) end
end
for j=1,4 do local x=297+j*17;local y=125-6*j+(j%2)*9
 l(x-6,y-2,x,y+1,1);l(x,y+1,x+5,y-3,1) end
for i=0,2 do
 local top=198+i*10
 for x=0,639 do
  local h=math.max(0,math.abs(x-441)*.38-14+10*sin(x*.056+i*23)+4*sin(x*.13)+2*sin(x*.71))
  r(x,top-fl(h),1,fl(h)+1,({16,31,14})[i+1])
 end
end
layer("Ink sea")
for y=210,359 do
 for x=0,639 do
 local v=y+sin(x*.022+y*.15)*4+sin(x*.069+y*.24)*2+sin(x*.14-y*.49)*1.5
 local c=v<229 and 12 or v<253 and 13 or v<292 and 14 or 1
 if (v%13)<2 then c=c==1 and 14 or 31 end
 if math.abs(x-443)<70+20*sin(y*1.6)+sin(x*.16+y)*9 and y<288 then c=({7,20,23,28,16,31,13})[math.min(7,1+fl((y-210)/12)+fl((sin(x*.15+y*.7)+1)*.6))] end
 p(x,y,c)
 end
end
for j=1,67 do local x,y=rnd(227,639),rnd(221,344)
 for k=0,rnd(5,24) do p(x+k,y+sin(k*.22)*1.6,y>283 and 13 or 11) end end
layer("Night whale")
-- long wing behind the head
path(1,{519,123,548,107,580,105,609,114,587,119,567,133,555,149})
path(13,{537,117,564,108,596,113,570,117,556,131})
path(1,{366,127,392,104,427,88,483,87,537,112,572,157,582,205,565,258,481,260,469,220,430,200,395,179,369,153})
path(14,{375,128,425,94,473,91,510,103,549,135,572,179,573,220,555,244,496,222,462,194,412,164})
path(13,{370,129,414,98,460,89,502,99,543,124,566,156,519,123,472,112,426,121,398,127})
path(11,{369,129,409,99,451,88,486,91,517,104,475,96,427,100,396,115})
path(10,{369,129,406,100,448,89,473,90,422,99,386,119})
-- rorqual jaw with pleats
path(12,{369,141,394,145,431,164,472,178,509,214,508,244,490,250,466,207,409,185,381,163})
path(15,{369,141,400,150,438,174,473,189,495,218,467,198,410,183,383,163})
for i=0,4 do
 for j=0,105 do local t=j/105
 local x=371+j+i*5*t;local y=143+sin(t*3)*12+54*t-i*3*sin(t*3)+i*2
 p(x,y,13)
 end
end
path(1,{368,136,399,142,430,156,453,159,435,163,395,147})
e(457,147,14,11,1);e(457,146,9,8,7);e(457,145,6,6,1);e(454,143,2,2,8)
for j=1,58 do local x=rnd(415,555);local y=107+((x-460)/12)^2+rnd(1,26)
 if j%12==1 then star(x,y,3,8) else e(x,y,rnd(1,3),1,j%3==0 and 10 or 12) end end
-- enormous grazing fin, wet leading edge
path(1,{471,168,454,177,414,209,377,216,400,228,439,224,475,205,493,178})
path(13,{472,171,433,201,393,217,423,219,465,202,484,181})
path(11,{470,171,432,202,386,217,429,211,454,195})
for j=1,10 do e(414+j*6,218-j*j*.34,2,1,10) end
layer("Breaking surf")
for j=1,100 do local x=rnd(447,630);local y=261-38*math.abs(sin(x*.034))+rnd(-10,6)
 local a=rnd(4,16)
 e(x,y,a,a*.7,10);e(x,y+4,a,a*.7,12);e(x,y+9,a,a*.7,13)
 if j%2==0 then e(x,y-15-rnd(0,15),rnd(1,3),rnd(1,4),8) end end
for i=1,80 do local x,y=rnd(424,634),rnd(262,300)
 e(x,y,rnd(4,21),rnd(1,4),y>282 and 14 or 13) end
for j=1,50 do local x,y=rnd(246,639),rnd(242,341)
 if j%6==0 then star(x,y,2,8) else e(x,y,2,1,11) end end
layer("Title field")
for y=0,359 do local edge=fl(245+19*sin(y*.021)+8*sin(y*.052)+4*sin(y*.137))
 r(0,y,edge,1,1)
 for x=edge,edge+27 do if (x+y)%2==0 and x-edge<14 or (x+3*y)%7==0 then p(x,y,1) end end
end
save("leviathan")

-- six shallow-water palettes, contours bent by the same current as the caustics
local sea={{"102e48","123951","15485d","185869","206c75","298187","40988c","74b69b"},
{"101e3c","142747","153158","1b426c","225685","286d99","4589a4","61a7b3"},
{"102b40","0e3647","104554","13565b","176963","228275","44a089","76b897"},
{"191c3a","222746","302e54","393763","474576","535788","72789d","9c92b1"},
{"211931","291f3b","382848","472e51","603553","7b4159","985b67","c17d75"},
{"090f25","0e1731","121e3d","16234b","202e59","2a4073","35588b","4c7da1"}}
for _,row in ipairs(sea) do for _,hex in ipairs(row) do C[#C+1]=app.pixelColor.rgba(tonumber(hex:sub(1,2),16),tonumber(hex:sub(3,4),16),tonumber(hex:sub(5,6),16),255) end end
begin(640,1680)
for k=0,5 do
 oy=k*280
 local base=33+k*8
 for y=0,279 do for x=0,639 do
  local u=x+4*sin(y*.064+k)+2*sin(x*.083+y*.17)+11*cos(y*.03+k)
  local v=y*1.72+6*sin(x*.032+k)+2*sin(y*.18+x*.103)+6*cos(x*.018)
  local d=((u-320)/337)^2+((v-240)/290)^2
  local a=sin(u*.026+k*5+sin(v*.037))+cos(v*.025+sin(u*.025+k*2))+.4*sin(u*.057+v*.046)
  local light=d*3.4+1.13+a*.26+.12*sin(u*.051)*cos(v*.098)
  local ray=x+y*.46+sin(v*.07)*3+k*92
  local shaft=math.max(0,cos(ray*.028)+.2*cos(ray*.135))
  light=light+shaft*shaft*(1-y/280)*.73
  local ridge=sin(u*.039+v*.204+sin(v*.047))+cos(v*.32+u*.026)
  if ridge>1.82 and d>.25 then light=light+.49 end
  local lens=sin(u*.081+sin(v*.05))+cos(v*.096+sin(u*.065))+.42*cos(u*.16-v*.053)
  if light>3 and lens>1.3 then light=light-.7 end
  if d>.59 and math.abs(lens-.87)<.067 then light=light+.9 end
  p(x,y,base+math.max(0,math.min(7,fl(light))))
 end end
 for i=1,28 do
  local x,y=rnd(1,639),rnd(5,270)
  if x<125 or x>512 or y<48 or y>241 then
   for j=1,8 do local a,b=x+rnd(-14,14),y+rnd(-7,6)
    e(a,b,rnd(2,7),rnd(1,3),base+2);e(a-1,b-1,2,1,base+3) end
   for j=1,9 do local h=rnd(6,23);local dx=rnd(-8,8)
    for i=0,h do local t=i/h;e(x+dx*t+sin(t*5+j)*2,y-i,1+sin(t*3),1,base+1+j%3) end end
  end
 end
end
save("lagoons")
-- 8 poses, 96 x 48. Deliberately broken crests, troughs, circling shoals
begin(768,48*5)
for f=0,7 do
 ox=f*96
 for row=0,4 do
  oy=row*48
  local phase=tau*f/8
  if row==0 or row==1 then
   for j=0,2 do local t=((f+j*2.7)%8)/8
    local rad=(row==0 and 10 or 14)+t*(row==0 and 31 or 18)
    for i=0,223 do local a=i*tau/224;local crest=sin(3*a+phase+j*6)+.53*cos(7*a+j)+.45*sin(13*a-phase)
     local x=48+cos(a)*(rad+crest*2);local y=24+sin(a)*(rad*.35+crest)+sin(a*4+phase)
     if crest>-.56 and t<.96 then
      e(x,y+1,1,1,13)
      p(x,y,row==0 and 11 or 12)
      if crest>.16 then r(x,y-1,2,1,10) end
      if crest>.91 and t<.78 then e(x,y-1,2,1,9) end
     end
    end
   end
   if row==0 then
    for j=0,2 do local a=phase+j*2.09
     local x,y=48+cos(a)*15,24+sin(a)*6
     e(x,y,4,2,14);e(x-1,y-1,2,1,12)
     for b=1,3 do p(x+4*cos(a+1.5),y+b,14) end
    end
    for j=1,6 do local a=j*7+phase*.5;local t=((f+3*j)%8)/8
     e(48+cos(a)*21,22+sin(a)*6-10*t,1,1,t<.65 and 10 or 9) end
   end
  elseif row==2 then
   for j=1,3 do for i=1,24 do
    local x=17+j*9+i;local y=14+j*4+sin(i*.18+phase+j)*2
    local v=sin(i*.17+phase*1+j*2)
    if v>-.4 then e(x,y,1,1,12);if v>.26 then p(x,y-1,10) end end
   end end
  elseif row==3 then
   for j=1,8 do local a=j*39;local t=(f+j)%8/8
    local x=47+sin(a+phase*.13)*25;local y=24+cos(a)*14
    if t<.7 then e(x,y,fl(2+sin(t*4)*6),1,20);if j%3==0 then star(x,y,fl(t*6),9) end end
   end
  else
   for j=0,11 do local a=j*tau/12;local t=f/8
    local x=48+cos(a)*t*38;local y=29+sin(a)*t*14-(j%4+1)*5*sin(t*3.14)
    e(x,y,3-t*2,4-t*3,11);e(x,y-1,2-t,2-t,9)
   end
  end
 end
end
save("breakers")

begin(512,32*6)
for i=0,0 do local a=i*tau/16
 ox=i*32
 for j=0,5 do oy=j*32
  local function at(u,v,c,z)
   local x=16+u*cos(a)-v*sin(a);local y=16+u*sin(a)+v*cos(a)
   if z then e(x,y,z,z,c) else p(x,y,c) end
  end
  if j==3 then
   for k=4,1,-1 do local c=({8,7,18,1})[k]
    for n=0,28 do local b=n*.159-1.6;at(1+7*cos(b),7*sin(b),c,k-1) end
    for u=-11,1 do at(u,-7,c,k-1) end
   end
   at(-11,-7,4,3);at(-11,-7,8,1);at(-6,2,8,1)
  elseif j==4 then
   for k=0,3 do at(-9+6*k,0,1,6);at(-9+6*k,-1,4,5);at(-9+6*k,-3,21,3);at(-10+6*k,-4,23,1) end
  elseif j==5 then
   for n=0,7 do
    local v=fl(4*sin(n*.246))
    for k=-v,v do
     local c=math.abs(k)==v and 1 or (math.abs(k)==v-1 and 23 or 21)
     if n<5 or math.abs(k)>n-5 then at(5-n,k,c) end
    end
   end
   at(4,0,8);at(3,0,7);at(-5,2,22);at(-6,-2,23)
  else
   for k=0,1 do for u=-11,8 do
    local h=math.max(0,fl(5-math.abs(u+2)*.49))
    if u< -6 then h=math.max(h,fl((-u-5)*.8)) end
    for v=-h-k,h+k do
     if k==0 or math.abs(v)>h then
      local c=1
      if k==0 then c=(j==0 and 11 or 22);if v>1 then c=j==0 and 12 or 21 end
       if v<=0 and math.abs(v)<2 and u>-6 then c=j==0 and 9 or 7 end
       if j==2 and u%6==0 then c=8 end
      end
      at(u,v,c)
     end
    end
   end end
   if j==2 then at(-1,0,7,4);at(0,-1,9,2) end
  end
 end
end
for j=0,5 do for i=1,15 do local a=i*tau/16
 for x=-16,15 do for y=-16,15 do
  local u=fl(x*cos(a)+y*sin(a)+.5)+16;local v=fl(y*cos(a)-x*sin(a)+.5)+16
  if u>=0 and u<32 and v>=0 and v<32 then I:drawPixel(i*32+x+16,j*32+y+16,I:getPixel(u,j*32+v)) end
 end end
end end
save("barbs")
