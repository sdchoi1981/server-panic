extends RefCounted

const EQUIPMENT = {
	"server": {"name": "Compute rack", "cost": 1500, "upkeep": 75, "max": 16},
	"database": {"name": "Database", "cost": 2200, "upkeep": 100, "max": 10},
	"cache": {"name": "Cache cluster", "cost": 1800, "upkeep": 65, "max": 5},
	"network": {"name": "Network uplink", "cost": 2000, "upkeep": 80, "max": 10},
	"firewall": {"name": "Firewall / WAF", "cost": 1700, "upkeep": 90, "max": 4},
	"ddos": {"name": "DDoS protection", "cost": 2500, "upkeep": 125, "max": 4},
	"backup": {"name": "Backup vault", "cost": 2000, "upkeep": 65, "max": 3},
	"security": {"name": "Security engineer", "cost": 1200, "upkeep": 180, "max": 5},
	"router": {"name": "Router", "cost": 1300, "upkeep": 45, "max": 8},
	"switch": {"name": "Switch", "cost": 900, "upkeep": 30, "max": 8},
	"balancer": {"name": "Load balancer", "cost": 1800, "upkeep": 60, "max": 6},
	"ups": {"name": "UPS", "cost": 1600, "upkeep": 40, "max": 6},
	"generator": {"name": "Generator", "cost": 2800, "upkeep": 110, "max": 6},
	"cooler": {"name": "Cooling unit", "cost": 1400, "upkeep": 55, "max": 8}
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
var equipment: Dictionary = {"server": 1, "database": 1, "cache": 0, "network": 1, "firewall": 0, "ddos": 0, "backup": 0, "security": 0, "router": 0, "switch": 0, "balancer": 0, "ups": 0, "generator": 0, "cooler": 0}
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
var links: Array = []
const NETWORK_KEYS = ["server", "database", "cache", "network", "firewall", "ddos", "backup", "router", "switch", "balancer"]
const TRANSIT_KEYS = ["network", "router", "switch", "balancer", "firewall", "ddos"]
const WATTS = {"server": 1800, "database": 1400, "cache": 800, "network": 350, "firewall": 450, "ddos": 600, "backup": 700, "security": 0, "router": 250, "switch": 200, "balancer": 400, "ups": 100, "generator": 0, "cooler": 700}
const BASE_POWER = 8000.0
const BASE_COOLING = 5000.0
const MAX_GRID = 8
const EXPANSION_COST = 3500

func _init() -> void:
	rng.randomize()
	rebuild_layout()
	migrate_links()

func is_network_device(id: String) -> bool:
	return layout.has(id) and layout[id] in NETWORK_KEYS

func link_index(a: String, b: String) -> int:
	for i in range(links.size()):
		var edge: Array = links[i]
		if (edge[0] == a and edge[1] == b) or (edge[0] == b and edge[1] == a):
			return i
	return -1

func connect_at(a: Vector2i, b: Vector2i) -> bool:
	var left := cell_id(a)
	var right := cell_id(b)
	if left == right or not is_network_device(left) or not is_network_device(right) or link_index(left,right) >= 0:
		return false
	links.append([left,right])
	return true

func toggle_link(a: Vector2i, b: Vector2i) -> bool:
	var idx := link_index(cell_id(a),cell_id(b))
	if idx >= 0:
		links.remove_at(idx)
		log_event("Cable removed.")
		return true
	if connect_at(a,b):
		log_event("Cable connected.")
		return true
	return false

func parse_cell(id: String) -> Vector2i:
	var parts := id.split(",")
	return Vector2i(int(parts[0]),int(parts[1]))

func migrate_links() -> void:
	# Older saves were implicitly wired. Recreate service connectivity once.
	links.clear()
	var roots: Array[String] = []
	for id in layout:
		if layout[id] == "network":
			roots.append(str(id))
	if roots.is_empty():
		return
	for id in layout:
		if is_network_device(str(id)) and str(id) != roots[0]:
			connect_at(parse_cell(roots[0]),parse_cell(str(id)))

func neighbors(id: String) -> Array[String]:
	var result: Array[String] = []
	for edge in links:
		if edge[0] == id:
			result.append(str(edge[1]))
		elif edge[1] == id:
			result.append(str(edge[0]))
	return result

func reachable(root: String) -> Dictionary:
	# Network gear forwards requests; compute can reach its directly attached data services.
	var seen: Dictionary = {}
	seen[root] = true
	var queue: Array[String] = [root]
	while not queue.is_empty():
		var id: String = queue.pop_front()
		if not layout[id] in TRANSIT_KEYS and layout[id] != "server":
			continue
		for next in neighbors(id):
			if layout[id] == "server" and not layout[next] in ["database","cache","backup"]:
				continue
			if not seen.has(next):
				seen[next] = true
				queue.append(next)
	return seen

func active_network() -> Dictionary:
	# Only components containing an uplink, compute and database serve requests.
	var active: Dictionary = {}
	for id in layout:
		if layout[id] != "network":
			continue
		var seen := reachable(str(id))
		var has_compute := false
		var has_db := false
		for node in seen:
			has_compute = has_compute or layout[node] == "server"
			has_db = has_db or layout[node] == "database"
		if has_compute and has_db:
			for node in seen:
				active[node] = true
	return active

func online_counts() -> Dictionary:
	var counts: Dictionary = {}
	for key in EQUIPMENT:
		counts[key] = 0
	for id in active_network():
		counts[layout[id]] += 1
	return counts

func network_capacity() -> float:
	var online := online_counts()
	var compute: float = online.server * 850.0
	var database: float = online.database * 900.0 * (1.0 + online.cache * 0.22)
	var network: float = online.network * 1200.0
	return minf(compute, minf(database, network))

func power_draw() -> float:
	var total := 0.0
	for key in EQUIPMENT:
		total += float(equipment[key]) * float(WATTS[key])
	return total

func power_supply() -> float:
	var grid: float = 0.0 if incident == "Power outage" and incident_days > 0 else BASE_POWER
	var backup: float = float(equipment.ups) * 2500.0 if grid == 0.0 else 0.0
	return grid + float(equipment.generator) * 6000.0 + backup

func power_factor() -> float:
	return minf(1.0,power_supply()/maxf(1.0,power_draw()))

func heat_output() -> float:
	return maxf(0.0,power_draw()-float(equipment.cooler)*700.0)*0.95

func cooling_supply() -> float:
	return BASE_COOLING + float(equipment.cooler)*4500.0*power_factor()

func temperature() -> float:
	return 24.0 + maxf(0.0,heat_output()-cooling_supply())/350.0

func thermal_factor() -> float:
	return clampf(1.0-maxf(0.0,temperature()-27.0)*0.045,0.2,1.0)

func capacity() -> float:
	return network_capacity()*power_factor()*thermal_factor()

func demand() -> float:
	var total := 0.0
	for index in contracts:
		total += float(CONTRACTS[index].demand)
	return total

func upkeep() -> int:
	var total := 110 + roundi(power_draw()/1000.0*6.0)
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
	for edge in links:
		for i in range(2):
			if edge[i] == from_id:
				edge[i] = to_id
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
		var events := ["DDoS", "Data breach", "Ransomware", "Hardware failure", "Traffic surge", "Power outage"]
		incident = events[rng.randi_range(0, events.size() - 1)]
		incident_days = rng.randi_range(1, 3)
		log_event("Incident: %s detected!" % incident)
	traffic = demand() * rng.randf_range(0.85, 1.15)
	var online := online_counts()
	var penalty := 0.0
	var loss := 0
	if incident_days > 0:
		match incident:
			"DDoS":
				traffic += demand() * 3.5 * maxf(0.05, pow(0.40, online.ddos))
			"Data breach":
				penalty = 25.0 * pow(0.55, online.firewall + equipment.security)
				loss = roundi(1800.0 * pow(0.45, online.firewall + equipment.security))
			"Ransomware":
				penalty = 70.0 * pow(0.50, online.backup + equipment.security)
				loss = roundi(2600.0 * pow(0.40, online.backup + equipment.security))
			"Hardware failure":
				penalty = 22.0 / maxf(1.0, equipment.server)
			"Traffic surge":
				traffic *= 2.2
	uptime = clampf(minf(100.0, capacity() / maxf(1.0, traffic) * 100.0) - penalty, 0.0, 100.0)
	if power_factor() < 0.99:
		log_event("Power shortage: capacity reduced.")
	if thermal_factor() < 0.99:
		log_event("Overheating: add cooling capacity.")
	if incident_days > 0:
		incident_days -= 1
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
	return {"version": 3, "links": links.duplicate(true), "grid_size": grid_size, "layout": layout.duplicate(), "cash": cash, "day": day, "reputation": reputation, "equipment": equipment.duplicate(), "contracts": contracts.duplicate(), "traffic": traffic, "uptime": uptime, "incident": incident, "incident_days": incident_days, "daily_profit": daily_profit, "logs": logs}

func restore(data: Dictionary) -> bool:
	if not data.get("version") in [1, 2, 3] or not data.get("equipment") is Dictionary or not data.get("contracts") is Array:
		return false
	for key in EQUIPMENT:
		if not data.equipment.has(key) and (int(data.get("version",1)) == 3 or key in ["server","database","cache","network","firewall","ddos","backup","security"]):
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
		equipment[key] = clampi(int(data.equipment.get(key,0)), 0, int(EQUIPMENT[key].max))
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
	links.clear()
	if int(data.get("version",1)) < 3:
		migrate_links()
	elif valid_layout:
		var saved_links = data.get("links", [])
		if saved_links is Array:
			for edge in saved_links:
				if edge is Array and edge.size() == 2 and edge[0] is String and edge[1] is String and is_network_device(edge[0]) and is_network_device(edge[1]):
					connect_at(parse_cell(edge[0]),parse_cell(edge[1]))
	else:
		migrate_links()
	return true
