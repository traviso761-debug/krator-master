extends "res://xanadu/xa_scene_base.gd"
## The ten Ancient sites across the crater (`res://ancient_sites.tscn`; openworld/PLAN-ANCIENT-SITES-10.md), each drawn from
## its core/delve record (`res://data/delve/world_sites.json`, written by core/delve/export-godot.js) by the generic site
## drawer (`krator/delve/kdelve_site.gd`) and its set pieces (`krator/delve/kdelve_world_specials.gd`). A station, not the
## map: the ten stand on a 5 x 2 grid 400 m apart on one flat plain (the Pens on their sea), each at its own scale.
## Placing them on the open world at their map points is owed (the record carries `px` and `elev`).
##   godot --path godot res://ancient_sites.tscn -- --at=as-candles          (a site's view; also --at=candles)
##   godot --path godot res://ancient_sites.tscn -- --at=as-ward-in          (inside its first room)
##   godot --path godot res://ancient_sites.tscn -- --shot-batch=<jobs.json> (jobs: {"view": "as-nest", "out": ...} or eye/at)

const KDelveSite := preload("res://krator/delve/kdelve_site.gd")
const KDelveSpecials := preload("res://krator/delve/kdelve_world_specials.gd")
const SwMaterials := preload("res://skywatch/sw_materials.gd")

const DATA := "res://data/delve/world_sites.json"
## the grid: row 0 then row 1, west to east
const ORDER := ["as-rail", "as-candles", "as-ward", "as-drywell", "as-crib", "as-pens", "as-stacks", "as-larder", "as-lockup", "as-nest"]
const SPACING := 400.0

var records: Array = []
var origins := {}         # site id -> Vector3
var drawers := {}         # site id -> KDelveSite
var mats := {}
var loader: RefCounted = null
var _noise := FastNoiseLite.new()
var build_ms := 0


static func site_origin(i: int) -> Vector3:
	var col := i % 5
	var row := i / 5
	return Vector3(-2.0 * SPACING + float(col) * SPACING, 0.0, -0.5 * SPACING + float(row) * SPACING)


func load_records() -> void:
	var doc: Variant = KData.read_json(DATA)
	records = (doc as Dictionary).get("sites", []) if doc is Dictionary else []
	var by_id := {}
	for r_v: Variant in records:
		by_id[str((r_v as Dictionary)["id"])] = r_v
	var i := 0
	for id: String in ORDER:
		if by_id.has(id):
			origins[id] = site_origin(i)
		i += 1


func _ground(x: float, z: float) -> float:
	var dmin := 1e9
	var near := ""
	for id: String in origins.keys():
		var o: Vector3 = origins[id]
		var d := Vector2(x - o.x, z - o.z).length()
		if d < dmin:
			dmin = d
			near = id
	var h := 0.0
	if near != "":
		var o2: Vector3 = origins[near]
		h += KDelveSpecials.ground(near, x - o2.x, z - o2.z)
	var t := clampf((dmin - 175.0) / 60.0, 0.0, 1.0)
	return h + t * t * (3.0 - 2.0 * t) * _noise.get_noise_2d(x, z) * 7.0


