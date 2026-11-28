extends RefCounted
const OFFERS = [
	{"name":"Launch day hosting","brief":"A local studio needs extra hosting capacity for its launch.","days":3,"capacity":1100,"sla":95.0,"reward":1400},
	{"name":"Retail weekend","brief":"A retailer asks for guaranteed service through a busy weekend.","days":3,"capacity":1800,"sla":98.0,"reward":2400},
	{"name":"AI research sprint","brief":"A research team needs dependable GPU infrastructure.","days":4,"capacity":2400,"sla":98.0,"reward":3600}
]
var index: int = -1
var remaining: int = 0
var active: bool = false
var completed: int = 0
var next_day: int = 7
var last_result: String = ""
func eligible(model) -> bool:
	return model.scenario_id in ["","endless"] and model.scenario_state!="failed"
func current() -> Dictionary:
	return OFFERS[index] if index>=0 and index<OFFERS.size() else {}
func accept(model) -> bool:
	if not eligible(model) or index<0 or active:
		return false
	active=true
	remaining=int(current().days)
	last_result=""
	return true
func dismiss(model) -> void:
	if active:
		last_result="Opportunity withdrawn"
	index=-1
	active=false
	remaining=0
	next_day=model.day+7
func tick(model) -> void:
	if not eligible(model):
		return
	if index<0 and model.day>=next_day:
		index=0 if model.capacity()<1800 else (1 if model.equipment.gpu==0 else 2)
		remaining=3
		last_result=""
		model.log_event("New customer opportunity!")
		return
	if index<0:
		return
	var offer: Dictionary = current()
	remaining-=1
	if active and (model.capacity()<float(offer.capacity) or model.uptime<float(offer.sla) or (index==2 and int(model.online_counts().gpu)<1)):
		dismiss(model)
		last_result="Opportunity missed"
		model.log_event("Customer opportunity missed.")
	elif remaining<=0:
		if active:
			model.cash+=int(offer.reward)
			completed+=1
			model.log_event("Customer opportunity complete: $%d." % int(offer.reward))
			dismiss(model)
			last_result="Opportunity completed"
		else:
			dismiss(model)
func snapshot() -> Dictionary:
	return {"index":index,"remaining":remaining,"active":active,"completed":completed,"next_day":next_day,"last_result":last_result}
func restore(data) -> void:
	if not data is Dictionary:
		return
	index=clampi(int(data.get("index",-1)),-1,OFFERS.size()-1)
	remaining=clampi(int(data.get("remaining",0)),0,4)
	active=bool(data.get("active",false)) and index>=0 and remaining>0
	completed=maxi(0,int(data.get("completed",0)))
	next_day=maxi(1,int(data.get("next_day",7)))
	last_result=str(data.get("last_result",""))
	if remaining<=0:
		index=-1
