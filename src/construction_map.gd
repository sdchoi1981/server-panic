extends Control

signal changed
signal built
signal inspected(cell: Vector2i)
const GLOW = preload("res://assets/art/premium_glow.svg")
var cinematic := false
const CITY_ART = preload("res://assets/art/premium_city.svg")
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
const INTERIOR_ART = preload("res://assets/art/premium_furniture.svg")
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
const STUDIO_ART = preload("res://assets/art/premium_equipment.svg")
const PROP_ART = preload("res://assets/art/pixel_props.svg")
const CAT_ART = preload("res://assets/art/pixel_cat.svg")
const WALL_ART = preload("res://assets/art/premium_architecture.svg")
const TILE_ART = preload("res://assets/art/premium_tiles.svg")
const WORKER_ART = preload("res://assets/art/premium_workers.svg")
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
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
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
	texture.region = Rect2((idx % 5)*128,floori(idx/5.0)*128,128,128)
	texture.filter_clip = true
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
	var usable_width := size.x*(0.66 if cinematic else 1.0)
	var fit := minf((usable_width - 66.0) / (2.0 * n), (size.y - 36.0) / (n + 1.65)) * zoom
	var half_width := maxf(12.0,floorf(fit/2.0)*2.0)
	return Vector2(half_width,half_width*0.5)

func origin() -> Vector2:
	var tile := tile_size()
	return (Vector2(size.x * (0.65 if cinematic else 0.5), (size.y - float(model.grid_size) * tile.y * 2.0) * 0.5 + tile.x * 0.38) + pan).round()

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
		draw_forecourt(n,tile)
		draw_lighting(n,tile)
		if not cinematic:
			draw_scene_caption(font,n)
		draw_incident_banner(font)
		return
	draw_room(n, tile)
	for i in range(n):
		for j in range(n):
			var points := tile_points(i,j)
			var zone: String = model.zone_at(Vector2i(i,j))
			var index := 1 if zone=="SOC" else (2 if zone=="Office" or zone=="Break" else (3 if i==n-1 or j==n-1 else 0))
			var tile_tint := Color.WHITE if (i+j)%2==0 else Color("#e1e8e9")
			var dest := Rect2(points[3],Vector2(tile.x*2.0,tile.y*2.0))
			dest.position.y = points[0].y
			draw_texture_rect_region(TILE_ART,dest,Rect2(index*128,0,128,64),tile_tint)
			if heat_view:
				var heat: float = clampf((model.temperature()-24.0)/16.0,0.0,1.0)
				draw_colored_polygon(points,Color(0.98,0.36,0.20,heat*0.55) if heat>0.0 else Color("#64dcce35"))
			var outline := points.duplicate()
			outline.append(points[0])
			if model.layout.has(model.cell_id(Vector2i(i,j))):
				var a := points[3].lerp(points[0],0.12)
				var b := points[3].lerp(points[2],0.12)
				draw_line(a,points[3],Color("#dfb24d"),2.0,false)
				draw_line(points[3],b,Color("#dfb24d"),2.0,false)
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
		var cable_color := Color("#efba52") if live else Color("#657789")
		draw_polyline(route,Color("#25384e"),5.0,false)
		draw_polyline(route,cable_color,2.0,false)
		if live:
			var t := fposmod(phase*0.7+float(from_cell.x)*0.1,1.0)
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
				draw_staff(project_cell(pos.x+0.5,pos.y+0.5),tile,int(agent.index),bool(agent.working),agent.cell!=agent.next,Vector2(agent.next-agent.cell))

	draw_sleeping_cat(project_cell(float(n)-0.5,float(n)+0.26),tile.x)
	if model.valid_cell(hover) and not selected.is_empty() and not model.layout.has(model.cell_id(hover)):
		var p := project_cell(hover.x+0.5,hover.y+0.5)
		var ghost_size := tile.x*2.0
		var ghost := equipment_art(selected)
		draw_texture_rect(ghost,Rect2(p-Vector2(ghost_size*0.5,ghost_size*0.91),Vector2.ONE*ghost_size),false,Color("#ffffff80"))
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
	draw_forecourt(n,tile)
	draw_lighting(n,tile)
	if not cinematic:
		draw_scene_caption(font,n)
	draw_incident_banner(font)

