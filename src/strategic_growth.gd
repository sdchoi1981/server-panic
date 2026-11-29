extends RefCounted
# Opt-in open-ended strategic rules; finite campaign balance and legacy saves are preserved.
const HOT = ["server","database","cache","gpu","storage"]
const PROFILES = [
	{"name":"Independent operator","brief":"Balanced operations; no specialization bonus or penalty.","compute":1.0,"power":1.0,"gpu":1.0,"security":0,"research":0},
	{"name":"Efficient hosting","brief":"12% lower power draw, 8% less general compute, weaker GPU output.","compute":0.92,"power":0.88,"gpu":0.90,"security":0,"research":0},
	{"name":"Trusted infrastructure","brief":"Two extra security skill points, 8% higher power draw.","compute":1.0,"power":1.08,"gpu":0.95,"security":2,"research":0},
	{"name":"AI specialist","brief":"25% more GPU output and faster research, 12% more power and 10% less general compute.","compute":0.90,"power":1.12,"gpu":1.25,"security":0,"research":1}
]
const STORIES = [
	{"title":"The summer heatwave","brief":"A forecast warns of unusually hot weather. Rent cooling or conserve power and accept lower throughput.","paid":"Rent cooling","free":"Reduce workload","cost":1200,"days":3,"effect":"heat"},
	{"title":"A customer's big launch","brief":"A studio needs emergency capacity. Invest in temporary compute or decline the surge.","paid":"Rent compute","free":"Decline surge","cost":900,"days":3,"effect":"launch"},
	{"title":"The security audit","brief":"A customer asks for a third-party review. Pay for hardening or rely on internal defenses.","paid":"Fund hardening","free":"Internal review","cost":1100,"days":3,"effect":"audit"}
]
const REGIONS = {"Europe":{"tariff":1.30,"capacity":1.05},"Asia Pacific":{"tariff":0.85,"capacity":0.95},"North America":{"tariff":1.0,"capacity":1.10}}
var enabled: bool=false
# Versioned opt-in: old strategic companies do not silently change economics.
var customer_driven: bool=false
var starter_rewarded: bool=false
var profile: int=0
var last_switch: int=-10
var certifications: Dictionary={}
var training: Dictionary={}
var story_index: int=0
var story_due: int=4
var pending: bool=false
var active_story: int=-1
var story_choice: int=-1
var story_remaining: int=0
var story_days_ok: int=0
var story_success: int=0
var story_fail: int=0
var story_result: String=""
var last_day: int=0
var stable_days: int=0
var total_stable: int=0
var milestones: Array[String]=[]
var _layout_hash: int=-1
var _layout_result: Dictionary={}
func allowed(model) -> bool:
	return not model.startup.active() and model.scenario_id in ["","endless"] and model.scenario_state!="failed"
func activate(model) -> bool:
	if enabled or not allowed(model):
		return false
	enabled=true
	story_due=model.day+3
	return true
func enable_customer_growth(model) -> bool:
	if not enabled or customer_driven or not allowed(model) or model.day!=1 or not model.contracts.has(0):
		return false
	customer_driven=true
	return true

func legacy_contract_allowed(index: int) -> bool:
	return not customer_driven or index==0

func cloud_access_factor(model) -> float:
	if not customer_driven:
		return 1.0
	# A growing client base earns credibility in the cloud marketplace.
	return minf(1.0,0.20+float(model.customer_market.expired)*0.20+float(model.customer_market.leases.size())*0.15)

func starter_complete(model) -> bool:
	return model.customer_market.expired>=1 and model.staff.size()>=1

func metrics(model) -> Dictionary:
	if not enabled:
		return {"heat":1.0,"power":1.0,"hotspots":0,"cooled":0,"racks":0,"cells":{}}
	var signature: int=hash([model.layout,model.grid_size])
	if signature==_layout_hash and not _layout_result.is_empty():
		return _layout_result
	_layout_hash=signature
	var cells: Dictionary={}
	var heat_sum:=0.0
	var hotspots:=0
	var cooled:=0
	var racks:=0
	for id in model.layout:
		if not model.layout[id] in HOT:
			continue
		racks+=1
		var cell: Vector2i=model.parse_cell(str(id))
		var neighbors:=0
		var near_cooling:=false
		var near_liquid:=false
		for direction in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var key: String=str(model.layout.get(model.cell_id(cell+direction),""))
			if key in HOT:
				neighbors+=1
			if key=="cooler" or key=="liquid":
				near_cooling=true
			if key=="liquid":
				near_liquid=true
		var factor: float=1.0+maxf(0.0,float(neighbors-1))*0.13-(0.19 if near_cooling else 0.0)-(0.13 if near_liquid and model.layout[id]=="gpu" else 0.0)
		factor=clampf(factor,0.68,1.45)
		heat_sum+=factor
		if factor>1.10:
			hotspots+=1
		if near_cooling:
			cooled+=1
		cells[id]=factor
	var heat: float=heat_sum/maxf(1.0,float(racks)) if racks>0 else 1.0
	_layout_result={"heat":heat,"power":clampf(1.0+(heat-1.0)*0.35,0.88,1.16),"hotspots":hotspots,"cooled":cooled,"racks":racks,"cells":cells}
	return _layout_result
