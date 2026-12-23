extends SceneTree
const E = preload("encounters.gd")
const V = preload("vault.gd")
const A = preload("arena.gd")
const D = preload("depth_effects.gd")

func _initialize():
	run.call_deferred()

func run():
	var cam = Camera3D.new()
	root.add_child(cam)
	cam.fov = 58
	cam.position = Vector3(0,1.56,5.4)
	cam.rotation.x = -0.07
	var stage
	for i in 4:
		if stage:
			stage.free()
		stage = A.new()
		root.add_child(stage)
		stage.setup(4,[],false)
		stage.doors([Vector3.FORWARD],false)
		var style = [4,5,6,7][i]
		if style<6:
			V.build(stage,2,style)
		else:
			D.scenery(stage,style)
		var light = OmniLight3D.new()
		stage.add_child(light)
		light.position = Vector3(0,2.7,2.1)
		light.light_energy = 3.8
		light.omni_range = 10
		light.light_color = [Color("ffb486"),Color("bbceff"),Color("9ff9ff"),Color("ffd086")][i]
		var cast = [["spool","puppet","mimic"],["guard","ram","lancer"],["miner","regent","prism"],["bellman","toll","drowned"]][i]
		for j in 3:
			var n = E.build(cast[j])
			stage.add_child(n)
			n.position = Vector3((j-1)*2.65,0,1.2 if j!=1 else -1.5)
			n.rotation.y = (1-j)*0.4
		var coin = preload("loot.gd").build(stage,"Coin")
		coin.position = Vector3(-0.88,0,2.7)
		await create_timer(0.7).timeout
		await RenderingServer.frame_post_draw
		print("Shot ",i," ",root.get_texture().get_image().save_png("res://cast%d.png"%i))
	quit()
