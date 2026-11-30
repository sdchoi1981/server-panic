extends RefCounted
# Shared production mesh library: the shop and playable campus use the same models.
# Each of the twenty variants has a different enclosure, face, ports or cooling layout.
const FAMILY=[0,1,2,3,4,5,1,2,2,1,0,1,4,4,3,3,5,5,5,0]
const ACCENTS=["#68b9ff","#5b9eff","#7ba9ec","#91d8ff","#ffb65c","#87b9ff","#8fb5ff","#a0c2ff","#77aaff","#92b8ff","#b586fb","#7f9cf5","#edac52","#f4cf79","#5bcfff","#8bd7e8","#ff806b","#9cb6dc","#87a7db","#bf83ff"]
var materials:Dictionary={}
var meshes:Dictionary={}
var baked_models:Dictionary={}
var baked_hits:int=0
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

# RC68: independent equipment silhouettes, faceplates, utility assemblies and service detailing.
const DARK="#202b3a"
const FRAME="#526174"
const STEEL="#a6b4c3"
const WHITE="#e0e7ef"
const INK="#111a27"

func face(p:Node3D,x:float,y:float,w:float,h:float,hex:String,z:float=0.352)->void:
	part(p,Vector3(x,y,z),Vector3(w,h,0.025),hex,0.25)

func led(p:Node3D,x:float,y:float,tint:String,z:float=0.38)->void:
	part(p,Vector3(x,y,z),Vector3(0.026,0.017,0.012),tint,0.0,0.85)

func grille(p:Node3D,y:float,w:float,h:float,z:float=0.36)->void:
	face(p,0,y,w,h,INK,z)
	for j in range(5):
		face(p,0,y+(j-2)*h/6.0,w*0.9,0.012,FRAME,z+0.017)

func front_fan(p:Node3D,x:float,y:float,r:float,tint:String)->void:
	var rim:=disc(p,Vector3(x,y,0.38),r,0.035,STEEL,0.45)
	rim.rotation.x=PI/2
	var core:=disc(p,Vector3(x,y,0.405),r*0.81,0.018,INK)
	core.rotation.x=PI/2
	for j in range(4):
		var blade:=part(p,Vector3(x,y,0.422),Vector3(r*1.45,0.012,0.012),FRAME,0.3)
		blade.rotation.z=j*PI/4.0
	var hub:=disc(p,Vector3(x,y,0.434),r*0.23,0.016,tint,0.2)
	hub.rotation.x=PI/2

func rack_shell(p:Node3D,h:float,tint:String)->void:
	part(p,Vector3(0,0.036,0),Vector3(0.76,0.072,0.76),INK,0.25)
	part(p,Vector3(0,h/2.0+0.08,0),Vector3(0.64,h,0.64),DARK,0.28)
	part(p,Vector3(0,h+0.08,0),Vector3(0.70,0.06,0.70),FRAME,0.45)
	part(p,Vector3(0,h+0.12,0),Vector3(0.54,0.025,0.52),INK)
	for side in [-1,1]:
		part(p,Vector3(side*0.328,h/2.0+0.08,0.34),Vector3(0.05,h,0.05),STEEL,0.45)
		part(p,Vector3(side*0.328,h/2.0+0.08,-0.34),Vector3(0.05,h,0.05),FRAME,0.45)
		part(p,Vector3(side*0.332,h*0.56,0),Vector3(0.018,h*0.70,0.52),FRAME,0.25)
		for j in range(6):
			part(p,Vector3(side*0.345,h*0.35+j*h*0.067,0),Vector3(0.012,0.018,0.43),INK)
		for z in [-0.27,0.27]:
			part(p,Vector3(side*0.27,0.025,z),Vector3(0.09,0.05,0.09),DARK)
	face(p,0,h+0.032,0.55,0.055,FRAME)
	led(p,0.22,h+0.032,tint)
	part(p,Vector3(0,h*0.55,-0.334),Vector3(0.52,h*0.76,0.022),INK)
	for j in range(4):
		part(p,Vector3(0,h*0.26+j*h*0.14,-0.35),Vector3(0.40,0.045,0.018),FRAME)
		part(p,Vector3(0.13,h*0.26+j*h*0.14,-0.366),Vector3(0.05,0.025,0.012),tint,0.0,0.45)

func server_row(p:Node3D,y:float,h:float,tint:String,drives:int)->void:
	face(p,0,y,0.55,h,INK)
	for j in range(drives):
		var x:float=-0.23+(float(j)+0.5)*0.46/float(drives)
		face(p,x,y,0.42/float(drives),h*0.64,FRAME,0.375)
		led(p,x,y-h*0.17,tint,0.397)
	face(p,-0.264,y,0.018,h*0.7,STEEL)
	face(p,0.264,y,0.018,h*0.7,STEEL)

