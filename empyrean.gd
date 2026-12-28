extends RefCounted

# A single static scenery batch. Coordinates are local to the current
# floating ward, x runs along the facade and z points into the arena.
const UP := Vector3.UP
const INK := Color("242141")
const SLATE := Color("393055")
const LAVENDER := Color("695376")
const GILT := Color("d68660")
const IVORY := Color("ffdf9f")
const GLASS := Color("88dcea")
const PEARL := Color("fbfff2")
var canopy: ShaderMaterial
var batch := SurfaceTool.new()
var rng := RandomNumberGenerator.new()
var frame := Transform3D.IDENTITY
var haze := 0.0
var drift := Vector2.ZERO
var mist := SurfaceTool.new()

static func build(g):
	var sky = new()
	sky._paint(g.arena)
	return sky.canopy

func _paint(root: Node3D):
	rng.seed = 27031
	var vapour := _light(root)
	mist.begin(Mesh.PRIMITIVE_TRIANGLES)
	batch.begin(Mesh.PRIMITIVE_TRIANGLES)
	_stars()
	# Leave a valley beneath the eclipse for the boss silhouette.
	for i in 28:
		var az := (i+.5)*TAU/28
		var distance := rng.randf_range(205,285)
		var y := rng.randf_range(-43,21)
		var size := rng.randf_range(.85,1.98)
		if cos(az)>.9:
			y = -45
			size *= .71
		_face(az,distance,y,size,.57)
		_wisp(55,14,9,az)
		_tower(0,0,rng.randf_range(21,46),false)
		_tower(12,0,rng.randf_range(11,28),false)
		_tower(-10,0,rng.randf_range(9,26),false)
	for i in 14:
		var az := (i+.5)*TAU/14
		var size := rng.randf_range(.81,1.13)
		var y := rng.randf_range(-4,39)
		if i==0 or i==13:
			y = -21
		if i==1 or i==12:
			y = 13
			size = 1.24
		_face(az,rng.randf_range(112,150),y,size,.1)
		_wisp(36,9,-3,az)
		match i:
			0,2,6,9,11,13: _viaduct(i)
			3,5,8,12: _belfry()
			_: _ward(i)
	_dial()
	var material := ShaderMaterial.new()
	material.shader = preload("empyrean_city.gdshader")
	batch.set_material(material)
	var city := MeshInstance3D.new()
	city.name = "The suspended wards"
	city.mesh = batch.commit()
	city.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(city)
	var cloud := ShaderMaterial.new()
	cloud.shader = preload("empyrean_mist.gdshader")
	cloud.set_shader_parameter("vapour",vapour)
	mist.set_material(cloud)
	var veil := MeshInstance3D.new()
	veil.name = "Cloud banks"
	veil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	veil.mesh = mist.commit()
	root.add_child(veil)

func _wisp(width: float,height: float,y: float,az: float):
	for p in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,-1),Vector2(1,1),Vector2(-1,1)]:
		mist.set_uv(p)
		mist.set_uv2(Vector2(az*1.93,drift.y))
		mist.add_vertex(frame*Vector3(width*p.x,y+height*p.y,11.3))

func _light(root: Node3D) -> ImageTexture:
	var vapour := FastNoiseLite.new()
	vapour.seed = 4307
	vapour.frequency = .028
	vapour.fractal_octaves = 4
	var image := vapour.get_seamless_image(512,512)
	image.generate_mipmaps()
	var material := ShaderMaterial.new()
	material.shader = preload("empyrean_sky.gdshader")
	canopy = material
	var texture := ImageTexture.create_from_image(image)
	material.set_shader_parameter("vapour",texture)
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = material
	env.sky.radiance_size = Sky.RADIANCE_SIZE_64
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("c5ceff")
	env.ambient_light_energy = .66
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	world.environment = env
	root.add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-32,-26,0)
	sun.light_energy = 1.13
	sun.light_color = Color("ffe4ba")
	root.add_child(sun)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-16,192,0)
	rim.light_color = Color("ffc479")
	rim.light_energy = 1.39
	root.add_child(rim)
	return texture

