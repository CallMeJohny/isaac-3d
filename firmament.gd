extends "res://hud.gd"

const INTRO := 5.6
const RELEASE := 3.8
const ORIGIN := Vector3(0,40,0)
const START := Vector3(0,40,44)
const LIMIT := 76.0
const EYE := Vector3.UP*7
const PHASES := ["The sentinel","The severed sky","First light"]
var stage_time := -INTRO
var clock := 0.0
var leaving := false
var phase := 1
var turn := 0
var attack_in := 2.0
var announcement := 0.0
var player_velocity := Vector3.ZERO
var sky:ShaderMaterial
var body:Node3D
var core := ORIGIN
var beams := []
var waves := []
var marked := Vector3.ZERO
var phase_age := 0.0
var bearing := Vector2.ZERO
var height := 40.0
var shake := 0.0
var range_to_eye := 0.0

func setup(g):
	layer = 19
	g.unlocked = false
	g.bolts.clear()
	g.exits.clear()
	g.obstacles.clear()
	g.challenge_door = {}
	g.altitude = 40-g.eye_height()
	g.lift = 0.0
	g.guard = 0.0
	g.architecture = g.arena
	g.bounds = Vector3(100,0,100)
	g.dims = Vector3(10,1,16)
	g.cam.far = 900
	g.cam.position = START
	g.equip_passives()
	sky = preload("empyrean.gd").build(g)
	body = preload("seraph.gd").new()
	g.arena.add_child(body)
	body.build()
	# Use the normal projectile and relic pipeline with one airborne target.
	var health := 3450.0
	g.foes.append({node=body,k="custodian",r=7.0,hp=health,max_hp=health,
		vulnerable=true,poison=0.0,slow=0.0,timer=0.0,warned=false,heading=Vector3.ZERO})
	g.ledger.encounter("custodian")
	g.score.enter_room(10,"",true)
	g.score.flight_cue(0)
	g.omens.curse = ""
	g.trigger = false
	g.hint = ""
	g.wash.color = Color("351e42",0.0)
	g.map_ui.visible = false
	_hud(g,false)
	_intro(g)
	g.remember()
	g.refresh()

func cinematic():
	return stage_time<0 or leaving

func _hud(g,show:bool):
	g.eye_ui.visible = show
	g.ui.visible = show
	g.gun.visible = show

func _intro(g):
	var t := smoothstep(-INTRO,0,stage_time)
	var sweep := sin(PI*t)
	body.position = ORIGIN-EYE-Vector3.UP*19*(1-t)
	body.rotation.y = -0.5*(1-t)
	body.pose(t*2,1,sweep)
	g.cam.position = START+Vector3(-26*sweep,16*(1-t),-28*(1-t))
	g.cam.look_at(ORIGIN+Vector3.UP*(13*(1-t)+3*sweep))
	g.cam.fov = lerpf(57,g.settings.values.fov,t)
	g.cam.rotation.z = -sweep*.07*g.settings.values.bob/100.0
	canvas.queue_redraw()

func skip(g):
	if leaving:
		_end(g)
	elif stage_time<0:
		stage_time = 0
		_intro(g)
		g.pitch = 0.0
		g.cam.rotation = Vector3.ZERO
		g.cam.position = START
		g.guard = 0.8
		g.score.flight_cue(1)
		_hud(g,true)

