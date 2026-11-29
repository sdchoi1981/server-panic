extends Node3D
const Business=preload("res://business.gd")
var model=Business.new()
var site:Node3D
var props:Node3D
var workers:Node3D
var camera:Camera3D
var ui:Control
var overlay:Control
var top:Label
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
var materials:Dictionary={}
const TEAL=Color("#123e43")
const MINT=Color("#8ee8c1")
const GOLD=Color("#ffda80")
const CREAM=Color("#fff1d4")
func _ready()->void:
	setup_world()
	setup_ui()
	show_title()
	if OS.get_cmdline_user_args().has("--capture-reboot"):
		capture_reboot.call_deferred()

func mat(hex:String)->StandardMaterial3D:
	if not materials.has(hex):
		var m:=StandardMaterial3D.new()
		m.albedo_color=Color(hex)
		m.roughness=0.72
		materials[hex]=m
	return materials[hex]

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
	mesh.radial_segments=12
	mesh.rings=6
	node.mesh=mesh
	node.material_override=mat(color)
	parent.add_child(node)
	node.position=pos
	return node

func setup_world()->void:
	var environment:=WorldEnvironment.new()
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("#a8d7bd")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("#fff0d5")
	env.ambient_light_energy=0.65
	environment.environment=env
	add_child(environment)
	var sun:=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-55,-35,0)
	sun.light_color=Color("#fff0c8")
	sun.light_energy=1.3
	sun.shadow_enabled=true
	add_child(sun)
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
	box3(parent,Vector3(x,0.45,z),Vector3(0.16,0.9,0.16),"#795a3a")
	for i in range(3):
		sphere3(parent,Vector3(x+sin(float(i)*2.4)*0.23,1.0+0.16*i,z+cos(float(i)*2.4)*0.23),0.47,"#5b9956" if i%2==0 else "#83b95d")

func plant(parent:Node3D,x:float,z:float)->void:
	box3(parent,Vector3(x,0.16,z),Vector3(0.28,0.32,0.28),"#dfb979")
	for i in range(4):
		sphere3(parent,Vector3(x+sin(float(i)*1.6)*0.12,0.42,z+cos(float(i)*1.6)*0.12),0.16,"#52995d")

