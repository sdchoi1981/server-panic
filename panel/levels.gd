extends RefCounted
const COUNTS = [3,4,5,6,7,8,9,10,11,12]
const COLORS = [Color("#cf5343"),Color("#427cb1"),Color("#deb44d"),Color("#486f5d"),Color("#d8d5cb"),Color("#414952")]
static func count_for(level: int) -> int:
	return COUNTS[clampi(level - 1, 0, COUNTS.size()-1)]
static func lane(index: int, count: int) -> float:
	return lerpf(-2.65,2.65,float(index)/float(count-1))
static func clean_path(index: int,count: int) -> PackedVector3Array:
	var x := lane(index,count)
	return PackedVector3Array([Vector3(x,1.38,.28),Vector3(x,1.03,.30),Vector3(x,.0,.30),Vector3(x,-1.05,.30),Vector3(x,-1.40,.28)])
static func messy_path(index: int,count: int,level: int) -> PackedVector3Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = level*7919+index*137
	var x := lane(index,count)
	var p := PackedVector3Array([Vector3(x,1.38,.28)])
	for j in range(1,8):
		var t := float(j)/8.0
		var sway := sin(t*TAU*(1.0+float(level)/14.0)+float(index)*1.7)
		var xx := clampf(x+sway*(.95+float(level)*.095)+rng.randf_range(-.24,.24),-2.78,2.78)
		p.append(Vector3(xx,lerpf(1.38,-1.40,t),.34+.075*float(index)+rng.randf_range(.0,.12)))
	p.append(Vector3(x,-1.40,.28))
	return p
