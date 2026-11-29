extends RefCounted
# Unified sculpted casual-style props and staff. Art is original procedural mesh geometry.
var materials:Dictionary={}
var meshes:Dictionary={}
func mat(hex:String)->StandardMaterial3D:
	if not materials.has(hex):
		var m:=StandardMaterial3D.new()
		m.albedo_color=Color(hex)
		m.roughness=0.75
		materials[hex]=m
	return materials[hex]
func oval(p:Node3D,pos:Vector3,dim:Vector3,hex:String)->MeshInstance3D:
	if not meshes.has("oval"):
		var mesh:=SphereMesh.new()
		mesh.radius=0.5
		mesh.height=1
		mesh.radial_segments=18
		mesh.rings=12
		meshes["oval"]=mesh
	var obj:=MeshInstance3D.new()
	obj.mesh=meshes["oval"]
	obj.material_override=mat(hex)
	p.add_child(obj)
	obj.position=pos
	obj.scale=dim
	return obj
func limb(p:Node3D,a:Vector3,b:Vector3,r1:float,r2:float,hex:String)->MeshInstance3D:
	var mesh:=CylinderMesh.new()
	mesh.top_radius=r2
	mesh.bottom_radius=r1
	mesh.height=a.distance_to(b)
	mesh.radial_segments=12
	var obj:=MeshInstance3D.new()
	obj.mesh=mesh
	obj.material_override=mat(hex)
	p.add_child(obj)
	obj.position=(a+b)*0.5
	obj.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
	return obj
func block(p:Node3D,pos:Vector3,dim:Vector3,hex:String)->MeshInstance3D:
	var key:String=str(dim)
	if not meshes.has(key):
		var m:=BoxMesh.new()
		m.size=dim
		meshes[key]=m
	var obj:=MeshInstance3D.new()
	obj.mesh=meshes[key]
	obj.material_override=mat(hex)
	p.add_child(obj)
	obj.position=pos
	return obj
func tree(p:Node3D,at:Vector3,seed:int)->Node3D:
	var root:=Node3D.new()
	p.add_child(root)
	root.position=at
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed
	var h:float=rng.randf_range(1.35,1.9)
	var colors:Array=["#315d3d","#477e43","#619c48","#82b45b","#a3c36b"]
	limb(root,Vector3.ZERO,Vector3(0,h*0.76,0),0.095,0.043,"#85613d")
	for i in range(5):
		var a:float=i*TAU/5.0+rng.randf_range(-0.25,0.25)
		var tip:=Vector3(cos(a)*h*0.23,h*(0.66+float(i%2)*0.1),sin(a)*h*0.23)
		limb(root,Vector3(0,h*0.33,0),tip,0.032,0.014,"#92704b")
		oval(root,tip,Vector3(h*0.58,h*0.47,h*0.54),colors[(i+1)%colors.size()])
		for j in range(3):
			var theta:float=a+j*2.4
			var offset:=Vector3(cos(theta)*h*0.13,h*0.14,sin(theta)*h*0.13)
			oval(root,tip+offset,Vector3(h*0.34,h*0.30,h*0.35),colors[(i+j+2)%colors.size()])
	oval(root,Vector3(0,h*0.92,0),Vector3(h*0.63,h*0.55,h*0.59),"#6c9d51")
	return root
func flowerbed(p:Node3D,at:Vector3,seed:int)->void:
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed
	for i in range(5):
		var pos:Vector3=at+Vector3(-0.24+i*0.12,0,0)
		oval(p,pos,Vector3(0.24,0.18,0.22),"#527b41")
		for j in range(3):
			var flower:=pos+Vector3(rng.randf_range(-0.07,0.07),0.10+rng.randf_range(0,0.04),rng.randf_range(-0.07,0.07))
			oval(p,flower,Vector3(0.095,0.068,0.095),["#e59bb1","#f0c0cd","#eddb89","#a5a7e9"][posmod(seed+j+i,4)])
func technician(p:Node3D,index:int)->Node3D:
	var root:=Node3D.new()
	p.add_child(root)
	var skin:String=["#e8b58a","#c99265","#f0c69b","#c68760"][index%4]
	var shirt:String=["#3b8195","#3b7891","#4b877e","#416e91"][index%4]
	var hair:String=["#624334","#35373a","#79523a","#443631"][index%4]
	# Soft shapes and articulated limbs, not imported block characters.
	oval(root,Vector3(0,0.43,0),Vector3(0.29,0.32,0.20),shirt)
	oval(root,Vector3(0,0.27,0),Vector3(0.24,0.15,0.18),"#344d5d")
	oval(root,Vector3(0,0.56,0),Vector3(0.10,0.12,0.09),skin)
	oval(root,Vector3(0,0.70,0.012),Vector3(0.34,0.34,0.31),skin)
	oval(root,Vector3(0,0.74,-0.047),Vector3(0.34,0.26,0.24),hair)
	for side in [-1,1]:
		oval(root,Vector3(side*0.168,0.69,0),Vector3(0.056,0.088,0.056),skin)
		oval(root,Vector3(side*0.061,0.715,0.153),Vector3(0.035,0.045,0.020),"#25333b")
		oval(root,Vector3(side*0.055,0.727,0.163),Vector3(0.012,0.013,0.009),"#f7eee1")
		oval(root,Vector3(side*0.086,0.665,0.139),Vector3(0.045,0.020,0.014),"#d78f76")
	oval(root,Vector3(0,0.685,0.162),Vector3(0.041,0.046,0.036),skin)
	oval(root,Vector3(0,0.635,0.145),Vector3(0.056,0.013,0.016),"#925f50")
	oval(root,Vector3(0,0.84,-0.008),Vector3(0.38,0.19,0.35),"#edbb39")
	oval(root,Vector3(0,0.795,0.04),Vector3(0.43,0.044,0.40),"#ffd56a")
	oval(root,Vector3(0,0.89,-0.018),Vector3(0.075,0.036,0.25),"#ffe18b")
	for side in [-1,1]:
		block(root,Vector3(side*0.075,0.43,0.102),Vector3(0.047,0.20,0.017),"#e8b75a")
		var leg:=Node3D.new()
		root.add_child(leg)
		leg.name="LegL" if side<0 else "LegR"
		leg.position=Vector3(side*0.071,0.26,0)
		oval(leg,Vector3(0,-0.092,0),Vector3(0.112,0.20,0.115),"#2d455b")
		oval(leg,Vector3(0,-0.205,0.031),Vector3(0.126,0.09,0.181),"#27333d")
		var arm:=Node3D.new()
		root.add_child(arm)
		arm.name="ArmL" if side<0 else "ArmR"
		arm.position=Vector3(side*0.153,0.49,0)
		arm.rotation.z=side*0.10
		oval(arm,Vector3(side*0.026,-0.076,0),Vector3(0.09,0.17,0.10),shirt)
		oval(arm,Vector3(side*0.028,-0.173,0.025),Vector3(0.087,0.09,0.09),skin)
	block(root,Vector3(0.10,0.49,0.106),Vector3(0.075,0.055,0.02),"#dbe8e4")
	return root
func animate(root:Node3D,t:float,moving:bool)->void:
	if root.get_child_count()==0:
		return
	var rig:=root.get_child(0) as Node3D
	if rig==null:
		return
	var wave:float=sin(t*8.5)*0.42 if moving else 0.0
	for key in ["LegL","LegR","ArmL","ArmR"]:
		var limb_node:=rig.get_node_or_null(key) as Node3D
		if limb_node!=null:
			limb_node.rotation.x=wave if key in ["LegL","ArmR"] else -wave
