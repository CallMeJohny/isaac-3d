extends RefCounted

const Trials = preload("trials.gd")
const Hazards = preload("hazards.gd")
const Boulder = preload("boulder.gd")

var board
var targets := {}
var barriers:Array[AABB] = []

func shoot(game,eye):
	if board and targets.has(eye):
		board.shoot(game,targets[eye])

func install_hazards(game,tiles):
	hazards = Hazards.merge(tiles)
	for area in hazards:
		if area.kind=="pit":
			area.node = Hazards.pit(game.arena,area.pos,area.half)
		else:
			area.teeth = Hazards.spikes(game.arena,area.pos,area.half)

var solids := {}
var rocks := {}
var hazards := []
var plates := []
var progress := {}
var spawn := Vector3.ZERO
var puzzle := false
var fall_time := 0.0
var via_center := true
var on_stair := false
var wall:Node3D
var outward := Vector3.ZERO

func mark_wall(game,d):
	var M = preload("models.gd")
	outward = game.world(d)
	wall = Node3D.new()
	game.arena.add_child(wall)
	wall.position = outward*(game.bounds-Vector3.ONE*0.19)
	wall.rotation.y = atan2(-outward.x,-outward.z)
	var path = [Vector2(-0.2,0.05),Vector2(0.23,0.73),Vector2(-0.15,1.21),
		Vector2(0.1,1.57),Vector2(-0.32,2.14),Vector2(0.21,2.81)]
	for i in range(1,path.size()):
		var p = (path[i]+path[i-1])/2
		var delta = path[i]-path[i-1]
		for layer in 2:
			M.box(wall,["16111d","72f5cf"][layer],p.x,p.y,layer*0.044,delta.length()+0.035,
				[0.133,0.029][layer],0.057,layer*1.6).rotation.z = delta.angle()
		if i%2==0:
			M.box(wall,"72f5cf",p.x-0.21,p.y,0.045,0.45,0.021,0.036,1.3).rotation.z = -0.3
	var lamp = OmniLight3D.new()
	wall.add_child(lamp)
	lamp.position = Vector3(0,1.5,0.48)
	lamp.light_color = Color("6cf3d4")
	lamp.light_energy = 1.75
	lamp.omni_range = 2.8

func wall_hint(game,feet):
	if wall and wall.position.distance_to(feet)<4.0:
		game.hint = "Cracked stone   /   Shoot the seam"

func try_wall(game,p):
	if not wall or not game.unlocked or p.y>3.1 or p.y<0:
		return false
	if p.dot(outward)<absf(game.bounds.dot(outward)) or absf(p.dot(outward.cross(Vector3.UP)))>1.0:
		return false
	if not game.Plan.expose(game.dungeon,game.here,game.items):
		return false
	game.spark(wall.position+Vector3.UP*1.5,Color.AQUAMARINE,1.8)
	wall.queue_free()
	wall = null
	game.ledger.add("secrets")
	game.score.effect("stone")
	game.update_doors(true)
	game.map_ui.discover(game.dungeon,game.here)
	game.remember()
	return true

func treasury(game,cell):
	puzzle = true
	progress = cell.get("progress",{})
	cell.progress = progress
	for i in cell.challenge:
		var pos = Vector3(-3.7 if i==0 else 3.7,0,-1.7 if i==0 else 1.7)
		var top = pos+Vector3.UP*1.0
		Trials.platform(game.arena,pos,1.0)
		game.obstacles.append(top)
		solids[top] = true
		var pressed = cell.done or progress.has(top)
		var plate = Trials.plate(game.arena,top,pressed)
		if not pressed:
			plates.append(plate)
		if cell.challenge==2:
			var trap = Vector3(pos.x,0,-pos.z*0.34)
			Hazards.spikes(game.arena,trap)
			hazards.append({pos=trap,kind="spikes"})


func setup(game, cell: Dictionary):
	spawn = game.cam.position
	if cell.has("crack"):
		mark_wall(game,cell.crack)
	if cell.get("challenge",0)>0:
		treasury(game,cell)
		return
	if not cell.has("trial"):
		return
	puzzle = cell.trial>=5
	progress = cell.get("progress",{})
	cell.progress = progress
	if cell.has("pattern"):
		board = preload("labyrinth.gd").new() if cell.pattern>=4 else preload("switchboard.gd").new()
		board.setup(game,self,cell)
		if cell.done:
			bridge(game)
		return
	var tiles := []
	for obj in Trials.layout(cell.trial,game.dims,game.obstacles,cell.get("variant",0),game.architecture.scale.x):
		var pos: Vector3 = obj.pos
		var top: Vector3 = pos+Vector3.UP*obj.height
		match obj.kind:
			"rock","platform":
				if obj.kind=="rock":
					if progress.get(pos,0)>=2:
						continue
					rocks[top] = Boulder.build(game.arena,pos,obj.height)
					if progress.get(pos,0)==1:
						Boulder.damage(rocks[top],false)
				else:
					Trials.platform(game.arena,pos,obj.height)
				solids[top] = true
				game.obstacles.append(top)
			"plate":
				var pressed: bool = cell.done or progress.has(pos)
				var node = Trials.plate(game.arena,pos,pressed)
				if not pressed:
					plates.append(node)
			"pit","spikes":
				tiles.append(obj)
	install_hazards(game,tiles)

