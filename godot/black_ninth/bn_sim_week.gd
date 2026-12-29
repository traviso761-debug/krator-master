extends RefCounted
## THE WEEK OF THE BLACK NINTH (PLAN.md, sections 6 and 7): who there is, and where each of them is at what hour of which day. Data and plain functions; the sim
## (bn_sim_layer.gd) asks for a person's rows and walks them, nothing here moves or holds anything.
##
## A ROW is [the hour, what one does, where, {more}]. The hour is when one is to BE there, and the walk comes before it; with "go" it is when one sets out.
## WHERE is a spot's name (bn_sim_plan.gd), several of them, a kind of them ("bench*": whichever is free), or "bed". An EVENT is [from, to, rows]: what the day
## of the week puts in place of the ordinary; whoever is out of the house on a raid is so by an event of five or fifty hours.
##
##   Manḍē     the raid is out. 19:30 the smugglers are in the lower court, their captain in the Kindnesses; gone by first light
##   Ṭyūsḍē    before one the six who went by the ropes are in their nets again; 04:30 the raid is home; weighed, carried down, the Sixth taken out of it; noon, the feast; 20:30 the fence
##   Vensḍē    dyeing. 21:00 the small raid, down the ropes
##   Tarsḍē    05:00 it is home. 14:00 the course, before the whole house; at night the two who were never here
##   Firaiḍē  the market of other people's things; a caravan master pays for his brother
##   Sa'arḍē   05:30 two pilgrims set out who are not; 07:00 to 18:00 the toll; nobody speaks
##   Sanḍē     the horses come up; 19:30 the Turning; 22:00 the great raid
## Every name, number and custom here is *proposed*.

const FILE := 0.023                      # hours between two who ride in a file: five metres
const ROAD := 1.42                       # hours from the lower court until one is out of sight on the road, at a beast's pace
const GREAT_OUT := 22.0                  # Sanḍē
const GREAT_HOME := 4.5                  # Ṭyūsḍē
const ROPES_HOME := 0.8                  # Ṭyūsḍē: the six Shadows of it, who carry nothing and do not take the road
const SMALL_OUT := 21.0                  # Vensḍē
const SMALL_HOME := 5.0                  # Tarsḍē
const TURN := [19.5, 20.6]               # Sanḍē, the Turning
const COURSE := [14.0, 16.1]             # Tarsḍē, the course
const FEAST := [12.0, 13.6]              # Ṭyūsḍē
const RIDERS_SWORN := [0, 1, 2, 3, 4, 5]          # of the night's watch: they come home when they would have gone to bed
const RIDERS_RONIN := [0, 1, 2, 3, 4, 5]
const LED_RONIN := [8, 9, 10, 11]
const LED_NOVICE := [34, 35]
const GREAT_SHADOWS := [0, 1, 2, 3, 4, 5]
const SMALL_SHADOWS := [0, 1, 2, 3, 4, 5, 6, 7]
const SCOUTS := [10, 11]
const WATCH6 := [6, 8]                   # who is up at night in the sixth storey
const TOLL := [12, 13, 14, 15, 16, 17]
const NIGHT_RONIN := [18, 19, 20, 21]
const MESS := ["bench*", "stove*", "mend0", "mend1", "about*"]      # (twelve at the table; the rest with the bowl on their knees, or out in the court)
const SIT_UP := ["loft.sit*", "bed"]      # (four can sit there of an evening; the others lie and listen)
const ONCE := ["EAT", "RATION", "WASH", "DRESS", "GIVE"]      # done once, and then one stays where one is
const COTS := ["d.cot0w", "d.cot0e", "d.cot1w", "d.cot1e", "d.cot2w", "d.cot2e", "d.cot3w", "d.cot3e"]


## who lives here: a hundred and eighteen
static func census() -> Array:
	return [
		{"role": "undyed", "n": 12, "tier": "bf11_undyed", "look": "undyed", "labour": 0.7, "mess": "kitchen", "carry": 26.0, "culture": "hillmen"},
		{"role": "novice", "n": 36, "tier": "bf11_novice", "look": "novice", "labour": 0.6, "mess": "kitchen", "carry": 26.0},
		{"role": "ronin", "n": 24, "tier": "bf11_ronin_warden", "look": "ronin", "labour": 0.4, "mess": "ron", "carry": 30.0},
		{"role": "sworn", "n": 16, "tier": "bf11_sworn", "look": "sworn", "labour": 0.3, "mess": "s2", "carry": 30.0},
		{"role": "shadow", "n": 12, "tier": "bf11_shadow", "look": "shadow", "labour": 0.4, "mess": "s6", "carry": 28.0},
		{"role": "purse", "n": 1, "tier": "bf11_lieutenant", "look": "silk", "labour": 0.1, "mess": "s3", "age": "elder", "sex": "m", "carry": 12.0},
		{"role": "tongue", "n": 1, "tier": "bf11_lieutenant", "look": "silk", "labour": 0.1, "mess": "s5", "sex": "m", "carry": 12.0},
		{"role": "hand", "n": 1, "tier": "bf11_lieutenant", "look": "silk", "labour": 0.1, "mess": "s7", "sex": "f", "carry": 12.0},
		{"role": "abbot", "n": 1, "tier": "bf11_sweeper", "look": "sweeper", "labour": 0.3, "mess": "kitchen", "sex": "m", "age": "elder", "carry": 12.0},
		{"role": "keeper", "n": 1, "tier": "novice", "people": "historians", "look": "monk", "labour": 0.1, "mess": "s2", "carry": 12.0, "culture": "historians"},
		{"role": "maskmaker", "n": 1, "tier": "bf11_novice_six", "look": "novice6", "labour": 0.2, "mess": "bench", "age": "elder", "carry": 12.0},
		{"role": "dyer", "n": 1, "tier": "bf11_novice_six", "look": "novice6", "labour": 0.5, "mess": "kitchen", "sex": "m", "carry": 26.0},
		{"role": "cook", "n": 1, "tier": "bf11_undyed", "look": "undyed", "labour": 0.5, "mess": "kitchen", "sex": "f", "carry": 20.0},
		{"role": "cooksman", "n": 1, "tier": "bf11_undyed", "look": "undyed", "labour": 0.5, "mess": "kitchen", "sex": "m", "carry": 26.0},
		{"role": "smith", "n": 1, "tier": "bf11_ronin_warden", "look": "ronin", "labour": 0.9, "mess": "kitchen", "sex": "m", "carry": 30.0},
		{"role": "smithsman", "n": 1, "tier": "bf11_novice_two", "look": "novice2", "labour": 0.8, "mess": "kitchen", "carry": 28.0},
		{"role": "captive", "n": 6, "tier": "town", "people": "xanadu", "look": "guest", "labour": 0.0, "mess": "charity", "carry": 12.0},
		{"role": "host", "n": 1, "tier": "bf11_novice_six", "look": "novice6", "labour": 0.2, "mess": "charity", "sex": "m", "age": "elder", "carry": 20.0},
	]


## who comes and goes: thirty-three
static func strangers() -> Array:
	var X := "xanadu"
	return [
		{"role": "smuggler", "n": 9, "tier": "cut_contraband_smuggler", "people": "northern_pass_caravaneers", "look": "drover", "carry": 30.0, "culture": "matok"},
		{"role": "fence", "n": 3, "tier": "silent_moot_broker", "people": "northern_pass_caravaneers", "look": "merchant", "carry": 30.0, "culture": "matok"},
		{"role": "spy", "n": 2, "tier": "sultan_court", "people": X, "look": "lady", "carry": 10.0},
		{"role": "stranger", "n": 8, "tier": "merchant_guild", "people": X, "look": "merchant", "carry": 30.0},
		{"role": "drover", "n": 2, "tier": "cempu_yak_teamster", "people": "northern_pass_caravaneers", "look": "drover", "carry": 40.0, "culture": "hillmen"},
		{"role": "bashi", "n": 3, "tier": "xan_silk_karavan_bashi", "people": "catch_twins_caravaneers", "look": "merchant", "carry": 20.0, "culture": "catch_twins_caravaneers", "sex": "m"},
		{"role": "pilgrim", "n": 6, "tier": "qib_kora_pilgrim", "people": X, "look": "pilgrim", "carry": 12.0},
	]


