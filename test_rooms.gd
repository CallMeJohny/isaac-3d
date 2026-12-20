extends SceneTree

const Plan = preload("layout.gd")
func _initialize():
	run.call_deferred()

func run():
	seed(176)
	change_scene_to_file("res://fps.tscn")
	await scene_changed
	var game = current_scene
	game.set_physics_process(false)
	game.testing = true
	game.save_path = "res://.godot/room-test.save"
	for iteration in 100:
		var plan = Plan.generate(game.GIFTS_FPS.keys())
		var reached = [Vector2i.ZERO]
		var i = 0
		while i<reached.size():
			for d in Plan.DIRS:
				var p = reached[i]+d
				if plan.has(p) and p not in reached:
					reached.append(p)
			i += 1
		assert(reached.size()==14)
		assert(plan.values().filter(func(c):return c.gift!="").size() in [4,5])
		for mode in ["Sacrifice","Locked Vault","Blood Market","Rest Chamber"]:
			assert(plan.values().filter(func(c):return c.mode==mode).size()==1)
	game.begin(1)
	var e = InputEventKey.new()
	e.pressed = true
	e.physical_keycode = KEY_E
	for kind in ["Key","Blood"]:
		game.spawn_loot(Vector3.ZERO,kind)
		game.requested = false
		game.interact(Vector3.ZERO)
		assert(game.loot_nodes.size()==1)
		game._input(e)
		game.interact(Vector3.ZERO)
		assert(game.loot_nodes.is_empty())
	assert(game.keys==1 and game.blood==1)
	for p in game.dungeon:
		var c = game.dungeon[p]
		if c.mode not in ["Sacrifice","Locked Vault","Blood Market"]:
			continue
		game.here = p
		game.room = c.type
		game.chamber()
		game.hp = 2
		game.keys = 0
		game.blood = 0
		game._input(e)
		game.interact(c.altar)
		assert(c.gift!="")
		game.hp = 5
		game.blood = 3
		game.keys = 1
		game.requested = false
		game.interact(c.altar)
		assert(c.gift!="")
		game._input(e)
		game.interact(c.altar)
		assert(c.gift=="")
		assert(game.hp==(3 if c.mode=="Sacrifice" else 5))
		assert(game.keys==(0 if c.mode=="Locked Vault" else 1))
		assert(game.blood==(0 if c.mode=="Blood Market" else 3))
		game.resume_save()
		assert(game.dungeon[p].gift=="" and game.relic==null)
		await process_frame
	print("100 maps, key, blood, E-only collection, three trades and re-entry OK")
	quit()
