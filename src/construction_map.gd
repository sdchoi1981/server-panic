extends Control

signal changed
var model
var phase: float = 0.0
var last_layout_hash: int = 0
var staff_routes: Array = []
var zoom: float = 1.0
var pan := Vector2.ZERO
var selected: String = ""
var moving := false
var source := Vector2i(-1, -1)
var hover := Vector2i(-1, -1)
var message: String = "Select equipment, then click an empty tile."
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
	queue_redraw()

func reset_camera() -> void:
	zoom = 1.0
	pan = Vector2.ZERO
	queue_redraw()

func select_build(key: String) -> void:
	selected = key
	moving = false
	source = Vector2i(-1, -1)
	message = "Place " + str(model.EQUIPMENT[key].name) + " on a free tile."
	changed.emit()

func select_move() -> void:
	selected = ""
	moving = true
	source = Vector2i(-1, -1)
	message = "Click equipment, then an empty tile to relocate it."
	changed.emit()

func cancel_selection() -> void:
	selected = ""
	moving = false
	source = Vector2i(-1, -1)
	message = "Select equipment, then click an empty tile."
	changed.emit()

func tile_size() -> Vector2:
	var n: float = float(model.grid_size)
	var half_width := minf((size.x - 48.0) / (2.0 * n), (size.y - 84.0) / n) * zoom
	return Vector2(maxf(12.0, half_width), maxf(6.0, half_width * 0.5))

func origin() -> Vector2:
	var tile := tile_size()
	return Vector2(size.x * 0.5, (size.y - float(model.grid_size) * tile.y * 2.0) * 0.5 + 26.0) + pan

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
			var cell := cell_at(event.position)
			if model.valid_cell(cell):
				var occupied: bool = model.layout.has(model.cell_id(cell))
				if moving:
					if occupied:
						source = cell
						message = "Choose the destination tile."
					elif model.valid_cell(source) and model.move_at(source, cell):
						source = Vector2i(-1, -1)
						message = "Equipment relocated. Select another rack."
				elif not selected.is_empty():
					if model.buy_at(selected, cell):
						message = "Installed. Click another free tile or right-click to cancel."
					else:
						message = "Cannot build: occupied, insufficient funds, or equipment limit."
				elif occupied:
					var key: String = str(model.layout[model.cell_id(cell)])
					message = "%s  |  upkeep $%d/day" % [model.EQUIPMENT[key].name, model.EQUIPMENT[key].upkeep]
				changed.emit()
			accept_event()

func poly(points: Array, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array(points), color)

