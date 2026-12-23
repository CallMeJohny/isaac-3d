extends RefCounted

# Architectural meshes share the dungeon's stone and luminous glass batches.
const IRON := Color("281f27")
const GILT := Color("b07846")
const ASH := Color("62535a")
const PALETTES := [
	["e43b49","ffb445"], ["3a86f6","82faff"], ["f59231","ffe6a0"],
	["7635bc","ef90ff"], ["008478","b4ff95"], ["bd1027","ff5406"]
]

static func build(arena: Node3D, index: int, layer: int = 1) -> Array:
	if layer >= 4:
		var layout = preload("res://interiors.gd").new().build(arena,posmod(index-1,6),layer)
		if layer==4:
			_chandelier(arena,Vector3(0,4.12,0),Color("ffbb65"),1.13)
		if layer == 5:
			for z in [-5.37,5.37]:
				_arch(arena,Vector3(0,2.38,z),Vector3.RIGHT,1.63,1.15,.42,.46)
		arena._finish(arena)
		return layout
	if layer >= 2:
		return _depths(arena, posmod(index-1,6), layer == 3)
	var id := posmod(index-1,6)
	var ruby := Color(PALETTES[id][0])
	var gold := Color(PALETTES[id][1])
	var pillars := []
	arena.stone.begin(Mesh.PRIMITIVE_TRIANGLES)
	arena.glow.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows: Array = [[-2.6,2.6],[-2.5],[-2.6,2.6],[2.5],[-2.6,2.6],[-2.6,2.6]][id]
	for z in rows:
		var x: float = [5.15,5.75,6.65,4.7,5.3,6.75][id]
		if id == 4 and z > 0:
			x = 7.0
		_arch(arena,Vector3(0,3.18,z),Vector3.RIGHT,x,2.44,.43,.48)
		for side in [-1,1]:
			var p := Vector3(x*side,0,z)
			pillars.append(p)
			_column(arena,p,ruby,gold,id)
			_arch(arena,Vector3(side*(x+10)*.5,3.18,z),Vector3.RIGHT,(10-x)*.5,2.05,.34,.42)
			var end := Vector3(side*9.75,0,z)
			arena._block(end,.4,3.3,.82,ASH)
			arena._block(end+Vector3.UP*3.1,.65,.25,1.08,GILT)
	for side in [-1,1]:
		var north := Vector3(0,2.26,side*5.45)
		_arch(arena,north,Vector3.RIGHT,1.73,1.49,.33,.42)
		_rose(arena,Vector3(0,4.66,side*5.54),1.01,ruby,gold)
		for x in [-7.8,-4.05,4.05,7.8]:
			var at := Vector3(x,3.34,side*5.61)
			_arch(arena,at,Vector3.RIGHT,1.55,1.92,.26,.45)
			if id == 2 or (id == 5 and absf(x)>6):
				_ossuary(arena,at)
			else:
				for i in range(-1,2):
					_lancet(arena,at+Vector3(.72*i,0,0),1.38-.51*absi(i),ruby,gold)
			arena._block(at+Vector3.DOWN*1.52,2.68,.17,.55,ASH)
		for z in [-3.9,0,3.9]:
			var pos := Vector3(9.68*side,3.19,z)
			_arch(arena,pos,Vector3.BACK,1.68,1.85,.3,.44)
			if z==0:
				continue # The central bay is reserved for the room gate.
			for i in range(-2,3):
				arena._block(pos+Vector3(0,-1.62,i*.48),.19,2.91-absf(i)*.45,.21,IRON)
				arena._gem(pos+Vector3(0,1.29-absf(i)*.45,i*.48),.13,.37,gold)
		var xx: float = [5.15,5.75,6.65,4.7,5.3,6.75][id]*side
		_arch(arena,Vector3(xx,3.23,0),Vector3.BACK,2.56,2.02,.29,.4)
		arena._chain(Vector3(xx,4.13,-2.61),Vector3.BACK*5.22,29)
		if id in [1,3,5]:
			for z in [-3.95,3.95]:
				_cage(arena,Vector3(side*7.95,2.46+.14*absf(z),z),ruby,gold)
		elif side==1:
			for z in [-3.8,0,3.8]:
				_arch(arena,Vector3(0,4.05,z),Vector3.RIGHT,9.7,1.7,.2,.3)
		if id == 5:
			arena._chain(Vector3(side*6.75,4.58,-2.6),Vector3(-side*6.75,.48,2.6),40)
	if id in [0,2,4,5]:
		_chandelier(arena,Vector3(0,4.21,0),gold,1.45 if id!=5 else 2.45)
	arena._finish(arena)
	return pillars

