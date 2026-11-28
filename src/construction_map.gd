extends Control

signal changed
signal built
signal inspected(cell: Vector2i)
const CITY_ART = preload("res://assets/art/rc4_city.svg")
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
var moving := false
var rotating := false
const INTERIOR_ART = preload("res://assets/art/rc3_interior.svg")
var wiring := false
var isolating := false
var heat_view := false
var zone_mode: String = ""
var room_mode: String = ""
var walls_visible := true
const ZONE_COLORS = {"SOC":Color("#b8bce8"),"Office":Color("#b8dce9"),"Break":Color("#f4d6a6")}
var source := Vector2i(-1, -1)
var hover := Vector2i(-1, -1)
var message: String = "Select equipment, then click an empty tile."
const STUDIO_ART = preload("res://assets/art/rc2_equipment.svg")
const STUDIO_KEYS = ["server","database","cache","network","firewall","ddos","backup","security","router","switch","balancer","ups","generator","cooler","ids","ips","siem"]
const ART = preload("res://assets/art/equipment.svg")
const CYBER_ART = preload("res://assets/art/cyber.svg")
const CYBER_KEYS = ["ids","ips","siem"]
const EXTRA_ART = preload("res://assets/art/infrastructure.svg")
const EXTRA_KEYS = ["router","switch","balancer","ups","generator","cooler"]
const ART_KEYS = ["server", "database", "cache", "network", "firewall", "ddos", "backup", "security"]
var floating_effects: Array = []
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
	mouse_filter = Control.MOUSE_FILTER_STOP

func _process(delta: float) -> void:
	phase += delta
	if model!=null:
		navigation.advance(model,delta)
		var identity: int = model.get_instance_id()
		if identity!=previous_model:
			previous_model = identity
			previous_incident = model.incident
			recovery_until = 0.0
		elif model.incident!=previous_incident:
			if model.incident=="None":
				recovery_until = phase+3.0
			previous_incident = model.incident
	for i in range(floating_effects.size()-1, -1, -1):
		if phase - float(floating_effects[i].start) > 1.6:
			floating_effects.remove_at(i)
	queue_redraw()

static func equipment_art(key: String) -> AtlasTexture:
	var idx: int = maxi(0,STUDIO_KEYS.find(key))
	var texture := AtlasTexture.new()
	texture.atlas = STUDIO_ART
	texture.region = Rect2((idx % 5)*384,floori(idx/5.0)*384,384,384)
	return texture

func show_effect(cell: Vector2i, caption: String, color: Color) -> void:
	floating_effects.append({"cell": cell, "caption": caption, "color": color, "start": phase})

func show_profit(amount: int) -> void:
	if amount > 0:
		show_effect(Vector2i(model.grid_size-1, model.grid_size-1), "+$%d" % amount, Color("#12875b"))

func reset_camera() -> void:
	zoom = 1.0
	pan = Vector2.ZERO
	queue_redraw()

func select_build(key: String) -> void:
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
	var half_width := minf((size.x - 76.0) / (2.0 * n), (size.y - 38.0) / (n * 0.78 + 1.35)) * zoom
	return Vector2(maxf(12.0, half_width), maxf(4.68, half_width * 0.39))

func origin() -> Vector2:
	var tile := tile_size()
	return Vector2(size.x * 0.5, (size.y - float(model.grid_size) * tile.y * 2.0) * 0.5 + tile.x * 0.38) + pan