func build_materials() -> Dictionary:
	var root := ProjectSettings.globalize_path("res://..").trim_suffix("/")
	var sw := SwMaterials.new()
	sw.set("_world_pbr_shader", SwMaterials._build_world_pbr_shader())
	var tex := root + "/kits/ancients/tex"
	var pack: Variant = KData.read_json(tex + "/pack.json")
	var fams: Dictionary = (pack as Dictionary).get("families", {}) if pack is Dictionary else {}
	var lib := root + "/core/materials/library"
	var wp := func(fam: String, tile: float, tint: Vector3, metal := 0.0) -> Material:
		return sw.call("_make_world_pbr", tex, fams, fam, Vector2(tile, tile), tint, false, metal, 0.9, 0.08)
	var lp := func(set_id: String, tile: float, col: Color) -> Material:
		return sw.call("_make_lib_pbr", lib, set_id, 0.5, Vector2(tile, tile), col)
	var M := {}
	M["wall"] = wp.call("whiteWorn", 2.4, Vector3(0.92, 0.92, 0.9))
	M["white"] = wp.call("white", 2.4, Vector3(0.95, 0.95, 0.94))
	M["concrete"] = wp.call("concrete", 2.6, Vector3(0.86, 0.86, 0.84))
	M["concreteR"] = wp.call("concreteR", 2.6, Vector3(0.9, 0.86, 0.8))
	M["floor"] = lp.call("concrete.ancient", 2.0, Color(0.66, 0.64, 0.6))
	# a poured floor is matt: at the old sheen its grazing reflection of the sky read blue across every room
	(M["floor"] as ShaderMaterial).set_shader_parameter("specular_k", 0.12)
	(M["floor"] as ShaderMaterial).set_shader_parameter("roughness_lift", 0.35)
	M["paving"] = wp.call("paving", 2.4, Vector3(0.84, 0.82, 0.78))
	M["roof"] = wp.call("concrete", 3.0, Vector3(0.8, 0.8, 0.78))
	M["rubble"] = wp.call("rubbleK", 1.6, Vector3(0.85, 0.84, 0.8))
	M["frame"] = lp.call("metal.steel.brushed", 1.2, Color(0.62, 0.64, 0.66))
	M["steel"] = lp.call("metal.steel.brushed", 1.0, Color(0.72, 0.74, 0.76))
	M["leaf"] = lp.call("metal.ancient.white", 1.6, Color(0.9, 0.9, 0.88))
	M["hull"] = lp.call("metal.ancient.white", 3.0, Color(0.86, 0.87, 0.86))
	M["crate"] = lp.call("metal.ancient.white", 0.9, Color(0.8, 0.82, 0.84))
	M["tank"] = lp.call("metal.ancient.white", 4.0, Color(0.85, 0.85, 0.82))
	M["rust"] = lp.call("metal.rust.plate", 1.6, Color(0.8, 0.62, 0.5))
	# the massif's core, behind the scanned cliffs: the scans' own brown, so a glimpse of it does not read as grey render
	M["rock"] = lp.call("rock.rock_face", 6.0, Color(0.4, 0.34, 0.3))
	# snow is bright at source: give its own mean, so the tint sets its albedo and it does not bloom under AgX
	M["snow"] = sw.call("_make_lib_pbr", lib, "ground.snow.drift", 0.86, Vector2(4.0, 4.0), Color(0.72, 0.75, 0.8))
	M["ice"] = lp.call("ice.glacier", 2.0, Color(0.8, 0.9, 1.0))
	M["bark"] = lp.call("bark.kapok", 3.0, Color(0.3, 0.25, 0.2))
	M["canopy"] = lp.call("ground.jungle.canopy", 6.0, Color(0.42, 0.6, 0.32))
	M["tar"] = lp.call("ground.tar.seep", 3.0, Color(0.3, 0.28, 0.26))
	M["ash"] = lp.call("ground.ruin", 3.0, Color(0.38, 0.36, 0.34))
	M["seaconc"] = lp.call("concrete.rust.streaked.sea", 4.0, Color(0.82, 0.82, 0.8))
	M["lining"] = lp.call("concrete.lining.segment", 3.0, Color(0.8, 0.8, 0.78))
	M["litter"] = lp.call("ground.cloudforest.litter", 3.0, Color(0.42, 0.36, 0.26))
	M["badland"] = lp.call("ground.dirt", 4.0, Color(0.72, 0.52, 0.36))
	M["gravel"] = lp.call("ground.gravel019", 2.5, Color(0.6, 0.58, 0.54))
	M["ballast"] = lp.call("ground.ballast.rail", 2.0, Color(0.7, 0.68, 0.66))
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.7, 0.85, 0.9, 0.35)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.08
	glass.metallic_specular = 0.8
	M["glass"] = glass
	for k: String in ["strip_lit", "strip_dim", "strip_dead", "strip_amber"]:
		var m := StandardMaterial3D.new()
		var c := {"strip_lit": Color(0.62, 0.94, 1.0), "strip_dim": Color(0.3, 0.55, 0.62), "strip_dead": Color(0.16, 0.17, 0.18), "strip_amber": Color(1.0, 0.62, 0.18)}[k] as Color
		m.albedo_color = c
		if k != "strip_dead":
			m.emission_enabled = true
			m.emission = c
			m.emission_energy_multiplier = {"strip_lit": 2.4, "strip_dim": 0.9, "strip_amber": 2.0}[k]
		M[k] = m
	return M


func build_sites() -> void:
	var t0 := Time.get_ticks_msec()
	mats = build_materials()
	loader = KratorVehiclesLoader.new()
	var only := {}
	for r_v: Variant in records:
		for g_v: Variant in ((r_v as Dictionary).get("guardians", []) as Array):
			var g: Dictionary = g_v
			var pk := "%s#%d" % [str(g["key"]), int(g.get("variant", 0))]
			only["mechs:" + pk] = true
			only["mechs:" + str(g["key"]) + "#0"] = true
	loader.set("only_protos", only)
	for r_v: Variant in records:
		var rec: Dictionary = r_v
		var id := str(rec["id"])
		if not origins.has(id):
			continue
		var S := KDelveSite.new(rec, origins[id])
		var sp := KDelveSpecials.new()
		S.build(town_root, mats, loader, sp)
		drawers[id] = S
		for w_v: Variant in sp.waters:
			var w: Dictionary = w_v
			add_water_plane("Sea_" + id, w["pos"], w["size"], Vector3(0.03, 0.09, 0.12))
	build_ms = Time.get_ticks_msec() - t0


