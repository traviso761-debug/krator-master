extends RefCounted
## STRONGBOW ARCOLOGY INTERIOR — THE PLAN AS DATA (2026-12-30).
## Pure geometry & topology records for Strongbow's re-occupied Sultanate levels and lootable Ancient ruins,
## matching the measured open-world shell (settlements/strongbow/SHELL-AS-BUILT.md, scale K = 0.6919444).
## Uses the same interface as sanctum/sn_plan.gd and black_ninth/bn_plan.gd so sanctum.gd, bn_bounce.gd,
## walk_audit.gd, look_audit.gd, and sanctum_walk_test.gd work directly with it.
##
## Coordinate convention (mount-local open-world metres, y = 0 at lobby foot):
##   +x = SOUTH along the scarp face
##   +y = UP over the foot (T3 ring floor = 160.254 m; lip = 622.75 m)
##   +z = WEST out of the cliff face toward the Xanadu plain
## Angles round a terrace: 0 deg = +x (south), 90 deg = +z (west), 180 deg = -x (north), 270 deg = -z (east/rock).
## Every zone builder (sbi_z_*.gd) draws in its zone's own local axes; frames() places every zone accurately
## inside Strongbow's shell at any runtime design_k.

const Sn := preload("res://sanctum/sn_plan.gd")

const SITE := Vector2(1001.47, 1597.91)
const DAY := 90.0                      # high sun: strong morning mirror beam + full afternoon sun on west front
const HOUR := 9.5                      # morning: 9 brink mirrors throwing 72 klx onto the frosted vessel in the Hall

## Measured open-world scale defaults (stand_in_cliff.gd: (1982.0 - 1359.25) / 900.0)
const K_DEFAULT := 0.6919444444
const FOOT_Y := 760.0                  # xa_strongbow_mount.gd FOOT_Y
const FACE_OUT := 26.0                 # xa_strongbow_mount.gd FACE_OUT
const UP_FLOOR := 0.05                 # skin above shell slab (matching sb_rooms.gd)

## Key page-metre anchors (matching sb_rooms.gd & SHELL-AS-BUILT.md)
const T3_PAGE := Vector3(-34.0, 231.6, 83.872)
const LOBBY_PAGE := Vector3(0.0, 0.25, 127.872)
const TERM_PAGE := Vector3(-62.0, 0.25, 75.0)

## Measured T3 shell radii (open-world scene metres, SHELL-AS-BUILT.md §5)
const T3_R_DECK := 48.4
const T3_R_OUT := 39.7
const T3_R_IN := 27.3
const T3_R_CLOISTER := 25.4
const T3_R_COURT := 25.4
const T3_R_LOW_IN := 25.9
const T3_R_LOW_OUT := 42.4
const T3_R_DRUM := 24.9                # burned drums 4.0 and 4.1 inner radius
const T3_WEDGE_0 := 0.66               # wedge 0 centre angle (deg, south)
const T3_WEDGE_STEP := 12.0            # 30 wedges of 12 deg
const T3_Y_RING := 0.0
const T3_Y_COURT := -3.18              # lid of burned drum 4.0 (measured -3.2 m)
const T3_Y_CELLAR := -5.90             # bowl floor beside drum 4.0 outer wall (matches upper plank level -5.95 m)
const T3_Y_40_FLOOR := -19.79          # floor of upper burned drum 4.0 (measured -19.8 m)
const T3_Y_41_LID := -21.87            # ceiling of lower burned drum 4.1
const T3_Y_41_FLOOR := -38.47          # floor of lower burned drum 4.1 (drum height 16.6 m)

## Neck leaning cylinder at T3 court (SHELL-AS-BUILT.md §5: radius 16.6 m, centre at court (0,0), leans +12.8 S, -7.6 E at +3.0 m)
const T3_NECK_R := 16.6

## Lobby & Terminus measured dimensions (open-world metres, SHELL-AS-BUILT.md §2)
const LOBBY_R := 41.5                  # 83 m across
const LOBBY_CORE_R := 9.7              # 19.4 m across
const LOBBY_H := 25.8
const TERM_STAND_LEN := 79.7           # P x -62 to -177.24 -> 79.7 m standing
const TERM_CRUSH_LEN := 52.0           # crushed-end delve reach beyond last lamp
const TERM_HALF_W := 24.0              # 48 m wide

