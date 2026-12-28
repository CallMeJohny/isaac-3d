extends "res://forest.gd"

const M = preload("models.gd")
const Gauntlet = preload("gauntlet.gd")
var flight
var gun:Gauntlet
var flash:OmniLight3D
var ui := CanvasLayer.new()
const Flesh = preload("flesh.gd")
var eye_ui = preload("eye_hud.gd").new()
var bolts := []
var wrist := 0.0
var trigger := false
var notice := Label.new()
var cross := Label.new()
var wash := ColorRect.new()
var kick := 0.0
var entry_delay := 0.0
var pitch := -0.07
var bob := 0.0
var auto_run := false
var photo := false
var ticks := 0
var loot_until := 0.0
const Vault = preload("vault.gd")
const Fiends = preload("fiends.gd")
const Relics = preload("relics.gd")
const Loot = preload("loot.gd")
const Enc = preload("encounters.gd")
const Impact = preload("impact.gd")
var body_scale := 1.0
var aura:Node3D
var burn := 0.0
var records_error := false
const Pulse = preload("pulse.gd")
const Ascension = preload("ascension.gd")
const DEPTHS = Enc.DEPTHS
var architecture
var dims = Vector3.ONE
var bounds := Vector3(10,0,6)
var effects
var ledger = preload("ledger.gd").new()
var settings = preload("preferences.gd").new()
var score = preload("score.gd").new()
var xp := 0
var altitude := 0.0
var lift := 0.0
var jump_queued := false
var idle := 0.0
var shield := false
var orbiting:Node3D
var clean := true
var last_step := 0.0
const BOSSES = Enc.LORDS
const NEW_KINDS = ["hound","priest","crusher","leech","widow","harrow","heart"]
var depth := 1
var next_depth := false
var hatch_delay := 0.0
var hatch_armed := false
var falling := 0.0
var selected := ""
var recharge := 0
var sun_time := 0.0
var stalls := {}
var features = preload("room_features.gd").new()
const ROOM_LIGHTS := {"Challenge Room":"ff8357","Library":"99eaff","Locked Vault":"d2a3ff","Secret Room":"83ffdb","Angel Room":"fff3cb","Devil Room":"ff794e","Sacrifice":"e79890","Gold Room":"ffd68d","Shop":"ffe5bd"}
const TITLES = ["Ossuary","Hall of Thorns","Slaughterhouse","Sunken Chapel","Ash Temple","Gallows"]
const Synergy = preload("synergy.gd")
const GIFTS_FPS = {
	"Book of Cinders":"Q   Loose a fan of nine piercing embers",
	"Tide Codex":"Q   Return up to eight shots and reflect for 3s",
	"Mercy Psalm":"Q   Become invulnerable for 3.5 seconds",
	"Hunter Folio":"Q   Slow exposed foes and fire a lance at each",
	"Prism Shell":"A first bounce fans out two smaller shards",
	"Spring Nail":"Rebound twice before a shot expires",
	"Kiln Brick":"Shots scorch nearby foes on striking terrain",
	"Briar Hook":"Shots bounce once and pierce after rebounding",
	"Bell Glass":"Bounce once, gaining speed and force on rebound",
	"Powder Keg":"Bomb blast radius expands to 4.65 m",
	"Iron Rain":"Bombs scatter a ring of twelve shots",
	"Quiet Fuse":"Bombs silence hostile shots beyond the blast",
	"Ice Mine":"Bombs chill foes in and around the blast",
	"Spore Charge":"Poison foes near bomb blasts for six seconds",
	"Backbite":"Fire an extra shot behind you",
	"Hollow Reed":"Every fourth volley adds two seeking flank darts",
	"Coil Clock":"Every fifth volley in combat hastens your skill",
	"Spindle":"Every third volley adds two orbiting shots",
	"Wax Spine":"Pierce an extra foe and briefly slow each hit",
	"Salt Scab":"Poison briefly. Hitting a poisoned foe deals splash damage",
	"Chill Wire":"Slow other foes within four metres of each hit",
	"Moth Wing":"Pierce once more and seek another target",
	"Viper Egg":"Shots poison foes already at half life or below",
	"Ash Tail":"A fallen foe sends a dart to the next living one",
	"Rime Bell":"Chill every third volley. Slowed foes burst on death",
	"Snare Pin":"Every fourth volley homes in on nearby foes",
	"Last Word":"At two HP or less shots pierce all targets",
	"Counterseal":"Using an active relic reflects shots for 2s",
	"Ruby Wake":"Take a hit to slow all exposed foes for 2s",
	"Panic Veil":"Reflect incoming shots for 1.5s after being hurt",
	"Second Heart":"Gain three full heart containers for this run",
	"Vital Sight":"Reveal health bars above visible enemies",
	"Mouse Tail":"Shrink by 22% for a smaller target and lower view",
	"Titan Root":"Grow by 22% and gain 30% base damage",
	"Wind Spur":"Move 18% faster and leap farther",
	"Ratchet":"Fire 30% faster, including cannon reloads",
	"Red Oath":"Add 35% of base damage to every shot",
	"Halo Shard":"Angel share +25 points when both doors are possible",
	"Black Seal":"Devil share +25 points when both doors are possible",
	"Ember Veil":"An aura burns foes within 3.5 m twice per second",
	"Pulse Pearl":"Shots pulse in size and hit harder at their peak",
	"Siege Core":"Huge explosive rounds. 6x damage, 5x reload time",
	"Glass Choir":"Every fourth volley fires two extra crystal shards",
	"Mercy Star":"Erase nearby hostile shots when you land a jump",
	"Vesper":"After a kill, freeze hostile shots for one second",
	"Mirror Seed":"Shots return from the wall for a weaker second hit",
	"Forked Tongue":"The first hit splits a shot into two smaller darts",
	"Grave Compass":"Ricochets seek the nearest exposed enemy",
	"Fossil Moon":"Every fifth volley circles you before flying out",
	"Split":"Fire two shots at 72% damage each",
	"Brimstone":"Scorch nearby enemies on impact",
	"Frost":"Slow targets and amplify the next hit",
	"Thorn":"Pierce up to three enemies",
	"Leech":"Recover one heart every 15 kills",
	"Echo":"Repeat every third pulse",
	"Clot":"Larger, slower shots deal more damage",
	"Bile":"Poison targets for two seconds",
	"Fang":"Increase shot damage by 25%",
	"Quicksilver":"Fire 25% faster",
	"Leadheart":"Gain two extra heart slots and fill them",
	"Tendon":"Move 20% faster",
	"Hollow Bone":"Jump higher",
	"Red Lens":"Projectiles travel 40% faster",
	"Needle":"Pierce one more enemy",
	"Adrenaline":"Fire faster at half health or less",
	"Deadeye":"Deal more damage beyond eight metres",
	"Hemlock":"Apply a lingering toxin",
	"Cinder":"Splash damage in a small radius",
	"Hoarfrost":"Chill and briefly hold targets",
	"Twins":"Two close shots at reduced damage",
	"Buckshot":"Add two wide shots at reduced damage",
	"Orbit":"A revolving shard damages nearby enemies",
	"Lodestone":"Shots bend toward vulnerable targets",
	"Ricochet":"Bounce once off a wall",
	"Chain":"Arc to a nearby enemy",
	"Shockwave":"Landing after a jump damages close enemies",
	"Glass Eye":"40% more damage at full health",
	"Blood Pact":"Trade one heart for 35% more damage",
	"Executioner":"Double damage to targets below 20% health",
	"Reservoir":"Each coin pickup is worth two",
	"Gilded Key":"Receive two keys",
	"Chalice":"Discount shop prices by two coins",
	"Mending":"Recover 1 HP when descending to a new floor",
	"Plague":"Death spreads poison within four metres",
	"Sinew":"Recover from hits with longer protection",
	"Lantern":"Reveal nearby threats and gain night light",
	"Spine":"Retaliate against nearby attackers",
	"Seraph Feather":"Block one hit now and recharge on each new floor",
	"Dawn Lance":"Every third volley adds a piercing beam shot",
	"Grace Thread":"Each kill restores one second of skill cooldown",
	"Ward Bell":"Using your skill reflects projectiles for one second",
	"Black Crown":"Taking a hit fires a ring of twelve shards",
	"Debt Chain":"Each coin held adds 3% base damage, up to 45%",
	"Hellmouth":"Every fourth volley adds a fan of five embers",
	"Ashen Horn":"Gain 30% of base damage per horn",
	"Soul Tithe":"Heal one heart every 8 kills per copy",
	"Sun Dial":"Q   Freeze enemies and their shots for 4 seconds",
	"Storm Bell":"Q   Clear hostile shots and strike all exposed enemies",
	"Mercy Urn":"Q   Restore two hearts",
	"Mint":"Gain two coins when you use an active relic",
	"Rose Quartz":"Heart pickups heal twice as much",
	"Aftershock":"Active relics also blast nearby enemies"
}
var arsenal := GIFTS_FPS.keys()
var menu = preload("crypt_menu.gd").new()
const V = preload("vessels.gd")
var story = preload("prologue.gd").new()
var history := []
var lab := false
var lab_enemy := ""
var lab_pocket := ""
var lab_depth := 1
var lab_items := []
var skill_left := 0.0
var reflect := 0.0
var still := 0.0
var dealt := 0.0
var taken := 0
var role := 0
var kills := 0
var volleys := 0
var echo := 0.0
const Plan = preload("layout.gd")
var omens = preload("omens.gd").new()
var passage = preload("passage.gd").new()
var map_ui = preload("atlas.gd").new()
var dungeon := {}
var coins := 0
var keys := 0
var bombs := 1
var spoils = preload("spoils.gd").new()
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
	cam.fov = settings.values.fov
	cam.near = 0.025
	add_child(eye_ui)
	add_child(map_ui)
	add_child(passage)
	map_ui.visible = false
	eye_ui.add_child(purse)
	purse.position = Vector2(26,84)
	purse.add_theme_color_override("font_color",Color("ffcc87"))
	purse.add_theme_constant_override("outline_size",6)
	add_child(ui)
	ui.add_child(preload("atmosphere.gd").vignette())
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
	add_child(score)
	add_child(ledger)
	add_child(story)
	settings.load_options(self)
	for label in [purse,notice,cross]:
		label.add_theme_font_override("font",preload("marrow_incised.ttf"))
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
	if data.role not in range(V.NAMES.size()) or data.room not in range(1,7) or data.hp not in range(1,65) or data.hp>data.get("cap",64):
		return {}
	if not data.items is Array or not data.order is Array or data.order.size()>GIFTS_FPS.size() or data.items.size() not in range(1,GIFTS_FPS.size()+11) or data.get("depth",1) not in range(1,DEPTHS.size()+1):
		return {}
	for item in data.items+data.order:
		if not GIFTS_FPS.has(item):
			return {}
	return data

