extends Node3D

# Batch the static scenery into one mesh per material.
var stone := SurfaceTool.new()
var glow := SurfaceTool.new()
var rng := RandomNumberGenerator.new()
var foliage := ["12555a", "16786b", "249174", "4cb978", "91c969"]
var blossom := Color("ff9ad8")
var rune := Color("76e6f4")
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

func _plant(p: Vector3, size: float, flower := false):
	for i in 8:
		var dir := _rad(i*2.4+rng.randf()*.5)
		var side := dir.cross(Vector3.UP)*size*rng.randf_range(.07,.16)
		var tip := p+(dir*rng.randf_range(.28,.78)+Vector3.UP*rng.randf_range(.35,1))*size
		var mid := (p+tip)*.5+Vector3.UP*size*.14
		var ridge := mid+Vector3.UP*.065*size
		var c := Color(foliage[rng.randi_range(0,4)])
		_tri(stone,p,mid-side,ridge,c.darkened(.26))
		_tri(stone,p,ridge,mid+side,c.darkened(.45))
		_tri(stone,ridge,mid-side,tip,c)
		_tri(stone,ridge,tip,mid+side,c.darkened(.15))
	if flower:
		var center := p+Vector3.UP*.81*size
		for i in 5:
			_gem(center+_rad(i*TAU/5)*.117*size,.099*size,.12*size,blossom)
		_gem(center+Vector3.UP*.06*size,.09*size,.145*size,Color("ffe391"))

func _lamp(p: Vector3, c: Color):
	var light := OmniLight3D.new()
	light.position = p
	light.light_color = c
	light.omni_range = 4.7
	light.light_energy = 2.7
	add_child(light)
	_gem(p,.245,.59,c)
	_gem(p+Vector3(.21,-.06,.08),.105,.34,Color("ffce76"))
	_gem(p+Vector3(-.2,-.08,.08),.105,.26,Color("fff1a4"))
	_gem(p+Vector3(.07,.72,0),.055,.097,c)

func _pillar(p: Vector3, h: float, lamp: bool):
	var c := Color("446077")
	_block(p,1.34,.27,1.34,c,.22)
	_block(p+Vector3.UP*.26,1.12,.15,1.12,Color("b18757"),.14)
	_block(p+Vector3.UP*.4,.99,h,.99,c.darkened(.2),.2)
	var cap := p+Vector3.UP*(.4+h)
	_block(cap,1.1,.09,1.1,Color("dbaf62"),.17)
	_block(cap+Vector3.UP*.09,1.31,.24,1.31,c,.21)
	if lamp:
		_block(cap+Vector3.UP*.33,.78,.14,.78,Color("b9884c"),.21)
		_lamp(cap+Vector3.UP*.7,Color("ff8835"))
	else:
		_plant(cap+Vector3.UP*.31,.72,true)
	for i in 5:
		_plant(p+_rad(i*TAU/5)*.71,rng.randf_range(.35,.76),i==1)

func _edge(p: Vector3, along_x: bool, height: float):
	var w := 1.94 if along_x else 1.1
	var d := 1.1 if along_x else 1.94
	_block(p+Vector3.DOWN*.4,w,height+.4,d,Color("293952"))
	_block(p+Vector3.UP*height,w+.04,.2,d+.04,Color("51627b"))
	for i in 5:
		var off := rng.randf_range(-.9,.9)
		var v := Vector3(off,0,0) if along_x else Vector3(0,0,off)
		_plant(p+v+Vector3.UP*(height+.17),rng.randf_range(.25,.68),i==2)
		_plant(p*1.17+v+Vector3.DOWN*.42,rng.randf_range(1.0,2.1),i==0)

func setup(index: int, obstacles: Array):
	rng.seed = 7919*(index+1)
	if index%3 == 1:
		foliage = ["244962","266989","36a8a4","3d9b8e","84e8ce"]
		blossom = Color("ffc169")
	elif index%3 == 2:
		foliage = ["383863","694682","865594","ae609d","e57f95"]
		blossom = Color("87faff")
	stone.begin(Mesh.PRIMITIVE_TRIANGLES)
	glow.begin(Mesh.PRIMITIVE_TRIANGLES)
	_block(Vector3(0,-.8,0),50,.37,40,Color("133458"))
	_block(Vector3(0,-.44,0),20,.37,12,Color("192a40"))
	for x in range(-10,10):
		for z in range(-6,6):
			var p := Vector3(x+.5,-.21,z+.5)
			var c := Color("36546a").lerp(Color("38666e"),rng.randf()).darkened(rng.randf()*.1)
			if absf(p.x)>9 or absf(p.z)>5:
				c = c.darkened(.17)
			_block(p,.989,.21,.989,c,rng.randf_range(.025,.11))
			if rng.randf()<.23:
				for j in 3:
					var v := p+Vector3(rng.randf_range(-.4,.4),.212,rng.randf_range(-.4,.4))
					_block(v,.052,.009,.12,Color("659988"),.018,rng.randf()*TAU)
	var center := Vector3.UP*.008
	_ring(center,3.04,.04,Color("79918b"))
	_ring(center,2.92,.1,Color("a89565"),true)
	_ring(center,1.03,.04,Color("a89565"))
	for i in 12:
		var dir := _rad(i*TAU/12)
		var side := dir.cross(Vector3.UP)*.2
		var tip := dir*(2.63 if i%3==0 else 1.96)+center
		_tri(stone,dir*1.15+center,dir*1.53-side+center,tip,Color("698882"))
		_tri(stone,dir*1.15+center,tip,dir*1.53+side+center,Color("507476"))
	for signum in [-1,1]:
		for x in range(-9,10,2):
			_edge(Vector3(x,0,6.6*signum),true,rng.randf_range(.72,1.1) if signum<0 else .13)
		for z in range(-5,6,2):
			_edge(Vector3(10.6*signum,0,z),false,rng.randf_range(.52,.96))
		for z in [-6,-2,2,6]:
			_pillar(Vector3(10.65*signum,0,z),1.45 if z<5 else .46,absi(z)==2)
		_pillar(Vector3(signum*3,0,-6.64),1.25,true)
	_pillar(Vector3(0,0,-6.64),1.0,false)
	_gem(Vector3(0,2.68,-6.64),.33,.59,rune)
	for p in obstacles:
		_pillar(p,.66,false)
		_gem(p+Vector3(0,.77,.502),.146,.23,rune)
	for s in [stone,glow]:
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.vertex_color_is_srgb = true
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		if s==glow:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		s.set_material(mat)
		var model := MeshInstance3D.new()
		model.mesh = s.commit()
		add_child(model)
		s.clear()
	_lighting()

func _lighting():
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("0d1934")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("a6c4ff")
	env.ambient_light_energy = .66
	env.glow_enabled = true
	env.glow_bloom = .08
	env.glow_intensity = .55
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-54,-33,0)
	sun.light_color = Color("fff0d6")
	sun.light_energy = 1.28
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
	mat.albedo_color = Color("fff4a8")
	spark.material = mat
	motes.mesh = spark
	motes.transform_format = MultiMesh.TRANSFORM_3D
	motes.instance_count = 64
	var bugs := MultiMeshInstance3D.new()
	bugs.multimesh = motes
	add_child(bugs)

func _process(delta: float):
	phase += delta
	for i in motes.instance_count:
		var t := phase*.78+i*17
		var pos := Vector3(sin(i*7.8)*10+cos(t),1.6+sin(t),6*cos(i*27.3)+sin(t*.72))
		motes.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*(.65+.54*sin(t*2.3))),pos))

