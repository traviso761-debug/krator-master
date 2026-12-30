extends Node3D
## THE DOORS OF THE HOUSE (2026-12-27; the critic's first fault: "a palace almost without doors"). Every doorway a room's wall has been cut for (cd_rooms.gd `cut_doors`) is hung here,
## once the rooms on both its sides have been drawn: with two narrow leaves, as from Samarkand to Lhasa, or with one where only a servant goes. They swing into the room, never into a
## passage, and lie along its jambs while they are open, which walls a metre and more thick have room for; where they have not, each leaf is folded in two.
##
## A DOOR WEARS THE COLOUR OF WHAT IS BEHIND IT, on either face: from the Long Passage the Room of Dreams is an indigo door with white lilies, the wardrobe a green one with tulips, the
## bath sheets of copper; and the way back is walnut everywhere, with rods of brass, bone and ebony let into it. So nobody needs a sign, and whoever carries the soup needs no lamp.
## The plants are painted (tools/make_lacquer.py), one to a leaf, in a mirror; over an arched door the light of the next room comes through a fan of coloured glass.
##
## SEVEN ARE NOT TO BE SEEN: they lie flush in the wall and go on with it, dado, line and cloth, and only from behind are they a door like any other, of planks (`BACK`).
##
## WHO OPENS THEM: whoever of the house is on the way; the visitor who walks at one; and the hand (E), which also shuts it behind one. A door between two parts of the house shuts itself,
## so that what is behind it need not be drawn: until 2026-12-27 thirty-one of these doorways gave on nothing at all (tools/sight.py).
##
## Read by: citadel.gd (plan, hang, step, through), tools/sheet.gd (the studio: `drawn`). Off: --fx-off=cd_doors

const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Plan := preload("res://citadel/cd_plan.gd")

const T := 0.045                # a leaf, through and through
const R := 0.012                # so far its frame stands out before its fields
const GAP := 0.012
const STILE := 0.082
const RAIL := 0.070
const HEAD := 0.092
const LAP := 0.022              # so far the post covers the leaf's edge
const POST := 0.075

## rooms one goes through to come to others: their doors open away from them
const WAYS := ["spine.west", "spine.mid", "spine.east", "waiting.back", "waiting.ledge", "under.long", "envoys.pass", "harem.court", "guard.yard", "street.count", "street.orchard", "street.baths",
	"street.smoke", "court.arc_w", "court.arc_e", "court.yard", "chasm.hill", "talar.west", "talar.east", "rills.garden", "upper.garden", "gate.passage", "cups.court", "vizier.court", "bath.warm",
	"night.garden", "sultan.ante", "decree.hall", "decree.gal_w", "yard.yard"]
## drawn, or left open, by those who drew their rooms (the last two are ways from one yard to another)
const OWN := ["harem.lodge>harem.school", "harem.golden>harem.lodge", "harem.night>night.garden", "mint.count>mint.strong", "talar.loggia>decree.hall", "decree.hall>decree.dock",
	"forest.wood>temple.cells", "guard.hay>guard.yard"]
## from here a hidden door is a door like any other
const BACK := ["waiting.back", "sultan.plain", "sultan.linen", "divan.lattice", "decree.closet"]
## by day they stand open, from seven till eight at night: the rooms of the Waiting, one behind the other; the petition clerks; and a few more
const STAY := ["waiting.felt>waiting.tile", "waiting.tile>waiting.cabinet", "waiting.cabinet>waiting.glass", "court.arc_w>court.clerks", "seals.hall>seals.maps", "divan.ante>divan.library",
	"vizier.court>vizier.ledgers", "bath.hot>bath.pool", "wheel.gold>wheel.saffron", "mint.count>mint.office"]
const DAY := Vector2(7.0, 20.0)

## a room -> what its door looks like from without: [how it is made, ...]
##   lac    painted lacquer:   the ground, which plant (0 iris, 1 tulip, 2 lily, 3 rose, 4 crown imperial, 5 peony)
##   khat   walnut, with rods of brass and bone
##   stud   boards, straps and nails:   the wood, the metal
##   plank  boards on ledges:   the wood
##   clad   sheets of metal nailed over it:   the sheets, the nails
##   hide   leather, stuffed:   its colour
##   glass felt   old looking-glass; felt with a scroll cut out of it
##   gold   painted on leaf:   which plant
##   tin    the Grand Vizier's:   which plant
const FACE := {
	"spine.west": ["khat"], "spine.mid": ["khat"], "spine.east": ["khat"], "sultan.ring": ["khat"], "sultan.ante": ["khat"], "sultan.stair": ["khat"], "sultan.hoist": ["khat"],
	"envoys.hall": ["khat"], "envoys.pass": ["plank", "wd.#573632"], "envoys.back": ["plank", "wd.#456670"],
	"talar.west": ["stud", "wal.p", "bron"], "talar.east": ["stud", "wal.p", "bron"], "rills.garden": ["plank", "wd.#2f5a44"], "chasm.hill": ["plank", "wd.#2f5a44"],
	"street.count": ["stud", "wal.p", "iron"], "street.orchard": ["stud", "wal.p", "iron"], "street.baths": ["stud", "wal.p", "bron"], "court.yard": ["plank", "oak"], "guard.yard": ["stud", "oak", "iron"],
	"court.arc_w": ["stud", "wal.p", "iron"], "court.arc_e": ["stud", "wal.p", "iron"], "gate.passage": ["stud", "wal.p", "iron"], "night.garden": ["plank", "oak"], "upper.garden": ["lac", "174a30", 3],
	"decree.hall": ["lac", "0e3946", 5], "decree.gal_w": ["lac", "0e3946", 5], "decree.dock": ["lac", "161417", 4], "decree.robing": ["lac", "4c1417", 5], "decree.closet": ["plank", "oak.d"],
	"decree.gongs": ["stud", "wd.#2a2523", "bron"],
	"waiting.felt": ["felt"], "waiting.tile": ["lac", "14466f", 2], "waiting.cabinet": ["lac", "661a1b", 0], "waiting.glass": ["glass"], "waiting.back": ["plank", "oak.d"],
	"waiting.ushers": ["plank", "wd.#7a5a34"], "waiting.stair": ["plank", "oak"], "waiting.silver": ["stud", "oak", "iron"], "waiting.ledge": ["plank", "wd.#463a2f"],
	"feast.hall": ["lac", "682617", 2], "feast.servery": ["lac", "1d4a40", 1],
	"wheel.gold": ["gold", 0], "wheel.saffron": ["lac", "8e631a", 0], "wheel.crimson": ["lac", "6c1420", 5], "wheel.blue": ["lac", "191d54", 2], "wheel.green": ["lac", "234f33", 4],
	"sultan.dice": ["lac", "42100f", 3], "sultan.robes": ["lac", "12523d", 1], "sultan.bed": ["lac", "131a47", 5], "sultan.bath": ["lac", "0e5359", 4], "sultan.plain": ["plank", "wd.#8d8674"],
	"sultan.linen": ["plank", "cdr"],
	"divan.room": ["hide", "le.#4f2a18"], "divan.ante": ["stud", "wal.p", "bron"], "divan.library": ["lac", "4a2743", 4], "divan.lattice": ["plank", "oak.d"],
	"cups.court": ["lac", "7c4540", 2], "cups.given": ["lac", "5c2723", 3], "cups.valets": ["plank", "wd.#7a5a34"],
	"kitchen.larder": ["plank", "wd.#4a5866"], "kitchen.sweet": ["plank", "wd.#5d5169"], "kitchen.wash": ["plank", "wd.#4d6e67"],
	"under.long": ["plank", "oak"], "under.hall": ["plank", "wd.#7a5a34"], "under.men": ["plank", "wd.#7c5522"], "under.women": ["plank", "wd.#4c6a58"], "under.linen": ["plank", "wd.#8d8674"],
	"under.winch": ["stud", "oak", "iron"],
	"dome.hall": ["lac", "121013", 5], "dome.lattice": ["lac", "121013", 2], "dome.servery": ["lac", "1b4767", 3],
	"harem.court": ["lac", "7a6a4c", 3], "harem.valide": ["lac", "0c4048", 4], "harem.night": ["lac", "1c1a3c", 2], "harem.vision": ["lac", "2e0d13", 5], "harem.first": ["lac", "6e1c40", 5],
	"harem.second": ["lac", "7a5a1e", 0], "harem.princes": ["lac", "24496e", 2], "harem.winter": ["lac", "184a35", 3], "harem.golden": ["gold", 4],
	"envoys.iron": ["clad", "fe.b", "iron"], "envoys.school": ["lac", "8a5a26", 0], "envoys.monk": ["lac", "94661a", 5], "envoys.god": ["plank", "wd.#33492b"], "envoys.voth": ["lac", "331d42", 5],
	"envoys.wet": ["clad", "copp.o", "bron.v"],
	"guard.barrack": ["stud", "wd.#4a2620", "iron"], "guard.arms": ["stud", "wd.#4a2620", "iron"],
	"mint.count": ["stud", "wd.#2a463d", "iron"], "mint.office": ["stud", "wd.#2a463d", "bron"], "mint.press": ["clad", "fe.b", "iron"],
	"seals.hall": ["stud", "wd.#743c2c", "bron"], "seals.maps": ["lac", "0f4c50", 0], "seals.wax": ["plank", "wd.#5d8078"],
	"vizier.ante": ["tin", 5], "vizier.court": ["tin", 2], "vizier.divan": ["tin", 4], "vizier.study": ["tin", 0], "vizier.ledgers": ["tin", 3], "vizier.table": ["tin", 1], "vizier.bed": ["tin", 2],
	"vizier.clerks": ["plank", "wd.#40584d"],
	"bath.dress": ["clad", "copp.k", "bron"], "bath.warm": ["clad", "copp.k", "bron"], "bath.hot": ["clad", "copp.k", "bron"], "bath.cold": ["clad", "tin", "bron"], "bath.pool": ["clad", "copp.k", "gilt.2"],
	"gate.ward_e": ["stud", "wd.#4a2620", "iron"], "gate.ward_w": ["stud", "wd.#4a2620", "iron"],
	"yard.yard": ["plank", "oak"], "yard.granary": ["plank", "wd.#7c5522"], "yard.laundry": ["plank", "wd.#4f6b84"], "yard.families": ["plank", "wd.#7d4a3a"],
	"court.clerks": ["stud", "wd.#8e6a2c", "iron"], "court.keeper": ["stud", "wd.#2f4a4f", "bron"], "court.company": ["stud", "wd.#4a2620", "iron"], "court.lung": ["plank", "wd.#2f4a4f"],
}