func save():
	if lab or ((auto_run or photo) and not testing):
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

func start_story(index):
	if not ledger.available(V.NAMES[index]):
		return
	menu.visible = false
	story.start(0,begin.bind(index))

func start_lab(index,floor_num,enemy,gear,pocket=""):
	lab = true
	lab_depth = floor_num
	if enemy=="custodian":
		lab_depth = 10
	elif enemy=="Heart Gallery":
		lab_depth = 1
	elif floor_num==10 and enemy!="":
		lab_depth = 9
	lab_enemy = enemy
	lab_items = gear
	lab_pocket = pocket
	begin(index)
	if pocket in omens.GLYPHS:
		omens.pocket = pocket
		collect(pocket)
		refresh()
	for item in gear:
		if item not in items:
			receive(item)
	if enemy=="Heart Gallery":
		dungeon[here].erase("sigil")
		if is_instance_valid(omens.pickup):
			omens.pickup.queue_free()
			omens.pickup = null
		hp = maxi(1,cap-3)
		for i in vitality.HEARTS.size():
			spawn_loot(Vector3((i-2.5)*1.3,0,1),vitality.HEARTS[i])
		cam.position = Vector3(0,eye_height(),5.5)
		pitch = -.19
		cam.rotation = Vector3(pitch,0,0)
		hint = "Red    /    Double    /    Soul    /    Black    /    Golden    /    Eternal"
		hint_until = elapsed+5
		refresh()
		return
	if lab_depth==10:
		flight._intro(self)
		return
	if enemy in Plan.Formations.TITLES:
		here = dungeon.keys().filter(func(p):return dungeon[p].has("formation"))[0]
		var cell = dungeon[here]
		Plan.Formations.assign(cell,Plan.Formations.TITLES.find(enemy))
		room = cell.type
		chamber()
	elif enemy in Plan.LAB_ROOMS:
		var locate = func(p):return dungeon[p].mode==enemy
		if enemy in Plan.BONUS and not dungeon.keys().any(locate):
			Plan.annex(dungeon,enemy,158,GIFTS_FPS.keys())
		if enemy=="Secret Room":
			var host = dungeon.keys().filter(func(p):return dungeon[p].has("crack"))[0]
			Plan.expose(dungeon,host,items)
		if not dungeon.keys().any(locate):
			return
		here = dungeon.keys().filter(locate)[0]
		coins += 20
		bombs += 3
		room = dungeon[here].type
		keys += 1
		chamber()
	elif enemy in preload("switchboard.gd").TITLES:
		here = dungeon.keys().filter(func(p):return dungeon[p].has("pattern"))[0]
		dungeon[here].pattern = preload("switchboard.gd").TITLES.find(enemy)
		room = dungeon[here].type
		chamber()
	elif enemy!="":
		here = dungeon.keys().filter(func(p):return dungeon[p].type==6)[0]
		var cell = dungeon[here]
		cell.type = 6 if enemy in BOSSES else 2
		cell.mode = ""
		cell.lab_wave = [enemy]
		room = cell.type
		chamber()

func collect(title):
	history.append(title)
	ledger.add("found",title)

func toggle_stats():
	ledger.record.details = not ledger.record.details
	ledger.persist()
	eye_ui.canvas.queue_redraw()

var shrines = preload("shrines.gd").new()
var vitality = preload("vitality.gd").new()

func begin(index,data={}):
	shrines.restore(data)
	role = index
	skill_left = data.get("skill",0.0)
	dealt = data.get("dealt",0.0)
	taken = data.get("taken",0)
	history = data.get("history",data.get("items",[]).duplicate())
	if not data.has("history") and data.get("pocket","")!="":
		history.append(data.pocket)
	xp = data.get("xp",0)
	elapsed = data.get("seconds",0.0)
	if data.is_empty():
		ledger.add("runs")
	depth = data.get("depth",lab_depth if lab else 1)
	cap = data.get("cap",V.HP[role])
	hp = data.get("hp",cap)
	vitality.restore(self,data)
	kills = data.get("kills",0)
	volleys = data.get("volleys",0)
	room = data.get("room",1)
	items = data.get("items",[V.START[role]])
	shield = data.get("shield",false)
	arsenal = GIFTS_FPS.keys()
	for special in Plan.SPECIAL:
		arsenal.erase(special)
	arsenal.erase(items[0])
	arsenal = arsenal.filter(ledger.available)
	if lab:
		arsenal = arsenal.filter(func(item):return item not in lab_items)
	arsenal.shuffle()
	if data.size():
		arsenal = data.order
	else:
		collect(items[0])
	coins = data.get("coins",data.get("blood",0))
	selected = data.get("selected","")
	recharge = data.get("recharge",data.get("charges",{}).get(selected,0))
	keys = data.get("keys",0)
	bombs = data.get("bombs",1)
	here = data.get("here",Vector2i.ZERO)
	entry = data.get("entry",Vector2i.ZERO)
	if data.has("plan"):
		dungeon = data.plan
		Plan.upgrade(dungeon,arsenal,items)
		# Older runs could carry several actives. Store the others in the starting room.
		var home = dungeon[Vector2i.ZERO]
		for title in items.duplicate():
			if title in Plan.ACTIVE and title!=selected:
				items.erase(title)
				if not home.has("stock"):
					home.stock = []
				home.stock.append({title=title,cost=0,pos=Vector3(-3+6*home.stock.size(),0,0),remaining=data.charges[title]})
	else:
		dungeon = Plan.generate(arsenal,depth)
		for p in dungeon:
			if dungeon[p].gift in items:
				dungeon[p].gift = ""
	omens.pocket = ""
	omens.floor_start(self,data)
	room = dungeon[here].type
	if is_instance_valid(gun):
		gun.free()
	cam.fov = settings.values.fov
	gun = Gauntlet.new()
	gun.build(cam,role)
	idle = 0
	flash = OmniLight3D.new()
	gun.add_child(flash)
	flash.position = Vector3(0,21,-40)
	flash.omni_range = 7
	flash.light_color = Color("52deff")
	flash.light_energy = 0
	for item in items:
		if item in GIFTS_FPS and item not in Plan.ACTIVE:
			gun.attune(item)
	wash.color = Color(0.65,0,0,0)
	unpause()
	chamber()

func unpause():
	menu.visible = false
	map_ui.visible = depth!=10
	gun.visible = true
	ui.visible = true
	eye_ui.visible = true
	state = "play"
	if not auto_run and not photo and not testing:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func restart():
	if lab:
		start_lab(role,lab_depth,lab_enemy,lab_items,lab_pocket)
	else:
		begin(role)

func leave():
	if state=="pause" and not lab:
		ledger.persist()
		save()
		if save_error:
			menu.overlay("Save failed",true)
			return
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().reload_current_scene()

var challenge_door := {}
var barred := false

func update_doors(opened: bool, lobby := false):
	exits.clear()
	challenge_door = {}
	barred = false
	var icons := {}
	if not lobby:
		for d in DIRS:
			if Plan.connected(dungeon,here,here+d):
				exits.append(world(d))
				icons[world(d)] = Plan.icon(dungeon[here+d])
				if dungeon[here+d].mode=="Challenge Room":
					challenge_door = dungeon[here+d]
					barred = Plan.challenge_locked(challenge_door,vitality.total(self),cap)
					if challenge_door.get("guardians",false):
						icons[world(d)] = "duel"
					if barred:
						icons[world(d)] += "_hp"
				if Plan.needs_key(dungeon[here+d]):
					icons[world(d)] += "_lock"
	architecture.doors(exits,opened,icons)

