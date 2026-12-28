extends RefCounted

const M = preload("models.gd")
const DEPTHS = ["Hollow House","Grayhold","The Ossuary","Saltworks","Drowned Belfry","Cinderfall","The Living Core","The Cortex","The Sleeping Ward","The Open Sky"]
const STYLES = [4,5,1,6,7,2,3,8,9]
const LORDS = ["puppet","crusher","warden","regent","toll","harrow","heart","synapse","reflection","custodian"]
const NAMES = ["THE DOLLMAKER","IRON HEADSMAN","THE BUTCHER","SALT REGENT","THE LAST BELL","THE HARROW","THE LAST PULSE","THE SYNAPSE","MY REFLECTION","THE LAST CUSTODIAN"]
const OLD = ["hound","priest","crusher","leech","widow","harrow","heart"]
const AMBUSH = ["sentry","burrower","ram","hexer"]
const BROOD = ["mimic","spool","guard","lancer","bellman","drowned"]
const ROCK = ["shard","miner","prism","cinder","kiln","salamander"]
const BONE = ["artery","graft","suture","marrow","choir","oracle"]
const DREAM = ["axon","coil","glia","drip","scanner","orderly"]
const NEW = ["wick","shears","nautilus","corona"]
const POOLS = [
	["spool","mimic","beetle","slug","hound","burrower","moth","wick"],
	["guard","lancer","ram","sentry","hound","beetle","priest","shears","wick"],
	["marrow","choir","oracle","priest","hexer","slug","wasp","wick","shears"],
	["shard","miner","prism","burrower","sentry","lancer","ram","nautilus"],
	["bellman","drowned","widow","oracle","hexer","leech","moth","nautilus","shears"],
	["cinder","kiln","salamander","ram","priest","shard","hound","corona","wick"],
	["artery","graft","suture","leech","widow","marrow","oracle","corona","nautilus"],
	["axon","prism","oracle","coil","graft","hexer","glia","choir","nautilus"],
	["drip","lancer","drowned","scanner","mimic","bellman","orderly","spool","oracle"]]

static func wave(depth,room,variant):
	var pool = POOLS[depth-1]
	var result = []
	if room==6:
		result.append(LORDS[depth-1])
	var size = [3,4,4,5,5,6,6,7,7][depth-1]
	if room==6:
		size = 1 if depth>=8 else (2 if depth<=2 else 3)
	var start = (room+variant)%pool.size()
	# Coprime strides keep every wave varied even in the smaller pools.
	var stride = 3 if pool.size()==8 else 2
	for i in size-result.size():
		result.append(pool[(start+i*stride)%pool.size()])
	return result

const RADII = {
	"axon":0.84,"coil":0.74,"glia":0.84,"drip":0.82,"scanner":0.88,"orderly":0.83,
	"wick":0.68, "shears":0.84, "nautilus":0.89, "corona":0.97,
	"puppet":1.3, "regent":1.38, "toll":1.35, "warden":1.1, "crusher":1.32,
	"priest":0.94, "hound":0.67, "leech":0.52, "widow":0.83, "harrow":1.28, "heart":1.5,"synapse":1.53,"reflection":1.13
}

static func radius(kind: String) -> float:
	return RADII.get(kind,0.75)

static func spawn_position(preferred: Vector3, camera: Vector3, dims: Vector3, obstacles: Array, foes: Array, kind: String, bay_scale: float, walls:Array=[]) -> Vector3:
	var player := Vector2(camera.x,camera.z)
	var padding := maxf(0.9,radius(kind))
	var rock_radius := bay_scale*0.77
	# Keep the original formation when possible. Search inside the walls, since
	# pushing a blocked spawn out of a pillar can push it back onto the player.
	var best := Vector3.ZERO
	var best_distance := INF
	for x in range(-16,17):
		for z in range(-4,5):
			var candidate := Vector3(x*0.5,0,z)*dims
			var distance := preferred.distance_squared_to(candidate)
			if distance>=best_distance:
				continue
			var point := Vector2(candidate.x,candidate.z)
			if point.distance_to(player)<5.0+padding:
				continue
			if walls.any(func(b): return b.grow(padding).has_point(candidate)):
				continue
			if obstacles.any(func(o): return point.distance_to(Vector2(o.x,o.z))<rock_radius+padding):
				continue
			if foes.any(func(e): return candidate.distance_to(e.node.position)<padding+e.r+0.6):
				continue
			if distance==0:
				return candidate
			best = candidate
			best_distance = distance
	assert(best_distance<INF,"No safe spawn in this room")
	return best

