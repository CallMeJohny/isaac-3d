extends RefCounted

const M = preload("models.gd")
const HUES := {
	"Book of Cinders":"ff772d",
	"Tide Codex":"61e8fe",
	"Mercy Psalm":"ffdf76",
	"Hunter Folio":"bdf679",
	"Prism Shell":"74ecff",
	"Spring Nail":"fd9acf",
	"Kiln Brick":"ff8a4d",
	"Briar Hook":"99db6f",
	"Bell Glass":"eeafff",
	"Powder Keg":"ff6546",
	"Iron Rain":"92badb",
	"Quiet Fuse":"c9a7ff",
	"Ice Mine":"83dfff",
	"Spore Charge":"c8e460",
	"Backbite":"ff9e74",
	"Hollow Reed":"ffd96a",
	"Coil Clock":"f9976c",
	"Spindle":"c59af9",
	"Wax Spine":"ffedb3",
	"Salt Scab":"f7cab8",
	"Chill Wire":"5ad9e1",
	"Moth Wing":"d190ec",
	"Viper Egg":"84e584",
	"Ash Tail":"f7ad78",
	"Rime Bell":"bdf7ff",
	"Snare Pin":"f6be46",
	"Last Word":"d98c9d",
	"Counterseal":"bcbfff",
	"Ruby Wake":"fb4568",
	"Panic Veil":"9debee",
	"Second Heart":"ff5976",
	"Vital Sight":"71ffb4",
	"Mouse Tail":"f0b5d5",
	"Titan Root":"fbb775",
	"Wind Spur":"8ce9ff",
	"Ratchet":"e1e7a4",
	"Red Oath":"ff4756",
	"Halo Shard":"ffdf80",
	"Black Seal":"fa5068",
	"Ember Veil":"ff9861",
	"Pulse Pearl":"89edff",
	"Siege Core":"66bdff",
	"Glass Choir":"9bf6ff","Mercy Star":"ffe0a6","Vesper":"d8aaff",
	"Mirror Seed":"5be6be","Forked Tongue":"ff8daa","Grave Compass":"c399ff","Fossil Moon":"8bf7ca",
	"Dawn Lance":"fff28a","Grace Thread":"ffc9ed","Ward Bell":"83fffc",
	"Black Crown":"c157fa","Debt Chain":"ffb637","Hellmouth":"ff4032",
	"Ashen Horn":"ff773f","Soul Tithe":"cf83ff",
	"Sun Dial":"ffcb52","Storm Bell":"83cfff","Mercy Urn":"88f1bf",
	"Mint":"ffc24c","Rose Quartz":"ff87ad","Aftershock":"ff8538",
	"Seraph Feather":"ffe29a",
	"Split":"ff5774", "Brimstone":"ff8426", "Frost":"81efff", "Thorn":"b2dd64",
	"Leech":"efbadb", "Echo":"b093ff", "Clot":"ed2644", "Bile":"c5f822",
	"Fang":"fff2c6","Quicksilver":"bebeff","Leadheart":"a2bcda","Tendon":"ff9974",
	"Hollow Bone":"e6cf9c","Red Lens":"ff3d57","Needle":"baddf5","Adrenaline":"ff6936",
	"Deadeye":"ff9631","Hemlock":"91d662","Cinder":"ff7421","Hoarfrost":"9edbff",
	"Twins":"ff8cb4","Buckshot":"ffc382","Orbit":"94d9ff","Lodestone":"ffa2e5",
	"Ricochet":"e4ec60","Chain":"91c6ec","Shockwave":"88ffee","Glass Eye":"cdf5ff",
	"Blood Pact":"f94d63","Executioner":"ffd2b8","Reservoir":"f263a9","Gilded Key":"ffd24e",
	"Chalice":"ffb34e","Mending":"61ebb6","Plague":"d3f457","Sinew":"ff7665",
	"Lantern":"ffdc6b","Spine":"d1e5da"
}

