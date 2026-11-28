extends RefCounted
# Presentation-only profiles: never alter the simulation, map bounds or saved data.
const PROFILES = {
	"c1": ["Industrial district","#d6ab73","#40545c","#263b43"],
	"c2": ["Metro technology park","#76c9ee","#36546b","#1b344b"],
	"c3": ["Energy campus","#e6bc63","#665c43","#3f372b"],
	"c4": ["Secure research site","#c7a1ee","#4e465f","#302e45"],
	"c5": ["AI research campus","#77e2d7","#345d60","#1c4048"],
	"c6": ["Global cloud headquarters","#99dba0","#44675c","#233f40"],
	"sandbox": ["Independent campus","#8cb7d1","#405568","#243e50"],
	"endless": ["Expansion district","#a3d9a7","#4c665d","#2c4947"]
}
static func profile_id(scenario: String) -> String:
	if PROFILES.has(scenario):
		return scenario
	if scenario=="power":
		return "c3"
	if scenario=="ransom" or scenario=="ddos":
		return "c4"
	if scenario=="sla":
		return "c2"
	if scenario=="budget":
		return "c1"
	return "sandbox"

static func profile(scenario: String) -> Array:
	return PROFILES[profile_id(scenario)]

static func campus_tier(grid: int) -> int:
	return 0 if grid<7 else (1 if grid<10 else 2)

static func equipment_state(key: String, connected: bool, power: float, thermal: float, utilization: float, incident: String) -> int:
	# 0 idle/offline, 1 online, 2 under pressure, 3 emergency response.
	if key=="generator" or key=="ups":
		return 3 if incident=="Power outage" else 0
	if power<=0.0 or not connected:
		return 0
	if thermal<0.99 or power<0.99 or utilization>1.0:
		return 2
	return 1

static func state_color(state: int) -> Color:
	return Color(["#718493","#72f0c4","#ffc66a","#ff9275"][clampi(state,0,3)])
