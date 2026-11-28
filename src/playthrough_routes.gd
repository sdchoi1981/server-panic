extends RefCounted

# Shared deterministic routes used by CI and the actual rendered gameplay recorder.
static func build_to(model, targets: Dictionary) -> bool:
	for key in targets:
		while int(model.equipment[key])<int(targets[key]):
			var cell: Vector2i = free_equipment_cell(model)
			if not model.buy_at(str(key),cell):
				return false
			if model.is_network_device(model.cell_id(cell)):
				for id in model.layout:
					if id!=model.cell_id(cell) and model.layout[id]=="network":
						if not model.connect_at(model.parse_cell(str(id)),cell):
							return false
						break
	return true

static func hire_research(model) -> bool:
	for i in range(2):
		if not model.hire_staff():
			return false
		if not model.assign_staff(int(model.staff.back().id),"Research"):
			return false
	return true

static func prepare(model, id: String) -> bool:
	match id:
		"c1","budget":
			# Expansion reward is available only when building the larger facility.
			if id=="c1":
				if not model.expand() or not model.claim_mission(0):
					return false
			while model.cash<7100 and model.day<10 and model.scenario_state=="active":
				model.tick()
			return build_to(model,{"server":2,"database":2,"network":2,"cooler":1}) and model.sign_contract(1) and (id!="c1" or hire_role(model,"Operations"))
		"c2","sla":
			return build_to(model,{"server":3,"database":3,"network":3,"cooler":3,"generator":1}) and model.sign_contract(2)
		"c3","power":
			return build_to(model,{"generator":2,"ups":1})
		"c4","ransom":
			return build_to(model,{"generator":1,"backup":2,"security":2}) and (id!="c4" or (hire_role(model,"Security") and room(model,"SOC")))
		"c5":
			return hire_research(model) and room(model,"Office") and model.start_research("compute")
		"c6":
			return build_to(model,{"server":6,"database":6,"network":5}) and model.sign_contract(3) and hire_role(model,"Operations") and hire_role(model,"Security") and hire_role(model,"Research") and room(model,"SOC")
		"ddos":
			return build_to(model,{"ddos":3})
	return false

static func respond_day(model, id: String) -> bool:
	if id in ["c4","ransom"]:
		if not model.infected.is_empty():
			model.respond("restore")
		elif model.cyber_active() and model.response_guard==0:
			model.respond("contain")
	elif id=="ddos" and model.cyber_active() and model.response_guard==0:
		model.respond("mitigate")
	elif id=="c2" and model.scenario_event_started and model.incident_days==0:
		if model.cash>15000:
			build_to(model,{"server":4,"database":4,"network":3,"generator":2,"cooler":4})
	elif id=="c5":
		if int(model.tech.compute)>=1 and int(model.tech.cooling)==0 and model.research_job.is_empty():
			if not model.start_research("cooling"):
				return false
		if model.cash>17000 and model.equipment.gpu==0:
			build_to(model,{"server":4,"database":4,"network":3,"generator":3,"liquid":1,"gpu":1})
		if model.equipment.gpu>0:
			model.enterprise.set_plan("training",2)
	elif id=="c6":
		develop_cloud(model)
	return true

static func maintain(model) -> void:
	if model.wear>25 and model.cash>1000:
		model.repair_facility()
	if not model.infected.is_empty():
		model.respond("restore")
	if model.cash>20000 and model.research_level<3:
		model.research_defense()
	if model.cash>22000 and model.equipment.ddos<3:
		build_to(model,{"ddos":int(model.equipment.ddos)+1})
	if model.cash>24000 and model.equipment.ips<3:
		build_to(model,{"ips":int(model.equipment.ips)+1})
	if model.cash>26000 and model.equipment.backup<2:
		build_to(model,{"backup":int(model.equipment.backup)+1})
	if model.cash>30000 and model.equipment.generator<6:
		build_to(model,{"generator":int(model.equipment.generator)+1})
	if model.cash>35000 and model.equipment.cooler<8:
		build_to(model,{"cooler":int(model.equipment.cooler)+1})
	if model.cash>50000 and model.enterprise.sites.is_empty():
		model.buy_region("Europe")
		model.enterprise.set_plan("vm",2)
	if model.cash>70000 and model.enterprise.sites.size()==1:
		model.buy_region("Asia Pacific")
		model.enterprise.set_plan("kube",2)
	if model.cash>90000 and model.enterprise.sites.size()==2:
		model.buy_region("North America")
	if model.cash>120000 and model.enterprise.sites.size()==3:
		for region in model.enterprise.sites:
			if int(model.enterprise.sites[region])<2:
				model.buy_region(region)
	if model.cash>140000 and model.enterprise.sites.size()==3 and not model.enterprise.site_layouts["Europe"].has("0"):
		model.build_region_module("Europe",0,"gpu")
		model.enterprise.set_plan("training",2)

