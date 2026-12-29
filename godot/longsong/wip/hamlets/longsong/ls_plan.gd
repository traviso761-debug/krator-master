extends RefCounted
## LONGSONG, THE PLAN AS DATA (2026-12-28): the History Monks' house as an hourglass in section and a wheel of eight in plan. PLAN.md says
## why each room is where it is. Nothing here draws: the zone builders (ls_z_*.gd) draw these records; audit() and the drawings read them.
## The same shape as the Sanctum's plan (sanctum/sn_plan.gd), whose helpers it uses, so its host, tools and tests take it.
##   x east (up the valley), y up, z SOUTH (uphill), metres: the old page frame (settlements/longsong), so the site and the valley fit. The
##   ward is y 0. One comes from the north and walks south. The sun stands in the north.
##   Every zone's frame is unturned: a zone's own x and z are the world's, less its origin. Azimuths are degrees from north, eastward.

const Sn := preload("res://sanctum/sn_plan.gd")

const SITE := Vector2(1228.88, 1621.23)
const DAY := 0.0        # the day the game begins: the spring equinox, a Manḍē, the day after a Double Dark. At this place (62 S) the sun is up from six to six, 28
                        # degrees high at noon, and behind the Giant from 9:50 to 11:50 (krator/sky_model.gd)
const HOUR := 8.4       # one comes up the avenue with an hour and a half of sun left before the Dark
const NOON := 28.1      # the sun's height at noon on that day, degrees: the disc's window (EYE) stands so that it falls into the well
const WEEK := ["mande", "tyusde", "vensde", "tarsde", "phiraide", "saarde", "sande"]

# ------------------------------------------------------------------ the measures everything hangs on
const C := Vector2(0, 92)            # the hourglass's axis
const Y_ARR := 31.0                  # arrival
const Y_WHEEL := 40.0                # the Assembly's floor, the Round, the eight houses
const Y_GAL := 49.0                  # the gallery, the terrace, the Chronicle
const Y_CON := 58.0                  # the Council, the elders
const Y_ABB := 67.0
const Y_HRS := 76.0
const Y_ST := [31.0, 22.0, 13.0, 4.0]      # the four stacks
const Y_GATE := -5.0
const Y_KEEP := -14.0
const Y_TOP := -28.0                 # the cavern's crown
const Y_LOW := -62.0                 # its floor
const R_HALL := 17.0                 # the Assembly
const R_IN := 18.8                   # the Round, inside
const R_OUT := 23.6                  # ... and outside
const R_WALL := 24.6                 # ... and its wall's far face
const R_WELL := 0.95                 # the Neck
const R_ST0 := 1.4                   # the two stairs round it
const R_ST1 := 4.4
const R_SK0 := 5.3                   # the stacks round them
const R_SK1 := 16.0
const PITCH := 6.0                   # one turn of either stair; so a storey of nine metres is a turn and a half, and at every floor the two stairs change sides
const RISERS := 34                   # to a turn
const R_CAV := 26.0
const WHEEL_R := 7.2                 # the Procrastinator
const WHEEL_H := 19.0
const EYE := Vector3(0, 53.1, 67.4)  # the round window over the gallery's north door: from here to the well-head is NOON degrees down
const SAND_G := 5.0                  # grams a second
const DAY_KG := 432.0                # ... a day

## the eight houses, by the azimuth of their door in the Round, and what lies under each
const EIGHT := [[0.0, "arrival", "LS-008"], [45.0, "table", "LS-001"], [90.0, "cells", "LS-002"], [135.0, "restore", "LS-003"],
	[180.0, "red", "LS-006"], [225.0, "catalogue", "LS-004"], [270.0, "school", "LS-005"], [315.0, "garden", "LS-007"]]

## COLUMNS, where a builder has to put them: room -> {at: [[x, z]...] in the zone's axes, r: half its breadth, clear: what must be free between any two and
## the walls it does not touch}. No column stands in a public room that is not here
const COLS := {
	"hal.forty": {"at": [[-19.5, -9], [-6.5, -9], [6.5, -9], [19.5, -9], [-19.5, 9], [-6.5, 9], [6.5, 9], [19.5, 9]], "r": 1.35, "clear": 10.0},      # (each in the middle of a bay of the old forty: ls_z_hall.gd)
}


## a point of the wheel: radius, azimuth (degrees from north, eastward), about the axis
static func pol(r: float, az: float, c := Vector2.ZERO) -> Vector2:
	var a := deg_to_rad(az)
	return c + Vector2(sin(a), -cos(a)) * r


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return Sn.rect(x0, z0, x1, z1)


static func ngon(n: int, r: float, first := 0.0, c := Vector2.ZERO) -> PackedVector2Array:
	return Sn.ngon(n, r, first, c)


## a sector of a ring, from one azimuth to another (a whole ring: 0.1 to 359.9)
static func arc(r0: float, r1: float, a0: float, a1: float, c := Vector2.ZERO) -> PackedVector2Array:
	var n := maxi(2, ceili((a1 - a0) / 7.5))
	var p := PackedVector2Array()
	for i in n + 1:
		p.append(pol(r1, lerpf(a0, a1, float(i) / n), c))
	for i in n + 1:
		p.append(pol(r0, lerpf(a1, a0, float(i) / n), c))
	return p


static func ring(r0: float, r1: float) -> PackedVector2Array:
	return arc(r0, r1, 0.1, 359.9)


## a passage from a to b, so much to either side of its middle
static func slant(a: Vector2, b: Vector2, half: float) -> PackedVector2Array:
	var t := (b - a).normalized()
	var n := Vector2(-t.y, t.x) * half
	return PackedVector2Array([a + n, b + n, b - n, a - n])


static func area(p: PackedVector2Array) -> float:
	return Sn.area(p)


static func world_poly(r: Dictionary, fr: Dictionary) -> PackedVector2Array:
	return Sn.world_poly(r, fr)


static func frame(at: Vector3, yaw_deg := 0.0) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, deg_to_rad(yaw_deg)), at)


## where each zone's own axes stand in the world (none is turned)
const ORIGINS := {
	"front": Vector3(0, 0, 0), "asking": Vector3(0, 31, 14), "hall": Vector3(0, 31, 42), "chapels": Vector3(0, 31, 59),
	"debate": Vector3(-46, 31, 31), "readers": Vector3(-46, 31, 64), "testimony": Vector3(44, 31, 59), "welcome": Vector3(44, 31, 31), "closed": Vector3(-77, 31, 31),
	"assembly": Vector3(0, 40, 92), "round": Vector3(0, 40, 92), "table": Vector3(52, 40, 66), "kitchen": Vector3(83, 40, 66), "cells": Vector3(61, 40, 92),
	"restore": Vector3(60, 40, 132), "red": Vector3(0, 40, 118), "catalogue": Vector3(-46, 40, 132), "school": Vector3(-60, 40, 96), "garden": Vector3(-46, 40, 64),
	"dojo": Vector3(-78, 40, 60), "stillness": Vector3(-46, 49, 90), "chronicle": Vector3(0, 49, 134), "silence": Vector3(36, 58, 138), "abbot": Vector3(0, 67, 134),
	"hours": Vector3(0, 76, 134), "stacks": Vector3(0, 31, 92), "deep": Vector3(0, 13, 92), "neck": Vector3(0, 31, 92), "keepers": Vector3(0, -14, 92),
	"glass": Vector3(0, -62, 92), "tithe": Vector3(38, 0, 26), "press": Vector3(-38, 0, 26), "hands": Vector3(0, 0, 26), "run": Vector3(94, 40, 100),
}


static func frames() -> Dictionary:
	var f := {}
	for k: String in ORIGINS:
		f[k] = frame(ORIGINS[k])
	return f


