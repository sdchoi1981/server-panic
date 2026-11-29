extends SceneTree
const Game=preload("res://main.tscn")
func check(ok: bool,msg: String) -> bool:
	if not ok:
		push_error("Customer first FAIL: "+msg)
		quit(1)
	return ok
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	var game=Game.instantiate()
	game.qa_mode=true
	root.add_child(game)
	await process_frame
	game.new_difficulty="Standard"
	game.locale="en"
	game.show_title()
	var options: Control=game.title_layer.find_child("TitleAdvanced",true,false) as Control
	var primary: Button=game.title_layer.find_child("PrimaryNewGame",true,false) as Button
	if not check(options!=null and not options.visible and primary!=null,"simple title"):
		return
	primary.pressed.emit()
	game.sim.rng.seed=42
	if not check(game.sim.startup.stage==0 and game.stats["TRAFFIC"].text=="0" and game.metric_titles["TRAFFIC"].text=="CUSTOMERS","new founder displays customer count"):
		return
	game.founder_name.text="Customer Test"
	game.founder_buttons[0].pressed.emit()
	if not check(game.sim.startup.stage==1 and game.founder_offer.text.contains("$720") and game.founder_offer.text.contains("$1000"),"real customer order before buying"):
		return
	if not check(game.founder_portrait.texture!=null and game.founder_offer_card.visible and not game.founder_details.visible,"visible customer card with collapsed details"):
		return
	game.founder_details_toggle.pressed.emit()
	if not check(game.founder_details.visible,"technical details still accessible"):
		return
	game.founder_details_toggle.pressed.emit()
	game.pulse_action.pressed.emit()
	if not check(game.map_view.delivery_pulses.size()==3 and game.celebration.visible,"kit delivery feedback"):
		return
	if not check(game.sim.startup.first_ready(game.sim) and game.founder_checklist.text.contains("✓"),"one-click order preparation"):
		return
	var before: int=game.sim.cash
	game.pulse_action.pressed.emit()
	if not check(game.sim.startup.stage==2 and game.sim.cash==before+1000 and game.stats["TRAFFIC"].text=="1","actual contract payment and customer count"):
		return
	if not check(game.celebration.visible and game.celebration.text.contains("+$1000"),"real first contract celebration"):
		return
	game.toggle_running()
	if not check(game.running,"live time available during safe founder stage"):
		return
	game._process(12.0)
	if not check(game.sim.startup.stage==3 and not game.running,"time pauses at decision"):
		return
	game.founder_buttons[1].pressed.emit()
	game.advance()
	game.advance()
	if not check(game.sim.startup.stage==4,"launch resolved"):
		return
	game.pulse_action.pressed.emit()
	game.founder_upgrade.pressed.emit()
	if not check(game.sim.startup.stage==5 and not game.sim.staff.is_empty() and game.founder_offer.text.contains("$1500"),"larger order with actual employee and payment"):
		return
	game.founder_buttons[0].pressed.emit()
	if not check(game.sim.startup.stage==6 and game.stats["TRAFFIC"].text=="2","second customer"):
		return
	for i in range(3):
		game.pulse_action.pressed.emit()
	if not check(game.sim.startup.stage==7 and game.sim.customer_market.enabled,"graduation into existing market"):
		return
	if not check(game.celebration.text.contains("+$2200"),"real graduation feedback"):
		return
	game.founder_buttons[1].pressed.emit()
	if not check(game.current_sidebar=="Rooms","workplace furnishing shortcut"):
		return
	game.new_game("",true)
	if not check(not game.sim.startup.enabled and game.metric_titles["TRAFFIC"].text=="TRAFFIC","sandbox original HUD"):
		return
	game.queue_free()
	await process_frame
	print("RC50 customer-first controls passed")
	quit(0)