static func grow_endless(model) -> void:
	# Use actual cash, contracts and building APIs. No forced state.
	if model.cash>14000 and model.grid_size<9:
		model.expand()
	if model.cash>14000 and model.equipment.server<6:
		build_to(model,{"server":int(model.equipment.server)+1})
	if model.cash>14000 and model.equipment.database<6:
		build_to(model,{"database":int(model.equipment.database)+1})
	if model.cash>14000 and model.equipment.network<5:
		build_to(model,{"network":int(model.equipment.network)+1})
	if model.cash>10000 and model.power_factor()<0.99 and model.equipment.generator<6:
		build_to(model,{"generator":int(model.equipment.generator)+1})
	if model.cash>10000 and model.thermal_factor()<0.99 and model.equipment.cooler<8:
		build_to(model,{"cooler":int(model.equipment.cooler)+1})
	if model.capacity()>=4200.0 and model.reputation>=75:
		model.sign_contract(3)
	if model.cash>9000 and model.staff.size()<2:
		model.hire_staff()
		if model.staff.size()==2:
			model.assign_staff(int(model.staff.back().id),"Security")
			model.automation=true
	maintain(model)
	if model.day>=30 and model.cash>60000:
		if model.grid_size<10:
			model.expand()
		room(model,"Office")
		room(model,"SOC")
		if model.staff.size()<4:
			hire_role(model,"Research")
		if model.equipment.gpu==0:
			build_to(model,{"gpu":1,"liquid":1})
		model.enterprise.set_plan("inference",2)
	if model.day>=100 and model.cash>120000:
		if model.grid_size<12:
			model.expand()
		room(model,"Break")
		build_to(model,{"server":8,"database":8,"network":7,"liquid":2,"gpu":2,"storage":1})
		if model.staff.size()<6:
			hire_role(model,"Operations")
		for region in model.enterprise.sites:
			if int(model.enterprise.sites[region])<3:
				model.buy_region(region)
			if not model.enterprise.site_layouts[region].has("4"):
				model.build_region_module(region,4,"server")
			for cell in [1,2,3]:
				if not model.enterprise.site_layouts[region].has(str(cell)):
					model.build_region_module(region,cell,["server","liquid","generator"][cell-1])
		model.enterprise.set_plan("object",2)
	if model.day>=200 and model.cash>200000:
		build_to(model,{"server":10,"database":10,"network":8,"gpu":3,"liquid":3,"storage":2})
		model.enterprise.set_plan("rental",2)

static func free_equipment_cell(model) -> Vector2i:
	for y in range(model.grid_size):
		for x in range(model.grid_size):
			var cell := Vector2i(x,y)
			if not model.layout.has(model.cell_id(cell)) and model.equipment_allowed(cell):
				return cell
	return Vector2i(-1,-1)

static func room(model, kind: String) -> bool:
	if model.has_room_kind(kind):
		return true
	for y in range(model.grid_size-2,-1,-1):
		for x in range(model.grid_size-2,-1,-1):
			var a := Vector2i(x,y)
			if model.construct_room(a,a+Vector2i.ONE,kind):
				return true
	return false

static func hire_role(model, role: String) -> bool:
	return model.hire_staff() and model.assign_staff(int(model.staff.back().id),role)

static func develop_cloud(model) -> void:
	for region in ["Europe","Asia Pacific"]:
		if not model.enterprise.sites.has(region) and model.cash>18000:
			model.buy_region(region)
		if model.enterprise.sites.has(region) and not model.enterprise.site_layouts[region].has("0") and model.cash>4000:
			model.build_region_module(region,0,"server")
	if not model.enterprise.sites.is_empty():
		model.enterprise.set_plan("vm",2)
		model.enterprise.set_plan("kube",2)
