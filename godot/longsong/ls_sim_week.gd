extends RefCounted
## WHEN: the day, the week and the quarter of Longsong. For everybody and any day a list of what they are to do, and where, and from when until when; it is a
## function of who one is and which day it is, and of nothing else, so that one can be asked for a day next year, and a skip puts everybody where they would be.
##
## AN HOUR IS WHEN ONE IS THERE. ls_sim_layer.gd knows how long the way is and sets out as long before; a block that is not FIRM begins when one arrives.
## The three sittings are three parts of the house (plan.people: `sit`): while one eats, the two others work.
##
## A BLOCK: [there, until, place, act, work, load, how, seat, why]; there and until in minutes since day 0, 0:00. `place` is a key of plan.places, or "bed". `why`
## is the name of the affair it belongs to ("" is ordinary work), which describe() and the stage read.

enum {AT, TO, KEY, ACT, WORK, LOAD, HOW, SEAT, WHY}
const FIRM := 1            # one is there at the hour
const HOLD := 2            # ... and stays until the end: a post
const EATS := 4            # a bowl, out of the arks and vats of the hall the place belongs to
const FILE := 8            # the way there is walked in a file at a bearer's pace
const LOADS := 16          # a porter's hours: what is carried, and where to, is ls_sim_goods.gd's to say
const PACKED := 32         # eaten where one stands, out of one's own bag, which was filled at the last table
const WASH := 64
const LATE := 128          # it is left out when there is no time for it
const WHOLE := 256         # one stays to the end of it, whatever comes after

const DAY := 1440
const OPEN := 300          # the Opening, 5:00 to 6:10; the tea and the tsampa come round at 5:38
const OPEN_TEA := 338
const OPEN_END := 370
const WORK_AT := 390
const SIT := [690, 750, 810]
const SIT_MIN := 34
const HALVING := 720
const HEAR := 960
const HEAR_END := 1000
const CLOSE := 1140
const CLOSE_END := 1184
const BED := 1258
const BACK := 1380         # the Putting Back leaves the Lower Glass
const FEASTS := ["the reading", "the dance of the three wheels", "the long round", "the lamps"]      # Sanḍē: the register read, and danced where it can be, four in turn

## the watch: [post, which place of it, also by night, how many minutes it is from the barracks, eats upstairs]
const POSTS := [["gate", 0, true, 26, false], ["gate", 1, true, 26, false], ["ask.gate", 0, true, 74, true], ["ask.gate", 1, true, 74, true], ["hal.door", 0, true, 80, true], ["hal.ropes", 0, true, 80, true],
	["ropes", 0, true, 104, true], ["ropes", 1, true, 104, true], ["grille", 0, true, 118, true], ["sta.gate", 0, true, 112, true], ["head", 0, true, 68, true], ["avenue.watch", 0, true, 34, false],
	["gate", 2, false, 26, false], ["gate", 3, false, 26, false], ["ropes", 2, false, 104, true], ["ropes", 3, false, 104, true], ["hal.door", 1, false, 80, true], ["hal.ropes", 1, false, 80, true], ["head", 1, false, 68, true],
	["avenue.watch", 1, false, 34, false], ["road", 0, false, 40, false], ["road", 1, false, 40, false], ["drill.watch", 0, false, 46, false]]
const WATCHES := [[15, 360], [360, 750], [750, 1080], [1080, 1455]]
const NIGHT_POSTS := 12

## what a quarter of the monks do beside their work, a week at a time: [what, how many, from, until, place, act, work, load, of which sitting (whoever serves at one eats at another)]
const DUTIES := [
	["serves", 8, 664, 727, "table.lay", "CARRY", "carry", "tray", 1], ["serves", 8, 729, 786, "table.lay", "CARRY", "carry", "tray", 2], ["serves", 8, 796, 848, "table.lay", "CARRY", "carry", "tray", 1],
	["reads at the Table", 1, 682, 726, "table.read", "READ_IN", "", "book", 1], ["reads at the Table", 1, 742, 786, "table.read", "READ_IN", "", "book", 2], ["reads at the Table", 1, 802, 846, "table.read", "READ_IN", "", "book", 1],
	["washes up", 4, 797, 850, "scull", "WORK", "clean", "", 1], ["sweeps the Assembly", 6, 380, 412, "sweep.ass", "SWEEP", "sweep", "broom", -1],
	["mends the Table's cloths", 1, 860, 1000, "table.mend", "WORK", "mend", "", 1],
	["helps in the laundry", 6, 850, 1008, "wash", "WORK", "launder", "", 1], ["shells beans", 6, 870, 1004, "larder", "WORK", "cook", "basket", 2],      # (an hour's way from the Assembly: they hear the bell for the Hearing, and go on)
	["carries to the workshops", 6, 858, 1012, "res.eat", "CARRY", "carry", "", 1], ["carries to the workshops", 5, 394, 552, "res.eat", "CARRY", "carry", "", 2],
]
const TEA_BEARERS := 12

## where an afternoon is spent if not at one's own bench: [place, how many, from, until, act, work, load, least trust, why]; then the week's own
const AFTERNOONS := [["peoples", 14, 850, 1035, "STUDY", "", "book", 2, ""], ["ancients", 12, 850, 1035, "STUDY", "", "book", 2, ""], ["rea.up", 6, 850, 1035, "STUDY", "", "book", 1, ""], ["sit", 32, 855, 950, "PRAY", "", "", 2, "still"], ["gar.cushions", 12, 850, 950, "PRAY", "", "", 1, "still"],
	["pairs", 30, 870, 948, "DEBATE", "", "", 1, ""], ["boards", 14, 850, 930, "TALK", "", "", 1, ""], ["cat.drawers", 5, 850, 1035, "WORK", "clerk", "", 2, ""], ["founders", 8, 850, 905, "KNEEL", "", "", 1, ""], ["lamps", 8, 850, 905, "KNEEL", "", "", 1, ""],
	["floor", 8, 860, 950, "DRILL", "", "staff", 2, ""], ["held", 5, 850, 950, "SIT", "", "", 2, ""], ["listeners", 10, 870, 948, "SIT", "", "", 1, "testimony"], ["study", 4, 860, 950, "TALK", "", "", 2, "helps the novices"], ["wheels", 5, 850, 940, "KORA", "", "", 2, ""]]

## ... and who stays at the bench, so that no shop stands empty of an afternoon: [calling, place, how many]
const STAY := [["binder", "bind", 3], ["lens grinder", "grind", 2], ["clock mender", "mend", 5], ["seal cutter", "seals", 1], ["seal cutter", "kiln", 1], ["weaver", "looms", 2], ["archivist", "sort", 1], ["archivist", "cat.keep", 1], ["scribe", "read", 12]]

var P: RefCounted                          # ls_sim_plan.gd's
var people: Array = []
var days := {}                             # day -> its table
var wet := false                           # it rains on the drill ground: then arms are shown on the Floor
var dark := func(_d: int) -> bool: return false      # does the Dark fall on this day (ls_sim_layer.gd asks the sky)
var dusk := func(_d: int) -> int: return 1080        # when the lamps are lit in the evening, in minutes


func setup(plan: RefCounted) -> void:
	P = plan
	people = plan.get("people")


static func hash01(a: int, b: int, c: int = 0) -> float:
	var x := (a * 73856093) ^ (b * 19349663) ^ (c * 83492791) ^ 797
	x = (x ^ (x >> 13)) * 1274126177
	x = x ^ (x >> 16)
	return float(absi(x) % 100000) / 100000.0


# ================================================================================================================ the day's table
## everything about a day that is not one person's own: who is sick, away or here on a visit, whose turn a duty is, who goes down to the drill ground
func day(d: int) -> Dictionary:
	if days.has(d):
		return days[d]
	if days.size() > 6:
		for k: int in days.keys():
			if absi(k - d) > 3:
				days.erase(k)
	var T := {"d": d, "wd": posmod(d, 7), "w": floori(d / 7.0), "q": floori(d / 91.0), "qd": posmod(d, 91), "base": d * DAY}
	T["still"] = T["wd"] == 3
	T["gifts"] = T["qd"] <= 7 and d >= 0          # Manḍē to Manḍē of a season's first week
	T["dark"] = bool(dark.call(d))
	T["dusk"] = int(dusk.call(d))
	T["feast"] = posmod(int(T["w"]), 4)
	days[d] = T
	T["sick"] = _sick(T)
	T["home"] = _operatives(T)
	T["duty"] = _duties(T)
	T["stay"] = {}
	T["pm"] = _afternoons(T)
	T["brass"] = _noon(T)
	T["show"] = _show(T) if T["wd"] == 2 else {}
	T["calls"] = _affairs(T)
	return T


# ------------------------------------------------------------------ the affairs: who is called away from their day, to what, and where
## a row is [there, until, place, act, work, how, which seat, what they carry, the affair, how many minutes it is from there to where one was]. _call_in makes room
## for it in the day of whoever it is: their work waits, their bowl comes sooner or later. Nobody is called from a post (HOLD)
func _affairs(T: Dictionary) -> Dictionary:
	var out := {}
	var d: int = T["d"]
	var wd: int = T["wd"]
	# half past four: the clapper, from the lobby to the far end
	_ask(out, _turn("sweeper", T, out, func(c: Dictionary) -> bool: return not at_opening(c, d)), [[263, 272, "cel.board", "STAND", "", FIRM | WHOLE, 0, "", "the clapper", 5], [280, 283, "room:cel.court", "STAND", "", FIRM | WHOLE, 5, "", "the clapper", 5], [288, 292, "room:cel.cross", "STAND", "", FIRM | WHOLE, 2, "", "the clapper", 5]])
	# two horns at the Opening and at the Closing, and at noon one stroke of the gong
	# ... and from the terrace over the Hall for whoever is below it: before arms are shown, before the register is read, and when the embassy comes up the road
	var roof := 840 if wd == 2 else (856 if wd == 6 else (816 if T["gifts"] and int(T["qd"]) == 4 else -1))
	for s in 2:
		var rows: Array = [[285, 304, "horns", "RITE", "horns", FIRM, s, "", "the horns", 14]]
		if roof >= 0:
			rows.append([roof, roof + 16, "horns.roof", "RITE", "horns", FIRM, s, "", "the horns", 22])
		_ask(out, _turn("horn player", T, out), rows)
	_ask(out, _turn("horn player", T, out, func(c: Dictionary) -> bool: return int(c["sit"]) != 0), [[707, 723, "gong", "STAND", "", FIRM | WHOLE, 0, "", "the gong", 24]])
	for s in 2:
		_ask(out, _turn("horn player", T, out), [[1125, 1146, "horns", "RITE", "horns", FIRM, s, "", "the horns", 40]])
	# somebody reads: at the Opening, at the Hearing, the register on Sanḍē; and at the Closing the day's page is signed
	_ask(out, _turn("elder", T, out), [[300, 336, "lectern", "STAND", "", FIRM, 0, "book", "the Opening", 4]])
	if wd in [0, 1, 2, 4, 5]:
		_ask(out, _turn("elder", T, out), [[HEAR, HEAR + 26, "lectern", "STAND", "", FIRM, 0, "", "the Hearing", 5]])
	elif wd == 6:
		_ask(out, _turn("elder", T, out), [[868, 927, "lectern", "STAND", "", FIRM, 0, "book", "the register", 4]])
		_ask(out, _turn("elder", T, out), [[930, 986, "lectern", "STAND", "", FIRM, 0, "book", "the register", 4]])
	_ask(out, _turn("elder", T, out), [[CLOSE + 2, CLOSE + 32, "lectern", "WORK", "copy", FIRM, 0, "book", "the day's page", 4]])
	# a bowl for the fifth door: it goes in full, and one waits until it comes out empty
	if _room_at("sil.keep") > 0:
		_ask(out, _turn("attendant", T, out, func(c: Dictionary) -> bool: return int(c["sit"]) == 2), [[742, 762, "sil.keep", "STAND", "", FIRM, 0, "bowl", "the fifth door", 46]])
		_ask(out, _turn("attendant", T, out, func(c: Dictionary) -> bool: return not at_closing(c, d)), [[1092, 1110, "sil.keep", "STAND", "", FIRM, 0, "bowl", "the fifth door", 46]])
	# whoever has the Red Pantry that day writes down who comes, and marks the crates that go down again
	if wd != 3 and not int(T["qd"]) in [4, 5, 6, 7]:
		for i: int in (P.get("by_calling") as Dictionary)["attendant"]:
			if posmod(int(people[i]["k"]) + d * 5, 10) == 5 and not out.has(i) and not (T["sick"] as Dictionary).has(i) and not (T["duty"] as Dictionary).has(i):
				_ask(out, i, [[548, 584, "abb.week", "WORK", "clerk", 0, 0, "", "", 2], [886, 926, "abb.crates", "WORK", "carry", 0, 0, "", "", 2]])
	# the stars; and through the Dark two write down the minute
	_ask(out, _turn("elder", T, out), [[1237, 1330, "observe", "WATCH", "", FIRM, 0, "", "the stars", 14]])
	if T["dark"]:
		# (the two back to back with a screen between, the last of the stools and the last of the chairs: somebody who is up here in the morning anyway)
		var n0 := (((P.get("places") as Dictionary)["chroniclers"] as Dictionary)["seats"] as PackedInt32Array).size()
		for s in 2:
			var who := _turn("elder", T, out, func(c: Dictionary) -> bool: return int(c["sit"]) == 1 and posmod(int(c["k"]) + d * 5, 39) in [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 20, 21, 22, 31, 32, 33, 34, 37, 38])
			if who < 0:      # (their bowl is at half past twelve, and does not fall into it)
				who = _turn("elder", T, out, func(c: Dictionary) -> bool: return int(c["sit"]) == 1)
			_ask(out, who, [[584, 713, "chroniclers", "WORK", "copy", FIRM, 9 if s == 0 else n0 - 1, "", "the Dark", 34]])
	# on the way to bed: the brass rule in the Chronicle is moved on to where the day stopped, and some sit down to see it
	_ask(out, _turn("elder", T, out), [[1215, 1225, "chr.rule", "WORK", "clerk", FIRM, 0, "", "the rule", 24]])
	for s in 5:
		_ask(out, _turn("elder", T, out), [[1212, 1227, "chr.evening", "WATCH", "", FIRM, s, "", "the rule", 24]])
	# the porter's desk in the Asking: three turns, and after nine nobody
	if wd != 3:
		_ask(out, _turn("guest monk", T, out, func(c: Dictionary) -> bool: return int(c["sit"]) != 0), [[398, 696, "porter", "WORK", "clerk", FIRM, 0, "", "the door", 44]])
		_ask(out, _turn("guest monk", T, out, func(c: Dictionary) -> bool: return int(c["sit"]) == 0), [[774, 1036, "porter", "WORK", "clerk", FIRM, 0, "", "the door", 44]])
		_ask(out, _turn("guest monk", T, out), [[1112, 1256, "porter", "WORK", "clerk", FIRM, 0, "", "the door", 44]])
		if wd in [0, 5, 6]:      # (there is something to hang up, and to give back)
			_ask(out, _turn("guest monk", T, out), [[486, 612, "ask.rail", "WORK", "clean", 0, 0, "", "", 40]])
		# the garden with one door is seen to by the one who lives behind it
		var pile: int = (P.get("by_calling") as Dictionary)["clerk"][14]
		if not (T["sick"] as Dictionary).has(pile) and not out.has(pile):
			var rooms: Array = []
			if wd == 5:
				for n in 4:
					rooms.append([920 + n * 18, 932 + n * 18, "room:clo.r%d" % [1, 3, 4, 5][n], "WORK", "clean", FIRM, 0, "", "airs the rooms", 4])
			_ask(out, pile, rooms + [[1232, 1257, "clo.tend", "WORK", "garden", FIRM, 0, "", "", 4]])
	# whoever has something to say says it from the stone in the Hall of Testimony: two on a day, and on Firaiḍē four in the morning as well, the one from farthest first
	if wd != 3:
		var here := func(c: Dictionary) -> bool: return visit(c, T) == "here"
		var road := func(c: Dictionary) -> bool: return posmod(int((T["home"] as Dictionary).get(c["i"], -1)) + int(T["w"]) * 7, 50) >= 31 and int((T["home"] as Dictionary).get(c["i"], -1)) >= 0
		if wd == 4:
			for n in 4:
				var at := 508 + n * 37
				_ask(out, _turn("operative" if n < 2 else "pilgrim", T, out, road if n < 2 else here), [[at - 24, at - 9, "witness", "SIT", "", FIRM, n, "", "testimony", 30], [at, at + 34, "stone", "TALK", "", FIRM, 0, "", "testimony", 8]])
		if wd != 6:
			for n in 2:
				_ask(out, _turn("pilgrim", T, out, here), [[860 + n * 22, 871 + n * 34, "witness", "SIT", "", FIRM, 6 + n, "", "testimony", 34], [880 + n * 34, 911 + n * 34, "stone", "TALK", "", FIRM, 0, "", "testimony", 8]])
	if wd != 3:
		for s in 4:
			_ask(out, _turn("sweeper", T, out, func(c: Dictionary) -> bool: return not at_opening(c, d)), [[292, 344, "sweep.court", "WORK", "clean", 0, s, "broom", "the washing", 16]])
	else:
		for s in 3:
			_ask(out, _turn("gardener", T, out, func(c: Dictionary) -> bool: return int(c["sit"]) != 0), [[404, 456, "rake", "WORK", "garden", FIRM, s, "", "the sand", 24]])
		_ask(out, _turn("gardener", T, out, func(c: Dictionary) -> bool: return int(c["sit"]) != 0 and not at_opening(c, d)), [[338, 357, "gar.book", "WORK", "clerk", FIRM, 0, "book", "the print", 38]])      # (before the sixth hour, while the others are at the Opening)
	match wd:
		5:      # what the wind has left on the roof
			for s in 2:
				_ask(out, _turn("attendant", T, out), [[862, 934, "roof", "SWEEP", "sweep", 0, s, "broom", "a clean week", 14]])
		1:      # the great debate: two in the middle, and everybody else round them
			for s in 2:
				_ask(out, _turn("debater", T, out, func(c: Dictionary) -> bool: return int(c["sit"]) != 2), [[874, 1018, "circles", "DEBATE", "", FIRM, s, "", "the great debate", 34]])
		2:      # a staff finds a shin
			for s in 2:
				_ask(out, _turn("novice", T, out, func(c: Dictionary) -> bool: return ((T["show"] as Dictionary).get(c["i"], [""]) as Array)[0] == "ring"), [[1112, 1132, "bones.wait", "SICK", "", FIRM, s, "", "the demonstration of arms", 24]])
		6:      # what hangs from the threshold on Sanḍē takes thirty to carry down, and thirty to carry back
			for s in 30:
				_ask(out, _turn("novice", T, out), [[438, 466, "cloth", "CARRY", "carry", FIRM, s, "bale", "the cloth", 38], [1012, 1034, "cloth", "CARRY", "carry", FIRM, s, "bale", "the cloth", 38]])
			_feast(T, out)
	# at dusk a lamp on every stone of the Hall
	for s in 2:      # (on Vensḍē two of those who were not on the drill ground: it is an hour and a half from there)
		_ask(out, _turn("novice", T, out, func(c: Dictionary) -> bool: return not (T["show"] as Dictionary).has(c["i"])), [[int(T["dusk"]) - 20, int(T["dusk"]) + 18, "hal.lamps", "CARRY", "carry", FIRM, s, "lamp", "the forty lamps", 46]])
	# both Gifts are weighed by two clerks, on two scales, back to back
	if T["gifts"] and int(T["qd"]) == 5:
		for s in 2:
			_ask(out, (P.get("by_calling") as Dictionary)["clerk"][7 + s], [[868, 962, "two.scales", "WORK", "weigh", FIRM, s, "", "the Gifts", 20]])
	return out


