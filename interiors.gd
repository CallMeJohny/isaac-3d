extends RefCounted

# A wall-local coordinate frame. Positive depth always faces into the room.
var a
var origin: Vector3
var right: Vector3
var inward: Vector3
var rng := RandomNumberGenerator.new()
var fort: bool
var accent: Color
const GOLD := Color("bd874b")
const DARK := Color("301820")
const OAK := Color("75402b")
const STEEL := Color("636775")
const IRON := Color("222434")
const BONE := Color("f5d69c")
const UP := Vector3.UP

func _at(x: float, y: float, z: float) -> Vector3:
	return origin+right*x+UP*y+inward*z

func _box(x, y, z, w, h, d, c, bevel := .026):
	a._block(_at(x,y,z),w if inward.z else d,h,d if inward.z else w,c,bevel)

func _panel(x,y,z,w,h,c,lit := false):
	var p := _at(x-w*.5,y,z)
	var q: Vector3 = p+right*w
	var batch = a.glow if lit else a.stone
	a._tri(batch,p,q,q+UP*h,c)
	a._tri(batch,p,q+UP*h,p+UP*h,c)

func _stroke(p: Vector3,q: Vector3,width: float,c: Color):
	var side := inward.cross(p.direction_to(q))*width*.5
	a._tri(a.stone,p-side,p+side,q-side,c)
	a._tri(a.stone,q+side,q-side,p+side,c)

func _moonlight(x: float, width: float):
	var moon := Color("78bdff") if fort else Color("81caff")
	var from := _at(x,3.8,.46)
	var across := right*width
	# A skewed, widening pool of light divided by the mullions. Floor trim
	# rises to .039, so lay light just above it and below pickups.
	var target := _at(x-signf(x)*.84,.041,4.78)
	var near := _at(x-signf(x)*.21,.041,1.56)
	a._halo(from-UP*1.16,across*1.29,UP*2.39,moon,.20)
	a._halo(near.lerp(target,.5),across*1.4,inward*2.64,moon,.12)
	for i in 4:
		var u := i*.25-.487
		var v := u+.224
		var p := from+across*u
		var q := from+across*v
		var b := target+across*v*1.38
		var e := target+across*u*1.38
		for point in [p,q,b,p,b,e]:
			a._ray_vertex(point,moon,.13 if point.y>1.0 else .0)
		for j in 5:
			var start := j*.2+.009
			var end := start+.182
			var c := near+across*u
			var d := near+across*v
			var l := c.lerp(e,start)
			var r := d.lerp(b,start)
			var m := d.lerp(b,end)
			var n := c.lerp(e,end)
			for point in [l,r,m,l,m,n]:
				a._ray_vertex(point,moon,.26-.03*j)

func _window(x: float):
	var w := .91 if fort else 1.86
	_moonlight(x,w)
	var frame := STEEL if fort else OAK
	_box(x,1.34,.213,w+.38,2.59,.18,frame)
	_panel(x,1.45,.31,w,2.36,Color("284e82"),true)
	for i in 6:
		_panel(x,1.46+i*.38,.314,w,.38,Color("385587").lerp(Color("92d5ec"),i*.154),true)
	for i in 12:
		a._gem(_at(x+rng.randf_range(-.39,.39)*w,rng.randf_range(1.6,3.7),.326),.016,.031,Color("cdefff"))
	for side in [-1,1]:
		_box(x+side*(w*.5+.068),1.36,.34,.147,2.58,.22,frame)
		if not fort:
			for i in 4:
				_box(x+side*(.83+i*.123),.78+.07*i,.48+.073*(i%2),.162,3.34-.07*i,.17,accent.darkened(.17*(i%2)))
			_box(x+side*1.03,1.75,.54,.51,.107,.232,GOLD)
	for y in [1.29,3.87]:
		_box(x,y,.37,w+.55,.145,.42,frame)
	for i in range(-1,2):
		_box(x+w*.25*i,1.4,.354,.047,2.49,.082,IRON)
	for i in range(1,5):
		_box(x,1.4+.49*i,.35,w,.041,.08,IRON)

