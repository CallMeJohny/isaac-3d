extends RefCounted

const M = preload("models.gd")
const COAL := "221724"
const SLATE := "49394c"
const BRASS := "c57a38"
const IRON := "827881"
const HOT := "ff470c"
const FIRE := "ffb527"
const SALT := "b6fcff"
const BLUE := "43a4dc"
const VIOLET := "7855cc"

class Motion extends Node3D:
	var t := 0.0
	var limbs := []
	var orbit: Node3D
	var tool: Node3D
	var tail: Node3D
	func _ready():
		t = float(get_instance_id()%513)
	func _process(delta):
		t += delta*4.8
		position.y = sin(t)*(.113 if orbit else .028)
		rotation.z = .034*cos(t)
		for j in limbs.size():
			limbs[j].rotation.x = (.37 if j%2==0 else -.37)*sin(t*1.76)
		if is_instance_valid(orbit):
			orbit.rotation.y = .27*sin(t*.71)
			orbit.rotation.z = t*.29
		if is_instance_valid(tool):
			tool.rotation.x = .33*sin(t)+.24
		if is_instance_valid(tail):
			tail.rotation.y = sin(t)*.43

static func build(kind: String) -> Node3D:
	var root := Node3D.new()
	var body := Motion.new()
	root.add_child(body)
	match kind:
		"shard": _shard(body)
		"prism": _prism(body)
		"miner": _prospector(body)
		"cinder": _cinder(body)
		"kiln": _kiln(body)
		"salamander": _salamander(body)
	_flush()
	return root


# Sections are swept through a moving local frame. Materials are shared and
# surfaces are grouped by joint, so small rivets don't each need a draw call.
const TEAL = "245157"
const CLOTH = "16353f"
const COPPER = "b26839"
const RIM = "f5b560"
const HEM = "37232b"
const BLACK = "140f1b"
const PERI = "594391"
const OPAL = "74cddd"
const WAX = "e8c794"
const U = Vector3.UP
const R = Vector3.RIGHT
const F = Vector3.BACK
static var _batches := {}
static var _mats := {}

static func _flush():
	for joint in _batches:
		for finish in _batches[joint]:
			var st: SurfaceTool = _batches[joint][finish]
			if not _mats.has(finish):
				var m := StandardMaterial3D.new()
				m.vertex_color_use_as_albedo = true
				m.vertex_color_is_srgb = true
				m.cull_mode = BaseMaterial3D.CULL_DISABLED
				m.roughness = [.87,.32,.5,.21][finish]
				m.metallic = [0,.48,0,.18][finish]
				if finish==2:
					m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				_mats[finish] = m
			st.set_material(_mats[finish])
			var part := MeshInstance3D.new()
			part.mesh = st.commit()
			joint.add_child(part)
	_batches.clear()

static func _face(st: SurfaceTool, a: Vector3,b: Vector3,c: Vector3,col: Color):
	st.set_color(col)
	st.set_normal((c-a).cross(b-a).normalized())
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)

static func _form(joint, color: String, path: Array, widths: Array, finish := 0, sides := 9, ratio := 1.0):
	if not _batches.has(joint):
		_batches[joint] = {}
	if not _batches[joint].has(finish):
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		_batches[joint][finish] = tool
	var st: SurfaceTool = _batches[joint][finish]
	var last := []
	var axis := R
	var base := Color(color)
	for i in path.size():
		var p: Vector3 = path[i]
		var normal: Vector3 = (path[mini(i+1,path.size()-1)]-path[maxi(i-1,0)]).normalized()
		if absf(axis.dot(normal))>.97:
			axis = U if absf(normal.y)<.8 else F
		axis = axis.slide(normal).normalized()
		var second := axis.cross(normal)*ratio
		var ring := []
		for j in sides:
			var t := TAU*(j+.5)/sides
			ring.append(p+(axis*cos(t)+second*sin(t))*widths[i])
		for j in sides:
			var c := base.darkened(.05*((j*7+i)%3))
			if i==0:
				_face(st,p,ring[j],ring[j-1],c)
			else:
				_face(st,last[j-1],ring[j],ring[j-1],c)
				_face(st,last[j-1],last[j],ring[j],c)
			if i==path.size()-1:
				_face(st,p,ring[j-1],ring[j],c)
		last = ring

