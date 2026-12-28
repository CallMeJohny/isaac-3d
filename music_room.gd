extends Control

const FONT = preload("marrow_incised.ttf")
const IVORY := Color("ffe9c9")
const GOLD := Color("e6b66e")
const BRASS := Color("966347")
const LINE := Color("52323b")
const SIDE := 554
const ROW := 40
const FIRST := 133
const SCRUB := Rect2(86,515,400,34)

var menu
var score
var tracks := []
var places := []
var split := 0
var tab := 0
var current := 0
var pause_button:Button
var elapsed := 0.0
var duration := 0.0
var loop_start := 0.0
var seeking := false
var pending_seek := false
var spin := 0.0
var hover := -1

func open(owner_menu):
	menu = owner_menu
	score = menu.game.score
	size = Vector2(1280,720)
	name = "Soundtrack"
	tracks = score.FLOORS.duplicate()
	places = menu.game.DEPTHS.duplicate()
	tracks.append(score.MENU)
	places.append("Main menu")
	split = tracks.size()
	tracks.append(score.BOSS)
	places.append("Guardians")
	var rooms:Dictionary = score.special_rooms()
	tracks.append_array(rooms.values())
	places.append_array(rooms.keys())
	menu.button("Previous",86,566,123,step.bind(-1))
	pause_button = menu.button("Pause",220,566,132,toggle,true)
	menu.button("Next",363,566,123,step.bind(1))
	menu.button("Back    /    Esc",1035,633,165,close)
	choose(0)

func close():
	seeking = false
	score.end_preview()
	menu.home()

func choose(i:int):
	current = posmod(i,tracks.size())
	tab = int(current>=split)
	score.preview(tracks[current])
	duration = score.players[0].stream.get_length()
	loop_start = score.players[0].stream.loop_offset
	elapsed = 0.0
	pause_button.text = "Pause"
	seeking = false
	pending_seek = false
	queue_redraw()

func step(direction:int):
	if tab!=int(current>=split):
		choose((split if tab else 0) if direction>0 else (tracks.size() if tab else split)-1)
		return
	choose(current+direction)

func toggle():
	var player:AudioStreamPlayer = score.players[0]
	player.stream_paused = not player.stream_paused
	if pending_seek and not player.stream_paused:
		if score.playback:
			player.seek(elapsed)
		pending_seek = false
	pause_button.text = "Play" if player.stream_paused else "Pause"

func _seek(x:float):
	_seek_to(clampf((x-SCRUB.position.x)/SCRUB.size.x,0,1)*maxf(0,duration-.05))

func _seek_to(seconds:float):
	elapsed = seconds
	pending_seek = score.players[0].stream_paused
	if score.playback and not pending_seek:
		score.players[0].seek(elapsed)

func _process(dt):
	if not is_visible_in_tree() or not score:
		return
	var player:AudioStreamPlayer = score.players[0]
	if player.playing and not player.stream_paused:
		spin = fmod(spin+dt*.72,TAU)
		if not seeking:
			elapsed = player.get_playback_position()
	queue_redraw()

func _input(e):
	if not is_visible_in_tree() or not e is InputEventKey or not e.pressed or e.echo:
		return
	match e.keycode:
		KEY_ESCAPE: close()
		KEY_LEFT: step(-1)
		KEY_RIGHT: step(1)
		KEY_SPACE: toggle()
		KEY_I, KEY_L:
			if loop_start<=0:
				return
			seeking = false
			_seek_to(0.0 if e.keycode==KEY_I else loop_start)
			if score.players[0].stream_paused:
				toggle()
		KEY_1: tab = 0
		KEY_2: tab = 1
		_: return
	get_viewport().set_input_as_handled()

func _gui_input(e):
	if not (e is InputEventMouseButton or e is InputEventMouseMotion):
		return
	var p:Vector2 = e.position
	var inside := p.x>=SIDE and p.x<1200
	var page := inside and p.y>=63 and p.y<117
	var row := floori((p.y-FIRST)/ROW)
	var index := row+(split if tab==1 else 0)
	hover = index if inside and row>=0 and index<(split if tab==0 else tracks.size()) else -1
	mouse_default_cursor_shape = CURSOR_POINTING_HAND if hover>=0 or page or SCRUB.has_point(p) else CURSOR_ARROW
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		if not e.pressed:
			if seeking:
				_seek(p.x)
				seeking = false
		elif SCRUB.has_point(p):
			seeking = true
		elif page:
			tab = int(p.x>=877)
		elif hover>=0:
			choose(hover)
	if seeking:
		elapsed = clampf((p.x-SCRUB.position.x)/SCRUB.size.x,0,1)*duration

func _time(seconds:float) -> String:
	var n := floori(seconds)
	return "%d:%02d"%[n/60,n%60]

func _text(word:String,x:int,y:int,width:int,px:int,ink:Color,align:=HORIZONTAL_ALIGNMENT_LEFT):
	while px>12 and FONT.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width:
		px -= 1
	draw_string(FONT,Vector2(x,y+roundf((FONT.get_ascent(px)-FONT.get_descent(px))*.5)),word,align,width,px,ink)

