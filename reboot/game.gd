extends Node3D
const Business=preload("res://business.gd")
const PremiumEquipment=preload("res://premium_equipment.gd")
var equipment_art=PremiumEquipment.new()
const CampusArt=preload("res://campus_art.gd")
var campus_art=CampusArt.new()
var model=Business.new()
var site:Node3D
var props:Node3D
var workers:Node3D
var camera:Camera3D
var ui:Control
var overlay:Control
var top:Label
var stat_values:Array[Label]=[]
var task_labels:Array[Label]=[]
var utility_meters:Array[ProgressBar]=[]
var utility_values:Array[Label]=[]
var focus_mode:bool=false
var focus_button:Button
var right_panel:PanelContainer
var dimmer:ColorRect
var goals:Label
var order:Label
var action_button:Button
var modal:PanelContainer
var title_screen:Control
var game_hud:Control
var selected:int=-1
var inspected:Vector2i=Vector2i(-1,-1)
var cursor:MeshInstance3D
var running:bool=false
var timer:float=0
var speed:float=1
var phase:float=0
var staff_nodes:Array[Node3D]=[]
var staff_rigs:Array[Dictionary]=[]
var imported_staff_count:int=0
var pilot_skin_count:int=0
var imported_campus:bool=false
var staff_motion_samples:int=0
var staff_celebrate_until:float=0.0
var staff_capture_pose:bool=false
var contact_material:StandardMaterial3D
var photo_mode:bool=false
var materials:Dictionary={}
var model_cache:Dictionary={}
var asset_count:int=0
var campus_lamps:Array[OmniLight3D]=[]
var palette_cache:Dictionary={}
var metric_bubbles:Array[Label]=[]
var metric_panels:Array[PanelContainer]=[]
var campus_env:Environment
var dusk_mode:bool=false
var infrastructure_mode:bool=false
var infrastructure_layer:Node3D
var infrastructure_legend:PanelContainer
var city_windows:StandardMaterial3D
var lighting_button:Button
var fill_sun:DirectionalLight3D
var roof_sections:Array[Node3D]=[]
var roof_button:Button
var exterior_mode:bool=false
var journey_title:Label
var journey_progress:ProgressBar
var journey_caption:Label
var order_art:TextureRect
var order_name:Label
var order_revenue:Label
var order_progress:ProgressBar
var placement_panel:PanelContainer
var placement_label:Label
var placement_ghost:Node3D
var run_button:Button
var speed_button:Button
var button_skins:Dictionary={}
var friendly_font:FontVariation
var sun:DirectionalLight3D
var shop_group:int=0
var shop_choice:int=0
var continue_button:Button
var notice:Label
var notice_until:float=0
var sound:AudioStreamPlayer
var audio_cues:Dictionary={}
var audio_enabled:bool=true
const SAVE_PATH="user://reboot_company.json"
const TEAL=Color("#fff9ec")
const MINT=Color("#2465b3")
const GOLD=Color("#215caa")
const CREAM=Color("#17305c")
func _ready()->void:
	print("Initializing world")
	setup_world()
	print("Initializing HUD")
	setup_ui()
	setup_sound()
	print("Initializing title scene")
	show_title()
	print("Title scene ready")
	if OS.get_cmdline_user_args().has("--diorama-forward-review"):
		capture_forward_review.call_deferred()
	elif OS.get_cmdline_user_args().has("--capture-reboot"):
		capture_reboot.call_deferred()

func mat(hex:String)->StandardMaterial3D:
	if not materials.has(hex):
		var m:=StandardMaterial3D.new()
		var painted:Dictionary={"#73aa45":"#82af51","#626a81":"#626d88","#68737a":"#71746c","#b8c0bf":"#c8c5b9","#a8afb2":"#aaa9a0","#d2e3f3":"#ccd6d0","#e6ebf0":"#e1ddd0","#dce2e9":"#d3d1c5","#f2d5a8":"#f2d3a7","#f4b55b":"#e8b55d","#bac3cc":"#b9bcb2","#e7d9bf":"#dfd4bf"}
		var paint:Color=Color(painted.get(hex,hex))
		m.albedo_color=paint
		m.roughness=0.81
		if hex in ["#73aa45","#d9dfe5","#cbd3dc","#c4d7e7","#626a81","#68737a","#e7d9bf"] :
			var noise:=FastNoiseLite.new()
			noise.seed=87
			noise.frequency=0.46 if hex=="#73aa45" else 0.26
			var tex:=NoiseTexture2D.new()
			tex.width=128
			tex.height=128
			tex.seamless=true
			tex.noise=noise
			var ramp:=Gradient.new()
			ramp.colors=PackedColorArray([paint.darkened(0.025),paint.lightened(0.025)])
			m.uv1_scale=Vector3(2,2,2) if hex=="#73aa45" else Vector3.ONE
			tex.color_ramp=ramp
			m.albedo_color=Color.WHITE
			m.albedo_texture=tex
		if hex in ["#91b1ce","#d0dbe5"]:
			m.roughness=0.18
			m.metallic=0.18
			m.rim_enabled=true
			m.rim=0.3
		elif hex in ["#283d49","#84959a","#768b96","#344a55"]:
			m.metallic=0.30
			m.roughness=0.40
		if hex in ["#32c8bb","#709de9","#95f6bf","#6bafff","#75c8ff","#f5d797","#f9c46e"]:
			m.emission_enabled=true
			m.emission=Color(hex)
			m.emission_energy_multiplier=0.65
		materials[hex]=m
	return materials[hex]

func contact_shadow(parent:Node3D,at:Vector3,extent:Vector2)->void:
	if contact_material==null:
		var img:=Image.create(64,64,false,Image.FORMAT_RGBA8)
		for y in range(64):
			for x in range(64):
				var radius:float=Vector2((x-31.5)/31.5,(y-31.5)/31.5).length()
				img.set_pixel(x,y,Color(0.12,0.10,0.07,pow(clampf(1.0-radius,0.0,1.0),1.6)*0.45))
		contact_material=StandardMaterial3D.new()
		contact_material.albedo_texture=ImageTexture.create_from_image(img)
		contact_material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		contact_material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		contact_material.cull_mode=BaseMaterial3D.CULL_DISABLED
	var patch:=MeshInstance3D.new()
	var plane:=PlaneMesh.new()
	plane.size=extent
	patch.mesh=plane
	patch.material_override=contact_material
	patch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(patch)
	patch.position=at

func box3(parent:Node3D,pos:Vector3,dimensions:Vector3,color:String)->MeshInstance3D:
	var node:=MeshInstance3D.new()
	var mesh:=BoxMesh.new()
	mesh.size=dimensions
	node.mesh=mesh
	node.material_override=mat(color)
	parent.add_child(node)
	node.position=pos
	return node

func sphere3(parent:Node3D,pos:Vector3,r:float,color:String)->MeshInstance3D:
	var node:=MeshInstance3D.new()
	var mesh:=SphereMesh.new()
	mesh.radius=r
	mesh.height=r*2.0
	mesh.radial_segments=20
	mesh.rings=12
	node.mesh=mesh
	node.material_override=mat(color)
	parent.add_child(node)
	node.position=pos
	return node

func setup_world()->void:
	var environment:=WorldEnvironment.new()
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("#849ca4")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("#eee5d7")
	env.ambient_light_energy=0.48
	env.tonemap_mode=Environment.TONE_MAPPER_LINEAR
	if OS.get_cmdline_user_args().has("--diorama-forward-review"):
		env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
		env.ssao_enabled=true
		env.ssao_radius=0.85
		env.ssao_intensity=1.25
		env.ssil_enabled=false
		env.ssil_radius=2.0
		env.ssil_intensity=0.5
	campus_env=env
	environment.environment=env
	add_child(environment)
	sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-36,-52,0)
	sun.light_color=Color("#ffe2be")
	sun.light_energy=0.83
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_blend_splits=false
	sun.shadow_bias=0.045
	sun.shadow_normal_bias=0.40
	sun.shadow_blur=1.6
	sun.light_angular_distance=0.0
	sun.directional_shadow_max_distance=28.0
	sun.shadow_enabled=true
	add_child(sun)
	fill_sun=DirectionalLight3D.new()
	fill_sun.rotation_degrees=Vector3(-30,135,0)
	fill_sun.light_color=Color("#92c8ec")
	fill_sun.light_energy=0.18
	add_child(fill_sun)
	camera=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	add_child(camera)
	camera.current=true
	site=Node3D.new()
	add_child(site)
	props=Node3D.new()
	add_child(props)
	workers=Node3D.new()
	add_child(workers)
	cursor=box3(self,Vector3.ZERO,Vector3(0.94,0.035,0.94),"#8ae8b3")
	cursor.hide()
	rebuild_site()

func clear_node(node:Node3D)->void:
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()

func tree_at(parent:Node3D,x:float,z:float)->void:
	if ResourceLoader.exists("res://assets/baked/prop_canopy.glb"):
		place_asset(parent,"canopy",Vector3(x,0,z),1.75+0.45*absf(sin(x*1.3+z)),true,x+z)
	else:
		campus_art.tree(parent,Vector3(x,0,z),roundi(x*131+z*73))

func plant(parent:Node3D,x:float,z:float)->void:
	place_asset(parent,"plant",Vector3(x,0.10,z),0.46,true,x+z)

func rebuild_site()->void:
	clear_node(site)
	asset_count=0
	campus_lamps.clear()
	roof_sections.clear()
	var n:float=float(model.size)
	var length:float=n+5.0
	box3(site,Vector3(n/2,-0.27,n/2),Vector3(length+50,0.35,length+50),"#73aa45")
	box3(site,Vector3(n/2-0.8,-0.14,n/2+0.6),Vector3(n+8.2,0.20,n+6.0),"#b8c0bf")
	box3(site,Vector3(n/2,-0.03,n/2),Vector3(n+0.32,0.16,n+0.32),"#a8afb2")
	for x in range(model.size):
		for z in range(model.size):
			var tile_color:String="#d2e3f3" if z%3==2 else ("#e6ebf0" if (x+z)%2==0 else "#dce2e9")
			box3(site,Vector3(x+0.5,0.055,z+0.5),Vector3(0.986,0.09,0.986),tile_color)
			if z%3==2:
				for edge in [0.08,0.92]:
					box3(site,Vector3(x+0.5,0.103,z+float(edge)),Vector3(0.98,0.004,0.025),"#729ac4")
	# Imported shell is the primary architecture, legacy remains a local-dev fallback.
	imported_campus=load_campus_shell(n)
	if not imported_campus:
		build_legacy_cutaway(n)
	# Adjacent office and lounge are real geometry; equipment hall remains editable.
	build_campus_interior(n)

func build_legacy_cutaway(n:float)->void:
	for i in range(model.size):
		for side in range(2):
			var p:Vector3=Vector3(i+0.5,0.92,0) if side==0 else Vector3(-2.14,0.92,i+0.5)
			var dims:Vector3=Vector3(1.0,1.84,0.13) if side==0 else Vector3(0.13,1.84,1.0)
			box3(site,p-Vector3(0,0.68,0),Vector3(dims.x,0.48,dims.z),"#e9d9bf")
			box3(site,p+Vector3(0,0.76,0),Vector3(dims.x,0.32,dims.z),"#e9d9bf")
			var pane:Vector3=Vector3(0.91,1.2,0.06) if side==0 else Vector3(0.06,1.2,0.91)
			var glass:=box3(site,p+Vector3(0,0.08,0),pane,"#91b1ce")
			glass.material_override=glass_material()
			glass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			box3(site,p+Vector3(0,0.94,0),Vector3(dims.x,0.15,dims.z),"#e3e9f2")
func build_campus_interior(n:float)->void:
	box3(site,Vector3(-1.1,0.04,n*0.5),Vector3(2.1,0.15,n),"#f2d5a8")
	for i in range(2):
		var z:float=0.85+float(i)*1.45
		place_asset(site,"desk",Vector3(-1.08,0.12,z),1.32,false)
		place_asset(site,"monitor",Vector3(-1.30,0.60,z-0.05),0.53,false)
		place_asset(site,"keyboard",Vector3(-0.93,0.62,z+0.15),0.34,false)
		place_asset(site,"chair",Vector3(-1.08,0.12,z+0.62),0.68,true,PI)
	var lounge:float=n-1.12
	box3(site,Vector3(-1.05,0.14,lounge),Vector3(1.80,0.025,1.85),"#f4b55b")
	place_asset(site,"sofa",Vector3(-1.39,0.15,lounge),1.15,false,PI/2.0)
	place_asset(site,"coffee",Vector3(-0.65,0.15,lounge+0.25),0.62,false)
	place_asset(site,"shelf",Vector3(-1.82,0.12,lounge-0.78),0.92,true)
	place_asset(site,"lamp",Vector3(-1.80,0.12,lounge+0.68),0.98,true)
	plant(site,-0.30,n-0.25)
	plant(site,-1.80,0.20)
	# Glass entrance canopy and loading bay.
	box3(site,Vector3(n*0.5,0.02,n+0.55),Vector3(n+4.1,0.12,1.0),"#e7d9bf")
	if not imported_campus:
		box3(site,Vector3(n*0.43,1.15,n+0.27),Vector3(2.0,0.17,0.65),"#159cdb")
		for x in [n*0.43-0.9,n*0.43+0.9]:
			box3(site,Vector3(x,0.57,n+0.27),Vector3(0.12,1.15,0.12),"#e4e8ed")
	box3(site,Vector3(n*0.5,0.005,n+2.2),Vector3(n+5.4,0.06,1.9),"#626a81")
	for i in range(int(n)+3):
		box3(site,Vector3(i-1.0,0.044,n+2.2),Vector3(0.48,0.012,0.045),"#f6de8b")
	box3(site,Vector3(n+1.0,0.015,n*0.55),Vector3(1.9,0.07,n+1),"#68737a")
	for i in range(3):
		box3(site,Vector3(n+1.0,0.06,n*0.5+float(i)*0.9),Vector3(1.5,0.015,0.035),"#f4f0db")
	# Imported delivery vehicle and city trees replace primitive placeholders.
	place_asset(site,"truck",Vector3(n+0.95,0.05,n+0.03),1.75,false,PI/2.0)
	for i in range(5):
		tree_at(site,-2.7,float(i)*n/4.0)
		tree_at(site,float(i)*n/4.0,-1.3)
	for i in range(model.size):
		if i%2==0:
			plant(site,float(i)+0.3,n+0.9)
	decorate_site(n)
	if model.furniture>0:
		plant(site,-0.45,n-0.55)
		box3(site,Vector3(-1.05,0.47,n-1.7),Vector3(0.62,0.48,0.36),"#be9662")
	if model.furniture>1:
		box3(site,Vector3(-1.75,0.58,n-2.2),Vector3(0.45,0.94,0.45),"#4c777b")
		box3(site,Vector3(-1.75,0.73,n-1.96),Vector3(0.35,0.40,0.03),"#92d8c9")
	if not imported_campus:
		build_architecture(n)
		build_signature_facade(n)
		build_campus_envelope(n)
	else:
		build_new_campus_services(n)
	build_premium_campus(n)
	build_room_details(n)
	build_operations_suite(n)
	build_city_district(n)
	build_casual_landmarks(n)
	build_production_landscape(n)
	for i in range(model.size+2):
		var x:float=float(i)-0.7
		if absf(x-n*0.43)>1.45:
			for j in range(3):
				campus_art.oval(site,Vector3(x+j*0.23-0.23,0.20,n+1.02),Vector3(0.19,0.20,0.18),"#79b52b")
	for x in [-3.1,n+2.3]:
		box3(site,Vector3(x,0.015,n+5.8),Vector3(2.1,0.14,1.45),"#d8c9ae")
		place_asset(site,"blossom",Vector3(x,0.09,n+5.8),2.15,true)
		place_asset(site,"planter",Vector3(x+0.65,0.09,n+5.2),0.95,false)
	for i in range(4):
		var x:float=-0.4+float(i)*(n+0.8)/3.0
		place_asset(site,"planter",Vector3(x,0.035,n+5.65),1.2,false)
	for z in [1.1,3.5,6.0]:
		tree_at(site,n+3.8,float(z))
		place_asset(site,"planter",Vector3(n+3.2,0.05,float(z)+0.65),1.05,false)
	apply_lighting(dusk_mode)
	camera.size=n*1.15+4.1
	camera.position=Vector3(n*0.5+15,15.2,n*0.5+18)
	camera.look_at(Vector3(n*0.5+1.3,0,n*0.5-0.3))
	rebuild_devices()

