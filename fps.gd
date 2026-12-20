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
const Loot = preload("loot.gd")
const DEPTHS = ["The Ossuary","Cinderfall","The Living Core"]
const BOSSES = {"warden":"THE BUTCHER","crusher":"IRON HEADSMAN","harrow":"THE HARROW","heart":"THE LAST PULSE"}
const NEW_KINDS = ["hound","priest","crusher","leech","widow","harrow","heart"]
var depth := 1
var next_depth := false
const TITLES = ["Ossuary","Hall of Thorns","Slaughterhouse","Sunken Chapel","Ash Temple","Gallows"]
const GIFTS_FPS = {
	"Split":"Fire two shots per pulse",
	"Brimstone":"Scorch nearby enemies on impact",
	"Frost":"Slow targets and amplify the next hit",
	"Thorn":"Pierce up to three enemies",
	"Leech":"Recover one heart every third kill",
	"Echo":"Repeat every third pulse",
	"Clot":"Larger, slower shots deal more damage",
	"Bile":"Poison targets for two seconds"
}
var arsenal := GIFTS_FPS.keys()
var menu = preload("crypt_menu.gd").new()
var role := 0
var kills := 0
var volleys := 0
var echo := 0.0
const Plan = preload("layout.gd")
var map_ui = preload("atlas.gd").new()
var dungeon := {}
var blood := 0
var keys := 0
var loot_nodes := []
var requested := false
var entry := Vector2i.ZERO
var checkpoint := {}
var routing := false
var verified := false
var purse := Label.new()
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
	add_child(map_ui)
	map_ui.visible = false
	eye_ui.add_child(purse)
	purse.position = Vector2(26,84)
	purse.add_theme_color_override("font_color",Color("ffcc87"))
	purse.add_theme_constant_override("outline_size",6)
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
	if not data.items is Array or not data.order is Array or data.order.size() not in [7,8] or data.items.size() not in range(1,18) or data.get("depth",1) not in [1,2,3]:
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
	depth = data.get("depth",1)
	cap = [12,8,10][role]
	hp = data.get("hp",cap)
	kills = data.get("kills",0)
	volleys = data.get("volleys",0)
	room = data.get("room",1)
	items = data.get("items",[["Thorn","Leech","Frost"][role]])
	arsenal = GIFTS_FPS.keys()
	arsenal.erase(items[0])
	arsenal.shuffle()
	if data.size():
		arsenal = data.order
	blood = data.get("blood",0)
	keys = data.get("keys",0)
	here = data.get("here",Vector2i.ZERO)
	entry = data.get("entry",Vector2i.ZERO)
	if data.has("plan"):
		dungeon = data.plan
	else:
		dungeon = Plan.generate(arsenal)
		for p in dungeon:
			if dungeon[p].gift in items:
				dungeon[p].gift = ""
	room = dungeon[here].type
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
	for item in GIFTS_FPS:
		if item in items:
			Flesh.mutate(artery,item)
	cam.fov = 77
	wash.color.a = 0
	unpause()
	chamber()

func unpause():
	menu.visible = false
	map_ui.visible = true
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
			menu.overlay("Save failed",true)
			return
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().reload_current_scene()

