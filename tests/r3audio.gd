extends SceneTree
func _initialize():call_deferred("test")
func test():
	var sound=load("res://src/sounds.gd").new()
	root.add_child(sound)
	var rec=AudioEffectRecord.new()
	AudioServer.add_bus_effect(0,rec)
	rec.set_recording_active(true)
	for k in ["cast","bite","ratchet","strain","gulp","splash","chomp","lockon","steal","record","hit","kill","hurt","breakwater","rage"]:
		sound.play(k)
		await create_timer(.48 if k not in ["hit","ratchet"] else .18).timeout
	rec.set_recording_active(false)
	var wav=rec.get_recording()
	var data=wav.data
	var peak=0
	var clips=0
	for i in range(0,data.size(),2):
		var value=absi(data.decode_s16(i))
		peak=maxi(value,peak)
		if value>=32766:clips+=1
	print("FX bank ",sound.sounds.size()," seconds ",wav.get_length()," peak ",peak," clipped ",clips)
	wav.save_to_wav("user://r3fx.wav")
	AudioServer.remove_bus_effect(0,0)
	for player in sound.players:player.stop()
	sound.sea_slot.stop()
	sound.queue_free()
	await create_timer(.45).timeout
	await process_frame
	quit(0 if peak>2000 and not clips else 1)
