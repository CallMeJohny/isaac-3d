extends Node

const FLOORS = [
	"paper_lanterns", "iron_parade", "marrow_dance", "salt_and_static", "below_the_tide",
	"firewalk", "pulse_engine", "sleeping_synapses", "ward_at_dawn", "the_sky_opens"
]
const MENU := "before_the_wound"
const BOSS := "crown_of_teeth"
const REFLECTION := "amethyst"
const SHRINES := {"Angel Room":"featherlight", "Devil Room":"infernal_contract"}
const ROOMS := {
	"Shop":"copper_waltz", "Library":"ink_and_dust", "Gold Room":"sun_key",
	"Secret Room":"loose_stone", "Sacrifice":"red_votive",
	"Challenge Room":"the_wager"
}
const CHALLENGE := "last_stake"
const PUZZLE := "clockwork"
const EARLY_MIXES = {1:"Hollow House", 2:"Grayhold", 10:"Open Sky"}
var players: Array[AudioStreamPlayer] = []
var track := ""
var fade: Tween
var floor_position := 0.0
var current_depth := 0
var preview_origin := ""
var preview_position := 0.0
var playback := DisplayServer.get_name()!="headless" or "--test-playback" in OS.get_cmdline_user_args()

const GAINS = {
	"angel_spawn":-7, "devil_spawn":-9,
	"shot":-10, "hostile":-15, "impact":-11, "hurt":-7,
	"death":-12, "shriek":-14, "boss":-8, "warning":-10,
	"jump":-15, "land":-11, "stone":-9, "door":-9, "unlock":-9,
	"clear":-7, "hatch":-8, "heart":-8, "coin":-12, "key":-12,
	"item":-8, "active":-9, "shield":-9, "plate":-10, "crystal":-10, "ring":-11
}
var levels := {"Master":85, "Music":65, "SFX":85}
var config_path := "user://audio.cfg"
var samples := {}
var last_played := {}
var voices: Array[AudioStreamPlayer] = []
var variation := RandomNumberGenerator.new()
var restore_music := 65

func _ready():
	var config := ConfigFile.new()
	config.load(config_path)
	for bus in levels:
		if AudioServer.get_bus_index(bus)<0:
			AudioServer.add_bus()
			var index := AudioServer.bus_count-1
			AudioServer.set_bus_name(index,bus)
			AudioServer.set_bus_send(index,"Master")
		set_volume(bus,int(config.get_value("volume",bus,levels[bus])),false)
	configure_rooms()
	restore_music = clampi(int(config.get_value("volume","restore",restore_music)),1,100)
	for cue in GAINS:
		samples[cue] = load("res://audio/sfx/%s.wav" % cue)
	for i in 16:
		var voice := AudioStreamPlayer.new()
		voice.bus = "SFX"
		add_child(voice)
		voices.append(voice)
	for i in 2:
		var player := AudioStreamPlayer.new()
		player.bus = "Music"
		add_child(player)
		players.append(player)
	change_track(MENU)

func configure_rooms():
	# Separate sends let a boss fade in dry while the previous room rings out.
	for depth in EARLY_MIXES:
		var bus:String = EARLY_MIXES[depth]
		if AudioServer.get_bus_index(bus)>=0:
			continue
		AudioServer.add_bus()
		var i = AudioServer.bus_count-1
		AudioServer.set_bus_name(i,bus)
		AudioServer.set_bus_send(i,"Music")
		if depth==10:
			var space := AudioEffectReverb.new()
			space.room_size = 0.94
			space.wet = 0.17
			space.dry = 0.92
			AudioServer.add_bus_effect(i,space)
			var air := AudioEffectLowPassFilter.new()
			air.cutoff_hz = 1300
			AudioServer.add_bus_effect(i,air)
		elif depth==1:
			var veil := AudioEffectLowPassFilter.new()
			veil.cutoff_hz = 11500
			veil.resonance = 0.26
			AudioServer.add_bus_effect(i,veil)
			var hall := AudioEffectReverb.new()
			hall.room_size = 0.76
			hall.damping = 0.66
			hall.wet = 0.10
			hall.dry = 0.96
			AudioServer.add_bus_effect(i,hall)
		else:
			var eq := AudioEffectEQ6.new()
			var gains := [0.7,0.0,-1.0,-0.5,0.7,0.25]
			for band in gains.size():
				eq.set_band_gain_db(band,gains[band])
			AudioServer.add_bus_effect(i,eq)

func set_volume(bus:String, percent:int, persist := true):
	levels[bus] = clampi(percent,0,100)
	if bus=="Music" and levels[bus]>0:
		restore_music = levels[bus]
	var index := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_mute(index,levels[bus]==0)
	AudioServer.set_bus_volume_db(index,linear_to_db(maxi(1,levels[bus])/100.0))
	if persist:
		var config := ConfigFile.new()
		for key in levels:
			config.set_value("volume",key,levels[key])
		config.set_value("volume","restore",restore_music)
		if config.save(config_path)!=OK:
			push_warning("Unable to save audio levels")

func toggle_music():
	set_volume("Music",0 if levels.Music else restore_music)

