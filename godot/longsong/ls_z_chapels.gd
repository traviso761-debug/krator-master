extends RefCounted
## THE CHAPELS (PLAN.md section 4; ZONES.md, part D). Drawn as a plan the three of them are an hourglass lying on its side: two round rooms, and between them a neck in which one
## has to bend. In the west THE FOUNDERS: a tent of dark red on eight gilt ribs, and in it a wheel of white stones that hold the light of what burns at their feet. The ribs go up
## between them to a hole; under it, in the floor, is another of the same size, and that one is empty. The ninth stone stands behind its arch in the rock, as far as somebody has got
## with it. In the east THE LAMP HALL: a theatre whose audience is fire, ten steps of it under a vault that eight hundred years have made black. THE LOW WAY is older than both.
## The zone's origin lies between them, at the foot of the White Stair's back. Azimuths are degrees from north, eastward.

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const S := preload("res://longsong/ls_stairs.gd")
const LsMats := preload("res://longsong/ls_mats.gd")

# the Founders
const C := Vector2(-16.0, 7.0)         # the socket
const LE := 3.83                       # each of the eight bays is a piece of a circle: how far from the socket its middle lies ...
const LQ := 3.17                       # ... and how wide it is
const SP := 3.0                        # where the wall becomes the vault
const TOP := 7.5
const EYE := 0.62                      # the ring the ribs end in
const HOLE := 0.36                     # the hole in it; and the one in the floor
const RS := 4.6                        # the wheel the stones stand in
const NINTH := Vector2(-22.85, 13.25)

# the Lamp Hall
const A := Vector2(16.0, 5.6)
const RL := 8.4
const FOOT := 2.2                      # its vault begins as high as one can reach
const HV := 5.3
const EL := 0.5
const TIERS := 10
const T0 := 4.10                       # the first of them: how far out, how deep, how high, and by how much they go up
const TD := 0.33
const TY0 := 0.46
const TY := 0.30
const EACH := 0.19                     # from one lamp to the next
const AZ0 := 62.0
const AZ1 := 254.0

# the Low Way: a line in the plan, z = BOW - BEND x x
const BOW := 11.6
const BEND := 0.0225
const X0 := -9.47
const X1 := 10.91

## the doors from the hall
const DOOR_F := {"x": -13.0, "w": 2.4, "h": 3.6, "rise": 2.1}
const DOOR_L := {"x": 13.0, "w": 2.4, "h": 3.6, "rise": 2.1}

const NOTES := [
	{"kind": "look", "id": "knees", "name": "A stone step", "say": "Look at the step", "sub": "Seven of the eight are worn", "p": Vector3(-22.005, 1.4, 9.487), "reach": 2.0, "toward": Vector3(-21.331, 0.14, 9.208), "wide": 1.0,
		"title": "Knees", "text": "Nobody is told where to kneel. The step before the broom has gone down by three fingers.\n\nThis one is as it was cut. It is the balance's."},
	{"kind": "look", "id": "broom", "name": "What one of them carried", "say": "Look into the hollow", "sub": "A broom", "p": Vector3(-21.497, 1.6, 4.723), "reach": 2.0, "toward": Vector3(-20.342, 1.75, 5.201), "wide": 0.8,
		"title": "The founder's broom", "text": "It has had forty handles and eleven heads, and it is the founder's broom.\n\nThe hollow was cut too low for it, and then a little higher."},
	{"kind": "look", "id": "socket", "name": "A round hole in the floor", "say": "Look into the hole", "sub": "It has been swept", "p": Vector3(-16.0, 1.0, 7.0), "reach": 2.4, "toward": Vector3(-16.0, 0.0, 7.0), "plate": [-16.36, 0.01, 6.64, -15.64, 7.36],
		"title": "In the middle", "text": "As deep as a hand is long and a half again, cut clean, swept, and empty.\n\nThe hole in the vault is straight above it, and as wide."},
	{"kind": "look", "id": "nine", "name": "A stone that is not done", "say": "Look at the stone", "sub": "Somebody has got as far as the waist", "p": Vector3(-22.0, 1.6, 12.2), "reach": 2.4, "toward": Vector3(-22.85, 2.1, 13.25), "wide": 1.2, "box": [-23.75, 0.3, 12.35, -21.95, 3.75, 14.15],
		"title": "As far as it goes", "text": "The lower half is polished. The upper half is still in there, and has been drawn on the outside in red chalk.\n\nThe dust is swept on Sanḍē. By Manḍē there is dust."},
	{"kind": "look", "id": "chisels", "name": "A cloth with chisels", "say": "Look at the chisels", "sub": "They are in order", "p": Vector3(-24.05, 1.1, 12.1), "reach": 1.9, "toward": Vector3(-24.42, 0.43, 12.42),
		"title": "Twelve loops", "text": "Eleven chisels, in a cloth with twelve loops. The empty one is for a narrow one.\n\nThe house does not employ a mason. It has looked it up."},
	{"kind": "look", "id": "cups", "name": "Hollows in the stone", "say": "Put a thumb in", "sub": "One finds them by feel", "p": Vector3(1.200, 1.45, 11.568), "reach": 1.4, "toward": Vector3(1.250, 1.28, 12.185),
		"title": "Nine", "text": "Nine small hollows in a row, on the side where one's hand goes along the stone. Eight of them take a thumb up to the nail.\n\nThe ninth is coming along."},
	{"kind": "look", "id": "wheel", "name": "A gilt wheel", "say": "Look up at the wheel", "sub": "Nothing drives it", "p": Vector3(14.9, 1.6, 4.5), "reach": 2.4, "toward": Vector3(16.0, 4.55, 5.6), "wide": 1.6, "view": 12.0,
		"title": "Warm air", "text": "Twenty-four blades, gilt, and no cord to them. It hangs over the lamp, and the lamp turns it.\n\nWhen it slows, somebody goes for the butter."},
	{"kind": "look", "id": "red", "name": "Lamps in red glass", "say": "Look at the red lamps", "sub": "They stand by themselves", "p": Vector3(8.55, 1.5, 3.95), "reach": 2.4, "toward": Vector3(7.75, 1.05, 3.72), "wide": 2.2, "box": [7.55, 0.95, 2.35, 8.2, 1.2, 5.6],
		"title": "Twelve", "text": "Twelve are burning, and there are seven rings of wax where others stood. When one of these goes out it is not lit again.\n\nThe wax of the seventh ring is still soft."},
	{"kind": "look", "id": "vat", "name": "A vat of butter", "say": "Look into the vat", "sub": "There is a ladle in it", "p": Vector3(19.45, 1.4, 1.95), "reach": 2.0, "toward": Vector3(20.15, 0.85, 1.3),
		"title": "It must run", "text": "Under it is a fire no larger than a hand: the butter has to run, and must not smoke. Somebody sits up with it all night.\n\nIt is the warmest work in the house, and there is a list."},
]
const HOLDS := [
	{"is": "coffer", "id": "incense", "p": Vector3(15.25, 0.0, 0.34), "yaw": 180.0, "w": 0.80, "d": 0.46, "h": 0.50, "name": "A chest by the door", "sub": "It smells of a wood that does not grow here", "says": "Incense, by the bundle, and what has been left behind on the runners.",
		"in": [{"name": "Bundles", "sub": "Tied with a thread of the week's colour", "with": [["incense", 6]]}, {"name": "Left behind", "sub": "Left ones, mostly", "with": [["beads", 2], ["scarf", 1]]}]},
	{"is": "basket", "id": "bag", "p": Vector3(-23.52, 0.0, 10.74), "yaw": 8.0, "w": 0.42, "d": 0.42, "h": 0.32, "name": "Somebody's basket", "sub": "Covered with a cloth", "says": "Supper, for one who has been at it since the last bell. It is still warm.",
		"in": [{"name": "Under the cloth", "sub": "Two of each", "with": [["bun", 2], ["apricots", 2], ["soap", 1]]}]},
]
const LIES := [["broom", -20.52, 0.0, 13.55, 20.0, "White up to the binding", 1], ["incense", 13.95, 0.0, 9.0, 40.0, "Not lit yet", 1], ["lamp", 17.98, 0.80, 0.56, 0.0, "Scoured, and dry", 1]]
const HINTS := {
	"Light a lamp": {"kind": "use", "id": "lit", "name": "A lamp that is not lit", "sub": "It has its butter and its wick"},
	"Count the lamps": {"kind": "use", "id": "count", "name": "Nearly a thousand flames", "sub": "They hold still for nobody"},
}
const LINES := {"wheel": ["Wheel"], "lit": ["Lit"]}


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func materials(m: RefCounted) -> void:
	LsMats.materials(m)
	if (m.get("added") as Dictionary).has("ch.alab"):
		return
	var s := func(file: String, lib: String, o: Dictionary) -> ShaderMaterial:
		var f := ShaderMaterial.new()
		f.shader = load("res://longsong/shaders/" + file)
		if lib != "":
			for q: Array in [["alb", "albedo"], ["nrm", "normal"], ["rgh", "roughness"]]:
				f.set_shader_parameter(q[0], m.call("tex", lib, q[1]))
		for q: String in o:
			f.set_shader_parameter(q, o[q])
		return f
	m.call("add", "ch.alab", {"mat": s.call("ls_chapels_alab.gdshader", "stone.alabaster", {"tint": Vector3(1.0, 0.975, 0.93)}), "gi": Color(0.74, 0.70, 0.62), "emit": Color(1.0, 0.62, 0.30), "e": 0.10})
	m.call("add", "ch.ninth", {"mat": s.call("ls_chapels_alab.gdshader", "stone.alabaster", {"tint": Vector3(0.96, 0.97, 0.98), "low": Vector2(0.0, 0.5), "mid": Vector3(0.0, 1.0, 1.0), "dusty": 1.0, "calm": 0.7}), "gi": Color(0.76, 0.75, 0.72)})
	m.call("add", "ch.web", {"mat": s.call("ls_chapels_web.gdshader", "plaster.limewash.red", {"tint": Vector3(0.80, 0.77, 0.75), "sat": 0.46}), "gi": Color(0.25, 0.125, 0.095)})
	var soot := func(key: String, lib: String, gi: Color, o: Dictionary) -> void:
		m.call("add", key, {"mat": s.call("ls_chapels_soot.gdshader", lib, o), "gi": gi})
	soot.call("ch.shell", "stone.cut.b", Color(0.05, 0.036, 0.028), {"tint": Vector3(0.60, 0.58, 0.56), "sat": 0.15, "brown": Vector3(0.060, 0.043, 0.030), "black": Vector3(0.0115, 0.0110, 0.0108), "at": Vector3(0, 32.4, 59), "way": Vector3(0, 0.27, 0), "least": 0.34, "most": 0.84, "nscale": 0.9, "drips": 0.0})
	soot.call("ch.north", "plaster.white_stucco_02", Color(0.30, 0.22, 0.14), {"tint": Vector3(0.92, 0.72, 0.46), "at": Vector3(0, 32.2, 59), "way": Vector3(0, 0.34, 0), "greasy": 0.9})
	soot.call("ch.old", "rock.granite.tor", Color(0.10, 0.09, 0.08), {"tint": Vector3(0.88, 0.88, 0.90), "sat": 0.35, "at": Vector3(-1.0, 31, 59), "way": Vector3(0.062, 0.05, 0), "greasy": 0.6, "drips": 0.0, "nscale": 0.62, "tile": 2.3})
	soot.call("ch.cup", "rock.granite.tor", Color(0.06, 0.055, 0.05), {"tint": Vector3(0.80, 0.80, 0.82), "sat": 0.3, "at": Vector3(-1.0, 31, 59), "way": Vector3(0.05, 0.0, 0), "greasy": 1.0, "nscale": 0.15, "tile": 2.3})
	soot.call("ch.cheek", "stone.chiselled", Color(0.05, 0.035, 0.02), {"tint": Vector3(0.34, 0.27, 0.21), "at": Vector3(0, 31, 59), "way": Vector3(0, 0.30, 0), "least": 0.25, "greasy": 0.6, "drips": 0.8, "tile": 1.5})
	m.call("add", "ch.tier", {"mat": s.call("ls_chapels_tier.gdshader", "", {"each": EACH}), "gi": Color(0.10, 0.06, 0.03), "emit": Color(1.0, 0.52, 0.17), "e": 0.35, "lit": 1.0, "cast": false})
	m.call("add", "ch.gold", {"s": "sn_glow", "lib": "metal.gilt.leaf", "glow": Vector3(1.0, 0.60, 0.24), "energy": 0.85, "tile": 0.5, "rim": 0.45, "flick": 1.0, "lit": 1.0})
	var f := func(key: String, mid: Vector2, o: Dictionary) -> void:
		var q := ShaderMaterial.new()
		q.shader = load("res://longsong/shaders/ls_rings.gdshader")
		for e: Array in [["alb", "stone.chiselled", "albedo"], ["rgh", "stone.chiselled", "roughness"], ["alb2", "stone.travertine", "albedo"], ["rgh2", "stone.travertine", "roughness"]]:
			q.set_shader_parameter(e[0], m.call("tex", e[1], e[2]))
		q.set_shader_parameter("mid", mid)
		for e: String in o:
			q.set_shader_parameter(e, o[e])
		m.call("add", key, {"mat": q, "gi": o.get("gi", Color(0.18, 0.13, 0.10))})
	f.call("ch.floor", C + V(0, 59), {"r0": 1.02, "course": 0.86, "slab": 1.05, "way": 0.30, "spokes": 8.0, "r1": 6.02, "wedge": Vector2(200.0, 10.0), "brass": 0.0, "joint": 0.012, "joint_col": Vector3(0.03, 0.02, 0.016),
		"tint": Vector3(0.52, 0.40, 0.34), "tint2": Vector3(0.86, 0.80, 0.70), "rough": Vector2(0.62, 0.02), "rough2": Vector2(0.55, 0.05), "vary": 0.24, "worn": 0.75, "track": Vector3(2.95, 0.42, 1.0), "track2": Vector3(6.1, 0.30, 0.45)})
	f.call("ch.slick", A + V(0, 59), {"r0": 0.60, "course": 0.875, "slab": 1.1, "way": 0.0, "spokes": 1.0, "r1": 40.0, "wedge": Vector2(200.0, 10.0), "brass": 0.0, "joint": 0.014, "joint_col": Vector3(0.012, 0.009, 0.007),
		"tint": Vector3(0.135, 0.112, 0.094), "tint2": Vector3(0.135, 0.112, 0.094), "rough": Vector2(0.27, 0.05), "rough2": Vector2(0.27, 0.05), "vary": 0.42, "worn": 0.7, "track": Vector3(2.9, 0.7, 0.8), "gi": Color(0.05, 0.035, 0.025)})
	soot.call("ch.nich", "plaster.white_stucco_02", Color(0.42, 0.36, 0.30), {"tint": Vector3(1.0, 0.93, 0.84), "at": Vector3(0, 32.75, 59), "way": Vector3(0, 0.55, 0), "least": 0.0,
		"row": Vector4(A.x, A.y + 59.0, RED_AZ - 9.0 * RED_BY, RED_BY), "row_n": RED.size(), "row_y": 32.05, "row_out": _spent()})
	soot.call("ch.oldf", "stone.chiselled", Color(0.10, 0.09, 0.08), {"tint": Vector3(0.50, 0.47, 0.44), "at": Vector3(-4.0, 31, 59), "way": Vector3(0.055, 0, 0), "nscale": 0.4, "most": 0.75, "tile": 1.9})
	m.call("add", "ch.melt", {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.50, 0.13), "energy": 1.5, "tile": 0.4, "rim": 0.8, "lit": 1.0})
	var fl: ShaderMaterial = (m.call("mat", "flame") as ShaderMaterial).duplicate()      # (there are a thousand of them, and one stands ten metres off)
	for q: Array in [["core", Vector3(3.4, 2.05, 0.66)], ["mid", Vector3(1.25, 0.42, 0.040)], ["edge", Vector3(0.34, 0.045, 0.002)]]:
		fl.set_shader_parameter(q[0], q[1])
	m.call("add", "ch.flame", {"mat": fl, "cast": false, "lit": 1.0, "gi": Color(0.1, 0.05, 0.02), "emit": Color(1.0, 0.5, 0.2), "e": 0.8})
	m.call("add", "ch.fall", {"mat": s.call("ls_chapels_dust.gdshader", "", {}), "gi": Color(0.6, 0.6, 0.58), "cast": false})
	LsMats.variant(m, "m.drill", "ch.raw", {"tint": "d6d2cc", "gain": 0.95, "sat": 0.5})
	LsMats.variant(m, "m.lime", "ch.dust", {"tint": "f2f0ec", "gain": 1.25, "rough_add": 0.2, "macro_k": 0.5})
	LsMats.variant(m, "m.chis", "ch.rough", {"tint": "f6f2ec", "gain": 1.75, "sat": 0.3, "nscale": 1.2, "tile": 0.9})
	m.call("add", "ch.redg", {"s": "sn_glow", "lib": "glass.frosted", "glow": Vector3(1.0, 0.022, 0.006), "energy": 0.78, "tile": 0.4, "rim": 0.55, "flick": 1.0, "lit": 1.0})
	m.call("add", "ch.coal", {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.24, 0.04), "energy": 1.3, "tile": 0.3, "flick": 1.0, "lit": 1.0})
	LsMats.variant(m, "m.mold", "ch.wax", {"tint": "f6ecd8", "gain": 1.7, "sat": 0.4, "rough_mul": 0.5})
	LsMats.variant(m, "m.mantra", "ch.copper", {"lib": "metal.brass.burnished", "tint": "f0b088", "gain": 0.95, "sat": 0.9, "metal": 0.75, "both": true, "nscale": 0.15})
	LsMats.variant(m, "m.terra", "ch.chalk", {"tint": "e89078", "gain": 0.9})
	LsMats.variant(m, "m.red", "ch.rib", {"tint": "c4a090", "gain": 0.62, "sat": 0.55})
	LsMats.variant(m, "m.white", "ch.step", {"tint": "f4ead8", "gain": 1.05, "rough_mul": 0.55})
	LsMats.variant(m, "m.saff", "ch.butter", {"tint": "ffe2a0", "gain": 1.5, "sat": 0.9, "rough_mul": 0.45, "macro_k": 0.1})
	# (a mesh is lit by two bounces at most, and the Hall's comes in here as far as the middle of either room: so what the Lamp Hall is made of has a name of its own)
	for q: String in ["c.maro", "c.white", "c.wool", "ch.copper", "ch.melt", "ch.step", "m.beam", "m.beamd", "m.black", "m.brass", "m.brass2", "m.hone", "m.iron", "m.pale", "m.timb", "ch.old", "ch.oldf"]:
		LsMats.variant(m, q, "le." + q.get_slice(".", 1), {})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var m: RefCounted = z.get("mats")
	z.set_meta("start", [Vector3(-13.0, 0.1, -0.5), 180.0])
	_tent(k)
	_stones(k, m, z)
	_cell(k, m, z)
	_way(k, m, z)
	_theatre(k, m, z)
	_light(k, m, z)


