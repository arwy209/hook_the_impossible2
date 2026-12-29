extends SceneTree
func _initialize():call_deferred("run")
func run():
 var bank=load("res://src/sounds.gd").new()
 root.add_child(bank)
 var signatures=[]
 for k in ["dive","glass","trophy","abyss0","abyss1","abyss2","abyss3","abyss4","abyss5"]:
  if not bank.sounds.has(k):print("missing ",k);quit(1);return
  var data=bank.sounds[k].data
  var peak=0
  for i in range(0,data.size(),2):peak=maxi(peak,absi(data.decode_s16(i)))
  print(k," peak ",peak," bytes ",data.size())
  if peak==0 or hash(data) in signatures:quit(1);return
  signatures.append(hash(data))
 print("Audio OK ",signatures.size())
 bank.sea_slot.stop();bank.sea_slot.stream=null
 bank.tracks.clear();bank.queue_free()
 await process_frame
 await create_timer(.2).timeout
 quit()