func chamber(lobby=false):
	if arena:
		arena.free()
	loot_nodes.clear()
	routing = false
	next_depth = false
	requested = false
	foes.clear()
	shots.clear()
	dash = 0
	trigger = false
	cooldown = 0.2
	echo = 0
	cells[here] = {blood=[]}
	arena = Arena.new()
	add_child(arena)
	arena.setup(room+3,[],room==1 and depth==1)
	bolts.clear()
	exits.clear()
	if not lobby:
		for d in DIRS:
			if dungeon.has(here+d):
				exits.append(world(d))
	arena.doors(exits,false)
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
			if abs(x)==6.0 and depth==1:
				arena._lamp(Vector3(x,2.45,z*0.93))
			arena._block(Vector3(x,0,z),0.66,6,0.48,Color("2e2530"))
			for y in [1.5,3.8,5.35]:
				arena._block(Vector3(x,y,z),0.8,0.24,0.6,Color("845444"))
		arena._block(Vector3(x,5.4,0),0.58,0.65,12,Color("291b21"))
	arena._block(Vector3(0,6,0),21,0.35,13,Color("1b111c"))
	if room!=1:
		for i in range(-4,5):
			if abs(i)<2:
				continue
			arena._block(Vector3(i*1.8,0.008,0),0.065,0.01,11,Color("611024") if room==3 else Color("262029"))
			for side in [-1,1]:
				var spike = M.part(arena,"9e7770",side*9.85,1.36,i*1.2,0.19,0.62,0.19,0,true)
				spike.rotation.z = side*1.25
				M.part(arena,"730417",side*9.34,1.54,i*1.2,0.072,0.06,0.062)
		for j in 17:
			arena._pool(Vector3(randf_range(-8,8),0,randf_range(-5,5)),randf_range(0.7,2.4))
	arena._finish(arena)
	obstacles = Vault.build(arena,room,depth)
	for x in [-6,0,6]:
		var lamp = OmniLight3D.new()
		arena.add_child(lamp)
		lamp.position = Vector3(x,3.6,0)
		lamp.light_color = [Color("dc8962"),Color("92b6ff"),Color("ff4028"),Color("42b7bc"),Color("e27b24"),Color("c12636")][room-1]
		if depth>1:
			lamp.light_color = Color("ff661e") if depth==2 else Color("fd324d")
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
	if entry:
		cam.position = -world(entry)*Vector3(8.35,0,4.35)+Vector3.UP*1.52
		cam.rotation.y = atan2(-entry.x,-entry.y)
	var cell = dungeon[here]
	if cell.mode!="":
		if cell.mode=="Rest Chamber" and not cell.done:
			hp = mini(cap,hp+2)
		cell.done = true
		preload("sanctum.gd").build(arena,cell.mode,cell.altar)
	var waves = [
		["beetle","moth","slug","wasp"],
		["hound","beetle","hound","slug","wasp"],
		["warden","moth","hound","slug"],
		["priest","hound","moth","wasp","hound","slug"],
		["priest","beetle","hound","priest","slug","wasp","hound"],
		["crusher","hound","priest","wasp","beetle","hound"]]
	if depth>1:
		waves[0] = ["leech","widow","leech","wasp","hound"]
		waves[1] = ["priest","widow","hound","leech","wasp"]
		waves[2] = ["crusher","widow","leech","moth"] if depth==2 else ["harrow","leech","priest","widow"]
		waves[3] = ["widow","priest","leech","hound","wasp","leech"]
		waves[4] = ["priest","widow","widow","hound","slug","leech"]
		waves[5] = ["harrow","leech","hound","wasp"] if depth==2 else ["heart","widow","leech","priest","hound"]
	for i in (0 if cell.done else waves[room-1].size()):
		var kind = waves[room-1][i]
		var pos = Vector3([0,-2.5,2.5,7,-7,0,-8][i],0,[-3,-2,-3,0,0,0,-4][i])
		var special = kind in NEW_KINDS
		var n = Fiends.build(kind) if special else M.build(kind)
		arena.add_child(n)
		if pos.distance_to(Vector3(cam.position.x,0,cam.position.z))<3:
			pos = -pos
		n.position = wall_limit(pos,0.8)
		if not special:
			Flesh.viscera(n,kind)
		var life = {"warden":48,"crusher":124,"priest":18,"hound":9,"leech":7,"widow":16,"harrow":130,"heart":170}.get(kind,4+room*2)*(1+0.38*(depth-1))
		foes.append({node=n,k=kind,hp=life,max_hp=life,r={"warden":1.1,"crusher":1.32,"priest":0.94,"hound":0.67,"leech":0.52,"widow":0.83,"harrow":1.28,"heart":1.5}.get(kind,0.75),timer=randf_range(1.4,3.4),slow=0.0,poison=0.0,heading=Vector3.ZERO})
	if cell.done:
		open_gates()
		refresh()
		if seals==2 and room in [3,6] and depth<3:
			next_depth = true
			descend_prompt()
	remember()
	hint = (cell.mode if cell.mode else TITLES[room-1])+"    /    M   Map     •     E   Interact"
	hint_until = elapsed+3.0
	refresh()

