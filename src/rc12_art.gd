extends RefCounted

const EQUIPMENT = ["cache","ddos","security","router","switch","balancer","ids","ips","siem"]
const EQUIPMENT_ATLAS = preload("res://assets/art/rc12_world.png")
const WORLD_FACADE = 9
const WORLD_HVAC = 10
const WORLD_LOBBY = 11
const WORLD_SOFA = 12
const WORLD_PLANT = 13
const WORLD_DESK = 14
const WORLD_CAT = 15
const STAFF_ATLAS = preload("res://assets/art/rc12_staff.svg")

static func equipment(key: String) -> AtlasTexture:
	var idx: int = EQUIPMENT.find(key)
	if idx<0:
		return null
	return world_sprite(idx)

static func world_sprite(idx: int) -> AtlasTexture:
	if idx<0 or idx>=16:
		return null
	var sprite := AtlasTexture.new()
	sprite.atlas = EQUIPMENT_ATLAS
	sprite.region = Rect2((idx%4)*128,floori(idx/4.0)*128,128,128)
	sprite.filter_clip = true
	return sprite

static func worker_region(role: int, back: bool, frame: int) -> Rect2:
	return Rect2(clampi(frame,0,5)*128,(clampi(role,0,2)*2+int(back))*128,128,128)
