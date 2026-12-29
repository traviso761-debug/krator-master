extends RefCounted
## THE CITADEL'S WATER, AS DATA (2026-12-24; PLAN.md section 6). Places with the height of their water, and what runs between them: the
## aqueduct, the tower's eight valves, the stream of the household, the stream of the gardens, the wild one that is turned into light at
## sunset, the fountain that breathes, the cistern, the outfall; and apart from all of it, the drain. The builders take every water's height
## from here (y()), the host takes what runs at this hour (solve()), and audit() refuses water that climbs, a pipe too thin for its load, a
## jet higher than its head, a pool with no way out, and any meeting of the clean and the foul.
##   heights are Y in the citadel's frame (cd_plan.gd); flows in litres a second; sizes in metres

const G := 9.81
const RIGHT := 300.0              # what the Sultan may take of the Alph

## [x, z, height of the water, name]
const PLACES := {
	"alph": [304.0, 407.0, 21.6, "the Alph, at the offtake"],
	"settle": [262.0, 398.0, 21.3, "the settling pool"],
	"corner": [208.0, 241.0, 20.4, "the corner tower"],
	"basin": [0.0, 238.0, 19.5, "the basin"],
	# the household's
	"upper": [0.0, 222.0, 5.12, "the upper garden's pool"],
	"cups": [44.0, 182.5, 7.3, "the Stair of Cups"],
	"still": [0.0, 193.0, 4.72, "the Still Water"],
	"rill": [0.0, 146.0, 4.47, "the rill's head, under the throne"],
	"lip": [0.0, 96.6, 4.42, "the chadar's lip"],
	"foot": [0.0, 83.0, -1.34, "the chadar's foot"],
	"siphon": [6.0, 240.0, 17.6, "the siphon tank"],
	"fountain": [0.0, 60.0, -1.56, "the Threshers' Fountain"],
	"maze_w": [-20.6, 60.0, -1.66, "the first five miles"],
	"maze_e": [20.6, 60.0, -1.66, "the second five miles"],
	"swallow": [0.0, 29.0, -1.76, "the Swallow"],
	# the gardens'
	"leat": [-112.0, 238.0, 19.2, "the leat over the temple's wheels"],
	"tail": [-112.0, 222.0, 1.5, "the tailrace"],
	"rills1": [-108.0, 162.0, 0.05, "the wall of lamps"],
	"rills2": [-108.0, 136.0, -0.5, "the golden tree's pool"],
	"rills3": [-108.0, 113.6, -1.07, "the garden's sieve"],
	"pool": [-94.0, 38.0, -1.25, "the Dome's pool"],
	"sill": [-78.0, 21.0, -1.52, "under the pool's sill"],
	"dome": [-112.0, 60.0, 8.55, "the river of water, in the Dome's corner"],
	# the wild one's
	"mouth": [77.0, 234.0, 19.1, "the stone mouth"],
	"head": [77.0, 224.0, -6.6, "the Chasm's head"],
	"turbine": [83.0, 222.0, -0.9, "the lamp house"],
	"mid": [76.0, 160.0, -7.6, "the Chasm"],
	"cave": [76.0, 106.0, -8.9, "the cave's mouth"],
	"sea": [0.0, 50.0, -9.5, "the Sunless Sea"],
	"outfall": [-11.5, -15.0, -10.75, "the outfall"],
	"keel": [0.0, -32.0, -24.11, "the water over the porch's door"],      # (cd_lake_porch.gd: the boats lie on it)
	"city": [-11.5, -41.6, -29.0, "the upper town's basin"],
	"carriers": [-13.1, -45.5, -32.86, "the water carriers' trough"],
	"steps": [0.0, -48.4, -32.95, "the first mouth on the steps"],
	"seventh": [0.0, -99.6, -84.42, "the last of the seven basins"],
	"town": [0.0, -106.0, -84.9, "the town's own conduit"],
	"white": [0.0, -174.6, -86.34, "the pool over the white slab"],      # (what the town has not drunk: cd_white.gd)
	"drum": [0.0, -259.2, -154.02, "the harbour's drum"],
	"lotus": [0.0, -320.2, -158.6, "the open lotus in the town's gardens"],      # (cd_quarters.gd)
	"quays": [0.0, -399.0, -167.0, "the pool before the quays"],
	"doors.e": [138.0, -320.2, -158.3, "the house of twelve doors at the end of the eastern garden"],      # (cd_baradari.gd)
	"doors.w": [-138.0, -320.2, -158.3, "its twin in the west"],
	"lake": [0.0, -430.0, -169.9, "the lake"],
	# the servants', and what comes of it
	"tank": [-6.0, 240.0, 17.4, "the servants' tank"],
	"kitchens": [40.0, 130.0, -1.4, "the kitchens"],
	"baths": [166.0, 112.0, 6.5, "the bath's tank"],
	"house": [118.0, 195.0, 2.0, "the Vizier's and the yard"],
	"west": [-181.0, 100.0, 2.4, "the Dome's household, the envoys, the guard"],
	"orchard": [150.0, 95.8, -1.0, "the kitchen garden's water"],
	"bowlrim": [187.8, 23.2, 1.75, "the Hand, at the Bowl's rim"],
	"bowl": [168.0, 43.0, -8.6, "the sump of the Bowl"],
	"sewer": [62.0, 100.0, -10.0, "the drain"],
	"pit": [30.0, 4.0, -10.8, "the settling pit"],
	"foul": [26.0, -16.0, -12.6, "the second mouth"],
}