func remember():
	checkpoint = {depth=depth,role=role,room=room,items=items.duplicate(),order=arsenal.duplicate(),hp=hp,kills=kills,volleys=volleys,here=here,entry=entry,blood=blood,keys=keys,plan=dungeon.duplicate(true)}
	save()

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
		if e.k in BOSSES:
			boss_life = float(e.hp)/e.max_hp
			boss_title = BOSSES[e.k]
	var count = 0
	seals = 0
	for p in dungeon:
		if dungeon[p].done:
			count += 1
			if dungeon[p].type in [3,6]:
				seals += 1
	map_ui.show_plan(dungeon,here,cam.rotation.y,state=="map")
	purse.text = "%s\nBlood  %d    Keys  %d\nSeals  %d / 2" % [DEPTHS[depth-1],blood,keys,seals]
	eye_ui.update_stats(hp,cap,count,dungeon.size(),1-dash/1.3,boss_title,boss_life,items)
	notice.text = "Unable to save" if save_error else hint

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.physical_keycode==KEY_E and state=="play":
			requested = true
		if e.physical_keycode==KEY_M or (e.keycode==KEY_ESCAPE and state=="map"):
			if state in ["map","play"]:
				state = "map" if state=="play" else "play"
				refresh()
			return
		if e.keycode==KEY_R and state=="end":
			restart()
		if e.keycode==KEY_ESCAPE:
			if state=="play":
				state = "pause"
				map_ui.visible = false
				menu.overlay("Paused",true)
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
		if "Echo" in items and volleys%3==0:
			echo = 0.095
	kick = 1
	tone(174)
	var forward = -cam.basis.z
	for a in ([-1,1] if "Split" in items else [0]):
		var start = artery.to_global(Vector3(a*0.029,0.014,-0.096))
		var goal = cam.position+forward*5.0+cam.basis.x*a*0.16
		var n = preload("pulse.gd").projectile(arena,start,items)
		n.look_at(goal)
		if "Clot" in items:
			n.scale *= 1.65
		bolts.append({node=n,v=start.direction_to(goal)*(15 if "Clot" in items else 19),targets=[]})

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
			hit = "Thorn" not in items or shot.targets.size()>=3
			var damage = [3,2.7,4.6][role]*(1+0.12*(items.size()-1))*(1.55 if "Clot" in items else 1.0)
			if "Frost" in items:
				if e.slow>0:
					damage *= 1.35
				e.slow = 1.4
			if "Bile" in items:
				e.poison = 2
				spark(e.node.position,Color.GREEN_YELLOW,0.5)
			e.hp -= damage
			if e.k not in NEW_KINDS:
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
			if "Brimstone" in items:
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
			var loot_pos = Vector3(e.node.position.x,0,e.node.position.z)
			if kills==2 or randf()<0.12:
				spawn_loot(loot_pos,"Key")
			elif kills==1 or randf()<0.46:
				spawn_loot(loot_pos,"Blood")
			if "Leech" in items and kills%3==0:
				hp = mini(cap,hp+1)
			if e.k not in NEW_KINDS:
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
	map_ui.visible = false
	state = "end"
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	hint = text+"     /     R New run"
	refresh()
	if not auto_run and not photo:
		checkpoint = {}
		save()
		menu.overlay(text,false)
	if auto_run:
		print(hint, "  HP ",hp,"  ",items)
		set_physics_process(false)
		await get_tree().create_timer(0.35).timeout
		get_tree().quit(0 if hp>0 and seals==2 else 1)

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
			var goal = Vector3.ZERO
			if next_depth:
				goal = Vector3.ZERO
			elif loot_nodes.size():
				goal = loot_nodes[0].position
			elif relic and affordable():
				goal = relic.position
			else:
				if Vector2(cam.position.x,cam.position.z).length()<0.4:
					routing = true
				if routing:
					goal = world(Plan.route(dungeon,here))*Vector3(10,0,6)
			requested = true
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
		if e.k=="leech":
			v = dir.rotated(Vector3.UP,sin(elapsed*8)*0.46)*(4.7 if delta.length()<3 else 2.6)
		elif e.k=="widow":
			v = dir*clampf(delta.length()-3,-1.7,2.4)+dir.cross(Vector3.UP)*sin(elapsed*2)*2.1
		elif e.k=="harrow":
			v = dir.rotated(Vector3.UP,sin(elapsed*3)*0.65)*(4.4 if e.timer<0.7 else 1.8)
		elif e.k=="heart":
			v = dir*clampf(delta.length()-4,-1.6,1.6)
			n.position.y = 0.22+sin(elapsed*3)*0.16
		elif e.k=="hound":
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
		if e.timer<=0 and e.k in ["warden","moth","priest","crusher","harrow","heart","widow"]:
			e.timer = 3.2 if e.k=="crusher" else (1.1 if e.k=="heart" else 2.0)
			e.heading = dir
			var count = {"warden":3,"priest":5,"crusher":9,"widow":3,"harrow":12,"heart":17}.get(e.k,1)
			for j in count:
				var ball = orb(n.position,Color("d42955") if e.k=="heart" else Color.ORANGE_RED,0.18)
				M.part(ball,"ffe4aa",0,0.09,0,0.12,0.12,0.12,1.1)
				var aim = ball.position.direction_to(cam.position)
				shots.append({node=ball,v=aim.rotated(Vector3.UP,(j-(count-1)*0.5)*(TAU/count if e.k in ["harrow","heart"] else 0.24))*5.5})
	for s in shots.duplicate():
		s.node.position += s.v*dt
		var p = s.node.position
		if p.y>6 or p.y<0 or p.distance_to(cam.position)<0.6 or abs(p.x)>10 or abs(p.z)>6:
			if p.distance_to(cam.position)<0.6 and guard<=0:
				hp -= 1
				guard = 0.73
				wash.color.a = 0.48
				tone(91)
			s.node.queue_free()
			shots.erase(s)
	if hp<=0:
		finish("You bled out")
		return
	if foes.is_empty() and not unlocked:
		dungeon[here].done = true
		hp = mini(cap,hp+1)
		open_gates()
		remember()
		refresh()
		if seals==2:
			if depth==3:
				finish("The heart falls")
				return
			next_depth = true
			descend_prompt()
	interact(feet)
	requested = false
	refresh()
	var show_altar = "--altar-photo" in OS.get_cmdline_user_args()
	if photo and ((not show_altar and ticks==23) or (show_altar and relic)):
		set_physics_process(false)
		if show_altar:
			cam.look_at(relic.position+Vector3.UP*1.3)
			await get_tree().create_timer(0.65).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://altar.png" if show_altar else "res://fps.png")
		get_tree().quit()

