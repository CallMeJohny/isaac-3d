extends RefCounted
const M = preload("models.gd")

static func link(parent,a:Vector3,b:Vector3,r:float,c:String):
	var p = a.lerp(b,0.5)
	var n = M.part(parent,c,p.x,p.y,p.z,r,r,a.distance_to(b)*0.68+r*0.52)
	n.quaternion = Quaternion(Vector3.BACK,a.direction_to(b))
	return n

static func palm(cam):
	var root = M.pivot(cam,0.31,-0.24,-0.57)
	root.rotation.z = -0.31
	root.rotation.y = -0.36
	var skin = "8e5148"
	link(root,Vector3(0,-0.08,0),Vector3(0.12,-0.52,0.09),0.097,skin)
	M.part(root,skin,0,0,0,0.132,0.151,0.055)
	for i in 5:
		var p = Vector3((i-1.5)*0.058,0.089-abs(i-1.5)*0.012,0)
		var d = Vector3((i-1.5)*0.017,[0.066,0.077,0.072,0.055,0.04][i],0)
		if i==4:
			p = Vector3(-0.09,-0.062,0.008)
			d = Vector3(-0.048,0.04,0.014)
		for j in 3:
			d.z = -0.01+j*0.019
			link(root,p,p+d,0.031-j*0.003,skin if j<2 else "783332")
			p += d
			M.part(root,"783634",p.x,p.y,p.z,0.028-j*0.002,0.026,0.028-j*0.002)
			d *= 0.81
		M.part(root,"2d111c",p.x,p.y+0.026,p.z,0.017,0.045,0.014,0,true).rotation.z = -0.2*(i-1.5) if i<4 else 0.66
	var socket = M.pivot(root,-0.062,0,0.008)
	socket.rotation.y = -0.75
	for i in 18:
		var a = TAU*i/18.0
		var p = Vector3(0.08*cos(a),0.053*sin(a),0.051)
		var q = Vector3(0.117*cos(a+0.2),0.132*sin(a+0.2),0.025)
		link(socket,p,q,0.005,"6e0015")
		M.part(socket,"710317",p.x,p.y,p.z,0.023,0.022,0.019)
	M.part(socket,"f0afa0",0,0,0.053,0.082,0.054,0.045,0.12)
	var iris = M.pivot(socket,0,0,0.096)
	M.part(iris,"950017",0,0,0,0.041,0.045,0.012,0.47)
	M.part(iris,"fa3413",0,0,0.006,0.032,0.036,0.011,0.38)
	M.part(iris,"170514",0,0,0.016,0.011,0.03,0.005)
	M.part(iris,"fff2da",-0.012,0.018,0.02,0.006,0.006,0.004,1.3)
	for i in 3:
		M.part(socket,"a30519",0.042*i-0.045,-0.079,0.047,0.005,0.028+i*0.01,0.005,0.15)
	return [root,iris]

static func viscera(n,kind):
	var b = n.get_child(0)
	var flying = kind in ["moth","wasp"]
	if flying:
		for node in b.get_children():
			if node is Node3D and node.rotation.x < -0.65 and node.get_child_count()>0:
				node.rotation.x = 0.1
		return
	if kind!="warden":
		return
	var base = Vector3(0,0.35,0.436)
	M.part(b,"390310",0,base.y,base.z,0.24,0.19,0.09)
	for side in [-1,1]:
		for i in 3:
			var p = base+Vector3(side*0.23,0.24-i*0.09,0)
			link(b,p,p+Vector3(-side*0.13,-0.07,0.1),0.024,"d8b493")
		M.part(b,"dcbd9b",side*0.26,0.83,0,0.073,0.33,0.084,0,true).rotation.z = -side*0.5
	var prev = base
	for i in 24:
		var a = i*0.49
		var p = base+Vector3(0.146*sin(a),0.047*cos(a*2)-i*0.003,0.08+sin(a*0.54)*0.036)
		link(b,prev,p,0.037,"952239" if i%5 else "85192f")
		prev = p

static func debris(arena,part_node,origin:Vector3):
	var dest = Vector3(origin.x+randf_range(-1.6,1.6),0.06,origin.z+randf_range(-1.6,1.6))
	part_node.reparent(arena)
	var t = part_node.create_tween()
	t.tween_property(part_node,"position",origin.lerp(dest,0.4)+Vector3.UP*0.85,0.19)
	t.parallel().tween_property(part_node,"rotation",Vector3(PI*0.48,randf()*TAU,0),0.4)
	t.tween_property(part_node,"position",dest,0.29).set_trans(Tween.TRANS_QUAD)

