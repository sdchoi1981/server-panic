extends Control

const Simulation = preload("res://src/simulation.gd")
const ConstructionMap = preload("res://src/construction_map.gd")
const SAVE_PATH = "user://server_panic_v1.json"
const INK = Color("#24445f")
const MUTED = Color("#58788e")
const GREEN = Color("#168362")
const RED = Color("#c13e52")
const AMBER = Color("#e6aa38")
const BLUE = Color("#1768a0")
var sim = Simulation.new()
var running := false
var speed := 1.0
var elapsed := 0.0
var stats: Dictionary = {}
var buy_buttons: Dictionary = {}
var contract_buttons: Dictionary = {}
var log_view: RichTextLabel
var status: Label
var map_view: ConstructionMap
var build_hint: Label
var expand_button: Button
var pause_button: Button
var load_bar: ProgressBar

func _ready() -> void:
	var theme_data := Theme.new()
	theme_data.default_font_size = 16
	theme = theme_data
	var backdrop := ColorRect.new()
	backdrop.color = Color("#bce7ed")
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 20)
	add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	margin.add_child(root)
	var header := HBoxContainer.new()
	root.add_child(header)
	var brand := label("SERVER PANIC   •   Data Center Tycoon", 28, BLUE)
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(brand)
	pause_button = action("START", toggle_running)
	header.add_child(pause_button)
	header.add_child(action("NEXT DAY", advance))
	header.add_child(action("1x / 3x", toggle_speed))
	header.add_child(action("SAVE", save_game))
	header.add_child(action("LOAD", load_game))
	header.add_child(action("NEW", new_game))
	var metrics := HBoxContainer.new()
	metrics.add_theme_constant_override("separation", 10)
	root.add_child(metrics)
	for key in ["DAY", "CASH", "DAILY PROFIT", "TRAFFIC", "AVAILABILITY", "REPUTATION"]:
		var panel := panel_box(metrics)
		panel.add_child(label(key, 13, MUTED))
		var value := label("--", 24, INK)
		panel.add_child(value)
		stats[key] = value
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 12)
	root.add_child(body)
	var left := panel_box(body)
	left.custom_minimum_size.x = 246
	(left.get_parent() as Control).size_flags_horizontal = Control.SIZE_FILL
	left.add_child(label("Build & Hire", 22, BLUE))
	left.add_child(label("Pick an item, then a floor tile.", 13, MUTED))
	for key in Simulation.EQUIPMENT:
		var item: Dictionary = Simulation.EQUIPMENT[key]
		var k: String = key
		var btn := action("", func(): purchase(k))
		btn.custom_minimum_size.y = 47
		btn.icon = ConstructionMap.ICONS[k]
		btn.add_theme_color_override("icon_normal_color", BLUE)
		btn.add_theme_color_override("icon_hover_color", BLUE)
		btn.add_theme_constant_override("icon_max_width", 32)
		btn.tooltip_text = "Daily upkeep: $%d" % item.upkeep
		left.add_child(btn)
		buy_buttons[k] = btn
	var middle := panel_box(body)
	(middle.get_parent() as Control).size_flags_stretch_ratio = 2.5
	middle.add_child(label("Your little data center", 22, BLUE))
	var tools := HBoxContainer.new()
	middle.add_child(tools)
	tools.add_child(action("MOVE", func(): map_view.select_move()))
	expand_button = action("EXPAND $3500", expand_room)
	tools.add_child(expand_button)
	tools.add_child(action("RESET VIEW", func(): map_view.reset_camera()))
	map_view = ConstructionMap.new()
	map_view.changed.connect(refresh)
	map_view.model = sim
	map_view.custom_minimum_size = Vector2(440, 300)
	map_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	middle.add_child(map_view)
	build_hint = label("", 13, MUTED)
	build_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	middle.add_child(build_hint)
	var help := label("Wheel: zoom  /  Middle drag: pan  /  Right-click: cancel", 12, MUTED)
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	middle.add_child(help)
	load_bar = ProgressBar.new()
	load_bar.custom_minimum_size.y = 16
	load_bar.show_percentage = false
	middle.add_child(load_bar)
	status = label("", 15, INK)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	middle.add_child(status)
	var right := panel_box(body)
	right.custom_minimum_size.x = 255
	(right.get_parent() as Control).size_flags_horizontal = Control.SIZE_FILL
	right.add_child(label("Client contracts", 22, BLUE))
	right.add_child(label("Grow reputation to unlock clients.", 13, MUTED))
	for i in range(Simulation.CONTRACTS.size()):
		var idx := i
		var btn := action("", func(): contract_action(idx))
		btn.custom_minimum_size.y = 57
		right.add_child(btn)
		contract_buttons[i] = btn
	right.add_child(label("Active contracts earn daily revenue. Poor service reduces payment and reputation.", 14, MUTED))
	(right.get_child(right.get_child_count() - 1) as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var bottom := panel_box(root)
	bottom.add_child(label("Company news  •  Operations log", 16, BLUE))
	log_view = RichTextLabel.new()
	log_view.custom_minimum_size.y = 75
	log_view.add_theme_color_override("default_color", INK)
	log_view.scroll_following = true
	bottom.add_child(log_view)
	refresh()
	if OS.get_cmdline_user_args().has("--capture-preview"):
		capture_preview.call_deferred()

func label(value: String, font_size: int, color: Color) -> Label:
	var node := Label.new()
	node.text = value
	node.add_theme_font_size_override("font_size", font_size)
	node.add_theme_color_override("font_color", color)
	return node

func panel_box(parent: Control) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#f8fcff")
	style.border_color = Color("#9ccbdc")
	style.set_border_width_all(2)
	style.set_corner_radius_all(16)
	style.shadow_color = Color("#416a8225")
	style.shadow_size = 4
	style.shadow_offset = Vector2(0, 3)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 9)
	panel.add_child(content)
	return content

