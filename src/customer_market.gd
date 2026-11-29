extends RefCounted
# Renewable customer portfolio. No RNG consumption; bids have visible, reproducible scores.
# Existing saves and finite scenarios retain their previous economics unless opted in.
const SECTORS = [
	{"id":"budget","name":"Budget web hosting","load":420,"fee":880,"sla":95.0,"term":10,"rep":45,"gpu":0,"security":0,"threshold":64},
	{"id":"commerce","name":"E-commerce platform","load":750,"fee":1700,"sla":97.0,"term":12,"rep":55,"gpu":0,"security":0,"threshold":73},
	{"id":"finance","name":"Financial services","load":1050,"fee":2850,"sla":99.0,"term":15,"rep":65,"gpu":0,"security":2,"threshold":80},
	{"id":"ai","name":"AI inference customer","load":1250,"fee":3650,"sla":98.0,"term":14,"rep":70,"gpu":1,"security":0,"threshold":81}
]
const PRICES = [0.85,1.0,1.20]
const MAX_LEASES = 3
var enabled: bool = false
var offer: int = 0
var next_day: int = 1
var serial: int = 0
var leases: Array = []
var won: int = 0
var lost: int = 0
var churn: int = 0
var expired: int = 0
var renewed: int=0
var saved_accounts: int=0
var standby: bool=false
var standby_day: int=0
var standby_cost: int=0
var standby_event: String=""
var missed_tenders: int=0
var sector_wins: Array[int]=[0,0,0,0]
var total_net: int = 0
var last_net: int = 0
var last_result: String = ""
var last_tick_day: int = 0

func allowed(model) -> bool:
	return not model.startup.active() and model.scenario_id in ["","endless"] and model.scenario_state!="failed"

func activate(model) -> bool:
	if enabled or not allowed(model):
		return false
	enabled=true
	next_day=model.day
	return true

func current(model) -> Dictionary:
	return SECTORS[offer] if enabled and allowed(model) and model.day>=next_day else {}

func extra_demand() -> float:
	var total:=0.0
	for lease in leases:
		total+=float(SECTORS[int(lease.sector)].load)
	return total

func reserved_gpu() -> float:
	var total:=0.0
	for lease in leases:
		total+=float(SECTORS[int(lease.sector)].gpu)*1000.0
	return total

func requirements(model,item: Dictionary,extra_gpu: bool = true) -> bool:
	var online: Dictionary=model.online_strengths()
	var security: int=int(online.get("firewall",0))+int(online.get("ips",0))+int(online.get("ids",0))+model.staff_skill("Security")+model.strategy.security_bonus()
	var gpu_capacity: float=float(online.get("gpu",0))*1200.0*model.power_factor()*model.thermal_factor()*model.strategy.gpu_multiplier()
	var needed: float=reserved_gpu()+(float(item.gpu)*1000.0 if extra_gpu else 0.0)
	return security>=int(item.security) and (int(item.gpu)==0 or needed<=0.0 or gpu_capacity>=needed)

func quote(model,tier: int) -> Dictionary:
	var item: Dictionary=current(model)
	if item.is_empty() or tier<0 or tier>=PRICES.size():
		return {}
	var fee: int=roundi(float(item.fee)*PRICES[tier]*model.market_economy.fee_factor(model.day,offer))
	var peak: float=(model.demand()+float(item.load))*1.15
	var capacity_ratio: float=minf(1.0,model.capacity()/maxf(1.0,peak))
	var competition: float=clampf(model.enterprise.average_rival_price(),0.7,1.4)
	# Price discounts win points but permanently reduce the daily fee on this lease.
	var score: int=roundi(model.reputation*0.35+model.uptime*0.20+capacity_ratio*25.0+(1.2-PRICES[tier])*48.0+(competition-1.0)*12.0)+model.strategy.bid_bonus(offer)
	var ready: bool=requirements(model,item)
	var eligible: bool=model.reputation>=float(item.rep) and ready and leases.size()<MAX_LEASES
	# New companies must have realistic headroom before a bid can bind them.
	if model.strategy.customer_driven:
		eligible=eligible and capacity_ratio>=0.90
	var rival: Dictionary=model.market_economy.competing_bid(model,item)
	return {"fee":fee,"peak":roundi(peak),"score":score,"threshold":int(rival.score),"rival":rival,"ready":ready,"capacity_ready":capacity_ratio>=0.90,"eligible":eligible,"wins":eligible and score>=int(rival.score),"penalty":roundi(fee*0.40)}

