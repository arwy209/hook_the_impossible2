-- Create pixel originals in a NEW folder. Existing master files are never overwritten.
local out=app.params["out"]
assert(out)
local keys="#nublciWYoaRrdpstkgfmhvjxeCBA"
local hex={"101831","22274b","33437a","366799","65a6c2","74dfdf","b7f7e5","fff7da","ffda60","ff9937","ce5225","f64537","b72639","6f2139","f59469","ac6449","713944","482841","207b75","49b66f","aad450","e1eb75","8b87a0","525477","935186","ff8194","26bcd2","137ba9","137784"}
local pal=Palette(#hex+1)
pal:setColor(0,Color{r=0,g=0,b=0,a=0})
for i,c in ipairs(hex) do
 pal:setColor(i,Color{r=tonumber(c:sub(1,2),16),g=tonumber(c:sub(3,4),16),b=tonumber(c:sub(5,6),16),a=255})
end
function make(name,w,h)
 local s=Sprite(w,h,ColorMode.INDEXED)
 s:setPalette(pal)
 s.transparentColor=0
 return s
end
function save(s,name)
 local filename=app.fs.joinPath(out,name..".aseprite")
 assert(not app.fs.isFile(filename),filename.." exists")
 s:saveAs(filename)
 print(name,s.width,s.height,#s.frames)
 s:close()
end
function cel(s,frame,layer,rows,x,y)
 local im=Image(s.spec)
 im:clear(0)
 for row in rows:gmatch("[^\r\n]+") do
  for i=1,#row do
   local k=row:sub(i,i)
   if k~="." then
    local index=keys:find(k,1,true)
    assert(index,k)
    assert(x+i-1<s.width and y<s.height,layer.name)
    im:drawPixel(x+i-1,y,index)
   end
  end
  y=y+1
 end
 s:newCel(layer,frame,im,Point(0,0))
end
local cat=make("ch_skiff_cat",32,32)
local parts={earface=[[..##...........##
..#o##........#W#
..#Yoo########WW#
..#YeoYYYYooWWep#
..#YoYYYYYoWWWWp#
..#oYYYYooWWWWWW#
.#YoYYoooWWWWWWWW#
.#YoYYooWWWWWWWWW#
.#oYYooWWWWWWWWWW#
.#oooWWWWWWWWWWWW#
#WWWWWWWWWWWWWWWWW#
#WWWWWWWWWWWWWWWWW#
.#iWWWWWWWWWWWWWi#
..#iiWWWWWWWWWWi#
...##iiiiiiiii##
.....#########]],
open=[[.....##......##
.....##......##
.....##..r...##
...pp...#.#....pp]],
shut=[[................
.....##......##
....#..#.r..#..#
...pp...#.#....pp]],
body=[[...########
..#YYoRRRRr#
.#WYoorrdrW#
.#WYoWWWiiW#
#iYoWWWWii#
#iioWWWWii#
#biiiWWii##
.##bbii#WWW#
.#WWi##WWii#
.####..####]],
paws=[[...####...###
..#WWWW#.#WWi#
.#iiiWWW#iWWi#
..###iii#####
.....###]],
tail=[[..###
.#WWi#
.#Wi#
#Wii#
#ooY#
#YoY#
.#oYY###
.#YooooY##
..##YYYoo#
....######]],
scarf=[[##......#########
#RR#####RYRRRroor#
.#rRRRRRrRRRRYoorr#
..##rr##drRRRRrr##
..#Rr#..########
.#rd#
.###]]}
local tail=cat.layers[1]
tail.name="tail"
local body=cat:newLayer()
body.name="haunches"
local head=cat:newLayer()
head.name="ears and ginger patch"
local eyes=cat:newLayer()
eyes.name="expression"
local silk=cat:newLayer()
silk.name="storm scarf"
local paw=cat:newLayer()
paw.name="forepaws"
for k=1,8 do
 local fr=k==1 and cat.frames[1] or cat:newEmptyFrame()
 local lean=k>4
 local dy=({0,0,1,0,0,-1,-2,-1})[k]
 local x=lean and 5 or 8
 local y=4+dy
 fr.duration=({0.32,0.16,0.26,0.08,0.1,0.12,0.16,0.1})[k]
 cel(cat,fr,tail,parts.tail,({0,1,2,1,2,1,0,1})[k],18+dy)
 cel(cat,fr,body,parts.body,10,20)
 cel(cat,fr,head,parts.earface,x,y)
 cel(cat,fr,eyes,(k==4 or k>=7) and parts.shut or parts.open,x,y+7)
 cel(cat,fr,silk,parts.scarf,x-3,y+14)
 cel(cat,fr,paw,parts.paws,lean and 15 or 16,20+(lean and -3 or 0)+dy)
end
cat:newTag(1,4).name="watch"
cat:newTag(5,8).name="brace"
save(cat,"ch_skiff_cat")

local tiles={["hull"]=[[...........................................####
.......................................####WYY#
...................................####WWYos#r#
...............................####WWYosst#Wr#
...........................####WWYosstt##WWRr#
......................#####WWWYostt###WYYRRrd#
............##########WWWYYossst##WWWYYRRRrd#
..##########WWWWWWYYoosssstt##WWWYYooRRRrrd#
.#WiiiiWYYosstttttkkkkk##WWWYYooRRRRRrrrdd#
.#WlbbW#ttttkkk####WWWWYYYooRRRRRRrrrdddd#
.#WibbW#WWWWWYYooooooRRRRRRRRR##WWW#rdd#
.#lulbW#RRRRRRRRRRRRRRRRRRrrr#WW#W#dd##
.#bubbl#rrrrrrrrrrrrrrrrrrrrrr#WW##d##
.#nuuun#dddddddddddddddddddddddddd##
..##nn##iiiiiiiiiiiiiiiiiiiiii####
..#bb#..######################
..#nn#
...##]],
["spool"]=[[..####..
.#Yooa#.
#Wo##Yo#
#Yo#nYo#
#oo##oa#
.#oaaa#.
..####..]],
["swift"]=[[....#####.....
.....#icC#####
......#icccBBC##.....
.......##icCBBb#..######
.###.....#cBB#####CCCCci###
.#ic##...###CBCCCCiiWWWWiii##
..#iCc###CBCCiiiiWWWWW#W#WWWW#
...#cCBBCCiiiWWWWWWWWW###W#ii#
....#BCiiiWWWWWWiiiiiiiWWWW###
...#Cii###WWWiillbbbu######
..#il##..####lbb###ii#
.#l##......#lC##...##
.##........###]],
["prawn"]=[[.......................####ccc
..................##ccc
................#cc....##cccii
......#######..ic...##cc
....##WooYYoo##i..#ic
...#YWWY#oYYYYYY#####
..#WYooYo#oYYW##W#YYo###
.#YYo#ooo#aoWW##WWYYooa#
.#Yooa#aaa#aooYYoooaa##
.#ooaa##aa##aaooa####
..#aa#..##..####o#ao#
..#oa#......#p#.#o#.#p#
.#Yoo##.....#p#..##..##
#Yoooaa#.....##
.#######]],
["shield"]=[[..####.....
.#WYYo##...........##..##
.#Yoo#..#........#YWW#WWY#
#WYo#..#....######Y#W#W#Y##
#YYo###...##YoYYooY#W#W#Yoo##
#Yooooo###YYYooRoRo##o##RRRo#..##
#ooaaaoo#oRooRRRRRRRRRRRRrrr##Yo#
.#oaaRoa#RRrRRRrrrWWWWWrrrd#oao##
..#aaaa#d#rrrddddddoooaddd##oa#
...####uu##ddd#iiiiiiii#d#u##.
....#bnu#bu##############ub#nu#
...#u#.#nu#.#uk#....#ku#.#un##u#
...##.#u##..#n#......#n#..##u#.#
......##...##..........##...##]],
["needle"]=[[...........######
..##........#Rrrr##.........
..#R##....###duuub######....
...#rr####ubblCCcCCclluu###..
....#nulllciiiWWWWWWW#WoRRRRoooY
...#bu#WWWWWWWWiiiiii###...
..#b##.####uubu######.....
.###.....#nub#........
.........###]],
["whale"]=[[..............######...........
..####....####YYYYoo##.........
..#icu#..#WWWooooosss#.........
...#ib###YYossssssstto#####....
#i###l#ubWWWWYYYYYYYYWWWWYW#...
.#icub#bbllllllllbbbbbbuubbb###
..##uuubbbbllbbbuubbW##Wubbbbl#
....#buubbllbbuuuuubW##Wuiiiii#
.....###uuubbuubuuuuuiiililili#
........###nuuubliiililililii#
..........#bllb#llililiilli##
.........#bllb#nnuuubbbb###
.........#llb#.#########
..........###]],
["rock"]=[[..............#######
..........####vvvlllv##
......####vvvvvvvvvvlbj#
.....#Wlllllvvjjjjjllbjj#
....#llllvvvjjjjjbbllbjj#
....#lvvvvjjjjujuubbbujn#
....#vjjjjjjuuuuubbbbuun###
...#vjjuuujuuuuubbubuuunvvv#
..#vjjjuuujunnnubbuuunnnvjju#
..#jjjuuu#nnnnnubbuuunnnujunj#
..#jjuuun##nnnnuuuunnnnnujunn#
.##juuuunvv##nnnnnnn###nunnnn#
#lvjuunnubbuu##nnn##vll####nnu#
#vbuuunnnuuuunn###vvbbuunnnnun#
#buuunnnnnnnnnnnnunnuuunnnnnn#
.###nnnnn##nnnnnnnnnnnnnn####
....#####################]],
["reed"]=[[............YY...
...Y.......YYY....Y
..YYY......YY....YYY
..YYY.....YY.....YY
...YY.....Y.....YY
....Y....m......m
....m....m...h.m..h
.m...m..hm..hm.m.hm
.hm..mh.hm..m.m.mm
..mm.hmhmmm.mhm.mm
..hmmmhmfm.mmm.mm
...hffmfhmfmfmmm
....mgfmmfmffmf
.....gfgfgfggg]],
["shell"]=[[...#####
.##iiWiC##
#icciWiCcC#
#CiCiWiCiB#
#BCiCiCiBB#
.#BCiCiCB#
..#BCCCB#
...#iii#
....###]],
["heart"]=[[.###..###.
#Wee##eeR#
#WeeRRRRR#
#eRRRRRRr#
#RRRRRRrr#
.#RRRRrr#
..#RRrr#
...#rr#
....##]],
["float"]=[[...#
..#o#
.##o##
#WWWWW#
#WRRRr#
#RRRrr#
.#rrr#
..###]],
["star"]=[[..o
..Yo.o
ooYYoo
..ooYoo
..o.o
.o..o]],
["shad"]=[[.........ggggg
........gggg
..g....ggggggggggg
...ggggggggggggggggg
..gg...ggggggggggg
.........ggg]],
["keel"]=[[......................######.
........###.......####YWWWWo#
.......#pYo##..###YYYoooYYYoo
.......#Yooo###WWWYYooRRooYYY
....#..#ooYYWWYYooRRRRRRRRooY
...#o##oYYWYooRRRRRRRRRRRRRRo
...#ooYYooRRRRRRRRRrrrRRRRRRR
..#ooYoRRRRRRRRRRrrroorrrrrrR
..#YYoRRR####RRRrrrooYorrrrrr
.#YYoRRrr#WYW##rrooYYYoorrrrr
.#YoRRrrrr#WYYW#oYYoRRYoorrro
#ooRRrrrrr#WWYYW#YYRRRRYoooor
#oRRrdddddd####Y#oRRRrrrooooR
#RRrdd##########rrRrrrrrrrrrr
#Rrd##nnuuun###rrRrrrdddddddr
#rd#uu####uuun##rrrd###nnnn##
#dd#n#WWWW##uun####n#WYYWWWYo
.##un#WW####WW##nnnn#WWYYoooa
..#nu#WW####W#unnnnnnu##ooooo
...##n#WW##WW#nnuuuunn##aaaaa
.....#n#WWWW#uubbbu###nn#####
......#n#####nn####nnnnnuuuu#
.......##nnnn##nnbbbuunnn###o
.........######bbllllbb##ooYY
.............###llllllb#ooYYY
...............##bbbbb#oooYYY
.................########oooo
........................#####]],
["pinch"]=[[...........##########
........###YWWWWWWWWY###
......##YYYWWYoooooooYYY##
....##YWWYYooRRRRRRRooYYWW##
...#YWWYYooRRRRrrrRRRRoYYWWW#
..#YWWYooRRrrrddddrrrRRoYWWWW#
..#YYooRRrrdddoooo#drroYYW#WWW#
.#YooRRrrrddooooo#.#doYYW#.#WW#
.#ooRRrrrd#oooo##...#oYY#...#W#
#ooRRrrdd#o####......###.....##
#oRRrrdd###
#RRrrdd#
.#rrdd#
..####]],
["jaw"]=[[..#####
.#rrroo###...##......###....
#oRRRRRooo###oY##..##oYW#....##
#YoRRRRRooYoooYYo##ooYYY##..#W#
#YYoRRRRRRoYYYoooooooYYWW###WW#
.#ooRRRRrrrooYYYYYYYYWWWWWWWW#
..#oRRrrrddroooooYYYYYWWWWW##
...#rrrdddddrrroooYYYYYYY##
....##dddddddddrrroooo###
......################]],
["fork"]=[[....i...i
...iW..iW
..iW..iW
.cWW.cWW
..#WiWi#
...#Wi#
....ci
....c]],
["fin"]=[[............#
...........#i#
.........##ic#
.......##icCB#
....###icCCBB#
..##iclCCBBbb#
.#iclBCBBbbb#
#iClCCBbbuu#
.##########]],
["bobbin"]=[[..##########
.#oooooaoYYY#
#YYooo#oYYYYo#
#YoRR#oYWWWWo#
#oRrr#oYW##Yo#
#oRrr#oYW##Yo#
#oRrr#ooYYYoo#
.#rrra#oaooa#
..##########]],
["post"]=[[..#####
.#YYWWY#
#Yoossto#
#oskksto#
#YWYYooo#
#ossssst#
#osssskt#
#osssskt#
#Ccilili#
#lbbuuub#
.#######]],
["grass"]=[[........m....m
....f..hm...m..f
.f..hm.mm..mm.fm
..fm.hffm.mmffm
...mffgfmmfmfg
....gggfffgfg]],
["kelp"]=[[....A...g
.g..Ag.A..g
.gA..g.A.gg
..gA.gAg.g
...AggAgA
....AAAg]],
["mussel"]=[[..WWi
.WYill
.Willb
..llb]],
["buoy"]=[[...##
..#YY#
.#ooRo#
#WiiiiW#
#RRRrrr#
.######]],
["gull"]=[[WW...ii
.WW.ii
..WWW]],
["crate"]=[[.########
#YYYoooos#
#Ysstttoo#
#Yosttosk#
#Ysottoak#
#Ystoostk#
#Ysttooak#
#Ytoottok#
#oooaassk#
.########]]}
for name,rows in pairs(tiles) do
 local w,h=0,0
 for r in rows:gmatch("[^\r\n]+") do w=math.max(w,#r) h=h+1 end
 local s=make(name,w,h)
 s.layers[1].name="native pixel clusters"
 cel(s,s.frames[1],s.layers[1],rows,0,0)
 save(s,name)
end
