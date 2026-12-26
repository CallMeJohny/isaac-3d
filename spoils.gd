extends RefCounted

const Synergy = preload("synergy.gd")
const M = preload("models.gd")
const S = preload("sanctum.gd")
const MARKS = ["Heart","Bomb","Coin","Key"]
const INK = {"Heart":"ff496e","Bomb":"ff963b","Coin":"ffe063","Key":"59ebff"}
const WARES = ["Heart","Bomb","Key"]
const PRICES = [2,3,4]
const COUNTER = [Vector3(-4,0,3.15),Vector3(4,0,3.15),Vector3(2.6,0,-3.55)]
const REROLL = Vector3(-2.6,0,-3.55)
var furniture = {}
var chests = []
var mine
var fuse = 0.0
var prompt
var cooldown = 0.0
var armed = true

static func label(parent,pos,words):
	var tag = preload("switchboard.gd").caption(parent,pos,words)
	tag.fixed_size = true
	tag.pixel_size = 0.00115
	tag.modulate = Color("ffe6af")
	return tag

func library(g):
	for side in [-1,1]:
		for end in [-1,1]:
			var shelf = M.pivot(g.arena,side*5.45,0,end*5.57)
			shelf.rotation.y = PI if end>0 else 0
			M.box(shelf,"412632",0,2.24,0,7.15,4.52,0.42)
			for j in 6:
				M.box(shelf,"ae7246",0,0.22+0.78*j,0.26,7.19,0.1,0.55)
				if j==5:
					continue
				for i in 20:
					var height = 0.41+0.21*absf(sin(i*3+j))
					var col = ["527885","862f4b","673d41","c78054","31796f"][(i*3+j*2)%5]
					M.box(shelf,col,i*0.34-3.21,0.27+j*0.78+height*0.5,0.32,0.29,height,0.35)
			for i in [-1,0,1]:
				M.box(shelf,"72402c",i*3.48,2.25,0.36,0.16,4.5,0.38)
			preload("dream.gd").batch(shelf)
		var book = M.pivot(g.arena,0,3.65,0)
		book.rotation.z = side*0.29
		M.box(book,"67372b",side*0.71,0,0,1.43,0.18,1.68)
		M.box(book,"ffdfa0",side*0.71,0.13,0,1.31,0.12,1.54,0.69)
		for j in 5:
			M.box(book,"9e6d44",side*0.72,0.2,j*0.23-0.46,0.84,0.02,0.041)
	S._ring(g.arena,0.03,1.48,0.046,"85efff",0.76)
	prompt = label(g.arena,Vector3(0,2.65,0),"Volume chosen" if g.dungeon[g.here].get("claimed",false) else "")

func decorate(g,c):
	match c.mode:
		"Library":
			library(g)
		"Challenge Room":
			for i in 3:
				S._ring(g.arena,0.055,1.12+i*0.25,0.04,"ff8953",0.92)
			for i in 12:
				var p = M.pivot(g.arena,0,0,0)
				p.rotation.y = i*TAU/12
				M.box(p,"ffab65",0,0.06,1.84,0.22,0.037,0.22,0.52).rotation.y = PI/4
			if c.stage==0:
				prompt = label(g.arena,Vector3.UP*1.35,"Three waves   /   Gilded chest")
		"Shop":
			for j in WARES.size():
				if WARES[j] in c.get("sold",[]):
					continue
				var root = M.pivot(g.arena,COUNTER[j].x,0,COUNTER[j].z)
				furniture[j] = root
				S._ring(root,0.09,0.73,0.028,"ffc355",0.63)
				g.Loot.build(root,WARES[j])
				label(root,Vector3.UP*1.28,"%s  /  %d"%[WARES[j],PRICES[j]]).visibility_range_end = 5.5
			var machine = M.pivot(g.arena,REROLL.x,0,REROLL.z)
			M.box(machine,"492538",0,0.51,0,0.95,1.02,0.65)
			for i in [-1,1]:
				M.box(machine,"ffa653",0,0.74,i*0.34,0.51,0.16,0.04,0.83)
			prompt = label(machine,Vector3.UP*1.48,"Restock  /  %d"%reroll_cost(c))
			prompt.visibility_range_end = 5.5
			S._ring(machine,0.07,0.78,0.035,"ffad52",0.9)
			for side in [-1,1]:
				M.box(machine,"fbac42",side*0.41,0.51,0,0.1,1.08,0.74,0.38)
				M.box(machine,"ffcc72",0,0.32,side*0.34,0.35,0.11,0.075,0.6)
		"Sacrifice":
			if c.has("offerings"):
				S._ring(g.arena,0.09,1,0.044,"ff3958",0.9)
				for i in 12:
					var a = i*TAU/12
					M.part(g.arena,"cf7b65",0.78*cos(a),0.21,0.78*sin(a),0.095,0.24,0.095,0.42,true)
				prompt = label(g.arena,Vector3.UP*1.22,"Offer 1 HP   /   Walk onto the seal")
	for reward in c.get("chests",[]):
		draw_chest(g,reward)

