extends SceneTree
# Capture reproducible in-engine examples without touching the player's save.
func _initialize():
	gallery.call_deferred()

func shot(file):
	await create_timer(0.25).timeout
	await RenderingServer.frame_post_draw
	var frame = root.get_texture().get_image()
	print(file, " ", frame.save_png("res://"+file+".png"))

func gallery():
	seed(99)
	change_scene_to_file("res://fps.tscn")
	await scene_changed
	var game = current_scene
	game.set_physics_process(false)
	game.photo = true
	await shot("title")
	game.begin(0)
	game.refresh()
	await shot("fps")
	game.state = "map"
	game.refresh()
	await shot("map")
	game.state = "play"
	for p in game.dungeon:
		if game.dungeon[p].mode=="Sacrifice":
			game.here = p
			game.room = game.dungeon[p].type
			game.chamber()
			game.cam.look_at(game.relic.position+Vector3.UP*1.3)
			await shot("altar")
			break
	game.spawn_loot(Vector3(-0.49,0,2.1),"Key",false)
	game.spawn_loot(Vector3(0.51,0,2.1),"Blood",false)
	game.cam.look_at(Vector3(0,0,2.1))
	await shot("loot")
	for layer in [2,3]:
		game.depth = layer
		for p in game.dungeon:
			if game.dungeon[p].type==6:
				game.here = p
				game.room = 6
				game.chamber()
				game.hint = game.DEPTHS[layer-1]
				game.refresh()
				await shot("depth"+str(layer))
				break
	quit()
