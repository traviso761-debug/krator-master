extends RefCounted
## THE SOUTH GATE (the podium's S face, sector S): where a subject of the State arrives. "Midwinter. The sun is behind the building":
## this side has no sun from May to August, and the cloud lies on the roof of the podium, so what one sees is the first thirty metres
## of a building half a kilometre high, a gold face, and over it a darker place in the grey that goes up and does not end. Then a
## hexagon of lamplit onyx (the exterior's own: 28 m wide, 24 tall, a gold ring in a stone one), a court open to the sky with black
## water in it and somebody thirteen metres tall with both hands raised, and a small door.
##   the light: a grey sky, four lamps to a side in the onyx, the glass of the offices, where they have been at work since six.
## The Heirs' way, white stone that nobody walks on, comes in from the city down the middle of all this, runs into the black water on one
## side of the giant and out of it on the other, and narrows to the door; whoever else comes in goes round. The paving is wet: the court
## has a second one hanging under it, with its lamps lit.
## Local axes: +z south, the way one came; -z in. The podium's face at z 46.41, the atrium round 0, the hall's door at -29.44.

const Kit := preload("res://sanctum/sn_kit.gd")
const Parts := preload("res://sanctum/sn_parts.gd")
const Plan := preload("res://sanctum/sn_plan.gd")
const Servant := preload("res://sanctum/sn_servant.gd")
const Folk := preload("res://sanctum/sn_folk.gd")
const Colossus := preload("res://sanctum/sn_colossus.gd")
const Script_ := preload("res://krator/kscript_plaques.gd")

const R := 14.0                  # the gate: a hexagon standing on the ground, its corner radius
const C := 12.1244               # ... and its middle's height
const ZF := 46.41                # the podium's face
const ZI := 29.4449              # the atrium's
const TOP := 29.5                # the podium's roof
const FORE := -0.5               # the forecourt
const ZP := 53.0                 # the platform's edge
const LINE := 84                 # those who may stand in the line at the hall's door ...
const LINE_BRASS := 11           # ... of whom eleven have a stud of brass each to stand on, so far apart
const LINE_D := 1.16
const LINE_X := -3.35            # along the white stone, and not on it
const MATS := [[-15.6, 75.0, 0.30, "w.2"], [-15.6, 90.4, -0.45, "w.3"], [15.6, 75.0, 0.95, "e.2"], [15.6, 89.8, 0.20, "e.3"]]      # four mats round a brazier: x, z, turn, the lane
const WALL := 2.4                # how thick the atrium's walls are
const TH := 0.5196               # as far as the court's own paving goes in under its doors
const RIB := 5                   # ribs in the passage
const RW := 1.10

const KEYS := ["f.wet", "f.fore", "f.pass", "f.way", "holm", "l.holm", "moss.w", "shade.tree", "bark", "wood", "cer", "ash", "ashd", "cream", "blk", "bas", "brz", "brzb", "brass", "gilt", "verd", "iron", "cel", "cal", "velv", "f.court", "f.flag", "f.nave", "f.black", "g.warm", "g.lamp", "g.dim", "g.off", "scale", "obs", "parch", "mask", "musl", "dam", "blkc", "felt", "woods", "pack.a", "pack.b", "reed.mat", "silk", "hd.b", "hd.w", "hd.k", "page.y"]


static func materials(mats: Object) -> void:
	var pw := (ZF - ZI - RIB * RW) / (RIB - 1)
	mats.call("add", "onyx.gate", {"s": "sn_onyx", "lib": "stone.onyx", "size": Vector2(pw, 14.0), "slab": Vector2(pw * 0.5, 4.6667), "tile": 11.0, "lamp": Vector4(0, 1.6, 7.5, 1.0),
		"glow": Vector3(1.0, 0.72, 0.38), "energy": 1.25, "dark": 0.09, "lit": 1.0, "gi": Color(0.5, 0.36, 0.18), "emit": Color(1.0, 0.70, 0.36), "e": 0.34})
	mats.call("add", "onyx.crown", {"s": "sn_onyx", "lib": "stone.onyx", "size": Vector2(pw, 14.0), "slab": Vector2(pw * 0.5, 4.6667), "tile": 11.0, "lamp": Vector4(0, 7.0, 8.0, 0.6),
		"glow": Vector3(1.0, 0.72, 0.38), "energy": 1.1, "dark": 0.08, "lit": 1.0, "gi": Color(0.5, 0.36, 0.18), "emit": Color(1.0, 0.70, 0.36), "e": 0.2})
	for q: Array in [["alab.off", 0.95, 0.06, Vector3(1.0, 0.76, 0.46)], ["alab.cold", 0.20, 0.10, Vector3(1.0, 0.70, 0.40)]]:
		mats.call("add", q[0], {"s": "sn_onyx", "lib": "stone.alabaster", "size": Vector2(5.0, 20.4), "slab": Vector2(1.25, 1.7), "tile": 2.4, "lamp": Vector4(0.4, 2.0, 7.0, 1.0), "glow": q[3],
			"energy": q[1], "dark": q[2], "thick": 0.8, "lit": 1.0, "emit": Color(q[3].x, q[3].y, q[3].z), "e": float(q[1]) * 0.35})
	# out of doors, under the cloud: basalt with water standing on it, and the Heirs' way
	mats.call("add", "f.wet", {"s": "sn_floor", "lib": "stone.basalt.polished", "tile": 2.6, "slab": Vector2(2.4, 1.2), "rough_mul": 0.9, "rough_add": 0.10, "vary": 0.28, "joint": 0.022, "joint_metal": 0.0,
		"joint_col": Vector3(0.012, 0.012, 0.013), "pools": 0.55, "gi": Color(0.05, 0.05, 0.055)})
	mats.call("add", "f.fore", {"s": "sn_floor", "lib": "stone.basalt.polished", "tile": 2.6, "slab": Vector2(3.0, 1.5), "rough_mul": 1.0, "rough_add": 0.12, "vary": 0.30, "joint": 0.026, "joint_metal": 0.0,
		"joint_col": Vector3(0.012, 0.012, 0.013), "tint": "ffffff", "gain": 1.35, "pools": 0.47, "gi": Color(0.075, 0.08, 0.085)})
	# ... and beside the white way, which has no wear in it at all, where everybody else has stood
	var tread := func(pts: Array, half: float) -> PackedVector4Array:
		var out := PackedVector4Array()
		for q: Array in pts:
			for i in q.size():
				out.append(Vector4((q[i] as Vector2).x, (q[i] as Vector2).y, 1.0 if i == q.size() - 1 else 0.0, half))
		return out
	var inside: PackedVector4Array = tread.call([[Vector2(-2.2, -30.0), Vector2(LINE_X, -25.2)] + LINE_WAY.slice(0, 5) + [Vector2(LINE_X, 31.0)], [Vector2(5.2, 31.0), Vector2(7.6, 13.0), Vector2(14.2, 0.0), Vector2(7.1, -12.3), Vector2(2.2, -29.0)]], 1.25)
	var outside: PackedVector4Array = tread.call([[Vector2(LINE_X, 29.0), Vector2(LINE_X, 120.0)], [Vector2(5.2, 29.0), Vector2(5.2, 55.0), Vector2(7.6, 60.0), Vector2(7.6, 120.0)]], 1.25)
	for q: Array in [["f.wet", inside], ["f.fore", outside]]:
		var fm: ShaderMaterial = mats.call("mat", q[0])
		fm.set_shader_parameter("worn", q[1])
		fm.set_shader_parameter("worn_n", (q[1] as PackedVector4Array).size())
		fm.set_shader_parameter("worn_k", 0.85)
		fm.set_shader_parameter("worn_to", Vector2(1.9, 0.05))
	var ps: Dictionary = (mats.call("spec", "f.nave") as Dictionary).duplicate()
	ps.merge({"worn": outside, "worn_n": outside.size(), "worn_k": 0.8, "worn_to": Vector2(2.2, 0.16)}, true)
	mats.call("add", "f.pass", ps)
	mats.call("add", "holm", {"lib": "foliage.tea.clipped", "tile": 1.1, "macro_k": 0.5, "nscale": 1.2, "tint": "8d9a86", "sat": 0.62, "spec": 0.25, "cast": false})
	mats.call("add", "l.holm", {"s": "sn_leaf", "lib": "card.crop.tea", "pin": 1.0, "back": 0.25, "tint": "93a38b", "cast": false})
	# (under a whole sky of cloud a tree has no shadow with an edge, only less light beneath it: laid on the paving as a soft stain)
	var sh := StandardMaterial3D.new()
	sh.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sh.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sh.albedo_color = Color(0.012, 0.014, 0.018)
	var gr := Gradient.new()
	gr.offsets = PackedFloat32Array([0.0, 0.42, 0.72, 1.0])
	gr.colors = PackedColorArray([Color(1, 1, 1, 0.66), Color(1, 1, 1, 0.52), Color(1, 1, 1, 0.16), Color(1, 1, 1, 0.0)])
	var gt := GradientTexture2D.new()
	gt.gradient = gr
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 128
	gt.height = 128
	sh.albedo_texture = gt
	mats.call("add", "shade.tree", {"mat": sh, "gi": Color(0.05, 0.05, 0.05), "cast": false})
	# behind the two doors: boards and tiles
	mats.call("add", "f.cloak", {"lib": "wood.mahogany", "tile": 1.6, "tint": "9a9278", "gain": 3.6, "sat": 0.16, "rough_mul": 0.9, "rough_add": 0.12, "nscale": 0.3, "macro_k": 0.4, "spec": 0.4})
	mats.call("add", "f.wash", {"s": "sn_floor", "lib": "ceramic.celadon.glazed", "lib2": "stone.marble.black", "tile": 1.4, "slab": Vector2(0.30, 0.30), "pat": 1, "p0": 0.30, "rough_mul": 0.8, "rough_add": 0.08, "vary": 0.18, "calm": 0.6, "joint": 0.008, "joint_metal": 0.0, "joint_col": Vector3(0.20, 0.20, 0.19), "gi": Color(0.20, 0.24, 0.21)})
	mats.call("add", "tile.c", {"lib": "ceramic.celadon.glazed", "tile": 1.2, "tint": "e8efe6", "rough_mul": 0.8, "rough_add": 0.05, "macro_k": 0.35, "nscale": 0.35, "calm": 0.35})
	mats.call("add", "glaze.w", {"lib": "cyber.ceramic.surgical", "tile": 1.0, "calm": 0.9, "rough_mul": 0.6})
	mats.call("add", "wood.cut", {"lib": "wood.silver", "tile": 0.7, "tint": "e2cfa6", "macro_k": 0.2, "spec": 0.2})
	mats.call("add", "dough", {"lib": "plaster.white_stucco_02", "tile": 0.6, "tint": "efe3cb", "calm": 0.7, "nscale": 0.1, "spec": 0.25})
	mats.call("add", "crust", {"lib": "stone.travertine", "tile": 0.5, "tint": "c79a5e", "calm": 0.35, "nscale": 0.5, "rough_add": 0.2, "spec": 0.25})
	mats.call("add", "moss.w", {"lib": "ground.moss001", "tile": 1.8, "macro_k": 0.4, "tint": "8c9a80", "spec": 0.2})
	mats.call("add", "g.pane", {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.74, 0.44), "energy": 0.55, "tile": 1.6, "lit": 1.0})
	mats.call("add", "pale", {"lib": "stone.marble.ashlar", "blocks": true, "tile": 3.4, "tint": "e6e2da", "macro_k": 0.6, "rough_mul": 0.95, "rough_add": 0.10, "nscale": 0.28, "calm": 0.35, "sat": 0.6})
	mats.call("add", "far", {"lib": "stone.marble.ashlar", "blocks": true, "tile": 9.0, "tint": "8f959c", "macro_k": 0.6, "calm": 0.6, "sat": 0.3, "cast": false})
	var gp := ShaderMaterial.new()
	gp.shader = load("res://sanctum/shaders/sn_plate.gdshader")
	gp.set_shader_parameter("alb", mats.call("tex", "metal.gilt.leaf", "albedo"))
	gp.set_shader_parameter("rgh", mats.call("tex", "metal.gilt.leaf", "roughness"))
	mats.call("add", "gold.plate", {"mat": gp, "gi": Color(0.62, 0.42, 0.14)})
	var gc := gp.duplicate() as ShaderMaterial      # (what is cut for its size needs no plates to give it one: a casting, its joints a hair)
	gc.set_shader_parameter("seam_k", 0.16)
	gc.set_shader_parameter("plate", 2.6)
	gc.set_shader_parameter("rough", 0.30)
	mats.call("add", "gold.cast", {"mat": gc, "gi": Color(0.62, 0.42, 0.14)})
	var ov := ShaderMaterial.new()
	ov.shader = load("res://sanctum/shaders/sn_overcast.gdshader")
	for q: Array in [["low", Vector3(0.30, 0.355, 0.42)], ["high", Vector3(0.275, 0.325, 0.385)], ["glow", Vector3(0.17, 0.165, 0.15)]]:
		ov.set_shader_parameter(q[0], q[1])
	mats.call("add", "overcast", {"mat": ov, "gi": Color(0.3, 0.35, 0.4), "cast": false})


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	z.set_meta("start", [Vector3(0, -0.3, 92.0), 0.0])
	var sp: Dictionary = (z.get("spec") as Dictionary).duplicate()
	# under the cloud: a grey haze that thickens with distance and with height
	sp.merge({"sky": true, "sun": false, "skyc": 0.0, "ambc": Color(0.62, 0.74, 0.92), "ambe": 0.17, "haze": 0.0046, "hazec": Color(0.30, 0.355, 0.42).linear_to_srgb(), "hazeh": 50.0, "hazek": -0.021, "fog": 0.8, "exp": 1.0, "sea": false}, true)
	z.set("spec", sp)
	# (a court is not a street: the mist stays outside, so that the black floor is black and the door at its far end is seen)
	z.set_meta("airs", [{"box": AABB(Vector3(-36.0, -3.0, -34.0), Vector3(72.0, 40.0, 63.0)), "fog": 0.22}, {"box": AABB(Vector3(-15.0, -3.0, 29.0), Vector3(30.0, 32.0, 18.0)), "fog": 0.45}])
	_front(k, z)
	_passage(k, z)
	_atrium(k, z)
	_portal(k, z)
	_pool(k, z)
	_fore(k, z)
	_groves(k, z)
	_tea(k, z)
	_bread(k, z)
	_letters(k, z)
	_things(k)
	_way(k)
	_beyond(k, z)
	_dock(k, z)
	_checked(k, z)
	_light(k, z)
	_uses(k, z)
	z.call("stores")


# ------------------------------------------------------------------ the hexagon
## corner j of a hexagon standing on the ground, r its radius, its middle as high as the gate's; its lower corners brought to y = 0
static func hx(r: float, j: int) -> Vector2:
	var jj := posmod(j, 6)
	var p := Vector2(cos(jj * PI / 3.0) * r, C + sin(jj * PI / 3.0) * r)
	if jj == 4 or jj == 5:       # along the lower side from the middle corner to the ground
		var s := -1.0 if jj == 4 else 1.0
		return Vector2(s * (r - C / tan(PI / 3.0)), 0.0)
	return p


## a hexagonal hoop standing on the ground, z0 to z1 (z1 the greater), its opening r0, its outside r1
static func hoop(k: Kit, key: String, r0: float, r1: float, z0: float, z1: float, front := true, back := true, outer := true) -> void:
	for j: int in [0, 1, 2, 3, 5]:
		var a := hx(r0, j)
		var b := hx(r0, j + 1)
		var c := hx(r1, j + 1)
		var d := hx(r1, j)
		if j == 3:
			b = hx(r0, 4)
			c = hx(r1, 4)
		var n := ((a + b) * 0.5 - Vector2(0, C)).normalized()
		if j in [3, 5]:
			n = Vector2(-0.8660254 if j == 3 else 0.8660254, -0.5)
		var V := func(p: Vector2, zz: float) -> Vector3: return Vector3(p.x, p.y, zz)
		if front:
			k.quad(key, V.call(a, z1), V.call(b, z1), V.call(c, z1), V.call(d, z1), Vector3.BACK)
		if back:
			k.quad(key, V.call(a, z0), V.call(b, z0), V.call(c, z0), V.call(d, z0), Vector3.FORWARD)
		k.quad(key, V.call(a, z0), V.call(b, z0), V.call(b, z1), V.call(a, z1), Vector3(-n.x, -n.y, 0))
		if outer:
			k.quad(key, V.call(d, z0), V.call(c, z0), V.call(c, z1), V.call(d, z1), Vector3(n.x, n.y, 0))


## what of such a hoop one can walk into: its two legs, from the ground to its widest corners
static func _legs(k: Kit, r0: float, r1: float, z0: float, z1: float) -> void:
	var foot := C / tan(PI / 3.0)
	for s: float in [-1.0, 1.0]:
		var p := PackedVector3Array()
		for zz: float in [z0, z1]:
			p.append_array([Vector3(s * (r0 - foot), 0, zz), Vector3(s * r0, C, zz), Vector3(s * r1, C, zz), Vector3(s * (r1 - foot), 0, zz)])
		k.sol_hull(p)


