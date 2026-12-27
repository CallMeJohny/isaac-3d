extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	change_scene_to_file("res://fps.tscn")
	await scene_changed
	var g = current_scene
	g.set_physics_process(false)
	g.testing = true
	g.save_path = "res://.godot/treasury-check.save"
	g.ledger.file_path = "res://.godot/treasury-check.cfg"
	seed(168)
	g.begin(0)
	g.here = g.dungeon.keys().filter(func(k):return g.dungeon[k].mode=="Gold Room")[0]
	var cell = g.dungeon[g.here]
	g.room = cell.type
	g.chamber()
	assert(g.unlocked and g.relic and g.features.hazards.is_empty())
	var reward = cell.gift
	var shots := "--capture" in OS.get_cmdline_user_args()
	g.auto_run = true
	for variant in 3:
		for n in [1,2]:
			for d in g.DIRS:
				g.entry = d
				g.hp = g.cap
				cell.done = false
				cell.gift = reward
				cell.variant = variant
				cell.challenge = n
				cell.erase("progress")
				g.chamber()
				assert(not g.relic and g.features.plates.size()==n)
				for area in g.features.hazards:
					assert(not g.features.Hazards.contains(area,g.cam.position,.6))
					assert(not g.features.Hazards.contains(area,Vector3.ZERO,1.05))
				if shots and n==2 and d==g.DIRS[0]:
					var saved = g.cam.transform
					g.cam.position = Vector3(0,4.87,5.25)
					g.cam.look_at(Vector3(0,0,-.8))
					g.refresh()
					await process_frame
					await RenderingServer.frame_post_draw
					root.get_texture().get_image().save_png("res://.godot/env-gold%d.png"%variant)
					g.cam.transform = saved
				var health = g.hp
				for frame in 800:
					g._physics_process(1.0/60)
					if g.unlocked:
						break
				if not g.unlocked or health!=g.hp:
					print("FAIL ",variant," ",n," ",d," ",g.cam.position," HP ",g.hp,"/",health," plates ",g.features.plates.size())
					quit(1)
					return
				assert(cell.done and g.relic)
				for h in g.features.hazards:
					assert(h.kind=="retracted")
				await process_frame
	g.auto_run = false
	cell.done = false
	cell.progress = {Vector3(-3.7,1,-1.7):1}
	cell.variant = 2
	g.chamber()
	assert(g.features.plates.size()==1)
	g.remember()
	g.resume_save()
	assert(g.features.plates.size()==1 and not g.unlocked and not g.relic)
	for voice in g.score.players+g.score.voices:
		voice.stop()
	await create_timer(.3).timeout
	print("PASS: free floor, all six treasury layouts from all four entrances, legacy switch and reload")
	quit()