func _fly(g,dt:float):
	var camera:Camera3D = g.cam
	camera.rotation.x = g.pitch
	var dir:Vector3 = camera.basis.x*g.axis(KEY_D,KEY_A)-camera.basis.z*g.axis(KEY_W,KEY_S)
	dir.y += g.axis(KEY_SPACE,KEY_CTRL)
	var boost:bool = Input.is_physical_key_pressed(KEY_SHIFT)
	if g.auto_run or g.photo:
		camera.look_at(core)
		g.pitch = camera.rotation.x
		dir = Vector3.ZERO
	var speed:float = (29.0 if boost else 17.0)*clampf(g.move_speed()/7.0,0.82,1.3)
	var target:Vector3 = dir.limit_length()*speed
	if g.dash>0:
		target = g.rush*54
	player_velocity = player_velocity.lerp(target,1-exp(-8*dt))
	camera.position += player_velocity*dt
	camera.position = _constrain(camera.position)
	g.altitude = camera.position.y-g.eye_height()
	height = camera.position.y
	g.bob += dt*1.6
	shake = maxf(0,shake-dt*2.7)
	var roll:float = -player_velocity.dot(camera.basis.x)*.002+shake*.014*sin(clock*47)
	camera.rotation.z = lerpf(camera.rotation.z,roll*g.settings.values.bob*.01,1-exp(-6*dt))
	camera.fov = lerpf(camera.fov,g.settings.values.fov+minf(8,player_velocity.length()*.28),1-exp(-5*dt))
	range_to_eye = camera.position.distance_to(core)
	var local := camera.to_local(core)
	bearing = Vector2.ZERO
	if not camera.is_position_in_frustum(core) or local.z>=0:
		bearing = Vector2(local.x,-local.y).normalized()
		if not bearing:
			bearing = Vector2.RIGHT
	if is_instance_valid(g.aura):
		g.aura.position = camera.position-Vector3.UP*1.7
		g.aura.rotation.y += dt
		g.burn -= dt
		if range_to_eye<26 and g.burn<=0:
			g.wound(g.foes[0],6)
			g.burn = .5
	if is_instance_valid(g.orbiting):
		g.orbiting.position = camera.position+camera.basis.x*cos(clock*2.1)*2.1+camera.basis.z*sin(clock*2.1)*2.1

func _constrain(pos:Vector3) -> Vector3:
	var delta := pos-core
	if delta.length()<15:
		pos = core+(delta.normalized() if delta else Vector3.BACK)*15
	var flat := Vector2(pos.x,pos.z).limit_length(LIMIT)
	return Vector3(flat.x,clampf(pos.y,9,75),flat.y)

func blink(g):
	var across:Vector3 = g.cam.basis.x*(18 if g.cam.position.dot(g.cam.basis.x)<0 else -18)
	g.cam.position = _constrain(g.cam.position+across)
	player_velocity = Vector3.ZERO
	g.guard = maxf(g.guard,.8)

func bomb(g):
	if g.bombs<=0 or cinematic():
		return
	g.bombs -= 1
	var shot = g.launch(g.cam.position,-g.cam.basis.z*18.0,1.0,{"cannon":true,"sky_bomb":true})
	shot.base_scale = 5.0
	g.score.effect("stone")
	g.checkpoint.bombs = g.bombs
	g.save()

