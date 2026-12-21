extends Node3D
## The valley's plants (godot/oidong.gd), the Oidong kit's and the High Rift's whole prototypes: the streamed world's flora
## library (godot/data/world-oidong-highrift/flora: protos.json and its glb, exported by core/export's prepareFloraLib; read
## as krator/world_stream.gd reads it) scattered on a station's ground by its own measures, so the valley reads as a
## Himalayan one: BELTS by the height over the floor and the cold (ground.json's climate carried to each cell's own height),
## the water's edge by the bake's wet field, nothing on a face (the slope) or above the snow.
##   THE WATER'S EDGE   bell-pod willows and jade bamboo along the river and the becks, iris and bamboo shoots under them;
##                      giant lotus standing in the lakes' shallows
##   THE FLOOR          a parkland: open meadow (grass and sky poppies) with groves where a 260 m field gathers them, cherry
##                      and haze blossom, wisteria, paper maple, camphor, a lone sacred fig; boxwood and mist-tea thickets
##   THE FOOTHILLS      the broadleaf forest (to ~1,000 m over the floor): marble birch, maple, camphor, lattice and chalice
##                      trees, moss-ball trees, cloud pines on the spurs, glades in it; ferns under it
##   THE CONIFERS       to the tree line (the cell's mean near 3 C): temple cedar, pagoda fir, stupa tree, cloud pine
##   THE ALPS           above the trees to the snow: alpine cushion and snow lotus, tussock and heath, the standing stones
## Placed by core/rand's hashes (KRand: a cell's seed from its lattice indices, never a draw order), on two lattices round the
## camera: the trees (12 m cells to 1,500 m; whole to 260 m as the hero prototype, the lighter one beyond, thinning with the
## distance and standing a little larger for it) and the ground clusters (5 m cells to 190 m). Computed on a worker thread
## (the ground's baked arrays are read-only) and applied on the main one when the camera has gone 220 m.

const LIB := "res://data/world-oidong-highrift/"
const SEED := 20261201
const TREE_R := 1500.0
const HERO_R := 260.0
const TREE_CELL := 12.0
const UG_R := 190.0
const UG_CELL := 5.0
const MOVE := 220.0
const GLADE_R := 70.0      # the seat stands in the open
const Smp := preload("res://krator/biome_testbed_sampler.gd")
const KRand := preload("res://tests/rand/krand.gd")
const Village := preload("res://oidong/ov_village.gd")

var scene: Node3D = null
var ground: RefCounted = null
var cam: Camera3D = null
var floor_m := 2085.0
var kit := "oidong"       # ground.json's kit: "highrift" is the High Rift's treeless steppe
## the hamlets' footprints (oidong/ov_village.gd plan().boxes) and their centres [x, z, r]: nothing grows in a house
var keep_out: Array = []
var keep_out_near: Array = []
var tree_clear: Array = []   # [x, z, ry, half_x, half_z, margin]: walled grounds (oidong.gd, the monastery) no tree comes near
var snow_m := 4244.0
## THE PLANTED (oidong/ov_village.gd swap_standins): where a kit's stand-in plant stood in a hamlet, one of the valley's
## own species: [x, y, z, kind, height, seed]. An orchard's rows are one species a plot (blossom: cherry or haze blossom),
## its tall trees maple or camphor, a yard's tree a maple, a cherry, a haze blossom or a wisteria, a cypress a temple
## cedar or a pagoda fir, a flower bed the meadow's flowers or boxwood. Each is drawn at the height the stand-in had, a
## little over. They are not the lattice's: the hamlets' keep-out does not apply to them
var planted: Array = []
const PLANT := {"orchard": ["cherry", "hazeblossom"], "shade": ["maple", "camphor"], "tree": ["maple", "cherry", "hazeblossom", "wisteria"],
	"conifer": ["cedar", "pagodafir"], "flowers": ["oid_meadow", "oid_shrub", "oid_meadow"]}
var protos := {}          # pkey -> {H, crown_r, parts}
var by_species := {}      # species -> {"hero": [pkey...], "mid": [pkey...]} (trees), or {"ug": [pkey...]}
var pools := {}           # pkey -> Array of MultiMeshInstance3D
var counts := {"trees": 0, "clusters": 0, "on_faces": 0, "in_water": 0, "planted": 0}
var ready_once := false
var _task := -1
var _res: Dictionary = {}
var _centre := Vector2(INF, INF)


