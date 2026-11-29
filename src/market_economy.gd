extends RefCounted
# Optional open-ended economy: loan proceeds/principal are financing cashflow,
# interest and energy tariffs are operating expenses. No random-stream coupling.
const PHASES = [
	{"name":"Stable market","tariff":1.0,"fees":[1.0,1.0,1.0,1.0]},
	{"name":"Energy price surge","tariff":1.65,"fees":[0.95,1.05,1.10,1.15]},
	{"name":"AI investment boom","tariff":1.15,"fees":[0.90,1.05,1.05,1.35]},
	{"name":"Price war","tariff":0.85,"fees":[0.82,0.90,1.0,0.95]}
]
const PACKAGES = [
	{"name":"Working capital loan","amount":5000,"days":10,"rate":0.003},
	{"name":"Expansion loan","amount":12000,"days":20,"rate":0.004}
]
var enabled: bool=false
var loan_balance: int=0
var original: int=0
var term_left: int=0
var installment: int=0
var rate: float=0.0
var last_day: int=0
var last_interest: int=0
var last_principal: int=0
var total_interest: int=0
var total_principal: int=0
var loan_count: int=0
var rival_wins: Array[int]=[0,0,0]
var rival_lifetime_fees: Array[int]=[0,0,0]
var rival_leases: Array=[]
var rival_paid: Array[int]=[0,0,0]

func allowed(model) -> bool:
	return not model.startup.active() and model.scenario_id in ["","endless"] and model.scenario_state!="failed"

func activate(model) -> bool:
	if enabled or not allowed(model):
		return false
	enabled=true
	return true

func phase(day: int) -> Dictionary:
	return PHASES[posmod(floori(float(maxi(1,day)-1)/7.0),PHASES.size())]

func tariff(day: int) -> float:
	return float(phase(day).tariff) if enabled else 1.0

func fee_factor(day: int, sector: int) -> float:
	return float(phase(day).fees[clampi(sector,0,3)]) if enabled else 1.0

func can_borrow(model,index: int) -> bool:
	if not enabled or not allowed(model) or index<0 or index>=PACKAGES.size() or loan_balance>0 or model.cash<0 or model.reputation<45.0:
		return false
	return index==0 or (model.day>=10 and model.reputation>=65.0)

func borrow(model,index: int) -> bool:
	if not can_borrow(model,index):
		return false
	var item: Dictionary=PACKAGES[index]
	loan_balance=int(item.amount)
	original=loan_balance
	term_left=int(item.days)
	installment=ceili(float(original)/term_left)
	rate=float(item.rate)
	loan_count+=1
	last_day=model.day
	model.cash+=loan_balance
	return true

func estimated_interest() -> int:
	return ceili(float(loan_balance)*rate) if loan_balance>0 else 0

func repay(model,amount: int) -> bool:
	if not enabled or not allowed(model) or amount<=0 or loan_balance<=0:
		return false
	var paid: int=mini(amount,loan_balance)
	if model.cash<paid:
		return false
	model.cash-=paid
	loan_balance-=paid
	total_principal+=paid
	if loan_balance==0:
		term_left=0
	return true

func tick(model) -> Dictionary:
	if not enabled or not allowed(model) or model.day<=last_day:
		return {"interest":0,"principal":0}
	last_day=model.day
	last_interest=0
	last_principal=0
	if loan_balance>0:
		last_interest=estimated_interest()
		last_principal=mini(loan_balance,installment if term_left>1 else loan_balance)
		loan_balance-=last_principal
		term_left=maxi(0,term_left-1) if loan_balance>0 else 0
		total_interest+=last_interest
		total_principal+=last_principal
	return {"interest":last_interest,"principal":last_principal}

# Rival bids are based on individual existing company price, quality and capacity.
# Same offer + firm state = same quoted score. Winner receives a booked contract.
func competing_bid(model,item: Dictionary) -> Dictionary:
	var result: Dictionary={"score":int(item.threshold),"index":-1,"fee":0}
	if not enabled:
		return result
	for i in range(model.enterprise.rival_firms.size()):
		var firm: Dictionary=model.enterprise.rival_firms[i]
		if float(firm.capacity)-rival_reserved(i)<float(item.load):
			continue
		var price: float=clampf(float(firm.price),0.7,1.4)
		var fit: float=minf(1.0,(float(firm.capacity)-rival_reserved(i))/maxf(1.0,float(item.load)*1.15))
		var quality: float=float(firm.quality)
		var specialty: float=5.0 if (i==0 and item.id=="commerce") or (i==1 and item.id=="budget") or (i==2 and item.id in ["finance","ai"]) else 0.0
		var score: int=roundi(19.0+quality*0.20+fit*25.0+(1.2-price)*32.0+specialty)
		if score>=int(result.score) and (int(result.index)<0 or score>int(result.score)):
			result={"score":score,"index":i,"fee":roundi(float(item.fee)*price)}
	return result

