extends "res://forest.gd"

const M = preload("models.gd")
var gun:Node3D
var flash:OmniLight3D
var ui := CanvasLayer.new()
const Flesh = preload("flesh.gd")
var eye_ui = preload("eye_hud.gd").new()
var artery:Node3D
var bolts := []
var wrist := 0.0
var trigger := false
var notice := Label.new()
var cross := Label.new()
var wash := ColorRect.new()
var kick := 0.0
var pitch := -0.07
var bob := 0.0
var auto_run := false
var photo := false
var ticks := 0
const Vault = preload("vault.gd")
const Fiends = preload("fiends.gd")
const Relics = preload("relics.gd")
const TITLES = ["Kostnice","Síň trnů","Řeznictví","Zatopená kaple","Chrám popela","Katův dvůr"]
const GIFTS_FPS = {
	"Rozštěp":"Dvě střely při každém pulzu",
	"Pekelná síra":"Zásah popálí okolní cíle",
	"Mráz":"Zpomaluje a zesílí další zásah",
	"Trn":"Kapka proletí až třemi cíli",
	"Upír":"Každé třetí zabití vrátí srdce",
	"Ozvěna":"Každý třetí pulz se opakuje",
	"Sraženina":"Větší a silnější, ale pomalejší kapky",
	"Žluč":"Zásah otráví cíl na dvě sekundy"
}
var arsenal := GIFTS_FPS.keys()
var menu = preload("crypt_menu.gd").new()
var role := 0
var kills := 0
var volleys := 0
var echo := 0.0
var checkpoint := {}
var save_path = "user://crypt-run-v1.save"
var testing = "--verify-save" in OS.get_cmdline_user_args()
var hint_until := 0.0
var save_error := false

func _ready():
	hud.canvas.free()
	hud.free()
	auto_run = "--demo" in OS.get_cmdline_user_args() or testing
	if testing:
		save_path = "user://crypt-test.save"
	photo = "--photo" in OS.get_cmdline_user_args() or "--altar-photo" in OS.get_cmdline_user_args()
	if auto_run or photo:
		seed(99)
	arsenal.shuffle()
	add_child(cam)
	cam.fov = 77
	cam.near = 0.025
	add_child(eye_ui)
	add_child(ui)
	ui.add_child(wash)
	wash.size = Vector2(1280,720)
	wash.color = Color(0.65,0,0,0)
	for l in [notice,cross]:
		ui.add_child(l)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.size = Vector2(1280,50)
		l.add_theme_font_size_override("font_size",22)
		l.add_theme_color_override("font_color",Color("ffdfaa"))
		l.add_theme_constant_override("outline_size",7)
	notice.add_theme_font_size_override("font_size",17)
	notice.position.y = 30
	cross.position.y = 345
	cross.text = "·"
	add_child(menu)
	if auto_run or photo:
		begin(0)
	else:
		chamber(true)
		menu.home()
		if "--menu-photo" in OS.get_cmdline_user_args():
			await get_tree().create_timer(0.5).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("res://title.png")
			get_tree().quit()

func read_save():
	if not FileAccess.file_exists(save_path):
		return {}
	var f = FileAccess.open(save_path,FileAccess.READ)
	if not f:
		return {}
	var data = f.get_var(false)
	if not data is Dictionary or not data.has_all(["role","room","items","order","hp","kills","volleys"]):
		return {}
	if data.role not in [0,1,2] or data.room not in range(1,7) or data.hp not in range(1,13):
		return {}
	if not data.items is Array or not data.order is Array or data.order.size()!=7 or data.items.size()!=data.room:
		return {}
	for item in data.items+data.order:
		if not GIFTS_FPS.has(item):
			return {}
	return data

func save():
	if (auto_run or photo) and not testing:
		return
	var f = FileAccess.open(save_path,FileAccess.WRITE)
	if not f:
		save_error = true
		return
	f.store_var(checkpoint)
	f.flush()
	save_error = f.get_error()!=OK