# Sweep individually cut wedge stones along both sides of a pointed arch.
static func _arch(a, origin: Vector3, axis: Vector3, span: float, rise: float, width: float, depth: float):
	var normal := axis.cross(Vector3.UP)
	for side in [-1,1]:
		for i in 10:
			var rings := []
			for t in [(i+.014)/10.0,(i+.986)/10.0]:
				var p: Vector3 = origin+axis*side*span*(1-t*t)+Vector3.UP*rise*t
				var extrude: Vector3 = (axis*side*rise+Vector3.UP*span*2*t).normalized()*width
				var n := normal*depth*(.59 if i%3==0 else .5)
				rings.append([p-n,p+n,p+n+extrude,p-n+extrude])
			var c := ASH.darkened(.085*(i%3)) if i!=9 else GILT
			a._bridge(a.stone,rings[0],rings[1],c)
			for r in rings:
				a._tri(a.stone,r[0],r[1],r[2],IRON)
				a._tri(a.stone,r[0],r[2],r[3],IRON)

static func _column(a,p: Vector3,ruby: Color,gold: Color,id: int):
	a._block(p,1.36,.27,1.36,ASH,.3)
	a._block(p+Vector3.UP*.27,1.18,.19,1.18,GILT,.31)
	a._block(p+Vector3.UP*.46,.95,2.55,.95,IRON,.28)
	for i in 8:
		var ray: Vector3 = a._rad(i*PI*.25)
		a._block(p+ray*.46+Vector3.UP*.48,.241,2.54,.241,ASH,.09)
		if i%2==0:
			var v := p+ray*.61+Vector3.UP*2.35
			a._gem(v,.123,.36,ruby)
			a._gem(v+Vector3.UP*.47,.075,.09,gold)
	for y in [.52,1.01,2.81,3.13]:
		a._block(p+Vector3.UP*y,1.28,.116,1.28,GILT,.35)
	a._block(p+Vector3.UP*2.94,1.5,.18,1.5,ASH,.24)
	if id in [2,5]:
		for y in [1.2,1.65,2.1]:
			a._skull(p+Vector3(0,y,.56),.81)
	if p.z<0:
		a._block(p+Vector3(0,1.84,.64),.33,.16,.51,GILT)
		a._gem(p+Vector3(0,2.12,.78),.18,.51,gold)
		a._gem(p+Vector3(0,2.09,.86),.128,.33,Color("fff3b9"))

static func _pane(a, u: Vector3,v: Vector3,w: Vector3,c: Color):
	var center := (u+v+w)/3.0
	a._tri(a.glow,u.lerp(center,.117),v.lerp(center,.117),w.lerp(center,.117),c)

static func _rose(a,p: Vector3,r: float,c: Color,d: Color):
	a._block(p+Vector3.BACK*.05*signf(p.z)-Vector3.UP*r*1.08,r*2.16,r*2.16,.085,IRON,r*.62)

	for i in 16:
		var t := TAU*i/16
		var b := Vector3(cos(t),sin(t),0)*r
		var left := Vector3(cos(t-PI/16),sin(t-PI/16),0)*r
		var right := Vector3(cos(t+PI/16),sin(t+PI/16),0)*r
		var mid := p+b*.98
		var tip := p+b*.28
		_pane(a,p,p+left*.25,p+right*.25,d)
		_pane(a,tip,p+left*.64,mid,c if i%2 else d)
		_pane(a,tip,mid,p+right*.64,c.darkened(.24))
		_pane(a,mid,p+left*.65,p+left,d.darkened(.3))
		_pane(a,mid,p+right*.65,p+right,c)
		_pane(a,p+left,p+right,p+b*1.08,d)

