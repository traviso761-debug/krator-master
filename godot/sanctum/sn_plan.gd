extends RefCounted
## THE SANCTUM'S INTERIOR, THE PLAN AS DATA (2026-12-23): the arcology Fulcrum's frame, the rooms of the walk through it and what
## joins them, at the building's true size and place. godot/sanctum/PLAN.md says why each is as it is; kits/ancients/targets/
## sanctum/PLAN-INTERIORS.md is the whole building's programme, 8ar0-sanctum-plan.js the outside it must fit. Nothing here draws:
## the zone builders (sn_z_*.gd) draw these records, the audit (audit()) and the drawings (tools/draw_plan.py) read them.
##   x east, y up, z south, metres. The site is 38 degrees SOUTH (5.1 px 409,621): the sun stands in the NORTH at noon, so the
##   petitioners' gate lies in the building's own shadow all day and the Heirs' prow (N) faces the light.
## Every name, count and rite is *proposed* (PLAN-INTERIORS section 11) until the owner rules.

const SH := 5.0                  # a storey
const RP := 400.0                # the podium's corner radius
const YP := 30.0                 # its roof
const RK := 66.7                 # the stalk's points
const YS0 := 75.0                # the solid's underside
const YS1 := 345.0               # its roof
const Q := 0.7                   # a valley's radius over a point's
# the roof's tea room (sn_z_roof.gd _tea_room; the residents sit down in it): the face it is on, its table's middle (x, apothem) in that
# face's frame, the cushions' distance from it, and where each lies, in degrees from the way in
const TEA_F := 2
const TEA := Vector2(6.0, 33.3)
const TEA_R := 1.02
const TEA_SEATS := [68.0, 126.0, 180.0, 234.0, 292.0]
const CLEFT := 8.0               # the seam's width
const TIERS := [[266.7, 75.0, 195.0, 16.0], [246.7, 195.0, 285.0, 12.0], [226.7, 285.0, 345.0, 12.0]]   # [points' radius, y0, y1, prow]
const WC := 120.0                # a well's centre from the axis
const WR := 28.0                 # its corner radius (48.5 m across the flats)
const WAP := 24.249              # its apothem
const WALL := 3.0                # the well's wall, and the star's
const SITE := Vector2(409, 621)
const DAY := 277.0               # midwinter: the noon sun 28.7 degrees up, due north; at 10:00 it stands on the NNE valley's axis
const FLOOR := 0.5               # the podium's ground floor

## the modules (six storeys each): [id, floor, name]
const MODULES := [["A", 75.0, "the Works"], ["B", 105.0, "the Refuge"], ["C", 135.0, "the Forum"], ["D", 165.0, "the Houses: gunmetal"],
	["E", 195.0, "the Houses: bronze"], ["F", 225.0, "the Houses: silver"], ["G", 255.0, "the Houses: gold"], ["H", 285.0, "the Galleries"],
	["I", 315.0, "the Long Quiet"]]


# ------------------------------------------------------------------ the star (8ar0-sanctum-plan.js: starOf, star, inSolid)
static func star_of(R: float) -> Dictionary:
	var vx := Q * R * cos(PI / 6.0)
	var vz := Q * R * sin(PI / 6.0)
	var nl := Vector2(vz, R - vx).length()
	return {"V": Vector2(vx, vz), "beta": atan2(vz, R - vx), "n": Vector2(vz, R - vx) / nl, "d": R * vz / nl}


## a tier's outline: 24 points round the axis, four a point of the star: the prow's cut (2), then the seam's fill (2)
static func outline(tier: int, grow := 0.0) -> PackedVector2Array:
	var R: float = TIERS[tier][0] + grow
	var tip: float = TIERS[tier][3]
	var g := star_of(R)
	var b: float = g["beta"]
	var s := tip / (2.0 * sin(b))
	var c := CLEFT / (2.0 * sin(b + PI / 6.0))
	var v: Vector2 = g["V"]
	var cu := v.x + c * cos(b)
	var cv := v.y - c * sin(b)
	var out := PackedVector2Array()
	for k in 6:
		var a := PI / 6.0 + k * PI / 3.0
		var a2 := a + PI / 3.0
		for w: Array in [[a, R - s * cos(b), -tip * 0.5], [a, R - s * cos(b), tip * 0.5], [a, cu, cv], [a2, cu, -cv]]:
			var ca := cos(w[0])
			var sa := sin(w[0])
			out.append(Vector2(w[1] * ca - w[2] * sa, w[1] * sa + w[2] * ca))
	return out


static func prow_r(tier: int) -> float:
	var g := star_of(TIERS[tier][0])
	return TIERS[tier][0] - TIERS[tier][3] / (2.0 * tan(g["beta"]))


## how far a valley's seam window stands from the axis
static func seam_r(tier: int) -> float:
	var o := outline(tier)
	return ((o[2] + o[3]) * 0.5).length()


## is (x, z) inside a tier's plan, `e` m in from its walls
static func in_solid(p: Vector2, tier: int, e := 0.0) -> bool:
	var g := star_of(TIERS[tier][0])
	var th := atan2(p.y, p.x) - PI / 6.0
	th -= roundf(th / (PI / 3.0)) * PI / 3.0
	var r := p.length()
	var u := r * cos(th)
	var v := absf(r * sin(th))
	var n: Vector2 = g["n"]
	return u * n.x + v * n.y <= float(g["d"]) - e and u <= prow_r(tier) - e