## which body a person wears: [people, tier]; empty for what the census says
static func dress(role: String, k: int) -> Array:
	match role:
		"novice", "smithsman":
			return ["bandits", ["bf11_novice_two", "bf11_novice", "bf11_novice_six"][mini(2, k / 12)]]
		"captive":
			return [["xanadu", "salvager_xanadui"], ["xanadu", "merchant_guild"], ["xanadu", "town"], ["xanadu", "sultan_factor"], ["xanadu", "rich"], ["historians", "cartographer"]][k]
		"smuggler":
			return ["northern_pass_caravaneers", ["cut_contraband_smuggler", "cempu_yak_teamster", "cut_contraband_smuggler", "matok_salvage_drover"][k % 4]]
		"fence":
			return ["northern_pass_caravaneers", "silent_moot_broker" if k == 0 else "matok_salvage_drover"]
		"spy":
			return ["xanadu", "sultan_court" if k == 0 else "mint_assessor"]
		"stranger":
			return [["xanadu", "salvager_xanadui"], ["catch_twins_caravaneers", "jabal_camel_drover"], ["bandits", "ih_broken_stair_footpad"], ["northern_pass_caravaneers", "silent_moot_broker"], ["xanadu", "koldlod_miner"], ["xanadu", "sultan_factor"],
				["catch_twins_caravaneers", "gills_salt_peddler"], ["xanadu", "money_changer"]][k]
		"bashi":
			return ["catch_twins_caravaneers", "xan_silk_karavan_bashi"] if k == 0 else ["xanadu", "hired_musketeer"]
		"pilgrim":
			return ["xanadu", ["qib_kora_pilgrim", "pilgrim_festival_longsong", "town"][k % 3]]
	return []


## and which of the plain figures one sees from a long way off (bn_sim_person.gd)
static func look_of(role: String, k: int, was: String) -> String:
	match role:
		"novice":
			return ["novice2", "novice4", "novice6"][mini(2, k / 12)]
		"captive":
			return ["guest", "merchant", "guest", "merchant", "merchant", "monk"][k]
		"fence":
			return "merchant" if k == 0 else "drover"
		"spy":
			return "lady" if k == 0 else "merchant"
		"stranger":
			return ["guest", "drover", "guest", "merchant", "guest", "merchant", "drover", "merchant"][k]
		"bashi":
			return "merchant" if k == 0 else "guard"
	return was


# ------------------------------------------------------------------ who is out, and what became of them
## at a minute: which of the four are out of the house
static func out_at(t: float) -> Dictionary:
	var wd := posmod(int(floorf(t / 1440.0)), 7)
	var h := fposmod(t / 60.0, 24.0)
	return {"great": wd == 6 and h >= GREAT_OUT or wd == 0 or wd == 1 and h < GREAT_HOME, "small": wd == 2 and h >= SMALL_OUT or wd == 3 and h < SMALL_HOME,
		"toll": wd == 5 and h >= 7.0 and h < 18.0, "scouts": wd == 5 and h >= 5.5 or wd == 6 or wd < 3 or wd == 3 and h < 17.0}


static func dice(a: int, b: int) -> float:
	var x := (a * 73856093) ^ (b * 19349663) ^ 90210
	x = ((x ^ (x >> 13)) * 1274126177) & 0x7FFFFFFF
	x = (x ^ (x >> 16)) & 0x7FFFFFFF
	return float(x % 100000) / 100000.0


## the week a day belongs to, counted from its Sanḍē: the great raid that is out on Manḍē set out in it
static func week_of(day: int) -> int:
	return int(floorf((day + 1) / 7.0))


## how a week's raid went: {how ("well", "short", "nothing"), load {good: kg}, hurt [which of the riders]}
static func raid(which: String, week: int) -> Dictionary:
	var r := dice(week, 11 if which == "great" else 23)
	var how := "well" if r < 0.70 else ("short" if r < 0.92 else "nothing")
	if week == 26 and which == "great":      # (the one that comes home on the first night of all: whoever sees it must see it laden)
		how = "well"
	var k: float = {"well": 1.0, "short": 0.45, "nothing": 0.0}[how]
	var b := func(i: int, lo: float, hi: float) -> float: return snappedf(lerpf(lo, hi, dice(week, 100 + i)) * k, 0.5)
	if which == "great":
		var load := {"iron": b.call(1, 120.0, 190.0), "gunlocks": b.call(2, 40.0, 80.0), "powder": b.call(3, 20.0, 60.0), "tea": b.call(4, 40.0, 80.0), "salt": b.call(5, 20.0, 60.0), "barley": b.call(6, 90.0, 150.0),
			"cloth": b.call(7, 60.0, 96.0), "gold": b.call(8, 3.0, 6.0)}
		var hurt: Array = [1 + 2 * int(dice(week, 31) * 6.0)] if how == "well" else [2 * int(dice(week, 31) * 6.0), 1 + 2 * int(dice(week, 32) * 6.0)]
		return {"how": how, "load": load, "hurt": hurt}
	if which == "small":
		return {"how": how, "load": {"gold": b.call(9, 1.0, 3.0), "gunlocks": b.call(10, 16.0, 40.0), "tea": b.call(11, 16.0, 40.0), "cloth": b.call(12, 16.0, 40.0)}, "hurt": [int(dice(week, 33) * 8.0)] if how != "well" else []}
	return {"how": "well", "load": {"barley": lerpf(45.0, 75.0, dice(week, 113)), "salt": lerpf(10.0, 24.0, dice(week, 114)), "butter": lerpf(8.0, 16.0, dice(week, 115))}, "hurt": []}


# ------------------------------------------------------------------ the ordinary day
## the seat in the chant hall of one of the sixty-four
static func seat(n: int) -> String:
	return "q.sing%d" % (posmod(n % 2 * 32 + n / 2, 64))


## those of the wardens who are here by day, and have slept
static func on_hand(wd: int) -> Array:
	var out: Array = []
	for k in 24:
		if k in NIGHT_RONIN or wd < 2 and (k in RIDERS_RONIN or k in LED_RONIN) or wd == 5 and k in TOLL:
			continue
		out.append(k)
	return out


