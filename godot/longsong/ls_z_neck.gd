extends RefCounted
## THE NECK: two stairs wound round one another and round the falling day, sixty-nine metres, from under the Assembly's floor to the roof of the Lower Glass.
##   THE WAY DOWN has no lamps. It is lit by what falls, through a window at every seventh step; its wall carries one gilded sign for every year of the house, with room for three more;
##     on its landings lie the things people put down on the way and cannot go back for, since one comes up by the other stair.
##   THE WAY UP has lamps, a rope, and at every landing a stone shelf at the height of a load. It is the stair the day is carried up by.
##   The wall is laid down in beds: lime, brick, ashlar, tuff, and the rock itself. The clocks lose more the lower they hang.
## Heights are the zone's own: 0 is the first stack's floor (31 in the house). Angles as in ls_stairs.gd: from north, clockwise seen from above, the way one goes down.
const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const S := preload("res://longsong/ls_stairs.gd")
const LsMats := preload("res://longsong/ls_mats.gd")

const TOP := 8.74                      # the underside of the Assembly's floor
const LOW := -60.0                     # ... and the edge of the Lower Glass
const RW := 4.42                       # the wall
const RO := 4.85                       # as far into it as is ours
const RC := 1.46                       # the well's wall, from the stairs
const RI := 0.965                      # ... from the sand
const DOORS: Array[float] = [0.0, -9.0, -18.0, -27.0, -36.0, -45.0]      # a way out north and south at each
const BEDS := [[TOP, -9.0, "ne.lime"], [-9.0, -18.0, "m.brick"], [-18.0, -27.0, "m.chis"], [-27.0, -45.0, "ne.tuff"], [-45.0, LOW, "ne.rock"]]
const YEARS := 797
const PLACES := 800
## what is slow, and by how much: [half turn of the way down, seconds a day, the card]
const CLOCKS := [[0, 1.0, "Right"], [3, 4.0, "Four seconds"], [6, 90.0, "A minute and a half"], [9, 840.0, "Fourteen minutes"], [12, 6600.0, "One hour fifty"], [15, 18000.0, "Five hours"], [18, 57600.0, "Sixteen hours"]]
## what people have put down: the landings of the way down that no door opens on
const LEFT := {1: "glasses", 2: "top", 4: "letter", 5: "mirror", 7: "flute", 8: "sword", 10: "candle", 11: "crutch", 13: "boots", 14: "tag", 16: "bowl", 17: "pebble", 19: "none"}

const NOTES := [
	{"kind": "look", "id": "year1", "name": "The first year", "say": "Look at the first sign", "sub": "A gate", "year": 1,
		"title": "The first", "text": "A gate. There is one sign for every year of the house, cut on its last day by whoever came last. The first was cut by an abbot. There were eleven people here, and ten of them were asleep."},
	{"kind": "look", "id": "year112", "name": "Year one hundred and twelve", "say": "Look at the double one", "sub": "Two signs in one place", "year": 112,
		"title": "One hundred and twelve", "text": "Two, the one cut over the other. There were two newcomers that year, on one day, by two doors. Nobody had introduced them."},
	{"kind": "look", "id": "year203", "name": "Year two hundred and three", "say": "Look at the empty place", "sub": "Dressed, and not cut", "year": 203,
		"title": "Two hundred and three", "text": "Nothing. The stone has been dressed for a sign, and then dressed again. In the year's book it says, in a careful hand, that nothing happened, and that the writer would be glad if it were kept so."},
	{"kind": "look", "id": "year361", "name": "Year three hundred and sixty-one", "say": "Look at the hollow", "sub": "Worn through its gilding", "year": 361,
		"title": "Three hundred and sixty-one", "text": "A hollow, the breadth of two fingers. Everybody going down puts two fingers there. Nobody can say any longer what it was a sign of."},
	{"kind": "look", "id": "year588", "name": "Year five hundred and eighty-eight", "say": "Look at the one that is struck out", "sub": "One line, and carefully", "year": 588,
		"title": "Five hundred and eighty-eight", "text": "A wheel, and through it one line. It was not done in anger: the line has been gilded as well."},
	{"kind": "look", "id": "year797", "name": "Last year", "say": "Look at last year", "sub": "The gilding is still too bright", "year": 797,
		"title": "Last year", "text": "Somebody, standing. Everybody who was here says that it is not meant to be them."},
	{"kind": "look", "id": "board", "name": "Who is below", "say": "Look at the tags", "sub": "Four rows of hooks", "board": true,
		"title": "Who is below", "text": "Whoever goes down hangs up a name. They come up by the other stair, where there are no hooks. So once a week somebody goes from door to door with a basket, and asks everybody whether they are here."},
	{"kind": "look", "id": "room", "name": "The end of the band", "say": "Look where it ends", "sub": "One can count them from here", "year": 800,
		"title": "Room for three", "text": "After last year's there are three places, and then the edge. Down there, on the piers, there is room for three more years as well. The mason who set out the one had never seen the other."},
	{"kind": "look", "id": "glasses", "name": "Things put down", "say": "Look at the spectacles", "sub": "Folded", "left": 1,
		"title": "Put down", "text": "A pair of spectacles. On the way down people find that they do not need a thing, and put it by for the way back. One comes up by the other stair."},
	{"kind": "look", "id": "top", "name": "A top", "say": "Look at the top", "sub": "It is still going", "left": 2,
		"title": "A top", "text": "It was set spinning in the spring, by a novice who was told to wait here."},
	{"kind": "look", "id": "letter", "name": "A letter", "say": "Look at the letter", "sub": "Sealed", "left": 4,
		"title": "To whoever comes back up", "text": "The seal is whole. It is in the same hand as the name on it."},
	{"kind": "look", "id": "mirror", "name": "A hand mirror", "say": "Look at the mirror", "sub": "On its face", "left": 5,
		"title": "On its face", "text": "It is dusted every week, and put back on its face."},
	{"kind": "look", "id": "flute", "name": "A bone flute", "say": "Look at the flute", "sub": "Six holes, and one stopped with wax", "left": 7,
		"title": "A flute", "text": "Played down here it is a little flat to whoever listens from the stack above. Whoever plays it will not have it."},
	{"kind": "look", "id": "sword", "name": "A practice sword", "say": "Look at the sword", "sub": "Oak, and much hit", "left": 8,
		"title": "Oak", "text": "Somebody went down expecting that there would be something to hit."},
	{"kind": "look", "id": "crutch", "name": "A crutch", "say": "Look at the crutch", "sub": "Nobody has asked for it", "left": 11,
		"title": "A crutch", "text": "It has been here for as long as anybody remembers, and it has been asked after once: by the infirmary, who wanted to know whose."},
	{"kind": "look", "id": "boots", "name": "Boots", "say": "Look at the boots", "sub": "Felt, and side by side", "left": 13,
		"title": "Side by side", "text": "Dry, and hardly worn at the sole. Whoever it was went on barefoot. From here one hears why: barefoot, the stair makes no sound."},
	{"kind": "look", "id": "tag", "name": "A name", "say": "Look at the tag", "sub": "Wood, on a cut string", "left": 14,
		"title": "A name", "text": "From one of the doors in the Sleeping House. There is a name on the one side. On the other, small: *I will not be needing this for a while.*"},
	{"kind": "look", "id": "bowl", "name": "A bowl", "say": "Look at the bowl", "sub": "Turned over", "left": 16,
		"title": "A bowl, turned over", "text": "So one says in the Refectory that one has had enough."},
	{"kind": "look", "id": "pebble", "name": "A pebble", "say": "Look at the pebble", "sub": "White, from the Round", "left": 17,
		"title": "One pebble", "text": "Upstairs, in the Round, one of the two bowls is a pebble short. Somebody had begun a round, and is thought to be still on it."},
	{"kind": "look", "id": "clock0", "name": "A clock", "say": "Look at the card", "sub": "Under the clock", "clock": 0,
		"title": "Right", "text": "It loses a second a day. The card says so, and who found it out, and that it took them eleven years."},
	{"kind": "look", "id": "clock1", "name": "A clock", "say": "Look at the card", "sub": "Under the clock", "clock": 1,
		"title": "Four seconds", "text": "There is a line on the card for every day of the season. *Four*, it says, and under that *four*. Somebody goes on writing it."},
	{"kind": "look", "id": "clock2", "name": "A clock", "say": "Look at the card", "sub": "Under the clock", "clock": 2,
		"title": "A minute and a half", "text": "Whoever sits by the grille has the minute and a half added to their day off."},
	{"kind": "look", "id": "clock3", "name": "A clock", "say": "Look at the card", "sub": "Under the clock", "clock": 3,
		"title": "Fourteen minutes", "text": "Those who work on this landing come late to dinner, and say that they do not."},
	{"kind": "look", "id": "clock4", "name": "A clock", "say": "Look at the card", "sub": "Under the clock", "clock": 4,
		"title": "One hour and fifty minutes", "text": "The Warden's Gate goes by this clock, and by no other."},
	{"kind": "look", "id": "clock5", "name": "A clock", "say": "Look at the card", "sub": "Under the clock", "clock": 5,
		"title": "Five hours", "text": "Down here one hears the bell for the Closing in the middle of the afternoon."},
	{"kind": "look", "id": "clock6", "name": "The last clock", "say": "Look at the card", "sub": "Under the clock", "clock": 6,
		"title": "Sixteen hours", "text": "It is put right every morning at five, with the others. It gets to noon at two o'clock at night."},
	{"kind": "look", "id": "shelf", "name": "A shelf for a load", "say": "Look at the shelf", "sub": "Two hollows in the stone", "shelf": 1,
		"title": "For the load", "text": "It is as high as the bottom of a pack. One leans back, and it stands by itself. There is no seat. The shelf is for the day; whoever carries it may stand."},
	{"kind": "look", "id": "rope", "name": "The rope", "say": "Look at the rope", "sub": "Black, and it shines", "up": [4, 62.0, 0.95],
		"title": "The rope", "text": "Yak hair. A few metres are renewed every year, never the same ones; so there has always been a rope here, and there has never been a new one."},
	{"kind": "look", "id": "beds", "name": "Where the brick begins", "say": "Look at the joint", "sub": "Lime above, brick below", "down": [3, 52.0, -0.10],
		"title": "In beds", "text": "They built from the top. When a stretch of the stair was done they found that there was more of it, and by then the money had gone to something else, and they took what there was."},
	{"kind": "look", "id": "found", "name": "Where the wall stops", "say": "Look at the rock", "sub": "Somebody has left a wedge in the joint", "down": [15, 52.0, -0.17],
		"title": "As far as that", "text": "So far it was built. From here it was found. The steps as well: there were seventeen to a turn already, and somebody had worn them. The mason drove in one wedge, and left it."},
	{"kind": "look", "id": "between", "name": "A window between the stairs", "say": "Look through", "sub": "The only one", "between": true,
		"title": "Between the stairs", "text": "Through the bars one sees the way up. Somebody has tied a thread of red wool round one of them, on this side; on the other side there is one of white. They are renewed, not always on the same day."},
]
const HOLDS := []
const LIES := []
const HINTS := {
	"Hold out a hand": {"kind": "use", "id": "hand", "name": "A window on the sand", "sub": "The sill is worn in the middle"},
	"Look across": {"kind": "use", "id": "across", "name": "A window on the sand", "sub": "There is another behind it"},
	"Suggest a sign": {"kind": "use", "id": "chalk", "name": "This year's place", "sub": "Chalk, and what has been rubbed out"},
	"Put it right": {"kind": "use", "id": "set", "name": "A clock", "sub": "The key is on a nail beside it"},
	"Light it": {"kind": "use", "id": "candle", "name": "A candle", "sub": "It is always the same length"},
	"Blow it out": {"kind": "use", "id": "candle", "name": "A candle", "sub": "It is always the same length"},
	"Put something down": {"kind": "use", "id": "put", "name": "An empty niche", "sub": "It has been swept"},
	"Rest the pack": {"kind": "use", "id": "rest", "name": "A shelf for a load", "sub": "Two hollows in the stone"},
}


