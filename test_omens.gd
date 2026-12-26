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

func cast(title,allowed=true):
	o.pocket = title
	press(KEY_F)
	assert(o.pocket==("" if allowed else title),title)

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
	assert(o.CARDS.size()==9 and o.RUNES.size()==9)
	for title in o.CARDS.keys()+o.RUNES.keys():
		assert(not o.GLYPHS[title].is_empty() and not o.describe(title).is_empty())
		var model = preload("omens.gd").new()
		model.place({arena=game.arena,here=Vector2i.RIGHT},{sigil=title})
		model.pickup.queue_free()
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
	assert(not game.unlocked)
	cast("The Moon",false)
	cast("The Magician",false)
	game.receive("Storm Bell")
	game.recharge = 2
	game.skill_left = 4
	game.keys = 0
	game.bombs = 0
	game.hp -= 1
	game.remember()
	cast("Etching",false)
	cast("The Magician")
	cast("Gale")
	assert(game.skill_left==0 and game.recharge==0)
	cast("Gale",false)
	cast("The Tower")
	assert(game.bombs==3)
	var coins = game.coins
	cast("Justice")
	assert(game.keys==1 and game.bombs==4 and game.coins==coins+1)
	cast("Etching")
	assert(game.keys==2 and game.bombs==6)
	cast("Wheel of Fortune")
	assert(game.coins>=coins+3 and game.coins<=coins+6)
	coins = game.coins
	var health = game.foes[0].hp
	cast("The Sun")
	assert(game.foes[0].hp<health and game.hp==game.cap)
	cast("Pestilence")
	assert(game.foes.all(func(e):return e.poison>=4))
	cast("Mirrorwake")
	assert(game.reflect==4)
	cast("Splinter")
	assert(game.bolts.size()==8 and game.bolts.all(func(b):return b.seek and b.child))
	before = game.cam.position
	cast("Passage")
	assert(game.cam.position.distance_to(before)>=5)
	game.resume_save()
	assert(o.pocket=="" and game.skill_left==0 and game.recharge==0)
	assert(game.hp==game.cap and game.foes[0].hp==health)
	assert(game.coins==coins and game.keys==2 and game.bombs==6)
	game.here = Vector2i.ZERO
	game.room = 1
	game.chamber()
	cast("Passage",false)
	cast("Splinter",false)
	cast("The Moon")
	game.resume_save()
	assert(o.pocket=="" and game.bombs==7 and game.features.wall)
	var d = game.dungeon[game.here].crack
	game.dungeon[game.here].done = true
	game.chamber()
	game.cam.position = game.features.wall.position-game.world(d)+Vector3.UP*game.eye_height()
	press(KEY_B)
	game.spoils.tick(game,Vector3.ZERO,2)
	assert(game.dungeon.has(game.here+d))
	cast("The Moon",false)
	o.pocket = ""
	game.enter_door(d)
	assert(o.pickup and game.dungeon[game.here].sigil in o.RUNES)
	press(KEY_E)
	game.interact(o.pickup.position)
	game.resume_save()
	assert(o.pocket in o.RUNES and o.pickup==null)
	for voice in game.score.players+game.score.voices:
		voice.stop()
	if game.score.playback:
		await create_timer(.4).timeout
	print("PASS: 9 tarot cards, 9 runes, curse effects, swaps, combat saves and secret rewards")
	quit()