func setup(p_scene: Node3D, p_ground: RefCounted, p_cam: Camera3D) -> bool:
	scene = p_scene
	ground = p_ground
	cam = p_cam
	var m: Dictionary = ground.get("meta")
	floor_m = float(m.get("floor_m", floor_m))
	kit = str(m.get("kit", "oidong"))
	snow_m = float((m.get("climate", {}) as Dictionary).get("snowline_permanent_m", snow_m))
	if not _load_lib():
		return false
	_request(Vector2(cam.global_position.x, cam.global_position.z))
	return true


func _load_lib() -> bool:
	var pjson := _lib_dir() + "flora/protos.json"
	var wjson := _lib_dir() + "flora/world.json"
	# a library exported flat (godot/data/xanadu-flora: protos.json and world.json at its top) has no flora/ folder
	if not FileAccess.file_exists(pjson):
		pjson = _lib_dir() + "protos.json"
		wjson = _lib_dir() + "world.json"
	if not FileAccess.file_exists(pjson) or not FileAccess.file_exists(wjson):
		push_warning("flora: no library at %s" % _lib_dir())
		return false
	var pd: Variant = JSON.parse_string(FileAccess.get_file_as_string(pjson))
	if not (pd is Dictionary):
		return false
	var meta_by_key := {}
	for pr_v: Variant in ((pd as Dictionary)["protos"] as Array):
		var pr: Dictionary = pr_v
		if not _take_proto(pr):
			continue
		var key := str(pr["key"])
		meta_by_key[key] = pr
		var sp := str(pr["species"])
		if not by_species.has(sp):
			by_species[sp] = {"hero": [], "mid": [], "ug": []}
		if key.begins_with("ug|"):
			(by_species[sp]["ug"] as Array).append(key)
		elif str(pr.get("lv", "2")) == "2":
			(by_species[sp]["hero"] as Array).append(key)
		else:
			(by_species[sp]["mid"] as Array).append(key)
	var lib_w := KratorWorld.build(wjson)
	if lib_w == null:
		return false
	var items := lib_w.get_node_or_null("Items")
	if items != null:
		for child in items.get_children():
			if not (child is MultiMeshInstance3D):
				continue
			var mmi := child as MultiMeshInstance3D
			var km: Dictionary = mmi.get_meta("krator", {})
			var nm := str(km.get("name", ""))
			if not nm.begins_with("flora/"):
				continue
			var pkey := nm.get_slice("/", 1)
			var pm: Dictionary = meta_by_key.get(pkey, {})
			if not protos.has(pkey):
				protos[pkey] = {"H": float(pm.get("H", 10.0)), "crown_r": float(pm.get("crownR", 4.0)), "parts": []}
			var mm := mmi.multimesh
			if mm != null and mm.mesh != null:
				(protos[pkey]["parts"] as Array).append({"mesh": mm.mesh, "material": mmi.material_override, "use_colors": mm.use_colors})
	lib_w.free()
	# KLPLANT Oidong / High Rift trees (on by default; KRATOR_LPLANT_OIDONG=0 keeps original; guarded by kit so ev_flora/xa_flora never run this)
	if kit in ["oidong", "highrift"] and not protos.is_empty():
		var lpo_env := OS.get_environment("KRATOR_LPLANT_OIDONG").strip_edges()
		if lpo_env != "0":
			var Swap := load("res://krator/lplant/lplant_swap.gd") as Script
			var sp_list := PackedStringArray(["*"]) if (lpo_env == "" or lpo_env == "1") else lpo_env.split(",", false)
			var lp_keys: PackedStringArray = Swap.call("keys_for", sp_list, "oi.")
			if not lp_keys.is_empty():
				var st: Dictionary = Swap.call("swap_protos", protos, by_species, lp_keys, SEED, "oi.", ["hero", "mid"])
				lplant_stats = st
				print("ov_flora: lplant oidong: %d prototypes of %d species, %d triangles (the kit's were %d) in %.0f ms" % [st["protos"], st["species"], st["tris"], st["kit_tris"], float(st["ms"])])
	return not protos.is_empty()


var lplant_stats := {}


## the flora library's folder (a scene on another kit's library overrides it: godot/erehwon_vale/ev_flora.gd)
func _lib_dir() -> String:
	return LIB


## whether a prototype of the library joins this scene's species (all of them here)
func _take_proto(_pr: Dictionary) -> bool:
	return true


## the height a ground cluster stands at (its ground's, a little in; a cluster on the water takes the water's)
func _cluster_y(_sp: String, _x: float, _z: float, y: float) -> float:
	return y - 0.04


