extends RefCounted

const Vault = preload("vault.gd")
const WALL = ["503632","434957","524450","364558","19424a","312132","4c1727","3f203c","516e7b"]
const TILE = ["624338","495260","63585a","658293","35565d","362f38","73293b","493059","9cacb9"]
const SKY = ["ffd2ac","b8d5fa","fff1d2","b9dfff","94ece6","ffa673","ff968a","f39cdf","ceffff"]
const FIRE = ["ffb05e","87bbff","ffcc74","82eaff","60eed6","ff5415","ff4054","72ebff","d3fff9"]
const IRON = Color("2c2531")
const GOLD = Color("b48250")
static var grain: ImageTexture
var a
var floor_id:int
var variant:int
var light:Color

static func texture() -> ImageTexture:
	if not grain:
		var noise := FastNoiseLite.new()
		noise.frequency = 0.051
		noise.fractal_octaves = 5
		var image := noise.get_seamless_image(256,256)
		image.generate_mipmaps()
		grain = ImageTexture.create_from_image(image)
	return grain

func build(game,lobby:bool,decorated:bool):
	a = game.architecture
	floor_id = game.depth
	variant = 2 if game.room==6 else (0 if lobby or game.here==Vector2i.ZERO else 1+game.dungeon[game.here].variant%3)
	var i := floor_id-1
	var mode: String = game.dungeon[game.here].mode if decorated else ""
	light = Color(game.ROOM_LIGHTS.get(mode,FIRE[i]))
	a.surface = ShaderMaterial.new()
	a.surface.shader = preload("masonry.gdshader")
	a.surface.set_shader_parameter("grain",texture())
	a.surface.set_shader_parameter("depth_id",floor_id if not decorated else 0)
	a.surface.set_shader_parameter("mineral",light)
	var turned:bool = game.dims.z>game.dims.x
	a.rotation.y = PI*0.5 if turned else 0.0
	a.scale = Vector3.ONE*(game.dims.z*0.6 if turned else game.dims.x)
	a.rng.seed = 733*floor_id+variant
	a._lighting()
	var environment:Environment = a.get_child(0).environment
	environment.ambient_light_color = Color(SKY[i]).lerp(Color("acbbef"),0.55)
	environment.ambient_light_energy = 0.36 if floor_id<=2 or decorated else 0.46
	environment.fog_enabled = true
	environment.fog_light_color = Color(SKY[i]).darkened(0.69)
	environment.fog_density = 0.009 if floor_id!=5 else 0.018
	environment.fog_sky_affect = 0.0
	a.get_child(1).light_energy = 0.40 if floor_id<=2 else 0.45
	a.get_child(1).shadow_enabled = false
	a.motes.mesh.material.albedo_color = light
	a.stone.begin(Mesh.PRIMITIVE_TRIANGLES)
	a.glow.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stone := Color(WALL[i]) if not decorated else Color("252134").lerp(light,.12)
	var paving := Color(TILE[i]) if not decorated else Color("383349").lerp(light,.105)
	a._block(Vector3(0,-0.36,0),20,0.28,12,IRON)
	if decorated or floor_id>2:
		var rows := 12 if floor_id!=4 else 20
		for row in rows:
			var width := 1.25 if floor_id!=4 else 2.0
			var x := -10.0
			while x<9.99:
				var span := minf(10-x,width*(0.5 if row%2 and x==-10 else 1.0))
				var p := Vector3(x+span/2,-0.14,(row+0.5)*12/rows-6)
				a._block(p,span-0.007,0.14,12.0/rows-0.007,paving.darkened(a.rng.randf()*0.22),0.025)
				x += span
	# Frame the replaceable gates with a lintel and two continuous wall bays.
	for d in [Vector3.LEFT,Vector3.RIGHT,Vector3.FORWARD,Vector3.BACK]:
		var origin:Vector3 = d*(6.26 if d.z else 10.26)
		var axis:Vector3 = d.cross(Vector3.UP)
		var span := 9.0 if d.z else 5.0
		for side in [-1,1]:
			var p:Vector3 = origin+axis*side*(1+span/2)
			a._block(p,span if d.z else 0.5,6.6,0.5 if d.z else span,stone)
		a._block(origin+Vector3.UP*3,2.1 if d.z else 0.5,3.6,0.5 if d.z else 2.1,stone)
		if decorated or floor_id in [3,4,5]:
			for side in [-1,1]:
				for j in (5 if d.z else 3):
					var p:Vector3 = origin+axis*side*(2.25+j*1.77)-d*0.32
					a._block(p,0.29,6,0.29,stone.lightened(0.08))
					for y in [0.2,3.2,5.25]:
						a._block(p+Vector3.UP*y,0.42,0.18,0.42,GOLD)
	a._block(Vector3(0,6.2,0),21,0.35,13,stone.darkened(0.6))
	if not decorated:
		match floor_id:
			1: _house()
			2: _keep()
			3: _crypt()
			4: _mine()
			5: _belfry()
			6: _forge()
			7: _spine()
			8: preload("dream.gd").cortex(self)
			9: preload("dream.gd").ward(self,environment)
		if not lobby and game.dungeon[game.here].has("formation"):
			_wings(game,stone)
	else:
		_sanctuary(mode,stone,game.dungeon[game.here].has("pattern"))
		for z in [-3.35,3.35]:
			Vault._arch(a,Vector3(0,3.78,z),Vector3.RIGHT,6.65,2.04,0.35,0.54)
	a._finish(a,a.has_glass)

