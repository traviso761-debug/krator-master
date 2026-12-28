extends RefCounted
## THE XANADU LONG-TAIL FERRY (2026-12-04; the owner: the Lake Erehwon ferry must be a Xanadui craft, a purpose-built
## Godot-native long-tail-style ferry). The lake's scheduled run between the quays (godot/xsphere/xs_ride.gd), built
## procedurally here, with no .glb and no paid calls, and bound in RideCars.WATERCRAFT_SPECS as `xanadu_longtail_ferry`
## (the drive a salvaged engine) and `xanadu_longtail_ferry_sweep` (the same silhouette with a long stern sweep).
##
## THE CRAFT, after Thai long-tail boats dressed as Xanadu (kits/ringsea 62, 67 and 79's palette: maroon, saffron, gold,
## turquoise, lapis): a long, narrow, low hull of 15 m by 2.5 m drawing 0.5 m, its sheer rising to a tall, raked bow post;
## the post lacquered maroon, wrapped in saffron, turquoise, gold and lapis cloth, a gilt eight-spoked wheel on each side
## (the Xanadui script's full stop and the carrack's sail wheel), a gilt flame finial, ribbons and garlands of marigold
## and jasmine hung from it. The hull painted in bands along the sheer (tarred bottom, turquoise, saffron, gold, maroon)
## under a gilt wale. A flat striped canopy on lacquered posts over most of the length (headroom 2.45 m over the floor),
## cross benches either side of an aisle, fore and aft of an open mid-deck where the party stands and fights, with a
## hinged gangway on the starboard (+x) side of it. At the stern the long-tail drive on its pivot: an engine-keeper's
## salvaged engine with a long trailing shaft and a propeller, or, in the sweep variant (the owner's pick, 2026-12-04), a
## long sculling sweep with three oarsmen aft, each pulling a pair of oars from a raised thwart.
##
## THE FRAME (RideCars's watercraft frame): metres, +z the bow, +x starboard, y 0 the waterline, the keel at -DRAFT.
## Faces are wound clockwise seen from outside (Godot's front: cross(v1 - v0, v2 - v0) . n < 0, `inverted()` counts
## the rest: 0). Every surface a core/materials library set at metre scale on shaders/vessel_triplanar(_2s).gdshader
## (object space: the paint does not swim as the boat sails), tints linear (sRGB hex converted), normalised by the set's
## own mean so a grey base takes the paint's true colour. No text: the wheel is the only mark.
##   B.build("engine"|"sweep") -> {"proto": Node3D, "shapes": [{shape, transform}]}  (RideCars._ensure_hull_entry's entry)
##   B.SPEC_ENGINE / B.SPEC_SWEEP      the numbers RideCars.WATERCRAFT_SPECS takes (deck, helm, passengers, pivots, bounds)
##   B.inverted(variant)               faces wound against their normals (0)
##   B.deck_half_width(z, y)           the inner half-breadth of the hull at (z, y): what the deck colliders follow
## Pivots (RideCars._step_watercraft_hull drives them from set_time): Pivot_LongtailDrive (yaw: steering, or sculling for
## the sweep), Pivot_Propeller (spins about the shaft, engine only), Pivot_Garland_0..2 and Pivot_Ribbons (sway),
## Pivot_Gangway (lowered at a stop, raised under way), and in the sweep variant Pivot_Oar_<0..2>_<P|S> (the oarsmen's oars,
## posed from the `row` clip's palm path at the hull's row_t; SPEC_SWEEP["rowers"] seats their figures: see ROW_Z).

const SHADER := preload("res://shaders/vessel_triplanar.gdshader")
const SHADER_2S := preload("res://shaders/vessel_triplanar_2s.gdshader")

const ZS := -7.4             # the transom
const ZB := 7.6              # the stem head (the post rises and rakes forward of it)
const Z_MID := -0.5          # the widest station
const BEAM := 2.5
const DRAFT := 0.5
const TH := 0.05             # the planking
const DECK_Y := 0.10         # the floorboards' top
const FLOOR_Z0 := -7.0
const FLOOR_Z1 := 5.0        # the forward bulkhead; the foredeck covers the bow beyond it
const MID_Z := 2.25          # the open mid-deck: |z| < MID_Z, no benches
const AISLE := 0.40          # half the aisle between the bench halves
const BENCH_Z := [-2.7, -3.5, -4.3, -5.1, 2.7, 3.5]
const SEAT_Y := 0.47         # the bench's top over the floor (the rowers' thwarts too: a centimetre under the seated clips' own)
const POSTS_Z := [-5.9, -4.32, -2.0, 2.0, 3.95]   # the aft middle post between the second and third rowers' tholes
const CANOPY_Z0 := -6.15
const CANOPY_Z1 := 4.65
const CANOPY_HALF := 1.33
const CANOPY_EDGE_Y := 2.55  # 2.45 m over the floor at the edge, more under the crown
const CANOPY_CROWN := 0.22
const GANG_SIDE := 1.0       # the boarding side: starboard
const GANG_HALF := 0.5       # the gap in the side's rail round z 0
const GANG_LEN := 1.6
const RAIL_H := 1.15         # the side colliders over the floor (the gunwale is 0.6 m: a walker is kept aboard)
const DRIVE_Z := -7.15
const SHAFT_END := Vector3(0.0, -1.40, -4.55)   # the propeller, in the drive pivot's frame
const SWEEP_END := Vector3(0.0, -1.45, -4.6)

## THE OARSMEN (the sweep variant; the owner, 2026-12-04: "give it some oarmen"). Three scullers aft of the mid-deck, each
## on a centreline thwart over a raised footboard, facing aft, pulling a pair of oars on thole pins in rowlock blocks on the
## gunwale. They play the character rig's `row` clip (core/charactermodels/tools/trade_clips.py `row`: 2.2 s a stroke);
## the oars are posed from that clip's palm path, so the hands stay on the handles when the figure's clip is held at the
## hull's `row_t` (row_clip_time). The footboard is raised (row_up) so the clip's hands, low over the lap, sit above the
## thole by what the oar's outboard needs to put the blade under water at the finish.
const ROW_Z := [-2.75, -3.75, -4.75]   # the rowers' origins (their feet's floor) along the centreline; they face aft (-z)
const ROW_CYCLE := 2.2                # the clip's stroke
const ROW_REST_T := 1.47              # held here at a stop: the recovery, the hands low, the blades clear of the water
const THOLE_BACK := 0.135             # the thole is this far aft of the rower's origin: the middle of the hands' travel
const OAR_RATIO := 2.5                # outboard (thole to the blade's middle) over inboard (palm to thole)
const BLADE_DEEP := -0.12             # the blade's middle at the finish, under the waterline (the blade 0.15 m wide)
const SEAT_TOP := 0.47                # the thwart's top over the rower's origin (the clip's hips 0.61-0.62 over it)
const PALM_YMAX_R := 0.815            # the right palm's highest over the origin (the tables' highest)
const PALM_YMAX_L := 0.870            # the left palm's: the clip holds it 5 cm higher
## the palms (between the wrist and the middle knuckle) of the `row` clip in the figure's frame (it faces +z), 24 samples
## over the stroke, the mean of mpfb_male and mpfb_female (each within 4.1 cm of it;
## tests/character/sitter_feet_test.gd holds them to it). Re-probe if the clip is rebaked, or KCharTread seats either of them otherwise.
const PALM_R := [Vector3(-0.205, 0.710, 0.305), Vector3(-0.206, 0.710, 0.300), Vector3(-0.208, 0.711, 0.286),
	Vector3(-0.210, 0.714, 0.262), Vector3(-0.212, 0.723, 0.224), Vector3(-0.216, 0.733, 0.182), Vector3(-0.217, 0.751, 0.130),
	Vector3(-0.217, 0.773, 0.074), Vector3(-0.217, 0.792, 0.027), Vector3(-0.217, 0.806, -0.009), Vector3(-0.217, 0.815, -0.030),
	Vector3(-0.217, 0.814, -0.036), Vector3(-0.217, 0.767, -0.036), Vector3(-0.217, 0.720, -0.036), Vector3(-0.217, 0.716, -0.030),
	Vector3(-0.217, 0.713, -0.009), Vector3(-0.217, 0.708, 0.027), Vector3(-0.217, 0.700, 0.074), Vector3(-0.215, 0.699, 0.123),
	Vector3(-0.213, 0.701, 0.172), Vector3(-0.211, 0.701, 0.218), Vector3(-0.209, 0.703, 0.256), Vector3(-0.207, 0.707, 0.282),
	Vector3(-0.206, 0.709, 0.299)]
const PALM_L := [Vector3(0.206, 0.745, 0.346), Vector3(0.206, 0.746, 0.341), Vector3(0.208, 0.749, 0.326),
	Vector3(0.210, 0.757, 0.298), Vector3(0.212, 0.767, 0.262), Vector3(0.215, 0.783, 0.215), Vector3(0.214, 0.806, 0.157),
	Vector3(0.214, 0.828, 0.102), Vector3(0.214, 0.847, 0.054), Vector3(0.214, 0.861, 0.019), Vector3(0.214, 0.870, -0.003),
	Vector3(0.214, 0.869, -0.008), Vector3(0.214, 0.822, -0.008), Vector3(0.214, 0.775, -0.008), Vector3(0.214, 0.771, -0.003),
	Vector3(0.214, 0.768, 0.019), Vector3(0.214, 0.763, 0.054), Vector3(0.214, 0.756, 0.102), Vector3(0.215, 0.747, 0.157),
	Vector3(0.213, 0.743, 0.210), Vector3(0.211, 0.743, 0.255), Vector3(0.209, 0.743, 0.295), Vector3(0.207, 0.743, 0.324),
	Vector3(0.206, 0.745, 0.340)]
