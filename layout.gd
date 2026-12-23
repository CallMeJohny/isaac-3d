extends RefCounted

const DIRS = [Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]
const ANGEL_CHANCE := 0.35
const DEVIL_CHANCE := 0.35

# Opposing charms cancel. The favoured shrine draws from the empty outcome.
static func chances(items:Array) -> Vector2:
	var favour = int("Halo Shard" in items)-int("Black Seal" in items)
	return Vector2(ANGEL_CHANCE+0.25*maxi(0,favour),DEVIL_CHANCE+0.25*maxi(0,-favour))
const FEATHER := "Seraph Feather"
const ANGELS := [FEATHER,"Glass Choir","Mercy Star","Vesper","Dawn Lance","Grace Thread","Ward Bell"]
const DEALS = {"Ashen Horn":2,"Soul Tithe":1,"Black Crown":1,"Debt Chain":1,"Hellmouth":2}
const SPECIAL := ANGELS+["Ashen Horn","Soul Tithe","Black Crown","Debt Chain","Hellmouth","Fossil Moon"]
const SHRINES := ["Angel Room","Devil Room"]
const ACTIVE := {"Sun Dial":2,"Storm Bell":2,"Mercy Urn":3}
const SHOP_COSTS := [3,5,7]

# A 20 by 12 architectural bay keeps its proportions in either orientation.
# Legacy stretched rooms use the closest size with the same long axis.
static func dimensions(cell:Dictionary) -> Vector3:
	var shape:Vector3 = cell.get("shape",Vector3(2,1,2))
	if shape.is_equal_approx(Vector3(2.4,1,0.92)):
		return Vector3(1.65,1,1.65)
	if shape.is_equal_approx(Vector3(1.2,1,2.5)):
		return Vector3(1.08,1,3)
	if shape.is_equal_approx(Vector3(1.65,1,2.75)):
		return Vector3(1.2,1,2.0/0.6)
	return shape

static func needs_key(cell: Dictionary) -> bool:
	return cell.mode in ["Gold Room","Shop"] and not cell.get("opened",cell.done)

static func dead_end(order: Array, p: Vector2i) -> bool:
	return DIRS.filter(func(d): return order.has(p+d)).size()==1

static func icon(cell: Dictionary) -> String:
	if cell.type==6:
		return "boss"
	match cell.mode:
		"Secret Room": return "secret"
		"Angel Room": return "angel"
		"Devil Room": return "devil"
		"Shop": return "shop"
		"Gold Room": return "gold"
		"Sacrifice": return "sacrifice"
		"Locked Vault": return "locked"
		"Rest Chamber": return "rest"
	if cell.gift!="":
		return "gold"
	return "start" if cell.get("start",false) else "normal"

static func connected(plan: Dictionary, a: Vector2i, b: Vector2i) -> bool:
	if not plan.has(b) or (a-b).length_squared()!=1:
		return false
	if plan[a].mode=="Secret Room":
		return plan[a].origin==b
	if plan[b].mode=="Secret Room":
		return plan[b].origin==a
	if plan[a].mode in SHRINES:
		return plan[b].type==6
	return plan[b].mode not in SHRINES or plan[a].type==6

static func reveal_shrine(plan: Dictionary, boss: Vector2i, roll: float, items:Array=[]) -> String:
	if plan[boss].has("angel_roll"):
		return ""
	plan[boss].angel_roll = roll
	var odds = chances(items)
	if roll>=odds.x+odds.y:
		return ""
	for d in DIRS:
		if not plan.has(boss+d):
			var gifts = ANGELS.filter(func(k):return k not in items)
			if gifts.is_empty():
				gifts = [FEATHER]
			plan[boss+d] = {type=1,shape=Vector3.ONE,variant=0,mode="Angel Room",done=false,drops=[],gift=gifts[clampi(int(roll*gifts.size()/odds.x),0,gifts.size()-1)],altar=Vector3.ZERO}
			if roll>=odds.x:
				var cell = plan[boss+d]
				cell.mode = "Devil Room"
				cell.gift = ""
				var pool = DEALS.keys().filter(func(k):return k not in items or k in ["Ashen Horn","Soul Tithe"])
				var offset = int((roll-odds.x)*pool.size()/odds.y)%pool.size()
				cell.stock = []
				for j in 2:
					var title = pool[(offset+j)%pool.size()]
					cell.stock.append({title=title,pos=Vector3(-2.6+j*5.2,0,0),cost=DEALS[title]})
			return icon(plan[boss+d])
	return ""

static func stock(pool: Array) -> Array:
	var offers := []
	var middle = (mini(pool.size(),SHOP_COSTS.size())-1)*0.5
	for i in SHOP_COSTS.size():
		if pool.is_empty():
			break
		var title = pool.pop_front()
		offers.append({title=title,cost=SHOP_COSTS[i],pos=Vector3((i-middle)*4,0,0)})
	return offers

static func upgrade(plan: Dictionary, order: Array, owned: Array):
	# Keep collected offers sold when migrating checkpoints from the blood market.
	for cell in plan.values():
		# Keep partially solved legacy puzzles in their original form.
		if cell.get("trial",-1)>=5 and not cell.has("pattern") and not cell.done and cell.get("progress",{}).is_empty():
			set_puzzle(cell,0)
		for drop in cell.drops:
			if drop[1]=="Blood":
				drop[1]="Coin"
		if cell.mode=="Blood Market":
			cell.mode="Shop"
			var pool = order.filter(func(k): return k not in owned and k!=FEATHER and not plan.values().any(func(c): return c.gift==k))
			pool.push_front(cell.gift)
			cell.stock = stock(pool)
			cell.gift = ""
		if cell.mode=="" and cell.gift!="":
			cell.mode="Gold Room"
		if cell.mode in ["Gold Room","Shop","Sacrifice","Locked Vault"]:
			cell.shape=Vector3.ONE
			cell.altar=Vector3.ZERO

