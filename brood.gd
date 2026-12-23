extends RefCounted

const M = preload("models.gd")
const F = preload("fiends.gd")
const BONE = "e8d2ae"
const IRON = "37313b"
const STEEL = "857b79"
const GOLD = "ca883b"
const RED = "9a1027"
const INK = "100d16"
const FIRE = "ff5c27"
const ROSE = "ff295e"
const TIDE = "41f9de"
const BELL_RADIUS = 3.32

class Beast extends Node3D:
	var pivot: Node3D
	var head: Node3D
	var hand: Node3D
	var tell: Node3D
	var feet: Array[Node3D] = []
	var clock := 0.0
	var age := 0.0
	var aim := Vector3.ZERO
	var started := false
	var locked := false

static func build(kind: String) -> Node3D:
	var n := Beast.new()
	n.name = kind.capitalize()
	n.pivot = M.pivot(n,0,0,0)
	match kind:
		"mimic": mimic(n)
		"spool": spool(n)
		"guard": guard(n)
		"lancer": lancer(n)
		"bellman": bellman(n)
		"drowned": drowned(n)
	preload("ambush.gd").weather(n.pivot)
	return n

static func tick(e: Dictionary,dt: float,feet: Vector3,arena: Node3D) -> Dictionary:
	var n: Beast = e.node
	var result := {velocity=Vector3.ZERO, shoot=0, contact=false, damage=false, vulnerable=true}
	if not n.started:
		n.started = true
		n.clock = -clampf(float(e.get("timer",1.4)),0.4,2.7)
	var diff := feet-n.position
	diff.y = 0
	var dir := diff.normalized()
	var dist := diff.length()
	var prev := n.clock
	n.clock += dt
	n.age += dt
	var t := n.clock
	if t>=0 and not n.locked:
		n.locked = true
		n.aim = dir if dist>0 else Vector3.BACK
	match e.k:
		"mimic":
			if t<0 and dist<2.8:
				n.clock = 0
			var gape := smoothstep(0,0.44,t)-smoothstep(0.94,1.12,t)
			n.head.rotation.x = -0.164-gape*1.03
			n.hand.scale.z = 0.29+gape*0.71
			n.pivot.position.y = 0.431*sin(PI*clampf((t-0.53)/0.58,0,1))
			result.contact = t>=0.48 and t<1.17
			if result.contact:
				result.velocity = n.aim*7.61
			if t>=1.69:
				n.clock = -1.64
		"spool":
			var spin := smoothstep(0,0.64,t)-smoothstep(1.48,1.94,t)
			n.pivot.rotation.y = n.age*2+9*spin*t
			n.head.rotation.y = -n.pivot.rotation.y
			n.head.rotation.z = 0.22*sin(n.age*6)
			n.tell.scale = Vector3.ONE*(0.39+spin)
			result.velocity = dir*clampf(dist-3.1,-2.61,2.29)+dir.cross(Vector3.UP)*sin(n.age*2)*3.02
			for strike in [0.69,1.04,1.39]:
				if prev<strike and t>=strike:
					result.shoot = 1
			result.contact = true
			if t>=1.96:
				n.clock = -1.7
		"guard":
			var expose := smoothstep(0,0.39,t)-smoothstep(1.83,2.19,t)
			n.hand.rotation.y = 1.41*expose
			n.head.rotation.x = expose*0.22
			result.vulnerable = expose>0.38
			result.velocity = dir*(1.12 if t<0 else 0.29)
			result.contact = true
			if prev<0.92 and t>=0.92:
				result.shoot = 3
			if t>=2.19:
				n.clock = -1.73
		"lancer":
			var thrust := smoothstep(0.71,0.89,t)-smoothstep(1.12,1.61,t)
			n.hand.position.z = 0.11-0.31*smoothstep(0,0.54,t)+0.311*smoothstep(1.22,1.61,t)+thrust*0.68
			n.tell.visible = t>=0 and t<0.89
			if n.locked:
				n.pivot.rotation.y = atan2(n.aim.x,n.aim.z)-n.rotation.y
			if t<0:
				result.velocity = dir*2.35
				if dist>4.9:
					n.clock = minf(n.clock,-0.05)
			if prev<0.89 and t>=0.89:
				var reach := diff.dot(n.aim)
				result.damage = reach>=0 and reach<=3.35 and absf(diff.cross(n.aim).y)<0.56
			if t>=1.63:
				n.pivot.rotation.y = 0
				n.clock = -1.45
		"bellman":
			result.velocity = dir*(1.68 if t<0 else 0.13)
			n.head.rotation.x = (0.13+0.59*smoothstep(0,1.18,t)-0.58*smoothstep(1.29,1.79,t))*sin(n.age*7)
			n.tell.visible = t>=0 and t<1.57
			n.hand.scale = Vector3.ONE*(0.081+0.916*smoothstep(0,1.25,t))
			if prev<1.25 and t>=1.25:
				result.damage = dist<BELL_RADIUS
				result.shoot = 5
			if t>=1.78:
				n.clock = -2.04
		"drowned":
			var dive := smoothstep(0,0.36,t)-smoothstep(1.23,1.57,t)
			n.pivot.position.y = -1.775*dive
			n.pivot.visible = dive<0.916
			n.tell.visible = dive>0.071
			n.tell.rotation.y = n.age*5
			n.head.rotation.z = 0.206*sin(n.age*3)
			result.vulnerable = dive<0.54
			result.contact = dive<0.38
			result.velocity = dir*1.22 if dive<0.45 else (dir*clampf(dist-2.1,-3,4.6)+dir.cross(Vector3.UP)*2.21)
			for strike in [1.93,2.57]:
				if prev<strike and t>=strike:
					result.shoot = 4 if strike<2 else 2
			if t>=2.92:
				n.clock = -1.36
	if n.clock<0:
		n.locked = false
	for i in n.feet.size():
		n.feet[i].rotation.x = (0.27 if i%2 else -0.27)*sin(n.age*8+i*0.55)*minf(1.0,result.velocity.length())
	return result