## the hours of one day, for a person who has nothing else to do that day. wd: 0 is Manḍē; D: the day's number
static func prog(role: String, k: int, wd: int, D: int) -> Array:
	match role:
		"undyed":
			return _undyed(k, wd, D)
		"novice":
			return _novice(k, wd, D)
		"ronin":
			return _ronin(k, wd, D)
		"sworn":
			return _sworn(k, wd, D)
		"shadow":
			return _shadow(k, wd, D)
		"purse":
			return [[5.9, "EAT", "s3.pledge"], [6.4, "WORK", "purse"], [11.9, "EAT", "purse"], [12.4, "READ", "s3.pledge"], [13.4, "WORK", "purse"], [18.2, "EAT", "purse"], [18.7, "TALK", "s3.see0"], [20.4, "REST", "purse"], [21.9, "SLEEP", "bed"]]
		"tongue":
			return [[6.4, "EAT", "s5.beards"], [7.0, "WORK", "tongue"], [10.6, "WORK", "s5.glass*", {"round": 30.0}], [12.2, "EAT", "tongue"], [12.8, "WORK", "tongue"], [16.4, "WORK", "s5.beards"], [18.3, "EAT", "tongue"], [18.9, "REST", "s5.guest1"], [21.6, "SLEEP", "bed"]]
		"hand":
			return [[6.8, "EAT", "s7.wait"], [7.6, "REST", "s7.wait"], [8.0, "WORK", "hand"], [12.3, "EAT", "hand"], [13.0, "REST", "s7.wait"], [14.0, "WORK", "hand"], [18.5, "EAT", "hand"], [19.2, "WORK", "hand"], [20.4, "REST", "s7.wait"], [22.4, "SLEEP", "bed"]]
		"keeper":
			return [[5.5, "EAT", "keeper"], [6.1, "WORK", "keeper"], [10.0, "READ", "read1"], [11.0, "WORK", "keeper"], [12.0, "EAT", "keeper"], [12.6, "WORK", "keeper"], [15.6, "READ", "read0"], [16.4, "WORK", "keeper"], [18.4, "EAT", "keeper"], [19.0, "READ", "keeper"], [22.0, "SLEEP", "bed"]]
		"maskmaker":
			return [[5.6, "EAT", "mask"], [6.1, "WORK", "mask"], [11.0, "PRAY", "kora.p0"], [11.7, "EAT", "mask"], [12.3, "WORK", "mask"], [16.0, "PRAY", "kora.p3"], [16.8, "WORK", "mask"], [19.4, "EAT", "mask"], [20.0, "REST", "mask"], [21.4, "SLEEP", "bed"]]
		"dyer":
			return [[5.0, "WASH", "q.wash*"], [5.4, "RATION", "ration*"], [5.7, "EAT", seat(50)], [6.6, "WORK", "u.dyer0"], [11.7, "EAT", "u.dyer0"], [12.2, "WORK", "u.dyer0"], [14.8, "WORK", "u.board"], [15.6, "WORK", "u.dyer0"], [17.9, "EAT", seat(50)], [18.4, "TALK", ["warm0", "warm1", "warm2", "eat*"]], [20.4, "SLEEP", "bed"]]
		"cook":
			return [[3.5, "WORK", "q.cook"], [7.6, "RATION", "ration0"], [7.8, "EAT", "eat0"], [8.4, "WORK", "q.cook"], [12.3, "EAT", "eat0"], [12.9, "REST", "warm0"], [13.6, "WORK", "q.cook"], [18.0, "EAT", "eat0"], [18.5, "WORK", "q.cook"], [19.7, "SLEEP", "bed"]]
		"cooksman":
			return [[3.9, "WORK", "ration8"], [7.3, "RATION", "ration8"], [7.5, "EAT", "eat1"], [8.0, "WORK", "eat2"], [9.0, "WORK", "q.churn"], [11.4, "WORK", "eat2"], [12.4, "EAT", "eat1"], [13.0, "WORK", "eat3"], [16.6, "WORK", "ration8"], [18.6, "EAT", "eat1"], [19.2, "TALK", "warm1"], [20.6, "SLEEP", "bed"]]
		"smith":
			return [[4.9, "RATION", "ration*"], [5.2, "EAT", "eat3"], [6.4, "WORK", "u.smith"], [11.8, "EAT", "u.smith"], [12.5, "WORK", "u.smith"], [16.9, "EAT", "u.smith"], [17.7, "TALK", ["loft.sit3", "loft.sit*", "bed"]], [20.2, "SLEEP", "bed"]]
		"smithsman":
			return [[4.9, "RATION", "ration*"], [5.2, "EAT", "eat4"], [6.4, "WORK", "u.bellows"], [9.0, "HAUL", "u.bellows", {"who": "smith"}], [9.7, "WORK", "u.bellows"], [11.8, "EAT", "u.bellows"], [12.5, "WORK", "u.bellows"], [17.9, "EAT", seat(51)], [18.4, "TALK", ["comb.sit4", "comb.sit5", "comb.sit*"]], [20.6, "SLEEP", "bed"]]
		"captive":
			var here := "u." + str(["cell.locksmith", "cell.chess.a", "cell.chess.b", "cell.taxman", "cell.brother", "cell.surveyor"][k])
			var play: String = ["FILE", "PLAY", "PLAY", "COUNT", "SIT", "READ"][k]
			return [[6.0 + 0.1 * k, "EAT", here], [6.6, play, here], [12.2, "EAT", here], [12.7, play, here], [18.6, "EAT", here], [19.2, play, here], [22.8 - 0.1 * k, "SLEEP", "bed"]]
		"host":
			return [[5.2, "WORK", "u.host"], [6.9, "EAT", "ch.table0"], [7.4, "WORK", "u.host"], [9.0, "TALK", "ch.visit*", {"round": 25.0}], [11.0, "WORK", "u.host"], [12.8, "EAT", "ch.table0"], [13.4, "WORK", "u.host"], [16.0, "WORK", "u.quay"], [17.0, "WORK", "u.host"], [19.4, "EAT", "ch.table0"], [20.0, "REST", "ch.table0"],
				[22.4, "SLEEP", "bed"]]
		"abbot":
			return _abbot(wd, D)
	return [[0.0, "AWAY", "gone"]]


## the undyed: three with the mules, two at the water, two for the kitchen's fire, one with a broom, two who are awake in the Comb by night, and two who hum
static func _undyed(k: int, wd: int, D: int) -> Array:
	var eat := seat(38 + k)
	var R: Array = []
	if k <= 2:
		R = [[4.9, "WORK", "feed%d" % k], [6.1, "WASH", "q.wash*"], [6.6, "EAT", eat], [7.6, "WORK", ["dung", ["tack", "feed5"], "feed4"][k]], [9.4, "HAUL", "feed%d" % (k + 3), {"who": "mules"}], [11.9, "EAT", eat], [12.8, "WORK", ["up.sweep", "dung", ["tack", "feed5"]][k]], [15.9, "WORK", ["feed3", "feed4", "groom"][k]], [17.6, "EAT", eat], [18.4, "TALK", SIT_UP],
			[20.6, "SLEEP", "bed"]]
		if k == 1:      # (one goes and looks at them once more with a lamp. They look at him)
			R.append([19.9, "WORK", "feed1"])
	elif k <= 4:
		R = [[4.9, "WASH", "q.wash*"], [5.5, "HAUL", "dip*", {"who": "water"}], [8.1, "EAT", eat], [8.8, "HAUL", "dip*", {"who": "water"}], [12.0, "EAT", eat], [12.9, "HAUL", "dip*", {"who": "water"}], [16.2, "WORK", "mast" if k == 3 else "trough"], [17.5, "EAT", eat], [18.4, "TALK", SIT_UP], [20.6, "SLEEP", "bed"]]
	elif k == 5:
		R = [[3.8, "WORK", "q.stoker"], [8.1, "EAT", eat], [8.7, "WORK", "q.stoker"], [11.6, "EAT", eat], [12.3, "REST", "warm2"], [14.0, "HAUL", "eat4", {"who": "mules"}], [17.4, "EAT", eat], [18.3, "TALK", SIT_UP], [19.7, "SLEEP", "bed"]]
	elif k == 6:
		R = [[6.4, "WASH", "q.wash*"], [6.9, "EAT", eat], [7.7, "WORK", "up.sweep"], [9.2, "WORK", "q.fold1"], [11.65, "WORK", "q.stoker"], [15.0, "EAT", eat], [15.6, "WORK", "q.stoker"], [19.4, "EAT", eat], [20.2, "TALK", SIT_UP], [22.2, "SLEEP", "bed"]]
	elif k == 7:
		R = [[4.8, "WASH", "q.wash*"], [5.5, "EAT", eat], [6.6, "WORK", "sweep.a"], [9.3, "WORK", "q.fold2"], [11.8, "EAT", eat], [12.8, "WORK", "sweep.b" if D % 2 else "sweep.a"], [16.5, "WORK", "lamps"], [17.7, "EAT", eat], [18.5, "WORK", "juniper"], [19.6, "TALK", SIT_UP], [20.8, "SLEEP", "bed"]]
	elif k <= 9:      # by night, one at each end of nobody
		R = [[5.1, "EAT", eat], [6.0, "SLEEP", "bed"], [13.4, "WASH", "warm1" if k == 8 else "q.wash*"], [13.7, "EAT", eat], [14.5, "WORK", "larch" if k == 8 else "q.fold1"], [17.5, "TALK", SIT_UP], [19.0, "EAT", eat], [20.3, "WORK", "q.watch%d" % (k - 8)]]
	else:             # Dust and Other Dust
		R = [[5.9, "EAT", eat], [6.6, "SLEEP", "bed"], [13.8, "EAT", eat], [14.6, "WORK", ["wheel.oil", "sweep.a"][k - 10]], [16.8, "TALK", "warm%d" % (k - 9)], [18.0, "EAT", eat], [19.9, "WORK", "hum%d" % (k - 10)]]
		if k == 11 and wd < 7:
			R[3][2] = "q.fold0"
	if D % 2 == k % 2:
		R.append([[6.4, 6.4, 6.4, 7.9, 7.9, 7.95, 6.75, 5.3, 13.55, 13.55, 13.6, 13.6][k], "RATION", "ration*"])
	return R


