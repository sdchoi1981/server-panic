extends Node3D
const Levels = preload("res://panel/levels.gd")
const Rope = preload("res://scripts/cable_physics.gd")
const WorldSolver = preload("res://panel/physics.gd")
const SAVE = "user://panel_progress.cfg"
var solver = WorldSolver.new()
var ticks := 0
var tidy_score := 0
var level := 1
var unlocked := 1
var moves := 0
var wires: Array[Dictionary] = []
var board: Node3D
var cam: Camera3D
var hud: Label
var status: Label
var next_button: Button
var level_select: OptionButton
var active := -1
var particle := -1
var target := Vector3.ZERO
var rope
var initial_paths: Array[PackedVector3Array] = []
var comparison := false
var complete := false
var solids: Array[AABB] = []
var test_mode := false
var hint: Label
var material_cache := {}
func material(color: Color,metal: float = 0.0,rough: float = .62) -> StandardMaterial3D:
	var key := str(color)+str(metal)+str(rough)
	if material_cache.has(key):
		return material_cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metal
	m.roughness = rough
	material_cache[key] = m
	return m
func box(parent: Node3D, at: Vector3, size: Vector3, color: Color, metal: float = 0.0) -> MeshInstance3D:
	var obj := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	obj.mesh = mesh
	obj.material_override = material(color,metal)
	obj.position = at
	parent.add_child(obj)
	return obj
func cylinder(parent: Node3D,at: Vector3,radius: float,height: float,color: Color) -> MeshInstance3D:
	var obj := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 24
	obj.mesh = mesh
	obj.material_override = material(color,.45,.44)
	obj.position = at
	parent.add_child(obj)
	return obj
func screw(at: Vector3) -> void:
	var head := cylinder(board,at,.065,.035,Color("#b8b8b4"))
	head.rotation.x = PI/2
	box(board,at+Vector3(0,0,.022),Vector3(.082,.013,.007),Color("#545c61"))
	box(board,at+Vector3(0,0,.023),Vector3(.013,.082,.007),Color("#545c61"))
func label3d(at: Vector3,content: String,size: int=32) -> void:
	var l := Label3D.new()
	l.position = at
	l.text = content
	l.font_size = size
	l.pixel_size = .0034
	l.modulate = Color("#64615b")
	l.no_depth_test = false
	board.add_child(l)
func _ready() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("#ccc4b6")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("#f5e9dc")
	e.ambient_light_energy = .7
	env.environment = e
	add_child(env)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-27,-32,0)
	light.light_color = Color("#fff1db")
	light.light_energy = 1.6
	light.shadow_enabled = true
	add_child(light)
	var fill := OmniLight3D.new()
	fill.position = Vector3(3,-2,5)
	fill.omni_range = 12
	fill.light_energy = .65
	add_child(fill)
	cam = Camera3D.new()
	add_child(cam)
	cam.position = Vector3(0,.0,12)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 5.9
	cam.current = true
	cam.look_at(Vector3.ZERO)
	box(self,Vector3(0,0,-.6),Vector3(18,12,.3),Color("#b8ac98"))
	var cfg := ConfigFile.new()
	if not test_mode and cfg.load(SAVE)==OK:
		unlocked = clampi(int(cfg.get_value("progress","unlocked",1)),1,10)
	_build_ui()
	start_level(1)
func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var ui := Control.new()
	layer.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var top := PanelContainer.new()
	ui.add_child(top)
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 22
	top.offset_right = -22
	top.offset_top = 16
	top.offset_bottom = 70
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#f8f5ee")
	style.set_corner_radius_all(12)
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	top.add_theme_stylebox_override("panel",style)
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation",16)
	top.add_child(bar)
	hud = Label.new()
	hud.add_theme_color_override("font_color",Color("#283631"))
	hud.add_theme_font_size_override("font_size",21)
	hud.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(hud)
	level_select = OptionButton.new()
	bar.add_child(level_select)
	for i in range(10):
		level_select.add_item("Level %02d" % (i+1),i+1)
	level_select.item_selected.connect(func(i: int): start_level(i+1))
	var reset := Button.new()
	reset.text = "Restart"
	bar.add_child(reset)
	reset.pressed.connect(func(): start_level(level))
	var compare := Button.new()
	compare.text = "Before / After"
	bar.add_child(compare)
	compare.pressed.connect(toggle_comparison)
	next_button = Button.new()
	next_button.text = "Next level"
	bar.add_child(next_button)
	next_button.pressed.connect(func(): start_level(mini(level+1,10)))
	var foot := PanelContainer.new()
	ui.add_child(foot)
	foot.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	foot.offset_left = 22
	foot.offset_right = -22
	foot.offset_top = -88
	foot.offset_bottom = -18
	foot.add_theme_stylebox_override("panel",style.duplicate())
	var col := VBoxContainer.new()
	foot.add_child(col)
	status = Label.new()
	status.add_theme_color_override("font_color",Color("#283631"))
	status.add_theme_font_size_override("font_size",20)
	col.add_child(status)
	hint = Label.new()
	hint.add_theme_color_override("font_color",Color("#58645c"))
	hint.text = "Drag any part of a cable. Wheel up: take in slack. Wheel down: feed slack. Esc: release."
	col.add_child(hint)