static func build(k,role=0):
	if k in ["reflection","synapse"]:
		return preload("dream.gd").guardian(k,role)
	if k in DREAM:
		return preload("apparitions.gd").build(k)
	if k in NEW:
		return preload("adversaries.gd").build(k)
	if k in AMBUSH:
		return preload("ambush.gd").build(k)
	if k in BROOD:
		return preload("brood.gd").build(k)
	if k in ROCK:
		return preload("saltborn.gd").build(k)
	if k in BONE:
		return preload("marrowborn.gd").build(k)
	if k in OLD:
		return preload("fiends.gd").build(k)
	if k not in LORDS or k=="warden":
		var old = M.build(k)
		preload("flesh.gd").viscera(old,k)
		return old
	var root = Node3D.new()
	var b = M.pivot(root,0,1.55,0)
	b.tree_entered.connect(_float_body.bind(b),CONNECT_ONE_SHOT)
	return _detail(root,b,k)

static func _float_body(b):
	var motion = b.create_tween().set_loops()
	motion.tween_property(b,"position:y",1.77,0.72).set_trans(Tween.TRANS_SINE)
	motion.tween_property(b,"position:y",1.55,0.72).set_trans(Tween.TRANS_SINE)

static func _detail(root,b,k):
	match k:
		"puppet":
			M.part(b,"441b27",0,-0.56,0,1.09,0.89,0.76,0,true)
			M.part(b,"b18768",0,0.42,0,0.78,0.74,0.65)
			for side in [-1,1]:
				M.part(b,"241622",side*0.32,0.5,0.59,0.215,0.23,0.1)
				M.part(b,"fd3322",side*0.32,0.5,0.69,0.077,0.072,0.06,2)
				for i in 3:
					var arm = M.pivot(b,side*0.58,0.16-i*0.32,0)
					arm.rotation.z = side*(0.66-i*0.65)
					M.box(arm,"773c28",side*0.52,0,0,1.03,0.15,0.19)
					M.part(arm,"cc976b",side,0,0,0.17,0.17,0.18)
					M.part(arm,"b6aca6",side,0,0.37,0.105,0.59,0.09,0,true).rotation.x=PI/2
					M.box(b,"907860",side*(0.42+i*0.36),2.1,0,0.018,3.8,0.018)
			for i in 10:
				M.box(b,"411625",i*0.092-0.42,0.08,0.58,0.03,0.18,0.05).rotation.z = 0.41
		"regent":
			M.part(b,"334370",0,0,0,0.85,1.23,0.76)
			for i in 13:
				var a = TAU*i/13
				var x = cos(a)
				var y = sin(a)
				M.part(b,"7eefff",x,y,0,0.23,0.86,0.21,0.55,true).rotation.z=a-PI/2
				M.part(b,"27729a",x*0.74,y*0.74,0.4,0.25,0.61,0.23,0.35,true).rotation.z=a-PI/2
			M.part(b,"fe807a",0,0,0.76,0.43,0.51,0.16,1.2)
			M.part(b,"24142a",0,0,0.91,0.11,0.36,0.04)
		"toll":
			for i in 14:
				var r = 0.42+pow(i/13.0,3)*0.68
				M.part(b,"9d6330" if i%4 else "edba6d",0,1.1-i*0.138,0,r,0.24,r,0.14)
			M.part(b,"302427",0,-1.03,0,0.26,0.37,0.26)
			for side in [-1,1]:
				for i in 9:
					M.part(b,"476464",side*(0.65+0.68*sin(PI*i/10)),0.9-0.24*i,0.22,0.18,0.22,0.14)
				M.part(b,"bcffef",0.26*side,0.19,0.54,0.16,0.036,0.04,2).rotation.z=side*0.35
	var tissue = preload("fiends.gd").tissue(b)
	match k:
		"puppet":
			# A broken porcelain cheek, a seam of brass staples and a loom shuttle crown.
			b.rotation.z = -0.13
			for i in 7:
				var a = i*0.39-1.6
				M.part(b,"d8bf98",0.31+cos(a)*0.34,0.5+sin(a)*0.31,0.56,0.102,0.148,0.09).rotation.z=a
			for i in 8:
				M.box(b,"c58648",-0.08+sin(i)*0.035,0.24+i*0.104,0.66-i*0.022,0.18,0.033,0.071).rotation.z=sin(i)*0.28
			for j in 5:
				tissue.tube("622d24",[Vector4(-0.54+j*0.24,0.83,0.18,0.13),Vector4(-0.53+j*0.19,1.26,0,0.086),Vector4(-0.81+j*0.36,1.88-0.09*j,0,0.045)])
			M.box(b,"ab7246",-0.06,1.71,0,2.1,0.12,0.26).rotation.z=-0.26
		"regent":
			# Cleaved mineral fins sprout irregularly out of a fossil spiral.
			for i in 28:
				var a = i*0.49
				var r = 0.13+i*0.033
				var gem = M.box(b,"b3f4ea" if i%4 else "613987",cos(a)*r,sin(a)*r,0.94-i*0.012,0.04+i*0.008,0.14+0.33*abs(sin(i*3.86)),0.13,0.16)
				gem.rotation = Vector3(sin(i)*0.76,0.2,a+0.47)
			for i in 6:
				M.box(b,"6a8ebb",-0.7-i*0.094,0.6,0.33,0.16,1.45+sin(i*4.3),0.23).rotation.z=0.46
		"toll":
			# Barnacle clusters and verdigris ribs on an iron diving bell.
			for j in 11:
				var a = TAU*j/11
				var x = cos(a)
				var z = sin(a)
				tissue.tube("436c5d",[Vector4(x*0.28,1.22,z*0.28,0.07),Vector4(x*0.49,0.61,z*0.49,0.054),Vector4(x*0.71,-0.17,z*0.71,0.056),Vector4(x*1.1,-0.73,z*1.1,0.083)])
			for i in 20:
				var x = -0.62+0.17*sin(i*3.8)
				var y = -0.51+0.27*cos(i*1.7)
				M.part(b,"b2ae85",x,y,0.73,0.1,0.1,0.14)
				M.part(b,"182e36",x,y,0.85,0.059,0.068,0.055)
			for i in 8:
				var link = MeshInstance3D.new()
				var chain = TorusMesh.new()
				chain.inner_radius = 0.088
				chain.outer_radius = 0.13
				link.mesh = chain
				b.add_child(link)
				link.position = Vector3(0.5-0.36*sin(i*0.65),1.09+0.17*i,0.12)
				link.rotation = Vector3(PI/2,i*PI/2,0)
	preload("ambush.gd").weather(b)
	return root