func project_cell(x: float, y: float) -> Vector2:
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
			pan += event.relative
			hover = cell_at(event.position)
		queue_redraw()
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom = clampf(zoom * (1.12 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 0.89), 0.65, 2.5)
			accept_event()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			cancel_selection()
			accept_event()
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if exterior:
				accept_event()
				return
			var cell := cell_at(event.position)
			if model.valid_cell(cell):
				var occupied: bool = model.layout.has(model.cell_id(cell))
				if rotating:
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
						show_effect(cell, "BUILT!", Color("#12875b"))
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
	draw_landscape()
	if model == null:
		return
	var n: int = model.grid_size
	var tile := tile_size()
	var font := get_theme_default_font()
	draw_city_lot(n,tile)
	if exterior:
		draw_exterior(n,tile)
		draw_lighting(n,tile)
		draw_scene_caption(font,n)
		draw_incident_banner(font)
		return
	draw_room(n, tile)
	for i in range(n):
		for j in range(n):
			var points := tile_points(i,j)
			var color := Color("#d4e2e5") if (i+j)%2 == 0 else Color("#c6d7da")
			if i == n-1 or j == n-1:
				color = Color("#c0dfd6")
			var zone: String = model.zone_at(Vector2i(i,j))
			if ZONE_COLORS.has(zone):
				color = ZONE_COLORS[zone].lightened(0.10 if (i+j)%2==0 else 0.0)
			draw_colored_polygon(points, color)
			if heat_view:
				var heat: float = clampf((model.temperature()-24.0)/16.0,0.0,1.0)
				draw_colored_polygon(points,Color(0.98,0.36,0.20,heat*0.55) if heat>0.0 else Color("#64dcce35"))
			var outline := points.duplicate()
			outline.append(points[0])
			draw_polyline(outline, Color("#a9bec5"), 1.0, true)
			draw_line(points[0]+Vector2(0,2),points[1]+Vector2(-2,2),Color("#ffffffa0"),1.5,true)
			draw_line(points[2]-Vector2(0,1),points[3]+Vector2(2,0),Color("#607f9128"),2.0,true)
			if (i+j)%2 == 0:
				var corner := points[0].lerp(points[2],0.17)
				draw_circle(corner,1.2,Color("#9cb3bb"))
				var edge_mid := points[0].lerp(points[1],0.5)
				draw_line(edge_mid,edge_mid+Vector2(0,3),Color("#718f9a66"),1.0,true)
			if i == n-1 or j == n-1:
				draw_line(points[1].lerp(points[0],0.12), points[2].lerp(points[3],0.12), Color("#f9ffef"), 2.0, true)
			var cell := Vector2i(i,j)
			if cell == hover or cell == source:
				var available: bool = not model.layout.has(model.cell_id(cell))
				var tint := Color("#52e5af55") if available or moving or wiring or isolating or rotating or not zone_mode.is_empty() else Color("#ff687c55")
				draw_colored_polygon(points, tint)
				draw_polyline(outline, Color("#73d8c3"), 2.0, true)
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
	var active: Dictionary = model.active_network()
	for edge in model.links:
		var from_cell: Vector2i = model.parse_cell(edge[0])
		var to_cell: Vector2i = model.parse_cell(edge[1])
		var start := project_cell(from_cell.x+0.5,from_cell.y+0.5)
		var finish := project_cell(to_cell.x+0.5,to_cell.y+0.5)
		var mid := project_cell(to_cell.x+0.5,from_cell.y+0.5)
		var route := PackedVector2Array([start,mid,finish])
		var live: bool = active.has(edge[0]) and active.has(edge[1]) and model.power_factor()>0.0
		var cable_color := Color("#2da9b1") if live else Color("#94a5ae")
		draw_polyline(route,Color("#ffffff"),5.0,true)
		draw_polyline(route,cable_color,2.5,true)
		if live:
			var t := fposmod(phase*0.7+float(from_cell.x)*0.1,1.0)
			var packet := start.lerp(mid,t*2.0) if t<0.5 else mid.lerp(finish,(t-0.5)*2.0)
			draw_circle(packet,5.0,Color("#ffffffb0"))
			draw_circle(packet,3.0,Color("#ef687e") if model.incident=="DDoS" else Color("#12c3bb"))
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
			if model.layout.has(id):
				draw_rack(project_cell(x+0.5,y+0.5), str(model.layout[id]), tile, x+y,model.rotation_at(Vector2i(x,y)))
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
				draw_zone_detail(project_cell(x+0.5,y+0.5),tile,model.furniture_at(Vector2i(x,y)))
			if walls_visible:
				draw_room_edges(Vector2i(x,y),tile,true)
			for agent in navigation.agents:
			var pos: Vector2 = navigation.position(agent)
			if floori(pos.x+pos.y+0.5)==depth:
				draw_staff(project_cell(pos.x+0.5,pos.y+0.5),tile,int(agent.index),bool(agent.working),agent.cell!=agent.next)

	draw_sleeping_cat(project_cell(float(n)-0.5,float(n)+0.26),tile.x)
	if model.valid_cell(hover) and not selected.is_empty() and not model.layout.has(model.cell_id(hover)):
		var p := project_cell(hover.x+0.5,hover.y+0.5)
		var ghost_size := tile.x*1.95
		var ghost := equipment_art(selected)
		draw_texture_rect(ghost,Rect2(p-Vector2(ghost_size*0.5,ghost_size*0.82),Vector2.ONE*ghost_size),false,Color("#ffffff80"))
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
	draw_lighting(n,tile)
	draw_scene_caption(font,n)
	draw_incident_banner(font)

