extends RefCounted
## THE HOUSE OF THE NINTH SPOKE, THE PLAN AS DATA (2026-12-28): the Black Ninth's monastery in the Dry Hollow, its rooms and what joins
## them. godot/black_ninth/PLAN.md says why each is as it is. Nothing here draws: the zone builders (bn_z_*.gd) draw these records; audit()
## and the drawings read them. The same shape as the Sanctum's plan (sanctum/sn_plan.gd), whose helpers it uses, so its host, tools and tests
## take either.
##   x east, y up, z south, metres; the origin is the tower's axis on the temple's floor. One comes from the south and walks north (-z).
##   The sky puts the site at 60 degrees SOUTH (krator/sky_model.gd): the sun stands in the north at noon, behind the house: the front has never been in the sun.
##   The house stands on a hill of its own (the owner, 2026-12-28): its foot at Y_PLAIN, a cleft in its south flank for the stair, a crag behind the temple.
## Every name, count and rite is *proposed* until the owner rules.

const Sn := preload("res://sanctum/sn_plan.gd")

const SITE := Vector2(1038, 1552)
const DAY := 182.0               # the autumn equinox (krator/sky_model.gd, at this place): the sun goes down at six in the west, and comes up at six in the saddle in the
# east; the larches in the court are gold. The first evening is a Manḍē: the smugglers' night
const HOUR := 17.7               # one comes at dusk, and a game day is 72 real minutes: forty minutes' walk is the night
const WEEK := ["mande", "tyusde", "vensde", "tarsde", "phiraide", "saarde", "sande"]      # (KTownRota.weekday counts from Manḍē: day 182 is one)

## WHERE TWO ZONES CAN SEE ONE ANOTHER, for those that do so at a door or a window only: [one, other, how near the eye has to be (m), the places (world)]. Every
## other pair goes by `sees`. A zone that is not named here nor in the other's `sees` is never drawn with it
const JOINTS := [
	["gorge", "court", 44.0, [Vector3(0, -10.4, 124)]],
	["court", "dojo", 13.0, [Vector3(28, -3.4, 77.8)]],
	["court", "quarters", 13.0, [Vector3(-28, -3.4, 71), Vector3(-28, -3.4, 53)]],
	["court", "under", 13.0, [Vector3(17, -10.4, 84), Vector3(-17, -10.4, 84)]],
	["temple", "court", 54.0, [Vector3(0, 1.6, 38)]],      # (its great door stands open day and night: whoever turns round before the wheel sees the yard through it)
	["temple", "shell", 54.0, [Vector3(0, 1.6, 38)]],
	["temple", "mouth", 54.0, [Vector3(0, 1.6, -14)]],      # (past the idol's side and through both doors behind it: the ninth face over its water. From the hall's own door as well:
	# while it was drawn from half way down the hall only, whoever came in saw the evening sky under the god's elbows)
	["mouth", "temple", 9.0, [Vector3(0, 1.6, -27), Vector3(0, 1.6, -34), Vector3(0, 1.6, -41)]],      # (and back, to the idol's back)
	["mouth", "shell", 14.0, [Vector3(-10, 16.6, -20)]],
	["mouth", "s2", 14.0, [Vector3(-10, 16.6, -20)]],
	["s2", "shell", 8.0, [Vector3(-7.8, 16.6, -13.4)]],
	["s4", "shell", 9.0, [Vector3(-9, 28.1, 14.4), Vector3(-1, 31.0, 14.4), Vector3(6, 35.1, 14.4)]],
	["s4", "court", 9.0, [Vector3(-9, 28.1, 15.4), Vector3(-1, 31.0, 15.4), Vector3(6, 35.1, 15.4)]],
	["s4", "course", 6.0, [Vector3(6, 35.1, 15.4)]],      # (from the stair's upper landing, into the same open yard)
	["s4", "s5", 9.0, [Vector3(-1, 31.0, 14.4), Vector3(6, 35.1, 14.4), Vector3(10.9, 35.1, -10.9)]],      # (the last: where the house's own stair comes into the next lane)
	["s5", "shell", 5.0, [Vector3(5.5, 35.1, 12.8)]],
	["s5", "court", 5.0, [Vector3(5.5, 35.1, 12.8)]],
	["s5", "s4", 9.0, [Vector3(5.5, 35.1, 12.8), Vector3(10.9, 35.1, -10.9)]],
	["s5", "s6", 10.0, [Vector3(7.6, 38.0, -3.7), Vector3(-10.1, 38.0, -10.7)]],      # (up the stair behind the glasses; and at the head of the house's own)
	["s6", "s5", 8.0, [Vector3(7.6, 40.6, -3.7), Vector3(-10.4, 40.6, -10.9)]],      # (down the same two: two hundred coats of six stuffs each, seen from nowhere else in the room)
	["s2", "kora", 4.2, [Vector3(-11.6, 16.6, -9.9)]],      # the head of the hollow pillar
	["kora", "s2", 6.0, [Vector3(-11.6, 16.6, -9.9)]],
	["s9", "court", 13.0, [Vector3(0, 66.6, 0)]],      # (to the end of the plank that goes out over the tiles)
	["s9", "gorge", 13.0, [Vector3(0, 66.6, 0)]],      # (and the whole way one came is under it)
	["s9", "course", 13.0, [Vector3(0, 66.6, 0)]],      # (its yard lies open to the sky east of the courts: without it one looks through the hill on to the plain's snow, forty metres under it)
	["course", "kora", 14.0, [Vector3(25.6, 1.6, -19)]],
	["kora", "course", 5.0, [Vector3(25.6, 1.6, -19)]],      # (its leaves are the kora's own, and shut till one is nearer than this)
	["course", "dojo", 16.0, [Vector3(38, -2.9, 45)]],
	["dojo", "court", 13.0, [Vector3(28, -3.4, 77.8)]],
	["dojo", "shell", 13.0, [Vector3(28, -3.4, 77.8)]],      # (with every court its eaves, its roofs and the cliffs behind them: without the shell a yard seen through a door ends in the open sky)
	["dojo", "course", 16.0, [Vector3(38, -2.9, 45)]],
	["quarters", "court", 13.0, [Vector3(-28, -3.4, 71), Vector3(-28, -3.4, 53)]],
	["quarters", "shell", 13.0, [Vector3(-28, -3.4, 71), Vector3(-28, -3.4, 53)]],
	["under", "court", 13.0, [Vector3(17, -10.4, 82), Vector3(-17, -10.4, 82)]],
	["under", "shell", 13.0, [Vector3(17, -10.4, 82), Vector3(-17, -10.4, 82)]],
	["under", "deep", 9.0, [Vector3(-37.5, -10.4, 23)]],
	["under", "quarters", 6.0, [Vector3(-39, -3.2, 34.4)]],      # (the vats' gallery, and the Comb's last door)
	["quarters", "under", 6.0, [Vector3(-39, -3.2, 34.4)]]]


