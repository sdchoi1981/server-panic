extends SceneTree
const Simulation=preload("res://src/simulation.gd")
const Routes=preload("res://src/playthrough_routes.gd")
func check(ok: bool,message: String) -> bool:
	if not ok:
		push_error("RC30 FAIL: "+message)
		quit(1)
	return ok
func _initialize() -> void:
	var model=Simulation.new()
	model.configure_difficulty("Relaxed")
	model.rng.seed=42
	model.cash=50000
	if not check(Routes.build_to(model,{"server":3,"database":3,"network":3,"cooler":3,"generator":3}),"provision real capacity"):
		return
	var baseline: float=model.demand()
	var market=model.customer_market
	if not check(market.activate(model) and not market.activate(model),"activate once"):
		return
	var cheap: Dictionary=market.quote(model,0)
	var high: Dictionary=market.quote(model,2)
	if not check(cheap.score>high.score and cheap.fee<high.fee and cheap.wins,"price tradeoff"):
		return
	if not check(market.bid(model,0) and market.leases.size()==1 and model.demand()==baseline+420 and not market.bid(model,0),"live demand and cooldown"):
		return
	var copy=Simulation.new()
	if not check(copy.restore(JSON.parse_string(JSON.stringify(model.snapshot(),"",false,true))) and copy.customer_market.leases.size()==1 and copy.demand()==model.demand(),"persist active lease"):
		return
	copy.tick()
	if not check(copy.customer_market.total_net>0 and copy.history.back().revenue>=int(cheap.fee) and copy.customer_market.leases[0].remaining==9,"real daily revenue in ledger"):
		return
	var net: int=copy.customer_market.total_net
	copy.customer_market.tick(copy)
	if not check(copy.customer_market.total_net==net,"no duplicate payment"):
		return
	# Deliberate failure fixture: verify no revenue and actual penalty twice.
	copy.day+=1
	copy.uptime=40.0
	var bad: Dictionary=copy.customer_market.tick(copy)
	if not check(bad.revenue==0 and bad.cost==int(cheap.penalty) and copy.customer_market.leases.size()==1,"first missed SLA"):
		return
	copy.day+=1
	copy.customer_market.tick(copy)
	if not check(copy.customer_market.churn==1 and copy.customer_market.leases.is_empty() and copy.demand()==baseline,"second miss removes demand"):
		return
	model.reputation=100.0
	market.offer=3
	market.next_day=model.day
	if not check(not market.quote(model,0).eligible,"AI equipment requirement"):
		return
	market.offer=2
	if not check(not market.quote(model,0).eligible,"finance security requirement"):
		return
	var campaign=Simulation.new()
	campaign.start_scenario("c1")
	if not check(not campaign.customer_market.activate(campaign),"finite campaign isolation"):
		return
	var old: Dictionary=campaign.snapshot()
	old.erase("customer_market")
	if not check(campaign.restore(old) and not campaign.customer_market.enabled,"legacy save unchanged"):
		return
	print("RC30 customer market tests passed.")
	quit(0)
