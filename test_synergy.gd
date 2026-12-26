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
	seed(786)
	assert(g.GIFTS_FPS.size()>=102)
	for title in g.GIFTS_FPS:
		assert(g.Relics.HUES.has(title),title)
		var art = Node3D.new()
		if title!="Seraph Feather":
			g.Relics._sculpt(art,title,g.Relics.HUES[title])
			assert(art.get_child_count()>0,title)
		art.free()

	for title in ["Book of Cinders","Tide Codex","Mercy Psalm","Hunter Folio"]:
		g.start_lab(0,1,"puppet",[title,"Counterseal"])
		g.guard = 0.0
		if title=="Tide Codex":
			g.fire_hostile(Vector3.UP,g.cam.position,"moth",10)
		g.use_active()
		assert(g.recharge==g.Plan.ACTIVE[title] and g.reflect>=2)
		match title:
			"Book of Cinders": assert(g.bolts.size()==9 and g.bolts[0].lance)
			"Tide Codex": assert(g.shots.size()==2 and g.bolts.size()==8 and g.reflect>=3)
			"Mercy Psalm":
				g.hit(1)
				assert(g.guard>=3.5 and g.taken==0)
			"Hunter Folio": assert(g.foes[0].slow>=3.2 and g.bolts[0].seek)

	g.start_lab(0,1,"puppet",["Spring Nail","Prism Shell","Briar Hook","Bell Glass","Kiln Brick","Forked Tongue","Siege Core","Pulse Pearl"])
	var p = Vector3(0,1,g.bounds.z-0.42)
	var shot = g.launch(p,Vector3.BACK*26,1,{"seek":true,"chill":true})
	var v = shot.v.length()
	var hit = {kind="wall",point=p,normal=Vector3.FORWARD}
	assert(not g.Impact.resolve(g,shot,hit))
	assert(shot.v.z<0 and shot.bounce and shot.lance and shot.mult==1.25)
	assert(g.bolts.size()==3 and shot.v.length()>v)
	for dart in g.bolts.slice(1):
		assert(dart.child and dart.cannon and dart.lance and dart.seek and dart.chill)
		assert(dart.mult==0.5 and is_equal_approx(dart.v.length(),shot.v.length()))
		assert(not g.Impact.resolve(g,dart,hit))
	assert(not g.Impact.resolve(g,shot,hit) and not shot.bounce)
	assert(g.Impact.resolve(g,shot,hit) and g.bolts.size()==3)

	g.start_lab(0,1,"puppet",["Powder Keg","Quiet Fuse","Spore Charge","Ice Mine","Iron Rain"])
	var e = g.foes[0]
	e.hp = 80
	e.node.position = Vector3(4,0,0)
	g.cam.position = Vector3.UP
	g.fire_hostile(Vector3.UP,Vector3.BACK,"moth",4)
	g.spoils.plant(g)
	g.spoils.tick(g,Vector3.LEFT*6,2)
	assert(e.hp==40 and e.poison==6 and e.slow==3)
	assert(g.bolts.size()==12 and g.shots.is_empty())

	g.start_lab(1,1,"puppet",["Backbite","Hollow Reed","Coil Clock","Spindle","Snare Pin","Rime Bell","Ruby Wake","Panic Veil"])
	g.volleys = 59
	g.skill_left = 3.0
	g.blast()
	assert(g.bolts.size()==6 and g.bolts.back().seek and g.bolts.back().chill)
	assert(g.skill_left<3 and g.bolts.filter(func(b):return b.has("orbit")).size()==2)
	g.guard = 0
	g.hit(1)
	assert(g.foes[0].slow==2 and g.reflect>=1.5)

	g.start_lab(1,1,"puppet",["Wax Spine","Moth Wing","Chill Wire","Viper Egg","Salt Scab","Last Word","Ash Tail","Rime Bell"])
	g.spawn_wave(["puppet"])
	e = g.foes[0]
	e.hp = 30
	e.max_hp = 80
	e.node.position = Vector3.ZERO
	var other = g.foes[1]
	other.node.position = Vector3.RIGHT*2
	g.hp = 2
	var aim = Vector3.UP*e.r
	shot = g.launch(aim,Vector3.BACK*24,1,{})
	g.advance_bolts(1.0/60)
	assert(shot.seek and shot in g.bolts and e.slow>0 and other.slow>0 and e.poison>=4.0)
	g.launch(aim,Vector3.BACK*24,1,{})
	g.advance_bolts(1.0/60)
	assert(other.hp<other.max_hp)
	var hp = other.hp
	e.hp = 0
	g.advance_bolts(1.0/60)
	assert(other.hp<hp and g.bolts.back().child and g.bolts.back().seek)
	print("PASS: thirty relics, four books, chained bomb payloads, bounded ricochets and inherited status effects")
	quit()
