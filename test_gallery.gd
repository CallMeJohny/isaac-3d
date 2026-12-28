extends SceneTree

var game
var sheet := Image.create_empty(1280,1440,false,Image.FORMAT_RGB8)

func _initialize():
	run.call_deferred()

func photo(i,title):
	await process_frame
	await RenderingServer.frame_post_draw
	var pic := root.get_texture().get_image()
	pic.convert(Image.FORMAT_RGB8)
	pic.save_png("res://.godot/"+title+".png")
	pic.resize(640,360,Image.INTERPOLATE_LANCZOS)
	sheet.blit_rect(pic,Rect2i(0,0,640,360),Vector2i(i%2*640,floori(i/2.0)*360))
	print(title," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," triangles ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))

func run():
	change_scene_to_file("res://fps.tscn")
	await scene_changed
	game = current_scene
	game.set_physics_process(false)
	game.testing = true
	game.save_path = "res://.godot/gallery-test.save"
	seed(176)
	game.begin(0)
	game.ui.visible = false
	game.map_ui.visible = false
	game.eye_ui.visible = false
	game.gun.visible = false
	var boss = game.dungeon.find_key(game.dungeon.values().filter(func(c):return c.type==6)[0])
	var regular = "--regular" in OS.get_cmdline_user_args()
	var closeup = "--close" in OS.get_cmdline_user_args()
	var prefix = "hall" if regular else "guardian"
	if closeup:
		prefix = "creature"
	var halls = "--interiors" in OS.get_cmdline_user_args()
	if halls:
		prefix = "interior"
		sheet = Image.create_empty(1280,720,false,Image.FORMAT_RGB8)
	for i in (4 if halls else 8):
		game.depth = mini(i+1,7)
		game.here = Vector2i.ZERO if regular else boss
		if i==7:
			game.Plan.reveal_shrine(game.dungeon,boss,0.5,Vector2(0,1))
			game.here = game.dungeon.find_key(game.dungeon.values().filter(func(c):return c.mode=="Devil Room")[0])
		game.room = game.dungeon[game.here].type
		if halls:
			game.depth = 1
			game.here = boss
			game.room = i+2
			var cell = game.dungeon[game.here]
			cell.type = game.room
			cell.variant = i
			cell.shape = Vector3(1.08,1,3) if i%2 else Vector3(1.65,1,1.65)
			cell.done = true
			cell.erase("trial")
		game.entry = Vector2i.ZERO
		game.chamber()
		game.cam.position = Vector3(0,1.64,game.bounds.z-1.6)
		game.cam.look_at(Vector3(0,1.98,0))
		if closeup and i<7:
			game.cam.position = Vector3(0,1.57,4.0)
			game.cam.look_at(Vector3(0,1.44,0))
		for e in game.foes:
			e.node.look_at(Vector3(game.cam.position.x,e.node.position.y,game.cam.position.z),Vector3.UP,true)
		if "--measure" in OS.get_cmdline_user_args() and i in [2,7]:
			for j in 15:
				await process_frame
			var start := Time.get_ticks_usec()
			for j in 90:
				await process_frame
			print("Stationary FPS ",i+1," ",90000000.0/(Time.get_ticks_usec()-start))
		await photo(i,prefix+str(i+1))
	sheet.save_png("res://.godot/"+prefix+"s.png")
	for voice in game.score.players+game.score.voices:
		voice.stop()
	await create_timer(.35).timeout
	quit()