func chamber(lobby=false):
	spoils = preload("spoils.gd").new()
	features = preload("room_features.gd").new()
	flight = null
	if arena:
		arena.free()
	loot_nodes.clear()
	stalls.clear()
	falling = 0.0
	hatch_armed = false
	sun_time = 0.0
	routing = false
	next_depth = false
	requested = false
	foes.clear()
	shots.clear()
	dash = 0
	still = 0
	reflect = 0
	trigger = false
	cooldown = 0.2
	echo = 0
	cells[here] = {blood=[]}
	arena = Node3D.new()
	add_child(arena)
	body_scale = size_factor()
	if depth==10 and not lobby:
		room = 6
		flight = preload("firmament.gd").new()
		arena.add_child(flight)
		flight.setup(self)
		return
	var style = Enc.STYLES[depth-1]
	var mode: String = "" if lobby else dungeon[here].mode
	var circuit:bool = not lobby and dungeon[here].has("pattern")
	var decorated := mode in ROOM_LIGHTS or circuit
	dims = Vector3.ONE if lobby else Plan.dimensions(dungeon[here])
	bounds = dims*Vector3(10,0,6)
	altitude = 0
	lift = 0
	jump_queued = false
	clean = true
	architecture = Arena.new()
	arena.add_child(architecture)
	preload("architecture.gd").new().build(self,lobby,decorated)
	bolts.clear()
	update_doors(false,lobby)
	if mode=="Angel Room":
		obstacles = []
		for x in [-2.48,2.48]:
			for z in [-2.48,2.48]:
				obstacles.append(Vector3(x,5.4,z))
		Ascension.shrine(arena)
	elif circuit or (style>=8 and not decorated):
		obstacles = []
	elif decorated:
		obstacles = []
		for x in [-6.65,6.65]:
			for z in [-3.35,3.35]:
				obstacles.append(Vector3(x,5.4,z))
	else:
		obstacles = Vault.build(architecture,room,style) if style<=5 else preload("depth_effects.gd").scenery(architecture,style)
	if not lobby and here!=Vector2i.ZERO and style<8 and not decorated and not dungeon[here].has("trial") and not dungeon[here].has("formation"):
		obstacles.append_array(Vault.barriers(architecture,room,mini(style,5),dungeon[here].get("variant",room)))
	for i in obstacles.size():
		var block:Vector3 = obstacles[i]
		var at:Vector3 = architecture.transform.basis*Vector3(block.x,0,block.z)
		at.y = block.y
		obstacles[i] = at
		if obstacles[i].y==0:
			obstacles[i].y = 6.0
	effects = preload("depth_effects.gd").new()
	arena.add_child(effects)
	effects.setup(0 if decorated or style>=8 else style)
	for x in [-6,0,6]:
		var lamp = OmniLight3D.new()
		architecture.add_child(lamp)
		lamp.position = Vector3(x,2.5,0)
		lamp.light_color = Color(["ffc794","cbd7ff","dda8a4","96deff","69cdcf","ff7326","ff345c","e491ff","c2fff6"][depth-1])
		if mode in ROOM_LIGHTS:
			lamp.light_color = Color(ROOM_LIGHTS[mode])
		lamp.omni_range = 7.8*architecture.scale.x
		lamp.light_energy = 2.85 if x==0 else 3.35
	cam.position = Vector3(0,eye_height(),bounds.z-1.6)
	pitch = -0.07
	cam.rotation = Vector3(pitch,0,0)
	unlocked = false
	relic = null
	guard = 1.25
	entry_delay = 0.55
	kick = 0.0
	bob = 0.0
	if lobby:
		return
	if entry:
		cam.position = -world(entry)*(bounds-Vector3(1.7,0,1.7))+Vector3.UP*eye_height()
		cam.rotation.y = atan2(-entry.x,-entry.y)
	equip_passives()
	var cell = dungeon[here]
	if here==Vector2i.ZERO:
		cell.done = true
		cell.start = true
	if cell.mode!="":
		if mode=="Challenge Room":
			cell.done = cell.stage in [0,4]
		elif not cell.get("challenge",0):
			cell.done = true
		if mode=="Devil Room":
			shrines.first_skipped = false
			preload("infernal.gd").shrine(arena)
		elif mode not in ["Angel Room","Library","Challenge Room"]:
			preload("sanctum.gd").build(arena,cell.mode,cell.altar)
	spoils.decorate(self,cell)
	omens.enter(architecture.get_child(0).environment)
	features.setup(self,cell)
	var wave = [] if cell.done or features.puzzle else Enc.wave(depth,room,cell.get("variant",room))
	if lab and cell.has("lab_wave") and not cell.done:
		wave = cell.lab_wave
	if mode=="Challenge Room" and not cell.done:
		wave = spoils.wave(self,cell)
		for drop in cell.drops:
			spawn_loot(drop[0],drop[1],false)
	spawn_wave(wave)
	map_ui.discover(dungeon,here)
	score.enter_room(depth,mode,room==6 and not cell.done,mode=="Challenge Room" and not cell.done,circuit)
	if cell.done:
		open_gates(true)
		refresh()
	remember()
	hint = DEPTHS[depth-1]+"    •    M   Map" if here==Vector2i.ZERO else (cell.mode if cell.mode else TITLES[room-1])
	if cell.has("formation"):
		hint = Plan.Formations.TITLES[cell.formation]
	if mode=="Challenge Room":
		if cell.stage==0:
			hint = "Claim the prize   /   Two guardians" if cell.get("guardians",false) else "Take a relic or open a chest   /   Three waves"
		elif not cell.done:
			spoils.wave_hint(self,cell)
	if depth>=8 and not cell.done and room==6:
		hint = "The Synapse   /   Leave the marked memories" if depth==8 else "My reflection   /   "+V.NAMES[role]
	if features.board and not cell.done:
		hint = features.board.TITLES[cell.pattern]
	hint_until = elapsed+3.0
	refresh()

func spawn_wave(wave):
	var spawn_blocks = obstacles.duplicate()
	for hazard in features.hazards:
		spawn_blocks.append_array(hazard.get("cells",[hazard.pos]))
	var challenge = dungeon[here].mode=="Challenge Room"
	var anchors := []
	if dungeon[here].has("formation") and room!=6:
		anchors = Plan.Formations.formation(dungeon[here],dims)
	for i in wave.size():
		if challenge and i in dungeon[here].get("defeated",[]):
			continue
		var kind = wave[i]
		ledger.encounter(kind)
		var pos = Vector3([0,-2.5,2.5,7,-7,0,-8][i],0,[-3,-2,-3,0,0,0,-4][i])*dims
		if not anchors.is_empty():
			pos = anchors[i]
		var n = Enc.build(kind,role)
		preload("carapace.gd").dress(n,kind)
		arena.add_child(n)
		preload("atmosphere.gd").shadow(n,Enc.radius(kind))
		n.position = Enc.spawn_position(pos,cam.position,dims,spawn_blocks,foes,kind,architecture.scale.x,features.barriers)
		var life = [9,12,15,18,21,24,28,32,36][depth-1] * (1.1 if room==3 else 1.0)
		if kind in BOSSES:
			life = [145,210,270,330,400,480,570,670,780][depth-1]
		elif kind in ["sentry","kiln","marrow","guard"]:
			life *= 1.45
		if challenge and kind in BOSSES:
			life = [145,210,270,330,400,480,570][BOSSES.find(kind)]*0.68
		foes.append({node=n,k=kind,hp=life,max_hp=life,warned=false,vulnerable=kind not in ["sentry","burrower"],r=Enc.radius(kind),timer=randf_range(1.4,3.4),slow=0.0,poison=0.0,heading=Vector3.ZERO})
		if challenge:
			foes.back().wave_slot = i
		spoils.carrier(self,foes.back(),i)

func remember():
	ledger.add("depth",depth)
	ledger.persist()
	checkpoint = {depth=depth,cap=cap,seconds=elapsed,xp=xp,role=role,room=room,items=items.duplicate(),order=arsenal.duplicate(),hp=hp,kills=kills,volleys=volleys,here=here,entry=entry,coins=coins,keys=keys,plan=dungeon.duplicate(true)}
	checkpoint.bombs = bombs
	checkpoint.dealt = dealt
	checkpoint.taken = taken
	checkpoint.history = history.duplicate()
	checkpoint.skill = skill_left
	checkpoint.pocket = omens.pocket
	checkpoint.curse = omens.curse
	checkpoint.selected = selected
	checkpoint.recharge = recharge
	checkpoint.shield = shield
	checkpoint.shrines = shrines.snapshot()
	checkpoint.vitality = vitality.snapshot(self)
	save()

func size_factor() -> float:
	return 1.0+0.22*(int("Titan Root" in items)-int("Mouse Tail" in items))

func eye_height() -> float:
	return 1.52*body_scale

func move_speed() -> float:
	return V.SPEED[role]*(1.2 if "Tendon" in items else 1.0)*(1.18 if "Wind Spur" in items else 1.0)

func wall_limit(pos:Vector3,r:float,height=0.0):
	# Solid corner bays extend up to the ceiling.
	for box in features.barriers:
		var near = pos.clamp(box.position,box.end)
		var away = (pos-near)*Vector3(1,0,1)
		if away.is_zero_approx():
			# Eject inward after a teleport or a push through the inside corner.
			var dx = signf(box.get_center().x)*(box.size.x*.5+r)+pos.x-box.get_center().x
			var dz = signf(box.get_center().z)*(box.size.z*.5+r)+pos.z-box.get_center().z
			if absf(dx)<absf(dz):
				pos.x -= dx
			else:
				pos.z -= dz
		elif away.length_squared()<r*r:
			pos += away.normalized()*(r-away.length())
	for o in obstacles:
		if height>=o.y-0.03:
			continue
		var offset = Vector3(pos.x-o.x,0,pos.z-o.z)
		var radius = (0.85 if features.solids.has(o) else architecture.scale.x*0.77)+r
		if offset.length()<radius:
			pos = Vector3(o.x,pos.y,o.z)+(offset.normalized() if offset else Vector3.RIGHT)*radius
	return pos

func body_clearance(e) -> float:
	return maxf(e.r + 0.45*body_scale, 1.35 if e.k=="ram" else 0.0)