static func _lancet(a,p: Vector3,h: float,c: Color,d: Color):
	for i in 5:
		var center := p+Vector3.UP*(-1.32+i*.41)
		var left := center+Vector3(-.32,.206,0)
		var right := center+Vector3(.32,.206,0)
		var peak := center+Vector3.UP*.405
		_pane(a,center,left,peak,c)
		_pane(a,center,right,peak,d if i%2 else c.lightened(.23))
		_pane(a,left,peak,left+Vector3.UP*.405,c.darkened(.42))
		_pane(a,right,peak,right+Vector3.UP*.405,c.darkened(.42))
	_pane(a,p+Vector3(-.317,.91,0),p+Vector3(.317,.91,0),p+Vector3.UP*h,d)
	a._block(p+Vector3(.35,-1.33,0),.057,2.31,.1,IRON)

static func _ossuary(a,p: Vector3):
	for j in 4:
		var shelf := p+Vector3.UP*(j*.56-1.34)
		a._block(shelf,2.42,.09,.63,IRON)
		for i in 5:
			a._skull(shelf+Vector3((i-2)*.465,.09,0),.71)
	for i in [-1,1]:
		a._gem(p+Vector3(i*.87,1.2,0),.12,.28,Color("ffa336"))

static func _cage(a,p: Vector3,c: Color,d: Color):
	a._block(p+Vector3.UP*1.83,.083,6-p.y-1.83,.083,GILT)
	for y in [0,.16,1.61,1.75]:
		a._block(p+Vector3.UP*y,1.24,.088,1.24,IRON,.39)
	for i in 12:
		var ray: Vector3 = a._rad(TAU*i/12)
		a._block(p+ray*.58,.064,1.78,.064,GILT,.024)
	a._gem(p+Vector3.UP*.85,.35,.72,c)
	a._gem(p+Vector3.UP*1.89,.145,.2,d)
	a._skull(p+Vector3(0,.23,.27),.85)

static func _chandelier(a,p: Vector3,c: Color,r: float):
	for i in 16:
		var ray: Vector3 = a._rad(TAU*i/16)
		var v := p+ray*r
		a._block(v,r*.41,.125,.139,GILT,.034,-TAU*i/16+PI*.5)
		a._block(v+Vector3.UP*.11,.092,.259,.092,Color("ffe5a7"),.033)
		a._gem(v+Vector3.UP*.42,.068,.17,c)
		if i%4==0:
			a._block(v,.048,6-p.y,.048,IRON)


# Sweep a tapered tube along a spine. Parallel transport keeps the corners
# aligned through bends, including the ones at the ends of the ribs.
static func _tube(a, path: Array, radii: Array, color: Color, lit := false, sides := 7):
	var batch = a.glow if lit else a.stone
	var old := []
	var axis := Vector3.RIGHT
	for i in path.size():
		var tangent: Vector3 = (path[mini(i+1,path.size()-1)]-path[maxi(0,i-1)]).normalized()
		if absf(axis.dot(tangent))>.97:
			axis = Vector3.BACK if absf(tangent.z)<.9 else Vector3.UP
		axis = axis.slide(tangent).normalized()
		var lateral := axis.cross(tangent)
		var ring := []
		for j in sides:
			var angle := TAU*j/sides
			ring.append(path[i]+(axis*cos(angle)+lateral*sin(angle))*radii[i])
		if i:
			a._bridge(batch,old,ring,color)
		else:
			for j in sides:
				a._tri(batch,path[i],ring[j],ring[j-1],color)
		old = ring
	for j in sides:
		a._tri(batch,path.back(),old[j-1],old[j],color)

static func _artery(a,path: Array,width: float,inward: Vector3):
	var radii := []
	var highlight := []
	var taper := []
	for i in path.size():
		var r := width*lerpf(1,.21,float(i)/(path.size()-1))
		radii.append(r)
		highlight.append(path[i]+inward*r*.88)
		taper.append(r*.22)
	_tube(a,path,radii,Color("650824"))
	_tube(a,highlight,taper,Color("ff2950"),true,5)

