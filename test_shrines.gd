extends SceneTree

const Shrines = preload("shrines.gd")

func _initialize():
	run.call_deferred()

func check_odds():
	var s := Shrines.new()
	for depth in range(1,11):
		assert(s.eligible(depth)==(depth>=2 and depth<=8))
		assert(s.odds(depth,["Halo Shard"])==(Vector2(0,1) if s.eligible(depth) else Vector2.ZERO))
	s.last_depth = 2
	# Multiply the raw 135% chance before applying the 100% cap.
	assert(s.odds(3,[]).is_equal_approx(Vector2.ONE*0.16875))
	assert(s.odds(4,[]).is_equal_approx(Vector2.ONE*0.3375))
	assert(s.odds(5,[]).is_equal_approx(Vector2.ONE*0.5))
	s.damage(false)
	assert(s.odds(3,[]).is_equal_approx(Vector2.ONE*0.045))
	assert(s.odds(4,["Halo Shard"]).is_equal_approx(Vector2(0.135,0.045)))
	s.damage(true)
	assert(s.odds(3,[]).is_equal_approx(Vector2.ONE*0.00125))
	s.descend()
	s.bought = true
	assert(s.odds(8,["Halo Shard"])==Vector2(0,1))
	# Restore a legacy run without rerolling or treating a found relic as a deal.
	var legacy = {depth=3,items=["Black Crown"],plan={Vector2i.ZERO:{type=6,angel_roll=0.4},
		Vector2i.UP:{mode="Devil Room",done=false,stock=[{cost=2},{cost=1}]}}}
	s.restore(legacy)
	assert(s.resolved and s.last_depth==3 and s.first_skipped and not s.bought)
	legacy.plan[Vector2i.UP].done = true
	legacy.plan[Vector2i.UP].stock[0].cost = 0
	s.restore(legacy)
	assert(s.bought and not s.first_skipped)
	print("PASS: eligible depths, cooldowns, charms, lockout and legacy doors")

func boss(g):
	g.here = g.dungeon.keys().filter(func(p):return g.dungeon[p].type==6)[0]
	g.room = 6
	g.chamber()

func run():
	check_odds()
	change_scene_to_file("res://fps.tscn")
	await scene_changed
	var g = current_scene
	g.set_physics_process(false)
	g.testing = true
	g.save_path = "res://.godot/shrines-test.save"
	g.ledger.file_path = "res://.godot/shrines-test.cfg"
	seed(86)
	g.begin(0)
	var s = g.shrines
	g.descend()
	var hp = g.hp
	g.guard = 1
	g.hit(1)
	g.guard = 0
	g.shield = true
	g.hit(1)
	assert(g.hp==hp and not s.hurt)
	g.spoils.pay_heart(g)
	assert(g.hp==hp-1 and s.odds(2,[])==Vector2(0,1))
	g.guard = 0
	g.hit(1)
	assert(s.odds(2,[]).is_equal_approx(Vector2(0,0.36)))
	boss(g)
	g.guard = 0
	g.hit(1)
	g.remember()
	g.resume_save()
	assert(s.odds(2,[]).is_equal_approx(Vector2(0,0.01)))
	assert(s.reveal(g,0.02)=="" and s.reveal(g,0.0)=="")
	assert(s.resolved and not s.last_depth)
	g.descend()
	assert(not s.resolved and not s.hurt and not s.boss_hurt)
	boss(g)
	assert(s.reveal(g,0.9)=="devil")
	g.dungeon[g.here].done = true
	g.remember()
	g.resume_save()
	assert(s.first_skipped and s.last_depth==3 and s.resolved)
	g.descend()
	boss(g)
	assert(s.odds(4,["Black Seal"]).is_equal_approx(Vector2(0.3375,0)))
	assert(s.reveal(g,0.34)=="" and s.first_skipped and s.last_depth==3)
	g.descend()
	boss(g)
	assert(s.reveal(g,0.67)=="angel" and not s.first_skipped)
	g.descend()
	assert(s.odds(6,[]).is_equal_approx(Vector2.ONE*0.16875))
	g.begin(0)
	assert(s.snapshot()==Shrines.new().snapshot())
	# Visiting is different from accepting a deal. Check the real shop
	# interaction and preserve this distinction across checkpoints.
	g.descend()
	boss(g)
	assert(s.reveal(g,0.2)=="devil")
	g.dungeon[g.here].done = true
	g.here = g.dungeon.keys().filter(func(p):return g.dungeon[p].mode=="Devil Room")[0]
	g.room = g.dungeon[g.here].type
	g.chamber()
	g.resume_save()
	assert(not s.first_skipped and not s.bought)
	g.vitality.collect(g,"Soul Heart")
	var cap = g.cap
	var price = g.shop_cost(0)
	g.requested = true
	g.interact(g.stalls[0].position)
	g.requested = false
	g.resume_save()
	assert(s.bought and g.cap==cap-price and g.vitality.armor==["Soul Heart"])
	g.descend()
	assert(s.odds(3,["Halo Shard"]).is_equal_approx(Vector2(0,0.3375)))
	print("PASS: entering a Devil Room, trading red containers, armor and lockout persistence")
	print("PASS: paid and absorbed hits, boss damage, save restore, first skipped Devil and fresh run")
	quit()
