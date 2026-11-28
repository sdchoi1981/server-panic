extends Node

var music_enabled := true
var effects_enabled := true
var music: AudioStreamPlayer
var effects: AudioStreamPlayer
var sounds: Dictionary = {}
var ambience: AudioStreamPlayer
var ambient_volume: float = 0.45

func _ready() -> void:
	music = AudioStreamPlayer.new()
	music.volume_db = -22.0
	add_child(music)
	effects = AudioStreamPlayer.new()
	effects.volume_db = -12.0
	add_child(effects)
	ambience = AudioStreamPlayer.new()
	add_child(ambience)
	ambience.stream = make_ambience()
	set_ambience(0.45,0.5,true)
	sounds["click"] = make_tune([660.0], 0.075, false)
	sounds["build"] = make_tune([440.0, 660.0, 880.0], 0.09, false)
	sounds["profit"] = make_tune([523.25, 659.25, 783.99], 0.09, false)
	sounds["alert"] = make_tune([392.0, 293.66, 392.0], 0.13, false)
	sounds["recovery"] = make_tune([392.0,523.25,659.25,783.99],0.12,false)
	sounds["milestone"] = make_tune([523.25,659.25,783.99,1046.5],0.16,false)
	# Original, simple instrumental loop composed for this project.
	music.stream = make_tune([261.63,329.63,392.0,329.63,293.66,349.23,440.0,349.23,246.94,293.66,392.0,293.66,261.63,329.63,392.0,523.25,440.0,349.23,293.66,349.23,392.0,329.63,293.66,261.63], 0.38, true)
	# Do not play sound on CI/headless; menu options still work.
	if DisplayServer.get_name() != "headless":
		music.play()

func make_tune(notes: Array, duration: float, looping: bool) -> AudioStreamWAV:
	var sample_rate := 22050
	var frames := roundi(duration * sample_rate)
	var data := PackedByteArray()
	data.resize(frames * notes.size() * 2)
	for n in range(notes.size()):
		var frequency: float = float(notes[n])
		for i in range(frames):
			var t: float = float(i) / sample_rate
			var envelope: float = minf(1.0,t/0.012) * maxf(0.0,1.0-t/duration)
			var wave: float = sin(TAU*frequency*t)*0.68 + sin(TAU*frequency*2.0*t)*0.18 + sin(TAU*frequency*3.0*t)*0.05
			var sample := roundi(wave*envelope*14000.0)
			data.encode_s16((n*frames+i)*2, sample)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = data
	if looping:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = frames*notes.size()
	return stream

func play_effect(key: String) -> void:
	if effects_enabled and sounds.has(key) and DisplayServer.get_name() != "headless":
		effects.stream = sounds[key]
		effects.play()

func toggle_music() -> void:
	music_enabled = not music_enabled
	if not music_enabled:
		music.stop()
	elif DisplayServer.get_name() != "headless":
		music.play()

func toggle_effects() -> void:
	effects_enabled = not effects_enabled
	if not effects_enabled:
		effects.stop()

func make_ambience() -> AudioStreamWAV:
	var rate := 22050
	var frames := rate*4
	var data := PackedByteArray()
	data.resize(frames*2)
	# Integer-frequency harmonics and periodic modulation give seamless loop boundaries.
	for i in range(frames):
		var t := float(i)/rate
		var fan := sin(TAU*55.0*t)*0.34+sin(TAU*110.0*t)*0.13+sin(TAU*165.0*t)*0.07
		var air := sin(TAU*317.0*t)*sin(TAU*0.75*t)*0.05+sin(TAU*433.0*t)*0.025
		var wave := (fan+air)*(0.8+0.2*sin(TAU*0.5*t))
		data.encode_s16(i*2,roundi(wave*10000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.data = data
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = frames
	return stream

func set_ambience(volume: float, load: float, enabled: bool) -> void:
	ambient_volume = clampf(volume,0.0,1.0)
	if not is_instance_valid(ambience):
		return
	ambience.pitch_scale = lerpf(0.85,1.2,clampf(load,0.0,1.0))
	ambience.volume_db = -80.0 if ambient_volume==0.0 else linear_to_db(ambient_volume)-23.0
	if not enabled or ambient_volume==0.0:
		ambience.stop()
	elif not ambience.playing and DisplayServer.get_name()!="headless":
		ambience.play()