func draw_rack(p: Vector2, key: String, tile: Vector2, index: int, orientation: int = 0) -> void:
	var side := tile.x*2.05
	var target := Rect2((p-Vector2(side*0.5,side*0.91)).round(),Vector2.ONE*side)
	draw_soft_shadow(p+Vector2(tile.x*0.10,tile.y*0.12),tile.x*0.67,tile.y*0.46)
	var idx: int = maxi(0,STUDIO_KEYS.find(key))
	var region := Rect2((idx%5)*128,floori(idx/5.0)*128,128,128)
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
			draw_rect(Rect2(led.round(),Vector2.ONE*maxf(2.0,roundf(side*0.045))),Color(glow.r,glow.g,glow.b,alpha))
	if key == "server" and fposmod(phase+index*0.17,1.0)<0.65:
		var led := target.position+Vector2(side*35.0/128.0,side*52.0/128.0)
		if orientation==1:
			led.x = 2.0*p.x-led.x
		draw_rect(Rect2(led.round(),Vector2.ONE*maxf(2.0,roundf(side*0.04))),Color("#ff7581") if model.uptime<85.0 else Color("#b9ffe5"))
	var alert: bool = (model.incident == "DDoS" and key == "network") or (model.incident in ["Ransomware","Data breach"] and key == "database") or (model.uptime < 85.0 and key == "server")
	if (model.power_factor()<0.99 or model.thermal_factor()<0.99) and key in ["server","database"]:
		alert = true
	if alert:
		var pulse := fposmod(phase*0.65+index*0.13,1.0)
		var radius := tile.x*(0.35+pulse*0.7)
		draw_arc(p,radius,0,TAU,32,Color(1.0,0.28,0.22,(1.0-pulse)*0.6),2.5,true)
		draw_warning(Vector2(p.x,maxf(18.0,p.y-side*0.84)),tile.x)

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
		draw_pixel_wall(project_cell(i,0),project_cell(i+1,0),0)
		draw_pixel_wall(project_cell(0,i),project_cell(0,i+1),3 if i%3==2 else 1)
		if i%2==0:
			draw_line(project_cell(i,0)-Vector2(0,tile.x*0.36),project_cell(i+1,0)-Vector2(0,tile.x*0.36),Color("#e9b649"),2.0,false)
	draw_plant(project_cell(-0.32,n-0.15),tile.x)
	draw_plant(project_cell(n-0.15,-0.32),tile.x)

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
	draw_texture_rect_region(INTERIOR_ART,Rect2((p-Vector2(side*0.5,side*0.9)).round(),Vector2.ONE*side),Rect2(256,128,128,128))

