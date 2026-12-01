extends RefCounted
## Coupled, game-scale position-based rod approximation. Existing Rope objects
## supply arc-length resampling, endpoint anchors and fixed rest lengths.
## Pair contacts are symmetric particle contacts, not exact segment CCD.
const CELL := .18
const ITERATIONS := 7
const RADIUS := .044
var contacts := 0
func length_of(rest: PackedFloat32Array) -> float:
	var total := 0.0
	for d in rest:
		total+=d
	return total
func remember(points: PackedVector3Array) -> PackedVector3Array:
	var shape := PackedVector3Array()
	shape.resize(points.size())
	for j in range(1,points.size()-1):
		shape[j]=points[j]-(points[j-1]+points[j+1])*.5
	return shape
func _weight(r, j: int) -> float:
	return 0.0 if r.pins.has(j) else 1.0
func _grid_key(p: Vector3) -> Vector3i:
	return Vector3i(floori(p.x/CELL),floori(p.y/CELL),floori(p.z/CELL))
func _contacts(wires: Array) -> void:
	var grid := {}
	for i in range(wires.size()):
		var r = wires[i].rope
		for j in range(r.points.size()):
			var key := _grid_key(r.points[j])
			for x in range(-1,2):
				for y in range(-1,2):
					for z in range(-1,2):
						var near := key+Vector3i(x,y,z)
						for pair in grid.get(near,[]):
							var k: int=pair.x
							var l: int=pair.y
							if k==i and abs(j-l)<3:
								continue
							var other = wires[k].rope
							var d: Vector3=r.points[j]-other.points[l]
							var dist := d.length()
							var minimum := RADIUS*2.0
							var wa := _weight(r,j)
							var wb := _weight(other,l)
							if dist>=minimum or wa+wb==0.0:
								continue
							var normal := d/dist if dist>.00001 else Vector3.RIGHT
							var correction := normal*(minimum-dist)/(wa+wb)
							r.points[j]+=correction*wa
							other.points[l]-=correction*wb
							# Dampen tangential motion near contact.
							r.previous[j]=r.previous[j].lerp(r.points[j],.16)
							other.previous[l]=other.previous[l].lerp(other.points[l],.16)
							contacts+=1
			if not grid.has(key):
				grid[key]=[]
			grid[key].append(Vector2i(i,j))
func step(wires: Array,dt: float,active: int=-1,particle: int=-1,target: Vector3=Vector3.ZERO,space: PhysicsDirectSpaceState3D=null) -> void:
	contacts=0
	dt=minf(dt,1.0/30.0)
	for w in wires:
		var r = w.rope
		for j in range(r.points.size()):
			if r.pins.has(j):
				r.points[j]=r.pins[j]
				r.previous[j]=r.points[j]
				continue
			var old: Vector3=r.points[j]
			r.points[j]+=(r.points[j]-r.previous[j])*.80+Vector3(0,-2.8,-1.0)*dt*dt
			r.previous[j]=old
			if space!=null and old.distance_squared_to(r.points[j])>.000001:
				var q:=PhysicsRayQueryParameters3D.create(old,r.points[j],2)
				var hit:=space.intersect_ray(q)
				if not hit.is_empty():
					r.points[j]=hit.position+hit.normal*(RADIUS+.01)
					r.previous[j]=r.points[j]
	for iteration in range(ITERATIONS):
		for i in range(wires.size()):
			var r = wires[i].rope
			if i==active and particle>0 and particle<r.points.size()-1:
				r.points[particle]=r.points[particle].lerp(target,.24)
			for j in range(r.rest.size()):
				var a: Vector3=r.points[j]
				var b: Vector3=r.points[j+1]
				var d:=b-a
				var dist:=d.length()
				var wa:=_weight(r,j)
				var wb:=_weight(r,j+1)
				if dist>.00001 and wa+wb>0.0:
					var correction: Vector3=d/dist*(dist-float(r.rest[j]))/(wa+wb+.015)
					r.points[j]+=correction*wa
					r.points[j+1]-=correction*wb
			var shape: PackedVector3Array=wires[i].memory
			for j in range(1,r.points.size()-1):
				if i==active and j==particle:
					continue
				var desired: Vector3=(r.points[j-1]+r.points[j+1])*.5+shape[j]
				r.points[j]=r.points[j].lerp(desired,.08 if i==active else .22)
		if iteration%2==0:
			_contacts(wires)
		for w in wires:
			var r = w.rope
			for j in range(r.points.size()):
				if r.pins.has(j):
					r.points[j]=r.pins[j]
					continue
				var p: Vector3=r.points[j]
				p.x=clampf(p.x,-3.1,3.1)
				p.y=clampf(p.y,-1.50,1.50)
				p.z=clampf(p.z,.11,1.30)
				r.points[j]=p