func rebuild_site()->void:
	clear_node(site)
	var n:float=float(model.size)
	var length:float=n+5.0
	box3(site,Vector3(n/2,-0.27,n/2),Vector3(length+5,0.35,length+5),"#80af72")
	box3(site,Vector3(n/2,-0.03,n/2),Vector3(n+0.32,0.16,n+0.32),"#a8afb2")
	for x in range(model.size):
		for z in range(model.size):
			var tile_color:String="#c3d6d5" if z%3==2 else ("#e7e0d2" if (x+z)%2==0 else "#dcd7c9")
			box3(site,Vector3(x+0.5,0.055,z+0.5),Vector3(0.986,0.09,0.986),tile_color)
	# Cutaway walls: back and left, transparent glazing between pale structural pillars.
	for i in range(model.size):
		for side in range(2):
			var p:Vector3=Vector3(i+0.5,0.6,0) if side==0 else Vector3(0,0.6,i+0.5)
			var dims:Vector3=Vector3(1.0,1.2,0.13) if side==0 else Vector3(0.13,1.2,1.0)
			box3(site,p,dims,"#e9e1cf")
			var pane:Vector3=Vector3(0.84,0.65,0.15) if side==0 else Vector3(0.15,0.65,0.84)
			box3(site,p+Vector3(0,0.12,0),pane,"#82c3cc")
			box3(site,p+Vector3(0,0.66,0),Vector3(dims.x,0.15,dims.z),"#faf0d9")
	# Adjacent office and lounge are real geometry; equipment hall remains editable.
	box3(site,Vector3(-1.1,0.04,n*0.5),Vector3(2.1,0.15,n),"#e9cf9f")
	for i in range(2):
		var z:float=0.8+float(i)*1.45
		box3(site,Vector3(-1.08,0.43,z),Vector3(1.15,0.12,0.6),"#c89558")
		for x in [-1.5,-0.65]:
			box3(site,Vector3(x,0.24,z),Vector3(0.1,0.45,0.45),"#42616a")
		box3(site,Vector3(-1.08,0.7,z-0.12),Vector3(0.62,0.36,0.08),"#263b45")
		box3(site,Vector3(-1.08,0.71,z-0.067),Vector3(0.54,0.28,0.025),"#44c5bc")
		box3(site,Vector3(-1.08,0.25,z+0.6),Vector3(0.45,0.3,0.45),"#3d6e76")
	var lounge:float=n-1.1
	box3(site,Vector3(-1.38,0.2,lounge),Vector3(1.0,0.4,0.68),"#dca04f")
	box3(site,Vector3(-1.38,0.46,lounge-0.25),Vector3(1.0,0.5,0.17),"#e4b361")
	box3(site,Vector3(-0.65,0.25,lounge+0.55),Vector3(0.62,0.5,0.46),"#bf915d")
	plant(site,-1.7,n-0.25)
	plant(site,-1.8,0.2)
	# Glass entrance canopy and loading bay.
	box3(site,Vector3(n*0.5,0.02,n+0.55),Vector3(n+4.1,0.12,1.0),"#e7d9bf")
	box3(site,Vector3(n*0.43,1.15,n+0.27),Vector3(2.0,0.17,0.65),"#247e82")
	for x in [n*0.43-0.9,n*0.43+0.9]:
		box3(site,Vector3(x,0.57,n+0.27),Vector3(0.12,1.15,0.12),"#e9dfca")
	box3(site,Vector3(n*0.5,0.005,n+2.2),Vector3(n+5.4,0.06,1.9),"#525d65")
	for i in range(int(n)+3):
		box3(site,Vector3(i-1.0,0.044,n+2.2),Vector3(0.48,0.012,0.045),"#f6de8b")
	box3(site,Vector3(n+1.0,0.015,n*0.55),Vector3(1.9,0.07,n+1),"#68737a")
	for i in range(3):
		box3(site,Vector3(n+1.0,0.06,n*0.5+float(i)*0.9),Vector3(1.5,0.015,0.035),"#f4f0db")
	# Delivery truck and parked vehicle.
	box3(site,Vector3(n+0.9,0.45,n-0.3),Vector3(0.72,0.75,1.25),"#faf4dd")
	box3(site,Vector3(n+0.9,0.36,n+0.63),Vector3(0.7,0.55,0.65),"#398f91")
	box3(site,Vector3(n+0.9,0.49,n+0.95),Vector3(0.56,0.26,0.025),"#95d7de")
	for x in [n+0.57,n+1.23]:
		for z in [n-0.65,n+0.61]:
			sphere3(site,Vector3(x,0.15,z),0.15,"#27323a")
	for i in range(5):
		tree_at(site,-2.7,float(i)*n/4.0)
		tree_at(site,float(i)*n/4.0,-1.3)
	for i in range(model.size):
		if i%2==0:
			plant(site,float(i)+0.3,n+0.9)
	camera.size=n*1.62+5.2
	camera.position=Vector3(n*0.5+12,15,n*0.5+15)
	camera.look_at(Vector3(n*0.5-0.6,0,n*0.5+0.45))
	rebuild_devices()

func rebuild_devices()->void:
	clear_node(props)
	for cell in model.devices:
		var item:Dictionary=model.devices[cell]
		var kind:int=int(item.kind)
		var x:float=cell.x+0.5
		var z:float=cell.y+0.5
		var tint:String="#"+str(Business.ITEMS[kind].color)
		box3(props,Vector3(x,0.10,z),Vector3(0.86,0.07,0.88),"#81989a")
		if kind in [0,1,2,5]:
			box3(props,Vector3(x,0.93,z),Vector3(0.67,1.65,0.67),"#283d49")
			box3(props,Vector3(x,1.76,z),Vector3(0.72,0.08,0.73),"#768b96")
			for i in range(8):
				box3(props,Vector3(x,0.31+0.18*i,z+0.347),Vector3(0.56,0.125,0.045),"#142b38")
				box3(props,Vector3(x-0.08,0.31+0.18*i,z+0.373),Vector3(0.31,0.032,0.022),tint)
				box3(props,Vector3(x+0.21,0.31+0.18*i,z+0.373),Vector3(0.04,0.04,0.025),"#95f6bf")
		else:
			box3(props,Vector3(x,0.54,z),Vector3(0.78,0.84,0.78),"#d3d9d6")
			box3(props,Vector3(x,0.99,z),Vector3(0.6,0.055,0.6),"#46606a")
			for i in range(5):
				box3(props,Vector3(x,0.99,z-0.22+i*0.11),Vector3(0.54,0.07,0.035),"#a2b5b8")
			box3(props,Vector3(x,0.54,z+0.405),Vector3(0.29,0.29,0.04),tint)
		for level in range(int(item.level)-1):
			box3(props,Vector3(x-0.24+level*0.14,1.85 if kind in [0,1,2,5] else 1.06,z),Vector3(0.095,0.06,0.1),"#f5cc69")
	rebuild_workers()

