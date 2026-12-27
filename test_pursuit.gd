extends SceneTree

const Hazards = preload("hazards.gd")
const ROCK := Vector3(0,1.3,0)

func _initialize():
	run.call_deferred()

func run():
	change_scene_to_file("res://fps.tscn")
	await scene_changed
	var g = current_scene
	g.set_physics_process(false)
	g.testing = true
	g.save_path = "res://.godot/pursuit-test.save"
	g.ledger.file_path = "res://.godot/pursuit-test.cfg"
	seed(417)
	g.begin(0)
	g.here = g.dungeon.keys().filter(func(p):return g.dungeon[p].get("trial",-1)==0)[0]
	g.room = 1
	g.dungeon[g.here].type = 1
	g.dungeon[g.here].shape = Vector3(1.3,1,1.5)
	g.chamber()
	g.dungeon[g.here].formation = 0
	g.features.hazards.clear()
	g.features.solids.clear()
	g.features.rocks.clear()
	g.obstacles.clear()
	g.entry_delay = 0
	g.cam.position = Vector3(6,g.eye_height(),0)
	g.state = "play"
	for scenario in ["pit","spikes","hook","rock","broken","flight","legacy"]:
		for e in g.foes:
			e.node.queue_free()
		g.foes.clear()
		g.features.hazards.clear()
		g.features.solids.clear()
		g.obstacles.clear()
		if g.arena.has_meta(&"pursuit"):
			g.arena.remove_meta(&"pursuit")
		if scenario in ["rock","broken"]:
			g.obstacles.append(ROCK)
			g.features.solids[ROCK] = true
		else:
			g.features.hazards.append({kind="spikes" if scenario=="spikes" else "pit",pos=Vector3.ZERO,half=Vector2(1.3,3.2)})
		if scenario=="hook":
			# Straight steering dead-ends here. Leave the pocket via its open back.
			for side in [-1,1]:
				g.features.hazards.append({kind="spikes",pos=Vector3(-3.2,0,side*3),half=Vector2(2.0,0.5)})
		if scenario=="legacy":
			g.dungeon[g.here].erase("formation")
		g.spawn_wave(["wasp" if scenario=="flight" else "beetle"])
		var n = g.foes.front().node
		n.position = Vector3(-3 if scenario=="hook" else -6,0,0)
		if scenario=="pit":
			var feet := Vector3(-2,0,0)
			n.position = Vector3(-1.75,0,0)
			preload("pursuit.gd").move(g,g.foes.front(),feet,Vector3.ZERO,1.0/60)
			if Hazards.contains(g.features.hazards.front(),n.position) or n.position.distance_to(feet)<g.body_clearance(g.foes.front())-0.001:
				return fail(scenario,n.position,"Pushed over a lip or into player")
			n.position = Vector3(-6,0,0)
		var crossed := false
		var reached := false
		for frame in 820:
			if scenario=="broken" and frame==3:
				g.obstacles.clear()
				g.features.solids.clear()
			var old: Vector3 = n.position
			g._physics_process(1.0/60)
			if not g.wall_limit(n.position,0.5).is_equal_approx(n.position):
				return fail(scenario,n.position,"Rock intersection")
			if scenario!="flight" and old.distance_to(n.position)>0.04:
				return fail(scenario,n.position,"Sudden displacement")
			for hazard in g.features.hazards:
				if Hazards.contains(hazard,n.position):
					crossed = true
			if scenario=="broken" and n.position.distance_to(Vector3.ZERO)<0.3:
				crossed = true
			if n.position.distance_to(Vector3(6,n.position.y,0))<1.6:
				reached = true
				break
		if not reached:
			return fail(scenario,n.position,"Could not reach player")
		if crossed!=(scenario in ["flight","legacy","broken"]):
			return fail(scenario,n.position,"Unexpected route")
	print("Pursuit checks passed for pits, spikes, dead ends, rocks, broken rocks, flight and legacy rooms")
	quit()

func fail(scenario,pos,reason):
	push_error([scenario,pos,reason])
	quit(1)