## an upright wall at z, x0..x1 by y0..y1, looking along `out` (1: +z), with the gate cut out of it
static func pierced(k: Kit, key: String, x0: float, x1: float, y0: float, y1: float, r: float, zz: float, out: float) -> void:
	var hole := PackedVector2Array()
	for p: Vector2 in [hx(r, 0), hx(r, 1), hx(r, 2), hx(r, 3), hx(r, 4), Vector2(hx(r, 4).x, -2.0), Vector2(hx(r, 5).x, -2.0), hx(r, 5)]:
		hole.append(Vector2(p.x, -out * p.y))
	var w := Plan.rect(x0, minf(-out * y0, -out * y1), x1, maxf(-out * y0, -out * y1))
	k.push(Transform3D(Basis(Vector3.RIGHT, out * PI * 0.5), Vector3(0, 0, zz)))
	for q: PackedVector2Array in Geometry2D.clip_polygons(w, hole):
		k.flat(key, q, 0.0)
	k.pop()


# ------------------------------------------------------------------ the podium's face
static func _front(k: Kit, z: Node3D) -> void:
	pierced(k, "pale", -20.6, 20.6, FORE, TOP, R, ZF, 1.0)
	for q: Array in [["gilt", 0.0, 1.4, 0.2, 1.0], ["pale", 1.4, 3.2, 0.1, 0.7], ["pale", 3.2, 4.0, 0.1, 0.42], ["pale", 4.0, 4.7, 0.1, 0.18]]:
		hoop(k, q[0], R + float(q[1]), R + float(q[2]), ZF - float(q[3]), ZF + float(q[4]), true, false)
		_legs(k, R + float(q[1]), R + float(q[2]), ZF - float(q[3]), ZF + float(q[4]))
	for s: float in [-1.0, 1.0]:
		k.sol_box(minf(s * 14.0, s * 21.0), FORE, ZI, maxf(s * 14.0, s * 21.0), TOP, ZF)
		k.sol_box(minf(s * 20.0, s * 156.0), FORE, ZF - 2.0, maxf(s * 20.0, s * 156.0), TOP, ZF + 0.1)
		for i in 9:      # (six before the forecourt, and three that one sees down the street at its corner)
			var x := s * (28.5 + 15.0 * i)
			k.put(_bay(k, (i * 5 + (2 if s > 0 else 0)) % 3), Transform3D(Basis.IDENTITY, Vector3(x, FORE, ZF)))
		for i in 10:
			var x := s * (21.0 + 15.0 * i)
			k.put(_buttress(k, i == 0), Transform3D(Basis.IDENTITY, Vector3(x, FORE, ZF)))
			k.sol_prism(Kit.cruci(2.15, 2.8, 3, 0.24, Vector2(x, ZF)), FORE, 12.0)
			var who := i * 3 + (1 if s > 0 else 0)
			k.put(Parts.bust(k, ["hd.b", "hd.k", "hd.b", "hd.w"][who % 4], false, (who / 2) % 4), Transform3D(Basis.from_scale(Vector3.ONE * 5.75), Vector3(x, TOP + 3.1, ZF - 0.4)))
	# the cornice and the parapet, broken by the buttresses
	k.sweep("pale", PackedVector2Array([Vector2(-156, ZF), Vector2(156, ZF)]), PackedVector2Array([Vector2(0, -1.5), Vector2(0.35, -1.1), Vector2(0.35, -0.7), Vector2(0.8, -0.3), Vector2(0.8, 0.5), Vector2(0.15, 0.5), Vector2(0.15, 1.5), Vector2(-1.0, 1.5)]), TOP, {"at": Vector2(0, 200)})
	k.sweep("gilt", PackedVector2Array([Vector2(-156, ZF), Vector2(156, ZF)]), PackedVector2Array([Vector2(0.80, 0.02), Vector2(0.86, 0.02), Vector2(0.86, 0.14), Vector2(0.80, 0.14)]), TOP, {"at": Vector2(0, 200)})
	# the face over the gate
	k.prism("pale", Kit.cruci(9.0, 7.0, 3, 0.8, Vector2(0, ZF - 8.0)), TOP, TOP + 3.4)
	k.prism("gilt", Kit.cruci(9.1, 7.1, 3, 0.8, Vector2(0, ZF - 8.0)), TOP + 3.0, TOP + 3.12, {"bot": true})
	# (cut to be seen from under it: shoulders in their cloth, and a crown whose steps show one over the other)
	Colossus.bust(k, Transform3D(Basis.from_scale(Vector3.ONE * 19.5), Vector3(0, TOP + 3.4, ZF - 7.6)))
	# the State's cloth, either side
	for s: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis.IDENTITY, Vector3(s * 21.0, TOP - 3.4, ZF + 3.02)))
		Parts.banner(k, 2.7, 17.0)
		k.bx("brz", -1.6, 0.0, -0.10, 1.6, 0.16, 0.10, 0.02)
		k.pop()


## a buttress in four setbacks, a pedestal on top for somebody's head
static func _buttress(k: Kit, big: bool) -> String:
	var nm := "butt_%d" % int(big)
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var y := 0.0
	for q: Array in [[2.15, 2.8, 3.2, "bas"], [1.95, 2.5, 12.6, "pale"], [1.70, 2.05, 21.5, "pale"], [1.45, 1.55, 28.0, "pale"], [1.70, 1.80, 29.4, "pale"], [1.45, 1.55, 33.0, "pale"]]:
		p.prism(q[3], Kit.cruci(q[0], q[1], 3, 0.24), y, q[2])
		y = q[2]
	for q: Array in [[1.96, 2.51, 12.2], [1.71, 2.06, 21.1], [1.71, 1.81, 29.0]]:
		p.prism("gilt", Kit.cruci(float(q[0]) + 0.03, float(q[1]) + 0.03, 3, 0.24), q[2], float(q[2]) + 0.10, {"bot": true})
	if not big:       # a lamp in a bronze cage at a third of its height
		p.push(Transform3D(Basis.IDENTITY, Vector3(0, 6.6, 2.52)))
		p.bx("brz", -0.34, 0.0, 0.0, 0.34, 0.12, 0.62, 0.02)
		p.bx("brz", -0.34, 1.9, 0.0, 0.34, 2.06, 0.62, 0.02)
		p.bx("g.lamp", -0.21, 0.12, 0.12, 0.21, 1.9, 0.52, 0.0)
		for x: float in [-0.27, 0.27]:
			for d: float in [0.08, 0.56]:
				p.bx("brz", x - 0.035, 0.12, d - 0.035, x + 0.035, 1.9, d + 0.035, 0.0)
		p.pop()
	return nm


## a bay of offices between two buttresses: a stepped recess, five storeys of bronze and glass in it, somebody's lamp here and there
static func _bay(k: Kit, v: int) -> String:
	var nm := "bay_%d" % v
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	p.wall("pale", Vector2(-7.5, 0), Vector2(7.5, 0), 3.0, 0.0, 30.0, [{"s": 7.5, "w": 7.2, "y": 3.6, "h": 21.6, "head": "step", "n": 4, "rise": 3.2, "shut": true, "fill": "obs", "fill_d": 2.5, "metres": true}], {"at": Vector2(0, 90), "orders": 3, "od": 0.36, "os": 0.42, "sillkey": "bas", "solid": false})
	p.bx("bas", -7.5, 0.0, 0.0, 7.5, 1.4, 0.42, 0.04, "bnew")
	p.bx("pale", -7.5, 1.4, 0.0, 7.5, 2.5, 0.22, 0.03, "bnew")
	p.sol_box(-7.5, 0.0, -0.1, 7.5, 1.4, 0.42)
	p.sol_box(-7.5, 1.4, -0.1, 7.5, 2.5, 0.22)
	for j in 5:
		var y := 3.6 + 4.2 * j
		p.bx("brzb", -3.6, y - 0.55, -2.5, 3.6, y + 0.35, -2.20, 0.0, "new")
		p.bx("verd", -3.6, y - 0.42, -2.20, 3.6, y + 0.22, -2.16, 0.0, "new")
	for i in 7:
		var x := -3.6 + 1.2 * i
		p.bx("brz", x - 0.07, 3.6, -2.5, x + 0.07, 24.2 - 0.5 * absf(i - 3), -2.02, 0.0, "nb")
	var g := RandomNumberGenerator.new()
	g.seed = 77 + v * 13
	for j in 4:
		for i in 6:
			if g.randf() < 0.30:
				var x := -3.6 + 1.2 * i
				var y := 3.95 + 4.2 * j
				p.quad("g.pane", Vector3(x + 0.08, y, -2.46), Vector3(x + 1.12, y, -2.46), Vector3(x + 1.12, y + 3.25, -2.46), Vector3(x + 0.08, y + 3.25, -2.46), Vector3.BACK)
	return nm


# ------------------------------------------------------------------ the passage: five ribs, four bays of lamplit onyx
static func _passage(k: Kit, z: Node3D) -> void:
	var L := ZF - ZI
	var pw := (L - RIB * RW) / (RIB - 1)
	k.flat("f.pass", Plan.rect(-7.6, 34.6 * 0.8660254, 7.6, ZF), 0.0)      # (from where the atrium's floor ends to where the portico's begins)
	k.sol_box(-9.0, -1.2, ZI - 0.6, 9.0, 0.0, ZP)
	for i in RIB:
		var z0 := ZI + (pw + RW) * i
		hoop(k, "ash", R - 0.95, R + 0.1, z0 + (0.06 if i == 0 else 0.0), z0 + RW - (0.06 if i == RIB - 1 else 0.0), true, true, false)      # (the first and the last stand a hand back from the walls they come out of, not in their planes)
		hoop(k, "gilt", R - 1.02, R - 0.95, z0 + RW * 0.5 - 0.10, z0 + RW * 0.5 + 0.10, true, true, false)
		for s: float in [-1.0, 1.0]:      # its foot
			var x := s * absf(hx(R - 0.95, 5).x)
			k.sb("blk", minf(x - s * 0.18, x + s * 1.5), 0.0, z0 - 0.06, maxf(x - s * 0.18, x + s * 1.5), 1.0, z0 + RW + 0.06, 0.03, "b")
	for i in RIB - 1:
		var z0 := ZI + (pw + RW) * i + RW
		var z1 := z0 + pw
		for j: int in [0, 1, 2, 3, 5]:
			var a := hx(R, j)
			var b := hx(R, 4 if j == 3 else j + 1)
			var lo := a if a.y < b.y else b
			var hi := b if a.y < b.y else a
			var n := Vector2(0, C) - (a + b) * 0.5
			n = n.normalized()
			k.panel("onyx.gate" if j in [3, 5] else "onyx.crown", Vector3(lo.x, lo.y, z0), Vector3(lo.x, lo.y, z1), Vector3(hi.x, hi.y, z1), Vector3(hi.x, hi.y, z0), Vector3(n.x, n.y, 0))
		# threads of gold over it, and a bead where two slabs meet
		for j: int in [3, 5]:
			var a := hx(R - 0.10, j if j == 3 else 5)
			var b := hx(R - 0.10, 4 if j == 3 else 0)
			for q in 2:
				var p := a.lerp(b, 0.333 + 0.333 * q)
				k.tube("gilt", PackedVector3Array([Vector3(p.x, p.y, z0), Vector3(p.x, p.y, z1)]), 0.040, 6)
			k.tube("gilt", PackedVector3Array([Vector3(a.x, a.y, (z0 + z1) * 0.5), Vector3(b.x, b.y, (z0 + z1) * 0.5)]), 0.045, 6)
		for j: int in [0, 1, 2, 3]:      # (dark bars here were black slots in the lit stone from the road)
			var a := hx(R - 0.05, j)
			k.tube("gilt", PackedVector3Array([Vector3(a.x, a.y, z0), Vector3(a.x, a.y, z1)]), 0.13, 8)
		if i % 2 == 1:
			k.put(Parts.pendant(k, 8.5, 0.85, "g.warm"), k.at(Vector3(0, hx(R, 1).y, (z0 + z1) * 0.5)))
	# (its walls lean outward behind the ribs, and one can step in between two of them, as far as the thread of gold that stands a hand before the
	# stone: a wall along the ribs' own faces stopped one there at nothing)
	var foot := hx(R - 0.145, 5).x
	for s: float in [-1.0, 1.0]:
		var p := PackedVector3Array()
		for zz: float in [ZI, ZF]:
			p.append_array([Vector3(s * foot, 0, zz), Vector3(s * (R - 0.145), C, zz), Vector3(s * 16.0, C, zz), Vector3(s * 16.0, -0.4, zz)])
		k.sol_hull(p)
	for i in RIB:
		_legs(k, R - 0.95, R + 0.1, ZI + (pw + RW) * i, ZI + (pw + RW) * i + RW)


# ------------------------------------------------------------------ the atrium
static func _atrium(k: Kit, z: Node3D) -> void:
	var h := Plan.hexagon(34.0)
	k.flat("f.wet", Plan.hexagon(34.6), 0.0)
	k.sol_floor(Plan.hexagon(36.0), 0.0, 1.2)
	var ring := Plan.hexagon(30.2)      # where its water goes: round the court, three metres from the walls
	for j in 6:
		Parts.drains(k, ring[j], ring[(j + 1) % 6], 0.0, 2.6)
	# the gate's inner face
	pierced(k, "pale", -17.0, 17.0, 0.0, TOP, R, ZI, -1.0)
	hoop(k, "gilt", R, R + 1.2, ZI - 0.9, ZI + 0.1, false, true)
	hoop(k, "pale", R + 1.2, R + 2.4, ZI - 0.6, ZI + 0.1, false, true)
	_legs(k, R, R + 1.2, ZI - 0.9, ZI + 0.1)
	_legs(k, R + 1.2, R + 2.4, ZI - 0.6, ZI + 0.1)
	for j in 6:
		var a := h[j]
		var b := h[(j + 1) % 6]
		var mid := (a + b) * 0.5
		var n := -mid.normalized()
		var t := Transform3D(Basis(Vector3.UP, atan2(n.x, n.y)), Vector3(mid.x, 0, mid.y))
		if j != 1:
			for i in 3:
				if j == 4 and i == 1:
					continue
				k.put(_lancet(k, (j + i * 2) % 3, 0 if i != 1 else (2 if j in [2, 3] else 1)), t * Transform3D(Basis.IDENTITY, Vector3((i - 1) * 11.3333, 0, 0)))
			k.push(t)
			if j == 4:
				k.sol_box(-17.0, 0.0, -2.0, -6.4, TOP, 0.0)
				k.sol_box(6.4, 0.0, -2.0, 17.0, TOP, 0.0)
			else:
				for s: float in [-1.0, 1.0]:      # (a door's reveal narrows in two steps, and so does what stops one)
					k.sol_prism(PackedVector2Array([Vector2(s * 1.82, 0.0), Vector2(s * 17.0, 0.0), Vector2(s * 17.0, -WALL), Vector2(s * 1.1, -WALL), Vector2(s * 1.1, -1.1)]), 0.0, TOP)
				k.flat("bas", PackedVector2Array([Vector2(-1.46, -TH), Vector2(1.46, -TH), Vector2(1.46, -1.1), Vector2(-1.46, -1.1)]), 0.0)
				k.sol_box(-1.1, 2.7, -WALL, 1.1, TOP, 0.0)
				if j in [2, 3]:
					_room(k, z, j == 2)
				else:      # (shut, and one goes up to it: a wall straight across stopped one an arm's length and a half before the leaf, at nothing)
					k.sol_box(-1.1, 0.0, -WALL, 1.1, 2.7, -1.25)
					k.flat("bas", PackedVector2Array([Vector2(-1.1, -1.1), Vector2(1.1, -1.1), Vector2(1.1, -1.36), Vector2(-1.1, -1.36)]), 0.0)
				k.bx("brass", -1.46, -0.02, -TH - 0.05, 1.46, 0.006, -TH + 0.05, 0.0, "bnsew")
				k.put(Parts.bench(k, 3.0, "bas", "blk"), Transform3D(Basis.IDENTITY, Vector3(-5.67, 0, 1.9)))
				k.put(Parts.bench(k, 3.0, "bas", "blk"), Transform3D(Basis.IDENTITY, Vector3(5.67, 0, 1.9)))
			for x: float in [-5.6667, 5.6667]:
				k.put(_shaft(k), Transform3D(Basis.IDENTITY, Vector3(x, 0, 0)))
			k.pop()
		# the corner: a cluster of shafts to the parapet, a mast's lamp at its foot
		var c := a.normalized() * 33.0
		k.prism("bas", Plan.hexagon(1.9, 0.0, c), 0.0, 2.6)
		k.prism("pale", Plan.hexagon(1.55, 0.0, c), 2.6, TOP + 0.4)
		k.prism("gilt", Plan.hexagon(1.60, 0.0, c), 2.6, 2.72, {"bot": true})
		k.sol_cyl(Vector3(c.x, 0, c.y), 1.8, 8.0)
		var u := a.normalized()
		k.put(Parts.lamp(k, "g.warm", 4.6), k.at(Vector3(u.x * 26.5, 0, u.y * 26.5)))
	k.sweep("pale", h, Kit.prof_string(0.9, 0.55), 26.2, {"closed": true})
	k.sweep("pale", h, PackedVector2Array([Vector2(0, -1.0), Vector2(0.45, -0.6), Vector2(0.45, 0.0), Vector2(0.9, 0.3), Vector2(0.9, 1.5), Vector2(-0.6, 1.5)]), TOP, {"closed": true})
	k.sweep("gilt", h, PackedVector2Array([Vector2(0.90, 0.6), Vector2(0.95, 0.6), Vector2(0.95, 0.72), Vector2(0.90, 0.72)]), TOP, {"closed": true})