static func materials(m: RefCounted) -> void:
	LsMats.variant(m, "m.tuff", "ne.tuff", {"gain": 0.95, "sat": 0.75, "tint": "cdbfae"})
	LsMats.variant(m, "m.rockd", "ne.rock", {"tile": 2.6})
	LsMats.variant(m, "m.lime", "ne.well", {"tint": "fff8ee", "gain": 1.15, "sat": 0.4, "nscale": 0.45})
	LsMats.variant(m, "m.lime", "ne.lime", {"tint": "f8f4ee", "gain": 1.06, "sat": 0.35, "nscale": 0.30, "rough_mul": 0.92})
	LsMats.variant(m, "m.hone", "ne.band", {"tint": "4a3a34", "gain": 0.42, "sat": 0.7})
	LsMats.variant(m, "c.wool", "ne.red", {"tint": "8e1f1a", "gain": 0.8})
	LsMats.variant(m, "m.terra", "ne.case", {"gain": 0.42, "sat": 0.5})
	LsMats.variant(m, "m.brass", "ne.gold0", {"cast": false, "metal": 0.5, "gain": 1.25})      # (gold that has a colour of its own where there is nothing for it to mirror)
	LsMats.variant(m, "m.giltm", "ne.gold1", {"cast": false, "metal": 0.45, "gain": 1.25})
	LsMats.variant(m, "m.gilt", "ne.gold2", {"cast": false, "metal": 0.5, "gain": 1.2})
	LsMats.variant(m, "m.white", "ne.chalk", {"tint": "ffffff", "gain": 1.2})
	LsMats.variant(m, "m.chisd", "ne.dress", {"tint": "6e5f56", "gain": 0.6, "tile": 0.5, "nscale": 1.1})
	LsMats.variant(m, "m.hone", "ne.dust", {"tint": "6a5c54", "gain": 0.55, "sat": 0.6})
	LsMats.variant(m, "m.rope", "ne.rope", {"tint": "2c2320", "gain": 0.5, "rough_mul": 0.55, "spec": 0.5})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var m: RefCounted = z.get("mats")
	z.set_meta("start", [S.pol(3.2, 0.0, 0.0), 180.0])
	z.set_meta("lines", {"top": ["Top"]})
	_well(k)
	_walls(k)
	_stairs(k)
	_top(k)
	_years(k, z)
	_left(k, z)
	_shelves(k, z)
	_clocks(k, z)
	_grilles(k, z)
	_joints(k)
	_board(k)
	_uses(k, z)
	_light(k, z)


# ------------------------------------------------------------------ the two ways
## the half turns: of the way down the n-th landing is at 180 n degrees and 3 n metres down; of the way up at 180 n + 180, and it begins two above the first stack
static func way(up: bool) -> Array:
	return S.line(6.0, 180.0, S.HALF, S.FALL, 0, 22, -180.0) if up else S.line(0.0, 180.0, S.HALF, S.FALL, 0, 20, 0.0)


static func at_down(n: float) -> float: return 180.0 * n
static func at_up(n: float) -> float: return 180.0 * n + 180.0


static func bed(y: float) -> String:
	for q: Array in BEDS:
		if y > float(q[1]) - 0.01:
			return q[2]
	return BEDS[BEDS.size() - 1][2]


## where the n-th year has its place on the wall: [azimuth, the stair's height there]. The band goes from one door to the next, and in each length the signs stand evenly
static func year_at(n: float) -> Vector2:
	var left := n - 0.5
	for q: Array in LENGTHS:
		if left < float(q[2]):
			var az: float = lerpf(q[0], q[1], left / float(q[2]))
			return Vector2(az, S.height(way(false), az))
		left -= float(q[2])
	return Vector2(3570.0, -60.0)


## [from, to (azimuth along the way down), how many years]: there is none across a landing with a door, nor where the last clock hangs
const LENGTHS := [[29.5, 510.5, 121], [569.5, 1050.5, 121], [1109.5, 1590.5, 121], [1649.5, 2130.5, 121], [2189.5, 2670.5, 120], [2729.5, 3210.5, 120], [3269.5, 3570.5, 76]]


# ------------------------------------------------------------------ what the sand falls in
static func _windows() -> Array:
	var ops: Array = []
	for up: bool in [false, true]:
		var path := way(up)
		var first: float = (path[0] as Vector2).x + S.HALF
		for j in 200:
			var az := first + 45.0 * j
			if az > (path[path.size() - 1] as Vector2).x:
				break
			var y := S.height(path, az)
			var flat := roundi(az / 45.0) % 4 == 0
			ops.append({"az": wrapf(az, -22.5, 337.5), "w": 0.74 if flat else 0.56, "h": 1.66 if flat else 1.38, "y": y + (0.66 if flat else 0.86), "rise": 1.12 if flat else 0.92, "rev": "ne.well", "n": 7,
				"trim": ["m.hone", 0.065, 0.016]})
	return ops


static func _well(k: Kit) -> void:
	M.wall(k, "ne.lime", M.Bow.new(Vector2.ZERO, RC, -22.5, 337.5, false, 7.5), RC - RI, LOW, TOP, _windows(), {"back": true, "backkey": "ne.well", "revkey": "ne.well", "sillkey": "m.hone", "solid": false, "foot": "ne.well"})
	# (a round wall is made of strips, and a lamp behind it finds the seams: a bright hair on the stair's wall at each. Inside its thickness stands a second skin whose seams
	# are elsewhere)
	var ops: Array = []
	for op: Dictionary in _windows():
		ops.append({"az": wrapf(float(op["az"]) + 0.9, -18.75, 341.25), "w": float(op["w"]) * 1.2 / RC + 0.052, "h": float(op["h"]) + 0.012, "y": float(op["y"]) - 0.006, "rise": op["rise"], "n": 5, "nosill": true})
	M.wall(k, "ne.well", M.Bow.new(Vector2.ZERO, 1.2, -18.75, 341.25, true, 7.5), 0.002, LOW, TOP, ops, {"solid": false})
	for op: Dictionary in _windows():      # (over a window's point and under its sill both skins have a seam, and there they lie one behind the other: a bead of lime in between)
		k.push(S.turn(float(op["az"])))
		for q: Vector2 in [Vector2(float(op["y"]) + float(op["h"]) + 0.03, 1.3), Vector2(float(op["y"]) - 1.33, 1.3)]:
			k.bx("ne.well", -0.05, q.x, -1.36, 0.05, minf(q.x + q.y, TOP), -1.30, 0.0, "tb")
		k.pop()
	var y := LOW
	while y < TOP - 0.1:
		var h := minf(9.0, TOP - y)
		k.sol_cyl(Vector3(0, y, 0), RC, h)
		y += h


# ------------------------------------------------------------------ the wall, bed by bed
static func _walls(k: Kit) -> void:
	for q: Array in BEDS:
		var y1: float = q[0]
		var y0: float = q[1]
		var ops: Array = []
		for y: float in DOORS:
			if y > y0 - 0.01 and y < y1 - 1.0:
				for az: float in [0.0, 180.0]:
					ops.append({"az": az, "w": 1.5, "h": 2.5, "y": y if y < y0 + 0.01 else y + 0.004, "rise": 1.45, "n": 12, "rev": q[2], "trim": ["ne.case" if y > -20.0 else "m.gran", 0.13, 0.05]})
		for n: int in LEFT:      # (a low one, to put something down in)
			var y := -3.0 * n
			if y > y0 - 0.01 and y < y1 - 0.5:
				ops.append({"az": wrapf(at_down(n), -22.5, 337.5), "w": 0.66, "h": 0.70, "y": y + 0.52, "rise": 0.42, "n": 9, "rev": "ne.lime", "fill": "ne.lime", "fill_d": 0.30, "trim": ["ne.case" if y > -20.0 else "m.gran", 0.05, 0.02], "sillkey": "m.hone"})
		for n: int in shelves():
			var y := -3.0 * n
			if y > y0 - 0.01 and y < y1 - 0.5:
				ops.append({"az": wrapf(at_up(n), -22.5, 337.5), "w": 1.36, "h": 1.42, "y": y + 0.86, "rise": 0.82, "n": 12, "rev": q[2], "fill": q[2], "fill_d": 0.38, "trim": ["ne.case" if y > -20.0 else "m.gran", 0.07, 0.03], "sillkey": "m.hone"})
		M.wall(k, q[2], M.Bow.new(Vector2.ZERO, RW, -22.5, 337.5, true, 7.5), RO - RW, y0, y1, ops, {"revkey": q[2], "sillkey": "m.hone"} if y0 > LOW else {"revkey": q[2], "sillkey": "m.hone", "foot": q[2]})
		if y0 > LOW:      # (a course of stone where one bed lies on the next)
			var run := M.Bow.new(Vector2.ZERO, RW, -22.5, 337.5, true, 5.0)
			P.mould(k, "m.hone", run, y0 - 0.16, PackedVector2Array([Vector2(0, 0), Vector2(0.030, 0.02), Vector2(0.030, 0.14), Vector2(0, 0.16)]), [Vector2(run.at(0.0) - 0.88, run.at(0.0) + 0.88), Vector2(run.at(180.0) - 0.88, run.at(180.0) + 0.88)])