func keep_view_clear(e, feet: Vector3):
	var n = e.node
	var offset: Vector3 = n.position - feet
	offset.y = 0
	var gap := body_clearance(e)
	if offset.length_squared() >= gap*gap:
		return
	# Slide around the player when a wall blocks a direct push.
	var away := offset.normalized() if offset else Vector3.FORWARD.rotated(Vector3.UP,cam.rotation.y)
	var limit := bounds - Vector3(0.8,0,0.8)
	for step in [0,1,-1,2,-2,3,-3,4, -4,5,-5,6,-6,7,-7,8]:
		var p := feet + away.rotated(Vector3.UP,step*PI/8)*gap
		if absf(p.x)<=limit.x and absf(p.z)<=limit.z and p.is_equal_approx(wall_limit(p,0.5)):
			p.y = n.position.y
			n.position = p
			return

func refresh():
	var boss_life := 0.0
	var boss_title := ""
	for e in foes:
		if e.k in BOSSES:
			boss_life = float(e.hp)/e.max_hp
			boss_title = Enc.NAMES[BOSSES.find(e.k)]+("   II" if boss_life<=0.5 else "")
	var count = 0
	seals = 0
	for p in dungeon:
		if dungeon[p].done:
			count += 1
			if dungeon[p].type==6:
				seals += 1
	if flight:
		map_ui.visible = false
		boss_title = "THE LAST CUSTODIAN    /    "+["I","II","III"][flight.phase-1]
	else:
		map_ui.show_plan(cam.rotation.y,state=="map")
	purse.text = ("LAB    /    " if lab else "")+"%s\nCoins  %d    Keys  %d    B  %d" % [DEPTHS[depth-1],coins,keys,bombs]
	if selected!="":
		var remaining = recharge
		var status := "Ready"
		if remaining:
			status = "1 fight" if remaining==1 else "%d fights" % remaining
		if selected=="Sun Dial" and sun_time>0:
			status = "%.1f s" % sun_time
		purse.text += "\nQ   "+selected+"   "+status
	if shield:
		purse.text += "\nSeraph ward ready"
	eye_ui.live(power(),rate(),elapsed,xp,altitude<0.03)
	eye_ui.update_stats(hp,cap,count,dungeon.size(),1.0,boss_title,boss_life,items)
	notice.text = hint
	if save_error or records_error:
		notice.text = ("Checkpoint not saved" if save_error else "Records not saved")+"   /   "+hint

func _input(e):
	if state=="story":
		if e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_ESCAPE,KEY_SPACE,KEY_ENTER]:
			story.skip()
			get_viewport().set_input_as_handled()
		return
	if state=="ledger":
		if e is InputEventKey and e.pressed and not e.echo:
			if e.keycode in [KEY_ESCAPE,KEY_TAB]:
				ledger.toggle()
			else:
				ledger.key_input(e.keycode)
			get_viewport().set_input_as_handled()
		return
	if passage.active() or falling>0 or features.fall_time>0:
		return
	if flight and state=="play":
		if flight.cinematic():
			if e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_SPACE,KEY_ENTER,KEY_ESCAPE]:
				flight.skip(self)
			return
		if e is InputEventKey and e.pressed and e.physical_keycode in [KEY_M,KEY_B,KEY_SPACE]:
			if e.physical_keycode==KEY_B and not e.echo:
				flight.bomb(self)
			return
	if state=="play" and e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_RIGHT:
		V.activate(self)
	if e is InputEventKey and e.pressed and not e.echo:
		if state=="menu" and e.keycode==KEY_F9:
			menu.open_lab()
			return
		if state in ["select","lab_setup"] and e.keycode==KEY_ESCAPE:
			if lab:
				leave()
			else:
				menu.home()
			return
		if state=="play" and e.keycode==KEY_I:
			toggle_stats()
			return
		if state=="audio":
			if e.keycode==KEY_ESCAPE:
				menu.close_audio()
				get_viewport().set_input_as_handled()
			return
		if state=="play" and e.physical_keycode==KEY_B:
			spoils.plant(self)
			return
		if state=="play" and e.physical_keycode==KEY_F:
			omens.use(self)
			return
		if state=="play" and e.physical_keycode==KEY_Q:
			use_active()
			return
		if e.keycode==KEY_TAB:
			if state in ["menu","play","pause","end"]:
				ledger.toggle()
				get_viewport().set_input_as_handled()
			return
		if e.keycode==KEY_F8:
			score.toggle_music()
			hint = "Music on" if score.levels.Music else "Music off"
			hint_until = elapsed+2
		if e.keycode==KEY_SPACE and state=="play" and lift==0:
			jump_queued = true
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
		var factor = settings.values.look*0.000025
		cam.rotation.y -= e.relative.x*factor
		pitch = clampf(pitch-e.relative.y*factor*(-1 if settings.values.invert else 1),-1.37,1.37)

func tone(freq):
	if DisplayServer.get_name()!="headless":
		super.tone(freq)

func power():
	# Add damage bonuses before distributing them across a volley.
	var bonus := minf(0.30,0.015*(items.size()-1))
	bonus += 0.30*items.count("Ashen Horn")
	if "Debt Chain" in items:
		bonus += 0.03*mini(15,coins)
	if "Clot" in items:
		bonus += 0.55
	if "Fang" in items:
		bonus += 0.25
	if "Blood Pact" in items:
		bonus += 0.35
	if "Glass Eye" in items and hp==cap:
		bonus += 0.4
	bonus += 0.35*int("Red Oath" in items)+0.30*int("Titan Root" in items)
	var amount = V.POWER[role]*(1+bonus)*(6.0 if "Siege Core" in items else 1.0)
	return amount*volley_scale()

func volley_scale():
	return (0.72 if "Split" in items else 1.0)*(0.72 if "Twins" in items else 1.0)*(0.64 if "Buckshot" in items else 1.0)

func rate():
	var fire_rate = (1.30 if "Ratchet" in items else 1.0)/(5.0 if "Siege Core" in items else 1.0)
	return fire_rate*(1.25 if "Quicksilver" in items else 1.0)*(1.35 if "Adrenaline" in items and hp*2<=cap else 1.0)/V.DELAY[role]

func equip_passives():
	body_scale = size_factor()
	cam.position.y = eye_height()+altitude
	if "Ember Veil" in items and not is_instance_valid(aura):
		burn = 0.0
		aura = M.pivot(arena,0,0,0)
		preload("sanctum.gd")._ring(aura,0.07,3.5,0.028,"ff8435",0.86)
		for j in 18:
			var a = j*TAU/18
			M.part(aura,"ff9746",3.46*cos(a),0.12,3.46*sin(a),0.034,0.12,0.034,1.1,true)
	if "Lantern" in items and not gun.has_node("Beacon"):
		var beacon = OmniLight3D.new()
		beacon.name = "Beacon"
		gun.add_child(beacon)
		beacon.light_color = Color("ffc787")
		beacon.omni_range = 12
		beacon.light_energy = 2.4
	if "Orbit" in items and not is_instance_valid(orbiting):
		orbiting = M.part(arena,"fd9640",0,1,0,0.14,0.43,0.14,1.3,true)

func wound(enemy,amount):
	dealt += clampf(amount,0,maxf(0,enemy.hp))
	enemy.hp -= amount

func burst(pos,radius,damage):
	for f in foes:
		var center:Vector3 = f.node.position+(Vector3.UP*f.r if flight else Vector3.ZERO)
		if f.vulnerable and center.distance_to(pos)<radius+(f.r if flight else 0):
			wound(f,damage)
			spark(center,Color.ORANGE,0.45)

func use_active():
	if selected=="" or recharge>0:
		return
	match selected:
		"Sun Dial":
			if foes.is_empty():
				return
			sun_time = 4.0
			for e in foes:
				spark(e.node.position+Vector3.UP,Color.SKY_BLUE,0.8)
		"Storm Bell":
			if foes.is_empty() and shots.is_empty():
				return
			for s in shots:
				s.node.queue_free()
			shots.clear()
			for e in foes:
				if e.vulnerable:
					wound(e,8+depth*2)
					spark(e.node.position+Vector3.UP,Color.GOLD,1.3)
		"Mercy Urn":
			if hp>=cap:
				return
			hp = mini(cap,hp+2)
		_:
			if not Synergy.cast(self):
				return
	if "Counterseal" in items:
		reflect = maxf(reflect,2.0)
	if "Mint" in items:
		coins += 2
	if "Aftershock" in items:
		burst(cam.position,6,14)
	recharge = Plan.ACTIVE[selected]
	score.effect("active")
	hint = selected+"   •   "+GIFTS_FPS[selected].trim_prefix("Q   ")
	hint_until = elapsed+2
	if unlocked:
		remember()

func hit(amount):
	if guard>0 or amount<=0 or hp<=0:
		return
	if shield:
		shield = false
		guard = 1.2
		score.effect("shield")
		hint = "Seraph Feather absorbed the hit"
		hint_until = elapsed+2
		return
	taken += mini(vitality.total(self),amount)
	var wounds: int = vitality.absorb(self,amount)
	if wounds>0:
		shrines.damage(room==6 and not unlocked)
		hp -= wounds
	guard = 1.2 if "Sinew" in items else 0.73
	wash.color.a = 0.0042*settings.values.flash
	score.effect("hurt")
	if "Panic Veil" in items:
		reflect = maxf(reflect,1.5)
	if "Ruby Wake" in items:
		for e in foes:
			if e.vulnerable:
				e.slow = maxf(e.slow,2.0)
				spark(e.node.position,Color.CRIMSON,0.65)
	if "Black Crown" in items and hp>0:
		for j in 12:
			launch(cam.position,Vector3.FORWARD.rotated(Vector3.UP,j*TAU/12)*19,0.82,{"child":true})
	if "Spine" in items:
		burst(cam.position,4.5,9)