static func _rod(b,c,p,q,r,finish := 1):
	_form(b,c,[p,q],[r,r],finish,7)

static func _salt(b,p: Vector3,q: Vector3,w: float,base := BLUE,tip := SALT):
	var mid := p.lerp(q,.69)
	_form(b,base,[p,p.lerp(q,.22),mid],[w*.67,w,w*.81],3,5)
	_form(b,tip,[mid,q],[w*.813,.003],2,5)
	_rod(b,tip,p.lerp(q,.26),p.lerp(q,.29),w,2)

static func _boots(b,height: float,width: float,z: float,c: String):
	for s in [-1,1]:
		var limb := M.pivot(b,s*width,height,z)
		b.limbs.append(limb)
		var ankle := U*(.135-height)
		_form(limb,c,[Vector3.ZERO,ankle*.61+F*.042,ankle],[.156,.128,.09])
		_form(limb,HEM,[ankle-U*.09,ankle,ankle+U*.129],[.158,.172,.12],0,9,1.19)
		_form(limb,BLACK,[ankle-U*.119+F*.079,ankle-U*.044+F*.079,ankle+U*.046+F*.057],[.173,.185,.155],0,9,1.51)
		_rod(limb,COPPER,ankle+U*.082,ankle+U*.123,.148)

static func _prospector(b):
	_boots(b,.59,.19,-.02,CLOTH)
	# Heavy pleated coat, high folded collar and an off-center belt.
	_form(b,TEAL,[U*.389,U*.502,U*.74,U*1.08-F*.052,U*1.274-F*.12,U*1.36-F*.076],[.472,.485,.368,.47,.44,.29],0,13,.83)
	_form(b,HEM,[U*.441,U*.497],[.491,.49],0,13,.84)
	_form(b,"66372b",[U*.71,U*.835],[.421,.432],0,12,.84)
	_form(b,"953f29",[U*1.14,U*1.225,U*1.382],[.41,.462,.372],0,12,.97)
	for i in range(-2,3):
		_rod(b,RIM,Vector3(.108*i,.783,.36-.017*absi(i)),Vector3(.108*i,.759,.359-.017*absi(i)),.022)
	_form(b,HEM,[Vector3(-.311,1.307,.109),Vector3(-.165,1.04,.341),Vector3(.232,.804,.319)],[.078,.078,.073],0,6,.47)
	M.box(b,COPPER,.174,.724,.357,.199,.166,.057)
	M.box(b,HEM,.174,.724,.39,.144,.101,.017)
	# A battered deep hood, headlamp, narrow visor and a corrugated breather.
	var head := M.pivot(b,-.038,1.437,.225)
	head.rotation.z = -.123
	_form(head,BLACK,[-U*.21,-U*.118,U*.144,U*.246],[.204,.302,.323,.187],0,11,1.034)
	_form(head,"805436",[U*.048,U*.168,U*.294,U*.337],[.365,.355,.247,.097],1,12)
	_form(head,COPPER,[U*.04+F*.019,U*.081+F*.022],[.428,.412],1,13,1.049)
	_rod(head,IRON,Vector3(-.146,.174,.248),Vector3(-.146,.174,.39),.104)
	_rod(head,"ffdd8a",Vector3(-.146,.174,.385),Vector3(-.146,.174,.399),.082,2)
	for s in [-1,1]:
		_rod(head,"fcaa32",Vector3(s*.056,-.043,.317),Vector3(s*.216,.009,.256),.023,2)
		_rod(head,BRASS,Vector3(s*.054,.008,.328),Vector3(s*.242,.054,.241),.034)
	_form(head,SLATE,[Vector3(0,-.112,.216),Vector3(0,-.156,.362),Vector3(0,-.191,.452)],[.164,.158,.102],1,8)
	for i in 4:
		_rod(head,BLACK,Vector3(-.089,-.238+i*.033,.456),Vector3(.089,-.238+i*.033,.456),.012)
	var hose := [Vector3(.089,1.279,.555),Vector3(.263,1.196,.531),Vector3(.345,.91,.449),Vector3(.479,.815,.299),Vector3(.559,.951,.024)]
	_form(b,BLACK,hose,[.049,.056,.055,.054,.058],0)
	for i in range(1,4):
		_rod(b,BRASS,hose[i],hose[i].lerp(hose[i+1],.18),.061)
	for side in [-1,1]:
		var hand := Vector3(side*.54,.715,.371)
		_form(b,CLOTH,[Vector3(side*.346,1.187,.013),Vector3(side*.51,1.036,.022),Vector3(side*.57,.858,.138),hand],[.173,.195,.163,.119])
		_form(b,HEM,[hand-U*.116,hand,hand+U*.116],[.087,.153,.102])
		for j in 3:
			_rod(b,"986241",hand+F*.109+U*(.05-j*.056)-R*.073,hand+F*.117+U*(.05-j*.056)+R*.07,.029,0)
	# A broken lode has grown through the right pauldron.
	for i in 6:
		var v := Vector3(.419+i*.037,1.158,.092-i*.052)
		_salt(b,v,v+Vector3(.067+i*.069,[.32,.58,.77,.49,.43,.19][i],-.096),.101,["3387a3","486d97","608ba7"][i%3],SALT)
	var tool := M.pivot(b,-.551,.743,.395)
	b.tool = tool
	tool.rotation.z = .194
	_rod(tool,"74412b",-U*.38,U*.722,.054,0)
	for j in 4:
		_rod(tool,WAX,U*(.167+j*.067),U*(.201+j*.067),.059,0)
	var top := U*.635
	_form(tool,IRON,[top-R*.445-U*.181,top-R*.231-U*.031,top,top+R*.218,top+R*.441-U*.093],[.006,.068,.096,.065,.037],1,7)
	_rod(tool,BRASS,top-U*.099,top+U*.082,.118)
	_salt(tool,top+R*.268,top+R*.537-U*.163,.064)

