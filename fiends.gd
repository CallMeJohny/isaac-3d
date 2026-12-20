extends RefCounted

const M = preload("models.gd")
const DARK = "110d15"
const IRON = "413b43"
const EDGE = "938477"
const BRASS = "cb9148"
const TUSK = "ead1a0"
const RED = "9a1022"
const RAW = "ce3d37"
const COAL = "ff5a14"
const MAGIC = "ff3867"

class Rig extends Node3D:
	var phase := 0.0
	var kind: String
	var head: Node3D
	var jaw: Node3D
	var halo: Node3D
	var limbs: Array[Node3D] = []
	var weapon: Node3D
	var previous: Vector3
	var stride := 0.0
	var power := 0.0

	func _ready() -> void:
		phase = float(get_instance_id() % 101) * 0.06
		previous = global_position

	func _process(dt: float) -> void:
		phase += dt * 3.2
		if halo:
			halo.rotation.z += dt * 0.53
			position.y = 0.077*sin(phase)
			head.rotation.z = 0.12*sin(phase*0.68)
			for i in 2:
				limbs[i].rotation.x = 0.21*sin(phase+i*1.6)
			return
		var origin: Vector3 = get_parent_node_3d().global_position
		var step := previous.distance_to(origin)
		previous = origin
		power = move_toward(power,clampf(step/maxf(dt,0.001),0,1),dt*8)
		stride += step * (4.8 if jaw else 3.7)
		position.y = 0.018*sin(phase) + 0.052*absf(sin(stride))*power
		head.rotation.y = 0.086*sin(phase)
		if jaw:
			jaw.rotation.x = 0.2 + 0.18*sin(phase*2.35)
			head.rotation.x = -0.15 + 0.084*sin(phase*1.7)
		else:
			weapon.rotation.x = 0.18*sin(phase) - 0.14*power*cos(stride)
		for i in limbs.size():
			var beat := sin(stride) * (1 if i in [0,3] else -1)
			limbs[i].rotation.x = beat*power*(0.39 if jaw else 0.25)

static func build(kind: String) -> Node3D:
	var root := Node3D.new()
	root.name = kind.capitalize()
	var r := Rig.new()
	root.add_child(r)
	r.kind = kind
	match kind:
		"hound": hound(r)
		"priest": priest(r)
		_: crusher(r)
	return root

# Octagonal tapered armour, skeletal joints and folded fabric.
static func taper(p: Node3D, c: String, x: float,y: float,z: float,
		w: float,h: float,d: float,top: float,glow := 0.0) -> Node3D:
	var key := "taper" + str(top)
	if not M.shapes.has(key):
		var mesh := CylinderMesh.new()
		mesh.radial_segments = 8
		mesh.bottom_radius = 1
		mesh.top_radius = top
		M.shapes[key] = mesh
	var m := M.part(p,c,x,y,z,w,h,d,glow)
	m.mesh = M.shapes[key]
	return m

static func loop(p: Node3D, c: String, x: float,y: float,z: float,
		w: float,h: float,thin := false) -> Node3D:
	var key := "loop" + str(thin)
	if not M.shapes.has(key):
		var mesh := TorusMesh.new()
		mesh.rings = 24 if thin else 12
		mesh.ring_segments = 6
		mesh.outer_radius = 1
		mesh.inner_radius = 0.935 if thin else 0.51
		M.shapes[key] = mesh
	var m := M.part(p,c,x,y,z,w,w,h,0.19)
	m.mesh = M.shapes[key]
	m.rotation.x = PI/2
	return m

