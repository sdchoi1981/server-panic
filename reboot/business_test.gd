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
	if Business.ITEMS.size()!=20 or Business.FAMILY.size()!=20:
		quit(1)
		return
	var copy=Business.new()
	if not copy.restore(JSON.parse_string(JSON.stringify(m.snapshot()))) or copy.cash!=m.cash or copy.devices!=m.devices or copy.clients!=m.clients:
		quit(1)
		return
	var saved:Dictionary=copy.snapshot()
	saved.devices.append({"x":100,"y":100,"kind":0,"level":1})
	if copy.restore(saved):
		quit(1)
		return
	for kind in range(Business.ITEMS.size()):
		var catalog=Business.new()
		catalog.cash=200000
		var cell:=Vector2i(1,0)
		if not catalog.place(kind,cell):
			quit(1)
			return
		for tier in range(2,6):
			if not catalog.upgrade(cell) or catalog.devices[cell].level!=tier:
				quit(1)
				return
		if catalog.upgrade(cell):
			quit(1)
			return
	if not m.furnish() or not m.furnish() or m.furnish():
		quit(1)
		return
	print("RC58 paid placement, 100 equipment tiers, save validation, customers, income and furnishings passed")
	quit(0)
