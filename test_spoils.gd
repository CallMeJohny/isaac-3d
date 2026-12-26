extends SceneTree

const Plan = preload("layout.gd")
const Spoils = preload("spoils.gd")
const STEP = 1.0/60
var g

func _initialize():
	run.call_deferred()

func enter(mode):
	g.here = g.dungeon.keys().filter(func(p):return g.dungeon[p].mode==mode)[0]
	g.room = g.dungeon[g.here].type
	g.entry = Vector2i.ZERO
	g.chamber()
	return g.dungeon[g.here]

func reload_room():
	var pos = g.here
	g.resume_save()
	assert(g.here==pos and not g.save_error)
	return g.dungeon[pos]

func use(pos):
	g.requested = true
	g.interact(pos)
	g.requested = false

func plans():
	var totals = {"Library":0,"Challenge Room":0}
	for i in 300:
		var plan = Plan.generate(g.GIFTS_FPS.keys(),i%9+1)
		for mode in totals:
			var rooms = plan.keys().filter(func(p):return plan[p].mode==mode)
			assert(rooms.size()<=1)
			if rooms.is_empty():
				continue
			totals[mode] += 1
			var p = rooms[0]
			assert(Plan.DIRS.filter(func(d):return Plan.connected(plan,p,p+d)).size()==1)
			assert(not Plan.needs_key(plan[p]))
		if plan.values().any(func(c):return c.has("crack")):
			var host = plan.keys().filter(func(k):return plan[k].has("crack"))[0]
			assert(not plan.has(host+plan[host].crack))
	for mode in totals:
		assert(absf(totals[mode]/3.0-Plan.CHANCES[mode])<10)
	print("Optional rooms per 300 floors ",totals)
	return true

func shop():
	var c = enter("Shop")
	assert(g.spoils.furniture.size()==3 and g.stalls.size()==3)
	assert(g.spoils.prompt.get_parent().position==Spoils.REROLL)
	for i in 3:
		assert(g.shop_cost(i)==Plan.SHOP_COSTS[i]-(2 if i==c.sale else 0))
	g.coins = 0
	use(Spoils.COUNTER[1])
	use(Spoils.REROLL)
	assert(g.spoils.furniture.size()==3 and g.spoils.reroll_cost(c)==2)
	g.coins = 40
	g.hp = g.cap
	use(Spoils.COUNTER[0])
	assert(g.coins==40)
	g.hp -= 1
	var before = [g.bombs,g.keys]
	for pos in Spoils.COUNTER:
		use(pos)
		use(pos)
	assert(g.hp==g.cap and g.bombs==before[0]+1 and g.keys==before[1]+1)
	assert(g.coins==31 and g.spoils.furniture.is_empty())
	c = reload_room()
	assert(g.spoils.furniture.is_empty() and c.sold==Spoils.WARES)
	# Keep a traded active in place while replacing only the two unsold stands.
	var old = "Storm Bell" if c.stock[1].title=="Sun Dial" else "Sun Dial"
	g.receive(old)
	g.recharge = 1
	var price = g.shop_cost(1)
	var selected = c.stock[1].title
	use(c.stock[1].pos)
	assert(g.selected==selected and g.coins==31-price)
	var stock = c.stock.duplicate(true)
	use(Spoils.REROLL)
	assert(g.coins==29-price and g.spoils.reroll_cost(c)==3)
	assert(c.stock[1]==stock[1] and c.stock[1].remaining==1 and g.shop_cost(1)==0)
	for i in [0,2]:
		assert(c.stock[i].title!=stock[i].title and c.stock[i].title not in g.items)
		assert(c.stock[i].title not in Plan.SPECIAL)
	assert(c.stock[0].title!=c.stock[2].title)
	var rerolled = c.stock.duplicate(true)
	c = reload_room()
	assert(c.stock==rerolled and g.spoils.reroll_cost(c)==3)
	use(c.stock[1].pos)
	assert(g.selected==old and g.recharge==1 and g.coins==29-price)
	return true

