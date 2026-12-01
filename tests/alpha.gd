extends SceneTree
const Rules = preload("res://scripts/alpha_rules.gd")
const Constraints = preload("res://scripts/cable_constraints.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	if not Rules.compatible(1, 1, 1) or Rules.compatible(1, 0, 1) or Rules.compatible(1, 1, 0) or Rules.compatible(6, 6, -1):
		_fail("Connector key validation")
		return
	if Rules.evaluate(5, 6, 24, 1.0) != 0 or Rules.evaluate(6, 6, 24, 1.0) != 100 or Rules.grade(100) != "S":
		_fail("Score validation")
		return
	if Rules.evaluate(6, 6, 48, 0.5) >= Rules.evaluate(6, 6, 24, 1.0):
		_fail("Inefficient work was not penalized")
		return
	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.best = ConfigFile.new()
	scene.wallet = 0
	scene._start_game()
	scene._load_stage(8)
	if not scene._is_integrated() or not scene.pc.has_node("RearServiceView") or scene.wires.size() != 6:
		_fail("Integrated workbench missing")
		return
	for i in range(scene.wires.size()):
		var w = scene.wires[i]
		var portal: Vector3 = scene._portal(i)
		if w.a.x >= portal.x or w.b.x <= portal.x or not scene._route_points(w.a, w.target, w.b, i, PackedVector3Array()).has(portal):
			_fail("Lead does not span both faces")
			return
		scene._set_tool(0)
		scene._apply_tool(i)
		scene._set_tool(1)
		scene.dragged = i
		scene._finish_drag(scene.camera.unproject_position(w.target))
		if not w.routed:
			_fail("Integrated route rejected: %d" % i)
			return
	scene._set_tool(2)
	scene._secure_bundle(0)
	if scene.bundles.size() != 1 or not scene.ropes.has(0) or not scene.ropes.has(1):
		_fail("Dynamic bundle absent")
		return
	await physics_frame
	await physics_frame
	var group = scene.bundles.values()[0]
	for j in group.members:
		var rope = scene.ropes[j]
		var w = scene.wires[j]
		if not rope.pins.has(int(w.portal_node)) or not rope.pins.has(int(w.bundle_node)):
			_fail("Guide constraints absent")
			return
		if rope.points[int(w.bundle_node)].distance_to(group.mesh.position + group.offsets[j]) > 0.001:
			_fail("Bundle node escaped strap")
			return
	for i in range(scene.wires.size()):
		if not scene.wires[i].secured:
			scene._set_tool(2)
			scene._apply_tool(i)
		scene._set_tool(4)
		scene._apply_tool(i, (i + 1) % 6, int(Rules.KEYS[i]))
		if scene.wires[i].connected:
			_fail("Incorrect socket accepted")
			return
		scene._apply_tool(i, i, (int(Rules.KEYS[i]) + 1) % 4)
		if scene.wires[i].connected:
			_fail("Incorrect direction accepted")
			return
		scene._apply_tool(i, i, int(Rules.KEYS[i]))
		if not scene.wires[i].done:
			_fail("Correct keyed socket rejected")
			return
	scene._test_power(false)
	if not scene.powered or scene.final_score != 100 or scene.wallet != 480 or int(scene.best.get_value("best_quality", "stage_8", 0)) != 100:
		_fail("Score, reward, or persistence")
		return
	print("PASS: integrated job, keyed connectors, shared strap constraints, scoring")
	quit(0)

func _fail(message: String) -> void:
	push_error(message)
	quit(1)