func tick_weapon(dt,move):
	if cooldown<=0.10 and (Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or ((auto_run or photo) and foes.size())):
		trigger = true
	wrist = move_toward(wrist,1.0 if trigger or kick>0.5 else 0.0,dt*10)
	idle = 0 if trigger or kick>0.1 or move else idle+dt
	var grip = clampf(minf(idle-3.6,5.6-idle)*2.5,0,1)
	if idle>10:
		idle = 0
	gun.pose(elapsed,bob,wrist,kick,smoothstep(0,1,grip),cam.fov,settings.values.flash*0.01)
	if trigger and wrist>=1 and cooldown<=0:
		trigger = false
		blast()
	if echo>0:
		echo -= dt
		if echo<=0:
			blast(true)
	advance_bolts(dt)

func blast(repeat=false):
	if not repeat:
		cooldown = 1.0/rate()
		volleys += 1
		Synergy.volley(self)
		if "Dawn Lance" in items and volleys%3==0:
			special_shot(0,1.48,{"lance":true})
		if "Hellmouth" in items and volleys%4==0:
			for i in range(-2,3):
				special_shot(i*0.17,0.56,{"child":true})
		if "Echo" in items and volleys%3==0:
			echo = 0.095
	kick = 1
	score.effect("shot")
	var forward = -cam.basis.z
	var angles = [-1,1] if "Split" in items else [0]
	if "Twins" in items:
		var old = angles.duplicate()
		angles.clear()
		for angle in old:
			angles.append_array([angle-0.45,angle+0.45])
	if "Buckshot" in items:
		angles.append_array([-4,4])
	if "Glass Choir" in items and volleys%4==0:
		angles.append_array([-2.2,2.2])
	for a in angles:
		var start = gun.focus.global_position+cam.basis.x*a*0.007
		var goal = cam.position+forward*10.0+cam.basis.x*a*0.28
		var velocity = start.direction_to(goal)*(19 if "Clot" in items else 26)*(1.4 if "Red Lens" in items else 1.0)
		var shot = launch(start,velocity,1.0,{})
		if "Snare Pin" in items and volleys%4==0:
			shot.seek = true
		if "Rime Bell" in items and volleys%3==0:
			shot.chill = true
		if "Fossil Moon" in items and volleys%5==0:
			shot.orbit = 0.48
			shot.phase = float(a)

func special_shot(angle,multiplier,flags):
	var start = gun.focus.global_position
	var aim = start.direction_to(cam.position-cam.basis.z*10).rotated(cam.basis.y if flight else Vector3.UP,angle)
	launch(start,aim*32,multiplier,flags)
	kick = 1

func launch(start,velocity,multiplier,flags):
	var n = Pulse.projectile(arena,start,items)
	n.look_at(start+velocity,Vector3.RIGHT if absf(velocity.normalized().y)>0.99 else Vector3.UP)
	var cannon = "Siege Core" in items
	if flight:
		velocity *= Synergy.FLIGHT_SPEED
		n.scale *= 2.3
	if cannon:
		velocity *= 0.65
	if "Clot" in items or flags.get("lance",false):
		n.scale *= 1.65
	if flags.get("child",false):
		n.scale *= 0.68
	var bank = "Ricochet" in items or "Grave Compass" in items or "Prism Shell" in items or "Briar Hook" in items or "Bell Glass" in items
	var shot = {node=n,v=velocity,targets=[],bounce=bank or "Spring Nail" in items,extra_bank="Spring Nail" in items,
		origin=start,life=4.0,mult=multiplier,cannon=cannon or flags.get("sky_bomb",false),base_scale=n.scale.x}
	shot.merge(flags)
	bolts.append(shot)
	return shot

func track(shot,threshold,turn):
	var best = INF
	var dir = shot.v.normalized()
	var pos = shot.node.position
	for f in foes:
		if f.hp<=0 or not f.vulnerable or f.node in shot.targets:
			continue
		var delta = f.node.position+Vector3.UP*f.r-pos
		if delta.normalized().dot(shot.v.normalized())>threshold and delta.length_squared()<best:
			best = delta.length_squared()
			dir = delta.normalized()
	if best<INF:
		shot.v = shot.v.lerp(dir*shot.v.length(),turn)
		if shot.v.is_zero_approx():
			shot.v = dir*22
		if not shot.v.is_zero_approx():
			shot.node.look_at(pos+shot.v,Vector3.RIGHT if absf(shot.v.normalized().y)>0.99 else Vector3.UP)

func advance_bolts(dt):
	for e in foes:
		e.slow -= dt
		if e.poison>0:
			if e.vulnerable:
				wound(e,dt*(4.0 if "Hemlock" in items else 2.5))
			e.poison -= dt
	for shot in bolts.duplicate():
		var n = shot.node
		var prev = n.position
		shot.life -= dt
		if shot.get("orbit",0)>0:
			shot.orbit -= dt
			var a = shot.phase+shot.orbit*TAU/0.48
			n.position = cam.position+Vector3.RIGHT.rotated(Vector3.UP,a)*1.25-Vector3.UP*0.3
			if shot.orbit<=0:
				shot.v = n.position.direction_to(cam.position-cam.basis.z*9)*(87 if flight else 26)
				n.look_at(n.position+shot.v)
			continue
		if shot.get("seek",false):
			track(shot,-0.2,minf(1,dt*15))
		elif "Lodestone" in items:
			track(shot,0.79,minf(1,dt*9))
		var swell = 1.0
		if "Pulse Pearl" in items:
			swell = 1.45+0.65*sin(shot.life*22.0)
		var size = shot.get("base_scale",1.0)*swell
		if shot.get("cannon",false):
			size = minf(size,2.25)
		n.scale = Vector3.ONE*size
		shot.radius = (0.36 if shot.get("cannon",false) else 0.12)*size
		var step = shot.v*dt
		var hit_info = Impact.trace(self,prev,step,shot.radius,true)
		var blocked = false
		var p = prev+step
		var hits = []
		for e in foes:
			if not e.vulnerable or e.node in shot.targets or e.hp<=0:
				continue
			var center = e.node.position+Vector3.UP*e.r
			var t_hit = Impact.sphere(prev,step,center,e.r+shot.radius)
			if t_hit<=1 and t_hit<hit_info.t:
				hits.append([t_hit,e])
		hits.sort_custom(func(a,b):return a[0]<b[0])
		for contact in hits:
			var e = contact[1]
			p = prev+step*contact[0]
			shot.targets.append(e.node)
			var pierce = (3 if "Thorn" in items else 1)+int("Needle" in items)+int("Wax Spine" in items)+int("Moth Wing" in items)
			blocked = shot.targets.size()>=pierce
			if shot.get("lance",false) or ("Last Word" in items and hp<=2):
				blocked = false
			var damage = power()*shot.get("mult",1.0)*(1.0+0.27*(swell-1.0))
			if shot.get("sky_bomb",false):
				blocked = true
				damage += 38
			if "Forked Tongue" in items and not shot.get("child",false) and not shot.get("forked",false):
				shot.forked = true
				for sign_x in [-1,1]:
					var dart = Synergy.fragment(self,shot,p,shot.v.rotated(Vector3.UP,sign_x*0.39),0.45)
					if "Chain" in items:
						track(dart,-0.25,1.0)
			if "Executioner" in items and e.hp<0.2*e.max_hp:
				damage *= 2
			if "Deadeye" in items and p.distance_to(shot.origin)>8:
				damage *= 1.65
			Synergy.contact(self,e,shot,p,damage)
			if "Hoarfrost" in items:
				e.slow = maxf(e.slow,2.0)
			if "Chain" in items:
				for f in foes:
					if f!=e and f.vulnerable and f.node.position.distance_to(p)<5:
						wound(f,damage*0.65)
						if e.slow>0:
							f.slow = maxf(f.slow,e.slow*0.75)
						var arc = Node3D.new()
						arena.add_child(arc)
						Flesh.link(arc,p,f.node.position+Vector3.UP*f.r,0.035,"8bfaff")
						arc.create_tween().tween_callback(arc.queue_free).set_delay(0.1)
						break
			if "Cinder" in items:
				burst(p,2.7,1.8*volley_scale())
			score.effect("impact")
			if "Frost" in items:
				if e.slow>0:
					damage *= 1.35
				e.slow = maxf(e.slow,1.4)
			if "Bile" in items or "Hemlock" in items:
				e.poison = maxf(e.poison,(2 if "Bile" in items else 0)+(3 if "Hemlock" in items else 0))
				spark(e.node.position,Color.GREEN_YELLOW,0.5)
			wound(e,damage)
			if e.k in ["moth","wasp","beetle","slug","warden"]:
				Flesh.wound(arena,e,false)
			cross.text = "×"
			if flight:
				Impact.flash(self,p,-shot.v.normalized(),"ffdf95")
			for j in (0 if flight else 2):
				var drop_node = M.part(arena,"99051a",p.x,p.y,p.z,0.06,0.1,0.05)
				var dest = p+shot.v*randf_range(0.02,0.25)+Vector3(randf_range(-0.9,0.9),randf_range(-0.6,1.3),randf_range(-0.7,0.7))
				var wall = abs(dest.x)>(bounds.x-0.09) or abs(dest.z)>(bounds.z-0.09)
				dest = dest.clamp(Vector3(-(bounds.x-0.09),0.08,-(bounds.z-0.09)),Vector3((bounds.x-0.09),4,(bounds.z-0.09)))
				var t = drop_node.create_tween()
				t.tween_property(drop_node,"position",dest,0.14)
				if wall:
					t.tween_property(drop_node,"scale",Vector3(0.16,0.34,0.16),0.2)
				else:
					t.tween_property(drop_node,"position:y",0.028,0.23)
				t.tween_property(drop_node,"scale",Vector3.ZERO,0.42)
				t.tween_callback(drop_node.queue_free)
			if "Brimstone" in items:
				spark(e.node.position,Color.CYAN,1.05)
				for other in foes:
					if other.vulnerable and other!=e and other.node.position.distance_to(e.node.position)<3.8:
						wound(other,2*volley_scale())
						spark(other.node.position,Color.SKY_BLUE,0.7)
			if blocked:
				break
		if not blocked:
			n.position = hit_info.point
			if hit_info.kind!="":
				p = hit_info.point
				blocked = Impact.resolve(self,shot,hit_info)
		if blocked and shot.get("sky_bomb",false):
			Synergy.detonate(self,p)
		if blocked and shot.get("cannon",false):
			burst(p,2.65,power()*0.22*shot.mult)
			spark(p,Color.SKY_BLUE,1.95)
			score.effect("stone")
		if blocked or shot.life<=0:
			n.queue_free()
			bolts.erase(shot)
	for e in foes.duplicate():
		if e.hp<=0:
			if e.has("wave_slot"):
				var cell = dungeon[here]
				if not cell.has("defeated"):
					cell.defeated = []
				cell.defeated.append(e.wave_slot)
			kills += 1
			Synergy.death(self,e)
			var award = depth*(100 if e.k in BOSSES else 10)
			xp += award
			ledger.encounter(e.k,true)
			if "Grace Thread" in items:
				skill_left = maxf(0.0,skill_left-1.0)
			if "Vesper" in items:
				still = 1.0
			ledger.add("xp",award)
			if e.k in BOSSES:
				ledger.add("bosses")
				if e.k=="synapse":
					ledger.add("synapses")
				elif e.k=="reflection":
					ledger.add("reflections")
			if "Plague" in items:
				for f in foes:
					if f.node.position.distance_to(e.node.position)<4:
						f.poison = maxf(f.poison,3)
			if e.get("cargo","")=="Bomb":
				burst(e.node.position,3.8,7.0+depth)
				spark(e.node.position+Vector3.UP*0.5,Color("ff903e"),2.4)
			if e.get("yields",false):
				spawn_loot(e.node.position*Vector3(1,0,1),e.cargo)
			if "Leech" in items and kills%15==0:
				hp = mini(cap,hp+1)
			if kills%8==0:
				hp = mini(cap,hp+items.count("Soul Tithe"))
			if e.k in ["moth","wasp","beetle","slug","warden"]:
				Flesh.wound(arena,e,true)
			var p = e.node.position
			if e.k=="custodian":
				flight.release(self,e)
			if e.k=="reflection":
				spark(p+Vector3.UP,Color("98fff6"),3.5)
			for i in (0 if e.k in ["reflection","custodian"] else (3 if e.k in BOSSES else 1)):
				var bit = M.part(arena,"8b101b" if i%4 else "ca9b80",p.x,p.y+0.7,p.z,0.14,0.09,0.11)
				var dest = Vector3(p.x+randf_range(-2,2),0.07,p.z+randf_range(-2,2))
				var t = bit.create_tween()
				t.tween_property(bit,"position",dest.lerp(bit.position,0.5)+Vector3.UP*randf_range(0,2),0.17)
				t.tween_property(bit,"position",dest,0.35).set_trans(Tween.TRANS_QUAD)
				t.tween_property(bit,"scale",Vector3.ZERO,0.55)
				t.tween_callback(bit.queue_free)
			if e.k!="custodian":
				e.node.queue_free()
			foes.erase(e)
			score.effect("boss" if e.k in BOSSES else ("shriek" if e.k in ["wasp","moth"] else "death"))