static func tier_at(y: float) -> int:
	for i in 3:
		if y >= TIERS[i][1] - 0.01 and y < TIERS[i][2] - 0.01:
			return i
	return -1


static func well_centre(k: int) -> Vector2:
	var a := k * PI / 3.0
	return Vector2(WC * cos(a), WC * sin(a))


static func hexagon(R: float, first_deg := 0.0, c := Vector2.ZERO) -> PackedVector2Array:
	return ngon(6, R, first_deg, c)


static func ngon(n: int, R: float, first_deg := 0.0, c := Vector2.ZERO) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n:
		var a := deg_to_rad(first_deg) + TAU * i / n
		out.append(c + Vector2(cos(a), sin(a)) * R)
	return out


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(minf(x0, x1), minf(z0, z1)), Vector2(maxf(x0, x1), minf(z0, z1)), Vector2(maxf(x0, x1), maxf(z0, z1)), Vector2(minf(x0, x1), maxf(z0, z1))])


# ------------------------------------------------------------------ the frames: each zone's own axes, -z the way one walks
## the walk's well: k 5, on the valley between the Ancestors' point (N) and the Call's (NE), 30 degrees east of north
const W5 := Vector2(60.0, -103.923)
const AXIS_OUT := Vector2(0.5, -0.8660254)       # from the building's axis through the well to its valley's seam
const AXIS_PROW := Vector2(-0.5, -0.8660254)     # from the well's side face straight into the N prow (120 x root 3 = 207.8)


static func frame(at: Vector3, yaw_deg: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, deg_to_rad(yaw_deg)), at)


static func frames() -> Dictionary:
	var w := Vector3(W5.x, 0.0, W5.y)
	var o := Vector3(AXIS_OUT.x, 0.0, AXIS_OUT.y)
	var g := Vector3(AXIS_PROW.x, 0.0, AXIS_PROW.y)
	var f := {
		"shell": Transform3D.IDENTITY,
		"gate": frame(Vector3(0, FLOOR, 300), 0),
		"petitions": frame(Vector3(0, FLOOR, 270.56), 0),
		"register": frame(Vector3(0, FLOOR, 202.0), 0),
		"undercroft": frame(Vector3(0, FLOOR - 3.0, 150.0), 0),      # (one goes down to the water, and comes up again by the Cut)
		"throat": frame(Vector3(0, FLOOR, 0), 0),
		"roll": frame(Vector3(0, 135, 0) + o * 26.0, -30),
		"well": frame(w, -30),
		"refuge": frame(w + Vector3(WAP + WALL, 105, 0), -90),
		"house": frame(w + o * (WAP + WALL) + Vector3(0, 255, 0), -30),
		"gallery": frame(w + g * (WAP + WALL) + Vector3(0, 285, 0), 30),
		"lastlight": frame(Vector3(0, 285, -WC * sqrt(3.0)), 180),      # (the well's side face looks straight at it)
		"quiet": frame(Vector3(0, 315, -146.0), 180),
		"roof": frame(w + Vector3(0, 345, 0), -30),
	}
	# the two gold suites: each runs along its long face from the solar's outer corner, 18.4 degrees forward of square
	var H: Transform3D = f["house"]
	f["suite_kept"] = H * Transform3D(Basis(Vector3.UP, deg_to_rad(90.0 - 18.36)), Vector3(-14.4, 0, -21.6))
	f["suite_held"] = H * Transform3D(Basis(Vector3.UP, deg_to_rad(-90.0 + 18.36)), Vector3(14.4, 0, -21.6))
	return f


