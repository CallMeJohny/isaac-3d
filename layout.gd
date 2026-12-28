extends RefCounted

const Formations = preload("formations.gd")
const DIRS = [Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]
const FEATHER := "Seraph Feather"
const ANGELS := [FEATHER,"Glass Choir","Mercy Star","Vesper","Dawn Lance","Grace Thread","Ward Bell"]
const DEALS = {"Ashen Horn":2,"Soul Tithe":1,"Black Crown":1,"Debt Chain":1,"Hellmouth":2}
const SPECIAL := ANGELS+["Ashen Horn","Soul Tithe","Black Crown","Debt Chain","Hellmouth","Fossil Moon"]
const SHRINES := ["Angel Room","Devil Room"]
const ACTIVE := {"Sun Dial":2,"Storm Bell":2,"Mercy Urn":3,
	"Book of Cinders":2,"Tide Codex":2,"Mercy Psalm":3,"Hunter Folio":2}
const SHOP_COSTS := [3,5,7]
const SIDE_ROOMS := ["Shop","Sacrifice","Gold Room"]
const BASE_ROOMS := 13 # Start, six fights, two puzzles, three detours and boss.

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
	return cell.mode in ["Gold Room","Shop","Library"] and not cell.get("opened",false) and not cell.get("done",false)

static func dead_end(order: Array, p: Vector2i) -> bool:
	return DIRS.filter(func(d): return order.has(p+d)).size()==1

static func icon(cell: Dictionary) -> String:
	if cell.type==6:
		return "boss"
	match cell.mode:
		"Library": return "library"
		"Challenge Room": return "challenge"
		"Secret Room": return "secret"
		"Angel Room": return "angel"
		"Devil Room": return "devil"
		"Shop": return "shop"
		"Gold Room": return "gold"
		"Sacrifice": return "sacrifice"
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

static func reveal_shrine(plan: Dictionary, boss: Vector2i, roll: float, odds: Vector2, items:Array=[]) -> String:
	if plan[boss].has("angel_roll"):
		return ""
	plan[boss].angel_roll = roll
	if roll>=odds.x+odds.y:
		return ""
	for d in DIRS:
		if not plan.has(boss+d):
			var cell = {type=1,shape=Vector3.ONE,variant=0,mode="Angel Room",done=false,drops=[],gift="",altar=Vector3.ZERO}
			plan[boss+d] = cell
			if roll<odds.x:
				var gifts = ANGELS.filter(func(k):return k not in items)
				if gifts.is_empty():
					gifts = [FEATHER]
				cell.gift = gifts[clampi(int(roll*gifts.size()/odds.x),0,gifts.size()-1)]
			else:
				cell.mode = "Devil Room"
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
		# Retain the node and its clear state so old routes and checkpoints stay valid.
		if cell.mode=="Rest Chamber":
			cell.mode = ""
		if cell.mode=="Locked Vault":
			# An active relic left here by the player is still theirs to reclaim.
			if cell.get("swapped",false) and cell.gift!="":
				if not cell.has("prizes"):
					cell.prizes = []
				cell.prizes.append({title=cell.gift,pos=cell.get("altar",Vector3.ZERO),remaining=cell.get("remaining",0),swapped=true})
			cell.erase("swapped")
			cell.erase("remaining")
			cell.gift = ""
			cell.mode = ""
		if cell.mode=="Blood Market":
			cell.mode="Shop"
			var pool = order.filter(func(k): return k not in owned and k!=FEATHER and not plan.values().any(func(c): return c.gift==k))
			pool.push_front(cell.gift)
			cell.stock = stock(pool)
			cell.gift = ""
		if cell.mode=="" and cell.get("type",0)!=6 and cell.gift!="":
			cell.mode="Gold Room"
		if cell.mode=="Gold Room" and cell.has("challenge"):
			if cell.get("opened",false) or cell.has("progress"):
				cell.done = true
			cell.erase("challenge")
			cell.erase("progress")
		if cell.mode in SIDE_ROOMS:
			cell.shape=Vector3.ONE
			cell.altar=Vector3.ZERO

static func set_puzzle(cell,depth):
	var pick = (cell.get("variant",0)+depth)%4
	cell.pattern = ([0,1,4,5][pick] if cell.trial==5 else 2+pick%2)
	cell.shape = Vector3(1.35,1,1.35)

