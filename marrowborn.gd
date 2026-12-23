extends RefCounted

const M = preload("models.gd")
const DARK := "180e21"
const RED := "a5142e"
const TISSUE := "75243c"
const TOOTH := "e9c79e"
const IRON := "524956"
const GOLD := "da9443"
const FLAME := "ff592a"
const VIOLET := "b63cff"

class Body extends Node3D:
	var phase := 0.0
	var hovering := false
	var waving:Array[Node3D] = []
	var legs:Array[Node3D] = []
	var pulse:Node3D
	var rotor:Node3D

	func _ready() -> void:
		phase = float(get_instance_id()%721)*0.01

	func _process(dt:float) -> void:
		phase += dt*(2.45 if hovering else 4.65)
		position.y = (0.092 if hovering else 0.028)*sin(phase)
		rotation.z = 0.045*sin(phase*0.77)
		for i in waving.size():
			if is_instance_valid(waving[i]):
				waving[i].rotation.x = 0.31*sin(phase*1.6+i*1.26)
		for i in legs.size():
			if is_instance_valid(legs[i]):
				legs[i].rotation.x = 0.22*sin(phase*2+PI*(i%2))
		if is_instance_valid(pulse):
			pulse.scale = Vector3.ONE*(1.0+0.07*sin(phase*2.7))
		if is_instance_valid(rotor):
			rotor.rotation.z = phase*0.23

static func build(kind:String) -> Node3D:
	var root := Node3D.new()
	var b := Body.new()
	root.add_child(b)
	match kind:
		"artery": _artery(b)
		"graft": _graft(b)
		"suture": _suture(b)
		"marrow": _marrow(b)
		"choir": _choir(b)
		"oracle": _oracle(b)
	return root

static func _link(p:Node3D,c:String,a:Vector3,b:Vector3,r:float,shine:=0.0) -> void:
	var center := (a+b)/2
	var node := M.part(p,c,center.x,center.y,center.z,r,r,a.distance_to(b)*0.5+r*0.63,shine)
	node.quaternion = Quaternion(Vector3.BACK,a.direction_to(b))

static func _eye(p:Node3D,x:float,y:float,z:float,r:float,c:String) -> void:
	M.part(p,DARK,x,y,z,r*1.3,r*1.24,r*0.86)
	M.part(p,c,x,y,z+0.38*r,r,r,r*0.68,1.52)
	M.part(p,"130615",x,y,z+r*1.05,r*0.25,r*0.81,r*0.08)
	M.part(p,"fff6d5",x-r*0.38,y+r*0.38,z+r,r*0.16,r*0.16,r*0.12,1.55)

static func _halo(p:Node3D,radius:float,c:String) -> void:
	var ring := TorusMesh.new()
	ring.inner_radius = radius-0.017
	ring.outer_radius = radius+0.017
	ring.rings = 36
	ring.ring_segments = 8
	var hoop := M.part(p,c,0,0,0,1,1,1,0.78)
	hoop.mesh = ring
	hoop.rotation.x = PI/2

# Sculpt in cross sections. Each knot gives a centre and radius; the frame
# travels along the curved spine to keep flattened blades from twisting.
static var surfaces := {}
static var grain:NoiseTexture2D
static var profiles := {}
static func _finish(c:String) -> Material:
	if surfaces.has(c):
		return surfaces[c]
	if not grain:
		var noise := FastNoiseLite.new()
		noise.frequency = 0.058
		noise.fractal_octaves = 5
		grain = NoiseTexture2D.new()
		grain.width = 256
		grain.height = 256
		grain.noise = noise
		grain.seamless = true
		grain.color_ramp = Gradient.new()
		grain.color_ramp.colors = PackedColorArray([Color("59444c"),Color("fff6df")])
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(c)
	mat.albedo_texture = grain
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3.ONE*1.35
	mat.metallic = 0.6 if c in [IRON,GOLD,M.STEEL] else 0.04
	mat.roughness = 0.74 if c==TOOTH else 0.27
	mat.emission_enabled = true
	mat.emission = Color(c)
	mat.emission_energy_multiplier = 0.15
	mat.vertex_color_use_as_albedo = true
	surfaces[c] = mat
	return mat

