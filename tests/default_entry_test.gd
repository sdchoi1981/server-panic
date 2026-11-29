extends SceneTree
const Game=preload("res://main.tscn")
const EquipmentHelp=preload("res://src/equipment_help.gd")
const Simulation=preload("res://src/simulation.gd")
const SaveService=preload("res://src/save_service.gd")
func check(ok: bool,msg: String) -> bool:
	if not ok:
		push_error("Default entry FAIL: "+msg)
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
	game.chosen_slot=2
	game.save_slot=2
	game.show_title()
	var primary: Button=game.title_layer.find_child("PrimaryNewGame",true,false) as Button
	var sandbox: Button=game.title_layer.find_child("SandboxGame",true,false) as Button
	var campaign: Button=game.title_layer.find_child("CampaignGame",true,false) as Button
	if not check(primary!=null and sandbox!=null and campaign!=null and not primary.disabled,"three distinct entry points"):
		return
	primary.pressed.emit()
	if not check(game.sim.startup.active() and game.sim.startup.stage==0 and game.sim.layout.is_empty() and game.sim.contracts.is_empty() and game.sim.cash==12000 and game.current_sidebar=="Overview","actual default button starts an empty founder company"):
		return
	if not check(game.sim.startup.rent(game.sim,0,"Entry Test"),"lease selection"):
		return
	for key in Simulation.EQUIPMENT:
		for lang in EquipmentHelp.LANGS:
			if not check(not EquipmentHelp.description(key,lang).is_empty(),"every equipment has a localized description"):
				return
	game.locale="ko"
	game.refresh()
	if not check(game.buy_buttons["server"].tooltip_text.contains(EquipmentHelp.description("server","ko")),"localized shop help"):
		return
	game.set_shop_hover("server")
	if not check(game.build_hint.text.contains(EquipmentHelp.description("server","ko")),"hover reveals practical benefit"):
		return
	game.clear_shop_hover("server")
	for key in ["server","database","network"]:
		game.purchase(key)
		if not check(game.sim.buy(key),"manual placement of "+key):
			return
		game.map_view.built.emit()
	if not check(game.sim.startup.first_ready(game.sim) and game.sim.links.size()==2,"default auto wiring makes manually placed starter devices work"):
		return
	game.founder_auto_wire.button_pressed=false
	game.purchase("server")
	if not check(game.sim.buy("server"),"second server placement"):
		return
	game.map_view.built.emit()
	if not check(game.sim.links.size()==2,"manual wiring preference respected"):
		return
	game.founder_wire.pressed.emit()
	if not check(game.sim.links.size()==3,"manual connect action still works"):
		return
	game.locale="en"
	var original=game.sim
	game.show_title()
	game.title_continue.pressed.emit()
	if not check(game.sim==original and game.sim.startup.stage==1 and not is_instance_valid(game.title_layer),"continue preserves in-memory company"):
		return
	if not check(SaveService.write_save(game.slot_path(false,2),game.sim.snapshot()),"isolated founder save"):
		return
	game.session_started=false
	game.show_title()
	game.title_continue.pressed.emit()
	if not check(game.sim!=original and game.sim.startup.enabled and game.sim.startup.company=="Entry Test" and game.sim.startup.stage==1,"continue restores selected saved founder"):
		return
	game.show_title()
	sandbox=game.title_layer.find_child("SandboxGame",true,false) as Button
	sandbox.pressed.emit()
	if not check(not game.sim.startup.enabled and not game.sim.layout.is_empty() and game.sim.customer_market.enabled and game.sim.scenario_id.is_empty(),"sandbox remains separate"):
		return
	game.new_game("c3")
	if not check(game.sim.scenario_id=="c3" and not game.sim.startup.enabled and game.current_sidebar=="Goals","campaign routing unchanged"):
		return
	game.demo_mode=true
	game.new_game()
	if not check(game.sim.scenario_id=="c1" and not game.sim.startup.enabled,"demo remains isolated chapter"):
		return
	game.queue_free()
	await process_frame
	print("RC48 default entry and casual equipment regression passed")
	quit(0)