## the novices: up before it is light, half of them struck at in the dojo while the other half sings; then each to what he was given
static func _novice(k: int, wd: int, D: int) -> Array:
	var me := seat(k)
	var up := 4.45 + 0.17 * (k % 4)
	var j := k / 2
	var R: Array = [[up, "WASH", "q.wash*"]]
	if (k + D) % 2 == 0:      # whose morning it is in the dojo
		R.append([5.6, "TRAIN", "d.form%d" % j if j < 8 else ("d.post%d" % (j - 8) if j < 16 else ["d.sand", "d.rope0"][j - 16])])
	else:
		R.append([5.5, "SING", me])
	if D % 2 == j % 2:
		R.append([6.95 + 0.07 * (k % 6), "RATION", "ration*"])
	R.append_array([[7.45, "EAT", me], [12.0, "EAT", me], [17.55, "EAT", me], [18.1, "TALK", ["comb.sit%d" % (k % 6), "ups%d" % (k % 8), "warm*", me]], [19.3, "SING", me], [20.5, "SLEEP", "bed"]])
	var dusk := k % 9 == (D % 4) + 3 or k % 9 == (D % 4) + 5      # (eight of them, by turns, at the wheel in the upper court)
	if dusk and k > 0 and not k in [13, 14]:
		var n := k / 9 * 2 + (0 if k % 9 == (D % 4) + 3 else 1)
		R.append([18.75, "WORK", "turn%d" % n])
	var job := [["clerk", "clerk"], ["u.dyer1", "u.dyer1"], ["u.dyer2", "u.dyer2"], ["u.striker", "u.striker"], ["q.fold0", "q.churn"], ["wheel0", "wheel1"], ["PAGE", "d.post7"], ["PAGE", "read3"], ["PAGE", "c.windlass_n"], ["PAGE", "c.windlass_s"],
		["lamps.a", "lamps.a"], ["lamps.b", "lamps.b"], ["kora.oil", "kora.oil"], ["u.tally", "SUPPER"], ["u.lane", "u.lane"]]
	if k < job.size():
		var a := str(job[k][0])
		var b := str(job[k][1])
		if a == "PAGE":
			R.append([8.0, "PAGE", "ration*", {"drops": drops(k, D), "then": b}])
		else:
			R.append([8.1, "WORK", a])
		if b == "SUPPER":
			R.append_array([[12.8, "WORK", "u.tally"], [16.9, "PAGE", "ration*", {"drops": ["charity"], "then": "u.supper"}]])
			R = R.filter(func(r: Array) -> bool: return not (r[1] == "EAT" and float(r[0]) == 17.55) and r[1] != "TALK")
			R.append([18.9, "EAT", me])
		else:
			R.append([12.8, "WORK", b])
		if k == 0:      # (the clerk of the gate eats at his window: somebody might come)
			R = R.filter(func(r: Array) -> bool: return not (r[1] in ["EAT", "TALK", "SING"] and float(r[0]) > 9.0))
			R.append_array([[12.0, "EAT", "clerk"], [12.4, "WORK", "clerk"], [17.8, "EAT", "clerk"], [18.2, "WORK", "clerk"]])
		if k in [1, 2, 3]:      # (and those below eat where they are)
			for r: Array in R:
				if r[1] == "EAT" and float(r[0]) > 9.0 and float(r[0]) < 14.0:
					r[2] = b
	elif k < 23:      # eight who carry
		R.append_array([[8.1, "HAUL", "drill%d" % (k - 15), {"who": "store"}], [12.8, "HAUL", "drill%d" % (k - 15), {"who": "store"}]])
	elif k < 26:      # three for whoever is in silk
		var there: String = ["s4.still", "s4.bench", "s5.tailor"][k - 23]
		R.append([8.8, "WORK", there])
		for r: Array in R:
			if r[1] == "EAT" and float(r[0]) > 9.0 and float(r[0]) < 14.0:
				r[2] = there
	else:             # ten who are being made into something
		var q := k - 26
		R.append_array([[8.2, "TRAIN", ["d.rope0", "d.rope1", "c.queue0", "c.queue2", "c.queue4", "c.queue6", "d.spar0w", "d.spar0e", "d.form1", "d.form5"][q]],
			[12.9, "TRAIN", ["c.queue1", "c.queue3", "c.queue5", "d.post0", "d.post2", "d.post4", "d.sand", "d.post3", "d.post5", "d.form3"][q]]])
	return R


## what a page carries, and to whom
static func drops(k: int, D: int) -> Array:
	match k:
		6:
			return ["s2"]
		7:
			return ["s3", "s5", "s6"] if D % 2 == 0 else ["s6", "s7"]
		8:
			return ["ron", "bench"]
	return ["charity"] if D % 2 == 0 else ["ron", "mules"]


## the men who were not paid. Three watches of the gates by day, four of them by night, a drill, dice, and a wall to write on
static func _ronin(k: int, wd: int, D: int) -> Array:
	if k in NIGHT_RONIN:
		var post: String = ["gate.in", "up.w", "porch.w", "st.e"][k - 18]
		return [[7.0, "RATION", ["mend0", "mend1", "stove*", "bench*"]], [7.2, "EAT", MESS], [7.8, "SLEEP", "bed"], [14.6, "EAT", MESS], [15.2, "REST", ["stove*", "about*", "bench*"]], [17.0, "DICE", ["dice*", "about*"]], [19.6, "EAT", MESS], [20.9, "WORK", post]]
	var on := on_hand(wd)
	var o := on.find(k)
	var R: Array = [[5.7, "WASH", ["warm*", "stove*"]], [6.2, "TRAIN", "drill%d" % o if o >= 0 and o < 16 else "about*"], [7.35, "RATION", ["mend0", "mend1", "stove*", "bench*"]], [7.5, "EAT", MESS], [12.4, "EAT", MESS], [18.0, "EAT", MESS], [22.2, "SLEEP", "bed"]]
	if o < 0:      # (out, or in bed after it: what is left of his day)
		R.append_array([[8.2, "REST", ["stove*", "about*", "bench*"]], [13.0, "REST", ["stove*", "about*", "bench*"]], [18.6, "DICE", ["dice*", "about*"]]])
		return R
	var post: String = ["gate.in", "fore.w", "st.w", "up.e", "porch.e", "bar0", "fore.e"][mini(o / 3, 6)]
	var free := ["mend0", "tack", "d.bay6", "d.grind", "mend1", "d.bay7", "d.bay4", "about0", "about1", "about2", "about3", "about4", "about5"]
	var mine: Array = [free[(o * 2 + D) % free.size()], free[(o * 2 + 5 + D) % free.size()], "about*", "ups*"]
	match o % 3:
		0:
			R.append_array([[8.2, "WORK", post], [13.1, "WORK", mine], [15.4, "TALK", ["about*", "ups*"], {"round": 45.0}], [18.6, "DICE", ["dice*", "stove*", "about*"]]])
		1:
			R.append_array([[8.2, "WORK", mine], [10.4, "TALK", ["about*", "ups*"], {"round": 45.0}], [13.2, "WORK", post], [18.6, "DICE", ["dice*", "stove*", "about*"]]])
			R = R.filter(func(r: Array) -> bool: return not (r[1] == "EAT" and float(r[0]) == 18.0))
			R.append([17.45 if post != "bar0" else 18.2, "EAT", MESS])      # (from the bar it is a long way to supper)
		_:
			R = R.filter(func(r: Array) -> bool: return not (r[1] == "EAT" and float(r[0]) == 18.0))
			R.append_array([[8.2, "WORK", mine], [10.0, "WORK", "groom" if o == 2 else mine], [13.0, "TALK", ["about*", "ups*"], {"round": 45.0}], [15.0, "REST", ["stove*", "about*", "bench*"]], [16.5, "EAT", MESS], [17.5, "WORK", post if post != "bar0" else "bar1"], [20.8, "TALK", ["stove*", "bench*"]]])
	return R


