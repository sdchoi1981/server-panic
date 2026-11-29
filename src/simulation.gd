extends RefCounted

const EquipmentLevels = preload("res://src/equipment_levels.gd")
var equipment_levels: Dictionary = {}
# Furniture choices replace existing furnished slots; no new blocked walkways.
var furniture_choices: Dictionary = {}
const FURNITURE = [{"name":"Office desk","price":220,"zone":"Office"},{"name":"Control desk","price":380,"zone":"SOC"},{"name":"Lounge sofa","price":260,"zone":"Break"},{"name":"Indoor plant","price":90,"zone":"Any"},{"name":"Coffee station","price":180,"zone":"Break"},{"name":"Office cabinet","price":140,"zone":"Office"}]

const ScenarioCatalog = preload("res://src/scenario_catalog.gd")
const Enterprise = preload("res://src/enterprise.gd")
var enterprise = Enterprise.new()
const StrategicGrowth = preload("res://src/strategic_growth.gd")
var strategy = StrategicGrowth.new()
const InfrastructureDesign = preload("res://src/infrastructure_design.gd")
var design = InfrastructureDesign.new()
const StartupJourney = preload("res://src/startup_journey.gd")
var startup = StartupJourney.new()
const MarketEconomy = preload("res://src/market_economy.gd")
var market_economy = MarketEconomy.new()
const CustomerMarket = preload("res://src/customer_market.gd")
var customer_market = CustomerMarket.new()
const CustomerStories = preload("res://src/customer_stories.gd")
var customer_stories = CustomerStories.new()
const CompanyGrowth=preload("res://src/company_growth.gd")
var company_growth=CompanyGrowth.new()
const ManagementDecisions = preload("res://src/management_decisions.gd")
var decisions = ManagementDecisions.new()
const BusinessDepth = preload("res://src/business_depth.gd")
var business_depth = BusinessDepth.new()
var campaign_medal: int = 0
const Polish = preload("res://src/polish.gd")
var polish = Polish.new()
var scenario_id: String = ""
var scenario_state: String = "active"
var scenario_event_started: bool = false
var scenario_event_days_ok: int = 0
var scenario_completed_day: int = 0
var scenario_failure: String = ""
var campaign_revision: int = 2
var campaign_business_streak: int = 0
var campaign_ai_streak: int = 0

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
	"cooler": {"name": "Cooling unit", "cost": 1400, "upkeep": 55, "max": 8},
	"ids": {"name": "IDS sensor", "cost": 1100, "upkeep": 45, "max": 4},
	"ips": {"name": "IPS appliance", "cost": 1900, "upkeep": 70, "max": 4},
	"siem": {"name": "SIEM console", "cost": 2400, "upkeep": 90, "max": 3},
	"gpu": {"name":"GPU rack","cost":4800,"upkeep":230,"max":12},
	"liquid":{"name":"Liquid cooling","cost":3200,"upkeep":100,"max":8},
	"storage":{"name":"Storage array","cost":2800,"upkeep":85,"max":8}
}
const CONTRACTS = [
	{"name": "Local web hosting", "demand": 350, "income": 720, "rep": 0},
	{"name": "Online retailer", "demand": 650, "income": 1300, "rep": 45},
	{"name": "Game studio", "demand": 1100, "income": 2100, "rep": 60},
	{"name": "Digital bank", "demand": 1800, "income": 3800, "rep": 75},
	{"name": "Global cloud", "demand": 3200, "income": 6500, "rep": 90}
]
const DIFFICULTIES = ["Relaxed","Standard","Expert"]
var difficulty: String = "Standard"
var victory: bool = false
var stable_days: int = 0
var cash: int = 12000
var day: int = 1
var reputation: float = 55.0
var equipment: Dictionary = {"server": 1, "database": 1, "cache": 0, "network": 1, "firewall": 0, "ddos": 0, "backup": 0, "security": 0, "router": 0, "switch": 0, "balancer": 0, "ups": 0, "generator": 0, "cooler": 0, "ids": 0, "ips": 0, "siem": 0, "gpu":0, "liquid":0, "storage":0}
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
var infected: Array[String] = []
var isolated: Array[String] = []
var cyber_stage: int = 0
var research_level: int = 0
var last_response_day: int = -1
var response_guard: int = 0
var staff: Array = []
var next_staff_id: int = 1
var automation: bool = false
var tech: Dictionary = {"compute":0,"efficiency":0,"cooling":0}
var research_job: String = ""
var research_progress: int = 0
var wear: float = 0.0
var last_auto_day: int = -1
const ROLES = ["Operations","Security","Research"]
const STAFF_NAMES = ["Mina","Oliver","Hana","Leo","Sora","Finn","Nari","Theo"]
const MAX_STAFF = 8
const CYBER_EVENTS = ["DDoS","Data breach","Ransomware"]
const NETWORK_KEYS = ["server", "database", "cache", "network", "firewall", "ddos", "backup", "router", "switch", "balancer", "ids", "ips", "siem", "gpu", "storage"]
const TRANSIT_KEYS = ["network", "router", "switch", "balancer", "firewall", "ddos", "ips"]
const WATTS = {"server": 1800, "database": 1400, "cache": 800, "network": 350, "firewall": 450, "ddos": 600, "backup": 700, "security": 0, "router": 250, "switch": 200, "balancer": 400, "ups": 100, "generator": 0, "cooler": 700, "ids": 150, "ips": 300, "siem": 350, "gpu":3200, "liquid":500, "storage":1100}
const BASE_POWER = 8000.0
const BASE_COOLING = 5000.0
const MAX_GRID = 12
const EXPANSION_COST = 3500
const ZONES = ["Server","SOC","Office","Break"]
const MISSIONS = [
	{"title":"First expansion","goal":"Expand the facility to 6 × 6","reward":1800},
	{"title":"Growing business","goal":"Sign a second client","reward":1200},
	{"title":"Build your team","goal":"Hire three employees","reward":1800},
	{"title":"Connected capacity","goal":"Reach 1100 RPS network capacity","reward":2400},
	{"title":"Innovation","goal":"Complete any technology research","reward":1800},
	{"title":"Regional hub","goal":"Expand the facility to 9 × 9","reward":4500},
	{"title":"Trusted provider","goal":"Reach 75 reputation","reward":3500}
]
const TUTORIAL = [
	"Advance one day with NEXT DAY.",
	"Buy a second Server and place it on a free tile.",
	"Use CABLE to connect the new Server to your uplink.",
	"Open Clients and sign a second contract.",
	"Open Team and hire an employee.",
	"Use EXPAND to grow the facility."
]
var zones: Dictionary = {}
var rooms: Array = []
var rotations: Dictionary = {}
var history: Array = []
const HISTORY_LIMIT = 90
const ROOM_TILE_COST = 90
const ROOM_BASE_COST = 250
var claimed_missions: Array[int] = []
var tutorial_step: int = 0
var tutorial_skipped: bool = false

func zone_at(cell: Vector2i) -> String:
	return str(zones.get(cell_id(cell),"Server"))

func set_zone(cell: Vector2i, zone: String) -> bool:
	if not valid_cell(cell) or not zone in ZONES or room_index(cell)>=0:
		return false
	var id := cell_id(cell)
	furniture_choices.erase(id)
	if zone == "Server":
		zones.erase(id)
	else:
		zones[id] = zone
	return true

func rotation_at(cell: Vector2i) -> int:
	return int(rotations.get(cell_id(cell),0))

func rotate_at(cell: Vector2i) -> bool:
	var id := cell_id(cell)
	if not layout.has(id) or layout[id]=="security":
		return false
	design.rotate(self,cell)
	var value := (rotation_at(cell)+1)%2
	if value==0:
		rotations.erase(id)
	else:
		rotations[id] = value
	return true

func door_cell(room: Dictionary) -> Vector2i:
	var rect := room_rect(room)
	return Vector2i(rect.end.x-1,rect.position.y+floori(rect.size.y/2.0))

