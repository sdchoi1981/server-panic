extends SceneTree
const Launch = preload("res://src/launch_profile.gd")
const Simulation = preload("res://src/simulation.gd")
func check(ok: bool,message: String) -> bool:
	if not ok:
		push_error("RC28 FAIL: "+message)
		quit(1)
	return ok
func _initialize() -> void:
	var ids: Array[String]=Launch.ids()
	var unique: Dictionary={}
	for id in ids:
		unique[id]=true
	if not check(ids.size()==23 and unique.size()==ids.size(),"unique stable achievement IDs"):
		return
	var model=Simulation.new()
	if not check(Launch.earned(model).is_empty(),"fresh profile has no unlocks"):
		return
	model.start_scenario("c1")
	model.scenario_state="won"
	model.campaign_medal=3
	var awarded: Array[String]=Launch.earned(model)
	if not check("ACH_COMPLETE_C1" in awarded and "ACH_GOLD_C1" in awarded,"gold completion awards"):
		return
	var merged: Array[String]=Launch.merge_ids(awarded,["ACH_CHAMPION","UNKNOWN"])
	if not check(merged.size()==3 and Launch.merge_ids(merged,merged)==merged,"deduplication and allowlist"):
		return
	for slot in range(3):
		for auto in [true,false]:
			if not check(Launch.slot_path(slot,auto,true).begins_with("user://demo/") and Launch.slot_path(slot,auto,true)!=Launch.slot_path(slot,auto,false),"separate demo save path"):
				return
	if not check(Launch.settings_path(true)!=Launch.settings_path(false) and Launch.demo_allowed("c1",true) and not Launch.demo_allowed("c2",true) and not Launch.demo_allowed("",true) and Launch.demo_allowed("c6",false),"demo restrictions"):
		return
	print("RC28 launch profile checks passed.")
	quit(0)