## the landings of the way up that no door opens on
static func shelves() -> Array:
	var out: Array = []
	for n in range(-2, 20):
		if n % 3 != 0 or n >= 18:
			out.append(n)
	return out


# ------------------------------------------------------------------ steps, and what is over one's head
static func _stairs(k: Kit) -> void:
	for up: bool in [false, true]:
		var path := way(up)
		var n := path.size() / 2
		var from: float = (path[0] as Vector2).x + S.HALF
		for i in n:
			var at := from + 180.0 * i
			var y: float = (path[i * 2] as Vector2).y
			S.landing(k, RC - 0.04, RW + 0.012, at - S.HALF, at + S.HALF, y, "m.chis", "m.brass", 0.20)      # (as thick as its first riser is high, or one sees in between the two)
			if i < n - 1:
				S.flight(k, "neck", RC - 0.04, RW + 0.03, at + S.HALF, at + 180.0 - S.HALF, y, S.FALL, S.RISERS, "m.chis", "m.brass", {"th": 0.20})
				# the vault under it, of what the wall there is
				_soffit(k, bed(y - 1.5), S.fine([Vector2(at - S.HALF, y), Vector2(at + S.HALF, y), Vector2(at + 180.0 - S.HALF, y - S.FALL)], 4.0))
		var last: Vector2 = path[path.size() - 1]
		_soffit(k, bed(last.y), S.fine([Vector2(last.x - 2.0 * S.HALF, last.y), last], 6.0))
		_end(k, bed(last.y + 1.0), last.x, last.y, 1.0)
		if up:      # (at the head of the way down a wall stands on it: _top)
			_end(k, "ne.lime", (path[0] as Vector2).x, (path[0] as Vector2).y, -1.0)
		_hand(k, S.fine(path.slice(1, path.size() - 1), 4.0), up)


## a hand's rope beside the way up, and beside the way down a rail of bronze: in lengths, from one door, niche or shelf to the next
static func _hand(k: Kit, f: Array, up: bool) -> void:
	var run: Array = []
	for j in f.size() + 1:
		var v: Vector2 = f[j] if j < f.size() else Vector2.ZERO
		if j < f.size() and not _door_near(v.x, v.y, 13.5) and not _hole_near(v.x, v.y, up) and not _set_near(v.x, v.y, up):
			run.append(v)
			if run.size() < 60:
				continue
		if run.size() > 2:
			_length(k, run, up)
		run = [run[run.size() - 1]] if run.size() >= 60 else []


static func _length(k: Kit, run: Array, up: bool) -> void:
	var pts := PackedVector3Array()
	var n := run.size() - 1
	var every := maxi(1, roundi(n / maxf(1.0, roundf(n * 4.0 / 22.0))))      # (a ring at every twenty degrees or so, and one at either end)
	for j in run.size():
		var v: Vector2 = run[j]
		var c := j == n or j % every == 0 and n - j > every / 2
		var sag := 0.0
		if up and not c:
			sag = 0.045 * absf(sin(PI * float(j % every) / every))
		pts.append(S.pol(RW - 0.085, v.x, v.y + 0.95 - sag))
		if not c:
			continue
		if up:      # (a ring on a bolt)
			var o := S.turn(v.x) * Transform3D(Basis.IDENTITY, Vector3(0, v.y + 0.95, -RW + 0.085))
			var rg := PackedVector3Array()
			for i in 13:
				rg.append(o * Vector3(0.0, 0.012 + sin(TAU * i / 12.0) * 0.033, cos(TAU * i / 12.0) * 0.033))
			k.tube("m.iron", rg, 0.006, 6)
			k.tube("m.iron", PackedVector3Array([o * Vector3(0, 0.012, -0.10), o * Vector3(0, 0.012, -0.030)]), 0.009, 7)
		else:
			k.tube("m.brz2", PackedVector3Array([S.pol(RW + 0.02, v.x, v.y + 0.86), S.pol(RW - 0.05, v.x, v.y + 0.87), S.pol(RW - 0.083, v.x, v.y + 0.94)]), 0.010, 6)
	if up:
		k.tube("ne.rope", pts, 0.017, 8, true)
		return
	k.tube("m.brz2", pts, 0.021, 9, true)
	for e: int in [0, pts.size() - 1]:      # (it ends in a ball)
		k.ball("m.brz2", pts[e], 0.030, 10)


static func _door_near(az: float, y: float, d: float) -> bool:
	var a := absf(wrapf(az, -90.0, 90.0))
	return a < d and DOORS.any(func(q: float) -> bool: return absf(q - y) < 0.3)


## how far under the stair's line the vault is, `t` from the well's wall (-1) to the outer (1): deep enough to hide the steps on a flight, higher over a landing
static func under(az: float, t: float) -> float:
	var a := absf(wrapf(az, -90.0, 90.0)) / S.HALF
	var b := cos(minf(a, 1.0) * PI * 0.5)
	return lerpf(0.40, 0.235, b * b) + lerpf(0.26, 0.10, b * b) * t * t


static func _soffit(k: Kit, key: String, path: Array) -> void:
	var rows: Array = []
	for v: Vector2 in path:
		var row := PackedVector3Array()
		for j in 13:
			var t := -1.0 + j / 6.0
			row.append(S.pol(lerpf(RC - 0.02, RW + 0.02, j / 12.0), v.x, v.y - under(v.x, t)))
		rows.append(row)
	k.sheet(key, rows, false, 1.0)


## the end of a landing, where the stair begins in the air
static func _end(k: Kit, key: String, az: float, y: float, way_: float) -> void:
	var toward := S.turn(az).basis.x * way_
	var pts := PackedVector3Array()
	for j in 13:
		var t := -1.0 + j / 6.0
		pts.append(S.pol(lerpf(RC - 0.02, RW + 0.02, j / 12.0), az, y - under(az, t)))
	pts.append(S.pol(RW + 0.02, az, y - 0.002))
	pts.append(S.pol(RC - 0.02, az, y - 0.002))
	k.face(key, pts, toward)


## a niche of the way down, a shelf of the way up: not a hand's breadth of rail across them
static func _hole_near(az: float, y: float, up: bool) -> bool:
	for n: int in (shelves() if up else LEFT.keys()):
		if absf(-3.0 * n - y) < 0.3 and absf(wrapf(az - (at_up(n) if up else at_down(n)), -180.0, 180.0)) < (11.5 if up else 6.5):
			return true
	return false


## a clock, a grille
static func _set_near(az: float, y: float, up: bool) -> bool:
	for n: int in ([-2, 0, 3, 6] if up else [0, 3, 6, 9, 12, 15, 18]):
		var a := wrapf(az - (at_up(n) if up else at_down(n)), -180.0, 180.0)
		if absf(-3.0 * n - y) < 0.4 and (absf(absf(a) - 28.0) < 2.4 if up else a > 0.0 and a < 30.5):
			return true
	return false


# ------------------------------------------------------------------ under the Assembly's floor
static func _top(k: Kit) -> void:
	# the floor of the Assembly from below, but for the sixteen stones
	k.flat("ne.lime", S.sector(RC - 0.03, RW + 0.02, 180.0 - S.HALF, 360.0 + S.HALF, 40), TOP, false)
	for q: Array in [[180.0 - S.HALF, 1.0], [S.HALF, -1.0]]:
		var a: float = q[0]
		k.quad("m.gran", S.pol(RC - 0.03, a, TOP), S.pol(RW + 0.02, a, TOP), S.pol(RW + 0.02, a, 8.985), S.pol(RC - 0.03, a, 8.985), -S.turn(a).basis.x * float(q[1]))
	var lo := PackedVector3Array()
	var hi := PackedVector3Array()
	for i in 25:
		var a := lerpf(S.HALF, 180.0 - S.HALF, i / 24.0)
		lo.append(S.pol(4.398, a, TOP))
		hi.append(S.pol(4.398, a, 8.985))
	k.sheet("m.gran", [lo, hi], false, 1.0)
	k.flat("m.gran", S.sector(4.396, RW + 0.02, S.HALF, 180.0 - S.HALF, 24), TOP, false)
	# between the first landing of the way down and the way up beside it, a wall, and in it the only window from the one stair to the other
	k.push(between())
	var run := M.Flat.new(Vector2(RC - 0.06, 0.0), Vector2(RW + 0.04, 0.0), Vector2(3.0, -5.0))
	var op := {"s": 1.62, "w": 0.96, "h": 1.0, "y": 0.95, "rise": 0.62, "n": 10, "rev": "ne.lime", "net": "x.barsb", "net_d": 0.09, "net_y": 1.45, "sillkey": "m.hone"}
	M.wall(k, "ne.lime", run, 0.18, -0.54, 2.80, [op], {"back": true, "backkey": "ne.lime", "sillkey": "m.hone", "foot": "ne.lime"})
	var pts := PackedVector3Array()      # a thread of red wool round a bar on this side, one of white on the other
	var x := run.p(1.62, 0.0, 0.0).x
	for q: Array in [["ne.red", 0.105, 1.43, -0.06], ["m.white", 0.075, 1.52, 0.18]]:
		pts.clear()
		for i in 15:
			var a := TAU * i / 5.0
			pts.append(Vector3(x + float(q[3]) + cos(a) * 0.013, float(q[2]) + 0.0035 * i, 0.09 + sin(a) * 0.013))
		k.tube(q[0], pts, 0.0028, 5, true)
	k.pop()


