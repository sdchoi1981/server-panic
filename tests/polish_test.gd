extends SceneTree
const Simulation = preload("res://src/simulation.gd")
func check(ok: bool, message: String) -> bool:
	if not ok:
		push_error("RC19 FAIL: "+message)
		quit(1)
	return ok
func _initialize() -> void:
	var model = Simulation.new()
	model.cash=50000
	for key in ["server","database","network","cooler","generator"]:
		var cell: Vector2i=model.first_free()
		if not check(model.buy_at(key,cell),"build "+key):
			return
		if model.is_network_device(model.cell_id(cell)):
			if not check(model.connect_at(Vector2i(2,0),cell),"connect "+key):
				return
	model.day=7
	model.polish.tick(model)
	if not check(model.polish.index==0 and model.polish.accept(model) and not model.polish.accept(model),"offer once"):
		return
	var loaded = Simulation.new()
	if not check(loaded.restore(model.snapshot()) and loaded.polish.active and loaded.polish.remaining==3,"offer persistence"):
		return
	var initial: int=loaded.cash
	for i in range(3):
		loaded.day+=1
		loaded.polish.tick(loaded)
	if not check(loaded.cash==initial+1400 and loaded.polish.completed==1 and not loaded.polish.active,"one-time successful bonus"):
		return
	loaded.polish.tick(loaded)
	if not check(loaded.cash==initial+1400,"no duplicate bonus"):
		return
	var weak = Simulation.new()
	weak.day=7
	weak.polish.tick(weak)
	weak.polish.accept(weak)
	var balance: int=weak.cash
	weak.polish.tick(weak)
	if not check(weak.cash==balance and weak.polish.last_result=="Opportunity missed","insufficient capacity fails without fine"):
		return
	var campaign = Simulation.new()
	campaign.start_scenario("c6")
	campaign.day=7
	campaign.polish.tick(campaign)
	if not check(campaign.polish.index==-1,"campaign unaffected"):
		return
	print("RC19 opportunity reward, failure, persistence and campaign isolation passed.")
	quit(0)