# Close selected corner bays with full-height buttresses. These change the
# playable footprint while respecting the four original door sockets.
func _wings(game,stone:Color):
	var cell = game.dungeon[game.here]
	var mask:int = [0,1,3, 0,9,0, 0,15,12, 6,0,2, 0,9,0, 0,10,0][cell.formation]
	if not mask:
		return
	var trim := GOLD.lerp(light,.25)
	for i in 4:
		if (mask & (1<<i))==0:
			continue
		var sx := -1 if (i & 1)==(cell.variant & 1) else 1
		var sz := -1 if (i & 2)==(cell.variant & 2) else 1
		var deep:bool = cell.formation in [7,13]
		var w := 5.2 if deep else 4.65
		var d := 3.48 if deep else 3.26
		var center := Vector3((10-w*.5)*sx,0,(6-d*.5)*sz)
		var corner := Vector3((10-w)*sx,0,(6-d)*sz)
		# Bake the pilaster and masonry into the existing room mesh.
		a._block(center,w,6.1,d,stone.darkened(.16),.18)
		for y in [0.0,3.55,5.63]:
			a._block(center+Vector3.UP*y,w+.18,.26,d+.18,IRON,.15)
			a._block(center+Vector3.UP*(y+.245),w+.21,.043,d+.21,trim,.13)
		a._block(corner,.4,5.78,.4,IRON,.09)
		for y in [.18,.47,3.38,3.65,5.42]:
			a._block(corner+Vector3.UP*y,.56,.14,.56,trim,.1)
		for face in [Vector3(-sx,0,0),Vector3(0,0,-sz)]:
			var side:Vector3 = Vector3(0,0,sz) if face.x else Vector3(sx,0,0)
			var span:float = d if face.x else w
			var p:Vector3 = corner+side*(span*.5)+face*.04
			var border := span*.60
			a._block(p+Vector3.UP*.43,.08 if face.x else border,2.93,border if face.x else .08,IRON)
			for s in [-1,1]:
				a._block(p+Vector3.UP*.42+side*s*(border*.5),.14,2.96,.14,trim)
			a._gem(p+face*.117+Vector3.UP*2.08,.24,.68,trim,false)
			a._gem(p+face*.245+Vector3.UP*2.08,.13,.44,light)
			a._halo(p+face*.39+Vector3.UP*2.08,side*1.14,Vector3.UP*2.1,light,.28)
			a.has_glass = true
		var size:Vector3 = (a.transform.basis*Vector3(w+.16,6.0,d+.16)).abs()
		var mid:Vector3 = a.transform.basis*(center+Vector3.UP*3)
		game.features.barriers.append(AABB(mid-size*.5,size))