static func hound(r: Rig) -> void:
	M.part(r,"661021",0,0.714,-0.047,0.29,0.287,0.676)
	M.part(r,RAW,0,0.854,0.256,0.352,0.386,0.349)
	for j in 6:
		var y := 1.15-j*0.057
		M.part(r,TUSK,0,y,0.268-j*0.146,0.084,0.181-j*0.012,0.104,0.0,true).rotation.x = -0.56
	for s in [-1,1]:
		for j in 4:
			M.part(r,TUSK,s*0.244,0.773-j*0.026,0.113-j*0.125,0.065,0.242-j*0.016,0.048).rotation.z = -s*0.31
		for front in [true,false]:
			var leg := M.pivot(r,s*0.263,0.808,0.305 if front else -0.433)
			r.limbs.append(leg)
			var sign_z := -1 if front else 1
			M.part(leg,RED,0,-0.089,0,0.161,0.292,0.193).rotation.x = -sign_z*0.23
			taper(leg,RAW,0,-0.149,sign_z*0.074,0.091,0.191,0.074,1.43).rotation.x = -sign_z*0.41
			taper(leg,TUSK,0,-0.449,sign_z*0.071,0.06,0.19,0.062,1.49).rotation.x = sign_z*0.44
			taper(leg,"612028",0,-0.641,0.024,0.094,0.114,0.093,0.7).rotation.x = -0.26
			M.part(leg,DARK,0,-0.718,0.085,0.129,0.083,0.164)
			for j in [-1,0,1]:
				M.part(leg,TUSK,j*0.069,-0.741,0.212,0.036,0.098,0.048,0.0,true).rotation.x = 1.84
	r.head = M.pivot(r,0,0.921,0.471)
	var h := r.head
	M.part(h,RED,0,0.064,0.068,0.326,0.314,0.315)
	taper(h,TUSK,0,0.102,0.143,0.278,0.19,0.22,0.86,0.09)
	taper(h,TUSK,0,0.028,0.357,0.206,0.192,0.095,0.76,0.12).rotation.x = PI/2
	M.box(h,DARK,0,0.069,0.546,0.151,0.079,0.035)
	r.jaw = M.pivot(h,0,-0.092,0.149)
	M.box(r.jaw,RED,0,-0.089,0.178,0.262,0.086,0.366)
	for s in [-1,1]:
		M.part(h,"4a1820",s*0.235,0.253,-0.021,0.118,0.238,0.112,0.0,true).rotation.z = -s*0.64
		M.part(h,DARK,s*0.175,0.15,0.308,0.126,0.097,0.062).rotation.z = s*0.37
		M.part(h,COAL,s*0.161,0.15,0.36,0.071,0.029,0.029,2.4).rotation.z = s*0.41
		M.box(r.jaw,TUSK,s*0.131,-0.122,0.17,0.045,0.07,0.385)
		for j in 4:
			M.part(h,TUSK,s*0.144,-0.084,0.477-j*0.079,0.038,0.093 if j==0 else 0.055,0.036,0.12,true).rotation.x = PI
			M.part(r.jaw,TUSK,s*0.12,-0.034,0.356-j*0.076,0.031,0.062,0.031,0.0,true)

static func priest(r: Rig) -> void:
	taper(r,"30182e",0,0.79,0,0.428,0.594,0.32,0.47)
	taper(r,RED,0,0.907,0,0.352,0.547,0.323,0.5)
	for j in 10:
		var fold := M.pivot(r,0,0,0)
		fold.rotation.y = j*TAU/10
		var length := 0.53+0.062*sin(4.32*j)
		taper(fold,"291829" if j%2 else "48182c",0,1.33-length,0.294,0.13,length,0.059,0.54).rotation.x = -0.16
	taper(r,"271323",0,1.344,0,0.552,0.218,0.343,0.36)
	taper(r,BRASS,0,1.145,0,0.556,0.019,0.346,0.95,0.18)
	M.box(r,RED,0,0.846,0.377,0.207,1.084,0.029).rotation.x = -0.126
	for s in [-1,1]:
		M.box(r,BRASS,s*0.091,0.84,0.399,0.017,1.085,0.016,0.26).rotation.x = -0.126
		var arm := M.pivot(r,s*0.306,1.294,0)
		r.limbs.append(arm)
		taper(arm,"451228",s*0.197,-0.093,0.04,0.217,0.251,0.194,0.49).rotation.z = s*1.05
		taper(arm,BRASS,s*0.395,-0.201,0.044,0.217,0.034,0.202,0.95).rotation.z = s*1.05
		M.box(arm,TUSK,s*0.432,-0.089,0.182,0.117,0.078,0.151)
		for j in 4:
			M.box(arm,TUSK,s*(0.397+j*0.029),-0.041,0.269,0.022,0.128,0.029).rotation.x = 0.51
		M.part(arm,MAGIC,s*0.454,0.167,0.181,0.076,0.091,0.076,2.21)
		loop(arm,BRASS,s*0.454,0.167,0.181,0.143,0.143,true)
	r.head = M.pivot(r,0,1.629,0)
	var h := r.head
	taper(h,"391728",0,0.062,0,0.361,0.336,0.31,0.32)
	M.part(h,DARK,0,-0.017,0.144,0.292,0.324,0.194)
	taper(h,TUSK,0,-0.036,0.309,0.077,0.234,0.043,2.93,0.19)
	for s in [-1,1]:
		M.box(h,DARK,s*0.09,0.043,0.4,0.123,0.061,0.043).rotation.z = s*0.36
		M.box(h,MAGIC,s*0.09,0.044,0.42,0.087,0.028,0.024,2.4).rotation.z = s*0.36
		M.box(h,RED,s*0.068,-0.073,0.395,0.027,0.198,0.021).rotation.z = -s*0.205
	M.box(h,BRASS,0,0.151,0.431,0.096,0.096,0.029,0.44).rotation.z = PI/4
	r.halo = M.pivot(r,0,1.665,-0.208)
	loop(r.halo,BRASS,0,0,0,0.443,0.443,true)
	for i in 12:
		var a := i*TAU/12
		M.part(r.halo,BRASS,0.46*sin(a),0.46*cos(a),0,0.036,0.092,0.029,0.36,true).rotation.z = -a

