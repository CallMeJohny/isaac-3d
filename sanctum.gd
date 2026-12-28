extends RefCounted
const M = preload("models.gd")

static func build(parent,mode,altar):
	if mode in ["Gold Room","Sacrifice","Shop"]:
		var room := M.pivot(parent,0,0,0)
		room.name = mode
		_hall(room,mode)
		return
	if mode!="Secret Room":
		return
	var hue = "6fffdc"
	var base = M.pivot(parent,altar.x,0,altar.z)
	var glow = OmniLight3D.new()
	glow.light_color = Color(hue)
	glow.light_energy = 2.8
	glow.omni_range = 5.2
	glow.position.y = 2.1
	base.add_child(glow)
	for i in 30:
		var a = TAU*i/30
		var point = M.pivot(base,cos(a)*1.6,0.028,sin(a)*1.6)
		point.rotation.y = -a
		M.box(point,hue,0,0,0,0.035,0.014,0.28,1.25)
		if i%3==0:
			M.box(point,hue,0.14,0,0,0.18,0.017,0.018,1.5)
	for j in 18:
		var a = j*TAU/18
		var h = 0.29+0.19*sin(j*4.2)
		var crystal = M.part(base,hue,cos(a)*2.8,h+0.42,sin(a)*2.8,0.12,h,0.12,0.64,true)
		var t = crystal.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		t.tween_property(crystal,"position:y",h+1.24,1.3+h)
		t.tween_property(crystal,"position:y",h+0.42,1.3+h)

const GILT = "e9ad3c"
const BRONZE = "a2622e"
const IRON = "352c3c"
const EMBER = "ff5123"

static func _ring(p: Node3D, y: float, radius: float, width: float, color: String, glow := 0.0) -> Node3D:
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius-width
	mesh.outer_radius = radius+width
	mesh.rings = 48
	mesh.ring_segments = 6
	var ring := M.part(p,color,0,y,0,1,1,1,glow)
	ring.mesh = mesh
	return ring

static func _hall(root: Node3D, mode: String):
	var gold := mode=="Gold Room"
	var market := mode=="Shop"
	var trim := GILT if gold else (BRONZE if market else IRON)
	var cloth := "47174e" if gold else ("145050" if market else "700c22")
	# The four main aisles run through the gaps between the columns.
	for s in [-1,1]:
		for t in [-1,1]:
			var pillar := M.pivot(root,6.65*s,0,3.35*t)
			M.box(pillar,"683717" if gold else ("583326" if market else "241925"),0,2.7,0,0.77,5.4,0.77)
			for level in [0.19,0.57,4.76,5.15]:
				var size := 1.15 if level<0.5 or level>5 else 0.98
				M.box(pillar,trim,0,level,0,size,0.35,size)
				M.box(pillar,cloth,0,level,0,size+0.03,0.09,size+0.03)
			for i in 4:
				var face := M.pivot(pillar,0,0,0)
				face.rotation.y = PI*i/2
				M.box(face,trim,0,2.68,0.41,0.58,3.84,0.1)
				M.box(face,"ffcf58" if gold else (GILT if market else EMBER),0,2.68,0.47,0.059,3.47,0.03,0.52)
				M.box(face,cloth,0,2.36,0.49,0.37,0.37,0.08).rotation.z = PI/4
			var wall := M.pivot(root,4.1*s,0,5.62*t)
			if t>0:
				wall.rotation.y = PI
			if market:
				_stall(wall)
			else:
				_banner(wall,gold,cloth,trim)
			var side := M.pivot(root,9.79*s,0,3.73*t)
			side.rotation.y = -PI/2*s
			_banner(side,gold,cloth,trim)
		if gold:
			M.box(root,BRONZE,0,5.12,s*5.61,19.5,0.42,0.41)
			M.box(root,GILT,0,4.89,s*5.61,19.5,0.075,0.43,0.28)
	if gold or market:
		var w := 11.6 if market else 7.3
		var h := 4.0 if market else 6.1
		for i in 5:
			M.box(root,[BRONZE,GILT,cloth,GILT,cloth][i],0,0.023+i*0.004,0,w-i*0.16,0.006,h-i*0.16)
		for s in [-1,1]:
			for i in range(-6,7):
				M.box(root,GILT,i*(w-1.08)/12,0.044,s*(h/2-0.39),0.17,0.005,0.17,0.12).rotation.y = PI/4
	if gold:
		_treasury(root)
	elif market:
		for x in [-4,0,4]:
			var pad := M.pivot(root,x,0,0)
			_ring(pad,0.054,1.22,0.027,GILT,0.3)
	else:
		_ritual(root)

