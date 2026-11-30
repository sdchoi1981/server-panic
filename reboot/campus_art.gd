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
	var colors:Array=["#4e943d","#70b33d","#93ca42","#b6dc58","#d1eb72"]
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
	oval(root,Vector3(0,h*0.92,0),Vector3(h*0.63,h*0.55,h*0.59),"#a9d847")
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
	var shirt:String=["#426a9b","#526b8f","#72849b","#46658e"][index%4]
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
	oval(root,Vector3(0,0.84,-0.008),Vector3(0.38,0.19,0.35),"#e3e9f0")
	oval(root,Vector3(0,0.795,0.04),Vector3(0.43,0.044,0.40),"#f6f8fa")
	oval(root,Vector3(0,0.89,-0.018),Vector3(0.075,0.036,0.25),"#afc4e0")
	for side in [-1,1]:
		block(root,Vector3(side*0.075,0.43,0.102),Vector3(0.047,0.20,0.017),"#a0b9da")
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

# RC68 original interior asset collection; proportions fit the existing campus layout.
const INTERIOR_PROPS=["desk","monitor","keyboard","chair","sofa","coffee","shelf","lamp","plant"]

func interior_prop(parent:Node3D,key:String,at:Vector3,target:float,by_height:bool,yaw:float)->Node3D:
	var root:=Node3D.new()
	parent.add_child(root)
	root.position=at
	root.rotation.y=yaw
	var p:=Node3D.new()
	root.add_child(p)
	var width:float=1.0
	var height:float=1.0
	match key:
		"desk":
			width=1.0
			height=0.38
			block(p,Vector3(0,0.35,0),Vector3(1.0,0.055,0.48),"#e4eaf0")
			block(p,Vector3(0,0.31,-0.17),Vector3(0.90,0.055,0.09),"#66788c")
			for x in [-0.42,0.42]:
				for z in [-0.18,0.18]:
					block(p,Vector3(x,0.16,z),Vector3(0.045,0.32,0.045),"#526275")
			block(p,Vector3(0.30,0.19,0),Vector3(0.24,0.25,0.38),"#c4d0dd")
			for y in [0.14,0.23]:
				block(p,Vector3(0.30,y,0.198),Vector3(0.19,0.018,0.014),"#71869a")
		"monitor":
			width=1.0
			height=0.68
			block(p,Vector3(0,0.035,0),Vector3(0.48,0.07,0.27),"#536174")
			block(p,Vector3(0,0.18,-0.04),Vector3(0.11,0.26,0.10),"#68798b")
			block(p,Vector3(0,0.42,0),Vector3(1.0,0.50,0.085),"#26364a")
			block(p,Vector3(0,0.42,0.047),Vector3(0.92,0.42,0.012),"#426b94")
			block(p,Vector3(-0.28,0.42,0.057),Vector3(0.22,0.33,0.008),"#729ec7")
			for i in range(5):
				var bar:float=0.06+float((i*7)%4)*0.055
				block(p,Vector3(-0.04+i*0.09,0.25+bar/2.0,0.058),Vector3(0.055,bar,0.008),"#b1d8fa")
		"keyboard":
			width=1.0
			height=0.08
			block(p,Vector3(0,0.03,0),Vector3(1.0,0.06,0.36),"#2e4054")
			for x in range(11):
				for z in range(3):
					block(p,Vector3(-0.44+x*0.087,0.067,-0.115+z*0.09),Vector3(0.068,0.012,0.064),"#c6d3e1")
		"chair":
			width=0.62
			height=1.0
			for i in range(5):
				var a:float=TAU*i/5.0
				var tip:=Vector3(cos(a)*0.25,0.055,sin(a)*0.25)
				limb(p,Vector3(0,0.10,0),tip,0.027,0.027,"#546578")
				oval(p,tip,Vector3(0.09,0.10,0.09),"#293747")
			limb(p,Vector3(0,0.08,0),Vector3(0,0.48,0),0.065,0.045,"#718599")
			oval(p,Vector3(0,0.48,0),Vector3(0.49,0.13,0.47),"#eaa33d")
			oval(p,Vector3(0,0.76,-0.19),Vector3(0.48,0.48,0.13),"#eaa33d")
			for x in [-0.27,0.27]:
				block(p,Vector3(x,0.58,0),Vector3(0.045,0.22,0.045),"#62758b")
				block(p,Vector3(x,0.69,0),Vector3(0.08,0.055,0.30),"#34465b")
		"sofa":
			width=1.0
			height=0.55
			for x in [-0.39,0.39]:
				for z in [-0.20,0.20]:
					block(p,Vector3(x,0.045,z),Vector3(0.075,0.09,0.075),"#526477")
			block(p,Vector3(0,0.17,0),Vector3(1.0,0.20,0.53),"#f1a23d")
			for x in [-0.21,0.21]:
				oval(p,Vector3(x,0.28,0.035),Vector3(0.42,0.14,0.46),"#ffd17c")
				oval(p,Vector3(x,0.38,-0.18),Vector3(0.43,0.32,0.18),"#f8b84b")
			for x in [-0.45,0.45]:
				oval(p,Vector3(x,0.32,0),Vector3(0.16,0.25,0.55),"#e99532")
		"coffee":
			width=1.0
			height=0.50
			limb(p,Vector3(0,0.02,0),Vector3(0,0.10,0),0.33,0.20,"#63788e")
			limb(p,Vector3(0,0.10,0),Vector3(0,0.43,0),0.065,0.065,"#53677b")
			limb(p,Vector3(0,0.43,0),Vector3(0,0.49,0),0.50,0.50,"#e5eaf0")
			block(p,Vector3(-0.12,0.51,0),Vector3(0.20,0.04,0.28),"#7298c7")
		"shelf":
			width=0.52
			height=1.0
			for x in [-0.25,0.25]:
				block(p,Vector3(x,0.50,0),Vector3(0.035,1.0,0.30),"#7f92a8")
			for y in [0.05,0.36,0.67,0.98]:
				block(p,Vector3(0,y,0),Vector3(0.52,0.04,0.30),"#e4eaf1")
			for j in range(4):
				block(p,Vector3(-0.17+j*0.095,0.48,0),Vector3(0.065,0.20,0.20),["#6086b5","#a1b4cd","#d4a670","#74899e"][j])
			block(p,Vector3(0,0.18,0),Vector3(0.39,0.20,0.25),"#aab9c9")
		"lamp":
			width=0.36
			height=1.0
			limb(p,Vector3(0,0.02,0),Vector3(0,0.05,0),0.18,0.18,"#607589")
			limb(p,Vector3(0,0.05,0),Vector3(0,0.80,0),0.025,0.025,"#65788a")
			limb(p,Vector3(0,0.78,0),Vector3(0,1.0,0),0.18,0.115,"#e5e8ea")
		"plant":
			width=0.72
			height=1.0
			limb(p,Vector3(0,0.02,0),Vector3(0,0.35,0),0.18,0.25,"#c4d1df")
			limb(p,Vector3(0,0.35,0),Vector3(0,0.38,0),0.22,0.22,"#5d5348")
			for j in range(6):
				var a:float=TAU*j/6.0
				var tip:=Vector3(cos(a)*0.24,0.67+float(j%2)*0.16,sin(a)*0.24)
				limb(p,Vector3(0,0.35,0),tip,0.016,0.010,"#527b57")
				var leaf:=oval(p,tip,Vector3(0.23,0.38,0.10),["#557c59","#73956b","#8da77a"][j%3])
				leaf.rotation.y=-a
				leaf.rotation.z=0.40
	var factor:float=target/(height if by_height else width)
	p.scale=Vector3.ONE*factor
	return root

func blossom_tree(parent:Node3D,at:Vector3)->void:
	var root:=Node3D.new()
	parent.add_child(root)
	root.position=at
	limb(root,Vector3.ZERO,Vector3(0,1.22,0),0.12,0.055,"#9b6b4b")
	for k in range(8):
		var a:float=TAU*k/8.0
		var tip:=Vector3(cos(a)*0.45,1.28+float(k%2)*0.18,sin(a)*0.45)
		limb(root,Vector3(0,0.65,0),tip,0.05,0.02,"#9b6b4b")
		oval(root,tip,Vector3(0.87,0.73,0.85),["#ff96b7","#ffc5d8","#f485ae"][k%3])
	oval(root,Vector3(0,1.69,0),Vector3(1.0,0.78,0.93),"#ffb5cd")
