## The isle towns' plants inside the town (the owner, 2026-12-13: "we could use more grass and flora inside the city itself").
##   grass   the plan's parks (laid.greens kind "park") swarded whole, and the yards round every building: ground within
##           YARD_M of a lot, clear of every footprint, way and plaza, above the sea; tufts from the open world's sward
##           (krator/world_grass.gd's clump and grass_sward.gdshader), in CHUNK_M chunks faded and culled by distance
##   trees   the Ring Sea isles' own trees (the owner, 2026-12-13: "use real ring sea trees"), grown by the region's flora
##           builder (ring_sea_hyperjungle/rs_flora.gd, the windward-spice-bay roster: coconut-pandanus, breadfruit, the ranj
##           spice tree, the traveller's fan banana) in its growth stages, one mesh a (species, stage): groves in the parks, one
##           behind most houses, shade trees down the avenues and main streets, a shade tree in a broad plaza; each trunk a CylinderShape3D (volumetric, godot/CLAUDE.md rule 3)
## Every place is drawn from a hash of (cell, index, salt), never from a running count. The sampling runs in a worker; the
## nodes go in on the main thread when it is done (`done` true).
extends Node3D

const KGrass := preload("res://krator/world_grass.gd")
const GRASS_SHADER := preload("res://shaders/grass_sward.gdshader")

const GRID := 16.0                  # lookup cells for lots and ways
const GRASS_STEP := 0.95            # a tuft every step (m), jittered
const PARK_KEEP := 0.92
const YARD_KEEP := 0.86
const YARD_M := 5.5                 # yards reach this far round a lot
const LOT_PAD := 0.45               # no grass this near a footprint
const WAY_PAD := 0.35               # nor this near a way's edge
const SEA_CLEAR := 0.7              # nor this near the sea
const CHUNK_M := 48.0
const GRASS_FADE := Vector2(52.0, 72.0)
const TREE_CELL := 160.0
const TREE_VIS := 420.0
const PARK_TREE_M := 8.5            # park groves: one tree per cell this wide, jittered
const YARD_TREE_P := 0.8            # a house's chance of a tree behind it
const STREET_TREE_M := 14.0         # shade trees along the avenues and main streets, both sides, this far apart
const STREET_TREE_SET := 2.6        # standing this far off the way's edge
const PLAZA_TREE_M2 := 140.0        # a plaza this broad gets a shade tree

## species: kit piece, trunk radius and height for the collider, share in parks, share in yards
const RsFlora := preload("res://ring_sea_hyperjungle/rs_flora.gd")
const RsLandforms := preload("res://ring_sea_hyperjungle/rs_materials_and_landforms.gd")

## species -> its builder's height at stage 1.0 (rs_flora.gd: base_h, H_p), palm or hardwood, and the shares by place
const TREES := {
	"ri_coconut_pandanus": {"base_h": 15.5, "palm": true, "park": 0.36, "yard": 0.40, "street": 0.55},
	"ri_breadfruit_clove_coral": {"base_h": 18.0, "palm": false, "park": 0.30, "yard": 0.27, "street": 0.45},
	"th_ranj_spice_tree": {"base_h": 19.0, "palm": false, "park": 0.18, "yard": 0.08, "street": 0.0},
	"hj_travellers_fan_banana": {"base_h": 7.8, "palm": true, "park": 0.16, "yard": 0.25, "street": 0.0},
}
## the stages a place grows (rs_flora.gd STAGES / STAGE_HEIGHT_MULT), with their shares
const STAGE_MIX := {
	"park": [["juvenile", 0.30], ["mature", 0.45], ["veteran", 0.25]],
	"yard": [["sapling", 0.25], ["juvenile", 0.40], ["mature", 0.35]],
	"street": [["juvenile", 0.45], ["mature", 0.55]],
	"plaza": [["veteran", 1.0]],
}
static var _protos := {}                 # "species@stage" -> ArrayMesh, built once a run
static var _rs_mats := {}
static var _rs_tex := {}

var host: Node = null
var stats := {"grass_tufts": 0, "grass_chunks": 0, "trees": 0, "park_trees": 0, "yard_trees": 0, "plaza_trees": 0,
	"street_trees": 0, "tree_in_lot": 0, "tree_on_way": 0, "ms": 0}
var done := false
var samples := PackedVector3Array()  # every 97th tuft where it was placed (a headless MultiMesh keeps no buffer to read back)