func rebuild_devices()->void:
	clear_node(props)
	for cell in model.devices:
		var item:Dictionary=model.devices[cell]
		var rack:Node3D=equipment_art.build(props,int(item.kind),int(item.level))
		rack.position=Vector3(cell.x+0.5,0.10,cell.y+0.5)
		if cell.y%3==0 and int(item.kind) not in [3,4,12,13,14,15]:
			rack.rotation.y=PI
		contact_shadow(rack,Vector3(0,0.009,0),Vector2(1.04,1.04))
	rebuild_workers()
	refresh_infrastructure_layer()

func fix_glazing_shadows(node:Node)->void:
	if node is MeshInstance3D:
		var mi:=node as MeshInstance3D
		if mi.mesh!=null:
			for i in range(mi.mesh.get_surface_count()):
				var material:=mi.mesh.surface_get_material(i) as StandardMaterial3D
				if material!=null and material.transparency!=BaseMaterial3D.TRANSPARENCY_DISABLED:
					mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for child in node.get_children():
		fix_glazing_shadows(child)

func load_campus_shell(n:float)->bool:
	var shell_path:String="res://assets/baked/campus_shell_%d.glb" % int(n)
	var roof_path:String="res://assets/baked/campus_roof_%d.glb" % int(n)
	if not ResourceLoader.exists(shell_path) or not ResourceLoader.exists(roof_path):
		return false
	var shell_scene:=load(shell_path) as PackedScene
	var roof_scene:=load(roof_path) as PackedScene
	if shell_scene==null or roof_scene==null:
		return false
	var shell:=shell_scene.instantiate() as Node3D
	var roof:=roof_scene.instantiate() as Node3D
	fix_glazing_shadows(shell)
	fix_glazing_shadows(roof)
	site.add_child(shell)
	site.add_child(roof)
	roof_sections.append(roof)
	roof.visible=exterior_mode
	asset_count+=2
	return true

func build_new_campus_services(n:float)->void:
	# Preserve utility and loading areas outside the construction grid.
	box3(site,Vector3(n-0.72,1.23,n+0.30),Vector3(1.42,0.14,0.70),"#246b9d")
	for dx in [-0.60,0.60]:
		box3(site,Vector3(n-0.72+dx,0.64,n+0.30),Vector3(0.11,1.20,0.12),"#e5edf6")
	for i in range(6):
		box3(site,Vector3(n*0.43-0.8+i*0.32,0.047,n+2.2),Vector3(0.19,0.012,1.55),"#fff4db")
	for j in range(2):
		var pipe:=cylinder3(site,Vector3(n+0.24,0.36+j*0.16,n*0.29),0.045,n*0.48,"#5c9dc8" if j==0 else "#e9ac37")
		pipe.rotation.x=PI/2

func rebuild_workers()->void:
	clear_node(workers)
	staff_nodes.clear()
	staff_rigs.clear()
	imported_staff_count=0
	pilot_skin_count=0
	var roles:Array[String]=["technician","server","office","manager"]
	for i in range(model.staff):
		var person:=Node3D.new()
		workers.add_child(person)
		contact_shadow(person,Vector3(0,0.007,0),Vector2(0.68,0.51))
		var rig:Dictionary={}
		var role:String=roles[i%roles.size()]
		var path:String="res://assets/baked/staff_"+role+".glb"
		if ResourceLoader.exists(path):
			var scene:=load(path) as PackedScene
			if scene!=null:
				var visual:=scene.instantiate() as Node3D
				person.add_child(visual)
				var role_scale:float=[0.97,0.99,0.94,1.04][i%4]
				visual.scale=Vector3.ONE*role_scale
				for key in ["LegL","LegR","ArmL","ArmR","HeadJoint","KneeL","KneeR","ElbowL","ElbowR","EyeL","EyeR"]:
					var joint:=visual.find_child(key,true,false) as Node3D
					if joint!=null:
						rig[key]=joint
				if role in roles:
					var players:=visual.find_children("*","AnimationPlayer",true,false)
					var skeletons:=visual.find_children("*","Skeleton3D",true,false)
					if not players.is_empty() and not skeletons.is_empty():
						var player:=players[0] as AnimationPlayer
						var clips:Dictionary={}
						for key in ["Idle","Walk","Inspect","Repair","Celebrate"]:
							for anim_name in player.get_animation_list():
								if String(anim_name).get_file().to_lower()==key.to_lower():
									clips[key]=anim_name
						if clips.size()==5:
							for key in ["Idle","Walk","Inspect","Repair"]:
								player.get_animation(clips[key]).loop_mode=Animation.LOOP_LINEAR
							rig={"player":player,"clips":clips,"skeleton":skeletons[0]}
				if rig.size()==11 or rig.has("player"):
					var bounds:Dictionary={"box":AABB(),"valid":false}
					mesh_bounds(visual,Transform3D.IDENTITY,bounds)
					var aabb:AABB=bounds.box
					if bounds.valid and aabb.size.x<0.85 and aabb.size.y<1.20 and aabb.size.y>0.75 and aabb.size.z<0.80:
						imported_staff_count+=1
						if rig.has("player"):
							pilot_skin_count+=1
					else:
						person.remove_child(visual)
						visual.queue_free()
						rig.clear()
				else:
					person.remove_child(visual)
					visual.queue_free()
					rig.clear()
		if rig.is_empty():
			campus_art.technician(person,i)
		staff_rigs.append(rig)
		staff_nodes.append(person)

func animate_imported_staff(i:int,t:float,moving:bool,checking:bool,repairing:bool=false,celebrating:bool=false)->void:
	var rig:Dictionary=staff_rigs[i]
	if rig.is_empty():
		campus_art.animate(staff_nodes[i],t,moving)
		return
	if rig.has("player"):
		var player:AnimationPlayer=rig["player"]
		var clips:Dictionary=rig["clips"]
		var key:String="Celebrate" if celebrating else ("Repair" if repairing else ("Inspect" if checking else ("Walk" if moving else "Idle")))
		var clip_name:StringName=clips[key]
		if player.current_animation!=clip_name or not player.is_playing():
			player.play(clip_name,0.12)
		if staff_capture_pose:
			player.seek(0.25,true)
		if moving and player.current_animation==clip_name:
			staff_motion_samples+=1
		return
	var wave:float=sin(t*8.5) if moving else 0.0
	var stride:float=wave*0.38
	(rig["LegL"] as Node3D).rotation.x=stride
	(rig["LegR"] as Node3D).rotation.x=-stride
	(rig["KneeL"] as Node3D).rotation.x=maxf(0.0,-wave)*0.48
	(rig["KneeR"] as Node3D).rotation.x=maxf(0.0,wave)*0.48
	(rig["ArmL"] as Node3D).rotation.x=-wave*0.32
	(rig["ArmR"] as Node3D).rotation.x=wave*0.32
	(rig["ArmL"] as Node3D).rotation.z=0.08
	(rig["ArmR"] as Node3D).rotation.z=-0.08
	(rig["ElbowL"] as Node3D).rotation.x=-0.10-maxf(wave,0.0)*0.18
	(rig["ElbowR"] as Node3D).rotation.x=-0.10-maxf(-wave,0.0)*0.18
	(rig["HeadJoint"] as Node3D).rotation=Vector3(0.015*sin(t*2.5),sin(t*1.8)*0.055,0)
	if checking:
		(rig["ArmR"] as Node3D).rotation.x=-0.45
		(rig["ElbowR"] as Node3D).rotation.x=-0.78
		(rig["HeadJoint"] as Node3D).rotation.x=0.16
	if repairing:
		(rig["ArmR"] as Node3D).rotation.x=-0.78+sin(t*7.0)*0.14
		(rig["ElbowR"] as Node3D).rotation.x=-0.60+sin(t*7.0)*0.24
		(rig["HeadJoint"] as Node3D).rotation.x=0.18
	if celebrating:
		(rig["ArmL"] as Node3D).rotation.z=-1.2+sin(t*9.0)*0.18
		(rig["ArmR"] as Node3D).rotation.z=1.2+sin(t*9.0)*0.18
		(rig["ElbowL"] as Node3D).rotation.x=-0.40
		(rig["ElbowR"] as Node3D).rotation.x=-0.40
	var blink:float=0.12 if fposmod(t+float(i)*0.7,4.2)>4.08 else 1.0
	for key in ["EyeL","EyeR"]:
		(rig[key] as Node3D).scale.y=blink
	if moving and absf(stride)>0.05:
		staff_motion_samples+=1

func style(fill:Color,edge:Color)->StyleBoxFlat:
	var s:=StyleBoxFlat.new()
	s.bg_color=fill
	s.border_color=edge
	s.set_border_width_all(2)
	s.border_width_bottom=2
	s.border_blend=true
	s.set_corner_radius_all(10)
	s.set_content_margin_all(7)
	s.shadow_color=Color(0.06,0.19,0.34,0.22)
	s.shadow_size=3
	s.shadow_offset=Vector2(0,2)
	return s
func casual_font()->FontVariation:
	if friendly_font==null:
		friendly_font=FontVariation.new()
		friendly_font.base_font=ThemeDB.fallback_font
		friendly_font.variation_embolden=0.65
	return friendly_font

func label(text:String,px:int=20,tint:Color=CREAM)->Label:
	var l:=Label.new()
	l.text=text
	l.add_theme_font_override("font",casual_font())
	l.add_theme_font_size_override("font_size",px)
	l.add_theme_color_override("font_color",tint)
	return l
func button(text:String,cb:Callable,primary:bool=false)->Button:
	var b:=Button.new()
	b.text=text
	b.add_theme_font_override("font",casual_font())
	b.custom_minimum_size.y=48
	b.add_theme_font_size_override("font_size",22)
	b.add_theme_stylebox_override("normal",gradient_skin("gold" if primary else "teal"))
	b.add_theme_stylebox_override("hover",gradient_skin("gold_hover" if primary else "mint"))
	b.add_theme_stylebox_override("pressed",gradient_skin("pressed"))
	b.add_theme_stylebox_override("disabled",gradient_skin("disabled"))
	b.add_theme_color_override("font_disabled_color",Color("#8b97a8"))
	b.add_theme_color_override("font_color",Color.WHITE if primary else CREAM)
	b.add_theme_color_override("font_hover_color",Color.WHITE if primary else Color("#215caa"))
	b.add_theme_color_override("font_pressed_color",Color("#215caa"))
	b.add_theme_color_override("font_focus_color",Color.WHITE if primary else CREAM)
	for state in ["normal","hover","pressed","focus","hover_pressed"]:
		b.add_theme_color_override("icon_"+state+"_color",Color.WHITE)
	b.pressed.connect(func():play_cue("click"))
	b.pressed.connect(cb)
	return b
func panel(parent:Control)->VBoxContainer:
	var p:=PanelContainer.new()
	p.add_theme_stylebox_override("panel",style(TEAL,Color("#d7e0ea")))
	parent.add_child(p)
	var v:=VBoxContainer.new()
	v.add_theme_constant_override("separation",10)
	p.add_child(v)
	return v
func hud_icon(key:String,extent:float)->TextureRect:
	var art:=TextureRect.new()
	art.texture=load("res://art/"+key+".svg")
	art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.custom_minimum_size=Vector2(extent,extent)
	art.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return art

func hud_action(title_text:String,icon_key:String,cb:Callable,w:float)->Button:
	var b:=button(title_text,cb)
	b.custom_minimum_size=Vector2(w,58)
	b.add_theme_font_size_override("font_size",17 if icon_key=="" else 13)
	b.add_theme_stylebox_override("normal",gradient_skin("hud_chip"))
	if icon_key!="":
		b.text=""
		var stack:=VBoxContainer.new()
		b.add_child(stack)
		stack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		stack.offset_top=6
		stack.offset_bottom=-5
		stack.alignment=BoxContainer.ALIGNMENT_CENTER
		stack.add_theme_constant_override("separation",0)
		stack.mouse_filter=Control.MOUSE_FILTER_IGNORE
		stack.add_child(hud_icon(icon_key,27))
		var caption:=label(title_text,13,CREAM)
		caption.name="ActionCaption"
		caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		caption.mouse_filter=Control.MOUSE_FILTER_IGNORE
		stack.add_child(caption)
	return b

func hud_caption(b:Button,value:String)->void:
	var caption:=b.find_child("ActionCaption",true,false) as Label
	if caption!=null: caption.text=value
	else: b.text=value

