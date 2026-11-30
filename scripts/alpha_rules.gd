extends RefCounted
## Discrete keyed plugs and deterministic work-quality scoring.
const KEYS = [0, 1, 2, 0, 1, 2, 3, 0]

static func compatible(lead: int, port: int, turn: int) -> bool:
	return lead >= 0 and lead < KEYS.size() and port == lead and turn >= 0 and turn < 4 and posmod(turn, 4) == int(KEYS[lead])

static func evaluate(completed: int, total: int, moves: int, efficiency: float) -> int:
	if total <= 0 or completed != total:
		return 0
	# No time penalty. Four actions per lead is the standard workflow; group tools
	# can reduce that. Extra actions only affect the optional workmanship grade.
	var action_quality := clampf(float(total * 4) / float(maxi(1, moves)), 0.0, 1.0)
	return clampi(roundi(60.0 + 25.0 * clampf(efficiency, 0.0, 1.0) + 15.0 * action_quality), 0, 100)

static func grade(score: int) -> String:
	if score >= 95:
		return "S"
	if score >= 85:
		return "A"
	if score >= 70:
		return "B"
	return "C"