## Sanḍē after the register: four programmes, one after the other through the weeks
func _feast(T: Dictionary, out: Dictionary) -> void:
	match int(T["feast"]):
		0:      # it is read on, in the court, to whoever stays
			for s in 24:
				_ask(out, _turn("student", T, out), [[1014, 1052, "undecided", "WATCH", "", FIRM, s, "", "the register", 28]])
		1:      # the wheel of days, the wheel of works and the wheel of the year: three rings, one in the other
			for s in 36:
				_ask(out, _turn("scribe" if s % 3 else "printer", T, out), [[1014, 1052, "dance", "DRILL", "", FIRM, s, "", "the dance of the three wheels", 28]])
			for s in 40:
				_ask(out, _turn("clock mender" if s % 2 else "student", T, out), [[1012, 1052, "undecided", "WATCH", "", FIRM, s, "", "the dance of the three wheels", 28]])
		2:
			for s in 70:
				_ask(out, _turn(["scribe", "archivist", "binder", "printer", "novice"][s % 5], T, out), [[1000, 1050, "wheels", "KORA", "", FIRM, -1, "", "the long round", 14]])
		_:
			for s in 40:
				_ask(out, _turn(["scribe", "archivist", "binder", "printer", "student"][s % 5], T, out), [[1010, 1050, "lamps" if s < 24 else "founders", "KNEEL", "", FIRM, s if s < 24 else s - 24, "lamp", "the lamps", 22]])


func _ask(out: Dictionary, i: int, rows: Array) -> void:
	if i >= 0:
		out[i] = rows


## whose turn it is: goes round a calling day by day; whoever is ill, away or called already is passed over
func _turn(calling: String, T: Dictionary, out: Dictionary, may := Callable()) -> int:
	var row: Array = (P.get("by_calling") as Dictionary)[calling]
	var n := row.size()
	var from := int(T["d"]) * 7 + out.size()
	for k in n:
		var i: int = row[posmod(from + k * 3 if n % 3 else from + k, n)]
		if out.has(i) or (T["sick"] as Dictionary).has(i) or (may.is_valid() and not bool(may.call(people[i]))):
			continue
		return i
	return -1


## one is called: the day makes room
func _call_in(L: Array, T: Dictionary, q: Array) -> void:
	var a := int(T["base"]) + int(q[0])
	var z := int(T["base"]) + int(q[1])
	var gap: int = q[9]
	for b: Array in L.duplicate():
		var from: int = b[AT]
		var to: int = b[TO]
		if to <= a - gap or from >= z + gap:
			continue
		if b[ACT] == "SLEEP":
			if from < a:
				b[TO] = a - gap
				if from >= int(T["base"]) + 600:      # (up again after, and to bed)
					b[AT] = z + gap
					b[TO] = maxi(to, z + gap + 60)
			else:
				b[AT] = z + gap
			continue
		if int(b[HOW]) & EATS:
			var after := z + gap + to - from
			if from < a or L.any(func(o: Array) -> bool: return o != b and int(o[HOW]) & (FIRM | EATS) and int(o[AT]) < after + 12 and int(o[TO]) > z + gap):
				b[AT] = a - gap - (to - from)
				b[TO] = a - gap
			else:
				b[AT] = z + gap
				b[TO] = after
			b[HOW] = int(b[HOW]) & ~FIRM
			continue
		if from < a and to > z + gap + 25:
			var c2 := b.duplicate()
			c2[AT] = z + gap
			c2[HOW] = int(c2[HOW]) & ~FIRM
			L.append(c2)
			b[TO] = a - gap
		elif from < a:
			b[TO] = a - gap
		else:
			b[AT] = z + gap
			b[HOW] = int(b[HOW]) & ~FIRM
		if int(b[TO]) - int(b[AT]) < 10:
			L.erase(b)
	_b(L, T, q[0], q[1], q[2], q[3], q[4], q[5], q[6], q[7], q[8])


## eight are always ill: a bed in the Infirmary each, five days or so
func _sick(T: Dictionary) -> Dictionary:
	var out := {}
	var pool: Array = []
	for w: String in ["scribe", "binder", "clock mender", "printer", "sweeper", "novice", "debater", "student", "gardener"]:
		pool.append_array((P.get("by_calling") as Dictionary)[w])
	for b in 8:
		var turn := floori((int(T["d"]) + b * 3) / 5.0)
		var i: int = pool[int(hash01(turn, b, 71) * pool.size()) % pool.size()]
		if not out.has(i):
			out[i] = b
	return out


## the operatives: five go and five come home every Sa'arḍē; each is ten weeks here and six on the road. -> {i: which of those at home, or -1: away, -2: leaves today, -3: comes home}
func _operatives(T: Dictionary) -> Dictionary:
	var out := {}
	var w := floori((int(T["d"]) - 5) / 7.0)
	var j := 0
	for i: int in (P.get("by_role") as Dictionary)["operative"]:
		var g := int(people[i]["k"]) / 5
		var now := posmod(w + g, 16) < 6
		if int(T["wd"]) == 5 and posmod(w - 1 + g, 16) < 6 != now:
			out[i] = -2 if now else -3
		elif now:
			out[i] = -1
		else:
			out[i] = j
			j += 1
	return out


const PLAIN := ["scribe", "binder", "lens grinder", "clock mender", "seal cutter", "archivist", "weaver", "debater", "student", "printer"]

func _plain(T: Dictionary) -> Array:
	var out: Array = []
	for w: String in PLAIN:
		for i: int in (P.get("by_calling") as Dictionary)[w]:
			if not (T["sick"] as Dictionary).has(i) and not (w == "printer" and int(people[i]["k"]) >= 30):
				out.append(i)
	return out


func _duties(T: Dictionary) -> Dictionary:
	var out := {}
	var w: int = T["w"]
	var pool := _plain(T)
	pool.sort_custom(func(a: int, b: int) -> bool: return hash01(a, w, 5) < hash01(b, w, 5))
	var by_sit: Array = [[], [], []]
	for i: int in pool:
		(by_sit[clampi(int(people[i]["sit"]), 0, 2)] as Array).append(i)
	for r in DUTIES.size():
		var q: Array = DUTIES[r]
		var s := int(q[8])
		for k in int(q[1]):
			var from: Array = by_sit[s if s >= 0 else (k % 3)]
			if from.is_empty():
				continue
			out[from.pop_back()] = [r, k]
	# at the Opening twelve get up and carry the tea round
	var n := 0
	for i: int in pool:
		if n >= TEA_BEARERS:
			break
		if not out.has(i) and at_opening(people[i], int(T["d"])):
			out[i] = [-1, n]
			n += 1
	return out


func _afternoons(T: Dictionary) -> Dictionary:
	var out := {}
	var d: int = T["d"]
	var wd: int = T["wd"]
	if wd == 3:
		return out
	var pool := _plain(T)
	pool.sort_custom(func(a: int, b: int) -> bool: return hash01(a, d, 9) < hash01(b, d, 9))
	var free_: Array = []
	for i: int in pool:
		var q: Variant = (T["duty"] as Dictionary).get(i)
		if q == null or int((q as Array)[0]) < 0 or int(DUTIES[int((q as Array)[0])][3]) < 790:      # (whoever reads or serves at the last sitting is not sent off before it is over)
			free_.append(i)
	for q: Array in STAY:
		var n := 0
		for i: int in free_.duplicate():
			if n < int(q[2]) and people[i]["calling"] == q[0]:
				(T["stay"] as Dictionary)[i] = [q[1], n]
				free_.erase(i)
				n += 1
	var rows: Array = AFTERNOONS.duplicate()
	match wd:
		1:      # (the court's benches and its gallery full: ls_z_debate's ninety-six and ninety)
			rows = [["pairs", 64, 870, 1020, "DEBATE", "", "", 1, "the great debate"], ["undecided", 38, 866, 1020, "WATCH", "", "", 1, "the great debate"], ["deb.bench", 17, 866, 1016, "WATCH", "", "", 1, "the great debate"],
				["deb.arches", 9, 890, 955, "WATCH", "", "", 1, "the great debate"]] + rows.filter(func(r: Array) -> bool: return not r[0] in ["pairs", "boards", "sit"]) + [["sit", 20, 855, 950, "PRAY", "", "", 2, "still"]]
		6:
			rows = [["cushion", 220, 870, 985, "PRAY", "", "", 2, "the register"], ["pairs", 24, 1000, 1045, "DEBATE", "", "", 1, "the register"]] + rows.slice(0, 3)
		5:
			rows = rows + [["sweep.cells", 4, 850, 950, "SWEEP", "sweep", "broom", 2, "a clean week"], ["sweep.ass", 6, 850, 950, "SWEEP", "sweep", "broom", 2, "a clean week"], ["polish", 6, 850, 950, "WORK", "polish", "", 1, "a clean week"]]
	for r in rows.size():
		var q: Array = rows[r]
		for k in int(q[1]):
			if free_.is_empty():
				break
			# (who sits last at the Table is not sent to the other end of the house)
			out[free_.pop_back()] = q
	return out


## a hundred stand round the brass line at noon: of those who eat at the second sitting, and have not been serving at the first
func _noon(T: Dictionary) -> Dictionary:
	var d: int = T["d"]
	var pool: Array = []
	for w: String in PLAIN + ["sweeper", "teacher"]:
		for i: int in (P.get("by_calling") as Dictionary)[w]:
			if int(people[i]["sit"]) != 1 or (T["sick"] as Dictionary).has(i):
				continue
			var q: Variant = (T["duty"] as Dictionary).get(i)
			if q != null and int((q as Array)[0]) >= 0 and int(DUTIES[int((q as Array)[0])][2]) < 750 and int(DUTIES[int((q as Array)[0])][3]) > 690:
				continue
			pool.append(i)
	pool.sort_custom(func(a: int, b: int) -> bool: return hash01(a, d, 81) < hash01(b, d, 81))
	var out := {}
	for k in mini(pool.size(), 100):
		out[pool[k]] = k
	return out


## Vensḍē: who stands in the ring, and who goes down to look
func _show(T: Dictionary) -> Dictionary:
	var out := {}
	var ill: Dictionary = T["sick"]
	var n := 0
	for i: int in (P.get("by_role") as Dictionary)["operative"]:
		if int((T["home"] as Dictionary)[i]) >= 12 and n < 14:
			out[i] = ["ring", n]
			n += 1
	for i: int in (P.get("by_role") as Dictionary)["warden"]:
		var w := warden(people[i], T)
		if int(w[1]) < 0 and int(w[0]) in [0, 1, 3] and n < 28:
			out[i] = ["ring", n]
			n += 1
	for i: int in (P.get("by_role") as Dictionary)["novice"]:
		if n < 34 and int(people[i]["k"]) >= 136 and not ill.has(i):
			out[i] = ["ring", n]
			n += 1
	n = 0
	for i: int in (P.get("by_role") as Dictionary)["master"]:
		out[i] = ["masters", n]
		n += 1
	# who looks on: the valley's children in front, the novices behind them; on the paving whoever has come up the road, and those whose work is down there anyway
	var row: Array = []
	for i: int in (P.get("by_role") as Dictionary)["child"]:
		row.append(i)
	for i: int in (P.get("by_role") as Dictionary)["novice"]:
		if int(people[i]["k"]) < 126 and not ill.has(i):
			row.append(i)
	for q: Array in LOOK_ON:
		for i: int in (P.get("by_calling") as Dictionary)[q[0]]:
			var c: Dictionary = people[i]
			if int(c["k"]) >= int(q[1]) or ill.has(i) or (q[0] == "pilgrim" and visit(c, T) != "here") or (q[0] == "gardener" and posmod(int(c["k"]) + int(T["d"]), 36) >= 10):
				continue
			row.append(i)
	var tiers := _front_first()
	var behind := (((P.get("places") as Dictionary)["paving"] as Dictionary)["seats"] as PackedInt32Array).size()
	for k in row.size():
		if k < tiers.size():
			out[row[k]] = ["tiers", tiers[k]]
		elif k - tiers.size() < behind:
			out[row[k]] = ["paving", k - tiers.size()]
	return out

const LOOK_ON := [["villager", 64], ["scholar", 14], ["pilgrim", 30], ["orchard hand", 24], ["gardener", 36], ["ward craftsman", 18], ["trader", 10], ["stable hand", 5]]

## the tiers' places from the lowest up; a few are left for whoever comes without having been counted
var _tiers := PackedInt32Array()
func _front_first() -> PackedInt32Array:
	if _tiers.is_empty():
		var ss: PackedInt32Array = ((P.get("places") as Dictionary)["tiers"] as Dictionary)["seats"]
		var at: PackedVector3Array = P.get("s_at")
		var row: Array = []
		for k in ss.size():
			row.append([snappedf(at[ss[k]].y, 0.1), hash01(k, 3, 17), k])
		row.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0] if a[0] != b[0] else a[1] < b[1])
		for q: Array in row.slice(0, 150):
			_tiers.append(int(q[2]))
	return _tiers


# ================================================================================================================ whose turn it is
## is this one's cushion theirs at the Opening of this day (the other of the pair has it at the Closing)
func at_opening(c: Dictionary, d: int) -> bool:
	return not c.has("mate") or posmod(d, 2) == int(c["parity"])


func at_closing(c: Dictionary, d: int) -> bool:
	return not c.has("mate") or posmod(d, 2) != int(c["parity"])


## a warden's watch this week, and the post today: [watch 0..3, the post's row or -1 (not on duty), which of the watch]
func warden(c: Dictionary, T: Dictionary) -> Array:
	var k: int = c["k"]
	var w := posmod(k - int(T["w"]), 4)
	var r := posmod(k / 4 + int(T["d"]) * 7, 25)
	var n: int = POSTS.size() if w in [1, 2] else NIGHT_POSTS
	return [w, r if r < n else -1, r]


## the keepers' watch: [watch, 0 or 1 at the wheel, 2 at the gate]. Twelve of them have three beds between them: whoever comes up from the wheel lies down where
## somebody has just got up. So a watch is one's own for good; only who stands at the wheel, and who sits in the Warden's chair, goes round from day to day
func keeper(c: Dictionary, T: Dictionary) -> Array:
	var k: int = c["k"]
	return [k / 3, posmod(k % 3 + int(T["d"]), 3)]


## is a visitor here: "" away, "in" comes today, "out" leaves today, "here"
func visit(c: Dictionary, T: Dictionary) -> String:
	var k: int = c["k"]
	var wd: int = T["wd"]
	var qd: int = T["qd"]
	match str(c["calling"]):
		"pilgrim":
			if k < 52:      # (four days, and somebody else comes in their stead)
				return ["turn", "here", "here", "here"][posmod(int(T["d"]) + k, 4)]
			return "in" if wd == 5 else ("day" if wd == 6 else ("out" if wd == 0 and k % 3 == 0 and int(T["d"]) > 0 else ""))
		"villager":
			return "visit" if (wd == 2 and k < 64) or wd == 5 or (wd == 6 and k < 84) or (k < 100 and posmod(k * 7 + int(T["d"]), 11) == 0) else ""
		"child":
			return "visit" if wd == 2 or (wd == 6 and k < 20) else ""
		"carter", "headman":
			return "visit" if wd == 0 else ("feast" if str(c["calling"]) == "headman" and T["gifts"] and wd == 6 else "")
		"drover":
			# two caravans of twenty-four beasts, twenty-three days out, two there, twenty-three back and a week at home: one goes every fourth Sa'arḍē, and one comes
			var x := posmod(int(T["d"]) - 5 + 28 * (k / 12), 56)
			return "out" if x == 0 else ("in" if x == 49 else ("here" if x > 49 else ""))
		"envoy", "suite", "guardsman", "beast leader", "guest":
			if c["calling"] == "guest" and k < 3 and not T["gifts"]:
				return ["in", "here", "here", "here", "here", "out", ""][posmod(int(T["d"]) + 2 * k, 7)]
			if int(T["d"]) < 0 or qd > 7:
				return ""
			# (the season's first Manḍē belongs to the embassy that goes only if one has come: day 7, 98, 189)
			return "in" if qd == 4 else ("here" if qd in [5, 6] else ("out" if qd == 7 else ""))
	return "here"


# ================================================================================================================ one person's day
func _b(L: Array, T: Dictionary, at: int, to: int, key: String, act: String, work := "", how := 0, seat := -1, load_ := "", why := "") -> void:
	L.append([int(T["base"]) + at, int(T["base"]) + to, key, act, work, load_, how, seat, why])


func blocks(i: int, d: int) -> Array:
	var c: Dictionary = people[i]
	var L := _blocks(c, d)
	# (whose watch or turn is another one tomorrow gets up for that one)
	if not L.is_empty() and L[-1][ACT] == "SLEEP" and (c["role"] == "operative" or posmod(d, 7) == 6 and (c["role"] in ["warden", "servant"] or c["calling"] in ["healer", "cook", "baker"])):
		var N := _blocks(c, d + 1)
		if not N.is_empty() and N[0][ACT] != "SLEEP":
			L[-1][TO] = maxi(int(L[-1][AT]) + 60, mini(int(L[-1][TO]), int(N[0][AT]) - 14))
	return L


func _blocks(c: Dictionary, d: int) -> Array:
	var i: int = c["i"]
	var T := day(d)
	var L: Array = []
	if (T["sick"] as Dictionary).has(i):
		var b: int = (T["sick"] as Dictionary)[i]
		for m: Array in [[400, 420], [700, 722], [960, 980], [1200, 1218]]:
			_b(L, T, m[0], m[1], "sickbed", "EAT", "", EATS | HOLD, b, "bowl", "is ill")
		for m: Array in [[421, 699], [723, 959], [981, 1199]]:
			_b(L, T, m[0], m[1], "sickbed", "SICK", "", HOLD, b, "", "is ill")
		_b(L, T, 1220, DAY + 390, "sickbed", "SLEEP", "", HOLD, b, "", "is ill")
	else:
		match str(c["role"]):
			"monk":
				_monk(L, c, T)
			"novice":
				_novice(L, c, T)
			"elder":
				_elder(L, c, T)
			"operative":
				_operative(L, c, T)
			"master":
				_master(L, c, T)
			"keeper":
				_keeper(L, c, T)
			"warden":
				_warden(L, c, T)
			"servant", "artisan", "trader":
				_lay(L, c, T)
			"scholar":
				_scholar(L, c, T)
			_:
				_visitor(L, c, T)
		for q: Array in (T["calls"] as Dictionary).get(i, []):
			_call_in(L, T, q)
		if d > 0 and (day(d - 1)["sick"] as Dictionary).has(i):      # (was in the Infirmary until this morning)
			var M: Array = []
			for q: Array in L:
				if int(q[TO]) > int(T["base"]) + 432:
					if int(q[AT]) < int(T["base"]) + 424:
						q[AT] = int(T["base"]) + 424
						q[HOW] = int(q[HOW]) & ~FIRM
					M.append(q)
			L = M
			_b(L, T, 391, 406, "sickbed", "EAT", "", EATS | HOLD, (day(d - 1)["sick"] as Dictionary)[i], "bowl", "is well again")
	L.sort_custom(func(a: Array, b: Array) -> bool: return a[AT] < b[AT])
	return _bags(_worth(_flat(L), c), c, T)