## the sworn: eight by night and eight by day, and eight beds
static func _sworn(k: int, wd: int, D: int) -> Array:
	if k < 8:
		var few := wd == 0 or wd == 6      # (the nights the raid is out there are two of them left)
		var post: String = ["s3.guard0", "read1", "kora.w", "kora.e", "s3.guard1", "s5.glass1", "s3.guard0" if few else "pledges", "read1" if few else "read2"][k]
		var day: String = ["count3", "read2", "d.bay0", "d.bay2", "count4", "poles1", "pledge.see", "poles0"][k]
		var sit: Array = ["read*", "poles*", "forge*"] if not k in [2, 3] else [day]      # (they eat when the others do not: there are eight cushions round the table)
		return [[4.3, "EAT", ["forge*", "read*"]], [4.85, "TALK", ["read*", "poles*", "forge*"]], [5.4, "SLEEP", "bed"], [12.8, "EAT", ["read*", "forge*"]], [13.8, "WORK", day], [17.1, "EAT", ["forge*", "read*"]], [17.75, "WORK", day], [19.0, "TALK", sit], [20.6, "WORK", post] if wd < 6 or k > 5 else [20.6, "REST", ["read*", "poles*", "forge*"]]]
	var j := k - 8
	var at := "forge%d" % j
	var work: String = ["forge0", "forge1", "forge2", "forge3", "count0", "count1", "count2", "pledges"][j]
	var R: Array = [[4.9, "EAT", at], [6.0, "TRAIN" if j < 4 else "WORK", ["d.spar0w", "d.spar0e", "d.spar1w", "d.spar1e"][j] if j < 4 else at], [8.0, "WORK", work], [12.0, "EAT", at], [12.8, "WORK", work], [18.0, "EAT", at], [18.6, "TALK", ["read*", "poles*", "forge*"]], [20.6, "SLEEP", "bed"]]
	if j == 7:
		R[3][2] = work
	return R


## the twelve. At night whoever is in lies in his net, all but the seventh and the ninth man, who have the watch; by day every other one of them lies down again:
## so that whenever one comes there is somebody under the ceiling
static func _shadow(k: int, wd: int, D: int) -> Array:
	var mine := "s6.%d" % ((k * 5 + D) % 12)
	var next := "s6.%d" % ((k * 5 + 3 + D) % 12)
	var j := k / 2
	if k % 2 == 0:
		var out: String = ["d.bow1", "d.rope2", "steps1", "d.bow-1", "d.rope3", "steps-1"][j]
		var R: Array = [[0.2, "WORK", [next, "s6.*"], {"round": 60.0}], [7.0, "EAT", [mine, "s6.*"]], [7.5, "SLEEP", "bed"]] if k in WATCH6 else [[0.7, "SLEEP", "bed"], [5.2, "WORK", [next, "s6.*"], {"round": 60.0}], [7.0, "EAT", [mine, "s6.*"]], [9.5, "SLEEP", "bed"]]
		R.append_array([[15.6, "EAT", [next, "s6.*"]], [16.6, "TRAIN" if j != 2 and j != 5 else "WORK", out]])
		if j == 2 or j == 5:
			R.append([23.4, "EAT", [mine, "s6.*"]])
		else:
			R.append_array([[19.2, "EAT", [mine, "s6.*"]], [20.0, "WORK", [mine, "s6.*"], {"round": 60.0}]])
		return R
	return [[5.6, "PRAY", ["s6.8", mine, "s6.*"]], [6.4, "EAT", [mine, "s6.*"]], [7.0, "WORK", [next, "s6.*"], {"round": 60.0}], [9.6, "TRAIN", ["d.rope2", "kora.p2", "d.bow1", "s6.11", "d.rope3", "kora.p3"][j]], [13.0, "EAT", [mine, "s6.*"]], [13.6, "WORK", [next, "s6.*"], {"round": 60.0}], [18.4, "EAT", [mine, "s6.*"]], [19.0, "PRAY", [next, "s6.*"]],
		[21.4, "SLEEP", "bed"]]


## the old man with the broom. By turns the dojo, the Comb and the quay while everybody is asleep; then the court, the way round, the larch; by the time the
## lamps are lit he is at the gate; and by ten at night there is nobody sweeping anywhere
static func _abbot(wd: int, D: int) -> Array:
	var dark: Array = [["d.sweeper", 4.2], ["u.quay", 4.6], ["q.sweep", 4.2], ["d.sweeper", 4.2], ["q.sweep", 4.2], ["u.quay", 4.6], ["d.sweeper", 4.2]][wd]
	var R: Array = [[dark[1], "WORK", dark[0]], [5.55, "WORK", "wheel.sweep"], [7.15, "RATION", "ration*"], [7.4, "EAT", "eat4"], [7.85, "WORK", "yard"], [8.6, "WORK", "kora.sweep"], [11.3, "WORK", "larch"], [12.9, "EAT", "eat4"], [13.8, "WORK", "sweep"], [15.2, "PRAY", "fore.p3"], [16.2, "WORK", "fore.sweep"], [19.0, "EAT", "fore.p3"], [21.0, "WORK", "s8.sweep"], [21.75, "DRESS", "s9.sit"], [22.0, "PRESIDE", "s9.night"],
		[22.45, "PRESIDE", "s9.round"], [23.62, "WATCH", "s9.win"], [23.85, "SLEEP", "bed"]]      # (in the great chair, with the mask on; nine times round the table; and at the window without it)
	if wd == 2 or wd == 5:      # (twice a week the white room is swept by day, in case there should be anybody in it)
		R = R.filter(func(r: Array) -> bool: return float(r[0]) < 11.0 or float(r[0]) > 16.0)
		R.append_array([[11.0, "WORK", "s8.sweep"], [12.6, "EAT", "s8.sweep"], [13.2, "WORK", "s8.sweep"], [14.6, "PRAY", "kora.p4"]])
	return R


