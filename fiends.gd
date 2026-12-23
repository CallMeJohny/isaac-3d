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
		if not jaw and not weapon:
			animate_flesh()
			return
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

	func animate_flesh() -> void:
		match kind:
			"leech":
				head.rotation.x = -0.57 + 0.17*sin(phase*1.6)
				head.rotation.z = 0.17*cos(phase)
				for i in limbs.size():
					var wave := sin(phase*2+stride-i*0.83)
					limbs[i].scale.x = 1+0.08*wave
					limbs[i].position.x = 0.021*i*wave
			"widow":
				head.rotation.z = 0.14*sin(phase)+0.085*sin(phase*3)
				head.position.y = 1.49+0.036*cos(phase)
				for i in limbs.size():
					var t := stride*1.7 + PI*(i%2) + (2.9 if i>3 else 0.0)
					limbs[i].rotation.x = 0.035*sin(phase+i)+0.29*power*cos(t)
					limbs[i].position.y = 0.65+0.138*power*maxf(0,sin(t))
			"harrow":
				for i in limbs.size():
					var a := phase*1.42+stride-i*0.54
					limbs[i].rotation.z = 0.105*sin(a)
					limbs[i].position.x = i*0.017*sin(a)
					limbs[i].rotation.y = (0.057+0.134*power)*cos(a)
				head.position.x = limbs.back().position.x
				head.rotation.x = 0.23+0.126*sin(phase)
			"heart":
				var beat := pow(maxf(0,sin(phase*2.7)),6) + 0.52*pow(maxf(0,sin(phase*2.7-1.6)),9)
				head.scale = Vector3(1+0.102*beat,1-0.058*beat,1+0.12*beat)
				head.rotation.z = -0.176+0.057*sin(phase)
				for i in limbs.size():
					limbs[i].rotation.z = (1 if i%2 else -1)*(0.082*beat+0.043*sin(phase+i))

static func build(kind: String) -> Node3D:
	var root := Node3D.new()
	root.name = kind.capitalize()
	var r := Rig.new()
	root.add_child(r)
	r.kind = kind
	match kind:
		"hound": hound(r)
		"priest": priest(r)
		"leech": leech(r)
		"widow": widow(r)
		"harrow": harrow(r)
		"heart": heart(r)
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

# A single indexed mesh per moving section. Each path is a series of
# cross sections (x, y, z, radius), with transported axes around bends.
class Anatomy extends MeshInstance3D:
	var verts := PackedVector3Array()
	var colors := PackedColorArray()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()

	func tube(color: String, path: Array, n := 9, flatten := 1.0) -> void:
		var tint := Color(color)
		var u := Vector3.RIGHT
		for i in path.size():
			var a: Vector4 = path[maxi(0,i-1)]
			var b: Vector4 = path[mini(path.size()-1,i+1)]
			var c: Vector4 = path[i]
			var axis := Vector3(b.x-a.x,b.y-a.y,b.z-a.z).normalized()
			if absf(axis.dot(u))>0.99:
				u = Vector3.UP if absf(axis.y)<0.95 else Vector3.FORWARD
			var v := axis.cross(u).normalized()
			u = v.cross(axis)
			var start := verts.size()
			for k in n:
				var ang := TAU*k/n
				var offset := u*cos(ang)+v*sin(ang)*flatten
				verts.append(Vector3(c.x,c.y,c.z)+offset*c.w*(1+0.043*sin(7*k+3*i)))
				normals.append((u*cos(ang)+v*sin(ang)/flatten).normalized())
				colors.append(tint.darkened(0.083+0.075*cos(k*8.6+i*2.7)))
				if i:
					var f := start+k
					var g := start+(k+1)%n
					indices.append_array([f-n,f,g-n,g-n,f,g])

	func _ready() -> void:
		if verts.is_empty():
			return
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_NORMAL] = normals
		arrays[Mesh.ARRAY_COLOR] = colors
		arrays[Mesh.ARRAY_INDEX] = indices
		var geom := ArrayMesh.new()
		geom.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.roughness = 0.39
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		geom.surface_set_material(0,mat)
		mesh = geom
		verts.clear()
		colors.clear()
		indices.clear()
		normals.clear()

