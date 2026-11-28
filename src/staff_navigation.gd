extends RefCounted

# Fixed-step reservations: both ends of a moving edge remain occupied until arrival.
const STEP = 0.65
var agents: Array = []
var elapsed: float = 0.0
var signature: int = -1

func sync(model) -> void:
	var roles: Array = []
	for worker in model.staff:
		roles.append([worker.id,worker.role])
	var fingerprint: int = hash([model.get_instance_id(),model.grid_size,model.layout,model.rooms,model.zones,roles])
	if fingerprint==signature:
		return
	signature = fingerprint
	elapsed = 0.0
	agents.clear()
	var occupied: Dictionary = {}
	var goals: Dictionary = {}
	var cells: Array = []
	for y in range(model.grid_size-1,-1,-1):
		for x in range(model.grid_size-1,-1,-1):
			var cell := Vector2i(x,y)
			if model.walkable(cell):
				cells.append(cell)
	for index in range(model.staff.size()):
		var spawn := Vector2i(-1,-1)
		for cell in cells:
			if not occupied.has(cell) and not goals.has(cell) and model.room_index(cell)<0:
				spawn = cell
				break
		if spawn.x<0:
			for cell in cells:
				if not occupied.has(cell) and not goals.has(cell):
					spawn = cell
					break
		if spawn.x<0:
			continue
		occupied[spawn] = true
		var role: String = model.staff[index].role
		var destination := spawn
		var zone := "SOC" if role=="Security" else ("Office" if role=="Research" else "Server")
		var best := 10000
		for cell in cells:
			if occupied.has(cell) or goals.has(cell) or model.zone_at(cell)!=zone:
				continue
			var adjacent := false
			for delta in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.DOWN,Vector2i.UP]:
				if role=="Operations":
					adjacent = adjacent or model.layout.has(model.cell_id(cell+delta))
				else:
					adjacent = adjacent or (model.furniture_at(cell+delta)>=0 and model.zone_at(cell+delta)==zone)
			if not adjacent:
				continue
			var path: Array = model.walking_path(spawn,cell,occupied)
			if not path.is_empty() and path.size()<best:
				best = path.size()
				destination = cell
		goals[destination] = true
		agents.append({"index":index,"cell":spawn,"next":spawn,"home":spawn,"goal":destination,"returning":false,"dwell":0,"working":false,"wait":0})
	plan(model)

func plan(model) -> void:
	var reserved: Dictionary = {}
	for agent in agents:
		reserved[agent.cell] = true
	for agent in agents:
		agent.next = agent.cell
		agent.working = false
		var target: Vector2i = agent.home if agent.returning else agent.goal
		if agent.cell==target:
			if agent.goal==agent.home:
				continue
			agent.dwell += 1
			agent.working = not agent.returning
			if agent.dwell>=4:
				agent.returning = not agent.returning
				agent.dwell = 0
			continue
		var path: Array = model.walking_path(agent.cell,target,reserved)
		if path.size()>1:
			agent.next = path[1]
			agent.wait = 0
			reserved[agent.next] = true
		else:
			agent.wait += 1
			if agent.wait>=4:
				# Yield into an available adjacent tile instead of forcing a collision.
				for delta in [Vector2i.LEFT,Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN]:
					var alternate: Vector2i = agent.cell+delta
					if not reserved.has(alternate) and model.can_walk(agent.cell,alternate):
						agent.next = alternate
						reserved[alternate] = true
						agent.wait = 0
						break

func advance(model,delta: float) -> void:
	sync(model)
	elapsed += minf(delta,0.2)
	while elapsed>=STEP:
		elapsed -= STEP
		for agent in agents:
			agent.cell = agent.next
		plan(model)

func position(agent: Dictionary) -> Vector2:
	return Vector2(agent.cell).lerp(Vector2(agent.next),clampf(elapsed/STEP,0.0,1.0))

func reservations_valid(model) -> bool:
	var used: Dictionary = {}
	for agent in agents:
		if not model.walkable(agent.cell) or used.has(agent.cell):
			return false
		used[agent.cell] = true
	for agent in agents:
		if agent.next==agent.cell:
			continue
		if used.has(agent.next) or not model.can_walk(agent.cell,agent.next):
			return false
		used[agent.next] = true
	return true