## the joint of two zones, or nothing (then `sees` says it)
static func joint(a: String, b: String) -> Array:
	for q: Array in JOINTS:
		if q[0] == a and q[1] == b:
			return q
	return []

# the levels
const Y_PLAIN := -36.0           # the hollow's floor, round the hill
const Y_DEEP := -42.0            # the rim one walks on round what lies under the house (PLAN.md, section 10); its pit goes down another twelve
const Y_FOOT := -34.0            # the foot of the gorge stair
const Y_LOW := -12.0             # the gate, the lower court, the undercroft
const Y_UP := -5.0               # the upper court, the dojo, the quarters

# the ground: z of the lines the walk crosses
const Z_ROAD := 262.0            # where the road comes round the last rock, and one sees all of it
const Z_FOOT := 216.0
const Z_GATE := 130.0            # the gatehouse's outer face
const Z_YARD := 118.0            # ... and its inner one
const Z_WALL := 84.0             # the wall that holds the upper court up
const Z_STEP := 48.0             # the foot of the temple's steps
const Z_FRONT := 38.0            # the temple's front
const POD := 25.5                # half the podium

## the tower's storeys, from the second: [floor, clear height, half its outside, the side whose wall is hollow (N W S E), the hue]
const STOREYS := {
	2: [15.0, 5.4, 13.8, "W", "saffron"], 3: [21.0, 4.9, 13.3, "S", "gold"], 4: [26.5, 6.4, 12.8, "E", "green"], 5: [33.5, 4.9, 12.3, "N", "turquoise"],
	6: [39.0, 5.9, 11.8, "W", "blue"], 7: [45.5, 6.9, 11.3, "S", "violet"], 8: [53.0, 4.9, 10.8, "E", "white"], 9: [58.5, 5.9, 10.0, "", "black"]}
const CROWN := 65.0
const THICK := 3.1               # a storey's wall: 0.8 m outside, a stair of 1.3, 0.5 inside, and half a metre for the taper
const SKIN := 0.8
const WAY := 1.3
const PIER := 5.0                # the four piers under the tower, and where they stand (their middles)
const PIER_AT := 9.9
const HOLLOW := Vector2(-9.9, -9.9)      # the one with a stair in it
const HOLLOW_R := 1.95

## the eight colours, in the order one meets them (srgb): the dye itself, and the light of a lamp behind paper of that colour
const HUES := {
	"crimson": ["8e1620", Color(1.0, 0.13, 0.08)], "saffron": ["d8961a", Color(1.0, 0.56, 0.12)], "gold": ["c9a136", Color(1.0, 0.70, 0.26)], "green": ["2f6b3c", Color(0.10, 0.62, 0.05)],
	"turquoise": ["1f8f8c", Color(0.02, 0.56, 0.50)], "blue": ["22407f", Color(0.05, 0.17, 1.0)], "violet": ["55307f", Color(0.52, 0.22, 1.0)], "white": ["e8e4da", Color(1.0, 0.96, 0.88)]}
const EIGHT := ["crimson", "saffron", "gold", "green", "turquoise", "blue", "violet", "white"]


static func floor_of(n: int) -> float:
	return STOREYS[n][0]


static func half_of(n: int) -> float:       # of the room
	return float(STOREYS[n][2]) - THICK


# ------------------------------------------------------------------ frames: every zone in the world's own axes, set at its own floor
static func frame(at: Vector3, yaw_deg := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, deg_to_rad(yaw_deg)), at)


static func frames() -> Dictionary:
	var f := {
		"shell": Transform3D.IDENTITY,
		"gorge": frame(Vector3(0, Y_LOW, Z_GATE)),
		"court": frame(Vector3(0, Y_LOW, Z_WALL)),
		"temple": Transform3D.IDENTITY,
		"kora": Transform3D.IDENTITY,
		"mouth": frame(Vector3(0, 0, -25.4)),
		"under": frame(Vector3(0, Y_LOW, 0)),
		"deep": frame(Vector3(0, Y_DEEP, 0)),
		"quarters": frame(Vector3(-39, Y_UP, 82)),
		"dojo": frame(Vector3(39, Y_UP + 0.5, 80)),
		"course": frame(Vector3(38, Y_UP, 44)),
	}
	for n: int in STOREYS:
		f["s%d" % n] = frame(Vector3(0, STOREYS[n][0], 0))
	return f


