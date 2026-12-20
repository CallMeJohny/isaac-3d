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
	for index in range(1,9):
		assert(game.room==index)
		game.state = "play"
		for frame in 5400:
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
			if game.state!="play":
				break
			if frame%60==0:
				await process_frame
		print("Room ",index," hp ",game.hp," state ",game.state," items ",game.items)
		if game.state=="pick":
			key.physical_keycode = KEY_1
			key.keycode = KEY_1
			game._input(key)
		else:
			break
	var won = game.hp>0 and game.state=="end" and game.room==8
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
	quit(0 if won else 1)