func ports(p:Node3D,y:float,count:int,tint:String)->void:
	face(p,0,y,0.55,0.12,FRAME)
	for j in range(count):
		var x:float=-0.24+(float(j)+0.5)*0.48/float(count)
		face(p,x,y,0.39/float(count),0.045,INK,0.376)
		led(p,x,y+0.038,tint,0.392)

func display_panel(p:Node3D,y:float,tint:String)->void:
	face(p,0,y,0.47,0.22,INK)
	face(p,0,y,0.41,0.16,"#304b66",0.375)
	for j in range(5):
		var h:float=0.025+float((j*7)%4)*0.021
		part(p,Vector3(-0.15+j*0.075,y-0.045+h/2.0,0.397),Vector3(0.042,h,0.012),tint,0.0,0.45)

func pipe(p:Node3D,a:Vector3,b:Vector3,r:float,tint:String)->void:
	var d:=disc(p,(a+b)*0.5,r,a.distance_to(b),tint,0.35)
	d.quaternion=Quaternion(Vector3.UP,(b-a).normalized())

func cabinet(p:Node3D,h:float,tint:String)->void:
	part(p,Vector3(0,0.035,0),Vector3(0.84,0.07,0.80),DARK)
	part(p,Vector3(0,h/2.0+0.07,0),Vector3(0.75,h,0.68),WHITE,0.25)
	part(p,Vector3(0,h+0.08,0),Vector3(0.78,0.06,0.72),STEEL,0.38)
	for side in [-1,1]:
		part(p,Vector3(side*0.37,h*0.53,0.345),Vector3(0.028,h*0.83,0.028),FRAME)
		part(p,Vector3(side*0.385,h*0.62,0),Vector3(0.012,h*0.46,0.45),FRAME)
		for j in range(4):
			part(p,Vector3(side*0.397,h*0.47+j*h*0.09,0),Vector3(0.01,0.025,0.38),INK)
	face(p,0,h*0.88,0.57,0.065,FRAME)
	led(p,0.22,h*0.88,tint)

func build(parent:Node3D,kind:int,level:int=1)->Node3D:
	var path:String="res://assets/baked/equipment_%02d.glb" % kind
	if ResourceLoader.exists(path):
		if not baked_models.has(kind):
			baked_models[kind]=load(path)
		var scene:PackedScene=baked_models[kind] as PackedScene
		if scene!=null:
			var holder:=Node3D.new()
			parent.add_child(holder)
			holder.add_child(scene.instantiate())
			baked_hits+=1
			for j in range(clampi(level-1,0,4)):
				part(holder,Vector3(-0.21+j*0.14,0.15,-0.34),Vector3(0.075,0.035,0.065),"#f1bb54",0.1,0.45)
			return holder
	return build_legacy(parent,kind,level)

