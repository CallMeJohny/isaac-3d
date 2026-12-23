extends "res://hud.gd"

const LENGTH = 6.4
const WORDS = [
	["At dusk the bells rang under the hill.","Nine doors opened. One vessel answered."],
	["My reflection reached out. I took its hand.","The bells became a steady beep. I opened my eyes."],
	["The hill swallowed another name.","Far below, a single bell began again."]]
var t := 0.0
var scene := 0
var done: Callable

func _ready():
	super._ready()
	layer = 40
	hide()

func start(id,action):
	scene = id
	done = action
	get_parent().state = "story"
	t = 0.0
	show()
	canvas.queue_redraw()
	get_parent().score.effect("ring")

func skip():
	hide()
	done.call()

func _process(dt):
	if visible:
		t += dt
		if t>=LENGTH:
			skip()
		else:
			canvas.queue_redraw()

func _paint():
	if not visible:
		return
	var f := smoothstep(0,LENGTH,t)
	var rise := f if scene==1 else 1-f
	var sky := Color("431328").lerp(Color("f89d68") if scene==1 else Color("ad3740"),rise)
	var moon := Vector2(640,414-rise*211)
	canvas.draw_rect(Rect2(Vector2.ZERO,canvas.size),sky)
	for j in range(9,0,-1):
		canvas.draw_circle(moon,98+j*25,Color("ffd2870c"))
	canvas.draw_circle(moon,94,Color("ffe1a0"))
	if scene==2:
		# An eclipse and falling cinders accompany a failed descent.
		canvas.draw_circle(moon+Vector2(103*(1-f),-9),91,Color("260d21"))
		for j in 17:
			var a = j*TAU/17+f*0.23
			var p = moon+Vector2.from_angle(a)*(99+f*62)
			_diamond(p,3+2*sin(t*4+j),Color("ff643e"))
	elif scene==1:
		# A flock lifts through the open gate at sunrise.
		for j in 11:
			var p = Vector2(310+j*45+f*232,389-f*212+sin(j*3.4)*43)
			for side in [-1,1]:
				var wing = p+Vector2(side*(10+j%5),sin(t*6+j)*7-3)
				canvas.draw_line(p,wing,INK,2.4,true)
				canvas.draw_line(wing,wing+Vector2(side*5,4),INK,1.5,true)
	for j in 35:
		var x := fposmod(j*129.3+t*12,1280)
		canvas.draw_circle(Vector2(x,90+fposmod(j*47.7-t*18,380)),1+j%3,Color("fff1bd9a"))
	for j in 4:
		var path := PackedVector2Array([Vector2(0,660)])
		var ink = sky.darkened(0.37+j*0.16)
		for x in range(0,1290,8):
			var u = x+f*62*(j+1)
			var y = 309+j*61+43*sin(u*0.009+j*3)+23*cos(u*0.018-j)+8*sin(u*0.049)
			path.append(Vector2(x,y))
			if j==1 and x%64==0 and abs(x-640)>140:
				var h = 70+43*cos(x*2)
				canvas.draw_rect(Rect2(x-12,y-h,24,h+32),ink)
				canvas.draw_colored_polygon(PackedVector2Array([Vector2(x-16,y-h),Vector2(x,y-h-46),Vector2(x+16,y-h)]),ink)
				canvas.draw_rect(Rect2(x-2,y-h+10,4,19),GOLD)
		path.append(Vector2(1288,660))
		canvas.draw_colored_polygon(path,ink)
	# The iron gate parts on descent and closes on defeat.
	for side in [-1,1]:
		var edge = 640+side*(4+rise*225)
		for j in 7:
			var x = edge+side*j*86
			canvas.draw_rect(Rect2(x-10,63,20,565),Color("190f1c"))
			_diamond(Vector2(x,137+24*sin(j)),18,BRASS)
		for y in [101,471]:
			canvas.draw_rect(Rect2(minf(edge,edge+side*660),y,660,14),Color("190f1c"))
	canvas.draw_rect(Rect2(0,0,1280,75),INK)
	canvas.draw_rect(Rect2(0,547,1280,173),Color("100912"))
	canvas.draw_line(Vector2(0,547),Vector2(1280,547),BRASS,2)
	_label(WORDS[scene][int(f>=0.5)],Vector2(640,600),1160,26,IVORY)
	_label("Space   /   Skip",Vector2(640,670),300,15,GOLD)
	canvas.draw_rect(Rect2(Vector2.ZERO,canvas.size),Color(0,0,0,1-smoothstep(0,0.44,minf(t,LENGTH-t))))
