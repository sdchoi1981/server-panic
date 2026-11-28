extends SceneTree
const Simulation = preload("res://src/simulation.gd")
const Market = preload("res://src/business_depth.gd")
const Routes = preload("res://src/playthrough_routes.gd")

func check(ok: bool, message: String) -> bool:
	if not ok:
		push_error("RC25 FAIL: "+message)
		quit(1)
	return ok

func _initialize() -> void:
	var model = Simulation.new()
	model.configure_difficulty("Relaxed")
	model.rng.seed=42
	model.cash=50000
	model.day=5
	if not check(Routes.build_to(model,{"server":3,"database":3,"network":3,"cooler":3,"generator":3}),"provision spare capacity"):
		return
	var base_demand: float=model.demand()
	var before: int=model.cash
	if not check(model.business_depth.accept(model) and not model.business_depth.accept(model),"single bid"):
		return
	if not check(model.cash==before-400 and model.demand()==base_demand+350,"bond and live additional demand"):
		return
	var copy = Simulation.new()
	if not check(copy.restore(JSON.parse_string(JSON.stringify(model.snapshot()))) and copy.business_depth.active==0 and copy.business_depth.remaining==3 and copy.demand()==model.demand(),"JSON round trip active bid"):
		return
	for i in range(3):
		copy.tick()
	if not check(copy.business_depth.completed==1 and copy.business_depth.earnings==1100 and copy.business_depth.active==-1 and copy.demand()==base_demand and "first_bid" in copy.business_depth.awards,"real daily success, release demand, award"):
		return
	var after: int=copy.cash
	copy.business_depth.settle(copy)
	if not check(copy.cash==after and copy.business_depth.completed==1,"no duplicate payout"):
		return
	var weak=Simulation.new()
	weak.day=5
	var balance: int=weak.cash
	if not check(weak.business_depth.accept(weak),"weak company may take risk"):
		return
	weak.uptime=80.0
	weak.business_depth.settle(weak)
	if not check(weak.cash==balance-400 and weak.business_depth.failed==1 and weak.business_depth.earnings==-400 and weak.business_depth.active==-1,"SLA failure forfeits bond once"):
		return
	weak.day=weak.business_depth.next_day
	weak.reputation=100.0
	weak.business_depth.cursor=3
	if not check(not weak.business_depth.can_accept(weak) and weak.business_depth.skip(weak),"GPU gate and skip"):
		return
	weak.day=weak.business_depth.next_day
	if not check(not weak.business_depth.can_accept(weak),"region gate"):
		return
	var campaign=Simulation.new()
	campaign.start_scenario("c1")
	campaign.day=7
	if not check(not campaign.business_depth.can_accept(campaign) and campaign.business_depth.offer_id(campaign)==-1,"finite campaign isolation"):
		return
	var old: Dictionary=campaign.snapshot()
	old.erase("business_depth")
	old.erase("campaign_medal")
	if not check(campaign.restore(old) and campaign.business_depth.active==-1 and campaign.campaign_medal==0,"legacy save compatibility"):
		return
	if not check(Market.campaign_medal(7,20,99.0,1)==3 and Market.campaign_medal(17,20,97.0,1)==2 and Market.campaign_medal(20,20,90.0,-1)==1 and Market.campaign_medal(21,20,100.0,1)==0,"medal grading boundaries"):
		return
	print("RC25 business depth: live contract, save, failure, unlock gates and medals passed.")
	quit(0)