## the species a hamlet's planted stand-ins become, by kind (PLANT here)
func _plant_map() -> Dictionary:
	return PLANT


func _pool(pkey: String) -> Array:
	if pools.has(pkey):
		return pools[pkey]
	var nodes := []
	var hero := pkey.ends_with("|2") or pkey.begins_with("ug|oid_boulder") or pkey.begins_with("ug|oid_stones")
	var pi := 0
	for pt_v: Variant in ((protos.get(pkey, {}) as Dictionary).get("parts", []) as Array):
		var pt: Dictionary = pt_v
		var mmi := MultiMeshInstance3D.new()
		mmi.name = ("Flora_%s_%d" % [pkey.replace("|", "_"), pi]).validate_node_name()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = bool(pt.get("use_colors", false))
		mm.mesh = pt["mesh"]
		mm.instance_count = 0
		mmi.multimesh = mm
		mmi.material_override = pt["material"]
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if hero else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.custom_aabb = AABB(Vector3(-TREE_R, -4000.0, -TREE_R), Vector3(2.0 * TREE_R, 8000.0, 2.0 * TREE_R))
		add_child(mmi)
		nodes.append(mmi)
		pi += 1
	pools[pkey] = nodes
	return nodes


func _slope(x: float, z: float, y: float) -> float:
	var e := 4.0
	var dx := float(ground.call("height_at", x + e, z)) - y
	var dz := float(ground.call("height_at", x, z + e)) - y
	return Vector2(dx, dz).length() / e


## a tree's species at a point, or "": by the belt, the water and the slope (u: the cell's own unit value)
func _tree_species(x: float, z: float, y: float, u: float, u2: float) -> String:
	var sl := _slope(x, z, y)
	if sl > 0.62 or y > snow_m - 250.0 or _in_house(x, z, 0.0):
		return ""
	var L: Dictionary = ground.call("lake_at", x, z)
	if not L.is_empty():
		# the lakes' shallows: giant lotus, in gathered beds
		var depth := float(L["level"]) - y
		if depth > 0.3 and depth < 2.6 and Smp.vnoise2(x / 140.0, z / 140.0, 31) > 0.52 and u < 0.5:
			return "giantlotus"
		return ""
	var wet := float(ground.call("wet_at", x, z))
	if wet > 0.985 or Vector2(x, z).length() < GLADE_R or _in_house(x, z, 3.0) or _in_tree_clear(x, z):
		return ""       # the river's own channel (the bake's wet field is 1 across it), the seat's glade, a hamlet's houses, the walls' clear zone
	if kit == "highrift":
		# THE HIGH RIFT grows no trees (biomes/highrift): a cloud pine or a bell-pod willow by the water, one cell in thirty
		if wet > 0.5 and sl < 0.2 and u < 0.035:
			return "cloudpine" if u2 < 0.6 else "bellpod"
		return ""
	var c: Vector3 = ground.call("clim_at", x, z)
	if c.x >= 0.0 and c.x < 420.0:
		return ""       # bare rock (the Cataract's ledge and cauldron: the bake's rain says so)
	var temp := c.y if c.x >= 0.0 else 11.0 - 0.0065 * (y - floor_m)
	var a := y - floor_m
	var slope_k := 1.0 - smoothstep(0.30, 0.62, sl)
	var grove := 0.6 * Smp.vnoise2(x / 260.0, z / 260.0, 11) + 0.4 * Smp.vnoise2(x / 900.0, z / 900.0, 12)
	if wet > 0.42 and a < 400.0:
		# the water's edge: willows and bamboo, most of the bank open
		if u > 0.16 * slope_k:
			return ""
		return "bellpod" if u2 < 0.55 else ("bamboo" if u2 < 0.9 else "wisteria")
	if a < 110.0 and sl < 0.12:
		# the floor's parkland: groves in the meadow, a lone great tree here and there
		var p := 0.006 + 0.20 * smoothstep(0.62, 0.80, grove)
		if u > p:
			return ""
		if u2 < 0.26:
			return "cherry"
		if u2 < 0.44:
			return "hazeblossom"
		if u2 < 0.58:
			return "maple"
		if u2 < 0.70:
			return "camphor"
		if u2 < 0.80:
			return "wisteria"
		if u2 < 0.88:
			return "cloudpad"
		if u2 < 0.95:
			return "marblebirch"
		return "bodhi"
	if temp > 6.5:
		# the foothills' broadleaf forest, with glades
		var p2 := 0.70 * slope_k * smoothstep(0.22, 0.42, grove) * (1.0 - 0.96 * _clearing(x, z))
		if u > p2:
			return ""
		if u2 < 0.26:
			return "marblebirch"
		if u2 < 0.42:
			return "maple"
		if u2 < 0.56:
			return "camphor"
		if u2 < 0.66:
			return "lattice"
		if u2 < 0.74:
			return "chalice"
		if u2 < 0.82:
			return "mossball"
		if u2 < 0.90:
			return "cherry"
		return "cloudpine"
	if temp > 2.5:
		# the conifers, thinning to the tree line
		var p3 := 0.62 * slope_k * smoothstep(2.5, 4.5, temp) * (0.45 + 0.55 * smoothstep(0.25, 0.5, grove)) * (1.0 - 0.96 * _clearing(x, z))
		if u > p3:
			return ""
		if u2 < 0.36:
			return "cedar"
		if u2 < 0.66:
			return "pagodafir"
		if u2 < 0.84:
			return "cloudpine"
		return "stupa"
	return ""