## behind the two doors one may go in at, a room each: 6.4 m by 4.6, 3.2 high, for people who will be here all day. Drawn in the frame of its
## side of the court (z = 0 the court's face, +z the middle, x along). coats: left of the gate, where a wet cloak is given up; else at the
## end of the line, water and what goes with it
static func _room(k: Kit, z: Node3D, coats: bool) -> void:
	const X := 3.2
	const Z0 := -7.0
	const Z1 := -WALL
	const H := 3.2
	var id := "cloaks" if coats else "wash"
	k.flat("f.cloak" if coats else "f.wash", PackedVector2Array([Vector2(-1.1, -1.1), Vector2(1.1, -1.1), Vector2(1.1, Z1), Vector2(X, Z1), Vector2(X, Z0), Vector2(-X, Z0), Vector2(-X, Z1), Vector2(-1.1, Z1)]), 0.0)
	k.bx("brass", -1.1, -0.02, -1.15, 1.1, 0.006, -1.05, 0.0, "bnsew")
	k.sol_box(-X - 0.4, -1.2, Z0 - 0.4, X + 0.4, 0.0, -0.3)
	k.quad("plas", Vector3(-X, H, Z0), Vector3(X, H, Z0), Vector3(X, H, Z1), Vector3(-X, H, Z1), Vector3.DOWN)
	k.sol_box(-X - 0.4, H, Z0 - 0.4, X + 0.4, H + 0.4, Z1)
	k.sol_box(-X - 0.4, 0.0, Z0 - 0.4, X + 0.4, H, Z0)
	for s: float in [-1.0, 1.0]:
		k.sol_box(minf(s * X, s * (X + 0.4)), 0.0, Z0, maxf(s * X, s * (X + 0.4)), H, Z1)
	# its walls: tile to the height of a hand held up, plaster over it, a line of brass between
	var low := "cream" if coats else "tile.c"
	var door := [{"s": X, "w": 2.2, "y": 0.0, "h": 2.7, "nosill": true}]
	var mid := Vector2(0, (Z0 + Z1) * 0.5)
	for q: Array in [[Vector2(-X, Z0), Vector2(X, Z0), []], [Vector2(-X, Z1), Vector2(-X, Z0), []], [Vector2(X, Z0), Vector2(X, Z1), []]]:
		k.wall(low, q[0], q[1], 0.02, 0.0, 2.1, q[2], {"at": mid, "solid": false})
		k.wall("plas", q[0], q[1], 0.02, 2.1, H, q[2], {"at": mid, "solid": false})
		k.sweep("brass", PackedVector2Array([q[0], q[1]]), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.012, 0.0), Vector2(0.012, 0.03), Vector2(0.0, 0.03)]), 2.085, {"at": mid})
		k.sweep("blk", PackedVector2Array([q[0], q[1]]), Kit.prof_skirt(0.16, 0.03), 0.0, {"at": mid})
	k.wall("plas", Vector2(-X, Z1), Vector2(X, Z1), 0.02, 0.0, H, door, {"at": mid, "solid": false, "revkey": "ash"})
	for s: float in [-1.0, 1.0]:      # its two leaves, folded back against the reveal: they have not been shut since the frost
		k.push(Transform3D(Basis(Vector3.UP, -s * PI * 0.5), Vector3(s * 1.075, 0.0, -1.66)))      # (behind the door's steps, which are 1.1 m deep: before them it stood free)
		k.bx("brzb", -0.54, 0.02, -0.045, 0.54, 2.66, 0.0, 0.004)
		k.bx("brass", -0.42, 1.02, 0.0, -0.40, 1.42, 0.03, 0.004, "n")
		k.pop()
	_sign(k, z, "sign." + id, ["shirt", "home"] if coats else ["water", "privy"])
	var warm := Color(1.0, 0.79, 0.52)
	var tin := Parts.tin(k, 0.62, 0.24)
	k.shadeless(tin)      # (only one lamp of the two has a shadow: over that one the ceiling had a cold round hole, and over the other none)
	for x: float in [-1.6, 1.6]:
		k.put(tin, k.at(Vector3(x, H, -4.7)))
		z.call("omni", k.xf * Vector3(x, H - 0.86, -4.7), warm, 1.55, 6.4, {"att": 1.0, "fog": 0.5, "spec": 0.35, "shadow": x < 0.0, "cube": true, "size": 0.10, "far": 60.0, "nogi": true, "name": "Room" + id})
	z.call("omni", k.xf * Vector3(0.0, 2.35, -1.3), warm, 0.55, 3.2, {"att": 1.0, "fog": 0.3, "spec": 0.0, "far": 60.0, "nogi": true, "name": "Way" + id})
	if coats:
		_coats(k, z)
	else:
		_wash(k, z)


## over a door of the court, on the lintel: what is behind it
static func _sign(k: Kit, z: Node3D, key: String, words: Array) -> void:
	(z.get("mats") as Object).call("add", key, {"mat": Script_.eternian_plaque_mat(words, "h", "heir"), "gi": Color(0.2, 0.18, 0.12)})
	k.bx("brz", -0.66, 3.90, 0.0, 0.66, 4.30, 0.045, 0.01, "n")
	k.panel(key, Vector3(-0.60, 3.94, 0.047), Vector3(0.60, 3.94, 0.047), Vector3(0.60, 4.26, 0.047), Vector3(-0.60, 4.26, 0.047), Vector3.BACK)


## wet cloaks on two rails, a counter with a flap up, a board of brass checks of which a third are out; under the bench along the wall the
## shoes of those who were told that it is a wooden floor
static func _coats(k: Kit, z: Node3D) -> void:
	# the counter, a third of the way in; its flap stands open on the right
	k.sb("wood", -3.2, 0.0, -4.32, 1.55, 0.98, -3.86, 0.01, "bw")
	for j in 5:
		k.bx("brz", -3.05 + 0.92 * j, 0.14, -3.862, -2.25 + 0.92 * j, 0.86, -3.85, 0.0, "n")
	k.bx("blk", -3.2, 0.98, -4.42, 1.62, 1.03, -3.78, 0.012, "w")
	k.push(Transform3D(Basis(Vector3.BACK, 1.52), Vector3(1.62, 1.0, -4.10)))
	k.bx("wood", 0.0, -0.022, -0.30, 0.92, 0.022, 0.30, 0.006)
	k.pop()
	# what is on it: a book, a lamp, a tray of checks, a bell nobody has to ring
	k.put(Parts.desk_lamp(k), k.at(Vector3(-2.55, 1.03, -4.12), 0.2))
	k.push(Transform3D(Basis(Vector3.UP, 0.10), Vector3(-1.75, 1.03, -4.08)))
	k.bx("wood", -0.24, 0.0, -0.17, 0.24, 0.018, 0.17, 0.004, "b")
	for s: float in [-1.0, 1.0]:
		k.panel("page.d", Vector3(s * 0.115 - 0.110, 0.033, 0.155), Vector3(s * 0.115 + 0.110, 0.033, 0.155), Vector3(s * 0.115 + 0.110, 0.033, -0.155), Vector3(s * 0.115 - 0.110, 0.033, -0.155), Vector3.UP)
		k.bx("parch", s * 0.115 - 0.112, 0.018, -0.157, s * 0.115 + 0.112, 0.029, 0.157, 0.0, "b")
	k.pop()
	k.bx("brass", -0.72, 1.03, -4.22, -0.28, 1.042, -3.96, 0.0, "b")
	for s: float in [-1.0, 1.0]:
		k.bx("brass", -0.72, 1.03, -4.09 + s * 0.13 - 0.004, -0.28, 1.066, -4.09 + s * 0.13 + 0.004, 0.0, "b")
	for j in 16:
		k.prism("brass", Plan.ngon(12, 0.024, 0.0, Vector2(-0.66 + 0.10 * (j % 4) + 0.015 * sin(j * 3.1), -4.17 + 0.05 * int(j / 4.0) + 0.01 * cos(j * 2.0))), 1.043 + 0.0035 * (j % 3), 1.047 + 0.0035 * (j % 3), {})
	k.push(Transform3D(Basis.IDENTITY, Vector3(0.55, 1.03, -4.08)))
	k.lathe("wood", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.075, 0.0), Vector2(0.078, 0.014), Vector2(0.0, 0.016)]), 20)
	k.lathe("brass", PackedVector2Array([Vector2(0.055, 0.020), Vector2(0.058, 0.026), Vector2(0.050, 0.050), Vector2(0.026, 0.066), Vector2(0.008, 0.070), Vector2(0.007, 0.084), Vector2(0.0, 0.086)]), 20)
	k.pop()
	# two rails, one over the other's cloaks; and over them a shelf of bundles
	for q: Array in [[-5.96, 13], [-6.64, 15]]:      # (a good metre between them and the counter: somebody works there)
		var zz: float = q[0]
		k.tube("brass", PackedVector3Array([Vector3(-3.2, 2.06, zz), Vector3(2.35, 2.06, zz)]), 0.017, 8)
		for x: float in [-1.35, 0.5, 2.35]:
			k.tube("brass", PackedVector3Array([Vector3(x, 2.06, zz), Vector3(x, 3.2, zz)]), 0.012, 6)
		var g := RandomNumberGenerator.new()
		g.seed = 905 + int(q[1])
		var x := -2.95
		while x < 2.2:
			if g.randf() < 0.86:
				k.put(Parts.cape(k, ["felt", "velv", "pack.a", "felt", "blkc", "pack.b"][g.randi() % 6], g.randi() % 3), k.at(Vector3(x, 0.0, zz), g.randf_range(-0.22, 0.22)))
			x += g.randf_range(0.17, 0.27)
	k.sol_box(-3.2, 0.0, -6.9, 2.35, 2.0, -5.72)
	# the board of checks, on the right
	k.bx("wood", 3.165, 1.0, -6.5, 3.19, 2.0, -5.0, 0.004, "e")
	for i in 14:
		for j in 6:
			var p := Vector3(3.150, 1.90 - 0.155 * j, -6.42 + 0.103 * i)
			k.tube("brass", PackedVector3Array([p + Vector3(0.015, 0, 0), p + Vector3(-0.012, 0, 0), p + Vector3(-0.014, 0.010, 0)]), 0.0025, 4)
			if (i * 5 + j * 7 + i * j) % 3 != 0:
				k.put("check", Transform3D(Basis(Vector3.UP, -PI * 0.5), p + Vector3(-0.010, -0.085, 0)))
	# before the counter, on the left of the door: a bench over a grating, shoes under it, and the pipe that dries them. (On the right one goes round)
	for s: float in [-1.0]:
		k.sb("wood", minf(s * 1.45, s * 3.1), 0.40, -2.92, maxf(s * 1.45, s * 3.1), 0.45, -2.52, 0.008)
		for x: float in [1.60, 2.95]:
			k.bx("brz", s * x - 0.02, 0.0, -2.88, s * x + 0.02, 0.40, -2.56, 0.0, "tb")
		k.tube("brass", PackedVector3Array([Vector3(s * 1.5, 0.12, -2.50), Vector3(s * 3.1, 0.12, -2.50)]), 0.026, 8)
		for j in 4:
			for e: float in [-0.055, 0.055]:
				k.push(k.at(Vector3(s * (1.75 + 0.36 * j) + e, 0.0, -2.66), 0.10 * sin(j * 2.0 + e * 9.0)))
				k.bx("blkc" if (j + int(s)) % 3 != 0 else "felt", -0.040, 0.0, -0.13, 0.040, 0.035, 0.13, 0.012, "b")
				k.bx("blkc" if (j + int(s)) % 3 != 0 else "felt", -0.038, 0.030, -0.13, 0.038, 0.115, -0.02, 0.018, "b")
				k.pop()
	z.call("use", k.xf * Vector3(0.55, 1.1, -3.7), "Give up the cloak", func(_c: Dictionary) -> bool:
		(z.get("host") as Node).call("sound", "cloth", k_at(z, Vector3(0.55, 1.1, -4.1)), 0.3)
		(z.get("host") as Node).call("set_flag", "cloak")
		(z.get("host") as Node).call("give", "check")
		(z.get("host") as Node).call("toast", "Forty-one", "The attendant looked at the cloth and not at my face, and for a moment did not know on which of the two rails it belongs. The check is brass, and warm from the tray. Those with low numbers came yesterday.", 9.0)
		return true, {"sub": "It has been snowing since four", "reach": 2.4, "until": func() -> bool: return (z.get("host") as Node).call("has", "cloak")})


## (where a place of the cloakroom is in the zone: a use's own closure outlives the kit's pushed frame)
static func k_at(_z: Node3D, p: Vector3) -> Vector3:
	return side_frame(2) * p


## the frame of side j of the court: its face's middle, +z to the middle of the court
static func side_frame(j: int) -> Transform3D:
	var h := Plan.hexagon(34.0)
	var mid := (h[j] + h[(j + 1) % 6]) * 0.5
	var n := -mid.normalized()
	return Transform3D(Basis(Vector3.UP, atan2(n.x, n.y)), Vector3(mid.x, 0, mid.y))