func effect(cue:String):
	var now := Time.get_ticks_msec()
	if now-last_played.get(cue,-1000)<45:
		return
	last_played[cue] = now
	var voice := voices[0]
	for candidate in voices:
		if not candidate.playing:
			voice = candidate
			break
		if candidate.volume_db<voice.volume_db:
			voice = candidate
	voice.stream = samples[cue]
	voice.volume_db = GAINS[cue]
	voice.pitch_scale = variation.randf_range(0.91,1.08) if cue in ["shot","hostile","impact","death","shriek","land","door","stone"] else 1.0
	if playback:
		voice.play()


func special_rooms() -> Dictionary:
	var rooms := ROOMS.duplicate()
	rooms["My Reflection"] = REFLECTION
	rooms["Challenge waves"] = CHALLENGE
	rooms["Puzzle Room"] = PUZZLE
	rooms.merge(SHRINES)
	return rooms

func titles() -> Array:
	return [MENU]+FLOORS+[BOSS]+special_rooms().values()

func enter_room(depth:int, mode:String, fighting_boss:bool, challenge_active:=false, puzzle:=false, restoring:=false):
	if current_depth!=depth:
		current_depth = depth
		floor_position = 0.0
	var title: String = FLOORS[depth-1]
	if depth!=10:
		if fighting_boss:
			title = REFLECTION if depth==9 else BOSS
		elif mode=="Challenge Room" and challenge_active:
			title = CHALLENGE
		elif mode in ROOMS:
			title = ROOMS[mode]
		elif mode in SHRINES:
			title = SHRINES[mode]
		elif puzzle:
			title = PUZZLE
	# A wave ending returns to the quiet bed, without replaying the entrance.
	var cleared_waves := track==CHALLENGE and title==ROOMS["Challenge Room"]
	change_track(title,restoring or cleared_waves)

var cue:Tween

func flight_cue(stage:int):
	if cue:
		cue.kill()
	var bus := AudioServer.get_bus_index("Open Sky")
	var air := AudioServer.get_bus_effect(bus,1) as AudioEffectLowPassFilter
	var player := players[0]
	if stage==0:
		air.cutoff_hz = 1100
		player.pitch_scale = 0.82
		return
	cue = create_tween().set_parallel()
	cue.tween_property(air,"cutoff_hz",[1100,8200,12500,19000,1400][stage],1.3)
	cue.tween_property(player,"pitch_scale",[0.82,0.94,1.0,1.09,0.72][stage],1.7)


func change_track(title:String,skip_intro:=false):
	if title==MENU:
		current_depth = 0
		floor_position = 0.0
	var mix := "Music"
	var on_floor: bool = current_depth>0 and title==FLOORS[current_depth-1]
	if on_floor and current_depth in EARLY_MIXES:
		mix = EARLY_MIXES[current_depth]
	if not preview_origin.is_empty():
		preview_origin = ""
	elif title==track and players[0].bus==mix:
		return
	elif current_depth>0 and players[0].playing and track==FLOORS[current_depth-1]:
		floor_position = players[0].get_playback_position()
	_switch(title,mix,floor_position if on_floor else 0.0,false,skip_intro)

# The jukebox plays the dry recording, without changing exploration bookmarks.
func preview(title:String):
	if preview_origin.is_empty():
		preview_origin = track
		preview_position = players[0].get_playback_position() if players[0].playing else 0.0
	_switch(title,"Music",0.0,true)

func end_preview():
	if preview_origin.is_empty():
		return
	var title := preview_origin
	preview_origin = ""
	_switch(title,"Music",preview_position,true)

func _switch(title:String,mix:String,offset:float,restart:=false,skip_intro:=false):
	var stream := load("res://audio/music/%s.ogg" % title) as AudioStreamOggVorbis
	if not stream:
		push_error("Missing track "+title)
		return
	# The intro and its loop share one stream and one clock, including in the jukebox.
	stream.loop = true
	if skip_intro:
		offset = stream.loop_offset
	var entrance := stream.loop_offset>0.0 and offset==0.0
	if cue:
		cue.kill()
	if title==track and players[0].bus==mix and players[0].playing:
		players[0].stream_paused = false
		if restart:
			players[0].seek(offset)
		return
	track = title
	if fade:
		fade.kill()
	# Backtracking mid-fade can bring a still-playing loop back up. When a
	# third song is requested, keep the louder voice as the outgoing one.
	var reuse := players[1].playing and players[1].stream==stream and players[1].bus==mix
	if not reuse and players[1].playing and players[1].volume_linear>players[0].volume_linear:
		players.reverse()
	var previous := players[0]
	var next := players[1]
	if not reuse:
		next.stop()
		next.stream = stream
		next.bus = mix
		next.volume_linear = 0.0
	next.stream_paused = false
	next.pitch_scale = 1.0
	players.reverse()
	if not playback:
		return
	if not reuse:
		next.play(offset)
	elif restart or stream.loop_offset>0:
		next.seek(offset)
	# Bring the entrance up before its first attack. Keep longer fades for exploration.
	fade = create_tween().set_parallel()
	fade.tween_property(previous,"volume_linear",0.0,0.23 if entrance else 0.72).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	fade.tween_property(next,"volume_linear",0.48,0.08 if entrance else 0.72).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	fade.chain().tween_callback(previous.stop)
