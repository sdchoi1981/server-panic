extends SceneTree
const Simulation = preload("res://src/simulation.gd")
const CozyAudio = preload("res://src/cozy_audio.gd")

func _initialize() -> void:
	var sim = Simulation.new()
	sim.rng.seed = 42
	var initial: int = sim.cash
	if not check(sim.capacity() == 850.0, "Initial bottleneck capacity"):
		return
	if not check(sim.buy("server") and sim.cash == initial - 1500, "Purchase and cash"):
		return
	if not check(sim.sign_contract(1) and not sim.sign_contract(1), "Unique contracts"):
		return
	if not check(not sim.sign_contract(4), "Reputation gate"):
		return
	var exposed = Simulation.new()
	var protected = Simulation.new()
	protected.buy("ddos")
	protected.buy("ddos")
	protected.connect_at(Vector2i(2,0),Vector2i(3,0))
	protected.connect_at(Vector2i(2,0),Vector2i(4,0))
	for model in [exposed, protected]:
		model.rng.seed = 77
		model.incident = "DDoS"
		model.incident_days = 2
		model.tick()
	if not check(protected.uptime > exposed.uptime, "DDoS mitigation"):
		return
	var copy = Simulation.new()
	if not check(copy.restore(sim.snapshot()) and copy.cash == sim.cash and copy.contracts == sim.contracts, "Save round trip"):
		return
	var builder = Simulation.new()
	var start_cash: int = builder.cash
	var start_count: int = builder.equipment.server
	if not check(not builder.buy_at("server", Vector2i(0,0)) and builder.cash == start_cash, "Occupied tile purchase rejected"):
		return
	if not check(not builder.buy_at("server", Vector2i(-1,0)), "Out-of-bounds rejected"):
		return
	if not check(builder.buy_at("server", Vector2i(4,4)) and builder.equipment.server == start_count+1, "Build on chosen tile"):
		return
	if not check(builder.move_at(Vector2i(4,4), Vector2i(3,3)) and not builder.layout.has("4,4") and builder.layout["3,3"] == "server", "Move preserves inventory"):
		return
	if not check(builder.expand() and builder.grid_size == 6, "Room expansion"):
		return
	var restored = Simulation.new()
	if not check(restored.restore(builder.snapshot()) and restored.grid_size == 6 and restored.layout == builder.layout, "Construction save round trip"):
		return
	var legacy: Dictionary = builder.snapshot()
	legacy["version"] = 1
	legacy.erase("layout")
	legacy.erase("grid_size")
	if not check(restored.restore(legacy) and restored.layout.size() == builder.layout.size(), "Legacy save migration"):
		return
	var infra = Simulation.new()
	if not check(infra.links.size() == 2 and infra.network_capacity() == 850.0, "Starter topology is connected"):
		return
	infra.toggle_link(Vector2i(2,0),Vector2i(0,0))
	if not check(infra.capacity() == 0.0, "Disconnect stops service"):
		return
	if not check(infra.connect_at(Vector2i(2,0),Vector2i(0,0)) and not infra.connect_at(Vector2i(0,0),Vector2i(2,0)), "Connect and reject duplicate"):
		return
	infra.move_at(Vector2i(0,0),Vector2i(4,4))
	if not check(infra.link_index("2,0","4,4") >= 0 and infra.network_capacity() == 850.0, "Move retains cable"):
		return
	infra.cash = 100000
	infra.buy_at("server",Vector2i(0,0))
	if not check(infra.network_capacity() == 850.0, "Unwired equipment adds no throughput"):
		return
	infra.buy_at("database",Vector2i(0,1))
	infra.buy_at("network",Vector2i(1,1))
	infra.connect_at(Vector2i(2,0),Vector2i(0,0))
	infra.connect_at(Vector2i(2,0),Vector2i(0,1))
	infra.connect_at(Vector2i(2,0),Vector2i(1,1))
	infra.buy_at("server",Vector2i(2,2))
	if not check(infra.power_factor() < 1.0 and infra.temperature() > 27.0, "Power and heat bottlenecks"):
		return
	var before: float = infra.capacity()
	infra.buy_at("generator",Vector2i(3,3))
	infra.buy_at("cooler",Vector2i(3,4))
	infra.buy_at("cooler",Vector2i(4,3))
	if not check(infra.power_factor() == 1.0 and infra.temperature() == 24.0 and infra.capacity() > before, "Utilities restore capacity"):
		return
	infra.incident = "Power outage"
	infra.incident_days = 2
	var supply: float = infra.power_supply()
	infra.buy_at("ups",Vector2i(4,2))
	if not check(infra.power_supply() == supply + 2500.0, "UPS supplies outage power"):
		return
	if not check(not infra.connect_at(Vector2i(3,3),Vector2i(2,0)), "Utility cable rejected"):
		return
	var loaded = Simulation.new()
	if not check(loaded.restore(infra.snapshot()) and loaded.links == infra.links and loaded.power_supply() == infra.power_supply(), "v3 persistence"):
		return
	var old: Dictionary = builder.snapshot()
	old["version"] = 2
	old.erase("links")
	for key in ["router","switch","balancer","ups","generator","cooler"]:
		old.equipment.erase(key)
	if not check(loaded.restore(old) and loaded.network_capacity() > 0.0 and loaded.equipment.cooler == 0, "v2 save migration"):
		return
	var cyber = Simulation.new()
	cyber.rng.seed = 42
	cyber.start_cyber("DDoS",4)
	var balance: int = cyber.cash
	if not check(cyber.respond("mitigate") and cyber.cash == balance-450 and not cyber.respond("mitigate"), "Emergency response cost and daily limit"):
		return
	var baseline = Simulation.new()
	baseline.rng.seed = 42
	baseline.start_cyber("DDoS",4)
	cyber.tick()
	baseline.tick()
	if not check(cyber.uptime > baseline.uptime and cyber.cyber_stage < baseline.cyber_stage, "Mitigation slows attack and preserves availability"):
		return
	var victim = Simulation.new()
	victim.rng.seed = 42
	victim.start_cyber("Ransomware",5)
	for i in range(3):
		if victim.infected.is_empty():
			victim.tick()
	if not check(not victim.infected.is_empty(), "Ransomware infects a connected device"):
		return
	var id: String = victim.infected[0]
	var cell: Vector2i = victim.parse_cell(id)
	if not check(victim.toggle_isolation(cell) and not victim.toggle_isolation(cell), "Infected device cannot reconnect"):
		return
	var state = Simulation.new()
	if not check(state.restore(victim.snapshot()) and state.infected == victim.infected and state.isolated == victim.isolated, "Cyber save round trip"):
		return
	if not check(state.respond("restore") and not id in state.infected and not id in state.isolated, "Recovery clears infection and isolation"):
		return
	var secure = Simulation.new()
	secure.cash = 50000
	secure.buy_at("ids",Vector2i(3,0))
	secure.buy_at("siem",Vector2i(4,0))
	secure.connect_at(Vector2i(2,0),Vector2i(3,0))
	secure.connect_at(Vector2i(2,0),Vector2i(4,0))
	if not check(secure.detection_score() >= 60 and secure.research_defense() and secure.research_level == 1, "Connected SOC sensors and research"):
		return
	var previous: Dictionary = infra.snapshot()
	previous["version"] = 3
	for key in ["ids","ips","siem"]:
		previous.equipment.erase(key)
	if not check(state.restore(previous) and state.links == infra.links and state.equipment.siem == 0 and state.infected.is_empty(), "v3 to v4 migration"):
		return
	var crew = Simulation.new()
	crew.cash = 50000
	crew.rng.seed = 42
	var funds: int = crew.cash
	if not check(crew.hire_staff() and crew.cash == funds-600 and crew.payroll()==95,"Hiring fee and payroll"):
		return
	if not check(crew.assign_staff(1,"Research") and not crew.assign_staff(1,"Unknown") and not crew.assign_staff(99,"Operations"),"Role validation"):
		return
	if not check(crew.start_research("compute") and not crew.start_research("cooling"),"Research needs staff and allows one project"):
		return
	for i in range(3):
		crew.tick()
	if not check(crew.tech.compute==1 and crew.research_job.is_empty(),"Timed research completion"):
		return
	var upgraded = Simulation.new()
	upgraded.tech.efficiency = 1
	upgraded.tech.cooling = 1
	if not check(upgraded.power_draw()<Simulation.new().power_draw() and upgraded.cooling_supply()>Simulation.new().cooling_supply(),"Technology modifies utility budgets"):
		return
	crew.assign_staff(1,"Operations")
	crew.wear = 45.0
	var before_wear: float = crew.wear
	crew.tick()
	if not check(crew.wear<before_wear and crew.repair_facility() and crew.wear<20.0,"Operations and paid maintenance reduce wear"):
		return
	crew.assign_staff(1,"Security")
	crew.automation = true
	crew.start_cyber("DDoS",4)
	crew.tick()
	if not check(crew.last_auto_day==crew.day and crew.response_guard>0,"Automatic response uses security staff"):
		return
	var staff_copy = Simulation.new()
	if not check(staff_copy.restore(crew.snapshot()) and staff_copy.staff==crew.staff and staff_copy.tech==crew.tech and staff_copy.automation and staff_copy.wear==crew.wear,"Staff and technology persistence"):
		return
	if not check(staff_copy.dismiss_staff(1) and staff_copy.payroll()==0 and not staff_copy.dismiss_staff(1),"Dismissal and payroll"):
		return
	var old4: Dictionary = victim.snapshot()
	old4["version"] = 4
	for key in ["staff","tech","automation","next_staff_id","wear","research_job","research_progress","last_auto_day"]:
		old4.erase(key)
	if not check(staff_copy.restore(old4) and staff_copy.staff.is_empty() and staff_copy.infected==victim.infected and not staff_copy.automation,"v4 migration preserves cyber state"):
		return
	var sound = CozyAudio.new()
	var tune: AudioStreamWAV = sound.make_tune([440.0,660.0],0.1,true)
	var audio_ok: bool = tune.data.size() == 8820 and tune.loop_end == 4410 and tune.loop_mode == AudioStreamWAV.LOOP_FORWARD
	sound.free()
	if not check(audio_ok, "Procedural audio format and looping"):
		return
	print("Simulation, construction and audio checks passed.")
	quit(0)

func check(condition: bool, message: String) -> bool:
	if not condition:
		push_error("FAIL: " + message)
		quit(1)
		return false
	return true
