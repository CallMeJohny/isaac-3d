extends RefCounted

const M = preload("models.gd")
const T = preload("trials.gd")
const H = preload("hazards.gd")
const TITLES = ["The Cipher","Hourglass","The Watch","Crossfire","The Labyrinth","Resonance"]
const CLUES = ["Step on the numbered seals in order","Touch every seal before time runs out",
	"Stand in the central ring and shoot the lit eyes in order","Stand on a seal and shoot its matching eye"]
const FOUR = [Vector2i(-3,-2),Vector2i(3,2),Vector2i(-3,2),Vector2i(3,-2)]
const RELAY = [Vector2i(-3,2),Vector2i(-3,-2),Vector2i(3,-2),Vector2i(3,2)]
const PAIRS = [Vector2i(-3,1),Vector2i(0,-2),Vector2i(3,1)]
const LIMIT = [0.0,8.5,9.0,0.0]
var kind:int
var owner
var pads = []
var goals = []
var lamps = []
var seals = []
var labels = []
var order = []
var active := -1
var last_pad := -1
var clock := 0.0
var remaining := 0.0
var entering := true
var mirror := Vector3.ONE
var complete := false
var message := ""
var message_until := 0.0

func location(v):
	return Vector3(v.x*H.TILE,0,v.y*H.TILE)*mirror

func tile(tiles,at,type,phase=-1):
	tiles.append({kind=type,pos=location(at),phase=phase})

static func caption(root,pos,words):
	var label = Label3D.new()
	label.font = preload("marrow_incised.ttf")
	label.text = words
	label.font_size = 56
	label.pixel_size = 0.013
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.outline_size = 15
	label.position = pos
	root.add_child(label)
	return label

func setup(game,features,cell):
	owner = weakref(features)
	kind = cell.pattern
	complete = cell.done
	mirror = Vector3(-1 if cell.variant&4 else 1,1,-1 if cell.variant&8 else 1)
	var tiles = []
	var route = [FOUR,RELAY,FOUR,PAIRS][kind]
	# Keep all four entry corridors clear. The central crossing is always safe.
	for s in [-1,1]:
		match kind:
			0:
				for x in [2,3]:
					for z in [0,1]:
						tile(tiles,Vector2i(s*x,s*z),"pit")
				for x in [-1,0,1]:
					tile(tiles,Vector2i(x,s*2),"spikes",(s+1)/2)
			1:
				for j in [2,3,4]:
					tile(tiles,Vector2i(s*j,0),"spikes",0)
				for j in [-1,0,1]:
					tile(tiles,Vector2i(j,s*2),"spikes",1)
				tile(tiles,Vector2i(s,s),"pit")
			2:
				for x in [2,3]:
					for z in [-1,0,1]:
						tile(tiles,Vector2i(x*s,z),"pit")
				for x in [-1,1]:
					tile(tiles,Vector2i(x,s*2),"spikes")
			3:
				for x in [1,2,3]:
					tile(tiles,Vector2i(s*x,0),"pit")
				for z in [-2,-1]:
					tile(tiles,Vector2i(s,z),"spikes",int(s>0))
		var pos = location(Vector2i(5*s,2*s))
		var top = pos+Vector3.UP*1.1
		if features.progress.get(pos,0)<2:
			features.solids[top] = true
			features.rocks[top] = features.Boulder.build(game.arena,pos,1.1)
			if features.progress.has(pos):
				features.Boulder.damage(features.rocks[top],false)
			game.obstacles.append(top)
	features.install_hazards(game,tiles)
	if kind==2:
		T.plate(game.arena,Vector3.ZERO,complete)
		preload("sanctum.gd")._ring(game.arena,0.061,1.1,0.038,"ffc755",1.3)
	for j in route.size():
		var pad = location(route[j])
		var done = complete or (LIMIT[kind]==0 and features.progress.has(pad))
		var seal = T.plate(game.arena,pad,done) if kind!=2 else M.pivot(game.arena,pad.x,0,pad.z)
		var label = caption(game.arena,pad+Vector3.UP*0.94,"" if kind==2 else str(j+1))
		pads.append(pad)
		seals.append(seal)
		labels.append(label)
		if kind>=2:
			var eye = (pad if kind==2 else -pad)+Vector3.UP*2.15
			goals.append(eye)
			var post = M.pivot(game.arena,eye.x,eye.y,eye.z)
			# Face the firing seal. The iris is readable even when its colour is dim.
			post.look_at(Vector3(0,eye.y,0))
			var halo = preload("sanctum.gd")._ring(post,0,0.68,0.051,"efad4b",0.6)
			halo.rotation.x = PI/2
			for i in 4:
				var stud = M.pivot(post,0,0,0)
				stud.rotation.z = i*PI/2
				M.box(stud,"ffd079",0,0.69,0,0.12,0.12,0.12,0.65).rotation.z = PI/4
			M.part(post,"26172b",0,0,0,0.59,0.49,0.39)
			var lamp = M.part(post,"ffcf5a",0,0,-0.13,0.55,0.415,0.32,1.1)
			M.part(post,"191020",0,0,-0.42,0.104,0.31,0.05)
			M.part(post,"fff2c6",-0.12,0.13,-0.441,0.054,0.054,0.04,1.3)
			lamps.append(lamp)
			caption(post,Vector3.UP*1.01,str(j+1))
			if not done:
				features.targets[eye] = j
		if not done:
			order.append(j)
			features.plates.append(seal)
	complete = order.is_empty()
	if complete:
		features.targets.clear()
	refresh()

