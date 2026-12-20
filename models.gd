extends RefCounted

# Local +Z points forward. The outer node belongs to movement and knockback.
const INK = "100d16"
const HIDE = "5c1529"
const BLOOD = "a50519"
const MEAT = "e53236"
const BONE = "efd9af"
const EYE = "ff822b"
const STEEL = "96959d"
const GOLD = "dc9c44"
static var materials := {}
static var shapes := {}

class Puppet extends Node3D:
	var phase := 0.0
	var float_height := 0.0
	var frequency := 5.0
	var wings: Array[Node3D] = []
	var feet: Array[Node3D] = []
	var tail: Node3D

	func _ready() -> void:
		phase = float(get_instance_id() % 251) * 0.1

	func _process(delta: float) -> void:
		phase += delta * frequency
		position.y = float_height + (0.09 if float_height > 0 else 0.037) * sin(phase)
		rotation.x = -0.06 + 0.045 * cos(phase)
		for i in wings.size():
			wings[i].rotation.z = (-1 if i == 0 else 1) * (0.22 + 0.46 * sin(phase * 5))
		for i in feet.size():
			feet[i].position.z = 0.12 + (1 if i == 0 else -1) * 0.11 * sin(phase * 2)
		if tail:
			tail.rotation.y = 0.35 * sin(phase)

static func pivot(parent: Node3D, x: float, y: float, z: float) -> Node3D:
	var p := Node3D.new()
	parent.add_child(p)
	p.position = Vector3(x,y,z)
	return p

static func part(parent: Node3D, color: String, x: float, y: float, z: float,
		rx: float, ry: float, rz: float, glow := 0.0, cone := false) -> MeshInstance3D:
	if not shapes.has(cone):
		if cone:
			var spike := CylinderMesh.new()
			spike.top_radius = 0
			spike.bottom_radius = 1
			spike.radial_segments = 8
			shapes[cone] = spike
		else:
			var orb := SphereMesh.new()
			orb.radius = 1
			orb.height = 2
			orb.radial_segments = 12
			orb.rings = 7
			shapes[cone] = orb
	var key := color + str(glow)
	if not materials.has(key):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(color)
		mat.roughness = 0.42
		if glow > 0:
			mat.emission_enabled = true
			mat.emission = mat.albedo_color
			mat.emission_energy_multiplier = glow
		materials[key] = mat
	var m := MeshInstance3D.new()
	m.mesh = shapes[cone]
	m.material_override = materials[key]
	parent.add_child(m)
	m.position = Vector3(x,y,z)
	m.scale = Vector3(rx,ry,rz)
	return m

static func box(p: Node3D, c: String, x: float,y: float,z: float,w: float,h: float,d: float, light := 0.0) -> Node3D:
	if not shapes.has("box"):
		shapes["box"] = BoxMesh.new()
	var m := part(p,c,x,y,z,w,h,d,light)
	m.mesh = shapes["box"]
	return m

static func weapon(index: int) -> Node3D:
	var root := Node3D.new()
	var w := pivot(root,-0.46,0.64,0.46)
	box(w,"663929",0,0,0,0.127,0.134,0.63)
	match index:
		0:
			box(w,STEEL,0,0.04,0.25,0.111,0.087,0.62)
			for s in [-1,1]:
				box(w,"837780",s*0.215,0.046,0.309,0.496,0.092,0.089).rotation.y = s*0.46
				box(w,GOLD,s*0.423,0.046,0.205,0.085,0.113,0.092,0.25)
				box(w,BONE,s*0.212,0.086,0.09,0.494,0.018,0.018).rotation.y = -s*0.5
			box(w,BONE,0,0.129,0.292,0.031,0.034,0.69,0.3)
			part(w,"ffbb58",0,0.13,0.65,0.085,0.143,0.085,0.51,true).rotation.x = PI/2
		1:
			box(w,"62616c",0,0.05,0.28,0.212,0.22,0.6)
			for i in 5:
				var r := 0.135 + i*i*0.006
				part(w,GOLD if i in [0,4] else "584858",0,0.05,0.19+i*0.115,r,r,0.115,0.14)
			part(w,INK,0,0.05,0.733,0.193,0.193,0.041)
		2:
			box(w,GOLD,0,0,0.23,0.432,0.14,0.09)
			box(w,STEEL,-0.102,0,0.699,0.429,0.108,0.847,0.17)
			box(w,BONE,-0.327,0,0.699,0.055,0.074,0.844,0.32)
			box(w,BLOOD,-0.247,0.054,0.96,0.215,0.025,0.318)
			for i in 3:
				box(w,BLOOD,-0.294+i*0.062,0.054,0.8,0.042,0.021,0.47-i*0.131)
	return root

