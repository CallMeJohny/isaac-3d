extends SceneTree

const Enc = preload("encounters.gd")
const Pulse = preload("pulse.gd")
const Trials = preload("trials.gd")

func _initialize():
	run.call_deferred()

func shot(name):
	if "--capture" not in OS.get_cmdline_user_args():
		return
	await create_timer(0.35).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.godot/"+name+".png")

func run():
	change_scene_to_file("res://fps.tscn")
	await scene_changed
	var g = current_scene
	g.set_physics_process(false)
	g.testing = true
	g.save_path = "res://.godot/combat-test.save"
	seed(35)
	g.begin(0)
	assert(g.foes.is_empty() and g.unlocked)
	var base = g.power()
	g.items.append_array(["Split","Twins","Buckshot"])
	assert(g.power()*6<base*2.2)
	g.items = ["Thorn"]
	for depth in range(1,10):
		var wave = Enc.wave(depth,2,7)
		assert(wave.size()==[3,4,4,5,5,6,6,7,7][depth-1])
		for kind in wave:
			assert(wave.count(kind)==1)
	for i in Enc.NEW.size():
		var kind = Enc.NEW[i]
		var n = Enc.build(kind)
		g.arena.add_child(n)
		n.position = Vector3((i-1.5)*2.65,0,0)
		var e = {node=n,k=kind,timer=0.62,heading=Vector3.ZERO,warned=false}
		var count := 0
		var melee := false
		for frame in 200:
			var action = Enc.act(e,1.0/60,Vector3.BACK*6,g.arena)
			count += action.shoot
			melee = melee or action.contact
		assert(melee if kind=="shears" else count>0)
	g.cam.position = Vector3(0,1.6,6.2)
	g.cam.look_at(Vector3(0,1.0,0))
	await shot("creatures")
	for i in 5:
		var p := Vector3((i-2)*1.1,1.95,3)
		g.fire_hostile(p,p+Vector3.BACK,["wick","priest","shard","heart","corona"][i],1)
		Pulse.projectile(g.arena,p-Vector3.UP*0.8,[[],["Ricochet"],["Clot"],["Frost"],["Thorn"]][i])
	assert(Pulse.cache.size()==10 and g.shots.size()==5)
	await shot("pulses")
	for id in 7:
		for shape in [Vector3(2,1,2),Vector3(2.4,1,0.92),Vector3(1.2,1,2.5),Vector3(1.65,1,2.75)]:
			for variant in 4:
				var pieces = Trials.layout(id,shape,[],variant)
				for obj in pieces:
					assert(absf(obj.pos.x)>2.3 and absf(obj.pos.z)>2.3)
				if shape==Vector3(2,1,2) and id==1:
					assert(pieces.filter(func(o):return o.kind=="pit").size()==8)
	g.here = g.dungeon.keys().filter(func(p):return g.dungeon[p].get("trial",-1)==1)[0]
	var cell = g.dungeon[g.here]
	cell.done = true
	cell.shape = Vector3(2,1,2)
	g.room = cell.type
	g.chamber()
	var pit = g.features.hazards[0].pos
	g.cam.position = Vector3(pit.x,4.0,0)
	g.cam.look_at(pit)
	await shot("corners")
	print("PASS: attacks, ten projectile designs, room lanes and volley damage")
	quit()
