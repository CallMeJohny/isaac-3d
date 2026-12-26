extends SceneTree
# Regenerate with Godot --script bake_catalog.gd after changing catalog order.
const Catalog = preload("catalog.gd")
const M = preload("models.gd")
const SIDE = 14
const PIXELS = 112

func _initialize():
	bake.call_deferred()

func bake():
	seed(27)
	var view := SubViewport.new()
	view.size = Vector2i.ONE*SIDE*PIXELS
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	root.add_child(view)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = SIDE
	cam.position.z = 8
	view.add_child(cam)
	for i in 2:
		var light := DirectionalLight3D.new()
		light.rotation_degrees = [Vector3(-36,-38,0),Vector3(-15,132,0)][i]
		light.light_energy = [1.32,1.9][i]
		light.light_color = [Color("ffe5cd"),Color("94ddff")][i]
		view.add_child(light)
	var omens = preload("omens.gd").new()
	var relics = preload("relics.gd")
	var names = load("fps.gd").GIFTS_FPS.keys()+omens.GLYPHS.keys()+Catalog.NOTES.keys()
	assert(names.size()<=SIDE*SIDE)
	for i in names.size():
		var key = names[i]
		var holder := Node3D.new()
		view.add_child(holder)
		var art := Node3D.new()
		holder.add_child(art)
		if key in Catalog.NOTES:
			var enemy = Catalog.Enc.build(key)
			preload("carapace.gd").dress(enemy,key)
			art.add_child(enemy)
			if key=="burrower":
				enemy.body.visible = true
				enemy.body.position.y = 0
				enemy.marker.visible = false
			art.rotation = Vector3(0.19,-0.36,0)
		elif key in omens.GLYPHS:
			omens.place({arena=art,here=Vector2i.RIGHT},{sigil=key})
			omens.pickup.get_child(-1).free()
		elif key=="Seraph Feather":
			preload("ascension.gd").gift(art)
		else:
			relics._sculpt(art,key,relics.HUES[key])
			art.rotation.y = -0.22
		var bounds := AABB()
		for node in art.find_children("*","MeshInstance3D",true,false):
			if node.mesh and node.is_visible_in_tree():
				var box = node.global_transform*node.get_aabb()
				bounds = box if bounds.size==Vector3.ZERO else bounds.merge(box)
		assert(bounds.size!=Vector3.ZERO,str(key))
		holder.scale = Vector3.ONE*0.94/maxf(bounds.size.x,bounds.size.y)
		var offset = (SIDE-1)*0.5
		holder.position = Vector3(i%SIDE-offset,offset-floori(i/float(SIDE)),0)-bounds.get_center()*holder.scale
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var err = view.get_texture().get_image().save_png("res://codex_icons.png")
	print("Baked ",names.size()," icons: ",err)
	quit(err)
