extends SceneTree
const Simulation = preload("res://src/simulation.gd")
const SaveService = preload("res://src/save_service.gd")
const Map = preload("res://src/construction_map.gd")

func check(ok: bool, message: String) -> bool:
	if not ok:
		push_error("RC18 FAIL: "+message)
		quit(1)
	return ok

func build(model, key: String) -> bool:
	var cell: Vector2i = model.first_free()
	if not model.buy_at(key,cell):
		return false
	if model.is_network_device(model.cell_id(cell)):
		for id in model.layout:
			if model.layout[id]=="network" and id!=model.cell_id(cell):
				return model.connect_at(model.parse_cell(str(id)),cell)
	return true

func route(days: int, difficulty: String, seed_value: int) -> bool:
	var model = Simulation.new()
	model.rng.seed = seed_value
	model.configure_difficulty(difficulty)
	if not check(model.start_scenario("c6"),"start late-game campaign"):
		return false
	for key in ["server","database","network","generator","cooler"]:
		if not check(build(model,key),"initial construction "+key):
			return false
	if not check(model.sign_contract(3),"bank customer"):
		return false
	for i in range(2):
		if not check(model.hire_staff(),"initial crew"):
			return false
	model.assign_staff(2,"Security")
	model.automation = true
	var start: int = Time.get_ticks_msec()
	for i in range(days):
		if model.wear>25 and model.cash>1000:
			model.repair_facility()
		if not model.infected.is_empty():
			model.respond("restore")
		if model.cash>20000 and model.research_level<3:
			model.research_defense()
		if model.cash>22000 and model.equipment.ddos<3:
			build(model,"ddos")
		if model.cash>24000 and model.equipment.ips<3:
			build(model,"ips")
		if model.cash>26000 and model.equipment.backup<2:
			build(model,"backup")
		if model.cash>30000 and model.equipment.generator<6:
			build(model,"generator")
		if model.cash>35000 and model.equipment.cooler<8:
			build(model,"cooler")
		if model.cash>50000 and model.enterprise.sites.is_empty():
			model.buy_region("Europe")
			model.enterprise.set_plan("vm",2)
		if model.cash>70000 and model.enterprise.sites.size()==1:
			model.buy_region("Asia Pacific")
			model.enterprise.set_plan("kube",2)
		if model.cash>90000 and model.enterprise.sites.size()==2:
			model.buy_region("North America")
		if model.cash>120000 and model.enterprise.sites.size()==3:
			for region in model.enterprise.sites:
				if int(model.enterprise.sites[region])<2:
					model.buy_region(region)
		if model.cash>140000 and model.enterprise.sites.size()==3 and not model.enterprise.site_layouts["Europe"].has("0"):
			model.build_region_module("Europe",0,"gpu")
			model.enterprise.set_plan("training",2)
		model.tick()
		if not check(model.cash>=0 and model.day==i+2 and is_finite(model.uptime) and model.uptime>=0 and model.uptime<=100 and model.history.size()<=Simulation.HISTORY_LIMIT and model.logs.size()<=12,"long-run "+difficulty+" day "+str(model.day)+" cash "+str(model.cash)):
			return false
		if i%73==0:
			var restored = Simulation.new()
			var data = JSON.parse_string(JSON.stringify(model.snapshot(),"",false,true))
			if not check(restored.restore(data) and restored.rng.state==model.rng.state and restored.cash==model.cash and restored.layout==model.layout and restored.enterprise.sites==model.enterprise.sites,"JSON checkpoint"):
				return false
			model = restored
	if not check(model.victory and model.enterprise.business_days>0 and model.enterprise.lifetime_profit>0,"sustainable late game"):
		return false
	print("LONG RUN %s %d days: cash=%d cloud_profit=%d elapsed_ms=%d" % [difficulty,days,model.cash,model.enterprise.lifetime_profit,Time.get_ticks_msec()-start])
	return true

func _initialize() -> void:
	var model = Simulation.new()
	var original: Dictionary = model.online_counts()
	var count: int = model.network_rebuilds
	for i in range(1000):
		model.online_counts()
		model.active_network()
	if not check(model.network_rebuilds==count,"stable graph cache"):
		return
	var altered: Dictionary = model.online_counts()
	altered.server = 999
	if not check(model.online_counts()==original,"caller cannot poison cache"):
		return
	model.links.clear()
	if not check(model.network_capacity()==0 and model.network_rebuilds==count+1,"direct topology mutation invalidates cache"):
		return
	model.migrate_links()
	if not check(model.network_capacity()>0,"reconnect cache"):
		return
	model.infected.append("0,0")
	if not check(model.network_capacity()==0,"infection invalidates cache"):
		return
	if not check(Map.equipment_art("gpu")==Map.equipment_art("gpu"),"atlas reuse"):
		return
	var seeded = Simulation.new()
	seeded.rng.seed = 42
	seeded.rng.randf()
	var frozen: Dictionary = seeded.snapshot()
	seeded.log_event("later")
	if not check(not "later" in str(frozen.logs),"snapshot journal detached"):
		return
	var copy = Simulation.new()
	if not check(copy.restore(JSON.parse_string(JSON.stringify(frozen,"",false,true))),"JSON restore"):
		return
	if not check(copy.rng.state==seeded.rng.state,"RNG state restored: %s vs %s" % [str(copy.rng.state),str(seeded.rng.state)]):
		return
	var expected_next: int = seeded.rng.randi()
	var actual_next: int = copy.rng.randi()
	if not check(actual_next==expected_next,"exact RNG continuation"):
		return
	var path := "user://rc18_recovery_test.json"
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(path+suffix):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	if not check(SaveService.write_save(path,frozen),"write checkpoint"):
		return
	var file := FileAccess.open(path+".tmp",FileAccess.WRITE)
	file.store_string(JSON.stringify(frozen))
	file.close()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	if not check(not SaveService.candidates(path).is_empty(),"recover interrupted temp save"):
		return
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path+".tmp"))
	if not route(365,"Standard",42) or not route(1000,"Expert",77):
		return
	print("RC18 long-run and performance regression checks passed.")
	quit(0)
