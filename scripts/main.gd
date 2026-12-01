extends Node3D
## Procedural 3D cable-routing prototype. All assets are generated at runtime.

const WorkshopArt = preload("res://scripts/workshop_art.gd")
const AlphaRules = preload("res://scripts/alpha_rules.gd")
const REAR_OFFSET = 8.4
var pending_connector := -1
var plug_turn := 0
var final_score := 0
var close_view := false
var bundles: Dictionary = {}
var next_bundle_id := 0
var interaction_model: Node3D
var action_time := 0.0
var action_point := Vector3.ZERO
var action_tool := 0
var completion_banner: Label
var completion_tween: Tween
var view_focus := Vector3(-0.65, -0.45, 0.0)
var view_distance := 10.0
var panning := false
var display_surfaces: Array[MeshInstance3D] = []

const CablePhysics = preload("res://scripts/cable_physics.gd")
var ropes: Dictionary = {}
var grab_indices: Dictionary = {}
var rope_frame := 0

const CableConstraints = preload("res://scripts/cable_constraints.gd")
const MAX_ANCHORS = 8
const MIN_DEPTH = 0.10
const MAX_DEPTH = 1.55
var route_depth = 0.71
var solid_obstacles: Array[AABB] = []
var cable_texture: ImageTexture

const STAGES = [
	{"name": "01 / First build", "count": 4, "rear": false, "reward": 120},
	{"name": "02 / RGB gaming PC", "count": 6, "rear": false, "reward": 180},
	{"name": "03 / Creator workstation", "count": 8, "rear": false, "reward": 260},
	{"name": "04 / Compact PC - rear", "count": 4, "rear": true, "reward": 160},
	{"name": "05 / Gaming PC - rear", "count": 6, "rear": true, "reward": 240},
	{"name": "06 / Workstation - rear", "count": 8, "rear": true, "reward": 320},
	{"name": "07 / Gaming desk", "count": 6, "rear": false, "desk": true, "reward": 280},
	{"name": "08 / Dual monitor desk", "count": 8, "rear": false, "desk": true, "reward": 380},
	{"name": "09 / Full PC service", "count": 6, "rear": false, "integrated": true, "reward": 480}
]
const DESK_NAMES = ["Monitor power", "DisplayPort", "Keyboard USB", "Mouse USB", "Speaker power", "Headset", "Ethernet", "USB hub"]
const KO_NAMES = ["01 / 첫 조립 PC", "02 / RGB 게이밍 PC", "03 / 크리에이터 PC", "04 / 소형 PC 후면", "05 / 게이밍 PC 후면", "06 / 워크스테이션 후면", "07 / 게이밍 책상", "08 / 듀얼 모니터 책상", "09 / PC 통합 배선"]
const KO_TOOLS = ["분리", "배선", "벨크로", "케이블 타이", "재연결", "고정 해제"]
const KO_HINTS = ["연결된 케이블을 클릭하세요.", "분리한 케이블을 가이드까지 드래그하세요.", "배선한 케이블에 벨크로를 부착하세요.", "배선한 케이블에 타이를 부착하세요.", "고정한 케이블을 다시 연결하세요.", "재연결하기 전 고정 장치를 제거하세요."]
var korean = false
var in_menu = true
var guide_owned = false
var menu: ColorRect
var ui_root: Control
var shop: PanelContainer
var shop_label: Label
var buy_button: Button
var language_button: Button
var audio: AudioStreamPlayer
var drag_goal: Vector3
var drag_velocity = Vector3.ZERO
var draft_anchors = PackedVector3Array()
var anchor_root: Node3D
var route_label: Label
var material_cache: Dictionary = {}
var plug_tweens: Dictionary = {}
var labels: Dictionary = {}
const TOOLS = ["Unplug", "Route", "Velcro", "Cable tie", "Reconnect", "Release tie"]
var tool = 0
var tool_picker: OptionButton
var panel_button: Button
var compare_button: Button
var wallet_label: Label
var panel_mesh: MeshInstance3D
var panel_open = true
var comparing = false
var wallet = 0
const CABLE_NAMES = ["24-pin ATX", "CPU EPS", "GPU PCIe", "SATA power", "Front USB", "Fan PWM", "RGB lighting", "Front audio"]
const COLORS = [Color("61d9ed"), Color("ff9b76"), Color("e6cb77"), Color("a99bf4"), Color("6ed6a2"), Color("f08aaa"), Color("8db8ff"), Color("e9e5da")]
const WIRE_Z = 0.71
const WIRE_RADII = [0.065, 0.048, 0.055, 0.036, 0.042, 0.025, 0.025, 0.024]
const TOOL_HINTS = ["Click a connected cable to unplug it.", "Drag a loose cable to its highlighted guide.", "Click a routed cable to apply a reusable strap.", "Click a routed cable to attach a slim tie.", "Click a secured cable to reconnect it.", "Remove a strap or cut a tie before reconnecting."]
var tool_buttons: Array[Button] = []
var job_picker: OptionButton
var tool_hint: Label
var stage = 0
var wires: Array[Dictionary] = []
var dragged = -1
var hover_index = -1
var moves = 0
var powered = false
var yaw = 0.24
var pitch = 0.16
var orbiting = false
var camera: Camera3D
var pc: Node3D
var wire_root: Node3D
var stats: Label
var detail: Label
var status: Label
var progress: ProgressBar
var power_button: Button
var next_button: Button
var stage_label: Label
var lights: Array[MeshInstance3D] = []
var original_light_materials: Array[Material] = []
var best = ConfigFile.new()

func _ready() -> void:
	_make_cable_texture()
	best.load("user://scores.cfg")
	wallet = int(best.get_value("career", "wallet", 0))
	guide_owned = bool(best.get_value("career", "guide", false))
	korean = bool(best.get_value("settings", "korean", false))
	var world = WorldEnvironment.new()
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("403c39")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("e8d9c9")
	env.ambient_light_energy = 0.55
	world.environment = env
	add_child(world)
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-30, -30, 0)
	sun.light_energy = 1.30
	sun.light_color = Color("fff0d9")
	sun.shadow_bias = 0.06
	sun.shadow_enabled = true
	add_child(sun)
	var rim = OmniLight3D.new()
	rim.position = Vector3(-4, 3, 4)
	rim.light_color = Color("a9c9fa")
	rim.omni_range = 12
	rim.light_energy = 0.65
	add_child(rim)
	var fill = OmniLight3D.new()
	fill.position = Vector3(4, 1.5, 5)
	fill.light_color = Color("ffe0bd")
	fill.omni_range = 14
	fill.light_energy = 1.15
	fill.shadow_enabled = true
	add_child(fill)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 8.6
	add_child(camera)
	camera.make_current()
	_update_camera()
	_make_ui()
	_make_audio()
	_make_menu()
	_load_stage(0)
	_apply_language()
	_show_menu()

func _material(color: Color, glow: bool = false) -> StandardMaterial3D:
	var key = str(color) + str(glow)
	if material_cache.has(key):
		return material_cache[key]
	var m = StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.52
	m.metallic = 0.18 if not glow else 0.0
	if glow:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = 0.55
	material_cache[key] = m
	return m

func _box(parent: Node3D, pos: Vector3, size: Vector3, color: Color, glow: bool = false) -> MeshInstance3D:
	var node = MeshInstance3D.new()
	var mesh = BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.material_override = _material(color, glow)
	parent.add_child(node)
	node.position = pos
	return node

func _cylinder(parent: Node3D, pos: Vector3, radius: float, depth: float, color: Color, glow: bool = false) -> MeshInstance3D:
	var node = MeshInstance3D.new()
	var mesh = CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = depth
	mesh.radial_segments = 32
	node.mesh = mesh
	node.material_override = _material(color, glow)
	parent.add_child(node)
	node.position = pos
	node.rotation_degrees.x = 90
	return node

func _label3(parent: Node3D, pos: Vector3, value: String, color: Color, size: int = 36) -> void:
	var l = Label3D.new()
	l.text = value
	l.font_size = size
	l.pixel_size = 0.005
	l.modulate = color
	l.outline_size = 0
	parent.add_child(l)
	l.position = pos

func _fan_blades(pos: Vector3, radius: float, count: int) -> void:
	# Curved fan blade strips: one mesh instead of a cluster of flat boxes.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for blade in range(count):
		var phase := TAU * float(blade) / float(count)
		for j in range(9):
			var t0 := float(j) / 9.0
			var t1 := float(j + 1) / 9.0
			var a := _blade_point(phase, t0, 0.0, radius)
			var b := _blade_point(phase, t0, 1.0, radius)
			var c := _blade_point(phase, t1, 0.0, radius)
			var d := _blade_point(phase, t1, 1.0, radius)
			for vertex in [a, c, b, b, c, d]:
				st.add_vertex(vertex)
	st.generate_normals()
	var node := MeshInstance3D.new()
	node.mesh = st.commit()
	var mat := _material(Color("575e66")).duplicate() as StandardMaterial3D
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.61
	node.material_override = mat
	pc.add_child(node)
	node.position = pos

func _blade_point(phase: float, t: float, edge: float, radius: float) -> Vector3:
	var angle := phase + 0.62 * t * t + edge * (0.38 - 0.12 * t)
	var r := radius * (0.27 + 0.73 * t)
	return Vector3(cos(angle) * r, sin(angle) * r, 0.018 * sin(PI * t) + 0.022 * edge)

func _fan(pos: Vector3) -> void:
	_cylinder(pc, pos, 0.43, 0.12, Color("24292e"))
	# Real ring shape rather than a solid disk, with the original power-state API.
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.33
	torus.outer_radius = 0.39
	torus.rings = 48
	torus.ring_segments = 12
	ring.mesh = torus
	ring.material_override = _material(Color("656b73"))
	pc.add_child(ring)
	ring.position = pos + Vector3(0, 0, 0.07)
	ring.rotation_degrees.x = 90
	lights.append(ring)
	_cylinder(pc, pos + Vector3(0, 0, 0.05), 0.32, 0.04, Color("15191d"))
	_fan_blades(pos + Vector3(0, 0, 0.12), 0.32, 9)
	_cylinder(pc, pos + Vector3(0, 0, 0.18), 0.10, 0.05, Color("89909a"))

func _screw(pos: Vector3) -> void:
	_cylinder(pc, pos, 0.055, 0.035, Color("9da8b2"))
	_box(pc, pos + Vector3(0, 0, 0.021), Vector3(0.065, 0.012, 0.007), Color("263039"))
	_box(pc, pos + Vector3(0, 0, 0.023), Vector3(0.012, 0.065, 0.007), Color("263039"))

