extends RefCounted
## Mycelia's species (godot/mycelia/PLAN.md: 16 of its own, and 18 kin from the Throne and the SW Highlands in my_kin.gd). Each is built by its own function on
## the cloned builders (`my_mesh.gd`) into one ArrayMesh with a surface a material: body surfaces matte, the glowing
## parts on surfaces of their own (the glow mask). Cap trees come in five growth stages, the rest in three variants.
##
##   var s := MySpecies.make("parasol_cap_tree", 3, 0)  -> {mesh, height, radius, glows: [{at, colour, energy}]}
##
## The local frame: base at the origin on the ground, +Y up; a wall species stands off a wall at z = 0 facing +Z.
## Seeds come from (species, stage, variant) alone, so a mesh is the same on every build.

const MyMesh := preload("res://mycelia/my_mesh.gd")
const KRand := preload("res://tests/rand/krand.gd")
const MyKin := preload("res://mycelia/my_kin.gd")
const MyUnder := preload("res://mycelia/my_under.gd")

const STAGES := ["seedling", "sapling", "juvenile", "mature", "veteran"]
const STAGE_K := [0.2, 0.38, 0.6, 0.85, 1.0]
## How far out from the rim's edge a thread veil's nearest thread hangs (m): placement measures the drop there.
const LIP_IN := 0.9
const SEED := 0x4D59C3