## by the head of the way down everybody who goes down hangs up a tag. They come up by the other stair, where there are no hooks
static func _board(k: Kit) -> void:
	k.push(between() * Transform3D(Basis.IDENTITY, Vector3(3.93, 1.52, 0.18)))
	k.bx("m.beamd", -0.34, -0.36, 0.0, 0.34, 0.36, 0.026, 0.006, "n")
	for y: float in [-0.36, 0.33]:
		k.bx("m.beamd", -0.37, y, 0.0, 0.37, y + 0.045, 0.040, 0.005, "n")
	for r in 4:
		k.bx("m.brass", -0.31, 0.252 - 0.165 * r, 0.026, 0.31, 0.262 - 0.165 * r, 0.030, 0.0, "n")
		for c in 9:
			var x := -0.28 + 0.07 * c
			var y := 0.257 - 0.165 * r
			k.tube("m.brass", PackedVector3Array([Vector3(x, y, 0.028), Vector3(x, y - 0.006, 0.046), Vector3(x, y + 0.006, 0.052)]), 0.0026, 5)
			if (r * 9 + c) * 7 % 11 < (8 if r < 2 else 3):
				k.push(Transform3D(Basis(Vector3.BACK, 0.05 * ((r * 5 + c * 3) % 5 - 2)), Vector3(x, y - 0.004, 0.044)))
				k.bx("m.pale" if (r + c) % 4 else "m.timb", -0.019, -0.108, -0.003, 0.019, -0.012, 0.003, 0.002)
				k.bx("m.black", -0.008, -0.088, 0.003, -0.003, -0.036 - 0.004 * (c % 3), 0.0035, 0.0, "n")
				k.bx("m.black", 0.004, -0.082, 0.003, 0.009, -0.030 - 0.005 * (r % 2), 0.0035, 0.0, "n")
				k.pop()
	k.pop()


## the wall at the head of the way down: x goes outward, +z to the landing, -z to the way up
static func between() -> Transform3D:
	return S.turn(-S.HALF) * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3.ZERO)


# ------------------------------------------------------------------ one sign a year
static func sign_of(n: int) -> int:
	var fixed := {1: 15, 2: 12, 3: 8, 112: 7, 361: 5, 588: 5, 797: 3}
	if fixed.has(n):
		return fixed[n]
	var s := _any(n)
	if s == _any(n - 1):
		s = (s + 5) % 16
	return s if s != 3 else 14      # (somebody has been cut only once)


static func _any(n: int) -> int:
	var h := (n * 73856093) ^ (n >> 3) * 19349663
	return ((h ^ (h >> 11)) & 0x7fffffff) % 16


static func _year_xf(n: float, out := 0.024, dy := 1.49, k := 0.262) -> Transform3D:
	var q := year_at(n)
	return S.turn(q.x) * Transform3D(Basis.IDENTITY.scaled(Vector3(k, k, k)), Vector3(0, q.y + dy, -RW + out))


static func _years(k: Kit, z: Variant) -> void:
	for q: Array in LENGTHS:
		var line: Array = [Vector2(q[0], S.height(way(false), q[0]))]
		for v: Vector2 in way(false):
			if v.x > float(q[0]) + 0.01 and v.x < float(q[1]) - 0.01:
				line.append(v)
		line.append(Vector2(q[1], S.height(way(false), q[1])))
		S.plate(k, "ne.band", S.fine(line, 4.0), RW - 0.022, RW + 0.012, 1.66, 0.34)
		for y: float in [1.675, 1.33]:
			S.plate(k, "ne.gold1", S.fine(line, 4.0), RW - 0.030, RW + 0.010, y, 0.022)
	for n in range(1, YEARS + 1):
		if n == 203 or n == 361:
			continue
		var key := "ne.gold0" if n < 240 else ("ne.gold1" if n < 700 else "ne.gold2")
		k.put(P.sigil(k, sign_of(n), key, false), _year_xf(n))
		if n == 112:
			k.put(P.sigil(k, 10, key, false), _year_xf(n, 0.030))
	# the one that was dressed and not cut
	k.push(_year_xf(203, 0.0236, 1.49, 1.0))
	k.bx("ne.dress", -0.112, -0.118, -0.004, 0.112, 0.118, 0.0015, 0.001, "n")
	k.pop()
	# the one that is a hollow
	k.push(_year_xf(361, 0.0245, 1.49, 1.0))
	k.lathe_z("m.hone", Vector3(-0.012, 0, 0), 0.030, 0.002, 14)
	k.lathe_z("m.hone", Vector3(0.022, -0.006, 0), 0.027, 0.002, 14)
	k.pop()
	k.push(_year_xf(588, 0.040, 1.49, 1.0))
	k.push(Transform3D(Basis(Vector3.BACK, 0.62), Vector3.ZERO))
	k.bx("m.giltm", -0.135, -0.007, -0.012, 0.135, 0.007, 0.004, 0.002, "n")
	k.pop()
	k.pop()
	# this year's: chalk, and what has been rubbed out
	var xf := _year_xf(798, 0.0235, 1.49, 1.0)
	k.push(xf)
	k.lathe_z("ne.dust", Vector3(0.0, 0.0, 0.0), 0.11, 0.0012, 20)
	k.pop()
	var tray := _year_xf(798.6, 0.0, 1.20, 1.0)
	k.push(tray)
	k.bx("m.timb", -0.20, -0.02, 0.0, 0.20, 0.0, 0.11, 0.004, "n")
	k.bx("m.timb", -0.20, 0.0, 0.10, 0.20, 0.022, 0.11, 0.002)
	for i in 4:
		k.push(Transform3D(Basis(Vector3.UP, 0.4 * i - 0.5), Vector3(-0.13 + 0.05 * i, 0.007, 0.055)))
		k.tube("ne.chalk", PackedVector3Array([Vector3(-0.022, 0, 0), Vector3(0.022 - 0.006 * i, 0, 0)]), 0.0055, 7, true)
		k.pop()
	k.ball("c.wool", Vector3(0.12, 0.016, 0.055), 0.026, 8, 0.6)
	k.pop()
	var host: Node = z.host
	var chalk: Array = []
	for i in 6:
		var q := Kit.new()
		_chalk(q, [8, 5, 0, 7, 4, 3][i])
		var n: Node3D = z.mover("Chalk%d" % i, q, _year_xf(798, 0.0252, 1.49, 0.23))
		n.visible = i == 0
		chalk.append(n)
	var st := {"i": 0}
	var g := year_at(798)
	z.use(S.pol(RW - 0.35, g.x, g.y + 1.45), "Suggest a sign", func() -> void:
		st["i"] = (int(st["i"]) + 1) % 6
		for i in 6:
			(chalk[i] as Node3D).visible = i == int(st["i"])
		host.call("sound", "wood", (z.transform as Transform3D) * S.pol(RW, g.x, g.y + 1.4), 0.4)
		host.call("toast", "This year", "It is only chalk. On the last day whoever came last wipes it off with everybody else's, and then stands here for some time.", 7.0),
		{"sub": "Chalk, and what has been rubbed out", "reach": 1.7, "toward": S.pol(RW, g.x, g.y + 1.45), "wide": 0.45, "id": "chalk"})


## a sign in chalk: its lines only
static func _chalk(k: Kit, which: int) -> void:
	var L: Array = []
	match which:
		8:
			L = [[Vector2(0, -0.4), Vector2(0, 0.42)], [Vector2(0, -0.05), Vector2(0.2, 0.15)], [Vector2(0, -0.05), Vector2(-0.2, 0.15)], [Vector2(0, 0.15), Vector2(0.17, 0.33)], [Vector2(0, 0.15), Vector2(-0.17, 0.33)]]
		5:
			L = [_round(0.36), [Vector2(-0.36, 0), Vector2(0.36, 0)], [Vector2(0, -0.36), Vector2(0, 0.36)], [Vector2(-0.25, -0.25), Vector2(0.25, 0.25)], [Vector2(-0.25, 0.25), Vector2(0.25, -0.25)]]
		0:
			L = [_round(0.36), _round(0.2)]
		7:
			L = [[Vector2(-0.42, -0.3), Vector2(-0.1, 0.32), Vector2(0.08, 0.0), Vector2(0.18, 0.16), Vector2(0.42, -0.3)], [Vector2(-0.42, -0.3), Vector2(0.42, -0.3)]]
		4:
			for y: float in [-0.2, 0.02, 0.24]:
				var p: Array = []
				for i in 13:
					p.append(Vector2(-0.4 + i / 15.0, y + 0.06 * sin(i * PI / 3.0)))
				L.append(p)
		3:
			L = [[Vector2(0, 0.08), Vector2(0, -0.16), Vector2(-0.14, -0.42)], [Vector2(0, -0.16), Vector2(0.15, -0.42)], [Vector2(-0.22, -0.02), Vector2(0.22, 0.0)], _round(0.10, Vector2(0.0, 0.20))]
	for l: Array in L:
		var pts := PackedVector3Array()
		for v: Vector2 in l:
			pts.append(Vector3(v.x, v.y, 0.0))
		k.tube("ne.chalk", pts, 0.014, 5, true)


static func _round(r: float, c := Vector2.ZERO) -> Array:
	var out: Array = []
	for i in 25:
		out.append(c + Vector2(cos(TAU * i / 24.0 + 0.3), sin(TAU * i / 24.0 + 0.3)) * r * (1.0 + 0.02 * sin(i * 2.1)))
	return out


# ------------------------------------------------------------------ what is put down on the way
static func _niche_xf(n: int, side := 0.0) -> Transform3D:
	return S.turn(at_down(n)) * Transform3D(Basis.IDENTITY, Vector3(side, -3.0 * n + 0.522, -RW - 0.15))