func _detail_case(rear: bool) -> void:
	# Small mechanical features, all original procedural geometry.
	for x in [-3.65, 3.65]:
		for y in [-2.23, 2.23]:
			_screw(Vector3(x, y, 0.74))
	for i in range(23):
		_box(pc, Vector3(-3.2 + i * 0.29, 2.38, 0.74), Vector3(0.15, 0.035, 0.018), Color("10161c"))
	for y in [-1.55, -0.55, 0.45, 1.45]:
		for dy in [-0.31, 0.31]:
			_box(pc, Vector3(3.16, y + dy, 0.32), Vector3(0.70, 0.045, 0.10), Color("88939c"))
	if rear:
		for x in [-2.7, -0.9]:
			for dx in [-0.48, 0.48]:
				for y in [-1.09, -0.41]:
					_screw(Vector3(x + dx, y, 0.18))
			_box(pc, Vector3(x, -1.16, 0.14), Vector3(0.7, 0.07, 0.10), Color("c5a867"))
		for i in range(12):
			_box(pc, Vector3(-3.32, -1.15 + i * 0.26, 0.02), Vector3(0.11, 0.11, 0.09), Color("97a5b0"))
		return
	# Motherboard solder pads, VRM heat spreaders and chipset.
	for i in range(10):
		_box(pc, Vector3(-3.42, -0.10 + i * 0.17, 0.06), Vector3(0.12, 0.10, 0.09), Color("29323a"))
		_cylinder(pc, Vector3(-3.22, -0.10 + i * 0.17, 0.07), 0.047, 0.13, Color("b4b9ba"))
	for i in range(11):
		_box(pc, Vector3(-3.10 + i * 0.13, 1.66, 0.16), Vector3(0.09, 0.31, 0.24), Color("697986"))
	for i in range(9):
		_box(pc, Vector3(-0.86 + i * 0.078, -0.18, 0.1), Vector3(0.047, 0.26, 0.17), Color("87939c"))
	for i in range(12):
		var x = -3.34 + i * 0.25
		_box(pc, Vector3(x, -1.14, 0.12), Vector3(0.14, 0.035, 0.045), Color("c2a36d"))
	# GPU cooling fins and fan blades.
	for i in range(24):
		_box(pc, Vector3(-3.27 + i * 0.135, -0.41, 0.42), Vector3(0.055, 0.045, 0.19), Color("9aa6af"))
	for x in [-2.76, -1.68, -0.60]:
		_fan_blades(Vector3(x, -0.75, 0.54), 0.218, 9)
	_label3(pc, Vector3(-1.65, -0.39, 0.55), "VECTOR  •  GRAPHICS", Color("d5e1e7"), 20)
	for i in range(12):
		_box(pc, Vector3(-2.65 + i * 0.17, -2.15, 0.40), Vector3(0.09, 0.035, 0.02), Color("131d25"))

func _build_case() -> void:
	var dark = Color("18242e")
	var rail = Color("354857")
	_box(pc, Vector3(0, 0, -0.34), Vector3(7.7, 4.85, 0.20), dark)
	_box(pc, Vector3(0, -2.38, 0.10), Vector3(7.8, 0.17, 1.22), rail)
	_box(pc, Vector3(0, 2.38, 0.10), Vector3(7.8, 0.17, 1.22), rail)
	for x in [-3.8, 3.8]:
		_box(pc, Vector3(x, 0, 0.10), Vector3(0.15, 4.7, 1.22), rail)
	for x in [-2.8, 2.8]:
		_box(pc, Vector3(x, -2.57, 0), Vector3(0.65, 0.18, 0.9), dark)
	_box(pc, Vector3(-1.60, 0.22, -0.10), Vector3(3.85, 3.55, 0.17), Color("253737"))
	for i in range(10):
		_box(pc, Vector3(-3.28 + i * 0.33, 1.71, 0.01), Vector3(0.18, 0.10, 0.08), Color("a8a6a0"))
	_box(pc, Vector3(-2.24, 0.85, 0.10), Vector3(1.35, 1.35, 0.26), Color("4f616e"))
	for i in range(10):
		_box(pc, Vector3(-2.81 + i * 0.126, 0.85, 0.28), Vector3(0.055, 1.12, 0.10), Color("879ca9"))
	_fan(Vector3(-2.24, 0.85, 0.37))
	for i in range(4):
		_box(pc, Vector3(-0.98 + i * 0.19, 0.95, 0.10), Vector3(0.13, 1.37, 0.28), Color("3a4856"))
		lights.append(_box(pc, Vector3(-0.98 + i * 0.19, 0.95, 0.26), Vector3(0.085, 1.25, 0.05), Color("536c7a")))
	_box(pc, Vector3(-1.65, -0.75, 0.18), Vector3(3.48, 0.72, 0.46), Color("2e3d48"))
	for x in [-2.76, -1.68, -0.60]:
		_cylinder(pc, Vector3(x, -0.75, 0.43), 0.29, 0.08, Color("536676"))
		_cylinder(pc, Vector3(x, -0.75, 0.49), 0.23, 0.08, Color("1c2a35"))
		_cylinder(pc, Vector3(x, -0.75, 0.55), 0.07, 0.06, Color("92a5b1"))
	_box(pc, Vector3(-1.7, -1.88, 0.03), Vector3(3.55, 0.65, 0.65), Color("232a32"))
	_label3(pc, Vector3(-1.7, -1.88, 0.40), "POWER SUPPLY", Color("a0bac9"), 38)
	for y in [-1.55, -0.55, 0.45, 1.45]:
		_box(pc, Vector3(3.16, y, 0.08), Vector3(0.70, 0.65, 0.35), Color("354652"))
		_box(pc, Vector3(3.16, y, 0.28), Vector3(0.52, 0.10, 0.035), Color("718996"))
	_label3(pc, Vector3(1.60, 2.07, 0.12), "CABLE CHANNEL", Color("9ab4c5"), 34)
	_box(pc, Vector3(1.60, 0, -0.04), Vector3(2.1, 3.85, 0.21), Color("111f2a"))
	_box(pc, Vector3(1.60, 0, 0.24), Vector3(2.15, 0.26, 0.16), Color("435768"))
	for y in [-1.72, 1.72]:
		_box(pc, Vector3(1.60, y, 0.28), Vector3(2.05, 0.26, 0.25), Color("354857"))
	if stage >= 1:
		_fan(Vector3(-3.13, -1.65, 0.35))
	if stage >= 2:
		_box(pc, Vector3(-1.9, -1.32, 0.30), Vector3(2.1, 0.18, 0.22), Color("7c929c"))
	_box(pc, Vector3(0, -2.83, -0.35), Vector3(9.5, 0.23, 2.2), Color("273746"))

func _build_rear_case() -> void:
	# A separate rear-side workbench: mounting tray, grommets, SSDs and PSU bay.
	_box(pc, Vector3(0, 0, -0.34), Vector3(7.7, 4.85, 0.2), Color("26333e"))
	for x in [-3.8, 3.8]:
		_box(pc, Vector3(x, 0, 0.08), Vector3(0.15, 4.85, 1.18), Color("657482"))
	for y in [-2.38, 2.38]:
		_box(pc, Vector3(0, y, 0.08), Vector3(7.8, 0.15, 1.18), Color("657482"))
	_box(pc, Vector3(-1.6, 0.55, -0.14), Vector3(3.8, 3.2, 0.16), Color("465660"))
	_box(pc, Vector3(-1.8, 1.05, -0.02), Vector3(1.65, 1.45, 0.16), Color("192630"))
	_label3(pc, Vector3(-1.8, 1.05, 0.12), "CPU BACKPLATE", Color("a0bac9"), 34)
	for x in [-2.7, -0.9]:
		_box(pc, Vector3(x, -0.75, 0.04), Vector3(1.22, 0.86, 0.18), Color("263b49"))
		_label3(pc, Vector3(x, -0.75, 0.16), "SSD", Color("a0bac9"))
	_box(pc, Vector3(-1.6, -1.85, 0.04), Vector3(3.65, 0.62, 0.66), Color("202d36"))
	_label3(pc, Vector3(-1.6, -1.85, 0.42), "PSU / CABLE BAY", Color("a0bac9"), 34)
	_box(pc, Vector3(1.6, 0, -0.04), Vector3(2.1, 3.85, 0.21), Color("111f2a"))
	for y in [-1.72, 0.0, 1.72]:
		_box(pc, Vector3(1.6, y, 0.28), Vector3(2.1, 0.22, 0.22), Color("596b78"))
	for y in [-1.55, -0.55, 0.45, 1.45]:
		_box(pc, Vector3(3.12, y, 0.03), Vector3(0.55, 0.50, 0.12), Color("101a22"))
	_label3(pc, Vector3(1.6, 2.06, 0.15), "REAR ROUTING", Color("9ab4c5"), 34)
	_box(pc, Vector3(0, -2.83, -0.35), Vector3(9.5, 0.23, 2.2), Color("273746"))
	lights.append(_box(pc, Vector3(3.22, 2.07, 0.25), Vector3(0.2, 0.13, 0.08), Color("657482")))

func _is_integrated() -> bool:
	return bool(STAGES[stage].get("integrated", false))

func _portal(i: int) -> Vector3:
	return Vector3(REAR_OFFSET * 0.5, 1.55 - float(i) * 0.48, WIRE_Z)

func _build_integrated_rear() -> void:
	# Unfolded service view of the same chassis; the cable remains a single mesh
	# and rope crossing the shared pass-through. This is not a second PC.
	var front := pc
	var rear := Node3D.new()
	rear.name = "RearServiceView"
	front.add_child(rear)
	rear.position.x = REAR_OFFSET
	pc = rear
	_build_rear_case()
	_detail_case(true)
	_refine_chassis(true)
	pc = front
	_label3(pc, Vector3(0, 2.72, 0.4), "FRONT / COMPONENTS", Color("e8d2ae"), 38)
	_label3(pc, Vector3(REAR_OFFSET, 2.72, 0.4), "REAR / ROUTING", Color("e8d2ae"), 38)
	for i in range(int(STAGES[stage]["count"])):
		var pos := _portal(i)
		_box(pc, pos - Vector3(0, 0, 0.20), Vector3(0.46, 0.35, 0.12), Color("34383d"))
		_box(pc, pos - Vector3(0, 0, 0.12), Vector3(0.30, 0.14, 0.04), Color("957958"))
	_label3(pc, Vector3(REAR_OFFSET * 0.5, 2.05, 0.4), "PASS", Color("dec5a3"), 25)

func _is_desk() -> bool:
	return bool(STAGES[stage].get("desk", false))

func _build_desk() -> void:
	# Front-facing work view of the desk and cable tray; all geometry is original.
	var wood = Color("95745c")
	_box(pc, Vector3(0, 0.38, -0.65), Vector3(8.4, 0.22, 2.1), wood)
	_box(pc, Vector3(0, -2.60, -0.65), Vector3(9.2, 0.18, 2.7), Color("414b56"))
	for x in [-3.7, 3.7]:
		_box(pc, Vector3(x, -1.10, -0.42), Vector3(0.22, 2.9, 0.85), Color("303b46"))
	var screens = [-1.55, 0.65] if stage == 7 else [-0.75]
	for x in screens:
		_box(pc, Vector3(x, 1.50, -0.45), Vector3(2.04, 1.25, 0.18), Color("171f2b"))
		_box(pc, Vector3(x, 1.50, -0.33), Vector3(1.88, 1.08, 0.055), Color("3b6581"))
		var display = _box(pc, Vector3(x, 1.50, -0.28), Vector3(1.72, 0.94, 0.025), Color("22262e"))
		lights.append(display)
		display_surfaces.append(display)
		_box(pc, Vector3(x, 0.68, -0.45), Vector3(0.14, 0.48, 0.15), Color("394651"))
	_box(pc, Vector3(-2.85, 0.69, -0.22), Vector3(1.45, 0.11, 0.52), Color("202a35"))
	for i in range(10):
		for j in range(3):
			_box(pc, Vector3(-3.46+i*0.135, 0.76, -0.39+j*0.14), Vector3(0.105, 0.035, 0.105), Color("80969f"))
	_box(pc, Vector3(3.12, 1.37, -0.35), Vector3(0.85, 1.8, 0.95), Color("252f3b"))
	for y in [0.86, 1.40, 1.94]:
		_cylinder(pc, Vector3(3.12, y, 0.15), 0.23, 0.06, Color("60818d"))
	_box(pc, Vector3(0, -0.16, 0.08), Vector3(6.7, 0.46, 0.36), Color("283846"))
	for i in range(22):
		_box(pc, Vector3(-3.2+i*0.30, -0.16, 0.28), Vector3(0.06, 0.28, 0.055), Color("526574"))
	_box(pc, Vector3(1.6, -1.78, 0.25), Vector3(2.5, 0.35, 0.23), Color("d2d8d6"))
	for i in range(8):
		_cylinder(pc, Vector3(0.68+i*0.26, -1.78, 0.39), 0.083, 0.035, Color("333e45"))
	_label3(pc, Vector3(-1.55, -0.16, 0.33), "UNDER DESK TRAY", Color("adc1c8"), 26)