func _material(tint:Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = tint
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m

func _ring(g):
	# A telegraphed ring advances horizontally at the player's recorded height.
	var n := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.rings = 96
	torus.ring_segments = 8
	torus.inner_radius = 0.97
	torus.outer_radius = 1.03
	n.mesh = torus
	n.material_override = _material(Color("ff684e"))
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.arena.add_child(n)
	n.position = Vector3(core.x,g.cam.position.y,core.z)
	waves.append({node=n,r=0.0,delay=0.8})
	g.score.effect("warning")

func _lance(g):
	var aim:Vector3 = core.direction_to(g.cam.position)
	var n := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 1
	mesh.bottom_radius = 1
	mesh.height = 1
	mesh.radial_segments = 12
	n.mesh = mesh
	n.material_override = _material(Color("ffba7d"))
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.arena.add_child(n)
	n.position = core+aim*67
	n.basis = Basis(Quaternion(Vector3.UP,aim))
	n.scale = Vector3(.1,134,.1)
	beams.append({node=n,start=core,aim=aim,delay=1.38})
	g.score.effect("warning")

func _salvo(g):
	var aim:Vector3 = core.direction_to(g.cam.position+player_velocity*.31)
	var count := 5+phase*2
	var axis := aim.cross(Vector3.RIGHT if absf(aim.y)>.99 else Vector3.UP).normalized()
	for i in count:
		var theta := TAU*i/(count-1)+clock
		var dir := aim if i==0 else aim.rotated(axis,.32).rotated(aim,theta)
		# Alternate the spiral with a vertical fan that punishes straight climbs.
		if phase>=2 and turn%2==1:
			dir = aim.rotated(axis,(i-(count-1)*.5)*.11)
		var v:Vector3 = dir*(21+phase*3)
		var n = g.Pulse.hostile(g.arena,core+dir*6.4,"corona",v)
		n.scale = Vector3.ONE*4.25
		g.shots.append({node=n,v=v,life=5.0})
	g.score.effect("hostile")

func _patterns(g,dt:float):
	attack_in -= dt
	if attack_in<=0:
		var pattern:Array = [[0,1,0,2],[1,0,2,0,2],[2,1,0,2,0,1]][phase-1]
		match pattern[turn%pattern.size()]:
			0: _salvo(g)
			1: _ring(g)
			2: _lance(g)
		turn += 1
		attack_in = [2.65,2.1,1.62][phase-1]
	for wave in waves.duplicate():
		wave.delay -= dt
		var n = wave.node
		var prev = wave.r
		if wave.delay>0:
			n.scale = Vector3(8,.42,8)
			continue
		wave.r = maxf(8,wave.r+dt*26)
		n.scale = Vector3(wave.r,43,wave.r)
		var d:Vector3 = g.cam.position-n.position
		var gap := Vector2(d.x,d.z).length()
		if gap>=prev-1.6 and gap<wave.r+1.6 and absf(d.y)<2.1:
			g.hit(1)
		if wave.r>100:
			waves.erase(wave)
			n.queue_free()
	for ray in beams.duplicate():
		var n = ray.node
		var armed:bool = ray.delay>0
		ray.delay -= dt
		if ray.delay>0:
			var size:float = .07+.14*(1.38-ray.delay)
			n.scale = Vector3(size,134,size)
		else:
			if armed:
				g.score.effect("boss")
				shake = .75
			n.scale = Vector3(2.4,134,2.4)
			n.material_override.albedo_color = Color("ff415d")
			var nearest := Geometry3D.get_closest_point_to_segment(g.cam.position,ray.start,ray.start+ray.aim*134)
			if nearest.distance_to(g.cam.position)<2.9:
				g.hit(1)
			if ray.delay<-.48:
				n.queue_free()
				beams.erase(ray)
	for shot in g.shots.duplicate():
		var p = shot.node.position
		shot.life -= dt
		shot.node.position += shot.v*dt
		var d:float = p.distance_to(g.cam.position)
		if d<1.46 or shot.life<=0 or (d<3.0 and is_instance_valid(g.orbiting) and g.orbiting.position.distance_to(p)<1.9):
			if d<1.46:
				if g.reflect>0:
					g.launch(p,p.direction_to(core)*26,1.4,{"seek":true})
				else:
					g.hit(1)
			shot.node.queue_free()
			g.shots.erase(shot)

func step(g,dt:float):
	if leaving:
		_depart(g,dt)
		return
	if stage_time<0:
		stage_time += dt
		if stage_time>=0 or g.auto_run:
			skip_intro(g)
		else:
			_intro(g)
		return
	stage_time += dt
	announcement = maxf(0,announcement-dt)
	var enemy = g.foes[0]
	var fraction:float = enemy.hp/float(enemy.max_hp)
	var new_phase := 3 if fraction<=.33 else (2 if fraction<=.68 else 1)
	if new_phase!=phase:
		phase = new_phase
		phase_age = 0.0
		announcement = 1.65
		shake = 1.0
		turn = 0
		attack_in = 1.8
		g.score.flight_cue(phase)
		g.score.effect("boss")
		g.recharge = maxi(0,g.recharge-1)
	var motion := 0.0 if g.sun_time>0 or g.still>0 else dt
	clock += motion*(.6 if enemy.slow>0 else 1.0)
	phase_age += motion
	var lift := smoothstep(0,2.4,phase_age)
	if phase>=2 and phase_age<=2.5:
		sky.set_shader_parameter("eclipse",phase-2+lift)
	var altitude := 0.0
	if phase==2:
		altitude = -11.0*lift
	elif phase==3:
		altitude = lerpf(-11.,12.,lift)
	core = ORIGIN+Vector3(sin(clock*.32)*(5+phase*2),altitude+sin(clock*.39)*(2+phase*2),sin(clock*.23)*5)
	body.position = core-EYE
	body.rotation.y = atan2(g.cam.position.x-core.x,g.cam.position.z-core.z)
	body.pose(clock+2,phase,clampf(1.0-attack_in,0,1))
	_fly(g,dt)
	g.tick_weapon(dt,player_velocity)
	if leaving:
		return
	if motion>0:
		_patterns(g,motion)
	if g.hp<=0:
		g.finish("Lost in the open sky")
		return
	g.refresh()
	canvas.queue_redraw()

func skip_intro(g):
	stage_time = -0.01
	skip(g)

func release(g,e):
	leaving = true
	stage_time = 0.0
	marked = g.cam.position
	g.score.flight_cue(4)
	g.score.effect("boss")
	_hud(g,false)
	for item in g.shots+g.bolts+waves+beams:
		item.node.queue_free()
	g.shots.clear()
	g.bolts.clear()
	waves.clear()
	beams.clear()
	# Expanding fragments peel off the broken halo.
	for i in 32:
		var ray := Vector3(cos(i*2.4),sin(i*2.4),.6*sin(i*.88)).normalized()
		var shard = g.M.part(g.arena,"ffeabb",core.x,core.y,core.z,.24,1.3,.24,1.7,true)
		shard.rotation.z = i*2.4
		var t = shard.create_tween().set_parallel()
		t.tween_property(shard,"position",core+ray*(17+i*.65),2.65).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		t.tween_property(shard,"scale",Vector3.ONE*.01,2.4)
	canvas.queue_redraw()

func _depart(g,dt):
	stage_time += dt
	var t := smoothstep(0,RELEASE,stage_time)
	body.pose(clock+stage_time*.3,3,1.0)
	body.position = core-EYE-Vector3.UP*t*14
	body.scale = Vector3.ONE*maxf(.001,1.0-t*t)
	g.cam.position = marked+Vector3.UP*9*t
	g.cam.look_at(core+Vector3.UP*15*t)
	g.cam.fov = lerpf(g.settings.values.fov,48,t)
	canvas.queue_redraw()
	if stage_time>=RELEASE:
		_end(g)

func _end(g):
	if not visible:
		return
	visible = false
	g.dungeon[g.here].done = true
	g.spoils.grant_boss_reward(g,g.dungeon[g.here])
	g.ledger.add("rooms")
	g.cam.fov = g.settings.values.fov
	g.finish("I opened my eyes")

func _paint():
	if not is_instance_valid(body):
		return
	if cinematic():
		var fade := smoothstep(0,.84,-stage_time) if not leaving else smoothstep(0,.7,stage_time)
		for y in [0,720-65*fade]:
			canvas.draw_rect(Rect2(0,y,1280,65*fade),Color("090913"))
		if leaving:
			canvas.draw_rect(Rect2(0,0,1280,720),Color(1.0,.95,.8,smoothstep(2.1,RELEASE,stage_time)))
		elif stage_time>-4.7:
			var alpha := fade*smoothstep(-4.7,-3.9,stage_time)
			for i in 36:
				canvas.draw_rect(Rect2(0,420+i*7,1280,7),Color(.033,.033,.074,.72*alpha*smoothstep(0,19,i)))
			_label("X     /     THE OPEN SKY",Vector2(640,508),460,18,Color(GOLD,alpha))
			_label("THE LAST CUSTODIAN",Vector2(640,558),900,48,Color(IVORY,alpha))
			canvas.draw_line(Vector2(414,598),Vector2(866,598),Color(GOLD,alpha),2)
		return
	_plate(Rect2(1002,25,253,88))
	_label("Altitude   %d m"%roundi(height),Vector2(1128,47),221,18,IVORY)
	_bar(Rect2(1019,66,217,5),(height-9)/66,Color("79dcff"))
	_label("Eye   /   %d m"%roundi(range_to_eye),Vector2(1128,91),216,15,GOLD)
	if bearing:
		var at := Vector2(640,360)+bearing*192.0
		var wing := bearing.orthogonal()*11
		canvas.draw_colored_polygon(PackedVector2Array([at+bearing*16,at+wing,at-wing]),GOLD)
	var warn := ""
	if not waves.is_empty():
		warn = "SHOCKWAVE    /    Climb or dive"
	if not beams.is_empty():
		warn = "FOCUSED RAY    /    Bank sideways"
	if warn!="" or announcement>0:
		_plate(Rect2(437,151,406,36))
		_label(warn if warn!="" else PHASES[phase-1].to_upper(),Vector2(640,169),388,17,Color("ffb28a"))
	if stage_time<11:
		_plate(Rect2(370,576,540,36))
		_label("Space   Rise      Ctrl   Dive      Shift   Boost      B   Bomb",Vector2(640,594),524,16,GOLD)