# ------------------------------------------------------------------ the zones: what the walk is made of, in order
## hour: the walk takes a morning, each zone has its own hour (the sun on the valley's axis at 10, on the prow's at 12);
## exp: the eye's setting; fog: density x 1000; amb: the constant fill of a room without a sky; sees: what is drawn from it;
## grammar: PLAN-INTERIORS section 5; lux: what the room is lit to (the plan's, not a measurement); rev: [room size, wet]
const ZONES := {
	"gate": {"bounces": 24, "title": "The South Gate", "sub": "Midwinter. The sun is behind the building.", "grammar": "public", "hour": 8.6, "exp": 1.0, "fog": 1.6, "sees": ["shell", "petitions"], "lux": 4000, "rev": [0.35, 0.05]},
	"petitions": {"title": "The Hall of Petitions", "sub": "The far side of the screen", "grammar": "public", "hour": 8.8, "exp": 1.0, "fog": 3.5, "sees": ["gate", "register"], "lux": 40, "rev": [0.9, 0.34]},
	"register": {"title": "The Register", "sub": "The near side of the screen", "grammar": "government", "hour": 8.8, "exp": 1.0, "fog": 6.0, "sees": ["petitions", "undercroft"], "lux": 150, "rev": [0.5, 0.18]},
	"undercroft": {"bounces": 26, "title": "The Undercroft", "sub": "What the star stands on", "grammar": "infrastructure", "hour": 9.0, "exp": 1.0, "fog": 11.0, "sees": ["register", "throat"], "lux": 15, "rev": [1.0, 0.5]},
	"throat": {"bounces": 28, "title": "The Throat", "sub": "Three thresholds. No lift passes them.", "grammar": "threshold", "hour": 9.2, "exp": 1.0, "fog": 4.0, "sees": ["undercroft"], "lux": 60, "rev": [0.95, 0.42]},
	"roll": {"far": 45.0, "title": "The Roll", "sub": "Five thousand names. The lit ones are at home.", "grammar": "government", "hour": 9.6, "exp": 1.0, "fog": 6.0, "sees": ["well"], "lux": 20, "rev": [0.7, 0.3]},
	"well": {"bounces": 24, "title": "The Forum", "sub": "A square with a hole in it", "grammar": "public", "hour": 9.8, "exp": 1.0, "eye": 1.1, "fog": 3.6, "sees": ["roll", "refuge", "house", "gallery", "quiet", "roof"], "lux": 2500, "rev": [1.0, 0.38]},
	"refuge": {"title": "The Refuge", "sub": "Cybernetics, the first bay", "grammar": "bays", "hour": 9.8, "exp": 1.0, "fog": 4.0, "sees": ["well"], "lux": 900, "rev": [0.45, 0.16]},
	"house": {"far": 62.0, "bounces": 14, "title": "A Gold House", "sub": "One solar, forty-two suites, nine lit", "grammar": "suites", "hour": 10.0, "exp": 1.0, "fog": 6.0, "sees": ["well", "shell", "suite_kept", "suite_held"], "lux": 1200, "rev": [0.6, 0.2]},
	"suite_kept": {"bounces": 12, "title": "A Gold Suite, Kept", "sub": "Someone is at home. No one is here.", "grammar": "suites", "hour": 10.0, "exp": 1.0, "fog": 5.0, "sees": ["house", "shell"], "lux": 120, "rev": [0.45, 0.1]},
	"suite_held": {"bounces": 11, "title": "A Gold Suite, Held", "sub": "Everything is ready", "grammar": "suites", "hour": 10.0, "exp": 1.0, "fog": 5.0, "sees": ["house", "shell"], "lux": 20, "rev": [0.45, 0.08]},
	"gallery": {"bounces": 13, "title": "The Ancestors' Gallery", "sub": "One lamp in ten", "grammar": "galleries", "hour": 11.6, "exp": 1.0, "fog": 8.0, "sees": ["well", "lastlight"], "lux": 8, "rev": [0.85, 0.42]},
	"lastlight": {"bounces": 16, "title": "The Hall of Last Light", "sub": "The living turn at every door. The light goes straight.", "grammar": "funerary", "hour": 12.0, "exp": 1.0, "fog": 9.0, "sees": ["gallery", "shell", "quiet"], "lux": 3000, "rev": [0.8, 0.36]},
	"quiet": {"title": "The Long Quiet", "sub": "It opens only inward", "grammar": "suites", "hour": 12.2, "exp": 1.0, "fog": 6.0, "sees": ["well", "lastlight"], "lux": 25, "rev": [0.6, 0.24]},
	"roof": {"title": "The Lantern", "sub": "Where the light is caught", "grammar": "public", "hour": 12.0, "exp": 1.0, "fog": 0.6, "sees": ["shell", "well"], "lux": 40000, "rev": [0.1, 0.02]},
}