func start_level(n: int) -> void:
	if n<1 or n>unlocked or n>10:
		return
	active = -1
	rope = null
	if is_instance_valid(board):
		remove_child(board)
		board.queue_free()
	board = Node3D.new()
	add_child(board)
	level = n
	moves = 0
	complete = false
	comparison = false
	wires.clear()
	initial_paths.clear()
	solids.clear()
	var steel := Color("#a2a7a3")
	var edge := Color("#d0cec5")
	box(board,Vector3(0,0,-.16),Vector3(6.8,4.30,.25),steel,.55)
	for x in [-3.38,3.38]:
		box(board,Vector3(x,0,.12),Vector3(.16,4.38,.68),edge,.45)
	for y in [-2.12,2.12]:
		box(board,Vector3(0,y,.12),Vector3(6.80,.16,.68),edge,.45)
	box(board,Vector3(0,0,-.015),Vector3(6.48,4.02,.06),Color("#c4c1b6"),.38)
	for x in [-3.12,3.12]:
		for y in [-1.88,1.88]:
			screw(Vector3(x,y,.09))
	for y in [-1.62,1.62]:
		box(board,Vector3(0,y,.09),Vector3(5.98,.30,.14),Color("#777f7b"),.6)
	var count := Levels.count_for(level)
	for i in range(count):
		var x := Levels.lane(i,count)
		var c: Color = Levels.COLORS[i % Levels.COLORS.size()]
		for y in [-1.60,1.60]:
			box(board,Vector3(x,y,.17),Vector3(.34,.35,.30),Color("#e4e0d6"))
			box(board,Vector3(x,y+(.13 if y>0 else -.13),.34),Vector3(.23,.08,.08),c)
			screw(Vector3(x,y,.35))
		label3d(Vector3(x,1.91,.08),"%02d" % (i+1),25)
		box(board,Vector3(x,0,.058),Vector3(.025,2.50,.025),c.darkened(.24))
		for y in [-.78,.0,.78]:
			for side in [-1,1]:
				box(board,Vector3(x+side*.09,y,.12),Vector3(.035,.18,.13),Color("#989c96"))
		var m := MeshInstance3D.new()
		m.material_override = material(c,0.0,.37)
		board.add_child(m)
		var path := Levels.messy_path(i,count,level)
		initial_paths.append(path.duplicate())
		var physical = Rope.new()
		physical.reset(path,.044)
		physical.pin(0,physical.points[0])
		physical.pin(physical.points.size()-1,physical.points[-1])
		wires.append({"mesh":m,"path":physical.points.duplicate(),"done":false,"color":c,"rope":physical,"memory":solver.remember(physical.points),"max_length":solver.length_of(physical.rest)})
		initial_paths[i]=physical.points.duplicate()
		_draw_wire(i,wires[i].path)
	# Solid bounds and a rigid backing for the existing Jolt ray query.
	var backing := StaticBody3D.new()
	backing.collision_layer = 2
	backing.collision_mask = 0
	var shape := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(6.5,4.0,.15)
	shape.shape = bs
	backing.position = Vector3(0,0,-.09)
	backing.add_child(shape)
	board.add_child(backing)
	solids.append(AABB(Vector3(-3.25,-2,-.16),Vector3(6.5,4,.15)))
	_refresh()
func _draw_wire(i: int,path: PackedVector3Array) -> void:
	if path.size()<2:
		return
	var mesh := ImmediateMesh.new()
	var radius := .044
	# Smooth the authored or simulated polyline with a cubic interpolant.
	var curve := Curve3D.new()
	for j in range(path.size()):
		var tangent := (path[mini(j+1,path.size()-1)]-path[maxi(j-1,0)])/6.0
		curve.add_point(path[j],-tangent,tangent)
	curve.bake_interval = .095
	var pts := curve.get_baked_points()
	if pts.size()<2:
		return
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in range(pts.size()-1):
		var t := (pts[j+1]-pts[j]).normalized()
		if t.length_squared()<.00001:
			continue
		var u := t.cross(Vector3.FORWARD).normalized()
		if u.length_squared()<.00001:
			u = Vector3.RIGHT
		var v := t.cross(u).normalized()
		for k in range(8):
			var a := float(k)*TAU/8.0
			var b := float(k+1)*TAU/8.0
			var na := u*cos(a)+v*sin(a)
			var nb := u*cos(b)+v*sin(b)
			for item in [[pts[j]+radius*na,na],[pts[j+1]+radius*na,na],[pts[j+1]+radius*nb,nb],[pts[j]+radius*na,na],[pts[j+1]+radius*nb,nb],[pts[j]+radius*nb,nb]]:
				mesh.surface_set_normal(item[1])
				mesh.surface_add_vertex(item[0])
	mesh.surface_end()
	wires[i].mesh.mesh = mesh