## nobody goes much over six hours without a bowl: whoever would has a bag with them from the last table, and opens it at their bench
const LONGEST := 356

func _bags(L: Array, c: Dictionary, T: Dictionary) -> Array:
	if bool(c.get("guest", false)) or L.is_empty() or c["role"] in ["caravan", "carter"]:
		return L
	var last: int = L[0][AT] if L[0][ACT] != "SLEEP" else int(L[0][TO])
	var more: Array = []
	for k in L.size():
		var b: Array = L[k]
		var meal := int(b[HOW]) & EATS != 0
		if not meal and b[ACT] != "SLEEP" and not (b[KEY] in ["valley", "abroad"]):
			continue
		var until := int(b[AT])
		if until - last > LONGEST and k > 0:
			var mid := (until + last) / 2
			var best := -1
			var bd := 1 << 30
			for j in range(k - 1, -1, -1):
				var a: Array = L[j]
				if int(a[TO]) <= last + 20:
					break
				if int(a[HOW]) & (FIRM | EATS | FILE | LOADS | WASH) and not (int(a[HOW]) & HOLD) or a[ACT] in ["KORA", "PRAY", "KNEEL", "SLEEP", "DRILL"] or str(a[KEY]).begins_with("cushion") or a[KEY] in ["valley", "abroad", "bed"]:
					continue
				var m := clampi(mid, int(a[AT]) + 12, int(a[TO]) - 22)
				if m < int(a[AT]) + 6 or m + 13 > int(a[TO]) or absi(m - mid) >= bd:
					continue
				bd = absi(m - mid)
				best = j
			if best >= 0:
				var a: Array = L[best]
				var m := clampi(mid, int(a[AT]) + 12, int(a[TO]) - 22)
				more.append([m, m + 11, a[KEY], "EAT", "", "bowl", EATS | PACKED | (int(a[HOW]) & HOLD), a[SEAT], "a bowl between"])
		last = int(b[TO])
	if more.is_empty():
		return L
	L.append_array(more)
	L.sort_custom(func(a: Array, b: Array) -> bool: return a[AT] < b[AT])
	return _flat(L)


## the middle of a place, and how far it is from one to another, about: a house in the ward lies as far behind its door as it takes minutes to it
var _mid := {}

func _middle(key: String, c: Dictionary) -> Vector3:
	if key == "bed":
		key = c["home"]
		if not ((P.get("places") as Dictionary).has(key) and bool((P.get("places") as Dictionary)[key]["hid"])):
			return c["bed"]
	if _mid.has(key):
		return _mid[key]
	var p := Vector3.ZERO
	if key.begins_with("room:"):
		var r: Dictionary = (P.get("rooms") as Dictionary)[key.substr(5)]
		for v: Vector2 in r["wp"]:
			p += Vector3(v.x, r["y0"], v.y) / float((r["wp"] as PackedVector2Array).size())
	else:
		var pl: Dictionary = (P.get("places") as Dictionary)[key]
		if bool(pl["hid"]):
			p = (pl["at"] as Vector3) + Vector3(0, 0, -4.3 * float(pl["min"]))
		else:
			var ss: PackedInt32Array = pl["seats"]
			for s: int in ss:
				p += (P.get("s_at") as PackedVector3Array)[s] / float(maxi(1, ss.size()))
	_mid[key] = p
	return p


func _far(a: Vector3, b: Vector3) -> float:
	return (absf(a.x - b.x) + absf(a.z - b.z) + 2.2 * absf(a.y - b.y)) / 4.29


## nobody goes to the other end of the house to sit there for a quarter of an hour: what is mostly a walk is left out, and one finds something near by (ls_sim_layer.gd)
func _worth(L: Array, c: Dictionary) -> Array:
	var k := 1
	while k < L.size() - 1:
		var b: Array = L[k]
		if int(b[HOW]) & (FIRM | EATS | HOLD | LOADS | FILE | WASH) or b[ACT] in ["SLEEP", "KORA"] or b[KEY] in ["valley", "abroad", "bed"] or b[KEY] == L[k - 1][KEY] or b[KEY] == L[k + 1][KEY]:
			k += 1
			continue
		var p0 := _middle(L[k - 1][KEY], c)
		var p1 := _middle(b[KEY], c)
		var p2 := _middle(L[k + 1][KEY], c)
		var there := _far(p0, p1)
		var on := _far(p1, p2)
		var more := there + on - _far(p0, p2)
		var stay := float(int(L[k + 1][AT]) - int(L[k - 1][TO])) - there - on
		if more > 9.0 and stay < 1.25 * more:
			L.remove_at(k)
			continue
		k += 1
	return L


## one thing at a time: a bowl at one's post is a gap in the watch, a bath in the afternoon is a gap in the work; what is left of it comes after, if it is worth going back for
static func _flat(L: Array) -> Array:
	var out: Array = []
	var q := L.duplicate()
	while not q.is_empty():
		var b: Array = q.pop_front()
		if out.is_empty():
			out.append(b)
			continue
		var a: Array = out[-1]
		if int(b[AT]) >= int(a[TO]):
			out.append(b)
			continue
		var same: bool = a[KEY] == b[KEY]
		var held: bool = int(a[HOW]) & HOLD != 0
		if held and not same and int(b[HOW]) & LATE:
			continue
		var rest: Array = []
		if int(a[TO]) - int(b[TO]) > (1 if same else 45) and (same or not held):
			rest = a.duplicate()
			rest[AT] = int(b[TO])
			rest[HOW] = int(rest[HOW]) & ~FIRM
		if not (held and not same):
			a[TO] = int(b[AT]) if same else maxi(int(a[AT]) + 1, int(b[AT]) - 9)
		out.append(b)
		if not rest.is_empty():
			var k := 0
			while k < q.size() and int((q[k] as Array)[AT]) < int(rest[AT]):
				k += 1
			q.insert(k, rest)
	return out


func _opening(L: Array, c: Dictionary, T: Dictionary) -> void:
	var s: int = c["cushion"]
	if s < 0:      # (no cushion of one's own: a bowl upstairs, and the wheel from the Round)
		_b(L, T, OPEN + 6, OPEN + 34, "wheels", "KORA", "", 0, -1, "", "the Opening")
		_b(L, T, OPEN_TEA + 6, OPEN_TEA + 24, _dawn(c, T), "EAT", "", EATS, -1, "bowl", "")
		return
	var k: String = c["row"]
	var q: Variant = (T["duty"] as Dictionary).get(c["i"])
	_b(L, T, OPEN, OPEN_TEA, k, "PRAY", "", FIRM, s, "", "the Opening")
	if q != null and int((q as Array)[0]) < 0:      # (carries the tea round, and has some after)
		for r in 4:
			_b(L, T, OPEN_TEA + r * 5, OPEN_TEA + r * 5 + 4, "aisle", "CARRY", "carry", 0, (int((q as Array)[1]) + 12 * (r % 2)) % 24, "pail", "the Opening")
		_b(L, T, OPEN_TEA + 21, OPEN_END, k, "EAT", "", EATS, s, "bowl", "the Opening")
		return
	_b(L, T, OPEN_TEA, OPEN_TEA + 24, k, "EAT", "", EATS, s, "bowl", "the Opening")
	_b(L, T, OPEN_TEA + 25, OPEN_END, k, "PRAY", "", 0, s, "", "the Opening")


func _table(L: Array, c: Dictionary, T: Dictionary, sit: int) -> void:
	var s: int = c["tseat"] if sit == int(c["sit"]) else -1
	if s >= 1000:
		_b(L, T, SIT[sit], SIT[sit] + SIT_MIN, "table.g", "EAT", "", EATS | FIRM, (s - 1000) % 24, "bowl", "the Table")
	else:
		_b(L, T, SIT[sit], SIT[sit] + SIT_MIN, "table", "EAT", "", EATS | FIRM, s, "bowl", "the Table")


## the first bowl of whoever is not at the Opening: a third of them at the Workshops' Table, the others at the Table, where there is room
func _dawn(c: Dictionary, T: Dictionary) -> String:
	return "res.eat" if hash01(int(c["i"]), int(T["d"]), 62) < 0.3 else "table"


## the evening bowl: at the nearest hall, in three turns
func _bowl(L: Array, c: Dictionary, T: Dictionary, hall: String, turn := -1) -> void:
	var r := turn if turn >= 0 else int(hash01(int(c["i"]), int(T["d"]), 21) * 3.0)
	var at: int = [1050, 1078, 1106][r]
	_b(L, T, at, at + 20, HALL_KEY[hall], "EAT", "", EATS, -1, "bowl", "the evening bowl")

const HALL_KEY := {"tab": "table", "mess": "mess", "res": "res.eat", "cat": "read", "han": "han.eat", "kee": "kee.eat", "kit": "table", "sick": "heal", "ward.w": "ward.hall.w", "ward.h": "ward.hall.h", "ward.f": "ward.hall.f", "ward.m": "ward.hall.m", "deb": "deb.bench", "": "table"}


## the evening: the Closing, what is left of the day, and bed
func _evening(L: Array, c: Dictionary, T: Dictionary, bed := BED) -> void:
	var i: int = c["i"]
	var d: int = T["d"]
	var bathes := _bath(L, c, T, CLOSE_END + 6)
	if at_closing(c, d) and int(c["cushion"]) >= 0:
		_b(L, T, CLOSE, CLOSE_END, c["row"], "PRAY", "", FIRM, c["cushion"], "", "the Closing")
	elif not bathes:
		var x := hash01(i, d, 31)
		if x < 0.4:
			_b(L, T, CLOSE, CLOSE + 45, "wheels", "KORA", "", 0, -1, "", "")
		elif x < 0.5 and int(c["trust"]) >= 2:
			_b(L, T, CLOSE, CLOSE + 50, "sit", "PRAY", "", 0, -1, "", "still")
		elif x < 0.58:
			_b(L, T, CLOSE, CLOSE + 40, "lamps" if i % 2 else "founders", "KNEEL", "", 0, -1, "", "")
	_b(L, T, bed + int(hash01(i, d, 33) * 10.0), DAY + 200, "bed", "SLEEP")


## the baths: Ṭyūsḍē or Firaiḍē, whichever is one's own day, at an hour of one's own
func _bath(L: Array, c: Dictionary, T: Dictionary, late: int) -> bool:
	var i: int = c["i"]
	if int(T["wd"]) != (1 if hash01(i, 0, 41) < 0.5 else 4):
		return false
	var d: int = T["d"]
	var r := hash01(i, d, 42)
	var n := hash01(i, d, 43)
	var at := -1
	if str(c["calling"]) in ["cook", "baker"]:      # (between the two turns)
		at = 950 + int(n * 3.0) * 27 if late <= 1100 and r < 0.8 else -1
	elif not at_opening(c, d) and r < 0.48:      # (the other of the two has the cushion: there is time from four on)
		at = 246 + int(n * 4.0) * 27 if late <= 1100 else -1
	elif not at_closing(c, d) and r < 0.48:
		at = 1128 + int(n * 4.0) * 27 if late > 1100 else -1
	elif not c.has("mate") and r < 0.4:
		at = CLOSE_END + 6 if late > 1100 else -1
	elif r < 0.84:
		at = 844 + int(n * 7.0) * 27 if late <= 1100 else -1
	if at < 0:
		return false
	_b(L, T, at, at + 23, "pool" if hash01(i, 3, 44) < 0.58 else "basin", "WASH", "", LATE | WASH, -1, "", "the baths")
	return true


# ------------------------------------------------------------------ monks
## one's own bench: of all the places of a craft (its groups in order) the one that is this one's today; beyond the last one is free of it: {key, seat} or an empty one
func bench(c: Dictionary, T: Dictionary, among := -1, first := 0) -> Array:
	var q: Dictionary = (P.get("CALLINGS") as Dictionary)[c["calling"]]
	var n: int = among if among > 0 else int(q["n"])
	var r := posmod(int(c["k"]) - first + int(T["d"]) * 5, n) if c["calling"] != "scribe" else int(c["k"])
	for g: String in q["at"]:
		var pl: Dictionary = (P.get("places") as Dictionary)[g]
		var s := (pl["seats"] as PackedInt32Array).size()
		if bool(pl["hid"]):
			return [g, -1]
		if r < s:
			return [g, r]
		r -= s
	return ["", -1]


## what one does whose craft has no bench for them today: reads, sits still, or helps
func _spare(c: Dictionary, T: Dictionary) -> Array:
	var x := hash01(int(c["i"]), int(T["d"]), 51)
	if x < 0.34:
		return ["peoples", "STUDY", "", "book"]
	if x < 0.62:
		return ["ancients", "STUDY", "", "book"]
	if x < 0.76:
		return ["sit", "PRAY", "", ""]
	if x < 0.88:
		return ["linen", "WORK", "mend", ""]
	return ["rea.up", "STUDY", "", "book"]


func _spare_at(c: Dictionary, T: Dictionary) -> Array:
	var s := _spare(c, T)
	return [s[0], -1, -1, "", s[1], s[2], s[3]]


func _work(L: Array, c: Dictionary, T: Dictionary, from: int, to: int, b: Array) -> void:
	if from >= to:
		return
	if b[0] == "":
		b = _spare_at(c, T)
	if b.size() > 4:
		_b(L, T, from, to, b[0], b[4], b[5], 0, -1, b[6], "")
		return
	if b.size() > 2:
		_b(L, T, from, to, b[0], "CARRY", "carry", b[2], b[1], "", b[3])
		return
	var pl: Dictionary = (P.get("places") as Dictionary)[b[0]]
	if pl["act"] == "SLEEP":      # (in the elders' rooms one makes the bed, trims the lamp and carries out the ash)
		_b(L, T, from, to, b[0], "WORK", "clean", 0, b[1], "", "")
		return
	var act: String = pl["act"] if pl["act"] != "" else "WORK"
	_b(L, T, from, to, b[0], {"REST": "SIT" if pl["pose"] != "stand" else "STAND", "RITE": "STAND", "PILGRIM": "PRAY"}.get(act, act), str(pl["work"]), 0, b[1], str(LOADED.get(b[0], "")), "")

const LOADED := {"sweep.hall": "broom", "sweep.round": "broom", "sweep.south": "broom", "sweep.cells": "broom", "sweep.ass": "broom", "sweep.sill": "broom", "sweep.stair": "broom", "sweep.foot": "broom", "rea.cart": "book", "cat.drawers": "scroll", "wel.serve": "tray"}


func _monk(L: Array, c: Dictionary, T: Dictionary) -> void:
	var i: int = c["i"]
	var d: int = T["d"]
	var k: int = c["k"]
	var sit: int = c["sit"]
	var w: String = c["calling"]
	if T["still"]:
		_still_day(L, c, T)
		return
	match w:
		"cook", "baker":
			_cook(L, c, T)
			return
		"healer":
			_healer(L, c, T)
			return
		"day bearer":
			_bearer(L, c, T)
			return
		"lamplighter":
			_lamplighter(L, c, T)
			return
		"gardener", "orchard hand":
			_gardener(L, c, T)
			return
		"still sitter":
			_still_sitter(L, c, T)
			return
	var tea: String = (P.get("CALLINGS") as Dictionary)[w]["tea"]
	var own := bench(c, T)
	# the morning
	if at_opening(c, d):
		_opening(L, c, T)
	else:
		_b(L, T, 365 + (i % 5), 385 + (i % 5), _dawn(c, T) if tea in ["", "res"] else HALL_KEY[tea], "EAT", "", EATS, -1, "bowl", "")
	var start: int = WORK_AT
	var q: Variant = (T["duty"] as Dictionary).get(i)
	var duty: Array = DUTIES[int((q as Array)[0])] if q != null and int((q as Array)[0]) >= 0 else []
	if not duty.is_empty() and int(duty[2]) < 500:
		_b(L, T, duty[2], duty[3], duty[4], duty[5], duty[6], LOADS if duty[6] == "carry" and duty[7] == "" else 0, (q as Array)[1], duty[7], duty[0])
		start = int(duty[3]) + 4
	var noon: int = SIT[sit]
	if w == "printer":
		if k >= 30:      # (the second turn at the presses: it eats first, and goes down)
			_b(L, T, start + 5, 660, "pairs" if k % 3 == 0 else ("read" if k % 3 == 1 else "sit"), ["DEBATE", "READ_IN", "PRAY"][k % 3], "", 0, -1, ["", "book", ""][k % 3], "")
			_table(L, c, T, 0)
			_work(L, c, T, 793, 1045, bench(c, T, 18, 30))
			_bowl(L, c, T, "han", 0)
			_evening(L, c, T)
			return
		own = bench(c, T, 30)
	elif w == "horn player":
		own = ["gallery", -1, -1, "", "WORK", "polish" if (k + d) % 3 == 0 else "repair", ""] if (k + d) % 3 < 2 else ["gallery", -1, -1, "", "TALK", "", ""]
	elif w == "reader" and k >= 6:
		own = ["desks", -1]
	elif w == "teacher":
		own = _teaches(c, T, 0)
	elif w == "clerk":
		own = _clerk(c, T)
	elif w == "guest monk" and own[0] == "":
		own = ["hal.bench", -1]
	elif w == "guest monk" and own[0] == "wel.serve" and int(own[1]) < 2 and int(T["qd"]) in [4, 5, 6, 7]:      # (the attendants have the Gifts to carry)
		own = ["wel.serve", own[1], LOADS, "carries for the guests"]
	elif w == "sacristan":
		var x := posmod(k + d * 2, 12)
		if x >= 10:      # (the two fires at the foot of the stair: a day below, and noon in the works' hall)
			_b(L, T, 460, 690, "fires", "WORK", "fires", 0, x - 10, "wood", "")
			_b(L, T, 706, 732, "han.eat", "EAT", "", EATS, -1, "bowl", "the works' hall")
			_b(L, T, 745, 985, "fires", "WORK", "fires", 0, x - 10, "wood", "")
			_bowl(L, c, T, "", 2)
			_evening(L, c, T)
			return
		own = [["wicks", 0], ["wicks", 1], ["founders", -1], ["lamps", -1], ["founders", -1], ["lamps", -1], ["hal.wheel", -1], ["lamps", -1], ["brooms", 0], ["brooms", 1]][x]
	elif w == "attendant" and own[0] == "":
		# (one brings the Red Palace and the radio their tea, one the guests; in the week of the Gifts all five carry)
		var r := posmod(k + d * 5, 10)
		if r == 5 or r == 6 or int(T["qd"]) in [4, 5, 6, 7]:
			own = ["abb.pantry", 0, LOADS, "carries for the Red Palace"] if r == 5 else (["wel.stand", 15, LOADS, "carries for the guests"] if r == 6 and not int(T["qd"]) in [4, 5, 6, 7] else ["given", r - 6, LOADS, "the Gifts"])
		else:
			own = ["elder.rooms", k % 4]
	elif w == "weaver" and own[0] == "":
		own = ["lines", -1]
	# (whoever eats last has a bowl at half past nine where they are)
	var end := noon - 20
	var serves := not duty.is_empty() and int(duty[2]) >= 500 and int(duty[2]) < noon
	if serves:
		end = int(duty[2]) - 15
	if sit == 2:
		var m := 545 + int(hash01(i, d, 61) * 55.0)
		var hk: String = HALL_KEY[("res" if own[0] != "pairs" or not bool(P.call("feeds", "deb")) else "deb") if tea == "" else tea]
		if own[0] == "":      # (no bench today: the same thing before and after)
			own = _spare_at(c, T)
		_work(L, c, T, start, m - 4, own)
		if own[0] != hk and _far(_middle(own[0], c), _middle(hk, c)) > 11.0:
			_b(L, T, m, m + 12, own[0], "EAT", "", EATS | PACKED, own[1], "bowl", "a bowl between")
		else:
			_b(L, T, m, m + 12, hk, "EAT", "", EATS, -1 if tea != "cat" else (own[1] if own[0] == "read" else -1), "bowl", "a bowl between")
		_work(L, c, T, m + (13 if own[0] == hk else 16), end, own)
	else:
		_work(L, c, T, start, end, own)
	# the duty at the Table, the Halving, the Table
	if serves:
		_b(L, T, duty[2], duty[3], duty[4], duty[5], duty[6], FIRM, (q as Array)[1] if duty[0] != "serves" else (q as Array)[1], duty[7], duty[0])
	elif (T["brass"] as Dictionary).has(i):
		_b(L, T, HALVING - 8, HALVING + 8, "brass", "STAND", "", FIRM | WHOLE, (T["brass"] as Dictionary)[i], "", "the Halving")
	_table(L, c, T, sit)
	var after: int = SIT[sit] + SIT_MIN + 6
	if not duty.is_empty() and int(duty[2]) >= noon:
		_b(L, T, duty[2], duty[3], duty[4], duty[5], duty[6], LOADS if duty[6] == "carry" and duty[7] == "" else FIRM, (q as Array)[1], duty[7], duty[0])
		after = int(duty[3]) + 5
	# the afternoon
	var show: Variant = (T["show"] as Dictionary).get(i)
	if show != null:
		_look_on(L, T, show)
		_bowl(L, c, T, "tab", 1)
		_evening(L, c, T)
		return
	var pm: Variant = (T["pm"] as Dictionary).get(i)
	var ends := 1036
	var hall: String = tea
	if w == "teacher":
		own = _teaches(c, T, 1)
	if pm != null:
		var a: Array = pm
		if int(a[2]) - after > 35 and not duty.is_empty():
			pass
		elif int(a[2]) - after > 60:      # (at the bench until then)
			_work(L, c, T, after, int(a[2]) - 25, own)
		if a[0] == "cushion":
			_b(L, T, a[2], a[3], c["row"], "PRAY", "", FIRM, c["cushion"], "", a[8])
		else:
			_b(L, T, a[2], a[3], a[0], a[4], a[5], 0, -1, a[6], a[8])
		ends = a[3]
		hall = "cat" if a[0] in ["peoples", "ancients", "cat.drawers", "read"] else ("deb" if a[0] in ["pairs", "undecided", "deb.bench"] and hash01(i, d, 24) < (0.36 if T["wd"] == 1 else 0.72) and bool(P.call("feeds", "deb")) else "")
	elif w == "printer":
		ends = after
		hall = ""
	else:
		if w == "debater" and hash01(i, d, 24) < 0.72 and bool(P.call("feeds", "deb")):
			hall = "deb"
		var stays: Variant = (T["stay"] as Dictionary).get(i)
		if stays != null and w != "scribe":      # (a scribe has a desk of their own)
			own = stays
		var hears := hash01(i, d, 71) < 0.34 and w != "clerk" and stays == null and after < HEAR - 45
		ends = HEAR - 30 if hears else 1036
		_work(L, c, T, after, ends, own)
	if ends < HEAR - 5 and int(T["wd"]) != 6:
		if w == "printer" and pm == null:
			_b(L, T, 880, HEAR - 22, ["read", "sit", "boards", "desks", "study"][k % 5], ["READ_IN", "PRAY", "TALK", "READ_IN", "TALK"][k % 5], "", 0, -1, ["book", "", "", "book", ""][k % 5], "")
		_b(L, T, HEAR, HEAR_END, c["row"], "PRAY", "", FIRM, c["cushion"] if _sits_here(c, T) else -1, "", "the Hearing")
		hall = "" if hall != "mess" else hall
	_bath(L, c, T, 0)
	_bowl(L, c, T, hall)
	_evening(L, c, T)


