extends Node

var music_enabled := true
var effects_enabled := true
var music: AudioStreamPlayer
var effects: AudioStreamPlayer
var sounds: Dictionary = {}
var ambience: AudioStreamPlayer
var ambient_volume: float = 0.45
var emergency: AudioStreamPlayer
var tension: AudioStreamPlayer
var alarm_mix: float = 0.0
var target_alarm: float = 0.0
var music_gain: float = 0.65
var alarm_kind: String = ""
var effect_priority: int = 0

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
	emergency = AudioStreamPlayer.new()
	add_child(emergency)
	emergency.stream = make_machine_loop()
	tension = AudioStreamPlayer.new()
	add_child(tension)
	tension.stream = make_tune([146.83,174.61,164.81,130.81,146.83,196.0,164.81,130.81],0.65,true)
	emergency.volume_db = -80.0
	tension.volume_db = -80.0
	sounds["save"] = make_tune([659.25,880.0],0.075,false)
	sounds["failure"] = make_tune([349.23,261.63,196.0],0.19,false)
	sounds["power_alert"] = make_tune([220.0,220.0,329.63],0.18,false)
	sounds["cyber_alert"] = make_tune([698.46,523.25,698.46],0.12,false)
	sounds["traffic_alert"] = make_tune([440.0,554.37,440.0],0.11,false)
	sounds["click"] = make_tune([660.0], 0.075, false)
	sounds["build"] = make_tune([440.0, 660.0, 880.0], 0.09, false)
	sounds["profit"] = make_tune([523.25, 659.25, 783.99], 0.09, false)
	sounds["alert"] = make_tune([392.0, 293.66, 392.0], 0.13, false)
	sounds["recovery"] = make_tune([392.0,523.25,659.25,783.99],0.12,false)
	sounds["milestone"] = make_tune([523.25,659.25,783.99,1046.5],0.16,false)
	sounds["contract"] = make_tune([587.33,739.99,880.0,1174.66],0.12,false)
	sounds["promotion"] = make_tune([392.0,523.25,659.25,783.99,1046.5,1318.51],0.14,false)
	sounds["upgrade"] = make_tune([440.0,554.37,659.25,880.0],0.08,false)
	# Original, simple instrumental loop composed for this project.
	music.stream = make_premium_music()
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
		var priority: int = 3 if key in ["alert","power_alert","cyber_alert","traffic_alert","failure"] else (2 if key in ["milestone","recovery","save","contract","promotion","upgrade"] else 1)
		if effects.playing and priority<effect_priority:
			return
		effect_priority = priority
		effects.stream = sounds[key]
		effects.play()

func toggle_music() -> void:
	music_enabled = not music_enabled
	if not music_enabled:
		music.stop()
		tension.stop()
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

func make_machine_loop() -> AudioStreamWAV:
	var rate := 22050
	var frames := rate*2
	var data := PackedByteArray()
	data.resize(frames*2)
	for i in range(frames):
		var t := float(i)/rate
		var motor := sin(TAU*37.0*t)*0.46+sin(TAU*74.0*t)*0.18+sin(TAU*111.0*t)*0.08
		var pulse := 0.8+0.2*cos(TAU*4.0*t)
		data.encode_s16(i*2,roundi(motor*pulse*11000.0))
	var stream := AudioStreamWAV.new()
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate=rate
	stream.data=data
	stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
	stream.loop_end=frames
	return stream

static func alert_key(incident: String) -> String:
	if incident=="Power outage":
		return "power_alert"
	if incident in ["DDoS","Ransomware","Data breach"]:
		return "cyber_alert"
	if incident=="Traffic surge":
		return "traffic_alert"
	return "alert"

func set_context(incident: String, stress: float, enabled: bool, gain: float) -> void:
	music_gain=clampf(gain,0.0,1.0)
	alarm_kind=incident if enabled else ""
	target_alarm=clampf(stress,0.0,1.0) if enabled else 0.0
	if enabled and incident!="None":
		target_alarm=maxf(0.65,target_alarm)

