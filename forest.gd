extends Node3D

const Models = preload("models.gd")
const Arena = preload("arena.gd")
const HUD = preload("hud.gd")
const GIFTS = {
	"Prisma":"Dva boční paprsky navíc. Síla každého klesne o 35 %.",
	"Sliz":"Zásahy zpomalí nepřátele na polovinu.",
	"Mráz":"Zpomaleným cílům působíš dvojnásobnou škodu. Každý zásah mírně zpomalí.",
	"Žluč":"Zásah vybuchne a zraní okolní cíle za 60 % síly.",
	"Trn":"Střela proletí dvěma dalšími cíli.",
	"Upír":"Po každém boji obnovíš další dva životy.",
	"Srdce":"Získáš tři životy i tři místa navíc.",
	"Jiskra":"Síla střel vzroste o 55 %.",
	"Ostruhy":"Pohyb o 25 % rychlejší, úskok dvakrát častěji.",
	"Ozvěna":"Úskok vystřelí 12 střel se všemi efekty.",
	"Kometa":"Střely zatáčejí k nejbližšímu cíli.",
	"Zvon":"Střílíš o 60 % rychleji.",
	"Zrcadlo":"Střely se dvakrát odrazí od stěn.",
	"Pyl":"Střely mají dvojnásobný poloměr a o 25 % větší sílu.",
	"Vichr":"Střely létají rychleji a odstrkují menší cíle."
}
var hud = HUD.new()
var cam := Camera3D.new()
var hero: Node3D
var arena
var obstacles := []
var foes := []
var shots := []
var items := []
const DIRS = [Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]
const ARMS = ["Kuše","Trombon","Sekáč"]
var cells := {}
var here := Vector2i.ZERO
var exits := []
var weapon := 0
var held:Node3D
var relic:Node3D
var hint := "WASD pohyb   •   Myš + LMB palba   •   1–3 zbraně   •   Mezerník úskok"
var hint_time := 7.0
var seals := 0
var unlocked := false
var cleared := 0
var room := 1
var hp := 8
var cap := 8
var state := "ready"
var cooldown := 0.0
var dash := 0.0
var guard := 0.0
var rush := Vector3.ZERO
var elapsed := 0.0
var boss := ""
var boss_hp := 0.0
var sounds := {}

func _ready():
	add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 14.0625
	cam.position = Vector3(0, 24, 16.8)
	cam.look_at(Vector3.ZERO)
	add_child(hud)
	hero = Models.build("hero")
	add_child(hero)
	if "--photo" in OS.get_cmdline_user_args():
		seed(4242)
	generate()
	equip(0)
	enter()
	if "--photo" in OS.get_cmdline_user_args():
		state = "play"
		for i in 87:
			step(1.0/60, Vector3.ZERO, hero.position.direction_to(foes[0].node.position))
		hero.visible = true
		state = "ready"
		await get_tree().create_timer(0.65).timeout
		await RenderingServer.frame_post_draw
		print(get_viewport().get_texture().get_image().save_png("res://preview.png"))
		get_tree().quit()

func generate():
	var pool = GIFTS.keys()
	pool.shuffle()
	var queue = [Vector2i.ZERO]
	var depth = {Vector2i.ZERO:0}
	while queue.size()<19:
		var base = queue.pick_random()
		var p = base+DIRS.pick_random()
		if p in queue or abs(p.x)>4 or abs(p.y)>4:
			continue
		queue.append(p)
	# Breadth-first distances include shortcuts between adjacent chambers.
	var order = [Vector2i.ZERO]
	var cursor := 0
	while cursor<order.size():
		var p = order[cursor]
		cursor += 1
		for d in DIRS:
			if p+d in queue and not depth.has(p+d):
				depth[p+d] = depth[p]+1
				order.append(p+d)
	for i in order.size():
		var p = order[i]
		var kind = "queen" if i==18 else ("warden" if i==15 else ("loot" if i in [3,8,13] else "fight"))
		var rocks = []
		var spots = []
		for x in [-6,-3,3,6]:
			for z in [-3.4,0,3.4]:
				if z!=0 or abs(x)<5:
					spots.append(Vector3(x,0,z))
		spots.shuffle()
		if kind=="fight":
			for j in randi_range(2,4):
				rocks.append(spots.pop_back())
		cells[p] = {kind=kind,done=kind=="loot",seen=false,rocks=rocks,blood=[],
			gift=pool.pop_back() if i%5!=4 and i!=18 else "Krev",level=mini(7,depth[p]+1),index=i}