func draw_chest(g,reward):
	var p = reward.pos
	var root = M.pivot(g.arena,p.x,0,p.z)
	var hue = "ffd35c" if reward.gold else "c98555"
	M.box(root,"582b32",0,0.43,0,1.42,0.82,0.92)
	M.box(root,hue,0,0.59,0,1.51,0.082,1.03,0.42)
	for side in [-1,1]:
		M.box(root,hue,side*0.53,0.45,0,0.087,0.92,1.01,0.3)
		M.box(root,hue,0,0.49,side*0.49,0.29,0.27,0.065,0.85).rotation.z = PI/4
	S._ring(root,0.05,1.05,0.026,hue,0.72)
	chests.append(root)

func reward_point(g,origin):
	# Prefer the centre. If a pit, raised block or altar occupies it, search outwards.
	for i in 97:
		var step = ceili(i/12.0)
		var candidate = origin+Vector3.RIGHT.rotated(Vector3.UP,TAU*i/12.0)*step*0.85
		if absf(candidate.x)>g.bounds.x-1 or absf(candidate.z)>g.bounds.z-1:
			continue
		if not g.wall_limit(candidate,0.65).is_equal_approx(candidate):
			continue
		if not g.features.hazards.any(func(h):return g.features.Hazards.contains(h,candidate,0.8)):
			return candidate
	return origin

func chest(g,pos,gold=false):
	pos = reward_point(g,pos)
	var cell = g.dungeon[g.here]
	if not cell.has("chests"):
		cell.chests = []
	var reward = {pos=pos,gold=gold}
	cell.chests.append(reward)
	draw_chest(g,reward)

func plant(g):
	if mine or g.bombs<=0 or g.falling>0 or g.passage.active():
		return
	g.bombs -= 1
	mine = g.Loot.build(g.arena,"Bomb")
	mine.position = g.cam.position*Vector3(1,0,1)
	S._ring(mine,0.09,Synergy.radius(g),0.036,"ff7449",1.3)
	fuse = 1.65
	g.score.effect("warning")
	g.checkpoint.bombs = mini(g.checkpoint.bombs,g.bombs)
	g.save()

func tick(g,feet,dt):
	cooldown = maxf(0,cooldown-dt)
	if not mine:
		return
	fuse -= dt
	mine.get_child(0).scale = Vector3.ONE*(1.0+0.22*sin(fuse*23))
	if fuse>0:
		return
	var p = mine.position
	mine.queue_free()
	mine = null
	g.spark(p+Vector3.UP*0.4,Color("ffb641"),Synergy.radius(g))
	g.score.effect("stone")
	g.burst(p,Synergy.radius(g),35+g.depth*5)
	Synergy.detonate(g,p)
	for rock in g.features.rocks.keys():
		if rock.distance_to(p)<Synergy.radius(g)+0.2:
			for i in 2:
				if rock in g.features.rocks:
					g.features.strike(g,rock)
	if feet.distance_to(p)<Synergy.radius(g):
		g.hit(1)
	if g.hp>0:
		g.features.try_wall(g,p,Synergy.radius(g))

