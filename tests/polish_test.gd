extends SceneTree
const World = preload("res://src/world_experience.gd")
const Simulation = preload("res://src/simulation.gd")
func check(ok: bool, message: String) -> bool:
	if not ok:
		push_error("RC19 FAIL: "+message)
		quit(1)
	return ok
func _initialize() -> void:
	var model = Simulation.new()
	model.cash=50000
	for key in ["server","database","network","cooler","generator"]:
		var cell: Vector2i=model.first_free()
		if not check(model.buy_at(key,cell),"build "+key):
			return
		if model.is_network_device(model.cell_id(cell)):
			if not check(model.connect_at(Vector2i(2,0),cell),"connect "+key):
				return
	model.day=7
	model.polish.tick(model)
	if not check(model.polish.index==0 and model.polish.accept(model) and not model.polish.accept(model),"offer once"):
		return
	var loaded = Simulation.new()
	if not check(loaded.restore(model.snapshot()) and loaded.polish.active and loaded.polish.remaining==3,"offer persistence"):
		return
	var initial: int=loaded.cash
	for i in range(3):
		loaded.day+=1
		loaded.polish.tick(loaded)
	if not check(loaded.cash==initial+1400 and loaded.polish.completed==1 and not loaded.polish.active,"one-time successful bonus"):
		return
	loaded.polish.tick(loaded)
	if not check(loaded.cash==initial+1400,"no duplicate bonus"):
		return
	var weak = Simulation.new()
	weak.day=7
	weak.polish.tick(weak)
	weak.polish.accept(weak)
	var balance: int=weak.cash
	weak.polish.tick(weak)
	if not check(weak.cash==balance and weak.polish.last_result=="Opportunity missed","insufficient capacity fails without fine"):
		return
	var campaign = Simulation.new()
	campaign.start_scenario("c6")
	campaign.day=7
	campaign.polish.tick(campaign)
	if not check(campaign.polish.index==-1,"campaign unaffected"):
		return
	var ai = Simulation.new()
	ai.start_scenario("c5")
	ai.day=12
	ai.tech.compute=1
	ai.tech.cooling=1
	if not check(not ai.scenario_ready(),"AI cannot win without online GPU and paid workloads"):
		return
	var cloud = Simulation.new()
	cloud.start_scenario("c6")
	cloud.day=20
	cloud.contracts=[0,1,2,3]
	cloud.stable_days=7
	if not check(cloud.victory_ready() and not cloud.scenario_ready(),"global campaign needs actual regional investment"):
		return
	var legacy: Dictionary=cloud.snapshot()
	legacy.erase("campaign_revision")
	var legacy_copy=Simulation.new()
	if not check(legacy_copy.restore(legacy) and legacy_copy.campaign_revision==1 and legacy_copy.scenario_ready(),"old active campaign keeps original goals"):
		return
	var growth = Simulation.new()
	growth.cash=100000
	while growth.grid_size<10:
		growth.expand()
	for i in range(4):
		growth.hire_staff()
	growth.construct_room(Vector2i(6,6),Vector2i(7,7),"Office")
	growth.construct_room(Vector2i(8,8),Vector2i(9,9),"SOC")
	var old_cash: int=growth.cash
	growth.polish.tick(growth)
	if not check(growth.cash==old_cash+6000 and "campus" in growth.polish.growth_claimed,"earned campus reward"):
		return
	var restored_growth=Simulation.new()
	if not check(restored_growth.restore(growth.snapshot()),"growth save"):
		return
	restored_growth.polish.tick(restored_growth)
	if not check(restored_growth.cash==old_cash+6000,"no duplicated growth reward"):
		return
	print("RC19 opportunity and campaign depth regression checks passed.")
	var profiles: Dictionary = {}
	for id in ["c1","c2","c3","c4","c5","c6"]:
		var profile: Array = World.profile(id)
		profiles[profile[1]] = true
	if not check(profiles.size()==6 and World.profile_id("power")=="c3" and World.profile_id("")=="sandbox","unique campaign visual profiles and fallback"):
		return
	if not check(World.campus_tier(6)==0 and World.campus_tier(7)==1 and World.campus_tier(10)==2,"campus growth boundaries"):
		return
	if not check(World.equipment_state("gpu",false,1.0,1.0,0.5,"None")==0 and World.equipment_state("gpu",true,1.0,1.0,0.5,"None")==1 and World.equipment_state("gpu",true,1.0,0.8,1.1,"None")==2 and World.equipment_state("generator",true,0.8,1.0,0.5,"Power outage")==3,"live device animation state"):
		return
	print("RC22 visual profile and equipment presentation checks passed.")
	quit(0)
