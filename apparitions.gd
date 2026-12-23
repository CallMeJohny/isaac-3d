extends RefCounted

const M = preload("models.gd")
const INK = "272039"
const BONE = "deebed"
const SEA = "70ffe2"
const PINK = "ff5b94"
const STEEL = "5a7987"
const BRASS = "e59752"

static func build(k):
	var root = Node3D.new()
	var b = M.pivot(root,0,0.84,0)
	match k:
		"axon":
			M.part(b,"79356a",0,0,0,0.54,0.51,0.51)
			for i in 9:
				var p = M.pivot(b,0,0,0)
				p.rotation.z = TAU*i/9
				M.part(p,"ad5183",0,0.49,0,0.112,0.34,0.13)
				for s in [-1,1]:
					M.part(p,SEA,0.11*s,0.82,0,0.041,0.18,0.045,0.9).rotation.z = -s*0.64
			M.part(b,SEA,0,0,0.42,0.29,0.29,0.2,1.3)
			M.part(b,INK,0,0,0.61,0.08,0.19,0.03)
		"coil":
			for j in 17:
				var a = j*0.76
				M.part(b,"a65e91" if j%2 else "603874",cos(a)*0.32,j*0.069-0.64,sin(a)*0.32,0.21,0.15,0.21)
			M.part(b,INK,0,0.43,0.12,0.44,0.33,0.37)
			for s in [-1,1]:
				M.part(b,PINK,s*0.15,0.45,0.46,0.087,0.066,0.071,1.65)
				M.part(b,"da92e1",s*0.34,0.65,0,0.095,0.29,0.09,0.5,true).rotation.z = -s*0.51
		"glia":
			M.part(b,PINK,0,0,0,0.38,0.38,0.38,0.85)
			for j in 6:
				var p = M.pivot(b,0,0,0)
				p.rotation.z = TAU*j/6
				M.part(p,"58769a",0,0.48,0,0.31,0.28,0.47)
				M.part(p,"abe5f3",0,0.49,0.32,0.19,0.33,0.17,0.28,true)
			M.part(b,SEA,0,0,0.42,0.2,0.23,0.12,1.35)
		"drip":
			M.box(b,STEEL,0,0.16,0,0.067,1.88,0.067)
			M.box(b,BONE,0,1.07,0,1.06,0.071,0.07)
			for s in [-1,1]:
				M.box(b,STEEL,s*0.27,-0.65,0,0.65,0.088,0.09)
				M.part(b,INK,s*0.54,-0.73,0,0.12,0.12,0.11)
				M.box(b,BONE,s*0.35,0.66,0,0.38,0.67,0.22)
				M.box(b,PINK,s*0.35,0.51,0.11,0.32,0.29,0.067,0.85)
				M.box(b,SEA,s*0.35,0.06,0.03,0.037,0.57,0.04,0.67)
			M.part(b,"344658",0,-0.13,0,0.49,0.32,0.32)
			M.box(b,PINK,0,-0.12,0.315,0.48,0.058,0.053,1.2)
		"scanner":
			M.box(b,BONE,0,0,0,1.32,1.01,0.81)
			M.box(b,INK,0,0,0.41,1.18,0.84,0.05)
			for j in 13:
				var h = 0.045+0.44*exp(-abs(j-6)*0.82)
				M.box(b,SEA,j*0.078-0.47,sin(j*2.7)*h*0.48,0.46,0.056,h,0.034,1.6)
			for s in [-1,1]:
				M.part(b,STEEL,s*0.63,-0.25,0,0.18,0.34,0.23)
				M.box(b,BRASS,s*0.31,0.73,0,0.041,0.62,0.04).rotation.z = -s*0.5
		"orderly":
			M.part(b,"3a8887",0,-0.17,0,0.52,0.74,0.39,0,true)
			M.part(b,INK,0,0.36,0,0.412,0.417,0.38)
			M.box(b,"dae3ec",0,0.66,0,0.85,0.23,0.68)
			M.part(b,"7fc4b7",0,0.21,0.27,0.34,0.19,0.17)
			for s in [-1,1]:
				M.part(b,PINK,s*0.131,0.43,0.36,0.087,0.046,0.043,1.4)
				M.part(b,BONE,s*0.47,-0.13,0.21,0.11,0.48,0.13).rotation.x = -0.75
				M.box(b,STEEL,s*0.48,-0.26,0.57,0.09,0.11,0.46)
	return root

static func act(e,dt,feet,arena):
	e.timer -= dt
	var ready = e.timer<=0
	var p = e.node.position
	var dir = p.direction_to(feet)
	var side = dir.cross(Vector3.UP)
	var d = p.distance_to(feet)
	var v = Vector3.ZERO
	var shots = 0
	var strike = false
	var period = 2.45
	var open = true
	var body = e.node.get_child(0)
	match e.k:
		"axon":
			body.rotation.z += dt*0.92
			v = side*2.62+dir*clampf(d-8,-1.2,1.9)
			if ready:
				e.charge = e.get("charge",0)+1
				shots = 1
				period = 0.24 if e.charge%3 else 2.2
		"coil":
			if e.timer<0.92 and not e.warned:
				e.warned = true
				e.heading = dir
			body.scale.y = 0.57 if e.timer<0.92 and e.timer>0.42 else 1.0
			v = e.heading*11 if e.timer<0.42 else side*1.6+dir*1.3
			period = 2.12
		"glia":
			open = e.timer<=1.55
			body.rotation.z += dt*(0.62 if open else 3.8)
			body.scale = Vector3.ONE*(1 if open else 0.74)
			v = dir*(0.48 if open else 3.6)
			shots = 10
			period = 3.1
		"drip":
			v = dir*clampf(d-5,-2,2)+side*2.5*sin(3*e.timer)
			body.rotation.z = 0.13*sin(3*e.timer)
			shots = 2
			period = 1.45
		"scanner":
			body.position.y = 1+0.14*sin(e.timer*3)
			if e.timer<1.12 and not e.warned:
				e.warned = true
				e.scan = feet.z
				var line = M.box(arena,"ff7276",0,0.072,e.scan,arena.get_parent().bounds.x*2,0.04,0.84,0.84)
				var blink = line.create_tween()
				blink.tween_property(line,"scale:y",0.26,maxf(0.01,e.timer))
				blink.tween_callback(line.queue_free)
			strike = ready and absf(feet.z-e.scan)<0.42
			v = side*(0 if e.warned else 2.7)
			period = 3.6
		"orderly":
			var flank = signf(sin(e.timer*2.6))
			v = dir*(5.2 if d<5 else 2.2)+side*flank*2.8
			body.rotation.z = 0.08*sin(e.timer*12)
			shots = 3 if d<6 else 0
			period = 1.84
	if ready:
		e.timer = period
		e.warned = false
	return {velocity=v,shoot=shots if ready else 0,contact=true,damage=strike,vulnerable=open}