# ------------------------------------------------------------------ how large it is
static func _sum(op: Dictionary) -> float:
	var d := 0.0
	for q: Array in op.get("orders", []):
		d += float(q[1])
	return d


static func _line(op: Dictionary) -> PackedVector2Array:
	var kind: String = op.get("head", "persian")
	return Cd.outline("persian" if kind == "cusp" else kind, op["w"], op["h"], maxi(int(op.get("n", 8)), 10))


## how high a leaf that turns can be in it: what an arch has over that stays shut
static func _tall(op: Dictionary) -> float:
	var h: float = op["h"]
	match str(op.get("head", "persian")):
		"flat":
			return h - 0.07
		"trap":
			return h - 0.06
	return maxf(h - Cd.rise_of(str(op.get("head", "persian")), op["w"]), minf(2.1, h - 0.2))


## a: the doorway as the room is cut for it that the leaves open into; b: as the one behind is ({} where nobody of ours has cut that). In the door's own frame: x along the wall, z 0 where
## the two reveals meet, +z into the room a
static func shape(a: Dictionary, b: Dictionary, small: bool) -> Dictionary:
	var la := _line(a)
	var lb := _line(b) if not b.is_empty() else la
	var half := func(y: float) -> float:
		var u := Cd._across_y(la, clampf(y, 0.01, float(a["h"]) - 0.01)).y
		return u if b.is_empty() else minf(u, Cd._across_y(lb, clampf(y, 0.01, float(b["h"]) - 0.01)).y)
	var hl := _tall(a) if b.is_empty() else minf(_tall(a), _tall(b))
	var hw: float = half.call(hl)
	var straight: bool = str(a.get("head", "persian")) in ["flat", "trap"] and (b.is_empty() or str(b.get("head", "persian")) in ["flat", "trap"])
	var foot: float = maxf(0.0, float(half.call(0.0)) - hw) if straight else 0.0
	var xh := hw - T * 0.5 - GAP
	var one := small and hw < 0.64 or hw < 0.42
	var z1: float = float(a["deep"]) - maxf(0.0, _sum(a))
	var z0 := 0.0 if b.is_empty() else -(float(b["deep"]) - maxf(0.0, _sum(b)))
	var W := xh * 2.0 - 0.004 if one else xh - 0.0025
	var fold := W > z1 - z0 + 0.18
	var L := W * 0.5 if fold else W
	var zh := maxf(z0 + 0.10 + POST * 0.5, minf(z0 + 0.28, z1 - L - 0.10))
	var here := a if zh > 0.0 or b.is_empty() else b
	return {"hl": hl, "hw": hw, "half": half.call(0.0), "xh": xh, "foot": foot, "one": one, "W": W, "fold": fold, "zh": zh, "line": _line(here), "head": str(here.get("head", "persian")), "h": float(here["h"]), "z0": z0, "z1": z1,
		"jib": false}


## the same of a door that is not to be seen: one leaf, as large as its hole, in the plane of the wall; it goes back into the reveal, not into the room
static func hidden(a: Dictionary, b: Dictionary) -> Dictionary:
	var hw := float(a["w"]) * 0.5
	var z1: float = float(a["deep"]) - maxf(0.0, _sum(a))
	return {"hl": float(a["h"]) - 0.004, "hw": hw, "half": hw, "xh": hw - 0.004, "foot": 0.0, "one": true, "W": hw * 2.0 - 0.008, "fold": false, "zh": z1 - T * 0.5, "line": _line(a), "head": "flat", "h": float(a["h"]),
		"z0": 0.0 if b.is_empty() else -(float(b["deep"]) - maxf(0.0, _sum(b))), "z1": z1, "jib": true}


# ------------------------------------------------------------------ drawing: small things
## the grain turned to lie along a rail
static func _turned(q: Cd, key: String, from: int) -> void:
	var b := q.buf(key)
	var u := b.u
	var t := b.t
	b.u = PackedVector2Array()
	b.t = PackedFloat32Array()
	for i in range(from, u.size()):
		u[i] = Vector2(u[i].y, -u[i].x)
		var B := b.n[i].cross(Vector3(t[i * 4], t[i * 4 + 1], t[i * 4 + 2])) * t[i * 4 + 3]
		t[i * 4] = -B.x
		t[i * 4 + 1] = -B.y
		t[i * 4 + 2] = -B.z
	b.u = u
	b.t = t


