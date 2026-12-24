extends SceneTree
const H=preload("res://src/harbor.gd")
const V=preload("res://src/voyage.gd")
func _initialize():
	var h=H.new()
	h.sail(0)
	var v=V.new(h)
	v.spawn(1,Vector2(190,180),0)
	for n in 180: v.step(1./60,Vector2.ZERO)
	if v.s.hp>=8: return quit(1)
	print("Stationary target damaged by a real charge: ",v.damage_log)
	quit()