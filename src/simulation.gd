extends RefCounted

const EQUIPMENT = {
	"server": {"name": "Compute rack", "cost": 1500, "upkeep": 75, "max": 16},
	"database": {"name": "Database", "cost": 2200, "upkeep": 100, "max": 10},
	"cache": {"name": "Cache cluster", "cost": 1800, "upkeep": 65, "max": 5},
	"network": {"name": "Network uplink", "cost": 2000, "upkeep": 80, "max": 10},
	"firewall": {"name": "Firewall / WAF", "cost": 1700, "upkeep": 90, "max": 4},
	"ddos": {"name": "DDoS protection", "cost": 2500, "upkeep": 125, "max": 4},
	"backup": {"name": "Backup vault", "cost": 2000, "upkeep": 65, "max": 3},
	"security": {"name": "Security engineer", "cost": 1200, "upkeep": 180, "max": 5}
}
const CONTRACTS = [
	{"name": "Local web hosting", "demand": 350, "income": 720, "rep": 0},
	{"name": "Online retailer", "demand": 650, "income": 1300, "rep": 45},
	{"name": "Game studio", "demand": 1100, "income": 2100, "rep": 60},
	{"name": "Digital bank", "demand": 1800, "income": 3800, "rep": 75},
	{"name": "Global cloud", "demand": 3200, "income": 6500, "rep": 90}
]
var cash: int = 12000
var day: int = 1
var reputation: float = 55.0
var equipment: Dictionary = {"server": 1, "database": 1, "cache": 0, "network": 1, "firewall": 0, "ddos": 0, "backup": 0, "security": 0}
var contracts: Array = [0]
var traffic: float = 350.0
var uptime: float = 100.0
var incident: String = "None"
var incident_days: int = 0
var daily_profit: int = 0
var logs: Array = ["Welcome to your first data center.", "Local web hosting contract activated."]
var rng := RandomNumberGenerator.new()
var grid_size: int = 5
var layout: Dictionary = {}
const MAX_GRID = 8
const EXPANSION_COST = 3500

func _init() -> void:
	rng.randomize()
	rebuild_layout()

func capacity() -> float:
	var compute: float = equipment.server * 850.0
	var database: float = equipment.database * 900.0 * (1.0 + equipment.cache * 0.22)
	var network: float = equipment.network * 1200.0
	return minf(compute, minf(database, network))

func demand() -> float:
	var total := 0.0
	for index in contracts:
		total += float(CONTRACTS[index].demand)
	return total

func upkeep() -> int:
	var total := 110
	for key in EQUIPMENT:
		total += int(equipment[key]) * int(EQUIPMENT[key].upkeep)
	return total

func income() -> int:
	var total := 0
	for index in contracts:
		total += int(CONTRACTS[index].income)
	return total

func cell_id(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]

