extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	change_scene_to_file("res://fps.tscn")
	await scene_changed
	var game = current_scene
	game.testing = true
	game.save_path = "res://.godot/crypt-menu-test.save"
	assert(game.state=="menu")
	for i in 3:
		game.menu.select(i)
		await process_frame
		game.begin(i)
		assert(game.state=="play" and game.hp==[10,7,9][i])
		var key = InputEventKey.new()
		key.pressed = true
		key.keycode = KEY_ESCAPE
		game._input(key)
		assert(game.state=="pause")
		game._input(key)
		assert(game.state=="play")
		game.hp = 1
		game.resume_save()
		assert(game.hp==game.cap and game.role==i)
		game.finish("End")
		assert(game.read_save().is_empty())
		game.chamber(true)
		game.menu.home()
		await process_frame
		print("Menu OK ",i)
	quit()