## of a cushion that has two owners the one has it at the Opening and the Hearing, the other at the Closing
func _sits_here(c: Dictionary, T: Dictionary) -> bool:
	return at_opening(c, int(T["d"]))


func _teaches(c: Dictionary, T: Dictionary, half: int) -> Array:
	var r := posmod(int(c["k"]) + int(T["w"]) + half * 8, 16)
	return [["teach.sand", 0], ["teach.evidence", 0], ["teach.forms", 0], ["teach.forms", 1], ["teach.slow", 0], ["teach.study", 0], ["teach.study", 1], ["teach.novices", 0], ["peoples", -1], ["read", -1], ["sort", -1], ["sit", -1], ["peoples", -1], ["read", -1], ["pairs", -1], ["ancients", -1]][r]


func _clerk(c: Dictionary, T: Dictionary) -> Array:
	var k: int = c["k"]
	if k == 14:      # (the Clerk from the Pile does the accounts behind the door that is closed, and lives there)
		return ["clo.clerk", 0]
	if int(T["wd"]) == 0 and k >= 10:
		return [["tit.clerk", 0], ["weigh", 0], ["weigh", 1], ["scale.yard", 0]][k - 10]
	if k < 7:
		return [["tes.clerks", 0], ["tes.clerks", 1], ["tes.clerks", 2], ["letters", 0], ["letters", 1], ["secretary", 0], ["issue", -1]][posmod(k + int(T["w"]), 7)]
	if k < 10:
		return [["red.desk", 0], ["red.door", 0], ["treasury", 1]][posmod(k + int(T["w"]), 3)]
	return [["tit.clerk", 0], ["read", -1], ["read", -1], ["sort", -1]][k - 10]


## two turns in the kitchen: from before the Opening to the second sitting, and from the second sitting to the last bowl of the evening
func _cook(L: Array, c: Dictionary, T: Dictionary) -> void:
	var i: int = c["i"]
	var k: int = c["k"]
	var baker := str(c["calling"]) == "baker"
	var early := posmod(k + int(T["w"]), 2) == 0
	var j := k / 2
	var place := "bake" if baker else "cook"
	var n := (21 + j) if baker else j      # (twenty-six to a turn: sixteen at the hearths, five at the ovens, five at the hatch and in the larder)
	var turn := n % 5
	var s := j
	var what := "cook"
	var act := "WORK"
	var how := 0
	if not baker and j >= 16:
		place = "hatch" if j < 19 else "larder"
		s = j - 16 if j < 19 else j - 19
		what = "carry"
		act = "CARRY"
		how = LOADS
	var by_the_fire: bool = how == 0 and (not baker or not early) and posmod(j + int(T["d"]), 2) == 0      # (there are six places at the kitchen's own table)
	if early:
		if not baker and j < 8:      # (the four coppers in the Assembly: tea for seven hundred)
			_b(L, T, 236, OPEN_END - 4, "coppers", "WORK", "cook", FIRM, j, "", "the Opening")
			_b(L, T, 392, 745, place, "WORK", what, 0, s, "", "")
			_b(L, T, 441 + (j % 2) * 13, 453 + (j % 2) * 13, "kit.eat", "EAT", "", EATS, -1, "bowl", "")
		else:
			_b(L, T, 240, 374 + turn * 13, place, act, what, FIRM | how, s, "", "")
			if by_the_fire:
				_b(L, T, 375 + turn * 13, 387 + turn * 13, place, "EAT", "", EATS | PACKED, s, "bowl", "")
			else:
				_b(L, T, 375 + turn * 13, 387 + turn * 13, "kit.eat", "EAT", "", EATS, -1, "bowl", "")
			_b(L, T, 390 + turn * 13, 748, place, act, what, how, s, "", "")
		if how == 0 and not by_the_fire:
			_b(L, T, 552 + turn * 13, 564 + turn * 13, place, "EAT", "", EATS | PACKED, s, "bowl", "a bowl between")
		else:
			_b(L, T, 552 + turn * 13, 564 + turn * 13, "kit.eat", "EAT", "", EATS, -1, "bowl", "a bowl between")
		_table(L, c, T, 2)
		_b(L, T, 865, 945, "bed" if hash01(i, int(T["d"]), 91) < 0.7 else "boards", "SLEEP" if hash01(i, int(T["d"]), 91) < 0.7 else "SIT", "", 0, -1, "", "has been up since four")
		_bath(L, c, T, 0)
		_bowl(L, c, T, "", 0)
		_evening(L, c, T, 1200)
	else:
		if at_opening(c, int(T["d"])):
			_opening(L, c, T)
		else:
			_b(L, T, 368, 388, _dawn(c, T), "EAT", "", EATS, -1, "bowl", "")
		var x := hash01(i, int(T["w"]), 92)
		_b(L, T, 400, 655, "larder" if x < 0.15 else ("linen" if x < 0.4 else ("read" if x < 0.7 else "pairs")), "WORK" if x < 0.4 else ("READ_IN" if x < 0.7 else "DEBATE"), "carry" if x < 0.15 else ("mend" if x < 0.4 else ""), 0, -1, "", "")
		_table(L, c, T, 0)
		_b(L, T, 750, 1038 + turn * 13, place, act, what, how, s, "", "")
		if by_the_fire:
			_b(L, T, 1039 + turn * 13, 1051 + turn * 13, place, "EAT", "", EATS | PACKED, s, "bowl", "the evening bowl")
		else:
			_b(L, T, 1039 + turn * 13, 1051 + turn * 13, "kit.eat", "EAT", "", EATS, -1, "bowl", "the evening bowl")
		_b(L, T, 1053 + turn * 13, 1172, place, act, what, how, s, "", "")
		_b(L, T, BED + 4 + j % 6, DAY + 200, "bed", "SLEEP")


## three turns of three at the sick-beds, and three who are free
func _healer(L: Array, c: Dictionary, T: Dictionary) -> void:
	var k: int = c["k"]
	var r := posmod(k + int(T["w"]) * 3, 12)
	var t := r / 3
	var s := r % 3
	match t:
		0:
			_b(L, T, 297, 762, "heal", "WORK", "mend", FIRM | HOLD, s, "", "")
			_b(L, T, 312 + s * 13, 324 + s * 13, "heal", "EAT", "", EATS | HOLD, s, "bowl", "")
			_b(L, T, 540 + s * 14, 552 + s * 14, "heal", "EAT", "", EATS | HOLD, s, "bowl", "a bowl between")
			_table(L, c, T, 2)
			if s < 2:
				_b(L, T, 870 if T["wd"] != 2 or s else 985, 940 if T["wd"] != 2 or s else 1064, "bones" if s == 0 else "sit", "WORK" if s == 0 else "PRAY", "mend" if s == 0 else "", 0, -1, "", "")
			else:
				_b(L, T, 870, 940, "peoples", "STUDY", "", 0, -1, "book", "")
			_bowl(L, c, T, "")
			_evening(L, c, T, 1210)
		1:
			_opening(L, c, T)
			_b(L, T, 395, 660, "peoples" if s else "bones", "STUDY" if s else "WORK", "" if s else "mend", 0, -1, "book" if s else "", "")
			_table(L, c, T, 0)
			_b(L, T, 755, 1260, "heal", "WORK", "mend", FIRM | HOLD, s, "", "")
			_b(L, T, 1052 + s * 14, 1064 + s * 14, "heal", "EAT", "", EATS | HOLD, s, "bowl", "the evening bowl")
			_b(L, T, 1290, DAY + 200, "bed", "SLEEP")
		2:      # (the night: sleeps in the morning)
			if int(T["wd"]) == 0:      # (the first of the seven nights: one slept through the last)
				_b(L, T, 330, 455, "bed", "SLEEP")
				_b(L, T, 476, 490, _dawn(c, T), "EAT", "", EATS, -1, "bowl", "")
				_b(L, T, 510, 700, "peoples", "STUDY", "", 0, -1, "book", "")
			else:
				_b(L, T, 330, 740, "bed", "SLEEP")
			_table(L, c, T, 2)
			_b(L, T, 880, HEAR - 25, "read", "READ_IN", "", 0, -1, "book", "")
			_b(L, T, HEAR, HEAR_END, "cushion.g", "PRAY", "", 0, -1, "", "the Hearing")
			_bowl(L, c, T, "")
			_b(L, T, 1255, DAY + 302, "heal", "WORK", "mend", FIRM | HOLD, s, "", "")
			_b(L, T, 1432 + s * 14, 1444 + s * 14, "heal", "EAT", "", EATS | HOLD, s, "bowl", "the night")
		_:
			if T["still"] and s > 0:
				_relays(L, c, T, 1, true)
				return
			if at_opening(c, int(T["d"])):
				_opening(L, c, T)
			else:
				_b(L, T, 368, 388, _dawn(c, T), "EAT", "", EATS, -1, "bowl", "")
			_b(L, T, 410, 720, "ward.hall.h" if s == 0 else "sort", "WORK", "mend" if s == 0 else "clerk", 0, -1, "", "sees the sick in the ward" if s == 0 else "")
			if s == 0:
				_b(L, T, 725, 745, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "")
			else:
				_table(L, c, T, 1)
			if not T["still"]:
				_b(L, T, 860, 1000, "sort", "WORK", "clerk", 0, -1, "", "")
			else:
				_b(L, T, 860, 1000, "sit", "PRAY", "", 0, -1, "", "the Great Stillness")
			_bowl(L, c, T, "")
			_evening(L, c, T)


## thirty-six carry the day, eighteen and eighteen: down after the Closing, up with twenty-four kilograms, and in bed by two; the day after they sleep until nine
func _bearer(L: Array, c: Dictionary, T: Dictionary) -> void:
	var k: int = c["k"]
	var d: int = T["d"]
	var on := posmod(k + d, 2) == 0
	if on:
		if at_opening(c, d):
			_opening(L, c, T)
		else:
			_b(L, T, 372, 392, _dawn(c, T), "EAT", "", EATS, -1, "bowl", "")
		var x := k % 4
		_b(L, T, 400, 660, ["read", "sort", "linen", "pairs"][x], ["READ_IN", "WORK", "WORK", "DEBATE"][x], ["", "clerk", "mend", ""][x], 0, -1, ["book", "", "", ""][x], "")
		_table(L, c, T, 0)
		var down: bool = posmod(k / 2 - d, 9) in ([0, 4] if T["wd"] != 2 else [0, 4, 7])      # (three, when tomorrow nobody carries)
		_b(L, T, 770, 878 if down else 930, "bed", "SLEEP", "", 0, -1, "", "carries the day tonight")
		if down:      # (four hundred metres down with it, and up again for the last bowl)
			_b(L, T, 890, 1024, "kit.eat", "CARRY", "carry", LOADS, -1, "", "the keepers' food")
			_bowl(L, c, T, "", 2)
		else:
			_bowl(L, c, T, "", 1)
		_putting_back(L, c, T)
	else:
		_b(L, T, 556, 576, "table", "EAT", "", EATS, -1, "bowl", "carried the day last night")
		_b(L, T, 590, 780, ["mend", "sit", "read"][k % 3], ["WORK", "PRAY", "READ_IN"][k % 3], ["repair", "", ""][k % 3], 0, -1, ["", "", "book"][k % 3], "")
		_table(L, c, T, 2)
		_b(L, T, 865, HEAR - 25, ["sit", "pairs", "boards"][k % 3], ["PRAY", "DEBATE", "TALK"][k % 3], "", 0, -1, "", "")
		if at_opening(c, d):
			_b(L, T, HEAR, HEAR_END, c["row"], "PRAY", "", 0, c["cushion"], "", "the Hearing")
		_bowl(L, c, T, "res")
		_evening(L, c, T)


## the Putting Back, of whoever carries: down through the Keepers' Round with nobody else, the packs filled and weighed, and up in a file
func _putting_back(L: Array, c: Dictionary, T: Dictionary) -> void:
	var j: int = int(c["k"]) / 2
	if at_closing(c, int(T["d"])):
		_b(L, T, CLOSE, CLOSE_END - 4, c["row"], "PRAY", "", FIRM, c["cushion"], "", "the Closing")
	else:
		_b(L, T, CLOSE, CLOSE_END + 12, ["sit", "wheels", "lamps"][j % 3], ["PRAY", "KORA", "KNEEL"][j % 3], "", 0, -1, "", "the Closing")
	_b(L, T, BACK - 42, BACK + j / 2, "packs", "WORK", "weigh", FIRM | HOLD, j, "", "the Putting Back")
	_b(L, T, BACK - 32, BACK - 19, "packs", "EAT", "", EATS | PACKED | HOLD, j, "bowl", "the Putting Back")
	_b(L, T, BACK + 60, BACK + 61, "crown", "WORK", "carry", FILE, -1, "pack", "the Putting Back")
	_b(L, T, DAY + 120, DAY + 540, "bed", "SLEEP", "", 0, -1, "", "carried the day last night")


## the lamplighters: a thousand and ninety lamps, in rounds of some fifty; before the Opening, at dusk, and when the Dark falls between
func _lamplighter(L: Array, c: Dictionary, T: Dictionary) -> void:
	var k: int = c["k"]
	var d: int = T["d"]
	var early := posmod(k + d, 2) == 0
	if early:
		_round(L, c, T, 228, k / 2, 11)
		if at_opening(c, d):
			_opening(L, c, T)
		else:
			_b(L, T, 368, 388, _dawn(c, T), "EAT", "", EATS, -1, "bowl", "")
	else:
		if at_opening(c, d):
			_opening(L, c, T)
		else:
			_b(L, T, 368, 388, _dawn(c, T), "EAT", "", EATS, -1, "bowl", "")
	var noon: int = SIT[int(c["sit"])]
	if T["dark"]:
		_b(L, T, 400, 530, "lamp.room", "WORK", "clean", 0, k if k < 6 else -1, "", "")
		_round(L, c, T, 556, k, 21)
		_b(L, T, 655, noon - 25, "lamp.room", "WORK", "clean", 0, k if k < 6 else -1, "", "")
	else:
		_b(L, T, 400, noon - 25, "lamp.room" if k % 3 else "mend", "WORK", "clean" if k % 3 else "repair", 0, k / 3 if k % 3 == 1 and k < 18 else -1, "", "")
	if int(c["sit"]) == 2:
		_b(L, T, 575, 588, "res.eat", "EAT", "", EATS | LATE, -1, "bowl", "a bowl between")
	_table(L, c, T, int(c["sit"]))
	_b(L, T, 862, 960, "lamp.room" if k % 2 else "sit", "WORK" if k % 2 else "PRAY", "clean" if k % 2 else "", 0, -1, "", "")
	_b(L, T, 1002 + (k % 3) * 8, 1020 + (k % 3) * 8, "res.eat", "EAT", "", EATS, -1, "bowl", "the evening bowl")
	_round(L, c, T, int(T["dusk"]) - 25, k, 21)
	_evening(L, c, T)


