extends SceneTree
const Simulation=preload("res://src/simulation.gd")
const Routes=preload("res://src/playthrough_routes.gd")
func check(ok: bool,msg: String) -> bool:
	if not ok:
		push_error("Company growth FAIL: "+msg)
		quit(1)
	return ok
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	var m=Simulation.new()
	m.cash=100000
	if not check(not m.company_growth.allowed(m) and m.company_growth.promote(m)==0,"sandbox unaffected"):
		return
	m.startup.enabled=true
	m.startup.stage=7
	m.startup.lease=0
	m.customer_market.activate(m)
	m.market_economy.activate(m)
	if not check(m.company_growth.goals(m).size()==3 and not m.company_growth.ready(m),"first rank requires actual goals"):
		return
	while m.grid_size<7:
		if not check(m.expand(),"paid expansion"):
			return
	for i in range(3):
		if not check(m.hire_staff(),"paid hire"):
			return
	# Controlled historical results; bid and event settlement have separate regression suites.
	m.customer_market.won=2
	var before: int=m.cash
	if not check(m.company_growth.promote(m)==2500 and m.cash==before+2500 and m.company_growth.level==2,"first promotion grants cash once"):
		return
	if not check(m.company_growth.promote(m)==0 and m.cash==before+2500,"next rank cannot be claimed early"):
		return
	var restored=Simulation.new()
	if not check(restored.restore(m.snapshot()) and restored.company_growth.level==2 and not restored.company_growth.ready(restored),"rank survives save"):
		return
	var legacy: Dictionary=m.snapshot()
	legacy.erase("company_growth")
	var old=Simulation.new()
	if not check(old.restore(legacy) and old.company_growth.level==1,"old saves start at unclaimed rank"):
		return
	while m.grid_size<12:
		if not check(m.expand(),"future expansion"):
			return
	for i in range(3):
		if not check(m.hire_staff(),"future hire"):
			return
	if not check(Routes.build_to(m,{"gpu":2}),"connect actual GPU devices"):
		return
	m.customer_market.won=10
	m.customer_market.expired=6
	m.customer_stories.successes=3
	m.reputation=95.0
	for amount in [4500,7500,12000]:
		if not check(m.company_growth.promote(m)==amount,"higher rank grant"):
			return
	if not check(m.company_growth.level==5 and m.company_growth.promote(m)==0 and m.company_growth.goals(m).is_empty(),"max rank no repeat grant"):
		return
	print("RC54 company growth promotion and save tests passed")
	quit(0)