const OAR_PIVOTS := ["Pivot_Oar_0_P", "Pivot_Oar_0_S", "Pivot_Oar_1_P", "Pivot_Oar_1_S", "Pivot_Oar_2_P", "Pivot_Oar_2_S"]

const NZ := 64               # stations along the hull
const TS := [0.0, 0.15, 0.30, 0.45, 0.62, 0.67, 0.72, 0.76, 0.80, 0.84, 0.88, 0.94, 1.0]

## name -> [library set, metres a repeat, sRGB tint or -1, how much of it, metal, two-sided, grain along z]
const MATS := {
	"bottom": ["wood.tarred", 1.6, 0x2a2018, 0.55, 0.0, false, 1.0],
	"turq": ["wood.painted", 1.4, 0x1f9aa8, 1.0, 0.0, false, 1.0],
	"saffron": ["wood.painted", 1.4, 0xe89a2a, 1.0, 0.0, false, 1.0],
	"gold_band": ["wood.painted", 1.4, 0xd8a838, 1.0, 0.0, false, 1.0],
	"maroon": ["wood.painted", 1.4, 0x6a1a24, 1.0, 0.0, false, 1.0],
	"lapis": ["wood.painted", 1.4, 0x1e3f8a, 1.0, 0.0, false, 1.0],
	"inner": ["wood.timber", 1.6, -1, 0.0, 0.0, false, 1.0],
	"floor": ["wood.old_wooden_floor_02", 1.6, -1, 0.0, 0.0, false, 0.0],
	"rail": ["wood.lacquer", 1.2, -1, 0.0, 0.0, false, 1.0],
	"oar": ["wood.timber", 1.2, -1, 0.0, 0.0, false, 1.0],
	"gilt": ["metal.gilt.leaf", 0.6, -1, 0.0, 0.9, false, 0.0],
	"bronze": ["metal.bronze", 0.6, -1, 0.0, 0.8, false, 0.0],
	"iron": ["metal.iron.pitted", 0.8, -1, 0.0, 0.6, false, 0.0],
	"steel": ["metal.steel.brushed", 0.8, -1, 0.0, 0.8, false, 0.0],
	"engine_paint": ["metal.painted.chipped", 0.8, 0x1f9aa8, 0.85, 0.15, false, 0.0],
	"cl_maroon": ["cloth.canvas", 1.0, 0x7a1a24, 1.0, 0.0, true, 0.0],
	"cl_saffron": ["cloth.canvas", 1.0, 0xe89a2a, 1.0, 0.0, true, 0.0],
	"cl_turq": ["cloth.canvas", 1.0, 0x2aa5a0, 1.0, 0.0, true, 0.0],
	"cl_gold": ["cloth.canvas", 1.0, 0xe0b040, 1.0, 0.0, true, 0.0],
	"cl_lapis": ["cloth.canvas", 1.0, 0x1e3f8a, 1.0, 0.0, true, 0.0],
	"cl_white": ["cloth.canvas", 1.0, 0xf4efe4, 1.0, 0.0, true, 0.0],
	"marigold": ["cloth.velvet", 0.25, 0xf07a10, 1.0, 0.0, false, 0.0],
	"marigold2": ["cloth.velvet", 0.25, 0xf4b41a, 1.0, 0.0, false, 0.0],
	"jasmine": ["cloth.velvet", 0.25, 0xf6f0e0, 1.0, 0.0, false, 0.0],
}
const STRIPES := ["cl_maroon", "cl_saffron", "cl_turq", "cl_gold", "cl_lapis", "cl_gold", "cl_turq", "cl_saffron", "cl_maroon"]
const WRAPS := ["cl_saffron", "cl_turq", "cl_gold", "cl_lapis", "cl_saffron", "cl_turq"]
const RIBBONS := ["cl_saffron", "cl_turq", "cl_maroon", "cl_gold", "cl_lapis", "cl_white"]

## the numbers RideCars.WATERCRAFT_SPECS takes (bounds_whd measured from the mesh by the test: tests/xa_longtail_ferry_test.gd)
const PAX := [
	Vector3(-0.55, DECK_Y, -1.7), Vector3(0.55, DECK_Y, -1.7), Vector3(-0.55, DECK_Y, -0.55), Vector3(0.55, DECK_Y, -0.55),
	Vector3(-0.55, DECK_Y, 0.55), Vector3(0.55, DECK_Y, 0.55), Vector3(-0.55, DECK_Y, 1.7), Vector3(0.55, DECK_Y, 1.7),
]
const SPEC_ENGINE := {
	"native": "xa_longtail_ferry", "variant": "engine", "culture": "xanadu",
	"factions": ["xanadu", "erewhon"],
	"bounds_whd": [2.905, 4.782, 20.23], "draft_m": DRAFT, "deck_y": DECK_Y,
	"hull_len_m": 15.0, "beam_m": BEAM,
	"helm_offset": Vector3(0.0, DECK_Y, -6.3),
	"passenger_offsets": PAX,
	"deck": {"x": 0.95, "z": MID_Z, "y": DECK_Y},
	"gangway": {"side": 1.0, "z": 0.0, "half": GANG_HALF},
	"speed_mps": 7.0, "turn_rate_rad_s": 0.5,
	"slots": [], "default_slots": [],
	"pivots": ["Pivot_LongtailDrive", "Pivot_Propeller", "Pivot_Garland_0", "Pivot_Garland_1", "Pivot_Garland_2",
		"Pivot_Ribbons", "Pivot_Gangway"],
	## seats on the benches (bench_seats("engine"), checked by tests/xa_longtail_oars_test.gd): XaLongtailFerry.sit_on(fig, seat)
	"bench_seats": [
		{"seat": Vector3(-0.6830, 0.57, -2.70), "yaw": 0.0000, "clip": "ual_sit"},
		{"seat": Vector3(0.6830, 0.57, -2.70), "yaw": 0.0000, "clip": "ual_sit_talk"},
		{"seat": Vector3(-0.6368, 0.57, -3.50), "yaw": 0.0000, "clip": "ual_sit"},
		{"seat": Vector3(0.6368, 0.57, -3.50), "yaw": 0.0000, "clip": "ual_sit_talk"},
		{"seat": Vector3(-0.5660, 0.57, -4.30), "yaw": 0.0000, "clip": "ual_sit"},
		{"seat": Vector3(0.5660, 0.57, -4.30), "yaw": 0.0000, "clip": "ual_sit_talk"},
		{"seat": Vector3(-0.5600, 0.57, -5.10), "yaw": 0.2618, "clip": "ual_sit"},
		{"seat": Vector3(0.5600, 0.57, -5.10), "yaw": -0.2618, "clip": "ual_sit_talk"},
		{"seat": Vector3(-0.5600, 0.57, 2.70), "yaw": 0.3491, "clip": "ual_sit"},
		{"seat": Vector3(0.5600, 0.57, 2.70), "yaw": -0.3491, "clip": "ual_sit_talk"},
		{"seat": Vector3(-0.5600, 0.57, 3.50), "yaw": 0.6981, "clip": "ual_sit"},
		{"seat": Vector3(0.5600, 0.57, 3.50), "yaw": -0.6981, "clip": "ual_sit_talk"},
	],
}
const SPEC_SWEEP := {
	"native": "xa_longtail_ferry", "variant": "sweep", "culture": "xanadu",
	"factions": ["xanadu", "erewhon"],
	"bounds_whd": [7.560, 4.801, 20.199], "draft_m": DRAFT, "deck_y": DECK_Y,
	"hull_len_m": 15.0, "beam_m": BEAM,
	"helm_offset": Vector3(0.0, DECK_Y, -6.3),
	"passenger_offsets": PAX,
	"deck": {"x": 0.95, "z": MID_Z, "y": DECK_Y},
	"gangway": {"side": 1.0, "z": 0.0, "half": GANG_HALF},
	"speed_mps": 3.0, "turn_rate_rad_s": 0.35,
	"slots": [], "default_slots": [],
	"pivots": ["Pivot_LongtailDrive", "Pivot_Garland_0", "Pivot_Garland_1", "Pivot_Garland_2", "Pivot_Ribbons", "Pivot_Gangway",
		"Pivot_Oar_0_P", "Pivot_Oar_0_S", "Pivot_Oar_1_P", "Pivot_Oar_1_S", "Pivot_Oar_2_P", "Pivot_Oar_2_S"],
	## the oarsmen (seat = seat(k), checked by tests/xa_longtail_oars_test.gd): a figure stands its origin on `seat`, turned `yaw` (aft), plays `clip`, held each frame at
	## row_clip_time(hull) (`fig.player.seek(t, true)`) so its hands stay on the oars
	"rowers": [{"seat": Vector3(0.0, 0.3953, -2.75), "yaw": PI, "clip": "row"},
		{"seat": Vector3(0.0, 0.4462, -3.75), "yaw": PI, "clip": "row"},
		{"seat": Vector3(0.0, 0.5147, -4.75), "yaw": PI, "clip": "row"}],
	"row_cycle_s": ROW_CYCLE,
	## seats on the benches (bench_seats("sweep"), checked by tests/xa_longtail_oars_test.gd): XaLongtailFerry.sit_on(fig, seat)
	"bench_seats": [
		{"seat": Vector3(-0.5600, 0.57, 2.70), "yaw": 0.3491, "clip": "ual_sit"},
		{"seat": Vector3(0.5600, 0.57, 2.70), "yaw": -0.3491, "clip": "ual_sit_talk"},
		{"seat": Vector3(-0.5600, 0.57, 3.50), "yaw": 0.6981, "clip": "ual_sit"},
		{"seat": Vector3(0.5600, 0.57, 3.50), "yaw": -0.6981, "clip": "ual_sit_talk"},
	],
}

static var _mats := {}
static var _tex := {}
static var _mean := {}
static var _built := {}
static var _extra := {}


class Surf:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var i := PackedInt32Array()


static func _s(g: Dictionary, m: String) -> Surf:
	if not g.has(m):
		g[m] = Surf.new()
	return g[m]