func _refresh() -> void:
	var done := 0
	for w in wires:
		if w.done:
			done += 1
	hud.text = "CABLE CLEANUP  /  %02d     %d / %d   ·   %d%% tidy" % [level,done,wires.size(),tidy_score]
	for i in range(10):
		level_select.set_item_disabled(i,i+1>unlocked)
	level_select.select(level-1)
	next_button.disabled = not complete or level>=10
	status.text = ("Perfectly tidy!  ·  Level complete" if complete else "Arrange the cables inside the panel") if active<0 else "Shape the cable · wheel adjusts slack"
func _mouse_world(p: Vector2,z: float) -> Vector3:
	var origin := cam.project_ray_origin(p)
	var direction := cam.project_ray_normal(p)
	return origin+direction*((z-origin.z)/direction.z)
func _pick(p: Vector2) -> int:
	var best := 22.0
	var result := -1
	for i in range(wires.size()):
		var path: PackedVector3Array = wires[i].path
		for j in range(path.size()-1):
			var a := cam.unproject_position(path[j])
			var b := cam.unproject_position(path[j+1])
			var d := p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,b))
			if d<best:
				best=d
				result=i
	return result
func begin_drag(index: int,p: Vector3) -> bool:
	if index<0 or index>=wires.size() or complete or comparison or active>=0:
		return false
	active=index
	rope=wires[index].rope
	particle=rope.closest_index(p)
	target=rope.points[particle]
	_refresh()
	return true
func adjust_slack(amount: float) -> void:
	if active<0:
		return
	var minimum: float = rope.points[0].distance_to(rope.points[-1])*1.012
	var total: float = clampf(solver.length_of(rope.rest)+amount,minimum,wires[active].max_length)
	for j in range(rope.rest.size()):
		rope.rest[j]=total/float(rope.rest.size())
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_LEFT:
			if event.pressed:
				var index := _pick(event.position)
				if index>=0:
					begin_drag(index,_mouse_world(event.position,.55))
			elif active>=0:
				end_drag(_mouse_world(event.position,.45))
		elif event.pressed and active>=0:
			if event.button_index==MOUSE_BUTTON_WHEEL_UP:
				adjust_slack(-.28)
			elif event.button_index==MOUSE_BUTTON_WHEEL_DOWN:
				adjust_slack(.28)
	elif event is InputEventMouseMotion and active>=0:
		target=_mouse_world(event.position,.45)
	elif event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE and active>=0:
		end_drag(target)
func _physics_process(delta: float) -> void:
	if complete or comparison or wires.is_empty():
		return
	if active>=0:
		target.x=clampf(target.x,-2.95,2.95)
		target.y=clampf(target.y,-1.32,1.32)
		target.z=clampf(target.z,.20,1.15)
		# Mouse is a compliant pull, not a hard teleporting pin.
	solver.step(wires,delta,active,particle,target,get_world_3d().direct_space_state)
	ticks+=1
	for i in range(wires.size()):
		wires[i].path=wires[i].rope.points.duplicate()
		if ticks%2==0:
			_draw_wire(i,wires[i].path)
	if ticks%8==0 and active<0:
		_evaluate()
func end_drag(_p: Vector3) -> bool:
	if active<0:
		return false
	# Store the actual shape at release; never replace it by a clean path.
	wires[active].memory=solver.remember(rope.points)
	wires[active].path=rope.points.duplicate()
	active=-1
	rope=null
	moves+=1
	_evaluate()
	return true
func _evaluate() -> void:
	var sum := 0.0
	var all_done := true
	for i in range(wires.size()):
		var path: PackedVector3Array=wires[i].rope.points
		var x := Levels.lane(i,wires.size())
		var mean := 0.0
		var peak := 0.0
		for p in path:
			var d := absf(p.x-x)+maxf(0.0,p.z-.48)
			mean+=d
			peak=maxf(peak,d)
		mean/=float(path.size())
		var quality := clampf(1.0-mean/.75,0.0,1.0)
		sum+=quality
		var tolerance := lerpf(.23,.15,float(level-1)/9.0)
		wires[i].done=mean<tolerance and peak<tolerance*2.0
		if not wires[i].done:
			all_done=false
	tidy_score=roundi(sum/float(wires.size())*100.0)
	if all_done and active<0:
		complete=true
		unlocked=maxi(unlocked,mini(10,level+1))
		if not test_mode:
			var cfg := ConfigFile.new()
			cfg.set_value("progress","unlocked",unlocked)
			cfg.save(SAVE)
		for i in range(wires.size()):
			_draw_wire(i,wires[i].path)
	_refresh()
func toggle_comparison() -> void:
	if not complete or active>=0:
		return
	comparison=not comparison
	for i in range(wires.size()):
		_draw_wire(i,initial_paths[i] if comparison else wires[i].path)
	status.text="Before cleanup" if comparison else "After cleanup"