## how far inside a hamlet's clearing a point is (0 outside, 1 well in): the villagers keep the forest back from the houses
## and the fields, the clearing's edge wandering with the ground (a round hole in a forest reads as a stamp)
func _clearing(x: float, z: float) -> float:
	var g := 0.0
	for c_v: Variant in keep_out_near:
		var c: Array = c_v
		if c.size() < 4:
			continue
		var d := Vector2(x - float(c[0]), z - float(c[1])).length()
		if d > float(c[3]) * 1.3:
			continue
		var r := float(c[3]) * (0.80 + 0.45 * Smp.vnoise2(x / 85.0, z / 85.0, 47))
		g = maxf(g, 1.0 - smoothstep(r * 0.70, r, d))
	return g


## in a walled ground's clear zone (tree_clear: [x, z, ry, half_x, half_z, margin]): no tree within margin of the box,
## the zone's edge wandering a little with the ground so the forest line does not read as a ruled stamp
func _in_tree_clear(x: float, z: float) -> bool:
	for b_v: Variant in tree_clear:
		var b: Array = b_v
		var dx := x - float(b[0])
		var dz := z - float(b[1])
		var r := float(b[2])
		# the box's own frame: Basis(UP, ry) turned back
		var lx := dx * cos(r) - dz * sin(r)
		var lz := dx * sin(r) + dz * cos(r)
		var m := float(b[5]) * (0.85 + 0.3 * Smp.vnoise2(x / 60.0, z / 60.0, 53))
		if absf(lx) < float(b[3]) + m and absf(lz) < float(b[4]) + m:
			return true
	return false


## in a hamlet's footprint (or within `pad` of its houses' boxes, which carry 1.5 m already)
func _in_house(x: float, z: float, _pad: float) -> bool:
	for c_v: Variant in keep_out_near:
		var c: Array = c_v
		if absf(x - float(c[0])) < float(c[2]) and absf(z - float(c[1])) < float(c[2]) and Village.masked(c[4] as Dictionary, x, z):
			return true
	return false


func _cluster_species(x: float, z: float, y: float, u: float, u2: float) -> String:
	if not (ground.call("lake_at", x, z) as Dictionary).is_empty() or y > snow_m or _in_house(x, z, 0.0):
		return ""
	var sl := _slope(x, z, y)
	if sl > 0.7:
		return ""
	var wet := float(ground.call("wet_at", x, z))
	if wet > 0.985:
		return ""
	var c: Vector3 = ground.call("clim_at", x, z)
	if c.x >= 0.0 and c.x < 420.0:
		return "oid_boulder" if u > 0.992 else ""
	var temp := c.y if c.x >= 0.0 else 11.0 - 0.0065 * (y - floor_m)
	var patch := Smp.vnoise2(x / 38.0, z / 38.0, 21)
	if kit == "highrift":
		# the High Rift's floor: tussock and steam heath in drifts, opal cane and sinter by the water, cushions on the cold
		# and the rock, the standing stones
		if wet > 0.42:
			return "hr_warm" if u < 0.30 else ("hr_tussock" if u < 0.42 else "")
		if temp < 2.5 or sl > 0.35:
			return "oid_alp" if u < 0.16 else ("oid_boulder" if u > 0.975 else "")
		if u < 0.26 + 0.22 * smoothstep(0.35, 0.65, patch):
			return "hr_tussock" if u2 < 0.62 else "hr_heath"
		return "oid_stones" if u2 > 0.997 else ("oid_boulder" if u > 0.985 else "")
	if wet > 0.42:
		return "oid_bamboo" if u < 0.20 else ""
	if temp < 2.5:
		if u > 0.30:
			return ""
		return "oid_alp" if u2 < 0.5 else ("hr_tussock" if u2 < 0.8 else ("hr_heath" if u2 < 0.96 else "oid_stones"))
	if sl > 0.35:
		return "oid_boulder" if u < 0.05 else ("oid_fern" if u < 0.16 else "")
	if y - floor_m < 110.0:
		# the meadow: the flowers in drifts, a thicket now and then
		if u < 0.34 * smoothstep(0.42, 0.66, patch):
			return "oid_meadow"
		return "oid_shrub" if u2 < 0.012 else ""
	if u < 0.16:
		return "oid_fern"
	return "oid_shrub" if u < 0.20 else ("oid_boulder" if u > 0.985 else "")