# ---------------------------------------------------------------------------------------------------------- the hull's lines
static func half_beam(z: float) -> float:
	if z >= Z_MID:
		var f := clampf((z - Z_MID) / (ZB - Z_MID), 0.0, 1.0)
		return BEAM * 0.5 * pow(maxf(1.0 - pow(f, 1.7), 0.0), 0.85)
	var a := clampf((Z_MID - z) / (Z_MID - ZS), 0.0, 1.0)
	return BEAM * 0.5 * (1.0 - 0.62 * pow(a, 2.4))


static func sheer(z: float) -> float:
	if z >= Z_MID:
		return 0.72 + 1.08 * pow(clampf((z - Z_MID) / (ZB - Z_MID), 0.0, 1.0), 2.4)
	return 0.72 + 0.30 * pow(clampf((Z_MID - z) / (Z_MID - ZS), 0.0, 1.0), 2.0)


static func keel(z: float) -> float:
	if z >= Z_MID:
		return -DRAFT + 0.75 * pow(clampf((z - Z_MID) / (ZB - Z_MID), 0.0, 1.0), 2.5)
	return -DRAFT + 0.35 * pow(clampf((Z_MID - z) / (Z_MID - ZS), 0.0, 1.0), 3.0)


## the outer skin at station z, girth t (0 the keel, 1 the sheer), side s (+1 starboard)
static func section(z: float, t: float, s: float) -> Vector3:
	var k := keel(z)
	var h := sheer(z)
	var x := half_beam(z) * pow(sin(t * PI * 0.5), 0.85)
	var y := k + (h - k) * (1.0 - cos(t * PI * 0.5))
	return Vector3(s * x, y, z)


## the outer half-breadth at height y (clamped to the section), and the inner one (less the planking)
static func outer_half_width(z: float, y: float) -> float:
	var k := keel(z)
	var h := sheer(z)
	var c := clampf(1.0 - (y - k) / maxf(h - k, 1e-4), 0.0, 1.0)
	var t := acos(c) * 2.0 / PI
	return half_beam(z) * pow(sin(t * PI * 0.5), 0.85)


static func deck_half_width(z: float, y: float) -> float:
	return maxf(outer_half_width(z, y) - TH, 0.0)


static func _z_at(i: int) -> float:
	return ZS + (ZB - ZS) * float(i) / float(NZ)


# ---------------------------------------------------------------------------------------------------------- primitives
## a triangle wound clockwise against `n` (Godot's front face)
static func _tri(S: Surf, a: int, b: int, c: int, n: Vector3) -> void:
	if (S.v[b] - S.v[a]).cross(S.v[c] - S.v[a]).dot(n) < 0.0:
		S.i.append_array([a, b, c])
	else:
		S.i.append_array([a, c, b])


## a quad with a normal at each corner (smooth surfaces)
static func _quad(g: Dictionary, m: String, p: Array, nn: Array) -> void:
	var S := _s(g, m)
	var b := S.v.size()
	for k in 4:
		S.v.append(p[k])
		S.n.append(nn[k])
	var n0: Vector3 = (nn[0] as Vector3) + (nn[1] as Vector3) + (nn[2] as Vector3) + (nn[3] as Vector3)
	_tri(S, b, b + 1, b + 2, n0)
	_tri(S, b, b + 2, b + 3, n0)


## a flat polygon, its normal turned away from `inside` (a fan from its centre)
static func _face(g: Dictionary, m: String, pts: Array, inside: Vector3) -> void:
	var c := Vector3.ZERO
	for p: Vector3 in pts:
		c += p
	c /= float(pts.size())
	var n := Vector3.ZERO
	for k in pts.size():
		n += ((pts[k] as Vector3) - c).cross((pts[(k + 1) % pts.size()] as Vector3) - c)
	if n.length() < 1e-9:
		return
	n = n.normalized()
	if n.dot(c - inside) < 0.0:
		n = -n
	var S := _s(g, m)
	var b := S.v.size()
	S.v.append(c)
	S.n.append(n)
	for p: Vector3 in pts:
		S.v.append(p)
		S.n.append(n)
	for k in pts.size():
		_tri(S, b, b + 1 + k, b + 1 + (k + 1) % pts.size(), n)


## a box round centre c, size sz, turned by basis bs
static func _box(g: Dictionary, m: String, c: Vector3, sz: Vector3, bs := Basis.IDENTITY) -> void:
	var h := sz * 0.5
	var P: Array = []
	for q: Array in [[-1, -1, -1], [1, -1, -1], [1, 1, -1], [-1, 1, -1], [-1, -1, 1], [1, -1, 1], [1, 1, 1], [-1, 1, 1]]:
		P.append(c + bs * Vector3(float(q[0]) * h.x, float(q[1]) * h.y, float(q[2]) * h.z))
	for f: Array in [[0, 1, 2, 3], [4, 5, 6, 7], [0, 1, 5, 4], [3, 2, 6, 7], [0, 3, 7, 4], [1, 2, 6, 5]]:
		_face(g, m, [P[f[0]], P[f[1]], P[f[2]], P[f[3]]], c)


## a tube along pts (radius a float or an Array a radius a point), its ends capped
static func _tube(g: Dictionary, m: String, pts: Array, r, sides: int = 8, cap: bool = true) -> void:
	var n := pts.size()
	if n < 2:
		return
	var rings: Array = []
	var prev_u := Vector3.ZERO
	for k in n:
		var p: Vector3 = pts[k]
		var tg: Vector3 = ((pts[mini(k + 1, n - 1)] as Vector3) - (pts[maxi(k - 1, 0)] as Vector3)).normalized()
		var u: Vector3
		if k == 0:
			u = (Vector3.UP if absf(tg.dot(Vector3.UP)) < 0.9 else Vector3.RIGHT).cross(tg).normalized()
		else:
			u = (prev_u - tg * prev_u.dot(tg)).normalized()
		prev_u = u
		var w := tg.cross(u).normalized()
		var rk: float = float((r as Array)[k]) if r is Array else float(r)
		var ring: Array = []
		for j in sides:
			var a := TAU * float(j) / float(sides)
			var d := u * cos(a) + w * sin(a)
			ring.append([p + d * rk, d])
		rings.append(ring)
	for k in n - 1:
		for j in sides:
			var j2 := (j + 1) % sides
			var A: Array = rings[k][j]
			var B: Array = rings[k][j2]
			var C: Array = rings[k + 1][j2]
			var D: Array = rings[k + 1][j]
			_quad(g, m, [A[0], B[0], C[0], D[0]], [A[1], B[1], C[1], D[1]])
	if cap:
		for e: int in [0, n - 1]:
			var pr: Array = []
			for j in sides:
				pr.append(rings[e][j][0])
			var other: Vector3 = pts[1] if e == 0 else pts[n - 2]
			_face(g, m, pr, other)


## a small sphere (a garland's flower, a hub)
static func _ball(g: Dictionary, m: String, c: Vector3, r: float, seg: int = 6, rings: int = 4) -> void:
	var S := _s(g, m)
	var b := S.v.size()
	for a in rings + 1:
		var th := PI * float(a) / float(rings)
		for k in seg + 1:
			var ph := TAU * float(k) / float(seg)
			var d := Vector3(sin(th) * cos(ph), cos(th), sin(th) * sin(ph))
			S.v.append(c + d * r)
			S.n.append(d)
	for a in rings:
		for k in seg:
			var i0 := b + a * (seg + 1) + k
			var i1 := i0 + 1
			var i2 := i0 + seg + 2
			var i3 := i0 + seg + 1
			var nm := (S.n[i0] + S.n[i1] + S.n[i2] + S.n[i3])
			if (S.v[i1] - S.v[i0]).cross(S.v[i2] - S.v[i0]).length() > 1e-10:
				_tri(S, i0, i1, i2, nm)
			if (S.v[i2] - S.v[i0]).cross(S.v[i3] - S.v[i0]).length() > 1e-10:
				_tri(S, i0, i2, i3, nm)


## a flat ribbon along pts, `width` across `side` (a cloth sheet: the two-sided shader shows its back)
static func _ribbon(g: Dictionary, m: String, pts: Array, width: float, side: Vector3) -> void:
	for k in pts.size() - 1:
		var a: Vector3 = pts[k]
		var b: Vector3 = pts[k + 1]
		var nn := (b - a).cross(side).normalized()
		var h := side.normalized() * width * 0.5
		_quad(g, m, [a - h, a + h, b + h, b - h], [nn, nn, nn, nn])


## Catmull-Rom through control points, `per` samples a span
static func _spline(cp: Array, per: int) -> Array:
	var out: Array = []
	for k in cp.size() - 1:
		var p0: Vector3 = cp[maxi(k - 1, 0)]
		var p1: Vector3 = cp[k]
		var p2: Vector3 = cp[k + 1]
		var p3: Vector3 = cp[mini(k + 2, cp.size() - 1)]
		for j in per:
			var t := float(j) / float(per)
			out.append(0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t * t + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t * t * t))
	out.append(cp[-1])
	return out


## the eight-spoked wheel (the Xanadui full stop), its axis `ax`, centre c, radius R
static func _wheel(g: Dictionary, m: String, c: Vector3, ax: Vector3, R: float) -> void:
	var u := (Vector3.UP if absf(ax.dot(Vector3.UP)) < 0.9 else Vector3.FORWARD).cross(ax).normalized()
	var w := ax.cross(u).normalized()
	var rim: Array = []
	for k in 25:
		var a := TAU * float(k) / 24.0
		rim.append(c + (u * cos(a) + w * sin(a)) * R)
	_tube(g, m, rim, R * 0.09, 6, false)
	for k in 8:
		var a := TAU * float(k) / 8.0
		var d := u * cos(a) + w * sin(a)
		_tube(g, m, [c + d * R * 0.18, c + d * R * 0.98], R * 0.045, 5, false)
		_ball(g, m, c + d * R * 1.12, R * 0.08, 6, 4)
	_tube(g, m, [c - ax * R * 0.12, c + ax * R * 0.12], R * 0.2, 10, true)