func default_furniture_at(cell: Vector2i) -> int:
	if not valid_cell(cell) or layout.has(cell_id(cell)):
		return -1
	var kind := zone_at(cell)
	if kind=="Server":
		return -1
	var index := room_index(cell)
	if index>=0:
		var rect := room_rect(rooms[index])
		# Furnish the far wall, keeping at least one continuous aisle to the door.
		if cell.x!=rect.position.x or cell==door_cell(rooms[index]):
			return -1
	elif (cell.x+cell.y)%3!=0:
		return -1
	match kind:
		"Office": return 5 if cell.y%3==2 else 0
		"SOC": return 1
		"Break": return [2,3,4][cell.y%3]
	return -1

func furniture_at(cell: Vector2i) -> int:
	var original: int=default_furniture_at(cell)
	if original<0:
		return -1
	return int(furniture_choices.get(cell_id(cell),original))

func furniture_allowed(cell: Vector2i,choice: int) -> bool:
	if choice<0 or choice>=FURNITURE.size() or default_furniture_at(cell)<0:
		return false
	var kind: String=str(FURNITURE[choice].zone)
	return (kind=="Any" or zone_at(cell)==kind)

func buy_furniture(cell: Vector2i,choice: int) -> bool:
	if not furniture_allowed(cell,choice) or furniture_at(cell)==choice or cash<int(FURNITURE[choice].price):
		return false
	cash-=int(FURNITURE[choice].price)
	furniture_choices[cell_id(cell)]=choice
	return true

func walkable(cell: Vector2i) -> bool:
	return valid_cell(cell) and not layout.has(cell_id(cell)) and furniture_at(cell)<0

func can_walk(a: Vector2i,b: Vector2i) -> bool:
	if not walkable(a) or not walkable(b) or absi(a.x-b.x)+absi(a.y-b.y)!=1:
		return false
	var ai := room_index(a)
	var bi := room_index(b)
	if ai==bi:
		return true
	if ai>=0 and (a!=door_cell(rooms[ai]) or b!=a+Vector2i.RIGHT):
		return false
	if bi>=0 and (b!=door_cell(rooms[bi]) or a!=b+Vector2i.RIGHT):
		return false
	return true

func walking_path(start: Vector2i,goal: Vector2i,blocked: Dictionary = {}) -> Array:
	if not walkable(start) or not walkable(goal) or (goal!=start and blocked.has(goal)):
		return []
	var queue: Array[Vector2i] = [start]
	var previous: Dictionary = {}
	previous[start] = start
	var cursor := 0
	while cursor<queue.size():
		var cell: Vector2i = queue[cursor]
		cursor += 1
		if cell==goal:
			var path: Array = [cell]
			while cell!=start:
				cell = previous[cell]
				path.push_front(cell)
			return path
		for delta in [Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP]:
			var next: Vector2i = cell+delta
			if not previous.has(next) and not blocked.has(next) and can_walk(cell,next):
				previous[next] = cell
				queue.append(next)
	return []

func room_rect(room: Dictionary) -> Rect2i:
	return Rect2i(int(room.x),int(room.y),int(room.w),int(room.h))

func room_index(cell: Vector2i) -> int:
	for i in range(rooms.size()):
		if room_rect(rooms[i]).has_point(cell):
			return i
	return -1

func normalized_room(a: Vector2i, b: Vector2i) -> Rect2i:
	var low := Vector2i(mini(a.x,b.x),mini(a.y,b.y))
	return Rect2i(low,Vector2i(absi(a.x-b.x)+1,absi(a.y-b.y)+1))

func room_cost(rect: Rect2i) -> int:
	return ROOM_BASE_COST+rect.get_area()*ROOM_TILE_COST

func room_valid(rect: Rect2i, kind: String) -> bool:
	if not kind in ZONES or rect.size.x<2 or rect.size.y<2 or not valid_cell(rect.position) or not valid_cell(rect.end-Vector2i.ONE):
		return false
	for room in rooms:
		if room_rect(room).intersects(rect):
			return false
	for x in range(rect.position.x,rect.end.x):
		for y in range(rect.position.y,rect.end.y):
			if layout.has(cell_id(Vector2i(x,y))):
				return false
	return true

func construct_room(a: Vector2i,b: Vector2i,kind: String) -> bool:
	var rect := normalized_room(a,b)
	if not room_valid(rect,kind) or cash<room_cost(rect):
		return false
	cash -= room_cost(rect)
	add_room(rect,kind)
	log_event("Room constructed: %s." % kind)
	return true

func add_room(rect: Rect2i,kind: String) -> void:
	for x in range(rect.position.x,rect.end.x):
		for y in range(rect.position.y,rect.end.y):
			set_zone(Vector2i(x,y),kind)
	rooms.append({"x":rect.position.x,"y":rect.position.y,"w":rect.size.x,"h":rect.size.y,"kind":kind})

func demolish_room(cell: Vector2i) -> bool:
	var index := room_index(cell)
	if index<0:
		return false
	var rect := room_rect(rooms[index])
	rooms.remove_at(index)
	for x in range(rect.position.x,rect.end.x):
		for y in range(rect.position.y,rect.end.y):
			set_zone(Vector2i(x,y),"Server")
	log_event("Room demolished.")
	return true

func equipment_allowed(cell: Vector2i) -> bool:
	var index := room_index(cell)
	return index<0 or rooms[index].kind=="Server"

func record_history(revenue: int, expenses: int) -> void:
	history.append({"day":day,"revenue":revenue,"expenses":expenses,"profit":daily_profit,"cash":cash,"traffic":traffic,"uptime":uptime})
	while history.size()>HISTORY_LIMIT:
		history.pop_front()

func mission_ready(index: int) -> bool:
	match index:
		0: return grid_size>=6
		1: return customer_market.won>=1 if strategy.customer_driven else contracts.size()>=2
		2: return staff.size()>=3
		3: return network_capacity()>=1100.0
		4: return int(tech.compute)+int(tech.efficiency)+int(tech.cooling)>0
		5: return grid_size>=9
		6: return reputation>=75.0
	return false

func claim_mission(index: int) -> bool:
	if index<0 or index>=MISSIONS.size() or index in claimed_missions or not mission_ready(index):
		return false
	claimed_missions.append(index)
	cash += int(MISSIONS[index].reward)
	log_event("Mission reward: $%d." % MISSIONS[index].reward)
	return true

func update_tutorial() -> void:
	if tutorial_skipped:
		return
	while tutorial_step<TUTORIAL.size():
		var done := false
		match tutorial_step:
			0: done = day>=2
			1: done = equipment.server>=2
			2: done = int(online_counts().server)>=2
			3: done = customer_market.won>=1 if strategy.customer_driven else contracts.size()>=2
			4: done = staff.size()>=1
			5: done = grid_size>=6
		if not done:
			break
		tutorial_step += 1

func zone_bonus(role: String) -> int:
	var count := 0
	var zone := "Office" if role=="Research" else ("SOC" if role=="Security" else "Break")
	for id in zones:
		if zones[id]==zone and not layout.has(id):
			count += 1
	return 1 if count>=3 and staff_skill(role)>0 else 0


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
	_ensure_network()
	var result: Array[String] = []
	result.assign(_network_adjacency.get(id,[]))
	return result

func reachable(root: String) -> Dictionary:
	_ensure_network()
	return _reachable_cached(root)

func _reachable_cached(root: String) -> Dictionary:
	# Network gear forwards requests; compute can reach its directly attached data services.
	var seen: Dictionary = {}
	seen[root] = true
	var queue: Array[String] = [root]
	while not queue.is_empty():
		var id: String = queue.pop_front()
		if not layout.has(id) or (not layout[id] in TRANSIT_KEYS and layout[id] != "server"):
			continue
		for next in _network_adjacency.get(id,[]):
			if layout[id] == "server" and not layout[next] in ["database","cache","backup"]:
				continue
			if not seen.has(next) and not next in isolated and not next in infected:
				seen[next] = true
				queue.append(next)
	return seen