## a piece of wood on a leaf's face, u from its hinge on. g: which way that is (1: to the right as one faces it)
static func _on(q: Cd, key: String, g: float, u0: float, y0: float, u1: float, y1: float, z1: float, ch := 0.003, skip := "") -> void:
	var e := skip
	if g < 0.0:
		e = skip.replace("e", "#").replace("w", "e").replace("#", "w")
	var from := q.buf(key).v.size()
	q.bx(key, minf(g * u0, g * u1), y0, -0.004, maxf(g * u0, g * u1), y1, z1, ch, "n" + e)
	if u1 - u0 > y1 - y0:
		_turned(q, key, from)


## a nail's head, struck to four faces
static func _nail(q: Cd, key: String, x: float, y: float, z: float, r: float, d: float) -> void:
	var c := [Vector3(x - r, y, z), Vector3(x, y - r, z), Vector3(x + r, y, z), Vector3(x, y + r, z)]
	var top := Vector3(x, y, z + d)
	for j in 4:
		var a: Vector3 = c[j]
		var b: Vector3 = c[(j + 1) % 4]
		q.face(key, PackedVector3Array([a, b, top]), (b - a).cross(top - a).normalized())


## the pull: a boss, and what hangs in it: on the left leaf a ring, on the right one a bar, which strikes a deeper note (two rings beside one another were a pair of eyeglasses)
static func _ring(q: Cd, key: String, x: float, y: float, z: float, bar: bool, r := 0.045) -> void:
	q.lathe_z(key, Vector3(x, y, z), 0.027, 0.011, 12)
	if bar:
		q.tube(key, PackedVector3Array([Vector3(x, y + 0.012, z + 0.012), Vector3(x, y - 0.010, z + 0.019), Vector3(x, y - 0.055, z + 0.018), Vector3(x, y - 0.115, z + 0.015), Vector3(x, y - 0.150, z + 0.012)]),
			[0.0050, 0.0062, 0.0075, 0.0110, 0.0050], 8, true)
		_nail(q, key, x, y - 0.128, z, 0.016, 0.006)
		return
	var pts := PackedVector3Array()
	for j in 17:
		var t := TAU * j / 16.0
		pts.append(Vector3(x + sin(t) * r, y - r + 0.006 - cos(t) * r * -1.0, z + 0.013 - 0.004 * cos(t)))
	q.tube(key, pts, 0.0052, 6)


## a field's picture, from its corners on the leaf
static func _pic(q: Cd, key: String, g: float, u0: float, y0: float, u1: float, y1: float, z: float, uv: Rect2, mirror := false) -> void:
	var x0 := minf(g * u0, g * u1)
	var x1 := maxf(g * u0, g * u1)
	if (g < 0.0) != mirror:      # (the other leaf is its mirror)
		uv = Rect2(uv.end.x, uv.position.y, -uv.size.x, uv.size.y)
	q.piece_of(key, Vector3(x0, y0, z), Vector3(x1, y0, z), Vector3(x1, y1, z), Vector3(x0, y1, z), uv)


# ------------------------------------------------------------------ a leaf's fields
const TALL := [2.375, 1.0, 0.5]           # a plant as it stands, a sprig in its ring, a branch lying: how high each is for its breadth
const ROWS := [[1, 0, 2], [1, 0], [2, 0, 2], [0, 2], [2, 0], [0], [1, 0, 1], [2, 1, 0, 2], [1, 0, 0], [2, 0, 2, 0, 2], [1, 0, 2, 0], [1, 0, 2, 0, 2], [1, 2, 0, 2], [1, 2, 0], [1, 2]]      # (from below)
static var _laid := {}
static func fields(W: float, H: float) -> Dictionary:
	var id := Vector2(snappedf(W, 0.001), snappedf(H, 0.001))
	if _laid.has(id):
		return _laid[id]
	var best := {}
	var least := INF
	for c: int in [1, 2, 3]:
		var wf := (W - STILE * (c + 1)) / c
		if wf < 0.17 and c > 1:
			break
		for rows: Array in ROWS:
			var sum := 0.0
			for r: int in rows:
				sum += float(TALL[r]) * wf
			var rails := RAIL * (rows.size() - 1) + HEAD
			var foot := clampf(H - rails - sum, 0.13, 0.27)
			var k := (H - rails - foot) / sum
			if k <= 0.0:
				continue
			var cost := absf(log(k)) * 10.0 + (c - 1) * 0.35 + (0.5 if wf > 0.68 else 0.0) + 0.05 * rows.size()
			if cost < least:
				least = cost
				best = {"n": c, "wf": wf, "rows": rows, "k": k, "foot": foot}
	_laid[id] = best
	return best


## how much of a leaf leans over beyond its axis at the foot (the jambs of the south lean in; a leaf that turns in a shoe can lean with them)
static func _wedge(q: Cd, key: String, g: float, u: float, out: float, H: float, z: float) -> void:
	if absf(out) < 1e-3:
		return
	var a := Vector3(g * u, 0, z)
	var b := Vector3(g * (u + out), 0, z)
	var c := Vector3(g * u, H, z)
	q.face(key, PackedVector3Array([a, b, c]), Vector3.BACK)
	q.quad(key, b, c, Vector3(c.x, c.y, -T * 0.5), Vector3(b.x, b.y, -T * 0.5), Vector3(signf(g * out), 0.1, 0).normalized())


## the frame of stiles and rails, and `fill` in each of its fields: fill.call(kind, u0, y0, u1, y1, which column)
static func _framed(q: Cd, key: String, bead: String, g: float, W: float, H: float, fill: Callable) -> void:
	var l := fields(W, H)
	var n: int = l["n"]
	var wf: float = l["wf"]
	for j in n + 1:
		_on(q, key, g, j * (STILE + wf), 0.0, j * (STILE + wf) + STILE, H, R)
	for j in n:
		var u0 := STILE + j * (STILE + wf)
		var y: float = l["foot"]
		_on(q, key, g, u0, 0.0, u0 + wf, y, R, 0.003, "ewb")
		var rows: Array = l["rows"]
		for i in rows.size():
			var h: float = float(TALL[rows[i]]) * wf * float(l["k"])
			var b := 0.013      # a strip of wood runs round the field, down to it
			var o := [Vector2(u0, y), Vector2(u0 + wf, y), Vector2(u0 + wf, y + h), Vector2(u0, y + h)]
			var m := [Vector2(u0 + b, y + b), Vector2(u0 + wf - b, y + b), Vector2(u0 + wf - b, y + h - b), Vector2(u0 + b, y + h - b)]
			for s in 4:
				var e: int = (s + 1) % 4
				var t: Vector2 = (m[s] - o[s] + m[e] - o[e]).normalized()
				q.quad(bead, Vector3(g * o[s].x, o[s].y, R - 0.001), Vector3(g * o[e].x, o[e].y, R - 0.001), Vector3(g * m[e].x, m[e].y, 0.002), Vector3(g * m[s].x, m[s].y, 0.002), Vector3(g * t.x, t.y, 1.0).normalized())
			fill.call(int(rows[i]), u0 + b, y + b, u0 + wf - b, y + h - b, j)
			y += h
			var rail := RAIL if i < rows.size() - 1 else H - y
			_on(q, key, g, u0, y, u0 + wf, y + rail, R, 0.003, "ew" if i < rows.size() - 1 else "ewt")
			y += rail