func equip(i):
	if held:
		held.free()
	weapon = i
	held = Models.weapon(i)
	hero.add_child(held)
	stats()

func world(d):
	return Vector3(d.x,0,d.y)

func enter(from_dir=Vector2i.ZERO):
	if arena:
		arena.free()
	relic = null
	shots.clear()
	foes.clear()
	var cell = cells[here]
	cell.seen = true
	room = cell.level
	obstacles = cell.rocks
	hero.position = Vector3(0,0,2) if not from_dir else -world(from_dir)*Vector3(8.35,0,4.35)
	hero.rotation.y = 0
	hero.visible = true
	guard = 1
	dash = 0
	cooldown = 0
	boss = ""
	state = "ready"
	arena = Arena.new()
	add_child(arena)
	arena.setup(cell.index,obstacles)
	exits.clear()
	for d in DIRS:
		if cells.has(here+d):
			exits.append(world(d))
	unlocked = cell.done
	arena.doors(exits,unlocked)
	for stain in cell.blood:
		stamp(stain)
	if cell.done:
		drop()
	elif cell.kind in ["queen","warden"]:
		boss = "Řezník z hlubin" if cell.kind=="warden" else "Matka moru"
		boss_hp = 82 if cell.kind=="warden" else 155
		spawn(cell.kind,Vector3(0,0,-3 if hero.position.z>=0 else 3),boss_hp)
		if cell.kind=="queen":
			for side in [-1,1]:
				spawn("wasp",Vector3(side*5,0,0),6)
	else:
		var spots = []
		for x in [-7,-3.5,0,3.5,7]:
			for z in [-3.6,0,3.6]:
				var p = Vector3(x,0,z)
				if p.distance_to(hero.position)>3.2 and obstacles.all(func(o): return p.distance_to(o)>1.45):
					spots.append(p)
		spots.shuffle()
		for i in mini(spots.size(),4+int(room/2.0)):
			var k = ["beetle","moth","slug","wasp"][i%4]
			spawn(k,spots.pop_back(),{"slug":6,"beetle":4,"wasp":2,"moth":3}[k]+room-1)
	hud.clear_overlay()
	stats()

func stamp(data):
	var n := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.height = 0.008
	disc.radial_segments = 9
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("840414")
	mat.roughness = 0.22
	disc.material = mat
	n.mesh = disc
	arena.add_child(n)
	n.position = data[0]+Vector3.UP*0.055
	n.scale = Vector3(data[1],1,data[2])

func bleed(p,heavy=false):
	for i in (14 if heavy else 5):
		var dir = Vector3.RIGHT.rotated(Vector3.UP,randf()*TAU)
		var dest = p+dir*randf_range(0.1,1.35 if heavy else 0.72)
		var r = randf_range(0.07,0.36)
		var stain = [dest,r,r*randf_range(0.55,1.5)]
		if i==0 and heavy:
			stain = [p,1.5,1.15]
		if cells[here].blood.size()<350:
			cells[here].blood.append(stain)
			stamp(stain)
		var chunk = orb(p,Color("be071b"),r*0.36)
		var t = chunk.create_tween()
		t.tween_property(chunk,"position",dest+Vector3.UP*randf_range(0.8,1.6),0.11)
		t.tween_property(chunk,"position",dest,0.19).set_trans(Tween.TRANS_QUAD)
		t.tween_callback(chunk.queue_free)

func drop():
	var gift = cells[here].gift
	if gift=="":
		return
	var c = Color("ff1738") if gift=="Krev" else Color("ffcb58")
	relic = orb(Vector3.ZERO,c,0.33)
	var jewel := PrismMesh.new()
	jewel.size = Vector3(0.65,0.86,0.55)
	jewel.material = relic.mesh.material
	relic.mesh = jewel
	var text := Label3D.new()
	text.text = gift
	text.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	text.pixel_size = 0.012
	text.position.y = 0.86
	relic.add_child(text)
	var light = OmniLight3D.new()
	light.light_color = c
	light.light_energy = 3
	relic.add_child(light)

