extends RefCounted
## THE FIFTEEN HAMLETS, as one table for everything that speaks of them: the signs over the barn's door and on its bins, the smoke one counts from the roofs, the tithe, the
## hamlets themselves (PLAN.md, section 6). x east, z south of the house, in metres; the sites were measured on the valley's own ground (slope, water, what is seen from the
## threshold, how high the hills stand to the north).
##   sign: which of ls_parts.gd's signs is theirs      people, homes: the region's own figures (godot/data/world-oidong-highrift/villages.json)
##   y: the ground in its middle, over the house's forecourt
##   makes: what the tithe is taken in      mark: their one landmark (ls_hamlets.gd draws it)      high: how high it stands, metres      seen: from the threshold

const HAMLETS := [
	{"id": "jang", "name": "Jang", "at": [0.0, -960.0], "y": -12.0, "sign": 10, "people": 240, "homes": 44, "makes": "grain", "mark": "bridge", "called": "The Nine Chains", "high": 17.0, "seen": true, "sub": "The other bank. It was there before the bridge, and has not forgiven it."},
	{"id": "shingkha", "name": "Shingkha", "at": [850.0, 1500.0], "y": 1.9, "sign": 14, "people": 240, "homes": 44, "makes": "grain", "mark": "tree", "called": "The Meeting Tree", "high": 27.0, "seen": false, "sub": "Fifteen have a bough of their own. There are sixteen."},
	{"id": "serpo", "name": "Serpo", "at": [2450.0, -1850.0], "y": -9.5, "sign": 8, "people": 240, "homes": 44, "makes": "grain", "mark": "tower", "called": "The Golden Stair", "high": 29.0, "seen": true, "sub": "A harvest stands on its end, and one walks round it"},
	{"id": "shar", "name": "Shar", "at": [4300.0, -640.0], "y": 1.6, "sign": 15, "people": 220, "homes": 40, "makes": "grain", "mark": "stone", "called": "The Eye of the Day", "high": 17.0, "seen": true, "sub": "Two mornings a year it is exactly on time"},
	{"id": "nub", "name": "Nub", "at": [-4900.0, -1000.0], "y": -13.6, "sign": 13, "people": 220, "homes": 40, "makes": "grain", "mark": "hand", "called": "The Hand", "high": 15.0, "seen": true, "sub": "Somebody's washing is on the little finger"},
	{"id": "lho", "name": "Lho", "at": [2700.0, 5300.0], "y": 54.4, "sign": 11, "people": 240, "homes": 44, "makes": "grain", "mark": "ice", "called": "The Winter Tower", "high": 26.0, "seen": true, "sub": "They grow one thing here in winter"},
	{"id": "tsomo", "name": "Tsomo", "at": [-560.0, -6050.0], "y": -44.1, "sign": 4, "people": 240, "homes": 44, "makes": "grain", "mark": "chorten", "called": "The Drowned House", "high": 8.0, "seen": true, "sub": "Nobody fishes. The lake has been told."},
	{"id": "nyima", "name": "Nyima", "at": [-2600.0, 6080.0], "y": 109.6, "sign": 9, "people": 240, "homes": 44, "makes": "grain", "mark": "mirror", "called": "The Borrowed Sun", "high": 11.0, "seen": false, "sub": "For seventy days a year the sun is borrowed"},
	{"id": "dzoling", "name": "Dzo-ling", "at": [5400.0, -4300.0], "y": 2.9, "sign": 16, "people": 145, "homes": 27, "makes": "dairy", "mark": "tusks", "called": "The Tusk Gate", "high": 10.5, "seen": true, "sub": "Whoever goes in is counted. So are the animals."},
	{"id": "ngonpo", "name": "Ngonpo", "at": [-1650.0, 7350.0], "y": 166.6, "sign": 0, "people": 240, "homes": 44, "makes": "grain", "mark": "eye", "called": "The Blue Eye", "high": 3.0, "seen": false, "sub": "It is not deep. It has only not been measured."},
	{"id": "drokri", "name": "Drok-ri", "at": [6700.0, 4900.0], "y": 21.4, "sign": 3, "people": 145, "homes": 27, "makes": "dairy", "mark": "herd", "called": "The Stone Herd", "high": 14.0, "seen": true, "sub": "Forty-one, on a clear day"},
	{"id": "dongkar", "name": "Dongkar", "at": [-4350.0, 7100.0], "y": 209.4, "sign": 12, "people": 240, "homes": 44, "makes": "grain", "mark": "giant", "called": "The One Without a Face", "high": 41.0, "seen": false, "sub": "There have been eleven drawings of the face"},
	{"id": "ribo", "name": "Ribo", "at": [-8928.0, 384.0], "y": 120.8, "sign": 7, "people": 240, "homes": 44, "makes": "grain", "mark": "rock", "called": "The Golden Rock", "high": 21.0, "seen": true, "sub": "It has been about to fall for as long as there have been stairs"},
	{"id": "chumig", "name": "Chumig", "at": [-6300.0, 6440.0], "y": 190.7, "sign": 2, "people": 240, "homes": 44, "makes": "grain", "mark": "organ", "called": "The Water Organ", "high": 7.0, "seen": false, "sub": "Everybody here can play one tune, as far as it goes"},
	{"id": "darling", "name": "Dar-ling", "at": [-6600.0, -6500.0], "y": -34.1, "sign": 1, "people": 149, "homes": 28, "makes": "paper", "mark": "masts", "called": "The Thousand Masts", "high": 19.0, "seen": true, "sub": "The wind is asked first"},
]


