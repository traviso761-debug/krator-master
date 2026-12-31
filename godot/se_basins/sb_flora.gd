extends Node3D
## THE SE BASINS' PLANTS AND BOULDERS BETWEEN THE STATIONS (openworld/se-basins/PLAN.md, "flora"). The stations' builders
## (se_basins/sb_sites.gd) plant their own boxes; the open ground between them takes the same kits' species, streamed round the
## eye in 512 m blocks: the Tectonic Basin kit's alien and Yuni species (tectonic_basin/tb_flora.gd, its 5-stage prototypes) in
## the three basins, the Ricochet kit's boreal and alpine species (ricochetpeaks/rp_flora_and_craters.gd) in the crater range,
## and boulders of the kits' own rock sets. The prototypes are the first station looks' (no second build).
##
## Selection is by continuous fields, never by station: the region's polygon (the scale model's, drawn), the REAL height the
## drawn ground stands for (the kits' bands are real heights: drawn = -520 + (real + 520) / sqrt 20), a patch field, and the
## slope. THE CLIFF RULE (the owner, "no trees on cliffs"): no plant where the ground's normal is steeper than the kit's own
## limits (trees n.y >= 0.72, the rest >= 0.56, as rp_flora_and_craters.gd), none in a lake, none in a station's box.
## Placement draws are hashed from (block, index, salt) (core/rand's rule), so a block is the same whenever it is built.

const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const STAGES := ["seedling", "sapling", "juvenile", "mature", "veteran"]
const STAGE_W := [0.14, 0.20, 0.26, 0.28, 0.12]
const BLOCK := 512.0
const R_PLANTS := 1400.0
const R_PLANTS_EXT := 2400.0

static func effective_r_plants() -> float:
	return R_PLANTS if OS.get_cmdline_user_args().has("--old-tree-lod") else R_PLANTS_EXT
const N_PLANTS := 900                  # candidates a block (about one a 290 m2 before the patch, slope and band gates)
const N_ROCKS := 140
const TREE_NY := 0.72
const PLANT_NY := 0.56
const SALT_P := 0x5342464C
const SALT_R := 0x5342524B
const PER_FRAME := 1
## collision (PLAN issue 8): boulders over COL_ROCK_S and tree trunks get bodies, only in the blocks within COLLIDE_R of the eye
## (as krock_stream.gd does for the licensed rocks): the walker cannot pass through them, and the far blocks cost no physics
const COLLIDE_R := 160.0
const COL_ROCK_S := 0.8
const TRUNK_R := 0.22                  # a mature tree's trunk radius at scale 1 (the kits' boreal and basin trees)

## region -> [species, kit ("tb" / "rp"), weight, real height band [lo, hi], tree?]. The bands from the kits' own stations
## (rp: crater floors 3,250-5,100 m, its tree line under the ring rims; tb: the basins' 240-4,430 m, the wirebush high and cold)
const TABLE := {
	"ricochetpeaks": [
		["crater_spruce", "rp", 3.0, [2200.0, 4300.0], true],
		["bowl_larch", "rp", 2.0, [2800.0, 4500.0], true],
		["paper_birch", "rp", 1.2, [1800.0, 3700.0], true],
		["rim_juniper", "rp", 1.6, [2400.0, 4800.0], false],
		["alder_willow", "rp", 1.0, [1800.0, 3900.0], false],
		["bilberry", "rp", 2.0, [2200.0, 4500.0], false],
		["cloudberry", "rp", 1.2, [2600.0, 4700.0], false],
		["fireweed", "rp", 1.0, [1800.0, 4000.0], false],
		["frost_sedge", "rp", 1.6, [3000.0, 5400.0], false],
		["shatter_fern", "rp", 0.8, [2400.0, 4400.0], false],
		["suevite_moss", "rp", 1.4, [3200.0, 5600.0], false],
		["rebound_cushion", "rp", 1.0, [3800.0, 5700.0], false],
		["melt_saxifrage", "rp", 0.8, [4000.0, 5800.0], false],
	],
	"loom-chasms": [
		["cable_anchor_rosette", "tb", 2.0, [600.0, 4600.0], false],
		["cable_epiphyte_cluster", "tb", 1.2, [600.0, 4200.0], false],
		["slot_shade_drape", "tb", 1.0, [200.0, 3600.0], false],
		["frost_wax_wirebush", "tb", 1.2, [3200.0, 5400.0], false],
		["yuni_homestead_tree", "tb", 0.25, [1200.0, 2600.0], true],
	],
	"siphon-pits": [                    # (the woolly siphon only in the pits, PIT_UNDER: the owner, 2026-12-23)
		["fumarole_broodcone", "tb", 1.0, [-400.0, 4200.0], false],
		["wax_cistern_bellows", "tb", 1.4, [400.0, 4600.0], false],
		["brine_stromatolite", "tb", 0.8, [-800.0, 1600.0], false],
		["frost_wax_wirebush", "tb", 1.4, [3000.0, 5400.0], false],
	],
	"slabfields": [
		["slab_sturzstrom_xeno", "tb", 2.4, [400.0, 4800.0], false],
		["wax_cistern_bellows", "tb", 1.2, [400.0, 4400.0], false],
		["cable_anchor_rosette", "tb", 0.8, [800.0, 4400.0], false],
		["frost_wax_wirebush", "tb", 1.2, [3000.0, 5400.0], false],
		["yuni_homestead_tree", "tb", 0.2, [1200.0, 2600.0], true],
	],
	"": [                               # the skirt round the four (the Stalker ranges, the Bowl's edge): the hardiest of both kits
		["frost_wax_wirebush", "tb", 1.4, [2600.0, 5400.0], false],
		["slab_sturzstrom_xeno", "tb", 1.0, [400.0, 4200.0], false],
		["rim_juniper", "rp", 1.0, [2000.0, 4600.0], false],
		["frost_sedge", "rp", 1.0, [2800.0, 5400.0], false],
	],
}
## region -> [rock set, share of the block's boulders kept]
const ROCKS := {"ricochetpeaks": ["suevite", 1.0], "loom-chasms": ["basalt_col", 0.8], "siphon-pits": ["basalt_vesic", 0.9],
	"slabfields": ["basalt_vesic", 1.0], "": ["basalt_col", 0.6]}