# ------------------------------------------------------------------ surfaces that are turned about an axis, and what is cut through them
## a sheet of points with their normals: pts[column][row], columns along the wall, rows from its foot up
static func skin(k: Kit, key: String, pts: Array, nrm: Array, uv: Array) -> void:
	for c in pts.size() - 1:
		var a: PackedVector3Array = pts[c]
		var b: PackedVector3Array = pts[c + 1]
		var na: PackedVector3Array = nrm[c]
		var nb: PackedVector3Array = nrm[c + 1]
		var ua: PackedVector2Array = uv[c]
		var ub: PackedVector2Array = uv[c + 1]
		for r in a.size() - 1:
			if a[r].distance_squared_to(a[r + 1]) < 1e-8 and b[r].distance_squared_to(b[r + 1]) < 1e-8:
				continue
			M.q4(k, key, [a[r], b[r], b[r + 1], a[r + 1]], [na[r], nb[r], nb[r + 1], na[r + 1]], [ua[r], ub[r], ub[r + 1], ua[r + 1]])


## where the Founders' wall stands at this azimuth, and its web over it (u 1: where it springs, 0: at the eye)
static func bay(n: int, az: float) -> float:
	var d := deg_to_rad(az - (45.0 * n + 22.5))
	return LE * cos(d) + sqrt(LQ * LQ - LE * LE * sin(d) * sin(d))


static func up(y: float) -> float:
	return sqrt(clampf(1.0 - (y - SP) / (TOP - SP), 0.0, 1.0)) if y > SP else 1.0


static func web(n: int, az: float, u: float) -> Vector3:
	var r := EYE + (bay(n, az) - EYE) * u
	return Vector3(C.x + sin(deg_to_rad(az)) * r, SP + (TOP - SP) * (1.0 - u * u), C.y - cos(deg_to_rad(az)) * r)


static func wall_at(n: int, az: float, y: float) -> Vector3:
	var r := EYE + (bay(n, az) - EYE) * up(y)
	return Vector3(C.x + sin(deg_to_rad(az)) * r, y, C.y - cos(deg_to_rad(az)) * r)


static func az_of(p: Vector3, c: Vector2) -> float:
	return fposmod(rad_to_deg(atan2(p.x - c.x, -(p.z - c.y))), 360.0)


## AN OPENING through the Founders' wall: o (a point on its axis, inside the room), d (the way out), hw, h, rise: where its line meets the wall at (s across, y)
static func hit(op: Dictionary, s: float, y: float) -> Vector3:
	var o: Vector2 = op["o"]
	var d: Vector2 = op["d"]
	var e := V(-d.y, d.x)
	var t0 := 0.0
	var t1 := 9.0
	for i in 34:
		var t := (t0 + t1) * 0.5
		var p := o + e * s + d * t
		var q := p - C
		var az := fposmod(rad_to_deg(atan2(q.x, -q.y)), 360.0)
		var n := clampi(int(az / 45.0), 0, 7)
		if q.length() < EYE + (bay(n, az) - EYE) * up(y):
			t0 = t
		else:
			t1 = t
	var g := o + e * s + d * t0
	return Vector3(g.x, y, g.y)


static func head(op: Dictionary, q: float) -> float:
	return float(op["h"]) - float(op["rise"]) * q * q


## its line on the wall, from one foot over the crown to the other
static func edge(op: Dictionary, n := 20) -> PackedVector3Array:
	var l := PackedVector3Array([hit(op, -float(op["hw"]), 0.0)])
	var qs: Array = []
	for j in n + 1:
		qs.append(-1.0 + 2.0 * j / n)
	if float(op["h"]) > SP + 0.01 and head(op, 1.0) < SP - 0.01:      # (where the wall goes over into its web the line has a point, or a sliver of wall hangs in it)
		var c := sqrt((float(op["h"]) - SP) / float(op["rise"]))
		qs.append_array([-c, c])
		qs.sort()
	for q: float in qs:
		l.append(hit(op, q * float(op["hw"]), head(op, q)))
	l.append(hit(op, float(op["hw"]), 0.0))
	return l


static func openings() -> Array:
	var w := way(X0)
	var t := way_t(X0)
	return [
		{"o": V(DOOR_F["x"], 3.4), "d": V(0, -1), "hw": float(DOOR_F["w"]) * 0.5, "h": DOOR_F["h"], "rise": DOOR_F["rise"]},
		{"o": V(w.x, w.z) - V(t.x, t.z) * 3.0, "d": V(t.x, t.z), "hw": 0.84, "h": 2.36, "rise": 1.25},
		{"o": C + V(-0.70711, 0.70711) * 3.0, "d": V(-0.70711, 0.70711), "hw": 1.18, "h": 4.72, "rise": 3.1},
	]


# ------------------------------------------------------------------ the tent
static func _tent(k: Kit) -> void:
	var ops := openings()
	var lines: Array = []
	for op: Dictionary in ops:
		lines.append(edge(op))
	for n in 8:
		var az0 := 45.0 * n
		var az1 := az0 + 45.0
		# the columns of this bay: [azimuth, the foot of the wall there]
		var cols: Array = []
		var holes: Array = []
		for i in ops.size():
			var l: PackedVector3Array = lines[i]
			var h: Array = []
			for j in range(1, l.size() - 1):
				var a := az_of(l[j], C)
				if n == 0 and a > 300.0:
					a -= 360.0
				if a > az0 - 0.01 and a < az1 + 0.01:
					h.append(V(clampf(a, az0, az1), l[j].y))
			if h.size() > 1:
				h.sort_custom(func(p: Vector2, q: Vector2) -> bool: return p.x < q.x)
				holes.append(h)
		var from := az0
		for h: Array in holes:
			var a0: float = (h[0] as Vector2).x
			var a1: float = (h[h.size() - 1] as Vector2).x
			_piece(k, n, from, a0, [])
			_piece(k, n, a0, a1, h)
			from = a1
		_piece(k, n, from, az1, [])
		# what the shoulder and the knee must not pass
		var step := 5.0
		var a := az0
		while a < az1 - 0.01:
			var b := minf(a + step, az1)
			var pa := wall_at(n, a, 0.0)
			var pb := wall_at(n, b, 0.0)
			var free := false
			for i in ops.size():
				var op: Dictionary = ops[i]
				var mid := (pa + pb) * 0.5
				var rel := V(mid.x, mid.z) - (op["o"] as Vector2)
				var d: Vector2 = op["d"]
				if rel.dot(d) > 0.0 and absf(rel.dot(V(-d.y, d.x))) < float(op["hw"]) + pa.distance_to(pb) * 0.5:
					free = true
			if not free:
				var oa := (pa - Vector3(C.x, 0, C.y)).normalized() * 0.45
				var ob := (pb - Vector3(C.x, 0, C.y)).normalized() * 0.45
				k.sol_hull(PackedVector3Array([pa, pb, pa + oa, pb + ob, pa + Vector3(0, 3.4, 0), pb + Vector3(0, 3.4, 0), pa + oa + Vector3(0, 3.4, 0), pb + ob + Vector3(0, 3.4, 0)]))
			a = b
		# its edges: the foot, and the line where it springs
		var c := C + V(sin(deg_to_rad(az0 + 22.5)), -cos(deg_to_rad(az0 + 22.5))) * LE
		var run := M.Bow.new(c, LQ, az0 + 22.5 - 50.04, az0 + 22.5 + 50.04, true, 4.0)
		var gaps := func(g: float) -> Array:
			var out: Array = []
			for i in ops.size():
				var l: PackedVector3Array = lines[i]
				var s: Array = []
				for p: Vector3 in [l[0], l[1], l[l.size() - 2], l[l.size() - 1]]:
					var q := az_of(p, C)
					if q > az0 - 0.01 and q < az1 + 0.01 and (g < 1.0 or l[l.size() / 2].y > g):
						var qa := fposmod(rad_to_deg(atan2(p.x - c.x, -(p.z - c.y))) - (az0 + 22.5) + 180.0, 360.0) - 180.0
						s.append(run.at(az0 + 22.5 + qa))
				if s.is_empty():
					continue
				s.sort()
				if n == 4 and i == 2:
					s.append(run.L)
				if n == 5 and i == 2:
					s.push_front(0.0)
				out.append(V(float(s[0]) - 0.02, float(s[s.size() - 1]) + 0.02))
			return out
		P.mould(k, "m.grand", run, 0.0, P.skirting(0.30, 0.055), gaps.call(0.0))
		P.mould(k, "m.giltm", run, SP - 0.055, P.rail(0.11, 0.045), gaps.call(SP))
	for n in 8:
		_rib(k, 45.0 * n, 4.72 if n == 5 else 0.0)
	# the eye: a ring of gilt, and nothing in it
	k.push(k.at(Vector3(C.x, 0, C.y)))
	k.lathe("m.giltm", PackedVector2Array([V(EYE + 0.24, TOP - 0.02), V(EYE + 0.10, TOP - 0.20), V(EYE, TOP - 0.24), V(HOLE + 0.10, TOP - 0.22), V(HOLE + 0.03, TOP - 0.14), V(HOLE, TOP - 0.13), V(HOLE, TOP - 0.13), V(HOLE, TOP + 0.10)]), 48, 0.0, TAU, true)
	k.lathe("m.black", PackedVector2Array([V(HOLE, TOP + 0.10), V(HOLE, TOP + 0.95), V(HOLE, TOP + 0.95), V(0.0, TOP + 0.95)]), 40, 0.0, TAU, true)
	# the floor, its joints drawn from the middle; and in the middle the socket: cut, swept and empty
	var out := PackedVector2Array()
	var inn := PackedVector2Array()
	for j in 192:
		var az := 360.0 * j / 192.0
		var n := int(az / 45.0)
		out.append(V(sin(deg_to_rad(az)), -cos(deg_to_rad(az))) * (bay(n, az) + 0.02))
		inn.append(V(sin(deg_to_rad(az)), -cos(deg_to_rad(az))) * HOLE)
	k.band("ch.floor", out, inn, 0.0)
	k.lathe("ch.step", PackedVector2Array([V(HOLE, -0.30), V(HOLE, -0.012), V(HOLE + 0.012, 0.0005)]), 56, 0.0, TAU, true)
	k.flat("ch.step", P._disc(HOLE + 0.005, 56), -0.30)
	k.lathe("m.brass", PackedVector2Array([V(HOLE + 0.012, 0.0), V(HOLE + 0.016, 0.004), V(HOLE + 0.034, 0.004), V(HOLE + 0.038, 0.0)]), 56, 0.0, TAU, true)
	k.pop()
	k.sol_floor(PackedVector2Array([V(-23.3, -0.2), V(-8.7, -0.2), V(-8.7, 14.2), V(-23.3, 14.2)]), 0.0, 0.6)
	# from the hall's half of the wall to this one: the opening goes through on the straight, and comes out on a curve
	var l: PackedVector3Array = lines[0]
	var row0 := PackedVector3Array()
	var row1 := PackedVector3Array()
	for p: Vector3 in l:
		row0.append(p)
		row1.append(Vector3(p.x, p.y, -1.1))
	_reveal(k, "m.lime", row0, row1)
	k.push(Transform3D.IDENTITY)
	var fl := PackedVector2Array([V(-14.2, -1.1), V(-11.8, -1.1)])
	for j in range(l.size() - 2, 0, -1):
		fl.append(V(l[j].x, l[j].z))
	k.flat("m.hone", fl, 0.004)
	k.quad("m.hone", Vector3(-14.2, -0.03, -1.1), Vector3(-11.8, -0.03, -1.1), Vector3(-11.8, 0.004, -1.1), Vector3(-14.2, 0.004, -1.1), Vector3.FORWARD)
	k.sol_floor(PackedVector2Array([V(-14.6, -1.1), V(-11.4, -1.1), V(-11.4, 1.0), V(-14.6, 1.0)]), 0.0, 0.6)
	k.pop()
	for e: float in [-1.0, 1.0]:
		var x := -13.0 + e * 1.2
		var zz := (l[0] if absf(l[0].x - x) < 0.2 else l[l.size() - 1]).z
		k.sol_box(minf(x, x + e * 0.5), 0.0, -1.1, maxf(x, x + e * 0.5), 3.6, zz + 0.05)
	k.sol_box(-14.2, 3.2, -1.1, -11.8, 4.2, 0.9)
	_line(k, "ch.step", l, V(0, -1), 0.13, 0.05)


## some of a bay: the wall from its foot (or from the line of a hole) to where it springs, and the web over that
static func _piece(k: Kit, n: int, a0: float, a1: float, hole: Array) -> void:
	if a1 - a0 < 1e-3:
		return
	var at: Array = []
	if hole.is_empty():
		var m := maxi(1, ceili((a1 - a0) / 3.0))
		for j in m + 1:
			at.append(V(lerpf(a0, a1, float(j) / m), 0.0))
	else:
		at = hole
	var nw := func(az: float) -> Vector3:      # (the wall's own normal: to the middle of its bay)
		var c := C + V(sin(deg_to_rad(45.0 * n + 22.5)), -cos(deg_to_rad(45.0 * n + 22.5))) * LE
		var p := wall_at(n, az, 0.0)
		return Vector3(c.x - p.x, 0, c.y - p.z).normalized()
	var W: Array = []
	var Wn: Array = []
	var Wu: Array = []
	var B: Array = []
	var Bn: Array = []
	var Bu: Array = []
	for q: Vector2 in at:
		var f := minf(q.y, SP)
		var pw := PackedVector3Array()
		var nn := PackedVector3Array()
		var uu := PackedVector2Array()
		var N: Vector3 = nw.call(q.x)
		for r in 3:
			var y := lerpf(f, SP, r / 2.0)
			pw.append(wall_at(n, q.x, y))
			nn.append(N)
			uu.append(V(deg_to_rad(q.x) * 6.6, -y))
		W.append(pw)
		Wn.append(nn)
		Wu.append(uu)
		var u0 := up(q.y)
		var pb := PackedVector3Array()
		var nb := PackedVector3Array()
		var ub := PackedVector2Array()
		for r in 19:
			var u := u0 * (1.0 - r / 18.0)
			pb.append(web(n, q.x, u))
			var e := 0.05
			var da := web(n, q.x + e, maxf(u, 0.02)) - web(n, q.x - e, maxf(u, 0.02))
			var du := web(n, q.x, u + 0.01) - web(n, q.x, u - 0.01)
			var nx := da.cross(du).normalized()
			if nx.dot(Vector3(C.x, 1.0, C.y) - pb[r]) < 0.0:
				nx = -nx
			nb.append(nx)
			ub.append(V(deg_to_rad(q.x) * 6.6, -SP - (1.0 - u) * 7.9))
		B.append(pb)
		Bn.append(nb)
		Bu.append(ub)
	skin(k, "ch.web", W, Wn, Wu)
	skin(k, "ch.web", B, Bn, Bu)


## the inside of an opening: from its line on the one face to its line on the other. Its light side is toward the middle of it
static func _reveal(k: Kit, key: String, a: PackedVector3Array, b: PackedVector3Array) -> void:
	var c := Vector3.ZERO
	for p: Vector3 in a:
		c += p
	c /= a.size()
	var c1 := Vector3.ZERO
	for p: Vector3 in b:
		c1 += p
	c1 /= b.size()
	var ax := (c1 - c).normalized()
	var acc := 0.0
	for j in a.size() - 1:
		var t := (a[j + 1] - a[j])
		var n := t.cross(ax).normalized()
		var m := (a[j] + a[j + 1]) * 0.5
		if n.dot(Vector3(c.x, minf(m.y, 1.4), c.z) + ax * (m - c).dot(ax) - m) < 0.0:
			n = -n
		var n0 := n
		var n1 := n
		if j > 0 and j < a.size() - 2:      # (the head is smooth; the jambs are flat)
			if j > 1:
				var q := (a[j] - a[j - 1]).cross(ax).normalized()
				n0 = (n + (q if q.dot(n) > 0.0 else -q)).normalized()
			if j < a.size() - 3:
				var q := (a[j + 2] - a[j + 1]).cross(ax).normalized()
				n1 = (n + (q if q.dot(n) > 0.0 else -q)).normalized()
		var l := t.length()
		M.q4(k, key, [a[j], a[j + 1], b[j + 1], b[j]], [n0, n1, n1, n0], [V(0, -acc), V(0, -acc - l), V(a[j + 1].distance_to(b[j + 1]), -acc - l), V(a[j].distance_to(b[j]), -acc)])
		acc += l


