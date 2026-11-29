extends SceneTree
const Simulation=preload("res://src/simulation.gd")
const Routes=preload("res://src/playthrough_routes.gd")
func check(ok: bool,message: String) -> bool:
	if not ok:
		push_error("Customer stories FAIL: "+message)
		quit(1)
	return ok
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	var model=Simulation.new()
	model.cash=1000000
	model.grid_size=9
	model.startup.enabled=true
	model.startup.stage=7
	model.startup.lease=0
	model.reputation=95.0
	model.uptime=100.0
	if not check(Routes.build_to(model,{"server":4,"database":4,"network":3,"cooler":4,"generator":2}),"prepare sufficient capacity"):
		return
	model.strategy.activate(model)
	model.strategy.customer_driven=true
	model.customer_market.activate(model)
	model.market_economy.activate(model)
	if not check(model.customer_market.bid(model,0) and model.customer_market.leases.size()==1,"real competitive customer bid"):
		return
	var s=model.customer_stories
	s.tick(model)
	if not check(s.pending() and s.current().title=="Indie game launch","request from actual customer"):
		return
	var base: float=model.demand()
	var cash: int=model.cash
	var q: Dictionary=s.quote(0)
	if not check(s.quote(1).load>q.load and s.quote(1).reward>q.reward,"distinct tradeoffs"):
		return
	if not check(s.choose(model,0) and model.cash==cash-int(q.cost) and is_equal_approx(model.demand(),base+float(q.load)) and not s.choose(model,1),"charge once and real demand"):
		return
	var saved: Dictionary=model.snapshot()
	var loaded=Simulation.new()
	if not check(loaded.restore(saved) and loaded.customer_stories.active() and loaded.customer_stories.remaining==2,"restore active request"):
		return
	model.day+=1
	model.uptime=100.0
	if not check(s.tick(model)==0 and s.remaining==1 and s.tick(model)==0 and s.remaining==1,"first successful day and duplicate tick guard"):
		return
	model.day+=1
	if not check(s.tick(model)==int(q.reward) and s.successes==1 and s.tick(model)==0 and is_equal_approx(model.demand(),base),"one-time payout and load removal"):
		return
	loaded.day+=1
	loaded.uptime=80.0
	if not check(loaded.customer_stories.tick(loaded)==0 and loaded.customer_stories.failures==1 and not loaded.customer_stories.active(),"failure yields no reward"):
		return
	var sandbox=Simulation.new()
	sandbox.customer_market.activate(sandbox)
	if not check(not sandbox.customer_stories.allowed(sandbox),"sandbox and campaign balance unaffected"):
		return
	print("RC53 customer story risk, demand, persistence and reward tests passed")
	quit(0)
