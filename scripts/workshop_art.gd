extends RefCounted
## Original procedural art layer. No changes to the cable solver or task rules.
const WALNUT = preload("res://assets/materials/walnut.png")
const POWDER = preload("res://assets/materials/powder.png")
const BRUSHED = preload("res://assets/materials/brushed.png")
const DISPLAY = preload("res://assets/materials/display.png")

static func surface(node: MeshInstance3D, texture: Texture2D, tint: Color, roughness: float, metallic: float, scale: Vector3 = Vector3.ONE) -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = texture
	mat.albedo_color = tint
	mat.roughness = roughness
	mat.metallic = metallic
	mat.uv1_scale = scale
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	node.material_override = mat

static func build(game) -> void:
	var art := Node3D.new()
	art.name = "WorkshopArt"
	game.pc.add_child(art)
	# All decorative scenery stays behind the cable interaction volume.
	var wall: MeshInstance3D = game._box(art, Vector3(0, 1, -4.0), Vector3(30, 15, 0.2), Color("3a3b40"))
	surface(wall, POWDER, Color("65615f"), 0.93, 0.0, Vector3(6, 3, 1))
	game._box(art, Vector3(0, -2.83 if game._is_desk() else -3.48, -1.2), Vector3(30, 0.22, 15), Color("504b48"))
	for x in [-10.0, -7.5, 7.5, 10.0]:
		var panel: MeshInstance3D = game._box(art, Vector3(x, 1.2, -3.78), Vector3(2.30, 8.0, 0.12), Color("463b34"))
		surface(panel, WALNUT, Color("b69f90"), 0.76, 0.0, Vector3(1, 3, 1))
	# Pegboard, tools and shelf create a recognizable electronics workshop.
	var peg: MeshInstance3D = game._box(art, Vector3(-5.5, 1.2, -3.64), Vector3(2.5, 4.1, 0.12), Color("827464"))
	surface(peg, POWDER, Color("b3a18a"), 0.95, 0.0)
	for row in range(10):
		for col in range(6):
			game._cylinder(art, Vector3(-6.52 + col * 0.40, -0.50 + row * 0.37, -3.56), 0.045, 0.012, Color("393632"))
	for j in range(4):
		var x := -6.40 + j * 0.58
		game._box(art, Vector3(x, 1.82, -3.44), Vector3(0.075, 0.60, 0.075), Color("bbc0c3"))
		game._box(art, Vector3(x, 1.32, -3.44), Vector3(0.18, 0.42, 0.16), Color("b7803c"))
	for y in [0.7, 2.4]:
		var shelf: MeshInstance3D = game._box(art, Vector3(5.8, y, -3.27), Vector3(2.6, 0.14, 0.8), Color.WHITE)
		surface(shelf, WALNUT, Color.WHITE, 0.64, 0.0)
		for j in range(3):
			game._box(art, Vector3(4.95 + j * 0.83, y + 0.32, -3.37), Vector3(0.72, 0.48, 0.58), Color("4b555b"))
			game._box(art, Vector3(4.95 + j * 0.83, y + 0.33, -3.07), Vector3(0.22, 0.11, 0.025), Color("b4b9ae"))
	if not game._is_desk():
		var bench: MeshInstance3D = game._box(art, Vector3(0, -3.09, -0.8), Vector3(13.01, 0.32, 5.81), Color.WHITE)
		surface(bench, WALNUT, Color.WHITE, 0.55, 0.0, Vector3(2, 1, 1))
		game._box(art, Vector3(0, -2.916, -0.40), Vector3(9.9, 0.035, 2.9), Color("28292c"))
		for x in [-5.3, 5.3]:
			game._box(art, Vector3(x, -3.32, -0.8), Vector3(0.42, 0.35, 2.4), Color("262a2c"))
	else:
		# Desk top skin stops before the sockets and collision volumes.
		var top: MeshInstance3D = game._box(art, Vector3(0, 0.496, -0.65), Vector3(8.38, 0.012, 2.08), Color.WHITE)
		surface(top, WALNUT, Color.WHITE, 0.58, 0.0, Vector3(2, 1, 1))
		game._box(art, Vector3(0, -2.705, -0.65), Vector3(10.0, 0.025, 3.4), Color("71645c"))
	# Warm task lamp and diffuser placed outside the interactive silhouette.
	game._box(art, Vector3(-5.0, -2.83, -1.8), Vector3(0.75, 0.12, 0.75), Color("303237"))
	game._box(art, Vector3(-5.0, -0.8, -1.8), Vector3(0.12, 4.0, 0.12), Color("393c40"))
	game._box(art, Vector3(-4.4, 1.25, -1.8), Vector3(1.35, 0.13, 0.12), Color("393c40"))
	game._box(art, Vector3(-3.85, 1.32, -1.8), Vector3(0.88, 0.24, 0.53), Color("22272c"))
	game._box(art, Vector3(-3.85, 1.18, -1.8), Vector3(0.74, 0.04, 0.43), Color("ffe6ba"), true)

static func pcb_details(game) -> void:
	var art: Node3D = game.pc.get_node("WorkshopArt")
	if game._is_desk() or game.STAGES[game.stage]["rear"]:
		return
	# Original fine copper traces, board chips, metallic shielding and fasteners.
	for i in range(15):
		var y := -0.34 + i * 0.075
		game._box(art, Vector3(-2.94, y, 0.001), Vector3(0.72, 0.014, 0.015), Color("566d59"))
		game._box(art, Vector3(-3.30, y + 0.035, 0.001), Vector3(0.014, 0.07, 0.015), Color("566d59"))
	for x in [-2.75, -2.35, -1.95]:
		game._box(art, Vector3(x, -0.19, 0.04), Vector3(0.22, 0.20, 0.065), Color("1d2528"))
		for j in range(5):
			for side in [-1, 1]:
				game._box(art, Vector3(x - 0.075 + j * 0.037, -0.19 + side * 0.115, 0.04), Vector3(0.017, 0.04, 0.025), Color("b8b5a5"))
	for y in [-0.10, 0.06, 0.22]:
		game._cylinder(art, Vector3(-0.22, y, 0.08), 0.055, 0.13, Color("a1a2a0"))
	# VRM shroud with a brushed surface, below the cable plane.
	var shield: MeshInstance3D = game._box(art, Vector3(-3.32, 1.03, 0.12), Vector3(0.26, 1.03, 0.16), Color.WHITE)
	surface(shield, BRUSHED, Color("77808c"), 0.37, 0.62)
