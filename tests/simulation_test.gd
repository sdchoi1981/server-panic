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
	print("Simulation checks passed.")
	quit(0)

func check(condition: bool, message: String) -> bool:
	if not condition:
		push_error("FAIL: " + message)
		quit(1)
		return false
	return true
