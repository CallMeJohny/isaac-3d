extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	change_scene_to_file("res://fps.tscn")
	await scene_changed
	var game = current_scene
	var score = game.score
	score.config_path = "res://.godot/audio-test.cfg"
	assert(score.track==score.MENU)
	assert(score.FLOORS.size()==game.DEPTHS.size())
	var tracks = [score.MENU,score.BOSS,"a_sea_without_light"]+score.SHRINES.values()
	for floor_theme in score.FLOORS:
		if floor_theme not in tracks:
			tracks.append(floor_theme)
	var seen := {}
	for title in tracks:
		score.change_track(title)
		var song = score.players[0].stream
		assert(song.loop and song.get_length()>35 and not seen.has(song.resource_path))
		seen[song.resource_path] = true
		if score.playback:
			score.players[0].seek(song.get_length()-0.12)
			await create_timer(0.35).timeout
			assert(score.players[0].playing and score.players[0].get_playback_position()<1)
	assert(seen.size()==11)
	for d in [1,2]:
		score.enter_room(d,"",false)
		assert(score.track!=["a_sea_without_light","afterglass"][d-1])
		assert(score.players[0].bus==game.DEPTHS[d-1])
		assert(score.players[0].pitch_scale<1 if d==1 else score.players[0].pitch_scale>1)
		var bus = AudioServer.get_bus_index(score.players[0].bus)
		assert(AudioServer.get_bus_send(bus)=="Music" and AudioServer.get_bus_effect_count(bus)>0)
		score.enter_room(d,"",true)
		assert(score.players[0].bus=="Music" and score.players[0].pitch_scale==1.0)
	score.enter_room(1,"",false)
	score.enter_room(5,"",false)
	assert(score.players[0].bus=="Music" and score.players[0].pitch_scale==1.0)
	assert(score.floor_position==0.0)
	if score.playback:
		score.enter_room(1,"",false)
		await create_timer(1.0).timeout
		var point = score.players[0].get_playback_position()
		assert(point>0.1 and not score.players[1].playing)
		score.enter_room(1,"",true)
		assert(score.floor_position>=point)
		score.enter_room(1,"",false)
		await create_timer(0.2).timeout
		assert(score.players[0].get_playback_position()>=point)
		print("PASS: 11 playback loops, crossfade and floor resume")
	for cue in score.GAINS:
		assert(score.samples[cue] is AudioStreamWAV)
		assert(score.samples[cue].get_length()>0.1)
		score.effect(cue)
	assert(score.voices.size()==16)
	game.menu.open_audio()
	await process_frame
	var values = [73,41,0]
	var index := 0
	for child in game.menu.panel.get_children():
		if child is HSlider:
			child.value = values[index]
			index += 1
	assert(index==3)
	assert(AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")))
	assert(is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(0)),0.73))
	game.settings.path = "res://.godot/preferences-test.cfg"
	for spec in [["look",160],["fov",96],["invert",true],["flash",20],["bob",0],["cap",90],["scale",70]]:
		game.settings.change(spec[1],spec[0],game)
	game.menu.close_audio()
	var prefs = preload("preferences.gd").new()
	prefs.path = game.settings.path
	prefs.load_options(game)
	assert(prefs.values.look==160 and prefs.values.fov==96 and prefs.values.invert and prefs.values.bob==0 and prefs.values.flash==20 and prefs.values.cap==90)
	assert(prefs.values.scale==70 and is_equal_approx(game.get_viewport().scaling_3d_scale,0.7))
	prefs.reset(game)
	assert(prefs.values.fov==77 and not prefs.values.invert)
	assert(game.state=="menu")
	score.toggle_music()
	var reloaded = preload("score.gd").new()
	reloaded.config_path = score.config_path
	game.add_child(reloaded)
	assert(reloaded.levels=={"Master":73,"Music":0,"SFX":0})
	reloaded.toggle_music()
	assert(reloaded.levels.Music==41)
	assert(not AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")))
	reloaded.queue_free()
	game.state = "pause"
	game.menu.open_audio()
	game.menu.close_audio()
	assert(game.state=="pause")
	print("Audio OK: ",score.samples.size()," cues, settings, F8, menu and pause")
	if score.playback:
		for voice in score.voices+score.players+reloaded.players:
			voice.stop()
		await create_timer(0.3).timeout
	quit()
