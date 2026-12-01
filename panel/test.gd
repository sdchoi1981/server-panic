extends SceneTree
const PanelGame=preload("res://panel/panel.gd")
const Levels=preload("res://panel/levels.gd")
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var game=PanelGame.new()
	game.test_mode=true
	root.add_child(game)
	await process_frame
	for n in range(1,11):
		game.start_level(n)
		assert(game.level==n and game.wires.size()==Levels.count_for(n))
		assert(not game.complete)
		var r=game.wires[0].rope
		var original: PackedVector3Array=r.points.duplicate()
		var anchor: Vector3=r.points[0]
		var before_length: float=game.solver.length_of(r.rest)
		assert(game.begin_drag(0,original[original.size()/2]))
		game.target=Vector3(0,0,.6)
		for j in range(3):
			game._physics_process(1.0/60.0)
		assert(r.points[0]==anchor)
		assert(r.points!=original)
		game.adjust_slack(-.28)
		assert(game.solver.length_of(r.rest)<before_length)
		var released: PackedVector3Array=r.points.duplicate()
		assert(game.end_drag(game.target))
		assert(r.points==released)
		assert(game.wires[0].path==released)
		assert(not game.complete)
		# Deterministic tidy fixture checks the evaluator and unlocks, not player skill.
		for i in range(game.wires.size()):
			var wire=game.wires[i].rope
			var x:=Levels.lane(i,game.wires.size())
			for j in range(wire.points.size()):
				wire.points[j]=Vector3(x,lerpf(1.38,-1.40,float(j)/float(wire.points.size()-1)),.28)
			game.wires[i].path=wire.points.duplicate()
		game._evaluate()
		assert(game.complete and game.tidy_score==100)
		assert(game.unlocked==mini(10,n+1))
		game.toggle_comparison()
		assert(game.comparison)
		game.toggle_comparison()
		assert(not game.comparison)
	print("PASS: ten panel levels, persistent drag, slack, fixed endpoints and evaluator")
	quit()