static func mimic(n: Beast) -> void:
	M.box(n.pivot,"281721",0,0.36,0,1.12,0.533,0.756)
	for j in 4:
		M.box(n.pivot,["563229","492528","693a26","51252a"][j],0,0.159+j*0.129,0,1.16,0.121,0.781)
	M.box(n.pivot,RED,0,0.647,0,1.123,0.094,0.738)
	n.head = M.pivot(n.pivot,0,0.71,-0.364)
	n.hand = M.pivot(n.pivot,0,0.736,0.046)
	n.head.rotation.x = -0.164
	n.hand.scale.z = 0.41
	var lid := F.tissue(n.head)
	lid.tube("612c1e",[Vector4(-0.583,0.143,0.359,0),Vector4(-0.582,0.143,0.359,0.319),Vector4(0.584,0.143,0.359,0.319),Vector4(0.586,0.143,0.359,0)],28,1.19)
	M.box(n.head,"50212a",0,0.123,0.36,1.171,0.221,0.774)
	M.box(n.head,RED,0,0.011,0.352,1.153,0.091,0.747)
	M.box(n.head,GOLD,0,0.101,0.765,0.238,0.291,0.052)
	M.part(n.head,INK,0,0.101,0.795,0.096,0.103,0.042)
	M.part(n.head,FIRE,0,0.101,0.828,0.038,0.077,0.021,1.87)
	var roots := F.tissue(n.pivot)
	for j in 5:
		var a := j*0.92
		var x := 0.093*j-0.09
		lid.tube("94563a",[Vector4(x,0.391,0.381,0.069),Vector4(x-0.044,0.559,0.312,0.052),Vector4(x+0.052,0.732+0.072*cos(a),0.364,0.036),Vector4(x+0.196,0.786+0.122*cos(a),0.429,0)])
		M.part(n.head,"e7ba6f",x,0.453,0.423,0.044,0.021,0.103).rotation.z = a
	var tongue := F.tissue(n.hand)
	tongue.tube("c12843",[Vector4(0,0,0,0.132),Vector4(-0.109,0.126,0.427,0.161),Vector4(-0.148,0.029,0.734,0.087),Vector4(0.052,-0.301,0.947,0)],12,0.42)
	for s in [-1,1]:
		var arc := []
		for j in 15:
			arc.append(Vector4(s*0.461,0.131+sin(j*PI/14)*0.334,0.359+cos(j*PI/14)*0.397,0.042))
		lid.tube(GOLD,arc,8)
		for j in 3:
			var x: float = s*(0.555+j*0.041)
			roots.tube("812434",[Vector4(s*0.466,0.334,0,0.094),Vector4(x,0.416+0.06*j,0.102*j,0.067),Vector4(x*1.32,0.088,0.14*j,0.043),Vector4(x*1.29,0.042,0.226+0.12*j,0)])
			roots.tube(BONE,[Vector4(x*1.32,0.112,0.14*j,0.046),Vector4(x*1.29,0.042,0.237+0.12*j,0)])
		roots.tube("631522",[Vector4(0.18*s,0.637,0.4,0.063),Vector4(0.236*s,0.501,0.403,0.037),Vector4(0.264*s,0.384,0.403,0)])
		M.box(n.pivot,GOLD,s*0.46,0.346,0,0.112,0.589,0.807)
		M.part(n.head,FIRE,s*0.234,-0.044,0.45,0.121,0.063,0.091,1.42)
		for j in 3:
			M.part(n.pivot,IRON,s*0.461,0.181+0.18*j,0.414,0.032,0.032,0.017)
	for i in 12:
		M.part(n.pivot,BONE,(i-5.5)*0.084,0.733,0.348,0.042,0.094,0.038,0,true)
		M.part(n.head,BONE,(i-5.5)*0.084,-0.079,0.664,0.044,0.139 if i%3==0 else 0.092,0.04,0,true).rotation.x = PI

