extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.best = ConfigFile.new()
	scene._start_game()
	for stage in range(8):
		scene._load_stage(stage)
		if not scene.panel_open:
			scene._toggle_panel()
		for i in range(scene.wires.size()):
			scene._set_tool(0)
			scene._apply_tool(i)
			scene._set_tool(1)
			scene.dragged = i
			scene._finish_drag(scene.camera.unproject_position(scene.wires[i].target))
			if not scene.wires[i].routed:
				_fail("Invalid route at job %d, lead %d" % [stage, i])
				return
		scene._set_tool(2)
		scene._secure_bundle(0)
		if scene.bundles.size() != 1 or not scene.wires[0].secured or not scene.wires[1].secured:
			_fail("Adjacent bundle failed")
			return
		if scene.wires[0].fastener.visible or scene.wires[1].fastener.visible:
			_fail("Individual fasteners visible under band")
			return
		scene._set_tool(5)
		scene._apply_tool(0)
		if not scene.bundles.is_empty() or scene.wires[0].secured or scene.wires[1].secured:
			_fail("Atomic release failed")
			return
		scene._set_tool(3)
		scene._secure_bundle(0)
		scene._set_tool(4)
		scene._apply_tool(0)
		scene._set_tool(5)
		scene._apply_tool(1)
		if scene.bundles.is_empty() or not scene.wires[1].secured:
			_fail("Release accepted with connected bundle member")
			return
		for i in range(1, scene.wires.size()):
			if not scene.wires[i].secured:
				scene._set_tool(2)
				scene._apply_tool(i)
			scene._set_tool(4)
			scene._apply_tool(i)
		scene._test_power(false)
		if not scene.powered or not scene.completion_banner.visible:
			_fail("Bundled job not completed")
			return
		var group = scene.bundles.values()[0]
		scene._toggle_compare()
		if group.mesh.visible:
			_fail("Bundle visible in before comparison")
			return
		scene._toggle_compare()
		if not group.mesh.visible or scene.wires[0].fastener.visible:
			_fail("Bundle visual not restored")
			return
	# Close-view tool feedback is driven by gameplay action, not a decorative permanent hand.
	scene._load_stage(0)
	if not scene.close_view:
		scene._toggle_close_view()
	scene._set_tool(0)
	scene._apply_tool(0)
	scene._process(0.016)
	if not scene.interaction_model.visible:
		_fail("Close-view action model missing")
		return
	scene._process(1.0)
	if scene.interaction_model.visible:
		_fail("Action model did not hide")
		return
	print("PASS: bundle, release, connected-member guard, completion, comparison, action model, eight jobs")
	quit(0)

func _fail(message: String) -> void:
	push_error(message)
	quit(1)