static func _atlas(plant: int, kind: int) -> Rect2:
	var y: float = [0.0, 912.0 / 1488.0, 1296.0 / 1488.0][kind]
	var h: float = [912.0 / 1488.0, 384.0 / 1488.0, 192.0 / 1488.0][kind]
	var m := 2.0 / 1488.0
	return Rect2(plant / 6.0 + m, y + m, 1.0 / 6.0 - m * 2.0, h - m * 2.0)


## boards side by side, each a hair out of the next one's plane, and no two of one breadth
static func _boards(q: Cd, key: String, g: float, W: float, H: float, wide: float, z: float) -> Array:
	var n := maxi(2, roundi(W / wide))
	var at := [0.0]
	for j in n:
		at.append((j + 1 + (0.22 * sin(j * 5.1 + W * 9.0) if j < n - 1 else 0.0)) * W / n)
	for j in n:
		var from := q.buf(key).v.size()
		_on(q, key, g, at[j] + (0.0 if j == 0 else 0.0012), 0.0, at[j + 1] - (0.0 if j == n - 1 else 0.0012), H, z + 0.0012 * sin(j * 3.7 + 1.0), 0.0035, "tb")
		var b := q.buf(key)
		var u := b.u
		b.u = PackedVector2Array()
		for i in range(from, u.size()):      # (each from another tree)
			u[i] += Vector2(0.37 * j, 0.61 * j + W)
		b.u = u
	return at


## what the room sees of a door that is not to be seen: a piece of its wall, drawn where it hangs (in the zone's own axes, so that every pattern goes on), and the dark of its edges
static func _wall_leaf(fr: Transform3D, op: Dictionary) -> Cd:
	var q := Cd.new()
	var x0 := float(op["s"]) - float(op["w"]) * 0.5 + 0.004
	var x1 := float(op["s"]) + float(op["w"]) * 0.5 - 0.004
	var y: float = op.get("y", 0.0)
	q.push(fr)
	for b: Array in op.get("bands", []):
		var lo := maxf(float(b[0]), y)
		var hi := minf(float(b[1]), y + float(op["h"]) - 0.004)
		var out: float = b[3] if b.size() > 3 else 0.0
		if hi > lo:
			q.skin(str(b[2]), x0, x1, lo, hi, [], out)
			if out > 0.002:      # (what stands out from the wall has an edge above and below, and at the door's sides)
				q.quad(str(b[2]), Vector3(x0, hi, out), Vector3(x1, hi, out), Vector3(x1, hi, 0), Vector3(x0, hi, 0), Vector3.UP)
				q.quad(str(b[2]), Vector3(x0, lo, out), Vector3(x1, lo, out), Vector3(x1, lo, 0), Vector3(x0, lo, 0), Vector3.DOWN)
				q.quad(str(b[2]), Vector3(x0, lo, out), Vector3(x0, hi, out), Vector3(x0, hi, 0), Vector3(x0, lo, 0), Vector3.LEFT)
				q.quad(str(b[2]), Vector3(x1, lo, out), Vector3(x1, hi, out), Vector3(x1, hi, 0), Vector3(x1, lo, 0), Vector3.RIGHT)
	q.pop()
	return q


## one face of a leaf, in the plane z 0, x from the hinge (0) to g W; f: a row of FACE; meets: it is the one that has the ring
static func _face(q: Cd, f: Array, g: float, W: float, H: float, foot: float, foot2: float, meets: bool, bar: bool) -> void:
	var as_: String = f[0]
	var metal := "gilt.2"
	var out := R
	var wood := "wal"
	match as_:
		"lac", "tin", "gold":
			var key: String = {"lac": "la.#" + str(f[1]), "tin": "lac.tin", "gold": "lac.gold"}[as_]
			var plant: int = f[2] if as_ == "lac" else f[1]
			if as_ == "tin":
				wood = "wd.#a9a69c"
				metal = "tin"
			elif as_ == "gold":
				wood = "wd.#4b1f1d"
			_framed(q, wood, wood, g, W, H, func(kind: int, u0: float, y0: float, u1: float, y1: float, col: int) -> void: _pic(q, key, g, u0, y0, u1, y1, 0.002, _atlas(plant, kind), col % 2 == 1))
		"khat":
			_framed(q, wood, "brass", g, W, H, func(kind: int, u0: float, y0: float, u1: float, y1: float, _col: int) -> void:
				var b := 0.036
				_khatam(q, g, u0, y0, u1, y1, b)
				q.quad("marq" if kind != 0 else "wal.p", Vector3(g * (u0 + b), y0 + b, 0.002), Vector3(g * (u1 - b), y0 + b, 0.002), Vector3(g * (u1 - b), y1 - b, 0.002), Vector3(g * (u0 + b), y1 - b, 0.002), Vector3.BACK)
				if kind == 0:      # in the long field a lozenge of the same rods, between two threads of brass, and walnut again in its middle
					var c := Vector3(g * (u0 + u1) * 0.5, (y0 + y1) * 0.5, 0.0)
					var a := (u1 - u0) * 0.5 - b - 0.035
					for e: Array in [["brass", 1.0, 0.0030], ["bo.khat", 0.965, 0.0038], ["brass", 0.52, 0.0046], ["wal", 0.485, 0.0054], ["bo.khat", 0.17, 0.0062]]:
						var p: Array = []
						for v: Vector2 in [Vector2(-1, 0), Vector2(0, -2.1), Vector2(1, 0), Vector2(0, 2.1)]:
							p.append(c + Vector3(v.x * a * float(e[1]), v.y * a * float(e[1]), e[2]))
						if str(e[0]) == "bo.khat":
							var l := a * float(e[1]) * 2.3 * 0.165 / b
							q.piece_of("bo.khat", p[0], p[1], p[2], p[3], Rect2(0.0, 0.0, l, l))
						else:
							q.face(e[0], PackedVector3Array(p), Vector3.BACK))
			metal = "brass"
		"glass", "hide", "felt":
			var key: String = {"glass": "mi.o", "hide": str(f[1]) if f.size() > 1 else "", "felt": "ft.scroll"}[as_]
			_framed(q, wood, "gilt.2" if as_ == "glass" else wood, g, W, H, func(_kind: int, u0: float, y0: float, u1: float, y1: float, _col: int) -> void:
				if as_ == "hide":
					_stuffed(q, key, g, u0, y0, u1, y1)
				else:
					q.quad(key, Vector3(g * u0, y0, 0.002), Vector3(g * u1, y0, 0.002), Vector3(g * u1, y1, 0.002), Vector3(g * u0, y1, 0.002), Vector3.BACK))
			metal = "bron" if as_ in ["hide", "felt"] else "gilt.2"
		"stud":
			wood = f[1]
			metal = f[2]
			var at := _boards(q, wood, g, W, H, 0.165, R)
			var rows := maxi(3, roundi(H / 0.72))
			for i in rows:
				var y := lerpf(0.20, H - 0.20, float(i) / (rows - 1))
				_on(q, metal, g, 0.0, y - 0.024, W - 0.03, y + 0.024, R + 0.005, 0.0015, "w")
				for j in at.size() - 1:
					var w: float = float(at[j + 1]) - float(at[j])
					for e: float in [0.25, 0.75]:
						_nail(q, metal, g * minf(float(at[j]) + w * e, W - 0.055), y, R + 0.005, 0.019, 0.015)
				if i < rows - 1:      # and between the straps, in quincunx, those that hold the boards together
					var y2 := lerpf(0.20, H - 0.20, (i + 0.5) / (rows - 1))
					for j in at.size() - 1:
						_nail(q, metal, g * (float(at[j]) + float(at[j + 1])) * 0.5, y2 + (0.08 if j % 2 == 0 else -0.08), R + 0.001, 0.024, 0.018)
			out = R + 0.005
		"plank":
			wood = f[1]
			metal = "iron"
			_boards(q, wood, g, W, H, 0.19, R)
			for y: float in [0.28, H * 0.52, H - 0.26]:
				_on(q, wood, g, 0.05, y - 0.055, W - 0.05, y + 0.055, R + 0.020, 0.006)
				for e: float in [0.14, 0.38, 0.62, 0.86]:
					_nail(q, metal, g * W * e, y + (0.018 if int(e * 100) % 4 == 2 else -0.018), R + 0.020, 0.007, 0.004)
		"clad":
			wood = "oak.d"
			metal = f[2]
			_on(q, "oak.d", g, 0.0, 0.0, W, H, R - 0.004, 0.0)
			var n := maxi(1, roundi(W / 0.46))
			var m := maxi(3, roundi(H / 0.58))
			for i in m:
				for j in n:      # each sheet laps over the one under it, a finger's breadth
					var a := W * j / n
					var b := W * (j + 1) / n
					var y0 := H * i / m
					var y1 := H * (i + 1) / m
					var z := R + 0.0012 * ((i * 2 + j) % 3)
					var from := q.buf(str(f[1])).v.size()
					q.quad(str(f[1]), Vector3(g * a, maxf(0.0, y0 - 0.012), z + 0.002), Vector3(g * b, maxf(0.0, y0 - 0.012), z + 0.002), Vector3(g * b, y1, z), Vector3(g * a, y1, z), Vector3.BACK)
					var bf := q.buf(str(f[1]))
					var u := bf.u
					bf.u = PackedVector2Array()
					for v in range(from, u.size()):
						u[v] += Vector2(0.31 * i + 0.57 * j, 0.23 * j + 0.41 * i)
					bf.u = u
					var ny := maxi(3, roundi((y1 - y0) / 0.115))
					for e in ny:
						_nail(q, metal, g * (a + 0.020), lerpf(y0, y1, (e + 0.5) / ny), z + 0.001, 0.0095, 0.006)
						if j == n - 1:
							_nail(q, metal, g * (b - 0.020), lerpf(y0, y1, (e + 0.5) / ny), z + 0.001, 0.0095, 0.006)
					var nx := maxi(2, roundi((b - a) / 0.115))
					for e in nx:
						_nail(q, metal, g * lerpf(a, b, (e + 0.5) / nx), y0 + 0.012, z + 0.002, 0.0095, 0.006)
	_wedge(q, wood, g, 0.0, -foot, H, R)
	_wedge(q, wood, g, W, foot2, H, R)
	if meets and as_ != "none":
		_ring(q, metal, g * (W - STILE * 0.5), 1.08 if H > 1.9 else H * 0.52, out + 0.001, bar)