## id -> family, where it grows, how many stages (5) or variants (3), whether it glows, its crown radius at full size
## (m: what placement keeps clear), its foot (the radius its base and roots stand on; half the crown when not given),
## and its tag line.
const SPECIES := {
	"bell_cap_tree": {"family": "cap tree", "habitat": "flat", "forms": 5, "glows": true, "radius": 2.4, "foot": 0.5,
		"what": "a tall bell cap on a fluted stalk, violet above, its gills glowing cyan"},
	"parasol_cap_tree": {"family": "cap tree", "habitat": "flat", "forms": 5, "glows": true, "radius": 5.5, "foot": 1.8,
		"what": "a wide flat parasol on a slender buttressed stalk, its gills glowing chartreuse"},
	"pagoda_cap_tree": {"family": "cap tree", "habitat": "flat", "forms": 5, "glows": true, "radius": 8.0, "foot": 4.2,
		"what": "a giant of up to four tiers of amber caps on a fluted stipe, glowing threads hung from its rims"},
	"shelf_bracket": {"family": "shelf fungus", "habitat": "wall", "forms": 3, "glows": true, "radius": 1.4,
		"what": "bracket shelves stacked on a rock face, their pores glowing teal"},
	"shelf_stump": {"family": "shelf fungus", "habitat": "flat", "forms": 3, "glows": true, "radius": 1.6,
		"what": "a dead snag ringed with shelves, glowing faint orange beneath"},
	"lantern_stalk": {"family": "stalk lantern", "habitat": "flat", "forms": 3, "glows": true, "radius": 0.6,
		"what": "a thin arching stalk carrying a glowing bulb"},
	"candle_cluster": {"family": "stalk lantern", "habitat": "flat", "forms": 3, "glows": true, "radius": 0.7,
		"what": "a cluster of thin candles with glowing blue-white tips"},
	"puffball_cluster": {"family": "puffball", "habitat": "flat", "forms": 3, "glows": false, "radius": 0.9,
		"what": "ivory puffballs, a few large and a few small"},
	"coral_fungus": {"family": "coral and antler", "habitat": "flat", "forms": 3, "glows": true, "radius": 0.8,
		"what": "a coral clump, branching three times, its tips glowing magenta"},
	"antler_fungus": {"family": "coral and antler", "habitat": "flat", "forms": 3, "glows": true, "radius": 0.5,
		"what": "black forking antlers with white glowing tips"},
	"thread_veil": {"family": "hanging threads", "habitat": "rim", "forms": 3, "glows": true, "radius": 1.2,
		"what": "glowing threads hung from a canyon rim, 4 to 12 m long"},
	"glow_moss_mat": {"family": "ground mat", "habitat": "flat", "forms": 3, "glows": true, "radius": 2.6,
		"what": "a mat of tiny glowing caps over the ground"},
	"cup_cluster": {"family": "ground mat", "habitat": "flat", "forms": 3, "glows": false, "radius": 0.5,
		"what": "scarlet cups on the ground"},
	"mushroom_troop": {"family": "ground mat", "habitat": "flat", "forms": 3, "glows": true, "radius": 0.9,
		"what": "a troop of small capped mushrooms, their gills glowing green"},
	"inkcap_column": {"family": "column", "habitat": "floor", "forms": 3, "glows": false, "radius": 0.8,
		"what": "shaggy white columns darkening to ink at the foot"},
	"spore_vent": {"family": "spore vent", "habitat": "floor", "forms": 3, "glows": true, "radius": 1.6,
		"what": "a mound with a chimney whose mouth glows violet (the spores rise from it)"},
	# the kin (my_kin.gd): the Throne's fungoid trees and floor fungi, the SW Highlands' fungoid life
	"chalice_parasol": {"family": "cap tree", "habitat": "flat", "forms": 5, "glows": true, "radius": 8.0, "foot": 1.6,
		"from": "throne", "what": "a giant orange chalice on a pale stalk, its gills glowing amber"},
	"gill_parasol": {"family": "cap tree", "habitat": "flat", "forms": 5, "glows": false, "radius": 6.5, "foot": 1.2,
		"from": "throne", "what": "a pale blue-grey trunk under a low orange cap on radial gills"},
	"stilt_parasol": {"family": "cap tree", "habitat": "flat", "forms": 5, "glows": false, "radius": 4.6, "foot": 3.0,
		"from": "throne", "what": "an orange cap high on a thin stalk braced by stilt roots"},
	"bone_bell": {"family": "bell tree", "habitat": "flat", "forms": 5, "glows": false, "radius": 7.4, "foot": 2.0,
		"from": "throne", "what": "a white bell of fungal flesh on a thick ribbed trunk"},
	"rope_puff_tree": {"family": "puff tree", "habitat": "flat", "forms": 5, "glows": false, "radius": 4.2, "foot": 1.6,
		"from": "throne", "what": "a trunk of twisted grey and orange rope strands crowned with grey puffballs"},
	"lamp_cap": {"family": "stalk lantern", "habitat": "flat", "forms": 3, "glows": true, "radius": 0.9,
		"from": "throne", "what": "thin green stems carrying dishes that glow blue, violet or cyan"},
	"gill_coral_tree": {"family": "coral tree", "habitat": "flat", "forms": 5, "glows": false, "radius": 5.0, "foot": 1.2,
		"from": "throne", "what": "twisted teal-and-red stems crowned with salmon caps ridged like plate coral"},
	"cage_lantern": {"family": "lantern tree", "habitat": "flat", "forms": 5, "glows": true, "radius": 3.3, "foot": 3.3,
		"from": "throne", "what": "dark red roots caging a red bulb that glows orange from within"},
	"medusa_cap": {"family": "cap tree", "habitat": "flat", "forms": 5, "glows": true, "radius": 3.0, "foot": 0.6,
		"from": "throne", "what": "a dark red dome over a glowing underside, red tendrils hanging from its rim"},
	"braid_cap": {"family": "cap tree", "habitat": "flat", "forms": 5, "glows": false, "radius": 3.8, "foot": 0.6,
		"from": "throne", "what": "a lilac stem of three braided strands under a violet cap"},
	"glow_cluster": {"family": "ground mat", "habitat": "flat", "forms": 3, "glows": true, "radius": 0.55,
		"from": "throne", "what": "clusters of small mushrooms whose caps glow blue"},
	"gold_pins": {"family": "ground mat", "habitat": "flat", "forms": 3, "glows": true, "radius": 0.35,
		"from": "throne", "what": "tiny glowing gold mushrooms, packed close"},
	"trumpet_cluster": {"family": "ground mat", "habitat": "flat", "forms": 3, "glows": false, "radius": 0.6,
		"from": "throne", "what": "olive trumpet-capped stalks from one knotted base"},
	"teal_cushion": {"family": "ground mat", "habitat": "flat", "forms": 3, "glows": false, "radius": 0.8,
		"from": "throne", "what": "dense blue-green cushions"},
	"bead_cone": {"family": "cap tree", "habitat": "flat", "forms": 5, "glows": false, "radius": 4.0, "foot": 0.8,
		"from": "swhighlands", "what": "a spongy cone-topped cap hung with strings of gold eggs"},
	"pillar_cap": {"family": "cap tree", "habitat": "top", "forms": 5, "glows": true, "radius": 7.0, "foot": 2.5,
		"from": "swhighlands", "what": "a magenta-violet cap on leaning pale pillars, green bulb fruits glowing under it"},
	"tube_shrub": {"family": "shrub", "habitat": "flat", "forms": 3, "glows": false, "radius": 0.5,
		"from": "swhighlands", "what": "a clump of open fungoid tubes, teal to ochre"},
	"cushion_sponge": {"family": "shrub", "habitat": "flat", "forms": 3, "glows": false, "radius": 0.9,
		"from": "swhighlands", "what": "dark green lumpy mounds of a spongy fungoid"},
	# the undergrowth (my_under.gd); the sward itself is a layer of its own (my_grass.gd)
	"hyphal_tuft": {"family": "undergrowth", "habitat": "flat", "forms": 3, "glows": false, "radius": 0.7,
		"what": "a low cushion of white hyphae, fine threads fanning out over the ground from it"},
	"feather_fungus": {"family": "undergrowth", "habitat": "flat", "forms": 3, "glows": false, "radius": 0.75,
		"what": "lilac fronds branching flat, a knee-high fern of fungal flesh"},
	"spore_bracken": {"family": "undergrowth", "habitat": "floor", "forms": 3, "glows": true, "radius": 1.1,
		"what": "olive fronds arching over the canyon floors, each ending in a curled crozier that glows mint"},
}


## The radius a placed plant's base stands on (its 8-point seating ring), scaled by its stage and size.
static func foot(id: String, form: int, s: float) -> float:
	var spec: Dictionary = SPECIES[id]
	var f: float = float(spec.get("foot", float(spec["radius"]) * 0.5)) * s
	if int(spec["forms"]) == 5:
		f *= float(STAGE_K[form])
	return maxf(0.3, f)


