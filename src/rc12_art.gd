extends RefCounted

const EQUIPMENT = ["cache","ddos","security","router","switch","balancer","ids","ips","siem"]
const EQUIPMENT_ATLAS = preload("res://assets/art/rc12_equipment.svg")
const STAFF_ATLAS = preload("res://assets/art/rc12_staff.svg")

static func equipment(key: String) -> AtlasTexture:
	var idx: int = EQUIPMENT.find(key)
	if idx<0:
		return null
	var sprite := AtlasTexture.new()
	sprite.atlas = EQUIPMENT_ATLAS
	sprite.region = Rect2((idx%3)*256,floori(idx/3.0)*256,256,256)
	sprite.filter_clip = true
	return sprite

static func worker_region(role: int, back: bool, frame: int) -> Rect2:
	return Rect2(clampi(frame,0,5)*128,(clampi(role,0,2)*2+int(back))*128,128,128)