## a strip of sawn rods round a field: brass, bone, ebony, red wood
static func _khatam(q: Cd, g: float, u0: float, y0: float, u1: float, y1: float, b: float) -> void:
	var k := 0.165 / b
	var z := 0.002
	var w := u1 - u0
	var h := y1 - y0
	for e: Array in [[u0, y0, u1, y0 + b, w], [u0, y1 - b, u1, y1, w]]:
		_pic(q, "bo.khat", g, e[0], e[1], e[2], e[3], z, Rect2(0.0, 0.0, float(e[4]) * k, 0.165))
	for u: float in [u0, u1 - b]:
		var x0 := minf(g * u, g * (u + b))
		q.piece_of("bo.khat", Vector3(x0 + b, y0 + b, z), Vector3(x0 + b, y1 - b, z), Vector3(x0, y1 - b, z), Vector3(x0, y0 + b, z), Rect2(0.0, 0.0, (h - b * 2.0) * k, 0.165))


## leather over wool, nailed down along its edge
static func _stuffed(q: Cd, key: String, g: float, u0: float, y0: float, u1: float, y1: float) -> void:
	var nx := 7
	var ny := maxi(7, roundi((y1 - y0) / 0.07))
	var rows: Array = []
	for i in ny + 1:
		var row := PackedVector3Array()
		var v := float(i) / ny
		for j in nx + 1:
			var u := float(j) / nx
			var e := minf(minf(u, 1.0 - u) * (u1 - u0), minf(v, 1.0 - v) * (y1 - y0))
			var up := 0.016 * smoothstep(0.0, 0.075, e) * (1.0 + 0.16 * sin(u * 9.0 + v * 5.0) * sin(v * 14.0 + 1.0))
			row.append(Vector3(g * lerpf(u0, u1, u), lerpf(y0, y1, v), 0.002 + up))
		rows.append(row)
	q.sheet(key, rows, false, 1.0 if g > 0.0 else -1.0)
	var n := maxi(4, roundi((u1 - u0) / 0.06))
	for j in n:
		for y: float in [y0 + 0.012, y1 - 0.012]:
			_nail(q, "brass", g * lerpf(u0, u1, (j + 0.5) / n), y, 0.004, 0.0085, 0.007)
	n = maxi(6, roundi((y1 - y0) / 0.06))
	for j in n:
		for u: float in [u0 + 0.012, u1 - 0.012]:
			_nail(q, "brass", g * u, lerpf(y0, y1, (j + 0.5) / n), 0.004, 0.0085, 0.007)


## a leaf, from its axis (x 0) toward the middle of the door: s -1 the left one as the room sees it. fa: the face it shows the room, fb the one behind
static func _leaf(s: float, W: float, H: float, foot: float, foot2: float, fa: Array, fb: Array, meets: bool, lip := false) -> Cd:
	var q := Cd.new()
	var core := T * 0.5 - R
	var wood := "wal" if not (fa[0] in ["plank", "stud", "clad"] and fb[0] in ["plank", "stud", "clad"]) else "oak.d"
	var x0 := minf(0.0, -s * W)
	q.bx(wood, x0, 0.0, -core - 0.001, x0 + W, H, core + 0.001, 0.0, "")
	q.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, core)))
	_face(q, fa, -s, W, H, foot, foot2, meets, s > 0.0)
	q.pop()
	q.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -core)))
	_face(q, fb, s, W, H, foot, foot2, meets, s > 0.0)
	q.pop()
	if lip:      # the one that shuts last has a lath along its edge: nobody looks through between them
		q.bx(wood, minf(-s * (W - 0.012), -s * (W + 0.013)), 0.02, -T * 0.5 - 0.007, maxf(-s * (W - 0.012), -s * (W + 0.013)), H - 0.02, -T * 0.5 + 0.001, 0.002, "")
	return q