## [from, to, what, L/s, size, more]. channel and stair: [wide, deep]; pipe and siphon: [bore]; fall, wheel, turbine, seep: []
## more: len (metres, where it is not straight), valve, clean (false: it is foul from here on), jet: [how many, bore mm, metres high]
const LINES := [
	["alph", "settle", "channel", 300.0, [1.2, 0.6], {}],
	["settle", "corner", "channel", 300.0, [0.9, 0.55], {"len": 190.0}],
	["corner", "basin", "channel", 300.0, [0.9, 0.55], {}],
	["basin", "tank", "pipe", 25.0, [0.25], {"valve": "white"}],
	["basin", "upper", "pipe", 43.0, [0.2], {"valve": "turquoise"}],
	["basin", "cups", "pipe", 2.0, [0.06], {"valve": "turquoise"}],
	["cups", "still", "pipe", 2.0, [0.08], {}],
	["upper", "still", "pipe", 43.0, [0.3], {}],
	["still", "rill", "pipe", 45.0, [0.4], {}],
	["rill", "lip", "channel", 8.0, [0.36, 0.13], {}],
	["rill", "lip", "pipe", 37.0, [0.4], {}],
	["lip", "foot", "stair", 45.0, [5.0, 0.02], {}],
	["foot", "fountain", "channel", 45.0, [0.8, 0.25], {}],
	["basin", "siphon", "pipe", 13.0, [0.15], {"valve": "violet"}],
	["siphon", "fountain", "siphon", 13.0, [0.3], {"burst": 36.0, "jet": [5, 22.0, 12.0], "len": 190.0}],
	["fountain", "maze_w", "channel", 10.0, [0.4, 0.12], {"len": 160.0}],
	["fountain", "maze_e", "channel", 10.0, [0.4, 0.12], {"len": 160.0}],
	["maze_w", "swallow", "channel", 10.0, [0.4, 0.12], {"len": 160.0}],
	["maze_e", "swallow", "channel", 10.0, [0.4, 0.12], {"len": 160.0}],
	["fountain", "swallow", "pipe", 38.0, [0.3], {}],
	["basin", "leat", "channel", 50.0, [0.5, 0.3], {"valve": "saffron"}],
	["leat", "dome", "pipe", 2.0, [0.07], {"valve": "blue"}],
	["dome", "pool", "fall", 2.0, [], {}],      # (by the three mouths under the terrace)
	["leat", "tail", "wheel", 48.0, [], {}],
	["tail", "rills1", "channel", 48.0, [0.5, 0.25], {}],
	["rills1", "rills2", "channel", 48.0, [0.5, 0.25], {}],
	["rills2", "rills3", "channel", 48.0, [0.5, 0.25], {}],
	["rills3", "pool", "pipe", 48.0, [0.4], {"valve": "blue"}],
	["pool", "sill", "fall", 50.0, [], {}],
	["sill", "swallow", "pipe", 50.0, [0.4], {}],
	["basin", "mouth", "channel", 17.0, [0.6, 0.3], {"spill": true}],
	["basin", "mouth", "channel", 150.0, [0.9, 0.5], {"valve": "crimson"}],
	["mouth", "head", "fall", 167.0, [], {}],
	["basin", "turbine", "pipe", 0.0, [0.4], {"valve": "gold", "full": 150.0}],
	["turbine", "head", "fall", 0.0, [], {"kw": true}],
	["head", "mid", "stream", 167.0, [2.0, 0.3], {}],
	["mid", "cave", "stream", 167.0, [2.0, 0.3], {}],
	["cave", "sea", "stream", 167.0, [2.0, 0.4], {}],
	["swallow", "sea", "fall", 108.0, [], {}],
	["sea", "outfall", "channel", 275.0, [1.2, 0.5], {}],
	["outfall", "keel", "pipe", 4.0, [0.12], {}],
	["outfall", "city", "fall", 271.0, [], {}],
	["keel", "carriers", "fall", 4.0, [], {}],
	["city", "carriers", "fall", 16.0, [], {}],
	["city", "white", "pipe", 170.0, [0.45], {}],      # (under the terraces and the road; the rest goes into houses on the way)
	["white", "drum", "stair", 170.0, [4.4, 0.02], {}],
	["drum", "lotus", "channel", 120.0, [3.4, 0.25], {}],      # (level reaches, and slabs between them)
	["drum", "doors.e", "pipe", 9.0, [0.12], {}], ["drum", "doors.w", "pipe", 9.0, [0.12], {}],
	["doors.e", "lake", "pipe", 9.0, [0.16], {}], ["doors.w", "lake", "pipe", 9.0, [0.16], {}],
	["drum", "lake", "pipe", 32.0, [0.25], {}],      # (the rills in the gardens on either hand, and what runs from them)
	["lotus", "quays", "channel", 120.0, [3.4, 0.25], {}],
	["quays", "lake", "pipe", 120.0, [0.5], {}],
	["carriers", "steps", "pipe", 20.0, [0.25], {}],
	["steps", "seventh", "stair", 20.0, [1.2, 0.02], {}],
	["seventh", "town", "channel", 20.0, [0.26, 0.09], {}],
	["tank", "kitchens", "pipe", 8.0, [0.12], {}],
	["tank", "baths", "pipe", 7.0, [0.15], {}],
	["tank", "house", "pipe", 5.0, [0.12], {}],
	["tank", "west", "pipe", 5.0, [0.12], {}],
	["kitchens", "sewer", "pipe", 8.0, [0.3], {"clean": false}],
	["baths", "bowlrim", "pipe", 3.0, [0.08], {"len": 112.0}],
	["bowlrim", "bowl", "fall", 3.0, [], {}],
	["baths", "orchard", "pipe", 2.0, [0.08], {}],      # (the cold pool runs over into the kitchen garden)
	["orchard", "sewer", "pipe", 2.0, [0.1], {"clean": false}],
	["baths", "bowl", "pipe", 2.0, [0.15], {"clean": false}],      # (hot, round and round under the Bowl's floor)
	["bowl", "sewer", "pipe", 5.0, [0.25], {"clean": false}],
	["house", "sewer", "pipe", 5.0, [0.3], {"clean": false}],
	["west", "pit", "pipe", 5.0, [0.3], {"clean": false}],
	["sewer", "pit", "pipe", 20.0, [0.4], {"clean": false}],
	["pit", "foul", "pipe", 25.0, [0.4], {"clean": false}],
]