func bid_bonus(sector: int) -> int:
	if not enabled or profile==0:
		return 0
	if profile==1:
		return 14 if sector==0 else (6 if sector==1 else -4)
	if profile==2:
		return 14 if sector==2 else (6 if sector==1 else -4)
	return 14 if sector==3 else (-4 if sector==0 else 0)

func facility_overhead(model) -> int:
	if not enabled:
		return 0
	# Larger facilities have higher rent, network transit and infrastructure service costs.
	return maxi(0,model.grid_size*model.grid_size-25)*9+maxi(0,model.day-30)*4

func service_margin(key: String) -> float:
	if not enabled:
		return 1.0
	match profile:
		1: return 1.18 if key in ["vm","object"] else 0.90
		2: return 1.18 if key in ["db","kube"] else 0.90
		3: return 1.22 if key in ["training","inference","rental"] else 0.88
	return 1.0

func power_multiplier(model) -> float:
	return float(metrics(model).power)*float(PROFILES[profile].power) if enabled else 1.0
func compute_multiplier() -> float:
	return float(PROFILES[profile].compute)*(0.88 if active_story==0 and story_choice==1 else (1.18 if active_story==1 and story_choice==0 else 1.0)) if enabled else 1.0
func gpu_multiplier() -> float:
	return float(PROFILES[profile].gpu) if enabled else 1.0
func heat_multiplier(model) -> float:
	return float(metrics(model).heat)*(1.12 if active_story==0 and story_choice==0 else (1.32 if active_story==0 else 1.0)) if enabled else 1.0
func story_load() -> float:
	return 300.0 if enabled and active_story==1 and story_choice==0 else 0.0
func story_revenue(model) -> int:
	return 500 if story_load()>0.0 and model.uptime>=97.0 else 0
func cooling_multiplier() -> float:
	return 1.30 if enabled and active_story==0 and story_choice==0 else 1.0
func security_bonus() -> int:
	return int(PROFILES[profile].security)+(2 if active_story==2 and story_choice==0 else 0) if enabled else 0
func research_bonus() -> int:
	return int(PROFILES[profile].research) if enabled else 0
func choose_profile(model,index: int) -> bool:
	if not enabled or not allowed(model) or index<0 or index>=PROFILES.size() or index==profile or model.day-last_switch<7 or model.cash<1000:
		return false
	model.cash-=1000
	profile=index
	last_switch=model.day
	return true
func certification(worker) -> int:
	return 1 if enabled and str(certifications.get(str(worker.id),""))==str(worker.role) else 0
func train(model,id: int) -> bool:
	if not enabled or not allowed(model) or model.cash<700 or not training.is_empty():
		return false
	for worker in model.staff:
		if int(worker.id)==id and certification(worker)==0:
			model.cash-=700
			training={"id":id,"role":str(worker.role),"left":3}
			return true
	return false
func current_story() -> Dictionary:
	return STORIES[story_index] if enabled and pending else {}
func choose_story(model,choice: int) -> bool:
	if not enabled or not pending or choice<0 or choice>1:
		return false
	var item: Dictionary=STORIES[story_index]
	if choice==0 and model.cash<int(item.cost):
		return false
	if choice==0:
		model.cash-=int(item.cost)
	active_story=story_index
	story_choice=choice
	story_remaining=int(item.days)
	story_days_ok=0
	pending=false
	story_result=""
	return true
func before_day(model) -> void:
	if not enabled:
		return
	if pending:
		choose_story(model,1)
	if not training.is_empty():
		training.left=int(training.left)-1
		if int(training.left)<=0:
			for worker in model.staff:
				if int(worker.id)==int(training.id):
					certifications[str(worker.id)]=str(training.role)
			training={}