func is_blocked(p,mine:=false):
	for box in features.barriers:
		if box.has_point(p):
			return true
	for o in obstacles:
		var radius = 0.85 if features.solids.has(o) else architecture.scale.x*0.68
		if p.y<o.y and Vector2(o.x-p.x,o.z-p.z).length()<radius:
			if mine and features.rocks.has(o):
				features.strike(self,o)
			return true
	return false

func finish(text):
	if flight:
		flight.visible = false
	features.fall_time = 0.0
	trigger = false
	if hp>0:
		ledger.add("wins")
	ledger.persist()
	map_ui.visible = false
	state = "end"
	score.change_track(score.MENU)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	hint = text+"     /     R New run"
	refresh()
	if not auto_run and not photo:
		checkpoint = {}
		save()
		if lab or testing:
			menu.results(text)
		else:
			story.start(1 if hp>0 else 2,show_results.bind(text))
	if auto_run:
		print(hint, "  HP ",hp,"  ",items)
		set_physics_process(false)
		await get_tree().create_timer(0.35).timeout
		get_tree().quit(0 if hp>0 and seals==1 else 1)

func show_results(title):
	state = "end"
	menu.results(title)

func _physics_process(dt):
	if auto_run or photo:
		state = "play"
		hint = ""
	if state!="play":
		return
	if passage.active():
		passage.advance(dt)
		return
	if features.fall_time>0:
		features.recover(self,dt)
		return
	if falling>0:
		falling += dt
		cam.position.x = move_toward(cam.position.x,0,dt*3.0)
		cam.position.z = move_toward(cam.position.z,0,dt*3.0)
		cam.position.y = eye_height()-6.5*falling*falling
		cam.rotation.x = lerpf(cam.rotation.x,-1.35,minf(1,dt*10))
		wash.color = Color(0.02,0.01,0.03,smoothstep(0.22,0.48,falling))
		if falling>=0.55:
			passage.descend()
		return
	skill_left = maxf(0,skill_left-dt)
	reflect = maxf(0,reflect-dt)
	still = maxf(0,still-dt)
	omens.tick(self,dt)
	sun_time = maxf(0,sun_time-dt)
	hatch_delay = maxf(0,hatch_delay-dt)
	if elapsed>hint_until and not unlocked:
		hint = ""
	ticks += 1
	elapsed += dt
	guard -= dt
	dash -= dt
	cooldown -= dt
	kick = maxf(0,kick-dt*6)
	flash.light_energy = kick*0.016*settings.values.flash
	wash.color.a = maxf(0,wash.color.a-dt*0.9)
	if kick<0.25:
		cross.text = "·"
	if flight:
		flight.step(self,dt)
		return
	var move = Vector3(axis(KEY_D,KEY_A),0,axis(KEY_S,KEY_W)).normalized().rotated(Vector3.UP,cam.rotation.y)
	if auto_run or photo:
		move = Vector3.ZERO
		if foes.size():
			var target = foes[0]
			for f in foes:
				if f.vulnerable and (not target.vulnerable or f.node.position.distance_to(cam.position)<target.node.position.distance_to(cam.position)):
					target = f
			cam.look_at(target.node.position+Vector3.UP*target.r)
			pitch = cam.rotation.x
			if not photo:
				move = cam.basis.x*sin(elapsed*2.7)
				if target.node.position.distance_to(cam.position)>4.5:
					move -= cam.basis.z
				move.y = 0
				move = move.normalized()
				jump_queued = altitude==0 and ticks%70==0
		else:
			var goal = Vector3.ZERO
			if not features.plates.is_empty():
				goal = features.demo_target(self)
			elif next_depth:
				goal = Vector3.ZERO if hatch_armed else Vector3.RIGHT*2
			elif elapsed<loot_until and loot_nodes.any(can_collect):
				goal = loot_nodes.filter(can_collect)[0].position
			elif stalls.keys().any(auto_buy):
				goal = stalls[stalls.keys().filter(auto_buy)[0]].position
			elif relic and affordable() and not dungeon[here].get("swapped",false):
				goal = relic.position
			else:
				if Vector2(cam.position.x,cam.position.z).length()<0.4:
					routing = true
				if routing:
					goal = world(Plan.route(dungeon,here,keys,vitality.total(self),cap))*bounds
			requested = true
			if dungeon[here].has("formation") or dungeon[here].mode=="Challenge Room":
				goal = preload("pursuit.gd").waypoint(self,goal)
			move = Vector3(goal.x-cam.position.x,0,goal.z-cam.position.z).normalized()
			if (dungeon[here].mode in ROOM_LIGHTS or (unlocked and not features.solids.is_empty())) and altitude==0 and ticks%60==0:
				jump_queued = true
	bob += move.length()*dt*11
	var speed = move_speed()
	if dash>0:
		move = rush
		speed = 22
	var floor_y = 0.0
	if jump_queued:
		lift = 10.1 if "Hollow Bone" in items else 8.6
		ledger.add("jumps")
		score.effect("jump")
		jump_queued = false
	var destination: Vector3 = cam.position + move*speed*dt
	for d in exits:
		var neighbor = dungeon[here+Vector2i(d.x,d.z)]
		if not unlocked or (keys==0 and Plan.needs_key(neighbor)) or Plan.challenge_locked(neighbor,vitality.total(self),cap):
			var along: Vector3 = d.cross(Vector3.UP)
			if absf(destination.dot(along))<1.6*architecture.scale.x:
				var setback:float = 0.46*architecture.scale.x+0.32
				destination -= d*maxf(0,destination.dot(d)-absf(bounds.dot(d))+setback)
	for e in foes:
		var offset: Vector3 = destination - e.node.position
		offset.y = 0
		var gap := body_clearance(e)
		if offset.length_squared()<gap*gap:
			destination += offset.normalized()*(gap-offset.length())
	cam.position = destination
	cam.position = wall_limit(cam.position,0.45*body_scale,altitude)
	cam.position = cam.position.clamp(-bounds+Vector3(0.55,0,0.55),bounds+Vector3(-0.55,5,-0.55))
	for o in obstacles:
		var radius = 0.85 if features.solids.has(o) else architecture.scale.x*0.77
		if altitude>=o.y-0.03 and Vector2(o.x-cam.position.x,o.z-cam.position.z).length()<radius+0.45*body_scale:
			floor_y = maxf(floor_y,o.y)
	lift -= 23*dt
	altitude += lift*dt
	if altitude<=floor_y:
		if lift< -3:
			score.effect("land")
			if "Mercy Star" in items:
				for s in shots.duplicate():
					if s.node.position.distance_to(cam.position)<5:
						s.node.queue_free()
						shots.erase(s)
				spark(cam.position-Vector3.UP*eye_height(),Color.GOLD,2.3)
			if "Shockwave" in items:
				burst(cam.position,5,8)
				spark(cam.position-Vector3.UP*eye_height(),Color.CORAL,3.8)
		altitude = floor_y
		lift = 0
	cam.position.y = eye_height()+sin(bob)*0.00027*settings.values.bob+altitude
	cam.rotation.x = pitch+kick*0.00019*settings.values.bob
	tick_weapon(dt,move)
	var feet = Vector3(cam.position.x,0,cam.position.z)
	spoils.tick(self,feet,dt)
	features.tick(self,feet,dt)
	if features.fall_time>0:
		if hp<=0:
			finish("Lost in the abyss")
		return
	if not unlocked and not features.puzzle:
		effects.tick(self,feet,dt)
	if is_instance_valid(aura):
		aura.position = feet
		aura.rotation.y = elapsed*0.84
		burn -= dt
		if burn<=0:
			burn = 0.5
			burst(feet,3.5,2.0+depth*0.35)
	if is_instance_valid(orbiting):
		orbiting.position = feet+Vector3.UP+Vector3.RIGHT.rotated(Vector3.UP,elapsed*3)*2.1
		orbiting.rotation.z = elapsed*5
		for e in foes:
			if e.vulnerable and e.node.position.distance_to(orbiting.position)<1.6:
				wound(e,24*dt)
	entry_delay = maxf(0,entry_delay-dt)
	for e in foes:
		var n = e.node
		var delta = feet-n.position
		delta.y = 0
		var dir = delta.normalized()
		n.rotation.y = atan2(dir.x,dir.z)
		if entry_delay>0 or sun_time>0:
			keep_view_clear(e,feet)
			continue
		if e.get("cargo","")=="Heart":
			spoils.mend(self,e,dt)
		var flying = e.k in ["moth","wasp"]
		var v = dir*(2.45 if e.k=="wasp" else 1.85)
		var count = 0
		var contact = true
		if e.k in Enc.DREAM or e.k in Enc.NEW or e.k in BOSSES or e.k in Enc.AMBUSH or e.k in Enc.BROOD or e.k in Enc.ROCK or e.k in Enc.BONE:
			var warned = e.warned
			var action = Enc.act(e,dt,feet,arena)
			preload("carapace.gd").windup(e)
			if e.warned and not warned:
				score.effect("warning")
			v = action.velocity
			count = action.shoot
			e.vulnerable = action.vulnerable
			contact = action.contact
			if action.damage and altitude<0.58:
				hit(1)
		else:
			e.timer -= dt
			if e.k=="leech":
				v = dir.rotated(Vector3.UP,sin(elapsed*8)*0.46)*(4.7 if delta.length()<3 else 2.6)
			elif e.k=="widow":
				v = dir*clampf(delta.length()-3,-1.7,2.4)+dir.cross(Vector3.UP)*sin(elapsed*2)*2.1
			elif e.k=="hound":
				v = dir.rotated(Vector3.UP,0.35*sin(elapsed*5))*3.8
			elif e.k=="priest":
				v = dir*clampf(delta.length()-5,-1.7,1.7)+dir.cross(Vector3.UP)*1.5
			if flying:
				n.position.y = 1.1+sin(elapsed*3+n.position.x)*0.53
			if e.k=="moth" and delta.length()<6:
				v = dir.cross(Vector3.UP)*1.25
			if e.timer<=0 and e.k in ["moth","priest","widow"]:
				e.timer = 2.0
				count = {"priest":5,"widow":3}.get(e.k,1)
		if contact and delta.length()<body_clearance(e)+0.1 and (altitude<1 or flying or e.k in BOSSES):
			hit(1)
			v = -dir*0.4
		var rally = false
		for other in foes:
			if other!=e and other.get("cargo","")=="Key" and other.node.position.distance_squared_to(n.position)<25:
				rally = true
			if other!=e and other.node.position.distance_to(n.position)<1.5:
				v += other.node.position.direction_to(n.position)*2.1
		if rally:
			v *= 1.15
		v.y = 0
		if e.slow>0:
			v *= 0 if "Hoarfrost" in items and e.slow>1.68 else 0.52
		var mobile = e.k not in ["sentry","burrower","artery"]
		if mobile and not flying and room!=6 and (dungeon[here].has("formation") or dungeon[here].mode=="Challenge Room") and e.k not in BOSSES:
			preload("pursuit.gd").move(self,e,feet,v,dt)
		else:
			if mobile:
				var next = wall_limit(n.position+v*dt,0.5)
				if next.distance_to(n.position)<v.length()*dt*0.25:
					next = wall_limit(n.position+dir.cross(Vector3.UP)*2*dt,0.5)
				n.position = next.clamp(-bounds+Vector3(0.8,-3,0.8),bounds+Vector3(-0.8,3, -0.8))
			keep_view_clear(e,feet)
		if e.k=="reflection" and e.get("last_volley",0)!=volleys:
			e.last_volley = volleys
			if e.get("delay",-1.0)<0:
				e.delay = 0.62 if e.hp>e.max_hp*0.5 else 0.42
				e.aim = feet+Vector3.UP
				e.node.get_node("Halo").scale = Vector3.ONE*1.35
		if count>0 and e.get("cargo","")=="Coin":
			count += 1
		if count>0 and e.k in ["synapse","reflection"]:
			preload("dream.gd").volley(self,e,feet,count)
		elif count>0:
			fire_hostile(n.position+Vector3.UP*0.8,feet+Vector3.UP,e.k,count)
	for s in shots.duplicate():
		if sun_time>0 or still>0:
			break
		var start = s.node.position
		var step = s.v*dt
		var impact = Impact.trace(self,start,step,0.12,false)
		var body_hit = Impact.sphere(start,step,cam.position-Vector3.UP*0.42*body_scale,0.55*body_scale+0.12)
		var touches = body_hit<=1 and body_hit<impact.t
		var p = start+step*body_hit if touches else impact.point
		s.node.position = p
		if touches or impact.kind!="":
			if not touches:
				Impact.flash(self,p,impact.normal,"ff6146")
			if touches:
				if reflect>0:
					launch(p,-s.v.normalized()*26,1.0,{"seek":true})
					score.effect("shield")
				else:
					hit(1)
			s.node.queue_free()
			shots.erase(s)
	if hp<=0:
		finish("You bled out")
		return
	if not unlocked and room==6 and not foes.any(func(e): return e.k in BOSSES):
		for add in foes:
			add.node.queue_free()
		foes.clear()
	if foes.is_empty() and not unlocked and features.plates.is_empty():
		sun_time = 0.0
		if lab and dungeon[here].has("lab_wave"):
			finish("Test clear   /   "+ledger.Catalog.title(lab_enemy))
			return
		var cleared = dungeon[here]
		if cleared.mode=="Challenge Room" and cleared.stage<spoils.wave_count(cleared):
			spoils.next_wave(self,cleared)
			remember()
			return
		spoils.clear(self,cleared)
		var reveal := ""
		if room==6 and depth<DEPTHS.size():
			reveal = shrines.reveal(self,randf())
			score.enter_room(depth,"",false)
		dungeon[here].done = true
		if features.board:
			features.bridge(self)
			if features.board.kind>=4:
				ledger.add("maze",features.board.kind)
		if not features.puzzle:
			recharge = maxi(0,recharge-1)
		else:
			hint = "Doors unlocked"
			hint_until = elapsed+2
		ledger.add("rooms")
		score.effect("clear" if reveal.is_empty() else reveal+"_spawn")
		open_gates()
		map_ui.discover(dungeon,here)
		remember()
		refresh()
		if room==6 and depth==DEPTHS.size():
			finish("I opened my eyes")
			return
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