var _laid: Dictionary = {}
var _lots: Array = []
var _lot_grid := {}
var _way_grid := {}
var _plazas: Array = []             # [PackedVector2Array, aabb Rect2]
var _plaza_grid := {}
var _task := -1
var _out := {}
var _t0 := 0


func setup(h: Node, _ground: Variant, _cam: Variant) -> void:
	host = h
	_t0 = Time.get_ticks_msec()
	var town: RefCounted = host.get("town")
	_laid = town.get("laid")
	_lots = town.call("_plan_lots")
	_index()
	KratorGroundLayers.ensure_s4()
	_task = WorkerThreadPool.add_task(_work)
	set_process(true)


func _process(_dt: float) -> void:
	if _task < 0 or not WorkerThreadPool.is_task_completed(_task):
		return
	WorkerThreadPool.wait_for_task_completion(_task)
	_task = -1
	_place()
	done = true
	stats["ms"] = Time.get_ticks_msec() - _t0
	set_process(false)


## for tests: wait for the worker and put everything in now
func finish_now() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		_place()
		done = true
		stats["ms"] = Time.get_ticks_msec() - _t0
		set_process(false)


# ------------------------------------------------------------------------------------------------------------ lookups
func _cell(x: float, z: float) -> Vector2i:
	return Vector2i(int(floor(x / GRID)), int(floor(z / GRID)))


func _index() -> void:
	for i in _lots.size():
		var L: Dictionary = _lots[i]
		var r: float = 0.5 * Vector2(float(L["w"]), float(L["d"])).length() + YARD_M
		var c0 := _cell(float(L["x"]) - r, float(L["z"]) - r)
		var c1 := _cell(float(L["x"]) + r, float(L["z"]) + r)
		for cz in range(c0.y, c1.y + 1):
			for cx in range(c0.x, c1.x + 1):
				var k := Vector2i(cx, cz)
				if not _lot_grid.has(k):
					_lot_grid[k] = []
				(_lot_grid[k] as Array).append(i)
	for w_v: Variant in (_laid.get("ways", []) as Array):
		var w: Dictionary = w_v
		var pts: Array = w["pts"]
		var hw: float = float(w.get("w", 5.0)) * 0.5 + 1.0
		for j in pts.size() - 1:
			var a := Vector2(float(pts[j][0]), float(pts[j][1]))
			var b := Vector2(float(pts[j + 1][0]), float(pts[j + 1][1]))
			var seg := [a, b, float(w.get("w", 5.0)) * 0.5]
			var c0 := _cell(minf(a.x, b.x) - hw, minf(a.y, b.y) - hw)
			var c1 := _cell(maxf(a.x, b.x) + hw, maxf(a.y, b.y) + hw)
			for cz in range(c0.y, c1.y + 1):
				for cx in range(c0.x, c1.x + 1):
					var k := Vector2i(cx, cz)
					if not _way_grid.has(k):
						_way_grid[k] = []
					(_way_grid[k] as Array).append(seg)
	for g_v: Variant in (_laid.get("greens", []) as Array):
		var g: Dictionary = g_v
		if str(g.get("kind", "")) != "plaza":
			continue
		var poly := _poly(g["poly"])
		var bb := _bbox(poly)
		var pi := _plazas.size()
		_plazas.append(poly)
		var c0 := _cell(bb.position.x, bb.position.y)
		var c1 := _cell(bb.end.x, bb.end.y)
		for cz in range(c0.y, c1.y + 1):
			for cx in range(c0.x, c1.x + 1):
				var k := Vector2i(cx, cz)
				if not _plaza_grid.has(k):
					_plaza_grid[k] = []
				(_plaza_grid[k] as Array).append(pi)


static func _poly(a: Array) -> PackedVector2Array:
	var p := PackedVector2Array()
	for q: Array in a:
		p.append(Vector2(float(q[0]), float(q[1])))
	return p


static func _bbox(p: PackedVector2Array) -> Rect2:
	var r := Rect2(p[0], Vector2.ZERO)
	for q in p:
		r = r.expand(q)
	return r


func _in_lot(x: float, z: float, pad: float) -> bool:
	for i: int in (_lot_grid.get(_cell(x, z), []) as Array):
		var L: Dictionary = _lots[i]
		var dx: float = x - float(L["x"])
		var dz: float = z - float(L["z"])
		var ry: float = float(L["ry"])
		var u: float = dx * cos(ry) - dz * sin(ry)
		var v: float = dx * sin(ry) + dz * cos(ry)
		if absf(u) <= float(L["w"]) * 0.5 + pad and absf(v) <= float(L["d"]) * 0.5 + pad:
			return true
	return false