static func set_puzzle(cell,depth):
	var pick = (cell.get("variant",0)+depth)%4
	cell.pattern = ([0,1,4,5][pick] if cell.trial==5 else 2+pick%2)
	cell.shape = Vector3(1.35,1,1.35)

static func floor_points() -> Array:
	var order = [Vector2i.ZERO]
	var branches = DIRS.duplicate()
	branches.shuffle()
	for d in branches.slice(0,3):
		order.append(d)
	while order.size()<14:
		var p = order.pick_random()+DIRS.pick_random()
		if not order.has(p) and abs(p.x)<=3 and abs(p.y)<=3:
			order.append(p)
	return order

static func generate(pool:Array,depth:=1):
	var order = floor_points()
	while order.filter(func(p):return dead_end(order,p)).size()<3:
		order = floor_points()
	var queue = [Vector2i.ZERO]
	for i in 14:
		for d in DIRS:
			var p = queue[i]+d
			if order.has(p) and not queue.has(p):
				queue.append(p)
	# Reserve the farthest dead end for the boss and two others for keyed rooms.
	for j in range(queue.size()-1,0,-1):
		if dead_end(queue,queue[j]):
			var boss = queue.pop_at(j)
			queue.append(boss)
			break
	var types = [2,4,5,1,2,4,5,1,2,4,5]
	types.shuffle()
	var special = range(1,13)
	special.shuffle()
	var locked = special.filter(func(i):return dead_end(queue,queue[i]))
	special.erase(locked[0])
	special.erase(locked[1])
	special.push_front(locked[0])
	special.insert(4,locked[1])
	var modes = ["Shop","Sacrifice","Locked Vault","Rest Chamber","Gold Room"]
	var available = pool.filter(func(k): return k not in SPECIAL)
	# Reserve the middle stall for an active item while one is still available.
	var active_index = available.find_custom(func(k): return k in ACTIVE)
	if active_index>=0:
		var active = available.pop_at(active_index)
		available.insert(mini(4,available.size()),active)
	var result = {}
	for i in 14:
		var kind = 1 if i==0 else (3 if i==12 else (6 if i==13 else types.pop_back()))
		var pos = Vector3.ZERO
		var shape = [Vector3(2,1,2),Vector3(1.65,1,1.65),Vector3(1.08,1,3),Vector3(1.2,1,2.0/0.6)][i%4] if i>0 and i<12 else Vector3(2,1,2)
		var index = special.find(i)
		var mode = modes[index] if index>=0 and index<modes.size() else ""
		if mode in ["Gold Room","Shop","Sacrifice","Locked Vault"]:
			shape = Vector3.ONE
		result[queue[i]] = {type=kind,shape=shape,variant=randi_range(0,10000),mode=mode,done=false,drops=[],gift="",altar=pos}
	for index in [4,1,2]:
		if not available.is_empty():
			result[queue[special[index]]].gift = available.pop_front()
	result[queue[special[0]]].stock = stock(available)
	var variants = range(7)
	variants.shuffle()
	for i in variants.size():
		var cell = result[queue[special[i+5]]]
		cell.trial = variants[i]
		if cell.trial>=5:
			set_puzzle(cell,depth)
	result[Vector2i.ZERO].start = true
	result[queue[special[4]]].challenge = (depth-1)%3
	# Keep the hidden chamber off the map until the wall is broken.
	var origins = queue.filter(func(p):return result[p].mode=="" and result[p].type!=6 and p!=Vector2i.ZERO)
	if not origins.is_empty():
		var split = result[Vector2i.ZERO].variant%origins.size()
		origins = origins.slice(split)+origins.slice(0,split)
	origins.append(Vector2i.ZERO)
	for origin in origins:
		for d in DIRS:
			if not result.has(origin+d) and (origin+d-queue[-1]).length_squared()!=1:
				result[origin].crack = d
				return result
	return result

static func expose(plan,origin,owned):
	var d = plan[origin].crack
	if plan.has(origin+d):
		return false
	plan[origin].erase("crack")
	var loot = [[Vector3(-2,0,0),"Key"],[Vector3(2,0,0),"Coin"],[Vector3(2,0,1.2),"Coin"]]
	if "Fossil Moon" in owned:
		loot.append([Vector3(-2,0,1.2),"Heart"])
	plan[origin+d] = {type=1,shape=Vector3.ONE,variant=0,mode="Secret Room",origin=origin,
		done=false,drops=loot,gift="" if "Fossil Moon" in owned else "Fossil Moon",altar=Vector3.ZERO}
	return true

static func route(plan,start,keys:=0):
	var queue = [start]
	var first = {start:Vector2i.ZERO}
	var target = Vector2i.ZERO
	while queue.size():
		var p = queue.pop_front()
		if not plan[p].done:
			if plan[p].type!=6:
				return first[p]
			target = first[p]
			continue
		for d in DIRS:
			if connected(plan,p,p+d) and not first.has(p+d) and (keys>0 or not needs_key(plan[p+d])):
				queue.append(p+d)
				first[p+d] = d if p==start else first[p]
	return target