func draw_rack(p: Vector2, key: String, tile: Vector2, index: int, orientation: int = 0) -> void:
	var side := tile.x*1.95
	var target := Rect2(p-Vector2(side*0.5,side*0.82),Vector2.ONE*side)
	draw_soft_shadow(p+Vector2(tile.x*0.10,tile.y*0.12),tile.x*0.67,tile.y*0.46)
	var idx: int = maxi(0,STUDIO_KEYS.find(key))
	var region := Rect2((idx%5)*384,floori(idx/5.0)*384,384,384)
	if orientation==1:
		draw_set_transform(p,0.0,Vector2(-1,1))
		draw_texture_rect_region(STUDIO_ART,Rect2(target.position-p,target.size),region)
		draw_set_transform(Vector2.ZERO)
	else:
		draw_texture_rect_region(STUDIO_ART,target,region)
	if key in ["server","database","backup"]:
		var glow := Color("#65f5c4") if model.uptime>=85.0 else Color("#ff7c8b")
		for slot in range(3):
			var led := target.position + Vector2(side*(0.40 if key=="server" else 0.32),side*(0.49+slot*0.09))
			if orientation==1:
				led.x = 2.0*p.x-led.x
			var alpha := 0.12+0.08*sin(phase*3.0+index+slot)
			draw_circle(led,side*0.045,Color(glow.r,glow.g,glow.b,alpha))
	if key == "server" and fposmod(phase+index*0.17,1.0)<0.65:
		var led := target.position+Vector2(side*35.0/128.0,side*52.0/128.0)
		if orientation==1:
			led.x = 2.0*p.x-led.x
		draw_circle(led,maxf(1.6,side*0.022),Color("#ff7581") if model.uptime<85.0 else Color("#b9ffe5"))
	var alert: bool = (model.incident == "DDoS" and key == "network") or (model.incident in ["Ransomware","Data breach"] and key == "database") or (model.uptime < 85.0 and key == "server")
	if (model.power_factor()<0.99 or model.thermal_factor()<0.99) and key in ["server","database"]:
		alert = true
	if alert:
		var pulse := fposmod(phase*0.65+index*0.13,1.0)
		var radius := tile.x*(0.35+pulse*0.7)
		draw_arc(p,radius,0,TAU,32,Color(1.0,0.28,0.22,(1.0-pulse)*0.6),2.5,true)
		draw_warning(Vector2(p.x,maxf(18.0,p.y-side*0.84)),tile.x)