func tube(path:Array,radii:Array,c:Color,lit:=false,sides:=7):
	Vault._tube(a,path,radii,c,lit,sides)
	if lit:
		a.has_glass = true

func _sanctuary(mode: String, stone: Color, circuit: bool):
	a.has_glass = true
	var trim := GOLD.lerp(light,.25)
	for d in [Vector3.LEFT,Vector3.RIGHT,Vector3.FORWARD,Vector3.BACK]:
		var axis: Vector3 = d.cross(Vector3.UP)
		var center: Vector3 = d*(5.83 if d.z else 9.83)
		var span := 8.66 if d.z else 4.66
		for side in [-1,1]:
			var p: Vector3 = center+axis*side*(1.32+span*.5)
			for y in [.02,5.04]:
				a._block(p+Vector3.UP*y,span if d.z else .32,.21,.32 if d.z else span,IRON)
			for x in ([1.76,7.53] if d.z else [1.76]):
				var torch: Vector3 = center+axis*side*x-d*.22+Vector3.UP*2.35
				a._block(torch-Vector3.UP*.43,.36,.19,.36,trim,.08,PI*.25)
				var brace := torch-Vector3.UP*.35
				tube([brace,brace+d*.44-Vector3.UP*.41],[.089,.145],IRON,false,5)
				a._gem(torch,.164,.49,light)
				a._gem(torch-d*.096,.113,.33,light.lightened(.61))
				a._halo(torch-d*.17,axis*1.1,Vector3.UP*1.64,light,.33)
				a._halo(torch-Vector3.UP*2.34-d*.34,axis*1.14,d*1.56,light,.11)
			if mode=="Challenge Room":
				_standard(center+axis*side*4.05-d*.27,axis,-d)
		# A foil-edged keystone crowns each exit.
		var top := center+Vector3.UP*4.27
		a._gem(top,.48,.74,trim,false)
		a._gem(top-d*.17,.37,.59,IRON,false)
		a._gem(top-d*.38,.17,.34,light)
		a._halo(top-d*.52,axis*.67,Vector3.UP*.92,light,.22)
	if circuit or mode=="Angel Room":
		return
	a.surface.set_shader_parameter("columns",Vector4(6.65,-3.35,6.65,3.35))
	# Other shrines already supply their own columns. These four match
	# the fixed obstacles under the arch springers in the remaining halls.
	if mode not in ["Library","Challenge Room","Secret Room"]:
		return
	for x in [-6.65,6.65]:
		for z in [-3.35,3.35]:
			var foot := Vector3(x,0,z)
			a._block(foot,.90,5.4,.90,stone,.21)
			for y in [.0,.41,3.59,3.96,5.18]:
				var w := 1.28 if y==.0 or y==3.96 else 1.12
				a._block(foot+Vector3.UP*y,w,.27,w,IRON,.17)
				a._block(foot+Vector3.UP*(y+.17),w+.035,.062,w+.035,trim,.17)
			for d in [Vector3.LEFT,Vector3.RIGHT,Vector3.FORWARD,Vector3.BACK]:
				var jewel: Vector3 = foot+d*.48+Vector3.UP*2.12
				a._gem(jewel,.21,.53,trim,false)
				a._gem(jewel+d*.1,.15,.37,light)
				a._halo(jewel+d*.24,d.cross(Vector3.UP)*.42,Vector3.UP,light,.18)

