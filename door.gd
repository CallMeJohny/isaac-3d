extends RefCounted

# Door furniture shares the arena's two material batches. Depth faces the player.
const IRON := Color("292431")
const BRASS := Color("bd844c")
const DARK := Color("180f1b")
const COLORS := {
	"library":"8eeaff","challenge":"ff8860","duel":"ff395f",
	"secret":"86ffce", "normal":"e2d2b9", "boss":"ff5049", "gold":"ffce35", "shop":"ffac4e",
	"sacrifice":"eb3564", "locked":"c5aeff",
	"angel":"a8f4ff", "devil":"ff395f", "start":"95eac3"
}
var arena
var origin: Vector3
var right: Vector3
var inward: Vector3
var center: Vector3
var axis: Vector3
var ink: Color

func at(x: float, y: float, z: float) -> Vector3:
	return origin + right*x + Vector3.UP*y + inward*z

func box(x,y,z,w,h,d,c):
	arena._block(at(x,y,z), w if inward.z else d, h, d if inward.z else w, c, .026)

func passage():
	# All parts belong to the replaceable gate, including the distant window.
	# The first bay fits through the opening in the extra layer of wall blocks.
	var stone := Color("736477")
	var tint := Color("ffce88").lerp(ink,.35)
	box(0,-.16,-2.62,2.1,.18,5.32,IRON)
	box(0,3,-2.62,2.23,.22,5.32,IRON)
	box(0,0,-5.27,2.23,3.08,.24,stone)
	for i in 8:
		var z := -.325-i*.65
		box(0,.018,z,2.04,.063,.646,stone.darkened(.07*(i%3)))
	box(0,.083,-2.55,1.02,.022,5.12,Color("702534").lerp(ink,.23))
	for side in [-1,1]:
		box(side*.46,.105,-2.55,.034,.01,5.12,BRASS)
		box(side*1.1,0,-2.62,.24,3.08,5.32,stone.darkened(.32))
		for y in [.08,.32,2.43]:
			box(side*.973,y,-2.6,.12,.1,5.23,BRASS.darkened(.32))
		for z in [-.12,-2.47,-4.88]:
			box(side*.933,.04,z,.23,2.55,.28,stone)
			for y in [.11,.43,2.19,2.42]:
				box(side*.927,y,z,.32,.13,.36,BRASS if y==2.19 else IRON)
			for i in 3:
				box(side*(.76-.12*i),2.54+.15*i,z,.46+.24*i,.17,.29,stone.darkened(.14*i))
		for z in [-1.36,-3.69]:
			box(side*.84,1.16,z,.34,.12,.23,BRASS)
			arena._gem(at(side*.735,1.46,z),.106,.36,tint)
			box(side*.735,1.8,z,.21,.08,.23,IRON)
	# Backlit lancets and a stone sill at the far end of the arcade.
	axis = right
	center = at(0,0,-5.13)
	for i in [-1,0,1]:
		var x: float = i*.39
		var y := 2.19 if i==0 else 1.93
		polygon([Vector2(x-.145,.72),Vector2(x+.145,.72),Vector2(x+.145,y),Vector2(x,y+.28),Vector2(x-.145,y)],tint)
	box(0,.56,-5.05,1.46,.17,.34,BRASS)
	for y in [1.11,1.82]:
		box(0,y,-5.08,1.24,.043,.08,IRON)
	var lamp := OmniLight3D.new()
	arena.gate_group.add_child(lamp)
	lamp.position = at(0,1.91,-2.6)
	lamp.light_color = tint
	lamp.omni_range = 4.7*absf(inward.dot(arena.scale))
	lamp.light_energy = 2.7

func build(parent, direction: Vector3, opened: bool, icon: String):
	arena = parent
	if icon.ends_with("_hp"):
		icon = icon.trim_suffix("_hp")
		opened = false
	var keyed := icon in ["gold_lock","shop_lock"]
	if keyed:
		icon = icon.trim_suffix("_lock")
		opened = false
	inward = -direction
	right = direction.cross(Vector3.UP)
	origin = direction*(6 if direction.z else 10)
	ink = Color(COLORS.get(icon,COLORS.normal))
	var oak := Color("683926").lerp(ink,.12)
	var trim := BRASS.lerp(ink,.35)
	if opened:
		passage()
	else:
		box(0,0,.045,2.52,3.18,.08,Color("060409"))
	for j in 3:
		box(0,.01+j*.035,.57-j*.19,2.48,.04,.2,Color("50434a").darkened(j*.24))
	for side in [-1,1]:
		# The two leaves slide behind the jambs, leaving their metal edging visible.
		var gap := .87 if opened else .016
		var boards := 2 if opened else 6
		for i in boards:
			box(side*(gap+.1+i*.2),.08,.16,.198,2.94,.13,oak.darkened(.07*(i%3)))
		box(side*(gap+.045),.08,.24,.085,2.93,.085,trim)
		for y in [.29,.88,2.28,2.81]:
			box(side*(gap+.1*boards),y,.245,.2*boards,.135,.09,IRON)
			for i in range(0,boards,2):
				box(side*(gap+.125+i*.2),y+.034,.3,.065,.065,.043,BRASS)
		box(side*(gap+.19),1.18,.245,.17,.42,.09,IRON)
		box(side*(gap+.19),1.24,.317,.068,.3,.09,trim)
		for i in 7:
			box(side*1.38,i*.431,.26,.34,.426,.53,Color("625766").darkened((i%3)*.1))
		for y in [.05,.34,2.54,2.85]:
			box(side*1.38,y,.26,.43,.12,.59,trim)
		box(side*1.38,1.05,.54,.145,1.18,.12,IRON)
		arena._gem(at(side*1.38,1.62,.63),.079,.238,ink)
	box(0,2.96,.28,3.22,.28,.59,IRON)
	box(0,3.2,.3,3.34,.09,.63,trim)
	if not opened:
		box(0,1.59,.334,2.7,.22,.11,IRON)
		for side in [-1,1]:
			box(side*1.09,1.52,.403,.109,.36,.078,trim)
	# Undo room stretching on the enamel medallion and its inlaid symbol.
	axis = right * parent.scale.y / parent.scale
	center = at(0,2.88 if opened else 1.71,.78 if opened else .46)
	if keyed:
		center.y = 2.43
	oval(0,0,.71,.71,DARK)
	oval(0,0,.66,.66,ink.darkened(.24))
	oval(0,0,.61,.61,DARK)
	mark(icon)
	if keyed:
		# The room emblem stays above the crossbar, with a separate brass lock.
		center = at(0,1.21,.48)
		oval(0,0,.47,.47,DARK)
		ink = Color("ffce66")
		mark("locked")

