extends RefCounted
# Independent reboot rules. No dependencies on the legacy game.
const ITEMS=[
	{"name":"Compute rack","cost":1500,"upkeep":75,"power":1800,"compute":850,"cool":0,"supply":0,"color":"32c8bb","desc":"Run customer applications."},
	{"name":"Database rack","cost":2200,"upkeep":100,"power":1400,"compute":900,"cool":0,"supply":0,"color":"709de9","desc":"Keep customer data available."},
	{"name":"Network switch","cost":1000,"upkeep":40,"power":350,"compute":1200,"cool":0,"supply":0,"color":"e7bc69","desc":"Connect your customer services."},
	{"name":"Cooling unit","cost":1400,"upkeep":55,"power":700,"compute":0,"cool":6000,"supply":0,"color":"72cbe5","desc":"Prevent servers overheating."},
	{"name":"UPS backup","cost":1600,"upkeep":40,"power":100,"compute":0,"cool":0,"supply":4500,"color":"f0c15b","desc":"Keep the lights on."},
	{"name":"Firewall","cost":1700,"upkeep":90,"power":450,"compute":0,"cool":0,"supply":0,"color":"86da8c","desc":"Protect your customers."},
	{"name":"Edge cache","cost":1800,"upkeep":65,"power":800,"compute":0,"cool":0,"supply":0,"color":"709de9","desc":"Reduce database traffic."},
	{"name":"Core router","cost":2100,"upkeep":80,"power":650,"compute":0,"cool":0,"supply":0,"color":"e7bc69","desc":"Route customer connections."},
	{"name":"Load balancer","cost":2400,"upkeep":95,"power":900,"compute":0,"cool":0,"supply":0,"color":"e7bc69","desc":"Distribute requests across racks."},
	{"name":"Backup storage","cost":2300,"upkeep":75,"power":1100,"compute":0,"cool":0,"supply":0,"color":"709de9","desc":"Store recoverable customer data."},
	{"name":"GPU compute","cost":3800,"upkeep":150,"power":2800,"compute":0,"cool":0,"supply":0,"color":"32c8bb","desc":"Run AI workloads."},
	{"name":"Object storage","cost":2800,"upkeep":90,"power":1200,"compute":0,"cool":0,"supply":0,"color":"709de9","desc":"Host large customer files."},
	{"name":"Generator","cost":3200,"upkeep":110,"power":150,"compute":0,"cool":0,"supply":0,"color":"f0c15b","desc":"Provide additional power."},
	{"name":"Power distribution","cost":1900,"upkeep":50,"power":120,"compute":0,"cool":0,"supply":0,"color":"f0c15b","desc":"Increase available rack power."},
	{"name":"Liquid cooling","cost":2900,"upkeep":100,"power":900,"compute":0,"cool":0,"supply":0,"color":"72cbe5","desc":"Cool dense compute racks."},
	{"name":"Air handler","cost":2000,"upkeep":80,"power":750,"compute":0,"cool":0,"supply":0,"color":"72cbe5","desc":"Improve cold aisle cooling."},
	{"name":"DDoS protection","cost":2300,"upkeep":85,"power":600,"compute":0,"cool":0,"supply":0,"color":"86da8c","desc":"Reduce attack-related interruptions."},
	{"name":"Intrusion detection","cost":2100,"upkeep":75,"power":450,"compute":0,"cool":0,"supply":0,"color":"86da8c","desc":"Detect suspicious traffic."},
	{"name":"Security monitor","cost":2600,"upkeep":95,"power":650,"compute":0,"cool":0,"supply":0,"color":"86da8c","desc":"Monitor customer service security."},
	{"name":"AI accelerator","cost":4500,"upkeep":180,"power":3000,"compute":0,"cool":0,"supply":0,"color":"32c8bb","desc":"Increase AI processing capacity."}
]
const FAMILY=[0,1,2,3,4,5,1,2,2,1,0,1,4,4,3,3,5,5,5,0]
const CLIENTS=[
	{"name":"GarageTech","industry":"Small business / Web hosting","load":350,"fee":720,"bonus":1000,"sla":95.0},
	{"name":"CloudWave","industry":"Cloud services","load":650,"fee":1300,"bonus":1500,"sla":97.0},
	{"name":"MegaGames","industry":"Gaming & entertainment","load":1000,"fee":2100,"bonus":2200,"sla":98.0}
]
var cash:int=12000
var day:int=1
var profit:int=0
var reputation:float=55.0
var staff:int=0
var rank:int=1
var company_name:String="My Data Center Co."
var furniture:int=0
var devices:Dictionary={}
var clients:Array[int]=[]
var health:float=100.0
var size:int=6
func counts()->Array[int]:
	var result:Array[int]=[0,0,0,0,0,0]
	for item in devices.values():
		result[FAMILY[int(item.kind)]]+=int(item.level)
	return result
func capacity()->int:
	var c:Array[int]=counts()
	return int(mini(c[0]*850,mini(c[1]*900,c[2]*1200))*minf(1.0,float(supply())/maxf(1.0,power()))*minf(1.0,float(cooling())/maxf(1.0,heat())))