static func spool(n: Beast) -> void:
	F.taper(n.pivot,"7f2731",0,0.52,0,0.244,0.304,0.244,1.0)
	for i in 9:
		F.loop(n.pivot,RED if i%2 else "de764d",0,0.305+i*0.048,0,0.271,0.271,true).rotation.x = 0.064*sin(i*2)
	for y in [0.247,0.779]:
		F.taper(n.pivot,"976243",0,y,0,0.373,0.054,0.373,1)
	var skull := F.tissue(n.pivot,0,1.093,0)
	n.head = skull
	skull.rotation.z = 0.19
	skull.tube("c6a37c",[Vector4(0,-0.309,0,0.066),Vector4(0,-0.247,0,0.219),Vector4(0,-0.099,0.017,0.303),Vector4(-0.027,0.123,0,0.309),Vector4(-0.059,0.243,-0.033,0.228),Vector4(-0.096,0.336,0,0.108),Vector4(-0.181,0.431,0.091,0)],18,0.781)
	# Frayed seam, mismatched button and bunches of pulled thread.
	skull.tube("503229",[Vector4(-0.29,-0.017,0.019,0.024),Vector4(-0.19,0.173,0.163,0.023),Vector4(0.019,0.141,0.249,0.024),Vector4(0.189,0.207,0.063,0.015)])
	for j in 7:
		var x := (j-3)*0.051
		M.box(skull,INK,x,0.151+0.013*sin(j),0.226-1.026*x*x,0.013,0.076,0.031).rotation.z = 0.427
	for j in 9:
		var x := -0.114+j*0.022
		skull.tube("6e2339",[Vector4(x,0.24,0,0.024),Vector4(x-0.177,0.412+j*0.01,0.042,0.017),Vector4(x-0.361,0.352+0.021*j,0.061,0.011),Vector4(x-0.398,0.14+0.035*j,0.126,0)])
	for i in 4:
		var a := i*PI/2
		M.part(skull,"d57b54",0.125+0.043*sin(a),0.038+0.043*cos(a),0.276,0.016,0.016,0.014)
	F.loop(skull,"895939",0.129,0.038,0.247,0.106,0.106,true)
	n.tell = M.pivot(skull,0,0.059,0.213)
	for s in [-1,1]:
		M.part(skull,INK,s*0.121,0.038,0.232,0.092,0.089,0.044)
		if s<0:
			M.part(n.tell,ROSE,-0.104,0,0.063,0.042,0.048,0.031,1.92)
		for j in 3:
			var leg := F.tissue(n.pivot,0,0.324,j*0.132-0.132)
			n.feet.append(leg)
			leg.tube("7b4437",[Vector4(0,0,0,0.048),Vector4(s*0.397,0.113,j*0.097-0.097,0.056),Vector4(s*0.617,-0.331,j*0.276-0.276,0)])
		if s>0:
			skull.tube(STEEL,[Vector4(0,-0.12,0,0.024),Vector4(0.432,0.533,0,0.017)])
			F.loop(skull,STEEL,0.467,0.584,0,0.038,0.079).rotation.z = -0.594
			skull.tube(ROSE,[Vector4(0.48,0.541,0.04,0.011),Vector4(0.557,0.436,0.038,0.014),Vector4(0.499,0.161,0.046,0.013),Vector4(0.387,-0.061,0.05,0)])
	for i in 7:
		M.box(skull,INK,(i-3)*0.041,-0.132+0.007*abs(i-3),0.241,0.019,0.068,0.027).rotation.z = 0.38 if i%2 else -0.42

