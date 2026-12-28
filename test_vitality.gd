extends SceneTree

var g
var v

func _initialize():
	run.call_deferred()

func pickup(kind: String):
	var before = g.loot_nodes.size()
	g.spawn_loot(Vector3.ZERO,kind)
	var node = g.loot_nodes.back()
	assert(node.get_child_count()>0 and g.can_collect(node))
	g.interact(node.position)
	assert(g.loot_nodes.size()==before)

func drops():
	g.begin(0)
	g.dungeon[g.here].first_clear = true
	var rolls := [0,55,70,84,91,96]
	for i in rolls.size():
		var kind = v.HEARTS[i]
		g.hp = g.cap-3
		g.spoils.clear(g,{mode="",variant=rolls[i]*100+16})
		assert(g.loot_nodes.size()==1)
		var heart = g.loot_nodes[0]
		assert(heart.get_meta("kind")==kind and heart.get_child_count()>0)
		g.interact(heart.position)
		assert(g.loot_nodes.is_empty())
		if kind=="Heart": assert(g.hp==g.cap-2)
		if kind=="Double Heart": assert(g.hp==g.cap-1)
	assert(v.armor==["Soul Heart","Black Heart"] and v.golden==1 and v.eternal)
	g.keys = 1
	var pos := Vector3.RIGHT*3
	g.spoils.chest(g,pos,"Golden")
	var chest = g.dungeon[g.here].chests.back()
	chest.pick = 84*3
	chest.roll = 99
	g.requested = true
	g.interact(chest.pos)
	g.requested = false
	assert(g.keys==0 and g.loot_nodes.size()==4)
	assert(g.loot_nodes.any(func(n):return n.get_meta("kind")=="Black Heart"))
	var saved = v.snapshot(g)
	g.resume_save()
	assert(v.snapshot(g)==saved)
	assert(g.loot_nodes.any(func(n):return n.get_meta("kind")=="Black Heart"))
	g.begin(0)
	g.receive("Rose Quartz")
	g.hp = 1
	pickup("Double Heart")
	assert(g.hp==5)
	g.hp = g.cap-1
	pickup("Double Heart")
	assert(g.hp==g.cap)
	print("PASS: all six heart drops, chest, checkpoint and pickup models")
	return true

func damage():
	g.begin(0)
	assert(v.armor.is_empty() and not v.eternal and not v.golden)
	g.descend()
	pickup("Soul Heart")
	pickup("Black Heart")
	pickup("Golden Heart")
	g.spawn_wave(["beetle","slug"])
	g.foes[0].node.position = g.cam.position+Vector3.RIGHT*2
	g.foes[1].node.position = g.cam.position+Vector3.RIGHT*9
	var life = g.foes[0].hp
	var hp = g.hp
	g.shield = true
	g.guard = 0
	g.hit(1)
	assert(not g.shield and v.golden==1 and v.total(g)==hp+2 and g.taken==0)
	g.guard = 0
	g.hit(1)
	assert(g.hp==hp and g.taken==1 and not g.shrines.hurt)
	assert(v.armor==["Soul Heart"] and v.golden==0)
	assert(g.foes[0].hp<life and g.foes[1].hp==life)
	assert(g.loot_nodes.size()==3 and g.loot_nodes.all(func(n):return n.get_meta("kind")=="Coin"))
	g.hit(1)
	assert(v.armor.size()==1 and g.taken==1)
	g.spoils.pay_heart(g)
	assert(g.hp==hp-1 and v.armor.size()==1 and not g.shrines.hurt)
	g.guard = 0
	g.hit(2)
	assert(v.armor.is_empty() and g.hp==hp-2 and g.taken==4 and g.shrines.hurt)
	assert(g.shrines.odds(2,[]).is_equal_approx(Vector2(0,0.36)))
	print("PASS: shield, gold burst, black burst, armor, red payment and shrine limits")
	return true

