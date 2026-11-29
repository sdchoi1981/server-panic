extends SceneTree
const Simulation=preload("res://src/simulation.gd")
const FirstPlay=preload("res://src/first_play.gd")
const L10N=preload("res://src/localization.gd")
func check(ok: bool,message: String) -> bool:
	if not ok:
		push_error("First play FAIL: "+message)
		quit(1)
	return ok

func _initialize() -> void:
	if not check(L10N.detect_locale("ko_KR")=="ko" and L10N.detect_locale("ko-KR")=="ko" and L10N.detect_locale("ja_JP")=="ja" and L10N.detect_locale("zh_CN")=="zh_CN" and L10N.detect_locale("en_US")=="en","system language selection"):
		return
	for key in ["First time? Start guided tutorial","First customer tutorial · %d/%d","Install & connect $%d","Hire employee $600","Accept first bid","Advance one day","First customer revenue received!"]:
		for lang in ["ko","ja","zh_CN"]:
			if not check(L10N.phrase(key,lang)!=key,"localized first-play key "+key+" "+lang):
				return
	var m=Simulation.new()
	m.rng.seed=42
	m.configure_difficulty("Relaxed")
	m.strategy.activate(m)
	m.market_economy.activate(m)
	m.customer_market.activate(m)
	m.strategy.enable_customer_growth(m)
	m.guided_first_play=true
	var initial: int=m.cash
	for i in range(12):
		var step: Dictionary=FirstPlay.next(m)
		if step.kind=="done":
			break
		if step.kind=="day":
			m.tick()
		else:
			var prior: int=m.cash
			if not check(FirstPlay.perform(m,step),"execute real action "+str(step)):
				return
			if not check(m.cash==prior-int(step.cost),"real action pays exact cost"):
				return
	if not check(FirstPlay.next(m).kind=="done" and m.customer_market.won==1 and m.customer_market.total_net>0 and m.cash<initial and m.staff.size()==1,"first customer revenue earned with real budget and one employee"):
		return
	var restored=Simulation.new()
	if not check(restored.restore(JSON.parse_string(JSON.stringify(m.snapshot(),"",false,true))) and restored.guided_first_play and FirstPlay.next(restored).kind=="done","save preserves tutorial and payment"):
		return
	var campaign=Simulation.new()
	campaign.start_scenario("c1")
	if not check(not FirstPlay.allowed(campaign),"finite campaign unchanged"):
		return
	print("RC46 first-play tutorial reached real customer payment and locale checks passed.")
	quit(0)