# ------------------------------------------------------------------ what the day of the week puts in place of that
## [[from, to, rows]...] in the hours of day D. A later one lies on an earlier one. The first are the house's own, the last the raids and the strangers
static func events(role: String, k: int, wd: int, D: int) -> Array:
	var E: Array = []
	match wd:
		0:
			if role == "novice" and k >= 15 and k < 19:      # four who are sent for when it is dark
				E.append([19.2, 23.1, [[19.4, "HAUL", "drill%d" % (k - 15), {"who": "night"}], [22.5, "EAT", "eat*"]]])
			if role == "purse":
				E.append([18.4, 23.6, [[19.5, "TALK", "nobody"], [21.3, "WORK", "u.purse"], [22.1, "WORK", "purse"]]])
			if role == "tongue":
				E.append([18.2, 24.4, [[18.3, "EAT", "tongue"], [20.7, "WORK", "s4.host"], [24.1, "REST", "s5.guest1"]]])
			if role == "undyed" and k in [0, 1, 6, 7]:      # they have the yard to themselves
				E.append([9.6, 11.6, [[9.7, "PLAY", "play%d" % {0: 0, 1: 1, 6: 2, 7: 3}[k]]]])
		1:
			if role == "purse":
				E.append([3.8, 9.4, [[4.6, "WORK", "u.purse"], [8.0, "WORK", "scale.see"]]])
			if role == "novice" and k >= 15 and k < 23:      # what is carried down before breakfast tastes better
				E.append([4.4, 7.3, [[5.0, "HAUL", "drill%d" % (k - 5) if k < 21 else "see%d" % (k - 17), {"who": "store"}]]])
			if role == "novice" and k == 13:
				E.append([4.4, 7.3, [[4.95, "WORK", "u.tally"]]])
			if role == "sworn" and k in [6, 7]:
				E.append([4.0, 7.3, [[4.7, "WORK", "scale.pole" if k == 6 else "scale.book"]]])
			var n := -1
			if role == "novice" and not k in [0, 23, 24, 25]:
				n = k
			elif role == "undyed" and k < 8:
				n = 38 + k
			elif role == "ronin" and not k in NIGHT_RONIN and k < 22:
				n = 46 + k if k < 18 else -1
			elif role == "dyer":
				n = 36
			if n >= 0 or role in ["cook", "cooksman", "smithsman"]:
				var at: String = seat(n) if n >= 0 else {"cook": "eat0", "cooksman": "eat1", "smithsman": "eat2"}[role]
				E.append([FEAST[0] - 0.1, FEAST[1], [[FEAST[0], "EAT", at, {"feast": true, "till": FEAST[1] - 0.4 + _late(role, k)}]]])
			if role == "novice" and k >= 15 and k < 19:
				E.append([19.2, 23.1, [[19.8, "HAUL", "drill%d" % (k - 15), {"who": "night"}], [22.5, "EAT", "eat*"]]])
		2:
			if role == "novice" and k >= 27 and k < 33:      # whoever has earned a dye waits for it
				E.append([8.0, 11.6, [[8.6 + 0.4 * (k - 27), "WORK", ["u.wait0", "u.wait1", "u.wait2", "u.wait3", "u.wait4", "u.rope"][k - 27]]]])
		3:
			var s := course_seat(role, k)
			if s != "":
				var from: float = 13.0 if role == "novice" and k >= 26 else COURSE[0] - 0.1
				E.append([from, COURSE[1], [[from + 0.1, "TRAIN" if s.begins_with("c.queue") else ("WORK" if s == "c.book" else "WATCH"), s, {"till": COURSE[1] - 0.1 + _late(role, k)}]]])
			if role == "tongue":
				E.append([20.3, 24.7, [[20.6, "REST", "s5.beards"], [21.3, "WORK", "s5.guest1"], [22.9, "WORK", "s5.beards"], [24.3, "REST", "s5.guest1"]]])
			if role == "hand":
				E.append([20.3, 25.0, [[20.8, "WORK", "hand"], [24.6, "REST", "s7.wait"]]])
			if role == "abbot":
				E.append([13.0, 16.3, [[13.8, "WATCH", "c.alone"]]])
		4:
			if role == "purse":
				E.append([7.6, 13.4, [[9.0, "WORK", "sell8"], [12.1, "EAT", "sell8"], [12.5, "WORK", "sell8"]]])
			if role == "undyed" and k == 7:      # the shoes that nobody has come back for
				E.append([7.6, 17.3, [[8.1, "WORK", "sell5"], [11.8, "EAT", "sell5"], [12.3, "WORK", "sell5"]]])
			if role == "ronin" and not k in NIGHT_RONIN and k % 3 != 0:
				E.append([8.6 + 0.35 * (k % 5), 11.6, [[8.8 + 0.35 * (k % 5), "BUY", "buy*", {"round": 24.0}]]])
			if role == "sworn" and k > 9 and k < 14:
				E.append([9.0, 11.4, [[9.6, "BUY", "buy*", {"round": 24.0}]]])
			if role == "novice" and k >= 26:
				E.append([13.0 + 0.2 * (k % 4), 15.6, [[13.2 + 0.2 * (k % 4), "BUY", "buy*", {"round": 24.0}]]])
			if role == "captive" and k == 4:      # his brother comes himself, and they talk about the weather in the pass; and he sees him to the gate
				E.append([13.7, 16.9, [[13.8, "TALK", "u.cell.brother"], [15.0, "TALK", "gate.b"], [15.6, "SIT", "u.cell.brother"]]])
		6:
			if role == "undyed" and k < 3:      # up from the winter pasture, below the ridge; and down to it again on Ṭyūsḍē, when they have been unloaded
				E.append([15.0, 18.4, [[15.1 + FILE * k, "MARCH", "gone", {"go": true}], [16.6 + 6.0 * FILE * k, "MARCH", "see%d" % k, {"go": true, "come": true, "lead": string(k), "posts": string(k)}]]])
				var t := 24.0 + 24.0 + 7.2 + 6.0 * FILE * k
				E.append([24.0 + 31.0, t + 2.9, [[24.0 + 31.05, "TALK", "about%d" % (6 + k)], [t, "MARCH", "gone", {"go": true, "lead": string(k), "posts": []}], [t + 1.7, "MARCH", "feed%d" % k, {"go": true, "come": true}]]])
			var m := mat(role, k)
			if m != "":
				E.append([TURN[0] - 0.15, TURN[1], [[TURN[0], "DRUM" if m == "drum" else "PRAY", m, {"till": TURN[1] + (0.12 * (1.0 - int(m.substr(3)) / 90.0) if m.begins_with("mat") and int(m.substr(3)) < 90 else 0.06)}]]])
			if role == "abbot":
				E.append([15.9, 21.8, [[16.2, "MARCH", "s9.sit", {"go": true}], [17.6, "DRESS", "s9.sit"], [19.3, "PRESIDE", "before", {"till": TURN[1] + 0.2}]]])
	E.append_array(_raids(role, k, wd, D))
	E.append_array(_come(role, k, wd, D))
	return E


static func _raids(role: String, k: int, wd: int, D: int) -> Array:
	var E: Array = []
	# ---- the great raid
	if wd == 6 and rider_no(role, k) >= 0:
		var j := rider_no(role, k)
		var led := j >= 12
		var beast := "horse%d" % j if not led else "pack%d" % (j - 12)
		var hurt: bool = j in (raid("great", week_of(D))["hurt"] as Array)
		var go := GREAT_OUT + FILE * j
		var back := 48.0 + GREAT_HOME - ROAD + FILE * j
		var rows: Array = [[21.0, "WORK", ("ride%d" % j) if not led else "pack%d" % (j - 12)]]
		if j in [12, 13]:      # (two of the mules are the stable's own)
			rows = [[20.8, "WORK", "feed1" if j == 12 else "feed4"], [21.0, "MARCH", "pack%d" % (j - 12), {"go": true, "lead": [beast], "posts": [beast]}]]
		rows.append_array([[go, "MARCH", "gone", {"go": true, "raid": "great", "leave": true, "lead": [beast], "posts": []}], [back, "MARCH", "heap*", {"go": true, "raid": "great", "come": true, "lead": [beast], "posts": ["home%d" % j]}]])
		if hurt:
			rows.append([48.0 + 4.7, "REST", COTS])
			for d in 2:
				rows.append_array([[48.0 + 24.0 * d + 7.4, "EAT", COTS], [48.0 + 24.0 * d + 12.0, "EAT", COTS], [48.0 + 24.0 * d + 18.0, "EAT", COTS]])
			E.append([20.7, 72.0 + 20.6, rows])
			return E
		rows.append([48.0 + 4.6, "HAUL", ["about*", "see0", "see1", "see2", "see3", "heap*"], {"who": "raid"}])
		if j in [12, 13]:      # (and these two go back to their stalls)
			rows.append([48.0 + 6.0, "MARCH", ["groom", "tack"] if j == 12 else ["feed4", "feed5"], {"go": true, "lead": [beast], "posts": ["stall2" if j == 12 else "stall6"]}])
		if role == "sworn":
			rows.append_array([[48.0 + 7.4, "EAT", ["read*", "poles*", "forge*"]], [48.0 + 7.9, "SLEEP", "bed"]])
			E.append([20.7, 48.0 + 14.6, rows + [[48.0 + 14.4, "EAT", ["forge*", "read*"]]]])
		else:
			rows.append_array([[48.0 + 6.6, "EAT", MESS if role == "ronin" else seat(k)], [48.0 + 7.1, "SLEEP", "bed"]])
			E.append([20.7, 48.0 + 11.9, rows])
	if wd == 6 and role == "shadow" and k in GREAT_SHADOWS:
		E.append([21.4, 48.0 + 5.4, [[21.5, "WORK", "s6.*"], [GREAT_OUT, "ROPE", "gone", {"go": true, "raid": "great", "leave": true}], [48.0 + ROPES_HOME, "ROPE", "s6.*", {"go": true, "raid": "great", "come": true}], [48.0 + ROPES_HOME + 0.15, "SLEEP", "bed"]]])
	# ---- the small one: eight, down the ropes, and up them again with what a man can carry
	if wd == 2 and role == "shadow" and k in SMALL_SHADOWS:
		var hurt: bool = k in (raid("small", week_of(D))["hurt"] as Array)
		var rows: Array = [[20.4, "WORK", "s6.*"], [SMALL_OUT, "ROPE", "gone", {"go": true, "raid": "small", "leave": true}], [24.0 + SMALL_HOME, "ROPE", "s6.*", {"go": true, "raid": "small", "come": true}]]
		if hurt:
			rows.append_array([[24.0 + 5.6, "REST", COTS], [24.0 + 12.0, "EAT", COTS], [24.0 + 18.0, "EAT", COTS]])
			E.append([20.2, 24.0 + 30.0, rows])
		else:
			rows.append_array([[24.0 + 5.2, "GIVE", ["s3.see0", "s3.see1", "s3.pledge", "s3.guard1", "s3.guard0"], {"to": "s3"}], [24.0 + 5.3, "REST", "s6.*"], [24.0 + 7.6, "EAT", "s6.*"], [24.0 + 8.2, "SLEEP", "bed"], [24.0 + 15.0, "EAT", "s6.*"]])
			E.append([20.2, 24.0 + 15.6, rows])
	# ---- two pilgrims, who are not
	if wd == 5 and role == "shadow" and k in SCOUTS:
		var away := 24.0 * 5.0
		E.append([3.4, away + 17.3, [[4.35 + 0.1 * (k - 10), "MARCH", "gone", {"go": true, "raid": "scouts", "leave": true, "as": "pilgrim"}], [away + 14.9 + 0.1 * (k - 10), "MARCH", "s6.*", {"go": true, "raid": "scouts", "come": true, "as": "pilgrim"}]]])
	# ---- the toll
	if wd == 5 and role == "ronin" and k in TOLL:
		var j := k - 12
		var mule := j < 2
		var lead: Array = ["pack%d" % j] if mule else []
		var home := ["stall2", "stall6"]
		var rows: Array = [[6.7, "WORK", ["feed1", "feed4"][j]] if mule else [6.7, "TALK", "about*"], [7.0 + FILE * j, "MARCH", "bar%d" % (j + 2), {"go": true, "raid": "toll", "leave": true, "lead": lead, "posts": ["bar%d" % j] if mule else []}], [8.6, "WORK", "bar%d" % (j + 2)],
			[12.0, "EAT", "bar%d" % (j + 2)], [12.6, "WORK", "bar%d" % (j + 2)], [16.95 + FILE * j, "MARCH", "heap*", {"go": true, "raid": "toll", "come": true, "lead": lead, "posts": ["home%d" % j] if mule else []}], [18.05, "HAUL", "heap*", {"who": "raid"}]]
		if mule:
			rows.append([19.2, "MARCH", ["feed1", "feed4"][j], {"go": true, "lead": lead, "posts": [home[j]]}])
		rows.append([19.6, "EAT", MESS])
		E.append([6.5, 20.4, rows])
	return E