var _network_input: Array = []
var _network_active: Dictionary = {}
var _network_counts: Dictionary = {}
var _network_adjacency: Dictionary = {}
var network_rebuilds: int = 0

func _ensure_network() -> void:
	if _network_input.size()==4 and _network_input[0]==layout and _network_input[1]==links and _network_input[2]==infected and _network_input[3]==isolated:
		return
	_network_input = [layout.duplicate(),links.duplicate(true),infected.duplicate(),isolated.duplicate()]
	_network_adjacency.clear()
	for edge in links:
		var a: String = str(edge[0])
		var b: String = str(edge[1])
		if not layout.has(a) or not layout.has(b):
			continue
		if not _network_adjacency.has(a):
			_network_adjacency[a] = []
		if not _network_adjacency.has(b):
			_network_adjacency[b] = []
		_network_adjacency[a].append(b)
		_network_adjacency[b].append(a)
	_network_active = _calculate_active_network()
	_network_counts = {}
	for key in EQUIPMENT:
		_network_counts[key] = 0
	for id in _network_active:
		_network_counts[layout[id]] += 1
	network_rebuilds += 1

func active_network() -> Dictionary:
	_ensure_network()
	return _network_active.duplicate()

func _calculate_active_network() -> Dictionary:
	# Only components containing an uplink, compute and database serve requests.
	var active: Dictionary = {}
	for id in layout:
		if layout[id] != "network" or str(id) in isolated or str(id) in infected:
			continue
		var seen := _reachable_cached(str(id))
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
	_ensure_network()
	return _network_counts.duplicate()

func equipment_level(id: String) -> int:
	return clampi(int(equipment_levels.get(id,1)),1,EquipmentLevels.MAX_LEVEL)

func device_stats(id: String, level: int = 0) -> Dictionary:
	if not layout.has(id):
		return {}
	var key: String=str(layout[id])
	return EquipmentLevels.stats(EQUIPMENT[key],int(WATTS[key]),equipment_level(id) if level==0 else level)

func equipment_unlock_level() -> int:
	return EquipmentLevels.unlocked(grid_size,startup.active(),startup.stage)

func upgrade_cost(id: String) -> int:
	if not layout.has(id) or equipment_level(id)>=EquipmentLevels.MAX_LEVEL:
		return 0
	return int(device_stats(id,equipment_level(id)+1).cost)-int(device_stats(id).cost)

func can_upgrade(id: String) -> bool:
	return layout.has(id) and equipment_level(id)<equipment_unlock_level() and not id in infected and not id in isolated and cash>=upgrade_cost(id)

func upgrade_at(cell: Vector2i) -> bool:
	var id: String=cell_id(cell)
	if not can_upgrade(id):
		return false
	cash-=upgrade_cost(id)
	equipment_levels[id]=equipment_level(id)+1
	return true

func effective_equipment(key: String) -> int:
	var total: int=int(equipment.get(key,0))
	for id in equipment_levels:
		if layout.get(id)==key:
			total+=equipment_level(str(id))-1
	return total

func online_strengths() -> Dictionary:
	var result: Dictionary=online_counts()
	for id in equipment_levels:
		if _network_active.has(id) and layout.has(id):
			result[layout[id]]+=equipment_level(str(id))-1
	return result

func network_capacity() -> float:
	var online := online_strengths()
	var compute: float = online.server * 850.0 * (1.0 + int(tech.compute)*0.20)
	var database: float = online.database * 900.0 * (1.0 + online.cache * 0.22)
	var network: float = online.network * 1200.0
	var counts: Dictionary=online_counts()
	# Upgraded transit/storage gear improves service efficiency, without altering legacy L1 behavior.
	var improvements: int=int(online.router+online.switch+online.balancer+online.storage-counts.router-counts.switch-counts.balancer-counts.storage)
	return minf(compute, minf(database, network))*(1.0+minf(0.60,float(improvements)*0.04))*strategy.compute_multiplier()*(float(design.metrics(self).network) if design.enabled else 1.0)

func power_draw() -> float:
	var total := 0.0
	for key in EQUIPMENT:
		total += float(equipment[key]) * float(WATTS[key])
	for id in equipment_levels:
		if layout.has(id):
			total+=float(device_stats(str(id)).watts)-float(WATTS[layout[id]])
	return total * (1.0-int(tech.efficiency)*0.08)*strategy.power_multiplier(self)*(float(design.metrics(self).power) if design.enabled else 1.0)

func power_supply() -> float:
	var grid: float = 0.0 if incident == "Power outage" and incident_days > 0 else BASE_POWER
	var backup: float = float(effective_equipment("ups")) * 2500.0 if grid == 0.0 else 0.0
	return grid + float(effective_equipment("generator")) * 6000.0 + backup + (6000.0 if grid==0.0 and customer_market.standby_active(self,"Power outage") else 0.0)

func power_factor() -> float:
	return minf(1.0,power_supply()/maxf(1.0,power_draw()))

func heat_output() -> float:
	var cooler_watts: float=float(equipment.cooler)*700.0
	for id in equipment_levels:
		if layout.get(id,"")=="cooler":
			cooler_watts+=float(device_stats(str(id)).watts)-700.0
	return maxf(0.0,power_draw()-cooler_watts*(1.0-int(tech.efficiency)*0.08))*0.95*strategy.heat_multiplier(self)*(float(design.metrics(self).heat) if design.enabled else 1.0)

func cooling_supply() -> float:
	return (BASE_COOLING + (float(effective_equipment("cooler"))*4500.0+float(effective_equipment("liquid"))*9000.0)*power_factor())*(1.0+int(tech.cooling)*0.15)*strategy.cooling_multiplier()

func temperature() -> float:
	return 24.0 + maxf(0.0,heat_output()-cooling_supply())/350.0

func thermal_factor() -> float:
	return clampf(1.0-maxf(0.0,temperature()-27.0)*0.045,0.2,1.0)

func capacity() -> float:
	return network_capacity()*power_factor()*thermal_factor()*(1.0-wear/200.0)

func demand() -> float:
	var total := 0.0
	for index in contracts:
		total += float(CONTRACTS[index].demand)
	return total + business_depth.extra_demand() + customer_market.extra_demand()+strategy.story_load()+(customer_stories.extra_demand() if customer_stories.allowed(self) else 0.0)

func upkeep() -> int:
	var total := 110 + startup.rent_daily() + roundi(power_draw()/1000.0*6.0*market_economy.tariff(day)) + payroll()+strategy.facility_overhead(self)
	for key in EQUIPMENT:
		total += int(equipment[key]) * int(EQUIPMENT[key].upkeep)
	for id in equipment_levels:
		if layout.has(id):
			total+=int(device_stats(str(id)).upkeep)-int(EQUIPMENT[layout[id]].upkeep)
	return total

func income() -> int:
	var total := 0
	for index in contracts:
		total += int(CONTRACTS[index].income)
	return total+startup.fee_adjustment(self)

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
	design.faces.clear()
	design.assignments.clear()
	layout.clear()
	equipment_levels.clear()
	for key in EQUIPMENT:
		for i in range(int(equipment[key])):
			var cell := first_free()
			while not valid_cell(cell) and grid_size < MAX_GRID:
				grid_size += 1
				cell = first_free()
			if valid_cell(cell):
				layout[cell_id(cell)] = key

func can_buy(key: String) -> bool:
	return startup.allowed_equipment(key) and EQUIPMENT.has(key) and cash >= int(EQUIPMENT[key].cost) and int(equipment[key]) < int(EQUIPMENT[key].max)

func buy(key: String) -> bool:
	return buy_at(key, first_free())

