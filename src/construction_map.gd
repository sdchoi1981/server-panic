extends Control
const EQUIPMENT_LEVELS = preload("res://src/equipment_levels.gd")

signal changed
signal built
signal inspected(cell: Vector2i)
const WorldExperience = preload("res://src/world_experience.gd")
const OPERATIONS_ART = preload("res://assets/art/rc41_operations.svg")
const RC29_ATLAS = preload("res://assets/art/rc29_equipment.svg")
const INDUSTRIAL_ATLAS = preload("res://assets/art/rc45_grounded_equipment.svg")
const RC29_KEYS = ["server","database","cache","network","firewall","ddos","backup","security","router","switch","balancer","ups","generator","cooler","ids","ips","siem","gpu","liquid","storage"]
const Rc11Art = preload("res://src/rc11_art.gd")
const Rc12Art = preload("res://src/rc12_art.gd")
const Rc13Art = preload("res://src/rc13_art.gd")
const ENTERPRISE_ART = preload("res://assets/art/rc16_equipment.svg")
const SUPPRESSION_ART = preload("res://assets/art/rc17_suppression.svg")
const ENTERPRISE_KEYS = ["gpu","liquid","storage"]
var zoom_goal: float = -1.0
var zoom_anchor := Vector2.ZERO
const GLOW = preload("res://assets/art/premium_glow.svg")
var cinematic := false
const STAGE_ART = preload("res://assets/art/diorama_stage.svg")
const BACK_WORKER_ART = preload("res://assets/art/rc10_workers_back.svg")
const DETAIL_ART = preload("res://assets/art/diorama_details.svg")
var staff_facing: Dictionary = {}
const StaffNavigation = preload("res://src/staff_navigation.gd")
var navigation := StaffNavigation.new()
var exterior := false
var lighting_mode: int = 0
var previous_incident: String = ""
var previous_model: int = 0
var recovery_until: float = 0.0
var model
var phase: float = 0.0
var locale: String = "en"
const L10N = preload("res://src/localization.gd")
var zoom: float = 1.0
var pan := Vector2.ZERO
var selected: String = ""
var design_overlay: int=0
var row_role: String=""
var row_length: int=2
var row_face: int=0
var design_frame: Dictionary={}

var moving := false
var rotating := false
const INTERIOR_ART = preload("res://assets/art/rc10_furniture.svg")
var wiring := false
var isolating := false
var heat_view := false
var zone_mode: String = ""
var room_mode: String = ""
var walls_visible := true
var overhead_visible := false
const ZONE_COLORS = {"SOC":Color("#b8bce8"),"Office":Color("#b8dce9"),"Break":Color("#f4d6a6")}
var source := Vector2i(-1, -1)
var hover := Vector2i(-1, -1)
var message: String = "Select equipment, then click an empty tile."
const STUDIO_ART = preload("res://assets/art/rc10_equipment.svg")
const PROP_ART = preload("res://assets/art/pixel_props.svg")
const WALL_ART = preload("res://assets/art/premium_architecture.svg")
const TILE_ART = preload("res://assets/art/premium_tiles.svg")
const WORKER_ART = preload("res://assets/art/rc10_workers.svg")
const STUDIO_KEYS = ["server","database","cache","network","firewall","ddos","backup","security","router","switch","balancer","ups","generator","cooler","ids","ips","siem"]
const ART = preload("res://assets/art/equipment.svg")
const CYBER_ART = preload("res://assets/art/cyber.svg")
const CYBER_KEYS = ["ids","ips","siem"]
const EXTRA_ART = preload("res://assets/art/infrastructure.svg")
const EXTRA_KEYS = ["router","switch","balancer","ups","generator","cooler"]
const ART_KEYS = ["server", "database", "cache", "network", "firewall", "ddos", "backup", "security"]
var floating_effects: Array = []
var construction_pulses: Array = []
var living_model: int=0
var visitor_since: float=0.0
var visitor_stage: int=-1
var delivery_pulses: Array=[]
var celebration_start: float=-10.0
var furnishing_choice: int=-1
var visitor_cache: Dictionary={}
const COLORS = {"server": Color("#4ca7d8"), "database": Color("#a48ee3"), "network": Color("#4ad9bc"), "cache": Color("#e9bd73"), "firewall": Color("#ff8b79"), "ddos": Color("#ee687c"), "backup": Color("#8bb5d1"), "security": Color("#85cf93")}
const ICONS = {
	"server": preload("res://assets/lucide/server.svg"),
	"database": preload("res://assets/lucide/database.svg"),
	"network": preload("res://assets/lucide/network.svg"),
	"cache": preload("res://assets/lucide/database.svg"),
	"firewall": preload("res://assets/lucide/shield.svg"),
	"ddos": preload("res://assets/lucide/shield.svg"),
	"backup": preload("res://assets/lucide/hard-drive.svg"),
	"security": preload("res://assets/lucide/users.svg")
}

func _ready() -> void:
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_STOP

var _redraw_elapsed: float = 0.0
var graphics_quality: int = 1
var redraw_count: int = 0
var shadow_unit: PackedVector2Array = PackedVector2Array()
var visual_active: Dictionary = {}
var _drawing_projection: bool=false
var _frame_tile: Vector2=Vector2.ZERO
var _frame_origin: Vector2=Vector2.ZERO
var visual_power: float = 1.0
var visual_thermal: float = 1.0
var visual_utilization: float = 0.0
var visual_states: Dictionary={}
var visual_power_load: float=0.0
var _staff_depth: Dictionary={}
var _tray_signature: int=-1
var _tray_segments: Dictionary={}
var _tray_anchors: Dictionary={}
var visual_draw_usec: int=0

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	phase += delta
	_redraw_elapsed += delta
	if zoom_goal>0.0 and model!=null:
		var next_zoom := lerpf(zoom,zoom_goal,1.0-exp(-delta*15.0))
		if absf(next_zoom-zoom_goal)<0.004:
			next_zoom = zoom_goal
			zoom_goal = -1.0
		zoom_at(next_zoom/zoom,zoom_anchor)
	if model!=null:
		navigation.advance(model,delta)
		var identity: int = model.get_instance_id()
		if living_model!=identity:
			living_model=identity
			delivery_pulses.clear()
			visitor_stage=-1
		if visitor_stage!=model.startup.stage:
			visitor_stage=model.startup.stage
			visitor_since=phase
		if identity!=previous_model:
			previous_model = identity
			staff_facing.clear()
			previous_incident = model.incident
			recovery_until = 0.0
		elif model.incident!=previous_incident:
			if model.incident=="None":
				recovery_until = phase+3.0
			previous_incident = model.incident
	for i in range(delivery_pulses.size()-1,-1,-1):
		if phase-float(delivery_pulses[i].start)>1.4:
			delivery_pulses.remove_at(i)
	for i in range(construction_pulses.size()-1,-1,-1):
		if phase-float(construction_pulses[i].start)>0.85:
			construction_pulses.remove_at(i)
	for i in range(floating_effects.size()-1, -1, -1):
		if phase - float(floating_effects[i].start) > 1.6:
			floating_effects.remove_at(i)
	if _redraw_elapsed>=1.0/float(redraw_rate(graphics_quality)) or zoom_goal>0.0:
		_redraw_elapsed = 0.0
		queue_redraw()

static var _equipment_cache: Dictionary = {}

static func equipment_art(key: String) -> AtlasTexture:
	if not _equipment_cache.has(key):
		_equipment_cache[key] = _make_equipment_art(key)
	return _equipment_cache[key]

static func _make_equipment_art(key: String) -> AtlasTexture:
	if key in RC29_KEYS:
		var index: int=RC29_KEYS.find(key)
		var sprite:=AtlasTexture.new()
		sprite.atlas=INDUSTRIAL_ATLAS
		sprite.region=Rect2((index%5)*256,floori(index/5.0)*256,256,256)
		sprite.filter_clip=true
		return sprite
	if key=="suppression":
		var suppression := AtlasTexture.new()
		suppression.atlas = SUPPRESSION_ART
		suppression.region = Rect2(0,0,128,128)
		return suppression
	if key in ENTERPRISE_KEYS:
		var tex := AtlasTexture.new()
		tex.atlas = ENTERPRISE_ART
		tex.region = Rect2(ENTERPRISE_KEYS.find(key)*128,0,128,128)
		tex.filter_clip = true
		return tex
	if Rc11Art.EQUIPMENT.has(key) and Rc11Art.texture()!=null:
		return Rc11Art.sprite(int(Rc11Art.EQUIPMENT[key]))
	var premium := Rc12Art.equipment(key)
	return premium if premium!=null else legacy_equipment_art(key)

static func legacy_equipment_art(key: String) -> AtlasTexture:
	var idx: int = maxi(0,STUDIO_KEYS.find(key))
	var texture := AtlasTexture.new()
	texture.atlas = STUDIO_ART
	texture.region = Rect2((idx % 5)*256,floori(idx/5.0)*256,256,256)
	texture.filter_clip = true
	return texture

func show_effect(cell: Vector2i, caption: String, color: Color) -> void:
	floating_effects.append({"cell": cell, "caption": caption, "color": color, "start": phase})

func show_profit(amount: int) -> void:
	if amount > 0:
		show_effect(Vector2i(model.grid_size-1, model.grid_size-1), "+$%d" % amount, Color("#12875b"))

func reset_camera() -> void:
	zoom_goal = -1.0
	zoom = 1.0
	pan = Vector2.ZERO
	queue_redraw()

func select_build(key: String) -> void:
	furnishing_choice=-1
	row_role=""
	design_overlay=0 if design_overlay==4 else design_overlay
	exterior = false
	rotating = false
	room_mode = ""
	zone_mode = ""
	selected = key
	wiring = false
	isolating = false
	moving = false
	source = Vector2i(-1, -1)
	message = "Place " + str(model.EQUIPMENT[key].name) + " on a free tile."
	changed.emit()

func select_move() -> void:
	furnishing_choice=-1
	row_role=""
	design_overlay=0 if design_overlay==4 else design_overlay
	exterior = false
	rotating = false
	room_mode = ""
	zone_mode = ""
	selected = ""
	wiring = false
	isolating = false
	moving = true
	source = Vector2i(-1, -1)
	message = "Click equipment, then an empty tile to relocate it."
	changed.emit()

func select_wire() -> void:
	furnishing_choice=-1
	row_role=""
	design_overlay=0 if design_overlay==4 else design_overlay
	exterior = false
	rotating = false
	room_mode = ""
	zone_mode = ""
	selected = ""
	moving = false
	wiring = true
	isolating = false
	source = Vector2i(-1,-1)
	message = "Cable mode: click two network devices. Click an existing pair to remove."
	changed.emit()

func select_isolate() -> void:
	exterior = false
	cancel_selection()
	isolating = true
	message = "Isolation mode: click a network device to quarantine or reconnect."
	changed.emit()

func select_zone(zone: String) -> void:
	exterior = false
	cancel_selection()
	zone_mode = zone
	message = "Click a tile to designate a room zone."
	changed.emit()

func select_room(kind: String) -> void:
	exterior = false
	cancel_selection()
	room_mode = kind
	message = "Select two opposite corners of an empty room." if kind!="Demolish" else "Click a room to remove its walls and furniture."
	changed.emit()

func select_rotate() -> void:
	exterior = false
	cancel_selection()
	rotating = true
	message = "Select equipment to turn its front face."
	changed.emit()

func cancel_selection() -> void:
	furnishing_choice=-1
	row_role=""
	design_overlay=0 if design_overlay==4 else design_overlay
	rotating = false
	room_mode = ""
	zone_mode = ""
	selected = ""
	wiring = false
	isolating = false
	moving = false
	source = Vector2i(-1, -1)
	message = "Select equipment, then click an empty tile."
	changed.emit()

func tile_size() -> Vector2:
	var n: float = float(model.grid_size)
	var usable_width := size.x*(0.72 if cinematic else 1.0)
	var fit := minf((usable_width - 24.0) / (2.0 * n + (2.2 if exterior else 0.9)), (size.y - 24.0) / (n + (3.7 if exterior else 2.45))) * zoom
	var half_width := maxf(12.0,floorf(fit/2.0)*2.0)
	return Vector2(half_width,half_width*0.5)

func origin() -> Vector2:
	var tile := tile_size()
	return (Vector2(size.x * (0.665 if cinematic else 0.5), (size.y - float(model.grid_size) * tile.y * 2.0) * 0.5 + tile.x * 0.39) + pan).round()

func project_cell(x: float, y: float) -> Vector2:
	if _drawing_projection:
		return _frame_origin+Vector2((x-y)*_frame_tile.x,(x+y)*_frame_tile.y)
	var tile := tile_size()
	return origin() + Vector2((x - y) * tile.x, (x + y) * tile.y)

func cell_at(point: Vector2) -> Vector2i:
	var d := point - origin()
	var tile := tile_size()
	return Vector2i(floori((d.x / tile.x + d.y / tile.y) * 0.5), floori((d.y / tile.y - d.x / tile.x) * 0.5))