# ------------------------------------------------------------------ the zones, in the order of the walk
## as sanctum/sn_plan.gd: exp, eye: the eye's setting; fog: density x 1000; sees: what is drawn from it; hour: what the light was drawn for; hue: the
## one colour that is in its stuff; lux: the plan's, not a measurement; rev: [room size, wet]; sky: the open air shows (the host lets the clock move it)
const ZONES := {
	"gorge": {"title": "The Eight Who Lean", "sub": "Whoever cut them cut the faces last. Somebody else took them off.", "grammar": "rock", "hue": "eight", "hour": 17.7, "exp": 1.0, "fog": 2.2, "sky": true, "sees": ["shell", "court"], "lux": 400, "rev": [0.6, 0.10], "bounces": 20},
	"court": {"title": "The Lower Court", "sub": "Everything that was somebody else's comes in here", "grammar": "yard", "hue": "crimson", "hour": 18.2, "exp": 1.0, "fog": 1.8, "sky": true, "sees": ["shell", "gorge", "temple"], "lux": 60, "rev": [0.4, 0.05], "bounces": 23},
	"temple": {"title": "The Temple of the Turned Wheel", "sub": "He has his back to you. It is not personal.", "grammar": "temple", "hue": "crimson", "hour": 19.0, "exp": 1.0, "amb": 0.04, "ambc": Color(0.42, 0.50, 0.72), "fog": 1.0, "gif": 0.04, "fogc": Color(0.62, 0.58, 0.68), "sees": ["court", "kora", "shell"], "lux": 30, "rev": [0.85, 0.34], "bounces": 27},
	"kora": {"title": "The Kora of Masks", "sub": "The left hand to the wall. The left.", "grammar": "temple", "hue": "eight", "hour": 19.3, "exp": 1.0, "eye": 2.0, "amb": 0.05, "ambc": Color(0.42, 0.50, 0.72), "fog": 3.0, "gif": 0.12, "sees": ["temple", "mouth"], "lux": 25, "rev": [0.6, 0.24], "bounces": 19},
	"mouth": {"title": "The Mouth", "sub": "The ninth one is a door", "grammar": "rock", "hue": "crimson", "hour": 19.6, "exp": 1.0, "amb": 0.03, "ambc": Color(0.42, 0.50, 0.72), "fog": 7.0, "gif": 0.20, "sees": ["kora", "s2", "shell"], "lux": 15, "rev": [0.95, 0.46], "bounces": 29},
	"under": {"title": "The Charity", "sub": "Nobody in it has ever been sold", "grammar": "works", "hue": "none", "hour": 20.0, "exp": 1.0, "fog": 8.0, "gif": 0.15, "sees": ["kora", "deep"], "lux": 10, "rev": [0.9, 0.44], "bounces": 24},
	"deep": {"title": "The Ninth Spoke", "sub": "No. 1. It was here before the house. There is no column for it.", "grammar": "rock", "hue": "eight", "hour": 1.0, "exp": 1.0, "eye": 1.2, "amb": 0.02, "ambc": Color(0.42, 0.50, 0.72), "fog": 6.0, "gif": 0.25, "sees": ["under"], "lux": 8, "rev": [0.98, 0.40], "bounces": 38},
	"quarters": {"title": "The Comb", "sub": "Seventy-two holes, sixty-four sleepers", "grammar": "quarters", "hue": "none", "hour": 20.4, "exp": 1.0, "fog": 4.0, "gif": 0.12, "sees": ["court"], "lux": 20, "rev": [0.55, 0.16], "bounces": 31},
	"dojo": {"title": "The Hall of the Withheld Storm", "sub": "Bow if you like. They will hit you while you do it.", "grammar": "dojo", "hue": "violet", "hour": 20.8, "exp": 1.0, "fog": 3.6, "gif": 0.15, "sees": ["court", "course"], "lux": 60, "rev": [0.65, 0.22], "bounces": 27},
	"course": {"title": "The Eight Kindnesses", "sub": "Each is named for what it spares you", "grammar": "rock", "hue": "none", "hour": 21.0, "exp": 1.0, "fog": 5.0, "gif": 0.15, "sky": true, "sees": ["dojo", "shell", "kora"], "lux": 40, "rev": [0.7, 0.24], "bounces": 23},
	"s2": {"title": "The Library of Errors", "sub": "Saffron. Every book in it is right except the ones they wrote", "grammar": "storey", "hue": "saffron", "hour": 22.0, "exp": 1.0, "amber": 0.30, "amb": 0.045, "ambc": Color(0.42, 0.50, 0.72), "fog": 4.0, "gif": 0.12, "sees": ["mouth", "s3", "shell"], "lux": 60, "rev": [0.4, 0.10], "bounces": 16},
	"s3": {"title": "The Counting House", "sub": "Gold. The Sultan takes a fifth. This is the sixth.", "grammar": "storey", "hue": "gold", "hour": 22.8, "exp": 1.0, "amber": 0.12, "amb": 0.045, "ambc": Color(0.42, 0.50, 0.72), "fog": 4.0, "gif": 0.12, "sees": ["s2", "s4"], "lux": 50, "rev": [0.4, 0.14], "bounces": 11},
	"s4": {"title": "The Garden of Bad Herbs", "sub": "Green. It is polite to be offered tea", "grammar": "storey", "hue": "green", "hour": 23.6, "exp": 1.0, "amb": 0.045, "ambc": Color(0.42, 0.50, 0.72), "fog": 6.0, "gif": 0.15, "sees": ["s3", "s5", "shell"], "lux": 90, "rev": [0.4, 0.10], "bounces": 13},
	"s5": {"title": "The Wardrobe of Other People", "sub": "Turquoise. Two hundred of them, on hooks", "grammar": "storey", "hue": "turquoise", "hour": 0.6, "exp": 1.0, "eye": 1.15, "amb": 0.045, "ambc": Color(0.42, 0.50, 0.72), "fog": 3.5, "gif": 0.10, "sees": ["s4", "s6", "shell"], "lux": 120, "rev": [0.35, 0.08], "bounces": 13},
	"s6": {"title": "The Sleepers", "sub": "Blue. There is nobody here.", "grammar": "storey", "hue": "blue", "hour": 2.0, "exp": 1.0, "amb": 0.045, "ambc": Color(0.42, 0.50, 0.72), "eye": 1.25, "fog": 5.0, "gif": 0.12, "sees": ["s5", "s7", "shell"], "lux": 6, "rev": [0.55, 0.24], "bounces": 10},
	"s7": {"title": "The Veil", "sub": "Violet. He will hear you. He will not answer.", "grammar": "storey", "hue": "violet", "hour": 3.4, "exp": 1.0, "amb": 0.045, "ambc": Color(0.42, 0.50, 0.72), "fog": 5.0, "gif": 0.15, "sky": true, "shine": false, "sees": ["s6", "s8", "shell"], "lux": 25, "rev": [0.6, 0.24], "bounces": 11},
	"s8": {"title": "The Nine Abbots", "sub": "White. One of them is the Abbot.", "grammar": "storey", "hue": "white", "hour": 4.6, "exp": 0.44, "amb": 0.26, "ambc": Color(1.0, 0.99, 0.965), "fog": 0.0, "gif": 0.0, "sees": ["s7", "s9"], "lux": 900, "rev": [0.5, 0.30], "bounces": 12},
	"s9": {"title": "The Shadow Abbot's Chambers", "sub": "No colour. Nobody has climbed to this door by the stairs before.", "grammar": "storey", "hue": "black", "hour": 5.6, "exp": 1.0, "amber": 0.30, "fog": 4.0, "gif": 0.12, "sees": ["s8", "shell"], "lux": 12, "rev": [0.35, 0.10], "bounces": 13},
	"shell": {"title": "The House of the Ninth Spoke", "sub": "", "grammar": "outside", "hue": "black", "hour": 17.7, "exp": 1.0, "fog": 1.2, "sky": true, "sees": [], "lux": 100, "rev": [0.1, 0.02], "bounces": 20},
}


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return Sn.rect(x0, z0, x1, z1)


static func ngon(n: int, r: float, first := 0.0, c := Vector2.ZERO) -> PackedVector2Array:
	return Sn.ngon(n, r, first, c)


static func area(p: PackedVector2Array) -> float:
	return Sn.area(p)


static func world_poly(r: Dictionary, fr: Dictionary) -> PackedVector2Array:
	return Sn.world_poly(r, fr)


## the temple's hall: the four piers stand in the corners of its north half, and the hall goes round them
static func hall_poly() -> PackedVector2Array:
	const H := 12.4
	const P := 7.4
	return PackedVector2Array([Vector2(-P, -H), Vector2(P, -H), Vector2(P, -P), Vector2(H, -P), Vector2(H, P), Vector2(P, P), Vector2(P, H), Vector2(H, H), Vector2(H, 30.4),
		Vector2(-H, 30.4), Vector2(-H, H), Vector2(-P, H), Vector2(-P, P), Vector2(-H, P), Vector2(-H, -P), Vector2(-P, -P)])