func draw_staff(p: Vector2, tile: Vector2, idx: int, working: bool = false, walking: bool = true, direction: Vector2 = Vector2.ZERO) -> void:
	var role := 0
	if idx<model.staff.size():
		var name_role: String = model.staff[idx].role
		role = 1 if name_role=="Security" else (2 if name_role=="Research" else 0)
	var frame := 4+floori(phase*5.0)%2 if working else (floori(phase*8.0+idx)%4 if walking else 0)
	var row := role*4+idx%4
	var height := maxf(14.0,roundf(tile.x*1.20))
	var dims := Vector2(roundf(height*2.0/3.0),height)
	var dest := Rect2((p-Vector2(dims.x*0.5,dims.y*0.94)).round(),dims)
	if direction.x-direction.y<0.0:
		draw_set_transform(p.round(),0.0,Vector2(-1,1))
		draw_texture_rect_region(WORKER_ART,Rect2(dest.position-p.round(),dest.size),Rect2(frame*32,row*48,32,48))
		draw_set_transform(Vector2.ZERO)
	else:
		draw_texture_rect_region(WORKER_ART,dest,Rect2(frame*32,row*48,32,48))
	if working:
		var marker := (p+Vector2(dims.x*0.20,-dims.y*0.55)).round()
		var work_color := Color("#ffce71") if role==0 else (Color("#81dfff") if role==1 else Color("#9dec9d"))
		if frame==5:
			draw_rect(Rect2(marker,Vector2(2,2)),work_color)
			draw_rect(Rect2(marker+Vector2(4,-3),Vector2(2,2)),work_color)
	if not cinematic and idx<model.staff.size() and (tile.x>=34.0 or working):
		var font := get_theme_default_font()
		var name_text: String = model.staff[idx].name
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

func draw_sleeping_cat(p: Vector2,scale_value: float) -> void:
	var side := maxf(12.0,roundf(scale_value*0.70))
	draw_texture_rect(CAT_ART,Rect2((p-Vector2(side*0.5,side*0.7)).round(),Vector2.ONE*side),false)
	if floori(phase*2.0)%3==1:
		var font := get_theme_default_font()
		draw_string(font,p-Vector2(0,side*0.6),"z",HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("#c4e9e5"))

func draw_prop(p: Vector2,side: float,index: int) -> void:
	var dest := Rect2((p-Vector2(side*0.5,side*0.83)).round(),Vector2.ONE*side)
	draw_texture_rect_region(PROP_ART,dest,Rect2(index*48,0,48,48))

func draw_soft_shadow(p: Vector2, rx: float, ry: float) -> void:
	for layer in range(4,0,-1):
		var points := PackedVector2Array()
		var spread := 1.0+float(layer)*0.12
		for i in range(32):
			var angle := TAU*float(i)/32.0
			points.append(p+Vector2(cos(angle)*rx*spread,sin(angle)*ry*spread))
		draw_colored_polygon(points,Color(0.13,0.27,0.32,0.045))

func draw_landscape() -> void:
	var night := model!=null and is_night()
	draw_texture_rect_region(CITY_ART,Rect2(Vector2.ZERO,size),Rect2(0,320 if night else 0,640,320))
	var car_x := fposmod(phase*18.0,size.x+80.0)-40.0
	var car_y := size.y*(0.43+0.4*car_x/maxf(size.x,1.0))
	draw_prop(Vector2(car_x,car_y),36.0,0)

func is_night() -> bool:
	return lighting_mode==2 or (lighting_mode==0 and model!=null and model.day%4==0)

func draw_city_lot(n: int,tile: Vector2) -> void:
	var a := project_cell(-1.12,-1.12)
	var b := project_cell(n+1.12,-1.12)
	var c := project_cell(n+1.12,n+1.12)
	var d := project_cell(-1.12,n+1.12)
	poly([a+Vector2(0,7),b+Vector2(0,7),c+Vector2(0,7),d+Vector2(0,7)],Color("#2e4952"))
	poly([a,b,c,d],Color("#c4c9b5"))
	poly([project_cell(-0.88,-0.88),project_cell(n+0.88,-0.88),project_cell(n+0.88,n+0.88),project_cell(-0.88,n+0.88)],Color("#88a191"))
	# Dedicated service road and parking along the visible right edge.
	poly([project_cell(n+0.12,0),project_cell(n+0.96,0),project_cell(n+0.96,n),project_cell(n+0.12,n)],Color("#556d73"))
	for i in range(n+1):
		draw_line(project_cell(n+0.22,i),project_cell(n+0.89,i),Color("#ded9b8"),2.0,false)
		if i%2==0:
			draw_line(project_cell(-0.94,i),project_cell(-0.94,i+0.55),Color("#e2dfc9"),2.0,false)
	for i in range(n):
		if i%2==0:
			draw_prop(project_cell(-0.64,i+0.5),tile.x*1.2,1)
	for i in range(n):
		var left := project_cell(i+0.04,n+0.18)
		var right := project_cell(i+0.96,n+0.18)
		draw_line(left,right,Color("#c2d1be"),2.0,false)

