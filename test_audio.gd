extends SceneTree

func _initialize():
	run.call_deferred()

func check_position(player:AudioStreamPlayer, start:float, delay:=0.18):
	await create_timer(delay).timeout
	var position := player.get_playback_position()
	assert(player.playing and position>=start-0.05 and position<start+1.0,
		"%s expected playback near %.2f, got %.2f" % [player.stream.resource_path,start,position])

func run():
	change_scene_to_file("res://fps.tscn")
	await scene_changed
	var game = current_scene
	var score = game.score
	score.config_path = "res://.godot/audio-test.cfg"
	assert(score.track==score.MENU)
	assert(score.FLOORS.size()==game.DEPTHS.size())
	var tracks = score.titles()
	assert(tracks.size()==23 and score.special_rooms().size()==11)
	var seen := {}
	# Let the first rendered frame finish compiling before timing audio seeks.
	if score.playback:
		await process_frame
		await process_frame
	for title in tracks:
		score.change_track(title)
		var song = score.players[0].stream
		assert(score.track==title and song and song.loop and not seen.has(song.resource_path))
		assert(song.resource_path=="res://audio/music/%s.ogg"%title)
		assert(song.get_length()>=(35.0 if title in score.FLOORS else 18.0))
		if title==score.MENU or title in score.FLOORS:
			assert(is_zero_approx(song.loop_offset))
		else:
			assert(song.loop_offset>=2.0 and song.loop_offset<=7.0)
		seen[song.resource_path] = true
		if score.playback:
			score.players[0].seek(song.get_length()-0.12)
			await check_position(score.players[0],song.loop_offset,0.35)
	assert(seen.size()==23)
	for d in range(1,11):
		score.enter_room(d,"",false)
		assert(score.track==score.FLOORS[d-1] and score.players[0].pitch_scale==1.0)
		if d in [1,2,10]:
			assert(score.players[0].bus==score.EARLY_MIXES[d])
			var bus = AudioServer.get_bus_index(score.players[0].bus)
			assert(AudioServer.get_bus_send(bus)=="Music" and AudioServer.get_bus_effect_count(bus)>0)
		else:
			assert(score.players[0].bus=="Music")
		score.enter_room(d,"",true)
		assert(score.track==(score.BOSS if d<9 else (score.REFLECTION if d==9 else score.FLOORS[9])))
	for mode in score.ROOMS.keys()+score.SHRINES.keys():
		score.enter_room(3,mode,false)
		assert(score.track==score.special_rooms()[mode])
		assert(score.players[0].bus=="Music" and score.players[0].pitch_scale==1.0)
		if score.playback and mode in score.SHRINES:
			await check_position(score.players[0],0.0)
			score.change_track(score.MENU)
			score.enter_room(3,mode,false,false,false,true)
			assert(score.track==score.SHRINES[mode])
			await check_position(score.players[0],score.players[0].stream.loop_offset)
	score.enter_room(3,"Challenge Room",false,true)
	assert(score.track==score.CHALLENGE)
	var first_wave = score.players[0]
	score.enter_room(3,"Challenge Room",false,true)
	assert(score.players[0]==first_wave)
	score.enter_room(3,"Challenge Room",false)
	assert(score.track==score.ROOMS["Challenge Room"])
	if score.playback:
		await check_position(score.players[0],score.players[0].stream.loop_offset)
	score.enter_room(3,"",false,false,true)
	assert(score.track==score.PUZZLE)
	score.enter_room(1,"",false)
	score.enter_room(5,"",false)
	assert(score.players[0].bus=="Music" and score.players[0].pitch_scale==1.0)
	assert(score.floor_position==0.0)
	score.change_track(score.MENU)
	score.preview(score.BOSS)
	score.players[0].stream_paused = true
	score.preview(score.PUZZLE)
	assert(score.track==score.PUZZLE and not score.players[0].stream_paused)
	score.players[0].stream_paused = true
	score.end_preview()
	assert(score.track==score.MENU and not score.players[0].stream_paused)
	print("PASS: 23 unique loops, floor mixes, boss, 11 special themes and jukebox")
	if score.playback:
		score.enter_room(1,"",false)
		await create_timer(1.0).timeout
		var point = score.players[0].get_playback_position()
		assert(point>0.1 and not score.players[1].playing)
		score.enter_room(1,"Shop",false)
		assert(score.floor_position>=point)
		var marker = score.floor_position
		score.enter_room(1,"Challenge Room",false)
		score.enter_room(1,"Challenge Room",false,true)
		await create_timer(0.9).timeout
		assert(score.floor_position==marker and not score.players[1].playing)
		score.enter_room(1,"",false)
		await create_timer(0.9).timeout
		assert(score.players[0].get_playback_position()>=point)
		var original = score.players[0]
		score.enter_room(1,"",true)
		score.enter_room(1,"",false)
		assert(score.players[0]==original)
		await create_timer(0.9).timeout
		assert(score.players[0].playing and not score.players[1].playing)
		print("PASS: 23 playback loops, 12 one-shot intros, shrine saves, wave clear, rapid crossfades and floor resume")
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