func action(value: String, callback: Callable) -> Button:
	var btn := Button.new()
	btn.text = value
	btn.custom_minimum_size = Vector2(76, 34)
	for state in ["normal", "hover", "pressed", "disabled"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#d1f0fe") if state == "hover" else Color("#e6f4fa")
		if state == "pressed":
			style.bg_color = Color("#b7e6e6")
		if state == "disabled":
			style.bg_color = Color("#e5ebef")
		style.border_color = Color("#a3c8d8")
		style.set_border_width_all(1)
		style.set_corner_radius_all(12)
		style.content_margin_left = 9
		style.content_margin_right = 9
		btn.add_theme_stylebox_override(state, style)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		btn.add_theme_color_override(state, INK)
	btn.add_theme_color_override("font_disabled_color", Color("#7b8b98"))
	btn.pressed.connect(callback)
	return btn

func _process(delta: float) -> void:
	if running:
		elapsed += delta * speed
		if elapsed >= 3.0:
			elapsed -= 3.0
			advance()

func advance() -> void:
	if sim.cash < 0:
		return
	sim.tick()
	if sim.cash < 0:
		running = false
	refresh()

func toggle_running() -> void:
	if sim.cash >= 0:
		running = not running
	refresh()

func toggle_speed() -> void:
	speed = 3.0 if speed == 1.0 else 1.0
	sim.log_event("Simulation speed: %dx." % int(speed))
	refresh()

func purchase(key: String) -> void:
	map_view.select_build(key)

func expand_room() -> void:
	if sim.expand():
		map_view.message = "Facility expanded. More floor tiles are available."
	refresh()

func contract_action(index: int) -> void:
	if sim.contracts.has(index):
		sim.cancel_contract(index)
	else:
		sim.sign_contract(index)
	refresh()

func save_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		sim.log_event("Save failed.")
	else:
		file.store_string(JSON.stringify(sim.snapshot()))
		file.close()
		sim.log_event("Game saved.")
	refresh()

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		sim.log_event("No saved game.")
	else:
		var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if data is Dictionary and sim.restore(data):
			running = false
			elapsed = 0.0
			map_view.cancel_selection()
			map_view.reset_camera()
			sim.log_event("Game loaded.")
		else:
			sim.log_event("Invalid save.")
	refresh()

func new_game() -> void:
	sim = Simulation.new()
	map_view.model = sim
	map_view.cancel_selection()
	map_view.reset_camera()
	running = false
	elapsed = 0.0
	refresh()

func refresh() -> void:
	stats["DAY"].text = "%03d" % sim.day
	stats["CASH"].text = "$%d" % sim.cash
	stats["DAILY PROFIT"].text = "$%d" % sim.daily_profit
	stats["TRAFFIC"].text = "%d RPS" % roundi(sim.traffic)
	stats["AVAILABILITY"].text = "%.1f%%" % sim.uptime
	stats["REPUTATION"].text = "%.1f / 100" % sim.reputation
	stats["DAILY PROFIT"].add_theme_color_override("font_color", GREEN if sim.daily_profit >= 0 else RED)
	stats["AVAILABILITY"].add_theme_color_override("font_color", GREEN if sim.uptime >= 98 else RED)
	pause_button.text = "PAUSE" if running else "START"
	pause_button.disabled = sim.cash < 0
	for key in buy_buttons:
		var item: Dictionary = Simulation.EQUIPMENT[key]
		var btn: Button = buy_buttons[key]
		btn.text = "%s  ×%d\n$%d" % [item.name, sim.equipment[key], item.cost]
		btn.disabled = not sim.can_buy(key) or not sim.valid_cell(sim.first_free())
		btn.modulate = Color("#a5f5cc") if map_view.selected == key else Color.WHITE
	for i in contract_buttons:
		var contract: Dictionary = Simulation.CONTRACTS[i]
		var btn: Button = contract_buttons[i]
		var active: bool = sim.contracts.has(i)
		btn.text = "%s  %s\n%d RPS  /  $%d daily" % [contract.name, "[ACTIVE]" if active else ("[REP %d]" % contract.rep if sim.reputation < contract.rep else "[SIGN]"), contract.demand, contract.income]
		btn.disabled = i == 0 or (not active and sim.reputation < float(contract.rep))
		btn.modulate = Color("#bcf5d5") if active else Color.WHITE
	load_bar.value = minf(100.0, sim.traffic / maxf(1.0, sim.capacity()) * 100.0)
	status.text = "Capacity %d RPS  |  Upkeep $%d/day  |  Incident: %s" % [roundi(sim.capacity()), sim.upkeep(), sim.incident]
	if sim.cash < 0:
		status.text = "INSOLVENT  /  Start a new company or load a save."
	status.add_theme_color_override("font_color", RED if sim.incident != "None" or sim.cash < 0 else INK)
	log_view.text = "\n".join(PackedStringArray(sim.logs))
	build_hint.text = map_view.message
	expand_button.disabled = sim.cash < Simulation.EXPANSION_COST or sim.grid_size >= Simulation.MAX_GRID
	map_view.queue_redraw()

func capture_preview() -> void:
	await get_tree().create_timer(1.0).timeout
	await RenderingServer.frame_post_draw
	var preview := get_viewport().get_texture().get_image()
	if preview == null or preview.is_empty():
		get_tree().quit(1)
		return
	var result := preview.save_png("res://build/ServerPanic-Preview.png")
	get_tree().quit(0 if result == OK else 1)