# ------------------------------------------------------------------ what stands still
## posts, a lintel with the shoes in it, a threshold, and over them what fills the arch: a fan of coloured glass, or boards
static func _still(d: Dictionary, wood: String, glass: bool) -> Cd:
	var q := Cd.new()
	var line: PackedVector2Array = d["line"]
	var hl: float = d["hl"]
	var xh: float = d["xh"]
	var zh: float = d["zh"]
	var z1 := zh - T * 0.5 - 0.004
	var z0 := z1 - POST
	var zb := zh + T * 0.5 + 0.006
	var half := func(y: float) -> float: return Cd._across_y(line, clampf(y, 0.01, float(d["h"]) - 0.01)).y
	var lean: float = d["foot"]
	var ys := [0.0]
	if str(d["head"]) in ["flat", "trap"]:
		ys.append(hl)
	else:
		var sp: float = minf(hl, float(d["h"]) - Cd.rise_of(str(d["head"]), float(half.call(0.0)) * 2.0))
		for j in 5:
			ys.append(lerpf(sp, hl, j / 4.0))
	for s: float in [-1.0, 1.0]:
		for j in ys.size() - 1:
			var a: float = ys[j]
			var b: float = ys[j + 1]
			if b - a < 1e-4:
				continue
			var ia := s * (xh - LAP + lean * (1.0 - a / hl))
			var ib := s * (xh - LAP + lean * (1.0 - b / hl))
			var oa: float = s * (float(half.call(a)) + 0.004)
			var ob: float = s * (float(half.call(b)) + 0.004)
			q.quad(wood, Vector3(ia, a, z0), Vector3(oa, a, z0), Vector3(ob, b, z0), Vector3(ib, b, z0), Vector3.FORWARD)
			q.quad(wood, Vector3(ia, a, z1), Vector3(oa, a, z1), Vector3(ob, b, z1), Vector3(ib, b, z1), Vector3.BACK)
			q.quad(wood, Vector3(ia, a, z0), Vector3(ia, a, z1), Vector3(ib, b, z1), Vector3(ib, b, z0), Vector3(-s, 0, 0))
	var flat: bool = str(d["head"]) in ["flat", "trap"]
	var yt: float = float(d["h"]) + 0.004 if flat else hl + 0.095
	var wide: float = float(half.call(hl - LAP)) + 0.006
	var from := q.buf(wood).v.size()
	q.bx(wood, -wide, hl - LAP, z0 - 0.004, wide, yt, z1, 0.0, "ew" + ("t" if flat else ""))
	q.bx(wood, -wide, hl + 0.007, z1, wide, yt, zb, 0.0, "ewn" + ("t" if flat else ""))
	_turned(q, wood, from)
	q.bx("brass" if wood == "wal" else wood, -float(d["hw"]) - lean - 0.01, 0.0, zh - 0.034, float(d["hw"]) + lean + 0.01, 0.0115, zh + 0.034, 0.003, "bew")
	if flat:
		return q
	# the arch over it
	var arc := PackedVector2Array([Vector2(-float(half.call(yt)), yt)])
	for p in line:
		if p.y > yt + 0.004:
			arc.append(p)
	arc.append(Vector2(float(half.call(yt)), yt))
	var inn := Cd.grow(arc, -0.042, false)
	for p in inn.size():
		inn[p].y = maxf(inn[p].y, yt)
	var out := Cd.grow(arc, 0.004, false)
	var mid := Vector2(0.0, yt + 0.1)
	for j in arc.size() - 1:
		q.quad(wood, Vector3(inn[j].x, inn[j].y, z0), Vector3(out[j].x, out[j].y, z0), Vector3(out[j + 1].x, out[j + 1].y, z0), Vector3(inn[j + 1].x, inn[j + 1].y, z0), Vector3.FORWARD)
		q.quad(wood, Vector3(inn[j].x, inn[j].y, zb), Vector3(out[j].x, out[j].y, zb), Vector3(out[j + 1].x, out[j + 1].y, zb), Vector3(inn[j + 1].x, inn[j + 1].y, zb), Vector3.BACK)
		var n := (mid - (inn[j] + inn[j + 1]) * 0.5).normalized()
		q.quad(wood, Vector3(inn[j].x, inn[j].y, z0), Vector3(inn[j].x, inn[j].y, zb), Vector3(inn[j + 1].x, inn[j + 1].y, zb), Vector3(inn[j + 1].x, inn[j + 1].y, z0), Vector3(n.x, n.y, 0))
	var zm := (z0 + zb) * 0.5
	if not glass:
		q.plate(wood, inn, zm + 0.012)
		q.plate(wood, inn, zm - 0.012, {"back": true})
		return q
	q.plate("gl.fan", inn, zm + 0.003)
	q.plate("gl.fan", inn, zm - 0.003, {"back": true})
	var top := -INF
	for p in inn:
		top = maxf(top, p.y)
	var c := Vector2(0.0, yt)
	var n := 5 if float(d["hw"]) < 0.75 else 7
	var ring := Cd.scaled(inn, 0.46, c)
	for j in range(1, n):      # its bars go out like the ribs of a fan, from a small arch in its foot
		var t := PI * j / n
		var dir := Vector2(cos(t), sin(t))
		var ends := [c, c]
		var lines := [ring, inn]
		for e in 2:
			var l: PackedVector2Array = lines[e]
			for i in l.size() - 1:
				var hit: Variant = Geometry2D.segment_intersects_segment(c, c + dir * 9.0, l[i], l[i + 1])
				if hit != null:
					ends[e] = hit
		q.push(Transform3D(Basis(Vector3.BACK, t), Vector3(c.x, c.y, zm)))
		q.bx(wood, c.distance_to(ends[0]), -0.008, -0.013, c.distance_to(ends[1]) + 0.01, 0.008, 0.013, 0.0, "ew")
		q.pop()
	var r2 := Cd.grow(ring, -0.016, false)
	for j in ring.size() - 1:
		for e: float in [-1.0, 1.0]:
			q.quad(wood, Vector3(r2[j].x, maxf(r2[j].y, yt), zm + 0.013 * e), Vector3(ring[j].x, ring[j].y, zm + 0.013 * e), Vector3(ring[j + 1].x, ring[j + 1].y, zm + 0.013 * e), Vector3(r2[j + 1].x, maxf(r2[j + 1].y, yt), zm + 0.013 * e), Vector3(0, 0, e))
		for l: PackedVector2Array in [ring, r2]:
			var m := (mid - (l[j] + l[j + 1]) * 0.5).normalized() * (1.0 if l == r2 else -1.0)
			q.quad(wood, Vector3(l[j].x, maxf(l[j].y, yt), zm - 0.013), Vector3(l[j].x, maxf(l[j].y, yt), zm + 0.013), Vector3(l[j + 1].x, maxf(l[j + 1].y, yt), zm + 0.013), Vector3(l[j + 1].x, maxf(l[j + 1].y, yt), zm - 0.013), Vector3(m.x, m.y, 0))
	return q


static func _rough(f: Array) -> bool:
	return str(f[0]) in ["plank", "stud", "clad"]