func library():
	var c = enter("Library")
	assert(c.stock.size()==2 and g.stalls.size()==2)
	assert(c.stock[0].title!=c.stock[1].title)
	for book in c.stock:
		assert(book.title in Plan.ACTIVE and book.cost==0)
	var old = Plan.ACTIVE.keys().filter(func(k):return k not in [c.stock[0].title,c.stock[1].title])[0]
	g.receive(old)
	g.recharge = 1
	var title = c.stock[0].title
	var before = g.coins
	use(c.stock[0].pos)
	assert(c.claimed and g.selected==title and g.coins==before)
	assert(g.stalls.size()==1 and not g.stalls.has(1) and c.stock[1].title=="")
	c = reload_room()
	assert(c.claimed and g.stalls.size()==1 and g.selected==title)
	use(c.stock[1].pos)
	assert(g.selected==title)
	use(c.stock[0].pos)
	assert(g.selected==old and g.recharge==1 and g.coins==before)
	return true

func carriers():
	var marked = 0
	var yielded = 0
	var types = {}
	for i in 1024:
		var a = {node=Node3D.new(),r=0.5,k="moth"}
		Spoils.carrier(g,a,i)
		if a.has("cargo"):
			marked += 1
			types[a.cargo] = true
			assert(a.cargo in Spoils.MARKS and a.node.get_child_count()>0)
			yielded += int(a.yields)
			var b = {node=Node3D.new(),r=0.5,k="moth"}
			Spoils.carrier(g,b,i)
			assert(a.cargo==b.cargo and a.yields==b.yields)
			b.node.free()
			var boss = {k=g.BOSSES[0]}
			Spoils.carrier(g,boss,i)
			assert(not boss.has("cargo"))
		a.node.free()
	assert(marked>60 and marked<190 and yielded>8 and yielded<65)
	assert(types.has_all(Spoils.MARKS))
	print("Carriers and drops per 1024 spawns ",marked," / ",yielded)
	return true

func ordinary_rooms():
	g.keys = 0
	g.bombs = 1
	for trial in [0,1]:
		g.here = g.dungeon.keys().filter(func(p):return g.dungeon[p].get("trial",-1)==trial)[0]
		var c = g.dungeon[g.here]
		c.variant = 9 # Normal chest when no guaranteed key is pending.
		g.room = c.type
		g.chamber()
		assert(not g.foes.is_empty() and not g.unlocked and g.loot_nodes.is_empty())
		for e in g.foes:
			e.yields = false
		if trial==0:
			var target = g.foes[0]
			target.vulnerable = true
			target.node.position = Vector3.ZERO
			g.cam.position = Vector3.UP*g.eye_height()
			g.spoils.plant(g)
			g.cam.position += Vector3.RIGHT*5
			g.guard = 0
			var hp = g.hp
			g.spoils.tick(g,Vector3.RIGHT*5,2)
			assert(target.hp<=0 and g.hp==hp and g.bombs==0)
		for e in g.foes:
			e.hp = 0
		g._physics_process(STEP)
		assert(g.unlocked and c.done)
		c = reload_room()
		if trial==0:
			assert(g.loot_nodes.size()==1 and c.drops[0][1]=="Key")
			g.interact(c.drops[0][0])
			assert(g.keys==1 and g.loot_nodes.is_empty())
			g.keys = 0
		else:
			assert(g.loot_nodes.is_empty() and c.chests.size()==1 and not c.chests[0].gold)
			use(c.chests[0].pos)
			assert(c.chests.is_empty() and g.loot_nodes.size()==2)
			c = reload_room()
			assert(c.chests.is_empty() and c.drops.size()==2 and c.drops[0][1]=="Coin")
	return true