## three doors, a long trough of celadon with four spouts that are never shut, and no glass over it: one is not asked to look at oneself
static func _wash(k: Kit, z: Node3D) -> void:
	const XS := -1.75      # the doors' wall
	k.wall("tile.c", Vector2(XS, -2.42), Vector2(XS, -7.0), 0.10, 0.0, 2.3, [{"s": 0.80, "w": 0.78, "y": 0.0, "h": 2.05, "nosill": true}, {"s": 2.29, "w": 0.78, "y": 0.0, "h": 2.05, "nosill": true}, {"s": 3.78, "w": 0.78, "y": 0.0, "h": 2.05, "nosill": true}],
		{"at": Vector2(3, -4.7), "back": true, "solid": false})
	k.bx("cel", XS - 0.12, 2.3, -7.0, XS + 0.02, 2.34, -2.42, 0.0, "ns")
	for j in 3:
		var c := -3.22 - 1.49 * j
		if j < 2:      # what stands between one and the next
			k.bx("tile.c", -3.2, 0.0, c - 0.745 - 0.04, XS - 0.10, 2.3, c - 0.745 + 0.04, 0.0, "bwe")
		# a bench of stone with a lid of wood; a cord
		k.sb("cel", -3.18, 0.0, c - 0.70, -2.66, 0.44, c + 0.70, 0.02, "bw")
		k.lathe_at("wood", Vector2(-2.90, c), PackedVector2Array([Vector2(0.0, 0.442), Vector2(0.20, 0.442), Vector2(0.205, 0.455), Vector2(0.18, 0.470), Vector2(0.0, 0.472)]), 20)
		k.tube("brass", PackedVector3Array([Vector3(-3.17, 2.2, c + 0.30), Vector3(-3.15, 1.10, c + 0.30)]), 0.004, 4)
		k.ball("cer", Vector3(-3.15, 1.07, c + 0.30), 0.030, 10)
		# its door: the first is shut and somebody is in it, the second ajar, the third wide
		var t: float = [0.0, 0.42, 1.75][j]
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 + t), Vector3(XS - 0.02, 0.0, c + 0.385)))
		k.bx("wood", 0.0, 0.14, -0.018, 0.77, 2.02, 0.018, 0.004)
		if j > 0:
			k.sol_box(0.0, 0.0, -0.03, 0.77, 2.02, 0.03)
		k.bx("brass", 0.68, 0.98, 0.018, 0.71, 1.12, 0.045, 0.003, "n")
		k.ball("glaze.w" if j > 0 else "verd", Vector3(0.695, 1.22, 0.022), 0.016, 8)
		k.pop()
		if j == 0:
			k.sol_box(XS - 0.12, 0.0, c - 0.39, XS, 2.05, c + 0.39)
	for q: Array in [[-2.42, -2.83], [-3.61, -4.32], [-5.10, -5.81], [-6.59, -7.0]]:
		k.sol_box(XS - 0.10, 0.0, q[1], XS, 2.3, q[0])
	for j in 2:
		var zz := -3.22 - 1.49 * j - 0.745
		k.sol_box(-3.2, 0.0, zz - 0.04, XS - 0.1, 2.3, zz + 0.04)
	# the trough
	const A := -1.0
	const B := 2.9
	k.sb("cel", A, 0.0, -6.98, B, 0.20, -6.50, 0.02, "bn")
	k.bx("cel", A, 0.20, -6.98, B, 0.74, -6.62, 0.02, "bn")
	for q: Array in [[A, -6.98, B, -6.90], [A, -6.42, B, -6.32], [A, -6.90, A + 0.10, -6.42], [B - 0.10, -6.90, B, -6.42]]:
		k.bx("cel", q[0], 0.70, q[1], q[2], 0.90, q[3], 0.018, "b" if float(q[2]) - float(q[0]) > 1.0 else "bns")
	k.quad("cel", Vector3(A, 0.70, -6.62), Vector3(B, 0.70, -6.62), Vector3(B, 0.70, -6.32), Vector3(A, 0.70, -6.32), Vector3.DOWN)
	k.flat("tile.c", Plan.rect(A + 0.09, -6.91, B - 0.09, -6.41), 0.72)
	k.sol_box(A, 0.0, -7.0, B, 0.90, -6.32)
	# (where it goes down. A lathe's outline runs from the outside in, or the thing looks at the floor and nobody sees it)
	k.lathe_at("brass", Vector2(0.945, -6.64), PackedVector2Array([Vector2(0.046, 0.7205), Vector2(0.040, 0.7240), Vector2(0.026, 0.7235), Vector2(0.024, 0.7205)]), 20)
	k.lathe_at("blk", Vector2(0.945, -6.64), PackedVector2Array([Vector2(0.025, 0.7208), Vector2(0.0, 0.7208)]), 20)
	var mouths := PackedVector3Array()
	var falls := PackedVector2Array()
	for i in 4:
		var x := A + 0.55 + 0.93 * i
		mouths.append(Vector3(x, 1.076, -6.813))
		falls.append(Vector2(x, -6.713))
		k.push(Transform3D(Basis.IDENTITY, Vector3(x, 1.18, -6.98)))      # a face the size of a hand; the water comes out from under it
		k.lathe_z("brz", Vector3(0, 0, -0.02), 0.085, 0.051, 24)
		k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.005, 0.03)))
		Parts.face(k, "brz", 0.055, 0.055, 12, 16)
		k.pop()
		k.tube("brz", PackedVector3Array([Vector3(0, -0.085, 0.0), Vector3(0, -0.085, 0.13), Vector3(0, -0.105, 0.17)]), 0.013, 8)
		k.pop()
	Parts.streams(z, k.xf, mouths, Vector3(0, -0.246, 0.492), 0.825, 0.0085)
	Parts.basin(z, k.xf, Rect2(A + 0.09, -6.91, B - A - 0.18, 0.50), 0.825, falls)
	# a shelf of folded cloths over it, a rail with two that are wet, a basket for the used; a drain
	k.bx("cel", A + 0.2, 1.62, -6.98, B - 0.2, 1.655, -6.76, 0.008, "n")
	for i in 5:
		for j in 3 + (i * 2) % 3:
			k.bx("musl", A + 0.42 + 0.68 * i, 1.656 + 0.028 * j, -6.95, A + 0.74 + 0.68 * i, 1.683 + 0.028 * j, -6.79, 0.010, "b" if j == 0 else "")
	# between the second spout and the third, where a glass would hang: a card in a frame, on the glass's two screws
	k.bx("brass", 0.785, 1.315, -7.0, 1.105, 1.535, -6.975, 0.004, "n")
	k.panel("page.y", Vector3(0.803, 1.333, -6.9735), Vector3(1.087, 1.333, -6.9735), Vector3(1.087, 1.517, -6.9735), Vector3(0.803, 1.517, -6.9735), Vector3.BACK)
	for s: float in [-1.0, 1.0]:
		k.ball("brz", Vector3(0.945 + s * 0.151, 1.425, -6.974), 0.0055, 8)
	k.tube("brass", PackedVector3Array([Vector3(3.10, 1.30, -5.9), Vector3(3.10, 1.30, -4.3)]), 0.011, 8)
	for zz: float in [-5.9, -4.3]:
		k.tube("brass", PackedVector3Array([Vector3(3.10, 1.30, zz), Vector3(3.2, 1.30, zz)]), 0.014, 8)
	for q: Array in [[-5.5, 0.42, 0.2], [-4.78, 0.34, 1.9]]:
		var rows: Array = []
		for s: Array in [[3.066, 1.30 - 0.52], [3.074, 1.30 - 0.25], [3.083, 1.30], [3.10, 1.314], [3.118, 1.30], [3.124, 1.30 - 0.22], [3.130, 1.30 - 0.44]]:
			var row := PackedVector3Array()
			for i in 13:
				var u := i / 12.0
				row.append(Vector3(float(s[0]) + 0.010 * sin(u * 13.0 + float(q[2])) * (1.30 - minf(float(s[1]), 1.30)) * 2.0, float(s[1]) + 0.012 * sin(u * 3.0 + float(q[2])), float(q[0]) + (u - 0.5) * float(q[1])))
			rows.append(row)
		k.sheet("musl", rows, false, 1.0, true)
	k.push(Transform3D(Basis.IDENTITY, Vector3(2.86, 0.0, -5.95)))
	k.lathe("reed.mat", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.17, 0.0), Vector2(0.22, 0.46), Vector2(0.225, 0.47), Vector2(0.21, 0.47), Vector2(0.165, 0.05), Vector2(0.0, 0.05)]), 20)
	for j in 4:
		k.ball("musl", Vector3(0.07 * cos(j * 2.0), 0.40 + 0.03 * j, 0.07 * sin(j * 2.0)), 0.105, 9, 0.6)
	k.sol_cyl(Vector3.ZERO, 0.22, 0.5)
	k.pop()
	Parts.drains(k, Vector2(-0.8, -6.0), Vector2(2.6, -6.0), 0.0)
	k.put(Parts.bench(k, 1.6, "cel", "cel"), k.at(Vector3(2.05, 0, -2.86)))
	z.call("use", side_frame(3) * Vector3(0.9, 1.0, -6.4), "Wash", func(_c: Dictionary) -> bool:
		(z.get("host") as Node).call("sound", "water", side_frame(3) * Vector3(0.9, 0.9, -6.6), 0.5)
		(z.get("host") as Node).call("toast", "Water, for the line", "Cold enough to hurt, and it does not stop. The Works has twice offered taps. The Rites answered that whoever must turn the water off has to think about it, and that the line has enough to think about. I used to show that minute to new clerks, as an example of wit.", 8.0)
		return true, {"sub": "Four spouts, and none of them has a tap", "reach": 2.2})


## a third of a side: one great lancet of alabaster in three orders, a line of gold round the outermost, its bronze. door: 0 none, 1 a shut one
## under it, 2 one that stands open, and light in it
static func _lancet(k: Kit, v: int, door: int) -> String:
	var nm := "lan_%d_%d" % [v, door]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var W := 5.6667
	var op := {"s": W, "w": 4.8, "y": 4.4, "h": 19.6, "head": "lancet", "n": 5, "rise": 7.0, "even": true, "shut": true, "fill": "alab.off" if v != 1 else "alab.cold", "fill_d": 2.1}
	var ops: Array = [op]
	if door == 1:
		ops.append({"s": W, "w": 2.2, "y": 0.0, "h": 2.7, "shut": true, "nosill": true, "fill": "brzb", "fill_d": 1.36, "metres": true})
	elif door == 2:
		ops.append({"s": W, "w": 2.2, "y": 0.0, "h": 2.7, "nosill": true})
	p.wall("pale", Vector2(-W, 0), Vector2(W, 0), WALL, 0.0, TOP, ops, {"at": Vector2(0, 40), "orders": 2, "od": 0.55, "os": 0.36, "revkey": "ash", "sillkey": "bas", "solid": false})
	p.fillet("gilt", op, 0.72, 0.0, 0.0, 0.11, 0.06)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, -1.96)))
	var o2 := op.duplicate()
	o2["s"] = 0.0
	Parts.tracery(p, "brz", o2, 4, 2.8, 0.10, 0.20)
	Parts.tracery(p, "brz", o2, 8, 1.4, 0.035, 0.07)
	p.pop()
	p.bx("bas", -W, 0.0, 0.0, -1.86 if door else W, 1.0, 0.30, 0.03, "bnw" if door else "bnew")      # (up to the door's own steps, and with an end)
	p.sol_box(-W, 0.0, -0.1, -1.86 if door else W, 1.0, 0.30)
	if door:
		p.bx("bas", 1.86, 0.0, 0.0, W, 1.0, 0.30, 0.03, "bne")
		p.sol_box(1.86, 0.0, -0.1, W, 1.0, 0.30)
		if door == 1:
			for s: float in [-1.0, 1.0]:
				p.push(Transform3D(Basis.IDENTITY, Vector3(s * 1.1, 0, -1.32)))      # (inside the last order: a leaf hung before it leaves a gap all round)
				Parts.leaf(p, 1.09, 2.7, "brzb", s > 0.0)
				p.pop()
		p.bx("pale", -2.05, 3.44, 0.0, 2.05, 3.84, 0.5, 0.03, "n")
		if door == 2:      # (a lamp over the two one may go in at, and over no other: a lit door is a promise)
			p.bx("g.lamp", -0.5, 3.34, 0.12, 0.5, 3.44, 0.36, 0.0)
	return nm


static func _shaft(k: Kit) -> String:
	if k.has_part("shaft"):
		return "shaft"
	var p := k.part("shaft", 0.0)
	p.prism("bas", Kit.cruci(0.95, 1.25, 3, 0.20), 0.0, 2.2, {})
	p.prism("pale", Kit.cruci(0.78, 1.02, 3, 0.18), 2.2, 25.6, {"top": false})
	for j in 3:
		p.prism("pale", Kit.cruci(0.78 + 0.16 * (j + 1), 1.02 + 0.16 * (j + 1), 3, 0.18), 24.0 + 0.6 * j, 24.6 + 0.6 * j, {"bot": true})
	p.prism("gilt", Kit.cruci(0.80, 1.04, 3, 0.18), 2.2, 2.3, {"bot": true})
	for j in 4:      # (as stepped as it is drawn: a box round it stopped one a hand before the stone, and beside it one stood in it)
		p.sol_box(-0.95 + 0.20 * j, 0.0, -0.65 - 0.20 * j, 0.95 - 0.20 * j, 8.0, 0.65 + 0.20 * j)
	return "shaft"


## the hall's door: a frontispiece three metres out from the wall, the round window of the hall over it, the State's cloth
static func _portal(k: Kit, z: Node3D) -> void:
	var zf := -26.4
	var W := 6.4
	k.wall("pale", Vector2(-W, zf), Vector2(W, zf), 3.04, 0.0, TOP + 3.6, [{"s": W, "w": 5.0, "y": 0.0, "h": 10.5, "head": "arc", "n": 6, "rise": 2.6, "nosill": true}, {"s": W, "w": 6.0, "y": 14.6, "h": 6.0, "head": "round", "n": 16, "shut": true, "fill": "alab.cold", "fill_d": 2.6}],
		{"at": Vector2(0, 20), "orders": 3, "od": 0.5, "os": 0.32, "revkey": "pale", "sillkey": "blk"})
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, zf - 2.4)))
	Parts.tracery(k, "brz", {"s": 0.0, "w": 6.0, "y": 14.6, "h": 6.0, "head": "round", "n": 16}, 7, 0.86, 0.09, 0.14)
	k.pop()
	k.flat("blk", Plan.rect(-2.6, -29.44, 2.6, zf + 0.02), 0.004)      # (the hall's own sill goes on from there)
	for s: float in [-1.0, 1.0]:
		k.quad("pale", Vector3(s * W, 0, zf), Vector3(s * W, 0, -29.5), Vector3(s * W, TOP + 3.6, -29.5), Vector3(s * W, TOP + 3.6, zf), Vector3(s, 0, 0))
		k.sol_prism(PackedVector2Array([Vector2(s * 3.46, zf), Vector2(s * W, zf), Vector2(s * W, -29.6), Vector2(s * 2.5, -29.6), Vector2(s * 2.5, zf - 1.5)]), 0.0, 11.0)
		k.put(_shaft(k), Transform3D(Basis.IDENTITY, Vector3(s * (W - 0.2), 0, zf - 0.4)))
		k.sb("bas", minf(s * 3.4, s * 5.4), 0.0, zf - 0.1, maxf(s * 3.4, s * 5.4), 1.0, zf + 0.7, 0.03, "bn")
		k.push(Transform3D(Basis.IDENTITY, Vector3(s * 9.2, 24.6, -28.2)))
		Parts.banner(k, 2.4, 15.5)
		k.bx("brz", -1.4, 0.0, -0.09, 1.4, 0.15, 0.09, 0.02)
		k.pop()
		z.call("figure", "res://data/statues/eternian/et_statue_tablet_titanium.glb", Vector3(s * 4.4, 1.0, zf + 0.25), 0.0, 5.2, {"body": "brzb"})
	# its head: three steps and a gilt eye that is shut
	k.prism("pale", Kit.cruci(W + 0.5, 2.0, 2, 0.4, Vector2(0, zf - 1.6)), TOP + 3.6, TOP + 4.5, {"bot": true})
	k.prism("pale", Kit.cruci(W - 1.4, 1.6, 2, 0.4, Vector2(0, zf - 1.6)), TOP + 4.5, TOP + 6.0)
	k.prism("gilt", Kit.cruci(W - 1.3, 1.7, 2, 0.4, Vector2(0, zf - 1.6)), TOP + 4.5, TOP + 4.62, {"bot": true})
	const KS := preload("res://krator/kscript_plaques.gd")
	(z.get("mats") as Object).call("add", "sign.gate", {"mat": KS.eternian_plaque_mat(["word", "gate", "open"], "h", "heir"), "gi": Color(0.2, 0.18, 0.12)})
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 12.15, zf)))
	k.bx("brz", -1.75, -0.05, 0.0, 1.75, 1.05, 0.10, 0.02, "n")
	k.panel("sign.gate", Vector3(-1.6, 0.05, 0.105), Vector3(1.6, 0.05, 0.105), Vector3(1.6, 0.95, 0.105), Vector3(-1.6, 0.95, 0.105), Vector3.BACK)
	k.pop()


## black water to the brim, and the first of the dead standing in it with both hands raised
static func _pool(k: Kit, z: Node3D) -> void:
	k.band("bas", Plan.hexagon(10.1), Plan.hexagon(9.0), 0.42)
	k.prism("bas", Plan.hexagon(10.1), 0.0, 0.42, {"top": false})
	k.prism("bas", Plan.hexagon(10.5), 0.0, 0.14)
	var inner := Plan.hexagon(9.0)
	for j in 6:
		var a := inner[j]
		var b := inner[(j + 1) % 6]
		var n := -((a + b) * 0.5).normalized()
		k.quad("blk", Vector3(a.x, -0.2, a.y), Vector3(b.x, -0.2, b.y), Vector3(b.x, 0.42, b.y), Vector3(a.x, 0.42, a.y), Vector3(n.x, 0, n.y))
	k.band("gilt", Plan.hexagon(9.06), Plan.hexagon(9.0), 0.423)
	k.flat("blk", Plan.hexagon(9.1), 0.03)
	k.flat("water", Plan.hexagon(9.0), 0.385)
	k.sol_hull(_drum(10.1, 0.42))
	k.sol_cyl(Vector3.ZERO, 4.2, 6.0)
	for q: Array in [[4.1, 0.0, 0.75, "bas"], [3.75, 0.75, 1.9, "blk"]]:
		k.prism(q[3], Kit.cruci(q[0], q[0], 3, 0.36), q[1], q[2])
	k.prism("gilt", Kit.cruci(3.78, 3.78, 3, 0.36), 1.72, 1.82, {"bot": true})
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 1.9, 0)))
	Colossus.orans(k, 14.2)
	k.pop()