static func legs(n: Beast, color: String) -> void:
	for s in [-1,1]:
		var leg := F.tissue(n.pivot,s*0.151,0.812,0)
		n.feet.append(leg)
		leg.tube(color,[Vector4(0,0,0,0.086),Vector4(s*0.064,-0.362,0.079,0.058),Vector4(s*0.067,-0.715,-0.017,0.044)])
		M.part(leg,color,s*0.064,-0.362,0.079,0.074,0.079,0.084)
		M.box(leg,IRON,s*0.068,-0.734,0.053,0.159,0.134,0.278)

static func guard(n: Beast) -> void:
	legs(n,IRON)
	F.taper(n.pivot,RED,0,0.8,0,0.367,0.283,0.334,0.68)
	F.taper(n.pivot,IRON,0,1.16,0,0.272,0.265,0.222,1.53)
	n.head = M.pivot(n.pivot,0,1.565,0)
	F.taper(n.head,STEEL,0,0,0,0.237,0.219,0.217,0.98)
	M.box(n.head,INK,0,0,0.215,0.357,0.088,0.061)
	M.box(n.head,FIRE,0,0,0.247,0.263,0.023,0.025,1.6)
	M.box(n.head,GOLD,0,-0.031,0.259,0.042,0.264,0.051)
	n.hand = M.pivot(n.pivot,0.428,0.774,0.411)
	var crest := F.tissue(n.head)
	for j in 8:
		var x := 0.021*j
		crest.tube("7c1730" if j%2 else "b3313e",[Vector4(x,0.184,0,0.044),Vector4(x-0.18,0.411,0,0.048),Vector4(x-0.341,0.357+0.016*j,-0.032,0.034),Vector4(x-0.44,0.125+j*0.037,-0.105,0)])
	var face := F.tissue(n.hand)
	for i in 9:
		var h := 0.691-0.046*absi(i-4)
		var x := -i*0.106
		M.box(n.hand,STEEL if i in [0,4,8] else IRON,x,0,0,0.109,h*2,0.109)
		if i in [1,2,3,5,6,7]:
			var top := 0.31+0.112*absi(i-4)
			face.tube("bb9057",[Vector4(x,-0.238,0.063,0.041),Vector4(x,top-0.113,0.074,0.039),Vector4(x,top,0.126,0.051),Vector4(x,top+0.066,0.159,0.027)])
			M.box(n.hand,INK,x,top-0.012,0.173,0.042,0.099,0.016)
			M.box(n.hand,FIRE,x,top-0.041,0.184,0.025,0.023,0.016,0.9)
		for s in [-1,1]:
			M.part(n.hand,GOLD,x,s*(h-0.05),0.074,0.036,0.036,0.022)
	for s in [-1,1]:
		M.part(n.pivot,STEEL,s*0.388,1.283,0,0.213,0.201,0.226)
		face.tube(GOLD,[Vector4(-0.426,-0.641,0.079,0.012),Vector4(-0.426+s*0.337,-0.295,0.079,0.047),Vector4(-0.426+s*0.402,0.237,0.079,0.033),Vector4(-0.426+s*0.49,0.723,0.079,0)])
		M.box(n.hand,GOLD,-0.426+s*0.149,-0.218,0.144,0.052,0.529,0.041).rotation.z = -s*0.604
	F.loop(n.hand,GOLD,-0.424,-0.061,0.171,0.183,0.201,true)
	M.part(n.hand,RED,-0.424,-0.061,0.113,0.147,0.153,0.131)
	M.part(n.hand,GOLD,-0.424,-0.061,0.241,0.084,0.148,0.081)