## the horses and four of the mules, by strings: what the three undyed bring up on Sanḍē and take down again
static func string(k: int) -> Array:
	return [["horse0", "horse1", "horse2", "horse3", "horse4"], ["horse5", "horse6", "horse7", "horse8", "horse9"], ["horse10", "horse11", "pack2", "pack3", "pack4", "pack5"]][k]


## a rider's place in the file, or that of one who leads a mule after them (12 to 17); -1 for whoever stays at home
static func rider_no(role: String, k: int) -> int:
	if role == "sworn" and k in RIDERS_SWORN:
		return RIDERS_SWORN.find(k) * 2
	if role == "ronin" and k in RIDERS_RONIN:
		return RIDERS_RONIN.find(k) * 2 + 1
	if role == "ronin" and k in LED_RONIN:
		return 12 + LED_RONIN.find(k)
	if role == "novice" and k in LED_NOVICE:
		return 16 + LED_NOVICE.find(k)
	return -1


## a hundred people do not get up at one stroke: this much of an hour later than the first (at the Turning it is the last row that goes first, and the masks go last)
static func _late(role: String, k: int) -> float:
	return 0.004 * float((k * 7 + role.length() * 5) % 25)


## where one kneels on Sanḍē: the blacker, the nearer
static func mat(role: String, k: int) -> String:
	match role:
		"purse", "tongue", "hand":
			return "three%d" % ["purse", "tongue", "hand"].find(role)
		"sworn":
			return "mat%d" % (90 + k)
		"shadow":
			return "" if k in SCOUTS else "mat%d" % k
		"novice":
			return "" if k == 0 else ("drum" if k == 33 else "mat%d" % (69 - k))
		"ronin":
			return "mat%d" % (10 + k) if not k in [18, 21] else ""
		"undyed":
			return "mat%d" % (70 + k) if k < 10 else ""
		"cook", "cooksman", "dyer", "smith", "smithsman", "maskmaker":
			return "mat%d" % (80 + ["cook", "cooksman", "dyer", "smith", "smithsman", "maskmaker"].find(role))
	return ""


## and where one sits on Tarsḍē, over the course
static func course_seat(role: String, k: int) -> String:
	match role:
		"purse", "tongue", "hand":
			return "c.seat2%d" % ["purse", "tongue", "hand"].find(role)
		"maskmaker":
			return "c.listen1"
		"dyer":
			return "c.seat65"
		"cooksman":
			return "c.rail0"
		"undyed":
			return "c.seat%d" % (55 + k) if k < 5 or k == 7 else ""
		"sworn":
			return "c.seat%d" % (23 + k - 8) if k >= 8 else ("c.book" if k == 7 else "")
		"novice":
			if k in [0, 23, 24, 25] or k >= 34:
				return ""
			return "c.queue%d" % (k - 26) if k >= 26 else ("c.seat%d" % (31 + k) if k < 23 else "")
		"ronin":
			return "c.seat0%d" % k if k < 10 else ("c.seat%d" % k if k < 18 else "")
	return ""


# ------------------------------------------------------------------ those who do not live here
static func _come(role: String, k: int, wd: int, D: int) -> Array:
	match role:
		"smuggler":
			if wd == 0:
				var come := 19.5 - ROAD + FILE * k
				var go := 24.0 + 2.1 + FILE * k
				var mule: Array = ["smug%d" % k] if k < 4 else []
				var rows: Array = [[come, "MARCH", "smug%d" % k, {"go": true, "come": true, "lead": mule, "posts": mule}]]
				if k == 0:
					rows.append_array([[19.6, "TALK", "smug0"], [20.25, "MARCH", "s4.guest0", {"go": true}], [21.7, "DRINK", "s4.guest0"], [23.3, "MARCH", "smug0", {"go": true}], [24.9, "TALK", "smug0"]])
				else:
					rows.append_array([[19.65, "HAUL", "smug%d" % k, {"who": "smug"}], [21.8, "DRINK" if k % 2 else "DICE", "smug%d" % k]])
				rows.append([go, "MARCH", "gone", {"go": true, "leave": true, "lead": mule, "posts": []}])
				return [[come - 0.01, go + 3.0, rows]]
		"fence":
			if wd == 1:
				var come := 20.5 - ROAD + FILE * k
				var go := 24.9 + FILE * k
				var mule: Array = ["fence%d" % (k - 1)] if k else []
				return [[come - 0.01, go + 3.0, [[come, "MARCH", "low.fence%d" % k, {"go": true, "come": true, "lead": mule, "posts": ["park%d" % (2 * k - 2)] if k else []}], [20.7, "HAUL" if k else "TALK", "low.fence%d" % k, {"who": "fence"}], [go, "MARCH", "gone", {"go": true, "leave": true, "lead": mule, "posts": []}]]]]
			if wd == 4 and k == 0:
				return [_stall(0, 7.9, 17.7)]
		"stranger":
			if wd == 4:
				if k == 6:      # the charcoal burner has no stall: he puts it down, and is paid, and goes
					var mules := ["coal0", "coal1"]
					return [[6.3, 15.0, [[6.4, "MARCH", "heap3", {"go": true, "come": true, "lead": mules, "posts": ["park3", "park6"]}], [8.0, "HAUL", "heap3", {"who": "market"}], [12.0, "MARCH", "gone", {"go": true, "leave": true, "lead": mules, "posts": []}]]]]
				if k == 7:
					return [[8.6 - ROAD - 0.01, 19.0, [[8.6 - ROAD, "MARCH", "buy*", {"go": true, "come": true}], [8.8, "BUY", "buy*", {"round": 35.0}], [15.9, "MARCH", "gone", {"go": true, "leave": true}]]]]
				return [_stall([1, 2, 3, 4, 6, 7][k], 8.0 + FILE * (k + 1), 17.6 + FILE * k)]
		"drover":
			if wd == 4:
				var lead: Array = ["grain0", "grain1", "grain2"] if k == 0 else ["grain3", "grain4", "grain5"]
				var posts: Array = ["home0", "home1", "home2"] if k == 0 else ["home3", "home4", "home5"]
				var come := 7.6 - ROAD + 4.0 * FILE * k
				var go := 15.6 + 4.0 * FILE * k
				return [[come - 0.01, go + 3.0, [[come, "MARCH", ["heap5", "heap7"][k], {"go": true, "come": true, "lead": lead, "posts": posts}], [7.8, "HAUL", ["heap5", "heap7"][k], {"who": "market"}], [go, "MARCH", "gone", {"go": true, "leave": true, "lead": lead, "posts": []}]]]]
		"bashi":
			if wd == 4:
				var come := 9.4 - ROAD + FILE * k
				var go := 15.7 + FILE * k
				if k == 0:
					return [[come - 0.01, go + 3.0, [[come, "MARCH", "buy8.1", {"go": true, "come": true, "lead": ["karavan0"], "posts": ["park9"]}], [9.5, "RANSOM", "buy8.1"], [10.8, "BUY", "buy*", {"round": 30.0}], [13.8, "TALK", "ch.visit0"], [15.0, "TALK", "gate.a"], [go, "MARCH", "gone", {"go": true, "leave": true, "lead": ["karavan0"], "posts": []}]]]]
				return [[come - 0.01, go + 3.0, [[come, "MARCH", "see%d" % (3 + k), {"go": true, "come": true}], [9.6, "TALK", "see%d" % (3 + k)], [go, "MARCH", "gone", {"go": true, "leave": true}]]]]
		"spy":
			if wd == 3:
				var come := 18.5 + 0.05 * k
				var go := 24.6 + 0.05 * k
				var first: String = ["s5.guest0", "s7.ask"][k]
				var then: Array = [["s7.ask"], ["s5.glass2", "s5.guest0"]][k]
				return [[come - 0.01, go + 4.5, [[come, "MARCH", first, {"go": true, "come": true}], [21.4, "TALK", first], [23.45 if k == 0 else 23.2, "TALK", then], [go, "MARCH", "gone", {"go": true, "leave": true}]]]]
		"pilgrim":
			if wd != 5:
				return [_pilgrim(k, D)]
	return []