func rebuild_workers()->void:
	clear_node(workers)
	staff_nodes.clear()
	for i in range(model.staff):
		var person:=Node3D.new()
		workers.add_child(person)
		box3(person,Vector3(0,0.32,0),Vector3(0.22,0.32,0.16),"#357b87")
		sphere3(person,Vector3(0,0.57,0),0.14,"#e8b583")
		sphere3(person,Vector3(0,0.65,0),0.145,"#f0c34f")
		for x in [-0.075,0.075]:
			box3(person,Vector3(x,0.12,0),Vector3(0.09,0.21,0.11),"#314b5b")
		staff_nodes.append(person)

func style(fill:Color,edge:Color)->StyleBoxFlat:
	var s:=StyleBoxFlat.new()
	s.bg_color=fill
	s.border_color=edge
	s.set_border_width_all(2)
	s.set_corner_radius_all(14)
	s.set_content_margin_all(10)
	s.shadow_color=Color("#10282c55")
	s.shadow_size=5
	s.shadow_offset=Vector2(0,3)
	return s
func label(text:String,px:int=20,tint:Color=CREAM)->Label:
	var l:=Label.new()
	l.text=text
	l.add_theme_font_size_override("font_size",px)
	l.add_theme_color_override("font_color",tint)
	return l
func button(text:String,cb:Callable,primary:bool=false)->Button:
	var b:=Button.new()
	b.text=text
	b.custom_minimum_size.y=48
	b.add_theme_font_size_override("font_size",20)
	b.add_theme_stylebox_override("normal",style(Color("#e4bc57") if primary else Color("#195e62"),Color("#ffe3a0") if primary else Color("#76d1c0")))
	b.add_theme_stylebox_override("hover",style(Color("#f6d77b") if primary else Color("#267c77"),MINT))
	b.add_theme_color_override("font_color",Color("#163d41") if primary else CREAM)
	b.pressed.connect(cb)
	return b
func panel(parent:Control)->VBoxContainer:
	var p:=PanelContainer.new()
	p.add_theme_stylebox_override("panel",style(TEAL,Color("#72bfb4")))
	parent.add_child(p)
	var v:=VBoxContainer.new()
	v.add_theme_constant_override("separation",10)
	p.add_child(v)
	return v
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
	var header:=panel(game_hud)
	var hp:PanelContainer=header.get_parent()
	hp.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	hp.offset_left=12
	hp.offset_right=-12
	hp.offset_top=10
	hp.offset_bottom=88
	var row:=HBoxContainer.new()
	header.add_child(row)
	row.add_child(label("DATA CENTER  TYCOON",24,GOLD))
	top=label("",22)
	top.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	top.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(top)
	row.add_child(button("Ⅱ / ▶",func():running=not running;refresh()))
	row.add_child(button("Next day",advance_day))
	row.add_child(button("×3",func():speed=3.0 if speed==1 else 1.0))
	var right:=panel(game_hud)
	var rp:PanelContainer=right.get_parent()
	rp.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	rp.offset_left=-338
	rp.offset_right=-14
	rp.offset_top=105
	right.add_child(label("GETTING STARTED",22,GOLD))
	goals=label("",20)
	goals.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	right.add_child(goals)
	right.add_child(HSeparator.new())
	right.add_child(label("CUSTOMER ORDER",21,GOLD))
	order=label("",20)
	order.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	right.add_child(order)
	action_button=button("Prepare order",next_action,true)
	right.add_child(action_button)
	var nav:=panel(game_hud)
	var np:PanelContainer=nav.get_parent()
	np.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	np.offset_left=50
	np.offset_right=-50
	np.offset_top=-86
	np.offset_bottom=-12
	var links:=HBoxContainer.new()
	nav.add_child(links)
	for title in ["Equipment","Rooms","Staff","Clients","Upgrade","Expand"]:
		var key:String=title
		var b:=button(title,func():open_menu(key))
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		links.add_child(b)
	overlay=Control.new()
	ui.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE
	refresh()