static func lancer(n: Beast) -> void:
	legs(n,BONE)
	var ribs := F.tissue(n.pivot)
	F.taper(n.pivot,BONE,0,1.115,-0.087,0.061,0.437,0.071,1.2)
	F.taper(n.pivot,"53232c",0,0.758,0,0.237,0.123,0.159,0.86)
	n.hand = M.pivot(n.pivot,-0.312,1.151,0.11)
	M.box(n.hand,"733c2a",0,0,0.414,0.071,0.068,2.824)
	var barb := F.tissue(n.hand)
	barb.tube(STEEL,[Vector4(0,0,1.612,0.058),Vector4(0,0,1.844,0.126),Vector4(0,0.071,2.104,0.071),Vector4(0,0.223,2.338,0)],7,0.48)
	for j in 3:
		barb.tube("987656",[Vector4(0,0,1.853+0.12*j,0.046),Vector4(-0.135,0.074,1.737+0.125*j,0)])
		barb.tube("711634",[Vector4(0.01,0,1.511+0.052*j,0.036),Vector4(0.161,-0.157,1.228+0.097*j,0.044),Vector4(0.301,-0.36,0.814+0.132*j,0)])
	F.taper(n.hand,RED,0,-0.108,1.667,0.079,0.166,0.032,0.72)
	n.tell = M.pivot(n.pivot,0,0.053,0)
	n.tell.visible = false
	for s in [-1,1]:
		M.box(n.tell,FIRE,s*0.546,0,1.677,0.048,0.033,3.35,1.46)
		for j in 5:
			var y := 1.335-0.077*j
			ribs.tube(BONE,[Vector4(0,y,-0.103,0.042),Vector4(s*(0.279-0.019*j),y,-0.024,0.035),Vector4(s*0.184,y-0.072,0.147,0.029),Vector4(s*0.037,y-0.058,0.186,0.015)])
		ribs.tube(BONE,[Vector4(s*0.177,1.344,0,0.074),Vector4(s*0.358,1.004,0.132,0.047),Vector4(-0.308,1.147,0.321+0.238*s,0.041)])
		M.part(n.pivot,INK,s*0.087,1.566,0.162,0.084,0.067,0.049).rotation.z = s*0.47
		M.part(n.pivot,FIRE,s*0.087,1.562,0.207,0.038,0.016,0.02,1.54)
		ribs.tube("c6a37a",[Vector4(0,1.614,0.188,0.017),Vector4(s*0.154,1.676,0.164,0.048),Vector4(s*0.243,1.803,-0.03,0.032),Vector4(s*0.235,1.965,-0.241,0)])
		ribs.tube("c2a67d",[Vector4(s*0.294,1.335,0,0.051),Vector4(s*0.368,1.119,0.087,0.039),Vector4(s*0.343,1.006,0.134,0.054)])
	ribs.tube(BONE,[Vector4(0,1.411,0.229,0.06),Vector4(0,1.511,0.105,0.097),Vector4(0,1.639,0,0.184),Vector4(0,1.776,-0.08,0.144),Vector4(0,1.868,-0.249,0)],16,0.91)
	M.part(n.pivot,INK,0,1.479,0.243,0.031,0.061,0.022)
	for j in 6:
		M.box(n.pivot,BONE,0.024*(j-2.5),1.399,0.222,0.019,0.064,0.092)
		ribs.tube("7d1d30" if j%2 else "572130",[Vector4(0.051,1.354,-0.063,0.084),Vector4(0.296,1.439-0.029*j,0.017+0.028*j,0.072),Vector4(0.404,1.302-0.051*j,0.006,0.069),Vector4(0.534+0.021*j,0.749+0.072*sin(j),-0.204,0)])
	M.box(n.tell,FIRE,0,0,3.35,1.131,0.037,0.057,1.39)