## the rooms: id, zone, name, floor (local y), clear height, plan (local x, z), state, the grammar's own density (m2 a piece)
static func rooms() -> Array:
	var R: Array = []
	var add := func(id: String, zone: String, name: String, y: float, h: float, poly: PackedVector2Array, o := {}) -> void:
		var r := {"id": id, "zone": zone, "name": name, "y": y, "h": h, "poly": poly, "state": "kept", "density": 12.0}
		r.merge(o, true)
		R.append(r)
	# the podium: the subjects' way
	add.call("gate.fore", "gate", "The Forecourt", -0.5, 60.0, rect(-60, 47, 60, 121), {"open": true})
	add.call("gate.passage", "gate", "The Gate of the Heirs", 0.0, 24.0, rect(-14, 29.5, 14, 46.4))
	add.call("gate.atrium", "gate", "The South Atrium", 0.0, 29.5, hexagon(34.0, 0.0), {"open": true, "deep": [1.3, 0.3, 0.3, 0.3, 0.3, 1.3]})      # (two of its sides have a shut door, deep in the wall)
	# (behind two of its doors. The first draft had four lit ones and no room behind any: nobody can wait all day without either of these)
	add.call("gate.cloaks", "gate", "The Cloakroom", 0.0, 3.2, beside_atrium(2), {"density": 6.0})
	add.call("gate.wash", "gate", "The Washroom", 0.0, 3.2, beside_atrium(3), {"density": 6.0})
	add.call("pet.portal", "petitions", "The Petitioners' Door", 0.0, 13.0, rect(-3.5, -4.56, 3.5, 0))
	add.call("pet.hall", "petitions", "The Hall of Petitions", 0.0, 25.0, rect(-23, -58.4, 23, -4.56), {"density": 14.0})
	add.call("pet.near", "petitions", "The Near Side", 1.6, 18.0, rect(-12, -66, 12, -59.4), {"density": 8.0})
	# (the first draft drew these two and never entered them here: the walk audit found that nobody could get behind the screen)
	add.call("pet.porters", "petitions", "The Porters' Room", 0.0, 5.0, rect(14.6, -66, 23, -59.4), {"density": 12.0})
	add.call("pet.store", "petitions", "The Near Side's Store", 0.0, 5.0, rect(-23, -66, -14.6, -59.4), {"density": 12.0})
	add.call("reg.hall", "register", "The Register", 0.0, 14.0, rect(-15, -36, 15, 0), {"density": 7.0})
	add.call("reg.gate", "register", "The Paper Gate", 0.0, 5.0, rect(-2.5, -52, 2.5, -36))
	add.call("und.hall", "undercroft", "The Undercroft", 0.0, 26.0, rect(-45.5, -92, 45.5, 0), {"state": "machine", "density": 40.0, "low": 1.6})      # (low: the floor under its water)
	# (its floor climbs three metres, and three frames bring it from 4.4 m by 7 down to 2.2 by 3)
	add.call("und.cut", "undercroft", "The Cut", 0.0, 7.0, PackedVector2Array([Vector2(-1.1, -131), Vector2(1.1, -131), Vector2(1.1, -108), Vector2(1.4, -108), Vector2(1.4, -102), Vector2(1.8, -102), Vector2(1.8, -96), Vector2(2.2, -96),
		Vector2(2.2, -92), Vector2(-2.2, -92), Vector2(-2.2, -96), Vector2(-1.8, -96), Vector2(-1.8, -102), Vector2(-1.4, -102), Vector2(-1.4, -108), Vector2(-1.1, -108)]))
	# the stalk
	add.call("thr.shaft", "throat", "The Throat", 0.0, 90.0, ngon(24, 19.0, 7.5), {"density": 40.0})
	# C: the Roll and the Forum
	add.call("roll.lobby", "roll", "The Trunk's Lobby", 0.0, 10.0, rect(-6, 0, 6, 3))
	add.call("roll.hall", "roll", "The Roll", 0.0, 10.0, rect(-6, -58.9, 6, 0), {"density": 60.0})
	add.call("well.forum", "well", "The Forum", 135.0, 30.0, hexagon(WR, 0.0), {"density": 14.0})
	add.call("well.arcade", "well", "The Forum's Arcade", 135.0, 9.0, hexagon(WR + 12.5, 0.0), {"density": 12.0, "ring": hexagon(WR + 3.5, 0.0)})
	add.call("well.works", "well", "The Hanging Farms", 75.0, 30.0, hexagon(WR, 0.0), {"state": "machine", "density": 40.0})
	add.call("well.shaft", "well", "The Well", 75.0, 270.0, hexagon(31.46, 0.0), {"open": true, "ring": hexagon(1.0, 0.0), "density": 400.0})
	# B
	add.call("ref.lock", "refuge", "The Clean Lock", 0.0, 4.0, rect(-2.5, -6.2, 2.5, 0))
	add.call("ref.theatre", "refuge", "The First Bay", 0.0, 12.0, hexagon(15.0, 0.0, Vector2(0, -20.0)), {"density": 6.0, "deep": [3.3, 0.0, 3.3, 3.3, 3.3, 3.3]})
	# G: a gold house
	add.call("hou.solar", "house", "The Solar", 0.0, 28.0, rect(-11, -23.75, 11, 0), {"density": 22.0})
	for s: Array in [["suite_kept", "kept"], ["suite_held", "held"]]:
		var m := 1.0 if s[1] == "kept" else -1.0      # the held suite is the kept one's mirror
		var z: String = s[0]
		add.call(z + ".ante", z, "The Proxies' Antechamber", 0.0, 9.0, rect(-5, -7.5, 5, 0), {"state": s[1], "density": 22.0})
		add.call(z + ".aud", z, "The Audience Room", 0.0, 14.0, rect(-5, -24.5, 5, -8.5), {"state": s[1], "density": 22.0})
		if s[1] == "kept":      # (in the held one the door to these three has been tied shut for eleven years: `sealed`)
			add.call(z + ".heads", z, "The Gallery of Heads", 0.0, 6.0, rect(-2.2, -36.0, 2.2, -25.5), {"state": s[1], "density": 30.0})
			add.call(z + ".visor", z, "The Visor Room", 0.0, 8.0, hexagon(4.6, 0.0, Vector2(0, -41.6)), {"state": s[1], "density": 16.0})
			add.call(z + ".lib", z, "The Library", 0.0, 9.0, rect(-5, -58.5, 5, -47.0), {"state": s[1], "density": 10.0})
			add.call(z + ".cell", z, "The Room That Is Used", 0.0, 2.5, rect(-17.0, -12.2, -14.7, -9.3), {"state": s[1], "density": 7.0, "deep": 0.2})
		add.call(z + ".pass", z, "The Servitors' Passage", 0.0, 2.5, rect(-7.7 * m, -58.5 if s[1] == "kept" else -21.3, -6.3 * m, -0.6), {"state": "machine", "density": 60.0, "deep": [0.3, 0.1, 0.3, 0.96] if s[1] == "kept" else 0.3})
		add.call(z + ".bed", z, "The Bedchamber", 0.0, 5.0, rect(-8.7 * m, -24.5, -17.0 * m, -13.0), {"state": s[1], "density": 14.0})
	# H: the dead, and those about to be
	add.call("gal.run", "gallery", "The Ancestors' Gallery", 0.0, 10.0, rect(-4, -33.4, 4, 0), {"density": 6.0, "deep": [0.0, 1.3, 0.4, 1.3]})
	add.call("gal.round", "gallery", "The One in the Way", 0.0, 14.0, PackedVector2Array([Vector2(-4, -33.4), Vector2(4, -33.4), Vector2(6, -35.4), Vector2(6, -43.4), Vector2(4, -45.4), Vector2(-4, -45.4), Vector2(-6, -43.4), Vector2(-6, -35.4)]),
		{"density": 8.0, "deep": [0.0, 0.6, 0.8, 0.6, 0.0, 0.6, 0.8, 0.6]})
	add.call("gal.far", "gallery", "The Gallery, Not Yet Filled", 0.0, 10.0, PackedVector2Array([Vector2(-4, -78.8), Vector2(4, -78.8), Vector2(4, -45.4), Vector2(-4, -45.4), Vector2(-4, -66.4)]), {"density": 6.0, "deep": [0.0, 1.3, 0.0, 1.3, 0.4]})
	add.call("fun.last", "lastlight", "The Hall of Last Light", 0.0, 28.0, ngon(12, 11.0, 15.0), {"density": 40.0, "wall": 1.45, "deep": [0.9, 0.9, 1.45, 0.9, 0.9, 0.9, 0.9, 1.8, 0.3, 1.0, 0.9, 0.9]})     # (let into the prow: a metre and a half of wall round its window, and it is an arch on plan)
	add.call("fun.unrobe", "lastlight", "The Unrobing", 0.0, 15.0, hexagon(6.4, 0.0, Vector2(0, -21.4)), {"density": 30.0, "deep": [0.9, 1.8, 0.5, 0.9, 1.4, 1.8]})
	add.call("fun.carve", "lastlight", "The Carving Room", 0.0, 8.0, hexagon(6.2, 0.0, Vector2(0, -35.5)), {"density": 26.0, "deep": [0.9, 0.3, 0.9, 0.9, 0.9, 0.9]})
	for i in 3:
		add.call("fun.t%d" % (i + 1), "lastlight", ["The First Turn", "The Second Turn", "The Third Turn"][i], 0.0, [4.6, 4.2, 3.8][i], PackedVector2Array(TURNS[i]), {"density": 20.0, "deep": 0.55})
	add.call("fun.withdraw", "lastlight", "The Chamber of Withdrawal", 0.0, 4.6, ngon(16, 3.8, 11.25, Vector2(0, -47.8)), {"density": 40.0, "deep": 0.6})
	# I and the roof
	add.call("qui.car", "quiet", "The Chamber of Withdrawal, Arrived", 0.0, 4.6, ngon(16, 3.8, 11.25, Vector2(0, 14.046)), {"density": 40.0})
	add.call("qui.bed", "quiet", "The Withdrawn's Room", 0.0, 4.8, rect(-6, 2.1, 6, 9.6), {"density": 20.0})
	add.call("qui.mask", "quiet", "The Proxy's Room", 0.0, 4.6, hexagon(5.0, 0.0, QM), {"density": 9.0})
	add.call("qui.way", "quiet", "The Long Quiet", 0.0, 5.4, quiet_way(), {"density": 60.0})
	# (its north side is cut off where the valley opens under it, at the belvedere's parapet)
	add.call("roof.garden", "roof", "The Lantern", 0.0, 60.0, PackedVector2Array([Vector2(78, 0), Vector2(39, 67.55), Vector2(-39, 67.55), Vector2(-78, 0), Vector2(-48.7, -50.8), Vector2(48.7, -50.8)]), {"open": true, "ring": hexagon(WR + 2.0, 0.0)})
	add.call("roof.way", "roof", "The End of the White Way", 0.0, 40.0, rect(-1.1, -66.7, 1.1, -50.8), {"open": true})
	return R


