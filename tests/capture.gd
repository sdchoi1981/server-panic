extends SceneTree
# Run with a graphical display (or xvfb), NOT --headless.
func _initialize() -> void:
	call_deferred("_run")

func _capture(filename: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var image = root.get_texture().get_image()
	var result = image.save_png("res://captures/" + filename + ".png")
	if result != OK:
		push_error("Capture failed: " + filename)
		quit(1)

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://captures"))
	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.best = ConfigFile.new()
	scene.wallet = 0
	scene.guide_owned = false
	await _capture("00_title")
	scene._start_game()
	for stage in [1, 4, 6, 7, 8]:
		scene._load_stage(stage)
		await process_frame
		if not scene.panel_open:
			scene._toggle_panel()
		await _capture("%02d_before" % stage)
		scene._toggle_close_view()
		await _capture("%02d_close" % stage)
		scene._toggle_close_view()
		for i in range(scene.wires.size()):
			scene._set_tool(0)
			scene._apply_tool(i)
			scene._set_tool(1)
			scene.dragged = i
			scene._finish_drag(scene.camera.unproject_position(scene.wires[i].target))
			scene._set_tool(2)
			scene._apply_tool(i)
			scene._set_tool(4)
			if scene._is_integrated():
				scene._apply_tool(i, i, int(scene.AlphaRules.KEYS[i]))
			else:
				scene._apply_tool(i)
		scene._test_power(false)
		if not scene.powered:
			push_error("Capture job did not complete")
			quit(1)
			return
		await _capture("%02d_after" % stage)
	quit(0)
