extends RefCounted

const CAMPAIGN = ["c1","c2","c3","c4","c5","c6"]
const SCENARIOS = [
	{
		"id": "c1",
		"mode": "Campaign",
		"title": "01 · Garage startup",
		"brief": "A studio wants reliable hosting. Hire an operator and establish a profitable business before expanding.",
		"cash": 12000,
		"grid": 5,
		"rep": 55,
		"clients": [
			0
		],
		"devices": {},
		"days": 20,
		"min_day": 7,
		"goal": "Expand to 6×6, hire operations staff, sign 2 clients and sustain 3 profitable days.",
		"reward": 1800
	},
	{
		"id": "c2",
		"mode": "Campaign",
		"title": "02 · Traffic explosion",
		"brief": "An online retailer's launch will double demand on day 3.",
		"cash": 19000,
		"grid": 6,
		"rep": 65,
		"clients": [
			0,
			1
		],
		"devices": {
			"server": 2,
			"database": 2,
			"network": 2,
			"cooler": 2
		},
		"days": 20,
		"min_day": 10,
		"event": "Traffic surge",
		"event_day": 3,
		"event_length": 3,
		"goal": "Recover from the surge, reach 3400 RPS, 3 clients and 4 stable days.",
		"reward": 2500
	},
	{
		"id": "c3",
		"mode": "Campaign",
		"title": "03 · Blackout",
		"brief": "The utility grid fails on day 3. Build backup power before it happens.",
		"cash": 17000,
		"grid": 6,
		"rep": 65,
		"clients": [
			0,
			1
		],
		"devices": {
			"server": 2,
			"database": 2,
			"network": 2,
			"cooler": 2
		},
		"days": 15,
		"min_day": 8,
		"event": "Power outage",
		"event_day": 3,
		"event_length": 3,
		"goal": "Install a generator and UPS; survive 2 outage days at 90%, then sustain 3 stable days.",
		"reward": 3000
	},
	{
		"id": "c4",
		"mode": "Campaign",
		"title": "04 · Ransomware attack",
		"brief": "A ransomware attack arrives on day 3. Contain and recover affected systems.",
		"cash": 21000,
		"grid": 7,
		"rep": 70,
		"clients": [
			0,
			1
		],
		"devices": {
			"server": 2,
			"database": 2,
			"network": 2,
			"cooler": 2,
			"backup": 1,
			"firewall": 1
		},
		"days": 22,
		"min_day": 10,
		"event": "Ransomware",
		"event_day": 3,
		"event_length": 4,
		"goal": "Recover all compromised devices, employ security staff and build a SOC; sustain 95% uptime.",
		"reward": 3500
	},
	{
		"id": "c5",
		"mode": "Campaign",
		"title": "05 · AI era",
		"brief": "An AI laboratory needs real training capacity. Build a GPU facility and keep paid training workloads running.",
		"cash": 28000,
		"grid": 8,
		"rep": 78,
		"clients": [
			0,
			1,
			2
		],
		"devices": {
			"server": 3,
			"database": 3,
			"network": 3,
			"cooler": 3,
			"generator": 2
		},
		"days": 35,
		"min_day": 12,
		"goal": "Build an office, online GPU and liquid cooling; research compute and cooling L1; deliver AI training for 5 profitable days.",
		"reward": 4500
	},
	{
		"id": "c6",
		"mode": "Campaign",
		"title": "06 · Global cloud empire",
		"brief": "Investors expect an international cloud provider. Equip regional facilities, staff a control room and prove sustained cloud profit.",
		"cash": 40000,
		"grid": 9,
		"rep": 85,
		"clients": [
			0,
			1,
			2
		],
		"devices": {
			"server": 5,
			"database": 5,
			"network": 4,
			"cooler": 5,
			"generator": 4
		},
		"days": 55,
		"min_day": 20,
		"goal": "Reach champion status, build a SOC, hire 3 staff, operate 2 equipped regions and earn 7 consecutive profitable cloud days.",
		"reward": 8000
	},
	{
		"id": "budget",
		"mode": "Challenge",
		"title": "Lean startup",
		"brief": "Grow a business on a tight budget.",
		"cash": 8500,
		"grid": 5,
		"rep": 55,
		"clients": [
			0
		],
		"devices": {},
		"days": 18,
		"min_day": 3,
		"goal": "Sign 2 clients and reach 1000 RPS with positive cash and 95% uptime.",
		"reward": 1500
	},
	{
		"id": "sla",
		"mode": "Challenge",
		"title": "High availability sprint",
		"brief": "Keep clients happy under a time limit.",
		"cash": 21000,
		"grid": 7,
		"rep": 70,
		"clients": [
			0,
			1
		],
		"devices": {
			"server": 2,
			"database": 2,
			"network": 2,
			"cooler": 2,
			"generator": 1
		},
		"days": 18,
		"min_day": 5,
		"goal": "Reach 3 clients and 5 profitable stable days at 99% uptime.",
		"reward": 2500
	},
	{
		"id": "power",
		"mode": "Disaster response",
		"title": "Emergency power",
		"brief": "A three-day blackout starts on day 2.",
		"cash": 17000,
		"grid": 6,
		"rep": 65,
		"clients": [
			0,
			1
		],
		"devices": {
			"server": 2,
			"database": 2,
			"network": 2,
			"cooler": 2
		},
		"days": 12,
		"min_day": 5,
		"event": "Power outage",
		"event_day": 2,
		"event_length": 3,
		"goal": "Install a generator and UPS; keep uptime at 90% for 2 outage days.",
		"reward": 2500
	},
	{
		"id": "ddos",
		"mode": "Disaster response",
		"title": "Under siege",
		"brief": "A sustained DDoS attack starts on day 2.",
		"cash": 19000,
		"grid": 6,
		"rep": 65,
		"clients": [
			0,
			1
		],
		"devices": {
			"server": 2,
			"database": 2,
			"network": 2,
			"cooler": 2,
			"generator": 1
		},
		"days": 15,
		"min_day": 6,
		"event": "DDoS",
		"event_day": 2,
		"event_length": 4,
		"goal": "Connect DDoS protection and keep uptime at 85% for 2 attack days.",
		"reward": 3000
	},
	{
		"id": "ransom",
		"mode": "Disaster response",
		"title": "Recovery room",
		"brief": "Ransomware starts on day 2. Restore every compromised device.",
		"cash": 21000,
		"grid": 7,
		"rep": 70,
		"clients": [
			0,
			1
		],
		"devices": {
			"server": 2,
			"database": 2,
			"network": 2,
			"cooler": 2,
			"backup": 1,
			"generator": 1
		},
		"days": 20,
		"min_day": 6,
		"event": "Ransomware",
		"event_day": 2,
		"event_length": 4,
		"goal": "Recover all infected and isolated devices, keep a backup and reach 95% uptime.",
		"reward": 3500
	},
	{
		"id": "endless",
		"mode": "Endless",
		"title": "Open-ended expansion",
		"brief": "Start with a regional facility and keep managing without a deadline.",
		"cash": 30000,
		"grid": 8,
		"rep": 75,
		"clients": [
			0,
			1,
			2
		],
		"devices": {
			"server": 3,
			"database": 3,
			"network": 3,
			"cooler": 3,
			"generator": 2
		},
		"days": 0,
		"min_day": 0,
		"goal": "Grow at your own pace; normal economics and random incidents remain.",
		"reward": 0
	}
]

static func find(id: String) -> Dictionary:
	for item in SCENARIOS:
		if item.id==id:
			return item
	return {}
