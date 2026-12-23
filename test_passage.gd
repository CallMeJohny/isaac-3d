extends SceneTree

var game

func _initialize():
	run.call_deferred()

func capture(title):
	if "--capture" not in OS.get_cmdline_user_args():
		return
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.godot/"+title+".png")

func check_frontier():
	var expected := {}
	for p in game.dungeon:
		if p==game.here or game.dungeon[p].done:
			expected[p] = true
			for d in game.DIRS:
				if game.Plan.connected(game.dungeon,p,p+d):
					expected[p+d] = true
	assert(game.map_ui.layout.size()==expected.size())
	for p in expected:
		assert(game.map_ui.layout.has(p))
		assert(game.map_ui.unexplored.has(p)==(p!=game.here and not game.dungeon[p].done))

func run():
	change_scene_to_file("res://fps.tscn")
	await scene_changed
	game = current_scene
	game.set_physics_process(false)
	game.testing = true
	game.save_path = "res://.godot/passage-test.save"
	seed(452)
	game.begin(0)
	var atlas = game.map_ui
	check_frontier()
	assert(atlas.unexplored.size()==game.exits.size())
	await capture("first-room")
	var d = game.exits[0]
	game.keys = 1
	game.cam.position = d*(game.bounds-Vector3.ONE)+Vector3.UP*1.52
	game.cam.look_at(d*game.bounds+Vector3.UP*1.52)
	game.interact(d*game.bounds)
	assert(game.passage.active() and game.here==Vector2i.ZERO)
	var elapsed = game.elapsed
	var hp = game.hp
	for i in 26:
		if game.passage.active():
			game._physics_process(1.0/60)
		if i==5:
			assert(game.here==Vector2i.ZERO)
		if i==12:
			assert(game.here!=Vector2i.ZERO and game.passage.active())
	assert(not game.passage.active() and game.elapsed==elapsed and game.hp==hp)
	assert(game.entry_delay==0.55 and game.guard==1.25)
	check_frontier()
	game.resume_save()
	check_frontier()
	game.state = "map"
	game.refresh()
	assert(atlas.expanded)
	check_frontier()
	await capture("exploration")
	game.state = "play"
	game.depth = 2
	game.falling = 0.001
	for i in 104:
		game._physics_process(1.0/60)
	assert(game.depth==3 and game.passage.active())
	check_frontier()
	await capture("depth-three")
	for i in 65:
		game._physics_process(1.0/60)
	assert(not game.passage.active() and game.depth==3)
	assert(game.read_save().depth==3)
	if game.score.playback:
		for voice in game.score.players+game.score.voices:
			voice.stop()
		await create_timer(0.35).timeout
	print("PASS: progressive atlas, door timing, protected arrival, save and depth card")
	quit()
