extends RefCounted
# Opt-in design layer; all placements use the original simulation purchase APIs.
# Facing is a logical grid direction, independent of the two mirrored legacy sprites.
const FARMS=["WEB","WAS","DB","Storage","AI","DR"]
const KEYS={"WEB":"server","WAS":"server","DB":"database","Storage":"storage","AI":"gpu","DR":"backup"}
const DIRS=[Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP]
const HOT=["server","database","cache","gpu","storage","backup"]
var enabled: bool=false
var faces: Dictionary={}
var assignments: Dictionary={}
var _signature: int=-1
var _cached: Dictionary={}

func allowed(model) -> bool:
	return not model.startup.active() and model.scenario_id in ["","endless"] and model.scenario_state!="failed"

func activate(model) -> bool:
	if not allowed(model) or enabled:
		return false
	enabled=true
	return true

func farm(model,id: String) -> String:
	var key: String=str(model.layout.get(id,""))
	var role: String=str(assignments.get(id,""))
	if KEYS.get(role,"-")==key:
		return role
	match key:
		"server","cache": return "WAS"
		"database": return "DB"
		"storage": return "Storage"
		"gpu": return "AI"
		"backup": return "DR"
	return ""

func facing(model,cell: Vector2i) -> int:
	return int(faces.get(model.cell_id(cell),2 if model.rotation_at(cell)==1 else 0))

func rotate(model,cell: Vector2i) -> void:
	var id: String=model.cell_id(cell)
	if enabled and model.layout.get(id,"") in HOT:
		faces[id]=(facing(model,cell)+1)%4

func move(from_id: String,to_id: String) -> void:
	for mapping in [faces,assignments]:
		if mapping.has(from_id):
			mapping[to_id]=mapping[from_id]
			mapping.erase(from_id)

func remove(id: String) -> void:
	faces.erase(id)
	assignments.erase(id)

func assign(model,cell: Vector2i,role: String) -> bool:
	var id: String=model.cell_id(cell)
	if not enabled or not KEYS.has(role) or model.layout.get(id,"")!=KEYS[role]:
		return false
	assignments[id]=role
	return true

func row_cells(start: Vector2i,count: int,face: int) -> Array[Vector2i]:
	var cells: Array[Vector2i]=[]
	var axis: Vector2i=Vector2i.DOWN if face%2==0 else Vector2i.RIGHT
	for i in range(clampi(count,2,6)):
		cells.append(start+axis*i)
	return cells

func clear_cell(model,cell: Vector2i) -> bool:
	return model.valid_cell(cell) and not model.layout.has(model.cell_id(cell)) and model.equipment_allowed(cell) and model.furniture_at(cell)<0

func plan(model,start: Vector2i,count: int,face: int,role: String) -> Dictionary:
	var cells: Array[Vector2i]=row_cells(start,count,face)
	var result: Dictionary={"ok":false,"cells":cells,"cost":0,"reason":"Enable infrastructure design"}
	if not enabled or not allowed(model) or not KEYS.has(role) or face<0 or face>=4:
		return result
	var key: String=KEYS[role]
	result.cost=int(model.EQUIPMENT[key].cost)*cells.size()
	result.reason="Insufficient funds or equipment limit"
	if model.cash<int(result.cost) or int(model.equipment[key])+cells.size()>int(model.EQUIPMENT[key].max):
		return result
	for cell in cells:
		result.reason="Rack row requires free rack tiles and front/rear access"
		if not clear_cell(model,cell) or not clear_cell(model,cell+DIRS[face]) or not clear_cell(model,cell-DIRS[face]):
			return result
	result.ok=true
	result.reason="Ready to build"
	return result

func build_row(model,start: Vector2i,count: int,face: int,role: String) -> bool:
	var p: Dictionary=plan(model,start,count,face,role)
	if not p.ok:
		return false
	for cell in p.cells:
		if not model.buy_at(KEYS[role],cell):
			# Preflight checks every tile and the total budget; no async between checks and commit.
			push_error("Rack row preflight diverged")
			return false
		var id: String=model.cell_id(cell)
		faces[id]=face
		assignments[id]=role
		if face>=2:
			model.rotations[id]=1
	return true

func available(model,id: String) -> bool:
	return model.layout.has(id) and not id in model.infected and not id in model.isolated

func nearest(model,id: String,nodes: Array) -> Array:
	var sorted: Array=nodes.duplicate()
	var c: Vector2i=model.parse_cell(id)
	sorted.sort_custom(func(a,b): return c.distance_squared_to(model.parse_cell(str(a)))<c.distance_squared_to(model.parse_cell(str(b))))
	return sorted

func auto_wire(model) -> int:
	if not enabled or not allowed(model):
		return 0
	var cores: Array=[]
	var switches: Array=[]
	var added: int=0
	for id in model.layout:
		if not available(model,id):
			continue
		if model.layout[id]=="network": cores.append(id)
		if model.layout[id]=="switch": switches.append(id)
	for id in switches:
		for core in nearest(model,id,cores).slice(0,2):
			if model.connect_at(model.parse_cell(id),model.parse_cell(core)):
				added+=1
	for id in model.layout:
		if farm(model,id).is_empty() or not available(model,id):
			continue
		for target in nearest(model,id,switches if not switches.is_empty() else cores).slice(0,2):
			if model.connect_at(model.parse_cell(id),model.parse_cell(target)):
				added+=1
	return added

