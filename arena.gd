extends Node3D

# Batch the static scenery into one mesh per material.
var surface: ShaderMaterial
var has_glass := false
var radiance: SurfaceTool
var stone := SurfaceTool.new()
var glow := SurfaceTool.new()
var rng := RandomNumberGenerator.new()
var gate_group: Node3D
var lamps := []
const BONE := Color("ceb999")
var motes := MultiMesh.new()
var phase := 0.0

func _tri(s: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, color: Color):
	var n := (c-a).cross(b-a).normalized()
	s.set_normal(n)
	s.set_color(color)
	s.add_vertex(a)
	s.add_vertex(b)
	s.add_vertex(c)

func _bridge(s: SurfaceTool, a: Array, b: Array, color: Color):
	for i in a.size():
		_tri(s, a[i-1], b[i], b[i-1], color)
		_tri(s, a[i-1], a[i], b[i], color)

# Position is at the base. Chamfered corners and a sloping lip catch the light.
func _block(p: Vector3, w: float, h: float, d: float, color: Color, cut := 0.08, angle := 0.0):
	var lower := []
	var rim := []
	var top := []
	var bevel := minf(0.055, minf(h * .35, minf(w,d)*.13))
	var x := w*.5
	var z := d*.5
	var k := minf(cut,minf(x,z)*.82)
	for v in [Vector3(x-k,0,-z), Vector3(x,0,-z+k), Vector3(x,0,z-k), Vector3(x-k,0,z), Vector3(-x+k,0,z), Vector3(-x,0,z-k), Vector3(-x,0,-z+k), Vector3(-x+k,0,-z)]:
		var offset: Vector3 = v.rotated(Vector3.UP,angle)
		lower.append(p+offset)
		rim.append(p+offset+Vector3.UP*(h-bevel))
		top.append(p+offset*Vector3(1-bevel/x,1,1-bevel/z)+Vector3.UP*h)
	_bridge(stone, lower, rim, color.darkened(.17))
	_bridge(stone, rim, top, color.lightened(.055))
	for i in top.size():
		_tri(stone, top[i-1], top[i], p+Vector3.UP*h, color)

func _rad(t: float) -> Vector3:
	return Vector3(cos(t),0,sin(t))

func _gem(p: Vector3, radius: float, height: float, color: Color, lit := true):
	var s := glow if lit else stone
	for i in 5:
		var a := p + _rad(i*TAU/5)*radius
		var b := p + _rad((i+1)*TAU/5)*radius
		_tri(s, a,b,p+Vector3.UP*height,color.darkened(.07*i))
		_tri(s, b,a,p-Vector3.UP*height*.7,color.darkened(.35))

func _ring(p: Vector3, r: float, width: float, color: Color, gaps := false):
	for i in 96:
		if gaps and i%8 == 0:
			continue
		var a := _rad(i*TAU/96)
		var b := _rad((i+1)*TAU/96)
		_tri(stone,p+a*r,p+b*r,p+b*(r-width),color)
		_tri(stone,p+a*r,p+b*(r-width),p+a*(r-width),color)

func _skull(p: Vector3, k: float):
	_block(p,.61*k,.41*k,.53*k,BONE,.17*k)
	_block(p+Vector3(0,.01,.26)*k,.39*k,.23*k,.23*k,BONE.darkened(.1),.065*k)
	for side in [-1,1]:
		_block(p+Vector3(side*.139,.201,.208)*k,.167*k,.217*k,.126*k,Color("22161b"),.04*k)
	_block(p+Vector3(0,.17,.35)*k,.074*k,.08*k,.07*k,Color("342125"))
	for i in range(-2,3):
		_block(p+Vector3(.069*i,.012,.39)*k,.06*k,.11*k,.08*k,BONE,.012*k)

func _bone(p: Vector3, angle: float):
	_block(p,.54,.072,.077,BONE,.03,angle)
	for side in [-1,1]:
		for offset in [-.04,.04]:
			_block(p+Vector3(.27*side,0,offset).rotated(Vector3.UP,angle),.105,.1,.086,BONE,.035,angle)

func _chain(p: Vector3, dir: Vector3, count: int):
	for i in count:
		var t := float(i)/(count-1)
		var center := p+dir*t+Vector3.DOWN*sin(PI*t)*.72
		var b := dir.normalized()
		var v: Vector3 = Vector3.UP if i%2==0 else Vector3.BACK
		var c := Color("957e6c") if i%2==0 else Color("534b48")
		var points := []
		for j in 8:
			var a := j*TAU/8
			points.append(b*cos(a)*.147+v*sin(a)*.096)
		for j in 8:
			var a: Vector3 = points[j-1]
			var d: Vector3 = points[j]
			_tri(stone,center+a,center+d,center+d*.52,c)
			_tri(stone,center+a,center+d*.52,center+a*.52,c)