func _t(en: String, ko: String) -> String:
	return ko if korean else en

func _cable_name(i: int) -> String:
	return DESK_NAMES[i] if _is_desk() else CABLE_NAMES[i]

func _tool_name() -> String:
	return KO_TOOLS[tool] if korean else TOOLS[tool]

func _stage_name(i: int) -> String:
	return KO_NAMES[i] if korean else STAGES[i]["name"]

func _set_tool(index: int) -> void:
	if dragged >= 0:
		for j in range(tool_buttons.size()):
			tool_buttons[j].set_pressed_no_signal(j == tool)
		return
	var previous = hover_index
	hover_index = -1
	if previous >= 0 and previous < wires.size():
		_redraw_wire(previous)
	tool = index
	pending_connector = -1
	tool_picker.select(index)
	for j in range(tool_buttons.size()):
		tool_buttons[j].set_pressed_no_signal(j == tool)
	tool_hint.text = KO_HINTS[tool] if korean else TOOL_HINTS[tool]
	if _is_integrated() and tool == 4:
		tool_hint.text = _t("Select lead, R rotate, click numbered socket.", "케이블 선택 → R 회전 → 번호가 맞는 포트 클릭")
	detail.text = _t("Tool: ", "도구: ") + _tool_name() + _t(" | LMB use / RMB orbit / Wheel zoom", " | 좌클릭 작업 / 우클릭 회전 / 휠 확대")

func _toggle_panel() -> void:
	if comparing or dragged >= 0:
		return
	panel_open = not panel_open
	panel_mesh.visible = not panel_open
	panel_button.text = _t(" Close panel ", " 패널 닫기 ") if panel_open else _t(" Open panel ", " 패널 열기 ")
	status.text = _t("Panel open. Choose a tool.", "패널을 열었습니다. 도구를 선택하세요.") if panel_open else _t("Panel closed. Open it to work.", "패널을 열어 작업하세요.")
	_refresh()

func _toggle_compare() -> void:
	if not powered or not panel_open:
		return
	comparing = not comparing
	for i in range(lights.size()):
		lights[i].material_override = original_light_materials[i] if comparing else _material(Color("a7caff"), true)
	if not comparing:
		_light_displays()
	for i in range(wires.size()):
		var w = wires[i]
		w["mid"] = w["original"] if comparing else w["target"]
		w["fastener"].visible = not comparing and int(w.bundle_id) < 0
		_redraw_wire(i)
	for group in bundles.values():
		group.mesh.visible = not comparing
	compare_button.text = _t(" Show after ", " 정리 후 ") if comparing else _t(" Show before ", " 정리 전 ")
	status.text = _t("BEFORE / original routing", "정리 전 / 처음 상태") if comparing else _t("AFTER / completed routing", "정리 후 / 완료 상태")
	_refresh()

func _make_ui() -> void:
	var canvas = CanvasLayer.new()
	add_child(canvas)
	var root = Control.new()
	ui_root = root
	canvas.add_child(root)
	var theme = Theme.new()
	var font = SystemFont.new()
	font.font_names = PackedStringArray(["Malgun Gothic", "Noto Sans CJK KR", "Apple SD Gothic Neo", "Arial"])
	theme.default_font = font
	_style_theme(theme)
	root.theme = theme
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel = PanelContainer.new()
	labels["hud"] = panel
	root.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	panel.position = Vector2(20, 18)
	panel.custom_minimum_size = Vector2(315, 0)
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.075, 0.08, 0.09, 0.94)
	style.border_color = Color("4d535c")
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	panel.add_theme_stylebox_override("panel", style)
	var v = VBoxContainer.new()
	panel.add_child(v)
	v.add_theme_constant_override("separation", 5)
	var heading = Label.new()
	heading.text = "CABLE / CLEANUP"
	heading.modulate = Color("f1dfc7")
	heading.add_theme_font_size_override("font_size", 26)
	v.add_child(heading)
	stage_label = Label.new()
	v.add_child(stage_label)
	job_picker = OptionButton.new()
	for job in STAGES:
		job_picker.add_item(job["name"])
	job_picker.item_selected.connect(_load_stage)
	v.add_child(job_picker)
	progress = ProgressBar.new()
	progress.custom_minimum_size = Vector2(283, 12)
	progress.show_percentage = false
	v.add_child(progress)
	stats = Label.new()
	v.add_child(stats)
	wallet_label = Label.new()
	v.add_child(wallet_label)
	tool_picker = OptionButton.new()
	for name in TOOLS:
		tool_picker.add_item(name)
	tool_picker.item_selected.connect(_set_tool)
	v.add_child(tool_picker)
	tool_picker.hide()
	var bottom = PanelContainer.new()
	labels["bottom"] = bottom
	root.add_child(bottom)
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_left = 20
	bottom.offset_right = -20
	bottom.offset_top = -206
	bottom.offset_bottom = -16
	bottom.add_theme_stylebox_override("panel", style)
	var b = VBoxContainer.new()
	bottom.add_child(b)
	detail = Label.new()
	b.add_child(detail)
	var tools_bar = HBoxContainer.new()
	b.add_child(tools_bar)
	for i in range(TOOLS.size()):
		var btn = Button.new()
		btn.text = "%d  %s" % [i + 1, TOOLS[i]]
		btn.toggle_mode = true
		btn.focus_mode = Control.FOCUS_NONE
		btn.custom_minimum_size.y = 48
		btn.icon = load("res://assets/tools/tool_%d.svg" % i)
		btn.expand_icon = true
		btn.add_theme_constant_override("icon_max_width", 26)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.pressed.connect(_set_tool.bind(i))
		tools_bar.add_child(btn)
		tool_buttons.append(btn)
	tool_hint = Label.new()
	tool_hint.modulate = Color("efcfaa")
	b.add_child(tool_hint)
	route_label = Label.new()
	route_label.modulate = Color("99b7c9")
	b.add_child(route_label)
	var line = HBoxContainer.new()
	b.add_child(line)
	status = Label.new()
	status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status.clip_text = true
	status.custom_minimum_size.x = 200
	line.add_child(status)
	var reset = Button.new()
	reset.text = " Reset "
	labels["reset"] = reset
	reset.pressed.connect(func(): _load_stage(stage))
	line.add_child(reset)
	var view_reset = Button.new()
	view_reset.text = " Reset view "
	labels["view"] = view_reset
	view_reset.pressed.connect(_reset_camera)
	line.add_child(view_reset)
	power_button = Button.new()
	power_button.text = " Power test "
	power_button.pressed.connect(func(): _test_power())
	line.add_child(power_button)
	next_button = Button.new()
	next_button.text = " Next job "
	next_button.pressed.connect(func(): _load_stage(mini(stage + 1, STAGES.size() - 1)))
	line.add_child(next_button)
	var extras = HBoxContainer.new()
	b.add_child(extras)
	panel_button = Button.new()
	panel_button.pressed.connect(_toggle_panel)
	extras.add_child(panel_button)
	compare_button = Button.new()
	compare_button.pressed.connect(_toggle_compare)
	extras.add_child(compare_button)
	var shop_button = Button.new()
	labels["shop"] = shop_button
	shop_button.text = " Workshop "
	shop_button.pressed.connect(_toggle_shop)
	extras.add_child(shop_button)
	var home = Button.new()
	labels["home"] = home
	home.text = " Main menu "
	home.pressed.connect(_show_menu)
	extras.add_child(home)
	var close_camera := Button.new()
	labels["close_camera"] = close_camera
	close_camera.pressed.connect(_toggle_close_view)
	extras.add_child(close_camera)
	shop = PanelContainer.new()
	root.add_child(shop)
	shop.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	shop.offset_left = -330
	shop.offset_right = -20
	shop.offset_top = -145
	shop.offset_bottom = 60
	shop.add_theme_stylebox_override("panel", style)
	var shop_v = VBoxContainer.new()
	shop.add_child(shop_v)
	shop_label = Label.new()
	shop_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	shop_label.custom_minimum_size.x = 260
	shop_v.add_child(shop_label)
	buy_button = Button.new()
	buy_button.pressed.connect(_buy_guide)
	shop_v.add_child(buy_button)
	var close = Button.new()
	labels["close_shop"] = close
	close.text = " Close "
	close.pressed.connect(func(): shop.hide())
	shop_v.add_child(close)
	shop.hide()
	completion_banner = Label.new()
	root.add_child(completion_banner)
	completion_banner.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	completion_banner.offset_left = -330
	completion_banner.offset_right = 330
	completion_banner.offset_top = 24
	completion_banner.offset_bottom = 72
	completion_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	completion_banner.add_theme_font_size_override("font_size", 28)
	completion_banner.add_theme_color_override("font_outline_color", Color("27201c"))
	completion_banner.add_theme_constant_override("outline_size", 6)
	completion_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	completion_banner.hide()