func spawn_loot(pos,kind,record=true):
	var n = Loot.build(arena,kind)
	n.position = pos
	loot_nodes.append(n)
	if record:
		dungeon[here].drops.append([pos,kind])

func price():
	return {"Blood Market":"3 blood","Sacrifice":"2 hearts","Locked Vault":"1 key"}.get(dungeon[here].mode,"Free")

func affordable():
	match dungeon[here].mode:
		"Blood Market": return blood>=3
		"Sacrifice": return hp>2
		"Locked Vault": return keys>0
	return true

func open_gates():
	unlocked = true
	for s in shots:
		s.node.queue_free()
	shots.clear()
	arena.doors(exits,true)
	var cell = dungeon[here]
	if loot_nodes.is_empty():
		for drop_data in cell.drops:
			spawn_loot(drop_data[0],drop_data[1],false)
	if cell.gift!="":
		relic = Relics.altar(arena,cell.gift,GIFTS_FPS[cell.gift]+"  /  "+price())
		relic.position = cell.altar
	for d in exits:
		var at = d*Vector3(9.42,0,5.43)
		var dest = dungeon[here+Vector2i(d.x,d.z)]
		var gate = M.pivot(arena,at.x,0,at.z)
		gate.rotation.y = atan2(d.x,d.z)
		var hue = "e42b37" if dest.type in [3,6] and not dest.done else "28ddad"
		for side in [-1,1]:
			M.box(gate,hue,side*1.3,1.4,0,0.08,2.8,0.08,1.1)
		M.box(gate,hue,0,2.8,0,2.65,0.1,0.09,1.1)
		var label = Label3D.new()
		label.text = dest.mode if dest.mode else TITLES[dest.type-1]
		label.position.y = 2.45
		label.pixel_size = 0.011
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		gate.add_child(label)

