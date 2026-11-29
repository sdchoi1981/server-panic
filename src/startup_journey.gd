extends RefCounted
# A self-contained founder journey using real facilities, contracts, daily settlement and staff.
const TITLES=["Found your company","Build the first service","First paying customer","Launch-day traffic spike","Hire your first employee","Compete for a retailer","Prove profitable operations","Regional provider unlocked"]
const RENT=[{"name":"Garage lease","deposit":800,"daily":65,"grid":5},{"name":"Small suite lease","deposit":1800,"daily":110,"grid":6}]
const BID_FACTORS=[0.85,1.0,1.20]
var enabled: bool=false
var stage: int=0
var company: String="My Data Center"
var lease: int=-1
var launch_choice: int=-1
var launch_days: int=0
var launch_good: int=0
var bid_deadline: int=0
var bid_attempts: int=0
var bid_tier: int=-1
var profitable_days: int=0
var result: String=""
var graduated_day: int=0

func active() -> bool:
	return enabled and stage<7

func start(model) -> bool:
	if enabled or model.day!=1 or not model.scenario_id.is_empty():
		return false
	enabled=true
	stage=0
	model.contracts.clear()
	for key in model.EQUIPMENT:
		model.equipment[key]=0
	model.rebuild_layout()
	model.links.clear()
	model.traffic=0.0
	model.tutorial_skipped=true
	model.logs.clear()
	model.log_event("Founder journey started.")
	return true

func rent(model,index: int,requested_name: String) -> bool:
	if not active() or stage!=0 or index<0 or index>=RENT.size() or model.cash<int(RENT[index].deposit):
		return false
	var clean: String=requested_name.strip_edges().replace("\n"," ").replace("\r"," ").substr(0,32)
	company=clean if not clean.is_empty() else "My Data Center"
	lease=index
	model.cash-=int(RENT[index].deposit)
	model.grid_size=int(RENT[index].grid)
	stage=1
	result="Your company is open. Build a service before the first day."
	return true

func rent_daily() -> int:
	return int(RENT[lease].daily) if enabled and lease>=0 else 0

func allowed_equipment(key: String) -> bool:
	if not active():
		return true
	if stage==0:
		return false
	if stage<=2:
		return key in ["server","database","network","cooler"]
	if stage<=4:
		return key in ["server","database","network","cooler","generator","ups","switch","cache"]
	return key in ["server","database","network","cooler","generator","ups","switch","cache","firewall","backup","balancer","router"]

func kit_cost(model) -> int:
	var cost: int=0
	for key in ["server","database","network"]:
		if int(model.equipment[key])==0:
			cost+=int(model.EQUIPMENT[key].cost)
	return cost

func build_kit(model) -> bool:
	if not active() or stage!=1 or model.cash<kit_cost(model):
		return false
	for key in ["server","database","network"]:
		if int(model.equipment[key])==0 and not model.buy(key):
			return false
	wire(model)
	return true

func wire(model) -> int:
	if not active() or stage==0:
		return 0
	var roots: Array=[]
	for id in model.layout:
		if model.layout[id]=="network" and not id in model.isolated and not id in model.infected:
			roots.append(id)
	if roots.is_empty():
		return 0
	var added: int=0
	for id in model.layout:
		if model.is_network_device(id) and id!=roots[0] and model.connect_at(model.parse_cell(roots[0]),model.parse_cell(id)):
			added+=1
	return added

func first_ready(model) -> bool:
	return active() and stage==1 and model.capacity()>=403.0 and model.power_factor()>=0.99 and model.thermal_factor()>=0.99

func first_contract(model) -> bool:
	if not first_ready(model):
		return false
	model.contracts.append(0)
	model.cash+=1000
	model.traffic=model.demand()
	stage=2
	result="First contract signed! $1000 setup payment received."
	model.log_event("Startup first customer signed.")
	return true

func choose_launch(model,index: int) -> bool:
	if not active() or stage!=3 or launch_choice!=-1 or index not in [0,1]:
		return false
	if index==1:
		if model.cash<450:
			return false
		model.cash-=450
	launch_choice=index
	launch_days=0
	launch_good=0
	model.incident="Traffic surge"
	model.incident_days=2
	result="Launch in progress. Watch uptime and capacity."
	return true

func can_advance(model) -> bool:
	if not active():
		return true
	return stage in [2,5,6] or (stage==3 and launch_choice>=0)

func launch_multiplier() -> float:
	return 1.25 if active() and stage==3 and launch_choice==1 else 3.0

func hire(model) -> bool:
	if not active() or stage!=4:
		return false
	if model.staff.is_empty() and not model.hire_staff():
		return false
	stage=5
	bid_deadline=model.day+5
	result="Your first employee is ready. Prepare the retailer tender."
	return true