var region: RefCounted = null
var lie: RefCounted = null             # the biomes' rules (krator/biome_lie.gd), where the ground is drawn by them (--soils): nothing takes root on their rock and scree
var own_stones := false                # the rock stream strews the rules' own field stones (krator/rocks): the boulders and clasts made here stay away
var keep: Array = []                   # Rect2, scene frame: the stations' boxes
var tb_protos: Dictionary = {}         # "species:stage" -> Mesh (tb_flora.gd)
var rp_protos: Dictionary = {}         # species -> Array of 5 Mesh (rp_flora_and_craters.gd)
var rock_meshes: Dictionary = {}       # set -> Array of ArrayMesh
var blocks := {}                       # Vector2i -> Node3D
var records := {}                      # Vector2i -> {plants, trees, rocks, cliff, lake, keep, by_species, worst_tree_ny, worst_plant_ny}
var _queue: Array = []
var _eye := Vector2(INF, INF)
var stats := {"blocks": 0, "plants": 0, "trees": 0, "rocks": 0, "build_ms": 0.0}
var bodies := {}                       # Vector2i -> StaticBody3D (the blocks near the eye)
var _hull := {}                        # Mesh -> PackedVector3Array (its vertices, for a convex hull per instance)
var _col_eye := Vector2(INF, INF)
var on := true
## THE MAARS' MICROCLIMATE AND THE ALIEN GRASS (the owner, 2026-12-22). The pits (se_basins_open.gd _set_pits): each
## {station, at, floor_r, rim_r, floor_y, plain_y}. Their floors, sheltered and damp, take a dense understory of the Siphon
## Pits' own low species and three alien grasses; the open basins a sparse sprinkle of the grasses. Pit plants are kept apart
## from the between-station records (R["pit_inst"]): they stand inside the stations' boxes, under their own builder's pieces
var pits: Array = []
var tufts: Dictionary = {}              # name -> ArrayMesh (procedural, _tuft)
const N_PIT := 4400                     # candidates a block that a pit floor covers
const N_OPEN_TUFT := 700
const N_CLASTS := 900                   # small stones a block of open basin ground                # candidates a block of open basin ground
const SALT_G := 0x53424754
const PIT_UNDER := [["woolly_siphon", 2.0], ["wax_cistern_bellows", 1.6], ["fumarole_broodcone", 0.6], ["brine_stromatolite", 0.5]]
## name -> [blades, height m, width m, base colour, tip colour (sRGB), spread]
const TUFT_SPEC := {
	"goldwire": [16, 0.55, 0.05, Color(0.30, 0.34, 0.08), Color(0.86, 0.80, 0.22), 0.55],
	"rusttip": [12, 0.70, 0.06, Color(0.26, 0.40, 0.12), Color(0.78, 0.34, 0.14), 0.40],
	"tealfan": [10, 0.45, 0.09, Color(0.10, 0.32, 0.27), Color(0.62, 0.82, 0.62), 0.75],
}


