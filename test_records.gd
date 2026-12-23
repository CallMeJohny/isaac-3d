extends SceneTree

var g
var book
const PATH = "res://.godot/records-check.cfg"
const RUN = "res://.godot/records-check.save"

func _initialize():
	run.call_deferred()

func photo(title):
	if "--capture" in OS.get_cmdline_user_args():
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/qa-"+title+".png")

func run():
	change_scene_to_file("res://fps.tscn")
	await scene_changed
	g = current_scene
	g.set_physics_process(false)
	book = g.ledger
	g.save_path = RUN
	book.file_path = PATH
	seed(921)
	var old = ConfigFile.new()
	old.set_value("stats","runs",17)
	old.set_value("stats","kills",1369)
	old.set_value("stats","found",["Fang","Split","Echo","Frost"])
	old.set_value("stats","seen",4)
	old.set_value("stats","unlocked",["Hunter","Legacy"])
	old.set_value("stats","bosses",57)
	old.set_value("stats","depth",7)
	old.set_value("more","unknown",12)
	assert(old.save(PATH)==OK)
	book.load_records()
	assert(book.available("Cantor") and book.available("Falconer") and not book.available("Veil"))
	await photo("home")
	for i in g.V.NAMES.size():
		g.menu.select(i)
		await photo("vessel"+str(i))
	g.menu.home()
	g.start_story(0)
	assert(g.state=="story")
	g.story.t = 2.4
	await photo("intro")
	g.story.skip()
	assert(g.state=="play" and g.history==["Thorn"])
	assert("Mirror Seed" not in g.arsenal)
	g.toggle_stats()
	assert(not book.record.details)
	g.toggle_stats()
	g.guard = 0
	g.hit(1)
	g.receive("Sun Dial")
	g.receive("Storm Bell")
	g.resume_save()
	assert(g.taken==1 and "Sun Dial" in g.history and "Sun Dial" not in g.items)
	for i in 100:
		var plan = g.Plan.generate(g.arsenal,2)
		assert(plan.values().filter(func(c):return c.has("crack")).size()==1)
	var host = g.dungeon.keys().filter(func(k):return g.dungeon[k].has("crack"))[0]
	var d = g.dungeon[host].crack
	g.here = host
	g.dungeon[host].done = true
	g.room = g.dungeon[host].type
	g.chamber()
	assert(not g.dungeon.has(host+d))
	var normal = g.world(d)
	g.cam.position = normal*(g.bounds-Vector3.ONE*4)+Vector3.UP*1.52
	g.cam.look_at(normal*g.bounds+Vector3.UP*1.5)
	await photo("crack")
	g.blast()
	for frame in 20:
		g.advance_bolts(1.0/60)
	assert(g.dungeon.has(host+d) and book.available("Veil"))
	g.enter_door(d)
	assert(g.exits.size()==1 and g.relic and g.loot_nodes.size()==3)
	g.requested = true
	g.interact(Vector3.ZERO)
	g.resume_save()
	assert("Fossil Moon" in g.items and not g.relic and book.record.secrets==1)
	for v in [1,2]:
		g.here = g.dungeon.keys().filter(func(k):return g.dungeon[k].mode=="Gold Room")[0]
		var cell = g.dungeon[g.here]
		cell.challenge = v
		cell.done = false
		cell.erase("progress")
		g.room = cell.type
		g.entry = Vector2i.ZERO
		g.chamber()
		assert(not g.relic and g.features.plates.size()==v)
		await photo("gold"+str(v))
		while g.features.plates.size():
			var plate = g.features.plates[0]
			g.cam.position = plate.position+Vector3.UP*1.52
			g.altitude = 1.0
			g.lift = 0
			g._physics_process(1.0/60)
		assert(g.unlocked and g.relic)
		g.resume_save()
		assert(g.relic and g.features.plates.is_empty())
	for i in 17:
		book.encounter(book.beasts[i],i%2==0)
	book.persist()
	assert(old.load(PATH)==OK and old.get_value("more","unknown")==12)
	assert(old.get_value("stats","runs")==18 and old.get_value("stats","kills")==1378)
	assert("Legacy" in old.get_value("stats","unlocked") and book.available("Grave Compass"))
	assert(old.get_value("stats","bestiary").spool==1)
	book.toggle()
	for i in 4:
		book.section(i)
		await photo("page"+str(i))
	book.toggle()
	g.hp = 0
	g.finish("You bled out")
	assert(g.state=="story")
	g.story.skip()
	assert(g.state=="end" and g.read_save().is_empty())
	await photo("death")
	g.begin(5)
	var before = FileAccess.get_file_as_bytes(RUN)
	var rec = FileAccess.get_file_as_bytes(PATH)
	g.menu.open_lab()
	await photo("lab")
	for i in g.V.NAMES.size():
		g.start_lab(i,7,"heart",["Mirror Seed","Forked Tongue","Chain"])
		assert(g.foes.size()==1 and g.foes[0].k=="heart")
		g.V.activate(g)
		assert(g.skill_left>0)
		if i==5:
			g.cam.look_at(g.foes[0].node.position+Vector3.UP)
			await photo("fight")
		g.foes[0].hp=0
		g._physics_process(1.0/60)
		assert(g.state=="end")
	await photo("win")
	g.start_lab(0,2,"wick",[])
	g.foes[0].hp = 0
	g._physics_process(1.0/60)
	assert(g.state=="end")
	g.restart()
	assert(g.state=="play" and g.foes.size()==1 and g.foes[0].k=="wick")
	assert(before==FileAccess.get_file_as_bytes(RUN) and rec==FileAccess.get_file_as_bytes(PATH))
	if g.score.playback:
		for voice in g.score.players+g.score.voices:
			voice.stop()
		await create_timer(0.35).timeout
	await process_frame
	print("PASS: migration, discoveries, unlocks, secret wall, gold trials, nine skills, results and isolated lab")
	quit()
