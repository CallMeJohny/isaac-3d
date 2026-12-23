extends RefCounted

const M = preload("models.gd")
const T = preload("trials.gd")
const Board = preload("switchboard.gd")
const TITLES = Board.TITLES
const SITES = [Vector2i(-3,-2),Vector2i(3,2),Vector2i(3,-2),Vector2i(-3,2),Vector2i(-3,1),Vector2i(3,-1)]
const STEPS = [Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]
const HALF = Vector3(13.5/7,0,8.1/5)
const SIGNS = ["I","I","II","II","III","III"]
var nodes = {}
var pads = []
var seals = []
var labels = []
var order = []
var kind = 4
var pending = -1
var last_pad = -1
var complete = false
var walls
var route = []
var message = ""
var fade = 0.0

func center(p):
	return Vector3(p.x,0,p.y)*HALF*2

func join(a,b):
	nodes[a].append(b)
	nodes[b].append(a)

# Carve a connected tree. Give each seal a single entrance so a player can
# always pass through the maze without triggering the wrong seal.
func generate(seed_value):
	var rng = RandomNumberGenerator.new()
	rng.seed = seed_value+kind*7919
	var sites = SITES.slice(0,4 if kind==4 else 6)
	var stack = [Vector2i.ZERO]
	nodes[Vector2i.ZERO] = []
	while stack.size():
		var p = stack.back()
		var options = []
		for step in STEPS:
			var q = p+step
			if absi(q.x)<=3 and absi(q.y)<=2 and not nodes.has(q) and q not in sites:
				options.append(q)
		if options.is_empty():
			stack.pop_back()
			continue
		var next = options[rng.randi_range(0,options.size()-1)]
		nodes[next] = []
		join(p,next)
		stack.append(next)
	for p in sites:
		var choices = []
		for d in STEPS:
			if nodes.has(p+d) and p+d not in sites:
				choices.append(p+d)
		nodes[p] = []
		join(p,choices[rng.randi_range(0,choices.size()-1)])
		pads.append(center(p))
	# A few loops cut down on backtracking, without opening shortcuts through seals.
	for i in 6:
		var a = Vector2i(rng.randi_range(-2,1),rng.randi_range(-1,1))
		var b = a+STEPS[rng.randi_range(0,3)]
		if b not in sites and b not in nodes[a]:
			join(a,b)

func setup(game,f,cell):
	kind = cell.pattern
	generate(cell.variant)
	for j in pads.size():
		var done = cell.done or f.progress.has(pads[j])
		var seal = T.plate(game.arena,pads[j],done)
		seals.append(seal)
		labels.append(Board.caption(game.arena,pads[j]+Vector3.UP*1.12,str(j+1) if kind==4 else SIGNS[j]))
		if not done:
			order.append(j)
			f.plates.append(seal)
	complete = order.is_empty()
	refresh()
	if complete:
		return
	walls = M.pivot(game.arena,0,0,0)
	for p in nodes:
		for d in [Vector2i.RIGHT,Vector2i.DOWN]:
			if not nodes.has(p+d) or p+d in nodes[p]:
				continue
			var mid = (center(p)+center(p+d))*0.5
			var half = Vector3(0.17,2.64,HALF.z+0.17) if d.x else Vector3(HALF.x+0.17,2.64,0.17)
			var c = mid+Vector3.UP*half.y
			f.barriers.append(AABB(c-half,half*2))
			M.box(walls,"392c41" if kind==4 else "244152",c.x,c.y,c.z,half.x*2,half.y*2,half.z*2)
			for y in [0.19,1.42,4.92]:
				M.box(walls,("ffa246" if kind==4 else "79ffe1") if y<1 else "947355",mid.x,y,mid.z,half.x*2+0.02,0.067,half.z*2+0.02,0.62 if y<1 else 0.0)
			M.box(walls,"907456",mid.x,2.65,mid.z,0.39,5.3,0.39)

func refresh():
	for i in pads.size():
		labels[i].modulate = Color(T.JADE if i not in order else ("ffdf86" if i==pending or (kind==4 and i==order.front()) else "eee2cc"))

func press(game,j):
	var f = game.features
	if j not in order or j==pending:
		return
	var hits = [j]
	if kind==4 and j!=order.front():
		message = "Find seal "+str(order.front()+1)+" first"
		fade = 1.6
		game.score.effect("warning")
		return
	if kind==5:
		if pending<0:
			pending = j
			game.score.effect("plate")
			refresh()
			return
		if SIGNS[j]!=SIGNS[pending]:
			pending = -1
			message = "Mismatch   /   Choose a new pair"
			fade = 1.6
			game.score.effect("warning")
			refresh()
			return
		hits.append(pending)
		pending = -1
	for k in hits:
		f.progress[pads[k]] = 1
		order.erase(k)
		f.plates.erase(seals[k])
		seals[k].queue_free()
		seals[k] = T.plate(game.arena,pads[k],true)
	game.score.effect("plate")
	refresh()
	complete = order.is_empty()
	if complete:
		f.barriers.clear()
		var lower = walls.create_tween()
		lower.tween_property(walls,"position:y",-5.6,0.76).set_trans(Tween.TRANS_SINE)
		lower.tween_callback(walls.queue_free)
	f.save_progress(game)

func tick(game,feet,dt):
	if complete:
		return
	fade -= dt
	var j = pads.find_custom(func(p):return feet.distance_to(p)<0.85)
	if game.lift!=0 or game.altitude>0.03:
		j = -1
	if j!=last_pad:
		last_pad = j
		if j>=0:
			press(game,j)
	if complete:
		return
	if kind==4:
		game.hint = "Find seal %d   /   %d of 4"%[order.front()+1,4-order.size()]
	else:
		game.hint = ("Match "+SIGNS[pending] if pending>=0 else "Find two matching seals")+"   /   %d of 3 pairs"%int((6-order.size())/2.0)
	if fade>0:
		game.hint = message

func path(a,b):
	var todo = [a]
	var prev = {a:a}
	while todo.size():
		var p = todo.pop_front()
		if p==b:
			var result = [center(b)]
			while p!=a:
				p = prev[p]
				result.push_front(center(p))
			return result
		for q in nodes[p]:
			if not prev.has(q):
				todo.append(q)
				prev[q] = p
	return []

func demo_target(game):
	var feet = game.cam.position*Vector3(1,0,1)
	if route.is_empty():
		var origin = Vector2i(roundi(feet.x/(2*HALF.x)),roundi(feet.z/(2*HALF.z)))
		var j = order.front() if pending<0 else (pending^1)
		route = path(origin,SITES[j])
	while route.size()>1 and feet.distance_to(route.front())<0.24:
		route.pop_front()
	var target = route.front()
	if feet.distance_to(target)<0.25:
		route.clear()
	return target
