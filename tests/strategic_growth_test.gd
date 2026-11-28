extends SceneTree
const Simulation=preload("res://src/simulation.gd")
const Routes=preload("res://src/playthrough_routes.gd")
func check(ok: bool,message: String) -> bool:
	if not ok:
		push_error("RC37 FAIL: "+message)
		quit(1)
	return ok
func _initialize() -> void:
	# Identical equipment, different positions. Fixture isolates layout effects.
	var layout=Simulation.new()
	layout.strategy.activate(layout)
	layout.layout={"0,0":"server","1,0":"database","2,0":"gpu","1,1":"server","4,4":"cooler"}
	var clustered: Dictionary=layout.strategy.metrics(layout)
	layout.layout={"0,0":"server","4,0":"database","0,4":"gpu","4,4":"server","0,3":"cooler"}
	var dispersed: Dictionary=layout.strategy.metrics(layout)
	if not check(clustered.hotspots>0 and float(clustered.heat)>float(dispersed.heat) and dispersed.cooled==1 and float(clustered.power)>float(dispersed.power),"layout changes heat and power"):
		return
	var company=Simulation.new()
	company.configure_difficulty("Relaxed")
	company.cash=50000
	company.rng.seed=42
	company.strategy.activate(company)
	if not check(Routes.build_to(company,{"server":3,"database":3,"network":3,"cooler":3,"generator":3}),"provision company"):
		return
	var initial_power: float=company.power_draw()
	var initial_compute: float=company.network_capacity()
	if not check(company.strategy.choose_profile(company,1) and is_equal_approx(company.power_draw(),initial_power*0.88) and is_equal_approx(company.network_capacity(),initial_compute*0.92) and not company.strategy.choose_profile(company,3),"specialization benefit, tradeoff and cooldown"):
		return
	if not check(company.hire_staff() and company.strategy.train(company,int(company.staff[0].id)),"employee training"):
		return
	for i in range(3):
		company.tick()
	if not check(company.strategy.certification(company.staff[0])==1 and company.strategy.pending,"training completion and story trigger"):
		return
	var clone=Simulation.new()
	if not check(clone.restore(JSON.parse_string(JSON.stringify(company.snapshot(),"",false,true))) and clone.strategy.pending and clone.strategy.profile==1 and clone.strategy.certification(clone.staff[0])==1,"strategy save roundtrip"):
		return
	var free=Simulation.new()
	if not check(free.restore(company.snapshot()) and company.strategy.choose_story(company,0) and free.strategy.choose_story(free,1),"branch story decisions"):
		return
	if not check(company.cooling_supply()>free.cooling_supply() and company.network_capacity()>free.network_capacity() and company.cash==free.cash-1200,"paid cooling versus reduced workload"):
		return
	for i in range(3):
		company.tick()
	if not check(company.strategy.active_story==-1 and company.strategy.story_success+company.strategy.story_fail==1,"story settlement"):
		return
	if not check(is_equal_approx(company.strategy.regional_capacity("North America"),1.10) and company.strategy.regional_cost("Europe",1)>0 and company.strategy.regional_cost("Asia Pacific",1)<0,"regional differences"):
		return
	var campaign=Simulation.new()
	campaign.start_scenario("c1")
	if not check(not campaign.strategy.activate(campaign) and campaign.strategy.compute_multiplier()==1.0,"finite campaign rules unchanged"):
		return
	var old: Dictionary=campaign.snapshot()
	old.erase("strategy")
	if not check(campaign.restore(old) and not campaign.strategy.enabled,"legacy save"):
		return
	print("RC37 spatial, specialization, training, narrative and persistence checks passed.")
	quit(0)