func refresh()->void:
	top.text="Lv.%d   |   $%s   |   %+d/day   |   %.0f rep   |   Day %03d" % [model.rank,str(model.cash),model.profit,model.reputation,model.day]
	goals.text="✓  Open your office\n%s  Install core equipment\n%s  Sign first customer\n%s  Hire an employee\n\nCapacity  %d / %d\nPower  %.1f / %.1f kW\nCooling  %.1f / %.1f kW" % ["✓" if model.capacity()>0 else "○","✓" if not model.clients.is_empty() else "○","✓" if model.staff>0 else "○",model.demand(),model.capacity(),model.power()/1000.0,model.supply()/1000.0,model.heat()/1000.0,model.cooling()/1000.0]
	var idx:int=next_client()
	if idx>=0:
		var c:Dictionary=Business.CLIENTS[idx]
		order.text="%s\n%s\n\nCapacity needed: %d\nDaily revenue: $%d\nSigning bonus: $%d" % [c.name,c.industry,c.load,c.fee,c.bonus]
		action_button.text="Accept order" if model.capacity()>=model.demand()+int(c.load) else "Prepare equipment"
	else:
		order.text="All launch customers signed.\nGrow your company!"
		action_button.text="Company growth"
func next_client()->int:
	for i in range(Business.CLIENTS.size()):
		if not i in model.clients:
			return i
	return -1
func next_action()->void:
	var idx:int=next_client()
	if idx<0:
		open_menu("Expand")
	elif model.accept(idx):
		refresh()
	else:
		open_menu("Equipment")

func close_menu()->void:
	if is_instance_valid(modal):
		modal.queue_free()
		modal=null

func open_menu(key:String)->void:
	close_menu()
	selected=-1
	cursor.hide()
	ui.move_child(overlay,ui.get_child_count()-1)
	var v:=panel(overlay)
	modal=v.get_parent()
	modal.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	modal.offset_left=-510
	modal.offset_right=510
	modal.offset_top=-300
	modal.offset_bottom=300
	var h:=HBoxContainer.new()
	v.add_child(h)
	var heading:=label(key.to_upper(),30,GOLD)
	heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	h.add_child(heading)
	h.add_child(button("×",close_menu))
	match key:
		"Settings":
			v.add_child(label("Display settings",26,GOLD))
			v.add_child(button("Toggle fullscreen",func():
				get_window().mode=Window.MODE_WINDOWED if get_window().mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN))
		"Equipment":
			var grid:=GridContainer.new()
			grid.columns=3
			grid.add_theme_constant_override("h_separation",12)
			grid.add_theme_constant_override("v_separation",12)
			v.add_child(grid)
			for i in range(Business.ITEMS.size()):
				var idx:int=i
				var data:Dictionary=Business.ITEMS[i]
				var card:=panel(grid)
				card.custom_minimum_size.x=300
				card.add_child(label(str(data.name),24,GOLD))
				card.add_child(label(str(data.desc),17))
				card.add_child(label("$%d  ·  $%d/day" % [data.cost,data.upkeep],19,MINT))
				var b:=button("Buy & place",func():selected=idx;close_menu(),true)
				b.disabled=model.cash<int(data.cost)
				card.add_child(b)
		"Clients":
			for i in range(Business.CLIENTS.size()):
				var idx:int=i
				var data:Dictionary=Business.CLIENTS[i]
				var card:=panel(v)
				card.add_child(label("%s  ·  %s" % [data.name,data.industry],23,GOLD))
				card.add_child(label("Demand %d   |   Revenue $%d/day   |   Bonus $%d" % [data.load,data.fee,data.bonus],20))
				var b:=button("Signed" if i in model.clients else "Accept order",func():model.accept(idx);refresh();open_menu("Clients"),true)
				b.disabled=i in model.clients or model.capacity()<model.demand()+int(data.load)
				card.add_child(b)
		"Staff":
			v.add_child(label("Your team  %d / 8" % model.staff,30))
			v.add_child(label("Operations technicians maintain your facility.",22))
			v.add_child(button("Hire technician  $600",func():model.hire();rebuild_workers();refresh();open_menu("Staff"),true))
		"Rooms":
			v.add_child(label("Office  ·  Break room  ·  Server hall",27))
			v.add_child(label("The independent prototype includes built-in office and lounge spaces."))
		"Upgrade":
			v.add_child(label("Select installed equipment in the world to upgrade it.",24))
			if model.devices.has(inspected):
				var item:Dictionary=model.devices[inspected]
				v.add_child(label("%s  Lv.%d / 5" % [Business.ITEMS[int(item.kind)].name,item.level],27,GOLD))
				v.add_child(button("Upgrade  $%d" % Business.ITEMS[int(item.kind)].cost,func():model.upgrade(inspected);rebuild_devices();refresh();open_menu("Upgrade"),true))
		"Expand":
			v.add_child(label("STARTUP   →   REGIONAL   →   ENTERPRISE   →   CLOUD   →   GLOBAL",22,GOLD))
			v.add_child(label("Company Lv.%d  ·  %d×%d facility" % [model.rank,model.size,model.size],27))
			v.add_child(label("Next promotion: facility %d×%d, %d clients, %d staff" % [mini(12,6+model.rank*2),mini(model.rank,3),model.rank],20))
			v.add_child(button("Expand facility  $3,500",func():
				if model.expand():
					rebuild_site()
				refresh()
				open_menu("Expand"),true))
			v.add_child(button("Claim promotion",func():model.promote();refresh();open_menu("Expand"),true))