func _xform(arr: PackedFloat32Array, x: float, y: float, z: float, yaw: float, s: float) -> void:
	var c := cos(yaw) * s
	var sn := sin(yaw) * s
	arr.append_array([c, 0.0, sn, x, 0.0, s, 0.0, y, -sn, 0.0, c, z])


func _compute(centre: Vector2) -> Dictionary:
	var out := {}
	var n := {"trees": 0, "clusters": 0, "planted": 0}
	for e_v: Variant in planted:
		var e: Array = e_v
		var x := float(e[0])
		var z := float(e[2])
		var d := Vector2(x - centre.x, z - centre.y).length()
		var kind := str(e[3])
		var list: Array = _plant_map().get(kind, [])
		if list.is_empty() or d > (UG_R if kind == "flowers" else TREE_R):
			continue
		var hp := KRand.cell(SEED + 41, int(round(x * 8.0)), int(round(z * 8.0)))
		# an orchard is one species a plot (its lot's seed); the rest choose their own
		var pick := int(e[5]) if kind in ["orchard", "shade"] else int(KRand.unit(hp) * 997.0)
		var sp := str(list[pick % list.size()])
		if not by_species.has(sp):
			continue
		var keys: Array = by_species[sp]["ug"] if kind == "flowers" else by_species[sp]["hero" if d <= HERO_R else "mid"]
		if keys.is_empty() and kind != "flowers":
			keys = by_species[sp]["hero"]
		if keys.is_empty():
			continue
		var pkey: String = keys[int(KRand.unit(KRand.mix32(hp + 5)) * keys.size()) % keys.size()]
		if not out.has(pkey):
			out[pkey] = PackedFloat32Array()
		var s := 0.55 + 0.2 * KRand.unit(KRand.mix32(hp + 6))
		if kind != "flowers":
			s = clampf(float(e[4]) * (1.1 + 0.25 * KRand.unit(KRand.mix32(hp + 6))) / maxf(float((protos[pkey] as Dictionary)["H"]), 1.0), 0.22, 1.25)
		_xform(out[pkey], x, float(e[1]) - (0.04 if kind == "flowers" else 0.1), z, TAU * KRand.unit(KRand.mix32(hp + 7)), s)
		n["planted"] += 1
	var half := int(TREE_R / TREE_CELL)
	var ci := int(floor(centre.x / TREE_CELL))
	var cj := int(floor(centre.y / TREE_CELL))
	for j in range(cj - half, cj + half + 1):
		for i in range(ci - half, ci + half + 1):
			var h := KRand.cell(SEED + 3, i, j)
			var x := (float(i) + 0.1 + 0.8 * KRand.unit(h)) * TREE_CELL
			var z := (float(j) + 0.1 + 0.8 * KRand.unit(KRand.mix32(h + 1))) * TREE_CELL
			var d := Vector2(x - centre.x, z - centre.y).length()
			if d > TREE_R:
				continue
			# thinning with the distance: all of them to the hero radius, a third at the edge (the survivors a little larger)
			var keep := 1.0 - 0.66 * smoothstep(HERO_R, TREE_R, d)
			var uk := KRand.unit(KRand.mix32(h + 2))
			if uk > keep:
				continue
			var y := float(ground.call("height_at", x, z))
			var sp := _tree_species(x, z, y, KRand.unit(KRand.mix32(h + 3)), KRand.unit(KRand.mix32(h + 4)))
			if sp == "" or not by_species.has(sp):
				continue
			var keys: Array = by_species[sp]["hero" if d <= HERO_R else "mid"]
			if keys.is_empty():
				keys = by_species[sp]["hero"]
			if keys.is_empty():
				continue
			var pkey: String = keys[int(KRand.unit(KRand.mix32(h + 5)) * keys.size()) % keys.size()]
			if not out.has(pkey):
				out[pkey] = PackedFloat32Array()
			var s := (0.62 + 0.40 * KRand.unit(KRand.mix32(h + 6))) * (1.0 + 0.22 * smoothstep(HERO_R, TREE_R, d))
			_xform(out[pkey], x, y - 0.12, z, TAU * KRand.unit(KRand.mix32(h + 7)), s)
			n["trees"] += 1
	half = int(UG_R / UG_CELL)
	ci = int(floor(centre.x / UG_CELL))
	cj = int(floor(centre.y / UG_CELL))
	for j in range(cj - half, cj + half + 1):
		for i in range(ci - half, ci + half + 1):
			var h := KRand.cell(SEED + 19, i, j)
			var x := (float(i) + KRand.unit(h)) * UG_CELL
			var z := (float(j) + KRand.unit(KRand.mix32(h + 1))) * UG_CELL
			if Vector2(x - centre.x, z - centre.y).length() > UG_R:
				continue
			var y := float(ground.call("height_at", x, z))
			var sp := _cluster_species(x, z, y, KRand.unit(KRand.mix32(h + 3)), KRand.unit(KRand.mix32(h + 4)))
			if sp == "" or not by_species.has(sp):
				continue
			var keys: Array = by_species[sp]["ug"]
			if keys.is_empty():
				continue
			var pkey: String = keys[int(KRand.unit(KRand.mix32(h + 5)) * keys.size()) % keys.size()]
			if not out.has(pkey):
				out[pkey] = PackedFloat32Array()
			_xform(out[pkey], x, _cluster_y(sp, x, z, y), z, TAU * KRand.unit(KRand.mix32(h + 7)), 0.85 + 0.4 * KRand.unit(KRand.mix32(h + 6)))
			n["clusters"] += 1
	return {"centre": centre, "pools": out, "n": n}