func _on_way(x: float, z: float, pad: float) -> bool:
	var p := Vector2(x, z)
	for s: Array in (_way_grid.get(_cell(x, z), []) as Array):
		var q := Geometry2D.get_closest_point_to_segment(p, s[0], s[1])
		if p.distance_to(q) <= float(s[2]) + pad:
			return true
	return false


func _in_plaza(x: float, z: float) -> bool:
	for pi: int in (_plaza_grid.get(_cell(x, z), []) as Array):
		if Geometry2D.is_point_in_polygon(Vector2(x, z), _plazas[pi]):
			return true
	return false


func _ground(x: float, z: float) -> float:
	return float(host.call("height_at", x, z))


func _clear(x: float, z: float, lot_pad: float, way_pad: float) -> bool:
	return not _in_lot(x, z, lot_pad) and not _on_way(x, z, way_pad) and not _in_plaza(x, z)


static func _h(ix: int, iz: int, salt: int) -> float:
	return KGrass._gu01(KGrass._ghash(ix, iz, salt))


# ------------------------------------------------------------------------------------------------------------ the worker
func _work() -> void:
	var tufts := {}                    # chunk Vector2i -> PackedFloat32Array (12 transform + 4 custom per tuft)
	var seen := {}
	var n_tufts := 0
	# the parks, whole
	var parks: Array = []
	var groves: Array = []             # a park whose green is kept open ("trees": false, Kautoa's royal green) has no grove
	for g_v: Variant in (_laid.get("greens", []) as Array):
		var g: Dictionary = g_v
		if str(g.get("kind", "")) == "park":
			parks.append(_poly(g["poly"]))
			groves.append(bool(g.get("trees", true)))
	for poly: PackedVector2Array in parks:
		var bb := _bbox(poly)
		for iz in range(int(floor(bb.position.y / GRASS_STEP)), int(ceil(bb.end.y / GRASS_STEP)) + 1):
			for ix in range(int(floor(bb.position.x / GRASS_STEP)), int(ceil(bb.end.x / GRASS_STEP)) + 1):
				var key := Vector2i(ix, iz)
				if seen.has(key):
					continue
				var x := (float(ix) + _h(ix, iz, 11) * 0.9) * GRASS_STEP
				var z := (float(iz) + _h(ix, iz, 12) * 0.9) * GRASS_STEP
				if not Geometry2D.is_point_in_polygon(Vector2(x, z), poly):
					continue
				seen[key] = true
				if _h(ix, iz, 13) > PARK_KEEP or not _clear(x, z, LOT_PAD, WAY_PAD):
					continue
				if _tuft(tufts, ix, iz, x, z, 1.0):
					n_tufts += 1
	# the yards round every lot
	for L_v: Variant in _lots:
		var L: Dictionary = L_v
		var r: float = 0.5 * Vector2(float(L["w"]), float(L["d"])).length() + YARD_M
		var lx: float = float(L["x"])
		var lz: float = float(L["z"])
		for iz in range(int(floor((lz - r) / GRASS_STEP)), int(ceil((lz + r) / GRASS_STEP)) + 1):
			for ix in range(int(floor((lx - r) / GRASS_STEP)), int(ceil((lx + r) / GRASS_STEP)) + 1):
				var key2 := Vector2i(ix, iz)
				if seen.has(key2):
					continue
				var x2 := (float(ix) + _h(ix, iz, 11) * 0.9) * GRASS_STEP
				var z2 := (float(iz) + _h(ix, iz, 12) * 0.9) * GRASS_STEP
				if Vector2(x2 - lx, z2 - lz).length() > r:
					continue
				seen[key2] = true
				# patchy: a yard is trodden bare in places (a slow noise over the town) and along its edges
				var patch := KGrass._gpatch(x2, z2, 7.0, 21)
				if _h(ix, iz, 14) > YARD_KEEP * (0.55 + 0.6 * patch) or not _clear(x2, z2, LOT_PAD, WAY_PAD):
					continue
				if _tuft(tufts, ix, iz, x2, z2, 0.85):
					n_tufts += 1
	# trees
	var trees := {}                    # species -> Array[Transform3D]
	var n_park := 0
	var n_yard := 0
	var n_plaza := 0
	for pk_i in parks.size():
		if not groves[pk_i]:
			continue
		var poly2: PackedVector2Array = parks[pk_i]
		var bb2 := _bbox(poly2)
		for iz in range(int(floor(bb2.position.y / PARK_TREE_M)), int(ceil(bb2.end.y / PARK_TREE_M)) + 1):
			for ix in range(int(floor(bb2.position.x / PARK_TREE_M)), int(ceil(bb2.end.x / PARK_TREE_M)) + 1):
				var x3 := (float(ix) + 0.15 + _h(ix, iz, 31) * 0.7) * PARK_TREE_M
				var z3 := (float(iz) + 0.15 + _h(ix, iz, 32) * 0.7) * PARK_TREE_M
				if _h(ix, iz, 33) > 0.8 or not Geometry2D.is_point_in_polygon(Vector2(x3, z3), poly2):
					continue
				if _tree(trees, x3, z3, _pick(_h(ix, iz, 34), "park"), _h(ix, iz, 35), _stage(_h(ix, iz, 36), "park")):
					n_park += 1
	for li in _lots.size():
		var L2: Dictionary = _lots[li]
		var key3 := str(L2.get("key", ""))
		if not (key3.begins_with("ie-house") or key3.begins_with("ie-hut") or key3.begins_with("iw-house") or key3.begins_with("iw-hut") or key3.begins_with("is-mod-")):
			continue
		var hx := int(floor(float(L2["x"])))
		var hz := int(floor(float(L2["z"])))
		if _h(hx, hz, 41) > YARD_TREE_P:
			continue
		var ry2: float = float(L2["ry"])
		var fwd := Vector2(sin(ry2), cos(ry2))
		var side := Vector2(fwd.y, -fwd.x)
		var back: float = float(L2["d"]) * 0.5 + 2.2 + _h(hx, hz, 42) * 1.8
		var p := Vector2(float(L2["x"]), float(L2["z"])) - fwd * back + side * (_h(hx, hz, 43) - 0.5) * float(L2["w"]) * 0.8
		if _tree(trees, p.x, p.y, _pick(_h(hx, hz, 44), "yard"), _h(hx, hz, 45), _stage(_h(hx, hz, 46), "yard")):
			n_yard += 1
	# shade trees down the avenues and main streets: a coconut or a breadfruit each side every STREET_TREE_M, where clear
	var n_street := 0
	var wi := 0
	for w_v: Variant in (_laid.get("ways", []) as Array):
		var w: Dictionary = w_v
		wi += 1
		if not (str(w.get("cls", "")) in ["avenue", "main"]):
			continue
		var pts: Array = w["pts"]
		var off: float = float(w.get("w", 5.0)) * 0.5 + STREET_TREE_SET
		var carry := STREET_TREE_M * 0.5
		for j in pts.size() - 1:
			var a3 := Vector2(float(pts[j][0]), float(pts[j][1]))
			var b3 := Vector2(float(pts[j + 1][0]), float(pts[j + 1][1]))
			var seg_len := a3.distance_to(b3)
			if seg_len < 0.5:
				continue
			var dir := (b3 - a3) / seg_len
			var nrm2 := Vector2(-dir.y, dir.x)
			var t := carry
			while t < seg_len:
				for sd: float in [-1.0, 1.0]:
					var q: Vector2 = a3 + dir * t + nrm2 * off * sd
					var u2 := _h(wi * 131 + j, int(t * 10.0) + (0 if sd < 0.0 else 7777), 61)
					if u2 > 0.82:
						continue
					if _tree(trees, q.x, q.y, _pick(u2 / 0.82, "street"), _h(wi, int(t), 62), _stage(_h(wi, int(t), 63), "street")):
						n_street += 1
				t += STREET_TREE_M
			carry = t - seg_len
	for pi2 in _plazas.size():
		var pp: PackedVector2Array = _plazas[pi2]
		var area := 0.0
		var cen := Vector2.ZERO
		for j in pp.size():
			var a2: Vector2 = pp[j - 1]
			var b2: Vector2 = pp[j]
			area += a2.x * b2.y - b2.x * a2.y
			cen += pp[j]
		cen /= float(pp.size())
		if absf(area) * 0.5 < PLAZA_TREE_M2:
			continue
		# the plaza's own ground is kept clear of grass; its shade tree stands in it, so the plaza test is skipped here
		var y := _ground(cen.x, cen.y)
		if y < SEA_CLEAR or _in_lot(cen.x, cen.y, 1.2) or _on_way(cen.x, cen.y, 1.2):
			continue
		var pk := "ri_breadfruit_clove_coral@veteran"
		if not trees.has(pk):
			trees[pk] = []
		(trees[pk] as Array).append(Transform3D(Basis(Vector3.UP, _h(pi2, 7, 51) * TAU), Vector3(cen.x, y - 0.05, cen.y)))
		n_plaza += 1
	_out = {"tufts": tufts, "n_tufts": n_tufts, "trees": trees, "n_park": n_park, "n_yard": n_yard, "n_plaza": n_plaza, "n_street": n_street}