func advance_day()->void:
	if model.cash>=0:
		model.advance()
		refresh()
func show_title()->void:
	game_hud.hide()
	populate_showcase()
	title_screen=Control.new()
	ui.add_child(title_screen)
	title_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title_screen.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var v:=panel(title_screen)
	var p:PanelContainer=v.get_parent()
	p.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	p.offset_left=65
	p.offset_right=505
	p.offset_top=-220
	p.offset_bottom=220
	v.add_child(label("DATA CENTER",38))
	v.add_child(label("TYCOON",62,GOLD))
	v.add_child(label("Build your company. Grow your empire.",20,MINT))
	v.add_child(button("New Game",start_new,true))
	var cont:=button("Continue",start_new)
	cont.disabled=true
	v.add_child(cont)
	v.add_child(button("Settings",func():open_menu("Settings")))
	v.add_child(button("Exit",func():get_tree().quit()))
func _process(delta:float)->void:
	phase+=delta
	for i in range(staff_nodes.size()):
		var p:Node3D=staff_nodes[i]
		p.position=Vector3(0.5+fposmod(phase*0.65+i*1.8,float(model.size)-1.0),0.09,2.5+3.0*(i%maxi(1,floori(float(model.size)/3.0))))
	if running and not is_instance_valid(title_screen):
		timer+=delta*speed
		if timer>=10.0:
			timer=0
			advance_day()
func cell_at(pos:Vector2)->Vector2i:
	var origin:Vector3=camera.project_ray_origin(pos)
	var direction:Vector3=camera.project_ray_normal(pos)
	var hit:Variant=Plane(Vector3.UP,0.10).intersects_ray(origin,direction)
	if hit==null:
		return Vector2i(-1,-1)
	return Vector2i(floori(hit.x),floori(hit.z))
func _unhandled_input(event:InputEvent)->void:
	if is_instance_valid(title_screen) or is_instance_valid(modal):
		return
	if event is InputEventMouseMotion and selected>=0:
		var cell:Vector2i=cell_at(event.position)
		cursor.visible=model.valid(cell) and not model.devices.has(cell)
		cursor.position=Vector3(cell.x+0.5,0.14,cell.y+0.5)
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_RIGHT:
			selected=-1
			cursor.hide()
		elif event.button_index==MOUSE_BUTTON_LEFT:
			var cell:Vector2i=cell_at(event.position)
			if selected>=0 and model.place(selected,cell):
				rebuild_devices()
				refresh()
			elif selected<0 and model.devices.has(cell):
				inspected=cell
				open_menu("Upgrade")
		elif event.button_index==MOUSE_BUTTON_WHEEL_UP:
			camera.size=maxf(6,camera.size*0.9)
		elif event.button_index==MOUSE_BUTTON_WHEEL_DOWN:
			camera.size=minf(35,camera.size*1.1)

func start_new()->void:
	if is_instance_valid(title_screen):
		title_screen.queue_free()
		title_screen=null
	close_menu()
	model=Business.new()
	rebuild_site()
	game_hud.show()
	refresh()

# Title showroom is independent of actual new-game funds and progress.
func populate_showcase()->void:
	model=Business.new()
	model.cash=150000
	model.size=8
	for x in range(1,7):
		for z in [0,1,3,4]:
			model.place(0 if x%3==0 else (1 if x%3==1 else 2),Vector2i(x,z))
	for x in range(1,5):
		model.place(3 if x%2==0 else 4,Vector2i(x,6))
	for i in range(4):
		model.hire()
	rebuild_site()

func save_frame(name:String)->bool:
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	return get_viewport().get_texture().get_image().save_png("res://build/"+name+".png")==OK

func capture_reboot()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build"))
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
	if not await save_frame("expanded-showcase"):
		get_tree().quit(1)
		return
	get_tree().quit(0)
