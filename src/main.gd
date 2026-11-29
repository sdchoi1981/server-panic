extends Control

const WorldExperience = preload("res://src/world_experience.gd")
const LaunchProfile = preload("res://src/launch_profile.gd")
const CITY_LOGO = preload("res://assets/art/premium_logo.svg")
const PREMIUM_BRAND = preload("res://assets/art/rc12_brand.svg")
const Rc13Art = preload("res://src/rc13_art.gd")
const STUDIO_TOOLS = preload("res://assets/art/rc12_tools.svg")
const TOOLBAR_ART = preload("res://assets/art/premium_toolbar.svg")
const HistoryChart = preload("res://src/history_chart.gd")
const Simulation = preload("res://src/simulation.gd")
const ScenarioCatalog = preload("res://src/scenario_catalog.gd")
const Enterprise = preload("res://src/enterprise.gd")
const RegionMap = preload("res://src/region_map.gd")
const ConstructionMap = preload("res://src/construction_map.gd")
const CozyAudio = preload("res://src/cozy_audio.gd")
const CAMPUS_BRAND = preload("res://assets/art/campus_brand.svg")
const L10N = preload("res://src/localization.gd")
const EquipmentHelp = preload("res://src/equipment_help.gd")
const SaveService = preload("res://src/save_service.gd")
const AUTO_PATH = "user://autosave.json"
const SETTINGS_PATH = "user://settings.cfg"
const SAVE_PATH = "user://server_panic_v1.json"
const INK = Color("#edf6f1")
const MUTED = Color("#adbbc0")
const GREEN = Color("#90d3ab")
const RED = Color("#ff9294")
const AMBER = Color("#d7b478")
const BLUE = Color("#9dc4c9")
var sim = Simulation.new()
var running := false
var speed := 1.0
var elapsed := 0.0
var stats: Dictionary = {}
var metric_titles: Dictionary = {}
var founder_offer: Label
var founder_checklist: Label
var founder_offer_card: PanelContainer
var founder_portrait: TextureRect
var founder_details_toggle: Button
var founder_details_open: bool=false
var founder_details: VBoxContainer
var furniture_buttons: Dictionary={}
var business_rank_label: Label
var business_rank_meter: ProgressBar
var business_rank_claim: Button
var celebration: Label
var celebration_plate: PanelContainer
var company_banner: Label
var equipment_detail_bar: Label
var celebration_tween: Tween
var celebration_model: int=0
var celebration_stage: int=-1
var buy_buttons: Dictionary = {}
var contract_buttons: Dictionary = {}
var log_view: RichTextLabel
var status: Label
var map_view: ConstructionMap
var build_hint: Label
var expand_button: Button
var pause_button: Button
var load_bar: ProgressBar
var operations_tip: Label
var speed_button: Button
var audio: CozyAudio
var title_layer: Control
var hud: VBoxContainer
var log_panel: Control
var music_button: Button
var effects_button: Button
var utility_status: Label
var locale: String = "en"
var autosave: bool = true
var auto_setting: Button
var goals_panel: VBoxContainer
var rooms_panel: VBoxContainer
var mission_buttons: Dictionary = {}
var tutorial_label: Label
var tutorial_button: Button
var room_status: Label
var analytics_panel: VBoxContainer
var analytics_summary: Label
var history_chart: HistoryChart
var room_build_buttons: Dictionary = {}
var zone_buttons: Dictionary = {}
var tutorial_banner: Label
var font_regular: Font
var game_theme: Theme
var save_slot: int = 0
var chosen_slot: int = 0
var music_enabled: bool = true
var effects_enabled: bool = true
var new_difficulty: String = "Standard"
var fullscreen: bool = false
var window_choice: int = 0
var graphics_quality: int = 1
var journal_toggle: Button
var journal_open: bool = false
var victory_label: Label
var scenario_label: Label
var scenario_header: Label
var campaign_unlocked: int = 0
var scenario_next: Button
var scenario_retry: Button
var scenario_best_days: Dictionary = {}
var scenario_best_medals: Dictionary = {}
var demo_mode: bool = false
var qa_mode: bool = false
var session_started: bool=false
var title_continue: Button
var local_achievements: Array[String] = []
var achievement_summary: Label
var bid_title: Label
var bid_details: Label
var bid_stats: Label
var bid_awards: Label
var bid_accept: Button
var bid_skip: Button
var next_day_button: Button
var settings_layer: Control
var music_volume: float = 0.65
var effects_volume: float = 0.8
var ambient_volume: float = 0.45
var mode_buttons: Dictionary = {}
var inspector_panel: VBoxContainer
var inspector_art: TextureRect
var inspector_title: Label
var inspector_details: Label
var sell_button: Button
var upgrade_button: Button
var inspect_cell := Vector2i(-1,-1)
var inspect_model: int = 0
var inspect_key: String = ""
var sale_armed := false
var exterior_button: Button
var light_button: Button
var staff_panel: VBoxContainer
var staff_list: VBoxContainer
var staff_summary: Label
var hire_button: Button
var auto_button: Button
var repair_button: Button
var tech_panel: VBoxContainer
var tech_status: Label
var tech_buttons: Dictionary = {}
var sidebar_tabs: Dictionary = {}
const SIDEBAR_GROUPS = {"Operate":["Overview","Clients","SOC","Device"],"Build & grow":["Rooms","Team","Lab","Enterprise"],"Progress":["Goals","Stats","Strategy"]}
var strategy_panel: VBoxContainer
var strategy_enable: Button
var strategy_summary: Label
var strategy_layout: Label
var strategy_profiles: Array[Button]=[]
var strategy_story: Label
var strategy_choices: Array[Button]=[]
var strategy_goals: Label
var guide_text: Label
var starter_progress: Label
var mission_details: Dictionary={}
var market_help: Label
var market_retention: VBoxContainer
var market_standby: Button
var retention_summary: Label
var retention_rows: Array[Dictionary]=[]
var guide_button: Button
var guide_target: String="Clients"
var sidebar_group_buttons: Dictionary = {}
var sidebar_context: Label
var economy_card: VBoxContainer
var economy_summary: Label
var economy_activate: Button
var economy_loans: Array[Button]=[]
var economy_repay: Button
var market_card: VBoxContainer
var market_offer: Label
var market_portfolio: Label
var market_status: Label
var market_start: Button
var market_skip: Button
var market_bid_buttons: Array[Button]=[]
var story_card: VBoxContainer
var story_title: Label
var story_body: Label
var story_choices: Array[Button]=[]
var story_skip: Button
var decision_title: Label
var decision_detail: Label
var decision_accept: Button
var decision_decline: Button
var result_layer: Control
var current_sidebar: String = "Clients"
var overview_panel: VBoxContainer
var pulse_status: Label
var pulse_action: Button
var pulse_target: String = "Overview"
var growth_status: Label
var opportunity_title: Label
var opportunity_body: Label
var opportunity_accept: Button
var opportunity_decline: Button
var enterprise_panel: VBoxContainer
var enterprise_summary: Label
var enterprise_sections: Dictionary = {}
var enterprise_nav: Dictionary = {}
var enterprise_kpis: Dictionary = {}
var enterprise_market: Dictionary = {}
var enterprise_page: String = "Business"
var enterprise_service_details: Dictionary = {}
var enterprise_region_details: Dictionary = {}
var enterprise_plans: Dictionary = {}
var enterprise_regions: Dictionary = {}
var enterprise_build_buttons: Dictionary = {}
var enterprise_routing: Button
var enterprise_hr: Button
var enterprise_shifts: Button
var enterprise_benefits: Button
var overview_values: Dictionary = {}
var overview_meters: Dictionary = {}
var overview_chart: HistoryChart
var overhead_button: Button
var soc_panel: VBoxContainer
var clients_panel: VBoxContainer
var soc_status: Label
var soc_meter: ProgressBar
var response_buttons: Dictionary = {}
var research_button: Button
var soc_tab: Button
var shop_category: String = "Core"
var shop_categories: Dictionary = {}
var metric_accents: Dictionary = {}
var campus_status: Label
var shop_row: HBoxContainer
var shop_toggle: Button
var shop_hover_key: String = ""
var founder_auto_wire: CheckButton
var focus_button: Button
var focus_sidebar: ScrollContainer
var campus_focus_active := false
var focus_shop_was_visible := true
const SHOP_GROUPS = {"Core":["server","database","cache","network","router","switch","balancer"],"Security":["firewall","ddos","backup","security","ids","ips","siem"],"Utilities":["ups","generator","cooler"],"AI":["gpu","liquid","storage"]}

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	demo_mode = OS.has_feature("demo") or OS.get_cmdline_user_args().has("--demo")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture-"):
			qa_mode=true
	if demo_mode:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://demo"))
	else:
		if not qa_mode:
			migrate_legacy_save()
	if OS.get_cmdline_user_args().has("--capture-store"):
		get_window().content_scale_size=Vector2i(1920,1080)
		get_window().size=Vector2i(1920,1080)
	read_settings()
	chosen_slot = save_slot
	sim.configure_difficulty(new_difficulty)
	if demo_mode:
		sim.start_scenario("c1")
	elif not qa_mode:
		sim.startup.start(sim)
	var theme_data := Theme.new()
	game_theme = theme_data
	font_regular = ThemeDB.fallback_font
	theme_data.default_font_size = 15
	theme = theme_data
	apply_font()
	audio = CozyAudio.new()
	add_child(audio)
	if not music_enabled:
		audio.toggle_music()
	if not effects_enabled:
		audio.toggle_effects()
	var backdrop := ColorRect.new()
	backdrop.color = Color("#141c22")
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 8)
	add_child(margin)
	var root := VBoxContainer.new()
	hud = root
	root.add_theme_constant_override("separation", 6)
	margin.add_child(root)
	var header_panel := panel_box(root)
	var header_style := (header_panel.get_parent() as PanelContainer).get_theme_stylebox("panel").duplicate() as StyleBoxFlat
	header_style.bg_color = Color("#202e35")
	(header_panel.get_parent() as PanelContainer).add_theme_stylebox_override("panel",header_style)
	var header := HBoxContainer.new()
	header_panel.add_child(header)
	var mascot := TextureRect.new()
	mascot.texture = CITY_LOGO
	mascot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mascot.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mascot.custom_minimum_size = Vector2(144, 35)
	header.add_child(mascot)
	var brand_box := VBoxContainer.new()
	brand_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brand_box.add_theme_constant_override("separation", 0)
	header.add_child(brand_box)
	var brand := label("DATA CENTER TYCOON", 19, BLUE)
	brand.add_theme_color_override("font_outline_color", Color("#14232f"))
	brand.add_theme_constant_override("outline_size", 2)
	brand_box.add_child(brand)
	brand.hide()
	company_banner=label("",16,GREEN)
	company_banner.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	company_banner.custom_minimum_size.x=100
	brand_box.add_child(company_banner)
	
	pause_button = action("START", toggle_running)
	header.add_child(pause_button)
	next_day_button = action("NEXT DAY", advance)
	header.add_child(next_day_button)
	speed_button = action("1x SPEED", toggle_speed)
	header.add_child(speed_button)
	header.add_child(action("SAVE", save_game))
	header.add_child(action("LOAD", load_game))
	header.add_child(action("Settings", show_settings))
	header.add_child(action("MENU", show_title))
	var metrics := HBoxContainer.new()
	metrics.add_theme_constant_override("separation", 6)
	root.add_child(metrics)
	for key in ["DAY", "CASH", "DAILY PROFIT", "TRAFFIC", "AVAILABILITY", "REPUTATION"]:
		var panel := panel_box(metrics)
		var frame := (panel.get_parent() as PanelContainer).get_theme_stylebox("panel").duplicate() as StyleBoxFlat
		frame.bg_color = Color("#364d42") if key in ["CASH","DAILY PROFIT"] else Color("#29424b")
		frame.border_color = Color("#a48b59") if key in ["CASH","DAILY PROFIT"] else Color("#314953")
		frame.border_width_left = 2
		frame.border_width_right = 0
		frame.border_width_top = 1
		frame.border_width_bottom = 1
		(panel.get_parent() as PanelContainer).add_theme_stylebox_override("panel",frame)
		var metric_row := HBoxContainer.new()
		panel.add_child(metric_row)
		var metric_icon := TextureRect.new()
		metric_icon.texture = toolbar_icon(8 if key=="DAILY PROFIT" or key=="CASH" else (6 if key=="TRAFFIC" else 9))
		metric_icon.custom_minimum_size = Vector2(16,16)
		metric_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		metric_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		metric_row.add_child(metric_icon)
		var metric_title := label(key, 13, MUTED)
		metric_titles[key]=metric_title
		metric_row.add_child(metric_title)
		var accent := ColorRect.new()
		accent.color = Color("#f6c760") if key in ["CASH","DAILY PROFIT"] else Color("#469bb9")
		accent.custom_minimum_size.y = 2
		panel.add_child(accent)
		metric_accents[key] = accent
		var value := label("--", 24 if key in ["CASH","DAILY PROFIT"] else 22, Color("#ffdda0") if key=="CASH" else INK)
		panel.add_child(value)
		stats[key] = value
	var pulse_card := panel_box(root)
	(pulse_card.get_parent() as PanelContainer).add_theme_stylebox_override("panel",premium_frame(Color("#314e4b"),Color("#80bfa3"),false))
	var pulse_row := HBoxContainer.new()
	pulse_card.add_child(pulse_row)
	pulse_row.add_child(label("NEXT STEP",13,BLUE))
	pulse_status = label("",18,INK)
	pulse_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pulse_status.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	pulse_row.add_child(pulse_status)
	pulse_action = action("Inspect",business_next_action)
	pulse_action.custom_minimum_size.y=38
	pulse_action.add_theme_font_size_override("font_size",16)
	pulse_action.add_theme_stylebox_override("normal",premium_frame(Color("#3e795d"),Color("#bce9a1"),true))
	pulse_row.add_child(pulse_action)
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 8)
	root.add_child(body)
	var middle := panel_box(body)
	var play_frame := (middle.get_parent() as PanelContainer).get_theme_stylebox("panel").duplicate() as StyleBoxFlat
	play_frame.bg_color = Color("#1a252c")
	play_frame.border_color = Color("#243b48")
	play_frame.set_border_width_all(0)
	play_frame.shadow_size = 0
	(middle.get_parent() as PanelContainer).add_theme_stylebox_override("panel",play_frame)
	(middle.get_parent() as Control).size_flags_stretch_ratio = 3.2
	var view_bar := HBoxContainer.new()
	middle.add_child(view_bar)
	var room_title := label("Facility", 19, BLUE)
	room_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	view_bar.add_child(room_title)
	campus_status = label("",12,MUTED)
	campus_status.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	campus_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	view_bar.add_child(campus_status)
	focus_button = studio_tool("Focus",8,toggle_focus)
	view_bar.add_child(focus_button)
	exterior_button = studio_tool("Exterior",6,func(): map_view.cancel_selection(); map_view.exterior = not map_view.exterior; refresh())
	view_bar.add_child(exterior_button)
	light_button = studio_tool("Auto light",7,func(): map_view.lighting_mode = (map_view.lighting_mode+1)%3; refresh())
	view_bar.add_child(light_button)
	overhead_button = studio_tool("Overhead trays",2,func(): map_view.overhead_visible = not map_view.overhead_visible; refresh())
	view_bar.add_child(overhead_button)
	var map_row := HBoxContainer.new()
	map_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_row.add_theme_constant_override("separation",8)
	middle.add_child(map_row)
	var tools := VBoxContainer.new()
	tools.custom_minimum_size.x = 48
	tools.add_theme_constant_override("separation",6)
	map_row.add_child(tools)
	
	var move_tool := studio_tool("MOVE",0,func(): map_view.select_move())
	tools.add_child(move_tool)
	mode_buttons["move"] = move_tool
	var rotate_button := studio_tool("Turn",1,func(): map_view.select_rotate())
	tools.add_child(rotate_button)
	mode_buttons["rotate"] = rotate_button
	var cable_tool := studio_tool("CABLE",2,func(): map_view.select_wire())
	tools.add_child(cable_tool)
	mode_buttons["wire"] = cable_tool
	var heat_tool := studio_tool("HEAT",3,func(): map_view.heat_view = not map_view.heat_view; refresh())
	tools.add_child(heat_tool)
	mode_buttons["heat"] = heat_tool
	var isolate_tool := studio_tool("ISOLATE",4,func(): map_view.select_isolate())
	tools.add_child(isolate_tool)
	mode_buttons["isolate"] = isolate_tool
	expand_button = studio_tool("EXPAND $3500",5,expand_room)
	tools.add_child(expand_button)
	var reset_button := studio_tool("RESET VIEW",9,func(): map_view.reset_camera())
	reset_button.text = ""
	reset_button.custom_minimum_size.x = 36
	reset_button.set_meta("l10n","")
	reset_button.tooltip_text = t("RESET VIEW")
	view_bar.add_child(reset_button)
	view_bar.add_child(studio_tool("+",10,func(): map_view.queue_zoom(1.12,map_view.size*0.5)))
	view_bar.add_child(studio_tool("−",11,func(): map_view.queue_zoom(1.0/1.12,map_view.size*0.5)))
	
	map_view = ConstructionMap.new()
	map_view.changed.connect(refresh)
	map_view.inspected.connect(inspect_equipment)
	map_view.built.connect(on_equipment_built)
	map_view.model = sim
	map_view.graphics_quality = graphics_quality
	map_view.locale = locale
	map_view.custom_minimum_size = Vector2(450, 255)
	map_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_row.add_child(map_view)
	celebration=label("",23,Color("#fff1b5"))
	celebration.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	celebration.add_theme_color_override("font_outline_color",Color("#213b39"))
	celebration.add_theme_constant_override("outline_size",6)
	celebration.mouse_filter=Control.MOUSE_FILTER_IGNORE
	celebration_plate=PanelContainer.new()
	celebration_plate.mouse_filter=Control.MOUSE_FILTER_IGNORE
	celebration_plate.add_theme_stylebox_override("panel",premium_frame(Color("#2a5145f2"),Color("#f8dc8e"),false))
	map_view.add_child(celebration_plate)
	celebration_plate.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	celebration_plate.offset_left=18
	celebration_plate.offset_right=-18
	celebration_plate.offset_top=66
	celebration_plate.offset_bottom=103
	celebration_plate.add_child(celebration)
	celebration.hide()
	celebration_plate.hide()
	build_hint = label("", 13, MUTED)
	build_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var hint_row := HBoxContainer.new()
	middle.add_child(hint_row)
	build_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint_row.add_child(build_hint)
	tutorial_banner = label("",13,BLUE)
	tutorial_banner.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tutorial_banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint_row.add_child(tutorial_banner)
	build_hint.tooltip_text = t("Wheel: zoom / Middle drag: pan / Right-click: cancel")
	load_bar = ProgressBar.new()
	load_bar.custom_minimum_size.y = 6
	load_bar.show_percentage = false
	style_meter(load_bar)
	middle.add_child(load_bar)
	var ops_row := HBoxContainer.new()
	middle.add_child(ops_row)
	status = label("", 13, INK)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ops_row.add_child(status)
	utility_status = label("", 13, INK)
	utility_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	utility_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ops_row.add_child(utility_status)
	var side_scroll := ScrollContainer.new()
	focus_sidebar = side_scroll
	side_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side_scroll.custom_minimum_size.x = 350
	side_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(side_scroll)
	var right := panel_box(side_scroll)
	right.custom_minimum_size.x = 326
	var groups:=HBoxContainer.new()
	right.add_child(groups)
	for group in SIDEBAR_GROUPS:
		var group_key: String=group
		var group_button:=action(group_key,func(): open_sidebar(str(SIDEBAR_GROUPS[group_key][0])))
		group_button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		group_button.add_theme_font_size_override("font_size",12)
		groups.add_child(group_button)
		sidebar_group_buttons[group_key]=group_button
	var side_tabs:=GridContainer.new()
	side_tabs.columns=2
	right.add_child(side_tabs)
	for tab in ["Overview","Clients","SOC","Device","Rooms","Team","Lab","Enterprise","Goals","Stats","Strategy"]:
		var key: String=tab
		var button:=action(key,func(): open_sidebar(key))
		button.add_theme_font_size_override("font_size",14)
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		side_tabs.add_child(button)
		sidebar_tabs[key]=button
	sidebar_context=label("",13,MUTED)
	sidebar_context.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	right.add_child(sidebar_context)
	soc_tab = sidebar_tabs["SOC"]
	clients_panel = VBoxContainer.new()
	right.add_child(clients_panel)
	clients_panel.add_child(label("Client contracts", 22, BLUE))
	clients_panel.add_child(label("Grow reputation to unlock clients.", 13, MUTED))
	setup_customer_stories(clients_panel)
	setup_customer_market(clients_panel)
	for i in range(Simulation.CONTRACTS.size()):
		var idx := i
		var btn := action("", func(): contract_action(idx))
		btn.custom_minimum_size.y = 40
		clients_panel.add_child(btn)
		contract_buttons[i] = btn
	var advice := HBoxContainer.new()
	clients_panel.add_child(advice)
	operations_tip = label("", 13, MUTED)
	operations_tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	operations_tip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	advice.add_child(operations_tip)
	setup_premium_bids(clients_panel)
	setup_soc(right)
	setup_staff(right)
	setup_tech(right)
	setup_goals(right)
	setup_rooms(right)
	setup_analytics(right)
	setup_inspector(right)
	setup_overview(right)
	setup_enterprise(right)
	setup_strategy(right)
	open_sidebar("Overview")
	var build_panel := panel_box(root)
	var shop_header := HBoxContainer.new()
	build_panel.add_child(shop_header)
	var shop_title := label("Equipment workshop", 20, GREEN)
	shop_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shop_header.add_child(shop_title)
	for category in SHOP_GROUPS:
		var name_key: String = category
		var category_button := action(name_key,func(): select_shop(name_key))
		shop_header.add_child(category_button)
		shop_categories[name_key] = category_button
	var shop := HBoxContainer.new()
	shop_row = shop
	shop.add_theme_constant_override("separation", 5)
	shop_toggle = action("",func(): set_shop_visible(not shop_row.visible))
	shop_header.add_child(shop_toggle)
	build_panel.add_child(shop)
	equipment_detail_bar=label("",14,Color("#ffdda0"))
	equipment_detail_bar.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	build_panel.add_child(equipment_detail_bar)
	set_shop_visible(true)
	for key in Simulation.EQUIPMENT:
		var item: Dictionary = Simulation.EQUIPMENT[key]
		var k: String = key
		var btn := action("", func(): purchase(k))
		btn.custom_minimum_size = Vector2(86, 108)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.icon = ConstructionMap.equipment_art(k)
		btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		btn.expand_icon = true
		btn.add_theme_constant_override("icon_max_width", 96)
		btn.add_theme_font_size_override("font_size", 14)
		btn.add_theme_stylebox_override("normal",premium_frame(Color("#344b4d"),Color("#6b8d87"),true))
		btn.add_theme_stylebox_override("hover",premium_frame(Color("#38575b"),Color("#e4bc73"),true))
		btn.tooltip_text = "%s / Daily upkeep: $%d / %d W" % [item.name, item.upkeep, Simulation.WATTS[k]]
		shop.add_child(btn)
		btn.mouse_entered.connect(func(): set_shop_hover(k))
		btn.mouse_exited.connect(func(): clear_shop_hover(k))
		buy_buttons[k] = btn
		btn.visible = k in SHOP_GROUPS[shop_category]
	var bottom := panel_box(root)
	log_panel = bottom.get_parent() as Control
	journal_toggle = action("",func(): journal_open = not journal_open; update_journal())
	bottom.add_child(journal_toggle)
	log_view = RichTextLabel.new()
	log_view.custom_minimum_size.y = 60
	log_view.fit_content = false
	log_view.add_theme_color_override("default_color", INK)
	log_view.scroll_following = true
	bottom.add_child(log_view)
	update_journal()
	apply_audio()
	apply_window()
	refresh()
	var args := OS.get_cmdline_user_args()
	if args.has("--capture-video"):
		capture_video.call_deferred()
	elif args.has("--capture-store"):
		capture_store.call_deferred()
	elif args.has("--capture-benchmark"):
		capture_benchmark.call_deferred()
	elif args.has("--capture-playthrough"):
		capture_playthrough.call_deferred()
	elif args.has("--capture-preview") or args.has("--capture-showcase") or args.has("--capture-title") or args.has("--capture-ransomware") or args.has("--capture-team") or args.has("--capture-lab") or args.has("--capture-campus") or args.has("--capture-goals") or args.has("--capture-locale") or args.has("--capture-settings") or args.has("--capture-rooms") or args.has("--capture-stats") or args.has("--capture-immersion") or args.has("--capture-exterior") or args.has("--capture-night") or args.has("--capture-market") or args.has("--capture-pixel-campus") or args.has("--capture-pixel-night") or args.has("--capture-premium-focus") or args.has("--capture-diorama-day") or args.has("--capture-diorama-detail") or args.has("--capture-studio-day") or args.has("--capture-studio-night") or args.has("--capture-architecture") or args.has("--capture-architecture-exterior") or args.has("--capture-overview") or args.has("--capture-master-day") or args.has("--capture-master-night") or args.has("--capture-master-clean") or args.has("--capture-master-detail") or args.has("--capture-art-day") or args.has("--capture-art-night") or args.has("--capture-art-exterior") or args.has("--capture-art-overview") or args.has("--capture-scenario-menu") or args.has("--capture-scenario-play") or args.has("--capture-enterprise") or args.has("--capture-regional-builder") or args.has("--capture-enterprise-market") or args.has("--capture-polish"):
		capture_preview.call_deferred()
	elif DisplayServer.get_name() != "headless":
		show_title()

func label(value: String, font_size: int, color: Color) -> Label:
	var node := Label.new()
	node.text = t(value)
	if not value.is_empty():
		node.set_meta("l10n",value)
	node.add_theme_font_size_override("font_size", font_size)
	node.add_theme_color_override("font_color", color)
	return node

func panel_box(parent: Control) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := premium_frame(Color("#202d34"),Color("#40515a"),false)
	style.content_margin_left = 9
	style.content_margin_right = 9
	style.content_margin_top = 5
	style.content_margin_bottom = 5
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 4)
	panel.add_child(content)
	return content

func action(value: String, callback: Callable) -> Button:
	var btn := Button.new()
	btn.text = t(value)
	if not value.is_empty():
		btn.set_meta("l10n",value)
	btn.custom_minimum_size = Vector2(62, 30)
	btn.add_theme_stylebox_override("normal",premium_frame(Color("#26343c"),Color("#46565e"),true))
	btn.add_theme_stylebox_override("hover",premium_frame(Color("#3b5058"),Color("#89b5b5"),true))
	btn.add_theme_stylebox_override("pressed",premium_frame(Color("#35585b"),Color("#8fb9b7"),true))
	btn.add_theme_stylebox_override("disabled",premium_frame(Color("#202a30"),Color("#354149"),true))
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		btn.add_theme_color_override(state, INK)
	btn.add_theme_color_override("font_disabled_color", Color("#8295a1"))
	var focus_style := premium_frame(Color(0,0,0,0),Color("#a4e5d5"),true)
	focus_style.set_border_width_all(2)
	focus_style.shadow_size = 0
	btn.add_theme_stylebox_override("focus",focus_style)
	btn.pressed.connect(func(): audio.play_effect("click"))
	btn.pressed.connect(callback)
	return btn

func _process(delta: float) -> void:
	if running:
		var interval: float=12.0 if sim.startup.active() else 3.0
		elapsed += delta * speed
		if elapsed >= interval:
			elapsed -= interval
			advance()

