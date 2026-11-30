extends SceneTree
const Constraints = preload("res://scripts/cable_constraints.gd")

func _initialize() -> void:
	var boxes: Array[AABB] = [AABB(Vector3(-0.4, -0.4, 0.0), Vector3(0.8, 0.8, 0.7))]
	var raw = PackedVector3Array([Vector3(-2, 0, 0.35), Vector3(2, 0, 0.35)])
	if Constraints.clear_of_solids(raw, boxes, 0.05):
		_fail("Raw path should intersect")
		return
	var route = Constraints.constrain(raw, boxes, 0.05)
	if route[0] != raw[0] or route[-1] != raw[-1]:
		_fail("Endpoints moved")
		return
	if not Constraints.clear_of_solids(route, boxes, 0.05):
		_fail("Contact solver failed to clear the component")
		return
	if Constraints.length_of(route) <= Constraints.length_of(raw):
		_fail("Detour did not consume length")
		return
	var blocked = PackedVector3Array([Vector3(0, 0, 0.35), Vector3(2, 0, 0.35)])
	if Constraints.clear_of_solids(Constraints.constrain(blocked, boxes, 0.05), boxes, 0.05):
		_fail("Impossible endpoint should remain blocked")
		return
	print("PASS: component collision, fixed endpoints, length, impossible path")
	quit(0)

func _fail(message: String) -> void:
	push_error(message)
	quit(1)