## twenty-one rounds of rooms; a stop of three minutes a room
const LAMPS := [["cel.lobby", "cel.court", "cel.cross"], ["cel.court", "cel.bath", "cel.sick"], ["ass.hall", "ass.hall", "ass.hall"], ["ass.gallery", "ass.gallery", "rou.s"], ["rou.n", "rou.e", "rou.n"], ["tab.hall", "tab.lavabo", "tab.hall"], ["hal.forty", "hal.forty", "ask.way"],
	["cha.founders", "cha.lamps", "cha.lamps"], ["deb.court", "deb.gallery", "hal.forty"], ["wel.hall", "wel.moss", "tes.hall"], ["rea.hall", "rea.cloaks", "deb.court"], ["sch.board", "sch.l1", "sch.l2"], ["sch.study", "sch.slow", "sch.forms"], ["res.lens", "res.fire", "res.books"],
	["cat.hall", "cat.reading", "cat.hall"], ["sta.one", "sta.two", "cat.hall"], ["doj.floor", "doj.arms", "gar.days"], ["sti.hall", "sti.lobby", "sti.hall"], ["run.east", "run.laundry", "run.lamp"], ["fro.stair", "fro.terrace", "ask.way"], ["rou.w", "rou.sw", "rou.se"]]

func _round(L: Array, c: Dictionary, T: Dictionary, at: int, r: int, n: int) -> void:
	# (before the Opening half of them do two rounds' rooms, the ones people come through first)
	var rows: Array = [LAMPS[r % 21]] if n == 21 else [LAMPS[(r * 2) % 21]]
	var t := at
	_b(L, T, at - 14, at - 9, "lamp.room", "WORK", "clean", 0, -1, "lamp", "fills the can")
	for row: Array in rows:
		for k in row.size():
			_b(L, T, t, t + 4, "room:" + str(row[k]), "RITE", "", 0, k * 7 + r, "lamp", "lights the lamps")
			t += 13


## gardeners in two turns, the orchard's hands all day; forty of them eat at the field hall
func _gardener(L: Array, c: Dictionary, T: Dictionary) -> void:
	var i: int = c["i"]
	var k: int = c["k"]
	var d: int = T["d"]
	var orchard := str(c["calling"]) == "orchard hand"
	if at_opening(c, d):
		_opening(L, c, T)
	else:
		_b(L, T, 350, 370, _dawn(c, T), "EAT", "", EATS, -1, "bowl", "")
	if orchard:
		_b(L, T, 470, 575, "ward.orchard", "WORK", "garden")
		_b(L, T, 580, 594, "ward.hall.f", "EAT", "", EATS, -1, "bowl", "a bowl between")
		_b(L, T, 600, 740, "ward.orchard", "WORK", "garden")
		_b(L, T, 750, 778, "ward.hall.f", "EAT", "", EATS, -1, "bowl", "the field hall")
		if (T["show"] as Dictionary).has(i):
			_look_on(L, T, (T["show"] as Dictionary)[i])
		else:
			_b(L, T, 790, 1015, "ward.orchard", "WORK", "garden")
		_b(L, T, 1020, 1038, "ward.hall.f", "EAT", "", EATS, -1, "bowl", "the evening bowl")
		_evening(L, c, T)
		return
	var r := posmod(k + d, 36)
	if r < 10:      # (all day below, and a bowl in the field hall)
		_b(L, T, 465, 585, "pears", "WORK", "garden", 0, r, "", "")
		_b(L, T, 594, 606, "pears", "EAT", "", EATS | PACKED, r, "bowl", "a bowl between")
		var show: Variant = (T["show"] as Dictionary).get(i)
		_b(L, T, 615, 770 if show == null else 736, "pears", "WORK", "garden", 0, r, "", "")
		_b(L, T, 784 if show == null else 750, 812 if show == null else 778, "ward.hall.f", "EAT", "", EATS, -1, "bowl", "the field hall")
		if show != null:
			_look_on(L, T, show)
		else:
			_b(L, T, 825, 1005, "pears", "WORK", "garden", 0, r, "", "")
		_b(L, T, 1015, 1033, "ward.hall.f", "EAT", "", EATS, -1, "bowl", "the evening bowl")
		_evening(L, c, T)
	elif r < 24:      # (the morning below, and up for the third sitting)
		_b(L, T, 465, 575, "pears", "WORK", "garden", 0, r, "", "")
		_b(L, T, 584, 596, "pears", "EAT", "", EATS | PACKED, r, "bowl", "a bowl between")
		_b(L, T, 605, 720, "pears", "WORK", "garden", 0, r, "", "")
		_table(L, c, T, 2)
		_b(L, T, 868, HEAR - 25, "held.tend" if r % 7 == 0 else "boards", "WORK" if r % 7 == 0 else "TALK", "garden" if r % 7 == 0 else "", 0, -1, "", "")
		if at_opening(c, d):
			_b(L, T, HEAR, HEAR_END, c["row"], "PRAY", "", 0, c["cushion"], "", "the Hearing")
		_bath(L, c, T, 0)
		_bowl(L, c, T, "")
		_evening(L, c, T)
	else:      # (in the house, with the moss, the held garden and the kitchen's greens)
		var j := r - 24
		var am: Array = ["rake", j, "WORK", "garden", "the sand"] if j < 3 else (["moss.tend", j - 3, "WORK", "garden", ""] if j < 6 else (["held.tend", j - 6, "WORK", "garden", ""] if j < 8 else ["larder", -1, "WORK", "carry", ""]))
		var mid: Array = ["moss.tend", j, "WORK", "garden", ""] if j < 3 else (["gar.book", 0, "WORK", "clerk", ""] if j == 3 else (["held.tend", j - 4, "WORK", "garden", ""] if j < 6 else (["larder", -1, "WORK", "carry", ""] if j < 9 else ["gravel", j, "SWEEP", "sweep", ""])))
		_b(L, T, 392 if j < 3 else 400, 545, am[0], am[2], am[3], 0, am[1], "", am[4])
		_b(L, T, 558, 571, "res.eat", "EAT", "", EATS, -1, "bowl", "a bowl between")
		_b(L, T, 585, 775, mid[0], mid[2], mid[3], 0, mid[1], "broom" if mid[0] == "gravel" else "", mid[4])
		_table(L, c, T, 2)
		_b(L, T, 880, 1020, "boards" if j < 5 else ("gar.cushions" if j < 8 else "moss.tend"), "TALK" if j < 5 else ("PRAY" if j < 8 else "WORK"), "" if j < 8 else "garden", 0, -1, "", "")
		_bowl(L, c, T, "")
		_evening(L, c, T)


func _still_sitter(L: Array, c: Dictionary, T: Dictionary) -> void:
	var k: int = c["k"]
	_b(L, T, OPEN, OPEN_TEA, "sit", "PRAY", "", FIRM, k, "", "still")
	_b(L, T, OPEN_TEA + 2, OPEN_TEA + 20, "sit", "EAT", "", EATS | PACKED, k, "bowl", "still")
	_b(L, T, OPEN_TEA + 21, 640, "sit", "PRAY", "", 0, k, "", "still")
	_table(L, c, T, int(c["sit"]))
	_b(L, T, SIT[int(c["sit"])] + 60, 1020, "sit", "PRAY", "", 0, k, "", "still")
	_bowl(L, c, T, "", 1)
	_b(L, T, CLOSE + 5, 1245, "sit", "PRAY", "", 0, k, "", "still")
	_b(L, T, 1250, DAY + 200, "bed", "SLEEP")


# ------------------------------------------------------------------ Tarsḍē: the Great Stillness
## three relays, by the sitting one eats at: while two walk, rest or eat, the third sits
const RELAY := [[[372, 520], [748, 868]], [[522, 648], [870, 1028]], [[650, 786], [1002, CLOSE - 2]]]
const BETWEEN := [[[530, 655], [880, 1040]], [[395, 512], [660, 735], [790, 858], [1062, 1086]], [[395, 640], [860, 944]]]

func _still_day(L: Array, c: Dictionary, T: Dictionary) -> void:
	var i: int = c["i"]
	var d: int = T["d"]
	var w: String = c["calling"]
	match w:
		"healer":
			_healer(L, c, T)
			return
		"cook", "baker":
			_cold(L, c, T)
			return
		"day bearer":
			if posmod(int(c["k"]) + d, 2) == 0:
				_relays(L, c, T, 0, false)
				_putting_back(L, c, T)
				return
		"lamplighter":
			_relays(L, c, T, int(c["sit"]), false)
			_round(L, c, T, 228 if posmod(int(c["k"]) + d, 2) == 0 else int(T["dusk"]) - 20, int(c["k"]) / 2, 11)
			_evening(L, c, T)
			return
	_relays(L, c, T, clampi(int(c["sit"]), 0, 2), true)


func _relays(L: Array, c: Dictionary, T: Dictionary, r: int, evening: bool) -> void:
	var i: int = c["i"]
	var d: int = T["d"]
	if at_opening(c, d) and int(c["cushion"]) >= 0:
		_opening(L, c, T)
	else:
		_b(L, T, 350, 368, _dawn(c, T), "EAT", "", EATS, -1, "bowl", "the Great Stillness")
	for q: Array in RELAY[r]:
		var mine := at_opening(c, d) if int(q[0]) < 800 else at_closing(c, d)
		if int(c["cushion"]) >= 0 and (int(c["trust"]) < 2 or mine and hash01(i, d, int(q[0])) < 0.86):
			_b(L, T, q[0], q[1], c["row"], "PRAY", "", FIRM, c["cushion"], "", "the Great Stillness")
		else:
			_b(L, T, q[0], q[1], "sit", "PRAY", "", 0, -1, "", "the Great Stillness")
	for q: Array in BETWEEN[r]:
		var x := hash01(i, d, int(q[0]) + 1)
		if x < 0.30:
			_b(L, T, q[0], q[1], "wheels", "KORA", "", 0, -1, "", "the Great Stillness")
		elif x < 0.40:
			_b(L, T, q[0], q[1], "boards", "SIT", "", 0, -1, "", "the Great Stillness")
		elif x < 0.48:
			_b(L, T, q[0], q[1], "lamps", "KNEEL", "", 0, -1, "", "the Great Stillness")
		elif x < 0.54:
			_b(L, T, q[0], q[1], "founders", "KNEEL", "", 0, -1, "", "the Great Stillness")
		elif x < 0.60 and int(c["trust"]) >= 2:
			_b(L, T, q[0], q[1], "held", "SIT", "", 0, -1, "", "the Great Stillness")
		elif x < 0.68:
			_b(L, T, q[0], q[1], "sill", "SIT", "", 0, -1, "", "the Great Stillness")
		elif x < 0.78 and int(q[1]) - int(q[0]) > 100 and (int(c["trust"]) >= 2 or int(c["cushion"]) >= 0):      # (one sits on of one's own accord)
			var here := int(c["trust"]) < 2
			_b(L, T, q[0], q[1], c["row"] if here else "sit", "PRAY", "", 0, c["cushion"] if here else -1, "", "the Great Stillness")
		elif int(q[1]) - int(q[0]) > 100:
			_b(L, T, q[0], q[1], "bed", "SIT", "", 0, -1, "", "the Great Stillness")
		else:
			_b(L, T, q[0], q[1], "pairs", "SIT", "", 0, 2 * int(hash01(i, d, 65) * 47.9), "", "the Great Stillness")
	if (T["brass"] as Dictionary).has(i):
		_b(L, T, HALVING - 8, HALVING + 8, "brass", "STAND", "", FIRM | WHOLE, (T["brass"] as Dictionary)[i], "", "the Halving")
	if r == 2:      # (nobody sits down to the Table before half past eleven: there is room at it)
		_b(L, T, 560 + (i % 2) * 24, 574 + (i % 2) * 24, "table" if hash01(i, d, 63) < 0.88 else "res.eat", "EAT", "", EATS | LATE, -1, "bowl", "the Great Stillness")
	_table(L, c, T, r)
	if str(c["role"]) == "novice":
		_b(L, T, 1050 + (int(c["k"]) % 2) * 32, 1068 + (int(c["k"]) % 2) * 32, "mess", "EAT", "", EATS, int(c["k"]) / 2, "bowl", "the evening bowl")
	else:      # (who sits last eats first; three hundred at a time)
		_b(L, T, [1062, 1038, 960][r], [1079, 1055, 977][r], "table", "EAT", "", EATS, -1, "bowl", "the evening bowl")
	if evening:
		_evening(L, c, T)


## the kitchen on Tarsḍē: no fire; what was made on Vensḍē is laid out cold
func _cold(L: Array, c: Dictionary, T: Dictionary) -> void:
	var k: int = c["k"]
	if posmod(k + int(T["w"]), 3) != 0:
		_relays(L, c, T, k % 3, true)
		return
	if k / 3 < 8:
		_b(L, T, 260, OPEN_END - 4, "coppers", "WORK", "cook", FIRM, (k / 3) % 8, "", "the Great Stillness")
	else:
		_opening(L, c, T)
	_b(L, T, 380, 396, "kit.eat" if (k / 3) % 4 == 0 else "table", "EAT", "", EATS, -1, "bowl", "the Great Stillness")
	_b(L, T, 420, 640, "sit", "PRAY", "", 0, -1, "", "the Great Stillness")
	_b(L, T, 664, 800, "cook", "WORK", "cook", 0, k / 3, "", "the Great Stillness")
	_table(L, c, T, 2)
	_b(L, T, 865, 1010, "sit", "PRAY", "", 0, -1, "", "the Great Stillness")
	_b(L, T, 1030, 1100, "cook", "WORK", "cook", 0, k / 3, "", "the Great Stillness")
	_b(L, T, 1086 if (k / 3) % 4 == 0 else 1102, 1100 if (k / 3) % 4 == 0 else 1116, "kit.eat" if (k / 3) % 4 == 0 else "table", "EAT", "", EATS, -1, "bowl", "the evening bowl")
	_evening(L, c, T)


# ------------------------------------------------------------------ the School
## five rooms: the sand (30), evidence (28), the study hall (40 of 48), slow reading (26), the forms (36): a hundred and sixty, and one is in another each lesson
const CLASSES := [["sand", 30, "STUDY", ""], ["evidence", 28, "STUDY", "book"], ["study", 40, "STUDY", "book"], ["slow", 26, "SIT", ""], ["forms", 36, "DRILL", "staff"]]

func _lesson(L: Array, c: Dictionary, T: Dictionary, at: int, to: int, no: int) -> void:
	var x := posmod(int(c["k"]) + no * 34 + int(T["d"]) * 68, 160)
	for q: Array in CLASSES:
		if x < int(q[1]):
			_b(L, T, at, to, q[0], q[2], "", 0, x, q[3], "a lesson")
			return
		x -= int(q[1])


func _novice(L: Array, c: Dictionary, T: Dictionary) -> void:
	var i: int = c["i"]
	var k: int = c["k"]
	var d: int = T["d"]
	var wd: int = T["wd"]
	if T["still"]:
		_relays(L, c, T, 1 if k % 6 == 1 else 0, true)
		return
	_opening(L, c, T)
	# the Garden of Days is swept by twenty-four of them, a different two dozen each day; twelve help in the kitchen, eight sweep the long board
	var r := posmod(k + d * 37, 160)
	if r < 24:
		_b(L, T, 392, 450, "gravel", "SWEEP", "sweep", 0, r, "broom", "sweeps the Garden of Days")
	elif r < 36:
		_b(L, T, 400, 455, "larder" if r < 28 else "hatch", "CARRY", "carry", 0, -1, "basket", "helps in the kitchen")
	elif r < 44:
		_b(L, T, 392, 440, "sweep.board", "SWEEP", "sweep", 0, r - 36, "broom", "")
	else:
		_b(L, T, 392, 455, _books(r - 44), "STUDY" if r < 146 else "TALK", "", 0, -1, "book", "")
	_lesson(L, c, T, 465, 558, 0)
	_lesson(L, c, T, 572, 658, 1)
	_table(L, c, T, 0)
	var show: Variant = (T["show"] as Dictionary).get(i)
	if show != null:
		_look_on(L, T, show)
		_b(L, T, 1056 + (k % 3) * 26, 1073 + (k % 3) * 26, "mess", "EAT", "", EATS, (k / 3 + (k % 3) * 27) % 80, "bowl", "the evening bowl")
		_evening(L, c, T, 1236)
		return
	if r >= 60 and r < 70:      # (eight sweep the long board after the Table, and two see to the brooms)
		_b(L, T, 762, 830, "sweep.board" if r < 68 else "teach.study", "SWEEP", "sweep", 0, r - 60 if r < 68 else r - 68, "broom", "")
	elif r < 110:
		_b(L, T, 770, 855, "boards" if r % 8 == 0 else _books(r), "TALK" if r % 8 == 0 else "STUDY", "", 0, -1, "" if r % 8 == 0 else "book", "")
	else:
		_b(L, T, 765, 850, "sill" if r % 4 == 0 else ("boards" if r % 4 == 1 else "pairs"), "TALK", "", 0, -1, "", "")
	if wd == 1 and r >= 96 and r < 128:
		_b(L, T, 870, 1020, "pairs", "DEBATE", "", 0, -1, "", "the great debate")
	elif wd == 1 and r >= 128 and r < 144:
		_b(L, T, 866, 1020, "undecided", "WATCH", "", 0, -1, "", "the great debate")
	elif wd == 5 and r < 60:
		var j: Array = ["sweep.board", "SWEEP", "sweep", "broom"] if r < 8 else (["gravel", "SWEEP", "sweep", "broom"] if r < 32 else (["wash", "WORK", "launder", ""] if r < 40 else (["mess", "WORK", "polish", ""] if r < 52 else ["study", "WORK", "mend", ""])))
		_b(L, T, 865, 950, j[0], j[1], j[2], 0, -1, j[3], "a clean week")
	elif wd == 6:
		_b(L, T, 868, 985, c["row"], "PRAY", "", FIRM, c["cushion"], "", "the register")
	else:
		_lesson(L, c, T, 868, 936, 3)
		if r % 5 < 2:
			_b(L, T, HEAR, HEAR_END, c["row"], "PRAY", "", FIRM, c["cushion"], "", "the Hearing")
		else:
			_lesson(L, c, T, 937, 1015, 3)
	_bath(L, c, T, 0)
	_b(L, T, 1040 + (k % 3) * 28, 1059 + (k % 3) * 28, "mess", "EAT", "", EATS, (k / 3 + (k % 3) * 27) % 80, "bowl", "the second bread")
	_evening(L, c, T, 1236)


## where a novice sits with a book out of the lessons' hours: under the umbrellas (48), in First Forms (28 of 30), in Evidence (26 of 28); whoever is over talks on the boards
func _books(n: int) -> String:
	n = posmod(n, 116)
	return "study" if n < 48 else ("sand" if n < 76 else ("evidence" if n < 102 else "boards"))