static func _carve(parent:Node3D,c:String,knots:Array,depth:=1.0) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	parent.add_child(mesh)
	mesh.material_override = _finish(c)
	var key := [knots,depth]
	if profiles.has(key):
		mesh.mesh = profiles[key]
		return mesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var path:Array[Vector3] = []
	var radii:Array[float] = []
	var points:Array[Vector4] = []
	for v in knots:
		points.append(Vector4(v[0],v[1],v[2],v[3]))
	for j in points.size()-1:
		var a := points[maxi(0,j-1)]
		var b := points[j]
		var d := points[j+1]
		var e := points[mini(points.size()-1,j+2)]
		for sample in (4 if j==points.size()-2 else 3):
			var t := sample/3.0
			var v := b+0.5*t*(d-a+t*(2*a-5*b+4*d-e+t*(3*(b-d)+e-a)))
			path.append(Vector3(v.x,v.y,v.z))
			radii.append(maxf(v.w,0.001))
	var u := Vector3.RIGHT
	for i in path.size():
		var a := maxi(0,i-1)
		var b := mini(path.size()-1,i+1)
		var tangent := path[b]-path[a]
		var axis := tangent.normalized()
		if absf(axis.dot(u))>0.996:
			u = Vector3.UP if absf(axis.y)<0.9 else Vector3.RIGHT
		var v := u.cross(axis).normalized()
		u = axis.cross(v)
		var slope := (radii[b]-radii[a])/maxf(0.001,tangent.length())
		for j in 12:
			var angle := TAU*j/12.0
			var offset := u*cos(angle)+v*depth*sin(angle)
			st.set_normal((u*cos(angle)+v*sin(angle)/depth-axis*slope).normalized())
			st.set_color(Color.WHITE.darkened(0.06+0.06*cos(4*angle)+0.08*sin(i*0.56)))
			st.add_vertex(path[i]+offset*radii[i])
			if i:
				var p := (i-1)*12+j
				var q := (i-1)*12+(j+1)%12
				for idx in [p,q,q+12,p,q+12,p+12]:
					st.add_index(idx)
	mesh.mesh = st.commit()
	profiles[key] = mesh.mesh
	return mesh

# Vascular blossom: folded, unequal petals surround a toothed throat.
static func _artery(b:Body) -> void:
	_carve(b,TISSUE,[[0,0,0,0.3],[0.06,0.27,0.03,0.18],[-0.13,0.72,-0.05,0.13],[0.02,1.19,0,0.21]])
	for i in 7:
		var root := M.pivot(b,0,0,0)
		root.rotation.y = TAU*i/7
		_carve(root,"782035",[[0,0.37,0,0.08],[0,0.26,0.19,0.105],[0.04,0.07,0.38,0.063],[0.16,0.04,0.56+sin(i)*0.14,0.006]])
	var head := M.pivot(b,0.02,1.135,0.035)
	head.rotation.x = -0.19
	for i in 13:
		var joint := M.pivot(head,0,0,0)
		joint.rotation.z = TAU*i/13
		var petal := M.pivot(joint,0,0.18,0)
		b.waving.append(petal)
		petal.scale.y = 0.8+0.22*sin(i*2.9)
		var c := "de2948" if i%2 else "9c1231"
		_carve(petal,c,[[0,0,0,0.095],[-0.045,0.27,0.052,0.155],[0.018,0.48,0.11,0.097],[0.116,0.64,0.008,0.005]],0.34)
		_carve(petal,"ff7951",[[0,0,0.034,0.012],[-0.045,0.27,0.1,0.019],[0.018,0.48,0.14,0.011],[0.116,0.64,0.008,0.001]])
		_carve(joint,TOOTH,[[0,0.234,0.216,0.047],[0,0.209,0.326,0.031],[0,0.136,0.37,0.002]])
	M.part(head,TISSUE,0,0,0,0.332,0.332,0.285)
	M.part(head,DARK,0,0,0.192,0.246,0.246,0.116)
	b.pulse = M.pivot(head,0,0,0.292)
	for i in 5:
		var a := TAU*i/5
		M.part(b.pulse,FLAME,0.075*cos(a),0.075*sin(a),0.024,0.043,0.044,0.057,1.39)
	_carve(b,"7f2332",[[-0.06,0.47,0,0.08],[-0.47,0.53,0.01,0.12],[-0.83,0.79,0.027,0.044],[-0.75,1.06,0.19,0.006]],0.31)

