extends RefCounted
# Opt-in business decisions use real operating outcomes, not scripted free cash.
# Kept out of finite campaigns to preserve their existing balance.
const DEALS = [
	{"title":"Maintenance window","brief":"A client will pay for a planned resilience upgrade. Commit to reducing wear without interrupting service.","cost":600,"reward":1800,"days":3,"sla":97.0,"condition":"maintenance"},
	{"title":"Efficiency challenge","brief":"An energy partner offers a grant if your campus maintains power and cooling headroom.","cost":800,"reward":2400,"days":4,"sla":95.0,"condition":"efficiency"},
	{"title":"Security assurance","brief":"An enterprise buyer requests a secure, incident-free hosting period with a connected firewall.","cost":1200,"reward":3600,"days":5,"sla":98.0,"condition":"security"}
]
var index: int = 0
var due_day: int = 3
var active: bool = false
var remaining: int = 0
var successes: int = 0
var failures: int = 0
var last: String = ""
var last_day: int = 0

func available(model) -> bool:
	return not model.startup.active() and model.scenario_id in ["","endless"] and model.scenario_state!="failed" and model.cash>=0

func current(model) -> Dictionary:
	return DEALS[index] if available(model) and (active or model.day>=due_day) else {}

func accept(model) -> bool:
	var item: Dictionary=current(model)
	if item.is_empty() or active or model.cash<int(item.cost):
		return false
	model.cash-=int(item.cost)
	active=true
	remaining=int(item.days)
	last_day=model.day
	last=""
	return true

func decline(model) -> bool:
	if active or current(model).is_empty():
		return false
	finish(model)
	return true

func condition_met(model, item: Dictionary) -> bool:
	match str(item.condition):
		"maintenance": return model.wear<=25.0
		"efficiency": return model.power_factor()>=0.99 and model.thermal_factor()>=0.99 and model.power_draw()<=model.power_supply()*0.90 and model.heat_output()<=model.cooling_supply()*0.90
		"security": return int(model.online_counts().firewall)>0 and model.infected.is_empty() and not model.cyber_active()
	return false

func tick(model) -> void:
	if not active or not available(model) or model.day<=last_day:
		return
	last_day=model.day
	var item: Dictionary=DEALS[index]
	if model.uptime<float(item.sla) or not condition_met(model,item):
		failures+=1
		last="Management decision failed"
		finish(model)
		return
	remaining-=1
	if remaining<=0:
		successes+=1
		model.cash+=int(item.reward)
		last="Management decision completed"
		finish(model)

func finish(model) -> void:
	active=false
	remaining=0
	due_day=model.day+4
	index=(index+1)%DEALS.size()

func snapshot() -> Dictionary:
	return {"index":index,"due_day":due_day,"active":active,"remaining":remaining,"successes":successes,"failures":failures,"last":last,"last_day":last_day}

func restore(data) -> void:
	if not data is Dictionary:
		return
	index=clampi(int(data.get("index",0)),0,DEALS.size()-1)
	due_day=maxi(1,int(data.get("due_day",3)))
	remaining=clampi(int(data.get("remaining",0)),0,int(DEALS[index].days))
	active=bool(data.get("active",false)) and remaining>0
	if not active:
		remaining=0
	successes=maxi(0,int(data.get("successes",0)))
	failures=maxi(0,int(data.get("failures",0)))
	last=str(data.get("last",""))
	last_day=maxi(0,int(data.get("last_day",0)))