static func floor_points() -> Array:
	var order = [Vector2i.ZERO]
	# Attach a frontier cell through one door. Occasionally close a loop
	# between branches, with enough leaves left for the optional encounters.
	var links := randi_range(0,1)
	var branches = DIRS.duplicate()
	branches.shuffle()
	order.append_array(branches.slice(0,randi_range(2,3)))
	while order.size()<BASE_ROOMS:
		var frontier := []
		var joins := []
		for origin in order:
			for d in DIRS:
				var p:Vector2i = origin+d
				if order.has(p) or abs(p.x)>3 or abs(p.y)>3:
					continue
				var adjacent = DIRS.filter(func(v):return order.has(p+v)).size()
				if adjacent==1:
					frontier.append(p)
				elif adjacent==2 and links>0 and order.size()>=6:
					joins.append(p)
		if not joins.is_empty() and randf()<0.32:
			order.append(joins.pick_random())
			links -= 1
		elif not frontier.is_empty():
			order.append(frontier.pick_random())
		else:
			break
	return order

const BOOKS = ["Book of Cinders","Tide Codex","Mercy Psalm","Hunter Folio"]
const BONUS = ["Library","Challenge Room"]
const LAB_ROOMS = ["Shop","Library","Challenge Room","Sacrifice","Secret Room","Gold Room"]
const CHANCES = {"Library":30,"Challenge Room":100}

static func side_branches(plan):
	var spaces = []
	for p in plan:
		var c = plan[p]
		if c.type==6 or c.mode!="" or c.has("origin"):
			continue
		for d in DIRS:
			var q = p+d
			if plan.has(q) or (c.has("crack") and d==c.crack):
				continue
			if DIRS.filter(func(v):return plan.has(q+v)).size()==1:
				spaces.append(q)
	return spaces

static func annex(plan,mode,seed_id,pool):
	var spaces = side_branches(plan)
	if spaces.is_empty():
		return false
	var pos = spaces[seed_id%spaces.size()]
	var cell = {type=3 if mode=="Challenge Room" else 1,mode=mode,variant=seed_id,done=false,
		shape=Vector3(1.65,1,1.65) if mode=="Challenge Room" else Vector3.ONE,
		gift="",altar=Vector3.ZERO,drops=[]}
	if mode=="Library":
		var books = pool.filter(func(key):return key in BOOKS)
		if books.size()<2:
			books.append_array(pool.filter(func(key):return key in ACTIVE and key not in BOOKS))
		if books.is_empty():
			return false
		cell.stock = []
		var count = mini(2,books.size())
		for j in count:
			cell.stock.append({title=books[(seed_id+j)%books.size()],cost=0,pos=Vector3(0 if count==1 else j*5-2.5,0,0)})
	else:
		cell.stage = 0
	plan[pos] = cell
	return true

static func generate(pool:Array,depth:=1):
	if depth==10:
		return {Vector2i.ZERO:{type=6,mode="",variant=0,done=false,shape=Vector3.ONE,gift="",drops=[]}}
	# A secret and two independent optional rooms must fit without turning
	# a reward room into a through route. Roll the odds only after laying out space.
	while true:
		var plan = build_floor(pool,depth)
		if plan.is_empty():
			continue
		var rng = RandomNumberGenerator.new()
		rng.seed = plan[Vector2i.ZERO].variant*101+depth
		var remaining = pool.filter(func(key):
			return key in ACTIVE and not plan.values().any(func(c):
				return c.gift==key or c.get("stock",[]).any(func(s):return s.title==key)))
		for mode in BONUS:
			if rng.randi_range(0,99)<CHANCES[mode]:
				annex(plan,mode,rng.randi(),remaining if not remaining.is_empty() else pool)
		for c in plan.values():
			if c.mode=="Challenge Room":
				c.guardians = depth%2==0
		return plan

