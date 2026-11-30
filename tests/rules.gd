extends SceneTree
const Rules = preload("res://scripts/alpha_rules.gd")
func _initialize() -> void:
	if not Rules.compatible(1, 1, 1) or Rules.compatible(1, 0, 1) or Rules.compatible(1, 1, 0) or Rules.compatible(6, 6, -1):
		push_error("Connector key validation")
		quit(1)
		return
	if Rules.evaluate(5, 6, 24, 1.0) != 0 or Rules.evaluate(6, 6, 24, 1.0) != 100 or Rules.grade(100) != "S" or Rules.evaluate(6, 6, 48, 0.5) >= Rules.evaluate(6, 6, 24, 1.0):
		push_error("Score validation")
		quit(1)
		return
	print("PASS: keyed connectors and quality scoring")
	quit(0)
