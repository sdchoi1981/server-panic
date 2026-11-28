extends SceneTree
const Simulation = preload("res://src/simulation.gd")
const Catalog = preload("res://src/scenario_catalog.gd")

# Routes use public construction, wiring, hiring, research and response APIs.
# No forced cash, uptime, completion, incident or equipment mutations.
const Routes = preload("res://src/playthrough_routes.gd")

func play(id: String, difficulty: String, seed_value: int) -> bool:
	var model = Simulation.new()
	model.rng.seed = seed_value
	model.configure_difficulty(difficulty)
	if not model.start_scenario(id) or not Routes.prepare(model,id):
		push_error("Scenario preparation failed: %s %s seed %d cash %d" % [id,difficulty,seed_value,model.cash])
		return false
	var deadline: int = int(Catalog.find(id).days)
	while model.scenario_state=="active" and model.day<deadline:
		if not Routes.respond_day(model,id):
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