## a site's view from outside (eye, target) and from inside its first room
func site_view(id: String, inside := false) -> Array:
	var o: Vector3 = origins.get(id, Vector3.ZERO)
	if inside and drawers.has(id):
		var S: KDelveSite = drawers[id]
		for c_v: Variant in (S.site["cells"] as Array):
			var cid := str((c_v as Dictionary)["id"])
			if S.rooms.has(cid):
				var R: Dictionary = S.rooms[cid]
				var y := float(R["y0"]) + 1.7
				return [Vector3(float(R["x"]) + float(R["w"]) * 0.38, y, float(R["z"]) + float(R["d"]) * 0.3), Vector3(float(R["x"]) - float(R["w"]) * 0.3, y - 0.3, float(R["z"]) - float(R["d"]) * 0.2)]
	match id:
		"as-nest":
			return [o + Vector3(95.0, 92.0, 75.0), o + Vector3(-5.0, 74.0, -4.0)]
		"as-pens":
			return [o + Vector3(-120.0, 34.0, 92.0), o + Vector3(-10.0, 2.0, 0.0)]
		"as-rail":
			return [o + Vector3(70.0, 46.0, 110.0), o + Vector3(-120.0, 12.0, 0.0)]
		"as-candles":
			return [o + Vector3(170.0, 70.0, 120.0), o + Vector3(20.0, 4.0, -20.0)]
		"as-stacks", "as-larder":
			return [o + Vector3(140.0, 40.0, 80.0), o + Vector3(30.0, 8.0, 0.0)]
		_:
			return [o + Vector3(115.0, 48.0, 78.0), o + Vector3(15.0, 2.0, 0.0)]


func _resolve_id(name: String) -> String:
	var n := name.trim_suffix("-in")
	if origins.has(n):
		return n
	if origins.has("as-" + n):
		return "as-" + n
	return ""


func _ready() -> void:
	_parse_base_cli()
	_setup_sky_and_roots(Vector2(900.0, 800.0), 1.0, 10.4, 300.0)
	_setup_player_and_camera()
	enable_crowd = false
	# less of the sky's blue in the fill light, so a roofed room under the strips reads grey, not blue
	# (the sky rewrites the environment's ambient each update, so it is set on the sky, not the environment)
	if sky != null:
		sky.set("ambient_sky_scale", 0.45)
		sky.set("ambient_tint", Color(0.4, 0.38, 0.35, 0.85))
	_noise.seed = 7310
	_noise.frequency = 0.004
	load_records()
	build_heightfield_terrain(321, 8.0, Callable(self, "_ground"), "xanadu", -99999.0, {"verdure": 0.35, "desert_variety": 0.25, "ground_tint": Vector3(0.84, 0.82, 0.74)})
	build_sites()
	var pois: Array = []
	for id: String in ORDER:
		if not drawers.has(id):
			continue
		var S: KDelveSite = drawers[id]
		var v := site_view(id)
		pois.append({"label": "%s (%s)" % [str(S.site.get("name", id)), str(S.site.get("xan", ""))], "eye": v[0], "target": v[1]})
		var vi := site_view(id, true)
		pois.append({"label": "  inside", "eye": vi[0], "target": vi[1]})
	_setup_standard_hud(pois)
	if _cli_at_name != "" and not _cli_has_eye:
		var sid := _resolve_id(_cli_at_name)
		if sid != "":
			var v2 := site_view(sid, _cli_at_name.ends_with("-in"))
			_cli_has_eye = true
			_cli_eye = v2[0]
			_cli_at = v2[1]
	var o0: Vector3 = origins.get("as-ward", Vector3.ZERO)
	_apply_cli_view_or_batch(Vector2(o0.x + 80.0, o0.z), 90.0)
	print("ANCIENT SITES built: %d sites in %d ms" % [drawers.size(), build_ms])


func _on_batch_hook(job: Dictionary) -> void:
	if job.has("view") and not job.has("eye"):
		var name := str(job["view"])
		var sid := _resolve_id(name)
		if sid != "":
			var v := site_view(sid, name.ends_with("-in"))
			job["eye"] = [v[0].x, v[0].y, v[0].z]
			job["at"] = [v[1].x, v[1].y, v[1].z]


func _physics_process(dt: float) -> void:
	_physics_step_walker(dt)


func _process(dt: float) -> void:
	var rooms := 0
	var g := 0
	for S_v: Variant in drawers.values():
		rooms += int((S_v as KDelveSite).stats["rooms"])
		g += int((S_v as KDelveSite).stats["guardians"])
	_tick_shots_and_cam(dt, "ANCIENT SITES · ten across the crater", "%d sites · %d rooms · %d guardians" % [drawers.size(), rooms, g])
