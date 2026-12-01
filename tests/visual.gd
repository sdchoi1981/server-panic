extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()
	for job in range(8):
		scene._load_stage(job)
		await process_frame
		if not scene.pc.has_node("WorkshopArt"):
			_fail("Missing art at job %d" % job)
			return
		if scene.display_surfaces.size() != (2 if job == 7 else (1 if job == 6 else 0)):
			_fail("Display count incorrect")
			return
		var start = scene.camera.projection
		scene._toggle_close_view()
		if scene.camera.projection == start:
			_fail("Camera mode not switched")
			return
		var distance = scene.view_distance
		scene._zoom_view(-0.35)
		if scene.view_distance >= distance:
			_fail("Perspective zoom not applied")
			return
		scene._toggle_close_view()
		if scene.camera.projection != start:
			_fail("Overview not restored")
			return
		if job >= 6:
			for screen in scene.display_surfaces:
				if screen.material_override.albedo_texture != null:
					_fail("Unpowered screen has wallpaper")
					return
			scene._light_displays()
			for screen in scene.display_surfaces:
				if screen.material_override.albedo_texture == null:
					_fail("Powered screen lacks wallpaper")
					return
	print("PASS: visual layer, camera modes and monitor materials")
	quit(0)

func _fail(message: String) -> void:
	push_error(message)
	quit(1)
