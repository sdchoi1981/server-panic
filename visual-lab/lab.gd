extends Control
# Independent visual proof only; production business logic is intentionally not changed.
var cells:Array=[]
var filled:Array=[]
var staff:Array=[]
var rack_anchor:=Vector2.ZERO
var worker_anchor:=Vector2.ZERO
var bg:Texture2D
var rack:Texture2D
var worker:Texture2D
var cash:int=2487360
var day:int=36
var cash_value:Label
var day_value:Label
var rack_value:Label
var status:Label
var chosen:int=-1
var font:FontVariation

func skin(color:String,edge:String,r:int=18)->StyleBoxFlat:
	var s:=StyleBoxFlat.new()
	s.bg_color=Color(color)
	s.border_color=Color(edge)
	s.set_border_width_all(3)
	s.border_width_bottom=5
	s.set_corner_radius_all(r)
	s.shadow_color=Color(0.05,0.19,0.34,0.30)
	s.shadow_size=5
	s.shadow_offset=Vector2(0,3)
	s.set_content_margin_all(5)
	return s

func panel_at(parent:Control,r:Rect2,color:String,edge:String,roundness:int=18)->Panel:
	var p:=Panel.new()
	parent.add_child(p)
	p.position=r.position
	p.size=r.size
	p.add_theme_stylebox_override("panel",skin(color,edge,roundness))
	return p

func copy(parent:Control,value:String,pos:Vector2,sz:Vector2,px:int,color:String="#17376d",center:bool=false)->Label:
	var l:=Label.new()
	parent.add_child(l)
	l.position=pos
	l.size=sz
	l.text=value
	l.add_theme_font_override("font",font)
	l.add_theme_font_size_override("font_size",px)
	l.add_theme_color_override("font_color",Color(color))
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER if center else HORIZONTAL_ALIGNMENT_LEFT
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return l

func art(parent:Control,tex:Texture2D,pos:Vector2,sz:Vector2)->TextureRect:
	var t:=TextureRect.new()
	parent.add_child(t)
	t.texture=tex
	t.position=pos
	t.size=sz
	t.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return t

func click(parent:Control,title_text:String,pos:Vector2,sz:Vector2,cb:Callable,orange:bool=false)->Button:
	var b:=Button.new()
	parent.add_child(b)
	b.position=pos
	b.size=sz
	b.text=title_text
	b.add_theme_font_override("font",font)
	b.add_theme_font_size_override("font_size",20)
	b.add_theme_color_override("font_color",Color.WHITE if orange else Color("#17376d"))
	b.add_theme_stylebox_override("normal",skin("#ffab26" if orange else "#fff6df","#d87912" if orange else "#c7cfee",15))
	b.add_theme_stylebox_override("hover",skin("#ffbf43" if orange else "#e6f7ff","#d87912" if orange else "#64b7e0",15))
	b.pressed.connect(cb)
	return b

func chip(parent:Control,x:float,w:float,caption:String,value:String,color:String="#17376d")->Label:
	var p:=panel_at(parent,Rect2(x,8,w,61),"#f7fcff","#9ad5f1",14)
	copy(p,caption,Vector2(10,5),Vector2(w-20,18),13)
	return copy(p,value,Vector2(10,23),Vector2(w-20,31),23,color)

func _ready()->void:
	font=FontVariation.new()
	font.base_font=ThemeDB.fallback_font
	font.variation_embolden=0.65
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://art/layout.json"))
	for point in data.cells: cells.append(Vector2(float(point[0]),float(point[1])))
	for point in data.staff: staff.append(Vector2(float(point[0]),float(point[1])))
	rack_anchor=Vector2(float(data.rack_anchor[0]),float(data.rack_anchor[1]))
	worker_anchor=Vector2(float(data.worker_anchor[0]),float(data.worker_anchor[1]))
	bg=load("res://art/campus.png")
	rack=load("res://art/rack.png")
	worker=load("res://art/worker.png")
	for i in range(cells.size()):filled.append(i%4!=3 and i!=5 and i!=9)
	build_hud()
	refresh()
	if OS.get_cmdline_user_args().has("--capture"):
		capture.call_deferred()