func refresh():
	for j in pads.size():
		var live = j in order
		var ready = live and (kind==1 or (j==active if kind==3 else j==order[0]))
		labels[j].modulate = Color(T.JADE if not live else (T.AMBER if ready else "978798"))
		if kind>=2:
			lamps[j].get_parent().visible = live
			var color = T.JADE if not live else (T.AMBER if ready and active>=0 else "785490")
			var mat = StandardMaterial3D.new()
			mat.albedo_color = Color(color)
			mat.emission_enabled = true
			mat.emission = Color(color)
			mat.emission_energy_multiplier = 1.65 if live and ready and active>=0 else 0.25
			lamps[j].material_override = mat

func reset(game,reason):
	var f = owner.get_ref()
	order.clear()
	f.plates.clear()
	for i in pads.size():
		f.progress.erase(pads[i])
		order.append(i)
		if kind>=2:
			f.targets[goals[i]] = i
		if kind!=2:
			seals[i].queue_free()
			seals[i] = T.plate(game.arena,pads[i],false)
		f.plates.append(seals[i])
	remaining = 0
	message = reason
	message_until = clock+1.25
	game.score.effect("warning")
	f.save_progress(game)
	refresh()

func press(game,j):
	var f = owner.get_ref()
	if j not in order:
		return
	if kind==0 and j!=order[0]:
		reset(game,"Wrong seal   /   Start at 1")
		return
	if remaining==0:
		remaining = LIMIT[kind]
	order.erase(j)
	f.plates.erase(seals[j])
	if kind>=2:
		f.targets.erase(goals[j])
		game.spark(goals[j],Color(T.JADE),0.84)
	if kind!=2:
		seals[j].queue_free()
		seals[j] = T.plate(game.arena,pads[j],true)
	game.score.effect("plate")
	if LIMIT[kind]==0:
		f.progress[pads[j]] = 1
		f.save_progress(game)
	if order.is_empty():
		complete = true
		f.targets.clear()
		remaining = 0
	refresh()

func shoot(game,j):
	if complete or active<0 or j not in order:
		return
	if (kind==2 and j==order[0]) or (kind==3 and active==j):
		press(game,j)
	else:
		game.score.effect("impact")

func tick(game,feet,dt):
	clock += dt
	if complete:
		return
	if remaining>0:
		remaining -= dt
		if remaining<=0:
			reset(game,"Time expired   /   Try again")
	var index = -1
	if game.lift==0 and game.altitude<0.03:
		if kind==2:
			if feet.length()<=1.1:
				index = order[0]
		else:
			for j in pads.size():
				if pads[j].distance_to(feet)<0.8:
					index = j
					break
	if index!=last_pad:
		last_pad = index
		active = index
		if active>=0 and kind<2:
			press(game,active)
		refresh()
	if complete:
		return
	var status = "   /   %d left"%order.size()
	if remaining>0:
		status += "   /   %.1fs"%remaining
	if kind==0 or kind==2:
		status = "   /   Next "+str(order[0]+1)+status
	game.hint = message if clock<message_until else CLUES[kind]+status

func demo_target(game):
	var j = order[0]
	var pos = Vector3.ZERO if kind==2 else pads[j]
	var feet = game.cam.position*Vector3(1,0,1)
	if entering:
		if absf(feet.x)>8.1 and absf(feet.z)<5.25:
			return Vector3(feet.x,0,5.55)
		if absf(feet.x)>0.22 and absf(feet.z)>=5.25:
			return Vector3(0,0,feet.z)
		if feet.length()>0.25:
			if game.lift==0 and absf(feet.z)>5:
				game.jump_queued = true
			return Vector3.ZERO
		entering = false
	if kind>=2 and feet.distance_to(pos)<0.6:
		game.cam.look_at(goals[j])
		game.pitch = game.cam.rotation.x
		game.trigger = true
		return feet
	# Route the test pilot through the clear central aisles.
	if kind in [0,3] and absf(feet.x)>0.25 and feet.z*pos.z<0:
		return Vector3(0,0,feet.z)
	if kind in [0,3] and absf(feet.z-pos.z)>0.3:
		return Vector3(0,0,pos.z)
	if game.lift==0 and kind==1 and feet.distance_to(pos)>3.1:
		game.jump_queued = true
	return pos
