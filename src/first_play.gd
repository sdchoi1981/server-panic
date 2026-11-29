extends RefCounted
# Guided actions use the same purchase, wiring, staffing and tender APIs as manual play.
const TARGETS=[["generator",1],["cooler",1],["server",2],["database",2],["network",2]]
const STEPS=8

static func allowed(model) -> bool:
	return model.scenario_id in ["","endless"] and model.strategy.customer_driven and model.scenario_state=="active"

static func free_cell(model) -> Vector2i:
	for y in range(model.grid_size):
		for x in range(model.grid_size):
			var cell:=Vector2i(x,y)
			if not model.layout.has(model.cell_id(cell)) and model.equipment_allowed(cell) and model.furniture_at(cell)<0:
				return cell
	return Vector2i(-1,-1)

static func install(model,key: String) -> bool:
	var cell:=free_cell(model)
	if not model.buy_at(key,cell):
		return false
	if key in model.NETWORK_KEYS:
		for id in model.layout:
			if model.layout[id]=="network" and id!=model.cell_id(cell) and not id in model.isolated and not id in model.infected:
				model.connect_at(cell,model.parse_cell(id))
				break
	return true

static func connect_devices(model) -> int:
	var roots: Array=[]
	for id in model.layout:
		if model.layout[id]=="network" and not id in model.isolated and not id in model.infected:
			roots.append(id)
	if roots.is_empty():
		return 0
	var added:=0
	for id in model.layout:
		if model.is_network_device(id) and not id in model.infected and not id in model.isolated:
			if model.connect_at(model.parse_cell(str(roots[0])),model.parse_cell(str(id))):
				added+=1
	return added

static func next(model) -> Dictionary:
	if not allowed(model):
		return {"kind":"done","step":STEPS,"cost":0,"key":"","ready":false}
	if model.customer_market.won>0 and model.customer_market.total_net>0:
		return {"kind":"done","step":STEPS,"cost":0,"key":"","ready":true}
	if model.cyber_active():
		return {"kind":"incident","step":6,"cost":0,"key":"","ready":true}
	for i in range(TARGETS.size()):
		var key: String=TARGETS[i][0]
		if int(model.equipment[key])<int(TARGETS[i][1]):
			return {"kind":"build","step":i,"cost":int(model.EQUIPMENT[key].cost),"key":key,"ready":model.can_buy(key) and model.valid_cell(free_cell(model))}
	if model.staff.is_empty():
		return {"kind":"hire","step":5,"cost":600,"key":"","ready":model.cash>=600}
	var online: Dictionary=model.online_counts()
	if int(online.server)<2 or int(online.database)<2 or int(online.network)<2:
		return {"kind":"wire","step":5,"cost":0,"key":"","ready":true}
	if model.customer_market.won==0:
		var q: Dictionary=model.customer_market.quote(model,0)
		if q.is_empty():
			return {"kind":"day","step":6,"cost":0,"key":"","ready":true}
		if not q.wins:
			return {"kind":"review","step":6,"cost":0,"key":"","ready":true}
		return {"kind":"bid","step":6,"cost":0,"key":"","ready":true}
	return {"kind":"day","step":7,"cost":0,"key":"","ready":true}

static func perform(model,step: Dictionary) -> bool:
	if not allowed(model) or not step.get("ready",false):
		return false
	match str(step.kind):
		"build": return install(model,str(step.key))
		"hire": return model.hire_staff()
		"wire": return connect_devices(model)>0
		"bid":
			var q: Dictionary=model.customer_market.quote(model,0)
			return not q.is_empty() and q.wins and model.customer_market.bid(model,0)
	return false