func _load_stage(index: int) -> void:
	stage = index
	pending_connector = -1
	plug_turn = 0
	final_score = 0
	bundles.clear()
	next_bundle_id = 0
	action_time = 0.0
	if is_instance_valid(completion_tween):
		completion_tween.kill()
	completion_banner.hide()
	for tw in plug_tweens.values():
		if tw.is_valid():
			tw.kill()
	plug_tweens.clear()
	job_picker.select(index)
	dragged = -1
	hover_index = -1
	moves = 0
	powered = false
	comparing = false
	panel_open = not STAGES[stage]["rear"]
	_set_tool(0)
	if is_instance_valid(pc):
		pc.hide()
		remove_child(pc)
		pc.queue_free()
	wires.clear()
	ropes.clear()
	grab_indices.clear()
	lights.clear()
	display_surfaces.clear()
	original_light_materials.clear()
	pc = Node3D.new()
	add_child(pc)
	if _is_desk():
		_build_desk()
	elif STAGES[stage]["rear"]:
		_build_rear_case()
	else:
		_build_case()
	if not _is_desk():
		_detail_case(STAGES[stage]["rear"])
		_refine_chassis(STAGES[stage]["rear"])
	else:
		_refine_desk()
	if _is_integrated():
		_build_integrated_rear()
	WorkshopArt.build(self)
	_build_interaction_model()
	WorkshopArt.pcb_details(self)
	_add_finish_details()
	for light in lights:
		original_light_materials.append(light.material_override)
	panel_mesh = _box(pc, Vector3(0, 0, 1.02), Vector3(7.5, 4.60, 0.10), Color("596a79"))
	panel_mesh.visible = not panel_open
	panel_button.text = _t(" Close panel ", " 패널 닫기 ") if panel_open else _t(" Open panel ", " 패널 열기 ")
	compare_button.text = _t(" Show before ", " 정리 전 ")
	wire_root = Node3D.new()
	pc.add_child(wire_root)
	anchor_root = Node3D.new()
	pc.add_child(anchor_root)
	draft_anchors.clear()
	route_depth = WIRE_Z
	_build_collision_volumes()
	var count: int = STAGES[stage]["count"]
	for i in range(count):
		var t = float(i) / float(count - 1)
		var lane = 0.75 + 1.70 * t
		var a = Vector3(lane, 1.72, WIRE_Z)
		var b = Vector3(lane, -1.72, WIRE_Z)
		if _is_desk():
			var desk_ports = [Vector2(-1.55, 1.0), Vector2(0.65, 1.0), Vector2(-2.85, 0.70), Vector2(-1.85, 0.70), Vector2(3.1, 0.86), Vector2(-3.3, 0.6), Vector2(3.1, 1.45), Vector2(2.65, 0.6)]
			a = Vector3(desk_ports[i].x, desk_ports[i].y, WIRE_Z)
			if stage == 6 and i < 2:
				a.x = -0.95 + i * 0.40
		elif not STAGES[stage]["rear"]:
			# Individual component-side leads rather than identical parallel endpoints.
			var device_ports = [Vector2(-0.15, 1.40), Vector2(-1.10, 1.93), Vector2(-0.12, -0.40), Vector2(2.85, 1.43), Vector2(-0.10, -1.30), Vector2(-2.0, 1.86), Vector2(2.85, 0.46), Vector2(-0.10, -1.58)]
			a = Vector3(device_ports[i].x, device_ports[i].y, WIRE_Z)
		var target = Vector3(lane, -0.16 if _is_desk() else 0.0, WIRE_Z)
		var messy = Vector3(-0.25 + 3.55 * (1.0 - t), (0.94 if i % 2 == 0 else -0.90) + t * 0.20, WIRE_Z)
		if _is_integrated():
			b.x += REAR_OFFSET
			target.x += REAR_OFFSET
			messy.x += REAR_OFFSET
			_box(pc, b - Vector3(0, 0, 0.12), Vector3(0.25, 0.27, 0.14), Color("15181c"))
			_label3(pc, b - Vector3(0, 0.34, 0), "%d / %d°" % [i + 1, int(AlphaRules.KEYS[i]) * 90], Color("e1c9a3"), 23)
		var mat = _material(COLORS[i].lerp(Color("29333d"), 0.36)).duplicate() as StandardMaterial3D
		mat.roughness = 0.75
		mat.metallic = 0.02
		mat.albedo_texture = cable_texture
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		var mesh = MeshInstance3D.new()
		mesh.material_override = mat
		wire_root.add_child(mesh)
		var clip = _box(pc, target - Vector3(0, 0, 0.22), Vector3(0.15, 0.39, 0.10), COLORS[i].darkened(0.38))
		_box(pc, a - Vector3(0, 0, 0.08), Vector3(0.15, 0.17, 0.16), COLORS[i])
		_box(pc, a - Vector3(0, 0, 0.14), Vector3(0.22, 0.23, 0.10), Color("242d35"))
		var plug = _make_connector(b, i)
		var fastener = _box(pc, target + Vector3(0, 0, 0.05), Vector3(0.22, 0.12, 0.13), Color("26303a"))
		fastener.hide()
		wires.append({"a": a, "b": b, "mid": messy, "original": messy, "target": target, "mesh": mesh, "mat": mat, "clip": clip, "plug": plug, "fastener": fastener, "plug_offset": 0.0, "connected": true, "routed": false, "secured": false, "done": false, "points": PackedVector3Array(), "anchors": PackedVector3Array(), "max_length": 0.0, "bundle_id": -1, "assigned_port": -1})
		var original_length = CableConstraints.length_of(_messy_route(a, messy, b, i))
		var direct_length = CableConstraints.length_of(_route_points(a, target, b, i, PackedVector3Array()))
		wires[i]["max_length"] = maxf(original_length * 1.45, direct_length * 1.95) + 1.0
		_redraw_wire(i)
	_reset_camera()
	status.text = _t("Unplug a cable to start.", "케이블을 분리해 작업을 시작하세요.") if panel_open else _t("Open the rear panel to begin.", "후면 패널을 열어 주세요.")
	_refresh()

func _route_points(a: Vector3, mid: Vector3, b: Vector3, i: int, anchors: PackedVector3Array) -> PackedVector3Array:
	var route := PackedVector3Array([a])
	if _is_integrated():
		# In the unfolded view front-side anchors precede the chassis aperture.
		for anchor in anchors:
			if anchor.x < REAR_OFFSET * 0.5:
				route.append(anchor)
		route.append(_portal(i))
		for anchor in anchors:
			if anchor.x >= REAR_OFFSET * 0.5:
				route.append(anchor)
	else:
		route.append_array(anchors)
	route.append(mid)
	route.append(b)
	return route

func _redraw_wire(i: int, physical_points := PackedVector3Array()) -> void:
	var w = wires[i]
	var a: Vector3 = w.a
	var b: Vector3 = w.b + Vector3(0, 0.0 if comparing else float(w.plug_offset), 0)
	w.plug.position = b
	if _is_integrated():
		var turn := int(AlphaRules.KEYS[i]) if w.connected else (plug_turn if pending_connector == i else 0)
		w.plug.rotation.z = float(turn) * PI * 0.5
	var m: Vector3 = w.mid
	var pts = PackedVector3Array()
	var anchors: PackedVector3Array = w.anchors
	if i == dragged:
		anchors = draft_anchors
	if not comparing and (w.routed or i == dragged or not anchors.is_empty()):
		var route = _route_points(a, m, b, i, anchors)
		pts = _contact_route(route, i)
	else:
		pts = _messy_route(a, m, b, i)
	if physical_points.is_empty() and _is_integrated() and int(w.bundle_id) >= 0 and ropes.has(i) and not powered:
		physical_points = ropes[i].points
	if not physical_points.is_empty() and not comparing:
		pts = physical_points
	wires[i]["points"] = pts
	if not physical_points.is_empty() and not comparing:
		w.plug.position = pts[-1]
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var rings: Array[PackedVector3Array] = []
	var sides = 10 if not physical_points.is_empty() else (12 if i == dragged else 16)
	var radius: float = WIRE_RADII[i]
	for k in range(pts.size()):
		var dir = (pts[mini(k + 1, pts.size() - 1)] - pts[maxi(0, k - 1)]).normalized()
		var side = dir.cross(Vector3.FORWARD).normalized()
		if side.length_squared() < 0.01:
			side = Vector3.RIGHT
		var up = dir.cross(side).normalized()
		var ring = PackedVector3Array()
		for j in range(sides):
			var angle = TAU * float(j) / sides
			ring.append(pts[k] + radius * (side * cos(angle) + up * sin(angle)))
		rings.append(ring)
	var along = 0.0
	for k in range(rings.size() - 1):
		var next_along = along + pts[k].distance_to(pts[k + 1])
		for j in range(sides):
			var n = (j + 1) % sides
			var u0 = float(j) / float(sides)
			var u1 = float(j + 1) / float(sides)
			for vertex in [[rings[k][j], Vector2(u0, along * 3.0)], [rings[k+1][j], Vector2(u0, next_along * 3.0)], [rings[k][n], Vector2(u1, along * 3.0)], [rings[k][n], Vector2(u1, along * 3.0)], [rings[k+1][j], Vector2(u0, next_along * 3.0)], [rings[k+1][n], Vector2(u1, next_along * 3.0)]]:
				st.set_uv(vertex[1])
				st.add_vertex(vertex[0])
		along = next_along
	st.index()
	st.generate_normals()
	w.mesh.mesh = st.commit()
	w.mat.emission_enabled = i == dragged or i == hover_index
	w.mat.emission = COLORS[i]
	w.mat.emission_energy_multiplier = 0.30
	w.mat.cull_mode = BaseMaterial3D.CULL_DISABLED

func _messy_route(a: Vector3, m: Vector3, b: Vector3, i: int) -> PackedVector3Array:
	if _is_integrated():
		var pass_through := _portal(i)
		var front_mid := a.lerp(pass_through, 0.50) + Vector3(0, -0.7 + 0.18 * i, 0.30)
		m.z += 0.20 + 0.05 * i
		return _contact_route(PackedVector3Array([a, front_mid, pass_through, m, b]), i)
	var pts = PackedVector3Array()
	m.z += 0.10 + 0.045 * i
	for j in range(19):
		var t = float(j) / 18.0
		pts.append(a.bezier_interpolate(a - Vector3(0, 0.55, 0), m + Vector3(0, 0.58, 0), m, t))
	for j in range(1, 19):
		var t = float(j) / 18.0
		pts.append(m.bezier_interpolate(m - Vector3(0, 0.58, 0), b + Vector3(0, 0.55, 0), b, t))
	return pts

func _eligible(i: int) -> bool:
	if powered or not panel_open or in_menu or shop.visible:
		return false
	var w = wires[i]
	match tool:
		0: return w.connected and not w.done
		1: return not w.connected and not w.secured
		2, 3: return not w.connected and w.routed and not w.secured
		4, 5: return not w.connected and w.secured
	return false

func _apply_tool(i: int, port_index: int = -1, orientation: int = -1) -> void:
	if not _eligible(i):
		return
	var w = wires[i]
	if tool == 4 and _is_integrated() and not AlphaRules.compatible(i, port_index, orientation):
		status.text = _t("Wrong port or key direction. Press R to rotate.", "포트 또는 연결 방향이 맞지 않습니다. R로 회전하세요.")
		return
	if tool == 5 and int(w.bundle_id) >= 0:
		_release_bundle(int(w.bundle_id))
		return
	_show_tool_action(w.target if tool in [2, 3, 5] else w.plug.position, tool)
	match tool:
		0:
			w["connected"] = false
			_start_rope(i)
			_animate_plug(i, 0.24)
			status.text = _cable_name(i) + _t(" unplugged. Select Route.", " 분리 완료. 배선 도구를 선택하세요.")
		2, 3:
			w["secured"] = true
			ropes.erase(i)
			grab_indices.erase(i)
			w.fastener.material_override = _material(Color("25303b") if tool == 2 else Color("e0e1d9"))
			w.fastener.visible = true
			status.text = _cable_name(i) + _t(" secured. Reconnect when ready.", " 고정 완료. 재연결하세요.")
		5:
			w["secured"] = false
			_start_rope(i)
			w.fastener.hide()
			status.text = _cable_name(i) + _t(" fastener removed.", " 고정 장치 제거 완료.")
		4:
			w["connected"] = true
			w["assigned_port"] = i
			if not _is_integrated() or int(w.bundle_id) < 0:
				ropes.erase(i)
				grab_indices.erase(i)
			_animate_plug(i, 0.0)
			pending_connector = -1
			w["done"] = true
			w.clip.material_override = _material(Color("a8f3bf"), true)
			status.text = _cable_name(i) + _t(" connected.", " 연결 완료.")
		_:
			return
	moves += 1
	_play_sound(1 if tool == 2 or tool == 3 or tool == 5 else 0)
	_redraw_wire(i)
	_refresh()

func _pick_socket(pos: Vector2) -> int:
	var nearest := -1
	var distance := 25.0
	for i in range(wires.size()):
		var d := pos.distance_to(camera.unproject_position(wires[i].b))
		if d < distance:
			nearest = i
			distance = d
	return nearest

