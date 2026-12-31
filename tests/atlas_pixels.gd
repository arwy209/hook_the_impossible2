extends SceneTree
# Inspect original exported pixels, before compression or viewport scaling.
func _initialize():
 var frames=0
 var failed=0
 var atlas=Image.new()
 atlas.load_png_from_buffer(FileAccess.get_file_as_bytes("res://slice/audition.png"))
 if atlas.get_size()!=Vector2i(768,312):quit(1);return
 var palette={}
 for i in 4:
  var shades={}
  for x in range(192*i,192*i+192):
   for y in 312:
    var color=atlas.get_pixel(x,y)
    if color.a!=1:failed+=1
    shades[color]=true;palette[color]=true
  if shades.size()<20:failed+=1
 if palette.size()>64:failed+=1
 for x in 192:
  for y in 130:
   if atlas.get_pixel(x,y)!=atlas.get_pixel(576+x,y):failed+=1
 var garment=0
 for x in range(90,160):
  for y in range(155,215):
   if atlas.get_pixel(x,y)!=atlas.get_pixel(576+x,y):garment+=1
 if garment<1200:failed+=1
 print("Eclipse garment changes ",garment)
 print("Portrait palette ",palette.size())
 for row in [["skippers",64,80],["deck",64,64],["sunfish",288,224],["crew_watch",32,32],["shoal",48,32],["rarities",48,32],["keeper",128,96],["pincer",64,48],["predators",48,32],["abyss",128,96],["wares",32,32]]:
  var img=Image.new();img.load_png_from_buffer(FileAccess.get_file_as_bytes("res://slice/"+row[0]+".png"))
  var w=row[1];var h=row[2]
  var edge=0;var alpha=0;var solo=0
  for x in img.get_width():
   for y in img.get_height():
    var c=img.get_pixel(x,y)
    if c.a==0:continue
    if c.a!=1:alpha+=1
    if x%w in [0,w-1] or y%h in [0,h-1]:edge+=1;continue
    var alone=true
    for i in range(-1,2):
     for j in range(-1,2):
      if (i or j) and img.get_pixel(x+i,y+j).a:alone=false
    if alone:solo+=1
  frames+=int(img.get_width()/w)*int(img.get_height()/h)
  failed+=edge+alpha+solo
  print(row[0]," edge ",edge," alpha ",alpha," single ",solo)
 print("Frames ",frames," issues ",failed)
 quit(int(failed>0))