# ---------------------------------------------------------------------------------------------------------- the pieces
static func _hull(g: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		var P: Array = []
		var N: Array = []
		for i in NZ + 1:
			var row: Array = []
			for t: float in TS:
				row.append(section(_z_at(i), t, s))
			P.append(row)
		for i in NZ + 1:
			var nrow: Array = []
			for j in TS.size():
				var dz: Vector3 = (P[mini(i + 1, NZ)][j] as Vector3) - (P[maxi(i - 1, 0)][j] as Vector3)
				var dt: Vector3 = (P[i][mini(j + 1, TS.size() - 1)] as Vector3) - (P[i][maxi(j - 1, 0)] as Vector3)
				var n := dz.cross(dt)
				if n.length() < 1e-8:
					n = Vector3(s, 0.0, 0.0)
				n = n.normalized()
				# outward: down at the keel, out to the side at the sheer (the section's own girth), so the stem's
				# collapsed stations orient like the rest
				var tj: float = TS[j]
				var outd := Vector3(s * sin(tj * PI * 0.5), -cos(tj * PI * 0.5), 0.0)
				if n.dot(outd) < 0.0:
					n = -n
				nrow.append(n)
			N.append(nrow)
		for i in NZ:
			for j in TS.size() - 1:
				var tm: float = (float(TS[j]) + float(TS[j + 1])) * 0.5
				var m := "bottom" if tm < 0.62 else ("turq" if tm < 0.72 else ("saffron" if tm < 0.80 else ("gold_band" if tm < 0.84 else "maroon")))
				_quad(g, m, [P[i][j], P[i + 1][j], P[i + 1][j + 1], P[i][j + 1]], [N[i][j], N[i + 1][j], N[i + 1][j + 1], N[i][j + 1]])
				# the inside: the outer skin less the planking, seen from within (its lower girth hidden under the floor)
				if j >= 3:
					var q: Array = []
					var qn: Array = []
					var folded := false
					for ij: Array in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]:
						var po: Vector3 = P[ij[0]][ij[1]]
						var no: Vector3 = N[ij[0]][ij[1]]
						var pin := po - no * TH
						if pin.x * s < 0.004:
							folded = true   # (at the stem, under the foredeck: the skin is thinner than the planking)
						q.append(pin)
						qn.append(-no)
					if not folded:
						_quad(g, "inner", q, qn)
		# the gunwale's cap (from the outer top edge to the inner one) and the gilt wale along it
		var top := TS.size() - 1
		var wale: Array = []
		for i in NZ:
			var a: Vector3 = P[i][top]
			var b: Vector3 = P[i + 1][top]
			var ai: Vector3 = a - (N[i][top] as Vector3) * TH
			var bi: Vector3 = b - (N[i + 1][top] as Vector3) * TH
			if signf(ai.x) != s:
				ai.x = 0.0
			if signf(bi.x) != s:
				bi.x = 0.0
			_quad(g, "rail", [a, b, bi, ai], [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
		for i in NZ + 1:
			wale.append((P[i][top] as Vector3) + (N[i][top] as Vector3) * 0.015 + Vector3(0.0, -0.03, 0.0))
		_tube(g, "gilt", wale, 0.032, 6, true)
		# a lapis rubbing strake lower down, along the turquoise band
		var strake: Array = []
		for i in range(2, NZ - 1):
			strake.append((section(_z_at(i), 0.695, s)) + (N[i][5] as Vector3) * 0.012)
		_tube(g, "lapis", strake, 0.018, 5, true)
	# the transom: the stern section closed, painted maroon, a gilt wheel at its middle
	var tr: Array = []
	for t: float in TS:
		tr.append(section(ZS, t, -1.0))
	var rev := TS.duplicate()
	rev.reverse()
	for t: float in rev:
		if t > 0.0:
			tr.append(section(ZS, t, 1.0))
	tr.reverse()
	_face(g, "maroon", tr, Vector3(0.0, 0.4, ZS + 1.0))
	_wheel(g, "gilt", Vector3(0.0, (keel(ZS) + sheer(ZS)) * 0.5 + 0.12, ZS - 0.02), Vector3(0, 0, -1), 0.16)


static func _decks(g: Dictionary) -> void:
	# the floorboards, from the transom to the forward bulkhead
	var nseg := 48
	for k in nseg:
		var z0 := FLOOR_Z0 + (FLOOR_Z1 - FLOOR_Z0) * float(k) / float(nseg)
		var z1 := FLOOR_Z0 + (FLOOR_Z1 - FLOOR_Z0) * float(k + 1) / float(nseg)
		var w0 := deck_half_width(z0, DECK_Y)
		var w1 := deck_half_width(z1, DECK_Y)
		_quad(g, "floor", [Vector3(-w0, DECK_Y, z0), Vector3(w0, DECK_Y, z0), Vector3(w1, DECK_Y, z1), Vector3(-w1, DECK_Y, z1)],
			[Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
	# the stern sole between the floor's end and the transom
	var ws := deck_half_width(FLOOR_Z0, DECK_Y)
	var wt := deck_half_width(ZS + TH, DECK_Y)
	_quad(g, "floor", [Vector3(-wt, DECK_Y, ZS + TH), Vector3(wt, DECK_Y, ZS + TH), Vector3(ws, DECK_Y, FLOOR_Z0), Vector3(-ws, DECK_Y, FLOOR_Z0)],
		[Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
	# the foredeck, just under the sheer from the bulkhead to the stem
	var fz: Array = []
	var nf := 14
	for k in nf + 1:
		fz.append(FLOOR_Z1 + (ZB - 0.12 - FLOOR_Z1) * float(k) / float(nf))
	for k in nf:
		var za: float = fz[k]
		var zb: float = fz[k + 1]
		var ya := sheer(za) - 0.06
		var yb := sheer(zb) - 0.06
		var wa := deck_half_width(za, ya)
		var wb := deck_half_width(zb, yb)
		var nn := (Vector3(0, yb - ya, zb - za)).cross(Vector3(1, 0, 0)).normalized()
		if nn.y < 0.0:
			nn = -nn
		_quad(g, "rail", [Vector3(-wa, ya, za), Vector3(wa, ya, za), Vector3(wb, yb, zb), Vector3(-wb, yb, zb)], [nn, nn, nn, nn])
	# the forward bulkhead, maroon, a gilt wheel on it facing the passengers
	var yf := sheer(FLOOR_Z1) - 0.06
	var wf := deck_half_width(FLOOR_Z1, yf)
	var wd := deck_half_width(FLOOR_Z1, DECK_Y)
	_face(g, "maroon", [Vector3(-wd, DECK_Y, FLOOR_Z1), Vector3(wd, DECK_Y, FLOOR_Z1), Vector3(wf, yf, FLOOR_Z1), Vector3(-wf, yf, FLOOR_Z1)],
		Vector3(0, 0.4, FLOOR_Z1 + 1.0))
	_wheel(g, "gilt", Vector3(0.0, (DECK_Y + yf) * 0.5, FLOOR_Z1 - 0.02), Vector3(0, 0, -1), 0.17)
	# the drive's mount: a knee on the transom and its pin
	var yt := sheer(DRIVE_Z)
	_box(g, "rail", Vector3(0.0, yt - 0.12, DRIVE_Z + 0.05), Vector3(0.36, 0.30, 0.42))
	_tube(g, "bronze", [Vector3(0.0, yt + 0.03, DRIVE_Z), Vector3(0.0, yt + 0.11, DRIVE_Z)], 0.07, 10, true)


## the benches' rows: the sweep variant's oarsmen take the aft ones' place
static func bench_rows(variant: String) -> Array:
	return BENCH_Z.filter(func(z: float) -> bool: return z > 0.0) if variant == "sweep" else BENCH_Z


## SEATED PASSENGERS (2026-12-04; 06: a seated party needs seat points). One seat a bench half, facing the bow, the
## point on the bench's top under the hips. sit_on() puts a figure there by its own hip bone, so every body sits down
## on the plank (a short one's feet hang a little; a tall one's rest on the floor, its hips a few cm high) instead of
## floating as the clip's
## origin on the floor would leave it.
const HIP_OVER := 0.11       # the hip joint over the plank, seated
const SIT_CLIPS := ["ual_sit", "ual_sit_talk"]


const FEET_AHEAD := 0.43    # the seated clips' feet ahead of the hips (ual_sit: 0.36-0.43 to the toes' joint)
const FEET_OUT := 0.36      # the outer foot's outer edge off the hips' line (0.19 to its joint, the shoe beyond it)
const HIP_IN := 0.16        # the hips at least this far onto the plank from the aisle


## Seated bench placement: keeps feet, toes, knees AND long robes/skirts (`seat_clearance` in `kchar_figure.gd` /
## `kchar_skirt.gd`) cleanly above the bench/deck and inside the ferry hull planking.
static func bench_seats(variant: String) -> Array:
	var out: Array = []
	var i := 0
	for z: float in bench_rows(variant):
		for s: float in [-1.0, 1.0]:
			var yt := DECK_Y + SEAT_Y
			var w := deck_half_width(z, yt) - 0.01
			# the bench half's middle, or inboard of it (never off the plank) where the hull is narrow at the floor; and
			# where it is narrower still (the bow) the knees turned toward the aisle, by the least that keeps the feet in
			var x := maxf(minf((AISLE + w) * 0.5, deck_half_width(z + FEET_AHEAD, DECK_Y + 0.05) - FEET_OUT), AISLE + HIP_IN)
			var a := 0.0
			while a < deg_to_rad(40.0) and x - FEET_AHEAD * sin(a) + FEET_OUT > deck_half_width(z + FEET_AHEAD * cos(a), DECK_Y + 0.05):
				a += deg_to_rad(2.5)
			out.append({"seat": Vector3(snappedf(s * x, 0.0001), yt, z), "yaw": snappedf(-s * a, 0.0001), "clip": SIT_CLIPS[i % 2]})
			i += 1
	return out


## seat a figure (in the tree, under the craft's body or hull, which hold the deck's frame) on a bench seat from
## bench_seats(): it plays the seat's clip and is moved so its hip joint lies HIP_OVER over the seat point
static func sit_on(fig: Node3D, s: Dictionary) -> void:
	var yaw := float(s.get("yaw", 0.0))
	fig.rotation = Vector3(0.0, yaw, 0.0)
	fig.call("play", str(s.get("clip", "ual_sit")))
	var player: AnimationPlayer = fig.get("player")
	var sk: Skeleton3D = fig.get("skeleton")
	player.seek(0.0, true)
	sk.force_update_all_bone_transforms()
	var seat_pos := s["seat"] as Vector3
	var h := skeleton_in(fig, sk) * sk.get_bone_global_pose(sk.find_bone("Hips")).origin
	var p := seat_pos - Basis(Vector3.UP, yaw) * Vector3(h.x, h.y - HIP_OVER, h.z)
	p.y = maxf(p.y, seat_pos.y - SEAT_Y)   # never the feet under the floor: a tall body sits a little high
	fig.position = p
	var side_sgn := 1.0 if seat_pos.x >= 0.0 else -1.0
	var hull_out_max := maxf(0.14, minf(
		deck_half_width(seat_pos.z, seat_pos.y),
		deck_half_width(seat_pos.z + 0.22 * cos(yaw), DECK_Y + 0.12)
	) - absf(seat_pos.x) - 0.03)
	var sc := {
		"seat_y": seat_pos.y - p.y + 0.012,
		"floor_y": maxf(0.012, DECK_Y - p.y + 0.015),
		"max_lat": 0.23,
		"outboard_dir": Vector3(side_sgn, 0.0, 0.0).rotated(Vector3.UP, -yaw),
		"outboard_max": hull_out_max,
	}
	fig.set_meta("seat_clearance", sc)
	if "seat_clearance" in fig:
		fig.set("seat_clearance", sc)


## the skeleton's frame in the figure's, by the local transforms between them (global_transform can be stale before
## the first frame, when a party is seated as it is built)
static func skeleton_in(fig: Node3D, sk: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	var n: Node = sk
	while n != fig and n != null:
		if n is Node3D:
			t = (n as Node3D).transform * t
		n = n.get_parent()
	return t


static func _benches(g: Dictionary, variant: String) -> void:
	for z: float in bench_rows(variant):
		for s: float in [-1.0, 1.0]:
			var yt := DECK_Y + SEAT_Y
			var w := deck_half_width(z, yt) - 0.01
			var x0 := s * AISLE
			var x1 := s * w
			_box(g, "saffron", Vector3((x0 + x1) * 0.5, yt - 0.025, z), Vector3(absf(x1 - x0), 0.05, 0.32))
			# the leg board at the aisle end, and the cleat it rests on at the side
			_box(g, "maroon", Vector3(x0 + s * 0.03, DECK_Y + (SEAT_Y - 0.05) * 0.5, z), Vector3(0.04, SEAT_Y - 0.05, 0.28))
			_box(g, "rail", Vector3(x1 - s * 0.03, yt - 0.08, z), Vector3(0.05, 0.06, 0.34))


# ---------------------------------------------------------------------------------------------------------- the oarsmen
## how far rower k's footboard is raised over the floor: the palms' highest (their mean) then sit over a thole on the
## gunwale (its loom resting 0.094 m over the sheer) by what puts the blade's middle at BLADE_DEEP through an oar of OAR_RATIO
static func row_up(k: int) -> float:
	var zt: float = float(ROW_Z[k]) - THOLE_BACK
	var yt := sheer(zt) + 0.094
	return yt + (yt - BLADE_DEEP) / OAR_RATIO - (PALM_YMAX_R + PALM_YMAX_L) * 0.5 - DECK_Y


## the thole (the oar's rest point) for rower k on side s (+1 starboard, -1 port): on the gunwale, its height set from that
## side's palm so both blades reach BLADE_DEEP at the finish (the rowlock blocks differ by 2 cm a side)
static func thole(k: int, s: float) -> Vector3:
	var zt: float = float(ROW_Z[k]) - THOLE_BACK
	var yh := DECK_Y + row_up(k) + (PALM_YMAX_R if s > 0.0 else PALM_YMAX_L)
	return Vector3(s * (half_beam(zt) - 0.05), (BLADE_DEEP + OAR_RATIO * yh) / (1.0 + OAR_RATIO), zt)


## rower k's origin (the footboard's top, under the feet), the figure turned to face aft
static func seat(k: int) -> Vector3:
	return Vector3(0.0, DECK_Y + row_up(k), float(ROW_Z[k]))


## the clip's palm on side s at clip time t, in the figure's frame (the right hand pulls the starboard oar, facing aft)
static func palm(s: float, t: float) -> Vector3:
	var tab: Array = PALM_R if s > 0.0 else PALM_L
	var n := tab.size()
	var u := fposmod(t, ROW_CYCLE) / ROW_CYCLE * float(n)
	var i := int(floor(u)) % n
	return (tab[i] as Vector3).lerp(tab[(i + 1) % n], u - floor(u))


## the palm of rower k on side s at clip time t, in the hull's frame
static func hand(k: int, s: float, t: float) -> Vector3:
	var l := palm(s, t)
	return seat(k) + Vector3(-l.x, l.y, -l.z)


## the oar's inboard: the mean distance from the palm to the thole over the stroke (the grip slides 2 cm either way)
static func oar_inboard(k: int, s: float) -> float:
	var T := thole(k, s)
	var sum := 0.0
	for i in 24:
		sum += (T - hand(k, s, ROW_CYCLE * float(i) / 24.0)).length()
	return sum / 24.0


## the blade's roll about the loom: square through the drive, feathered flat over the recovery
static func feather(t: float) -> float:
	var u := fposmod(t, ROW_CYCLE)
	return PI * 0.5 * smoothstep(1.05, 1.3, u) * (1.0 - smoothstep(1.8, ROW_CYCLE - 0.25, u))


## an oar pivot (at its thole, meta xa_oar = [k, s]) posed for clip time t: the loom from the palm through the thole
static func pose_oar(pn: Node3D, t: float) -> void:
	var ks: Array = pn.get_meta("xa_oar")
	var s := float(ks[1])
	var d := (pn.position - hand(int(ks[0]), s, t)).normalized()
	pn.basis = Basis.looking_at(d, Vector3.UP) * Basis(Vector3(0, 0, 1), feather(t) * s)


## the oarsmen's clock, kept on the hull (meta row_t) by RideCars._step_watercraft_hull: the stroke runs under way; at a
## stop it runs on to ROW_REST_T and holds there
static func row_step(hull: Node3D, dt: float, moving: bool) -> void:
	var rt := float(hull.get_meta("row_t"))
	if moving:
		rt = fposmod(rt + dt, ROW_CYCLE)
	elif fposmod(ROW_REST_T - rt, ROW_CYCLE) <= dt:
		rt = ROW_REST_T
	elif not is_equal_approx(rt, ROW_REST_T):
		rt = fposmod(rt + dt, ROW_CYCLE)
	hull.set_meta("row_t", rt)


## the clip time the oarsmen's figures are held at (fig.player.seek(row_clip_time(hull), true) each frame)
static func row_clip_time(hull: Node3D) -> float:
	return float(hull.get_meta("row_t", ROW_REST_T))


## the rowing stations in the hull's mesh: the raised footboard with a foot-bar, the thwart on its pedestal, and the
## rowlock blocks with their bronze thole pins on the gunwale
static func _rowing(g: Dictionary) -> void:
	for k in ROW_Z.size():
		var zr: float = ROW_Z[k]
		var up := row_up(k)
		var O := seat(k)
		_box(g, "inner", Vector3(0.0, DECK_Y + up * 0.5, zr - 0.14), Vector3(0.60, up, 0.52))
		_box(g, "rail", Vector3(0.0, O.y + 0.04, zr - 0.37), Vector3(0.56, 0.08, 0.05))
		_box(g, "maroon", Vector3(0.0, DECK_Y + (up + SEAT_TOP - 0.03) * 0.5, zr + 0.28), Vector3(0.34, up + SEAT_TOP - 0.03, 0.24))
		_box(g, "saffron", Vector3(0.0, O.y + SEAT_TOP - 0.025, zr + 0.28), Vector3(0.58, 0.05, 0.34))
		for s: float in [-1.0, 1.0]:
			var T := thole(k, s)
			var ys := T.y - 0.094   # the block's top 0.05 under the loom's rest
			_box(g, "maroon", Vector3(T.x, (sheer(T.z) - 0.01 + ys + 0.05) * 0.5, T.z), Vector3(0.12, ys + 0.06 - sheer(T.z), 0.24))
			for e: float in [-1.0, 1.0]:
				_tube(g, "bronze", [Vector3(T.x, ys + 0.05, T.z + e * 0.062), Vector3(T.x, ys + 0.21, T.z + e * 0.062)], 0.013, 6, true)
				_ball(g, "gilt", Vector3(T.x, ys + 0.215, T.z + e * 0.062), 0.02, 6, 4)


## an oar in its pivot's frame (the pivot at the thole): the loom along -z, the palm's grip at +inboard, the blade's
## middle at -inboard * OAR_RATIO, square (wide along y); a lacquered grip, a bronze button where it rests on the thole,
## the blade maroon with a saffron tip and a gilt band at its throat
static func _oar(g: Dictionary, inboard: float) -> void:
	var lo := inboard * OAR_RATIO
	_tube(g, "rail", [Vector3(0, 0, inboard + 0.08), Vector3(0, 0, inboard - 0.11)], 0.021, 8, true)
	_tube(g, "oar", [Vector3(0, 0, inboard - 0.11), Vector3(0, 0, 0.0), Vector3(0, 0, -lo + 0.29)], [0.033, 0.035, 0.026], 8, true)
	_tube(g, "bronze", [Vector3(0, 0, 0.07), Vector3(0, 0, -0.07)], 0.044, 10, true)
	_tube(g, "gilt", [Vector3(0, 0, -lo + 0.31), Vector3(0, 0, -lo + 0.26)], 0.031, 8, true)
	_box(g, "maroon", Vector3(0, 0, -lo + 0.06), Vector3(0.022, 0.15, 0.42))
	_box(g, "saffron", Vector3(0, 0, -lo - 0.22), Vector3(0.022, 0.15, 0.14))


static func _canopy_y(x: float) -> float:
	var u := clampf(x / CANOPY_HALF, -1.0, 1.0)
	return CANOPY_EDGE_Y + CANOPY_CROWN * (1.0 - u * u)


static func _canopy(g: Dictionary) -> void:
	# the cloth: stripes along the length, each two facets across the crown
	var nst := STRIPES.size()
	for k in nst:
		for h in 2:
			var xa := -CANOPY_HALF + 2.0 * CANOPY_HALF * (float(k) + float(h) * 0.5) / float(nst)
			var xb := -CANOPY_HALF + 2.0 * CANOPY_HALF * (float(k) + float(h + 1) * 0.5) / float(nst)
			var ya := _canopy_y(xa)
			var yb := _canopy_y(xb)
			var na := Vector3(2.0 * CANOPY_CROWN * xa / (CANOPY_HALF * CANOPY_HALF), 1.0, 0.0).normalized()
			var nb := Vector3(2.0 * CANOPY_CROWN * xb / (CANOPY_HALF * CANOPY_HALF), 1.0, 0.0).normalized()
			_quad(g, STRIPES[k], [Vector3(xa, ya, CANOPY_Z0), Vector3(xb, yb, CANOPY_Z0), Vector3(xb, yb, CANOPY_Z1), Vector3(xa, ya, CANOPY_Z1)],
				[na, nb, nb, na])
	# the valances: a maroon skirt along each side, saffron across the ends, a gilt fringe-cord on their hems
	for s: float in [-1.0, 1.0]:
		var x := s * CANOPY_HALF
		var y := _canopy_y(x)
		_quad(g, "cl_maroon", [Vector3(x, y, CANOPY_Z0), Vector3(x, y, CANOPY_Z1), Vector3(x, y - 0.2, CANOPY_Z1), Vector3(x, y - 0.2, CANOPY_Z0)],
			[Vector3(s, 0, 0), Vector3(s, 0, 0), Vector3(s, 0, 0), Vector3(s, 0, 0)])
		_tube(g, "gilt", [Vector3(x, y - 0.2, CANOPY_Z0), Vector3(x, y - 0.2, CANOPY_Z1)], 0.012, 5, true)
	for e: float in [CANOPY_Z0, CANOPY_Z1]:
		var pts: Array = []
		var pts2: Array = []
		for k in 13:
			var x := -CANOPY_HALF + 2.0 * CANOPY_HALF * float(k) / 12.0
			pts.append(Vector3(x, _canopy_y(x), e))
			pts2.append(Vector3(x, _canopy_y(x) - 0.16, e))
		for k in 12:
			var nz := Vector3(0, 0, signf(e))
			_quad(g, "cl_saffron", [pts[k], pts[k + 1], pts2[k + 1], pts2[k]], [nz, nz, nz, nz])
		_tube(g, "gilt", pts2, 0.012, 5, true)
	# the frame under it: a bow (hoop) over each pair of posts, a ridge pole and the side rails
	var zs: Array = POSTS_Z.duplicate()
	zs.append_array([CANOPY_Z0 + 0.05, CANOPY_Z1 - 0.05, 0.0])
	for z: float in zs:
		var hoop: Array = []
		for k in 13:
			var x := -CANOPY_HALF * 0.96 + 2.0 * CANOPY_HALF * 0.96 * float(k) / 12.0
			hoop.append(Vector3(x, _canopy_y(x) - 0.035, z))
		_tube(g, "rail", hoop, 0.022, 6, true)
	_tube(g, "rail", [Vector3(0, CANOPY_EDGE_Y + CANOPY_CROWN - 0.04, CANOPY_Z0), Vector3(0, CANOPY_EDGE_Y + CANOPY_CROWN - 0.04, CANOPY_Z1)], 0.03, 6, true)
	# the posts: lacquered maroon from the gunwale to the side rail, a gilt foot and capital
	for s: float in [-1.0, 1.0]:
		var xr := s * (CANOPY_HALF - 0.12)
		_tube(g, "rail", [Vector3(xr, _canopy_y(xr) - 0.05, CANOPY_Z0), Vector3(xr, _canopy_y(xr) - 0.05, CANOPY_Z1)], 0.03, 6, true)
		for z: float in POSTS_Z:
			var xg := s * (half_beam(z) - 0.06)
			var yb := sheer(z) - 0.02
			var yt := _canopy_y(xr) - 0.05
			var post := _spline([Vector3(xg, yb, z), Vector3(lerpf(xg, xr, 0.15), lerpf(yb, yt, 0.5), z), Vector3(xr, yt, z)], 4)
			_tube(g, "maroon", post, 0.04, 8, true)
			_tube(g, "gilt", [Vector3(xg, yb - 0.01, z), Vector3(xg, yb + 0.08, z)], 0.055, 8, true)
			_tube(g, "gilt", [Vector3(xr, yt - 0.12, z), Vector3(xr, yt - 0.02, z)], 0.052, 8, true)


## the bow post's centreline (the stem carried up and raked forward)
static func post_line() -> Array:
	var h := sheer(ZB)
	return _spline([Vector3(0, h - 0.35, ZB - 0.35), Vector3(0, h + 0.05, ZB + 0.02), Vector3(0, h + 0.70, ZB + 0.30),
		Vector3(0, h + 1.35, ZB + 0.50), Vector3(0, h + 1.85, ZB + 0.58), Vector3(0, h + 2.05, ZB + 0.54)], 6)


static func _post_r(k: int, n: int) -> float:
	return lerpf(0.115, 0.055, float(k) / float(n - 1))


static func _bow_post(g: Dictionary) -> void:
	var L := post_line()
	var n := L.size()
	var rs: Array = []
	for k in n:
		rs.append(_post_r(k, n))
	_tube(g, "maroon", L, rs, 10, true)
	# the cloth wraps up the post, each a band a little proud of it
	var wk := 0
	for k in range(9, n - 5, 2):
		var seg: Array = [L[k], L[k + 1], L[k + 2]]
		var r := _post_r(k + 1, n) + 0.022
		_tube(g, WRAPS[wk % WRAPS.size()], seg, r, 10, true)
		wk += 1
	# a turquoise lotus collar at the foot, gilt bands at the wraps' ends
	_tube(g, "turq", [L[5], L[7]], [0.19, 0.15], 12, true)
	_tube(g, "gilt", [L[8], L[9]], _post_r(8, n) + 0.03, 10, true)
	_tube(g, "gilt", [L[n - 5], L[n - 4]], _post_r(n - 5, n) + 0.03, 10, true)
	# the gilt wheel on each side of the post
	var wc: Vector3 = L[7]
	for s: float in [-1.0, 1.0]:
		_wheel(g, "gilt", wc + Vector3(s * (_post_r(7, n) + 0.04), 0.02, 0.0), Vector3(s, 0, 0), 0.2)
	# the flame finial: a gilt teardrop drawn up from the tip
	var tip: Vector3 = L[n - 1]
	var dir := (tip - (L[n - 3] as Vector3)).normalized()
	_tube(g, "gilt", [tip - dir * 0.04, tip + dir * 0.10, tip + dir * 0.22, tip + dir * 0.36 + Vector3(0, 0, -0.03), tip + dir * 0.46 + Vector3(0, 0, -0.07)],
		[0.085, 0.115, 0.095, 0.05, 0.0], 10, true)
	_ball(g, "turq", tip + dir * 0.10, 0.045, 8, 5)


## the hang points: on the post's front at three heights, for the garlands; one for the ribbons
static func _post_at(y: float) -> Dictionary:
	var L := post_line()
	for k in L.size() - 1:
		var a: Vector3 = L[k]
		var b: Vector3 = L[k + 1]
		if a.y <= y and b.y >= y:
			var f := (y - a.y) / maxf(b.y - a.y, 1e-5)
			return {"p": a.lerp(b, f), "r": _post_r(k, L.size())}
	return {"p": L[-1], "r": 0.08}


static func _garland(g: Dictionary, sd: int) -> void:
	# two strands hung side by side: marigolds in clusters, a jasmine pair between them, a gilt bead, a tassel at the foot
	for si in 3:
		var sx := (float(si) - 1.0) * 0.055
		var n := 24 - sd * 3 - (2 if si == 1 else 0)
		var dz := 0.004 * float(si)
		for k in n:
			var c := Vector3(sx, -0.05 - 0.038 * float(k), dz + 0.002 * float(k))
			var cyc := (k + si) % 7
			if cyc < 4:
				_ball(g, "marigold" if (k / 2 + sd + si) % 2 == 0 else "marigold2", c, 0.026, 7, 4)
			elif cyc < 6:
				_ball(g, "jasmine", c, 0.018, 6, 4)
			else:
				_ball(g, "gilt", c, 0.013, 6, 3)
		var foot := Vector3(sx, -0.05 - 0.038 * float(n), dz + 0.002 * float(n))
		_ball(g, "gilt", foot, 0.02, 6, 4)
		for k in 4:
			var a := TAU * float(k) / 4.0 + float(si)
			_ribbon(g, RIBBONS[(k + si + sd) % RIBBONS.size()], [foot, foot + Vector3(cos(a) * 0.015, -0.14, sin(a) * 0.015)], 0.014, Vector3(-sin(a), 0, cos(a)))
	# the cord round the post the strands hang from
	_tube(g, "gilt", [Vector3(-0.09, -0.04, -0.01), Vector3(0.0, 0.0, 0.01), Vector3(0.09, -0.04, -0.01)], 0.01, 5, true)


static func _ribbons(g: Dictionary) -> void:
	for k in RIBBONS.size():
		var s := -1.0 if k % 2 == 0 else 1.0
		var spread := 0.05 + 0.03 * float(k / 2)
		var rlen := 1.1 + 0.12 * float(k % 3)
		var p0 := Vector3(s * 0.11, 0.0, -0.02 * float(k / 2))
		var pts := _spline([p0, p0 + Vector3(s * spread, -rlen * 0.4, -0.12), p0 + Vector3(s * spread * 1.4, -rlen, -0.28)], 3)
		_ribbon(g, RIBBONS[k], pts, 0.07, Vector3(0, 0, 1))


static func _gangway(g: Dictionary) -> void:
	# a plank hinged on the gunwale (the pivot's origin), lying out along +x when lowered: cleats across it, rope hand-lines
	_box(g, "inner", Vector3(GANG_LEN * 0.5, 0.0, 0.0), Vector3(GANG_LEN, 0.05, 0.56))
	for k in 6:
		var x := 0.2 + float(k) * (GANG_LEN - 0.35) / 5.0
		_box(g, "rail", Vector3(x, 0.035, 0.0), Vector3(0.04, 0.025, 0.5))
	_box(g, "maroon", Vector3(GANG_LEN * 0.5, -0.02, 0.29), Vector3(GANG_LEN, 0.09, 0.03))
	_box(g, "maroon", Vector3(GANG_LEN * 0.5, -0.02, -0.29), Vector3(GANG_LEN, 0.09, 0.03))
	_tube(g, "bronze", [Vector3(0.0, 0.0, -0.3), Vector3(0.0, 0.0, 0.3)], 0.03, 8, true)


static func _engine(g: Dictionary) -> void:
	# the yoke on the pin, the salvaged engine (painted turquoise by its keepers, a gilt wheel on each flank), its fins,
	# flywheel, tank and exhaust; the tiller forward to the helmsman's hand; the shaft aft in its sleeve
	_box(g, "bronze", Vector3(0.0, 0.05, 0.0), Vector3(0.30, 0.10, 0.30))
	_box(g, "engine_paint", Vector3(0.0, 0.30, -0.05), Vector3(0.40, 0.36, 0.62))
	for k in 6:
		_box(g, "iron", Vector3(0.0, 0.50 + 0.022 * float(k), -0.05), Vector3(0.44, 0.012, 0.50))
	_tube(g, "iron", [Vector3(0.0, 0.30, 0.26), Vector3(0.0, 0.30, 0.33)], 0.17, 16, true)
	_tube(g, "steel", [Vector3(0.0, 0.30, 0.33), Vector3(0.0, 0.30, 0.37)], 0.04, 8, true)
	_tube(g, "bronze", [Vector3(0.0, 0.78, -0.27), Vector3(0.0, 0.78, 0.17)], 0.13, 14, true)
	_tube(g, "gilt", [Vector3(0.0, 0.90, -0.05), Vector3(0.0, 0.95, -0.05)], 0.035, 8, true)
	_tube(g, "iron", _spline([Vector3(0.21, 0.30, -0.30), Vector3(0.28, 0.42, -0.42), Vector3(0.30, 0.86, -0.50)], 4), 0.04, 8, true)
	for s: float in [-1.0, 1.0]:
		_wheel(g, "gilt", Vector3(s * 0.205, 0.30, -0.08), Vector3(s, 0, 0), 0.09)
	_tube(g, "iron", [Vector3(0.0, 0.22, 0.2), Vector3(0.0, 0.05, 0.6), Vector3(0.0, -0.05, 0.95)], 0.025, 8, true)
	_tube(g, "rail", [Vector3(0.0, -0.05, 0.93), Vector3(0.0, -0.07, 1.12)], 0.036, 8, true)
	_tube(g, "iron", [Vector3(0.0, 0.18, -0.30), Vector3(0.0, 0.18, -0.36) + (SHAFT_END - Vector3(0.0, 0.18, -0.36)) * 0.3], 0.045, 8, true)
	_tube(g, "steel", [Vector3(0.0, 0.18, -0.36), SHAFT_END], 0.028, 8, true)


static func _propeller(g: Dictionary) -> void:
	# in its own frame: the shaft along -z, the hub at the origin, three bronze blades pitched round it
	_tube(g, "bronze", [Vector3(0, 0, 0.06), Vector3(0, 0, -0.10)], 0.05, 10, true)
	for k in 3:
		var a := TAU * float(k) / 3.0
		var bs := Basis(Vector3(0, 0, 1), a) * Basis(Vector3(0, 1, 0), 0.45)
		_box(g, "bronze", bs * Vector3(0.0, 0.15, 0.0) + Vector3(0, 0, -0.02), Vector3(0.10, 0.22, 0.012), bs)


static func _sweep(g: Dictionary) -> void:
	# the sweep: a loom from the helmsman's hand, through the yoke, aft and down to the blade
	_box(g, "bronze", Vector3(0.0, 0.05, 0.0), Vector3(0.30, 0.10, 0.30))
	_tube(g, "bronze", [Vector3(-0.12, 0.05, 0.0), Vector3(-0.12, 0.32, 0.0)], 0.025, 6, true)
	_tube(g, "bronze", [Vector3(0.12, 0.05, 0.0), Vector3(0.12, 0.32, 0.0)], 0.025, 6, true)
	var a := Vector3(0.0, 0.0, 1.05)
	_tube(g, "oar", [a, Vector3(0.0, 0.2, 0.0), SWEEP_END], 0.05, 8, true)
	_tube(g, "rail", [a, a + Vector3(0, -0.02, 0.18)], 0.04, 8, true)
	var d := (SWEEP_END - Vector3(0.0, 0.2, 0.0)).normalized()
	var mid := SWEEP_END - d * 0.45
	var bs := Basis.looking_at(d, Vector3.UP)
	_box(g, "oar", mid, Vector3(0.05, 0.34, 1.0), bs)
	_tube(g, "gilt", [SWEEP_END - d * 0.98, SWEEP_END - d * 0.92], 0.06, 8, true)
	for s: float in [-1.0, 1.0]:
		_wheel(g, "gilt", mid + Vector3(s * 0.035, 0.0, 0.0), Vector3(s, 0, 0), 0.1)


# ---------------------------------------------------------------------------------------------------------- materials, meshes
static func _lib_path(set_name: String, file: String) -> String:
	return ProjectSettings.globalize_path("res://..").trim_suffix("/") + "/core/materials/library/" + set_name + "/" + file


static func _lib_tex(set_name: String, file: String, is_normal: bool = false) -> Texture2D:
	var key := set_name + "/" + file
	if _tex.has(key):
		return _tex[key]
	var path := _lib_path(set_name, file)
	if is_normal and not FileAccess.file_exists(path):
		path = path.get_basename() + ".png"
	var t: Texture2D = null
	if KratorCook.enabled():
		t = KratorCook.texture_file(path, "normal" if is_normal else ("data" if file.begins_with("rough") else "albedo"))
	if t == null:
		var img := Image.new()
		if img.load(path) != OK:
			push_warning("xa_longtail_ferry: missing texture " + path)
			_tex[key] = null
			return null
		if not is_normal and not file.begins_with("rough") and not _mean.has(set_name):
			var sm := img.duplicate() as Image
			sm.resize(1, 1, Image.INTERPOLATE_BILINEAR)
			var c := sm.get_pixel(0, 0).srgb_to_linear()
			_mean[set_name] = (c.r + c.g + c.b) / 3.0
		img.generate_mipmaps(is_normal)
		t = ImageTexture.create_from_image(img)
	_tex[key] = t
	return t


## the set's mean albedo (linear): a grey base's paint is divided by it so the tint reads at its own value
static func _mean_of(set_name: String) -> float:
	if not _mean.has(set_name):
		var img := Image.new()
		if img.load(_lib_path(set_name, "albedo.jpg")) == OK:
			img.resize(1, 1, Image.INTERPOLATE_BILINEAR)
			var c := img.get_pixel(0, 0).srgb_to_linear()
			_mean[set_name] = (c.r + c.g + c.b) / 3.0
		else:
			_mean[set_name] = 1.0
	return float(_mean[set_name])


## another Xanadu craft's own materials (xa_fishing_boat.gd), in MATS's shape, under names MATS does not use
static func add_mats(d: Dictionary) -> void:
	for k: String in d.keys():
		assert(not MATS.has(k), "xa_longtail_ferry.add_mats: " + k + " is one of the ferry's")
		_extra[k] = d[k]


static func material(name: String) -> ShaderMaterial:
	if _mats.has(name):
		return _mats[name]
	var M: Array = MATS[name] if MATS.has(name) else _extra[name]
	var set_name := str(M[0])
	var m := ShaderMaterial.new()
	m.shader = SHADER_2S if bool(M[5]) else SHADER
	m.set_shader_parameter("albedo_tex", _lib_tex(set_name, "albedo.jpg"))
	m.set_shader_parameter("normal_tex", _lib_tex(set_name, "normal.jpg", true))
	m.set_shader_parameter("rough_tex", _lib_tex(set_name, "roughness.png"))
	m.set_shader_parameter("tile_m", float(M[1]))
	if int(M[2]) >= 0:
		var c := Color.hex((int(M[2]) << 8) | 0xff).srgb_to_linear()
		var k := 1.0 / maxf(_mean_of(set_name), 0.05)
		m.set_shader_parameter("tint", Vector3(c.r, c.g, c.b) * k)
		m.set_shader_parameter("tint_k", float(M[3]))
	m.set_shader_parameter("metallic_k", float(M[4]))
	if float(M[4]) > 0.0:
		m.set_shader_parameter("rough_bias", -0.2)
	m.set_shader_parameter("grain_z", float(M[6]))
	m.set_meta("xa_mat", name)
	_mats[name] = m
	return m


static func mesh_of(g: Dictionary) -> ArrayMesh:
	var am := ArrayMesh.new()
	var names: Array = g.keys()
	names.sort()
	for nm: String in names:
		var S: Surf = g[nm]
		if S.i.is_empty():
			continue
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = S.v
		arr[Mesh.ARRAY_NORMAL] = S.n
		arr[Mesh.ARRAY_INDEX] = S.i
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		am.surface_set_material(am.get_surface_count() - 1, material(nm))
		am.surface_set_name(am.get_surface_count() - 1, nm)
	return am


static func _mi(parent: Node3D, nm: String, g: Dictionary) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = mesh_of(g)
	parent.add_child(mi)
	return mi


## the pieces' geometry by part (the test counts inverted faces in each)
static func gather(part: String, variant: String = "engine") -> Dictionary:
	var g := {}
	if part.begins_with("oar_"):   # oar_<k>_<P|S>
		var bits := part.split("_")
		_oar(g, oar_inboard(int(bits[1]), 1.0 if bits[2] == "S" else -1.0))
		return g
	match part:
		"hull":
			_hull(g)
			_decks(g)
			_benches(g, variant)
			if variant == "sweep":
				_rowing(g)
		"canopy":
			_canopy(g)
		"post":
			_bow_post(g)
		"garland_0":
			_garland(g, 0)
		"garland_1":
			_garland(g, 1)
		"garland_2":
			_garland(g, 2)
		"ribbons":
			_ribbons(g)
		"gangway":
			_gangway(g)
		"engine":
			_engine(g)
		"propeller":
			_propeller(g)
		"sweep":
			_sweep(g)
	return g


const PARTS := ["hull", "canopy", "post", "garland_0", "garland_1", "garland_2", "ribbons", "gangway", "engine", "propeller", "sweep",
	"oar_0_P", "oar_0_S", "oar_1_P", "oar_1_S", "oar_2_P", "oar_2_S"]


static func inverted_in(g: Dictionary) -> int:
	var bad := 0
	for nm: String in g.keys():
		var S: Surf = g[nm]
		for t in range(0, S.i.size(), 3):
			var a := S.v[S.i[t]]
			var gn := (S.v[S.i[t + 1]] - a).cross(S.v[S.i[t + 2]] - a)
			if gn.length() > 1e-9 and gn.dot(S.n[S.i[t]] + S.n[S.i[t + 1]] + S.n[S.i[t + 2]]) > 0.0:
				bad += 1
	return bad


static func inverted() -> int:
	var bad := 0
	for p: String in PARTS:
		bad += inverted_in(gather(p))
	return bad + inverted_in(gather("hull", "sweep"))


# ---------------------------------------------------------------------------------------------------------- the craft
static func _hang(parent: Node3D, nm: String, pos: Vector3, part: String) -> Node3D:
	var pv := Node3D.new()
	pv.name = nm
	pv.position = pos
	parent.add_child(pv)
	_mi(pv, part.capitalize().replace(" ", ""), gather(part))
	return pv


## the deck's colliders in the hull's frame: the floor (out to the rail), the side rails with the gangway's gap on the
## starboard side, the end walls and the benches. Boxes only (volumetric: godot/CLAUDE.md rule 3)
static func deck_shapes(variant: String = "engine") -> Array:
	var out: Array = []
	var add := func(c: Vector3, sz: Vector3) -> void:
		var b := BoxShape3D.new()
		b.size = sz
		out.append({"shape": b, "transform": Transform3D(Basis.IDENTITY, c)})
	var step := 0.5
	var z := FLOOR_Z0
	while z < FLOOR_Z1 - 1e-4:
		var z1 := minf(z + step, FLOOR_Z1)
		var zc := (z + z1) * 0.5
		var yr := DECK_Y + 0.45
		var w := minf(deck_half_width(z, yr), deck_half_width(z1, yr))
		add.call(Vector3(0.0, DECK_Y - 0.1, zc), Vector3(2.0 * w, 0.2, z1 - z))
		for s: float in [-1.0, 1.0]:
			if s == GANG_SIDE and absf(zc) < GANG_HALF:
				continue
			add.call(Vector3(s * (w + 0.05), DECK_Y + RAIL_H * 0.5, zc), Vector3(0.1, RAIL_H, z1 - z))
		z = z1
	var ws := deck_half_width(FLOOR_Z0, DECK_Y + 0.45)
	add.call(Vector3(0.0, DECK_Y + RAIL_H * 0.5, FLOOR_Z0 - 0.05), Vector3(2.0 * ws + 0.2, RAIL_H, 0.1))
	var wf := deck_half_width(FLOOR_Z1, DECK_Y + 0.45)
	add.call(Vector3(0.0, DECK_Y + RAIL_H * 0.5, FLOOR_Z1 + 0.05), Vector3(2.0 * wf + 0.2, RAIL_H, 0.1))
	for bz: float in bench_rows(variant):
		for s: float in [-1.0, 1.0]:
			var yt := DECK_Y + SEAT_Y
			var wb := deck_half_width(bz, yt)
			add.call(Vector3(s * (AISLE + wb) * 0.5, DECK_Y + SEAT_Y * 0.5, bz), Vector3(wb - AISLE, SEAT_Y, 0.32))
	if variant == "sweep":   # the rowing stations: the footboard, and the thwart on its pedestal (one box to its top)
		for k in ROW_Z.size():
			var zr: float = ROW_Z[k]
			var up := row_up(k)
			add.call(Vector3(0.0, DECK_Y + up * 0.5, zr - 0.14), Vector3(0.60, up, 0.52))
			add.call(Vector3(0.0, DECK_Y + (up + SEAT_TOP) * 0.5, zr + 0.28), Vector3(0.58, up + SEAT_TOP, 0.34))
	return out


## the craft's nodes in the hull's frame and its colliders: RideCars._ensure_hull_entry's entry
static func build(variant: String = "engine") -> Dictionary:
	var root := Node3D.new()
	root.name = "XaLongtailFerry_" + variant
	root.set_meta("drive", variant)
	_mi(root, "Hull", gather("hull", variant))
	_mi(root, "Canopy", gather("canopy"))
	_mi(root, "BowPost", gather("post"))
	for k in 3:
		var hp := _post_at(sheer(ZB) + [1.55, 1.25, 0.95][k])
		var p: Vector3 = hp["p"]
		_hang(root, "Pivot_Garland_%d" % k, p + Vector3(0.0, 0.0, float(hp["r"]) + 0.05), "garland_%d" % k)
	var rp := _post_at(sheer(ZB) + 1.7)
	_hang(root, "Pivot_Ribbons", rp["p"], "ribbons")
	var gw := Node3D.new()
	gw.name = "Pivot_Gangway"
	gw.position = Vector3(GANG_SIDE * (half_beam(0.0) + 0.02), sheer(0.0) + 0.03, 0.0)
	gw.rotation = Vector3(0.0, PI * 0.5, 0.0)   # stowed: swung aft along the gunwale's top (lowered: out over the side, y 0, z -0.12)
	root.add_child(gw)
	_mi(gw, "Gangway", gather("gangway"))
	var drv := Node3D.new()
	drv.name = "Pivot_LongtailDrive"
	drv.position = Vector3(0.0, sheer(DRIVE_Z) + 0.11, DRIVE_Z)
	root.add_child(drv)
	if variant == "sweep":
		_mi(drv, "Sweep", gather("sweep"))
		root.set_meta("row_t", ROW_REST_T)
		for k in ROW_Z.size():
			for s: float in [-1.0, 1.0]:
				var side := "S" if s > 0.0 else "P"
				var op := Node3D.new()
				op.name = "Pivot_Oar_%d_%s" % [k, side]
				op.position = thole(k, s)
				op.set_meta("xa_oar", [k, s])
				root.add_child(op)
				_mi(op, "Oar", gather("oar_%d_%s" % [k, side]))
				pose_oar(op, ROW_REST_T)
	else:
		_mi(drv, "Engine", gather("engine"))
		var tipn := Node3D.new()
		tipn.name = "ShaftTip"
		tipn.position = SHAFT_END
		tipn.basis = Basis.looking_at(SHAFT_END - Vector3(0.0, 0.18, -0.36), Vector3.UP)
		drv.add_child(tipn)
		var pp := Node3D.new()
		pp.name = "Pivot_Propeller"
		tipn.add_child(pp)
		_mi(pp, "Propeller", gather("propeller"))
	return {"proto": root, "shapes": deck_shapes(variant)}


## the hull's measured extent: {lo, hi} over every mesh (the drive included) and over the hull alone
static func extent(variant: String = "engine") -> Dictionary:
	var e: Dictionary = build(variant)
	var root: Node3D = e["proto"]
	var lo := Vector3(INF, INF, INF)
	var hi := -lo
	var hlo := lo
	var hhi := hi
	for mi_v: Node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := mi_v as MeshInstance3D
		var xf := Transform3D.IDENTITY
		var cur: Node = mi
		while cur != null and cur != root:
			xf = (cur as Node3D).transform * xf
			cur = cur.get_parent()
		var ab := xf * mi.mesh.get_aabb()
		lo = lo.min(ab.position)
		hi = hi.max(ab.end)
		if mi.name == "Hull":
			hlo = ab.position
			hhi = ab.end
	root.free()
	return {"lo": lo, "hi": hi, "hull_lo": hlo, "hull_hi": hhi}