func bridge(game):
	# A solid brass-inlaid cover closes the pits when the gates unlock.
	for h in hazards.duplicate():
		if h.kind!="pit":
			continue
		h.node.queue_free()
		game.M.box(game.arena,"372d41",h.pos.x,0.049,h.pos.z,h.half.x*2,0.08,h.half.y*2)
		for s in [-1,1]:
			game.M.box(game.arena,"6ac7ab",h.pos.x,0.095,h.pos.z+s*(h.half.y-0.09),h.half.x*2,0.014,0.045,0.4)
			game.M.box(game.arena,"6ac7ab",h.pos.x+s*(h.half.x-0.09),0.095,h.pos.z,0.045,0.014,h.half.y*2,0.4)
		hazards.erase(h)

func save_progress(game):
	# Keep the normal combat checkpoint intact while recording changes to scenery.
	game.checkpoint.plan[game.here].progress = progress.duplicate()
	game.save()

func strike(game, top: Vector3):
	var pos := Vector3(top.x,0,top.z)
	progress[pos] = progress.get(pos,0)+1
	var broken: bool = progress[pos]>=2
	Boulder.damage(rocks[top],broken)
	game.score.effect("stone" if broken else "impact")
	if broken:
		rocks.erase(top)
		solids.erase(top)
		game.obstacles.erase(top)
	save_progress(game)

func tick(game, feet: Vector3,dt:=1.0/60):
	if board:
		board.tick(game,feet,dt)
	else:
		step_plates(game,feet)
	for hazard in hazards:
		var raised = true
		if board and board.complete and hazard.kind=="spikes":
			hazard.teeth.scale.y = 0.01
			continue
		if hazard.get("phase",-1)>=0:
			var beat = fposmod(board.clock+1.6*hazard.phase,3.2)
			raised = beat>1.6
			var height = clampf((beat-1.23)/0.42,0,1)
			hazard.teeth.scale.y = maxf(0.01,height)
		if not Hazards.contains(hazard,feet):
			continue
		if hazard.kind=="spikes" and raised and game.altitude<0.7:
			game.hit(1)
		elif hazard.kind=="pit" and game.altitude<0.03 and game.lift<=0:
			game.hit(1)
			fall_time = 0.001
			game.requested = false

func step_plates(game,feet):
	for plate in plates:
		if game.lift==0 and (feet+Vector3.UP*game.altitude).distance_to(plate.position)<0.77 and absf(plate.position.y-game.altitude)<0.04:
			progress[plate.position] = 1
			Trials.plate(game.arena,plate.position,true)
			plates.erase(plate)
			plate.queue_free()
			game.score.effect("plate")
			via_center = true
			save_progress(game)
			break
	if not plates.is_empty():
		game.hint = "Jump onto the amber plates   •   %d remaining" % plates.size()

func recover(game,dt: float):
	fall_time += dt
	game.cam.position.y = game.eye_height()-9*fall_time*fall_time
	game.wash.color = Color(0.13,0.01,0.025,smoothstep(0.12,0.39,fall_time))
	if fall_time>=0.43:
		fall_time = 0.0
		game.cam.position = spawn
		game.altitude = 0
		game.lift = 0
		game.guard = maxf(game.guard,1.25)
		game.wash.color = Color(0.65,0,0,0.4)
		via_center = true

func demo_target(game) -> Vector3:
	if board:
		return board.demo_target(game)
	var feet := Vector3(game.cam.position.x,0,game.cam.position.z)
	if via_center and feet.length()>0.3:
		return Vector3.ZERO
	via_center = false
	var target: Vector3 = plates[0].position
	if game.lift==0:
		on_stair = game.altitude>=0.98
	if target.y>1.6 and not on_stair:
		for top in solids:
			if top.y==1.0:
				target = top
	var distance := feet.distance_to(Vector3(target.x,0,target.z))
	if game.lift==0 and game.altitude<target.y-0.1 and distance<3.2:
		game.jump_queued = true
	return target
