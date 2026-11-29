extends SceneTree
const Simulation=preload("res://src/simulation.gd")
const Levels=preload("res://src/equipment_levels.gd")
func check(ok: bool, msg: String) -> bool:
	if not ok:
		push_error("Equipment levels FAIL: "+msg)
		quit(1)
	return ok
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	var rows: Array=Levels.catalog(Simulation.EQUIPMENT,Simulation.WATTS)
	var ids: Dictionary={}
	for row in rows:
		ids[row.id]=true
	if not check(rows.size()==100 and ids.size()==100,"20 types x 5 levels"):
		return
	var model=Simulation.new()
	model.cash=10000000
	model.grid_size=12
	var initial_cash: int=model.cash
	var initial_capacity: float=model.network_capacity()
	var server_id: String=""
	for id in model.layout:
		if model.layout[id]=="server":
			server_id=str(id)
			break
	if not check(not server_id.is_empty(),"starter server exists"):
		return
	var cost: int=model.upgrade_cost(server_id)
	var links: Array=model.links.duplicate(true)
	if not check(model.upgrade_at(model.parse_cell(server_id)) and model.cash==initial_cash-cost and model.equipment_level(server_id)==2 and model.links==links and model.equipment.server==1,"in-place upgrade charges once and preserves topology"):
		return
	if not check(model.network_capacity()>initial_capacity and model.online_counts().server==1 and model.online_strengths().server==2,"real throughput, physical counts unchanged"):
		return
	for key in Simulation.EQUIPMENT:
		var cell: Vector2i=model.first_free()
		if not check(model.buy_at(key,cell),"buy "+str(key)):
			return
		var id: String=model.cell_id(cell)
		for level in range(2,6):
			if not check(model.upgrade_at(cell) and model.equipment_level(id)==level,"upgrade "+str(key)+" to "+str(level)):
				return
		if not check(not model.upgrade_at(cell) and model.device_stats(id).strength==5,"maximum tier"):
			return
	var saved: Dictionary=model.snapshot()
	var restored=Simulation.new()
	if not check(restored.restore(saved) and restored.equipment_levels==model.equipment_levels and restored.power_draw()==model.power_draw() and restored.upkeep()==model.upkeep(),"save/load preserves levels and costs"):
		return
	var target: Vector2i=restored.first_free()
	if not check(restored.move_at(restored.parse_cell(server_id),target) and restored.equipment_level(restored.cell_id(target))==2 and not restored.equipment_levels.has(server_id),"moving retains tier"):
		return
	if not check(restored.sell_at(target) and not restored.equipment_levels.has(restored.cell_id(target)),"sale removes tier"):
		return
	saved.erase("equipment_levels")
	var legacy=Simulation.new()
	if not check(legacy.restore(saved) and legacy.equipment_levels.is_empty(),"legacy saves load as level one"):
		return
	var locked=Simulation.new()
	locked.cash=100000
	var cell: Vector2i=locked.parse_cell(server_id)
	if not check(locked.upgrade_at(cell) and not locked.upgrade_at(cell),"higher tiers require facility growth"):
		return
	print("RC49 equipment evolution passed: 100 variants")
	quit(0)