# Seed marks from the room and spawn index. Reloading never rerolls a carrier.
static func carrier(g,e,slot):
	if e.k in g.BOSSES:
		return
	var c = g.dungeon[g.here]
	var rng = RandomNumberGenerator.new()
	rng.seed = c.variant*739+slot*71+c.get("stage",0)*29
	if rng.randf()>=0.12:
		return
	e.cargo = MARKS[rng.randi_range(0,3)]
	e.yields = rng.randf()<0.25
	var hue = INK[e.cargo]
	var badge = M.pivot(e.node,0,e.r*2.35+0.36,0)
	S._ring(e.node,0.09,e.r*0.96,0.036,hue,1.38)
	S._ring(badge,0,0.29,0.019,hue,1.28).rotation.x = PI/2
	match e.cargo:
		"Heart":
			for s in [-1,1]:
				M.part(badge,hue,s*0.088,0.058,0,0.11,0.11,0.063,1)
			M.part(badge,hue,0,-0.076,0,0.18,0.132,0.083,1,true).rotation.z = PI
		"Bomb":
			M.part(badge,hue,0,-0.05,0,0.146,0.146,0.146,0.91)
			M.box(badge,hue,0.052,0.126,0,0.042,0.17,0.05,1).rotation.z = -0.5
		"Coin":
			M.part(badge,hue,0,0,0,0.19,0.19,0.043,1.1)
			M.box(badge,"664434",0,0,0.044,0.04,0.23,0.021)
		"Key":
			S._ring(badge,0.106,0.088,0.022,hue,1).rotation.x = PI/2
			M.box(badge,hue,0,-0.099,0,0.045,0.22,0.06,1)
			M.box(badge,hue,0.04,-0.171,0,0.102,0.037,0.04,1)

static func mend(g,e,dt):
	e.mend = e.get("mend",3.5)-dt
	if e.mend>0:
		return
	e.mend = 3.5
	for ally in g.foes:
		if ally==e or ally.hp<=0 or ally.hp>=ally.max_hp or ally.k in g.BOSSES:
			continue
		if ally.node.position.distance_squared_to(e.node.position)<25:
			ally.hp = minf(ally.max_hp,ally.hp+1.5)
			for unit in [e,ally]:
				g.spark(unit.node.position+Vector3.UP,Color("ff5777"),0.51)
			break

static func offering(roll):
	if roll<25: return ""
	if roll<60: return "Coin"
	if roll<70: return "Key"
	if roll<80: return "Bomb"
	return "Chest" if roll<95 else "Gold"

func sacrifice(g,c):
	g.hp -= 1
	g.taken += 1
	g.wash.color.a = 0.0042*g.settings.values.flash
	g.score.effect("hurt")
	armed = false
	cooldown = 1.1
	c.offerings += 1
	if g.hp<=0:
		g.finish("Lost at the altar")
		return
	var rng = RandomNumberGenerator.new()
	rng.seed = c.variant*91+c.offerings
	var gift = offering(rng.randi_range(0,99))
	var p = Vector3.RIGHT.rotated(Vector3.UP,c.offerings*2.4)*3.1
	if gift in ["Chest","Gold"]:
		chest(g,p,gift=="Gold")
	elif gift!="":
		g.spawn_loot(p,gift)
	g.hint = "Offering   /   "+("No reward" if gift=="" else ("Gilded chest" if gift=="Gold" else gift))
	g.hint_until = g.elapsed+1.1
	prompt.text = "Step off to reset"
	g.remember()

func clear(g,c):
	if c.mode=="Challenge Room":
		c.stage = 4
		chest(g,Vector3.ZERO,true)
		return
	if c.mode!="" or c.get("start",false):
		return
	var p = Vector3(3.1,0,0) if g.room==6 or c.has("sigil") else Vector3.ZERO
	p = reward_point(g,p)
	var roll = c.variant%100
	var home = g.dungeon[Vector2i.ZERO]
	if g.room!=6 and not home.get("first_clear",false):
		home.first_clear = true
		if g.keys==0:
			g.spawn_loot(p,"Key")
			return
	if g.room==6:
		chest(g,p,true)
	elif roll<16:
		chest(g,p)
	else:
		var drop = "Heart" if roll<32 else ("Bomb" if roll<48 else ("Key" if roll<66 else "Coin"))
		g.spawn_loot(p,drop)
		if drop=="Coin":
			g.spawn_loot(p+Vector3(0.84,0,0),"Coin")

func reroll_cost(c):
	return 2+c.get("rerolls",0)