## the eight wheels of the Water Organ, sunwise from the north: colour, what it says on its plate in the Keeper's words, what it feeds.
## `sill`: how high its mouth stands in the basin; when the water falls short the highest go dry first
const VALVES := [
	{"id": "crimson", "feeds": "mouth", "full": 150.0, "sill": 0.9, "name": "the Roar"},
	{"id": "gold", "feeds": "turbine", "full": 150.0, "sill": 0.3, "name": "the Lamps"},
	{"id": "saffron", "feeds": "leat", "full": 50.0, "sill": 0.5, "name": "the Turning, and the gardens after it"},
	{"id": "green", "feeds": "rills", "full": 0.0, "sill": 0.5, "name": "the first garden's gate"},
	{"id": "turquoise", "feeds": "upper", "full": 45.0, "sill": 0.6, "name": "the Still Water"},
	{"id": "blue", "feeds": "pool", "full": 0.0, "sill": 0.5, "name": "the Dome's shadow"},
	{"id": "violet", "feeds": "siphon", "full": 13.0, "sill": 0.8, "name": "the Breath"},
	{"id": "white", "feeds": "tank", "full": 25.0, "sill": 0.0, "name": "ours"},
]
const FILL := 60.0                # the siphon: seconds to fill
const BURST := 35.0               # ... and to run