func _face(az: float, distance: float, y: float, size: float, fog: float):
	var origin := Vector3(sin(az)*distance,y,-cos(az)*distance)
	frame = Transform3D(Basis(UP,-az).scaled(Vector3.ONE*size),origin)
	haze = fog
	drift = Vector2(az*5.,1.4+sin(az*8.))

func _tri(a: Vector3,b: Vector3,c: Vector3,color: Color):
	batch.set_color(color.lerp(Color("986780"),haze))
	batch.set_uv(drift)
	batch.add_vertex(frame*a)
	batch.add_vertex(frame*b)
	batch.add_vertex(frame*c)

func _quad(a: Vector3,b: Vector3,c: Vector3,d: Vector3,color: Color):
	_tri(a,b,c,color)
	_tri(a,c,d,color)

func _pane(x: float,y: float,z: float,w: float,h: float,color: Color):
	var a := Vector3(x-w*.5,y,z)
	var b := a+Vector3.RIGHT*w
	_quad(a,b,b+UP*h,a+UP*h,color)

func _box(x: float,y: float,z: float,w: float,h: float,d: float,color: Color):
	var a := Vector3(x-w*.5,y,z+d*.5)
	var b := a+Vector3.RIGHT*w
	var c := b+Vector3.FORWARD*d
	var e := a+Vector3.FORWARD*d
	var v := UP*h
	_quad(a,b,b+v,a+v,color)
	_quad(b,c,c+v,b+v,color.lerp(GILT,.17))
	_quad(c,e,e+v,c+v,color.darkened(.13))
	_quad(e,a,a+v,e+v,color.darkened(.19))
	_quad(a+v,b+v,c+v,e+v,color.lerp(IVORY,.31))
	_quad(a,b,c,e,color.darkened(.32))

func _spire(x: float,y: float,z: float,r: float,h: float,color: Color):
	var center := Vector3(x,y,z)
	for i in 6:
		var angle := i*TAU/6
		var p := center+Vector3(cos(angle),0,sin(angle))*r
		var q := center+Vector3(cos(angle+TAU/6),0,sin(angle+TAU/6))*r
		_tri(p,q,center+UP*h,color.lerp(GILT,.25*maxf(0,cos(angle))))
		_tri(p,q,center,color.darkened(.24))

func _arch(x: float,y: float,z: float,w: float,h: float,color: Color):
	for s in [-1,1]:
		var apex := Vector3(x,y+h,z)
		for j in 7:
			var u := j/7.0
			var v := (j+1)/7.0
			var a := apex+Vector3(s*w*pow(u,.68),-h*u,0)
			var b := apex+Vector3(s*w*pow(v,.68),-h*v,0)
			var n: Vector3 = Vector3(b.y-a.y,a.x-b.x,0).normalized()*(-s*.89)
			_quad(a,b,b+n,a+n,color)
			_quad(a,b,b+Vector3.FORWARD*1.6,a+Vector3.FORWARD*1.6,INK)

func _tower(x: float,y: float,h: float,detail: bool):
	_box(x,y,0,9,h,9,SLATE)
	_box(x,y+h-1,0,10.6,1.45,10.6,INK)
	_box(x,y+h+.45,0,10.8,.42,10.8,GILT)
	_spire(x,y+h+.87,0,6.83,h*.41+4,INK)
	_spire(x,y,0,6.4,-h*.67,INK)
	if not detail:
		for side in [-1,1]:
			_pane(2.4*side+x,y+h*.32,4.52,.88,h*.48,LAVENDER)
		return
	for side in [-1,1]:
		var u: float = x+side*4.29
		_box(u,y,4.35,1.12,h+2,1.42,INK)
		_spire(u,y+h+2,4.35,1.14,6.51,SLATE)
		_box(u,y+h-11,5.08,.41,12,.27,GILT)
	for i in range(-1,2):
		var u := x+i*2.35
		var top := y+h-4.5-absf(i)*2.1
		_pane(u,y+.45,4.51,1.87,top-y,INK)
		for j in int((top-y-.1)/4.3):
			var color := GLASS if (j+i)%3==0 else IVORY
			_pane(u,y+1.25+j*4.3,4.54,1.19,2.95,color if rng.randf()>.23 else LAVENDER)
		for s in [-1,1]:
			var p := Vector3(u,top,4.54)
			_tri(p,p+Vector3.RIGHT*s*.66,p+UP*1.75,IVORY)
	_box(x,y+h+4+h*.41,0,.37,4.3,.37,IVORY)
	_box(x,y+h+6.6+h*.41,0,2.52,.38,.38,PEARL)