static func ids() -> Array:
	var out: Array = SPECIES.keys()
	out.sort()
	return out


static func _rng(id: String, form: int, variant: int) -> RefCounted:
	return KRand.Stream.new(KRand.hash_ints(SEED, [KRand.child(0, id), form, variant]))


## Build one form of a species: a growth stage (0..4) for a cap tree, a variant (0..2) for the rest.
static func make(id: String, form: int, variant := 0) -> Dictionary:
	var r := _rng(id, form, variant)
	var out: Dictionary
	match id:
		"bell_cap_tree": out = _bell_cap_tree(r, form)
		"parasol_cap_tree": out = _parasol_cap_tree(r, form)
		"pagoda_cap_tree": out = _pagoda_cap_tree(r, form)
		"shelf_bracket": out = _shelf_bracket(r, form)
		"shelf_stump": out = _shelf_stump(r, form)
		"lantern_stalk": out = _lantern_stalk(r, form)
		"candle_cluster": out = _candle_cluster(r, form)
		"puffball_cluster": out = _puffball_cluster(r, form)
		"coral_fungus": out = _coral_fungus(r, form)
		"antler_fungus": out = _antler_fungus(r, form)
		"thread_veil": out = _thread_veil(r, form)
		"glow_moss_mat": out = _glow_moss_mat(r, form)
		"cup_cluster": out = _cup_cluster(r, form)
		"mushroom_troop": out = _mushroom_troop(r, form)
		"inkcap_column": out = _inkcap_column(r, form)
		"spore_vent": out = _spore_vent(r, form)
		_:
			if MyUnder.has(id):
				out = MyUnder.build(id, r, form)
			elif MyKin.has(id):
				var spec: Dictionary = SPECIES[id]
				out = MyKin.build(id, r, form, float(STAGE_K[form]) if int(spec["forms"]) == 5 else 1.0)
			else:
				push_error("no species %s" % id)
				return {}
	var mesh: ArrayMesh = out["mesh"]
	var aabb := mesh.get_aabb()
	out["id"] = id
	out["form"] = form
	out["height"] = aabb.end.y
	out["aabb"] = aabb
	if not out.has("glows"):
		out["glows"] = []
	return out


# ------------------------------------------------------------------------------------------------------------------
# Helpers
# ------------------------------------------------------------------------------------------------------------------

static func L(hex: String) -> Color:
	return MyMesh.lin(hex)


## Points along a gently bent stalk from the base to height h, leaning by `lean` metres at the top.
static func _stalk_pts(h: float, n: int, lean: Vector2) -> Array:
	var pts: Array = []
	for i in (n + 1):
		var t := float(i) / float(n)
		pts.append(Vector3(lean.x * t * t, h * t, lean.y * t * t))
	return pts


static func _tapered(n: int, r0: float, r1: float, flare := 0.0) -> Array:
	var out: Array = []
	for i in (n + 1):
		var t := float(i) / float(n)
		out.append(lerpf(r0, r1, t) + flare * pow(1.0 - t, 6.0))
	return out


static func _cols(n: int, c0: Color, c1: Color) -> Array:
	var out: Array = []
	for i in (n + 1):
		out.append(c0.lerp(c1, float(i) / float(n)))
	return out


static func _jit(r: RefCounted, a: float, b: float) -> float:
	return float(r.call("range_f", a, b))


# ------------------------------------------------------------------------------------------------------------------
# Cap trees (five stages)
# ------------------------------------------------------------------------------------------------------------------

static func _bell_cap_tree(r: RefCounted, stage: int) -> Dictionary:
	var k: float = STAGE_K[stage]
	var h := lerpf(1.0, 6.4, k) * _jit(r, 0.9, 1.1)
	var cap_r := lerpf(0.35, 2.2, k)
	var stalk := MyMesh.buf()
	var cap := MyMesh.buf()
	var gill := MyMesh.buf()
	var lean := Vector2(_jit(r, -0.4, 0.4), _jit(r, -0.4, 0.4)) * h * 0.08
	var pts := _stalk_pts(h - cap_r * 0.25, 8, lean)
	MyMesh.tube(stalk, pts, _tapered(8, cap_r * 0.16, cap_r * 0.11, cap_r * 0.18),
			_cols(8, L("#cbbfa8"), L("#e6dccb")), 14, 2.0, 0.35, 8, 0.07, false)
	var top: Vector3 = pts[pts.size() - 1]
	MyMesh.parasol(cap, gill, top, Vector3(lean.x, 6.0, lean.y).normalized(), cap_r, cap_r * 0.95, cap_r * 0.35,
			L("#c9b6ee"), L("#8a68c4"), L("#bff8ff"), L("#3fd8f0"), 24, 7, 10, 0.06)
	MyMesh.stem_into_cap(stalk, top, Vector3(lean.x, 6.0, lean.y), cap_r * 0.11, cap_r * 0.95, L("#e6dccb"))
	# a ring (annulus) under the cap
	MyMesh.ellipsoid(stalk, top + Vector3(0, -cap_r * 0.55, 0), Vector3(cap_r * 0.26, cap_r * 0.05, cap_r * 0.26),
			L("#e8e0d2"), L("#b8ab95"), 14, 4)
	var g := L("#5ff0ff")
	return {"mesh": MyMesh.build([[stalk, MyMesh.body("organic.fungus.stalk", 0.86, Vector2(1, 1))],
			[cap, MyMesh.body("organic.cap.violet", 0.82)], [gill, MyMesh.glow("organic.fungus.gill", g, 2.2)]]),
			"radius": cap_r, "glows": [{"at": top + Vector3(0, -cap_r * 0.3, 0), "colour": g, "energy": 0.6 + k}]}


