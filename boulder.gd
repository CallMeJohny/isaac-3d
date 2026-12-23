extends RefCounted

const SECTORS := 7
const PROFILE := [0.71,0.84,0.79,0.68,0.41]
const LEVELS := [0.0,0.21,0.55,0.81,0.96]

static func _face(tool:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,color:Color) -> void:
	tool.set_normal((c-a).cross(b-a).normalized())
	tool.set_color(color)
	for point in [a,b,c]:
		tool.add_vertex(point)

static func build(parent:Node3D,pos:Vector3,height:float) -> Node3D:
	var root := Node3D.new()
	parent.add_child(root)
	root.position = pos
	# Room rebuilds should neither reroll the fracture pattern nor change loot RNG.
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(pos)
	var stone := StandardMaterial3D.new()
	stone.vertex_color_use_as_albedo = true
	stone.vertex_color_is_srgb = true
	stone.roughness = 0.94
	stone.cull_mode = BaseMaterial3D.CULL_DISABLED
	var rotation := rng.randf_range(0,TAU)
	var seams := []
	for i in SECTORS:
		var line := PackedVector3Array()
		var angle := rotation+TAU*i/SECTORS
		for j in LEVELS.size():
			var a := angle+rng.randf_range(-0.15,0.15)
			var r:float = PROFILE[j]*rng.randf_range(0.88,1.01)
			var y:float = LEVELS[j]+(rng.randf_range(-0.058,0.02) if j else 0.0)
			line.append(Vector3(cos(a)*r,y*height,sin(a)*r))
		seams.append(line)
	# Each wedge has matching edges with its neighbours, including the zigzag
	# down the face. Moving wedges apart reveals the hot mineral inside.
	var apex := Vector3(0.08,height,-0.06)
	for i in SECTORS:
		var a:PackedVector3Array = seams[i]
		var b:PackedVector3Array = seams[(i+1)%SECTORS]
		var center := (a[2]+b[2])*0.35+Vector3.UP*height*0.1
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		var base := Color("534759").lerp(Color("877567"),rng.randf()*0.72)
		for j in LEVELS.size()-1:
			var tint := base.lerp(Color("c2af8e"),j*0.14)
			var p := a[j]-center
			var q := b[j]-center
			var r := a[j+1]-center
			var s := b[j+1]-center
			_face(tool,p,q,r,tint.darkened(rng.randf()*0.22))
			_face(tool,q,s,r,tint.lightened(rng.randf()*0.12))
			var core := Color("482d32")
			_face(tool,p,r,apex-center,core)
			_face(tool,s,q,apex-center,core)
		_face(tool,a[-1]-center,b[-1]-center,apex-center,base.lightened(0.35))
		_face(tool,a[0]-center,apex-center,b[0]-center,Color("3b3038"))
		var piece := MeshInstance3D.new()
		piece.mesh = tool.commit()
		piece.material_override = stone
		root.add_child(piece)
		piece.position = center
		piece.set_meta("rest",center)
	var ember := preload("models.gd").part(root,"ff842b",0,height*0.49,0,0.69,height*0.49,0.69,1.55)
	ember.name = "Ember"
	ember.visible = false
	return root

static func damage(node:Node3D,broken:bool) -> void:
	var ember := node.get_node("Ember")
	ember.visible = not broken
	for part in node.get_children():
		if part==ember:
			continue
		var center:Vector3 = part.get_meta("rest")
		var out := Vector3(center.x,0,center.z).normalized()
		if not broken:
			part.position = center+out*0.048
			part.scale = Vector3.ONE*0.96
			continue
		var index:int = part.get_index()
		var target := center+out*(0.43+0.21*(index%3))
		target.y = 0.045
		var t:Tween = part.create_tween().set_parallel()
		t.tween_property(part,"rotation",out.cross(Vector3.UP)*(1.3+index*0.4),0.38)
		t.tween_property(part,"scale",Vector3.ONE*0.33,0.2)
		t.tween_property(part,"position",center.lerp(target,0.55)+Vector3.UP*0.43,0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.chain().tween_property(part,"position",target,0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.chain().tween_property(part,"scale",Vector3.ONE*0.001,0.21)
	if broken:
		node.create_tween().tween_callback(node.queue_free).set_delay(0.62)