## a storey's hollow wall: from its landing (a corner of this storey) to the next storey's, one turn on. Four corners in the storey's axes, the first two
## at the landing. (The tower tapers by half a metre a storey, so the way through its wall leans in by as much)
static func hollow(n: int) -> PackedVector2Array:
	var o: float = STOREYS[n][2]
	var q: float = STOREYS[n + 1][2]
	var a0 := o - SKIN
	var a1 := o - SKIN - WAY
	var b0 := q - SKIN
	var b1 := q - SKIN - WAY
	# west: from the north-west corner to the south-west one; then the same, a quarter turn on against the hand
	var p := [Vector2(-a0, -a0), Vector2(-a1, -a0), Vector2(-b1, b1), Vector2(-b0, b1)]
	var turns := {"W": 0, "S": 1, "E": 2, "N": 3}
	var out := PackedVector2Array()
	for v: Vector2 in p:
		var w := v
		for i in int(turns[STOREYS[n][3]]):
			w = Vector2(w.y, -w.x)      # (seen from above, z down the sheet: north, west, south, east, north)
		out.append(w)
	return out


## THE HOLLOW PILLAR'S STAIR: [from, to (world heights), the angle at which it begins, the angle of one step, how many steps]; angles from +x toward +z, so it goes up
## against the hand. Before each door lies a landing, from LANDING[0] down to LANDING[1], and the next flight begins only where the landing ends: nothing may pass
## before a door at the height of one's knees. (The kora draws it, the residents walk it, both from here.)
const LANDING := [PI + 0.42, PI - 0.86]
static func pillar() -> Array:
	return [[Y_LOW, 0.0, LANDING[0] + 0.2094 * 75, -0.2094, 75], [0.0, 15.0, LANDING[1], -(TAU * 3.0 - float(LANDING[0]) + float(LANDING[1])) / 94.0, 94]]