func _viaduct(i: int):
	# A broken span. Some spans retain one tower or only a buttress.
	var h := 18.0+cos(i*7.0)*5.
	if i in [0,13]:
		h = 11
	for j in 4:
		var x := j*13.-19.5
		var depth := 9.+10.*absf(sin(i+j*3.1))
		_box(x,0,0,3.54,h+1.6,6.1,SLATE)
		_box(x,h-1,0,4,.83,6.31,GILT)
		_box(x,h-8.2,0,4.11,1.3,6.4,INK)
		_box(x,h-8.65,0,4.16,.45,6.48,GILT)
		_spire(x,0,0,3.95,-depth,INK)
		_pane(x,1,3.07,.43,h-3,IVORY)
		_spire(x,h+1.61,0,2.4,6,INK)
		if j<3:
			_arch(x+6.5,h-10.47,2.88,5.23,9.9,LAVENDER)
			_box(x+6.5,h-1.11,0,9.9,1.1,4,SLATE)
			_box(x+6.5,h,1.94,10.1,.25,.23,GILT)
			_pane(x+6.5,h-14,2.23,.12,12,IVORY)
			_spire(x+6.5,h-14,2.23,.67,-1.81,GLASS)
			_spire(x+6.5,h-14,2.23,.67,1.81,IVORY)
	if i not in [0,13]:
		_tower(19.51 if i%2 else -19.51,h,22,true)

func _belfry():
	# A clock without a case hangs between separated ribs.
	_tower(-10,0,45,true)
	_tower(11,0,21,true)
	_box(0,0,0,24,2.71,9.21,INK)
	_box(0,2.71,0,24.51,.49,9.64,GILT)
	_arch(0,10,3.4,7.95,12,LAVENDER)
	for s in [-1,1]:
		_box(4.5*s,0,0,1.51,16,6.66,SLATE)
		_spire(4.5*s,16,0,1.41,6.3,INK)
		_spire(4.5*s,0,0,2.51,-17,SLATE)
	var center := Vector3(3.21,31,5.28)
	for i in 48:
		var u := Vector3(cos(i*TAU/48),sin(i*TAU/48),0)
		var v := Vector3(cos((i+1)*TAU/48),sin((i+1)*TAU/48),0)
		var back := center+Vector3.FORWARD*.16
		_tri(back,back+u*8.01,back+v*8.01,INK)
		_quad(center+u*7.8,center+v*7.8,center+v*8.32,center+u*8.32,GILT)
		_quad(center+u*5.2,center+v*5.2,center+v*5.41,center+u*5.41,IVORY)
		var w := u.cross(Vector3.BACK)*(.19 if i%4==0 else .09)
		var r := 5.75 if i%4==0 else 6.78
		_quad(center+u*r-w,center+u*r+w,center+u*7.54+w,center+u*7.54-w,IVORY)
	for v in [Vector3(-2,3.5,0),Vector3(5,2.5,0)]:
		var w: Vector3 = v.normalized().cross(Vector3.BACK)*.32
		_tri(center-w,center+w,center+v,PEARL)
	_spire(center.x,center.y,center.z,.83,1.4,IVORY)
	_spire(center.x,center.y,center.z,.83,-1.4,IVORY)
	_pane(0,-29,1,.23,28,GILT)
	_spire(0,-29,1,1.5,-4.71,GLASS)
	_spire(0,-29,1,1.5,4.71,IVORY)

