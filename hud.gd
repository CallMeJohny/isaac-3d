extends CanvasLayer

const INK := Color("100b10ef")
const GOLD := Color("edc88c")
const BRASS := Color("9a7049")
const IVORY := Color("fff7de")
const MUTED := Color("c0aba0")
const BLOOD := Color("d7283f")

var canvas := Control.new()
var font := preload("marrow_incised.ttf")
var stats := []
var atlas := {}
var here := Vector2i.ZERO
var armament := ""
var message := ""
var heading := ""
var detail := ""

func _ready() -> void:
	layer = 10
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(canvas)
	canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.draw.connect(_paint)
	canvas.resized.connect(canvas.queue_redraw)

func update_stats(hp:int, max_hp:int, room:int, total:int, dash_fraction:float, boss_name:String, boss_fraction:float, items:Array) -> void:
	var fresh := [hp, max_hp, room, total, clampf(dash_fraction,0,1), boss_name, clampf(boss_fraction,0,1), items.duplicate()]
	if stats != fresh:
		stats = fresh
		canvas.queue_redraw()

func map_info(rooms:Dictionary, current:Vector2i, weapon:String, hint:String) -> void:
	if atlas == rooms and here == current and armament == weapon and message == hint:
		return
	atlas = rooms.duplicate()
	here = current
	armament = weapon
	message = hint
	canvas.queue_redraw()

func banner(title:String, subtitle:String) -> void:
	heading = title
	detail = subtitle
	canvas.queue_redraw()

func clear_overlay() -> void:
	heading = ""
	canvas.queue_redraw()

func _diamond(p:Vector2, r:float, color:Color) -> void:
	canvas.draw_colored_polygon(PackedVector2Array([p+Vector2.UP*r, p+Vector2.RIGHT*r, p+Vector2.DOWN*r, p+Vector2.LEFT*r]),color)

func _plate(r:Rect2) -> void:
	canvas.draw_rect(r.grow(2),Color("0a0509bb"))
	canvas.draw_rect(r,INK)
	canvas.draw_rect(r,BRASS,false,1)
	canvas.draw_rect(r.grow(-4),Color("563132"),false,1)
	for p in [r.position, r.end, Vector2(r.position.x,r.end.y), Vector2(r.end.x,r.position.y)]:
		_diamond(p,5,BRASS)
		_diamond(p,3,GOLD)

func _label(words:String, center:Vector2, width:float, size:int, color:Color) -> void:
	while size > 12 and font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x > width:
		size -= 1
	var pos := center + Vector2(-width/2, (font.get_ascent(size)-font.get_descent(size))/2)
	canvas.draw_string(font,pos.round(),words,HORIZONTAL_ALIGNMENT_CENTER,width,size,color)

func _heart(p:Vector2, radius:float, alive:bool) -> void:
	var color := BLOOD if alive else Color("503a40")
	var x := Vector2.RIGHT * radius
	var y := Vector2.DOWN * radius
	for side in [-1,1]:
		canvas.draw_circle(p + x * side * 0.46 - y * 0.30, radius * 0.54, color, true, -1, true)
	canvas.draw_colored_polygon(PackedVector2Array([p-x*0.99-y*0.22,p+x*0.99-y*0.22,p+y]),color)
	if alive:
		canvas.draw_colored_polygon(PackedVector2Array([p,p+x*0.97-y*0.18,p+y]),Color("970d29"))
		canvas.draw_circle(p-x*0.55-y*0.48,radius*0.18,Color("ffb29f"))

func _bar(r:Rect2, amount:float, color:Color) -> void:
	canvas.draw_rect(r,Color("3c2829"))
	r.size.x *= amount
	canvas.draw_rect(r,color)
	r.size.y = 1
	canvas.draw_rect(r,Color("fff0cb77"))