# Reserve coverage is a paid operating policy, not free extra equipment.
func prepare_standby(model) -> int:
	standby_day=0
	standby_cost=0
	standby_event=""
	if not model.strategy.customer_driven or not standby or leases.is_empty() or model.cash<90:
		return 0
	standby_cost=90
	if model.incident_days>0 and model.incident in ["Power outage","Traffic surge","Hardware failure"] and model.cash>=540:
		standby_cost+=450
		standby_day=model.day
		standby_event=model.incident
		model.log_event("Standby service activated: "+standby_event)
	return standby_cost

func standby_active(model,kind: String) -> bool:
	return model.strategy.customer_driven and standby_day==model.day and standby_event==kind

func at_risk() -> bool:
	for lease in leases:
		if int(lease.misses)>0:
			return true
	return false

func renewal_due() -> bool:
	for lease in leases:
		if int(lease.remaining)<=3 and not bool(lease.get("renew",false)):
			return true
	return false

func credit_cost(lease: Dictionary) -> int:
	return maxi(1,roundi(float(lease.fee)*0.50))

func can_credit(model,lease: Dictionary) -> bool:
	return model.strategy.customer_driven and int(lease.misses)==1 and not bool(lease.get("credited",false)) and model.cash>=credit_cost(lease)

func credit(model,id: int) -> bool:
	for lease in leases:
		if int(lease.id)==id and can_credit(model,lease):
			model.cash-=credit_cost(lease)
			total_net-=credit_cost(lease)
			lease.earned=int(lease.earned)-credit_cost(lease)
			lease.misses=0
			lease.credited=true
			saved_accounts+=1
			last_result="Customer service credit issued"
			return true
	return false

func renewal_price(model,lease: Dictionary) -> int:
	var item: Dictionary=SECTORS[int(lease.sector)]
	return maxi(1,roundi(float(item.fee)*PRICES[int(lease.tier)]*model.market_economy.fee_factor(model.day,int(lease.sector))*0.95))

func can_renew(model,lease: Dictionary) -> bool:
	if not model.strategy.customer_driven or bool(lease.get("renew",false)) or int(lease.remaining)>3 or int(lease.misses)>0:
		return false
	var item: Dictionary=SECTORS[int(lease.sector)]
	return int(lease.get("bad_days",0))<=2 and model.capacity()>=model.demand()*1.15 and requirements(model,item,false)

func request_renewal(model,id: int) -> bool:
	for lease in leases:
		if int(lease.id)==id and can_renew(model,lease):
			lease.renew=true
			lease.renew_fee=renewal_price(model,lease)
			last_result="Renewal scheduled"
			return true
	return false

func advance_offer(model) -> void:
	offer=(offer+1)%SECTORS.size()
	serial+=1
	next_day=model.day+2

func bid(model,tier: int) -> bool:
	var q: Dictionary=quote(model,tier)
	if q.is_empty() or not q.eligible:
		return false
	if q.wins:
		leases.append({"id":serial,"sector":offer,"tier":tier,"remaining":int(SECTORS[offer].term),"misses":0,"earned":0,"fee":int(q.fee),"bad_days":0,"credited":false,"renew":false,"renew_fee":0})
		won+=1
		sector_wins[offer]+=1
		last_result="Market bid won"
	else:
		lost+=1
		model.market_economy.book_rival(q.rival,SECTORS[offer])
		last_result="Market bid lost to competitor"
	advance_offer(model)
	return true

func skip(model) -> bool:
	if current(model).is_empty():
		return false
	model.market_economy.book_rival(model.market_economy.competing_bid(model,SECTORS[offer]),SECTORS[offer])
	advance_offer(model)
	return true