func setup(p_region: RefCounted, p_keep: Array, tb_look: Node3D, rp_look: Node3D) -> void:
	region = p_region
	keep = p_keep
	if tb_look != null:
		tb_protos = tb_look.get("_flora_protos")
		var pm: Dictionary = tb_look.get("_pbr_mats")
		for k: String in ["basalt_col", "basalt_vesic"]:
			if pm.get(k) is Material:
				rock_meshes[k] = _rocks(pm[k], k.hash())
		# red scoria (the owner's references, 2026-12-22): the vesicular basalt's own maps, oxidised red
		if pm.get("basalt_vesic") is BaseMaterial3D:
			var sm := (pm["basalt_vesic"] as BaseMaterial3D).duplicate() as BaseMaterial3D
			sm.albedo_color = sm.albedo_color * Color(1.3, 0.55, 0.42)
			rock_meshes["scoria"] = _rocks(sm, 0x53434F)
	if rp_look != null:
		rp_protos = rp_look.get("_flora_protos")
		var mt: Dictionary = rp_look.get("_mats")
		if mt.get("suevite_rock") is Material:
			rock_meshes["suevite"] = _rocks(mt["suevite_rock"], 0x5355)
	for a in OS.get_cmdline_user_args():
		if a == "--no-se-flora":
			on = false
	for nm: String in TUFT_SPEC.keys():
		tufts[nm] = _tuft(nm, TUFT_SPEC[nm])
		tufts[nm + "_c"] = _tuft(nm, TUFT_SPEC[nm], 4)


func set_pits(p: Array) -> void:
	pits = p
	# blocks built before the pits were known are rebuilt
	for k: Vector2i in blocks.keys():
		(blocks[k] as Node3D).queue_free()
	blocks.clear()
	records.clear()
	_eye = Vector2(INF, INF)


## an alien grass tuft: blades as tapered three-segment strips arching out from the root, coloured base to tip, both sides
## drawn; base at y = 0
## n_c tussocks in a clump of about a metre and a half (the pits' floors: 4; the open basins' sprinkle: 1)
static func _tuft(nm: String, spec: Array, n_c: int = 1) -> ArrayMesh:
	var n_b: int = spec[0]
	var ht: float = spec[1]
	var wd: float = spec[2]
	var c0: Color = spec[3]
	var c1: Color = spec[4]
	var spread: float = spec[5]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var salt := nm.hash()
	for bb: int in n_b * n_c:
		var b := bb % n_b
		var ci := bb / n_b
		var ca := TAU * KRand.unit(KRand._hash3(salt, ci, 7, 0x72))
		var cr := 0.0 if ci == 0 else 0.45 + 0.35 * KRand.unit(KRand._hash3(salt, ci, 8, 0x72))
		var co := Vector3(cos(ca) * cr, 0.0, sin(ca) * cr)
		var cs := 1.0 if ci == 0 else 0.6 + 0.35 * KRand.unit(KRand._hash3(salt, ci, 9, 0x72))
		var a := TAU * (float(b) + 0.5 * KRand.unit(KRand._hash3(salt, b, 1, 0x71))) / float(n_b)
		var lean := spread * (0.45 + 0.55 * KRand.unit(KRand._hash3(salt, b, 2, 0x71)))
		var hb := ht * (0.6 + 0.4 * KRand.unit(KRand._hash3(salt, b, 3, 0x71)))
		var dir := Vector3(cos(a), 0.0, sin(a))
		var side := Vector3(-sin(a), 0.0, cos(a))
		var r0 := 0.03 * KRand.unit(KRand._hash3(salt, b, 4, 0x71))
		var pts: Array = []
		for k: int in 4:
			var t := float(k) / 3.0
			pts.append(co + (dir * (r0 + lean * hb * t * t) + Vector3.UP * hb * (t - 0.18 * lean * t * t * t)) * cs)
		for k: int in 3:
			var w0 := wd * (1.0 - float(k) / 3.0) * 0.5
			var w1 := wd * (1.0 - float(k + 1) / 3.0) * 0.5
			var p0: Vector3 = pts[k]
			var p1: Vector3 = pts[k + 1]
			var q := [p0 - side * w0, p0 + side * w0, p1 + side * w1, p1 - side * w1]
			var cc := [c0.lerp(c1, float(k) / 3.0), c0.lerp(c1, float(k) / 3.0), c0.lerp(c1, float(k + 1) / 3.0), c0.lerp(c1, float(k + 1) / 3.0)]
			var nrm := (dir * 0.35 + Vector3.UP).normalized()
			for tri: Array in [[0, 1, 2], [0, 2, 3]]:
				for vi: int in tri:
					st.set_color(cc[vi])
					st.set_normal(nrm)
					st.add_vertex(q[vi])
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://se_basins/sb_tuft.gdshader")
	st.set_material(mat)
	return st.commit()


## the pit whose floor (with its sheltered lower walls) covers a scene point, else {}
func _pit_at(x: float, z: float, h: float) -> Dictionary:
	for P_v: Variant in pits:
		var P: Dictionary = P_v
		var d := Vector2(x, z).distance_to(P["at"])
		if d < float(P["floor_r"]) * 1.12 and h < float(P["floor_y"]) + 0.22 * (float(P["plain_y"]) - float(P["floor_y"])):
			return P
	return {}


