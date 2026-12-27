extends SceneTree

const F = preload("formations.gd")
const Plan = preload("layout.gd")
const Nav = preload("pursuit.gd")
const Hazards = preload("hazards.gd")

func _initialize():
	run.call_deferred()

func run():
	change_scene_to_file("res://fps.tscn")
	await scene_changed
	var g = current_scene
	g.set_physics_process(false)
	g.testing = true
	seed(7942)
	assert(F.TITLES.size()==F.DESIGNS.size() and F.TITLES.size()==F.SCALES.size())
	for i in 200:
		var plan = Plan.generate(g.GIFTS_FPS.keys(),1+i%9)
		var unique := {}
		var leaves := 0
		for p in plan:
			var c = plan[p]
			if c.mode!="" or c.type==6:
				assert(Plan.dead_end(plan.keys(),p))
				leaves += 1
			if c.has("formation"):
				assert(not c.has("pattern") and not unique.has(c.formation))
				unique[c.formation] = true
		assert(unique.size()==6 and leaves>=5)
	var count := 0
	var problems := 0
	var walls := 0
	for id in F.TITLES.size():
		g.start_lab(0,9,F.TITLES[id],[])
		var cell = g.dungeon[g.here]
		assert(cell.formation==id)
		for d in 4:
			# Test all four entrances, both orientations and the largest wave.
			cell.variant = d+(4 if d%2==0 else 0)
			F.assign(cell,id)
			g.entry = Plan.DIRS[d]
			g.depth = 9 if d<2 else 1+(id+d)%7
			g.chamber()
			assert(not g.foes.is_empty() and not g.unlocked)
			var pos = g.cam.position*Vector3(1,0,1)
			assert(pos.is_equal_approx(g.wall_limit(pos,0.65)))
			assert(g.spoils.reward_point(g,Vector3.ZERO)==Vector3.ZERO)
			var nav = Nav.new(g)
			for side in g.DIRS:
				var spawn = g.world(side)*(g.bounds-Vector3(1.7,0,1.7))
				if nav.grid.get_id_path(nav._cell(spawn),Vector2i.ZERO).is_empty():
					print("NO PATH ",F.TITLES[id]," ",side," ",g.depth," ",cell.variant)
					problems += 1
			for h in g.features.hazards:
				assert(not Hazards.contains(h,pos,0.62))
			for enemy in g.foes:
				var p = enemy.node.position
				assert(p.distance_to(pos)>=5.0+enemy.r)
				assert(p.is_equal_approx(g.wall_limit(p,enemy.r)))
				for h in g.features.hazards:
					assert(not Hazards.contains(h,p,0.3))
			for b in g.features.barriers:
				var eye = b.get_center()
				assert(g.is_blocked(eye))
				assert(g.Impact.trace(g,Vector3.UP*2,eye-Vector3.UP*2,0.05,false).kind!="")
				walls += 1
			count += 1
			await process_frame
	assert(walls>0 and problems==0)
	print("PASS: 200 branch maps, ",count," battlefield entrances, ",walls," solid wings")
	quit()
