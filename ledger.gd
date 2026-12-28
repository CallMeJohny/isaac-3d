extends "res://hud.gd"

const Catalog = preload("catalog.gd")
const ICONS = preload("codex_icons.png")
const FILE = "user://marrowwake-records.cfg"
const TABS = ["Statistics","Achievements","Items","Bestiary"]
const BADGES = {
	"First Cut":["kills",1],"Hunter":["kills",100],"Heartbreaker":["bosses",7],
	"Archivist":["seen",20],"Full Cabinet":["seen",38],"Deep Diver":["depth",5],
	"Survivor":["wins",1],"Seasoned":["xp",5000],"Unbound":["jumps",50],
	"Bell Ringer":["bosses",1],"Grave Robber":["secrets",1],"Pilgrim":["depth",3],
	"Prism":["seen",10],"Catacombs":["rooms",12],"Surveyor":["species",15],
	"Cartographer":["maze_types",2],"Neural Spark":["synapses",1],"Daybreak":["reflections",1]}
const PRIZES = {"Bell Ringer":"Cantor","Grave Robber":"Veil","Pilgrim":"Falconer",
	"Prism":"Mirror Seed","Catacombs":"Forked Tongue","Surveyor":"Grave Compass",
	"Cartographer":"Wayfinder","Neural Spark":"Conduit","Daybreak":"Lucid"}
const TASKS = {"Cantor":"Defeat a guardian","Veil":"Find a secret room","Falconer":"Reach depth three",
	"Wayfinder":"Solve The Scales and The Vigil","Conduit":"Defeat The Synapse in The Cortex",
	"Lucid":"Defeat your reflection in the ward"}
const DEFAULTS = {"runs":0,"wins":0,"kills":0,"xp":0,"rooms":0,"bosses":0,"depth":0,"jumps":0,"seen":0,
	"found":[],"unlocked":[],"seconds":0,"bestiary":{},"species":0,"secrets":0,"details":true,"mazes":[],"maze_types":0,"synapses":0,"reflections":0}
var record = DEFAULTS.duplicate(true)
var game
var enabled := true
var toast := ""
var toast_time := 0.0
var showing := false
var previous := ""
var clock := 0.0
var tab := 0
var cursor := 0
var journal := ConfigFile.new()
var file_path := FILE
var names := []
var gifts := []
var beasts := Catalog.NOTES.keys()

func _ready():
	super._ready()
	layer = 28
	game = get_parent()
	gifts = Catalog.items(game)
	names = gifts+beasts
	load_records()
	canvas.gui_input.connect(point)

func load_records():
	record = DEFAULTS.duplicate(true)
	enabled = true
	journal = ConfigFile.new()
	var result = journal.load(file_path)
	if result!=OK and result!=ERR_FILE_NOT_FOUND:
		enabled = false
		game.records_error = true
		push_warning("Could not read Records. Original file left untouched.")
		return
	for k in record:
		record[k] = journal.get_value("stats",k,record[k])
	check_badges(false)

func available(title):
	var badge = PRIZES.find_key(title)
	return game.lab or badge==null or badge in record.unlocked

func requirement(title):
	var badge = PRIZES.find_key(title)
	var rule = BADGES[badge]
	var label = TASKS[title]
	if title=="Wayfinder" and record.mazes.size()==1:
		label = "Still to solve   /   "+("The Vigil" if 4 in record.mazes else "The Scales")
	return "%s    %d / %d"%[label,mini(record[rule[0]],rule[1]),rule[1]]

func tracking():
	return enabled and not (game.testing or game.auto_run or game.photo or game.lab)

func encounter(kind,dead=false):
	if not tracking():
		return
	record.bestiary[kind] = record.bestiary.get(kind,0)+int(dead)
	record.species = record.bestiary.size()
	if dead:
		add("kills")
	else:
		check_badges()

func add(key,value=1):
	if not tracking():
		return
	if key=="maze":
		if value not in record.mazes:
			record.mazes.append(value)
			record.maze_types = record.mazes.size()
	elif key=="found":
		if value not in record.found:
			record.found.append(value)
			record.seen = record.found.size()
	elif key=="depth":
		record.depth = maxi(record.depth,value)
	else:
		record[key]+=value
	check_badges()

func check_badges(announce=true):
	for badge in BADGES:
		var b = BADGES[badge]
		if record[b[0]]>=b[1] and badge not in record.unlocked:
			record.unlocked.append(badge)
			if announce:
				toast = "Unlocked   /   "+PRIZES.get(badge,badge)
				toast_time = 3.2
				canvas.queue_redraw()

