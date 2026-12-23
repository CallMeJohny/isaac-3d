extends RefCounted

const M = preload("models.gd")
const F = preload("fiends.gd")
const BONE = "dfc599"
const SKIN = "8f2330"
const IRON = "403641"
const BLACK = "150e19"
const GOLD = "c78948"
const FIRE = "ff5c18"
const HEX = "c059ff"
const BLIGHT = "a2ef39"
const RADIUS = 1.94

# Local-space pitting and wear stay attached to the animated mesh.
static var patina: Shader
static var finishes := {}

static func weather(n: Node) -> void:
	if not patina:
		patina = Shader.new()
		patina.code = """
shader_type spatial;
render_mode cull_disabled;
uniform vec4 tint : source_color = vec4(1.0);
uniform float metal = 0.0;
varying vec3 p;
void vertex(){
	p = VERTEX * vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
}
float hash(vec3 v){
	v = fract(v * vec3(0.1031,0.11369,0.13787));
	v += dot(v,v.yzx+19.19);
	return fract((v.x+v.y)*v.z);
}
float grain(vec3 v){
	vec3 a=floor(v);
	vec3 f=smoothstep(vec3(0.0),vec3(1.0),fract(v));
	vec3 u=vec3(1.,0.,0.);
	vec3 b=a+u.yyx;
	return mix(mix(mix(hash(a),hash(a+u),f.x),mix(hash(a+u.yxz),hash(a+u.xxy),f.x),f.y),
		mix(mix(hash(b),hash(b+u),f.x),mix(hash(b+u.yxz),hash(b+u.xxy),f.x),f.y),f.z);
}
void fragment(){
	vec3 c = tint.rgb*COLOR.rgb;
	float pits=grain(p*87.);
	float stain=grain(p*14.+pits*0.68);
	float oxide=smoothstep(0.54,0.88,stain*0.86+pits*0.21);
	ALBEDO=mix(c,c*vec3(0.43,0.28,0.23),oxide)*(0.57+pits*0.53+0.14*stain);
	METALLIC=metal*(1.0-oxide);
	ROUGHNESS=0.46+0.24*pits+oxide*0.18-metal*0.19;
	RIM=metal*0.42;
	RIM_TINT=0.26;
}
"""
	if n is MeshInstance3D:
		var base := n.material_override as StandardMaterial3D
		if not base or not base.emission_enabled:
			var color := base.albedo_color if base else Color.WHITE
			if not finishes.has(color):
				var finish := ShaderMaterial.new()
				finish.shader = patina
				finish.set_shader_parameter("tint",color)
				if color.to_html(false) in ["413b43","403641","37313b","857b79","ca883b","c78948","96602e","a27842","997849"]:
					finish.set_shader_parameter("metal",0.48)
				finishes[color] = finish
			n.material_override = finishes[color]
	for child in n.get_children():
		weather(child)

# Clocks are driven by gameplay ticks, so telegraphs freeze when paused.
class Monster extends Node3D:
	var body: Node3D
	var crown: Node3D
	var glow: Node3D
	var marker: Node3D
	var dial: Node3D
	var limbs: Array[Node3D] = []
	var clock := 0.0
	var age := 0.0
	var locked := false
	var aim := Vector3.ZERO
	var started := false

static func build(kind: String) -> Node3D:
	var n := Monster.new()
	n.name = kind.capitalize()
	n.body = M.pivot(n,0,0,0)
	match kind:
		"sentry": sentry(n)
		"burrower": burrower(n)
		"ram": ram(n)
		"hexer": hexer(n)
	weather(n.body)
	return n