static func wound(arena,e,dead):
	var body = e.node.get_child(0)
	if e.k in ["moth","wasp"]:
		var eye = body.get_child(body.get_child_count()-1)
		if not e.has("crack"):
			e.crack = true
			for i in 5:
				var a = i*1.25
				link(eye,Vector3(0,0,0.416),Vector3(cos(a)*0.15,sin(a)*0.15,0.364),0.013,"6e0416")
		if dead:
			for wing in body.wings:
				debris(arena,wing,wing.global_position)
			body.wings.clear()
	elif e.k=="slug":
		var mouth = body.get_child(4)
		for j in (7 if dead else 2):
			if mouth.get_child_count()<=5:
				break
			var tooth = mouth.get_child(2)
			debris(arena,tooth,tooth.global_position)
	elif not e.has("chipped"):
		e.chipped = true
		for part_node in body.get_children():
			if part_node.position.y>1.0 and part_node.scale.y>0.29:
				debris(arena,part_node,part_node.global_position)
				break

static func artery_hand(cam):
	var root = M.pivot(cam,0.245,-0.246,-0.54)
	root.rotation = Vector3(-0.09,0.19,-0.12)
	var skin = "86504b"
	link(root,Vector3(0,-0.016,-0.045),Vector3(0.09,-0.13,0.55),0.105,skin)
	M.part(root,skin,0,-0.01,-0.119,0.134,0.065,0.148)
	for i in 4:
		var p = Vector3((i-1.5)*0.058,0,-0.201)
		var d = Vector3((i-1.5)*0.019,0.025,-0.091+abs(i-1.3)*0.012)
		for j in 3:
			var q = p+d
			link(root,p,q,0.032-j*0.003,skin if j<2 else "6b353e")
			M.part(root,"72383a",q.x,q.y,q.z,0.028-j*0.002,0.029,0.029)
			p = q
			d = Vector3(d.x*0.4,0.048,-0.033+j*0.044)
		M.part(root,"321420",p.x,p.y+0.026,p.z+0.016,0.019,0.046,0.015,0,true).rotation.x = 0.7
	link(root,Vector3(0.075,0,-0.07),Vector3(0.175,0.034,-0.158),0.049,skin)
	link(root,Vector3(0.175,0.034,-0.158),Vector3(0.19,0.11,-0.186),0.035,skin)
	M.part(root,"301423",0.185,0.137,-0.19,0.021,0.049,0.015,0,true).rotation.z = 0.34
	for side in [-1,1]:
		var last = Vector3(0,0.065,0.028)
		for i in 8:
			var p = Vector3(0.016*i+side*(0.03+0.014*sin(i)),0.072-i*0.009,0.052*i)
			link(root,last,p,0.009,"55152b")
			last = p
		for i in 5:
			var p = Vector3(0.045*side,0.067,0.05-i*0.028)
			link(root,p,p+Vector3(0.045*side,0,0.022),0.011,"4a1020")
	M.part(root,"380818",0,0.064,-0.022,0.069,0.012,0.116)
	for i in 16:
		var a = TAU*i/16
		M.part(root,"922031",0.062*cos(a),0.067,-0.025+0.102*sin(a),0.019,0.019,0.026)
	var vessel = M.pivot(root,0,0.107,-0.087)
	var prev = Vector3(0,-0.067,0.21)
	for i in 14:
		var p = Vector3(0.009*sin(i*0.66),-0.06+0.074*sin(i*0.13),0.193-i*0.022)
		var tube = MeshInstance3D.new()
		var segment = CylinderMesh.new()
		segment.top_radius = 0.029
		segment.bottom_radius = 0.029
		segment.height = p.distance_to(prev)+0.006
		tube.mesh = segment
		vessel.add_child(tube)
		tube.position = p.lerp(prev,0.5)
		tube.quaternion = Quaternion(Vector3.UP,prev.direction_to(p))
		tube.material_override = M.part(vessel,"aa0c24",p.x,p.y,p.z,0.029,0.029,0.029).material_override
		link(vessel,prev+Vector3(0,0.029,0),p+Vector3(0,0.029,0),0.008,"ec2534")
		prev = p
	M.part(vessel,"ff1729",0,0.014,-0.096,0.034,0.035,0.048,0.8)
	return [root,vessel]

static func mutate(vessel,item):
	if item not in ["Rozštěp","Pekelná síra"]:
		var hue = preload("relics.gd").HUES[item]
		for i in 3:
			M.part(vessel,hue,0.025,0.019-i*0.014,-0.05+i*0.086,0.011,0.016,0.025,0.65)
		return
	for side in [-1,1]:
		var prev = Vector3(0,-0.04,0.156)
		for i in 11:
			var p = Vector3(side*0.03*minf(1,i*0.25),0.012-0.045*pow(1-i/10.0,2),0.154-i*0.025)
			if item=="Rozštěp":
				link(vessel,prev,p,0.022,"af0922")
			else:
				M.part(vessel,"ff760b",p.x,p.y+0.019,p.z,0.009,0.012,0.018,2.1)
			prev = p