class Offering extends Node3D:
	var clock := 0.0
	var relic:Node3D
	var words:Node3D
	var effect:Label3D
	var nameplate:Label3D
	var cost:Label3D
	var token:Node3D
	var containers:Node3D

	func set_price(price:String) -> void:
		var sacrifice := price in ["1 heart container","2 heart containers"]
		if sacrifice and not containers:
			containers = M.pivot(words,0,0.15,0)
			for side in [-1,1]:
				var outline := MeshInstance3D.new()
				outline.mesh = _heart_outline()
				outline.position.x = side*0.15
				containers.add_child(outline)
		if containers:
			containers.visible = sacrifice
			containers.get_child(0).position.x = 0.0 if price=="1 heart container" else -0.15
			containers.get_child(1).visible = price=="2 heart containers"
		cost.visible = not price.is_empty() and not sacrifice
		cost.text = "" if sacrifice else price
		cost.position.x = -0.128 if price.is_valid_int() else 0.0
		cost.modulate = Color("ffda77") if price.is_valid_int() else Color("fff3db")
		token.visible = price.is_valid_int()
		effect.position.y = 0.31 if not price.is_empty() else 0.0

	func _heart_outline() -> ArrayMesh:
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		# Three concentric outlines keep the empty center legible against flames.
		var contour := PackedVector2Array([Vector2(0,0.58),Vector2(0.35,0.88),Vector2(0.74,0.88),Vector2(1,0.56),Vector2(1,0.12),Vector2(0.84,-0.23),Vector2(0,-1),Vector2(-0.84,-0.23),Vector2(-1,0.12),Vector2(-1,0.56),Vector2(-0.74,0.88),Vector2(-0.35,0.88)])
		var radii := [0.137,0.12,0.084,0.068]
		for i in 3:
			tool.set_color(Color("ff5266") if i==1 else Color("210912"))
			for j in contour.size():
				var a := Vector3(contour[j].x,contour[j].y,0)
				var b := Vector3(contour[j-1].x,contour[j-1].y,0)
				for v in [a*radii[i],b*radii[i],a*radii[i+1],b*radii[i],b*radii[i+1],a*radii[i+1]]:
					tool.add_vertex(v)
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.vertex_color_use_as_albedo = true
		mat.vertex_color_is_srgb = true
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		tool.set_material(mat)
		return tool.commit()

	func _process(delta:float) -> void:
		clock += delta
		nameplate.position.y = effect.position.y+effect.get_aabb().size.y+0.03
		relic.position.y = 1.48 + 0.07*sin(2.4*clock)
		relic.rotation.y = 0.57*sin(1.6*clock)
		relic.rotation.z = 0.08*cos(1.15*clock)
		var camera := get_viewport().get_camera_3d()
		if camera:
			var d := camera.global_position.distance_to(words.global_position)
			words.global_basis = camera.global_basis.scaled(Vector3.ONE*clampf(d/4.3,0.44,1.05))
			words.position.y = 1.98 + 0.025*d
			# From the ends of the shop counter, only expand the nearest offer.
			var edge_on := token.visible and absf(camera.global_position.z-global_position.z)<d*0.52 and d>2.7
			effect.visible = not edge_on
			nameplate.visible = not edge_on

static func altar(parent:Node3D,title:String,description:String,price:String="") -> Offering:
	var root := Offering.new()
	parent.add_child(root)
	var hue:String = HUES.get(title,"ffcf79")
	for tier in [[0.08,1.28,0.16],[0.2,1.11,0.08],[0.49,0.85,0.5],[0.76,1.12,0.08],[0.85,1.27,0.11]]:
		M.box(root,"392633",0,tier[0],0,tier[1],tier[2],tier[1])
	for y in [0.17,0.27,0.71,0.81]:
		var width := 1.22 if y<0.2 or y>0.8 else 1.0
		M.box(root,"bb7e38",0,y,0,width,0.034,width,0.12)
	M.part(root,"950320",0,0.905,0,0.57,0.035,0.57,0.32)
	for i in 4:
		var side := M.pivot(root,0,0,0)
		side.rotation.y = i*PI/2
		for s in [-1,1]:
			M.box(side,"806046",s*0.354,0.49,0.43,0.082,0.48,0.068)
			M.box(side,M.GOLD,s*0.105,0.57,0.44,0.032,0.32,0.034,0.14).rotation.z = s*0.79
			M.part(side,"980f27",s*0.24,0.825,0.64,0.041,0.11+0.04*s,0.022)
		M.box(side,M.GOLD,0,0.44,0.445,0.035,0.26,0.038)
		M.box(side,"dd1129",0,0.48,0.48,0.112,0.112,0.036,0.64).rotation.z = PI/4
		M.part(side,M.GOLD,0.52,0.968,0.52,0.094,0.071,0.094)
		M.part(side,M.BONE,0.52,1.07,0.52,0.062,0.16,0.062,0.15,true)
		M.part(side,"ff9134",0.52,1.223,0.52,0.034,0.065,0.034,3)
	root.relic = M.pivot(root,0,1.48,0)
	_sculpt(root.relic,title,hue)
	var light := OmniLight3D.new()
	root.add_child(light)
	light.position.y = 1.37
	light.light_color = Color(hue)
	light.light_energy = 1.5
	light.omni_range = 2.3
	root.words = M.pivot(root,0,2.48,0)
	for text in [description,title,""]:
		var label := Label3D.new()
		root.words.add_child(label)
		label.font = preload("marrow_incised.ttf")
		label.text = text
		label.font_size = 57 if text==title else 41
		label.pixel_size = 0.0045
		label.outline_size = 14
		label.outline_modulate = Color("0d0710")
		label.modulate = Color(hue) if text==title else Color("fff3db")
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.width = 550
		label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	root.effect = root.words.get_child(0)
	root.nameplate = root.words.get_child(1)
	root.cost = root.words.get_child(2)
	root.cost.font_size = 54
	root.token = M.pivot(root.words,0.116,0.14,0)
	root.token.scale = Vector3.ONE*0.39
	preload("loot.gd").coin(root.token)
	root.set_price(price)
	return root