static func y(id: String) -> float:
	return PLACES[id][2]


static func at(id: String) -> Vector3:
	return Vector3(PLACES[id][0], PLACES[id][2], PLACES[id][1])


## what the wheels stand at, if nobody meddles. day 0 is a Manḍē; the third of the week is the Waters: dry till noon but for the servants
static func timetable(hour: float, day: int, dark := false) -> Dictionary:
	var lamps := hour >= 18.0 or hour < 6.2 or dark
	var v := {"white": 1.0, "crimson": 0.0 if lamps else 1.0, "gold": 1.0 if lamps else 0.0, "saffron": 1.0, "green": 1.0,
		"turquoise": 1.0 if hour >= 6.0 and hour < 23.0 else 0.0, "blue": 1.0, "violet": 1.0 if hour >= 7.0 and hour < 21.0 else 0.0}
	if posmod(day, 7) == 2 and hour >= 6.2 and hour < 12.0:
		for q: String in v:
			v[q] = 1.0 if q == "white" else 0.0
	return v


## what runs, in L/s, with the wheels at v (0 shut to 1 open): each takes what it asks in the order of its sill until the right is spent
static func solve(v: Dictionary) -> Dictionary:
	var left := RIGHT
	var out := {}
	var order := VALVES.duplicate()
	order.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["sill"] < b["sill"])
	for w: Dictionary in order:
		var q := minf(left, float(w["full"]) * clampf(v.get(w["id"], 0.0), 0.0, 1.0))
		out[w["id"]] = q
		left -= q
	out["spill"] = left                       # (over the weir, by the stone mouth)
	out["fall"] = float(out["crimson"]) + left
	out["rills"] = float(out["saffron"]) * float(v.get("green", 1.0))
	out["pool"] = float(out["rills"]) * float(v.get("blue", 1.0))
	out["chasm"] = float(out["fall"]) + float(out["gold"])
	out["kw"] = float(out["gold"]) / 1000.0 * G * (y("basin") - y("turbine")) * 0.72
	out["lamps"] = clampf(float(out["kw"]) / 18.0, 0.0, 1.0)
	return out


## how far the siphon has run: 0 while it fills, else 1 swelling, holding and sinking through its BURST
static func breath(t: float) -> float:
	var p := fposmod(t, FILL + BURST) - FILL
	if p < 0.0:
		return 0.0
	return minf(1.0, p / 2.2) * clampf((BURST - p) / 7.0, 0.0, 1.0)


