extends SceneTree
var g

func _initialize():
	run.call_deferred()

func capture(title):
	if "--capture" in OS.get_cmdline_user_args():
		g.refresh()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/qa-"+title+".png")

func run():
	change_scene_to_file("res://fps.tscn")
	await scene_changed
	g = current_scene
	g.set_physics_process(false)
	var book = g.ledger
	g.save_path = "res://.godot/dream-check.save"
	book.file_path = "res://.godot/dream-check.cfg"
	var empty = ConfigFile.new()
	empty.set_value("stats","runs",1)
	assert(empty.save(book.file_path)==OK)
	book.load_records()
	seed(921)
	for role in range(6,9):
		assert(not book.available(g.V.NAMES[role]))
	g.menu.select(6)
	await capture("choose")
	g.begin(0)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	# Both rooms have to be solved. A repeated rite must never count twice.
	for pattern in [4,4,5]:
		g.here = g.dungeon.keys().filter(func(k):return g.dungeon[k].has("pattern"))[0]
		var cell = g.dungeon[g.here]
		cell.done = false
		cell.progress = {}
		cell.pattern = pattern
		g.room = cell.type
		g.chamber()
		var b = g.features.board
		assert(g.features.barriers.is_empty())
		await capture("rite"+str(pattern))
		b.press(g,0)
		g.resume_save()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		b = g.features.board
		assert(0 in b.selected)
		if pattern==4:
			b.press(g,0)
			for mask in 32:
				var count = 0
				for i in 5:
					if mask & (1<<i):
						count += b.WEIGHTS[i]
				if count==b.target:
					for i in 5:
						if mask & (1<<i):
							b.press(g,i)
					break
		else:
			for i in range(1,4):
				b.tick(g,b.pads[i],0.9)
		g._physics_process(1.0/60)
		assert(g.unlocked and book.available("Wayfinder")==(pattern==5))
		book.load_records()
	g.depth = 7
	for depth in [8,9]:
		g.descend()
		assert(g.depth==depth and g.read_save().depth==depth)
		g.here = g.dungeon.keys().filter(func(k):return g.dungeon[k].type==6)[0]
		g.room = 6
		g.chamber()
		g.resume_save()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		assert(g.depth==depth and g.foes.size()==1)
		var enemy = g.foes[0]
		g.cam.position = Vector3(0,1.52,6)
		enemy.node.position = Vector3.ZERO
		g.cam.look_at(Vector3.UP*1.52)
		g.pitch = 0.0
		assert(enemy.k==g.BOSSES[depth-1])
		if depth==9:
			assert(enemy.node.has_node("Double"))
		g.entry_delay = 0
		enemy.timer = 1.24
		g.volleys += 1
		g._physics_process(1.0/60)
		await capture(enemy.k)
		for frame in 83:
			g._physics_process(1.0/60)
		assert(g.shots.size()>0)
		enemy.hp = 0
		g._physics_process(1.0/60)
		book.load_records()
		assert(book.available("Conduit") and book.available("Lucid")==(depth==9))
		if depth==8:
			assert(g.next_depth and g.state=="play")
		else:
			assert(g.state=="story" and book.record.wins==1)
			g.story.skip()
			assert(g.state=="end")
	print("PASS: rite checkpoints, three permanent unlocks, two guardian attacks, depth 9 ending")
	g.testing = true
	for k in g.Enc.DREAM:
		g.start_lab(0,8 if k in ["axon","coil","glia"] else 9,k,[])
		var e = g.foes.front()
		g.entry_delay = 0
		e.timer = 0.87
		var attack = false
		for i in 145:
			g._physics_process(1.0/60)
			if g.shots.size() or e.warned or g.taken:
				attack = true
		assert(attack or k=="orderly")
		assert(e.node.position.is_finite())
	var deals = {}
	for i in 20:
		var plan = {Vector2i.ZERO:{type=6}}
		assert(g.Plan.reveal_shrine(plan,Vector2i.ZERO,0.351+i*0.017)=="devil")
		for offer in plan.values()[1].stock:
			deals[offer.title] = offer.cost
	assert(deals==g.Plan.DEALS)
	print("PASS: all six new creatures, five distinct devil offers")
	for voice in g.score.players+g.score.voices:
		voice.stop()
	await process_frame
	quit()