func _hearth(x: float):
	for j in 7:
		for i in range(-2,3):
			if j>=4 or absi(i)==2:
				_box(x+i*.55,j*.365,.282,.543,.359,.53,Color("665257").darkened(rng.randf()*.3))
	_box(x,1.88,.34,3,.18,.72,OAK)
	_panel(x,.01,.238,1.8,1.49,Color("200f10"))
	for i in range(-3,4):
		var p := _at(x+i*.202,.36,.431)
		a._gem(p,.19,.53+rng.randf()*.45,Color("fa571a"))
		a._gem(p+inward*.107,.119,.23+rng.randf()*.35,Color("ffcf53"))
	for i in range(-4,5):
		_box(x+i*.17,.08,.61,.039,.41,.054,IRON)
	_box(x,.33,.607,1.62,.072,.054,IRON)
	a._lamp(_at(x,.61,.44))
	a._halo(_at(x,.86,.75),right*1.98,UP*1.9,Color("ff7222"),.31)

func _books(x: float):
	_box(x,.04,.16,2.77,3.5,.23,DARK)
	for side in [-1,1]:
		_box(x+side*1.32,.04,.36,.13,3.49,.41,OAK)
	for j in 6:
		_box(x,.05+j*.67,.376,2.75,.103,.45,OAK)
		if j==5:
			break
		for i in range(-6,7):
			var h := rng.randf_range(.33,.56)
			var c := Color(["702839","254642","a77542","594355","5e3926"][rng.randi()%5])
			_box(x+i*.192,.16+j*.67,.386,.175,h,.35,c)
			_panel(x+i*.192,.16+j*.67+h*.71,.566,.145,.032,GOLD)

func _portrait(x: float, y: float):
	_box(x,y,.36,1.59,1.91,.176,GOLD)
	_box(x,y+.075,.458,1.44,1.76,.054,DARK)
	_panel(x,y+.21,.496,1.22,1.48,Color("221823"))
	_panel(x,y+.23,.502,.59,.56,Color("422832"))
	_panel(x,y+.77,.505,.46,.54,Color("ad856a"))
	_panel(x,y+1.24,.511,.59,.18,Color("150d18"))
	for side in [-1,1]:
		_panel(x+.115*side,y+1.041,.513,.074,.04,Color("ffe2aa"),true)
		_stroke(_at(x,y+.37,.51),_at(x+side*.272,y+.76,.51),.049,GOLD)

func _banner(x: float):
	_box(x,4.52,.343,2.29,.129,.143,GOLD)
	_panel(x,1.37,.35,1.79,3.17,accent)
	a._tri(a.stone,_at(x-.895,1.38,.35),_at(x+.895,1.38,.35),_at(x,.64,.35),accent)
	for side in [-1,1]:
		_panel(x+side*.814,1.38,.362,.048,3.14,GOLD)
		_stroke(_at(x+side*.827,1.4,.365),_at(x,.747,.365),.048,GOLD)
		_stroke(_at(x+side*.58,2.18,.371),_at(x-side*.58,3.66,.371),.088,BONE)
		_stroke(_at(x+side*.266,2.28,.378),_at(x+side*.669,2.61,.378),.092,GOLD)
	_panel(x,2.62,.396,.61,.67,IRON)
	a._tri(a.stone,_at(x-.305,2.63,.396),_at(x+.305,2.63,.396),_at(x,2.27,.396),IRON)
	_panel(x,2.49,.402,.075,.756,GOLD)
	_panel(x,2.988,.403,.51,.075,GOLD)

