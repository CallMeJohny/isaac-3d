extends CanvasLayer

const M = preload("models.gd")
const V = preload("vessels.gd")
const NAMES = V.NAMES
const ACCENT = V.COLORS
const TYPE = preload("marrow_incised.ttf")
var game
var panel := Control.new()
var figure:Node3D
var chosen := 0
var time := 0.0
const IVORY = Color("ffe6c3")
const GOLD = Color("dead72")

func _ready():
	game = get_parent()
	layer = 20
	panel.theme = Theme.new()
	panel.theme.default_font = TYPE
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _process(dt):
	time += dt
	if is_instance_valid(figure):
		figure.rotation.y = -0.44+sin(time*0.9)*0.15
		figure.position.y = 0.22+0.042*sin(time*1.7)

func text_at(s,x,y,size,color=IVORY):
	var l = Label.new()
	l.text = s
	l.position = Vector2(x,y)
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",color)
	l.add_theme_color_override("font_shadow_color",Color.BLACK)
	l.add_theme_constant_override("shadow_offset_y",3)
	panel.add_child(l)
	return l

func button(s,x,y,w,action,red=false):
	var b = Button.new()
	b.text = s
	b.size = Vector2(w,51)
	b.position = Vector2(x,y)
	b.add_theme_font_size_override("font_size",18)
	b.add_theme_color_override("font_color",IVORY)
	for k in ["normal","hover","pressed","focus","disabled"]:
		var style = StyleBoxFlat.new()
		style.bg_color = Color("7c1324" if red else "1b1118")
		if k=="hover" or k=="pressed":
			style.bg_color = Color("ac2531")
		if k=="focus":
			style.bg_color = Color.TRANSPARENT
		style.border_color = GOLD if k!="disabled" else Color("423035")
		style.set_border_width_all(1)
		style.border_width_left = 5 if red else 2
		style.set_corner_radius_all(3)
		if k=="normal":
			style.shadow_size = 5
			style.shadow_color = Color("05030690")
		b.add_theme_stylebox_override(k,style)
	b.add_theme_color_override("font_disabled_color",Color("967878"))
	b.pressed.connect(action)
	panel.add_child(b)
	return b

func backdrop():
	for n in panel.get_children():
		n.hide()
		n.queue_free()
	visible = true
	game.ui.visible = false
	game.map_ui.visible = false
	game.eye_ui.visible = false
	if is_instance_valid(game.gun):
		game.gun.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var bg = TextureRect.new()
	var texture = GradientTexture2D.new()
	texture.gradient = Gradient.new()
	texture.gradient.colors = PackedColorArray([Color("080409ff"),Color("0c040ae6"),Color("0d030820")])
	texture.gradient.offsets = PackedFloat32Array([0,0.4,0.8])
	bg.texture = texture
	bg.size = Vector2(1280,720)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(bg)
	if game.state in ["end","lab_setup","soundtrack"]:
		return
	text_at("M   A   R   R   O   W   W   A   K   E" if game.state!="menu" else "B   E   N   E   A   T   H       T   H   E       S   K   I   N",80,66,16,GOLD)

func portrait(i):
	if is_instance_valid(figure):
		figure.free()
	figure = V.portrait(i)
	game.arena.add_child(figure)
	figure.position = Vector3(1.75,0.22,0.15)
	figure.scale = Vector3.ONE*1.92
	var c = ACCENT[i]
	var rim = OmniLight3D.new()
	figure.add_child(rim)
	rim.position = Vector3(-0.74,1.44,-0.27)
	rim.light_color = Color(c)
	rim.light_energy = 3
	rim.omni_range = 2.45
	var ring = MeshInstance3D.new()
	var halo = TorusMesh.new()
	halo.inner_radius = 0.744
	halo.outer_radius = 0.76
	ring.mesh = halo
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(c)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring.material_override = mat
	figure.add_child(ring)
	ring.rotation.x = PI/2
	ring.position = Vector3(0,1.01,-0.36)
	for j in 24:
		var a = TAU*j/24
		M.box(figure,c,sin(a)*0.78,1.01+cos(a)*0.78,-0.36,0.018,0.07 if j%3 else 0.18,0.022,0.6).rotation.z = -a