func _minimap(p:Vector2) -> void:
	if atlas.is_empty():
		return
	var low := here
	var high := here
	for pos:Vector2i in atlas:
		low = low.min(pos)
		high = high.max(pos)
	var span := Vector2(high - low)
	var unit := minf(26,minf(175/(span.x+1),113/(span.y+1)))
	var origin := p - (Vector2(low) + span/2)*unit
	_plate(Rect2(p-Vector2(98,66),Vector2(196,132)))
	for pos:Vector2i in atlas:
		var tile := origin+Vector2(pos)*unit
		for dir:Vector2i in [Vector2i.RIGHT,Vector2i.DOWN]:
			if atlas.has(pos+dir):
				canvas.draw_line(tile,tile+Vector2(dir)*unit,BRASS,3)
	for pos:Vector2i in atlas:
		var tile := origin+Vector2(pos)*unit
		var cell := Rect2(tile-Vector2(0.39,0.31)*unit,Vector2(0.78,0.62)*unit)
		var kind:String = atlas[pos]
		var color:Color = {"clear":MUTED,"unknown":Color("362d32"),"boss":BLOOD,"loot":GOLD,"fight":Color("98414a")}.get(kind,MUTED)
		canvas.draw_rect(cell,color)
		canvas.draw_rect(cell,BRASS,false,1)
		if kind == "boss":
			for sign_x in [-1,1]:
				canvas.draw_line(tile+Vector2(-sign_x,-1)*unit*0.18,tile+Vector2(sign_x,1)*unit*0.18,IVORY,2)
		elif kind == "loot":
			_diamond(tile,unit*0.21,INK)
		if pos == here:
			canvas.draw_rect(cell.grow(1),IVORY,false,2)
			canvas.draw_circle(tile,unit*0.18,INK)
			canvas.draw_circle(tile,unit*0.12,IVORY)

func _paint() -> void:
	var w := canvas.size.x
	var h := canvas.size.y
	var mid := w/2
	if not stats.is_empty():
		_plate(Rect2(22,18,252,76))
		var count:int = maxi(1,stats[1])
		var step := minf(27,218.0/count)
		for i in count:
			_heart(Vector2(148+(i-(count-1)*0.5)*step,43),step*0.435,i<stats[0])
		_label("DASH",Vector2(66,72),56,12,GOLD)
		_bar(Rect2(100,69,154,6),stats[4],GOLD)
		if stats[5] != "":
			_plate(Rect2(mid-216,18,432,60))
			_label(stats[5],Vector2(mid,40),390,18,IVORY)
			_bar(Rect2(mid-194,58,388,7),stats[6],BLOOD)
		if not stats[7].is_empty():
			var line := " • ".join(stats[7])
			var length := minf(w-312,font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+44)
			_plate(Rect2(w-length-22,h-62,length,44))
			_label(line, Vector2(w-length/2-22,h-40),length-24,16,MUTED)
	_minimap(Vector2(w-120,84))
	if armament != "":
		_plate(Rect2(22,h-62,244,44))
		_diamond(Vector2(44,h-40),8,BLOOD)
		_label(armament,Vector2(152,h-40),190,18,GOLD)
	if message != "":
		var lines := message.split("\n")
		var width := 0.0
		for line in lines:
			width = maxf(width,font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x)
		width = minf(width+54,w-72)
		var top:float = 18.0 if not stats.is_empty() and stats[5]=="" and width<700 else h-92-lines.size()*24
		_plate(Rect2(mid-width/2,top,width,lines.size()*24+20))
		for i in lines.size():
			_label(lines[i],Vector2(mid,top+22+24*i),width-28,18,IVORY)
	if heading.is_empty():
		return
	canvas.draw_rect(Rect2(Vector2.ZERO,canvas.size),Color("090208b8"))
	var center := canvas.size/2
	_plate(Rect2(center-Vector2(360,120),Vector2(720,240)))
	_diamond(center-Vector2(0,120),17,BRASS)
	_diamond(center-Vector2(0,120),12,BLOOD)
	_label("M A R R O W W A K E",center-Vector2(0,74),500,15,GOLD)
	_label(heading,center-Vector2(0,15),660,45,IVORY)
	for i in detail.split("\n").size():
		_label(detail.split("\n")[i],center+Vector2(0,49+i*26),670,19,GOLD)
