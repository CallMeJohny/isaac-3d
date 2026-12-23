extends RefCounted

const M = preload("models.gd")
const V = preload("vessels.gd")

# Build the folds and axons in the room's batched geometry.
static func cortex(builder):
	var a = builder.a
	for s in [-1,1]:
		for side in [-1,1]:
			for i in 8:
				var p = []
				var r = []
				for j in 17:
					var f = j/16.0
					var x = side*(1.56+i*1.04+0.28*sin(j*1.02+i*2))
					var y = 0.02+5.33*minf(1,f*1.64)+0.13*cos(i+j)
					p.append(Vector3(x,y,s*(5.88-0.18*cos(j*0.8+i*2)-maxf(0,f-0.61)*14)))
					r.append(0.39+0.12*sin(j*0.77+i))
				builder.tube(p,r,Color("984765" if i%2 else "73395a"))
				if (i+builder.variant)%3==0:
					var axon = []
					for pt in p:
						axon.append(pt-Vector3(0,0.51 if pt.y>5 else 0,s*0.5))
					builder.tube(axon,Array(r).map(func(_v):return 0.028),Color("70ffff"),true,5)
					for k in [3,7,12]:
						var bead = M.part(a,"62faff",axon[k].x,axon[k].y,axon[k].z,0.084,0.084,0.084,1.9)
						var t = bead.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
						t.tween_property(bead,"scale",Vector3.ONE*0.155,0.48+k*0.025)
						t.tween_property(bead,"scale",Vector3.ONE*0.044,0.48+k*0.025)
			for j in 4:
				var z = side*(1.83+j*1.06)
				builder.tube([Vector3(s*9.83,0,z),Vector3(s*9.6,1.5,z+0.29),Vector3(s*9.82,3,z-0.36),Vector3(s*9.5,4.7,z),Vector3(s*8.92,5.75,z)],[0.44,0.51,0.38,0.59,0.41],Color("854267"))
		for i in 13:
			var x = s*(0.6+i*0.69)
			builder.tube([Vector3(x,5.6,-0.5),Vector3(x*0.83,5.28,0),Vector3(x,5.6,0.5)],[0.085,0.07,0.085],Color("ffd8b3"),true)

static func ward(builder,env):
	var a = builder.a
	env.fog_light_color = Color("7b99b3")
	env.fog_density = 0.023
	env.ambient_light_energy = 0.61
	for s in [-1,1]:
		for j in [-1,0,1]:
			var x = j*5.7
			M.box(a,"3a5567",x,5.62,s*2.7,3.8,0.17,1.03)
			M.box(a,"d5ffff",x,5.51,s*2.7,3.55,0.055,0.84,1.2)
		for side in [-1,1]:
			var bay = M.pivot(a,side*5.62,0,s*5.92)
			if s==-1:
				bay.rotation.y = PI
			M.box(bay,"325168",0,1.28,0,8.48,0.14,0.16)
			M.box(bay,"7adccc",0,1.42,0,8.48,0.049,0.17,0.44)
			for i in [-1,1]:
				M.box(bay,"345566",i*1.57,3.19,0,3.16,2.52,0.18)
				M.box(bay,"a5c9e6",i*1.57,3.19,-0.11,2.94,2.32,0.04,0.6)
				for k in 6:
					M.box(bay,"77929c",i*1.57,4.24-k*0.19,-0.17,3.04,0.065,0.11).rotation.x = 0.41
				for k in 5:
					var cloth = M.box(bay,"698f98" if k%2 else "849fab",i*(3.92-k*0.215),2.65,-0.21,0.27,4.9,0.095)
					cloth.rotation.y = 0.47 if k%2 else -0.47
			# A floating hospital bed, a pillow, two rails and a bedside monitor.
			var bed = M.pivot(bay,0,0.56,-0.59)
			M.box(bed,"41606c",0,0,0,2.81,0.14,0.91)
			M.box(bed,"e9e9e4",0,0.15,0,2.78,0.21,0.9)
			M.box(bed,"84bdcc",-0.36,0.25,0,1.98,0.17,0.94)
			M.part(bed,"fff7ec",1,0.31,0,0.39,0.14,0.39)
			for end in [-1,1]:
				M.box(bed,"c1d9e3",end*1.42,0.21,0,0.08,0.76,1.04)
				M.box(bed,"364857",end*1.13,-0.22,0,0.08,0.42,0.08)
				M.part(bed,"253343",end*1.13,-0.41,0,0.105,0.105,0.086)
			var drift = bed.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
			drift.tween_property(bed,"position:y",0.86,2.2+side*0.3)
			drift.tween_property(bed,"position:y",0.56,2.2+side*0.3)
			M.box(bay,"284253",2.05,1,-0.45,0.07,2,0.07)
			M.box(bay,"1c2b43",2.05,1.84,-0.45,1.14,0.82,0.23)
			var path = [Vector2(-0.49,0),Vector2(-0.21,0),Vector2(-0.11,-0.12),Vector2(0,0.31),Vector2(0.1,-0.21),Vector2(0.19,0),Vector2(0.49,0)]
			for j in range(1,path.size()):
				var v = path[j]-path[j-1]
				var q = path[j-1]+v*0.5
				M.box(bay,"77ffcb",2.05+q.x,1.84+q.y,-0.58,v.length(),0.033,0.02,1.55).rotation.z = v.angle()
			for i in 2:
				M.box(a,"ccf7ee",s*9.91,2.34,side*3.46,0.1,1.51 if i else 0.44,0.44 if i else 1.51,0.58)

			batch(bay)
			batch(bed)

