extends RefCounted

const WORLD = preload("res://assets/art/rc13_world.png")
const STAFF = preload("res://assets/art/rc43_industrial_staff.svg")
const FLOORS = preload("res://assets/art/rc43_industrial_floors.svg")
const WALL = preload("res://assets/art/rc13_wall.png")
const UI = preload("res://assets/art/rc13_ui.png")
const GLOW = preload("res://assets/art/rc13_glow.png")

static func world_region(index: int) -> Rect2:
	return Rect2((clampi(index,0,15)%4)*128,floori(clampi(index,0,15)/4.0)*128,128,128)

static func floor_region(index: int) -> Rect2:
	return Rect2(clampi(index,0,3)*128,0,128,64)

static func floor_index(zone: String) -> int:
	match zone:
		"SOC": return 1
		"Office": return 3
		"Break": return 2
	return 0

static func furniture_index(index: int,variant: int) -> int:
	match index:
		0: return 4
		1: return 5
		2: return 6
		3: return 7
		4: return 8 if posmod(variant,2)==0 else 11
		5: return 9 if posmod(variant,2)==0 else 10
	return -1

static func worker_region(role: int,back: bool,frame: int) -> Rect2:
	return Rect2(clampi(frame,0,5)*128,(clampi(role,0,2)*2+int(back))*128,128,128)

static func cat_frame(seconds: float) -> int:
	var cycle := fposmod(seconds,22.0)
	if cycle<10.0: return 12
	if cycle<13.0: return 13
	if cycle<17.0: return 14
	if cycle<20.0: return 15
	return 13

static func button_skin(state: String) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = UI
	style.set_texture_margin(SIDE_LEFT,9.0)
	style.set_texture_margin(SIDE_TOP,9.0)
	style.set_texture_margin(SIDE_RIGHT,9.0)
	style.set_texture_margin(SIDE_BOTTOM,9.0)
	style.set_content_margin_all(4.0)
	style.content_margin_left = 9.0
	style.content_margin_right = 9.0
	match state:
		"hover": style.modulate_color = Color("#b7f7ff")
		"pressed": style.modulate_color = Color("#77b7b7")
		"disabled": style.modulate_color = Color("#687986")
		_: style.modulate_color = Color("#a0b9d2")
	return style