func _select_connector(i: int) -> void:
	pending_connector = i
	plug_turn = 0
	_redraw_wire(i)
	_connector_hint()

func _connector_hint() -> void:
	if pending_connector >= 0:
		status.text = _t("%s | %d° | R rotate, then click matching socket", "%s | %d° | R 회전 후 맞는 포트를 클릭") % [_cable_name(pending_connector), plug_turn * 90]

func _pick(pos: Vector2) -> int:
	var best_dist = 17.0
	var result = -1
	for i in range(wires.size()):
		if not _eligible(i):
			continue
		var pts: PackedVector3Array = wires[i].points
		for j in range(pts.size() - 1):
			var a = camera.unproject_position(pts[j])
			var b = camera.unproject_position(pts[j+1])
			var d = pos.distance_to(Geometry2D.get_closest_point_to_segment(pos, a, b))
			if d < best_dist:
				best_dist = d
				result = i
	return result

func _plane_point(pos: Vector2) -> Variant:
	var origin = camera.project_ray_origin(pos)
	var direction = camera.project_ray_normal(pos)
	return Plane(Vector3(0, 0, 1), route_depth).intersects_ray(origin, direction)

func _update_camera() -> void:
	camera.position = view_focus + Vector3(sin(yaw)*view_distance, sin(pitch)*view_distance*0.9, cos(yaw)*view_distance)
	camera.look_at(view_focus, Vector3.UP)

func _toggle_close_view() -> void:
	if dragged >= 0 or in_menu:
		return
	close_view = not close_view
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE if close_view else Camera3D.PROJECTION_ORTHOGONAL
	camera.fov = 43.0
	view_distance = 8.3 if close_view else 10.0
	camera.size = 14.0 if _is_integrated() else 8.6
	view_distance = 18.0 if _is_integrated() else view_distance
	_update_camera()
	_update_camera_button()

func _update_camera_button() -> void:
	labels["close_camera"].text = _t(" Overview [F] ", " 전체 보기 [F] ") if close_view else _t(" Close view [F] ", " 근접 보기 [F] ")

func _zoom_view(amount: float) -> void:
	if dragged >= 0:
		return
	if close_view:
		view_distance = clampf(view_distance + amount, 5.3, 21.0 if _is_integrated() else 15.0)
		_update_camera()
	else:
		camera.size = clampf(camera.size + amount, 5.3, 16.0 if _is_integrated() else 9.0)

func _reset_camera() -> void:
	yaw = 0.24
	pitch = 0.16
	view_focus = Vector3(REAR_OFFSET * 0.5 if _is_integrated() else -0.65, -0.45, 0.0)
	view_distance = 18.0 if _is_integrated() else (8.3 if close_view else 10.0)
	camera.size = 14.0 if _is_integrated() else 8.6
	_update_camera()

func _unhandled_input(event: InputEvent) -> void:
	if in_menu:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if dragged >= 0:
			return
		if event.keycode == KEY_ESCAPE and pending_connector >= 0:
			var previous_connector := pending_connector
			pending_connector = -1
			_redraw_wire(previous_connector)
			status.text = _t("Connector selection cancelled.", "커넥터 선택을 취소했습니다.")
			return
		if event.keycode == KEY_R and _is_integrated() and tool == 4 and pending_connector >= 0:
			plug_turn = (plug_turn + 1) % 4
			_redraw_wire(pending_connector)
			_connector_hint()
			return
		if event.keycode == KEY_F:
			_toggle_close_view()
			return
		if not powered and panel_open and dragged < 0:
			if event.keycode >= KEY_1 and event.keycode <= KEY_6:
				_set_tool(event.keycode - KEY_1)
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			orbiting = event.pressed and dragged < 0
		elif event.button_index == MOUSE_BUTTON_MIDDLE:
			panning = event.pressed and dragged < 0
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			_zoom_view(-0.35)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			_zoom_view(0.35)
		elif event.button_index == MOUSE_BUTTON_LEFT and not powered and panel_open:
			if event.pressed:
				if _is_integrated() and tool == 4 and pending_connector >= 0:
					_apply_tool(pending_connector, _pick_socket(event.position), plug_turn)
					return
				var selected = _pick(event.position)
				if _is_integrated() and tool == 4 and selected >= 0:
					_select_connector(selected)
					return
				if selected >= 0 and tool == 1:
					dragged = selected
					route_depth = WIRE_Z
					drag_goal = wires[dragged].mid
					if not ropes.has(dragged):
						_start_rope(dragged)
					var grab_point = _plane_point(event.position)
					if grab_point != null and ropes.has(dragged):
						grab_indices[dragged] = ropes[dragged].closest_index(grab_point)
						drag_goal = grab_point
					draft_anchors = wires[dragged].anchors.duplicate()
					_update_anchor_markers()
					drag_velocity = Vector3.ZERO
					_redraw_wire(dragged)
					status.text = _t("Selected: ", "선택: ") + _cable_name(dragged) + _t(" — find its matching clip.", " — 해당 가이드로 이동하세요.")
				elif selected >= 0:
					if event.shift_pressed and tool in [2, 3]:
						_secure_bundle(selected)
					else:
						_apply_tool(selected)
				else:
					status.text = _t("No eligible cable for this tool.", "현재 도구를 사용할 케이블이 없습니다.")
			else:
				_finish_drag(event.position)
	elif event is InputEventMouseMotion:
		if orbiting:
			yaw = clampf(yaw - event.relative.x * 0.005, -0.80, 0.80)
			pitch = clampf(pitch + event.relative.y * 0.004, -0.32, 0.32)
			_update_camera()
		elif panning:
			var shift = camera.global_transform.basis.x * -event.relative.x * 0.009 + camera.global_transform.basis.y * event.relative.y * 0.009
			view_focus.x = clampf(view_focus.x + shift.x, -3.8, 3.8 + (REAR_OFFSET if _is_integrated() else 0.0))
			view_focus.y = clampf(view_focus.y + shift.y, -2.3, 2.3)
			_update_camera()
		elif dragged >= 0:
			var point = _plane_point(event.position)
			if point != null:
				drag_goal = Vector3(clampf(point.x,-3.45,3.45 + (REAR_OFFSET if _is_integrated() else 0.0)), clampf(point.y,-2.05,2.05), route_depth)
		else:
			var previous = hover_index
			hover_index = _pick(event.position)
			if previous != hover_index:
				if previous >= 0:
					_redraw_wire(previous)
				if hover_index >= 0:
					_redraw_wire(hover_index)
					detail.text = _t("Cable: ", "케이블: ") + _cable_name(hover_index) + "   |   " + _tool_name()
				else:
					detail.text = _t("LMB drag  /  RMB orbit  /  Wheel zoom", "좌클릭 드래그 / 우클릭 회전 / 휠 확대")

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and dragged >= 0 and tool == 1:
		if event.keycode == KEY_G:
			_add_route_anchor(drag_goal)
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_BACKSPACE:
			_remove_route_anchor()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_Q or event.keycode == KEY_E:
			route_depth = clampf(route_depth + (0.15 if event.keycode == KEY_E else -0.15), MIN_DEPTH, MAX_DEPTH)
			drag_goal.z = route_depth
			_update_route_readout()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_ESCAPE:
			_cancel_drag()
			get_viewport().set_input_as_handled()
	# Release is handled even when the cursor ends above a UI panel.
	if event is InputEventMouseButton and not event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT and dragged >= 0:
			_finish_drag(event.position)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			orbiting = false
		elif event.button_index == MOUSE_BUTTON_MIDDLE:
			panning = false

func _finish_drag(pos: Vector2) -> void:
	if dragged < 0:
		return
	var i = dragged
	var w = wires[i]
	dragged = -1
	ropes.erase(i)
	grab_indices.erase(i)
	hover_index = -1
	moves += 1
	var target_pos = camera.unproject_position(w.target)
	var candidate = _route_points(w.a, w.target, w.b + Vector3(0, float(w.plug_offset), 0), i, draft_anchors)
	var resolved = _contact_route(candidate, i)
	var length_ok = CableConstraints.length_of(resolved) <= float(w.max_length)
	var clear = CableConstraints.clear_of_solids(resolved, solid_obstacles, WIRE_RADII[i])
	# Check the final reconnected endpoint as well as the currently loose plug.
	candidate[candidate.size() - 1] = w.b
	var seated = _contact_route(candidate, i)
	length_ok = length_ok and CableConstraints.length_of(seated) <= float(w.max_length)
	clear = clear and CableConstraints.clear_of_solids(seated, solid_obstacles, WIRE_RADII[i])
	if _eligible(i) and tool == 1 and pos.distance_to(target_pos) <= (43.0 if guide_owned else 27.0) and length_ok and clear:
		w["mid"] = w.target
		w["anchors"] = draft_anchors.duplicate()
		w["routed"] = true
		_play_sound(2)
		status.text = _cable_name(i) + _t(" routed. Secure it.", " 배선 완료. 고정하세요.")
	else:
		w["mid"] = w.target if w.routed else w.original
		status.text = _t("Route restored: check clip.", "기존 배선 복원: 가이드를 확인하세요.")
		if not length_ok:
			status.text = _t("Cable too short. Reduce waypoints.", "케이블 길이 부족. 경유점을 줄이세요.")
		elif not clear:
			status.text = _t("Blocked by component. Adjust depth.", "부품 간섭 발생. 배선 깊이를 조절하세요.")
	draft_anchors.clear()
	_update_anchor_markers()
	_redraw_wire(i)
	_refresh()

func _cancel_drag() -> void:
	if dragged < 0:
		return
	var i = dragged
	dragged = -1
	ropes.erase(i)
	grab_indices.erase(i)
	wires[i]["mid"] = wires[i].target if wires[i].routed else wires[i].original
	draft_anchors.clear()
	_update_anchor_markers()
	_redraw_wire(i)
	status.text = _t("Route cancelled. Previous path restored.", "배선 취소. 기존 경로를 복원했습니다.")
	_refresh()

func _refresh() -> void:
	var done = 0
	var steps = 0
	for w in wires:
		if not w.connected or w.done:
			steps += 1
		if w.routed:
			steps += 1
		if w.secured:
			steps += 1
		if w.done:
			done += 1
			steps += 1
	var pct = int(round(float(steps) * 100.0 / maxf(1.0, float(wires.size() * 4))))
	stage_label.text = _stage_name(stage)
	progress.value = pct
	route_label.modulate = Color("99b7c9")
	route_label.text = _t("G: pin · Q/E: depth · Backspace: undo · Esc: cancel · Shift+click: bundle · F: close", "G: 경유점 · Q/E: 깊이 · Backspace: 제거 · Esc: 취소 · Shift+클릭: 묶기 · F: 근접")
	stats.text = _t("%d%% tidy | %d/%d complete | %d actions", "정리 %d%% | 완료 %d/%d | 작업 %d회") % [pct, done, wires.size(), moves]
	if powered:
		stats.text += " | %s %d/100" % [AlphaRules.grade(final_score), final_score]
	wallet_label.text = _t("Credits: %d  |  Job reward: %d", "보유 %d C | 의뢰 보상 %d C") % [wallet, STAGES[stage]["reward"]]
	detail.text = _t("Tool: ", "도구: ") + _tool_name() + _t(" | LMB use / RMB orbit / Wheel zoom", " | 좌클릭 작업 / 우클릭 회전 / 휠 확대")
	power_button.disabled = done != wires.size() or powered or not panel_open
	next_button.disabled = not powered or comparing or stage == STAGES.size() - 1
	compare_button.disabled = not powered or not panel_open
	panel_button.disabled = comparing or _is_desk() or _is_integrated()
	tool_picker.disabled = powered or not panel_open
	for btn in tool_buttons:
		btn.disabled = powered or not panel_open or comparing
	if is_instance_valid(shop):
		_refresh_shop()
	if done == wires.size() and not powered and panel_open:
		status.text = _t("All cables connected. Run the power test!", "모든 케이블 연결 완료. 전원 검사하세요!")