func draw_forecourt(n: int,tile: Vector2) -> void:
	# Props are rendered after the facility so the service entrance remains visible.
	for i in range(0,n,2):
		var lamp := project_cell(i+0.5,n+0.75)
		draw_prop(lamp,tile.x*0.86,2)
	draw_prop(project_cell(n+0.57,1.5),tile.x*1.24,0)
	if n>=6:
		draw_prop(project_cell(n+0.57,3.5),tile.x*1.24,0)
	draw_prop(project_cell(n+0.52,n+0.42),tile.x*0.74,4)
	draw_prop(project_cell(-0.45,n+0.58),tile.x*0.85,1)

func draw_exterior(n: int,tile: Vector2) -> void:
	var a := project_cell(0,0)
	var b := project_cell(n,0)
	var c := project_cell(n,n)
	var d := project_cell(0,n)
	var h := Vector2(0,-tile.x)
	var base := Vector2(0,tile.y*0.4)
	poly([d,c,c+base,d+base],Color("#354d62"))
	poly([c,b,b+base,c+base],Color("#24394f"))
	for i in range(n):
		draw_pixel_wall(project_cell(i,n),project_cell(i+1,n),2)
		draw_pixel_wall(project_cell(n,i),project_cell(n,i+1),0)
	poly([a+h,b+h,c+h,d+h],Color("#6c8198"))
	for x in range(n):
		for y in range(n):
			var points := tile_points(x,y)
			var dest := Rect2(Vector2(points[3].x,points[0].y)+h,Vector2(tile.x*2,tile.y*2))
			draw_texture_rect_region(TILE_ART,dest,Rect2(128,0,128,64),Color("#b7c9cf"))
	for x in range(1,n-1,2):
		for y in range(1,n-1,3):
			var p := project_cell(x+0.5,y+0.5)+h
			var side := tile.x*1.65
			draw_texture_rect(equipment_art("cooler"),Rect2((p-Vector2(side*0.5,side*0.91)).round(),Vector2.ONE*side),false)
			var conduit := project_cell(x+0.5,0.5)+h
			draw_line(conduit,p,Color("#314f61"),5.0,false)
			draw_line(conduit-Vector2(0,2),p-Vector2(0,2),Color("#c3c9bc"),2.0,false)
			var steam := floori(phase*3.0+float(x+y))%4
			draw_rect(Rect2((p-Vector2(2.0,tile.x*0.8+float(steam)*3.0)).round(),Vector2(4+steam*2,4)),Color(0.8,0.9,0.94,0.5-float(steam)*0.1))
	draw_line(d+h,c+h,Color("#d8e3e7"),3.0,false)
	draw_line(c+h,b+h,Color("#9cb4c5"),3.0,false)
	draw_line(d+h+Vector2(0,3),c+h+Vector2(0,3),Color("#e9b84e"),2.0,false)
	draw_line(c+h+Vector2(0,3),b+h+Vector2(0,3),Color("#e9b84e"),2.0,false)
	# Raised parapets with a warm trim and a central service canopy.
	draw_line(a+h,b+h,Color("#b9d1d3"),5.0,false)
	draw_line(a+h,d+h,Color("#b9d1d3"),5.0,false)
	var door_a := project_cell(n/2.0-0.5,n)
	var door_b := project_cell(n/2.0+0.5,n)
	draw_door(door_a,door_b,h)
	var canopy := h*0.82
	var outward := project_cell(0,n+0.48)-project_cell(0,n)
	poly([door_a+canopy,door_b+canopy,door_b+canopy+outward,door_a+canopy+outward],Color("#9fb9c1"))
	draw_line(door_a+canopy+outward,door_b+canopy+outward,Color("#dfbc73"),3.0,false)
	var font := get_theme_default_font()
	var sign := (door_a.lerp(door_b,0.5)+h*0.92).round()
	draw_rect(Rect2(sign-Vector2(26,13),Vector2(52,18)),Color("#172e43"))
	draw_string(font,sign-Vector2(20,0),"DC-01",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("#e4c979"))