func home():
	game.state = "menu"
	backdrop()
	game.cam.position = Vector3(0,1.88,4.35)
	game.cam.rotation = Vector3.ZERO
	game.cam.fov = 58
	portrait(chosen)
	text_at("MARROWWAKE",75,179,76)
	text_at("Ten depths. One pulse. Find your way back.",82,292,19,GOLD)
	button("New run",80,360,360,select.bind(0),true)
	var saved = game.read_save()
	var caption = "Continue"
	if saved.size():
		caption += "   ·   "+NAMES[saved.role]+"   /   "+"Depth "+str(saved.get("depth",1))
	button(caption,80,422,360,game.resume_save).disabled = saved.is_empty()
	button("Records",80,484,120,game.ledger.toggle)
	button("Settings",210,484,104,open_audio)
	button("Quit",324,484,116,get_tree().quit)
	button("Developer lab / F9",80,546,193,open_lab).add_theme_font_size_override("font_size",16)
	button("Soundtrack",283,546,157,open_music)
	text_at("WASD   Move     LMB   Fire     RMB   Skill     Space   Jump     E   Take     Q   Relic     B   Bomb     F   Pocket     M   Map     Tab   Records     I   Stats",80,655,15,GOLD)

func open_music():
	game.state = "soundtrack"
	backdrop()
	var room = preload("music_room.gd").new()
	panel.add_child(room)
	room.open(self)
	return room

func select(i):
	game.state = "select"
	chosen = i
	backdrop()
	portrait(i)
	text_at("Choose a vessel",78,115,44)
	for j in NAMES.size():
		var locked = not game.ledger.available(NAMES[j])
		var tile = button(NAMES[j]+("   /   Locked" if locked else ""),80+j%3*218,197+floori(j/3.0)*62,209,select.bind(j),j==i)
		tile.add_theme_font_size_override("font_size",16)
		if locked:
			tile.tooltip_text = game.ledger.requirement(NAMES[j])
	text_at("%d hearts    /    %s    /    %.1f volleys per second"%[V.HP[i],V.START[i],1.0/V.DELAY[i]],80,399,18,Color(ACCENT[i]))
	text_at("RMB    "+V.SKILL[i]+"    /    "+str(V.REST[i])+"s",80,436,19)
	text_at(V.HELP[i],80,466,16)
	var ready_to_play = game.ledger.available(NAMES[i])
	var note = "Starting a run replaces your current save." if game.read_save().size() else "Progress saves when you enter or clear a room."
	if not ready_to_play:
		note = game.ledger.requirement(NAMES[i])
	text_at(note,80,513,17,GOLD)
	button("Descend" if ready_to_play else "Locked",80,565,340,game.start_story.bind(i),true).disabled = not ready_to_play
	button("Back",434,565,125,home)

func overlay(title,paused):
	if not paused:
		results(title)
		return
	backdrop()
	text_at(title,78,149,50)
	text_at(NAMES[game.role]+"    /    "+("Developer lab" if game.lab else "Depth "+str(game.depth)),80,229,22,GOLD)
	button("Resume",80,291,360,game.unpause,true)
	button("Return to lab" if game.lab else "Save and return to menu",80,353,360,open_lab if game.lab else game.leave)
	button("Detailed stats   /   "+("On" if game.ledger.record.details else "Off"),80,415,360,toggle_details)
	button("Records",80,477,170,game.ledger.toggle)
	button("Settings",260,477,180,open_audio)
	if game.lab:
		button("Main menu",80,539,360,game.leave)
	else:
		text_at("Resume from your last room checkpoint.",80,550,16,GOLD)

func toggle_details():
	game.toggle_stats()
	overlay("Paused",true)

func results(title):
	backdrop()
	var shade = ColorRect.new()
	shade.size = Vector2(1280,720)
	shade.color = Color("120913d9")
	panel.add_child(shade)
	text_at("DEVELOPER LAB" if game.lab else "MARROWWAKE    /    RUN RECORD",79,58,18,GOLD)
	var heading = "TEST CLEAR" if game.lab and game.lab_enemy!="" else "VICTORY"
	text_at(heading if game.hp>0 else "DEFEAT",76,121,67,IVORY if game.hp>0 else Color("ff7770"))
	text_at(title.trim_prefix("Test clear   /   ")+"    /    "+NAMES[game.role],80,219,21,GOLD)
	var lines = ["Time    %02d:%02d"%[int(game.elapsed/60),int(game.elapsed)%60],
		"Depth    %d    /    %s"%[game.depth,game.DEPTHS[game.depth-1]],"Kills    %d"%game.kills,
		"Damage dealt    %.1f"%game.dealt,"Damage taken    %d"%game.taken,"Experience    %d"%game.xp]
	for j in lines.size():
		text_at(lines[j],80,286+40*j,20)
	text_at("Items collected    /    %d"%game.history.size(),621,127,24,GOLD)
	var scroll = ScrollContainer.new()
	scroll.position = Vector2(620,190)
	scroll.size = Vector2(587,375)
	panel.add_child(scroll)
	var grid = GridContainer.new()
	grid.columns = 2
	scroll.add_child(grid)
	var counts = {}
	for title_key in game.history:
		counts[title_key] = counts.get(title_key,0)+1
	for key in counts:
		var row = HBoxContainer.new()
		row.custom_minimum_size = Vector2(269,40)
		var art = TextureRect.new()
		art.texture = game.ledger.thumbnail(key)
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.custom_minimum_size = Vector2(36,36)
		row.add_child(art)
		var line = Label.new()
		line.add_theme_font_size_override("font_size",16)
		line.text = key+("   x%d"%counts[key] if counts[key]>1 else "")
		line.add_theme_color_override("font_color",IVORY if key in game.items else GOLD)
		row.add_child(line)
		grid.add_child(row)
	button("Retry   /   R",80,594,270,game.restart,true)
	button("Lab" if game.lab else "Main menu",366,594,215,open_lab if game.lab else game.leave)
	button("Records",597,594,190,game.ledger.toggle)