static func _parasol_cap_tree(r: RefCounted, stage: int) -> Dictionary:
	var k: float = STAGE_K[stage]
	var h := lerpf(1.4, 12.5, k) * _jit(r, 0.9, 1.08)
	var cap_r := lerpf(0.6, 5.4, k)
	var stalk := MyMesh.buf()
	var cap := MyMesh.buf()
	var gill := MyMesh.buf()
	var lean := Vector2(_jit(r, -1.0, 1.0), _jit(r, -1.0, 1.0)) * h * 0.06
	var pts := _stalk_pts(h, 10, lean)
	var r0 := lerpf(0.08, 0.55, k)
	MyMesh.tube(stalk, pts, _tapered(10, r0, r0 * 0.6, r0 * 1.2), _cols(10, L("#a89a80"), L("#ddd2bd")), 16, 3.0,
			0.25, 6, 0.05, false)
	# root buttresses: short arching tubes out from the foot
	var nb := 3 + stage
	for i in nb:
		var a := TAU * float(i) / float(nb) + _jit(r, -0.3, 0.3)
		var d := Vector3(cos(a), 0.0, sin(a))
		var reach := r0 * _jit(r, 2.6, 3.6)
		MyMesh.tube(stalk, [Vector3(0, r0 * 1.6, 0) + d * r0 * 0.3, d * reach * 0.6 + Vector3(0, r0 * 0.5, 0),
				d * reach + Vector3(0, -0.08, 0)], [r0 * 0.42, r0 * 0.3, r0 * 0.14],
				[L("#9c8e74"), L("#8f8169"), L("#7d705b")], 8, 1.0, 0.4)
	var top: Vector3 = pts[pts.size() - 1]
	MyMesh.parasol(cap, gill, top, Vector3(lean.x, 8.0, lean.y).normalized(), cap_r, cap_r * 0.22, cap_r * 0.12,
			L("#9a7a56"), L("#e2cfaa"), L("#e9ffb0"), L("#9be030"), 28, 7, 14, 0.07)
	MyMesh.stem_into_cap(stalk, top, Vector3(lean.x, 8.0, lean.y), r0 * 0.6, cap_r * 0.22, L("#ddd2bd"))
	var g := L("#b8ff5a")
	return {"mesh": MyMesh.build([[stalk, MyMesh.body("organic.fungus.stalk", 0.86, Vector2(1, 1))],
			[cap, MyMesh.body("organic.fungus.cap", 0.84)], [gill, MyMesh.glow("organic.fungus.gill", g, 2.4)]]),
			"radius": cap_r, "glows": [{"at": top + Vector3(0, -0.6, 0), "colour": g, "energy": 0.8 + 1.6 * k}]}