## the rooms: id, zone, name, floor (local y), clear height, plan (local x, z); state; density (m2 a piece of furniture); open: no roof or no walls of its
## own; low: how far its deepest floor lies under it; deep: what its walls and niches take behind the edge of its floor, one number or one an edge
static func rooms() -> Array:
	var R: Array = []
	var add := func(id: String, zone: String, name: String, y: float, h: float, poly: PackedVector2Array, o := {}) -> void:
		var r := {"id": id, "zone": zone, "name": name, "y": y, "h": h, "poly": poly, "state": "kept", "density": 12.0}
		r.merge(o, true)
		R.append(r)
	# ---- I. the gorge: its stair climbs 22 m past the giants
	add.call("gor.road", "gorge", "The Last Bend", -24.0, 90.0, PackedVector2Array([Vector2(-9, 86.2), Vector2(9, 86.2), Vector2(13, 92), Vector2(18, 100), Vector2(25, 107), Vector2(33, 113), Vector2(52, 126), Vector2(52, 134),
		Vector2(30, 134), Vector2(18, 124), Vector2(8, 113), Vector2(-1, 103), Vector2(-9, 98)]), {"open": true, "low": 0.5, "density": 60.0})      # (it comes in from the east along the crest: bn_land.gd, stair_x)
	add.call("gor.stair", "gorge", "The Eight Who Lean", -22.0, 70.0, rect(-9, 12, 9, 86), {"open": true, "low": 0.5, "density": 60.0, "deep": [0.2, 0.6, 0.2, 3.8]})
	add.call("gor.fore", "gorge", "The Ninth Niche", 0.0, 48.0, rect(-14, 0.2, 12, 12), {"open": true, "density": 40.0})
	# ---- the gate and the courts (the court's own axes: z 0 is the wall that holds the upper court up)
	add.call("gat.way", "court", "The Gate of Left Hands", 0.0, 6.6, rect(-2.6, 34, 2.6, 46), {"density": 20.0})
	add.call("gat.wheel", "court", "The Wheel in the Gate", 0.0, 6.6, rect(-10.4, 35.2, -3.4, 44.8), {"density": 20.0})
	add.call("gat.tally", "court", "The Tally Room", 0.0, 3.4, rect(3.4, 35.2, 10.4, 44.8), {"density": 5.0})
	add.call("cou.low", "court", "The Lower Court", 0.0, 60.0, rect(-40, 0.6, 40, 33.4), {"open": true, "density": 40.0})
	add.call("cou.up", "court", "The Upper Court", Y_UP - Y_LOW, 60.0, rect(-28, Z_STEP - Z_WALL, 28, -0.6), {"open": true, "density": 40.0})
	add.call("cou.steps", "court", "The Temple Steps", Y_UP - Y_LOW, 60.0, rect(-8, Z_FRONT - Z_WALL, 8, Z_STEP - Z_WALL), {"open": true, "density": 100.0})
	add.call("cou.ronin", "court", "What They Are Owed", 0.0, 4.2, rect(-52, 2, -41.2, 32), {"density": 5.0})
	add.call("cou.mules", "court", "The Mules", 0.0, 3.4, rect(41.2, 2, 52, 32), {"density": 12.0})
	add.call("cou.loft", "court", "The Shelves", 4.0, 2.9, rect(41.2, 2, 52, 32), {"density": 6.0})
	# ---- III. the temple
	add.call("tem.porch", "temple", "The Porch", 0.0, 12.0, rect(-6, 31.8, 6, Z_FRONT), {"density": 30.0})
	add.call("tem.shoes", "temple", "The Shoes", 0.0, 3.4, rect(-13.6, 32.0, -7.4, 36.6), {"density": 3.0})
	add.call("tem.hall", "temple", "The Temple of the Turned Wheel", 0.0, 13.6, hall_poly(), {"density": 14.0, "deep": 0.6})
	# ---- IV. the way round it
	add.call("kor.east", "kora", "What Was Taken", 0.0, 7.4, rect(15.4, -15.4, 22.4, 28), {"density": 6.0, "deep": [0.0, 1.8, 0.8, 0.8]})
	add.call("kor.north", "kora", "What Was Paid", 0.0, 7.4, rect(-22.4, -22.4, 22.4, -15.4), {"density": 6.0, "deep": [0.8, 0.8, 0.0, 0.8]})
	add.call("kor.west", "kora", "What Was Made", 0.0, 7.4, rect(-22.4, -15.4, -15.4, 28), {"density": 6.0, "deep": [0.0, 0.8, 0.8, 1.8]})
	add.call("kor.vault", "kora", "The Pledges", 0.0, 4.6, rect(15.4, 29.6, 22.4, 36.6), {"density": 4.0})
	add.call("kor.bench", "kora", "The Maskmaker", 0.0, 4.6, rect(-22.4, 29.6, -15.4, 36.6), {"density": 4.0})
	add.call("pil.shaft", "kora", "The Hollow Pillar", Y_LOW, 29.6, ngon(16, HOLLOW_R, 0.0, HOLLOW), {"density": 60.0, "deep": 0.3, "open": true})
	# ---- V. the Mouth, and the stair behind it (the zone's own axes: z 0 is the arch one comes in by)
	add.call("mou.cave", "mouth", "The Mouth", 0.0, 15.0, rect(-10, -16.6, 10, 0), {"density": 80.0, "low": 2.4, "deep": 0.6})
	add.call("mou.throat", "mouth", "The Gullet", 0.6, 9.2, rect(-13.6, -21.4, 1.7, -18.6), {"density": 80.0})
	add.call("mou.gullet", "mouth", "The Gullet, Climbing", 5.5, 12.4, rect(-13.6, -18.6, -11.2, 1.0), {"density": 80.0})
	add.call("mou.bridge", "mouth", "The Bridge Over the Roof", 15.0, 40.0, PackedVector2Array([Vector2(-13.6, 1.0), Vector2(-6.6, 1.0), Vector2(-6.6, 11.6), Vector2(-9.0, 11.6), Vector2(-9.0, 3.6), Vector2(-13.6, 3.6)]), {"density": 80.0, "open": true})
	# ---- under it all
	add.call("und.water", "under", "The Black Water", 0.0, 10.6, rect(-6.6, -12, 13.4, 22), {"density": 80.0, "low": 3.0, "deep": 0.6})
	add.call("und.charity", "under", "The Charity", 0.0, 3.2, rect(14.6, 19.0, 17.4, 60.6), {"density": 8.0, "deep": [0.3, 5.0, 0.3, 5.0]})
	add.call("und.panel", "under", "Behind the Course of Stone", 0.0, 2.5, rect(-10.75, -7.6, -7.8, -6.1), {"density": 4.0})
	add.call("und.store", "under", "The Sixth", 0.0, 5.6, rect(6, 62, 28, 82), {"density": 7.0})
	add.call("und.forge", "under", "The Forge", 0.0, 5.6, rect(-28, 62, -6, 82), {"density": 7.0})
	add.call("und.vats", "under", "The Ninth Vat", 0.0, 9.4, rect(-47, 12, -28, 34), {"density": 14.0})
	add.call("und.lane", "under", "The Dyers' Lane", 0.0, 3.0, PackedVector2Array([Vector2(-26.8, 21.0), Vector2(-7.8, 21.0), Vector2(-7.8, 18.4), Vector2(-26.8, 18.4)]), {"density": 40.0})
	# ---- and under that (the zone's own axes: y 0 is the rim)
	add.call("dee.vat", "deep", "The Way In", 9.0, 21.0, ngon(16, 2.3, 0.0, Vector2(-37.5, 23)), {"density": 60.0, "deep": 0.3, "open": true})
	add.call("dee.quiet", "deep", "The Quiet", 0.0, 13.4, PackedVector2Array([Vector2(-34.8, 24.7), Vector2(-35.2, 21.3), Vector2(-28.2, 18.0), Vector2(-24.3, 11.4), Vector2(-15.9, 5.3), Vector2(-14.6, 8.9), Vector2(-21.0, 13.6), Vector2(-25.8, 21.4)]), {"density": 80.0})
	add.call("dee.bed", "deep", "What It Dreams", 0.0, 24.0, ngon(24, 17.0, 7.5), {"density": 200.0, "low": 12.0, "deep": 0.6})
	add.call("dee.still", "deep", "The Ninth Dip", 0.0, 5.2, rect(18.0, -4.6, 26.6, 4.6), {"density": 6.0})
	# ---- where they sleep and eat (the wing's own axes: z 0 is its south end, x 0 its middle)
	add.call("qua.chant", "quarters", "The Hall of Sitting Scripts", 0.3, 8.6, rect(-7, -22, 7, 0), {"density": 9.0})
	add.call("qua.comb", "quarters", "The Comb", 0.3, 8.6, rect(-3.0, -47.4, 3.0, -23.4), {"density": 9.0, "deep": [0.5, 2.6, 0.5, 2.6]})
	add.call("qua.lobby", "quarters", "The Nine Pegs", 0.3, 3.6, rect(5.9, -30.4, 9.3, -23.45), {"density": 6.0})
	add.call("qua.kitchen", "quarters", "The Kitchen", 0.3, 4.4, rect(-19, -11.4, -8.4, 0), {"density": 5.0})
	add.call("qua.wash", "quarters", "The Trough", 0.3, 3.4, rect(-19, -22, -8.4, -12.6), {"density": 8.0})
	# ---- a. the dojo (z 0 is its south wall)
	add.call("doj.hall", "dojo", "The Hall of the Withheld Storm", 0.0, 10.4, rect(-8, -34, 8, 0), {"density": 26.0, "deep": 0.6})
	add.call("doj.arms", "dojo", "The Long Wall", 0.0, 4.2, rect(9.4, -16, 16, 0), {"density": 4.0})
	add.call("doj.bones", "dojo", "The Bonesetter", 0.0, 3.6, rect(9.4, -34, 16, -17.4), {"density": 5.0})
	# ---- b. the course (z 0 is the dojo's north door)
	add.call("crs.start", "course", "The Start", 0.5, 30.0, rect(-5, -7, 5, -0.8), {"open": true, "density": 20.0, "deep": [0.2, 1.8, 0.2, 0.4]})
	add.call("crs.cleft", "course", "The Eight Kindnesses", 0.5, 40.0, rect(-6, -58, 6, -7), {"open": true, "low": 6.5, "density": 60.0, "deep": [0.2, 1.0, 0.2, 1.0]})
	add.call("crs.gallery", "course", "Those Who Look On", 5.0, 3.4, rect(-9.4, -58, -6.6, -4), {"density": 12.0})
	add.call("crs.bell", "course", "The Bell", 5.0, 40.0, rect(-6, -68, 6, -58), {"open": true, "density": 30.0})
	add.call("crs.door", "course", "The Winners' Door", 5.0, 2.8, rect(-12.4, -64.2, -7.2, -61.8), {"density": 30.0})
	# ---- the tower
	for n: int in STOREYS:
		var z := "s%d" % n
		var h: float = STOREYS[n][1]
		var r := half_of(n)
		if n < 9:
			var sides := {"N": 0, "E": 1, "S": 2, "W": 3}      # (rect's edges: north, east, south, west)
			var deep := [1.6, 1.6, 1.6, 1.6]
			deep[sides[STOREYS[n][3]]] = 0.4
			if n > 2:      # (the flight from below comes up behind this wall: no niche in it)
				deep[sides[STOREYS[n - 1][3]]] = 0.4
			var poly := rect(-r, -r, r, r)
			if n == 2:      # (the head of the hollow pillar stands in its corner)
				poly = PackedVector2Array([Vector2(-7.4, -r), Vector2(r, -r), Vector2(r, r), Vector2(-r, r), Vector2(-r, -7.4), Vector2(-7.4, -7.4)])
				deep = [1.6, 1.6, 1.6, 0.4, 0.2, 0.2]
			elif n == 5:      # (its east end is behind the glass: a guests' stair)
				poly = rect(-r, -r, 6.4, r)
				deep[1] = 0.3
			elif n == 7:      # (the gilt door's step, over the air)
				deep[1] = 3.2
			add.call(z + ".room", z, ZONES[z]["title"], 0.0, h, poly, {"density": 9.0, "deep": deep})
			add.call(z + ".wall", z, "Inside the Wall, %d" % n, 0.0, float(STOREYS[n + 1][0]) - float(STOREYS[n][0]) + 2.3, hollow(n), {"density": 60.0, "deep": 0.2, "state": "wall"})
	add.call("s4.eave", "s4", "The Outside Stair", 0.0, 30.0, rect(-12.6, 13.0, 12.6, 15.2), {"open": true, "density": 60.0})
	add.call("s5.glass", "s5", "Behind the Glass", 0.0, 5.4, rect(6.8, -6.6, 8.4, 5.4), {"density": 60.0, "deep": 0.2, "state": "wall"})
	add.call("s8.behind", "s8", "Behind the Ninth", 0.0, 7.6, rect(-9.7, -5.4, -8.1, 5.6), {"density": 60.0, "deep": 0.2, "state": "wall"})
	add.call("s9.table", "s9", "The Table", 0.0, 5.3, rect(-6.9, -1.6, 6.9, 6.9), {"density": 9.0, "deep": [0.2, 1.4, 1.4, 0.3]})
	add.call("s9.bed", "s9", "The Great Bed", 0.0, 4.6, rect(-6.9, -6.9, 1.6, -2.2), {"density": 6.0, "deep": [1.4, 0.2, 0.2, 0.3]})
	add.call("s9.cell", "s9", "The Room He Uses", 0.0, 2.6, rect(2.3, -6.9, 5.4, -2.2), {"density": 4.0, "deep": 0.2})
	add.call("s9.ante", "s9", "The Broom Cupboard", 0.0, 2.8, rect(-9.2, 5.8, -7.5, 8.6), {"density": 4.0, "deep": 0.2, "state": "wall"})
	add.call("s9.crown", "s9", "The Morning", CROWN - 58.5, 6.3, ngon(8, 3.1, 22.5), {"density": 20.0, "deep": 1.9})
	add.call("s9.stage", "s9", "As Far as It Goes", CROWN - 58.5, 6.3, rect(-0.66, 2.87, 0.66, 10.7), {"open": true, "density": 20.0, "deep": 0.2})
	return R


