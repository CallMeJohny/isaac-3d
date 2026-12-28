extends SceneTree

var game

func _initialize():
	run.call_deferred()

func shot(title):
	if "--capture" not in OS.get_cmdline_user_args():
		return
	game.refresh()
	await create_timer(0.35).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.godot/"+title+".png")

func walk_through(scene,feet):
	scene.interact(feet)
	for frame in 30:
		if not scene.passage.active():
			return
		scene._physics_process(1.0/60)
	assert(false,"Door transition timed out")

func run():
	change_scene_to_file("res://fps.tscn")
	await scene_changed
	game = current_scene
	game.set_physics_process(false)
	game.testing = true
	game.save_path = "res://.godot/trials.save"
	seed(176)
	game.begin(0)
	if not game.dungeon.values().any(func(c):return c.mode=="Library"):
		var added = game.Plan.annex(game.dungeon,"Library",158,game.GIFTS_FPS.keys())
		assert(added)
	for mode in ["Gold Room","Shop","Library"]:
		var dest = game.dungeon.keys().filter(func(p):return game.dungeon[p].mode==mode)[0]
		var d = game.DIRS.filter(func(v):return game.dungeon.has(dest-v))[0]
		var origin = dest-d
		game.here = origin
		game.room = game.dungeon[origin].type
		game.dungeon[origin].done = true
		game.chamber()
		var way = game.world(d)
		game.cam.position = way*(game.bounds-Vector3(6,0,6))+Vector3.UP*1.52
		game.cam.look_at(way*game.bounds+Vector3.UP*1.6)
		await shot(mode+"-lock")
		game.keys = 0
		walk_through(game,way*game.bounds)
		assert(game.here==origin)
		game.keys = 1
		walk_through(game,way*game.bounds)
		assert(game.here==dest and game.keys==0)
		game.resume_save()
		assert(game.dungeon[dest].opened and not game.Plan.needs_key(game.dungeon[dest]))
		walk_through(game,-way*game.bounds)
		assert(game.here==origin)
		walk_through(game,way*game.bounds)
		assert(game.here==dest and game.keys==0)
	game.here = game.dungeon.keys().filter(func(p):return game.dungeon[p].get("trial",-1)==5)[0]
	game.room = 1
	game.entry = Vector2i.ZERO
	for variant in [5,6]:
		var cell = game.dungeon[game.here]
		cell.erase("progress")
		cell.done = false
		cell.trial = variant
		cell.pattern = variant-5
		game.chamber()
		var features = game.features
		assert(not game.unlocked and game.foes.is_empty())
		game.cam.position = Vector3(0,2.4,8)
		game.cam.look_at(Vector3.ZERO)
		await shot("trial"+str(variant))
		var rock = features.rocks.keys()[0]
		assert(game.is_blocked(rock-Vector3.UP*0.4,true))
		assert(game.is_blocked(rock-Vector3.UP*0.4,true))
		assert(not game.is_blocked(rock-Vector3.UP*0.4))
		game.resume_save()
		features = game.features
		assert(not features.rocks.has(rock))
		for hazard in features.hazards:
			if hazard.get("phase",-1)>=0:
				features.board.clock = 2.0 if hazard.phase==0 else 0.3
			# Probe each trap independently. A dead player ignores further hits.
			game.hp = game.cap
			game.guard = 0
			var health = game.hp
			game.altitude = 1.1
			features.tick(game,hazard.pos)
			assert(game.hp==health)
			game.altitude = 0
			features.tick(game,hazard.pos)
			assert(game.hp==health-1)
			if hazard.kind=="pit":
				assert(features.fall_time>0)
				features.recover(game,0.5)
				assert(game.cam.position==features.spawn)
		# Discard the deliberate damage from testing every hazard before the route.
		game.resume_save()
		features = game.features
		game.auto_run = true
		for frame in 900:
			game._physics_process(1.0/60)
			if game.unlocked:
				break
		print("Puzzle ",variant," ",game.cam.position," remaining ",features.plates.size()," HP ",game.hp)
		assert(game.unlocked and features.plates.is_empty())
		game.auto_run = false
		game.resume_save()
		assert(game.unlocked and game.features.plates.is_empty())
	print("PASS: locks, rocks, hazards, jumping, plate puzzles and persistence")
	quit()
