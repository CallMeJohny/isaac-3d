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
	var sky_phase := 0
	var rewards := {}
	var balance := "--balance" in OS.get_cmdline_user_args()
	var lost := 0
	for i in 220000:
		if balance and (game.state=="end" or game.depth>2):
			print("Balance sample: floor ",game.depth,", HP ",game.hp,"/",game.cap,", kills ",game.kills,", damage events ",lost)
			quit()
			return
		if game.state=="end":
			assert(rewards.size()==9 and game.dungeon[game.here].has("boss_reward"))
			print("CAMPAIGN ",game.depth," ",game.seals," ",game.hp," ",game.kills)
			quit(0 if game.depth==game.DEPTHS.size() and game.seals==1 and game.hp>0 else 1)
			return
		if game.arena.get_instance_id()!=last_room:
			last_room = game.arena.get_instance_id()
			frames = 0
			print("Depth ",game.depth," ",game.here," ",game.room," ",game.dungeon[game.here].mode)
		# The final encounter has three distinct phases. A phase change confirms progress.
		if game.flight and sky_phase!=game.flight.phase:
			sky_phase = game.flight.phase
			frames = 0
		if game.next_depth and not rewards.has(game.depth):
			var prizes = game.dungeon[game.here].get("prizes",[])
			assert(prizes.filter(func(p):return p.has("boss_stage") and p.title!="").size()==1)
			rewards[game.depth] = true
		frames += 1
		if not balance:
			game.guard = 2.0 # Routing test only
		var before = game.hp
		game._physics_process(1.0/60)
		if game.hp<before and game.wash.color.a>=0.47:
			lost += 1
		if i%45==0:
			await process_frame
		if frames>6500:
			print("Navigation ",game.dungeon[game.here]," exits ",game.exits," bounds ",game.bounds," goal ",game.Plan.route(game.dungeon,game.here,game.keys)," keys ",game.keys," unlocked ",game.unlocked)
			print("Stalled ",game.cam.position," targets ",game.foes.size()," relic ",game.relic," drops ",game.loot_nodes.size()," routing ",game.routing)
			if game.loot_nodes.size():
				print(game.loot_nodes[0].position)
			quit(3)
			return
	quit(4)
