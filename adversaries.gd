extends RefCounted

const M = preload("models.gd")
const F = preload("fiends.gd")
const DARK = "201828"
const BRONZE = "a66939"
const IVORY = "eee0be"
const FIRE = "ff6b25"

class Creature extends Node3D:
	var age := 0.0
	var body: Node3D
	var light: Node3D
	var limbs: Array[Node3D] = []
	var alternate := false

static func build(kind: String) -> Creature:
	var n = Creature.new()
	n.body = M.pivot(n,0,0,0)
	match kind:
		"wick": _wick(n)
		"shears": _shears(n)
		"nautilus": _nautilus(n)
		"corona": _corona(n)
	return n

static func _wick(n: Creature):
	var b = n.body
	M.part(b,"756055",0,0.61,0,0.44,0.42,0.39)
	M.part(b,IVORY,0,0.85,0,0.42,0.51,0.37)
	for i in 12:
		var a = TAU*i/12
		M.part(b,"d8b287",0.36*sin(a),0.53,0.31*cos(a),0.097,0.23+0.12*cos(5*a),0.09)
	for s in [-1,1]:
		M.part(b,DARK,s*0.154,0.91,0.319,0.112,0.144,0.065).rotation.z = 0.3*s
		M.part(b,FIRE,s*0.145,0.9,0.378,0.046,0.08,0.023,1.8)
		var arm = F.tissue(b,s*0.32,0.62,0)
		n.limbs.append(arm)
		arm.tube(IVORY,[Vector4(0,0,0,0.09),Vector4(s*0.29,-0.13,0,0.06),Vector4(s*0.4,0.11,0.09,0.035)])
		M.part(arm,BRONZE,s*0.4,0.11,0.09,0.13,0.045,0.13)
		M.part(arm,FIRE,s*0.4,0.23,0.09,0.064,0.13,0.064,1.7,true)
	M.part(b,DARK,0,1.37,0,0.032,0.12,0.032)
	n.light = M.pivot(b,0,1.36,0)
	M.part(n.light,FIRE,0,0.19,0,0.159,0.28,0.155,1.2,true)
	M.part(n.light,"fff4b1",0,0.09,0.08,0.076,0.15,0.053,1.8)

static func _shears(n: Creature):
	var b = n.body
	M.part(b,"372b37",0,0.59,0,0.58,0.4,0.44)
	for i in 4:
		M.part(b,"866343",0,0.71-i*0.048,-0.07-i*0.165,0.52-i*0.061,0.33,0.23)
	for s in [-1,1]:
		var arm = F.tissue(b,0.38*s,0.68,0.11)
		n.limbs.append(arm)
		arm.tube("654643",[Vector4(0,0,0,0.15),Vector4(s*0.35,-0.12,0.14,0.1),Vector4(s*0.42,0.09,0.25,0.12)])
		arm.tube("d2c8bc",[Vector4(0.42*s,0.04,0.25,0.12),Vector4(0.53*s,0.5,0.32,0.18),Vector4(0.37*s,0.89,0.37,0.105),Vector4(0.12*s,1.05,0.43,0)],9,0.4)
		M.part(arm,BRONZE,0.42*s,0.09,0.25,0.17,0.16,0.16)
		for i in 3:
			var leg = F.tissue(b,s*0.31,0.48,0.22-i*0.29)
			n.limbs.append(leg)
			leg.tube("978580",[Vector4(0,0,0,0.115),Vector4(s*0.38,0.07,0.04,0.088),Vector4(s*0.53,-0.48,0.12,0.01)])
	n.light = M.part(b,FIRE,0,0.73,0.42,0.29,0.068,0.047,2)