# Retain the drifting bed transform while batching repeated rails and blinds.
static func batch(parent):
	var groups = {}
	for part in parent.get_children():
		if part is MeshInstance3D:
			var key = [part.mesh,part.material_override]
			if not groups.has(key):
				groups[key] = []
			groups[key].append(part)
	for key in groups:
		var pieces = groups[key]
		if pieces.size()<3:
			continue
		var group = MultiMeshInstance3D.new()
		var mm = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = key[0]
		mm.instance_count = pieces.size()
		for i in pieces.size():
			mm.set_instance_transform(i,pieces[i].transform)
			pieces[i].free()
		group.multimesh = mm
		group.material_override = key[1]
		parent.add_child(group)

static func guardian(kind,role):
	var root = Node3D.new()
	if kind=="reflection":
		var body = V.portrait(role)
		batch(body.get_child(0).get_child(0))
		batch(body.get_child(0))
		body.name = "Double"
		body.scale = Vector3.ONE*1.52
		root.add_child(body)
		var halo = M.pivot(root,0,1.58,-0.42)
		halo.name = "Halo"
		for i in 16:
			var spoke = M.pivot(halo,0,0,0)
			spoke.rotation.z = TAU*i/16
			M.box(spoke,"99fff1",0,1.38,0,0.37,0.045,0.08,1.4)
			M.part(spoke,"c4f6ff",0,1.55,0,0.038,0.17 if i%2 else 0.082,0.04,0.8,true)
	else:
		var brain = M.pivot(root,0,1.69,0)
		for s in [-1,1]:
			M.part(brain,"7b2c52",s*0.69,0,0,0.77,1.07,1.06)
			for i in 5:
				var a = i*0.63-1.26
				for j in 7:
					var b = j*0.48-1.44
					M.part(brain,"db7597" if (i+j)%3 else "a85078",s*(0.72+0.61*sin(a)),cos(b)*cos(a)*0.95+0.12,sin(b)*cos(a)*0.99,0.26,0.32,0.276)
			for i in 5:
				M.part(brain,"69eaea",s*(0.58+0.19*i),-0.65,0,0.066,0.72+0.2*sin(i),0.065,0.7,true).rotation.z = PI+s*0.37
		M.part(brain,"28132e",0,0,1,0.64,0.46,0.35)
		M.part(brain,"6fffff",0,0,1.28,0.34,0.34,0.14,1.8)
		M.part(brain,"241631",0,0,1.4,0.074,0.24,0.05)
		batch(brain)
	return root

static func act(e,dt,feet,arena):
	var pos = e.node.position
	var dir = pos.direction_to(feet)
	var phase = e.hp<=e.max_hp*0.5
	var shots = 0
	var strike = false
	e.timer -= dt
	var v = Vector3.ZERO
	if e.k=="reflection":
		var halo = e.node.get_node("Halo")
		halo.rotation.z += dt*(1.5 if phase else 0.63)
		var mirror = (e.get("prev",feet)-feet)/maxf(dt,0.001)
		e.prev = feet
		v = mirror.limit_length(4.5)*(0.87 if phase else 0.65)+dir*clampf(pos.distance_to(feet)-6,-2,2)
		if e.get("delay",-1.0)>0:
			e.delay -= dt
			if e.delay<=0:
				shots = 5 if phase else 3
				halo.scale = Vector3.ONE
				e.delay = -1.0
		if e.timer<=0 and shots==0:
			e.timer = 2.45 if phase else 3.3
			shots = 14 if phase else 10
	else:
		var brain = e.node.get_child(0)
		brain.position.y = 1.69+0.145*sin(e.timer*4)
		brain.scale = Vector3.ONE*(1.0+0.05*sin(e.timer*8))
		v = dir.cross(Vector3.UP)*sin(e.timer*2)*2.65+dir*clampf(pos.distance_to(feet)-7,-1,1.5)
		if not e.has("memories"):
			e.memories = []
		if e.timer<=1.28-e.memories.size()*0.32 and e.memories.size()<(3 if phase else 2):
			e.warned = true
			var mark = M.part(arena,"ff5267",feet.x,0.085,feet.z,1.36,0.02,1.36,0.83)
			e.memories.append(mark)
		if e.timer<=0:
			for mark in e.memories:
				strike = strike or feet.distance_to(mark.position)<1.36
				var flash = mark.create_tween()
				flash.tween_property(mark,"scale",Vector3(0.12,3,0.12),0.19)
				flash.tween_callback(mark.queue_free)
			e.memories.clear()
			e.timer = 2.31 if phase else 3.15
			e.warned = false
			shots = 7 if phase else 5
	return {velocity=v,shoot=shots,contact=true,damage=strike,vulnerable=true}

static func volley(g,e,feet,count):
	var p = e.node.position+Vector3.UP*1.24
	if e.k=="synapse":
		for s in [-1,1]:
			g.fire_hostile(p+Vector3(s*1.03,0,0),feet+Vector3.UP,e.k,count)
	elif count>=9:
		g.fire_hostile(p,feet+Vector3.UP,e.k,count)
	else:
		g.fire_hostile(p,e.aim,e.k,count)