func resume_save():
	var data = read_save()
	if data.size():
		begin(data.role,data)

func begin(index,data={}):
	role = index
	cap = [12,8,10][role]
	hp = data.get("hp",cap)
	kills = data.get("kills",0)
	volleys = data.get("volleys",0)
	room = data.get("room",1)
	items = data.get("items",[["Trn","Upír","Mráz"][role]])
	arsenal = GIFTS_FPS.keys()
	arsenal.erase(items[0])
	arsenal.shuffle()
	if data.size():
		arsenal = data.order
	if is_instance_valid(gun):
		gun.free()
	var hand = Flesh.artery_hand(cam)
	gun = hand[0]
	gun.scale = Vector3.ONE*0.81
	artery = hand[1]
	flash = OmniLight3D.new()
	gun.add_child(flash)
	flash.position = Vector3(0,0.17,-0.64)
	flash.omni_range = 7
	flash.light_color = Color("ff9c45")
	flash.light_energy = 0
	for item in items:
		Flesh.mutate(artery,item)
	cam.fov = 77
	wash.color.a = 0
	unpause()
	chamber()

func unpause():
	menu.visible = false
	gun.visible = true
	ui.visible = true
	eye_ui.visible = true
	state = "play"
	if not auto_run and not photo and not testing:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func restart():
	begin(role)

func leave():
	if state=="pause":
		save()
		if save_error:
			menu.overlay("Uložení selhalo",true)
			return
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().reload_current_scene()

func chamber(lobby=false):
	if arena:
		arena.free()
	foes.clear()
	shots.clear()
	dash = 0
	trigger = false
	cooldown = 0.2
	echo = 0
	cells[here] = {blood=[]}
	arena = Arena.new()
	add_child(arena)
	arena.setup(room+3,[],room==1)
	bolts.clear()
	arena.doors([Vector3.FORWARD] if room<6 else [],false)
	arena.stone.begin(Mesh.PRIMITIVE_TRIANGLES)
	arena.glow.begin(Mesh.PRIMITIVE_TRIANGLES)
	for d in [Vector3.LEFT,Vector3.RIGHT,Vector3.FORWARD,Vector3.BACK]:
		for i in range(-10 if d.z else -6,10 if d.z else 6):
			for j in 6:
				var p:Vector3 = d*(6.61 if d.z else 10.61)+d.cross(Vector3.UP)*(i+0.5)
				var c = Color("38303a").darkened(randf()*0.32)
				arena._block(p+Vector3.UP*j,0.995 if d.z else 1.1,0.995,1.1 if d.z else 0.995,c)
	for x in [-9.6,-6.0,-2.1,2.1,6.0,9.6]:
		for z in [-5.88,5.88]:
			if abs(x)==6.0:
				arena._lamp(Vector3(x,2.45,z*0.93))
			arena._block(Vector3(x,0,z),0.66,6,0.48,Color("2e2530"))
			for y in [1.5,3.8,5.35]:
				arena._block(Vector3(x,y,z),0.8,0.24,0.6,Color("845444"))
		arena._block(Vector3(x,5.4,0),0.58,0.65,12,Color("291b21"))
	arena._block(Vector3(0,6,0),21,0.35,13,Color("1b111c"))
	if room!=1:
		for i in range(-4,5):
			arena._block(Vector3(i*1.8,0.008,0),0.065,0.01,11,Color("611024") if room==3 else Color("262029"))
			for side in [-1,1]:
				var spike = M.part(arena,"9e7770",side*9.85,1.36,i*1.2,0.19,0.62,0.19,0,true)
				spike.rotation.z = side*1.25
				M.part(arena,"730417",side*9.34,1.54,i*1.2,0.072,0.06,0.062)
		for j in 17:
			arena._pool(Vector3(randf_range(-8,8),0,randf_range(-5,5)),randf_range(0.7,2.4))
	arena._finish(arena)
	obstacles = Vault.build(arena,room)
	for x in [-6,0,6]:
		var lamp = OmniLight3D.new()
		arena.add_child(lamp)
		lamp.position = Vector3(x,3.6,0)
		lamp.light_color = [Color("dc8962"),Color("92b6ff"),Color("ff4028"),Color("42b7bc"),Color("e27b24"),Color("c12636")][room-1]
		lamp.omni_range = 9
		lamp.light_energy = 2.4
	arena.get_children().filter(func(n):return n is DirectionalLight3D)[0].shadow_enabled = false
	cam.position = Vector3(0,1.52,4.4)
	pitch = -0.07
	cam.rotation = Vector3(pitch,0,0)
	unlocked = false
	relic = null
	guard = 1
	if lobby:
		return
	var waves = [
		["beetle","moth","slug","wasp"],
		["hound","beetle","hound","slug","wasp"],
		["warden","moth","hound","slug"],
		["priest","hound","moth","wasp","hound","slug"],
		["priest","beetle","hound","priest","slug","wasp","hound"],
		["crusher","hound","priest","wasp","beetle","hound"]]
	for i in waves[room-1].size():
		var kind = waves[room-1][i]
		var pos = Vector3([0,-2.5,2.5,7,-7,0,-8][i],0,[-3,-2,-3,0,0,0,-4][i])
		var special = kind in ["hound","priest","crusher"]
		var n = Fiends.build(kind) if special else M.build(kind)
		arena.add_child(n)
		n.position = wall_limit(pos,0.8)
		if not special:
			Flesh.viscera(n,kind)
		var life = {"warden":48,"crusher":124,"priest":18,"hound":9}.get(kind,4+room*2)
		foes.append({node=n,k=kind,hp=life,max_hp=life,r={"warden":1.1,"crusher":1.32,"priest":0.94,"hound":0.67}.get(kind,0.75),timer=randf_range(1.4,3.4),slow=0.0,poison=0.0,heading=Vector3.ZERO})
	checkpoint = {role=role,room=room,items=items.duplicate(),order=arsenal.duplicate(),hp=hp,kills=kills,volleys=volleys}
	save()
	hint = TITLES[room-1]+"    /    "+items.back()+"   ·   "+GIFTS_FPS[items.back()]
	hint_until = elapsed+3.0
	refresh()