# A crawler improperly sewn onto an oversized grasping arm.
static func _graft(b:Body) -> void:
	var hide := "bf7763"
	_carve(b,hide,[[0,0.19,-0.15,0.03],[0,0.59,-0.05,0.52],[-0.078,0.924,-0.09,0.58],[-0.32,1.259,-0.17,0.342],[-0.34,1.404,-0.17,0.005]])
	M.part(b,"803749",0.266,0.767,0.008,0.349,0.456,0.495)
	for i in 8:
		var y := 0.53+i*0.093
		var x := 0.119+0.046*sin(i*0.93)
		var z := 0.488-0.69*pow(y-0.76,2)
		M.box(b,DARK,x,y,z,0.041,0.118,0.053)
		M.box(b,TOOTH,x,y,z+0.035,0.135,0.022,0.035).rotation.z = 0.4 if i%2 else -0.36
	for s in [-1,1]:
		for i in 2:
			var leg := M.pivot(b,0.355*s,0.753,0.31-i*0.669)
			b.legs.append(leg)
			var r := 0.237 if s<0 and i==0 else 0.129
			_carve(leg,hide,[[0,0,0,r],[0.39*s,-0.096,-0.13,r*1.13],[0.41*s,-0.262,-0.15,r],[0.27*s,-0.48,0.085,r*0.7],[0.31*s,-0.612,0.236,r*0.94],[0.33*s,-0.642,0.39,0.026]])
			for j in 4:
				var x:float = 0.317*s+(j-1.5)*r*0.48
				_carve(leg,TISSUE,[[x,-0.608,0.201,r*0.28],[x,-0.559,0.397,r*0.257],[x,-0.688,0.556-0.041*j,0.032],[x,-0.726,0.613-0.04*j,0.004]])
	_eye(b,-0.251,1.036,0.396,0.135,"ffe342")
	_eye(b,0.287,0.878,0.419,0.073,FLAME)
	var maw := M.pivot(b,-0.169,0.657,0.475)
	maw.rotation.z = -0.23
	M.part(maw,DARK,0,0,0,0.247,0.14,0.079)
	for i in 7:
		M.part(maw,TOOTH,(i-3)*0.056,0.049,0.074,0.029,0.052+0.029*cos(i),0.032,0,true).rotation.z = PI
	_carve(maw,RED,[[0.08,0,0.04,0.077],[0.09,-0.114,0.139,0.075],[-0.044,-0.227,0.202,0.063],[-0.111,-0.254,0.171,0.003]],0.48)
	for i in 4:
		var x := -0.51+i*0.099
		_carve(b,TISSUE,[[x,1.21,-0.114,0.071],[x-0.043,1.463,-0.083,0.053],[x+0.073,1.619-0.032*i,0.007,0.004]])

# Suture wears a ceramic respirator; one arm shears, the other injects.
static func _suture(b:Body) -> void:
	_carve(b,IRON,[[0,0.61,0,0.08],[0,0.85,0,0.211],[0,1.25,0,0.298],[0,1.364,0,0.038]],0.67)
	b.pulse = M.pivot(b,0,1.06,0.187)
	M.part(b,"16ffe2",0,0,0,0.144,0.246,0.136,1.18)
	for i in 4:
		M.box(b,IRON,0,0.812+0.134*i,0.223,0.424,0.045,0.229)
	var hood := M.pivot(b,0,1.509,0.04)
	hood.rotation.z = 0.25
	_carve(hood,"c9c4a8",[[0,-0.185,0.338,0.018],[0,-0.11,0.192,0.153],[0,0,0.04,0.23],[0,0.201,-0.046,0.237],[0,0.277,-0.044,0.014]],0.84)
	_eye(hood,-0.083,0.054,0.214,0.085,"1fffea")
	for j in 3:
		M.box(hood,IRON,0.111,0.086-j*0.043,0.188,0.099,0.019,0.036)
	_carve(b,"8a4c33",[[0.062,1.52,-0.116,0.029],[0.288,1.901,-0.14,0.032],[0.491,1.59,-0.104,0.036],[0.428,1.139,-0.028,0.043]])
	for s in [-1,1]:
		var leg := M.pivot(b,0.146*s,0.788,0)
		b.legs.append(leg)
		var knee := Vector3(0.183*s,-0.282,0.21)
		_link(leg,IRON,Vector3.ZERO,knee,0.082)
		M.part(leg,GOLD,knee.x,knee.y,knee.z,0.103,0.109,0.103)
		_carve(leg,M.STEEL,[[knee.x,-0.273,0.21,0.09],[knee.x,-0.527,-0.034,0.068],[knee.x,-0.747,0.047,0.014],[knee.x,-0.762,0.167,0.001]])
		var arm := M.pivot(b,0.162*s,1.24,0)
		b.waving.append(arm)
		_link(arm,IRON,Vector3.ZERO,Vector3(0.435*s,-0.218,-0.1),0.077)
		var syringe := M.pivot(arm,0.444*s,-0.194,0.124)
		if s<0:
			M.part(syringe,GOLD,0,0,0,0.111,0.11,0.118)
			_link(syringe,IRON,Vector3(0,0,-0.219),Vector3.ZERO,0.084)
			for k in [-1,1]:
				_carve(syringe,M.STEEL,[[0,0,0,0.064],[0.147*k,-0.216,0.105,0.064],[0.179*k,-0.429,0.204,0.039],[0.091*k,-0.583,0.252,0.002]],0.48)
			continue
		syringe.rotation.x = 1.983
		M.box(syringe,M.STEEL,0,0,0,0.155,0.528,0.155)
		M.box(syringe,"22ffbd",0,0,0.083,0.075,0.411,0.024,1.13)
		M.part(syringe,GOLD,0,0.245,0,0.129,0.066,0.129)
		M.part(syringe,"e9f4f6",0,0.482,0,0.032,0.249,0.032,0.53,true)

