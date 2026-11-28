extends Control

signal changed
var model
var phase: float = 0.0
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
	draw_rect(Rect2(Vector2.ZERO, size), Color("#0a1622"))
	if model == null:
		return
	var n: int = model.grid_size
	var tile := tile_size()
	var font := ThemeDB.fallback_font
	for i in range(n):
		for j in range(n):
			var points := tile_points(i,j)
			var color := Color("#23384a") if (i+j)%2 == 0 else Color("#1d3142")
			draw_colored_polygon(points, color)
			var outline := points.duplicate()
			outline.append(points[0])
			draw_polyline(outline, Color("#365367"), 1.0, true)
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
			draw_line(a, p, Color("#337b88"), 2.0, true)
			draw_circle(a.lerp(p, fposmod(phase*0.7,1.0)), 3.0, Color("#60ecc1"))
	for depth in range(n*2-1):
		for x in range(n):
			var y: int = depth-x
			if y < 0 or y >= n:
				continue
			var id: String = model.cell_id(Vector2i(x,y))
			if model.layout.has(id):
				draw_rack(project_cell(x+0.5,y+0.5), str(model.layout[id]), tile, x+y)
	if model.valid_cell(hover) and not selected.is_empty() and not model.layout.has(model.cell_id(hover)):
		var p := project_cell(hover.x+0.5,hover.y+0.5)
		draw_circle(p, 5.0, Color("#73e5b8"))
	draw_string(font, Vector2(12,20), "FACILITY  /  %d x %d  /  %d%% ZOOM" % [n,n,roundi(zoom*100)], HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#a9c3d7"))

func draw_rack(p: Vector2, key: String, tile: Vector2, index: int) -> void:
	var w := tile.x*0.58
	var d := tile.y*0.60
	var h := tile.x*0.95 if key != "security" else tile.x*0.45
	var a := p + Vector2(0,-d)
	var b := p + Vector2(w,0)
	var c := p + Vector2(0,d)
	var e := p + Vector2(-w,0)
	var z := Vector2(0,-h)
	var accent: Color = COLORS.get(key, Color("#829eb4"))
	poly([a+Vector2(3,5),b+Vector2(3,5),c+Vector2(3,5),e+Vector2(3,5)], Color("#060d15aa"))
	poly([e+z,c+z,c,e], Color("#293e50"))
	poly([b+z,c+z,c,b], Color("#142635"))
	poly([a+z,b+z,c+z,e+z], accent.darkened(0.28))
	draw_polyline(PackedVector2Array([e+z,c+z,b+z]),accent,1.4,true)
	for j in range(3):
		var v := float(j+1)/4.0
		var l := (e+z).lerp(e,v)
		var r := (c+z).lerp(c,v)
		draw_line(l.lerp(r,0.12),l.lerp(r,0.88),Color("#101e2a"),maxf(2.0,w*0.11),true)
		if fposmod(phase+float(index)*0.17+v,1.0)<0.8:
			draw_circle(l.lerp(r,0.22),maxf(1.3,w*0.07),Color("#ff7581") if model.uptime<85.0 else accent)
	var icon: Texture2D = ICONS[key]
	var icon_size := clampf(tile.x*0.42,10.0,26.0)
	draw_texture_rect(icon,Rect2(p+z-Vector2(icon_size/2.0,icon_size/2.0),Vector2(icon_size,icon_size)),false)
