extends SceneTree
const Simulation=preload("res://src/simulation.gd")
const Routes=preload("res://src/playthrough_routes.gd")
func check(ok: bool,message: String) -> bool:
	if not ok:
		push_error("RC39 FAIL: "+message)
		quit(1)
	return ok
func _initialize() -> void:
	var m=Simulation.new()
	m.configure_difficulty("Relaxed")
	m.rng.seed=42
	m.strategy.activate(m)
	m.customer_market.activate(m)
	m.market_economy.activate(m)
	if not check(m.strategy.enable_customer_growth(m) and not m.strategy.enable_customer_growth(m),"new rules enabled once"):
		return
	if not check(not m.sign_contract(1) and m.contracts.size()==1 and is_equal_approx(m.strategy.cloud_access_factor(m),0.20),"legacy shortcut closed and initial cloud access"):
		return
	if not check(Routes.build_to(m,{"server":2,"database":2,"network":2,"cooler":2,"generator":1}) and m.hire_staff(),"first client preparation using real purchase APIs"):
		return
	var q: Dictionary=m.customer_market.quote(m,0)
	if not check(q.eligible and q.wins and m.customer_market.bid(m,0),"first competitive contract"):
		return
	if not check(m.mission_ready(1) and is_equal_approx(m.strategy.cloud_access_factor(m),0.35),"new client unlocks mission and credibility"):
		return
	var clone=Simulation.new()
	if not check(clone.restore(JSON.parse_string(JSON.stringify(m.snapshot(),"",false,true))) and clone.strategy.customer_driven and clone.customer_market.leases.size()==1 and not clone.sign_contract(1),"save preserves new mode"):
		return
	# Use actual daily simulation for the first payment; controlled lifecycle
	# fixture below isolates milestone accounting from stochastic incidents.
	clone.tick()
	if not check(clone.customer_market.total_net>0,"actual customer payment"):
		return
	clone.customer_market.expired=1
	clone.customer_market.leases.clear()
	var before: int=clone.cash
	clone.strategy.last_day=clone.day-1
	clone.strategy.finish_day(clone)
	if not check(clone.strategy.starter_rewarded and clone.cash==before+1800 and is_equal_approx(clone.strategy.cloud_access_factor(clone),0.40),"first completed lease milestone accounting"):
		return
	clone.strategy.finish_day(clone)
	if not check(clone.cash==before+1800,"no duplicate milestone reward"):
		return
	var old=Simulation.new()
	old.strategy.activate(old)
	var saved: Dictionary=old.snapshot()
	saved.strategy.erase("customer_driven")
	if not check(old.restore(saved) and not old.strategy.customer_driven and old.sign_contract(1),"RC38 save keeps old economy"):
		return
	var campaign=Simulation.new()
	campaign.start_scenario("c1")
	if not check(not campaign.strategy.enable_customer_growth(campaign),"finite campaign preserved"):
		return
	print("RC39 customer growth regression passed.")
	quit(0)