static func _left(k: Kit, z: Variant) -> void:
	for n: int in LEFT:
		k.push(_niche_xf(n))
		match str(LEFT[n]):
			"glasses":
				for e: float in [-1.0, 1.0]:
					var c := PackedVector3Array()
					for i in 17:
						c.append(Vector3(e * 0.034 + cos(TAU * i / 16.0) * 0.024, 0.026 + sin(TAU * i / 16.0) * 0.024, 0.03))
					k.tube("m.brass", c, 0.0022, 5)
					k.tube("m.brass", PackedVector3Array([Vector3(e * 0.058, 0.032, 0.03), Vector3(e * 0.055, 0.030, 0.022), Vector3(-e * 0.045, 0.012, 0.016 + 0.004 * e)]), 0.0018, 4)
				k.tube("m.brass", PackedVector3Array([Vector3(-0.011, 0.032, 0.03), Vector3(0, 0.038, 0.03), Vector3(0.011, 0.032, 0.03)]), 0.002, 4)
				k.bx("c.maro", -0.12, 0.0, -0.06, 0.12, 0.004, 0.09, 0.0, "b")
			"letter":
				k.push(Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-72.0)), Vector3(0.02, 0.075, -0.05)))
				k.bx("m.parch", -0.11, -0.075, -0.003, 0.11, 0.075, 0.003, 0.001)
				k.lathe_z("m.lacr", Vector3(0.0, -0.01, 0.003), 0.018, 0.005, 14)
				k.pop()
			"mirror":
				k.push(Transform3D(Basis(Vector3.UP, 0.6), Vector3(-0.02, 0.0, 0.02)))
				k.lathe("m.brzd", PackedVector2Array([Vector2(0.0, 0.012), Vector2(0.02, 0.014), Vector2(0.06, 0.011), Vector2(0.075, 0.012), Vector2(0.082, 0.006), Vector2(0.080, 0.0)]), 28)
				k.bx("m.brzd", 0.075, 0.0, -0.011, 0.185, 0.009, 0.011, 0.003)
				k.pop()
			"flute":
				k.tube("m.white", PackedVector3Array([Vector3(-0.17, 0.014, 0.05), Vector3(-0.02, 0.015, 0.02), Vector3(0.17, 0.014, -0.02)]), PackedFloat32Array([0.013, 0.0115, 0.0135]), 10, true)
				for i in 6:
					k.lathe("m.black" if i != 3 else "m.lacr", PackedVector2Array([Vector2(0.0035, 0.0), Vector2(0.0, 0.0006)]), 8)
				for i in 6:
					var t := (i + 1.0) / 8.0
					k.lathe_at("m.black" if i != 3 else "m.lacr", Vector2(lerpf(-0.13, 0.15, t), lerpf(0.043, -0.016, t)), PackedVector2Array([Vector2(0.0040, 0.0262), Vector2(0.0, 0.0268)]), 8)
			"sword":
				k.push(Transform3D(Basis(Vector3.BACK, deg_to_rad(8.0)) * Basis(Vector3.RIGHT, deg_to_rad(-11.0)), Vector3(0.44, -0.515, 0.40)))
				k.bx("m.beam", -0.013, 0.16, -0.008, 0.013, 0.86, 0.008, 0.005)
				k.tube("c.grey", PackedVector3Array([Vector3(0, 0.0, 0), Vector3(0, 0.15, 0)]), 0.0145, 9, true)
				k.bx("m.beam", -0.05, 0.150, -0.014, 0.05, 0.168, 0.014, 0.004)
				k.pop()
			"candle":
				k.lathe("m.brassd", PackedVector2Array([Vector2(0.06, 0.0), Vector2(0.062, 0.008), Vector2(0.02, 0.014), Vector2(0.018, 0.05), Vector2(0.0, 0.05)]), 18)
				k.lathe("m.white", PackedVector2Array([Vector2(0.013, 0.05), Vector2(0.013, 0.17), Vector2(0.006, 0.176), Vector2(0.0, 0.176)]), 12)
				k.tube("m.black", PackedVector3Array([Vector3(0, 0.175, 0), Vector3(0.002, 0.187, 0)]), 0.0012, 4)
			"crutch":
				k.push(Transform3D(Basis(Vector3.BACK, deg_to_rad(-7.0)) * Basis(Vector3.RIGHT, deg_to_rad(-9.0)), Vector3(-0.28, -0.515, 0.42)))
				k.tube("m.beam", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 0.80, 0)]), PackedFloat32Array([0.013, 0.016]), 9, true)
				for e: float in [-1.0, 1.0]:
					k.tube("m.beam", PackedVector3Array([Vector3(0, 0.62, 0), Vector3(e * 0.03, 0.74, 0), Vector3(e * 0.075, 1.12, 0)]), 0.010, 7, true)
				k.tube("c.wool", PackedVector3Array([Vector3(-0.11, 1.125, 0), Vector3(0, 1.112, 0), Vector3(0.11, 1.125, 0)]), 0.021, 9, true)
				k.sol_box(-0.10, 0.0, -0.05, 0.10, 1.14, 0.05)
				k.pop()
			"boots":
				for e: float in [-1.0, 1.0]:
					k.push(Transform3D(Basis(Vector3.UP, 0.10 * e), Vector3(e * 0.07, 0.0, 0.0)))
					k.bx("m.beam", -0.042, 0.0, -0.11, 0.042, 0.014, 0.13, 0.006)
					k.tube("c.felt", PackedVector3Array([Vector3(0, 0.05, 0.10), Vector3(0, 0.055, 0.03), Vector3(0, 0.07, -0.05)]), PackedFloat32Array([0.030, 0.043, 0.045]), 10, true)
					k.tube("c.felt", PackedVector3Array([Vector3(0, 0.06, -0.055), Vector3(0, 0.18, -0.058), Vector3(0.02 * e, 0.27, -0.045)]), PackedFloat32Array([0.046, 0.047, 0.055]), 12, true)
					k.pop()
			"tag":
				k.push(Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-64.0)) * Basis(Vector3.BACK, 0.12), Vector3(0.0, 0.062, 0.0)))
				k.bx("m.pale", -0.035, -0.062, -0.004, 0.035, 0.062, 0.004, 0.003)
				k.bx("m.black", -0.017, -0.035, 0.004, -0.009, 0.028, 0.0046, 0.0, "n")
				k.bx("m.black", 0.004, -0.028, 0.004, 0.012, 0.034, 0.0046, 0.0, "n")
				k.pop()
				k.tube("m.rope", PackedVector3Array([Vector3(0.0, 0.112, -0.026), Vector3(0.05, 0.06, -0.02), Vector3(0.09, 0.004, 0.03), Vector3(0.14, 0.004, 0.02)]), 0.0025, 5, true)
			"bowl":
				k.lathe("m.maho", PackedVector2Array([Vector2(0.074, 0.0), Vector2(0.072, 0.012), Vector2(0.056, 0.040), Vector2(0.032, 0.052), Vector2(0.032, 0.060), Vector2(0.026, 0.060), Vector2(0.024, 0.054), Vector2(0.0, 0.054)]), 26)
			"pebble":
				k.ball("m.white", Vector3(0.03, 0.013, 0.05), 0.019, 12, 0.7)
		k.pop()
	# a candle that anybody may light
	var cx := _niche_xf(10)
	var fk := Kit.new()
	fk.put(P.flame(fk, 0.030, 0.07), fk.at(Vector3.ZERO))
	var fl: Node3D = z.mover("Flame", fk, cx * Transform3D(Basis.IDENTITY, Vector3(0.0, 0.178, 0.0)))
	var fo: Light3D = z.omni(cx * Vector3(0, 0.26, 0.10), Color(1.0, 0.66, 0.34), 0.7, 3.6, {"att": 1.2, "fog": 0.3, "spec": 0.3, "nogi": true, "name": "Candle"})
	fl.visible = false
	fo.visible = false
	var hst: Node = z.host
	for on: bool in [true, false]:
		z.use(cx * Vector3(0, 0.45, 0.50), "Light it" if on else "Blow it out", func() -> void:
			fl.visible = on
			fo.visible = on
			hst.call("toast", "Lit" if on else "Out", "It is always the same length. Somebody sees to that." if on else "For whoever comes next.", 5.0),
			{"sub": "Somebody has left a light for it", "reach": 1.7, "toward": cx * Vector3(0, 0.14, 0.0), "wide": 0.35, "id": "candle%d" % int(on), "when": func() -> bool: return fl.visible != on, "box": _box(cx, Vector3(-0.09, 0.0, -0.09), Vector3(0.09, 0.2, 0.09))})
	# the top that has not fallen over yet
	var t := Kit.new()
	t.lathe("m.lacr", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.004, 0.004), Vector2(0.030, 0.030), Vector2(0.034, 0.040), Vector2(0.030, 0.047), Vector2(0.008, 0.052), Vector2(0.005, 0.058), Vector2(0.005, 0.082), Vector2(0.0, 0.084)]), 22)
	for i in 3:
		t.bx("m.gilt", 0.027, 0.0395, -0.004, 0.0345, 0.0415, 0.004, 0.0)
		t.push(Transform3D(Basis(Vector3.UP, TAU / 3.0), Vector3.ZERO))
	for i in 3:
		t.pop()
	var top: Node3D = z.mover("Top", t, _niche_xf(2))
	var sp := {"t": 0.0}
	z.tick(func(dt: float) -> void:
		sp["t"] = fmod(float(sp["t"]) + dt, 1000.0)
		var a: float = sp["t"]
		top.transform = _niche_xf(2) * Transform3D(Basis(Vector3.UP, a * 0.9) * Basis(Vector3.RIGHT, 0.13) * Basis(Vector3.UP, a * 7.0), Vector3(0.012 * cos(a * 0.31), 0.0, 0.05 + 0.012 * sin(a * 0.31))))
	var host: Node = z.host
	var w := _niche_xf(19)
	z.use(w * Vector3(0, 0.45, 0.55), "Put something down", func() -> void:
		for it: String in ["beads", "slip", "pen", "bun", "apricots", "candle", "grain", "chip", "scarf", "bowl", "tsampa", "butter", "ink", "card"]:
			if bool(host.call("carries", it)):
				if bool(host.call("leave", it, z, w * Vector3(0.0, 0.002, 0.03), 0.4, "Put down on the way")):
					host.call("toast", "Put down", "It looks as if it had always been there. One comes up by the other stair.", 7.0)
					return
		host.call("toast", "Nothing one could do without", "One goes through one's pockets, and finds that one is attached to all of it.", 6.0),
		{"sub": "It has been swept", "reach": 1.7, "toward": w * Vector3(0, 0.2, 0.1), "wide": 0.7, "id": "put", "plate": _plate(w)})


## a box of a frame's own, in the zone's axes
static func _box(xf: Transform3D, lo: Vector3, hi: Vector3) -> Array:
	var b := xf * AABB(lo, hi - lo)
	return [b.position.x, b.position.y, b.position.z, b.end.x, b.end.y, b.end.z]


