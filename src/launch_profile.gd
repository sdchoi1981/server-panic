extends RefCounted
const Catalog = preload("res://src/scenario_catalog.gd")
const SaveService = preload("res://src/save_service.gd")
# Stable IDs intended for later Steamworks registration; no Steam API dependency.
const CAREER = ["first_bid","five_bids","all_clients","earnings","streak","century"]
const GROWTH = ["campus","global","ai","empire"]
static func ids() -> Array[String]:
	var result: Array[String] = ["ACH_CHAMPION"]
	for chapter in Catalog.CAMPAIGN:
		result.append("ACH_COMPLETE_"+str(chapter).to_upper())
		result.append("ACH_GOLD_"+str(chapter).to_upper())
	for key in CAREER:
		result.append("ACH_CAREER_"+str(key).to_upper())
	for key in GROWTH:
		result.append("ACH_GROWTH_"+str(key).to_upper())
	return result

static func earned(model) -> Array[String]:
	var result: Array[String] = []
	if model.victory:
		result.append("ACH_CHAMPION")
	if model.scenario_state=="won" and model.scenario_id in Catalog.CAMPAIGN:
		result.append("ACH_COMPLETE_"+model.scenario_id.to_upper())
		if model.campaign_medal==3:
			result.append("ACH_GOLD_"+model.scenario_id.to_upper())
	for key in CAREER:
		if key in model.business_depth.awards:
			result.append("ACH_CAREER_"+key.to_upper())
	for key in GROWTH:
		if key in model.polish.growth_claimed:
			result.append("ACH_GROWTH_"+key.to_upper())
	return result

static func merge_ids(old, new) -> Array[String]:
	var result: Array[String]=[]
	for id in ids():
		if (old is Array and id in old) or (new is Array and id in new):
			result.append(id)
	return result

static func demo_allowed(id: String, demo: bool) -> bool:
	return not demo or id=="c1"

static func slot_path(slot: int, auto: bool, demo: bool) -> String:
	var normal: String = SaveService.slot_path(slot,auto)
	return "user://demo/"+normal.get_file() if demo else normal

static func settings_path(demo: bool) -> String:
	return "user://demo/settings.cfg" if demo else "user://settings.cfg"
