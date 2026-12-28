extends SceneTree

func _initialize():
	run.call_deferred()

func walk(g,d):
	g.interact(g.world(d)*g.bounds)
	assert(g.passage.active())
	g.passage.advance(.2)
	g.passage.advance(.25)
	assert(not g.passage.active())

func check_room(g,gift):
	assert(g.unlocked and not g.exits.is_empty() and g.foes.is_empty())
	assert(g.features.hazards.is_empty() and g.features.plates.is_empty() and not g.features.puzzle)
	assert(g.relic and g.relic.position==Vector3.ZERO and g.dungeon[g.here].gift==gift)

func run():
	change_scene_to_file("res://fps.tscn")
	await scene_changed
	var g = current_scene
	g.set_physics_process(false)
	g.testing = true
	g.verified = true
	g.save_path = "res://.godot/treasury-check.save"
	g.ledger.file_path = "res://.godot/treasury-check.cfg"
	seed(168)
	g.begin(0)
	for floor_num in range(1,10):
		if floor_num>1:
			g.descend()
		assert(g.depth==floor_num)
		var gold = g.dungeon.keys().filter(func(k):return g.dungeon[k].mode=="Gold Room")[0]
		var d = g.DIRS.filter(func(step):return g.Plan.connected(g.dungeon,gold,gold-step))[0]
		var cell = g.dungeon[gold]
		assert(g.Plan.needs_key(cell) and not cell.has("challenge"))
		var gift = cell.gift
		assert(gift!="")
		g.here = gold-d
		g.room = g.dungeon[g.here].type
		g.dungeon[g.here].done = true
		g.chamber()
		g.keys = 0
		g.interact(g.world(d)*g.bounds)
		assert(not g.passage.active() and g.Plan.needs_key(cell))
		g.keys = 1
		walk(g,d)
		assert(g.here==gold and g.keys==0 and not g.Plan.needs_key(cell))
		check_room(g,gift)
		walk(g,-d)
		walk(g,d)
		check_room(g,gift)
		# Older runs could be saved halfway through one or two switches.
		cell.done = false
		cell.challenge = 1+floor_num%2
		cell.progress = {Vector3(-3.7,1,-1.7):1}
		g.remember()
		g.resume_save()
		check_room(g,gift)
		assert(not g.dungeon[gold].has("challenge") and not g.dungeon[gold].has("progress"))
		assert(g.keys==0)
		g.requested = true
		g.interact(Vector3.ZERO)
		g.requested = false
		assert(gift in g.history)
		var left = g.dungeon[gold].gift
		assert(left!=gift)
		g.resume_save()
		assert(g.dungeon[gold].gift==left and g.unlocked)
		await process_frame
	for voice in g.score.players+g.score.voices:
		voice.stop()
	await create_timer(.3).timeout
	print("PASS: nine Gold Rooms, one key, free return, immediate tray, old switches, pickup and reload")
	quit()