func travel():
	if relic:
		relic.rotation.y = elapsed*2
		relic.position.y = 0.85+sin(elapsed*3)*0.14
		if hero.position.length()<0.94:
			var gift = cells[here].gift
			cells[here].gift = ""
			relic.queue_free()
			relic = null
			if gift=="Krev":
				hp = mini(cap,hp+3)
				hint = "Krev   •   Obnoví až 3 životy"
			else:
				items.append(gift)
				if gift=="Srdce":
					cap += 3
					hp += 3
				hint = gift+"   •   "+GIFTS[gift]
			hint_time = 4
			tone(880)
	for d in DIRS:
		if world(d) in exits and hero.position.distance_to(world(d)*Vector3(10,0,6))<1.17:
			here += d
			enter(d)
			return

func spawn(kind,p,health):
	var model = Models.build(kind)
	add_child(model)
	model.position = p
	var dir = p.direction_to(hero.position)
	model.rotation.y = atan2(dir.x,dir.z)
	foes.append({node=model,k=kind,hp=health,r=1.15 if kind in ["queen","warden"] else 0.51,
		timer=randf_range(1,2),slow=0.0,charge=Vector3.ZERO})

func stats():
	var fraction := 0.0
	for e in foes:
		if e.r>1:
			fraction = e.hp/boss_hp
	var chart = {}
	for p in cells:
		var cell = cells[p]
		if cell.seen or DIRS.any(func(d): return cells.has(p+d) and cells[p+d].seen) or cell.kind in ["warden","queen"]:
			chart[p] = ("loot" if cell.gift!="" else "clear") if cell.done and cell.seen else ("boss" if cell.kind in ["warden","queen"] else ("fight" if cell.seen else "unknown"))
	hud.map_info(chart,here,ARMS[weapon],hint if hint_time>0 else ("Dveře otevřené   •   Pečeti %d/2" % seals if unlocked else ""))
	hud.update_stats(hp,cap,cleared,19,1-maxf(dash,0)/dash_time(),boss if fraction>0 else "",fraction,items)

func dash_time():
	return 0.75 if "Ostruhy" in items else 1.5

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_R:
			get_tree().reload_current_scene()
		elif event.keycode == KEY_ESCAPE:
			if state == "pause":
				hud.clear_overlay()
				state = "ready"
			elif state in ["ready","play"]:
				state = "pause"
				hud.banner("Krvavá krypta","WASD   Pohyb      •      Myš + LMB / šipky   Palba      •      Mezerník   Úskok\nEsc   Pokračovat      •      R   Nový běh")
		elif state in ["ready","play"] and event.physical_keycode in [KEY_1,KEY_2,KEY_3]:
			equip(event.physical_keycode-KEY_1)

func axis(a,b):
	return int(Input.is_physical_key_pressed(a))-int(Input.is_physical_key_pressed(b))

func _physics_process(dt):
	if state not in ["ready","play"]:
		return
	var move := Vector3(axis(KEY_D,KEY_A),0,axis(KEY_S,KEY_W)).normalized()
	var aim := Vector3(axis(KEY_RIGHT,KEY_LEFT),0,axis(KEY_DOWN,KEY_UP)).normalized()
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		var mouse := get_viewport().get_mouse_position()
		var target = Plane(Vector3.UP,0.8).intersects_ray(cam.project_ray_origin(mouse),cam.project_ray_normal(mouse))
		if target != null:
			aim = (hero.position+Vector3.UP*0.8).direction_to(target)
	if move or aim:
		state = "play"
	if state == "play":
		step(dt,move,aim)

func bound(p:Vector3,r:float):
	for o in obstacles:
		if p.distance_to(o)<r+0.85:
			p = o+o.direction_to(p)*(r+0.85)
	return p.clamp(Vector3(-10+r,0,-6+r),Vector3(10-r,0,6-r))

