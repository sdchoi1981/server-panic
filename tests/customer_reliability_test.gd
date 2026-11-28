extends SceneTree
const Simulation=preload("res://src/simulation.gd")
const Routes=preload("res://src/playthrough_routes.gd")
func check(ok: bool,message: String) -> bool:
	if not ok:
		push_error("RC40 FAIL: "+message)
		quit(1)
	return ok
func _initialize() -> void:
	var m=Simulation.new()
	m.configure_difficulty("Relaxed")
	m.rng.seed=42
	m.strategy.activate(m)
	m.strategy.enable_customer_growth(m)
	m.customer_market.activate(m)
	m.market_economy.activate(m)
	if not check(Routes.build_to(m,{"server":2,"database":2,"network":2,"cooler":2,"ups":1}) and m.customer_market.bid(m,0) and m.customer_market.leases.size()==1,"prepare real customer"):
		return
	var market=m.customer_market
	var lease: Dictionary=market.leases[0]
	var id: int=int(lease.id)
	m.cash=20000
	# Same snapshot and forced incident to isolate the effect of the policy.
	m.incident="Power outage"
	m.incident_days=2
	var unprotected=Simulation.new()
	if not check(unprotected.restore(m.snapshot()),"comparison clone"):
		return
	market.standby=true
	m.tick()
	unprotected.tick()
	# UPS alone provides 2.5 kW, versus 8.5 kW with standby; unlike a
	# generator-backed fixture this cannot saturate uptime in both arms.
	print("RC40 standby comparison "+JSON.stringify({"protected_uptime":m.uptime,"unprotected_uptime":unprotected.uptime,"protected_supply":m.power_supply(),"unprotected_supply":unprotected.power_supply(),"protected_expenses":m.history.back().expenses,"unprotected_expenses":unprotected.history.back().expenses,"standby_cost":market.standby_cost}))
	if not check(market.standby_cost==540 and m.uptime>unprotected.uptime and m.uptime>=95.0 and unprotected.uptime<95.0 and m.history.back().expenses==unprotected.history.back().expenses+540-roundi(float(lease.fee)*0.40),"real paid standby improves outage performance"):
		return
	# Controlled SLA fixture: a credit resets the streak, not the missed-day record.
	m.incident="None"
	m.incident_days=0
	m.day+=1
	m.uptime=50.0
	market.tick(m)
	if not check(market.leases.size()==1 and int(lease.misses)==1,"first SLA miss"):
		return
	var cost: int=market.credit_cost(lease)
	var before: int=m.cash
	var net: int=market.total_net
	if not check(market.credit(m,id) and m.cash==before-cost and market.total_net==net-cost and int(lease.misses)==0 and int(lease.bad_days)==1 and not market.credit(m,id),"single paid credit"):
		return
	m.uptime=100.0
	lease.remaining=1
	if not check(market.can_renew(m,lease) and market.request_renewal(m,id) and not market.request_renewal(m,id),"qualified renewal requested once"):
		return
	var fee: int=int(lease.renew_fee)
	var restored=Simulation.new()
	if not check(restored.restore(JSON.parse_string(JSON.stringify(m.snapshot(),"",false,true))) and bool(restored.customer_market.leases[0].renew) and int(restored.customer_market.leases[0].renew_fee)==fee,"pending renewal survives save"):
		return
	m.day+=1
	market.tick(m)
	if not check(market.expired==1 and market.renewed==1 and market.leases.size()==1 and int(lease.remaining)==10 and int(lease.fee)==fee and not bool(lease.credited),"renewal settles old term and starts new term"):
		return
	market.tick(m)
	if not check(market.expired==1 and market.renewed==1,"no duplicate settlement"):
		return
	m.uptime=50.0
	m.day+=1
	market.tick(m)
	m.day+=1
	market.tick(m)
	if not check(market.churn==1 and market.leases.is_empty(),"unresolved SLA still loses customer"):
		return
	var old=Simulation.new()
	old.customer_market.standby=true
	if not check(old.customer_market.prepare_standby(old)==0,"legacy and finite modes unaffected"):
		return
	print("RC40 service reliability checks passed.")
	quit(0)