## Maximum permitted Y for any Sultanate lived-in room (owner ruling: Xanadu uses up to T3, never above T3!)
const MAX_LIVED_Y := 172.0             # T3 ring floor (160.25) + Hall dome crown (~10.5 m)

## Zones in canonical order
const ORDER := ["t3", "burned", "lobby", "terminus"]

## Visibility joints between adjacent zones (checked by host _show_neighbours)
const JOINTS := [
	["t3", "burned", 18.0, [Vector3(-23.53, 154.35, 108.9)]],      # Devisers' cellar hole into Burned Run
	["burned", "t3", 18.0, [Vector3(-23.53, 154.35, 108.9)]],
	["lobby", "terminus", 42.0, [Vector3(-42.9, 1.8, 77.9)]],      # West passage between Lobby and Terminus Hall
	["terminus", "lobby", 42.0, [Vector3(-42.9, 1.8, 77.9)]],
]

## Zone environment & lighting metadata (every zone declares explicit `gif` per light.md!)
const ZONES := {
	"t3": {
		"title": "Terrace Three · The Rare Devisers",
		"sub": "Outcasts above, a garden between, burnt rooms beneath, and a house with the only sun.",
		"grammar": "xanadu_scrap",
		"hour": 9.5,
		"exp": 1.0,
		"amb": 0.08,
		"ambc": Color(0.54, 0.62, 0.78),
		"fog": 2.2,
		"gif": 0.14,
		"sky": true,
		"sees": ["burned"],
		"lux": 850,
		"rev": [0.55, 0.16],
		"bounces": 20,
	},
	"burned": {
		"title": "The Burned Run",
		"sub": "Hinges in pairs in the ash. One white stack that did not burn.",
		"grammar": "ruin_delve",
		"hour": 9.5,
		"exp": 1.0,
		"eye": 1.35,
		"amb": 0.015,
		"ambc": Color(0.32, 0.36, 0.44),
		"fog": 4.2,
		"gif": 0.10,
		"sky": false,
		"sees": ["t3"],
		"lux": 12,
		"rev": [0.92, 0.42],
		"bounces": 18,
	},
	"lobby": {
		"title": "The Grand Lobby · The Foot",
		"sub": "A ring of daylight, a stripe of hands, and a stair that stops in the air.",
		"grammar": "xanadu_scrap",
		"hour": 15.5,
		"exp": 1.0,
		"amb": 0.07,
		"ambc": Color(0.58, 0.64, 0.74),
		"fog": 2.6,
		"gif": 0.14,
		"sky": true,
		"sees": ["terminus"],
		"lux": 420,
		"rev": [0.82, 0.32],
		"bounces": 22,
	},
	"terminus": {
		"title": "The Terminus Hall",
		"sub": "Caravans camped on the platforms of a line that died. Beyond the last lamp, the wreck.",
		"grammar": "ruin_delve",
		"hour": 15.5,
		"exp": 1.0,
		"eye": 1.25,
		"amb": 0.025,
		"ambc": Color(0.40, 0.44, 0.52),
		"fog": 2.8,
		"gif": 0.12,
		"sky": false,
		"sun": false,
		"sees": ["lobby"],
		"lux": 90,
		"rev": [0.88, 0.38],
		"bounces": 18,
	},
}


static func page_to_mount(p: Vector3, k := K_DEFAULT, lip_y := 622.75, dz := FACE_OUT - 31.876 * K_DEFAULT) -> Vector3:
	return Vector3(p.x * k, lip_y + (p.y - 900.0) * k, dz + (p.z + 31.876) * k)


## Zone origin transforms in mount-local coordinates (y = 0 at lobby foot).
## When mounted in xa_strongbow_mount.gd, pass the live design_k / sb_lip_y - FOOT_Y / design_z so rooms
## match the scaled shell to the millimetre.
static func frames(k := K_DEFAULT, lip_over_foot := 900.0 * K_DEFAULT, dz := FACE_OUT - 31.876 * K_DEFAULT) -> Dictionary:
	var t3_o := page_to_mount(T3_PAGE, k, lip_over_foot, dz) + Vector3(0.0, UP_FLOOR, 0.0)
	var lob_o := page_to_mount(LOBBY_PAGE, k, lip_over_foot, dz) + Vector3(0.0, UP_FLOOR, 0.0)
	var trm_o := page_to_mount(TERM_PAGE, k, lip_over_foot, dz) + Vector3(0.0, UP_FLOOR, 0.0)
	return {
		"t3": Transform3D(Basis.IDENTITY, t3_o),
		"burned": Transform3D(Basis.IDENTITY, t3_o),
		"lobby": Transform3D(Basis.IDENTITY, lob_o),
		"terminus": Transform3D(Basis.IDENTITY, trm_o),
	}