func advance() -> void:
	if not sim.startup.can_advance(sim):
		running=false
		open_sidebar("Overview")
		refresh()
		return
	var founder_stage: int=sim.startup.stage
	if sim.cash < 0 or sim.scenario_state=="failed" or (demo_mode and sim.scenario_state=="won"):
		return
	var previous_incident: String = sim.incident
	var prior_scenario_state: String = sim.scenario_state
	var prior_story: bool=sim.strategy.pending
	var prior_milestones: int=sim.strategy.milestones.size()
	var prior_tariff: float=sim.market_economy.tariff(sim.day)
	var prior_market_offer: bool=not sim.customer_market.current(sim).is_empty()
	var prior_market_churn: int=sim.customer_market.churn
	var prior_customer_request: bool=sim.customer_stories.pending()
	var prior_story_success: int=sim.customer_stories.successes
	var prior_story_failure: int=sim.customer_stories.failures
	var prior_market_risk: bool=sim.customer_market.at_risk()
	var prior_renewal_due: bool=sim.customer_market.renewal_due()
	var prior_renewed: int=sim.customer_market.renewed
	var prior_decisions: int=sim.decisions.successes
	var previous_bids: int = sim.business_depth.completed
	var previous_opportunities: int = sim.polish.completed
	var previous_milestones: int = sim.enterprise.milestones.size()
	sim.tick()
	if sim.customer_stories.pending() and not prior_customer_request:
		running=false
		open_sidebar("Clients")
	elif sim.customer_stories.successes>prior_story_success:
		show_celebration(t("Customer event completed!")+"  +$%d" % sim.customer_stories.last_reward)
		audio.play_effect("milestone")
	elif sim.customer_stories.failures>prior_story_failure:
		show_celebration(t("Customer event missed its target"))
	if sim.startup.enabled and sim.startup.stage!=founder_stage:
		running=false
		open_sidebar("Overview")
		audio.play_effect("milestone")
	if sim.market_economy.enabled and sim.market_economy.tariff(sim.day)!=prior_tariff:
		running=false
		open_sidebar("Overview")
	if sim.customer_market.churn>prior_market_churn or (not prior_market_offer and not sim.customer_market.current(sim).is_empty() and sim.customer_market.leases.size()<3):
		running=false
		open_sidebar("Clients")
	if sim.strategy.pending and not prior_story or sim.strategy.milestones.size()>prior_milestones:
		running=false
		open_sidebar("Strategy")
	if sim.strategy.customer_driven and ((sim.customer_market.at_risk() and not prior_market_risk) or (sim.customer_market.renewal_due() and not prior_renewal_due)):
		running=false
		open_sidebar("Clients")
		focus_sidebar.ensure_control_visible.call_deferred(market_retention)
	update_campaign_unlock()
	if sim.scenario_state!=prior_scenario_state:
		running = false
		open_sidebar("Goals")
		if not qa_mode and DisplayServer.get_name()!="headless":
			show_scenario_result()
	sim.update_tutorial()
	if autosave and (sim.day%3==0 or sim.scenario_state!=prior_scenario_state):
		if not SaveService.write_save(slot_path(true),sim.snapshot()):
			sim.log_event("Autosave failed.")
	map_view.show_profit(sim.daily_profit)
	if sim.incident != "None" and previous_incident != sim.incident:
		audio.play_effect(CozyAudio.alert_key(sim.incident))
		if sim.cyber_active():
			running = false
			select_sidebar(true)
		elif sim.strategy.customer_driven:
			# A new utility or capacity incident deserves the same pause as a cyber attack.
			running=false
			open_sidebar("Overview")
	elif sim.scenario_state=="failed" and prior_scenario_state!="failed":
		audio.play_effect("failure")
	elif sim.customer_market.renewed>prior_renewed or sim.strategy.milestones.size()>prior_milestones or sim.decisions.successes>prior_decisions or sim.business_depth.completed>previous_bids or sim.polish.completed>previous_opportunities or sim.enterprise.milestones.size()>previous_milestones or sim.scenario_state=="won" and prior_scenario_state!="won":
		audio.play_effect("milestone")
	elif previous_incident!="None" and sim.incident=="None":
		audio.play_effect("recovery")
	elif sim.daily_profit > 0:
		audio.play_effect("profit")
	if sim.cash < 0 or sim.scenario_state=="failed" or (demo_mode and sim.scenario_state=="won"):
		running = false
	refresh()

func toggle_running() -> void:
	if sim.cash >= 0 and sim.scenario_state!="failed" and sim.startup.can_advance(sim):
		running = not running
	refresh()

func toggle_speed() -> void:
	speed = 3.0 if speed == 1.0 else 1.0
	sim.log_event("Simulation speed: %dx." % int(speed))
	refresh()

func select_shop(category: String) -> void:
	shop_hover_key = ""
	set_shop_visible(true)
	shop_category = category
	map_view.cancel_selection()
	for key in buy_buttons:
		buy_buttons[key].visible = key in SHOP_GROUPS[category] and sim.startup.allowed_equipment(key)

func purchase(key: String) -> void:
	shop_hover_key=""
	map_view.select_build(key)
	refresh_build_hint()

func on_equipment_built() -> void:
	audio.play_effect("build")
	if sim.startup.active() and is_instance_valid(founder_auto_wire) and founder_auto_wire.button_pressed and map_view.selected in Simulation.NETWORK_KEYS:
		sim.startup.wire(sim)

func set_shop_hover(key: String) -> void:
	shop_hover_key=key
	refresh_build_hint()

func clear_shop_hover(key: String) -> void:
	if shop_hover_key==key:
		shop_hover_key=""
		refresh_build_hint()

func refresh_build_hint() -> void:
	if not is_instance_valid(build_hint):
		return
	build_hint.text=t(map_view.message)
	if is_instance_valid(equipment_detail_bar):
		var key: String=shop_hover_key if not shop_hover_key.is_empty() else map_view.selected
		equipment_detail_bar.visible=shop_row.visible
		equipment_detail_bar.text=t("Choose equipment to see its benefits.")
		if Simulation.EQUIPMENT.has(key):
			var item: Dictionary=Simulation.EQUIPMENT[key]
			equipment_detail_bar.text=t(str(item.name))+"  ·  "+EquipmentHelp.description(key,locale)+"  ·  $%d" % int(item.cost)
	if not shop_hover_key.is_empty():
		build_hint.text=t(str(Simulation.EQUIPMENT[shop_hover_key].name))+" · "+EquipmentHelp.description(shop_hover_key,locale)
	elif Simulation.EQUIPMENT.has(map_view.selected) and map_view.message.begins_with("Place "):
		build_hint.text=t("Place %s on a free tile.") % t(str(Simulation.EQUIPMENT[map_view.selected].name))
		build_hint.tooltip_text=EquipmentHelp.description(map_view.selected,locale)
		return
	build_hint.tooltip_text=t("Wheel: zoom / Middle drag: pan / Right-click: cancel")

func expand_room() -> void:
	if sim.expand():
		map_view.message = "Facility expanded. More floor tiles are available."
		show_celebration(t("Facility expanded!")+" · %d×%d" % [sim.grid_size,sim.grid_size])
	refresh()

func contract_action(index: int) -> void:
	if sim.contracts.has(index):
		sim.cancel_contract(index)
	else:
		sim.sign_contract(index)
	refresh()

func save_game() -> void:
	var saved: bool = SaveService.write_save(slot_path(false),sim.snapshot())
	sim.log_event("Game saved." if saved else "Save failed.")
	audio.play_effect("save" if saved else "failure")
	refresh()

func load_game() -> void:
	load_from(slot_path(false))

func load_from(path: String) -> bool:
	for data in SaveService.candidates(path):
		var candidate := Simulation.new()
		if candidate.restore(data) and LaunchProfile.demo_allowed(candidate.scenario_id,demo_mode):
			sim = candidate
			session_started=true
			update_campaign_unlock()
			map_view.model = sim
			map_view.design_overlay=0
			map_view.heat_view=false
			if sim.startup.active():
				open_sidebar("Overview")
			running = false
			elapsed = 0.0
			map_view.cancel_selection()
			map_view.reset_camera()
			sim.log_event("Game loaded.")
			refresh()
			return true
	sim.log_event("No valid saved game.")
	refresh()
	return false

func new_game(scenario_id: String = "", sandbox: bool = false) -> void:
	if not demo_mode and scenario_id.is_empty() and not sandbox:
		new_founder_game()
		return
	if demo_mode and not LaunchProfile.demo_allowed(scenario_id,true):
		scenario_id="c1"
	save_slot = chosen_slot
	write_settings()
	sim = Simulation.new()
	sim.configure_difficulty(new_difficulty)
	if not scenario_id.is_empty():
		sim.start_scenario(scenario_id)
	if not demo_mode and sim.customer_market.allowed(sim):
		sim.customer_market.activate(sim)
		sim.market_economy.activate(sim)
		sim.strategy.activate(sim)
		sim.strategy.enable_customer_growth(sim)
	map_view.model = sim
	map_view.design_overlay=0
	map_view.heat_view=false
	map_view.overhead_visible=false
	map_view.exterior=false
	map_view.floating_effects.clear()
	map_view.cancel_selection()
	map_view.reset_camera()
	select_shop("Core")
	open_sidebar("Goals" if not scenario_id.is_empty() else "Overview")
	session_started=true
	running = false
	elapsed = 0.0
	refresh()

func refresh() -> void:
	apply_audio()
	if is_instance_valid(focus_button):
		focus_button.tooltip_text = t("Exit focus" if campus_focus_active else "Focus")
		focus_button.modulate = Color("#a8efca") if campus_focus_active else Color.WHITE
	if is_instance_valid(shop_toggle):
		shop_toggle.text = t("Hide equipment" if shop_row.visible else "Show equipment")
	refresh_inspector()
	if is_instance_valid(exterior_button):
		exterior_button.tooltip_text = t("Interior" if map_view.exterior else "Exterior")
		light_button.tooltip_text = t(["Auto light","Daylight","Night"][map_view.lighting_mode])
		light_button.modulate = Color("#f5d6a0") if map_view.lighting_mode==2 else Color.WHITE
		exterior_button.modulate = Color("#a8efca") if map_view.exterior else Color.WHITE
	refresh_mode_buttons()
	refresh_world_hud()
	sim.update_tutorial()
	refresh_goals()
	refresh_local_achievements()
	refresh_rooms()
	refresh_analytics()
	refresh_overview()
	refresh_management_decisions()
	refresh_customer_market()
	refresh_customer_stories()
	refresh_market_economy()
	refresh_strategy()
	refresh_infrastructure()
	refresh_next_action()
	refresh_premium_bids()
	refresh_enterprise()
	refresh_pulse()
	if is_instance_valid(overhead_button):
		overhead_button.modulate = Color("#e4c57b") if map_view.overhead_visible else Color.WHITE
	refresh_soc()
	refresh_staff()
	refresh_tech()
	stats["DAY"].text = "%03d" % sim.day
	stats["CASH"].text = "$%d" % sim.cash
	stats["DAILY PROFIT"].text = "$%d" % sim.daily_profit
	stats["TRAFFIC"].text = "%d RPS" % roundi(sim.traffic)
	stats["AVAILABILITY"].text = "%.1f%%" % sim.uptime
	stats["REPUTATION"].text = "%.1f / 100" % sim.reputation
	stats["DAILY PROFIT"].add_theme_color_override("font_color", GREEN if sim.daily_profit >= 0 else RED)
	stats["AVAILABILITY"].add_theme_color_override("font_color", GREEN if sim.uptime >= 98 else RED)
	pause_button.text = t("PAUSE" if running else "START")
	speed_button.text = t("%dx SPEED") % int(speed)
	operations_tip.text = t("Check power and cooling!" if sim.power_factor()<0.99 or sim.thermal_factor()<0.99 else ("Connect devices with CABLE." if sim.network_capacity() <= 0.0 else ("Inspect affected equipment." if sim.incident != "None" else ("Services operating normally." if sim.uptime >= 98.0 else "Expand capacity to restore SLA."))))
	pause_button.disabled = sim.cash < 0 or sim.scenario_state=="failed" or (demo_mode and sim.scenario_state=="won")
	next_day_button.disabled = pause_button.disabled
	for key in buy_buttons:
		var item: Dictionary = Simulation.EQUIPMENT[key]
		var btn: Button = buy_buttons[key]
		var short_names := {"server":"Server", "database":"Database", "cache":"Cache", "network":"Network", "firewall":"Firewall", "ddos":"DDoS guard", "backup":"Backup", "security":"Engineer","router":"Router","switch":"Switch","balancer":"Balancer","ups":"UPS","generator":"Generator","cooler":"Cooler","ids":"IDS","ips":"IPS","siem":"SIEM","gpu":"GPU","liquid":"Liquid","storage":"Storage"}
		btn.text = "%s ×%d\n$%d" % [t(short_names[key]),sim.equipment[key],item.cost]
		btn.tooltip_text = "%s\n%s\n%s" % [t(str(item.name)), EquipmentHelp.description(key,locale), t("Cost $%d · Upkeep $%d/day\nPower %d W") % [item.cost,item.upkeep,Simulation.WATTS[key]]]+"\n"+t("Starts at Lv.1. Upgrade installed equipment up to Lv.5.")
		btn.disabled = not sim.can_buy(key) or not sim.valid_cell(sim.first_free())
		btn.modulate = Color("#a5f5cc") if map_view.selected == key else Color.WHITE
	for i in contract_buttons:
		var contract: Dictionary = Simulation.CONTRACTS[i]
		var btn: Button = contract_buttons[i]
		var active: bool = sim.contracts.has(i)
		btn.text = t("%s  %s\n%d RPS  /  $%d daily") % [t(contract.name), t("[ACTIVE]") if active else (t("[REP %d]") % contract.rep if sim.reputation < contract.rep else t("[SIGN]")), contract.demand, contract.income]
		btn.visible = not sim.startup.active() and (active or sim.strategy.legacy_contract_allowed(i))
		btn.disabled = i == 0 or (not active and (sim.reputation < float(contract.rep) or not sim.strategy.legacy_contract_allowed(i)))
		btn.modulate = Color("#bcf5d5") if active else Color.WHITE
	utility_status.text = t("Power %.1f / %.1f kW  |  Cooling %.1f / %.1f kW  |  %.1f °C  |  %d cables") % [sim.power_draw()/1000.0,sim.power_supply()/1000.0,sim.heat_output()/1000.0,sim.cooling_supply()/1000.0,sim.temperature(),sim.links.size()]
	utility_status.add_theme_color_override("font_color", RED if sim.power_factor()<0.99 or sim.thermal_factor()<0.99 else GREEN)
	load_bar.value = minf(100.0, sim.traffic / maxf(1.0, sim.capacity()) * 100.0)
	status.text = t("Capacity %d RPS  |  Upkeep $%d/day  |  Incident: %s") % [roundi(sim.capacity()), sim.upkeep(), t(sim.incident)]
	if sim.cash < 0:
		status.text = t("INSOLVENT  /  Start a new company or load a save.")
	status.add_theme_color_override("font_color", RED if sim.incident != "None" or sim.cash < 0 else INK)
	var translated_logs: PackedStringArray = []
	for line in sim.logs:
		translated_logs.append(L10N.log_line(str(line),locale))
	log_view.text = "\n".join(translated_logs)
	refresh_build_hint()
	expand_button.disabled = sim.cash < Simulation.EXPANSION_COST or sim.grid_size >= Simulation.MAX_GRID
	refresh_founder()
	refresh_business_hud()
	refresh_living_milestone()
	map_view.queue_redraw()

func capture_preview() -> void:
	var polish_capture := OS.get_cmdline_user_args().has("--capture-polish")
	if polish_capture:
		populate_architecture_showroom(sim)
		sim.polish.index=1
		sim.polish.remaining=3
		open_sidebar("Overview")
		refresh()
	var regional_capture := OS.get_cmdline_user_args().has("--capture-regional-builder")
	var enterprise_market_capture := OS.get_cmdline_user_args().has("--capture-enterprise-market")
	var enterprise_capture := OS.get_cmdline_user_args().has("--capture-enterprise") or regional_capture or enterprise_market_capture
	if enterprise_capture:
		populate_architecture_showroom(sim)
		for key in ["gpu","liquid","storage"]:
			var cell: Vector2i = sim.first_free()
			if sim.buy_at(key,cell) and sim.is_network_device(sim.cell_id(cell)):
				for id in sim.layout:
					if sim.layout[id]=="network":
						sim.connect_at(sim.parse_cell(str(id)),cell)
						break
		sim.buy_region("Europe")
		sim.enterprise.set_plan("vm",2)
		sim.enterprise.set_plan("training",2)
		sim.tick()
		select_shop("AI")
		open_sidebar("Enterprise")
		if enterprise_market_capture:
			select_enterprise_page("Market")
		refresh()
		if regional_capture:
			for i in range(4):
				sim.build_region_module("Europe",i,["server","gpu","liquid","suppression"][i])
			show_region_builder("Europe")
	var scenario_menu_capture := OS.get_cmdline_user_args().has("--capture-scenario-menu")
	var scenario_play_capture := OS.get_cmdline_user_args().has("--capture-scenario-play")
	var title_capture := OS.get_cmdline_user_args().has("--capture-title") or scenario_menu_capture
	if title_capture:
		show_title()
	if scenario_menu_capture:
		show_scenarios()
	if scenario_play_capture:
		sim.start_scenario("power")
		sim.tick()
		open_sidebar("Goals")
		refresh()
	var ransomware := OS.get_cmdline_user_args().has("--capture-ransomware")
	var showcase := OS.get_cmdline_user_args().has("--capture-showcase") or ransomware
	var team_capture := OS.get_cmdline_user_args().has("--capture-team")
	var lab_capture := OS.get_cmdline_user_args().has("--capture-lab")
	var campus_capture := OS.get_cmdline_user_args().has("--capture-campus")
	var goals_capture := OS.get_cmdline_user_args().has("--capture-goals")
	var locale_capture := OS.get_cmdline_user_args().has("--capture-locale")
	var settings_capture := OS.get_cmdline_user_args().has("--capture-settings")
	var rooms_capture := OS.get_cmdline_user_args().has("--capture-rooms")
	var stats_capture := OS.get_cmdline_user_args().has("--capture-stats")
	var immersion_capture := OS.get_cmdline_user_args().has("--capture-immersion")
	var exterior_capture := OS.get_cmdline_user_args().has("--capture-exterior")
	var night_capture := OS.get_cmdline_user_args().has("--capture-night")
	var market_capture := OS.get_cmdline_user_args().has("--capture-market")
	var pixel_campus := OS.get_cmdline_user_args().has("--capture-pixel-campus")
	var pixel_night := OS.get_cmdline_user_args().has("--capture-pixel-night")
	var premium_focus := OS.get_cmdline_user_args().has("--capture-premium-focus")
	var diorama_day := OS.get_cmdline_user_args().has("--capture-diorama-day")
	var diorama_detail := OS.get_cmdline_user_args().has("--capture-diorama-detail")
	var studio_day := OS.get_cmdline_user_args().has("--capture-studio-day")
	var studio_night := OS.get_cmdline_user_args().has("--capture-studio-night")
	var architecture_capture := OS.get_cmdline_user_args().has("--capture-architecture")
	var arch_exterior := OS.get_cmdline_user_args().has("--capture-architecture-exterior")
	var overview_capture := OS.get_cmdline_user_args().has("--capture-overview")
	var master_day := OS.get_cmdline_user_args().has("--capture-master-day")
	var master_night := OS.get_cmdline_user_args().has("--capture-master-night")
	var master_clean := OS.get_cmdline_user_args().has("--capture-master-clean")
	var master_detail := OS.get_cmdline_user_args().has("--capture-master-detail")
	var art_day := OS.get_cmdline_user_args().has("--capture-art-day")
	var art_night := OS.get_cmdline_user_args().has("--capture-art-night")
	var art_exterior := OS.get_cmdline_user_args().has("--capture-art-exterior")
	var art_overview := OS.get_cmdline_user_args().has("--capture-art-overview")
	sim.rng.seed = 42
	if showcase:
		sim.buy_at("server", Vector2i(1,2))
		sim.buy_at("firewall", Vector2i(0,2))
		sim.buy_at("cache", Vector2i(3,1))
		sim.buy_at("cooler", Vector2i(3,3))
		sim.buy_at("switch", Vector2i(2,2))
		sim.connect_at(Vector2i(2,0),Vector2i(2,2))
		sim.connect_at(Vector2i(2,2),Vector2i(1,2))
		sim.connect_at(Vector2i(2,2),Vector2i(0,2))
		sim.connect_at(Vector2i(2,2),Vector2i(3,1))
		sim.sign_contract(1)
		sim.start_cyber("Ransomware" if ransomware else "DDoS",4)
		sim.tick()
		if ransomware:
			for attempt in range(2):
				if sim.infected.is_empty():
					sim.tick()
			if sim.infected.is_empty():
				push_error("Ransomware capture requires a simulated infection")
				get_tree().quit(1)
				return
		select_sidebar(true)
		select_shop("Security")
		refresh()
	if team_capture or lab_capture:
		for i in range(3):
			sim.hire_staff()
		sim.assign_staff(2,"Security")
		sim.assign_staff(3,"Research")
		sim.automation = true
		sim.start_research("compute")
		sim.tick()
		open_sidebar("Lab" if lab_capture else "Team")
		refresh()
	if campus_capture or goals_capture:
		populate_campus(sim)
		open_sidebar("Goals" if goals_capture else "Rooms")
		refresh()
	if locale_capture:
		journal_open = true
		update_journal()
		open_sidebar("Goals")
		refresh()
	if rooms_capture or stats_capture or immersion_capture or exterior_capture or night_capture or pixel_campus or pixel_night or premium_focus or diorama_day or diorama_detail or studio_day or studio_night:
		populate_campus(sim)
		build_demo_rooms(sim)
		if stats_capture:
			for i in range(18):
				sim.tick()
		open_sidebar("Stats" if stats_capture else "Rooms")
		if immersion_capture:
			for id in sim.layout:
				var cell: Vector2i = sim.parse_cell(id)
				if (cell.x+cell.y)%2==0:
					sim.rotate_at(cell)
			map_view.phase = 6.0
		refresh()
	if exterior_capture or night_capture or pixel_night:
		map_view.exterior = exterior_capture or pixel_night
		map_view.lighting_mode = 2 if night_capture or pixel_night else 1
		refresh()
	if pixel_campus or pixel_night:
		if pixel_night:
			for i in range(8):
				sim.tick()
		set_shop_visible(false)
		map_view.zoom = 1.05
		open_sidebar("Goals" if pixel_campus else "Stats")
		refresh()
	if premium_focus:
		map_view.lighting_mode = 2
		toggle_focus()
		refresh()
	if diorama_day or diorama_detail or studio_day or studio_night:
		populate_diorama_showroom(sim)
		map_view.lighting_mode = 2 if studio_night else 1
		toggle_focus()
		if diorama_detail:
			map_view.reset_camera()
		refresh()
	if architecture_capture or arch_exterior or overview_capture or master_day or master_night or master_clean or master_detail or art_day or art_night or art_exterior or art_overview:
		populate_architecture_showroom(sim)
		map_view.exterior = arch_exterior or art_exterior
		map_view.lighting_mode = 2 if arch_exterior or master_night or art_night or art_exterior else 1
		map_view.overhead_visible = not (master_clean or art_day)
		if overview_capture or art_overview:
			for i in range(12):
				sim.tick()
			open_sidebar("Overview")
			set_shop_visible(false)
		else:
			toggle_focus()
		refresh()
	if art_day or art_night or art_overview:
		populate_premium_showroom(sim)
		refresh()
	if master_detail:
		await get_tree().process_frame
		map_view.zoom_at(1.12,map_view.size*0.5)
	if market_capture:
		inspect_equipment(Vector2i(0,0))
		refresh()
	if settings_capture:
		show_settings()
	await get_tree().create_timer(8.0 if architecture_capture or master_day or master_night or master_clean or master_detail or art_day or art_night or art_exterior or art_overview else (3.0 if diorama_detail or studio_day or studio_night or arch_exterior or overview_capture else 1.0)).timeout
	await RenderingServer.frame_post_draw
	if not title_capture and not hud_fits():
		push_error("HUD layout exceeds the visible viewport")
		get_tree().quit(1)
		return
	var preview := get_viewport().get_texture().get_image()
	if preview == null or preview.is_empty():
		get_tree().quit(1)
		return
	var filename := "DataCenterTycoon-Title.png" if title_capture else ("DataCenterTycoon-Ransomware.png" if ransomware else ("DataCenterTycoon-Showcase.png" if showcase else "DataCenterTycoon-Preview.png"))
	if team_capture:
		filename = "DataCenterTycoon-Team.png"
	elif lab_capture:
		filename = "DataCenterTycoon-Lab.png"
	elif campus_capture:
		filename = "DataCenterTycoon-Campus.png"
	elif goals_capture:
		filename = "DataCenterTycoon-Goals.png"
	elif locale_capture:
		filename = "DataCenterTycoon-" + locale + ".png"
	elif settings_capture:
		filename = "DataCenterTycoon-Settings.png"
	elif rooms_capture:
		filename = "DataCenterTycoon-Rooms.png"
	elif stats_capture:
		filename = "DataCenterTycoon-Stats.png"
	elif immersion_capture:
		filename = "DataCenterTycoon-Immersion.png"
	elif exterior_capture:
		filename = "DataCenterTycoon-Exterior.png"
	elif night_capture:
		filename = "DataCenterTycoon-Night.png"
	elif market_capture:
		filename = "DataCenterTycoon-Market.png"
	elif pixel_campus:
		filename = "DataCenterTycoon-PixelCampus.png"
	elif pixel_night:
		filename = "DataCenterTycoon-PixelNight.png"
	elif premium_focus:
		filename = "DataCenterTycoon-PremiumFocus.png"
	elif diorama_day:
		filename = "DataCenterTycoon-DioramaDay.png"
	elif diorama_detail:
		filename = "DataCenterTycoon-DioramaDetail.png"
	elif studio_day:
		filename = "DataCenterTycoon-StudioDay.png"
	elif studio_night:
		filename = "DataCenterTycoon-StudioNight.png"
	elif architecture_capture:
		filename = "DataCenterTycoon-Architecture.png"
	elif arch_exterior:
		filename = "DataCenterTycoon-ArchitectureExterior.png"
	elif overview_capture:
		filename = "DataCenterTycoon-Overview.png"
	elif master_day:
		filename = "DataCenterTycoon-MasterDay.png"
	elif master_night:
		filename = "DataCenterTycoon-MasterNight.png"
	elif master_clean:
		filename = "DataCenterTycoon-MasterClean.png"
	elif master_detail:
		filename = "DataCenterTycoon-MasterDetail.png"
	elif art_day:
		filename = "DataCenterTycoon-ArtDay.png"
	elif art_night:
		filename = "DataCenterTycoon-ArtNight.png"
	elif art_exterior:
		filename = "DataCenterTycoon-ArtExterior.png"
	elif art_overview:
		filename = "DataCenterTycoon-ArtOverview.png"
	if scenario_menu_capture:
		filename = "DataCenterTycoon-ScenarioMenu.png"
	elif scenario_play_capture:
		filename = "DataCenterTycoon-ScenarioPlay.png"
	if enterprise_capture:
		filename = "DataCenterTycoon-RegionalBuilder.png" if regional_capture else ("DataCenterTycoon-EnterpriseMarket.png" if enterprise_market_capture else "DataCenterTycoon-Enterprise.png")
	if polish_capture:
		filename = "DataCenterTycoon-Polish.png"
	var result := preview.save_png("res://build/" + filename)
	get_tree().quit(0 if result == OK else 1)

func hud_fits() -> bool:
	var screen := get_viewport_rect()
	return screen.encloses(log_panel.get_global_rect()) and screen.encloses(hud.get_global_rect())

