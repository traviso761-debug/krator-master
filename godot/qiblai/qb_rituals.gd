extends RefCounted
## QIBLAI SACRED CALENDAR, WEEKLY MONASTERY SCHEDULE & DOUBLE DARK CEREMONY (`godot/qiblai/qb_rituals.gd`).
## Matches Krator's canonical two-moon sky reckoning (`core/atmos/sky/89-atmos-e-skymodel.js:233`,
## `S.doubleDark = -0.5` -> `floor = -1`, 91-day cycle of *The Week* (7 d) x *The Thirteen* (13 d)):
##   - Every day of the 7-day week (`0..6`), one of the 7 non-Historian Great Monasteries holds a
##     morning Community Activity on the Kora Square (`09:30–13:00`, CALL at `08:30`) and an afternoon
##     Sacred Ritual at the Rainbow Temple (`16:00–19:00`, CALL at `15:00`).
##   - The Order of History Monks (`order_history_monks`, Saffron Spoke 1, `HM-03`) holds NO weekly
##     Rainbow Temple day; instead, they perform their traditional Ceremony of the First Text &
##     Unwritten Hour at the Rainbow Temple on **Double Dark** (`posmod(int(floor(day)) + 1, 91) == 0`,
##     e.g. `day = -1, 90, 181, 272...`).

const WEEKDAYS := [
	"Sanḍē",
	"Manḍē",
	"Ṭyūsḍē",
	"Vensḍē",
	"Tarsḍē",
	"Firaiḍē",
	"Sa'arḍē",
]

