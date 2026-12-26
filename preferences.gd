extends RefCounted

const DEFAULTS = {"look":100,"fov":77,"bob":100,"flash":100,"invert":false,"fullscreen":false,"sync":true,"cap":0,"reticle":22,"scale":100}
const SCALES = [100,85,70,55]
const CAPS = [0,30,60,90,120,144,165,240]
var values = DEFAULTS.duplicate()
var path = "user://view.cfg"
var dirty = false
var failed = false

func load_options(g):
	var cfg = ConfigFile.new()
	if cfg.load(path)==OK:
		for k in DEFAULTS:
			var v = cfg.get_value("view",k,DEFAULTS[k])
			if typeof(v)==typeof(DEFAULTS[k]):
				values[k] = v
	values.look = clampi(values.look,10,300)
	values.fov = clampi(values.fov,60,105)
	values.bob = clampi(values.bob,0,100)
	values.flash = clampi(values.flash,0,100)
	values.reticle = clampi(values.reticle,14,40)
	if values.scale not in SCALES:
		values.scale = 100
	if values.cap not in CAPS:
		values.cap = 0
	apply(g)

func apply(g):
	if is_instance_valid(g.gun):
		g.cam.fov = values.fov
	g.get_viewport().scaling_3d_scale = values.scale/100.0
	g.cross.add_theme_font_size_override("font_size",values.reticle)
	if DisplayServer.get_name()=="headless" or g.testing or g.auto_run or g.photo:
		return
	Engine.max_fps = values.cap
	var target = Window.MODE_FULLSCREEN if values.fullscreen else Window.MODE_WINDOWED
	if values.fullscreen!=(g.get_window().mode in [Window.MODE_FULLSCREEN,Window.MODE_EXCLUSIVE_FULLSCREEN]):
		g.get_window().mode = target
	var vs = DisplayServer.VSYNC_ENABLED if values.sync else DisplayServer.VSYNC_DISABLED
	if DisplayServer.window_get_vsync_mode()!=vs:
		DisplayServer.window_set_vsync_mode(vs)

func change(v,key,g):
	values[key] = v
	dirty = true
	apply(g)

func save():
	if not dirty:
		return
	var cfg = ConfigFile.new()
	for k in DEFAULTS:
		cfg.set_value("view",k,values[k])
	failed = cfg.save(path)!=OK
	dirty = failed

func reset(g):
	values = DEFAULTS.duplicate()
	dirty = true
	apply(g)
