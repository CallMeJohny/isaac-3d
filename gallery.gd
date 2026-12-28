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
	if "--title-only" in OS.get_cmdline_user_args():
		quit()
		return
	if "--readme" in OS.get_cmdline_user_args() or "--music-only" in OS.get_cmdline_user_args():
		await readme(game)
		quit()
		return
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
			game.cam.look_at(Vector3.UP*0.7)
			await shot("altar")
			break
	game.spawn_loot(Vector3(-0.49,0,2.1),"Key",false)
	game.spawn_loot(Vector3(0.51,0,2.1),"Coin",false)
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

func preview(name):
	await create_timer(0.18).timeout
	await RenderingServer.frame_post_draw
	var path = "res://docs/screenshots/"+name+".jpg"
	assert(root.get_texture().get_image().save_jpg(path,0.92)==OK)

func gold_room(game):
	game.start_lab(0,1,"Gold Room",[])
	game.omens.curse = ""
	game.cam.position = Vector3(0,1.56,3.8)
	game.cam.look_at(Vector3.UP*.88)
	game.ledger.toast_time = 0
	game.refresh()
	await preview("gold")

func readme(game):
	game.testing = true
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://docs/screenshots"))
	var player = game.menu.open_music()
	player.choose(player.tracks.find(game.score.SHRINES["Angel Room"]))
	await preview("soundtrack")
	player.close()
	if "--music-only" in OS.get_cmdline_user_args():
		for voice in game.score.players:
			voice.stop()
		await create_timer(.3).timeout
		return
	game.menu.select(6)
	await preview("vessels")
	for row in [[8,"synapse",7],[9,"reflection",0],[8,"The Vigil",6],[1,"Crossfire",4]]:
		game.start_lab(row[2],row[0],row[1],[])
		game.omens.curse = ""
		if game.foes.size():
			var e = game.foes[0]
			e.node.position = Vector3.ZERO
			e.node.rotation.y = 0
			game.cam.position = Vector3(2.5,1.61,6.8)
			game.cam.look_at(Vector3.UP*1.53)
		elif row[1]=="The Vigil":
			game.cam.position = Vector3(1,5.25,7)
			game.cam.look_at(Vector3.ZERO)
			game.features.tick(game,Vector3(0,0,6),0.84)
		else:
			game.cam.position = Vector3(0,5.25,7)
			game.cam.look_at(Vector3.ZERO)
		game.ledger.toast_time = 0
		game.refresh()
		await preview("vigil" if row[1]=="The Vigil" else row[1].to_lower())
	for mode in ["Library","Shop","Sacrifice","Challenge Room"]:
		game.start_lab(0,3 if mode=="Challenge Room" else 2,mode,[])
		game.omens.curse = ""
		game.cam.position = Vector3(0,2.1,5.5)
		game.cam.look_at(Vector3.UP*1.36)
		if mode=="Shop":
			game.cam.position = Vector3(0,3.7,5.48)
			game.cam.look_at(Vector3.UP*0.91)
		if mode=="Challenge Room":
			var cell = game.dungeon[game.here]
			cell.variant = 95
			for key in ["bait","prizes","chests","chest_count"]:
				cell.erase(key)
			game.chamber()
			game.cam.position = Vector3(0,2.4,6.8)
			game.cam.look_at(Vector3.UP*0.9)
		game.ledger.toast_time = 0
		game.refresh()
		await preview(mode.get_slice(" ",0).to_lower())
	for row in [[1,"Split River","river"],[2,"The Anvil","gate"]]:
		game.start_lab(0,row[0],row[1],[])
		game.omens.curse = ""
		var cell = game.dungeon[game.here]
		cell.variant = 0
		game.Plan.Formations.assign(cell,cell.formation)
		game.chamber()
		game.cam.position = Vector3(0,4.4,game.bounds.z-1.6)
		game.cam.look_at(Vector3.ZERO)
		game.ledger.toast_time = 0
		game.refresh()
		await preview(row[2])
	await gold_room(game)
	game.start_lab(0,1,"Heart Gallery",[])
	for kind in game.vitality.HEARTS.slice(2):
		game.vitality.collect(game,kind)
	game.cam.position = Vector3(0,1.52,5.5)
	game.cam.look_at(Vector3(0,.64,1))
	game.hint = ""
	game.ledger.toast_time = 0
	game.refresh()
	await preview("hearts")
	game.start_lab(0,10,"",["Fang","Split","Ratchet"])
	game.ledger.toast_time = 0
	game.flight.stage_time = -1.6
	game.flight._intro(game)
	await preview("sky")
	game.flight.skip(game)
	game.photo = false
	game.foes[0].hp *= .61
	for i in 135:
		game._physics_process(1.0/60)
	game.cam.look_at(game.flight.core+Vector3.UP*2.7)
	game.refresh()
	await preview("custodian")
	for voice in game.score.players+game.score.voices:
		voice.stop()
	await create_timer(0.35).timeout