func tile_points(x: int, y: int) -> PackedVector2Array:
	return PackedVector2Array([project_cell(x,y), project_cell(x+1,y), project_cell(x+1,y+1), project_cell(x,y+1)])

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#bde6e5"))
	if model == null:
		return
	var n: int = model.grid_size
	var tile := tile_size()
	var font := ThemeDB.fallback_font
	draw_room(n, tile)
	for i in range(n):
		for j in range(n):
			var points := tile_points(i,j)
			var color := Color("#f0f3f7") if (i+j)%2 == 0 else Color("#dfe9ef")
			draw_colored_polygon(points, color)
			var outline := points.duplicate()
			outline.append(points[0])
			draw_polyline(outline, Color("#b1cbd3"), 1.0, true)
			var cell := Vector2i(i,j)
			if cell == hover or cell == source:
				var available: bool = not model.layout.has(model.cell_id(cell))
				var tint := Color("#52e5af55") if available or moving else Color("#ff687c55")
				draw_colored_polygon(points, tint)
				draw_polyline(outline, Color("#73d8c3"), 2.0, true)
	# Traffic preview connects installed uplinks to compute equipment.
	var uplinks: Array[Vector2] = []
	var computes: Array[Vector2] = []
	for id in model.layout:
		var parts := str(id).split(",")
		var p := project_cell(float(parts[0])+0.5,float(parts[1])+0.5)
		if model.layout[id] == "network":
			uplinks.append(p)
		elif model.layout[id] == "server":
			computes.append(p)
	if not uplinks.is_empty():
		for p in computes:
			var a: Vector2 = uplinks[0]
			draw_line(a, p, Color("#63b9c8"), 2.0, true)
			draw_circle(a.lerp(p, fposmod(phase*0.7,1.0)), 3.0, Color("#0bada1"))
	update_staff_routes(n)
	for depth in range(n*2-1):
		for x in range(n):
			var y: int = depth-x
			if y < 0 or y >= n:
				continue
			var id: String = model.cell_id(Vector2i(x,y))
			if model.layout.has(id):
				draw_rack(project_cell(x+0.5,y+0.5), str(model.layout[id]), tile, x+y)
		for route_index in range(staff_routes.size()):
			var route: Array = staff_routes[route_index]
			var t: float = fposmod(phase * 0.35 + route_index * 1.7, float(route.size() * 2 - 2)) if route.size() > 1 else 0.0
			var progress: float = t if t <= route.size()-1 else route.size()*2-2-t
			var step: int = mini(floori(progress), route.size()-1)
			var a: Vector2 = Vector2(route[step])
			var b: Vector2 = Vector2(route[mini(step+1,route.size()-1)])
			var pos := a.lerp(b, progress-step)
			if floori(pos.x+pos.y+0.5) == depth:
				draw_staff(project_cell(pos.x+0.5,pos.y+0.5), tile, route_index)
	if model.valid_cell(hover) and not selected.is_empty() and not model.layout.has(model.cell_id(hover)):
		var p := project_cell(hover.x+0.5,hover.y+0.5)
		draw_circle(p, 5.0, Color("#73e5b8"))
	draw_string(font, Vector2(12,20), "FACILITY  /  %d x %d  /  %d%% ZOOM" % [n,n,roundi(zoom*100)], HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#326b81"))

func draw_rack(p: Vector2, key: String, tile: Vector2, index: int) -> void:
	if key == "security":
		draw_staff(p, tile, 2)
		return
	var w := tile.x*0.67
	var d := tile.y*0.60
	var h := tile.x*0.78 if key != "security" else tile.x*0.45
	var a := p + Vector2(0,-d)
	var b := p + Vector2(w,0)
	var c := p + Vector2(0,d)
	var e := p + Vector2(-w,0)
	var z := Vector2(0,-h)
	var accent: Color = COLORS.get(key, Color("#829eb4"))
	poly([a+Vector2(3,5),b+Vector2(3,5),c+Vector2(3,5),e+Vector2(3,5)], Color("#44667b35"))
	poly([e+z,c+z,c,e], accent.darkened(0.35))
	poly([b+z,c+z,c,b], accent.darkened(0.54))
	poly([a+z,b+z,c+z,e+z], accent.lightened(0.25))
	draw_polyline(PackedVector2Array([e+z,c+z,b+z]),accent,1.4,true)
	for j in range(3):
		var v := float(j+1)/4.0
		var l := (e+z).lerp(e,v)
		var r := (c+z).lerp(c,v)
		draw_line(l.lerp(r,0.12),l.lerp(r,0.88),Color("#264759"),maxf(2.0,w*0.11),true)
		if fposmod(phase+float(index)*0.17+v,1.0)<0.8:
			draw_circle(l.lerp(r,0.22),maxf(1.3,w*0.07),Color("#ff7581") if model.uptime<85.0 else accent)
	var alert: bool = (model.incident == "DDoS" and key == "network") or (model.incident in ["Ransomware", "Data breach"] and key == "database") or (model.uptime < 85.0 and key == "server")
	if alert:
		draw_warning(p+z+Vector2(0,-tile.x*0.35), tile.x)
	var icon: Texture2D = ICONS[key]
	var icon_size := clampf(tile.x*0.42,10.0,26.0)
	draw_texture_rect(icon,Rect2(p+z-Vector2(icon_size/2.0,icon_size/2.0),Vector2(icon_size,icon_size)),false)

func draw_room(n: int, tile: Vector2) -> void:
	var a := project_cell(0,0)
	var b := project_cell(n,0)
	var c := project_cell(n,n)
	var d := project_cell(0,n)
	var thickness := Vector2(0, tile.y*0.55)
	poly([d+Vector2(0,8),c+Vector2(0,8),b+Vector2(0,8),a+Vector2(0,8)],Color("#54889435"))
	poly([d,c,c+thickness,d+thickness],Color("#8eb3c6"))
	poly([c,b,b+thickness,c+thickness],Color("#76a1b7"))
	var h := Vector2(0,-tile.x*0.85)
	poly([a,d,d+h,a+h],Color("#c7dceb"))
	poly([a,b,b+h,a+h],Color("#e1edf6"))
	draw_line(a+h,d+h,Color("#ffffff"),3.0,true)
	draw_line(a+h,b+h,Color("#ffffff"),3.0,true)
	for i in range(n):
		var l := project_cell(i,0)
		var rr := project_cell(i+1,0)
		var win_a := l.lerp(rr,0.17)+h*0.83
		var win_b := l.lerp(rr,0.83)+h*0.83
		poly([win_a,win_b,win_b-h*0.48,win_a-h*0.48],Color("#86c9e4"))
		draw_line(win_a,win_b,Color("#f8ffff"),2.0,true)
		draw_line(project_cell(0,i)+h,project_cell(0,i),Color("#a7c1d2"),1.0,true)
	# Decorative plants outside the build grid; never occupy a build tile.
	draw_plant(project_cell(-0.32,n-0.15),tile.x)
	draw_plant(project_cell(n-0.15,-0.32),tile.x)

func draw_plant(p: Vector2, scale_value: float) -> void:
	var r := scale_value*0.19
	draw_circle(p+Vector2(0,r*0.6),r,Color("#477a7930"))
	draw_rect(Rect2(p-Vector2(r*0.7,r*0.9),Vector2(r*1.4,r*1.3)),Color("#e7ac72"))
	draw_circle(p-Vector2(0,r),r*0.85,Color("#3aaf75"))
	draw_circle(p-Vector2(r*0.5,r*1.5),r*0.7,Color("#65cc91"))
	draw_circle(p+Vector2(r*0.55,-r*1.5),r*0.7,Color("#76d69b"))

func update_staff_routes(n: int) -> void:
	var signature: int = hash(model.layout) + n*100
	if signature == last_layout_hash:
		return
	last_layout_hash = signature
	staff_routes.clear()
	for y in range(n-1,-1,-1):
		var route: Array = []
		for x in range(n):
			var cell := Vector2i(x,y)
			if model.layout.has(model.cell_id(cell)):
				if route.size() >= 2:
					staff_routes.append(route)
				route = []
			else:
				route.append(cell)
		if route.size() >= 2:
			staff_routes.append(route)
		if staff_routes.size() >= 2:
			break
	while staff_routes.size()>2:
		staff_routes.pop_back()

func draw_staff(p: Vector2, tile: Vector2, idx: int) -> void:
	var u := tile.x*0.24
	var bob := sin(phase*9.0+idx)*u*0.08
	var q := p+Vector2(0,bob)
	draw_circle(p,u*0.8,Color("#45647635"))
	draw_circle(q+Vector2(-u*0.33,-u*0.18),u*0.25,Color("#304c69"))
	draw_circle(q+Vector2(u*0.33,-u*0.18),u*0.25,Color("#304c69"))
	var shirt := Color("#329dca") if idx%2==0 else Color("#b088df")
	draw_circle(q+Vector2(0,-u*0.72),u*0.65,shirt)
	var head := q+Vector2(0,-u*1.65)
	draw_circle(head,u*0.76,Color("#efb88c"))
	draw_circle(head+Vector2(0,-u*0.14),u*0.72,Color("#ffd5ad"))
	draw_circle(head+Vector2(-u*0.24,0),u*0.075,Color("#30445b"))
	draw_circle(head+Vector2(u*0.24,0),u*0.075,Color("#30445b"))
	draw_arc(head+Vector2(0,u*0.12),u*0.18,0.1,3.0,8,Color("#a75c58"),maxf(1.0,u*0.05),true)
	draw_circle(head-Vector2(0,u*0.48),u*0.7,Color("#f6c34e"))
	draw_line(head+Vector2(-u*0.8,-u*0.25),head+Vector2(u*0.8,-u*0.25),Color("#db9a29"),maxf(2.0,u*0.16),true)
	draw_circle(head+Vector2(-u*0.18,-u*0.62),u*0.13,Color("#fff1ae"))

func draw_warning(p: Vector2, scale_value: float) -> void:
	var r := maxf(6.0,scale_value*0.22)
	var q := p+Vector2(0,sin(phase*5.0)*r*0.15)
	poly([q+Vector2(-r*0.4,r*0.55),q+Vector2(r*0.4,r*0.55),q+Vector2(0,r*1.45)],Color("#ed6979"))
	draw_circle(q,r+1.5,Color.WHITE)
	draw_circle(q,r,Color("#ed6979"))
	draw_line(q+Vector2(0,-r*0.48),q+Vector2(0,r*0.08),Color.WHITE,maxf(2.0,r*0.19),true)
	draw_circle(q+Vector2(0,r*0.44),r*0.11,Color.WHITE)