func _lamp(p: Vector3):
	var light := OmniLight3D.new()
	light.position = p
	light.light_color = Color("ff7b32")
	light.omni_range = 5.85
	light.light_energy = 4.7
	add_child(light)
	lamps.append(light)
	_gem(p,.276,.68,Color("ff5014"))
	_gem(p+Vector3(.17,-.05,.14),.146,.45,Color("ffb329"))
	_gem(p+Vector3(-.14,-.07,.15),.14,.32,Color("fff1a4"))
	_gem(p+Vector3(.07,.77,0),.055,.097,Color("ffaa33"))

func _pillar(p: Vector3, h: float, lamp: bool):
	var c := Color("514957")
	_block(p,1.34,.27,1.34,c,.22)
	_block(p+Vector3.UP*.26,1.12,.15,1.12,Color("815039"),.14)
	_block(p+Vector3.UP*.4,.99,h,.99,c.darkened(.2),.2)
	var cap := p+Vector3.UP*(.4+h)
	_block(cap,1.1,.09,1.1,Color("ad744a"),.17)
	_block(cap+Vector3.UP*.09,1.31,.24,1.31,c,.21)
	for i in 4:
		_gem(cap+Vector3.UP*.38+_rad(i*PI*.5+PI*.25)*.66,.117,.42,Color("b1a3a2"),false)
	if lamp:
		_block(cap+Vector3.UP*.33,.78,.14,.78,Color("69351e"),.21)
		_lamp(cap+Vector3.UP*.7)
	else:
		_skull(cap+Vector3.UP*.33,1.15)
		_bone(p+Vector3(.28,0,.81),.41)

func _wall(d: Vector3, offset: float, width: float):
	var tangent := d.cross(Vector3.UP)
	var p := d*(6.55 if d.z else 10.55)+tangent*offset
	var h := .29 if d.z>0 else 1.35
	var w := width if d.z else 1.06
	var depth := width if d.x else 1.06
	var c := Color("454150").darkened(rng.randf()*.23)
	_block(p+Vector3.DOWN*.41,w,h*.5+.4,depth,c)
	_block(p+Vector3.UP*h*.5,w,h*.5,depth,c.lightened(.025))
	_block(p+Vector3.UP*h,w+.031,.17,depth+.031,Color("594e55"))
	for i in [-1,0,1]:
		var crown: Vector3 = p+Vector3.UP*(h+.2)+tangent*width*.29*i
		_block(crown,.23,.09,.23,Color("2a1d1b"))
		_gem(crown+Vector3.UP*.09,.109,.42 if d.z<=0 else .19,Color("988c84"),false)

func _pool(p: Vector3, size: float):
	var c := Color("710e19")
	for i in 25:
		var a := _rad(rng.randf()*TAU)
		var r := rng.randf_range(.04,.77) if i<9 else rng.randf_range(.03,.13)
		var v: Vector3 = p+a*size*rng.randf_range(.01,.48 if i<9 else 1.31)
		_block(v+Vector3.UP*(.002+i*.00042),r*size,.005,r*size*.77,c.darkened(rng.randf()*.26),r*.33,rng.randf()*PI)

func setup(index: int, obstacles: Array, ritual := true, clean_floor := false):
	rng.seed = 7919*(index+1)
	stone.begin(Mesh.PRIMITIVE_TRIANGLES)
	glow.begin(Mesh.PRIMITIVE_TRIANGLES)
	_block(Vector3(0,-.44,0),20,.37,12,Color("15131d"))
	for x in range(-10,10):
		for z in range(-6,6):
			var p := Vector3(x+.5,-.21,z+.5)
			var c := Color("575968").lerp(Color("625b59"),rng.randf()).darkened(rng.randf()*.17)
			if absf(p.x)>9 or absf(p.z)>5:
				c = c.darkened(.25)
			_block(p,.985,.21,.985,c,rng.randf_range(.025,.17))
			if rng.randf()<.35:
				for j in 3:
					var v: Vector3 = p+Vector3(rng.randf_range(-.4,.4),.212,rng.randf_range(-.4,.4))
					_block(v,.052,.009,.12,c.darkened(.36),.018,rng.randf()*TAU)
	if ritual:
		var center := Vector3.UP*.006
		_ring(center,3.04,.05,Color("67212a"))
		_ring(center,2.92,.1,Color("7c1c24"),true)
		_ring(center,1.03,.04,Color("962e2b"))
		for i in 5:
			var a := i*TAU/5-PI*.5
			var v: Vector3 = _rad(a)*2.78
			var w := _rad(a+TAU*.4)*2.78
			_block((v+w)*.5+Vector3.UP*(.006+i*.0004),v.distance_to(w),.003,.097,Color("791622"),.014,atan2(v.z-w.z,w.x-v.x))
	for i in (0 if clean_floor else 13):
		var p := Vector3(rng.randf_range(-8.9,8.9),0,rng.randf_range(-5,5))
		_pool(p,rng.randf_range(.5,1.61))
		if i%2==0:
			_bone(p,.76*i)
			_bone(p+Vector3.LEFT*.29,-i*.45)
			_skull(p+Vector3.RIGHT*.4,.68)
	for d in [Vector3.LEFT,Vector3.RIGHT,Vector3.FORWARD,Vector3.BACK]:
		for side in [-1,1]:
			for i in (4 if d.z else 2):
				_wall(d,side*(3+i*2),1.96)
			var column: Vector3 = d*(6.56 if d.z else 10.56)+d.cross(Vector3.UP)*side*2.08
			_pillar(column,.09 if d.z>0 else 1.14,d.z<=0)
	for side in [-1,1]:
		_pillar(Vector3(10.55*side,0,-6.55),1.18,false)
		_pillar(Vector3(10.55*side,0,6.55),.14,false)
		_chain(Vector3(2.1*side,2,-5.84),Vector3.RIGHT*8.34*side,45)
		_chain(Vector3(2.1*side,2,-5.8),Vector3.RIGHT*4.27*side,24)
	for p in obstacles:
		_pillar(p,.66,false)
	_finish(self)
	_lighting()