static func bellman(n: Beast) -> void:
	F.taper(n.pivot,"5b1627",0,0.646,0,0.443,0.626,0.397,0.62)
	for i in 12:
		var fold := M.pivot(n.pivot,0,0.606,0)
		fold.rotation.y = TAU*i/12
		F.taper(fold,IRON if i%2 else "762736",0,0,0.312,0.109,0.546,0.073,0.54).rotation.x = -0.162
	n.head = M.pivot(n.pivot,0,1.744,0)
	var bronze := F.tissue(n.head)
	bronze.tube("997849",[Vector4(0,-0.606,0,0.457),Vector4(0,-0.539,0,0.362),Vector4(0,-0.432,0,0.329),Vector4(0,-0.29,0,0.285),Vector4(0,-0.123,0,0.263),Vector4(0,-0.061,0,0.239),Vector4(0,0,0,0)],32)
	for j in 4:
		var radius := [0.45,0.385,0.278,0.261][j] as float
		F.loop(n.head,GOLD,0,[-0.605,-0.545,-0.212,-0.166][j],0,radius,radius,true).rotation.x = 0
	var habit := F.tissue(n.pivot)
	for s in [-1,1]:
		habit.tube("7d3445",[Vector4(0,0.992,0,0.172),Vector4(s*0.354,0.902,0.101,0.149),Vector4(s*0.501,0.591,0.097,0.109),Vector4(s*0.359,0.757,0.324,0.159),Vector4(s*0.261,0.84,0.397,0.109)])
		habit.tube("a27842",[Vector4(s*0.173,1.048,0.223,0.068),Vector4(s*0.102,0.653,0.341,0.064),Vector4(s*0.232,0.169,0.363,0.048),Vector4(s*0.221,0.084,0.383,0)],9,0.22)
		for i in 4:
			habit.tube(BONE,[Vector4(s*0.277,0.844-i*0.024,0.403,0.027),Vector4(s*0.184,0.91-i*0.028,0.495,0.02),Vector4(s*0.143,0.889-i*0.023,0.534,0.012)])
	for j in 9:
		F.loop(n.pivot,"a27842",-0.281+0.078*j,1.699-j*0.106,0.061+0.379*sin(0.33*j),0.047,0.079).rotation.z = -0.5
	bronze.tube("3f8274",[Vector4(-0.174,-0.081,0.059,0.097),Vector4(-0.391,-0.051,0.086,0.078),Vector4(-0.528,0.148,0.108,0.124),Vector4(-0.622,0.223,0.315,0.204)],21)
	M.part(n.head,INK,-0.622,0.223,0.315,0.182,0.177,0.046)
	F.loop(n.head,GOLD,-0.622,0.223,0.344,0.204,0.204,true)
	M.part(n.head,"88facc",-0.622,0.223,0.36,0.079,0.077,0.019,1.4)
	M.part(n.head,GOLD,0,-0.096,0,0.261,0.126,0.259)
	F.loop(n.head,GOLD,0,0.063,0,0.087,0.108)
	M.part(n.head,FIRE,0,-0.659,0.179,0.112,0.132,0.112,1.7)
	for i in 10:
		var cut := M.pivot(n.head,0,0,0)
		cut.rotation.y = TAU*i/10
		M.box(cut,INK,0,-0.354,0.321,0.051,0.243,0.022).rotation.x = -0.293
		M.box(cut,"a6efdb",0,-0.349,0.331,0.013,0.147,0.022,1.1).rotation.x = -0.293
	n.tell = M.pivot(n.pivot,0,0.061,0)
	n.hand = M.pivot(n.tell,0,0.016,0)
	n.tell.visible = false
	for parent in [n.hand,n.tell]:
		var ring := F.loop(parent,"ffa629",0,0,0,BELL_RADIUS,BELL_RADIUS,true)
		ring.rotation.x = 0
		ring.scale.y = 0.62
		ring.material_override = ring.material_override.duplicate()
		ring.material_override.emission_energy_multiplier = 1.65