func _gui_input(event: InputEvent) -> void:
	if model == null:
		return
	if event is InputEventMouseMotion:
		hover = cell_at(event.position)
		if event.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
			zoom_goal = -1.0
			pan += event.relative
			hover = cell_at(event.position)
		queue_redraw()
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			queue_zoom(1.12 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0/1.12,event.position)
			accept_event()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			cancel_selection()
			accept_event()
		elif event.button_index == MOUSE_BUTTON_LEFT:
			zoom_goal = -1.0
			if exterior or design_overlay==4:
				accept_event()
				return
			var cell := cell_at(event.position)
			if model.valid_cell(cell):
				var occupied: bool = model.layout.has(model.cell_id(cell))
				if furnishing_choice>=0:
					if model.buy_furniture(cell,furnishing_choice):
						message="Furniture installed!"
						show_effect(cell,L10N.phrase("Furniture installed!",locale),Color("#6ee5ae"))
						built.emit()
					else:
						message="Choose a compatible furnished slot and check your funds."
				elif not row_role.is_empty():
					var plan: Dictionary=model.design.plan(model,cell,row_length,row_face,row_role)
					if plan.ok and model.design.build_row(model,cell,row_length,row_face,row_role):
						for rack_cell in plan.cells:
							construction_pulses.append({"cell":rack_cell,"start":phase})
						message="Rack row installed. Connect it to the backbone."
						built.emit()
					else:
						message=str(plan.reason)
				elif rotating:
					message = "Equipment rotated." if model.rotate_at(cell) else "Select a rotatable device."
				elif not room_mode.is_empty():
					if room_mode=="Demolish":
						message = "Room demolished." if model.demolish_room(cell) else "Select an existing room."
					elif not model.valid_cell(source):
						source = cell
						message = "Choose the opposite corner."
					else:
						if model.construct_room(source,cell,room_mode):
							message = "Room constructed."
							built.emit()
						else:
							message = "Room needs empty space, 2x2 minimum and sufficient funds."
						source = Vector2i(-1,-1)
				elif not zone_mode.is_empty():
					if model.set_zone(cell,zone_mode):
						message = "Zone designated. Three empty tiles give a staff bonus."
				elif isolating:
					message = "Isolation updated." if model.toggle_isolation(cell) else "Cannot reconnect an infected device. Recover it in SOC first."
				elif wiring:
					if model.is_network_device(model.cell_id(cell)):
						if not model.valid_cell(source):
							source = cell
							message = "Choose the second device."
						elif source != cell:
							if model.toggle_link(source,cell):
								message = "Cable updated. Select another pair."
							source = Vector2i(-1,-1)
					else:
						message = "Select a network device, not an empty tile or utility."
				elif moving:
					if occupied:
						source = cell
						message = "Choose the destination tile."
					elif model.valid_cell(source) and model.move_at(source, cell):
						source = Vector2i(-1, -1)
						message = "Equipment relocated. Select another rack."
				elif not selected.is_empty():
					if model.buy_at(selected, cell):
						message = "Installed! Place another or right-click to cancel."
						show_effect(cell, "+ "+str(model.EQUIPMENT[selected].name), Color("#62e6a4"))
						construction_pulses.append({"cell":cell,"start":phase})
						delivery_pulses.append({"cell":cell,"start":phase})
						built.emit()
					else:
						message = "Cannot build: occupied, insufficient funds, or equipment limit."
				elif occupied:
					var key: String = str(model.layout[model.cell_id(cell)])
					message = "%s  |  upkeep $%d/day" % [model.EQUIPMENT[key].name, model.EQUIPMENT[key].upkeep]
					inspected.emit(cell)
				changed.emit()
			accept_event()

func poly(points: Array, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array(points), color)

func tile_points(x: int, y: int) -> PackedVector2Array:
	return PackedVector2Array([project_cell(x,y), project_cell(x+1,y), project_cell(x+1,y+1), project_cell(x,y+1)])

func _draw() -> void:
	if model==null:
		draw_stage()
		return
	var start_usec: int=Time.get_ticks_usec()
	_frame_tile=tile_size()
	_frame_origin=origin()
	_drawing_projection=true
	_draw_scene()
	_drawing_projection=false
	visual_draw_usec=Time.get_ticks_usec()-start_usec