func _wall(d: Vector3, id: int, wall: int):
	var extent := 10 if d.z else 6
	origin = d*(5.985 if d.z else 9.985)
	right = d.cross(UP)
	inward = -d
	for side in [-1,1]:
		var length := extent-1.6
		var middle: float = side*(1.6+length*.5)
		if fort:
			for j in 9:
				var count := (6 if d.z else 3)+j%2
				var w := length/count
				for i in count:
					_box(side*(1.6+(i+.5)*w),j*.66,.043,w-.015,.651,.233,STEEL.darkened(rng.randf()*.31),.057)
			_box(middle,4.59,.34,length,.24,.77,STEEL)
			for i in (8 if d.z else 4):
				_box(side*(2.14+i*1.035),4.83,.54,.569,.61,.427,STEEL.darkened(.15))
		else:
			var paper := Color(["69403a","4b5953","5e4054","786343","3e5261","673e42"][id])
			_box(middle,0,0,length,5.88,.18,paper)
			for i in (27 if d.z else 14):
				var u: float = side*(1.77+i*.309)
				_panel(u,1.14,.097,.115,3.64,paper.darkened(.23))
				_box(u,.04,.134,.297,1.07,.154,OAK.darkened(rng.randf()*.21))
			for y in [.07,1.08,4.77,5.14]:
				_box(middle,y,.174,length,.137,.24,DARK)
		for j in (3 if d.z else 2):
			_box(side*(1.86+j*3.92),0,.227,.36,5.86,.42,STEEL if fort else DARK)
		for i in (2 if d.z else 1):
			var x: float = side*(3.81+3.99*i)
			var theme := posmod(id+wall+i+(1 if side<0 else 0),4)
			# The study, portrait gallery and furnace hall each have a focal wall.
			if id==1 and d.z:
				theme = 1
			elif id==2 and d.x:
				theme = 3
			elif id==3 and d.z:
				theme = 2 if i==0 else 0
			elif id==4:
				theme = 0 if d.z else 1
			if fort:
				if theme%2:
					_banner(x)
				else:
					_window(x)
			else:
				match theme:
					0: _window(x)
					1: _books(x)
					2:
						_hearth(x)
						_portrait(x,2.14)
					3:
						_portrait(x,1.63)
						_box(x,.05,.334,2.38,1.04,.55,OAK)
						for k in range(-1,2):
							_box(x+k*.73,.174,.624,.665,.76,.072,DARK)
							_box(x+k*.73,.61,.685,.084,.085,.064,GOLD)
		var s: float = side*1.73
		_box(s,0,.234,.391,3.42,.51,STEEL if fort else OAK)
		_box(s,2.06,.538,.242,.207,.37,GOLD)
		a._gem(_at(s,2.385,.661),.14,.413,Color("ffb454"))
		a._gem(_at(s,2.335,.724),.098,.264,Color("fff1a7"))
		a._halo(_at(s,2.43,.83),right*.85,UP*1.13,Color("ff912f"),.29)
	_box(0,3.21,.17,3.99,.39,.61,STEEL if fort else OAK)
	_box(0,3.6,.01,3.64,2.15,.22,STEEL if fort else DARK)
	_box(0,3.7,.26,1.33,1.37,.26,GOLD)
	_panel(0,3.76,.4,1.19,1.25,accent)
	for i in range(-2,3):
		_panel(i*.184,4.021,.413,.085,.31+.137*(2-absi(i)),BONE)

