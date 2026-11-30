extends RefCounted
# Shared production mesh library: the shop and playable campus use the same models.
# Each of the twenty variants has a different enclosure, face, ports or cooling layout.
const FAMILY=[0,1,2,3,4,5,1,2,2,1,0,1,4,4,3,3,5,5,5,0]
const ACCENTS=["#68b9ff","#5b9eff","#7ba9ec","#91d8ff","#ffb65c","#87b9ff","#8fb5ff","#a0c2ff","#77aaff","#92b8ff","#b586fb","#7f9cf5","#edac52","#f4cf79","#5bcfff","#8bd7e8","#ff806b","#9cb6dc","#87a7db","#bf83ff"]
var materials:Dictionary={}
var meshes:Dictionary={}
func material(hex:String,metal:float=0.0,emission:float=0.0)->StandardMaterial3D:
	var key:String=hex+":"+str(metal)+":"+str(emission)
	if not materials.has(key):
		var m:=StandardMaterial3D.new()
		m.albedo_color=Color(hex)
		m.metallic=metal
		m.roughness=0.38 if metal>0.0 else 0.74
		if emission>0:
			m.emission_enabled=true
			m.emission=Color(hex)
			m.emission_energy_multiplier=emission
		materials[key]=m
	return materials[key]

func part(p:Node3D,at:Vector3,dim:Vector3,hex:String,metal:float=0.0,glow:float=0.0)->MeshInstance3D:
	var key:String=str(dim)
	if not meshes.has(key):
		var mesh:=BoxMesh.new()
		mesh.size=dim
		meshes[key]=mesh
	var n:=MeshInstance3D.new()
	n.mesh=meshes[key]
	n.material_override=material(hex,metal,glow)
	p.add_child(n)
	n.position=at
	return n

func disc(p:Node3D,at:Vector3,r:float,h:float,hex:String,metal:float=0.0)->MeshInstance3D:
	var key:String="disc"+str(r)+":"+str(h)
	if not meshes.has(key):
		var mesh:=CylinderMesh.new()
		mesh.top_radius=r
		mesh.bottom_radius=r
		mesh.height=h
		mesh.radial_segments=24
		meshes[key]=mesh
	var n:=MeshInstance3D.new()
	n.mesh=meshes[key]
	n.material_override=material(hex,metal)
	p.add_child(n)
	n.position=at
	return n

func fan(p:Node3D,at:Vector3,r:float)->void:
	disc(p,at,r,0.035,"#758b94",0.45)
	disc(p,at+Vector3(0,0.022,0),r*0.86,0.02,"#1b2e38")
	for k in range(7):
		var a:float=TAU*k/7.0
		var blade:=part(p,at+Vector3(cos(a)*r*0.47,0.043,sin(a)*r*0.47),Vector3(r*0.68,0.02,r*0.19),"#a2b5bd",0.3)
		blade.rotation.y=-a+0.35
	disc(p,at+Vector3(0,0.05,0),r*0.24,0.03,"#536875",0.4)
	for k in range(5):
		part(p,at+Vector3(0,0.073,(k-2)*r*0.32),Vector3(r*1.58,0.009,0.012),"#657e89",0.4)