func buy_at(key: String, cell: Vector2i) -> bool:
	if not can_buy(key) or not valid_cell(cell) or layout.has(cell_id(cell)) or not equipment_allowed(cell):
		return false
	cash -= int(EQUIPMENT[key].cost)
	equipment[key] += 1
	layout[cell_id(cell)] = key
	log_event("Built %s at %s." % [EQUIPMENT[key].name, cell_id(cell)])
	return true

func sale_value(cell: Vector2i) -> int:
	var id := cell_id(cell)
	if not layout.has(id):
		return 0
	return floori(float(device_stats(id).cost)*0.60)

func sell_at(cell: Vector2i) -> bool:
	var id := cell_id(cell)
	if not valid_cell(cell) or not layout.has(id) or id in infected:
		return false
	var key: String = layout[id]
	var value := sale_value(cell)
	cash += value
	equipment[key] -= 1
	layout.erase(id)
	equipment_levels.erase(id)
	design.remove(id)
	rotations.erase(id)
	isolated.erase(id)
	for i in range(links.size()-1,-1,-1):
		if id in links[i]:
			links.remove_at(i)
	log_event("Sold %s for $%d." % [EQUIPMENT[key].name,value])
	return true

func move_at(source: Vector2i, target: Vector2i) -> bool:
	var from_id := cell_id(source)
	var to_id := cell_id(target)
	if not valid_cell(source) or not valid_cell(target) or not layout.has(from_id) or layout.has(to_id) or not equipment_allowed(target):
		return false
	layout[to_id] = layout[from_id]
	if equipment_levels.has(from_id):
		equipment_levels[to_id]=equipment_levels[from_id]
		equipment_levels.erase(from_id)
	design.move(from_id,to_id)
	layout.erase(from_id)
	if rotations.has(from_id):
		rotations[to_id] = rotations[from_id]
		rotations.erase(from_id)
	for states in [infected,isolated]:
		var idx: int = states.find(from_id)
		if idx >= 0:
			states[idx] = to_id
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
	if startup.active():
		return false
	if index < 0 or index >= CONTRACTS.size() or contracts.has(index) or not strategy.legacy_contract_allowed(index):
		return false
	if reputation < float(CONTRACTS[index].rep):
		return false
	contracts.append(index)
	log_event("Signed: %s." % CONTRACTS[index].name)
	return true

func cancel_contract(index: int) -> bool:
	if startup.active():
		return false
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

func cyber_active() -> bool:
	return incident in CYBER_EVENTS and incident_days > 0

func detection_score() -> int:
	var online := online_strengths()
	return mini(100, 20 + int(online.ids)*25 + int(online.siem)*30 + effective_equipment("security")*10 + research_level*10 + (staff_skill("Security")+strategy.security_bonus())*5 + zone_bonus("Security")*5)

func start_cyber(kind: String, days: int = 4) -> void:
	if not kind in CYBER_EVENTS:
		return
	incident = kind
	incident_days = maxi(1,days)
	cyber_stage = 1
	response_guard = 0
	log_event("SOC alert: %s." % kind)

func toggle_isolation(cell: Vector2i) -> bool:
	var id := cell_id(cell)
	if not is_network_device(id):
		return false
	if id in isolated:
		if id in infected:
			return false
		isolated.erase(id)
		log_event("Device returned to service.")
	else:
		isolated.append(id)
		log_event("Device isolated: %s." % id)
	return true

func research_cost() -> int:
	return 1200 + research_level*1000

func research_defense() -> bool:
	if research_level >= 3 or cash < research_cost():
		return false
	cash -= research_cost()
	research_level += 1
	log_event("Security research upgraded to L%d." % research_level)
	return true

func response_cost(kind: String) -> int:
	match kind:
		"mitigate": return 450
		"contain": return 350
		"restore": return 500
	return -1

func can_respond(kind: String) -> bool:
	var cost := response_cost(kind)
	if cost < 0 or cash < cost or last_response_day == day:
		return false
	match kind:
		"mitigate": return cyber_active() and incident == "DDoS"
		"contain": return cyber_active() and incident in ["Data breach","Ransomware"]
		"restore": return not infected.is_empty()
	return false

func respond(kind: String) -> bool:
	if not can_respond(kind):
		return false
	cash -= response_cost(kind)
	last_response_day = day
	match kind:
		"mitigate":
			response_guard = 2
			cyber_stage = maxi(1,cyber_stage-1)
			log_event("SOC: emergency traffic mitigation enabled.")
		"contain":
			response_guard = 2
			cyber_stage = maxi(1,cyber_stage-1)
			for id in infected:
				if not id in isolated:
					isolated.append(id)
			log_event("SOC: containment enabled.")
		"restore":
			var online := online_strengths()
			var limit: int = 1 + int(online.backup) + research_level
			for i in range(mini(limit, infected.size())):
				var id: String = infected.pop_front()
				isolated.erase(id)
			log_event("SOC: recovered affected devices.")
	return true

func spread_infection(online: Dictionary) -> void:
	if incident != "Ransomware" or response_guard > 0:
		return
	var candidates: Array[String] = []
	if infected.is_empty():
		for id in active_network():
			if layout[id] in ["server","database"]:
				candidates.append(str(id))
	else:
		for id in infected:
			if id in isolated:
				continue
			var adjacent := neighbors(id)
			for neighbor in neighbors(id):
				if layout[neighbor] in TRANSIT_KEYS and not neighbor in isolated and not neighbor in infected:
					for downstream in neighbors(neighbor):
						if not downstream in adjacent:
							adjacent.append(downstream)
			for neighbor in adjacent:
				if layout[neighbor] in ["server","database","cache"] and not neighbor in infected and not neighbor in isolated and not neighbor in candidates:
					candidates.append(neighbor)
	if not candidates.is_empty() and rng.randf() < clampf(0.95 - float(online.ips)*0.22 - research_level*0.12,0.12,0.95):
		var target: String = candidates[rng.randi_range(0,candidates.size()-1)]
		infected.append(target)
		log_event("SOC: compromised device %s. Isolate and restore." % target)

func payroll() -> int:
	var total := 0
	for worker in staff:
		total += staff_salary(worker)
	return total

func staff_skill(role: String) -> int:
	var total := 0
	for worker in staff:
		if worker.role == role:
			total += int(worker.skill)+int(worker.get("rank",0))+strategy.certification(worker)
	return total

func hire_staff() -> bool:
	if staff.size() >= MAX_STAFF or cash < 600:
		return false
	cash -= 600
	var id := next_staff_id
	next_staff_id += 1
	staff.append({"id":id,"name":STAFF_NAMES[(id-1)%STAFF_NAMES.size()],"role":"Operations","skill":1,"xp":0,"rank":0})
	log_event("Hired %s." % staff.back().name)
	return true

func assign_staff(id: int, role: String) -> bool:
	if not role in ROLES:
		return false
	for worker in staff:
		if worker.id == id:
			worker.role = role
			return true
	return false

func dismiss_staff(id: int) -> bool:
	for i in range(staff.size()):
		if staff[i].id == id:
			staff.remove_at(i)
			strategy.certifications.erase(str(id))
			if int(strategy.training.get("id",-1))==id:
				strategy.training={}
			return true
	return false

func tech_cost(key: String) -> int:
	return 900 + int(tech.get(key,0))*700

func start_research(key: String) -> bool:
	if not tech.has(key) or tech[key]>=3 or not research_job.is_empty() or staff_skill("Research")==0 or cash<tech_cost(key):
		return false
	cash -= tech_cost(key)
	research_job = key
	research_progress = 0
	log_event("Research started: %s." % key)
	return true

func repair_facility() -> bool:
	if wear<=0.0 or cash<250:
		return false
	cash -= 250
	wear = maxf(0.0,wear-30.0)
	log_event("Manual maintenance completed.")
	return true