func draw_room(n: int, tile: Vector2) -> void:
	var a := project_cell(0,0)
	var b := project_cell(n,0)
	var c := project_cell(n,n)
	var d := project_cell(0,n)
	var thickness := Vector2(0, tile.y*0.86)
	for i in range(6,0,-1):
		var offset := Vector2(0, tile.y*0.65+i*2.0)
		var grow := float(i)*2.0
		poly([d+offset+Vector2(-grow,0),c+offset+Vector2(0,grow*0.45),b+offset+Vector2(grow,0),a+offset],Color(0.13,0.33,0.35,0.035))
	var lip := Vector2(0,tile.y*0.18)
	poly([d,c,c+thickness,d+thickness],Color("#85aeb4"))
	poly([c,b,b+thickness,c+thickness],Color("#557f8e"))
	poly([d,c,c+lip,d+lip],Color("#d3e7e4"))
	poly([c,b,b+lip,c+lip],Color("#a6c8cf"))
	draw_line(d+thickness,c+thickness,Color("#4f7887"),2.0,true)
	draw_line(c+thickness,b+thickness,Color("#3e687b"),2.0,true)
	var h := Vector2(0,-tile.x*0.94)
	poly([a,d,d+h,a+h],Color("#8eaebf"))
	poly([a,b,b+h,a+h],Color("#c4e0e3"))
	poly([a,d,d+h*0.13,a+h*0.13],Color("#789ca9"))
	poly([a,b,b+h*0.13,a+h*0.13],Color("#98b8c4"))
	draw_line(a+h,d+h,Color("#ffffff"),3.0,true)
	draw_line(a+h,b+h,Color("#ffffff"),3.0,true)
	var cap := Vector2(0,-tile.y*0.15)
	poly([a+h,d+h,d+h+cap,a+h+cap],Color("#c4e2df"))
	poly([a+h,b+h,b+h+cap,a+h+cap],Color("#f4fffa"))
	for i in range(n):
		var l := project_cell(i,0)
		var rr := project_cell(i+1,0)
		var win_a := l.lerp(rr,0.17)+h*0.83
		var win_b := l.lerp(rr,0.83)+h*0.83
		poly([win_a,win_b,win_b-h*0.48,win_a-h*0.48],Color("#689fb7"))
		poly([win_a.lerp(win_b,0.06)-h*0.04,win_a.lerp(win_b,0.94)-h*0.04,win_a.lerp(win_b,0.94)-h*0.40,win_a.lerp(win_b,0.06)-h*0.40],Color("#b9e9ed"))
		draw_line(win_a.lerp(win_b,0.5),win_a.lerp(win_b,0.5)-h*0.48,Color("#effffc"),2.0,true)
		draw_line(win_a,win_b,Color("#f8ffff"),2.0,true)
		draw_line(project_cell(0,i)+h,project_cell(0,i),Color("#a7c1d2"),1.0,true)
		var wall_left := project_cell(0,i)
		var wall_right := project_cell(0,i+1)
		if i == 1:
			draw_door(wall_left,wall_right,h)
		elif i == n-2:
			draw_wall_monitor(wall_left,wall_right,h)
		else:
			draw_wall_light(wall_left,wall_right,h)
		if i == n-1:
			draw_wall_cooler(l,rr,h)
	# Decorative plants outside the build grid; never occupy a build tile.
	draw_plant(project_cell(-0.32,n-0.15),tile.x)
	draw_plant(project_cell(n-0.15,-0.32),tile.x)
	draw_plant(project_cell(-0.30,0.8),tile.x)

func draw_plant(p: Vector2, scale_value: float) -> void:
	var r := scale_value*0.19
	draw_circle(p+Vector2(0,r*0.6),r,Color("#477a7930"))
	draw_rect(Rect2(p-Vector2(r*0.7,r*0.9),Vector2(r*1.4,r*1.3)),Color("#e7ac72"))
	draw_circle(p-Vector2(0,r),r*0.85,Color("#3aaf75"))
	draw_circle(p-Vector2(r*0.5,r*1.5),r*0.7,Color("#65cc91"))
	draw_circle(p+Vector2(r*0.55,-r*1.5),r*0.7,Color("#76d69b"))