func challenge():
	var c = enter("Challenge Room")
	g.interact(Vector3.ZERO)
	assert(g.unlocked and g.foes.is_empty() and c.stage==0)
	g.recharge = 2
	use(Vector3.ZERO)
	assert(not g.unlocked and not c.done and c.stage==1 and g.foes.size()>=2)
	for e in g.foes:
		e.yields = false
	g.foes[0].hp = 0
	g._physics_process(STEP)
	assert(g.loot_nodes.is_empty() and not g.foes.is_empty())
	g.foes[0].cargo = "Bomb"
	g.foes[0].yields = true
	for e in g.foes:
		e.hp = 0
	g._physics_process(STEP)
	assert(c.stage==2 and g.recharge==2 and g.spoils.chests.is_empty())
	assert(g.loot_nodes.size()==1 and c.drops[0][1]=="Bomb")
	c = reload_room()
	assert(c.stage==2 and not g.unlocked and not g.foes.is_empty())
	assert(g.loot_nodes.size()==1 and g.loot_nodes[0].get_meta("kind")=="Bomb")
	var bombs = g.bombs
	g.interact(c.drops[0][0])
	assert(c.drops.is_empty() and g.bombs==bombs+1)
	for stage in [2,3]:
		assert(c.stage==stage and not g.unlocked and g.spoils.chests.is_empty())
		for e in g.foes:
			e.yields = false
			e.hp = 0
		g._physics_process(STEP)
	assert(g.unlocked and c.done and c.stage==4 and g.recharge==1)
	assert(c.chests.size()==1 and c.chests[0].gold)
	c = reload_room()
	assert(c.done and c.stage==4 and g.spoils.chests.size()==1)
	g.interact(Vector3.ZERO)
	assert(c.chests.size()==1)
	use(Vector3.ZERO)
	assert(c.chests.is_empty() and g.loot_nodes.size()==5)
	c = reload_room()
	assert(c.chests.is_empty() and g.loot_nodes.size()==5)
	var before = [g.coins,g.bombs,g.keys]
	g.hp = g.cap-1
	use(Vector3.ZERO)
	assert(g.coins==before[0]+2 and g.bombs==before[1]+1 and g.keys==before[2]+1 and g.hp==g.cap)
	c = reload_room()
	assert(c.drops.is_empty() and c.chests.is_empty() and g.foes.is_empty())
	return true

func bombs():
	g.bombs = 2
	g.remember()
	g.guard = 0
	var hp = g.hp
	var feet = g.cam.position*Vector3(1,0,1)
	g.spoils.plant(g)
	g.spoils.plant(g)
	assert(g.bombs==1 and g.read_save().bombs==1)
	g.spoils.tick(g,feet,1.0)
	assert(g.spoils.mine and g.hp==hp)
	g.spoils.tick(g,feet,1.0)
	assert(not g.spoils.mine and g.hp==hp-1)
	g.guard = 0
	g.spoils.plant(g)
	g.spoils.tick(g,Vector3.ZERO,2)
	assert(g.hp==hp-1 and g.bombs==0)
	g.spoils.plant(g)
	assert(not g.spoils.mine and g.bombs==0)
	reload_room()
	assert(g.bombs==0 and not g.spoils.mine)
	return true

func sacrifice():
	var outcomes = {}
	for i in 100:
		var reward = Spoils.offering(i)
		outcomes[reward] = outcomes.get(reward,0)+1
	assert(outcomes=={"":25,"Coin":35,"Key":10,"Bomb":10,"Chest":15,"Gold":5})
	var c = enter("Sacrifice")
	assert(c.offerings==0 and not g.relic)
	g.hp = 3
	var initial = g.taken
	var cap = g.cap
	g.interact(Vector3.ZERO)
	assert(g.hp==2 and g.cap==cap and g.taken==initial+1 and c.offerings==1)
	g.spoils.tick(g,Vector3.ZERO,2)
	use(Vector3.ZERO)
	assert(g.hp==2 and c.offerings==1)
	g.interact(Vector3.RIGHT*2)
	g.interact(Vector3.ZERO)
	assert(g.hp==1 and c.offerings==2)
	c = reload_room()
	g.interact(Vector3.ZERO)
	assert(g.hp==1 and g.state=="play" and c.offerings==2)
	use(Vector3.ZERO)
	assert(g.hp==0 and g.state=="end" and g.read_save().is_empty())
	return true

func run():
	change_scene_to_file("res://fps.tscn")
	await scene_changed
	g = current_scene
	g.set_physics_process(false)
	g.testing = true
	g.save_path = "res://.godot/spoils-test.save"
	g.ledger.file_path = "res://.godot/spoils-test.cfg"
	seed(61861)
	if not plans():
		quit(1)
		return
	g.begin(0)
	for mode in Plan.BONUS:
		if not g.dungeon.values().any(func(c):return c.mode==mode):
			var added = Plan.annex(g.dungeon,mode,81,g.arsenal)
			assert(added)
	for check in [carriers,ordinary_rooms,shop,library,challenge,bombs,sacrifice]:
		if not check.call():
			quit(1)
			return
		await process_frame
	print("PASS: optional floors, carriers, market, library, three challenge waves, chests, bombs, sacrifices and reloads")
	quit()