var lab_depth = 1
var lab_role = 0
var lab_enemy = 0
var lab_items := []
var lab_pocket := 0

func picker(options,index,x,action,y=139):
	var opt = OptionButton.new()
	for option in options:
		opt.add_item(option)
	opt.selected = index
	opt.position = Vector2(x,y)
	opt.size = Vector2(343,45)
	opt.item_selected.connect(action)
	panel.add_child(opt)

func lab_marker(checked:bool):
	var icon = Image.create(16,16,false,Image.FORMAT_RGBA8)
	icon.fill(GOLD if checked else Color("ad8b70"))
	icon.fill_rect(Rect2i(1,1,14,14),Color("342332"))
	if checked:
		for i in 5:
			icon.fill_rect(Rect2i(3+i,7-i,10-2*i,2+2*i),IVORY)
	return ImageTexture.create_from_image(icon)

func open_lab():
	game.state = "lab_setup"
	backdrop()
	var bg = ColorRect.new()
	bg.color = Color("100a12f8")
	bg.size = Vector2(1280,720)
	panel.add_child(bg)
	text_at("Developer lab",78,36,39)
	text_at("No checkpoint or Records writes. Choose one active relic and any passives.",80,95,16,GOLD)
	var pockets = ["Empty pocket"]+game.omens.GLYPHS.keys().map(func(t):return ("Tarot   /   " if t in game.omens.CARDS else "Rune   /   ")+t)
	picker(pockets,lab_pocket,840,func(j):lab_pocket=j,56)
	picker(game.DEPTHS,lab_depth-1,80,func(j):lab_depth=j+1)
	picker(NAMES,lab_role,460,func(j):lab_role=j)
	picker(["Full floor"]+lab_options().slice(1).map(func(t):return game.ledger.Catalog.title(t) if t in game.ledger.beasts else t),lab_enemy,840,func(j):lab_enemy=j)
	var list = ScrollContainer.new()
	list.position = Vector2(76,198)
	list.size = Vector2(1148,399)
	list.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(list)
	var grid = GridContainer.new()
	grid.columns = 6
	grid.add_theme_constant_override("h_separation",6)
	grid.add_theme_constant_override("v_separation",4)
	list.add_child(grid)
	var boxes = {}
	var on_icon = lab_marker(true)
	var off_icon = lab_marker(false)
	for key in game.GIFTS_FPS:
		var box = CheckBox.new()
		box.add_theme_icon_override("checked",on_icon)
		box.add_theme_icon_override("unchecked",off_icon)
		box.text = key
		box.tooltip_text = game.GIFTS_FPS[key]
		box.button_pressed = key in lab_items
		box.custom_minimum_size = Vector2(181,28)
		box.add_theme_font_size_override("font_size",15)
		box.add_theme_color_override("font_pressed_color",GOLD)
		box.toggled.connect(lab_pick.bind(key,boxes))
		boxes[key] = box
		grid.add_child(box)
	button("Start test",80,611,315,run_lab,true)
	button("Clear relics",415,611,218,clear_lab)
	button("Main menu",653,611,225,game.leave)

func clear_lab():
	lab_items.clear()
	lab_pocket = 0
	open_lab()

func lab_pick(on,key,boxes):
	if on:
		if key in game.Plan.ACTIVE:
			for old in game.Plan.ACTIVE:
				if old!=key:
					boxes[old].button_pressed = false
		lab_items.append(key)
	else:
		lab_items.erase(key)

func lab_options():
	return ["","Heart Gallery"]+preload("switchboard.gd").TITLES+game.Plan.LAB_ROOMS+game.ledger.beasts+game.Plan.Formations.TITLES