static func _sculpt(p:Node3D,title:String,c:String) -> void:
	match title:
		"Ashen Horn":
			# Segmented ram's horn with glowing seams and a brass mouthpiece.
			for i in 19:
				var a := i*0.268-1.6
				var radius := 0.27-i*0.009
				var width := 0.118-i*0.0058
				var ridge := M.part(p,c if i%3==1 else "47323c",radius*cos(a),0.045+radius*sin(a),0.005*i,width,width*0.87,width,1.1 if i%3==1 else 0.0)
				ridge.rotation.z = a
			for x in [-0.12,-0.05]:
				M.part(p,"e4a048",x,-0.22,0,0.041,0.135,0.135)
			M.part(p,c,-0.14,-0.22,0,0.045,0.097,0.097,1.3)
		"Soul Tithe":
			# A captive wisp inside a six-ribbed reliquary.
			M.part(p,c,0,-0.02,0,0.132,0.15,0.132,1.4)
			M.part(p,c,0.021,0.1,0,0.099,0.164,0.099,1.15,true).rotation.z = -0.27
			for side in [-1,1]:
				M.part(p,"220e32",side*0.05,-0.01,0.124,0.018,0.054,0.018)
				M.part(p,"ebb365",0,side*0.225,0,0.164,0.044,0.164)
			for i in 6:
				var cage := M.pivot(p,0,0,0)
				cage.rotation.y = TAU*(i+0.5)/6
				for s in [-1,1]:
					M.box(cage,"ae7345",0,s*0.108,0.188,0.028,0.25,0.031).rotation.x = -s*0.41
				M.part(cage,c,0,0,0.234,0.03,0.03,0.03,1.0)
			M.part(p,"ecd3ff",0,-0.286,0,0.043,0.065,0.043,0.7,true).rotation.x = PI
		"Split":
			for s in [-1,1]:
				var blade := M.pivot(p,0.126*s,0,0)
				blade.rotation.z = -s*0.41
				M.part(blade,c,0,0.082,0,0.105,0.222,0.093,1,true)
				M.part(blade,"851333",0,-0.215,0,0.105,0.075,0.093,0.7,true).rotation.z = PI
				M.box(blade,M.GOLD,0,-0.14,0,0.23,0.036,0.19,0.28)
				M.part(blade,M.BONE,0,-0.034,0.08,0.011,0.11,0.012,1.4)
		"Brimstone":
			for i in 7:
				var a := i*TAU/7
				var x := 0.145*sin(a)
				var z := 0.145*cos(a)
				M.part(p,"d4320c",x,-0.11,z,0.105,0.135,0.105,0.6)
				M.part(p,c,x,0.046+0.052*sin(i*3),z,0.099,0.2,0.094,1.4,true).rotation.z = 0.41*sin(a)
			M.part(p,"ffdd6a",0,0.087,0,0.156,0.27,0.146,1.8,true)
		"Frost":
			for i in 6:
				var arm := M.pivot(p,0,0,0)
				arm.rotation.z = TAU*i/6
				M.part(arm,c,0,0.17,0,0.055,0.169,0.055,1.35,true)
				for s in [-1,1]:
					M.part(arm,c,0.046*s,0.18,0,0.035,0.076,0.035,1,true).rotation.z = -0.84*s
			M.part(p,"efffff",0,0,0,0.111,0.111,0.111,1.3)
		"Thorn":
			p.rotation.x = 0.16
			M.part(p,c,0,0.01,0,0.1,0.342,0.1,0.7,true)
			for i in 8:
				var branch := M.pivot(p,0,-0.255+0.057*i,0)
				branch.rotation.y = i*2.83
				M.part(branch,"85a02d",0.114,0.043,0,0.065,0.129,0.058,0.6,true).rotation.z = -1.05
		"Leech":
			M.part(p,"6e132c",0,0.126,0,0.276,0.109,0.139)
			for s in [-1,1]:
				M.part(p,c,s*0.154,-0.035,0,0.096,0.19,0.082,0.5,true).rotation.z = PI-s*0.14
				M.part(p,"f30e2e",s*0.13,-0.238,0,0.03,0.065,0.03,1)
				M.part(p,M.BONE,s*0.051,0.04,0.082,0.051,0.081,0.04,0.3)
		"Echo":
			for i in 3:
				var radius := 0.114+0.089*i
				var hoop := M.pivot(p,0,0,0)
				hoop.rotation.y = (i-1)*0.48
				for j in 18:
					var a := TAU*j/18
					M.box(hoop,c,radius*cos(a),radius*sin(a),0,0.026,radius*0.36,0.024,1.36).rotation.z = a
			M.part(p,"fdf2ff",0,0,0,0.067,0.067,0.067,1.6)
		"Clot":
			M.part(p,"7f0815",0,0,0,0.23,0.213,0.23)
			for i in 24:
				var y := 1.0-(i+0.5)/12
				var r := sqrt(1-y*y)
				var size := 0.088+0.032*cos(i)
				M.part(p,c if i%3 else "860827",0.207*r*sin(2.4*i),0.21*y,0.207*r*cos(2.4*i),size,size,size,0.52)
		"Bile":
			M.part(p,c,0,-0.077,0,0.206,0.217,0.206,0.91)
			M.part(p,c,0,0.124,0,0.198,0.215,0.198,0.9,true)
			for i in 5:
				M.part(p,"faffae",0.112*sin(i),-0.177+i*0.058,0.172,0.037,0.037,0.037,1.2)

		_:
			_build_emblem(p,title,c)