## a room of 6.4 by 4.6 m behind the wall (2.4 m of it) of the atrium's side j
static func beside_atrium(j: int) -> PackedVector2Array:
	var a := deg_to_rad(60.0 * j + 30.0)
	var u := Vector2(cos(a), sin(a))
	var v := Vector2(-u.y, u.x)
	var r := 34.0 * sqrt(0.75) + 2.4
	return PackedVector2Array([u * r - v * 3.2, u * (r + 4.6) - v * 3.2, u * (r + 4.6) + v * 3.2, u * r + v * 3.2])


## THE LONG QUIET runs from the proxy's hexagon (QM) out of its flat at 210 degrees to the one door in the well's wall at 315 m,
## which stands 30 degrees across it (measured from the well's own drawing: face 3, 4.4 m from its end)
const QM := Vector2(0, -3.036)
const QD := Vector2(-36.5618, -24.1450)
const QW := 2.1                          # half its width
static func quiet_frame() -> Transform3D:      # z = 0 where the corridor leaves the hexagon's wall, -z toward the well
	return Transform3D(Basis(Vector3.UP, PI / 3.0), Vector3(QM.x - sqrt(0.75) * 5.0, 0, QM.y - 2.5))
static func quiet_way() -> PackedVector2Array:
	var out := PackedVector2Array()
	for p: Vector3 in [Vector3(-QW, 0, 0), Vector3(QW, 0, 0), Vector3(QW, 0, -34.85), Vector3(-QW, 0, -37.275)]:
		var q := quiet_frame() * p
		out.append(Vector2(q.x, q.z))
	return out


