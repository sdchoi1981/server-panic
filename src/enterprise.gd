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
	return true

func site_capacity(exclude: String = "") -> float:
	var total := 0.0
	for region in sites:
		if region!=exclude:
			total += int(sites[region])*1800.0
	return total

func hr_day(staff_count: int) -> void:
	if not hr_enabled:
		return
	var workload: float = float(plans.size()+sites.size())/maxf(1.0,staff_count)
	fatigue = clampf(fatigue+workload*5.0-(7.0 if shifts else 2.0),0.0,100.0)
	morale = clampf(morale+(2.0 if benefits else -0.5)-fatigue/100.0,20.0,100.0)

func hr_cost(staff_count: int) -> int:
	return staff_count*((40 if benefits else 0)+(35 if shifts else 0)) if hr_enabled else 0

func tick(model, online: Dictionary) -> Dictionary:
	if not enabled():
		last_revenue = 0
		last_cost = 0
		return {"revenue":0,"cost":0}
	hr_day(model.staff.size())
	if remote_days<=0 and not sites.is_empty() and model.day%9==0:
		var names: Array = sites.keys()
		names.sort()
		remote_incident = str(names[model.rng.randi_range(0,names.size()-1)])
		remote_event = ["Network outage","Cooling failure","Regional disaster"][model.rng.randi_range(0,2)]
		remote_days = 2
		model.log_event("Regional incident: "+remote_incident+" / "+remote_event)
	var local_free: float = maxf(0.0,model.capacity()-model.traffic)
	# Remote sites supply a shared service pool; DR is only brought online during an outage.
	var outage: bool = remote_days>0 or model.incident_days>0
	var remote_free: float = site_capacity(remote_incident if remote_days>0 else "")
	if routing=="Disaster recovery" and not outage:
		remote_free = 0.0
	var shared: float = local_free+remote_free
	var gpu_free: float = int(online.get("gpu",0))*1200.0*model.power_factor()*model.thermal_factor()
	var storage_free: float = int(online.get("storage",0))*900.0
	var db_free: float = int(online.get("database",0))*500.0
	var workload_factor: float = clampf(1.0-fatigue*0.002+(morale-80.0)*0.002,0.65,1.04) if hr_enabled else 1.0
	var revenue := 0
	var cost := hr_cost(model.staff.size())
	for region in sites:
		cost += int(sites[region])*360
	var served := 0.0
	var total_demand := 0.0
	for key in SERVICES:
		if not plans.has(key):
			continue
		var item: Dictionary = SERVICES[key]
		var tier: int = int(plans[key])
		var price_factor: float = [0.0,0.8,1.0,1.35][tier]
		var demand_factor: float = [0.0,1.25,1.0,0.70][tier]
		var requested: float = float(item.units)*demand_factor*(0.7+model.reputation/150.0)
		var available: float = shared*workload_factor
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
		revenue += roundi(float(item.base)*price_factor*supplied/maxf(1.0,float(item.units)))
		if sla<float(item.sla):
			cost += roundi(float(item.base)*(1.0-sla/100.0)*0.35)
		cost += 45
		total_demand += requested
		served += supplied
	last_sla = 100.0 if total_demand<=0 else served/total_demand*100.0
	last_served = roundi(served)
	var target: float = minf(75.0,served/90.0+float(sites.size())*3.0)*last_sla/100.0
	share = lerpf(share,target,0.18)
	for i in range(rival_weights.size()):
		rival_weights[i] = clampf(float(rival_weights[i])+model.rng.randf_range(-1.4,1.4),10.0,65.0)
	last_revenue = revenue
	last_cost = cost
	if remote_days>0:
		remote_days -= 1
		if remote_days==0:
			remote_incident = ""
			remote_event = ""
	return {"revenue":revenue,"cost":cost}

func snapshot() -> Dictionary:
	return {"plans":plans.duplicate(),"sites":sites.duplicate(),"routing":routing,"remote_incident":remote_incident,"remote_days":remote_days,"remote_event":remote_event,"share":share,"rival_weights":rival_weights.duplicate(),"last_revenue":last_revenue,"last_cost":last_cost,"last_sla":last_sla,"last_served":last_served,"hr_enabled":hr_enabled,"benefits":benefits,"shifts":shifts,"fatigue":fatigue,"morale":morale}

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
	hr_enabled = bool(data.get("hr_enabled",false))
	benefits = bool(data.get("benefits",false))
	shifts = bool(data.get("shifts",false))
	fatigue = clampf(float(data.get("fatigue",0)),0,100)
	morale = clampf(float(data.get("morale",80)),20,100)

func rival_share(index: int) -> float:
	var total: float = float(rival_weights[0])+float(rival_weights[1])+float(rival_weights[2])
	return (100.0-share)*float(rival_weights[clampi(index,0,2)])/maxf(1.0,total)
