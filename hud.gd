extends CanvasLayer

const INK := Color("081529ed")
const GOLD := Color("ffd686")
const MINT := Color("7ffff0")
const IVORY := Color("fff7de")
const MUTED := Color("a3c6d4")
const PINK := Color("ff8188")

var canvas := Control.new()
var font := ThemeDB.fallback_font
var stats := []
var cards := []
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

func choices(names:Array, descriptions:Array) -> void:
	cards = [names, descriptions]
	heading = ""
	canvas.queue_redraw()

func banner(title:String, subtitle:String) -> void:
	cards.clear()
	heading = title
	detail = subtitle
	canvas.queue_redraw()

func clear_overlay() -> void:
	cards.clear()
	heading = ""
	canvas.queue_redraw()

func _plate(r:Rect2, edge:Color, fill:Color = INK, radius:int = 12) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.set_corner_radius_all(radius)
	box.set_border_width_all(1)
	box.border_color = edge
	box.shadow_color = Color("03091655")
	box.shadow_size = 5
	canvas.draw_style_box(box, r)

func _label(words:String, center:Vector2, width:float, size:int, color:Color) -> void:
	while size > 12 and font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x > width:
		size -= 1
	var pos := center + Vector2(-width/2, (font.get_ascent(size)-font.get_descent(size))/2)
	canvas.draw_string(font,pos.round(),words,HORIZONTAL_ALIGNMENT_CENTER,width,size,color)

func _gem(p:Vector2, radius:float, color:Color) -> void:
	var a := Vector2(radius*0.72,0)
	var b := Vector2(0,radius)
	canvas.draw_colored_polygon(PackedVector2Array([p-b,p+a,p+b,p-a]),color)
	canvas.draw_colored_polygon(PackedVector2Array([p-b,p,p-a]),Color.WHITE*Color(1,1,1,0.38))
	canvas.draw_colored_polygon(PackedVector2Array([p+a,p+b,p-a]),Color("07122340"))

func _bar(r:Rect2, amount:float, color:Color) -> void:
	canvas.draw_rect(r, Color("2a4257"))
	r.size.x *= amount
	canvas.draw_rect(r,color)

func _paint() -> void:
	var w := canvas.size.x
	var h := canvas.size.y
	var mid := w/2
	if not stats.is_empty():
		_plate(Rect2(22,18,252,76),Color("518689"))
		var count:int = maxi(1,stats[1])
		var step := minf(26,214.0/count)
		for i in count:
			_gem(Vector2(41+(i+0.5)*step,43),minf(14,step*0.58),PINK if i<stats[0] else Color("37455c"))
		_label("ÚSKOK",Vector2(66,72),56,12,MINT)
		_bar(Rect2(100,69,154,6),stats[4],MINT)
		_plate(Rect2(w-222,18,200,76),Color("9e8057"))
		_label("S V Ě T É L K O",Vector2(w-122,40),174,14,GOLD)
		_label("Síň %02d / %02d" % [stats[2],stats[3]],Vector2(w-122,68),174,21,IVORY)
		if stats[5] != "":
			_plate(Rect2(mid-216,18,432,60),Color("975765"))
			_label(stats[5],Vector2(mid,40),390,18,IVORY)
			_bar(Rect2(mid-194,58,388,6),stats[6],PINK)
		if not stats[7].is_empty():
			var line := "   •   ".join(stats[7])
			var length := minf(w-44,font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+64)
			_plate(Rect2(mid-length/2,h-54,length,36),Color("518689"))
			_label(line, Vector2(mid,h-36),length-24,16,MINT)
	if heading.is_empty() and cards.is_empty():
		return
	canvas.draw_rect(Rect2(Vector2.ZERO,canvas.size),Color("030918ac"))
	if not cards.is_empty():
		_label("D A R   H V O Z D U",Vector2(mid,h/2-235),620,16,GOLD)
		_label("Vyber si vylepšení",Vector2(mid,h/2-190),640,38,IVORY)
		for i in 3:
			var p := Vector2(mid+338*(i-1),h/2+32)
			var hue:Color = [MINT,GOLD,PINK][i]
			_plate(Rect2(p-Vector2(155,164),Vector2(310,328)),hue)
			_sigil(p-Vector2(0,89),i,hue)
			_label(cards[0][i],p-Vector2(0,12),276,24,hue)
			canvas.draw_multiline_string(font,p+Vector2(-129,31),cards[1][i],HORIZONTAL_ALIGNMENT_CENTER,258,17,4,IVORY)
			_plate(Rect2(p+Vector2(-21,106),Vector2(42,38)),hue,hue,8)
			_label(str(i+1),p+Vector2(0,125),36,23,INK)
		_label("Stiskni 1, 2 nebo 3",Vector2(mid,h/2+236),440,18,MUTED)
	else:
		var center := canvas.size/2
		_plate(Rect2(center-Vector2(360,120),Vector2(720,240)),GOLD)
		_label("S V Ě T É L K O",center-Vector2(0,74),500,15,GOLD)
		_label(heading,center-Vector2(0,15),660,45,IVORY)
		for i in detail.split("\n").size():
			_label(detail.split("\n")[i],center+Vector2(0,49+i*26),670,19,MINT)

func _sigil(p:Vector2, index:int, color:Color) -> void:
	canvas.draw_circle(p,50,Color(color,0.09))
	canvas.draw_arc(p,44,0,TAU,64,color,1.4,true)
	for i in 8:
		var ray := Vector2.UP.rotated(i*TAU/8)
		canvas.draw_line(p+ray*32,p+ray*39,color,2,true)
	match index:
		0:
			_gem(p,26,color)
			_gem(p,12,INK)
		1:
			canvas.draw_circle(p,23,color)
			canvas.draw_circle(p+Vector2(9,-7),19,Color("202735"))
			_gem(p+Vector2(11,-9),10,color)
		2:
			for i in 6:
				canvas.draw_circle(p+Vector2.UP.rotated(i*TAU/6)*16,9,color)
			_gem(p,8,GOLD)
