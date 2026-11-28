extends SceneTree
const Simulation=preload("res://src/simulation.gd")
func check(ok: bool,message: String) -> bool:
	if not ok:
		push_error("RC38 FAIL: "+message)
		quit(1)
	return ok
func _initialize() -> void:
	var m=Simulation.new()
	m.configure_difficulty("Relaxed")
	m.strategy.activate(m)
	m.customer_market.activate(m)
	m.market_economy.activate(m)
	var baseline: Dictionary=m.customer_market.quote(m,0)
	if not check(m.strategy.choose_profile(m,1),"choose hosting"):
		return
	var hosting: Dictionary=m.customer_market.quote(m,0)
	if not check(m.strategy.bid_bonus(0)==14 and m.strategy.bid_bonus(2)==-4 and hosting.score>baseline.score,"hosting wins more bid points despite compute tradeoff"):
		return
	if not check(is_equal_approx(m.strategy.service_margin("vm"),1.18) and is_equal_approx(m.strategy.service_margin("inference"),0.90),"hosting has distinct product margins"):
		return
	var offer: int=m.customer_market.offer
	m.day=m.customer_market.next_day+3
	m.customer_market.tick(m)
	if not check(m.customer_market.missed_tenders==1 and m.customer_market.offer!=offer and m.customer_market.next_day==m.day+2,"expired tender advances once"):
		return
	m.customer_market.tick(m)
	if not check(m.customer_market.missed_tenders==1,"no duplicate expiration"):
		return
	var old_overhead: int=m.strategy.facility_overhead(m)
	m.grid_size=9
	if not check(m.strategy.facility_overhead(m)>old_overhead,"larger facility carries recurring cost"):
		return
	m.strategy.profile=3
	if not check(m.strategy.bid_bonus(3)==14 and is_equal_approx(m.strategy.service_margin("inference"),1.22) and m.strategy.service_margin("vm")<1.0,"AI specialization differentiated"):
		return
	var clone=Simulation.new()
	if not check(clone.restore(JSON.parse_string(JSON.stringify(m.snapshot(),"",false,true))) and clone.customer_market.missed_tenders==1 and clone.strategy.profile==3,"new state persists"):
		return
	var campaign=Simulation.new()
	campaign.start_scenario("c1")
	if not check(campaign.strategy.facility_overhead(campaign)==0 and campaign.strategy.bid_bonus(0)==0 and campaign.strategy.service_margin("vm")==1.0,"finite campaign unaffected"):
		return
	print("RC38 bid lifecycle and economic differentiation checks passed.")
	quit(0)