## a moulding round an opening's line, on the room's side of the wall: w broad, d proud
static func _line(k: Kit, key: String, l: PackedVector3Array, d: Vector2, w: float, pr: float) -> void:
	var ax := Vector3(d.x, 0, d.y)
	var x := ax.cross(Vector3.UP).normalized()
	var out := PackedVector3Array()
	for j in l.size():
		var t := (l[mini(j + 1, l.size() - 1)] - l[maxi(j - 1, 0)])
		t -= ax * t.dot(ax)
		var n := t.cross(ax).normalized()
		if j == 0 or j == l.size() - 1:
			n = x * (1.0 if x.dot(l[j] - l[l.size() / 2]) > 0.0 else -1.0)
		elif n.dot(l[j] - Vector3(l[l.size() / 2].x, 0.5, l[l.size() / 2].z)) < 0.0:
			n = -n
		out.append(n)
	var on := func(p: Vector3, n: Vector3, g: float, lift: float) -> Vector3:      # (g out from the line, and laid back onto the wall)
		var q := p + n * g
		var r := V(q.x, q.z) - C
		var az := fposmod(rad_to_deg(atan2(r.x, -r.y)), 360.0)
		var R := EYE + (bay(clampi(int(az / 45.0), 0, 7), az) - EYE) * up(q.y)
		var s := V(sin(deg_to_rad(az)), -cos(deg_to_rad(az))) * (R - lift)
		return Vector3(C.x + s.x, q.y, C.y + s.y)
	var acc := 0.0
	for j in l.size() - 1:
		var a0: Vector3 = l[j]
		var a1: Vector3 = l[j + 1]
		var i0: Vector3 = on.call(a0, out[j], -0.004, pr)
		var i1: Vector3 = on.call(a1, out[j + 1], -0.004, pr)
		var o0: Vector3 = on.call(a0, out[j], w, pr)
		var o1: Vector3 = on.call(a1, out[j + 1], w, pr)
		var b0: Vector3 = on.call(a0, out[j], w, -0.02)
		var b1: Vector3 = on.call(a1, out[j + 1], w, -0.02)
		var ln := a0.distance_to(a1)
		var nf := -(a0 - Vector3(C.x, a0.y, C.y)).normalized()
		M.q4(k, key, [i0, i1, o1, o0], [nf, nf, nf, nf], [V(acc, 0), V(acc + ln, 0), V(acc + ln, -w), V(acc, -w)])
		M.q4(k, key, [o0, o1, b1, b0], [out[j], out[j + 1], out[j + 1], out[j]], [V(acc, 0), V(acc + ln, 0), V(acc + ln, -pr), V(acc, -pr)])
		M.q4(k, key, [i0, i1, a1 + ax * 0.02, a0 + ax * 0.02], [-out[j], -out[j + 1], -out[j + 1], -out[j]], [V(acc, 0), V(acc + ln, 0), V(acc + ln, -pr), V(acc, -pr)])
		acc += ln


## A RIB: a pier against the arris between two bays, and the half of a parabola it goes over into. foot: it ends on an arch's crown and not on the floor
static func _rib(k: Kit, az: float, foot: float) -> void:
	var a := deg_to_rad(az)
	var x := Vector3(sin(a), 0, -cos(a))
	var t := Vector3(cos(a), 0, sin(a))
	var o := Vector3(C.x, 0, C.y)
	var R := 6.349
	var hb := 0.15
	var d := 0.30
	var L: Array = []      # [on the arris (r, y), the way in]
	if foot <= 0.0:
		for y: float in [0.0, 1.5, SP]:
			L.append([V(R, y), V(-1, 0)])
	var u0 := up(foot) if foot > 0.0 else 1.0
	for j in 25:
		var u := u0 * (1.0 - j / 24.0)
		var n := V(-2.0 * (TOP - SP) * u, -(R - EYE)).normalized()
		if j == 0 and foot <= 0.0:
			n = (n + V(-1, 0)).normalized()
		L.append([V(EYE + (R - EYE) * u, SP + (TOP - SP) * (1.0 - u * u)), n])
	var at := func(q: Vector2, s: float) -> Vector3: return o + x * q.x + Vector3(0, q.y, 0) + t * s
	var v := func(q: Vector2) -> Vector3: return x * q.x + Vector3(0, q.y, 0)
	var acc := 0.0
	for j in L.size() - 1:
		var p0: Vector2 = L[j][0]
		var p1: Vector2 = L[j + 1][0]
		var n0: Vector2 = L[j][1]
		var n1: Vector2 = L[j + 1][1]
		if p0.distance_to(p1) < 1e-4:
			continue
		var i0 := p0 + n0 * d
		var i1 := p1 + n1 * d
		var ln := p0.distance_to(p1)
		var N0: Vector3 = v.call(n0)
		var N1: Vector3 = v.call(n1)
		for e: float in [-1.0, 1.0]:
			M.q4(k, "ch.rib", [at.call(p0 - n0 * 0.25, e * hb), at.call(p1 - n1 * 0.25, e * hb), at.call(i1, e * hb), at.call(i0, e * hb)], [t * e, t * e, t * e, t * e], [V(acc, 0.25), V(acc + ln, 0.25), V(acc + ln, -d), V(acc, -d)])
			# a fillet of gilt along either edge
			var f0 := i0 - n0 * 0.045
			var f1 := i1 - n1 * 0.045
			M.q4(k, "m.giltm", [at.call(f0, e * (hb + 0.014)), at.call(f1, e * (hb + 0.014)), at.call(i1 + n1 * 0.014, e * (hb + 0.014)), at.call(i0 + n0 * 0.014, e * (hb + 0.014))], [t * e, t * e, t * e, t * e], [V(acc, 0), V(acc + ln, 0), V(acc + ln, -0.06), V(acc, -0.06)])
			M.q4(k, "m.giltm", [at.call(i0 + n0 * 0.014, e * (hb + 0.014)), at.call(i1 + n1 * 0.014, e * (hb + 0.014)), at.call(i1 + n1 * 0.014, e * (hb - 0.04)), at.call(i0 + n0 * 0.014, e * (hb - 0.04))], [N0, N1, N1, N0], [V(acc, 0), V(acc + ln, 0), V(acc + ln, -0.05), V(acc, -0.05)])
		M.q4(k, "ch.rib", [at.call(i0, -hb), at.call(i1, -hb), at.call(i1, hb), at.call(i0, hb)], [N0, N1, N1, N0], [V(acc, -hb), V(acc + ln, -hb), V(acc + ln, hb), V(acc, hb)])
		# ... and down its middle a bead
		var w := 0.030
		M.q4(k, "m.giltm", [at.call(i0 + n0 * 0.004, -w), at.call(i1 + n1 * 0.004, -w), at.call(i1 + n1 * 0.026, 0.0), at.call(i0 + n0 * 0.026, 0.0)], [N0 - t * 0.8, N1 - t * 0.8, N1, N0], [V(acc, 0), V(acc + ln, 0), V(acc + ln, 0.03), V(acc, 0.03)])
		M.q4(k, "m.giltm", [at.call(i0 + n0 * 0.026, 0.0), at.call(i1 + n1 * 0.026, 0.0), at.call(i1 + n1 * 0.004, w), at.call(i0 + n0 * 0.004, w)], [N0, N1, N1 + t * 0.8, N0 + t * 0.8], [V(acc, 0), V(acc + ln, 0), V(acc + ln, 0.03), V(acc, 0.03)])
		acc += ln
	k.push(Transform3D(Basis(t, Vector3.UP, -x), o + x * (R - d)))      # (x along the wall, +z into the room)
	if foot <= 0.0:
		k.bx("m.grand", -hb - 0.06, 0.0, -0.35, hb + 0.06, 0.34, 0.06, 0.02, "bn")
		k.bx("m.giltm", -hb - 0.03, 0.34, -0.30, hb + 0.03, 0.40, 0.03, 0.01, "bn")
		for y: float in [SP - 0.06]:
			k.bx("m.giltm", -hb - 0.035, y, -0.30, hb + 0.035, y + 0.12, 0.035, 0.012, "n")
		k.sol_box(-hb - 0.04, 0.0, -0.5, hb + 0.04, 3.4, 0.05)
	k.pop()
	if foot > 0.0:      # a boss closes its end, where it comes down on the crown of the arch
		var p0: Vector2 = L[0][0]
		var n0: Vector2 = L[0][1]
		var down: Vector3 = v.call(V(-n0.y, n0.x))
		k.push(Transform3D(Basis(t, down, t.cross(down)), at.call(p0 + n0 * (d * 0.5 - 0.02), 0.0)))
		k.lathe("m.giltm", PackedVector2Array([V(0.205, -0.07), V(0.240, -0.05), V(0.240, -0.01), V(0.195, 0.035), V(0.10, 0.070), V(0.085, 0.092), V(0.0, 0.112)]), 32)
		k.pop()


# ------------------------------------------------------------------ the eight
const DEEP := 0.30


static func stone_xf(j: int) -> Transform3D:      # (its own +z looks away from the socket: one goes round them on the outside, and nobody has any business in the middle)
	var az := 22.5 + 45.0 * j
	var a := deg_to_rad(az)
	return Transform3D(Basis(Vector3.UP, P.face(az)), Vector3(C.x + sin(a) * RS, 0, C.y - cos(a) * RS))


## the line of a founder's glass, foot to head: [r, y]
static func _glass(lo: float, hi: float) -> PackedVector2Array:
	var pr := PackedVector2Array()
	for j in 17:
		var t := j / 16.0
		pr.append(V(0.36 + 0.34 * pow(1.0 - t * t, 1.5), lerpf(lo, hi, t)))
	return pr


static func _stones(k: Kit, m: RefCounted, z: Variant) -> void:
	var p := k.part("ch_glass", 0.0)
	var key := "ch.alab"
	p.lathe(key, PackedVector2Array([V(0.86, 0.0), V(0.86, 0.13), V(0.83, 0.16), V(0.83, 0.16), V(0.74, 0.175), V(0.72, 0.20), V(0.72, 0.32), V(0.74, 0.35), V(0.76, 0.38), V(0.74, 0.42), V(0.70, 0.46)]), 48)
	p.lathe(key, _glass(0.46, 1.46), 48)
	var hi := _glass(3.10, 2.10)
	hi.reverse()
	p.lathe(key, hi, 48)
	p.lathe(key, PackedVector2Array([V(0.70, 3.10), V(0.74, 3.14), V(0.76, 3.18), V(0.74, 3.22), V(0.70, 3.25), V(0.70, 3.25), V(0.60, 3.27), V(0.34, 3.35), V(0.14, 3.40), V(0.09, 3.44), V(0.09, 3.47), V(0.05, 3.52), V(0.0, 3.53)]), 48)
	_waist(p, key, 1.46, 2.10)
	for y: float in [1.455, 2.105]:
		p.lathe("m.giltm", PackedVector2Array([V(0.362, y - 0.028), V(0.392, y - 0.012), V(0.392, y + 0.012), V(0.362, y + 0.028)]), 40)
	for j in 8:
		var xf := stone_xf(j)
		k.put("ch_glass", xf)
		k.push(xf)
		k.sol_cyl(Vector3.ZERO, 0.84, 3.3)
		_step(k, [0.42, 0.55, 0.66, 0.40, 0.60, 0.0, 1.0, 0.34][j])
		_foot_lamps(k, j)
		k.pop()
	_things(k)
	_left(k)


## the waist: a drum of the stone, and right through it a hollow as high as a forearm, lined with leaf
static func _waist(k: Kit, key: String, y0: float, y1: float) -> void:
	var r := 0.36
	var hw := 0.255
	var sill := y0 + 0.02
	var h := 0.595
	var rise := 0.36
	var n := 18
	for e: float in [1.0, -1.0]:
		var P0: Array = []
		var N0: Array = []
		var U0: Array = []
		for j in n + 1:
			var q := -1.0 + 2.0 * j / n
			var x := q * hw
			var zz := e * sqrt(r * r - x * x)
			var nn := Vector3(x, 0, zz).normalized()
			var t := sill + h - rise * q * q
			P0.append(PackedVector3Array([Vector3(x, t, zz), Vector3(x, y1, zz)]))
			N0.append(PackedVector3Array([nn, nn]))
			U0.append(PackedVector2Array([V(x, -t), V(x, -y1)]))
			if j > 0:
				var x0 := hw * (-1.0 + 2.0 * (j - 1) / n)
				var z0 := e * sqrt(r * r - x0 * x0)
				k.quad(key, Vector3(x0, y0, z0), Vector3(x, y0, zz), Vector3(x, sill, zz), Vector3(x0, sill, z0), Vector3(x + x0, 0, zz + z0).normalized())
		skin(k, key, P0, N0, U0)
	var a0 := asin(hw / r)
	for e: float in [1.0, -1.0]:      # its two cheeks
		var P1: Array = []
		var N1: Array = []
		var U1: Array = []
		for j in 13:
			var a := lerpf(a0, PI - a0, j / 12.0)
			var nn := Vector3(sin(a) * e, 0, cos(a))
			P1.append(PackedVector3Array([nn * r + Vector3(0, y0, 0), nn * r + Vector3(0, sill + h - rise, 0), nn * r + Vector3(0, y1, 0)]))
			N1.append(PackedVector3Array([nn, nn, nn]))
			U1.append(PackedVector2Array([V(a * r, -y0), V(a * r, -y0 - 0.2), V(a * r, -y1)]))
		skin(k, key, P1, N1, U1)
	var f := PackedVector3Array([Vector3(-hw, sill, sqrt(r * r - hw * hw))])
	var b := PackedVector3Array([Vector3(-hw, sill, -sqrt(r * r - hw * hw))])
	for j in n + 1:
		var q := -1.0 + 2.0 * j / n
		var zz := sqrt(r * r - q * hw * q * hw)
		f.append(Vector3(q * hw, sill + h - rise * q * q, zz))
		b.append(Vector3(q * hw, sill + h - rise * q * q, -zz))
	f.append(Vector3(hw, sill, sqrt(r * r - hw * hw)))
	b.append(Vector3(hw, sill, -sqrt(r * r - hw * hw)))
	_reveal(k, "ch.gold", f, b)
	for j in n:
		var xa := hw * (-1.0 + 2.0 * j / n)
		var xb := hw * (-1.0 + 2.0 * (j + 1) / n)
		var za := sqrt(r * r - xa * xa)
		var zb := sqrt(r * r - xb * xb)
		k.quad("ch.gold", Vector3(xa, sill, za), Vector3(xb, sill, zb), Vector3(xb, sill, -zb), Vector3(xa, sill, -za), Vector3.UP)


## the step before a stone, and what knees have made of it (0: nothing)
static func _step(k: Kit, worn: float) -> void:
	var y := 0.14
	var hw := 0.60
	var z0 := 0.80
	var z1 := 1.44
	var nx := 28
	var nz := 14
	var f := func(x: float, zz: float) -> float:
		var d := 0.0
		for e: float in [-1.0, 1.0]:
			d += exp(-pow((x - e * 0.155) / 0.115, 2.0) - pow((zz - 1.17) / 0.17, 2.0))
		d += 0.35 * exp(-pow(x / 0.34, 2.0) - pow((zz - 1.40) / 0.12, 2.0))      # (and its edge, by toes)
		return y - 0.052 * worn * d
	var rows: Array = []
	for r in nz + 1:
		var row := PackedVector3Array()
		var zz := lerpf(z0, z1, float(r) / nz)
		for c in nx + 1:
			var x := lerpf(-hw, hw, float(c) / nx)
			row.append(Vector3(x, f.call(x, zz), zz))
		rows.append(row)
	k.sheet("ch.step", rows, false, -1.0)
	for c in nx:
		var xa := lerpf(-hw, hw, float(c) / nx)
		var xb := lerpf(-hw, hw, float(c + 1) / nx)
		k.quad("ch.step", Vector3(xa, 0, z1), Vector3(xb, 0, z1), Vector3(xb, f.call(xb, z1), z1), Vector3(xa, f.call(xa, z1), z1), Vector3.BACK)
	for e: float in [-1.0, 1.0]:
		k.quad("ch.step", Vector3(e * hw, 0, z0 - 0.25), Vector3(e * hw, 0, z1), Vector3(e * hw, y, z1), Vector3(e * hw, y, z0 - 0.25), Vector3(e, 0, 0))
	k.flat("ch.step", PackedVector2Array([V(-hw, z0 - 0.25), V(hw, z0 - 0.25), V(hw, z0), V(-hw, z0)]), y)
	k.sol_box(-hw, 0.0, 0.5, hw, y - 0.02, z1)


static func _foot_lamps(k: Kit, j: int) -> void:
	for e: float in [-1.0, 1.0]:
		k.bx("ch.step", minf(e * 0.66, e * 1.06), 0.0, 0.62, maxf(e * 0.66, e * 1.06), 0.10, 0.96, 0.015, "b")
		k.sol_box(minf(e * 0.66, e * 1.06), 0.0, 0.62, maxf(e * 0.66, e * 1.06), 0.10, 0.96)
		for q: Array in [[0.76, 0.88], [0.90, 0.80], [0.98, 0.90], [0.80, 0.74]]:
			P.light_butter(k, Vector3(e * float(q[0]), 0.10, float(q[1])), float(j), 1.15)
	# (and one on the floor behind: or the middle, where nobody goes, would be the only dark in the room that is not meant)
	P.light_butter(k, Vector3(0.0, 0.0, -0.98), float(j), 1.0)