func _ward(i: int):
	# A broken infirmary bridge and its buttresses float above basalt roots.
	_box(0,-2.14,0,34,2.14,11,INK)
	_box(0,-.52,0,34.4,.51,11.4,GILT)
	for j in range(-5,6):
		var x := j*3.1
		var h := rng.randf_range(6,23)
		_spire(x,-2,2.5,3.55,-h,INK if j%2 else SLATE)
		if j%2:
			_box(x,-h-8,2.52,.112,14,.14,GILT)
			_spire(x,-h-7,2.52,.46,-2.51,IVORY)
	var level := rng.randf_range(21,39)
	if i in [0,13]:
		level = 18
	_tower(-11,0,level*1.28,true)
	_tower(11,0,level*.8,true)
	for j in [-1,0,1]:
		var x: float = j*4.45
		_box(x,0,0,1.2,level*.51,6,SLATE)
		_box(x,level*.51-1.6,0,1.61,.71,6.73,GILT)
	for s in [-1,1]:
		_arch(s*2.22,level*.51-1,3.11,2.22,4.71,LAVENDER)
	_box(0,level*.51+3.04,0,14,1.4,8.33,SLATE)
	_box(0,level*.51+4.4,0,14.4,.33,8.48,GILT)
	var roof := level*.51+4.74
	_box(0,roof,0,8.35,8.1,7.23,INK)
	_pane(0,roof+.87,3.65,2.18,6.36,GLASS)
	_pane(0,roof+2.94,3.66,6.34,2.18,GLASS)
	_box(0,roof+8.1,0,9,.65,8,GILT)
	for s in [-1,1]:
		_arch(22*s,-12,2.5,7.3,10.1,LAVENDER)
		_box(19*s,-1,0,4,.72,5.25,SLATE)
	for j in 10:
		var x := rng.randf_range(-23,23)
		var y := rng.randf_range(-33,-16)
		var size := rng.randf_range(.2,1.68)
		_spire(x,y,0,size,-size*2.43,LAVENDER)

func _stars():
	for i in 900:
		var az := rng.randf_range(0,TAU)
		var y := rng.randf_range(.05,1)
		var r := sqrt(1-y*y)
		var point := Vector3(r*sin(az),y,-r*cos(az))*381
		frame = Transform3D(Basis.looking_at(-point.normalized()),point)
		var size := rng.randf_range(.27,.85)
		if point.normalized().dot(Vector3(-.21,.315,-1).normalized())>.944:
			continue
		_pane(0,-size*.5,0,size,size,IVORY if i%4==0 else GLASS)
		if i%14==0:
			_pane(0,-1.61,.01,.4,3.22,PEARL)
			_pane(0,-.15,.01,2.2,.3,PEARL)

func _dial():
	frame = Transform3D(Basis.IDENTITY,Vector3.DOWN*24)
	haze = .14
	drift = Vector2.ZERO
	for i in 192:
		var u := Vector3(cos(i*TAU/192),0,sin(i*TAU/192))
		var v := Vector3(cos((i+1)*TAU/192),0,sin((i+1)*TAU/192))
		var t := u.cross(UP)
		if i%16<14:
			_quad(u*61,v*61,v*61.47,u*61.47,IVORY)
			_quad(u*29,v*29,v*29.31,u*29.31,GILT)
		if i%8==0:
			_quad(u*56,u*60+t*1.1,u*67,u*60-t*1.1,IVORY)
		elif i%2==0:
			_quad(u*58-t*.14,u*58+t*.14,u*60+t*.14,u*60-t*.14,GILT)
	# A single pulse held in the sea below the arena.
	var trace := [Vector3(-45,0,0),Vector3(-19,0,0),Vector3(-14,0,-3),
		Vector3(-10,0,0),Vector3(-7,0,0),Vector3(-4,0,7),
		Vector3(0,0,-17),Vector3(5,0,11),Vector3(9,0,0),
		Vector3(15,0,0),Vector3(19,0,-4),Vector3(23,0,0),Vector3(45,0,0)]
	drift = Vector2(-1.,0.)
	for i in range(1,trace.size()):
		var p: Vector3 = trace[i-1]
		var q: Vector3 = trace[i]
		var w := p.direction_to(q).cross(UP)*.38
		_quad(p+w,p-w,q-w,q+w,GLASS)