func power()->int:
	var result:int=0
	for item in devices.values():
		result+=int(ITEMS[int(item.kind)].power)*int(item.level)
	return result
func supply()->int:
	return 8000+counts()[4]*4500
func heat()->int:
	var c:Array[int]=counts()
	return c[0]*1600+c[1]*1300+c[2]*300+c[5]*400
func cooling()->int:
	return 4200+counts()[3]*6000
func demand()->int:
	var result:int=0
	for idx in clients:
		result+=int(CLIENTS[idx].load)
	return result
func valid(cell:Vector2i)->bool:
	return cell.x>=0 and cell.y>=0 and cell.x<size and cell.y<size and cell.y%3!=2
func place(kind:int,cell:Vector2i)->bool:
	if kind<0 or kind>=ITEMS.size() or not valid(cell) or devices.has(cell) or cash<int(ITEMS[kind].cost):
		return false
	cash-=int(ITEMS[kind].cost)
	devices[cell]={"kind":kind,"level":1}
	return true
func accept(idx:int)->bool:
	if idx<0 or idx>=CLIENTS.size() or idx in clients or capacity()<demand()+int(CLIENTS[idx].load):
		return false
	clients.append(idx)
	cash+=int(CLIENTS[idx].bonus)
	return true
func hire()->bool:
	if cash<600 or staff>=8:
		return false
	cash-=600
	staff+=1
	return true
func upgrade_cost(cell:Vector2i)->int:
	if not devices.has(cell):
		return 0
	var item:Dictionary=devices[cell]
	return int(ITEMS[int(item.kind)].cost)*int(item.level)
func upgrade(cell:Vector2i)->bool:
	if not devices.has(cell):
		return false
	var item:Dictionary=devices[cell]
	var cost:int=upgrade_cost(cell)
	if int(item.level)>=5 or cash<cost:
		return false
	cash-=cost
	item.level=int(item.level)+1
	return true
func expand()->bool:
	if size>=12 or cash<3500:
		return false
	cash-=3500
	size+=2
	return true
func advance()->void:
	day+=1
	health=minf(100.0,100.0*capacity()/maxf(1.0,demand())) if demand()>0 else 100.0
	var revenue:int=0
	for idx in clients:
		revenue+=roundi(float(CLIENTS[idx].fee)*health/100.0)
	var upkeep:int=175+staff*110
	for item in devices.values():
		upkeep+=int(ITEMS[int(item.kind)].upkeep)*int(item.level)
	profit=revenue-upkeep
	cash+=profit
	reputation=clampf(reputation+(0.65 if health>=98.0 and not clients.is_empty() else -0.5),0,100)
func promote()->bool:
	if rank>=5 or size<mini(12,6+rank*2) or clients.size()<mini(rank,3) or staff<rank or cash<0:
		return false
	cash+=2500*rank
	rank+=1
	return true

func snapshot()->Dictionary:
	var entries:Array=[]
	for cell in devices:
		entries.append({"x":cell.x,"y":cell.y,"kind":devices[cell].kind,"level":devices[cell].level})
	return {"version":1,"cash":cash,"day":day,"profit":profit,"reputation":reputation,"staff":staff,"rank":rank,"size":size,"health":health,"clients":clients.duplicate(),"devices":entries,"company_name":company_name,"furniture":furniture}
func restore(data:Dictionary)->bool:
	if int(data.get("version",0))!=1 or not data.get("devices",[]) is Array or not data.get("clients",[]) is Array:
		return false
	var new_size:int=int(data.get("size",0))
	if new_size not in [6,8,10,12]:
		return false
	var next_devices:Dictionary={}
	for entry in data.devices:
		if not entry is Dictionary:
			return false
		var cell:=Vector2i(int(entry.get("x",-1)),int(entry.get("y",-1)))
		var kind:int=int(entry.get("kind",-1))
		var level:int=int(entry.get("level",0))
		if cell.x<0 or cell.y<0 or cell.x>=new_size or cell.y>=new_size or cell.y%3==2 or kind<0 or kind>=ITEMS.size() or level<1 or level>5 or next_devices.has(cell):
			return false
		next_devices[cell]={"kind":kind,"level":level}
	var next_clients:Array[int]=[]
	for value in data.clients:
		var idx:int=int(value)
		if idx<0 or idx>=CLIENTS.size() or idx in next_clients:
			return false
		next_clients.append(idx)
	size=new_size
	devices=next_devices
	clients=next_clients
	cash=int(data.get("cash",12000))
	day=maxi(1,int(data.get("day",1)))
	profit=int(data.get("profit",0))
	reputation=clampf(float(data.get("reputation",55)),0,100)
	health=clampf(float(data.get("health",100)),0,100)
	staff=clampi(int(data.get("staff",0)),0,8)
	rank=clampi(int(data.get("rank",1)),1,5)
	company_name=str(data.get("company_name","My Data Center Co.")).left(32)
	furniture=clampi(int(data.get("furniture",0)),0,2)
	return true
func furnish()->bool:
	if cash<450 or furniture>=2:
		return false
	cash-=450
	furniture+=1
	return true