## All 8 Prismarchy Monastic Orders in canonical spoke order (0..7).
const ORDERS := {
	"order_flashing_eye": {
		"id": "order_flashing_eye",
		"spoke": 0,
		"color": "crimson",
		"name": "Order of the Flashing Eye",
		"short": "Flashing Eye (Crimson)",
		"people": "xanadu",
		"tier": "monk_crimson",
		"robed_key": "monk_crimson",
		"weekday": 2, # Ṭyūsḍē
		"double_dark_only": false,
		"precinct_home": Vector3(0.0, 1.0, -144.0),
		"chapel_id": "qb:chapel:0:crimson",
		"activity": "Rift-Watch Mirror-Signal Briefing & Lantern Commons",
		"ritual": "Vigil Procession of the Watchful Eye",
		"clip_activity": "talk_open",
		"clip_ritual": "ual_arms_folded",
	},
	"order_history_monks": {
		"id": "order_history_monks",
		"spoke": 1,
		"color": "saffron",
		"name": "Order of History Monks",
		"short": "History Monks (Saffron HM-03)",
		"people": "historians",
		"tier": "monk",
		"robed_key": "monk_saffron",
		"weekday": -1, # Traditional ceremony ONLY at Double Dark!
		"double_dark_only": true,
		"precinct_home": Vector3(116.0, 1.0, -116.0),
		"chapel_id": "qb:chapel:1:saffron",
		"activity": "Double-Dark Almanac Recitation & First-Text Exhibition",
		"ritual": "Traditional Double-Dark Ceremony of the Unwritten Hour",
		"clip_activity": "ops_cipher_write",
		"clip_ritual": "talk_open",
	},
	"order_beacon": {
		"id": "order_beacon",
		"spoke": 2,
		"color": "gold",
		"name": "Order of the Beacon",
		"short": "Yellow Order of the Beacon (Gold)",
		"people": "xanadu",
		"tier": "monk_beacon",
		"robed_key": "monk_beacon",
		"weekday": 0, # Sanḍē
		"double_dark_only": false,
		"precinct_home": Vector3(144.0, 1.0, 0.0),
		"chapel_id": "qb:chapel:2:gold",
		"activity": "Full-Song Prayer-Wheel Chanting Commons",
		"ritual": "Rite of the Gilded Beacon & Unbroken Wheel",
		"clip_activity": "talk_open",
		"clip_ritual": "give",
	},
	"order_viridian_thought": {
		"id": "order_viridian_thought",
		"spoke": 3,
		"color": "green",
		"name": "Order of Viridian Thought",
		"short": "Viridian Thought (Green Tea Order)",
		"people": "xanadu",
		"tier": "monk_viridian",
		"robed_key": "monk_viridian",
		"weekday": 4, # Tarsḍē
		"double_dark_only": false,
		"precinct_home": Vector3(116.0, 1.0, 116.0),
		"chapel_id": "qb:chapel:3:green",
		"activity": "Spring-Flush Viridian Tea-Steeping Commons",
		"ritual": "Contemplative Rite of the Mist-Slopes",
		"clip_activity": "give",
		"clip_ritual": "ual_arms_folded",
	},
	"order_iridescent_flow": {
		"id": "order_iridescent_flow",
		"spoke": 4,
		"color": "turquoise",
		"name": "Order of the Iridescent Flow",
		"short": "Iridescent Order (Turquoise)",
		"people": "xanadu",
		"tier": "monk_iridescent",
		"robed_key": "monk_iridescent",
		"weekday": 3, # Vensḍē
		"double_dark_only": false,
		"precinct_home": Vector3(0.0, 1.0, 144.0),
		"chapel_id": "qb:chapel:4:turquoise",
		"activity": "Sacred River Ālph Water-Blessing & Glaze Commons",
		"ritual": "Libation of the Iridescent Flow",
		"clip_activity": "give",
		"clip_ritual": "talk_open",
	},
	"order_azure_dream": {
		"id": "order_azure_dream",
		"spoke": 5,
		"color": "blue",
		"name": "Order of the Azure Dream",
		"short": "Azure Dream (Blue)",
		"people": "xanadu",
		"tier": "monk_azure",
		"robed_key": "monk_azure",
		"weekday": 6, # Sa'arḍē
		"double_dark_only": false,
		"precinct_home": Vector3(-116.0, 1.0, 116.0),
		"chapel_id": "qb:chapel:5:blue",
		"activity": "Public Star-Chart & Broken-Wheel Sky Reckoning",
		"ritual": "Dusk Rite of the Azure Dream",
		"clip_activity": "ops_cipher_write",
		"clip_ritual": "ual_arms_folded",
	},
	"order_violet_storm": {
		"id": "order_violet_storm",
		"spoke": 6,
		"color": "violet",
		"name": "Order of the Violet Storm",
		"short": "Violet Storm (Martial Vale-Keepers)",
		"people": "xanadu",
		"tier": "monk_violet_storm",
		"robed_key": "monk_violet_storm",
		"weekday": 5, # Firaiḍē
		"double_dark_only": false,
		"precinct_home": Vector3(-144.0, 1.0, 0.0),
		"chapel_id": "qb:chapel:6:violet",
		"activity": "Community Staff-Form Drill & Pilgrim-Escort Muster",
		"ritual": "Oath of the Peace-Kept Vale",
		"clip_activity": "talk_open",
		"clip_ritual": "ual_arms_folded",
	},
	"order_white_lily": {
		"id": "order_white_lily",
		"spoke": 7,
		"color": "white",
		"name": "Order of the White Lily",
		"short": "White Lily (Physic & Hospital)",
		"people": "xanadu",
		"tier": "monk_white_lily",
		"robed_key": "monk_white_lily",
		"weekday": 1, # Manḍē
		"double_dark_only": false,
		"precinct_home": Vector3(-116.0, 1.0, -116.0),
		"chapel_id": "qb:chapel:7:white",
		"activity": "Public Physic Clinic & Honey-Milk Alms Table",
		"ritual": "Sacrament of Honey, Milk & Healing",
		"clip_activity": "give",
		"clip_ritual": "talk_open",
	},
}

const SPOKE_ORDER_IDS := [
	"order_flashing_eye",
	"order_history_monks",
	"order_beacon",
	"order_viridian_thought",
	"order_iridescent_flow",
	"order_azure_dream",
	"order_violet_storm",
	"order_white_lily",
]

