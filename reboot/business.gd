extends RefCounted
# Independent reboot rules. No dependencies on the legacy game.
const ITEMS=[
	{"name":"Compute rack","cost":1500,"upkeep":75,"power":1800,"compute":850,"cool":0,"supply":0,"color":"32c8bb","desc":"Run customer applications."},
	{"name":"Database rack","cost":2200,"upkeep":100,"power":1400,"compute":900,"cool":0,"supply":0,"color":"709de9","desc":"Keep customer data available."},
	{"name":"Network switch","cost":1000,"upkeep":40,"power":350,"compute":1200,"cool":0,"supply":0,"color":"e7bc69","desc":"Connect your customer services."},
	{"name":"Cooling unit","cost":1400,"upkeep":55,"power":700,"compute":0,"cool":6000,"supply":0,"color":"72cbe5","desc":"Prevent servers overheating."},
	{"name":"UPS backup","cost":1600,"upkeep":40,"power":100,"compute":0,"cool":0,"supply":4500,"color":"f0c15b","desc":"Keep the lights on."},
	{"name":"Firewall","cost":1700,"upkeep":90,"power":450,"compute":0,"cool":0,"supply":0,"color":"86da8c","desc":"Protect your customers."}
]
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
var devices:Dictionary={}
var clients:Array[int]=[]
var health:float=100.0
var size:int=6
func counts()->Array[int]:
	var result:Array[int]=[0,0,0,0,0,0]
	for item in devices.values():
		result[int(item.kind)]+=int(item.level)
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
func upgrade(cell:Vector2i)->bool:
	if not devices.has(cell):
		return false
	var item:Dictionary=devices[cell]
	var cost:int=int(ITEMS[int(item.kind)].cost)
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
