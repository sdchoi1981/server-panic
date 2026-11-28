extends SceneTree
const Simulation = preload("res://src/simulation.gd")
const Enterprise = preload("res://src/enterprise.gd")
const ConstructionMap = preload("res://src/construction_map.gd")

func check(ok: bool, message: String) -> bool:
	if not ok:
		push_error("Enterprise FAIL: "+message)
		quit(1)
	return ok

func _initialize() -> void:
	var model = Simulation.new()
	model.rng.seed = 42
	var original: float = model.capacity()
	var legacy: Dictionary = model.snapshot()
	legacy.version = 10
	legacy.erase("enterprise")
	for key in Enterprise.DEVICES:
		legacy.equipment.erase(key)
	var restored = Simulation.new()
	if not check(restored.restore(legacy) and restored.capacity()==original and not restored.enterprise.enabled(),"legacy save"):
		return
	for key in Enterprise.DEVICES:
		var tex: AtlasTexture = ConstructionMap.equipment_art(key)
		if not check(tex.region.size==Vector2(128,128) and tex.atlas.get_size()==Vector2(512,512),"equipment atlas "+key):
			return
	var poor = Simulation.new()
	if not check(not poor.buy_region("Europe") and poor.cash==12000,"regional purchase funds"):
		return
	model.cash = 60000
	for key in ["gpu","liquid","storage","generator"]:
		var cell: Vector2i = model.first_free()
		if not check(model.buy_at(key,cell),"buy "+key):
			return
		if model.is_network_device(model.cell_id(cell)):
			if not check(model.connect_at(Vector2i(2,0),cell),"wire "+key):
				return
	if not check(model.online_counts().gpu==1 and model.online_counts().storage==1,"GPU and storage online"):
		return
	if not check(model.buy_region("Europe") and model.buy_region("Asia Pacific") and model.enterprise.site_capacity()==3600.0,"regional capacity"):
		return
	model.enterprise.set_plan("training",2)
	model.enterprise.set_plan("object",2)
	model.enterprise.set_plan("vm",2)
	model.enterprise.hr_enabled = true
	model.enterprise.benefits = true
	model.enterprise.shifts = true
	model.hire_staff()
	model.tick()
	if not check(model.enterprise.last_revenue>0 and model.enterprise.last_cost>0 and model.enterprise.last_served>0,"enterprise financial activity"):
		return
	var shares: float = model.enterprise.share+model.enterprise.rival_share(0)+model.enterprise.rival_share(1)+model.enterprise.rival_share(2)
	if not check(is_equal_approx(shares,100.0),"market share conservation"):
		return
	var copy = Simulation.new()
	if not check(copy.restore(model.snapshot()) and copy.enterprise.snapshot()==model.enterprise.snapshot() and copy.equipment==model.equipment,"save round trip"):
		return
	var dr = Simulation.new()
	dr.cash = 40000
	dr.buy_region("Europe")
	dr.enterprise.set_plan("kube",2)
	dr.enterprise.routing = "Disaster recovery"
	dr.traffic = dr.capacity()
	var idle: Dictionary = dr.enterprise.tick(dr,dr.online_counts())
	dr.incident = "Power outage"
	dr.incident_days = 2
	var failover: Dictionary = dr.enterprise.tick(dr,dr.online_counts())
	if not check(failover.revenue>idle.revenue,"DR activates spare region during outage"):
		return
	print("Enterprise equipment, revenue, routing, workforce, market and migration checks passed.")
	quit(0)