# ------------------------------------------------------------------ the elders, and the Abbot
func _elder(L: Array, c: Dictionary, T: Dictionary) -> void:
	var i: int = c["i"]
	var k: int = c["k"]
	var d: int = T["d"]
	var wd: int = T["wd"]
	if str(c["calling"]) == "abbot":
		_abbot(L, c, T)
		return
	if T["still"]:
		_relays(L, c, T, 0, true)
		return
	_opening(L, c, T)
	var r := posmod(k + d * 5, 39)
	var am: Array = _elders_place(r)
	_b(L, T, 402, 655, am[0], am[1], am[2], 0, am[3], am[4], am[5])
	_table(L, c, T, 0)
	if wd == 4 and k < 10:      # (ten of eleven)
		_b(L, T, 868, 1005, "council", "SIT", "", FIRM | HOLD, k, "", "the Council")
	elif wd == 1 and r % 3 == 0:
		_b(L, T, 866, 1020, "undecided", "WATCH", "", 0, -1, "", "the great debate")
	elif wd == 6:
		_b(L, T, 868, 985, c["row"], "PRAY", "", FIRM, c["cushion"], "", "the register")
	else:
		var pm := _elders_place(posmod(r + 17, 39))
		_b(L, T, 800, 925, pm[0], pm[1], pm[2], 0, pm[3], pm[4], pm[5])
		if r % 2 == 0:
			_b(L, T, HEAR, HEAR_END, c["row"], "PRAY", "", FIRM, c["cushion"], "", "the Hearing")
	_bath(L, c, T, 0)
	_bowl(L, c, T, "", 0)
	_evening(L, c, T, 1240)


func _elders_place(r: int) -> Array:
	if r < 4:
		return ["chronicle", "WORK", "copy", r, "", ""]
	if r < 10:
		return ["chroniclers", "WORK", "copy", r - 4, "", ""]
	if r < 16:
		return ["listeners", "WATCH", "", r - 10, "", "testimony"]
	if r < 20:
		return ["wheels", "KORA", "", -1, "", "a hundred and eight times round"]
	if r < 23:
		return ["hours", "WORK", "repair", r - 20, "", ""]
	if r < 29:
		return ["sit", "PRAY", "", -1, "", "still"]
	if r < 31:
		return ["orders", "STUDY", "", -1, "book", ""]
	if r == 31:
		return ["dee.keep", "WORK", "clerk", 0, "", ""]
	if r < 34:      # (two of the eight windows at the top)
		return ["watch.east", "WATCH", "", r - 32, "", "looks out"]
	if r < 35:
		return ["obs.desk", "WORK", "clerk", 0, "", ""] if _room_at("obs.desk") > 0 else ["elder.rooms", "STUDY", "", -1, "", ""]
	if r < 37:
		return ["held", "SIT", "", -1, "", ""]
	return ["bees" if r == 37 and _room_at("bees") > 0 else "lost", "SIT", "", -1, "", ""]


func _room_at(key: String) -> int:
	var q: Dictionary = (P.get("places") as Dictionary).get(key, {})
	return (q["seats"] as PackedInt32Array).size() if not q.is_empty() else 0


func _abbot(L: Array, c: Dictionary, T: Dictionary) -> void:
	var wd: int = T["wd"]
	var d: int = T["d"]
	_opening(L, c, T)
	if not T["still"]:
		_b(L, T, 404, 407, "room:abb.blue", "STAND", "", FIRM | WHOLE, 0, "", "one breath")
	if T["still"]:
		_b(L, T, 372, 520, c["row"], "PRAY", "", 0, c["cushion"], "", "the Great Stillness")
		_table(L, c, T, 0)
		_b(L, T, 748, 868, c["row"], "PRAY", "", 0, c["cushion"], "", "the Great Stillness")
		_b(L, T, 880, 1040, "wheels", "KORA", "", 0, -1, "", "the Great Stillness")
	elif wd == 4 or (T["gifts"] and wd == 5):      # (audiences: down in the Hall of Welcome, where anybody may come)
		_b(L, T, 480, 640, "wel.seat", "TALK", "", FIRM | HOLD, 0, "", "audiences")
		_table(L, c, T, 0)
		_b(L, T, 850, 1024 if wd == 4 else 1010, "abb.study" if wd == 4 else "wel.seat", "TALK", "", 0, 0, "", "operatives report" if wd == 4 else "the Gifts")
	else:
		_b(L, T, 412, 560, "abb.study", "WORK", "copy", 0, 0, "", "")
		_b(L, T, 565, 640, "abb.balcony", "WATCH", "", 0, 0, "", "")
		if wd == 6 or T["gifts"] and wd == 0:
			_b(L, T, SIT[0], SIT[0] + SIT_MIN, "table", "EAT", "", EATS | FIRM, -1, "bowl", "the Table")
		else:
			_b(L, T, 700, 730, "abb.study", "EAT", "", EATS, 0, "bowl", "")
		_b(L, T, 800, 915, "abb.study", "READ_IN", "", 0, 0, "", "")
	if wd in [0, 1, 2, 5]:
		_b(L, T, HEAR, HEAR_END, c["row"], "PRAY", "", FIRM, c["cushion"], "", "the Hearing")
	_bowl(L, c, T, "", 0)
	_b(L, T, CLOSE, CLOSE_END, c["row"], "PRAY", "", FIRM, c["cushion"], "", "the Closing")
	if posmod(d, 9) == 4:      # (one night in nine beside the wheel)
		_b(L, T, 1320, DAY + 165, "glass.sit", "SIT", "", 0, 0, "", "one night in nine")
		_b(L, T, 1424, 1436, "glass.sit", "EAT", "", EATS | PACKED, 0, "bowl", "one night in nine")
	else:
		_b(L, T, BED, DAY + 200, "bed", "SLEEP")


# ------------------------------------------------------------------ those of the road, and who teaches them
func _operative(L: Array, c: Dictionary, T: Dictionary) -> void:
	var i: int = c["i"]
	var d: int = T["d"]
	var wd: int = T["wd"]
	var j: int = (T["home"] as Dictionary)[i]
	if j == -1:
		_b(L, T, 0, DAY, "abroad", "WALK", "", HOLD, -1, "", "on the road")
		return
	if j == -2:      # (goes with the market's last carts)
		_opening(L, c, T)
		_b(L, T, 405, 560, "wardrobe", "WORK", "mend", 0, -1, "", "is given another name and a coat")
		_table(L, c, T, 2)
		_b(L, T, 860, DAY, "abroad", "WALK", "", 0, -1, "pack", "goes")
		return
	if j == -3:
		_b(L, T, 0, 700, "abroad", "WALK", "", HOLD, -1, "", "on the road")
		_b(L, T, 880, 1010, "orders", "WORK", "copy", 0, -1, "pack", "has come home, and writes it down")
		_bowl(L, c, T, "", 2)
		_evening(L, c, T)
		return
	var r := posmod(j + int(T["w"]) * 7, 50)
	if r < 12:      # (the radio: three watches of four; it does not keep Tarsḍē)
		var s := r % 4
		match r / 4:
			0:
				_b(L, T, 298, 766, "radio", "WORK", "clerk", FIRM | HOLD, s, "", "listens")
				_b(L, T, 312 + s * 12, 324 + s * 12, "radio", "EAT", "", EATS | HOLD, s, "bowl", "listens")
				_b(L, T, 540, 552, "radio", "EAT", "", EATS | HOLD, s, "bowl", "listens")
				_table(L, c, T, 2)
				_b(L, T, 880, 1000, "sit", "PRAY", "", 0, -1, "", "still")
				_bowl(L, c, T, "", 0)
				_b(L, T, 1190, DAY + 200, "bed", "SLEEP")
			1:
				if at_opening(c, d):
					if int(c["cushion"]) >= 0:
						_opening(L, c, T)
					else:
						_b(L, T, 400, 420, "res.eat", "EAT", "", EATS, -1, "bowl", "")
				_b(L, T, 440, 650, "orders" if s < 2 else "floor", "STUDY" if s < 2 else "DRILL", "", 0, -1, "book" if s < 2 else "staff", "")
				_table(L, c, T, 0)
				_b(L, T, 762, 1238, "radio", "WORK", "clerk", FIRM | HOLD, s, "", "listens")
				_b(L, T, 1060, 1074, "radio", "EAT", "", EATS | HOLD, s, "bowl", "listens")
				_b(L, T, 1290, DAY + 200, "bed", "SLEEP")
			_:
				_b(L, T, 330, 745, "bed", "SLEEP")
				_table(L, c, T, 2)
				_b(L, T, 880, 1010, "map", "WORK", "clerk", 0, -1, "", "")
				_bowl(L, c, T, "", 1)
				_b(L, T, 1235, DAY + 304, "radio", "WORK", "clerk", FIRM | HOLD, s, "", "listens")
				_b(L, T, DAY + 30, DAY + 44, "radio", "EAT", "", EATS | HOLD, s, "bowl", "listens")
		return
	if T["still"]:
		_relays(L, c, T, int(c["sit"]), true)
		return
	if int(c["cushion"]) < 0:
		_b(L, T, 366, 386, _dawn(c, T), "EAT", "", EATS, -1, "bowl", "")
	else:
		_opening(L, c, T)
	var show: Variant = (T["show"] as Dictionary).get(i)
	var sit: int = c["sit"]
	var am: Array = []
	if r < 16:
		am = ["map", "WORK", "clerk", ""]
	elif r < 21:
		am = ["draw", "WORK", "draw", ""]
	elif r < 23:
		am = ["wardrobe", "WORK", "mend", ""]
	elif r < 41:
		am = ["floor", "DRILL", "", "staff"]
	elif r < 47:
		am = ["orders", "STUDY", "", "book"]
	else:
		am = ["peoples", "STUDY", "", "book"]
	if show != null:
		_b(L, T, 420, 590, "floor", "DRILL", "", 0, -1, "staff", "for the demonstration")
		_b(L, T, 695, 720, "han.eat", "EAT", "", EATS, -1, "bowl", "")
		_look_on(L, T, show)
		_bowl(L, c, T, "", 2)
		_evening(L, c, T)
		return
	var end: int = SIT[sit] - 45
	if sit == 2:
		var hk: String = "mess" if am[0] == "floor" else "res.eat"
		var off := int(ceil(_far(_middle(am[0], c), _middle(hk, c)) * 1.2)) + 3
		if off <= 18:
			_b(L, T, 420, 586 - off, am[0], am[1], am[2], 0, -1, am[3], "")
			_b(L, T, 586, 598, hk, "EAT", "", EATS, -1, "bowl", "a bowl between")
			_b(L, T, 598 + off, end, am[0], am[1], am[2], 0, -1, am[3], "")
		else:
			_b(L, T, 420, 584, am[0], am[1], am[2], 0, -1, am[3], "")
			_b(L, T, 584, 596, am[0], "EAT", "", EATS | PACKED, -1, "bowl", "a bowl between")
			_b(L, T, 597, end, am[0], am[1], am[2], 0, -1, am[3], "")
	else:
		_b(L, T, 420, end, am[0], am[1], am[2], 0, -1, am[3], "")
	_table(L, c, T, sit)
	if wd == 4 and r >= 23 and r < 31:
		_b(L, T, 868 + (r - 23) * 14, 908 + (r - 23) * 14, "abb.ante", "SIT", "", 0, -1, "", "waits to report")
		_b(L, T, 909 + (r - 23) * 14, 922 + (r - 23) * 14, "abb.guest", "TALK", "", 0, -1, "", "reports")
	elif wd == 4 and r >= 31 and r < 37:
		_b(L, T, 876, 1003, "chr.hear", "SIT", "", 0, r - 31, "", "heard by the Council")
	else:
		var pm := [["orders", "WORK", "copy", ""], ["floor", "DRILL", "", "staff"], ["map", "WORK", "clerk", ""], ["listeners", "WATCH", "", ""], ["peoples", "STUDY", "", "book"], ["sit", "PRAY", "", ""]][posmod(r + d, 6)] as Array
		_b(L, T, 880, 1015, pm[0], pm[1], pm[2], 0, -1, pm[3], "")
	_bath(L, c, T, 0)
	_bowl(L, c, T, "")
	_evening(L, c, T)


func _master(L: Array, c: Dictionary, T: Dictionary) -> void:
	var k: int = c["k"]
	_b(L, T, 312 + (k / 4) * 19, 329 + (k / 4) * 19, "masters.room", "EAT", "", EATS | PACKED, k % 4, "bowl", "")
	_b(L, T, 352, 400, "floor.edge", "SIT", "", 0, k, "", "")
	if T["still"]:
		_b(L, T, 402, 655, "sit", "PRAY", "", 0, -1, "", "the Great Stillness")
		_table(L, c, T, 0)
		_b(L, T, 760, 1010, "sit", "PRAY", "", 0, -1, "", "the Great Stillness")
	else:
		if k < 4:
			_b(L, T, 415, 655, "floor", "DRILL", "", 0, k, "staff", "teaches")
		elif k < 6:
			_b(L, T, 430, 650, "teach.forms", "DRILL", "", 0, k - 4, "staff", "teaches")
		else:
			_b(L, T, 430, 650, "staves", "WORK", "polish", 0, k - 6, "", "")
		var show: Variant = (T["show"] as Dictionary).get(c["i"])
		_table(L, c, T, 0)
		if show != null:
			_look_on(L, T, show)
		else:
			_b(L, T, 865, 1010, "floor", "DRILL", "", 0, k, "staff", "teaches")
	_bowl(L, c, T, "", 1)
	if k % 2 == 0:
		_b(L, T, 1130, 1225, "masters.room", "TALK", "", 0, k % 4, "", "")
	else:
		_b(L, T, 1130, 1225, "sit", "PRAY", "", 0, -1, "", "")
	_b(L, T, 1240, DAY + 200, "bed", "SLEEP")


## the demonstration of arms: on the drill ground from two until four, or on the Floor when it is wet
func _look_on(L: Array, T: Dictionary, show: Array) -> void:
	var key: String = show[0]
	var s: int = show[1]
	if wet:
		key = {"ring": "floor", "masters": "floor", "tiers": "floor.edge", "paving": "floor.edge"}[key]
		s = -1
	var act := "DRILL" if show[0] in ["ring", "masters"] else "WATCH"
	_b(L, T, 836 if act == "DRILL" else 838, 960, key, act, "master" if show[0] == "masters" else "", FIRM | HOLD, s, "staff" if show[0] == "ring" else "", "the drum" if show[0] == "masters" and s == 7 else "the demonstration of arms")


# ------------------------------------------------------------------ the keepers
func _keeper(L: Array, c: Dictionary, T: Dictionary) -> void:
	var q := keeper(c, T)
	var w: int = q[0]
	var s: int = q[1]
	var post := "wheel" if s < 2 else "kee.warden"
	var ps := s if s < 2 else 0
	var act := "WATCH"
	match w:
		0:      # midnight to six; and before it the night's weighing
			_b(L, T, -4, 366, post, act, "", FIRM | HOLD, ps, "", "the wheel")
			_b(L, T, 180, 194, post, "EAT", "", EATS | PACKED | HOLD, ps, "bowl", "the wheel")
			_b(L, T, 416, 434, "kee.eat", "EAT", "", EATS, -1, "bowl", "")
			_b(L, T, 444, 782, "bed", "SLEEP")
			_b(L, T, 790, 808, "kee.eat", "EAT", "", EATS, -1, "bowl", "")
			if s == 1:
				_b(L, T, 812, 826, "kee.lamps", "WORK", "polish", LATE)
			_b(L, T, 818 if s != 1 else 830, 945, ["kee.weigh", "kee.sealed", "kee.watches" if int(T["d"]) % 2 else "kee.loom"][s], ["WORK", "SIT", "WORK"][s], ["weigh", "", "repair" if int(T["d"]) % 2 else "mend"][s], 0, 0 if s == 1 else -1, "", "")
			_b(L, T, HEAR, CLOSE - 10, "kee.watches", "WORK", "repair", 0, -1, "", "winds the watches")
			_b(L, T, 1140, 1158, "kee.eat", "EAT", "", EATS, -1, "bowl", "")
			if s < 2:
				_b(L, T, 1212, 1322, "glass.sit", "SIT", "", 0, -1, "", "")
				_b(L, T, 1300, 1312, "glass.sit", "EAT", "", EATS | PACKED, -1, "bowl", "")
				_b(L, T, BACK - 50, BACK + 8, "scoops", "WORK", "weigh", FIRM, ps, "", "the Putting Back")
			else:
				_b(L, T, 1168, 1262, "kee.sealed", "SIT", "", 0, 0, "", "")
				_b(L, T, 1268, 1286, "kee.eat", "EAT", "", EATS, -1, "bowl", "")
				_b(L, T, BACK - 60, BACK + 3, "kee.book", "WORK", "clerk", FIRM, 0, "", "the Putting Back")
		1:      # six to noon
			_b(L, T, 74, 92, "kee.eat", "EAT", "", EATS, -1, "bowl", "")
			_b(L, T, 102, 268, ["kee.watches", "kee.weigh", "kee.sealed"][s], ["WORK", "WORK", "SIT"][s], ["repair", "weigh", ""][s], 0, 0 if s == 2 else -1, "", "")
			_b(L, T, 280, 298, "kee.eat", "EAT", "", EATS, -1, "bowl", "")
			_b(L, T, 358, 726, post, act, "", FIRM | HOLD, ps, "", "the wheel")
			_b(L, T, 540, 552, post, "EAT", "", EATS | PACKED | HOLD, ps, "bowl", "the wheel")
			_b(L, T, 776, 794, "kee.eat", "EAT", "", EATS, -1, "bowl", "")
			_b(L, T, 804, 1142, "bed", "SLEEP")
			_b(L, T, 1150, 1168, "kee.eat", "EAT", "", EATS, -1, "bowl", "")
			if s == 0:
				_b(L, T, 1178, 1200, "room:kee.cistern", "WORK", "clean", FIRM, 0, "jar", "the eleven lamps")
			_b(L, T, 1184 if s else 1208, 1420, ["kee.weigh", "kee.watches", "kee.loom"][s], "WORK", ["weigh", "repair", "mend"][s], 0, -1, "", "")
		2:      # noon to six
			_b(L, T, 70, 88, "kee.eat", "EAT", "", EATS, -1, "bowl", "")
			_b(L, T, 98, 326, ["kee.sealed", "kee.watches", "kee.weigh"][s], ["SIT", "WORK", "WORK"][s], ["", "repair", "weigh"][s], 0, 0 if s == 0 else -1, "", "")
			_b(L, T, 338, 356, "kee.eat", "EAT", "", EATS, -1, "bowl", "")
			if s == 2:      # (the fourth Stack has a chair for somebody who is not reading)
				_b(L, T, 370, 612, "strange" if int(T["d"]) % 2 else "cages", "WATCH" if int(T["d"]) % 2 else "STUDY", "", 0, -1, "", "")
			else:
				_b(L, T, 366, 615, ["kee.weigh", "kee.watches"][s], "WORK", ["weigh", "repair"][s], 0, -1, "", "")
			_b(L, T, 630, 648, "kee.eat", "EAT", "", EATS, -1, "bowl", "")
			_b(L, T, 718, 1086, post, act, "", FIRM | HOLD, ps, "", "the wheel")
			_b(L, T, 890, 902, post, "EAT", "", EATS | PACKED | HOLD, ps, "bowl", "the wheel")
			_b(L, T, 1136, 1154, "kee.eat", "EAT", "", EATS, -1, "bowl", "")
			_b(L, T, 1164, DAY + 62, "bed", "SLEEP")
		_:      # six to midnight
			_b(L, T, 430, 448, "kee.eat", "EAT", "", EATS, -1, "bowl", "")
			if s == 2:      # (one of the three has the turn beside the sun-turner: as high as the house goes, and in the evening as low as it goes)
				_b(L, T, 550, 805, "turner", "WATCH", "", 0, 0, "", "the sun-turner")
				_b(L, T, 665, 679, "turner", "EAT", "", EATS | PACKED, 0, "bowl", "the sun-turner")
			else:
				_b(L, T, 458, 640, "kee.weigh" if s else "kee.sealed", "WORK" if s else "SIT", "weigh" if s else "", 0, -1 if s else 0, "", "")
				_b(L, T, 650, 668, "kee.eat", "EAT", "", EATS, -1, "bowl", "")
				if s == 0:
					_b(L, T, 686, 790, "nets", "WATCH", "", 0, -1, "", "")
					_b(L, T, 804, 940, "kee.watches", "WORK", "repair", 0, -1, "", "")
					_b(L, T, HEAR, 994, "kee.watches", "WORK", "repair", 0, -1, "", "winds the watches")
				else:
					_b(L, T, 676, 688, "kee.register", "WORK", "clerk", LATE)
					_b(L, T, 692, 940, "kee.loom" if int(T["d"]) % 2 else "kee.watches", "WORK", "mend" if int(T["d"]) % 2 else "repair", 0, -1, "", "")
			_b(L, T, 1002, 1020, "kee.eat", "EAT", "", EATS, -1, "bowl", "")
			_b(L, T, 1078, DAY + 6, post, act, "", FIRM | HOLD, ps, "", "the wheel")
			_b(L, T, 1290, 1302, post, "EAT", "", EATS | PACKED | HOLD, ps, "bowl", "the wheel")
			_b(L, T, DAY + 54, DAY + 72, "kee.eat", "EAT", "", EATS, -1, "bowl", "")
			_b(L, T, DAY + 82, DAY + 422, "bed", "SLEEP")


