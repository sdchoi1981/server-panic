extends RefCounted
# Enterprise economics are opt-in, leaving the original campaign balance intact.
const DEVICES = ["gpu","liquid","storage"]
const SERVICES = {
	"vm":{"name":"Virtual machines","units":450,"base":850,"sla":99.0},
	"db":{"name":"Managed database","units":650,"base":1300,"sla":99.0},
	"object":{"name":"Object storage","units":350,"base":700,"sla":98.0},
	"kube":{"name":"Kubernetes","units":800,"base":1600,"sla":99.0},
	"training":{"name":"AI training","units":700,"base":2100,"sla":95.0},
	"inference":{"name":"AI inference","units":500,"base":1600,"sla":99.0},
	"rental":{"name":"GPU rental","units":600,"base":1800,"sla":95.0}
}
const REGIONS = ["Europe","Asia Pacific","North America"]
const RIVALS = ["Nimbus","Atlas Cloud","Orion Systems"]
const MODULES = {
	"server":{"name":"Compute rack","cost":1800,"upkeep":85,"compute":900,"power":1800,"heat":1600,"supply":0,"cooling":0},
	"gpu":{"name":"GPU rack","cost":4800,"upkeep":230,"compute":0,"power":3200,"heat":3000,"supply":0,"cooling":0},
	"storage":{"name":"Storage array","cost":2800,"upkeep":85,"compute":0,"power":1100,"heat":1000,"supply":0,"cooling":0},
	"database":{"name":"Database","cost":2200,"upkeep":100,"compute":0,"power":1400,"heat":1300,"supply":0,"cooling":0},
	"generator":{"name":"Generator","cost":2800,"upkeep":110,"compute":0,"power":0,"heat":0,"supply":6000,"cooling":0},
	"liquid":{"name":"Liquid cooling","cost":3200,"upkeep":100,"compute":0,"power":500,"heat":0,"supply":0,"cooling":9000},
	"firewall":{"name":"Firewall / WAF","cost":1700,"upkeep":90,"compute":0,"power":450,"heat":400,"supply":0,"cooling":0},
	"ups":{"name":"UPS","cost":1600,"upkeep":40,"compute":0,"power":100,"heat":100,"supply":0,"cooling":0},
	"suppression":{"name":"Fire suppression","cost":1800,"upkeep":55,"compute":0,"power":100,"heat":0,"supply":0,"cooling":0}
}
var site_layouts: Dictionary = {}
var rival_firms: Array = [
	{"cash":24000,"capacity":5400,"price":1.0,"quality":98.0,"profit":0},
	{"cash":18000,"capacity":4200,"price":0.85,"quality":96.0,"profit":0},
	{"cash":20000,"capacity":3500,"price":1.25,"quality":99.0,"profit":0}
]
var regional_loss: int = 0
var plans: Dictionary = {}
var sites: Dictionary = {}
var routing: String = "Active-active"
var remote_incident: String = ""
var remote_days: int = 0
var remote_event: String = ""
var share: float = 0.0
var rival_weights: Array = [45.0,33.0,22.0]
var last_revenue: int = 0
var last_cost: int = 0
var last_sla: float = 100.0
var last_served: int = 0
var service_results: Dictionary = {}
var lifetime_profit: int = 0
var business_days: int = 0
var profitable_business_days: int = 0
var milestones: Array[String] = []
var hr_enabled: bool = false
var benefits: bool = false
var shifts: bool = false
var fatigue: float = 0.0
var morale: float = 80.0

func enabled() -> bool:
	return not plans.is_empty() or not sites.is_empty() or hr_enabled

func set_plan(key: String, tier: int) -> bool:
	if not SERVICES.has(key) or tier<0 or tier>3:
		return false
	if tier==0:
		plans.erase(key)
	else:
		plans[key] = tier
	return true

func site_cost(region: String) -> int:
	return 14000 if not sites.has(region) else 7000+int(sites[region])*2000

func can_expand(region: String) -> bool:
	return region in REGIONS and int(sites.get(region,0))<3

func expand_site(region: String) -> bool:
	if not can_expand(region):
		return false
	sites[region] = int(sites.get(region,0))+1
	if not site_layouts.has(region):
		site_layouts[region] = {}
	return true

func site_capacity(exclude: String = "") -> float:
	var total := 0.0
	for region in sites:
		if region!=exclude:
			total += region_stats(str(region)).capacity
	return total

func hr_day(staff_count: int) -> void:
	if not hr_enabled:
		return
	var workload: float = float(plans.size()+sites.size())/maxf(1.0,staff_count)
	fatigue = clampf(fatigue+workload*5.0-(7.0 if shifts else 2.0),0.0,100.0)
	morale = clampf(morale+(2.0 if benefits else -0.5)-fatigue/100.0,20.0,100.0)