## all of a door as parts of the kit: the frame first, then its leaves: [part, axis (in the door's frame), which side, the leaf it hangs on or -1]
static func drawn(d: Dictionary, fa: Array, fb: Array, fr := Transform3D.IDENTITY, op := {}) -> Array:
	var rough := _rough(fa) and _rough(fb)
	if d["jib"]:
		var ax := Transform3D(Basis.IDENTITY, Vector3(-float(d["xh"]), 0.003, d["zh"]))
		var of_it := fr * Transform3D(Basis.IDENTITY, Vector3(op["s"], op.get("y", 0.0), -float(op["deep"]))) * ax
		return [[Cd.new(), Transform3D.IDENTITY, 0.0, -1], [_leaf(-1.0, d["W"], float(d["hl"]) - 0.004, 0.0, 0.0, ["none"], fb, true), ax, -1.0, -1], [_wall_leaf(fr, op), ax, -1.0, -1, of_it.affine_inverse()]]
	var wood := "wal"
	if rough:
		wood = "oak.d"
	elif "tin" in [str(fa[0]), str(fb[0])]:
		wood = "wd.#a9a69c"
	var out: Array = [[_still(d, wood, not rough), Transform3D.IDENTITY, 0.0, -1]]
	var W: float = d["W"]
	var H: float = float(d["hl"]) - 0.020
	for s: float in ([-1.0] if d["one"] else [-1.0, 1.0]):
		var axis := Transform3D(Basis.IDENTITY, Vector3(s * float(d["xh"]), 0.016, d["zh"]))
		if d["fold"]:
			var L := W * 0.5
			out.append([_leaf(s, L, H, 0.0, 0.0, fa, fb, false), axis, s, -1])
			var p := _leaf(s, L, H, 0.0, 0.0, fa, fb, true, s < 0.0)
			out.append([p, Transform3D(Basis.IDENTITY, Vector3(-s * L, 0, 0)), s, out.size() - 1])
		else:
			out.append([_leaf(s, W, H, d["foot"], float(d["foot"]) if d["one"] else 0.0, fa, fb, true, s < 0.0 and not d["one"]), axis, s, -1])
	return out


## how a leaf stands when its door is open by e (0..1)
static func turned(s: float, e: float, second: bool) -> Transform3D:
	var a := s * PI * 0.5 * e
	if not second:
		return Transform3D(Basis(Vector3.UP, a), Vector3.ZERO)
	var b := Vector3(0, 0, -(T * 0.5 + 0.012))      # (its hinge lies on the leaves' back)
	return Transform3D(Basis.IDENTITY, b) * Transform3D(Basis(Vector3.UP, -2.0 * a), Vector3.ZERO) * Transform3D(Basis.IDENTITY, -b)


# ------------------------------------------------------------------ where they hang
var host: Node3D
var list: Array[Dictionary] = []
var _only := {}                 # two zones -> true: nothing but doors joins them
var _was := Vector3.INF
var _meshes := {}


static func _pair(a: String, b: String) -> String:
	return a + "|" + b if a < b else b + "|" + a


static func _named(a: String, b: String, l: Array) -> bool:
	return (a + ">" + b) in l or (b + ">" + a) in l


## what the zones' builders have cut, by: a zone's name -> the zone. It says which stuffs it will want
func plan(p_host: Node3D, by: Dictionary) -> Array:
	host = p_host
	name = "Doors"
	var rooms: Dictionary = Plan.by_id(host.get("rooms"))
	var cut := {}
	for q: Array in Rooms.cut_doors:
		var i := int((q[0] as Dictionary)["i"])
		if not cut.has(i):
			cut[i] = {}
		if not (cut[i] as Dictionary).has(q[1]):
			cut[i][q[1]] = [q[2], q[3]]
	var keys := {}
	for i: int in cut:
		var l: Array = Plan.LINKS[i]
		var a := str(l[1])
		var b := str(l[0])
		if not str(l[6]) in ["door", "secret"] or _named(a, b, OWN):
			continue
		var jib := str(l[6]) == "secret" and not (a in BACK and b in BACK)
		if jib:
			if a in BACK:
				a = str(l[0])
				b = str(l[1])
		elif a in WAYS and not b in WAYS:
			a = str(l[0])
			b = str(l[1])
		if not (cut[i] as Dictionary).has(a):
			jib = false
			var c := a
			a = b
			b = c
		var za: Node3D = by.get(rooms[a]["zone"])
		var zb: Node3D = by.get(rooms[b]["zone"])
		var oa: Dictionary = cut[i][a][1]
		var ob: Dictionary = cut[i][b][1] if (cut[i] as Dictionary).has(b) else {}
		var fa: Array = FACE.get(b, ["plank", "oak"])
		var fb: Array = FACE.get(a, ["plank", "oak"])
		var d := hidden(oa, ob) if jib else shape(oa, ob, _rough(fa) and _rough(fb))
		d.merge({"i": i, "a": a, "b": b, "za": str(rooms[a]["zone"]), "zb": str(rooms[b]["zone"]), "stay": _named(a, b, STAY), "name": [str(rooms[a]["name"]), str(rooms[b]["name"])],
			"xf": za.transform * (cut[i][a][0] as Transform3D) * Transform3D(Basis.IDENTITY, Vector3(oa["s"], oa.get("y", 0.0), -float(oa["deep"]))),
			"zones": [za, zb], "e": -1.0, "to": 0.0, "hand": 0, "left": 0.0, "since": 9.0, "folk": false, "look": randf() * 0.2, "whole": zb != null, "bits": int(za.call("layers")) | (int(zb.call("layers")) if zb != null else 0),
			"parts": drawn(d, fa, fb, cut[i][a][0], oa)}, true)
		for q: Array in d["parts"]:
			for key: String in (q[0] as Cd).bufs:
				keys[key] = true
		list.append(d)
	for l: Array in Plan.LINKS:
		var p := _pair(str(rooms[l[0]]["zone"]), str(rooms[l[1]]["zone"]))
		var ours := str(l[6]) in ["door", "secret"] and not _named(str(l[0]), str(l[1]), OWN)
		_only[p] = bool(_only.get(p, true)) and ours
	return keys.keys()


## and hung, when the stuffs are there
func hang(mats: Object) -> void:
	for d: Dictionary in list:
		var n := Node3D.new()
		n.name = "Door_%s_%s" % [str(d["a"]).replace(".", "_"), str(d["b"]).replace(".", "_")]
		n.transform = d["xf"]
		add_child(n)
		d["node"] = n
		var at: Array = []
		for j in (d["parts"] as Array).size():
			var q: Array = d["parts"][j]
			var h := Node3D.new()
			h.transform = q[1]
			(n if int(q[3]) < 0 else at[int(q[3])][0] as Node3D).add_child(h)
			var turn := Node3D.new()
			h.add_child(turn)
			var m := MeshInstance3D.new()
			m.name = "Frame" if j == 0 else "Leaf%d" % j
			m.mesh = Cd._mesh(q[0], mats, (q[0] as Cd).bufs.keys())
			m.layers = d["bits"]
			m.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
			if q.size() > 4:
				m.transform = q[4]
			turn.add_child(m)
			at.append([turn, float(q[2]), int(q[3]) >= 0, m])
		d["at"] = at
		d["mid"] = (d["xf"] as Transform3D) * Vector3(0, 1.1, d["zh"])
		d.erase("parts")
		var body := AnimatableBody3D.new()      # (solid as long as it is shut; the audits of the ways leave out whatever moves)
		body.sync_to_physics = false
		body.name = "Shut"
		var c := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(float(d["half"]) * 2.0 + 0.06, float(d["hl"]), 0.10)
		c.shape = box
		c.position = Vector3(0, float(d["hl"]) * 0.5, d["zh"])
		body.add_child(c)
		n.add_child(body)
		d["solid"] = c
		if float(d["half"]) - float(d["hw"]) - float(d["foot"]) > 0.05:      # (what stands beside the leaves under an arch)
			var posts := StaticBody3D.new()
			posts.name = "Posts"
			for s: float in [-1.0, 1.0]:
				var p := CollisionShape3D.new()
				var pb := BoxShape3D.new()
				pb.size = Vector3(float(d["half"]) - float(d["hw"]) + 0.03, float(d["hl"]), POST)
				p.shape = pb
				p.position = Vector3(s * (float(d["half"]) + float(d["hw"]) + 0.03) * 0.5, float(d["hl"]) * 0.5, float(d["zh"]) - T * 0.5 - POST * 0.5)
				posts.add_child(p)
			n.add_child(posts)
		_uses(d)
		_stand(d, _by_itself(d))