# ------------------------------------------------------------------ the watch
func _warden(L: Array, c: Dictionary, T: Dictionary) -> void:
	var i: int = c["i"]
	var d: int = T["d"]
	var q := warden(c, T)
	var w: int = q[0]
	var p: int = q[1]
	var show: Variant = (T["show"] as Dictionary).get(i)
	var post: Array = POSTS[p] if p >= 0 else []
	var far: int = post[3] if p >= 0 else 0
	var up: bool = p >= 0 and post[4]
	var on: Array = WATCHES[w]
	if p < 0:      # (not on duty: sleeps when the others of the watch do, and drills)
		match w:
			0:
				_b(L, T, 20, 420, "bed", "SLEEP")
		_b(L, T, 440, 462, "ward.hall.w", "EAT", "", EATS, -1, "bowl", "")
		if not T["still"]:
			_b(L, T, 545, 640, "bouts" if i % 3 else "avenue", "DRILL" if i % 3 else "WALK", "", 0, -1, "staff" if i % 3 else "", "off the watch")
		else:
			_b(L, T, 545, 640, "water", "SIT", "", 0, -1, "", "the Great Stillness")
		_b(L, T, 735 + (i % 2) * 30, 760 + (i % 2) * 30, "ward.hall.w", "EAT", "", EATS, -1, "bowl", "")
		if show != null:
			_look_on(L, T, show)
		else:
			_b(L, T, 850, 990, "ward.barracks", "WORK", "polish", 0, -1, "", "off the watch")
		_b(L, T, 1085, 1108, "ward.hall.w", "EAT", "", EATS, -1, "bowl", "the evening bowl")
		_b(L, T, 1250, DAY + (200 if w != 0 else 420), "bed", "SLEEP")
		return
	var key: String = post[0]
	var s: int = post[1]
	if int(T["wd"]) == 0 and w == 1 and key == "road" and s == 1:      # (Manḍē: beside the scales, while there are carts)
		key = "scale.watch"
		s = 0
	match w:
		0:      # a quarter past midnight to six
			_b(L, T, 11, 367, key, "GUARD", "", FIRM | HOLD, s, "staff", "the watch")
			_b(L, T, 140 + (i % 4) * 8, 151 + (i % 4) * 8, key, "EAT", "", EATS | PACKED | HOLD, s, "bowl", "the watch")
			_b(L, T, 372 + far, 394 + far, "ward.hall.w", "EAT", "", EATS, -1, "bowl", "")
			_b(L, T, 520, 690, "ward.barracks", "WORK", "polish", 0, -1, "", "off the watch")
			_b(L, T, 760, 784, "ward.hall.w", "EAT", "", EATS, -1, "bowl", "")
			_b(L, T, 850, 1290 - far, "bed", "SLEEP")
			_b(L, T, 1312 - far, 1334 - far, "ward.hall.w", "EAT", "", EATS, -1, "bowl", "")
			var next := warden(c, day(d + 1))
			if int(next[1]) < 0 or int(next[0]) != 0:
				_b(L, T, 1350, DAY + 200, "bed", "SLEEP")
		1:      # six to half past twelve
			_b(L, T, 330 - far, 348 - far, "ward.hall.w", "EAT", "", EATS, -1, "bowl", "")
			_b(L, T, 356, 757, key, "GUARD", "", FIRM | HOLD, s, "staff", "the watch")
			_b(L, T, 560 + (i % 4) * 8, 571 + (i % 4) * 8, key, "EAT", "", EATS | PACKED | HOLD, s, "bowl", "the watch")
			if up:
				_table(L, c, T, 2)
			else:
				_b(L, T, 775 + far, 800 + far, "ward.hall.w", "EAT", "", EATS, -1, "bowl", "")
			_b(L, T, 960, 1070, "ward.barracks", "WORK", "polish", 0, -1, "", "off the watch")
			_b(L, T, 1095, 1116, "ward.hall.w", "EAT", "", EATS, -1, "bowl", "the evening bowl")
			_b(L, T, 1200 - far, DAY + 312 - far, "bed", "SLEEP")
		2:      # half past twelve to six
			_b(L, T, 480, 502, "ward.hall.w", "EAT", "", EATS, -1, "bowl", "")
			if up:
				_table(L, c, T, 0)
			else:
				_b(L, T, 520, 610, "posts" if s == 0 else "avenue", "DRILL" if s == 0 else "WALK", "", 0, -1, "staff" if s == 0 else "", "off the watch")
				_b(L, T, 690, 714, "ward.hall.w", "EAT", "", EATS, -1, "bowl", "")
			_b(L, T, 748, 1087, key, "GUARD", "", FIRM | HOLD, s, "staff", "the watch")
			if not up:      # (it is a long way down to the wardens' table after it)
				_b(L, T, 930 + (i % 4) * 8, 941 + (i % 4) * 8, key, "EAT", "", EATS | PACKED | HOLD, s, "bowl", "a bowl between")
			if up:
				_b(L, T, 1108, 1126, "table", "EAT", "", EATS, -1, "bowl", "the evening bowl")
			else:
				_b(L, T, 1100 + far, 1122 + far, "ward.hall.w", "EAT", "", EATS, -1, "bowl", "the evening bowl")
			_b(L, T, 1290, DAY + 460, "bed", "SLEEP")
		_:      # six to a quarter past midnight
			_b(L, T, 520, 542, "ward.hall.w", "EAT", "", EATS, -1, "bowl", "")
			if not up:
				_b(L, T, 590, 680, "posts" if s == 0 else "avenue", "DRILL" if s == 0 else "WALK", "", 0, -1, "staff" if s == 0 else "", "off the watch")
			if up:
				_table(L, c, T, 2)
				_b(L, T, 880, 1000, "floor" if not T["still"] else "sit", "DRILL" if not T["still"] else "PRAY", "", 0, -1, "staff" if not T["still"] else "", "off the watch")
				_b(L, T, 1032, 1048, "table", "EAT", "", EATS, -1, "bowl", "the evening bowl")
			else:
				_b(L, T, 770, 794, "ward.hall.w", "EAT", "", EATS, -1, "bowl", "")
				_b(L, T, 1075 - far, 1093 - far, "ward.hall.w", "EAT", "", EATS, -1, "bowl", "the evening bowl")
			_b(L, T, 1076, DAY + 22, key, "GUARD", "", FIRM | HOLD, s, "staff", "the watch")
			_b(L, T, 1290 + (i % 4) * 8, 1301 + (i % 4) * 8, key, "EAT", "", EATS | PACKED | HOLD, s, "bowl", "the watch")
			_b(L, T, DAY + 60, DAY + 495, "bed", "SLEEP")


# ------------------------------------------------------------------ the lay: they live in the ward, and climb
func _lay(L: Array, c: Dictionary, T: Dictionary) -> void:
	var i: int = c["i"]
	var k: int = c["k"]
	var d: int = T["d"]
	var wd: int = T["wd"]
	var w: String = c["calling"]
	var q: Dictionary = (P.get("CALLINGS") as Dictionary)[w]
	var late := posmod(k + int(T["w"]), 2) == 1
	if T["still"] and w != "scullion":      # (nobody works. One sits by the water, or at home. The ward's cooks are up again at four)
		_b(L, T, 430 + k % 30, 452 + k % 30, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "the Great Stillness")
		if k % 3 == 0:
			_b(L, T, 560, 690, ["water", "pears", "steps", "bridge"][(k / 3) % 4], "SIT" if (k / 3) % 4 != 1 else "STAND", "", 0, -1, "", "the Great Stillness")
		_b(L, T, 760 + (k % 3) * 25, 782 + (k % 3) * 25, "ward.hall.h" if k % 2 else "ward.hall.m", "EAT", "", EATS, -1, "bowl", "the Great Stillness")
		_b(L, T, 1070 + (k % 3) * 24, 1090 + (k % 3) * 24, "ward.hall.h" if k % 2 else "ward.hall.m", "EAT", "", EATS, -1, "bowl", "the Great Stillness")
		_b(L, T, 1180 if w == "ward cook" and k % 3 == 0 else 1255, DAY + (225 if w == "ward cook" and k % 3 == 0 else (262 if w in ["launderer", "lamp hand"] else 280)), "bed", "SLEEP")
		return
	match w:
		"porter":      # three turns: thirty kilograms from the barn to the kitchen, from the kitchen to whoever eats
			var t := k % 3
			var from: int = [330, 420, 600][t]
			_b(L, T, from - 62, from - 44, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "")
			_b(L, T, from, 660 if t < 2 else 665, "han.rest", "CARRY", "carry", LOADS, -1, "", "carries")
			if t < 2:
				_b(L, T, 575, 588, "han.eat", "EAT", "", EATS | LATE, -1, "bowl", "a bowl between")
				_table(L, c, T, int(c["sit"]))
				_b(L, T, 865, 990 if t == 0 else 1045, "han.rest", "CARRY", "carry", LOADS, -1, "", "carries")
				_b(L, T, 1052 + (k % 2) * 26, 1070 + (k % 2) * 26, "han.eat", "EAT", "", EATS, -1, "bowl", "the evening bowl")
			else:
				_table(L, c, T, int(c["sit"]))
				_b(L, T, 865, 1080, "han.rest", "CARRY", "carry", LOADS, -1, "", "carries")
				_b(L, T, 1088, 1106, "han.eat", "EAT", "", EATS, -1, "bowl", "the evening bowl")
			_b(L, T, 1235 if t else 1200, DAY + from - 72, "bed", "SLEEP")
			return
		"scullion":
			_b(L, T, 330 if not late else 440, 348 if not late else 458, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "")
			if not late:
				_b(L, T, 445, 658 if int(c["sit"]) == 0 else 780, "scull", "WORK", "clean", 0, -1, "", "")
				if int(c["sit"]) != 0:
					_b(L, T, 620, 631, "kit.eat", "EAT", "", EATS, -1, "bowl", "a bowl between")
				_table(L, c, T, int(c["sit"]))
				_b(L, T, 738 if int(c["sit"]) == 0 else 850, 935, "scull" if k % 2 else "dryers", "WORK", "clean", 0, 4 + (k / 2) % 4 if k % 2 else -1, "", "")
				_b(L, T, 1050 + (k % 3) * 22, 1070 + (k % 3) * 22, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "the evening bowl")
				_b(L, T, 1225, DAY + 318, "bed", "SLEEP")
			else:
				_b(L, T, 560, 672 if int(c["sit"]) == 0 else 780, "dryers", "WORK", "clean", 0, -1, "", "")
				if int(c["sit"]) != 0:
					_b(L, T, 634, 646, "kit.eat", "EAT", "", EATS, -1, "bowl", "a bowl between")
				_table(L, c, T, int(c["sit"]))
				_b(L, T, 738 if int(c["sit"]) == 0 else 850, 1145, "scull" if k % 2 else "dryers", "WORK", "clean", 0, 4 + (k / 2) % 4 if k % 2 else -1, "", "")
				_b(L, T, 1105 + (k % 3) * 13, 1116 + (k % 3) * 13, "kit.eat", "EAT", "", EATS, -1, "bowl", "the evening bowl")
				_b(L, T, 1262, DAY + 425, "bed", "SLEEP")
			return
		"ward cook", "stable hand", "trader", "ward craftsman":
			var place: String = (q["at"] as Array)[0]
			var hall: String = {"ward cook": "ward.hall.h", "stable hand": "ward.hall.f"}.get(w, "ward.hall.m")
			var first: bool = w == "ward cook" and k % 3 == 0      # (they light the first fire, and sleep in the afternoon)
			if first:
				_b(L, T, 243, 372, place, "WORK", str(q["work"]))
			_b(L, T, 350 + (k % 3) * 24 + (26 if first else 0), 370 + (k % 3) * 24 + (26 if first else 0), "ward.hall.h" if w != "trader" else "ward.hall.m", "EAT", "", EATS, -1, "bowl", "")
			_b(L, T, 430, 700 + (k % 3) * 24, place, "WORK", str(q["work"]))
			_b(L, T, 705 + (k % 3) * 28, 729 + (k % 3) * 28, hall, "EAT", "", EATS, -1, "bowl", "")
			if first:
				_b(L, T, 760, 860, "bed", "SLEEP", "", 0, -1, "", "was up before the clapper")
				_b(L, T, 900, 1052, place, "WORK", str(q["work"]))
			elif (T["show"] as Dictionary).has(i):
				_look_on(L, T, (T["show"] as Dictionary)[i])
			else:
				_b(L, T, 800, 1030 if wd != 5 else 1060, place, "WORK", str(q["work"]))
			_b(L, T, 1062 + (k % 3) * 24, 1082 + (k % 3) * 24, hall if hall != "ward.hall.f" else "ward.hall.h", "EAT", "", EATS, -1, "bowl", "the evening bowl")
			_b(L, T, 1180 if first else 1255, DAY + (225 if first else 300), "bed", "SLEEP")
			return
	# those who work under the house, in the Run and on the stairs: down to the works' hall at noon, or up to the Table
	var own := bench(c, T)
	if own[0] == "":
		own = _round_job(w, k, d) if c["role"] == "artisan" else ([["wash", -1], ["linen", -1], ["polish", -1]][k % 3] if w in ["launderer", "lamp hand"] else [["sweep.stair", -1], ["sweep.foot", -1], ["polish", -1]][k % 3])
	if w == "barn hand":
		own = ["unload", k, LOADS, "the tithe"] if wd == 0 and k < 6 else ["bins", k, LOADS, "the tithe" if wd == 0 else ""]
	var uphill := w in ["launderer", "lamp hand"]
	var start: int = 446 if uphill else 405
	if w == "barn hand" and wd == 0:
		start = 385
	var eats: int = (280 if uphill else start - 85) + (k % 4) * 4
	_b(L, T, eats, eats + 19, "ward.hall.h" if k % 2 else "ward.hall.m", "EAT", "", EATS, -1, "bowl", "")
	if q.has("up") and int(c["sit"]) >= 0:
		var sit: int = c["sit"]
		_work(L, c, T, start, int(SIT[sit]) - 25, own)
		_table(L, c, T, sit)
		_work(L, c, T, int(SIT[sit]) + 60, 965 if uphill else 985, own)
	else:
		var t2 := k % 2
		var noon := 705 + t2 * 35
		_work(L, c, T, start, noon - 6, own)
		if w in ["barn hand", "hall cook"]:
			_b(L, T, 540 + (k % 2) * 32, 552 + (k % 2) * 32, "han.eat", "EAT", "", EATS | LATE, -1, "bowl", "a bowl between")
		_b(L, T, noon, noon + 28, "han.eat", "EAT", "", EATS, -1, "bowl", "the works' hall")
		_work(L, c, T, noon + 34, 1015, own)
	_b(L, T, 1066 + (k % 3) * 22, 1086 + (k % 3) * 22, "ward.hall.h" if k % 2 else "ward.hall.m", "EAT", "", EATS, -1, "bowl", "the evening bowl")
	_b(L, T, 1250 if not uphill else 1205, DAY + (start - 95 if not uphill else 262), "bed", "SLEEP")


## one a day to a room: a hinge, a step, a pane
const JOBS := {"carpenter": ["room:cel.lobby", "room:sch.board", "room:tab.hall", "room:run.east", "room:cel.court", "room:sch.study", "room:deb.court", "room:rea.hall", "room:hal.forty", "room:cel.cross", "room:run.laundry", "room:ask.way"],
	"mason": ["room:rou.n", "room:fro.avenue", "room:deb.gallery", "room:cel.bath", "room:fro.road", "room:hal.forty", "room:rou.e", "room:wel.moss", "room:run.south", "room:cha.founders"],
	"smith": ["ward.stables", "room:run.lamp", "ward.market", "room:kit.bake", "ward.stables", "ward.market"], "block cutter": ["ward.market", "hang", "ward.market", "ward.market"]}

func _round_job(w: String, k: int, d: int) -> Array:
	var row: Array = JOBS.get(w, ["ward.market"])
	var at: String = row[posmod(k * 5 + d * 7, row.size())]
	return [at, -1, -1, "", "WORK", "repair", ""] if at.begins_with("room:") else [at, -1]


func _scholar(L: Array, c: Dictionary, T: Dictionary) -> void:
	var i: int = c["i"]
	var k: int = c["k"]
	var d: int = T["d"]
	var wd: int = T["wd"]
	var show: Variant = (T["show"] as Dictionary).get(i)
	_b(L, T, 335 + (k % 3) * 22, 354 + (k % 3) * 22, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "")
	if T["still"]:
		_b(L, T, 470, 660 + int(c["sit"]) * 60, "cushion.g", "PRAY", "", 0, -1, "", "the Great Stillness")
		_table(L, c, T, int(c["sit"]))
		_b(L, T, 865, 950, "hal.bench" if k % 2 else "sill", "SIT", "", 0, -1, "", "the Great Stillness")
	elif show != null:
		_b(L, T, 480, 640, "ward.scholars", "WORK", "copy")
		_b(L, T, 700, 722, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "")
		_look_on(L, T, show)
	else:
		if posmod(k + d, 7) == 0:      # (one day of seven below, to write down what the six others were about)
			_b(L, T, 440, 690, "ward.scholars", "WORK", "copy")
			_b(L, T, 700 + (k % 3) * 22, 722 + (k % 3) * 22, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "")
			_b(L, T, 800, 1010, "ward.scholars" if k % 3 else "bridge", "WORK" if k % 3 else "SIT", "copy" if k % 3 else "", 0, -1, "", "")
			_b(L, T, 1062 + (k % 3) * 22, 1082 + (k % 3) * 22, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "the evening bowl")
			_b(L, T, 1262, DAY + 300, "bed", "SLEEP")
			return
		if posmod(k + d, 7) in [2, 5]:
			_b(L, T, 440, int(SIT[int(c["sit"])]) - 90, "ward.scholars", "WORK", "copy")
		else:
			_b(L, T, 465 + (k % 4) * 6, int(SIT[int(c["sit"])]) - 40, "desks", "READ_IN", "", 0, k, "book", "")
		_table(L, c, T, int(c["sit"]))
		if wd == 1 and k % 3 == 0:
			_b(L, T, 866, 1015, "undecided", "WATCH", "", 0, -1, "", "the great debate")
		elif wd == 6:
			_b(L, T, 868, 985, "cushion.g", "PRAY", "", 0, -1, "", "the register")
		else:
			_b(L, T, SIT[int(c["sit"])] + 72, 1000, "desks", "READ_IN", "", 0, k, "book", "")
	if wd == 1 and k % 3 == 0 and show == null:      # (an hour and a half from the great debate to the ward: the bowl up here)
		_bowl(L, c, T, "tab", 0)
	else:
		_b(L, T, 1062 + (k % 3) * 22, 1082 + (k % 3) * 22, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "the evening bowl")
	_b(L, T, 1262, DAY + 300, "bed", "SLEEP")