static func _drum(r: float, h: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	for p: Vector2 in Plan.hexagon(r):
		out.append(Vector3(p.x, 0, p.y))
		out.append(Vector3(p.x, h, p.y))
	return out


# ------------------------------------------------------------------ the forecourt, and what is behind one in the mist
static func _fore(k: Kit, z: Node3D) -> void:
	# the platform before the gate, three steps the width of it
	k.flat("f.fore", Plan.rect(-34.0, ZF, 34.0, ZP), 0.0)
	for i in 3:
		var y := -0.1667 * i
		var d := 0.42 * i
		k.quad("bas", Vector3(-34.0 - d, y - 0.1667, ZP + d), Vector3(34.0 + d, y - 0.1667, ZP + d), Vector3(34.0 + d, y, ZP + d), Vector3(-34.0 - d, y, ZP + d), Vector3.BACK)
		if i < 2:
			k.flat("bas", Plan.rect(-34.0 - d - 0.42, ZP + d, 34.0 + d + 0.42, ZP + d + 0.42), y - 0.1667)
		for s: float in [-1.0, 1.0]:
			k.quad("bas", Vector3(s * (34.0 + d), y - 0.1667, ZP + d), Vector3(s * (34.0 + d), y - 0.1667, ZF), Vector3(s * (34.0 + d), y, ZF), Vector3(s * (34.0 + d), y, ZP + d), Vector3(s, 0, 0))
			if i < 2:
				k.flat("bas", Plan.rect(minf(s * (34.0 + d), s * (34.42 + d)), ZF, maxf(s * (34.0 + d), s * (34.42 + d)), ZP + d), y - 0.1667)
	k.sol_box(-34.0, -1.2, ZF - 0.6, 34.0, 0.0, ZP)
	for s: float in [-1.0, 1.0]:      # (the steps go round to both sides, and so does the slope one walks up them on)
		k.sol_hull(PackedVector3Array([Vector3(s * 34.0, 0, ZF - 0.6), Vector3(s * 34.0, 0, ZP), Vector3(s * 35.5, FORE, ZF - 0.6), Vector3(s * 35.5, FORE, ZP), Vector3(s * 34.0, FORE, ZP + 1.5),
			Vector3(s * 34.0, -1.2, ZF - 0.6), Vector3(s * 34.0, -1.2, ZP + 1.5), Vector3(s * 35.5, -1.2, ZF - 0.6), Vector3(s * 35.5, -1.2, ZP)]))
	k.sol_hull(PackedVector3Array([Vector3(-34, 0, ZP), Vector3(34, 0, ZP), Vector3(-34, FORE, ZP + 1.5), Vector3(34, FORE, ZP + 1.5), Vector3(-34, -1.2, ZP), Vector3(34, -1.2, ZP), Vector3(-34, -1.2, ZP + 1.5), Vector3(34, -1.2, ZP + 1.5)]))
	k.flat("f.fore", Plan.rect(-150.0, ZF - 0.2, 150.0, 330.0), FORE)
	k.sol_box(-62.0, FORE - 1.0, ZF - 1.0, 62.0, FORE, 123.0)
	# the Heirs' way: white stone down the middle that nobody walks on; it has been worn by no one (its other half: _way)
	k.flat("f.way", Plan.rect(-2.2, ZP + 0.84, 2.2, 330.0), FORE + 0.006)
	for s: float in [-1.0, 1.0]:
		k.bx("bas", s * 2.35 - 0.15, FORE, ZP + 0.85, s * 2.35 + 0.15, FORE + 0.10, 330.0, 0.0, "bns")
		for i in 9:
			var zz := 60.0 + 15.0 * i
			k.put(_mast(k), Transform3D(Basis.IDENTITY, Vector3(s * 11.0, FORE, zz)))
			if zz < 128.0:
				k.sol_prism(Kit.cruci(0.85, 0.85, 3, 0.16, Vector2(s * 11.0, zz)), FORE, 6.0)
		for i in 5:
			k.put(Parts.bench(k, 3.0, "bas", "blk"), k.at(Vector3(s * 16.5, FORE, 67.5 + 15.0 * i), s * PI * -0.5))
	_parapet(k)
	# where the water goes: along both sides of the white way, and along the foot of the steps
	for s: float in [-1.0, 1.0]:
		Parts.drains(k, Vector2(s * 3.05, ZP + 2.0), Vector2(s * 3.05, 120.0), FORE)
		Parts.drains(k, Vector2(s * 3.05, ZP + 1.72), Vector2(s * 35.0, ZP + 1.72), FORE)
	# and between the benches, for those who have been here before and brought a mat: four round a brazier
	var mt := k.part("matt", 90.0)
	mt.bx("reed.mat", -0.46, 0.0, -0.40, 0.46, 0.014, 0.40, 0.0, "b")
	for s: float in [-1.0, 1.0]:
		mt.bx("felt", minf(s * 0.43, s * 0.47), 0.002, -0.40, maxf(s * 0.43, s * 0.47), 0.019, 0.40, 0.0, "b")
	mt.push(Transform3D(Basis(Vector3.UP, 0.06), Vector3(0.02, 0.014, -0.03)))
	mt.bx("dam", -0.27, 0.0, -0.25, 0.27, 0.040, 0.25, 0.018, "b")
	mt.pop()
	for q: Array in MATS:
		var c := Vector3(q[0], FORE, q[1])
		for j in 4:
			var a := float(q[2]) + TAU * (j + 0.5) / 4.0
			k.put("matt", k.at(c + Vector3(sin(a), 0, cos(a)) * 1.02, a + PI))
		z.call("prop", "et_common_tea_brazier", c, float(q[2]))
		z.call("omni", c + Vector3(0, 0.95, 0), Color(1.0, 0.72, 0.42), 0.55, 4.6, {"att": 1.1, "fog": 0.8, "spec": 0.0, "far": 90.0})


## the Heirs' way from the forecourt's steps to the hall's door: up the steps, under the lamps, into the water before the giant, out of
## it behind him, and at the door drawn in to a strip a hand's breadth wider than one pair of shoulders
static func _way(k: Kit) -> void:
	const E := 0.005
	for i in 3:
		var y := -0.1667 * i
		var d := 0.42 * i
		k.quad("f.way", Vector3(-2.2, y - 0.1667, ZP + d + E), Vector3(2.2, y - 0.1667, ZP + d + E), Vector3(2.2, y + E, ZP + d + E), Vector3(-2.2, y + E, ZP + d + E), Vector3.BACK)
		if i < 2:
			k.flat("f.way", Plan.rect(-2.2, ZP + d, 2.2, ZP + d + 0.42 + E), y - 0.1667 + E)
	k.flat("f.way", Plan.rect(-2.2, ZI, 2.2, ZP + E), E)
	const T := 0.8660254
	var st := 10.5 * T               # the pool's step, its kerb, its water: the flats of the hexagons
	var kb := 10.1 * T
	var wa := 9.0 * T
	k.flat("f.way", Plan.rect(-2.2, st, 2.2, ZI), E)
	k.flat("f.way", Plan.rect(-2.2, -st, 2.2, -21.6), E)
	for s: float in [-1.0, 1.0]:
		var n := Vector3(0, 0, s)
		k.quad("f.way", Vector3(-2.2, 0.0, s * (st + E)), Vector3(2.2, 0.0, s * (st + E)), Vector3(2.2, 0.14 + E, s * (st + E)), Vector3(-2.2, 0.14 + E, s * (st + E)), n)
		k.flat("f.way", Plan.rect(-2.2, s * kb, 2.2, s * (st + E)), 0.14 + E)
		k.quad("f.way", Vector3(-2.2, 0.14, s * (kb + E)), Vector3(2.2, 0.14, s * (kb + E)), Vector3(2.2, 0.42 + E, s * (kb + E)), Vector3(-2.2, 0.42 + E, s * (kb + E)), n)
		k.flat("f.way", Plan.rect(-2.2, s * wa, 2.2, s * (kb + E)), 0.42 + E)
	var z0 := -21.6
	for q: Array in [[1.76, -23.0], [1.32, -24.4], [0.88, -29.6]]:
		k.flat("f.way", Plan.rect(-float(q[0]), z0, q[0], q[1]), 0.004 + E)
		z0 = q[1]
	# its edge: a line of brass, laid flush
	for s: float in [-1.0, 1.0]:
		for q: Array in [[2.2, ZP, st], [2.2, -st, -21.6], [1.76, -21.6, -23.0], [1.32, -23.0, -24.4], [0.88, -24.4, -29.6]]:
			k.flat("brass", Plan.rect(s * float(q[0]), q[1], s * (float(q[0]) + 0.05), q[2]), 0.004 + E * 0.6)


## what a State does with a wood: two groves of five by seven, clipped to boxes, each tree in a bed of moss whose kerb is a bench. They
## are in leaf at midwinter; they are not asked
static func _groves(k: Kit, z: Node3D) -> void:
	var bed := k.part("treebed", 0.0)
	var o := Plan.rect(-1.5, -1.5, 1.5, 1.5)
	var i0 := Plan.rect(-1.08, -1.08, 1.08, 1.08)
	bed.prism("bas", Plan.rect(-1.38, -1.38, 1.38, 1.38), 0.0, 0.10, {"top": false})
	bed.prism("bas", o, 0.10, 0.44, {"bot": true, "top": false})
	bed.band("bas", o, i0, 0.44)
	for j in 4:
		var a := i0[j]
		var b := i0[(j + 1) % 4]
		var n := -(a + b) * 0.5
		bed.quad("bas", Vector3(a.x, 0.3, a.y), Vector3(b.x, 0.3, b.y), Vector3(b.x, 0.44, b.y), Vector3(a.x, 0.44, a.y), Vector3(n.x, 0, n.y).normalized())
	bed.flat("moss.w", Plan.rect(-1.1, -1.1, 1.1, 1.1), 0.37)
	bed.sol_box(-1.5, 0.0, -1.5, 1.5, 0.44, 1.5)
	for v in 3:
		_clipped(k, v)
	for s: float in [-1.0, 1.0]:
		for i in 5:
			for j in 7:
				var c := Vector3(s * (23.0 + 7.5 * i), FORE, 63.5 + 7.5 * j)
				k.put("treebed", Transform3D(Basis.IDENTITY, c))
				if s < 0.0 and Vector2i(i, j) == STUMP:
					_stump(k, z, c + Vector3(0, 0.37, 0))
					continue
				var v: int = [0, 2, 0, 1, 0, 2, 1][(i * 3 + j * 5 + (2 if s > 0.0 else 0)) % 7]
				var t := k.at(c + Vector3(0, 0.36, 0), PI * 0.5 * ((i * 3 + j) % 4) + 0.05 * sin(i * 2.1 + j * 3.7))
				k.put("clipped_%d" % v, t)
				k.put("clipped_%d_fur" % v, t)
		# a lamp in the moss under one tree in three, and what it does to the leaves over it
		for q: Vector2i in [Vector2i(0, 1), Vector2i(0, 4), Vector2i(2, 0), Vector2i(1, 6), Vector2i(3, 3), Vector2i(4, 5)]:
			var c := Vector3(s * (23.0 + 7.5 * q.x), FORE + 0.37, 63.5 + 7.5 * q.y)
			k.prism("brz", Plan.hexagon(0.17, 0.0, Vector2(c.x + 0.7, c.z + 0.7)), c.y, c.y + 0.16, {})
			k.prism("g.lamp", Plan.hexagon(0.12, 0.0, Vector2(c.x + 0.7, c.z + 0.7)), c.y + 0.16, c.y + 0.19, {})
			z.call("omni", c + Vector3(0.7, 0.75, 0.7), Color(1.0, 0.78, 0.48), 0.85, 6.5, {"att": 1.1, "fog": 0.8, "spec": 0.0, "far": 110.0})


## an evergreen on a clean stem, its head cut to a box by somebody with shears and a good eye: three sizes, and none of them quite square.
## The body is what one sees of it from the road; the leaf on it (`_fur`, near to) stands a hand off the cut, and breaks its edges
static func _clipped(k: Kit, v: int) -> void:
	var H: float = [1.42, 1.16, 1.66][v]           # half as wide as it is
	var Y0: float = [2.62, 2.34, 2.86][v]
	var Y1: float = [5.05, 4.18, 5.86][v]
	const RD := 0.30                                # how round its edges are
	var p := k.part("clipped_%d" % v, 0.0)
	var g := RandomNumberGenerator.new()
	g.seed = 4417 + v * 97
	var lean := Vector3(g.randf_range(-0.10, 0.10), 0, g.randf_range(-0.10, 0.10))
	p.tube("bark", Kit.bend(PackedVector3Array([Vector3(0, -0.05, 0), Vector3(0, Y0 * 0.57, 0) + lean, Vector3(0, Y0 + 0.8, 0) + lean * 0.4]), 0.5, 3), 0.088 * H, 9)
	for j in 6:
		var a := TAU * j / 6.0 + g.randf_range(-0.3, 0.3)
		var st := Vector3(0, Y0 - 0.66 + 0.12 * j, 0) + lean * 0.8
		p.tube("bark", PackedVector3Array([st, st + Vector3(cos(a) * 0.30 * H, 0.34, sin(a) * 0.30 * H), st + Vector3(cos(a) * 0.72 * H, 0.90, sin(a) * 0.72 * H)]), [0.044 * H, 0.035 * H, 0.020 * H], 5)
	p.panel("shade.tree", Vector3(-2.3 * H, -0.346, 2.3 * H), Vector3(2.3 * H, -0.346, 2.3 * H), Vector3(2.3 * H, -0.346, -2.3 * H), Vector3(-2.3 * H, -0.346, -2.3 * H), Vector3.UP)
	var n := FastNoiseLite.new()
	n.seed = 311 + v * 17
	n.frequency = 0.62
	var mid := Vector3(0, (Y0 + Y1) * 0.5, 0)
	var half := Vector3(H, (Y1 - Y0) * 0.5, H)
	# from a place on the plain box to the same on the tree: its edges worn round, its faces bent; and which way it looks there
	var on := func(q: Vector3) -> Array:
		var c := q.clamp(-half + Vector3.ONE * RD, half - Vector3.ONE * RD)
		var d := (q - c).normalized()
		var at := c + d * RD
		return [mid + at + d * (n.get_noise_3dv(at) * 0.13 + n.get_noise_3dv(at * 3.3 + Vector3(9, 0, 4)) * 0.075), d]
	var rows: Array = []
	var ring := func(y: float, r: float) -> PackedVector3Array:      # (forty places round a square)
		var row := PackedVector3Array()
		for i in 41:
			var u := float(i % 40) / 10.0
			var e := (u - floorf(u)) * 2.0 - 1.0
			var q: Vector2 = [Vector2(e, -1), Vector2(1, e), Vector2(-e, 1), Vector2(-1, -e)][int(u)]
			row.append(on.call(Vector3(q.x * r, y, q.y * r))[0])
		return row
	for q: Array in [[-1.0, 0.03], [-1.0, 0.35], [-1.0, 0.70], [-1.0, 0.90], [-1.0, 1.0], [-0.90, 1.0], [-0.68, 1.0], [-0.40, 1.0], [-0.13, 1.0], [0.13, 1.0], [0.40, 1.0], [0.68, 1.0], [0.90, 1.0], [1.0, 1.0], [1.0, 0.90], [1.0, 0.70], [1.0, 0.35], [1.0, 0.03]]:
		rows.append(ring.call(half.y * float(q[0]), H * float(q[1])))
	p.sheet("holm", rows, true, -1.0)
	p.sol_cyl(Vector3(0, 0, 0), 0.2, 2.2)
	# its leaf: `far` of it always there, for the outline; the rest from seventy metres on
	var f := k.part("clipped_%d_fur" % v, 72.0)
	k.shadeless("clipped_%d_fur" % v)
	var side := 4.0 * 2.0 * H * 2.0 * half.y
	var top := 4.0 * H * H
	var area := side + 1.6 * top
	for j in int(area * 21.0) + int(area * 4.0):
		var far := j >= int(area * 21.0)
		var w := g.randf() * area
		var q := Vector3(g.randf_range(-H, H), 0, g.randf_range(-H, H))
		if w < side:
			var s := 1.0 if g.randf() < 0.5 else -1.0
			q = Vector3(s * H, g.randf_range(-half.y, half.y), q.z) if g.randf() < 0.5 else Vector3(q.x, g.randf_range(-half.y, half.y), s * H)
		else:
			q.y = half.y if w < side + top else -half.y
		var o: Array = on.call(q)
		var nn: Vector3 = o[1]
		var d := (nn * g.randf_range(0.35, 1.0) + Vector3(g.randf_range(-0.6, 0.6), g.randf_range(-0.25, 0.65), g.randf_range(-0.6, 0.6))).normalized()
		var l := g.randf_range(0.15, 0.25) if not far else g.randf_range(0.24, 0.34)
		Parts.card(p if far else f, "l.holm", (o[0] as Vector3) - nn * 0.03, d, Vector3(cos(j * 2.4), 0.25, sin(j * 2.4)), l, l * 0.86, (nn + Vector3.UP * 0.35).normalized())


## the one bed of seventy that has no tree in it
const STUMP := Vector2i(1, 2)
static func _stump(k: Kit, z: Node3D, c: Vector3) -> void:
	k.push(Transform3D(Basis(Vector3.UP, 0.4), c))
	var rows: Array = []
	for q: Array in [[-0.06, 0.200, 0.26], [0.04, 0.165, 0.16], [0.16, 0.140, 0.07], [0.30, 0.134, 0.03], [0.335, 0.130, 0.02]]:
		var row := PackedVector3Array()
		for i in 25:
			var a := TAU * (i % 24) / 24.0
			row.append(Vector3(cos(a), 0, sin(a)) * float(q[1]) * (1.0 + float(q[2]) * sin(a * 5.0 + 0.8)) + Vector3(0, float(q[0]), 0))
		rows.append(row)
	k.sheet("bark", rows, true, -1.0)
	k.prism("wood.cut", Plan.ngon(24, 0.129), 0.30, 0.337, {})
	for j in 5:      # what it tried to do about it
		var a := 0.9 + 1.31 * j
		var b := Vector3(cos(a) * 0.14, 0.22 + 0.03 * (j % 3), sin(a) * 0.14)
		var e := b + Vector3(cos(a) * 0.09, 0.20 + 0.05 * (j % 2), sin(a) * 0.09)
		k.tube("bark", PackedVector3Array([b, b.lerp(e, 0.5) + Vector3(cos(a), 0, sin(a)) * 0.02, e]), [0.006, 0.005, 0.003], 4)
		for i in 5:
			var u := 0.35 + 0.16 * i
			Parts.card(k, "l.holm", b.lerp(e, u), Vector3(cos(a + i * 2.4), 0.5, sin(a + i * 2.4)), Vector3(-sin(a + i * 2.4), 0.2, cos(a + i * 2.4)), 0.11, 0.10, Vector3.UP)
	k.sol_cyl(Vector3.ZERO, 0.16, 0.34)
	k.pop()
	z.call("use", c + Vector3(0, 0.3, 0), "Look at the stump", func(_c: Dictionary) -> bool:
		(z.get("host") as Node).call("toast", "One of seventy", "It turned yellow one autumn. The other sixty-nine are in leaf at midwinter, and nobody asked them either. The gardeners' return to my office still says seventy, with one “resting”. There are shoots. Somebody has seen them and has not reported it, and now there are two of us.", 9.0)
		return true, {"sub": "The cut is clean, and not old", "reach": 2.6})


## a booth of the forecourt, its counter along x and those who come to it at +z: a step, a counter, four posts, a small stepped roof, two lamps
static func _booth(k: Kit, z0 := -0.45, z1 := 0.45) -> void:
	k.sb("bas", -1.9, 0.0, -1.3, 1.9, 0.12, 1.3, 0.02, "b")
	k.sb("wood", -1.35, 0.12, z0, 1.35, 0.98, z1, 0.02, "bt")
	for x: float in [-0.9, 0.0, 0.9]:
		k.bx("brz", x - 0.36, 0.24, z1, x + 0.36, 0.86, z1 + 0.012, 0.0, "n")
	k.bx("blk", -1.5, 0.98, z0 - 0.15, 1.5, 1.04, z1 + 0.15, 0.015)
	for x: float in [-1.6, 1.6]:
		for d: float in [-1.0, 1.0]:
			k.bx("brz", x - 0.05, 0.12, d - 0.05, x + 0.05, 2.62, d + 0.05, 0.0, "tb")
			k.sol_box(x - 0.08, 0.0, d - 0.08, x + 0.08, 2.6, d + 0.08)
	k.bx("brz", -1.72, 2.62, -1.12, 1.72, 2.74, 1.12, 0.02)
	k.taper("verd", Plan.rect(-2.05, -1.45, 2.05, 1.45), 2.74, Plan.rect(-1.35, -0.75, 1.35, 0.75), 3.12, {"bot": true, "top": true})
	k.bx("brz", -1.05, 3.12, -0.50, 1.05, 3.34, 0.50, 0.0, "b")
	k.taper("verd", Plan.rect(-1.35, -0.78, 1.35, 0.78), 3.34, Plan.rect(-0.55, -0.12, 0.55, 0.12), 3.74, {"bot": true, "top": true})
	k.put(Parts.pendant(k, 0.55, 0.17, "g.warm"), k.at(Vector3(-0.75, 2.62, 0.0)))
	k.put(Parts.pendant(k, 0.55, 0.17, "g.warm"), k.at(Vector3(0.95, 2.62, 0.0)))


## a word over the counter, on a board hung from the roof's beam
static func _word(k: Kit, z: Node3D, key: String, words: Array) -> void:
	(z.get("mats") as Object).call("add", key, {"mat": Script_.eternian_plaque_mat(words, "h", "heir"), "gi": Color(0.2, 0.18, 0.12)})
	k.bx("brz", -0.56, 2.20, 1.08, 0.56, 2.58, 1.115, 0.008)
	k.panel(key, Vector3(-0.52, 2.23, 1.117), Vector3(0.52, 2.23, 1.117), Vector3(0.52, 2.55, 1.117), Vector3(-0.52, 2.55, 1.117), Vector3.BACK)
	for x: float in [-0.48, 0.48]:
		k.bx("brz", x - 0.012, 2.58, 1.09, x + 0.012, 2.64, 1.105, 0.0, "tb")


static func _cup(k: Kit) -> String:
	if k.has_part("teacup"):
		return "teacup"
	k.part("teacup", 40.0).lathe("cer", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.026, 0.0), Vector2(0.030, 0.012), Vector2(0.046, 0.05), Vector2(0.049, 0.075), Vector2(0.045, 0.075), Vector2(0.036, 0.03), Vector2(0.0, 0.02)]), 10)
	return "teacup"