static func _plate(w: Transform3D) -> Array:
	var a := w * Vector3(-0.30, 0.004, -0.10)
	var b := w * Vector3(0.30, 0.004, 0.14)
	return [minf(a.x, b.x), a.y, minf(a.z, b.z), maxf(a.x, b.x), maxf(a.z, b.z)]


# ------------------------------------------------------------------ where the day is set down for a breath
static func _shelves(k: Kit, z: Variant) -> void:
	var p := k.part("ne_shelf", 0.0)      # worn where a pack stands: two hollows and a lip
	var rows: Array = []
	for j in 13:
		var row := PackedVector3Array()
		for i in 41:
			var x := -0.70 + i * 1.4 / 40.0
			var zz := lerpf(-0.36, 0.12, j / 12.0)
			var d := 0.0
			for e: float in [-1.0, 1.0]:
				d += 0.052 * exp(-pow((x - e * 0.19) / 0.115, 2.0)) * smoothstep(-0.32, 0.02, zz)
			row.append(Vector3(x, 0.075 - d - 0.018 * smoothstep(0.07, 0.12, zz), zz))
		rows.append(row)
	p.sheet("m.hone", rows, false, -1.0)
	p.bx("m.hone", -0.70, -0.045, -0.02, 0.70, 0.004, 0.118, 0.006, "n")
	for c in 4:      # (a stroke for every load, in fives, by whoever thinks of it)
		var q := k.part("ne_count%d" % c, 14.0)
		var rg := RandomNumberGenerator.new()
		rg.seed = 40 + c
		var fives: int = [3, 5, 2, 4][c]
		for g in fives:
			for i in 5 if g < fives - 1 else 3:
				var x := 0.115 * g + 0.019 * i
				var a := Vector3(x + rg.randf_range(-0.003, 0.003), rg.randf_range(-0.004, 0.004), 0.0)
				var b := Vector3(x + rg.randf_range(-0.005, 0.005), 0.062 + rg.randf_range(-0.006, 0.006), 0.0)
				if i == 4:
					a = Vector3(0.115 * g - 0.010, 0.012, 0.0)
					b = Vector3(0.115 * g + 0.070, 0.050, 0.0)
				q.tube("ne.chalk", PackedVector3Array([a, b]), 0.0024, 4, true)
	for n: int in shelves():
		var xf := S.turn(at_up(n)) * Transform3D(Basis.IDENTITY, Vector3(0, -3.0 * n + 0.862, -RW))
		k.put("ne_shelf", xf)
		k.push(xf)
		k.sol_box(-0.70, -0.04, -0.3, 0.70, 0.05, 0.12)
		k.pop()
		for i in 3:
			var az := at_up(n) + float([-12.4, -12.0, 12.4][i]) + 0.35 * (n % 3)
			k.put("ne_count%d" % ((n * 3 + i + 6) % 4), S.turn(az - (4.5 if i < 2 else 0.0)) * Transform3D(Basis(Vector3.BACK, 0.03 * ((n + i) % 3 - 1)), Vector3(0, -3.0 * n + float([1.62, 1.50, 1.56][i]), -RW + 0.004)))
		k.push(xf)
		if n in [1, 7, 13, 17]:      # water, for whoever has it on their back
			k.put(P.jar(k, 0.10, 0.27, "m.pot", true), k.at(Vector3(0.52, 0.05, -0.18)))
			k.lathe_at("m.maho", Vector2(0.36, -0.12), PackedVector2Array([Vector2(0.0, 0.048), Vector2(0.024, 0.048), Vector2(0.040, 0.095), Vector2(0.036, 0.095), Vector2(0.0, 0.058)]), 14)
		k.pop()
	var host: Node = z.host
	for n: int in [16, 10, 4, 1]:
		var at := S.turn(at_up(n)) * Vector3(0, -3.0 * n + 1.35, -RW + 0.45)
		z.use(at, "Rest the pack", func() -> void:
			host.call("sound", "cloth", (z.transform as Transform3D) * at, 0.6)
			host.call("toast", "For a breath", "One leans back, and it stands by itself. One is a hand taller. Behind one, very quietly, it goes on trickling.", 7.0),
			{"sub": "Twenty-four kilograms", "reach": 1.8, "id": "rest%d" % n, "like": "ne_shelf", "when": func() -> bool: return bool(host.call("has", "pan"))})


# ------------------------------------------------------------------ clocks
const CARD := 0.34      # (how far to the right of a clock its card hangs)

static func clock_xf(j: int) -> Transform3D:
	var n: int = CLOCKS[j][0]
	return S.turn(at_down(n) + 19.0) * Transform3D(Basis.IDENTITY, Vector3(0, -3.0 * n + 1.78, -RW + 0.012))


static func _clocks(k: Kit, z: Variant) -> void:
	var p := k.part("ne_clock", 0.0)      # a case like a house, a dial of brass in its gable, and below it, open to whoever goes by, what swings
	var w0 := 0.178      # (its half breadth at the foot, and at the head: it leans in like every wall of the house)
	var w1 := 0.140
	var broad := func(y: float) -> float: return lerpf(w0, w1, clampf((y + 0.92) / 1.06, 0.0, 1.0))
	p.face("m.pale", PackedVector3Array([Vector3(-w0, -0.92, 0.012), Vector3(w0, -0.92, 0.012), Vector3(w1, 0.14, 0.012), Vector3(-w1, 0.14, 0.012)]), Vector3.BACK)
	for e: float in [-1.0, 1.0]:
		var h := PackedVector2Array([Vector2(e * w0, -0.92), Vector2(e * (w0 - 0.026), -0.92), Vector2(e * (w1 - 0.026), 0.14), Vector2(e * w1, 0.14)])
		if e < 0.0:
			h.reverse()
		P.slab(p, "m.beamd", h, 0.0, 0.118)
	var ff := PackedVector2Array([Vector2(-float(broad.call(-0.16)), -0.16), Vector2(float(broad.call(-0.16)), -0.16), Vector2(w1, 0.14), Vector2(-w1, 0.14)])
	P.slab(p, "m.beamd", ff, 0.100, 0.112)
	p.bx("m.beamd", -w1 - 0.030, 0.140, 0.0, w1 + 0.030, 0.166, 0.150, 0.004, "n")
	p.bx("m.black", -w1 - 0.012, 0.166, 0.0, w1 + 0.012, 0.190, 0.132, 0.003, "n")
	p.bx("m.beamd", -w1 - 0.044, 0.190, 0.0, w1 + 0.044, 0.212, 0.164, 0.004, "n")
	for i in 7:      # (the ends of the beams)
		p.bx("m.brass", -w1 + 0.012 + i * (2.0 * w1 - 0.024) / 6.0 - 0.008, 0.170, 0.128, -w1 + 0.012 + i * (2.0 * w1 - 0.024) / 6.0 + 0.008, 0.186, 0.138, 0.002, "n")
	p.bx("m.beamd", -w0 - 0.018, -0.950, 0.0, w0 + 0.018, -0.915, 0.138, 0.005, "n")
	p.bx("m.beamd", -0.12, -0.985, 0.0, 0.12, -0.950, 0.110, 0.005, "n")
	p.lathe_z("m.brassl", Vector3(0, 0, 0.110), 0.122, 0.004, 40)
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, 0.111)))
	p.lathe("m.brass", PackedVector2Array([Vector2(0.119, 0.0), Vector2(0.121, 0.012), Vector2(0.128, 0.016), Vector2(0.136, 0.010), Vector2(0.138, 0.0)]), 40)
	p.pop()
	for i in 12:
		p.push(Transform3D(Basis(Vector3.BACK, -TAU * i / 12.0), Vector3.ZERO))
		if i % 3 == 0:
			p.lathe_z("m.black", Vector3(0, 0.099, 0.114), 0.0095, 0.002, 12)
		else:
			p.bx("m.black", -0.0026, 0.088, 0.1138, 0.0026, 0.110, 0.1150, 0.0, "n")
		p.pop()
	p.lathe_z("m.black", Vector3(0, 0, 0.114), 0.008, 0.012, 12)
	for e: float in [-1.0, 1.0]:      # its two weights
		p.tube("m.brass", PackedVector3Array([Vector3(e * 0.092, -0.16, 0.05), Vector3(e * 0.092, -0.46 - 0.10 * e, 0.05)]), 0.0014, 4)
		p.push(p.at(Vector3(e * 0.092, -0.58 - 0.10 * e, 0.05)))
		p.lathe("m.brassd", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.018, 0.004), Vector2(0.020, 0.012), Vector2(0.020, 0.105), Vector2(0.016, 0.115), Vector2(0.004, 0.120)]), 14)
		p.pop()
	p.tube("m.brass", PackedVector3Array([Vector3(-0.235, 0.006, 0.0), Vector3(-0.235, 0.006, 0.028)]), 0.004, 5)      # its key, on a nail
	p.tube("m.brass", PackedVector3Array([Vector3(-0.235, 0.002, 0.020), Vector3(-0.235, -0.064, 0.020)]), 0.0045, 6)
	p.lathe_z("m.brass", Vector3(-0.235, -0.074, 0.016), 0.017, 0.007, 12, true)
	var host: Node = z.host
	var hands: Array = []
	var swing: Array = []
	var set_at := {}
	for j in CLOCKS.size():
		var xf := clock_xf(j)
		k.put("ne_clock", xf)
		k.push(xf * Transform3D(Basis.IDENTITY, Vector3(CARD, -0.06, 0.004)))
		k.bx("m.parch", -0.085, -0.115, 0.0, 0.085, 0.115, 0.004, 0.001, "n")
		k.bx("m.brass", -0.05, 0.095, 0.004, 0.05, 0.110, 0.009, 0.002, "n")
		for i in 7:      # what is written on it
			var wd := 0.05 + 0.012 * ((i * 5 + j) % 3)
			k.bx("m.black", -0.065, 0.070 - 0.024 * i, 0.004, -0.065 + wd, 0.075 - 0.024 * i, 0.0046, 0.0, "n")
			k.bx("m.black", 0.030, 0.070 - 0.024 * i, 0.004, 0.030 + 0.006 * (1 + (j + (i if j == 3 else 0)) % 4), 0.075 - 0.024 * i, 0.0046, 0.0, "n")
		k.pop()
		var two: Array = []
		for q: Array in [[0.066, 0.0050, 0.1185], [0.102, 0.0034, 0.1220]]:
			var h := Kit.new()
			h.prism("m.black", PackedVector2Array([Vector2(-q[1], 0.018), Vector2(q[1], 0.018), Vector2(q[1] * 0.5, -q[0]), Vector2(-q[1] * 0.5, -q[0])]), 0.0, 0.0016)
			if q[0] < 0.08:      # (the hour's hand carries a wheel)
				h.lathe_at("m.black", Vector2(0, -0.046), PackedVector2Array([Vector2(0.0125, 0.0), Vector2(0.0125, 0.0016), Vector2(0.0125, 0.0016), Vector2(0.0075, 0.0016), Vector2(0.0075, 0.0016), Vector2(0.0075, 0.0)]), 16)
			var nd: Node3D = z.mover("Hand%d_%d" % [j, two.size()], h)
			two.append([nd, xf * Transform3D(Basis.IDENTITY, Vector3(0, 0, q[2]))])
		hands.append(two)
		var pe := Kit.new()
		pe.tube("m.brass", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, -0.60, 0)]), 0.0028, 5)
		pe.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, -0.60, 0)))
		pe.lathe("m.brassl", PackedVector2Array([Vector2(0.0, -0.013), Vector2(0.030, -0.010), Vector2(0.047, 0.0), Vector2(0.030, 0.010), Vector2(0.0, 0.013)]), 24)
		pe.pop()
		swing.append([z.mover("Swing%d" % j, pe), xf * Transform3D(Basis.IDENTITY, Vector3(0, -0.10, 0.075))])
		var at := xf * Vector3(0, -0.10, 0.32)
		z.use(at, "Put it right", func() -> void:
			set_at[j] = float(host.get("sim_hour"))
			host.call("sound", "clack", (z.transform as Transform3D) * at, 0.5)
			host.call("toast", "It is right", ["It was.", "By four seconds, for today.", "It will want doing again tomorrow, by a minute and a half.", "It will not last.", "It is right. One can almost see it stop being so.", "It is right. By the time one is upstairs it will not be.", "It is right, as a stopped one is."][j], 6.0),
			{"sub": "With the key from the nail", "reach": 1.5, "toward": xf * Vector3(0, 0, 0.10), "wide": 0.30, "id": "set%d" % j, "like": "ne_clock"})
	var was := {"h": -9.0, "t": 0.0}
	z.tick(func(dt: float) -> void:
		# what swings goes at its own pace: beside the last clock it takes three breaths to come back
		was["t"] = float(was["t"]) + dt
		var feet: Vector3 = (z.transform as Transform3D).affine_inverse() * (host.call("eye_feet") as Vector3)
		for j in swing.size():
			var o: Transform3D = swing[j][1]
			if absf(o.origin.y - feet.y) > 9.0:
				continue
			var rate := 1.0 - float(CLOCKS[j][1]) / 86400.0
			var a := float(was["t"]) * rate * TAU / 1.55 + j
			(swing[j][0] as Node3D).transform = o * Transform3D(Basis(Vector3.BACK, 0.105 * sin(a)), Vector3.ZERO)
			var side := signf(sin(a))
			if side != float(was.get(j, side)) and o.origin.distance_to(feet) < 5.0:
				host.call("sound", "tick", (z.transform as Transform3D) * o.origin, 0.35)
			was[j] = side
		var h: float = host.get("sim_hour")
		if absf(h - float(was["h"])) < 0.004:
			return
		was["h"] = h
		for j in CLOCKS.size():
			var rate := 1.0 - float(CLOCKS[j][1]) / 86400.0
			var since := fposmod(h - 5.0, 24.0)
			var t := 5.0 + since * rate      # (they are all put right at the Opening)
			if set_at.has(j):
				var s: float = set_at[j]
				if s >= 5.0 and h >= s or s < 5.0 and h < 5.0 and h >= s:
					t = s + (h - s) * rate
			for i in 2:
				var a := TAU * (fposmod(t, 12.0) / 12.0 if i == 0 else fposmod(t, 1.0))
				(hands[j][i][0] as Node3D).transform = (hands[j][i][1] as Transform3D) * Transform3D(Basis(Vector3.BACK, -a) * Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))


