extends "res://guari/gu_puna.gd"
## The cloud forest round Tiguantin Viejo (settlements/tiguantin-viejo/PLAN.md, HANDOFF.md step 3):
## Uses the ehighlands kit's own species exported from biomes/ehighlands/dist/ehighlands-floralib.html
## into res://data/flora-lib/ehighlands/ (loaded via KratorWorld.build(world.json), items named
## `flora/<key>/...`, the exact pattern of krator/world_stream.gd `_ensure_flora_lib`).
##   forest (cloud belt) : combed laurels (sp 7) + giant's tree ferns (sp 8) + `fl|cloud` floor patches
##   mixed (mid-upper)   : combed beeches (sp 10) + scattered laurels/firs + `fl|mixed` floor patches
##   taiga (high/misty)  : combed firs (sp 9) + scattered beeches + `fl|taiga` floor patches
##   gully / rocky spur  : ragbarks (sp 4) + `fl|gully` floor patches
## Every tree preserves its giant-facing lean (only subtle yaw jitter) and uses Dual-LOD (lv=2 hero
## within HERO_DIST, lv=1 mid to CANOPY_FAR_R), scattered deterministically by KRand.
## cover_at(x, z) reports the canopy's cover (0..1) for the sward's sampler (tiguantin/tv_sampler.gd).

const LIB_DIR := "res://data/flora-lib/ehighlands"
const TREE_R := 960.0
const TREE_CELL := 14.0
const HERO_DIST := 240.0
## far canopy: TREE_R..CANOPY_FAR_R on a 28 m lattice, lv=1 mid prototypes scaled slightly wider
const CANOPY_FAR_R := 2200.0
const CANOPY_FAR_CELL := 28.0
## floor patches (32 m squares): scattered on a 24 m lattice within FLOOR_R, aligned to terrain normal
const FLOOR_R := 200.0
const FLOOR_CELL := 24.0

const SP_RAGBARK := 4
const SP_LAUREL := 7
const SP_TREEFERN := 8
const SP_FIR := 9
const SP_BEECH := 10
const USED_SPECIES := [SP_RAGBARK, SP_LAUREL, SP_TREEFERN, SP_FIR, SP_BEECH]
const USED_FLOORS := ["cloud", "mixed", "taiga", "gully"]

var counts_forest := {"trees": 0, "under": 0, "by_species": {}}
var _lib_ready := false
var _lib_protos := {}      # pkey -> {"H": float, "crown_r": float, "parts": Array}
var _lib_pools := {}       # pkey -> Array[MultiMeshInstance3D]
var _lib_root: Node3D = null
var _zones := PackedByteArray()
var _zones_n := 0
var _zones_half := 2400.0


func setup(p_scene: Node3D, p_ground: RefCounted, p_cam: Camera3D) -> void:
	super.setup(p_scene, p_ground, p_cam)
	_load_zones()
	_ensure_flora_lib()


func _load_zones() -> void:
	if ground == null:
		return
	var meta: Dictionary = ground.get("meta") if ground.get("meta") is Dictionary else {}
	var tig: Dictionary = meta.get("tiguantin", {})
	var zf := str(tig.get("zones_file", ""))
	if zf == "":
		return
	var p := str(scene.call("_site_data_dir")) + zf
	if not FileAccess.file_exists(p):
		return
	_zones = FileAccess.get_file_as_bytes(p)
	var near_d: Dictionary = meta.get("near", {})
	_zones_n = int(near_d.get("n", 0))
	_zones_half = float(near_d.get("half", 2400.0))


func zone_flags_at(x: float, z: float) -> int:
	if _zones.is_empty() or _zones_n < 2:
		return -1
	if absf(x) > _zones_half or absf(z) > _zones_half:
		return -1
	var u := (x + _zones_half) / (2.0 * _zones_half) * float(_zones_n - 1)
	var v := (z + _zones_half) / (2.0 * _zones_half) * float(_zones_n - 1)
	var i := clampi(int(roundf(u)), 0, _zones_n - 1)
	var j := clampi(int(roundf(v)), 0, _zones_n - 1)
	return int(_zones[j * _zones_n + i])