func fire_hostile(origin: Vector3,target: Vector3,kind: String,count: int):
	score.effect("hostile")
	var aim := origin.direction_to(target)
	var spread := TAU/count if count>=9 else 0.18
	for j in count:
		var velocity := aim.rotated(Vector3.UP,(j-(count-1)*0.5)*spread)*(5.2+depth*0.44)
		var ball = Pulse.hostile(arena,origin,kind,velocity)
		shots.append({node=ball,v=velocity})

func spawn_loot(pos,kind,record=true):
	if record:
		pos = spoils.reward_point(self,pos)
	var n = Loot.build(arena,kind)
	n.position = pos
	loot_nodes.append(n)
	if record:
		dungeon[here].drops.append([pos,kind])

func can_collect(n) -> bool:
	return vitality.can_take(self,n.get_meta("kind"))

func shop_cost(index: int) -> int:
	if dungeon[here].mode=="Devil Room":
		return dungeon[here].stock[index].cost
	if dungeon[here].stock[index].cost==0:
		return 0
	var sale = 2 if dungeon[here].get("sale",-1)==index else 0
	return maxi(1,dungeon[here].stock[index].cost-sale-(2 if "Chalice" in items else 0))

func auto_buy(index: int) -> bool:
	return can_buy(index) and shop_cost(index)>0

