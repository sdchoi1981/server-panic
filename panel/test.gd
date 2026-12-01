extends SceneTree
const Panel=preload("res://panel/panel.gd")
const Levels=preload("res://panel/levels.gd")
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var game=Panel.new()
	game.test_mode=true
	root.add_child(game)
	await process_frame
	for n in range(1,11):
		game.start_level(n)
		assert(game.level==n and game.wires.size()==Levels.count_for(n))
		assert(not game.complete)
		var initial: PackedVector3Array=game.wires[0].path
		assert(game.begin_drag(0,initial[3]))
		await physics_frame
		assert(not game.end_drag(Vector3(9,0,0)))
		for i in range(game.wires.size()):
			var p: PackedVector3Array=game.wires[i].path
			assert(game.begin_drag(i,p[3]))
			assert(game.end_drag(Vector3(Levels.lane(i,game.wires.size()),0,.45)))
		assert(game.complete)
		assert(game.unlocked==mini(10,n+1))
		game.toggle_comparison()
		assert(game.comparison)
		game.toggle_comparison()
		assert(not game.comparison)
	print("PASS: ten panel levels, drag validation, progression and comparison")
	quit()