func hr_cost(staff_count: int) -> int:
	return staff_count*((40 if benefits else 0)+(35 if shifts else 0)) if hr_enabled else 0

func tick(model, online: Dictionary, local_outage: bool = false) -> Dictionary:
	service_results.clear()
	if not enabled():
		last_revenue = 0
		last_cost = 0
		last_served = 0
		last_sla = 100.0
		return {"revenue":0,"cost":0}
	hr_day(model.staff.size())
	if remote_days<=0 and not sites.is_empty() and model.day%9==0:
		var names: Array = sites.keys()
		names.sort()
		remote_incident = str(names[model.rng.randi_range(0,names.size()-1)])
		remote_event = ["Network outage","Cooling failure","Regional disaster","Facility fire","Insider breach"][model.rng.randi_range(0,4)]
		var protection: Dictionary = region_stats(remote_incident)
		remote_days = 1 if (remote_event=="Facility fire" and int(protection.suppression)>0) or (remote_event=="Insider breach" and int(protection.firewall)>0) else 2
		regional_loss = 1800 if remote_event in ["Facility fire","Insider breach"] and remote_days==2 else 250
		model.log_event("Regional incident: "+remote_incident+" / "+remote_event)
	var local_free: float = maxf(0.0,model.capacity()-model.traffic)
	# Remote sites supply a shared service pool; DR is only brought online during an outage.
	var outage: bool = remote_days>0 or model.incident_days>0 or local_outage
	var excluded: String = remote_incident if remote_days>0 else ""
	var remote_free: float = 0.0
	for region in sites:
		if region!=excluded:
			remote_free+=float(region_stats(str(region)).capacity)*model.strategy.regional_capacity(str(region))
	if routing=="Disaster recovery" and not outage:
		remote_free = 0.0
	var shared: float = local_free+remote_free
	var remote_enabled: bool = routing!="Disaster recovery" or outage
	var gpu_free: float = maxf(0.0,int(online.get("gpu",0))*1200.0*model.power_factor()*model.thermal_factor()*model.strategy.gpu_multiplier()-model.customer_market.reserved_gpu())
	var local_factor: float = model.power_factor()*model.thermal_factor()
	var storage_free: float = int(online.get("storage",0))*900.0*local_factor
	var db_free: float = int(online.get("database",0))*500.0*local_factor
	if remote_enabled:
		for region in sites:
			if region!=excluded:
				var rs: Dictionary = region_stats(str(region))
				gpu_free += float(rs.gpu)
				storage_free += float(rs.storage)
				db_free += float(rs.db)
	var workload_factor: float = clampf(1.0-fatigue*0.002+(morale-80.0)*0.002,0.65,1.04) if hr_enabled else 1.0
	var revenue := 0
	var cost := hr_cost(model.staff.size())+regional_loss
	regional_loss = 0
	for region in sites:
		cost += int(sites[region])*360+int(region_stats(str(region)).upkeep)+model.strategy.regional_cost(str(region),int(sites[region]))
	var served := 0.0
	var total_demand := 0.0
	for key in SERVICES:
		if not plans.has(key):
			continue
		var item: Dictionary = SERVICES[key]
		var tier: int = int(plans[key])
		var price_factor: float = [0.0,0.8,1.0,1.35][tier]
		var demand_factor: float = [0.0,1.25,1.0,0.70][tier]
		var price_pressure: float = clampf(1.0+(average_rival_price()-1.0)*0.35,0.8,1.15)
		var requested: float = float(item.units)*demand_factor*(0.7+model.reputation/150.0)*price_pressure*model.strategy.cloud_access_factor(model)
		var available: float = minf(shared,shared*workload_factor)
		if key in ["training","inference","rental"]:
			available = minf(available,gpu_free)
		elif key=="object":
			available = minf(available,storage_free)
		elif key=="db":
			available = minf(available,db_free)
		var supplied: float = minf(requested,maxf(0.0,available))
		shared = maxf(0.0,shared-supplied)
		if key in ["training","inference","rental"]:
			gpu_free -= supplied
		elif key=="object":
			storage_free -= supplied
		elif key=="db":
			db_free -= supplied
		var sla: float = supplied/maxf(1.0,requested)*100.0
		var product_revenue: int = roundi(float(item.base)*price_factor*supplied/maxf(1.0,float(item.units))*model.strategy.service_margin(str(key)))
		revenue += product_revenue
		service_results[key] = {"served":roundi(supplied),"demand":roundi(requested),"revenue":product_revenue,"sla":sla}
		if sla<float(item.sla):
			cost += roundi(float(item.base)*(1.0-sla/100.0)*0.35)
		cost += 45
		total_demand += requested
		served += supplied
	last_sla = 100.0 if total_demand<=0 else served/total_demand*100.0
	last_served = roundi(served)
	var target: float = minf(75.0,served/90.0)*last_sla/100.0
	share = lerpf(share,target,0.18)
	simulate_rivals(model)
	last_revenue = revenue
	last_cost = cost
	business_days += 1
	lifetime_profit += revenue-cost
	if revenue>cost:
		profitable_business_days += 1
	update_milestones(model)
	if remote_days>0:
		remote_days -= 1
		if remote_days==0:
			remote_incident = ""
			remote_event = ""
	return {"revenue":revenue,"cost":cost}