# ------------------------------------------------------------------ the zones, in the order of the walk
## as sanctum/sn_plan.gd: exp, eye: the eye's setting; fog: density x 1000; sees: what is drawn from it; hour: what the light was drawn for; hue: the one
## colour that is in its stuff; lux: the plan's, not a measurement; rev: [room size, wet]; sky: the open air shows; ring: PLAN.md section 2
## pane: a room of its own air through whose windows the sky is drawn; out: what stands and lies outside is drawn with it; sun: the real sun comes in at its openings (with pane);
## sunfar: how far from the eye it throws shadows, metres
const ZONES := {
	"front": {"title": "Longsong", "sub": "It has been called a fortress. Nobody who has carried barley up to it thinks so.", "grammar": "outside", "hue": "none", "hour": 8.4, "exp": 1.0, "fog": 0.5, "sky": true, "sunfar": 360.0, "sees": ["asking"], "lux": 40000, "rev": [0.1, 0.02], "bounces": 6},
	"asking": {"title": "The Asking", "sub": "What have you come to remember?", "grammar": "gate", "hue": "none", "hour": 8.6, "exp": 1.0, "eye": 1.2, "fog": 3.0, "pane": true, "out": true, "sun": true, "sunfar": 160.0, "sees": ["front", "hall"], "lux": 25, "rev": [0.4, 0.12], "bounces": 12},
	"hall": {"title": "The Hall of Forty", "sub": "There used to be forty", "grammar": "great", "hue": "saffron", "hour": 9.4, "exp": 1.0, "fog": 2.4, "sees": ["asking", "round", "chapels", "debate", "readers", "testimony", "welcome"], "lux": 900, "rev": [0.85, 0.26], "bounces": 18},
	"chapels": {"title": "The Founders and the Lamps", "sub": "Eight of them are accounted for", "grammar": "treasury", "hue": "gold", "hour": 9.6, "exp": 1.0, "eye": 1.2, "fog": 5.0, "sees": ["hall"], "lux": 15, "rev": [0.6, 0.22], "bounces": 18},
	"debate": {"title": "The Court of Open and Shut", "sub": "Take a side. You may change it, but you must walk.", "grammar": "court", "hue": "none", "hour": 10.0, "exp": 1.0, "fog": 0.8, "sky": true, "sees": ["hall", "garden"], "lux": 20000, "rev": [0.35, 0.08], "bounces": 14},
	"readers": {"title": "The Reading Room", "sub": "What the house is willing to be asked about", "grammar": "long", "hue": "none", "hour": 10.4, "exp": 1.0, "fog": 2.2, "sees": ["hall"], "lux": 300, "rev": [0.5, 0.10], "bounces": 16},
	"testimony": {"title": "The Hall of Testimony", "sub": "Seen, said, inferred", "grammar": "cell", "hue": "none", "hour": 10.8, "exp": 1.0, "eye": 1.25, "fog": 4.0, "sees": ["hall"], "lux": 20, "rev": [0.45, 0.08], "bounces": 12},
	"welcome": {"title": "The Hall of Welcome", "sub": "Everything here was given. Not everything was wanted.", "grammar": "house", "hue": "saffron", "hour": 11.2, "exp": 1.0, "fog": 1.8, "sky": true, "sunfar": 160.0, "sees": ["hall", "front"], "lux": 600, "rev": [0.45, 0.12], "bounces": 18},
	"round": {"title": "The Round", "sub": "With the right hand to the wheels", "grammar": "street", "hue": "none", "hour": 11.4, "exp": 1.0, "fog": 2.6, "sees": ["hall", "assembly", "table", "garden", "cells", "school", "restore", "catalogue", "red"], "lux": 250, "rev": [0.6, 0.20], "bounces": 18},
	"assembly": {"title": "The Upper Glass", "sub": "Five grams a second", "grammar": "great", "hue": "none", "hour": 12.0, "exp": 1.0, "eye": 1.2, "fog": 5.0, "pane": true, "sees": ["round", "neck"], "lux": 60, "rev": [0.95, 0.40], "bounces": 20},
	"garden": {"title": "The Garden of Days", "sub": "It is two hundred millimetres deep and eight hundred years long", "grammar": "court", "hue": "none", "hour": 15.6, "exp": 1.0, "fog": 0.6, "sky": true, "sees": ["round", "dojo"], "lux": 15000, "rev": [0.2, 0.04], "bounces": 10},
	"table": {"title": "The Refectory", "sub": "Three hundred and twenty bowls, and one voice", "grammar": "great", "hue": "saffron", "hour": 12.6, "exp": 1.0, "fog": 3.0, "sees": ["round", "kitchen"], "lux": 350, "rev": [0.75, 0.24], "bounces": 18},
	"kitchen": {"title": "The Eight Fires", "sub": "The cooks say theirs came first", "grammar": "works", "hue": "none", "hour": 11.0, "exp": 1.0, "fog": 6.0, "sees": ["table", "run"], "lux": 120, "rev": [0.55, 0.16], "bounces": 18},
	"cells": {"title": "The Sleeping House", "sub": "If the lamp is lit, the door is awake", "grammar": "cell", "hue": "none", "hour": 20.6, "exp": 1.0, "fog": 3.0, "sees": ["round", "run"], "lux": 40, "rev": [0.6, 0.18], "bounces": 18},
	"school": {"title": "The House of Forms", "sub": "First lesson: one drop", "grammar": "long", "hue": "none", "hour": 9.0, "exp": 1.0, "fog": 2.0, "sees": ["round"], "lux": 250, "rev": [0.45, 0.10], "bounces": 18},
	"dojo": {"title": "The Floor", "sub": "One place on it is worn. Do not stand there.", "grammar": "dojo", "hue": "none", "hour": 14.4, "exp": 1.0, "fog": 1.6, "sees": ["garden", "closed"], "lux": 500, "rev": [0.55, 0.14], "bounces": 16},
	"closed": {"title": "The Closed Ward", "sub": "They are guests. They are asked to stay.", "grammar": "house", "hue": "none", "hour": 15.0, "exp": 1.0, "fog": 0.8, "sky": true, "sees": ["dojo"], "lux": 9000, "rev": [0.25, 0.06], "bounces": 14},
	"restore": {"title": "The Restoration Halls", "sub": "Things are returned as nearly as possible to before", "grammar": "works", "hue": "none", "hour": 10.6, "exp": 1.0, "fog": 2.4, "sees": ["round", "run"], "lux": 500, "rev": [0.5, 0.12], "bounces": 18},
	"catalogue": {"title": "The Catalogue", "sub": "Name, book, last night's dream", "grammar": "long", "hue": "none", "hour": 15.2, "exp": 1.0, "fog": 2.4, "sees": ["round", "stacks"], "lux": 400, "rev": [0.6, 0.14], "bounces": 18},
	"stacks": {"title": "The Peoples and the Ancients", "sub": "Two floors of what other people said about it", "grammar": "archive", "hue": "none", "hour": 16.0, "exp": 1.0, "eye": 1.25, "fog": 4.0, "sees": ["catalogue", "neck", "deep"], "lux": 25, "rev": [0.4, 0.08], "bounces": 16},
	"deep": {"title": "The Order's Own, and the Strange", "sub": "The clock here is slow, and exact", "grammar": "archive", "hue": "none", "hour": 16.6, "exp": 1.0, "eye": 1.3, "fog": 5.0, "sees": ["neck", "stacks", "keepers"], "lux": 10, "rev": [0.4, 0.08], "bounces": 16},
	"neck": {"title": "The Neck", "sub": "Those going down do not meet those coming up", "grammar": "way", "hue": "none", "hour": 17.0, "exp": 1.0, "eye": 1.3, "fog": 6.0, "sees": ["stacks", "deep", "keepers", "glass", "assembly"], "lux": 10, "rev": [0.8, 0.36], "bounces": 18},
	"keepers": {"title": "The Keepers' Round", "sub": "Leave your watch. It will be looked after.", "grammar": "treasury", "hue": "none", "hour": 18.0, "exp": 1.0, "eye": 1.3, "fog": 6.0, "sees": ["neck", "deep"], "lux": 10, "rev": [0.6, 0.20], "bounces": 18},
	"glass": {"title": "The Lower Glass", "sub": "It arrives on time. The time is not ours.", "grammar": "great", "hue": "blue", "hour": 19.0, "exp": 1.0, "eye": 1.35, "fog": 4.0, "sees": ["neck"], "lux": 6, "rev": [0.98, 0.42], "bounces": 22},
	"red": {"title": "The Red Door", "sub": "Say one thing you have been wrong about", "grammar": "treasury", "hue": "red", "hour": 17.4, "exp": 1.0, "eye": 1.2, "fog": 4.0, "sees": ["round", "chronicle"], "lux": 25, "rev": [0.55, 0.20], "bounces": 18},
	"chronicle": {"title": "The Chronicle", "sub": "Today is on the table. It is still wet.", "grammar": "great", "hue": "red", "hour": 16.8, "exp": 1.0, "fog": 2.4, "pane": true, "out": true, "sees": ["red", "assembly"], "lux": 200, "rev": [0.55, 0.16], "bounces": 18},
	"silence": {"title": "Brother Silence", "sub": "Sixty-one years under a vow. Eight portions.", "grammar": "works", "hue": "none", "hour": 21.4, "exp": 1.0, "eye": 1.2, "fog": 3.4, "sees": ["red"], "lux": 40, "rev": [0.3, 0.06], "bounces": 16},
	"abbot": {"title": "The Abbot", "sub": "One waits", "grammar": "house", "hue": "none", "hour": 18.2, "exp": 1.0, "fog": 1.6, "pane": true, "out": true, "sun": true, "sunfar": 260.0, "sees": ["red", "front"], "lux": 120, "rev": [0.4, 0.10], "bounces": 18},
	"stillness": {"title": "The Garden of Held Water", "sub": "It is always a little earlier here", "grammar": "court", "hue": "none", "hour": 18.6, "exp": 1.0, "fog": 1.6, "sky": true, "sees": ["assembly"], "lux": 300, "rev": [0.4, 0.10], "bounces": 16},
	"hours": {"title": "The Hall of Hours", "sub": "None of them is wrong. Each has a card.", "grammar": "works", "hue": "none", "hour": 22.4, "exp": 1.0, "fog": 1.4, "sky": true, "sees": ["red", "front"], "lux": 60, "rev": [0.5, 0.14], "bounces": 18},
	"tithe": {"title": "The Tithe Barn", "sub": "A valley, by weight", "grammar": "works", "hue": "none", "hour": 9.2, "exp": 1.0, "fog": 4.0, "pane": true, "out": true, "sun": true, "sunfar": 160.0, "sees": ["front", "hands"], "lux": 150, "rev": [0.7, 0.18], "bounces": 18},
	"press": {"title": "The Printing Hall", "sub": "The house prints what it is willing to be quoted on", "grammar": "works", "hue": "none", "hour": 10.2, "exp": 1.0, "fog": 3.0, "pane": true, "out": true, "sun": true, "sunfar": 160.0, "sees": ["front", "hands"], "lux": 200, "rev": [0.6, 0.14], "bounces": 18},
	"hands": {"title": "The Hands", "sub": "A hundred seats. The bread is better here.", "grammar": "house", "hue": "none", "hour": 12.4, "exp": 1.0, "fog": 3.0, "sees": ["tithe", "press", "asking"], "lux": 100, "rev": [0.4, 0.10], "bounces": 16},
	"run": {"title": "The Run", "sub": "Nobody is to hinder whoever is sweeping", "grammar": "works", "hue": "none", "hour": 7.0, "exp": 1.0, "fog": 1.8, "sky": true, "sees": ["kitchen", "cells", "restore"], "lux": 200, "rev": [0.35, 0.10], "bounces": 16},
}

## WHERE TWO ZONES CAN SEE ONE ANOTHER, for those that do so at a door or a window only: [one, other, how near the eye has to be (m), the places (world)].
## Every other pair goes by `sees`
const JOINTS := [
	["hall", "chapels", 14.0, [Vector3(-13, 32.6, 58), Vector3(13, 32.6, 58)]],
	["hall", "debate", 16.0, [Vector3(-26.6, 32.6, 39)]],
	["hall", "readers", 14.0, [Vector3(-26.6, 32.6, 45)]],
	["hall", "testimony", 14.0, [Vector3(26.6, 32.6, 45)]],
	["hall", "welcome", 16.0, [Vector3(26.6, 32.6, 39)]],
	["hall", "assembly", 34.0, [Vector3(0, 41, 62)]],      # (the thread, from the hall's floor, through the Round and both its doors)
	["round", "table", 12.0, [Vector3(17.4, 41.6, 74.6)]],
	["round", "garden", 12.0, [Vector3(-17.4, 41.6, 74.6)]],
	["round", "cells", 12.0, [Vector3(25.3, 41.6, 92)]],
	["round", "school", 12.0, [Vector3(-25.3, 41.6, 92)]],
	["round", "restore", 12.0, [Vector3(17.4, 41.6, 109.4)]],
	["round", "catalogue", 12.0, [Vector3(-17.4, 41.6, 109.4)]],
	["round", "red", 12.0, [Vector3(0, 41.6, 117.5)]],
]


static func joint(a: String, b: String) -> Array:
	for q: Array in JOINTS:
		if q[0] == a and q[1] == b:
			return q
	return []