func _process(delta: float) -> void:
	if not is_instance_valid(tension) or DisplayServer.get_name()=="headless":
		return
	alarm_mix=move_toward(alarm_mix,target_alarm,delta*0.65)
	var base: float = -80.0 if music_gain<=0.0 else linear_to_db(music_gain)-18.0
	music.volume_db=base-14.0*alarm_mix if music_gain>0.0 else -80.0
	tension.volume_db=base+linear_to_db(maxf(0.0001,alarm_mix))-5.0 if music_gain>0.0 else -80.0
	if music_enabled and music_gain>0.0 and alarm_mix>0.02:
		if not tension.playing:
			tension.play()
	elif tension.playing:
		tension.stop()
	var machine: bool = alarm_kind=="Power outage" and ambient_volume>0.0
	emergency.volume_db=linear_to_db(maxf(0.0001,ambient_volume))-24.0
	if machine and not emergency.playing:
		emergency.play()
	elif not machine and emergency.playing:
		emergency.stop()

# Original layered composition: soft chords, bass, and plucked melody.
# Exact 32-beat loop with release envelopes at note boundaries.
func make_premium_music() -> AudioStreamWAV:
	var rate: int=22050
	var beat: float=0.48
	var step: int=roundi(rate*beat/2.0)
	var frames: int=step*64
	var data:=PackedByteArray()
	data.resize(frames*2)
	var chords: Array=[[130.81,261.63,329.63,392.0],[110.0,220.0,261.63,329.63],[87.31,174.61,220.0,261.63],[98.0,196.0,246.94,293.66],[130.81,261.63,329.63,392.0],[110.0,220.0,261.63,329.63],[87.31,174.61,220.0,261.63],[98.0,196.0,246.94,293.66]]
	var melody: Array=[523.25,0,659.25,783.99,659.25,0,587.33,0,523.25,0,440.0,523.25,659.25,0,523.25,0,440.0,0,523.25,698.46,659.25,0,523.25,0,493.88,0,587.33,783.99,587.33,0,493.88,0,659.25,0,783.99,1046.5,783.99,0,659.25,0,523.25,0,659.25,880.0,659.25,0,523.25,0,698.46,0,659.25,523.25,440.0,0,523.25,0,587.33,0,493.88,392.0,523.25,0,0,0]
	for i in range(frames):
		var idx: int=floori(float(i)/step)
		var chord: Array=chords[floori(float(idx)/8.0)]
		var note_t: float=float(i%step)/rate
		var chord_t: float=float(i%(step*8))/rate
		var chord_duration: float=float(step*8)/rate
		var env: float=minf(1.0,chord_t/0.10)*minf(1.0,(chord_duration-chord_t)/0.15)
		var pad: float=0.0
		for j in range(1,4):
			pad+=sin(TAU*float(chord[j])*chord_t)*0.055
		var bass_t: float=float(i%(step*4))/rate
		var bass_env: float=minf(1.0,bass_t/0.025)*maxf(0.0,1.0-bass_t/(float(step*4)/rate))
		var bass: float=sin(TAU*float(chord[0])*bass_t)*bass_env*0.15
		var note: float=float(melody[idx])
		var note_env: float=minf(1.0,note_t/0.012)*pow(maxf(0.0,1.0-note_t/(float(step)/rate)),1.7)
		var pluck: float=(sin(TAU*note*note_t)*0.18+sin(TAU*note*2.0*note_t)*0.035)*note_env if note>0.0 else 0.0
		var sample: float=clampf(pad*env+bass+pluck,-0.9,0.9)
		data.encode_s16(i*2,roundi(sample*24000.0))
	var stream:=AudioStreamWAV.new()
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate=rate
	stream.data=data
	stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
	stream.loop_end=frames
	return stream