func _tuft(tufts: Dictionary, ix: int, iz: int, x: float, z: float, sc: float) -> bool:
	var y := _ground(x, z)
	if y < SEA_CLEAR:
		return false
	# a slope too steep for a sward is left bare
	if absf(_ground(x + 0.6, z) - y) > 0.55 or absf(_ground(x, z + 0.6) - y) > 0.55:
		return false
	var s := sc * lerpf(1.05, 1.55, _h(ix, iz, 15))
	var b := Basis(Vector3.UP, _h(ix, iz, 16) * TAU).scaled(Vector3(s, s * lerpf(0.8, 1.35, _h(ix, iz, 17)), s))
	var ck := Vector2i(int(floor(x / CHUNK_M)), int(floor(z / CHUNK_M)))
	if not tufts.has(ck):
		tufts[ck] = PackedFloat32Array()
	var buf: PackedFloat32Array = tufts[ck]
	buf.append_array([b.x.x, b.y.x, b.z.x, x, b.x.y, b.y.y, b.z.y, y - 0.03, b.x.z, b.y.z, b.z.z, z])
	if (ix * 31 + iz * 17) % 97 == 0:
		samples.append(Vector3(x, y, z))
	# the root's colour: the isle's red-brown garden soil, a little varied; alpha: eco 0 (lush), the wind phase
	var v := _h(ix, iz, 18)
	buf.append_array([lerpf(0.10, 0.15, v), lerpf(0.08, 0.11, v), 0.045, _h(ix, iz, 19) * 0.999])
	tufts[ck] = buf
	return true


