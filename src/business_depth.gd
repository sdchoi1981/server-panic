extends RefCounted
# Optional contracts: added live traffic, refundable bond on success, lost bond on failure.
# No changes to existing customer contracts or campaign balance unless a bid is accepted.
const OFFERS = [
	{"name":"Indie game launch","brief":"A studio needs spare capacity for a launch window.","load":350,"sla":95.0,"days":3,"bond":400,"reward":1100,"rep":55,"gpu":0,"regions":0},
	{"name":"Retail flash sale","brief":"A retailer needs dependable service for a promotion.","load":750,"sla":97.0,"days":4,"bond":1100,"reward":3000,"rep":65,"gpu":0,"regions":0},
	{"name":"Bank continuity audit","brief":"A bank demands high availability throughout its audit.","load":1000,"sla":99.0,"days":5,"bond":2200,"reward":5800,"rep":75,"gpu":0,"regions":0},
	{"name":"AI inference lease","brief":"An AI customer requires connected GPUs and reliable hosting.","load":1200,"sla":98.0,"days":5,"bond":3500,"reward":8500,"rep":78,"gpu":1,"regions":0},
	{"name":"International streaming","brief":"A global client requires two equipped regions and spare capacity.","load":1600,"sla":98.0,"days":7,"bond":6000,"reward":15000,"rep":85,"gpu":0,"regions":2}
]
const AWARDS = [
	{"id":"first_bid","title":"First enterprise bid","goal":"Complete one premium contract."},
	{"id":"five_bids","title":"Trusted supplier","goal":"Complete five premium contracts."},
	{"id":"all_clients","title":"Diversified portfolio","goal":"Complete every premium contract type."},
	{"id":"earnings","title":"Contract specialist","goal":"Earn $50,000 in net contract rewards."},
	{"id":"streak","title":"Reliable partner","goal":"Complete three premium contracts consecutively."},
	{"id":"century","title":"Long-term operator","goal":"Reach day 100 with positive cash."}
]
var active: int = -1
var remaining: int = 0
var next_day: int = 5
var cursor: int = 0
var completed: int = 0
var failed: int = 0
var streak: int = 0
var best_streak: int = 0
var earnings: int = 0
var types: Array[int] = []
var awards: Array[String] = []
var result: String = ""
func eligible(model) -> bool:
	return not model.startup.active() and model.scenario_id in ["","endless"] and model.scenario_state!="failed"

func offer_id(model) -> int:
	if active>=0:
		return active
	if not eligible(model) or model.day<next_day:
		return -1
	# Cycle through unlocked sectors; no RNG coupling to simulation.
	for offset in range(OFFERS.size()):
		var i: int = (cursor+offset)%OFFERS.size()
		if model.reputation>=float(OFFERS[i].rep):
			return i
	return -1

func current(model) -> Dictionary:
	var i: int = offer_id(model)
	return OFFERS[i] if i>=0 else {}

func requirements(model, item: Dictionary) -> bool:
	return int(model.online_strengths().gpu)>=int(item.gpu) and model.equipped_regions()>=int(item.regions)

func can_accept(model) -> bool:
	var item: Dictionary = current(model)
	return eligible(model) and active<0 and not item.is_empty() and model.cash>=int(item.bond) and requirements(model,item)

func accept(model) -> bool:
	if not can_accept(model):
		return false
	var i: int = offer_id(model)
	var item: Dictionary = OFFERS[i]
	model.cash-=int(item.bond)
	active=i
	remaining=int(item.days)
	result=""
	return true

func skip(model) -> bool:
	if active>=0 or offer_id(model)<0:
		return false
	cursor=(offer_id(model)+1)%OFFERS.size()
	next_day=model.day+2
	result=""
	return true

func extra_demand() -> float:
	return float(OFFERS[active].load) if active>=0 else 0.0

func settle(model) -> void:
	if not eligible(model):
		return
	if active>=0:
		var item: Dictionary = OFFERS[active]
		if model.uptime<float(item.sla) or not requirements(model,item) or model.cash<0:
			failed+=1
			streak=0
			earnings-=int(item.bond)
			result="Premium contract failed · Bond forfeited"
			finish(model)
		else:
			remaining-=1
			if remaining<=0:
				model.cash+=int(item.bond)+int(item.reward)
				earnings+=int(item.reward)
				completed+=1
				streak+=1
				best_streak=maxi(best_streak,streak)
				if not active in types:
					types.append(active)
				result="Premium contract completed · Bond returned"
				finish(model)
	update_awards(model)

func finish(model) -> void:
	cursor=(active+1)%OFFERS.size()
	active=-1
	remaining=0
	next_day=model.day+3
	model.log_event(result)

func update_awards(model) -> void:
	var ready := [completed>=1,completed>=5,types.size()==OFFERS.size(),earnings>=50000,best_streak>=3,model.day>=100 and model.cash>0]
	for i in range(AWARDS.size()):
		var id: String = str(AWARDS[i].id)
		if ready[i] and not id in awards:
			awards.append(id)

func snapshot() -> Dictionary:
	return {"active":active,"remaining":remaining,"next_day":next_day,"cursor":cursor,"completed":completed,"failed":failed,"streak":streak,"best_streak":best_streak,"earnings":earnings,"types":types.duplicate(),"awards":awards.duplicate(),"result":result}

func restore(data) -> void:
	if not data is Dictionary:
		return
	active=clampi(int(data.get("active",-1)),-1,OFFERS.size()-1)
	remaining=clampi(int(data.get("remaining",0)),0,int(OFFERS[active].days) if active>=0 else 0)
	if remaining==0:
		active=-1
	next_day=maxi(1,int(data.get("next_day",5)))
	cursor=clampi(int(data.get("cursor",0)),0,OFFERS.size()-1)
	completed=maxi(0,int(data.get("completed",0)))
	failed=maxi(0,int(data.get("failed",0)))
	streak=clampi(int(data.get("streak",0)),0,completed)
	best_streak=clampi(int(data.get("best_streak",0)),streak,completed)
	earnings=int(data.get("earnings",0))
	result=str(data.get("result",""))
	types.clear()
	var saved_types = data.get("types",[])
	if saved_types is Array:
		for entry in saved_types:
			var id: int = int(entry)
			if id>=0 and id<OFFERS.size() and not id in types:
				types.append(id)
	awards.clear()
	var saved_awards = data.get("awards",[])
	if saved_awards is Array:
		for item in AWARDS:
			if str(item.id) in saved_awards:
				awards.append(str(item.id))

static func campaign_medal(finish_day: int, deadline: int, uptime: float, profit: int) -> int:
	if deadline<=0 or finish_day<=0 or finish_day>deadline:
		return 0
	if finish_day<=ceili(deadline*0.75) and uptime>=99.0 and profit>0:
		return 3
	if finish_day<=ceili(deadline*0.90) and uptime>=95.0:
		return 2
	return 1
