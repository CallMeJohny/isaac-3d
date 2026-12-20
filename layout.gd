extends RefCounted

const DIRS = [Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]

static func generate(pool:Array):
	var order = [Vector2i.ZERO]
	var branches = DIRS.duplicate()
	branches.shuffle()
	for d in branches.slice(0,3):
		order.append(d)
	while order.size()<14:
		var p = order.pick_random()+DIRS.pick_random()
		if not order.has(p) and abs(p.x)<=3 and abs(p.y)<=3:
			order.append(p)
	var queue = [Vector2i.ZERO]
	for i in 14:
		for d in DIRS:
			var p = queue[i]+d
			if order.has(p) and not queue.has(p):
				queue.append(p)
	var types = [2,4,5,1,2,4,5,1,2,4,5]
	types.shuffle()
	var special = range(2,12)
	special.shuffle()
	var loot = special.slice(0,randi_range(5,6))
	var result = {}
	for i in 14:
		var kind = 1 if i==0 else (3 if i==12 else (6 if i==13 else types.pop_back()))
		var pos = Vector3([-1,1].pick_random()*randf_range(1.65,2.52),0,randf_range(-3.6,3.6))
		result[queue[i]] = {type=kind,mode=["Blood Market","Sacrifice","Locked Vault","Rest Chamber"][special.find(i)] if i in special.slice(0,4) else "",done=false,drops=[],gift=pool[loot.find(i)] if i in loot and i!=special[3] else "",altar=pos}
	return result

static func route(plan,start):
	var queue = [start]
	var first = {start:Vector2i.ZERO}
	var target = Vector2i.ZERO
	while queue.size():
		var p = queue.pop_front()
		if not plan[p].done:
			if plan[p].type not in [3,6]:
				return first[p]
			if plan[p].type==3 or target==Vector2i.ZERO:
				target = first[p]
		for d in DIRS:
			if plan.has(p+d) and not first.has(p+d):
				queue.append(p+d)
				first[p+d] = d if p==start else first[p]
	return target
