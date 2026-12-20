extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	seed(345)
	change_scene_to_file("res://forest.tscn")
	await scene_changed
	var game = current_scene
	var key := InputEventKey.new()
	key.pressed = true
	key.keycode = KEY_ESCAPE
	game._input(key)
	assert(game.state=="pause")
	game._input(key)
	assert(game.state=="ready")
	game.set_physics_process(false)
	for i in 3:
		game.equip(i)
		game.cooldown = 0
		game.step(0.016,Vector3.ZERO,Vector3.RIGHT)
	game.equip(0)
	var visited = []
	for turn in 70:
		visited.append(game.here)
		game.state = "play"
		for frame in 5400:
			if game.foes.is_empty():
				break
			var p = game.hero.position
			var target = game.foes[0].node.position
			for e in game.foes:
				if p.distance_to(e.node.position)<p.distance_to(target):
					target = e.node.position
			var dir = p.direction_to(target)
			var move = dir.cross(Vector3.UP)
			if p.distance_to(target)<3:
				move -= dir
			if p.length()>4:
				move -= p.normalized()*1.5
			game.step(1.0/60,move.normalized(),dir)
			if game.state=="end":
				break
			if frame%60==0:
				await process_frame
		print(game.here," hp ",game.hp," seals ",game.seals," items ",game.items.size())
		if game.state=="end" or not game.foes.is_empty():
			break
		# Use real trigger checks for pickup and unlocked doors.
		game.hero.position = Vector3.ZERO
		game.travel()
		var queue = [game.here]
		var first = {game.here:Vector2i.ZERO}
		var step_dir = Vector2i.ZERO
		while not queue.is_empty():
			var p = queue.pop_front()
			if p not in visited:
				step_dir = first[p]
				break
			for d in game.DIRS:
				if game.cells.has(p+d) and not first.has(p+d):
					queue.append(p+d)
					first[p+d] = d if p==game.here else first[p]
		if not step_dir:
			break
		var prev = game.here
		game.hero.position = game.world(step_dir)*Vector3(9.5,0,5.5)
		game.travel()
		assert(game.here==prev+step_dir)
		await process_frame
	var won = game.hp>0 and game.state=="end" and game.seals==2
	key.keycode = KEY_R
	game._input(key)
	await scene_changed
	assert(current_scene.room==1 and current_scene.hp==8)
	current_scene.guard = 0
	current_scene.hp = 1
	current_scene.hurt()
	current_scene.step(0.016,Vector3.ZERO,Vector3.ZERO)
	assert(current_scene.state=="end")
	print("Restart and defeat OK. Victory: ",won)
	await create_timer(0.35).timeout
	quit(0 if won else 1)
