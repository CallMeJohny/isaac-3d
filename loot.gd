extends RefCounted

const M = preload("models.gd")
const GOLD := "ffbf47"
const IRON := "624334"

static func build(parent:Node3D,kind:String) -> Node3D:
	var root := M.pivot(parent,0,0,0)
	root.set_meta("kind",kind)
	if kind == "Key":
		_key(root)
	elif kind == "Blood":
		_pool(root)
	return root

static func _glint(root:Node3D, pos:Vector3, tint:String, delay:float) -> void:
	var p := M.pivot(root,pos.x,pos.y,pos.z)
	M.box(p,tint,0,0,0,0.115,0.009,0.009,2)
	M.box(p,tint,0,0,0,0.009,0.113,0.009,2)
	M.box(p,tint,0,0,0,0.009,0.009,0.115,2)
	p.scale = Vector3.ONE*0.001
	var t := p.create_tween().set_loops()
	t.tween_interval(delay)
	t.tween_property(p,"scale",Vector3.ONE,0.15)
	t.tween_property(p,"scale",Vector3.ONE*0.001,0.36)
	t.tween_interval(1.7)

static func _key(root:Node3D) -> void:
	var p := M.pivot(root,0,0.064,0)
	p.rotation.y = -0.61
	var bow := MeshInstance3D.new()
	p.add_child(bow)
	var ring := TorusMesh.new()
	ring.inner_radius = 0.151
	ring.outer_radius = 0.255
	ring.rings = 36
	ring.ring_segments = 12
	bow.mesh = ring
	bow.position.x = -0.39
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color(GOLD)
	brass.metallic = 0.47
	brass.roughness = 0.24
	brass.emission_enabled = true
	brass.emission = Color("c47414")
	brass.emission_energy_multiplier = 0.72
	bow.material_override = brass
	for i in 8:
		var a := i*TAU/8
		M.box(p,IRON,-0.39+cos(a)*0.203,0,sin(a)*0.203,0.112,0.108,0.024,0.14).rotation.y = -a
	M.box(p,GOLD,0.205,0,0,0.85,0.087,0.103,0.7)
	M.box(p,"ffe7a0",0.205,0.044,-0.023,0.85,0.009,0.02,0.94)
	for x in [-0.135,-0.063,0.293,0.59]:
		M.box(p,IRON,x,0,0,0.059,0.118,0.146)
		M.box(p,GOLD,x,0,0,0.035,0.121,0.151,0.65)
	M.box(p,GOLD,0.45,0,0.087,0.276,0.077,0.11,0.64)
	for x in [0.35,0.535]:
		M.box(p,GOLD,x,0,0.192,0.094,0.077,0.154,0.7)
		M.box(p,IRON,x,0.04,0.184,0.047,0.01,0.076,0.15)
	_glint(p,Vector3(-0.49,0.066,0.176),"fff7bb",0.3)
	_glint(p,Vector3(0.47,0.056,0),"fff8cd",1.3)

static func _pool(root:Node3D) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9411
	_drop(surface,Vector3.ZERO,0.62,0.49,0.05,88)
	for i in 27:
		var a := rng.randf()*TAU
		var r := rng.randf_range(0.027,0.099)
		var center := Vector3(cos(a),0,0.82*sin(a))*rng.randf_range(0.58,1.02)
		_drop(surface,center,r,r*0.8,r*0.18,13)
	var mesh := MeshInstance3D.new()
	root.add_child(mesh)
	mesh.mesh = surface.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.119
	mat.metallic_specular = 0.82
	mat.emission_enabled = true
	mat.emission = Color("7a0214")
	mat.emission_energy_multiplier = 0.63
	mesh.material_override = mat
	_glint(root,Vector3(-0.29,0.071,0.065),"ff9382",0.14)
	_glint(root,Vector3(0.26,0.072,-0.19),"ff9d87",1.18)

static func _drop(st:SurfaceTool, center:Vector3, rx:float, rz:float, h:float, steps:int) -> void:
	var points := []
	for i in steps:
		var a := TAU*i/steps
		var radial := 1.0+0.12*sin(5*a)+0.085*cos(7*a)+0.065*sin(11*a)+0.036*cos(19*a)
		points.append(Vector3(rx*cos(a),0,rz*sin(a))*radial)
	var widths := [0.0,0.69,0.935,1.0]
	var elevations := [1.0,0.91,0.62,0.0]
	var colors := [Color("720317"),Color("ad0116"),Color("dc091c"),Color("580310")]
	for i in steps:
		for j in 3:
			for idx in ([0,1,2] if j==0 else [0,1,2,0,2,3]):
				var k := j+int(idx==1 or idx==2)
				var radial:Vector3 = points[(i+int(idx==2 or idx==3))%steps]
				st.set_color(colors[k])
				st.set_normal((Vector3.UP+radial.normalized()*[0.0,0.06,0.23,1.1][k]).normalized())
				st.add_vertex(center+radial*widths[k]+Vector3.UP*(0.019+h*elevations[k]))