extends "res://hud.gd"

const Plan = preload("layout.gd")
const CURSOR := Color("80faff")
const TINT := {
	"library":Color("8eeaff"),"challenge":Color("ff8860"),
	"boss": Color("ff796e"), "gold": Color("ffda64"), "shop": Color("ffc184"),
	"rest": Color("ff96b8"), "sacrifice": Color("ff495d"), "locked": Color("dcc2ff"),
	"secret": Color("86ffce"), "angel": Color("bcefff"), "devil": Color("ff4367"), "start": IVORY, "normal": BRASS
}

var layout := {}
var unexplored := {}
var expanded := false
var direction := 0.0

func discover(plan,cell):
	# All exits stay locked until a room is done, so the checkpoint already
	# records every room we have left. Include the current fight as well.
	layout.clear()
	unexplored.clear()
	for p in plan:
		if p==cell or plan[p].done:
			layout[p] = plan[p]
	# Only expand from visited rooms, never from their previews.
	for p in layout.keys():
		for d in Plan.DIRS:
			var neighbor = p+d
			if not layout.has(neighbor) and Plan.connected(plan,p,neighbor):
				layout[neighbor] = plan[neighbor]
				unexplored[neighbor] = true
	here = cell

func show_plan(yaw,big):
	expanded = big
	direction = yaw
	canvas.queue_redraw()

# Align doors on the same row/column without stretching smaller rooms to fit.
func _centers(widths: Dictionary) -> Dictionary:
	var keys := widths.keys()
	keys.sort()
	var result := {}
	var cursor := 0.0
	for key in keys:
		result[key] = cursor + widths[key]*0.5
		cursor += widths[key] + 6.0
	return result

func _paint():
	if layout.is_empty():
		return
	var panel := Rect2(176,42,928,636) if expanded else Rect2(1000,24,256,210)
	if expanded:
		canvas.draw_rect(Rect2(0,0,1280,720),Color("0b0509e7"))
	_plate(panel)
	var area := panel.grow(-24)
	if expanded:
		var game = get_parent()
		_label("DEPTH   %d  /  %d" % [game.depth,game.DEPTHS.size()],Vector2(640,81),400,15,GOLD)
		_label(game.DEPTHS[game.depth-1],Vector2(640,116),710,31,IVORY)
		canvas.draw_line(Vector2(214,151),Vector2(1066,151),BRASS)
		canvas.draw_line(Vector2(214,609),Vector2(1066,609),BRASS)
		_diamond(Vector2(348,640),6,CURSOR)
		_label("You",Vector2(379,640),52,16,CURSOR)
		_diamond(Vector2(480,640),6,Color("73b8a2"))
		_label("Cleared",Vector2(531,640),88,16,IVORY)
		canvas.draw_rect(Rect2(626,634,18,12),GOLD,false,2)
		_label("Unexplored",Vector2(727,640),164,16,IVORY)
		_label("M   Close",Vector2(904,640),126,16,GOLD)
		area = Rect2(236,185,808,390)
	var widths := {}
	var heights := {}
	var sizes := {}
	for cell in layout:
		var shape: Vector3 = Plan.dimensions(layout[cell])
		var size := Vector2(10*shape.x,6*shape.z)
		sizes[cell] = size
		widths[cell.x] = maxf(widths.get(cell.x,0),size.x)
		heights[cell.y] = maxf(heights.get(cell.y,0),size.y)
	var columns := _centers(widths)
	var rows := _centers(heights)
	var rooms := {}
	var extent := Rect2()
	for cell in layout:
		var point := Vector2(columns[cell.x],rows[cell.y])
		var rect := Rect2(point-sizes[cell]*0.5,sizes[cell])
		rooms[cell] = rect
		extent = extent.merge(rect) if extent.has_area() else rect
	var zoom := minf(10.0 if expanded else 2.8,minf(area.size.x/extent.size.x,area.size.y/extent.size.y))
	var origin := area.get_center()-extent.get_center()*zoom
	for cell in rooms:
		var rect: Rect2 = rooms[cell]
		rooms[cell] = Rect2(origin+rect.position*zoom,rect.size*zoom)
	for cell in rooms:
		for d in [Vector2i.RIGHT,Vector2i.DOWN]:
			if rooms.has(cell+d) and not (unexplored.has(cell) and unexplored.has(cell+d)) and Plan.connected(layout,cell,cell+d):
				canvas.draw_line(rooms[cell].get_center(),rooms[cell+d].get_center(),BRASS,5 if expanded else 2)
	for cell in rooms:
		var room: Rect2 = rooms[cell]
		var node = layout[cell]
		var symbol: String = Plan.icon(node)
		var fill := Color("782a36") if symbol=="boss" else Color("42303c")
		var edge: Color = TINT[symbol]
		if unexplored.has(cell):
			fill = Color("201921")
			edge = GOLD
		elif node.done:
			fill = Color("19504b")
			edge = Color("73b8a2")
		canvas.draw_rect(room,fill)
		canvas.draw_rect(room,CURSOR if cell==here else edge,false,2 if expanded or cell==here else 1)
		if symbol!="normal":
			var radius := clampf(minf(room.size.x,room.size.y)*0.37,14 if expanded else 6,24 if expanded else 9)
			_emblem(room.get_center(),radius,symbol)
		if unexplored.has(cell) and Plan.needs_key(node):
			_emblem(room.end,8 if expanded else 4,"locked")
	_player(rooms[here])