# The same sculpting plan drives each miniature and its inventory silhouette.
# Each part stores shape, center XY, width, height, clockwise tilt, material.
const EMBLEMS := {
	"Book of Cinders":[["b",0,0,19,23,0,1],["b",-8,0,4,23],["t",1,1,11,15,12],["o",1,4,6,6,0,3]],
	"Tide Codex":[["b",0,0,19,23,0,1],["b",-8,0,4,23],["o",1,1,13,13],["o",4,-2,9,10,0,1],["b",2,7,12,2,0,3]],
	"Mercy Psalm":[["b",0,0,19,23,0,1],["b",-8,0,4,23],["b",1,0,4,15],["b",1,-2,12,4],["o",1,-2,5,5,0,3]],
	"Hunter Folio":[["b",0,0,19,23,0,1],["b",-8,0,4,23],["r",1,0,12,12],["t",3,-3,6,15,33,3]],
	"Prism Shell":[["t",0,0,23,21],["t",0,1,15,14,0,1],["t",-8,-6,5,11,-42,3],["t",8,-6,5,11,42,3]],
	"Spring Nail":[["b",0,0,4,23,0,3],["b",0,-10,12,3],["b",0,-3,16,3,22],["b",0,3,16,3,22],["t",0,10,5,7,180]],
	"Kiln Brick":[["b",-6,7,11,7],["b",6,7,11,7],["b",0,-1,12,7],["t",0,-6,7,12,0,3],["t",-8,-4,4,10,-10],["t",8,-4,4,10,10]],
	"Briar Hook":[["b",-6,-2,4,19],["r",0,4,16,14],["t",7,-1,7,12,0,3],["t",-7,-7,7,12,-35]],
	"Bell Glass":[["r",0,-8,7,7],["t",0,0,21,19],["b",0,8,22,3],["o",0,9,7,7,0,3],["t",0,2,9,13,0,1]],
	"Powder Keg":[["o",0,1,21,22],["b",0,-5,20,3,0,1],["b",0,7,20,3,0,1],["b",3,-10,3,8,32,3],["o",0,1,6,6,0,3]],
	"Iron Rain":[["o",0,-6,13,13],["t",-8,5,6,15,200],["t",0,7,6,15,180,3],["t",8,5,6,15,160]],
	"Quiet Fuse":[["o",0,3,17,17],["b",4,-8,4,10,49,3],["b",0,2,23,4,-45,1],["b",0,2,17,2,-45,3]],
	"Ice Mine":[["b",0,0,5,25],["b",0,0,5,25,60],["b",0,0,5,25,-60],["o",0,0,13,13,0,1],["o",0,0,8,8,0,3]],
	"Spore Charge":[["o",0,4,17,15],["o",-6,-4,10,10],["o",4,-7,9,9,0,3],["o",9,0,7,7],["o",-2,3,5,5,0,1]],
	"Backbite":[["t",-4,-1,10,22],["t",5,2,10,22,180,3],["b",0,0,17,4,-20]],
	"Hollow Reed":[["b",0,0,5,23],["b",-7,1,4,18,-22,3],["b",7,1,4,18,22,3],["b",0,6,15,4]],
	"Coil Clock":[["r",0,-2,20,20],["b",0,-4,3,9,0,3],["b",3,0,9,3,25,3],["r",-5,8,8,8],["r",5,8,8,8]],
	"Spindle":[["b",0,0,3,25,12,3],["r",0,0,23,9,-20],["o",-9,4,7,7],["o",9,-4,7,7]],
	"Wax Spine":[["t",0,0,9,24,17],["b",0,1,15,4,-11,3],["b",-2,6,13,4,-11,3],["o",8,6,5,8]],
	"Salt Scab":[["b",0,1,17,17,20,2],["b",-6,-5,9,9,45],["b",4,1,9,9,45,3],["b",-5,6,7,7,45]],
	"Chill Wire":[["r",-6,-5,12,12],["r",6,5,12,12],["b",0,0,3,18,-43,3],["t",7,-6,7,11,25]],
	"Moth Wing":[["o",-6,-3,11,19,-28],["o",6,-3,11,19,28],["o",-5,6,8,12,32],["o",5,6,8,12,-32],["b",0,1,3,17,0,3]],
	"Viper Egg":[["o",0,1,17,23],["b",0,2,16,3,-20,1],["o",0,-3,8,10,0,3],["o",0,-3,3,8,0,1]],
	"Ash Tail":[["o",-5,6,12,12],["o",2,2,10,10],["o",4,-5,8,8],["t",8,-8,5,10,45,3]],
	"Rime Bell":[["t",0,-2,20,20],["b",0,6,21,3],["t",-7,9,5,8,180,3],["t",7,9,5,8,180,3],["o",0,0,7,7,0,1]],
	"Snare Pin":[["r",4,-5,12,12],["t",-4,4,5,20,215,3],["r",-4,4,16,8,-45]],
	"Last Word":[["b",0,0,17,21,10,3],["b",0,-4,10,3,10,1],["b",0,1,10,3,10,1],["t",7,6,9,13,135,2]],
	"Counterseal":[["r",0,-2,19,19],["t",0,-3,10,12,0,3],["t",-5,8,7,10,195],["t",5,8,7,10,165]],
	"Ruby Wake":[["b",0,0,15,15,45],["b",0,0,9,9,45,2],["b",0,0,4,4,45,3],["b",-11,2,2,14,-25],["b",11,2,2,14,25]],
	"Panic Veil":[["r",0,0,23,18],["o",0,0,11,12,0,3],["t",-6,7,6,10,180],["t",6,7,6,10,180]],
	"Dawn Lance":[["r",0,0,17,17],["b",0,2,3,22,32,3],["t",6,-8,8,12,32],["b",-2,3,13,3,32]],
	"Grace Thread":[["r",-5,1,14,18,28],["r",5,1,14,18,-28],["b",0,-2,3,24,0,3],["o",0,9,6,6]],
	"Ward Bell":[["r",0,-9,7,7],["o",0,8,6,6,0,3],["t",0,-2,17,20],["b",0,6,22,4],["b",0,0,9,2,0,3]],
	"Black Crown":[["t",-7,0,8,19,-18],["t",7,0,8,19,18],["t",0,-1,10,24],["b",0,7,21,5,0,1],["b",0,5,7,7,45,2]],
	"Debt Chain":[["r",-7,-7,11,11],["r",7,-7,11,11],["r",0,0,11,11,0,1],["o",0,6,15,15],["b",0,6,6,6,45,1]],
	"Hellmouth":[["o",0,0,24,19],["o",0,0,20,13,0,1],["t",-6,-3,6,10,180,3],["t",6,-3,6,10,180,3],["t",0,6,7,13]],
	"Second Heart":[["o",-5,-4,12,12],["o",5,-4,12,12],["t",0,4,22,16,180],["b",0,0,3,12,0,3],["b",0,0,12,3,0,3]],
	"Vital Sight":[["o",0,-3,24,14],["o",0,-3,12,12,0,1],["o",0,-3,5,8,0,3],["b",0,9,23,4,0,1],["b",-4,9,15,3]],
	"Mouse Tail":[["o",-7,-6,9,9],["o",6,-6,9,9],["o",0,2,17,17],["o",-4,1,3,4,0,1],["o",4,1,3,4,0,1],["t",0,7,5,4,180,2]],
	"Titan Root":[["b",0,-3,10,14],["b",-6,6,6,14,39],["b",6,6,6,14,-39],["t",0,7,5,12,180,3],["o",0,-6,7,7,0,1],["o",0,-6,3,3,0,2]],
	"Wind Spur":[["b",-3,3,8,13,-12],["b",2,9,16,6],["b",-4,-6,16,3,21,3],["b",-6,-1,12,3,21,3],["t",-10,5,6,8,-90]],
	"Ratchet":[["r",0,0,19,19],["b",0,0,4,26],["b",0,0,26,4],["b",0,0,4,24,45],["b",0,0,24,4,45],["o",0,0,11,11,0,1],["o",0,0,5,5,0,3]],
	"Red Oath":[["t",0,-2,10,22,23],["b",-3,5,16,3,23,3],["b",-5,8,4,8,23,1],["o",7,6,5,6,0,2]],
	"Halo Shard":[["r",0,-8,17,7],["t",-6,1,9,17,-45,3],["t",6,1,9,17,45,3],["b",0,5,8,8,45]],
	"Black Seal":[["o",0,2,18,18,0,1],["t",-7,-6,9,15,-26],["t",7,-6,9,15,26],["b",-4,2,6,2,25,3],["b",4,2,6,2,-25,3],["t",0,9,8,9,180]],
	"Ember Veil":[["r",0,1,24,10],["r",0,6,20,9,0,3],["o",0,-4,10,10],["t",2,-8,8,12,15],["o",0,-3,5,5,0,3]],
	"Pulse Pearl":[["o",0,0,11,11],["b",-9,0,2,12,0,3],["b",9,0,2,12,0,3],["b",-12,0,2,20],["b",12,0,2,20],["o",-1,-1,4,4,0,3]],
	"Siege Core":[["o",0,0,23,23,0,1],["r",0,0,21,21],["o",0,0,12,12],["o",-2,-2,6,6,0,3],["b",0,0,26,2,38,3]],
	"Glass Choir":[["t",-7,0,6,16,-24],["t",7,0,6,16,24],["t",0,-2,8,21,0,3],["r",0,6,23,9]],
	"Mercy Star":[["r",0,0,22,22],["b",0,0,13,13,45,3],["t",0,-6,6,15],["t",0,6,6,15,180]],
	"Vesper":[["r",0,-3,20,16],["o",0,-3,7,7,0,3],["t",-6,6,5,10,180],["t",6,6,5,10,180],["t",0,7,5,14,180,3]],
	"Mirror Seed":[["o",0,0,16,24,24],["o",0,0,11,19,24,1],["b",-2,0,3,14,24,3],["o",3,1,4,4]],
	"Forked Tongue":[["b",0,5,7,12],["t",-5,-4,9,17,-32],["t",5,-4,9,17,32],["b",0,5,2,9,0,3]],
	"Grave Compass":[["r",0,0,22,22],["t",3,-5,9,16,30,3],["t",-3,5,9,16,210],["o",0,0,5,5,0,2]],
	"Fossil Moon":[["o",0,0,22,22],["o",4,-3,17,17,0,1],["b",4,-3,7,7,45,3]],
	"Ashen Horn":[["r",1,-1,22,22],["r",2,-1,13,13,0,3],["t",1,1,6,9,38],["b",-5,8,12,8,0,1],["b",-10,8,3,11,0,3],["b",-3,8,3,10]],
	"Soul Tithe":[["o",0,0,15,16],["t",2,-6,9,12,20],["o",-3,0,2,5,0,1],["o",3,0,2,5,0,1],["b",0,9,15,3,0,3],["b",0,-10,15,3,0,3],["b",-9,0,2,17,0,3],["b",9,0,2,17,0,3],["t",0,12,5,5,180]],
	"Sun Dial":[["o",0,0,20,20],["o",0,0,15,15,0,1],["b",0,-4,2,9,0,3],["b",3,2,8,2,35,3],["o",0,0,4,4],["t",0,-11,6,6],["t",0,11,6,6,180],["t",-11,0,6,6,-90],["t",11,0,6,6,90]],
	"Storm Bell":[["r",0,-9,7,7,0,3],["o",0,8,6,6,0,3],["o",0,-1,15,15],["t",0,0,19,14],["b",0,6,22,3],["b",-3,-2,3,7,12,3],["b",10,-5,2,8,-20,3],["b",-10,-5,2,8,20,3]],
	"Mercy Urn":[["r",-8,-1,8,10,0,3],["r",8,-1,8,10,0,3],["o",0,1,16,19],["b",0,-8,12,5],["b",0,-10,16,3,0,3],["b",0,10,14,3,0,3],["b",0,0,3,10,0,1],["b",0,0,10,3,0,1]],
	"Mint":[["o",0,4,21,17],["b",0,-2,18,3,0,1],["o",0,-7,11,11,0,3],["b",0,-7,2,6,0,1],["o",-6,4,3,3,0,1],["o",6,4,3,3,0,1],["o",0,7,9,6,0,3]],
	"Rose Quartz":[["t",-6,0,8,17,-35],["t",6,0,8,17,35],["t",0,-3,14,20],["t",0,8,16,9,180],["t",-2,-3,4,13,10,3],["o",5,0,3,3,0,3]],
	"Aftershock":[["b",-9,4,8,3],["b",9,4,8,3],["b",-5,0,3,12,21],["b",0,1,3,22,-18,3],["b",5,3,3,17,21],["o",-10,-6,4,4],["o",10,-9,3,3]],
	"Fang":[["o",0,-6,16,10,0,1],["t",1,2,14,20,190],["t",-1,9,6,9,218,2],["o",-3,-6,5,4,0,3]],
	"Quicksilver":[["o",0,3,17,17],["t",0,-4,16,17],["o",-9,-6,6,6],["o",9,-9,4,4],["o",-4,1,4,6,24,3]],
	"Leadheart":[["t",0,5,22,15,180],["o",-5,-3,13,13],["o",5,-3,13,13],["b",0,0,21,4,0,1],["o",0,0,5,5,0,3]],
	"Tendon":[["b",-4,0,5,21,-24],["b",3,0,5,21,-24],["b",0,0,16,4,-21,1],["o",-8,-9,8,7,0,3],["o",7,9,8,7,0,3]],
	"Hollow Bone":[["b",0,0,7,20,41],["o",3,-9,7,7],["o",9,-5,7,7],["o",-3,9,7,7],["o",-9,5,7,7],["o",6,-7,4,4,0,1]],
	"Red Lens":[["b",6,7,5,13,-46,3],["o",-3,-3,18,18,0,1],["o",-3,-3,15,15],["o",-6,-6,4,6,45,3]],
	"Needle":[["t",2,-2,4,23,39],["r",-6,8,6,10,39],["o",1,-1,4,5,0,2]],
	"Adrenaline":[["b",5,-6,10,3,43,3],["b",0,0,8,15,43],["b",0,0,4,10,43,2],["t",-7,8,3,10,223,3],["b",9,-10,7,3,43]],
	"Deadeye":[["r",0,0,19,19],["b",0,0,2,26],["b",0,0,26,2],["o",0,0,7,7,0,2]],
	"Hemlock":[["b",0,2,2,21,0,3],["o",-5,1,6,14,-49],["o",5,0,6,15,44],["o",0,-6,6,12],["o",0,5,4,4,0,1]],
	"Cinder":[["b",0,3,15,15,36,1],["t",-3,-3,10,14,-20],["t",4,-6,9,15,17],["o",1,2,7,7,0,3],["o",-10,-9,3,4]],
	"Hoarfrost":[["t",-6,0,7,18,-32],["t",6,0,7,18,32],["t",0,-2,9,22,0,3],["b",0,6,17,5],["t",0,10,9,6,180]],
	"Twins":[["o",-6,-1,11,17,-15],["o",6,-1,11,17,15],["o",-5,-3,4,7,0,1],["o",5,-3,4,7,0,1],["r",0,7,8,8,0,3]],
	"Buckshot":[["o",0,-6,11,11],["o",-6,5,11,11],["o",6,5,11,11],["o",-2,-8,3,3,0,3],["o",4,3,3,3,0,3],["o",-8,3,3,3,0,3]],
	"Orbit":[["o",0,0,13,13],["r",0,0,26,9,-28,3],["o",8,-8,6,6,0,2]],
	"Lodestone":[["b",-7,-1,7,20],["b",7,-1,7,20],["b",0,8,20,6],["b",-7,-8,7,6,0,2],["b",7,-8,7,6,0,3]],
	"Ricochet":[["b",-6,0,4,20,-28],["b",4,1,4,20,31],["t",8,-7,10,11,34],["o",0,9,7,6,0,3]],
	"Chain":[["r",-4,5,11,16,38],["r",4,-5,11,16,38,3],["b",0,0,3,8,38]],
	"Shockwave":[["r",0,6,26,9],["t",1,-4,10,17,20,3],["t",-1,1,10,15,200],["o",-9,-5,3,3],["o",10,-7,4,4]],
	"Glass Eye":[["o",0,0,24,17],["o",0,0,14,15,0,2],["o",0,0,5,14,0,1],["o",-3,-4,4,4,0,3]],
	"Blood Pact":[["b",0,0,17,21,8,3],["b",0,-5,12,2,8,1],["b",-2,-1,8,2,8,1],["o",4,5,9,9],["b",4,9,5,7,21,2]],
	"Executioner":[["b",-2,1,4,25,25,1],["b",1,-5,13,6,25],["b",7,-2,6,15,25],["t",9,4,7,9,193,2],["o",1,-5,4,4,0,3]],
	"Reservoir":[["b",0,0,13,21,0,1],["b",0,2,10,14],["b",0,-9,17,4,0,3],["b",0,9,17,4,0,3],["b",-3,1,2,11,0,3]],
	"Gilded Key":[["r",-5,-5,13,13],["b",5,5,4,17,-45],["b",9,5,4,8,45],["b",5,1,3,6,45]],
	"Chalice":[["b",0,3,4,14],["b",0,10,15,3],["t",0,-2,18,13,180],["b",0,-8,21,4,0,3],["o",0,-5,6,6,0,2]],
	"Mending":[["b",0,0,8,23],["b",0,0,23,8],["b",0,0,7,7,45,3]],
	"Plague":[["o",0,-2,20,18],["b",0,7,11,8],["o",-4,-1,6,7,0,1],["o",4,-1,6,7,0,1],["t",0,4,4,5,0,1],["b",0,9,2,5,0,1]],
	"Sinew":[["o",-4,0,6,23,21],["o",4,0,6,23,21],["o",0,0,7,23,-25,2],["b",0,-8,15,3,0,3],["b",0,8,15,3,0,3]],
	"Lantern":[["r",0,-8,8,8],["b",0,1,14,16,0,1],["b",0,2,10,13],["b",0,-6,19,4],["b",0,10,16,4],["t",0,1,6,10,0,3]],
	"Spine":[["b",0,0,4,25],["b",-1,-8,15,4,-20],["b",1,-3,18,4,5],["b",0,3,15,4,19],["b",-2,9,11,4,22],["o",1,-2,5,6,0,3]]
}