func setup_ui()->void:
	var layer:=CanvasLayer.new()
	add_child(layer)
	ui=Control.new()
	layer.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter=Control.MOUSE_FILTER_IGNORE
	game_hud=Control.new()
	ui.add_child(game_hud)
	game_hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	game_hud.mouse_filter=Control.MOUSE_FILTER_IGNORE
	# RC78: integrated, sculpted reference-style toolbar.
	var header:=panel(game_hud)
	var hp:PanelContainer=header.get_parent()
	hp.add_theme_stylebox_override("panel",gradient_skin("hud_frame"))
	hp.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	hp.offset_left=8
	hp.offset_right=-8
	hp.offset_top=5
	hp.offset_bottom=88
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",5)
	header.add_child(row)
	var brand_group:=HBoxContainer.new()
	brand_group.alignment=BoxContainer.ALIGNMENT_CENTER
	brand_group.custom_minimum_size.x=215
	row.add_child(brand_group)
	var brand_mascot:=hud_icon("cloud_mascot",61)
	if ResourceLoader.exists("res://assets/baked/hud_mascot.png"):
		brand_mascot.texture=load("res://assets/baked/hud_mascot.png")
	brand_group.add_child(brand_mascot)
	var brand:=VBoxContainer.new()
	brand.alignment=BoxContainer.ALIGNMENT_CENTER
	brand.add_theme_constant_override("separation",-5)
	brand_group.add_child(brand)
	var brand_top:=label("DATA CENTER",19,Color.WHITE)
	brand_top.add_theme_color_override("font_outline_color",Color("#07529b"))
	brand_top.add_theme_constant_override("outline_size",5)
	brand.add_child(brand_top)
	var brand_bottom:=label("TYCOON",31,Color("#ffce31"))
	brand_bottom.add_theme_color_override("font_outline_color",Color("#a9500a"))
	brand_bottom.add_theme_constant_override("outline_size",5)
	brand.add_child(brand_bottom)
	for key in ["COMPANY","CASH","DAILY PROFIT","REPUTATION","DAY"]:
		var chip:=PanelContainer.new()
		chip.add_theme_stylebox_override("panel",gradient_skin("hud_chip"))
		chip.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		row.add_child(chip)
		var group:=HBoxContainer.new()
		group.add_theme_constant_override("separation",4)
		chip.add_child(group)
		group.add_child(hud_icon({"COMPANY":"rank","CASH":"cash","DAILY PROFIT":"upgrade","REPUTATION":"staff","DAY":"day"}[key],26))
		var copy:=VBoxContainer.new()
		copy.alignment=BoxContainer.ALIGNMENT_CENTER
		copy.add_theme_constant_override("separation",-2)
		copy.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		group.add_child(copy)
		copy.add_child(label(key,12,Color("#15366b")))
		var value:=label("",21,Color("#079837") if key=="DAILY PROFIT" else Color("#102c69"))
		copy.add_child(value)
		stat_values.append(value)
	run_button=hud_action("▶","",func():running=not running;refresh(),36)
	row.add_child(run_button)
	var day_button:=hud_action("Next day","",advance_day,116)
	make_action(day_button)
	day_button.tooltip_text="Advance one business day (N)"
	row.add_child(day_button)
	speed_button=hud_action("1×","",func():speed=3.0 if speed==1 else 1.0;refresh(),38)
	row.add_child(speed_button)
	row.add_child(hud_action("Save","hud_save",save_game,49))
	roof_button=hud_action("Roof","hud_roof",toggle_exterior,49)
	row.add_child(roof_button)
	var infra_button:=hud_action("Infra","hud_infra",toggle_infrastructure,49)
	row.add_child(infra_button)
	focus_button=hud_action("Focus","hud_focus",toggle_focus,58)
	row.add_child(focus_button)
	run_button.tooltip_text="Pause or resume daily simulation"
	speed_button.tooltip_text="Change simulation speed"
	roof_button.tooltip_text="Switch between exterior and cutaway (R)"
	infra_button.tooltip_text="Power and network infrastructure (I)"
	focus_button.tooltip_text="Toggle company panel (H); reset camera (F)"
	make_world_bubbles()
	var right:=panel(game_hud)
	var rp:PanelContainer=right.get_parent()
	right_panel=rp
	rp.add_theme_stylebox_override("panel",gradient_skin("journey_frame"))
	right.add_theme_constant_override("separation",5)
	rp.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	rp.offset_left=-336
	rp.offset_right=-14
	rp.offset_top=94
	var journey:=panel(right)
	(journey.get_parent() as PanelContainer).add_theme_stylebox_override("panel",gradient_skin("hud_chip"))
	journey.add_theme_constant_override("separation",5)
	var journey_band:=PanelContainer.new()
	journey_band.add_theme_stylebox_override("panel",gradient_skin("hud_frame"))
	journey.add_child(journey_band)
	var journey_head:=label("YOUR COMPANY JOURNEY",16,Color.WHITE)
	journey_head.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	journey_band.add_child(journey_head)
	journey_title=label("",26,Color("#102c69"))
	journey_title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	journey.add_child(journey_title)
	journey_progress=make_meter()
	var growth_fill:=style(Color("#26c75f"),Color("#159648"))
	growth_fill.set_content_margin_all(0)
	journey_progress.add_theme_stylebox_override("fill",growth_fill)
	journey.add_child(journey_progress)
	journey_caption=label("",15,MINT)
	journey.add_child(journey_caption)
	for title in ["Capacity","Power","Cooling"]:
		var line:=HBoxContainer.new()
		right.add_child(line)
		line.add_child(hud_icon({"Capacity":"hud_infra","Power":"hud_power","Cooling":"hud_cooling"}[title],21))
		var caption:=label(title,15)
		caption.custom_minimum_size.x=72
		line.add_child(caption)
		var meter:=make_meter()
		meter.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		line.add_child(meter)
		utility_meters.append(meter)
		var metric:=label("0%",14,Color("#536984"))
		metric.custom_minimum_size.x=48
		metric.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
		line.add_child(metric)
		utility_values.append(metric)
	var customer:=panel(right)
	(customer.get_parent() as PanelContainer).add_theme_stylebox_override("panel",gradient_skin("dock"))
	customer.add_theme_constant_override("separation",5)
	var opportunity_band:=PanelContainer.new()
	opportunity_band.add_theme_stylebox_override("panel",gradient_skin("action"))
	customer.add_child(opportunity_band)
	var opportunity_title:=label("★  NEXT OPPORTUNITY",16,Color.WHITE)
	opportunity_title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	opportunity_band.add_child(opportunity_title)
	order_art=TextureRect.new()
	order_art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	order_art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	order_art.custom_minimum_size.y=108
	customer.add_child(order_art)
	order_name=label("",24,Color("#102c69"))
	order_name.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	customer.add_child(order_name)
	order_revenue=label("",24,Color("#16754f"))
	customer.add_child(order_revenue)
	order=label("",17,Color("#263549"))
	order.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	customer.add_child(order)
	order_progress=make_meter()
	customer.add_child(order_progress)
	action_button=button("Prepare order",next_action,true)
	make_action(action_button)
	customer.add_child(action_button)
	var nav:=panel(game_hud)
	var np:PanelContainer=nav.get_parent()
	np.add_theme_stylebox_override("panel",gradient_skin("hud_frame"))
	np.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	np.offset_left=-558
	np.offset_right=558
	np.offset_top=-157
	np.offset_bottom=-8
	var links:=HBoxContainer.new()
	links.add_theme_constant_override("separation",8)
	nav.add_child(links)
	for title in ["Equipment","Rooms","Staff","Clients","Upgrade","Expand"]:
		var key:String=title
		var b:=button("",func():open_menu(key))
		b.custom_minimum_size=Vector2(168,130)
		b.add_theme_stylebox_override("normal",gradient_skin("dock"))
		b.add_theme_stylebox_override("hover",gradient_skin("dock_hover"))
		b.tooltip_text={"Equipment":"Build and place equipment (B)","Clients":"Review customer contracts (C)","Staff":"Manage technicians","Rooms":"Furnish the facility","Upgrade":"Inspect and upgrade equipment","Expand":"Grow your company"}[key]
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		links.add_child(b)
		var content:=VBoxContainer.new()
		b.add_child(content)
		content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		content.offset_top=8
		content.offset_bottom=-14
		content.mouse_filter=Control.MOUSE_FILTER_IGNORE
		content.alignment=BoxContainer.ALIGNMENT_CENTER
		content.add_theme_constant_override("separation",0)
		var art:=dock_render(key)
		art.mouse_filter=Control.MOUSE_FILTER_IGNORE
		content.add_child(art)
		var caption:=label(title,20,Color("#102c69"))
		caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		caption.mouse_filter=Control.MOUSE_FILTER_IGNORE
		content.add_child(caption)
	build_placement_panel()
	build_infrastructure_legend()
	overlay=Control.new()
	ui.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE
	dimmer=ColorRect.new()
	dimmer.color=Color(0.12,0.17,0.24,0.30)
	dimmer.mouse_filter=Control.MOUSE_FILTER_STOP
	overlay.add_child(dimmer)
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dimmer.hide()
	notice=label("",22,GOLD)
	game_hud.add_child(notice)
	notice.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	notice.offset_top=116
	notice.offset_left=-380
	notice.offset_right=380
	notice.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	notice.add_theme_color_override("font_outline_color",Color("#ffffff"))
	notice.add_theme_constant_override("outline_size",5)
	notice.mouse_filter=Control.MOUSE_FILTER_IGNORE
	refresh()

# Real geometry is rendered once in an isolated world. No icon illustration is used for the dock.
func dock_render(key:String)->TextureRect:
	var art:=TextureRect.new()
	art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.custom_minimum_size=Vector2(86,86)
	var path:String="res://assets/baked/dock_"+key.to_lower()+".png"
	if ResourceLoader.exists(path):
		art.texture=load(path)
	else:
		art.texture=load("res://art/"+key.to_lower()+".svg")
	return art

func legacy_dock_render(key:String)->TextureRect:
	var art:=TextureRect.new()
	art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.custom_minimum_size=Vector2(76,76)
	var view:=SubViewport.new()
	view.size=Vector2i(192,192)
	view.own_world_3d=true
	view.transparent_bg=true
	view.msaa_3d=Viewport.MSAA_4X
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
	art.add_child(view)
	var root:=Node3D.new()
	view.add_child(root)
	var world:=WorldEnvironment.new()
	world.environment=Environment.new()
	world.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color=Color("#e1efff")
	world.environment.ambient_light_energy=0.60
	root.add_child(world)
	var main_light:=DirectionalLight3D.new()
	main_light.rotation_degrees=Vector3(-48,-35,0)
	main_light.light_color=Color("#fff5e9")
	main_light.light_energy=0.94
	root.add_child(main_light)
	var rim:=DirectionalLight3D.new()
	rim.rotation_degrees=Vector3(-25,140,0)
	rim.light_color=Color("#93c7ff")
	rim.light_energy=0.40
	root.add_child(rim)
	var center_y:float=0.70
	var framing:float=2.20
	match key:
		"Equipment":
			equipment_art.build(root,0,1)
			center_y=0.88
			framing=2.05
		"Rooms":
			equipment_art.part(root,Vector3(0,0.04,0),Vector3(1.4,0.08,1.15),"#d3dfed",0.25)
			equipment_art.part(root,Vector3(-0.64,0.49,0),Vector3(0.08,0.90,1.15),"#e8eff6")
			equipment_art.part(root,Vector3(0,0.49,-0.53),Vector3(1.35,0.90,0.08),"#9bb9d9")
			campus_art.interior_prop(root,"desk",Vector3(-0.12,0.08,-0.17),0.90,false,0)
			campus_art.interior_prop(root,"monitor",Vector3(-0.12,0.42,-0.22),0.38,false,0)
			campus_art.interior_prop(root,"chair",Vector3(-0.05,0.08,0.35),0.56,true,PI)
			center_y=0.42
			framing=1.95
		"Staff":
			campus_art.technician(root,0).position=Vector3(-0.28,0,-0.06)
			campus_art.technician(root,1).position=Vector3(0.29,0,0.15)
			center_y=0.45
			framing=1.40
		"Clients":
			equipment_art.part(root,Vector3(0,0.40,0),Vector3(1.1,0.70,0.38),"#375d8c",0.35)
			equipment_art.part(root,Vector3(0,0.63,0.21),Vector3(1.08,0.26,0.05),"#8eacd1",0.25)
			equipment_art.part(root,Vector3(0,0.50,0.25),Vector3(0.19,0.14,0.05),"#d8ac59",0.45)
			for side in [-1,1]:
				equipment_art.part(root,Vector3(side*0.19,0.82,0),Vector3(0.08,0.18,0.10),"#a9bcd3",0.45)
			equipment_art.part(root,Vector3(0,0.92,0),Vector3(0.45,0.08,0.10),"#a9bcd3",0.45)
			center_y=0.45
			framing=1.55
		"Upgrade":
			for n in range(3):
				var h:float=0.40+float(n)*0.30
				equipment_art.part(root,Vector3(-0.44+n*0.44,h/2,0),Vector3(0.35,h,0.38),["#799bc2","#4589d3","#2fbcad"][n],0.30)
				equipment_art.part(root,Vector3(-0.44+n*0.44,h+0.025,0),Vector3(0.35,0.05,0.38),"#cfdeed",0.35)
			center_y=0.48
			framing=1.60
		"Expand":
			for x in range(2):
				for z in range(2):
					var h:float=0.27+float(x+z)*0.15
					equipment_art.part(root,Vector3(-0.30+x*0.60,h/2,-0.30+z*0.60),Vector3(0.52,h,0.52),["#7da6d3","#d6e2ef","#4687c5"][x+z],0.25)
					equipment_art.part(root,Vector3(-0.30+x*0.60,h+0.025,-0.30+z*0.60),Vector3(0.52,0.05,0.52),"#eef6ff",0.30)
			center_y=0.30
			framing=1.70
	var cam:=Camera3D.new()
	root.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=framing
	cam.position=Vector3(3.2,2.5,4.6)
	cam.look_at(Vector3(0,center_y,0))
	cam.current=true
	art.texture=view.get_texture()
	return art

func grouped_number(value:int)->String:
	var raw:String=str(absi(value))
	var result:String=""
	for i in range(raw.length()):
		if i>0 and (raw.length()-i)%3==0: result+=","
		result+=raw.substr(i,1)
	return ("-" if value<0 else "")+result

func refresh()->void:
	var values:Array=["Lv.%d" % model.rank,"$"+grouped_number(model.cash),("+" if model.profit>=0 else "-")+"$"+grouped_number(absi(model.profit))+"/day","%.0f / 100" % model.reputation,"%03d" % model.day]
	for i in range(stat_values.size()):
		stat_values[i].text=values[i]
	stat_values[2].add_theme_color_override("font_color",Color("#079837") if model.profit>=0 else Color("#bd302b"))
	var done:Array=[model.capacity()>0,not model.clients.is_empty(),model.staff>0,model.profit>0]
	var step:int=0
	for check in done:
		if check:
			step+=1
	journey_progress.value=step*25
	journey_caption.text="%d / 4 startup milestones" % step
	if model.capacity()==0:
		journey_title.text="Build your first service"
	elif model.clients.is_empty():
		journey_title.text="Sign your first customer"
	elif model.staff==0:
		journey_title.text="Hire a technician"
	elif model.profit<=0:
		journey_title.text="Earn your first profit"
	else:
		journey_title.text="Grow your business"
	run_button.text="Ⅱ" if running else "▶"
	speed_button.text="%d×" % int(speed)
	utility_meters[0].value=100.0*model.demand()/maxf(1.0,model.capacity())
	utility_meters[1].value=100.0*model.power()/maxf(1.0,model.supply())
	utility_meters[1].modulate=Color("#ff9c87") if model.power()>model.supply() else Color.WHITE
	utility_meters[2].value=100.0*model.heat()/maxf(1.0,model.cooling())
	utility_meters[2].modulate=Color("#ff9c87") if model.heat()>model.cooling() else Color.WHITE
	var ratios:Array[float]=[100.0*model.demand()/maxf(1.0,model.capacity()),100.0*model.power()/maxf(1.0,model.supply()),100.0*model.heat()/maxf(1.0,model.cooling())]
	for i in range(utility_values.size()):
		utility_values[i].text="%.0f%%" % ratios[i]
		utility_values[i].add_theme_color_override("font_color",Color("#b42318") if ratios[i]>100.0 else (Color("#946200") if ratios[i]>=85.0 else Color("#536984")))
	if metric_bubbles.size()==3:
		metric_bubbles[0].text="RACKS  %d / %d" % [model.devices.size(),model.size*(model.size-floori(float(model.size)/3.0))]
		metric_bubbles[1].text="POWER  %.1f / %.1f kW" % [model.power()/1000.0,model.supply()/1000.0]
		metric_bubbles[2].text="TEAM  %d / 8" % model.staff
	var idx:int=next_client()
	if idx>=0:
		var c:Dictionary=Business.CLIENTS[idx]
		var available:int=maxi(0,model.capacity()-model.demand())
		order_art.texture=load("res://art/client_"+["garage","cloud","games"][idx]+".svg")
		order_name.text=str(c.name)
		order_revenue.text="+$%d / day" % c.fee
		order.text="%s\nCapacity %d / %d\nSigning bonus $%d" % [c.industry,mini(available,int(c.load)),c.load,c.bonus]
		order_progress.value=100.0*available/maxf(1.0,float(c.load))
		action_button.text="Sign contract" if available>=int(c.load) else "Build equipment"
	else:
		order_art.texture=load("res://assets/baked/hud_opportunity.png") if ResourceLoader.exists("res://assets/baked/hud_opportunity.png") else preload("res://art/rank_3.svg")
		order_name.text="Ready to expand"
		order_revenue.text="$%d / day" % model.profit
		order.text="All launch contracts signed. Expand the facility and reach your next company rank."
		order_progress.value=100
		action_button.text="Company growth"
	if model.capacity()>0 and not model.clients.is_empty() and model.staff==0:
		action_button.text="Hire technician"
	update_placement_panel()

func next_client()->int:
	for i in range(Business.CLIENTS.size()):
		if not i in model.clients:
			return i
	return -1
func next_action()->void:
	if model.capacity()>0 and not model.clients.is_empty() and model.staff==0:
		open_menu("Staff")
		return
	var idx:int=next_client()
	if idx<0:
		open_menu("Expand")
	elif model.accept(idx):
		refresh()
		flash("New customer signed!")
		play_cue("reward")
	else:
		open_menu("Equipment")

func close_menu()->void:
	if is_instance_valid(modal):
		modal.queue_free()
		modal=null
	if is_instance_valid(dimmer):
		dimmer.hide()
	if is_instance_valid(right_panel):
		right_panel.visible=not focus_mode

func toggle_focus()->void:
	focus_mode=not focus_mode
	if is_instance_valid(right_panel):
		right_panel.visible=not focus_mode and not is_instance_valid(modal)
	if is_instance_valid(focus_button):
		hud_caption(focus_button,"View" if focus_mode else "Focus")

func reset_camera()->void:
	if photo_mode: toggle_photo()
	var n:float=float(model.size)
	camera.size=n*1.15+4.1
	camera.position=Vector3(n*0.5+15,15.2,n*0.5+18)
	camera.look_at(Vector3(n*0.5+1.3,0,n*0.5-0.3))