static func _pagoda_cap_tree(r: RefCounted, stage: int) -> Dictionary:
	var k: float = STAGE_K[stage]
	var h := lerpf(2.2, 23.0, k) * _jit(r, 0.92, 1.06)
	var tiers: int = [1, 1, 2, 3, 4][stage]
	var stalk := MyMesh.buf()
	var cap := MyMesh.buf()
	var gill := MyMesh.buf()
	var threads := MyMesh.buf()
	var lean := Vector2(_jit(r, -1.0, 1.0), _jit(r, -1.0, 1.0)) * h * 0.03
	var pts := _stalk_pts(h, 12, lean)
	var r0 := lerpf(0.14, 1.3, k)
	MyMesh.tube(stalk, pts, _tapered(12, r0, r0 * 0.45, r0 * 1.6), _cols(12, L("#8d7a5e"), L("#cdb994")), 20, 4.0,
			0.18, 11, 0.09, false)
	var glows: Array = []
	var g := L("#ffb347")
	var t_col := L("#8ff7e8")
	for tier in tiers:
		# tiers from the top down, each wider than the one above
		var f := 1.0 - float(tier) / float(maxi(1, tiers)) * 0.62
		var at := pts[int(round(12.0 * f))] as Vector3
		var cr := lerpf(0.7, 8.0, k) * lerpf(0.42, 1.0, float(tier) / float(maxi(1, tiers - 1))) if tiers > 1 \
				else lerpf(0.7, 8.0, k) * 0.55
		var up := Vector3(lean.x * 0.2 + _jit(r, -0.08, 0.08), 1.0, lean.y * 0.2 + _jit(r, -0.08, 0.08)).normalized()
		MyMesh.parasol(cap, gill, at, up, cr, cr * 0.3, cr * 0.2, L("#c77a2e"), L("#f0c27a"), L("#fff1c0"),
				L("#ffae3c"), 30, 7, 16, 0.06)
		if tier == 0:
			MyMesh.stem_into_cap(stalk, at, up, r0 * 0.45, cr * 0.3, L("#cdb994"))
		glows.append({"at": at + Vector3(0, -cr * 0.15, 0), "colour": g, "energy": 1.0 + 2.0 * k})
		# threads from the rim of every tier but the topmost (a veteran's lowest rims carry the longest)
		if tier > 0 and stage >= 2:
			var n := 10 + tier * 6
			for i in n:
				var a := TAU * float(i) / float(n) + _jit(r, -0.2, 0.2)
				var rim := at + Vector3(cos(a), 0.0, sin(a)) * cr * 0.88 + Vector3(0, -cr * 0.22, 0)
				MyMesh.veil(threads, rim, _jit(r, 1.5, 4.0) * k * float(tier) * 0.7 + 1.0, _jit(r, 0.04, 0.08), a,
						t_col, t_col * Color(1, 1, 1, 0.6), false)
	# buttress roots
	for i in 5 + stage:
		var a := TAU * float(i) / float(5 + stage) + _jit(r, -0.25, 0.25)
		var d := Vector3(cos(a), 0.0, sin(a))
		var reach := r0 * _jit(r, 2.8, 4.2)
		MyMesh.tube(stalk, [Vector3(0, r0 * 2.2, 0) + d * r0 * 0.2, d * reach * 0.55 + Vector3(0, r0 * 0.7, 0),
				d * reach + Vector3(0, -0.12, 0)], [r0 * 0.5, r0 * 0.34, r0 * 0.12],
				[L("#7f6c52"), L("#75634b"), L("#655540")], 10, 1.5, 0.3)
	var parts := [[stalk, MyMesh.body("organic.fungus.stalk", 0.86)], [cap, MyMesh.body("organic.cap.orange", 0.84)],
			[gill, MyMesh.glow("organic.fungus.gill", g, 2.6)]]
	if not (threads["idx"] as PackedInt32Array).is_empty():
		parts.append([threads, MyMesh.glow("organic.tube.waxy", t_col, 1.4, Vector2.ONE, true)])
	return {"mesh": MyMesh.build(parts), "radius": lerpf(0.7, 8.0, k), "glows": glows}


# ------------------------------------------------------------------------------------------------------------------
# Shelf fungi
# ------------------------------------------------------------------------------------------------------------------

static func _shelf_bracket(r: RefCounted, v: int) -> Dictionary:
	var top := MyMesh.buf()
	var under := MyMesh.buf()
	var n := 3 + v * 2
	var g := L("#7fffd4")
	var glows: Array = []
	for i in n:
		var y := _jit(r, 0.3, 2.6) + float(i) * 0.25
		var x := _jit(r, -0.9, 0.9)
		var rad := _jit(r, 0.25, 0.7)
		var at := Vector3(x, y, 0.02)
		MyMesh.shelf(top, under, at, Vector3(_jit(r, -0.3, 0.3), 0, 1), rad, rad * 0.22, L("#8d7f70"), L("#e7dccb"),
				L("#d9f7ea"))
		if i % 2 == 0:
			glows.append({"at": at + Vector3(0, -0.1, rad * 0.4), "colour": g, "energy": 0.4})
	return {"mesh": MyMesh.build([[top, MyMesh.body("organic.fungus.bracket", 0.84)],
			[under, MyMesh.glow("organic.fungus.leather", g, 1.4)]]), "radius": 1.2, "glows": glows}


static func _shelf_stump(r: RefCounted, v: int) -> Dictionary:
	var wood := MyMesh.buf()
	var top := MyMesh.buf()
	var under := MyMesh.buf()
	var h := _jit(r, 1.4, 3.2)
	var r0 := _jit(r, 0.28, 0.45)
	var pts := _stalk_pts(h, 6, Vector2(_jit(r, -0.2, 0.2), _jit(r, -0.2, 0.2)))
	MyMesh.tube(wood, pts, _tapered(6, r0, r0 * 0.75, r0 * 0.5), _cols(6, L("#6b5a48"), L("#8a7a66")), 14, 2.0, 0.5,
			7, 0.08, true)
	var g := L("#ff9a5a")
	var n := 5 + v * 2
	for i in n:
		var t := _jit(r, 0.18, 0.92)
		var a := _jit(r, 0.0, TAU)
		var d := Vector3(cos(a), 0, sin(a))
		var p := (pts[int(t * 6.0)] as Vector3) + d * r0 * lerpf(1.0, 0.75, t) * 0.92
		var rad := _jit(r, 0.18, 0.42)
		MyMesh.shelf(top, under, p, d, rad, rad * 0.24, L("#7a5a3c"), L("#f2d6a8"), L("#ffd2b0"))
	return {"mesh": MyMesh.build([[wood, MyMesh.body("bark.snag.oyster", 0.88)],
			[top, MyMesh.body("organic.fungus.bracket", 0.84)], [under, MyMesh.glow("organic.fungus.leather", g, 1.1)]]),
			"radius": 1.0, "glows": [{"at": Vector3(0, h * 0.5, 0), "colour": g, "energy": 0.35}]}


# ------------------------------------------------------------------------------------------------------------------
# Stalk lanterns
# ------------------------------------------------------------------------------------------------------------------