# ------------------------------------------------------------------ the rooms
## {id, zone, name, y (over the zone's floor), h, poly (the zone's x and z), ring (PLAN.md section 2), open (to the sky), deep (what its walls take behind
## its edge: one number, or one for each edge), density (square metres a person)}
static func rooms() -> Array:
	var R: Array = []
	var add := func(id: String, zone: String, name: String, ringno: int, y: float, h: float, poly: PackedVector2Array, o := {}) -> void:
		var r := {"id": id, "zone": zone, "name": name, "ring": ringno, "y": y, "h": h, "poly": poly, "state": "kept", "density": 12.0}
		r.merge(o, true)
		R.append(r)
	# ---- outside
	add.call("fro.road", "front", "The Bridge", 0, -7.5, 90.0, PackedVector2Array([Vector2(-8, -200), Vector2(8, -200), Vector2(8, -272), Vector2(-8, -272), Vector2(-8, -267.7), Vector2(-9.9, -264.9), Vector2(-9.9, -262), Vector2(-8, -262)]), {"open": true, "density": 60.0})
	add.call("fro.valley", "front", "The Valley Underfoot", 0, -13.70832, 90.0, ngon(40, 13.5, 0.0, Vector2(-32.2, -282.6)), {"open": true, "density": 60.0})      # (ls_land.gd ROADS)
	add.call("fro.gate", "front", "The Great Gate", 0, -7.5, 90.0, rect(-16.6, -200, 16.6, -176), {"open": true, "density": 40.0})
	add.call("fro.avenue", "front", "The Avenue", 0, -7.5, 97.0, rect(-40, -176, 40, -30), {"open": true, "density": 100.0})
	add.call("fro.foot", "front", "The Forecourt", 0, 0.0, 90.0, PackedVector2Array([Vector2(-84, -30), Vector2(84, -30), Vector2(84, 6), Vector2(60, 6), Vector2(60, -14), Vector2(-60, -14), Vector2(-60, 6), Vector2(-84, 6)]), {"open": true, "density": 60.0})
	add.call("fro.drill", "front", "The Drill Ground", 0, 0.0, 90.0, rect(-92, -62, -44, -30), {"open": true, "density": 20.0})
	add.call("fro.stair", "front", "The Great Stair", 0, 0.0, 90.0, PackedVector2Array([Vector2(-41, -14), Vector2(41, -14), Vector2(41, -2), Vector2(0, -2), Vector2(0, 4), Vector2(-41, 4)]), {"open": true, "density": 60.0})
	add.call("fro.terrace", "front", "The Threshold", 0, Y_ARR, 60.0, PackedVector2Array([Vector2(-62, 4), Vector2(0, 4), Vector2(0, -2), Vector2(41, -2), Vector2(41, 4), Vector2(62, 4), Vector2(62, 13.4), Vector2(-62, 13.4)]), {"open": true, "density": 60.0})
	add.call("fro.roof", "front", "The Terrace over the Hall", 3, Y_GAL, 60.0, PackedVector2Array([Vector2(-26.5, 28), Vector2(26.5, 28), Vector2(26.5, 66), Vector2(6, 66), Vector2(6, 67.4), Vector2(-6, 67.4), Vector2(-6, 66), Vector2(-26.5, 66)]), {"open": true, "density": 60.0})
	# ---- 1. the Asking (z 0 is the front's face)
	add.call("ask.way", "asking", "The Asking", 1, 0.0, 4.2, rect(-2.4, 0, 2.4, 12), {"density": 12.0})
	add.call("ask.porter", "asking", "The Porter", 2, 0.0, 4.6, ngon(24, 3.9, 0.0, Vector2(7.5, 6)), {"density": 10.0})
	add.call("ask.arms", "asking", "What Is Left at the Door", 1, 0.0, 4.6, ngon(24, 3.9, 0.0, Vector2(-7.5, 6)), {"density": 20.0})
	add.call("ask.brooms", "asking", "Brooms", 1, 0.0, 2.6, rect(-15.4, 10.8, -3.2, 12), {"density": 20.0})
	# ---- 2. the Hall of Forty (0, 0 its middle)
	add.call("hal.forty", "hall", "The Hall of Forty", 1, 0.0, 17.0, rect(-26, -15, 26, 15), {"density": 20.0, "deep": 0.9})
	add.call("hal.stair", "hall", "The White Stair", 1, 4.2, 13.0, rect(-5, 16, 5, 25), {"density": 40.0, "deep": 0.9})
	# ---- the chapels either side of the stair, and the low way under it (z 0 their north wall)
	add.call("cha.founders", "chapels", "The Founders", 1, 0.0, 7.6, rect(-25, 0, -7, 14), {"density": 10.0})
	add.call("cha.lamps", "chapels", "The Lamp Hall", 1, 0.0, 7.6, rect(7, 0, 25, 14), {"density": 10.0})
	add.call("cha.low", "chapels", "The Low Way", 1, 0.0, 3.2, rect(-6.2, 9.8, 6.2, 13), {"density": 20.0})
	# ---- west: to ask
	add.call("deb.lobby", "debate", "The Two Doors", 1, 0.0, 3.6, rect(17, 6, 18.8, 10), {"density": 20.0})
	add.call("deb.court", "debate", "The Court of Open and Shut", 1, 0.0, 40.0, rect(-16, -12, 16, 12), {"open": true, "density": 6.0})
	add.call("deb.gallery", "debate", "The Gallery of the Undecided", 1, 5.4, 34.0, rect(-16, -12, 16, 12), {"open": true, "density": 8.0})
	add.call("rea.cloaks", "readers", "Cloaks and Slips", 1, 0.0, 4.2, rect(6, -20.6, 18.8, -14), {"density": 10.0})
	add.call("rea.hall", "readers", "The Reading Room", 1, 0.0, 7.8, rect(-16, -12, 16, 12), {"density": 8.0})
	add.call("rea.answers", "readers", "The Answers", 1, 0.0, 8.2, rect(-32, -10, -18, 10), {"density": 20.0})
	# ---- east: to give
	add.call("wel.lobby", "welcome", "The Bowing Step", 1, 0.0, 3.6, rect(-16.8, 6, -15, 10), {"density": 20.0})
	add.call("wel.hall", "welcome", "The Hall of Welcome", 1, 0.0, 8.2, rect(-14, -12, 14, 12), {"density": 8.0})
	add.call("wel.gifts", "welcome", "What Was Given", 1, 0.0, 5.2, rect(15.2, -12, 19.8, 12), {"density": 12.0})
	add.call("wel.moss", "welcome", "The Moss Court", 1, 0.0, 40.0, rect(21, -3, 35, 12), {"open": true, "density": 20.0})
	for k in 3:
		add.call("wel.g%d" % (k + 1), "welcome", ["The Room of the Envoy", "The Room of the Second Envoy", "The Scholar's Room"][k], 1, 0.0, 3.6, rect(21 + 4.9 * k, -12, 25.2 + 4.9 * k, -4.2), {"density": 15.0})
		add.call("wel.g%d" % (k + 4), "welcome", ["The Room with the Good Bed", "The Room Nobody Asks For", "The Room of the One Who Stayed"][k], 1, 0.0, 3.6, rect(36.2, -12 + 8.2 * k, 46, -4.4 + 8.2 * k), {"density": 20.0})
	add.call("wel.bath", "welcome", "The Guests' Bath", 1, 0.0, 3.6, rect(32, 13.4, 46, 19.4), {"density": 12.0})
	add.call("tes.wait", "testimony", "The Bench", 1, 0.0, 4.2, rect(-16.8, -15.6, -4, -9), {"density": 5.0})
	add.call("tes.hall", "testimony", "The Hall of Testimony", 1, 0.0, 7.8, rect(-14, -7, 14, 9), {"density": 20.0})
	add.call("tes.secretary", "testimony", "The Secretary of the Order", 3, 0.0, 5.0, rect(16, -7, 30, 7), {"density": 15.0})
	# ---- the Closed Ward: it looks like the front's blank west end
	add.call("clo.garden", "closed", "The Garden with One Door", 5, 0.0, 40.0, rect(-9.4, -11.5, 11, 1), {"open": true, "density": 20.0})
	add.call("clo.hall", "closed", "The Guests' Hall", 5, 0.0, 4.0, rect(-9.4, 2, 11, 7.4), {"density": 10.0})
	for k in 5:
		add.call("clo.r%d" % (k + 1), "closed", ["The Woman Who Is Expected", "The Clerk from the Pile", "The Same Man", "The Child's Room, Kept", "Ready"][k], 5, 0.0, 3.2, rect(-9.4 + 4.1 * k, 8.2, -5.7 + 4.1 * k, 13.4), {"density": 15.0})
	add.call("clo.stair", "closed", "The Masters' Stair", 5, 0.0, 12.6, rect(-13, 2.4, -10.4, 38.4), {"density": 40.0})
	# ---- the wheel. 3. the Assembly
	add.call("ass.hall", "assembly", "The Upper Glass", 1, 0.0, 26.0, ngon(48, R_HALL), {"density": 1.4, "deep": 1.6})
	add.call("ass.gallery", "assembly", "The Upper Round", 3, Y_GAL - Y_WHEEL, 5.4, ring(R_IN, R_OUT), {"density": 12.0, "deep": 0.6})
	add.call("ass.attic", "assembly", "Behind the Vault", 5, 14.9, 4.0, ring(18.9, 24.3), {"density": 60.0, "deep": 0.3})
	add.call("ass.crown", "assembly", "The Crown", 5, 26.6, 4.0, ring(3.4, 5.6), {"density": 20.0, "deep": 0.3})
	# ---- 4. the Round, in four parts: the north for anybody, the sides for the house, the south for monks
	add.call("rou.n", "round", "The Round, North", 1, 0.0, 8.0, arc(R_IN, R_OUT, -67.4, 67.4), {"density": 10.0, "deep": 0.6})
	add.call("rou.e", "round", "The Round, East", 2, 0.0, 8.0, arc(R_IN, R_OUT, 67.6, 112.4), {"density": 10.0, "deep": 0.6})
	add.call("rou.w", "round", "The Round, West", 2, 0.0, 8.0, arc(R_IN, R_OUT, 247.6, 292.4), {"density": 10.0, "deep": 0.6})
	add.call("rou.s", "round", "The Round, South", 3, 0.0, 8.0, arc(R_IN, R_OUT, 112.6, 247.4), {"density": 10.0, "deep": 0.6})
	add.call("rou.se", "round", "The Stair to the Upper Round, East", 3, 0.0, 13.6, ngon(16, 2.5, 0.0, pol(28.4, 113.5)), {"density": 60.0})
	add.call("rou.sw", "round", "The Stair to the Upper Round, West", 3, 0.0, 13.6, ngon(16, 2.5, 0.0, pol(28.4, 246.5)), {"density": 60.0})
	# ---- north-east: the Table
	add.call("tab.way", "table", "The Way to the Table", 1, 0.0, 4.6, slant(Vector2(17.9, 74.1) - Vector2(52, 66), Vector2(21.8, 70.2) - Vector2(52, 66), 1.6), {"density": 8.0, "deep": [0.4, 0.0, 0.4, 0.0]})
	add.call("tab.lavabo", "table", "The Washing Place", 1, 0.0, 9.0, ngon(8, 5.7, 22.5, Vector2(-26, 0)), {"density": 6.0})
	add.call("tab.hall", "table", "The Refectory", 1, 0.0, 15.0, rect(-18, -12, 18, 12), {"density": 2.4, "deep": 0.8})
	add.call("kit.hatch", "kitchen", "The Hatch", 2, 0.0, 4.4, rect(-12, -8, -9.9, 8), {"density": 5.0})
	add.call("kit.round", "kitchen", "The Eight Fires", 2, 0.0, 15.0, ngon(24, 8.4), {"density": 8.0, "deep": 0.6})
	add.call("kit.bake", "kitchen", "The Bakery", 2, 0.0, 4.0, rect(-9, 10.4, 7.6, 16.4), {"density": 8.0})
	add.call("kit.scull", "kitchen", "The Scullery and Larder", 2, 0.0, 4.4, rect(-8.2, -22, 7.6, -10.4), {"density": 10.0})
	# ---- east: the Sleeping House
	add.call("cel.lobby", "cells", "The Clapper", 2, 0.0, 4.6, rect(-35, -4, -31, 4), {"density": 10.0})
	add.call("cel.court", "cells", "The Sleeping House", 2, 0.0, 12.0, rect(-30, -3.6, 30, 3.6), {"density": 8.0, "deep": [4.7, 0.5, 4.7, 0.5]})
	for q: Array in CELLS:
		var x0: float = -28.8 + 3.2 * float(q[2])
		var z0: float = -8.2 if q[1] == "n" else 4.1
		add.call(q[0], "cells", q[3], 2, 0.0, 2.6, rect(x0 + 0.15, z0, x0 + 3.05, z0 + 4.1), {"density": 11.0, "deep": 0.1})
	add.call("cel.cross", "cells", "The Warm Passage", 2, 0.0, 3.0, rect(-1.4, 4.4, 0.6, 21.4), {"density": 12.0, "deep": 0.3})
	add.call("cel.sick", "cells", "The Infirmary", 2, 0.0, 4.6, rect(-30, 10.6, -2.2, 21.4), {"density": 12.0})
	add.call("cel.bath", "cells", "The Baths", 2, 0.0, 5.6, rect(1.4, 10.6, 29, 21.4), {"density": 6.0})
	# ---- south-east: the Restoration Halls
	add.call("res.way", "restore", "The Way to the Restoration Halls", 3, 0.0, 4.6, slant(Vector2(17.9, 109.9) - Vector2(60, 132), Vector2(28.6, 120.6) - Vector2(60, 132), 1.6), {"density": 12.0, "deep": [0.4, 0.0, 0.4, 0.0]})
	add.call("res.lens", "restore", "Instruments and Lenses", 3, 0.0, 9.0, rect(-30, -16.4, 0, 1), {"density": 9.0})
	add.call("res.fire", "restore", "The Stove, and the Seal Makers", 3, 0.0, 7.0, rect(1.6, -16.4, 30, 1), {"density": 10.0})
	add.call("res.books", "restore", "Menders of Books", 3, 0.0, 5.4, rect(-30, 2.6, 0, 17), {"density": 9.0})
	add.call("res.cold", "restore", "The Cold Room", 3, 0.0, 3.8, rect(1.6, 2.6, 13, 17), {"density": 40.0})
	add.call("res.tea", "restore", "The Workshops' Table", 3, 0.0, 4.4, rect(14.6, 2.6, 30, 17), {"density": 4.0})
	# ---- south: the Red Palace, its first floor and its stair
	add.call("red.hall", "red", "The Red Vestibule", 4, 0.0, 8.2, rect(-12, 0.4, 12, 13), {"density": 20.0})
	add.call("red.lost", "red", "The Lost House", 4, 0.0, 8.2, rect(-12, 14.6, 12, 32), {"density": 30.0})
	add.call("red.stair", "red", "The Red Stair", 4, 0.0, 45.0, rect(13.5, 0.4, 20.5, 12.4), {"density": 60.0, "deep": 0.6})
	# ---- south-west: the Catalogue
	add.call("cat.way", "catalogue", "The Way to the Catalogue", 3, 0.0, 4.6, slant(Vector2(-17.9, 109.9) - Vector2(-46, 132), Vector2(-28.6, 120.6) - Vector2(-46, 132), 1.6), {"density": 12.0, "deep": [0.4, 0.0, 0.4, 0.0]})
	add.call("cat.hall", "catalogue", "The Catalogue", 3, 0.0, 14.0, rect(-16, -16.4, 16, 17), {"density": 12.0})
	add.call("cat.reading", "catalogue", "The Long Reading Hall", 3, 0.0, 12.0, rect(-44, -16.4, -17.6, 17), {"density": 6.0})
	add.call("cat.keep", "catalogue", "The Keepers' Door", 3, 0.0, 3.4, rect(17.6, -7.4, 29, -1), {"density": 15.0})
	add.call("cat.steps", "catalogue", "The Way Down to the Stacks", 3, -9.0, 8.8, slant(Vector2(-17.6, 124.2) - Vector2(-46, 132), Vector2(-6.95, 108.3) - Vector2(-46, 132), 1.2), {"density": 40.0, "deep": [0.4, 0.0, 0.4, 0.0]})
	# ---- west: the School
	add.call("sch.lobby", "school", "Wet Feet", 2, 0.0, 4.6, rect(30, -8, 34, 0), {"density": 10.0})
	add.call("sch.board", "school", "The Long Board", 2, 0.0, 4.6, rect(-16, -6, 29, -2), {"density": 10.0})
	add.call("sch.l1", "school", "First Forms", 2, 0.0, 5.4, rect(16.4, -17, 29, -7.2), {"density": 3.0})
	add.call("sch.l2", "school", "Evidence", 2, 0.0, 5.4, rect(2.6, -17, 15.2, -7.2), {"density": 3.0})
	add.call("sch.mess", "school", "The Small Hall", 2, 0.0, 5.4, rect(-16, -17, 1.4, -7.2), {"density": 2.1})
	add.call("sch.study", "school", "The Study Rooms", 2, 0.0, 5.4, rect(8, -0.8, 29, 16), {"density": 6.0})
	add.call("sch.slow", "school", "The Room of Slow Water", 2, 0.0, 7.6, rect(-6, -0.8, 6.8, 16), {"density": 10.0})
	add.call("sch.master", "school", "The Master of Novices", 2, 0.0, 4.0, rect(-16, -0.8, -7.2, 16), {"density": 30.0})
	add.call("sch.forms", "school", "The Hall of Forms", 2, 0.0, 7.8, rect(-30, -17, -17.2, 16), {"density": 3.0})
	# ---- north-west: the Garden of Days, and the Floor
	add.call("gar.way", "garden", "The Way to the Garden", 1, 0.0, 4.6, slant(Vector2(-17.9, 74.1) - Vector2(-46, 64), Vector2(-28.2, 63.8) - Vector2(-46, 64), 1.6), {"density": 12.0, "deep": [0.4, 0.0, 0.4, 0.0]})
	add.call("gar.days", "garden", "The Garden of Days", 1, 0.0, 40.0, rect(-16, -12, 16, 12), {"open": true, "density": 20.0})
	add.call("doj.arms", "dojo", "The Arms Wall", 2, 0.0, 4.6, rect(10.4, -13, 14, 9), {"density": 10.0})
	add.call("doj.floor", "dojo", "The Floor", 2, 0.0, 10.0, rect(-8.4, -13, 9.4, 9), {"density": 8.0})
	add.call("doj.masters", "dojo", "The Masters of Arms", 3, 0.0, 4.2, rect(-12, 10.2, -1.6, 17), {"density": 10.0})
	add.call("doj.bones", "dojo", "The Bonesetter", 2, 0.0, 4.2, rect(-0.4, 10.2, 14, 17), {"density": 12.0})
	# ---- over the School: Stillness
	add.call("sti.lobby", "stillness", "Shoes", 3, 0.0, 3.6, rect(16.6, -2, 20.6, 6), {"density": 10.0})
	add.call("sti.hall", "stillness", "The Hall of Stillness", 3, 0.0, 7.4, rect(0, -8, 15.6, 12), {"density": 4.0})
	add.call("sti.garden", "stillness", "The Garden of Held Water", 3, 0.0, 30.0, rect(-30, -10, -1.4, 10), {"open": true, "density": 40.0})
	add.call("sti.masters", "stillness", "The Masters' Cells", 4, 0.0, 3.4, rect(-44, -10, -31.4, 10), {"density": 25.0})
	# ---- the Red Palace, going up: the Chronicle, the Treasury, the Council
	add.call("chr.hall", "chronicle", "The Chronicle Hall", 4, 0.0, 8.2, rect(-12, -15.6, 12, 16), {"density": 12.0})
	add.call("chr.clerks", "chronicle", "The Chroniclers", 4, 0.0, 5.0, rect(-29.4, -15.6, -13.5, -2), {"density": 10.0})
	add.call("chr.treasury", "chronicle", "The Treasury of Offerings", 4, 0.0, 8.2, rect(13.5, -2, 29.4, 16), {"density": 40.0})
	add.call("chr.council", "chronicle", "The Council of Eleven", 4, 9.0, 8.2, rect(-12, -15.6, 12, 10), {"density": 20.0})
	# ---- the elders' corridor, and what is behind the fifth door
	add.call("sil.corridor", "silence", "Five Doors", 4, 0.0, 3.4, rect(-22.4, -6.2, -19.8, 12), {"density": 12.0, "deep": 0.4})
	for k in 4:
		add.call("sil.e%d" % (k + 1), "silence", ["The Elder of the North Desk", "The Elder Who Was a Thief", "The Elder of Weights", "The Eldest but One"][k], 4, 0.0, 3.4, rect(-19, -6.2 + 3.8 * k, -6.6, -2.8 + 3.8 * k), {"density": 30.0, "deep": 0.2})
	add.call("sil.brother", "silence", "Brother Silence", 4, 0.0, 3.4, rect(-19, 9, -6.6, 12), {"density": 30.0, "deep": 0.2})
	add.call("sil.radio", "silence", "The Radio Room", 4, 0.0, 4.2, rect(-4.4, -3.4, 9, 12), {"density": 12.0})
	add.call("sil.map", "silence", "The Map Room", 4, 0.0, 7.0, rect(10.4, -3.4, 30, 12), {"density": 15.0})
	add.call("sil.draw", "silence", "The Map Makers", 4, 0.0, 4.6, rect(31.4, -3.4, 44, 12), {"density": 15.0})
	add.call("sil.wardrobe", "silence", "The Wardrobe", 4, -5.0, 4.2, rect(-4.4, -3.4, 9, 12), {"density": 20.0})
	add.call("sil.spiral", "silence", "The Way Out", 4, -18.0, 17.0, ngon(16, 1.6, 0.0, Vector2(0, 15.4)), {"density": 60.0, "deep": 0.3})
	# ---- the Abbot
	add.call("abb.ante", "abbot", "The Antechamber", 4, 0.0, 4.6, rect(2.6, -15.6, 12, -3.4), {"density": 15.0})
	add.call("abb.study", "abbot", "The Abbot's Study", 4, 0.0, 6.0, rect(-12, -15.6, 1.4, -3.4), {"density": 40.0})
	add.call("abb.bed", "abbot", "The Abbot's Bedchamber", 4, 0.0, 4.2, rect(-12, -2, -1.4, 8), {"density": 60.0})
	add.call("abb.blue", "abbot", "One Breath", 4, 0.0, 4.2, rect(-0.2, -2, 12, 8), {"density": 60.0})
	add.call("abb.pantry", "abbot", "The Attendant", 4, 0.0, 3.4, rect(-12, 9.4, 12, 16), {"density": 30.0})
	add.call("abb.balcony", "abbot", "The Balcony", 4, 0.0, 30.0, rect(-6, -19.6, 6, -17), {"open": true, "density": 20.0})
	# ---- the Hours
	add.call("hou.hall", "hours", "The Hall of Hours", 4, 0.0, 9.0, rect(-12, -15.6, 12, 6), {"density": 20.0})
	add.call("hou.obs", "hours", "The Observatory", 4, 0.0, 8.0, ngon(24, 4.4, 0.0, Vector2(0, 12.4)), {"density": 20.0})
	add.call("hou.walk", "hours", "The Roof, East", 4, 0.0, 40.0, rect(21.6, -16, 30, 16), {"open": true, "density": 60.0})
	add.call("hou.west", "hours", "The Roof, West", 4, 0.0, 40.0, rect(-30, -16, -13.5, -1), {"open": true, "density": 60.0})
	add.call("hou.bridge", "hours", "The Bridge to the Watch", 4, 0.0, 40.0, rect(30, 7, 33.2, 9), {"open": true, "density": 20.0})
	add.call("hou.watch", "hours", "The Eastern Watch", 4, 0.0, 18.0, ngon(8, 4.4, 22.5, Vector2(38, 8)), {"density": 12.0, "deep": 0.3})
	# ---- down: the stacks, ring under ring
	add.call("sta.one", "stacks", "Stack I: the Peoples", 3, 0.0, 8.0, ring(R_SK0, R_SK1), {"density": 25.0, "deep": 0.6})
	add.call("sta.two", "stacks", "Stack II: the Ancients", 3, -9.0, 8.0, ring(R_SK0, R_SK1), {"density": 25.0, "deep": 0.6})
	add.call("dee.three", "deep", "Stack III: the Order's Own", 4, 0.0, 8.0, ring(R_SK0, R_SK1), {"density": 40.0, "deep": 0.6})
	add.call("dee.four", "deep", "Stack IV: the Strange", 5, -9.0, 7.0, ring(R_SK0, R_SK1), {"density": 60.0, "deep": 0.6})
	# ---- the Neck: the two stairs, in the lengths that are locked apart
	add.call("nec.top", "neck", "Under the Floor", 5, 0.2, 8.6, ring(R_ST0, R_ST1), {"density": 60.0, "deep": 0.3})
	add.call("nec.a", "neck", "The Neck, First Turn", 3, -8.8, 8.8, ring(R_ST0, R_ST1), {"density": 60.0, "deep": 0.3})
	add.call("nec.b", "neck", "The Neck, Third Turn", 4, -17.8, 8.8, ring(R_ST0, R_ST1), {"density": 60.0, "deep": 0.3})
	add.call("nec.c", "neck", "The Neck, Fifth Turn", 5, -26.8, 8.8, ring(R_ST0, R_ST1), {"density": 60.0, "deep": 0.3})
	add.call("nec.d", "neck", "The Neck, below the Stacks", 5, -44.8, 17.8, ring(R_ST0, R_ST1), {"density": 60.0, "deep": 0.3})
	add.call("nec.e", "neck", "The Long Stair", 5, -60.0, 15.0, ring(R_ST0, R_ST1), {"density": 60.0, "deep": 0.3})
	# ---- the Keepers' Round: again a wheel of eight
	add.call("kee.gate", "keepers", "The Warden's Gate", 5, 9.0, 5.4, ring(R_SK0, 11.0), {"density": 20.0, "deep": 0.6})
	add.call("kee.round", "keepers", "The Keepers' Round", 5, 0.0, 5.0, ring(R_SK0, 9.0), {"density": 20.0, "deep": 0.5})
	for k in 8:
		var q: Array = [["kee.weigh", "The Weigh-House", 6.6], ["kee.table", "The Keepers' Table", 4.4], ["kee.open", "The Open Vault", 6.0], ["kee.unmake", "The Unmaking Room", 5.0], ["kee.oath", "The Oath Room", 7.4],
			["kee.sealed", "The Sealed Library", 5.4], ["kee.cistern", "The Cistern", 6.0], ["kee.quiet", "The Quiet Cells", 4.0]][k]
		add.call(q[0], "keepers", q[1], 5, 0.0, q[2], arc(10.2, 22.0, 45.0 * k - 19.0, 45.0 * k + 19.0), {"density": 25.0, "deep": 0.6})
	# ---- the lower glass
	add.call("gla.cavern", "glass", "The Lower Glass", 5, 0.0, 33.0, ngon(48, R_CAV), {"density": 200.0, "deep": 0.5})
	for k in 8:
		var a := 45.0 * k
		add.call("gla.n%d" % k, "glass", str(EIGHT[k][2]), 5, 0.0, 14.0, slant(pol(27.4, a), pol(35.4, a), 4.0), {"density": 200.0, "deep": 0.4, "state": "open" if k == 0 else "sealed"})
	# ---- the undercroft
	add.call("tit.barn", "tithe", "The Tithe Barn", 2, 0.0, 13.0, rect(-20.6, -14, 24, 14), {"density": 60.0})
	add.call("tit.scales", "tithe", "The Weighing Floor", 0, 0.0, 6.0, rect(25.6, -14, 40, 2), {"density": 15.0})
	add.call("tit.clerk", "tithe", "The Clerk of the Tithe", 2, 0.0, 3.4, rect(25.6, 3.6, 31.6, 10), {"density": 10.0})
	add.call("pre.hall", "press", "The Printing Hall", 2, 0.0, 13.0, rect(-24, -14, 20.6, 14), {"density": 15.0})
	add.call("pre.smith", "press", "The Smiths", 0, 0.0, 7.0, rect(-40, -14, -25.6, 2), {"density": 15.0})
	add.call("pre.wood", "press", "The Carpenters", 2, 0.0, 5.0, rect(-40, 3.6, -25.6, 14), {"density": 15.0})
	add.call("han.hall", "hands", "The Hands", 2, 0.0, 5.4, rect(-12, -14, 12, 14), {"density": 3.0})
	add.call("han.stair", "hands", "The Servants' Stair, Front", 2, 0.0, 34.0, rect(-15.8, -9, -13.0, -1.6), {"density": 60.0})
	add.call("han.low", "hands", "The Way under the Welcome", 2, 0.0, 3.0, rect(71, 3.4, 73.8, 17.4), {"density": 30.0})
	add.call("han.hoist", "hands", "The Servants' Stair and the Hoist", 2, 0.0, 44.0, rect(69.4, 18.6, 73.8, 25.2), {"density": 60.0})
	# ---- the Run: the house from behind
	add.call("run.east", "run", "The Run", 2, 0.0, 3.0, rect(-0.6, -55, 1.6, 58.2), {"density": 40.0})
	add.call("run.lamp", "run", "The Lamp Room", 2, 0.0, 4.0, rect(3.2, -14, 10, -2), {"density": 12.0})
	add.call("run.south", "run", "The Run, Behind", 2, 0.0, 3.0, rect(-116, 56, -1.6, 58.2), {"density": 40.0})
	add.call("run.laundry", "run", "The Laundry", 2, 0.0, 5.4, rect(-68, 59.6, -36, 70), {"density": 14.0})
	add.call("run.dry", "run", "The Drying Ground", 2, 0.0, 40.0, rect(-68, 71, -18, 90), {"open": true, "density": 60.0})
	add.call("run.link", "run", "The Way to the Red Pantry", 2, 0.0, 3.0, rect(-112.2, 47.4, -109.8, 55), {"density": 30.0})
	add.call("run.red", "run", "The Red Pantry and its Stair", 4, 0.0, 45.0, rect(-114.5, 34, -107.5, 46), {"density": 60.0, "deep": 0.5})
	return R


