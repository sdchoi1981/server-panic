extends SceneTree
const Simulation=preload("res://src/simulation.gd")
const Routes=preload("res://src/playthrough_routes.gd")
var rows: Array=[]
var failed: bool=false

func require(ok: bool,msg: String) -> bool:
	if not ok:
		push_error("RC56 invariant: "+msg)
		failed=true
	return ok

func _initialize() -> void:
	for difficulty in ["Relaxed","Standard","Expert"]:
		for seed_value in [42,81,137]:
			run_route(difficulty,seed_value)
	var dir: String=ProjectSettings.globalize_path("res://build/qa")
	DirAccess.make_dir_recursive_absolute(dir)
	var file:=FileAccess.open(dir+"/founder-balance.json",FileAccess.WRITE)
	if file==null:
		quit(1)
		return
	file.store_string(JSON.stringify({"mode":"automated real founder routes; not human playtest","routes":rows}, "  "))
	file.close()
	print("RC56_FOUNDER_BALANCE "+JSON.stringify(rows))
	quit(1 if failed else 0)

func run_route(difficulty: String,seed_value: int) -> void:
	var m=Simulation.new()
	m.configure_difficulty(difficulty)
	m.rng.seed=seed_value
	var f=m.startup
	var started: int=Time.get_ticks_msec()
	var route: Dictionary={"difficulty":difficulty,"seed":seed_value,"checkpoints":[],"outcome":"founder blocked"}
	if f.start(m) and f.rent(m,0,"QA Hosting") and f.build_kit(m) and f.first_contract(m):
		m.tick()
		if f.choose_launch(m,1):
			m.tick()
			m.tick()
			if f.hire(m) and f.upgrade(m) and f.bid(m,0):
				for i in range(15):
					if f.stage>=7 or m.cash<0:
						break
					m.tick()
	if f.stage!=7:
		route["cash"]=m.cash
		route["day"]=m.day
		route["stage"]=f.stage
		rows.append(route)
		return
	m.customer_market.standby=true
	var min_cash: int=m.cash
	var profit_days: int=0
	var uptime_sum: float=0.0
	var ticks: int=0
	var max_tick_usec: int=0
	while m.day<180 and m.cash>=0:
		operate(m)
		var prior: int=m.day
		var tick_start: int=Time.get_ticks_usec()
		m.tick()
		max_tick_usec=maxi(max_tick_usec,Time.get_ticks_usec()-tick_start)
		if not require(m.day==prior+1 and is_finite(m.capacity()) and is_finite(m.uptime) and m.uptime>=0 and m.uptime<=100 and m.customer_market.leases.size()<=3 and m.history.size()<=Simulation.HISTORY_LIMIT,"day %d / %s / %d" % [m.day,difficulty,seed_value]):
			break
		ticks+=1
		uptime_sum+=m.uptime
		profit_days+=1 if m.daily_profit>0 else 0
		min_cash=mini(min_cash,m.cash)
		if m.day in [30,90,180]:
			var copy=Simulation.new()
			var data=JSON.parse_string(JSON.stringify(m.snapshot(),"",false,true))
			if not require(copy.restore(data) and copy.cash==m.cash and copy.rng.state==m.rng.state and copy.layout==m.layout and copy.company_growth.level==m.company_growth.level and copy.customer_stories.snapshot()==m.customer_stories.snapshot(),"checkpoint save consistency"):
				break
			m=copy
			route.checkpoints.append({"day":m.day,"cash":m.cash,"grid":m.grid_size,"rank":m.company_growth.level,"wins":m.customer_market.won,"events":m.customer_stories.successes,"staff":m.staff.size(),"mean_uptime":uptime_sum/maxi(1,ticks)})
	route["outcome"]="insolvent" if m.cash<0 else ("completed" if m.day>=180 else "invariant failed")
	route["day"]=m.day
	route["cash"]=m.cash
	route["rank"]=m.company_growth.level
	route["min_cash"]=min_cash
	route["profitable_days"]=profit_days
	route["mean_uptime"]=uptime_sum/maxi(1,ticks)
	route["max_tick_usec"]=max_tick_usec
	route["elapsed_ms"]=Time.get_ticks_msec()-started
	route["wins"]=m.customer_market.won
	route["churn"]=m.customer_market.churn
	route["events_success"]=m.customer_stories.successes
	route["events_failed"]=m.customer_stories.failures
	rows.append(route)

func operate(m) -> void:
	if m.wear>20.0 and m.cash>1500:
		m.repair_facility()
	if m.cyber_active():
		if not m.infected.is_empty():
			m.respond("restore")
		elif m.incident=="DDoS":
			m.respond("mitigate")
		else:
			m.respond("contain")
	if m.strategy.pending:
		m.strategy.choose_story(m,0 if m.cash>18000 else 1)
	for lease in m.customer_market.leases:
		if m.cash>5000 and m.customer_market.can_credit(m,lease):
			m.customer_market.credit(m,int(lease.id))
	if m.cash>12000 and m.staff.size()<6:
		m.hire_staff()
		if m.staff.size()==2:
			m.assign_staff(int(m.staff.back().id),"Security")
	if m.staff_skill("Security")>0:
		m.automation=true
	if m.cash>18000 and m.grid_size<12:
		m.expand()
	if m.cash>18000:
		Routes.build_to(m,{"ddos":2,"backup":1,"ups":1,"firewall":2})
	if m.cash>26000:
		Routes.build_to(m,{"gpu":2,"liquid":2})
	var item: Dictionary=m.customer_market.current(m)
	var peak: float=m.demand()*1.25
	if not item.is_empty() and m.customer_market.leases.size()<3:
		peak=(m.demand()+float(item.load))*1.25
	if m.customer_stories.pending():
		peak+=float(m.customer_stories.quote(0).load)*1.25
	prepare_capacity(m,peak)
	if m.customer_stories.pending():
		var q: Dictionary=m.customer_stories.quote(0)
		if m.capacity()>=(m.demand()+float(q.load))*1.2 and m.cash>int(q.cost)+3000:
			m.customer_stories.choose(m,0)
		elif m.day>=m.customer_stories.offered_day+2:
			m.customer_stories.decline(m)
	if not item.is_empty() and m.customer_market.leases.size()<3:
		var accepted: bool=false
		for tier in [2,1,0]:
			if m.customer_market.quote(m,tier).get("wins",false):
				accepted=m.customer_market.bid(m,tier)
				break
		if not accepted and m.day>=m.customer_market.next_day+2:
			m.customer_market.skip(m)
	m.company_growth.promote(m)

func prepare_capacity(m,peak: float) -> void:
	for i in range(8):
		if m.cash<6500 or m.capacity()>=peak:
			break
		var key: String=""
		if m.power_factor()<0.99:
			key="generator"
		elif m.thermal_factor()<0.99:
			key="cooler"
		else:
			var online: Dictionary=m.online_strengths()
			var compute: float=float(online.server)*850.0*(1.0+int(m.tech.compute)*0.20)
			var db: float=float(online.database)*900.0*(1.0+float(online.cache)*0.22)
			var net: float=float(online.network)*1200.0
			key="network" if net<=minf(compute,db) else ("server" if compute<=db else "database")
		if not m.can_buy(key):
			break
		if not m.valid_cell(Routes.free_equipment_cell(m)):
			if not m.expand():
				break
		if not Routes.build_to(m,{key:int(m.equipment[key])+1}):
			break
