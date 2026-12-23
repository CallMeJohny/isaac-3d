extends SceneTree

var g
const H = preload("hazards.gd")
const Board = preload("switchboard.gd")

func _initialize():
	run.call_deferred()

func photo(title):
	if "--capture" in OS.get_cmdline_user_args():
		g.refresh()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/qa-"+title+".png")

func run():
	change_scene_to_file("res://fps.tscn")
	await scene_changed
	g = current_scene
	g.set_physics_process(false)
	g.testing = true
	seed(129)
	g.start_lab(0,1,"Locked Vault",["Second Heart","Leadheart","Wind Spur","Siege Core","Halo Shard","Mouse Tail"])
	assert(g.hp==15 and g.body_scale<1 and g.rate()<1.0 and g.move_speed()>7)
	assert(g.keys>=1 and g.dungeon[g.here].mode=="Locked Vault")
	assert(g.relic.position==Vector3.ZERO and g.cam.position.y<1.3)
	g.cam.look_at(Vector3.UP*1.6)
	await photo("purple")
	assert(g.Plan.chances(g.items).is_equal_approx(Vector2(0.60,0.35)))
	assert(g.Plan.chances(["Black Seal"]).is_equal_approx(Vector2(0.35,0.60)))
	assert(g.Plan.chances(["Black Seal","Halo Shard"]).is_equal_approx(Vector2(0.35,0.35)))
	var old = g.dungeon.duplicate(true)
	var rooms = old.values().filter(func(c):return c.has("pattern"))
	for cell in rooms:
		cell.erase("pattern")
	rooms[1].progress = {Vector3.ONE:1}
	g.Plan.upgrade(old,g.arsenal,g.items)
	assert(rooms[0].has("pattern") and not rooms[1].has("pattern"))
	g.receive("Titan Root")
	assert(is_equal_approx(g.body_scale,1))
	g.start_lab(1,2,"wick",["Ratchet","Ember Veil","Titan Root","Pulse Pearl","Vital Sight"])
	assert(g.body_scale>1 and g.rate()>7.9 and g.aura)
	var e = g.foes[0]
	e.node.position = Vector3.ZERO
	g.cam.position = Vector3(0,g.eye_height(),6)
	g.cam.look_at(Vector3.UP)
	g.blast()
	g.advance_bolts(0.02)
	assert(g.bolts[0].radius>0.12)
	await photo("vitals")
	# A fast attack and an enemy projectile must both stop at the column.
	g.start_lab(0,1,"puppet",[])
	var boss = g.foes[0]
	boss.node.position = Vector3.ZERO
	g.obstacles = [Vector3(0,2,2)]
	g.launch(Vector3(0,1,4),Vector3.FORWARD*100,1,{})
	g.advance_bolts(0.06)
	assert(g.bolts.is_empty() and boss.hp==boss.max_hp)
	var arc = g.Impact.trace(g,Vector3(0,3,4),Vector3.FORWARD*6,0.12,true)
	assert(arc.kind=="")
	g.cam.position = Vector3(0,1.52,4)
	g.fire_hostile(Vector3(0,1,0),g.cam.position,"wick",1)
	g.shots[0].v = Vector3.BACK*275
	g.guard = 0
	g._physics_process(1.0/60)
	assert(g.shots.is_empty() and g.taken==0)
	g.receive("Ricochet")
	var bounced = g.launch(Vector3(0,1,4),Vector3.FORWARD*100,1,{})
	g.advance_bolts(0.04)
	assert(bounced.v.z>0 and not bounced.bounce)
	print("PASS: vault, health, scale, fire, favour, aura, swept cover on both sides, ricochet")
	var tiles = []
	for x in 2:
		for z in 2:
			tiles.append({pos=Vector3(x,0,z)*H.TILE,kind="pit"})
	var areas = H.merge(tiles)
	assert(areas.size()==1 and areas[0].half.is_equal_approx(Vector2(2,2)))
	assert(H.contains(areas[0],Vector3(1.06,0,1.06)) and not H.contains(areas[0],Vector3(3.07,0,1.06)))
	for kind in Board.TITLES.size():
		g.start_lab(0,3,Board.TITLES[kind],[])
		var f = g.features
		var b = f.board
		assert(b.kind==kind and not g.unlocked)
		g.cam.position = Vector3(0,5.25,7)
		g.cam.look_at(Vector3.ZERO)
		f.tick(g,Vector3.ZERO)
		await photo("switch"+str(kind))
		g.cam.position = f.spawn
		if kind==0:
			b.press(g,0)
			b.press(g,3)
			assert(b.order.size()==4)
		elif kind==1:
			b.press(g,0)
			b.tick(g,Vector3.ZERO,10)
			assert(b.order.size()==4 and b.remaining==0)
		elif kind>=4:
			assert(b.nodes.size()==35 and not f.barriers.is_empty())
			for start in [Vector2i(-3,0),Vector2i(3,0),Vector2i(0,2),Vector2i(0,-2)]:
				for i in b.pads.size():
					assert(b.path(start,b.SITES[i]).size()>1)
			var box = f.barriers.front()
			var across = Vector3.RIGHT if box.size.x<1 else Vector3.BACK
			var from = box.get_center()-across
			assert(g.Impact.trace(g,from,across*2,0.12,true).kind=="partition")
			assert(g.wall_limit(from+across*0.68,0.45,2.4).distance_to(from)<0.51)
			if kind==5:
				b.press(g,0)
				b.press(g,2)
				assert(b.pending<0 and b.order.size()==6)
		else:
			b.tick(g,Vector3(0,0,5),0.01)
			b.shoot(g,0)
			assert(b.order.size()==b.pads.size())
		g.auto_run = true
		for i in 4800:
			g._physics_process(1.0/60)
			if g.unlocked or g.hp<=0:
				break
		g.auto_run = false
		print("Puzzle ",kind," HP ",g.hp," t ",g.elapsed," left ",b.order," position ",g.cam.position)
		assert(g.unlocked and b.complete and f.plates.is_empty())
		assert(f.barriers.is_empty() and f.targets.is_empty() and not f.hazards.any(func(h):return h.kind=="pit"))
		for area in f.hazards:
			g.guard = 0
			var before = g.hp
			f.tick(g,area.pos)
			assert(g.hp==before)
	print("PASS: joined pits, resets, timers and six solved circuits with normal damage")
	quit()