func step(dt,move,aim):
	elapsed += dt
	hint_time -= dt
	dash -= dt
	guard -= dt
	cooldown -= dt
	if Input.is_key_pressed(KEY_SPACE) and dash<=0 and move:
		rush = move
		dash = dash_time()
		guard = maxf(guard,0.28)
		tone(320)
		if "Ozvěna" in items:
			ring(hero.position,12,16,true)
	if dash>dash_time()-0.15:
		move = rush*3.4
		spark(hero.position,Color.AQUAMARINE,0.28)
	hero.position = bound(hero.position+move*dt*(8 if "Ostruhy" in items else 6.4),0.45)
	hero.visible = guard<=0.15 or guard>0.75 or int(elapsed*16)%3!=0
	var face = aim if aim else move
	if face:
		hero.rotation.y = atan2(face.x,face.z)
	if aim and cooldown<=0:
		cooldown = [0.19,0.64,0.42][weapon]*(0.625 if "Zvon" in items else 1.0)
		tone([520,105,155][weapon])
		var count = [1,7,9][weapon]+(2 if "Prisma" in items else 0)
		var arc = [0.36,0.88,2.5][weapon]
		for i in count:
			var a = 0 if count==1 else arc*(float(i)/(count-1)-0.5)
			fire(hero.position,aim.rotated(Vector3.UP,a),[18,14,19][weapon],true)
		if weapon==2:
			guard = maxf(guard,0.14)
			held.rotation.y = -1.3
			var swing = held.create_tween()
			swing.tween_property(held,"rotation:y",1.3,0.14)
			swing.tween_property(held,"rotation:y",0,0.12)
	for e in foes:
		enemy(e,dt)
	for s in shots.duplicate():
		projectile(s,dt)
	for e in foes.duplicate():
		if e.hp<=0:
			bleed(e.node.position,true)
			e.node.queue_free()
			foes.erase(e)
			tone(490)
	stats()
	if hp<=0:
		state = "end"
		hero.visible = true
		hud.banner("Vykrvácel jsi","Pečeti %d / 2     •     R   Nový běh" % seals)
	elif foes.is_empty():
		hero.visible = true
		if not unlocked:
			unlocked = true
			cells[here].done = true
			cleared += 1
			if boss!="":
				seals += 1
			for s in shots:
				s.node.queue_free()
			shots.clear()
			arena.doors(exits,true)
			hp = mini(cap,hp+(3 if "Upír" in items else 1))
			drop()
			if seals==2:
				state = "end"
				hud.banner("Krypta padla","Obě pečeti zlomeny     •     R   Nový běh")
				return
		travel()

func enemy(e,dt):
	var p:Vector3 = e.node.position
	var dir := p.direction_to(hero.position)
	var dist := p.distance_to(hero.position)
	e.timer -= dt
	e.slow -= dt
	var v := dir*2.15
	match e.k:
		"wasp":
			v = dir.rotated(Vector3.UP,0.65*sin(elapsed*5))*3.6
		"moth":
			v = dir*clampf(dist-5,-2,2)+dir.cross(Vector3.UP)*1.3
			if e.timer<=0:
				fire(p,dir,5)
				e.timer = 2.2
		"slug":
			v = dir*1.1
			if e.timer<=0:
				ring(p,6,3)
				e.timer = 3.5
		"warden","beetle":
			if e.timer<=0:
				e.charge = dir
				e.timer = 3.1
				if e.k=="warden":
					ring(p,14,4.2)
			if e.timer>2.65:
				v = e.charge*10
			elif e.timer<0.45:
				v = Vector3.ZERO
		"queen":
			v = dir.rotated(Vector3.UP,0.8)*2.1
			if e.timer<=0:
				ring(p,14,3.8)
				for i in [-0.24,0,0.24]:
					fire(p,dir.rotated(Vector3.UP,i),6)
				e.timer = 1.25 if e.hp<60 else 1.9
	for other in foes:
		if other!=e and p.distance_to(other.node.position)<e.r+other.r:
			v += other.node.position.direction_to(p)*3
	var next = bound(p+v*dt*(0.5 if e.slow>0 else 1.0),e.r)
	if next.distance_to(p)<v.length()*dt*0.25 and e.r<1:
		next = bound(p+dir.cross(Vector3.UP)*dt*2.5,e.r)
	e.node.position = next
	e.node.rotation.y = atan2(dir.x,dir.z)
	if dist<e.r+0.38:
		hurt()

func hurt():
	if guard<=0:
		guard = 1.1
		hp -= 1
		tone(95)
		bleed(hero.position,true)

