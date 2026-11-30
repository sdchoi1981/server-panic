extends SceneTree
const Rope = preload("res://scripts/cable_physics.gd")
func _initialize() -> void:
	var rope = Rope.new()
	rope.reset(PackedVector3Array([Vector3(-1, 0, 0), Vector3(0, -0.18, 0), Vector3(1, 0, 0)]), 0.035)
	rope.pin(0, Vector3(-1, 0, 0))
	rope.pin(rope.points.size() - 1, Vector3(1, 0, 0))
	var solids: Array[AABB] = []
	var initial: float = rope.points[floori(float(rope.points.size()) / 2.0)].y
	for i in range(120):
		rope.step(1.0 / 60.0, solids, [])
	var mid: int = floori(float(rope.points.size()) / 2.0)
	if rope.points[mid].y >= initial or rope.points[0] != Vector3(-1, 0, 0) or rope.points[-1] != Vector3(1, 0, 0):
		push_error("Gravity or pin failed")
		quit(1)
		return
	for j in range(rope.rest.size()):
		if absf(rope.points[j].distance_to(rope.points[j + 1]) - rope.rest[j]) > 0.045:
			push_error("Excessive stretch")
			quit(1)
			return
	rope.pin(mid, Vector3(0, -0.1, 0.12))
	rope.step(1.0 / 60.0, solids, [])
	if rope.points[mid] != Vector3(0, -0.1, 0.12):
		push_error("Grab pin failed")
		quit(1)
		return
	rope.pins.erase(mid)
	var obstacle := AABB(Vector3(-0.35, -0.5, -0.2), Vector3(0.7, 0.6, 0.4))
	solids.append(obstacle)
	for j in range(30):
		rope.step(1.0 / 60.0, solids, [])
	for j in range(1, rope.points.size() - 1):
		if obstacle.has_point(rope.points[j]):
			push_error("Particle penetrated obstacle")
			quit(1)
			return
	print("PASS: XPBD gravity, endpoints, stretch, grab and AABB contact")
	quit(0)
