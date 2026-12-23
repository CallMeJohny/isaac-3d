extends RefCounted

const M = preload("models.gd")
const BASALT = "221925"
const ASH = "453142"
const IRON = "73412f"
const FIRE = "ff3612"

static func _ring(p: Node3D, y: float, radius: float, width: float, c: String, glow := 0.0) -> Node3D:
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius-width
	mesh.outer_radius = radius+width
	mesh.rings = 36 if radius>0.3 else 10
	mesh.ring_segments = 5
	var ring := M.part(p,c,0,y,0,1,1,1,glow)
	ring.mesh = mesh
	return ring

static func _mask(wall: Node3D):
	M.box(wall,"510b18",0,0,0,2.38,3.8,0.12)
	M.box(wall,"510b18",0,-1.23,0,1.68,1.68,0.12).rotation.z = PI/4
	for s in [-1,1]:
		M.box(wall,IRON,1.12*s,0,0.07,0.055,3.8,0.05)
		M.part(wall,ASH,0.31*s,0,0.13,0.53,0.79,0.33)
		M.part(wall,"ff940f",0.37*s,0.04,0.467,0.255,0.058,0.051,2.8).rotation.z = 0.42*s
		M.box(wall,BASALT,0.41*s,0.24,0.44,0.87,0.18,0.21).rotation.z = 0.42*s
		M.part(wall,"c3a281",0.29*s,-0.75,0.29,0.083,0.32,0.083,0,true).rotation.z = PI+s*0.18
		# Segments sweep outwards and curl back over the brow.
		for i in 10:
			var a := i*0.205
			var r := 0.29-i*0.025
			M.part(wall,IRON if i in [2,3] else BASALT,s*(0.6+0.78*sin(a)),0.48+0.99*(1-cos(a)),0.24,r*1.25,r+0.098,r).rotation.z = s*(a-PI/2)
	M.part(wall,BASALT,0,-0.32,0.39,0.31,0.56,0.28)
	M.box(wall,FIRE,0,0.64,0.44,0.21,0.21,0.08,1.4).rotation.z = PI/4

static func _brazier(p: Node3D):
	for i in 14:
		var link := _ring(p,0.94+i*0.197,0.129,0.029,IRON)
		link.rotation.x = PI/2
		link.rotation.y = PI*0.5*(i%2)
	for s in [-1,1]:
		M.box(p,IRON,s*0.27,0.46,0,0.048,1.04,0.048).rotation.z = s*0.53
	M.part(p,BASALT,0,-0.14,0,0.62,0.33,0.62)
	_ring(p,0,0.6,0.067,IRON)
	_ring(p,-0.28,0.49,0.027,FIRE,1.4)
	M.part(p,FIRE,0,0.066,0,0.51,0.14,0.51,2.1)
	for i in 7:
		var a := i*TAU/7
		var flame := M.part(p,"ffab24" if i%2 else FIRE,cos(a)*0.27,0.35,sin(a)*0.27,0.16,0.34,0.15,2.1,true)
		flame.set_meta("animated",true)
		flame.rotation.z = 0.27*sin(a)
		var t := flame.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		t.tween_property(flame,"scale:y",0.51,0.21+i*0.021)
		t.tween_property(flame,"scale:y",0.25,0.26)
	var light := OmniLight3D.new()
	p.add_child(light)
	light.position.y = 0.45
	light.light_color = Color("ff5217")
	light.light_energy = 3.2
	light.omni_range = 4.1

static func shrine(parent: Node3D):
	var root := M.pivot(parent,0,0,0)
	root.name = "Infernal"
	M.box(root,"290f1b",0,0.026,0,10,0.022,4.7)
	for s in [-1,1]:
		M.box(root,IRON,0,0.05,s*2.15,9.7,0.02,0.063)
		var seal := M.pivot(root,s*2.6,0.055,0)
		_ring(seal,0,1.68,0.044,IRON)
		_ring(seal,0,1.46,0.018,FIRE,1.1)
		for i in 12:
			var a := i*PI/6
			M.box(seal,FIRE,cos(a)*1.69,0.009,sin(a)*1.69,0.16,0.014,0.16,1.3).rotation.y = PI/4-a
		for z in [-1,1]:
			var column := M.pivot(root,s*6.65,0,z*3.35)
			M.box(column,BASALT,0,2.76,0,0.95,5.52,0.95)
			for y in [0.24,0.65,4.79,5.24]:
				M.box(column,ASH,0,y,0,1.31,0.38,1.31)
				M.box(column,IRON,0,y,0,1.37,0.085,1.37)
			for i in 4:
				var face := M.pivot(column,0,0,0)
				face.rotation.y = PI/2*i
				M.box(face,IRON,0,2.7,0.47,0.19,3.74,0.07)
				M.box(face,FIRE,0,2.7,0.51,0.062,3.74,0.031,1.15)
			var wall := M.pivot(root,s*4.32,2.8,z*5.73)
			wall.rotation.y = PI if z>0 else 0
			_mask(wall)
			_brazier(M.pivot(root,s*5.92,1.88,z*2.69))
	_batch(root)
	return root

# The four masks, chain links and pillars are stationary. Keep flames
# separate and submit repeated shapes together on Compatibility.
static func _batch(root:Node3D):
	var batches := {}
	for item in root.find_children("*","MeshInstance3D",true,false):
		if item.has_meta("animated"):
			continue
		var key := [item.mesh,item.material_override]
		if not batches.has(key):
			batches[key] = []
		batches[key].append(item)
	for key in batches:
		var instances:Array = batches[key]
		if instances.size()<3:
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = key[0]
		mm.instance_count = instances.size()
		for i in instances.size():
			mm.set_instance_transform(i,root.global_transform.affine_inverse()*instances[i].global_transform)
			instances[i].free()
		var group := MultiMeshInstance3D.new()
		group.multimesh = mm
		group.material_override = key[1]
		root.add_child(group)