static func _prism(b):
	# A broken astrolabe. Nested geode walls embrace a free-spinning core.
	var shell := M.pivot(b,0,1.052,0)
	shell.rotation.z = -.309
	for side in [-1,1]:
		var seam := []
		var outer := []
		var widths := []
		for i in 12:
			var t := -.99+i*.205
			var p := Vector3(side*.499*cos(t),.697*sin(t),-.061+.068*sin(t*3))
			seam.append(p)
			outer.append(p+R*side*.108+F*.137)
			widths.append(.028+.131*sin(PI*i/11))
			if i%2==0:
				var tip := p+Vector3(.247*side*cos(t),.416*sin(t),-.064)
				_salt(shell,p,tip,.11,"553c85","a18de5")
		_form(shell,"212942",seam,widths,1,7,1.46)
		_form(shell,COPPER,outer,[.009,.019,.027,.029,.03,.044,.052,.054,.048,.042,.032,.009],1,7)
		for j in range(1,10):
			var p: Vector3 = seam[j]+Vector3(0,0,.133)
			_salt(shell,p,p+Vector3(-side*(.142+.067*sin(2*j)),.071*cos(j),.073),.073,PERI,OPAL)
	var ring := M.pivot(shell,0,0,0)
	b.orbit = ring
	for k in 3:
		var line := []
		var radii := []
		for i in 14:
			var angle := k*TAU/3+i*.126
			line.append(Vector3(cos(angle)*.772,sin(angle)*.772,.05))
			radii.append(.018)
		_form(ring,RIM,line,radii,1,6)
		_salt(ring,line[0],line[0]*1.217,.071,"a9643c","ffe8ac")
	_salt(ring,-U*.398,U*.397,.228,"2bb4bb","c8fffa")
	_form(ring,"ffbf52",[-U*.165,U*.056,U*.242],[.017,.094,.007],2,5)
	# Pendulous survey plumbs sit outside the rotating brass armature.
	for k in 3:
		var v := Vector3(-.183+k*.146,-.601+.045*k,.093)
		var end := v-U*(.267-.048*k)
		_rod(shell,RIM,v,end,.011)
		_salt(shell,end+U*.032,end-U*.099,.044,BRASS,WAX)

