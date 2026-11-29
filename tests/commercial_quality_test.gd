extends SceneTree
const Simulation=preload("res://src/simulation.gd")
const Map=preload("res://src/construction_map.gd")
const Routes=preload("res://src/playthrough_routes.gd")
func check(ok: bool,message: String) -> bool:
	if not ok:
		push_error("RC29 FAIL: "+message)
		quit(1)
	return ok
func _initialize() -> void:
	var cells: Dictionary={}
	for key in Simulation.EQUIPMENT:
		var tex: AtlasTexture=Map.equipment_art(key)
		if not check(tex.atlas==Map.INDUSTRIAL_ATLAS and tex.region.size==Vector2(256,256) and not cells.has(tex.region.position),"new unique atlas cell "+key):
			return
		cells[tex.region.position]=true
		# The physical base and the rendered atlas must share the same center at every zoom.
		for tile in [Vector2(12,6),Vector2(32,16),Vector2(96,48)]:
			var p:=Vector2(180,240)
			var rect: Rect2=Map.industrial_target(p,key,tile)
			if not check((rect.position+Map.industrial_anchor(key)*(rect.size.x/256.0)).distance_to(p)<0.001,"sprite ground anchor "+key):
				return
			for facing in [0,1]:
				var base: PackedVector2Array=Map.industrial_footprint(p,key,tile,facing)
				var center:=Vector2.ZERO
				for corner in base:
					center+=corner
					var delta: Vector2=(corner-p)*1.10
					if not check(absf(delta.x)/tile.x+absf(delta.y)/tile.y<1.001,"mount and contact shadow remain inside rack tile "+key):
						return
				if not check((center/4.0).distance_to(p)<0.001,"base centroid matches sprite ground anchor "+key):
					return
	var model=Simulation.new()
	model.configure_difficulty("Relaxed")
	model.rng.seed=42
	model.cash=50000
	if not check(Routes.build_to(model,{"server":3,"database":3,"network":3,"cooler":3,"generator":3}),"provision test company"):
		return
	while model.day<3:
		model.tick()
	var initial: int=model.cash
	if not check(model.decisions.accept(model) and not model.decisions.accept(model) and model.cash==initial-600,"one-time investment"):
		return
	var copy=Simulation.new()
	if not check(copy.restore(JSON.parse_string(JSON.stringify(model.snapshot(),"",false,true))) and copy.decisions.active and copy.decisions.remaining==3,"decision save round trip"):
		return
	copy.decisions.tick(copy)
	if not check(copy.decisions.remaining==3,"cannot settle same day"):
		return
	for i in range(3):
		copy.tick()
	if not check(copy.decisions.successes==1 and not copy.decisions.active,"daily real operating success"):
		return
	var after: int=copy.cash
	copy.decisions.tick(copy)
	if not check(copy.cash==after,"no duplicate settlement"):
		return
	var weak=Simulation.new()
	weak.day=3
	if not check(weak.decisions.accept(weak),"accept risk"):
		return
	weak.day+=1
	weak.uptime=40.0
	weak.decisions.tick(weak)
	if not check(weak.decisions.failures==1 and not weak.decisions.active,"failed requirement"):
		return
	var scenario=Simulation.new()
	scenario.start_scenario("c1")
	scenario.day=3
	if not check(scenario.decisions.current(scenario).is_empty(),"campaign balance unchanged"):
		return
	var old: Dictionary=scenario.snapshot()
	old.erase("decisions")
	if not check(scenario.restore(old) and not scenario.decisions.active,"legacy save"):
		return
	print("RC45 grounded atlas, contact geometry and decision regression passed.")
	quit(0)
