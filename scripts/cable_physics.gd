extends RefCounted
## Fixed-step XPBD rope. Particles carry Verlet velocity; endpoints and guides
## are kinematic. Distances preserve length, two-hop constraints resist sharp bends.
const ITERATIONS = 9
const GRAVITY = Vector3(0, -9.81, 0)
const DAMPING = 0.975
const STRETCH_COMPLIANCE = 0.000003
const BEND_COMPLIANCE = 0.003
var points := PackedVector3Array()
var previous := PackedVector3Array()
var rest := PackedFloat32Array()
var bend := PackedFloat32Array()
var pins: Dictionary = {}
var radius: float = 0.04
var contact_count := 0

func reset(path: PackedVector3Array, wire_radius: float) -> void:
	points.clear()
	previous.clear()
	rest.clear()
	bend.clear()
	pins.clear()
	radius = wire_radius
	if path.size() < 2:
		return
	var cumulative := PackedFloat32Array([0.0])
	for i in range(1, path.size()):
		cumulative.append(cumulative[-1] + path[i - 1].distance_to(path[i]))
	var total: float = cumulative[-1]
	var count := clampi(ceili(total / 0.15) + 1, 16, 64)
	var segment := 1
	for i in range(count):
		var distance := total * float(i) / float(count - 1)
		while segment < path.size() - 1 and cumulative[segment] < distance:
			segment += 1
		var span := maxf(0.000001, cumulative[segment] - cumulative[segment - 1])
		points.append(path[segment - 1].lerp(path[segment], clampf((distance - cumulative[segment - 1]) / span, 0.0, 1.0)))
	previous = points.duplicate()
	for i in range(count - 1):
		rest.append(maxf(0.0001, total / float(count - 1)))
	for i in range(count - 2):
		bend.append(points[i].distance_to(points[i + 2]))

func closest_index(target: Vector3, start: int = 1) -> int:
	var index := clampi(start, 1, points.size() - 2)
	var distance := INF
	for i in range(index, points.size() - 1):
		var d := points[i].distance_squared_to(target)
		if d < distance:
			distance = d
			index = i
	return index

func pin(index: int, target: Vector3) -> void:
	if index >= 0 and index < points.size():
		pins[index] = target

func _weight(index: int) -> float:
	return 0.0 if pins.has(index) else 1.0

func _distance(a: int, b: int, target: float, alpha: float, lambda: float) -> float:
	var direction := points[b] - points[a]
	var length := direction.length()
	var wa := _weight(a)
	var wb := _weight(b)
	if length < 0.000001 or wa + wb <= 0.0:
		return lambda
	var change := (-(length - target) - alpha * lambda) / (wa + wb + alpha)
	var normal := direction / length
	points[a] -= normal * change * wa
	points[b] += normal * change * wb
	return lambda + change

func _solid(index: int, raw: AABB) -> void:
	var box := raw.grow(radius + 0.006)
	var p := points[index]
	if not box.has_point(p):
		return
	var gaps := [p.x-box.position.x, box.end.x-p.x, p.y-box.position.y, box.end.y-p.y, p.z-box.position.z, box.end.z-p.z]
	var face := 0
	for k in range(1, 6):
		if gaps[k] < gaps[face]:
			face = k
	var axis := floori(float(face) / 2.0)
	p[axis] = (box.position[axis] - 0.001) if face % 2 == 0 else (box.end[axis] + 0.001)
	points[index] = p
	previous[index] = previous[index].lerp(p, 0.35)
	contact_count += 1

func _separate(a: int, b: int) -> void:
	var offset := points[b] - points[a]
	var distance := offset.length()
	var minimum := radius * 2.0
	var wa := _weight(a)
	var wb := _weight(b)
	if distance >= minimum or wa + wb <= 0.0:
		return
	var normal := offset / distance if distance > 0.000001 else Vector3.FORWARD
	var correction := normal * (minimum - distance) / (wa + wb)
	points[a] -= correction * wa
	points[b] += correction * wb
	contact_count += 1

func _other(index: int, path: PackedVector3Array, other_radius: float) -> void:
	var minimum := radius + other_radius
	for j in range(path.size() - 1):
		var a := path[j]
		var b := path[j + 1]
		if points[index].distance_squared_to(a) > (a.distance_to(b) + minimum) * (a.distance_to(b) + minimum):
			continue
		var closest := Geometry3D.get_closest_point_to_segment(points[index], a, b)
		var offset := points[index] - closest
		var d := offset.length()
		if d < minimum:
			points[index] = closest + (offset / d if d > 0.000001 else Vector3.FORWARD) * minimum
			contact_count += 1

func step(dt: float, solids: Array[AABB], neighbors: Array, space: PhysicsDirectSpaceState3D = null) -> void:
	if points.size() < 2:
		return
	contact_count = 0
	for i in range(points.size()):
		if pins.has(i):
			points[i] = pins[i]
			previous[i] = points[i]
			continue
		var old := points[i]
		points[i] += (points[i] - previous[i]) * DAMPING + GRAVITY * dt * dt
		previous[i] = old
		# Jolt ray query catches fast motion through thin rigid components.
		if space != null and old.distance_squared_to(points[i]) > 0.000001:
			var query := PhysicsRayQueryParameters3D.create(old, points[i], 2)
			var hit := space.intersect_ray(query)
			if not hit.is_empty():
				points[i] = hit.position + hit.normal * (radius + 0.006)
				previous[i] = points[i]
				contact_count += 1
	var stretch_lambda := PackedFloat32Array()
	stretch_lambda.resize(rest.size())
	var bend_lambda := PackedFloat32Array()
	bend_lambda.resize(bend.size())
	var stretch_alpha := STRETCH_COMPLIANCE / (dt * dt)
	var bend_alpha := BEND_COMPLIANCE / (dt * dt)
	for iteration in range(ITERATIONS):
		for j in range(rest.size()):
			stretch_lambda[j] = _distance(j, j + 1, rest[j], stretch_alpha, stretch_lambda[j])
		for j in range(bend.size()):
			bend_lambda[j] = _distance(j, j + 2, bend[j], bend_alpha, bend_lambda[j])
		for j in range(1, points.size()):
			for k in range(j + 3, points.size()):
				_separate(j, k)
			if pins.has(j):
				continue
			# Other cables are sampled as obstacles. Dynamic pairs are resolved
			# sequentially, not a globally coupled two-way contact solve.
			if iteration % 3 == 0:
				for neighbor in neighbors:
					_other(j, neighbor.points, neighbor.radius)
			points[j].y = maxf(points[j].y, -2.17 + radius)
			for box in solids:
				_solid(j, box)
		for j in pins:
			points[j] = pins[j]