static func tissue(p: Node3D,x := 0.0,y := 0.0,z := 0.0) -> Anatomy:
	var a := Anatomy.new()
	p.add_child(a)
	a.position = Vector3(x,y,z)
	return a

static func fangs(a: Anatomy, count: int, radius: float, z: float, twist: float) -> void:
	for i in count:
		var t := TAU*i/count
		var x := sin(t)
		var y := cos(t)
		var size := radius*(0.43+0.19*sin(i*7.23))
		a.tube(TUSK,[Vector4(radius*x,radius*y,z,radius*0.123),
			Vector4(radius*(x+y*twist)*0.84,radius*(y-x*twist)*0.84,z+radius*0.23,radius*0.082),
			Vector4(x*size,y*size,z+radius*0.15,0.001)],7)

static func leech(r: Rig) -> void:
	for j in 8:
		var w := 0.355-j*j*0.0058
		var ring := tissue(r,0,w*0.97,0.256-0.155*j)
		r.limbs.append(ring)
		ring.tube("8b2131" if j%2 else "681129",[Vector4(0,0,-0.202,0),Vector4(0,0,-0.124,w*0.81),Vector4(0,0,-0.035,w),Vector4(0,0,0.045,w*0.96),Vector4(0,0,0.184,0)],18)
		for s in [-1,1]:
			ring.tube("b08865",[Vector4(s*w*0.81,0,0,0.049),Vector4(s*w*1.27,-0.101,0.04,0.031),Vector4(s*w*1.35,-w,0.162,0)])
			ring.tube("451323",[Vector4(s*w*0.63,w*0.63,0,0.056),Vector4(s*w,w*0.98,-0.17,0)])
	var h := tissue(r,0,0.593,0.367)
	r.head = h
	h.tube("981529",[Vector4(0,0,-0.4,0.19),Vector4(0,0,-0.139,0.316),Vector4(0,0,0.081,0.419),Vector4(0,0,0.185,0.378),Vector4(0,0,0.202,0.304)],28)
	M.part(h,"17030b",0,0,0.088,0.343,0.343,0.121)
	fangs(h,21,0.334,0.183,0.12)
	fangs(h,15,0.212,0.21,-0.15)
	M.part(h,COAL,0,0,0.201,0.056,0.056,0.011,1.3)

