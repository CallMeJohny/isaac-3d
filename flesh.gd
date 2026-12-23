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

# Consecutive cross sections share vertices for continuous silhouettes at joints.
static func _sweep(parent:Node3D, path:Array, radii:Array, mat:Material, sides:int = 16) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var right := Vector3.RIGHT
	var total := path.size()
	for i in total:
		var point:Vector3 = path[i]
		var ahead:Vector3 = path[mini(total-1,i+1)]-path[maxi(0,i-1)]
		var up := right.cross(ahead).normalized()
		right = ahead.cross(up).normalized()
		var width:Vector2 = radii[i] if radii[i] is Vector2 else Vector2.ONE*radii[i]
		for k in sides:
			var a := TAU*k/sides
			var offset := right*cos(a)*width.x + up*sin(a)*width.y
			st.set_normal((right*cos(a)/width.x + up*sin(a)/width.y).normalized())
			st.add_vertex(point+offset)
			if i>0:
				var u := (i-1)*sides+k
				var v := (i-1)*sides+(k+1)%sides
				for idx in [u,v,v+sides,u,v+sides,u+sides]:
					st.add_index(idx)
	var mesh := MeshInstance3D.new()
	parent.add_child(mesh)
	mesh.mesh = st.commit()
	mesh.material_override = mat
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func _material(hex:String,roughness:float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(hex)
	m.roughness = roughness
	m.emission_enabled = true
	m.emission = m.albedo_color
	m.emission_energy_multiplier = 0.13
	return m

static var dermis:StandardMaterial3D
static func _skin() -> StandardMaterial3D:
	if dermis:
		return dermis
	dermis = _material("e8aba1",0.58)
	var n := FastNoiseLite.new()
	n.frequency = 0.042
	n.fractal_octaves = 5
	n.fractal_gain = 0.65
	var texture := NoiseTexture2D.new()
	texture.width = 256
	texture.height = 256
	texture.noise = n
	texture.seamless = true
	texture.color_ramp = Gradient.new()
	texture.color_ramp.offsets = PackedFloat32Array([0.0,0.28,0.54,0.81,1.0])
	texture.color_ramp.colors = PackedColorArray([Color("511e49"),Color("925458"),Color("c68a78"),Color("d9b795"),Color("9d5954")])
	dermis.albedo_texture = texture
	dermis.uv1_triplanar = true
	dermis.uv1_scale = Vector3.ONE*5.7
	return dermis

static func artery_hand(cam):
	var root := M.pivot(cam,0.245,-0.246,-0.54)
	root.rotation = Vector3(-0.09,0.19,-0.12)
	var skin := _skin()
	var nail := _material("361421",0.24)
	var bruise := _material("66313b",0.61)
	var vein := _material("5e3045",0.42)
	var artery := _material("b60925",0.24)
	var tendon := _material("c28878",0.51)
	var wet := _material("fd4350",0.18)
	_sweep(root,[
		Vector3(0.113,-0.154,0.59),Vector3(0.067,-0.086,0.34),Vector3(0.028,-0.049,0.19),
		Vector3(0.006,-0.026,0.08),Vector3(0,-0.018,0.028),Vector3(0,-0.017,-0.012),
		Vector3(0,-0.018,-0.081),Vector3(0,-0.017,-0.146),Vector3(0,-0.013,-0.189),
		Vector3(0,-0.014,-0.216),Vector3(0,-0.015,-0.235)],
		[Vector2(0.148,0.129),Vector2(0.129,0.112),Vector2(0.103,0.094),Vector2(0.087,0.078),
		Vector2(0.088,0.074),Vector2(0.098,0.072),Vector2(0.117,0.071),Vector2(0.13,0.061),
		Vector2(0.127,0.054),Vector2(0.115,0.034),Vector2(0.09,0.004)],skin,28)
	for i in 4:
		var x := (i-1.5)*0.061
		var splay := (i-1.5)*0.031
		var reach:float = [0.087,0.109,0.101,0.072][i]
		var r:float = [0.031,0.033,0.031,0.026][i]
		var base := Vector3(x,-0.009,-0.191+absf(x)*0.12)
		var knuckle := base+Vector3(splay,0.018,-reach)
		var joint := knuckle+Vector3(splay*0.41,reach*0.63,-0.052)
		var tip := joint+Vector3(-splay*0.28,reach*0.61,0.013)
		_sweep(root,[base+Vector3(0,0,0.036),base,base.lerp(knuckle,0.51),knuckle,knuckle.lerp(joint,0.46),joint,joint.lerp(tip,0.6),tip,tip+Vector3.UP*0.014,tip+Vector3.UP*0.02],
			[r*0.91,r*1.14,r*0.96,r*1.02,r*0.83,r*0.9,r*0.75,r*0.71,r*0.53,0.001],skin)
		for j in 3:
			var fold := joint+Vector3(0,(j-1)*0.005,r*0.85)
			_sweep(root,[fold+Vector3(-0.017,0,-0.006),fold,fold+Vector3(0.017,0,-0.006)],[0.0004,0.0013,0.0004],bruise,6)
		_sweep(root,[tip+Vector3(0,-0.025,-0.016),tip+Vector3(0,0.005,-0.017),tip+Vector3(0,0.034,-0.004),tip+Vector3(0,0.052,0.021)],
			[Vector2(0.015,0.005),Vector2(0.019,0.009),Vector2(0.011,0.006),Vector2.ONE*0.0005],nail)
		_sweep(root,[Vector3(x*0.43,0.039,-0.074),Vector3(x*0.78,0.042-absf(x)*0.079,-0.149),base+Vector3.UP*0.029],[0.007,0.008,0.004],tendon)
	# Opposing thumb with its own thenar pad and hooked keratin tip.
	_sweep(root,[Vector3(0.024,-0.021,0.002),Vector3(0.068,-0.01,-0.064),Vector3(0.116,0.007,-0.104),Vector3(0.157,0.031,-0.131),Vector3(0.178,0.063,-0.156),Vector3(0.183,0.098,-0.174),Vector3(0.173,0.127,-0.179),Vector3(0.167,0.138,-0.177)],
		[0.047,0.062,0.051,0.039,0.038,0.032,0.025,0.002],skin,20)
	_sweep(root,[Vector3(0.198,0.082,-0.182),Vector3(0.2,0.114,-0.185),Vector3(0.177,0.152,-0.188),Vector3(0.15,0.172,-0.178)],
		[0.009,Vector2(0.014,0.023),0.012,0.0005],nail)
	for side in [-1,1]:
		var branch := []
		var span := []
		for i in 14:
			var a := i/13.0
			var x:float = 0.04*a+side*(0.047+0.009*sin(i*1.1))
			var p := Vector3(x,0.042-0.017*a,0.299*a-0.025)
			branch.append(p)
			span.append(0.006+0.002*sin(i*0.7))
			if i%4==1:
				_sweep(root,[p,p+Vector3(0.02*side,-0.009,0.022),p+Vector3(0.04*side,-0.031,0.07)],[0.004,0.003,0.001],vein,8)
		_sweep(root,branch,span,vein,9)
		for i in 5:
			var z := 0.041-i*0.035
			_sweep(root,[Vector3(0,0.047,z),Vector3(side*0.051,0.058,z-0.013),Vector3(side*0.076,0.024,z-0.021)],[0.019,0.011,0.004],artery,10)
	M.part(root,"3c0014",0,0.053,-0.042,0.063,0.015,0.138)
	var vessel := M.pivot(root,0,0.107,-0.087)
	var path := []
	var widths := []
	var stripe := []
	for i in 23:
		var u := i/22.0
		var p := Vector3(0.011*sin(u*TAU),-0.08+0.094*sin(u*PI/2),0.236-0.332*u)
		var width := 0.03+0.003*cos(u*TAU*5)
		path.append(p)
		widths.append(width)
		stripe.append(p+Vector3(0.008*sin(i*0.7),width-0.002,0))
	_sweep(vessel,path,widths,artery,24)
	widths.fill(0.004)
	_sweep(vessel,stripe,widths,wet,8)
	M.part(vessel,"ff1729",0,0.014,-0.096,0.034,0.035,0.048,0.8)
	return [root,vessel]

static func mutate(vessel,item):
	if item not in ["Split","Brimstone"]:
		var hue = preload("relics.gd").HUES[item]
		for i in 3:
			M.part(vessel,hue,0.025,0.019-i*0.014,-0.05+i*0.086,0.011,0.016,0.025,0.65)
		return
	for side in [-1,1]:
		var prev = Vector3(0,-0.04,0.156)
		for i in 11:
			var p = Vector3(side*0.03*minf(1,i*0.25),0.012-0.045*pow(1-i/10.0,2),0.154-i*0.025)
			if item=="Split":
				link(vessel,prev,p,0.022,"af0922")
			else:
				M.part(vessel,"ff760b",p.x,p.y+0.019,p.z,0.009,0.012,0.018,2.1)
			prev = p

static func assist(parent):
	var hand = M.pivot(parent,0,0,0)
	var skin = _skin()
	_sweep(hand,[Vector3(-0.74,-0.23,0.48),Vector3(-0.34,-0.11,0.19),Vector3(-0.19,-0.064,0.09),Vector3(-0.094,-0.051,0.074),Vector3(-0.046,-0.034,0.067)],[0.146,0.095,0.092,0.115,0.059],skin,24)
	for i in 4:
		var z = 0.006+i*0.053
		_sweep(hand,[Vector3(-0.14,-0.033,z),Vector3(-0.102,0.029,z),Vector3(-0.046,0.062,z),Vector3(0.021,0.066,z),Vector3(0.059,0.04,z),Vector3(0.069,0.027,z)],[0.031,0.029,0.026,0.024,0.022,0.002],skin)
		M.part(hand,"602c35",0.047,0.067,z,0.021,0.005,0.014).rotation.z = -0.5
	_sweep(hand,[Vector3(-0.17,-0.05,0.03),Vector3(-0.097,-0.091,-0.016),Vector3(0.014,-0.103,-0.021),Vector3(0.052,-0.076,-0.027)],[0.047,0.041,0.032,0.012],skin)
	hand.visible = false
	return hand