static func _shard(b):
	_boots(b,.389,.286,.203,SLATE)
	_boots(b,.437,.279,-.364,SLATE)
	_form(b,"3d2c49",[Vector3(0,.499,-.644),Vector3(0,.721,-.317),Vector3(0,.649,.244),Vector3(0,.527,.706),Vector3(0,.422,.934)],[.18,.591,.534,.28,.112],0,11,.83)
	for j in 4:
		for i in range(-2,3):
			var angle := i*.535+j*.08
			var ray := Vector3(sin(angle),cos(angle),-.338-j*.201)
			var p := Vector3(.316*sin(angle),.604+.264*cos(angle),.33-j*.213)
			_salt(b,p,p+ray*(.556+.157*sin(i*1.72+j*4.28)),.153,["6d558d","364666","4587a3"][j%3],["b4d7ff","c19ffd","7edfe8"][j%3])
	for s in [-1,1]:
		_rod(b,SALT,Vector3(s*.121,.656,.741),Vector3(s*.268,.738,.567),.038,2)
		_form(b,WAX,[Vector3(s*.181,.451,.72),Vector3(s*.2,.36,.91),Vector3(s*.224,.516,1.083)],[.073,.052,.004])
		_form(b,"705883",[Vector3(s*.055,.64,.82),Vector3(s*.234,.788,.618),Vector3(s*.382,.79,.361)],[.036,.084,.093])
	_rod(b,BLACK,Vector3(0,.41,.913),Vector3(0,.411,.991),.107)

static func _cinder(b):
	_boots(b,.684,.178,0,COAL)
	_form(b,COAL,[U*.476,U*.606,U*.87,U*1.283,U*1.374],[.139,.253,.194,.382,.154],0,7,.747)
	for s in [-1,1]:
		for i in 5:
			var p := Vector3(s*.029,.797+i*.104,.173+.02*i)
			_form(b,"e4380b",[p,p+Vector3(s*.147,.062,-.037),p+Vector3(s*(.19+i*.038),.114,-.216)],[.011,.029,.008],2,5)
		var wrist := Vector3(.562*s,.47,.29)
		_form(b,SLATE,[Vector3(s*.258,1.297,0),Vector3(s*.482,1.153,-.132),Vector3(s*.58,.956,-.195),wrist],[.143,.164,.079,.12],0,6)
		for j in range(-1,3):
			var p := wrist+R*j*.046
			_form(b,"9c3419",[p,p-U*.139+F*.058,p+Vector3(-.084*s,-.204,.189+.047*j)],[.041,.033,.005],0,5)
			_rod(b,FIRE,p-U*.103+F*.07,p-U*.141+F*.081,.02,2)
	_form(b,BLACK,[Vector3(0,1.302,.204),Vector3(0,1.51,.123),Vector3(.048,1.758,-.049)],[.092,.241,.179],0,7)
	for i in range(-2,3):
		var p := Vector3(.072*i,1.544,.264-absf(i)*.025)
		_form(b,"7f554a",[p-U*.196,p,p+Vector3(.134,.271-.043*i,-.202)],[.018,.056,.005],0,5)
		_rod(b,FIRE,p+F*.051,p+Vector3(.04,.068,-.017),.016,2)
	for j in 6:
		var p := Vector3(-.235-.044*j,1.25,-.033*j)
		_salt(b,p,p+Vector3(-.046*j,.693-.072*j,-.133),.081,"78161a","ff7516")

