extends SceneTree
const Simulation=preload("res://src/simulation.gd")
func check(ok: bool,msg: String) -> bool:
	if not ok:
		push_error("Founder FAIL: "+msg)
		quit(1)
	return ok

func _initialize() -> void:
	for route in [0,1]:
		var m=Simulation.new()
		m.rng.seed=42
		var f=m.startup
		if not check(f.start(m) and m.contracts.is_empty() and m.layout.is_empty() and m.income()==0,"empty real company"):
			return
		m.tick()
		if not check(m.day==1 and not m.can_buy("server") and not m.sign_contract(0) and not m.customer_market.activate(m) and not m.strategy.activate(m),"no advance or bypass before lease"):
			return
		var copy=Simulation.new()
		if not check(copy.restore(JSON.parse_string(JSON.stringify(m.snapshot(),"",false,true))) and copy.startup.enabled and copy.startup.stage==0 and copy.contracts.is_empty(),"empty startup save roundtrip"):
			return
		if not check(f.rent(m,0,"Northstar") and m.cash==11200 and m.upkeep()==175,"actual lease deposit and daily rent"):
			return
		if not check(not f.first_contract(m) and f.build_kit(m) and m.cash==5500 and m.capacity()>=403.0,"paid kit creates connected capacity"):
			return
		if not check(f.first_contract(m) and m.cash==6500 and m.contracts==[0],"setup payment exactly once"):
			return
		m.tick()
		if not check(f.stage==3 and m.daily_profit>0 and m.day==2,"first actual profitable day"):
			return
		m.tick()
		if not check(m.day==2,"crisis decision required"):
			return
		if route==0:
			if not check(f.upgrade(m) and f.choose_launch(m,0),"serve full traffic with real capacity"):
				return
		else:
			if not check(f.choose_launch(m,1),"paid shaping route"):
				return
		m.tick()
		m.tick()
		if not check(f.stage==4 and f.launch_good==2,"two launch days meet SLA"):
			return
		if not check(f.hire(m) and m.staff.size()==1 and f.stage==5,"employee paid and deadline set"):
			return
		if route==1 and not check(f.upgrade(m),"post-crisis upgrade"):
			return
		var premium: Dictionary=f.quote(m,2)
		var discount: Dictionary=f.quote(m,0)
		if not check(discount.wins and discount.fee<premium.fee and discount.score>premium.score,"price vs score tradeoff"):
			return
		if not check(f.bid(m,0) and f.stage==6 and m.contracts==[0,1] and m.income()==1825,"real second customer with discounted recurring fee"):
			return
		var saved=Simulation.new()
		if not check(saved.restore(JSON.parse_string(JSON.stringify(m.snapshot(),"",false,true))) and saved.startup.stage==6 and saved.income()==m.income(),"mid-contract save roundtrip"):
			return
		for i in range(3):
			m.tick()
		if not check(f.stage==7 and f.profitable_days==3 and m.cash>0 and m.strategy.customer_driven and m.customer_market.enabled and m.market_economy.enabled,"profit graduation opens existing systems"):
			return
		print("Founder route ",route," graduated day ",m.day," cash ",m.cash)
	var legacy=Simulation.new()
	var old: Dictionary=legacy.snapshot()
	old.erase("startup")
	if not check(legacy.restore(old) and not legacy.startup.enabled and legacy.contracts==[0],"legacy save unchanged"):
		return
	var loss=Simulation.new()
	loss.rng.seed=42
	loss.startup.start(loss)
	loss.startup.rent(loss,0,"Recovery")
	loss.startup.build_kit(loss)
	loss.startup.first_contract(loss)
	loss.tick()
	loss.startup.choose_launch(loss,0)
	loss.tick()
	loss.tick()
	if not check(loss.startup.stage==4 and loss.startup.launch_good<2,"underprovisioned launch fails SLA without softlock"):
		return
	print("RC46 founder regression passed: choices, economic settlement, save compatibility, graduation")
	quit(0)