static func _lantern_stalk(r: RefCounted, v: int) -> Dictionary:
	var stalk := MyMesh.buf()
	var bulb := MyMesh.buf()
	var h := _jit(r, 2.0, 4.2) + float(v) * 0.4
	var arch := Vector2(_jit(r, -1.0, 1.0), _jit(r, -1.0, 1.0)).normalized() * h * 0.22
	var pts := _stalk_pts(h, 10, arch)
	# the tip droops back down a little: the bulb hangs
	pts.append((pts[10] as Vector3) + Vector3(arch.x, -h * 0.05, arch.y).normalized() * h * 0.08)
	MyMesh.tube(stalk, pts, _tapered(11, 0.05, 0.022, 0.05), _cols(11, L("#8c8070"), L("#cfc4b2")), 8, 1.0, 0.6,
			0, 0.0, false)
	var tip: Vector3 = pts[pts.size() - 1]
	var br := _jit(r, 0.16, 0.26)
	MyMesh.ellipsoid(bulb, tip + Vector3(0, -br * 0.9, 0), Vector3(br, br * 1.3, br), L("#fff6d0"), L("#ffd77a"),
			14, 10, 6, 0.06)
	var g := L("#ffe9a8")
	return {"mesh": MyMesh.build([[stalk, MyMesh.body("organic.fungus.stalk", 0.86)],
			[bulb, MyMesh.glow("organic.cap.porous", g, 3.2)]]), "radius": 0.5,
			"glows": [{"at": tip + Vector3(0, -br, 0), "colour": g, "energy": 0.9}]}


static func _candle_cluster(r: RefCounted, v: int) -> Dictionary:
	var stalk := MyMesh.buf()
	var tips := MyMesh.buf()
	var n := 5 + v * 3
	for i in n:
		var a := _jit(r, 0.0, TAU)
		var d := _jit(r, 0.0, 0.45)
		var base := Vector3(cos(a) * d, 0, sin(a) * d)
		var h := _jit(r, 0.3, 1.2)
		var pts: Array = []
		for j in 5:
			var t := float(j) / 4.0
			pts.append(base + Vector3(cos(a) * t * t * 0.12, h * t, sin(a) * t * t * 0.12))
		MyMesh.tube(stalk, pts, _tapered(4, 0.03, 0.018), _cols(4, L("#6f6457"), L("#d8d0c2")), 6, 1.0, 1.0, 0, 0.0, false)
		MyMesh.ellipsoid(tips, (pts[4] as Vector3) + Vector3(0, 0.03, 0), Vector3(0.028, 0.07, 0.028), L("#f2fbff"),
				L("#9fd8ff"), 8, 5)
	var g := L("#9fd8ff")
	return {"mesh": MyMesh.build([[stalk, MyMesh.body("organic.fungus.stalk", 0.86)],
			[tips, MyMesh.glow("organic.tube.waxy", g, 3.0)]]), "radius": 0.6,
			"glows": [{"at": Vector3(0, 0.8, 0), "colour": g, "energy": 0.35}]}


# ------------------------------------------------------------------------------------------------------------------
# Puffballs, coral and antler
# ------------------------------------------------------------------------------------------------------------------

static func _puffball_cluster(r: RefCounted, v: int) -> Dictionary:
	var body := MyMesh.buf()
	var n := 3 + v * 2
	for i in n:
		var a := _jit(r, 0.0, TAU)
		var d := _jit(r, 0.0, 0.55) * (0.3 if i == 0 else 1.0)
		var rad := _jit(r, 0.12, 0.42) * (1.5 if i == 0 else 1.0)
		MyMesh.ellipsoid(body, Vector3(cos(a) * d, rad * 0.72, sin(a) * d), Vector3(rad, rad * 0.82, rad),
				L("#f3ede0"), L("#bfb49c"), 16, 10, 0, 0.0, rad * 1.6)
	return {"mesh": MyMesh.build([[body, MyMesh.body("organic.cap.porous", 0.88)]]), "radius": 0.8}


static func _branch(B: Dictionary, tips: Dictionary, r: RefCounted, p: Vector3, dir: Vector3, length: float,
		rad: float, depth: int, c0: Color, c1: Color, spread: float) -> void:
	var q := p + dir * length
	var mid := p + dir * length * 0.5 + Vector3(_jit(r, -0.03, 0.03), 0, _jit(r, -0.03, 0.03))
	MyMesh.tube(B, [p, mid, q], [rad, rad * 0.86, rad * 0.72], [c0, c0.lerp(c1, 0.5), c1], 7, 1.0, 1.2, 0, 0.0, depth == 0)
	if depth == 0:
		MyMesh.ellipsoid(tips, q + dir * rad * 0.4, Vector3(rad * 0.9, rad * 1.3, rad * 0.9), Color.WHITE, Color.WHITE, 8, 5)
		return
	for i in 2 + (1 if depth > 1 else 0):
		var side := (MyMesh.frame(dir)[0] as Vector3).rotated(dir, _jit(r, 0.0, TAU))
		var nd := (dir + side * spread + Vector3(0, 0.15, 0)).normalized()
		_branch(B, tips, r, q, nd, length * _jit(r, 0.6, 0.8), rad * 0.72, depth - 1, c1, c1.lightened(0.15), spread)