# ------------------------------------------------------------------ grilles
## a leaf of bronze bars, lw wide: hinged at x 0
static func _leaf(k: Kit, lw: float, h: float) -> void:
	k.bx("m.brz2", 0.0, 0.0, -0.022, 0.045, h, 0.022, 0.005)
	k.bx("m.brz2", lw - 0.045, 0.0, -0.022, lw, h, 0.022, 0.005)
	for y: float in ([0.0, 0.94, h - 0.05] if h > 1.6 else [0.0, h - 0.05]):
		k.bx("m.brz2", 0.045, y, -0.018, lw - 0.045, y + 0.05, 0.018, 0.004)
	var n := 7
	for i in n:
		var x := lerpf(0.045, lw - 0.045, (i + 1.0) / (n + 1.0))
		k.tube("m.brz2", PackedVector3Array([Vector3(x, 0.04, 0), Vector3(x, h - 0.03, 0)]), 0.0095, 7)
	if h < 1.6:
		return
	k.push(Transform3D(Basis.IDENTITY, Vector3(lw * 0.5, 1.48, 0)))
	P.wheel(k, 0.30, {"key": "m.brass", "d": 0.03, "rim": 0.03, "n": 8, "both": true})
	k.pop()


static func _grilles(k: Kit, z: Variant) -> void:
	var why := {4: ["The elders' grille", "It is not locked. It is looked at, by somebody one cannot see, until one goes away."], 5: ["The keepers' grille", "Behind it the stair goes on. A card hangs on a string: *If you know who has the key, you know whether you need it.*"],
		6: ["The day's grille", "It is opened once a night, for whoever has the day on their back."]}
	# [which stair, half turn, which side of the landing, ring, gives way to]
	for q: Array in [[false, 3, 1.0, 4, "ElderD"], [true, 3, 1.0, 4, "ElderU"], [false, 6, 1.0, 5, "KeeperD"], [true, 6, 1.0, 5, "KeeperU"], [true, 0, -1.0, 6, "Day"]]:
		var up: bool = q[0]
		var n: int = q[1]
		var az := (at_up(n) if up else at_down(n)) + float(q[2]) * 28.0
		var y := -3.0 * n
		# across the stair: x along it, +z to whoever is asked who they are
		var mid := (RC + RW) * 0.5
		var out := -float(q[2])      # (does x go outward, or in)
		var xf := S.turn(az) * Transform3D(Basis(Vector3.UP, PI * 0.5 * out), Vector3(0, y, -mid))
		var w := RW - RC - 0.10
		k.push(xf)
		for e: float in [-1.0, 1.0]:
			k.bx("m.brz2", minf(e * w * 0.5, e * (w * 0.5 + 0.07)), 0.0, -0.035, maxf(e * w * 0.5, e * (w * 0.5 + 0.07)), 2.50, 0.035, 0.006)
		k.bx("m.brz2", -w * 0.5, 2.12, -0.035, w * 0.5, 2.19, 0.035, 0.006)
		for i in 15:      # what stands over it, as far as the vault
			var x := lerpf(-w * 0.5, w * 0.5, (i + 1.0) / 16.0)
			k.tube("m.brz2", PackedVector3Array([Vector3(x, 2.16, 0), Vector3(x, 3.0 - under(az, x / (mid - RC)) + 0.02, 0)]), 0.0095, 6)
		k.sol_box(-w * 0.5, 2.12, -0.04, w * 0.5, 2.6, 0.04)
		k.pop()
		var ring: int = q[3]
		var host: Node = z.host
		var o := {"rise": 0.0, "open": 1.28, "draw": _leaf, "sound": 0.5, "near": 1.5, "name": (why[ring] as Array)[0], "knock": "Try the grille", "no": why[ring], "t": 0.05}
		if ring == 6:
			o["when"] = func() -> bool: return bool(host.call("carrying_day")) or bool(host.call("may", 5))
		else:
			o["ring"] = ring
		P.door(z, str(q[4]), xf, w, 2.10, o)
	# at the very top, where the stair ends in the air until the stones come down, a gate that goes by them
	var gx := S.turn(at_up(-2) - 27.5) * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, 6.0, -(RC + RW) * 0.5))
	var gd: Dictionary = P.door(z, "Edge", gx, RW - RC - 0.10, 1.12, {"open": 1.35, "draw": _leaf, "sound": 0.4, "when": func() -> bool: return false, "name": "a gate at the edge", "speed": 0.8})
	gd["force"] = false
	k.push(gx)
	for e: float in [-1.0, 1.0]:
		k.bx("m.brz2", minf(e * (RW - RC - 0.10) * 0.5, e * ((RW - RC) * 0.5 + 0.02)), 0.0, -0.035, maxf(e * (RW - RC - 0.10) * 0.5, e * ((RW - RC) * 0.5 + 0.02)), 1.20, 0.035, 0.006)
	k.pop()
	var host_: Node = z.host
	z.tick(func(_dt: float) -> void:
		var up: Node = (host_.get("zones") as Dictionary).get("assembly")
		gd["force"] = up != null and up.has_meta("trap") and float((up.get_meta("trap") as Dictionary)["open"]) > 0.55)
	# a stool and a lamp for whoever has the key, on the landing before each
	for q: Array in [[at_down(3) - 21.0, -9.0], [at_up(3) - 21.0, -9.0], [at_down(6) - 21.0, -18.0], [at_up(6) - 21.0, -18.0]]:
		var xf := S.turn(q[0]) * Transform3D(Basis.IDENTITY, Vector3(0, q[1], -RW + 0.30))
		k.put(P.stool(k), xf)
		k.push(xf)
		k.sol_box(-0.18, 0.0, -0.18, 0.18, 0.45, 0.18)
		k.pop()