static func build(kind: String) -> Node3D:
	var root := Node3D.new()
	root.name = kind.capitalize()
	var body := Puppet.new()
	root.add_child(body)
	match kind:
		"hero": hunter(body)
		"slug": maw(body)
		"beetle", "warden": brute(body, kind == "warden")
		_: flyer(body, kind)
	return root

static func hunter(b: Puppet) -> void:
	b.frequency = 6.7
	b.tail = pivot(b,0,0.71,-0.23)
	for i in 5:
		box(b.tail,"6b1122" if i != 2 else "ac182a",(i-2)*0.141,-0.185,-0.29,0.166,0.098,0.8-0.085*(i%2)).rotation.x = -0.57
	part(b,"272533",0,0.46,0,0.437,0.382,0.367,0.0,true)
	part(b,BLOOD,0,0.661,0,0.464,0.126,0.421)
	box(b,GOLD,0,0.58,0.417,0.138,0.155,0.062,0.35)
	var hood := pivot(b,0,1.02,0)
	hood.rotation.x = -0.61
	part(hood,"292437",0,0,-0.07,0.543,0.532,0.546)
	part(hood,"514456",0,0.012,0.195,0.501,0.472,0.317)
	part(hood,INK,0,-0.015,0.228,0.471,0.449,0.314)
	part(hood,"fff0cc",0,0.064,0.39,0.388,0.319,0.218,0.38)
	box(hood,BONE,0,-0.19,0.483,0.376,0.205,0.172,0.38)
	part(hood,INK,0,-0.115,0.578,0.053,0.078,0.036,0.0,true)
	for j in [-1,0,1]:
		box(hood,INK,j*0.09,-0.251,0.569,0.025,0.094,0.029)
	for s in [-1,1]:
		b.feet.append(part(b,INK,s*0.17,0.118,0.1,0.13,0.12,0.165))
		part(b,"54404a",s*0.388,0.48,0.18,0.117,0.148,0.134)
		part(hood,INK,s*0.17,0.038,0.571,0.127,0.122,0.06).rotation.z = s*0.38
		part(hood,"89faff",s*0.171,0.026,0.629,0.038,0.055,0.023,1.64)
	box(hood,GOLD,0,0.509,-0.065,0.063,0.066,0.392,0.45)
	box(hood,GOLD,0,0.514,0.014,0.241,0.066,0.063,0.45)

static func maw(b: Puppet) -> void:
	b.frequency = 4.1
	for j in 4:
		var r := 0.46-j*0.066
		part(b,MEAT if j%2 else BLOOD,0,r,-0.215*j,r,r,0.298,0.13)
	var jaw := pivot(b,0,0.506,0.246)
	jaw.rotation.x = -0.684
	part(jaw,HIDE,0,0,0,0.491,0.519,0.258)
	part(jaw,INK,0,0,0.126,0.408,0.429,0.196)
	for j in 13:
		var a := TAU*j/13
		part(jaw,BONE,0.34*sin(a),0.351*cos(a),0.267,0.063,0.112+0.033*(j%2),0.062,0.18,true).rotation.z = PI-a
	part(jaw,MEAT,0,-0.127,0.323,0.092,0.113,0.26,0.17)
	for s in [-1,1]:
		part(jaw,EYE,s*0.279,0.361,0.195,0.078,0.068,0.064,1.12)