# Coordinates in the plane of the plaque, with a small depth offset per inlay.
func polygon(points: PackedVector2Array, color: Color):
	center += inward*.002
	var indices := Geometry2D.triangulate_polygon(points)
	var vertices := PackedVector3Array()
	for p in points:
		vertices.append(center + axis*p.x + Vector3.UP*p.y)
	for i in range(0,indices.size(),3):
		arena._tri(arena.glow,vertices[indices[i]],vertices[indices[i+1]],vertices[indices[i+2]],color)

func oval(x,y,w,h,color):
	var points := PackedVector2Array()
	for i in 24:
		points.append(Vector2(x+w*cos(i*TAU/24),y+h*sin(i*TAU/24)))
	polygon(points,color)

func rect(x,y,w,h,color):
	polygon([Vector2(x,y),Vector2(x+w,y),Vector2(x+w,y+h),Vector2(x,y+h)],color)

func mark(icon: String):
	match icon:
		"boss":
			oval(0,.087,.393,.35,ink)
			rect(-.235,-.333,.47,.3,ink)
			for s in [-1,1]:
				oval(s*.161,.053,.107,.116,DARK)
				rect(s*.08-.018,-.35,.036,.13,DARK)
			polygon([Vector2(0,-.045),Vector2(.065,-.145),Vector2(-.065,-.145)],DARK)
		"library":
			for s in [-1,1]:
				rect(.2*s-.16,-.31,.32,.6,ink)
				rect(.2*s-.1,.1,.2,.04,DARK)
		"challenge","duel":
			if icon=="duel":
				oval(0,.29,.2,.17,ink)
				for s in [-1,1]:
					oval(s*.075,.3,.042,.054,DARK)
			for s in [-1,1]:
				polygon([Vector2(-.34*s,-.41),Vector2(.41*s,.26),Vector2(.36*s,.42),Vector2(-.41*s,-.28)],ink)
		"secret":
			for size in [0.43,0.28,0.11]:
				polygon([Vector2(0,size),Vector2(size,0),Vector2(0,-size),Vector2(-size,0)],DARK if size==0.28 else ink)
		"gold":
			polygon([Vector2(-.43,.22),Vector2(-.18,.04),Vector2(0,.37),Vector2(.18,.04),Vector2(.43,.22),Vector2(.32,-.17),Vector2(-.32,-.17)],ink)
			rect(-.32,-.29,.64,.078,ink)
		"shop":
			oval(0,0,.42,.42,ink)
			oval(0,0,.336,.336,DARK)
			oval(0,0,.292,.292,ink)
			rect(-.05,-.186,.1,.372,DARK)
		"sacrifice":
			oval(0,-.112,.294,.294,ink)
			polygon([Vector2(-.262,.015),Vector2(.262,.015),Vector2(0,.485)],ink)
		"locked":
			oval(0,.148,.247,.272,ink)
			oval(0,.148,.145,.17,DARK)
			rect(-.32,-.32,.64,.415,ink)
			oval(0,-.064,.078,.078,DARK)
			rect(-.044,-.23,.088,.16,DARK)
		"devil":
			polygon([Vector2(-.34,.08),Vector2(0,.18),Vector2(.34,.08),Vector2(.29,-.19),Vector2(0,-.49),Vector2(-.29,-.19)],ink)
			for s in [-1,1]:
				polygon([Vector2(s*.12,.07),Vector2(s*.29,.21),Vector2(s*.35,.43),Vector2(s*.45,.18),Vector2(s*.39,-.02),Vector2(s*.23,-.12)],ink)
				polygon([Vector2(s*.275,.04),Vector2(s*.037,-.08),Vector2(s*.115,-.19),Vector2(s*.24,-.115)],DARK)
				polygon([Vector2(s*.235,-.015),Vector2(s*.082,-.095),Vector2(s*.176,-.116)],Color("ffdb65"))
		"angel":
			oval(0,.29,.238,.116,Color("ffda64"))
			oval(0,.29,.15,.049,DARK)
			for s in [-1,1]:
				for i in 3:
					var root := Vector2(s*.045,-.065-i*.103)
					var tip := root+Vector2(s*(.48-i*.09),.22)
					polygon([root,tip,tip+Vector2(-s*.076,-.155),root+Vector2(0,-.086)],ink)
		"start":
			polygon([Vector2(-.46,0),Vector2(0,.391),Vector2(.46,0)],ink)
			rect(-.299,-.329,.598,.369,ink)
			rect(-.098,-.34,.196,.24,DARK)
		_:
			for r in [.36,.19]:
				polygon([Vector2(0,r*1.25),Vector2(r,0),Vector2(0,-r*1.25),Vector2(-r,0)],ink if r>.2 else DARK)