func persist():
	if not tracking():
		return
	for k in record:
		journal.set_value("stats",k,record[k])
	var path := ProjectSettings.globalize_path(file_path)
	if FileAccess.file_exists(path) and not FileAccess.file_exists(path+".bak"):
		if DirAccess.copy_absolute(path,path+".bak")!=OK:
			game.records_error = true
			push_warning("Could not back up Records")
			return
	if journal.save(path+".tmp")!=OK or DirAccess.rename_absolute(path+".tmp",path)!=OK:
		game.records_error = true
		push_warning("Unable to save player records")
	else:
		game.records_error = false

func _process(dt):
	if game.state=="play":
		clock += dt
		if clock>=1:
			add("seconds")
			clock-=1
	if toast_time>0:
		toast_time-=dt
		if toast_time<=0:
			canvas.queue_redraw()

func toggle():
	if showing:
		game.state = previous
		showing = false
		if previous=="play" and not game.testing:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		previous = game.state
		game.state = "ledger"
		showing = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		if canvas.get_viewport().gui_get_focus_owner():
			canvas.get_viewport().gui_release_focus()
	canvas.mouse_filter = Control.MOUSE_FILTER_STOP if showing else Control.MOUSE_FILTER_IGNORE
	canvas.queue_redraw()

func section(i):
	tab = posmod(i,4)
	cursor = 0
	if tab>=2:
		var list = gifts if tab==2 else beasts
		var known = record.found if tab==2 else record.bestiary
		cursor = maxi(0,list.find_custom(func(k):return k in known))
	canvas.queue_redraw()

func columns():
	return 13 if tab==2 else 10

func page_start():
	return cursor-cursor%(columns()*6)

func turn_page(step):
	var count = gifts.size() if tab==2 else beasts.size()
	var size = columns()*6
	if count>size:
		cursor = posmod(page_start()+step*size,ceili(float(count)/size)*size)
		canvas.queue_redraw()

func key_input(key):
	if key in [KEY_1,KEY_2,KEY_3,KEY_4]:
		section(key-KEY_1)
	elif key in [KEY_Q,KEY_E]:
		section(tab+(-1 if key==KEY_Q else 1))
	elif tab>=2 and key in [KEY_PAGEUP,KEY_PAGEDOWN]:
		turn_page(1 if key==KEY_PAGEDOWN else -1)
	elif tab>=2:
		var delta = {KEY_LEFT:-1,KEY_RIGHT:1,KEY_UP:-columns(),KEY_DOWN:columns()}.get(key,0)
		cursor = posmod(cursor+delta,gifts.size() if tab==2 else beasts.size())
		canvas.queue_redraw()

func point(event):
	if not showing:
		return
	if event is InputEventMouseButton and event.pressed and tab>=2:
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			turn_page(1 if event.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1)
			return
	var click = event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT
	if not click and not event is InputEventMouseMotion:
		return
	var p = event.position
	if click:
		if Rect2(1050,43,145,54).has_point(p):
			toggle()
			return
		if Rect2(86,109,1108,56).has_point(p):
			section(floori((p.x-86)/277))
			return
	if tab>=2 and Rect2(89,190,690,414).has_point(p):
		var idx = page_start()+floori((p.x-89)*columns()/690)+columns()*floori((p.y-190)/69)
		if idx<(gifts.size() if tab==2 else beasts.size()):
			cursor = idx
			canvas.queue_redraw()

func thumbnail(title):
	var id = names.find(title)
	var art := AtlasTexture.new()
	art.atlas = ICONS
	art.region = Rect2((id%14)*112,floori(id/14.0)*112,112,112)
	return art

func icon(title,pos,size,known=true,target=canvas):
	if title=="custodian":
		preload("seraph.gd").icon(target,pos,size,known)
		return
	var id = names.find(title)
	if id<0:
		return
	var src = Rect2((id%14)*112,floori(id/14.0)*112,112,112)
	var rect = Rect2(pos-Vector2.ONE*size/2,Vector2.ONE*size)
	target.draw_texture_rect_region(ICONS,rect,src,Color.WHITE if known else Color.BLACK)