static func brute(b: Puppet, boss: bool) -> void:
	if boss:
		b.scale *= 2.12
	part(b,HIDE,0,0.501,0,0.467,0.431,0.473)
	part(b,BLOOD,0,0.671,0.068,0.39,0.395,0.392,0.13)
	for s in [-1,1]:
		b.feet.append(part(b,INK,s*0.21,0.146,0.125,0.166,0.158,0.184))
		part(b,MEAT,s*0.442,0.581,0.06,0.195,0.338,0.232,0.16).rotation.z = s*0.32
		part(b,HIDE,s*0.504,0.311,0.205,0.161,0.177,0.214)
		for j in 3:
			part(b,BONE,s*(0.422+j*0.079),0.28,0.391,0.047,0.144,0.048,0.0,true).rotation.x = 1.91
			part(b,BONE,s*0.227,0.812-j*0.109,-0.218,0.197,0.043,0.191).rotation.z = -s*0.31
		part(b,BONE,s*0.293,1.012,0.053,0.139,0.303,0.135,0.11,true).rotation.z = -s*0.68
		if boss:
			part(b,"52454b",s*0.474,0.843,0.063,0.27,0.198,0.282)
			for j in 3:
				part(b,STEEL,s*(0.391+j*0.112),1.01,0.051,0.078,0.236,0.094,0.14,true).rotation.z = -s*j*0.47
			part(b,BONE,s*0.483,1.284,0.041,0.091,0.216,0.086,0.24,true).rotation.z = s*0.27
	var head := pivot(b,0,0.781,0.285)
	head.rotation.x = -0.52
	part(head,"642233",0,0,0,0.333,0.324,0.293)
	box(head,INK,0,-0.109,0.244,0.416,0.136,0.062)
	for j in 5:
		part(head,BONE,(j-2)*0.08,-0.108,0.287,0.039,0.089,0.042,0.16,true).rotation.z = PI*(j%2)
	for s in [-1,1]:
		part(head,EYE,s*0.137,0.087,0.255,0.111,0.049,0.067,1.21).rotation.z = s*0.47

static func flyer(b: Puppet, kind: String) -> void:
	var boss := kind == "queen"
	var wasp := kind == "wasp"
	b.float_height = 0.42
	b.frequency = 7.3 if wasp else 4.55
	if boss:
		b.scale *= 1.84
		b.float_height = 0.68
	var tint := "ad5771" if wasp else MEAT
	part(b,HIDE,0,0.454,0,0.341,0.346,0.429)
	for s in [-1,1]:
		var wing := pivot(b,s*0.151,0.52,0)
		b.wings.append(wing)
		for j in 3:
			var length := 0.451-j*0.086
			var blade := pivot(wing,0,0,0.133)
			blade.rotation.y = s*(j*0.51-0.28)
			part(blade,tint,s*length,0,-0.068, length,0.049,0.139,0.13)
			part(blade,INK,s*length,0.039,0,sqrt(0.001),length*1.23,0.052,0.0,true).rotation.z = -s*PI/2
		for j in 3:
			part(b,BLOOD,s*(0.089+j*0.064),0.289,-0.253-j*0.11,0.069,0.074,0.254).rotation.x = -0.55
	var face := pivot(b,0,0.532,0.178)
	face.rotation.x = -0.68
	part(face,BLOOD,0,0,0,0.378,0.347,0.281,0.11)
	part(face,BONE,0,0,0.125,0.314,0.297,0.237,0.18)
	part(face,EYE,0,0,0.291,0.184,0.199,0.101,0.76)
	part(face,INK,0,0,0.361,0.057,0.163,0.059)
	if wasp:
		part(face,BONE,0,-0.231,0.414,0.085,0.346,0.079,0.18,true).rotation.x = 2.16
	if boss:
		for i in 7:
			var angle := TAU*i/7
			part(face,GOLD,0.419*sin(angle),0.419*cos(angle),0,0.099,0.238,0.094,0.35,true).rotation.z = -angle
			part(face,MEAT,0.335*sin(angle),0.335*cos(angle),0.145,0.054,0.054,0.061,0.65)