static func _build_emblem(p:Node3D,title:String,c:String) -> void:
	var pieces:Array = EMBLEMS.get(title,[])
	var palette := [c,"523140","c91629","fff5c3"]
	var depth := -pieces.size()*0.008
	for piece in pieces:
		var col:String = palette[piece[6] if piece.size()>6 else 0]
		var w:float = piece[3]*0.024
		var h:float = piece[4]*0.024
		var base := M.pivot(p,piece[1]*0.024,-piece[2]*0.024,depth)
		base.rotation.z = -deg_to_rad(piece[5] if piece.size()>5 else 0)
		var emission := 0.21 if col=="523140" else 0.8
		var thick := minf(w,h)*0.45
		match piece[0]:
			"o":
				M.part(base,col,0,0,0,w/2,h/2,minf(0.135,thick),emission)
			"t":
				M.part(base,col,0,0,0,w/2,h/2,thick,emission,true)
			"b":
				M.box(base,col,0,0,0,w,h,minf(0.106,thick*2),emission)
				M.box(base,M.GOLD,0,0,minf(0.053,thick),w*0.75,h*0.75,0.008,0.25)
				M.box(base,col,0,0,minf(0.053,thick)+0.006,w*0.62,h*0.62,0.008,emission)
			"r":
				var ring := TorusMesh.new()
				ring.inner_radius = 0.35
				ring.outer_radius = 0.5
				ring.rings = 24
				ring.ring_segments = 8
				var hoop := M.part(base,col,0,0,0,w,minf(w,h),h,emission)
				hoop.mesh = ring
				hoop.rotation.x = PI/2
		depth += 0.016