func run_lab():
	var tests = lab_options()
	var pocket = "" if lab_pocket==0 else game.omens.GLYPHS.keys()[lab_pocket-1]
	game.start_lab(lab_role,lab_depth,tests[lab_enemy],lab_items.duplicate(),pocket)

var audio_origin := ""

func open_audio():
	audio_origin = game.state
	game.state = "audio"
	settings_panel()

func settings_panel():
	backdrop()
	var shade = ColorRect.new()
	shade.position = Vector2(49,87)
	shade.size = Vector2(1182,572)
	shade.color = Color("110b14f5")
	panel.add_child(shade)
	text_at("Settings",80,103,42)
	text_at("SOUND",82,185,18,GOLD)
	text_at("CAMERA  /  ACCESSIBILITY",670,185,18,GOLD)
	var settings = game.settings
	var row = 0
	for bus in game.score.levels:
		var y = 229+row*56
		text_at(bus,80,y,19)
		var slider = HSlider.new()
		slider.position = Vector2(205,y)
		slider.size = Vector2(307,29)
		slider.value = game.score.levels[bus]
		panel.add_child(slider)
		var value = text_at(str(int(slider.value))+"%",534,y,19,GOLD)
		slider.value_changed.connect(change_level.bind(bus,value))
		if row==0:
			slider.grab_focus()
		row += 1
	# Nest camera controls so keyboard navigation and audio focus are independent.
	var controls = Control.new()
	controls.position = Vector2(847,229)
	controls.size = Vector2(244,280)
	panel.add_child(controls)
	row = 0
	for spec in [["look","Sensitivity",10,300,"%"],["fov","Field of view",60,105,""],["bob","Head motion",0,100,"%"],["flash","Shot / hit flash",0,100,"%"],["reticle","Crosshair size",14,40,""]]:
		var y = 229+row*56
		text_at(spec[1],670,y,18)
		var slider = HSlider.new()
		slider.position.y = row*56
		slider.size = Vector2(244,29)
		slider.min_value = spec[2]
		slider.max_value = spec[3]
		slider.value = settings.values[spec[0]]
		controls.add_child(slider)
		var value = text_at(str(int(slider.value))+spec[4],1110,y,18,GOLD)
		slider.value_changed.connect(adjust_view.bind(spec[0],value,spec[4]))
		row += 1
	text_at("DISPLAY",82,405,18,GOLD)
	for spec in [["fullscreen","Fullscreen",80,449],["sync","VSync",335,449],["invert","Invert Y axis",670,511]]:
		var toggle = CheckButton.new()
		toggle.text = spec[1]
		toggle.position = Vector2(spec[2],spec[3])
		toggle.size = Vector2(222,40)
		toggle.add_theme_font_size_override("font_size",18)
		toggle.button_pressed = settings.values[spec[0]]
		toggle.toggled.connect(settings.change.bind(spec[0],game))
		panel.add_child(toggle)
	text_at("Frame limit",80,516,19)
	var limit = OptionButton.new()
	limit.position = Vector2(231,508)
	limit.size = Vector2(278,42)
	for cap in settings.CAPS:
		limit.add_item(str(cap)+" FPS" if cap else "Unlimited")
	limit.selected = settings.CAPS.find(settings.values.cap)
	limit.item_selected.connect(func(i):settings.change(settings.CAPS[i],"cap",game))
	panel.add_child(limit)
	text_at("3D scale",911,517,18)
	var resolution = OptionButton.new()
	resolution.position = Vector2(1020,508)
	resolution.size = Vector2(154,42)
	for percent in settings.SCALES:
		resolution.add_item(str(percent)+"%")
	resolution.selected = settings.SCALES.find(settings.values.scale)
	resolution.item_selected.connect(func(i):settings.change(settings.SCALES[i],"scale",game))
	panel.add_child(resolution)
	button("Back",80,582,205,close_audio,true)
	button("Test SFX",305,582,205,game.score.effect.bind("item"))
	button("Reset settings",931,582,246,reset_options)
	if settings.failed:
		text_at("Settings could not be saved",555,595,16,GOLD)

func adjust_view(v,key,label,unit):
	game.settings.change(int(v),key,game)
	label.text = str(int(v))+unit

func reset_options():
	game.settings.reset(game)
	for k in ["Master","Music","SFX"]:
		game.score.set_volume(k,{"Master":85,"Music":65,"SFX":85}[k])
	settings_panel()

func change_level(percent,bus,label):
	game.score.set_volume(bus,int(percent))
	label.text = str(int(percent))+"%"

func close_audio():
	game.settings.save()
	if game.settings.failed and game.settings.dirty:
		game.settings.dirty = false
		settings_panel()
		return
	if audio_origin=="pause":
		game.state = "pause"
		overlay("Paused",true)
	else:
		home()