# Marrow's ribs form an open cage around the furnace. Its broken left
# shoulder is bound with a bronze staple and carries a fused bone maul.
static func _marrow(b:Body) -> void:
	M.part(b,DARK,0,0.991,0,0.503,0.501,0.357)
	var head := M.pivot(b,0.089,1.523,0.218)
	head.rotation.z = -0.164
	_carve(head,TOOTH,[[0,-0.305,0.329,0.043],[0,-0.161,0.159,0.166],[0,0.007,0.024,0.314],[0,0.185,-0.067,0.333],[0,0.296,-0.041,0.079]],0.83)
	for i in 5:
		M.box(head,DARK,(i-2)*0.043,-0.195,0.368,0.016,0.079,0.023)
	b.pulse = M.pivot(b,0,0.976,0.321)
	M.part(b,FLAME,0,0,0,0.125,0.204,0.142,1.22)
	for s in [-1,1]:
		_eye(head,s*0.154,0.023,0.243,0.074,FLAME)
		_carve(head,TOOTH,[[s*0.071,0.093,0.239,0.015],[s*0.214,0.144,0.209,0.071],[s*0.394,0.193,0.129,0.031],[s*0.453,0.285,0.042,0.002]])
		var leg := M.pivot(b,s*0.232,0.691,0)
		b.legs.append(leg)
		_carve(leg,"bfa080",[[0,0,0,0.183],[0,-0.221,0.135,0.212],[0,-0.443,0.024,0.135],[0,-0.595,0.067,0.19],[0,-0.657,0.098,0.151]])
		for i in 3:
			M.part(leg,TOOTH,(i-1)*0.112,-0.578,0.208,0.086,0.094,0.167)
		var arm := M.pivot(b,s*0.562,1.206,0)
		b.waving.append(arm)
		_carve(arm,TOOTH,[[0,0.253,0,0.024],[0,0.043,0,0.295],[0.103*s,-0.194,0.013,0.191],[0.175*s,-0.334,0.134,0.136],[0.149*s,-0.582,0.223,0.175]])
		if s<0:
			for i in 5:
				_carve(arm,"cba573",[[0,0,-0.158+i*0.084,0.096],[-0.183,0.221,-0.143+i*0.085,0.092],[-0.31,0.542-i*0.084,-0.166+i*0.116,0.002]])
			_carve(arm,GOLD,[[-0.285,-0.056,0.085,0.043],[-0.213,0.011,0.264,0.047],[-0.019,0.058,0.288,0.045],[0.128,0.087,0.167,0.023]])
			M.part(arm,TOOTH,-0.135,-0.64,0.198,0.263,0.285,0.296)
		for j in 3:
			M.part(arm,TOOTH,0.132*s+0.13*(j-1),-0.609,0.254,0.089,0.212,0.167)
		for j in 4:
			var y := 1.201-j*0.133
			_carve(b,TOOTH,[[0.32*s,y,-0.231,0.042],[0.498*s,y,0.102,0.092],[0.36*s,y-0.071,0.334,0.062],[0.084*s,y-0.119,0.441,0.007]])