static func widow(r: Rig) -> void:
	var chest := tissue(r)
	chest.tube("a77367",[Vector4(0,0.5,-0.031,0.24),Vector4(0,0.808,0.034,0.129),Vector4(0,1.014,0.111,0.221),Vector4(0,1.202,0.152,0.287),Vector4(0,1.266,0.163,0.107),Vector4(0,1.479,0.244,0.075)],16,0.66)
	M.part(r,"31131f",0,0.625,-0.288,0.424,0.427,0.626)
	for s in [-1,1]:
		for i in 4:
			var leg := tissue(r,0,0.65,0)
			r.limbs.append(leg)
			var z := 0.37-0.294*i
			var x: float = s*(0.703+sin(i)*0.176)
			var y := 0.64-0.083*i
			leg.tube("431928",[Vector4(s*0.188,0,z*0.51,0.124),Vector4(x*0.73,y*0.62,z,0.081),Vector4(x,y,z*1.21,0.061),Vector4(x*1.079,y-0.15,z*1.36,0.079),Vector4(x*1.29,-0.317,z*1.63,0.037),Vector4(x*1.238,-0.672,z*1.75,0)])
			leg.tube(TUSK,[Vector4(x,y-0.063,z*1.21,0.079),Vector4(x*1.061,y+0.177,z*1.26,0)])
			chest.tube("e4b899",[Vector4(s*0.198,1.161-0.062*i,0.16,0.034),Vector4(s*0.141,1.139-0.059*i,0.28,0.029),Vector4(s*0.041,1.124-0.056*i,0.316-0.016*i,0.017)])
		chest.tube("985857",[Vector4(s*0.2,1.191,0.143,0.095),Vector4(s*0.365,0.86,0.299,0.054),Vector4(s*0.292,0.975,0.503,0.067),Vector4(s*0.212,1.12,0.668,0.033)])
		for j in 4:
			var x: float = s*(0.16+j*0.029)
			chest.tube(TUSK,[Vector4(s*0.209,1.097,0.639,0.031),Vector4(x,1.154,0.727,0.019),Vector4(x*0.77,1.082,0.801,0)])
	var face := tissue(r,0,1.49,0.265)
	r.head = face
	face.tube("c6a889",[Vector4(0,-0.18,0.065,0),Vector4(0,-0.121,0.049,0.1),Vector4(0,0,0,0.179),Vector4(0,0.156,-0.024,0.159),Vector4(0,0.227,-0.026,0.002)],19)
	for s in [-1,1]:
		for i in 3:
			M.part(face,DARK,s*(0.059+0.032*i),0.02+i*0.042,0.158-i*0.029,0.045,0.041,0.028)
			M.part(face,MAGIC,s*(0.059+0.032*i),0.02+i*0.042,0.183-i*0.029,0.021,0.018,0.015,1.46)
		face.tube("240f16",[Vector4(s*0.132,0.17,0.022,0.072),Vector4(s*0.209,0.019,-0.038,0.09),Vector4(s*0.256,-0.379,0.05,0)])
	M.box(face,RED,0,-0.071,0.167,0.171,0.022,0.015)
	for i in 5:
		M.box(face,DARK,0.033*(i-2),-0.071,0.178,0.011,0.058,0.009).rotation.z = 0.36 if i%2 else -0.36

static func harrow(r: Rig) -> void:
	for i in 12:
		var y := 0.302+maxf(0,i-4)*0.263
		var z := -1.32+minf(i,5)*0.281
		var section := tissue(r,0,y,z)
		r.limbs.append(section)
		var w := 0.224+0.026*i
		M.part(section,"641729",0,0,0,w,0.304,0.352)
		for s in [-1,1]:
			var x: float = w*s
			section.tube("c6ae8f",[Vector4(0,0,-0.312,0.117),Vector4(x*0.794,0.054,-0.197,0.108),Vector4(x*1.04,0.038,0.08,0.081),Vector4(x*0.706,-0.04,0.284,0.056),Vector4(x*0.214,-0.118,0.392,0)])
			if i<6:
				section.tube("917769",[Vector4(x*0.74,0,0,0.087),Vector4(x*1.96,0.188,0.068,0.066),Vector4(x*2.35,0.067,0.195,0.048),Vector4(x*2.56,-y,0.343,0)])
			else:
				section.tube(TUSK,[Vector4(x,0,0,0.094),Vector4(x*1.46,0.122,0.095,0.059),Vector4(x*1.914,0.149,0.354,0.086),Vector4(x*2.04,0.037,0.523,0.048),Vector4(x*1.792,-0.198,0.727,0)])
		section.tube("d8b88b",[Vector4(0,0,-0.23,0.132),Vector4(0,0.124,-0.457,0.079),Vector4(0,0.336,-0.615,0)])
	var h := tissue(r,0,2.411,0.306)
	r.head = h
	h.tube("d2bf9e",[Vector4(0,-0.31,0,0.157),Vector4(0,-0.03,0,0.436),Vector4(0,0.238,-0.079,0.412),Vector4(0,0.413,-0.104,0.016)],22,0.83)
	M.part(h,DARK,0,-0.201,0.27,0.262,0.213,0.113)
	for s in [-1,1]:
		h.tube("b89572",[Vector4(0.249*s,0.185,0,0.142),Vector4(0.491*s,0.254,-0.154,0.11),Vector4(0.603*s,0.523,-0.194,0.074),Vector4(0.49*s,0.741,-0.128,0)])
		h.tube(TUSK,[Vector4(0.263*s,-0.092,0.114,0.117),Vector4(0.436*s,-0.202,0.316,0.109),Vector4(0.366*s,-0.457,0.482,0.056),Vector4(0.091*s,-0.537,0.576,0)])
		M.part(h,DARK,s*0.182,0.071,0.285,0.166,0.129,0.085)
		M.part(h,COAL,s*0.182,0.081,0.359,0.059,0.036,0.031,2.12)
		for j in 4:
			var x: float = s*(0.024+0.055*j)
			h.tube(TUSK,[Vector4(x,-0.09,0.364,0.038),Vector4(x,-0.153,0.397,0.026),Vector4(x*0.85,-0.24-0.017*j,0.392,0)])