func quote(model,tier: int) -> Dictionary:
	if tier<0 or tier>=BID_FACTORS.size():
		return {}
	var load: float=float(model.demand())+650.0
	var required: float=load*1.15
	var coverage: float=clampf(model.capacity()/required,0.0,1.0)
	var score: int=roundi(coverage*55.0+model.reputation*0.30+model.uptime*0.15+(1.0-float(BID_FACTORS[tier]))*70.0)
	var threshold: int=maxi(72,89-bid_attempts*4)
	var fee: int=roundi(1300.0*float(BID_FACTORS[tier]))
	var eligible: bool=active() and stage==5 and model.day<=bid_deadline and model.capacity()>=required*0.90 and model.staff.size()>0 and model.cash>=0
	return {"fee":fee,"peak":roundi(required),"eligible":eligible,"score":score,"threshold":threshold,"wins":eligible and score>=threshold,"net":fee+model.income()-model.upkeep()}

func bid(model,tier: int) -> bool:
	var q: Dictionary=quote(model,tier)
	if q.is_empty() or not q.eligible:
		return false
	if q.wins:
		model.contracts.append(1)
		bid_tier=tier
		model.cash+=1500
		model.traffic=model.demand()
		stage=6
		result="Retailer contract won! $1500 installation payment."
	else:
		bid_attempts+=1
		bid_deadline=model.day+5
		result="Rival won the tender. Improve capacity or offer a lower price."
	return true

func fee_adjustment(model) -> int:
	return roundi(1300.0*float(BID_FACTORS[bid_tier]))-1300 if enabled and bid_tier>=0 and 1 in model.contracts else 0

func after_day(model) -> void:
	if not active():
		return
	match stage:
		2:
			stage=3
			result="Launch alert! Decide how to handle two days of extra traffic."
		3:
			launch_days+=1
			if model.uptime>=95.0:
				launch_good+=1
			if launch_days>=2:
				# Failure remains a costly lesson, not a tutorial dead end.
				var reward: int=700 if launch_good==2 else 0
				model.cash+=reward
				stage=4
				result="Launch succeeded! $700 performance bonus." if reward>0 else "Launch missed SLA. No bonus; improve before the next tender."
		5:
			if model.day>bid_deadline:
				bid_attempts+=1
				bid_deadline=model.day+5
				result="Tender expired. A new retailer opportunity is available."
		6:
			profitable_days=profitable_days+1 if model.daily_profit>0 and model.uptime>=95.0 else 0
			if profitable_days>=3:
				stage=7
				graduated_day=model.day
				model.cash+=2200
				result="Regional provider unlocked! $2200 growth grant."
				model.strategy.activate(model)
				model.customer_market.activate(model)
				model.market_economy.activate(model)
				model.strategy.customer_driven=true

func snapshot() -> Dictionary:
	return {"enabled":enabled,"stage":stage,"company":company,"lease":lease,"launch_choice":launch_choice,"launch_days":launch_days,"launch_good":launch_good,"bid_deadline":bid_deadline,"bid_attempts":bid_attempts,"bid_tier":bid_tier,"profitable_days":profitable_days,"result":result,"graduated_day":graduated_day}

func restore(data) -> void:
	if not data is Dictionary or not bool(data.get("enabled",false)):
		return
	enabled=true
	stage=clampi(int(data.get("stage",0)),0,7)
	company=str(data.get("company","My Data Center")).substr(0,32)
	lease=clampi(int(data.get("lease",-1)),-1,1)
	launch_choice=clampi(int(data.get("launch_choice",-1)),-1,1)
	launch_days=clampi(int(data.get("launch_days",0)),0,2)
	launch_good=clampi(int(data.get("launch_good",0)),0,2)
	bid_deadline=maxi(0,int(data.get("bid_deadline",0)))
	bid_attempts=maxi(0,int(data.get("bid_attempts",0)))
	bid_tier=clampi(int(data.get("bid_tier",-1)),-1,2)
	profitable_days=clampi(int(data.get("profitable_days",0)),0,3)
	result=str(data.get("result","")).substr(0,200)
	graduated_day=maxi(0,int(data.get("graduated_day",0)))

func upgrade_cost(model) -> int:
	var cost: int=0
	for key in {"server":2,"database":2,"network":1,"cooler":1}:
		var target: int={"server":2,"database":2,"network":1,"cooler":1}[key]
		cost+=maxi(0,target-int(model.equipment[key]))*int(model.EQUIPMENT[key].cost)
	return cost

func upgrade(model) -> bool:
	if not active() or stage not in [3,5,6] or model.cash<upgrade_cost(model):
		return false
	var targets: Dictionary={"server":2,"database":2,"network":1,"cooler":1}
	var needed: int=0
	for key in targets:
		needed+=maxi(0,int(targets[key])-int(model.equipment[key]))
	var cells: Array[Vector2i]=[]
	for y in range(model.grid_size):
		for x in range(model.grid_size):
			var cell:=Vector2i(x,y)
			if not model.layout.has(model.cell_id(cell)) and model.equipment_allowed(cell):
				cells.append(cell)
	if cells.size()<needed:
		return false
	for key in targets:
		while int(model.equipment[key])<int(targets[key]):
			if not model.buy_at(key,cells.pop_front()):
				return false
	wire(model)
	return true