## tea for whoever waits: an urn that is never let go out, nobody behind it
static func _tea(k: Kit, z: Node3D) -> void:
	var c := Vector3(-15.6, FORE, 59.2)
	k.push(k.at(c, PI * 0.5))
	_booth(k)
	_word(k, z, "sign.tea", ["cup", "water"])
	for j in 11:
		k.put(_cup(k), k.at(Vector3(0.42 + 0.115 * (j % 5) + 0.02 * sin(j * 4.0), 1.04, 0.28 - 0.13 * int(j / 5.0) + 0.02 * cos(j * 3.0)), j * 1.3))
	z.call("prop", "et_common_tea_brazier", k.xf * Vector3(-0.55, 1.04, 0.0), k.xf.basis.get_euler().y)
	z.call("omni", k.xf * Vector3(0.1, 1.95, 0.0), Color(1.0, 0.76, 0.46), 1.5, 9.0, {"att": 1.1, "fog": 1.4, "spec": 0.28, "far": 130.0})
	k.pop()
	z.call("use", c + Vector3(0.8, 1.1, 0.0), "Take a cup of tea", func(_c: Dictionary) -> bool:
		(z.get("host") as Node).call("sound", "water", c + Vector3(0, 1.2, 0), 0.25)
		(z.get("host") as Node).call("toast", "Tea, for the line", "Smoked over larch, and too hot to hold. In my second year the Revenue wanted a charge on it, the smallest coin there is. The Rites refused: whoever has paid for a cup has bought something, and may begin to feel owed a chair. It is the one thing on these steps that nobody has to ask for. People thank the urn.", 7.0)
		return true, {"sub": "The urn has not been let go out since the gate was hung", "reach": 2.6})


## and bread: what the clerks' refectory did not eat at its first sitting, in steamers, a board of flat ones beside them
static func _bread(k: Kit, z: Node3D) -> void:
	var c := Vector3(-15.6, FORE, 78.7)
	k.push(k.at(c, PI * 0.5))
	_booth(k)
	_word(k, z, "sign.bread", ["bread", "grain"])      # ("eat" is a fork and a knife, and from ten steps off that is two letters)
	var st := k.part("steamer", 50.0)
	st.lathe("reed.mat", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.205, 0.0), Vector2(0.210, 0.012), Vector2(0.210, 0.098), Vector2(0.204, 0.104), Vector2(0.186, 0.104), Vector2(0.186, 0.05), Vector2(0.0, 0.05)]), 22)
	for y: float in [0.016, 0.080]:
		st.lathe("wood", PackedVector2Array([Vector2(0.209, y), Vector2(0.215, y + 0.002), Vector2(0.215, y + 0.014), Vector2(0.209, y + 0.016)]), 22)
	var bun := k.part("bun", 26.0)
	bun.lathe("dough", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.040, 0.0), Vector2(0.050, 0.014), Vector2(0.047, 0.036), Vector2(0.032, 0.053), Vector2(0.012, 0.060), Vector2(0.0, 0.058)]), 14)
	var loaf := k.part("loaf", 40.0)
	loaf.lathe("crust", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.120, 0.0), Vector2(0.136, 0.010), Vector2(0.134, 0.028), Vector2(0.112, 0.046), Vector2(0.056, 0.058), Vector2(0.0, 0.060)]), 20)
	for q: Array in [[-0.98, -0.08, 4, true], [-0.50, -0.12, 3, true], [-0.72, 0.30, 1, false]]:      # two towers of them, and one that is open
		for j in int(q[2]):
			k.put("steamer", k.at(Vector3(float(q[0]) + 0.006 * sin(j * 3.0), 1.04 + 0.105 * j, float(q[1]) + 0.006 * cos(j * 2.0)), j * 0.7))
		var y := 1.04 + 0.105 * int(q[2])
		if q[3]:
			k.push(Transform3D(Basis.IDENTITY, Vector3(q[0], y, q[1])))
			k.lathe("reed.mat", PackedVector2Array([Vector2(0.212, -0.012), Vector2(0.216, 0.010), Vector2(0.150, 0.046), Vector2(0.0, 0.060)]), 22)
			k.lathe("wood", PackedVector2Array([Vector2(0.020, 0.058), Vector2(0.024, 0.075), Vector2(0.016, 0.090), Vector2(0.0, 0.092)]), 10)
			k.pop()
		else:
			for j in 6:
				var a := TAU * j / 5.0
				k.put("bun", k.at(Vector3(q[0], 1.09, q[1]) + (Vector3(cos(a), 0, sin(a)) * 0.115 if j < 5 else Vector3.ZERO), j * 1.1))
	k.bx("wood", 0.16, 1.04, -0.22, 1.10, 1.062, 0.34, 0.006, "b")
	for j in 7:
		var on := j >= 5
		k.put("loaf", k.at(Vector3(0.34 + 0.29 * (j % 3) + (0.10 if on else 0.0), 1.062 + (0.055 if on else 0.0), -0.06 + 0.25 * int(j / 3.0) - (0.40 if on else 0.0)), j * 1.9) * Transform3D(Basis(Vector3.RIGHT, 0.10 if on else 0.0), Vector3.ZERO))
	k.sheet("musl", [PackedVector3Array([Vector3(1.16, 1.046, 0.02), Vector3(1.26, 1.052, 0.0), Vector3(1.40, 1.046, 0.03)]), PackedVector3Array([Vector3(1.15, 1.050, 0.20), Vector3(1.27, 1.066, 0.21), Vector3(1.41, 1.050, 0.19)]),
		PackedVector3Array([Vector3(1.17, 1.046, 0.40), Vector3(1.28, 1.052, 0.42), Vector3(1.39, 1.046, 0.39)])], false, -1.0, true)
	z.call("omni", k.xf * Vector3(0.1, 1.95, 0.0), Color(1.0, 0.76, 0.46), 1.4, 8.0, {"att": 1.1, "fog": 1.4, "spec": 0.4, "far": 130.0})
	k.pop()
	z.call("use", c + Vector3(0.8, 1.15, -0.3), "Take a bun", func(_c: Dictionary) -> bool:
		(z.get("host") as Node).call("give", "bun")
		(z.get("host") as Node).call("toast", "Bread, for the line", "What the clerks left at the first sitting. I have eaten at the first sitting for thirty-one years, and was taught on my first day, as everybody is, to leave a little, because it looks better. So this is what it looks like. The ones who have been here since yesterday take two and look at nobody. I took one, and did the same.", 9.0)
		return true, {"sub": "One a head, says the board. Nobody counts", "reach": 2.6})


## and somebody who writes: a petition is a form, and not everyone who has one has the hand for it (sn_sim_plan.gd: near.letters)
static func _letters(k: Kit, z: Node3D) -> void:
	var c := Vector3(15.6, FORE, 58.6)
	k.push(k.at(c, -PI * 0.5))
	_booth(k, 0.15, 0.62)      # (a narrower counter, nearer to who asks: one has to stand behind it, before the pigeonholes)
	_word(k, z, "sign.letters", ["letter", "brush"])
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.13)))
	# a sloping board, a sheet on it begun; what she has ready in a pile; brushes, the stone, the water
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.20), Vector3(-0.28, 1.115, 0.22)))
	k.bx("wood", -0.36, -0.012, -0.25, 0.36, 0.012, 0.25, 0.006)
	k.panel("page.f", Vector3(-0.15, 0.0135, 0.21), Vector3(0.15, 0.0135, 0.21), Vector3(0.15, 0.0135, -0.20), Vector3(-0.15, 0.0135, -0.20), Vector3.UP)
	k.pop()
	k.bx("wood", -0.62, 1.04, 0.0, 0.06, 1.10, 0.04, 0.004, "b")
	for q: Array in [[0.42, 0.17, 0.090, 0.05], [0.82, 0.20, 0.055, -0.08]]:
		k.push(Transform3D(Basis(Vector3.UP, q[3]), Vector3(q[0], 1.04, q[1])))
		for j in int(float(q[2]) / 0.011):
			k.push(Transform3D(Basis(Vector3.UP, 0.03 * sin(j * 2.7)), Vector3(0.003 * sin(j * 1.9), 0.011 * j, 0)))
			k.bx("parch", -0.15, 0.0, -0.205, 0.15, 0.0106, 0.205, 0.0, "b")
			k.pop()
		k.panel("page.f", Vector3(-0.15, float(q[2]) + 0.004, 0.205), Vector3(0.15, float(q[2]) + 0.004, 0.205), Vector3(0.15, float(q[2]) + 0.004, -0.205), Vector3(-0.15, float(q[2]) + 0.004, -0.205), Vector3.UP)
		k.pop()
	k.push(Transform3D(Basis.IDENTITY, Vector3(-1.02, 1.04, 0.26)))
	k.lathe("cel", PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.042, 0.0), Vector2(0.050, 0.02), Vector2(0.050, 0.13), Vector2(0.044, 0.13), Vector2(0.044, 0.02), Vector2(0.0, 0.02)]), 16)
	for j in 5:
		var a := TAU * j / 5.0
		k.tube("wood", PackedVector3Array([Vector3(cos(a) * 0.016, 0.02, sin(a) * 0.016), Vector3(cos(a) * 0.044, 0.25 + 0.02 * (j % 3), sin(a) * 0.044)]), 0.0045, 5)
		k.tube("blkc", PackedVector3Array([Vector3(cos(a) * 0.044, 0.25 + 0.02 * (j % 3), sin(a) * 0.044), Vector3(cos(a) * 0.050, 0.30 + 0.02 * (j % 3), sin(a) * 0.050)]), [0.0062, 0.0015], 6)
	k.pop()
	k.bx("obs", -1.12, 1.04, 0.42, -0.94, 1.062, 0.56, 0.006, "b")
	k.put(_cup(k), k.at(Vector3(-0.80, 1.04, 0.50), 0.4))
	k.pop()
	# at the back the pigeonholes: one for everybody who was told to come back
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.20)))
	k.bx("wood", -1.30, 0.12, -1.02, 1.30, 0.20, -0.72, 0.0, "b")
	for i in 14:
		k.bx("wood", -1.30 + 0.2 * i - 0.008, 0.20, -1.02, -1.30 + 0.2 * i + 0.008, 1.62, -0.74, 0.0, "tb")
	for j in 8:
		k.bx("wood", -1.31, 0.20 + 0.2 * j, -1.02, 1.31, 0.216 + 0.2 * j, -0.735, 0.0, "")
	k.bx("wood", -1.31, 0.20, -1.03, 1.31, 1.62, -1.02, 0.0, "tb")
	k.sol_box(-1.31, 0.0, -1.04, 1.31, 1.64, -0.72)
	var roll := k.part("roll.p", 30.0)
	roll.tube("parch", PackedVector3Array([Vector3(0, 0, -0.12), Vector3(0, 0, 0.13)]), 0.024, 9, true)
	var g := RandomNumberGenerator.new()
	g.seed = 7301
	for i in 13:
		for j in 7:
			for e in g.randi_range(0, 3):
				k.put("roll.p", k.at(Vector3(-1.20 + 0.2 * i + [-0.045, 0.045, 0.0][e], 0.242 + 0.2 * j + (0.045 if e == 2 else 0.0), -0.88 + g.randf_range(-0.02, 0.03)), g.randf_range(-0.05, 0.05)))
	k.pop()
	z.call("omni", k.xf * Vector3(0.0, 1.95, 0.2), Color(1.0, 0.76, 0.46), 1.4, 8.0, {"att": 1.1, "fog": 1.2, "spec": 0.4, "far": 130.0})
	for x: float in [-0.62, 0.62]:      # two stools before it
		k.push(Transform3D(Basis(Vector3.UP, x * 0.5), Vector3(x, 0.0, 1.62)))
		_stool(k)
		k.pop()
	k.pop()
	z.call("use", c + Vector3(-0.8, 1.15, 0.0), "Look at the letters", func(_c: Dictionary) -> bool:
		(z.get("host") as Node).call("toast", "Written for those who cannot", "One says what was lost, slowly, and the writer puts it into our words. The first line lies ready in a pile, for they all begin alike: “To whom it may still concern.” I know that line. I was twenty, I was asked for something that would suit every case, and I was told that nobody would ever need it. At the back is a pigeonhole for each of those who were told to come back. I had pictured fewer.", 11.0)
		return true, {"sub": "The ink is wet", "reach": 2.6})


static func _stool(k: Kit) -> void:
	for a: float in [0.0, PI * 0.5]:
		k.push(Transform3D(Basis(Vector3.UP, a), Vector3.ZERO))
		k.tube("wood", PackedVector3Array([Vector3(-0.16, 0.0, -0.16), Vector3(-0.13, 0.42, -0.13)]), 0.016, 6)
		k.tube("wood", PackedVector3Array([Vector3(0.16, 0.0, 0.16), Vector3(0.13, 0.42, 0.13)]), 0.016, 6)
		k.pop()
	k.lathe("wood", PackedVector2Array([Vector2(0.0, 0.41), Vector2(0.185, 0.41), Vector2(0.195, 0.425), Vector2(0.190, 0.448), Vector2(0.150, 0.445), Vector2(0.0, 0.440)]), 20)
	k.sol_box(-0.17, 0.0, -0.17, 0.17, 0.44, 0.17)


