extends Control

const Simulation = preload("res://src/simulation.gd")
const SAVE_PATH = "user://server_panic_v1.json"
const INK = Color("#dce9f5")
const MUTED = Color("#91a5bb")
const GREEN = Color("#55e2ad")
const RED = Color("#ff7581")
const AMBER = Color("#f7c56a")
const BLUE = Color("#68b9f1")
var sim = Simulation.new()
var running := false
var speed := 1.0
var elapsed := 0.0
var stats: Dictionary = {}
var buy_buttons: Dictionary = {}
var contract_buttons: Dictionary = {}
var log_view: RichTextLabel
var status: Label
var map_view: RackMap
var pause_button: Button
var load_bar: ProgressBar

class RackMap extends Control:
	var model
	var phase := 0.0
	func _process(delta: float) -> void:
		phase += delta
		queue_redraw()
	func _draw() -> void:
		if model == null:
			return
		var bg := Color("#0c1723")
		draw_rect(Rect2(Vector2.ZERO, size), bg)
		var font := ThemeDB.fallback_font
		for x in range(0, int(size.x), 24):
			draw_line(Vector2(x, 0), Vector2(x, size.y), Color("#172a3a"))
		for y in range(0, int(size.y), 24):
			draw_line(Vector2(0, y), Vector2(size.x, y), Color("#172a3a"))
		var keys := ["network", "firewall", "server", "database", "cache", "backup"]
		var labels := ["UPLINK", "SECURITY", "COMPUTE", "DATABASE", "CACHE", "BACKUP"]
		var col_width: float = size.x / 3.0
		var row_height: float = size.y / 2.0
		var centers: Array[Vector2] = []
		for i in range(6):
			centers.append(Vector2((i % 3 + 0.5) * col_width, (floori(i / 3.0) + 0.5) * row_height))
		for pair in [[0, 1], [1, 2], [2, 3], [2, 4], [3, 5]]:
			var a: Vector2 = centers[pair[0]]
			var b: Vector2 = centers[pair[1]]
			var mid := Vector2(a.x, b.y)
			if absf(a.y - b.y) < 1.0:
				mid = (a + b) / 2.0
			var wire := Color("#2d6475")
			draw_polyline(PackedVector2Array([a, mid, b]), wire, 3.0, true)
			var t := fposmod(phase * 0.45 + float(pair[1]) * 0.19, 1.0)
			var point: Vector2 = a.lerp(mid, t * 2.0) if t < 0.5 else mid.lerp(b, (t - 0.5) * 2.0)
			draw_circle(point, 3.0, Color("#53ebbe"))
		for i in range(6):
			var count: int = int(model.equipment[keys[i]])
			if i == 1:
				count += int(model.equipment.ddos)
			var center: Vector2 = centers[i]
			var w := minf(col_width - 24.0, 142.0)
			var rect := Rect2(center - Vector2(w / 2.0, 47), Vector2(w, 94))
			draw_rect(rect, Color("#132739"))
			draw_rect(rect, Color("#3b5b70"), false, 1.0)
			var rack := Rect2(center - Vector2(27, 32), Vector2(54, 52))
			draw_rect(rack, Color("#0b1420"))
			draw_rect(rack, Color("#59768b"), false, 1.0)
			for j in range(4):
				var r := Rect2(rack.position + Vector2(4, 4 + j * 12), Vector2(46, 9))
				draw_rect(r, Color("#2a4054"))
				var lamp := Color("#45dc9f") if count > 0 else Color("#465160")
				if model.uptime < 85.0 and count > 0 and i <= 3:
					lamp = Color("#ff6472")
				if fposmod(phase + j * 0.31, 1.0) < 0.75:
					draw_circle(r.position + Vector2(5, 4.5), 2.0, lamp)
				draw_line(r.position + Vector2(13, 4), r.position + Vector2(39, 4), Color("#6b8799"))
			var caption := "%s  x%d" % [labels[i], count]
			var tw := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
			draw_string(font, center + Vector2(-tw / 2, 39), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#c8dce9"))

func _ready() -> void:
	var theme_data := Theme.new()
	theme_data.default_font_size = 16
	theme = theme_data
	var backdrop := ColorRect.new()
	backdrop.color = Color("#09121d")
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 20)
	add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	margin.add_child(root)
	var header := HBoxContainer.new()
	root.add_child(header)
	var brand := label("SERVER PANIC  /  OPERATIONS", 26, GREEN)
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
	left.custom_minimum_size.x = 320
	(left.get_parent() as Control).size_flags_horizontal = Control.SIZE_FILL
	left.add_child(label("INFRASTRUCTURE", 20, BLUE))
	left.add_child(label("Buy capacity and reduce operational risk.", 13, MUTED))
	for key in Simulation.EQUIPMENT:
		var item: Dictionary = Simulation.EQUIPMENT[key]
		var k: String = key
		var btn := action("", func(): purchase(k))
		btn.custom_minimum_size.y = 44
		btn.tooltip_text = "Daily upkeep: $%d" % item.upkeep
		left.add_child(btn)
		buy_buttons[k] = btn
	var middle := panel_box(body)
	(middle.get_parent() as Control).size_flags_stretch_ratio = 2.5
	middle.add_child(label("DATA CENTER  /  LIVE TOPOLOGY", 20, BLUE))
	map_view = RackMap.new()
	map_view.model = sim
	map_view.custom_minimum_size = Vector2(400, 270)
	map_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	middle.add_child(map_view)
	load_bar = ProgressBar.new()
	load_bar.custom_minimum_size.y = 16
	load_bar.show_percentage = false
	middle.add_child(load_bar)
	status = label("", 15, INK)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	middle.add_child(status)
	var right := panel_box(body)
	right.custom_minimum_size.x = 300
	(right.get_parent() as Control).size_flags_horizontal = Control.SIZE_FILL
	right.add_child(label("CUSTOMER CONTRACTS", 20, BLUE))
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
	bottom.add_child(label("INCIDENT & OPERATIONS LOG", 16, BLUE))
	log_view = RichTextLabel.new()
	log_view.custom_minimum_size.y = 105
	log_view.add_theme_color_override("default_color", INK)
	log_view.scroll_following = true
	bottom.add_child(log_view)
	refresh()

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
	style.bg_color = Color("#111f2e")
	style.border_color = Color("#294359")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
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
		style.bg_color = Color("#213c52") if state == "hover" else Color("#172c40")
		if state == "pressed":
			style.bg_color = Color("#29596b")
		if state == "disabled":
			style.bg_color = Color("#14202d")
		style.border_color = Color("#36566e")
		style.set_border_width_all(1)
		style.set_corner_radius_all(5)
		style.content_margin_left = 9
		style.content_margin_right = 9
		btn.add_theme_stylebox_override(state, style)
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
	sim.buy(key)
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
			sim.log_event("Game loaded.")
		else:
			sim.log_event("Invalid save.")
	refresh()

