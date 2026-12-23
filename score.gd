extends Node

const FLOORS = [
	"a_sea_without_light", "afterglass", "the_weight_below", "hollow_tide",
	"where_the_bells_sank", "fall_of_embers", "last_procession", "afterglass", "where_the_bells_sank"
]
const MENU := "before_the_wound"
const BOSS := "the_gnawing_crown"
const SHRINES := {"Angel Room":"the_mercy_of_glass", "Devil Room":"debts_in_iron"}
var players: Array[AudioStreamPlayer] = []
var track := ""
var fade: Tween
var floor_position := 0.0
var current_depth := 0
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


func enter_room(depth:int, mode:String, fighting_boss:bool):
	if current_depth!=depth:
		current_depth = depth
		floor_position = 0.0
	var next_track: String = SHRINES.get(mode,FLOORS[depth-1])
	change_track(BOSS if fighting_boss else next_track)

func change_track(title:String):
	if title==track:
		return
	var previous := players[0]
	var next := players[1]
	if track in FLOORS and previous.playing and track==FLOORS[current_depth-1]:
		floor_position = previous.get_playback_position()
	var stream := load("res://audio/music/%s.ogg" % title) as AudioStreamOggVorbis
	if not stream:
		push_error("Missing track "+title)
		return
	stream.loop = true
	track = title
	if fade:
		fade.kill()
	next.stop()
	next.stream = stream
	players.reverse()
	if not playback:
		return
	next.volume_linear = 0.0
	next.play(floor_position if title in FLOORS else 0.0)
	fade = create_tween().set_parallel()
	fade.tween_property(previous,"volume_linear",0.0,0.65)
	fade.tween_property(next,"volume_linear",0.48,0.85)
	fade.chain().tween_callback(previous.stop)