func build(parent:Node3D,kind:int,level:int=1)->Node3D:
	var p:=Node3D.new()
	parent.add_child(p)
	var family:int=FAMILY[kind]
	var tint:String=ACCENTS[kind]
	part(p,Vector3(0,0.035,0),Vector3(0.86,0.07,0.86),"#4c6774",0.2)
	for sign in [-1,1]:
		part(p,Vector3(sign*0.39,0.079,0),Vector3(0.024,0.014,0.78),tint,0.0,0.55)
	if family in [0,1,2,5]:
		var h:float=1.63 if family!=2 else 1.38
		var top:float=h+0.11
		part(p,Vector3(0,0.11+h/2,0),Vector3(0.66,h,0.65),"#243644",0.28)
		part(p,Vector3(0,top,0),Vector3(0.73,0.075,0.72),"#9aaeb7",0.55)
		part(p,Vector3(0,top+0.043,0),Vector3(0.56,0.015,0.53),"#172b39")
		for i in range(7):
			part(p,Vector3(-0.24+0.08*i,top+0.055,0),Vector3(0.032,0.009,0.48),"#627c89",0.4)
		for sign in [-1,1]:
			part(p,Vector3(sign*0.312,0.12+h/2,0.337),Vector3(0.055,h,0.048),"#8199a6",0.48)
			part(p,Vector3(sign*0.339,0.12+h/2,0),Vector3(0.025,h*0.91,0.56),"#304654",0.30)
			for v in range(9):
				part(p,Vector3(sign*0.356,0.24+v*h*0.095,0),Vector3(0.013,0.025,0.42),"#152936")
		var slots:int=8 if family==0 else (6 if family==1 else 5)
		var pitch:float=(h-0.20)/float(slots)
		for i in range(slots):
			var y:float=0.23+pitch*(i+0.5)
			part(p,Vector3(0,y,0.352),Vector3(0.55,pitch*0.85,0.045),"#101e2a")
			part(p,Vector3(0,y+pitch*0.30,0.378),Vector3(0.47,0.014,0.016),"#607988",0.38)
			if kind in [10,19]:
				for j in range(2):
					var wheel:=disc(p,Vector3(-0.12+j*0.24,y,0.389),pitch*0.31,0.026,tint,0.25)
					wheel.rotation.x=PI/2
			elif family==1:
				for j in range(4):
					part(p,Vector3(-0.18+j*0.12,y,0.382),Vector3(0.082,pitch*0.56,0.025),"#48606f",0.22)
					part(p,Vector3(-0.18+j*0.12,y+0.025,0.40),Vector3(0.052,0.016,0.012),tint,0.0,0.8)
			elif family==2:
				for j in range(8):
					part(p,Vector3(-0.22+j*0.059,y,0.384),Vector3(0.041,0.052,0.026),"#708590",0.2)
					part(p,Vector3(-0.22+j*0.059,y+0.012,0.40),Vector3(0.023,0.012,0.012),tint,0.0,0.7)
			else:
				part(p,Vector3(-0.06,y,0.382),Vector3(0.34,0.033,0.018),tint,0.0,0.75)
				for j in range(3):
					part(p,Vector3(0.15+j*0.036,y,0.39),Vector3(0.017,0.022,0.013),"#b1d9ff",0.0,0.5)
		part(p,Vector3(0,0.20,0.38),Vector3(0.49,0.065,0.03),"#516975",0.25)
		part(p,Vector3(0.21,0.20,0.40),Vector3(0.05,0.035,0.01),tint,0.0,0.7)
		part(p,Vector3(0,0.10,0.42),Vector3(0.72,0.025,0.15),"#526d78",0.25)
		for i in range(level-1):
			part(p,Vector3(-0.22+i*0.13,top+0.08,-0.29),Vector3(0.085,0.045,0.08),"#ffd078",0.2,0.3)
	else:
		var h:float=0.76 if kind!=12 else 0.91
		part(p,Vector3(0,0.10+h/2,0),Vector3(0.75,h,0.74),"#d1d9e0",0.28)
		part(p,Vector3(0,h+0.105,0),Vector3(0.80,0.07,0.79),"#e9edf2",0.38)
		for sign in [-1,1]:
			part(p,Vector3(sign*0.37,0.12+h/2,0),Vector3(0.025,h*0.86,0.55),"#5a7481",0.35)
			for v in range(8):
				part(p,Vector3(sign*0.389,0.22+v*h*0.075,0),Vector3(0.014,0.023,0.47),"#2b434f")
		part(p,Vector3(0,0.16+h/2,0.381),Vector3(0.61,h*0.65,0.027),"#6c8790",0.3)
		part(p,Vector3(0.11,0.17+h/2,0.402),Vector3(0.29,0.22,0.025),"#203b46")
		part(p,Vector3(0.11,0.17+h/2,0.42),Vector3(0.20,0.09,0.01),tint,0.0,0.65)
		if family==3:
			if kind==14:
				for z in [-0.18,0.18]:
					fan(p,Vector3(0,h+0.155,z),0.17)
			else:
				fan(p,Vector3(0,h+0.155,0),0.28)
			for j in range(2):
				var pipe:=disc(p,Vector3(-0.23,0.18+j*0.17,0.44),0.052,0.25,tint,0.25)
				pipe.rotation.x=PI/2
		else:
			for i in range(5):
				part(p,Vector3(0,h+0.151,-0.22+i*0.11),Vector3(0.61,0.013,0.045),"#344e5a")
			for i in range(4):
				part(p,Vector3(-0.22,0.20+i*0.14,0.412),Vector3(0.09,0.038,0.018),tint,0.0,0.5)
		for i in range(level-1):
			part(p,Vector3(-0.22+i*0.13,h+0.16,-0.32),Vector3(0.085,0.045,0.07),"#ffd078",0.2,0.3)
	# Rear service panels, cable ports and side cooling intake distinguish real racks from solid blocks.
	if family in [0,1,2,5]:
		var tall:float=1.63 if family!=2 else 1.38
		part(p,Vector3(0,tall*0.50+0.11,-0.339),Vector3(0.56,tall*0.88,0.035),"#142733")
		for i in range(6):
			var y:float=0.25+i*(tall-0.30)/6.0
			part(p,Vector3(0,y,-0.365),Vector3(0.47,0.065,0.022),"#4b6371",0.30)
			for j in range(4):
				part(p,Vector3(-0.16+j*0.10,y,-0.383),Vector3(0.055,0.030,0.012),tint,0.0,0.35)
		for side in [-1,1]:
			part(p,Vector3(side*0.371,tall*0.72,0.12),Vector3(0.014,0.32,0.28),"#425d6a",0.35)
			for i in range(4):
				part(p,Vector3(side*0.382,tall*0.72-0.10+i*0.065,0.12),Vector3(0.008,0.021,0.22),"#152733")
	else:
		for i in range(3):
			part(p,Vector3(-0.22+i*0.22,0.36,-0.386),Vector3(0.16,0.38,0.028),"#435e69",0.25)
			for j in range(4):
				part(p,Vector3(-0.22+i*0.22,0.23+j*0.08,-0.405),Vector3(0.12,0.018,0.014),"#263e49")
	return p

