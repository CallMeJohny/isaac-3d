extends RefCounted

# Local +Z points forward. The outer node belongs to movement and knockback.
const INK = "19122f"
const SHELL = "49235e"
const HOT = "ff485d"
const FIRE = "ff9c43"
const SUN = "ffe394"
const MINT = "78ffdc"
const ICE = "d7fff1"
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

static func build(kind: String) -> Node3D:
	var root := Node3D.new()
	root.name = kind.capitalize()
	var body := Puppet.new()
	root.add_child(body)
	match kind:
		"hero":
			spirit(body)
		"slug":
			snail(body)
		"beetle", "warden":
			stag(body, kind == "warden")
		_:
			flyer(body, kind)
	return root

static func spirit(b: Puppet) -> void:
	b.frequency = 6.7
	b.tail = pivot(b,0,0.64,-0.23)
	part(b.tail,"12747c",0,-0.09,-0.29,0.32,0.09,0.46).rotation.x = -0.33
	part(b,"125466",0,0.43,0,0.44,0.38,0.37,0.0,true)
	part(b,"ef8d30",0,0.65,0,0.44,0.14,0.42)
	part(b,SUN,0,0.6,0.41,0.09,0.11,0.06,0.65)
	var hood := pivot(b,0,1.02,0)
	hood.rotation.x = -0.49
	part(hood,"199b8d",0,0,-0.07,0.53,0.49,0.5,0.22)
	part(hood,MINT,0,-0.015,0.22,0.48,0.43,0.29,0.35)
	part(hood,"092738",0,-0.04,0.277,0.415,0.355,0.27)
	part(hood,SUN,0,0.337,0.392,0.067,0.106,0.052,0.65)
	for s in [-1,1]:
		b.feet.append(part(b,INK,s*0.17,0.118,0.1,0.13,0.12,0.165))
		part(b,MINT,s*0.388,0.48,0.18,0.107,0.138,0.114,0.28)
		part(hood,ICE,s*0.158,0,0.531,0.055,0.115,0.033,1.7)
		part(hood,"ff956f",s*0.268,-0.112,0.464,0.06,0.022,0.03,0.55)
		part(hood,"43eab4",s*0.389,0.324,-0.02,0.15,0.301,0.15,0.26,true).rotation.z = -s*0.56
		part(hood,"bbff80",s*0.139,0.496,-0.18,0.106,0.213,0.052,0.31).rotation.z = -s*0.92

static func snail(b: Puppet) -> void:
	b.frequency = 4.1
	part(b,"a94edd",0,0.23,0,0.417,0.256,0.66)
	part(b,SHELL,0,0.5,-0.16,0.45,0.465,0.454)
	part(b,"e669fb",0,0.466,0.335,0.36,0.326,0.295,0.16)
	for s in [-1,1]:
		part(b,"f383ed",s*0.22,0.787,0.371,0.065,0.302,0.056).rotation.z = -s*0.31
		part(b,INK,s*0.306,1.032,0.37,0.144,0.142,0.143)
		part(b,SUN,s*0.306,1.09,0.469,0.075,0.073,0.066,0.9)
		part(b,"b964ea",s*0.261,0.758,-0.19,0.155,0.13,0.184)
	for j in 3:
		part(b,HOT,0,0.967-0.09*j,-0.09-j*0.202,0.098,0.19,0.117,0.4,true).rotation.x = -0.31*j

static func stag(b: Puppet, boss: bool) -> void:
	if boss:
		b.scale *= 2.12
	part(b,INK,0,0.429,0,0.464,0.37,0.557)
	part(b,SHELL,0,0.535,0.336,0.375,0.32,0.314)
	for s in [-1,1]:
		for i in 3:
			var leg := part(b,INK,s*0.426,0.218,i*0.331-0.334,0.093,0.244,0.095)
			leg.rotation.z = s*0.63
		part(b,"902cac" if boss else HOT,s*0.24,0.643,-0.142,0.229,0.306,0.486,0.18)
		for i in 2:
			part(b,SUN if boss else INK,s*0.263,0.939-0.045*i,-0.099-0.24*i,0.069,0.034,0.079)
		part(b,FIRE if boss else SUN,s*0.186,0.664,0.57,0.117,0.056,0.08,0.96).rotation.z = s*0.44
		part(b,FIRE if boss else "ffb888",s*0.304,0.876,0.277,0.128,0.345,0.121,0.18,true).rotation.z = -s*0.388
		if boss:
			part(b,HOT,s*0.457,1.08,0.278,0.101,0.294,0.089,0.53,true).rotation.z = s*0.23
			part(b,FIRE,s*0.331,0.339,0.571,0.103,0.246,0.102,0.23,true).rotation.x = 1.26
	if boss:
		part(b,HOT,0,0.936,0.27,0.13,0.22,0.146,0.84)

static func flyer(b: Puppet, kind: String) -> void:
	var boss := kind == "queen"
	var wasp := kind == "wasp"
	b.float_height = 0.42
	b.frequency = 7.3 if wasp else 4.55
	if boss:
		b.scale *= 1.84
		b.float_height = 0.68
	var tint := FIRE if wasp else ("fc3878" if boss else "ba6dff")
	part(b,INK,0,0.404,0,0.275,0.253,0.503)
	part(b,tint,0,0.403,-0.23,0.26,0.235,0.119,0.31)
	part(b,SHELL,0,0.532,0.24,0.342,0.305,0.277)
	part(b,tint,0,0.338,-0.515,0.125,0.245,0.119,0.41,true).rotation.x = -1.96
	for s in [-1,1]:
		var wing := pivot(b,s*0.151,0.52,0)
		b.wings.append(wing)
		var depth := 0.13 if wasp else 0.292
		part(wing,SUN if wasp else tint,s*0.404,0,0,0.483,0.065,depth,0.39).rotation.y = -s*0.24
		if not wasp:
			part(wing,SHELL,s*0.36,-0.016,-0.311,0.343,0.058,0.207).rotation.y = s*0.49
			part(wing,INK,s*0.566,0.044,0.044,0.154,0.036,0.136)
			part(wing,SUN,s*0.566,0.076,0.044,0.086,0.027,0.078,0.74)
			part(wing,tint,s*0.457,0.027,-0.347,0.146,0.043,0.095,0.38)
		part(b,SUN if wasp else HOT,s*0.164,0.607,0.452,0.106,0.117,0.073,0.94)
		part(b,INK,s*0.219,0.819,0.241,0.032,0.247,0.028).rotation.z = -s*0.54
		part(b,tint,s*0.33,1.005,0.24,0.062,0.069,0.064,0.7)
	if boss:
		part(b,FIRE,0,0.776,0.224,0.277,0.116,0.245,0.21)
		for i in 5:
			var angle := TAU*i/5
			part(b,SUN,0.204*sin(angle),0.94,0.223+0.204*cos(angle),0.092,0.21,0.092,0.47,true)