## what joins them: kind (door, open, lift, screen), clear width and height; one: it opens one way only; who: whom it is for (nobody named: anyone);
## trap: a way one does not choose
const LINKS := [
	{"a": "gor.road", "b": "gor.stair", "kind": "open", "w": 12.0, "h": 20.0},
	{"a": "gor.stair", "b": "gor.fore", "kind": "open", "w": 6.0, "h": 20.0},
	{"a": "gor.fore", "b": "gat.way", "kind": "door", "w": 3.6, "h": 5.2},
	{"a": "gat.way", "b": "gat.wheel", "kind": "open", "w": 5.0, "h": 5.4},
	{"a": "gat.way", "b": "gat.tally", "kind": "door", "w": 1.2, "h": 2.3},
	{"a": "gat.way", "b": "cou.low", "kind": "door", "w": 3.6, "h": 5.2},
	{"a": "cou.low", "b": "cou.up", "kind": "open", "w": 8.0, "h": 20.0},
	{"a": "cou.low", "b": "cou.ronin", "kind": "door", "w": 1.8, "h": 2.6},
	{"a": "cou.low", "b": "cou.mules", "kind": "door", "w": 2.6, "h": 2.8},
	{"a": "cou.mules", "b": "cou.loft", "kind": "open", "w": 1.1, "h": 2.2},
	{"a": "cou.low", "b": "und.store", "kind": "door", "w": 3.6, "h": 4.2},
	{"a": "cou.low", "b": "und.forge", "kind": "door", "w": 3.6, "h": 4.2},
	{"a": "cou.up", "b": "cou.steps", "kind": "open", "w": 14.0, "h": 20.0},
	{"a": "cou.up", "b": "doj.hall", "kind": "door", "w": 2.6, "h": 3.4},
	{"a": "cou.up", "b": "qua.chant", "kind": "door", "w": 2.2, "h": 3.2},
	{"a": "cou.up", "b": "qua.lobby", "kind": "door", "w": 1.6, "h": 2.6},
	{"a": "qua.lobby", "b": "qua.comb", "kind": "open", "w": 1.9, "h": 2.6},
	{"a": "cou.steps", "b": "tem.porch", "kind": "open", "w": 9.0, "h": 10.0},
	{"a": "tem.porch", "b": "tem.shoes", "kind": "door", "w": 1.2, "h": 2.4},
	{"a": "tem.porch", "b": "tem.hall", "kind": "door", "w": 4.4, "h": 7.2},
	{"a": "tem.hall", "b": "kor.north", "kind": "open", "w": 7.0, "h": 7.0},
	{"a": "tem.hall", "b": "kor.east", "kind": "door", "w": 1.6, "h": 2.8},
	{"a": "tem.hall", "b": "kor.west", "kind": "door", "w": 1.6, "h": 2.8},
	{"a": "tem.hall", "b": "und.water", "kind": "open", "w": 1.8, "h": 2.2, "one": true, "trap": true},
	{"a": "kor.east", "b": "kor.north", "kind": "open", "w": 7.0, "h": 7.0},
	{"a": "kor.north", "b": "kor.west", "kind": "open", "w": 7.0, "h": 7.0},
	{"a": "kor.east", "b": "kor.vault", "kind": "door", "w": 1.3, "h": 2.4},
	{"a": "kor.west", "b": "kor.bench", "kind": "door", "w": 1.3, "h": 2.4},
	{"a": "kor.west", "b": "pil.shaft", "kind": "door", "w": 0.95, "h": 2.1, "who": "house"},
	{"a": "kor.north", "b": "mou.cave", "kind": "open", "w": 9.0, "h": 7.0},
	{"a": "mou.cave", "b": "mou.throat", "kind": "open", "w": 2.8, "h": 2.7},
	{"a": "mou.throat", "b": "mou.gullet", "kind": "open", "w": 2.2, "h": 2.6},
	{"a": "mou.gullet", "b": "mou.bridge", "kind": "door", "w": 1.8, "h": 2.6},
	{"a": "mou.bridge", "b": "s2.room", "kind": "door", "w": 1.6, "h": 2.6},
	{"a": "und.water", "b": "und.charity", "kind": "door", "w": 1.4, "h": 2.3},
	{"a": "und.water", "b": "und.lane", "kind": "door", "w": 1.4, "h": 2.3},
	{"a": "und.water", "b": "und.panel", "kind": "door", "w": 0.95, "h": 2.1},
	{"a": "und.panel", "b": "pil.shaft", "kind": "door", "w": 0.95, "h": 2.1, "who": "house"},
	{"a": "und.lane", "b": "und.vats", "kind": "door", "w": 1.6, "h": 2.4},
	{"a": "und.vats", "b": "dee.vat", "kind": "open", "w": 1.2, "h": 2.2},      # (the ninth vat)
	{"a": "dee.vat", "b": "dee.quiet", "kind": "open", "w": 1.6, "h": 2.6},
	{"a": "dee.quiet", "b": "dee.bed", "kind": "open", "w": 2.4, "h": 3.4},
	{"a": "dee.bed", "b": "dee.still", "kind": "door", "w": 1.4, "h": 2.3},
	{"a": "pil.shaft", "b": "dee.bed", "kind": "lift", "w": 0.95, "h": 2.1, "who": "house"},      # (the rope goes on down)
	{"a": "und.vats", "b": "qua.comb", "kind": "open", "w": 1.4, "h": 2.3},
	{"a": "und.charity", "b": "und.store", "kind": "door", "w": 1.4, "h": 2.3},
	{"a": "und.water", "b": "gor.fore", "kind": "open", "w": 0.95, "h": 2.1, "one": true},      # (the Abbot's leave: a crawl to the ninth niche)
	{"a": "qua.chant", "b": "qua.comb", "kind": "door", "w": 1.6, "h": 2.6},
	{"a": "qua.chant", "b": "qua.kitchen", "kind": "door", "w": 1.4, "h": 2.3},
	{"a": "qua.kitchen", "b": "qua.wash", "kind": "door", "w": 1.1, "h": 2.2},
	{"a": "qua.wash", "b": "qua.chant", "kind": "door", "w": 1.2, "h": 2.2},
	{"a": "doj.hall", "b": "doj.arms", "kind": "door", "w": 1.6, "h": 2.6},
	{"a": "doj.hall", "b": "doj.bones", "kind": "door", "w": 1.3, "h": 2.3},
	{"a": "doj.hall", "b": "crs.start", "kind": "door", "w": 2.4, "h": 3.0},
	{"a": "crs.start", "b": "crs.cleft", "kind": "open", "w": 5.0, "h": 5.0},
	{"a": "crs.start", "b": "crs.gallery", "kind": "open", "w": 1.2, "h": 2.3},
	{"a": "crs.cleft", "b": "crs.bell", "kind": "open", "w": 2.0, "h": 5.0},
	{"a": "crs.gallery", "b": "crs.door", "kind": "door", "w": 1.2, "h": 2.3},
	{"a": "crs.bell", "b": "crs.door", "kind": "door", "w": 1.4, "h": 2.3},
	{"a": "crs.door", "b": "kor.north", "kind": "door", "w": 1.4, "h": 2.3},
	{"a": "s2.room", "b": "s3.room", "kind": "open", "w": 1.8, "h": 2.3},
	{"a": "s3.room", "b": "s4.room", "kind": "lift", "w": 1.8, "h": 2.3},
	{"a": "s4.room", "b": "s4.eave", "kind": "door", "w": 1.3, "h": 2.4},
	{"a": "s4.eave", "b": "s5.room", "kind": "door", "w": 1.3, "h": 2.4},
	{"a": "s5.room", "b": "s5.glass", "kind": "door", "w": 1.1, "h": 2.2},
	{"a": "s5.glass", "b": "s6.room", "kind": "open", "w": 1.4, "h": 2.3},
	{"a": "s6.room", "b": "s7.room", "kind": "lift", "w": 1.2, "h": 2.2},
	{"a": "s7.room", "b": "s8.room", "kind": "open", "w": 1.6, "h": 2.3},
	{"a": "s8.room", "b": "s8.behind", "kind": "door", "w": 1.0, "h": 2.2},
	{"a": "s8.behind", "b": "s9.ante", "kind": "open", "w": 1.4, "h": 2.2},
	{"a": "s9.ante", "b": "s9.table", "kind": "door", "w": 1.0, "h": 2.2},
	{"a": "s9.table", "b": "s9.bed", "kind": "open", "w": 3.0, "h": 3.6},
	{"a": "s9.table", "b": "s9.cell", "kind": "door", "w": 0.95, "h": 2.1},
	{"a": "s9.cell", "b": "s9.crown", "kind": "lift", "w": 0.95, "h": 2.1},
	{"a": "s9.crown", "b": "s9.stage", "kind": "open", "w": 1.32, "h": 2.4},
	# the house's own way: the pillar, then the walls
	{"a": "pil.shaft", "b": "s2.wall", "kind": "open", "w": 1.2, "h": 2.2, "who": "house"},
	{"a": "s2.wall", "b": "s3.wall", "kind": "open", "w": 1.3, "h": 2.2, "who": "house"},
	{"a": "s3.wall", "b": "s4.wall", "kind": "open", "w": 1.3, "h": 2.2, "who": "house"},
	{"a": "s4.wall", "b": "s5.wall", "kind": "open", "w": 1.3, "h": 2.2, "who": "house"},
	{"a": "s5.wall", "b": "s6.wall", "kind": "open", "w": 1.3, "h": 2.2, "who": "house"},
	{"a": "s6.wall", "b": "s7.wall", "kind": "open", "w": 1.3, "h": 2.2, "who": "house"},
	{"a": "s7.wall", "b": "s8.wall", "kind": "open", "w": 1.3, "h": 2.2, "who": "house"},
	{"a": "s8.wall", "b": "s9.table", "kind": "door", "w": 0.95, "h": 2.1, "who": "house"},
	{"a": "s2.wall", "b": "s2.room", "kind": "door", "w": 0.95, "h": 2.1, "who": "house"},
	{"a": "s3.wall", "b": "s3.room", "kind": "door", "w": 0.95, "h": 2.1, "who": "house"},
	{"a": "s4.wall", "b": "s4.room", "kind": "door", "w": 0.95, "h": 2.1, "who": "house"},
	{"a": "s5.wall", "b": "s5.room", "kind": "door", "w": 0.95, "h": 2.1, "who": "house"},
	{"a": "s6.wall", "b": "s6.room", "kind": "door", "w": 0.95, "h": 2.1, "who": "house"},
	{"a": "s7.wall", "b": "s7.room", "kind": "door", "w": 0.95, "h": 2.1, "who": "house"},
	{"a": "s8.wall", "b": "s8.room", "kind": "door", "w": 0.95, "h": 2.1, "who": "house"},
]
const START := "gor.road"