func _standard(p: Vector3, right: Vector3, inward: Vector3):
	# Swallowtail pennants with paired blades over the challenge arena.
	var cloth := Color("79162a")
	var up := Vector3.UP
	var apex := p+up*4.74
	a._block(apex,2.77 if right.x else .14,.13,.14 if right.x else 2.77,GOLD)
	for side in [-1,1]:
		var edge: Vector3 = right*side
		var point := p+edge*1.1+up*.84
		a._tri(a.stone,apex,apex+edge*1.1,point,cloth)
		a._tri(a.stone,apex,point,p+up*1.56,cloth)
		var rim := inward*.022+edge*.99
		tube([apex+rim,p+up*1.06+rim],[.032,.032],GOLD,false,4)
		var hilt := p+up*2.21-edge*.46+inward*.095
		tube([hilt-edge*.18-up*.23,hilt,hilt+edge*.91+up*1.38,hilt+edge*1.03+up*1.56],[.054,.113,.098,.005],Color("f7deaa"),false,4)
		var guard := edge*.27-up*.16
		tube([hilt-guard,hilt+guard],[.05,.05],GOLD,false,4)
	a._gem(p+up*3.93+inward*.1,.106,.23,light)

func _house():
	# Dark oak trusses, scalloped crimson stage curtains or hanging portrait frames.
	for z in [-4.6,0,4.6]:
		for side in [-1,1]:
			tube([Vector3(side*9.75,3.7,z),Vector3(side*7,5.44,z),Vector3(0,5.44,z)],[0.16,0.17,0.17],Color("46251d"),false,4)
	if variant==2:
		for z in [-4.52,4.52]:
			for j in range(-27,28):
				var x := j*0.34
				var y := 4.45-0.53*cos(x*1.04)-maxf(0,absf(x)-6)*0.45
				a._block(Vector3(x,y,z+0.09*(j%2)),0.37,5.8-y,0.19,Color("72152b").darkened((j%2)*0.34))
				a._block(Vector3(x,y-0.06,z),0.36,0.06,0.25,GOLD)
	elif variant==1:
		for x in [-7,-3,3,7]:
			for z in [-3.0,3.0]:
				a._chain(Vector3(x,5.4,z),Vector3.RIGHT*1.65,13)
				a._block(Vector3(x,3.62,z),1.6,1.3,0.18,GOLD)
				a._block(Vector3(x,3.7,z),1.46,1.14,0.19,IRON)
	for s in [-1,1]:
		for z in [-3,3]:
			tube([Vector3(8*s,4.2,z),Vector3(8*s,4.6,z)],[0.12,0.025],light,true)

func _keep():
	# Iron portcullises over the parade ground.
	for z in ([-3.8,3.8] if variant%2==0 else [0.0]):
		for x in range(-18,19):
			var p := Vector3(x*0.51,5.76,z)
			tube([p,p+Vector3.DOWN*1.46,p+Vector3.DOWN*(1.72+0.27*(x%3))],[0.069,0.069,0.005],IRON,false,5)
		for y in [4.53,5.32]:
			a._block(Vector3(0,y,z),19,0.14,0.23,GOLD)
	for x in [-8.0,-3.0,3.0,8.0]:
		a._chain(Vector3(x,5.14,-5),Vector3.BACK*10,44)
		if variant!=3:
			Vault._cage(a,Vector3(x,3.85,0),light,GOLD)
			a.has_glass = true
		tube([Vector3(x,5.53,-5),Vector3(x,5.53,5)],[0.06,0.06],light,true)

func _crypt():
	# Fan vaults and concentric inlaid grave seals.
	for side in [-1,1]:
		for x in range(-8,9,4):
			tube([Vector3(x,3.7,5.8*side),Vector3(x,5.25,4.0*side),Vector3(0,6.04,0)],[0.2,0.15,0.09],Color("b8a186"))
		for z in [-3,3]:
			for j in range(3+variant):
				var p := Vector3(side*9.55,0.4+j*0.56,z)
				a._block(p,0.66,0.12,2.23,GOLD)
				for k in [-1,0,1]:
					a._skull(p+Vector3(0,0.12,k*0.64),0.78)
	for r in [1.65,2.04,3.1+variant*0.34]:
		a._ring(Vector3.UP*0.008,r,0.065,GOLD,true)
	for j in 16:
		var d:Vector3 = a._rad(j*PI/8)
		tube([d*2.15+Vector3.UP*0.012,d*2.56+Vector3.UP*0.012],[0.018,0.018],light,true)