## the block's centre in one of the three basins (or the skirt), not Ricochet
func rid_block_basin(org: Vector2) -> bool:
	return str(region.call("region_of", org.x + BLOCK * 0.5, org.y + BLOCK * 0.5)) != "ricochetpeaks"


func _pit_near_block(org: Vector2) -> bool:
	var r := Rect2(org, Vector2(BLOCK, BLOCK))
	for P_v: Variant in pits:
		var P: Dictionary = P_v
		var c: Vector2 = P["at"]
		var q := Vector2(clampf(c.x, r.position.x, r.end.x), clampf(c.y, r.position.y, r.end.y))
		if q.distance_to(c) < float(P["floor_r"]) * 1.15:
			return true
	return false


## four clasts a set. Not OrganicLoft's bevelled block: its superellipsoid is smooth, and on the open floor at 1 to 4 m it
## read as dark rounded lumps (the first GPU batch, Slabfields foot). A basalt clast is broken stone: a coarse sphere
## jittered per vertex, flattened, every face flat-shaded so the sun picks out its facets
static func _rocks(mat: Material, salt: int) -> Array:
	var out: Array = []
	for i: int in 4:
		var ex: Vector3 = [Vector3(1.0, 0.62, 0.84), Vector3(1.0, 0.44, 0.92), Vector3(0.82, 0.78, 0.74), Vector3(1.0, 0.36, 0.66)][i]
		out.append(_clast(ex, mat, salt + 17 * i))
	return out


## a faceted clast, base at y = 0, extents ex (metres), flat-shaded
static func _clast(ex: Vector3, mat: Material, salt: int) -> ArrayMesh:
	var n_az := 7
	var n_el := 5
	var g: Array = []
	for ie: int in n_el + 1:
		var phi := (float(ie) / float(n_el) - 0.5) * PI
		var row: Array = []
		for ia: int in n_az:
			var th := (float(ia) + 0.5 * float(ie % 2)) / float(n_az) * TAU
			var j := 0.0 if ie == 0 or ie == n_el else 1.0
			var r := 1.0 + j * (KRand.unit(KRand._hash3(salt, ie, ia, 0xC1)) - 0.5) * 0.42
			var p := Vector3(cos(phi) * cos(th) * r, sin(phi), cos(phi) * sin(th) * r)
			# a flat bed underneath: the lower third squashed up towards the base (it sits, it does not balance)
			p.y = maxf(p.y, -0.55 + 0.25 * p.y)
			row.append(Vector3(p.x * ex.x * 0.5, (p.y + 0.7) / 1.7 * ex.y, p.z * ex.z * 0.5))
		g.append(row)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for ie: int in n_el:
		for ia: int in n_az:
			var a: Vector3 = g[ie][ia]
			var b: Vector3 = g[ie][(ia + 1) % n_az]
			var c: Vector3 = g[ie + 1][ia]
			var d: Vector3 = g[ie + 1][(ia + 1) % n_az]
			# clockwise seen from outside (Vulkan front faces: godot/CLAUDE.md rule 3)
			for t: Array in [[a, b, c], [b, d, c]]:
				for v: Vector3 in t:
					st.set_uv(Vector2(v.x + v.y * 0.37, v.z - v.y * 0.29) * 0.5)
					st.add_vertex(v)
	st.generate_normals()
	st.set_material(mat)
	return st.commit()


## bodies for the blocks within COLLIDE_R of the eye, freed for the rest: a convex hull per boulder (its mesh's points through
## its transform, the scale baked in: a CollisionShape3D must not be scaled unevenly), a cylinder per trunk
func _collide(e: Vector2) -> void:
	if e.distance_to(_col_eye) < 24.0:
		return
	_col_eye = e
	for k: Vector2i in bodies.keys():
		var r := Rect2(k.x * BLOCK, k.y * BLOCK, BLOCK, BLOCK)
		var q := Vector2(clampf(e.x, r.position.x, r.end.x), clampf(e.y, r.position.y, r.end.y))
		if q.distance_to(e) > COLLIDE_R * 1.25 or not blocks.has(k):
			var b := bodies[k] as StaticBody3D
			if b != null and is_instance_valid(b):
				b.queue_free()
			bodies.erase(k)
	for k: Vector2i in blocks.keys():
		if bodies.has(k) or not records.has(k):
			continue
		var r := Rect2(k.x * BLOCK, k.y * BLOCK, BLOCK, BLOCK)
		var q := Vector2(clampf(e.x, r.position.x, r.end.x), clampf(e.y, r.position.y, r.end.y))
		if q.distance_to(e) > COLLIDE_R:
			continue
		var body := StaticBody3D.new()
		body.name = "Collide"
		for c: Array in (records[k] as Dictionary).get("col", []):
			var cs := CollisionShape3D.new()
			var xf: Transform3D = c[1]
			if c[0] == "hull":
				var m: Mesh = c[2]
				if not _hull.has(m):
					var pts := PackedVector3Array()
					for si: int in m.get_surface_count():
						pts.append_array(m.surface_get_arrays(si)[Mesh.ARRAY_VERTEX])
					_hull[m] = pts
				var src: PackedVector3Array = _hull[m]
				var pts2 := PackedVector3Array()
				pts2.resize(src.size())
				for pi: int in src.size():
					pts2[pi] = xf.basis * src[pi]
				var sh := ConvexPolygonShape3D.new()
				sh.points = pts2
				cs.shape = sh
				cs.position = xf.origin
			else:
				var cy := CylinderShape3D.new()
				cy.radius = maxf(float(c[2]), 0.08)
				cy.height = clampf(float(c[3]) * 0.45, 1.6, 9.0)
				cs.shape = cy
				cs.position = xf.origin + Vector3(0.0, cy.height * 0.5, 0.0)
			body.add_child(cs)
		(blocks[k] as Node3D).add_child(body)
		bodies[k] = body