# ------------------------------------------------------------------ what they carried
## a pair of sandals, a sieve, a lamp, a plumb line, a lens, a balance, a broom, a bell-rope: in this order, from the hall's door eastward. Each stands (or hangs) in its hollow;
## the hollow's own floor is y 0, its crown 0.58
static func _things(k: Kit) -> void:
	for j in 8:
		k.push(stone_xf(j) * Transform3D(Basis.IDENTITY, Vector3(0, 1.481, 0)))
		match j:
			0:
				_sandals(k)
			1:
				_sieve(k)
			2:
				k.push(k.at(Vector3(0, 0, 0.06)))
				k.lathe("m.brass2", PackedVector2Array([V(0.085, 0.0), V(0.090, 0.012), V(0.050, 0.030), V(0.020, 0.055), V(0.017, 0.10), V(0.030, 0.115), V(0.017, 0.13), V(0.020, 0.16), V(0.075, 0.20), V(0.098, 0.255), V(0.102, 0.262), V(0.092, 0.258)]), 28)
				k.lathe("ch.melt", PackedVector2Array([V(0.096, 0.250), V(0.0, 0.246)]), 20)
				k.put(P.flame(k, 0.034, 0.125), k.at(Vector3(0, 0.236, 0)))
				k.pop()
			3:
				k.tube("m.rope", PackedVector3Array([Vector3(0, 0.60, 0.05), Vector3(0, 0.215, 0.05)]), 0.0055, 6)
				k.lathe_at("m.brass2", V(0, 0.05), PackedVector2Array([V(0.0, 0.055), V(0.012, 0.075), V(0.046, 0.140), V(0.050, 0.160), V(0.046, 0.176), V(0.018, 0.186), V(0.013, 0.205), V(0.006, 0.222), V(0.0, 0.222)]), 24)
				k.bx("m.pale", -0.055, 0.0, 0.046, 0.055, 0.004, 0.054, 0.0, "b")      # (under its point a scratch somebody has filled with chalk)
				k.bx("m.pale", -0.004, 0.0, -0.005, 0.004, 0.004, 0.105, 0.0, "b")
			4:
				_lens(k)
			5:
				_balance(k)
			6:
				_whisk(k)
			7:
				_bellrope(k)
		k.pop()


static func _sole(l: float, w: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for j in 26:
		var a := TAU * j / 26.0
		var y := -cos(a)
		var hw := w * (0.40 + 0.10 * smoothstep(-0.2, 0.7, y) - 0.05 * exp(-pow((y + 0.15) / 0.35, 2.0)))
		p.append(V(sin(a) * hw, y * l * 0.5))
	return p


static func _sandals(k: Kit) -> void:
	k.tube("m.beamd", PackedVector3Array([Vector3(-0.21, 0.505, 0.03), Vector3(0.21, 0.505, 0.03)]), 0.010, 7, true)
	for e: float in [-1.0, 1.0]:
		var xf := k.at(Vector3(e * 0.098, 0.255, 0.045 + 0.012 * e), e * 0.16)
		k.push(xf)
		var sole := _sole(0.30, 0.165)
		P.slab(k, "m.reed", sole, -0.011, 0.011)
		k.tube("m.rope", PackedVector3Array([Vector3(0, 0.080, 0.012), Vector3(e * 0.012, 0.060, 0.045), Vector3(-0.062, -0.055, 0.016)]), 0.0065, 5)
		k.tube("m.rope", PackedVector3Array([Vector3(0, 0.080, 0.012), Vector3(e * 0.012, 0.060, 0.045), Vector3(0.062, -0.055, 0.016)]), 0.0065, 5)
		k.tube("m.rope", PackedVector3Array([Vector3(-0.045, -0.115, 0.0), Vector3(-0.030, -0.02, -0.03), Vector3(0.0, 0.245, -0.022), Vector3(0.030, -0.02, -0.03), Vector3(0.045, -0.115, 0.0)]), 0.0045, 5)
		if e < 0.0:      # (seen from the front this is the right one)
			k.lathe_z("m.black", Vector3(0.006, 0.075, 0.0115), 0.030, 0.0015, 14)
			k.lathe_z("m.black", Vector3(0.0, -0.105, 0.0115), 0.024, 0.0015, 14)
		k.pop()


static func _sieve(k: Kit) -> void:
	k.push(Transform3D(Basis(Vector3.RIGHT, -0.16), Vector3(0, 0.0, 0.10)))
	k.push(k.at(Vector3(0, 0.205, 0)))
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	k.lathe("m.timb", PackedVector2Array([V(0.196, -0.055), V(0.203, -0.055), V(0.203, 0.055), V(0.196, 0.055), V(0.196, -0.055)]), 40)
	k.lathe("m.timb", PackedVector2Array([V(0.203, 0.030), V(0.209, 0.030), V(0.209, 0.058), V(0.203, 0.058)]), 40)
	k.pop()
	for j in 15:
		var x := 0.194 * (-1.0 + 2.0 * (j + 0.5) / 15.0)
		var h := sqrt(0.196 * 0.196 - x * x)
		k.tube("m.reed", PackedVector3Array([Vector3(x, -h, -0.045), Vector3(x, h, -0.045)]), 0.0024, 4)
		k.tube("m.reed", PackedVector3Array([Vector3(-h, x, -0.042), Vector3(h, x, -0.042)]), 0.0024, 4)
	k.pop()
	k.pop()


static func _lens(k: Kit) -> void:
	k.push(k.at(Vector3(0, 0, 0.06), 0.18))
	k.lathe("m.brass2", PackedVector2Array([V(0.088, 0.0), V(0.092, 0.012), V(0.040, 0.026), V(0.012, 0.05), V(0.010, 0.125), V(0.018, 0.135)]), 24)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0.305, 0)))
	k.lathe("m.brass2", PackedVector2Array([V(0.158, -0.018), V(0.174, -0.018), V(0.180, 0.0), V(0.174, 0.018), V(0.158, 0.018), V(0.154, 0.0), V(0.158, -0.018)]), 44)
	k.lathe("m.bulb", PackedVector2Array([V(0.157, -0.004), V(0.12, -0.020), V(0.06, -0.031), V(0.0, -0.034)]), 32, 0.0, TAU, true)
	k.lathe("m.bulb", PackedVector2Array([V(0.157, 0.004), V(0.12, 0.020), V(0.06, 0.031), V(0.0, 0.034)]), 32)
	k.pop()
	for e: float in [-1.0, 1.0]:
		k.ball("m.brass2", Vector3(e * 0.186, 0.305, 0), 0.012, 8)
	k.pop()


static func _balance(k: Kit) -> void:
	k.push(k.at(Vector3(0, 0, 0.05), -0.10))
	k.lathe("m.brass2", PackedVector2Array([V(0.075, 0.0), V(0.078, 0.012), V(0.030, 0.026), V(0.010, 0.045), V(0.008, 0.40), V(0.015, 0.41), V(0.008, 0.43), V(0.0, 0.46)]), 20)
	var tilt := 0.045
	k.push(Transform3D(Basis(Vector3.BACK, tilt), Vector3(0, 0.405, 0.012)))
	k.tube("m.brass2", PackedVector3Array([Vector3(-0.185, 0.0, 0), Vector3(-0.09, 0.016, 0), Vector3(0, 0.020, 0), Vector3(0.09, 0.016, 0), Vector3(0.185, 0.0, 0)]), PackedFloat32Array([0.0035, 0.0055, 0.008, 0.0055, 0.0035]), 7, true)
	k.tube("m.brass2", PackedVector3Array([Vector3(0, 0.02, 0.004), Vector3(0, -0.13, 0.004)]), 0.0025, 5)
	k.pop()
	for e: float in [-1.0, 1.0]:
		var top := Vector3(e * 0.185, 0.405 + e * 0.185 * tilt, 0.012)
		var py := top.y - 0.245
		for j in 3:
			var a := TAU * (j + 0.25) / 3.0
			k.tube("m.brass2", PackedVector3Array([top, Vector3(top.x + cos(a) * 0.060, py + 0.004, 0.012 + sin(a) * 0.060)]), 0.0014, 4)
		k.push(k.at(Vector3(top.x, py, 0.012)))
		k.lathe("m.brass2", PackedVector2Array([V(0.0, -0.018), V(0.030, -0.013), V(0.055, -0.001), V(0.064, 0.006), V(0.055, 0.002), V(0.030, -0.009), V(0.0, -0.014)]), 20)
		if e < 0.0:
			k.lathe("m.days", PackedVector2Array([V(0.040, -0.006), V(0.018, 0.010), V(0.0, 0.017)]), 14)
		k.pop()
	k.pop()


## the broom: the hollow was made too low for it, and the stone was cut again
static func _whisk(k: Kit) -> void:
	k.push(k.at(Vector3(0, 0, 0.07)))
	k.lathe("m.reed", PackedVector2Array([V(0.150, 0.0), V(0.136, 0.06), V(0.100, 0.16), V(0.055, 0.25), V(0.028, 0.31), V(0.024, 0.33)]), 26)
	for j in 44:
		var a := TAU * j / 44.0
		var r := 0.150 + 0.018 * sin(j * 5.1)
		k.tube("m.reed", PackedVector3Array([Vector3(cos(a) * r, 0.002, sin(a) * r * 0.62), Vector3(cos(a) * 0.108, 0.15, sin(a) * 0.090), Vector3(cos(a) * 0.036, 0.29, sin(a) * 0.036)]), 0.0040, 4)
	for y: float in [0.235, 0.262, 0.289]:
		var r := lerpf(0.066, 0.036, (y - 0.235) / 0.054)
		k.lathe("m.rope", PackedVector2Array([V(r - 0.004, y - 0.008), V(r + 0.006, y), V(r - 0.004, y + 0.008)]), 18)
	k.tube("m.timb", PackedVector3Array([Vector3(0, 0.28, 0), Vector3(0.004, 0.45, 0), Vector3(0, 0.63, 0)]), 0.0165, 9)
	k.pop()
	# the notch
	k.push(k.at(Vector3(0, 0.555, 0.07)))
	k.lathe("m.black", PackedVector2Array([V(0.036, 0.0), V(0.030, 0.06), V(0.0, 0.06)]), 14, 0.0, TAU, true)
	k.pop()


static func _bellrope(k: Kit) -> void:
	k.push(k.at(Vector3(0, 0, 0.05)))
	k.tube("m.rope", PackedVector3Array([Vector3(0, 0.60, 0), Vector3(0.002, 0.48, 0)]), 0.0175, 9)
	var n := 7
	for j in n:      # what the hands go round: wool, in two colours
		var y := 0.485 - 0.038 * j
		k.lathe("c.maro" if j % 2 == 0 else "c.white", PackedVector2Array([V(0.026, y - 0.038), V(0.036, y - 0.028), V(0.038, y - 0.018), V(0.035, y - 0.006), V(0.026, y)]), 14)
	var pts := PackedVector3Array([Vector3(0.0, 0.235, 0.0)])
	for j in 40:      # ... and its end, in a coil
		var t := j / 39.0
		var a := t * TAU * 2.6 + 0.6
		var r := lerpf(0.045, 0.165, smoothstep(0.0, 0.8, t))
		pts.append(Vector3(cos(a) * r, lerpf(0.15, 0.017, minf(1.0, t * 2.4)) + 0.034 * smoothstep(0.62, 1.0, t), sin(a) * r * 0.86))
	k.tube("m.rope", pts, 0.0165, 8, true)
	k.pop()


# ------------------------------------------------------------------ what people leave
## on the left-hand stone before each founder there is, among the lamps, what is brought to that one
static func _left(k: Kit) -> void:
	for j in 8:
		k.push(stone_xf(j) * Transform3D(Basis.IDENTITY, Vector3(-0.86, 0.10, 0.80)))
		match j:
			0:      # laces
				for i in 5:
					var a := i * 1.3
					k.tube("m.rope", PackedVector3Array([Vector3(-0.17, 0.004 + 0.003 * i, -0.13 + 0.02 * i), Vector3(-0.13 + 0.02 * sin(a), 0.006 + 0.003 * i, -0.07), Vector3(-0.17 + 0.03 * cos(a), 0.004 + 0.003 * i, 0.02 + 0.02 * i)]), 0.0028, 4)
			1:      # chaff
				k.lathe_at("m.reed", V(-0.14, 0.05), PackedVector2Array([V(0.055, 0.0), V(0.030, 0.014), V(0.0, 0.022)]), 12)
			4:      # bits of glass that have been ground by hand
				for i in 6:
					k.lathe_at("m.bulb", V(-0.18 + 0.05 * (i % 3), -0.12 + 0.055 * (i / 3)), PackedVector2Array([V(0.0, 0.001), V(0.016, 0.002), V(0.017, 0.006), V(0.0, 0.011)]), 12)
			6:      # one straw out of each new broom
				for i in 38:
					var a := 0.35 * (rnd(i, 4.0) - 0.5)
					var c := Vector3(-0.12 + 0.05 * (rnd(i, 1.0) - 0.5), 0.004 + 0.0011 * i, -0.02 + 0.03 * (rnd(i, 2.0) - 0.5))
					k.tube("m.reed", PackedVector3Array([c + Vector3(sin(a), 0, cos(a)) * -0.13, c + Vector3(sin(a), 0, cos(a)) * 0.13]), 0.0022, 3)
			7:
				k.lathe_at("m.rope", V(-0.14, 0.03), PackedVector2Array([V(0.030, 0.0), V(0.036, 0.010), V(0.030, 0.020), V(0.020, 0.024), V(0.012, 0.018), V(0.012, 0.0)]), 12)
		k.pop()


# ------------------------------------------------------------------ the ninth
## behind its arch the plaster stops, and the hill begins
static func _cell(k: Kit, m: RefCounted, z: Variant) -> void:
	var u := V(-0.70711, 0.70711)
	var v := V(0.70711, 0.70711)
	var f := C + u * 6.95
	var F := Vector3(f.x, 0, f.y)
	var line := edge(openings()[2])
	var back := PackedVector3Array()
	for p: Vector3 in line:
		var s := (V(p.x, p.z) - f).dot(v)
		back.append(Vector3(f.x + v.x * s, p.y, f.y + v.y * s))
	_reveal(k, "ch.step", line, back)
	_line(k, "ch.step", line, u, 0.14, 0.05)
	M.wall(k, "ch.raw", M.Flat.new(f - v * 1.32, f + v * 1.32, f + u), 0.04, 0.0, 6.0, [{"s": 1.32, "w": 2.36, "h": 4.72, "rise": 3.1, "y": 0.0}], {"solid": false, "revkey": "ch.raw", "sillkey": "ch.dust"})
	# the rock: a pocket as large as was needed
	var pts := [f + v * 1.32, V(-19.72, 13.50), V(-20.45, 14.02), V(-21.55, 14.62), V(-23.2, 14.78), V(-24.45, 14.2), V(-24.95, 12.8), V(-24.75, 11.3), V(-23.75, 10.35), V(-22.45, 10.36), f - v * 1.32]
	var cv: Array = []
	for j in pts.size() - 1:
		var p0: Vector2 = pts[maxi(j - 1, 0)]
		var p1: Vector2 = pts[j]
		var p2: Vector2 = pts[j + 1]
		var p3: Vector2 = pts[mini(j + 2, pts.size() - 1)]
		for i in 6:
			cv.append(p1.cubic_interpolate(p2, p0, p3, i / 6.0))
	cv.append(pts[pts.size() - 1])
	var rows: Array = []
	for r in 25:
		var t := r / 24.0
		var y := 5.9 * (1.0 - pow(1.0 - t, 1.25))
		var sc := 1.0 if y < 2.7 else sqrt(maxf(0.0, 1.0 - pow((y - 2.7) / 3.2, 2.0)))
		var row := PackedVector3Array()
		for j in cv.size():
			var q := (cv[j] as Vector2) - f
			var d := q.normalized()
			var e := smoothstep(0.0, 5.0, float(mini(j, cv.size() - 1 - j)))      # (it is tight where it meets the wall)
			var g := (sin(j * 0.83 + y * 1.9) * 0.5 + sin(j * 1.71 - y * 3.1 + 1.0) * 0.3 + sin(j * 0.31 + y * 5.3) * 0.2) * 0.11 * e
			var b := f + q * sc - d * (0.06 * e + g)
			row.append(Vector3(b.x, y, b.y))
		rows.append(row)
	k.sheet("ch.raw", rows, false, 1.0)
	var fl := PackedVector2Array()
	for q: Vector2 in cv:
		fl.append(q)
	k.flat("ch.raw", fl, 0.0)
	var rim := PackedVector2Array([f + v * 1.18, f - v * 1.18])
	for j in range(line.size() - 2, 0, -1):
		rim.append(V(line[j].x, line[j].z))
	k.flat("ch.dust", rim, 0.002)
	k.sol_floor(PackedVector2Array([V(-25.3, 9.8), V(-19.0, 9.8), V(-19.0, 15.1), V(-25.3, 15.1)]), 0.0, 0.6)
	for j in range(0, cv.size() - 1, 3):
		var a: Vector2 = cv[j]
		var b: Vector2 = cv[mini(j + 3, cv.size() - 1)]
		var o := ((a + b) * 0.5 - f).normalized() * 0.5
		var i := -o * 0.12
		k.sol_hull(PackedVector3Array([Vector3(a.x + i.x, 0, a.y + i.y), Vector3(b.x + i.x, 0, b.y + i.y), Vector3(a.x + o.x, 0, a.y + o.y), Vector3(b.x + o.x, 0, b.y + o.y), Vector3(a.x + i.x, 3.2, a.y + i.y), Vector3(b.x + i.x, 3.2, b.y + i.y), Vector3(a.x + o.x, 3.2, a.y + o.y), Vector3(b.x + o.x, 3.2, b.y + o.y)]))
	for e: float in [-1.0, 1.0]:      # the jambs of its arch
		var h := PackedVector3Array()
		for t: float in [0.0, 1.0]:
			var p: Vector3 = line[0 if (line[0].x - f.x) * v.x * e > 0.0 else line.size() - 1]
			var s := V(p.x, p.z).lerp(f + v * 1.18 * e, t)
			for y: float in [0.0, 3.4]:
				h.append(Vector3(s.x, y, s.y))
				h.append(Vector3(s.x + v.x * e * 0.4, y, s.y + v.y * e * 0.4))
		k.sol_hull(h)
	_ninth(k, m, z)