static func far(h: Dictionary) -> float:
	return Vector2(h["at"][0], h["at"][1]).length()


## the farthest first: so they come in on Manḍē
static func by_road() -> Array:
	var o := HAMLETS.duplicate()
	o.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return far(a) > far(b))
	return o


static func of(id: String) -> Dictionary:
	for h: Dictionary in HAMLETS:
		if h["id"] == id:
			return h
	return {}


# ------------------------------------------------------------------ as places one can be in: each is a zone of the house's scene ("h_jang"), built when one first sets out for it (longsong.gd, travel)
const REACH := 235.0                   # so far from the middle one can walk
const ROUND := 300.0                   # so far its own ground goes (ls_vale.gd)
const PACE := 5.0                      # kilometres an hour


static func here(zone: String) -> Dictionary:
	return of(zone.trim_prefix("h_")) if zone.begins_with("h_") else {}


static func at(id: String) -> Vector3:
	var h := of(id)
	return Vector3.ZERO if h.is_empty() else Vector3(h["at"][0], h["y"], h["at"][1])


## the row a zone of the house has in ls_plan.gd
static func spec(zone: String) -> Dictionary:
	var h := here(zone)
	if h.is_empty():
		return {}
	var o := {"title": h["name"], "sub": h["sub"], "grammar": "outside", "hue": "none", "hour": 9.0, "exp": 1.0, "fog": 0.4, "sky": true, "sunfar": 300.0, "sees": [], "lux": 40000, "rev": [0.1, 0.02], "bounces": 0}
	if bool(h["seen"]) and far(h) < 3500.0:      # (from further off the gate and the stair are in the house's far picture)
		o["sees"] = ["front"]
	return o


## the one room of it
static func room(zone: String) -> Dictionary:
	var h := here(zone)
	var c := at(h["id"])
	var ring := PackedVector2Array()
	var own := PackedVector2Array()
	for j in 32:
		var q := Vector2(sin(TAU * j / 32.0), -cos(TAU * j / 32.0)) * (REACH + 20.0)
		own.append(q)
		ring.append(q + Vector2(c.x, c.z))
	return {"id": zone + ".all", "zone": zone, "name": h["name"], "ring": 0, "y": 0.0, "h": 300.0, "poly": own, "state": "kept", "density": 200.0, "open": true, "wp": ring, "y0": c.y - 80.0, "y1": c.y + 300.0}


## hours on foot from one to another ("": the house)
static func hours(from: String, to: String) -> float:
	var a := at(from)
	var b := at(to)
	return Vector2(a.x - b.x, a.z - b.z).length() * 1.18 / (PACE * 1000.0)      # (no road is straight)


## the nearest others, the nearest first
static func near_to(id: String, n := 3) -> Array:
	var l := HAMLETS.filter(func(h: Dictionary) -> bool: return h["id"] != id)
	l.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return hours(id, a["id"]) < hours(id, b["id"]))
	return l.slice(0, n)


## "a quarter of an hour", "two hours"
static func said(h: float) -> String:
	var q := maxi(1, roundi(h * 4.0))
	if q < 4:
		return ["a quarter of an hour", "half an hour", "three quarters of an hour"][q - 1]
	var w := ["", "one hour", "two hours", "three hours", "four hours", "five hours", "six hours", "seven hours", "eight hours"]
	return w[mini(q / 4, 8)] + ["", " and a quarter", " and a half", " and three quarters"][q % 4]


# ------------------------------------------------------------------ a tune
## Everybody in the valley can hum the first half of it: it is in the stone jars at Chumig (ls_h_chumig.gd), and there it stops. The rest is in the order in which they have always
## struck the chains at Jang (ls_h_jang.gd). Neither place knows it of the other. The numbers are steps of a scale of five notes; 5 is its home, and the second half ends there.
const TUNE := {"first": [5, 7, 8, 7, 5, 6, 4, 5, 7, 8, 9, 8, 7, 6], "then": [9, 8, 7, 10, 6, 2, 3, 4, 5]}


## how many times as high as step 0 a step of it is
static func pitch(step: int) -> float:
	return pow(2.0, floorf(step / 5.0)) * float([1.0, 1.125, 1.25, 1.5, 1.6667][posmod(step, 5)])