func open_menu(key:String)->void:
	if exterior_mode and key in ["Equipment","Upgrade","Expand"]:
		toggle_exterior()
	close_menu()
	cancel_placement()
	ui.move_child(overlay,ui.get_child_count()-1)
	dimmer.show()
	right_panel.hide()
	var v:=panel(overlay)
	modal=v.get_parent()
	modal.add_theme_stylebox_override("panel",gradient_skin("panel"))
	modal.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	modal.offset_left=-645
	modal.offset_right=645
	modal.offset_top=-360 if key=="Equipment" else -326
	modal.offset_bottom=360 if key=="Equipment" else 326
	var h:=HBoxContainer.new()
	v.add_child(h)
	var heading_shell:=panel(h)
	(heading_shell.get_parent() as PanelContainer).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	(heading_shell.get_parent() as PanelContainer).add_theme_stylebox_override("panel",gradient_skin("hud_frame"))
	var heading:=label({"Equipment":"EQUIPMENT SHOP","Clients":"CUSTOMER CONTRACTS","Expand":"COMPANY GROWTH"}.get(key,key.to_upper()),29,Color.WHITE)
	heading_shell.add_child(heading)
	var close:=button("×",close_menu,true)
	close.custom_minimum_size=Vector2(58,48)
	close.add_theme_stylebox_override("normal",style(Color("#ef5e59"),Color("#ba343f")))
	close.add_theme_stylebox_override("hover",style(Color("#ff7770"),Color("#ba343f")))
	h.add_child(close)
	match key:
		"Settings":
			v.add_child(label("Display settings",26,GOLD))
			v.add_child(button("Toggle sound",func():audio_enabled=not audio_enabled))
			lighting_button=button("Lighting: dusk" if dusk_mode else "Lighting: daylight",toggle_lighting)
			v.add_child(lighting_button)
			v.add_child(button("Toggle fullscreen",func():
				get_window().mode=Window.MODE_WINDOWED if get_window().mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN))
		"Equipment":
			build_shop(v)

		"Clients":
			var offers:=HBoxContainer.new()
			v.add_child(offers)
			for i in range(Business.CLIENTS.size()):
				var idx:int=i
				var data:Dictionary=Business.CLIENTS[i]
				var card:=panel(offers)
				(card.get_parent() as PanelContainer).size_flags_horizontal=Control.SIZE_EXPAND_FILL
				(card.get_parent() as PanelContainer).add_theme_stylebox_override("panel",style(Color("#ffffff"),Color("#397fd7") if i==next_client() else Color("#d7e0ea")))
				card.add_child(label(str(data.name),28,Color("#243348")))
				card.add_child(label(str(data.industry),17,Color("#617086")))
				card.add_child(label(["STARTER","GROWTH","ADVANCED"][i],15,Color("#335d91")))
				var illustration:=TextureRect.new()
				illustration.texture=load("res://art/client_"+["garage","cloud","games"][i]+".svg")
				illustration.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
				illustration.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				illustration.custom_minimum_size.y=180
				card.add_child(illustration)
				card.add_child(label("Demand  %d\nAvailability  %.0f%%\nRevenue  $%d/day\nSigning bonus  $%d" % [data.load,data.sla,data.fee,data.bonus],21,Color("#335d91")))
				var b:=button("Signed" if i in model.clients else "Accept order",func():model.accept(idx);refresh();open_menu("Clients"),true)
				b.disabled=i in model.clients or model.capacity()<model.demand()+int(data.load)
				make_action(b)
				card.add_child(b)
				var status:=label("CONTRACT ACTIVE" if i in model.clients else ("READY TO SIGN" if not b.disabled else "NEEDS MORE CAPACITY"),15,Color("#546b86"))
				status.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
				card.add_child(status)
		"Staff":
			v.add_child(label("Your team  %d / 8" % model.staff,30))
			v.add_child(label("Meet the team that keeps your data center running.",22))
			var roster:=HBoxContainer.new()
			v.add_child(roster)
			var roles:Array[String]=["technician","server","office","manager"]
			for i in range(roles.size()):
				var profile:=panel(roster)
				(profile.get_parent() as PanelContainer).size_flags_horizontal=Control.SIZE_EXPAND_FILL
				var portrait:=TextureRect.new()
				portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
				portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				portrait.custom_minimum_size=Vector2(180,230)
				var portrait_path:String="res://assets/baked/staff_"+roles[i]+".png"
				if ResourceLoader.exists(portrait_path):
					portrait.texture=load(portrait_path)
				profile.add_child(portrait)
				var role_label:=label(["Facilities engineer","Server engineer","Office coordinator","Manager"][i],19)
				role_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
				profile.add_child(role_label)
			v.add_child(button("Hire technician  $600",func():model.hire();rebuild_workers();refresh();open_menu("Staff"),true))
		"Rooms":
			v.add_child(label("Office  ·  Break room  ·  Server hall",27))
			v.add_child(label("Improve the lounge and reception with new furnishings.",22))
			v.add_child(label("Interior improvements %d / 2" % model.furniture,25,MINT))
			var furnish_button:=button("Furnish office  $450",func():
				if model.furnish():
					rebuild_site()
					flash("New furnishings installed")
				refresh()
				open_menu("Rooms"),true)
			furnish_button.disabled=model.cash<450 or model.furniture>=2
			v.add_child(furnish_button)
		"Upgrade":
			v.add_child(label("Select installed equipment in the world to upgrade it.",24))
			if model.devices.has(inspected):
				var item:Dictionary=model.devices[inspected]
				v.add_child(label("%s  Lv.%d / 5" % [Business.ITEMS[int(item.kind)].name,item.level],27,GOLD))
				v.add_child(button("Upgrade  $%d" % model.upgrade_cost(inspected),func():model.upgrade(inspected);rebuild_devices();refresh();open_menu("Upgrade"),true))
		"Expand":
			build_growth(v)

func advance_day()->void:
	if model.cash>=0:
		model.advance()
		refresh()
		if model.profit>0:
			staff_celebrate_until=phase+1.1
			flash("Daily profit  +$%d" % model.profit)
func show_title()->void:
	game_hud.hide()
	dusk_mode=false
	exterior_mode=false
	populate_showcase()
	title_screen=Control.new()
	ui.add_child(title_screen)
	title_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title_screen.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var v:=panel(title_screen)
	var p:PanelContainer=v.get_parent()
	p.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	p.offset_left=52
	p.offset_right=510
	p.offset_top=-310
	p.offset_bottom=310
	p.add_theme_stylebox_override("panel",gradient_skin("panel"))
	apply_lighting(false)
	camera.size=float(model.size)*1.34+4.8
	camera.look_at(Vector3(float(model.size)*0.5-1.7,0,float(model.size)*0.5+1.3))
	var logo:=TextureRect.new()
	logo.texture=preload("res://art/title_logo.svg")
	logo.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.custom_minimum_size=Vector2(0,108)
	v.add_child(logo)
	var eyebrow:=label("BUILD  /  OPERATE  /  EXPAND",16,MINT)
	eyebrow.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(eyebrow)
	var name:=label("DATA CENTER",34)
	name.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(name)
	var title:=label("TYCOON",68,GOLD)
	title.add_theme_color_override("font_outline_color",Color("#fff9ec"))
	title.add_theme_constant_override("outline_size",0)
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)
	v.add_child(label("Build your company. Grow your empire.",20,Color("#536984")))
	var new_game:=button("New company",start_new,true)
	make_action(new_game)
	new_game.custom_minimum_size.y=58
	v.add_child(new_game)
	continue_button=button("Continue",continue_game)
	continue_button.disabled=not FileAccess.file_exists(SAVE_PATH)
	v.add_child(continue_button)
	v.add_child(button("Settings",func():open_menu("Settings")))
	v.add_child(button("Exit",func():get_tree().quit()))
func _process(delta:float)->void:
	phase+=delta
	update_world_bubbles()
	if is_instance_valid(notice) and phase>notice_until:
		notice.hide()
	for i in range(staff_nodes.size() if not staff_capture_pose else 0):
		var p:Node3D=staff_nodes[i]
		var span:float=maxf(1.0,float(model.size)-1.0)
		var checking:bool=fposmod(phase+i*1.2,9.0)>7.0
		var cycle:float=fposmod(phase+i*1.2,9.0)
		var elapsed:float=floorf((phase+i*1.2)/9.0)*7.0+minf(cycle,7.0)
		var t:float=fposmod(elapsed*0.65+i*1.8,span*2.0)
		var direction:float=1.0 if t<span else -1.0
		var aisle:float=2.5+3.0*(i%maxi(1,floori(float(model.size)/3.0)))
		p.position=Vector3(0.5+(t if t<span else span*2.0-t),0.10,aisle)
		var occupied:=Vector2i(floori(p.position.x),floori(p.position.z))
		if model.devices.has(occupied):
			p.position=Vector3(-0.38,0.10,0.6+fposmod(t,float(model.size)-1.0))
		p.rotation.y=direction*PI/2.0
		p.rotation.z=0.0
		var celebrating:bool=phase<staff_celebrate_until
		var repairing:bool=checking and model.health<98.0 and i%4==0
		animate_imported_staff(i,phase+i*0.6,not checking and not celebrating,checking and not celebrating,repairing and not celebrating,celebrating)
	if running and not is_instance_valid(title_screen):
		timer+=delta*speed
		if timer>=10.0:
			timer=0
			advance_day()
func cell_at(pos:Vector2)->Vector2i:
	if exterior_mode:
		return Vector2i(-1,-1)
	var origin:Vector3=camera.project_ray_origin(pos)
	var direction:Vector3=camera.project_ray_normal(pos)
	var hit:Variant=Plane(Vector3.UP,0.10).intersects_ray(origin,direction)
	if hit==null:
		return Vector2i(-1,-1)
	return Vector2i(floori(hit.x),floori(hit.z))
func _unhandled_input(event:InputEvent)->void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ESCAPE:
		if is_instance_valid(modal):
			close_menu()
		else:
			cancel_placement()
		return
	if is_instance_valid(title_screen) or is_instance_valid(modal):
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_B: open_menu("Equipment")
			KEY_C: open_menu("Clients")
			KEY_N: advance_day()
			KEY_R: toggle_exterior()
			KEY_L: toggle_lighting()
			KEY_I: toggle_infrastructure()
			KEY_H: toggle_focus()
			KEY_F: reset_camera()
			KEY_P: toggle_photo()
	if event is InputEventMouseMotion and selected>=0:
		var cell:Vector2i=cell_at(event.position)
		move_placement_preview(cell)
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_RIGHT:
			cancel_placement()
		elif event.button_index==MOUSE_BUTTON_LEFT:
			var cell:Vector2i=cell_at(event.position)
			if selected>=0 and model.place(selected,cell):
				rebuild_devices()
				refresh()
				flash("Installed: "+str(Business.ITEMS[selected].name))
				play_cue("build")
				move_placement_preview(cell)
			elif selected<0 and model.devices.has(cell):
				inspected=cell
				open_menu("Upgrade")
		elif event.button_index==MOUSE_BUTTON_WHEEL_UP:
			camera.size=maxf(6,camera.size*0.9)
		elif event.button_index==MOUSE_BUTTON_WHEEL_DOWN:
			camera.size=minf(35,camera.size*1.1)

func start_new()->void:
	if focus_mode:
		toggle_focus()
	infrastructure_mode=false
	if is_instance_valid(infrastructure_legend):
		infrastructure_legend.hide()
	dusk_mode=false
	exterior_mode=false
	if is_instance_valid(title_screen):
		title_screen.queue_free()
		title_screen=null
	close_menu()
	model=Business.new()
	sun.rotation_degrees=Vector3(-40,-45,0)
	sun.light_color=Color("#ffe2be")
	fill_sun.light_energy=0.18
	rebuild_site()
	game_hud.show()
	refresh()

# Title showroom is independent of actual new-game funds and progress.
func populate_showcase()->void:
	model=Business.new()
	model.cash=150000
	model.size=8
	# Four rack rows around two clear aisles. Utility equipment remains on the perimeter.
	for x in range(1,7):
		for z in [1,3,4,6]:
			model.place(0 if x%3==0 else (1 if x%3==1 else 2),Vector2i(x,z))
	for x in [0,7]:
		for z in [0,1,4,6]:
			model.place(3 if z%2==0 else 4,Vector2i(x,z))
	for x in [1,2,5,6]:
		model.place(4,Vector2i(x,7))
	for i in range(4):
		model.hire()
	for i in range(Business.CLIENTS.size()):
		model.accept(i)
	model.advance()
	rebuild_site()

# Optional Forward+ photo effect; no blur during default gameplay.
func toggle_photo()->void:
	# Godot 4.3 has no get_current_rendering_method(). Respect the startup override.
	var method:String=str(ProjectSettings.get_setting("rendering/renderer/rendering_method","gl_compatibility"))
	var args:PackedStringArray=OS.get_cmdline_args()
	for i in range(args.size()):
		if args[i]=="--rendering-method" and i+1<args.size():
			method=args[i+1]
		elif args[i].begins_with("--rendering-method="):
			method=args[i].get_slice("=",1)
	if method!="forward_plus":
		return
	photo_mode=not photo_mode
	if photo_mode:
		var attrs:=CameraAttributesPractical.new()
		var focus:float=camera.position.distance_to(Vector3(float(model.size)*0.5,0.65,float(model.size)*0.5))
		attrs.dof_blur_near_enabled=true
		attrs.dof_blur_near_distance=maxf(0.5,focus-4.6)
		attrs.dof_blur_near_transition=3.0
		attrs.dof_blur_far_enabled=true
		attrs.dof_blur_far_distance=focus+5.2
		attrs.dof_blur_far_transition=6.0
		attrs.dof_blur_amount=0.11
		camera.attributes=attrs
	else:
		camera.attributes=null

func pose_review_staff()->void:
	var n:float=float(model.size)
	var anchors:Array[Vector3]=[Vector3(1.5,0.10,2.5),Vector3(n-1.5,0.10,5.5),Vector3(-0.48,0.12,2.55),Vector3(-0.48,0.12,n-2.25)]
	for i in range(staff_nodes.size()):
		var pos:Vector3=anchors[i%anchors.size()]
		var cell:=Vector2i(floori(pos.x),floori(pos.z))
		if model.devices.has(cell): pos=Vector3(-0.42,0.12,0.60+float(i)*0.55)
		staff_nodes[i].position=pos
		staff_nodes[i].rotation.y=0.35 if i%2==0 else -0.55
		animate_imported_staff(i,0.25,false,true)

func capture_forward_review()->void:
	# Optional renderer benchmark, never changes the default compatibility renderer.
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build"))
	start_new()
	populate_showcase()
	refresh()
	notice.hide()
	running=false
	staff_capture_pose=true
	pose_review_staff()
	if pilot_skin_count!=model.staff or staff_nodes.size()<4:
		push_error("Forward review staff not imported")
		get_tree().quit(1)
		return
	if not await save_frame("forward-showcase"):
		get_tree().quit(1)
		return
	var regular_transform:Transform3D=camera.transform
	var regular_size:float=camera.size
	game_hud.hide()
	var center:=Vector3(float(model.size)*0.5,0.5,float(model.size)*0.5)
	camera.position=center+Vector3(12,10,16)
	camera.look_at(center)
	camera.size=float(model.size)*1.40+3.0
	toggle_photo()
	if not await save_frame("forward-diorama-photo"):
		get_tree().quit(1)
		return
	toggle_photo()
	camera.transform=regular_transform
	camera.size=regular_size
	site.hide()
	props.hide()
	game_hud.hide()
	var line_center:=Vector3(4,0.10,10.45)
	for i in range(staff_nodes.size()):
		staff_nodes[i].position=line_center+Vector3((float(i)-float(staff_nodes.size()-1)*0.5)*0.72,0,0)
		staff_nodes[i].rotation=Vector3.ZERO
		animate_imported_staff(i,0.0,false,false)
	var line_target:Vector3=line_center+Vector3(0,0.46,0)
	camera.position=line_target+Vector3(0,0.7,4.0)
	camera.look_at(line_target)
	camera.size=1.85
	var line_stage:=box3(self,line_center-Vector3(0,0.075,0),Vector3(8,0.15,8),"#c5c2b5")
	if not await save_frame("forward-staff-lineup"):
		get_tree().quit(1)
		return
	line_stage.hide()
	for i in range(1,staff_nodes.size()):
		staff_nodes[i].hide()
	staff_nodes[0].position=Vector3(4,0.10,10.45)
	staff_nodes[0].rotation=Vector3.ZERO
	var target:Vector3=staff_nodes[0].position+Vector3(0,0.48,0)
	camera.position=target+Vector3(0.8,0.6,3.2)
	camera.look_at(target)
	camera.size=1.35
	var stage:=box3(self,staff_nodes[0].position-Vector3(0,0.075,0),Vector3(8,0.15,8),"#c5c2b5")
	animate_imported_staff(0,0.0,false,false)
	if not await save_frame("forward-pilot"):
		get_tree().quit(1)
		return
	stage.queue_free()
	get_tree().quit(0)

func save_frame(name:String)->bool:
	print("Capture start: ",name)
	for frame in range(3):
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
	var saved:bool=get_viewport().get_texture().get_image().save_png("res://build/"+name+".png")==OK
	print("Capture complete: ",name," success=",saved)
	return saved

