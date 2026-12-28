extends RefCounted

const FLIGHT_SPEED := 3.35

# A planted bomb can carry more than one payload. Its warning ring and damage
# use the same radius, including the risk to the player.
static func radius(g) -> float:
	return 4.65 if "Powder Keg" in g.items else 3.4

static func detonate(g,p):
	var reach = radius(g)
	if "Iron Rain" in g.items:
		for j in 12:
			g.launch(p+Vector3.UP*0.9,Vector3.FORWARD.rotated(Vector3.UP,j*TAU/12)*24,0.65,{"child":true})
	if "Quiet Fuse" in g.items:
		for shot in g.shots.duplicate():
			if shot.node.position.distance_to(p)<reach+2:
				shot.node.queue_free()
				g.shots.erase(shot)
	for e in g.foes:
		var distance: float = g.flight.core.distance_to(p)-e.r if g.flight else e.node.position.distance_to(p)-1.5
		if e.hp<=0 or not e.vulnerable or distance>reach:
			continue
		if "Ice Mine" in g.items:
			e.slow = maxf(e.slow,3.0)
			g.spark(e.node.position,Color.SKY_BLUE,0.85)
		if "Spore Charge" in g.items:
			e.poison = maxf(e.poison,6.0)
			g.spark(e.node.position,Color.GREEN_YELLOW,0.85)

static func cast(g) -> bool:
	match g.selected:
		"Book of Cinders":
			if g.foes.is_empty():
				return false
			for i in range(-4,5):
				g.special_shot(i*0.14,0.86,{"lance":true})
		"Tide Codex":
			if g.shots.is_empty() and g.foes.is_empty():
				return false
			g.reflect = maxf(g.reflect,3.0)
			for i in mini(8,g.shots.size()):
				var shot = g.shots.pop_back()
				g.launch(shot.node.position,-shot.v.normalized()*24,0.9,{"seek":true})
				shot.node.queue_free()
		"Mercy Psalm":
			if g.foes.is_empty() and g.shots.is_empty():
				return false
			g.guard = maxf(g.guard,3.5)
			g.spark(g.cam.position-Vector3.UP*0.4,Color.GOLD,1.4)
		"Hunter Folio":
			if g.foes.is_empty():
				return false
			for e in g.foes:
				if not e.vulnerable:
					continue
				e.slow = maxf(e.slow,3.2)
				var target = e.node.position+Vector3.UP*e.r
				var direction = g.cam.position.direction_to(target)
				if direction:
					g.launch(g.cam.position,direction*29,1.6,{"seek":true,"lance":true})
		_:
			return false
	return true

static func volley(g):
	if "Backbite" in g.items:
		g.special_shot(PI,0.75,{"child":true})
	if "Hollow Reed" in g.items and g.volleys%4==0:
		for side in [-1,1]:
			g.special_shot(side*0.84,0.56,{"seek":true,"child":true})
	if "Coil Clock" in g.items and g.volleys%5==0 and not g.foes.is_empty():
		g.skill_left = maxf(0,g.skill_left-0.48)
	if "Spindle" in g.items and g.volleys%3==0:
		for side in [-1,1]:
			g.launch(g.cam.position,-g.cam.basis.z*26,0.58,{"child":true,"orbit":0.48,"phase":side*PI/2})

static func bank(g,shot,normal):
	if "Briar Hook" in g.items:
		shot.lance = true
	if "Bell Glass" in g.items:
		shot.v *= 1.18
		shot.mult *= 1.25
	# Both hit forks and bank fragments are terminal. Even a piercing,
	# returning double ricochet can create only one pair of fragments.
	if "Prism Shell" not in g.items or shot.get("child",false) or shot.get("forked",false):
		return
	shot.forked = true
	var axis = Vector3.RIGHT if absf(shot.v.normalized().y)>0.94 else Vector3.UP
	for side in [-1,1]:
		var speed = shot.v.rotated(axis,side*0.36)
		if speed.dot(normal)<0:
			speed = speed.bounce(normal)
		fragment(g,shot,shot.node.position,speed,0.4)

static func fragment(g,shot,pos,speed,fraction):
	# Fragments inherit a parent's velocity, already scaled once by launch.
	if g.flight:
		speed /= FLIGHT_SPEED
	if "Siege Core" in g.items:
		speed /= 0.65
	var flags = {"child":true,"chill":shot.get("chill",false),"lance":shot.get("lance",false),"seek":shot.get("seek",false)}
	var dart = g.launch(pos,speed,shot.mult*fraction,flags)
	dart.targets = shot.targets.duplicate()
	return dart

static func contact(g,e,shot,p,damage):
	if shot.get("chill",false):
		e.slow = maxf(e.slow,1.8)
	if "Wax Spine" in g.items:
		e.slow = maxf(e.slow,0.85)
	if "Salt Scab" in g.items and e.poison>0:
		g.burst(p,2.4,damage*0.28)
		g.spark(p,Color.YELLOW_GREEN,0.7)
	elif "Salt Scab" in g.items:
		e.poison = 0.55
	if "Chill Wire" in g.items:
		for other in g.foes:
			if other!=e and other.vulnerable and other.node.position.distance_to(p)<4.0:
				other.slow = maxf(other.slow,1.25)
	if "Moth Wing" in g.items and shot.targets.size()==1:
		shot.seek = true
	if "Viper Egg" in g.items and e.hp<=e.max_hp*0.5:
		e.poison = maxf(e.poison,4.0)

static func death(g,e):
	var p = e.node.position+Vector3.UP*e.r
	if "Ash Tail" in g.items:
		for f in g.foes:
			if f.hp>0 and f.vulnerable:
				var dir = p.direction_to(f.node.position+Vector3.UP*f.r)
				if dir:
					g.launch(p,dir*22,0.72,{"seek":true,"child":true})
					break
	if "Rime Bell" in g.items and e.slow>0:
		g.burst(p,3.2,2.5+g.depth*0.45)
		g.spark(p,Color.SKY_BLUE,1.6)
