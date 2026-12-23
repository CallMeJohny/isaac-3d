extends SceneTree

var game
var o

func _initialize():
	run.call_deferred()

func press(key):
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.pressed = true
	game._input(event)

func capture(title):
	if "--capture" not in OS.get_cmdline_user_args():
		return
	game.refresh()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.godot/"+title+".png")

func run():
	change_scene_to_file("res://fps.tscn")
	await scene_changed
	game = current_scene
	game.set_physics_process(false)
	game.testing = true
	game.save_path = "res://.godot/omens-test.save"
	seed(452)
	game.begin(0)
	o = game.omens
	assert(o.curse=="" and o.pickup)
	var pos = o.pickup.position
	var initial = game.dungeon[game.here].sigil
	press(KEY_E)
	game.interact(pos)
	assert(o.pocket==initial and o.pickup==null)
	game.resume_save()
	assert(o.pocket==initial and o.pickup==null)
	game.descend()
	assert(o.curse!="" and o.pocket==initial and o.pickup)
	var next = game.dungeon[game.here].sigil
	press(KEY_E)
	game.interact(o.pickup.position)
	game.resume_save()
	assert(o.pocket==next and game.dungeon[game.here].sigil==initial)
	o.curse = "Black Mist"
	var fog = o.fog.fog_density
	o.tick(game,2.1)
	assert(o.fog.fog_density==fog)
	game.cam.rotation.x = 0.06
	await capture("curse-alert")
	o.tick(game,2)
	o.tick(game,2)
	assert(o.fog.fog_density>fog)
	await capture("curse-mist")
	o.pocket = "Absolution"
	press(KEY_F)
	assert(o.curse=="" and o.pocket=="" and o.fog.fog_density==fog)
	game.resume_save()
	assert(o.curse=="")
	o.pocket = "The Chalice"
	press(KEY_F)
	assert(o.pocket!="")
	game.hp -= 2
	press(KEY_F)
	assert(game.hp==game.cap and o.pocket=="")
	o.pocket = "The Locksmith"
	var keys = game.keys
	press(KEY_F)
	assert(game.keys==keys+2 and o.pocket=="")
	o.pocket = "The Bastion"
	press(KEY_F)
	assert(game.guard==5 and o.pocket=="")
	game.here = game.dungeon.keys().filter(func(p):return game.dungeon[p].type==6)[0]
	game.room = 6
	game.chamber()
	o.curse = "Dislocation"
	o.warning = 4
	o.shift = 1
	var before = game.cam.position
	o.tick(game,3)
	assert(game.cam.position==before and o.shift==1)
	o.tick(game,1)
	o.tick(game,1)
	assert(game.cam.position.distance_to(before)>=5 and game.guard>=1.25)
	assert(game.wall_limit(game.cam.position,0.5).is_equal_approx(game.cam.position))
	o.pocket = "Reversal"
	press(KEY_F)
	assert(o.pocket!="")
	game.fire_hostile(Vector3.UP,game.cam.position,"wick",3)
	press(KEY_F)
	assert(o.pocket=="" and game.shots.is_empty() and game.bolts.size()==3)
	o.pocket = "Stillness"
	press(KEY_F)
	assert(game.sun_time==5 and o.pocket=="")
	game.resume_save()
	assert(o.pocket=="")
	for voice in game.score.players+game.score.voices:
		voice.stop()
	if game.score.playback:
		await create_timer(.4).timeout
	print("PASS: ward, keys, healing, reflection, freeze, cleansing, warning, warp, swap and resume")
	quit()