func _gem(p:Vector2,r:float,ink:Color):
	draw_colored_polygon([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r],ink)

func _record():
	var c := Vector2(286,272)
	var wax := Color("93263e") if current<split else Color("423168")
	draw_circle(c,129,Color("100912"))
	for i in 48:
		var ray := Vector2.RIGHT.rotated(TAU*i/48)
		draw_line(c+ray*131,c+ray*(141 if i%4==0 else 134),BRASS,1.3,true)
	for r in [126,120,54]:
		draw_arc(c,r,0,TAU,112,BRASS,1.2,true)
	for i in 14:
		var r := 59+i*4
		draw_arc(c,r,0,TAU,108,LINE,1,true)
		for angle in [spin,spin+PI]:
			draw_arc(c,r,angle,angle+.27,12,Color("a375687f"),1.7,true)
	for i in 8:
		_gem(c+Vector2.RIGHT.rotated(spin+i*PI/4)*118,3,GOLD)
	draw_circle(c,49,wax)
	for i in 8:
		var a := c+Vector2.RIGHT.rotated(-spin*.4+i*PI/4)*29
		draw_arc(a,16,0,TAU,24,Color("edb97799"),1,true)
	draw_circle(c,20,Color("190f1b"))
	_gem(c,9,GOLD)
	_gem(c,5,IVORY)
	var arc := TAU*elapsed/maxf(duration,.01)
	if arc>0:
		draw_arc(c,126,-PI/2,-PI/2+arc,112,GOLD,3,true)
	_gem(c+Vector2.UP.rotated(arc)*126,5,IVORY)

func _draw():
	if not score:
		return
	draw_rect(Rect2(Vector2.ZERO,size),Color("0f0810df"))
	_text("M  A  R  R  O  W  W  A  K  E",86,54,400,14,GOLD,HORIZONTAL_ALIGNMENT_CENTER)
	_text("Soundtrack",86,96,400,43,IVORY,HORIZONTAL_ALIGNMENT_CENTER)
	_record()
	_text(tracks[current].capitalize(),68,451,436,30,IVORY,HORIZONTAL_ALIGNMENT_CENTER)
	_text("%02d   /   %s"%[current+1,places[current]],86,489,400,18,GOLD,HORIZONTAL_ALIGNMENT_CENTER)
	var head := Vector2(86+400*elapsed/maxf(duration,.01),532)
	draw_line(Vector2(86,532),Vector2(486,532),LINE,4)
	draw_line(Vector2(86,532),head,GOLD,3)
	if loop_start>0:
		var mark := Vector2(86+400*loop_start/duration,532)
		draw_line(Vector2(86,532),mark,Color("d67d76"),4)
		draw_line(mark-Vector2(0,7),mark+Vector2(0,7),IVORY,2)
		_text("I    Replay intro        L    Skip to loop",142,549,288,14,IVORY,HORIZONTAL_ALIGNMENT_CENTER)
	_gem(head,6,IVORY)
	_text(_time(elapsed),86,548,80,13,GOLD)
	_text(_time(duration),406,548,80,13,GOLD,HORIZONTAL_ALIGNMENT_RIGHT)
	if score.levels.Master==0 or score.levels.Music==0:
		_text("Music is muted in Settings",80,656,412,16,Color("ff8879"),HORIZONTAL_ALIGNMENT_CENTER)
	else:
		_text("Left / Right    Track       Space    Play or pause",80,656,412,15,GOLD,HORIZONTAL_ALIGNMENT_CENTER)
	for i in 2:
		var x := SIDE+323*i
		draw_rect(Rect2(x,63,323,54),Color("741e31") if tab==i else Color("21141b"))
		draw_rect(Rect2(x,63,323,54),BRASS,false,1)
		_text(["1    /    Depths and menu","2    /    Rooms and bosses"][i],x,90,323,18,IVORY if tab==i else GOLD,HORIZONTAL_ALIGNMENT_CENTER)
	var first := split if tab else 0
	for i in range(first,tracks.size() if tab else split):
		var y := FIRST+ROW*(i-first)
		if i==current or hover==i:
			draw_rect(Rect2(SIDE,y,646,ROW),Color("56192b") if i==current else Color("382128"))
		draw_line(Vector2(SIDE,y+ROW),Vector2(1200,y+ROW),LINE)
		if i==current:
			_gem(Vector2(SIDE+17,y+20),5,GOLD)
		_text("%02d"%(i+1),SIDE+36,y+20,37,15,GOLD)
		_text(places[i],SIDE+84,y+20,249,16,IVORY if i==current else Color("cfb0a7"))
		_text(tracks[i].capitalize(),SIDE+340,y+20,287,17,IVORY,HORIZONTAL_ALIGNMENT_RIGHT)
	_text("%d tracks    /    Looping playback"%tracks.size(),SIDE+12,658,393,16,GOLD)