func new_game() -> void:
	sim = Simulation.new()
	map_view.model = sim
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
	stats["DAILY PROFIT"].modulate = GREEN if sim.daily_profit >= 0 else RED
	stats["AVAILABILITY"].modulate = GREEN if sim.uptime >= 98 else RED
	pause_button.text = "PAUSE" if running else "START"
	pause_button.disabled = sim.cash < 0
	for key in buy_buttons:
		var item: Dictionary = Simulation.EQUIPMENT[key]
		var btn: Button = buy_buttons[key]
		btn.text = "%s  x%d   $%d" % [item.name, sim.equipment[key], item.cost]
		btn.disabled = sim.cash < int(item.cost) or int(sim.equipment[key]) >= int(item.max)
	for i in contract_buttons:
		var contract: Dictionary = Simulation.CONTRACTS[i]
		var btn: Button = contract_buttons[i]
		var active: bool = sim.contracts.has(i)
		btn.text = "%s  %s\n%d RPS  /  $%d daily" % [contract.name, "[ACTIVE]" if active else ("[REP %d]" % contract.rep if sim.reputation < contract.rep else "[SIGN]"), contract.demand, contract.income]
		btn.disabled = i == 0 or (not active and sim.reputation < float(contract.rep))
	load_bar.value = minf(100.0, sim.traffic / maxf(1.0, sim.capacity()) * 100.0)
	status.text = "Capacity %d RPS  |  Upkeep $%d/day  |  Incident: %s" % [roundi(sim.capacity()), sim.upkeep(), sim.incident]
	if sim.cash < 0:
		status.text = "INSOLVENT  /  Start a new company or load a save."
	status.modulate = RED if sim.incident != "None" or sim.cash < 0 else INK
	log_view.text = "\n".join(PackedStringArray(sim.logs))
	map_view.queue_redraw()