static func tick(e: Dictionary,dt: float,feet: Vector3,arena: Node3D) -> Dictionary:
	var n: Monster = e.node
	var result := {velocity=Vector3.ZERO, shoot=0, contact=false, damage=false, vulnerable=true}
	if not n.started:
		n.clock = -clampf(float(e.get("timer",1.25)),0.4,2.7)
		n.started = true
	var delta := feet-n.position
	delta.y = 0
	var dir := delta.normalized()
	n.age += dt
	var prev := n.clock
	n.clock += dt
	var t := n.clock
	match e.k:
		"sentry":
			var spread := smoothstep(0,0.55,t)-smoothstep(2.45,3.04,t)
			result.vulnerable = spread>0.42
			result.shoot = 5 if prev<1.38 and t>=1.38 else 0
			for i in 2:
				n.limbs[i].rotation.y = (1 if i else -1)*spread*1.72
			n.crown.position.y = 0.981+spread*0.093+0.03*sin(n.age*5)
			n.glow.scale = Vector3.ONE*(0.46+smoothstep(0.39,1.38,t)-0.96*smoothstep(1.38,1.57,t))
			if t>=3.04:
				n.clock = -1.32
		"burrower":
			if delta.length()<1.94 and t<0:
				n.clock = 0
			result.velocity = dir*3.86 if t<0 else Vector3.ZERO
			n.marker.visible = t<1.33
			n.dial.scale = Vector3.ONE*(0.3+0.68*smoothstep(0,0.81,t)+0.04*sin(n.age*24))
			var rise := smoothstep(0.78,1.04,t)-smoothstep(2.93,3.34,t)
			n.body.position.y = -1.84*(1-rise)
			n.body.visible = rise>0
			result.vulnerable = rise>0.33
			result.contact = rise>0.75
			result.shoot = 3 if prev<1.49 and t>=1.49 else 0
			if t>1.13 and t<2.8:
				result.velocity = dir*1.83
			n.crown.rotation.x = -0.18+0.16*sin(n.age*5)
			for i in 2:
				n.limbs[i].rotation.z = (1 if i else -1)*(0.5*sin(n.age*7)+0.46)
			if t>=3.34:
				n.clock = -2.44
		"ram":
			if t>=0 and not n.locked:
				n.locked = true
				n.aim = dir if dir.length_squared()>0.01 else Vector3.BACK
			var sprint := t>=0.97 and t<1.83
			result.velocity = dir*1.85 if t<0 else (n.aim*12.2 if sprint else Vector3.ZERO)
			result.contact = sprint or t<0
			n.marker.visible = t>=0 and t<0.97
			if n.locked:
				var yaw := atan2(n.aim.x,n.aim.z)
				n.body.rotation.y = yaw-n.rotation.y
				n.marker.rotation.y = yaw-n.rotation.y
			var crouch := smoothstep(0,0.8,t)-smoothstep(1.83,2.31,t)
			n.crown.rotation.x = crouch*0.45
			n.crown.position.y = 1.12-0.218*crouch
			n.glow.scale = Vector3.ONE*(0.44+crouch*(0.61+0.17*sin(n.age*29)))
			for i in 4:
				n.limbs[i].rotation.x = (1 if i in [0,3] else -1)*(0.47 if sprint else 0.16)*sin(n.age*(21 if sprint else 7))
			if t>=2.78:
				n.locked = false
				n.body.rotation.y = 0
				n.clock = -1.53
		"hexer":
			if t>=0 and not n.locked:
				n.locked = true
				n.aim = feet
				n.marker.global_position = arena.to_global(feet+Vector3.UP*0.059)
			n.body.position.y = sin(n.age*3.13)*0.065
			n.marker.visible = t>=0 and t<=1.62
			var cast := smoothstep(0,1.32,t)
			n.glow.scale = Vector3.ONE*(0.34+cast-0.93*smoothstep(1.32,1.61,t))
			n.dial.scale = Vector3.ONE*(0.99-0.93*cast)
			n.dial.rotation.y = n.age*3
			n.marker.scale.y = 1+16*(smoothstep(1.3,1.39,t)-smoothstep(1.39,1.61,t))
			n.crown.rotation.z = n.age*0.81
			if prev<1.32 and t>=1.32:
				result.damage = feet.distance_to(n.aim)<=RADIUS
			if t<0:
				result.velocity = dir*clampf(delta.length()-5,-1.23,1.54)+dir.cross(Vector3.UP)*1.12
			if t>=1.65:
				n.locked = false
				n.clock = -2.91
	return result