static func ninth_xf() -> Transform3D:      # (its skid points at the socket: -z, as one looks from it)
	return Transform3D(Basis(Vector3.UP, atan2(NINTH.x - C.x, NINTH.y - C.y)), Vector3(NINTH.x, 0, NINTH.y))


static func _ninth(k: Kit, _m: RefCounted, _z: Variant) -> void:
	k.push(ninth_xf())
	# the skid: two runners whose noses are turned up, three bearers, wedges, and what it is lashed with
	for e: float in [-1.0, 1.0]:
		var x := e * 0.56
		var pr := PackedVector2Array([V(-1.24, 0.10), V(-1.14, 0.02), V(-1.02, 0.0), V(1.04, 0.0), V(1.04, 0.17), V(-1.06, 0.17), V(-1.24, 0.21)])
		var a := PackedVector3Array()
		var b := PackedVector3Array()
		for q: Vector2 in pr:
			a.append(Vector3(x - 0.085, q.y, q.x))
			b.append(Vector3(x + 0.085, q.y, q.x))
		k.face("m.beam", a, Vector3.LEFT)
		k.face("m.beam", b, Vector3.RIGHT)
		for j in pr.size():
			var j1 := (j + 1) % pr.size()
			var d := pr[j1] - pr[j]
			k.quad("m.beam", a[j], b[j], b[j1], a[j1], Vector3(0, -d.x, d.y).normalized())
	for zz: float in [-0.78, 0.0, 0.78]:
		k.bx("m.beam", -0.78, 0.165, zz - 0.085, 0.78, 0.295, zz + 0.085, 0.012)
	for q: Array in [[-0.62, -0.42, 0.4], [0.60, -0.45, -0.3], [-0.58, 0.44, -0.5], [0.63, 0.40, 0.6]]:
		k.push(k.at(Vector3(q[0], 0.165, q[1]), q[2]))
		k.taper("m.pale", PackedVector2Array([V(-0.11, -0.05), V(0.11, -0.05), V(0.11, 0.05), V(-0.11, 0.05)]), 0.0, PackedVector2Array([V(-0.11, -0.05), V(-0.02, -0.05), V(-0.02, 0.05), V(-0.11, 0.05)]), 0.12, {})
		k.pop()
	k.sol_box(-0.72, 0.0, -1.22, 0.72, 0.30, 1.04)
	k.push(k.at(Vector3(0, 0.295, 0)))
	# as far as it is done: polished to a hand above the lower glass
	k.lathe("ch.ninth", PackedVector2Array([V(0.86, 0.0), V(0.86, 0.13), V(0.83, 0.16), V(0.83, 0.16), V(0.74, 0.175), V(0.72, 0.20), V(0.72, 0.32), V(0.74, 0.35), V(0.76, 0.38), V(0.74, 0.42), V(0.70, 0.46)]), 48)
	k.lathe("ch.ninth", _glass(0.46, 1.46), 48)
	# ... and from there on it is still the block it came as: squared in the quarry, its corners struck off, and under it the point has gone in by benches
	var ys := PackedFloat32Array()
	var rr := PackedFloat32Array()
	for q: Array in [[1.44, 0.395], [1.50, 0.40], [1.512, 0.475], [1.60, 0.482], [1.612, 0.555], [1.71, 0.562], [1.724, 0.635], [1.84, 0.642], [1.858, 0.715], [2.00, 0.722], [2.02, 0.80], [2.20, 0.81], [2.225, 1.0]]:
		ys.append(q[0])
		rr.append(q[1])
	for j in 24:
		ys.append(lerpf(2.27, 3.44, j / 23.0))
		rr.append(1.0)
	var rows: Array = []
	var n := 64
	for r in ys.size():
		var row := PackedVector3Array()
		for c in n + 1:
			var a := TAU * c / n
			row.append(block_at(a, ys[r], rr[r], c % n, r))
		rows.append(row)
	k.sheet("ch.rough", rows, true, -1.0)
	var top := PackedVector2Array()
	for c in n:
		var q := block_at(TAU * c / n, 3.44, 1.0, c, ys.size() - 1)
		top.append(V(q.x, q.z))
	k.flat("ch.rough", top, 3.44)
	# what is still in it has been drawn on the outside: the glass as it is to be, in red chalk
	for e: float in [-1.0, 1.0]:
		var l := PackedVector3Array()
		var hi := _glass(3.10, 2.10)
		for j in range(15, -1, -1):
			var x := hi[j].x * e
			if hi[j].y > 2.25:
				l.append(Vector3(x, hi[j].y, -minf(0.80, 1.26 - absf(x)) - 0.012))
		l.append(Vector3(e * 0.73, 3.18, -0.53 - 0.012))
		l.append(Vector3(e * 0.70, 3.25, -0.56 - 0.012))
		l.append(Vector3(e * 0.46, 3.262, -0.812))
		l.append(Vector3(0.0, 3.268, -0.812))
		k.tube("ch.chalk", l, 0.0075, 4)
	k.tube("ch.chalk", PackedVector3Array([Vector3(0, 2.24, -0.812), Vector3(0.002, 3.40, -0.812)]), 0.005, 4)
	k.sol_cyl(Vector3.ZERO, 0.86, 3.3)
	k.pop()
	k.pop()
	_mason(k, _z)


static func block_at(a: float, y: float, r: float, c: int, i: int) -> Vector3:
	var x := absf(cos(a))
	var q := absf(sin(a))
	var full := minf(minf(0.80 / maxf(x, 1e-3), 0.80 / maxf(q, 1e-3)), 1.26 / (x + q))
	var face := 1.0 if q > 0.80 and sin(a) < 0.0 else 0.0      # (the side that has been drawn on was dressed for it)
	var bite := (sin(c * 2.1 + i * 1.37) * 0.011 + sin(c * 0.9 - i * 2.3) * 0.010 + (rnd(c, i) - 0.5) * 0.016) * (1.0 - 0.8 * face)
	var w := minf(full, r) + bite
	return Vector3(cos(a) * w, y, sin(a) * w)


## what somebody is working with
static func _mason(k: Kit, z: Variant) -> void:
	# the lamp: butter, on an iron, and behind it a copper dish that sends all of it one way
	var lp := MASON
	var ld := (Vector3(NINTH.x, 0, NINTH.y) - lp).normalized()
	k.tube("m.iron", PackedVector3Array([lp, lp + Vector3(0, 1.22, 0)]), 0.010, 7)
	for j in 3:
		var a := TAU * j / 3.0 + 0.3
		k.tube("m.iron", PackedVector3Array([lp + Vector3(0, 0.17, 0), lp + Vector3(cos(a) * 0.14, 0.06, sin(a) * 0.14), lp + Vector3(cos(a) * 0.19, 0.0, sin(a) * 0.19)]), 0.007, 5)
	k.sol_cyl(lp, 0.10, 1.5)
	k.lathe_at("m.iron", V(lp.x, lp.z), PackedVector2Array([V(0.0, 1.205), V(0.075, 1.215), V(0.080, 1.235), V(0.0, 1.228)]), 16)
	P.light_butter(k, lp + Vector3(0, 1.225, 0), 0.0, 1.35)
	k.push(Transform3D(Basis(Vector3.UP, atan2(ld.x, ld.z)) * Basis(Vector3.RIGHT, PI * 0.5), lp - ld * 0.125 + Vector3(0, 1.40, 0)))
	k.lathe("ch.copper", PackedVector2Array([V(0.0, -0.045), V(0.07, -0.038), V(0.13, -0.014), V(0.165, 0.020), V(0.170, 0.022)]), 26)
	k.pop()
	# what one stands on to reach the shoulder: a plank on two trestles, and a block to get up by
	k.push(ninth_xf())
	k.push(k.at(Vector3(1.24, 0, -0.16)))
	k.bx("m.pale", -0.17, 1.02, -0.78, 0.17, 1.065, 0.78, 0.004, "")
	for zz: float in [-0.55, 0.55]:
		k.bx("m.timb", -0.20, 0.94, zz - 0.035, 0.20, 1.02, zz + 0.035, 0.004, "")
		for e: float in [-1.0, 1.0]:
			for f: float in [-1.0, 1.0]:
				k.tube("m.timb", PackedVector3Array([Vector3(e * 0.16, 0.97, zz + f * 0.02), Vector3(e * 0.235, 0.0, zz + f * 0.15)]), 0.019, 5)
	k.sol_box(-0.24, 0.0, -0.80, 0.24, 1.065, 0.80)
	# (a mallet on it, with its face dished)
	k.push(k.at(Vector3(0.02, 1.065, -0.42), 0.5))
	k.lathe_z("m.timb", Vector3(0, 0.062, -0.075), 0.060, 0.15, 14, true)
	k.tube("m.pale", PackedVector3Array([Vector3(0, 0.062, 0.05), Vector3(0.02, 0.016, 0.30)]), 0.013, 7, true)
	k.pop()
	k.pop()
	k.bx("m.beam", 1.04, 0.0, -1.36, 1.42, 0.36, -1.02, 0.012, "b")
	k.sol_box(1.04, 0.0, -1.36, 1.42, 0.36, -1.02)
	k.pop()
	k.put(P.stool(k), k.at(Vector3(-24.02, 0, 13.42), 0.5))
	# THE CLOTH, on a baulk of timber: twelve loops
	k.push(k.at(CLOTH, CLOTH_YAW))
	k.bx("m.beam", -0.56, 0.0, -0.20, 0.56, 0.40, 0.20, 0.015, "b")
	k.sol_box(-0.56, 0.0, -0.20, 0.56, 0.40, 0.20)
	var rows: Array = []
	for r in 9:
		var row := PackedVector3Array()
		var zz := lerpf(-0.255, 0.255, r / 8.0)
		var drop := maxf(0.0, absf(zz) - 0.20)
		for c in 21:
			var x := lerpf(-0.53, 0.53, c / 20.0)
			row.append(Vector3(x, 0.408 - drop * 2.6 + 0.003 * sin(c * 1.7 + r), signf(zz) * minf(absf(zz), 0.212)))
		rows.append(row)
	k.sheet("c.wool", rows, false, -1.0, true)
	k.bx("c.maro", -0.50, 0.420, 0.030, 0.50, 0.424, 0.075, 0.0, "")
	for j in 12:
		var x := -0.46 + 0.0836 * j
		if j == 9:
			continue
		var w: float = [0.017, 0.015, 0.012, 0.011, 0.010, 0.009, 0.008, 0.007, 0.006, 0.0055, 0.005, 0.005][j]
		var l := 0.27 - 0.006 * j
		k.tube("m.iron", PackedVector3Array([Vector3(x, 0.424, 0.14), Vector3(x, 0.424, 0.14 - l * 0.75)]), w * 0.62, 6, true)
		k.bx("m.iron", x - w, 0.419, 0.14 - l, x + w, 0.419 + w * 0.6, 0.14 - l * 0.74, 0.001, "")
	k.pop()
	# a hoop of ash wood on a nail: it goes into the hole in the middle of the next room, and comes out again
	k.push(k.at(HOOP, HOOP_YAW))
	k.sol_box(-HOLE, -HOLE, -0.10, HOLE, HOLE, 0.05)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5 - 0.10), Vector3(0, 0, 0.05)))
	k.lathe("m.pale", PackedVector2Array([V(HOLE - 0.030, -0.022), V(HOLE - 0.002, -0.022), V(HOLE - 0.002, 0.022), V(HOLE - 0.030, 0.022), V(HOLE - 0.030, -0.022)]), 44)
	k.pop()
	k.lathe_z("m.iron", Vector3(0, HOLE - 0.036, -0.10), 0.006, 0.20, 6, true)
	k.pop()
	# chips, and a bucket of them
	k.put(P.basket(k, 0.24, 0.30), k.at(CHIPS))
	k.sol_cyl(CHIPS, 0.25, 0.3)
	var ch := k.part("ch_chip", 18.0)
	ch.taper("ch.rough", PackedVector2Array([V(-0.030, -0.012), V(0.004, -0.024), V(0.032, 0.002), V(-0.004, 0.022)]), 0.0, PackedVector2Array([V(-0.012, -0.006), V(0.004, -0.010), V(0.012, 0.002), V(0.0, 0.008)]), 0.017, {})
	k.part_calm["ch_chip"] = true
	for j in 150:
		var a := rnd(j, 1.0) * TAU
		var r := 0.93 + 0.95 * pow(rnd(j, 2.0), 2.2)
		var q := V(NINTH.x + cos(a) * r, NINTH.y + sin(a) * r)
		if (q - C).length() < 6.75 or (q - (C + V(-0.70711, 0.70711) * 6.95)).dot(V(-0.70711, 0.70711)) < 0.10:
			continue
		k.put("ch_chip", Transform3D(Basis(Vector3.UP, rnd(j, 3.0) * TAU).scaled(Vector3.ONE * (0.5 + 1.1 * rnd(j, 4.0))), Vector3(q.x, 0.0, q.y)))
	for j in 26:
		var a := rnd(j, 6.0) * TAU
		var r := 0.19 * sqrt(rnd(j, 7.0))
		k.put("ch_chip", Transform3D(Basis.from_euler(Vector3(rnd(j, 8.0) * 3.0, a, 0.4)).scaled(Vector3.ONE * (0.9 + 0.9 * rnd(j, 9.0))), CHIPS + Vector3(cos(a) * r, 0.235 + 0.05 * rnd(j, 3.0) * (1.0 - r * 4.0), sin(a) * r)))
	# THE DUST: on Sanḍē it is swept. Then it is there again
	var d := Kit.new()
	var poly := PackedVector2Array()
	for j in 40:
		var a := TAU * j / 40.0
		poly.append(V(cos(a), sin(a)) * 2.6)
	d.flat("ch.fall", poly, 0.0)
	var nd: Node3D = z.mover("Dust", d, Transform3D(Basis.IDENTITY, Vector3(NINTH.x, 0.006, NINTH.y)))
	z.set_meta("week", func(wd: int, _h: float) -> void: nd.visible = wd != 6)


const MASON := Vector3(-22.72, 0, 10.74)      # his lamp
const CHIPS := Vector3(-24.26, 0, 11.22)
const CLOTH := Vector3(-24.42, 0, 12.42)
const CLOTH_YAW := 1.25
const HOOP := Vector3(-20.62, 1.35, 13.86)
const HOOP_YAW := 2.75


# ------------------------------------------------------------------ the Low Way
static func way(x: float) -> Vector3:
	return Vector3(x, 0, BOW - BEND * x * x)


static func way_t(x: float) -> Vector3:
	return Vector3(1, 0, -2.0 * BEND * x).normalized()


static func way_w(x: float) -> float:      # (half as wide as it is)
	return 0.62 + 0.30 * pow(x / 10.0, 2.0) - 0.16 * smoothstep(7.0, 10.9, x)


static func way_h(x: float) -> float:
	return 1.99 + 0.52 * smoothstep(1.0, -9.5, x)


static func rnd(a: float, b := 0.0) -> float:
	return fposmod(sin(a * 127.1 + b * 311.7) * 43758.5453, 1.0)


const NICHE := 10      # which joint has the lamp in it
const CUPS := 8        # and which stone, on the same side, the nine hollows