func stale() -> bool:
	return not _queue.is_empty()


## the eye moved (scene frame): the blocks within reach wanted, the rest dropped
func update(eye_scene: Vector3) -> void:
	if not on or region == null:
		return
	var e := Vector2(eye_scene.x, eye_scene.z)
	if e.distance_to(_eye) > BLOCK * 0.25:
		_eye = e
		_want(e)
	var n := 0
	while not _queue.is_empty() and n < PER_FRAME:
		_build(_queue.pop_front())
		n += 1
	_collide(e)


## whether there is soil to root in at a place whose normal stands `up` high: always, or by the biomes' rules as much as they have there
func _soil(k: Vector2i, i: int, salt: int, x: float, z: float, h: float, up: float) -> bool:
	return lie == null or _u(k.x, k.y, i, salt) < (lie.call("stand", x, z, h, up) as Vector2).x


## every wanted block built now (a shot's jump, a test)
func settle(eye_scene: Vector3) -> void:
	if not on or region == null:
		return
	_eye = Vector2(eye_scene.x, eye_scene.z)
	_want(_eye)
	while not _queue.is_empty():
		_build(_queue.pop_front())
	_col_eye = Vector2(INF, INF)
	_collide(_eye)


func _want(e: Vector2) -> void:
	var want := {}
	var lst: Array = []
	var rp := effective_r_plants()
	for bz in range(floori((e.y - rp) / BLOCK), floori((e.y + rp) / BLOCK) + 1):
		for bx in range(floori((e.x - rp) / BLOCK), floori((e.x + rp) / BLOCK) + 1):
			var r := Rect2(bx * BLOCK, bz * BLOCK, BLOCK, BLOCK)
			var q := Vector2(clampf(e.x, r.position.x, r.end.x), clampf(e.y, r.position.y, r.end.y))
			if q.distance_to(e) <= rp:
				var k := Vector2i(bx, bz)
				want[k] = true
				if not blocks.has(k):
					lst.append([r.get_center().distance_to(e), k])
	for k: Vector2i in blocks.keys():
		if not want.has(k):
			(blocks[k] as Node3D).queue_free()
			blocks.erase(k)
			records.erase(k)
			bodies.erase(k)
	lst.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	_queue.clear()
	for it: Array in lst:
		_queue.append(it[1])


func _normal(x: float, z: float) -> Vector3:
	var e := 2.0
	var gx := (float(region.call("height_at", x + e, z)) - float(region.call("height_at", x - e, z))) / (2.0 * e)
	var gz := (float(region.call("height_at", x, z + e)) - float(region.call("height_at", x, z - e))) / (2.0 * e)
	return Vector3(-gx, 1.0, -gz).normalized()


func _wet(x: float, z: float, h: float) -> bool:
	var L: Dictionary = region.call("lake_at", x, z)
	return not L.is_empty() and float(L["level"]) > h - 0.12


func _kept(x: float, z: float) -> bool:
	for r_v: Variant in keep:
		if (r_v as Rect2).has_point(Vector2(x, z)):
			return true
	return false


static func _u(bx: int, bz: int, i: int, salt: int) -> float:
	return KRand.unit(KRand._hash3(bx * 7919 + bz, i, salt, 0x5E))


## the patch field: plants come in drifts (a 260 m hashed value noise, smooth), 0..1
static func _patch(x: float, z: float) -> float:
	var c := 260.0
	var fx := x / c
	var fz := z / c
	var ix := floori(fx)
	var iz := floori(fz)
	var tx := fx - ix
	var tz := fz - iz
	tx = tx * tx * (3.0 - 2.0 * tx)
	tz = tz * tz * (3.0 - 2.0 * tz)
	var a := KRand.unit(KRand._hash3(ix, iz, 0x5041, 3))
	var b := KRand.unit(KRand._hash3(ix + 1, iz, 0x5041, 3))
	var cc := KRand.unit(KRand._hash3(ix, iz + 1, 0x5041, 3))
	var d := KRand.unit(KRand._hash3(ix + 1, iz + 1, 0x5041, 3))
	return lerpf(lerpf(a, b, tx), lerpf(cc, d, tx), tz)