func _ensure_flora_lib() -> void:
	if _lib_ready:
		return
	_lib_ready = true
	var pjson := LIB_DIR + "/protos.json"
	var wjson := LIB_DIR + "/world.json"
	if not FileAccess.file_exists(pjson) or not FileAccess.file_exists(wjson):
		push_warning("tv_forest: missing ehighlands flora library at " + LIB_DIR)
		return
	var pd = KData.read_json(pjson)
	if not (pd is Dictionary) or not (pd.get("protos") is Array):
		return
	var meta_by_key := {}
	for pr in pd["protos"]:
		if pr is Dictionary and pr.has("key"):
			meta_by_key[str(pr["key"])] = pr
	var lib_w := KratorWorld.build(wjson)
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
			var parts_s := nm.split("/")
			if parts_s.size() < 2:
				continue
			var pkey := str(parts_s[1])
			var pm: Dictionary = meta_by_key.get(pkey, {})
			if not _lib_protos.has(pkey):
				_lib_protos[pkey] = {
					"H": float(pm.get("H", 10.0)),
					"crown_r": float(pm.get("crownR", 4.0)),
					"species": str(pm.get("species", pm.get("profile", pkey))),
					"parts": []
				}
			var mm := mmi.multimesh
			if mm != null and mm.mesh != null:
				(_lib_protos[pkey]["parts"] as Array).append({
					"mesh": mm.mesh,
					"material": mmi.material_override,
					"use_colors": mm.use_colors,
					"krator": km.duplicate()
				})
	lib_w.free()
	_lib_root = Node3D.new()
	_lib_root.name = "EhighFloraLib"
	add_child(_lib_root)
	# pre-create MultiMeshInstance3D pools for the species and floor profiles Viejo uses
	for sp: int in USED_SPECIES:
		for lv: int in [2, 1]:
			for v: int in range(4):
				var pkey := "0|%d|%d|%d" % [sp, v, lv]
				if _lib_protos.has(pkey):
					_create_pool(pkey, lv == 2)
	for fl: String in USED_FLOORS:
		for v: int in range(2):
			var pkey := "fl|%s|%d" % [fl, v]
			if _lib_protos.has(pkey):
				_create_pool(pkey, false)


func _create_pool(pkey: String, cast_shadow: bool) -> void:
	if _lib_pools.has(pkey) or not _lib_protos.has(pkey):
		return
	var proto: Dictionary = _lib_protos[pkey]
	var nodes: Array = []
	var parts: Array = proto.get("parts", [])
	for pi in range(parts.size()):
		var pt: Dictionary = parts[pi]
		var mmi := MultiMeshInstance3D.new()
		mmi.name = ("Ehigh_%s_%d" % [pkey.replace("|", "_"), pi]).validate_node_name()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = bool(pt.get("use_colors", false))
		mm.use_custom_data = false
		mm.mesh = pt["mesh"]
		mm.instance_count = 0
		mmi.multimesh = mm
		mmi.material_override = pt["material"]
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.visible = false
		mmi.set_meta("flora_key", pkey)
		mmi.set_meta("flora_species", str(proto.get("species", "")))
		mmi.set_meta("krator", pt.get("krator", {}))
		_lib_root.add_child(mmi)
		nodes.append(mmi)
	_lib_pools[pkey] = nodes


## the pastures the herders keep open: 0 in a clearing, 1 in the forest (a 380 m field, about a fifth of the ground open)
func open_at(x: float, z: float) -> float:
	return smoothstep(0.22, 0.44, _vnoise(x, z, 380.0, 71))


## the canopy's cover over a point, for the sward: the forest's own, none on the town's ground or a clearing
func cover_at(x: float, z: float) -> float:
	if _ex_at(x, z):
		return 0.0
	return 0.82 * open_at(x, z)


## station 7's forest belt at (x, z): "gully" (ragbarks on steep rocky ribs/gully walls), "forest" (cloud belt:
## laurels + tree ferns), "mixed" (beeches), "taiga" (firs in the high mist). Reads station 7's baked zone field
## if ground provides it, otherwise derives belts smoothly from Viejo's elevation, wetness, slope and mist noise.
func belt_at(x: float, z: float, g: float, slope: float, wet: float) -> String:
	var zf := zone_flags_at(x, z)
	if zf >= 0:
		var b := zf & 7
		if b == 4 or (zf & 16) != 0 or (zf & 128) != 0:
			return "barren"
		match b:
			0: return "forest"
			2: return "taiga"
			3: return "gully"
			_: return "mixed"
	if slope > 0.62 and wet < 0.6:
		return "gully"
	var datum := 2682.0
	if ground != null and ground.get("meta") is Dictionary:
		datum = float((ground.get("meta") as Dictionary).get("datum_m", 2682.0))
	var rel_h := g - datum
	var mist := _vnoise(x, z, 520.0, 89)
	if rel_h > 130.0 or (rel_h > 65.0 and mist > 0.64):
		return "taiga"
	if rel_h > 35.0 or (rel_h > -15.0 and wet < 0.32 and mist > 0.48):
		return "mixed"
	return "forest"