func show_title() -> void:
	if is_instance_valid(title_layer):
		return
	running = false
	chosen_slot = save_slot
	refresh()
	hud.hide()
	title_layer = Control.new()
	add_child(title_layer)
	apply_audio()
	title_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color("#0c1b2c")
	title_layer.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var title_margin := MarginContainer.new()
	title_layer.add_child(title_margin)
	title_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left","right","top","bottom"]:
		title_margin.add_theme_constant_override("margin_"+side,36)
	var split := HBoxContainer.new()
	split.add_theme_constant_override("separation",24)
	title_margin.add_child(split)
	var right_space := Control.new()
	right_space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_space.size_flags_stretch_ratio = 2.0
	right_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	split.add_child(right_space)
	var demo := Simulation.new()
	populate_architecture_showroom(demo)
	var title_map := ConstructionMap.new()
	title_map.model = demo
	title_map.locale = locale
	title_map.cinematic = true
	title_map.graphics_quality = graphics_quality
	title_map.add_to_group("title_maps")
	title_map.lighting_mode = 1
	title_layer.add_child(title_map)
	title_layer.move_child(title_map,1)
	title_map.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title_map.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vignette := ColorRect.new()
	vignette.color = Color("#0c203012")
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_layer.add_child(vignette)
	title_layer.move_child(vignette,2)
	vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.add_child(center)
	split.move_child(center,0)
	var menu := panel_box(center)
	menu.custom_minimum_size = Vector2(360, 0)
	var menu_frame := (menu.get_parent() as PanelContainer).get_theme_stylebox("panel").duplicate() as StyleBoxFlat
	menu_frame.bg_color = Color("#17352ff5")
	menu_frame.border_color = Color("#d2b575")
	menu_frame.set_border_width_all(1)
	menu_frame.border_width_left = 3
	menu_frame.shadow_size = 12
	menu_frame.set_corner_radius_all(18)
	menu_frame.content_margin_left=16
	menu_frame.content_margin_right=16
	(menu.get_parent() as PanelContainer).add_theme_stylebox_override("panel",menu_frame)
	menu.add_theme_constant_override("separation", 5)
	var art := TextureRect.new()
	art.texture = PREMIUM_BRAND
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.custom_minimum_size = Vector2(328, 126)
	menu.add_child(art)
	var heading := label("DATA CENTER TYCOON", 24, BLUE)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu.add_child(heading)
	heading.hide()
	var sub := label("Win customers. Build your empire.", 18, GREEN)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu.add_child(sub)
	var start_button := action("Play demo chapter" if demo_mode else "New game", func(): new_game(); close_title())
	start_button.name="PrimaryNewGame"
	start_button.add_theme_color_override("font_color",Color("#ffdb83"))
	start_button.custom_minimum_size.y = 58
	start_button.add_theme_font_size_override("font_size",20)
	start_button.add_theme_stylebox_override("normal",premium_frame(Color("#426d60"),Color("#f0ce82"),true))
	menu.add_child(start_button)
	if not demo_mode:
		var intro:=label("Build a company from zero and grow into a global provider.",15,MUTED)
		intro.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		intro.custom_minimum_size.x=320
		menu.add_child(intro)
	title_continue=action("Continue",continue_company)
	title_continue.name="ContinueCompany"
	title_continue.disabled=not session_started and not has_continue_save(chosen_slot)
	menu.add_child(title_continue)
	var campaign_button := action("Campaign and scenarios",show_scenarios)
	campaign_button.name="CampaignGame"
	campaign_button.custom_minimum_size.y = 42
	campaign_button.add_theme_stylebox_override("normal",premium_frame(Color("#284e66"),Color("#78c8dc"),true))
	menu.add_child(campaign_button)
	campaign_button.visible=not demo_mode
	if not demo_mode:
		var sandbox_button:=action("Sandbox",func(): new_game("",true); close_title())
		sandbox_button.name="SandboxGame"
		menu.add_child(sandbox_button)
	var advanced:=VBoxContainer.new()
	advanced.name="TitleAdvanced"
	advanced.add_theme_constant_override("separation",5)
	menu.add_child(action("Game options",func(): advanced.visible=not advanced.visible))
	menu.add_child(advanced)
	advanced.hide()
	var difficulty_picker := OptionButton.new()
	for mode in Simulation.DIFFICULTIES:
		difficulty_picker.add_item(t(mode))
	difficulty_picker.select(Simulation.DIFFICULTIES.find(new_difficulty))
	difficulty_picker.set_meta("options_l10n",Simulation.DIFFICULTIES)
	difficulty_picker.item_selected.connect(func(index: int): new_difficulty = Simulation.DIFFICULTIES[index]; write_settings())
	style_option(difficulty_picker)
	advanced.add_child(difficulty_picker)
	var load_btn := action("Load saved company", func(): load_selected(false))
	load_btn.disabled = not SaveService.has_save(slot_path(false,chosen_slot))
	advanced.add_child(load_btn)
	var auto_load := action("Load autosave",func(): load_selected(true))
	auto_load.disabled = not SaveService.has_save(slot_path(true,chosen_slot))
	advanced.add_child(auto_load)
	var slots := OptionButton.new()
	for index in range(3):
		slots.add_item(t("Save slot %d") % (index+1))
	slots.select(chosen_slot)
	slots.set_meta("slot_options",true)
	slots.item_selected.connect(func(index: int): chosen_slot = index; load_btn.disabled = not SaveService.has_save(slot_path(false,chosen_slot)); auto_load.disabled = not SaveService.has_save(slot_path(true,chosen_slot)); title_continue.disabled=not (session_started and chosen_slot==save_slot) and not has_continue_save(chosen_slot))
	style_option(slots)
	advanced.add_child(slots)
	var languages := OptionButton.new()
	for name_text in ["English","한국어","日本語","简体中文"]:
		languages.add_item(name_text)
	languages.select(L10N.LANGS.find(locale))
	languages.item_selected.connect(func(index: int): change_locale(L10N.LANGS[index]))
	style_option(languages)
	menu.add_child(languages)
	menu.move_child(languages,advanced.get_index()-1)
	auto_setting = action("",func(): autosave = not autosave; write_settings(); refresh_audio_buttons())
	advanced.add_child(auto_setting)
	var toggles := HBoxContainer.new()
	advanced.add_child(toggles)
	music_button = action("", func(): audio.toggle_music(); music_enabled = audio.music_enabled; write_settings(); refresh_audio_buttons())
	music_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	toggles.add_child(music_button)
	effects_button = action("", func(): audio.toggle_effects(); effects_enabled = audio.effects_enabled; write_settings(); refresh_audio_buttons())
	effects_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	toggles.add_child(effects_button)
	refresh_audio_buttons()
	menu.add_child(action("Settings",show_settings))
	menu.add_child(action("Exit game", func(): get_tree().quit()))
	var version := label("v1.0 RC55  /  Premium Edition", 12, MUTED)
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu.add_child(version)

func refresh_audio_buttons() -> void:
	if not is_instance_valid(music_button) or not is_instance_valid(effects_button):
		return
	music_button.text = t("Music: ON" if audio.music_enabled else "Music: OFF")
	effects_button.text = t("Effects: ON" if audio.effects_enabled else "Effects: OFF")
	if is_instance_valid(auto_setting):
		auto_setting.text = t("Autosave: ON" if autosave else "Autosave: OFF")

func close_title() -> void:
	if is_instance_valid(title_layer):
		title_layer.hide()
		title_layer.queue_free()
		title_layer = null
		hud.show()
		apply_audio()

func migrate_legacy_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		return
	var current_dir := ProjectSettings.globalize_path("user://").trim_suffix("/")
	var old_save := current_dir.get_base_dir().path_join("SERVER PANIC").path_join("server_panic_v1.json")
	if FileAccess.file_exists(old_save):
		var result := DirAccess.copy_absolute(old_save,ProjectSettings.globalize_path(SAVE_PATH))
		if result != OK:
			push_warning("Legacy save copy failed; original remains intact.")

func setup_soc(parent: VBoxContainer) -> void:
	soc_panel = VBoxContainer.new()
	parent.add_child(soc_panel)
	soc_panel.add_child(label("Security operations", 20, BLUE))
	soc_status = label("",13,INK)
	soc_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	soc_panel.add_child(soc_status)
	soc_meter = ProgressBar.new()
	soc_meter.max_value = 5
	soc_meter.show_percentage = false
	soc_meter.custom_minimum_size.y = 12
	soc_panel.add_child(soc_meter)
	for kind in ["mitigate","contain","restore"]:
		var key: String = kind
		var button := action("",func(): sim.respond(key); refresh())
		response_buttons[key] = button
		soc_panel.add_child(button)
	soc_panel.add_child(action("Isolate device",func(): map_view.select_isolate()))
	research_button = action("",func(): sim.research_defense(); refresh())
	soc_panel.add_child(research_button)
	var help := label("One paid response per day. Isolate infected devices, then restore. Research improves defense.",12,MUTED)
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	soc_panel.add_child(help)
	soc_panel.hide()

func select_sidebar(show_soc: bool) -> void:
	open_sidebar("SOC" if show_soc else "Clients")

func refresh_soc() -> void:
	if not is_instance_valid(soc_status):
		return
	soc_status.text = t("%s | Threat %d/5\nDetection %d%% | %d infected\n%d isolated | %d days remaining") % [t(sim.incident),sim.cyber_stage,sim.detection_score(),sim.infected.size(),sim.isolated.size(),sim.incident_days]
	soc_status.add_theme_color_override("font_color", RED if sim.cyber_active() or not sim.infected.is_empty() else GREEN)
	soc_meter.value = sim.cyber_stage
	soc_tab.text = t("SOC") + (" !" if sim.cyber_active() or not sim.infected.is_empty() else "")
	soc_tab.modulate = Color("#ffc4b9") if sim.cyber_active() else Color.WHITE
	var names := {"mitigate":"Mitigate traffic","contain":"Contain threat","restore":"Restore devices"}
	for key in response_buttons:
		var btn: Button = response_buttons[key]
		btn.text = "%s  $%d" % [t(names[key]),sim.response_cost(key)]
		btn.disabled = not sim.can_respond(key)
	research_button.text = t("Research L%d  $%d") % [sim.research_level+1,sim.research_cost()] if sim.research_level<3 else t("Research maxed")
	research_button.disabled = sim.research_level>=3 or sim.cash<sim.research_cost()

func open_sidebar(key: String) -> void:
	if current_sidebar!=key and is_instance_valid(focus_sidebar):
		focus_sidebar.set_deferred("scroll_vertical",0)
	current_sidebar = key
	clients_panel.visible = key == "Clients"
	soc_panel.visible = key == "SOC"
	staff_panel.visible = key == "Team"
	tech_panel.visible = key == "Lab"
	goals_panel.visible = key == "Goals"
	rooms_panel.visible = key == "Rooms"
	analytics_panel.visible = key == "Stats"
	inspector_panel.visible = key == "Device"
	overview_panel.visible = key == "Overview"
	enterprise_panel.visible = key == "Enterprise"
	if is_instance_valid(strategy_panel):
		strategy_panel.visible=key=="Strategy"
	if key!="Device":
		sale_armed = false
	var active_group: String="Operate"
	for group in SIDEBAR_GROUPS:
		if key in SIDEBAR_GROUPS[group]:
			active_group=group
	for group in sidebar_group_buttons:
		var group_button: Button=sidebar_group_buttons[group]
		group_button.modulate=Color("#a2efd3") if group==active_group else Color.WHITE
	if is_instance_valid(sidebar_context):
		sidebar_context.text=t({"Operate":"Run the business and respond to incidents.","Build & grow":"Develop your facilities, staff and technology.","Progress":"Track objectives and operating history."}[active_group])
	for tab in sidebar_tabs:
		var tab_button: Button = sidebar_tabs[tab]
		tab_button.visible=tab in SIDEBAR_GROUPS[active_group]
		tab_button.modulate = Color.WHITE
		tab_button.add_theme_stylebox_override("normal",premium_frame(Color("#365958"),Color("#b1d3bc"),true) if tab==key else premium_frame(Color("#2d3c45"),Color("#46565d"),true))
	if sim.cyber_active():
		soc_tab.modulate = Color("#ffc4b9")

func setup_staff(parent: VBoxContainer) -> void:
	staff_panel = VBoxContainer.new()
	parent.add_child(staff_panel)
	staff_panel.add_child(label("Your crew",22,BLUE))
	staff_summary = label("",13,MUTED)
	staff_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	staff_panel.add_child(staff_summary)
	hire_button = action("Hire employee  $600",func(): sim.hire_staff(); refresh())
	staff_panel.add_child(hire_button)
	auto_button = action("",func(): sim.automation = not sim.automation; refresh())
	staff_panel.add_child(auto_button)
	repair_button = action("Maintenance  $250",func(): sim.repair_facility(); refresh())
	staff_panel.add_child(repair_button)
	staff_list = VBoxContainer.new()
	staff_panel.add_child(staff_list)
	staff_panel.hide()

var _staff_ui_signature: String = ""

func refresh_staff() -> void:
	if not is_instance_valid(staff_summary):
		return
	staff_summary.text = t("%d / %d crew  |  Payroll $%d/day\nFacility wear %.1f%%") % [sim.staff.size(),Simulation.MAX_STAFF,sim.payroll(),sim.wear]
	hire_button.disabled = sim.cash<600 or sim.staff.size()>=Simulation.MAX_STAFF
	repair_button.disabled = sim.cash<250 or sim.wear<=0.0
	auto_button.text = t("Auto response: ON" if sim.automation else "Auto response: OFF")
	auto_button.modulate = Color("#b9e9d8") if sim.automation else Color.WHITE
	var signature: String = str(sim.get_instance_id())+"|"+locale+"|"+str(mini(sim.cash,1400))+"|"+JSON.stringify(sim.staff)+"|"+JSON.stringify(sim.strategy.snapshot())
	if signature==_staff_ui_signature:
		return
	_staff_ui_signature = signature
	for child in staff_list.get_children():
		staff_list.remove_child(child)
		child.queue_free()
	for worker in sim.staff:
		var id: int = worker.id
		var entry := panel_box(staff_list)
		var top := HBoxContainer.new()
		entry.add_child(top)
		var name_label := label("%s  L%d" % [worker.name,worker.skill],15,BLUE)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top.add_child(name_label)
		var dismiss := action("Fire",func(): sim.dismiss_staff(id); refresh())
		dismiss.custom_minimum_size = Vector2(45,24)
		top.add_child(dismiss)
		var row := HBoxContainer.new()
		entry.add_child(row)
		var role := OptionButton.new()
		role.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for value in Simulation.ROLES:
			role.add_item(t(value))
		role.select(Simulation.ROLES.find(worker.role))
		role.item_selected.connect(func(index: int): sim.assign_staff(id,Simulation.ROLES[index]); refresh.call_deferred())
		for state in ["normal","hover","pressed","disabled","focus"]:
			if hire_button.has_theme_stylebox_override(state):
				role.add_theme_stylebox_override(state,hire_button.get_theme_stylebox(state))
		role.add_theme_color_override("font_color",INK)
		role.add_theme_color_override("font_hover_color",INK)
		role.add_theme_color_override("font_pressed_color",INK)
		row.add_child(role)
		row.add_child(label("$%d/d" % sim.staff_salary(worker),12,MUTED))
		var rank: int = int(worker.get("rank",0))
		var promotion := action(t("Promote") + "  R%d · $%d" % [rank+1,800+rank*600],func(): sim.promote_staff(id); refresh.call_deferred())
		promotion.disabled = not sim.can_promote(worker)
		entry.add_child(promotion)
		if sim.strategy.enabled:
			var trained: bool=sim.strategy.certification(worker)>0
			var train:=action("Certified" if trained else "Train employee  $700",func(): sim.strategy.train(sim,id); refresh.call_deferred())
			train.disabled=trained or not sim.strategy.training.is_empty() or sim.cash<700
			entry.add_child(train)

func setup_tech(parent: VBoxContainer) -> void:
	tech_panel = VBoxContainer.new()
	parent.add_child(tech_panel)
	tech_panel.add_child(label("Technology lab",22,BLUE))
	tech_status = label("",13,MUTED)
	tech_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tech_panel.add_child(tech_status)
	for key in ["compute","efficiency","cooling"]:
		var name_key: String = key
		var button := action("",func(): sim.start_research(name_key); refresh())
		button.custom_minimum_size.y = 54
		tech_buttons[key] = button
		tech_panel.add_child(button)
	var note := label("Assign staff to Research. Projects finish over game days; one project at a time.",12,MUTED)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tech_panel.add_child(note)
	tech_panel.hide()

func refresh_tech() -> void:
	if not is_instance_valid(tech_status):
		return
	tech_status.text = t("Research skill: %d") % sim.staff_skill("Research") + "\n" + (t("No active project") if sim.research_job.is_empty() else "%s  %d/%d" % [t(sim.research_job.capitalize()),sim.research_progress,3+int(sim.tech[sim.research_job])*2])
	if sim.strategy.research_bonus()>0:
		tech_status.text+="\n"+t("Specialization research bonus +%d") % sim.strategy.research_bonus()
	var descriptions := {"compute":"+20% compute / level","efficiency":"-8% power / level","cooling":"+15% cooling / level"}
	for key in tech_buttons:
		var button: Button = tech_buttons[key]
		var level: int = sim.tech[key]
		button.text = "%s  L%d  %s\n%s" % [t(key.capitalize()),level,"MAX" if level==3 else "$%d" % sim.tech_cost(key),t(descriptions[key])]
		button.disabled = level>=3 or sim.cash<sim.tech_cost(key) or not sim.research_job.is_empty() or sim.staff_skill("Research")==0

func t(value: String) -> String:
	return L10N.phrase(value,locale)

func read_settings() -> void:
	var config := ConfigFile.new()
	if config.load(LaunchProfile.settings_path(demo_mode))==OK:
		locale = str(config.get_value("game","locale","en"))
		autosave = bool(config.get_value("game","autosave",true))
		save_slot = clampi(int(config.get_value("game","slot",0)),0,2)
		new_difficulty = str(config.get_value("game","difficulty","Standard"))
		campaign_unlocked = clampi(int(config.get_value("campaign","unlocked",0)),0,5)
		var stored_records = config.get_value("campaign","best_days",{})
		if stored_records is Dictionary:
			scenario_best_days = stored_records.duplicate()
		var stored_medals = config.get_value("campaign","best_medals",{})
		if stored_medals is Dictionary:
			scenario_best_medals = stored_medals.duplicate()
		local_achievements=LaunchProfile.merge_ids([],config.get_value("profile","achievements",[]))
		fullscreen = bool(config.get_value("game","fullscreen",false))
		window_choice = clampi(int(config.get_value("game","window",0)),0,2)
		graphics_quality = clampi(int(config.get_value("game","graphics_quality",1)),0,2)
		music_enabled = bool(config.get_value("game","music_enabled",true))
		effects_enabled = bool(config.get_value("game","effects_enabled",true))
		music_volume = clampf(float(config.get_value("game","music_volume",0.65)),0.0,1.0)
		effects_volume = clampf(float(config.get_value("game","effects_volume",0.8)),0.0,1.0)
		ambient_volume = clampf(float(config.get_value("game","ambient_volume",0.45)),0.0,1.0)
	if not new_difficulty in Simulation.DIFFICULTIES:
		new_difficulty = "Standard"
	if not locale in L10N.LANGS:
		locale = "en"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--locale=") and argument.trim_prefix("--locale=") in L10N.LANGS:
			locale = argument.trim_prefix("--locale=")

func write_settings() -> void:
	if qa_mode:
		return
	var config := ConfigFile.new()
	config.set_value("game","locale",locale)
	config.set_value("game","autosave",autosave)
	config.set_value("game","slot",save_slot)
	config.set_value("game","difficulty",new_difficulty)
	config.set_value("campaign","unlocked",campaign_unlocked)
	config.set_value("campaign","best_days",scenario_best_days)
	config.set_value("campaign","best_medals",scenario_best_medals)
	config.set_value("profile","achievements",local_achievements)
	config.set_value("game","fullscreen",fullscreen)
	config.set_value("game","window",window_choice)
	config.set_value("game","graphics_quality",graphics_quality)
	config.set_value("game","music_enabled",music_enabled)
	config.set_value("game","effects_enabled",effects_enabled)
	config.set_value("game","music_volume",music_volume)
	config.set_value("game","effects_volume",effects_volume)
	config.set_value("game","ambient_volume",ambient_volume)
	if config.save(LaunchProfile.settings_path(demo_mode))!=OK:
		push_warning("Settings save failed.")

func apply_font() -> void:
	if locale=="en":
		game_theme.default_font = font_regular
	else:
		var font := SystemFont.new()
		font.font_names = PackedStringArray(["Noto Sans CJK KR" if locale=="ko" else ("Noto Sans CJK JP" if locale=="ja" else "Noto Sans CJK SC"),"Malgun Gothic","Yu Gothic","Microsoft YaHei","Arial Unicode MS"])
		game_theme.default_font = font

func change_locale(value: String) -> void:
	if not value in L10N.LANGS:
		return
	locale = value
	map_view.locale = locale
	apply_font()
	update_journal()
	write_settings()
	retranslate(self)
	refresh()
	if is_instance_valid(title_layer):
		refresh_audio_buttons()

func retranslate(node: Node) -> void:
	if node is ConstructionMap:
		node.locale = locale
	if node is OptionButton and node.has_meta("options_l10n"):
		var options: Array = node.get_meta("options_l10n")
		for index in range(options.size()):
			node.set_item_text(index,t(options[index]))
	if node is OptionButton and node.has_meta("slot_options"):
		for index in range(3):
			node.set_item_text(index,t("Save slot %d") % (index+1))
	if node is Button and node.has_meta("icon_l10n"):
		node.tooltip_text = t(str(node.get_meta("icon_l10n")))
	if node.has_meta("l10n") and (node is Label or node is Button):
		node.text = t(str(node.get_meta("l10n")))
	for child in node.get_children():
		retranslate(child)

func setup_goals(parent: VBoxContainer) -> void:
	goals_panel = VBoxContainer.new()
	parent.add_child(goals_panel)
	scenario_header = label("Scenario objectives",20,BLUE)
	goals_panel.add_child(scenario_header)
	scenario_label = label("",13,INK)
	scenario_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	goals_panel.add_child(scenario_label)
	scenario_next = action("Choose another scenario",show_title)
	goals_panel.add_child(scenario_next)
	scenario_retry = action("Retry scenario",confirm_scenario_retry)
	goals_panel.add_child(scenario_retry)
	goals_panel.add_child(label("Tutorial",20,BLUE))
	tutorial_label = label("",14,INK)
	tutorial_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	goals_panel.add_child(tutorial_label)
	tutorial_button = action("",func(): 
		if sim.tutorial_skipped or sim.tutorial_step>=Simulation.TUTORIAL.size():
			sim.tutorial_skipped = false
			sim.tutorial_step = 0
		else:
			sim.tutorial_skipped = true
		refresh())
	goals_panel.add_child(tutorial_button)
	goals_panel.add_child(label("Cloud champion",20,BLUE))
	victory_label = label("",13,INK)
	victory_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	goals_panel.add_child(victory_label)
	achievement_summary=label("",13,BLUE)
	achievement_summary.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	goals_panel.add_child(achievement_summary)
	goals_panel.add_child(label("Growth missions",20,BLUE))
	for i in range(Simulation.MISSIONS.size()):
		var index: int = i
		var item: Dictionary = Simulation.MISSIONS[i]
		var card := panel_box(goals_panel)
		card.add_child(label(item.title,15,BLUE))
		var detail := label(item.goal,12,MUTED)
		detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card.add_child(detail)
		mission_details[index]=detail
		var button := action("",func(): sim.claim_mission(index); refresh())
		card.add_child(button)
		mission_buttons[i] = button
	goals_panel.hide()

func populate_campus(model: Simulation) -> void:
	model.cash = 100000
	while model.grid_size<8:
		model.expand()
	for y in range(3):
		for x in range(3):
			model.set_zone(Vector2i(x+4,y),"SOC")
			model.set_zone(Vector2i(x+4,y+3),"Office")
			model.set_zone(Vector2i(x,y+4),"Break")
	for pos in [Vector2i(0,1),Vector2i(1,1),Vector2i(2,1),Vector2i(3,1)]:
		if model.buy_at("server",pos):
			model.connect_at(Vector2i(2,0),pos)
	for pos in [Vector2i(0,2),Vector2i(1,2)]:
		if model.buy_at("database",pos):
			model.connect_at(Vector2i(2,0),pos)
	for pos in [Vector2i(3,0),Vector2i(3,2)]:
		if model.buy_at("network",pos):
			model.connect_at(Vector2i(2,0),pos)
	model.buy_at("generator",Vector2i(3,4))
	model.buy_at("generator",Vector2i(3,5))
	model.buy_at("cooler",Vector2i(2,3))
	model.buy_at("cooler",Vector2i(3,3))
	while model.staff.size()<3:
		model.hire_staff()
	model.assign_staff(2,"Security")
	model.assign_staff(3,"Research")
	model.sign_contract(1)
	model.update_tutorial()

func refresh_goals() -> void:
	if not is_instance_valid(tutorial_label):
		return
	victory_label.text = t("Champion achieved!") if sim.victory else t("9x9 facility · 4 clients · 3200 RPS · 80 reputation · 5 profitable days at 99% uptime") + "\n" + t("Stable days: %d/5") % mini(sim.stable_days,5)
	if sim.strategy.customer_driven and not sim.victory:
		victory_label.text=t("9x9 facility · 3 completed customer leases · 3200 RPS · 80 reputation · 5 profitable days at 99% uptime")+"\n"+t("Stable days: %d/5") % mini(sim.stable_days,5)
	if mission_details.has(1):
		mission_details[1].text=t("Win a competitive customer bid" if sim.strategy.customer_driven else str(Simulation.MISSIONS[1].goal))
	var item: Dictionary = ScenarioCatalog.find(sim.scenario_id)
	scenario_header.visible = not item.is_empty()
	scenario_label.visible = not item.is_empty()
	scenario_next.visible = not item.is_empty() and sim.scenario_state!="active"
	scenario_retry.visible = not item.is_empty() and sim.scenario_state=="failed"
	if not item.is_empty():
		var progress: String = sim.scenario_progress(locale)
		var state_text := t("Scenario complete!" if sim.scenario_state=="won" else ("Scenario failed." if sim.scenario_state=="failed" else "In progress"))
		var limit_text: String = t("Day %d / %d") % [sim.day,int(item.days)] if int(item.days)>0 else t("No deadline")
		scenario_label.text = "%s\n%s · %s\n%s\n%s\n%s" % [t(str(item.title)),state_text,limit_text,t(str(item.brief)),t(sim.campaign_goal(item)),progress]
		if sim.scenario_state=="won":
			if demo_mode:
				scenario_label.text += "\n"+t("Demo complete. Thank you for playing!")
			scenario_label.text += "\n"+t("Completed on day %d · Reward $%d") % [sim.scenario_completed_day,int(item.reward)]
			if sim.campaign_medal>0:
				scenario_label.text += "\n"+t("Completion medal: %s") % t(["","Bronze","Silver","Gold"][sim.campaign_medal])
		elif sim.scenario_state=="failed" and not sim.scenario_failure.is_empty():
			scenario_label.text += "\n"+t(sim.scenario_failure)
		elif item.has("event") and not sim.scenario_event_started:
			scenario_label.text += "\n"+t("Incoming incident: %s · Day %d") % [t(str(item.event)),int(item.event_day)]
		scenario_label.add_theme_color_override("font_color",GREEN if sim.scenario_state=="won" else (RED if sim.scenario_state=="failed" else INK))
	var done: bool = sim.tutorial_step>=Simulation.TUTORIAL.size()
	var message: String = t("Tutorial complete!") if done else "%d/%d · %s" % [sim.tutorial_step+1,Simulation.TUTORIAL.size(),t(Simulation.TUTORIAL[sim.tutorial_step])]
	if sim.strategy.customer_driven and sim.tutorial_step==3 and not done:
		message="%d/%d · %s" % [sim.tutorial_step+1,Simulation.TUTORIAL.size(),t("Open Clients, prepare capacity and win a customer bid.")]
	tutorial_label.text = message
	tutorial_button.text = t("Review" if done or sim.tutorial_skipped else "Skip")
	tutorial_button.disabled = done and not sim.tutorial_skipped
	tutorial_banner.visible = not done and not sim.tutorial_skipped
	tutorial_banner.text = t("Tutorial") + "  " + message
	if not item.is_empty():
		tutorial_banner.visible = true
		tutorial_banner.text = t(str(item.title)) + "  ·  " + t("Scenario complete!" if sim.scenario_state=="won" else ("Scenario failed." if sim.scenario_state=="failed" else "In progress"))
	for index in mission_buttons:
		var button: Button = mission_buttons[index]
		var claimed: bool = index in sim.claimed_missions
		var ready: bool = sim.mission_ready(index)
		button.text = "%s  $%d" % [t("Claimed" if claimed else ("Claim" if ready else "In progress")),Simulation.MISSIONS[index].reward]
		button.disabled = claimed or not ready
		button.modulate = Color("#a8e1c5") if ready and not claimed else Color.WHITE

