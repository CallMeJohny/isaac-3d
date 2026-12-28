extends "res://hud.gd"

# Physics advances the camera and overlay together. Combat clocks stay frozen
# until the destination is visible and the player can steer again.
enum Phase { IDLE, LEAVE, ARRIVE, DESCENT }
var phase := Phase.IDLE
var time := 0.0
var step := Vector2i.ZERO
var start := Vector3.ZERO
var end := Vector3.ZERO
var yaw := 0.0
var game
const DARK := Color("090509")
const EMBER := Color("ff6750")

func _ready():
	super._ready()
	game = get_parent()
	layer = 32
	visible = false

func active() -> bool:
	return phase!=Phase.IDLE

func _begin(next: Phase):
	phase = next
	time = 0.0
	visible = active()
	canvas.queue_redraw()

func door(d:Vector2i):
	step = d
	start = game.cam.position
	yaw = game.cam.rotation.y
	end = game.world(d)*(game.bounds+Vector3.ONE*0.55)+Vector3.UP*game.eye_height()
	_begin(Phase.LEAVE)

func descend():
	_begin(Phase.DESCENT)
	game.descend()
	end = game.cam.position

func advance(dt:float):
	time += dt
	match phase:
		Phase.LEAVE:
			var u := minf(1,time/0.18)
			game.cam.position = start.lerp(end,u)
			game.cam.rotation.y = lerp_angle(yaw,atan2(-step.x,-step.y),smoothstep(0,1,u))
			game.cam.rotation.x = lerpf(game.pitch,-0.07,u)
			if u>=1:
				game.enter_door(step)
				end = game.cam.position
				start = end-game.world(step)*1.12
				game.cam.position = start
				_begin(Phase.ARRIVE)
		Phase.ARRIVE:
			var u := minf(1,time/0.22)
			game.cam.position = start.lerp(end,1.0-(1.0-u)*(1.0-u))
			if u>=1:
				_begin(Phase.IDLE)
		Phase.DESCENT:
			var u := smoothstep(1.65,2.2,time)
			game.cam.position = end+Vector3.UP*0.45*(1-u)
			if time>=2.2:
				_begin(Phase.IDLE)
	canvas.queue_redraw()

func _paint():
	if not active():
		return
	var alpha := 1.0
	match phase:
		Phase.LEAVE: alpha = smoothstep(0.02,0.16,time)
		Phase.ARRIVE: alpha = 1.0-smoothstep(0,0.22,time)
		Phase.DESCENT: alpha = 1.0-smoothstep(1.65,2.2,time)
	canvas.draw_rect(Rect2(0,0,1280,720),Color(DARK,alpha))
	if phase!=Phase.DESCENT:
		return
	var fade := smoothstep(0,0.25,time)*(1.0-smoothstep(1.43,1.85,time))
	if fade<=0:
		return
	var depth:int = game.depth
	var progress := smoothstep(0.24,0.99,time)
	var center := Vector2(640,412)
	var spacing:float = 720.0/(game.DEPTHS.size()-1)
	var destination := center+Vector2.RIGHT*(-360+spacing*(depth-1))
	var marker := destination-Vector2.RIGHT*spacing*(1-progress)
	# Receding pointed arches and drifting cinders frame the depth markers.
	for i in 8:
		var w := 565.0-i*51+progress*24
		var top := 370.0-w*0.77
		for side in [-1,1]:
			var path := PackedVector2Array([Vector2(640+w*side,720)])
			for j in 33:
				var t := j/32.0
				path.append(Vector2(640+side*w*(1-t*t),lerpf(438,top,t)))
			canvas.draw_polyline(path,Color("421822",fade*0.25),9,true)
			canvas.draw_polyline(path,Color("883b38",fade*0.23),1,true)
	for i in 64:
		var pos := Vector2((i*317)%1280,fposmod(i*173-time*(20+i%32),720))
		canvas.draw_circle(pos,1+i%3*0.33,Color(EMBER,fade*(0.19+0.12*sin(i+time*3))))
	_label("D E S C E N D I N G",Vector2(640,189),500,16,Color(GOLD,fade))
	_label(game.DEPTHS[depth-1],Vector2(640,260),880,54,Color(IVORY,fade))
	var first := center-Vector2.RIGHT*360
	canvas.draw_line(first,first+Vector2.RIGHT*720,Color(BRASS,fade*0.54),2)
	canvas.draw_line(first,marker,Color(EMBER,fade),3)
	for i in range(game.DEPTHS.size()):
		var p := first+Vector2.RIGHT*spacing*i
		var c := Color(GOLD if i+1<=depth else MUTED,fade*(1.0 if i+1<=depth else 0.56))
		_diamond(p,31,c)
		_diamond(p,29,Color(DARK,fade))
		if i+1==depth:
			_diamond(p,26,Color("7e1d29",fade*progress))
		_label(str(i+1),p,36,21,c)
	for r in range(24,5,-4):
		canvas.draw_circle(marker+Vector2.UP*49,r,Color(EMBER,0.07*fade))
	_diamond(marker+Vector2.UP*49,9,Color(EMBER,fade))
	_diamond(marker+Vector2.UP*49,4,Color(IVORY,fade))
	_label("DEPTH   %d  /  %d" % [depth,game.DEPTHS.size()],Vector2(640,517),450,21,Color(GOLD,fade))
	if game.omens.curse!="":
		_label("CURSE   /   "+game.omens.curse.to_upper(),Vector2(640,577),560,18,Color(Color("eca2ff"),fade))