func _pick_species(belt: String, u: float, wet: float) -> int:
	match belt:
		"gully":
			return SP_RAGBARK if u < 0.78 else SP_LAUREL
		"taiga":
			return SP_FIR if u < 0.82 else SP_BEECH
		"mixed":
			if u < 0.72:
				return SP_BEECH
			if u < 0.88:
				return SP_LAUREL
			return SP_FIR
		_: # "forest" (cloud belt)
			var fern_share := 0.34 + 0.22 * smoothstep(0.3, 0.8, wet)
			return SP_TREEFERN if u < fern_share else SP_LAUREL


func _push_xf(raw_map: Dictionary, pkey: String, b: Basis, pos: Vector3) -> void:
	var arr: Array = raw_map.get(pkey, [])
	if arr.is_empty():
		raw_map[pkey] = arr
	arr.append(b.x.x); arr.append(b.y.x); arr.append(b.z.x); arr.append(pos.x)
	arr.append(b.x.y); arr.append(b.y.y); arr.append(b.z.y); arr.append(pos.y)
	arr.append(b.x.z); arr.append(b.y.z); arr.append(b.z.z); arr.append(pos.z)


func _compute_scrub(p: Vector3) -> Dictionary:
	var origin := Vector3(floor(p.x / 16.0) * 16.0, height_at(p.x, p.z), floor(p.z / 16.0) * 16.0)
	var raw_map := {}
	var by_sp := {}
	var trees := 0
	var under := 0
	if not _lib_protos.is_empty():
		trees += _scatter_canopy(raw_map, by_sp, p, origin, TREE_CELL, 0.0, TREE_R, 61, 1.0)
		trees += _scatter_canopy(raw_map, by_sp, p, origin, CANOPY_FAR_CELL, TREE_R, CANOPY_FAR_R, 67, 1.25)
		under += _scatter_floor(raw_map, by_sp, p, origin)
	var packed := {}
	for pkey: String in raw_map.keys():
		packed[pkey] = PackedFloat32Array(raw_map[pkey])
	# empty `bufs` clears all legacy catch_bowl_flora buckets in super._apply()
	return {"origin": origin, "bufs": {}, "lib_xfs": packed, "count": trees + under, "trees": trees, "under": under, "by_species": by_sp, "clusters": 0}


func _scatter_canopy(raw_map: Dictionary, by_sp: Dictionary, p: Vector3, origin: Vector3, cell: float, r0: float, r1: float, salt: int, crown_k: float) -> int:
	var trees := 0
	var r2 := r1 * r1
	var q2 := r0 * r0
	var h2 := HERO_DIST * HERO_DIST
	var n := int(ceil(r1 / cell))
	var ci := int(floor(p.x / cell))
	var cj := int(floor(p.z / cell))
	for dj in range(-n, n + 1):
		for di in range(-n, n + 1):
			var i := ci + di
			var j := cj + dj
			var h := KRand.cell(SEED + salt, i, j)
			var x := (float(i) + 0.1 + 0.8 * KRand.unit(h)) * cell
			var z := (float(j) + 0.1 + 0.8 * KRand.unit(KRand.mix32(h + 1))) * cell
			var dd := (x - p.x) * (x - p.x) + (z - p.z) * (z - p.z)
			if dd > r2 or dd < q2:
				continue
			var stand := open_at(x, z)
			if KRand.unit(KRand.mix32(h + 2)) > 0.88 * stand:
				continue
			if _ex_at(x, z) or not (ground.call("lake_at", x, z) as Dictionary).is_empty():
				continue
			if open_at(x, z) < 0.35:
				continue
			var g := height_at(x, z)
			var gx := (height_at(x + 4.0, z) - g) * 0.25
			var gz := (height_at(x, z + 4.0) - g) * 0.25
			var slope := Vector2(gx, gz).length()
			if slope > 1.25:
				continue
			var wet := float(ground.wet_at(x, z))
			var belt := belt_at(x, z, g, slope, wet)
			if belt == "barren":
				continue
			var sp := _pick_species(belt, KRand.unit(KRand.mix32(h + 3)), wet)
			var lv := 2 if dd <= h2 else 1
			var v := int(KRand.mix32(h + 4)) & 3
			var pkey := "0|%d|%d|%d" % [sp, v, lv]
			if not _lib_protos.has(pkey):
				continue
			# preserve the ehighlands giant-facing lean: only subtle yaw jitter (+-0.28 rad)
			var yaw := (KRand.unit(KRand.mix32(h + 5)) - 0.5) * 0.56
			var sc := lerpf(0.84, 1.18, KRand.unit(KRand.mix32(h + 6))) * crown_k
			var b := Basis(Vector3.UP, yaw).scaled(Vector3(sc, sc * lerpf(0.92, 1.08, KRand.unit(KRand.mix32(h + 7))), sc))
			_push_xf(raw_map, pkey, b, Vector3(x - origin.x, g - origin.y - 0.15, z - origin.z))
			var sp_name := str((_lib_protos[pkey] as Dictionary).get("species", str(sp)))
			by_sp[sp_name] = int(by_sp.get(sp_name, 0)) + 1
			trees += 1
	return trees