func snapshot() -> Dictionary:
	return {"plans":plans.duplicate(),"sites":sites.duplicate(),"site_layouts":site_layouts.duplicate(true),"rival_firms":rival_firms.duplicate(true),"regional_loss":regional_loss,"routing":routing,"remote_incident":remote_incident,"remote_days":remote_days,"remote_event":remote_event,"share":share,"rival_weights":rival_weights.duplicate(),"last_revenue":last_revenue,"last_cost":last_cost,"last_sla":last_sla,"last_served":last_served,"service_results":service_results.duplicate(true),"lifetime_profit":lifetime_profit,"business_days":business_days,"profitable_business_days":profitable_business_days,"milestones":milestones.duplicate(),"hr_enabled":hr_enabled,"benefits":benefits,"shifts":shifts,"fatigue":fatigue,"morale":morale}

func restore(data) -> void:
	if not data is Dictionary:
		return
	var p = data.get("plans",{})
	if p is Dictionary:
		for key in p:
			if SERVICES.has(key):
				set_plan(str(key),clampi(int(p[key]),0,3))
	var regions = data.get("sites",{})
	if regions is Dictionary:
		for key in regions:
			if key in REGIONS and int(regions[key])>0:
				sites[key] = clampi(int(regions[key]),1,3)
	var layouts = data.get("site_layouts",{})
	for region in sites:
		site_layouts[region] = {}
		if layouts is Dictionary and layouts.get(region,{}) is Dictionary:
			for cell in layouts.get(region,{}):
				var pos: String = str(cell)
				var item: String = str(layouts[region][cell])
				if pos.is_valid_int() and str(int(pos))==pos and int(pos)>=0 and int(pos)<region_slots(str(region)) and MODULES.has(item):
					site_layouts[region][pos] = item
	var firms = data.get("rival_firms",[])
	if firms is Array and firms.size()==3:
		for i in range(3):
			if firms[i] is Dictionary:
				rival_firms[i] = {"cash":clampi(int(firms[i].get("cash",20000)),0,100000000),"capacity":clampi(int(firms[i].get("capacity",4000)),1800,50000),"price":clampf(float(firms[i].get("price",1.0)),0.7,1.4),"quality":clampf(float(firms[i].get("quality",98)),85,100),"profit":int(firms[i].get("profit",0))}
	regional_loss = clampi(int(data.get("regional_loss",0)),0,1800)
	routing = str(data.get("routing","Active-active"))
	if not routing in ["Active-active","Disaster recovery"]:
		routing = "Active-active"
	remote_incident = str(data.get("remote_incident",""))
	remote_days = clampi(int(data.get("remote_days",0)),0,2) if sites.has(remote_incident) else 0
	remote_event = str(data.get("remote_event","")) if remote_days>0 else ""
	if remote_days==0:
		remote_incident = ""
	share = clampf(float(data.get("share",0)),0,100)
	var saved_weights = data.get("rival_weights",[])
	if saved_weights is Array and saved_weights.size()==3:
		for i in range(3):
			rival_weights[i] = clampf(float(saved_weights[i]),10.0,65.0)
	last_revenue = maxi(0,int(data.get("last_revenue",0)))
	last_cost = maxi(0,int(data.get("last_cost",0)))
	last_sla = clampf(float(data.get("last_sla",100)),0,100)
	last_served = maxi(0,int(data.get("last_served",0)))
	lifetime_profit = int(data.get("lifetime_profit",0))
	business_days = maxi(0,int(data.get("business_days",0)))
	profitable_business_days = clampi(int(data.get("profitable_business_days",0)),0,business_days)
	var saved_milestones = data.get("milestones",[])
	if saved_milestones is Array:
		for key in saved_milestones:
			if key in ["first_profit","regional_network","year_one","market_leader"] and not key in milestones:
				milestones.append(str(key))
	var results = data.get("service_results",{})
	if results is Dictionary:
		for key in results:
			var value = results[key]
			if SERVICES.has(key) and value is Dictionary and value.has_all(["served","demand","revenue","sla"]):
				service_results[key] = {"served":maxi(0,int(value.served)),"demand":maxi(0,int(value.demand)),"revenue":maxi(0,int(value.revenue)),"sla":clampf(float(value.sla),0.0,100.0)}
	hr_enabled = bool(data.get("hr_enabled",false))
	benefits = bool(data.get("benefits",false))
	shifts = bool(data.get("shifts",false))
	fatigue = clampf(float(data.get("fatigue",0)),0,100)
	morale = clampf(float(data.get("morale",80)),20,100)