func build_legacy(parent:Node3D,kind:int,level:int=1)->Node3D:
	var p:=Node3D.new()
	parent.add_child(p)
	var tint:String=ACCENTS[kind]
	var h:float=1.62
	if FAMILY[kind] in [0,1,2,5]:
		var heights:Array[float]=[1.62,1.70,1.20,0.0,0.0,1.34,1.08,1.46,1.14,1.68,1.78,1.52,0.0,0.0,0.0,0.0,1.42,1.12,1.30,1.74]
		h=heights[kind]
		rack_shell(p,h,tint)
		match kind:
			0:
				for j in range(7):
					server_row(p,0.25+j*0.18,0.14,tint,2)
			1:
				for j in range(5):
					server_row(p,0.30+j*0.25,0.20,tint,4)
			2:
				for j in range(5):
					ports(p,0.23+j*0.17,8,tint)
			5:
				grille(p,0.40,0.50,0.39)
				ports(p,0.78,6,tint)
				display_panel(p,1.05,tint)
			6:
				for j in range(4):
					server_row(p,0.22+j*0.18,0.14,tint,3)
			7:
				for j in range(5):
					ports(p,0.23+j*0.20,6,tint)
				face(p,0,1.32,0.42,0.07,tint)
			8:
				display_panel(p,0.88,tint)
				for j in range(3):
					ports(p,0.24+j*0.18,4,tint)
			9:
				for j in range(4):
					server_row(p,0.31+j*0.32,0.25,tint,2)
				face(p,0,1.53,0.47,0.08,STEEL)
			10:
				for j in range(4):
					front_fan(p,-0.14,0.37+j*0.33,0.105,tint)
					front_fan(p,0.14,0.37+j*0.33,0.105,tint)
			11:
				for j in range(6):
					server_row(p,0.23+j*0.19,0.15,tint,5)
			16:
				for j in range(3):
					ports(p,0.27+j*0.19,8,tint)
				display_panel(p,1.13,tint)
			17:
				grille(p,0.37,0.50,0.36)
				display_panel(p,0.82,tint)
			18:
				grille(p,0.36,0.50,0.35)
				display_panel(p,0.87,tint)
				face(p,0,1.13,0.30,0.04,tint)
			19:
				for j in range(3):
					front_fan(p,0,0.35+j*0.40,0.17,tint)
					led(p,0.24,0.35+j*0.40,tint)
				face(p,0,1.54,0.46,0.075,tint)
	else:
		match kind:
			3:
				h=0.86
				cabinet(p,h,tint)
				fan(p,Vector3(0,h+0.13,0),0.27)
				grille(p,0.40,0.58,0.46)
			4:
				h=1.03
				cabinet(p,h,tint)
				for j in range(4):
					server_row(p,0.22+j*0.16,0.12,tint,2)
				face(p,0,0.85,0.35,0.08,tint)
			12:
				h=0.80
				part(p,Vector3(0,0.08,0),Vector3(0.88,0.16,0.84),DARK)
				part(p,Vector3(0,0.43,0),Vector3(0.80,0.54,0.74),"#d1a34b",0.25)
				grille(p,0.43,0.63,0.33,0.385)
				pipe(p,Vector3(-0.24,0.66,-0.18),Vector3(-0.24,0.88,-0.18),0.065,STEEL)
				pipe(p,Vector3(-0.24,0.88,-0.18),Vector3(0.12,0.88,-0.18),0.055,STEEL)
				part(p,Vector3(0.24,0.72,0.18),Vector3(0.20,0.12,0.25),DARK)
			13:
				h=1.44
				cabinet(p,h,tint)
				for j in range(6):
					face(p,0,0.25+j*0.15,0.49,0.11,DARK)
					face(p,-0.12,0.25+j*0.15,0.10,0.05,tint,0.38)
					led(p,0.18,0.25+j*0.15,tint)
			14:
				h=0.72
				cabinet(p,h,tint)
				for side in [-1,1]:
					fan(p,Vector3(0,h+0.13,side*0.17),0.145)
					pipe(p,Vector3(side*0.20,0.19,0.39),Vector3(side*0.20,0.57,0.39),0.044,tint if side<0 else "#d48b5c")
					pipe(p,Vector3(side*0.20,0.57,0.39),Vector3(side*0.09,0.57,0.39),0.044,tint if side<0 else "#d48b5c")
			15:
				h=1.30
				cabinet(p,h,tint)
				front_fan(p,0,0.47,0.24,tint)
				front_fan(p,0,1.00,0.20,tint)
	for j in range(clampi(level-1,0,4)):
		part(p,Vector3(-0.21+j*0.14,h+0.16,-0.25),Vector3(0.075,0.035,0.065),"#f1bb54",0.1,0.45)
	return p

func preview(kind:int,height:int)->TextureRect:
	var result:=TextureRect.new()
	result.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	result.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	result.custom_minimum_size.y=height
	var path:String="res://assets/baked/equipment_%02d.png" % kind
	if ResourceLoader.exists(path):
		result.texture=load(path)
		return result
	var view:=SubViewport.new()
	view.size=Vector2i(384,384)
	view.msaa_3d=Viewport.MSAA_4X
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
	env.environment.ambient_light_energy=0.64
	root.add_child(env)
	var lamp:=DirectionalLight3D.new()
	lamp.rotation_degrees=Vector3(-45,-45,0)
	lamp.light_color=Color("#fff5e8")
	lamp.light_energy=0.84
	root.add_child(lamp)
	var fill:=DirectionalLight3D.new()
	fill.rotation_degrees=Vector3(-25,135,0)
	fill.light_color=Color("#9fe7f7")
	fill.light_energy=0.42
	root.add_child(fill)
	build(root,kind,1)
	var cam:=Camera3D.new()
	root.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	var heights:Array[float]=[1.62,1.70,1.20,0.86,1.03,1.34,1.08,1.46,1.14,1.68,1.78,1.52,0.80,1.44,0.72,1.30,1.42,1.12,1.30,1.74]
	var h:float=heights[kind]
	cam.size=maxf(1.45,h*1.16+0.25)
	cam.transform=Transform3D(Basis.IDENTITY,Vector3(2.5,2.0,4.2)).looking_at(Vector3(0,h*0.5+0.08,0))
	cam.current=true
	result.texture=view.get_texture()
	return result