func setup_rooms(parent: VBoxContainer) -> void:
	rooms_panel = VBoxContainer.new()
	parent.add_child(rooms_panel)
	rooms_panel.add_child(label("Room planning",20,BLUE))
	var decor:=panel_box(rooms_panel)
	decor.add_child(label("Furnish your workplace",18,GREEN))
	var decor_hint:=label("Replace existing furniture in a compatible room.",13,MUTED)
	decor_hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	decor.add_child(decor_hint)
	for index in range(Simulation.FURNITURE.size()):
		var choice: int=index
		var item: Dictionary=Simulation.FURNITURE[index]
		var button:=action("",func(): map_view.select_furniture(choice); refresh())
		button.text=t(str(item.name))+" · $%d" % int(item.price)
		button.custom_minimum_size.y=48
		button.icon=ConstructionMap.furniture_art(index)
		button.expand_icon=true
		button.add_theme_constant_override("icon_max_width",52)
		decor.add_child(button)
		furniture_buttons[index]=button
	var note := label("Build a room by selecting two opposite corners. Minimum 2x2.",13,MUTED)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rooms_panel.add_child(note)
	for zone in Simulation.ZONES:
		var key: String = zone
		var button := action("",func(): map_view.select_room(key); refresh())
		rooms_panel.add_child(button)
		room_build_buttons[key] = button
	rooms_panel.add_child(action("Demolish room",func(): map_view.select_room("Demolish")))
	rooms_panel.add_child(action("Toggle walls",func(): map_view.walls_visible = not map_view.walls_visible))
	rooms_panel.add_child(label("Open floor zones",15,MUTED))
	for zone in Simulation.ZONES:
		var key: String = zone
		var button := action("",func(): map_view.select_zone(key); refresh())
		rooms_panel.add_child(button)
		zone_buttons[key] = button
	room_status = label("",13,INK)
	room_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rooms_panel.add_child(room_status)
	rooms_panel.hide()

func refresh_rooms() -> void:
	if not is_instance_valid(room_status):
		return
	for index in furniture_buttons:
		var item: Dictionary=Simulation.FURNITURE[index]
		var button: Button=furniture_buttons[index]
		button.text=t(str(item.name))+" · $%d" % int(item.price)
		button.disabled=sim.cash<int(item.price)
		button.modulate=Color("#b8eed0") if map_view.furnishing_choice==index else Color.WHITE
	for zone in room_build_buttons:
		var button: Button = room_build_buttons[zone]
		button.text = t("Build") + " " + t(zone) + "  $610+"
		button.modulate = Color("#b7dcef") if map_view.room_mode==zone else Color.WHITE
	for zone in zone_buttons:
		var count := 0
		for id in sim.zones:
			if sim.zones[id]==zone and not sim.layout.has(id):
				count += 1
		var button: Button = zone_buttons[zone]
		button.text = t(zone) + ("  %d" % count if zone!="Server" else "")
		button.modulate = Color("#b7dcef") if map_view.zone_mode==zone else Color.WHITE
	room_status.text = t("Rooms: %d") % sim.rooms.size() + "\n" + "%s +%d | %s +%d | %s +%d" % [t("Operations"),sim.zone_bonus("Operations"),t("Security"),sim.zone_bonus("Security"),t("Research"),sim.zone_bonus("Research")]

func slot_path(auto: bool, slot: int = -1) -> String:
	return LaunchProfile.slot_path(save_slot if slot<0 else slot,auto,demo_mode)

func load_selected(auto: bool) -> void:
	if load_from(slot_path(auto,chosen_slot)):
		save_slot = chosen_slot
		write_settings()
		close_title()

func update_journal() -> void:
	log_view.visible = journal_open
	journal_toggle.text = t("Company journal") + ("  −" if journal_open else "  +")

func style_option(option: OptionButton) -> void:
	for state in ["normal","hover","pressed","disabled"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#3c625f") if state=="hover" else Color("#284751")
		style.border_color = Color("#587b7c")
		style.set_border_width_all(1)
		style.set_corner_radius_all(0)
		style.content_margin_left = 10
		style.content_margin_right = 10
		option.add_theme_stylebox_override(state,style)
	for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		option.add_theme_color_override(state,INK)

func apply_window() -> void:
	if DisplayServer.get_name()=="headless":
		return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture-"):
			return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
	if not fullscreen:
		var sizes := [Vector2i(1280,800),Vector2i(1440,900),Vector2i(1920,1200)]
		var screen_size := DisplayServer.screen_get_usable_rect().size
		var desired: Vector2i = sizes[window_choice]
		var scale_factor := minf(1.0,minf(float(screen_size.x)/desired.x,float(screen_size.y)/desired.y))
		DisplayServer.window_set_size(Vector2i(Vector2(desired)*scale_factor))

func apply_audio() -> void:
	audio.music.volume_db = -80.0 if music_volume==0.0 else linear_to_db(music_volume)-18.0
	audio.effects.volume_db = -80.0 if effects_volume==0.0 else linear_to_db(effects_volume)-10.0
	var in_game: bool = not is_instance_valid(title_layer) or not title_layer.visible
	audio.set_ambience(ambient_volume,sim.power_draw()/maxf(1.0,sim.power_supply()),in_game)
	var stress: float = clampf(maxf(1.0-sim.power_factor(),maxf(1.0-sim.thermal_factor(),1.0-sim.uptime/100.0))*2.0,0.0,1.0)
	audio.set_context(sim.incident,stress,in_game,music_volume)

func show_settings() -> void:
	if is_instance_valid(settings_layer):
		return
	running = false
	refresh()
	settings_layer = Control.new()
	add_child(settings_layer)
	settings_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color("#0b1724dd")
	settings_layer.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	settings_layer.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var menu := panel_box(center)
	menu.custom_minimum_size.x = 460
	menu.add_theme_constant_override("separation",12)
	menu.add_child(label("Settings",28,BLUE))
	var screen := CheckButton.new()
	screen.text = t("Fullscreen")
	screen.button_pressed = fullscreen
	screen.toggled.connect(func(value: bool): fullscreen = value; apply_window(); write_settings())
	menu.add_child(screen)
	var resolution := OptionButton.new()
	for value in ["1280 × 800","1440 × 900","1920 × 1200"]:
		resolution.add_item(value)
	resolution.select(window_choice)
	resolution.item_selected.connect(func(index: int): window_choice = index; apply_window(); write_settings())
	style_option(resolution)
	menu.add_child(label("Window size",15,MUTED))
	menu.add_child(resolution)
	var quality := OptionButton.new()
	for mode in ["Low","Balanced","High"]:
		quality.add_item(t(mode))
	quality.select(graphics_quality)
	style_option(quality)
	quality.item_selected.connect(func(index: int):
		graphics_quality=index
		map_view.graphics_quality=index
		map_view.queue_redraw()
		for view in get_tree().get_nodes_in_group("title_maps"):
			view.graphics_quality=index
		write_settings())
	menu.add_child(label("Graphics quality",15,MUTED))
	menu.add_child(quality)
	for key in ["Music volume","Effects volume","Ambience volume"]:
		var channel: String = key
		menu.add_child(label(key,15,MUTED))
		var slider := HSlider.new()
		slider.min_value = 0.0
		slider.max_value = 1.0
		slider.step = 0.05
		slider.value = music_volume if channel=="Music volume" else (effects_volume if channel=="Effects volume" else ambient_volume)
		slider.value_changed.connect(func(value: float):
			if channel=="Music volume":
				music_volume = value
			elif channel=="Effects volume":
				effects_volume = value
			else:
				ambient_volume = value
			apply_audio()
			write_settings())
		menu.add_child(slider)
	menu.add_child(action("Close",func(): settings_layer.hide(); settings_layer.queue_free(); settings_layer = null))

func build_demo_rooms(model: Simulation) -> void:
	model.construct_room(Vector2i(4,0),Vector2i(6,2),"SOC")
	model.construct_room(Vector2i(4,3),Vector2i(6,5),"Office")
	model.construct_room(Vector2i(0,4),Vector2i(2,6),"Break")

func setup_analytics(parent: VBoxContainer) -> void:
	analytics_panel = VBoxContainer.new()
	parent.add_child(analytics_panel)
	analytics_panel.add_child(label("Company analytics",20,BLUE))
	analytics_summary = label("",13,INK)
	analytics_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	analytics_panel.add_child(analytics_summary)
	var select_metric := OptionButton.new()
	var fields := ["profit","revenue","expenses","cash","traffic","uptime"]
	var names := ["DAILY PROFIT","Revenue","Expenses","CASH","TRAFFIC","AVAILABILITY"]
	for name_text in names:
		select_metric.add_item(t(name_text))
	select_metric.set_meta("options_l10n",names)
	style_option(select_metric)
	select_metric.item_selected.connect(func(index: int): history_chart.field = fields[index]; history_chart.queue_redraw())
	analytics_panel.add_child(select_metric)
	var periods := HBoxContainer.new()
	for value in [7,30,90]:
		var days: int = value
		var button := action("%dd" % days,func(): history_chart.period = days; history_chart.queue_redraw())
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		periods.add_child(button)
	analytics_panel.add_child(periods)
	history_chart = HistoryChart.new()
	history_chart.model = sim
	analytics_panel.add_child(history_chart)
	var note := label("Daily operating results. Construction and mission rewards are reflected in cash, not operating profit.",12,MUTED)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	analytics_panel.add_child(note)
	analytics_panel.hide()

func refresh_analytics() -> void:
	if not is_instance_valid(history_chart):
		return
	history_chart.model = sim
	history_chart.queue_redraw()
	if sim.history.is_empty():
		analytics_summary.text = t("Advance a day to collect statistics.")
		return
	var latest: Dictionary = sim.history[-1]
	var total: int = 0
	var mean: float = 0.0
	var rows: Array = sim.history.slice(maxi(0,sim.history.size()-30))
	for row in rows:
		total += int(row.profit)
		mean += float(row.uptime)
	analytics_summary.text = t("Revenue") + " $%d\n" % int(latest.revenue) + t("Expenses") + " $%d\n" % int(latest.expenses) + t("Period profit") + " (30d) $%d\n" % total + t("Average uptime") + " %.1f%% (%dd)" % [mean/rows.size(),rows.size()]

func toolbar_icon(index: int) -> AtlasTexture:
	var texture := AtlasTexture.new()
	texture.atlas = TOOLBAR_ART
	texture.region = Rect2(index*24,0,24,24)
	texture.filter_clip = true
	return texture

func tool_action(value: String,index: int,callback: Callable) -> Button:
	var button := action(value,callback)
	button.icon = toolbar_icon(index)
	button.expand_icon = true
	button.custom_minimum_size.y = 36
	button.add_theme_constant_override("icon_max_width",20)
	button.add_theme_font_size_override("font_size",13)
	return button

func refresh_mode_buttons() -> void:
	if not is_instance_valid(map_view):
		return
	var modes := {"move":map_view.moving,"rotate":map_view.rotating,"wire":map_view.wiring,"heat":map_view.heat_view,"isolate":map_view.isolating}
	for key in mode_buttons:
		var btn: Button = mode_buttons[key]
		btn.modulate = Color.WHITE
		btn.add_theme_stylebox_override("normal",premium_frame(Color("#3f655d"),Color("#e4c57b"),true) if modes.get(key,false) else premium_frame(Color("#2d3c45"),Color("#46565d"),true))
		btn.tooltip_text = t(str(btn.get_meta("icon_l10n",btn.get_meta("l10n",btn.text))))

func setup_inspector(parent: VBoxContainer) -> void:
	inspector_panel = VBoxContainer.new()
	parent.add_child(inspector_panel)
	inspector_panel.add_child(label("Equipment details",20,BLUE))
	inspector_art = TextureRect.new()
	inspector_art.custom_minimum_size = Vector2(100,110)
	inspector_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	inspector_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	inspector_panel.add_child(inspector_art)
	inspector_title = label("",19,BLUE)
	inspector_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inspector_panel.add_child(inspector_title)
	inspector_details = label("",14,INK)
	inspector_details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inspector_panel.add_child(inspector_details)
	upgrade_button=action("",upgrade_inspected)
	upgrade_button.custom_minimum_size.y=40
	inspector_panel.add_child(upgrade_button)
	sell_button = action("",sell_inspected)
	inspector_panel.add_child(sell_button)
	var note := label("Sale returns 60% of purchase price and removes linked cables. Infected devices must be restored first.",12,MUTED)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inspector_panel.add_child(note)
	inspector_panel.hide()

func inspect_equipment(cell: Vector2i) -> void:
	if campus_focus_active:
		toggle_focus()
	inspect_cell = cell
	inspect_model = sim.get_instance_id()
	inspect_key = str(sim.layout.get(sim.cell_id(cell),""))
	sale_armed = false
	open_sidebar("Device")
	refresh_inspector()

func refresh_inspector() -> void:
	if not is_instance_valid(inspector_title):
		return
	var id: String = sim.cell_id(inspect_cell)
	if inspect_model!=sim.get_instance_id() or inspect_key.is_empty() or sim.layout.get(id,"")!=inspect_key:
		inspect_key = ""
		sale_armed = false
		inspector_art.texture = null
		inspector_title.text = t("Select installed equipment.")
		inspector_details.text = ""
		sell_button.text = t("Sell equipment")
		sell_button.disabled = true
		upgrade_button.hide()
		return
	var item: Dictionary = Simulation.EQUIPMENT[inspect_key]
	inspector_art.texture = ConstructionMap.equipment_art(inspect_key)
	var level: int=sim.equipment_level(id)
	inspector_art.modulate=ConstructionMap.tier_tint(level)
	var spec: Dictionary=sim.device_stats(id)
	inspector_title.text = t(str(item.name))+" · Lv.%d" % level
	var connected := 0
	for edge in sim.links:
		if id in edge:
			connected += 1
	var state := "Infected" if id in sim.infected else ("Isolated" if id in sim.isolated else ("Online" if sim.active_network().has(id) or not sim.is_network_device(id) else "Offline"))
	inspector_details.text = EquipmentHelp.description(inspect_key,locale)+"\n"+"%s: %s\n%s: $%d\n%s: $%d/day\n%s: %d W\n%s: %d" % [t("Status"),t(state),t("Purchase price"),spec.cost,t("Daily upkeep"),spec.upkeep,t("Power"),spec.watts,t("Cables"),connected]
	upgrade_button.show()
	upgrade_button.disabled=not sim.can_upgrade(id) or demo_mode
	upgrade_button.tooltip_text=""
	if level>=5:
		upgrade_button.text=t("Maximum level")
	elif level>=sim.equipment_unlock_level():
		upgrade_button.text=t("Lv.%d locked") % (level+1)
		upgrade_button.tooltip_text=t("Grow your facility to unlock higher levels.")
	else:
		var next: Dictionary=sim.device_stats(id,level+1)
		upgrade_button.text=t("Upgrade to Lv.%d · $%d") % [level+1,sim.upgrade_cost(id)]
		upgrade_button.tooltip_text=t("Strength %d → %d | Power %d → %d W | Upkeep $%d → $%d/day") % [level,level+1,spec.watts,next.watts,spec.upkeep,next.upkeep]
		inspector_details.text+="\n"+t("Strength %d → %d") % [level,level+1]
	sell_button.text = t("Confirm sale" if sale_armed else "Sell equipment") + "  $%d" % sim.sale_value(inspect_cell)
	sell_button.disabled = id in sim.infected
	sell_button.modulate = Color("#ffc0a0") if sale_armed else Color.WHITE

func upgrade_inspected() -> void:
	if demo_mode or inspect_model!=sim.get_instance_id() or inspect_key.is_empty() or sim.layout.get(sim.cell_id(inspect_cell),"")!=inspect_key:
		return
	if sim.upgrade_at(inspect_cell):
		audio.play_effect("upgrade")
		map_view.show_effect(inspect_cell,"Lv.%d" % sim.equipment_level(sim.cell_id(inspect_cell)),GREEN)
		show_celebration(t("Equipment upgraded!")+" · Lv.%d" % sim.equipment_level(sim.cell_id(inspect_cell)))
		sale_armed=false
	refresh()

func sell_inspected() -> void:
	if inspect_key.is_empty() or sim.layout.get(sim.cell_id(inspect_cell),"")!=inspect_key or inspect_model!=sim.get_instance_id():
		refresh_inspector()
		return
	if not sale_armed:
		sale_armed = true
		refresh_inspector()
		return
	var value: int = sim.sale_value(inspect_cell)
	if sim.sell_at(inspect_cell):
		map_view.show_effect(inspect_cell,"+$%d" % value,Color("#12875b"))
		inspect_key = ""
	sale_armed = false
	refresh()

func set_shop_visible(value: bool) -> void:
	if not is_instance_valid(shop_row):
		return
	shop_row.visible = value
	if not value:
		shop_hover_key=""
		refresh_build_hint()
	shop_toggle.text = t("Hide equipment" if value else "Show equipment")

# Shared game skin: subdued teal metal, gold selection accents and a tactile lower edge.
func premium_frame(fill: Color,edge: Color,button: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(1)
	style.border_width_bottom = 2 if button else 1
	style.set_corner_radius_all(8 if button else 10)
	style.anti_aliasing = true
	style.shadow_color = Color("#081b2680")
	style.shadow_size = 2 if not button else 0
	style.shadow_offset = Vector2(0,2)
	style.content_margin_left = 7
	style.content_margin_right = 7
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	return style

func style_meter(meter: ProgressBar) -> void:
	var base := premium_frame(Color("#0f2631"),Color("#365762"),true)
	var fill := premium_frame(Color("#61cbb4"),Color("#8fe1c4"),true)
	base.set_content_margin_all(0)
	fill.set_content_margin_all(0)
	meter.add_theme_stylebox_override("background",base)
	meter.add_theme_stylebox_override("fill",fill)

func toggle_focus() -> void:
	if not is_instance_valid(focus_sidebar) or not is_instance_valid(shop_row):
		return
	campus_focus_active = not campus_focus_active
	if campus_focus_active:
		focus_shop_was_visible = shop_row.visible
		focus_sidebar.hide()
		set_shop_visible(false)
	else:
		focus_sidebar.show()
		set_shop_visible(focus_shop_was_visible)
	focus_button.tooltip_text = t("Exit focus" if campus_focus_active else "Focus")

# Only used for the title and the two dedicated showcase captures.
# All visible objects are installed using the real simulation API.
func populate_diorama_showroom(model: Simulation) -> void:
	model.cash += 25000
	while model.grid_size<9:
		if not model.expand():
			break
	var additions := {"firewall":Vector2i(0,3),"switch":Vector2i(1,3),"ups":Vector2i(3,7),"backup":Vector2i(2,7),"cooler":Vector2i(4,7),"router":Vector2i(5,7)}
	for key in additions:
		var cell: Vector2i = additions[key]
		if model.buy_at(key,cell) and model.is_network_device(model.cell_id(cell)):
			model.connect_at(Vector2i(2,0),cell)
	while model.staff.size()<6:
		if not model.hire_staff():
			break
	model.assign_staff(4,"Operations")
	model.assign_staff(5,"Security")
	model.assign_staff(6,"Research")

func studio_tool(value: String,index: int,callback: Callable) -> Button:
	var button := action("",callback)
	var texture := AtlasTexture.new()
	texture.atlas = STUDIO_TOOLS
	texture.region = Rect2(index*32,0,32,32)
	texture.filter_clip = true
	button.icon = texture
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.expand_icon = true
	button.custom_minimum_size = Vector2(44,40)
	button.add_theme_constant_override("icon_max_width",26)
	button.set_meta("icon_l10n",value)
	button.tooltip_text = t(value)
	return button

# Dedicated showroom uses only public simulation placement APIs. Never changes a saved company.
func populate_architecture_showroom(model: Simulation) -> void:
	model.cash = 160000
	while model.grid_size<10:
		if not model.expand():
			break
	# Keep two parallel rack rows, with a continuous service aisle between them.
	for x in range(4):
		for y in [0,2]:
			var cell := Vector2i(x,y)
			if not model.layout.has(model.cell_id(cell)):
				var key := "database" if y==2 and x%2==1 else "server"
				if model.buy_at(key,cell):
					model.connect_at(Vector2i(2,0),cell)
	# Utility row stays behind the staff entrance.
	for x in range(4):
		model.buy_at("cooler" if x%2==0 else "generator",Vector2i(x,4))
	model.buy_at("ups",Vector2i(3,5))
	model.buy_at("switch",Vector2i(4,2))
	model.connect_at(Vector2i(2,0),Vector2i(4,2))
	model.construct_room(Vector2i(5,0),Vector2i(8,3),"SOC")
	model.construct_room(Vector2i(5,5),Vector2i(8,7),"Office")
	model.construct_room(Vector2i(0,6),Vector2i(3,8),"Break")
	while model.staff.size()<6:
		if not model.hire_staff():
			break
	model.assign_staff(2,"Security")
	model.assign_staff(3,"Research")
	model.assign_staff(5,"Security")
	model.assign_staff(6,"Research")
	model.sign_contract(1)
	model.update_tutorial()

func setup_overview(parent: VBoxContainer) -> void:
	overview_panel = VBoxContainer.new()
	parent.add_child(overview_panel)
	overview_panel.add_child(label("Operations overview",20,BLUE))
	setup_founder(overview_panel)
	var guide:=panel_box(overview_panel)
	guide.add_child(label("Recommended next action",16,GREEN))
	guide_text=label("",13,INK)
	guide_text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	guide.add_child(guide_text)
	starter_progress=label("",13,BLUE)
	starter_progress.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	guide.add_child(starter_progress)
	guide_button=action("Inspect",go_to_recommended)
	guide.add_child(guide_button)
	var meter_card := panel_box(overview_panel)
	for key in ["Capacity","Power","Cooling","Availability"]:
		var row := HBoxContainer.new()
		meter_card.add_child(row)
		var name_label := label(key,13,MUTED)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_label)
		var value := label("",13,INK)
		row.add_child(value)
		overview_values[key] = value
		var bar := ProgressBar.new()
		bar.show_percentage = false
		bar.custom_minimum_size.y = 8
		style_meter(bar)
		meter_card.add_child(bar)
		overview_meters[key] = bar
	var info_card := panel_box(overview_panel)
	for key in ["Finance","Crew","Contracts","Research","Incident"]:
		var value := label("",13,INK)
		value.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info_card.add_child(value)
		overview_values[key] = value
	setup_market_economy(overview_panel)
	setup_management_decisions(overview_panel)
	var growth_card := panel_box(overview_panel)
	growth_card.add_child(label("Long-term growth",17,BLUE))
	growth_status = label("",13,INK)
	growth_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	growth_card.add_child(growth_status)
	var chart_card := panel_box(overview_panel)
	chart_card.add_child(label("DAILY PROFIT",13,BLUE))
	overview_chart = HistoryChart.new()
	overview_chart.model = sim
	overview_chart.field = "profit"
	overview_chart.period = 30
	chart_card.add_child(overview_chart)
	var opportunity := panel_box(overview_panel)
	opportunity.add_child(label("Customer opportunities",17,BLUE))
	opportunity_title = label("",15,GREEN)
	opportunity_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	opportunity.add_child(opportunity_title)
	opportunity_body = label("",12,MUTED)
	opportunity_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	opportunity.add_child(opportunity_body)
	opportunity_accept = action("Accept opportunity",func(): sim.polish.accept(sim); refresh())
	opportunity.add_child(opportunity_accept)
	opportunity_decline = action("Decline",func(): sim.polish.dismiss(sim); refresh())
	opportunity.add_child(opportunity_decline)
	overview_panel.add_child(action("Company analytics",func(): open_sidebar("Stats")))
	for child in overview_panel.get_children():
		if child!=founder_wrapper:
			founder_legacy_overview.append(child)
	overview_panel.hide()

func overview_meter(key: String,value: float,limit: float,display_text: String) -> void:
	var ratio := value/maxf(limit,0.01)
	var item: Label = overview_values[key]
	item.text = display_text
	item.add_theme_color_override("font_color",RED if ratio>1.0 else GREEN)
	var meter: ProgressBar = overview_meters[key]
	meter.value = clampf(ratio*100.0,0.0,100.0)
	meter.modulate = Color("#f5a4a0") if ratio>1.0 else Color.WHITE

func refresh_overview() -> void:
	if not is_instance_valid(overview_panel):
		return
	overview_meter("Capacity",sim.traffic,sim.capacity(),"%d / %d RPS" % [roundi(sim.traffic),roundi(sim.capacity())])
	overview_meter("Power",sim.power_draw(),sim.power_supply(),"%.1f / %.1f kW" % [sim.power_draw()/1000.0,sim.power_supply()/1000.0])
	overview_meter("Cooling",sim.heat_output(),sim.cooling_supply(),"%.1f / %.1f kW" % [sim.heat_output()/1000.0,sim.cooling_supply()/1000.0])
	overview_meter("Availability",sim.uptime,100.0,"%.1f%%" % sim.uptime)
	overview_values["Availability"].add_theme_color_override("font_color",GREEN if sim.uptime>=98.0 else RED)
	overview_values["Finance"].text = t("CASH")+" $%d  |  " % sim.cash+t("DAILY PROFIT")+" $%d" % sim.daily_profit
	overview_values["Crew"].text = t("Team")+" %d / %d  |  $%d/day" % [sim.staff.size(),Simulation.MAX_STAFF,sim.payroll()]
	overview_values["Contracts"].text = t("Clients")+" %d / %d" % [sim.contracts.size(),Simulation.CONTRACTS.size()]
	overview_values["Research"].text = t("Research")+"  "+(t(sim.research_job)+" %d" % sim.research_progress if not sim.research_job.is_empty() else "—")
	overview_values["Incident"].text = t("Incident")+"  "+t(sim.incident)
	overview_values["Incident"].add_theme_color_override("font_color",RED if sim.incident!="None" else GREEN)
	overview_chart.model = sim
	overview_chart.queue_redraw()

# Exercise every new device in the visual QA showroom only.
func populate_premium_showroom(model: Simulation) -> void:
	var keys := ["cache","ddos","security","router","switch","balancer","ids","ips","siem"]
	var cells := [Vector2i(0,1),Vector2i(1,1),Vector2i(2,1),Vector2i(3,1),Vector2i(0,3),Vector2i(1,3),Vector2i(2,3),Vector2i(3,3),Vector2i(4,4)]
	for i in range(keys.size()):
		if not model.buy_at(keys[i],cells[i]):
			model.buy(keys[i])

func update_campaign_unlock() -> void:
	if sim.scenario_state!="won" or demo_mode or qa_mode:
		return
	var index: int = ScenarioCatalog.CAMPAIGN.find(sim.scenario_id)
	var dirty := false
	if index>=0 and mini(index+1,5)>campaign_unlocked:
		campaign_unlocked = mini(index+1,5)
		dirty = true
	var record_key: String = sim.scenario_id+"|"+sim.difficulty
	var finish_day: int = maxi(1,sim.scenario_completed_day)
	if not scenario_best_days.has(record_key) or finish_day<int(scenario_best_days[record_key]):
		scenario_best_days[record_key] = finish_day
		dirty = true
	if sim.campaign_medal>int(scenario_best_medals.get(record_key,0)):
		scenario_best_medals[record_key]=sim.campaign_medal
		dirty=true
	if dirty:
		write_settings()

func confirm_scenario_retry() -> void:
	if sim.scenario_id.is_empty():
		return
	var id: String = sim.scenario_id
	var previous_difficulty: String = sim.difficulty
	var dialog := ConfirmationDialog.new()
	dialog.title = t("Retry scenario")
	dialog.dialog_text = t("Restart this scenario? Unsaved progress will be lost.")
	dialog.ok_button_text = t("Retry scenario")
	dialog.cancel_button_text = t("Cancel")
	add_child(dialog)
	dialog.confirmed.connect(func():
		chosen_slot = save_slot
		new_difficulty = previous_difficulty
		new_game(id)
		open_sidebar("Goals")
		dialog.queue_free())
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered()


func show_scenarios() -> void:
	var dialog := ConfirmationDialog.new()
	dialog.title = t("Campaign and scenarios")
	dialog.ok_button_text = t("Start scenario")
	dialog.cancel_button_text = t("Cancel")
	dialog.min_size = Vector2i(520,340)
	title_layer.add_child(dialog)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation",12)
	dialog.add_child(content)
	var picker := OptionButton.new()
	var options: Array = ScenarioCatalog.SCENARIOS
	for item in options:
		var chapter: int = ScenarioCatalog.CAMPAIGN.find(str(item.id))
		var prefix: String = t("[LOCKED]")+" " if chapter>campaign_unlocked else ""
		picker.add_item(prefix+"%s / %s" % [t(str(item.mode)),t(str(item.title))])
	style_option(picker)
	content.add_child(picker)
	var district_banner := label("",16,BLUE)
	content.add_child(district_banner)
	var detail := label("",16,INK)
	detail.custom_minimum_size = Vector2(480,190)
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(detail)
	var update := func(index: int):
		var item: Dictionary = options[index]
		var chapter: int = ScenarioCatalog.CAMPAIGN.find(str(item.id))
		var locked: bool = chapter>campaign_unlocked
		var district: Array = WorldExperience.profile(str(item.id))
		district_banner.text = t(str(district[0]))+"  ·  %d×%d" % [int(item.grid),int(item.grid)]
		district_banner.add_theme_color_override("font_color",Color(district[1]))
		var deadline: String = t("Day %d / %d") % [1,int(item.days)] if int(item.days)>0 else t("No deadline")
		detail.text = "%s\n\n%s\n\n%s\n$%d · %s%s" % [t(str(item.brief)),t(str(item.goal)),t("Start a new company in the selected save slot."),int(item.cash),deadline,("\n"+t("Complete the previous chapter to unlock.")) if locked else ""]
		var best_key: String = str(item.id)+"|"+new_difficulty
		if scenario_best_days.has(best_key):
			detail.text += "\n"+t("Best completion: day %d") % int(scenario_best_days[best_key])
		var medal: int = clampi(int(scenario_best_medals.get(best_key,0)),0,3)
		if medal>0:
			detail.text += " · "+t(["","Bronze","Silver","Gold"][medal])
		dialog.get_ok_button().disabled = locked
	picker.item_selected.connect(update)
	picker.select(0)
	update.call(0)
	dialog.confirmed.connect(func():
		var item: Dictionary = options[picker.selected]
		var chapter: int = ScenarioCatalog.CAMPAIGN.find(str(item.id))
		if chapter<=campaign_unlocked:
			dialog.queue_free()
			new_game(str(item.id))
			close_title())
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(560,400))


