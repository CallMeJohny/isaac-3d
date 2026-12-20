extends CanvasLayer

const M = preload("models.gd")
const NAMES = ["Kajícník","Šelma","Strážkyně"]
const TRAITS = ["12 srdcí   •   Stálá palba   •   Začíná s Trnem","8 srdcí   •   Rychlá palba a pohyb   •   Začíná s Upírem","10 srdcí   •   Silnější zásahy   •   Začíná s Mrazem"]
const ACCENT = ["e2af6d","ee4b3b","81dbff"]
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
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _process(dt):
	time += dt
	if is_instance_valid(figure):
		figure.rotation.y = -0.46+sin(time*0.9)*0.18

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
		b.add_theme_stylebox_override(k,style)
	b.pressed.connect(action)
	panel.add_child(b)
	return b

func backdrop():
	for n in panel.get_children():
		n.queue_free()
	visible = true
	game.ui.visible = false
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
	text_at("K   R   V   A   V   Á       K   R   Y   P   T   A" if game.state!="menu" else "P   O   D       K   A   T   E   D   R   Á   L   O   U",80,66,16,GOLD)

func portrait(i):
	if is_instance_valid(figure):
		figure.free()
	figure = M.build("hero")
	game.arena.add_child(figure)
	figure.position = Vector3(1.63,0,0.3)
	figure.scale = Vector3.ONE*2.0
	var body = figure.get_child(0)
	for n in body.get_children():
		if n.position.y>1:
			n.rotation.x = 0.01
	var c = ACCENT[i]
	for side in [-1,1]:
		if i==1:
			M.part(body,c,side*0.38,1.51,0,0.12,0.33,0.11,0.24,true).rotation.z = -side*0.55
		elif i==2:
			for j in 4:
				M.part(body,c,side*(0.39+j*0.068),0.72+j*0.07,0.08,0.055,0.22,0.08,0.42,true).rotation.z = -side*0.63
		M.box(body,c,side*0.28,0.49,0.33,0.044,0.42,0.05,0.4).rotation.z = -side*0.28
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
	ring.position = Vector3(0,1.06,-0.36)
	for j in 24:
		var a = TAU*j/24
		M.box(figure,c,sin(a)*0.78,1.06+cos(a)*0.78,-0.36,0.018,0.07 if j%3 else 0.18,0.022,0.6).rotation.z = -a

func home():
	game.state = "menu"
	backdrop()
	game.cam.position = Vector3(0,1.88,4.35)
	game.cam.rotation = Vector3.ZERO
	game.cam.fov = 58
	portrait(chosen)
	text_at("KRVAVÁ",76,123,76)
	text_at("KRYPTA",76,197,86,Color("d53043"))
	text_at("Šest síní pod katedrálou. Jeden život.",82,315,19,GOLD)
	button("Nový běh",80,386,360,select.bind(0),true)
	var saved = game.read_save()
	var caption = "Pokračovat"
	if saved.size():
		caption += "   ·   "+NAMES[saved.role]+"   /   "+str(saved.room)
	button(caption,80,450,360,game.resume_save).disabled = saved.is_empty()
	button("Ukončit hru",80,514,360,get_tree().quit)
	text_at("WASD    Pohyb      /      Myš    Palba      /      Mezerník    Úskok      /      Esc    Pauza",82,653,15,GOLD)

func select(i):
	chosen = i
	backdrop()
	portrait(i)
	text_at("Vyber postavu",78,124,48)
	for j in 3:
		button(NAMES[j],80,226+j*63,340,select.bind(j),j==i)
	text_at(TRAITS[i],80,434,18,Color(ACCENT[i]))
	text_at("Nový běh nahradí uloženou pozici." if game.read_save().size() else "Postup se ukládá při vstupu do síně.",80,479,16,GOLD)
	button("Vstoupit do krypty",80,550,340,game.begin.bind(i),true)
	button("Zpět",434,550,125,home)

func overlay(title,paused):
	backdrop()
	text_at(title,78,149,50)
	text_at(NAMES[game.role]+"    /    Síň "+str(game.room)+" ze 6",80,229,22,GOLD)
	if paused:
		button("Zpět do hry",80,321,360,game.unpause,true)
		button("Uložit a vrátit se do nabídky",80,386,360,game.leave)
		text_at("Pokračování obnoví začátek aktuální síně.",80,460,17,GOLD)
	else:
		button("Nový běh",80,321,360,game.restart,true)
		button("Hlavní nabídka",80,386,360,game.leave)
