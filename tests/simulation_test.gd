extends SceneTree
const Simulation = preload("res://src/simulation.gd")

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
	print("Simulation and construction checks passed.")
	quit(0)

func check(condition: bool, message: String) -> bool:
	if not condition:
		push_error("FAIL: " + message)
		quit(1)
		return false
	return true