func staff_day() -> void:
	var ops := staff_skill("Operations") + zone_bonus("Operations")
	wear = clampf(wear + 1.0 + maxf(0.0,temperature()-27.0)*0.3 - float(ops)*2.0,0.0,100.0)
	if not research_job.is_empty():
		research_progress += staff_skill("Research") + zone_bonus("Research")+strategy.research_bonus()
		if research_progress >= 3+int(tech[research_job])*2:
			tech[research_job] += 1
			log_event("Research completed: %s L%d." % [research_job,tech[research_job]])
			research_job = ""
			research_progress = 0
	for worker in staff:
		if worker.skill < 3:
			worker.xp += 1
		if worker.xp >= 5 and worker.skill < 3:
			worker.skill += 1
			worker.xp = 0
			log_event("%s gained a skill level." % worker.name)

func automated_response() -> void:
	if not automation or staff_skill("Security")==0 or last_auto_day==day:
		return
	var response := ""
	if not infected.is_empty():
		response = "restore"
	elif cyber_active() and response_guard==0:
		response = "mitigate" if incident=="DDoS" else "contain"
	if not response.is_empty() and respond(response):
		last_auto_day = day
		log_event("Security team: automatic response.")

func configure_difficulty(value: String) -> void:
	if day != 1 or not value in DIFFICULTIES:
		return
	difficulty = value
	cash = 18000 if value=="Relaxed" else (9000 if value=="Expert" else 12000)

func incident_probability() -> float:
	var factor := 0.55 if difficulty=="Relaxed" else (1.35 if difficulty=="Expert" else 1.0)
	return minf(0.65,minf(0.42,0.16+contracts.size()*0.045)*factor)

func victory_ready() -> bool:
	return grid_size>=9 and (customer_market.expired>=3 if strategy.customer_driven else contracts.size()>=4) and network_capacity()>=3200.0 and reputation>=80.0 and stable_days>=5 and cash>=0

func update_victory() -> void:
	if uptime>=99.0 and daily_profit>0:
		stable_days += 1
	else:
		stable_days = 0
	if not victory and victory_ready():
		victory = true
		log_event("Milestone: regional cloud champion!")

func tick() -> void:
	if scenario_state=="failed" or cash<0 or not startup.can_advance(self):
		return
	day += 1
	strategy.before_day(self)
	var scenario: Dictionary = ScenarioCatalog.find(scenario_id)
	if not scenario.is_empty() and not scenario_event_started and scenario.has("event") and day>=int(scenario.event_day):
		scenario_event_started = true
		var kind: String = str(scenario.event)
		if kind in CYBER_EVENTS:
			start_cyber(kind,int(scenario.event_length))
		else:
			incident = kind
			incident_days = int(scenario.event_length)
			log_event("Incident: %s detected!" % incident)
	var scripted: bool = not scenario.is_empty() and scenario_id!="endless" and scenario_state=="active"
	if not startup.active() and not scripted and incident_days == 0 and day > (8 if difficulty=="Relaxed" else (3 if difficulty=="Expert" else 4)) and rng.randf() < incident_probability():
		var events := ["DDoS", "Data breach", "Ransomware", "Hardware failure", "Traffic surge", "Power outage"]
		incident = events[rng.randi_range(0, events.size() - 1)]
		incident_days = rng.randi_range(3, 5) if incident in CYBER_EVENTS else rng.randi_range(1, 3)
		cyber_stage = 1 if incident in CYBER_EVENTS else 0
		log_event("Incident: %s detected!" % incident)
	var standby_expense: int=customer_market.prepare_standby(self)
	staff_day()
	var auto_cost: int = cash
	automated_response()
	auto_cost -= cash
	traffic = demand() * rng.randf_range(0.85, 1.15)
	var online := online_strengths()
	if cyber_active():
		var advance_stage: bool = response_guard == 0 and (detection_score() < 60 or day % 2 == 0)
		cyber_stage = clampi(cyber_stage+1 if advance_stage else cyber_stage,1,5)
		spread_infection(online)
		online = online_strengths()
	var severity: float = 1.0 + maxf(0.0,cyber_stage-1)*0.20
	var response_factor: float = 0.35 if response_guard > 0 else 1.0
	var penalty := 0.0
	var loss := 0
	if incident_days > 0:
		match incident:
			"DDoS":
				traffic += demand() * 3.5 * severity * response_factor * maxf(0.05, pow(0.40, online.ddos) * pow(0.8, online.ips+research_level))
			"Data breach":
				penalty = 25.0 * severity * response_factor * pow(0.55, online.firewall + effective_equipment("security") + online.ips + research_level)
				loss = roundi(1800.0 * severity * response_factor * pow(0.45, online.firewall + effective_equipment("security") + online.ips + research_level))
			"Ransomware":
				penalty = 70.0 * severity * response_factor * pow(0.50, online.backup + effective_equipment("security") + research_level)
				loss = roundi(2600.0 * severity * response_factor * pow(0.40, online.backup + effective_equipment("security") + research_level))
			"Hardware failure":
				penalty = 22.0 / maxf(1.0, effective_equipment("server") + staff_skill("Operations"))
				if customer_market.standby_active(self,"Hardware failure"):
					penalty*=0.25
			"Traffic surge":
				traffic *= startup.launch_multiplier() if startup.active() else (1.35 if customer_market.standby_active(self,"Traffic surge") else 2.2)
	uptime = clampf(minf(100.0, capacity() / maxf(1.0, traffic) * 100.0) - penalty, 0.0, 100.0)
	if power_factor() < 0.99:
		log_event("Power shortage: capacity reduced.")
	if thermal_factor() < 0.99:
		log_event("Overheating: add cooling capacity.")
	var had_outage: bool = incident_days>0
	if incident_days > 0:
		if scenario_event_started and not scenario.is_empty() and incident==str(scenario.get("event","")):
			if uptime>=(85.0 if incident=="DDoS" else 90.0):
				scenario_event_days_ok += 1
		if not strategy.customer_driven:
			incident_days -= 1
	response_guard = maxi(0,response_guard-1)
	var revenue := roundi(income() * uptime / 100.0 * (1.12 if difficulty=="Relaxed" else (0.92 if difficulty=="Expert" else 1.0)))
	var business: Dictionary = enterprise.tick(self,online,had_outage)
	revenue += int(business.revenue)
	var market_result: Dictionary=customer_market.tick(self)
	if strategy.customer_driven and had_outage:
		incident_days=maxi(0,incident_days-1)
	revenue+=int(market_result.revenue)+strategy.story_revenue(self)+customer_stories.tick(self)
	var financing: Dictionary=market_economy.tick(self)
	if market_economy.enabled:
		if not enterprise.enabled():
			enterprise.simulate_rivals(self)
		market_economy.settle_rivals(self)
	var expenses := upkeep() + loss + auto_cost + int(business.cost)+int(market_result.cost)+int(financing.interest)+standby_expense
	daily_profit = revenue - expenses
	cash += daily_profit + auto_cost-int(financing.principal)
	record_history(revenue,expenses)
	reputation = clampf(reputation + (0.65 if uptime >= 98.0 else -(100.0 - uptime) * 0.07) - loss / 1200.0, 0.0, 100.0)
	if loss > 0:
		log_event("Incident costs: $%d." % loss)
	if incident_days == 0 and incident != "None":
		log_event("Incident resolved: %s." % incident)
		incident = "None"
		cyber_stage = 0
		response_guard = 0
	update_victory()
	update_campaign_business()
	update_scenario()
	polish.tick(self)
	business_depth.settle(self)
	decisions.tick(self)
	strategy.finish_day(self)
	startup.after_day(self)
	if cash < 0:
		log_event("INSOLVENT: reduce operating costs or restart.")