# ================================================================================================================ those who come
func _visitor(L: Array, c: Dictionary, T: Dictionary) -> void:
	var v := visit(c, T)
	if v == "":
		_b(L, T, 0, DAY, _from(c), "WALK", "", HOLD, -1, "", "away")
		return
	match str(c["calling"]):
		"pilgrim":
			_pilgrim(L, c, T, v)
		"villager", "child":
			_villager(L, c, T)
		"carter", "headman":
			_carter(L, c, T, v)
		"drover":
			_drover(L, c, T, v)
		_:
			_guest(L, c, T, v)


func _from(c: Dictionary) -> String:
	return "abroad" if str(c["role"]) in ["caravan", "envoy", "guest"] or str(c["calling"]) == "pilgrim" else "valley"


## a round of the house for those who are let in as far as the Round: the Hall's wheel, the founders, the lamps, the wheels, the threshold
const STOPS := [["stones", "STAND", 8], ["drums", "PRAY", 6], ["water", "SIT", 20], ["steps", "SIT", 9], ["hal.wheel", "PRAY", 14], ["hal.bench", "SIT", 22], ["founders", "KNEEL", 24], ["lamps", "KNEEL", 26], ["wheels", "KORA", 42], ["witness", "SIT", 34], ["sill", "SIT", 25], ["edge", "WATCH", 10], ["boards", "SIT", 20]]

func _tour(L: Array, c: Dictionary, T: Dictionary, from: int, to: int, why := "") -> void:
	var i: int = c["i"]
	var d: int = T["d"]
	var t := from
	var n := 0
	# (up: the wheel first, then the chapels, then the Round, and the threshold last)
	for s: Array in [STOPS[3] if hash01(i, d, 1) < 0.3 else [], STOPS[4], STOPS[6] if hash01(i, d, 2) < 0.6 else STOPS[9], STOPS[7], STOPS[8], STOPS[12] if hash01(i, d, 6) < 0.3 else (STOPS[5] if hash01(i, d, 3) < 0.5 else []), STOPS[10] if hash01(i, d, 4) < 0.6 else STOPS[11]]:
		if s.is_empty():
			continue
		if t + int(s[2]) + 10 > to:
			break
		_b(L, T, t, t + int(s[2]), s[0], s[1], "", LATE, -1, "", why)
		t += int(s[2]) + 9 + int(hash01(i, d, 5 + n) * 8.0)
		n += 1


func _pilgrim(L: Array, c: Dictionary, T: Dictionary, v: String) -> void:
	var i: int = c["i"]
	var k: int = c["k"]
	var d: int = T["d"]
	var wd: int = T["wd"]
	if v == "in":
		_b(L, T, 0, 600, "abroad", "WALK", "", HOLD, -1, "", "away")
		_b(L, T, 760 + (k * 5) % 300, 770 + (k * 5) % 300, "stones", "STAND", "", 0, -1, "", "has come")
		_b(L, T, 1070 + (k % 3) * 22, 1090 + (k % 3) * 22, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "")
		_b(L, T, 1250, DAY + 260, "bed", "SLEEP")
		return
	if v == "out" or v == "turn":
		_b(L, T, 350 + (k % 3) * 22, 370 + (k % 3) * 22, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "")
		_b(L, T, 480, 700 if v == "turn" else DAY, "abroad", "WALK", "", 0, -1, "pack", "goes home")
		if v == "turn":      # (and in the afternoon somebody else comes up the road)
			_b(L, T, 790 + (k * 7) % 240, 802 + (k * 7) % 240, "stones", "STAND", "", 0, -1, "", "has come")
			_b(L, T, 1070 + (k % 3) * 22, 1090 + (k % 3) * 22, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "")
			_b(L, T, 1250, DAY + 260, "bed", "SLEEP")
		return
	var show: Variant = (T["show"] as Dictionary).get(i)
	if T["still"]:
		_b(L, T, 350 + (k % 3) * 22, 370 + (k % 3) * 22, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "")
		_b(L, T, 500, 640, "cushion.g" if k % 2 else "founders", "PRAY" if k % 2 else "KNEEL", "", 0, -1, "", "the Great Stillness")
		_b(L, T, 760 + (k % 3) * 24, 782 + (k % 3) * 24, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "the Great Stillness")
		_b(L, T, 880, 990, "water" if k % 2 else "bridge", "SIT", "", 0, -1, "", "the Great Stillness")
	elif wd == 6:      # (Sanḍē: a hundred and fifty, by the great door, all day; fifty hear the Opening)
		if k % 3 == 0:
			_b(L, T, 175, 192, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "")
			_b(L, T, OPEN, OPEN_TEA, "cushion.g", "PRAY", "", 0, k / 3, "", "the Opening")
			_b(L, T, OPEN_TEA, OPEN_TEA + 24, "cushion.g", "EAT", "", EATS, k / 3, "bowl", "the Opening")
			_tour(L, c, T, 390, 640)
		else:
			_b(L, T, 350 + (k % 4) * 20, 368 + (k % 4) * 20, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "")
			_tour(L, c, T, 465 + (k % 4) * 30, 690)
		_b(L, T, 720 + (k % 4) * 24, 740 + (k % 4) * 24, "ward.hall.h" if k % 2 else "ward.hall.m", "EAT", "", EATS, -1, "bowl", "")
		if k % 3 == 0:
			_b(L, T, 868, 985, "cushion.g", "PRAY", "", 0, k / 3, "", "the register")
		else:
			_tour(L, c, T, 870, 1000)
		if v == "day" and k % 3 != 0:
			_b(L, T, 1090, DAY, "abroad", "WALK", "", 0, -1, "pack", "goes home")
			return
	elif show != null:
		_b(L, T, 350 + (k % 3) * 22, 370 + (k % 3) * 22, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "")
		_tour(L, c, T, 470, 600)
		_b(L, T, 715 + (k % 3) * 22, 737 + (k % 3) * 22, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "")
		_look_on(L, T, show)
	elif k % 2 == 0:
		if k % 4 == 0:
			_b(L, T, 175, 192, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "")
			_b(L, T, OPEN, OPEN_TEA, "cushion.g", "PRAY", "", 0, k / 4, "", "the Opening")
			_b(L, T, OPEN_TEA, OPEN_TEA + 24, "cushion.g", "EAT", "", EATS, k / 4, "bowl", "the Opening")
			_tour(L, c, T, 392, 600)
		else:
			_b(L, T, 350 + (k % 3) * 22, 370 + (k % 3) * 22, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "")
			_tour(L, c, T, 480, 650)
		_b(L, T, 750 + (k % 3) * 24, 772 + (k % 3) * 24, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "")
		_b(L, T, 850, 980, "water" if k % 4 else "pears", "SIT" if k % 4 else "TALK", "", 0, -1, "", "")
	else:
		_b(L, T, 380 + (k % 3) * 22, 400 + (k % 3) * 22, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "")
		_b(L, T, 520, 640, "bridge" if k % 3 else "ward.market", "SIT" if k % 3 else "WALK", "", 0, -1, "", "")
		_b(L, T, 712 + (k % 3) * 22, 732 + (k % 3) * 22, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "")
		if wd == 1 and k % 4 == 1:
			_b(L, T, 868, 1000, "undecided", "WATCH", "", 0, -1, "", "the great debate")
		else:
			_tour(L, c, T, 850, 1000)
	_b(L, T, 1070 + (k % 3) * 22, 1090 + (k % 3) * 22, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "")
	_b(L, T, 1250, DAY + (160 if k % 4 == 0 or posmod(d + 1, 7) == 6 and k % 3 == 0 else 280), "bed", "SLEEP")


func _villager(L: Array, c: Dictionary, T: Dictionary) -> void:
	var i: int = c["i"]
	var k: int = c["k"]
	var d: int = T["d"]
	var wd: int = T["wd"]
	var show: Variant = (T["show"] as Dictionary).get(i)
	if show != null:      # (from noon on the road, and home before dark)
		_b(L, T, 0, 715, "valley", "WALK", "", HOLD, -1, "", "away")
		_b(L, T, 775, 825, "avenue" if k % 3 else "water", "WALK" if k % 3 else "SIT", "", LATE, -1, "", "")
		_look_on(L, T, show)
		_b(L, T, 1045, DAY, "valley", "WALK", "", 0, -1, "", "goes home")
	elif wd == 5:
		_b(L, T, 0, 400 + (k * 3) % 160, "valley", "WALK", "", HOLD, -1, "", "away")
		_b(L, T, 445 + (k * 3) % 160, 725, "ward.market", "TALK", "", 0, -1, "basket", "the market")
		_b(L, T, 730 + (k % 5) * 22, 750 + (k % 5) * 22, "ward.hall.m", "EAT", "", EATS, -1, "bowl", "the market")
		if k % 4 == 0:
			_b(L, T, 880, 915, "drums", "PRAY", "", 0, -1, "", "")
		_b(L, T, 1000 + (k * 7) % 60, DAY, "valley", "WALK", "", 0, -1, "basket", "goes home")
	elif wd == 6:
		_b(L, T, 0, 380 + (k * 5) % 120, "valley", "WALK", "", HOLD, -1, "", "away")
		_tour(L, c, T, 560 + (k % 5) * 10, 700)
		_b(L, T, 868, 985, "sill" if k % 6 == 0 else ("hal.bench" if k % 6 == 1 else "threshold"), "SIT" if k % 6 < 2 else "STAND", "", 0, -1, "", "the register")
		_b(L, T, 1080, DAY, "valley", "WALK", "", 0, -1, "", "goes home")
	else:
		_b(L, T, 0, 420, "valley", "WALK", "", HOLD, -1, "", "away")
		_b(L, T, 600, 640, "witness" if k % 2 else "ask.bench", "SIT", "", 0, -1, "", "testimony")
		_b(L, T, 800, DAY, "valley", "WALK", "", 0, -1, "", "goes home")


## Manḍē: the tithe. `cart` is one of ls_valley.gd's twelve who send grain, the farthest first; ls_sim_goods.gd has the sacks
const CARTS_AT := 408      # the first cart is at the scales at about seven (hal.week: "Carts at the barn from seven")
const CART_EVERY := 17

func _carter(L: Array, c: Dictionary, T: Dictionary, v: String) -> void:
	var k: int = c["k"]
	if v == "feast":
		_b(L, T, 0, 560, "valley", "WALK", "", HOLD, -1, "", "away")
		_b(L, T, 868, 985, "cushion.g", "PRAY", "", 0, -1, "", "the register")
		_b(L, T, 1090, DAY, "valley", "WALK", "", 0, -1, "", "goes home")
		return
	var head := str(c["calling"]) == "headman"
	var cart := k if head else k / 2
	var at := CARTS_AT + cart * CART_EVERY
	_b(L, T, 0, at - 90, "valley", "WALK", "", HOLD, -1, "", "away")
	if head:
		_b(L, T, at + 4, at + 34, "tit.stand", "TALK", "", 0, -1, "", "the tithe")
		_b(L, T, SIT[cart % 3], SIT[cart % 3] + SIT_MIN, "table.g", "EAT", "", EATS, 17 + cart / 3 if cart / 3 < 7 else -1, "bowl", "the Table")
		_b(L, T, 940 + cart * 3, DAY, "valley", "WALK", "", 0, -1, "", "goes home")
	else:
		var noon := 700 if cart < 7 else 742
		_b(L, T, at, at + 2, "cart.line", "STAND", "", 0, -1, "", "the tithe")
		_b(L, T, at + 2, noon - 14, "cart.line", "CARRY", "carry", LOADS, -1, "", "the tithe")
		_b(L, T, noon, noon + 26, "carts", "EAT", "", EATS | PACKED, cart * 2 + k % 2, "bowl", "their own bread, and the house's tea")
		_b(L, T, 786, 900 + cart * 4, "carts", "CARRY", "carry", LOADS, cart * 2 + k % 2, "", "what goes home")
		_b(L, T, 960 + cart * 4, DAY, "valley", "WALK", "", 0, -1, "", "goes home")


func _drover(L: Array, c: Dictionary, T: Dictionary, v: String) -> void:
	var k: int = c["k"]
	if v == "in":
		_b(L, T, 0, 640, "abroad", "WALK", "", HOLD, -1, "", "away")
		_b(L, T, 800, 990, "ward.serai", "CARRY", "carry", FILE, -1, "", "the caravan has come")
	else:
		_b(L, T, 360 + (k % 3) * 22, 380 + (k % 3) * 22, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "")
		if v == "out":
			_b(L, T, 420, 700, "ward.serai", "CARRY", "carry", 0, -1, "", "the caravan loads")
			_b(L, T, 710 + (k % 2) * 24, 730 + (k % 2) * 24, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "")
			_b(L, T, 860, DAY, "abroad", "WALK", "", FILE, k % 12, "", "the caravan goes")
			return
		_b(L, T, 450, 700, "ward.stables" if k % 2 else "ward.market", "WORK", "carry")
		_b(L, T, 710 + (k % 3) * 24, 730 + (k % 3) * 24, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "")
		_b(L, T, 800, 990, "ward.serai", "WORK", "repair")
	_b(L, T, 1080 + (k % 3) * 20, 1100 + (k % 3) * 20, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "")
	_b(L, T, 1262, DAY + 300, "bed", "SLEEP")


## the embassy, the donors, and the two or three who are always in the guests' rooms
func _guest(L: Array, c: Dictionary, T: Dictionary, v: String) -> void:
	var k: int = c["k"]
	var w: String = c["calling"]
	var qd: int = T["qd"]
	var wd: int = T["wd"]
	var low := w in ["guardsman", "beast leader"]
	var hall := "ward.hall.h" if low else "wel.seat"
	if w == "guest" and not T["gifts"]:
		hall = "table.g"
	if v == "in":
		_b(L, T, 0, 560 + k * 2, "abroad", "WALK", "", HOLD, -1, "", "away")
		if low:
			_b(L, T, 760, 1000, "ward.serai", "WORK", "carry", FILE, -1, "", "the Gifts")
		else:
			_b(L, T, 850, 985, "wel.seat", "SIT", "", FILE, -1, "", "the Gifts" if T["gifts"] else "")
		_b(L, T, 1062, 1085, hall if hall != "table.g" else "table.g", "EAT", "", EATS, -1, "bowl", "")
		_b(L, T, 1262, DAY + 330, "bed", "SLEEP")
		return
	_b(L, T, 400 + (k % 3) * 12, 422 + (k % 3) * 12, hall, "EAT", "", EATS, -1, "bowl", "")
	if v == "out":
		if T["gifts"]:
			_b(L, T, 470, 560, "given" if not low else "ward.serai", "STAND", "", 0, -1, "", "takes leave")
		_b(L, T, 720, DAY, "abroad", "WALK", "", FILE, -1, "", "the Gifts" if T["gifts"] else "goes home")
		return
	if low:
		if w == "beast leader" and qd in [5, 6]:      # (what has been brought is carried up, what is given is carried down)
			_b(L, T, 435, 735, "ward.serai", "CARRY", "carry", LOADS, -1, "", "the Gifts")
			_b(L, T, 748 + (k % 3) * 10, 768 + (k % 3) * 10, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "")
			_b(L, T, 795, 1040, "ward.serai", "CARRY", "carry", LOADS, -1, "", "the Gifts")
			_b(L, T, 1062 + (k % 3) * 18, 1082 + (k % 3) * 18, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "")
			_b(L, T, 1262, DAY + 330, "bed", "SLEEP")
			return
		if qd == 5:
			_b(L, T, 480, 700, "wel.stand", "GUARD", "", 0, -1, "", "the Gifts")
		else:
			_b(L, T, 480, 700, "ward.serai", "WORK", "carry")
		_b(L, T, 730 + (k % 3) * 20, 750 + (k % 3) * 20, "ward.hall.h", "EAT", "", EATS, -1, "bowl", "")
		_b(L, T, 850, 980, "avenue" if k % 2 else "bridge", "WALK" if k % 2 else "SIT", "", 0, -1, "", "")
	elif qd == 5:      # (Sa'arḍē: received in the Hall of Welcome, and both Gifts weighed)
		_b(L, T, 480, 640, "wel.seat" if w in ["envoy", "guest"] else "wel.stand", "TALK" if w == "envoy" else "STAND", "", FIRM | HOLD, 1 if w == "envoy" else -1, "", "the Gifts")
		_b(L, T, 690 + (k % 3) * 60, 716 + (k % 3) * 60, "table.g", "EAT", "", EATS, -1, "bowl", "the Table")
		_b(L, T, 865, 1005, "wel.seat" if w in ["envoy", "guest"] else "wel.stand", "TALK" if w == "envoy" else "STAND", "", 0, 1 if w == "envoy" else -1, "", "the Gifts")
	elif qd == 6 and T["gifts"]:
		_tour(L, c, T, 480, 640)
		_b(L, T, 690 + (k % 3) * 60, 716 + (k % 3) * 60, "table.g", "EAT", "", EATS, -1, "bowl", "the Table")
		_b(L, T, 868, 985, "cushion.g", "PRAY", "", 0, -1, "", "the register")
	else:
		_b(L, T, 480, 620, "desks" if k % 2 else "wel.seat", "READ_IN" if k % 2 else "TALK", "", 0, -1, "book" if k % 2 else "", "")
		_b(L, T, 750, 778, "table.g", "EAT", "", EATS, -1, "bowl", "the Table")
		if posmod(k + int(T["d"]), 2) == 0:
			_b(L, T, 836, 884, "moss", "SIT", "", 0, -1, "", "")
			_tour(L, c, T, 902, 1000)
		else:
			_tour(L, c, T, 850, 990)
	_b(L, T, 1062 + (k % 3) * 18, 1082 + (k % 3) * 18, hall, "EAT", "", EATS, -1, "bowl", "")
	if not low and hash01(int(c["i"]), int(T["d"]), 47) < 0.4:
		_b(L, T, 1146 + (k % 4) * 22, 1168 + (k % 4) * 22, "wel.bath", "WASH", "", WASH | LATE)
	_b(L, T, 1262, DAY + 330, "bed", "SLEEP")


## what the week says of itself on a day, for the stage and for whoever asks
func says(d: int) -> Dictionary:
	var T := day(d)
	return {"weekday": T["wd"], "still": T["still"], "gifts": T["gifts"], "dark": T["dark"], "feast": FEASTS[T["feast"]] if T["wd"] == 6 else ""}