func setup_enterprise(parent: VBoxContainer) -> void:
	enterprise_panel = VBoxContainer.new()
	enterprise_panel.add_theme_constant_override("separation",8)
	parent.add_child(enterprise_panel)
	var heading := label("Enterprise",22,BLUE)
	enterprise_panel.add_child(heading)
	var metrics_card := panel_box(enterprise_panel)
	var metrics := GridContainer.new()
	metrics.columns = 2
	metrics_card.add_child(metrics)
	for key in ["Net cloud profit","Service SLA","Market share","Regional RPS"]:
		var cell := VBoxContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		metrics.add_child(cell)
		cell.add_child(label(key,11,MUTED))
		var value := label("—",19,GREEN)
		cell.add_child(value)
		enterprise_kpis[key] = value
	enterprise_summary = label("",12,MUTED)
	enterprise_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	metrics_card.add_child(enterprise_summary)
	var nav := GridContainer.new()
	nav.columns = 2
	enterprise_panel.add_child(nav)
	for section in ["Business","Regions","Market","People"]:
		var id: String = section
		var btn := action(id,func(): select_enterprise_page(id))
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nav.add_child(btn)
		enterprise_nav[id] = btn
		var content := VBoxContainer.new()
		content.add_theme_constant_override("separation",7)
		enterprise_panel.add_child(content)
		enterprise_sections[id] = content
	var business: VBoxContainer = enterprise_sections["Business"]
	business.add_child(label("Cloud and AI products",17,BLUE))
	for key in Enterprise.SERVICES:
		var id: String = key
		var card := panel_box(business)
		var row := HBoxContainer.new()
		card.add_child(row)
		var name_label := label(str(Enterprise.SERVICES[key].name),13,INK)
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_label)
		var picker := OptionButton.new()
		for option in ["Off","Budget","Standard","Premium"]:
			picker.add_item(t(option))
		picker.set_meta("options_l10n",["Off","Budget","Standard","Premium"])
		style_option(picker)
		row.add_child(picker)
		picker.item_selected.connect(func(index: int): sim.enterprise.set_plan(id,index); refresh())
		enterprise_plans[key] = picker
		var details := label("",11,MUTED)
		details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card.add_child(details)
		enterprise_service_details[key] = details
	var regions: VBoxContainer = enterprise_sections["Regions"]
	regions.add_child(label("Regional capacity",17,BLUE))
	for region in Enterprise.REGIONS:
		var id: String = region
		var card := panel_box(regions)
		card.add_child(label(id,15,BLUE))
		var details := label("",12,MUTED)
		details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card.add_child(details)
		enterprise_region_details[region] = details
		var btn := action("",func(): sim.buy_region(id); refresh())
		card.add_child(btn)
		enterprise_regions[region] = btn
		var build_btn := action("Regional floor plan",func(): show_region_builder(id))
		card.add_child(build_btn)
		enterprise_build_buttons[region] = build_btn
	enterprise_routing = action("",func(): sim.enterprise.routing = "Disaster recovery" if sim.enterprise.routing=="Active-active" else "Active-active"; refresh())
	regions.add_child(enterprise_routing)
	var market: VBoxContainer = enterprise_sections["Market"]
	market.add_child(label("Market competition",17,BLUE))
	for i in range(4):
		var card := panel_box(market)
		card.add_child(label("Your company" if i==0 else str(Enterprise.RIVALS[i-1]),15,BLUE))
		var info := label("",12,INK)
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card.add_child(info)
		var meter := ProgressBar.new()
		meter.custom_minimum_size.y = 9
		meter.show_percentage = false
		style_meter(meter)
		card.add_child(meter)
		enterprise_market[i] = {"info":info,"meter":meter}
	var people: VBoxContainer = enterprise_sections["People"]
	people.add_child(label("Workforce policies",17,BLUE))
	enterprise_hr = action("",func(): sim.enterprise.hr_enabled = not sim.enterprise.hr_enabled; refresh())
	people.add_child(enterprise_hr)
	enterprise_shifts = action("",func(): sim.enterprise.shifts = not sim.enterprise.shifts; refresh())
	people.add_child(enterprise_shifts)
	enterprise_benefits = action("",func(): sim.enterprise.benefits = not sim.enterprise.benefits; refresh())
	people.add_child(enterprise_benefits)
	people.add_child(action("Your crew",func(): open_sidebar("Team")))
	select_enterprise_page("Business")
	enterprise_panel.hide()

func select_enterprise_page(page: String) -> void:
	enterprise_page = page
	for key in enterprise_sections:
		enterprise_sections[key].visible = key==page
		enterprise_nav[key].modulate = Color("#a5ead4") if key==page else Color.WHITE


func refresh_enterprise() -> void:
	if not is_instance_valid(enterprise_summary):
		return
	var e = sim.enterprise
	var online: Dictionary = sim.online_counts()
	var profit: int = e.last_revenue-e.last_cost
	enterprise_kpis["Net cloud profit"].text = "$%d" % profit
	enterprise_kpis["Net cloud profit"].add_theme_color_override("font_color",GREEN if profit>=0 else RED)
	enterprise_kpis["Service SLA"].text = "%.1f%%" % e.last_sla
	enterprise_kpis["Service SLA"].add_theme_color_override("font_color",GREEN if e.last_sla>=98.0 else AMBER)
	enterprise_kpis["Market share"].text = "%.1f%%" % e.share
	enterprise_kpis["Regional RPS"].text = "%d" % roundi(e.site_capacity())
	enterprise_summary.text = t("GPU online %d · Fatigue %.0f%% · Morale %.0f%%") % [int(online.get("gpu",0)),e.fatigue,e.morale]
	enterprise_summary.text += "\n"+t("Lifetime cloud profit $%d · Milestones %d/4") % [e.lifetime_profit,e.milestones.size()]
	if e.remote_days>0:
		enterprise_summary.text += "\n"+t(str(e.remote_event))+" / "+t(str(e.remote_incident))+" · "+str(e.remote_days)
	enterprise_market[0].info.text = t("%.1f%% share · $%d/day profit") % [e.share,profit]
	enterprise_market[0].meter.value = e.share
	for i in range(Enterprise.RIVALS.size()):
		var firm: Dictionary = e.rival_firms[i]
		enterprise_market[i+1].info.text = t("%.1f%% · %d RPS · $%.2f price") % [e.rival_share(i),int(firm.capacity),float(firm.price)]
		enterprise_market[i+1].meter.value = e.rival_share(i)
	for key in enterprise_plans:
		var picker: OptionButton = enterprise_plans[key]
		picker.select(int(e.plans.get(key,0)))
		var item: Dictionary = Enterprise.SERVICES[key]
		enterprise_service_details[key].text = t("%d units · $%d base · SLA %.0f%%") % [int(item.units),int(item.base),float(item.sla)]
		if e.service_results.has(key):
			var result: Dictionary = e.service_results[key]
			enterprise_service_details[key].text += "\n"+t("Served %d/%d · $%d · %.0f%%") % [int(result.served),int(result.demand),int(result.revenue),float(result.sla)]
	for region in enterprise_regions:
		var btn: Button = enterprise_regions[region]
		var level: int = int(e.sites.get(region,0))
		var info: Dictionary = e.region_stats(str(region))
		enterprise_region_details[region].text = t("Not built") if level==0 else t("Lv.%d · %d RPS · %d/%d slots") % [level,roundi(info.capacity),e.site_layouts.get(region,{}).size(),e.region_slots(str(region))]
		if sim.strategy.enabled:
			enterprise_region_details[region].text+="\n"+t("Regional capacity %.0f%% · Base site cost %.0f%%") % [sim.strategy.regional_capacity(str(region))*100.0, float(sim.strategy.REGIONS[region].tariff)*100.0]
		btn.text = t("Maximum level") if level>=3 else t("Expand facility")+"  $%d" % e.site_cost(str(region))
		btn.disabled = not e.can_expand(str(region)) or sim.cash<e.site_cost(str(region))
		enterprise_build_buttons[region].disabled = not e.sites.has(region)
	enterprise_routing.text = t(str(e.routing))
	enterprise_hr.text = t("Workforce management")+": "+t("ON" if e.hr_enabled else "Off")
	enterprise_shifts.text = t("Shift rotation")+": "+t("ON" if e.shifts else "Off")
	enterprise_benefits.text = t("Staff benefits")+": "+t("ON" if e.benefits else "Off")
	enterprise_shifts.disabled = not e.hr_enabled
	enterprise_benefits.disabled = not e.hr_enabled


func show_region_builder(region: String) -> void:
	if not sim.enterprise.sites.has(region):
		return
	running = false
	var dialog := AcceptDialog.new()
	dialog.title = t(region)+" / "+t("Regional floor plan")
	dialog.ok_button_text = t("Close")
	add_child(dialog)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",8)
	dialog.add_child(column)
	var summary := label("",15,BLUE)
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(summary)
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation",12)
	column.add_child(body)
	var floor_map := RegionMap.new()
	floor_map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	floor_map.locale = locale
	floor_map.slots = sim.enterprise.region_slots(region)
	body.add_child(floor_map)
	var controls := VBoxContainer.new()
	controls.custom_minimum_size.x = 220
	body.add_child(controls)
	controls.add_child(label("Regional equipment",17,BLUE))
	var picker := OptionButton.new()
	style_option(picker)
	var keys: Array = Enterprise.MODULES.keys()
	for key in keys:
		picker.add_item(t(str(Enterprise.MODULES[key].name))+"  $%d" % int(Enterprise.MODULES[key].cost))
	picker.add_item(t("Sell equipment"))
	controls.add_child(picker)
	var icon_preview := TextureRect.new()
	icon_preview.custom_minimum_size = Vector2(150,140)
	icon_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	controls.add_child(icon_preview)
	var detail := label("",13,MUTED)
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	controls.add_child(detail)
	var notice := label("",13,INK)
	notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(notice)
	var update := func():
		var info: Dictionary = sim.enterprise.region_stats(region)
		summary.text = t("Regional RPS %d · Cash $%d\nPower %d / %d W · Cooling %d / %d W") % [roundi(info.capacity),sim.cash,int(info.power),int(info.supply),int(info.heat),int(info.cooling)]
		floor_map.layout = sim.enterprise.site_layouts.get(region,{}).duplicate()
		floor_map.selling = picker.selected==keys.size()
		if floor_map.selling:
			icon_preview.texture = null
			detail.text = t("Click installed equipment to sell for 60% of purchase price.")
		else:
			var key: String = str(keys[picker.selected])
			var item: Dictionary = Enterprise.MODULES[key]
			icon_preview.texture = ConstructionMap.equipment_art(key)
			detail.text = t("Cost $%d · Upkeep $%d/day\nPower %d W · Heat %d W") % [int(item.cost),int(item.upkeep),int(item.power),int(item.heat)]
		floor_map.queue_redraw()
	floor_map.cell_pressed.connect(func(cell: int):
		var ok: bool = sim.sell_region_module(region,cell) if picker.selected==keys.size() else sim.build_region_module(region,cell,str(keys[picker.selected]))
		notice.text = t("Regional equipment updated." if ok else "Cannot build or sell here.")
		notice.add_theme_color_override("font_color",GREEN if ok else RED)
		if ok:
			audio.play_effect("build")
		update.call()
		refresh())
	floor_map.cell_hovered.connect(func(cell: int):
		if cell>=0:
			var key: String = str(floor_map.layout.get(str(cell),""))
			notice.text = "%02d · %s" % [cell+1,t("Empty slot") if key.is_empty() else t(str(Enterprise.MODULES[key].name))]
			notice.add_theme_color_override("font_color",MUTED))
	picker.item_selected.connect(func(_index: int): update.call())
	update.call()
	notice.text = t("Select equipment, then click a floor tile.")
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(780,580))

func refresh_pulse() -> void:
	if not is_instance_valid(pulse_status):
		return
	var text_key: String = "Systems stable · Ready for the next day"
	var tint: Color = GREEN
	pulse_target="Overview"
	if sim.cash<0:
		text_key="Company insolvent · Load a save"
		tint=RED
	elif not sim.infected.is_empty() or sim.cyber_active():
		text_key="Security emergency · Isolate and recover"
		tint=RED
		pulse_target="SOC"
	elif sim.power_factor()<0.99:
		text_key="Power bottleneck · Add backup generation"
		tint=RED
	elif sim.thermal_factor()<0.99:
		text_key="Cooling bottleneck · Expand cooling"
		tint=AMBER
	elif sim.capacity()<sim.traffic:
		text_key="Capacity bottleneck · Add connected racks"
		tint=AMBER
	elif sim.incident!="None":
		text_key="Incident active · Review operations"
		tint=AMBER
	elif sim.strategy.customer_driven and sim.customer_market.at_risk():
		text_key="Customer at risk · Review service recovery"
		pulse_target="Clients"
		tint=RED
	elif sim.customer_stories.allowed(sim) and sim.customer_stories.pending():
		text_key="A customer needs your help!"
		pulse_target="Clients"
		tint=AMBER
	elif sim.strategy.customer_driven and sim.customer_market.renewal_due():
		text_key="Customer renewal due · Review in Clients"
		pulse_target="Clients"
		tint=BLUE
	elif sim.company_growth.ready(sim):
		text_key="Your company is ready to grow!"
		pulse_target="Overview"
		tint=GREEN
	elif sim.strategy.pending:
		text_key="Story decision · Review in Strategy"
		pulse_target="Strategy"
		tint=AMBER
	elif not sim.customer_market.current(sim).is_empty() and sim.customer_market.leases.size()<3:
		text_key="New customer tender · Review in Clients"
		pulse_target="Clients"
		tint=BLUE
	elif sim.decisions.active or not sim.decisions.current(sim).is_empty():
		text_key="Management decision · Review in Overview"
		tint=BLUE
	elif sim.business_depth.active>=0 or sim.business_depth.offer_id(sim)>=0:
		text_key="Premium contract · Review in Clients"
		pulse_target="Clients"
		tint=BLUE
	elif sim.polish.index>=0:
		text_key="Customer opportunity · Review in Overview"
		tint=BLUE
	elif not sim.research_job.is_empty():
		text_key="Research underway · Check the lab"
		pulse_target="Lab"
		tint=BLUE
	if is_instance_valid(growth_status):
		var growth_lines: PackedStringArray = []
		if sim.polish.eligible(sim):
			for item in sim.polish.GROWTH:
				growth_lines.append(("✓ " if str(item.id) in sim.polish.growth_claimed else "○ ")+t(str(item.title))+" · $%d\n" % int(item.reward)+t(str(item.goal)))
		growth_status.text="\n".join(growth_lines) if sim.polish.eligible(sim) else t("Available in sandbox and endless.")
	pulse_status.text=t(text_key)
	pulse_status.add_theme_color_override("font_color",tint)
	pulse_action.text=t(pulse_target)
	var offer: Dictionary = sim.polish.current()
	opportunity_title.text = t("No active opportunity") if offer.is_empty() else t(str(offer.name))
	if not sim.polish.last_result.is_empty():
		opportunity_title.text=t(sim.polish.last_result)
	opportunity_body.text = t("Completed: %d · Next offer day %d") % [sim.polish.completed,sim.polish.next_day] if offer.is_empty() else t(str(offer.brief))+"\n"+t("%d RPS · %.0f%% uptime · %d days · Bonus $%d") % [int(offer.capacity),float(offer.sla),sim.polish.remaining,int(offer.reward)]
	opportunity_accept.disabled=offer.is_empty() or sim.polish.active or not sim.polish.eligible(sim)
	opportunity_decline.disabled=offer.is_empty()
	opportunity_accept.text=t("In progress" if sim.polish.active else "Accept opportunity")

func device_hint(key: String) -> String:
	match key:
		"server","database","network": return "Connect to the network to increase service capacity."
		"gpu": return "Supplies AI training, inference and GPU rental."
		"storage": return "Supplies object storage capacity."
		"cooler","liquid": return "Reduces heat-related capacity loss."
		"generator","ups": return "Supports service during power failures."
		"firewall","ddos","ids","ips","siem","backup","security": return "Improves security or incident recovery."
	return "Connect to the network to support service delivery."

# Render real scenario states with the normal HUD and model. No showroom population.
const PlaythroughRoutes = preload("res://src/playthrough_routes.gd")
var playthrough_manifest: Array = []
var playthrough_id: String = ""

func capture_checkpoint(stage: String, panel: String, outside: bool = false) -> bool:
	map_view.exterior = outside
	open_sidebar(panel)
	map_view.floating_effects.clear()
	map_view.cancel_selection()
	map_view.reset_camera()
	refresh()
	await get_tree().create_timer(0.18).timeout
	if playthrough_id=="strategic-growth" and stage in ["03-story","04-outcome"]:
		focus_sidebar.ensure_control_visible(strategy_story)
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	if not hud_fits():
		push_error("Playthrough HUD outside viewport: "+playthrough_id+" "+stage)
		return false
	var img := get_viewport().get_texture().get_image()
	var filename: String = "%s-%s-D%03d.png" % [playthrough_id,stage,sim.day]
	if img==null or img.is_empty() or img.save_png("res://build/playthrough/"+filename)!=OK:
		return false
	playthrough_manifest.append({"file":filename,"scenario":playthrough_id,"stage":stage,"day":sim.day,"cash":sim.cash,"profit":sim.daily_profit,"uptime":sim.uptime,"capacity":sim.capacity(),"traffic":sim.traffic,"incident":sim.incident,"incident_days":sim.incident_days,"state":sim.scenario_state,"grid":sim.grid_size,"equipment":sim.equipment.duplicate(),"staff":sim.staff.size(),"clients":sim.contracts.size(),"regions":sim.enterprise.sites.duplicate(),"cloud_profit":sim.enterprise.lifetime_profit,"infected":sim.infected.duplicate(),"isolated":sim.isolated.duplicate(),"tech":sim.tech.duplicate(),"ai_streak":sim.campaign_ai_streak,"cloud_streak":sim.campaign_business_streak,"equipped_regions":sim.equipped_regions(),"rooms":sim.rooms.duplicate(true),"growth_claimed":sim.polish.growth_claimed.duplicate(),"panel":panel,"difficulty":sim.difficulty,"seed":42,"district":WorldExperience.profile_id(sim.scenario_id),"campus_tier":WorldExperience.campus_tier(sim.grid_size),"exterior":outside,"bid_active":sim.business_depth.active,"bid_completed":sim.business_depth.completed,"bid_failed":sim.business_depth.failed,"bid_earnings":sim.business_depth.earnings,"medal":sim.campaign_medal,"decision_active":sim.decisions.active,"decision_successes":sim.decisions.successes,"decision_failures":sim.decisions.failures,"market_leases":sim.customer_market.leases.size(),"market_won":sim.customer_market.won,"market_churn":sim.customer_market.churn,"market_expired":sim.customer_market.expired,"market_net":sim.customer_market.total_net,"debt":sim.market_economy.loan_balance,"tariff":sim.market_economy.tariff(sim.day),"loan_interest":sim.market_economy.total_interest,"rival_wins":sim.market_economy.rival_wins.duplicate(),"strategy_profile":sim.strategy.profile,"layout_heat":sim.strategy.metrics(sim).heat,"certified":sim.strategy.active_certifications(sim),"story_pending":sim.strategy.pending,"story_success":sim.strategy.story_success,"story_fail":sim.strategy.story_fail,"customer_driven":sim.strategy.customer_driven,"starter_rewarded":sim.strategy.starter_rewarded,"cloud_access":sim.strategy.cloud_access_factor(sim),"renewals":sim.customer_market.renewed,"recovery_credits":sim.customer_market.saved_accounts,"standby_cost":sim.customer_market.standby_cost,"design":sim.design.snapshot(),"design_metrics":sim.design.metrics(sim) if sim.design.enabled else {}})
	print("PLAYTHROUGH %s %s day=%d state=%s cash=%d" % [playthrough_id,stage,sim.day,sim.scenario_state,sim.cash])
	return true

func reset_playthrough(id: String, difficulty: String = "Standard") -> bool:
	sim = Simulation.new()
	sim.rng.seed=42
	sim.configure_difficulty(difficulty)
	if not id.is_empty() and not sim.start_scenario(id):
		return false
	map_view.model=sim
	map_view.floating_effects.clear()
	map_view.construction_pulses.clear()
	map_view.exterior=false
	map_view.design_overlay=0
	map_view.overhead_visible=false
	map_view.heat_view=false
	map_view.lighting_mode=1
	map_view.cancel_selection()
	map_view.reset_camera()
	running=false
	elapsed=0.0
	select_shop("Core")
	return true