# ------------------------------------------------------------------ the audit: the plan checked before a wall is drawn
static func audit() -> Dictionary:
	var fr := frames()
	var rs := rooms()
	var faults: Array = []
	var byid := {}
	for r: Dictionary in rs:
		if byid.has(r["id"]):
			faults.append("two rooms are called %s" % r["id"])
		byid[r["id"]] = r
		var y0: float = (fr[r["zone"]] as Transform3D).origin.y + float(r["y"])
		var wp := world_poly(r, fr)
		r["_wp"] = wp
		r["_y0"] = y0
		r["_y1"] = y0 + float(r["h"])
		if float(r["h"]) < 2.2:
			faults.append("%s: %.1f m high" % [r["id"], r["h"]])
		# the tower's rooms stand inside its skin, the temple's inside the podium's
		if str(r["zone"]).begins_with("s") and str(r["zone"]).length() == 2 and not bool(r.get("open", false)):
			var o: float = float(STOREYS[int(str(r["zone"]).substr(1))][2]) - SKIN + 0.01
			for p: Vector2 in wp:
				if maxf(absf(p.x), absf(p.y)) > o:
					faults.append("%s: a corner at %.1f, %.1f stands in the tower's skin (%.1f)" % [r["id"], p.x, p.y, o])
					break
		if r["zone"] in ["temple", "kora"]:
			for p: Vector2 in wp:
				if absf(p.x) > POD - 1.0 or p.y > Z_FRONT + 0.01 or p.y < -POD:
					faults.append("%s: a corner at %.1f, %.1f stands in the podium's wall" % [r["id"], p.x, p.y])
					break
	# no two rooms share a volume
	for i in rs.size():
		for j in range(i + 1, rs.size()):
			var a: Dictionary = rs[i]
			var b: Dictionary = rs[j]
			if minf(a["_y1"], b["_y1"]) - maxf(a["_y0"], b["_y0"]) < 0.05:
				continue
			if bool(a.get("open", false)) and bool(b.get("open", false)):
				continue
			var ar := 0.0
			for q: PackedVector2Array in Geometry2D.intersect_polygons(a["_wp"], b["_wp"]):
				ar += area(q)
			if ar > 0.6:
				faults.append("%s and %s share %.1f m2 of plan" % [a["id"], b["id"], ar])
	# ... nor does the wall of one stand in the other
	var joined := {}
	for l: Dictionary in LINKS:
		joined[l["a"] + ">" + l["b"]] = true
		joined[l["b"] + ">" + l["a"]] = true
	for a: Dictionary in rs:
		if bool(a.get("open", false)):
			continue
		for b: Dictionary in rs:
			if a == b or bool(b.get("open", false)) or joined.has(a["id"] + ">" + b["id"]) or minf(a["_y1"], b["_y1"]) - maxf(a["_y0"], b["_y0"]) < 0.3:
				continue
			for w: Array in Sn.behind(a):
				var ar := 0.0
				for q: PackedVector2Array in Geometry2D.intersect_polygons(w[0], b["_wp"]):
					ar += area(q)
				if ar > 0.05:
					faults.append("a wall of %s, %.1f m deep, stands in %s (%.2f m2)" % [a["id"], w[1], b["id"], ar])
	# every room is reached from the gorge, and everyone can leave again; and the same with the house's own way shut (what a stranger can do),
	# and with every guests' stair shut (what the house does)
	for who: String in ["anyone", "guest", "house"]:
		var go := {}
		for l: Dictionary in LINKS:
			if not byid.has(l["a"]) or not byid.has(l["b"]):
				if who == "anyone":
					faults.append("a link names no room: %s to %s" % [l["a"], l["b"]])
				continue
			if who == "guest" and str(l.get("who", "")) == "house":
				continue
			if who == "house" and (l["kind"] == "lift" or bool(l.get("trap", false)) or l["a"] + ">" + l["b"] in ["s2.room>s3.room", "s7.room>s8.room", "s5.glass>s6.room", "s4.eave>s5.room", "mou.bridge>s2.room"]):
				continue
			if who == "anyone" and (float(l["w"]) < 0.9 or float(l["h"]) < 2.1):
				faults.append("%s to %s: a way %.1f by %.1f" % [l["a"], l["b"], l["w"], l["h"]])
			(go.get_or_add(l["a"], []) as Array).append(l["b"])
			if not bool(l.get("one", false)):
				(go.get_or_add(l["b"], []) as Array).append(l["a"])
		var seen := Sn._flood(START, go)
		for r: Dictionary in rs:
			if who == "guest" and (r["state"] == "wall" or r["id"] == "pil.shaft"):
				continue
			if who == "house" and str(r["id"]) in ["s9.crown", "s9.stage"]:      # (he has told nobody)
				continue
			if not seen.has(r["id"]):
				faults.append("%s: no way to it for %s" % [r["id"], who])
			elif not Sn._flood(r["id"], go).has(START):
				faults.append("%s: no way out of it for %s" % [r["id"], who])
	return {"rooms": rs.size(), "links": LINKS.size(), "faults": faults}