static func sigil(n: Monster,color: String,radius: float) -> void:
	n.marker = M.pivot(n,0,0.052,0)
	n.dial = M.pivot(n.marker,0,0.012,0)
	for parent in [n.marker,n.dial]:
		var ring := M.part(parent,color,0,0,0,radius,0.89,radius,1.37)
		var torus := TorusMesh.new()
		torus.outer_radius = 1
		torus.inner_radius = 0.961
		torus.rings = 48
		torus.ring_segments = 6
		ring.mesh = torus
		for i in 12:
			var a := i*TAU/12
			var mark := M.pivot(parent,0,0,0)
			mark.rotation.y = a
			if parent==n.marker:
				M.part(mark,color,0,0.059,radius*0.948,0.034,0.087,0.031,1.37,true)
			else:
				M.box(mark,color,0,0,radius*0.72,0.043,0.024,radius*0.21,1.48).rotation.y = 0.71

static func sentry(n: Monster) -> void:
	F.taper(n.body,IRON,0,0.144,0,0.6,0.144,0.595,0.79)
	F.taper(n.body,GOLD,0,0.293,0,0.501,0.043,0.501,0.96)
	F.taper(n.body,BLACK,0,0.428,0,0.484,0.126,0.484,0.62)
	n.crown = F.tissue(n.body,0,0.981,0)
	var core := n.crown as F.Anatomy
	M.part(core,SKIN,0,0,0,0.329,0.49,0.318)
	M.part(core,BLACK,0,0,0.244,0.243,0.23,0.109)
	F.fangs(core,16,0.23,0.318,0.13)
	n.glow = M.pivot(core,0,0,0.341)
	M.part(n.glow,FIRE,0,0,0,0.118,0.138,0.103,2.2)
	M.part(n.glow,"ffedb9",0,0,0.096,0.036,0.089,0.025,2.45)
	for s in [-1,1]:
		var gate := F.tissue(n.body,s*0.427,0.989,0)
		n.limbs.append(gate)
		for j in 9:
			var u := float(j)/8
			var x: float = -s*0.407*u
			var z := 0.088+0.381*sin(u*1.57)
			gate.tube(BONE if j%2==0 else "aa8968",[Vector4(x*0.79,-0.503,z*0.811,0.028),Vector4(x,-0.298,z,0.071),Vector4(x,0.134,z,0.073),Vector4(x*0.954,0.389,z*0.902,0.065),Vector4(x*0.905,0.578,z*0.635,0.046),Vector4(x*0.803,0.789+0.09*cos(j*1.53),z*0.527,0)])
		for j in [-1,1]:
			gate.tube(GOLD,[Vector4(0,0.273*j,0,0.049),Vector4(-s*0.125,0.273*j,0.373,0.049),Vector4(-s*0.27,0.273*j,0.512,0.049),Vector4(-s*0.401,0.273*j,0.537,0.049)])
		M.box(gate,IRON,-s*0.397,0,0.523,0.051,0.67,0.061)
		M.box(gate,FIRE,-s*0.397,0,0.559,0.013,0.42,0.014,1.5)
		F.taper(n.body,IRON,s*0.425,0.951,0,0.086,0.624,0.101,0.77)
		M.part(n.body,GOLD,s*0.425,1.57,0,0.097,0.114,0.097)

static func burrower(n: Monster) -> void:
	sigil(n,BLIGHT,0.86)
	n.body.visible = false
	var flesh := F.tissue(n.body)
	flesh.tube("622138",[Vector4(0,-0.42,0,0.152),Vector4(0,0.043,0,0.439),Vector4(0,0.437,-0.118,0.284),Vector4(0,0.784,-0.151,0.353),Vector4(0,1.148,0.044,0.426),Vector4(0,1.33,0.055,0.055)],20)
	for i in 5:
		F.loop(n.body,"ba6752",0,0.117+i*0.154,-0.089,0.379-0.057*sin(i*0.78),0.344,true).rotation.x = 0
	n.crown = F.tissue(n.body,0,1.213,0.179)
	var jaw := n.crown as F.Anatomy
	M.part(jaw,SKIN,0,0,0,0.454,0.452,0.32)
	M.part(jaw,BLACK,0,0,0.206,0.342,0.337,0.169)
	F.fangs(jaw,23,0.334,0.314,0.05)
	F.fangs(jaw,14,0.213,0.363,-0.17)
	M.part(jaw,BLIGHT,0,0,0.367,0.082,0.085,0.039,1.72)
	for s in [-1,1]:
		var claw := F.tissue(n.body,s*0.322,0.85,-0.052)
		n.limbs.append(claw)
		claw.tube("722238",[Vector4(0,0,0,0.141),Vector4(s*0.365,-0.182,0.056,0.122),Vector4(s*0.473,0.064,0.361,0.089),Vector4(s*0.42,0.327,0.403,0.144)])
		for j in 3:
			var x: float = s*(0.367+j*0.067)
			claw.tube(BONE,[Vector4(x,0.287,0.398,0.068),Vector4(x,0.512,0.459,0.053),Vector4(x*0.78,0.621,0.602,0.033),Vector4(x*0.42,0.57,0.721,0)])
			M.part(jaw,BLIGHT,s*(0.16+j*0.094),0.352-j*0.077,0.192,0.053,0.06,0.061,1.22)