static func _nautilus(n: Creature):
	var b = n.body
	M.part(b,"223b52",0,1,0,0.72,0.72,0.42)
	var shell = F.tissue(b)
	var path := []
	for i in 48:
		var a = i*0.29
		var radius = 0.08+i*0.015
		path.append(Vector4(sin(a)*radius,1+cos(a)*radius,0.19+i*0.005,0.066+i*0.003))
		if i%2==0:
			M.part(b,"70bbad",sin(a)*radius,1+cos(a)*radius,0.27+i*0.005,0.099,0.099,0.12,0.2)
	shell.tube("bd9b72",path)
	for i in 7:
		var x = (i-3)*0.16
		var leg = F.tissue(b,x,0.67,0.28)
		n.limbs.append(leg)
		leg.tube("489e94",[Vector4(0,0,0,0.1),Vector4(0,-0.23,0.17,0.08),Vector4(x*0.4,-0.42,0.07,0.05),Vector4(x*0.73,-0.54,0.21,0.006)])
	n.light = M.pivot(b,0,1,0.51)
	M.part(n.light,"fcc97b",0,0,0,0.256,0.256,0.19,0.9)
	M.part(n.light,DARK,0,0,0.17,0.065,0.18,0.041)

static func _corona(n: Creature):
	var b = n.body
	n.limbs.append(M.pivot(b,0,1.22,0))
	for i in 16:
		var spoke = M.pivot(n.limbs[0],0,0,0)
		spoke.rotation.z = i*TAU/16
		M.box(spoke,BRONZE,0,0.74,0,0.32,0.16,0.21)
		M.part(spoke,"f58d36",0,0.74,0.12,0.042,0.05,0.034,1.1)
		M.part(spoke,"875442",0,0.91,0,0.122,0.16 if i%2 else 0.34,0.13,0,true).rotation.z = 0.29
	M.part(b,DARK,0,1.22,0,0.55,0.55,0.45)
	n.light = M.part(b,FIRE,0,1.22,0.31,0.39,0.39,0.23,1.3)
	for i in 6:
		var iris = M.pivot(b,0,1.22,0.46)
		iris.rotation.z = i*TAU/6
		M.part(iris,"44222e",0,0.38,0,0.162,0.29,0.07,0,true).rotation.z = 2.82

static func tick(e,dt: float,feet: Vector3) -> Dictionary:
	var n: Creature = e.node
	n.age += dt
	e.timer -= dt
	var t: float = e.timer
	var delta := feet-n.position
	delta.y = 0
	var dir := delta.normalized()
	var side := dir.cross(Vector3.UP)
	var distance := delta.length()
	var pulse := 1.0-smoothstep(0.0,0.65,t)
	var result := {velocity=Vector3.ZERO,shoot=0,contact=false,damage=false,vulnerable=true}
	if t<0.65 and not e.warned:
		e.warned = true
		e.heading = dir
	match e.k:
		"wick":
			n.body.position.y = 0.08*sin(n.age*3)
			for i in 2:
				n.limbs[i].rotation.z = (1 if i else -1)*pulse
			n.light.scale = Vector3.ONE*(1+0.64*pulse+0.11*sin(n.age*18))
			result.velocity = dir*clampf(distance-5,-1.05,1.42)+side*0.7*sin(n.age)
			if t<=0:
				result.shoot = 1
				e.timer = 3.1
		"shears":
			var charging := t<=0 and t> -0.46
			result.velocity = e.heading*7 if charging else (dir*1.95 if t>0.65 else Vector3.ZERO)
			result.contact = charging
			n.light.scale.y = 0.068+0.08*pulse
			for i in n.limbs.size():
				if i%4==0:
					n.limbs[i].rotation.z = (-1 if i==0 else 1)*(0.65 if charging else -0.36*pulse)
				else:
					n.limbs[i].rotation.x = 0.34*sin(n.age*9+i*PI)
			if t<= -0.96:
				e.timer = 2.4
		"nautilus":
			n.body.position.y = 0.083*sin(n.age*3)
			n.light.scale = Vector3.ONE*(1+0.43*pulse)
			for i in n.limbs.size():
				n.limbs[i].rotation.x = 0.42*sin(n.age*4+i)
			result.velocity = side*(1.9 if n.alternate else -1.9)+dir*clampf(distance-6,-1.15,2)
			if t<=0:
				result.shoot = 4 if n.alternate else 2
				n.alternate = not n.alternate
				e.timer = 2.5 if n.alternate else 1.8
		"corona":
			n.limbs[0].rotation.z += dt*(1.1+pulse*5.2)
			n.light.scale = Vector3.ONE*(0.29+0.18*pulse)
			result.velocity = dir*clampf(distance-4,-1,1.68)*(1-pulse)
			if t<=0:
				result.shoot = 10
				e.timer = 3.3
	if e.timer>0.65:
		e.warned = false
	return result
