extends Control

var model
var field: String = "profit"
var period: int = 30

func _ready() -> void:
	custom_minimum_size = Vector2(250,150)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	draw_style_box(make_panel(),Rect2(Vector2.ZERO,size))
	var font := get_theme_default_font()
	if model==null or model.history.is_empty():
		draw_string(font,Vector2(12,size.y*0.5),"—",HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("#abc0cc"))
		return
	var rows: Array = model.history.slice(maxi(0,model.history.size()-period))
	var lo := 0.0
	var hi := 1.0
	for row in rows:
		var value: float = float(row.get(field,0))
		lo = minf(lo,value)
		hi = maxf(hi,value)
	if field=="uptime":
		hi = 100.0
	var plot := Rect2(49,14,maxf(1.0,size.x-61),maxf(1.0,size.y-42))
	for i in range(4):
		var fraction := float(i)/3.0
		var y := plot.position.y+fraction*plot.size.y
		draw_line(Vector2(plot.position.x,y),Vector2(plot.end.x,y),Color("#456477"),1.0)
		draw_string(font,Vector2(5,y+4),str(roundi(lerpf(hi,lo,fraction))),HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#abc0cc"))
	var points := PackedVector2Array()
	for i in range(rows.size()):
		var fraction := float(i)/maxf(1.0,rows.size()-1)
		var v: float = float(rows[i].get(field,0))
		points.append(Vector2(plot.position.x+fraction*plot.size.x,plot.position.y+(hi-v)/maxf(1.0,hi-lo)*plot.size.y))
	var color := Color("#79e1b8") if field=="profit" else (Color("#8ebcf2") if field=="traffic" else Color("#e6bc73"))
	if points.size()>1:
		var area := points.duplicate()
		area.append(Vector2(points[-1].x,plot.end.y))
		area.append(Vector2(points[0].x,plot.end.y))
		draw_colored_polygon(area,Color(color.r,color.g,color.b,0.12))
		draw_polyline(points,color,2.5,true)
	for p in points:
		draw_circle(p,2.5,color)
	var start_label := "D%d" % int(rows[0].day)
	var end_label := "D%d" % int(rows[-1].day)
	draw_string(font,Vector2(plot.position.x,size.y-8),start_label,HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#abc0cc"))
	draw_string(font,Vector2(plot.end.x-font.get_string_size(end_label,HORIZONTAL_ALIGNMENT_LEFT,-1,11).x,size.y-8),end_label,HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#abc0cc"))

func make_panel() -> StyleBoxFlat:
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color("#172b3a")
	panel.border_color = Color("#456477")
	panel.set_border_width_all(1)
	panel.set_corner_radius_all(7)
	return panel