static func _banner(p: Node3D, gold: bool, cloth: String, trim: String):
	M.box(p,cloth,0,3.04,0,2.36,3.61,0.12)
	M.box(p,trim,0,4.82,0.1,2.89,0.13,0.16)
	for s in [-1,1]:
		M.box(p,trim,s*1.07,3.02,0.086,0.056,3.53,0.054)
		M.box(p,trim,s*0.53,1.58,0.086,1.26,0.055,0.055).rotation.z = 0.56*s
	if gold:
		M.box(p,GILT,0,2.53,0.12,1.39,0.19,0.12,0.3)
		for i in range(-1,2):
			M.part(p,"ffcf51",i*0.45,3.1,0.15,0.36,0.51-0.17*absi(i),0.07,0.3,true).rotation.z = -i*0.38
			M.part(p,"ffd575",i*0.59,3.61-0.18*absi(i),0.15,0.092,0.092,0.068,0.8)
	elif trim==IRON:
		M.part(p,"e8492e",0,2.74,0.125,0.5,0.49,0.1,0.45)
		M.part(p,"e8492e",0,3.36,0.125,0.51,0.84,0.1,0.45,true)
	else:
		M.part(p,GILT,0,3.06,0.14,0.65,0.65,0.1,0.16)
		M.box(p,BRONZE,0,3.06,0.245,0.13,0.68,0.04)

static func _treasury(root: Node3D):
	for r in [1.71,2.17]:
		_ring(root,0.052,r,0.029,GILT,0.34)
	# A suspended crown repeats the gold door's insignia.
	for y in [3.69,3.83]:
		_ring(root,y,1.44,0.085,GILT,0.24)
	for i in 16:
		var rim := M.pivot(root,0,0,0)
		rim.rotation.y = i*TAU/16
		var h := 0.42 if i%2 else 0.61
		M.part(rim,GILT,0,3.78+h,1.44,0.31,h,0.085,0.22,true)
		M.part(rim,"ffdf88",0,3.78+2*h,1.44,0.081,0.081,0.081,0.72)
		M.box(rim,"b6134c",0,4.03,1.52,0.16,0.16,0.08,0.3).rotation.z = PI/4
		M.box(rim,GILT,0,0.051,1.93,0.24,0.009,0.24,0.22).rotation.y = PI/4
		if i%4==0:
			M.box(rim,BRONZE,0,5.39,1.44,0.044,1.22,0.044)
	# Low stacks of ingots flank the far ends of the room.
	for s in [-1,1]:
		for t in [-1,1]:
			for row in 4:
				for j in 5-row:
					M.box(root,GILT if j%2 else "c58727",s*(4.05+(j+row*0.5-2)*0.46),0.11+0.2*row,5.47*t,0.44,0.19,0.61,0.12)

static func _ritual(root: Node3D):
	for r in [1.34,2.55,2.75]:
		_ring(root,0.033,r,0.026,EMBER,0.95)
	for i in 7:
		var ray := M.pivot(root,0,0,0)
		ray.rotation.y = i*TAU/7
		M.box(ray,"f23522",0,0.029+i*0.001,2.55*cos(2*PI/7),5.10*sin(2*PI/7),0.008,0.046,0.77)
	for r in [1.89,2.11]:
		_ring(root,4.26,r,0.083,IRON)
	for i in 20:
		var hook := M.pivot(root,0,0,0)
		hook.rotation.y = TAU*(i+0.5)/20
		M.part(hook,"867684",0,3.92,2,0.169,0.41,0.169,0,true).rotation.x = PI
		M.part(hook,EMBER,0,4.23,2,0.215,0.046,0.215,1.2)
	for i in 4:
		var stand := M.pivot(root,0,0,0)
		stand.rotation.y = TAU*i/4+PI/4
		var chain := M.pivot(stand,0,4.31,2)
		for j in 9:
			var link := _ring(chain,j*0.196,0.098,0.026,"837383")
			link.rotation = Vector3(PI/2,j*PI/2,0)
			link.scale.z = 1.38
		for j in range(-1,2):
			var h := 0.43-0.15*absi(j)
			M.box(stand,"f1c491",0.17*j,h/2,1.9,0.14,h,0.14)
			M.part(stand,"ff9435",0.17*j,h+0.09,1.9,0.041,0.101,0.041,2.1,true)

static func _stall(p: Node3D):
	M.box(p,"321f24",0,1.69,0,3.04,3.29,0.14)
	for i in range(-4,5):
		var color := "d9c393" if i%2 else "32807c"
		M.box(p,color,i*0.35,3.66,0.55,0.348,0.11,1.48).rotation.x = 0.45
		M.part(p,color,i*0.35,3.29,1.21,0.174,0.223,0.063)
	for i in 3:
		M.box(p,"925731",0,0.82+i*0.79,0.14,3.08,0.14,0.42)
		for j in range(-3,4):
			var h := 0.15+0.035*posmod(j*2+i,4)
			var hue: String = ["61aca8","b04553","f2bc46","8d64b0"][posmod(i+j,4)]
			M.part(p,hue,j*0.38,0.89+i*0.79+h,0.21,0.136,h,0.129,0.16)
			M.box(p,GILT,j*0.38,0.93+i*0.79+2*h,0.21,0.11,0.10,0.11)
