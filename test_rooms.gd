extends SceneTree

const Plan = preload("layout.gd")
var game

func _initialize():
	run.call_deferred()

func capture(title):
	if "--capture" not in OS.get_cmdline_user_args():
		return
	game.refresh()
	await create_timer(0.35).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.godot/"+title+".png")

func enter(mode):
	for p in game.dungeon:
		if game.dungeon[p].mode==mode:
			game.here = p
			game.room = game.dungeon[p].type
			game.chamber()
			return game.dungeon[p]

func press(key):
	var event = InputEventKey.new()
	event.pressed = true
	event.physical_keycode = key
	game._input(event)

func run():
	change_scene_to_file("res://fps.tscn")
	await scene_changed
	game = current_scene
	game.set_physics_process(false)
	game.testing = true
	game.save_path = "res://.godot/room-test.save"
	seed(176)
	var old_plan = {Vector2i.ZERO:{mode="Blood Market",gift="Fang",drops=[[Vector3.ZERO,"Blood"]]}}
	Plan.upgrade(old_plan,["Fang","Echo","Mint"],[])
	var converted = old_plan[Vector2i.ZERO]
	assert(converted.mode=="Shop" and converted.stock.size()==3 and converted.drops[0][1]=="Coin")
	var legacy = {
		"old_library":{mode="Library",gift="",drops=[],done=true},
		"vault":{mode="Locked Vault",gift="Fang",drops=[],done=false},
		"visited":{mode="Gold Room",gift="Mint",drops=[],done=false,challenge=2,opened=true},
		"new":{mode="Gold Room",gift="Mint",drops=[],done=false,challenge=1},
	}
	Plan.upgrade(legacy,[],[])
	assert(not Plan.needs_key(legacy.old_library))
	assert(legacy.vault.mode=="" and legacy.vault.gift=="" and not legacy.vault.done)
	assert(not Plan.needs_key(legacy.visited) and legacy.visited.done and not legacy.visited.has("challenge"))
	assert(Plan.needs_key(legacy.new) and not legacy.new.has("challenge") and legacy.new.gift=="Mint")
	for iteration in 100:
		var plan = Plan.generate(game.GIFTS_FPS.keys(),iteration%9+1)
		var reached = [Vector2i.ZERO]
		var i = 0
		while i<reached.size():
			for d in Plan.DIRS:
				var p = reached[i]+d
				if plan.has(p) and p not in reached:
					reached.append(p)
			i += 1
		assert(reached.size()==plan.size() and plan.size() in [14,15])
		var variants = []
		for p in plan:
			if plan[p].type==6 or Plan.needs_key(plan[p]):
				assert(Plan.dead_end(plan.keys(),p))
			if plan[p].has("trial"):
				variants.append(plan[p].trial)
		variants.sort()
		assert(variants==range(7))
		assert(not plan.values().any(func(c):return c.mode in ["Rest Chamber","Locked Vault"] or c.has("challenge")))
		assert(plan.values().filter(func(c):return c.mode=="" and c.type!=6 and not c.get("start",false)).size()==8)
		for mode in ["Sacrifice","Shop","Gold Room"]:
			assert(plan.values().filter(func(c):return c.mode==mode).size()==1)
		var store = plan.values().filter(func(c):return c.mode=="Shop")[0]
		assert(store.stock.size()==3 and store.stock[1].title in Plan.ACTIVE)
	# Load both possible states of the removed room without losing a route or healing.
	game.begin(1)
	var old_room = game.dungeon.keys().filter(func(p):return p!=Vector2i.ZERO and game.dungeon[p].mode=="" and game.dungeon[p].type!=6 and not game.dungeon[p].has("trial"))[0]
	game.here = old_room
	game.room = game.dungeon[old_room].type
	game.hp = 3
	game.receive("Mending")
	for cleared in [false,true]:
		var cell = game.dungeon[old_room]
		cell.mode = "Rest Chamber"
		cell.done = cleared
		game.remember()
		game.resume_save()
		assert(game.here==old_room and game.hp==3)
		assert(Plan.icon(game.dungeon[old_room])=="normal" and not game.exits.is_empty())
		assert(game.unlocked==cleared and game.foes.is_empty()==cleared)
	# Restore a player-owned active left on the retired pedestal, including its charge.
	var vault = game.dungeon[old_room]
	vault.mode = "Locked Vault"
	vault.gift = "Sun Dial"
	vault.swapped = true
	vault.remaining = 1
	game.remember()
	game.resume_save()
	game.remember()
	game.resume_save()
	var migrated = game.dungeon[old_room]
	assert(migrated.mode=="" and migrated.gift=="" and migrated.prizes.size()==1)
	assert(game.here==old_room and game.unlocked and not game.exits.is_empty())
	press(KEY_E)
	game.interact(migrated.prizes[0].pos)
	assert(game.selected=="Sun Dial" and game.recharge==1)
	game.descend()
	assert(game.hp==4)
	game.resume_save()
	assert(game.hp==4)
	game.begin(1)
	for i in 3:
		game.spawn_loot(Vector3(i-1,0,1.8),["Coin","Heart","Key"][i])
	await capture("pickups")
	game.interact(Vector3(0,0,1.8))
	assert(game.keys==1 and game.coins==1 and game.loot_nodes.size()==1)
	game.hp -= 1
	game.interact(Vector3(0,0,1.8))
	assert(game.loot_nodes.is_empty() and game.hp==game.cap)
	var c = enter("Gold Room")
	assert(game.foes.is_empty() and game.unlocked and game.features.plates.is_empty())
	await capture("Gold Room")
	game.hp = 5
	game.cap = 7
	game.keys = 0
	game.requested = false
	var reward = c.gift
	game.interact(c.altar)
	assert(c.gift!="")
	press(KEY_E)
	game.interact(c.altar)
	assert(c.gift=="")
	assert(game.cap==7+{"Leadheart":2,"Second Heart":3}.get(reward,0))
	assert(game.hp==5+{"Leadheart":2,"Second Heart":3,"Blood Pact":-1}.get(reward,0))
	assert(game.keys==(2 if reward=="Gilded Key" else 0))
	game.resume_save()
	assert(game.dungeon[game.here].gift=="" and game.relic==null)
	await process_frame
	var shop = enter("Shop")
	game.receive("Sun Dial")
	game.recharge = 1
	shop.stock[1].title = "Storm Bell"
	assert(game.foes.is_empty() and game.stalls.size()==3)
	game.cam.position = Vector3(0,1.55,5.25)
	game.cam.look_at(Vector3(0,1.85,0))
	await capture("shop")
	game.coins = 0
	press(KEY_E)
	game.interact(shop.stock[1].pos)
	assert(game.stalls.size()==3)
	game.coins = 20
	var before = game.shop_cost(1)
	var title = shop.stock[1].title
	press(KEY_E)
	game.interact(shop.stock[1].pos)
	assert(game.coins==20-before and game.selected==title)
	game.resume_save()
	assert(game.stalls.size()==3 and game.selected==title and game.shop_cost(1)==0)
	assert(game.dungeon[game.here].stock[1].title=="Sun Dial")
	press(KEY_E)
	game.interact(Vector3.ZERO)
	assert(game.selected=="Sun Dial" and game.recharge==1 and game.coins==20-before)
	assert("Storm Bell" not in game.items)
	for i in [0,2]:
		press(KEY_E)
		game.interact(shop.stock[i].pos)
	assert(game.stalls.has(1))
	var d = game.exits[0]
	game.cam.position = d*(game.bounds-Vector3(5,0,5))+Vector3.UP*1.52
	game.cam.look_at(d*game.bounds+Vector3.UP*1.52)
	await capture("passage")
	game.here = game.dungeon.keys().filter(func(p):return game.dungeon[p].get("trial",-1)==0)[0]
	game.room = 1
	game.chamber()
	for active in Plan.ACTIVE:
		game.receive(active)
		assert(game.items.filter(func(k):return k in Plan.ACTIVE).size()==1)
		game.hp = 2
		var target = game.foes.filter(func(e): return e.vulnerable)[0]
		var life = target.hp
		press(KEY_Q)
		assert(game.recharge==Plan.ACTIVE[active])
		match active:
			"Sun Dial": assert(game.sun_time==4)
			"Storm Bell": assert(target.hp<life)
			"Mercy Urn": assert(game.hp==4)
		press(KEY_Q)
		assert(game.hp<=4)
	var last = game.selected
	press(KEY_R)
	assert(game.selected==last)
	for f in game.foes:
		f.hp=0
	game._physics_process(1.0/60)
	game.resume_save()
	assert(game.recharge==Plan.ACTIVE[last]-1)
	for passive in ["Rose Quartz","Mint","Aftershock"]:
		if passive not in game.items:
			game.receive(passive)
	game.hp = 1
	game.spawn_loot(Vector3.ZERO,"Heart")
	press(KEY_E)
	game.interact(Vector3.ZERO)
	assert(game.hp==3)
	var balance = game.coins
	game.selected = "Mercy Urn"
	game.recharge = 0
	press(KEY_Q)
	assert(game.coins==balance+2 and game.hp==5)
	print("PASS: 100 layouts, pickups, safe rooms, shop, Q, R, recharge and saves")
	quit()