## the hand can open it from either side, and shut it: one use to each of the two parts of the house, for only one of them may be there to be seen
func _uses(d: Dictionary) -> void:
	var out: Array = []
	for j in 2:
		var z: Node3D = d["zones"][j]
		if z == null or j == 1 and z == d["zones"][0]:
			continue
		out.append(z.call("use", z.transform.affine_inverse() * (d["mid"] as Vector3), "Open the door", func(_c: Variant = null) -> bool: return _hand(d),
			{"id": "door.%d" % int(d["i"]), "hl": "doors/%d" % int(d["i"]), "kind": "use", "reach": 1.9 if d["jib"] else maxf(2.4, _swing(d) + 0.95), "name": "The door", "shapes": (d["at"] as Array).slice(1).map(func(q: Array) -> Node3D: return q[3])}))
	d["uses"] = out


## how far its leaves come out of its plane
static func _swing(d: Dictionary) -> float:
	return float(d["W"]) * (0.5 if d["fold"] else 1.0)


func _hand(d: Dictionary) -> bool:
	d["hand"] = -1 if float(d["to"]) > 0.5 else 1
	d["left"] = 3.5
	d["since"] = 0.0
	return true


## for a picture: the door nearest to p (in the world) is propped open, or no longer
func prop(p: Vector3, open := true) -> String:
	var best: Dictionary = {}
	for d in list:
		if best.is_empty() or (d["mid"] as Vector3).distance_to(p) < (best["mid"] as Vector3).distance_to(p):
			best = d
	best["propped"] = open
	return "%s, %.2f m from there" % [best["mid"], (best["mid"] as Vector3).distance_to(p)]


## how it stands when nobody is about
func _by_itself(d: Dictionary) -> float:
	var h: float = host.get("sim_hour")
	return 1.0 if d["stay"] and d["whole"] and h >= DAY.x and h < DAY.y or d.get("propped", false) else 0.0


func _stand(d: Dictionary, e: float) -> void:
	d["e"] = e
	var k := e * e * (3.0 - 2.0 * e)
	for q: Array in d["at"]:
		if float(q[1]) != 0.0:
			(q[0] as Node3D).transform = turned(q[1], -k if d["jib"] else k, q[2])
	(d["solid"] as CollisionShape3D).disabled = e > 0.35


const FAR := 46.0
func step(dt: float) -> void:
	var feet: Vector3 = host.call("eye_feet")
	var walks: bool = host.get("walk_mode")
	var v := (feet - _was) / maxf(dt, 0.001) if _was.is_finite() and walks else Vector3.ZERO
	_was = feet
	if v.length() > 14.0:      # (set down somewhere else)
		v = Vector3.ZERO
	var news := false
	for d: Dictionary in list:
		var other: Node3D = d["zones"][1]
		var seen: bool = (d["zones"][0] as Node3D).visible or other != null and other.visible
		var n: Node3D = d["node"]
		n.visible = seen
		var away := (d["mid"] as Vector3).distance_to(feet + Vector3(0, 1.1, 0))
		var self_ := _by_itself(d)
		if not seen or away > FAR or not d["whole"]:
			d["hand"] = 0
			d["to"] = self_
			if float(d["e"]) != self_:
				_stand(d, self_)
			continue
		d["since"] = float(d["since"]) + dt
		d["look"] = float(d["look"]) - dt
		if float(d["look"]) <= 0.0:
			d["look"] = 0.2
			d["folk"] = host.call("someone_near", (d["xf"] as Transform3D) * Transform3D(Basis.IDENTITY, Vector3(0, 0, d["zh"])), float(d["hw"]) + 0.12, 1.55)
		var to := self_
		var inv := (d["xf"] as Transform3D).affine_inverse()
		var l := inv * feet - Vector3(0, 0, d["zh"])
		if away < 48.0:      # (whoever holds Alt is told what lies behind it)
			for u: Dictionary in d["uses"]:
				u["name"] = (d["name"] as Array)[1 if l.z > 0.0 else 0]
				u["sub"] = u["name"]
		if walks and away < 12.0:
			var w := inv.basis * v
			var fast := Vector2(w.x, w.z).length()
			var beside := absf(l.x) < float(d["hw"]) + 0.20 and absf(l.y) < 1.6
			var comes := beside and fast > 0.4 and l.z * w.z < 0.0 and absf(w.z) > fast * 0.5 and absf(l.z) < 1.05 + 0.45 * fast
			var lz := -l.z if d["jib"] else l.z
			if d["jib"] and l.z > 0.0:      # (nobody walks through a wall by mistake)
				comes = false
			var within := beside and lz > -0.55 and lz < _swing(d) + 0.45      # (where the leaves go: they never shut on anybody)
			if int(d["hand"]) != 0:
				d["left"] = 3.5 if away < 2.7 else float(d["left"]) - dt
				if away > 9.0 or not d["stay"] and int(d["hand"]) > 0 and float(d["left"]) <= 0.0:
					d["hand"] = 0
			if comes and float(d["since"]) > 0.9:
				d["hand"] = 0
				d["held"] = 1.4
			if within and float(d["e"]) > 0.35:
				d["held"] = maxf(float(d.get("held", 0.0)), 0.7)
			d["held"] = maxf(0.0, float(d.get("held", 0.0)) - dt)
			if int(d["hand"]) != 0:
				to = 1.0 if int(d["hand"]) > 0 else 0.0
			if float(d["held"]) > 0.0:
				to = 1.0
		if d["folk"]:
			to = 1.0
		for u: Dictionary in d["uses"]:
			u["prompt"] = "Shut the door" if to > 0.5 else ("Push at the wall" if d["jib"] and l.z > 0.0 else "Open the door")
		if to != float(d["to"]):
			d["to"] = to
			if away < 26.0:
				host.call("sound", "door" if to > 0.5 else "shut", host.call("there", d["mid"]), 0.42 if to > 0.5 else 0.30)
		var e: float = d["e"]
		if e != to:
			news = news or e == 0.0
			_stand(d, move_toward(e, to, dt * 1.25))
	if news:
		host.call("_show_neighbours", host.call("eye_at"))


## Which parts of the house are to be drawn because a door is open to them (true), and which need not be though the one we are in looks into them, since every door between is shut (false)
func through(active: String, sees: Array, eye: Vector3) -> Dictionary:
	var out := {}
	var ajar := {}
	for d: Dictionary in list:
		if float(d["e"]) > 0.0 and d["za"] != d["zb"] and (d["mid"] as Vector3).distance_to(eye) < FAR:
			ajar[_pair(d["za"], d["zb"])] = [d["za"], d["zb"]]
	var spec: Dictionary = host.call("_spec", active)
	if not bool(spec.get("out", false)):
		for id: String in sees:
			var p := _pair(active, id)
			if bool(_only.get(p, false)) and not ajar.has(p):
				out[id] = false
	var seen := [active]
	for n in 2:
		var more: Array = []
		for p: String in ajar:
			for j in 2:
				if ajar[p][j] in seen and not ajar[p][1 - j] in seen:
					more.append(ajar[p][1 - j])
		for id: String in more:
			out[id] = true
			seen.append(id)
	return out