## nine hollows no larger than a thumb, in a row across a stone's face (its four corners, as one looks at it: from the left at the foot, round). Eight are deep
static func _cups(k: Kit, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	var v := (1.28 - a.y) / (d.y - a.y)
	var l := a.lerp(d, v)
	var r := b.lerp(c, v)
	var x := (r - l).normalized()
	var n := (b - a).cross(d - a).normalized()
	if n.z > 0.0:
		n = -n
	var y := n.cross(x)
	if y.y < 0.0:
		y = -y
	for j in 9:
		var o := l.lerp(r, 0.080 + 0.107 * j) + y * 0.006 * sin(j * 2.3) + n * 0.0018
		var R := (0.0245 + 0.0015 * sin(j * 1.9)) * (0.80 if j == 8 else 1.0)
		var deep := 0.45 if j == 8 else 1.0
		var pts: Array = []
		var nrm: Array = []
		var uv: Array = []
		for i in 15:
			var t := TAU * i / 14.0
			var e := x * cos(t) + y * sin(t)
			var pp := PackedVector3Array()
			var nn := PackedVector3Array()
			var uu := PackedVector2Array()
			for q: Array in [[1.0, 0.0], [0.90, 0.95], [0.62, 0.80], [0.30, 0.40], [0.0, 0.0]]:      # [how far out, how steep]
				var g := float(q[1]) * deep
				pp.append(o + e * R * float(q[0]))
				nn.append((n * cos(g) - e * sin(g)).normalized())
				uu.append(V(cos(t), sin(t)) * float(q[0]) * R)
			pts.append(pp)
			nrm.append(nn)
			uv.append(uu)
		skin(k, "ch.cup", pts, nrm, uv)


## uprights and slabs, each as large as a dozen people could drag: whoever set them up had neither lime nor arch
static func _way(k: Kit, _m: RefCounted, _z: Variant) -> void:
	var line := edge(openings()[1])      # (point for point the line the wall is cut along)
	var t0 := way_t(X0)
	var p1 := way(X0) + t0 * 0.42
	var sd := t0.cross(Vector3.UP)
	var back := PackedVector3Array()
	for p: Vector3 in line:
		back.append(p1 + sd * (p - p1).dot(sd) + Vector3(0, p.y, 0))
	_reveal(k, "ch.step", line, back)
	_line(k, "ch.step", line, V(t0.x, t0.z), 0.12, 0.05)
	# (on the way's side it ends in a frame, behind which the first two stones stand)
	var mid := Vector3(p1.x, 1.1, p1.z)
	var far := PackedVector3Array()
	for p: Vector3 in back:      # (as large as what the stones leave open: a square one, 2.6 across and 3 high)
		var q := p - mid
		var f := minf(1.30 / maxf(absf(q.dot(sd)), 0.02), 1.90 / maxf(q.y, 0.02))
		far.append(Vector3(mid.x + q.x * f, maxf(0.0, mid.y + q.y * f), mid.z + q.z * f))
	for j in back.size() - 1:
		k.quad("ch.step", back[j], back[j + 1], far[j + 1], far[j], t0)
	for q: Vector3 in [back[0], back[back.size() - 1]]:
		var g := (q - Vector3(p1.x, 0, p1.z)).normalized()
		k.sol_hull(PackedVector3Array([q - t0 * 0.62, q + t0 * 0.02, q - t0 * 0.62 + g * 0.4, q + t0 * 0.02 + g * 0.4, q - t0 * 0.62 + Vector3(0, 2.2, 0), q + t0 * 0.02 + Vector3(0, 2.2, 0), q - t0 * 0.62 + g * 0.4 + Vector3(0, 2.2, 0), q + t0 * 0.02 + g * 0.4 + Vector3(0, 2.2, 0)]))
	var fl := PackedVector2Array([V(back[0].x, back[0].z), V(back[back.size() - 1].x, back[back.size() - 1].z)])
	for j in range(line.size() - 2, 0, -1):
		fl.append(V(line[j].x, line[j].z))
	k.flat("ch.oldf", fl, 0.003)
	# from stone to stone
	var xs := PackedFloat32Array([X0 + 0.30])
	while xs[xs.size() - 1] < X1 - 0.75:
		xs.append(xs[xs.size() - 1] + 0.92 + 0.40 * rnd(xs.size(), 2.0))
	xs[xs.size() - 1] = X1
	for i in xs.size() - 1:
		var xm := (xs[i] + xs[i + 1]) * 0.5
		var a := way(xs[i])
		var b := way(xs[i + 1])
		var t := (b - a).normalized()
		var s := t.cross(Vector3.UP)
		var L := a.distance_to(b)
		var last := i == xs.size() - 2
		var h := way_h(xm) + (0.0 if last else 0.09 * rnd(i, 7.0))
		var top := 0.26 if xm > 7.5 else 0.42
		var stone := "ch.old" if xm < 0.0 else "le.old"
		k.push(Transform3D(Basis(t, Vector3.UP, s), (a + b) * 0.5))
		for e: float in [-1.0, 1.0]:
			# (two to a side where one is not long enough)
			var w := way_w(xm)
			var j0 := 0.045 * (rnd(i, e) - 0.5)
			var j1 := 0.045 * (rnd(i, e + 5.0) - 0.5)
			var g := 0.012
			var foot := PackedVector2Array([V(-L * 0.5 + g, e * (w + j0 + 0.07)), V(-L * 0.5 + g + 0.07, e * (w + j0)), V(0.12 * (rnd(i, e + 9.0) - 0.5), e * (w - 0.015)), V(L * 0.5 - g - 0.07, e * (w + j1)), V(L * 0.5 - g, e * (w + j1 + 0.07)), V(L * 0.5 - g, e * (w + 0.46)), V(-L * 0.5 + g, e * (w + 0.46))])
			if e > 0.0 and i == NICHE - 1:      # (a joint left open a hand wide, and in it a lamp)
				foot[4] = V(L * 0.5 - 0.14, foot[4].y)
				foot[3] = V(L * 0.5 - 0.18, foot[3].y)
				foot[5] = V(L * 0.5 - 0.14, foot[5].y)
			elif e > 0.0 and i == NICHE:
				foot[0] = V(-L * 0.5 + 0.14, foot[0].y)
				foot[1] = V(-L * 0.5 + 0.18, foot[1].y)
				foot[6] = V(-L * 0.5 + 0.14, foot[6].y)
			var head_ := PackedVector2Array()
			var lean := 0.035 + 0.03 * rnd(i, e + 3.0)
			for q: Vector2 in foot:
				head_.append(V(q.x * 0.985 + 0.02 * (rnd(i, e + 2.0) - 0.5), q.y - e * lean))
			k.taper(stone, foot, -0.02, head_, h + 0.03, {"top": false})
			if e > 0.0 and i == CUPS:
				_cups(k, Vector3(foot[2].x, -0.02, foot[2].y), Vector3(foot[3].x, -0.02, foot[3].y), Vector3(head_[3].x, h + 0.03, head_[3].y), Vector3(head_[2].x, h + 0.03, head_[2].y))
			k.sol_hull(PackedVector3Array([Vector3(-L * 0.5 - 0.05, 0, e * (w - 0.02)), Vector3(L * 0.5 + 0.05, 0, e * (w - 0.02)), Vector3(-L * 0.5 - 0.05, 0, e * (w + 0.5)), Vector3(L * 0.5 + 0.05, 0, e * (w + 0.5)), Vector3(-L * 0.5 - 0.05, h, e * (w - 0.05)), Vector3(L * 0.5 + 0.05, h, e * (w - 0.05)), Vector3(-L * 0.5 - 0.05, h, e * (w + 0.5)), Vector3(L * 0.5 + 0.05, h, e * (w + 0.5))]))
		var hw := way_w(xm) + 0.44
		var lo := PackedVector2Array([V(-L * 0.5 + 0.05, -hw), V(L * 0.5 - 0.05, -hw), V(L * 0.5 - 0.04, hw), V(-L * 0.5 + 0.045, hw)])
		var hi := PackedVector2Array([V(-L * 0.5 + 0.005, -hw), V(L * 0.5 - 0.005, -hw), V(L * 0.5 - 0.005, hw), V(-L * 0.5 + 0.005, hw)])
		k.taper(stone, lo, h, hi, h + 0.055, {"bot": true, "top": false})
		k.taper(stone, hi, h + 0.055, hi, h + top, {"top": false})
		k.sol_box(-L * 0.5 - 0.05, h - 0.03, -hw, L * 0.5 + 0.05, h + top, hw)
		k.pop()
	# (the lamp, and what it stands on)
	k.push(Transform3D(Basis(way_t(xs[NICHE]), Vector3.UP, way_t(xs[NICHE]).cross(Vector3.UP)), way(xs[NICHE])))
	var nw := way_w(xs[NICHE])
	k.bx("le.old", -0.17, 0.0, nw + 0.05, 0.17, 0.98, nw + 0.47, 0.015, "b")
	k.bx("le.old", -0.20, 0.96, nw + 0.33, 0.20, 2.05, nw + 0.47, 0.0, "b")
	P.light_butter(k, Vector3(0.0, 0.98, nw + 0.15), 0.4, 1.3)
	k.pop()
	# behind their joints it is black; and underfoot one stone has been laid to the next, and worn into one
	var rows: Array = []
	var fr: Array = []
	for i in 29:
		var x := lerpf(X0 + 0.30, X1 - 0.02, i / 28.0)
		var p := way(x)
		var s := way_t(x).cross(Vector3.UP)
		var w := way_w(x) + 0.40
		var h := way_h(x) + 0.21
		rows.append(PackedVector3Array([p + s * w, p + s * w + Vector3(0, h, 0), p - s * w + Vector3(0, h, 0), p - s * w]))
		var row := PackedVector3Array()
		for c in 9:
			var q := -1.0 + c / 4.0
			row.append(p + s * w * q + Vector3(0, 0.004 - 0.022 * exp(-pow(q * w / 0.24, 2.0)), 0))
		fr.append(row)
	k.sheet("m.black", rows, false, 1.0, true)
	k.sheet("ch.oldf", fr.slice(0, 15), false, 1.0, true)
	k.sheet("le.oldf", fr.slice(14), false, 1.0, true)
	var n := 12
	for i in n:
		var a := way(lerpf(X0 - 0.3, X1 + 0.2, float(i) / n))
		var b := way(lerpf(X0 - 0.3, X1 + 0.2, float(i + 1) / n))
		var s := (b - a).normalized().cross(Vector3.UP) * 1.5
		k.sol_floor(PackedVector2Array([V(a.x - s.x, a.z - s.z), V(b.x - s.x, b.z - s.z), V(b.x + s.x, b.z + s.z), V(a.x + s.x, a.z + s.z)]), 0.0, 0.6)


# ------------------------------------------------------------------ the Lamp Hall
static func shell(r: float) -> float:
	return FOOT + HV * (1.0 - r * r / (RL * RL))


static func tier(i: int) -> Vector2:      # [how far out its edge is, how high]
	return V(T0 + TD * i, TY0 + TY * i)


## where a ring round the middle of the arena meets the two sides of the way in: [azimuth, azimuth]
static func gap(r: float) -> Vector2:
	var p := way(X1)
	var t := way_t(X1)
	var out := PackedFloat32Array()
	for e: float in [-1.0, 1.0]:
		var o := V(p.x, p.z) + V(-t.z, t.x) * e * WAY_HW - A
		var d := V(t.x, t.z)
		var b := o.dot(d)
		var s := -b - sqrt(maxf(0.0, b * b - o.dot(o) + r * r))
		var q := o + d * s
		out.append(fposmod(rad_to_deg(atan2(q.x, -q.y)), 360.0))
	return V(minf(out[0], out[1]), maxf(out[0], out[1]))


const WAY_HW := 0.80
const OVER := 6                         # from this step on they go over the way


## every lamp on the steps: [where, which step, its azimuth]
static func lamps() -> Array:
	var out: Array = []
	for i in TIERS:
		var r := tier(i).x + 0.17
		var da := rad_to_deg(EACH / r)
		var g := gap(r)
		var j := 0
		while AZ0 + (j + 0.5) * da < AZ1 - 0.3:
			var az := AZ0 + (j + 0.5) * da
			if i >= OVER or az < g.x - 1.0 or az > g.y + 1.0:
				out.append([Vector3(A.x + sin(deg_to_rad(az)) * r, tier(i).y, A.y - cos(deg_to_rad(az)) * r), i, az])
			j += 1
	return out


## THE VAULT: a heap of sand turned over, laid in courses. Each stands a hand farther in than the one it stands on, until there is only room for a wheel; and whoever sits under it
## sees steps of fire going up, and over them steps of soot going on
const COURSES := 22


static func _courses(k: Kit) -> void:
	var at := func(r: float, a: float, y: float, back: float) -> Vector3: return Vector3(A.x + sin(a) * r, y, maxf(-back, A.y - cos(a) * r))
	var all: Array = [[0.0, V(RL, shell(RL))]]
	for j in range(1, 401):
		var r := lerpf(RL, EL, j / 400.0)
		var q := V(r, shell(r))
		all.append([float(all[j - 1][0]) + q.distance_to(all[j - 1][1]), q])
	var L: float = all[400][0]
	var line := PackedVector2Array()      # [how far out, how high]
	for q: Array in all:
		if float(q[0]) >= L * line.size() / COURSES - 1e-5:
			line.append(q[1])
	line[line.size() - 1] = all[400][1]
	var behind: Array = []
	for i in line.size() - 1:
		var R := line[i].x
		var y0 := line[i].y
		var y1 := line[i + 1].y
		var Rb := line[i - 1].x + 0.05 if i > 0 else R
		var n := maxi(9, roundi(TAU * R / 0.95))
		var off := rnd(i, 1.0) * TAU / n
		var b := 0.026
		for j in n:
			var g := 0.0045 / R
			var a0 := off + TAU * j / n + g
			var a1 := off + TAU * (j + 1) / n - g
			var r := R + 0.036 * (rnd(i * 97 + j, 5.0) - 0.5) * (1.0 if i > 0 else 0.0)
			var y := y0 + 0.022 * (rnd(i * 97 + j, 7.0) - 0.5) * (1.0 if i > 0 else 0.0)
			if A.y - cos(a0) * r < 0.0 and A.y - cos(a1) * r < 0.0:
				continue
			var am := (a0 + a1) * 0.5
			var o := Vector3(sin(am), 0, -cos(am))
			if i > 0:
				k.quad("ch.shell", at.call(Rb, a0, y, 0.0), at.call(Rb, a1, y, 0.0), at.call(r + b, a1, y, 0.0), at.call(r + b, a0, y, 0.0), Vector3.DOWN)
				k.quad("ch.shell", at.call(r + b, a0, y, 0.0), at.call(r + b, a1, y, 0.0), at.call(r, a1, y + b, 0.0), at.call(r, a0, y + b, 0.0), (-o + Vector3.DOWN).normalized())
			k.quad("ch.shell", at.call(r, a0, y + (b if i > 0 else -0.01), 0.0), at.call(r, a1, y + (b if i > 0 else -0.01), 0.0), at.call(r, a1, y1 + 0.03, 0.0), at.call(r, a0, y1 + 0.03, 0.0), -o)
		var row := PackedVector3Array()
		for j in 73:
			row.append(at.call(R + 0.10, TAU * j / 72.0, y0 + 0.07, 0.05))
		behind.append(row)
	var last := PackedVector3Array()
	for j in 73:
		last.append(at.call(EL + 0.10, TAU * j / 72.0, shell(EL) + 0.07, 0.05))
	behind.append(last)
	k.sheet("le.black", behind, false, 1.0, true)
	k.push(k.at(Vector3(A.x, 0, A.y)))
	k.band("ch.shell", P._disc(line[line.size() - 2].x + 0.07, 40), P._disc(EL - 0.005, 40), shell(EL) + 0.012, false)
	k.pop()


static func _theatre(k: Kit, m: RefCounted, z: Variant) -> void:
	var o := Vector3(A.x, 0, A.y)
	var at := func(az: float, r: float, y: float) -> Vector3: return Vector3(A.x + sin(deg_to_rad(az)) * r, y, A.y - cos(deg_to_rad(az)) * r)
	_courses(k)
	var corner := rad_to_deg(acos(A.y / RL))
	k.push(k.at(o))
	k.lathe("le.black", PackedVector2Array([V(EL + 0.02, shell(EL) - 0.05), V(EL, shell(EL)), V(EL, shell(EL)), V(EL, shell(EL) + 0.9), V(EL, shell(EL) + 0.9), V(0.0, shell(EL) + 0.9)]), 32, 0.0, TAU, true)
	k.pop()
	# the hall's wall, and the door in it
	var hw := sqrt(RL * RL - A.y * A.y)
	var op := {"s": 13.0 - (A.x - hw - 0.5), "w": 2.4, "h": 3.6, "rise": 2.1, "y": 0.0}
	M.tympanum(k, "ch.north", V(A.x, 0), V(1, 0), V(A.x, 4), hw * 2.0 + 1.0, FOOT, shell(A.y) - FOOT + 0.55, 0.0, [op], {"t": 1.1, "revkey": "ch.north", "sillkey": "le.hone"})
	# as high as one can reach, a wall on either side of the steps
	var run := M.Bow.new(A, RL, AZ1, 360.0 - corner, true, 3.6)
	var nic := {"az": RED_AZ, "w": 4.7, "y": 0.98, "h": 0.84, "rise": 0.34, "deep": 0.40, "shut": true, "fill": "ch.nich", "fill_d": 0.40, "n": 26, "rev": "ch.nich"}
	M.wall(k, "ch.north", run, 0.5, 0.0, FOOT, [nic], {"revkey": "ch.nich", "sillkey": "le.step"})
	var run2 := M.Bow.new(A, RL, corner, AZ0, true, 3.6)
	M.wall(k, "ch.north", run2, 0.5, 0.0, FOOT, [])
	# the floor
	var fl := PackedVector2Array()
	for j in 97:
		var az := corner + (360.0 - 2.0 * corner) * j / 96.0
		fl.append(A + V(sin(deg_to_rad(az)), -cos(deg_to_rad(az))) * RL)
	k.flat("ch.slick", fl, 0.0)
	k.sol_floor(PackedVector2Array([V(7.4, -0.3), V(24.6, -0.3), V(24.6, 14.2), V(7.4, 14.2)]), 0.0, 0.6)
	k.sol_floor(PackedVector2Array([V(11.4, -1.1), V(14.6, -1.1), V(14.6, 0.2), V(11.4, 0.2)]), 0.0, 0.6)
	# the steps
	for i in TIERS:
		var r0 := tier(i).x
		var y := tier(i).y
		var r1 := r0 + TD if i < TIERS - 1 else 7.64
		var y0 := y - TY if i > 0 else 0.0
		var rl := r0 + 0.17
		var da := rad_to_deg(EACH / rl)
		var spans: Array = [V(AZ0, AZ1)]
		if i < OVER:
			spans = [[V(AZ0, gap(r0).x), V(AZ0, gap(r1).x)], [V(gap(r0).y, AZ1), V(gap(r1).y, AZ1)]]
		else:
			spans = [[V(AZ0, AZ1), V(AZ0, AZ1)]]
		for sp: Array in spans:
			var s0: Vector2 = sp[0]
			var s1: Vector2 = sp[1]
			var n := maxi(1, ceili((s0.y - s0.x) / 3.0))
			for j in n:
				var a0 := lerpf(s0.x, s0.y, float(j) / n)
				var a1 := lerpf(s0.x, s0.y, float(j + 1) / n)
				var b0 := lerpf(s1.x, s1.y, float(j) / n)
				var b1 := lerpf(s1.x, s1.y, float(j + 1) / n)
				var U := func(az: float) -> float: return i * 1000.0 + (az - AZ0) / da - 0.5
				var n0 := -Vector3(sin(deg_to_rad(a0)), 0, -cos(deg_to_rad(a0)))
				var n1 := -Vector3(sin(deg_to_rad(a1)), 0, -cos(deg_to_rad(a1)))
				M.q4(k, "ch.tier", [at.call(a0, r0, y0), at.call(a1, r0, y0), at.call(a1, r0, y), at.call(a0, r0, y)], [n0, n1, n1, n0], [V(U.call(a0), 0.17 + y - y0), V(U.call(a1), 0.17 + y - y0), V(U.call(a1), 0.17), V(U.call(a0), 0.17)])
				M.q4(k, "ch.tier", [at.call(a0, r0, y), at.call(a1, r0, y), at.call(b1, r1, y), at.call(b0, r1, y)], [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP], [V(U.call(a0), 0.17), V(U.call(a1), 0.17), V(U.call(b1), 0.17 - (r1 - r0)), V(U.call(b0), 0.17 - (r1 - r0))])
			# its edge is shod with brass
			k.push(k.at(o))
			k.lathe("m.brassd", PackedVector2Array([V(r0 + 0.030, y + 0.004), V(r0 - 0.008, y + 0.005), V(r0 - 0.013, y - 0.002), V(r0 - 0.013, y - 0.030), V(r0 - 0.004, y - 0.036)]), maxi(2, n), deg_to_rad(s0.x - 90.0), deg_to_rad(s0.y - 90.0))
			k.pop()
		# where they end, and where they are cut for the way
		for q: Array in [[AZ0, -1.0], [AZ1, 1.0]]:
			var az: float = q[0]
			var nn := Vector3(cos(deg_to_rad(az)), 0, sin(deg_to_rad(az))) * float(q[1])
			k.quad("ch.cheek", at.call(az, r0, 0.0), at.call(az, r1, 0.0), at.call(az, r1, y), at.call(az, r0, y), nn)
		if i < OVER:
			var g0 := gap(r0)
			var g1 := gap(r1)
			var t := way_t(X1)
			var sd := t.cross(Vector3.UP)
			for e: int in [0, 1]:
				var a: Vector3 = at.call(g0[e], r0, 0.0)
				var b: Vector3 = at.call(g1[e], r1, 0.0)
				var c: Vector3 = at.call((g0.x + g0.y) * 0.5, r0, 0.0)
				var nn := sd if sd.dot(c - a) > 0.0 else -sd
				k.quad("ch.cheek", a, b, b + Vector3(0, y, 0), a + Vector3(0, y, 0), nn)
	# (and behind the last of them as far as the wall, up to where the vault leans over)
	for q: Array in [[AZ0, -1.0], [AZ1, 1.0]]:
		var az: float = q[0]
		var nn := Vector3(cos(deg_to_rad(az)), 0, sin(deg_to_rad(az))) * float(q[1])
		var pl := PackedVector3Array([at.call(az, 7.63, 0.0), at.call(az, RL + 0.05, 0.0), at.call(az, RL + 0.05, FOOT)])
		for j in 6:
			var r := lerpf(RL, 7.63, j / 5.0)
			pl.append(at.call(az, r, shell(r) + 0.05))
		k.face("ch.cheek", pl, nn)
	# (the last cut goes on to the stones of the way)
	for e: float in [-1.0, 1.0]:
		var t := way_t(X1)
		var sd := t.cross(Vector3.UP) * e
		var q := way(X1) + sd * WAY_HW
		k.quad("ch.cheek", q - t * 0.10, q + t * 0.09, q + t * 0.09 + Vector3(0, 1.96, 0), q - t * 0.10 + Vector3(0, 1.96, 0), -sd)
	# what keeps feet off them
	var stops: Array = []
	var gg := gap(T0)
	for q: Array in [[AZ0, gg.x], [gg.y, AZ1]]:
		var n := ceili((float(q[1]) - float(q[0])) / 8.0)
		for j in n:
			stops.append([lerpf(q[0], q[1], float(j) / n), lerpf(q[0], q[1], float(j + 1) / n)])
	for q: Array in stops:
		var h := PackedVector3Array()
		for az: float in q:
			for r: float in [T0 - 0.02, T0 + 0.5]:
				h.append(at.call(az, r, 0.0))
				h.append(at.call(az, r, 1.5))
		k.sol_hull(h)
	for e: int in [0, 1]:
		var h := PackedVector3Array()
		var t := way_t(X1).cross(Vector3.UP)
		for r: float in [T0, 6.3]:
			var a: Vector3 = at.call(gap(r)[e], r, 0.0)
			var c: Vector3 = at.call((gap(r).x + gap(r).y) * 0.5, r, 0.0)
			var nn := t if t.dot(c - a) < 0.0 else -t
			for y: float in [0.0, 2.1]:
				h.append(a + Vector3(0, y, 0))
				h.append(a + nn * 0.4 + Vector3(0, y, 0))
		k.sol_hull(h)
	for az: float in [AZ0, AZ1]:
		var e := 1.0 if az == AZ0 else -1.0
		var h := PackedVector3Array()
		for q: float in [az, az + e * 2.0]:
			for r: float in [T0, RL]:
				for y: float in [0.0, 2.2]:
					h.append(at.call(q, r, y))
		k.sol_hull(h)
	# the beam one bends under
	var p := way(X1)
	k.push(Transform3D(Basis(way_t(X1), Vector3.UP, way_t(X1).cross(Vector3.UP)), p))
	k.bx("le.beamd", -0.12, 1.95, -WAY_HW - 0.10, 0.10, 2.19, WAY_HW + 0.10, 0.02)
	k.pop()
	# and on them, fire
	var lp := k.part("ch_lamp", 40.0)
	lp.lathe("le.brass", PackedVector2Array([V(0.031, 0.0), V(0.011, 0.018), V(0.012, 0.045), V(0.043, 0.076), V(0.046, 0.094)]), 9)
	lp.lathe("le.melt", PackedVector2Array([V(0.045, 0.094), V(0.0, 0.086)]), 9)
	k.part_calm["ch_lamp"] = true
	var fl_ := P.flame(k, 0.036, 0.125, "ch.flame")
	var all := lamps()
	var one := unlit(all)
	for j in all.size():
		var q: Vector3 = all[j][0]
		if j == one:      # it has its butter and its wick
			k.push(k.at(q))
			k.lathe("le.brass", PackedVector2Array([V(0.031, 0.0), V(0.011, 0.018), V(0.012, 0.045), V(0.043, 0.076), V(0.046, 0.094)]), 9)
			k.lathe("ch.butter", PackedVector2Array([V(0.045, 0.090), V(0.0, 0.087)]), 9)
			k.tube("le.white", PackedVector3Array([Vector3(0, 0.084, 0), Vector3(0.004, 0.108, 0)]), 0.0024, 4)
			k.pop()
			continue
		var s := 1.02 + 0.26 * rnd(j, 1.0)
		var w := q + Vector3(rnd(j, 2.0) - 0.5, 0, rnd(j, 3.0) - 0.5) * 0.022
		k.put("ch_lamp", Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * s), w))
		k.put(fl_, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * s * (0.88 + 0.3 * rnd(j, 5.0))), w + Vector3(0, 0.084 * s, 0)))
	if OS.has_environment("KRATOR_SAY"):
		print("chapels: %d lamps on the steps" % all.size())
	_old(k)
	_wheel(k, z)
	_red(k, m, z)
	_do(k, z, all, one)


