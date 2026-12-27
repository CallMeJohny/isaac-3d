extends RefCounted
const M = preload("models.gd")

static func link(parent,a:Vector3,b:Vector3,r:float,c:String):
	var p = a.lerp(b,0.5)
	var n = M.part(parent,c,p.x,p.y,p.z,r,r,a.distance_to(b)*0.68+r*0.52)
	n.quaternion = Quaternion(Vector3.BACK,a.direction_to(b))
	return n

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

	t.tween_property(part_node,"scale",Vector3.ZERO,0.6)
	t.tween_callback(part_node.queue_free)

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
