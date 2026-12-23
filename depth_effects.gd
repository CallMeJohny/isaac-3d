extends Node3D
const M = preload("models.gd")
var mode := 0
var timer := 5.0
var markers := []
var ring:MeshInstance3D
var danger := false

static func scenery(a,style):
	var salt:bool = style==6
	var posts := []
	var vault = preload("vault.gd")
	a.stone.begin(Mesh.PRIMITIVE_TRIANGLES)
	a.glow.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1,1]:
		for z in [-3.6,3.6]:
			var p := Vector3(side*5.6,0,z)
			posts.append(p)
			if salt:
				for j in 7:
					var v:Vector3 = a._rad(j*PI/3)*(.39 if j<6 else 0)
					var tip:Vector3 = p+v*1.52+Vector3.UP*(2.5+sin(j*3.4) if j<6 else 6.24)
					vault._tube(a,[p+v,p.lerp(tip,.79)+v*.24,tip],[.34,.27,.013],Color("649bc5" if j%2 else "735eaa"),false,5)
					vault._tube(a,[p+v*1.74,tip],[.028,.002],Color("82eeff"),true,4)
			else:
				vault._tube(a,[p,p+Vector3.UP*0.49,p+Vector3.UP*5.68,p+Vector3.UP*6.2],[.76,.46,.39,.78],Color("285458"),false,12)
				for y in [.49,1.05,4.87,5.63]:
					vault._tube(a,[p+Vector3.UP*y,p+Vector3.UP*(y+.17)],[.59,.57],Color("ab8051"),false,12)
				vault._arch(a,Vector3(5.6*side,3.65,0),Vector3.BACK,3.6,2.12,.42,.49)
		for x in [-8,-4,4,8]:
			var base := Vector3(x,0,side*5.86)
			if salt:
				for k in range(-2,3):
					var root := base+Vector3(k*.34,0,-side*.29)
					var tip := root+Vector3(k*.44,2.4+sin(x+k),-side*.25)
					vault._tube(a,[root,root.lerp(tip,.71),tip],[.38,.26,.01],Color("589ac2" if k%2 else "7365ba"),false,5)
					vault._tube(a,[root-Vector3.BACK*side*.35,tip],[.036,.003],Color("a1eaff"),true,4)
			else:
				vault._arch(a,base+Vector3.UP*3.1,Vector3.RIGHT,1.64,2.71,.32,.5)
				for k in [-1,0,1]:
					vault._lancet(a,base+Vector3(.81*k,3.12,-.16*side),1.69-.61*absi(k),Color("168890"),Color("82ffe1"))
	a._finish(a)
	if not salt:
		var water = M.box(a,"0b6879",0,0.018,0,20,0.005,12)
		var mat = water.material_override.duplicate()
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color.a = 0.41
		mat.roughness = 0.19
		water.material_override = mat
	return posts

func setup(style):
	mode = style
	if style==7:
		ring = MeshInstance3D.new()
		var t = TorusMesh.new()
		t.inner_radius = 0.93
		t.outer_radius = 1.0
		ring.mesh = t
		var m = StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color("55ebef")
		ring.material_override = m
		add_child(ring)
		ring.visible = false
		ring.position.y = 0.21

func tick(game,feet,dt):
	if mode<6:
		return
	timer -= dt
	if mode==6:
		if timer<1.6 and markers.is_empty():
			game.score.effect("crystal")
			for i in 6:
				var p = feet+Vector3.RIGHT.rotated(Vector3.UP,i*TAU/5)*(0 if i==0 else 4.5)
				var crystal = M.part(self,"f683fa",p.x,0.14,p.z,1.6,0.035,1.6,1.5,true)
				markers.append(crystal)
		for n in markers:
			n.scale.y = 0.05+0.11*abs(sin(timer*9)) if timer>0 else 2.4
			if timer<=0 and feet.distance_to(n.position)<1.55:
				game.hit(1)
		if timer< -0.37:
			for n in markers:
				n.queue_free()
			markers.clear()
			timer=6.4
	elif timer<=0:
		if not ring.visible:
			game.score.effect("ring")
			ring.visible = true
		var radius = -timer*6.8+0.1
		ring.scale = Vector3(radius,3,radius)
		if abs(feet.length()-radius)<0.51 and game.altitude<0.44:
			game.hit(1)
		if radius>game.bounds.length():
			timer = 4.6
			ring.visible = false