func _player(room: Rect2):
	var forward := Vector2.UP.rotated(-direction)
	var side := forward.orthogonal()
	var edge := room.size*0.5 / forward.abs().max(Vector2.ONE*0.0001)
	var p := room.get_center() + forward*minf(edge.x,edge.y)
	var r := 9.0 if expanded else 4.0
	canvas.draw_circle(p,r+1,INK)
	canvas.draw_colored_polygon(PackedVector2Array([p+forward*r,p+(-forward*0.72+side*0.84)*r,p+(-forward*0.72-side*0.84)*r]),CURSOR)

func _emblem(p: Vector2, radius: float, symbol: String):
	var c: Color = TINT[symbol]
	canvas.draw_set_transform(p,0,Vector2.ONE*radius/10)
	canvas.draw_circle(Vector2.ZERO,11,Color("160e18"),true,-1,true)
	match symbol:
		"boss":
			canvas.draw_circle(Vector2(0,-2),7.6,c)
			canvas.draw_rect(Rect2(-4,3,8,5),c)
			for s in [-1,1]:
				canvas.draw_circle(Vector2(3.2*s,-1),2.3,INK)
		"library":
			for s in [-1,1]:
				canvas.draw_rect(Rect2(s*4-3,-6,6,12),c)
		"challenge":
			for s in [-1,1]:
				canvas.draw_line(Vector2(s*6,-7),Vector2(-s*6,7),c,3,true)
		"secret":
			_diamond(Vector2.ZERO,9,c)
			_diamond(Vector2.ZERO,5,INK)
		"gold":
			canvas.draw_colored_polygon(PackedVector2Array([Vector2(-9,-5),Vector2(-4,0),Vector2(0,-8),Vector2(4,0),Vector2(9,-5),Vector2(7,6),Vector2(-7,6)]),c)
		"shop":
			canvas.draw_circle(Vector2.ZERO,8,c)
			canvas.draw_arc(Vector2.ZERO,5.5,0,TAU,24,INK,1.3,true)
			canvas.draw_rect(Rect2(-1.3,-3,2.6,6),INK)
		"rest":
			_heart(Vector2.ZERO,8,true)
		"sacrifice":
			canvas.draw_circle(Vector2(0,2.5),6,c)
			canvas.draw_colored_polygon(PackedVector2Array([Vector2(-5.5,0),Vector2(0,-9),Vector2(5.5,0)]),c)
		"locked":
			canvas.draw_arc(Vector2(0,-2),4,PI,TAU,16,c,3,true)
			canvas.draw_rect(Rect2(-7,-2,14,10),c)
			canvas.draw_circle(Vector2(0,2),1.9,INK)
		"devil":
			canvas.draw_colored_polygon(PackedVector2Array([Vector2(-7,-1),Vector2(0,-3),Vector2(7,-1),Vector2(6,4),Vector2(0,10),Vector2(-6,4)]),c)
			for s in [-1,1]:
				canvas.draw_colored_polygon(PackedVector2Array([Vector2(s*2,-1),Vector2(s*7,-8),Vector2(s*9,-3),Vector2(s*7,2)]),c)
				canvas.draw_colored_polygon(PackedVector2Array([Vector2(s*6,-1),Vector2(s,1),Vector2(s*2,4),Vector2(s*5,3)]),INK)
		"angel":
			canvas.draw_arc(Vector2(0,-5),3.7,0,TAU,16,GOLD,2,true)
			for s in [-1,1]:
				canvas.draw_colored_polygon(PackedVector2Array([Vector2(s,2),Vector2(s*10,-3),Vector2(s*7,4),Vector2(s,8)]),c)
		"start":
			canvas.draw_colored_polygon(PackedVector2Array([Vector2(-9,0),Vector2(0,-8),Vector2(9,0)]),c)
			canvas.draw_rect(Rect2(-6,0,12,7),c)
			canvas.draw_rect(Rect2(-2,2,4,6),INK)
	canvas.draw_set_transform(Vector2.ZERO)