## the three turns by which the living go round what the light goes straight through (module H; lastlight's axes): dark lobbies, one
## on the right, one on the left, one on the right again
const TURNS := [
	[Vector2(4.51, -10.82), Vector2(7.11, -9.32), Vector2(9.0, -12.6), Vector2(9.0, -17.8), Vector2(6.28, -19.39), Vector2(4.88, -16.97)],
	[Vector2(-6.13, -23.67), Vector2(-7.5, -24.46), Vector2(-7.5, -32.44), Vector2(-5.98, -33.32), Vector2(-4.88, -31.41), Vector2(-5.03, -25.57)],
	[Vector2(5.98, -37.68), Vector2(7.6, -38.615), Vector2(7.6, -49.0), Vector2(4.33, -49.0), Vector2(4.33, -46.6), Vector2(4.88, -39.59)],
]


## what joins them. kind: open | door | gate | stair | lift | bridge | screen (no way) ; who: person, servitor, paper, light
## one: true, a one-way door (it opens from a to b only); span: metres from the one to the other where it is more than a wall (a porch, a lobby)
const LINKS := [
	{"a": "gate.fore", "b": "gate.passage", "kind": "gate", "w": 28.0, "h": 24.0},
	{"a": "gate.passage", "b": "gate.atrium", "kind": "gate", "w": 28.0, "h": 24.0},
	{"a": "gate.atrium", "b": "gate.cloaks", "kind": "door", "w": 2.2, "h": 2.7, "span": 2.4},
	{"a": "gate.atrium", "b": "gate.wash", "kind": "door", "w": 2.2, "h": 2.7, "span": 2.4},
	{"a": "gate.atrium", "b": "pet.portal", "kind": "door", "w": 5.0, "h": 10.5},
	{"a": "pet.portal", "b": "pet.hall", "kind": "door", "w": 5.0, "h": 10.5},
	{"a": "pet.hall", "b": "pet.near", "kind": "screen", "w": 0.0, "h": 0.0, "who": "light"},
	{"a": "pet.hall", "b": "pet.porters", "kind": "door", "w": 1.8, "h": 3.2},
	{"a": "pet.hall", "b": "pet.store", "kind": "door", "w": 1.8, "h": 3.2},
	{"a": "pet.porters", "b": "pet.near", "kind": "stair", "w": 1.5, "h": 2.7},
	{"a": "pet.store", "b": "pet.near", "kind": "stair", "w": 1.5, "h": 2.7},
	{"a": "pet.near", "b": "reg.hall", "kind": "stair", "w": 1.8, "h": 3.2},
	{"a": "reg.hall", "b": "reg.gate", "kind": "door", "w": 3.0, "h": 4.4},
	{"a": "reg.gate", "b": "und.hall", "kind": "door", "w": 5.0, "h": 5.0},
	{"a": "und.hall", "b": "und.cut", "kind": "open", "w": 4.4, "h": 7.0},
	{"a": "und.cut", "b": "thr.shaft", "kind": "open", "w": 2.2, "h": 3.0},
	{"a": "thr.shaft", "b": "roll.lobby", "kind": "lift", "w": 2.4, "h": 3.0},
	{"a": "roll.lobby", "b": "roll.hall", "kind": "open", "w": 12.0, "h": 10.0},
	{"a": "roll.hall", "b": "well.arcade", "kind": "open", "w": 12.0, "h": 10.0},
	{"a": "well.arcade", "b": "well.forum", "kind": "open", "w": 6.0, "h": 8.0},
	{"a": "well.forum", "b": "well.shaft", "kind": "lift", "w": 1.5, "h": 2.5},
	{"a": "well.forum", "b": "well.works", "kind": "lift", "w": 2.2, "h": 2.8},
	{"a": "well.forum", "b": "ref.lock", "kind": "lift", "w": 2.2, "h": 2.8},
	{"a": "well.forum", "b": "hou.solar", "kind": "lift", "w": 2.2, "h": 2.8},
	{"a": "well.forum", "b": "gal.run", "kind": "lift", "w": 2.2, "h": 2.8},
	{"a": "well.forum", "b": "roof.garden", "kind": "lift", "w": 2.2, "h": 2.8},
	{"a": "roof.garden", "b": "roof.way", "kind": "open", "w": 1.76, "h": 3.0},
	{"a": "ref.lock", "b": "ref.theatre", "kind": "door", "w": 3.0, "h": 3.4},
	{"a": "hou.solar", "b": "suite_kept.ante", "kind": "door", "w": 2.4, "h": 4.4, "span": 5.0},
	{"a": "hou.solar", "b": "suite_held.ante", "kind": "door", "w": 2.4, "h": 4.4, "span": 5.0},
	{"a": "suite_kept.ante", "b": "suite_kept.aud", "kind": "door", "w": 2.4, "h": 4.4},
	{"a": "suite_kept.aud", "b": "suite_kept.heads", "kind": "door", "w": 2.4, "h": 4.4},
	{"a": "suite_kept.heads", "b": "suite_kept.visor", "kind": "door", "w": 2.4, "h": 4.4},
	{"a": "suite_kept.visor", "b": "suite_kept.lib", "kind": "door", "w": 2.4, "h": 4.4},
	{"a": "suite_kept.aud", "b": "suite_kept.bed", "kind": "door", "w": 1.6, "h": 3.0, "span": 4.2},
	{"a": "suite_kept.ante", "b": "suite_kept.pass", "kind": "door", "w": 1.0, "h": 2.3, "who": "servitor"},
	{"a": "suite_kept.lib", "b": "suite_kept.pass", "kind": "door", "w": 1.0, "h": 2.3, "who": "servitor"},
	{"a": "suite_held.ante", "b": "suite_held.aud", "kind": "door", "w": 2.4, "h": 4.4},
	{"a": "suite_kept.bed", "b": "suite_kept.cell", "kind": "door", "w": 0.92, "h": 2.4},
	{"a": "suite_held.aud", "b": "suite_held.bed", "kind": "door", "w": 1.6, "h": 3.0, "span": 4.2},
	{"a": "suite_held.ante", "b": "suite_held.pass", "kind": "door", "w": 1.0, "h": 2.3, "who": "servitor"},
	{"a": "gal.run", "b": "gal.round", "kind": "open", "w": 8.0, "h": 10.0},
	{"a": "gal.round", "b": "gal.far", "kind": "open", "w": 8.0, "h": 10.0},
	{"a": "gal.far", "b": "fun.last", "kind": "open", "w": 4.6, "h": 8.0},
	{"a": "fun.last", "b": "fun.t1", "kind": "door", "w": 2.0, "h": 3.6, "one": true},
	{"a": "fun.t1", "b": "fun.unrobe", "kind": "open", "w": 1.8, "h": 3.2},
	{"a": "fun.unrobe", "b": "fun.t2", "kind": "door", "w": 1.8, "h": 3.2, "one": true},
	{"a": "fun.t2", "b": "fun.carve", "kind": "open", "w": 1.6, "h": 2.9},
	{"a": "fun.carve", "b": "fun.t3", "kind": "door", "w": 1.6, "h": 2.9, "one": true},
	{"a": "fun.t3", "b": "fun.withdraw", "kind": "door", "w": 1.4, "h": 2.6, "one": true},
	{"a": "fun.withdraw", "b": "qui.car", "kind": "lift", "w": 1.6, "h": 2.6, "one": true},
	{"a": "qui.car", "b": "qui.bed", "kind": "door", "w": 1.5, "h": 2.8},
	{"a": "qui.bed", "b": "qui.mask", "kind": "door", "w": 1.4, "h": 2.8},
	{"a": "qui.mask", "b": "qui.way", "kind": "door", "w": 1.6, "h": 2.9},
	{"a": "qui.way", "b": "well.shaft", "kind": "door", "w": 2.2, "h": 3.0},
	{"a": "well.works", "b": "gate.atrium", "kind": "lift", "w": 2.2, "h": 2.8, "later": true},
]