func snapshot() -> Dictionary:
	return {"version": 12, "equipment_levels":equipment_levels.duplicate(), "furniture_choices":furniture_choices.duplicate(), "rng_seed":str(rng.seed), "rng_state":str(rng.state), "rng_seed_parts":rng_parts(rng.seed), "rng_state_parts":rng_parts(rng.state), "enterprise":enterprise.snapshot(),"polish":polish.snapshot(),"business_depth":business_depth.snapshot(),"decisions":decisions.snapshot(),"customer_market":customer_market.snapshot(),"customer_stories":customer_stories.snapshot(),"company_growth":company_growth.snapshot(),"market_economy":market_economy.snapshot(),"strategy":strategy.snapshot(),"design":design.snapshot(),"startup":startup.snapshot(),"campaign_medal":campaign_medal, "scenario_id":scenario_id,"campaign_revision":campaign_revision,"campaign_business_streak":campaign_business_streak,"campaign_ai_streak":campaign_ai_streak, "scenario_state":scenario_state, "scenario_event_started":scenario_event_started, "scenario_event_days_ok":scenario_event_days_ok, "scenario_completed_day":scenario_completed_day, "scenario_failure":scenario_failure, "rotations":rotations.duplicate(), "rooms":rooms.duplicate(true), "history":history.duplicate(true), "difficulty":difficulty, "victory":victory, "stable_days":stable_days, "zones":zones.duplicate(), "claimed_missions":claimed_missions.duplicate(), "tutorial_step":tutorial_step, "tutorial_skipped":tutorial_skipped, "staff":staff.duplicate(true), "next_staff_id":next_staff_id, "automation":automation, "tech":tech.duplicate(), "research_job":research_job, "research_progress":research_progress, "wear":wear, "last_auto_day":last_auto_day, "infected": infected.duplicate(), "isolated": isolated.duplicate(), "cyber_stage": cyber_stage, "research_level": research_level, "last_response_day": last_response_day, "response_guard": response_guard, "links": links.duplicate(true), "grid_size": grid_size, "layout": layout.duplicate(), "cash": cash, "day": day, "reputation": reputation, "equipment": equipment.duplicate(), "contracts": contracts.duplicate(), "traffic": traffic, "uptime": uptime, "incident": incident, "incident_days": incident_days, "daily_profit": daily_profit, "logs": logs.duplicate()}

func restore(data: Dictionary) -> bool:
	if not int(data.get("version",0)) in [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12] or not data.get("equipment") is Dictionary or not data.get("contracts") is Array:
		return false
	for key in EQUIPMENT:
		if not data.equipment.has(key) and (not key in Enterprise.DEVICES or int(data.get("version",1))>=11) and (int(data.get("version",1)) >= 4 or key in ["server","database","cache","network","firewall","ddos","backup","security"]):
			return false
	var new_contracts: Array = []
	for value in data.contracts:
		var index := int(value)
		if index < 0 or index >= CONTRACTS.size() or new_contracts.has(index):
			return false
		new_contracts.append(index)
	var founder=StartupJourney.new()
	founder.restore(data.get("startup",{}))
	if founder.enabled and not str(data.get("scenario_id","")).is_empty():
		return false
	if not new_contracts.has(0) and not (founder.enabled and founder.stage<=1 and new_contracts.is_empty()):
		return false
	if founder.enabled and ((founder.stage<=1 and not new_contracts.is_empty()) or (founder.stage==6 and not new_contracts.has(1)) or (founder.stage>=1 and founder.lease<0)):
		return false
	for key in EQUIPMENT:
		equipment[key] = clampi(int(data.equipment.get(key,0)), 0, int(EQUIPMENT[key].max))
	contracts = new_contracts
	startup=founder
	cash = int(data.get("cash", 12000))
	day = maxi(1, int(data.get("day", 1)))
	reputation = clampf(float(data.get("reputation", 55.0)), 0.0, 100.0)
	traffic = maxf(0.0, float(data.get("traffic", 350.0)))
	uptime = clampf(float(data.get("uptime", 100.0)), 0.0, 100.0)
	incident = str(data.get("incident", "None"))
	incident_days = maxi(0, int(data.get("incident_days", 0)))
	daily_profit = int(data.get("daily_profit", 0))
	logs = data.get("logs", []).slice(-12).duplicate() if data.get("logs", []) is Array else []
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
	equipment_levels.clear()
	var saved_levels = data.get("equipment_levels",{})
	if valid_layout and saved_levels is Dictionary:
		for id in saved_levels:
			if layout.has(id) and (saved_levels[id] is int or saved_levels[id] is float):
				var level: int=clampi(int(saved_levels[id]),1,EquipmentLevels.MAX_LEVEL)
				if level>1:
					equipment_levels[id]=level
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
	infected.clear()
	isolated.clear()
	if int(data.get("version",1)) >= 4 and valid_layout:
		for state in ["infected","isolated"]:
			var values = data.get(state,[])
			if values is Array:
				for id in values:
					if id is String and is_network_device(id):
						if state == "infected" and layout[id] in ["server","database","cache"] and not id in infected:
							infected.append(id)
						elif state == "isolated" and not id in isolated:
							isolated.append(id)
	cyber_stage = clampi(int(data.get("cyber_stage",0)),0,5) if cyber_active() else 0
	research_level = clampi(int(data.get("research_level",0)),0,3)
	last_response_day = int(data.get("last_response_day",-1))
	response_guard = clampi(int(data.get("response_guard",0)),0,2)
	staff.clear()
	next_staff_id = 1
	var saved_staff = data.get("staff",[])
	if saved_staff is Array:
		for worker in saved_staff:
			if not worker is Dictionary or staff.size()>=MAX_STAFF:
				continue
			var id := int(worker.get("id",0))
			var role := str(worker.get("role","Operations"))
			if id<=0 or not role in ROLES:
				continue
			var duplicate := false
			for existing in staff:
				if existing.id==id:
					duplicate = true
			if duplicate:
				continue
			staff.append({"id":id,"name":str(worker.get("name","Employee")).left(24),"role":role,"skill":clampi(int(worker.get("skill",1)),1,3),"xp":clampi(int(worker.get("xp",0)),0,5),"rank":clampi(int(worker.get("rank",0)),0,2)})
			next_staff_id = maxi(next_staff_id,id+1)
	next_staff_id = maxi(next_staff_id,int(data.get("next_staff_id",1)))
	automation = bool(data.get("automation",false))
	var saved_tech = data.get("tech",{})
	for key in tech:
		tech[key] = clampi(int(saved_tech.get(key,0)),0,3) if saved_tech is Dictionary else 0
	research_job = str(data.get("research_job",""))
	if not tech.has(research_job) or int(tech.get(research_job,3))>=3:
		research_job = ""
	research_progress = clampi(int(data.get("research_progress",0)),0,7) if not research_job.is_empty() else 0
	wear = clampf(float(data.get("wear",0.0)),0.0,100.0)
	last_auto_day = int(data.get("last_auto_day",-1))
	rooms.clear()
	zones.clear()
	var saved_zones = data.get("zones",{})
	if saved_zones is Dictionary:
		for id in saved_zones:
			var parts := str(id).split(",")
			if parts.size()==2 and parts[0].is_valid_int() and parts[1].is_valid_int():
				var cell := parse_cell(str(id))
				if cell_id(cell)==str(id) and saved_zones[id] in ZONES:
					set_zone(cell,str(saved_zones[id]))
	claimed_missions.clear()
	var saved_claims = data.get("claimed_missions",[])
	if saved_claims is Array:
		for value in saved_claims:
			var index := int(value)
			if index>=0 and index<MISSIONS.size() and not index in claimed_missions:
				claimed_missions.append(index)
	tutorial_step = clampi(int(data.get("tutorial_step",0)),0,TUTORIAL.size())
	tutorial_skipped = bool(data.get("tutorial_skipped",false))
	update_tutorial()
	difficulty = str(data.get("difficulty","Standard"))
	if not difficulty in DIFFICULTIES:
		difficulty = "Standard"
	victory = bool(data.get("victory",false))
	stable_days = maxi(0,int(data.get("stable_days",0)))
	var saved_rooms = data.get("rooms",[])
	if saved_rooms is Array:
		for room in saved_rooms:
			if not room is Dictionary or not room.has_all(["x","y","w","h","kind"]):
				continue
			var rect := room_rect(room)
			var kind := str(room.kind)
			# Server rooms may already contain racks in a valid saved game.
			var valid := kind in ZONES and rect.size.x>=2 and rect.size.y>=2 and valid_cell(rect.position) and valid_cell(rect.end-Vector2i.ONE)
			for existing in rooms:
				if room_rect(existing).intersects(rect):
					valid = false
			if kind!="Server":
				for id in layout:
					if rect.has_point(parse_cell(str(id))):
						valid = false
			if valid:
				add_room(rect,kind)
	furniture_choices.clear()
	var saved_furniture=data.get("furniture_choices",{})
	if saved_furniture is Dictionary:
		for id in saved_furniture:
			if not saved_furniture[id] is int and not saved_furniture[id] is float:
				continue
			var parts: PackedStringArray=str(id).split(",")
			if parts.size()!=2 or not parts[0].is_valid_int() or not parts[1].is_valid_int():
				continue
			var cell: Vector2i=Vector2i(int(parts[0]),int(parts[1]))
			var choice: int=int(saved_furniture[id])
			if cell_id(cell)==str(id) and furniture_allowed(cell,choice):
				furniture_choices[id]=choice
	history.clear()
	var saved_history = data.get("history",[])
	if saved_history is Array:
		var previous_day := 0
		for row in saved_history.slice(maxi(0,saved_history.size()-HISTORY_LIMIT)):
			if not row is Dictionary or not row.has_all(["day","revenue","expenses","profit","cash","traffic","uptime"]):
				continue
			var d := int(row.day)
			if d<=previous_day or d>day:
				continue
			previous_day = d
			history.append({"day":d,"revenue":int(row.revenue),"expenses":int(row.expenses),"profit":int(row.profit),"cash":int(row.cash),"traffic":maxf(0.0,float(row.traffic)),"uptime":clampf(float(row.uptime),0.0,100.0)})
	rotations.clear()
	var saved_rotations = data.get("rotations",{})
	if saved_rotations is Dictionary:
		for id in saved_rotations:
			if layout.has(id) and layout[id]!="security" and int(saved_rotations[id])==1:
				rotations[id] = 1
	scenario_id = str(data.get("scenario_id",""))
	campaign_revision = clampi(int(data.get("campaign_revision",1)),1,2)
	campaign_business_streak = clampi(int(data.get("campaign_business_streak",0)),0,day)
	campaign_ai_streak = clampi(int(data.get("campaign_ai_streak",0)),0,day)
	if ScenarioCatalog.find(scenario_id).is_empty():
		scenario_id = ""
	scenario_state = str(data.get("scenario_state","active")) if not scenario_id.is_empty() else "active"
	if not scenario_state in ["active","won","failed"]:
		scenario_state = "active"
	scenario_event_started = bool(data.get("scenario_event_started",false)) if not scenario_id.is_empty() else false
	scenario_event_days_ok = clampi(int(data.get("scenario_event_days_ok",0)),0,day)
	scenario_completed_day = clampi(int(data.get("scenario_completed_day",day if scenario_state=="won" else 0)),0,day) if scenario_state=="won" else 0
	scenario_failure = str(data.get("scenario_failure","")) if scenario_state=="failed" else ""
	enterprise = Enterprise.new()
	enterprise.restore(data.get("enterprise",{}))
	polish=Polish.new()
	polish.restore(data.get("polish",{}))
	business_depth=BusinessDepth.new()
	business_depth.restore(data.get("business_depth",{}))
	decisions=ManagementDecisions.new()
	decisions.restore(data.get("decisions",{}))
	customer_market=CustomerMarket.new()
	customer_market.restore(data.get("customer_market",{}))
	customer_stories=CustomerStories.new()
	customer_stories.restore(data.get("customer_stories",{}))
	company_growth=CompanyGrowth.new()
	company_growth.restore(data.get("company_growth",{}))
	market_economy=MarketEconomy.new()
	market_economy.restore(data.get("market_economy",{}))
	strategy=StrategicGrowth.new()
	strategy.restore(data.get("strategy",{}))
	design=InfrastructureDesign.new()
	design.restore(self,data.get("design",{}))
	if not strategy.allowed(self):
		strategy=StrategicGrowth.new()
	for id in strategy.certifications.keys():
		var found:=false
		for worker in staff:
			if str(worker.id)==str(id):
				found=true
		if not found:
			strategy.certifications.erase(id)
	if not market_economy.allowed(self):
		market_economy=MarketEconomy.new()
	if not customer_market.allowed(self):
		customer_market=CustomerMarket.new()
	if not customer_stories.allowed(self):
		customer_stories=CustomerStories.new()
	if not company_growth.allowed(self):
		company_growth=CompanyGrowth.new()
	campaign_medal=clampi(int(data.get("campaign_medal",0)),0,3) if scenario_state=="won" else 0
	if valid_rng_parts(data.get("rng_seed_parts")) and valid_rng_parts(data.get("rng_state_parts")):
		rng.seed = rng_from_parts(data.rng_seed_parts)
		rng.state = rng_from_parts(data.rng_state_parts)
	elif str(data.get("rng_seed","")).is_valid_int() and str(data.get("rng_state","")).is_valid_int():
		rng.seed = str(data.rng_seed).to_int()
		rng.state = str(data.rng_state).to_int()
	_network_input.clear()
	return true