func limits():
	g.begin(0)
	pickup("Eternal Heart")
	g.resume_save()
	var cap = g.cap
	pickup("Eternal Heart")
	assert(g.hp==cap+1 and g.cap==cap+1 and not v.eternal)
	pickup("Eternal Heart")
	g.descend()
	assert(g.hp==cap+2 and g.cap==cap+2 and not v.eternal)
	g.descend()
	assert(g.cap==cap+2)
	for i in v.MAX_ARMOR:
		pickup("Soul Heart")
	for kind in ["Soul Heart","Black Heart","Heart","Double Heart"]:
		g.spawn_loot(Vector3.ZERO,kind)
		assert(not g.can_collect(g.loot_nodes.back()))
	g.interact(Vector3.ZERO)
	assert(g.loot_nodes.size()==4)
	g.begin(0)
	g.hp = 1
	pickup("Golden Heart")
	assert(not v.can_take(g,"Golden Heart"))
	g.begin(0)
	g.hp = 17
	g.cap = 17
	pickup("Eternal Heart")
	g.descend()
	g.hp = 1
	g.resume_save()
	assert(g.hp==18 and g.cap==18)
	print("PASS: paired and carried eternal, full red and armor caps, 18-HP save")
	return true

func gate(duel: bool):
	g.begin(0)
	if duel:
		g.descend()
	var p = g.dungeon.keys().filter(func(k):return g.dungeon[k].mode=="Challenge Room")[0]
	var d = g.DIRS.filter(func(side):return g.dungeon.has(p-side))[0]
	g.here = p-d
	g.room = g.dungeon[g.here].type
	g.dungeon[g.here].done = true
	g.hp = 1 if duel else g.cap-1
	g.chamber()
	assert(g.barred!=duel)
	pickup("Soul Heart")
	assert(g.barred==duel)
	g.interact(g.world(d)*g.bounds)
	assert(g.passage.active()!=duel)
	if not duel:
		for i in 28:
			g._physics_process(1.0/60)
		assert(g.here==p)
	else:
		# A completely exhausted relic pool must leave a playable challenge.
		g.arsenal.clear()
		var cell = g.dungeon[p]
		cell.variant = 65
		g.spoils.prepare_challenge(g,cell)
		assert(cell.chests==[{pos=Vector3.ZERO,kind="Silver"}])
	print("PASS: armor counted at challenge entrance, boss=",duel)
	return true

func sky():
	g.begin(0)
	pickup("Black Heart")
	pickup("Golden Heart")
	g.depth = 10
	g.chamber()
	var life = g.foes[0].hp
	var coins = g.coins
	g.guard = 0
	g.hit(1)
	assert(g.foes[0].hp<life and g.coins==coins+3 and g.loot_nodes.is_empty())
	print("PASS: airborne black burst and direct golden coins")
	return true

func run():
	change_scene_to_file("res://fps.tscn")
	await scene_changed
	g = current_scene
	g.testing = true
	g.set_physics_process(false)
	g.save_path = "res://.godot/vitality-test.save"
	g.ledger.file_path = "res://.godot/vitality-test.cfg"
	v = g.vitality
	seed(86)
	if not drops() or not damage() or not limits() or not gate(false) or not gate(true) or not sky():
		quit(1)
		return
	var save = FileAccess.get_file_as_bytes(g.save_path)
	assert("Heart Gallery" in g.menu.lab_options())
	g.start_lab(0,10,"Heart Gallery",[])
	assert(g.depth==1 and g.lab and g.hp==g.cap-3 and not g.flight)
	assert(g.loot_nodes.size()==6 and not g.omens.pickup)
	for heart in g.loot_nodes.duplicate():
		g.interact(heart.position)
	assert(g.hp==g.cap and v.armor.size()==2 and v.eternal and v.golden==1)
	assert(save==FileAccess.get_file_as_bytes(g.save_path))
	print("PASS: vitality and isolated Heart Gallery")
	quit()
