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
			if not m.strategy.choose_profile(m,profile):
				push_error("RC37 balance: profile unavailable")
				quit(1)
				return
			for i in range(99):
				if m.cash<0:
					break
				Routes.grow_endless(m)
				if m.strategy.pending:
					m.strategy.choose_story(m,0 if m.cash>18000 else 1)
				if m.cash>15000 and m.strategy.training.is_empty():
					for worker in m.staff:
						if m.strategy.certification(worker)==0 and m.strategy.train(m,int(worker.id)):
							break
				if m.cash>20000 and m.customer_market.leases.size()<2 and not m.customer_market.current(m).is_empty():
					var item: Dictionary=m.customer_market.current(m)
					if m.capacity()>=(m.demand()+float(item.load))*1.25:
						var accepted:=false
						for tier in [2,1,0]:
							if m.customer_market.quote(m,tier).get("wins",false):
								accepted=m.customer_market.bid(m,tier)
								break
						if not accepted:
							m.customer_market.skip(m)
					else:
						m.customer_market.skip(m)
				if profile==3 and m.cash>35000:
					Routes.build_to(m,{"gpu":2,"liquid":2})
					m.enterprise.set_plan("inference",2)
				if profile==2 and m.cash>25000:
					Routes.build_to(m,{"firewall":2})
					m.enterprise.set_plan("db",2)
				if profile==1 and m.cash>25000:
					m.enterprise.set_plan("vm",2)
				m.tick()
				if not is_finite(m.capacity()) or not is_finite(m.uptime) or m.customer_market.leases.size()>3:
					push_error("RC37 balance: invalid simulation state")
					quit(1)
					return
			outcomes.append({"profile":profile,"seed":seed,"day":m.day,"cash":m.cash,"profit":m.daily_profit,"uptime":m.uptime,"wins":m.customer_market.won,"sector_wins":m.customer_market.sector_wins.duplicate(),"missed_tenders":m.customer_market.missed_tenders,"market_net":m.customer_market.total_net,"overhead":m.strategy.facility_overhead(m),"churn":m.customer_market.churn,"stable_days":m.strategy.total_stable,"milestones":m.strategy.milestones.duplicate(),"story_wins":m.strategy.story_success})
	print("STRATEGY_BALANCE "+JSON.stringify(outcomes))
	quit(0)