func capture_reboot()->void:
	if OS.get_cmdline_user_args().has("--require-baked-assets"):
		for kind in range(Business.ITEMS.size()):
			if not ResourceLoader.exists("res://assets/baked/equipment_%02d.glb" % kind) or not ResourceLoader.exists("res://assets/baked/equipment_%02d.png" % kind):
				push_error("Missing baked equipment asset "+str(kind))
				get_tree().quit(1)
				return
		for key in ["equipment","rooms","staff","clients","upgrade","expand"]:
			if not ResourceLoader.exists("res://assets/baked/dock_"+key+".png"):
				push_error("Missing baked dock icon "+key)
				get_tree().quit(1)
				return
		for key in ["entrance","glass_corner","roof_solar","blossom","fountain","bench","planter","street_lamp","sofa","monitor","mascot","technician","office_worker"]:
			if not ResourceLoader.exists("res://assets/baked/prop_"+key+".glb"):
				push_error("Missing production GLB "+key)
				get_tree().quit(1)
				return
		if not model_cache.has("entrance") or not model_cache.has("fountain") or not model_cache.has("sofa"):
			push_error("Production art was not instantiated in the world")
			get_tree().quit(1)
			return
		if equipment_art.baked_hits==0:
			push_error("No imported equipment models instantiated")
			get_tree().quit(1)
			return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build"))
	if asset_count<12:
		push_error("Imported world assets missing")
		get_tree().quit(1)
		return
	if not await save_frame("title"):
		get_tree().quit(1)
		return
	start_new()
	if not await save_frame("startup"):
		get_tree().quit(1)
		return
	for i in range(3):
		if not model.place(i,Vector2i(i+1,0)):
			get_tree().quit(1)
			return
	if not model.accept(0) or not model.hire():
		get_tree().quit(1)
		return
	rebuild_devices()
	advance_day()
	if not await save_frame("first-customer"):
		get_tree().quit(1)
		return
	open_menu("Equipment")
	if not await save_frame("equipment-shop"):
		get_tree().quit(1)
		return
	close_menu()
	selected=0
	start_placement_preview()
	move_placement_preview(Vector2i(0,1))
	if not await save_frame("equipment-placement"):
		get_tree().quit(1)
		return
	cancel_placement()
	open_menu("Clients")
	if not await save_frame("customer-contracts"):
		get_tree().quit(1)
		return
	open_menu("Expand")
	if not await save_frame("company-growth"):
		get_tree().quit(1)
		return
	close_menu()
	populate_showcase()
	refresh()
	notice.hide()
	if OS.get_cmdline_user_args().has("--require-baked-assets"):
		if not imported_campus or imported_staff_count!=model.staff or staff_nodes.size()<4 or pilot_skin_count!=model.staff:
			push_error("RC71 campus or staff rig did not instantiate")
			get_tree().quit(1)
			return
		animate_imported_staff(0,0.15,true,false)
		var pilot_rig:Dictionary=staff_rigs[0]
		var player:AnimationPlayer=pilot_rig["player"]
		var skeleton:Skeleton3D=pilot_rig["skeleton"]
		var thigh:int=skeleton.find_bone("ThighL")
		if thigh<0:
			push_error("Pilot thigh bone missing")
			get_tree().quit(1)
			return
		player.play(pilot_rig["clips"]["Walk"])
		player.seek(0.0,true)
		var pose_a:Quaternion=skeleton.get_bone_pose_rotation(thigh)
		player.seek(0.25,true)
		var pose_b:Quaternion=skeleton.get_bone_pose_rotation(thigh)
		if absf(pose_a.dot(pose_b))>0.9999:
			push_error("Pilot walking clip did not deform the thigh")
			get_tree().quit(1)
			return
		if staff_motion_samples==0:
			push_error("RC71 staff joints did not animate")
			get_tree().quit(1)
			return
	if not await save_frame("expanded-showcase"):
		get_tree().quit(1)
		return
	toggle_focus()
	if not await save_frame("focus-mode"):
		get_tree().quit(1)
		return
	var saved_transform:Transform3D=camera.transform
	var saved_size:float=camera.size
	if staff_nodes.size()>0:
		# Inspection-only lineup in a clear aisle, not a simulation state change.
		staff_capture_pose=true
		var previous_transforms:Array[Transform3D]=[]
		var previous_running:bool=running
		running=false
		var n:float=float(model.size)
		var lineup:Vector3=Vector3(n*0.5,0.10,n+2.45)
		for i in range(staff_nodes.size()):
			var worker:Node3D=staff_nodes[i]
			previous_transforms.append(worker.transform)
			worker.position=lineup+Vector3((i-float(staff_nodes.size()-1)*0.5)*0.67,0,0)
			worker.rotation=Vector3.ZERO
			animate_imported_staff(i,0.0,false,i%2==1)
		var target:Vector3=lineup+Vector3(0,0.47,0)
		camera.position=target+Vector3(0.15,1.0,3.7)
		camera.look_at(target)
		camera.size=2.1
		game_hud.hide()
		if not await save_frame("staff-closeup"):
			get_tree().quit(1)
			return
		for i in range(staff_nodes.size()):
			animate_imported_staff(i,0.25,false,false,i==0,i==3)
		if not await save_frame("staff-work-poses"):
			get_tree().quit(1)
			return
		# Capture the new pilot alone, facing the actual runtime camera.
		# Unobstructed runtime model review; the normal gameplay screenshot is separate.
		site.hide()
		props.hide()
		for i in range(1,staff_nodes.size()):
			staff_nodes[i].hide()
		var pilot_target:Vector3=staff_nodes[0].position+Vector3(0,0.48,0)
		camera.position=pilot_target+Vector3(0.8,0.6,3.2)
		camera.look_at(pilot_target)
		camera.size=1.35
		var review_stage:=box3(self,staff_nodes[0].position-Vector3(0,0.075,0),Vector3(8,0.15,8),"#c5c2b5")
		animate_imported_staff(0,0.0,false,false)
		if not await save_frame("pilot-in-game"):
			get_tree().quit(1)
			return
		review_stage.queue_free()
		site.show()
		props.show()
		for i in range(1,staff_nodes.size()):
			staff_nodes[i].show()
		game_hud.show()
		for i in range(staff_nodes.size()):
			staff_nodes[i].transform=previous_transforms[i]
		staff_capture_pose=false
		running=previous_running
	camera.transform=saved_transform
	camera.size=saved_size
	toggle_focus()
	open_menu("Staff")
	if not await save_frame("staff-roster"):
		get_tree().quit(1)
		return
	close_menu()
	toggle_exterior()
	if not await save_frame("campus-exterior"):
		get_tree().quit(1)
		return
	toggle_exterior()
	toggle_lighting()
	if not await save_frame("campus-dusk"):
		get_tree().quit(1)
		return
	toggle_lighting()
	toggle_infrastructure()
	if not await save_frame("infrastructure-view"):
		get_tree().quit(1)
		return
	toggle_infrastructure()
	# Render all twenty new meshes in a real playable scene, independent of saved progress.
	model=Business.new()
	model.cash=150000
	model.size=8
	var cells:Array[Vector2i]=[]
	for z in [0,1,3,4,6,7]:
		for x in range(8):
			cells.append(Vector2i(x,z))
	for kind in range(Business.ITEMS.size()):
		if not model.place(kind,cells[kind]):
			get_tree().quit(1)
			return
	rebuild_site()
	refresh()
	toggle_focus()
	if not await save_frame("equipment-catalog-3d"):
		get_tree().quit(1)
		return
	toggle_focus()
	get_tree().quit(0)

func build_casual_landmarks(n:float)->void:
	if ResourceLoader.exists("res://assets/baked/prop_entrance.glb"):
		place_asset(site,"entrance",Vector3(n*0.43,0.09,n+0.58),2.9,false)
		var logo:=Label3D.new()
		logo.text="DATA CENTER"
		logo.font=casual_font()
		logo.font_size=48
		logo.pixel_size=0.005
		logo.modulate=Color.WHITE
		logo.outline_modulate=Color("#064e95")
		logo.outline_size=5
		site.add_child(logo)
		logo.position=Vector3(n*0.43,1.88,n+1.32)
		var sub:=Label3D.new()
		sub.text="TYCOON"
		sub.font=casual_font()
		sub.font_size=34
		sub.pixel_size=0.005
		sub.modulate=Color("#ffcf36")
		sub.outline_modulate=Color("#a44b08")
		sub.outline_size=4
		site.add_child(sub)
		sub.position=Vector3(n*0.43,1.67,n+1.26)
		return
	# Rounded imported fascia replaces the thin sign slab when the art pack is available.
	if ResourceLoader.exists("res://assets/baked/prop_fascia.glb"):
		place_asset(site,"fascia",Vector3(n*0.43,1.17,n+0.34),2.65,false)
	else:
		box3(site,Vector3(n*0.43,1.38,n+0.34),Vector3(2.45,0.42,0.25),"#12a6e1")
	box3(site,Vector3(n*0.43,1.58,n+0.36),Vector3(2.42,0.055,0.30),"#c9f4ff")
	var sign:=Label3D.new()
	sign.text="DATA CENTER"
	sign.font=casual_font()
	sign.font_size=54
	sign.pixel_size=0.006
	sign.modulate=Color.WHITE
	sign.outline_modulate=Color("#12629a")
	sign.outline_size=6
	site.add_child(sign)
	sign.position=Vector3(n*0.43,1.38,n+0.49)
	for x in [-2.7,n+2.1]:
		campus_art.blossom_tree(site,Vector3(x,0.01,n+3.3))
	for k in range(6):
		box3(site,Vector3(n*0.43-0.73+k*0.28,0.075,n+2.20),Vector3(0.14,0.012,1.38),"#fff7e6")
	var fountain:=Node3D.new()
	site.add_child(fountain)
	fountain.position=Vector3(n+3.4,0.08,n+3.1)
	equipment_art.disc(fountain,Vector3(0,0.08,0),0.77,0.16,"#f6d4a1")
	equipment_art.disc(fountain,Vector3(0,0.17,0),0.66,0.05,"#37bbf2")
	equipment_art.disc(fountain,Vector3(0,0.25,0),0.16,0.18,"#fff3df")
	for k in range(8):
		var a:float=TAU*k/8.0
		var jet:=equipment_art.disc(fountain,Vector3(cos(a)*0.21,0.42,sin(a)*0.21),0.023,0.44,"#9feaff")
		jet.rotation.z=cos(a)*0.24
		jet.rotation.x=sin(a)*0.24

func build_production_landscape(n:float)->void:
	if not ResourceLoader.exists("res://assets/baked/prop_fountain.glb"):
		return
	for x in [-2.7,n+2.1]:
		place_asset(site,"blossom",Vector3(x,0.01,n+3.6),1.95,true)
	place_asset(site,"fountain",Vector3(n+2.45,0.06,n+2.9),1.72,false)
	place_asset(site,"mascot",Vector3(-3.5,0.02,n+3.9),1.10,true)
	place_asset(site,"bench",Vector3(n+2.25,0.06,n+3.8),1.20,false)
	for i in range(4):
		place_asset(site,"planter",Vector3(-1.7+i*(n+1.0)/3.0,0.10,n+3.35),1.1,false)
		place_asset(site,"street_lamp",Vector3(-1.6+i*(n+1.0)/3.0,0.10,n+3.0),1.15,true)
	if not imported_campus:
		place_asset(site,"glass_corner",Vector3(-2.12,0.10,0.15),1.72,true,PI)
		place_asset(site,"roof_solar",Vector3(n*0.66,1.72,-0.87),1.80,false)

func decorate_site(n:float)->void:
	# Continuous grounds, front glass facade, structural columns and street furniture.
	if not imported_campus:
		for i in range(model.size):
			var x:float=float(i)+0.5
			if absf(x-n*0.43)>1.05:
				box3(site,Vector3(x,0.30,n+0.02),Vector3(0.96,0.50,0.14),"#d0dbe5")
				box3(site,Vector3(x,0.57,n+0.02),Vector3(0.96,0.09,0.19),"#edf1f5")
			box3(site,Vector3(float(i),0.91,0.11),Vector3(0.07,1.55,0.17),"#e1e1d9")
			box3(site,Vector3(x,0.38,0.13),Vector3(0.93,0.055,0.08),"#a8c4c6")
			box3(site,Vector3(x,1.53,0.13),Vector3(0.93,0.055,0.08),"#d8e5e2")
			box3(site,Vector3(x,0.94,0.14),Vector3(0.025,1.15,0.06),"#b5d2d3")
			box3(site,Vector3(-2.04,0.91,float(i)),Vector3(0.18,1.55,0.07),"#e1e1d9")
		for x in [n*0.43-0.65,n*0.43+0.65]:
			box3(site,Vector3(x,0.60,n+0.25),Vector3(0.05,1.03,0.07),"#385e65")
			box3(site,Vector3(x,0.58,n+0.30),Vector3(0.06,0.25,0.06),"#d8be80")
		box3(site,Vector3(n*0.43,1.25,n+0.6),Vector3(1.8,0.26,0.08),"#128bc8")
		for j in range(3):
			box3(site,Vector3(n*0.43,0.08+j*0.016,n+0.35+j*0.16),Vector3(1.95,0.055,0.20),"#bdc7bf")
		var sign:=Label3D.new()
		sign.text="DATA CENTER"
		sign.font_size=42
		sign.pixel_size=0.005
		sign.modulate=Color("#e8fff2")
		site.add_child(sign)
		sign.position=Vector3(n*0.43,1.25,n+0.65)
	for i in range(model.size):
		var x:float=float(i)+0.4
		if absf(x-n*0.43)>1.0:
			box3(site,Vector3(x,0.13,n+0.95),Vector3(0.65,0.23,0.38),"#426b47")
			campus_art.flowerbed(site,Vector3(x,0.24,n+0.95),i+10)
		if i%2==0:
			box3(site,Vector3(x,0.36,n+1.22),Vector3(0.075,0.70,0.075),"#3c5154")
			box3(site,Vector3(x,0.72,n+1.22),Vector3(0.13,0.13,0.13),"#f5d797")
	# Additional roads at the perimeter and distant buildings.
	box3(site,Vector3(n/2,0.0,n+4.3),Vector3(n+28,0.06,1.7),"#515c63")
	for i in range(22):
		box3(site,Vector3(i-7,0.045,n+4.3),Vector3(0.44,0.018,0.045),"#ead498")
	for i in range(8):
		var x:float=-7.0+i*3.4
		place_asset(site,["tower_a","tower_b","tower_c"][i%3],Vector3(x,0,-5.5-float(i%2)*1.2),2.8+float(i%3)*0.8,true,PI/2.0)
		tree_at(site,x+1.5,-2.9)
	place_asset(site,"car",Vector3(n+1.05,0.05,n*0.45),1.28,false,PI/2.0)
	for j in range(3):
		box3(site,Vector3(n-0.48+j*0.23,0.23,n+0.67),Vector3(0.21,0.38,0.34),"#bd925a")
		box3(site,Vector3(n-0.48+j*0.23,0.427,n+0.67),Vector3(0.045,0.012,0.34),"#e4c395")
	for i in range(model.size*4):
		for j in range(3):
			box3(site,Vector3(float(i)*0.25-1.5,0.093,n+0.26+j*0.23),Vector3(0.24,0.015,0.22),"#c9c7b6" if (i+j)%2==0 else "#d8d2c0")
	for i in range(5):
		var px:float=-4.0+float(i)*2.8
		tree_at(site,px,n+5.9)

func make_meter()->ProgressBar:
	var bar:=ProgressBar.new()
	bar.show_percentage=false
	bar.max_value=100
	bar.custom_minimum_size=Vector2(90,16)
	var base:=style(Color("#cee1f3"),Color("#a9c9e5"))
	base.set_content_margin_all(0)
	base.set_corner_radius_all(6)
	var fill:=style(Color("#139ee9"),Color("#0769c4"))
	fill.set_content_margin_all(0)
	fill.set_corner_radius_all(6)
	bar.add_theme_stylebox_override("background",base)
	bar.add_theme_stylebox_override("fill",fill)
	return bar

func build_growth(v:VBoxContainer)->void:
	var names:Array=["Startup","Regional","Enterprise","Cloud","Global"]
	var ranks:=HBoxContainer.new()
	v.add_child(ranks)
	for i in range(5):
		var card:=panel(ranks)
		(card.get_parent() as PanelContainer).size_flags_horizontal=Control.SIZE_EXPAND_FILL
		var art:=TextureRect.new()
		art.texture=load("res://art/rank_"+str(i+1)+".svg")
		art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.custom_minimum_size.y=110
		card.add_child(art)
		var name_label:=label(names[i],21,GOLD if i+1==model.rank else CREAM)
		name_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		name_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		card.add_child(name_label)
		var lock_label:=label("CURRENT" if i+1==model.rank else ("COMPLETE" if i+1<model.rank else "LOCKED"),14,MINT)
		lock_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		card.add_child(lock_label)
	var body:=HBoxContainer.new()
	v.add_child(body)
	var checklist:=panel(body)
	(checklist.get_parent() as PanelContainer).size_flags_horizontal=Control.SIZE_EXPAND_FILL
	checklist.add_child(label("PROMOTION GOALS",23,GOLD))
	var needed:int=mini(12,6+model.rank*2)
	var targets:Array=[["Facility",model.size,needed],["Signed customers",model.clients.size(),mini(model.rank,3)],["Employees",model.staff,model.rank]]
	for t in targets:
		checklist.add_child(label("%s  %d / %d" % t,20))
		var meter:=make_meter()
		meter.value=100.0*float(t[1])/maxf(1.0,float(t[2]))
		checklist.add_child(meter)
	var reward:=panel(body)
	(reward.get_parent() as PanelContainer).custom_minimum_size.x=320
	reward.add_child(label("PROMOTION REWARD",22,GOLD))
	reward.add_child(label("$%d" % (2500*model.rank),44,MINT))
	reward.add_child(label("New company rank",20))
	var promote:=button("Claim promotion",func():model.promote();refresh();open_menu("Expand"),true)
	promote.disabled=model.rank>=5 or model.size<needed or model.clients.size()<mini(model.rank,3) or model.staff<model.rank or model.cash<0
	reward.add_child(promote)
	v.add_child(button("Expand facility  $3,500",func():
		if model.expand():
			rebuild_site()
		refresh()
		open_menu("Expand"),true))