## the cells that are furnished: [id, side, which of the eighteen, whose]
const CELLS := [["cel.c1", "n", 1, "A Novice, Eleven Days"], ["cel.c2", "n", 7, "The One Who Counts"], ["cel.c3", "n", 13, "The Snorer"], ["cel.c4", "s", 3, "Two Beds"], ["cel.c5", "s", 13, "Gone to Voth"], ["cel.c6", "s", 16, "The Oldest Monk"]]


# ------------------------------------------------------------------ the ways between them
## {a, b, kind (door|open|stair|lift|trap|screen), at: [x, y, z] the middle of its foot in the world, w, h, gate: the threshold it is, if it leads into a ring of
## more trust (PLAN.md section 2), who: "house" for a servants' way, one: from a to b only}
const LINKS := [
	{"a": "fro.road", "b": "fro.gate", "kind": "open", "at": [0, -7.5, -200], "w": 8.0, "h": 9.0},
	{"a": "fro.road", "b": "fro.valley", "kind": "stair", "at": [-8.94, -7.5, -266.3], "w": 3.0, "h": 9.0, "span": 17.0},
	{"a": "fro.gate", "b": "fro.avenue", "kind": "open", "at": [0, -7.5, -176], "w": 8.0, "h": 9.0},
	{"a": "fro.avenue", "b": "fro.foot", "kind": "open", "at": [9.9, 0, -30], "w": 16.0, "h": 9.0},      # (to either side of the water)
	{"a": "fro.avenue", "b": "fro.foot", "kind": "open", "at": [-9.9, 0, -30], "w": 16.0, "h": 9.0},
	{"a": "fro.foot", "b": "fro.drill", "kind": "open", "at": [-66, 0, -30], "w": 12.0, "h": 9.0},
	{"a": "fro.foot", "b": "fro.stair", "kind": "open", "at": [0, 1.2, -14], "w": 8.0, "h": 9.0},
	{"a": "fro.stair", "b": "fro.terrace", "kind": "stair", "at": [0, 31, 1], "w": 5.4, "h": 9.0},
	{"a": "fro.terrace", "b": "ask.way", "kind": "door", "at": [0, 31, 13.4], "w": 3.0, "h": 3.6, "gate": "the Asking"},
	{"a": "ask.way", "b": "ask.porter", "kind": "door", "at": [3.0, 31, 20], "w": 1.2, "h": 2.3, "gate": "the porter's own door"},
	{"a": "ask.way", "b": "ask.arms", "kind": "open", "at": [-3.0, 31, 20], "w": 1.4, "h": 2.4},
	{"a": "ask.way", "b": "ask.brooms", "kind": "door", "at": [-2.8, 31, 25.4], "w": 0.95, "h": 2.1},
	{"a": "ask.brooms", "b": "han.stair", "kind": "door", "at": [-14.4, 31, 24.6], "w": 0.95, "h": 2.1, "who": "house", "gate": "behind the brooms"},
	{"a": "ask.way", "b": "hal.forty", "kind": "open", "at": [0, 31, 26.5], "w": 4.4, "h": 4.2},
	{"a": "hal.forty", "b": "hal.stair", "kind": "open", "at": [0, 35.2, 57.5], "w": 10.0, "h": 11.0},
	{"a": "hal.stair", "b": "rou.n", "kind": "open", "at": [0, 40, 67.7], "w": 6.0, "h": 6.0},
	{"a": "hal.forty", "b": "deb.lobby", "kind": "door", "at": [-26.6, 31, 39], "w": 2.6, "h": 3.3},
	{"a": "deb.lobby", "b": "deb.court", "kind": "door", "at": [-29.5, 31, 39], "w": 2.6, "h": 3.3},
	{"a": "deb.court", "b": "deb.gallery", "kind": "stair", "at": [-46, 36.4, 31], "w": 1.4, "h": 3.0},
	{"a": "hal.forty", "b": "rea.cloaks", "kind": "door", "at": [-26.6, 31, 45], "w": 2.6, "h": 3.3},
	{"a": "rea.cloaks", "b": "rea.hall", "kind": "door", "at": [-34, 31, 51], "w": 2.4, "h": 3.2},
	{"a": "rea.hall", "b": "rea.answers", "kind": "open", "at": [-63, 31, 64], "w": 2.0, "h": 3.0},
	{"a": "hal.forty", "b": "wel.lobby", "kind": "door", "at": [26.6, 31, 39], "w": 2.6, "h": 3.3},
	{"a": "wel.lobby", "b": "wel.hall", "kind": "door", "at": [29.5, 31, 39], "w": 2.6, "h": 3.3},
	{"a": "wel.hall", "b": "wel.gifts", "kind": "open", "at": [58.6, 31, 31], "w": 2.4, "h": 3.4},
	{"a": "wel.gifts", "b": "wel.moss", "kind": "door", "at": [64.4, 31, 35.5], "w": 1.8, "h": 2.6},
	{"a": "wel.moss", "b": "wel.g1", "kind": "door", "at": [67.1, 31, 27.4], "w": 1.0, "h": 2.2},
	{"a": "wel.moss", "b": "wel.g2", "kind": "door", "at": [72.0, 31, 27.4], "w": 1.0, "h": 2.2},
	{"a": "wel.moss", "b": "wel.g3", "kind": "door", "at": [76.9, 31, 27.4], "w": 1.0, "h": 2.2},
	{"a": "wel.moss", "b": "wel.g4", "kind": "door", "at": [79.6, 31, 28.2], "w": 1.0, "h": 2.2},
	{"a": "wel.moss", "b": "wel.g5", "kind": "door", "at": [79.6, 31, 31.4], "w": 1.0, "h": 2.2},
	{"a": "wel.moss", "b": "wel.g6", "kind": "door", "at": [79.6, 31, 39.4], "w": 1.0, "h": 2.2},
	{"a": "wel.moss", "b": "wel.bath", "kind": "door", "at": [77.6, 31, 43.7], "w": 1.0, "h": 2.2},
	{"a": "hal.forty", "b": "tes.wait", "kind": "door", "at": [26.6, 31, 45], "w": 2.6, "h": 3.3},
	{"a": "tes.wait", "b": "tes.hall", "kind": "door", "at": [34, 31, 51], "w": 1.8, "h": 2.6},
	{"a": "tes.hall", "b": "tes.secretary", "kind": "door", "at": [59, 31, 60], "w": 1.2, "h": 2.4, "gate": "the Secretary's clerk"},
	{"a": "hal.forty", "b": "cha.founders", "kind": "open", "at": [-13, 31, 58], "w": 2.4, "h": 3.6},
	{"a": "hal.forty", "b": "cha.lamps", "kind": "open", "at": [13, 31, 58], "w": 2.4, "h": 3.6},
	{"a": "cha.founders", "b": "cha.low", "kind": "open", "at": [-6.6, 31, 70.4], "w": 1.8, "h": 2.5},
	{"a": "cha.low", "b": "cha.lamps", "kind": "open", "at": [6.6, 31, 70.4], "w": 1.8, "h": 2.5},
	# the wheel
	{"a": "rou.n", "b": "ass.hall", "kind": "open", "at": [0, 40, 74.1], "w": 3.6, "h": 5.4},
	{"a": "rou.n", "b": "rou.e", "kind": "open", "at": [19.6, 40, 83.9], "w": 4.4, "h": 6.0, "gate": "the first rope, east"},
	{"a": "rou.n", "b": "rou.w", "kind": "open", "at": [-19.6, 40, 83.9], "w": 4.4, "h": 6.0, "gate": "the first rope, west"},
	{"a": "rou.e", "b": "rou.s", "kind": "open", "at": [19.6, 40, 100.1], "w": 4.4, "h": 6.0, "gate": "the second rope, east"},
	{"a": "rou.w", "b": "rou.s", "kind": "open", "at": [-19.6, 40, 100.1], "w": 4.4, "h": 6.0, "gate": "the second rope, west"},
	{"a": "rou.e", "b": "ass.hall", "kind": "open", "at": [17.9, 40, 92], "w": 2.4, "h": 4.4, "gate": "the usher at the east door"},
	{"a": "rou.w", "b": "ass.hall", "kind": "open", "at": [-17.9, 40, 92], "w": 2.4, "h": 4.4, "gate": "the usher at the west door"},
	{"a": "rou.s", "b": "ass.hall", "kind": "open", "at": [0, 40, 109.9], "w": 2.4, "h": 4.4, "gate": "the Abbot's way in"},
	{"a": "rou.s", "b": "rou.se", "kind": "door", "at": [22.6, 40, 102.1], "w": 1.1, "h": 2.3},
	{"a": "rou.s", "b": "rou.sw", "kind": "door", "at": [-22.6, 40, 102.1], "w": 1.1, "h": 2.3},
	{"a": "rou.se", "b": "ass.gallery", "kind": "door", "at": [22.6, 49, 102.1], "w": 1.1, "h": 2.3},
	{"a": "rou.sw", "b": "ass.gallery", "kind": "door", "at": [-22.6, 49, 102.1], "w": 1.1, "h": 2.3},
	{"a": "ass.gallery", "b": "ass.attic", "kind": "stair", "at": [2.97, 49, 114.86], "y2": 54.9, "w": 1.1, "h": 2.4, "gate": "the crown's stair"},
	{"a": "ass.attic", "b": "ass.crown", "kind": "stair", "at": [0, 54.9, 111.5], "y2": 66.6, "w": 0.95, "h": 2.2, "span": 16.0},
	{"a": "ass.gallery", "b": "fro.roof", "kind": "door", "at": [0, 49, 66.9], "w": 2.0, "h": 2.8},
	{"a": "nec.top", "b": "ass.hall", "kind": "trap", "at": [0, 40, 89.1], "w": 1.2, "h": 2.2, "gate": "the trap in the floor"},
	{"a": "rou.n", "b": "tab.way", "kind": "open", "at": [17.4, 40, 74.6], "w": 3.0, "h": 4.2},
	{"a": "tab.way", "b": "tab.lavabo", "kind": "open", "at": [22.0, 40, 70.0], "w": 2.8, "h": 4.0},
	{"a": "tab.lavabo", "b": "tab.hall", "kind": "door", "at": [32.6, 40, 66], "w": 2.8, "h": 4.0},
	{"a": "tab.hall", "b": "kit.hatch", "kind": "door", "at": [70.5, 40, 60], "w": 1.4, "h": 2.5, "gate": "the kitchen's side of the hatch"},
	{"a": "kit.hatch", "b": "kit.round", "kind": "open", "at": [74.0, 40, 66], "w": 2.4, "h": 2.8},
	{"a": "kit.round", "b": "kit.bake", "kind": "open", "at": [83, 40, 75.4], "w": 1.6, "h": 2.5},
	{"a": "kit.round", "b": "kit.scull", "kind": "open", "at": [83, 40, 56.6], "w": 1.8, "h": 2.5},
	{"a": "rou.e", "b": "cel.lobby", "kind": "door", "at": [25.3, 40, 92], "w": 3.0, "h": 3.8},
	{"a": "cel.lobby", "b": "cel.court", "kind": "open", "at": [30.5, 40, 92], "w": 2.8, "h": 3.4},
	{"a": "cel.court", "b": "cel.c1", "kind": "door", "at": [37.0, 40, 88.1], "w": 0.95, "h": 2.1},
	{"a": "cel.court", "b": "cel.c2", "kind": "door", "at": [56.2, 40, 88.1], "w": 0.95, "h": 2.1},
	{"a": "cel.court", "b": "cel.c3", "kind": "door", "at": [75.4, 40, 88.1], "w": 0.95, "h": 2.1},
	{"a": "cel.court", "b": "cel.c4", "kind": "door", "at": [43.4, 40, 95.9], "w": 0.95, "h": 2.1},
	{"a": "cel.court", "b": "cel.c5", "kind": "door", "at": [75.4, 40, 95.9], "w": 0.95, "h": 2.1},
	{"a": "cel.court", "b": "cel.c6", "kind": "door", "at": [85.0, 40, 95.9], "w": 0.95, "h": 2.1},
	{"a": "cel.court", "b": "cel.cross", "kind": "open", "at": [60.6, 40, 96.0], "w": 1.8, "h": 2.6},
	{"a": "cel.cross", "b": "cel.sick", "kind": "door", "at": [59.2, 40, 106], "w": 1.1, "h": 2.3},
	{"a": "cel.cross", "b": "cel.bath", "kind": "door", "at": [62.0, 40, 109], "w": 1.1, "h": 2.3},
	{"a": "rou.s", "b": "res.way", "kind": "open", "at": [17.4, 40, 109.4], "w": 3.0, "h": 4.2},
	{"a": "res.way", "b": "res.lens", "kind": "door", "at": [29.4, 40, 121.4], "w": 2.4, "h": 3.4},
	{"a": "res.lens", "b": "res.fire", "kind": "open", "at": [60.8, 40, 124], "w": 2.6, "h": 3.4},
	{"a": "res.lens", "b": "res.books", "kind": "open", "at": [45, 40, 133.8], "w": 2.4, "h": 3.2},
	{"a": "res.fire", "b": "res.cold", "kind": "door", "at": [67, 40, 133.8], "w": 1.2, "h": 2.3},
	{"a": "res.fire", "b": "res.tea", "kind": "open", "at": [82, 40, 133.8], "w": 1.8, "h": 2.6},
	{"a": "rou.s", "b": "cat.way", "kind": "open", "at": [-17.4, 40, 109.4], "w": 3.0, "h": 4.2},
	{"a": "cat.way", "b": "cat.hall", "kind": "door", "at": [-29.4, 40, 121.4], "w": 2.4, "h": 3.4},
	{"a": "cat.hall", "b": "cat.reading", "kind": "open", "at": [-62.8, 40, 132], "w": 4.0, "h": 6.0},
	{"a": "cat.hall", "b": "cat.keep", "kind": "door", "at": [-29.2, 40, 128], "w": 1.1, "h": 2.3, "gate": "the Keepers' Door"},
	{"a": "cat.keep", "b": "cat.steps", "kind": "stair", "at": [-17.8, 40, 124.4], "w": 2.0, "h": 2.5},
	{"a": "cat.steps", "b": "sta.one", "kind": "door", "at": [-6.6, 31, 107.7], "w": 1.6, "h": 2.4},
	{"a": "rou.w", "b": "sch.lobby", "kind": "door", "at": [-25.3, 40, 92], "w": 3.0, "h": 3.8},
	{"a": "sch.lobby", "b": "sch.board", "kind": "open", "at": [-30.5, 40, 92], "w": 2.8, "h": 3.4},
	{"a": "sch.board", "b": "sch.l1", "kind": "door", "at": [-37.3, 40, 89.4], "w": 1.4, "h": 2.4},
	{"a": "sch.board", "b": "sch.l2", "kind": "door", "at": [-51.1, 40, 89.4], "w": 1.4, "h": 2.4},
	{"a": "sch.board", "b": "sch.mess", "kind": "door", "at": [-67, 40, 89.4], "w": 1.8, "h": 2.6},
	{"a": "sch.board", "b": "sch.study", "kind": "door", "at": [-41, 40, 94.6], "w": 1.4, "h": 2.4},
	{"a": "sch.board", "b": "sch.slow", "kind": "door", "at": [-59.6, 40, 94.6], "w": 1.2, "h": 2.3},
	{"a": "sch.board", "b": "sch.master", "kind": "door", "at": [-71.6, 40, 94.6], "w": 1.1, "h": 2.3},
	{"a": "sch.board", "b": "sch.forms", "kind": "door", "at": [-76.6, 40, 92], "w": 2.0, "h": 3.0},
	{"a": "rou.n", "b": "gar.way", "kind": "open", "at": [-17.4, 40, 74.6], "w": 3.0, "h": 4.2},
	{"a": "gar.way", "b": "gar.days", "kind": "open", "at": [-29.2, 40, 62.8], "w": 3.0, "h": 4.0},
	{"a": "gar.days", "b": "doj.arms", "kind": "door", "at": [-63, 40, 64], "w": 1.6, "h": 2.5, "gate": "the Arms Wall's step"},
	{"a": "doj.arms", "b": "doj.floor", "kind": "open", "at": [-68.1, 40, 58], "w": 2.4, "h": 3.0},
	{"a": "doj.floor", "b": "doj.masters", "kind": "door", "at": [-83, 40, 69.6], "w": 1.2, "h": 2.3, "gate": "the masters"},
	{"a": "doj.floor", "b": "doj.bones", "kind": "door", "at": [-73, 40, 69.6], "w": 1.2, "h": 2.3},
	{"a": "doj.masters", "b": "clo.stair", "kind": "door", "at": [-88.7, 40, 69.8], "w": 1.0, "h": 2.2, "gate": "the masters' own door"},
	{"a": "clo.stair", "b": "clo.hall", "kind": "door", "at": [-86.9, 31, 36], "w": 1.0, "h": 2.2},
	{"a": "clo.hall", "b": "clo.garden", "kind": "open", "at": [-77, 31, 32.5], "w": 3.0, "h": 2.8},
	{"a": "clo.hall", "b": "clo.r1", "kind": "door", "at": [-84.5, 31, 38.8], "w": 0.95, "h": 2.1},
	{"a": "clo.hall", "b": "clo.r2", "kind": "door", "at": [-80.4, 31, 38.8], "w": 0.95, "h": 2.1},
	{"a": "clo.hall", "b": "clo.r3", "kind": "door", "at": [-76.3, 31, 38.8], "w": 0.95, "h": 2.1},
	{"a": "clo.hall", "b": "clo.r4", "kind": "door", "at": [-72.2, 31, 38.8], "w": 0.95, "h": 2.1},
	{"a": "clo.hall", "b": "clo.r5", "kind": "door", "at": [-68.1, 31, 38.8], "w": 0.95, "h": 2.1},
	# over the school
	{"a": "ass.gallery", "b": "sti.lobby", "kind": "door", "at": [-24.6, 49, 92], "w": 1.8, "h": 2.8},
	{"a": "sti.lobby", "b": "sti.hall", "kind": "open", "at": [-29.9, 49, 92], "w": 2.0, "h": 2.8},
	{"a": "sti.hall", "b": "sti.garden", "kind": "open", "at": [-46.7, 49, 91], "w": 6.0, "h": 3.4},
	{"a": "sti.garden", "b": "sti.masters", "kind": "door", "at": [-76.7, 49, 90], "w": 1.2, "h": 2.4, "gate": "the masters' step"},
	# the Red Palace
	{"a": "rou.s", "b": "red.hall", "kind": "door", "at": [0, 40, 117.5], "w": 3.0, "h": 4.4, "gate": "the Red Door"},
	{"a": "red.hall", "b": "red.lost", "kind": "open", "at": [0, 40, 131.8], "w": 3.0, "h": 4.6},
	{"a": "red.hall", "b": "red.stair", "kind": "open", "at": [12.8, 40, 124.4], "w": 2.0, "h": 3.2},
	{"a": "ass.gallery", "b": "chr.hall", "kind": "door", "at": [0, 49, 117.4], "w": 2.0, "h": 3.0, "gate": "the Chronicle's door"},
	{"a": "red.stair", "b": "chr.hall", "kind": "door", "at": [12.8, 49, 124.4], "w": 1.8, "h": 2.8},
	{"a": "red.stair", "b": "chr.treasury", "kind": "door", "at": [17, 49, 131.2], "w": 1.6, "h": 2.6},
	{"a": "chr.hall", "b": "chr.clerks", "kind": "open", "at": [-12.8, 49, 125], "w": 2.0, "h": 2.8},
	{"a": "red.stair", "b": "chr.council", "kind": "door", "at": [12.8, 58, 124.4], "w": 1.8, "h": 2.8},
	{"a": "red.stair", "b": "sil.corridor", "kind": "open", "at": [14.9, 58, 131.1], "w": 1.8, "h": 2.6},
	{"a": "sil.corridor", "b": "sil.e1", "kind": "door", "at": [16.6, 58, 133.5], "w": 0.95, "h": 2.1},
	{"a": "sil.corridor", "b": "sil.e2", "kind": "door", "at": [16.6, 58, 137.3], "w": 0.95, "h": 2.1},
	{"a": "sil.corridor", "b": "sil.e3", "kind": "door", "at": [16.6, 58, 141.1], "w": 0.95, "h": 2.1},
	{"a": "sil.corridor", "b": "sil.e4", "kind": "door", "at": [16.6, 58, 144.9], "w": 0.95, "h": 2.1},
	{"a": "sil.corridor", "b": "sil.brother", "kind": "door", "at": [16.6, 58, 148.5], "w": 0.95, "h": 2.1, "gate": "Brother Silence's door"},
	{"a": "sil.brother", "b": "sil.radio", "kind": "door", "at": [30.5, 58, 148.4], "w": 0.95, "h": 2.1},
	{"a": "sil.radio", "b": "sil.map", "kind": "open", "at": [45.7, 58, 142], "w": 2.2, "h": 2.8},
	{"a": "sil.map", "b": "sil.draw", "kind": "open", "at": [66.7, 58, 142], "w": 1.6, "h": 2.6},
	{"a": "sil.radio", "b": "sil.wardrobe", "kind": "stair", "at": [33, 58, 137], "y2": 53.0, "w": 1.0, "h": 2.2},
	{"a": "sil.wardrobe", "b": "sil.spiral", "kind": "door", "at": [36, 53, 150.9], "w": 0.95, "h": 2.1},
	{"a": "sil.spiral", "b": "run.south", "kind": "door", "at": [36, 40, 155.5], "w": 0.95, "h": 2.1, "gate": "a door with no handle", "from": "inside"},
	{"a": "red.stair", "b": "abb.ante", "kind": "door", "at": [12.8, 67, 124.4], "w": 1.4, "h": 2.6, "gate": "the bench"},
	{"a": "abb.ante", "b": "abb.study", "kind": "door", "at": [2.0, 67, 124.5], "w": 1.4, "h": 2.6},
	{"a": "abb.study", "b": "abb.balcony", "kind": "door", "at": [0, 67, 117.7], "w": 1.6, "h": 2.6},
	{"a": "abb.study", "b": "abb.bed", "kind": "door", "at": [-6, 67, 131.3], "w": 1.1, "h": 2.3},
	{"a": "abb.bed", "b": "abb.blue", "kind": "door", "at": [-0.8, 67, 137], "w": 1.0, "h": 2.2},
	{"a": "abb.bed", "b": "abb.pantry", "kind": "door", "at": [-6, 67, 142.7], "w": 0.95, "h": 2.1, "who": "house"},
	{"a": "red.stair", "b": "hou.hall", "kind": "door", "at": [12.8, 76, 124.4], "w": 1.6, "h": 2.6},
	{"a": "red.stair", "b": "hou.walk", "kind": "door", "at": [21.05, 76, 124.4], "w": 1.2, "h": 2.4},
	{"a": "hou.hall", "b": "hou.west", "kind": "door", "at": [-12.8, 76, 125], "w": 1.2, "h": 2.4},
	{"a": "hou.hall", "b": "hou.obs", "kind": "door", "at": [0, 76, 141.2], "w": 1.2, "h": 2.3},
	{"a": "hou.walk", "b": "hou.bridge", "kind": "open", "at": [30, 76, 142], "w": 1.6, "h": 2.4},
	{"a": "hou.bridge", "b": "hou.watch", "kind": "door", "at": [33.6, 76, 142], "w": 1.1, "h": 2.3},
	# down
	{"a": "sta.one", "b": "nec.a", "kind": "stair", "at": [0, 31, 87.15], "w": 1.5, "h": 2.5},
	{"a": "nec.a", "b": "sta.two", "kind": "door", "at": [0, 22, 96.85], "w": 1.5, "h": 2.5},
	{"a": "sta.one", "b": "nec.top", "kind": "stair", "at": [0, 31, 96.85], "w": 1.5, "h": 2.5, "gate": "the day's grille"},
	{"a": "nec.a", "b": "nec.b", "kind": "stair", "at": [0, 22, 87.15], "w": 1.5, "h": 2.5, "gate": "the elders' grille"},
	{"a": "nec.b", "b": "dee.three", "kind": "door", "at": [0, 13, 87.15], "w": 1.5, "h": 2.5},
	{"a": "nec.b", "b": "nec.c", "kind": "stair", "at": [0, 13, 96.85], "w": 1.5, "h": 2.5, "gate": "the keepers' grille"},
	{"a": "nec.c", "b": "dee.four", "kind": "door", "at": [0, 4, 96.85], "w": 1.5, "h": 2.5},
	{"a": "nec.c", "b": "nec.d", "kind": "stair", "at": [0, 4, 90.0], "w": 1.5, "h": 2.5},
	{"a": "nec.d", "b": "kee.gate", "kind": "door", "at": [0, -5, 87.15], "w": 1.5, "h": 2.5, "gate": "the Warden's Gate"},
	{"a": "nec.d", "b": "kee.round", "kind": "door", "at": [0, -14, 96.85], "w": 1.5, "h": 2.5},
	{"a": "nec.d", "b": "nec.e", "kind": "stair", "at": [0, -14, 90.0], "w": 1.5, "h": 2.5},
	{"a": "nec.e", "b": "gla.cavern", "kind": "stair", "at": [0, -29, 90.0], "w": 1.5, "h": 2.5},
	{"a": "kee.round", "b": "kee.weigh", "kind": "open", "at": [0, -14, 82.4], "w": 2.2, "h": 3.0},
	{"a": "kee.round", "b": "kee.table", "kind": "open", "at": [6.79, -14, 85.21], "w": 1.8, "h": 2.6},
	{"a": "kee.round", "b": "kee.open", "kind": "door", "at": [9.6, -14, 92], "w": 2.0, "h": 2.8},
	{"a": "kee.round", "b": "kee.unmake", "kind": "door", "at": [6.79, -14, 98.79], "w": 1.24, "h": 2.75},
	{"a": "kee.round", "b": "kee.oath", "kind": "door", "at": [0, -14, 101.6], "w": 1.6, "h": 2.6},
	{"a": "kee.round", "b": "kee.sealed", "kind": "door", "at": [-6.79, -14, 98.79], "w": 1.24, "h": 2.75},
	{"a": "kee.round", "b": "kee.cistern", "kind": "open", "at": [-9.6, -14, 92], "w": 1.8, "h": 2.6},
	{"a": "kee.round", "b": "kee.quiet", "kind": "door", "at": [-6.79, -14, 85.21], "w": 1.24, "h": 2.75},
	{"a": "gla.cavern", "b": "gla.n0", "kind": "open", "at": [0, -62, 65.3], "w": 5.0, "h": 9.0},
	{"a": "gla.cavern", "b": "ass.crown", "kind": "lift", "at": [9.2, -62, 69.8], "w": 1.0, "h": 2.2},
	# the undercroft
	{"a": "fro.foot", "b": "tit.scales", "kind": "door", "at": [71, 0, 9], "w": 3.6, "h": 4.2, "span": 6.8},
	{"a": "tit.scales", "b": "tit.barn", "kind": "open", "at": [62.8, 0, 20], "w": 4.0, "h": 4.6, "gate": "the scales"},
	{"a": "tit.scales", "b": "tit.clerk", "kind": "door", "at": [66.6, 0, 28.8], "w": 1.1, "h": 2.2, "gate": "the clerk's half-door"},
	{"a": "tit.barn", "b": "han.hall", "kind": "door", "at": [14.7, 0, 30], "w": 1.6, "h": 2.5},
	{"a": "tit.scales", "b": "han.low", "kind": "door", "at": [72.4, 0, 28.7], "w": 1.4, "h": 2.4, "who": "house", "gate": "the porters' way"},
	{"a": "han.low", "b": "han.hoist", "kind": "open", "at": [72.4, 0, 44.0], "w": 1.6, "h": 2.6},
	{"a": "han.hoist", "b": "kit.scull", "kind": "door", "at": [74.2, 40, 50], "w": 1.4, "h": 2.4},
	{"a": "fro.foot", "b": "pre.smith", "kind": "door", "at": [-71, 0, 9], "w": 3.6, "h": 4.2, "span": 6.8},
	{"a": "pre.smith", "b": "pre.hall", "kind": "open", "at": [-62.8, 0, 20], "w": 3.0, "h": 4.0, "gate": "the foreman"},
	{"a": "pre.smith", "b": "pre.wood", "kind": "open", "at": [-70.8, 0, 28.8], "w": 2.4, "h": 3.0, "gate": "the carpenters' board"},
	{"a": "pre.hall", "b": "han.hall", "kind": "door", "at": [-14.7, 0, 34], "w": 1.6, "h": 2.5},
	{"a": "han.hall", "b": "han.stair", "kind": "open", "at": [-12.5, 0, 23.6], "w": 1.0, "h": 2.2},
	# the Run
	{"a": "kit.scull", "b": "run.east", "kind": "door", "at": [92.0, 40, 50], "w": 1.2, "h": 2.4},
	{"a": "kit.bake", "b": "run.east", "kind": "door", "at": [92.0, 40, 80], "w": 1.2, "h": 2.4},
	{"a": "run.east", "b": "cel.court", "kind": "door", "at": [92.2, 40, 92], "w": 1.2, "h": 2.4},
	{"a": "run.east", "b": "run.lamp", "kind": "open", "at": [96.4, 40, 92], "w": 1.6, "h": 2.5},
	{"a": "run.east", "b": "cel.bath", "kind": "door", "at": [91.7, 40, 108], "w": 1.1, "h": 2.3},
	{"a": "run.east", "b": "res.tea", "kind": "door", "at": [91.7, 40, 142], "w": 1.2, "h": 2.4, "who": "house", "gate": "the lamplighter's round"},
	{"a": "run.east", "b": "run.south", "kind": "open", "at": [92.9, 40, 157.1], "w": 1.8, "h": 2.6},
	{"a": "run.south", "b": "run.laundry", "kind": "door", "at": [46, 40, 158.9], "w": 1.4, "h": 2.4},
	{"a": "run.laundry", "b": "run.dry", "kind": "open", "at": [46, 40, 170.5], "w": 3.0, "h": 2.8},
	{"a": "run.south", "b": "run.link", "kind": "open", "at": [-17, 40, 155.5], "w": 1.8, "h": 2.6},
	{"a": "run.link", "b": "run.red", "kind": "door", "at": [-17, 40, 146.7], "w": 1.2, "h": 2.4, "who": "house", "gate": "the Red Pantry"},
	{"a": "run.red", "b": "red.lost", "kind": "door", "at": [-12.8, 40, 139], "w": 0.95, "h": 2.1, "who": "house"},
	{"a": "run.red", "b": "chr.hall", "kind": "door", "at": [-12.8, 49, 139], "w": 0.95, "h": 2.1, "who": "house"},
	{"a": "run.red", "b": "chr.council", "kind": "door", "at": [-12.8, 58, 139], "w": 0.95, "h": 2.1, "who": "house"},
	{"a": "run.red", "b": "abb.pantry", "kind": "door", "at": [-12.8, 67, 144.6], "w": 0.95, "h": 2.1, "who": "house"},
]