func restock(g,c):
	if g.coins<reroll_cost(c):
		return false
	var reserved = g.items.duplicate()
	for cell in g.dungeon.values():
		reserved.append(cell.gift)
		for offer in cell.get("stock",[]):
			reserved.append(offer.title)
	var pool = g.arsenal.filter(func(k):return k not in reserved and k not in g.Plan.SPECIAL)
	var changed = false
	for i in g.stalls.keys():
		var offer = c.stock[i]
		if offer.cost<=0 or pool.is_empty():
			continue
		offer.title = pool.pop_at((c.variant+i+c.get("rerolls",0))%pool.size())
		g.stalls[i].queue_free()
		var altar = g.Relics.altar(g.arena,offer.title,g.GIFTS_FPS[offer.title],g.offer_price(i))
		altar.position = offer.pos
		g.stalls[i] = altar
		changed = true
	if changed:
		g.coins -= reroll_cost(c)
		c.rerolls = c.get("rerolls",0)+1
		prompt.text = "Restock  /  %d"%reroll_cost(c)
		g.score.effect("item")
		g.remember()
	return changed

func interact(g,c,feet):
	var use = g.requested and not g.auto_run
	if c.mode=="Sacrifice" and c.has("offerings"):
		if feet.length()>1.42 and cooldown<=0:
			armed = true
			prompt.text = "Offer 1 HP   /   Walk onto the seal" if g.hp>1 else "Last heart   /   E ends this run"
		if feet.length()<1.0 and g.altitude<0.08 and not g.auto_run:
			if armed and cooldown<=0 and (g.hp>1 or use):
				sacrifice(g,c)
			elif g.hp==1 and armed:
				g.hint = "Last heart   /   E to sacrifice your last HP"
			return true
	for j in chests.size():
		var node = chests[j]
		if feet.distance_to(node.position)<1.76:
			var reward = c.chests[j]
			g.hint = "E   Open gilded chest" if reward.gold else "E   Open chest"
			if use:
				var loot = ["Coin","Coin","Key","Bomb","Heart"] if reward.gold else ["Coin",["Bomb","Key","Heart"][c.variant%3]]
				c.chests.remove_at(j)
				chests.remove_at(j)
				node.queue_free()
				for i in loot.size():
					g.spawn_loot(reward.pos+Vector3.RIGHT.rotated(Vector3.UP,i*TAU/loot.size())*0.83,loot[i])
				g.score.effect("unlock")
				g.remember()
			return true
	if c.mode=="Challenge Room" and c.stage==0 and feet.length()<1.65:
		g.hint = "E   Accept three waves   /   Doors seal until victory"
		if use:
			prompt.queue_free()
			c.done = false
			g.unlocked = false
			g.update_doors(false)
			next_wave(g,c)
		return true
	if c.mode=="Shop":
		if feet.distance_to(REROLL)<1.18:
			g.hint = "E   Reroll unsold relics   /   %d coins"%reroll_cost(c)
			if use and not restock(g,c):
				g.hint = "Need coins and unsold relics"
			return true
		for j in furniture.keys():
			if feet.distance_to(COUNTER[j])>1.31:
				continue
			g.hint = "E   Buy %s   /   %d coins"%[WARES[j],PRICES[j]]
			if j==0 and g.hp==g.cap:
				g.hint = "Hearts full"
			elif use and g.coins>=PRICES[j]:
				g.coins -= PRICES[j]
				if not c.has("sold"):
					c.sold = []
				c.sold.append(WARES[j])
				furniture[j].queue_free()
				furniture.erase(j)
				match j:
					0: g.hp += 1
					1: g.bombs += 1
					2: g.keys += 1
				g.score.effect("coin")
				g.remember()
			return true
	return false

static func wave(g,c):
	var pool = g.Enc.POOLS[g.depth-1]
	var result = []
	for i in mini(6,c.stage+1+int(g.depth/3.0)):
		result.append(pool[(c.variant+3*c.stage+i)%pool.size()])
	return result

func next_wave(g,c):
	c.stage += 1
	g.entry_delay = 1.12
	g.spawn_wave(wave(g,c))
	g.hint = "Challenge   /   Wave %d of 3"%c.stage
	g.hint_until = g.elapsed+2
	g.remember()