func gradient_skin(key:String)->StyleBox:
	if button_skins.has(key):
		return button_skins[key]
	var baked_path:String="res://assets/baked/ui_"+key+".png"
	if ResourceLoader.exists(baked_path):
		var texture_skin:=StyleBoxTexture.new()
		texture_skin.texture=load(baked_path)
		for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:
			texture_skin.set_texture_margin(side,24)
		texture_skin.set_content_margin_all(5 if key=="hud_chip" else (8 if key in ["hud_frame","journey_frame","action"] else 10))
		button_skins[key]=texture_skin
		return texture_skin
	var palettes:Dictionary={
		"hud_frame":["#23b9ec","#087bc3"],"journey_frame":["#dbf7ff","#149edc"],"hud_chip":["#ffffff","#a2cce9"],
		"gold":["#118ae8","#075caf"],
		"gold_hover":["#39baff","#0879cc"],
		"teal":["#fffdf5","#a9cce6"],
		"mint":["#e3f6ff","#54afe6"],
		"pressed":["#d5eaff","#439de2"],
		"disabled":["#e9edf2","#c0cbd8"],
		"panel":["#fffaf0","#269ed9"],
		"action":["#ff9c17","#c7610e"],
		"action_hover":["#ffbd34","#db7512"],
		"dock":["#fff3d7","#efcc88"],
		"dock_hover":["#fff5ab","#efb62d"],
		"showcase":["#a9e2fa","#7bc9f2"]
	}
	var colors:Array=palettes[key]
	var skin:=style(Color(colors[0]),Color(colors[1]))
	skin.set_corner_radius_all(18 if key=="panel" else 15)
	skin.set_border_width_all(4 if key=="panel" else 2)
	skin.border_width_bottom=5
	skin.shadow_size=8 if key=="panel" else 3
	skin.set_content_margin_all(10)
	button_skins[key]=skin
	return skin

func build_shop(v:VBoxContainer)->void:
	var tabs:=HBoxContainer.new()
	v.add_child(tabs)
	for i in range(5):
		var group:int=i
		var tab:=button(["Core","Power","Cooling","Security","AI"][i],func():
			shop_group=group
			shop_choice=shop_indices()[0]
			open_menu("Equipment"),i==shop_group)
		tab.icon=load("res://art/"+["compute","ups","cooling","firewall","network"][i]+".svg")
		tab.expand_icon=true
		tab.add_theme_constant_override("icon_max_width",34)
		tab.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		tabs.add_child(tab)
	var split:=HBoxContainer.new()
	split.size_flags_vertical=Control.SIZE_EXPAND_FILL
	v.add_child(split)
	var scroll:=ScrollContainer.new()
	scroll.custom_minimum_size=Vector2(790,430)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	split.add_child(scroll)
	var tiles:=GridContainer.new()
	tiles.columns=3
	tiles.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	tiles.add_theme_constant_override("h_separation",10)
	tiles.add_theme_constant_override("v_separation",10)
	scroll.add_child(tiles)
	for idx in shop_indices():
		var kind:int=idx
		var data:Dictionary=Business.ITEMS[kind]
		var card:=panel(tiles)
		(card.get_parent() as PanelContainer).custom_minimum_size.x=248
		(card.get_parent() as PanelContainer).add_theme_stylebox_override("panel",style(Color("#fff7da") if kind==shop_choice else Color("#ffffff"),Color("#ffc328") if kind==shop_choice else Color("#c9c9ba")))
		card.add_theme_constant_override("separation",4)
		var showcase:=panel(card)
		var showcase_skin:=style(Color("#e4e9e0"),Color("#b3c1b7"))
		showcase_skin.set_content_margin_all(3)
		showcase_skin.shadow_size=0
		(showcase.get_parent() as PanelContainer).add_theme_stylebox_override("panel",showcase_skin)
		showcase.add_child(equipment_picture(kind,118))
		var name_label:=label(str(data.name),19,Color("#263549"))
		name_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		name_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		card.add_child(name_label)
		var price:=label("$%d  ·  $%d/day" % [data.cost,data.upkeep],18,Color("#157944"))
		price.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		card.add_child(price)
		var choose:=button("Selected" if kind==shop_choice else "Select",func():
			shop_choice=kind
			open_menu("Equipment"),kind==shop_choice)
		choose.custom_minimum_size.y=32
		choose.add_theme_font_size_override("font_size",18)
		card.add_child(choose)
	var details:=panel(split)
	(details.get_parent() as PanelContainer).custom_minimum_size.x=400
	var item:Dictionary=Business.ITEMS[shop_choice]
	details.add_child(label(str(item.name),26,GOLD))
	var hero:=panel(details)
	(hero.get_parent() as PanelContainer).add_theme_stylebox_override("panel",gradient_skin("showcase"))
	hero.add_child(equipment_picture(shop_choice,218))
	var desc:=label(str(item.desc),19)
	desc.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	details.add_child(desc)
	details.add_child(label("Purchase price  $%d\nDaily upkeep  $%d\nPower  %.1f kW\nUpgrade tiers  1–5" % [item.cost,item.upkeep,item.power/1000.0],20,MINT))
	var buy:=button("Buy & place  $%d" % item.cost,func():
		selected=shop_choice
		close_menu()
		start_placement_preview()
		flash("Choose an empty tile. Right click to cancel."),true)
	buy.disabled=model.cash<int(item.cost)
	make_action(buy)
	details.add_child(buy)

func equipment_picture(kind:int,height:int)->TextureRect:
	return equipment_art.preview(kind,height)

func shop_indices()->Array[int]:
	var groups:Array=[[0,1,2,6,7,8,9,11],[4,12,13],[3,14,15],[5,16,17,18],[10,19]]
	var result:Array[int]=[]
	result.assign(groups[shop_group])
	return result

func save_game()->void:
	var file:=FileAccess.open(SAVE_PATH,FileAccess.WRITE)
	if file==null:
		flash("Save failed")
		return
	file.store_string(JSON.stringify(model.snapshot()))
	file.close()
	flash("Company saved")

func continue_game()->void:
	dusk_mode=false
	exterior_mode=false
	var data:Variant=JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	var restored=Business.new()
	if not data is Dictionary or not restored.restore(data):
		return
	if is_instance_valid(title_screen):
		title_screen.queue_free()
		title_screen=null
	model=restored
	sun.rotation_degrees=Vector3(-40,-45,0)
	sun.light_color=Color("#ffe2be")
	fill_sun.light_energy=0.18
	rebuild_site()
	game_hud.show()
	refresh()

func flash(message:String)->void:
	if is_instance_valid(notice):
		notice.text=message
		notice.show()
		notice_until=phase+2.7

func glass_material()->StandardMaterial3D:
	if not materials.has("glass"):
		var m:=StandardMaterial3D.new()
		m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color=Color(0.14,0.60,0.78,0.48)
		m.roughness=0.12
		m.metallic=0.12
		m.rim_enabled=true
		m.rim=0.45
		materials["glass"]=m
	return materials["glass"]

func cylinder3(parent:Node3D,pos:Vector3,radius:float,height:float,color:String)->MeshInstance3D:
	var node:=MeshInstance3D.new()
	var mesh:=CylinderMesh.new()
	mesh.top_radius=radius
	mesh.bottom_radius=radius
	mesh.height=height
	mesh.radial_segments=32
	node.mesh=mesh
	node.material_override=mat(color)
	parent.add_child(node)
	node.position=pos
	return node

func build_architecture(n:float)->void:
	# Real cutaway facade: raised plinth, dark fascia, entrance glazing and loading canopy.
	box3(site,Vector3(n/2-1.05,-0.055,n/2),Vector3(n+2.35,0.26,n+0.25),"#b3bcb6")
	box3(site,Vector3(n/2-1.0,1.95,-0.05),Vector3(n+2.25,0.14,0.30),"#e1e6ec")
	box3(site,Vector3(-2.14,1.95,n/2),Vector3(0.29,0.14,n+0.15),"#e1e6ec")
	box3(site,Vector3(n/2-1.0,1.84,-0.13),Vector3(n+2.25,0.05,0.12),"#6793b7")
	box3(site,Vector3(-2.16,1.84,n/2),Vector3(0.12,0.05,n),"#6793b7")
	var entry_x:float=n*0.43
	for dx in [-0.45,0.45]:
		var glass:=box3(site,Vector3(entry_x+dx,0.60,n+0.23),Vector3(0.84,1.02,0.035),"#91b1ce")
		glass.material_override=glass_material()
		glass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		box3(site,Vector3(entry_x+dx,0.60,n+0.25),Vector3(0.025,1.02,0.04),"#b9d0c7")
		box3(site,Vector3(entry_x+dx*0.26,0.57,n+0.27),Vector3(0.04,0.18,0.04),"#d8ba75")
	var loading_x:float=n-0.7
	box3(site,Vector3(loading_x,1.23,n+0.15),Vector3(1.65,0.13,0.75),"#48666c")
	for dx in [-0.70,0.70]:
		box3(site,Vector3(loading_x+dx,0.66,n+0.15),Vector3(0.10,1.28,0.12),"#b6b7aa")
	# Landscape islands and curbs instead of uniform green.
	for i in range(model.size):
		var px:float=float(i)
		if i%2==0:
			box3(site,Vector3(px-1.1,0.045,n+3.48),Vector3(1.55,0.08,0.68),"#a8a998")
			box3(site,Vector3(px-1.1,0.125,n+3.48),Vector3(1.38,0.12,0.51),"#4a7849")
			for j in range(2):
				campus_art.flowerbed(site,Vector3(px-1.4+j*0.62,0.19,n+3.48),i*3+j)
	for i in range(6):
		box3(site,Vector3(entry_x-0.8+i*0.32,0.047,n+2.2),Vector3(0.19,0.012,1.55),"#e4e2cf")
	# Utility service pipes run outside the playable hall.
	for j in range(2):
		var pipe:=cylinder3(site,Vector3(n+0.18,0.36+j*0.16,n*0.29),0.045,n*0.48,"#5c9dc8" if j==0 else "#d5aa51")
		pipe.rotation.x=PI/2
		for i in range(3):
			box3(site,Vector3(n+0.18,0.15+j*0.16,n*0.10+i*n*0.20),Vector3(0.13,0.30,0.12),"#596e70")

func setup_sound()->void:
	sound=AudioStreamPlayer.new()
	add_child(sound)
	for key in ["click","build","reward"]:
		var seconds:float=0.09 if key=="click" else (0.22 if key=="build" else 0.48)
		var count:int=int(22050*seconds)
		var samples:=PackedByteArray()
		samples.resize(count*2)
		for i in range(count):
			var t:float=float(i)/22050.0
			var hz:float=640.0 if key=="click" else (440.0 if key=="build" else 523.25*pow(1.25,floorf(t/0.12)))
			var amp:float=sin(PI*float(i)/float(count))*0.16
			samples.encode_s16(i*2,int(sin(TAU*hz*t)*amp*32767.0))
		var stream:=AudioStreamWAV.new()
		stream.format=AudioStreamWAV.FORMAT_16_BITS
		stream.mix_rate=22050
		stream.data=samples
		audio_cues[key]=stream

func play_cue(key:String)->void:
	if audio_enabled and is_instance_valid(sound) and audio_cues.has(key):
		sound.stream=audio_cues[key]
		sound.play()

# Fit genuine imported meshes to the world scale using their combined local AABB.
func place_asset(parent:Node3D,key:String,pos:Vector3,target:float,by_height:bool,yaw:float=0.0)->Node3D:
	if key in CampusArt.INTERIOR_PROPS and not ResourceLoader.exists("res://assets/baked/prop_"+key+".glb"):
		asset_count+=1
		return campus_art.interior_prop(parent,key,pos,target,by_height,yaw)
	if not model_cache.has(key):
		var path:String="res://assets/baked/prop_"+key+".glb"
		if not ResourceLoader.exists(path):
			path="res://assets/models/"+key+".glb"
		var resource:Resource=load(path)
		if not resource is PackedScene:
			push_error("Missing GLB: "+path)
			return null
		model_cache[key]=resource
	var scene:PackedScene=model_cache[key]
	var item:=scene.instantiate() as Node3D
	if item==null:
		push_error("Invalid GLB root: "+key)
		return null
	var holder:=Node3D.new()
	parent.add_child(holder)
	holder.position=pos
	holder.rotation.y=yaw
	holder.add_child(item)
	if key in ["tree","oak","bush","flowers","plant","truck","car"] and not ResourceLoader.exists("res://assets/baked/prop_"+key+".glb"):
		apply_palette(item,key)
	var bounds:Dictionary={"box":AABB(),"valid":false}
	mesh_bounds(item,Transform3D.IDENTITY,bounds)
	if not bounds.valid:
		push_error("Empty GLB: "+key)
		holder.queue_free()
		return null
	var aabb:AABB=bounds.box
	var unit:float=aabb.size.y if by_height else maxf(aabb.size.x,aabb.size.z)
	var factor:float=target/maxf(unit,0.001)
	item.scale*=factor
	item.position-=Vector3(aabb.get_center().x,aabb.position.y,aabb.get_center().z)*factor
	asset_count+=1
	return holder

func mesh_bounds(node:Node,transform:Transform3D,result:Dictionary)->void:
	var local:Transform3D=transform
	if node is Node3D:
		local=transform*(node as Node3D).transform
	if node is MeshInstance3D:
		var mesh_node:=node as MeshInstance3D
		if mesh_node.mesh!=null:
			var box:AABB=local*mesh_node.get_aabb()
			result.box=(result.box as AABB).merge(box) if result.valid else box
			result.valid=true
	for child in node.get_children():
		mesh_bounds(child,local,result)

# Chamfered industrial enclosure with real faces and normals.
func beveled_rack(parent:Node3D,pos:Vector3,dimensions:Vector3,bevel:float,color:String)->MeshInstance3D:
	var hx:float=dimensions.x/2.0
	var hz:float=dimensions.z/2.0
	var hy:float=dimensions.y/2.0
	var points:Array[Vector2]=[Vector2(-hx+bevel,-hz),Vector2(hx-bevel,-hz),Vector2(hx,-hz+bevel),Vector2(hx,hz-bevel),Vector2(hx-bevel,hz),Vector2(-hx+bevel,hz),Vector2(-hx,hz-bevel),Vector2(-hx,-hz+bevel)]
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for i in range(8):
		var a:Vector2=points[i]
		var b:Vector2=points[(i+1)%8]
		var bottom_a:=Vector3(a.x,-hy,a.y)
		var bottom_b:=Vector3(b.x,-hy,b.y)
		var top_a:=Vector3(a.x,hy,a.y)
		var top_b:=Vector3(b.x,hy,b.y)
		for vertex in [bottom_a,bottom_b,top_a,top_a,bottom_b,top_b,Vector3(0,hy,0),top_a,top_b,Vector3(0,-hy,0),bottom_b,bottom_a]:
			st.add_vertex(vertex)
	st.generate_normals()
	var node:=MeshInstance3D.new()
	node.mesh=st.commit()
	var material:StandardMaterial3D=mat(color).duplicate()
	material.cull_mode=BaseMaterial3D.CULL_DISABLED
	node.material_override=material
	parent.add_child(node)
	node.position=pos
	return node

func apply_palette(node:Node,key:String)->void:
	if node is MeshInstance3D:
		var mesh_node:=node as MeshInstance3D
		if mesh_node.mesh!=null:
			for surface in range(mesh_node.mesh.get_surface_count()):
				var source:Material=mesh_node.get_active_material(surface)
				if source is StandardMaterial3D:
					var cache_key:String=key+":"+str(source.get_instance_id())
					if not palette_cache.has(cache_key):
						var m:StandardMaterial3D=source.duplicate()
						m.roughness=0.86
						m.metallic=0.0
						if m.albedo_texture!=null:
							var img:Image=m.albedo_texture.get_image()
							if img!=null and not img.is_empty():
								if img.is_compressed():
									img.decompress()
								img.convert(Image.FORMAT_RGBA8)
								if img.get_width()>256 or img.get_height()>256:
									img.resize(256,256,Image.INTERPOLATE_NEAREST)
								for y in range(img.get_height()):
									for x in range(img.get_width()):
										img.set_pixel(x,y,remap_color(img.get_pixel(x,y),key))
								m.albedo_texture=ImageTexture.create_from_image(img)
						else:
							m.albedo_color=remap_color(m.albedo_color,key)
						palette_cache[cache_key]=m
					mesh_node.set_surface_override_material(surface,palette_cache[cache_key])
	for child in node.get_children():
		apply_palette(child,key)