const START := "fro.road"

# ------------------------------------------------------------------ every area that was marked in the old house, and the room it is now
const MARKED := {
	"Lower Gate and threshold desk": "ask.way", "Hall of Pillars": "hal.forty", "Hall of Arrival": "hal.forty", "Debate Court": "deb.court", "Great Assembly Hall": "ass.hall",
	"Refectory": "tab.hall", "Kitchen": "kit.round", "Tea hall": "sch.mess", "Dojo and gym": "doj.floor", "Drill ground": "fro.drill", "Lecture halls": "sch.l1", "Study rooms": "sch.study", "Hall of Forms": "sch.forms",
	"Room of Slow Water": "sch.slow", "Monks' cells": "cel.court", "Baths": "cel.bath", "Infirmary": "cel.sick", "Reading rooms": "rea.hall", "Register reading room": "rea.answers", "Hall of Testimony": "tes.hall",
	"Secretary of the Order": "tes.secretary", "Hall of Welcome": "wel.hall", "Guest rooms": "wel.g1", "Diplomatic tribute": "wel.gifts", "Raked court": "gar.days", "Garden of Held Water": "sti.garden", "Hall of the Founders": "cha.founders",
	"Lamp Hall": "cha.lamps", "Red Vestibule": "red.hall", "Chapel of the Lost Monastery": "red.lost", "Kora": "rou.n", "Restoration Halls": "res.lens", "Conservators and illuminators": "res.books", "Seal makers": "res.fire", "Cold store": "res.cold",
	"Printing House": "pre.hall", "Smiths": "pre.smith", "Carpenters": "pre.wood", "Catalogue": "cat.hall", "Archivist and Keepers' Door": "cat.keep", "Archive reading hall": "cat.reading", "Stack I": "sta.one", "Stack II": "sta.two",
	"Stack III": "dee.three", "Stack IV": "dee.four", "Chronicle Hall": "chr.hall", "Treasury of offerings": "chr.treasury", "Council": "chr.council", "Radio Room": "sil.radio", "Map Room": "sil.map", "Map makers": "sil.draw",
	"Abbot's antechamber": "abb.ante", "Abbot's study": "abb.study", "Abbot's bedchamber": "abb.bed", "Senior monks' quarters": "sil.e1", "Hall of Stillness": "sti.hall", "Masters' meditation cells": "sti.masters", "Hall of Hours": "hou.hall",
	"Observatory": "hou.obs", "Eastern Watch": "hou.watch", "Deep Stair": "nec.a", "Warden's gate": "kee.gate", "Open vault": "kee.open", "Closed vault and quiet cells": "kee.quiet", "Oath Room": "kee.oath", "Sealed Library": "kee.sealed",
	"Unmaking Room": "kee.unmake", "Cistern": "kee.cistern", "Procrastinator": "gla.cavern", "Closed Ward": "clo.hall", "Granaries": "tit.barn", "Laundry": "run.laundry", "Servants' hall": "han.hall",
}

