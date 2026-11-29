extends RefCounted
# Founder-only permanent ranks, granted once on explicit claim.
const NAMES=["Startup","Regional data center","Enterprise data center","Cloud provider","Global data center"]
const TARGETS=[
	{"grid":7,"wins":2,"staff":3,"rep":0,"completed":0,"events":0,"gpu":0,"reward":2500},
	{"grid":9,"wins":4,"staff":4,"rep":70,"completed":2,"events":1,"gpu":0,"reward":4500},
	{"grid":11,"wins":7,"staff":5,"rep":80,"completed":4,"events":2,"gpu":1,"reward":7500},
	{"grid":12,"wins":10,"staff":6,"rep":90,"completed":6,"events":3,"gpu":2,"reward":12000}
]
var level: int=1

func allowed(model) -> bool:
	return model.startup.enabled and not model.startup.active() and model.scenario_id.is_empty() and model.scenario_state=="active"

func goals(model) -> Array:
	if not allowed(model) or level>=NAMES.size():
		return []
	var target: Dictionary=TARGETS[level-1]
	var result: Array=[]
	var values: Array=[model.grid_size,model.customer_market.won,model.staff.size(),floori(model.reputation),model.customer_market.expired,model.customer_stories.successes,model.online_strengths().gpu]
	var keys: Array=["grid","wins","staff","rep","completed","events","gpu"]
	for i in range(keys.size()):
		var need: int=int(target[keys[i]])
		if need>0:
			result.append({"key":keys[i],"value":int(values[i]),"target":need,"done":float(values[i])>=float(need)})
	return result

func ready(model) -> bool:
	var items: Array=goals(model)
	if items.is_empty() or model.cash<0:
		return false
	for item in items:
		if not item.done:
			return false
	return true

func reward() -> int:
	return int(TARGETS[level-1].reward) if level<NAMES.size() else 0

func promote(model) -> int:
	if not ready(model):
		return 0
	var amount: int=reward()
	level+=1
	model.cash+=amount
	return amount

func snapshot() -> Dictionary:
	return {"level":level}

func restore(data) -> void:
	level=clampi(int(data.get("level",1)),1,NAMES.size()) if data is Dictionary else 1