# ------------------------------------------------------------------ the windows on the sand
static func _uses(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	var give := func(p: Vector3, title: String, text: String) -> void:
		host.call("sound", "drop", (z.transform as Transform3D) * p, 0.5)
		host.call("toast", title, text, 8.0)
	var a := S.pol(1.75, 0.0, 1.15)
	z.use(a, "Hold out a hand", func() -> void: give.call(a, "Like sleet", "It stings. Nine grains stay in the palm, and are warm."), {"sub": "The sill is worn in the middle", "reach": 1.7, "toward": S.pol(1.2, 0.0, 1.45), "wide": 0.6, "id": "hand0", "view": true})
	var b := S.pol(1.75, 180.0 * 17, -51.0 + 1.15)
	z.use(b, "Hold out a hand", func() -> void:
		give.call(b, "One grain", "It does not land. It arrives. One could stand here and watch it make up its mind.")
		if not bool(host.call("has", "one_grain")):
			host.call("set_flag", "one_grain")
			host.call("give", "grain"), {"sub": "The sill is hardly worn", "reach": 1.7, "toward": S.pol(1.2, 180.0 * 17, -51.0 + 1.45), "wide": 0.6, "id": "hand1", "view": true})
	var c := S.pol(1.75, 180.0 * 8, -24.0 + 1.15)
	z.use(c, "Look across", func() -> void:
		host.call("toast", "On the other stair", "There is a window opposite, and somebody has just gone by it. One hears that they have stopped as well.", 7.0),
		{"sub": "There is another window behind the sand", "reach": 1.7, "toward": S.pol(1.2, 180.0 * 8, -24.0 + 1.45), "wide": 0.6, "id": "across", "view": true})


# ------------------------------------------------------------------ light
static func _light(k: Kit, z: Variant) -> void:
	P.thread(z, Vector2.ZERO, LOW + 0.4, 7.8)
	# what falls lights the way down: a lamp in the well at every turn and a half, and the windows throw their shape on the wall
	var y := 6.6
	var j := 0
	while y > LOW + 1.0:
		var t := clampf(-y / 60.0, 0.0, 1.0)
		var col := Color(1.0, 0.965, 0.91).lerp(Color(1.0, 0.76, 0.48), t)
		z.star(z.omni(Vector3(0, y, 0), col, lerpf(3.2, 3.0, t), 8.0, {"att": 1.0, "shadow": true, "size": 0.05, "spec": 0.25, "fog": 2.2, "nogi": j % 2 == 0, "stands": "ne.well", "name": "Sand%d" % j}), 0.16)
		y -= 4.0
		j += 1
	# the way up has lamps
	var amber := Color(1.0, 0.70, 0.40)
	var lt := P.lantern(k, 0.24, 0.12, 0.27)
	for n in range(-2, 20):
		var at := S.pol(4.02, at_up(n) + 13.0, -3.0 * n + 2.61)
		k.put(lt, k.at(at))
		z.omni(at - Vector3(0, 0.38, 0), amber, 1.35, 4.9, {"att": 0.9, "fog": 0.5, "spec": 0.35, "nogi": n % 2 != 0 or n < 0, "name": "Up%d" % (n + 2)})
	# and over the doors of the way down one small one
	var sc := P.sconce(k, "g.oil")
	for q: Array in CLOCKS.slice(0, 6):
		var n: int = q[0]
		k.put(sc, S.turn(at_down(n) - 20.0) * Transform3D(Basis.IDENTITY, Vector3(0, -3.0 * n + 1.95, -RW + 0.012)))
		z.omni(S.pol(RW - 0.45, at_down(n) - 20.0, -3.0 * n + 2.1), amber, 0.38, 3.6, {"att": 1.1, "fog": 0.4, "spec": 0.3, "nogi": true, "name": "Door%d" % n})
	# whoever came last keeps a lamp at the end of the years
	var e := year_at(799.6)
	k.put(sc, S.turn(e.x) * Transform3D(Basis.IDENTITY, Vector3(0, e.y + 1.86, -RW + 0.012)))
	z.omni(S.pol(RW - 0.42, e.x - 1.5, e.y + 1.98), amber, 0.85, 4.6, {"att": 1.1, "fog": 0.4, "spec": 0.3, "nogi": true, "name": "Last"})
	for q: Array in [[0.0, 26.0, false], [-24.0, 24.0, true], [-47.0, 26.0, true]]:
		z.bounce(Vector3(0, q[0] - 4.0, 0), Vector3(10.6, q[1], 10.6), {"energy": 1.35, "prop": 0.65, "more": q[2], "without": ["m.brass", "m.brz2", "m.gilt", "m.giltm", "ne.rope", "m.thread", "m.brassd", "m.brassl"]})
		z.probe(Vector3(0, q[0] - 4.0, 0), Vector3(10.6, q[1], 10.6), {"off": Vector3(2.9, 1.0, 0), "interior": true, "box": false, "ambe": 0.0})


## where a note stands, for those that know only the year, the landing or the clock
static func placed(q: Dictionary) -> Dictionary:
	if q.has("year"):
		var n: int = q["year"]
		var at := year_at(n)
		var f := _year_xf(n, 0.0, 1.49, 1.0)
		var d := 0.62 if n == PLACES else 0.0      # (three places, and the edge)
		return {"p": S.pol(RW - 0.40, at.x, at.y + 1.45), "toward": f.origin, "reach": 1.6, "wide": 0.34 + d * 0.4, "box": _box(f, Vector3(-0.15 - d, -0.15, -0.06), Vector3(0.15, 0.15, 0.08))}
	if q.has("left"):
		var n: int = q["left"]
		var f := _niche_xf(n)
		var o := {"p": f * Vector3(0, 0.45, 0.50), "toward": f * Vector3(0, 0.08, 0.02), "reach": 1.7, "wide": 0.55, "box": _box(f, Vector3(-0.27, 0.0, -0.13), Vector3(0.27, 0.40, 0.14))}
		if q["id"] in ["crutch", "sword"]:
			var e := -0.28 if q["id"] == "crutch" else 0.44
			o["box"] = _box(f, Vector3(e - 0.16, -0.515, 0.16), Vector3(e + 0.16, 0.66, 0.46))
			o["toward"] = f * Vector3(e, 0.10, 0.30)
		return o
	if q.has("clock"):
		var f := clock_xf(q["clock"])
		return {"p": f * Vector3(CARD, -0.10, 0.34), "toward": f * Vector3(CARD, -0.06, 0.0), "reach": 1.5, "wide": 0.22, "box": _box(f, Vector3(CARD - 0.10, -0.19, -0.01), Vector3(CARD + 0.10, 0.08, 0.04))}
	if q.has("shelf"):
		var f := S.turn(at_up(q["shelf"])) * Transform3D(Basis.IDENTITY, Vector3(0, -3.0 * int(q["shelf"]) + 0.9, -RW))
		return {"p": f * Vector3(0, 0.35, 0.45), "toward": f * Vector3(0, 0.02, 0.0), "reach": 1.8, "wide": 0.8, "like": "ne_shelf"}
	if q.has("up"):
		var a: float = at_up(q["up"][0]) + float(q["up"][1])
		var c := S.pol(RW - 0.09, a, S.height(way(true), a) + float(q["up"][2]))
		return {"p": S.pol(RW - 0.45, a, c.y + 0.2), "toward": c, "reach": 1.6, "wide": 0.4, "box": _box(S.turn(a) * Transform3D(Basis.IDENTITY, Vector3(0, c.y, -RW + 0.09)), Vector3(-0.55, -0.22, -0.05), Vector3(0.55, 0.22, 0.05))}
	if q.has("down"):
		var a: float = at_down(q["down"][0]) + float(q["down"][1])
		var c := S.pol(RW, a, -3.0 * int(q["down"][0]) + float(q["down"][2]))
		return {"p": S.pol(RW - 0.55, a, c.y + 0.5), "toward": c, "reach": 2.0, "wide": 0.6, "box": _box(S.turn(a) * Transform3D(Basis.IDENTITY, Vector3(0, c.y, -RW)), Vector3(-0.7, -0.10, -0.03), Vector3(0.7, 0.14, 0.05))}
	if q.has("board"):
		var f := between()
		return {"p": f * Vector3(3.80, 1.50, 0.75), "toward": f * Vector3(3.93, 1.52, 0.2), "reach": 1.8, "wide": 0.5, "box": _box(f, Vector3(3.54, 1.14, 0.17), Vector3(4.32, 1.92, 0.25))}
	if q.has("between"):
		var f := between()
		return {"p": f * Vector3(2.95, 1.45, 0.55), "toward": f * Vector3(3.02, 1.45, 0.09), "reach": 1.7, "wide": 0.8, "box": _box(f, Vector3(2.5, 0.93, 0.05), Vector3(3.55, 2.0, 0.14))}
	return {}


## what a mason left: an iron wedge in the last joint, and a pencil's line of lead in the first
static func _joints(k: Kit) -> void:
	var c := S.pol(RW, at_down(15) + 52.0, -45.17)
	k.push(S.turn(at_down(15) + 52.0) * Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, c.y, -RW)))
	k.prism("m.iron", PackedVector2Array([Vector2(-0.026, -0.10), Vector2(0.026, -0.10), Vector2(0.030, 0.085), Vector2(-0.030, 0.085)]), -0.012, 0.014, {"bot": true})
	k.bx("m.iron", -0.036, -0.018, 0.070, 0.036, 0.020, 0.092, 0.006)
	k.pop()


static func places() -> Array:
	var out: Array = []
	var rest: Array = []
	for n: int in shelves():
		var p := S.pol(RW - 0.75, at_up(n), -3.0 * n)
		rest.append([p.x, p.y, p.z, fposmod(at_up(n) + 180.0, 360.0)])
	out.append({"id": "nec.rest", "room": "nec.b", "name": "a shelf for the load", "acts": ["REST"], "work": "porter", "pose": "stand", "h": 0.0, "at": rest})
	var keep: Array = []
	for q: Array in [[at_down(3) - 21.0, -9.0], [at_up(3) - 21.0, -9.0], [at_down(6) - 21.0, -18.0], [at_up(6) - 21.0, -18.0]]:
		var p := S.pol(RW - 0.30, q[0], q[1])
		keep.append([p.x, p.y, p.z, fposmod(float(q[0]) + 180.0, 360.0)])
	out.append({"id": "nec.keep", "room": "nec.a", "name": "a stool by a grille", "acts": ["GUARD", "KEEP"], "pose": "sit", "h": 0.45, "at": keep})
	return out


static func stores() -> Array:
	return []