func finish_day(model) -> void:
	if not enabled or not allowed(model) or model.day<=last_day:
		return
	last_day=model.day
	if active_story>=0:
		var good: bool=model.uptime>=97.0
		match active_story:
			0: good=good and model.thermal_factor()>=0.99
			1: good=good and (story_choice==1 or model.capacity()>=model.demand()*1.15)
			2: good=good and model.infected.is_empty() and (model.staff_skill("Security")+security_bonus()>=2)
		if good:
			story_days_ok+=1
		story_remaining-=1
		if story_remaining<=0:
			if story_days_ok>=2:
				story_success+=1
				story_result="Story objective achieved"
				model.reputation=clampf(model.reputation+2.0,0.0,100.0)
			else:
				story_fail+=1
				story_result="Story objective missed"
				model.reputation=clampf(model.reputation-2.0,0.0,100.0)
			active_story=-1
			story_choice=-1
			story_index=(story_index+1)%STORIES.size()
			story_due=model.day+5
	elif model.day>=story_due:
		pending=true
	if customer_driven and not starter_rewarded and starter_complete(model):
		starter_rewarded=true
		model.cash+=1800
		model.log_event("First customer milestone: $1800.")
	var stable: bool=model.daily_profit>0 and model.uptime>=98.0 and model.market_economy.loan_balance==0
	stable_days=stable_days+1 if stable else 0
	if stable:
		total_stable+=1
	for id in ["foundation","specialist","international","legacy"]:
		if id in milestones:
			continue
		var ready:=false
		match id:
			"foundation": ready=stable_days>=7 and model.customer_market.won>=2
			"specialist": ready=profile>0 and active_certifications(model)>=2 and story_success>=2 and model.customer_market.total_net>=15000
			"international": ready=model.equipped_regions()>=2 and model.enterprise.lifetime_profit>=50000 and model.enterprise.last_sla>=98.0
			"legacy": ready=total_stable>=90 and milestones.has("foundation") and milestones.has("specialist") and milestones.has("international") and model.cash>=100000
		if ready:
			milestones.append(id)
			model.log_event("Strategic milestone: "+id)
func regional_cost(region: String,level: int) -> int:
	return roundi(float(level)*360.0*(float(REGIONS.get(region,{"tariff":1.0}).tariff)-1.0)) if enabled else 0
func regional_capacity(region: String) -> float:
	return float(REGIONS.get(region,{"capacity":1.0}).capacity) if enabled else 1.0
func snapshot() -> Dictionary:
	return {"enabled":enabled,"customer_driven":customer_driven,"starter_rewarded":starter_rewarded,"profile":profile,"last_switch":last_switch,"certifications":certifications.duplicate(),"training":training.duplicate(),"story_index":story_index,"story_due":story_due,"pending":pending,"active_story":active_story,"story_choice":story_choice,"story_remaining":story_remaining,"story_days_ok":story_days_ok,"story_success":story_success,"story_fail":story_fail,"story_result":story_result,"last_day":last_day,"stable_days":stable_days,"total_stable":total_stable,"milestones":milestones.duplicate()}
func restore(data) -> void:
	if not data is Dictionary:
		return
	enabled=bool(data.get("enabled",false))
	if not enabled:
		return
	customer_driven=bool(data.get("customer_driven",false))
	starter_rewarded=bool(data.get("starter_rewarded",false))
	profile=clampi(int(data.get("profile",0)),0,PROFILES.size()-1)
	last_switch=int(data.get("last_switch",-10))
	var certs=data.get("certifications",{})
	if certs is Dictionary:
		for id in certs:
			if str(id).is_valid_int() and str(certs[id]) in ["Operations","Security","Research"]:
				certifications[str(id)]=str(certs[id])
	var job=data.get("training",{})
	if job is Dictionary and job.has_all(["id","role","left"]) and str(job.role) in ["Operations","Security","Research"] and int(job.left)>0:
		training={"id":int(job.id),"role":str(job.role),"left":clampi(int(job.left),1,3)}
	story_index=clampi(int(data.get("story_index",0)),0,STORIES.size()-1)
	story_due=maxi(1,int(data.get("story_due",4)))
	active_story=clampi(int(data.get("active_story",-1)),-1,STORIES.size()-1)
	story_choice=clampi(int(data.get("story_choice",-1)),-1,1)
	story_remaining=clampi(int(data.get("story_remaining",0)),0,3)
	if story_remaining==0 or story_choice<0:
		active_story=-1
		story_choice=-1
	pending=bool(data.get("pending",false)) and active_story<0
	story_days_ok=clampi(int(data.get("story_days_ok",0)),0,3)
	story_success=maxi(0,int(data.get("story_success",0)))
	story_fail=maxi(0,int(data.get("story_fail",0)))
	story_result=str(data.get("story_result",""))
	last_day=maxi(0,int(data.get("last_day",0)))
	stable_days=maxi(0,int(data.get("stable_days",0)))
	total_stable=maxi(stable_days,int(data.get("total_stable",0)))
	var saved=data.get("milestones",[])
	if saved is Array:
		for id in ["foundation","specialist","international","legacy"]:
			if id in saved:
				milestones.append(id)

func active_certifications(model) -> int:
	var total:=0
	for worker in model.staff:
		total+=certification(worker)
	return total