func build_hud()->void:
	var top:=panel_at(self,Rect2(8,6,1584,79),"#16afe3","#086db8",20)
	copy(top,"DATA CENTER",Vector2(14,4),Vector2(185,28),22,"#ffffff",true)
	copy(top,"TYCOON",Vector2(14,27),Vector2(185,43),31,"#ffcf3d",true)
	chip(top,211,133,"COMPANY","Lv.12")
	cash_value=chip(top,350,191,"CASH","")
	chip(top,547,190,"DAILY PROFIT","+$68,420/day","#15963b")
	chip(top,743,140,"REPUTATION","87 / 100")
	day_value=chip(top,889,105,"DAY","")
	click(top,"Next day",Vector2(1001,8),Vector2(145,61),func():day+=1;cash+=68420;refresh(),true)
	click(top,"1×",Vector2(1152,8),Vector2(58,61),func():status.text="Speed preview: fixed-camera lab")
	for i in range(4):
		var caption:String=["Save","Roof","Infra","Focus"][i]
		click(top,caption,Vector2(1216+i*89,8),Vector2(82,61),func():status.text=caption+" — production integration pending")
	var right:=panel_at(self,Rect2(1240,98,350,625),"#e7f9ff","#109dd8",23)
	var heading:=panel_at(right,Rect2(10,10,330,45),"#149cdb","#086db8",16)
	copy(heading,"YOUR COMPANY JOURNEY",Vector2(5,8),Vector2(320,31),19,"#ffffff",true)
	copy(right,"Grow your business",Vector2(16,65),Vector2(316,41),27)
	var bar:=panel_at(right,Rect2(18,116,314,19),"#a5d5ed","#93c5e2",10)
	panel_at(bar,Rect2(0,0,236,19),"#46c75c","#249b41",10)
	copy(right,"3 / 4 startup milestones",Vector2(18,142),Vector2(310,28),17)
	for i in range(3):
		copy(right,["Capacity","Power","Cooling"][i],Vector2(19,182+i*39),Vector2(100,25),17)
		var m:=panel_at(right,Rect2(116,187+i*39,150,16),"#d1e3ed","#accbdf",8)
		panel_at(m,Rect2(0,0,[111,102,123][i],16),"#188fe4","#0e65b6",8)
		copy(right,["74%","68%","82%"][i],Vector2(277,181+i*39),Vector2(55,28),17)
	var offer:=panel_at(right,Rect2(10,315,330,298),"#fff7e3","#e9c879",19)
	var banner:=panel_at(offer,Rect2(9,9,312,39),"#ffad2a","#df8318",13)
	copy(banner,"NEXT OPPORTUNITY",Vector2(0,6),Vector2(312,28),19,"#ffffff",true)
	art(offer,rack,Vector2(54,31),Vector2(104,104))
	art(offer,rack,Vector2(120,17),Vector2(104,104))
	art(offer,rack,Vector2(185,34),Vector2(104,104))
	copy(offer,"Expand Rack Capacity",Vector2(8,133),Vector2(314,36),24,"#17376d",true)
	copy(offer,"+$68,420 / day",Vector2(8,170),Vector2(314,34),24,"#168f3d",true)
	copy(offer,"Add server racks to increase capacity.",Vector2(12,208),Vector2(306,31),16)
	click(offer,"Company growth",Vector2(10,247),Vector2(310,42),func():status.text="Select an empty server tile.",true)
	var dock:=panel_at(self,Rect2(237,750,1115,139),"#15acdf","#086db8",23)
	for i in range(6):
		var title_text:String=["Equipment","Rooms","Staff","Clients","Upgrade","Expand"][i]
		var b:=click(dock,"",Vector2(10+i*183,10),Vector2(175,119),func():status.text=title_text+" — visual prototype")
		var tex:Texture2D=rack if i in [0,5] else worker if i==2 else null
		if tex!=null: art(b,tex,Vector2(41,-4),Vector2(93,93))
		else: copy(b,["","ROOM","","BIZ","UP",""][i],Vector2(0,13),Vector2(175,68),35,"#147ac3",true)
		copy(b,title_text,Vector2(0,86),Vector2(175,29),20,"#17376d",true)
	var bubble:=panel_at(self,Rect2(735,174,205,45),"#fff9e9","#c3a67a",16)
	rack_value=copy(bubble,"",Vector2(4,5),Vector2(197,35),20,"#17376d",true)
	status=copy(self,"Click a floor tile to add or remove a rack.",Vector2(20,712),Vector2(760,30),18,"#17376d")
	status.add_theme_color_override("font_outline_color",Color.WHITE)
	status.add_theme_constant_override("outline_size",5)

func refresh()->void:
	cash_value.text="$"+str(cash)
	day_value.text="%03d" % day
	rack_value.text="RACKS  %d / %d" % [filled.count(true),cells.size()]
	queue_redraw()

func _draw()->void:
	if bg==null:return
	draw_texture_rect(bg,Rect2(0,0,1600,900),false)
	var entries:Array=[]
	for i in range(cells.size()):
		if filled[i]:
			entries.append({"p":cells[i],"tex":rack,"anchor":rack_anchor})
		else:
			var p:Vector2=cells[i]
			var diamond:=PackedVector2Array([p+Vector2(-24,0),p+Vector2(0,-12),p+Vector2(24,0),p+Vector2(0,12),p+Vector2(-24,0)])
			draw_polyline(diamond,Color("#74b6c5"),2,true)
	for p in staff:entries.append({"p":p,"tex":worker,"anchor":worker_anchor})
	entries.sort_custom(func(a,b):return a.p.y<b.p.y)
	for item in entries:
		var p:Vector2=item.p
		# Soft ellipse is an independent contact layer, not baked into a static scene.
		for j in range(6):
			var radius:float=28.0-float(j)*3.0
			draw_set_transform(p+Vector2(2,3),0,Vector2(1.0,0.48))
			draw_circle(Vector2.ZERO,radius,Color(0.10,0.16,0.24,0.045))
		draw_set_transform(Vector2.ZERO)
		draw_texture(item.tex,p-item.anchor)

func _gui_input(event:InputEvent)->void:
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		var best:int=-1
		var distance:float=45.0
		for i in range(cells.size()):
			var d:float=event.position.distance_to(cells[i])
			if d<distance:best=i;distance=d
		if best>=0:toggle_tile(best)

func toggle_tile(i:int)->void:
	filled[i]=not filled[i]
	cash+=-1500 if filled[i] else 750
	refresh()

func capture()->void:
	for frame in range(3):
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build"))
	var err:=get_viewport().get_texture().get_image().save_png("res://build/visual-lab.png")
	if err!=OK:get_tree().quit(1);return
	var old:bool=filled[5]
	toggle_tile(5)
	if filled[5]==old:get_tree().quit(1);return
	for frame in range(2):
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
	err=get_viewport().get_texture().get_image().save_png("res://build/visual-lab-placement.png")
	get_tree().quit(0 if err==OK else 1)