func capture_playthrough() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/playthrough"))
	for item in ScenarioCatalog.SCENARIOS:
		var id: String = str(item.id)
		if id=="endless":
			continue
		playthrough_id=id
		if not reset_playthrough(id) or not await capture_checkpoint("01-start","Goals"):
			get_tree().quit(1)
			return
		if not PlaythroughRoutes.prepare(sim,id):
			push_error("Playthrough preparation failed: "+id)
			get_tree().quit(1)
			return
		var prep_panel: String = "Lab" if id=="c5" else ("SOC" if id in ["c4","ransom","ddos"] else "Overview")
		if not await capture_checkpoint("02-prepared",prep_panel):
			get_tree().quit(1)
			return
		var event_seen: bool = false
		var response_seen: bool = false
		var business_seen: bool = false
		while sim.scenario_state=="active" and sim.day<int(item.days):
			var was_event: bool = sim.scenario_event_started
			var previous_incident: String = sim.incident
			if not PlaythroughRoutes.respond_day(sim,id):
				get_tree().quit(1)
				return
			sim.tick()
			if not event_seen and not was_event and sim.scenario_event_started:
				event_seen=true
				if not await capture_checkpoint("03-incident","SOC" if sim.cyber_active() else "Overview"):
					get_tree().quit(1)
					return
			elif event_seen and not response_seen and previous_incident!="None" and sim.incident=="None":
				response_seen=true
				if not await capture_checkpoint("04-recovered","Goals"):
					get_tree().quit(1)
					return
			elif not event_seen and not response_seen and sim.day>=3 and sim.scenario_state=="active":
				response_seen=true
				if not await capture_checkpoint("03-progress","Lab" if id=="c5" else "Overview"):
					get_tree().quit(1)
					return
			if not business_seen and ((id=="c5" and sim.campaign_ai_streak>0) or (id=="c6" and sim.equipped_regions()>=2)):
				business_seen=true
				select_shop("AI")
				if not await capture_checkpoint("04-business","Enterprise"):
					get_tree().quit(1)
					return
		if sim.scenario_state!="won":
			push_error("Scenario recorder failed to complete "+id)
			get_tree().quit(1)
			return
		if not await capture_checkpoint("05-complete","Goals"):
			get_tree().quit(1)
			return
		if id=="c1":
			show_scenario_result()
			if not await capture_checkpoint("05-debrief","Goals"):
				get_tree().quit(1)
				return
			close_scenario_result()
		if id in ScenarioCatalog.CAMPAIGN and not await capture_checkpoint("06-exterior","Goals",true):
			get_tree().quit(1)
			return
	# A real failure route, without preparation: no forced result.
	playthrough_id="power-failed"
	if not reset_playthrough("power") or not await capture_checkpoint("01-start","Goals"):
		get_tree().quit(1)
		return
	while sim.scenario_state=="active" and sim.day<12:
		sim.tick()
	if sim.scenario_state!="failed" or not await capture_checkpoint("02-failed","Goals"):
		get_tree().quit(1)
		return
	# Long-term open-ended mode, funded by actual operations.
	playthrough_id="endless"
	if not reset_playthrough("endless","Relaxed") or not await capture_checkpoint("01-start","Goals"):
		get_tree().quit(1)
		return
	while sim.day<365 and sim.cash>=0:
		PlaythroughRoutes.grow_endless(sim)
		sim.tick()
		if sim.day in [30,100,365]:
			if not await capture_checkpoint("growth","Overview" if sim.day==30 else "Enterprise"):
				get_tree().quit(1)
				return
			if not await capture_checkpoint("growth-exterior","Overview",true):
				get_tree().quit(1)
				return
	if sim.day<365:
		push_error("Endless growth route insolvent on day "+str(sim.day))
		get_tree().quit(1)
		return
	# A separate sandbox, initial state and actual purchased equipment.
	playthrough_id="sandbox"
	if not reset_playthrough("","Relaxed") or not await capture_checkpoint("01-start","Overview"):
		get_tree().quit(1)
		return
	if not PlaythroughRoutes.build_to(sim,{"server":2,"database":2,"network":2,"cooler":2}) or not sim.sign_contract(1):
		get_tree().quit(1)
		return
	for i in range(3):
		sim.tick()
	if not await capture_checkpoint("02-built","Overview"):
		get_tree().quit(1)
		return
	# Actual premium bid lifecycle, independent of the earlier growth route.
	playthrough_id="premium-bid"
	if not reset_playthrough("endless","Relaxed"):
		get_tree().quit(1)
		return
	while sim.day<5:
		sim.tick()
	if not await capture_checkpoint("01-offer","Clients") or not sim.business_depth.accept(sim):
		get_tree().quit(1)
		return
	if not await capture_checkpoint("02-active","Clients"):
		get_tree().quit(1)
		return
	while sim.business_depth.active>=0 and sim.cash>=0:
		sim.tick()
	if not await capture_checkpoint("03-result","Clients"):
		get_tree().quit(1)
		return
	playthrough_id="management-decision"
	if not reset_playthrough("","Relaxed"):
		get_tree().quit(1)
		return
	if not PlaythroughRoutes.build_to(sim,{"server":2,"database":2,"network":2,"cooler":2}):
		get_tree().quit(1)
		return
	while sim.day<3:
		sim.tick()
	if not await capture_checkpoint("01-offer","Overview") or not sim.decisions.accept(sim):
		get_tree().quit(1)
		return
	if not await capture_checkpoint("02-active","Overview"):
		get_tree().quit(1)
		return
	while sim.decisions.active and sim.cash>=0:
		sim.tick()
	if not await capture_checkpoint("03-result","Overview"):
		get_tree().quit(1)
		return
	playthrough_id="customer-market"
	if not reset_playthrough("","Relaxed"):
		get_tree().quit(1)
		return
	if not PlaythroughRoutes.build_to(sim,{"server":2,"database":2,"network":2,"cooler":2}) or not sim.customer_market.activate(sim):
		get_tree().quit(1)
		return
	if not await capture_checkpoint("01-tender","Clients") or not sim.customer_market.bid(sim,0) or sim.customer_market.leases.is_empty():
		get_tree().quit(1)
		return
	if not await capture_checkpoint("02-signed","Clients"):
		get_tree().quit(1)
		return
	sim.tick()
	if not await capture_checkpoint("03-revenue","Clients"):
		get_tree().quit(1)
		return
	while not sim.customer_market.leases.is_empty() and sim.cash>=0:
		sim.tick()
	if not await capture_checkpoint("04-settled","Clients"):
		get_tree().quit(1)
		return
	playthrough_id="market-economy"
	if not reset_playthrough("","Relaxed"):
		get_tree().quit(1)
		return
	sim.market_economy.activate(sim)
	sim.customer_market.activate(sim)
	if not await capture_checkpoint("01-finance","Overview") or not sim.market_economy.borrow(sim,0):
		get_tree().quit(1)
		return
	if not await capture_checkpoint("02-loan","Overview"):
		get_tree().quit(1)
		return
	sim.customer_market.skip(sim)
	while sim.day<8 and sim.cash>=0:
		sim.tick()
	if not await capture_checkpoint("03-market-shift","Overview"):
		get_tree().quit(1)
		return
	if not sim.market_economy.repay(sim,sim.market_economy.loan_balance) or not await capture_checkpoint("04-repaid","Overview"):
		get_tree().quit(1)
		return
	playthrough_id="strategic-growth"
	if not reset_playthrough("","Relaxed"):
		get_tree().quit(1)
		return
	sim.strategy.activate(sim)
	sim.market_economy.activate(sim)
	if not PlaythroughRoutes.build_to(sim,{"server":2,"database":2,"network":2,"cooler":2}) or not sim.strategy.choose_profile(sim,1):
		get_tree().quit(1)
		return
	map_view.heat_view=true
	if not await capture_checkpoint("01-layout","Strategy"):
		get_tree().quit(1)
		return
	map_view.heat_view=false
	if not sim.hire_staff() or not sim.strategy.train(sim,int(sim.staff.back().id)):
		get_tree().quit(1)
		return
	if not await capture_checkpoint("02-training","Team"):
		get_tree().quit(1)
		return
	while sim.day<4 and sim.cash>=0:
		sim.tick()
	if not sim.strategy.pending or not await capture_checkpoint("03-story","Strategy"):
		get_tree().quit(1)
		return
	if not sim.strategy.choose_story(sim,1):
		get_tree().quit(1)
		return
	while sim.strategy.active_story>=0 and sim.cash>=0:
		sim.tick()
	if not await capture_checkpoint("04-outcome","Strategy"):
		get_tree().quit(1)
		return
	playthrough_id="first-customer"
	if not reset_playthrough("","Relaxed"):
		get_tree().quit(1)
		return
	sim.strategy.activate(sim)
	sim.customer_market.activate(sim)
	sim.market_economy.activate(sim)
	sim.strategy.enable_customer_growth(sim)
	sim.customer_market.standby=true
	if not await capture_checkpoint("01-start","Overview"):
		get_tree().quit(1)
		return
	if not PlaythroughRoutes.build_to(sim,{"server":2,"database":2,"network":2,"cooler":2,"generator":1}) or not sim.hire_staff():
		get_tree().quit(1)
		return
	if not await capture_checkpoint("02-tender","Clients"):
		get_tree().quit(1)
		return
	if not sim.customer_market.bid(sim,0) or sim.customer_market.leases.size()!=1:
		get_tree().quit(1)
		return
	sim.tick()
	if not await capture_checkpoint("03-payment","Clients"):
		get_tree().quit(1)
		return
	while not sim.customer_market.leases.is_empty() and sim.cash>=0 and sim.day<15:
		for lease in sim.customer_market.leases:
			if sim.customer_market.can_credit(sim,lease):
				sim.customer_market.credit(sim,int(lease.id))
		if sim.strategy.pending:
			sim.strategy.choose_story(sim,0 if sim.cash>=2500 else 1)
		if sim.cyber_active():
			if not sim.infected.is_empty():
				sim.respond("restore")
			elif sim.incident=="DDoS":
				sim.respond("mitigate")
			else:
				sim.respond("contain")
		if sim.wear>20.0:
			sim.repair_facility()
		sim.tick()
	if not await capture_checkpoint("04-outcome","Overview"):
		get_tree().quit(1)
		return
	playthrough_id="visual-operations"
	if not reset_playthrough("","Relaxed"):
		get_tree().quit(1)
		return
	if not await capture_checkpoint("01-starter-exterior","Overview",true):
		get_tree().quit(1)
		return
	# Development showcase fixture built through the same campus purchase APIs.
	sim.cash=120000
	while sim.grid_size<8:
		if not sim.expand():
			get_tree().quit(1)
			return
	if not PlaythroughRoutes.build_to(sim,{"server":3,"database":3,"network":3,"cooler":2,"generator":1}):
		get_tree().quit(1)
		return
	if not await capture_checkpoint("02-regional-exterior","Overview",true):
		get_tree().quit(1)
		return
	while sim.grid_size<10:
		if not sim.expand():
			get_tree().quit(1)
			return
	if not PlaythroughRoutes.build_to(sim,{"gpu":2,"liquid":2,"ups":1}):
		get_tree().quit(1)
		return
	if not await capture_checkpoint("03-enterprise-exterior","Overview",true):
		get_tree().quit(1)
		return
	if not PlaythroughRoutes.hire_role(sim,"Operations"):
		get_tree().quit(1)
		return
	sim.incident="Power outage"
	sim.incident_days=2
	sim.tick()
	if not await capture_checkpoint("04-incident-interior","Overview"):
		get_tree().quit(1)
		return
	playthrough_id="infrastructure-design"
	if not prepare_infrastructure_fixture():
		get_tree().quit(1)
		return
	set_shop_visible(false)
	map_view.design_overlay=1
	if not await capture_checkpoint("01-aisles","Strategy"):
		get_tree().quit(1)
		return
	map_view.design_overlay=3
	if not await capture_checkpoint("02-network","Strategy"):
		get_tree().quit(1)
		return
	map_view.design_overlay=0
	map_view.overhead_visible=true
	if not await capture_checkpoint("03-grounded-trays","Overview"):
		get_tree().quit(1)
		return
	var manifest := FileAccess.open("res://build/playthrough/manifest.json",FileAccess.WRITE)
	if manifest==null:
		get_tree().quit(1)
		return
	manifest.store_string(JSON.stringify(playthrough_manifest,"  "))
	manifest.close()
	print("PLAYTHROUGH complete: %d actual runtime images" % playthrough_manifest.size())
	get_tree().quit(0)

func refresh_world_hud() -> void:
	if is_instance_valid(campus_status):
		var district: Array = WorldExperience.profile(sim.scenario_id)
		campus_status.text = "%s · %s" % [t(str(district[0])),t(["Starter facility","Regional facility","Enterprise campus"][WorldExperience.campus_tier(sim.grid_size)])]
		campus_status.tooltip_text = campus_status.text
		campus_status.add_theme_color_override("font_color",Color(district[1]))
	for key in shop_categories:
		var button: Button = shop_categories[key]
		button.modulate = Color("#a1f3d6") if key==shop_category else Color.WHITE
	if metric_accents.has("DAILY PROFIT"):
		metric_accents["DAILY PROFIT"].color = GREEN if sim.daily_profit>=0 else RED
		metric_accents["AVAILABILITY"].color = GREEN if sim.uptime>=98.0 else AMBER
		metric_accents["TRAFFIC"].color = AMBER if sim.traffic>sim.capacity() else BLUE
		stats["TRAFFIC"].tooltip_text = t("Capacity %d RPS") % roundi(sim.capacity())

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if not is_instance_valid(hud) or not hud.visible or is_instance_valid(title_layer) or is_instance_valid(settings_layer) or is_instance_valid(result_layer):
		return
	var focus := get_viewport().gui_get_focus_owner()
	if focus is LineEdit or focus is TextEdit:
		return
	match event.keycode:
		KEY_F1: open_sidebar("Overview")
		KEY_F2: open_sidebar("Goals")
		KEY_F3: open_sidebar("SOC")
		KEY_F4: open_sidebar("Team")
		KEY_F5: open_sidebar("Enterprise")
		KEY_F6: map_view.reset_camera()
		KEY_F7: open_sidebar("Strategy")
		KEY_F8: open_sidebar("Clients")
		KEY_F9: open_sidebar("Rooms")
		KEY_SPACE: toggle_running()
		KEY_N: advance()
		KEY_B: set_shop_visible(not shop_row.visible); refresh()
		KEY_G: business_next_action()
		_: return
	get_viewport().set_input_as_handled()

func setup_premium_bids(parent: VBoxContainer) -> void:
	var card := panel_box(parent)
	card.add_child(label("Premium contracts",18,BLUE))
	bid_title=label("",15,GREEN)
	bid_title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	card.add_child(bid_title)
	bid_details=label("",13,INK)
	bid_details.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	card.add_child(bid_details)
	bid_accept=action("Accept bid",func(): sim.business_depth.accept(sim); refresh())
	card.add_child(bid_accept)
	bid_skip=action("Skip bid",func(): sim.business_depth.skip(sim); refresh())
	card.add_child(bid_skip)
	bid_stats=label("",13,MUTED)
	bid_stats.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	card.add_child(bid_stats)
	bid_awards=label("",13,MUTED)
	bid_awards.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	card.add_child(bid_awards)

func refresh_premium_bids() -> void:
	if not is_instance_valid(bid_title):
		return
	var market = sim.business_depth
	var eligible: bool = market.eligible(sim)
	var item: Dictionary = market.current(sim)
	bid_title.text=t("Available in sandbox and endless.") if not eligible else (t("Next bid: day %d") % market.next_day if item.is_empty() else t(str(item.name)))
	bid_details.text=""
	if eligible and not item.is_empty():
		var required: float = sim.demand()+float(item.load) if market.active<0 else sim.demand()
		bid_details.text=t(str(item.brief))+"\n"+t("Added %d RPS · SLA %.0f%% · %d days") % [int(item.load),float(item.sla),market.remaining if market.active>=0 else int(item.days)]
		bid_details.text+="\n"+t("Bond $%d · Net reward $%d") % [int(item.bond),int(item.reward)]
		bid_details.text+="\n"+t("Required %d RPS / available %d RPS") % [roundi(required*1.15),roundi(sim.capacity())]
		bid_details.text+="\n"+t("GPU %d · Equipped regions %d") % [int(item.gpu),int(item.regions)]
		bid_details.text+="\n"+t("Bond is lost if any daily SLA or equipment requirement fails.")
		bid_details.add_theme_color_override("font_color",AMBER if sim.capacity()<required*1.15 or not market.requirements(sim,item) else INK)
	bid_accept.disabled=not market.can_accept(sim)
	bid_accept.text=t("In progress" if market.active>=0 else "Accept bid")
	bid_skip.disabled=not eligible or market.active>=0 or item.is_empty()
	bid_stats.text=t("Won %d · Failed %d · Net rewards $%d") % [market.completed,market.failed,market.earnings] if eligible else ""
	if eligible and not market.result.is_empty():
		bid_stats.text+="\n"+t(market.result)
	var lines: PackedStringArray=[]
	if eligible:
		lines.append(t("Career awards: %d/%d") % [market.awards.size(),market.AWARDS.size()])
		for award in market.AWARDS:
			lines.append(("✓ " if str(award.id) in market.awards else "○ ")+t(str(award.title))+" · "+t(str(award.goal)))
	bid_awards.text="\n".join(lines)

# Real rendered frames on the CI runner; not a hardware-independent FPS guarantee.
func capture_benchmark() -> void:
	running=false
	sim=Simulation.new()
	populate_architecture_showroom(sim)
	map_view.model=sim
	map_view.lighting_mode=2
	open_sidebar("Overview")
	refresh()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/benchmark"))
	var rows: Array=[]
	for quality in range(3):
		map_view.graphics_quality=quality
		map_view.queue_redraw()
		await get_tree().create_timer(0.5).timeout
		var frame_times: Array[float]=[]
		var start: int=Time.get_ticks_usec()
		var last: int=start
		var draw_samples: Array[float]=[]
		var initial_draws: int=map_view.redraw_count
		var last_draws: int=initial_draws
		while Time.get_ticks_usec()-start<2000000:
			await RenderingServer.frame_post_draw
			var now: int=Time.get_ticks_usec()
			frame_times.append(float(now-last)/1000.0)
			if map_view.redraw_count!=last_draws:
				draw_samples.append(float(map_view.visual_draw_usec)/1000.0)
				last_draws=map_view.redraw_count
			last=now
		var elapsed_seconds: float=float(last-start)/1000000.0
		frame_times.sort()
		var row := {"quality":quality,"frames":frame_times.size(),"fps":float(frame_times.size())/maxf(0.001,elapsed_seconds),"p95_ms":frame_times[clampi(ceili(frame_times.size()*0.95)-1,0,frame_times.size()-1)],"map_redraws":map_view.redraw_count-initial_draws,"elapsed_seconds":elapsed_seconds,"viewport":str(get_viewport_rect().size),"window_size":str(get_window().size),"static_memory_bytes":Performance.get_monitor(Performance.MEMORY_STATIC)}
		draw_samples.sort()
		row["map_cpu_p95_ms"]=draw_samples[clampi(ceili(draw_samples.size()*0.95)-1,0,draw_samples.size()-1)] if not draw_samples.is_empty() else 0.0
		rows.append(row)
		if not hud_fits():
			push_error("Benchmark HUD outside viewport")
			get_tree().quit(1)
			return
		var img:=get_viewport().get_texture().get_image()
		if img==null or img.is_empty() or img.save_png("res://build/benchmark/quality-%d.png" % quality)!=OK:
			get_tree().quit(1)
			return
	var report:=FileAccess.open("res://build/benchmark/metrics.json",FileAccess.WRITE)
	if report==null:
		get_tree().quit(1)
		return
	report.store_string(JSON.stringify(rows,"  "))
	report.close()
	print("BENCHMARK "+JSON.stringify(rows))
	get_tree().quit(0)

func refresh_local_achievements() -> void:
	if not is_instance_valid(achievement_summary):
		return
	if demo_mode:
		achievement_summary.hide()
		return
	var updated: Array[String]=LaunchProfile.merge_ids(local_achievements,LaunchProfile.earned(sim))
	if updated!=local_achievements:
		local_achievements=updated
		write_settings()
	achievement_summary.text=t("Local achievements: %d/%d") % [local_achievements.size(),LaunchProfile.ids().size()]

func store_shot(name: String, panel: String, outside: bool = false) -> bool:
	open_sidebar(panel)
	map_view.exterior=outside
	map_view.cancel_selection()
	map_view.reset_camera()
	refresh()
	await get_tree().create_timer(0.25).timeout
	await RenderingServer.frame_post_draw
	var img:=get_viewport().get_texture().get_image()
	if not hud_fits() or img==null or img.is_empty() or img.get_size()!=Vector2i(1920,1080):
		push_error("Store capture must be actual 1920x1080 gameplay: "+name)
		return false
	return img.save_png("res://build/store-screenshots/"+name+".png")==OK

func capture_store() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/store-screenshots"))
	for id in ["c1","c3","c4","c5","c6"]:
		if not reset_playthrough(id):
			get_tree().quit(1)
			return
		if not PlaythroughRoutes.prepare(sim,id):
			get_tree().quit(1)
			return
		var item: Dictionary=ScenarioCatalog.find(id)
		while sim.scenario_state=="active" and sim.day<int(item.days):
			if not PlaythroughRoutes.respond_day(sim,id):
				get_tree().quit(1)
				return
			sim.tick()
			if id in ["c3","c4"] and sim.incident!="None":
				break
		var panel: String="SOC" if id=="c4" else ("Enterprise" if id in ["c5","c6"] else "Overview")
		if not await store_shot(id,panel):
			get_tree().quit(1)
			return
		if id=="c6" and not await store_shot("c6-campus","Overview",true):
			get_tree().quit(1)
			return
	get_tree().quit(0)

func setup_management_decisions(parent: VBoxContainer) -> void:
	var card:=panel_box(parent)
	card.add_child(label("Management decisions",18,BLUE))
	decision_title=label("",15,GREEN)
	decision_title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	card.add_child(decision_title)
	decision_detail=label("",13,INK)
	decision_detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	card.add_child(decision_detail)
	var buttons:=HBoxContainer.new()
	card.add_child(buttons)
	decision_accept=action("Commit",func(): sim.decisions.accept(sim); refresh())
	decision_accept.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	buttons.add_child(decision_accept)
	decision_decline=action("Decline",func(): sim.decisions.decline(sim); refresh())
	decision_decline.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	buttons.add_child(decision_decline)

func refresh_management_decisions() -> void:
	if not is_instance_valid(decision_title):
		return
	var d=sim.decisions
	var item: Dictionary=d.current(sim)
	decision_title.text=t(str(item.title)) if not item.is_empty() else (t(d.last) if not d.last.is_empty() else t("Next decision: day %d") % d.due_day)
	decision_detail.text=""
	if not d.available(sim):
		decision_title.text=t("Available in sandbox and endless.")
	elif not item.is_empty():
		decision_detail.text=t(str(item.brief))+"\n"+t("Cost $%d · Reward $%d · %d days") % [int(item.cost),int(item.reward),d.remaining if d.active else int(item.days)]
		decision_detail.text+="\n"+t("Required availability %.0f%%") % float(item.sla)+" · "+t("Condition met" if d.condition_met(sim,item) else "Condition not met")
		decision_detail.text+="\n"+t("Investment is lost if a daily requirement fails.")
	decision_accept.text=t("In progress" if d.active else "Commit")
	decision_accept.disabled=item.is_empty() or d.active or sim.cash<int(item.get("cost",0))
	decision_decline.disabled=item.is_empty() or d.active

func show_scenario_result() -> void:
	if is_instance_valid(result_layer):
		return
	var won: bool=sim.scenario_state=="won"
	result_layer=Control.new()
	add_child(result_layer)
	result_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade:=ColorRect.new()
	shade.color=Color("#071521dd")
	result_layer.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center:=CenterContainer.new()
	result_layer.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var card:=panel_box(center)
	card.custom_minimum_size.x=420
	card.add_theme_constant_override("separation",12)
	var emblem:=TextureRect.new()
	emblem.texture=ConstructionMap.equipment_art("server" if won else "firewall")
	emblem.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emblem.custom_minimum_size=Vector2(120,100)
	card.add_child(emblem)
	var heading:=label("Scenario complete!" if won else "Scenario failed.",32,GREEN if won else RED)
	heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	card.add_child(heading)
	var item: Dictionary=ScenarioCatalog.find(sim.scenario_id)
	var sub:=label(str(item.get("title","")),20,INK)
	sub.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	card.add_child(sub)
	if won and sim.campaign_medal>0:
		var medal:=label(["","Bronze","Silver","Gold"][sim.campaign_medal],24,Color("#f6cc7a"))
		medal.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		card.add_child(medal)
	var detail:=label("",18,MUTED)
	detail.text=t("DAY")+" %d   ·   " % sim.day+t("AVAILABILITY")+" %.1f%%\n" % sim.uptime+t("CASH")+" $%d" % sim.cash
	if not won:
		detail.text+="\n"+t(sim.scenario_failure)
	detail.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	card.add_child(detail)
	var close:=action("Review company",close_scenario_result)
	close.custom_minimum_size.y=44
	card.add_child(close)
	var next:=action("Choose another scenario" if won else "Retry scenario",func():
		close_scenario_result()
		if won:
			show_title()
		else:
			confirm_scenario_retry())
	card.add_child(next)

func close_scenario_result() -> void:
	if is_instance_valid(result_layer):
		result_layer.hide()
		result_layer.queue_free()
		result_layer=null

func setup_customer_market(parent: VBoxContainer) -> void:
	market_card=panel_box(parent)
	market_card.add_child(label("Competitive customer market",18,BLUE))
	market_start=action("Open customer market",func(): sim.customer_market.activate(sim); refresh())
	market_card.add_child(market_start)
	market_offer=label("",14,INK)
	market_offer.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	market_card.add_child(market_offer)
	market_help=label("",13,MUTED)
	market_help.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	market_card.add_child(market_help)
	for tier in range(3):
		var choice: int=tier
		var btn:=action("",func():
			if sim.customer_market.bid(sim,choice):
				audio.play_effect("contract" if sim.customer_market.last_result=="Market bid won" else "failure")
				if sim.customer_market.last_result=="Market bid won":
					show_celebration(t("New customer!"))
			refresh())
		btn.custom_minimum_size.y=48
		market_card.add_child(btn)
		market_bid_buttons.append(btn)
	market_skip=action("Pass on tender",func(): sim.customer_market.skip(sim); refresh())
	market_card.add_child(market_skip)
	market_status=label("",13,GREEN)
	market_status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	market_card.add_child(market_status)
	market_portfolio=label("",13,INK)
	market_portfolio.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	market_card.add_child(market_portfolio)
	market_retention=panel_box(parent)
	market_retention.add_child(label("Customer success desk",18,BLUE))
	retention_summary=label("",13,INK)
	retention_summary.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	market_retention.add_child(retention_summary)
	market_standby=action("",func(): sim.customer_market.standby=not sim.customer_market.standby; refresh())
	market_retention.add_child(market_standby)
	for i in range(3):
		var index: int=i
		var row:=VBoxContainer.new()
		market_retention.add_child(row)
		var info:=label("",13,INK)
		info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		row.add_child(info)
		var remaining_bar:=ProgressBar.new()
		remaining_bar.min_value=0
		remaining_bar.max_value=100
		remaining_bar.show_percentage=false
		remaining_bar.custom_minimum_size.y=7
		row.add_child(remaining_bar)
		var credit:=action("",func():
			if index<sim.customer_market.leases.size():
				sim.customer_market.credit(sim,int(sim.customer_market.leases[index].id))
			refresh())
		row.add_child(credit)
		var renewal:=action("",func():
			if index<sim.customer_market.leases.size():
				sim.customer_market.request_renewal(sim,int(sim.customer_market.leases[index].id))
			refresh())
		row.add_child(renewal)
		retention_rows.append({"row":row,"info":info,"credit":credit,"renewal":renewal,"bar":remaining_bar})

func refresh_customer_market() -> void:
	if not is_instance_valid(market_card):
		return
	var market=sim.customer_market
	market_card.get_parent().visible=market.allowed(sim)
	market_start.visible=not market.enabled
	var item: Dictionary=market.current(sim)
	market_offer.visible=market.enabled
	market_offer.text=t("Next tender: day %d") % market.next_day if item.is_empty() else t(str(item.name))+"\n"+t("%d RPS · %.0f%% SLA · %d days") % [int(item.load),float(item.sla),int(item.term)]+"\n"+t("Required reputation %d · Security %d · GPU %d") % [int(item.rep),int(item.security),int(item.gpu)]
	if sim.strategy.enabled and not item.is_empty():
		market_offer.text+="\n"+t("Tender expires on day %d · Specialization bid points %+d") % [market.next_day+3,sim.strategy.bid_bonus(market.offer)]
	if sim.startup.enabled and not sim.startup.active() and not item.is_empty():
		var standard: Dictionary=market.quote(sim,1)
		var checks: PackedStringArray=[]
		checks.append(("✓ " if standard.capacity_ready else "○ ")+t("Enough capacity for the order"))
		checks.append(("✓ " if standard.ready else "○ ")+t("Required security and AI equipment"))
		checks.append(("✓ " if sim.reputation>=float(item.rep) else "○ ")+t("Required reputation"))
		market_offer.text=t("Customer order")+" · "+t(str(item.name))+"\n"+t("Daily income $%d") % int(standard.fee)+"\n"+t("Contract length %d days") % int(item.term)+"\n"+"\n".join(checks)
		market_offer.tooltip_text=t("%d RPS · %.0f%% SLA · %d days") % [int(item.load),float(item.sla),int(item.term)]+"\n"+t("Required reputation %d · Security %d · GPU %d") % [int(item.rep),int(item.security),int(item.gpu)]
		if int(standard.rival.index)>=0:
			market_offer.text+="\n"+t("Competing bid: %s · $%d/day") % [Enterprise.RIVALS[int(standard.rival.index)],int(standard.rival.fee)]
	else:
		market_offer.tooltip_text=""
	for tier in range(3):
		var btn: Button=market_bid_buttons[tier]
		btn.visible=not item.is_empty()
		if item.is_empty():
			continue
		var q: Dictionary=market.quote(sim,tier)
		btn.text=t(["Budget","Standard","Premium"][tier])+" · $%d/day" % int(q.fee)+"\n"+t("Bid %d/%d · %s") % [int(q.score),int(q.threshold),t("Likely win" if q.wins else ("Likely loss" if q.eligible else "Not eligible"))]
		if sim.startup.enabled and not sim.startup.active():
			btn.text=t(["Budget","Standard","Premium"][tier])+" · $%d/day\n" % int(q.fee)+t("Likely win" if q.wins else ("Risky offer" if q.eligible else "Not eligible"))
		btn.disabled=not q.eligible
		btn.tooltip_text=t("Peak demand %d RPS · Daily penalty $%d") % [int(q.peak),int(q.penalty)]
		if int(q.rival.index)>=0:
			btn.tooltip_text+="\n"+t("Competing bid: %s · $%d/day") % [Enterprise.RIVALS[int(q.rival.index)],int(q.rival.fee)]
		btn.modulate=Color("#a8efca") if q.wins else Color.WHITE
	market_help.visible=sim.strategy.customer_driven
	if sim.strategy.customer_driven:
		market_help.text=t("Cloud market access %.0f%% · Completed leases %d") % [sim.strategy.cloud_access_factor(sim)*100.0,market.expired]
		if not item.is_empty():
			var forecast: Dictionary=market.quote(sim,0)
			market_help.text+="\n"+t("Forecast peak %d RPS · Available %d RPS") % [int(forecast.peak),roundi(sim.capacity())]
			if not forecast.capacity_ready:
				market_help.text+="\n"+t("Add connected capacity before bidding.")
			elif not forecast.ready:
				market_help.text+="\n"+t("Prepare required security or GPU equipment.")
	market_skip.visible=not item.is_empty()
	market_status.visible=market.enabled
	market_status.text=t(market.last_result)+"\n"+t("Won %d · Lost %d · Churn %d") % [market.won,market.lost,market.churn] if market.enabled else ""
	var lines: PackedStringArray=[]
	if market.enabled:
		lines.append(t("Active customers %d/%d · Net $%d/day") % [market.leases.size(),3,market.last_net])
		lines.append(t("Customer net lifetime $%d") % market.total_net)
		if sim.strategy.enabled:
			lines.append(t("Missed tenders %d") % market.missed_tenders)
			for i in range(market.SECTORS.size()):
				lines.append(t(str(market.SECTORS[i].name))+" · "+t("Wins %d") % market.sector_wins[i])
		for lease in market.leases:
			var sector: Dictionary=market.SECTORS[int(lease.sector)]
			lines.append(t(str(sector.name))+" · $%d/day" % int(lease.get("fee",0))+" · "+t("%d days left · %d/2 SLA misses") % [int(lease.remaining),int(lease.misses)])
		lines.append(t("Two consecutive SLA misses lose the customer."))
	market_portfolio.text="\n".join(lines)
	market_portfolio.visible=market.enabled
	refresh_retention()

