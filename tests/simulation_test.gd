extends SceneTree
const Simulation = preload("res://src/simulation.gd")
const CozyAudio = preload("res://src/cozy_audio.gd")
const SaveService = preload("res://src/save_service.gd")
const L10N = preload("res://src/localization.gd")

func _initialize() -> void:
	var catalog = preload("res://src/scenario_catalog.gd")
	for item in catalog.SCENARIOS:
		var scenario = Simulation.new()
		if not check(scenario.start_scenario(str(item.id)) and scenario.scenario_id==item.id and scenario.cash==int(item.cash),"Scenario preset: "+str(item.id)):
			return
		var loaded = Simulation.new()
		if not check(loaded.restore(scenario.snapshot()) and loaded.scenario_id==item.id and loaded.scenario_state=="active","Scenario save: "+str(item.id)):
			return
	var outage = Simulation.new()
	outage.start_scenario("power")
	outage.tick()
	if not check(outage.scenario_event_started and outage.incident=="Power outage","Scripted blackout starts on day 2"):
		return
	var outage_copy = Simulation.new()
	if not check(outage_copy.restore(outage.snapshot()) and outage_copy.scenario_event_started and outage_copy.incident_days==outage.incident_days,"Scenario incident persists across save"):
		return
	var campaign = Simulation.new()
	campaign.start_scenario("c1")
	campaign.day = 7
	campaign.stable_days = 3
	campaign.hire_staff()
	campaign.grid_size = 6
	campaign.contracts = [0,1]
	campaign.equipment.server = 2
	campaign.equipment.database = 2
	campaign.equipment.network = 2
	campaign.rebuild_layout()
	campaign.migrate_links()
	var before_campaign_reward: int = campaign.cash
	campaign.update_scenario()
	campaign.update_scenario()
	if not check(campaign.scenario_state=="won" and campaign.cash==before_campaign_reward+1800,"Scenario reward awarded once"):
		return
	var expired = Simulation.new()
	expired.start_scenario("budget")
	expired.day = 18
	expired.update_scenario()
	var expired_day: int = expired.day
	expired.tick()
	if not check(expired.scenario_state=="failed" and expired.day==expired_day,"Scenario deadline freezes failed run"):
		return
	var old_save = Simulation.new().snapshot()
	old_save["version"] = 9
	for key in ["scenario_id","scenario_state","scenario_event_started","scenario_event_days_ok"]:
		old_save.erase(key)
	var legacy_scenario = Simulation.new()
	if not check(legacy_scenario.restore(old_save) and legacy_scenario.scenario_id=="","Legacy save remains sandbox"):
		return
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
	var growth = Simulation.new()
	growth.cash = 100000
	growth.tick()
	growth.update_tutorial()
	if not check(growth.tutorial_step==1,"Tutorial advances after first day"):
		return
	if not check(growth.buy_at("server",Vector2i(3,0)),"Tutorial building"):
		return
	growth.update_tutorial()
	if not check(growth.tutorial_step==2,"Tutorial requires actual cable"):
		return
	growth.connect_at(Vector2i(2,0),Vector2i(3,0))
	growth.sign_contract(1)
	growth.hire_staff()
	growth.update_tutorial()
	if not check(growth.tutorial_step==5,"Tutorial checks game state"):
		return
	growth.expand()
	growth.update_tutorial()
	var before_reward: int = growth.cash
	if not check(growth.tutorial_step==6 and growth.claim_mission(0) and growth.cash==before_reward+1800 and not growth.claim_mission(0),"Mission reward cannot be claimed twice"):
		return
	growth.assign_staff(1,"Research")
	for x in range(3):
		growth.set_zone(Vector2i(x,4),"Office")
	if not check(growth.zone_bonus("Research")==1 and not growth.set_zone(Vector2i(-1,0),"SOC") and not growth.set_zone(Vector2i(0,0),"Unknown"),"Valid room zones grant staff bonus"):
		return
	growth.buy_at("cache",Vector2i(0,4))
	if not check(growth.zone_bonus("Research")==0,"Occupied tile does not grant zone bonus"):
		return
	while growth.grid_size<12:
		if not check(growth.expand(),"Expanded campus"):
			return
	if not check(not growth.expand() and growth.grid_size==12,"Expansion cap"):
		return
	var growth_copy = Simulation.new()
	if not check(growth_copy.restore(growth.snapshot()) and growth_copy.zones==growth.zones and growth_copy.claimed_missions==growth.claimed_missions and growth_copy.tutorial_step==6 and growth_copy.grid_size==12,"Growth save round trip"):
		return
	var old5: Dictionary = crew.snapshot()
	old5["version"] = 5
	for key in ["zones","claimed_missions","tutorial_step","tutorial_skipped"]:
		old5.erase(key)
	if not check(growth_copy.restore(old5) and growth_copy.zones.is_empty() and growth_copy.claimed_missions.is_empty() and growth_copy.staff==crew.staff,"v5 migration"):
		return
	var test_path := "user://v09_save_test.json"
	for suffix in ["",".tmp",".bak"]:
		if FileAccess.file_exists(test_path+suffix):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path+suffix))
	if not check(SaveService.write_save(test_path,{"cash":100}) and SaveService.write_save(test_path,{"cash":200}),"Safe save rotation"):
		return
	var backups := SaveService.candidates(test_path)
	if not check(backups.size()==2 and backups[0].cash==200 and backups[1].cash==100,"Latest and previous saves"):
		return
	var corrupt := FileAccess.open(test_path,FileAccess.WRITE)
	corrupt.store_string("invalid")
	corrupt.close()
	var recovered := SaveService.candidates(test_path)
	if not check(recovered.size()==1 and recovered[0].cash==100,"Corrupt primary falls back to backup"):
		return
	for suffix in ["",".tmp",".bak"]:
		if FileAccess.file_exists(test_path+suffix):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path+suffix))
	for language in L10N.LANGS:
		if not check(not L10N.phrase("START",language).is_empty(),"Locale catalog"):
			return
	if not check(L10N.phrase("START","ko")=="시작" and L10N.phrase("START","ja")=="開始" and L10N.phrase("START","zh_CN")=="开始","Translated locale selection"):
		return
	var relaxed = Simulation.new()
	var standard = Simulation.new()
	var expert = Simulation.new()
	relaxed.configure_difficulty("Relaxed")
	expert.configure_difficulty("Expert")
	if not check(relaxed.cash==18000 and standard.cash==12000 and expert.cash==9000 and relaxed.incident_probability()<standard.incident_probability() and expert.incident_probability()>standard.incident_probability(),"Difficulty presets"):
		return
	relaxed.grid_size = 9
	relaxed.contracts = [0,1,2,3]
	relaxed.reputation = 85
	relaxed.cash = 100000
	for x in range(4):
		relaxed.buy_at("server",Vector2i(x,2))
		relaxed.connect_at(Vector2i(2,0),Vector2i(x,2))
	for x in range(4):
		relaxed.buy_at("database",Vector2i(x,3))
		relaxed.connect_at(Vector2i(2,0),Vector2i(x,3))
	for x in range(3):
		relaxed.buy_at("network",Vector2i(x,4))
		relaxed.connect_at(Vector2i(2,0),Vector2i(x,4))
	relaxed.uptime = 99.5
	relaxed.daily_profit = 200
	for i in range(5):
		relaxed.update_victory()
	if not check(relaxed.victory and relaxed.stable_days==5,"Final growth milestone"):
		return
	var rc_copy = Simulation.new()
	if not check(rc_copy.restore(relaxed.snapshot()) and rc_copy.difficulty=="Relaxed" and rc_copy.victory and rc_copy.stable_days==5,"RC save round trip"):
		return
	var old6: Dictionary = growth.snapshot()
	old6["version"] = 6
	for key in ["difficulty","victory","stable_days"]:
		old6.erase(key)
	if not check(rc_copy.restore(old6) and rc_copy.difficulty=="Standard" and not rc_copy.victory and rc_copy.zones==growth.zones,"v6 migration"):
		return
	var paths: Dictionary = {}
	for slot in range(3):
		for auto in [false,true]:
			paths[SaveService.slot_path(slot,auto)] = true
	if not check(paths.size()==6 and SaveService.slot_path(0,false)=="user://server_panic_v1.json","Six independent save paths"):
		return
	if not check(L10N.log_line("D002  Signed: Online retailer.","ko")=="D002  계약 체결: 온라인 쇼핑몰." and L10N.log_line("D003  Mission reward: $1800.","ja")=="D003  ミッション報酬：$1800。","Dynamic journal localization"):
		return
	var studio = Simulation.new()
	studio.cash = 100000
	studio.expand()
	var cash_before_room: int = studio.cash
	if not check(studio.construct_room(Vector2i(3,3),Vector2i(4,4),"Office") and studio.cash==cash_before_room-610 and studio.rooms.size()==1,"Paid rectangular construction"):
		return
	if not check(not studio.construct_room(Vector2i(4,4),Vector2i(5,5),"Break") and not studio.construct_room(Vector2i(0,0),Vector2i(1,1),"SOC") and not studio.construct_room(Vector2i(5,5),Vector2i(5,5),"Break"),"Reject overlap occupied and undersized rooms"):
		return
	if not check(not studio.buy_at("server",Vector2i(3,3)) and not studio.move_at(Vector2i(0,0),Vector2i(3,3)) and not studio.set_zone(Vector2i(3,3),"Server"),"Room occupancy and zoning rules"):
		return
	studio.hire_staff()
	studio.assign_staff(1,"Research")
	if not check(studio.zone_bonus("Research")==1,"Built room grants existing role bonus"):
		return
	studio.rng.seed = 42
	studio.tick()
	if not check(studio.history.size()==1 and studio.history[0].profit==studio.daily_profit and studio.history[0].revenue-studio.history[0].expenses==studio.daily_profit and studio.history[0].cash==studio.cash,"Historical income and expenses reconcile"):
		return
	var studio_copy = Simulation.new()
	if not check(studio_copy.restore(studio.snapshot()) and studio_copy.rooms==studio.rooms and studio_copy.history==studio.history,"Room and history persistence"):
		return
	if not check(studio_copy.demolish_room(Vector2i(3,3)) and studio_copy.rooms.is_empty() and studio_copy.zone_at(Vector2i(4,4))=="Server" and studio_copy.buy_at("server",Vector2i(3,3)),"Demolition releases floor without removing equipment"):
		return
	for i in range(100):
		studio.day += 1
		studio.record_history(100,50)
	if not check(studio.history.size()==90 and studio.history[-1].day==studio.day,"History retention"):
		return
	var old7: Dictionary = relaxed.snapshot()
	old7["version"] = 7
	old7.erase("rooms")
	old7.erase("history")
	if not check(studio_copy.restore(old7) and studio_copy.rooms.is_empty() and studio_copy.history.is_empty() and studio_copy.victory,"v7 migration preserves victory"):
		return
	var immersion = Simulation.new()
	immersion.cash = 100000
	immersion.expand()
	var original_links: Array = immersion.links.duplicate(true)
	if not check(immersion.rotate_at(Vector2i(0,0)) and immersion.rotation_at(Vector2i(0,0))==1 and immersion.links==original_links and not immersion.rotate_at(Vector2i(5,5)),"Rotation preserves topology"):
		return
	if not check(immersion.move_at(Vector2i(0,0),Vector2i(0,2)) and immersion.rotation_at(Vector2i(0,2))==1 and immersion.rotation_at(Vector2i(0,0))==0,"Orientation follows equipment relocation"):
		return
	if not check(immersion.construct_room(Vector2i(2,3),Vector2i(3,4),"Office"),"Navigation test room"):
		return
	var door: Vector2i = immersion.door_cell(immersion.rooms[0])
	if not check(door==Vector2i(3,4) and immersion.can_walk(Vector2i(4,4),door) and not immersion.can_walk(Vector2i(4,3),Vector2i(3,3)) and not immersion.walkable(Vector2i(2,3)),"Door-only crossing and furniture obstacle"):
		return
	var route: Array = immersion.walking_path(Vector2i(5,5),Vector2i(3,3))
	if not check(not route.is_empty() and door in route and route[0]==Vector2i(5,5) and route[-1]==Vector2i(3,3),"Path through actual doorway"):
		return
	for i in range(1,route.size()):
		if not check(immersion.can_walk(route[i-1],route[i]),"Every path step is valid"):
			return
	if not check(immersion.walking_path(Vector2i(5,5),Vector2i(0,2)).is_empty(),"Occupied device cannot be a destination"):
		return
	var immersion_copy = Simulation.new()
	if not check(immersion_copy.restore(immersion.snapshot()) and immersion_copy.rotations==immersion.rotations and immersion_copy.rooms==immersion.rooms,"RC3 save restoration"):
		return
	var old8: Dictionary = immersion.snapshot()
	old8["version"] = 8
	old8.erase("rotations")
	if not check(immersion_copy.restore(old8) and immersion_copy.rotations.is_empty(),"Legacy rotation defaults"):
		return
	var city = Simulation.new()
	city.cash = 100000
	city.expand()
	city.rotate_at(Vector2i(0,0))
	var old_cash: int = city.cash
	var old_server_count: int = city.equipment.server
	var old_links: int = city.links.size()
	city.infected.append("0,0")
	if not check(not city.sell_at(Vector2i(0,0)) and city.cash==old_cash,"Infected equipment cannot be sold"):
		return
	city.infected.clear()
	city.isolated.append("0,0")
	if not check(city.sale_value(Vector2i(0,0))==900 and city.sell_at(Vector2i(0,0)) and city.cash==old_cash+900 and city.equipment.server==old_server_count-1 and city.links.size()<old_links and city.rotation_at(Vector2i(0,0))==0 and not "0,0" in city.isolated,"Resale accounting and cleanup"):
		return
	if not check(not city.sell_at(Vector2i(0,0)) and city.cash==old_cash+900,"Cannot sell equipment twice"):
		return
	var city_copy = Simulation.new()
	if not check(city_copy.restore(city.snapshot()) and city_copy.layout==city.layout and city_copy.equipment==city.equipment and city_copy.cash==city.cash and city_copy.links==city.links,"Resale persists in legacy schema"):
		return
	city.buy_at("server",Vector2i(0,0))
	city.construct_room(Vector2i(2,3),Vector2i(3,4),"Office")
	for i in range(8):
		city.hire_staff()
	city.assign_staff(2,"Research")
	var navigator = preload("res://src/staff_navigation.gd").new()
	navigator.sync(city)
	if not check(navigator.agents.size()==8 and navigator.reservations_valid(city),"Unique worker spawns"):
		return
	var moved := false
	for i in range(180):
		navigator.advance(city,0.2)
		if not check(navigator.reservations_valid(city),"No shared reserved tiles or crossing edges"):
			return
		for agent in navigator.agents:
			moved = moved or agent.cell!=agent.home
	if not check(moved,"At least one worker reached a different tile"):
		return
	var pixel_map_script = preload("res://src/construction_map.gd")
	var pixel_map = pixel_map_script.new()
	pixel_map.model = city_copy
	pixel_map.size = Vector2(900,500)
	var projection_ok := true
	for z in [0.65,1.0,1.5,2.5]:
		pixel_map.zoom = z
		pixel_map.pan = Vector2(23,-13)
		var dims: Vector2 = pixel_map.tile_size()
		projection_ok = projection_ok and is_equal_approx(dims.x,dims.y*2.0)
		for x in range(city_copy.grid_size):
			for y in range(city_copy.grid_size):
				var pixel_cell := Vector2i(x,y)
				projection_ok = projection_ok and pixel_map.cell_at(pixel_map.project_cell(x+0.5,y+0.5))==pixel_cell
	pixel_map.zoom = 1.0
	pixel_map.pan = Vector2.ZERO
	var frame_tile: Vector2 = pixel_map.tile_size()
	var lower_corner: Vector2 = pixel_map.project_cell(city_copy.grid_size+0.27,city_copy.grid_size+0.27)+Vector2(0,frame_tile.y*0.92)
	var upper_corner: Vector2 = pixel_map.project_cell(0,0)-Vector2(0,frame_tile.x*1.55)
	var frame_ok: bool = upper_corner.y>=0.0 and lower_corner.y<=pixel_map.size.y
	var anchor: Vector2 = pixel_map.project_cell(1.5,2.5)
	pixel_map.zoom_at(1.5,anchor)
	var anchored: bool = pixel_map.project_cell(1.5,2.5).distance_to(anchor)<=1.5
	pixel_map.zoom_at(1.0/1.5,anchor)
	anchored = anchored and pixel_map.project_cell(1.5,2.5).distance_to(anchor)<=1.5
	var architecture_model = Simulation.new()
	architecture_model.cash = 100000
	var architecture_fit := true
	for grid in range(5,13):
		while architecture_model.grid_size<grid:
			architecture_model.expand()
		pixel_map.model = architecture_model
		for viewport in [Vector2(900,500),Vector2(700,350),Vector2(1200,600)]:
			pixel_map.size = viewport
			pixel_map.reset_camera()
			var arch_tile: Vector2 = pixel_map.tile_size()
			var top: Vector2 = pixel_map.project_cell(0,0)-Vector2(0,arch_tile.x*1.55)
			var bottom: Vector2 = pixel_map.project_cell(grid+0.27,grid+0.27)+Vector2(0,arch_tile.y*0.92)
			architecture_fit = architecture_fit and top.y>=0.0 and bottom.y<=viewport.y
			architecture_fit = architecture_fit and pixel_map.cell_at(pixel_map.project_cell(2.5,2.5))==Vector2i(2,2)
	var before_overlay: Dictionary = architecture_model.snapshot()
	pixel_map.queue_zoom(1.12,Vector2(200,200))
	var zoom_queued: bool = is_equal_approx(pixel_map.zoom_goal,1.12) and is_equal_approx(pixel_map.zoom,1.0)
	pixel_map.reset_camera()
	if not check(zoom_queued and pixel_map.zoom_goal<0.0 and architecture_model.snapshot()==before_overlay,"RC12 queued zoom and reset do not mutate simulation"):
		pixel_map.free()
		return
	pixel_map.overhead_visible = false
	var hidden: bool = not pixel_map.tray_view_active()
	pixel_map.overhead_visible = true
	var shown: bool = pixel_map.tray_view_active()
	pixel_map.wiring = true
	var edit_hidden: bool = not pixel_map.tray_view_active()
	pixel_map.wiring = false
	var overlay_safe: bool = architecture_model.snapshot()==before_overlay and hidden and shown and edit_hidden
	pixel_map.free()
	if not check(architecture_fit,"Tall architectural walls and base fit three viewports at grid sizes 5 to 12"):
		return
	if not check(overlay_safe,"Overhead tray toggle does not mutate saved simulation"):
		return
	if not check(anchored,"Cursor anchored camera zoom preserves world location"):
		return
	if not check(frame_ok,"Diorama cutaway base and rear wall fit the default viewport"):
		return
	if not check(projection_ok,"Pixel 2:1 projection preserves cell picking at all zoom levels"):
		return
	var art_ok := true
	for key in Simulation.EQUIPMENT:
		var texture: AtlasTexture = pixel_map_script.equipment_art(key)
		var illustrated: bool = key in ["server","database","firewall","network","cooler","ups","generator","backup"]
		art_ok = art_ok and texture.atlas.get_size()==Vector2(1280,1024) and texture.region.size==Vector2(256,256) and Rect2(Vector2.ZERO,texture.atlas.get_size()).encloses(texture.region)
	if not check(art_ok and preload("res://assets/art/rc10_workers.svg").get_size()==Vector2(384,1152) and preload("res://assets/art/rc10_furniture.svg").get_size()==Vector2(768,512) and preload("res://assets/art/rc8_tools.svg").get_size()==Vector2(384,32) and preload("res://assets/art/premium_tiles.svg").get_size()==Vector2(512,64) and preload("res://assets/art/diorama_stage.svg").get_size()==Vector2(1024,1024) and preload("res://assets/art/rc10_workers_back.svg").get_size()==Vector2(384,1152) and preload("res://assets/art/diorama_details.svg").get_size()==Vector2(192,128) and preload("res://assets/art/premium_architecture.svg").get_size()==Vector2(512,96) and preload("res://assets/art/premium_glow.svg").get_size()==Vector2(128,128),"RC43 live equipment mapping and retained legacy art bounds"):
		return
	var premium_art = preload("res://src/rc12_art.gd")
	var premium_ok: bool = premium_art.EQUIPMENT.size()==9 and premium_art.STAFF_ATLAS.get_size()==Vector2(768,768) and preload("res://assets/art/rc12_tools.svg").get_size()==Vector2(384,32)
	for role in range(3):
		for back in [false,true]:
			for frame in range(6):
				premium_ok = premium_ok and Rect2(0,0,768,768).encloses(premium_art.worker_region(role,back,frame))
	for world_index in range(16):
		var world_sprite: AtlasTexture = premium_art.world_sprite(world_index)
		premium_ok = premium_ok and world_sprite!=null and world_sprite.region.size==Vector2(128,128) and Rect2(Vector2.ZERO,world_sprite.atlas.get_size()).encloses(world_sprite.region)
	if not check(premium_ok,"RC12 world atlas, nine devices, 36 directional worker frames and icon atlas"):
		return
	var world_art = preload("res://src/rc13_art.gd")
	var world_ok: bool = world_art.WORLD.get_size()==Vector2(512,512) and world_art.STAFF.get_size()==Vector2(768,768) and world_art.FLOORS.get_size()==Vector2(512,64) and world_art.WALL.get_size()==Vector2(128,128) and world_art.UI.get_size()==Vector2(64,64) and world_art.GLOW.get_size()==Vector2(128,128)
	for i in range(16):
		world_ok = world_ok and Rect2(0,0,512,512).encloses(world_art.world_region(i))
	for i in range(4):
		world_ok = world_ok and Rect2(0,0,512,64).encloses(world_art.floor_region(i))
	for role in range(3):
		for back in [false,true]:
			for frame in range(6):
				world_ok = world_ok and Rect2(0,0,768,768).encloses(world_art.worker_region(role,back,frame))
	for index in range(6):
		for variant in range(2):
			world_ok = world_ok and world_art.furniture_index(index,variant) in range(4,12)
	world_ok = world_ok and world_art.furniture_index(-1,0)==-1 and world_art.cat_frame(0.0)==12 and world_art.cat_frame(14.0)==14 and world_art.cat_frame(18.0)==15 and world_art.cat_frame(22.0)==12
	world_ok = world_ok and world_art.floor_index("Server")==0 and world_art.floor_index("SOC")==1 and world_art.floor_index("Office")==3 and world_art.floor_index("Break")==2
	if not check(world_ok,"RC13 raster atlas bounds, furniture variants, floor mapping and mascot poses"):
		return
	var sound = CozyAudio.new()
	var hum: AudioStreamWAV = sound.make_ambience()
	if not check(hum.data.size()==176400 and hum.loop_end==88200 and hum.loop_mode==AudioStreamWAV.LOOP_FORWARD,"Ambient audio loop format"):
		sound.free()
		return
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