## what comes with people who have waited: barrows they came with, bales, a stack of the State's blankets by the benches, folded as it folds them
static func _things(k: Kit) -> void:
	var b := k.part("barrow", 0.0)
	for s: float in [-1.0, 1.0]:
		b.tube("wood", PackedVector3Array([Vector3(s * 0.36, 0.30, 1.62), Vector3(s * 0.36, 0.56, 0.85), Vector3(s * 0.36, 0.60, -1.0)]), 0.030, 7, true)      # a shaft, down on the stone in front
		var rim := PackedVector3Array()      # a wheel
		for i in 25:
			var a := TAU * i / 24.0
			rim.append(Vector3(s * 0.52, 0.42 + cos(a) * 0.385, -0.10 + sin(a) * 0.385))
		b.tube("wood", rim, 0.028, 6, true)
		for i in 8:
			var a := TAU * i / 8.0 + 0.2
			b.tube("wood", PackedVector3Array([Vector3(s * 0.52, 0.42, -0.10), Vector3(s * 0.52, 0.42 + cos(a) * 0.37, -0.10 + sin(a) * 0.37)]), 0.013, 5)
		b.tube("brz", PackedVector3Array([Vector3(s * 0.45, 0.42, -0.10), Vector3(s * 0.57, 0.42, -0.10)]), 0.050, 10, true)
	b.tube("iron", PackedVector3Array([Vector3(-0.50, 0.42, -0.10), Vector3(0.50, 0.42, -0.10)]), 0.018, 6)
	for j in 11:
		b.bx("wood", -0.44, 0.625, -0.98 + 0.165 * j, 0.44, 0.650, -0.86 + 0.165 * j, 0.003)
	for s: float in [-1.0, 1.0]:
		b.bx("wood", s * 0.44 - 0.014, 0.62, -1.0, s * 0.44 + 0.014, 0.80, 0.80, 0.004)
		b.tube("wood", PackedVector3Array([Vector3(s * 0.30, 0.60, -0.96), Vector3(s * 0.32, 0.0, -1.10)]), 0.020, 6)
	b.sol_box(-0.60, 0.0, -1.1, 0.60, 1.2, 0.85)
	b.sol_box(-0.42, 0.0, 0.85, 0.42, 0.6, 1.62)
	for v in 2:      # a bale in its cloth, corded: v, which
		var q := k.part("bale%d" % v, 0.0)
		var w: float = [0.42, 0.34][v]
		var h: float = [0.50, 0.40][v]
		var d: float = [0.30, 0.27][v]
		var rows: Array = []
		for r: Array in [[0.0, 0.80, 0.0], [0.03, 0.96, 0.0], [0.22, 1.02, 0.016], [0.50, 1.035, 0.020], [0.78, 1.02, 0.016], [0.97, 0.95, 0.0], [1.0, 0.80, 0.0], [1.0, 0.02, 0.0]]:
			var row := PackedVector3Array()
			for i in 33:
				var a := TAU * (i % 32) / 32.0
				var x := cos(a)
				var y := sin(a)
				var f := float(r[1]) + float(r[2]) * sin(a * 9.0 + v)
				row.append(Vector3(signf(x) * pow(absf(x), 0.34) * w * f, h * float(r[0]) + (0.012 * sin(a * 3.0 + v) if float(r[0]) > 0.9 else 0.0), signf(y) * pow(absf(y), 0.34) * d * f))
			rows.append(row)
		q.sheet("pack.b" if v == 0 else "pack.a", rows, true, -1.0)
		for x: float in [-0.45, 0.45]:
			q.tube("musl", PackedVector3Array([Vector3(x * w, 0.0, d * 1.03), Vector3(x * w, h * 0.5, d * 1.075), Vector3(x * w, h * 1.012, d * 0.93), Vector3(x * w, h * 1.03, 0.0), Vector3(x * w, h * 1.012, -d * 0.93), Vector3(x * w, h * 0.5, -d * 1.075), Vector3(x * w, 0.0, -d * 1.03)]), 0.008, 5)
		q.sol_box(-w, 0.0, -d, w, h, d)
	var bl := k.part("blankets", 70.0)
	for j in 6:
		bl.push(Transform3D(Basis(Vector3.UP, 0.05 * sin(j * 2.1)), Vector3(0.008 * sin(j * 3.3), 0.055 * j, 0.006 * cos(j * 1.7))))
		bl.bx("felt" if j % 4 != 2 else "dam", -0.27, 0.0, -0.20, 0.27, 0.052, 0.20, 0.022, "b" if j == 0 else "")
		bl.pop()
	# where: beside the lanes, never on them (sn_sim_plan.gd's), and clear of the benches
	for q: Array in [[-10.3, 72.4, 0.06, 0], [-10.5, 87.4, -0.10, 1], [10.4, 63.0, PI + 0.08, 2], [10.6, 87.2, PI - 0.05, 0]]:
		var t := k.at(Vector3(q[0], FORE, q[1]), q[2])
		k.put("barrow", t)
		for r: Array in [[[0.0, 0.65, -0.62, 0.05, 0], [0.02, 0.65, -0.02, -0.04, 0], [-0.03, 1.16, -0.34, 0.12, 1]], [[0.0, 0.65, -0.55, 0.0, 1], [0.05, 0.65, 0.10, 1.5, 1]], [[0.0, 0.65, -0.60, 0.03, 0]]][q[3]]:
			k.put("bale%d" % int(r[4]), t * k.at(Vector3(r[0], r[1], r[2]), r[3]))
		if int(q[3]) == 2:
			k.put("blankets", t * k.at(Vector3(0.0, 0.65, 0.10), 1.5))
	for q: Array in [[-16.7, 65.1, 0.3, 0], [-16.5, 84.6, 1.4, 1], [16.7, 84.7, 0.2, 0], [16.4, 65.2, 1.2, 1], [-21.9, 73.4, 0.2, 0], [-22.0, 88.4, 1.7, 1], [21.9, 73.5, 1.4, 0]]:
		k.put("bale%d" % int(q[3]), k.at(Vector3(q[0], FORE, q[1]), q[2]))
	for q: Array in [[-16.5, 68.6, 1.6, 0.5], [16.5, 81.4, 1.5, 0.5], [-16.5, 96.3, 1.62, 0.5]]:      # on the ends of three benches
		k.put("blankets", k.at(Vector3(q[0], FORE + float(q[3]), q[1]), q[2]))


## the forecourt's own edge: a parapet of pale stone in steps, a pier every seven and a half metres, a lantern on every other one; behind
## one, across the white way, the grille that is let down when a procession has gone in
static func _parapet(k: Kit) -> void:
	var X := 60.0
	var Z := 121.0
	var p := k.part("parapet", 0.0)
	p.bx("bas", -3.75, 0.0, -0.42, 3.75, 0.22, 0.42, 0.02, "bew")
	p.bx("pale", -3.75, 0.22, -0.26, 3.75, 0.98, 0.26, 0.0, "tbew")
	for s: float in [-1.0, 1.0]:
		for x: float in [-1.75, 1.75]:
			p.bx("ash", x - 1.35, 0.34, minf(s * 0.26, s * 0.30), x + 1.35, 0.86, maxf(s * 0.26, s * 0.30), 0.012, "s" if s < 0.0 else "n")
	p.bx("bas", -3.75, 0.98, -0.34, 3.75, 1.08, 0.34, 0.02, "ew")
	p.bx("pale", -3.75, 1.08, -0.25, 3.75, 1.18, 0.25, 0.02, "bew")
	p.sol_box(-3.75, 0.0, -0.34, 3.75, 2.4, 0.34)
	var q := k.part("parapier", 0.0)
	q.prism("bas", Kit.cruci(0.62, 0.62, 3, 0.11), 0.0, 0.34)
	q.prism("pale", Kit.cruci(0.46, 0.46, 3, 0.09), 0.34, 1.42)
	q.prism("bas", Kit.cruci(0.56, 0.56, 3, 0.10), 1.42, 1.56, {"bot": true})
	q.taper("pale", Kit.cruci(0.44, 0.44, 3, 0.09), 1.56, Kit.cruci(0.20, 0.20, 3, 0.04), 1.86)
	q.sol_box(-0.5, 0.0, -0.5, 0.5, 2.4, 0.5)
	var t := k.part("paralamp", 0.0)
	t.prism("brz", Plan.hexagon(0.20), 1.86, 1.94, {"bot": true})
	t.prism("g.lamp", Plan.hexagon(0.15), 1.94, 2.36, {})
	for j in 6:
		t.prism("brz", Plan.hexagon(0.022, 0.0, Vector2(cos(j * PI / 3.0), sin(j * PI / 3.0)) * 0.18), 1.94, 2.36, {})
	for r: Array in [[0.25, 2.36, 2.42], [0.17, 2.42, 2.54], [0.08, 2.54, 2.72]]:
		t.prism("verd", Plan.hexagon(r[0]), r[1], r[2], {"bot": true})
	var post := func(x: float, zz: float, lit: bool) -> void:
		k.put("parapier", Transform3D(Basis.IDENTITY, Vector3(x, FORE, zz)))
		if lit:
			k.put("paralamp", Transform3D(Basis.IDENTITY, Vector3(x, FORE, zz)))
	for s: float in [-1.0, 1.0]:
		for i in 10:
			k.put("parapet", k.at(Vector3(s * X, FORE, Z - 3.75 - 7.5 * i), PI * 0.5))
			post.call(s * X, Z - 7.5 * i, i % 2 == 0)
		for i in 7:
			k.put("parapet", k.at(Vector3(s * (X - 3.75 - 7.5 * i), FORE, Z), 0.0))
			if i > 0:
				post.call(s * (X - 7.5 * i), Z, i % 2 == 0)
		k.sb("pale", minf(s * 7.5, s * 3.6), FORE, Z - 0.26, maxf(s * 7.5, s * 3.6), FORE + 1.18, Z + 0.26, 0.02, "b")
		k.bx("bas", minf(s * 7.5, s * 3.6), FORE + 0.98, Z - 0.34, maxf(s * 7.5, s * 3.6), FORE + 1.08, Z + 0.34, 0.02, "")
		post.call(s * 7.5, Z, false)
		# the grille's two posts
		k.prism("bas", Kit.cruci(0.85, 0.85, 3, 0.16, Vector2(s * 3.2, Z)), FORE, FORE + 0.5)
		k.prism("pale", Kit.cruci(0.62, 0.62, 3, 0.12, Vector2(s * 3.2, Z)), FORE + 0.5, FORE + 4.2)
		k.prism("bas", Kit.cruci(0.80, 0.80, 3, 0.15, Vector2(s * 3.2, Z)), FORE + 4.2, FORE + 4.5, {"bot": true})
		k.taper("verd", Kit.cruci(0.62, 0.62, 3, 0.12, Vector2(s * 3.2, Z)), FORE + 4.5, Kit.cruci(0.2, 0.2, 3, 0.04, Vector2(s * 3.2, Z)), FORE + 5.3)
		k.sol_box(s * 3.2 - 0.7, FORE, Z - 0.7, s * 3.2 + 0.7, FORE + 4.5, Z + 0.7)
	for j in 17:
		k.bx("brz", -2.5 + 0.3125 * j - 0.018, FORE + 0.06, Z - 0.018, -2.5 + 0.3125 * j + 0.018, FORE + (3.0 + 0.55 * floorf(4.0 - absf(j - 8) * 0.5) * 0.25), Z + 0.018, 0.0, "b")
	for y: float in [0.18, 1.35, 2.75]:
		k.bx("brass", -2.6, FORE + y, Z - 0.035, 2.6, FORE + y + 0.07, Z + 0.035, 0.0, "")
	k.sol_box(-2.6, FORE, Z - 0.1, 2.6, FORE + 3.4, Z + 0.1)


## a lamp standard twelve metres high: a stepped foot, a bronze stem, a lantern like a small building
static func _mast(k: Kit) -> String:
	if k.has_part("mast"):
		return "mast"
	var p := k.part("mast", 0.0)
	p.prism("bas", Kit.cruci(0.85, 0.85, 3, 0.16), 0.0, 0.5)
	p.prism("bas", Kit.cruci(0.62, 0.62, 3, 0.12), 0.5, 1.5)
	p.taper("brz", Plan.hexagon(0.30), 1.5, Plan.hexagon(0.17), 9.0, {})
	for y: float in [1.5, 4.0, 6.5, 8.9]:
		p.prism("brass", Plan.hexagon(0.36 - 0.016 * y), y, y + 0.14, {"bot": true})
	p.prism("brz", Plan.hexagon(0.62), 9.0, 9.16, {"bot": true})
	p.prism("g.lamp", Plan.hexagon(0.44), 9.16, 10.9, {})
	for j in 6:
		var a := j * PI / 3.0
		p.prism("brz", Plan.hexagon(0.05, 0.0, Vector2(cos(a), sin(a)) * 0.52), 9.16, 10.9, {})
	for q: Array in [[0.72, 10.9, 11.05], [0.52, 11.05, 11.35], [0.32, 11.35, 11.65], [0.12, 11.65, 12.3]]:
		p.prism("verd", Plan.hexagon(q[0]), q[1], q[2], {"bot": true})
	return "mast"


## the court city's own gate, two hundred metres off, and its walls: shapes in the mist
static func _beyond(k: Kit, z: Node3D) -> void:
	# at the road's far end the outer gate, a wall either side of it
	var zz := 232.0
	for s: float in [-1.0, 1.0]:
		k.bx("far", minf(s * 9.0, s * 150.0), FORE, zz, maxf(s * 9.0, s * 150.0), 13.0, zz + 8.0, 0.0, "bs")
		k.bx("far", minf(s * 9.0, s * 150.0), 13.0, zz - 0.8, maxf(s * 9.0, s * 150.0), 14.4, zz + 8.0, 0.0, "s")
		for q: Array in [[58.0, 9.0, 26.0], [128.0, 7.0, 21.0]]:
			_tower(k, Vector2(s * float(q[0]), zz + 4.0), q[1], q[2])
	k.bx("far", -9.0, 11.0, zz, 9.0, 14.4, zz + 8.0, 0.0, "s")
	_tower(k, Vector2(0, zz + 4.0), 22.0, 34.0)
	# THE CITY IN THREE PLANES, each half gone in the cloud before the next begins: along the road the ministries, somebody still up on
	# half a floor here and there; over their roofs the towers they belong to; and over those something so large that it is only where
	# the cloud is darker
	var w := k.part("farwin", 0.0)
	w.quad("g.pane", Vector3(-0.62, 0.0, 0.0), Vector3(0.62, 0.0, 0.0), Vector3(0.62, 2.5, 0.0), Vector3(-0.62, 2.5, 0.0), Vector3.BACK)
	var fin := k.part("farfin", 0.0)
	fin.bx("far", -0.55, 0.0, -0.4, 0.55, 1.0, 0.75, 0.0, "nb")
	var g := RandomNumberGenerator.new()
	g.seed = 2811
	for s: float in [-1.0, 1.0]:
		var at := 58.0 + 6.0 * s
		while at < 232.0:
			var d := g.randf_range(19.0, 37.0)
			var h := g.randf_range(11.0, 30.0)
			_mass(k, g, Vector2(s * (129.0 + g.randf_range(-3.0, 4.0)), at + d * 0.5), 24.0, d, h, s, 0.16)
			at += d + (g.randf_range(3.5, 9.0) if g.randf() < 0.45 else 0.2)
			if g.randf() < 0.45:      # (a yard's wall between two)
				k.bx("far", minf(s * 124.0, s * 127.0), FORE, at - 9.0, maxf(s * 124.0, s * 127.0), 7.0, at + 1.0, 0.0, "bs")
		for q: Array in [[176.0, 72.0, 46.0, 58.0], [198.0, 128.0, 40.0, 84.0], [171.0, 186.0, 34.0, 51.0], [205.0, 236.0, 52.0, 76.0]]:
			_mass(k, g, Vector2(s * (float(q[0]) + 9.0 * s), float(q[1]) + 7.0 * s), q[2], float(q[2]) * 0.9, q[3], s, 0.05)
	for q: Array in [[-330.0, 60.0, 130.0, 225.0], [345.0, 30.0, 110.0, 190.0], [-300.0, 260.0, 96.0, 170.0], [372.0, 235.0, 140.0, 250.0], [-96.0, 400.0, 88.0, 150.0], [74.0, 455.0, 120.0, 215.0], [215.0, 420.0, 80.0, 138.0], [-230.0, 440.0, 110.0, 185.0]]:
		_mass(k, g, Vector2(q[0], q[1]), q[2], float(q[2]) * 0.8, q[3], signf(q[0]), 0.0)
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 1.0
	sm.height = 2.0
	sm.radial_segments = 48
	sm.rings = 24
	mi.mesh = sm
	mi.name = "Lid"
	mi.material_override = (z.get("mats") as Object).call("mat", "overcast")
	mi.scale = Vector3.ONE * 3000.0
	mi.position = Vector3(0, -20, 0)
	mi.layers = z.call("layers")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	z.add_child(mi)


## a block of the city in setbacks: w across, d along the road, h high; on the side that looks at the road (x toward 0) its ribs, and the
## windows of the few who have not gone home
static func _mass(k: Kit, g: RandomNumberGenerator, c: Vector2, w: float, d: float, h: float, s: float, lit: float) -> void:
	var steps: Array = [0.44, 0.70, 0.88, 1.0] if h > 26.0 else [0.72, 1.0]
	var y := FORE
	var fx := 1.0
	var fz := 1.0
	for i in steps.size():
		var y1 := FORE + h * float(steps[i]) + g.randf_range(-0.03, 0.03) * h
		var hw := w * 0.5 * fx
		var hd := d * 0.5 * fz
		var st := minf(1.1, hd * 0.12)
		k.prism("far", Kit.cruci(hw, hd, 2, st, c), y, y1)
		k.prism("far", Kit.cruci(hw + 0.55, hd + 0.55, 2, st, c), y1 - 1.7, y1 - 0.6, {"bot": true, "top": true})
		var flat := hd - 2.0 * st - 0.6
		var x := c.x - s * hw
		var n := maxi(2, int(flat * 2.0 / 6.6))
		if h < 90.0:
			for j in n + 1:
				k.put("farfin", Transform3D(Basis(Vector3.UP, -s * PI * 0.5).scaled(Vector3(1.0, y1 - y - 1.7, 1.0)), Vector3(x, y, c.y - flat + 2.0 * flat * j / n)))
		if lit > 0.0:
			var yy := y + 2.2
			while yy < y1 - 4.4:
				var a := g.randi_range(0, n)
				var b := a + g.randi_range(1, 4)
				var on := g.randf() < lit * 3.4
				for j in n:
					for e: float in [-0.95, 0.95]:
						if (on and j >= a and j < b and g.randf() < 0.85) or g.randf() < lit * 0.22:
							k.put("farwin", Transform3D(Basis(Vector3.UP, -s * PI * 0.5), Vector3(x - s * 0.06, yy, c.y - flat + 2.0 * flat * (j + 0.5) / n + e)))
				yy += 4.7
		y = y1
		fx *= g.randf_range(0.70, 0.86)
		fz *= g.randf_range(0.62, 0.84)
	if h > 60.0:      # (a mast on the greater ones)
		k.tube("far", PackedVector3Array([Vector3(c.x, y - 1.0, c.y), Vector3(c.x, y + h * 0.16, c.y)]), [w * 0.014, w * 0.004], 6)


