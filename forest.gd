extends Node3D

const Models = preload("models.gd")
const Arena = preload("arena.gd")
const HUD = preload("hud.gd")
const GIFTS = {
	"Prisma":"Dva boční paprsky navíc. Síla každého klesne o 35 %.",
	"Med":"Zásahy zpomalí nepřátele na polovinu.",
	"Mráz":"Zpomaleným cílům působíš dvojnásobnou škodu. Každý zásah mírně zpomalí.",
	"Žalud":"Zásah vybuchne a zraní okolní cíle za 60 % síly.",
	"Trn":"Střela proletí dvěma dalšími cíli.",
	"Rosa":"Po každém boji obnovíš další dva životy.",
	"Srdce":"Získáš tři životy i tři místa navíc.",
	"Jiskra":"Síla střel vzroste o 55 %.",
	"Křídla":"Pohyb o 25 % rychlejší, úskok dvakrát častěji.",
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
var options := []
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
	enter()
	if "--photo" in OS.get_cmdline_user_args():
		state = "play"
		for i in 55:
			step(1.0/60, Vector3.ZERO, hero.position.direction_to(foes[0].node.position))
		state = "ready"
		await get_tree().create_timer(0.65).timeout
		await RenderingServer.frame_post_draw
		print(get_viewport().get_texture().get_image().save_png("res://preview.png"))
		get_tree().quit()

func enter():
	if arena:
		arena.free()
	shots.clear()
	foes.clear()
	obstacles.clear()
	hero.position = Vector3(0,0,2)
	hero.rotation.y = 0
	hero.visible = true
	guard = 1
	dash = 0
	cooldown = 0
	boss = ""
	var spots := []
	for x in [-7,-3.5,0,3.5,7]:
		for z in [-3.6,0,3.6]:
			var p := Vector3(x,0,z)
			if p.distance_to(hero.position)>3.2:
				spots.append(p)
	spots.shuffle()
	if room % 4 == 0:
		boss = "Strážce kořenů" if room == 4 else "Královna soumraku"
		boss_hp = 48 if room == 4 else 122
		spawn("warden" if room == 4 else "queen",Vector3(0,0,-3.5),boss_hp)
		spots.erase(Vector3(0,0,-3.6))
		if room == 8:
			spawn("wasp",Vector3(7,0,-1),6)
			spawn("wasp",Vector3(-7,0,-1),6)
	else:
		for i in range(randi_range(2,4)):
			obstacles.append(spots.pop_back())
		for i in range(4 + int(room/2.0)):
			var k = ["beetle","moth","slug","wasp"][i] if i<4 else ["beetle","moth","slug","wasp"].pick_random()
			spawn(k,spots.pop_back(),{"slug":6,"beetle":4,"wasp":2,"moth":3}[k]+room-1)
	arena = Arena.new()
	add_child(arena)
	arena.setup(room,obstacles)
	hud.clear_overlay()
	stats()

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
	hud.update_stats(hp,cap,room,8,1-maxf(dash,0)/dash_time(),boss if fraction>0 else "",fraction,items)

func dash_time():
	return 0.75 if "Křídla" in items else 1.5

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
				hud.banner("Světélko","WASD   Pohyb      •      Myš + LMB / šipky   Palba      •      Mezerník   Úskok\nEsc   Pokračovat      •      R   Nový běh")
		elif state == "pick" and event.physical_keycode in [KEY_1,KEY_2,KEY_3]:
			choose(event.physical_keycode-KEY_1)

func choose(i):
	var gift = options[i]
	items.append(gift)
	if gift == "Srdce":
		cap += 3
		hp += 3
	hp = mini(cap,hp+(3 if "Rosa" in items else 1))
	room += 1
	state = "ready"
	tone(880)
	enter()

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
	hero.position = bound(hero.position+move*dt*(8 if "Křídla" in items else 6.4),0.45)
	hero.visible = guard<=0 or guard>0.75 or int(elapsed*16)%3!=0
	var face = aim if aim else move
	if face:
		hero.rotation.y = atan2(face.x,face.z)
	if aim and cooldown<=0:
		cooldown = 0.115 if "Zvon" in items else 0.185
		tone(665)
		for a in ([-0.22,0,0.22] if "Prisma" in items else [0]):
			fire(hero.position,aim.rotated(Vector3.UP,a),16,true)
	for e in foes:
		enemy(e,dt)
	for s in shots.duplicate():
		projectile(s,dt)
	for e in foes.duplicate():
		if e.hp<=0:
			spark(e.node.position,Color.GOLD,1.3)
			e.node.queue_free()
			foes.erase(e)
			tone(490)
	stats()
	if hp<=0:
		state = "end"
		hero.visible = true
		hud.banner("Světlo pohaslo","Síň %d z 8     •     R   Nový běh" % room)
	elif foes.is_empty():
		hero.visible = true
		if room==8:
			state = "end"
			hud.banner("Les opět září","Královna padla     •     R   Nový běh")
		else:
			state = "pick"
			options = GIFTS.keys().filter(func(k): return k not in items)
			options.shuffle()
			options.resize(3)
			hud.choices(options,options.map(func(k): return GIFTS[k]))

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
		spark(hero.position,Color.ORANGE_RED,1.1)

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
	var n = orb(p,Color("87ffea") if mine else Color("ff383e"),radius)
	var core = orb(p,Color.WHITE if mine else Color("ffe793"),radius*0.65)
	core.reparent(n)
	core.position = Vector3(0,0.62,0.43)*radius
	if mine and "Vichr" in items:
		speed *= 1.4
	shots.append({node=n,p=p,v=dir*speed,mine=mine,r=radius,hit=[],life=4.0,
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
			if "Med" in items:
				e.slow = 2
			if "Vichr" in items and e.r<1:
				e.node.position = bound(e.node.position+s.v.normalized()*0.32,e.r)
			e.hp -= power
			spark(s.p,Color.WHITE,0.62)
			if "Žalud" in items:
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