static func _kiln(b):
	_boots(b,.578,.343,0,IRON)
	_form(b,"592d30",[U*.38,U*.559,U*.877,U*1.211,U*1.394,U*1.525],[.388,.528,.621,.558,.418,.297],0,12,.791)
	for v in [[.488,.523],[1.223,.558],[1.464,.394]]:
		_rod(b,IRON,U*v[0],U*(v[0]+.087),v[1])
	var door := Vector3(0,.902,.43)
	_rod(b,COPPER,door,door+F*.119,.359)
	_rod(b,BLACK,door+F*.12,door+F*.139,.317)
	_rod(b,HOT,door+F*.14,door+F*.158,.277,2)
	for i in range(-3,4):
		var p := door+R*i*.076+F*.169
		_rod(b,COAL,p-U*.205,p+U*.205,.024)
		_rod(b,FIRE,p-U*.147-F*.009,p+U*(.101+.077*sin(i*4.13))-F*.009,.019,2)
	for i in 12:
		var v := door+Vector3(.334*cos(TAU*i/12),.334*sin(TAU*i/12),.12)
		_rod(b,RIM,v,v+F*.021,.018)
	for s in [-1,1]:
		var p := Vector3(.504*s,1.152,-.024)
		_form(b,IRON,[p,p+R*s*.221-U*.127,p+R*s*.199-U*.407+F*.258],[.138,.108,.16],1,8)
		for i in 3:
			var v := p+Vector3(s*(.141+.061*i),-.435,.263)
			_form(b,COAL,[v,v+F*.14-U*.092,v+F*.219],[.042,.035,.005],1)
	for i in 3:
		var p := Vector3(-.291+.22*i,1.329,-.148)
		var end := p+Vector3(-.196,.58-i*.144,-.071)
		_form(b,COAL,[p,p+U*.22,end],[.127,.102,.107],1,8)
		_rod(b,COPPER,end-U*.051,end,.131)
		_rod(b,HOT,end,end+U*.021,.095,2)

static func _salamander(b):
	_boots(b,.384,.353,.257,COAL)
	_boots(b,.381,.349,-.349,COAL)
	_form(b,"932d1b",[Vector3(0,.511,-.767),Vector3(0,.547,-.205),Vector3(0,.632,.316),Vector3(0,.873,.657),Vector3(0,.812,1.061)],[.19,.462,.421,.396,.275],0,11,.761)
	for i in 6:
		var v := Vector3(0,.971-.058*i,.55-i*.198)
		_form(b,COAL,[v-U*.178,v,v+Vector3(.073,.491-.044*i,-.245)],[.199,.178,.009],0,5)
		_rod(b,FIRE,v+U*.081,v+U*.143,.12,2)
	for s in [-1,1]:
		_rod(b,FIRE,Vector3(.253*s,.929,1.021),Vector3(.336*s,.943,.772),.049,2)
		for i in 4:
			var p := Vector3(s*.294,.789,.569-.063*i)
			var q := p+Vector3(s*(.433-.053*i),.024+.165*i,-.24)
			_form(b,"bf3517",[p,p.lerp(q,.51),q],[.068,.103,.005],0,5,.579)
			_rod(b,"ff9f3a",p+F*.054,q,.018,2)
		for j in 5:
			var v := Vector3(s*(.256-.021*j),.776,.991+.018*j)
			_rod(b,WAX,v,v-U*(.08+.011*j),.018)
	_rod(b,BLACK,Vector3(0,.748,.998),Vector3(0,.748,1.085),.187)
	var tail := M.pivot(b,0,.517,-.514)
	b.tail = tail
	_form(tail,COAL,[Vector3.ZERO,Vector3(.136,-.117,-.456),Vector3(.409,.091,-.709),Vector3(.534,.503,-.711),Vector3(.477,.712,-.525)],[.24,.162,.116,.088,.029])
	_salt(tail,Vector3(.526,.417,-.693),Vector3(.414,.881,-.393),.107,"be3011","ffba21")