static func _coral_fungus(r: RefCounted, v: int) -> Dictionary:
	var body := MyMesh.buf()
	var tips := MyMesh.buf()
	for i in 3 + v:
		var a := _jit(r, 0.0, TAU)
		var base := Vector3(cos(a), 0, sin(a)) * _jit(r, 0.0, 0.25) + Vector3(0, -0.04, 0)
		var dir := Vector3(cos(a) * 0.25, 1.0, sin(a) * 0.25).normalized()
		_branch(body, tips, r, base, dir, _jit(r, 0.14, 0.22), 0.05, 3, L("#f2b49a"), L("#ff8a6a"), 0.7)
	var g := L("#ff5fd2")
	return {"mesh": MyMesh.build([[body, MyMesh.body("organic.tube.waxy", 0.84)],
			[tips, MyMesh.glow("organic.tube.waxy", g, 2.6)]]), "radius": 0.6,
			"glows": [{"at": Vector3(0, 0.5, 0), "colour": g, "energy": 0.25}]}


static func _antler_fungus(r: RefCounted, v: int) -> Dictionary:
	var body := MyMesh.buf()
	var tips := MyMesh.buf()
	for i in 4 + v * 2:
		var a := _jit(r, 0.0, TAU)
		var base := Vector3(cos(a), 0, sin(a)) * _jit(r, 0.0, 0.3) + Vector3(0, -0.03, 0)
		var dir := Vector3(cos(a) * 0.3, 1.0, sin(a) * 0.3).normalized()
		_branch(body, tips, r, base, dir, _jit(r, 0.12, 0.2), 0.018, 2, L("#1e1a17"), L("#3a3029"), 0.5)
	var g := L("#f4fff0")
	return {"mesh": MyMesh.build([[body, MyMesh.body("organic.fungus.stalk", 0.86)],
			[tips, MyMesh.glow("organic.cap.porous", g, 2.2)]]), "radius": 0.45}


# ------------------------------------------------------------------------------------------------------------------
# Hanging threads, ground mats, columns, vents
# ------------------------------------------------------------------------------------------------------------------

## Threads hanging from a rim: the origin is the anchor on the rim's edge, the threads fall down -Y in front of the
## wall (+Z out of it), each a little further out than the last.
static func _thread_veil(r: RefCounted, v: int) -> Dictionary:
	var threads := MyMesh.buf()
	var lip := MyMesh.buf()
	var n := 16 + v * 8
	var g := L("#6fffe0")
	# a mycelium cornice grown out over the edge (rooted 0.5 m back on the rim, its lip 1.5 m out), the threads hung
	# from under its lip, clear of the wall below (the walls stand at 75 to 80 degrees)
	MyMesh.shelf(lip, lip, Vector3(0, 0.02, -0.5), Vector3(0, 0, 1), 2.0, 0.3, L("#e8e2d4"), L("#c9bfae"), L("#a99f8c"))
	for i in n:
		var z := _jit(r, LIP_IN, 1.35)
		var half := sqrt(maxf(0.0, 2.0 * 2.0 - (z + 0.5) * (z + 0.5))) * 0.85
		var x := _jit(r, -half, half)
		var drop := _jit(r, 0.55, 1.0) * float([7.2, 9.6, 12.0][v])
		MyMesh.veil(threads, Vector3(x, -0.12, z), drop, _jit(r, 0.03, 0.07), _jit(r, -0.4, 0.4),
				g, g * Color(0.6, 0.8, 0.8), false)
	return {"mesh": MyMesh.build([[lip, MyMesh.body("ground.mycelium.pale", 0.9, Vector2.ONE, true)],
			[threads, MyMesh.glow("organic.tube.waxy", g, 1.6, Vector2.ONE, true)]]), "radius": 1.1,
			"glows": [{"at": Vector3(0, -3.0, 1.1), "colour": g, "energy": 0.4}]}


static func _glow_moss_mat(r: RefCounted, v: int) -> Dictionary:
	var mat := MyMesh.buf()
	var rad := _jit(r, 1.0, 1.6) + float(v) * 0.5
	MyMesh.patch(mat, Vector3.ZERO, rad, 0.07, L("#ffffff"), L("#9aa6b8"), 5 + v, 0.22, 28, 5, 0.6)
	var g := L("#4fb8ff")
	return {"mesh": MyMesh.build([[mat, MyMesh.glow("ground.mushroom.glow", g, 1.2)]]), "radius": rad,
			"glows": [{"at": Vector3(0, 0.3, 0), "colour": g, "energy": 0.3 + 0.1 * v}]}


static func _cup_cluster(r: RefCounted, v: int) -> Dictionary:
	var cups := MyMesh.buf()
	for i in 4 + v * 2:
		var a := _jit(r, 0.0, TAU)
		var d := _jit(r, 0.0, 0.35)
		var base := Vector3(cos(a) * d, -0.01, sin(a) * d)
		var cr := _jit(r, 0.04, 0.09)
		var tilt := Vector3(cos(a) * 0.3, 1.0, sin(a) * 0.3).normalized()
		MyMesh.tube(cups, [base, base + tilt * cr * 0.5, base + tilt * cr * 1.0], [cr * 0.25, cr * 0.85, cr * 1.15],
				[L("#7a1d22"), L("#c8323c"), L("#e8505a")], 12, 1.0, 2.0, 0, 0.0, false)
	return {"mesh": MyMesh.build([[cups, MyMesh.body("organic.fungus.leather", 0.82, Vector2.ONE, true)]]), "radius": 0.45}