# ------------------------------------------------------------------ who eats where at the main meal: [hall, seats, sittings, who]
const TABLES := [["tab.hall", 320, 3, {"monks": 600, "novices": 160, "elders": 40, "operatives": 80, "masters": 8, "wardens": 50}], ["tab.hall", 24, 3, {"scholars": 50}],
	["han.hall", 100, 2, {"servants": 120, "artisans": 80}], ["kee.table", 12, 1, {"keepers": 12}], ["ask.porter", 6, 1, {}], ["res.tea", 40, 1, {}], ["sch.mess", 80, 1, {}],
	["ward: the wardens' table", 50, 1, {"wardens": 50}], ["ward: the market", 20, 1, {"traders": 20}]]
const HOUSEHOLD := {"monks": 600, "novices": 160, "elders": 40, "operatives": 80, "masters": 8, "keepers": 12, "wardens": 100, "servants": 120, "scholars": 50, "artisans": 80, "traders": 20}

const WHO := {"guest": 1, "novice": 2, "monk": 3, "elder": 4, "keeper": 5}


static func audit() -> Dictionary:
	var fr := frames()
	var rs := rooms()
	var faults: Array = []
	var byid := {}
	for r: Dictionary in rs:
		if byid.has(r["id"]):
			faults.append("two rooms are called %s" % r["id"])
		byid[r["id"]] = r
		if not ZONES.has(r["zone"]) or not ORIGINS.has(r["zone"]):
			faults.append("%s: no zone %s" % [r["id"], r["zone"]])
			continue
		var y0: float = (fr[r["zone"]] as Transform3D).origin.y + float(r["y"])
		r["_wp"] = world_poly(r, fr)
		r["_y0"] = y0
		r["_y1"] = y0 + float(r["h"])
		if float(r["h"]) < 2.2:
			faults.append("%s: %.1f m high" % [r["id"], r["h"]])
	# no two rooms share a volume
	for i in rs.size():
		for j in range(i + 1, rs.size()):
			var a: Dictionary = rs[i]
			var b: Dictionary = rs[j]
			if minf(a["_y1"], b["_y1"]) - maxf(a["_y0"], b["_y0"]) < 0.05 or (bool(a.get("open", false)) and bool(b.get("open", false))):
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
	# the ways: each foot lies at the edge of both its rooms, on both their floors, and is wide enough
	var edge := func(p: Vector2, poly: PackedVector2Array) -> float:
		var d := 1e9
		for i in poly.size():
			d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, poly[i], poly[(i + 1) % poly.size()])))
		return d
	for l: Dictionary in LINKS:
		if not byid.has(l["a"]) or not byid.has(l["b"]):
			faults.append("a link names no room: %s to %s" % [l["a"], l["b"]])
			continue
		if float(l["w"]) < 0.9 or float(l["h"]) < 2.1:
			faults.append("%s to %s: a way %.1f by %.1f" % [l["a"], l["b"], l["w"], l["h"]])
		if l["kind"] in ["lift", "trap"]:
			continue
		var at := Vector3(l["at"][0], l["at"][1], l["at"][2])
		for id: String in [l["a"], l["b"]]:
			var r: Dictionary = byid[id]
			if not bool(r.get("open", false)) and l["kind"] != "stair" and (edge.call(Vector2(at.x, at.z), r["_wp"]) as float) > 3.0:
				faults.append("%s to %s: its foot is %.1f m from the edge of %s" % [l["a"], l["b"], edge.call(Vector2(at.x, at.z), r["_wp"]), id])
			if l["kind"] == "stair":
				continue
			if at.y < float(r["_y0"]) - 0.35 or at.y > float(r["_y1"]) - 2.0:
				faults.append("%s to %s: its foot at %.1f is not in %s (%.1f to %.1f)" % [l["a"], l["b"], at.y, id, r["_y0"], r["_y1"]])
		if l["kind"] == "stair":
			# a flight stands on two floors: its head in the one, its other end ("y2") in the other, or hanging at that one's ceiling
			var stands := func(y: float, r: Dictionary) -> bool:
				return y > float(r["_y0"]) - 0.35 and y < float(r["_y1"]) + 0.35
			var ra: Dictionary = byid[l["a"]]
			var rb: Dictionary = byid[l["b"]]
			var y2: float = l.get("y2", at.y)
			if not ((stands.call(at.y, ra) as bool) and (stands.call(y2, rb) as bool)) and not ((stands.call(y2, ra) as bool) and (stands.call(at.y, rb) as bool)):
				faults.append("%s to %s: a stair from %.1f to %.1f that does not stand on both" % [l["a"], l["b"], at.y, y2])
		# a way into a ring of more trust is a threshold, and has a name
		var up := absi(int(byid[l["a"]]["ring"]) - int(byid[l["b"]]["ring"]))
		if up > 0 and str(l.get("gate", "")) == "" and maxi(byid[l["a"]]["ring"], byid[l["b"]]["ring"]) > 1:
			faults.append("%s to %s: from ring %d to ring %d without a threshold" % [l["a"], l["b"], byid[l["a"]]["ring"], byid[l["b"]]["ring"]])
	# everybody reaches everything that is theirs, by ways that are theirs, without passing through what is not; and can leave again
	for who: String in WHO:
		var most: int = WHO[who]
		var go := {}
		for l: Dictionary in LINKS:
			if not byid.has(l["a"]) or not byid.has(l["b"]) or str(l.get("who", "")) == "house" or str(l.get("from", "")) == "inside":
				continue
			if int(byid[l["a"]]["ring"]) > most or int(byid[l["b"]]["ring"]) > most:
				continue
			(go.get_or_add(l["a"], []) as Array).append(l["b"])
			(go.get_or_add(l["b"], []) as Array).append(l["a"])
		var seen := Sn._flood(START, go)
		for r: Dictionary in rs:
			if int(r["ring"]) > most or r["state"] == "sealed" or r["id"] in ["run.red", "abb.pantry"]:
				continue
			if not seen.has(r["id"]) and not (str(r["zone"]) in ["run", "hands"]) :
				faults.append("%s (ring %d): no way to it for a %s" % [r["id"], r["ring"], who])
	# the servants reach every room of theirs, and every pantry
	var hg := {}
	for l: Dictionary in LINKS:
		if byid.has(l["a"]) and byid.has(l["b"]):
			(hg.get_or_add(l["a"], []) as Array).append(l["b"])
			(hg.get_or_add(l["b"], []) as Array).append(l["a"])
	var all := Sn._flood(START, hg)
	for r: Dictionary in rs:
		if r["state"] != "sealed" and not all.has(r["id"]):
			faults.append("%s: no way to it at all" % r["id"])
	# columns: what is clear between them
	for id: String in COLS:
		var q: Dictionary = COLS[id]
		var at: Array = q["at"]
		for i in at.size():
			for j in range(i + 1, at.size()):
				var d := Vector2(at[i][0], at[i][1]).distance_to(Vector2(at[j][0], at[j][1])) - 2.0 * float(q["r"])
				if d < float(q["clear"]) - 0.001:
					faults.append("%s: %.1f m clear between two columns, %.1f asked" % [id, d, q["clear"]])
		for l: Dictionary in LINKS:
			if l["a"] == id or l["b"] == id:
				var o: Vector3 = ORIGINS[byid[id]["zone"]]
				for c: Array in at:
					var d := Vector2(float(l["at"][0]) - o.x, float(l["at"][2]) - o.z).distance_to(Vector2(c[0], c[1])) - float(q["r"])
					if d < 4.0:
						faults.append("%s: a column stands %.1f m before the way to %s" % [id, d, l["b"] if l["a"] == id else l["a"]])
	# every area that was marked in the old house
	for k: String in MARKED:
		if not byid.has(MARKED[k]):
			faults.append("nowhere for the old %s (%s)" % [k, MARKED[k]])
	# the main meal
	var fed := {}
	var main := 0
	var whole := 0
	for q: Array in TABLES:
		var n := 0
		for k: String in q[3]:
			n += int(q[3][k])
			fed[k] = int(fed.get(k, 0)) + int(q[3][k])
		if n > int(q[1]) * int(q[2]):
			faults.append("%s: %d people for %d seats in %d sittings" % [q[0], n, q[1], q[2]])
		if q[0] == "tab.hall":
			main += n
	for k: String in HOUSEHOLD:
		whole += int(HOUSEHOLD[k])
		if int(fed.get(k, 0)) < int(HOUSEHOLD[k]):
			faults.append("%d %s have no place at the main meal" % [int(HOUSEHOLD[k]) - int(fed.get(k, 0)), k])
	if main * 2 < whole:
		faults.append("only %d of %d eat in the Refectory" % [main, whole])
	# what is drawn together must not share a render layer: the host's table is checked by tests/longsong_plan_test.gd
	for z: String in ZONES:
		for s: String in ZONES[z]["sees"]:
			if not ZONES.has(s):
				faults.append("%s sees %s, which is not a zone" % [z, s])
	var m2 := 0.0
	for r: Dictionary in rs:
		if not bool(r.get("open", false)):
			m2 += area(r["poly"])
	return {"rooms": rs.size(), "links": LINKS.size(), "zones": ZONES.size(), "m2": roundi(m2), "table": "%d of %d" % [main, whole], "faults": faults}


## the plan as plain JSON, for the drawings
static func dump() -> Dictionary:
	var fr := frames()
	var rs: Array = []
	for r: Dictionary in rooms():
		var wp: Array = []
		for p: Vector2 in world_poly(r, fr):
			wp.append([snappedf(p.x, 0.01), snappedf(p.y, 0.01)])
		rs.append({"id": r["id"], "zone": r["zone"], "name": r["name"], "ring": r["ring"], "state": r["state"], "y": (fr[r["zone"]] as Transform3D).origin.y + float(r["y"]), "h": r["h"], "open": r.get("open", false), "poly": wp, "area": snappedf(area(r["poly"]), 0.1), "density": r["density"]})
	var fo := {}
	for id: String in fr:
		var f: Transform3D = fr[id]
		fo[id] = [[f.origin.x, f.origin.y, f.origin.z], [1.0, 0.0, 0.0, 1.0]]
	return {"rooms": rs, "links": LINKS, "zones": ZONES, "frames": fo, "cols": COLS}