## the plan as plain JSON, for the drawings
static func dump() -> Dictionary:
	var fr := frames()
	var rs: Array = []
	for r: Dictionary in rooms():
		var wp: Array = []
		for p: Vector2 in world_poly(r, fr):
			wp.append([snappedf(p.x, 0.01), snappedf(p.y, 0.01)])
		rs.append({"id": r["id"], "zone": r["zone"], "name": r["name"], "state": r["state"], "y": (fr[r["zone"]] as Transform3D).origin.y + float(r["y"]), "h": r["h"], "low": r.get("low", 0.0), "open": r.get("open", false), "poly": wp, "area": snappedf(area(r["poly"]), 0.1)})
	var fo := {}      # (as the Sanctum's own dump has it: where a zone's origin is, and which way its x and its z go)
	for id: String in fr:
		var f: Transform3D = fr[id]
		fo[id] = [[snappedf(f.origin.x, 0.001), snappedf(f.origin.y, 0.001), snappedf(f.origin.z, 0.001)], [snappedf(f.basis.x.x, 0.0001), snappedf(f.basis.x.z, 0.0001), snappedf(f.basis.z.x, 0.0001), snappedf(f.basis.z.z, 0.0001)]]
	return {"rooms": rs, "links": LINKS, "zones": ZONES, "storeys": STOREYS, "frames": fo}