func _request(centre: Vector2) -> void:
	if _task != -1:
		return
	_task = WorkerThreadPool.add_task(func() -> void: _res = _compute(centre))


func _apply(R: Dictionary) -> void:
	_centre = R["centre"]
	var P: Dictionary = R["pools"]
	for pkey: String in pools.keys():
		if not P.has(pkey):
			for mmi_v: Variant in (pools[pkey] as Array):
				(mmi_v as MultiMeshInstance3D).visible = false
	for pkey: String in P.keys():
		var buf: PackedFloat32Array = P[pkey]
		var cnt := int(buf.size() / 12)
		for mmi_v: Variant in _pool(pkey):
			var mmi := mmi_v as MultiMeshInstance3D
			var mm := mmi.multimesh
			mm.instance_count = cnt
			if mm.use_colors:
				var cb := PackedFloat32Array()
				cb.resize(cnt * 16)
				for k in cnt:
					for q in 12:
						cb[k * 16 + q] = buf[k * 12 + q]
					cb[k * 16 + 12] = 1.0
					cb[k * 16 + 13] = 1.0
					cb[k * 16 + 14] = 1.0
					cb[k * 16 + 15] = 1.0
				mm.buffer = cb
			else:
				mm.buffer = buf
			mmi.position = Vector3.ZERO
			mmi.custom_aabb = AABB(Vector3(_centre.x - TREE_R - 40.0, -3000.0, _centre.y - TREE_R - 40.0), Vector3(2.0 * TREE_R + 80.0, 16000.0, 2.0 * TREE_R + 80.0))
			mmi.visible = cnt > 0
	counts["trees"] = int((R["n"] as Dictionary)["trees"])
	counts["clusters"] = int((R["n"] as Dictionary)["clusters"])
	counts["planted"] = int((R["n"] as Dictionary).get("planted", 0))
	ready_once = true


func _process(_dt: float) -> void:
	if _task != -1:
		if WorkerThreadPool.is_task_completed(_task):
			WorkerThreadPool.wait_for_task_completion(_task)
			_task = -1
			_apply(_res)
		return
	if cam == null:
		return
	var c := Vector2(cam.global_position.x, cam.global_position.z)
	if _centre.x == INF or c.distance_to(_centre) > MOVE:
		_request(c)


## the worker joined (tests, and before the scene frees)
func settle() -> void:
	if _task != -1:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		_apply(_res)


func _exit_tree() -> void:
	if _task != -1:
		preload("res://krator/kworkers.gd").join(_task)
		_task = -1