func metrics(model) -> Dictionary:
	var signature: int=hash([enabled,model.layout,model.links,model.infected,model.isolated,model.rotations,model.rooms,model.grid_size,faces,assignments])
	if signature==_signature and not _cached.is_empty():
		return _cached
	_signature=signature
	var cores: Array=[]
	var switches: Array=[]
	var farms: Dictionary={}
	for role in FARMS:
		farms[role]={"total":0,"online":0,"dual":0}
	var adjacency: Dictionary={}
	var tor_links: int=0
	for id in model.layout:
		adjacency[id]=[]
		if available(model,id):
			if model.layout[id]=="network": cores.append(id)
			elif model.layout[id]=="switch": switches.append(id)
	for edge in model.links:
		if available(model,str(edge[0])) and available(model,str(edge[1])):
			adjacency[edge[0]].append(edge[1])
			adjacency[edge[1]].append(edge[0])
			if (edge[0] in cores and edge[1] in switches) or (edge[1] in cores and edge[0] in switches):
				tor_links+=1
	var active: Dictionary=model.active_network()
	var cells: Dictionary={}
	var aisles: Dictionary={}
	var rack_count: int=0
	var blocked: int=0
	var aligned: int=0
	var dual: int=0
	var served: int=0
	var direct: int=0
	var heat_sum: float=0.0
	for id in model.layout:
		var role: String=farm(model,id)
		if role.is_empty():
			continue
		rack_count+=1
		farms[role].total+=1
		if active.has(id): farms[role].online+=1
		var cell: Vector2i=model.parse_cell(id)
		var front: Vector2i=DIRS[facing(model,cell)]
		var accessible: bool=clear_cell(model,cell+front) and clear_cell(model,cell-front)
		var paired: bool=false
		for sign_value in [1,-1]:
			var aisle: Vector2i=cell+front*sign_value
			if not clear_cell(model,aisle):
				continue
			var aid: String=model.cell_id(aisle)
			var kind: int=1 if sign_value==1 else 2
			aisles[aid]=kind if not aisles.has(aid) or aisles[aid]==kind else 3
			var across: Vector2i=cell+front*sign_value*2
			if not farm(model,model.cell_id(across)).is_empty() and DIRS[facing(model,across)]==-front:
				paired=true
		if not accessible: blocked+=1
		if accessible and paired: aligned+=1
		var roots: Dictionary={}
		var paths: Dictionary={}
		for neighbor in adjacency[id]:
			if neighbor in cores:
				roots[neighbor]=true
			elif neighbor in switches:
				for core in adjacency[neighbor]:
					if core in cores:
						roots[core]=true
						paths[neighbor]=true
		# Two distinct ToR switches and two distinct uplinks are required.
		var redundant: bool=roots.size()>=2 and paths.size()>=2 and active.has(id)
		var connected: bool=roots.size()>0 and active.has(id)
		if connected: served+=1
		if connected and paths.is_empty(): direct+=1
		if redundant:
			dual+=1
			farms[role].dual+=1
		var factor: float=(1.18 if not accessible else (0.86 if paired else 0.97))
		heat_sum+=factor
		cells[id]={"access":accessible,"paired":paired,"dual":redundant,"served":connected,"heat":factor,"farm":role,"roots":roots.size()}
	var avg: float=heat_sum/maxf(1.0,float(rack_count)) if rack_count>0 else 1.0
	var coverage: float=float(served)/maxf(1.0,float(rack_count))
	# Bounded design bonuses/penalties layered over the original simulation.
	_cached={"racks":rack_count,"blocked":blocked,"aligned":aligned,"dual":dual,"served":served,"direct":direct,"cores":cores.size(),"switches":switches.size(),"tor_links":tor_links,"farms":farms,"cells":cells,"aisles":aisles,"heat":avg if enabled else 1.0,"power":clampf(1.0+(avg-1.0)*0.30,0.95,1.06) if enabled else 1.0,"network":clampf(0.86+0.14*coverage+0.06*float(dual)/maxf(1.0,float(rack_count)),0.86,1.06) if enabled and rack_count>0 else 1.0}
	return _cached

func snapshot() -> Dictionary:
	return {"enabled":enabled,"faces":faces.duplicate(),"assignments":assignments.duplicate()}

func restore(model,data) -> void:
	if not data is Dictionary or not allowed(model):
		return
	enabled=bool(data.get("enabled",false))
	var saved_faces=data.get("faces",{})
	if saved_faces is Dictionary:
		for id in saved_faces:
			if model.layout.get(id,"") in HOT:
				faces[id]=clampi(int(saved_faces[id]),0,3)
	var saved_roles=data.get("assignments",{})
	if saved_roles is Dictionary:
		for id in saved_roles:
			var role: String=str(saved_roles[id])
			if KEYS.has(role) and model.layout.get(id,"") == KEYS[role]:
				assignments[id]=role
