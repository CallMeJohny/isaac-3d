extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	change_scene_to_file("res://fps.tscn")
	await scene_changed
	var game = current_scene
	game.set_physics_process(false)
	game.testing = true
	game.auto_run = true
	game.save_path = "res://.godot/campaign-check.save"
	seed(99)
	game.begin(0)
	var last_room := -1
	var frames := 0
	for i in 42000:
		if game.state=="end":
			print("CAMPAIGN ",game.depth," ",game.seals," ",game.hp," ",game.kills)
			quit(0 if game.depth==3 and game.seals==2 and game.hp>0 else 1)
			return
		if game.arena.get_instance_id()!=last_room:
			last_room = game.arena.get_instance_id()
			frames = 0
			print("Depth ",game.depth," ",game.here," ",game.room," ",game.dungeon[game.here].mode)
		frames += 1
		game._physics_process(1.0/60)
		if i%45==0:
			await process_frame
		if frames>2100:
			print("Stalled ",game.cam.position," targets ",game.foes.size()," relic ",game.relic," drops ",game.loot_nodes.size()," routing ",game.routing)
			if game.loot_nodes.size():
				print(game.loot_nodes[0].position)
			quit(3)
			return
	quit(4)
