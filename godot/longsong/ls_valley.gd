extends RefCounted
## THE FIFTEEN HAMLETS, as one table for everything that speaks of them: the signs over the barn's door and on its bins, the smoke one counts from the roofs, the tithe, the
## hamlets themselves (PLAN.md, section 6). x east, z south of the house, in metres; the sites were measured on the valley's own ground (slope, water, what is seen from the
## threshold, how high the hills stand to the north).
##   sign: which of ls_parts.gd's signs is theirs      people, homes: the region's own figures (godot/data/world-oidong-highrift/villages.json)
##   makes: what the tithe is taken in      mark: their one landmark (ls_hamlets.gd draws it)      high: how high it stands, metres      seen: from the threshold

const HAMLETS := [
	{"id": "jang", "name": "Jang", "at": [-200.0, -1330.0], "sign": 10, "people": 240, "homes": 44, "makes": "grain", "mark": "bridge", "called": "The Nine Chains", "high": 17.0, "seen": true},
	{"id": "shingkha", "name": "Shingkha", "at": [850.0, 1500.0], "sign": 14, "people": 240, "homes": 44, "makes": "grain", "mark": "tree", "called": "The Meeting Tree", "high": 27.0, "seen": false},
	{"id": "serpo", "name": "Serpo", "at": [2450.0, -1850.0], "sign": 8, "people": 240, "homes": 44, "makes": "grain", "mark": "tower", "called": "The Golden Stair", "high": 29.0, "seen": true},
	{"id": "shar", "name": "Shar", "at": [4300.0, -640.0], "sign": 15, "people": 220, "homes": 40, "makes": "grain", "mark": "stone", "called": "The Eye of the Day", "high": 17.0, "seen": true},
	{"id": "nub", "name": "Nub", "at": [-4900.0, -1000.0], "sign": 13, "people": 220, "homes": 40, "makes": "grain", "mark": "hand", "called": "The Hand", "high": 15.0, "seen": true},
	{"id": "lho", "name": "Lho", "at": [2700.0, 5300.0], "sign": 11, "people": 240, "homes": 44, "makes": "grain", "mark": "ice", "called": "The Winter Tower", "high": 26.0, "seen": true},
	{"id": "tsomo", "name": "Tsomo", "at": [-560.0, -6050.0], "sign": 4, "people": 240, "homes": 44, "makes": "grain", "mark": "chorten", "called": "The Drowned House", "high": 8.0, "seen": true},
	{"id": "nyima", "name": "Nyima", "at": [-2600.0, 6080.0], "sign": 9, "people": 240, "homes": 44, "makes": "grain", "mark": "mirror", "called": "The Borrowed Sun", "high": 11.0, "seen": false},
	{"id": "dzoling", "name": "Dzo-ling", "at": [5400.0, -4300.0], "sign": 16, "people": 145, "homes": 27, "makes": "dairy", "mark": "tusks", "called": "The Tusk Gate", "high": 10.5, "seen": true},
	{"id": "ngonpo", "name": "Ngonpo", "at": [-1650.0, 7350.0], "sign": 0, "people": 240, "homes": 44, "makes": "grain", "mark": "eye", "called": "The Blue Eye", "high": 3.0, "seen": false},
	{"id": "drokri", "name": "Drok-ri", "at": [6700.0, 4900.0], "sign": 3, "people": 145, "homes": 27, "makes": "dairy", "mark": "herd", "called": "The Stone Herd", "high": 14.0, "seen": true},
	{"id": "dongkar", "name": "Dongkar", "at": [-4350.0, 7100.0], "sign": 12, "people": 240, "homes": 44, "makes": "grain", "mark": "giant", "called": "The One Without a Face", "high": 41.0, "seen": false},
	{"id": "ribo", "name": "Ribo", "at": [-8928.0, 384.0], "sign": 7, "people": 240, "homes": 44, "makes": "grain", "mark": "rock", "called": "The Golden Rock", "high": 21.0, "seen": true},
	{"id": "chumig", "name": "Chumig", "at": [-6300.0, 6440.0], "sign": 2, "people": 240, "homes": 44, "makes": "grain", "mark": "organ", "called": "The Water Organ", "high": 7.0, "seen": false},
	{"id": "darling", "name": "Dar-ling", "at": [-6600.0, -6500.0], "sign": 1, "people": 149, "homes": 28, "makes": "paper", "mark": "masts", "called": "The Thousand Masts", "high": 19.0, "seen": true},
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