func setup_market_economy(parent: VBoxContainer) -> void:
	economy_card=panel_box(parent)
	economy_card.add_child(label("Market & financing",18,BLUE))
	economy_activate=action("Enable dynamic economy",func(): sim.market_economy.activate(sim); refresh())
	economy_card.add_child(economy_activate)
	economy_summary=label("",13,INK)
	economy_summary.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	economy_card.add_child(economy_summary)
	for i in range(2):
		var index: int=i
		var btn:=action("",func(): sim.market_economy.borrow(sim,index); refresh())
		btn.custom_minimum_size.y=42
		economy_card.add_child(btn)
		economy_loans.append(btn)
	economy_repay=action("Repay outstanding loan",func(): sim.market_economy.repay(sim,sim.market_economy.loan_balance); refresh())
	economy_card.add_child(economy_repay)

func refresh_market_economy() -> void:
	if not is_instance_valid(economy_card):
		return
	var e=sim.market_economy
	economy_card.get_parent().visible=e.allowed(sim)
	economy_activate.visible=not e.enabled
	economy_summary.visible=e.enabled
	economy_repay.visible=e.enabled and e.loan_balance>0
	economy_repay.disabled=sim.cash<e.loan_balance
	for i in range(economy_loans.size()):
		var btn: Button=economy_loans[i]
		var item: Dictionary=e.PACKAGES[i]
		btn.visible=e.enabled and e.loan_balance==0
		btn.disabled=not e.can_borrow(sim,i)
		btn.text=t(str(item.name))+"  $%d\n" % int(item.amount)+t("%d days · %.1f%% daily interest") % [int(item.days),float(item.rate)*100.0]
	if not e.enabled:
		return
	var phase: Dictionary=e.phase(sim.day)
	var lines: PackedStringArray=[]
	lines.append(t(str(phase.name))+" · "+t("Energy price %.0f%%") % (e.tariff(sim.day)*100.0))
	lines.append(t("Next market shift: day %d") % (1+(floori(float(sim.day-1)/7.0)+1)*7))
	lines.append(t("Outstanding debt $%d · %d days left") % [e.loan_balance,e.term_left])
	lines.append(t("Next principal $%d + interest $%d") % [mini(e.loan_balance,e.installment),e.estimated_interest()])
	lines.append(t("Last cashflow: principal $%d · interest $%d") % [e.last_principal,e.last_interest])
	lines.append(t("Rival customer contracts"))
	for i in range(Enterprise.RIVALS.size()):
		lines.append(Enterprise.RIVALS[i]+" · "+t("%d wins · %d RPS reserved") % [e.rival_wins[i],roundi(e.rival_reserved(i))])
	economy_summary.text="\n".join(lines)

func setup_strategy(parent: VBoxContainer) -> void:
	strategy_panel=VBoxContainer.new()
	parent.add_child(strategy_panel)
	strategy_panel.add_child(label("Strategy headquarters",22,BLUE))
	strategy_enable=action("Enable strategic rules",func(): sim.strategy.activate(sim); refresh())
	strategy_panel.add_child(strategy_enable)
	strategy_summary=label("",14,INK)
	strategy_summary.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	strategy_panel.add_child(strategy_summary)
	setup_infrastructure(strategy_panel)
	var design:=panel_box(strategy_panel)
	design.add_child(label("Facility design",17,BLUE))
	strategy_layout=label("",13,INK)
	strategy_layout.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	design.add_child(strategy_layout)
	design.add_child(action("Inspect heat map",func(): map_view.exterior=false; map_view.heat_view=true; refresh()))
	var specialties:=panel_box(strategy_panel)
	specialties.add_child(label("Business specialization",17,BLUE))
	for i in range(4):
		var index: int=i
		var btn:=action("",func(): sim.strategy.choose_profile(sim,index); refresh())
		btn.custom_minimum_size.y=46
		specialties.add_child(btn)
		strategy_profiles.append(btn)
	var story:=panel_box(strategy_panel)
	story.add_child(label("Boardroom decisions",17,BLUE))
	strategy_story=label("",13,INK)
	strategy_story.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	story.add_child(strategy_story)
	for i in range(2):
		var choice: int=i
		var btn:=action("",func(): sim.strategy.choose_story(sim,choice); refresh())
		btn.custom_minimum_size.y=42
		story.add_child(btn)
		strategy_choices.append(btn)
	var career:=panel_box(strategy_panel)
	career.add_child(label("Career roadmap",17,BLUE))
	strategy_goals=label("",13,INK)
	strategy_goals.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	career.add_child(strategy_goals)
	strategy_panel.hide()

func refresh_strategy() -> void:
	if not is_instance_valid(strategy_panel):
		return
	var st=sim.strategy
	strategy_enable.visible=not st.enabled and st.allowed(sim)
	strategy_summary.text=t("Available in sandbox and endless.") if not st.allowed(sim) else t("Enable for layout efficiency, career decisions and strategic goals.")
	for child in strategy_panel.get_children():
		if child is PanelContainer:
			child.visible=st.enabled
	if not st.enabled:
		return
	strategy_summary.text=t(str(st.PROFILES[st.profile].name))+"\n"+t("Certified employees %d · Stable profitable days %d") % [st.active_certifications(sim),st.total_stable]
	if not st.training.is_empty():
		strategy_summary.text+="\n"+t("Training: %s · %d days") % [t(str(st.training.role)),int(st.training.left)]
	var m: Dictionary=st.metrics(sim)
	strategy_layout.text=t("Expansion overhead $%d/day") % st.facility_overhead(sim)+"\n"+t("Rack heat %.0f%% · Layout power %.0f%%") % [float(m.heat)*100.0,float(m.power)*100.0]+"\n"+t("Hotspots %d · Cooled racks %d/%d") % [int(m.hotspots),int(m.cooled),int(m.racks)]+"\n"+t("Leave aisles and place cooling next to hot equipment.")+"\n"+t("Heat map: red hotspots · amber normal · teal cooled")
	for i in range(strategy_profiles.size()):
		var btn: Button=strategy_profiles[i]
		var item: Dictionary=st.PROFILES[i]
		btn.text=t(str(item.name))+"\n"+t("Active" if i==st.profile else "Switch $1000")
		btn.tooltip_text=t(str(item.brief))+"\n"+t(["No sector advantage","Web hosting bids +14 · VM/storage revenue +18%","Finance bids +14 · DB/Kubernetes revenue +18%","AI bids +14 · AI service revenue +22%"][i])
		btn.disabled=i==st.profile or sim.cash<1000 or sim.day-st.last_switch<7
		btn.modulate=Color("#a8efca") if i==st.profile else Color.WHITE
	var item: Dictionary=st.current_story()
	if not item.is_empty():
		strategy_story.text=t(str(item.title))+"\n"+t(str(item.brief))+"\n"+t("Choose before advancing; otherwise the free option is used.")+(("\n"+t("Renting adds 300 RPS and up to $500/day revenue.")) if st.story_index==1 else "")
	elif st.active_story>=0:
		strategy_story.text=t(str(st.STORIES[st.active_story].title))+"\n"+t("Days remaining %d · Successful days %d/2") % [st.story_remaining,st.story_days_ok]
	else:
		strategy_story.text=t(st.story_result)+"\n"+t("Next boardroom decision: day %d") % st.story_due
	for i in range(2):
		var btn: Button=strategy_choices[i]
		btn.visible=not item.is_empty()
		if not item.is_empty():
			btn.text=t(str(item.paid if i==0 else item.free))+("  $%d" % int(item.cost) if i==0 else "  $0")
			btn.disabled=i==0 and sim.cash<int(item.cost)
	var lines: PackedStringArray=[]
	for pair in [["foundation","Foundation: 7 stable days and 2 market wins"],["specialist","Specialist: 2 certified staff, 2 story wins and $15000 customer net"],["international","International: 2 equipped regions and $50000 cloud profit at 98% SLA"],["legacy","Legacy: all earlier goals, 90 stable days and $100000 cash"]]:
		lines.append(("✓ " if pair[0] in st.milestones else "○ ")+t(str(pair[1])))
	strategy_goals.text=t("Milestones %d/4") % st.milestones.size()+"\n"+"\n".join(lines)

func refresh_next_action() -> void:
	if not is_instance_valid(guide_text):
		return
	guide_target="Goals"
	var key: String="Review objectives and plan your next investment."
	if sim.strategy.pending:
		guide_target="Strategy"
		key="A boardroom decision needs your attention."
	elif sim.cyber_active():
		guide_target="SOC"
		key="Contain the incident before buying more servers."
	elif sim.power_factor()<0.99:
		guide_target="generator"
		key="Add generation before adding more compute."
	elif sim.thermal_factor()<0.99:
		guide_target="cooler"
		key="Cooling is limiting capacity. Place a cooling unit."
	elif sim.strategy.customer_driven and sim.customer_market.at_risk():
		guide_target="Clients"
		key="Review at-risk accounts and resolve SLA problems."
	elif sim.strategy.customer_driven and sim.customer_market.renewal_due():
		guide_target="Clients"
		key="Review renewal offers before the current terms end."
	elif sim.strategy.enabled and int(sim.strategy.metrics(sim).hotspots)>0:
		guide_target="Strategy"
		key="Hot racks detected. Inspect the local heat map."
	elif sim.capacity()<sim.demand()*1.15 or (sim.strategy.customer_driven and sim.customer_market.leases.size()<3 and not sim.customer_market.current(sim).is_empty() and sim.capacity()<float(sim.customer_market.quote(sim,0).peak)*0.90):
		var online: Dictionary=sim.online_strengths()
		var compute: float=float(online.server)*850.0*(1.0+int(sim.tech.compute)*0.20)
		var database: float=float(online.database)*900.0*(1.0+int(online.cache)*0.22)
		var network: float=float(online.network)*1200.0
		guide_target="wire" if int(sim.online_counts().server)<int(sim.equipment.server) or int(sim.online_counts().database)<int(sim.equipment.database) or int(sim.online_counts().network)<int(sim.equipment.network) else ("network" if network<=minf(compute,database) else ("server" if compute<=database else "database"))
		key="Prepare 15% traffic headroom before taking another client."
	elif not sim.customer_market.current(sim).is_empty() and sim.customer_market.leases.size()<3:
		guide_target="Clients"
		key="Compare customer bids, expected income and penalties."
	elif sim.strategy.enabled and sim.strategy.profile==0 and sim.cash>=3000:
		guide_target="Strategy"
		key="Choose a business specialization to shape your company."
	elif sim.staff.is_empty() and sim.cash>=2000:
		guide_target="Team"
		key="Hire staff to reduce wear and prepare for research."
	guide_text.text=t(key)
	starter_progress.visible=sim.strategy.customer_driven and not sim.strategy.starter_rewarded
	if starter_progress.visible:
		starter_progress.text=t("First customer milestone · $1800")+"\n"+("✓ " if sim.customer_market.won>0 else "○ ")+t("Win a competitive customer bid")+"\n"+("✓ " if sim.staff.size()>0 else "○ ")+t("Hire one employee")+"\n"+("✓ " if sim.customer_market.expired>0 else "○ ")+t("Complete one customer lease")
	guide_button.text=t("Inspect")+" · "+t(guide_target.capitalize())
	guide_button.tooltip_text=t(key)
	guide_button.disabled=Simulation.EQUIPMENT.has(guide_target) and (not sim.can_buy(guide_target) or not sim.valid_cell(sim.first_free()))

func go_to_recommended() -> void:
	if guide_target=="wire":
		map_view.exterior=false
		map_view.select_wire()
	elif Simulation.EQUIPMENT.has(guide_target):
		map_view.exterior=false
		for category in SHOP_GROUPS:
			if guide_target in SHOP_GROUPS[category]:
				select_shop(str(category))
				break
		purchase(guide_target)
	else:
		open_sidebar(guide_target)
	refresh()

func refresh_retention() -> void:
	if not is_instance_valid(market_retention):
		return
	var market=sim.customer_market
	market_retention.get_parent().visible=sim.strategy.customer_driven and market.enabled
	if not sim.strategy.customer_driven:
		return
	retention_summary.text=t("Renewals %d · Recovery credits %d") % [market.renewed,market.saved_accounts]+"\n"+t("Standby costs $90 per active day, plus $450 when deployed.")+"\n"+t("Last standby cost $%d") % market.standby_cost
	market_standby.text=t("Standby protection: ON" if market.standby else "Standby protection: OFF")
	market_standby.modulate=Color("#a8efca") if market.standby else Color.WHITE
	market_standby.tooltip_text=t("Adds 6 kW emergency power, reduces traffic surges and hardware penalties. Does not stop cyber attacks.")
	for i in range(retention_rows.size()):
		var ui: Dictionary=retention_rows[i]
		ui.row.visible=i<market.leases.size()
		if i>=market.leases.size():
			continue
		var lease: Dictionary=market.leases[i]
		var sector: Dictionary=market.SECTORS[int(lease.sector)]
		ui.info.text=t(str(sector.name))+" · "+t("%d days left · SLA misses %d") % [int(lease.remaining),int(lease.get("bad_days",0))]
		ui.info.add_theme_color_override("font_color",RED if int(lease.misses)>0 else GREEN)
		ui.bar.value=100.0*float(lease.remaining)/maxf(1.0,float(sector.term))
		ui.bar.modulate=Color("#f19283") if int(lease.misses)>0 else (Color("#f1c678") if int(lease.remaining)<=3 else Color("#9ee5cf"))
		ui.info.text+="\n"+t("$%d/day · %.0f%% SLA · %d RPS") % [int(lease.fee),float(sector.sla),int(sector.load)]
		ui.credit.text=t("Issue service credit $%d") % market.credit_cost(lease)
		ui.credit.visible=int(lease.misses)>0
		ui.credit.disabled=not market.can_credit(sim,lease)
		ui.credit.tooltip_text=t("Once per term. Clears the current consecutive miss, not the record or underlying outage.")
		ui.renewal.visible=int(lease.remaining)<=3
		ui.renewal.text=t("Renewal scheduled") if bool(lease.get("renew",false)) else t("Renew at $%d/day") % market.renewal_price(sim,lease)
		ui.renewal.disabled=not market.can_renew(sim,lease)
		ui.renewal.tooltip_text=t("Requires at most two missed SLA days, no current miss, and 15% capacity headroom.")

# RC42: deterministic, continuously rendered QA film. No screenshots are stitched.
# It uses the same purchase, bidding, response and daily-settlement APIs as gameplay.
var video_caption: Label
var video_chapters: Array=[]
var video_start_frame: int=0

func video_stage(chapter: String, panel: String, seconds: float=2.0, outside: bool=false, overlay_mode: int=0) -> bool:
	map_view.exterior=outside
	open_sidebar(panel)
	map_view.cancel_selection()
	map_view.design_overlay=overlay_mode
	refresh()
	video_caption.text=chapter
	print("VIDEO chapter: "+chapter+" day="+str(sim.day))
	await get_tree().process_frame
	if panel=="Clients" and sim.strategy.customer_driven and is_instance_valid(market_retention) and market_retention.is_visible_in_tree() and not sim.customer_market.leases.is_empty():
		focus_sidebar.ensure_control_visible(market_retention)
	await RenderingServer.frame_post_draw
	if not hud_fits():
		push_error("Video HUD outside viewport: "+chapter)
		return false
	video_chapters.append({"chapter":chapter,"frame":Engine.get_process_frames()-video_start_frame,"day":sim.day,"cash":sim.cash,"uptime":sim.uptime,"incident":sim.incident,"scenario":sim.scenario_id,"state":sim.scenario_state,"grid":sim.grid_size,"customers":sim.customer_market.leases.size(),"wins":sim.customer_market.won,"completed_terms":sim.customer_market.expired,"churn":sim.customer_market.churn,"renewals":sim.customer_market.renewed,"exterior":outside,"panel":panel,"startup":sim.startup.snapshot(),"contracts":sim.contracts.size(),"design_metrics":sim.design.metrics(sim) if sim.design.enabled else {}})
	await get_tree().create_timer(seconds).timeout
	return true

func video_build(targets: Dictionary) -> bool:
	for key in targets:
		while int(sim.equipment[key])<int(targets[key]):
			var cell: Vector2i=PlaythroughRoutes.free_equipment_cell(sim)
			if not PlaythroughRoutes.build_to(sim,{key:int(sim.equipment[key])+1}):
				return false
			map_view.construction_pulses.append({"cell":cell,"start":map_view.phase})
			audio.play_effect("build")
			refresh()
			await get_tree().create_timer(0.32).timeout
	return true

func capture_video() -> void:
	autosave=false
	running=false
	graphics_quality=1
	map_view.graphics_quality=1
	video_start_frame=Engine.get_process_frames()
	var overlay:=PanelContainer.new()
	overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE
	overlay.add_theme_stylebox_override("panel",premium_frame(Color("#102837ed"),Color("#6eb3b5"),false))
	map_view.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	overlay.offset_top=-42.0
	overlay.offset_bottom=-5.0
	overlay.offset_left=8.0
	overlay.offset_right=-8.0
	video_caption=label("",16,INK)
	video_caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	video_caption.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	video_caption.mouse_filter=Control.MOUSE_FILTER_IGNORE
	overlay.add_child(video_caption)
	if not reset_playthrough("","Relaxed"):
		get_tree().quit(1)
		return
	sim.strategy.activate(sim)
	sim.customer_market.activate(sim)
	sim.market_economy.activate(sim)
	sim.strategy.enable_customer_growth(sim)
	sim.customer_market.standby=true
	if not await video_stage("01 / STARTUP — first customer","Overview",3.0):
		get_tree().quit(1)
		return
	if not await video_build({"server":2,"database":2,"network":2,"cooler":2,"generator":1}) or not sim.hire_staff():
		get_tree().quit(1)
		return
	if not await video_stage("02 / TENDER — compare prices and SLA","Clients",3.5):
		get_tree().quit(1)
		return
	if not sim.customer_market.bid(sim,0) or sim.customer_market.leases.size()!=1:
		get_tree().quit(1)
		return
	audio.play_effect("milestone")
	advance()
	if not await video_stage("03 / FIRST PAYMENT — real daily revenue","Clients",3.0):
		get_tree().quit(1)
		return
	while not sim.customer_market.leases.is_empty() and sim.cash>=0 and sim.day<15:
		for lease in sim.customer_market.leases:
			if sim.customer_market.can_credit(sim,lease):
				sim.customer_market.credit(sim,int(lease.id))
		if sim.strategy.pending:
			sim.strategy.choose_story(sim,0 if sim.cash>=2500 else 1)
		if sim.cyber_active():
			if not sim.infected.is_empty():
				sim.respond("restore")
			elif sim.incident=="DDoS":
				sim.respond("mitigate")
			else:
				sim.respond("contain")
		if sim.wear>20.0:
			sim.repair_facility()
		advance()
		await get_tree().create_timer(0.45).timeout
	if not await video_stage("04 / CUSTOMER OUTCOME — actual contract result","Clients",3.0):
		get_tree().quit(1)
		return
	if not reset_playthrough("c3") or not PlaythroughRoutes.prepare(sim,"c3"):
		get_tree().quit(1)
		return
	if not await video_stage("05 / BLACKOUT CAMPAIGN — backup power ready","Goals",3.0):
		get_tree().quit(1)
		return
	for step in range(2):
		if sim.day>=3:
			break
		advance()
		await get_tree().create_timer(0.5).timeout
	if sim.incident!="Power outage" or not await video_stage("06 / GRID FAILURE — live backup equipment","Overview",4.0):
		get_tree().quit(1)
		return
	for step in range(15):
		if sim.scenario_state!="active" or sim.day>=15:
			break
		advance()
		await get_tree().create_timer(0.45).timeout
	if not await video_stage("07 / BLACKOUT DEBRIEF — actual campaign result","Goals",3.0):
		get_tree().quit(1)
		return
	if not reset_playthrough("c4") or not PlaythroughRoutes.prepare(sim,"c4"):
		get_tree().quit(1)
		return
	if not await video_stage("08 / SECURITY — staff and operations room","SOC",3.0):
		get_tree().quit(1)
		return
	for step in range(2):
		if sim.day>=3:
			break
		advance()
		await get_tree().create_timer(0.5).timeout
	if sim.incident!="Ransomware" or not await video_stage("09 / RANSOMWARE — inspect active incident","SOC",4.0):
		get_tree().quit(1)
		return
	for step in range(22):
		if sim.scenario_state!="active" or sim.day>=22:
			break
		if not PlaythroughRoutes.respond_day(sim,"c4"):
			get_tree().quit(1)
			return
		advance()
		await get_tree().create_timer(0.45).timeout
	if not await video_stage("10 / SECURITY DEBRIEF — actual campaign result","Goals",3.0):
		get_tree().quit(1)
		return
	map_view.lighting_mode=2
	if not await video_stage("11 / CAMPUS — night operations","Overview",3.5,true):
		get_tree().quit(1)
		return
	# A controlled design demonstration, clearly separated from the campaign route.
	if not prepare_infrastructure_fixture():
		get_tree().quit(1)
		return
	set_shop_visible(false)
	if not await video_stage("12 / DESIGN FIXTURE — grounded racks and airflow","Strategy",5.0,false,1):
		get_tree().quit(1)
		return
	if not await video_stage("13 / BACKBONE — real farm connectivity","Strategy",4.0,false,4):
		get_tree().quit(1)
		return
	if not await video_stage("14 / REDUNDANCY — linked rack status","Strategy",4.0,false,3):
		get_tree().quit(1)
		return
	map_view.overhead_visible=true
	if not await video_stage("15 / FACILITY — grounded racks and supported cable trays","Overview",5.0,false,0):
		get_tree().quit(1)
		return
	new_difficulty="Standard"
	show_title()
	var primary: Button=title_layer.find_child("PrimaryNewGame",true,false) as Button
	if primary==null or primary.disabled:
		get_tree().quit(1)
		return
	primary.pressed.emit()
	sim.rng.seed=42
	if not sim.startup.enabled or sim.startup.stage!=0 or not sim.layout.is_empty() or not sim.contracts.is_empty():
		get_tree().quit(1)
		return
	if not await video_stage("16 / FOUNDER — empty facility and lease choice","Overview",3.0):
		get_tree().quit(1)
		return
	founder_name.text="Northstar Hosting"
	founder_buttons[0].pressed.emit()
	if sim.startup.stage!=1:
		get_tree().quit(1)
		return
	refresh()
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var order_image:=get_viewport().get_texture().get_image()
	if order_image.save_png("res://build/video/first-customer-order.png")!=OK:
		get_tree().quit(1)
		return
	pulse_action.pressed.emit()
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	if get_viewport().get_texture().get_image().save_png("res://build/video/kit-installation.png")!=OK:
		get_tree().quit(1)
		return
	pulse_action.pressed.emit()
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	if get_viewport().get_texture().get_image().save_png("res://build/video/first-contract.png")!=OK:
		get_tree().quit(1)
		return
	if sim.startup.stage!=2:
		get_tree().quit(1)
		return
	if not await video_stage("17 / FIRST SALE — contract and installation payment","Overview",3.0):
		get_tree().quit(1)
		return
	advance()
	if not await video_stage("18 / LAUNCH ALERT — capacity or traffic shaping","Overview",3.0):
		get_tree().quit(1)
		return
	founder_buttons[1].pressed.emit()
	if sim.startup.launch_choice!=1:
		get_tree().quit(1)
		return
	advance()
	advance()
	pulse_action.pressed.emit()
	founder_upgrade.pressed.emit()
	if sim.startup.stage!=5 or sim.startup.upgrade_cost(sim)!=0:
		get_tree().quit(1)
		return
	if not await video_stage("19 / TENDER — compare margin and rival score","Overview",3.0):
		get_tree().quit(1)
		return
	founder_buttons[0].pressed.emit()
	if sim.startup.stage!=6:
		get_tree().quit(1)
		return
	for i in range(3):
		advance()
	if sim.startup.stage!=7 or not await video_stage("20 / GRADUATION — profitable regional company","Overview",4.0):
		get_tree().quit(1)
		return
	# Capture a real paid furniture replacement after graduation without altering chapter checkpoints.
	var furnished: bool=false
	for y in range(sim.grid_size-1):
		for x in range(sim.grid_size-1):
			var corner:=Vector2i(x,y)
			if not sim.room_valid(Rect2i(corner,Vector2i(2,2)),"Office"):
				continue
			if not sim.construct_room(corner,corner+Vector2i.ONE,"Office"):
				continue
			if sim.buy_furniture(corner,3):
				furnished=true
				break
		if furnished:
			break
	if not furnished:
		get_tree().quit(1)
		return
	open_sidebar("Rooms")
	furniture_buttons[3].pressed.emit()
	video_caption.text="WORKPLACE — real paid furniture customization"
	refresh()
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	if get_viewport().get_texture().get_image().save_png("res://build/video/furnished-workplace.png")!=OK:
		get_tree().quit(1)
		return
	var report:=FileAccess.open("res://build/video/chapters.json",FileAccess.WRITE)
	if report==null:
		get_tree().quit(1)
		return
	report.store_string(JSON.stringify({"mode":"scripted fixed-step gameplay, not realtime performance","seed":42,"fps":24,"start_frame":video_start_frame,"chapters":video_chapters},"  "))
	report.close()
	print("VIDEO complete: %d real gameplay chapters" % video_chapters.size())
	get_tree().quit(0)

var infrastructure_card: VBoxContainer
var infrastructure_summary: Label
var infrastructure_enable: Button
var infrastructure_tools: VBoxContainer
var infrastructure_farm: OptionButton
var infrastructure_length: OptionButton
var infrastructure_face: OptionButton
var infrastructure_notice: Label