func _test_power(persist: bool = true) -> void:
	if powered or not panel_open or in_menu:
		return
	for i in range(wires.size()):
		var w = wires[i]
		if not w.done or not w.connected or not w.secured:
			return
		if _is_integrated() and int(w.assigned_port) != i:
			status.text = _t("Power test blocked: check sockets.", "전원 검사 실패: 포트를 확인하세요.")
			return
	var efficiency := 0.0
	for i in range(wires.size()):
		var w = wires[i]
		var ideal := CableConstraints.length_of(_contact_route(_route_points(w.a, w.target, w.b, i, PackedVector3Array()), i))
		var actual := CableConstraints.length_of(_contact_route(_route_points(w.a, w.target, w.b, i, w.anchors), i))
		efficiency += clampf(ideal / maxf(0.001, actual), 0.0, 1.0)
	final_score = AlphaRules.evaluate(wires.size(), wires.size(), moves, efficiency / maxf(1.0, float(wires.size())))
	powered = true
	ropes.clear()
	grab_indices.clear()
	_show_completion()
	for i in range(wires.size()):
		if plug_tweens.has(i) and plug_tweens[i].is_valid():
			plug_tweens[i].kill()
		wires[i]["plug_offset"] = 0.0
		_redraw_wire(i)
	_play_sound(3)
	for light in lights:
		light.material_override = _material(Color("a7caff"), true)
	_light_displays()
	var key = "stage_%d" % stage
	var previous: int = best.get_value("best_moves", key, 999999)
	best.set_value("best_moves", key, mini(previous, moves))
	best.set_value("best_quality", key, maxi(final_score, int(best.get_value("best_quality", key, 0))))
	var reward = 0
	if not best.get_value("completed", key, false):
		reward = int(STAGES[stage]["reward"])
		wallet += reward
		best.set_value("completed", key, true)
		best.set_value("career", "wallet", wallet)
	if persist:
		best.save("user://scores.cfg")
	status.text = _t("POWER ON / Complete! +%d credits | Best: %d actions", "전원 검사 성공! +%d C | 최고 기록 %d회") % [reward, mini(previous, moves)]
	status.text += " | %s %d/100" % [AlphaRules.grade(final_score), final_score]
	if stage == STAGES.size() - 1:
		status.text += _t(" / All jobs complete!", " / 모든 의뢰 완료!")
	_refresh()


func _light_displays() -> void:
	for screen in display_surfaces:
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = WorkshopArt.DISPLAY
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		screen.material_override = mat

func _start_rope(i: int) -> void:
	var rope = CablePhysics.new()
	rope.reset(wires[i].points, WIRE_RADII[i])
	if rope.points.size() >= 2:
		ropes[i] = rope
		grab_indices[i] = rope.closest_index(wires[i].mid)
		if _is_integrated():
			wires[i]["portal_node"] = rope.closest_index(_portal(i))
			wires[i]["bundle_node"] = rope.closest_index(wires[i].target, int(wires[i].portal_node) + 1)

func _physics_process(delta: float) -> void:
	if in_menu or comparing or powered or not panel_open or ropes.is_empty():
		return
	rope_frame += 1
	var snapshots: Array = []
	for i in range(wires.size()):
		var path: PackedVector3Array = ropes[i].points if ropes.has(i) else wires[i].points
		snapshots.append(path.duplicate())
	for i in ropes.keys():
		var rope = ropes[i]
		var w = wires[i]
		rope.pins.clear()
		rope.pin(0, w.a)
		if _is_integrated():
			rope.pin(int(w.get("portal_node", 1)), _portal(i))
			if int(w.bundle_id) >= 0 and bundles.has(int(w.bundle_id)):
				# Common strap frame + per-lead offset: the contact node remains
				# held while the sections on either side continue to simulate.
				var group = bundles[int(w.bundle_id)]
				rope.pin(int(w.bundle_node), group.mesh.position + group.offsets[i])
			if w.connected:
				rope.pin(rope.points.size() - 1, w.b)
		# A detached connector hangs from the free end of the rope.
		if i == dragged:
			var grab: int = grab_indices.get(i, floori(float(rope.points.size()) / 2.0))
			if _is_integrated() and grab == int(w.portal_node):
				grab = mini(grab + 1, rope.points.size() - 2)
			var start: Vector3 = w.a
			var reach := 0.0
			for k in range(grab):
				reach += rope.rest[k]
			var clamped := start + (drag_goal - start).limit_length(reach)
			rope.pin(grab, clamped)
			w["mid"] = clamped
		var neighbors: Array = []
		for j in range(wires.size()):
			if j != i:
				neighbors.append({"points": snapshots[j], "radius": WIRE_RADII[j]})
		rope.step(delta, solid_obstacles, neighbors, get_world_3d().direct_space_state)
		# Limit procedural tube rebuilds to 30 Hz. Physics runs at 60 Hz.
		if rope_frame % 2 == 0:
			_redraw_wire(i, rope.points)
	if dragged >= 0:
		_update_route_readout()

func _animate_plug(i: int, destination: float) -> void:
	if plug_tweens.has(i) and plug_tweens[i].is_valid():
		plug_tweens[i].kill()
	var tw = create_tween()
	plug_tweens[i] = tw
	tw.tween_method(_plug_frame.bind(i), float(wires[i].plug_offset), destination, 0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _plug_frame(value: float, i: int) -> void:
	if i < wires.size():
		wires[i]["plug_offset"] = value
		if ropes.has(i):
			_redraw_wire(i, ropes[i].points)
		else:
			_redraw_wire(i)

func _make_audio() -> void:
	audio = AudioStreamPlayer.new()
	add_child(audio)
	audio.volume_db = -16

func _play_sound(kind: int) -> void:
	if not is_instance_valid(audio):
		return
	# Original synthesized clicks; no external or licensed audio assets.
	var rate = 22050
	var duration = 0.32 if kind == 3 else (0.19 if kind == 1 else 0.075)
	var samples = PackedByteArray()
	var count = int(rate * duration)
	samples.resize(count * 2)
	for n in range(count):
		var t = float(n) / rate
		var f = [720.0, 420.0, 980.0, 523.25][kind]
		var envelope = minf(t * 500.0, 1.0) * exp(-t * (13.0 if kind == 3 else 60.0))
		var signal_value = sin(TAU * f * t) + 0.25 * sin(TAU * f * 2.01 * t)
		if kind != 3:
			var noise = sin(float(n) * 12.9898 + float(kind) * 78.233) * 43758.5453
			noise = (noise - floorf(noise)) * 2.0 - 1.0
			var friction = 0.55 if kind == 1 else 0.23
			signal_value = signal_value * 0.48 + noise * friction
			if kind == 1:
				envelope = minf(t * 120.0, 1.0) * exp(-t * 15.0) * (0.55 + 0.45 * absf(sin(t * 240.0)))
		if kind == 3:
			signal_value += 0.5 * sin(TAU * 659.25 * t) + 0.4 * sin(TAU * 783.99 * t)
		samples.encode_s16(n * 2, int(clampf(14000.0 * envelope * signal_value, -32767.0, 32767.0)))
	var stream = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.data = samples
	audio.stream = stream
	audio.play()

func _make_menu() -> void:
	menu = ColorRect.new()
	ui_root.add_child(menu)
	menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu.color = Color(0.035, 0.04, 0.05, 0.64)
	var center = CenterContainer.new()
	menu.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var stack = VBoxContainer.new()
	stack.custom_minimum_size.x = 390
	stack.add_theme_constant_override("separation", 14)
	center.add_child(stack)
	var heading = Label.new()
	heading.text = "CABLE CLEANUP"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 48)
	heading.modulate = Color("f4e0c8")
	stack.add_child(heading)
	var subtitle = Label.new()
	labels["subtitle"] = subtitle
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(subtitle)
	var play = Button.new()
	labels["play"] = play
	play.custom_minimum_size.y = 54
	play.pressed.connect(_start_game)
	stack.add_child(play)
	language_button = Button.new()
	language_button.custom_minimum_size.y = 46
	language_button.pressed.connect(_switch_language)
	stack.add_child(language_button)
	var exit = Button.new()
	labels["exit"] = exit
	exit.custom_minimum_size.y = 46
	exit.pressed.connect(func(): get_tree().quit())
	stack.add_child(exit)
	var version = Label.new()
	version.text = "WORKSHOP ALPHA  /  1.0  /  9 JOBS"
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	version.modulate = Color("a0b8c4")
	stack.add_child(version)

func _show_menu() -> void:
	if dragged >= 0:
		return
	in_menu = true
	completion_banner.hide()
	orbiting = false
	panning = false
	shop.hide()
	labels["hud"].hide()
	labels["bottom"].hide()
	menu.show()
	labels["play"].grab_focus()

func _start_game() -> void:
	in_menu = false
	menu.hide()
	labels["hud"].show()
	labels["bottom"].show()
	_refresh()

func _switch_language() -> void:
	korean = not korean
	best.set_value("settings", "korean", korean)
	best.save("user://scores.cfg")
	_apply_language()

func _apply_language() -> void:
	for i in range(STAGES.size()):
		job_picker.set_item_text(i, _stage_name(i))
	for i in range(TOOLS.size()):
		var name = KO_TOOLS[i] if korean else TOOLS[i]
		tool_buttons[i].text = "%d  %s" % [i+1, name]
		tool_picker.set_item_text(i, name)
	labels["reset"].text = _t(" Reset ", " 다시 시작 ")
	labels["view"].text = _t(" Reset view ", " 시점 초기화 ")
	_update_camera_button()
	labels["shop"].text = _t(" Workshop ", " 도구 상점 ")
	labels["home"].text = _t(" Main menu ", " 메인 메뉴 ")
	labels["close_shop"].text = _t(" Close ", " 닫기 ")
	labels["subtitle"].text = _t("Make room for the good stuff.", "엉킨 선을 정리하는 작은 즐거움")
	labels["play"].text = _t("Continue / Play", "게임 시작 / 계속하기")
	labels["exit"].text = _t("Exit", "종료")
	language_button.text = _t("Language / 한국어", "언어 / English")
	power_button.text = _t(" Power test ", " 전원 검사 ")
	next_button.text = _t(" Next job ", " 다음 의뢰 ")
	panel_button.text = _t(" Close panel ", " 패널 닫기 ") if panel_open else _t(" Open panel ", " 패널 열기 ")
	compare_button.text = _t(" Show after ", " 정리 후 ") if comparing else _t(" Show before ", " 정리 전 ")
	tool_hint.text = KO_HINTS[tool] if korean else TOOL_HINTS[tool]
	status.text = _t("Choose a tool to continue.", "작업 도구를 선택하세요.")
	_refresh()

func _toggle_shop() -> void:
	if dragged >= 0 or in_menu:
		return
	shop.visible = not shop.visible
	_refresh_shop()