static func _stall(n: int, at: float, until: float) -> Array:
	return [at - ROAD - 0.01, until + 3.0, [[at - ROAD, "MARCH", "sell%d" % n, {"go": true, "come": true}], [at, "SELL", "sell%d" % n], [until, "MARCH", "gone", {"go": true, "leave": true}]]]


## up the stair of the eight, from one giant to the next. Four of them go as far as the ninth niche and look at that; two go in
static func _pilgrim(k: int, D: int) -> Array:
	var come := 7.9 + 0.55 * k
	var rows: Array = [[come, "MARCH", "bar%d" % (k + 2), {"go": true, "come": true}]]      # (they show the strip at the bar, whether there is anybody at it or not)
	var t := come + 1.2
	for j in 8:
		rows.append([t, "PRAY", "land%d" % j])
		t += 0.30 + 0.12 * dice(D, 60 + j)      # (a day has one pace, and nobody comes up behind anybody else)
	if k < 4:
		rows.append([t, "PRAY", ["fore.p%d" % (k % 3), "fore.p*"]])
		var go := t + 1.4 + 0.5 * dice(D, 40 + k)
		rows.append([go, "MARCH", "gone", {"go": true, "leave": true}])
		return [come - 0.01, go + 2.6, rows]
	rows.append([t, "PRAY", "fore.p*"])
	rows.append_array([[t + 0.45, "PRAY", ["kneel%d" % (k - 4), "kneel*"]], [t + 1.6, "PRAY", ["kora.p1", "kora.p*"], {"round": 35.0}]])
	var home := 17.0 + 0.12 * (k - 4)
	rows.append([home, "MARCH", "gone", {"go": true, "leave": true}])
	return [come - 0.01, home + 3.4, rows]


# ------------------------------------------------------------------ the beasts
## whose they are, what they wear, what they carry, and where they stand when nobody leads them ("" for the pasture below the ridge, or wherever they came from)
static func beasts() -> Array:
	var out: Array = []
	for j in 12:
		out.append({"id": "horse%d" % j, "kind": "horse", "own": "house", "tack": ["Slot_Tack_Tempest", "Slot_Tack_XanaduRiding", "Slot_Tack_XanaduCataphract", "Slot_Tack_FellDrover"][(j * 3 + j / 4) % 4], "kg": 40.0, "m3": 0.09, "stand": ""})
	for j in 6:
		out.append({"id": "pack%d" % j, "kind": "mule", "own": "house", "tack": "Slot_Tack_FellDrover", "kg": 95.0, "m3": 0.20, "stand": ["stall2", "stall6", "", "", "", ""][j]})
	for j in 4:
		out.append({"id": "smug%d" % j, "kind": "mule", "own": "smugglers", "tack": "Slot_Tack_FellDrover" if j % 2 == 0 else "Slot_Tack_TravellerVardo", "kg": 95.0, "m3": 0.20, "stand": ""})
	for j in 2:
		out.append({"id": "fence%d" % j, "kind": "mule", "own": "fence", "tack": "Slot_Tack_TravellerVardo", "kg": 95.0, "m3": 0.20, "stand": ""})
	for j in 6:
		out.append({"id": "grain%d" % j, "kind": "mule", "own": "market", "tack": "Slot_Tack_FellDrover", "kg": 95.0, "m3": 0.20, "stand": ""})
	for j in 2:
		out.append({"id": "coal%d" % j, "kind": "mule", "own": "market", "tack": "Slot_Tack_TravellerVardo", "kg": 95.0, "m3": 0.40, "stand": ""})
	out.append({"id": "karavan0", "kind": "horse", "own": "bashi", "tack": "Slot_Tack_XanaduRiding", "kg": 40.0, "m3": 0.09, "stand": ""})
	return out


# ------------------------------------------------------------------ the days put together
## a person's rows from day `a` to day `b` with everything laid on them: [{t (the minute, counted from day 0), act, at, o, id}], in order. The same whenever it is asked
static func agenda(role: String, k: int, a: int, b: int) -> Array:
	var R: Array = []
	for D in range(a, b + 1):
		for r: Array in prog(role, k, posmod(D, 7), D):
			R.append(_row(D, r))
	R.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return float(x["t"]) < float(y["t"]))
	for D in range(a - 6, b + 1):
		for e: Array in events(role, k, posmod(D, 7), D):
			var to := D * 1440.0 + float(e[1]) * 60.0
			if to <= a * 1440.0:
				continue
			var ins: Array = []
			for r: Array in e[2]:
				ins.append(_row(D, r))
			R = _lay(R, D * 1440.0 + float(e[0]) * 60.0, to, ins)
	return R


static func _row(D: int, r: Array) -> Dictionary:
	var t := D * 1440.0 + float(r[0]) * 60.0
	var o: Dictionary = r[3] if r.size() > 3 else {}
	if o.has("till"):      # (nobody gets up before that, however long his way is to what comes after it)
		o = o.duplicate()
		o["till"] = D * 1440.0 + float(o["till"]) * 60.0
	return {"t": t, "act": str(r[1]), "at": r[2], "o": o, "id": int(roundf(t * 100.0))}


## an event laid on a day: what was there from `f` to `to` is gone, and at `to` one goes back to whatever would have been going on by then
static func _lay(R: Array, f: float, to: float, ins: Array) -> Array:
	var out: Array = []
	var was := {}
	var after: Array = []
	for r: Dictionary in R:
		var t := float(r["t"])
		if t < f:
			out.append(r)
		if t <= to:
			was = r
		if t >= to:
			after.append(r)
	out.append_array(ins)
	if not was.is_empty() and (after.is_empty() or float(after[0]["t"]) > to):
		was = was.duplicate()
		was["t"] = to
		out.append(was)
	out.append_array(after)
	return out


## the number of the row that is going on at a minute
static func at_minute(A: Array, t: float) -> int:
	var i := -1
	for j in A.size():
		if float(A[j]["t"]) <= t + 1e-6:
			i = j
		else:
			break
	return i