func doors(dirs: Array, unlocked: bool, icons := {}):
	if gate_group:
		gate_group.free()
	gate_group = Node3D.new()
	add_child(gate_group)
	stone.begin(Mesh.PRIMITIVE_TRIANGLES)
	glow.begin(Mesh.PRIMITIVE_TRIANGLES)
	for d in [Vector3.LEFT,Vector3.RIGHT,Vector3.FORWARD,Vector3.BACK]:
		var world_dir:Vector3 = (transform.basis*d).normalized().round()
		if not dirs.has(world_dir):
			if not surface:
				_wall(d,0,3.1)
			# Fill the reserved doorway. A boss victory may replace this wall.
			for j in 3:
				for side in [-.5,.5]:
					var p: Vector3 = d*(6.61 if d.z else 10.61)+d.cross(Vector3.UP)*side
					_block(p+Vector3.UP*j,.995 if d.z else 1.1,.995,1.1 if d.z else .995,Color("332b35"))
			continue
		preload("door.gd").new().build(self,d,unlocked,icons.get(world_dir,"normal"))
	_finish(gate_group, not dirs.is_empty())

# One additive batch per room for soft pools, window light and candle haloes.
# Vertex falloff keeps this inexpensive on the compatibility renderer.
func _ray_vertex(p: Vector3, c: Color, strength: float):
	if not radiance:
		radiance = SurfaceTool.new()
		radiance.begin(Mesh.PRIMITIVE_TRIANGLES)
	radiance.set_color(Color(c,strength))
	radiance.add_vertex(p)

func _halo(p: Vector3, u: Vector3, v: Vector3, c: Color, strength: float):
	for i in 12:
		var t := i*TAU/12
		var b := t+TAU/12
		_ray_vertex(p,c,strength)
		_ray_vertex(p+u*cos(t)+v*sin(t),c,0)
		_ray_vertex(p+u*cos(b)+v*sin(b),c,0)

func _finish(parent: Node3D, lit_geometry := true):
	if radiance:
		var light := StandardMaterial3D.new()
		light.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		light.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		light.cull_mode = BaseMaterial3D.CULL_DISABLED
		light.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		light.disable_fog = true
		light.vertex_color_use_as_albedo = true
		light.vertex_color_is_srgb = true
		radiance.set_material(light)
		var rays := MeshInstance3D.new()
		rays.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rays.mesh = radiance.commit()
		parent.add_child(rays)
		radiance = null
	for s in [stone,glow]:
		if s == glow and not lit_geometry:
			s.clear()
			continue
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.vertex_color_is_srgb = true
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		if s==glow:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		s.set_material(surface if surface and s==stone else mat)
		var model := MeshInstance3D.new()
		model.mesh = s.commit()
		parent.add_child(model)
		s.clear()
func _lighting():
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("08070c")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("b5c4ff")
	env.ambient_light_energy = .28
	env.glow_enabled = true
	env.glow_bloom = .08
	env.glow_intensity = .55
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-54,-33,0)
	sun.light_color = Color("eee5ff")
	sun.light_energy = .54
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 55
	add_child(sun)
	var spark := SphereMesh.new()
	spark.radius = .029
	spark.height = .058
	spark.radial_segments = 6
	spark.rings = 3
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color("ff833b")
	spark.material = mat
	motes.mesh = spark
	motes.transform_format = MultiMesh.TRANSFORM_3D
	motes.instance_count = 64
	var bugs := MultiMeshInstance3D.new()
	bugs.multimesh = motes
	add_child(bugs)

func _process(delta: float):
	phase += delta
	for i in lamps.size():
		lamps[i].light_energy = 4.7+sin(phase*11+i)*.38+sin(phase*23-i)*.21
	for i in motes.instance_count:
		var t := phase*.78+i*17
		var pos := Vector3(sin(i*7.8)*10+cos(t),1.6+sin(t),6*cos(i*27.3)+sin(t*.72))
		motes.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*(.65+.54*sin(t*2.3))),pos))