func wall_limit(pos:Vector3,r:float):
	for o in obstacles:
		var offset = Vector3(pos.x-o.x,0,pos.z-o.z)
		if offset.length()<0.85+r:
			pos = Vector3(o.x,pos.y,o.z)+(offset.normalized() if offset else Vector3.RIGHT)*(0.85+r)
	return pos

func refresh():
	var boss_life := 0.0
	var boss_title := ""
	for e in foes:
		if e.k in ["warden","crusher"]:
			boss_life = float(e.hp)/e.max_hp
			boss_title = "ŘEZNÍK" if e.k=="warden" else "ŽELEZNÝ KAT"
	eye_ui.update_stats(hp,cap,room,6,1-dash/1.3,boss_title,boss_life,items)
	notice.text = "Zápis pozice selhal" if save_error else hint

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_R and state=="end":
			restart()
		if e.keycode==KEY_ESCAPE:
			if state=="play":
				state = "pause"
				menu.overlay("Pauza",true)
			elif state=="pause":
				unpause()
	if e is InputEventMouseMotion and state=="play":
		cam.rotation.y -= e.relative.x*0.0025
		pitch = clampf(pitch-e.relative.y*0.0025,-1.37,1.37)

func tone(freq):
	if DisplayServer.get_name()!="headless":
		super.tone(freq)