static func ram(n: Monster) -> void:
	n.marker = M.pivot(n,0,0.06,0)
	n.marker.visible = false
	for s in [-1,1]:
		M.box(n.marker,FIRE,s*0.49,0,5.36,0.033,0.024,9.81,1.26)
		for j in 9:
			M.box(n.marker,FIRE,s*0.148,0,1.21+j,0.392,0.025,0.061,1.67).rotation.y = s*0.736
	M.part(n.body,"69202a",0,0.766,0,0.513,0.527,0.694)
	F.taper(n.body,IRON,0,1.008,0,0.588,0.218,0.693,0.71)
	var barding := F.tissue(n.body)
	for j in 9:
		var x := 0.091*(j-4)
		var y := 1.736-0.09*absf(j-5)
		barding.tube("572033" if j%2 else "8b2332",[Vector4(x,1.122,0.054,0.094),Vector4(x-0.077,y-0.2,0.017,0.091),Vector4(x-0.19,y,-0.239,0.05),Vector4(x-0.34,y+0.07,-0.527,0)])
	for j in 6:
		var x := -0.32+j*0.126
		barding.tube("5c4436",[Vector4(x,0.814,0.462,0.077),Vector4(x,0.593,0.601,0.063),Vector4(x*0.78,0.29+0.138*sin(j*0.647),0.574,0)])
		M.part(n.body,GOLD,x,0.562,0.641,0.037,0.034,0.019)
	for s in [-1,1]:
		for j in [-1,1]:
			var leg := F.tissue(n.body,s*0.364,0.706,j*0.394)
			n.limbs.append(leg)
			leg.tube(SKIN,[Vector4(0,0.216,0,0.149),Vector4(0,-0.077,0,0.189),Vector4(0,-0.311,-0.125,0.13),Vector4(0,-0.614,0,0.095)])
			F.taper(leg,IRON,0,-0.59,0.033,0.168,0.114,0.185,0.769)
			F.taper(leg,GOLD,0,-0.491,0.033,0.155,0.021,0.163,0.94)
		for j in 4:
			M.part(n.body,BONE,s*0.344,1.248,0.217-j*0.208,0.076,0.218-j*0.031,0.092,0,true).rotation.z = -s*0.44
	var h := F.tissue(n.body,0,1.12,0.427)
	n.crown = h
	h.tube("8b7362",[Vector4(0,-0.439,0.399,0.087),Vector4(0,-0.319,0.421,0.171),Vector4(0,-0.134,0.221,0.224),Vector4(0,0.089,0.118,0.395),Vector4(0,0.304,0,0.29),Vector4(0,0.387,0,0)],18,0.811)
	F.loop(h,GOLD,0,-0.437,0.561,0.139,0.136,true)
	for j in 6:
		F.loop(h,"bb8548",0.766+0.052*sin(j*0.97),-0.163-0.083*j,0.303,0.046,0.068).rotation.y = j%2*0.84
	M.part(h,"a82124",0.704,-0.737,0.303,0.098,0.151,0.101,0.34,true)
	n.glow = M.pivot(h,0,0,0)
	M.box(h,IRON,0,0.033,0.452,0.138,0.58,0.109).rotation.x = -0.19
	for s in [-1,1]:
		var curl := []
		for i in 41:
			var t := i/40.0
			var a := t*5.29-0.977
			var x: float = s*(0.552+sin(a)*(0.378-0.121*t))
			var z := 0.062-0.154*sin(t*PI)+0.629*t*t
			var y := 0.12+cos(a)*(0.403-0.087*t)
			var radius := 0.189*(1.0-pow(t,1.52))+0.008*cos(i*PI)
			curl.append(Vector4(x,y,z,maxf(0.001,radius)))
			if i==28 and s<0:
				curl.append(Vector4(x+0.015,y,z+0.028,0.005))
				break
		h.tube("dfb579",curl,18)
		h.tube("a87949",[Vector4(s*0.044,0.141,0.472,0.039),Vector4(s*0.282,0.292,0.394,0.032),Vector4(s*0.467,0.383,0.215,0.012)])
		for j in 3:
			h.tube("ead4a6",[Vector4(s*(0.206+0.021*j),0.019-j*0.042,0.313,0.035),Vector4(s*(0.154+0.02*j),-0.127-j*0.033,0.369,0.029),Vector4(s*0.129,-0.308-j*0.038,0.477,0)])
		M.part(h,BLACK,s*0.184,0.072,0.356,0.146,0.092,0.085)
		M.part(h,FIRE,s*0.183,0.067,0.424,0.082,0.036,0.029,1.73).rotation.z = s*0.43
		M.box(h,IRON,s*0.19,0.217,0.387,0.391,0.112,0.147).rotation.z = s*0.268
		M.part(h,BLACK,s*0.099,-0.273,0.51,0.043,0.069,0.035).rotation.z = -s*0.47
	M.part(n.glow,FIRE,0,0.215,0.503,0.056,0.112,0.041,2.1)

