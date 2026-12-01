extends RefCounted
## Depth-aware geometric contact solver. Work plane uses XY; +Z is toward player.
## It is intentionally not a full rope/rope contact or knot simulation.
const SAMPLE_STEP = 0.055
const CONTACT_MARGIN = 0.035
const SHOULDER = 0.28

static func length_of(points: PackedVector3Array) -> float:
	var total = 0.0
	for j in range(1, points.size()):
		total += points[j - 1].distance_to(points[j])
	return total

static func constrain(points: PackedVector3Array, obstacles: Array[AABB], radius: float) -> PackedVector3Array:
	if points.size() < 2:
		return points.duplicate()
	var samples = PackedVector3Array([points[0]])
	for j in range(1, points.size()):
		var count = maxi(1, ceili(points[j - 1].distance_to(points[j]) / SAMPLE_STEP))
		for k in range(1, count + 1):
			samples.append(points[j - 1].lerp(points[j], float(k) / float(count)))
	# Keep the actual port endpoints fixed. Obstacles have soft shoulders to
	# prevent sharp spikes when the cable meets a raised component.
	for j in range(1, samples.size() - 1):
		var p = samples[j]
		for raw in obstacles:
			var box = raw.grow(radius + CONTACT_MARGIN + SAMPLE_STEP)
			var dx = maxf(maxf(box.position.x - p.x, p.x - box.end.x), 0.0)
			var dy = maxf(maxf(box.position.y - p.y, p.y - box.end.y), 0.0)
			var distance = Vector2(dx, dy).length()
			if distance < SHOULDER and p.z < box.end.z:
				var blend = 1.0 - smoothstep(0.0, SHOULDER, distance)
				p.z = lerpf(p.z, box.end.z, blend)
		samples[j] = p
	return samples

static func clear_of_solids(points: PackedVector3Array, obstacles: Array[AABB], radius: float) -> bool:
	# Check actual segments against inflated volumes (not only sampled vertices).
	# Ports lie on the devices' edges and must not be teleported to clear them.
	for box in obstacles:
		var expanded = box.grow(radius + CONTACT_MARGIN * 0.5)
		for j in range(1, points.size()):
			if expanded.intersects_segment(points[j - 1], points[j]) != null:
				return false
	return true