func glow_at(p: Vector2,diameter: float,tint: Color) -> void:
	draw_texture_rect(GLOW,Rect2((p-Vector2.ONE*diameter*0.5).round(),Vector2.ONE*diameter),false,tint)

func draw_lighting(n: int,tile: Vector2) -> void:
	if not is_night():
		return
	draw_rect(Rect2(Vector2.ZERO,size),Color("#0d244d59"))
	for i in range(n):
		var p := project_cell(i+0.5,0)-Vector2(0,tile.x*0.60)
		if not exterior:
			p = project_cell(0,i+0.5)-Vector2(0,tile.x*0.62)
		glow_at(p,tile.x*1.65,Color(1.0,0.90,0.68,0.60))
		draw_rect(Rect2(p.round()-Vector2(2,2),Vector2(4,3)),Color("#fff0bc"))
		if exterior:
			var window := project_cell(i+0.5,n)-Vector2(0,tile.x*0.46)
			glow_at(window,tile.x*1.45,Color(1.0,0.78,0.45,0.65))
			var ground := project_cell(i+0.5,n+0.45)
			poly([ground-Vector2(tile.x*0.42,0),ground+Vector2(0,-tile.y*0.62),ground+Vector2(tile.x*0.42,0),ground+Vector2(0,tile.y*0.62)],Color("#ffc66b22"))
		else:
			var desk := project_cell(i+0.5,n-0.5)
			glow_at(desk,tile.x*2.0,Color(1.0,0.88,0.65,0.24))
	for i in range(0,n,2):
		var lamp := project_cell(i+0.5,n+0.75)-Vector2(0,tile.x*0.48)
		glow_at(lamp,tile.x*1.9,Color(1.0,0.82,0.46,0.72))
	if not exterior:
		for id in model.layout:
			var cell: Vector2i = model.parse_cell(id)
			var p := project_cell(cell.x+0.5,cell.y+0.5)-Vector2(tile.x*0.2,tile.x*0.6)
			if model.is_network_device(id):
				glow_at(p,tile.x*0.78,Color(0.35,0.9,1.0,0.38))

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
	var side := tile.x*2.05
	var region := Rect2((art_index%3)*128,floori(art_index/3.0)*128,128,128)
	draw_texture_rect_region(INTERIOR_ART,Rect2((p-Vector2(side*0.5,side*0.91)).round(),Vector2.ONE*side),region)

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
	var tint := Color("#536b83") if front else Color("#8299ae")
	poly([a,b,b+h,a+h],tint)
	poly([a+h,b+h,b+h+Vector2(0,-3),a+h+Vector2(0,-3)],Color("#c8d3dc"))
	draw_line(a,b,Color("#56798b"),2.0,true)
	if not front:
		var l := a.lerp(b,0.12)
		var r := a.lerp(b,0.88)
		poly([l+h*0.22,r+h*0.22,r+h*0.84,l+h*0.84],Color("#7098ad"))
		poly([l+h*0.30,r+h*0.30,r+h*0.76,l+h*0.76],Color("#70a6b1"))
		draw_line(l+h*0.30,r+h*0.30,Color("#c4e5ea"),2.0,false)
		for j in range(1,4):
			var mid := l.lerp(r,float(j)/4.0)
			draw_line(mid+h*0.22,mid+h*0.84,Color("#405c73"),2.0,false)
