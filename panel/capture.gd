extends SceneTree
const Panel=preload("res://panel/panel.gd")
const Levels=preload("res://panel/levels.gd")
func _initialize() -> void:
	call_deferred("run")
func capture(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	assert(image.save_png("res://captures/"+name+".png")==OK)
func run() -> void:
	DirAccess.make_dir_recursive_absolute("res://captures")
	var game=Panel.new()
	game.test_mode=true
	root.add_child(game)
	game.unlocked=10
	for n in [1,4,7,10]:
		game.start_level(n)
		await capture("panel_%02d_before"%n)
		for i in range(game.wires.size()):
			var p: PackedVector3Array=game.wires[i].path
			game.begin_drag(i,p[3])
			game.end_drag(Vector3(Levels.lane(i,game.wires.size()),0,.45))
		await capture("panel_%02d_after"%n)
	print("PASS: 8 engine screenshots")
	quit()