func remap_color(c:Color,key:String)->Color:
	if key in ["tree","oak","bush","plant","flowers"] and c.g>c.r*1.10 and c.b>c.r*1.08:
		var result:=Color.from_hsv(0.27 if key!="flowers" else 0.93,0.61,clampf(c.v*0.72,0.15,0.82),c.a)
		return result
	if key in ["car","truck"] and c.s>0.38:
		return Color.from_hsv(0.51,0.19 if key=="car" else 0.46,c.v*0.85,c.a)
	return c

func build_premium_campus(n:float)->void:
	# New campus lighting: wall washers, inset rack aisles and illuminated entrance.
	for x in range(model.size):
		for z in range(model.size):
			if z%3==2:
				for line in range(3):
					box3(site,Vector3(x+0.5,0.105,z+0.20+line*0.24),Vector3(0.72,0.015,0.055),"#6f8995")
				box3(site,Vector3(x+0.5,0.12,z+0.08),Vector3(0.78,0.012,0.022),"#75c8ff")
	for i in range(model.size):
		var px:float=float(i)+0.5
		box3(site,Vector3(px,1.80,0.18),Vector3(0.75,0.035,0.04),"#75c8ff")
		if i%2==0:
			var light:=OmniLight3D.new()
			site.add_child(light)
			light.position=Vector3(px,1.35,n+0.6)
			light.light_color=Color("#ffd49a")
			light.light_energy=0.22
			light.omni_range=2.8
			campus_lamps.append(light)
			cylinder3(site,Vector3(px,0.32,n+1.15),0.06,0.48,"#40555b")
			cylinder3(site,Vector3(px,0.59,n+1.15),0.075,0.13,"#f9c46e")
	for p in [Vector3(-1.1,1.55,1.2),Vector3(-1.0,1.35,n-1.15)]:
		var lamp:=OmniLight3D.new()
		site.add_child(lamp)
		lamp.position=p
		lamp.light_color=Color("#ffd6a3")
		lamp.light_energy=0.38
		lamp.omni_range=2.9
	var wall:=box3(site,Vector3(-2.00,1.08,1.78),Vector3(0.06,0.53,1.25),"#153b48")
	for i in range(7):
		var h:float=0.08+0.045*float((i*5)%7)
		box3(site,Vector3(-1.962,0.88+h/2.0,1.31+0.145*i),Vector3(0.025,h,0.09),"#75c8ff")
	var sign:=box3(site,Vector3(-0.80,0.48,n+3.52),Vector3(1.90,0.66,0.14),"#2c4c70")
	box3(site,Vector3(-0.8,0.86,n+3.52),Vector3(1.98,0.045,0.18),"#75c8ff")
	var caption:=Label3D.new()
	caption.text="DATA CENTER"
	caption.font_size=38
	caption.pixel_size=0.0045
	caption.modulate=Color("#e1fff6")
	site.add_child(caption)
	caption.position=Vector3(-0.8,0.48,n+3.61)

func make_world_bubbles()->void:
	for i in range(3):
		var p:=PanelContainer.new()
		game_hud.add_child(p)
		p.add_theme_stylebox_override("panel",gradient_skin("dock"))
		p.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var line:=HBoxContainer.new()
		line.add_theme_constant_override("separation",5)
		line.mouse_filter=Control.MOUSE_FILTER_IGNORE
		p.add_child(line)
		line.add_child(hud_icon(["hud_infra","hud_power","staff"][i],24))
		var l:=label("",17,Color("#102c69"))
		l.mouse_filter=Control.MOUSE_FILTER_IGNORE
		line.add_child(l)
		metric_panels.append(p)
		metric_bubbles.append(l)

func update_world_bubbles()->void:
	if metric_panels.size()!=3 or not is_instance_valid(camera):
		return
	var n:float=float(model.size)
	var places:Array[Vector3]=[Vector3(n*0.50,2.15,0.5),Vector3(n-0.15,1.70,n-0.9),Vector3(-1.05,1.48,2.7)]
	var view:Vector2=get_viewport().get_visible_rect().size
	for i in range(3):
		var p:PanelContainer=metric_panels[i]
		var target:Vector2=camera.unproject_position(places[i])
		p.position=target-Vector2(p.size.x/2.0,p.size.y+12)
		p.visible=not is_instance_valid(modal) and not is_instance_valid(title_screen) and target.x>20 and target.x<view.x-(40 if focus_mode else 356) and target.y>93 and target.y<view.y-166 and (model.devices.size()>0 if i!=2 else model.staff>0)

func build_room_details(n:float)->void:
	# Glass-partitioned control room, amber lounge, and an actual loading door.
	for i in range(3):
		var z:float=0.4+i*1.05
		box3(site,Vector3(-0.035,0.23,z),Vector3(0.055,0.34,0.98),"#4d757b")
		var pane:=box3(site,Vector3(-0.035,0.61,z),Vector3(0.035,0.40,0.98),"#91b1ce")
		pane.material_override=glass_material()
		pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		box3(site,Vector3(-0.035,0.83,z),Vector3(0.065,0.055,0.99),"#d9d6c6")
		box3(site,Vector3(-0.035,0.46,z-0.49),Vector3(0.065,0.78,0.065),"#98b0b0")
	for i in range(2):
		var z:float=0.85+float(i)*1.45
		# Add a luminous data display, mounted above the desk and facing the camera.
		box3(site,Vector3(-1.28,0.79,z-0.19),Vector3(0.54,0.30,0.055),"#213b49")
		box3(site,Vector3(-1.28,0.79,z-0.153),Vector3(0.48,0.24,0.02),"#316677")
		for j in range(6):
			var h:float=0.035+float((i+j*3)%5)*0.028
			box3(site,Vector3(-1.47+j*0.075,0.69+h/2,z-0.14),Vector3(0.045,h,0.014),"#75c8ff")
		campus_art.oval(site,Vector3(-0.60,0.65,z+0.18),Vector3(0.11,0.12,0.11),"#d2a674")
	for i in range(3):
		box3(site,Vector3(-1.88,0.41+i*0.20,n-1.9),Vector3(0.16,0.04,0.55),"#b38c55")
		for j in range(4):
			box3(site,Vector3(-1.88,0.49+i*0.20,n-2.10+j*0.12),Vector3(0.14,0.12,0.08),["#c78a62","#4b9298","#d4c676","#628bad"][j])
	# Legacy front glass is skipped when continuous curved glazing is imported.
	if not imported_campus:
		build_legacy_front_glass(n)
	build_loading_details(n)

func build_legacy_front_glass(n:float)->void:
	for i in range(model.size):
		var x:float=float(i)+0.5
		if absf(x-n*0.43)>1.05 and x<n-1.35:
			var panel_glass:=box3(site,Vector3(x,0.53,n+0.105),Vector3(0.91,0.57,0.045),"#91b1ce")
			panel_glass.material_override=glass_material()
			panel_glass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			box3(site,Vector3(x-0.47,0.53,n+0.13),Vector3(0.06,0.66,0.07),"#d4d6cc")
			box3(site,Vector3(x,0.85,n+0.13),Vector3(0.96,0.065,0.10),"#b6c8c8")
func build_loading_details(n:float)->void:
	var loading_x:float=n-0.72
	for slat in range(6):
		box3(site,Vector3(loading_x,0.87+slat*0.047,n+0.16),Vector3(1.22,0.038,0.075),"#6a858a")
	for side in [-1,1]:
		for i in range(6):
			box3(site,Vector3(loading_x+side*0.72,0.16+i*0.17,n+0.23),Vector3(0.075,0.085,0.035),"#e7b658" if i%2==0 else "#283e46")
	# Street curbs and a more complete campus boundary.
	for i in range(model.size+4):
		var x:float=float(i)-1.5
		box3(site,Vector3(x,0.11,n+1.29),Vector3(0.96,0.13,0.14),"#aaa99a")
		box3(site,Vector3(x,0.09,n+3.18),Vector3(0.96,0.13,0.14),"#c3c2ad")
	for i in range(4):
		var z:float=0.8+i*1.4
		box3(site,Vector3(n+1.96,0.10,z),Vector3(0.16,0.12,1.32),"#a3a99d")
	# Small EV charger with a status lamp.
	box3(site,Vector3(n+1.7,0.38,n*0.47-0.5),Vector3(0.20,0.64,0.22),"#cad5cd")
	box3(site,Vector3(n+1.7,0.53,n*0.47-0.375),Vector3(0.14,0.19,0.03),"#214751")
	box3(site,Vector3(n+1.7,0.56,n*0.47-0.352),Vector3(0.09,0.08,0.015),"#75c8ff")

func make_action(b:Button)->void:
	b.add_theme_stylebox_override("normal",gradient_skin("action"))
	b.add_theme_stylebox_override("hover",gradient_skin("action_hover"))
	b.add_theme_color_override("font_color",Color.WHITE)
	b.add_theme_color_override("font_hover_color",Color.WHITE)
	b.add_theme_color_override("font_focus_color",Color.WHITE)

func build_signature_facade(n:float)->void:
	# Modern full-width facade on the non-playable apron. Keep the grid and ray plane intact.
	var entry:float=n*0.43
	var left:float=-2.05
	var right:float=n-1.55
	for i in range(int(n)+2):
		var x:float=left+0.5+i
		if x>right or absf(x-entry)<1.05:
			continue
		box3(site,Vector3(x,0.18,n+0.13),Vector3(0.96,0.27,0.20),"#b3b5b2")
		var g:=box3(site,Vector3(x,0.53,n+0.17),Vector3(0.91,0.65,0.055),"#91b1ce")
		g.material_override=glass_material()
		g.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		box3(site,Vector3(x-0.47,0.55,n+0.18),Vector3(0.075,0.73,0.10),"#556d76")
		box3(site,Vector3(x,0.87,n+0.15),Vector3(0.99,0.09,0.19),"#e0d9c9")
		box3(site,Vector3(x,0.81,n+0.26),Vector3(0.88,0.018,0.025),"#f9c46e")
	# Layered canopy fallback only; new entrance is an independent model.
	if not ResourceLoader.exists("res://assets/baked/prop_entrance.glb"):
		box3(site,Vector3(entry,1.18,n+0.55),Vector3(2.18,0.12,1.05),"#244b59")
		box3(site,Vector3(entry,1.26,n+0.77),Vector3(2.27,0.12,0.59),"#376da8")
		box3(site,Vector3(entry,1.22,n+1.065),Vector3(2.24,0.028,0.025),"#75c8ff")
		for x in [entry-0.98,entry+0.98]:
			box3(site,Vector3(x,0.61,n+0.76),Vector3(0.10,1.16,0.12),"#889fa3")
	# Lounge courtyard and warm reception space.
	box3(site,Vector3(-1.15,0.105,n+0.69),Vector3(1.78,0.07,0.74),"#cfb58b")
	place_asset(site,"plant",Vector3(-1.82,0.13,n+0.83),0.47,true)
	place_asset(site,"plant",Vector3(-0.46,0.13,n+0.83),0.47,true)
	# Building envelope seams, lower sill and contrasting metallic crown.
	for i in range(model.size):
		var x:float=i+0.5
		box3(site,Vector3(x,1.91,-0.19),Vector3(0.97,0.10,0.075),"#bac8c9")
		box3(site,Vector3(x,0.24,-0.12),Vector3(0.96,0.045,0.09),"#798d94")
		box3(site,Vector3(x,1.87,-0.05),Vector3(0.025,0.15,0.31),"#617983")
	# Parking bay geometry and realistic wheel stops.
	for i in range(3):
		var z:float=n*0.5+i*0.90
		box3(site,Vector3(n+1.70,0.09,z+0.36),Vector3(0.19,0.11,0.59),"#a7a99c")
		box3(site,Vector3(n+1.70,0.16,z+0.36),Vector3(0.18,0.015,0.55),"#f5d797")
	# Break up the surrounding plain with hedges, paved rear access and flowering planters.
	box3(site,Vector3(n/2-0.8,-0.04,-2.45),Vector3(n+4.5,0.11,1.25),"#b2bdc4")
	for i in range(int(n)+3):
		var x:float=i-1.6
		box3(site,Vector3(x,0.045,-2.4),Vector3(0.97,0.022,1.08),"#b0b7ab" if i%2==0 else "#a6b0a5")
	for i in range(6):
		var x:float=-2.4+i*(n+3.5)/5.0
		campus_art.flowerbed(site,Vector3(x,0.12,-1.88),i+50)

func toggle_exterior()->void:
	if infrastructure_mode:
		toggle_infrastructure()
	exterior_mode=not exterior_mode
	for section in roof_sections:
		section.visible=exterior_mode
	cancel_placement()
	if is_instance_valid(roof_button):
		hud_caption(roof_button,"Inside" if exterior_mode else "Roof")

# Fixed service annex and switchable roof. Nothing alters the playable floor.
func build_campus_envelope(n:float)->void:
	var wing:=Node3D.new()
	site.add_child(wing)
	var ax:float=n*0.64
	box3(wing,Vector3(ax,0.79,-0.87),Vector3(n*0.68,1.58,1.30),"#a8b6b5")
	box3(wing,Vector3(ax,1.59,-0.87),Vector3(n*0.68+0.14,0.15,1.45),"#334d5c")
	box3(wing,Vector3(ax,1.69,-0.87),Vector3(n*0.68+0.18,0.06,1.48),"#deded0")
	for i in range(maxi(2,floori(n*0.64))):
		var x:float=ax-n*0.30+float(i)*0.91
		box3(wing,Vector3(x,1.14,-1.54),Vector3(0.70,0.42,0.04),"#436975")
		box3(wing,Vector3(x,1.14,-1.568),Vector3(0.62,0.34,0.014),"#7fb2bd")
	for i in range(3):
		var x:float=ax-n*0.21+float(i)*n*0.20
		box3(wing,Vector3(x,1.86,-0.87),Vector3(0.78,0.31,0.83),"#8d9ca0")
		equipment_art.fan(wing,Vector3(x,2.045,-0.87),0.25)
	# Left office roof strip and permanent parapet establish a believable building section.
	box3(wing,Vector3(-2.19,1.96,n*0.50),Vector3(0.24,0.23,n+0.25),"#526b86")
	box3(wing,Vector3(n*0.5-1.0,1.96,-0.09),Vector3(n+2.3,0.23,0.28),"#526b86")
	box3(wing,Vector3(-2.19,2.10,n*0.50),Vector3(0.28,0.05,n+0.30),"#e6ddd0")
	box3(wing,Vector3(n*0.5-1.0,2.10,-0.09),Vector3(n+2.4,0.05,0.33),"#e6ddd0")
	var entry:float=n*0.43
	if not ResourceLoader.exists("res://assets/baked/prop_entrance.glb"):
		box3(wing,Vector3(entry,1.43,n+0.93),Vector3(2.20,0.28,0.14),"#315e92")
		var sign:=Label3D.new()
		sign.text="DATA CENTER"
		sign.font_size=52
		sign.pixel_size=0.005
		sign.modulate=Color("#edfff4")
		wing.add_child(sign)
		sign.position=Vector3(entry,1.43,n+1.015)
	# Solid enclosed exterior mode can be toggled without blocking interior placement.
	var roof:=Node3D.new()
	site.add_child(roof)
	roof_sections.append(roof)
	box3(roof,Vector3(n/2-1.05,2.16,n/2),Vector3(n+2.25,0.20,n+0.30),"#a0acaa")
	box3(roof,Vector3(n/2-1.05,2.29,n/2),Vector3(n+2.05,0.07,n+0.10),"#3d5663")
	for side in [-1,1]:
		box3(roof,Vector3(n/2-1.05,2.36,n/2+side*(n/2+0.13)),Vector3(n+2.28,0.22,0.16),"#d6d9d1")
		box3(roof,Vector3(n/2-1.05+side*(n+2.12)/2,2.36,n/2),Vector3(0.16,0.22,n+0.30),"#d6d9d1")
	for x in range(model.size):
		for z in range(model.size):
			if z%3==0:
				box3(roof,Vector3(x+0.5,2.345,z+0.5),Vector3(0.94,0.025,0.94),"#4d6571")
	for i in range(4):
		var x:float=0.6+i*(n-1.2)/3.0
		box3(roof,Vector3(x,2.52,0.83),Vector3(0.92,0.31,0.90),"#a5b4b8")
		equipment_art.fan(roof,Vector3(x,2.70,0.83),0.32)
	for i in range(model.size):
		var x:float=i+0.5
		if absf(x-entry)>1.0:
			var g:=box3(roof,Vector3(x,1.46,n+0.07),Vector3(0.91,1.16,0.06),"#91b1ce")
			g.material_override=glass_material()
			box3(roof,Vector3(x-0.47,1.46,n+0.09),Vector3(0.07,1.25,0.10),"#526d79")
		var z:float=i+0.5
		var side_glass:=box3(roof,Vector3(n+0.04,1.06,z),Vector3(0.065,1.96,0.92),"#91b1ce")
		side_glass.material_override=glass_material()
		box3(roof,Vector3(n+0.09,1.06,z-0.47),Vector3(0.10,2.07,0.07),"#687e85")
	roof.visible=exterior_mode