static func crusher(r: Rig) -> void:
	taper(r,"492029",0,1.591,0,0.411,0.552,0.327,1.47)
	taper(r,"452c2a",0,0.928,0,0.534,0.318,0.412,0.76)
	taper(r,DARK,0,1.195,0,0.478,0.101,0.387,1.02)
	M.box(r,BRASS,0,1.195,0.384,0.239,0.184,0.05)
	M.box(r,RED,0,0.762,0.411,0.359,0.659,0.051)
	for s in [-1,1]:
		var leg := M.pivot(r,s*0.293,0.856,0)
		r.limbs.append(leg)
		taper(leg,DARK,0,-0.302,0,0.168,0.335,0.175,1.26)
		taper(leg,IRON,0,-0.474,0,0.155,0.243,0.179,1.29)
		taper(leg,EDGE,0,-0.274,0,0.212,0.033,0.222,1.0)
		M.box(leg,DARK,0,-0.741,0.071,0.372,0.224,0.484)
		M.box(leg,IRON,0,-0.738,0.229,0.378,0.216,0.21)
		M.part(r,"8e3431",s*0.654,1.8,0,0.288,0.449,0.301)
		taper(r,IRON,s*0.631,2.054,0,0.405,0.174,0.44,0.76)
		taper(r,EDGE,s*0.631,1.904,0,0.421,0.038,0.448,0.96)
		for j in 3:
			M.part(r,EDGE,s*(0.441+j*0.216),2.338,0,0.107,0.194,0.103,0.0,true).rotation.z = -s*j*0.27
			M.part(r,BRASS,s*(0.413+j*0.219),2.018,0.407-j%2*-0.026,0.044,0.044,0.046,0.2)
		var arm := M.pivot(r,s*0.739,1.659,0)
		if s == -1:
			r.weapon = arm
		taper(arm,IRON,0,-0.213,0.149,0.21,0.291,0.208,1.16).rotation.x = -0.63
		M.box(arm,DARK,0,-0.468,0.352,0.332,0.341,0.339)
		for j in 3:
			M.box(arm,EDGE,0,-0.367-j*0.092,0.504,0.286,0.065,0.091)
		for j in 7:
			var link := loop(r,EDGE,s*(0.577-0.087*j),2.047-j*0.083,0.455+0.052*(j%2),0.075,0.113)
			link.rotation.z = -s*0.781
			link.rotation.y = (j%2)*0.95
	loop(r,BRASS,0,1.475,0.49,0.138,0.138)
	r.head = M.pivot(r,0,2.348,0.085)
	var h := r.head
	taper(h,DARK,0,0,0,0.385,0.351,0.348,0.71)
	taper(h,IRON,0,0.202,0,0.34,0.149,0.342,0.64)
	M.box(h,DARK,0,0.046,0.31,0.49,0.108,0.062)
	for s in [-1,1]:
		M.box(h,COAL,s*0.112,0.047,0.342,0.156,0.034,0.018,2.6).rotation.z = s*0.16
		M.box(h,EDGE,s*0.131,0.135,0.343,0.259,0.055,0.043).rotation.z = s*0.16
	for j in range(-2,3):
		M.box(h,EDGE,j*0.078,-0.119,0.348,0.044,0.258,0.046)
	var tool := M.pivot(r.weapon,0,-0.464,0.347)
	tool.rotation.x = 0.42
	M.box(tool,"642f23",0,0.29,0,0.124,1.768,0.137)
	M.box(tool,IRON,0,0.959,0,0.597,0.533,0.535)
	for s in [-1,1]:
		M.box(tool,EDGE,s*0.254,0.959,0,0.094,0.557,0.592)
		for j in [-1,1]:
			M.part(tool,EDGE,s*0.15,0.959+0.132*j,0.355,0.094,0.159,0.097,0.0,true).rotation.x = PI/2
