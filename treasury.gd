extends RefCounted

const Trials = preload("trials.gd")
const Hazards = preload("hazards.gd")
const Boulder = preload("boulder.gd")
const M = preload("models.gd")
const HINTS = ["Cross the brass catwalk", "Time the alternating spikes", "Break the stone or leap the teeth"]
var style := 0
var clock := 0.0
var complete := false
var aligned := false

func build(game,features,cell):
	var seed_id: int = cell.get("variant",0)
	style = posmod(seed_id,3)
	for i in cell.challenge:
		var s := -1 if i==0 else 1
		var t := -s if seed_id&4 else s
		var plate := Vector3(3.64*s,0,3.88*t)
		match style:
			0:
				# A narrow catwalk across two recessed channels.
				for x in [2.08,5.2]:
					var p := Vector3(x*s,0,3.12*t)
					var half := Vector2(.62,1.56)
					features.hazards.append({pos=p,half=half,kind="pit",node=Hazards.pit(game.arena,p,half)})
				M.box(game.arena,"452e41",plate.x,.019,3.12*t,1.64,.038,3.34)
				for edge in [-.76,.76]:
					M.box(game.arena,"f4ad40",plate.x+edge,.046,3.12*t,.051,.014,3.33,.43)
				for j in 3:
					M.box(game.arena,"ffe79b",plate.x,.047,(1.89+.37*j)*t,.15,.014,.15,.53).rotation.y = PI*.25
				if cell.challenge==2:
					_trap(game,features,Vector3(plate.x,0,1.85*t),Vector2(.74,.37),i)
			1:
				# A split gate. The two halves take turns opening.
				plate.z = 4.12*t
				for j in 2:
					var p := Vector3(plate.x+(-1.07 if j==0 else 1.07),0,2.52*t)
					_trap(game,features,p,Vector2(.95,.91),j)
			2:
				# An elevated seal with a breakable side route.
				plate = Vector3(4.64*s,.62,3.34*t)
				Trials.platform(game.arena,plate-Vector3.UP*plate.y,plate.y)
				game.obstacles.append(plate)
				features.solids[plate] = true
				_rock(game,features,Vector3(2.69*s,0,plate.z))
				_trap(game,features,Vector3(plate.x,0,1.72*t),Vector2(1.02,.52),i)
		# Older runs stored the positions of the original metre-high buttons.
		var old := Vector3(s*3.7,1,s*1.7)
		if features.progress.erase(old):
			features.progress[plate] = 1
		var pressed: bool = cell.done or features.progress.has(plate)
		var node := Trials.plate(game.arena,plate,pressed)
		if not pressed:
			features.plates.append(node)
	tick(game,features,0.0)

func _rock(game,features,p: Vector3):
	var damage: int = features.progress.get(p,0)
	if damage>=2:
		return
	var top := p+Vector3.UP*1.52
	var rock := Boulder.build(game.arena,p,top.y)
	if damage:
		Boulder.damage(rock,false)
	features.rocks[top] = rock
	features.solids[top] = true
	game.obstacles.append(top)

func _trap(game,features,p: Vector3,half: Vector2,offset: int):
	features.hazards.append({pos=p,half=half,kind="spikes",offset=offset,
		teeth=Hazards.spikes(game.arena,p,half)})

func tick(game,features,dt: float):
	if complete:
		return
	clock += dt
	complete = features.plates.is_empty()
	if complete:
		features.bridge(game)
	else:
		game.hint = HINTS[style]+"   /   %d seals left"%features.plates.size()
	for trap in features.hazards:
		if trap.kind=="pit":
			continue
		var beat := fposmod(clock+1.85*trap.offset,3.7)
		var h := smoothstep(1.51,1.87,beat)*(1.0-smoothstep(3.37,3.69,beat))
		if complete or (features.plates.size()==1 and features.plates[0].position.x*trap.pos.x<0):
			h = 0.0
		trap.teeth.scale.y = maxf(.01,h)
		trap.kind = "spikes" if h>.65 else "retracted"

func demo_target(game,features) -> Vector3:
	var p: Vector3 = game.cam.position*Vector3(1,0,1)
	var goal: Vector3 = features.plates[0].position
	# All four entries and the return leg use the clear central cross.
	if features.via_center:
		aligned = false
		if absf(p.x)>1.0 and absf(p.z)>.19:
			return Vector3(p.x,0,0)
		if p.length()>.24:
			return Vector3.ZERO
		features.via_center = false
	var x := goal.x-1.07 if style==1 else goal.x
	var corner := Vector3(x,0,0)
	if not aligned:
		if p.distance_to(corner)>.19:
			return corner
		for h in features.hazards:
			if h.kind!="pit" and absf(h.pos.x-x)<.4 and fposmod(clock+1.85*h.offset,3.7)>.82:
				return corner
		aligned = true
	if style==1 and absf(p.z)<3.82:
		return Vector3(x,0,goal.z)
	if goal.y>game.altitude and game.lift==0 and absf(p.z-goal.z)<2.78:
		game.jump_queued = true
	return goal