static func drowned(n: Beast) -> void:
	legs(n,"487476")
	var trunk := F.tissue(n.pivot)
	trunk.tube("457274",[Vector4(0,0.661,0,0.161),Vector4(0,0.841,0,0.213),Vector4(0,1.141,-0.077,0.311),Vector4(0,1.32,-0.072,0.19),Vector4(0,1.451,0.106,0.094)],16,0.76)
	n.head = M.pivot(n.pivot,0,1.476,0.133)
	var shell := F.tissue(n.head)
	shell.tube("517474",[Vector4(-0.039,-0.213,0.128,0.072),Vector4(-0.03,-0.092,0.029,0.194),Vector4(0,0.046,0,0.246),Vector4(0.061,0.214,-0.048,0.16),Vector4(0.128,0.278,-0.161,0)],19,0.834)
	M.part(n.head,INK,0,-0.117,0.186,0.109,0.092,0.061)
	for i in 9:
		var a := i*TAU/9
		shell.tube("b1ab8a",[Vector4(sin(a)*0.103,-0.116+cos(a)*0.089,0.22,0.018),Vector4(sin(a)*0.049,-0.116+cos(a)*0.057,0.269,0)])
	for j in 5:
		var x := 0.166+j*0.062
		var y := 0.51-0.048*j
		shell.tube("aa543d",[Vector4(0.079,0.106,0.012,0.067),Vector4(x,0.183,0.037,0.049),Vector4(x-0.031,y,0.01,0.027),Vector4(x+0.071,y+0.104,0,0.009)])
		shell.tube("db876a",[Vector4(x-0.021,y-0.066,0.013,0.031),Vector4(x+0.061,y-0.036,0.072,0.018),Vector4(x+0.084,y+0.118,0.081,0)])
	for j in 8:
		var x := -0.362-0.075*cos(j*2.7)
		var y := 1.16+j*0.026
		trunk.tube("a59b79",[Vector4(-0.206,1.132,0.021,0.091),Vector4(x,y,0.116,0.092),Vector4(x*1.14,y+0.044,0.183,0.049)])
		M.part(n.pivot,INK,x*1.14,y+0.044,0.183,0.036,0.029,0.014)
	for j in 6:
		trunk.tube("143937",[Vector4(-0.242,1.144,0.062,0.028),Vector4(-0.268+0.024*j,0.814,0.181,0.033),Vector4(-0.317+0.052*j,0.614,0.171,0.028),Vector4(-0.441+0.098*j,0.204+0.088*sin(j*4),0.133,0)])
	for s in [-1,1]:
		M.part(n.head,INK,s*0.095,0.037,0.182,0.087,0.061,0.042)
		M.part(n.head,TIDE,s*0.095,0.037,0.223,0.049,0.017,0.023,1.83)
		trunk.tube("366165",[Vector4(s*0.209,1.209,0,0.106),Vector4(s*0.383,0.858,0.102,0.069),Vector4(s*0.44,0.481,0.237,0.061)])
		for i in 4:
			var x: float = s*(0.374+i*0.044)
			trunk.tube("91b9a3",[Vector4(s*0.421,0.511,0.244,0.035),Vector4(x,0.364,0.271,0.021),Vector4(x,0.33,0.341,0)])
			trunk.tube("214541",[Vector4(s*0.092,1.678,0.093,0.049),Vector4(s*0.192,1.554,0.072*i,0.046),Vector4(s*0.239,1.32,0.074*i,0.024),Vector4(s*0.178,1.064+0.071*i,0.12+0.062*i,0)])
	for j in 11:
		var a := TAU*j/11
		F.loop(n.pivot,STEEL,0.283*sin(a),1.08+0.13*cos(a),0.283*cos(a),0.086,0.054).rotation.y = a+0.78*(j%2)
	n.tell = M.pivot(n,0,0.054,0)
	n.tell.visible = false
	for j in 3:
		var ring := F.loop(n.tell,TIDE,0.073*j,0,0,0.32+j*0.14,0.309+j*0.132,true)
		ring.rotation.x = 0