static func _mushroom_troop(r: RefCounted, v: int) -> Dictionary:
	var stalk := MyMesh.buf()
	var cap := MyMesh.buf()
	var gill := MyMesh.buf()
	for i in 6 + v * 4:
		var a := _jit(r, 0.0, TAU)
		var d := _jit(r, 0.0, 0.7)
		var base := Vector3(cos(a) * d, 0, sin(a) * d)
		var h := _jit(r, 0.08, 0.34)
		var cr := h * _jit(r, 0.35, 0.6)
		var lean := Vector2(_jit(r, -1, 1), _jit(r, -1, 1)) * h * 0.1
		var pts: Array = []
		for j in 5:
			var t := float(j) / 4.0
			pts.append(base + Vector3(lean.x * t * t, (h - cr * 0.2) * t, lean.y * t * t))
		MyMesh.tube(stalk, pts, _tapered(4, cr * 0.2, cr * 0.15), _cols(4, L("#d8cfbf"), L("#efe8dc")), 7, 1.0, 2.0,
				0, 0.0, false)
		MyMesh.stem_into_cap(stalk, pts[4] as Vector3, Vector3(lean.x, 1.0, lean.y), cr * 0.15, cr * 0.45, L("#efe8dc"))
		MyMesh.parasol(cap, gill, pts[4] as Vector3, Vector3(lean.x, 1.0, lean.y).normalized(), cr, cr * 0.45,
				cr * 0.1, L("#6d4a2e"), L("#c49a6c"), L("#eaffc8"), L("#8fe05a"), 12, 4, 8, 0.05)
	var g := L("#9cff6a")
	return {"mesh": MyMesh.build([[stalk, MyMesh.body("organic.fungus.stalk", 0.86)],
			[cap, MyMesh.body("organic.fungus.cap", 0.84)], [gill, MyMesh.glow("organic.fungus.gill", g, 2.0)]]),
			"radius": 0.8}


static func _inkcap_column(r: RefCounted, v: int) -> Dictionary:
	var body := MyMesh.buf()
	for i in 2 + v:
		var a := _jit(r, 0.0, TAU)
		var d := _jit(r, 0.0, 0.4) * (0.0 if i == 0 else 1.0)
		var h := _jit(r, 1.0, 2.6) * (1.0 if i == 0 else 0.7)
		var cr := h * _jit(r, 0.16, 0.22)
		var base := Vector3(cos(a) * d, 0, sin(a) * d)
		# the stalk inside, the shaggy cap a tall scalloped ellipsoid round it, darkening to ink at its foot
		MyMesh.tube(body, [base, base + Vector3(0, h * 0.4, 0)], [cr * 0.35, cr * 0.32],
				[L("#e9e4da"), L("#f2eee6")], 8, 1.0, 1.0, 0, 0.0, false)
		MyMesh.ellipsoid(body, base + Vector3(0, h * 0.62, 0), Vector3(cr, h * 0.42, cr), L("#f6f2ea"), L("#2a2524"),
				16, 12, 18, 0.07, 2.0)
	return {"mesh": MyMesh.build([[body, MyMesh.body("organic.fungus.leather", 0.86, Vector2(1, 2))]]), "radius": 0.7}


static func _spore_vent(r: RefCounted, v: int) -> Dictionary:
	var mound := MyMesh.buf()
	var mouth := MyMesh.buf()
	var rad := _jit(r, 1.0, 1.5) + 0.2 * float(v)
	MyMesh.patch(mound, Vector3.ZERO, rad, rad * 0.45, L("#8a7c6c"), L("#5e5446"), 6, 0.15, 24, 6, 0.8)
	var ch := rad * _jit(r, 0.6, 1.0)
	var top := Vector3(0, rad * 0.4 + ch, 0)
	MyMesh.tube(mound, [Vector3(0, rad * 0.3, 0), Vector3(0, rad * 0.4 + ch * 0.6, 0), top],
			[rad * 0.42, rad * 0.3, rad * 0.26], [L("#7a6c5c"), L("#8d7e6d"), L("#a29280")], 16, 2.0, 0.6, 9, 0.08, false)
	# the glowing mouth: a shallow cup just inside the rim
	MyMesh.patch(mouth, top + Vector3(0, -0.06, 0), rad * 0.24, -0.08, L("#ffffff"), L("#b58cff"), 3, 0.05, 16, 3, 1.0)
	var g := L("#c38bff")
	return {"mesh": MyMesh.build([[mound, MyMesh.body("organic.fungus.bracket", 0.88)],
			[mouth, MyMesh.glow("organic.cap.porous", g, 3.5)]]), "radius": rad,
			"glows": [{"at": top + Vector3(0, 0.6, 0), "colour": g, "energy": 1.0}], "vent": top}
