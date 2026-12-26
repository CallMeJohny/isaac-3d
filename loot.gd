extends RefCounted

const M = preload("models.gd")
const GOLD := "ffbf47"
const IRON := "624334"

static func build(parent:Node3D,kind:String) -> Node3D:
	var root := M.pivot(parent,0,0,0)
	root.set_meta("kind",kind)
	if kind=="Bomb":
		var shell = M.pivot(root,0,0.42,0)
		M.part(shell,"323348",0,0,0,0.33,0.33,0.33)
		M.box(shell,"bd9164",0,0.28,0,0.25,0.17,0.25)
		M.box(shell,"fff2aa",0.05,0.49,0,0.055,0.26,0.055).rotation.z = -0.5
		M.part(shell,"ffa345",0.12,0.61,0,0.077,0.077,0.077,1.5)
	elif kind == "Key":
		_key(root)
	elif kind in ["Coin","Heart"]:
		var drop := Pickup.new()
		root.add_child(drop)
		drop.position.y = 1.18
		drop.heart = kind=="Heart"
		if drop.heart:
			_heart(drop)
		else:
			coin(drop)
			_glint(drop,Vector3(0.13,0.18,0.057),"fff3ae",0.48)
			_glint(drop,Vector3(-0.2,0.095,-0.057),"ffdf8c",0.86)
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

class Pickup extends Node3D:
	var heart := false
	var age := 0.0
	func _process(delta:float) -> void:
		age += delta
		if age<0.39:
			position.y = 1.18-5.8*age*age
		elif age<0.97:
			var u := (age-0.39)/0.58
			position.y = 0.298+0.28*u+1.26*u*(1-u)
			var stretch := 0.28*exp(-14*u)
			scale = Vector3(1+stretch,1-stretch,1+stretch)
		else:
			position.y = 0.578+0.067*sin(3.1*(age-0.97))
		if heart:
			var cam := get_viewport().get_camera_3d()
			if cam:
				var offset := cam.global_position-global_position
				rotation.y = atan2(offset.x,offset.z)+0.28*sin(age*2.7)
		else:
			rotation.y = age*1.85

# The same stamped coin appears in the world and under the shop description.
static func coin(parent:Node3D) -> void:
	var disk := CylinderMesh.new()
	disk.top_radius = 1
	disk.bottom_radius = 1
	disk.radial_segments = 24
	for layer in [[0.26,0.044,"ffbe30",0.60],[0.216,0.048,"a9510d",0.22],[0.184,0.052,"ffb322",0.54]]:
		var face := M.part(parent,layer[2],0,0,0,layer[0],layer[1],layer[0],layer[3])
		face.mesh = disk
		face.rotation.x = PI/2
	for side in [-1,1]:
		M.box(parent,"8f4506",0,0,side*0.055,0.061,0.229,0.009)
		M.box(parent,"ffec9a",0.018,0,side*0.062,0.039,0.194,0.009,0.86)
		M.part(parent,"ffef99",-0.143,0.187,side*0.045,0.078,0.019,0.006,0.94).rotation.z = 0.63

static func _heart(drop:Node3D) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Sweep a valentine outline around two rounded faces.
	const N := 48
	for i in 17:
		var latitude := PI*(i/16.0-0.5)
		for j in N:
			var a := TAU*j/N
			var x := 16.0*pow(sin(a),3)
			var y := 13*cos(a)-5*cos(2*a)-2*cos(3*a)-cos(4*a)+2.5
			st.set_color(Color("a20226").lerp(Color("ff3650"),smoothstep(-12,10,y)))
			st.add_vertex(Vector3(x*0.021*cos(latitude),y*0.021*cos(latitude),0.17*sin(latitude)))
			if i:
				var u := (i-1)*N+j
				var w := (i-1)*N+(j+1)%N
				for idx in [u,w,w+N,u,w+N,u+N]:
					st.add_index(idx)
	st.generate_normals()
	var ruby := MeshInstance3D.new()
	ruby.mesh = st.commit()
	drop.add_child(ruby)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.17
	mat.emission_enabled = true
	mat.emission = Color("ef002d")
	mat.emission_energy_multiplier = 0.51
	mat.rim_enabled = true
	mat.rim = 0.9
	ruby.material_override = mat
	M.part(drop,"ffdfd3",-0.18,0.19,0.113,0.031,0.061,0.019,1.3).rotation.z = -0.61
	_glint(drop,Vector3(-0.21,0.17,0.14),"fff1e0",0.67)