func _mesh_of(sp: String, kit: String, stg: int) -> Mesh:
	if kit == "rp":
		var arr: Variant = rp_protos.get(sp)
		return (arr as Array)[stg] if arr is Array and (arr as Array).size() > stg else null
	return tb_protos.get("%s:%s" % [sp, STAGES[stg]]) as Mesh


func _build(k: Vector2i) -> void:
	var t0 := Time.get_ticks_usec()
	var node := Node3D.new()
	node.name = "SeFlora_%d_%d" % [k.x, k.y]
	var org := Vector2(k.x * BLOCK, k.y * BLOCK)
	node.position = Vector3(org.x, 0.0, org.y)
	add_child(node)
	blocks[k] = node
	var R := {"plants": 0, "trees": 0, "rocks": 0, "cliff": 0, "lake": 0, "keep": 0, "by_species": {},
		"worst_tree_ny": 1.0, "worst_plant_ny": 1.0, "inst": [], "pit_plants": 0, "pit_tufts": 0, "pit_inst": [], "tufts": 0,
		"col": []}
	var by_mesh := {}                   # Mesh -> Array[Transform3D] (block-local)
	for i: int in N_PLANTS:
		var x := org.x + _u(k.x, k.y, i, SALT_P) * BLOCK
		var z := org.y + _u(k.x, k.y, i, SALT_P + 1) * BLOCK
		if _patch(x, z) < 0.38 + 0.5 * _u(k.x, k.y, i, SALT_P + 2):
			continue
		if _kept(x, z):
			R["keep"] += 1
			continue
		var h := float(region.call("height_at", x, z))
		if _wet(x, z, h):
			R["lake"] += 1
			continue
		var rid: String = region.call("region_of", x, z)
		var real := float(region.call("real_of_drawn", h))
		var cand: Array = []
		var wsum := 0.0
		for row_v: Variant in (TABLE.get(rid, TABLE[""]) as Array):
			var row: Array = row_v
			var band: Array = row[3]
			if real < float(band[0]) or real > float(band[1]):
				continue
			# the band's edges thin out over its outer 15%
			var span := float(band[1]) - float(band[0])
			var edge := minf(real - float(band[0]), float(band[1]) - real) / maxf(span * 0.15, 1.0)
			var w := float(row[2]) * clampf(edge, 0.0, 1.0)
			if w > 0.0:
				cand.append([row, w])
				wsum += w
		if cand.is_empty():
			continue
		var pick := _u(k.x, k.y, i, SALT_P + 3) * wsum
		var row2: Array = (cand.back() as Array)[0]
		for c_v: Variant in cand:
			pick -= float((c_v as Array)[1])
			if pick <= 0.0:
				row2 = (c_v as Array)[0]
				break
		var sp: String = row2[0]
		var kit: String = row2[1]
		var tree: bool = row2[4]
		var n := _normal(x, z)
		if n.y < (TREE_NY if tree else PLANT_NY) or not _soil(k, i, SALT_P + 7, x, z, h, n.y):
			R["cliff"] += 1
			continue
		var su := _u(k.x, k.y, i, SALT_P + 4)
		var stg := 4
		var acc := 0.0
		for s_i: int in 5:
			acc += float(STAGE_W[s_i])
			if su <= acc:
				stg = s_i
				break
		var mesh := _mesh_of(sp, kit, stg)
		if mesh == null:
			continue
		var yaw := _u(k.x, k.y, i, SALT_P + 5) * TAU
		var sc := lerpf(0.86, 1.18, _u(k.x, k.y, i, SALT_P + 6))
		var up := Vector3.UP.lerp(n, 0.16 if tree else 0.6).normalized()
		var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
		var rx := up.cross(fwd).normalized()
		var rz := rx.cross(up).normalized()
		var xf := Transform3D(Basis(rx * sc, up * sc, rz * sc), Vector3(x - org.x, h - 0.04, z - org.y))
		if not by_mesh.has(mesh):
			by_mesh[mesh] = []
		(by_mesh[mesh] as Array).append(xf)
		R["plants"] += 1
		if tree:
			R["trees"] += 1
			R["worst_tree_ny"] = minf(float(R["worst_tree_ny"]), n.y)
			if stg >= 2:
				(R["col"] as Array).append(["trunk", xf, sc * TRUNK_R * [0.0, 0.0, 0.55, 1.0, 1.35][stg], mesh.get_aabb().size.y * sc])
		else:
			R["worst_plant_ny"] = minf(float(R["worst_plant_ny"]), n.y)
		(R["by_species"] as Dictionary)[sp] = int((R["by_species"] as Dictionary).get(sp, 0)) + 1
		(R["inst"] as Array).append([x, z, h, tree])
	# the pits' floors: understory and alien grass, thick, inside the stations' boxes (their own record, R["pit_inst"])
	var tuft_mm := {}                   # Mesh -> Array[Transform3D]: drawn to 260 m only
	if _pit_near_block(org):
		for i: int in N_PIT:
			var x := org.x + _u(k.x, k.y, i, SALT_G) * BLOCK
			var z := org.y + _u(k.x, k.y, i, SALT_G + 1) * BLOCK
			var h := float(region.call("height_at", x, z))
			var P := _pit_at(x, z, h)
			if P.is_empty() or _wet(x, z, h):
				continue
			var n := _normal(x, z)
			if n.y < 0.80:
				continue
			var yaw := _u(k.x, k.y, i, SALT_G + 2) * TAU
			var up := Vector3.UP.lerp(n, 0.6).normalized()
			var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
			var rx := up.cross(fwd).normalized()
			var rz := rx.cross(up).normalized()
			var pick := _u(k.x, k.y, i, SALT_G + 3)
			var mesh: Mesh = null
			var sc := 1.0
			var is_tuft := pick < 0.86
			if is_tuft:
				var nm: String = ["goldwire", "goldwire", "rusttip", "tealfan"][int(_u(k.x, k.y, i, SALT_G + 4) * 4.0) % 4]
				mesh = tufts[nm + "_c"]
				sc = lerpf(1.1, 2.4, pow(_u(k.x, k.y, i, SALT_G + 5), 1.5))      # tall alien grass
			else:
				var wsum := 0.0
				for r_v: Variant in PIT_UNDER:
					wsum += float((r_v as Array)[1])
				var w := _u(k.x, k.y, i, SALT_G + 4) * wsum
				var sp: String = PIT_UNDER[0][0]
				for r_v: Variant in PIT_UNDER:
					w -= float((r_v as Array)[1])
					if w <= 0.0:
						sp = (r_v as Array)[0]
						break
				mesh = _mesh_of(sp, "tb", [0, 1, 1, 2, 2, 3][int(_u(k.x, k.y, i, SALT_G + 5) * 6.0) % 6])
				sc = lerpf(0.85, 1.25, _u(k.x, k.y, i, SALT_G + 6))
				(R["by_species"] as Dictionary)[sp] = int((R["by_species"] as Dictionary).get(sp, 0)) + 1
			if mesh == null:
				continue
			var xf := Transform3D(Basis(rx * sc, up * sc, rz * sc), Vector3(x - org.x, h - 0.04, z - org.y))
			var dst := tuft_mm if is_tuft else by_mesh
			if not dst.has(mesh):
				dst[mesh] = []
			(dst[mesh] as Array).append(xf)
			R["pit_plants"] += 1
			if is_tuft:
				R["pit_tufts"] += 1
			(R["pit_inst"] as Array).append([x, z, h, str(P["station"])])
	# the open basins: a sprinkle of the alien grasses in the plants' drifts (not Ricochet, whose sward is its own kit's)
	for i: int in N_OPEN_TUFT:
		var x := org.x + _u(k.x, k.y, i, SALT_G + 9) * BLOCK
		var z := org.y + _u(k.x, k.y, i, SALT_G + 10) * BLOCK
		if _patch(x, z) < 0.30 + 0.6 * _u(k.x, k.y, i, SALT_G + 11) or _kept(x, z):
			continue
		var rid: String = region.call("region_of", x, z)
		if rid == "ricochetpeaks":
			continue
		var h := float(region.call("height_at", x, z))
		if _wet(x, z, h) or float(region.call("real_of_drawn", h)) > 4600.0:
			continue
		var n := _normal(x, z)
		if n.y < 0.80 or not _soil(k, i, SALT_G + 15, x, z, h, n.y):
			continue
		var nm: String = ["goldwire", "rusttip", "rusttip", "tealfan"][int(_u(k.x, k.y, i, SALT_G + 12) * 4.0) % 4]
		var mesh: Mesh = tufts[nm]
		var sc := lerpf(0.7, 1.4, _u(k.x, k.y, i, SALT_G + 13))
		var yaw := _u(k.x, k.y, i, SALT_G + 14) * TAU
		var xf := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(sc, sc, sc)), Vector3(x - org.x, h - 0.03, z - org.y))
		if not tuft_mm.has(mesh):
			tuft_mm[mesh] = []
		(tuft_mm[mesh] as Array).append(xf)
		R["tufts"] += 1
	# the boulders: on the open ground and the talus, more on the steeper ground, half buried
	for i: int in (0 if own_stones else N_ROCKS):
		var x := org.x + _u(k.x, k.y, i, SALT_R) * BLOCK
		var z := org.y + _u(k.x, k.y, i, SALT_R + 1) * BLOCK
		if _kept(x, z):
			continue
		var h := float(region.call("height_at", x, z))
		if _wet(x, z, h):
			continue
		var rid: String = region.call("region_of", x, z)
		var rs: Array = ROCKS.get(rid, ROCKS[""])
		var set_nm: String = rs[0]
		# the basins' flats: a third of their boulders red scoria
		if rid != "ricochetpeaks" and rock_meshes.has("scoria") and _u(k.x, k.y, i, SALT_R + 7) < 0.33:
			set_nm = "scoria"
		var meshes: Array = rock_meshes.get(set_nm, [])
		if meshes.is_empty():
			continue
		var n := _normal(x, z)
		var steep := 1.0 - n.y
		# (the open basins rockier, the owner 2026-12-22: their flats keep 0.45 of the candidates, Ricochet's 0.25)
		var flat0 := 0.25 if rid == "ricochetpeaks" else 0.45
		if _u(k.x, k.y, i, SALT_R + 2) > float(rs[1]) * clampf(flat0 + steep * 2.2, 0.0, 1.0):
			continue
		var m: Mesh = meshes[int(_u(k.x, k.y, i, SALT_R + 3) * meshes.size()) % meshes.size()]
		var s := lerpf(0.5, 3.4 if rid == "ricochetpeaks" else 4.6, pow(_u(k.x, k.y, i, SALT_R + 4), 2.2))
		var yaw := _u(k.x, k.y, i, SALT_R + 5) * TAU
		var up := Vector3.UP.lerp(n, 0.7).normalized()
		var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
		var rx := up.cross(fwd).normalized()
		var rz := rx.cross(up).normalized()
		var sx := s * lerpf(0.8, 1.3, _u(k.x, k.y, i, SALT_R + 6))
		var xf := Transform3D(Basis(rx * sx, up * s, rz * s), Vector3(x - org.x, h - 0.3 * s * 0.62, z - org.y))
		if not by_mesh.has(m):
			by_mesh[m] = []
		(by_mesh[m] as Array).append(xf)
		R["rocks"] += 1
		if s >= COL_ROCK_S:
			(R["col"] as Array).append(["hull", xf, m])
	# the clast field (the references' black and red stones strewn on the flats): 0.15-0.6 m, drawn near the eye with the tufts
	if rid_block_basin(org) and not own_stones:
		for i: int in N_CLASTS:
			var x := org.x + _u(k.x, k.y, i, SALT_R + 20) * BLOCK
			var z := org.y + _u(k.x, k.y, i, SALT_R + 21) * BLOCK
			if _kept(x, z):
				continue
			var h := float(region.call("height_at", x, z))
			if _wet(x, z, h) or not _pit_at(x, z, h).is_empty():
				continue
			var nm2 := "scoria" if _u(k.x, k.y, i, SALT_R + 22) < 0.45 else "basalt_vesic"
			var ms: Array = rock_meshes.get(nm2, [])
			if ms.is_empty():
				continue
			var n := _normal(x, z)
			if n.y < 0.75:
				continue
			var s := lerpf(0.15, 0.95, pow(_u(k.x, k.y, i, SALT_R + 23), 1.6))
			var yaw := _u(k.x, k.y, i, SALT_R + 24) * TAU
			var m: Mesh = ms[int(_u(k.x, k.y, i, SALT_R + 25) * ms.size()) % ms.size()]
			var xf := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(s, s, s)), Vector3(x - org.x, h - 0.12 * s, z - org.y))
			if not tuft_mm.has(m):
				tuft_mm[m] = []
			(tuft_mm[m] as Array).append(xf)
			R["clasts"] = int(R.get("clasts", 0)) + 1
	for mesh: Mesh in by_mesh.keys():
		var xs: Array = by_mesh[mesh]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = xs.size()
		for ii: int in xs.size():
			mm.set_instance_transform(ii, xs[ii])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		node.add_child(mi)
	for mesh: Mesh in tuft_mm.keys():
		var xs: Array = tuft_mm[mesh]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = xs.size()
		for ii: int in xs.size():
			mm.set_instance_transform(ii, xs[ii])
		var mi := MultiMeshInstance3D.new()
		mi.name = "Tufts"
		mi.multimesh = mm
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = 320.0
		mi.visibility_range_end_margin = 40.0
		mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		node.add_child(mi)
	records[k] = R
	stats["blocks"] = blocks.size()
	stats["plants"] = 0
	stats["trees"] = 0
	stats["rocks"] = 0
	for r_v: Variant in records.values():
		stats["plants"] += int((r_v as Dictionary)["plants"])
		stats["trees"] += int((r_v as Dictionary)["trees"])
		stats["rocks"] += int((r_v as Dictionary)["rocks"])
	stats["build_ms"] = float(stats["build_ms"]) + float(Time.get_ticks_usec() - t0) / 1000.0