func setup_infrastructure(parent: VBoxContainer) -> void:
	var wrapper:=VBoxContainer.new()
	parent.add_child(wrapper)
	infrastructure_card=panel_box(wrapper)
	infrastructure_card.add_child(label("Infrastructure design",18,BLUE))
	infrastructure_summary=label("",13,INK)
	infrastructure_summary.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	infrastructure_card.add_child(infrastructure_summary)
	infrastructure_enable=action("Enable infrastructure design",func(): sim.design.activate(sim); refresh())
	infrastructure_card.add_child(infrastructure_enable)
	infrastructure_tools=VBoxContainer.new()
	infrastructure_card.add_child(infrastructure_tools)
	infrastructure_tools.add_child(label("Rack row planner",15,BLUE))
	infrastructure_farm=OptionButton.new()
	for role in sim.design.FARMS:
		infrastructure_farm.add_item(str(role)+" Farm")
	infrastructure_tools.add_child(infrastructure_farm)
	infrastructure_length=OptionButton.new()
	for count in [2,3,4,5,6]:
		infrastructure_length.add_item("%d racks" % count)
	infrastructure_tools.add_child(infrastructure_length)
	infrastructure_face=OptionButton.new()
	for direction in ["+X"," +Y","-X","-Y"]:
		infrastructure_face.add_item(t("Rack front")+" "+direction)
	infrastructure_tools.add_child(infrastructure_face)
	infrastructure_tools.add_child(action("Place rack row",func():
		var role: String=sim.design.FARMS[infrastructure_farm.selected]
		map_view.select_row(role,infrastructure_length.selected+2,infrastructure_face.selected)
		refresh()))
	infrastructure_tools.add_child(action("Auto-wire backbone / ToR",func():
		var added: int=sim.design.auto_wire(sim)
		infrastructure_notice.text=t("Cables added: %d") % added
		refresh()))
	infrastructure_notice=label("",12,MUTED)
	infrastructure_notice.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	infrastructure_tools.add_child(infrastructure_notice)
	var modes:=GridContainer.new()
	modes.columns=2
	infrastructure_tools.add_child(modes)
	for i in range(6):
		var mode: int=i
		var name_text: String=["Physical layout","Hot / cold aisles","Power supply","Network routes","Logical topology","SLA risk"][i]
		modes.add_child(action(name_text,func():
			map_view.cancel_selection()
			map_view.exterior=false
			map_view.heat_view=false
			map_view.design_overlay=mode
			refresh()))
	infrastructure_tools.add_child(action("Inspect heat map",func():
		map_view.cancel_selection()
		map_view.design_overlay=0
		map_view.exterior=false
		map_view.heat_view=true
		refresh()))

func refresh_infrastructure() -> void:
	if not is_instance_valid(infrastructure_summary):
		return
	var d=sim.design
	infrastructure_enable.visible=not d.enabled and d.allowed(sim)
	infrastructure_tools.visible=d.enabled
	if not d.enabled:
		infrastructure_summary.text=t("Plan rack rows and redundant network paths in sandbox or endless.")
		return
	var m: Dictionary=d.metrics(sim)
	infrastructure_summary.text=t("Racks %d · Aligned %d · Blocked %d") % [int(m.racks),int(m.aligned),int(m.blocked)]+"\n"+t("Backbone %d · ToR %d · Dual racks %d") % [int(m.cores),int(m.switches),int(m.dual)]+"\n"+t("Heat %.0f%% · Power %.0f%% · Network %.0f%%") % [float(m.heat)*100.0,float(m.power)*100.0,float(m.network)*100.0]
	if not map_view.row_role.is_empty():
		infrastructure_notice.text=t("Rack row: %d × %s · $%d") % [map_view.row_length,map_view.row_role,int(sim.EQUIPMENT[d.KEYS[map_view.row_role]].cost)*map_view.row_length]

func prepare_infrastructure_fixture() -> bool:
	if not reset_playthrough("","Relaxed"):
		return false
	# Controlled architecture test budget, not earned through the campaign.
	sim.cash=160000
	while sim.grid_size<9:
		if not sim.expand():
			return false
	sim.strategy.activate(sim)
	sim.design.activate(sim)
	if not sim.design.build_row(sim,Vector2i(2,2),4,0,"WEB"):
		return false
	if not sim.design.build_row(sim,Vector2i(4,2),4,2,"WAS"):
		return false
	if not sim.design.build_row(sim,Vector2i(6,2),3,0,"DB"):
		return false
	for item in [["network",Vector2i(6,0)],["switch",Vector2i(7,0)],["switch",Vector2i(8,0)],["cooler",Vector2i(2,7)],["cooler",Vector2i(4,7)],["cooler",Vector2i(6,7)],["generator",Vector2i(8,7)],["generator",Vector2i(8,8)]]:
		if not sim.buy_at(str(item[0]),item[1]):
			return false
	# Separate live utility equipment and operations room from the three rack rows.
	for item in [["generator",Vector2i(7,8)],["generator",Vector2i(6,8)],["cooler",Vector2i(4,8)]]:
		if not sim.buy_at(str(item[0]),item[1]):
			return false
	if not sim.construct_room(Vector2i(0,6),Vector2i(1,8),"SOC"):
		return false
	if not PlaythroughRoutes.hire_role(sim,"Operations") or not PlaythroughRoutes.hire_role(sim,"Security"):
		return false
	sim.design.auto_wire(sim)
	var m: Dictionary=sim.design.metrics(sim)
	return int(m.aligned)>=8 and int(m.dual)>=11 and int(m.cores)>=2

var founder_wrapper: VBoxContainer
var founder_heading: Label
var founder_body: Label
var founder_result: Label
var founder_meter: ProgressBar
var founder_name: LineEdit
var founder_buttons: Array[Button]=[]
var founder_wire: Button
var founder_upgrade: Button
var founder_legacy_overview: Array=[]
var founder_was_active: bool=false

func new_founder_game() -> void:
	session_started=true
	save_slot=chosen_slot
	write_settings()
	sim=Simulation.new()
	sim.configure_difficulty(new_difficulty)
	sim.startup.start(sim)
	map_view.model=sim
	map_view.design_overlay=0
	map_view.heat_view=false
	map_view.overhead_visible=false
	map_view.exterior=false
	map_view.floating_effects.clear()
	map_view.cancel_selection()
	map_view.reset_camera()
	select_shop("Core")
	open_sidebar("Overview")
	founder_name.text=""
	running=false
	elapsed=0.0
	refresh()

func setup_founder(parent: VBoxContainer) -> void:
	founder_wrapper=VBoxContainer.new()
	parent.add_child(founder_wrapper)
	var card:=panel_box(founder_wrapper)
	(card.get_parent() as PanelContainer).add_theme_stylebox_override("panel",premium_frame(Color("#293f40"),Color("#658f83"),false))
	card.add_theme_constant_override("separation",5)
	card.add_child(label("Your business",22,GREEN))
	founder_heading=label("",19,BLUE)
	founder_heading.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	card.add_child(founder_heading)
	founder_meter=ProgressBar.new()
	founder_meter.max_value=7
	founder_meter.show_percentage=false
	founder_meter.custom_minimum_size.y=9
	style_meter(founder_meter)
	card.add_child(founder_meter)
	business_rank_label=label("",15,GREEN)
	business_rank_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	card.add_child(business_rank_label)
	business_rank_meter=ProgressBar.new()
	business_rank_meter.max_value=3
	business_rank_meter.show_percentage=false
	business_rank_meter.custom_minimum_size.y=7
	style_meter(business_rank_meter)
	card.add_child(business_rank_meter)
	business_rank_claim=action("Claim promotion",func():
		var reward: int=sim.company_growth.promote(sim)
		if reward>0:
			show_celebration(t("Company level up!")+" · Lv.%d  +$%d" % [sim.company_growth.level,reward])
			audio.play_effect("promotion")
		refresh())
	business_rank_claim.custom_minimum_size.y=40
	card.add_child(business_rank_claim)
	founder_body=label("",14,INK)
	founder_body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	card.add_child(founder_body)
	var offer_box:=panel_box(card)
	founder_offer_card=offer_box.get_parent() as PanelContainer
	founder_offer_card.add_theme_stylebox_override("panel",premium_frame(Color("#3b5146"),Color("#b6b879"),false))
	var offer_row:=HBoxContainer.new()
	offer_box.add_child(offer_row)
	founder_portrait=TextureRect.new()
	founder_portrait.custom_minimum_size=Vector2(54,54)
	founder_portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	founder_portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	offer_row.add_child(founder_portrait)
	founder_offer=label("",17,Color("#fff0b8"))
	founder_offer.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	founder_offer.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	offer_row.add_child(founder_offer)
	founder_checklist=label("",14,GREEN)
	founder_checklist.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	offer_box.add_child(founder_checklist)
	founder_result=label("",13,GREEN)
	founder_result.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	founder_name=LineEdit.new()
	founder_name.placeholder_text=t("Company name")
	founder_name.max_length=32
	card.add_child(founder_name)
	for i in range(4):
		var slot: int=i
		var btn:=action("",func(): founder_action(slot))
		btn.custom_minimum_size.y=44
		btn.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		card.add_child(btn)
		founder_buttons.append(btn)
		if i==0:
			btn.add_theme_stylebox_override("normal",premium_frame(Color("#376c59"),Color("#b5e5b1"),true))
	founder_details_toggle=action("Technical details",func(): founder_details_open=not founder_details_open; refresh())
	card.add_child(founder_details_toggle)
	founder_details=VBoxContainer.new()
	card.add_child(founder_details)
	founder_details.add_child(founder_result)
	founder_auto_wire=CheckButton.new()
	founder_auto_wire.button_pressed=true
	founder_auto_wire.text=t("Auto-connect new equipment")
	founder_details.add_child(founder_auto_wire)
	founder_wire=action("Connect installed equipment",func(): sim.startup.wire(sim); refresh())
	founder_details.add_child(founder_wire)
	founder_upgrade=action("",func():
		var before: Dictionary=sim.layout.duplicate()
		if sim.startup.upgrade(sim):
			map_view.animate_new_equipment(before)
			show_celebration(t("Capacity upgraded!"))
		refresh())
	card.add_child(founder_upgrade)
	founder_wrapper.hide()

func set_founder_button(slot: int,caption: String,ready: bool=true) -> void:
	var btn: Button=founder_buttons[slot]
	btn.text=caption
	btn.visible=true
	btn.disabled=not ready or sim.cash<0

func founder_action(slot: int) -> void:
	var f=sim.startup
	var previous: int=f.stage
	var before_layout: Dictionary=sim.layout.duplicate()
	var ok: bool=false
	match f.stage:
		0: ok=f.rent(sim,slot,founder_name.text)
		1:
			if slot==0: ok=f.build_kit(sim)
			elif slot==1: ok=f.first_contract(sim)
			else: select_shop("Core")
		2: advance()
		3:
			if f.launch_choice<0: ok=f.choose_launch(sim,slot)
			else: advance()
		4: ok=f.hire(sim)
		5:
			if slot<3: ok=f.bid(sim,slot)
			else: advance()
		6: advance()
		7:
			open_sidebar("Rooms" if slot==1 else "Clients")
			return
	if ok and previous==1 and slot==0:
		map_view.animate_new_equipment(before_layout)
		show_celebration(t("Equipment ready!"))
	if ok and previous!=f.stage:
		audio.play_effect("milestone")
	if ok:
		running=false
	refresh()

func refresh_founder() -> void:
	if not is_instance_valid(founder_wrapper):
		return
	var f=sim.startup
	var active: bool=f.active()
	founder_wrapper.visible=f.enabled
	if active or founder_was_active:
		for child in founder_legacy_overview:
			child.visible=not active
	if founder_was_active and not active:
		open_sidebar(current_sidebar)
	founder_was_active=active
	for key in buy_buttons:
		buy_buttons[key].visible=key in SHOP_GROUPS[shop_category] and f.allowed_equipment(key)
	if not f.enabled:
		return
	if active:
		pause_button.disabled=not f.can_advance(sim) or sim.cash<0
		next_day_button.disabled=pause_button.disabled
		expand_button.disabled=expand_button.disabled or f.stage<5
		for tab in sidebar_tabs:
			if tab in ["Enterprise","Lab","Strategy","Stats"]:
				sidebar_tabs[tab].hide()
		pulse_status.text=t(["Open your first office","A customer is waiting","Earn your first daily income","Keep your first customer happy","Build your team","Win a bigger customer","Grow a profitable company"][f.stage])
		pulse_action.text=t(["Choose an office","Prepare the order","Run a day","Review the launch","Hire an employee","Review the offer","Run a day"][f.stage])
		pulse_status.add_theme_color_override("font_color",Color("#ffdda0"))
		pulse_target="Overview"
		operations_tip.text=t("Follow the founder journey in Overview.")
	founder_heading.text="%d/7 · %s" % [mini(f.stage+1,7),t(f.TITLES[f.stage])]
	founder_offer.text=""
	founder_checklist.text=""
	refresh_company_growth()
	founder_offer_card.visible=f.stage in [1,2,3,5,6,7]
	founder_offer.visible=founder_offer_card.visible
	founder_portrait.visible=f.stage in [1,3,5]
	founder_portrait.texture=map_view.visitor_portrait(f.stage==5)
	founder_details_toggle.visible=active
	founder_details.visible=founder_details_open
	founder_checklist.visible=f.stage in [1,5,6]
	founder_meter.value=f.stage
	founder_name.visible=f.stage==0
	founder_auto_wire.visible=active and f.stage in [1,3,5,6]
	founder_auto_wire.text=t("Auto-connect new equipment")
	founder_wire.visible=founder_auto_wire.visible
	founder_upgrade.visible=active and f.stage in [3,5,6] and f.upgrade_cost(sim)>0
	founder_upgrade.text=t("Install capacity upgrade")+" · $%d" % f.upgrade_cost(sim)
	founder_upgrade.disabled=sim.cash<f.upgrade_cost(sim)
	founder_name.placeholder_text=t("Company name")
	founder_result.text=t(f.result)+"\n"+t("Capacity %d / Needed %d") % [roundi(sim.capacity()),roundi(sim.demand())]+"\n"+t("Cash $%d · Upkeep $%d/day") % [sim.cash,sim.upkeep()]
	for btn in founder_buttons:
		btn.hide()
		btn.tooltip_text=""
	var funds: String=t("Cash $%d · Upkeep $%d/day") % [sim.cash,sim.upkeep()]
	var cap: String=t("Capacity %d / Needed %d") % [roundi(sim.capacity()),roundi(sim.demand())]
	var today: String=t("Last day profit: $%d") % sim.daily_profit
	match f.stage:
		0:
			founder_body.text=t("Choose a company name and lease. No equipment or customers yet.")+"\n"+funds
			for i in range(2):
				var item: Dictionary=f.RENT[i]
				set_founder_button(i,t(str(item.name))+" · $%d\n$%d/day · %d×%d" % [item.deposit,item.daily,item.grid,item.grid],sim.cash>=int(item.deposit))
		1:
			founder_body.text=t("Prepare the order, then sign the contract.")
			founder_offer.text=t("Customer order")+" · "+t("Local web hosting")+"\n"+t("Daily income $%d · Upfront $%d") % [int(Simulation.CONTRACTS[0].income),1000]
			var checks: PackedStringArray=[]
			for key in ["server","database","network"]:
				checks.append(("✓ " if int(sim.equipment[key])>0 else "○ ")+t(str(Simulation.EQUIPMENT[key].name)))
			checks.append(("✓ " if f.first_ready(sim) else "○ ")+t("Ready to serve the customer"))
			founder_checklist.text="\n".join(checks)
			set_founder_button(0,t("Install starter kit")+" · $%d" % f.kit_cost(sim),sim.cash>=f.kit_cost(sim) and f.kit_cost(sim)>0)
			set_founder_button(1,t("Sign first customer"),f.first_ready(sim))
			set_founder_button(2,t("Build manually"))
		2:
			founder_body.text=t("Your first customer is live! Run a day to collect revenue.")+"\n"+cap+"\n"+funds
			founder_offer.text=t("Contract signed")+" · +$1000\n"+t("Daily income $%d") % sim.income()
			set_founder_button(0,t("Run first service day"))
		3:
			founder_body.text=t("A busy launch is coming! Upgrade or pay to reduce traffic. Keep 95% uptime for two days to earn $700.")
			founder_offer.text=t("Customer event")+" · "+t("Launch bonus $%d") % 700
			if f.launch_choice<0:
				set_founder_button(0,t("Handle the rush")+" · $0")
				founder_buttons[0].tooltip_text=t("More traffic, more risk. Add capacity first.")
				set_founder_button(1,t("Limit traffic")+" · $450",sim.cash>=450)
				founder_buttons[1].tooltip_text=t("Pay to reduce the traffic spike.")
			else:
				founder_body.text+="\n"+t("Launch days %d/2 · SLA days %d/2") % [f.launch_days,f.launch_good]
				set_founder_button(0,t("Run launch day"))
		4:
			founder_body.text=t("Hire an operator to reduce wear and unlock the next contract.")+"\n"+funds
			set_founder_button(0,t("Hire operator")+" · $600",sim.cash>=600 or not sim.staff.is_empty())
		5:
			founder_body.text=t("A shop wants to become your customer! Choose a price before day %d.") % f.bid_deadline
			founder_offer.text=t("Customer order")+" · "+t("Online retailer")+"\n"+t("Installation payment $%d") % 1500
			var q0: Dictionary=f.quote(sim,0)
			founder_checklist.text=("✓ " if sim.capacity()>=float(q0.peak)*0.90 else "○ ")+t("Enough capacity for the order")+"\n"+("✓ " if not sim.staff.is_empty() else "○ ")+t("Employee hired")
			for i in range(3):
				var q: Dictionary=f.quote(sim,i)
				var chance: String=t("Likely win" if q.wins else ("Risky offer" if q.eligible else "Upgrade first"))
				set_founder_button(i,t(["Budget","Standard","Premium"][i])+" · $%d/day\n" % int(q.fee)+chance,q.eligible)
				founder_buttons[i].tooltip_text=t("Bid %d/%d · Net $%d/day") % [int(q.score),int(q.threshold),int(q.net)]
			set_founder_button(3,t("Advance tender day"))
		6:
			founder_body.text=t("Earn a profit and keep 95% uptime for three days in a row.")+"\n"+today
			founder_offer.text=t("Daily income $%d") % sim.income()
			founder_checklist.text=t("Profitable days %d / 3") % f.profitable_days
			set_founder_button(0,t("Run service day"))
		7:
			founder_body.text=f.company+"\n"+t("Regional provider unlocked! $2200 growth grant.")+"\n"+t("Advanced customers, strategy and facility design are now available.")
			founder_offer.text=t("New chapter unlocked")+" · +$2200"
			set_founder_button(0,t("Explore customer market"))
			set_founder_button(1,t("Furnish your workplace"))

func has_continue_save(slot: int) -> bool:
	return SaveService.has_save(slot_path(false,slot)) or SaveService.has_save(slot_path(true,slot))

func continue_company() -> void:
	if session_started and chosen_slot==save_slot:
		close_title()
		return
	# Try the newest save first; load_from also validates and tries backup candidates.
	var manual: String=slot_path(false,chosen_slot)
	var automatic: String=slot_path(true,chosen_slot)
	var manual_time: int=FileAccess.get_modified_time(manual) if FileAccess.file_exists(manual) else 0
	var auto_time: int=FileAccess.get_modified_time(automatic) if FileAccess.file_exists(automatic) else 0
	var auto_first: bool=auto_time>manual_time or (manual_time==0 and SaveService.has_save(automatic))
	for auto in [auto_first,not auto_first]:
		if load_from(slot_path(auto,chosen_slot)):
			save_slot=chosen_slot
			write_settings()
			close_title()
			return
	if is_instance_valid(title_continue):
		title_continue.tooltip_text=t("No valid saved game.")

# Customer-first presentation only; all money and contract checks use the simulation.
func business_next_action() -> void:
	if not sim.startup.active():
		open_sidebar(pulse_target)
		if pulse_target=="Overview" and sim.company_growth.ready(sim):
			focus_sidebar.ensure_control_visible.call_deferred(business_rank_claim)
		if pulse_target=="Clients" and sim.customer_stories.pending() and story_card.is_visible_in_tree():
			focus_sidebar.ensure_control_visible.call_deferred(story_card)
		return
	open_sidebar("Overview")
	var f=sim.startup
	match f.stage:
		1:
			if f.first_ready(sim):
				founder_action(1)
			elif f.kit_cost(sim)>0 and sim.cash>=f.kit_cost(sim):
				founder_action(0)
		2,6:
			advance()
		3:
			if f.launch_choice>=0:
				advance()
		4:
			founder_action(0)

func refresh_business_hud() -> void:
	var founder: bool=sim.startup.enabled
	company_banner.text=sim.startup.company+"  ·  Lv.%d" % sim.company_growth.level if founder else t("Data center operations")
	company_banner.tooltip_text=company_banner.text
	pause_button.tooltip_text=t("Start / pause (Space)")
	next_day_button.tooltip_text=t("Next day (N)")
	pulse_action.tooltip_text=t("Recommended action (G)")
	shop_toggle.tooltip_text=t("Toggle equipment (B)")
	metric_titles["TRAFFIC"].text=t("CUSTOMERS" if founder else "TRAFFIC")
	metric_titles["AVAILABILITY"].text=t("SERVICE HEALTH" if founder else "AVAILABILITY")
	metric_titles["REPUTATION"].text=t("REPUTATION")
	if not founder:
		return
	stats["TRAFFIC"].text=str(sim.contracts.size()+sim.customer_market.leases.size())
	stats["TRAFFIC"].tooltip_text=t("Traffic %d / Capacity %d") % [roundi(sim.traffic),roundi(sim.capacity())]
	if sim.startup.active() and sim.startup.stage==1:
		if sim.startup.first_ready(sim):
			pulse_action.text=t("Sign first customer")
		elif sim.startup.kit_cost(sim)>0 and sim.cash>=sim.startup.kit_cost(sim):
			pulse_action.text=t("Install starter kit")
	if sim.startup.active() and sim.startup.stage==3 and sim.startup.launch_choice>=0:
		pulse_action.text=t("Run a day")

func show_celebration(message: String) -> void:
	if not is_instance_valid(celebration):
		return
	if celebration_tween!=null and celebration_tween.is_valid():
		celebration_tween.kill()
	celebration.text=message
	celebration.modulate=Color.WHITE
	celebration_plate.modulate=Color.WHITE
	celebration_plate.show()
	celebration.show()
	map_view.start_celebration()
	celebration_tween=create_tween()
	celebration_tween.tween_interval(2.0)
	celebration_tween.tween_property(celebration_plate,"modulate:a",0.0,0.5)
	celebration_tween.tween_callback(celebration.hide)
	celebration_tween.tween_callback(celebration_plate.hide)

func refresh_living_milestone() -> void:
	var identity: int=sim.get_instance_id()
	if identity!=celebration_model:
		celebration_model=identity
		founder_details.hide()
		celebration_stage=sim.startup.stage
		founder_details_open=false
		if celebration_tween!=null and celebration_tween.is_valid():
			celebration_tween.kill()
		celebration.hide()
		celebration_plate.hide()
		map_view.celebration_start=-10.0
		return
	var stage: int=sim.startup.stage
	if sim.startup.enabled and stage>celebration_stage:
		match stage:
			1: show_celebration(t("Your company is open!"))
			2: show_celebration(t("First customer!")+"  +$1000")
			3: show_celebration(t("First service day complete!"))
			4: show_celebration(t("Launch complete!")+"  +$700" if sim.startup.launch_good==2 else t("Launch missed SLA. No bonus; improve before the next tender."))
			5: show_celebration(t("Welcome to the team!"))
			6: show_celebration(t("New customer!")+"  +$1500")
			7: show_celebration(t("Regional provider unlocked!")+"  +$2200")
	celebration_stage=stage

func setup_customer_stories(parent: VBoxContainer) -> void:
	story_card=panel_box(parent)
	(story_card.get_parent() as PanelContainer).add_theme_stylebox_override("panel",premium_frame(Color("#3c5148"),Color("#d5b775"),false))
	story_card.add_child(label("Customer stories",19,GREEN))
	story_title=label("",19,Color("#fff0b8"))
	story_title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	story_card.add_child(story_title)
	story_body=label("",14,INK)
	story_body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	story_card.add_child(story_body)
	for i in range(2):
		var plan: int=i
		var btn:=action("",func():
			if sim.customer_stories.choose(sim,plan):
				audio.play_effect("click")
			refresh())
		btn.custom_minimum_size.y=54
		btn.add_theme_font_size_override("font_size",14)
		story_card.add_child(btn)
		story_choices.append(btn)
	story_skip=action("Decline request",func(): sim.customer_stories.decline(sim); refresh())
	story_card.add_child(story_skip)

func refresh_customer_stories() -> void:
	if not is_instance_valid(story_card):
		return
	var s=sim.customer_stories
	story_card.get_parent().visible=s.allowed(sim) and (s.pending() or s.active() or not s.last_result.is_empty())
	var item: Dictionary=s.current()
	for btn in story_choices:
		btn.visible=s.pending()
	story_skip.visible=s.pending()
	if item.is_empty():
		story_title.text=t(s.last_result)
		story_body.text=t("Event reward $%d") % s.last_reward+"\n"+t("Success %d · Failed %d") % [s.successes,s.failures]
		return
	story_title.text=t(str(item.title))
	story_body.text=t(str(item.brief))
	if s.pending():
		story_body.text+="\n"+t("Choose by day %d") % (s.offered_day+2)
		for i in range(2):
			var q: Dictionary=s.quote(i)
			var btn: Button=story_choices[i]
			btn.text=t("Paid support" if i==0 else "Host the full event")+" · $%d\n" % int(q.cost)+t("Reward $%d · Extra load %d") % [int(q.reward),int(q.load)]
			btn.disabled=sim.cash<int(q.cost)
			btn.tooltip_text=t("Required service health %.0f%% for two days") % float(q.sla)
			btn.modulate=Color.WHITE if sim.capacity()>=(sim.demand()+float(q.load))*1.15 else Color("#f2c78f")
	elif s.active():
		var q: Dictionary=s.quote(s.choice)
		story_body.text+="\n"+t("Days left %d · Reward $%d") % [s.remaining,int(q.reward)]+"\n"+t("Required service health %.0f%% for two days") % float(q.sla)

func refresh_company_growth() -> void:
	var growth=sim.company_growth
	var visible_rank: bool=growth.allowed(sim)
	business_rank_label.visible=visible_rank
	business_rank_meter.visible=visible_rank
	business_rank_claim.visible=visible_rank and growth.level<5
	if not visible_rank:
		return
	var goals: Array=growth.goals(sim)
	var done: int=0
	var lines: PackedStringArray=[]
	lines.append("Lv.%d · " % growth.level+t(growth.NAMES[growth.level-1]))
	if goals.is_empty():
		lines.append(t("All company ranks achieved!"))
	else:
		lines.append(t("Next rank")+": "+t(growth.NAMES[growth.level]))
		for goal in goals:
			var key: String=str(goal.key)
			var target: int=int(goal.target)
			var value: int=int(goal.value)
			var desc: String=""
			match key:
				"grid": desc=t("Expand to %d×%d") % [target,target]
				"wins": desc=t("Market contracts won")+" %d/%d" % [value,target]
				"staff": desc=t("Employees")+" %d/%d" % [value,target]
				"rep": desc=t("Reputation")+" %d/%d" % [value,target]
				"completed": desc=t("Completed contracts")+" %d/%d" % [value,target]
				"events": desc=t("Successful customer events")+" %d/%d" % [value,target]
				"gpu": desc=t("Connected GPU capacity")+" %d/%d" % [value,target]
			lines.append(("✓ " if goal.done else "○ ")+desc)
			if goal.done:
				done+=1
	lines.append(t("Your wins %d · Rival wins %d") % [sim.customer_market.won,sim.market_economy.rival_wins[0]+sim.market_economy.rival_wins[1]+sim.market_economy.rival_wins[2]])
	business_rank_label.text="\n".join(lines)
	business_rank_meter.max_value=maxi(1,goals.size())
	business_rank_meter.value=done if not goals.is_empty() else 1
	business_rank_claim.disabled=not growth.ready(sim)
	business_rank_claim.text=t("Claim promotion")+" · +$%d" % growth.reward()
