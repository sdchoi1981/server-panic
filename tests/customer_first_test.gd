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
	if not check(game.company_banner.text.contains("Lv.1") and game.audio.sounds.has("promotion") and game.audio.sounds.has("contract") and game.audio.sounds.has("upgrade"),"company identity and distinct original effects"):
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
	game.set_shop_hover("server")
	if not check(game.equipment_detail_bar.text.contains("$%d" % int(game.sim.EQUIPMENT["server"].cost)) and game.equipment_detail_bar.text.contains(game.t(str(game.sim.EQUIPMENT["server"].name))),"equipment benefits and real purchase price"):
		return
	game.clear_shop_hover("server")
	game.pulse_action.pressed.emit()
	if not check(game.map_view.delivery_pulses.size()==3 and game.celebration.visible,"kit delivery feedback"):
		return
	if not check(game.sim.startup.first_ready(game.sim) and game.founder_checklist.text.contains("✓"),"one-click order preparation"):
		return
	var before: int=game.sim.cash
	game.pulse_action.pressed.emit()
	if not check(game.sim.startup.stage==2 and game.sim.cash==before+1000 and game.stats["TRAFFIC"].text=="1","actual contract payment and customer count"):
		return
	if not check(game.celebration.visible and game.celebration_plate.visible and game.celebration.text.contains("+$1000") and game.map_view.celebration_start>=0.0,"real first contract celebration"):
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
	if not check(game.business_rank_meter.visible and game.business_rank_label.text.contains("7×7"),"next growth goals after graduation"):
		return
	if not check(game.business_rank_claim.visible and game.business_rank_claim.disabled,"promotion unavailable before meeting goals"):
		return
	game.new_game("",true)
	if not check(not game.sim.startup.enabled and game.metric_titles["TRAFFIC"].text=="TRAFFIC","sandbox original HUD"):
		return
	game.sim.grid_size=7
	game.sim.cash=10000
	var corner:=Vector2i(4,4)
	if not check(game.sim.construct_room(corner,Vector2i(5,5),"Office"),"build office"):
		return
	var slot: Vector2i=corner
	if not check(game.sim.furniture_at(slot)==0 and not game.sim.walkable(slot),"original desk slot"):
		return
	game.open_sidebar("Rooms")
	game.furniture_buttons[3].pressed.emit()
	if not check(game.map_view.furnishing_choice==3,"actual shop selects plant"):
		return
	var cash_before: int=game.sim.cash
	if not check(game.sim.buy_furniture(slot,3) and game.sim.cash==cash_before-90 and game.sim.furniture_at(slot)==3 and not game.sim.walkable(slot),"paid replacement with same footprint"):
		return
	if not check(not game.sim.buy_furniture(slot,3) and not game.sim.buy_furniture(Vector2i(5,4),3) and game.sim.cash==cash_before-90,"no duplicate charge or blocked aisle"):
		return
	var saved: Dictionary=game.sim.snapshot()
	var restored=game.sim.get_script().new()
	if not check(restored.restore(saved) and restored.furniture_at(slot)==3 and restored.furniture_choices.size()==1,"furniture survives save and load"):
		return
	if not check(restored.demolish_room(slot) and restored.furniture_choices.is_empty(),"demolition removes customization"):
		return
	game.queue_free()
	await process_frame
	print("RC52 customer-first and furniture controls passed")
	quit(0)