func ring(p,count,speed,mine=false):
	for i in count:
		fire(p,Vector3.RIGHT.rotated(Vector3.UP,elapsed+i*TAU/count),speed,mine)

func orb(p,color,r):
	var n := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = r
	mesh.height = 2*r
	mesh.radial_segments = 10
	mesh.rings = 5
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	mesh.material = mat
	n.mesh = mesh
	arena.add_child(n)
	n.position = p+Vector3.UP*0.8
	return n

func spark(p,color,r):
	var n = orb(p,color,r*0.52)
	var t = n.create_tween()
	t.tween_property(n,"scale",Vector3.ZERO,0.19)
	t.tween_callback(n.queue_free)

func fire(p,dir,speed,mine=false):
	var radius = (0.32 if "Pyl" in items else 0.16) if mine else 0.21
	var n = orb(p,(Color("77dcff") if "Mráz" in items else (Color("9eff56") if "Sliz" in items else Color("ffda85"))) if mine else Color("ff383e"),radius)
	var core = orb(p,Color.WHITE if mine else Color("ffe793"),radius*0.65)
	core.reparent(n)
	core.position = Vector3(0,0.62,0.43)*radius
	if mine and "Vichr" in items:
		speed *= 1.4
	shots.append({node=n,p=p,v=dir*speed,mine=mine,r=radius,hit=[],power=[1.35,0.82,1.65][weapon] if mine else 1.0,life=[3.0,0.55,0.135][weapon] if mine else 4.0,
		bounces=2 if mine and "Zrcadlo" in items else 0})

func projectile(s,dt):
	s.life -= dt
	if s.mine and "Kometa" in items:
		var nearest := 7.0
		var goal = null
		for e in foes:
			var d = s.p.distance_to(e.node.position)
			if d<nearest and e.node not in s.hit:
				nearest = d
				goal = e.node
		if goal:
			s.v = s.v.lerp(s.p.direction_to(goal.position)*s.v.length(),dt*9).normalized()*s.v.length()
	s.p += s.v*dt
	if abs(s.p.x)>10 or abs(s.p.z)>6:
		if s.bounces>0:
			s.bounces -= 1
			if abs(s.p.x)>10:
				s.v.x *= -1
			if abs(s.p.z)>6:
				s.v.z *= -1
			s.p = bound(s.p,0.01)
		else:
			s.life = 0
	s.node.position = s.p+Vector3.UP*0.8
	for o in obstacles:
		if s.p.distance_to(o)<0.85:
			s.life = 0
	if not s.mine and hero.position.distance_to(s.p)<0.57:
		hurt()
		s.life = 0
	if s.mine and s.life>0:
		for e in foes:
			if e.node in s.hit or s.p.distance_to(e.node.position)>e.r+s.r:
				continue
			s.hit.append(e.node)
			var power := 1.55 if "Jiskra" in items else 1.0
			if "Prisma" in items:
				power *= 0.65
			if "Pyl" in items:
				power *= 1.25
			if "Mráz" in items:
				if e.slow>0:
					power *= 2
				e.slow = 0.32
			if "Sliz" in items:
				e.slow = 2
			if "Vichr" in items and e.r<1:
				e.node.position = bound(e.node.position+s.v.normalized()*0.32,e.r)
			power *= s.power
			e.hp -= power
			bleed(e.node.position)
			spark(s.p,Color.WHITE,0.62)
			if "Žluč" in items:
				for f in foes:
					if f!=e and f.node.position.distance_to(e.node.position)<2.8:
						f.hp -= power*0.6
						spark(f.node.position,Color.ORANGE,0.7)
			if "Trn" not in items or s.hit.size()>=3:
				s.life = 0
				break
	if s.life<=0:
		s.node.queue_free()
		shots.erase(s)

func tone(freq):
	if not sounds.has(freq):
		var wav := AudioStreamWAV.new()
		wav.format = AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate = 22050
		var bytes := PackedByteArray()
		bytes.resize(6000)
		for i in 3000:
			var x := i/3000.0
			bytes.encode_s16(i*2,int(3900*sin(TAU*freq*i/22050.0*(1-0.18*x))*pow(1-x,3)))
		wav.data = bytes
		sounds[freq] = wav
	var player := AudioStreamPlayer.new()
	player.stream = sounds[freq]
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()