func book_rival(result: Dictionary,item: Dictionary) -> void:
	var i: int=int(result.get("index",-1))
	if enabled and i>=0 and i<rival_wins.size():
		rival_wins[i]+=1
		rival_lifetime_fees[i]+=int(result.fee)*int(item.term)
		rival_leases.append({"firm":i,"load":int(item.load),"fee":int(result.fee),"sla":float(item.sla),"remaining":int(item.term)})

func rival_reserved(index: int) -> float:
	var total:=0.0
	for lease in rival_leases:
		if int(lease.firm)==index:
			total+=float(lease.load)
	return total

func settle_rivals(model) -> void:
	if not enabled:
		return
	for i in range(rival_leases.size()-1,-1,-1):
		var lease: Dictionary=rival_leases[i]
		var index: int=int(lease.firm)
		var firm: Dictionary=model.enterprise.rival_firms[index]
		var good: bool=float(firm.quality)>=float(lease.sla) and float(firm.capacity)>=rival_reserved(index)
		var payment: int=int(lease.fee) if good else -roundi(float(lease.fee)*0.4)
		firm.cash=clampi(int(firm.cash)+payment,0,100000000)
		firm.profit=int(firm.profit)+payment
		rival_paid[index]+=payment
		lease.remaining=int(lease.remaining)-1
		if int(lease.remaining)<=0:
			rival_leases.remove_at(i)

func snapshot() -> Dictionary:
	return {"enabled":enabled,"loan_balance":loan_balance,"original":original,"term_left":term_left,"installment":installment,"rate":rate,"last_day":last_day,"last_interest":last_interest,"last_principal":last_principal,"total_interest":total_interest,"total_principal":total_principal,"loan_count":loan_count,"rival_wins":rival_wins.duplicate(),"rival_lifetime_fees":rival_lifetime_fees.duplicate(),"rival_leases":rival_leases.duplicate(true),"rival_paid":rival_paid.duplicate()}

func restore(data) -> void:
	if not data is Dictionary:
		return
	enabled=bool(data.get("enabled",false))
	if not enabled:
		return
	loan_balance=clampi(int(data.get("loan_balance",0)),0,12000)
	original=clampi(int(data.get("original",0)),loan_balance,12000)
	term_left=clampi(int(data.get("term_left",0)),1,20) if loan_balance>0 else 0
	installment=clampi(int(data.get("installment",500)),1,12000)
	rate=clampf(float(data.get("rate",0.003)),0.003,0.004)
	last_day=maxi(0,int(data.get("last_day",0)))
	last_interest=maxi(0,int(data.get("last_interest",0)))
	last_principal=maxi(0,int(data.get("last_principal",0)))
	total_interest=maxi(0,int(data.get("total_interest",0)))
	total_principal=maxi(0,int(data.get("total_principal",0)))
	loan_count=maxi(0,int(data.get("loan_count",0)))
	for key in ["rival_wins","rival_lifetime_fees"]:
		var values=data.get(key,[])
		if values is Array and values.size()==3:
			for i in range(3):
				if key=="rival_wins":
					rival_wins[i]=maxi(0,int(values[i]))
				else:
					rival_lifetime_fees[i]=maxi(0,int(values[i]))

	var paid=data.get("rival_paid",[])
	if paid is Array and paid.size()==3:
		for i in range(3):
			rival_paid[i]=int(paid[i])
	var saved=data.get("rival_leases",[])
	if saved is Array:
		for row in saved.slice(0,60):
			if not row is Dictionary:
				continue
			var index: int=int(row.get("firm",-1))
			var remaining: int=clampi(int(row.get("remaining",0)),0,15)
			if index>=0 and index<3 and remaining>0:
				rival_leases.append({"firm":index,"load":clampi(int(row.get("load",420)),420,1250),"fee":clampi(int(row.get("fee",0)),0,10000),"sla":clampf(float(row.get("sla",95.0)),95.0,99.0),"remaining":remaining})
