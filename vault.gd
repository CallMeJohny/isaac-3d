extends RefCounted

# Architectural meshes share the dungeon's stone and luminous glass batches.
const IRON := Color("281f27")
const GILT := Color("b07846")
const ASH := Color("62535a")
const PALETTES := [
	["e43b49","ffb445"], ["3a86f6","82faff"], ["f59231","ffe6a0"],
	["7635bc","ef90ff"], ["008478","b4ff95"], ["bd1027","ff5406"]
]

static func build(arena: Node3D, index: int) -> Array:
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
			for i in range(-2,3):
				arena._block(pos+Vector3(0,-1.62,i*.48),.19,2.91-absf(i)*.45,.21,IRON)
				arena._gem(pos+Vector3(0,1.29-absf(i)*.45,i*.48),.13,.37,gold)
		var xx: float = [5.15,5.75,6.65,4.7,5.3,6.75][id]*side
		_arch(arena,Vector3(xx,3.23,0),Vector3.BACK,2.56,2.02,.29,.4)
		arena._chain(Vector3(xx,4.13,-2.61),Vector3.BACK*5.22,29)
		if id in [1,3,5]:
			for z in [-3.95,0,3.95]:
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

