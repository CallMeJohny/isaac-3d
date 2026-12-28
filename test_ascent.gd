extends SceneTree

const Plan = preload("layout.gd")

func _initialize():
	run.call_deferred()

func capture(game, title):
	if "--capture" not in OS.get_cmdline_user_args():
		return
	game.refresh()
	await create_timer(0.9).timeout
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
	var game = current_scene
	game.set_physics_process(false)
	game.testing = true
	game.save_path = "res://.godot/ascent.save"
	seed(411)
	for i in 100:
		var plan = Plan.generate(["A","B","C","D","E","F"])
		var bosses = plan.keys().filter(func(p): return plan[p].type==6)
		assert(bosses.size()==1)
		var roll := i/100.0
		var initial = plan.size()
		var odds := Vector2(0.25,0.5)
		var revealed = Plan.reveal_shrine(plan,bosses[0],roll,odds)
		assert(revealed==("angel" if roll<0.25 else ("devil" if roll<0.75 else "")))
		var repeated = Plan.reveal_shrine(plan,bosses[0],0.0,odds)
		assert(repeated=="")
		assert(plan.size()==initial+int(roll<0.75))
		assert(plan.values().any(func(c):return c.mode=="Devil Room")== (roll>=0.25 and roll<0.75))
	game.begin(0)
	var boss = game.dungeon.find_key(game.dungeon.values().filter(func(c):return c.type==6)[0])
	game.here = boss
	game.room = 6
	game.chamber()
	assert(game.score.track==game.score.BOSS)
	assert(game.foes.filter(func(e):return e.k in game.BOSSES).size()==1)
	var d = game.exits[0]
	game.cam.position = d*(game.bounds-Vector3(5,0,5))+Vector3.UP*1.52
	game.cam.look_at(d*game.bounds+Vector3.UP*1.52)
	await capture(game,"locked-door")
	# Force a successful roll for the round trip, independent of random loot.
	Plan.reveal_shrine(game.dungeon,boss,0.01,Vector2(1,0))
	game.foes[0].hp = 0
	game._physics_process(1.0/60)
	assert(game.next_depth and game.foes.is_empty() and game.arena.has_node("Trapdoor"))
	var angel = game.dungeon.find_key(game.dungeon.values().filter(func(c): return c.mode=="Angel Room")[0])
	var direction = game.world(angel-boss)
	game.cam.position = Vector3(0,2.4,4)
	game.cam.look_at(Vector3.ZERO)
	await capture(game,"hatch")
	game.cam.position = direction*(game.bounds-Vector3(6,0,6))+Vector3.UP*1.52
	game.cam.look_at(direction*game.bounds+Vector3.UP*1.52)
	await capture(game,"angel-door")
	game.state = "map"
	await capture(game,"ascent-map")
	game.state = "play"
	walk_through(game,direction*game.bounds)
	assert(game.score.track==game.score.SHRINES["Angel Room"])
	assert(game.here==angel and game.exits.size()==1 and game.foes.is_empty() and game.relic)
	await capture(game,"chapel")
	game.requested = true
	game.interact(Vector3.ZERO)
	game.resume_save()
	assert(game.score.track==game.score.SHRINES["Angel Room"])
	assert(not game.score.last_played.has("angel_spawn"))
	assert(game.shield and not game.relic and game.items.count(Plan.FEATHER)==1)
	game.guard = 0
	var health = game.hp
	game.hit(1)
	assert(not game.shield and game.hp==health)
	walk_through(game,-direction*game.bounds)
	assert(game.score.track==game.score.FLOORS[game.depth-1])
	assert(game.here==boss and game.next_depth and game.arena.has_node("Trapdoor"))
	game.requested = false
	game.altitude = 1.0
	game.interact(Vector3.ZERO)
	assert(game.falling==0)
	game.altitude = 0.0
	game.interact(Vector3.ZERO)
	assert(game.falling>0)
	for i in 170:
		game._physics_process(1.0/60)
	assert(game.depth==2 and game.shield and game.here==Vector2i.ZERO)
	assert(game.unlocked and game.foes.is_empty())
	boss = game.dungeon.find_key(game.dungeon.values().filter(func(c):return c.type==6)[0])
	game.here = boss
	game.room = 6
	game.chamber()
	assert(game.score.track==game.score.BOSS)
	assert(game.shrines.reveal(game,0.01)=="devil")
	assert(game.shrines.first_skipped)
	game.foes[0].hp = 0
	game._physics_process(1.0/60)
	var devil = game.dungeon.find_key(game.dungeon.values().filter(func(c):return c.mode=="Devil Room")[0])
	direction = game.world(devil-boss)
	game.cam.position = direction*(game.bounds-Vector3(6,0,6))+Vector3.UP*1.52
	game.cam.look_at(direction*game.bounds+Vector3.UP*1.52)
	await capture(game,"devil-door")
	walk_through(game,direction*game.bounds)
	assert(game.score.track==game.score.SHRINES["Devil Room"])
	assert(game.here==devil and game.exits.size()==1 and game.stalls.size()==2)
	assert(not game.shrines.first_skipped and not game.shrines.bought)
	game.cam.position = Vector3(0,1.56,5.25)
	game.cam.look_at(Vector3(0,1.9,0))
	await capture(game,"devil-room")
	var damage = game.power()
	game.cap = 2
	assert(not game.can_buy(0))
	game.cap = 10
	var balance = game.coins
	for i in [0,1]:
		game.requested = true
		game.interact(game.stalls[i].position)
		game.resume_save()
	assert(game.stalls.is_empty() and game.coins==balance and game.cap==7 and game.hp<=7)
	assert(game.power()>damage and "Soul Tithe" in game.items)
	assert(game.shrines.bought and not game.shrines.hurt)
	walk_through(game,-direction*game.bounds)
	assert(game.score.track==game.score.FLOORS[game.depth-1])
	assert(game.here==boss and game.next_depth)
	# Exercise the real clearance event, including the no-shrine branch.
	for expected in ["clear","devil_spawn","angel_spawn"]:
		game.begin(0)
		if expected=="devil_spawn":
			game.depth = 2
		elif expected=="angel_spawn":
			game.depth = 5
			game.shrines.restore({shrines={last_depth=2,first_skipped=true}})
		game.here = game.dungeon.find_key(game.dungeon.values().filter(func(c):return c.type==6)[0])
		game.room = 6
		game.chamber()
		for enemy in game.foes:
			enemy.node.queue_free()
		game.foes.clear()
		game.score.last_played.clear()
		game._physics_process(1.0/60)
		assert(game.dungeon[game.here].has("angel_roll")==(expected!="clear"))
		for cue in ["angel_spawn","devil_spawn","clear"]:
			assert(game.score.last_played.has(cue)==(cue==expected))
		game.score.last_played.clear()
		game.resume_save()
		game._physics_process(1.0/60)
		assert(not game.score.last_played.has(expected))
	print("PASS: both shrine stingers and ordinary clear, no replay after restore")
	print("PASS: Devil Room, both trades, persistence and return")
	print("PASS: angel rolls, boss, hatch, chapel, save, ward, descent")
	quit()