func _refresh_shop() -> void:
	shop_label.text = _t("PRECISION GUIDE\nWider snap zone: 27 → 43 px\nPrice: 250 C\nBalance: %d C", "정밀 배선 가이드\n배선 고정 범위: 27 → 43 px\n가격: 250 C\n잔액: %d C") % wallet
	buy_button.text = _t("Owned", "구매 완료") if guide_owned else _t("Buy guide", "가이드 구매")
	buy_button.disabled = guide_owned or wallet < 250

func _buy_guide(persist: bool = true) -> void:
	if guide_owned or wallet < 250:
		return
	wallet -= 250
	guide_owned = true
	best.set_value("career", "wallet", wallet)
	best.set_value("career", "guide", true)
	if persist:
		best.save("user://scores.cfg")
	_play_sound(2)
	_refresh()

# Rounded polyline: independent waypoint placement without an external physics solver.
func _smooth_route(path: PackedVector3Array) -> PackedVector3Array:
	var result = PackedVector3Array([path[0]])
	for j in range(1, path.size() - 1):
		var center = path[j]
		var prev = path[j - 1]
		var following = path[j + 1]
		var bend = minf(0.20, minf(prev.distance_to(center), following.distance_to(center)) * 0.30)
		if bend < 0.002:
			continue
		var entry = center.move_toward(prev, bend)
		var exit = center.move_toward(following, bend)
		for k in range(9):
			var t = float(k) / 8.0
			var point = entry.lerp(center, t).lerp(center.lerp(exit, t), t)
			if point.distance_to(result[-1]) > 0.001:
				result.append(point)
	if path[-1].distance_to(result[-1]) > 0.001:
		result.append(path[-1])
	return result

func _add_route_anchor(point: Vector3) -> void:
	if dragged < 0 or draft_anchors.size() >= MAX_ANCHORS:
		return
	# Keep custom anchors inside the working area; the final clip is still required.
	if point.x < -3.45 or point.x > 3.45 + (REAR_OFFSET if _is_integrated() else 0.0) or absf(point.y) > 2.05:
		return
	if point.distance_to(wires[dragged].a) < 0.18 or point.distance_to(wires[dragged].target) < 0.18:
		return
	for previous in draft_anchors:
		if previous.distance_to(point) < 0.18:
			return
	draft_anchors.append(point)
	_update_anchor_markers()
	_redraw_wire(dragged)
	_play_sound(2)
	status.text = _t("Waypoint %d/%d added. Finish at the clip.", "경유점 %d/%d 추가. 가이드에 고정하세요.") % [draft_anchors.size(), MAX_ANCHORS]

func _remove_route_anchor() -> void:
	if dragged < 0 or draft_anchors.is_empty():
		return
	draft_anchors.remove_at(draft_anchors.size() - 1)
	_update_anchor_markers()
	_redraw_wire(dragged)

func _update_anchor_markers() -> void:
	if not is_instance_valid(anchor_root):
		return
	for child in anchor_root.get_children():
		anchor_root.remove_child(child)
		child.queue_free()
	for point in draft_anchors:
		_cylinder(anchor_root, point - Vector3(0, 0, 0.09), 0.10, 0.045, Color("79dec5"), true)
		_cylinder(anchor_root, point - Vector3(0, 0, 0.05), 0.045, 0.035, Color("192832"))

func _make_connector(pos: Vector3, i: int) -> Node3D:
	var node = Node3D.new()
	pc.add_child(node)
	node.position = pos
	var width = 0.13 + WIRE_RADII[i] * 1.4
	_box(node, Vector3.ZERO, Vector3(width, 0.22, 0.14), Color("242b32"))
	_box(node, Vector3(0, -0.065, 0.02), Vector3(width * 0.83, 0.055, 0.15), COLORS[i].darkened(0.15))
	_box(node, Vector3(0, 0.025, 0.085), Vector3(width * 0.48, 0.12, 0.055), Color("57636d"))
	for j in range(3):
		_box(node, Vector3(-width * 0.28 + j * width * 0.28, 0.10, 0.045), Vector3(0.027, 0.04, 0.027), Color("b99a68"))
	return node

func _refine_chassis(rear: bool) -> void:
	# Rounded visual edges, intake vents, rubber pass-throughs and cable combs.
	for x in [-3.72, 3.72]:
		_box(pc, Vector3(x, 0, 0.75), Vector3(0.10, 4.62, 0.09), Color("88919b"))
	for y in [-2.32, 2.32]:
		_box(pc, Vector3(0, y, 0.75), Vector3(7.44, 0.065, 0.08), Color("a3adb4"))
	for j in range(20):
		_box(pc, Vector3(-3.3 + j * 0.34, -2.33, 0.76), Vector3(0.18, 0.035, 0.02), Color("131a22"))
	for y in [-1.40, 0.95]:
		for x in [0.46, 2.72]:
			_box(pc, Vector3(x, y, 0.22), Vector3(0.20, 0.52, 0.13), Color("131b23"))
			for k in range(4):
				_box(pc, Vector3(x, y - 0.18 + k * 0.12, 0.30), Vector3(0.13, 0.035, 0.045), Color("3a424b"))
	if rear:
		for y in [-1.25, 0.75, 1.35]:
			for x in [0.52, 2.68]:
				_screw(Vector3(x, y, 0.29))
	else:
		# Silkscreen traces and heatsink texture on the motherboard, clear of cables.
		for j in range(9):
			_box(pc, Vector3(-3.12 + j * 0.055, -0.02, 0.012), Vector3(0.017, 0.58, 0.012), Color("4a615c"))
		for j in range(10):
			_box(pc, Vector3(-2.97 + j * 0.24, -1.57, 0.39), Vector3(0.13, 0.025, 0.018), Color("73808a"))
		for x in [-3.36, -0.27]:
			_screw(Vector3(x, -1.20, 0.04))
		for j in range(3):
			_box(pc, Vector3(-1.93 + j * 0.15, -1.89, 0.38), Vector3(0.085, 0.12, 0.028), Color("71828e"))

func _refine_desk() -> void:
	# Wood grain strips, monitor feet, desk mat, keycaps and mouse.
	for j in range(11):
		_box(pc, Vector3(0, 0.494, -1.60 + j * 0.18), Vector3(8.25, 0.008, 0.018), Color("a4856b") if j % 2 == 0 else Color("8a6b54"))
	var screens = [-1.55, 0.65] if stage == 7 else [-0.75]
	for x in screens:
		_box(pc, Vector3(x, 0.53, -0.46), Vector3(0.74, 0.065, 0.54), Color("303942"))
		_box(pc, Vector3(x, 0.91, -0.265), Vector3(0.45, 0.035, 0.018), Color("b1b9be"))
	_box(pc, Vector3(-2.18, 0.51, 0.05), Vector3(3.16, 0.03, 0.76), Color("202a35"))
	var mouse = _box(pc, Vector3(-1.72, 0.59, 0.08), Vector3(0.34, 0.13, 0.48), Color("364450"))
	mouse.rotation.y = 0.12
	_box(pc, Vector3(-1.72, 0.66, 0.03), Vector3(0.035, 0.025, 0.13), Color("6cdbbc"), true)
	for y in [0.86, 1.40, 1.94]:
		_cylinder(pc, Vector3(3.12, y, 0.19), 0.17, 0.035, Color("27323d"))
		_cylinder(pc, Vector3(3.12, y, 0.215), 0.057, 0.04, Color("70838e"))
	for x in [-3.7, 3.7]:
		_box(pc, Vector3(x, -2.49, -0.35), Vector3(0.48, 0.12, 1.08), Color("202830"))

func _build_workbench() -> void:
	# The working object sits on a physical studio surface rather than floating.
	_box(pc, Vector3(0, -3.08, -0.8), Vector3(13.0, 0.30, 5.8), Color("665b50"))
	_box(pc, Vector3(0, -2.915, -0.40), Vector3(10.25, 0.035, 3.0), Color("333e49"))
	for x in [-5.8, 5.8]:
		_box(pc, Vector3(x, -2.90, -1.5), Vector3(0.36, 0.08, 0.68), Color("b2a38d"))

func _style_theme(theme: Theme) -> void:
	theme.default_font_size = 16
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		var sb = StyleBoxFlat.new()
		sb.set_corner_radius_all(8)
		sb.set_border_width_all(1)
		sb.content_margin_left = 10
		sb.content_margin_right = 10
		sb.content_margin_top = 6
		sb.content_margin_bottom = 6
		sb.bg_color = {"normal": Color("30343b"), "hover": Color("4c505a"), "pressed": Color("6a513c"), "disabled": Color("24282d"), "focus": Color(0, 0, 0, 0)}[state]
		sb.border_color = Color("e6b98c") if state == "pressed" or state == "focus" else Color("484d55")
		theme.set_stylebox(state, "Button", sb)
		theme.set_stylebox(state, "OptionButton", sb)
	theme.set_color("font_color", "Button", Color("e2ebee"))
	theme.set_color("font_disabled_color", "Button", Color("71808c"))
	for name in ["background", "fill"]:
		var bar = StyleBoxFlat.new()
		bar.set_corner_radius_all(6)
		bar.bg_color = Color("dfb58b") if name == "fill" else Color("343940")
		theme.set_stylebox(name, "ProgressBar", bar)


func _build_collision_volumes() -> void:
	solid_obstacles.clear()
	if _is_desk():
		# Table slab, tower and monitor bodies. Connection faces are outside.
		_add_solid(Vector3(0, 0.38, -0.65), Vector3(8.4, 0.22, 2.1))
		_add_solid(Vector3(3.12, 1.37, -0.35), Vector3(0.85, 1.8, 0.95))
		var screens = [-1.55, 0.65] if stage == 7 else [-0.75]
		for x in screens:
			_add_solid(Vector3(x, 1.50, -0.45), Vector3(2.04, 1.25, 0.18))
	elif STAGES[stage]["rear"]:
		_add_solid(Vector3(-1.8, 1.05, -0.02), Vector3(1.65, 1.45, 0.16))
		for x in [-2.7, -0.9]:
			_add_solid(Vector3(x, -0.75, 0.04), Vector3(1.22, 0.86, 0.18))
		_add_solid(Vector3(-1.6, -1.85, 0.04), Vector3(3.65, 0.62, 0.66))
	else:
		# CPU cooler, memory modules, GPU shroud, power supply.
		_add_solid(Vector3(-2.24, 0.85, 0.22), Vector3(1.35, 1.35, 0.55))
		for j in range(4):
			_add_solid(Vector3(-0.98 + j * 0.19, 0.95, 0.14), Vector3(0.13, 1.37, 0.36))
		_add_solid(Vector3(-1.65, -0.75, 0.27), Vector3(3.48, 0.72, 0.58))
		_add_solid(Vector3(-1.7, -1.88, 0.03), Vector3(3.55, 0.65, 0.65))
	if _is_integrated():
		_add_solid(Vector3(REAR_OFFSET - 1.8, 1.05, -0.02), Vector3(1.65, 1.45, 0.16))
		for x in [-2.7, -0.9]:
			_add_solid(Vector3(REAR_OFFSET + x, -0.75, 0.04), Vector3(1.22, 0.86, 0.18))
		_add_solid(Vector3(REAR_OFFSET - 1.6, -1.85, 0.04), Vector3(3.65, 0.62, 0.66))

func _add_solid(center: Vector3, size: Vector3) -> void:
	solid_obstacles.append(AABB(center - size * 0.5, size))
	var body := StaticBody3D.new()
	body.collision_layer = 2
	body.collision_mask = 0
	body.position = center
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collider.shape = shape
	body.add_child(collider)
	pc.add_child(body)