func interact(feet):
	if elapsed>hint_until:
		hint = "M   Map    /    Enter a glowing gate" if unlocked else ""
	for i in loot_nodes.size():
		var n = loot_nodes[i]
		var point = n.position
		point.y = 0
		if point.distance_to(feet)<1.55:
			var kind = n.get_meta("kind")
			hint = "E   •   "+kind
			if requested:
				if kind=="Key":
					keys += 1
				else:
					blood += 1
				dungeon[here].drops.remove_at(i)
				loot_nodes.remove_at(i)
				n.queue_free()
				tone(650)
				if unlocked:
					remember()
				return
			break
	if not unlocked:
		return
	if next_depth:
		hint = "Both seals broken   /   E at the central rift to descend"
		if requested and feet.length()<1.8:
			depth += 1
			here = Vector2i.ZERO
			entry = Vector2i.ZERO
			room = 1
			arsenal = GIFTS_FPS.keys()
			arsenal.shuffle()
			dungeon = Plan.generate(arsenal)
			if testing or auto_run:
				print("Entering ",DEPTHS[depth-1]," with ",hp," HP")
			chamber()
			return
	if relic and feet.distance_to(relic.position)<1.9:
		hint = "E   •   "+dungeon[here].gift+"   /   "+price()
		if not affordable():
			hint += "   •   Not enough"
		elif requested:
			match dungeon[here].mode:
				"Blood Market": blood -= 3
				"Sacrifice": hp -= 2
				"Locked Vault": keys -= 1
			items.append(dungeon[here].gift)
			dungeon[here].gift = ""
			if items.count(items.back())==1:
				Flesh.mutate(artery,items.back())
			hint = items.back()+"   /   "+GIFTS_FPS[items.back()]
			hint_until = elapsed+2
			relic.queue_free()
			relic = null
			tone(730)
			remember()
	for d in DIRS:
		if world(d) in exits and feet.distance_to(world(d)*Vector3(10,0,6))<1.17:
			if depth==3 and dungeon[here+d].type==6 and seals==0:
				hint = "Defeat the Harrow before entering the heart"
				return
			entry = d
			here += d
			room = dungeon[here].type
			chamber()
			if testing and not verified:
				verified = true
				var before = checkpoint.duplicate(true)
				hp = 1
				resume_save()
				if before!=checkpoint or hp!=before.hp:
					get_tree().quit(2)
					return
				print("Checkpoint restored: ",here," ",items)
			return

func descend_prompt():
	for i in 18:
		var a = TAU*i/18
		var b = M.box(arena,"ff5342",cos(a)*1.48,0.08,sin(a)*1.48,0.15,0.13,0.38,1.8)
		b.rotation.y = -a
	var label = Label3D.new()
	label.text = "E   /   Descend to "+DEPTHS[depth]
	label.position.y = 1.35
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.pixel_size = 0.012
	arena.add_child(label)