static func hexer(n: Monster) -> void:
	sigil(n,HEX,RADIUS)
	n.marker.visible = false
	n.marker.top_level = true
	var robe := F.tissue(n.body)
	robe.tube("392039",[Vector4(0,0.143,-0.096,0.094),Vector4(0,0.214,-0.109,0.319),Vector4(0,0.77,-0.048,0.192),Vector4(0,1.088,0,0.336),Vector4(0,1.208,0,0.166),Vector4(0,1.371,0,0.116)],16,0.776)
	for j in 10:
		var x := sin(TAU*j/10)
		var z := cos(TAU*j/10)
		robe.tube("693054" if j%2 else IRON,[Vector4(x*0.259,1.117,z*0.192,0.089),Vector4(x*0.154,0.704,z*0.172,0.055),Vector4(x*0.258,0.38,z*0.23-0.1,0.083),Vector4(x*0.413,0.1+0.12*sin(j*2.7),z*0.364-0.137,0)])
	n.crown = M.pivot(n.body,0,1.418,-0.123)
	F.loop(n.crown,GOLD,0,0,0,0.443,0.443,true)
	for j in 8:
		var p := M.pivot(n.crown,0,0,0)
		p.rotation.z = j*PI/4
		M.box(p,HEX,0,0.433,0,0.073,0.073,0.063,1.29).rotation.z = PI/4
	F.taper(n.body,BLACK,0,1.383,0,0.112,0.258,0.123,2.081)
	F.taper(n.body,GOLD,0,1.617,0,0.236,0.044,0.247,1.03)
	n.glow = M.pivot(n.body,0,1.084,0.58)
	M.part(n.glow,HEX,0,0,0,0.163,0.163,0.16,1.88)
	F.loop(n.glow,"ffdda3",0,0,0,0.211,0.217,true)
	for s in [-1,1]:
		robe.tube(BONE,[Vector4(s*0.228,1.636,0.081,0.065),Vector4(s*0.117,1.45,0.194,0.076),Vector4(s*0.048,1.263,0.226,0.048),Vector4(0,1.174,0.217,0)])
		M.part(n.body,HEX,s*0.089,1.441,0.24,0.041,0.084,0.029,2.13)
		for j in [-1,1]:
			robe.tube("613650",[Vector4(s*0.189,1.01+j*0.124,0,0.098),Vector4(s*0.431,1.01+j*0.371,0.131,0.082),Vector4(s*0.361,1.08+j*0.264,0.378,0.063),Vector4(s*0.223,1.08+j*0.202,0.574,0.054)])
			for k in 3:
				robe.tube(BONE,[Vector4(s*0.24,1.08+j*0.209,0.546,0.034),Vector4(s*0.172,1.08+j*0.231,0.551+k*0.046,0.017),Vector4(s*(0.092+k*0.016),1.08+j*0.194,0.612+k*0.042,0)])
