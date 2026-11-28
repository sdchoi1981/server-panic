extends SceneTree
const Simulation=preload("res://src/simulation.gd")
const Routes=preload("res://src/playthrough_routes.gd")
# 3 distinct strategies x 2 seeds x 100 days. Report actual outcomes, including failures.
# This is a model benchmark, not human enjoyment or a guarantee of winning.
func _initialize() -> void:
	var outcomes: Array=[]
	for profile in [1,2,3]:
		for seed in [42,81]:
			var m=Simulation.new()
			m.configure_difficulty("Relaxed")
			m.rng.seed=seed
			m.start_scenario("endless")
			m.strategy.activate(m)
			m.market_economy.activate(m)
			m.customer_market.activate(m)
			m.strategy.enable_customer_growth(m)
			m.customer_market.standby=true
			if not m.strategy.choose_profile(m,profile):
				push_error("RC37 balance: profile unavailable")
				quit(1)
				return
			for i in range(99):
				if m.cash<0:
					break
				# Spend on actual bottlenecks rather than growing regardless of demand.
				if m.wear>20.0 and m.cash>1000:
					m.repair_facility()
				if m.cyber_active():
					if not m.infected.is_empty():
						m.respond("restore")
					elif m.incident=="DDoS":
						m.respond("mitigate")
					else:
						m.respond("contain")
				if m.staff.size()<2 and m.cash>8000:
					m.hire_staff()
					if m.staff.size()==2:
						m.assign_staff(int(m.staff.back().id),"Security")
				if m.staff_skill("Security")>0:
					m.automation=true
				for lease in m.customer_market.leases:
					if m.cash>5000 and m.customer_market.can_credit(m,lease):
						m.customer_market.credit(m,int(lease.id))
					if m.customer_market.can_renew(m,lease) and int(lease.sector)==[0,0,2,3][profile]:
						m.customer_market.request_renewal(m,int(lease.id))
				if m.strategy.pending:
					m.strategy.choose_story(m,0 if m.cash>18000 else 1)
				if m.cash>12000 and m.strategy.training.is_empty():
					for worker in m.staff:
						if m.strategy.certification(worker)==0 and m.strategy.train(m,int(worker.id)):
							break
				var item: Dictionary=m.customer_market.current(m)
				var peak: float=m.demand()*1.15
				if not item.is_empty() and m.customer_market.leases.size()<3:
					peak=(m.demand()+float(item.load))*1.15
					if int(item.gpu)>0 and m.cash>25000 and profile==3:
						Routes.build_to(m,{"gpu":2,"liquid":2})
					if int(item.security)>0 and m.cash>14000 and profile==2:
						Routes.build_to(m,{"firewall":2})
				prepare_capacity(m,peak)
				if not item.is_empty() and m.customer_market.leases.size()<3:
					var accepted:=false
					for tier in [2,1,0]:
						if m.customer_market.quote(m,tier).get("wins",false):
							accepted=m.customer_market.bid(m,tier)
							break
					if not accepted and m.day>=m.customer_market.next_day+2:
						m.customer_market.skip(m)
				if m.cash>22000:
					Routes.build_to(m,{"ddos":2,"backup":1,"ups":1})
				if m.cash>30000 and m.power_supply()-8000.0+float(m.equipment.ups)*2500.0+6000.0<m.power_draw():
					Routes.build_to(m,{"generator":mini(6,int(m.equipment.generator)+1)})
				if m.customer_market.expired>=1 and m.cash>18000:
					match profile:
						1: m.enterprise.set_plan("vm",2)
						2: m.enterprise.set_plan("db",2)
						3:
							if m.cash>26000:
								Routes.build_to(m,{"gpu":2,"liquid":2})
								m.enterprise.set_plan("inference",2)
				if m.customer_market.expired>=3 and m.cash>55000 and m.enterprise.sites.size()<2:
					var region: String="Asia Pacific" if not m.enterprise.sites.has("Asia Pacific") else "North America"
					if m.buy_region(region):
						m.build_region_module(region,0,"server")
				m.tick()
				if not is_finite(m.capacity()) or not is_finite(m.uptime) or m.customer_market.leases.size()>3:
					push_error("RC39 balance: invalid simulation state")
					quit(1)
					return
			outcomes.append({"profile":profile,"seed":seed,"day":m.day,"cash":m.cash,"profit":m.daily_profit,"uptime":m.uptime,"wins":m.customer_market.won,"completed_leases":m.customer_market.expired,"renewals":m.customer_market.renewed,"recovery_credits":m.customer_market.saved_accounts,"starter_rewarded":m.strategy.starter_rewarded,"customer_driven":m.strategy.customer_driven,"sector_wins":m.customer_market.sector_wins.duplicate(),"missed_tenders":m.customer_market.missed_tenders,"market_net":m.customer_market.total_net,"overhead":m.strategy.facility_overhead(m),"churn":m.customer_market.churn,"stable_days":m.strategy.total_stable,"milestones":m.strategy.milestones.duplicate(),"story_wins":m.strategy.story_success})
	print("STRATEGY_BALANCE "+JSON.stringify(outcomes))
	quit(0)

func prepare_capacity(m,peak: float) -> void:
	for i in range(6):
		if m.cash<7000 or m.capacity()>=peak:
			break
		var key: String=""
		if m.power_factor()<0.99:
			key="generator"
		elif m.thermal_factor()<0.99:
			key="cooler"
		else:
			var online: Dictionary=m.online_counts()
			var compute: float=float(online.server)*850.0*(1.0+int(m.tech.compute)*0.20)
			var db: float=float(online.database)*900.0*(1.0+int(online.cache)*0.22)
			var network: float=float(online.network)*1200.0
			key="network" if network<=minf(compute,db) else ("server" if compute<=db else "database")
		if not m.can_buy(key):
			break
		if not m.valid_cell(Routes.free_equipment_cell(m)):
			if not m.expand():
				break
		if not Routes.build_to(m,{key:int(m.equipment[key])+1}):
			break