func _contact_route(path: PackedVector3Array, i: int) -> PackedVector3Array:
	return CableConstraints.constrain(_smooth_route(path), solid_obstacles, WIRE_RADII[i])

func _update_route_readout() -> void:
	if dragged < 0:
		return
	var w = wires[dragged]
	var used = CableConstraints.length_of(w.points)
	var limit = float(w.max_length)
	route_label.text = _t("Length %d%% · Depth %.2f · Pins %d/%d · Q/E · G · Esc", "길이 %d%% · 깊이 %.2f · 경유점 %d/%d · Q/E · G · Esc") % [roundi(used / maxf(0.01, limit) * 100.0), route_depth, draft_anchors.size(), MAX_ANCHORS]
	route_label.modulate = Color("ffac83") if used > limit else Color("99b7c9")

func _make_cable_texture() -> void:
	# Original seamless woven-sleeve texture; no external asset dependency.
	var image = Image.create(64, 64, false, Image.FORMAT_RGB8)
	for y in range(64):
		for x in range(64):
			var ridge = cos(TAU * float(x + y) / 8.0) * 0.10
			var weave = cos(TAU * float(x - y) / 8.0) * 0.08
			var shade = clampf(0.86 + ridge + weave, 0.60, 1.0)
			image.set_pixel(x, y, Color(shade, shade, shade))
	image.generate_mipmaps()
	cable_texture = ImageTexture.create_from_image(image)


func _add_finish_details() -> void:
	# Original procedural details. Keep added surfaces behind the working plane.
	if _is_desk():
		# Bookshelf speakers with inset cones, desk controls and aluminum feet.
		for x in [-3.5, 2.12]:
			_box(pc, Vector3(x, 0.91, -0.87), Vector3(0.38, 0.66, 0.34), Color("263039"))
			for y in [0.78, 1.04]:
				_cylinder(pc, Vector3(x, y, -0.68), 0.12, 0.035, Color("161d23"))
				_cylinder(pc, Vector3(x, y, -0.65), 0.045, 0.025, Color("6d7881"))
		_box(pc, Vector3(0, 0.26, -0.54), Vector3(7.7, 0.035, 0.035), Color("b4a18b"))
		_box(pc, Vector3(3.12, 0.57, 0.13), Vector3(0.58, 0.045, 0.035), Color("8f9fac"))
		return
	# Brushed aluminum trim and contrasting chassis finish by job.
	var accent = [Color("9ba7b3"), Color("c0a486"), Color("a5b6cd")][stage % 3]
	for x in [-3.68, 3.68]:
		_box(pc, Vector3(x, 0, 0.48), Vector3(0.045, 4.44, 0.035), accent)
	for x in [-3.45, 3.45]:
		for y in [-2.12, 2.12]:
			_cylinder(pc, Vector3(x, y, 0.33), 0.055, 0.035, Color("121a21"))
	if STAGES[stage]["rear"]:
		for x in [-2.7, -0.9]:
			_box(pc, Vector3(x, -0.65, 0.15), Vector3(0.92, 0.40, 0.015), Color("b3bbc2"))
			for j in range(7):
				_box(pc, Vector3(x - 0.26 + j * 0.075, -0.75, 0.16), Vector3(0.025, 0.09, 0.012), Color("344352"))
		return
	# PCB slot contacts and brushed GPU shroud edge, under cable layer.
	for x in [-3.05, -2.0]:
		_box(pc, Vector3(x, -1.28, 0.07), Vector3(0.90, 0.075, 0.065), Color("1c2830"))
		for j in range(12):
			_box(pc, Vector3(x - 0.35 + j * 0.062, -1.28, 0.11), Vector3(0.023, 0.04, 0.012), Color("bd9c63"))
	_box(pc, Vector3(-1.65, -1.07, 0.43), Vector3(3.22, 0.055, 0.045), accent)
	for x in [-2.76, -1.68, -0.60]:
		for j in range(4):
			var angle = TAU * float(j) / 4.0 + PI * 0.25
			_cylinder(pc, Vector3(x + cos(angle) * 0.28, -0.75 + sin(angle) * 0.28, 0.46), 0.026, 0.022, Color("a1a7ad"))

# A bundle groups adjacent eligible guides. It remains fixed until the group is released.
func _secure_bundle(index: int) -> void:
	if tool not in [2, 3] or not _eligible(index):
		return
	var selected: Array[int] = [index]
	# Only contiguous, routed neighbors: never enclose an unrelated connected lead.
	for direction in [-1, 1]:
		var j: int = index + direction
		if j >= 0 and j < wires.size() and _eligible(j) and wires[j].target.distance_to(wires[index].target) <= 0.65:
			selected.append(j)
	if selected.size() < 2:
		status.text = _t("Route an adjacent cable before bundling.", "옆 케이블도 배선한 후 함께 묶으세요.")
		return
	var group_id = next_bundle_id
	next_bundle_id += 1
	var left := INF
	var right := -INF
	for j in selected:
		var center: Vector3 = wires[j].target
		left = minf(left, center.x - WIRE_RADII[j])
		right = maxf(right, center.x + WIRE_RADII[j])
		wires[j]["secured"] = true
		wires[j]["bundle_id"] = group_id
		wires[j].fastener.hide()
		ropes.erase(j)
		grab_indices.erase(j)
		_redraw_wire(j)
	var midpoint: Vector3 = wires[index].target
	midpoint.x = (left + right) * 0.5
	var width := right - left + 0.075
	var band := Node3D.new()
	pc.add_child(band)
	band.position = midpoint
	var color := Color("30363d") if tool == 2 else Color("ded9cc")
	var band_height := 0.15 if tool == 2 else 0.065
	_box(band, Vector3(0, 0, 0.09), Vector3(width, band_height, 0.035), color)
	_box(band, Vector3(0, 0, -0.09), Vector3(width, band_height, 0.035), color)
	for side in [-1, 1]:
		_box(band, Vector3(side * width * 0.5, 0, 0), Vector3(0.035, band_height, 0.20), color)
	_box(band, Vector3(width * 0.36, 0, 0.115), Vector3(0.09, band_height + 0.025, 0.025), Color("a29c8d"))
	var offsets: Dictionary = {}
	for j in selected:
		offsets[j] = wires[j].target - midpoint
	bundles[group_id] = {"members": selected, "mesh": band, "offsets": offsets}
	if _is_integrated():
		for j in selected:
			_start_rope(j)
	moves += 1
	_show_tool_action(midpoint, tool)
	_play_sound(1)
	status.text = _t("%d cables secured together.", "케이블 %d개를 함께 고정했습니다.") % selected.size()
	_refresh()

func _release_bundle(group_id: int) -> void:
	if not bundles.has(group_id):
		return
	var group = bundles[group_id]
	for j in group.members:
		if wires[j].connected:
			status.text = _t("Cannot remove a bundle after reconnecting a member.", "재연결한 케이블이 포함된 묶음은 해제할 수 없습니다.")
			return
	_show_tool_action(group.mesh.position, 5)
	group.mesh.hide()
	group.mesh.queue_free()
	for j in group.members:
		wires[j]["bundle_id"] = -1
		wires[j]["secured"] = false
		wires[j].fastener.hide()
		_redraw_wire(j)
		_start_rope(j)
	bundles.erase(group_id)
	moves += 1
	_play_sound(1)
	status.text = _t("Bundle released.", "케이블 묶음을 해제했습니다.")
	_refresh()

# Low-poly glove and tool proxy; follows the actual physics grab node, not the cursor alone.
func _build_interaction_model() -> void:
	interaction_model = Node3D.new()
	interaction_model.name = "InteractionGlove"
	pc.add_child(interaction_model)
	var glove := Color("363b40")
	var seam := Color("bc9c6a")
	var palm = _box(interaction_model, Vector3(0.15, -0.15, 0.13), Vector3(0.28, 0.33, 0.15), glove)
	palm.rotation_degrees.z = -28
	_box(interaction_model, Vector3(0.25, -0.33, 0.13), Vector3(0.24, 0.13, 0.17), seam.darkened(0.5))
	for k in range(4):
		var finger = _box(interaction_model, Vector3(-0.05 + k * 0.073, 0.025 + k * 0.013, 0.13), Vector3(0.065, 0.20, 0.10), glove.lightened(0.10))
		finger.rotation_degrees.z = -16
		_box(interaction_model, Vector3(-0.05 + k * 0.073, 0.045 + k * 0.013, 0.19), Vector3(0.045, 0.026, 0.014), seam)
	var thumb = _box(interaction_model, Vector3(-0.05, -0.13, 0.18), Vector3(0.09, 0.17, 0.12), glove)
	thumb.rotation_degrees.z = 48
	var straps := Node3D.new()
	straps.name = "StrapTool"
	interaction_model.add_child(straps)
	_cylinder(straps, Vector3(-0.16, 0.08, 0.16), 0.12, 0.10, Color("292c30"))
	_cylinder(straps, Vector3(-0.16, 0.08, 0.215), 0.065, 0.025, Color("b1a58f"))
	var cutter := Node3D.new()
	cutter.name = "CutterTool"
	interaction_model.add_child(cutter)
	for side in [-1, 1]:
		var handle = _box(cutter, Vector3(side * 0.07 - 0.1, -0.09, 0.24), Vector3(0.075, 0.28, 0.10), Color("a57945"))
		handle.rotation_degrees.z = side * 20.0
		var jaw = _box(cutter, Vector3(side * 0.035 - 0.1, 0.12, 0.24), Vector3(0.055, 0.17, 0.075), Color("a6adb3"))
		jaw.rotation_degrees.z = -side * 17.0
	interaction_model.hide()

func _show_tool_action(point: Vector3, chosen_tool: int) -> void:
	action_point = point
	action_tool = chosen_tool
	action_time = 0.48

func _process(delta: float) -> void:
	if not is_instance_valid(interaction_model):
		return
	action_time = maxf(0.0, action_time - delta)
	var visible_action = close_view and not in_menu and panel_open and not comparing and not powered and not shop.visible and (dragged >= 0 or action_time > 0.0)
	interaction_model.visible = visible_action
	if not visible_action:
		return
	var point := action_point
	var chosen_tool := action_tool
	if dragged >= 0:
		point = drag_goal
		if ropes.has(dragged):
			var rope = ropes[dragged]
			var idx: int = grab_indices.get(dragged, 0)
			point = rope.points[clampi(idx, 0, rope.points.size() - 1)]
		chosen_tool = 1
	interaction_model.global_transform = Transform3D(camera.global_transform.basis, point + camera.global_transform.basis.z * (0.14 + (0.08 * sin(action_time * 6.0) if dragged < 0 else 0.0)))
	interaction_model.get_node("StrapTool").visible = chosen_tool in [2, 3]
	interaction_model.get_node("CutterTool").visible = chosen_tool == 5

func _show_completion() -> void:
	if is_instance_valid(completion_tween):
		completion_tween.kill()
	completion_banner.text = _t("WORK COMPLETE", "정리 완료!") + "  %s · %d/100" % [AlphaRules.grade(final_score), final_score]
	completion_banner.modulate = Color("f4e0bc")
	completion_banner.show()
	completion_tween = create_tween()
	completion_tween.tween_interval(1.7)
	completion_tween.tween_property(completion_banner, "modulate:a", 0.0, 0.65)
	completion_tween.tween_callback(completion_banner.hide)
