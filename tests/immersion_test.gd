extends SceneTree
const Audio = preload("res://src/cozy_audio.gd")
const Map = preload("res://src/construction_map.gd")
func check(ok: bool,message: String) -> bool:
	if not ok:
		push_error("RC27 FAIL: "+message)
		quit(1)
	return ok
func _initialize() -> void:
	var audio = Audio.new()
	var fan: AudioStreamWAV=audio.make_ambience()
	var motor: AudioStreamWAV=audio.make_machine_loop()
	var score: AudioStreamWAV=audio.make_tune([220.0,330.0],0.1,true)
	var ok: bool=fan.loop_end==88200 and fan.data.size()==176400 and motor.loop_end==44100 and motor.data.size()==88200 and score.loop_end==4410 and score.data.size()==8820
	audio.set_context("Power outage",0.0,true,0.6)
	ok=ok and audio.target_alarm>=0.65 and audio.alarm_kind=="Power outage"
	audio.set_context("None",0.0,false,0.0)
	ok=ok and audio.target_alarm==0.0 and audio.alarm_kind=="" and audio.music_gain==0.0
	audio.free()
	if not check(ok,"audio loop frame counts and context transitions"):
		return
	if not check(Audio.alert_key("Power outage")=="power_alert" and Audio.alert_key("Ransomware")=="cyber_alert" and Audio.alert_key("Traffic surge")=="traffic_alert","distinct incident sounds"):
		return
	if not check(Map.redraw_rate(0)==20 and Map.redraw_rate(1)==30 and Map.redraw_rate(2)==60 and Map.redraw_rate(99)==60,"quality limits"):
		return
	print("RC27 immersion QA: synthesized audio metadata, context and quality policy passed.")
	quit(0)