func _floor(id:int):
	var rows := 12 if fort else 32
	var h := 12.0/rows
	for j in rows:
		var x := -10.0
		while x<9.999:
			var w := minf(10-x,(1.64 if fort else 3.64) * (.5 if j%2 and x==-10 else 1))
			var c := (Color("666371") if fort else Color("965c3e")).darkened(rng.randf_range(.06,.32))
			var p := Vector3(x+w*.5,-.102,(j+.5)*h-6)
			a._block(p,w-.012,.124,h-.011,c,.046 if fort else .011)
			if not fort:
				for k in 2:
					var v := p+Vector3(w*(rng.randf()-.5)*.49,.125,(rng.randf()-.5)*h*.72)
					a._block(v,w*.36,.002,.013,c.darkened(.31),.004)
			x += w
	if fort:
		for z in [-3.6,0,3.6]:
			a._ring(Vector3(0,.026,z),1.52,.078,GOLD,true)
			for k in 8:
				var p:Vector3 = a._rad(k*PI/4)*1.07+Vector3(0,.027,z)
				a._block(p,.69,.005,.076,STEEL.lightened(.23),.01,-k*PI/4)
		return
	if id in [1,3]:
		for x in [-5.0,5.0]:
			a._block(Vector3(x,.026,0),3.7,.003,8.1,GOLD)
			a._block(Vector3(x,.031,0),3.54,.003,7.94,accent)
			a._ring(Vector3(x,.037,0),1.41,.054,GOLD,true)
		return
	for i in 5:
		var w: float = [3.25,3.14,3.03,2.79,2.72][i]
		a._block(Vector3(0,.026+i*.002,0),w,.002,10.36-i*.145,[DARK,GOLD,accent,GOLD,accent.darkened(.22)][i],.01)
	for x in [-1.22,1.22]:
		for i in range(-8,9):
			a._block(Vector3(x,.037,i*.54),.146,.002,.146,GOLD,.01,PI*.25)

func build(arena, id: int, layer: int) -> Array:
	a = arena
	fort = layer==5
	rng.seed = layer*1279+id
	accent = Color(["883040","254557","385e56","572e54","254969","70192d"][id])
	a.stone.begin(Mesh.PRIMITIVE_TRIANGLES)
	a.glow.begin(Mesh.PRIMITIVE_TRIANGLES)
	_floor(id)
	var walls := [Vector3.FORWARD,Vector3.BACK,Vector3.LEFT,Vector3.RIGHT]
	for i in 4:
		_wall(walls[i],id,i)
	for j in 20:
		a._block(Vector3(j-9.5,5.69,0),.994,.23,12,IRON if fort else OAK.darkened(.31))
	var pillars := []
	var rows: Array = [[-2.6,2.6],[-2.65],[-2.7,2.7],[2.5],[-2.35,2.35],[-2.88,2.88]][id]
	for z in rows:
		var x: float = [5.43,6.17,6.78,4.92,5.73,6.4][id]
		if id in [2,4] and z>0:
			x -= 1.17
		a._block(Vector3(0,4.79,z),20,.73,.68,IRON if fort else DARK)
		for s in [-1,1]:
			var p := Vector3(x*s,0,z)
			pillars.append(p)
			a._block(p,1.31,.38,1.31,STEEL if fort else DARK,.173)
			if fort:
				for k in 8:
					a._block(p+UP*(.38+k*.566),1.082,.557,1.082,STEEL.darkened(.073*(k%3)),.178)
			else:
				a._block(p+UP*.38,.777,4.52,.777,OAK,.061)
				for k in [-1,1]:
					a._block(p+Vector3(k*.375,.36,0),.112,4.42,.855,DARK)
			for y in [.43,1.02,3.4,4.47]:
				a._block(p+UP*y,1.28 if fort else 1,.12,1.28 if fort else 1,GOLD,.084)
			for k in 4:
				a._block(p+UP*(4.15+k*.155),1.19+.338*k,.163,1.1,STEEL if fort else DARK)
			for k in [-1,1]:
				a._block(p+Vector3(0,1.93,k*.574),.276,.19,.538,IRON)
				a._gem(p+Vector3(0,2.28,k*.722),.137,.417,Color("ffa440"))
				a._gem(p+Vector3(0,2.23,k*.792),.093,.261,Color("ffed98"))
				a._halo(p+Vector3(0,2.37,k*.87),Vector3.RIGHT*.92,UP*1.35,Color("ff802e"),.33)
	# Signed row coordinates let a single mirrored shadow pair cover both sides.
	var near: Vector3 = pillars.front()
	var far: Vector3 = pillars.back()
	if a.surface:
		a.surface.set_shader_parameter("columns",Vector4(absf(near.x),near.z,absf(far.x),far.z))
	return pillars