func blast(repeat=false):
	if not repeat:
		cooldown = [0.22,0.16,0.29][role]
		volleys += 1
		if "Ozvěna" in items and volleys%3==0:
			echo = 0.095
	kick = 1
	tone(174)
	var forward = -cam.basis.z
	var flame = "Pekelná síra" in items
	for a in ([-1,1] if "Rozštěp" in items else [0]):
		var start = artery.to_global(Vector3(a*0.029,0.014,-0.096))
		var goal = cam.position+forward*5.0+cam.basis.x*a*0.16
		var n = M.part(arena,"70dcff" if "Mráz" in items else ("99e932" if "Žluč" in items else "ed0a22"),start.x,start.y,start.z,0.055,0.055,0.09,0.74)
		n.look_at(goal)
		for i in 5:
			M.part(n,"ff7811" if flame else "ff4459",0,0,0.6+i*0.56,0.74-i*0.12,0.74-i*0.12,0.51,1.0)
		if "Sraženina" in items:
			n.scale *= 1.65
		bolts.append({node=n,v=start.direction_to(goal)*(15 if "Sraženina" in items else 19),targets=[]})

func advance_bolts(dt):
	for e in foes:
		e.slow -= dt
		if e.poison>0:
			e.hp -= dt*2.5
			e.poison -= dt
	for shot in bolts.duplicate():
		var n = shot.node
		var prev = n.position
		n.position += shot.v*dt
		var p = n.position
		var hit = false
		for e in foes:
			if e.node in shot.targets:
				continue
			var center = e.node.position+Vector3.UP*e.r
			if center.distance_to(Geometry3D.get_closest_point_to_segment(center,prev,p))>e.r+0.12:
				continue
			shot.targets.append(e.node)
			hit = "Trn" not in items or shot.targets.size()>=3
			var damage = [3,2.7,4.6][role]*(1.55 if "Sraženina" in items else 1.0)
			if "Mráz" in items:
				if e.slow>0:
					damage *= 1.35
				e.slow = 1.4
			if "Žluč" in items:
				e.poison = 2
				spark(e.node.position,Color.GREEN_YELLOW,0.5)
			e.hp -= damage
			if e.k not in ["hound","priest","crusher"]:
				Flesh.wound(arena,e,false)
			cross.text = "×"
			bleed(Vector3(center.x,0,center.z))
			for j in 8:
				var drop_node = M.part(arena,"99051a",p.x,p.y,p.z,0.06,0.1,0.05)
				var dest = p+shot.v*randf_range(0.02,0.25)+Vector3(randf_range(-0.9,0.9),randf_range(-0.6,1.3),randf_range(-0.7,0.7))
				var wall = abs(dest.x)>9.91 or abs(dest.z)>5.91
				dest = dest.clamp(Vector3(-9.91,0.08,-5.91),Vector3(9.91,4,5.91))
				var t = drop_node.create_tween()
				t.tween_property(drop_node,"position",dest,0.14)
				if wall:
					t.tween_property(drop_node,"scale",Vector3(0.16,0.34,0.16),0.2)
				else:
					t.tween_property(drop_node,"position:y",0.028,0.23)
			if "Pekelná síra" in items:
				spark(e.node.position,Color.ORANGE_RED,1.05)
				for other in foes:
					if other!=e and other.node.position.distance_to(e.node.position)<3.8:
						other.hp -= 2
						spark(other.node.position,Color.ORANGE,0.7)
			break
		if hit or abs(p.x)>10 or abs(p.z)>6 or p.y<0 or p.y>6:
			n.queue_free()
			bolts.erase(shot)
	for e in foes.duplicate():
		if e.hp<=0:
			kills += 1
			if "Upír" in items and kills%3==0:
				hp = mini(cap,hp+1)
			if e.k not in ["hound","priest","crusher"]:
				Flesh.wound(arena,e,true)
			var p = e.node.position
			bleed(Vector3(p.x,0,p.z),true)
			for i in (12 if e.k=="warden" else 4):
				var bit = M.part(arena,"8b101b" if i%4 else "ca9b80",p.x,p.y+0.7,p.z,0.14,0.09,0.11)
				var dest = Vector3(p.x+randf_range(-2,2),0.07,p.z+randf_range(-2,2))
				var t = bit.create_tween()
				t.tween_property(bit,"position",dest.lerp(bit.position,0.5)+Vector3.UP*randf_range(0,2),0.17)
				t.tween_property(bit,"position",dest,0.35).set_trans(Tween.TRANS_QUAD)
			e.node.queue_free()
			foes.erase(e)
			tone(165)