static func _tissue(a,p: Vector3,t: Vector3,n: Vector3,length: float,rng: RandomNumberGenerator):
	var count := roundi(length/.46)
	for i in count:
		var offset := length*(i+.5)/count
		var path := []
		var sizes := []
		for j in 9:
			var s := j/8.0
			var wave := sin(PI*s)*minf(.86,minf(offset,length-offset)*.57)
			path.append(p+t*(offset+wave)+Vector3.UP*(s*5.92)+n*(.07+.13*cos(s*10+i*.63)))
			sizes.append(.32+rng.randf_range(.01,.14))
		var muscle := Color("79142c").lerp(Color("ac3641"),rng.randf())
		_tube(a,path,sizes,muscle,false,8)
		if i%2==1:
			var fiber := []
			for v in path:
				fiber.append(v+n*.34+t*.1)
			_tube(a,fiber,[.04,.07,.07,.06,.04,.05,.07,.06,.05],Color("c25c58"),false,5)
	var base := p+n*.53
	var trunk := []
	for i in 9:
		var u := float(i)/8
		var v := base+t*(length*(.45+.16*sin(8*u)))+Vector3.UP*(5.72-5.64*u)
		trunk.append(v)
		if i in [1,3,5,6]:
			for side in [-1,1]:
				var w: Vector3 = t*side
				var segment := [v,v+w*.54+Vector3.DOWN*.43,v+w*1.05+Vector3.DOWN*.48,v+w*1.48+Vector3.DOWN]
				_artery(a,segment,.098,n)
				var fork: Vector3 = segment[2]
				_artery(a,[fork,fork+w*.37+Vector3.UP*.2,fork+w*.65+Vector3.UP*.52],.055,n)
	_artery(a,trunk,.213,n)

static func _basalt(a,p: Vector3,t: Vector3,n: Vector3,length: float,rng: RandomNumberGenerator):
	var count := ceili(length/.64)
	for i in count:
		var v := p+t*(length*(i+.5)/count)
		var h := rng.randf_range(1.05,4.7)
		var color := Color("27202a").lerp(Color("524353"),rng.randf())
		var lean := t*rng.randf_range(-.18,.18)
		var mid := v+n*.09+Vector3.UP*h+lean
		_tube(a,[v,mid-Vector3.UP*.29,mid],[.52,.47,.31],color,false,6)
		_tube(a,[v+Vector3.UP*6,mid+Vector3.UP*.29,mid+Vector3.UP*.12],[.51,.44,.28],color.darkened(.24),false,6)
		_tube(a,[mid-Vector3.UP*.22,mid+Vector3.UP*.31],[.356,.34],Color("fc4d0e"),true,6)
		if i%4==1:
			var path := []
			for j in 10:
				path.append(v+n*.48+Vector3.UP*(j*.62)+t*(.13*sin(j*1.8+i)))
			_tube(a,path,[.24,.18,.19,.16,.12,.17,.14,.19,.21,.08],Color("d93102"),true,6)
			var core := []
			for pt in path:
				core.append(pt+n*.134)
			_tube(a,core,[.112,.079,.081,.05,.03,.046,.045,.076,.094,.025],Color("ffb21f"),true,5)
			var stream: Array = [path[0]]
			for j in 6:
				stream.append(v+n*(.86+j*.54)+Vector3.UP*.015+t*rng.randf_range(-.34,.34))
			_tube(a,stream,[.13,.098,.067,.041,.046,.03,.009],Color("ff5904"),true,5)

