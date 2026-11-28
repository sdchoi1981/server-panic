extends SceneTree
const Simulation = preload("res://src/simulation.gd")
const Catalog = preload("res://src/scenario_catalog.gd")

# Routes use public construction, wiring, hiring, research and response APIs.
# No forced cash, uptime, completion, incident or equipment mutations.
func build_to(model, targets: Dictionary) -> bool:
	for key in targets:
		while int(model.equipment[key])<int(targets[key]):
			var cell: Vector2i = model.first_free()
			if not model.buy_at(str(key),cell):
				return false
			if model.is_network_device(model.cell_id(cell)):
				for id in model.layout:
					if id!=model.cell_id(cell) and model.layout[id]=="network":
						if not model.connect_at(model.parse_cell(str(id)),cell):
							return false
						break
	return true

func hire_research(model) -> bool:
	for i in range(2):
		if not model.hire_staff():
			return false
		if not model.assign_staff(int(model.staff.back().id),"Research"):
			return false
	return true

func prepare(model, id: String) -> bool:
	match id:
		"c1","budget":
			# Expansion reward is available only when building the larger facility.
			if id=="c1":
				if not model.expand() or not model.claim_mission(0):
					return false
			while model.cash<7100 and model.day<10 and model.scenario_state=="active":
				model.tick()
			return build_to(model,{"server":2,"database":2,"network":2,"cooler":1}) and model.sign_contract(1)
		"c2","sla":
			return build_to(model,{"server":3,"database":3,"network":3,"cooler":3,"generator":1}) and model.sign_contract(2)
		"c3","power":
			return build_to(model,{"generator":2,"ups":1})
		"c4","ransom":
			return build_to(model,{"generator":1,"backup":2,"security":2})
		"c5":
			return hire_research(model) and model.start_research("compute")
		"c6":
			return build_to(model,{"server":6,"database":6,"network":5}) and model.sign_contract(3)
		"ddos":
			return build_to(model,{"ddos":3})
	return false

func play(id: String, difficulty: String, seed_value: int) -> bool:
	var model = Simulation.new()
	model.rng.seed = seed_value
	model.configure_difficulty(difficulty)
	if not model.start_scenario(id) or not prepare(model,id):
		push_error("Scenario preparation failed: %s %s seed %d cash %d" % [id,difficulty,seed_value,model.cash])
		return false
	var deadline: int = int(Catalog.find(id).days)
	while model.scenario_state=="active" and model.day<deadline:
		if id in ["c4","ransom"]:
			if not model.infected.is_empty():
				model.respond("restore")
			elif model.cyber_active() and model.response_guard==0:
				model.respond("contain")
		elif id=="ddos" and model.cyber_active() and model.response_guard==0:
			model.respond("mitigate")
		elif id=="c5" and int(model.tech.compute)>=1 and int(model.tech.cooling)==0 and model.research_job.is_empty():
			if not model.start_research("cooling"):
				return false
		model.tick()
		if model.day==4:
			var loaded = Simulation.new()
			if not loaded.restore(model.snapshot()):
				return false
			# Preserve the RNG stream for a reproducible test after save/load.
			loaded.rng.state = model.rng.state
			model = loaded
	if model.scenario_state!="won":
		push_error("Scenario route failed: %s %s seed %d day %d cash %d uptime %.1f progress %s" % [id,difficulty,seed_value,model.day,model.cash,model.uptime,model.scenario_progress()])
		return false
	var completed: int = model.scenario_completed_day
	var final_cash: int = model.cash
	model.update_scenario()
	var restored = Simulation.new()
	if not restored.restore(model.snapshot()) or restored.scenario_state!="won" or restored.scenario_completed_day!=completed or model.cash!=final_cash:
		push_error("Scenario result round trip failed: "+id)
		return false
	print("PASS %s %s seed %d day %d" % [id,difficulty,seed_value,completed])
	return true

func _initialize() -> void:
	var total := 0
	for item in Catalog.SCENARIOS:
		if item.id=="endless":
			continue
		for difficulty in Simulation.DIFFICULTIES:
			for seed_value in [42,77]:
				if not play(str(item.id),str(difficulty),int(seed_value)):
					quit(1)
					return
				total += 1
	var missed = Simulation.new()
	missed.start_scenario("power")
	missed.rng.seed = 42
	missed.tick()
	missed.tick()
	if missed.scenario_state!="failed" or missed.scenario_failure!="Incident target missed":
		push_error("Missed blackout target must fail early")
		quit(1)
		return
	var endless = Simulation.new()
	endless.start_scenario("endless")
	endless.rng.seed = 42
	for i in range(10):
		endless.tick()
	if endless.scenario_state!="active" or endless.day!=11:
		push_error("Endless mode must not inherit a campaign deadline")
		quit(1)
		return
	print("Scenario playthrough checks passed: %d routes, early failure and endless." % total)
	quit(0)
