extends Control
signal cell_pressed(cell: int)
signal cell_hovered(cell: int)
const ConstructionMap = preload("res://src/construction_map.gd")
const L10N = preload("res://src/localization.gd")
var layout: Dictionary = {}
var slots: int = 8
var hovered: int = -1
var selected: int = -1
var selling: bool = false
var locale: String = "en"
var sprites: Dictionary = {}

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	custom_minimum_size = Vector2(480,360)
	mouse_exited.connect(func(): hovered=-1; cell_hovered.emit(-1); queue_redraw())
	resized.connect(queue_redraw)

func rows() -> int:
	return maxi(2,ceili(slots/4.0))

func tile_width() -> float:
	return minf(112.0,minf((size.x-44.0)*2.0/float(4+rows()),(size.y-40.0)/(0.94+float(4+rows()-1)*0.25)))

func center_of(cell: int) -> Vector2:
	var w: float = tile_width()
	var x: int = cell%4
	var y: int = floori(cell/4.0)
	var origin := Vector2(size.x*0.5+(rows()-4)*w*0.25,16.0+w*0.94)
	return origin+Vector2((x-y)*w*0.5,(x+y)*w*0.25)

func diamond(center: Vector2, w: float) -> PackedVector2Array:
	return PackedVector2Array([center+Vector2(0,-w*0.25),center+Vector2(w*0.5,0),center+Vector2(0,w*0.25),center+Vector2(-w*0.5,0)])

func hit_cell(point: Vector2) -> int:
	var w: float = tile_width()
	if w<=0:
		return -1
	for i in range(slots-1,-1,-1):
		var d: Vector2 = point-center_of(i)
		if absf(d.x)/(w*0.5)+absf(d.y)/(w*0.25)<=1.0:
			return i
	return -1

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var hit: int = hit_cell(event.position)
		if hit!=hovered:
			hovered = hit
			cell_hovered.emit(hit)
			queue_redraw()
	elif event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		var hit: int = hit_cell(event.position)
		if hit>=0:
			selected=hit
			cell_pressed.emit(hit)
			queue_redraw()
			accept_event()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("#10232e"))
	var w: float = tile_width()
	if w<=0:
		return
	# A raised isometric platform, aisle stripes and separate depth-sorted rack sprites.
	for i in range(slots):
		var p: Vector2 = center_of(i)
		var points: PackedVector2Array = diamond(p,w-2)
		var lower: PackedVector2Array = diamond(p+Vector2(0,8),w-2)
		draw_colored_polygon(lower,Color("#14202c"))
		draw_colored_polygon(points,Color("#385465") if i%2==0 else Color("#2d4656"))
		var outline: PackedVector2Array = points.duplicate()
		outline.append(points[0])
		draw_polyline(outline,Color("#5a7580"),1.0,true)
		if i==hovered or i==selected:
			var occupied: bool = layout.has(str(i))
			var valid: bool = occupied if selling else not occupied
			var tint := Color("#f3b665") if valid else Color("#e27c80")
			draw_colored_polygon(points,Color(tint.r,tint.g,tint.b,0.25))
			draw_polyline(outline,tint,2.0,true)
		var font: Font = ThemeDB.fallback_font
		draw_string(font,p+Vector2(-13,4),"%02d"%(i+1),HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#aac7ce"))
	for depth in range(4+rows()-1):
		for i in range(slots):
			if i%4+floori(i/4.0)!=depth or not layout.has(str(i)):
				continue
			var key: String = str(layout[str(i)])
			if not sprites.has(key):
				sprites[key] = ConstructionMap.equipment_art(key)
			var sprite: Texture2D = sprites[key]
			var p: Vector2 = center_of(i)
			var side: float = w*1.12
			draw_set_transform(p+Vector2(0,3),0.0,Vector2(1.0,0.46))
			draw_circle(Vector2.ZERO,w*0.32,Color("#06182266"))
			draw_set_transform(Vector2.ZERO)
			draw_texture_rect(sprite,Rect2(p-Vector2(side*0.5,side*0.83),Vector2.ONE*side),false)
			draw_circle(p+Vector2(w*0.15,-w*0.30),2.5,Color("#83f1bc"))