static func _depths(a,id: int,heart: bool) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1327+id*497
	var pillars := []
	a.stone.begin(Mesh.PRIMITIVE_TRIANGLES)
	a.glow.begin(Mesh.PRIMITIVE_TRIANGLES)
	for d in [Vector3.LEFT,Vector3.RIGHT,Vector3.FORWARD,Vector3.BACK]:
		var origin: Vector3 = d*(5.98 if d.z else 9.98)
		var length := 8.04 if d.z else 4.04
		for side in [-1,1]:
			var tangent: Vector3 = d.cross(Vector3.UP)*side
			var start := origin+tangent*1.96
			if heart:
				_tissue(a,start,tangent,-d,length,rng)
			else:
				_basalt(a,start,tangent,-d,length,rng)
			var jaw: Vector3 = start-d*.51
			if heart:
				_tube(a,[jaw,jaw+Vector3.UP*2.7,jaw+Vector3.UP*3.48-tangent*.48,origin-d*.55+tangent*.55+Vector3.UP*3.92,origin-d*.52+Vector3.UP*3.8],[.27,.28,.24,.19,.11],Color("f2bb93"),false,9)
			else:
				_tube(a,[jaw,jaw+Vector3.UP*2.7,jaw+Vector3.UP*4.05-tangent*.35],[.37,.32,.073],Color("392735"),false,6)
		for j in range(-4,5):
			var crown: Vector3 = origin-d*.17+d.cross(Vector3.UP)*j*.44+Vector3.UP*6
			var end := crown+Vector3.DOWN*(2.33+.13*absf(j))
			if heart:
				_tube(a,[crown,end+Vector3.UP*.2,end],[.41,.4,.24],Color("922337"))
			else:
				_tube(a,[crown,end+Vector3.UP*.46,end+Vector3.DOWN*rng.randf_range(.1,.64)],[.48,.33,.02],Color("35242c"),false,6)
	# Ceiling and matching terrain. Keep the floor within the original plane
	# so pickups and the existing splatter decals remain visible.
	for i in range(-10,10):
		var roof := Vector3(i+.5,5.86,0)
		var c := Color("81142e") if heart else Color("362335")
		_tube(a,[roof+Vector3.FORWARD*6,roof+Vector3.FORWARD*3,roof,roof+Vector3.BACK*3,roof+Vector3.BACK*6],[.76,.66,.72,.69,.76],c.darkened(rng.randf()*.27),false,7)
		if not heart:
			for j in 6:
				var p := roof+Vector3.BACK*rng.randf_range(-5.4,5.4)
				_tube(a,[p,p+Vector3.DOWN*.92,p+Vector3.DOWN*rng.randf_range(1.1,2.65)+Vector3.RIGHT*.21],[.54,.35,.024],Color("2d202c"),false,5)
	for z in [-2.6,2.6]:
		if (id==1 and z>0) or (id==3 and z<0):
			continue
		var x: float = [5.15,5.75,6.65,4.7,5.3,6.75][id]
		for s in [-1,1]:
			var p := Vector3(s*x,0,z)
			pillars.append(p)
			if heart:
				_tube(a,[p,p+Vector3.UP*.57,p+Vector3.UP*2.43,p+Vector3.UP*3.5,p+Vector3.UP*5.63],[.82,.59,.56,.67,1.05],Color("7e1828"),false,10)
				for k in 8:
					var v: Vector3 = a._rad(k*PI*.25)
					_artery(a,[p+v*.83,p+v*.57+Vector3.UP,p+v*.55+Vector3.UP*2.45,p+v*.66+Vector3.UP*3.5,p+v*1.2+Vector3.UP*5.29],.106,v)
				_tube(a,[p+Vector3.UP*1.6,p+Vector3.UP*2.9,p+Vector3.UP*3.65+Vector3.LEFT*s*.65,p+Vector3.UP*4.2+Vector3.LEFT*s*x*.53,Vector3(.1*s,4.73,z)],[.48,.46,.36,.25,.13],Color("e9b18b"),false,10)
			else:
				for k in 7:
					var off: Vector3 = a._rad(k*PI/3)*(.47 if k<6 else 0)
					var v: Vector3 = p+off
					var split := v+Vector3.UP*rng.randf_range(1.28,3.8)
					var color := Color("57404a").darkened(rng.randf()*.45)
					_tube(a,[v,split-Vector3.UP*.15,split],[.35,.31,.236],color,false,6)
					_tube(a,[split,split+Vector3.UP*.12],[.246,.235],Color("ff730e"),true,6)
					_tube(a,[split+Vector3.UP*.12,v+Vector3.UP*3.98,v+off+Vector3.UP*5.9],[.263,.34,.64],color,false,6)
	if heart:
		for j in range(-4,5):
			var p := Vector3(0,4.99,j*1.29)
			for side in [-1,1]:
				var out: Vector3 = Vector3.RIGHT*side
				_tube(a,[p,p+out*3+Vector3.DOWN*.11,p+out*6.93+Vector3.DOWN*.57,p+out*8.92+Vector3.DOWN*1.34,p+out*9.39+Vector3.DOWN*2.15],[.235,.218,.193,.163,.068],Color("d89c7a"),false,8)
			_tube(a,[p+Vector3.FORWARD*.65,p,p+Vector3.BACK*.65],[.38,.52,.38],Color("c78569"),false,9)
			for side in [-1,1]:
				var edge := Vector3(9.26*side,.028,j*1.29)
				_artery(a,[edge,edge+Vector3.LEFT*side*1.45+Vector3.FORWARD*.42,edge+Vector3.LEFT*side*2.85,edge+Vector3.LEFT*side*4.23+Vector3.BACK*.81],.084,Vector3.UP)
	a._finish(a)
	var mesh: MeshInstance3D = a.get_child(-1)
	var mat: StandardMaterial3D = mesh.mesh.surface_get_material(0)
	var beat: Tween = a.create_tween().set_loops()
	beat.tween_property(mat,"albedo_color",Color(1.38,1.21,1.05),.13 if heart else .61)
	beat.tween_property(mat,"albedo_color",Color(.57,.48,.56),.55 if heart else .88)
	beat.tween_interval(.19)
	return pillars



