extends Node

const FLOORS = [
	"where_the_bells_sank", "fall_of_embers", "the_weight_below", "hollow_tide",
	"where_the_bells_sank", "fall_of_embers", "last_procession", "afterglass", "where_the_bells_sank", "a_sea_without_light"
]
const MENU := "before_the_wound"
const BOSS := "the_gnawing_crown"
const SHRINES := {"Angel Room":"the_mercy_of_glass", "Devil Room":"debts_in_iron"}
const EARLY_MIXES = {1:"Hollow House", 2:"Grayhold", 10:"Open Sky"}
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
			veil.cutoff_hz = 3950
			veil.resonance = 0.26
			AudioServer.add_bus_effect(i,veil)
			var hall := AudioEffectReverb.new()
			hall.room_size = 0.76
			hall.damping = 0.66
			hall.wet = 0.23
			hall.dry = 0.9
			AudioServer.add_bus_effect(i,hall)
		else:
			var eq := AudioEffectEQ6.new()
			var gains := [1.5,0.0,-2.5,-1.0,1.5,0.5]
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


func enter_room(depth:int, mode:String, fighting_boss:bool):
	if current_depth!=depth:
		current_depth = depth
		floor_position = 0.0
	var next_track: String = SHRINES.get(mode,FLOORS[depth-1])
	change_track(BOSS if fighting_boss and depth!=10 else next_track)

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


func change_track(title:String):
	var mix := "Music"
	if current_depth in EARLY_MIXES and title==FLOORS[current_depth-1]:
		mix = EARLY_MIXES[current_depth]
	if title==track and players[0].bus==mix:
		return
	if cue:
		cue.kill()
	var previous := players[0]
	var next := players[1]
	if track!=title and current_depth>0 and previous.playing and track==FLOORS[current_depth-1]:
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
	next.bus = mix
	next.pitch_scale = 0.84 if mix=="Hollow House" else (1.065 if mix=="Grayhold" else 1.0)
	players.reverse()
	if not playback:
		return
	next.volume_linear = 0.0
	next.play(floor_position if title in FLOORS else 0.0)
	fade = create_tween().set_parallel()
	fade.tween_property(previous,"volume_linear",0.0,0.65)
	fade.tween_property(next,"volume_linear",0.48,0.85)
	fade.chain().tween_callback(previous.stop)