# ------------------------------------------------------------------ the audit: the plan checked before a wall is drawn
static func area(p: PackedVector2Array) -> float:
	var a := 0.0
	for i in p.size():
		var b := p[(i + 1) % p.size()]
		a += p[i].x * b.y - b.x * p[i].y
	return absf(a) * 0.5


## a room's plan in the world: [Vector2], and its floor's height
static func world_poly(r: Dictionary, fr: Dictionary) -> PackedVector2Array:
	var f: Transform3D = fr[r["zone"]]
	var out := PackedVector2Array()
	for p: Vector2 in (r["poly"] as PackedVector2Array):
		var w := f * Vector3(p.x, 0, p.y)
		out.append(Vector2(w.x, w.z))
	return out


## where a room lies behind a walk of the well, its wall and the well's are the two faces of ONE wall, and the well's stands forward of the rest of
## the walk's by so much. (Whatever hangs on that wall asks here: two curtained doors hung on the old line, half a metre inside the stone)
static func jut(y: float, side: int) -> float:
	if (absf(y - 105.0) < 1.0 and side == 5) or (absf(y - 285.0) < 1.0 and side == 3):
		return 0.5
	return 0.7 if absf(y - 255.0) < 1.0 and side == 4 else 0.0


## what a room's walls and their niches take behind the edge of its floor, as quads: "deep" one depth, or one for each edge
static func behind(r: Dictionary) -> Array:
	var p: PackedVector2Array = r["_wp"]
	var s := 0.0
	for i in p.size():
		s += p[i].cross(p[(i + 1) % p.size()])
	var d: Variant = r.get("deep", 0.3)
	var out: Array = []
	for i in p.size():
		var a := p[i]
		var b := p[(i + 1) % p.size()]
		var w: float = float((d as Array)[i]) if d is Array else float(d)
		if w < 0.05 or a.distance_to(b) < 0.2:
			continue
		var t := (b - a).normalized()
		var n := Vector2(t.y, -t.x) * signf(s)
		out.append([PackedVector2Array([a + t * 0.06, b - t * 0.06, b - t * 0.06 + n * w, a + t * 0.06 + n * w]), w])
	return out