func valid_cell(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < grid_size and cell.y < grid_size

func first_free() -> Vector2i:
	for y in range(grid_size):
		for x in range(grid_size):
			var cell := Vector2i(x, y)
			if not layout.has(cell_id(cell)):
				return cell
	return Vector2i(-1, -1)

func rebuild_layout() -> void:
	layout.clear()
	for key in EQUIPMENT:
		for i in range(int(equipment[key])):
			var cell := first_free()
			while not valid_cell(cell) and grid_size < MAX_GRID:
				grid_size += 1
				cell = first_free()
			if valid_cell(cell):
				layout[cell_id(cell)] = key

func can_buy(key: String) -> bool:
	return EQUIPMENT.has(key) and cash >= int(EQUIPMENT[key].cost) and int(equipment[key]) < int(EQUIPMENT[key].max)

func buy(key: String) -> bool:
	return buy_at(key, first_free())

func buy_at(key: String, cell: Vector2i) -> bool:
	if not can_buy(key) or not valid_cell(cell) or layout.has(cell_id(cell)):
		return false
	cash -= int(EQUIPMENT[key].cost)
	equipment[key] += 1
	layout[cell_id(cell)] = key
	log_event("Built %s at %s." % [EQUIPMENT[key].name, cell_id(cell)])
	return true

func move_at(source: Vector2i, target: Vector2i) -> bool:
	var from_id := cell_id(source)
	var to_id := cell_id(target)
	if not valid_cell(source) or not valid_cell(target) or not layout.has(from_id) or layout.has(to_id):
		return false
	layout[to_id] = layout[from_id]
	layout.erase(from_id)
	return true

func expand() -> bool:
	if grid_size >= MAX_GRID or cash < EXPANSION_COST:
		return false
	cash -= EXPANSION_COST
	grid_size += 1
	log_event("Expanded data center to %d x %d." % [grid_size, grid_size])
	return true

func sign_contract(index: int) -> bool:
	if index < 0 or index >= CONTRACTS.size() or contracts.has(index):
		return false
	if reputation < float(CONTRACTS[index].rep):
		return false
	contracts.append(index)
	log_event("Signed: %s." % CONTRACTS[index].name)
	return true

func cancel_contract(index: int) -> bool:
	if not contracts.has(index) or index == 0:
		return false
	contracts.erase(index)
	reputation = maxf(0.0, reputation - 3.0)
	log_event("Cancelled: %s (-3 reputation)." % CONTRACTS[index].name)
	return true

func log_event(message: String) -> void:
	logs.append("D%03d  %s" % [day, message])
	while logs.size() > 12:
		logs.pop_front()

func tick() -> void:
	day += 1
	if incident_days == 0 and day > 4 and rng.randf() < minf(0.42, 0.16 + contracts.size() * 0.045):
		var events := ["DDoS", "Data breach", "Ransomware", "Hardware failure", "Traffic surge"]
		incident = events[rng.randi_range(0, events.size() - 1)]
		incident_days = rng.randi_range(1, 3)
		log_event("Incident: %s detected!" % incident)
	traffic = demand() * rng.randf_range(0.85, 1.15)
	var penalty := 0.0
	var loss := 0
	if incident_days > 0:
		match incident:
			"DDoS":
				traffic += demand() * 3.5 * maxf(0.05, pow(0.40, equipment.ddos))
			"Data breach":
				penalty = 25.0 * pow(0.55, equipment.firewall + equipment.security)
				loss = roundi(1800.0 * pow(0.45, equipment.firewall + equipment.security))
			"Ransomware":
				penalty = 70.0 * pow(0.50, equipment.backup + equipment.security)
				loss = roundi(2600.0 * pow(0.40, equipment.backup + equipment.security))
			"Hardware failure":
				penalty = 22.0 / maxf(1.0, equipment.server)
			"Traffic surge":
				traffic *= 2.2
		incident_days -= 1
	uptime = clampf(minf(100.0, capacity() / maxf(1.0, traffic) * 100.0) - penalty, 0.0, 100.0)
	daily_profit = roundi(income() * uptime / 100.0) - upkeep() - loss
	cash += daily_profit
	reputation = clampf(reputation + (0.65 if uptime >= 98.0 else -(100.0 - uptime) * 0.07) - loss / 1200.0, 0.0, 100.0)
	if loss > 0:
		log_event("Incident costs: $%d." % loss)
	if incident_days == 0 and incident != "None":
		log_event("Incident resolved: %s." % incident)
		incident = "None"
	if cash < 0:
		log_event("INSOLVENT: reduce operating costs or restart.")

func snapshot() -> Dictionary:
	return {"version": 2, "grid_size": grid_size, "layout": layout.duplicate(), "cash": cash, "day": day, "reputation": reputation, "equipment": equipment, "contracts": contracts, "traffic": traffic, "uptime": uptime, "incident": incident, "incident_days": incident_days, "daily_profit": daily_profit, "logs": logs}

func restore(data: Dictionary) -> bool:
	if not data.get("version") in [1, 2] or not data.get("equipment") is Dictionary or not data.get("contracts") is Array:
		return false
	for key in EQUIPMENT:
		if not data.equipment.has(key):
			return false
	var new_contracts: Array = []
	for value in data.contracts:
		var index := int(value)
		if index < 0 or index >= CONTRACTS.size() or new_contracts.has(index):
			return false
		new_contracts.append(index)
	if not new_contracts.has(0):
		return false
	for key in EQUIPMENT:
		equipment[key] = clampi(int(data.equipment[key]), 0, int(EQUIPMENT[key].max))
	contracts = new_contracts
	cash = int(data.get("cash", 12000))
	day = maxi(1, int(data.get("day", 1)))
	reputation = clampf(float(data.get("reputation", 55.0)), 0.0, 100.0)
	traffic = maxf(0.0, float(data.get("traffic", 350.0)))
	uptime = clampf(float(data.get("uptime", 100.0)), 0.0, 100.0)
	incident = str(data.get("incident", "None"))
	incident_days = maxi(0, int(data.get("incident_days", 0)))
	daily_profit = int(data.get("daily_profit", 0))
	logs = data.get("logs", []) if data.get("logs", []) is Array else []
	grid_size = clampi(int(data.get("grid_size", 5)), 5, MAX_GRID)
	var saved_layout = data.get("layout", {})
	var valid_layout := saved_layout is Dictionary
	var totals: Dictionary = {}
	for key in EQUIPMENT:
		totals[key] = 0
	if valid_layout:
		for id in saved_layout:
			var parts := str(id).split(",")
			if parts.size() != 2 or not parts[0].is_valid_int() or not parts[1].is_valid_int():
				valid_layout = false
				break
			var cell := Vector2i(int(parts[0]), int(parts[1]))
			var key = saved_layout[id]
			if not valid_cell(cell) or cell_id(cell) != str(id) or not EQUIPMENT.has(key):
				valid_layout = false
				break
			totals[key] += 1
		if totals != equipment:
			valid_layout = false
	if valid_layout:
		layout = saved_layout.duplicate()
	else:
		rebuild_layout()
	return true