func build_placement_panel()->void:
	var v:=panel(game_hud)
	placement_panel=v.get_parent()
	placement_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	placement_panel.offset_left=-360
	placement_panel.offset_right=360
	placement_panel.offset_top=-286
	placement_panel.offset_bottom=-176
	var row:=HBoxContainer.new()
	v.add_child(row)
	placement_label=label("",20,GOLD)
	placement_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	row.add_child(placement_label)
	row.add_child(button("Cancel",cancel_placement))
	v.add_child(label("Left click to place · Right click / Esc to cancel",16,MINT))
	placement_panel.hide()

func update_placement_panel()->void:
	if not is_instance_valid(placement_panel):
		return
	placement_panel.visible=selected>=0 and not exterior_mode and not is_instance_valid(modal)
	if selected>=0:
		var item:Dictionary=Business.ITEMS[selected]
		placement_label.text="%s · $%d per unit" % [item.name,item.cost]

func start_placement_preview()->void:
	if infrastructure_mode:
		toggle_infrastructure()
	if is_instance_valid(placement_ghost):
		placement_ghost.queue_free()
	placement_ghost=equipment_art.build(self,selected,1)
	placement_ghost.hide()
	update_placement_panel()

func move_placement_preview(cell:Vector2i)->void:
	var valid:bool=model.valid(cell) and not model.devices.has(cell) and model.cash>=int(Business.ITEMS[selected].cost)
	cursor.visible=valid
	cursor.position=Vector3(cell.x+0.5,0.14,cell.y+0.5)
	if is_instance_valid(placement_ghost):
		placement_ghost.visible=valid
		placement_ghost.position=Vector3(cell.x+0.5,0.12,cell.y+0.5)
	update_placement_panel()
	if not valid:
		placement_label.text+=" · unavailable"

func cancel_placement()->void:
	selected=-1
	cursor.hide()
	if is_instance_valid(placement_ghost):
		placement_ghost.queue_free()
		placement_ghost=null
	update_placement_panel()

func toggle_lighting()->void:
	dusk_mode=not dusk_mode
	apply_lighting(dusk_mode)
	if is_instance_valid(lighting_button):
		lighting_button.text="Lighting: dusk" if dusk_mode else "Lighting: daylight"

func apply_lighting(dusk:bool)->void:
	if not is_instance_valid(campus_env):
		return
	campus_env.background_color=Color("#707b88") if dusk else Color("#d4ddd6")
	campus_env.ambient_light_color=Color("#b5b4ca") if dusk else Color("#f4e8d8")
	campus_env.ambient_light_energy=0.30 if dusk else 0.44
	sun.rotation_degrees=Vector3(-24,-65,0) if dusk else Vector3(-43,-47,0)
	sun.light_color=Color("#ffc58c") if dusk else Color("#fff0d6")
	sun.light_energy=0.60 if dusk else 0.63
	fill_sun.light_color=Color("#a8b9d2") if dusk else Color("#d4e0e5")
	fill_sun.light_energy=0.14 if dusk else 0.22
	for light in campus_lamps:
		if is_instance_valid(light):
			light.light_energy=0.9 if dusk else 0.18
	if is_instance_valid(city_windows):
		city_windows.emission_energy_multiplier=0.7 if dusk else 0.06

# A continuous city district, with instanced glazing and road markings instead of a blank lawn.
func build_city_district(n:float)->void:
	var district:=Node3D.new()
	district.name="CityDistrict"
	site.add_child(district)
	box3(district,Vector3(n/2,-0.12,-8.15),Vector3(n+34,0.17,8.9),"#bac3cc")
	box3(district,Vector3(-8.4,-0.12,n/2),Vector3(8.9,0.17,n+20),"#bac3cc")
	box3(district,Vector3(n/2,-0.02,-4.30),Vector3(n+34,0.08,2.15),"#626a81")
	box3(district,Vector3(-5.0,-0.018,n/2),Vector3(2.15,0.08,n+22),"#626a81")
	for i in range(int(n)+25):
		var x:float=i-12.0
		box3(district,Vector3(x,0.031,-4.30),Vector3(0.52,0.018,0.04),"#e8d4a4")
		if i%2==0:
			box3(district,Vector3(-5.0,0.034,x),Vector3(0.04,0.018,0.52),"#e8d4a4")
	for j in range(2):
		var z:float=-5.68-j*0.03
		for i in range(int(n)+18):
			box3(district,Vector3(i-8.0,0.022,z),Vector3(0.98,0.055,0.28),"#c4c9bd")
	# Taller skyline blocks behind the existing trees and lower imported structures.
	var windows:Array[Transform3D]=[]
	for i in range(9):
		var w:float=2.4+float(i%3)*0.43
		var h:float=2.7+float((i*7)%5)*0.76
		var x:float=-12.0+float(i)*4.0
		var z:float=-10.7-float(i%2)*2.1
		add_city_building(district,Vector3(x,0,z),Vector3(w,h,2.6),i,windows)
	for i in range(4):
		var z:float=-1.1+float(i)*4.0
		add_city_building(district,Vector3(-9.1,0,z),Vector3(2.7,2.7+float(i%3)*0.8,2.5),i+9,windows)
	# One draw call for each facade orientation; instanced windows remain in world space.
	var multimesh:=MultiMesh.new()
	multimesh.transform_format=MultiMesh.TRANSFORM_3D
	var mesh:=BoxMesh.new()
	mesh.size=Vector3(0.38,0.31,0.045)
	multimesh.mesh=mesh
	multimesh.instance_count=windows.size()
	for i in range(windows.size()):
		multimesh.set_instance_transform(i,windows[i])
	var glazing:=MultiMeshInstance3D.new()
	glazing.multimesh=multimesh
	city_windows=StandardMaterial3D.new()
	city_windows.albedo_color=Color("#406b83")
	city_windows.roughness=0.27
	city_windows.emission_enabled=true
	city_windows.emission=Color("#f4bd78")
	glazing.material_override=city_windows
	glazing.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	district.add_child(glazing)
	for i in range(4):
		place_asset(district,"car",Vector3(-3.1+i*3.7,0.06,-4.76),1.16,false,PI/2)
	# A raised pedestrian park connects the service annex and street.
	for i in range(3):
		var x:float=-2.0+i*(n+4)/2.0
		box3(district,Vector3(x,0.09,-3.25),Vector3(1.7,0.18,0.78),"#bec9bd")
		box3(district,Vector3(x,0.19,-3.25),Vector3(1.52,0.06,0.62),"#74946d")
		campus_art.flowerbed(district,Vector3(x,0.23,-3.25),80+i)
		for j in range(2):
			box3(district,Vector3(x-0.45+j*0.9,0.25,-3.72),Vector3(0.10,0.48,0.12),"#58656a")
		box3(district,Vector3(x,0.49,-3.72),Vector3(1.18,0.09,0.27),"#b68a5b")

func add_city_building(parent:Node3D,p:Vector3,d:Vector3,index:int,windows:Array[Transform3D])->void:
	var colors:Array[String]=["#b1c1c7","#859aa5","#a4a7a0","#7f98a7"]
	box3(parent,p+Vector3(0,d.y/2,0),d,colors[index%4])
	box3(parent,p+Vector3(0,d.y+0.08,0),Vector3(d.x+0.14,0.16,d.z+0.14),"#607985")
	box3(parent,p+Vector3(0,d.y+0.27,0),Vector3(d.x*0.55,0.30,d.z*0.50),"#a0b0b5")
	box3(parent,p+Vector3(0,0.10,0),Vector3(d.x+0.20,0.20,d.z+0.20),"#a69f90")
	box3(parent,p+Vector3(0,0.49,d.z/2+0.07),Vector3(d.x*0.65,0.74,0.12),"#435b5c")
	box3(parent,p+Vector3(0,0.96,d.z/2+0.16),Vector3(d.x*0.77,0.12,0.43),"#d0c5ad")
	for side in [-1,1]:
		box3(parent,p+Vector3(side*(d.x/2-0.10),d.y/2,d.z/2+0.048),Vector3(0.13,d.y,0.11),"#d0c5ad")
		box3(parent,p+Vector3(d.x/2+0.048,d.y/2,side*(d.z/2-0.10)),Vector3(0.11,d.y,0.13),"#d0c5ad")
	for j in range(1,floori(d.y/0.60)):
		var ledge_y:float=j*0.60+0.24
		box3(parent,p+Vector3(0,ledge_y,d.z/2+0.032),Vector3(d.x,0.045,0.11),"#c5c0b1")
		box3(parent,p+Vector3(d.x/2+0.032,ledge_y,0),Vector3(0.11,0.045,d.z),"#c5c0b1")
	for j in range(2):
		box3(parent,p+Vector3((j-0.5)*0.67,d.y+0.21,-d.z*0.28),Vector3(0.48,0.26,0.49),"#798b8a")
		cylinder3(parent,p+Vector3((j-0.5)*0.67,d.y+0.35,-d.z*0.28),0.15,0.04,"#465757")
	for floor in range(floori((d.y-0.3)/0.60)):
		var y:float=0.58+floor*0.60
		for col in range(maxi(1,floori((d.x-0.2)/0.55))):
			var x:float=-d.x/2+0.32+col*0.55
			windows.append(Transform3D(Basis.IDENTITY,p+Vector3(x,y,d.z/2+0.026)))
		for col in range(maxi(1,floori((d.z-0.2)/0.55))):
			var z:float=-d.z/2+0.32+col*0.55
			windows.append(Transform3D(Basis(Vector3.UP,PI/2),p+Vector3(d.x/2+0.026,y,z)))

# Fixed architectural detail only; these fixtures do not add purchased capacity.
func build_operations_suite(n:float)->void:
	# Separate the existing office from the break room without entering buildable cells.
	var z:float=n-2.15
	box3(site,Vector3(-1.13,0.17,z),Vector3(1.94,0.12,0.10),"#627982")
	for x in [-1.93,-1.18,-0.36]:
		box3(site,Vector3(x,0.77,z),Vector3(0.07,1.28,0.085),"#536a76")
	var screen:=box3(site,Vector3(-1.51,0.75,z),Vector3(0.76,1.02,0.045),"#91b1ce")
	screen.material_override=glass_material()
	screen.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	box3(site,Vector3(-1.13,1.43,z),Vector3(1.94,0.11,0.12),"#a6b9bc")
	# NOC video wall, with separate service panels and readable in-world signage.
	box3(site,Vector3(-1.15,1.29,0.16),Vector3(1.77,0.86,0.13),"#243b49")
	for i in range(3):
		for j in range(2):
			var p:=Vector3(-1.70+i*0.55,1.07+j*0.40,0.242)
			box3(site,p,Vector3(0.51,0.34,0.025),"#193844")
			for k in range(5):
				var h:float=0.04+float((i*3+j+k*7)%6)*0.035
				box3(site,p+Vector3(-0.19+k*0.085,-0.12+h/2,0.018),Vector3(0.052,h,0.012),"#6bafff" if i!=1 else "#709de9")
	room_sign("NETWORK OPERATIONS",Vector3(-1.15,1.82,0.25),0.0034)
	room_sign("STAFF LOUNGE",Vector3(-1.10,1.56,z+0.10),0.0032)
	# Visible mechanical plant outside the main hall, with pumps, ventilation and distribution cabinets.
	var ax:float=n*0.64
	var z2:float=-2.45
	box3(site,Vector3(ax,-0.005,z2),Vector3(n*0.70,0.16,1.10),"#acb8b5")
	for i in range(3):
		var x:float=ax-n*0.21+i*n*0.20
		var unit:=equipment_art.build(site,14 if i!=1 else 12,1)
		unit.scale=Vector3(0.82,0.82,0.82)
		unit.position=Vector3(x,0.09,z2)
		box3(site,Vector3(x,0.12,z2),Vector3(0.85,0.06,0.94),"#627580")
	for j in range(2):
		var pipe:=cylinder3(site,Vector3(ax,0.28+j*0.16,z2-0.49),0.055,n*0.67,"#5c9dc8" if j==0 else "#d5aa51")
		pipe.rotation.z=PI/2
		for i in range(3):
			var x:float=ax-n*0.21+i*n*0.20
			var branch:=cylinder3(site,Vector3(x,0.28+j*0.16,z2-0.27),0.04,0.48,"#5c9dc8" if j==0 else "#d5aa51")
			branch.rotation.x=PI/2
	room_sign("MECHANICAL PLANT",Vector3(ax,1.40,z2-0.65),0.004)
	# Permanent cable trays along the aisle edge, below the raised floor.
	for z0 in range(model.size):
		if z0%3==2:
			for i in range(model.size):
				box3(site,Vector3(i+0.5,0.116,z0+0.92),Vector3(0.94,0.018,0.045),"#b59148")
				box3(site,Vector3(i+0.5,0.116,z0+0.84),Vector3(0.94,0.018,0.035),"#5c9dc8")

func room_sign(value:String,at:Vector3,scale_px:float)->void:
	var sign:=Label3D.new()
	sign.text=value
	sign.font_size=44
	sign.pixel_size=scale_px
	sign.modulate=Color("#d9fff4")
	sign.outline_size=5
	sign.outline_modulate=Color("#243b49")
	site.add_child(sign)
	sign.position=at

func build_infrastructure_legend()->void:
	var v:=panel(game_hud)
	infrastructure_legend=v.get_parent()
	infrastructure_legend.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	infrastructure_legend.offset_left=70
	infrastructure_legend.offset_top=-270
	infrastructure_legend.offset_right=450
	infrastructure_legend.offset_bottom=-126
	v.add_child(label("INFRASTRUCTURE MAP",20,GOLD))
	var legend:=HBoxContainer.new()
	v.add_child(legend)
	legend.add_child(label("● Compute",16,Color("#2367c9")))
	legend.add_child(label("● Network",16,Color("#25599d")))
	legend.add_child(label("● Power",16,Color("#b86b20")))
	legend.add_child(label("● Cooling",16,Color("#327eac")))
	v.add_child(label("Purchased equipment only · I to close",15,MINT))
	infrastructure_legend.hide()

func toggle_infrastructure()->void:
	if exterior_mode:
		toggle_exterior()
	infrastructure_mode=not infrastructure_mode
	refresh_infrastructure_layer()

func refresh_infrastructure_layer()->void:
	if is_instance_valid(infrastructure_layer):
		infrastructure_layer.queue_free()
	infrastructure_layer=Node3D.new()
	add_child(infrastructure_layer)
	infrastructure_layer.visible=infrastructure_mode
	if is_instance_valid(infrastructure_legend):
		infrastructure_legend.visible=infrastructure_mode
	if not infrastructure_mode:
		return
	var palette:Array[String]=["#8ae4ce","#8ae4ce","#8dbfff","#c2e7ff","#ffd078","#8ae4ce"]
	for cell in model.devices:
		var item:Dictionary=model.devices[cell]
		var family:int=PremiumEquipment.FAMILY[int(item.kind)]
		var color:String=palette[family]
		var y:float=0.135
		var x:float=cell.x+0.5
		var z:float=cell.y+0.5
		for side in [-1,1]:
			box3(infrastructure_layer,Vector3(x+side*0.46,y,z),Vector3(0.055,0.028,0.94),color)
			box3(infrastructure_layer,Vector3(x,y,z+side*0.46),Vector3(0.94,0.028,0.055),color)
		var marker:=Label3D.new()
		marker.text=["CPU","DB","NET","COOL","PWR","SEC"][family]
		marker.font_size=42
		marker.pixel_size=0.0038
		marker.modulate=Color(color)
		marker.outline_size=8
		marker.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		infrastructure_layer.add_child(marker)
		marker.position=Vector3(x,2.03 if family in [0,1,2,5] else 1.16,z)