## Weekday 0..6 -> non-Historian Order ID (every one of the 7 non-Historian monasteries gets 1 day/week!).
const WEEKDAY_ORDER := {
	0: "order_beacon",
	1: "order_white_lily",
	2: "order_flashing_eye",
	3: "order_iridescent_flow",
	4: "order_viridian_thought",
	5: "order_violet_storm",
	6: "order_azure_dream",
}


static func count_index(day: float) -> int:
	return posmod(int(floorf(day)) + 1, 91)


static func is_double_dark(day: float) -> bool:
	return count_index(day) == 0


static func weekday(day: float) -> int:
	return posmod(int(floorf(day)) + 1, 7)


static func weekday_name(day: float) -> String:
	var wd := weekday(day)
	return "Van Sanḍē (Double Dark)" if is_double_dark(day) else str(WEEKDAYS[wd])


static func order_for_day(day: float) -> String:
	if is_double_dark(day):
		return "order_history_monks"
	return str(WEEKDAY_ORDER.get(weekday(day), "order_beacon"))


static func active_schedule(day: float, hour: float) -> Dictionary:
	var dd := is_double_dark(day)
	var wd := weekday(day)
	var oid := order_for_day(day)
	var o: Dictionary = ORDERS[oid]
	var hr := fposmod(hour, 24.0)
	var ritual_end := 22.0 if dd else 19.0
	var phase := "MONASTERY_ROUTINE"
	var call_active := false
	var sitting_active := false
	if hr >= 8.5 and hr < 9.5:
		phase = "MORNING_CALL"
		call_active = true
	elif hr >= 9.5 and hr < 13.0:
		phase = "COMMUNITY_ACTIVITY"
		sitting_active = true
	elif hr >= 15.0 and hr < 16.0:
		phase = "AFTERNOON_CALL"
		call_active = true
	elif hr >= 16.0 and hr < ritual_end:
		phase = "TEMPLE_RITUAL"
		sitting_active = true
	var title := str(o["activity"]) if phase in ["MORNING_CALL", "COMMUNITY_ACTIVITY"] else str(o["ritual"])
	return {
		"day": int(floorf(day)),
		"count_index": count_index(day),
		"weekday": wd,
		"weekday_name": weekday_name(day),
		"is_double_dark": dd,
		"order_id": oid,
		"order_name": str(o["name"]),
		"order_short": str(o["short"]),
		"spoke": int(o["spoke"]),
		"people": str(o["people"]),
		"tier": str(o["tier"]),
		"phase": phase,
		"call_active": call_active,
		"sitting_active": sitting_active,
		"active_at_temple": call_active or sitting_active,
		"activity_title": str(o["activity"]),
		"ritual_title": str(o["ritual"]),
		"current_title": title if (call_active or sitting_active) else "Spoke Monastery Daily Rule",
		"clip": str(o["clip_activity"]) if phase in ["MORNING_CALL", "COMMUNITY_ACTIVITY"] else str(o["clip_ritual"]),
	}


## Map a Qiblai town-frame coordinate `(x, z)` or explicit chapel ID to one of the 8 Orders (`0..7`).
static func order_for_xz(x: float, z: float, lot_id := "") -> String:
	for oid: String in ORDERS:
		var cid := str((ORDERS[oid] as Dictionary)["chapel_id"])
		if lot_id == cid or (lot_id != "" and lot_id.contains(str((ORDERS[oid] as Dictionary)["color"]))):
			return oid
	# Angle from North (0, -z) clockwise across the 8 spokes (each 45 deg):
	# Spoke 0 Crimson = N (0, -144), Spoke 1 Saffron = NE (+116, -116), Spoke 2 Gold = E (+144, 0),
	# Spoke 3 Green = SE (+116, +116), Spoke 4 Turquoise = S (0, +144), Spoke 5 Blue = SW (-116, +116),
	# Spoke 6 Violet = W (-144, 0), Spoke 7 White = NW (-116, -116).
	var ang := atan2(x, -z) # 0 = North, +PI/2 = East, PI = South, -PI/2 = West
	var spoke := posmod(int(roundf(ang / (TAU / 8.0))), 8)
	return str(SPOKE_ORDER_IDS[spoke])