func _paint():
	if not showing:
		if toast_time>0 and game.state=="play":
			_plate(Rect2(450,565,380,46))
			_label(toast,Vector2(640,588),356,18,GOLD)
		return
	canvas.draw_rect(Rect2(Vector2.ZERO,canvas.size),Color("0a0509ed"))
	_plate(Rect2(55,30,1170,660))
	_label("RECORDS",Vector2(200,71),230,35,IVORY)
	_label("Close   /   Esc",Vector2(1122,71),145,16,GOLD)
	for i in 4:
		var r = Rect2(86+i*277,109,270,54)
		canvas.draw_rect(r,Color("792138") if tab==i else Color("2a1c24"))
		canvas.draw_line(r.position+Vector2.DOWN*54,r.end,GOLD if tab==i else BRASS,2)
		_label(str(i+1)+"    "+TABS[i],r.get_center(),254,21,IVORY if tab==i else MUTED)
	if tab==0:
		var numbers = {"Runs":record.runs,"Victories":record.wins,"Kills":record.kills,"Guardians":record.bosses,
			"Rooms cleared":record.rooms,"Deepest floor":str(record.depth)+" / "+str(game.DEPTHS.size()),"Experience":record.xp,
			"Play time":"%dh %02dm"%[int(record.seconds/3600),int(record.seconds/60)%60],
			"Jumps":record.jumps,"Secrets":record.secrets,"Items":record.seen,"Species":record.species}
		for i in numbers.size():
			var p = Vector2(231+(i%4)*272,257+floori(i/4.0)*117)
			_plate(Rect2(p-Vector2(121,48),Vector2(242,96)))
			_label(numbers.keys()[i],p-Vector2(0,20),218,17,GOLD)
			_label(str(numbers.values()[i]),p+Vector2(0,15),218,29,IVORY)
		if previous not in ["menu","select"]:
			_label("Current run    /    %d kills    /    %d XP    /    %.1f damage dealt    /    %d taken"%[game.kills,game.xp,game.dealt,game.taken],Vector2(640,592),1060,19,GOLD)
	elif tab==1:
		for i in BADGES.size():
			var badge = BADGES.keys()[i]
			var b = BADGES[badge]
			var done = badge in record.unlocked
			var p = Vector2(277+(i%3)*363,219+floori(i/3.0)*72)
			canvas.draw_rect(Rect2(p-Vector2(172,33),Vector2(344,66)),Color("30202a"))
			_label(badge+("   /   "+PRIZES[badge] if badge in PRIZES else ""),p-Vector2(0,14),327,18,GOLD if done else MUTED)
			_label("%s   %d / %d"%[b[0].capitalize(),mini(record[b[0]],b[1]),b[1]],p+Vector2(0,10),305,15,IVORY)
			_bar(Rect2(p.x-147,p.y+26,294,3),minf(1,float(record[b[0]])/b[1]),GOLD if done else BLOOD)
	else:
		grid()
	var controls = "Q / E    Sections        Arrow keys    Inspect        Tab / Esc    Close"
	if tab==2 and gifts.size()>columns()*6:
		controls = "Page %d / %d      Wheel or PgUp / PgDn        "%[1+floori(cursor/(columns()*6.0)),ceili(gifts.size()/(columns()*6.0))]+controls
	_label(controls,Vector2(640,648),1100,16,MUTED)

func grid():
	var list = gifts if tab==2 else beasts
	var known = record.found if tab==2 else record.bestiary
	var first = page_start()
	for i in range(first,mini(list.size(),first+columns()*6)):
		var w = 690.0/columns()
		var p = Vector2(89+(i%columns()+0.5)*w,224+floori(float(i-first)/columns())*69)
		var r = Rect2(p-Vector2(w*0.45,31),Vector2(w*0.9,62))
		canvas.draw_rect(r,Color("763345") if i==cursor else Color("392a34"))
		if i==cursor:
			canvas.draw_rect(r,GOLD,false,2)
		icon(list[i],p,w*0.78,list[i] in known)
	_plate(Rect2(803,193,384,407))
	var title = list[cursor]
	var seen = title in known
	_label("Discovered   %d / %d"%[known.size(),list.size()],Vector2(995,229),320,17,GOLD)
	icon(title,Vector2(995,336),142,seen)
	_label((title if tab==2 else Catalog.title(title)) if seen else "Undiscovered",Vector2(995,441),335,24,IVORY)
	var desc = "Collect this item to reveal its effect." if tab==2 else "Encounter this creature to reveal it."
	if seen:
		if tab==2:
			desc = game.GIFTS_FPS.get(title,game.omens.describe(title))
			if previous!="menu" and title in game.items:
				_label("Equipped   x%d"%game.items.count(title),Vector2(995,562),326,16,GOLD)
		else:
			desc = Catalog.NOTES[title]
			_label("Kills    %d"%record.bestiary[title],Vector2(995,562),320,19,GOLD)
	elif not available(title):
		desc = "Unlock through "+PRIZES.find_key(title)
	canvas.draw_multiline_string(font,Vector2(835,486),desc,HORIZONTAL_ALIGNMENT_CENTER,320,17,3,MUTED)
