extends SceneTree
var g

func _initialize():
	run.call_deferred()

func run():
	change_scene_to_file("res://fps.tscn")
	await scene_changed
	g = current_scene
	g.testing = true
	g.set_physics_process(false)
	seed(162)
	# Exercise every shrine reward with its real model, pickup and effect.
	for j in g.Plan.ANGELS.size():
		g.start_lab(0,1,"",[])
		var boss = g.dungeon.keys().filter(func(p):return g.dungeon[p].type==6)[0]
		assert(g.Plan.reveal_shrine(g.dungeon,boss,(j+0.5)/g.Plan.ANGELS.size(),Vector2(1,0))=="angel")
		g.here = g.dungeon.keys().filter(func(p):return g.dungeon[p].mode=="Angel Room")[0]
		g.room = 1
		g.chamber()
		assert(g.dungeon[g.here].gift==g.Plan.ANGELS[j])
		g.requested = true
		g.interact(Vector3.ZERO)
		assert(g.Plan.ANGELS[j] in g.items and not g.relic)
		match j:
			0: assert(g.shield)
			1:
				g.volleys = 3
				g.blast()
				assert(g.bolts.size()==3)
			2:
				g.fire_hostile(g.cam.position+Vector3.RIGHT*2,g.cam.position,"wick",1)
				g.lift = -6
				g.altitude = 0.01
				g._physics_process(1.0/60)
				assert(g.shots.is_empty())
			3:
				g.here = boss
				g.room = 6
				g.chamber()
				g.foes[1].hp = 0
				g.advance_bolts(1.0/60)
				assert(g.still==1.0)
			4:
				g.volleys = 2
				g.blast()
				assert(g.bolts.any(func(b):return b.get("lance",false)))
			5:
				g.here = boss
				g.room = 6
				g.chamber()
				g.skill_left = 4
				g.foes[1].hp = 0
				g.advance_bolts(1.0/60)
				assert(g.skill_left==3)
			6:
				g.V.activate(g)
				assert(g.reflect>=1)
	g.start_lab(0,1,"puppet",["Black Crown","Hellmouth","Debt Chain"])
	g.guard = 0
	g.hit(1)
	assert(g.bolts.size()==12)
	var before = g.power()
	g.coins += 15
	assert(g.power()>before)
	g.volleys = 3
	g.blast()
	assert(g.bolts.size()==18)
	g.start_lab(0,1,"puppet",["Forked Tongue","Chain"])
	var e = g.foes[0]
	var center = e.node.position+Vector3.UP*e.r
	g.launch(center+Vector3.BACK*0.35,Vector3.FORWARD*26,1,{})
	g.advance_bolts(1.0/60)
	var darts = g.bolts.filter(func(b):return b.get("child",false))
	assert(darts.size()==2 and darts[0].v.x*darts[1].v.x<0)
	assert(g.dealt>0 and g.dealt<=g.power()+0.01)
	g.start_lab(4,1,"puppet",["Grave Compass","Mirror Seed"])
	var p = Vector3(0,1,g.bounds.z-0.18)
	var shot = g.launch(p,Vector3.BACK*26,1,{})
	g.advance_bolts(1.0/60)
	assert(not shot.bounce and shot.v.z<0)
	shot.node.position = Vector3(0,1,-g.bounds.z+0.12)
	g.advance_bolts(1.0/60)
	assert(shot.returned and shot.mult==0.55 and shot.v.z>0)
	g.start_lab(2,1,"puppet",["Fossil Moon","Split"])
	g.volleys = 4
	g.blast()
	assert(g.bolts.size()==2 and g.bolts[0].orbit>0)
	for frame in 30:
		g.advance_bolts(1.0/60)
	assert(g.bolts[0].orbit<=0)
	g.V.activate(g)
	g.guard = 0
	g.fire_hostile(g.cam.position-Vector3.UP*0.42,g.cam.position+Vector3.FORWARD,"wick",1)
	g._physics_process(1.0/60)
	assert(g.taken==0 and g.shots.is_empty() and g.bolts.any(func(b):return b.get("seek",false)))
	print("PASS: seven angel rewards, new devil deals, returning and forking shots, homing ricochets, orbit and reflection")
	quit()