static func joint(a: String, b: String) -> Array:
	for q: Array in JOINTS:
		if q[0] == a and q[1] == b:
			return q
	return []


static func rect(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return Sn.rect(x0, z0, x1, z1)


static func ngon(n: int, r: float, first_deg := 0.0, c := Vector2.ZERO) -> PackedVector2Array:
	return Sn.ngon(n, r, first_deg, c)


static func area(p: PackedVector2Array) -> float:
	return Sn.area(p)


static func world_poly(r: Dictionary, fr: Dictionary) -> PackedVector2Array:
	return Sn.world_poly(r, fr)


## Angle in radians for T3 wedge index `w` (centre of wedge `w`, or boundary `w - 0.5`).
## 0 deg = +x (south), 90 deg = +z (west/plain), 180 deg = -x (north), 270 deg = -z (east/rock).
static func wedge_rad(w: float) -> float:
	return deg_to_rad(T3_WEDGE_0 + w * T3_WEDGE_STEP)


static func polar(r: float, deg: float) -> Vector2:
	var a := deg_to_rad(deg)
	return Vector2(cos(a) * r, sin(a) * r)


## Annular sector polygon between wedge indices [w0, w1] (inclusive wedge span w0-0.5 .. w1+0.5) and radii [r0, r1].
## Slight angular inset `pad_deg` keeps adjacent rooms cleanly separated by partition wall thickness.
static func arc_poly(w0: float, w1: float, r0: float, r1: float, segs_per_wedge := 2, pad_deg := 0.25) -> PackedVector2Array:
	var a0 := T3_WEDGE_0 + (w0 - 0.5) * T3_WEDGE_STEP + pad_deg
	var a1 := T3_WEDGE_0 + (w1 + 0.5) * T3_WEDGE_STEP - pad_deg
	var n := maxi(2, int(round((w1 - w0 + 1.0) * float(segs_per_wedge))))
	var out := PackedVector2Array()
	for i in range(n + 1):
		var a := lerpf(a0, a1, float(i) / float(n))
		out.append(polar(r0, a))
	for i in range(n, -1, -1):
		var a := lerpf(a0, a1, float(i) / float(n))
		out.append(polar(r1, a))
	return out


## Exact rooms table. Each room has: id, zone, name, y (local), h, poly (local Vector2), state ("lived"|"ruin"|"delve"),
## open (bool, optional), density (m2/prop), deep (wall backing depth for audit).
static func rooms() -> Array:
	var R: Array = []
	var add := func(id: String, zone: String, name: String, y: float, h: float, poly: PackedVector2Array, o := {}) -> void:
		var r := {"id": id, "zone": zone, "name": name, "y": y, "h": h, "poly": poly, "state": "lived", "density": 10.0, "deep": 0.22}
		r.merge(o, true)
		R.append(r)

	# ================================================================== ZONE 1: T3 & THE RARE DEVISERS GUILDHOUSE
	# Open western deck before the Scrap Xanadu arcade (wedges 0..17; ceiling height bounded to T3 cornice)
	add.call("t3.deck", "t3", "The Western Deck", 0.0, 7.5, arc_poly(0, 17, T3_R_OUT + 0.35, T3_R_DECK - 0.3, 1, 0.1), {"open": true, "density": 40.0})
	# Ring floor (y = 0.0, radii 27.45..39.45; clear height 2.9..4.6 m, Hall dome 9.6 m)
	var ri := T3_R_IN + 0.25
	var ro := T3_R_OUT - 0.25
	add.call("t3.way", "t3", "The South Way Through", 0.0, 3.0, arc_poly(0, 0, ri, ro), {"density": 30.0})
	add.call("t3.guard", "t3", "The Garrison Permit Post", 0.0, 3.0, arc_poly(1, 2, ri, ro), {"density": 12.0})
	add.call("t3.gate", "t3", "The Licence Gate", 0.0, 4.4, arc_poly(3, 3, ri, ro), {"density": 8.0})
	add.call("t3.sort", "t3", "The Sorting Floor", 0.0, 4.5, arc_poly(4, 4, ri, ro), {"density": 5.5})
	add.call("t3.assay", "t3", "The Assay Hall", 0.0, 4.5, arc_poly(5, 5, ri, ro), {"density": 7.0})
	add.call("t3.reg", "t3", "The Register", 0.0, 4.5, arc_poly(6, 6, ri, ro), {"density": 6.5})
	add.call("t3.hall", "t3", "The Hall of the Device", 0.0, 9.6, arc_poly(7, 8, ri, ro), {"density": 18.0})
	add.call("t3.vit", "t3", "The Vitrines", 0.0, 4.5, arc_poly(9, 9, ri, ro), {"density": 7.5})
	add.call("t3.work", "t3", "The Devising Workshop", 0.0, 4.5, arc_poly(10, 11, ri, ro), {"density": 6.0})
	add.call("t3.factor", "t3", "The Factor's Room", 0.0, 4.5, arc_poly(12, 12, ri, ro), {"density": 8.0})
	add.call("t3.tea", "t3", "The Millstone Tea House", 0.0, 4.4, arc_poly(13, 14, ri, ro), {"density": 8.0})
	add.call("t3.toll", "t3", "The Lift Crew & Toll", 0.0, 4.4, arc_poly(15, 17, ri, ro), {"density": 10.0})
	# Ruin beyond the last lamp (wedges 18..24 gutted open shell; 25..29 dark under outcasts' drum)
	add.call("t3.gutted", "t3", "The Gutted Arc", 0.0, 2.9, arc_poly(18, 24, ri, ro), {"state": "ruin", "density": 50.0})
	# East cloister (covered walk with taut cable balustrade, overlooking sunken garden)
	add.call("t3.cloister", "t3", "The Garden Cloister", 0.0, 3.8, arc_poly(1, 17, T3_R_CLOISTER + 0.15, T3_R_IN - 0.15, 1, 0.1), {"open": true, "density": 35.0})
	# Sunken garden on lid of burned drum 4.0 (y = -3.18, west crescent clear of leaning neck r = 16.6)
	add.call("t3.garden", "t3", "The Sunken Garden", T3_Y_COURT, 10.5, arc_poly(2, 16, T3_NECK_R + 0.6, T3_R_COURT - 0.2, 2, 0.2), {"open": true, "density": 14.0})
	# Lower storey of Rare Devisers Guildhouse (y = -3.18, flush with garden, h = 2.95 m under ring floor slab!)
	var lri := T3_R_LOW_IN + 0.25
	var lro := T3_R_LOW_OUT - 1.2
	add.call("t3.lo_store", "t3", "The Sealed Store", T3_Y_COURT, 2.95, arc_poly(4, 5, lri, lro), {"density": 9.0})
	add.call("t3.lo_arch", "t3", "The Archive of Old Books", T3_Y_COURT, 2.95, arc_poly(6, 6, lri, lro), {"density": 7.0})
	add.call("t3.lo_members", "t3", "The Members' Hall & Kitchen", T3_Y_COURT, 2.95, arc_poly(7, 8, lri, lro), {"density": 8.0})
	add.call("t3.lo_strong", "t3", "The Strongroom", T3_Y_COURT, 2.95, arc_poly(9, 9, lri, lro), {"density": 6.5})
	add.call("t3.lo_beds", "t3", "The Apprentices' Dormitory", T3_Y_COURT, 2.95, arc_poly(10, 12, lri, lro), {"density": 6.5})
	# The Cellar in the saucer bowl beneath wedges 7..9 (y = -5.90, h = 2.55 m, hugging drum 4.0's outer wall!)
	add.call("t3.cellar", "t3", "The Cellar", T3_Y_CELLAR, 2.55, arc_poly(7, 9, T3_R_LOW_IN + 0.15, 34.5), {"density": 10.0})

	# ================================================================== ZONE 2: THE BURNED RUN (DELVE #6: DRUMS 4.0 & 4.1)
	# All 8 cells strictly inside drum radius 24.9 m (R_DRUM)
	# Upper Burned Drum 4.0 (y = -19.79 .. -3.18)
	# 1. Plank bridge from Devisers' cellar door (west r=24.8, z=+24.8) straight east into white stack (r=3.0)
	add.call("brn.entry", "burned", "The Planks Over the Well", T3_Y_CELLAR, 2.6, rect(-1.4, 3.2, 1.4, 24.7), {"state": "delve", "density": 30.0})
	# 2. The intact 6-floor white Ancient stack top (r=3.0, did not burn; table + inverted cup + vessel ring)
	add.call("brn.stack_top", "burned", "The Stack That Did Not Burn", T3_Y_CELLAR, 2.6, ngon(16, 2.95), {"state": "delve", "density": 10.0})
	# 3. Upper ash floor & hinge mounds (drum 4.0 floor y = -19.79; reached down white stack's internal spiral stair)
	add.call("brn.ash_ring", "burned", "The Ash of the Doors", T3_Y_40_FLOOR, 13.5, ngon(24, 24.2), {"state": "delve", "density": 24.0})
	# Lower Burned Drum 4.1 (y = -38.47 .. -21.87; reached via rope through fire-breached floor hole at (0, 6.5))
	# 4. Rope landing chamber in lower burned drum (safe solid centre pier)
	add.call("brn.low_land", "burned", "The Hearth of the Fire", T3_Y_41_FLOOR, 15.8, ngon(12, 8.2), {"state": "delve", "density": 16.0})
	# 5. The Charred Crust Span (direct west bridge over ash pit: 95 kg weight-breaking floor crust! Chalk mark: I)
	add.call("brn.crust_way", "burned", "The Charred Span", T3_Y_41_FLOOR, 4.2, rect(-2.2, 8.5, 2.2, 17.8), {"state": "delve", "density": 25.0})
	# 6. The Choke-Air Gallery (NW arc: stale bad-air pocket; oil flame burns low before choking; Devisers' mask passes)
	add.call("brn.bad_air", "burned", "The Stale Gallery", T3_Y_41_FLOOR, 4.2, arc_poly(9.0, 13.0, 15.2, 23.8, 2, 0.2), {"state": "delve", "density": 20.0})
	# 7. The Gihon Refuge Vault (deepest chamber: Gihon silver/bronze hoard + rare cold-cell under 1 glowing strip!)
	add.call("brn.hoard", "burned", "The Refuge Hoard", T3_Y_41_FLOOR, 4.4, arc_poly(14.0, 18.0, 15.2, 23.8, 2, 0.2), {"state": "delve", "density": 12.0})
	# 8. The Intact Stone Rib Return (SE outer concrete rib rated 240 kg — barred from outside, unlatched from inside!)
	add.call("brn.rib_bypass", "burned", "The Stone Rib Way", T3_Y_41_FLOOR, 4.2, arc_poly(19.0, 26.0, 15.2, 23.8, 2, 0.2), {"state": "delve", "density": 30.0})

	# ================================================================== ZONE 3: THE GRAND LOBBY BAZAAR (FOOT)
	# Round floor 83 m across (r = 41.2), core 19.4 m across (r = 9.7), roof 25.8 m
	add.call("lob.floor", "lobby", "The Lobby Bazaar", 0.0, 25.2, ngon(24, LOBBY_R - 0.5), {"ring": ngon(24, LOBBY_CORE_R + 0.3), "density": 16.0})
	add.call("lob.gal1", "lobby", "First Gallery · The Devisers' Window", 6.23, 5.2, ngon(24, LOBBY_R - 0.8), {"ring": ngon(24, 30.2), "density": 12.0})
	add.call("lob.stair", "lobby", "The Great Stair & Gap", 0.0, 25.2, rect(-24.0, -24.0, 24.0, 24.0), {"open": true, "ring": ngon(16, 1.0), "density": 40.0})

	# ================================================================== ZONE 4: TERMINUS HALL & CRUSHED-END DELVE #1
	# Local frame at eastern mouth (-62, 0.25, 75 page); standing hall extends along -x (north/west along face: wait -x is north!)
	# In Strongbow mount frame: +x = south, -x = north. Terminus runs from P x -62 to -177.24 (standing = 79.7 m in -x),
	# and crushed end continues from -79.7 to -131.7 m in -x!
	add.call("trm.hall", "terminus", "The Terminus Platforms", 0.0, 14.0, rect(-TERM_STAND_LEN, -TERM_HALF_W + 0.8, -0.5, TERM_HALF_W - 0.8), {"density": 22.0})
	add.call("trm.crushed_1", "terminus", "Under the Fallen Hull", 0.0, 5.4, rect(-TERM_STAND_LEN - 18.0, -10.0, -TERM_STAND_LEN - 0.5, 10.0), {"state": "delve", "density": 18.0})
	add.call("trm.crushed_2", "terminus", "The Shifting Ribs", 0.0, 4.6, rect(-TERM_STAND_LEN - 36.0, -9.0, -TERM_STAND_LEN - 18.5, 9.0), {"state": "delve", "density": 18.0})
	add.call("trm.locker", "terminus", "The Carters' Carriage", 0.0, 4.0, rect(-TERM_STAND_LEN - 50.0, -7.5, -TERM_STAND_LEN - 36.5, 7.5), {"state": "delve", "density": 10.0})

	return R


## Links between rooms. Every border between `lived` and `ruin`/`delve` MUST carry `"lamp": true` (Rule 1: The Last Lamp).
const LINKS := [
	# T3 public ring & Devisers upper floor
	{"a": "t3.deck", "b": "t3.way", "kind": "open", "w": 4.2, "h": 3.0},
	{"a": "t3.deck", "b": "t3.guard", "kind": "door", "w": 1.6, "h": 2.6},
	{"a": "t3.deck", "b": "t3.gate", "kind": "door", "w": 2.6, "h": 3.2},
	{"a": "t3.deck", "b": "t3.sort", "kind": "door", "w": 3.0, "h": 3.2},
	{"a": "t3.deck", "b": "t3.reg", "kind": "open", "w": 1.6, "h": 2.4},       # deck declaration window + side door
	{"a": "t3.deck", "b": "t3.hall", "kind": "door", "w": 3.4, "h": 3.6},
	{"a": "t3.deck", "b": "t3.vit", "kind": "door", "w": 2.0, "h": 2.8},
	{"a": "t3.deck", "b": "t3.tea", "kind": "door", "w": 2.4, "h": 3.0},
	{"a": "t3.deck", "b": "t3.toll", "kind": "door", "w": 2.0, "h": 2.8},
	{"a": "t3.gate", "b": "t3.sort", "kind": "door", "w": 1.8, "h": 2.8},
	{"a": "t3.sort", "b": "t3.assay", "kind": "door", "w": 1.8, "h": 2.8},
	{"a": "t3.assay", "b": "t3.reg", "kind": "door", "w": 1.8, "h": 2.8},
	{"a": "t3.reg", "b": "t3.hall", "kind": "door", "w": 2.2, "h": 3.0},
	{"a": "t3.hall", "b": "t3.vit", "kind": "door", "w": 2.2, "h": 3.0},
	{"a": "t3.vit", "b": "t3.work", "kind": "door", "w": 1.8, "h": 2.8},
	{"a": "t3.work", "b": "t3.factor", "kind": "door", "w": 1.4, "h": 2.6},
	{"a": "t3.factor", "b": "t3.tea", "kind": "door", "w": 1.4, "h": 2.6},
	{"a": "t3.tea", "b": "t3.toll", "kind": "door", "w": 1.6, "h": 2.6},
	# Border to T3 gutted ruin arc: Tended Last Lamp at wedge 17/18!
	{"a": "t3.toll", "b": "t3.gutted", "kind": "gate", "w": 2.0, "h": 2.6, "lamp": true},
	# Cloister & Sunken Garden links
	{"a": "t3.way", "b": "t3.cloister", "kind": "open", "w": 2.4, "h": 3.0},
	{"a": "t3.gate", "b": "t3.cloister", "kind": "door", "w": 1.6, "h": 2.6},
	{"a": "t3.hall", "b": "t3.cloister", "kind": "door", "w": 2.4, "h": 3.0},
	{"a": "t3.work", "b": "t3.cloister", "kind": "door", "w": 1.6, "h": 2.6},
	{"a": "t3.tea", "b": "t3.cloister", "kind": "door", "w": 1.8, "h": 2.6},
	{"a": "t3.cloister", "b": "t3.garden", "kind": "stair", "w": 2.2, "h": 3.2},
	# Lower storey of Devisers Guildhouse (y = -3.18, flush with garden)
	{"a": "t3.garden", "b": "t3.lo_members", "kind": "door", "w": 2.4, "h": 2.5},
	{"a": "t3.garden", "b": "t3.lo_store", "kind": "door", "w": 1.8, "h": 2.5},
	{"a": "t3.garden", "b": "t3.lo_beds", "kind": "door", "w": 1.6, "h": 2.5},
	{"a": "t3.lo_store", "b": "t3.lo_arch", "kind": "door", "w": 1.4, "h": 2.4},
	{"a": "t3.lo_arch", "b": "t3.lo_members", "kind": "door", "w": 1.6, "h": 2.4},
	{"a": "t3.lo_members", "b": "t3.lo_strong", "kind": "door", "w": 1.4, "h": 2.4},
	{"a": "t3.lo_strong", "b": "t3.lo_beds", "kind": "door", "w": 1.4, "h": 2.4},
	# Strongroom hatch & stair down to the Cellar (y = -5.90)
	{"a": "t3.lo_strong", "b": "t3.cellar", "kind": "stair", "w": 1.4, "h": 2.3},
	# Border from Cellar into Burned Run Delve #6: Tended Cellar Lamp!
	{"a": "t3.cellar", "b": "brn.entry", "kind": "door", "w": 1.4, "h": 2.2, "lamp": true},

	# Burned Run (Delve #6) internal links
	{"a": "brn.entry", "b": "brn.stack_top", "kind": "bridge", "w": 2.0, "h": 2.5},
	{"a": "brn.stack_top", "b": "brn.ash_ring", "kind": "stair", "w": 1.4, "h": 2.3},
	{"a": "brn.ash_ring", "b": "brn.low_land", "kind": "lift", "w": 1.6, "h": 2.4},     # rope haul down floor hole
	{"a": "brn.low_land", "b": "brn.crust_way", "kind": "open", "w": 2.8, "h": 3.4},
	{"a": "brn.crust_way", "b": "brn.bad_air", "kind": "open", "w": 2.8, "h": 3.4},
	{"a": "brn.bad_air", "b": "brn.hoard", "kind": "door", "w": 1.8, "h": 2.6},
	{"a": "brn.hoard", "b": "brn.rib_bypass", "kind": "door", "w": 1.8, "h": 2.6},       # unlatched from inside!
	{"a": "brn.rib_bypass", "b": "brn.low_land", "kind": "open", "w": 2.4, "h": 3.2},

	# Foot: Lobby <-> Terminus <-> Crushed-End Delve #1
	{"a": "lob.floor", "b": "lob.gal1", "kind": "stair", "w": 2.4, "h": 3.2},
	{"a": "lob.floor", "b": "lob.stair", "kind": "stair", "w": 3.2, "h": 3.6},
	{"a": "lob.floor", "b": "t3.deck", "kind": "lift", "w": 2.6, "h": 3.0},             # L1 + L2 lift spine link
	{"a": "lob.floor", "b": "trm.hall", "kind": "open", "w": 6.0, "h": 5.0},
	# Border from Terminus platforms into Crushed-End Delve #1: Tended Last Lamp!
	{"a": "trm.hall", "b": "trm.crushed_1", "kind": "breach", "w": 2.6, "h": 2.8, "lamp": true},
	{"a": "trm.crushed_1", "b": "trm.crushed_2", "kind": "breach", "w": 2.2, "h": 2.6},
	{"a": "trm.crushed_2", "b": "trm.locker", "kind": "door", "w": 1.4, "h": 2.3},
]


## Headless plan audit (Step 3 gate):
##   1. Every room fits inside its measured shell envelope (T3 rings, lower hollow, burned drums r<=24.9, lobby r<=41.5).
##   2. Zero 3D room volume overlaps.
##   3. Nobody in Xanadu (`state == "lived"`) above T3 (MAX_LIVED_Y).
##   4. Every border between `lived` and `ruin`/`delve` has a tended lamp (`lamp: true`).
##   5. Every link has width >= 0.9 m and height >= 2.1 m, and every room is reachable and returnable from `lob.floor`.
static func audit() -> Dictionary:
	var fr := frames()
	var rs := rooms()
	var faults: Array = []
	var byid := {}
	for r: Dictionary in rs:
		byid[r["id"]] = r
		var f: Transform3D = fr[r["zone"]]
		var y0: float = f.origin.y + float(r["y"])
		var y1: float = y0 + float(r["h"])
		var wp := world_poly(r, fr)
		r["_wp"] = wp
		r["_y0"] = y0
		r["_y1"] = y1
		if float(r["h"]) < 2.2:
			faults.append("%s: ceiling too low (%.2f m)" % [r["id"], r["h"]])
		# Ruling: nobody in Xanadu above T3
		if str(r["state"]) == "lived" and y1 > MAX_LIVED_Y:
			faults.append("%s: lived-in room rises above T3 (y1=%.2f > %.1f)" % [r["id"], y1, MAX_LIVED_Y])
		# Shell containment checks (in local zone axes)
		var poly: PackedVector2Array = r["poly"]
		if r["zone"] == "burned":
			for p: Vector2 in poly:
				if p.length() > T3_R_DRUM + 0.05:
					faults.append("%s: corner %.1f,%.1f exceeds burned drum shell radius %.1f" % [r["id"], p.x, p.y, T3_R_DRUM])
					break
		elif r["zone"] == "t3" and not bool(r.get("open", false)):
			var r_max := T3_R_LOW_OUT if float(r["y"]) < -1.0 else T3_R_OUT
			var r_min := T3_R_LOW_IN if float(r["y"]) < -1.0 else T3_R_IN
			for p: Vector2 in poly:
				var rad := p.length()
				if rad > r_max + 0.1 or rad < r_min - 0.1:
					faults.append("%s: corner r=%.2f outside T3 shell band [%.1f, %.1f]" % [r["id"], rad, r_min, r_max])
					break
		elif r["zone"] == "lobby" and not bool(r.get("open", false)):
			for p: Vector2 in poly:
				if p.length() > LOBBY_R + 0.1:
					faults.append("%s: corner r=%.2f outside lobby rotunda %.1f" % [r["id"], p.length(), LOBBY_R])
					break

	# Room overlap check (non-ring, non-open rooms)
	for i in rs.size():
		for j in range(i + 1, rs.size()):
			var a: Dictionary = rs[i]
			var b: Dictionary = rs[j]
			if minf(float(a["_y1"]), float(b["_y1"])) - maxf(float(a["_y0"]), float(b["_y0"])) < 0.05:
				continue
			if a.has("ring") or b.has("ring"):
				continue
			var ar := 0.0
			for q: PackedVector2Array in Geometry2D.intersect_polygons(a["_wp"], b["_wp"]):
				ar += area(q)
			if ar > 0.6:
				faults.append("%s and %s share %.2f m2 of plan at overlapping height" % [a["id"], b["id"], ar])

	# Link validity, Last Lamp border rule, and reachability
	var go := {}
	var borders := 0
	for l: Dictionary in LINKS:
		if not byid.has(l["a"]) or not byid.has(l["b"]):
			faults.append("link references unknown room: %s -> %s" % [l["a"], l["b"]])
			continue
		if float(l["w"]) < 0.9 or float(l["h"]) < 2.1:
			faults.append("%s -> %s: opening too narrow/low (%.2f x %.2f)" % [l["a"], l["b"], l["w"], l["h"]])
		var sa := str((byid[l["a"]] as Dictionary)["state"])
		var sb := str((byid[l["b"]] as Dictionary)["state"])
		if (sa == "lived") != (sb == "lived"):
			borders += 1
			if not bool(l.get("lamp", false)):
				faults.append("border %s (%s) <-> %s (%s) lacks a tended Last Lamp" % [l["a"], sa, l["b"], sb])
		(go.get_or_add(l["a"], []) as Array).append(l["b"])
		if not bool(l.get("one", false)):
			(go.get_or_add(l["b"], []) as Array).append(l["a"])

	var seen := _flood("lob.floor", go)
	for r: Dictionary in rs:
		if not seen.has(r["id"]):
			faults.append("%s: unreachable from lob.floor" % r["id"])
		elif not _flood(r["id"], go).has("lob.floor"):
			faults.append("%s: no way back out to lob.floor" % r["id"])

	return {"rooms": rs.size(), "links": LINKS.size(), "borders": borders, "faults": faults}


static func _flood(from: String, go: Dictionary) -> Dictionary:
	var seen := {from: true}
	var q: Array = [from]
	while not q.is_empty():
		for n: String in (go.get(q.pop_back(), []) as Array):
			if not seen.has(n):
				seen[n] = true
				q.append(n)
	return seen