func can_buy(index: int) -> bool:
	if dungeon[here].mode=="Devil Room":
		return stalls.has(index) and cap>shop_cost(index)
	return stalls.has(index) and coins>=shop_cost(index)

func offer_price(index: int) -> String:
	var cost := shop_cost(index)
	if dungeon[here].mode=="Devil Room":
		return "1 heart container" if cost==1 else "2 heart containers"
	if dungeon[here].mode=="Library":
		return "Choose one" if not dungeon[here].get("claimed",false) else "Swap"
	return (("SALE  " if dungeon[here].get("sale",-1)==index else "")+str(cost)) if cost else ""

func affordable():
	if dungeon[here].get("swapped",false):
		return true
	match dungeon[here].mode:
		"Sacrifice": return cap>2
		"Locked Vault": return keys>0
	return true

func open_gates(restored := false):
	unlocked = true
	loot_until = elapsed+10
	for s in shots:
		s.node.queue_free()
	shots.clear()
	update_doors(true)
	var cell = dungeon[here]
	omens.place(self,cell)
	if loot_nodes.is_empty():
		for drop_data in cell.drops:
			spawn_loot(drop_data[0],drop_data[1],false)
	if room==6 and depth<DEPTHS.size():
		next_depth = true
		hatch_delay = 0.0 if restored else 0.8
		hatch_armed = restored or maxf(absf(cam.position.x),absf(cam.position.z))>1.2
		Ascension.hatch(arena,restored)
	if cell.has("stock"):
		for i in cell.stock.size():
			var offer = cell.stock[i]
			if offer.title=="":
				continue
			var stall = Relics.offering(arena,offer.title,GIFTS_FPS[offer.title],offer_price(i))
			stall.position = offer.pos
			stalls[i] = stall
	elif cell.mode=="Angel Room" and cell.gift!="":
		relic = Ascension.gift(arena,cell.gift)
		Relics.tray(relic,"ffe5a0")
	elif cell.gift!="":
		var price = "" if cell.get("swapped",false) else {"Sacrifice":"2 heart containers","Locked Vault":"1 key"}.get(cell.mode,"")
		relic = Relics.offering(arena,cell.gift,GIFTS_FPS[cell.gift],price)
		relic.position = cell.altar

# Return the old relic to this exact slot, preserving each relic's charge.
func take_offer(offer: Dictionary, field: String, old_node: Node3D):
	var reward: String = offer[field]
	var remaining: int = offer.get("remaining",0)
	var previous := selected if reward in Plan.ACTIVE else ""
	offer[field] = previous
	old_node.queue_free()
	var replacement = null
	if previous!="":
		offer.remaining = recharge
		offer.swapped = true
		replacement = Relics.offering(arena,previous,GIFTS_FPS[previous])
		replacement.position = old_node.position
	receive(reward,remaining)
	return replacement

func receive(reward: String, remaining := 0):
	var repeat_feather = reward==Plan.FEATHER and reward in items
	if reward==Plan.FEATHER:
		shield = true
		if repeat_feather:
			hp = mini(cap,hp+1)
	if reward in Plan.ACTIVE:
		items.erase(selected)
		selected = reward
		recharge = remaining
	if not repeat_feather:
		items.append(reward)
	collect(reward)
	match reward:
		"Leadheart","Second Heart":
			var gain = mini(maxi(0,vitality.MAX_RED-cap),3 if reward=="Second Heart" else 2)
			cap += gain
			hp += gain
		"Gilded Key": keys += 2
		"Blood Pact": hp = maxi(1,hp-1)
	equip_passives()
	if not repeat_feather and reward not in Plan.ACTIVE and items.count(reward)==1:
		gun.attune(reward)
	hint = reward+"   •   "+GIFTS_FPS[reward]
	hint_until = elapsed+2
	score.effect("item")
	remember()

func descend():
	vitality.descend(self)
	shrines.descend()
	depth += 1
	if "Mending" in items:
		hp = mini(cap,hp+1)
	here = Vector2i.ZERO
	entry = Vector2i.ZERO
	room = 1
	wash.color = Color(0.65,0,0,0)
	shield = Plan.FEATHER in items
	arsenal = GIFTS_FPS.keys().filter(func(k):return k not in Plan.SPECIAL and k not in items and ledger.available(k))
	arsenal.shuffle()
	dungeon = Plan.generate(arsenal,depth)
	omens.floor_start(self,{})
	if testing or auto_run:
		print("Entering ",DEPTHS[depth-1]," with ",hp," HP")
	chamber()

func interact(feet):
	if elapsed>hint_until and unlocked:
		hint = "M   Map"
	if next_depth:
		var edge = maxf(absf(feet.x),absf(feet.z))
		if edge>1.2:
			hatch_armed = true
		hint = "Step into the open hatch" if hatch_armed else "Step off the hatch before descending"
		if hatch_delay>0:
			hint = "Hatch opening"
		if edge<1.01 and hatch_armed and hatch_delay<=0 and altitude<0.03 and lift<=0:
			falling = 0.001
			score.effect("hatch")
			return
	var collected := false
	for i in range(loot_nodes.size()-1,-1,-1):
		var n = loot_nodes[i]
		var point = n.position
		point.y = 0
		if point.distance_to(feet)>1.15 or not can_collect(n) or altitude>1.3:
			continue
		var kind: String = n.get_meta("kind")
		if kind in vitality.HEARTS:
			score.effect("heart")
			vitality.collect(self,kind)
		else:
			score.effect("item" if kind=="Bomb" else kind.to_lower())
			match kind:
				"Bomb": bombs += 1
				"Key": keys += 1
				"Coin": coins += 2 if "Reservoir" in items else 1
		dungeon[here].drops.remove_at(i)
		loot_nodes.remove_at(i)
		n.queue_free()
		collected = true
	if collected:
		if unlocked:
			remember()
	if not challenge_door.is_empty() and unlocked and barred!=Plan.challenge_locked(challenge_door,vitality.total(self),cap):
		update_doors(true)
	if not unlocked:
		if dungeon[here].mode=="Challenge Room":
			spoils.claim(self,dungeon[here],feet)
		return
	features.wall_hint(self,feet)
	var cell = dungeon[here]
	if spoils.interact(self,cell,feet):
		return
	if omens.interact(self,cell,feet):
		return
	for i in stalls.keys():
		var stall = stalls[i]
		if feet.distance_to(stall.position)>=1.9:
			continue
		var reward = cell.stock[i].title
		hint = ("E   Swap   " if shop_cost(i)==0 else ("E   Buy   " if can_buy(i) else "Not enough coins   •   "))+reward
		if cell.mode=="Devil Room":
			hint = ("E   Trade "+offer_price(i)+" for "+reward) if can_buy(i) else "Not enough heart containers"
		if cell.mode=="Library":
			hint = "E   Read "+reward+"   /   "+GIFTS_FPS[reward]
		if requested and can_buy(i) and (not auto_run or auto_buy(i)):
			if cell.mode=="Library":
				cell.claimed = true
				spoils.prompt.text = "Volume chosen"
				for other in stalls.keys():
					if other!=i:
						cell.stock[other].title = ""
						stalls[other].queue_free()
						stalls.erase(other)
			if cell.mode=="Devil Room":
				if shop_cost(i)>0:
					shrines.bought = true
				cap -= shop_cost(i)
				hp = mini(cap,hp)
			else:
				coins -= shop_cost(i)
			cell.stock[i].cost = 0
			var replacement = take_offer(cell.stock[i],"title",stall)
			if replacement:
				stalls[i] = replacement
			else:
				stalls.erase(i)
			for other in stalls:
				stalls[other].set_price(offer_price(other))
		return
	if relic and feet.distance_to(relic.position)<1.9:
		hint = ("E   Swap   " if cell.gift in Plan.ACTIVE and selected!="" else "E   •   ")+cell.gift
		if cell.mode=="Angel Room":
			hint += "   •   "+GIFTS_FPS[cell.gift]
		if not affordable():
			hint += "   •   Not enough"
		elif requested and (not auto_run or not cell.get("swapped",false)):
			if not cell.get("swapped",false):
				match cell.mode:
					"Sacrifice":
						cap -= 2
						hp = mini(cap,hp)
					"Locked Vault": keys -= 1
			relic = take_offer(cell,"gift",relic)
	for d in DIRS:
		var way = world(d)
		if way not in exits:
			continue
		var target = dungeon[here+d]
		var locked = Plan.needs_key(target)
		var distance = feet.distance_to(way*bounds)
		var reach = maxf(1.17,0.46*architecture.scale.x+0.45) if locked else 1.17
		if target.mode=="Challenge Room" and target.stage==0:
			var duel = target.get("guardians",false)
			if distance<reach+2.35:
				hint = "Boss challenge   /   Enter at 1 HP" if duel else "Challenge   /   Enter at full HP"
			if Plan.challenge_locked(target,vitality.total(self),cap):
				continue
		if locked and distance<reach+1.6:
			hint = "Approach to unlock   •   1 key" if keys else "Locked   •   1 key needed"
		if distance<reach:
			if locked:
				if keys==0:
					return
				keys -= 1
				target.opened = true
				score.effect("unlock")
			score.effect("door")
			passage.door(d)
			return

func enter_door(d:Vector2i):
	entry = d
	here += d
	room = dungeon[here].type
	altitude = 0.0
	lift = 0.0
	jump_queued = false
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