func rival_share(index: int) -> float:
	var total: float = float(rival_weights[0])+float(rival_weights[1])+float(rival_weights[2])
	return (100.0-share)*float(rival_weights[clampi(index,0,2)])/maxf(1.0,total)

# Each region owns a separate modular floor plan. The purchased facility provides
# base infrastructure; optional modules draw from its own power and cooling.
func region_slots(region: String) -> int:
	return int(sites.get(region,0))*8

func region_stats(region: String) -> Dictionary:
	var level: int = int(sites.get(region,0))
	var result: Dictionary = {"capacity":0.0,"gpu":0.0,"storage":0.0,"db":0.0,"power":0,"supply":level*8000,"heat":0,"cooling":level*6000,"upkeep":0,"ups":0,"firewall":0,"suppression":0}
	var compute: float = 0.0
	var layout: Dictionary = site_layouts.get(region,{})
	for cell in layout:
		var key: String = str(layout[cell])
		var item: Dictionary = MODULES[key]
		result.power += int(item.power)
		result.supply += int(item.supply)
		result.heat += int(item.heat)
		result.cooling += int(item.cooling)
		result.upkeep += int(item.upkeep)
		compute += float(item.compute)
		match key:
			"gpu": result.gpu += 1200.0
			"storage": result.storage += 900.0
			"database": result.db += 500.0
			"ups": result.ups += 1
			"firewall": result.firewall += 1
			"suppression": result.suppression += 1
	var factor: float = minf(1.0,minf(float(result.supply)/maxf(1.0,float(result.power)),float(result.cooling)/maxf(1.0,float(result.heat))))
	result.capacity = level*1800.0+compute*factor
	result.gpu *= factor
	result.storage *= factor
	result.db *= factor
	return result

func can_place(region: String, cell: int, key: String) -> bool:
	return sites.has(region) and cell>=0 and cell<region_slots(region) and MODULES.has(key) and not site_layouts.get(region,{}).has(str(cell))

func place(region: String, cell: int, key: String) -> bool:
	if not can_place(region,cell,key):
		return false
	site_layouts[region][str(cell)] = key
	return true

func remove(region: String, cell: int) -> String:
	if not site_layouts.has(region) or not site_layouts[region].has(str(cell)):
		return ""
	var key: String = str(site_layouts[region][str(cell)])
	site_layouts[region].erase(str(cell))
	return key

func average_rival_price() -> float:
	var sum := 0.0
	for firm in rival_firms:
		sum += float(firm.price)
	return sum/3.0

func simulate_rivals(model) -> void:
	for i in range(rival_firms.size()):
		var firm: Dictionary = rival_firms[i]
		var demand: float = 1800.0+rival_share(i)*85.0+minf(12000.0,float(model.day)*5.0)
		var reserved: float=model.market_economy.rival_reserved(i)
		var sold: float = minf(maxf(0.0,float(firm.capacity)-reserved),demand/float(firm.price))
		firm.profit = roundi(sold*float(firm.price)*0.7-float(firm.capacity)*0.23)
		firm.cash = clampi(int(firm.cash)+int(firm.profit),0,100000000)
		if int(firm.cash)>=12000 and sold+reserved>float(firm.capacity)*0.85 and int(firm.capacity)<50000:
			firm.cash -= 8000
			firm.capacity = mini(50000,int(firm.capacity)+1800)
		elif sold+reserved<float(firm.capacity)*0.6:
			firm.price = clampf(float(firm.price)-0.03,0.7,1.4)
		elif sold+reserved>=float(firm.capacity)*0.95:
			firm.price = clampf(float(firm.price)+0.02,0.7,1.4)
		if int(firm.cash)>=6000 and float(firm.quality)<98.5:
			firm.cash -= 2500
			firm.quality = minf(100.0,float(firm.quality)+1.0)
		rival_weights[i] = clampf(sold/100.0*float(firm.quality)/100.0,10.0,65.0)

func update_milestones(model) -> void:
	var checks: Dictionary = {"first_profit":profitable_business_days>=10,"regional_network":sites.size()==3 and site_capacity()>=9000.0,"year_one":profitable_business_days>=365,"market_leader":share>=35.0}
	for key in checks:
		if checks[key] and not key in milestones:
			milestones.append(key)
			model.log_event("Enterprise milestone: "+key)