## which of them has gone out: on the second step, to the left of the vat, as high as a hand
static func unlit(all: Array) -> int:
	for j in all.size():
		if int(all[j][1]) == 2 and float(all[j][2]) > 77.0:
			return j
	return 0


## THE OLD LAMP: the others are lit from it, and it turns the wheel
static func _old(k: Kit) -> void:
	k.push(k.at(Vector3(A.x, 0, A.y)))
	k.lathe("ch.cheek", PackedVector2Array([V(0.46, 0.0), V(0.46, 0.07), V(0.40, 0.10), V(0.30, 0.20), V(0.255, 0.32), V(0.27, 0.42), V(0.33, 0.50), V(0.35, 0.53), V(0.0, 0.53)]), 40)
	k.lathe("le.copper", PackedVector2Array([V(0.0, 0.50), V(0.20, 0.51), V(0.36, 0.555), V(0.455, 0.635), V(0.470, 0.70), V(0.485, 0.715), V(0.470, 0.728), V(0.452, 0.712), V(0.44, 0.65)]), 44)
	k.lathe("le.melt", PackedVector2Array([V(0.452, 0.672), V(0.30, 0.676), V(0.0, 0.680)]), 36)
	k.lathe("ch.butter", PackedVector2Array([V(0.085, 0.670), V(0.070, 0.700), V(0.035, 0.716), V(0.0, 0.718)]), 14)
	k.put(P.flame(k, 0.088, 0.36, "ch.flame"), k.at(Vector3(0, 0.690, 0)))
	k.put(P.flame(k, 0.055, 0.22, "ch.flame"), k.at(Vector3(0.024, 0.690, 0.02)))
	# what has run over in eight hundred years has never been scraped off
	for j in 26:
		var a := TAU * (j + 0.6 * rnd(j, 2.0)) / 26.0
		var l := 0.10 + 0.34 * rnd(j, 3.0)
		var pts := PackedVector3Array()
		for i in 5:
			var t := i / 4.0
			var y := 0.70 - l * t
			var r := 0.478 if y > 0.62 else lerpf(0.36, 0.47, clampf((y - 0.50) / 0.12, 0.0, 1.0)) if y > 0.50 else 0.30 + 0.06 * absf(y - 0.32) / 0.18
			pts.append(Vector3(cos(a) * r, y, sin(a) * r))
		k.tube("ch.butter", pts, PackedFloat32Array([0.010, 0.012, 0.010, 0.010, 0.016]), 5, true)
	var ring := PackedVector2Array()
	var inn := PackedVector2Array()
	for j in 60:
		var a := TAU * j / 60.0
		ring.append(V(cos(a), sin(a)) * (0.60 + 0.09 * sin(a * 3.0 + 1.0) + 0.05 * sin(a * 7.0) + 0.03 * sin(a * 13.0 + 2.0)))
		inn.append(V(cos(a), sin(a)) * 0.44)
	k.band("ch.butter", ring, inn, 0.0045)
	k.sol_cyl(Vector3.ZERO, 0.49, 1.0)
	k.pop()


const RED_AZ := 283.0
const RED_BY := 1.48                    # from one of them to the next, in degrees


## which of the nineteen are rings, as bits
static func _spent() -> int:
	var b := 0
	for j in RED.size():
		if RED[j] == 0:
			b |= 1 << j
	return b


## the wheel in the smoke-hole: what goes up past it turns it
static func _wheel(_k: Kit, z: Variant) -> void:
	var w := Kit.new()
	var R := 1.90
	var n := 24
	for j in n:
		var a := TAU * j / n
		w.push(Transform3D(Basis(Vector3.UP, a), Vector3.ZERO))
		var rows: Array = []
		for r in 5:
			var t := r / 4.0
			var x := lerpf(0.30, R - 0.03, t)
			var hw := lerpf(0.030, 0.165, t)
			var tw := lerpf(0.75, 0.42, t)
			var row := PackedVector3Array()
			for c in 5:
				var q := c / 2.0 - 1.0
				row.append(Vector3(x, sin(tw) * hw * q + 0.012 * (1.0 - q * q), cos(tw) * hw * q))
			rows.append(row)
		w.sheet("m.gilt2", rows, false, 1.0, true)
		w.pop()
	w.lathe("m.gilt2", PackedVector2Array([V(R - 0.03, -0.012), V(R, -0.030), V(R + 0.03, -0.012), V(R + 0.03, 0.012), V(R, 0.030), V(R - 0.03, 0.012), V(R - 0.03, -0.012)]), 72)
	w.lathe("m.gilt2", PackedVector2Array([V(0.0, -0.24), V(0.03, -0.22), V(0.02, -0.17), V(0.10, -0.12), V(0.30, -0.05), V(0.33, 0.0), V(0.30, 0.05), V(0.10, 0.09), V(0.03, 0.14), V(0.018, 0.20), V(0.018, 3.60)]), 28)
	for j in 8:
		var a := TAU * (j + 0.5) / 8.0
		w.tube("m.gilt2", PackedVector3Array([Vector3(cos(a) * R, -0.02, sin(a) * R), Vector3(cos(a) * R, -0.17, sin(a) * R)]), 0.004, 4)
		w.push(w.at(Vector3(cos(a) * R, -0.17, sin(a) * R)))
		w.lathe("m.gilt2", PackedVector2Array([V(0.0, -0.10), V(0.022, -0.075), V(0.010, -0.03), V(0.0, 0.0)]), 8)
		w.pop()
	var nd: Node3D = z.mover("Wheel", w, Transform3D(Basis.IDENTITY, Vector3(A.x, WHEEL_Y, A.y)))
	for c: Node in nd.get_children():
		if c is VisualInstance3D:
			(c as VisualInstance3D).layers = 1 << 19      # (only the old lamp's upward light has to do with its shadow)
	z.tick(func(dt: float) -> void:
		nd.rotate_y(dt * (0.115 + 0.03 * sin(Time.get_ticks_msec() * 0.0004))))


const WHEEL_Y := 4.55