static func heart(r: Rig) -> void:
	var core := tissue(r,0,1.58,0)
	r.head = core
	core.tube("a9192c",[Vector4(-0.175,-1.123,0,0.003),Vector4(-0.175,-0.898,0,0.315),Vector4(-0.078,-0.543,0.058,0.584),Vector4(0,-0.196,0.05,0.763),Vector4(0,0.334,0,0.898),Vector4(0.016,0.672,-0.078,0.711),Vector4(0,0.814,-0.087,0.219)],34,0.76)
	for s in [-1,1]:
		M.part(core,"96132c",s*0.383,0.568,-0.041,0.496,0.483,0.578)
		core.tube("781a30",[Vector4(s*0.141,0.625,-0.015,0.206),Vector4(s*0.204,1.187,-0.062,0.184),Vector4(s*0.493,1.337,-0.161,0.135),Vector4(s*0.892,1.208,-0.305,0.106),Vector4(s*0.973,0.601,-0.406,0.057)])
		for i in 5:
			var y := 0.669-i*0.253
			var z := 0.671-absf(y)*0.211
			core.tube("58132c",[Vector4(0,y-0.22,z,0.039),Vector4(s*0.295,y-0.109,z+0.019,0.036),Vector4(s*0.442,y+0.023,z-0.059,0.023),Vector4(s*0.717,y+0.246,z-0.231,0)])
		for i in 3:
			var limb := tissue(r,0,1.462,-0.237)
			r.limbs.append(limb)
			var x: float = s*(0.899+0.223*i)
			var z := 0.728-0.723*i
			limb.tube("652237",[Vector4(0,0,0,0.23),Vector4(x*0.65,-0.419,z*0.236,0.151),Vector4(x,-0.657,z*0.71,0.142),Vector4(x*1.117,-1.344,z,0.066),Vector4(x*1.29,-1.479,z+0.241,0)])
			limb.tube(TUSK,[Vector4(x,-0.714,z*0.71,0.125),Vector4(x*1.205,-0.43,z*0.945,0.052),Vector4(x*1.186,-0.229,z,0)])
	for j in 6:
		for s in [-1,1]:
			var rib := tissue(r,0,1.104+0.235*j,-0.473)
			r.limbs.append(rib)
			var x: float = s*(0.784+0.254*sin(j*0.74))
			rib.tube("d6b897",[Vector4(0,0,0,0.122),Vector4(x*0.634,0.137,-0.066,0.112),Vector4(x,0.144,0.485,0.098),Vector4(x*0.903,-0.018,0.959,0.081),Vector4(x*0.604,-0.141,1.178,0.041),Vector4(x*0.365,-0.236,1.244,0)])
	for j in 7:
		var x := (j-3)*0.238
		core.tube("c1957c",[Vector4(x*0.594,0.637,-0.214,0.107),Vector4(x*1.113,1.166,-0.273,0.068),Vector4(x*1.536,1.651-absf(x)*0.213,-0.257,0)])
	M.part(core,DARK,0,0.018,0.63,0.341,0.373,0.114)
	fangs(core,24,0.341,0.707,0.147)
	M.part(core,COAL,0,0,0.739,0.148,0.147,0.063,1.31)
	M.part(core,DARK,0,0,0.798,0.032,0.119,0.014)