# The choir carries a broken pipe organ on its back.
static func _choir(b:Body) -> void:
	b.hovering = true
	b.rotor = M.pivot(b,0,1.234,-0.21)
	_halo(b.rotor,0.608,GOLD)
	for i in 7:
		var pipe := M.pivot(b,0,0.998,-0.154)
		pipe.rotation.z = (i-3)*0.249
		var h := 0.553+0.067*((i*3)%7)
		_carve(pipe,GOLD,[[0,0,0,0.048],[0,h*0.78,0,0.061],[0,h,0.037,0.106],[0,h+0.036,0.048,0.116]])
		M.part(pipe,DARK,0,h,0.058,0.087,0.011,0.087)
		M.box(pipe,DARK,0,h-0.117,0.084,0.068,0.035,0.016)
	for j in 9:
		var x := (j-4)*0.084
		var robe := M.pivot(b,x,1.021,-0.079)
		b.waving.append(robe)
		_carve(robe,"67234a" if j%2 else "391236",[[0,0,0,0.113],[x*0.29,-0.31,0.058,0.102],[x*0.57,-0.531,0.107*sin(j),0.076],[0.133+x*0.91,-0.821+0.121*cos(j),0.131,0.004]],0.46)
	for i in [-1,1,0]:
		var face := M.pivot(b,i*0.398,1.252-0.159*absf(i)+0.089*i,0.177 if not i else -0.034)
		face.rotation.z = -i*0.368
		face.scale = Vector3.ONE*(0.68+i*0.065 if i else 1.06)
		_carve(face,"fff2da",[[0,-0.442,0.032,0.013],[0,-0.227,0.027,0.187],[0,0.057,0,0.294],[0,0.297,0,0.221],[0,0.394,-0.077,0.014]],0.656)
		M.part(face,DARK,0,-0.162,0.155,0.104,0.162,0.049)
		M.part(face,"ff4481",0,-0.17,0.202,0.05,0.096,0.012,1.26)
		for s in [-1,1]:
			M.part(face,DARK,s*0.122,0.084,0.174,0.093,0.034,0.037).rotation.z = -0.42*s
			_carve(face,RED,[[s*0.17,0.073,0.161,0.014],[s*0.161,-0.011,0.149,0.013],[s*0.145,-0.143,0.126,0.003]])
		M.box(face,GOLD,0,0.238,0.165,0.114,0.114,0.025,0.7).rotation.z = PI/4

# The oracle coils around a nautilus shell. Its lure trails ahead of the eye.
static func _oracle(b:Body) -> void:
	b.hovering = true
	_carve(b,"482055",[[0,0.686,0,0.18],[0,0.979,0,0.498],[-0.058,1.327,0.024,0.536],[-0.196,1.583,-0.068,0.373],[-0.339,1.798,-0.233,0.016]],0.89)
	b.pulse = M.pivot(b,0.054,1.218,0.384)
	_eye(b.pulse,0,0,0,0.277,VIOLET)
	var shell := M.pivot(b,-0.394,1.385,-0.061)
	shell.rotation.y = -0.56
	var spiral := []
	for i in 25:
		var a := i*0.484
		var r := 0.036+i*0.0157
		spiral.append([cos(a)*r,sin(a)*r,0.114-0.011*i,0.045+i*0.0059])
	_carve(shell,"916799",spiral,1.58)
	for i in range(10,25,2):
		var rib := spiral[i] as Array
		var seam := M.pivot(shell,rib[0],rib[1],rib[2])
		seam.rotation.z = i*0.484
		_carve(seam,"f0bf98",[[-rib[3],0,0,0.014],[0,0,rib[3]*1.63,0.023],[rib[3],0,0,0.009]])
	_carve(b,"9762d4",[[0.17,1.509,0.09,0.071],[0.351,1.934,0.193,0.039],[0.596,1.836,0.338,0.027],[0.623,1.593,0.482,0.027]])
	M.part(b,"71ffe4",0.623,1.586,0.482,0.074,0.107,0.071,1.46)
	for j in 8:
		var base := M.pivot(b,0,0.98,0)
		base.rotation.y = j*TAU/8
		var arm := M.pivot(base,0,0,0.32)
		b.waving.append(arm)
		var h := 0.678+0.12*sin(j*2.7)
		_carve(arm,"783988",[[0,0,0,0.128],[0.065,-0.23,0.104,0.101],[-0.045,-h+0.127,0.16,0.069],[0.029,-h,0.287,0.048],[0.11,-h+0.044,0.463,0.031],[0.08,-h+0.174,0.514,0.003]])
		for i in 4:
			M.part(arm,"db8eff",0.048-i*0.027,-0.239-i*0.079,0.197+i*0.008,0.03,0.035,0.027,0.65)