func draw_staff(p: Vector2, tile: Vector2, idx: int, working: bool = false, walking: bool = true) -> void:
	var u := tile.x*0.29
	var bob := sin(phase*9.0+idx)*u*0.08
	var stride := sin(phase*8.0+idx)*u*0.12
	if not walking:
		bob = 0.0
		stride = 0.0
	if working:
		stride = sin(phase*18.0+idx)*u*0.06
		bob = 0.0
	var q := p+Vector2(0,bob)
	draw_soft_shadow(p,u*0.95,u*0.38)
	draw_circle(q+Vector2(-u*0.33,-u*0.18+stride),u*0.25,Color("#304c69"))
	draw_circle(q+Vector2(u*0.33,-u*0.18-stride),u*0.25,Color("#304c69"))
	var shirt := Color("#329dca") if idx%2==0 else Color("#b088df")
	var skin: Color = [Color("#ffd5ad"),Color("#c58d68"),Color("#edb68c"),Color("#8c604e")][idx%4]
	var role := "Operations"
	if idx < model.staff.size():
		role = str(model.staff[idx].role)
		shirt = Color("#4bb4a4") if role=="Operations" else (Color("#8273cc") if role=="Security" else Color("#e7a75f"))
	draw_circle(q+Vector2(0,-u*0.72),u*0.69,Color("#456276"))
	draw_circle(q+Vector2(0,-u*0.78),u*0.63,shirt)
	draw_circle(q+Vector2(-u*0.7,-u*0.73+stride),u*0.2,skin)
	draw_circle(q+Vector2(u*0.7,-u*0.73-stride),u*0.2,skin)
	var head := q+Vector2(0,-u*1.65)
	draw_circle(head,u*0.79,Color("#9c7869"))
	draw_circle(head,u*0.75,skin.darkened(0.13))
	draw_circle(head+Vector2(0,-u*0.14),u*0.72,skin)
	draw_circle(head+Vector2(-u*0.24,0),u*0.075,Color("#30445b"))
	draw_circle(head+Vector2(u*0.24,0),u*0.075,Color("#30445b"))
	draw_circle(head+Vector2(-u*0.46,u*0.17),u*0.13,Color("#f5a8a5"))
	draw_circle(head+Vector2(u*0.46,u*0.17),u*0.13,Color("#f5a8a5"))
	draw_rect(Rect2(q+Vector2(-u*0.35,-u*0.96),Vector2(u*0.7,u*0.48)),Color("#d5e5ef"))
	draw_rect(Rect2(q+Vector2(-u*0.27,-u*0.88),Vector2(u*0.54,u*0.31)),Color("#77cdda"))
	draw_arc(head+Vector2(0,u*0.12),u*0.18,0.1,3.0,8,Color("#a75c58"),maxf(1.0,u*0.05),true)
	if role=="Operations":
		draw_circle(head-Vector2(0,u*0.48),u*0.73,Color("#ba883c"))
		draw_circle(head-Vector2(0,u*0.52),u*0.68,Color("#f6c34e"))
		draw_arc(head-Vector2(0,u*0.52),u*0.52,3.4,5.3,12,Color("#ffe8a2"),2.0,true)
		draw_line(head+Vector2(-u*0.8,-u*0.25),head+Vector2(u*0.8,-u*0.25),Color("#db9a29"),maxf(2.0,u*0.16),true)
		draw_circle(head+Vector2(-u*0.18,-u*0.62),u*0.13,Color("#fff1ae"))
	else:
		var hair := Color("#423d47") if idx%2==0 else Color("#885b43")
		draw_arc(head,u*0.70,3.2,6.1,20,hair,u*0.36,true)
	if role=="Security":
		draw_arc(head,u*0.80,3.2,6.2,12,Color("#5b568e"),3.0,true)
	elif role=="Research":
		draw_line(head+Vector2(-u*0.45,-u*0.02),head+Vector2(u*0.45,-u*0.02),Color("#6d604f"),1.4,true)
	if working:
		var item := q+Vector2(u*0.58,-u*0.64)
		draw_rect(Rect2(item-Vector2(u*0.2,u*0.3),Vector2(u*0.45,u*0.6)),Color("#344c65"))
		draw_rect(Rect2(item-Vector2(u*0.12,u*0.22),Vector2(u*0.28,u*0.40)),Color("#8de7c7"))
		var pulse := 0.5+0.5*sin(phase*9.0)
		draw_circle(item-Vector2(0,u*0.65),u*0.12,Color(0.5,0.95,0.75,pulse))
	if idx < model.staff.size():
		var font := ThemeDB.fallback_font
		var name_text: String = str(model.staff[idx].name)
		var width := font.get_string_size(name_text,HORIZONTAL_ALIGNMENT_LEFT,-1,11).x
		draw_string_outline(font,p+Vector2(-width/2.0,12),name_text,HORIZONTAL_ALIGNMENT_LEFT,-1,11,3,Color.WHITE)
		draw_string(font,p+Vector2(-width/2.0,12),name_text,HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#31506b"))

func draw_warning(p: Vector2, scale_value: float) -> void:
	var r := maxf(6.0,scale_value*0.22)
	var q := p+Vector2(0,sin(phase*5.0)*r*0.15)
	poly([q+Vector2(-r*0.4,r*0.55),q+Vector2(r*0.4,r*0.55),q+Vector2(0,r*1.45)],Color("#ed6979"))
	draw_circle(q,r+1.5,Color.WHITE)
	draw_circle(q,r,Color("#ed6979"))
	draw_line(q+Vector2(0,-r*0.48),q+Vector2(0,r*0.08),Color.WHITE,maxf(2.0,r*0.19),true)
	draw_circle(q+Vector2(0,r*0.44),r*0.11,Color.WHITE)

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

func draw_sleeping_cat(p: Vector2, scale_value: float) -> void:
	var r := scale_value*0.19
	draw_circle(p,r*0.85,Color("#557f7130"))
	draw_circle(p-Vector2(0,r*0.2),r,Color("#fff5de"))
	var q := p-Vector2(r*0.53,r*0.64)
	draw_circle(q,r*0.58,Color("#fffaf1"))
	poly([q+Vector2(-r*0.45,-r*0.2),q+Vector2(-r*0.45,-r*0.8),q+Vector2(0,-r*0.45)],Color("#f4c5b6"))
	poly([q+Vector2(r*0.45,-r*0.2),q+Vector2(r*0.45,-r*0.8),q+Vector2(0,-r*0.45)],Color("#f4c5b6"))
	draw_arc(q+Vector2(-r*0.22,0),r*0.13,0.1,3.0,8,Color("#5d6b78"),1.4,true)
	draw_arc(q+Vector2(r*0.22,0),r*0.13,0.1,3.0,8,Color("#5d6b78"),1.4,true)
	draw_arc(p+Vector2(r*0.3,-r*0.25),r*0.52,-0.2,2.7,14,Color("#e4c7a9"),maxf(2.0,r*0.22),true)
	var font := ThemeDB.fallback_font
	draw_string(font,q+Vector2(0,-r*(1.1+sin(phase*2.0)*0.2)),"z",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("#548c95"))

func draw_soft_shadow(p: Vector2, rx: float, ry: float) -> void:
	for layer in range(4,0,-1):
		var points := PackedVector2Array()
		var spread := 1.0+float(layer)*0.12
		for i in range(32):
			var angle := TAU*float(i)/32.0
			points.append(p+Vector2(cos(angle)*rx*spread,sin(angle)*ry*spread))
		draw_colored_polygon(points,Color(0.13,0.27,0.32,0.045))

func draw_landscape() -> void:
	draw_texture_rect(CITY_ART,Rect2(Vector2.ZERO,size),false)

func is_night() -> bool:
	return lighting_mode==2 or (lighting_mode==0 and model!=null and model.day%4==0)

func draw_city_lot(n: int,tile: Vector2) -> void:
	var a := project_cell(-0.8,-0.8)
	var b := project_cell(n+0.8,-0.8)
	var c := project_cell(n+0.8,n+0.8)
	var d := project_cell(-0.8,n+0.8)
	poly([a,b,c,d],Color("#d0d4bb"))
	poly([d,c,c+Vector2(0,5),d+Vector2(0,5)],Color("#859c8a"))
	poly([c,b,b+Vector2(0,5),c+Vector2(0,5)],Color("#6f8e83"))
	poly([project_cell(-0.55,-0.55),project_cell(n+0.55,-0.55),project_cell(n+0.55,n+0.55),project_cell(-0.55,n+0.55)],Color("#9db6a1"))
	for i in range(n):
		if i%2==0:
			draw_plant(project_cell(-0.43,i+0.5),tile.x*0.7)
		var l := project_cell(i+0.15,n+0.30)
		var r := project_cell(i+0.80,n+0.30)
		draw_line(l,r,Color("#f2edce"),2.0,true)
	# A small marked service entrance and two parking spaces.
	for i in range(3):
		draw_line(project_cell(n+0.18,i+0.08),project_cell(n+0.70,i+0.08),Color("#e5edd4"),2.0,true)

func draw_exterior(n: int,tile: Vector2) -> void:
	var a := project_cell(0,0)
	var b := project_cell(n,0)
	var c := project_cell(n,n)
	var d := project_cell(0,n)
	var height := Vector2(0,-tile.x*1.10)
	var base := Vector2(0,tile.y*0.4)
	poly([d,c,c+base,d+base],Color("#7b9390"))
	poly([c,b,b+base,c+base],Color("#59767b"))
	poly([d,c,c+height,d+height],Color("#ced8cc"))
	poly([c,b,b+height,c+height],Color("#8da9a8"))
	for i in range(n):
		var l := project_cell(i,n)
		var r := project_cell(i+1,n)
		poly([l.lerp(r,0.13)+height*0.80,l.lerp(r,0.86)+height*0.80,l.lerp(r,0.86)+height*0.38,l.lerp(r,0.13)+height*0.38],Color("#b7e5da") if not is_night() else Color("#ffdc91"))
		draw_line(l.lerp(r,0.5)+height*0.80,l.lerp(r,0.5)+height*0.38,Color("#6c9999"),2.0,true)
		var l2 := project_cell(n,i)
		var r2 := project_cell(n,i+1)
		poly([l2.lerp(r2,0.14)+height*0.80,r2.lerp(l2,0.14)+height*0.80,r2.lerp(l2,0.14)+height*0.35,l2.lerp(r2,0.14)+height*0.35],Color("#729f9c") if not is_night() else Color("#ffc76a"))
		draw_line(l2,l2+height,Color("#7a9899"),1.0,true)
	draw_door(project_cell(n/2.0-0.5,n),project_cell(n/2.0+0.5,n),height)
	poly([a+height,b+height,c+height,d+height],Color("#e1e6d4"))
	var inset := 0.14
	poly([project_cell(inset,inset)+height,project_cell(n-inset,inset)+height,project_cell(n-inset,n-inset)+height,project_cell(inset,n-inset)+height],Color("#92afaf"))
	for x in range(1,n-1,2):
		for y in range(1,n-1,2):
			var p := project_cell(x+0.5,y+0.5)+height
			var side := tile.x*1.35
			draw_texture_rect(equipment_art("cooler"),Rect2(p-Vector2(side*0.5,side*0.75),Vector2.ONE*side),false)
	draw_line(d+height,c+height,Color("#f7f2d9"),3.0,true)
	draw_line(c+height,b+height,Color("#e3e9d1"),3.0,true)

func draw_lighting(n: int,tile: Vector2) -> void:
	if not is_night():
		return
	draw_rect(Rect2(Vector2.ZERO,size),Color("#142b5270"))
	for i in range(n):
		var p := project_cell(i+0.5,0)-Vector2(0,tile.x*0.53)
		if not exterior:
			p = project_cell(0,i+0.5)-Vector2(0,tile.x*0.62)
		for layer in range(3,0,-1):
			draw_circle(p,tile.x*(0.10+layer*0.14),Color(1.0,0.82,0.42,0.045))
		draw_circle(p,tile.x*0.035,Color("#ffeab6"))
	if exterior:
		for i in range(n):
			var p := project_cell(i+0.5,n)-Vector2(0,tile.x*0.65)
			draw_circle(p,tile.x*0.30,Color("#ffe5a325"))
	else:
		for id in model.layout:
			var cell: Vector2i = model.parse_cell(id)
			var p := project_cell(cell.x+0.5,cell.y+0.5)
			draw_circle(p-Vector2(0,tile.x*0.40),tile.x*0.12,Color("#a1f7ce30"))

func draw_scene_caption(font: Font,n: int) -> void:
	var name_text := L10N.phrase("Exterior" if exterior else "Facility",locale)
	var light_text := L10N.phrase("Night" if is_night() else "Daylight",locale)
	var text := "%s  /  %d×%d  /  %s  /  %d%%" % [name_text,n,n,light_text,roundi(zoom*100)]
	var w := font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
	draw_rect(Rect2(8,7,w+18,25),Color("#172f40dd"))
	draw_string(font,Vector2(17,25),text,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("#f2f1d8"))

func draw_incident_banner(font: Font) -> void:
	var recovered: bool = phase<recovery_until
	if model.incident=="None" and not recovered:
		return
	var tint := Color("#76d5ad") if recovered else Color("#f59a80")
	var caption := L10N.phrase("Service restored" if recovered else model.incident,locale)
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

func draw_zone_detail(p: Vector2, tile: Vector2, art_index: int) -> void:
	if art_index<0:
		return
	var side := tile.x*1.85
	var region := Rect2((art_index%3)*384,floori(art_index/3.0)*384,384,384)
	draw_texture_rect_region(INTERIOR_ART,Rect2(p-Vector2(side*0.5,side*0.82),Vector2.ONE*side),region)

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
	var h := Vector2(0,-tile.x*(0.20 if front else 0.72))
	if door:
		draw_partition(a,a.lerp(b,0.18),tile,front,false)
		draw_partition(a.lerp(b,0.82),b,tile,front,false)
		draw_line(a.lerp(b,0.18),a.lerp(b,0.82),Color("#e2b875"),3.0,true)
		return
	var tint := Color("#7a9ba9") if front else Color("#b6d0d8")
	poly([a,b,b+h,a+h],tint)
	poly([a+h,b+h,b+h+Vector2(0,-3),a+h+Vector2(0,-3)],Color("#eaf5f4"))
	draw_line(a,b,Color("#56798b"),2.0,true)
	if not front:
		var l := a.lerp(b,0.12)
		var r := a.lerp(b,0.88)
		poly([l+h*0.22,r+h*0.22,r+h*0.84,l+h*0.84],Color("#7098ad"))
		poly([l+h*0.30,r+h*0.30,r+h*0.76,l+h*0.76],Color("#c1e8e8"))
		draw_line(l+h*0.30,r+h*0.30,Color("#e8fcff"),1.5,true)