func tick(model) -> Dictionary:
	var revenue:=0
	var cost:=0
	if not enabled or not allowed(model) or model.day<=last_tick_day:
		return {"revenue":0,"cost":0}
	last_tick_day=model.day
	if model.strategy.enabled and model.day>=next_day+3:
		model.market_economy.book_rival(model.market_economy.competing_bid(model,SECTORS[offer]),SECTORS[offer])
		missed_tenders+=1
		last_result="Tender expired"
		advance_offer(model)
	for i in range(leases.size()-1,-1,-1):
		var lease: Dictionary=leases[i]
		var item: Dictionary=SECTORS[int(lease.sector)]
		var fee: int=int(lease.get("fee",roundi(float(item.fee)*PRICES[int(lease.tier)])))
		var good: bool=model.uptime>=float(item.sla) and requirements(model,item,false)
		var payment: int=roundi(fee*model.uptime/100.0) if good else 0
		var penalty: int=0 if good else roundi(fee*0.40)
		revenue+=payment
		cost+=penalty
		lease.earned=int(lease.earned)+payment-penalty
		lease.remaining=int(lease.remaining)-1
		lease.misses=0 if good else int(lease.misses)+1
		if not good:
			lease.bad_days=int(lease.get("bad_days",0))+1
		if int(lease.misses)>=2:
			churn+=1
			last_result="Customer left after two SLA failures"
			leases.remove_at(i)
		elif int(lease.remaining)<=0:
			expired+=1
			if model.strategy.customer_driven and bool(lease.get("renew",false)) and good and int(lease.get("bad_days",0))<=2:
				renewed+=1
				lease.remaining=int(item.term)
				lease.fee=int(lease.renew_fee)
				lease.bad_days=0
				lease.credited=false
				lease.renew=false
				lease.renew_fee=0
				last_result="Customer lease renewed"
			else:
				last_result="Customer lease completed"
				leases.remove_at(i)
	last_net=revenue-cost
	total_net+=last_net
	return {"revenue":revenue,"cost":cost}

func snapshot() -> Dictionary:
	return {"enabled":enabled,"offer":offer,"next_day":next_day,"serial":serial,"leases":leases.duplicate(true),"won":won,"lost":lost,"churn":churn,"expired":expired,"renewed":renewed,"saved_accounts":saved_accounts,"standby":standby,"standby_day":standby_day,"standby_cost":standby_cost,"standby_event":standby_event,"missed_tenders":missed_tenders,"sector_wins":sector_wins.duplicate(),"total_net":total_net,"last_net":last_net,"last_result":last_result,"last_tick_day":last_tick_day}

func restore(data) -> void:
	if not data is Dictionary:
		return
	enabled=bool(data.get("enabled",false))
	offer=clampi(int(data.get("offer",0)),0,SECTORS.size()-1)
	next_day=maxi(1,int(data.get("next_day",1)))
	serial=maxi(0,int(data.get("serial",0)))
	won=maxi(0,int(data.get("won",0)))
	lost=maxi(0,int(data.get("lost",0)))
	churn=maxi(0,int(data.get("churn",0)))
	expired=maxi(0,int(data.get("expired",0)))
	renewed=maxi(0,int(data.get("renewed",0)))
	saved_accounts=maxi(0,int(data.get("saved_accounts",0)))
	standby=bool(data.get("standby",false))
	standby_day=maxi(0,int(data.get("standby_day",0)))
	standby_cost=clampi(int(data.get("standby_cost",0)),0,540)
	standby_event=str(data.get("standby_event",""))
	if not standby_event in ["Power outage","Traffic surge","Hardware failure"]:
		standby_event=""
	missed_tenders=maxi(0,int(data.get("missed_tenders",0)))
	var wins=data.get("sector_wins",[])
	if wins is Array and wins.size()==4:
		for i in range(4):
			sector_wins[i]=maxi(0,int(wins[i]))
	total_net=int(data.get("total_net",0))
	last_net=int(data.get("last_net",0))
	last_result=str(data.get("last_result",""))
	last_tick_day=maxi(0,int(data.get("last_tick_day",0)))
	leases.clear()
	var saved=data.get("leases",[])
	if enabled and saved is Array:
		var seen: Dictionary={}
		for entry in saved:
			if not entry is Dictionary or leases.size()>=MAX_LEASES:
				continue
			var sector: int=int(entry.get("sector",-1))
			var tier: int=int(entry.get("tier",-1))
			var id: int=int(entry.get("id",-1))
			if sector<0 or sector>=SECTORS.size() or tier<0 or tier>=PRICES.size() or id<0 or seen.has(id):
				continue
			var remaining: int=clampi(int(entry.get("remaining",0)),0,int(SECTORS[sector].term))
			if remaining<=0:
				continue
			seen[id]=true
			serial=maxi(serial,id+1)
			leases.append({"id":id,"sector":sector,"tier":tier,"remaining":remaining,"misses":clampi(int(entry.get("misses",0)),0,1),"earned":int(entry.get("earned",0)),"fee":clampi(int(entry.get("fee",roundi(float(SECTORS[sector].fee)*PRICES[tier]))),1,10000),"bad_days":clampi(int(entry.get("bad_days",entry.get("misses",0))),0,int(SECTORS[sector].term)),"credited":bool(entry.get("credited",false)),"renew":bool(entry.get("renew",false)) and int(entry.get("renew_fee",0))>0,"renew_fee":clampi(int(entry.get("renew_fee",0)),0,10000)})
