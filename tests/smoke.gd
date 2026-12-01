extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	# Isolate the test from the player's save file.
	scene.best = ConfigFile.new()
	scene.wallet = 0
	scene.guide_owned = false
	if not scene.in_menu or not scene.menu.visible:
		_fail("Title screen missing")
		return
	scene._start_game()
	if scene.tool_buttons.size() != 6 or scene.job_picker.item_count != 9:
		_fail("Tool bar or job picker missing")
		return
	for stage in range(8):
		scene._load_stage(stage)
		await process_frame
		if scene.wires.size() != int(scene.STAGES[stage]["count"]) or not scene.power_button.disabled:
			_fail("Incorrect initial state")
			return
		if scene.job_picker.selected != stage or not scene.tool_buttons[0].button_pressed:
			_fail("Selection UI out of sync")
			return
		if stage < 3 and scene.wires[0].a.x == scene.wires[0].target.x:
			_fail("Front component endpoint not differentiated")
			return
		if stage >= 3 and stage < 6:
			scene._apply_tool(0)
			if not scene.wires[0].connected or scene.panel_open:
				_fail("Closed panel accepted tool")
				return
			scene._toggle_panel()
		scene._set_tool(4)
		if not scene.tool_buttons[4].button_pressed or scene.tool_buttons[0].button_pressed:
			_fail("Tool selection not reflected")
			return
		scene._apply_tool(0)
		if scene.wires[0].done:
			_fail("Premature reconnect accepted")
			return
		scene._set_tool(0)
		for i in range(scene.wires.size()):
			scene._apply_tool(i)
			if scene.wires[i].connected:
				_fail("Unplug failed")
				return
		scene._set_tool(1)
		scene.dragged = 0
		scene._finish_drag(Vector2(-1000, -1000))
		if scene.wires[0].routed:
			_fail("Invalid drop accepted")
			return
		for i in range(scene.wires.size()):
			scene.dragged = i
			if i == 0:
				var anchor = Vector3(0.25, 0.63, scene.WIRE_Z)
				scene._add_route_anchor(anchor)
				scene._add_route_anchor(anchor)
				if scene.draft_anchors.size() != 1:
					_fail("Waypoint duplicate validation failed")
					return
				scene._add_route_anchor(Vector3(-0.2, 0.35, scene.WIRE_Z))
				scene._remove_route_anchor()
				if scene.draft_anchors.size() != 1:
					_fail("Waypoint undo failed")
					return
			scene._finish_drag(scene.camera.unproject_position(scene.wires[i].target))
			if i == 0 and scene.wires[i].anchors.size() != 1:
				_fail("Waypoint did not persist after valid route")
				return
			if not scene.wires[i].routed:
				_fail("Valid route rejected")
				return
		# Cancel and a too-short cable must restore the last committed route.
		var prior_anchors: PackedVector3Array = scene.wires[0].anchors.duplicate()
		var prior_limit: float = scene.wires[0].max_length
		scene.dragged = 0
		scene.draft_anchors = PackedVector3Array([Vector3(2.0, 1.0, 0.35)])
		scene._cancel_drag()
		if not scene.wires[0].routed or scene.wires[0].anchors != prior_anchors:
			_fail("Cancel lost committed route")
			return
		scene.wires[0].max_length = 0.01
		scene.dragged = 0
		scene._finish_drag(scene.camera.unproject_position(scene.wires[0].target))
		scene.wires[0].max_length = prior_limit
		if not scene.wires[0].routed or scene.wires[0].anchors != prior_anchors:
			_fail("Overlength route did not roll back")
			return
		if not scene.power_button.disabled:
			_fail("Power unlocked before securing")
			return
		for i in range(scene.wires.size()):
			scene._set_tool(2 + i % 2)
			scene._apply_tool(i)
			if not scene.wires[i].secured:
				_fail("Fastener failed")
				return
		scene._set_tool(5)
		scene._apply_tool(0)
		if scene.wires[0].secured or scene.wires[0].fastener.visible:
			_fail("Release failed")
			return
		scene._set_tool(3)
		scene._apply_tool(0)
		scene._set_tool(4)
		for i in range(scene.wires.size()):
			scene._apply_tool(i)
		if scene.progress.value != 100 or scene.power_button.disabled:
			_fail("Completion state incorrect")
			return
		var before: int = scene.wallet
		scene._test_power(false)
		if not scene.powered or scene.wallet <= before or scene.next_button.disabled != (stage == scene.STAGES.size() - 1):
			_fail("Power, reward or next job incorrect")
			return
		var rewarded: int = scene.wallet
		scene._test_power(false)
		if scene.wallet != rewarded:
			_fail("Duplicate reward")
			return
		var completed_points: PackedVector3Array = scene.wires[0].points.duplicate()
		scene._toggle_compare()
		if not scene.comparing or scene.wires[0].mid != scene.wires[0].original:
			_fail("Before preview incorrect")
			return
		scene._toggle_compare()
		if scene.comparing or scene.wires[0].mid != scene.wires[0].target or scene.wires[0].points != completed_points:
			_fail("After preview incorrect")
			return
	if scene.wallet != 1940:
		_fail("Career reward total incorrect")
		return
	scene._buy_guide(false)
	if not scene.guide_owned or scene.wallet != 1690:
		_fail("Shop purchase incorrect")
		return
	scene._buy_guide(false)
	if scene.wallet != 1690:
		_fail("Duplicate purchase")
		return
	scene._load_stage(6)
	scene._apply_tool(0)
	scene._set_tool(1)
	scene.dragged = 0
	scene._finish_drag(scene.camera.unproject_position(scene.wires[0].target) + Vector2(35, 0))
	if not scene.wires[0].routed:
		_fail("Upgraded guide did not expand snap tolerance")
		return
	scene.korean = true
	scene._apply_language()
	if scene.tool_buttons[0].text != "1  분리" or scene.stage_label.text != "07 / 게이밍 책상":
		_fail("Korean labels incorrect")
		return
	scene._show_menu()
	if not scene.in_menu or scene._eligible(1):
		_fail("Menu did not block work input")
		return
	print("PASS: eight jobs, six tools, title, shop, language, power, custom waypoints and comparison")
	quit(0)

func _fail(message: String) -> void:
	push_error(message)
	quit(1)
