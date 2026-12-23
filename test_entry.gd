extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	change_scene_to_file("res://fps.tscn")
	await scene_changed
	var game = current_scene
	game.set_physics_process(false)
	game.testing = true
	game.save_path = "res://.godot/entry-check.save"
	seed(417)
	game.begin(0)
	var checked := 0
	for floor_number in range(1,10):
		game.depth = floor_number
		game.here = Vector2i.ZERO
		game.room = 1
		game.entry = Vector2i.ZERO
		game.chamber()
		if not game.foes.is_empty() or not game.unlocked or not game.features.hazards.is_empty():
			return fail("Unsafe starting room",game)
		game.here = game.dungeon.keys().filter(func(p):return game.dungeon[p].get("trial",-1)==0)[0]
		for d in game.DIRS:
			game.entry = d
			game.room = 6 if d==Vector2i.DOWN else 1
			var cell = game.dungeon[game.here]
			cell.type = game.room
			cell.shape = [Vector3(2.4,1,0.92),Vector3(1.2,1,2.5),Vector3(2,1,2),Vector3(1.65,1,2.75)][game.DIRS.find(d)]
			game.chamber()
			var eye = game.cam.position
			var feet = Vector3(eye.x,0,eye.z)
			if -game.cam.basis.z.dot(game.world(d))<0.99 or not game.wall_limit(eye,0.45).is_equal_approx(eye):
				return fail("Entry direction or obstacle",game)
			var positions := []
			for e in game.foes:
				var p = e.node.position
				if p.distance_to(feet)<5+e.r or not game.wall_limit(p,e.r).is_equal_approx(p):
					return fail("Unsafe spawn",game)
				for other in positions:
					if other.distance_to(p)<1.5:
						return fail("Overlapping spawns",game)
				positions.append(p)
			var health = game.hp
			for frame in 30:
				game._physics_process(1.0/60)
			if not game.shots.is_empty() or game.hp!=health:
				return fail("Early attack",game)
			var first = game.foes.front()
			first.node.position = feet
			game.entry_delay = 0
			game._physics_process(1.0/60)
			var separation = first.node.position-feet
			separation.y = 0
			if separation.length()<game.body_clearance(first)-0.001 or not game.cam.position.is_equal_approx(eye) or game.hp!=health:
				return fail("Camera overlap or missing protection",game)
			checked += 1
			await process_frame
	print("Entry checks passed: ",checked)
	quit()

func fail(reason,game):
	push_error([reason,game.depth,game.entry])
	quit(1)