func _draw_scene() -> void:
	redraw_count+=1
	draw_stage()
	if model == null:
		return
	var n: int = model.grid_size
	var tile := tile_size()
	var font := get_theme_default_font()
	design_frame=model.design.metrics(model) if model.design.enabled else {}
	if design_overlay==4 and model.design.enabled:
		draw_topology(font)
		return
	visual_active = model.active_network()
	visual_power = model.power_factor()
	visual_thermal = model.thermal_factor()
	visual_utilization = model.traffic/maxf(1.0,model.capacity())
	visual_power_load=model.power_draw()/maxf(1.0,model.power_supply())
	visual_states.clear()
	for id in model.layout:
		var connected: bool=not model.is_network_device(id) or visual_active.has(id)
		connected=connected and not (id in model.infected or id in model.isolated)
		visual_states[id]=WorldExperience.equipment_state(str(model.layout[id]),connected,visual_power,visual_thermal,visual_utilization,model.incident)
	_staff_depth.clear()
	for agent in navigation.agents:
		var pos: Vector2=navigation.position(agent)
		var depth: int=floori(pos.x+pos.y+0.5)
		if not _staff_depth.has(depth):
			_staff_depth[depth]=[]
		_staff_depth[depth].append([agent,pos])
	draw_world_district(n,tile)
	if model.startup.enabled or cinematic:
		draw_living_grounds(n,tile)
	draw_plinth(n,tile)
	if exterior:
		draw_premium_grounds(n,tile)
		draw_exterior(n,tile)
		draw_platform_details(n,tile)
		draw_lighting(n,tile)
		if not cinematic:
			draw_scene_caption(font,n)
		draw_incident_banner(font)
		return
	draw_room(n, tile)
	var frame_heat: float = clampf((model.temperature()-24.0)/16.0,0.0,1.0) if heat_view else 0.0
	var local_heat: Dictionary = model.strategy.metrics(model).cells if heat_view and model.strategy.enabled else {}
	for i in range(n):
		for j in range(n):
			var points := tile_points(i,j)
			var zone: String = model.zone_at(Vector2i(i,j))
			var index := Rc13Art.floor_index(zone)
			var tile_tint := Color("#f2f4f3") if (i+j)%2==0 else Color("#e6ebea")
			var dest := Rect2(points[3],Vector2(tile.x*2.0,tile.y*2.0))
			dest.position.y = points[0].y
			draw_texture_rect_region(Rc13Art.FLOORS,dest,Rc13Art.floor_region(index),tile_tint)
			draw_floor_detail(Vector2i(i,j),tile,zone)
			if tile.x>=26.0 and zone=="Server" and not model.layout.has(model.cell_id(Vector2i(i,j))) and (i+j)%4==0:
				draw_service_grate(Vector2i(i,j),tile)
			if not heat_view and is_night() and (graphics_quality>0 or zone!="Server"):
				draw_floor_light(Vector2i(i,j),tile,zone)
			if model.design.enabled and design_overlay in [1,2,3,5]:
				draw_design_cell(Vector2i(i,j),points,font)
			elif zone=="Server" and graphics_quality>0 and not model.design.enabled:
				draw_aisle_markings(Vector2i(i,j),tile,font)
			if zone=="Server" and model.layout.has(model.cell_id(Vector2i(i,j))):
				var border := points[3].lerp(points[0],0.10)
				draw_line(border,points[0].lerp(points[1],0.90),Color("#cad4cb65"),1.0,false)
			if heat_view:
				var heat: float = frame_heat
				var id: String = model.cell_id(Vector2i(i,j))
				if local_heat.has(id) or design_frame.get("cells",{}).has(id):
					var factor: float=float(local_heat.get(id,1.0))*float(design_frame.get("cells",{}).get(id,{}).get("heat",1.0))
					heat=maxf(heat,clampf((factor-0.85)/0.60,0.0,1.0))
					draw_colored_polygon(points,Color(0.98,0.36,0.20,0.25+heat*0.60) if factor>1.10 else (Color("#62d5c278") if factor<0.95 else Color("#e4bc6270")))
				else:
					draw_colored_polygon(points,Color(0.98,0.36,0.20,heat*0.55) if heat>0.0 else Color("#64dcce35"))
			if model.layout.has(model.cell_id(Vector2i(i,j))):
				var key: String=str(model.layout[model.cell_id(Vector2i(i,j))])
				if key in RC29_KEYS:
					draw_installation_base(Vector2i(i,j),tile,key,model.rotation_at(Vector2i(i,j)))
			elif model.design.enabled and not heat_view and design_overlay in [0,1] and int(design_frame.aisles.get(model.cell_id(Vector2i(i,j)),0)) in [1,2]:
				draw_industrial_aisle(Vector2i(i,j),tile,int(design_frame.aisles[model.cell_id(Vector2i(i,j))]))
			var cell := Vector2i(i,j)
			if cell == hover or cell == source:
				var available: bool = not model.layout.has(model.cell_id(cell))
				var tint := Color("#52e5af55") if available or moving or wiring or isolating or rotating or not zone_mode.is_empty() else Color("#ff687c55")
				draw_colored_polygon(points, tint)
				var outline := points.duplicate()
				outline.append(points[0])
				draw_polyline(outline, Color("#73d8c3"), 2.0, true)
	if not row_role.is_empty() and model.valid_cell(hover):
		var plan: Dictionary=model.design.plan(model,hover,row_length,row_face,row_role)
		for cell in plan.cells:
			if model.valid_cell(cell):
				draw_colored_polygon(tile_points(cell.x,cell.y),Color("#63d5b588") if plan.ok else Color("#f48a7977"))
			for delta in [model.design.DIRS[row_face],-model.design.DIRS[row_face]]:
				var aisle: Vector2i=cell+delta
				if model.valid_cell(aisle):
					draw_colored_polygon(tile_points(aisle.x,aisle.y),Color("#75b8d155"))
		var caption: String="%s · $%d" % [row_role,int(plan.cost)]
		var pos:=project_cell(hover.x+0.5,hover.y+0.5)
		draw_string_outline(font,pos,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,14,4,Color("#18252d"))
		draw_string(font,pos,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color.WHITE)
	if not room_mode.is_empty() and room_mode!="Demolish" and model.valid_cell(source) and model.valid_cell(hover):
		var rect: Rect2i = model.normalized_room(source,hover)
		var good: bool = model.room_valid(rect,room_mode) and model.cash>=model.room_cost(rect)
		var tint := Color("#6cdbad66") if good else Color("#e7777766")
		for x in range(rect.position.x,rect.end.x):
			for y in range(rect.position.y,rect.end.y):
				draw_colored_polygon(tile_points(x,y),tint)
		var caption := "$%d" % model.room_cost(rect)
		draw_string_outline(font,project_cell(hover.x+0.5,hover.y+0.5),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,16,4,Color("#243b50"))
		draw_string(font,project_cell(hover.x+0.5,hover.y+0.5),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color.WHITE)
	for pulse in construction_pulses:
		var age: float = clampf((phase-float(pulse.start))/0.85,0.0,1.0)
		var c: Vector2i = pulse.cell
		var point: Vector2 = project_cell(c.x+0.5,c.y+0.5)
		var radius: float = tile.x*(0.25+age*0.8)
		draw_arc(point,radius,0,TAU,32,Color(0.37,0.96,0.73,1.0-age),2.5,true)
	var active: Dictionary = visual_active
	var power_available: bool = visual_power>0.0
	for edge in model.links:
		if model.design.enabled and not wiring and design_overlay!=3:
			continue
		if tray_view_active() and not wiring and design_overlay!=3:
			continue
		var from_cell: Vector2i = model.parse_cell(edge[0])
		var to_cell: Vector2i = model.parse_cell(edge[1])
		var start := project_cell(from_cell.x+0.5,from_cell.y+0.5)
		var finish := project_cell(to_cell.x+0.5,to_cell.y+0.5)
		var mid := project_cell(to_cell.x+0.5,from_cell.y+0.5)
		var live: bool = active.has(edge[0]) and active.has(edge[1]) and power_available
		var cable_color := Color("#4ab8e4") if live else Color("#657789")
		draw_cable_segment(start,mid,tile,cable_color)
		draw_cable_segment(mid,finish,tile,cable_color)
		if live and graphics_quality>0:
			var t := fposmod(phase*lerpf(0.35,2.0,clampf(visual_utilization,0.0,1.0))+float(from_cell.x)*0.1,1.0)
			var packet := start.lerp(mid,t*2.0) if t<0.5 else mid.lerp(finish,(t-0.5)*2.0)
			draw_rect(Rect2(packet.round()-Vector2(2,2),Vector2(4,4)),Color("#ef687e") if model.incident=="DDoS" else Color("#78f5c3"))
	if wiring and model.valid_cell(source) and model.valid_cell(hover):
		var start := project_cell(source.x+0.5,source.y+0.5)
		var finish := project_cell(hover.x+0.5,hover.y+0.5)
		draw_dashed_line(start,finish,Color("#eb9a31"),3.0,6.0,true)
	for depth in range(n*2-1):
		for x in range(n):
			var y: int = depth-x
			if y < 0 or y >= n:
				continue
			var id: String = model.cell_id(Vector2i(x,y))
			if walls_visible:
				draw_room_edges(Vector2i(x,y),tile,false)
			if walls_visible and model.zone_at(Vector2i(x,y))=="SOC":
				draw_soc_wall_segment(Vector2i(x,y),tile)
			if model.layout.has(id):
				var rack_point := project_cell(x+0.5,y+0.5)
				var rack_key: String = str(model.layout[id])
				draw_rack(rack_point,rack_key,tile,x+y,model.rotation_at(Vector2i(x,y)),model.equipment_level(id))
				draw_operating_device(rack_point,tile,rack_key,id,model.rotation_at(Vector2i(x,y)))
				var tier: int=model.equipment_level(id)
				if tier>1 and tile.x>=30.0:
					var badge_pos: Vector2=rack_point+Vector2(-tile.x*0.38,-tile.x*0.90)
					var badge_color: Color=Color(EQUIPMENT_LEVELS.COLORS[tier-1])
					draw_rect(Rect2(badge_pos-Vector2(10,10),Vector2(24,13)),Color("#182832"))
					draw_rect(Rect2(badge_pos-Vector2(10,10),Vector2(24,13)),badge_color,false,1.0)
					draw_string(font,badge_pos-Vector2(7,0),"L%d" % tier,HORIZONTAL_ALIGNMENT_LEFT,-1,10,badge_color)
				if str(model.layout[id]) in ["server","database","backup"]:
					draw_rack_number(Vector2i(x,y),tile,font,model.rotation_at(Vector2i(x,y)))
				if id in model.infected or id in model.isolated:
					var marker := project_cell(x+0.5,y+0.5)-Vector2(0,tile.x*1.25)
					var marker_color := Color("#b26ac9") if id in model.infected else Color("#edaa4b")
					draw_circle(marker,10.0,Color.WHITE)
					draw_circle(marker,8.0,marker_color)
					draw_string(font,marker+Vector2(-4,4),"!" if id in model.infected else "Q",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color.WHITE)
				elif model.is_network_device(id) and not active.has(id):
					var p := project_cell(x+0.5,y+0.5)
					draw_circle(p+Vector2(tile.x*0.52,-tile.y*0.45),5.5,Color("#f7bd54"))
					draw_circle(p+Vector2(tile.x*0.52,-tile.y*0.45),2.5,Color("#875724"))
			elif model.zone_at(Vector2i(x,y)) != "Server":
				draw_zone_detail(project_cell(x+0.5,y+0.5),tile,model.furniture_at(Vector2i(x,y)),x+y)
			if walls_visible:
				draw_room_edges(Vector2i(x,y),tile,true)
		for entry in _staff_depth.get(depth,[]):
			var agent: Dictionary=entry[0]
			var pos: Vector2=entry[1]
			var motion: Vector2 = Vector2(agent.next-agent.cell)
			if bool(agent.working):
				motion = work_direction(Vector2i(agent.cell),int(agent.index))
			draw_staff(project_cell(pos.x+0.5,pos.y+0.5),tile,int(agent.index),bool(agent.working),agent.cell!=agent.next,motion)

	if model.startup.active() and model.startup.stage in [1,3,5] and not cinematic:
		draw_customer_visitor(n,tile,font)
	for delivery in delivery_pulses:
		draw_delivery(delivery,tile,font)
	if tray_view_active():
		draw_overhead_network(tile,active)
	if furnishing_choice>=0 and model.valid_cell(hover):
		var allowed: bool=model.furniture_allowed(hover,furnishing_choice) and model.cash>=int(model.FURNITURE[furnishing_choice].price) and model.furniture_at(hover)!=furnishing_choice
		draw_colored_polygon(tile_points(hover.x,hover.y),Color("#70e3a96b") if allowed else Color("#f47d766b"))
	if model.valid_cell(hover) and not selected.is_empty() and not model.layout.has(model.cell_id(hover)):
		var p := project_cell(hover.x+0.5,hover.y+0.5)
		var illustrated: bool = selected in RC29_KEYS or (Rc11Art.EQUIPMENT.has(selected) and Rc11Art.texture()!=null) or selected in Rc12Art.EQUIPMENT or selected in ENTERPRISE_KEYS
		var ghost_size := industrial_side(selected,tile) if selected in RC29_KEYS else tile.x*(1.80 if illustrated else 2.05)
		var ghost := equipment_art(selected)
		var allowed: bool = model.can_buy(selected) and model.equipment_allowed(hover)
		var preview_color := Color("#75e8c6") if allowed else Color("#ff8c83")
		draw_texture_rect(ghost,industrial_target(p,selected,tile) if selected in RC29_KEYS else Rect2(p-Vector2(ghost_size*0.5,ghost_size*(0.95 if illustrated else 0.91)),Vector2.ONE*ghost_size),false,Color(1.0,1.0,1.0,0.58) if allowed else Color(1.0,0.48,0.48,0.50))
		var price_text := "$%d" % int(model.EQUIPMENT[selected].cost)
		var w := font.get_string_size(price_text,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
		var tag := p+Vector2(-w*0.5,-ghost_size)
		draw_rect(Rect2(tag-Vector2(6,17),Vector2(w+12,23)),Color("#112431ed"))
		draw_string(font,tag,price_text,HORIZONTAL_ALIGNMENT_LEFT,-1,14,preview_color)
	for effect in floating_effects:
		var age: float = phase - float(effect.start)
		var cell: Vector2i = effect.cell
		var pos := project_cell(cell.x+0.5,cell.y+0.5) - Vector2(0, tile.x*0.65 + age*25.0)
		var color: Color = effect.color
		color.a = clampf((1.6-age)*2.0,0.0,1.0)
		var caption: String = effect.caption
		var width := font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
		draw_string_outline(font,pos-Vector2(width/2.0,0),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,18,5,Color(1,1,1,color.a))
		draw_string(font,pos-Vector2(width/2.0,0),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,18,color)
	draw_platform_details(n,tile)
	draw_lighting(n,tile)
	if not cinematic:
		draw_scene_caption(font,n)
	draw_incident_banner(font)
	draw_celebration_particles()

func draw_rack(p: Vector2, key: String, tile: Vector2, index: int, orientation: int = 0, tier: int=1) -> void:
	var new_art: bool = key in RC29_KEYS or (Rc11Art.EQUIPMENT.has(key) and Rc11Art.texture()!=null) or key in Rc12Art.EQUIPMENT or key in ENTERPRISE_KEYS
	var side := industrial_side(key,tile) if key in RC29_KEYS else tile.x*(1.80 if new_art else 2.05)
	var target := industrial_target(p,key,tile) if key in RC29_KEYS else Rect2((p-Vector2(side*0.5,side*(0.95 if new_art else 0.91))).round(),Vector2.ONE*side)
	if not key in RC29_KEYS:
		draw_soft_shadow(p,tile.x*0.70,tile.y*0.48)
	var sprite := equipment_art(key)
	var tint: Color=tier_tint(tier)
	if orientation==1:
		draw_set_transform(p,0.0,Vector2(-1,1))
		draw_texture_rect(sprite,Rect2(target.position-p,target.size),false,tint)
		draw_set_transform(Vector2.ZERO)
	else:
		draw_texture_rect(sprite,target,false,tint)
	if tier>1:
		var trim: Color=Color(EQUIPMENT_LEVELS.COLORS[tier-1])
		var xoff: float=side*(0.16 if orientation==1 else -0.16)
		for segment in range(tier-1):
			var spot:=p+Vector2(xoff,-side*(0.20+float(segment)*0.075))
			draw_rect(Rect2(spot,Vector2(maxf(2.0,side*0.06),maxf(1.0,side*0.025))),trim)

	if not new_art and key in ["server","database","backup","firewall","ddos","ips"]:
		var trim_a := target.position+Vector2(side*0.23,side*0.27)
		var trim_b := target.position+Vector2(side*0.23,side*0.74)
		if orientation==1:
			trim_a.x = 2.0*p.x-trim_a.x
			trim_b.x = 2.0*p.x-trim_b.x
		draw_line(trim_a.round(),trim_b.round(),Color("#c7dddba0"),1.0,false)
		var glow := Color("#65f5c4") if model.uptime>=85.0 else Color("#ff7c8b")
		for slot in range(3):
			var led := target.position + Vector2(side*(0.40 if key=="server" else 0.32),side*(0.49+slot*0.09))
			if orientation==1:
				led.x = 2.0*p.x-led.x
			var alpha := 0.18+0.13*sin(phase*3.0+index+slot)
			draw_rect(Rect2(led.round(),Vector2.ONE*maxf(2.0,roundf(side*0.045))),Color(glow.r,glow.g,glow.b,alpha))
	if not new_art and key == "server" and fposmod(phase+index*0.17,1.0)<0.65:
		var led := target.position+Vector2(side*35.0/128.0,side*52.0/128.0)
		if orientation==1:
			led.x = 2.0*p.x-led.x
		draw_rect(Rect2(led.round(),Vector2.ONE*maxf(1.0,roundf(side*0.025))),Color("#ff7581") if model.uptime<85.0 else Color("#b9ffe5"))
	if not new_art and (key=="generator" or key=="ups"):
		draw_detail_art(p+Vector2(tile.x*0.29,tile.y*0.25),tile.x*0.44,5)
	elif not new_art and key=="cooler":
		draw_detail_art(p+Vector2(-tile.x*0.28,tile.y*0.18),tile.x*0.38,2)

	var alert: bool = (model.incident == "DDoS" and key == "network") or (model.incident in ["Ransomware","Data breach"] and key == "database") or (model.uptime < 85.0 and key == "server")
	if (visual_power<0.99 or visual_thermal<0.99) and key in ["server","database"]:
		alert = true
	if alert:
		var pulse := fposmod(phase*0.65+index*0.13,1.0)
		var radius := tile.x*(0.32+pulse*0.28)
		draw_arc(p,radius,0,TAU,24,Color(1.0,0.40,0.30,(1.0-pulse)*0.33),1.5,true)
		# Compact amber status beacon instead of an oversized warning sticker.
		var beacon:=p-Vector2(0,side*0.82)
		draw_circle(beacon,4.0,Color("#1c2a32"))
		draw_circle(beacon,2.5,Color("#f9ad70"))

func draw_room(n: int,tile: Vector2) -> void:
	var a := project_cell(0,0)
	var b := project_cell(n,0)
	var c := project_cell(n,n)
	var d := project_cell(0,n)
	var thickness := Vector2(0,tile.y*0.70)
	poly([d,c,c+thickness,d+thickness],Color("#435a72"))
	poly([c,b,b+thickness,c+thickness],Color("#273e55"))
	draw_line(d+thickness,c+thickness,Color("#17273d"),3.0,false)
	draw_line(c+thickness,b+thickness,Color("#17273d"),3.0,false)
	for i in range(n):
		draw_arch_wall(project_cell(i,0),project_cell(i+1,0),tile,0)
		draw_arch_wall(project_cell(0,i),project_cell(0,i+1),tile,3 if i%3==2 else 1)
		if i%2==0:
			draw_line(project_cell(i,0)-Vector2(0,tile.x*0.36),project_cell(i+1,0)-Vector2(0,tile.x*0.36),Color("#b6a17c"),1.5,false)
	for i in range(0,n,3):
		draw_detail_art(project_cell(0,i+0.5)-Vector2(0,tile.x*0.30),tile.x*0.70,1)
		draw_detail_art(project_cell(i+0.5,0)-Vector2(0,tile.x*0.05),tile.x*0.48,4)

func draw_pixel_wall(a: Vector2,b: Vector2,kind: int) -> void:
	var width := absf(b.x-a.x)
	if width<1.0:
		return
	var x := minf(a.x,b.x)
	var y := minf(a.y,b.y)-width
	var dest := Rect2(Vector2.ZERO,Vector2(width,width*1.5))
	var region := Rect2((kind+(4 if is_night() else 0))*64,0,64,96)
	if (a.x<b.x and a.y>b.y) or (a.x>b.x and a.y<b.y):
		draw_set_transform(Vector2(x+width,y).round(),0.0,Vector2(-1,1))
	else:
		draw_set_transform(Vector2(x,y).round())
	draw_texture_rect_region(WALL_ART,dest,region)
	draw_set_transform(Vector2.ZERO)

func draw_plant(p: Vector2, scale_value: float) -> void:
	var side := scale_value*1.4
	draw_texture_rect_region(Rc13Art.WORLD,Rect2((p-Vector2(side*0.5,side*0.95)).round(),Vector2.ONE*side),Rc13Art.world_region(7))

func draw_staff(p: Vector2, tile: Vector2, idx: int, working: bool = false, walking: bool = true, direction: Vector2 = Vector2.ZERO) -> void:
	var role := 0
	if idx<model.staff.size():
		var name_role: String = model.staff[idx].role
		role = 1 if name_role=="Security" else (2 if name_role=="Research" else 0)
	var frame := 4+floori(phase*5.0)%2 if working else (floori(phase*8.0+idx)%4 if walking else 0)
	if direction.length_squared()>0.0:
		staff_facing[idx] = direction
	var facing: Vector2 = staff_facing.get(idx,Vector2(1,0))
	var side := maxf(16.0,roundf(tile.x*1.48))
	var bob := absf(sin(phase*8.0+float(idx)))*1.5 if walking else 0.0
	var point := p.round()-Vector2(0,bob)
	var rect := Rect2((point-Vector2(side*0.5,side*0.95)).round(),Vector2.ONE*side)
	var region := Rc13Art.worker_region(role,facing.x+facing.y<0.0,frame)
	draw_soft_shadow(p,tile.x*0.27,tile.y*0.24)
	if facing.x-facing.y<0.0:
		draw_set_transform(point,0.0,Vector2(-1,1))
		draw_texture_rect_region(Rc13Art.STAFF,Rect2(rect.position-point,rect.size),region)
		draw_set_transform(Vector2.ZERO)
	else:
		draw_texture_rect_region(Rc13Art.STAFF,rect,region)
	if working and tile.x>=24.0 and graphics_quality>0:
		var tool_pos := point+Vector2(side*0.20,-side*0.42)
		var work_color := Color("#ffd18a") if role==0 else (Color("#85d9ff") if role==1 else Color("#a0f3bd"))
		for spark in range(3):
			var age := fposmod(phase*1.8+spark*0.33,1.0)
			var offset := Vector2(cos(float(spark)*2.1),-absf(sin(float(spark)*2.1)))*side*0.24*age
			draw_circle(tool_pos+offset,maxf(1.0,side*0.035),Color(work_color.r,work_color.g,work_color.b,1.0-age))
	if working and graphics_quality>0 and tile.x>=30.0:
		var work_badge:=point-Vector2(0,side*1.12)
		var badge_tint:=Color("#f2c879") if role==0 else (Color("#8bdeff") if role==1 else Color("#b3efa9"))
		draw_circle(work_badge,5.0,Color("#223e43"))
		draw_arc(work_badge,4.0,phase*3.0,phase*3.0+4.5,10,badge_tint,1.5,true)
	if working and graphics_quality>0 and tile.x>=26.0:
		# Work pulse is a visual animation, not a task-completion meter.
		var progress: float=0.35+0.65*absf(sin(phase*2.0+idx*0.4))
		var bar:=Rect2(point+Vector2(-side*0.22,-side*0.99),Vector2(side*0.44,3.0))
		draw_rect(bar,Color("#182e3c"))
		draw_rect(Rect2(bar.position,Vector2(bar.size.x*progress,bar.size.y)),Color("#9ee2ce") if role!=0 else Color("#f1c578"))
	if working:
		var tint := Color("#ffce71") if role==0 else (Color("#81dfff") if role==1 else Color("#9dec9d"))
		draw_circle(p-Vector2(0,side*0.45),maxf(1.5,side*0.04),Color(tint.r,tint.g,tint.b,0.55+0.35*sin(phase*6.0+idx)))
	if not cinematic and idx<model.staff.size() and (tile.x>=34.0 or working):
		var font := get_theme_default_font()
		var name_text: String = model.staff[idx].name
		var rank: int = int(model.staff[idx].get("rank",0))
		if rank>0:
			for star in range(rank):
				draw_circle(p+Vector2((star-(rank-1)*0.5)*7.0,-side*0.83),2.5,Color("#ffd27a"))
		var width := font.get_string_size(name_text,HORIZONTAL_ALIGNMENT_LEFT,-1,11).x
		draw_string_outline(font,p+Vector2(-width/2.0,11),name_text,HORIZONTAL_ALIGNMENT_LEFT,-1,11,3,Color("#172637"))
		draw_string(font,p+Vector2(-width/2.0,11),name_text,HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#edf7e9"))

func draw_warning(p: Vector2,scale_value: float) -> void:
	var r := maxf(5.0,roundf(scale_value*0.18))
	var q := (p+Vector2(0,-floorf(fposmod(phase*4.0,3.0))*2.0)).round()
	draw_rect(Rect2(q-Vector2(r+2,r+2),Vector2(2*r+4,2*r+4)),Color("#172739"))
	draw_rect(Rect2(q-Vector2(r,r),Vector2(2*r,2*r)),Color("#f16d67"))
	draw_rect(Rect2(q-Vector2(1,r-2),Vector2(3,r)),Color("#fff3d4"))
	draw_rect(Rect2(q+Vector2(-1,r*0.5),Vector2(3,3)),Color("#fff3d4"))

func draw_door(a: Vector2, b: Vector2, h: Vector2) -> void:
	var l := a.lerp(b,0.12)
	var r := a.lerp(b,0.88)
	var top := h*0.85
	poly([l,r,r+top,l+top],Color("#6d8fa9"))
	poly([l.lerp(r,0.07)+top*0.08,l.lerp(r,0.93)+top*0.08,l.lerp(r,0.93)+top*0.92,l.lerp(r,0.07)+top*0.92],Color("#9dbbce"))
	var mid := l.lerp(r,0.5)
	draw_line(mid,mid+top,Color("#577c93"),2.0,true)
	draw_line(mid-Vector2(4,0)+top*0.38,mid-Vector2(4,0)+top*0.55,Color("#ffcf67"),3.0,true)
	draw_line(mid+Vector2(4,0)+top*0.38,mid+Vector2(4,0)+top*0.55,Color("#ffcf67"),3.0,true)

func draw_wall_light(a: Vector2, b: Vector2, h: Vector2) -> void:
	var l := a.lerp(b,0.27)+h*0.7
	var r := a.lerp(b,0.73)+h*0.7
	draw_line(l,r,Color("#f5d58c60"),7.0,true)
	draw_line(l,r,Color("#fff7cd"),3.0,true)

func draw_wall_monitor(a: Vector2, b: Vector2, h: Vector2) -> void:
	var l := a.lerp(b,0.12)
	var r := a.lerp(b,0.88)
	poly([l+h*0.26,r+h*0.26,r+h*0.82,l+h*0.82],Color("#49768d"))
	poly([l+h*0.32,r+h*0.32,r+h*0.75,l+h*0.75],Color("#254f69"))
	var line := PackedVector2Array()
	for i in range(6):
		var t := float(i)/5.0
		line.append(l.lerp(r,t)+h*(0.45+0.12*sin(i*1.7+phase*0.5)))
	draw_polyline(line,Color("#7ff3bc"),2.0,true)

func draw_wall_cooler(a: Vector2, b: Vector2, h: Vector2) -> void:
	var l := a.lerp(b,0.15)
	var r := a.lerp(b,0.85)
	poly([l+h*0.18,r+h*0.18,r+h*0.78,l+h*0.78],Color("#819bad"))
	poly([l+h*0.25,r+h*0.25,r+h*0.85,l+h*0.85],Color("#f2f7f9"))
	var center := l.lerp(r,0.5)+h*0.55
	var radius := h.length()*0.2
	draw_circle(center,radius,Color("#9ab4c1"))
	draw_circle(center,radius*0.8,Color("#456b80"))
	for i in range(4):
		var angle := phase*2.0+i*TAU/4.0
		var tip := center+Vector2(cos(angle),sin(angle))*radius*0.7
		draw_line(center,tip,Color("#c6e2e8"),maxf(2.0,radius*0.25),true)
	draw_circle(center,radius*0.18,Color("#e3f4f7"))

func draw_desk(p: Vector2, tile: Vector2) -> void:
	var w := tile.x*0.54
	var d := tile.y*0.5
	var z := Vector2(0,-tile.x*0.29)
	var a := p+Vector2(0,-d)
	var b := p+Vector2(w,0)
	var c := p+Vector2(0,d)
	var e := p+Vector2(-w,0)
	poly([e+z,c+z,c,e],Color("#8ba7b3"))
	poly([c+z,b+z,b,c],Color("#668996"))
	poly([a+z,b+z,c+z,e+z],Color("#fff3d5"))
	var screen := p+z+Vector2(-w*0.18,-d*0.9)
	draw_rect(Rect2(screen-Vector2(w*0.42,w*0.49),Vector2(w*0.84,w*0.55)),Color("#31556b"))
	draw_rect(Rect2(screen-Vector2(w*0.34,w*0.42),Vector2(w*0.68,w*0.40)),Color("#75cdd2"))
	draw_line(screen,screen+Vector2(0,w*0.12),Color("#486a7d"),3.0,true)

func draw_prop(p: Vector2,side: float,index: int) -> void:
	var dest := Rect2((p-Vector2(side*0.5,side*0.83)).round(),Vector2.ONE*side)
	draw_texture_rect_region(PROP_ART,dest,Rect2(index*48,0,48,48))

static func redraw_rate(quality: int) -> int:
	return [20,30,60][clampi(quality,0,2)]

func draw_soft_shadow(p: Vector2, rx: float, ry: float) -> void:
	if shadow_unit.is_empty():
		for i in range(32):
			var angle := TAU*float(i)/32.0
			shadow_unit.append(Vector2(cos(angle),sin(angle)))
	if graphics_quality==0:
		var points := PackedVector2Array()
		for i in range(0,shadow_unit.size(),4):
			points.append(p+shadow_unit[i]*Vector2(rx,ry)*1.12)
		draw_colored_polygon(points,Color(0.05,0.11,0.18,0.15))
	else:
		draw_texture_rect(Rc13Art.GLOW,Rect2(p-Vector2(rx,ry)*1.35,Vector2(rx,ry)*2.70),false,Color(0.05,0.11,0.18,0.48 if graphics_quality==2 else 0.36))

func draw_stage() -> void:
	var night := model!=null and is_night()
	draw_texture_rect_region(STAGE_ART,Rect2(Vector2.ZERO,size),Rect2(0,512 if night else 0,1024,512))
	if not night and model!=null and (model.startup.enabled or cinematic):
		draw_rect(Rect2(Vector2.ZERO,size),Color("#90c2a82c"))
	# A restrained presentation grid, not an outdoor environment.
	if graphics_quality==0:
		return
	var spacing := 48.0
	var grid_color := Color("#b3d9d502") if not night else Color("#8eafce02")
	for i in range(-ceili(size.y/spacing)-1,ceili(size.x/spacing)+2):
		var x := float(i)*spacing
		draw_line(Vector2(x,0),Vector2(x+size.y*2.0,size.y),grid_color,1.0,false)
		draw_line(Vector2(x,0),Vector2(x-size.y*2.0,size.y),grid_color,1.0,false)

func is_night() -> bool:
	return lighting_mode==2 or (lighting_mode==0 and model!=null and model.day%4==0)

func draw_plinth(n: int,tile: Vector2) -> void:
	var edge := 0.27
	var a := project_cell(-edge,-edge)
	var b := project_cell(n+edge,-edge)
	var c := project_cell(n+edge,n+edge)
	var d := project_cell(-edge,n+edge)
	var base := Vector2(0,tile.y*0.92)
	for layer in range(4,0,-1):
		var shift := Vector2(0,tile.y*(0.95+float(layer)*0.18))
		var spread := float(layer)*tile.x*0.12
		poly([a+shift-Vector2(0,spread),b+shift+Vector2(spread,0),c+shift+Vector2(0,spread),d+shift-Vector2(spread,0)],Color("#081a2930"))
	var district: Array = WorldExperience.profile(model.scenario_id)
	poly([d,c,c+base,d+base],Color(district[2]))
	poly([c,b,b+base,c+base],Color(district[3]))
	poly([a,b,c,d],Color("#9caeb0"))
	draw_line(d,c,Color("#dde4d6"),3.0,false)
	draw_line(c,b,Color("#94b3ba"),3.0,false)
	draw_line(d+base,c+base,Color("#172b39"),3.0,false)
	draw_line(c+base,b+base,Color("#172b39"),3.0,false)
	for i in range(n):
		var p := project_cell(i+0.5,n+edge)+base*0.55
		draw_line(p-Vector2(tile.x*0.10,0),p+Vector2(tile.x*0.10,0),Color("#8ba5a6"),2.0,false)

func draw_platform_details(n: int,tile: Vector2) -> void:
	# Small nameplate on the cutaway base. No road, vehicles or external landscaping.
	var p := project_cell(float(n)-0.72,float(n)+0.26)+Vector2(0,tile.y*0.44)
	var font := get_theme_default_font()
	draw_rect(Rect2(p-Vector2(23,7),Vector2(46,14)),Color("#1b303d"))
	draw_string(font,p-Vector2(17,-3),"DC-%02d" % (WorldExperience.campus_tier(n)+1),HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color(WorldExperience.profile(model.scenario_id)[1]))

func draw_exterior(n: int,tile: Vector2) -> void:
	var a := project_cell(0,0)
	var b := project_cell(n,0)
	var c := project_cell(n,n)
	var d := project_cell(0,n)
	var h := Vector2(0,-tile.x*1.42)
	var base := Vector2(0,tile.y*0.4)
	poly([d,c,c+base,d+base],Color("#354d62"))
	poly([c,b,b+base,c+base],Color("#24394f"))
	for i in range(n):
		draw_arch_wall(project_cell(i,n),project_cell(i+1,n),tile,2,1.42)
		draw_arch_wall(project_cell(n,i),project_cell(n,i+1),tile,0,1.42)
	poly([a+h,b+h,c+h,d+h],Color("#6c8198"))
	for x in range(n):
		for y in range(n):
			var points := tile_points(x,y)
			var dest := Rect2(Vector2(points[3].x,points[0].y)+h,Vector2(tile.x*2,tile.y*2))
			draw_texture_rect_region(Rc13Art.FLOORS,dest,Rc13Art.floor_region(0),Color("#a9bdcb"))
	for x in range(1,n-1,2):
		for y in range(1,n-1,3):
			var p := project_cell(x+0.5,y+0.5)+h
			var side := tile.x*1.65
			var conduit := project_cell(x+0.5,0.5)+h
			draw_line(conduit,p,Color("#314f61"),5.0,false)
			draw_line(conduit-Vector2(0,2),p-Vector2(0,2),Color("#c3c9bc"),2.0,false)
			draw_texture_rect(Rc12Art.world_sprite(Rc12Art.WORLD_HVAC),Rect2((p-Vector2(side*0.5,side*0.95)).round(),Vector2.ONE*side),false)
			var steam := floori(phase*3.0+float(x+y))%4
			draw_rect(Rect2((p-Vector2(2.0,tile.x*0.8+float(steam)*3.0)).round(),Vector2(4+steam*2,4)),Color(0.8,0.9,0.94,0.5-float(steam)*0.1))
	draw_line(d+h,c+h,Color("#d8e3e7"),3.0,false)
	draw_line(c+h,b+h,Color("#9cb4c5"),3.0,false)
	draw_line(d+h+Vector2(0,3),c+h+Vector2(0,3),Color("#e9b84e"),2.0,false)
	draw_line(c+h+Vector2(0,3),b+h+Vector2(0,3),Color("#e9b84e"),2.0,false)
	# Raised parapets with a warm trim and a central service canopy.
	draw_line(a+h,b+h,Color("#b9d1d3"),5.0,false)
	draw_line(a+h,d+h,Color("#b9d1d3"),5.0,false)
	draw_roof_service_block(n,tile,h)
	draw_master_roof(n,tile,h)
	draw_premium_roof(n,tile,h)
	draw_operations_roof(n,tile,h)
	var parapet := Vector2(0,-tile.x*0.13)
	poly([d+h,c+h,c+h+parapet,d+h+parapet],Color("#728c9d"))
	poly([c+h,b+h,b+h+parapet,c+h+parapet],Color("#425e72"))
	draw_line(d+h+parapet,c+h+parapet,Color("#d8e4df"),2.0,false)
	draw_line(c+h+parapet,b+h+parapet,Color("#a6c0c9"),2.0,false)
	for i in range(0,n,2):
		var pillar := project_cell(i,n)
		draw_line(pillar,pillar+h,Color("#b2c5c8"),maxf(2.0,tile.x*0.07),false)
		var side_pillar := project_cell(n,i)
		draw_line(side_pillar,side_pillar+h,Color("#7895a4"),maxf(2.0,tile.x*0.07),false)
	var door_a := project_cell(n/2.0-0.5,n)
	var door_b := project_cell(n/2.0+0.5,n)
	draw_arch_entrance(door_a,door_b,h,tile)
	draw_master_facade(n,tile,h)
	draw_premium_facade(n,tile,h)
	draw_art_facade_feature(n,tile)
	var canopy := h*0.82
	var outward := project_cell(0,n+0.48)-project_cell(0,n)
	poly([door_a+canopy,door_b+canopy,door_b+canopy+outward,door_a+canopy+outward],Color("#9fb9c1"))
	draw_line(door_a+canopy+outward,door_b+canopy+outward,Color("#dfbc73"),3.0,false)
	draw_line(door_a+outward,door_a+canopy+outward,Color("#8aa6ae"),3.0,false)
	draw_line(door_b+outward,door_b+canopy+outward,Color("#8aa6ae"),3.0,false)
	var font := get_theme_default_font()
	var sign := (door_a.lerp(door_b,0.5)+h*0.94).round()
	draw_rect(Rect2(sign-Vector2(36,15),Vector2(72,20)),Color("#102d41"))
	draw_string(font,sign-Vector2(24,0),"DC-01",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("#b4f4e3"))

func glow_at(p: Vector2,diameter: float,tint: Color) -> void:
	draw_texture_rect(Rc13Art.GLOW,Rect2((p-Vector2.ONE*diameter*0.5).round(),Vector2.ONE*diameter),false,tint)

func draw_lighting(n: int,tile: Vector2) -> void:
	if not is_night():
		return
	draw_rect(Rect2(Vector2.ZERO,size),Color("#0b1c3325"))
	if graphics_quality==0:
		return
	for i in range(n):
		var p := project_cell(i+0.5,0)-Vector2(0,tile.x*0.73)
		glow_at(p,tile.x*1.6,Color(0.65,0.90,1.0,0.52))
		draw_rect(Rect2(p.round()-Vector2(2,2),Vector2(4,3)),Color("#d3f4f1"))
		if exterior:
			var window := project_cell(i+0.5,n)-Vector2(0,tile.x*0.48)
			glow_at(window,tile.x*1.5,Color(1.0,0.78,0.45,0.75))
		else:
			var q := project_cell(0,i+0.5)-Vector2(0,tile.x*0.63)
			glow_at(q,tile.x*1.7,Color(1.0,0.86,0.53,0.58))
	if exterior:
		return
	for x in range(n):
		for y in range(n):
			var cell := Vector2i(x,y)
			var kind: String = model.zone_at(cell)
			var art: int = model.furniture_at(cell)
			if art>=0:
				var p := project_cell(x+0.5,y+0.5)-Vector2(0,tile.x*0.35)
				var tint := Color(0.25,0.82,1.0,0.82) if kind=="SOC" else Color(1.0,0.73,0.39,0.76)
				glow_at(p,tile.x*1.65,tint)
	for id in model.layout:
		var cell: Vector2i = model.parse_cell(id)
		var p := project_cell(cell.x+0.5,cell.y+0.5)-Vector2(tile.x*0.2,tile.x*0.64)
		if model.is_network_device(id):
			glow_at(p,tile.x*0.9,Color(0.30,0.95,1.0,0.60))

func draw_scene_caption(font: Font,n: int) -> void:
	var name_text := L10N.phrase("Exterior" if exterior else "Facility",locale)
	var light_text := L10N.phrase("Night" if is_night() else "Daylight",locale)
	var text := "%s  /  %d×%d  /  %s  /  %d%%" % [name_text,n,n,light_text,roundi(zoom*100)]
	var w := font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
	draw_rect(Rect2(8,7,w+18,25),Color("#172f40dd"))
	draw_string(font,Vector2(17,25),text,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("#f2f1d8"))
	var district: Array = WorldExperience.profile(model.scenario_id)
	var district_name: String = L10N.phrase(str(district[0]),locale)
	var dw := font.get_string_size(district_name,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x
	draw_rect(Rect2(8,35,dw+18,23),Color("#172f40dd"))
	draw_string(font,Vector2(17,51),district_name,HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color(district[1]))

func draw_incident_banner(font: Font) -> void:
	var recovered: bool = phase<recovery_until
	if model.incident=="None" and not recovered:
		return
	if not recovered:
		draw_disaster_effects()
	var tint := Color("#76d5ad") if recovered else Color("#f59a80")
	var caption := L10N.phrase("Service restored" if recovered else model.incident,locale)
	if not recovered:
		caption+="  ·  %.0f%% SLA" % model.uptime
		if model.customer_market.standby_active(model,model.incident):
			caption+="  ·  "+L10N.phrase("Standby active",locale)
	var w := font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x
	var pos := Vector2(size.x-w-42,8)
	draw_rect(Rect2(pos,Vector2(w+34,29)),Color("#263a44ee"))
	draw_circle(pos+Vector2(12,14),4.0,tint)
	draw_string(font,pos+Vector2(23,20),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,16,tint)
	if not recovered:
		draw_rect(Rect2(Vector2(1,1),size-Vector2(2,2)),Color(tint.r,tint.g,tint.b,0.35+0.15*sin(phase*4.0)),false,3.0)

func draw_break_corner(p: Vector2, tile: Vector2) -> void:
	var u := tile.x*0.23
	draw_soft_shadow(p,u*1.6,u*0.7)
	poly([p+Vector2(-u,-u*0.2),p+Vector2(0,-u*0.7),p+Vector2(u,-u*0.2),p+Vector2(0,u*0.3)],Color("#f2c98b"))
	poly([p+Vector2(-u,-u*0.2),p+Vector2(0,u*0.3),p+Vector2(0,u*0.8),p+Vector2(-u,u*0.3)],Color("#bd9367"))
	poly([p+Vector2(0,u*0.3),p+Vector2(u,-u*0.2),p+Vector2(u,u*0.3),p+Vector2(0,u*0.8)],Color("#a47c58"))
	draw_circle(p+Vector2(-u*0.25,-u*0.38),u*0.24,Color("#ffffff"))
	draw_circle(p+Vector2(-u*0.25,-u*0.38),u*0.14,Color("#906447"))
	draw_circle(p+Vector2(u*0.35,-u*0.12),u*0.22,Color("#d5f1dd"))

func draw_zone_detail(p: Vector2, tile: Vector2, art_index: int, variant: int = 0) -> void:
	var index := Rc13Art.furniture_index(art_index,variant)
	if index<0:
		return
	var side := tile.x*(1.68 if art_index in [0,1,2,4,5] else 1.15)
	draw_soft_shadow(p,tile.x*0.56,tile.y*0.38)
	draw_texture_rect_region(Rc13Art.WORLD,Rect2((p-Vector2(side*0.5,side*0.95)).round(),Vector2.ONE*side),Rc13Art.world_region(index))
	if art_index==1:
		draw_soc_display(p,tile)
		var live := clampf(visual_utilization,0.0,1.0)
		var origin_point := p+Vector2(-tile.x*0.28,tile.y*0.24)
		draw_rect(Rect2(origin_point,Vector2(tile.x*0.56,3)),Color("#183e4c"))
		draw_rect(Rect2(origin_point,Vector2(tile.x*0.56*live,3)),Color("#7ce4c4") if model.uptime>=85.0 else Color("#ed8b76"))

func draw_room_edges(cell: Vector2i,tile: Vector2,front: bool) -> void:
	var index: int = model.room_index(cell)
	if index<0:
		return
	var room: Dictionary = model.rooms[index]
	var rect: Rect2i = model.room_rect(room)
	var x: int = cell.x
	var y: int = cell.y
	var points := tile_points(x,y)
	if not front:
		if y==rect.position.y:
			draw_partition(points[0],points[1],tile,false,false)
		if x==rect.position.x:
			draw_partition(points[0],points[3],tile,false,false)
	else:
		if x==rect.end.x-1:
			draw_partition(points[1],points[2],tile,true,y==rect.position.y+rect.size.y/2)
		if y==rect.end.y-1:
			draw_partition(points[3],points[2],tile,true,false)

func draw_partition(a: Vector2,b: Vector2,tile: Vector2,front: bool,door: bool) -> void:
	var h := Vector2(0,-tile.x*(0.37 if front else 1.05))
	if door:
		draw_partition(a,a.lerp(b,0.16),tile,front,false)
		draw_partition(a.lerp(b,0.84),b,tile,front,false)
		var left := a.lerp(b,0.16)
		var right := a.lerp(b,0.84)
		draw_line(left,right,Color("#e4ba6d"),3.0,false)
		draw_line(left+h,right+h,Color("#c2d7d6"),3.0,false)
		draw_line(left,left+h,Color("#a1b9bd"),2.0,false)
		draw_line(right,right+h,Color("#a1b9bd"),2.0,false)
		draw_rect(Rect2((right+h*0.43).round(),Vector2(3,5)),Color("#77e6ba"))
		return
	# Glass stays translucent, so the cutaway never conceals furniture or workers.
	poly([a,b,b+h*0.23,a+h*0.23],Color("#4c6979"))
	draw_material_wall(a,b,h*0.23,Color("#718b9e"))
	poly([a+h*0.23,b+h*0.23,b+h,a+h],Color("#a7c5c82e") if front else Color("#a7c5c845"))
	draw_line(a+h,b+h,Color("#c7e2df"),3.0,false)
	draw_line(a,b,Color("#405c6a"),2.0,false)
	draw_line(a,a+h,Color("#9ebfc6"),2.0,false)
	draw_line(b,b+h,Color("#7297a8"),2.0,false)
	var cap := Vector2(0,-maxf(2.0,tile.x*0.055))
	poly([a+h,b+h,b+h+cap,a+h+cap],Color("#d8e4df"))
	poly([b,b+Vector2(3,0),b+h+Vector2(3,0),b+h],Color("#587482"))
	var mid := a.lerp(b,0.5)
	draw_line(mid+h*0.23,mid+h,Color("#a5c4c6"),1.0,false)
	draw_line(a.lerp(b,0.18)+h*0.75,a.lerp(b,0.72)+h*0.53,Color("#e3f5e882"),2.0,false)


func draw_floor_detail(cell: Vector2i,tile: Vector2,zone: String) -> void:
	var p := project_cell(cell.x+0.5,cell.y+0.5)
	if zone=="Server" and (cell.x==model.grid_size-1 or cell.y==model.grid_size-1):
		var a := project_cell(cell.x+0.10,cell.y+0.10)
		var b := project_cell(cell.x+0.90,cell.y+0.10) if cell.y==model.grid_size-1 else project_cell(cell.x+0.10,cell.y+0.90)
		draw_line(a,b,Color("#b9c9c4"),2.0,false)
	if zone=="Server":
		var vent := project_cell(cell.x+0.5,cell.y+0.5)
		if (cell.x+cell.y)%3==1 and not model.layout.has(model.cell_id(cell)):
			draw_line(vent+Vector2(-tile.x*0.28,0),vent+Vector2(0,-tile.y*0.28),Color("#bed3cd"),1.0,false)
	if zone=="SOC":
		var offset := Vector2(tile.x*0.22,tile.y*0.22)
		draw_line(p-offset,p+offset,Color("#a4d2d1"),1.0,false)
	elif zone=="Break":
		var points := tile_points(cell.x,cell.y)
		draw_colored_polygon(points,Color("#efc17720"))

func draw_cable_segment(a: Vector2,b: Vector2,tile: Vector2,live_color: Color) -> void:
	if a.distance_squared_to(b)<1.0:
		return
	var width := maxf(4.0,tile.x*0.15)
	var normal := (b-a).normalized().orthogonal()*width*0.36
	draw_line(a+Vector2(0,3),b+Vector2(0,3),Color("#142b3b"),width+3.0,false)
	draw_line(a,b,Color("#9a794a"),width,false)
	draw_line(a-normal,b-normal,Color("#f0c779"),2.0,false)
	draw_line(a+normal,b+normal,Color("#cfaa65"),2.0,false)
	draw_line(a,b,live_color,2.0,false)
	var count := maxi(1,floori(a.distance_to(b)/maxf(6.0,tile.x*0.21)))
	for i in range(count):
		var p := a.lerp(b,(float(i)+0.5)/float(count))
		draw_line(p-normal,p+normal,Color("#715f45"),1.0,false)

func draw_detail_art(p: Vector2,side: float,idx: int) -> void:
	draw_texture_rect_region(DETAIL_ART,Rect2((p-Vector2(side*0.5,side*0.94)).round(),Vector2.ONE*side),Rect2((idx%3)*64,floori(idx/3.0)*64,64,64))

# Preserve the exact world coordinate under the pointer across snapped zoom steps.
func zoom_at(factor: float,anchor: Vector2) -> void:
	if model==null:
		return
	var old_tile := tile_size()
	var delta := anchor-origin()
	var world := Vector2((delta.x/old_tile.x+delta.y/old_tile.y)*0.5,(delta.y/old_tile.y-delta.x/old_tile.x)*0.5)
	zoom = clampf(zoom*factor,0.65,2.5)
	pan += anchor-project_cell(world.x,world.y)
	queue_redraw()

func draw_roof_service_block(n: int,tile: Vector2,roof: Vector2) -> void:
	# A compact service penthouse on the front edge of the roof; decorative only.
	var x := float(n)-1.45
	var y := float(n)-2.3
	var a := project_cell(x,y)+roof
	var b := project_cell(x+1.0,y)+roof
	var c := project_cell(x+1.0,y+1.7)+roof
	var d := project_cell(x,y+1.7)+roof
	var h := Vector2(0,-tile.x*0.40)
	poly([d,c,c+h,d+h],Color("#6d8895"))
	poly([c,b,b+h,c+h],Color("#425e72"))
	poly([a+h,b+h,c+h,d+h],Color("#a8c0c4"))
	draw_line(d+h,c+h,Color("#d8e4db"),2.0,false)
	draw_line(c+h,b+h,Color("#7899a4"),2.0,false)
	for i in range(4):
		var l := d.lerp(c,float(i)*0.23+0.05)
		var r := d.lerp(c,float(i)*0.23+0.20)
		poly([l+h*0.18,r+h*0.18,r+h*0.75,l+h*0.75],Color("#d0a96d") if is_night() else Color("#4c7485"))
	var pad := project_cell(x+0.5,y+0.85)+roof+h
	draw_line(pad,pad-Vector2(0,tile.x*0.25),Color("#e1e9d9"),2.0,false)
	draw_rect(Rect2((pad-Vector2(1,tile.x*0.25+2)).round(),Vector2(3,3)),Color("#e6b978"))

# Thick modular architecture, preserving the simulation's existing cell boundary.
func draw_arch_wall(a: Vector2,b: Vector2,tile: Vector2,kind: int,height: float = 1.20) -> void:
	var up := Vector2(0,-tile.x*height)
	var normal := (b-a).normalized().orthogonal()*maxf(2.0,tile.x*0.10)
	if normal.y>0.0:
		normal = -normal
	poly([a,b,b+up,a+up],Color("#82969c") if kind!=1 else Color("#a4b1b0"))
	# Clean insulated metal wall panels; no noisy repeated raster pattern.
	for i in range(1,3):
		var seam:=a.lerp(b,float(i)/3.0)
		draw_line(seam,seam+up,Color("#667e86"),1.0,false)
	draw_line(a+up*0.13,b+up*0.13,Color("#465c65"),2.0,false)
	poly([a+up,b+up,b+up+normal,a+up+normal],Color("#d0dedb"))
	poly([b,b+normal,b+normal+up,b+up],Color("#496477"))
	var sill := up*0.19
	var head := up*0.83
	var left := a.lerp(b,0.10)
	var right := a.lerp(b,0.90)
	if kind==1:
		poly([left+sill,right+sill,right+head,left+head],Color("#657f8e"))
		draw_line(left+up*0.48,right+up*0.48,Color("#b8a177"),2.0,false)
	else:
		poly([left+sill,right+sill,right+head,left+head],Color("#a18a64") if is_night() else Color("#38535f"))
		for i in range(3):
			var l := left.lerp(right,float(i)/3.0+0.035)
			var r := left.lerp(right,float(i+1)/3.0-0.035)
			poly([l+sill,r+sill,r+head,l+head],Color("#cfb486") if is_night() else Color("#70909b"))
			draw_line(l+head*0.91,r+head*0.64,Color("#e0f1e45c"),2.0,false)
		draw_line(left+sill,right+sill,Color("#d1dbd5"),2.0,false)
	draw_line(a,a+up,Color("#637f8e"),3.0,false)
	draw_line(a+up,b+up,Color("#e0e9df"),2.0,false)
	draw_line(a,b,Color("#344f62"),3.0,false)

func draw_aisle_markings(cell: Vector2i,tile: Vector2,font: Font) -> void:
	if model.layout.has(model.cell_id(cell)):
		return
	var neighbors := 0
	for offset in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
		var key: String = str(model.layout.get(model.cell_id(cell+offset),""))
		if key in ["server","database","backup"]:
			neighbors += 1
	if neighbors==0:
		return
	var p := project_cell(cell.x+0.5,cell.y+0.5)
	var cold := cell.x%2==0
	var tint := Color("#75b2c326") if cold else Color("#c8ab7324")
	draw_colored_polygon(tile_points(cell.x,cell.y),tint)
	var a := project_cell(cell.x+0.13,cell.y+0.14)
	var b := project_cell(cell.x+0.87,cell.y+0.14)
	draw_line(a,b,Color("#9ac0c9") if cold else Color("#bca273"),1.5,false)
	if tile.x>=40.0 and neighbors>=2:
		draw_string(font,p+Vector2(-6,4),"C" if cold else "H",HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("#345467"))

func draw_rack_number(cell: Vector2i,tile: Vector2,font: Font,orientation: int) -> void:
	if tile.x<30.0:
		return
	var p := project_cell(cell.x+0.5,cell.y+0.5)+Vector2(tile.x*(-0.32 if orientation==1 else 0.32),-tile.x*0.92)
	var tag := "%s%02d" % [char(65+cell.y),cell.x+1]
	var width := font.get_string_size(tag,HORIZONTAL_ALIGNMENT_LEFT,-1,9).x
	draw_rect(Rect2(p-Vector2(width/2+2,9),Vector2(width+4,11)),Color("#24343c"))
	draw_string(font,p-Vector2(width/2,0),tag,HORIZONTAL_ALIGNMENT_LEFT,-1,9,Color("#d5dfdb"))

func tray_view_active() -> bool:
	return overhead_visible and not heat_view and not wiring and design_overlay==0 and row_role.is_empty() and selected.is_empty() and not moving and not rotating and room_mode.is_empty() and zone_mode.is_empty() and not isolating

func draw_overhead_network(tile: Vector2,active: Dictionary) -> void:
	# Split links into unit segments; shared physical routes are drawn once.
	var lift := Vector2(0,-tile.x*1.68)
	var signature: int=hash([model.get_instance_id(),model.links,active,visual_power>0.0])
	if signature!=_tray_signature:
		_tray_signature=signature
		_tray_segments.clear()
		_tray_anchors.clear()
		for edge in model.links:
			var a: Vector2i=model.parse_cell(edge[0])
			var b: Vector2i=model.parse_cell(edge[1])
			var live: bool=active.has(edge[0]) and active.has(edge[1]) and visual_power>0.0
			var cursor:=a
			# A Manhattan path has exactly this many segments; it cannot loop forever.
			if not model.valid_cell(a) or not model.valid_cell(b):
				continue
			for step in range(absi(b.x-a.x)+absi(b.y-a.y)):
				var next_cell:=cursor
				if cursor.x!=b.x:
					next_cell.x+=1 if b.x>cursor.x else -1
				else:
					next_cell.y+=1 if b.y>cursor.y else -1
				var left: String=model.cell_id(cursor)
				var right: String=model.cell_id(next_cell)
				var k:=left+":"+right if left<right else right+":"+left
				var enabled: bool=live or bool(_tray_segments.get(k,[cursor,next_cell,false])[2])
				_tray_segments[k]=[cursor,next_cell,enabled]
				_tray_anchors[cursor]=true
				_tray_anchors[next_cell]=true
				cursor=next_cell
	var anchors: Dictionary=_tray_anchors
	var segments: Dictionary=_tray_segments
	# Support rods attach to rack tops or floor posts on free cells; no collision state changes.
	for value in anchors:
		var cell: Vector2i = value
		var foot := project_cell(cell.x+0.5,cell.y+0.5)
		var top := foot+lift
		var occupied: bool = model.layout.has(model.cell_id(cell))
		var key: String=str(model.layout.get(model.cell_id(cell),""))
		var cabinet_height: float=industrial_side(key,tile)/256.0*(84.0 if key in ["ups","generator"] else (132.0 if key in ["cooler","liquid"] else 158.0)) if occupied else 0.0
		var height: float=maxf(2.0,tile.x*1.68-cabinet_height)
		if not occupied and model.furniture_at(cell)>=0:
			continue
		if not occupied and (cell.x+cell.y)%2!=0:
			continue
		draw_line(top+Vector2(2,2),top+Vector2(2,height),Color("#223846"),3.0,false)
		draw_line(top,top+Vector2(0,height),Color("#a9bdc5"),2.0,false)
		if not occupied:
			draw_rect(Rect2(foot-Vector2(3,2),Vector2(6,3)),Color("#687c89"))
	for entry in segments.values():
		var a: Vector2i = entry[0]
		var b: Vector2i = entry[1]
		var p := project_cell(a.x+0.5,a.y+0.5)+lift
		var q := project_cell(b.x+0.5,b.y+0.5)+lift
		draw_master_tray(p,q,tile,bool(entry[2]))

func work_direction(cell: Vector2i,idx: int) -> Vector2:
	if idx>=model.staff.size():
		return Vector2.ZERO
	var role: String = model.staff[idx].role
	for step in [Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP]:
		var neighbor: Vector2i = cell+Vector2i(step)
		if not model.valid_cell(neighbor):
			continue
		if role=="Operations" and model.layout.has(model.cell_id(neighbor)):
			return Vector2(step)
		if role!="Operations" and model.furniture_at(neighbor)>=0 and model.zone_at(neighbor)==model.zone_at(cell):
			return Vector2(step)
	return Vector2.ZERO

func draw_soc_display(p: Vector2,tile: Vector2) -> void:
	# Live values from the model, not decorative fabricated telemetry.
	if tile.x<27.0:
		return
	var w := tile.x*1.08
	var h := tile.x*0.44
	var pos := p-Vector2(w*0.5,tile.x*1.64)
	draw_rect(Rect2(pos-Vector2(2,2),Vector2(w+4,h+4)),Color("#182b3b"))
	draw_rect(Rect2(pos,Vector2(w,h)),Color("#123b50"))
	var values := [clampf(model.uptime/100.0,0.0,1.0),clampf(visual_utilization,0.0,1.0),clampf(visual_power_load,0.0,1.0)]
	for i in range(3):
		var y := pos.y+3.0+float(i)*h/3.0
		draw_rect(Rect2(Vector2(pos.x+3,y),Vector2(w-6,2)),Color("#36576a"))
		draw_rect(Rect2(Vector2(pos.x+3,y),Vector2((w-6)*float(values[i]),2)),Color("#78e4c2") if float(values[i])<0.92 or i==0 else Color("#ffb376"))
	draw_line(pos+Vector2(w*0.5,h),pos+Vector2(w*0.5,h+tile.x*0.17),Color("#879fa9"),2.0,false)

func draw_arch_entrance(a: Vector2,b: Vector2,h: Vector2,tile: Vector2) -> void:
	var l := a.lerp(b,0.05)
	var r := a.lerp(b,0.95)
	poly([l,r,r+h*0.92,l+h*0.92],Color("#213d52"))
	for i in range(2):
		var u := l.lerp(r,float(i)*0.5+0.04)
		var v := l.lerp(r,float(i)*0.5+0.46)
		poly([u+h*0.06,v+h*0.06,v+h*0.83,u+h*0.83],Color("#e4b974") if is_night() else Color("#83b3c7"))
		draw_line(u+h*0.70,v+h*0.53,Color("#edf3de80"),3.0,false)
		draw_line(u+h*0.31,v+h*0.31,Color("#d6dfd5"),2.0,false)
	draw_line(l+h*0.92,r+h*0.92,Color("#c8d8d7"),maxf(3.0,tile.x*0.08),false)

# Separate pools of local floor light, restricted to real facility tiles.
func draw_floor_light(cell: Vector2i,tile: Vector2,zone: String) -> void:
	var tint := Color("#507fa42c") if zone=="Server" else (Color("#36afbc27") if zone=="SOC" else Color("#f7ce7a25"))
	if is_night():
		tint.a *= 1.8
	draw_colored_polygon(tile_points(cell.x,cell.y),tint)
	if zone!="Server" and model.furniture_at(cell)>=0:
		var p := project_cell(cell.x+0.5,cell.y+0.5)
		glow_at(p,tile.x*1.1,Color(0.33,0.78,0.92,0.25) if zone=="SOC" else Color(1.0,0.76,0.41,0.22))

func draw_master_tray(a: Vector2,b: Vector2,tile: Vector2,live: bool) -> void:
	var width := maxf(4.0,tile.x*0.17)
	var normal := (b-a).normalized().orthogonal()*width*0.5
	var down := Vector2(0,maxf(2.0,tile.x*0.055))
	poly([a+normal,b+normal,b+normal+down,a+normal+down],Color("#775f3a") if live else Color("#354c60"))
	poly([a-normal,b-normal,b+normal,a+normal],Color("#283c49"))
	draw_line(a-normal,b-normal,Color("#e9bc61") if live else Color("#728a99"),2.0,false)
	draw_line(a+normal,b+normal,Color("#b88a42") if live else Color("#587280"),2.0,false)
	for j in range(1,5):
		var p := a.lerp(b,float(j)/5.0)
		draw_line(p-normal,p+normal,Color("#e7cd8a") if live else Color("#8b9ca4"),1.0,false)
	draw_line(a-normal*0.42,b-normal*0.42,Color("#4bb4e5") if live else Color("#546a77"),maxf(1.0,tile.x*0.038),true)
	draw_line(a+normal*0.42,b+normal*0.42,Color("#e9b45d") if live else Color("#546a77"),maxf(1.0,tile.x*0.038),true)

func draw_soc_wall_segment(cell: Vector2i,tile: Vector2) -> void:
	var idx: int = model.room_index(cell)
	if idx<0:
		return
	var rect: Rect2i = model.room_rect(model.rooms[idx])
	if cell.x!=rect.position.x:
		return
	# Continuous wall-mounted display; a segment per room cell, independent of desks.
	var a := project_cell(cell.x+0.04,cell.y+0.06)
	var b := project_cell(cell.x+0.04,cell.y+0.94)
	var h := Vector2(0,-tile.x*0.55)
	var base := Vector2(0,-tile.x*0.60)
	poly([a+base,b+base,b+base+h,a+base+h],Color("#102738"))
	var l := a.lerp(b,0.06)+base
	var r := a.lerp(b,0.94)+base
	poly([l+h*0.08,r+h*0.08,r+h*0.92,l+h*0.92],Color("#1b5068"))
	var value := clampf(model.uptime/100.0,0.0,1.0) if cell.y%3==0 else clampf(visual_utilization,0.0,1.0)
	for j in range(3):
		var yy := h*(0.22+float(j)*0.25)
		draw_line(l+yy,r+yy,Color("#477c8e"),1.0,false)
		draw_line(l+yy,l.lerp(r,value)+yy,Color("#75e4ce") if model.uptime>=85.0 else Color("#f28b80"),2.0,false)
	draw_line(a+base+h,b+base+h,Color("#9ac8cd"),2.0,false)
	draw_line(l+h*0.52,r+h*0.52,Color("#142c40"),2.0,false)
	var mid := l.lerp(r,0.50)
	draw_line(mid+h*0.08,mid+h*0.92,Color("#142c40"),2.0,false)

func master_prism(x: float,y: float,w: float,d: float,roof: Vector2,rise: float,top_color: Color,front_color: Color,side_color: Color) -> void:
	var a := project_cell(x,y)+roof
	var b := project_cell(x+w,y)+roof
	var c := project_cell(x+w,y+d)+roof
	var e := project_cell(x,y+d)+roof
	var up := Vector2(0,-rise)
	poly([e,c,c+up,e+up],front_color)
	poly([c,b,b+up,c+up],side_color)
	poly([a+up,b+up,c+up,e+up],top_color)
	draw_line(e+up,c+up,Color("#d1e1df"),2.0,false)
	draw_line(c+up,b+up,Color("#8eaebc"),2.0,false)

func draw_master_roof(n: int,tile: Vector2,roof: Vector2) -> void:
	# Decorative raised mechanical penthouse, ribs and access walkway.
	master_prism(0.25,0.25,1.35,minf(float(n)-1.0,3.0),roof,tile.x*0.36,Color("#9eb6c2"),Color("#617d8f"),Color("#425f75"))
	for i in range(2,n-1,2):
		var a := project_cell(i,0.2)+roof
		var b := project_cell(i,float(n)-0.2)+roof
		draw_line(a,b,Color("#233f51"),4.0,false)
		draw_line(a-Vector2(0,2),b-Vector2(0,2),Color("#98aeb2"),2.0,false)
	var walk_a := project_cell(0.25,float(n)-0.42)+roof
	var walk_b := project_cell(float(n)-0.25,float(n)-0.42)+roof
	draw_line(walk_a,walk_b,Color("#bca26a"),maxf(3.0,tile.x*0.12),false)

func draw_master_facade(n: int,tile: Vector2,h: Vector2) -> void:
	# Break the continuous glass ribbon with solid structural piers and a central portal.
	for i in range(0,n,3):
		var a := project_cell(i,float(n))
		var b := project_cell(minf(float(n),i+0.24),float(n))
		poly([a,b,b+h,a+h],Color("#40586d"))
		draw_line(a+h,b+h,Color("#a5bdc9"),2.0,false)
		var c := project_cell(float(n),i)
		var d := project_cell(float(n),minf(float(n),i+0.24))
		poly([c,d,d+h,c+h],Color("#344d64"))
		draw_line(c+h,d+h,Color("#8ca7b9"),2.0,false)
	var a := project_cell(float(n)*0.5-0.85,float(n))
	var b := project_cell(float(n)*0.5+0.85,float(n))
	var up := h*0.95
	draw_line(a,a+up,Color("#d0dcd9"),maxf(3.0,tile.x*0.14),false)
	draw_line(b,b+up,Color("#d0dcd9"),maxf(3.0,tile.x*0.14),false)
	draw_line(a+up,b+up,Color("#54778e"),maxf(4.0,tile.x*0.16),false)

# Illustrated glass panel on the exterior only. The cutaway retains transparent
# geometry, preserving visibility and exact room/door placement.
func draw_art_facade_feature(n: int,tile: Vector2) -> void:
	if n<5:
		return
	var p := project_cell(1.1,float(n))
	var side := tile.x*1.62
	var sprite := Rc12Art.world_sprite(Rc12Art.WORLD_FACADE)
	var rect := Rect2((p-Vector2(side*0.5,side*0.95)).round(),Vector2.ONE*side)
	draw_set_transform(p,0.0,Vector2(-1,1))
	draw_texture_rect(sprite,Rect2(rect.position-p,rect.size),false,Color("#fff0d2") if is_night() else Color.WHITE)
	draw_set_transform(Vector2.ZERO)

# Camera interpolation applies the same anchor-preserving projection used by the immediate API.
func queue_zoom(factor: float,anchor: Vector2) -> void:
	zoom_anchor = anchor
	zoom_goal = clampf((zoom_goal if zoom_goal>0.0 else zoom)*factor,0.65,2.5)

# Decorative campus apron: outside buildable grid; never adds collision or save state.
func draw_premium_grounds(n: int,tile: Vector2) -> void:
	var edge := float(n)+0.95
	var a := project_cell(-0.25,float(n)+0.27)
	var b := project_cell(float(n)+0.27,float(n)+0.27)
	var c := project_cell(float(n)+0.27,edge)
	var d := project_cell(-0.25,edge)
	poly([a,b,c,d],Color("#415361"))
	var e := project_cell(edge,-0.25)
	var f := project_cell(edge,edge)
	poly([project_cell(float(n)+0.27,-0.25),e,f,c],Color("#405260"))
	for i in range(n):
		var lane := project_cell(float(i)+0.5,float(n)+0.70)
		draw_line(lane-Vector2(tile.x*0.20,tile.y*0.20),lane+Vector2(tile.x*0.20,tile.y*0.20),Color("#e9cb89"),2.0,false)
		if i%2==0:
			var parking := project_cell(float(n)+0.63,float(i)+0.5)
			draw_line(parking-Vector2(tile.x*0.25,-tile.y*0.25),parking+Vector2(tile.x*0.25,-tile.y*0.25),Color("#b0c3ca"),1.5,false)
			if i%4==0:
				master_prism(float(n)+0.36,float(i)+0.15,0.45,0.68,Vector2.ZERO,tile.x*0.12,Color("#d3dce0"),Color("#6c8b9a"),Color("#426478"))
			else:
				draw_plant(parking,tile.x*0.55)
	var entry := project_cell(float(n)*0.5,float(n)+0.62)
	for i in range(4):
		var mark := entry+Vector2(float(i-2)*tile.x*0.12,float(i-2)*tile.y*0.12)
		draw_line(mark-Vector2(tile.x*0.13,-tile.y*0.13),mark+Vector2(tile.x*0.13,-tile.y*0.13),Color("#d7ddd8"),2.0,false)
	master_prism(float(n)+0.34,float(n)-1.0,0.48,0.68,Vector2.ZERO,tile.x*0.42,Color("#9ba8a8"),Color("#617783"),Color("#3e5364"))

func draw_premium_roof(n: int,tile: Vector2,roof: Vector2) -> void:
	for i in range(2,n-1,3):
		var p := project_cell(float(i)+0.38,float(n)-0.92)+roof
		var side := tile.x*1.46
		draw_texture_rect(Rc12Art.world_sprite(Rc12Art.WORLD_HVAC),Rect2((p-Vector2(side*0.5,side*0.95)).round(),Vector2.ONE*side),false)

func draw_premium_facade(n: int,tile: Vector2,h: Vector2) -> void:
	var lobby_p := project_cell(float(n)*0.5,float(n)+0.08)
	var lobby_side := tile.x*1.60
	draw_texture_rect(Rc12Art.world_sprite(Rc12Art.WORLD_LOBBY),Rect2((lobby_p-Vector2(lobby_side*0.5,lobby_side*0.95)).round(),Vector2.ONE*lobby_side),false)
	for i in range(n):
		var a := project_cell(float(i)+0.08,float(n))
		var b := project_cell(float(i)+0.92,float(n))
		var top := h*0.91
		var bottom := h*0.78
		poly([a+top,b+top,b+bottom,a+bottom],Color("#567687"))
		draw_line(a+top,b+top,Color("#b5d1d5"),2.0,false)
		if i%2==0:
			var p := a.lerp(b,0.5)+h*0.68
			draw_circle(p,maxf(1.0,tile.x*0.035),Color("#fff1c4"))
			if is_night():
				glow_at(p,tile.x*0.72,Color(1.0,0.78,0.47,0.55))

# Project a flat raster material onto the existing scalable wall geometry.
func draw_material_wall(a: Vector2,b: Vector2,up: Vector2,tint: Color) -> void:
	draw_polygon(PackedVector2Array([a,b,b+up,a+up]),PackedColorArray([tint,tint,tint,tint]),PackedVector2Array([Vector2(0,1),Vector2(1,1),Vector2(1,0),Vector2(0,0)]),Rc13Art.WALL)

func draw_disaster_effects() -> void:
	var tile: Vector2 = _frame_tile if _drawing_projection else tile_size()
	if model.incident=="Power outage":
		draw_rect(Rect2(Vector2.ZERO,size),Color(0.02,0.07,0.15,0.40 if visual_power<0.99 else 0.20))
		for id in model.layout:
			if model.layout[id] in ["generator","ups"]:
				var cell: Vector2i = model.parse_cell(id)
				var p: Vector2 = project_cell(cell.x+0.5,cell.y+0.5)-Vector2(0,tile.x*0.65)
				glow_at(p,tile.x*1.4,Color(1.0,0.55,0.10,0.6+0.2*sin(phase*6.0)))
	elif model.incident in ["Ransomware","Data breach"]:
		for id in model.infected:
			var cell: Vector2i = model.parse_cell(id)
			var p: Vector2 = project_cell(cell.x+0.5,cell.y+0.5)
			glow_at(p-Vector2(0,tile.x*0.50),tile.x*1.5,Color(1.0,0.08,0.22,0.5))
			for i in range(1 if graphics_quality==0 else 5):
				var age: float = fposmod(phase*0.8+i*0.2,1.0)
				draw_rect(Rect2(p+Vector2(sin(i*2.3+phase)*tile.x*0.3,-age*tile.x*1.4),Vector2(3,3)),Color(1.0,0.30,0.35,1.0-age))
	elif model.incident in ["Traffic surge","DDoS"]:
		for id in model.layout:
			if model.layout[id]=="network":
				var cell: Vector2i = model.parse_cell(id)
				var p: Vector2 = project_cell(cell.x+0.5,cell.y+0.5)
				for i in range(1 if graphics_quality==0 else 3):
					var age: float = fposmod(phase*1.3+i/3.0,1.0)
					draw_arc(p,tile.x*(0.3+age),0,TAU,32,Color(1.0,0.35,0.13,(1.0-age)*0.85),2.0,true)

# All scenery is outside the playable grid and cannot affect placement or pathfinding.
func draw_world_district(n: int,tile: Vector2) -> void:
	var district: Array = WorldExperience.profile(model.scenario_id)
	var accent := Color(district[1])
	var ground := Color(district[2])
	var tier: int = WorldExperience.campus_tier(n)
	var edge: float = float(n)+0.94
	poly([project_cell(-0.95,-0.95),project_cell(edge,-0.95),project_cell(edge,edge),project_cell(-0.95,edge)],ground.darkened(0.35))
	for i in range(n):
		var a := project_cell(float(i)+0.13,-0.63)
		var b := project_cell(float(i)+0.87,-0.63)
		draw_line(a,b,Color(accent.r,accent.g,accent.b,0.62),maxf(1.0,tile.x*0.045),true)
		var p := project_cell(-0.63,float(i)+0.5)
		if i%2==0:
			draw_circle(p,tile.x*0.16,ground.lightened(0.20))
			draw_circle(p-Vector2(0,tile.y*0.12),tile.x*0.11,accent.darkened(0.35))
		if tier>=1 and i%3==0:
			var q := project_cell(float(i)+0.5,-0.64)
			draw_line(q,q-Vector2(0,tile.x*0.43),Color("#283d48"),maxf(1.0,tile.x*0.06),true)
			draw_circle(q-Vector2(0,tile.x*0.43),maxf(2.0,tile.x*0.06),accent)
			if is_night():
				glow_at(q-Vector2(0,tile.x*0.43),tile.x*0.75,Color(accent.r,accent.g,accent.b,0.48))
		if tier>=2 and i%3==1:
			var q := project_cell(float(i)+0.5,float(n)+0.55)
			draw_line(q-Vector2(tile.x*0.25,0),q+Vector2(tile.x*0.25,0),accent,maxf(1.0,tile.x*0.045),true)
	# Architecture motifs are scenery, not additional equipment or spendable facilities.
	var id: String = WorldExperience.profile_id(model.scenario_id)
	var base_color := ground.lightened(0.12)
	match id:
		"c1":
			for i in range(2):
				master_prism(-0.83,0.45+float(i)*0.58,0.40,0.49,Vector2.ZERO,tile.x*0.20,accent,base_color,ground.darkened(0.15))
		"c2":
			for i in range(3):
				master_prism(float(i)*0.72+0.15,-0.84,0.60,0.42,Vector2.ZERO,tile.x*(0.43+float(i)*0.15),accent.darkened(0.20),base_color,ground.darkened(0.20))
		"c3":
			for i in range(3):
				var p := project_cell(-0.64,0.65+float(i)*0.75)
				draw_line(p,p-Vector2(0,tile.x*0.64),accent.darkened(0.20),maxf(2.0,tile.x*0.08),true)
				draw_arc(p-Vector2(0,tile.x*0.64),tile.x*0.13,0,TAU,16,accent,2.0,true)
		"c4":
			for i in range(n):
				var a := project_cell(float(i),-0.86)
				var b := project_cell(float(i)+0.8,-0.86)
				var h := Vector2(0,-tile.x*0.22)
				draw_line(a,a+h,accent,2.0,true)
				draw_line(a+h,b+h,accent.darkened(0.10),1.5,true)
		"c5":
			for i in range(3):
				var p := project_cell(float(i)+0.45,-0.66)
				poly([p+Vector2(-tile.x*0.18,0),p+Vector2(0,-tile.y*0.20),p+Vector2(tile.x*0.18,-tile.x*0.25),p+Vector2(0,-tile.x*0.25+tile.y*0.20)],Color("#438f9a"))
				draw_line(p+Vector2(-tile.x*0.18,0),p+Vector2(tile.x*0.18,-tile.x*0.25),accent,1.5,true)
		"c6":
			for i in range(3):
				master_prism(float(i)*0.72+0.20,-0.84,0.56,0.42,Vector2.ZERO,tile.x*0.70,accent.darkened(0.35),base_color,ground.darkened(0.18))
	# Distinct color-coded campus paving and service apron.
	if id in ["c3","c5","c6"]:
		for i in range(mini(n,4)):
			var p := project_cell(float(n)+0.55,float(i)+0.5)
			poly([p-Vector2(tile.x*0.16,0),p-Vector2(0,tile.y*0.16),p+Vector2(tile.x*0.16,0),p+Vector2(0,tile.y*0.16)],accent.darkened(0.25))

func draw_operating_device(p: Vector2,tile: Vector2,key: String,id: String,orientation: int) -> void:
	if tile.x<18.0:
		return
	var state: int = int(visual_states.get(id,0))
	var tint: Color = WorldExperience.state_color(state)
	var sign_x: float = 1.0 if orientation==0 else -1.0
	var target: Rect2=industrial_target(p,key,tile)
	var lamp := target.position+target.size*Vector2(0.79,0.43)
	if orientation==1:
		lamp.x=2.0*p.x-lamp.x
	var alpha: float = 0.9 if state==0 else 0.60+0.40*absf(sin(phase*(7.0 if state>=2 else 2.5)+p.x*0.03))
	draw_circle(lamp,maxf(1.0,tile.x*0.026),Color(tint.r,tint.g,tint.b,alpha))
	if state>=2 and graphics_quality>0 and tile.x>=28.0:
		var alert_pos:=lamp+Vector2(-sign_x*tile.x*0.18,0)
		draw_rect(Rect2(alert_pos-Vector2(4,2),Vector2(8,4)),Color("#203b49"))
		draw_rect(Rect2(alert_pos-Vector2(3,1),Vector2(6,2)),Color(tint.r,tint.g,tint.b,0.5+0.5*absf(sin(phase*5.0))))
	if key in ["cooler","liquid"] and state!=0 and graphics_quality>0:
		var hub := target.position+target.size*Vector2(0.76,0.53)
		if orientation==1:
			hub.x=2.0*p.x-hub.x
		var radius := tile.x*0.11
		for blade in range(3):
			var angle := phase*8.0+float(blade)*TAU/3.0
			draw_line(hub,hub+Vector2(cos(angle),sin(angle)*0.60)*radius,Color(0.57,0.92,1.0,0.8),maxf(1.0,tile.x*0.035),true)
	elif key=="generator" and state==3 and graphics_quality>0:
		for i in range(3):
			var age := fposmod(phase*0.7+float(i)/3.0,1.0)
			var exhaust := p+Vector2(sign_x*tile.x*0.20+sin(age*3.0)*tile.x*0.12,-tile.x*(0.64+age*0.6))
			draw_circle(exhaust,tile.x*(0.05+age*0.10),Color(0.75,0.80,0.82,(1.0-age)*0.28))
	elif key in ["server","gpu","database","storage"] and state!=0:
		var bars: int = clampi(ceili(visual_utilization*4.0),1,4)
		for i in range(bars):
			draw_rect(Rect2(p+Vector2(sign_x*tile.x*0.17-2.0,-tile.x*(0.22+float(i)*0.08)),Vector2(maxf(2.0,tile.x*0.09),maxf(1.0,tile.x*0.025))),Color(tint.r,tint.g,tint.b,0.55+0.40*absf(sin(phase*3.0+i))))

func draw_service_grate(cell: Vector2i,tile: Vector2) -> void:
	var a:=project_cell(cell.x+0.24,cell.y+0.24)
	var b:=project_cell(cell.x+0.76,cell.y+0.24)
	var c:=project_cell(cell.x+0.76,cell.y+0.76)
	var d:=project_cell(cell.x+0.24,cell.y+0.76)
	poly([a,b,c,d],Color("#506d7880"))
	for i in range(1,5):
		var fraction:=float(i)/5.0
		draw_line(a.lerp(d,fraction),b.lerp(c,fraction),Color("#b4c9ca"),maxf(1.0,tile.x*0.023),true)

func draw_operations_roof(n: int,tile: Vector2,h: Vector2) -> void:
	# Visible architectural growth, derived from actual installed utilities.
	var tier: int=WorldExperience.campus_tier(n)
	if tier==0:
		return
	var entries: Array=[]
	if int(model.equipment.cooler)+int(model.equipment.liquid)>0:
		entries.append([1,Vector2(float(n)-1.4,1.1)])
	if tier>=2:
		entries.append([0,Vector2(float(n)-1.4,float(n)-2.2)])
		if int(model.equipment.generator)+int(model.equipment.ups)>0:
			entries.append([2,Vector2(float(n)-3.0,float(n)-1.4)])
	for entry in entries:
		var cell: Vector2=entry[1]
		var p:=project_cell(cell.x,cell.y)+h
		var side: float=tile.x*1.85
		draw_texture_rect_region(OPERATIONS_ART,Rect2(p-Vector2(side*0.5,side*0.78),Vector2.ONE*side),Rect2(int(entry[0])*128,0,128,128))

func select_row(role: String,count: int,face: int) -> void:
	cancel_selection()
	exterior=false
	heat_view=false
	design_overlay=1
	row_role=role
	row_length=clampi(count,2,6)
	row_face=clampi(face,0,3)
	message="Choose row start. Green rack tiles require access on both sides."
	changed.emit()

func draw_design_cell(cell: Vector2i,points: PackedVector2Array,font: Font) -> void:
	var id: String=model.cell_id(cell)
	var row: Dictionary=design_frame.cells.get(id,{})
	if design_overlay==1:
		var aisle: int=int(design_frame.aisles.get(id,0))
		if aisle>0:
			var tint: Color=[Color.TRANSPARENT,Color("#63bbde80"),Color("#e9a05e80"),Color("#e4838080")][aisle]
			draw_colored_polygon(points,tint)
			if tile_size().x>=27:
				var p:=project_cell(cell.x+0.5,cell.y+0.5)
				draw_string(font,p-Vector2(7,-4),["","C","H","!"][aisle],HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("#24323a"))
		if not row.is_empty() and not row.access:
			draw_colored_polygon(points,Color("#e8837077"))
	elif not row.is_empty():
		var tint: Color=Color("#67d0b577")
		if design_overlay==2:
			# Global power supply, not a simulated individual PDU circuit.
			tint=Color("#ec8a7277") if visual_power<0.99 else Color("#8ecca577")
		elif design_overlay==3:
			tint=Color("#6fd6b977") if row.dual else (Color("#e5c27677") if row.served else Color("#e87e7777"))
		else:
			tint=Color("#e87e7777") if not row.served or not row.access or visual_thermal<0.99 or visual_power<0.99 else (Color("#6fd6b977") if row.dual else Color("#e5c27677"))
		draw_colored_polygon(points,tint)

func topology_box(rect: Rect2,caption: String,details: String,tint: Color,font: Font) -> void:
	draw_rect(rect,Color("#24343e"))
	draw_rect(rect,tint,false,2.0)
	draw_string(font,rect.position+Vector2(9,20),caption,HORIZONTAL_ALIGNMENT_LEFT,rect.size.x-14,15,tint)
	draw_string(font,rect.position+Vector2(9,40),details,HORIZONTAL_ALIGNMENT_LEFT,rect.size.x-14,12,Color("#dce8e8"))

func draw_topology(font: Font) -> void:
	var m: Dictionary=design_frame
	var w: float=size.x
	var h: float=size.y
	draw_rect(Rect2(Vector2.ZERO,size),Color("#18252e"))
	draw_string(font,Vector2(16,25),L10N.phrase("Infrastructure topology",locale),HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("#d8e4e5"))
	var cx: float=w*0.5
	var cw: float=minf(240.0,w*0.60)
	var top:=Rect2(cx-cw*0.5,46,cw,52)
	var middle:=Rect2(cx-cw*0.5,124,cw,52)
	topology_box(top,L10N.phrase("Backbone / uplinks",locale),"%d available devices" % int(m.cores),Color("#8fc5df"),font)
	topology_box(middle,L10N.phrase("ToR switches",locale),"%d available devices" % int(m.switches),Color("#81c8b8"),font)
	if int(m.tor_links)>0:
		draw_line(Vector2(cx,98),Vector2(cx,124),Color("#8fc5df"),3.0,true)
	var box_w: float=(w-42.0)/3.0
	var step_y: float=maxf(66.0,minf(100.0,(h-205.0)*0.48))
	for i in range(6):
		var role: String=model.design.FARMS[i]
		var row: Dictionary=m.farms[role]
		var rect:=Rect2(12.0+(i%3)*(box_w+9.0),202.0+floori(i/3.0)*step_y,box_w,56.0)
		var tint: Color=Color("#70818b") if int(row.total)==0 else (Color("#81c8b8") if int(row.dual)==int(row.total) else Color("#d6b678"))
		topology_box(rect,role+" Farm","%d/%d online · %d dual" % [int(row.online),int(row.total),int(row.dual)],tint,font)
	draw_string(font,Vector2(14,h-30),L10N.phrase("Logical summary: actual linked racks and uplinks",locale),HORIZONTAL_ALIGNMENT_LEFT,w-26,12,Color("#a9bfc6"))
	draw_string(font,Vector2(14,h-12),"%d/%d served · %d dual ToR · %d direct" % [int(m.served),int(m.racks),int(m.dual),int(m.direct)],HORIZONTAL_ALIGNMENT_LEFT,w-26,12,Color("#a9bfc6"))

# Atlas geometry is measured from the actual 256px SVG cabinet footprint.
# Ground anchor is the centroid of the four bottom corners, NOT the nearest vertex.
static func industrial_anchor(key: String) -> Vector2:
	return Vector2(149,201.5) if key in ["ups","generator","cooler","liquid"] else Vector2(137,204.5)

static func industrial_side(key: String,tile: Vector2) -> float:
	return tile.x*(2.05 if key in ["ups","generator","cooler","liquid"] else 2.45)

static func industrial_target(p: Vector2,key: String,tile: Vector2) -> Rect2:
	var side: float=industrial_side(key,tile)
	return Rect2(p-industrial_anchor(key)*(side/256.0),Vector2.ONE*side)

static func industrial_footprint(p: Vector2,key: String,tile: Vector2,orientation: int=0) -> PackedVector2Array:
	var source: Array=[Vector2(58,212),Vector2(128,247),Vector2(240,191),Vector2(170,156)] if key in ["ups","generator","cooler","liquid"] else [Vector2(52,209),Vector2(128,247),Vector2(222,200),Vector2(146,162)]
	var result:=PackedVector2Array()
	var scale_value: float=industrial_side(key,tile)/256.0
	for corner in source:
		var offset: Vector2=(corner-industrial_anchor(key))*scale_value
		if orientation==1:
			offset.x=-offset.x
		result.append(p+offset)
	return result

func draw_installation_base(cell: Vector2i,tile: Vector2,key: String,orientation: int) -> void:
	var p:=project_cell(cell.x+0.5,cell.y+0.5)
	var footprint: PackedVector2Array=industrial_footprint(p,key,tile,orientation)
	var shadow:=PackedVector2Array()
	var mount:=PackedVector2Array()
	for point in footprint:
		shadow.append(p+(point-p)*1.10+Vector2(0,tile.y*0.035))
		mount.append(p+(point-p)*1.055)
	draw_colored_polygon(shadow,Color("#172832b5"))
	draw_colored_polygon(mount,Color("#53636b"))
	var outline:=mount.duplicate()
	outline.append(mount[0])
	draw_polyline(outline,Color("#a4b0b3"),maxf(1.0,tile.x*0.025),true)
	draw_colored_polygon(footprint,Color("#13212a"))
	if tile.x>=24:
		for corner in mount:
			draw_circle(corner,maxf(1.0,tile.x*0.025),Color("#c2ccca"))
	# Two visible front edges are directly under the asset plinth.
	draw_line(mount[0],mount[1],Color("#152731"),maxf(1.0,tile.x*0.034),true)
	draw_line(mount[1],mount[2],Color("#152731"),maxf(1.0,tile.x*0.034),true)

func draw_industrial_aisle(cell: Vector2i,tile: Vector2,kind: int) -> void:
	var p:=project_cell(cell.x+0.5,cell.y+0.5)
	var a:=project_cell(cell.x+0.08,cell.y+0.08)
	var b:=project_cell(cell.x+0.92,cell.y+0.08)
	var c:=project_cell(cell.x+0.92,cell.y+0.92)
	var d:=project_cell(cell.x+0.08,cell.y+0.92)
	var cold: bool=kind==1
	var trim: Color=Color("#499dc1") if cold else Color("#d18a53")
	if cold:
		poly([a,b,c,d],Color("#526c78"))
		var edge:=PackedVector2Array([a,b,c,d,a])
		draw_polyline(edge,Color("#b2c5c8"),maxf(1.0,tile.x*0.025),true)
		if tile.x>=23:
			for i in range(1,8):
				for j in range(1,6):
					var hole: Vector2=a.lerp(b,float(i)/8.0).lerp(d.lerp(c,float(i)/8.0),float(j)/6.0)
					draw_line(hole-Vector2(tile.x*0.022,0),hole+Vector2(tile.x*0.022,0),Color("#233940"),maxf(1.0,tile.x*0.022),true)
	else:
		poly([a,b,c,d],Color("#c77d4a30"))
	draw_line(a,b,trim,maxf(1.0,tile.x*0.045),true)
	draw_line(d,c,trim,maxf(1.0,tile.x*0.045),true)
	if design_overlay==1 and tile.x>=25:
		var font:=get_theme_default_font()
		draw_string_outline(font,p+Vector2(-5,4),"C" if cold else "H",HORIZONTAL_ALIGNMENT_LEFT,-1,13,3,Color("#24343e"))
		draw_string(font,p+Vector2(-5,4),"C" if cold else "H",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#e8f7fa") if cold else Color("#ffe4be"))

# Visitors are presentation-only avatars; never added to paid staff or contracts.
func visitor_portrait(retailer: bool) -> AtlasTexture:
	var index: int=2 if retailer else 1
	if not visitor_cache.has(index):
		var art:=AtlasTexture.new()
		art.atlas=Rc13Art.STAFF
		art.region=Rc13Art.worker_region(index,false,0)
		visitor_cache[index]=art
	return visitor_cache[index]

func animate_new_equipment(before: Dictionary) -> void:
	living_model=model.get_instance_id()
	for id in model.layout:
		if not before.has(id):
			var cell: Vector2i=model.parse_cell(str(id))
			construction_pulses.append({"cell":cell,"start":phase})
			delivery_pulses.append({"cell":cell,"start":phase})
	queue_redraw()

func draw_delivery(delivery: Dictionary,tile: Vector2,font: Font) -> void:
	var age: float=clampf((phase-float(delivery.start))/1.4,0.0,1.0)
	var cell: Vector2i=delivery.cell
	var p: Vector2=project_cell(cell.x+0.5,cell.y+0.5)
	var h: float=tile.x*0.65*(1.0-age)
	var box_pos: Vector2=p-Vector2(0,h+tile.x*0.38)
	var half: float=tile.x*0.13
	var alpha: float=1.0-age
	var top:=box_pos-Vector2(0,half*0.9)
	var left:=box_pos-Vector2(half,0)
	var right:=box_pos+Vector2(half,0)
	var bottom:=box_pos+Vector2(0,half*0.65)
	var height:=Vector2(0,half*0.9)
	poly([top,right,bottom,left],Color(0.94,0.79,0.49,alpha))
	poly([left,bottom,bottom+height,left+height],Color(0.72,0.46,0.22,alpha))
	poly([bottom,right,right+height,bottom+height],Color(0.85,0.60,0.30,alpha))
	draw_line(top.lerp(left,0.5),right.lerp(bottom,0.5),Color(1,0.92,0.70,alpha),2.0)
	for i in range(6):
		var angle: float=float(i)*TAU/6.0
		var spark: Vector2=p+Vector2(cos(angle),sin(angle)*0.45)*tile.x*age*0.6
		draw_circle(spark,maxf(1.0,3.0*(1.0-age)),Color(0.65,1,0.76,1.0-age))

func draw_customer_visitor(n: int,tile: Vector2,font: Font) -> void:
	var age: float=clampf((phase-visitor_since)/1.5,0.0,1.0)
	var pos: Vector2=project_cell(float(n)-0.55,float(n)+0.45-age*0.25)
	var side: float=tile.x*1.35
	var rect:=Rect2(pos-Vector2(side*0.5,side*0.95),Vector2.ONE*side)
	draw_soft_shadow(pos,tile.x*0.24,tile.y*0.18)
	draw_texture_rect_region(Rc13Art.STAFF,rect,Rc13Art.worker_region(2 if model.startup.stage==5 else 1,false,floori(phase*8.0)%4 if age<1.0 else 0))
	var bubble: Vector2=pos-Vector2(0,side*0.90+9.0+sin(phase*3.0)*2.0)
	draw_circle(bubble,13.0,Color("#f8df98"))
	draw_circle(bubble,11.0,Color("#39594c"))
	draw_string(font,bubble-Vector2(4,-5),"!",HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("#fff2b9"))

func draw_living_grounds(n: int,tile: Vector2) -> void:
	var edge: float=float(n)+0.95
	var grass: Color=Color("#3b625a") if is_night() else Color("#759b77")
	poly([project_cell(-0.95,-0.95),project_cell(edge,-0.95),project_cell(edge,edge),project_cell(-0.95,edge)],grass)
	var road: Color=Color("#394b53") if is_night() else Color("#58666b")
	poly([project_cell(-0.30,edge-0.52),project_cell(edge,edge-0.52),project_cell(edge,edge),project_cell(-0.30,edge)],road)
	for i in range(n):
		var a: Vector2=project_cell(float(i)+0.15,edge-0.24)
		var b: Vector2=project_cell(float(i)+0.65,edge-0.24)
		draw_line(a,b,Color("#e3d4a2"),maxf(1.0,tile.x*0.035))
		if i%2==0:
			draw_plant(project_cell(float(i)+0.5,-0.65),tile.x*0.55)

func select_furniture(choice: int) -> void:
	cancel_selection()
	exterior=false
	furnishing_choice=choice
	message="Choose a compatible furnished slot and check your funds."
	changed.emit()

static func furniture_art(choice: int) -> AtlasTexture:
	var art:=AtlasTexture.new()
	art.atlas=Rc13Art.WORLD
	art.region=Rc13Art.world_region(Rc13Art.furniture_index(choice,0))
	return art

static func tier_tint(tier: int) -> Color:
	return Color.WHITE if tier<=1 else Color.WHITE.lerp(Color(EQUIPMENT_LEVELS.COLORS[clampi(tier,1,5)-1]),0.32)

func start_celebration() -> void:
	celebration_start=phase
	queue_redraw()

func draw_celebration_particles() -> void:
	var age: float=phase-celebration_start
	if age<0.0 or age>2.2 or graphics_quality==0:
		return
	var colors: Array[Color]=[Color("#ffdd83"),Color("#90e7b8"),Color("#8cdef2"),Color("#fff2cc")]
	for i in range(22):
		var angle: float=float(i)*2.39996
		var velocity:=Vector2(cos(angle)*110.0,sin(angle)*45.0-65.0)
		var point: Vector2=Vector2(size.x*0.5,95)+velocity*age+Vector2(0,age*age*48.0)
		var tint: Color=colors[i%colors.size()]
		tint.a=clampf((2.2-age)*1.3,0.0,1.0)
		draw_line(point,point+Vector2(cos(angle+age*4.0),sin(angle+age*4.0))*6.0,tint,2.5,true)
