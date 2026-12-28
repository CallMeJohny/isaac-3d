extends SceneTree

var g

func _initialize():
	run.call_deferred()

func enter(p):
	g.here = p
	g.room = g.dungeon[p].type
	g.chamber()

func defeat():
	var bosses = g.foes.filter(func(e):return e.k in g.BOSSES)
	assert(bosses.size()==1)
	bosses[0].hp = 0
	g._physics_process(1.0/60)

func take(pos):
	g.requested = true
	g.interact(pos)
	g.requested = false

func run():
	change_scene_to_file("res://fps.tscn")
	await scene_changed
	g = current_scene
	g.set_physics_process(false)
	g.testing = true
	g.save_path = "res://.godot/boss-reward.save"
	g.ledger.file_path = "res://.godot/boss-reward.cfg"
	g.ledger.record = g.ledger.DEFAULTS.duplicate(true)
	seed(86)
	g.begin(0)
	for depth in range(1,10):
		if depth>1:
			g.descend()
		var boss = g.dungeon.keys().filter(func(p):return g.dungeon[p].type==6)[0]
		enter(boss)
		g.keys = 0
		if depth==1:
			g.receive("Sun Dial",2)
			g.arsenal = g.spoils.pool(g).filter(func(k):return k in g.Plan.ACTIVE)
			assert(not g.arsenal.is_empty())
		if depth>=8:
			g.arsenal = []
			g.cap = 10 if depth==8 else g.vitality.MAX_RED
			g.hp = g.cap
		var choices = g.spoils.pool(g)
		defeat()
		var c = g.dungeon[boss]
		assert(g.unlocked and g.next_depth and c.prizes.size()==1 and c.chests.size()==1)
		assert(g.spoils.trays[0].has_node("Tray") and c.chests[0].kind=="Golden")
		assert(c.prizes[0].pos.x<=-2.6 and c.chests[0].pos.x>=2.6)
		assert(g.wall_limit(c.prizes[0].pos,0.65).is_equal_approx(c.prizes[0].pos))
		if depth<=2:
			assert(g.shrines.resolved==(depth==2))
			assert(g.dungeon.values().any(func(cell):return cell.mode=="Devil Room")== (depth==2))
		var prize = c.prizes[0].duplicate()
		if depth<8:
			assert(prize.title in choices and g.ledger.available(prize.title))
		else:
			assert(prize.title==("Leadheart" if depth==8 else "Gilded Key"))
		g.resume_save()
		assert(g.dungeon[boss].prizes==[prize] and g.spoils.trays.size()==1)
		enter(Vector2i.ZERO)
		enter(boss)
		assert(g.dungeon[boss].prizes==[prize] and g.next_depth and not g.falling)
		var previous = g.selected
		var swapped = prize.title in g.Plan.ACTIVE and previous!=""
		take(prize.pos)
		assert(prize.title in g.items and not g.falling)
		g.resume_save()
		c = g.dungeon[boss]
		assert(c.chests.size()==1 and c.prizes.size()==1 and c.done and g.next_depth)
		assert(c.prizes[0].title==(previous if swapped else ""))
		assert(g.spoils.trays.size()==int(swapped))
		if depth==1:
			assert(swapped and c.prizes[0].remaining==1)
			take(prize.pos)
			assert(g.selected=="Sun Dial" and g.recharge==1)
		elif depth>=8:
			assert(g.cap==12 if depth==8 else g.keys==2)
		await process_frame
	print("PASS: nine free boss relics, chests, shrines, swaps, saves, room returns and exhausted pools")

	g.begin(0)
	g.descend()
	var challenge = g.dungeon.keys().filter(func(p):return g.dungeon[p].mode=="Challenge Room")[0]
	enter(challenge)
	take(Vector3.ZERO)
	defeat()
	var first = g.dungeon[challenge].prizes[1].duplicate()
	g.resume_save()
	assert(g.dungeon[challenge].stage==2 and g.dungeon[challenge].prizes[1]==first)
	assert(g.spoils.trays.size()==1 and not g.unlocked)
	defeat()
	g.resume_save()
	var prizes = g.dungeon[challenge].prizes
	assert(g.unlocked and not g.next_depth and prizes.size()==3 and prizes[1]==first)
	assert(prizes[1].title!=prizes[2].title and prizes[1].pos.x<0 and prizes[2].pos.x>0)
	assert(g.spoils.trays.size()==2)
	print("PASS: one free relic per guardian across a mid-challenge reload")

	g.testing = false
	g.depth = 9
	g.descend()
	var before = g.history.size()
	g.flight.skip(g)
	defeat()
	assert(g.flight.leaving)
	g.flight.skip(g)
	g.flight.skip(g)
	assert(g.history.size()==before+1 and g.history.back() not in g.Plan.ACTIVE)
	g.ledger.load_records()
	assert(g.history.back() in g.ledger.record.found and g.ledger.record.wins==1)
	g.story.skip()
	assert(g.state=="end" and g.read_save().is_empty())
	print("PASS: final passive recorded once through the victory cinematic")

	var save = FileAccess.get_file_as_bytes(g.save_path)
	var records = FileAccess.get_file_as_bytes(g.ledger.file_path)
	g.start_lab(0,1,g.BOSSES[0],["Sun Dial"])
	before = g.history.size()
	defeat()
	assert(g.state=="end" and g.history.size()==before+1 and g.selected=="Sun Dial")
	assert(save==FileAccess.get_file_as_bytes(g.save_path))
	assert(records==FileAccess.get_file_as_bytes(g.ledger.file_path))
	print("PASS: Lab boss reward leaves campaign save and Records untouched")
	quit()