func finish(text):
	state = "end"
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	hint = text+"     /     R nový běh"
	refresh()
	if not auto_run and not photo:
		checkpoint = {}
		save()
		menu.overlay(text,false)
	if auto_run:
		print(hint, "  HP ",hp,"  ",items)
		set_physics_process(false)
		await get_tree().create_timer(0.35).timeout
		get_tree().quit(0 if hp>0 and room==6 else 1)

func _physics_process(dt):
	if auto_run or photo:
		state = "play"
		hint = ""
	if state!="play":
		return
	if elapsed>hint_until and not unlocked:
		hint = ""
	ticks += 1
	elapsed += dt
	guard -= dt
	dash -= dt
	cooldown -= dt
	kick = maxf(0,kick-dt*6)
	flash.light_energy = kick*1.6
	wash.color.a = maxf(0,wash.color.a-dt*0.9)
	if kick<0.25:
		cross.text = "·"
	var move = Vector3(axis(KEY_D,KEY_A),0,axis(KEY_S,KEY_W)).normalized().rotated(Vector3.UP,cam.rotation.y)
	if auto_run or photo:
		move = Vector3.ZERO
		if foes.size():
			var target = foes[0]
			for f in foes:
				if f.node.position.distance_to(cam.position)<target.node.position.distance_to(cam.position):
					target = f
			cam.look_at(target.node.position+Vector3.UP*target.r)
			pitch = cam.rotation.x
		else:
			var goal = relic.position if relic else Vector3(0,0,-6)
			move = Vector3(goal.x-cam.position.x,0,goal.z-cam.position.z).normalized()
	if Input.is_key_pressed(KEY_SPACE) and dash<=0 and move:
		dash = 1.3
		guard = maxf(guard,0.23)
		rush = move
	bob += move.length()*dt*11
	cam.position += (rush*16 if dash>1.16 else move*(8.1 if role==1 else 6.6))*dt
	cam.position = wall_limit(cam.position,0.45)
	cam.position = cam.position.clamp(Vector3(-9.4,0,-5.56),Vector3(9.4,2,5.56))
	cam.position.y = 1.52+sin(bob)*0.035
	cam.rotation.x = pitch+kick*0.045
	if cooldown<=0.10 and (Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or ((auto_run or photo) and foes.size())):
		trigger = true
	wrist = move_toward(wrist,1.0 if trigger or kick>0.5 else 0.0,dt*10)
	gun.position = Vector3(0.245+0.009*sin(bob*0.5),-0.246+kick*0.014+0.008*cos(bob),-0.54+kick*0.045)
	gun.rotation = Vector3(-0.09+0.14*wrist,0.19,-0.12+0.12*wrist)
	var pulse = 1.0+0.055*sin(elapsed*8)+0.26*kick
	artery.scale = Vector3(pulse,pulse,1)
	if trigger and wrist>=1 and cooldown<=0:
		trigger = false
		blast()
	if echo>0:
		echo -= dt
		if echo<=0:
			blast(true)
	advance_bolts(dt)
	var feet = Vector3(cam.position.x,0,cam.position.z)
	for e in foes:
		var n = e.node
		var delta = feet-n.position
		delta.y = 0
		var dir = delta.normalized()
		n.rotation.y = atan2(dir.x,dir.z)
		var flying = e.k in ["moth","wasp"]
		var v = dir*(2.45 if e.k=="wasp" else 1.55)
		if e.k=="hound":
			v = dir.rotated(Vector3.UP,0.35*sin(elapsed*5))*3.8
		elif e.k=="priest":
			v = dir*clampf(delta.length()-5,-1.7,1.7)+dir.cross(Vector3.UP)*1.5
		elif e.k=="crusher":
			if e.timer<0.7:
				v = Vector3.ZERO
			elif e.timer>2.75:
				v = e.heading*9
		if flying:
			n.position.y = 1.1+sin(elapsed*3+n.position.x)*0.53
		if e.k=="moth" and delta.length()<6:
			v = dir.cross(Vector3.UP)*1.25
		if delta.length()<1.25:
			v = -dir*0.4
			if guard<=0:
				hp -= 1
				guard = 0.73
				wash.color.a = 0.48
				tone(91)
		for other in foes:
			if other!=e and other.node.position.distance_to(n.position)<1.5:
				v += other.node.position.direction_to(n.position)*2.1
		v.y = 0
		if e.slow>0:
			v *= 0.52
		var next = wall_limit(n.position+v*dt,0.5)
		if next.distance_to(n.position)<v.length()*dt*0.25:
			next = wall_limit(n.position+dir.cross(Vector3.UP)*2*dt,0.5)
		n.position = next.clamp(Vector3(-9.2,0,-5.2),Vector3(9.2,3,5.2))
		e.timer -= dt
		if e.timer<=0 and e.k in ["warden","moth","priest","crusher"]:
			e.timer = 3.2 if e.k=="crusher" else 2.0
			e.heading = dir
			var count = {"warden":3,"priest":5,"crusher":9}.get(e.k,1)
			for j in count:
				var ball = orb(n.position,Color.ORANGE_RED,0.21)
				var aim = ball.position.direction_to(cam.position)
				shots.append({node=ball,v=aim.rotated(Vector3.UP,(j-(count-1)*0.5)*0.24)*5.5})
	for s in shots.duplicate():
		s.node.position += s.v*dt
		var p = s.node.position
		if p.distance_to(cam.position)<0.6 or abs(p.x)>10 or abs(p.z)>6:
			if p.distance_to(cam.position)<0.6 and guard<=0:
				hp -= 1
				guard = 0.73
				wash.color.a = 0.48
				tone(91)
			s.node.queue_free()
			shots.erase(s)
	if hp<=0:
		finish("Vykrvácel jsi")
		return
	if foes.is_empty() and not unlocked:
		if room==6:
			finish("Krypta padla")
			return
		unlocked = true
		for s in shots:
			s.node.queue_free()
		shots.clear()
		var title = arsenal[room-1]
		relic = Relics.altar(arena,title,GIFTS_FPS[title])
		hint = "Přistup k oltáři uprostřed síně"
	if relic and feet.length()<1.55:
		items.append(arsenal[room-1])
		Flesh.mutate(artery,items.back())
		hp = mini(cap,hp+1)
		hint = items.back()+"    /    "+GIFTS_FPS[items.back()]+"    →    Zelená brána"
		relic.queue_free()
		relic = null
		arena.doors([Vector3.FORWARD],true)
		M.box(arena,"1dbb88",0,1.45,-5.98,2.6,2.9,0.06,0.8)
		tone(730)
	if unlocked and not relic and feet.z< -5 and abs(feet.x)<1.35:
		room += 1
		hint = ""
		chamber()
		if testing and room==3:
			var before = checkpoint.duplicate(true)
			hp = 1
			resume_save()
			if before!=checkpoint or hp!=before.hp:
				get_tree().quit(2)
				return
			print("Checkpoint restored: ",room, " ",items)
	refresh()
	var show_altar = "--altar-photo" in OS.get_cmdline_user_args()
	if photo and ((not show_altar and ticks==23) or (show_altar and relic)):
		set_physics_process(false)
		if show_altar:
			cam.look_at(Vector3(0,1.3,0))
			await get_tree().create_timer(0.65).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://altar.png" if show_altar else "res://fps.png")
		get_tree().quit()