static func act(e,dt,feet,arena):
	if e.k in ["reflection","synapse"]:
		return preload("dream.gd").act(e,dt,feet,arena)
	if e.k in DREAM:
		return preload("apparitions.gd").act(e,dt,feet,arena)
	if e.k in NEW:
		return preload("adversaries.gd").tick(e,dt,feet)
	if e.k in AMBUSH:
		return preload("ambush.gd").tick(e,dt,feet,arena)
	if e.k in BROOD:
		return preload("brood.gd").tick(e,dt,feet,arena)
	var delta = feet-e.node.position
	delta.y = 0
	var d = delta.length()
	var dir = delta.normalized()
	var across = dir.cross(Vector3.UP)
	e.timer -= dt
	var ready = e.timer<=0
	var v = Vector3.ZERO
	var shots = 0
	var period = 2.4
	var melee = true
	var phase = e.hp<=e.max_hp*0.5
	match e.k:
		"shard":
			v = dir*(4 if e.timer<0.6 else 0.7)
			shots = 7
		"miner":
			v = dir*(5.6 if d<3 else 1.8)
			melee = e.timer<0.6
			period = 1.3
		"prism":
			v = across*2+dir*clampf(d-7,-1,1)
			shots = 3
			period = 1.45
		"cinder":
			v = dir*2.7+across*sin(e.timer*6)*1.5
			shots = 2
		"kiln":
			v = dir*0.67
			shots = 9
			period = 3.4
		"salamander":
			v = dir*2.6+across*2
			period = 1.1
			shots = 1
		"artery":
			period = 1.6
			shots = 5
		"graft":
			v = dir*(6.4 if e.timer<0.55 else 1.2)
			period = 1.85
		"suture":
			v = dir*2.3+across*signf(sin(e.timer*4))*2.4
			shots = 2
			period = 1.25
		"marrow":
			v = dir*1.35
			shots = 4 if d<6 else 1
		"choir":
			v = dir*clampf(d-4,-2,2)
			shots = 6
			period = 2.7
		"oracle":
			v = across*2.25+dir*0.72
			shots = 1
			period = 0.9
		_:
			period = 1.5 if phase else 2.35
			v = dir*clampf(d-3,-1.0,1.8)+across*1.2*sin(e.timer*3)
			shots = {"puppet":3,"crusher":5,"warden":7,"regent":9,"toll":11,"harrow":13,"heart":15}.get(e.k,3)
			if phase:
				shots += 2
			if e.k in ["crusher","harrow","warden"] and e.timer<0.47:
				v = e.heading*(10 if phase else 7)
			if e.timer<0.95 and not e.warned:
				e.warned = true
				e.heading = dir
				var marker = M.part(arena,"ff4116",feet.x,0.08,feet.z,1.3,0.022,1.3,0.7)
				var t = marker.create_tween()
				t.tween_property(marker,"scale",Vector3(0.13,0.04,0.13),0.94)
				t.tween_callback(marker.queue_free)
				e.mark = feet
	var strike = ready and e.has("mark") and feet.distance_to(e.mark)<1.32
	if ready:
		e.timer = period
		e.warned = false
	return {velocity=v,shoot=shots if ready else 0,contact=melee,damage=strike,vulnerable=true}
