extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	change_scene_to_file("res://fps.tscn")
	await scene_changed
	var g = current_scene
	g.testing = true
	g.set_physics_process(false)
	g.save_path = "res://.godot/duel-door.save"
	g.ledger.file_path = "res://.godot/duel-door.cfg"
	seed(86)
	g.begin(0)
	for floor_num in range(1,10):
		if floor_num>1:
			g.descend()
		var p = g.dungeon.keys().filter(func(k):return g.dungeon[k].mode=="Challenge Room")[0]
		var duel = floor_num%2==0
		assert(g.dungeon[p].guardians==duel)
		var d = g.DIRS.filter(func(v):return g.dungeon.has(p-v))[0]
		g.here = p-d
		g.room = g.dungeon[g.here].type
		g.dungeon[g.here].done = true
		g.hp = g.cap-1
		g.chamber()
		var edge = g.world(d)*g.bounds
		g.interact(edge)
		assert(g.barred and not g.passage.active())
		g.hp = 1 if duel else g.cap
		g.interact(edge)
		assert(not g.barred and g.passage.active())
		for j in 28:
			g._physics_process(1.0/60)
		assert(g.here==p and g.unlocked and not g.foes.size())
		assert(g.score.track==g.score.ROOMS["Challenge Room"])
		if not duel:
			continue
		g.requested = true
		g.interact(Vector3.ZERO)
		g.requested = false
		assert(not g.unlocked and g.foes.size()==1)
		assert(g.score.track==g.score.CHALLENGE)
		var first = g.foes[0].k
		assert(first in g.BOSSES)
		for j in 2:
			if j==1:
				g.resume_save()
				assert(g.score.track==g.score.CHALLENGE)
				assert(g.foes.size()==1 and g.foes[0].k!=first and g.foes[0].k in g.BOSSES)
			g.foes[0].hp = 0
			g._physics_process(1.0/60)
		assert(g.unlocked and g.dungeon[p].stage==4 and not g.next_depth)
		assert(g.score.track==g.score.ROOMS["Challenge Room"])
		assert(not g.Plan.challenge_locked(g.dungeon[p],g.cap,g.cap))
		await process_frame
	print("PASS: nine health gates, normal and boss entries, two guardians, wave reload and permanent clear")
	quit()
