extends SceneTree
const Simulation=preload("res://src/simulation.gd")
const Routes=preload("res://src/playthrough_routes.gd")
func check(ok: bool,message: String) -> bool:
	if not ok:
		push_error("RC31 FAIL: "+message)
		quit(1)
	return ok
func _initialize() -> void:
	var model=Simulation.new()
	model.configure_difficulty("Relaxed")
	model.rng.seed=42
	var e=model.market_economy
	if not check(e.activate(model) and not e.activate(model),"enable once"):
		return
	var cash_before: int=model.cash
	if not check(e.borrow(model,0) and model.cash==cash_before+5000 and e.loan_balance==5000 and not e.borrow(model,1),"loan principal and no stacking"):
		return
	var copy=Simulation.new()
	if not check(copy.restore(JSON.parse_string(JSON.stringify(model.snapshot(),"",false,true))) and copy.market_economy.loan_balance==5000,"loan save"):
		return
	var neutral=Simulation.new()
	if not check(neutral.restore(copy.snapshot()),"comparison clone"):
		return
	neutral.market_economy.loan_balance=0
	neutral.market_economy.term_left=0
	copy.tick()
	neutral.tick()
	if not check(copy.market_economy.loan_balance==4500 and copy.market_economy.last_interest==15 and copy.daily_profit==neutral.daily_profit-15 and copy.cash==neutral.cash-515,"interest expense and principal cashflow"):
		return
	var cash_after: int=copy.cash
	if not check(copy.market_economy.repay(copy,4500) and copy.cash==cash_after-4500 and copy.market_economy.loan_balance==0 and copy.market_economy.total_principal==5000,"early repayment"):
		return
	if not check(is_equal_approx(e.tariff(1),1.0) and is_equal_approx(e.tariff(8),1.65) and is_equal_approx(e.fee_factor(15,3),1.35),"market phase and sector prices"):
		return
	var market=model.customer_market
	market.activate(model)
	var bid: Dictionary=market.quote(model,0)
	if not check(not bid.is_empty() and int(bid.rival.index)>=0,"rival quote generated"):
		return
	var index: int=int(bid.rival.index)
	if not check(market.skip(model) and e.rival_wins[index]==1 and e.rival_reserved(index)==420,"skipped tender goes to competitor"):
		return
	var firm_before: int=int(model.enterprise.rival_firms[index].cash)
	e.settle_rivals(model)
	if not check(e.rival_paid[index]!=0 and int(model.enterprise.rival_firms[index].cash)!=firm_before,"rival receives real payment or penalty"):
		return
	var saved=Simulation.new()
	if not check(saved.restore(JSON.parse_string(JSON.stringify(model.snapshot(),"",false,true))) and saved.market_economy.rival_reserved(index)==420,"rival lease save"):
		return
	var company=Simulation.new()
	company.configure_difficulty("Relaxed")
	company.cash=50000
	company.rng.seed=42
	if not check(Routes.build_to(company,{"server":3,"database":3,"network":3,"cooler":3,"generator":3}),"provision capacity"):
		return
	company.market_economy.activate(company)
	company.customer_market.activate(company)
	company.day=8
	var quote: Dictionary=company.customer_market.quote(company,0)
	if not check(quote.wins and company.customer_market.bid(company,0),"discount wins ready facility"):
		return
	var locked_fee: int=int(company.customer_market.leases[0].fee)
	company.day=15
	if not check(locked_fee==roundi(880.0*0.85*0.95) and int(company.customer_market.leases[0].fee)==locked_fee,"contract price remains locked"):
		return
	var campaign=Simulation.new()
	campaign.start_scenario("c1")
	if not check(not campaign.market_economy.activate(campaign),"finite campaign unaffected"):
		return
	var old: Dictionary=campaign.snapshot()
	old.erase("market_economy")
	if not check(campaign.restore(old) and not campaign.market_economy.enabled,"legacy saves unchanged"):
		return
	print("RC31 dynamic economy checks passed.")
	quit(0)