static func _red(k: Kit, m: RefCounted, z: Variant) -> void:
	# ten steps away from all that fire, by themselves: twelve lamps in red glass, and seven rings of wax
	var o := Vector3(A.x, 0, A.y)
	var gl := k.part("ch_red", 0.0)
	gl.lathe("le.brass", PackedVector2Array([V(0.050, 0.0), V(0.052, 0.008), V(0.022, 0.018), V(0.020, 0.030), V(0.040, 0.036)]), 14)
	gl.lathe("ch.redg", PackedVector2Array([V(0.036, 0.034), V(0.046, 0.055), V(0.052, 0.100), V(0.050, 0.142), V(0.046, 0.142), V(0.044, 0.105)]), 16)
	for j in RED.size():
		var az := RED_AZ + (j - 9.0) * RED_BY
		var q := o + S.pol(RL + 0.17, az, 0.982)
		if RED[j] == 1:
			k.put("ch_red", Transform3D(Basis(Vector3.UP, j * 1.7), q))
			k.put(P.flame(k, 0.013, 0.040), Transform3D(Basis.IDENTITY, q + Vector3(0, 0.088, 0)))
		else:      # (dusted round, and not under)
			k.push(k.at(q))
			var rows: Array = []
			for r in 5:
				var row := PackedVector3Array()
				for c in 25:
					var a := TAU * c / 24.0
					var w := 0.004 * sin(a * 3.0 + j) + 0.003 * sin(a * 7.0 + 2.0 * j)
					var rr: float = [0.062, 0.057, 0.049, 0.043, 0.038][r] + w
					row.append(Vector3(cos(a) * rr, [0.0, 0.010, 0.015, 0.011, 0.0][r] + (0.002 * sin(a * 5.0 + j) if r > 0 and r < 4 else 0.0), sin(a) * rr))
				rows.append(row)
			k.sheet("ch.wax", rows, true, 1.0)
			k.pop()
	# THE VAT, on a ring of brick with a little fire in it: butter is only of use while it runs
	var c := VAT
	k.push(k.at(c))
	k.lathe("m.bricks", PackedVector2Array([V(0.60, 0.0), V(0.60, 0.30), V(0.52, 0.34), V(0.46, 0.34)]), 32)
	k.lathe("le.copper", PackedVector2Array([V(0.42, 0.30), V(0.53, 0.42), V(0.585, 0.62), V(0.58, 0.80), V(0.555, 0.90), V(0.60, 0.93), V(0.615, 0.955), V(0.60, 0.975), V(0.56, 0.965), V(0.545, 0.90), V(0.55, 0.78)]), 40)
	for y: float in [0.50, 0.83]:
		k.lathe("m.brassl", PackedVector2Array([V(0.555, y - 0.022), V(0.600, y - 0.018), V(0.600, y + 0.018), V(0.555, y + 0.022)]), 40)
	k.lathe("ch.butter", PackedVector2Array([V(0.555, 0.828), V(0.40, 0.832), V(0.0, 0.834)]), 32)
	for e: float in [-1.0, 1.0]:
		k.tube("m.brassl", PackedVector3Array([Vector3(e * 0.58, 0.72, -0.10), Vector3(e * 0.69, 0.75, -0.09), Vector3(e * 0.71, 0.75, 0.0), Vector3(e * 0.69, 0.75, 0.09), Vector3(e * 0.58, 0.72, 0.10)]), 0.013, 7)
	# the fire's mouth, and the ladle that stands in the butter
	var fm := Transform3D(Basis(Vector3.UP, deg_to_rad(-38.0)), Vector3.ZERO)
	k.push(fm)
	k.bx("le.black", -0.13, 0.03, 0.50, 0.13, 0.21, 0.606, 0.0, "nb")
	k.bx("le.iron", -0.16, 0.0, 0.57, 0.16, 0.03, 0.72, 0.004, "b")
	for i in 7:
		k.ball("ch.coal", Vector3(-0.09 + 0.03 * i, 0.05 + 0.012 * (i % 3), 0.612 + 0.012 * (i % 2)), 0.021, 7, 0.8)
	k.pop()
	k.tube("le.brass2", PackedVector3Array([Vector3(0.14, 0.79, 0.10), Vector3(0.40, 1.02, 0.26), Vector3(0.78, 1.30, 0.50), Vector3(0.83, 1.31, 0.53), Vector3(0.85, 1.27, 0.545)]), 0.009, 6, true)
	k.pop()
	k.sol_cyl(c, 0.64, 1.1)
	for q: Array in [[21.62, 0.72, 0.24, 0.62], [21.58, 1.42, 0.21, 0.55]]:
		k.put(P.jar(k, q[2], q[3]), k.at(Vector3(q[0], 0, q[1])))
		k.sol_cyl(Vector3(q[0], 0, q[1]), float(q[2]) + 0.03, 0.7)
	# the table where the wicks are made and the cups are scoured
	k.put(P.table(k, 2.3, 0.72, {"key": "le.beam", "top": "le.beam", "h": 0.80}), k.at(Vector3(TAB.x, 0, TAB.y)))
	k.sol_box(TAB.x - 1.15, 0.0, TAB.y - 0.36, TAB.x + 1.15, 0.80, TAB.y + 0.36)
	for i in 9:      # cups, mouth down
		k.push(Transform3D(Basis(Vector3.RIGHT, PI), Vector3(TAB.x - 0.98 + 0.115 * (i % 5) + 0.05 * (i / 5), 0.894, TAB.y - 0.20 + 0.115 * (i / 5))))
		k.put("ch_lamp0", Transform3D.IDENTITY)
		k.pop()
	var cup := k.part("ch_lamp0", 24.0)
	cup.lathe("le.brass", PackedVector2Array([V(0.0, 0.0), V(0.031, 0.0), V(0.011, 0.018), V(0.012, 0.045), V(0.043, 0.076), V(0.046, 0.094), V(0.046, 0.094), V(0.040, 0.092), V(0.036, 0.078), V(0.0, 0.070)]), 12)
	for i in 4:      # wick, on spools
		k.push(k.at(Vector3(TAB.x + 0.28 + 0.13 * i, 0.80, TAB.y - 0.22 + 0.05 * (i % 2))))
		k.lathe("le.white", PackedVector2Array([V(0.030, 0.012), V(0.037, 0.02), V(0.037, 0.085), V(0.030, 0.093)]), 12)
		k.lathe("le.pale", PackedVector2Array([V(0.0, 0.0), V(0.045, 0.0), V(0.045, 0.012), V(0.030, 0.012), V(0.030, 0.093), V(0.045, 0.093), V(0.045, 0.105), V(0.0, 0.105)]), 12)
		k.pop()
	k.bx("le.pale", TAB.x - 0.10, 0.80, TAB.y + 0.04, TAB.x + 0.24, 0.818, TAB.y + 0.22, 0.004, "b")
	for i in 60:      # cut wicks, laid ready
		var x := TAB.x - 0.09 + 0.0054 * i
		k.tube("le.white", PackedVector3Array([Vector3(x, 0.822, TAB.y + 0.075 + 0.008 * rnd(i, 3.0)), Vector3(x, 0.822, TAB.y + 0.175 + 0.008 * rnd(i, 4.0))]), 0.0022, 3)
	k.put(P.stool(k), k.at(Vector3(TAB.x - 0.55, 0, TAB.y + 0.66)))
	k.put(P.stool(k), k.at(Vector3(TAB.x + 0.60, 0, TAB.y + 0.70), 0.7))
	k.sol_cyl(Vector3(TAB.x - 0.55, 0, TAB.y + 0.66), 0.17, 0.46)
	k.sol_cyl(Vector3(TAB.x + 0.60, 0, TAB.y + 0.70), 0.17, 0.46)
	# what reaches the tenth step: a spout on three metres of ash wood, and a cap on another
	for i in 2:
		var az := 51.0 + 4.0 * i
		var b := o + S.pol(RL - 0.05, az, 0.0)
		var n := Vector3(-sin(deg_to_rad(az)), 0, cos(deg_to_rad(az)))
		k.tube("le.timb", PackedVector3Array([b + n * 0.30, b + n * 0.05 + Vector3(0, 2.05, 0), b + n * 0.16 + Vector3(0, 2.62, 0)]), 0.015, 7, true)
		k.push(k.at(b + n * 0.17 + Vector3(0, 2.62, 0)))
		if i == 0:
			k.lathe("le.brass2", PackedVector2Array([V(0.0, 0.0), V(0.045, 0.01), V(0.060, 0.06), V(0.052, 0.085)]), 14)
			k.tube("le.brass2", PackedVector3Array([Vector3(0.05, 0.05, 0), Vector3(0.12, 0.08, 0), Vector3(0.16, 0.06, 0)]), 0.008, 6)
		else:
			k.lathe("le.brass2", PackedVector2Array([V(0.040, 0.0), V(0.034, 0.05), V(0.0, 0.085)]), 14)
		k.pop()
	# what one kneels on: two runners, worn where the knees go, and on some of the places what somebody has brought
	for q: Array in KNEEL:
		var r: float = q[0]
		var from := float(q[2]) - float(q[3]) * 0.62
		var to := float(q[2]) + float(q[3]) * (int(q[1]) - 0.38)
		var n := ceili((to - from) / 4.0)
		for t: Array in [["le.maro", 0.35, 0.010], ["le.wool", 0.30, 0.0125], ["le.maro", 0.27, 0.015]]:
			var w: float = t[1]
			for j in n:
				var a0 := lerpf(from, to, float(j) / n)
				var a1 := lerpf(from, to, float(j + 1) / n)
				M.q4(k, t[0], [o + S.pol(r - w, a0, t[2]), o + S.pol(r - w, a1, t[2]), o + S.pol(r + w, a1, t[2]), o + S.pol(r + w, a0, t[2])], [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP], [V(deg_to_rad(a0) * r, -w), V(deg_to_rad(a1) * r, -w), V(deg_to_rad(a1) * r, w), V(deg_to_rad(a0) * r, w)])
		for j in int(q[1]):
			var az := float(q[2]) + float(q[3]) * j
			var h := int(rnd(j, r) * 100.0)
			if h % 3 != 0:
				k.put(P.cushion(k, ["le.wool", "le.maro", "c.grey", "le.wool"][h % 4], h % 2 == 0), Transform3D(Basis(Vector3.UP, P.face(az) + 0.35 * (rnd(j, 9.0) - 0.5)), o + S.pol(r + 0.05 * (rnd(j, 8.0) - 0.5), az, 0.015)))
	# beside the door: oil for the lamps that are carried, and incense
	for q: Array in [[11.28, 0.40, 0.21], [10.74, 0.38, 0.21]]:
		k.put(P.jar(k, q[2], 0.56), k.at(Vector3(q[0], 0, q[1])))
		k.sol_cyl(Vector3(q[0], 0, q[1]), float(q[2]) + 0.03, 0.6)


const RED := [1, 1, 0, 1, 1, 1, 0, 1, 0, 1, 1, 0, 1, 0, 1, 1, 0, 1, 0]
const VAT := Vector3(20.15, 0, 1.30)
const TAB := Vector2(17.1, 0.46)
const KNEEL := [[3.28, 14, 74.0, 11.0], [2.34, 10, 80.0, 14.6]]      # [how far out, how many, from which azimuth, how far apart]


# ------------------------------------------------------------------ light
static func _light(k: Kit, _m: RefCounted, z: Variant) -> void:
	var amber := Color(1.0, 0.70, 0.40)
	for j in 8:
		var xf := stone_xf(j)
		z.omni(xf * Vector3(0, 0.36, 1.22), amber, 1.45, 9.0, {"att": 1.1, "shadow": true, "size": 0.05, "spec": 0.25, "fog": 0.5, "name": "Foot%d" % j})
		z.omni(xf * Vector3(0, 1.80, 0.22), Color(1.0, 0.72, 0.42), 0.35, 1.3, {"att": 1.0, "spec": 0.5, "gi": 0, "name": "Heart%d" % j})
		z.omni(xf * Vector3(0, 0.20, -1.06), amber, 0.42, 3.8, {"att": 1.25, "spec": 0.35, "gi": 0.6, "name": "Inner%d" % j})
	# the ninth: a mason's lamp, with a tin behind it
	z.omni(MASON + (Vector3(NINTH.x, 0, NINTH.y) - MASON).normalized() * 0.03 + Vector3(0, 1.50, 0), Color(1.0, 0.86, 0.70), 2.0, 6.5, {"att": 1.0, "shadow": true, "size": 0.05, "spec": 0.4, "fog": 0.7, "name": "Mason"})
	# the fire: what a stretch of the steps gives off together
	var fire := Color(1.0, 0.60, 0.28)
	for q: Array in [[80.0, 5.6], [116.0, 5.6], [152.0, 5.6], [188.0, 5.6], [219.0, 5.6], [247.0, 5.6]]:
		var az := deg_to_rad(float(q[0]))
		var x := Vector3(sin(az), 0, -cos(az))
		z.area(Vector3(A.x, 2.05, A.y) + x * float(q[1]), -x + Vector3(0, 0.75, 0), 3.0, 1.7, fire, 0.50, 11.0, {"att": 1.0, "spec": 0.35, "fog": 0.4, "name": "Fire%d" % int(q[0])})
	# the old lamp: over the floor, into the way that comes in under the steps, and up through the wheel, whose shadow goes round on the vault
	var old := Vector3(A.x, 1.10, A.y)
	z.omni(old, Color(1.0, 0.64, 0.32), 2.0, 10.0, {"att": 1.2, "shadow": true, "size": 0.06, "spec": 0.5, "fog": 0.5, "casts": z.layers(), "name": "Old"})
	z.spot(old + Vector3(0, 0.08, 0), Vector3(A.x, 8.0, A.y), Color(1.0, 0.62, 0.30), 5.0, 10.0, 64.0, {"att": 0.7, "edge": 0.6, "shadow": true, "size": 0.03, "spec": 0.4, "fog": 0.9, "casts": 1 << 19, "live": true, "name": "Up"})
	z.spot(old, way(X1) + Vector3(0, 1.0, 0), Color(1.0, 0.62, 0.30), 3.6, 13.0, 13.0, {"att": 0.7, "shadow": true, "spec": 0.5, "fog": 0.3, "casts": z.layers(), "name": "Low"})
	for e: float in [-1.0, 0.0, 1.0]:      # (they stand among the glasses, and light the back of the ledge and what is over it)
		z.omni(Vector3(A.x, 0, A.y) + S.pol(RL + 0.13, RED_AZ + e * 9.0, 1.24), Color(1.0, 0.23, 0.10), 0.26 if e > -0.5 else 0.36, 2.3 if e > -0.5 else 4.4, {"att": 1.1, "spec": 0.4, "fog": 0.5, "gi": 1.0 if e == 0.0 else 0.0, "name": "Red%d" % int(e + 1.0)})
	# one flame, half way along the Low Way: what is not lit by it is not lit
	var np := way(2.522) + way_t(2.522).cross(Vector3.UP) * (way_w(2.522) - 0.13)
	z.omni(np + Vector3(0, 1.13, 0), Color(1.0, 0.68, 0.38), 1.9, 7.0, {"att": 1.3, "shadow": true, "size": 0.03, "spec": 0.4, "fog": 0.6, "name": "Joint"})
	z.omni(VAT + Vector3(-0.45, 0.35, 0.60), Color(1.0, 0.36, 0.12), 0.35, 1.8, {"att": 1.0, "spec": 0.3, "gi": 0, "name": "Coals"})
	z.bounce(Vector3(C.x, 3.8, C.y), Vector3(18.4, 9.2, 17.0), {"energy": 1.2, "prop": 0.6})
	z.bounce(Vector3(A.x, 3.8, A.y + 0.8), Vector3(18.0, 9.2, 16.0), {"energy": 1.1, "prop": 0.6, "more": true})
	z.probe(Vector3(C.x, 3.6, C.y), Vector3(16.0, 8.6, 16.0), {"off": Vector3(0, -1.6, 0), "far": 24.0})
	z.probe(Vector3(A.x, 3.6, A.y + 0.8), Vector3(17.6, 8.6, 15.6), {"off": Vector3(0, -1.7, -0.8), "far": 24.0})


# ------------------------------------------------------------------ what one can do
static func _do(k: Kit, z: Variant, all: Array, one: int) -> void:
	var host: Node = z.host
	var q: Vector3 = all[one][0]
	var fl := Kit.new()
	fl.panel("ch.flame", Vector3(-0.036, 0, 0), Vector3(0.036, 0, 0), Vector3(0.036, 0.125, 0), Vector3(-0.036, 0.125, 0), Vector3.BACK, V(0, 1))
	var nd: Node3D = z.mover("Lit", fl, Transform3D(Basis.IDENTITY, q + Vector3(0, 0.090, 0)))
	nd.visible = bool(host.call("has", "cha.lit"))
	var az: float = all[one][2]
	var front := Vector3(A.x, 0, A.y) + S.pol(T0 - 0.35, az, 0.0)
	z.use(Vector3(front.x, 1.5, front.z), "Light a lamp", func() -> void:
		host.call("set_flag", "cha.lit")
		nd.visible = true
		host.call("sound", "cloth", z.transform * q, 0.3)
		host.call("toast", "Lit", "A taper is lent, and given back. It is not asked whom the lamp is for.\n\nThe ones on either side lean over a little.", 9.0),
		{"when": func() -> bool: return not bool(host.call("has", "cha.lit")), "sub": "One of them has only its wick", "reach": 2.2, "toward": q + Vector3(0, 0.05, 0), "box": [q.x - 0.06, q.y, q.z - 0.06, q.x + 0.06, q.y + 0.12, q.z + 0.06], "only": true})
	# one can count them. It has been tried
	var burning := all.size() - 1
	var st := {"n": 0}
	z.use(COUNT, "Count the lamps", func() -> void:
		var n := burning + (1 if bool(host.call("has", "cha.lit")) else 0)
		st["n"] = int(st["n"]) + 1
		if int(st["n"]) == 1:
			host.call("pass_time", 0.25, words(n), "It takes a quarter of an hour. Somebody with a ladle has waited until one had finished, and now says that these are not counted.")
		else:
			host.call("pass_time", 0.25, words(n - 2 + (int(st["n"]) * 5) % 4), "One does it again, to be sure. One is less sure."),
		{"sub": "They hold still for nobody", "reach": 1.7, "toward": Vector3(A.x + 0.5, 1.9, A.y + 6.0), "view": 14.0, "wide": 2.0})
	k.part_calm["ch_red"] = true


const COUNT := Vector3(16.35, 1.4, 3.85)


static func words(n: int) -> String:
	var one := ["", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen"]
	var ten := ["", "", "twenty", "thirty", "forty", "fifty", "sixty", "seventy", "eighty", "ninety"]
	var r := n % 100
	var t: String = one[r] if r < 20 else str(ten[r / 10]) + ("-" + str(one[r % 10]) if r % 10 > 0 else "")
	return (str(one[n / 100]) + " hundred and " + t).capitalize().replace(" Hundred And ", " hundred and ") if r > 0 else str(one[n / 100]).capitalize() + " hundred"


# ------------------------------------------------------------------ for whoever lives here
static func places() -> Array:
	var a: Array = []
	for j in 8:
		var xf := stone_xf(j)
		for e: float in [-1.0, 1.0]:
			var p := xf * Vector3(e * 0.30, 0.10, 1.22)
			a.append([p.x, 0.0, p.z, fposmod(22.5 + 45.0 * j + 180.0, 360.0)])
	var b: Array = []
	for q: Array in KNEEL:
		for j in int(q[1]):
			var az := float(q[2]) + float(q[3]) * j
			var p := Vector3(A.x, 0, A.y) + S.pol(q[0], az, 0.0)
			b.append([p.x, 0.0, p.z, az])
	return [
		{"id": "cha.steps", "room": "cha.founders", "name": "the Founders' steps", "acts": ["PRAY", "PILGRIM"], "pose": "kneel", "h": 0.12, "at": a},
		{"id": "cha.runners", "room": "cha.lamps", "name": "before the lamps", "acts": ["PRAY", "PILGRIM"], "pose": "kneel", "h": 0.02, "at": b},
		{"id": "cha.wicks", "room": "cha.lamps", "name": "the wicks and the cups", "acts": ["WORK"], "work": "clean", "pose": "sit", "h": 0.45, "at": [[TAB.x - 0.55, 0.0, TAB.y + 0.66, 0.0], [TAB.x + 0.60, 0.0, TAB.y + 0.70, 0.0]]},
	]


static func stores() -> Array:
	return [
		{"id": "cha.vat", "room": "cha.lamps", "kind": "vat", "good": "butter", "kg": 120.0, "m3": 0.132, "p": [VAT.x, 0.34, VAT.z], "n": 1},
		{"id": "cha.jars", "room": "cha.lamps", "kind": "jar", "good": "butter", "kg": 20.0, "m3": 0.022, "p": [21.62, 0.0, 0.72], "n": 2},
		{"id": "cha.oil", "room": "cha.lamps", "kind": "jar", "good": "lamp_oil", "kg": 30.0, "m3": 0.033, "p": [11.28, 0.0, 0.40], "n": 2},
		{"id": "cha.incense", "room": "cha.lamps", "kind": "chest", "good": "incense", "kg": 12.0, "m3": 0.030, "p": [15.25, 0.0, 0.34], "n": 1},
	]