func _mine():
	for j in range(-3,4):
		var x := j*2.8
		a._block(Vector3(x,5.45,0),0.36,0.42,12,IRON)
		for k in range(4+variant):
			var p := Vector3(x+a.rng.randf_range(-0.4,0.4),5.65,a.rng.randf_range(-5,5))
			var tip := p+Vector3(a.rng.randf_range(-0.46,0.46),-a.rng.randf_range(0.65,2.55),0)
			tube([p,p.lerp(tip,0.69),tip],[0.34,0.2,0.005],Color("6598b6"),false,5)
			tube([p+Vector3.BACK*0.27,tip],[0.035,0.004],light,true)
	for side in [-1,1]:
		var x:float = side*(2.6 if variant%2 else 6.4)
		for k in [-1,1]:
			a._block(Vector3(x+k*0.42,0.009,0),0.07,0.028,11.8,GOLD)
		for j in range(-9,10):
			a._block(Vector3(x,0.001,j*0.61),1.24,0.012,0.13,IRON)

func _belfry():
	# Bronze bell mouths and suspension yokes.
	for x in ([-6.3,0.0,6.3] if variant%2==0 else [-4.4,4.4]):
		for z in ([-2.8,2.8] if variant else [0.0]):
			var p := Vector3(x,5.5,z)
			a._block(p,3.15,0.32,0.33,IRON)
			var r := 1.0 if variant==2 else 0.78
			tube([p,p+Vector3.DOWN*0.39,p+Vector3.DOWN*1.37,p+Vector3.DOWN*1.73],[0.44*r,0.74*r,0.83*r,1.31*r],Color("977047"),false,16)
			tube([p+Vector3.DOWN*1.63,p+Vector3.DOWN*1.71],[1.24*r,1.32*r],light,true,16)
			tube([p+Vector3.DOWN*1.74,p+Vector3.DOWN*2.15],[0.1,0.19],GOLD)
			for side in [-1,1]:
				a._chain(p+Vector3.RIGHT*side,Vector3(2*side,0.21,1.2),20)

func _forge():
	for sign_x in [-1,1]:
		for j in range(2+variant):
			var x:float = sign_x*(2.3+1.35*j)
			var z:float = -3.4+1.47*j
			var p := Vector3(x,4.1,z)
			a._chain(p,Vector3(0.8*sign_x,1.55,0),14)
			tube([p,p+Vector3.DOWN*0.58],[0.71,0.43],IRON)
			tube([p,p+Vector3.UP*0.07],[0.65,0.63],light,true)
			for k in 6:
				var v:Vector3 = a._rad(k*PI/3)
				var h:float = 0.47+0.32*sin(j+k)
				tube([p+v*0.34,p+Vector3.UP*h+v*0.15],[0.16,0.01],Color("ff8724"),true,5)
		for z in [-3.0,3.0]:
			for j in 18:
				var p := Vector3(sign_x*(1.64+j*0.43),0.005,z+0.14*sin(j*1.76))
				tube([p,p+Vector3(sign_x*0.44,0,0.14*(sin((j+1)*1.76)-sin(j*1.76)))],[0.021,0.023],light,true)

func _spine():
	for j in range(-8,9):
		var p := Vector3(j*1.09,4.36,0)
		tube([p-Vector3.RIGHT*0.42,p,p+Vector3.RIGHT*0.42],[0.35,0.62,0.34],Color("d3a384"),false,10)
		for side in [-1,1]:
			var d:Vector3 = Vector3.BACK*side
			tube([p,p+d*1.26+Vector3.UP*0.37,p+d*3.47,p+d*4.38+Vector3.DOWN*0.99],[0.24,0.17,0.12,0.018],Color("deb092"))
			if (j+variant)%3==0:
				tube([p+d,p+d*1.5+Vector3.DOWN*0.69,p+d*2.2+Vector3.DOWN*0.37],[0.099,0.055,0.012],light,true)