static func build_floor(pool:Array,depth:int):
	var order = floor_points()
	while order.size()<BASE_ROOMS or order.filter(func(p):return dead_end(order,p)).size()<SIDE_ROOMS.size()+1:
		order = floor_points()
	var queue = [Vector2i.ZERO]
	for i in BASE_ROOMS:
		for d in DIRS:
			var p = queue[i]+d
			if order.has(p) and not queue.has(p):
				queue.append(p)
	# The boss guards the farthest leaf. The other special rooms are detours.
	for j in range(queue.size()-1,0,-1):
		if dead_end(queue,queue[j]):
			var boss = queue.pop_at(j)
			queue.append(boss)
			break
	var types = [2,4,5,1,2,4,5,2,4,5]
	types.shuffle()
	var special = range(1,BASE_ROOMS-1)
	special.shuffle()
	var leaves = special.filter(func(i):return dead_end(queue,queue[i]))
	var modes = SIDE_ROOMS
	var gold = modes.find("Gold Room")
	for i in modes.size():
		special.erase(leaves[i])
		special.insert(i,leaves[i])
	var available = pool.filter(func(k): return k not in SPECIAL)
	# Reserve the middle stall for an active item while one is still available.
	var active_index = available.find_custom(func(k): return k in ACTIVE)
	if active_index>=0:
		var active = available.pop_at(active_index)
		available.insert(mini(2,available.size()),active)
	var result = {}
	for i in BASE_ROOMS:
		var kind = 1 if i==0 else (3 if i==BASE_ROOMS-2 else (6 if i==BASE_ROOMS-1 else types.pop_back()))
		var pos = Vector3.ZERO
		var shape = Vector3(1.35,1,1.35) if i==0 else Vector3(2,1,2)
		var index = special.find(i)
		var mode = modes[index] if index>=0 and index<modes.size() else ""
		if mode in SIDE_ROOMS:
			shape = Vector3.ONE
		result[queue[i]] = {type=kind,shape=shape,variant=randi_range(0,10000),mode=mode,done=false,drops=[],gift="",altar=pos}
	if not available.is_empty():
		result[queue[special[gold]]].gift = available.pop_front()
	var market = result[queue[special[0]]]
	market.stock = stock(available)
	if market.stock.size()>=2 and active_index>=0:
		# The active relic belongs on the central stand.
		var at = market.stock.find_custom(func(o):return o.title in ACTIVE)
		if at>=0 and at!=1:
			var tmp = market.stock[1].title
			market.stock[1].title = market.stock[at].title
			market.stock[at].title = tmp
	market.sale = market.variant%3
	result[queue[special[1]]].offerings = 0
	var variants = range(7)
	variants.shuffle()
	# Keep one ordinary encounter without a trial alongside the seven layouts.
	var trials = special.slice(modes.size()+1)
	for i in variants.size():
		var cell = result[queue[trials[i]]]
		cell.trial = variants[i]
		if cell.trial>=5:
			set_puzzle(cell,depth)
		else:
			Formations.assign(cell,cell.trial*3+randi_range(0,2))
	Formations.assign(result[queue[special[modes.size()]]],15+randi_range(0,2))
	result[Vector2i.ZERO].start = true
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
				var branches = side_branches(result)
				if branches.size()>=2 and branches.all(func(a):
					return branches.any(func(b):return a.distance_squared_to(b)>1)):
					return result
				result[origin].erase("crack")
	return {}

static func expose(plan,origin,owned):
	var d = plan[origin].crack
	if plan.has(origin+d):
		return false
	plan[origin].erase("crack")
	var loot = [[Vector3(-2,0,0),"Key"],[Vector3(2,0,0),"Coin"],[Vector3(2,0,1.2),"Coin"]]
	if "Fossil Moon" in owned:
		loot.append([Vector3(-2,0,1.2),"Heart"])
	var variant = plan[origin].variant
	plan[origin+d] = {type=1,shape=Vector3.ONE,variant=variant,mode="Secret Room",origin=origin,
		done=false,drops=loot,gift="" if "Fossil Moon" in owned else "Fossil Moon",altar=Vector3.ZERO}
	if variant%3==0:
		plan[origin+d].chests = [{pos=Vector3(0,0,-3),kind="Golden" if variant%9==0 else "Wooden"}]
	return true

# Only the entrance checks health. A victorious player can always return.
static func challenge_locked(cell:Dictionary,hp:int,cap:int) -> bool:
	if cell.mode!="Challenge Room" or cell.get("stage",0)!=0:
		return false
	return hp>1 if cell.get("guardians",false) else hp<cap

static func route(plan,start,keys:=0,hp:=1,cap:=1):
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
			if connected(plan,p,p+d) and not first.has(p+d) and (keys>0 or not needs_key(plan[p+d])) and not challenge_locked(plan[p+d],hp,cap):
				queue.append(p+d)
				first[p+d] = d if p==start else first[p]
	return target