func preview(kind:int,height:int)->TextureRect:
	var result:=TextureRect.new()
	result.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	result.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	result.custom_minimum_size.y=height
	var view:=SubViewport.new()
	view.size=Vector2i(420,300)
	view.own_world_3d=true
	view.transparent_bg=true
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	result.add_child(view)
	var root:=Node3D.new()
	view.add_child(root)
	var env:=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("#d6efff")
	env.environment.ambient_light_energy=0.44
	root.add_child(env)
	var lamp:=DirectionalLight3D.new()
	lamp.rotation_degrees=Vector3(-45,-45,0)
	lamp.light_color=Color("#fff1ce")
	lamp.light_energy=0.84
	root.add_child(lamp)
	var fill:=DirectionalLight3D.new()
	fill.rotation_degrees=Vector3(-25,135,0)
	fill.light_color=Color("#9fe7f7")
	fill.light_energy=0.24
	root.add_child(fill)
	build(root,kind,1)
	var cam:=Camera3D.new()
	root.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=2.35 if FAMILY[kind] in [0,1,2,5] else 1.8
	cam.transform=Transform3D(Basis.IDENTITY,Vector3(3.6,2.8,4.2)).looking_at(Vector3(0,0.85 if FAMILY[kind] in [0,1,2,5] else 0.48,0))
	cam.current=true
	result.texture=view.get_texture()
	return result