func _pick(u: float, where: String) -> String:
	var acc := 0.0
	for sp: String in TREES.keys():
		acc += float(TREES[sp][where])
		if u <= acc:
			return sp
	return "ri_coconut_pandanus"


static func _stage(u: float, where: String) -> String:
	var acc := 0.0
	for e: Array in (STAGE_MIX[where] as Array):
		acc += float(e[1])
		if u <= acc:
			return str(e[0])
	return str((STAGE_MIX[where] as Array).back()[0])


## a (species, stage)'s trunk: [radius, height] from its builder's own sizes (rs_flora.gd: hardwood r0 = H * 0.052, x1.22 a
## veteran, forking at 0.58 H; a palm's stem r = H * 0.036 x1.25 at the foot, the whole height)
static func trunk(key: String) -> Vector2:
	var parts := key.split("@")
	var t: Dictionary = TREES[parts[0]]
	var H: float = float(t["base_h"]) * float(RsFlora.STAGE_HEIGHT_MULT[parts[1]])
	if bool(t["palm"]):
		return Vector2(maxf(0.05, H * 0.045), H)
	return Vector2(H * 0.052 * (1.22 if parts[1] == "veteran" else 1.0), H * 0.58)


func _tree(trees: Dictionary, x: float, z: float, sp: String, u: float, stage: String) -> bool:
	var key := sp + "@" + stage
	var r: float = trunk(key).x
	var y := _ground(x, z)
	if y < SEA_CLEAR or _in_lot(x, z, r + 0.9) or _on_way(x, z, r + 0.8) or _in_plaza(x, z):
		return false
	var s := lerpf(0.88, 1.12, u)
	if not trees.has(key):
		trees[key] = []
	(trees[key] as Array).append(Transform3D(Basis(Vector3.UP, u * 97.0).scaled(Vector3(s, s, s)), Vector3(x, y - 0.05, z)))
	return true


