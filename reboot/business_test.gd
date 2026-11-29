extends SceneTree
const Business=preload("res://business.gd")
func _initialize()->void:
	var m=Business.new()
	if m.accept(0) or not m.place(0,Vector2i(1,0)) or not m.place(1,Vector2i(2,0)) or not m.place(2,Vector2i(3,0)):
		quit(1)
		return
	if m.place(0,Vector2i(1,0)) or m.place(0,Vector2i(1,2)) or not m.accept(0) or m.accept(0) or not m.hire():
		quit(1)
		return
	m.advance()
	if m.day!=2 or m.profit<=0 or m.health<95.0:
		quit(1)
		return
	if not m.upgrade(Vector2i(1,0)) or m.devices[Vector2i(1,0)].level!=2:
		quit(1)
		return
	print("Reboot paid placement, capacity, contracts, daily income and upgrade passed")
	quit(0)