static func barriers(arena, index: int, layer: int, variant: int) -> Array:
	var result := []
	arena.stone.begin(Mesh.PRIMITIVE_TRIANGLES)
	arena.glow.begin(Mesh.PRIMITIVE_TRIANGLES)
	var picks := [Vector2(3.75,4.16),Vector2(-8.14,-3.89),Vector2(-3.75,4.16),Vector2(8.14,-3.89),Vector2(-3.75,-4.16),Vector2(8.14,3.89),Vector2(3.75,-4.16),Vector2(-8.14,3.89)]
	var n := posmod(index*3+variant+layer,8)
	for i in 2+posmod(variant+index,4):
		var spot: Vector2 = picks[(n+i)%8]
		var p := Vector3(spot.x,0,spot.y)
		var h := .81+.22*posmod(n+i,4)
		var wood := Color("75452c")
		if layer==3:
			for k in 6:
				var ray: Vector3 = arena._rad(k*TAU/6)
				var v := p+ray*.39
				_tube(arena,[v,v+Vector3.UP*h*.48,p+ray*.19+Vector3.UP*h*.88,p+Vector3.UP*h],[.284,.345,.216,.043],Color("992538").darkened((k%2)*.34))
				_artery(arena,[v+ray*.28,v+ray*.33+Vector3.UP*h*.45,p+ray*.36+Vector3.UP*h*.86],.055,ray)
		elif layer==2:
			for k in 6:
				var ray: Vector3 = arena._rad(k*TAU/6)
				var v := p+ray*.394
				_tube(arena,[v,v+Vector3.UP*h*.46,v+Vector3.UP*h*(.91-.17*(k%3))],[.28,.25,.02],Color("53334c"),false,5)
			_tube(arena,[p,p+Vector3.UP*h*.69,p+Vector3.UP*h],[.422,.286,.018],Color("ff6c14"),true,6)
		elif layer==4 and i%2==0:
			arena._block(p,1.11,h-.12,.932,wood)
			arena._block(p+Vector3.UP*(h-.12),1.25,.12,1,wood.lightened(.11))
			for j in 3:
				for side in [-1,1]:
					var v := p+Vector3(0,j*(h-.12)/3+.045,.479*side)
					arena._block(v,1,(h-.12)/3-.06,.06,wood.darkened(.22))
					arena._block(v+Vector3(0,.085,.062*side),.133,.06,.085,GILT)
		elif layer==4 or (layer==5 and i%2==1):
			arena._block(p,1.08,h,1.08,wood.darkened(.33))
			for k in range(-2,3):
				for side in [-1,1]:
					arena._block(p+Vector3(.208*k,0,.54*side),.194,h,.065,wood)
					arena._block(p+Vector3(.54*side,0,.208*k),.065,h,.194,wood)
			for y in [.08,h-.176]:
				arena._block(p+Vector3.UP*y,1.17,.094,1.17,IRON)
		else:
			var rows := ceili(h/.38)
			for j in rows:
				for side in [-1,1]:
					var offset := Vector3(.303*side,j*h/rows,0)
					var angle := j*PI*.5
					arena._block(p+offset.rotated(Vector3.UP,angle),.59,h/rows-.012,1.12,ASH.darkened(.114*(j%3)),.078,angle)
		result.append(Vector3(p.x,h,p.z))
	# Jumpable cover keeps its gameplay height, independent of vault height.
	var cover := Node3D.new()
	arena.add_child(cover)
	cover.scale.y = 1.0/arena.scale.y
	arena._finish(cover,layer==2 or layer==3)
	return result