# Scenario presets are only applied to a fresh company, never to loaded saves.
func start_scenario(id: String) -> bool:
	var item: Dictionary = ScenarioCatalog.find(id)
	if item.is_empty() or day!=1 or not scenario_id.is_empty():
		return false
	scenario_id = id
	campaign_revision = 2
	campaign_business_streak = 0
	campaign_ai_streak = 0
	scenario_state = "active"
	scenario_event_started = false
	scenario_event_days_ok = 0
	scenario_completed_day = 0
	scenario_failure = ""
	var scale: float = 1.5 if difficulty=="Relaxed" else (0.85 if difficulty=="Expert" else 1.0)
	cash = roundi(float(item.cash)*scale)
	grid_size = int(item.grid)
	reputation = float(item.rep)
	contracts = item.clients.duplicate()
	for key in item.devices:
		equipment[key] = int(item.devices[key])
	rebuild_layout()
	migrate_links()
	traffic = demand()
	tutorial_skipped = true
	log_event("Scenario started.")
	return true

func scenario_ready() -> bool:
	var item: Dictionary = ScenarioCatalog.find(scenario_id)
	if item.is_empty() or scenario_id=="endless" or day<campaign_min_day(item) or cash<0:
		return false
	if campaign_revision>=2:
		match scenario_id:
			"c1": return grid_size>=6 and contracts.size()>=2 and network_capacity()>=1000 and staff_skill("Operations")>0 and stable_days>=3
			"c2": return scenario_event_started and incident_days==0 and network_capacity()>=3400 and contracts.size()>=3 and stable_days>=4
			"c3": return scenario_event_started and incident_days==0 and equipment.generator>=1 and equipment.ups>=1 and scenario_event_days_ok>=2 and stable_days>=3
			"c4": return scenario_event_started and incident_days==0 and infected.is_empty() and isolated.is_empty() and equipment.backup>=1 and uptime>=95 and staff_skill("Security")>0 and has_room_kind("SOC")
			"c5": return int(tech.compute)>=1 and int(tech.cooling)>=1 and network_capacity()>=2400 and int(online_counts().gpu)>=1 and equipment.liquid>=1 and has_room_kind("Office") and staff_skill("Research")>0 and campaign_ai_streak>=5
			"c6": return victory_ready() and staff.size()>=3 and has_room_kind("SOC") and equipped_regions()>=2 and campaign_business_streak>=7
	match scenario_id:
		"c1": return grid_size>=6 and contracts.size()>=2 and network_capacity()>=1000 and uptime>=95
		"c2": return scenario_event_started and incident_days==0 and network_capacity()>=1800 and contracts.size()>=3 and stable_days>=2
		"c3","power": return scenario_event_started and incident_days==0 and equipment.generator>=1 and equipment.ups>=1 and scenario_event_days_ok>=2
		"c4","ransom": return scenario_event_started and incident_days==0 and infected.is_empty() and isolated.is_empty() and equipment.backup>=1 and uptime>=95
		"c5": return int(tech.compute)>=1 and int(tech.cooling)>=1 and network_capacity()>=2400
		"c6": return victory_ready()
		"budget": return contracts.size()>=2 and network_capacity()>=1000 and uptime>=95
		"sla": return contracts.size()>=3 and stable_days>=5
		"ddos": return scenario_event_started and incident_days==0 and int(online_counts().ddos)>=1 and scenario_event_days_ok>=2
	return false

