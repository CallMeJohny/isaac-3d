extends RefCounted

# A single cached mesh per silhouette keeps even radial volleys inexpensive.
# Both weapons point down local -Z. Only the artwork spins, never the hitbox.
const CYAN := Color("15eaff")
const BLUE := Color("2865ff")
const ICE := Color("caffff")
const RED := Color("ff153f")
const PINK := Color("ff5285")
const EDGE := Color("85052e")
const HOT := Color("ffe1b2")
static var cache := {}

static func projectile(parent: Node3D, start: Vector3, items: Array) -> Node3D:
	var shape := "pulse"
	if "Siege Core" in items:
		shape = "siege"
	elif "Brimstone" in items or "Ricochet" in items:
		shape = "halo"
	elif "Bile" in items or "Clot" in items:
		shape = "bubble"
	elif "Frost" in items or "Hoarfrost" in items:
		shape = "crystal"
	elif "Thorn" in items or "Needle" in items:
		shape = "dart"
	return _spawn(parent,start,shape,0.42)

static func hostile(parent: Node3D, pos: Vector3, kind: String, velocity: Vector3) -> Node3D:
	var shape := "ember"
	match kind:
		"priest","hexer","bellman","choir","toll","nautilus","synapse","glia":
			shape = "seal"
		"sentry","shard","prism","suture","warden","lancer","harrow","axon","drip":
			shape = "spear"
		"widow","mimic","spool","artery","marrow","heart","crusher":
			shape = "barb"
		"moth","oracle","puppet","regent","corona","reflection":
			shape = "wheel"
	var root := _spawn(parent,pos,shape,0.91)
	if not velocity.is_zero_approx():
		var dir := velocity.normalized()
		root.basis = Basis.looking_at(dir,Vector3.RIGHT if absf(dir.y)>0.99 else Vector3.UP)
	return root

static func _spawn(parent: Node3D, pos: Vector3, shape: String, period: float) -> Node3D:
	if not cache.has(shape):
		cache[shape] = _mesh(shape)
	var root := Node3D.new()
	parent.add_child(root)
	root.position = pos
	var art := MeshInstance3D.new()
	art.mesh = cache[shape]
	art.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(art)
	art.create_tween().set_loops().tween_property(art,"rotation:z",TAU,period).from(0.0)
	return root

static func _mesh(shape: String) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	match shape:
		"siege":
			for i in 10:
				var a = PI*i/10
				var b = PI*(i+1)/10
				_band(st,0.36*sin(a),-0.36*cos(a),0.36*sin(b),-0.36*cos(b),ICE if i<3 else BLUE,CYAN if i<6 else BLUE)
			for i in 3:
				_ring(st,0.415-i*0.032,0.105*i,ICE if i==0 else CYAN)
			_blades(st,8,0.36,0.18,0.68,0.32,CYAN,BLUE)
		"pulse","halo","bubble","crystal","dart":
			_band(st,0.0,-0.16,0.069,0.0,CYAN,BLUE)
			_band(st,0.069,0.0,0.0,0.32,CYAN,BLUE)
			_band(st,0.042,0.03,0.0,0.34,ICE,CYAN)
			match shape:
				"halo":
					_ring(st,0.10,0.02,CYAN)
					_ring(st,0.073,0.16,BLUE)
				"crystal":
					_blades(st,6,0.145,0.01,0.06,0.12,CYAN,ICE)
				"dart":
					_blades(st,3,0.135,0.0,0.19,0.42,BLUE,CYAN)
				"bubble":
					_ring(st,0.073,0.0,BLUE)
					_blades(st,4,0.114,0.04,0.088,0.67,CYAN,BLUE)
				_:
					_ring(st,0.064,0.06,CYAN)
		_:
			# The hot center stays visible head-on. A wine-dark rim reads against fire.
			_band(st,0.0,-0.16,0.052,-0.12,HOT,PINK)
			_band(st,0.052,-0.12,0.118,0.0,RED,EDGE)
			_band(st,0.118,0.0,0.0,0.36,RED,EDGE)
			match shape:
				"seal":
					_ring(st,0.184,0.0,PINK)
					_ring(st,0.15,0.12,RED)
				"spear":
					_blades(st,3,0.205,-0.08,0.19,0.38,RED,PINK)
					_band(st,0.0,-0.33,0.049,-0.14,HOT,PINK)
				"barb":
					_blades(st,7,0.224,-0.05,0.0,0.30,PINK,RED)
				"wheel":
					_blades(st,4,0.228,0.0,0.0,0.68,RED,PINK,0.76)
					_ring(st,0.13,0.035,RED)
				_:
					_band(st,0.055,-0.12,0.162,0.0,PINK,RED)
					_band(st,0.162,0.0,0.0,0.32,RED,EDGE)
					_blades(st,3,0.178,0.0,0.28,0.28,RED,PINK)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	st.set_material(mat)
	return st.commit()

static func _point(a: float,r: float,z: float) -> Vector3:
	return Vector3(cos(a)*r,sin(a)*r,z)

static func _tri(st: SurfaceTool,a: Vector3,b: Vector3,c: Vector3,base: Color,tip: Color):
	st.set_color(base)
	st.add_vertex(a)
	st.add_vertex(b)
	st.set_color(tip)
	st.add_vertex(c)

static func _band(st: SurfaceTool,r: float,z: float,r2: float,z2: float,tint: Color,end: Color):
	for i in 16:
		var a := TAU*i/16
		var b := TAU*(i+1)/16
		if r>0:
			_tri(st,_point(a,r,z),_point(b,r,z),_point(a,r2,z2),tint,end)
		if r2>0:
			_tri(st,_point(a,r2,z2),_point(b,r2,z2),_point(b,r,z),end,tint)

static func _ring(st: SurfaceTool,r: float,z: float,tint: Color):
	_band(st,r*0.77,z,r,z-0.018,tint,tint.lightened(0.22))
	_band(st,r,z-0.018,r*0.77,z+0.021,tint,tint.darkened(0.27))

static func _blades(st: SurfaceTool,n: int,r: float,z: float,tail: float,w: float,base: Color,tip: Color,sweep:=0.0):
	for i in n:
		var a := TAU*i/n
		var outer := _point(a+sweep,r,tail)
		var left := _point(a-w,r*0.42,z)
		var right := _point(a+w,r*0.42,z)
		var ridge := _point(a,r*0.65,z-0.047)
		_tri(st,left,ridge,outer,base,tip)
		_tri(st,ridge,right,outer,base.darkened(0.25),tip)
		_tri(st,left,right,outer,base,tip)
