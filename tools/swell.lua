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
 r(x-z,y,z+2,1,c);r(x,y-1,2,1,c)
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
for j=1,130 do local x,y=rnd(249,639),rnd(1,111);if j%15==0 then r(x,y,2,1,8) else p(x,y,15) end end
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
save("leviathan")
-- Fin keys follow the same arc as the body. Each cel stays on a 288x224 grid.
begin(1152,224)
for frame=0,3 do
 ox=frame*288-352;oy=-28
 local lift=({0,5,1,-5})[frame+1]
 local function fin(c,t) path(c,t) end
 fin(1,{532,149,567,107+lift,593,101,626,76+lift,620,119,598,151,569,163,613,158+lift,629,145,621,183,580,202,550,186})
 fin(21,{537,155,574,111+lift,599,103,624,82+lift,611,126,588,148,565,165,606,164+lift,626,152,611,185,576,195})
 fin(6,{555,154,579,116+lift,607,101,619,90+lift,607,117,591,136})
 fin(6,{564,174,595,174+lift,621,162,607,181,577,188})
 fin(7,{569,138,580,119+lift,603,108,616,96+lift,603,113,582,125+lift})
 fin(1,{417,106,461,73+lift,490,73,526,53+lift,522,82,504,99,526,94,507,119})
 fin(21,{424,105,461,77+lift,492,76,522,59+lift,515,86,497,102,520,98,504,115})
 fin(6,{439,101,473,81,496,79,517,66+lift,486,91})
 for j=0,5 do l(452+9*j,100,470+8*j,79-j*2+lift,7) end
 path(1,{364,134,379,111,412,92,451,86,495,94,548,129,570,152,564,179,533,179,490,195,449,203,401,189,377,163})
 path(16,{368,133,389,111,433,95,489,97,532,121,566,151,557,174,515,179,460,200,405,187,383,160})
 path(15,{367,134,386,111,434,91,486,96,540,133,561,151,515,162,472,186,429,193,389,172})
 path(8,{368,133,390,106,427,91,472,92,510,109,551,145,512,137,473,164,437,178,396,168})
 path(9,{368,135,386,111,411,98,406,110,384,125,382,140})
 path(21,{371,132,387,110,418,95,450,90,472,94,449,111,439,132,412,143,408,137,390,136})
 path(32,{372,130,401,103,434,93,459,93,442,102,430,120,392,133})
 path(7,{379,121,398,105,432,94,444,94,412,103})
 path(21,{467,139,480,120,503,112,519,119,543,140,558,154,531,150,507,162,480,168})
 path(6,{468,137,487,119,506,115,526,129,500,133,488,145})
 for j=1,4 do for i=1,4 do
  local x=468+i*13+j*3;local y=113+j*10+math.abs(i-2)*3
  if i+j<8 then
   for v=-4,4 do p(x+fl(4-v*v*.26),y+v,j<3 and 7 or 20) end
  end
 end end
 path(17,{448,121,454,141,444,164,427,174,444,158,451,138})
 e(411,132,14,15,17);e(411,131,13,14,1);e(411,130,11,12,7);e(410,128,9,10,1)
 e(406,124,4,4,9);e(414,132,2,2,10);r(407,140,6,1,8)
 path(17,{366,137,375,143,391,145,379,149,369,145})
 path(23,{368,138,373,139,387,143,379,145})
 e(393,150,6,2,23)
 for x=0,49 do local y=151+fl(20*sin(x*.066)+x*.58+lift*x/50);r(385+x,y,2,2,7) end
 fin(1,{464,155,449,174,412,206+lift,389,212+lift,422,221+lift,475,200,493,166})
 fin(21,{465,157,446,182,398,213+lift,427,217+lift,479,193,489,166})
 fin(6,{468,156,446,186,407,212+lift,448,202,479,168})
 fin(7,{469,158,445,189,414,209+lift,452,192,477,164})
 for i=1,3 do l(479,164+i*4,421+i*11,217-i*4+lift,20) end
end
save("sunfish")
begin(640,360)
layer("Breaking surf")
for j=1,100 do local x=rnd(447,630);local y=261-38*math.abs(sin(x*.034))+rnd(-10,6)
 local a=rnd(4,16)
 e(x,y,a,a*.7,10);e(x,y+4,a,a*.7,12);e(x,y+9,a,a*.7,13)
 if j%2==0 then e(x,y-15-rnd(0,15),rnd(1,3),rnd(1,4),8) end end
for i=1,80 do local x,y=rnd(424,634),rnd(262,300)
 e(x,y,rnd(4,21),rnd(1,4),y>282 and 14 or 13) end
for j=1,50 do local x,y=rnd(246,639),rnd(242,341)
 if j%6==0 then r(x,y,5,1,8) else r(x,y,3,1,11) end end
layer("Title field")
for y=0,359 do local edge=fl(245+19*sin(y*.021)+8*sin(y*.052)+4*sin(y*.137))
 r(0,y,edge,1,1)
 for x=edge,edge+27 do if (x+y)%2==0 and x-edge<14 or (x+3*y)%7==0 then p(x,y,1) end end
end
save("foam_front")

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
     r(48+cos(a)*21,22+sin(a)*6-10*t,2,2,t<.65 and 10 or 9) end
   end
  elseif row==2 then
   for j=1,3 do for i=1,24 do
    local x=17+j*9+i;local y=14+j*4+sin(i*.18+phase+j)*2
    local v=sin(i*.17+phase*1+j*2)
    if v>-.4 then r(x,y,2,1,12);if v>.26 then r(x,y-1,2,1,10) end end
   end end
  elseif row==3 then
   for j=1,8 do local a=j*39;local t=(f+j)%8/8
    local x=47+sin(a+phase*.13)*25;local y=24+cos(a)*14
    if t<.7 then r(x,y,fl(3+sin(t*4)*6),1,20);if j%3==0 then r(x+3,y+2,3,1,9) end end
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