static func _manning(w: float, d: float, s: float, n := 0.014) -> float:      # a channel running full: L/s
	return w * d * pow(w * d / (w + 2.0 * d), 2.0 / 3.0) * sqrt(maxf(s, 0.0)) / n * 1000.0


static func loss(q: float, bore: float, l: float) -> float:      # metres of head a pipe eats
	var a := PI * bore * bore * 0.25
	var v := q / 1000.0 / a
	return pow(v * 0.013 / pow(bore * 0.25, 2.0 / 3.0), 2.0) * l + 1.5 * v * v / (2.0 * G)


static func jet_lps(high: float, bore_mm: float) -> float:
	return sqrt(2.0 * G * high) * PI * pow(bore_mm / 2000.0, 2.0) * 1000.0 * 0.92


static func audit(ps := PLACES, ls := LINES) -> Dictionary:
	var faults: Array = []
	var net := {}
	var foul := {}
	for l: Array in ls:
		var nm := "%s to %s" % [l[0], l[1]]
		if not ps.has(l[0]) or not ps.has(l[1]):
			faults.append(nm + ": names no place")
			continue
		var o: Dictionary = l[5]
		var a := Vector2(ps[l[0]][0], ps[l[0]][1])
		var b := Vector2(ps[l[1]][0], ps[l[1]][1])
		var run: float = maxf(o.get("len", a.distance_to(b)), 0.5)
		var dy: float = float(ps[l[0]][2]) - float(ps[l[1]][2])
		var q := maxf(l[3], o.get("full", 0.0))
		if dy <= 0.0:
			faults.append("%s: climbs %.2f m" % [nm, -dy])
			continue
		match str(l[2]):
			"channel":
				var c := _manning(l[4][0], l[4][1], dy / run)
				if c < q:
					faults.append("%s: carries %.0f L/s of %.0f" % [nm, c, q])
			"pipe", "siphon":
				var h := loss(maxf(q, o.get("burst", 0.0)), l[4][0], run)
				if h > dy:
					faults.append("%s: needs %.2f m of head and has %.2f" % [nm, h, dy])
				if o.has("jet"):
					var j: Array = o["jet"]
					if float(j[2]) > (dy - h) * 0.8:
						faults.append("%s: jets of %.0f m on %.1f m of head" % [nm, j[2], dy - h])
					if jet_lps(j[2], j[1]) * float(j[0]) > float(o["burst"]):
						faults.append("%s: %d jets want %.0f L/s" % [nm, j[0], jet_lps(j[2], j[1]) * float(j[0])])
					if absf(float(o["burst"]) * BURST / (FILL + BURST) - float(l[3])) > 1.0:
						faults.append("%s: gives %.1f L/s and is fed %.1f" % [nm, float(o["burst"]) * BURST / (FILL + BURST), l[3]])
		net[l[0]] = float(net.get(l[0], 0.0)) - float(l[3])
		net[l[1]] = float(net.get(l[1], 0.0)) + float(l[3])
		if o.get("clean", true) == false:
			foul[l[1]] = true
	for id: String in net:
		if not ["alph", "city", "town", "lake", "foul"].has(id) and absf(float(net[id])) > 0.6:
			faults.append("%s: %+.1f L/s stay there" % [id, net[id]])
	for l: Array in ls:
		if foul.has(l[0]) and (l[5] as Dictionary).get("clean", true):
			faults.append("%s to %s: foul water in a clean way" % [l[0], l[1]])
		if foul.has(l[1]) and (l[5] as Dictionary).get("clean", true) and not foul.has(l[0]) and l[1] != "bowl":
			faults.append("%s: clean and foul meet there" % l[1])
	var day := solve(timetable(12.0, 0))
	var night := solve(timetable(21.0, 0))
	return {"faults": faults, "in": float(net.get("alph", 0.0)) * -1.0, "city": float(net.get("city", 0.0)) + float(net.get("town", 0.0)) + float(net.get("lake", 0.0)), "foul": net.get("foul", 0.0),
		"kw": night["kw"], "day_fall": day["fall"], "night_fall": night["fall"]}