func _scatter_floor(raw_map: Dictionary, by_sp: Dictionary, p: Vector3, origin: Vector3) -> int:
	var under := 0
	var r2 := FLOOR_R * FLOOR_R
	var n := int(ceil(FLOOR_R / FLOOR_CELL))
	var ci := int(floor(p.x / FLOOR_CELL))
	var cj := int(floor(p.z / FLOOR_CELL))
	for dj in range(-n, n + 1):
		for di in range(-n, n + 1):
			var i := ci + di
			var j := cj + dj
			var h := KRand.cell(SEED + 79, i, j)
			var x := (float(i) + 0.15 + 0.7 * KRand.unit(h)) * FLOOR_CELL
			var z := (float(j) + 0.15 + 0.7 * KRand.unit(KRand.mix32(h + 1))) * FLOOR_CELL
			if (x - p.x) * (x - p.x) + (z - p.z) * (z - p.z) > r2:
				continue
			if _ex_at(x, z) or not (ground.call("lake_at", x, z) as Dictionary).is_empty():
				continue
			if open_at(x, z) < 0.35:
				continue
			var g := height_at(x, z)
			var hx := (height_at(x + 6.0, z) - height_at(x - 6.0, z)) / 12.0
			var hz := (height_at(x, z + 6.0) - height_at(x, z - 6.0)) / 12.0
			var slope := Vector2(hx, hz).length()
			if slope > 1.1:
				continue
			var wet := float(ground.wet_at(x, z))
			var belt := belt_at(x, z, g, slope, wet)
			if belt == "barren":
				continue
			var prof := "cloud" if belt == "forest" else belt
			var v := int(KRand.mix32(h + 2)) & 1
			var pkey := "fl|%s|%d" % [prof, v]
			if not _lib_protos.has(pkey):
				continue
			# align the 32 m floor patch to the hillside normal so ferns and moss hug the slope
			var up := Vector3(-hx, 1.0, -hz).normalized()
			var yaw := KRand.unit(KRand.mix32(h + 3)) * TAU
			var fwd := Vector3(cos(yaw), 0.0, sin(yaw))
			var right := up.cross(fwd).normalized()
			fwd = right.cross(up).normalized()
			var b := Basis(right, up, fwd).scaled(Vector3(0.85, 0.9, 0.85))
			_push_xf(raw_map, pkey, b, Vector3(x - origin.x, g - origin.y - 0.12, z - origin.z))
			var fk := "floor_" + prof
			by_sp[fk] = int(by_sp.get(fk, 0)) + 1
			under += 1
	return under


func _apply(res: Dictionary) -> void:
	super._apply(res)
	if not res.has("scrub"):
		return
	var sc: Dictionary = res["scrub"]
	counts_forest["trees"] = int(sc.get("trees", 0))
	counts_forest["under"] = int(sc.get("under", 0))
	counts_forest["by_species"] = sc.get("by_species", {})
	if _lib_root == null:
		return
	var origin: Vector3 = sc.get("origin", Vector3.ZERO)
	_lib_root.position = origin
	var lib_xfs: Dictionary = sc.get("lib_xfs", {})
	for pkey: String in _lib_pools.keys():
		var nodes: Array = _lib_pools[pkey]
		var raw12: PackedFloat32Array = lib_xfs.get(pkey, PackedFloat32Array())
		var n_inst := raw12.size() / 12
		var cbuf := PackedFloat32Array()
		for mi in nodes:
			var mmi := mi as MultiMeshInstance3D
			var mm := mmi.multimesh
			mm.instance_count = n_inst
			if n_inst > 0:
				if mm.use_colors:
					if cbuf.is_empty():
						cbuf.resize(n_inst * 16)
						for j in range(n_inst):
							var s0 := j * 12
							var d0 := j * 16
							for q in range(12):
								cbuf[d0 + q] = raw12[s0 + q]
							cbuf[d0 + 12] = 1.0; cbuf[d0 + 13] = 1.0; cbuf[d0 + 14] = 1.0; cbuf[d0 + 15] = 1.0
					mm.buffer = cbuf
				else:
					mm.buffer = raw12
			mmi.visible = n_inst > 0
