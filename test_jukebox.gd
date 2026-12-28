extends SceneTree

func _initialize():
	run.call_deferred()

func press(room,code:Key):
	var key := InputEventKey.new()
	key.keycode = code
	key.pressed = true
	room._input(key)

func click(room,x:int,y:int):
	var mouse := InputEventMouseButton.new()
	mouse.position = Vector2(x,y)
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.pressed = true
	room._gui_input(mouse)
	mouse.pressed = false
	room._gui_input(mouse)

func run():
	change_scene_to_file("res://fps.tscn")
	await scene_changed
	var g = current_scene
	var score = g.score
	var levels = score.levels.duplicate()
	var records = g.ledger.record.duplicate(true)
	var room = g.menu.open_music()
	assert(g.state=="soundtrack" and room.tracks.size()==23 and room.places.size()==23)
	assert(score.track==score.FLOORS.front())
	press(room,KEY_LEFT)
	assert(room.tab==1 and score.track==score.SHRINES["Devil Room"])
	press(room,KEY_RIGHT)
	assert(room.tab==0 and room.current==0)
	click(room,286,530)
	var floor_point = room.elapsed
	assert(floor_point>0)
	for key in [KEY_I,KEY_L]:
		press(room,key)
		assert(room.elapsed==floor_point)
	click(room,980,90)
	assert(room.tab==1)
	click(room,734,150)
	assert(score.track==score.BOSS)
	press(room,KEY_1)
	press(room,KEY_RIGHT)
	assert(score.track==score.FLOORS.front())
	for i in room.tracks.size():
		room.choose(i)
		assert(score.track==room.tracks[i] and room.duration>0)
		assert(score.players[0].bus=="Music")
		if i>=room.split:
			press(room,KEY_L)
			assert(room.elapsed>0 and is_equal_approx(room.elapsed,score.players[0].stream.loop_offset))
			press(room,KEY_I)
			assert(is_zero_approx(room.elapsed) and room.current==i)
	if score.playback:
		await create_timer(.8).timeout
		press(room,KEY_L)
		await create_timer(.2).timeout
		var player = score.players[0]
		assert(absf(player.get_playback_position()-player.stream.loop_offset)<1)
		press(room,KEY_I)
		await create_timer(.2).timeout
		assert(player.playing and player.get_playback_position()<1)
		press(room,KEY_SPACE)
		assert(score.players[0].stream_paused)
		click(room,286,530)
		assert(absf(room.duration*.5-room.elapsed)<.1)
		press(room,KEY_SPACE)
		await create_timer(.3).timeout
		assert(absf(score.players[0].get_playback_position()-room.duration*.5)<1)
		press(room,KEY_SPACE)
	press(room,KEY_ESCAPE)
	assert(g.state=="menu" and score.track==score.MENU and not score.players[0].stream_paused)
	assert(g.ledger.record==records and score.levels==levels and score.current_depth==0)
	if score.playback:
		await create_timer(.9).timeout
		assert(score.players[0].playing and not score.players[1].playing)
		score.players[0].stop()
		await create_timer(.3).timeout
	print("PASS: soundtrack browser, 23 previews, intro and loop shortcuts, track navigation and menu restoration")
	quit()
