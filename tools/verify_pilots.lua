-- Verify saved indexed masters against the actual exported game strip.
local root=app.params["root"]
local sheet=app.open(root.."/slice/audition.png")
local atlas=Image(sheet.width,sheet.height,ColorMode.RGB)
atlas:drawSprite(sheet,1)
for slot,id in ipairs({0,4,5,2}) do
 local sprite=app.open(root.."/art_source/tide/pilot_"..id..".aseprite")
 assert(sprite.colorMode==ColorMode.INDEXED and sprite.width==192 and sprite.height==312)
 assert(#sprite.layers>=5)
 local img=Image(192,312,ColorMode.RGB)
 img:drawSprite(sprite,1)
 for y=0,311 do for x=0,191 do
  assert(img:getPixel(x,y)==atlas:getPixel(192*(slot-1)+x,y),"mismatch "..id.." "..x..","..y)
 end end
 print("OK",id,#sprite.layers)
 sprite:close()
end
sheet:close()
