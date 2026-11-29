extends SceneTree
const Simulation=preload("res://src/simulation.gd")
func check(ok: bool,message: String) -> bool:
	if not ok:
		push_error("Infrastructure FAIL: "+message)
		quit(1)
	return ok

func _initialize() -> void:
	var m=Simulation.new()
	m.configure_difficulty("Relaxed")
	m.rng.seed=42
	var baseline: float=m.network_capacity()
	if not check(not m.design.enabled and baseline>0.0,"legacy mode is neutral"):
		return
	m.cash=160000
	while m.grid_size<9:
		if not check(m.expand(),"expand fixture"):
			return
	if not check(m.design.activate(m),"activate sandbox design"):
		return
	var cash_before: int=m.cash
	var count_before: int=m.equipment.server
	if not check(not m.design.build_row(m,Vector2i(0,1),4,0,"WEB") and m.cash==cash_before and m.equipment.server==count_before,"invalid row leaves cash and equipment unchanged"):
		return
	if not check(m.design.build_row(m,Vector2i(2,2),4,0,"WEB") and m.cash==cash_before-6000 and m.equipment.server==count_before+4,"row pays actual cost and adds four racks"):
		return
	if not check(m.design.build_row(m,Vector2i(4,2),4,2,"WAS") and m.design.build_row(m,Vector2i(6,2),3,0,"DB"),"opposed rows"):
		return
	var aligned: Dictionary=m.design.metrics(m)
	if not check(int(aligned.aligned)>=8 and int(aligned.aisles["3,2"])==1 and int(aligned.aisles["5,2"])==2,"actual facing determines cold and hot aisles"):
		return
	for item in [["network",Vector2i(6,0)],["switch",Vector2i(7,0)],["switch",Vector2i(8,0)]]:
		if not check(m.buy_at(str(item[0]),item[1]),"real backbone / ToR purchase"):
			return
	var additions: int=m.design.auto_wire(m)
	var redundant: Dictionary=m.design.metrics(m)
	if not check(additions>0 and m.design.auto_wire(m)==0 and int(redundant.dual)>=11 and int(redundant.tor_links)==4,"idempotent dual switch and dual uplink connections"):
		return
	if not check(int(redundant.farms.WEB.total)==4 and int(redundant.farms.DB.total)==4 and int(redundant.farms.WEB.dual)==4,"actual farm membership and link status"):
		return
	var network_before: float=m.network_capacity()
	if not check(m.toggle_isolation(Vector2i(6,0)) and int(m.design.metrics(m).dual)==0 and m.network_capacity()<network_before,"uplink loss changes redundancy and throughput"):
		return
	m.toggle_isolation(Vector2i(6,0))
	var heat_before: float=m.design.metrics(m).heat
	if not check(m.buy_at("cooler",Vector2i(3,2)) and int(m.design.metrics(m).blocked)>int(aligned.blocked) and float(m.design.metrics(m).heat)>heat_before,"blocked aisle changes heat"):
		return
	var restored=Simulation.new()
	if not check(restored.restore(JSON.parse_string(JSON.stringify(m.snapshot(),"",false,true))) and restored.design.enabled and restored.design.farm(restored,"2,2")=="WEB" and restored.design.facing(restored,Vector2i(4,2))==2,"JSON save/load preserves assignments and orientation"):
		return
	if not check(restored.move_at(Vector2i(2,2),Vector2i(2,7)) and restored.design.farm(restored,"2,7")=="WEB" and not restored.design.assignments.has("2,2"),"move keeps metadata"):
		return
	if not check(restored.sell_at(Vector2i(2,7)) and not restored.design.assignments.has("2,7"),"sale removes metadata"):
		return
	var old: Dictionary=m.snapshot()
	old.erase("design")
	if not check(restored.restore(old) and not restored.design.enabled,"old save remains opt-out"):
		return
	var campaign=Simulation.new()
	campaign.start_scenario("c3")
	if not check(not campaign.design.activate(campaign),"finite campaign balance unchanged"):
		return
	print("RC44 infrastructure regression passed: rows, access, facing, redundant paths, operating effects, persistence")
	quit(0)