func update_scenario() -> void:
	if scenario_state!="active" or scenario_id.is_empty() or scenario_id=="endless":
		return
	var item: Dictionary = ScenarioCatalog.find(scenario_id)
	if item.is_empty():
		return
	if scenario_ready() and day<=int(item.days):
		scenario_state = "won"
		scenario_completed_day = day
		campaign_medal = BusinessDepth.campaign_medal(day,int(item.days),uptime,daily_profit)
		cash += int(item.reward)
		log_event("Scenario complete!")
	elif cash<0 or day>=int(item.days) or incident_goal_impossible():
		scenario_state = "failed"
		scenario_failure = "Company insolvent" if cash<0 else ("Incident target missed" if incident_goal_impossible() else "Deadline reached")
		log_event("Scenario failed.")

func incident_goal_impossible() -> bool:
	return scenario_id in ["c3","power","ddos"] and scenario_event_started and scenario_event_days_ok+incident_days<2


func scenario_progress(locale: String = "en") -> String:
	var language = preload("res://src/localization.gd")
	if campaign_revision>=2:
		match scenario_id:
			"c1": return language.phrase("%d clients · Ops skill %d · Stable %d/3",locale) % [contracts.size(),staff_skill("Operations"),stable_days]
			"c2": return language.phrase("%d/3400 RPS · Stable %d/4",locale) % [roundi(network_capacity()),stable_days]
			"c3": return language.phrase("Outage %d/2 · Stable %d/3",locale) % [scenario_event_days_ok,stable_days]
			"c4": return language.phrase("Infected %d · Security %d · SOC %d/1",locale) % [infected.size(),staff_skill("Security"),1 if has_room_kind("SOC") else 0]
			"c5": return language.phrase("Compute L%d · Cooling L%d · GPU %d · AI days %d/5",locale) % [int(tech.compute),int(tech.cooling),int(online_counts().gpu),campaign_ai_streak]
			"c6": return language.phrase("Equipped regions %d/2 · Staff %d/3 · Cloud days %d/7",locale) % [equipped_regions(),staff.size(),campaign_business_streak]
	match scenario_id:
		"c1","budget": return language.phrase("%d/2 · %d RPS · %.1f%%",locale) % [contracts.size(),roundi(network_capacity()),uptime]
		"c2","sla","c6": return language.phrase("%d clients · %d RPS · %d stable days",locale) % [contracts.size(),roundi(network_capacity()),stable_days]
		"c3","power","ddos": return language.phrase("%d/2 successful incident days",locale) % scenario_event_days_ok
		"c4","ransom": return language.phrase("%d infected · %d isolated · %.1f%%",locale) % [infected.size(),isolated.size(),uptime]
		"c5": return language.phrase("Compute L%d · Cooling L%d · %d RPS",locale) % [int(tech.compute),int(tech.cooling),roundi(network_capacity())]
	return ""

func buy_region(region: String) -> bool:
	if not enterprise.can_expand(region) or cash<enterprise.site_cost(region):
		return false
	cash -= enterprise.site_cost(region)
	enterprise.expand_site(region)
	log_event("Regional capacity expanded: "+region)
	return true

func staff_salary(worker: Dictionary) -> int:
	return 70+int(worker.skill)*25+int(worker.get("rank",0))*55

func can_promote(worker: Dictionary) -> bool:
	return int(worker.skill)>=2+int(worker.get("rank",0)) and int(worker.get("rank",0))<2 and cash>=800+int(worker.get("rank",0))*600

func promote_staff(id: int) -> bool:
	for worker in staff:
		if int(worker.id)==id and can_promote(worker):
			cash -= 800+int(worker.get("rank",0))*600
			worker.rank = int(worker.get("rank",0))+1
			log_event("Employee promoted: "+str(worker.name))
			return true
	return false

func build_region_module(region: String, cell: int, key: String) -> bool:
	if not enterprise.can_place(region,cell,key) or cash<int(Enterprise.MODULES[key].cost):
		return false
	if not enterprise.place(region,cell,key):
		return false
	cash -= int(Enterprise.MODULES[key].cost)
	return true

func sell_region_module(region: String, cell: int) -> bool:
	var key: String = enterprise.remove(region,cell)
	if key.is_empty():
		return false
	cash += floori(float(Enterprise.MODULES[key].cost)*0.6)
	return true

# JSON numbers are doubles; two unsigned 32-bit words are exactly representable.
static func rng_parts(value: int) -> Array:
	return [(value>>32)&0xffffffff,value&0xffffffff]

static func valid_rng_parts(value) -> bool:
	return value is Array and value.size()==2 and float(value[0])>=0 and float(value[0])<=4294967295.0 and float(value[1])>=0 and float(value[1])<=4294967295.0

static func rng_from_parts(value: Array) -> int:
	return (int(value[0])<<32)|int(value[1])

func campaign_min_day(item: Dictionary) -> int:
	if campaign_revision==1:
		return int({"c1":3,"c2":5,"c3":6,"c4":7,"c5":5,"c6":6}.get(scenario_id,item.min_day))
	return int(item.min_day)

func campaign_goal(item: Dictionary) -> String:
	if campaign_revision==1:
		return str({"c1":"Expand to 6×6, sign 2 clients, reach 1000 RPS and 95% uptime.","c2":"Reach 1800 RPS, 3 clients and 2 profitable stable days.","c3":"Install a generator and UPS; keep uptime at 90% for 2 outage days.","c4":"Recover all infected and isolated devices, keep a backup and reach 95% uptime.","c5":"Research compute and cooling to level 1 and reach 2400 RPS.","c6":"Reach 4 clients, 3200 RPS, 80 reputation and 5 profitable stable days."}.get(scenario_id,item.goal))
	return str(item.goal)

func has_room_kind(kind: String) -> bool:
	for room in rooms:
		if str(room.kind)==kind:
			return true
	return false

func equipped_regions() -> int:
	var total: int = 0
	for region in enterprise.sites:
		var layout_at_site: Dictionary = enterprise.site_layouts.get(region,{})
		if "server" in layout_at_site.values():
			total+=1
	return total

func update_campaign_business() -> void:
	if scenario_state!="active":
		return
	var cloud_ok: bool = enterprise.last_revenue>enterprise.last_cost and enterprise.last_sla>=95.0 and enterprise.last_served>0
	campaign_business_streak = campaign_business_streak+1 if cloud_ok else 0
	var training: Dictionary = enterprise.service_results.get("training",{})
	var ai_ok: bool = cloud_ok and float(training.get("sla",0.0))>=95.0 and int(training.get("served",0))>0 and int(training.get("revenue",0))>0 and int(online_counts().gpu)>0
	campaign_ai_streak = campaign_ai_streak+1 if ai_ok else 0