static func audit() -> Dictionary:
	var fr := frames()
	var rs := rooms()
	var faults: Array = []
	var byid := {}
	for r: Dictionary in rs:
		byid[r["id"]] = r
		var y0: float = (fr[r["zone"]] as Transform3D).origin.y + float(r["y"])
		var wp := world_poly(r, fr)
		r["_wp"] = wp
		r["_y0"] = y0
		r["_y1"] = y0 + float(r["h"])
		var t := tier_at(y0 + 0.1)
		if t >= 0 and not bool(r.get("open", false)):
			for p: Vector2 in wp:
				if not in_solid(p, t, float(r.get("wall", WALL - 0.6))):
					faults.append("%s: a corner at %.1f, %.1f stands in the star's wall" % [r["id"], p.x, p.y])
					break
		if float(r["h"]) < 2.2:
			faults.append("%s: %.1f m high" % [r["id"], r["h"]])
	# two rooms share no volume (a ring with its hole is taken as its outline less the hole)
	for i in rs.size():
		for j in range(i + 1, rs.size()):
			var a: Dictionary = rs[i]
			var b: Dictionary = rs[j]
			if minf(a["_y1"], b["_y1"]) - maxf(a["_y0"], b["_y0"]) < 0.05 or a.has("ring") or b.has("ring"):
				continue
			var ar := 0.0
			for q: PackedVector2Array in Geometry2D.intersect_polygons(a["_wp"], b["_wp"]):
				ar += area(q)
			if ar > 0.6:
				faults.append("%s and %s share %.1f m2 of plan" % [a["id"], b["id"], ar])
	# ... nor does the wall of one stand in the other: a floor has no thickness, and a niche is a metre and more (the first draft's gallery
	# put its niches through the room beside it, and this audit, which looked at floors only, let it)
	var joined := {}
	for l: Dictionary in LINKS:
		joined[l["a"] + ">" + l["b"]] = true
		joined[l["b"] + ">" + l["a"]] = true
	for a: Dictionary in rs:
		if a.has("ring") or bool(a.get("open", false)):
			continue
		for b: Dictionary in rs:
			if a == b or b.has("ring") or bool(b.get("open", false)) or joined.has(a["id"] + ">" + b["id"]) or minf(a["_y1"], b["_y1"]) - maxf(a["_y0"], b["_y0"]) < 0.3:
				continue
			for w: Array in behind(a):
				var ar := 0.0
				for q: PackedVector2Array in Geometry2D.intersect_polygons(w[0], b["_wp"]):
					ar += area(q)
				if ar > 0.05:
					faults.append("a wall of %s, %.1f m deep, stands in %s (%.2f m2)" % [a["id"], w[1], b["id"], ar])
				if str(a["id"]) < str(b["id"]) and a.has("deep") and b.has("deep"):
					for v: Array in behind(b):
						ar = 0.0
						for q: PackedVector2Array in Geometry2D.intersect_polygons(w[0], v[0]):
							ar += area(q)
						if ar > 0.10:
							faults.append("the walls of %s and %s, %.1f and %.1f m deep, go through each other (%.2f m2)" % [a["id"], b["id"], w[1], v[1], ar])
	# every room is reached from the forecourt, and every person can leave again; the one-way doors are the only trap
	var go := {}
	for l: Dictionary in LINKS:
		if not byid.has(l["a"]) or not byid.has(l["b"]):
			faults.append("a link names no room: %s to %s" % [l["a"], l["b"]])
			continue
		if l["kind"] == "screen" or bool(l.get("later", false)):
			continue
		if float(l["w"]) < 0.9 or float(l["h"]) < 2.1:
			faults.append("%s to %s: a way %.1f by %.1f" % [l["a"], l["b"], l["w"], l["h"]])
		(go.get_or_add(l["a"], []) as Array).append(l["b"])
		if not bool(l.get("one", false)):
			(go.get_or_add(l["b"], []) as Array).append(l["a"])
	var seen := _flood("gate.fore", go)
	for r: Dictionary in rs:
		if not seen.has(r["id"]):
			faults.append("%s: no way to it" % r["id"])
		elif not _flood(r["id"], go).has("gate.fore"):
			faults.append("%s: no way out of it" % r["id"])
	return {"rooms": rs.size(), "links": LINKS.size(), "faults": faults}


static func _flood(from: String, go: Dictionary) -> Dictionary:
	var seen := {from: true}
	var q: Array = [from]
	while not q.is_empty():
		for n: String in (go.get(q.pop_back(), []) as Array):
			if not seen.has(n):
				seen[n] = true
				q.append(n)
	return seen


## the plan as plain JSON (tools/draw_plan.py draws from it)
static func dump() -> Dictionary:
	var fr := frames()
	var rs: Array = []
	for r: Dictionary in rooms():
		var wp: Array = []
		for p: Vector2 in world_poly(r, fr):
			wp.append([snappedf(p.x, 0.01), snappedf(p.y, 0.01)])
		var o := {"id": r["id"], "zone": r["zone"], "name": r["name"], "state": r["state"], "y": (fr[r["zone"]] as Transform3D).origin.y + float(r["y"]), "h": r["h"], "poly": wp, "area": snappedf(area(r["poly"]), 0.1)}
		rs.append(o)
	var ol: Array = []
	for t in 3:
		var a: Array = []
		for p: Vector2 in outline(t):
			a.append([snappedf(p.x, 0.01), snappedf(p.y, 0.01)])
		ol.append({"y0": TIERS[t][1], "y1": TIERS[t][2], "poly": a})
	return {"rooms": rs, "links": LINKS, "zones": ZONES, "tiers": ol, "modules": MODULES, "wells": range(6).map(func(k: int) -> Array: return [well_centre(k).x, well_centre(k).y]), "well_r": WR, "podium_r": RP, "stalk_r": RK}