## the mesh of a (species, stage), grown once by the region's builder with the region's materials
static func proto(key: String) -> ArrayMesh:
	if _protos.has(key):
		return _protos[key]
	if _rs_mats.is_empty():
		var repo := ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
		_rs_mats = RsLandforms.build_all_materials(repo, _rs_tex)
	var parts := key.split("@")
	var st_idx: int = RsFlora.STAGES.find(parts[1])
	var am: ArrayMesh = RsFlora._build_species_stage_mesh(parts[0], parts[1], st_idx, _rs_mats)
	_protos[key] = am
	return am


# ------------------------------------------------------------------------------------------------------------ the nodes
func _place() -> void:
	var gmat := ShaderMaterial.new()
	gmat.shader = GRASS_SHADER
	gmat.set_shader_parameter("fade_in_start", 0.0)
	gmat.set_shader_parameter("fade_in_end", 0.0)
	gmat.set_shader_parameter("fade_start", GRASS_FADE.x)
	gmat.set_shader_parameter("fade_end", GRASS_FADE.y)
	gmat.set_shader_parameter("is_plume_card", false)
	KratorFlora.attach_trample(self, [gmat])   # whoever is in the group k_trampler bends the town's grass
	var gmesh: ArrayMesh = KGrass._build_clump_mesh(12, 0.46, 0.035, 0.24)
	var groot := Node3D.new()
	groot.name = "TownGrass"
	add_child(groot)
	var tufts: Dictionary = _out.get("tufts", {})
	for ck: Vector2i in tufts.keys():
		var buf: PackedFloat32Array = tufts[ck]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = gmesh
		mm.instance_count = buf.size() / 16
		mm.buffer = buf
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "Grass_%d_%d" % [ck.x, ck.y]
		mmi.multimesh = mm
		mmi.material_override = gmat
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.visibility_range_end = GRASS_FADE.y + CHUNK_M * 0.75
		groot.add_child(mmi)
		stats["grass_chunks"] = int(stats["grass_chunks"]) + 1
	stats["grass_tufts"] = int(_out.get("n_tufts", 0))
	# trees: the region's own, one MultiMesh per (species and stage, cell), every surface of its mesh; trunks collide
	var troot := Node3D.new()
	troot.name = "TownTrees"
	add_child(troot)
	var bodies := {}
	var trees: Dictionary = _out.get("trees", {})
	for sp: String in trees.keys():
		var xfs: Array = trees[sp]
		if xfs.is_empty():
			continue
		var cells := {}
		for xf: Transform3D in xfs:
			var ck2 := Vector2i(int(floor(xf.origin.x / TREE_CELL)), int(floor(xf.origin.z / TREE_CELL)))
			if not cells.has(ck2):
				cells[ck2] = []
			(cells[ck2] as Array).append(xf)
			if not bodies.has(ck2):
				var sb := StaticBody3D.new()
				sb.name = "TreeTrunks_%d_%d" % [ck2.x, ck2.y]
				troot.add_child(sb)
				bodies[ck2] = sb
			var cs := CollisionShape3D.new()
			var cyl := CylinderShape3D.new()
			var tk := trunk(sp)
			cyl.radius = tk.x * xf.basis.get_scale().x
			cyl.height = tk.y * xf.basis.get_scale().y
			cs.shape = cyl
			cs.position = xf.origin + Vector3(0.0, cyl.height * 0.5, 0.0)
			(bodies[ck2] as StaticBody3D).add_child(cs)
		stats["trees"] = int(stats["trees"]) + xfs.size()
		var am: ArrayMesh = proto(sp)
		for ck3: Vector2i in cells.keys():
			var list: Array = cells[ck3]
			var mm2 := MultiMesh.new()
			mm2.transform_format = MultiMesh.TRANSFORM_3D
			mm2.mesh = am
			mm2.instance_count = list.size()
			for k in list.size():
				mm2.set_instance_transform(k, list[k])
			var mmi2 := MultiMeshInstance3D.new()
			mmi2.name = "%s_%d_%d" % [sp.replace("@", "_"), ck3.x, ck3.y]
			mmi2.multimesh = mm2
			mmi2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			mmi2.visibility_range_end = TREE_VIS
			troot.add_child(mmi2)
			stats["tree_meshes"] = int(stats.get("tree_meshes", 0)) + 1
	stats["park_trees"] = int(_out.get("n_park", 0))
	stats["yard_trees"] = int(_out.get("n_yard", 0))
	stats["plaza_trees"] = int(_out.get("n_plaza", 0))
	stats["street_trees"] = int(_out.get("n_street", 0))
	_out = {}
