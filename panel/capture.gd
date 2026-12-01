extends SceneTree
const PanelGame=preload("res://panel/panel.gd")
const Levels=preload("res://panel/levels.gd")
func _initialize() -> void:
	call_deferred("run")
func capture(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://captures/"+name+".png")==OK)
func run() -> void:
	DirAccess.make_dir_recursive_absolute("res://captures")
	var game=PanelGame.new()
	game.test_mode=true
	root.add_child(game)
	game.unlocked=10
	for n in [1,4,7,10]:
		game.start_level(n)
		await capture("panel_%02d_before"%n)
		# Capture an actual physical drag state, not an authored clean path.
		var wire=game.wires[0].rope
		game.begin_drag(0,wire.points[wire.points.size()/2])
		game.target=Vector3(Levels.lane(0,game.wires.size())+.25,0,.48)
		for j in range(5):
			game.adjust_slack(-.28)
			game._physics_process(1.0/60.0)
		game.end_drag(game.target)
		await capture("panel_%02d_drag"%n)
	print("PASS: 8 engine screenshots")
	quit()
