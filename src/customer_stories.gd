extends RefCounted
# Optional customer requests after founder graduation. All payments are real.
const STORIES=[
	{"title":"Indie game launch","brief":"A small game studio needs extra hosting for its weekend launch.","load":180,"reward":1200,"sla":95.0},
	{"title":"Shopping festival","brief":"An online shop expects a rush of orders during its sale.","load":350,"reward":2000,"sla":97.0},
	{"title":"Banking service trial","brief":"A finance client wants a reliable trial before expanding its service.","load":450,"reward":3000,"sla":99.0},
	{"title":"AI product premiere","brief":"An AI company is preparing a public demonstration.","load":600,"reward":3600,"sla":98.0}
]
const DAYS=2
var lease_id: int=-1
var sector: int=0
var offered_day: int=0
var choice: int=-1
var started_day: int=0
var remaining: int=0
var last_seen: int=-1
var next_day: int=0
var successes: int=0
var failures: int=0
var declined: int=0
var last_result: String=""
var last_reward: int=0
var last_tick_day: int=0

func allowed(model) -> bool:
	return model.startup.enabled and not model.startup.active() and model.scenario_id.is_empty() and model.customer_market.enabled and model.scenario_state=="active"

func pending() -> bool:
	return lease_id>=0 and choice<0

func active() -> bool:
	return lease_id>=0 and choice>=0

func current() -> Dictionary:
	return STORIES[sector] if lease_id>=0 else {}

func quote(plan: int) -> Dictionary:
	if lease_id<0 or plan not in [0,1]:
		return {}
	var item: Dictionary=STORIES[sector]
	return {"cost":roundi(float(item.reward)*0.30) if plan==0 else 0,"load":roundi(float(item.load)*0.40) if plan==0 else int(item.load),"reward":roundi(float(item.reward)*0.65) if plan==0 else int(item.reward),"sla":float(item.sla)}

func lease_exists(model) -> bool:
	for lease in model.customer_market.leases:
		if int(lease.id)==lease_id and int(lease.sector)==sector:
			return true
	return false

func choose(model,plan: int) -> bool:
	if not allowed(model) or not pending() or not lease_exists(model) or model.day>offered_day+2:
		return false
	var q: Dictionary=quote(plan)
	if q.is_empty() or model.cash<int(q.cost):
		return false
	model.cash-=int(q.cost)
	choice=plan
	started_day=model.day
	remaining=DAYS
	last_result=""
	last_reward=0
	return true

func finish(model) -> void:
	lease_id=-1
	choice=-1
	remaining=0
	next_day=model.day+2

func decline(model) -> bool:
	if not pending() or not allowed(model):
		return false
	declined+=1
	last_result="Customer request declined"
	last_reward=0
	finish(model)
	return true

func extra_demand() -> float:
	return float(quote(choice).load) if active() else 0.0

func tick(model) -> int:
	if not allowed(model):
		return 0
	if active():
		if model.day<=started_day or model.day<=last_tick_day:
			return 0
		last_tick_day=model.day
		var q: Dictionary=quote(choice)
		if not lease_exists(model) or model.uptime<float(q.sla) or not model.customer_market.requirements(model,model.customer_market.SECTORS[sector],false):
			failures+=1
			last_result="Customer event missed its target"
			last_reward=0
			finish(model)
			return 0
		remaining-=1
		if remaining<=0:
			successes+=1
			last_result="Customer event completed!"
			last_reward=int(q.reward)
			finish(model)
			return last_reward
		return 0
	if pending():
		if not lease_exists(model) or model.day>offered_day+2:
			declined+=1
			last_result="Customer request expired"
			last_reward=0
			finish(model)
		return 0
	if model.day>=next_day:
		for lease in model.customer_market.leases:
			if int(lease.id)>last_seen and int(lease.remaining)>=4:
				lease_id=int(lease.id)
				last_seen=lease_id
				sector=int(lease.sector)
				offered_day=model.day
				last_result=""
				last_reward=0
				break
	return 0

func snapshot() -> Dictionary:
	return {"lease_id":lease_id,"sector":sector,"offered_day":offered_day,"choice":choice,"started_day":started_day,"remaining":remaining,"last_seen":last_seen,"next_day":next_day,"successes":successes,"failures":failures,"declined":declined,"last_result":last_result,"last_reward":last_reward,"last_tick_day":last_tick_day}

func restore(data) -> void:
	if not data is Dictionary:
		return
	lease_id=maxi(-1,int(data.get("lease_id",-1)))
	sector=clampi(int(data.get("sector",0)),0,STORIES.size()-1)
	offered_day=maxi(0,int(data.get("offered_day",0)))
	choice=clampi(int(data.get("choice",-1)),-1,1)
	started_day=maxi(0,int(data.get("started_day",0)))
	remaining=clampi(int(data.get("remaining",0)),0,DAYS)
	last_seen=maxi(lease_id,int(data.get("last_seen",-1)))
	next_day=maxi(0,int(data.get("next_day",0)))
	successes=maxi(0,int(data.get("successes",0)))
	failures=maxi(0,int(data.get("failures",0)))
	declined=maxi(0,int(data.get("declined",0)))
	last_result=str(data.get("last_result","")).substr(0,100)
	last_reward=clampi(int(data.get("last_reward",0)),0,3600)
	last_tick_day=maxi(0,int(data.get("last_tick_day",started_day)))
	if lease_id<0 or (choice>=0 and remaining==0):
		lease_id=-1
		choice=-1
		remaining=0