static func _tower(k: Kit, c: Vector2, w: float, h: float) -> void:
	k.prism("far", Kit.cruci(w, 6.0, 2, 1.0, c), FORE, h * 0.55)
	var y := h * 0.55
	for i in 3:
		var f := 1.0 - 0.24 * i
		k.taper("far", Kit.cruci(w * f + 2.4, 6.0 * f + 2.4, 2, 1.0, c), y, Kit.cruci(w * f - 0.6, 6.0 * f - 0.6, 2, 1.0, c), y + h * 0.085, {"bot": true, "top": true})
		k.prism("far", Kit.cruci(w * f - 1.8, 6.0 * f - 1.8, 2, 0.7, c), y + h * 0.085, y + h * 0.155, {"top": false})
		y += h * 0.15


# ------------------------------------------------------------------ what is handed in at the door
## left of the hall's door a rack, four shelves by six metres, for what the line was told it could not take in: a brass check for each.
## The two upper shelves turn over in a day. The lowest has not been asked for
static func _checked(k: Kit, z: Node3D) -> void:
	for j in Folk.PACKS:
		Folk.pack(k.part("pack%d" % j, 60.0), j)
	var ck := k.part("check", 14.0)
	ck.lathe_z("brass", Vector3.ZERO, 0.026, 0.005, 14)
	ck.tube("musl", PackedVector3Array([Vector3(0, 0.02, 0.002), Vector3(0.004, 0.05, 0.002), Vector3(0, 0.085, -0.004)]), 0.0018, 4)
	const X0 := -14.4
	const X1 := -8.3
	const ZB := -29.04
	const D := 0.62
	for x: float in [X0, (X0 + X1) * 0.5, X1]:
		k.bx("wood", x - 0.045, 0.0, ZB, x + 0.045, 2.02, ZB + D, 0.008, "b")
	k.sol_box(X0 - 0.05, 0.0, ZB - 0.2, X1 + 0.05, 2.1, ZB + D)
	k.bx("wood", X0 - 0.10, 2.02, ZB - 0.02, X1 + 0.10, 2.08, ZB + D + 0.04, 0.01)
	k.bx("wood", X0, 0.10, ZB, X1, 2.02, ZB + 0.02, 0.0, "nbt")
	var g := RandomNumberGenerator.new()
	g.seed = 4511
	for r in 4:
		var y := 0.12 + 0.475 * r
		k.bx("wood", X0, y - 0.035, ZB, X1, y, ZB + D, 0.0, "n")
		k.bx("brz", X0, y - 0.045, ZB + D, X1, y + 0.012, ZB + D + 0.012, 0.0, "n")
		var x := X0 + 0.32
		while x < X1 - 0.25:
			var mid := absf(x - (X0 + X1) * 0.5) < 0.27
			if not mid and g.randf() > (0.0 if r == 0 else 0.13 + 0.10 * r):
				var kind := g.randi() % Folk.PACKS
				var s := g.randf_range(0.86, 1.08)
				var turn := g.randf_range(-0.5, 0.5) + (PI * 0.5 if kind == 1 and g.randf() < 0.3 else 0.0)
				k.put("pack%d" % kind, Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * s), Vector3(x, y, ZB + 0.31)))
				k.put("check", Transform3D(Basis.IDENTITY, Vector3(x + g.randf_range(-0.05, 0.05), y - 0.055, ZB + D + 0.013)))
			x += g.randf_range(0.43, 0.56)
	for q: Array in [[-13.6, -27.95, 0, 0.5], [-13.15, -28.05, 1, 0.1], [-8.9, -28.0, 3, 1.1], [-13.5, -27.98, 2, 0.0]]:      # and three at its foot that have only just come
		if int(q[2]) != 2:
			k.put("pack%d" % int(q[2]), k.at(Vector3(q[0], 0, q[1]), q[3]))
	k.put(Parts.lamp(k, "g.warm", 3.0), k.at(Vector3(-7.5, 0, -27.7)))
	z.call("omni", Vector3(-7.5, 2.75, -27.6), Color(1.0, 0.76, 0.46), 1.0, 8.5, {"att": 1.0, "fog": 0.6, "spec": 0.0, "shadow": true, "cube": true, "size": 0.08, "far": 90.0})
	z.call("use", Vector3((X0 + X1) * 0.5, 1.1, ZB + D), "Look at the bundles", func(_c: Dictionary) -> bool:
		(z.get("host") as Node).call("toast", "Left at the door", "Bedding, mostly. A pan. Somebody's basket has its lid tied down over something that weighs almost nothing. The upper shelves change over in a day. On the lowest the cloths have all gone the same colour. We used to keep a register of goods not called for. It was closed in my tenth year, because nobody had ever applied to see it.", 10.0)
		return true, {"sub": "They were told it might be some time", "reach": 3.4})


# ------------------------------------------------------------------ the porters' stone
static func _dock(k: Kit, z: Node3D) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(10.6, 0, -16.2)))
	k.sb("bas", -1.3, 0.0, -2.4, 1.3, 0.62, 2.4, 0.05, "b")
	k.bx("blk", -1.4, 0.62, -2.5, 1.4, 0.72, 2.5, 0.02)
	k.pop()
	k.put(Parts.lamp(k, "g.warm", 3.2), k.at(Vector3(12.9, 0, -13.2)))
	# the head of the line: a stud of brass in the paving for each of the next eleven, along the white stone and not on it
	for j in LINE_BRASS:
		k.prism("brass", Plan.ngon(12, 0.17, 0.0, Vector2(LINE_X, -24.2 + LINE_D * j)), 0.0, 0.008, {})


## THE LINE, from the hall's door: along the white stone, round the pool by the west, out through the gate, down the steps and into
## the forecourt for as far as it goes. Eleven stand one by one on their brass. The rest stand as people do who have been there since
## six: by themselves, by twos with their heads together, by threes and fours with their backs to the weather. -> [[where (x, z), the way
## he looks (PI: at the door), how far along], ...] in the order in which they will be let in
const LINE_WAY := [Vector2(LINE_X, -12.6), Vector2(-5.98, -10.35), Vector2(-11.95, 0.0), Vector2(-5.98, 10.35), Vector2(LINE_X, 12.9), Vector2(LINE_X, 52.3), Vector2(LINE_X, 54.9), Vector2(LINE_X, 140.0)]
static func line() -> Array:
	var out: Array = []
	for j in LINE_BRASS:
		out.append([Vector2(LINE_X + 0.07 * sin(j * 2.3), -24.2 + LINE_D * j), PI + 0.10 * sin(j * 1.7), 0.0])
	var g := RandomNumberGenerator.new()
	g.seed = 6106
	var s := 1.0
	var j := 0
	while out.size() < LINE:
		var n := mini([2, 1, 3, 2, 1, 2, 4, 1, 2, 3, 1, 2, 2, 1][j % 14], LINE - out.size())
		var q := _along(s)
		var p: Vector2 = q[0]
		var d: Vector2 = q[1]                  # (away from the door)
		if p.y < 55.4 and p.y > 51.2:           # nobody stops on the steps
			s += 4.4
			continue
		var side := Vector2(-d.y, d.x)
		var look := atan2(-d.x, -d.y)
		var deep := 0.0
		var who: Array = []
		match n:
			1:
				who = [[side * g.randf_range(-0.16, 0.16), look + g.randf_range(-0.35, 0.35)]]
			2:
				if g.randf() < 0.62:      # abreast, turned to each other
					for e: float in [-1.0, 1.0]:
						who.append([side * 0.43 * e, lerp_angle(look, atan2(-side.x * e, -side.y * e), g.randf_range(0.45, 0.85))])
				else:                     # one looks back at the other
					deep = 0.86
					who = [[side * 0.10, look + PI + g.randf_range(-0.5, 0.2)], [d * deep - side * 0.12, look + g.randf_range(-0.2, 0.2)]]
			3:
				deep = 0.84
				for e: float in [-1.0, 1.0]:
					who.append([side * 0.46 * e, lerp_angle(look + PI, atan2(-side.x * e, -side.y * e), g.randf_range(0.35, 0.6))])
				who.append([d * deep, look + g.randf_range(-0.25, 0.25)])
			_:
				deep = 0.98
				for e: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(-1, 1), Vector2(1, 1)]:
					var at := side * 0.47 * e.x + d * deep * e.y
					var to := d * deep * 0.5 - at
					who.append([at, atan2(to.x, to.y) + g.randf_range(-0.3, 0.3)])
		for w: Array in who:
			out.append([p + (w[0] as Vector2), w[1], s])
		s += deep + g.randf_range(1.35, 3.0)
		j += 1
	return out


static func _along(s: float) -> Array:
	for i in LINE_WAY.size() - 1:
		var a: Vector2 = LINE_WAY[i]
		var b: Vector2 = LINE_WAY[i + 1]
		if s <= a.distance_to(b) or i == LINE_WAY.size() - 2:
			return [a + a.direction_to(b) * s, a.direction_to(b)]
		s -= a.distance_to(b)
	return []


## the ground under a point of the zone's axis: the court's, the platform's, the forecourt's
static func ground(zz: float) -> float:
	return 0.0 if zz < ZP + 0.3 else FORE


# ------------------------------------------------------------------ the light
static func _light(k: Kit, z: Node3D) -> void:
	var day := Color(0.72, 0.84, 1.0)
	var warm := Color(1.0, 0.76, 0.46)
	# the sky over the court, and over the forecourt: two great soft panels
	z.call("area", Vector3(0, TOP + 9.0, 0), Vector3(0, -1, 0.0), 54.0, 54.0, day, 0.0050, 60.0, {"shadow": true, "fog": 0.4, "spec": 0.0, "att": 0.6, "name": "Sky"})
	z.call("area", Vector3(0, 66.0, ZF + 62.0), Vector3(0, -0.80, -0.60), 130.0, 90.0, day, 0.0037, 150.0, {"shadow": true, "fog": 0.3, "spec": 0.0, "att": 0.4, "name": "SkyOut"})      # (no shine: a lamp that stands for the sky is a rectangle, and lay in the puddles with ruled edges. What they mirror is the sky's own)
	var L := ZF - ZI
	var pw := (L - RIB * RW) / (RIB - 1)
	for i in RIB - 1:
		var zc := ZI + (pw + RW) * i + RW + pw * 0.5
		for s: float in [-1.0, 1.0]:
			z.call("omni", Vector3(s * 7.4, 2.6, zc), warm, 0.75, 13.0, {"att": 0.9, "fog": 0.9, "spec": 0.0, "far": 150.0})
		z.call("omni", Vector3(0, 19.0, zc), warm, 0.55, 15.0, {"att": 0.8, "fog": 0.6, "spec": 0.0, "far": 150.0})
	for s: float in [-1.0, 1.0]:
		z.call("omni", Vector3(s * 9.0, 7.0, ZF + 6.0), warm, 1.6, 20.0, {"att": 1.0, "fog": 0.6, "spec": 0.3, "far": 160.0})
		z.call("spot", Vector3(s * 9.0, TOP + 2.2, ZF + 7.0), Vector3(0, TOP + 14.0, ZF - 6.0), warm, 6.0, 40.0, 34.0, {"att": 0.8, "fog": 0.8, "spec": 1.0, "name": "OnTheFace%d" % int(s)})
		for i in 5:
			z.call("omni", Vector3(s * 11.0, 9.6, 60.0 + 15.0 * i), warm, 1.6, 15.0, {"att": 1.0, "fog": 1.8, "spec": 0.12, "far": 130.0})
		for i in 4:
			z.call("omni", Vector3(s * (36.0 + 15.0 * i), 7.4, ZF + 3.6), warm, 1.2, 10.0, {"att": 1.1, "fog": 1.2, "spec": 0.3, "far": 130.0})
	for j in 6:
		var a := j * PI / 3.0
		z.call("omni", Vector3(cos(a) * 26.5, 4.3, sin(a) * 26.5), warm, 1.3, 11.0, {"att": 1.0, "fog": 1.4, "spec": 0.5, "far": 120.0})
	# the offices' windows, a side at a time: what comes out of them over the wet stone
	for j in 6:
		if j == 1:
			continue
		var a := deg_to_rad(60.0 * j + 30.0)
		var out := Vector3(cos(a), 0, sin(a))
		z.call("area", out * 28.6 + Vector3(0, 13.0, 0), -out - Vector3(0, 0.35, 0), 26.0, 14.0, warm, 0.017, 26.0, {"fog": 0.5, "spec": 0.3, "att": 0.9, "nogi": true, "name": "Offices%d" % j})
	# the statue's own: from the water's edge, up
	for s: float in [-1.0, 1.0]:
		z.call("spot", Vector3(s * 6.4, 0.7, 6.4), Vector3(0, 10.0, 0), Color(1.0, 0.84, 0.58), 5.5, 22.0, 30.0, {"att": 0.7, "fog": 0.5, "spec": 1.2, "shadow": true, "size": 0.2, "name": "OnTheDead%d" % int(s)})
	z.call("omni", Vector3(0, 6.0, -23.6), warm, 1.3, 10.0, {"att": 0.9, "fog": 0.8, "spec": 0.0})
	z.call("bounce", Vector3(0, 14.0, 12.0), Vector3(72.0, 34.0, 96.0), {"interior": false, "energy": 0.8, "prop": 0.5})
	# (they look as far as the cloud, which hangs three kilometres off: with less, the wet floor mirrored a blue sky under a grey one)
	z.call("probe", Vector3(0, 14.0, 0), Vector3(66.0, 34.0, 60.0), {"off": Vector3(0, -11.0, 15.0), "interior": false, "far": 3400.0, "box": true, "shadow": false})
	z.call("probe", Vector3(0, 12.0, (ZF + ZI) * 0.5), Vector3(30.0, 27.0, L), {"off": Vector3(0, -8.0, 0), "far": 3400.0, "blend": 1.5})
	z.call("probe", Vector3(0, 16.0, 88.0), Vector3(130.0, 40.0, 84.0), {"off": Vector3(0, -12.0, -6.0), "interior": false, "far": 3400.0, "blend": 6.0})
	# mist on the ground, outside and in the court
	for q: Array in [[Vector3(0, 2.6, 92.0), Vector3(150.0, 7.0, 100.0), 0.052], [Vector3(0, 0.6, 0.0), Vector3(60.0, 1.4, 56.0), 0.016]]:
		var f := FogVolume.new()
		f.size = q[1]
		f.position = q[0]
		f.layers = z.call("layers")
		var m := ShaderMaterial.new()
		m.shader = load("res://sanctum/shaders/sn_mist.gdshader")
		m.set_shader_parameter("dens", q[2])
		f.material = m
		z.add_child(f)
	z.call("dust", Vector3(0, 9.0, 0), Vector3(40.0, 18.0, 40.0), 260, Color(0.90, 0.95, 1.0), 0.014)


# ------------------------------------------------------------------ who is here
static func _uses(k: Kit, z: Node3D) -> void:
	var host: Node = z.get("host")
	for s: float in [-1.0, 1.0]:      # the two at the gate: they have not turned their heads in anyone's lifetime
		Servant.stand(z, Servant.steward(z, "Warden%d" % int(s), k.at(Vector3(s * 7.4, 0, ZF + 1.9), PI - s * 0.12), {"cloth": "blkc", "sash": "dam", "glow": "g.warm", "s": 1.12}))
	z.call("use", Vector3(0, 1.0, ZP + 4.0), "Step off the white stone", func(_c: Dictionary) -> bool:
		host.call("toast", "The Heirs' way", "Nobody said anything. The whole line looked at my shoes. It comes from the far side of the city, four metres wide, goes in at the gate and down into the water before the giant, and comes out of it behind him, and there is no wear in it at all. The Rites has it scrubbed every night all the same. They send us the bill for the brushes.", 10.0)
		return true, {"sub": "Nobody has said anything. Nobody needs to", "reach": 3.0})
	z.call("use", Vector3(0, 1.2, 10.6), "Bow", func(_c: Dictionary) -> bool:
		host.call("bow")
		host.call("toast", "The Gatekeeper", "The hands are up, the palms are out, the eyes are shut. The ushers' handbook gives it as “welcome”. I once spent a month at the customs post on the lower river, and it is also how one stops a cart.", 9.0)
		return true, {"sub": "Thirteen metres of gold leaf, in black water", "reach": 3.4})
	# the porters' stone has on it what the boat has brought and nobody has carried in yet (sn_sim_plan.gd, near.dock): an hour's worth of
	# bales in the morning, looked into as a store is (sn_goods_text.gd STORES), and nothing by noon: then there is the stone to look at
	var bales := func() -> bool: return host.get("sim") != null and int((host.get("sim") as Node).call("pieces_at", "near.dock", "eternian_mulberry_paper_ream_bale")) > 0
	z.call("use", Vector3(9.1, 0.9, -16.7), "Look at the stone", func(_c: Dictionary) -> bool:
		host.call("toast", "The porters' stone", "What comes up from the canal is set down here at seven, and carried in from here by others before noon. The ones who bring it have never seen the hall. The ones who carry it in have never seen the boat. The manual calls this an economy. Each side is sure that the other has the easier half.", 10.0)
		return true, {"sub": "Those who bring things set them down here and go no farther", "reach": 2.8, "until": bales})


## (for the turntable, tools/see_part.gd: one of its trees, a barrow with its load, the three booths' things need a zone and are not here)
static func see(k: Kit, what: String) -> void:
	match what:
		"trees":
			for v in 3:
				_clipped(k, v)
				k.put("clipped_%d" % v, Transform3D(Basis.IDENTITY, Vector3(-5.0 + 5.0 * v, 0.36, 0)))
				k.put("clipped_%d_fur" % v, Transform3D(Basis.IDENTITY, Vector3(-5.0 + 5.0 * v, 0.36, 0)))
		"things":
			_things(k)
