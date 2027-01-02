extends "res://erehwon_vale/ev_flora.gd"
## THE XANADU SPHERE'S PLANTS on the open world's ground (xanadu_open.gd; 01-FLORA-AIR-PLAN.md P2). The Vale's placer
## (erehwon_vale/ev_flora.gd: the Xanadu library's 38 species, the kit's zones and its pass table) on the Oidong valley's
## lattices (oidong/ov_flora.gd: trees in 12 m cells to 1.5 km, the floor's clusters in 5 m cells to 190 m, on a worker),
## carried onto the streamed ground:
##   - THE SCENE'S FRAME. The node hangs under xanadu_open's SceneAnchor (at -origin), so its own coordinates are the scene
##     frame's: the lattices are keyed by scene metres and a rebase moves no plant. The region (krator/xa_region_ground.gd)
##     answers height_at, lake_at, wet_at and clim_at in the same frame; the camera is carried into it here.
##   - THE KEEP-OUTS. Each place's footprint (the drawn index's towns: [x, z, ground, radius], the bake's FOOT_R) is the
##     town's own (its gardens and orchards come with its kit), the trails' tread and a margin stay clear, as do the
##     rivers' channels (the wet field, as the Vale's).

const Swap := preload("res://krator/lplant/lplant_swap.gd")
const KLPlantLibS := preload("res://krator/lplant/lplant_lib.gd")
const SHRUB_VARY := {"hivelily": Vector2(0.45, 1.5), "silverscrub": Vector2(0.5, 1.4), "adenium": Vector2(0.6, 1.3)}
const TRAIL_CLEAR := 5.0            # metres either side of a trail's line kept clear of trees and clusters
const WAY_CLEAR := 2.4              # and either side of the middle of one that is worn into the ground (krator/land_ways.gd): the grass stands up to it
const XaOrientalFlora := preload("res://xanadu/xa_oriental_flora.gd")
const XaDreamAir := preload("res://xanadu/xa_dream_air.gd")
const XaStationFlora := preload("res://xanadu/xa_station_flora.gd")
const TRAIL_BIN := 4.0
const TOWN_K := 0.92                # the footprint's reach (its edge grows into the country)
const CORE_K := 0.45                # the share of it kept clear: the town's core. Between core and edge its gardens and orchards
                                    # (the kit's XPLANT trees) stand among the country's: no bare 2 km disc round Erehwon
const GARDEN := 0.45                # the chance a planted cell of the ring is a garden tree
const SHADOW_R := 72.0              # the hero trees that cast shadows: those within this of the lattice's centre, in quadrants
                                    # round it (the sun's cascades reach 160 m and cull a quadrant behind the eye). The whole
                                    # 260 m hero ring in one shadowed node cost the meadow 10 ms once the crowns were whole
const XHERO_R := 220.0              # past this a hero tree draws as its mid prototype (SHADOW_R stays 72 m so sun cascades stay fast)
const XMOVE := 24.0                 # the eye's move that recomputes the near 700 m lattice ring (far apron cached across 220 m)

const XaMaquis := preload("res://xanadu/xa_maquis.gd")
const XaGH := preload("res://xanadu/xa_godshearth.gd")
const XaOH := preload("res://xanadu/xa_oh.gd")
const RockAO := preload("res://krator/rock_contact_ao.gd")   # the boulders' contact shade
const XaWest := preload("res://xanadu/xa_west.gd")
const Undergrowth := preload("res://xanadu/xa_undergrowth.gd")
## THE UPLANDS' MAQUIS (xanadu/xa_maquis.gd): the kit's plantDry mix on the dry zone's clusters, as the kit draws its share
## of each (the library's tuft 14 + 8 of the kit's grasses, its blood grass 10, the four shrubs 8, 8, 8 and 6 of 100, the
## limestone 7): every cluster cell of the zone planted, the maquis gathered where the patch field is up (its mounds stand
## in drifts, the tufts between them), so the ground reads as the station's garrigue, not bare tufts
const MAQUIS := [["xa_lavender", 0.08], ["xa_broom", 0.08], ["xa_cistus", 0.08], ["xa_rosemary", 0.06]]
var maquis_on := true

var region: RefCounted = null
var towns_r: Array = []             # [x, z, core r, footprint r] in the scene frame
var lie: RefCounted = null          # the biomes' rules for what grows where (krator/biome_lie.gd), where the ground is drawn by them (--soils)
var undergrown := false             # the low plants are real leaves (xanadu/xa_undergrowth.gd), coarser far off, and every cluster stands on the slope (_lay)
var _ug_grown := {}                 # them, from the library's worker until the library and Oidong's are adopted
var boulders := true                # false: scanned blocks lie in the turf instead of the kit's smooth striped ones (krator/rocks/krock_crag.gd _lone)
var trail_bins := {}                # Vector2i (TRAIL_BIN cells, scene frame) -> true
var way_bins := {}                  # the same of the trails worn into the ground, for the sward alone (xa_sampler.gd kept_out)
var _ways: RefCounted = null


## the scene, the region (scene-frame ground) and the camera (local frame)
func setup(p_scene: Node3D, p_ground: RefCounted, p_cam: Camera3D) -> bool:
	scene = p_scene
	ground = p_ground
	region = p_ground
	cam = p_cam
	var m: Dictionary = ground.get("meta")
	floor_m = LAKE
	kit = "xanadu"
	maquis_on = not OS.get_cmdline_user_args().has("--no-maquis")
	snow_m = float((m.get("climate", {}) as Dictionary).get("snowline_permanent_m", 99999.0))
	# the plants' frost (shaders/lib/frost.gdshaderinc) lies above the snowline the ground draws (xanadu_open.gd's snow_line)
	RenderingServer.global_shader_parameter_set("atm_snowline", float((m.get("climate", {}) as Dictionary).get("snowline_m", 99999.0)))
	_keep_outs()
	# THE LIBRARY ON A WORKER (2.7 s warm from the cook's cache, 12 s cold: krator/cook.gd), so the scene opens at once and the
	# plants stand when it is read. The read needs the main thread's frames (a plain join from the main thread deadlocks it),
	# so it fills a helper of this script, never this node, and is joined only with the render server pumped
	# (krator/kworkers.gd): in _adopt_lib once it is done, and, tracked, by the KRunGuard autoload as the tree closes when
	# the scene quits mid-read (left to the engine's own join it waited on it for ever: the 2026-12-15 test hangs)
	if not FileAccess.file_exists(_lib_dir() + "protos.json") and not FileAccess.file_exists(_lib_dir() + "flora/protos.json"):
		push_warning("flora: no library at %s" % _lib_dir())
		return false
	var h: Node3D = (get_script() as GDScript).new()
	h.set("kit", kit)
	h.set("maquis_on", maquis_on)
	_lib_helper = h
	KratorWorld.hold_parts()     # (the library reads Opal Valley's stations)
	_lib_task = WorkerThreadPool.add_task(func() -> void:
		var t0 := Time.get_ticks_msec()
		# a quit mid-read stops at the next step (KWorkers.drain sets cancelled() before it joins): what is read is dropped
		var KW: GDScript = preload("res://krator/kworkers.gd")
		# THE LIBRARY'S CACHE (krator/kbuild_cache.gd; 2026-12-17): the read and every pass below come out the same each
		# launch (about a minute), so their result is kept on disk, keyed by the library's files, the stations' masks and
		# data, the texture folders, the switches, the VRAM mode and the scripts' text; each map file the passes read
		# (KratorCook's read log) is checked again before an entry is used. KRATOR_XA_CACHE=0 off (headless: off unless =1)
		var KBC: GDScript = preload("res://krator/kbuild_cache.gd")
		var ck := ""
		var hit := false
		if KBC.enabled():
			var repo_l := ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
			ck = KBC.key(["xa_flora library", h.call("_lib_dir"), KBC.dir_stat(h.call("_lib_dir")),
				KBC.dir_stat("res://data/xanadu-sphere/biomes"), KBC.dir_stat("res://data/biome-testbed/opalvalley"),
				KBC.dir_stat(repo_l + "/biomes/xanadu/tex"), KBC.dir_stat(repo_l + "/core/materials/library"),
				KBC.env(["KRATOR_XA_SKIP", "KRATOR_XA_PASS"]), KratorKmat.vram_mode()], ["res://xanadu/xa_flora.gd", "res://shaders/foliage.gdshader"])
			# (KLPlant swap runs after LIB_CACHE using KLPlantLibS's own BC7 disk cache so ImageTextures are never duplicated in a 300 MB .res)
			hit = bool(h.call("_lib_from_cache", KBC.load_entry(LIB_CACHE, ck)))
			if not hit:
				KratorCook.log_begin()
		var cold_deps: Dictionary = {}
		if not hit:
			h.set("lib_ok", h.call("_load_lib"))
		if not hit and bool(h.get("lib_ok")) and not KW.cancelled():
			h.call("_prune_foreign_protos")
			var skip_w := OS.get_environment("KRATOR_XA_SKIP").split(",", false)
			var steps: Array[Callable] = []
			if OS.get_environment("KRATOR_XA_PASS") != "0":
				if not skip_w.has("cypress"):
					steps.append(func() -> void: h.call("_clean_cypress_cones"))
				if not skip_w.has("soft"):
					steps.append(func() -> void: h.call("_soften_lib"))
				if not skip_w.has("trumpet"):
					steps.append(func() -> void: h.call("_upgrade_trumpets", not skip_w.has("libtex")))
				if not skip_w.has("palm"):
					steps.append(func() -> void: h.call("_upgrade_palms", not skip_w.has("libtex") and not skip_w.has("libleaf")))
				steps.append(func() -> void: h.call("_stretch_ribbons", not skip_w.has("libtex")))
				steps.append(func() -> void: h.call("_upgrade_crowns", not skip_w.has("libtex") and not skip_w.has("libleaf")))
				if not skip_w.has("oriental"):
					steps.append(func() -> void: h.set("oriental_stats", XaOrientalFlora.build_prototypes(h.get("protos"), h.get("by_species"))))
				if not skip_w.has("stations"):
					steps.append(func() -> void: h.set("station_stats", XaStationFlora.build_prototypes(h.get("protos"), h.get("by_species"))))
					steps.append(func() -> void: h.call("_add_kin"))
				if not skip_w.has("opal"):
					steps.append(func() -> void:
						if XaOpal.load_mask():
							h.set("opal_stats", XaOpal.build_protos(h.get("protos"), h.get("by_species"))))
				if not skip_w.has("gh"):
					steps.append(func() -> void:
						if XaGH.load_mask():
							h.set("gh_stats", XaGH.build_protos(h.get("protos"), h.get("by_species"))))
			for st: Callable in steps:
				if KW.cancelled():
					break
				st.call()
		if ck != "" and not hit:
			var deps: PackedStringArray = KratorCook.log_end()
			cold_deps = KBC.deps(deps)
			if bool(h.get("lib_ok")) and not KW.cancelled():
				h.call("_lib_to_cache", ck, cold_deps)
		# ==== AFTER THE LIBRARY: cached or built ====
		if bool(h.get("lib_ok")) and not KW.cancelled():
			var lt_env := OS.get_environment("KRATOR_LPLANT_TREES")
			var lt_sp := PackedStringArray(["*"]) if lt_env == "" else lt_env.split(",", false)
			if lt_env != "0" and not lt_sp.is_empty():
				var lt_keys := Swap.keys_for(lt_sp)
				Swap.register_native(h.get("protos"), h.get("by_species"), lt_keys)
				var lp_job: Array = Swap.plan(h.get("protos"), h.get("by_species"), lt_keys)
				if not lp_job.is_empty():
					var t1 := Time.get_ticks_msec()
					var c0 := int(KLPlantLibS.disk_stats["hits"])
					var lp_st: Dictionary = Swap.adopt(h.get("protos"), Swap.bake(lp_job, 7))
					lp_st["ms"] = Time.get_ticks_msec() - t1
					lp_st["cache_hits"] = int(KLPlantLibS.disk_stats["hits"]) - c0
					h.set("lplant_stats", lp_st)
			var lpop_env := OS.get_environment("KRATOR_LPLANT_OPAL").strip_edges()
			if lpop_env != "0" and XaOpal.loaded() \
					and not OS.get_environment("KRATOR_XA_SKIP").split(",", false).has("opal"):
				var op_sp := PackedStringArray(["*"]) if (lpop_env == "" or lpop_env == "1") else lpop_env.split(",", false)
				var op_job := Swap.plan(h.get("protos"), h.get("by_species"), Swap.keys_for(op_sp, "op."), "op.", Swap.STAGE_TIERS)
				if not op_job.is_empty():
					var op_t0 := Time.get_ticks_msec()
					h.set("_opal_lp_baked", Swap.bake(op_job, 7))
					h.set("_opal_lp_ms", Time.get_ticks_msec() - op_t0)
			if Undergrowth.wanted():
				var ug_t0 := Time.get_ticks_msec()
				var ug := Undergrowth.grow()
				ug["ms"] = Time.get_ticks_msec() - ug_t0
				h.set("_ug_grown", ug)
			h.call("_finish_lib")
		h.set("lib_ms", Time.get_ticks_msec() - t0))
	preload("res://krator/kworkers.gd").track(_lib_task, "xa_flora library read")
	return true


var lib_ok := false                 # the library read
var lib_ms := -1
var _lib_task := -1
var _lib_helper: Node3D = null
var lib_cached := false             # the library came from the build cache (krator/kbuild_cache.gd)


## THE LIBRARY'S CACHE ENTRY: the prototypes, the species and each pass's stats, and the map files the passes read with their
## hashes (deps). Its meshes, materials and maps are the entry's own (one binary resource), shared as they were shared
const LIB_CACHE := "xa_flora_lib"
const READY_CACHE := "xa_flora_ready_v1"
const OH_READY_CACHE := "xa_oh_ready_v1"
const TREE_R_EXT := 3200.0
const LIB_STATS := ["cypress_stats", "soft_stats", "trumpet_stats", "palm_stats", "ribbon_stats", "crown_stats", "oriental_stats",
	"station_stats", "opal_stats", "gh_stats"]
var _cached_deps: Dictionary = {}


static func tree_r() -> float:
	return TREE_R if Swap.old_tree_lod() else TREE_R_EXT


func effective_tree_r() -> float:
	return tree_r()


func _lib_to_cache(ck: String, deps: Dictionary) -> void:
	var KBC: GDScript = preload("res://krator/kbuild_cache.gd")
	var st := {}
	for n: String in LIB_STATS:
		st[n] = get(n)
	var r := Resource.new()
	# the passes' static state outside the library goes with it: Opal Valley's floor mix (XaOpal.build_protos); the stations'
	# masks are read again on a hit (_lib_from_cache)
	r.set_meta("d", {"protos": protos, "by_species": by_species, "stats": st, "deps": deps, "sig": lib_signature(protos, by_species),
		"opal_floor_mix": XaOpal.floor_mix.duplicate(true)})
	var t0 := Time.get_ticks_msec()
	var b: int = KBC.save_entry(LIB_CACHE, ck, r)
	print("xa_flora: the library cached (%d MB, %d map files checked) in %d ms" % [b / 1048576, deps.size(), Time.get_ticks_msec() - t0])


func _lib_from_cache(r: Resource) -> bool:
	if r == null or not r.has_meta("d"):
		return false
	var d: Dictionary = r.get_meta("d")
	var KBC: GDScript = preload("res://krator/kbuild_cache.gd")
	if not (d.get("protos") is Dictionary) or not KBC.deps_ok(d.get("deps")):
		return false
	protos = d["protos"]
	by_species = d["by_species"]
	for n: String in LIB_STATS:
		set(n, (d.get("stats", {}) as Dictionary).get(n, {}))
	# the entry as written: its own signature against the one it was written with (a resource that read back short)
	if lib_signature(protos, by_species) != str(d.get("sig", "")):
		protos = {}
		by_species = {}
		return false
	# THE PASSES' STATE OUTSIDE THE LIBRARY, set again (a hit skips the passes): the Opal and God's Hearth placers read their
	# station masks (XaOpal / XaGH load_mask, which the opal and gh passes call) and Opal's floor mix. Without them a warm launch
	# placed Xanadu's understory where Opal Valley's own floor stands (2026-12-19: 376 clusters of op* species swapped)
	var masks_ok := true
	if not opal_stats.is_empty():
		masks_ok = XaOpal.load_mask() and d.get("opal_floor_mix") is Dictionary and not (d["opal_floor_mix"] as Dictionary).is_empty()
		if masks_ok:
			XaOpal.floor_mix = (d["opal_floor_mix"] as Dictionary).duplicate(true)
	if masks_ok and not gh_stats.is_empty():
		masks_ok = XaGH.load_mask()
	if not masks_ok:
		protos = {}
		by_species = {}
		for n2: String in LIB_STATS:
			set(n2, {})
		return false
	lib_ok = not protos.is_empty()
	lib_cached = lib_ok
	if lib_ok and d.get("deps") is Dictionary:
		_cached_deps = d["deps"]
	return lib_ok


func _ready_lib_to_cache(ck_r: String, deps: Dictionary) -> void:
	var KBC: GDScript = preload("res://krator/kbuild_cache.gd")
	var st := {}
	for n: String in LIB_STATS:
		st[n] = get(n)
	var r := Resource.new()
	r.set_meta("d", {
		"protos": protos,
		"by_species": by_species,
		"stats": st,
		"lplant_stats": lplant_stats,
		"opal_lp_st": _opal_lp_st,
		"opal_lp_ms": _opal_lp_ms,
		"ug_grown": _ug_grown,
		"dressed": dressed,
		"lib_line": _lib_line,
		"deps": deps,
		"sig": lib_signature(protos, by_species),
		"opal_floor_mix": XaOpal.floor_mix.duplicate(true),
	})
	var t0 := Time.get_ticks_msec()
	var b: int = KBC.save_entry(READY_CACHE, ck_r, r)
	print("xa_flora: ready post-KLPlant library cached (%d MB) in %d ms" % [b / 1048576, Time.get_ticks_msec() - t0])


func _ready_lib_from_cache(r: Resource) -> bool:
	if r == null or not r.has_meta("d"):
		return false
	var d: Dictionary = r.get_meta("d")
	var KBC: GDScript = preload("res://krator/kbuild_cache.gd")
	if not (d.get("protos") is Dictionary) or not KBC.deps_ok(d.get("deps")):
		return false
	var p_in: Dictionary = d["protos"]
	var b_in: Dictionary = d["by_species"]
	if lib_signature(p_in, b_in) != str(d.get("sig", "")):
		return false
	protos = p_in
	by_species = b_in
	for n: String in LIB_STATS:
		set(n, (d.get("stats", {}) as Dictionary).get(n, {}))
	lplant_stats = d.get("lplant_stats", {})
	_opal_lp_st = d.get("opal_lp_st", {})
	_opal_lp_ms = int(d.get("opal_lp_ms", 0))
	_ug_grown = d.get("ug_grown", {})
	dressed = d.get("dressed", {})
	_lib_line = d.get("lib_line", [lib_counts(protos), str(d.get("sig", ""))])
	var masks_ok := true
	if not opal_stats.is_empty():
		masks_ok = XaOpal.load_mask() and d.get("opal_floor_mix") is Dictionary and not (d["opal_floor_mix"] as Dictionary).is_empty()
		if masks_ok:
			XaOpal.floor_mix = (d["opal_floor_mix"] as Dictionary).duplicate(true)
	if masks_ok and not gh_stats.is_empty():
		masks_ok = XaGH.load_mask()
	if not masks_ok:
		protos = {}
		by_species = {}
		lplant_stats = {}
		_opal_lp_st = {}
		_ug_grown = {}
		for n2: String in LIB_STATS:
			set(n2, {})
		return false
	lib_ok = not protos.is_empty()
	lib_cached = lib_ok
	return lib_ok


## KRATOR_XA_LIB_DUMP=<file prefix>: the library written out part by part (its flags, the mesh's sizes, the material's shader and
## every parameter, a texture by its size) at `stage`, to <prefix>-<stage>.txt, one line a part in key order: a cold and a warm
## launch's dumps diff to what the build cache changed
func _dump_lib(stage: String) -> void:
	var pre := OS.get_environment("KRATOR_XA_LIB_DUMP")
	if pre == "" or not lib_ok:
		return
	var lines: PackedStringArray = []
	var ord := {}
	var ks: Array = protos.keys()
	ks.sort()
	for pkey: String in ks:
		var pi := 0
		for pt_v: Variant in (protos[pkey]["parts"] as Array):
			var pt: Dictionary = pt_v
			var flags: PackedStringArray = []
			for fk: Variant in pt.keys():
				if fk != "mesh" and fk != "material":
					flags.append("%s=%s" % [fk, str(pt[fk]) if not (pt[fk] is Object) else (pt[fk] as Object).get_class()])
			flags.sort()
			var m := pt.get("mesh") as Mesh
			var ms := "null"
			if m != null:
				ms = "%d surf" % m.get_surface_count()
				for s in m.get_surface_count():
					var a: Array = m.surface_get_arrays(s)
					ms += " %d/%d" % [(a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size(), (a[Mesh.ARRAY_INDEX] as PackedInt32Array).size() if a[Mesh.ARRAY_INDEX] != null else 0]
					ms += " smat:" + ("-" if m.surface_get_material(s) == null else m.surface_get_material(s).get_class())
			var mat: Variant = pt.get("material")
			var mt := "null"
			if mat is ShaderMaterial:
				var sm := mat as ShaderMaterial
				var pp: PackedStringArray = []
				if sm.shader != null:
					for u: Dictionary in sm.shader.get_shader_uniform_list():
						var v: Variant = sm.get_shader_parameter(u["name"])
						if v is Texture2D:
							v = "tex%dx%d" % [(v as Texture2D).get_width(), (v as Texture2D).get_height()]
						elif v is Object:
							v = (v as Object).get_class()
						pp.append("%s=%s" % [u["name"], str(v)])
				if not ord.has(sm.get_instance_id()):
					ord[sm.get_instance_id()] = ord.size()
				mt = "m%d %s{%s} next:%s prio:%d" % [int(ord[sm.get_instance_id()]), sm.shader.resource_path if sm.shader != null else "-", ",".join(pp),
					"-" if sm.next_pass == null else sm.next_pass.get_class(), sm.render_priority]
			elif mat is Object:
				mt = (mat as Object).get_class()
			lines.append("%s #%d | %s | %s | %s" % [pkey, pi, ",".join(flags), ms, mt])
			pi += 1
	var f := FileAccess.open("%s-%s.txt" % [pre, stage], FileAccess.WRITE)
	if f != null:
		f.store_string("\n".join(lines))
		f.close()
		print("xa_flora: the library dumped (%s, %d parts)" % [stage, lines.size()])


## the library as a hash: every prototype's key, its parts' meshes (surfaces, vertex and index counts, the AABB), materials'
## classes and flags, and the species' lists. The same library built and cached must give the same signature
static func lib_signature(p: Dictionary, b: Dictionary) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_MD5)
	var keys: Array = p.keys()
	keys.sort()
	for k: Variant in keys:
		var pr: Dictionary = p[k]
		var s := str(k) + "|" + str(pr.get("H", "")) + "|" + str(pr.get("crown_r", ""))
		for part_v: Variant in (pr.get("parts", []) as Array):
			var part: Dictionary = part_v
			var m: Variant = part.get("mesh")
			if m is ArrayMesh:
				var am: ArrayMesh = m
				s += "|m%d" % am.get_surface_count()
				for si in am.get_surface_count():
					s += ",%d/%d" % [am.surface_get_array_len(si), am.surface_get_array_index_len(si)]
				var ab := am.get_aabb()
				s += ",%.3f,%.3f,%.3f,%.3f,%.3f,%.3f" % [ab.position.x, ab.position.y, ab.position.z, ab.size.x, ab.size.y, ab.size.z]
			var mt: Variant = part.get("material")
			s += "|" + (str((mt as Material).get_class()) if mt is Material else "-") + str(part.get("use_colors", ""))
		ctx.update(s.to_utf8_buffer())
	var sp: Array = b.keys()
	sp.sort()
	for k2: Variant in sp:
		ctx.update((str(k2) + str(b[k2])).to_utf8_buffer())
	return ctx.finish().hex_encode()


## the library's size, for the prints: prototypes, parts, vertices
static func lib_counts(p: Dictionary) -> Vector3i:
	var n_parts := 0
	var n_v := 0
	for pr_v: Variant in p.values():
		for part_v: Variant in ((pr_v as Dictionary).get("parts", []) as Array):
			n_parts += 1
			var m: Variant = (part_v as Dictionary).get("mesh")
			if m is ArrayMesh:
				for si in (m as ArrayMesh).get_surface_count():
					n_v += (m as ArrayMesh).surface_get_array_len(si)
	return Vector3i(p.size(), n_parts, n_v)


## Drop non-Xanadu (Oidong / High Rift) prototypes that ov_flora._load_lib left in `protos` (520 items, 1.67M solid vertices
## that xanadu_open never places, which previously ate 84% of _soften_lib's 4-6 s load time).
func _prune_foreign_protos() -> void:
	var keep := {}
	for sp: String in by_species.keys():
		var d: Dictionary = by_species[sp]
		for tier: String in ["hero", "mid", "ug"]:
			for k_v: Variant in (d.get(tier, []) as Array):
				keep[str(k_v)] = true
	for pkey: String in protos.keys():
		if not keep.has(pkey):
			protos.erase(pkey)


## THE LIBRARY'S LAST STEPS, ON ITS WORKER (2026-12-24): the maquis, Opal Valley's KLPLANT trees taken in and every part's material
## dressed, all on the helper's own prototypes. On the main thread, in _adopt_lib, they held one frame 1.4 to 1.9 s
func _finish_lib() -> void:
	var KW: GDScript = preload("res://krator/kworkers.gd")
	_lib_line = [lib_counts(protos), lib_signature(protos, by_species)]   # (the library as read or built, before these steps)
	if maquis_on:
		_add_maquis()
	if not _opal_lp_baked.is_empty() and not KW.cancelled():
		_opal_lp_st = Swap.adopt(protos, _opal_lp_baked, {"opal_dressed": true})
	# KRATOR_XA_PASS=0 draws the library as it came (the look pass's before shots)
	_dump_lib("adopted")
	if OS.get_environment("KRATOR_XA_PASS") != "0" and not KW.cancelled():
		_dress_lib()
	_dump_lib("dressed")


var _lib_line: Array = []           # [lib_counts, lib_signature] of the library as read or built
var _opal_lp_st := {}


## the helper's read done: its prototypes are this node's, and the first lattice is asked for
func _adopt_lib() -> void:
	preload("res://krator/kworkers.gd").join(_lib_task, "xa_flora library read")
	_lib_task = -1
	lib_ok = bool(_lib_helper.get("lib_ok"))
	lib_ms = int(_lib_helper.get("lib_ms"))
	protos = _lib_helper.get("protos")
	by_species = _lib_helper.get("by_species")
	lib_cached = bool(_lib_helper.get("lib_cached"))
	_lib_line = _lib_helper.get("_lib_line")
	if lib_ok and not _lib_line.is_empty():
		var lc: Vector3i = _lib_line[0]
		print("xa_flora: the library %s in %d ms: %d prototypes, %d parts, %d vertices, signature %s" % ["read from the build cache" if lib_cached else "built",
			lib_ms, lc.x, lc.y, lc.z, _lib_line[1]])
	cypress_stats = _lib_helper.get("cypress_stats")
	soft_stats = _lib_helper.get("soft_stats")
	trumpet_stats = _lib_helper.get("trumpet_stats")
	palm_stats = _lib_helper.get("palm_stats")
	ribbon_stats = _lib_helper.get("ribbon_stats")
	crown_stats = _lib_helper.get("crown_stats")
	oriental_stats = _lib_helper.get("oriental_stats")
	station_stats = _lib_helper.get("station_stats")
	opal_stats = _lib_helper.get("opal_stats")
	gh_stats = _lib_helper.get("gh_stats")
	lplant_stats = _lib_helper.get("lplant_stats")
	lplant_far = lplant_stats.get("far", {})
	if not lplant_stats.is_empty():
		print("xa_flora: lplant trees: %d prototypes of %d species, %d triangles (the kit's were %d), in %d ms on the library's worker (%d variant sets from the disk cache), %d far impostors" % [lplant_stats["protos"], lplant_stats["species"], lplant_stats["tris"], lplant_stats["kit_tris"], lplant_stats["ms"], lplant_stats["cache_hits"], lplant_far.size()])
	if not gh_stats.is_empty():
		print("xa_flora: God's Hearth: %d prototypes (%d species in %d stages) in %d ms" % [gh_stats["protos"], gh_stats["species"], gh_stats["stages"], gh_stats["ms"]])
	if not opal_stats.is_empty():
		print("xa_flora: Opal Valley: %d prototypes (%d native species, %d floor species, %d features) in %d ms" % [opal_stats["protos"], opal_stats["native"], opal_stats["floor"], opal_stats["features"], opal_stats["ms"]])
	if not station_stats.is_empty():
		print("xa_flora: built %d station-species prototypes (%d species) and %d kin in %d ms" % [station_stats["protos"], station_stats["species"], station_stats.get("kin", 0), station_stats["ms"]])
	if not cypress_stats.is_empty():
		print("xa_flora: cleaned %d flamecypress cones (%d protruding parts stripped, %d columns subdivided) in %d ms" % [
			cypress_stats["protos"], cypress_stats["stripped"], cypress_stats["columns"], cypress_stats["ms"]])
	if not soft_stats.is_empty():
		print("xa_flora: softened %d solid/bark meshes (%d vertices) in %d ms" % [soft_stats["meshes"], soft_stats["vertices"], soft_stats["ms"]])
	if not trumpet_stats.is_empty():
		print("xa_flora: upgraded %d trumpet funnel meshes and %d lotus bloom parts in %d ms" % [trumpet_stats["cups"], trumpet_stats["blooms"], trumpet_stats["ms"]])
	if not palm_stats.is_empty():
		print("xa_flora: rebuilt %d 3D palm/tree-fern crowns (%d trunks collared, %d fan crowns seated) in %d ms" % [
			palm_stats["palms"], palm_stats["trunks"], palm_stats["fans"], palm_stats["ms"]])
	if not ribbon_stats.is_empty():
		print("xa_flora: stretched %d hanging ribbon parts (%d chains) in %d ms" % [ribbon_stats["meshes"], ribbon_stats["chains"], ribbon_stats["ms"]])
	if not crown_stats.is_empty():
		print("xa_flora: rounded %d tapered rods, seated %d crown clumps, grafted %d woody sub-twigs and de-gridded %d crown meshes in %d ms" % [
			crown_stats.get("rods", 0), crown_stats["seated"], crown_stats.get("twigs", 0), crown_stats["meshes"], crown_stats["ms"]])
	if not oriental_stats.is_empty():
		print("xa_flora: built %d orientalist flora prototypes (%d species) in %d ms" % [oriental_stats["protos"], oriental_stats["species"], oriental_stats["ms"]])
	var op_st: Dictionary = _lib_helper.get("_opal_lp_st")
	var op_lp_ms := int(_lib_helper.get("_opal_lp_ms"))
	_ug_grown = _lib_helper.get("_ug_grown")
	dressed = _lib_helper.get("dressed")
	_lib_helper.free()
	_lib_helper = null
	if lib_ok and not op_st.is_empty():
		var op_far: Dictionary = op_st.get("far", {})
		if not op_far.is_empty():
			lplant_far.merge(op_far, true)
		print("xa_flora: lplant opal: %d prototypes of %d species, %d triangles (old %d), in %d ms on worker, %d far impostors" % [op_st["protos"], op_st["species"], op_st["tris"], op_st["kit_tris"], op_lp_ms, op_far.size()])
	if lib_ok and OS.get_environment("KRATOR_XA_PASS") != "0":
		_ensure_dream_air()
	# a lattice asked for while the library read was placed from no species: dropped, and the eye's asked for again (waited
	# on before the library grows below: that lattice reads protos and by_species on its worker)
	if _task != -1:
		preload("res://krator/kworkers.gd").join(_task)
		_task = -1
	if lib_ok and not _ug_grown.is_empty():
		var ug_st: Dictionary = Undergrowth.adopt(protos, by_species, _ug_grown)
		undergrown = true
		print("xa_flora: the low plants out of real leaves: %d kinds, %d prototypes, %d corners, in %d ms on the library's worker" % [
			ug_st["kinds"], ug_st["protos"], ug_st["corners"], int(_ug_grown["ms"])])      # (Oidong's and the High Rift's join in _merge_oh)
	_far_cache_centre = Vector2(INF, INF)
	# Oidong Valley's and the High Rift's own flora (xa_oh.gd: oh_flora.gd's five-stage species, already dressed), after the
	# dresser so its passes never see their parts. Built on a worker into its own library (7.4 s on the main thread froze the
	# walk), merged in _process between lattices (_merge_oh)
	if lib_ok and not OS.get_environment("KRATOR_XA_SKIP").split(",", false).has("oh") and XaOH.load_masks():
		var repo_oh := ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
		_oh_lib = {}
		_oh_task = WorkerThreadPool.add_task(func() -> void:
			# (the build cache as the library's: the masks, the texture folders, the switches, the scripts; its map reads checked)
			var KW_oh: GDScript = preload("res://krator/kworkers.gd")
			if KW_oh.cancelled():
				return
			var KBC: GDScript = preload("res://krator/kbuild_cache.gd")
			var ck_oh := ""
			var P := {}
			var B := {}
			var st := {}
			var oh_lp_st := {}
			var oh_lp_ms := 0
			var oh_hit := false
			var oh_deps := {}
			if KBC.enabled():
				ck_oh = KBC.key(["xa_oh protos", KBC.dir_stat("res://data/xanadu-sphere/biomes"), KBC.dir_stat(repo_oh + "/core/materials/library"),
					KBC.args(), KratorKmat.vram_mode()], ["res://xanadu/xa_oh.gd", "res://xanadu/xa_flora.gd"])
				var r: Resource = KBC.load_entry("xa_oh_protos", ck_oh)
				var d: Dictionary = r.get_meta("d") if r != null and r.has_meta("d") else {}
				if d.get("protos") is Dictionary and KBC.deps_ok(d.get("deps")) \
						and lib_signature(d["protos"], d["by_species"]) == str(d.get("sig", "")):
					P = d["protos"]
					B = d["by_species"]
					st = (d.get("stats", {}) as Dictionary).duplicate()
					st["cached"] = true
					oh_deps = d.get("deps", {})
					oh_hit = true
				else:
					KratorCook.log_begin()
			if KW_oh.cancelled():
				return
			if not oh_hit:
				st = XaOH.build_protos(P, B, repo_oh, {})
				if ck_oh != "" and not KW_oh.cancelled():
					oh_deps = KBC.deps(KratorCook.log_end())
					var rs := Resource.new()
					rs.set_meta("d", {"protos": P, "by_species": B, "stats": st, "deps": oh_deps, "sig": lib_signature(P, B)})
					KBC.save_entry("xa_oh_protos", ck_oh, rs)
			if KW_oh.cancelled():
				return
			if not Swap.old_tiers():
				XaOH.give_tiers(P, B)
			var lpo_env := OS.get_environment("KRATOR_LPLANT_OIDONG").strip_edges()
			if lpo_env != "0" and not KW_oh.cancelled():
				var sp_list := PackedStringArray(["*"]) if (lpo_env == "" or lpo_env == "1") else lpo_env.split(",", false)
				var oh_job := Swap.plan(P, B, Swap.keys_for(sp_list, "oi."), "oi.", Swap.STAGE_TIERS)
				if not oh_job.is_empty():
					var oh_t0 := Time.get_ticks_msec()
					var oh_baked := Swap.bake(oh_job, 7)
					oh_lp_st = Swap.adopt(P, oh_baked, {"oh_dressed": true})
					oh_lp_ms = Time.get_ticks_msec() - oh_t0
			if KW_oh.cancelled():
				return
			_oh_lib = {"protos": P, "by_species": B, "stats": st, "lplant_stats": oh_lp_st, "lplant_ms": oh_lp_ms}, true, "xa_flora: Oidong & High Rift")
		preload("res://krator/kworkers.gd").track(_oh_task, "xa_flora Oidong library")
	# KLPLANT TWIGS ON THE KITS' TREES (krator/lplant/README.md), off unless asked: KRATOR_LPLANT_GRAFT=<species>,... grows
	# L-system twig sprays off those species' rod boughs, one more part a prototype (awaiting the owner's look, 2026-12-15)
	var lp_sp := OS.get_environment("KRATOR_LPLANT_GRAFT").split(",", false)
	if lp_sp == PackedStringArray(["*"]):
		lp_sp = PackedStringArray(by_species.keys())
	if lib_ok and not lp_sp.is_empty():
		var lp: Dictionary = preload("res://krator/lplant/lplant_graft.gd").graft_protos(protos, by_species, lp_sp, 1215)
		print("xa_flora: lplant grafts: %d prototypes, %d sprays, %d triangles in %d ms" % [lp["protos"], lp["sprays"], lp["tris"], lp["ms"]])
	_ensure_wildflowers()
	_centre = Vector2(INF, INF)
	if lib_ok:
		_request(_eye())
	else:
		push_warning("flora: the library at %s did not load" % _lib_dir())


const CROWN_N := 0.25               # how far a crown's cards turn toward the crown's outward normal (foliage.gdshader crown_c.w)
const CROWN_SHADE := 0.35           # the depth of a crown's inner shade (crown_b.w: on the ambient light only, AO)
const CROWN_GLOW := 0.55            # a crown's leaves' translucency (foliage.gdshader back_light; 0.30 by default)
const PETAL_GLOW := 0.75            # a flower card's: a petal is thinner than a leaf
var dressed := {}                   # what _dress_lib did: {"crowns": parts given a crown}


## THE LOOK PASS ON THE LIBRARY (2026-12-08): each prototype's leaves are one whole crown, so the card's own normal and the
## clump AO (both made for a single clump) light it as a flat sheet. Each leaf part gets its own copy of its material with
## the crown's box from its mesh: shaded as a mass, darker low and deep inside. Other scenes on the library keep theirs
const SOFT_COS := 0.57              # cos 55 deg: faces meeting at less than this share their normal at the seam
const BARK_SOFT_COS := 0.26         # cos ~75 deg: rounds 5- and 6-sided BIO.tube limbs while keeping 90 deg end-caps crisp
var cypress_stats := {}
var soft_stats := {}
var trumpet_stats := {}
var palm_stats := {}
var ribbon_stats := {}
var crown_stats := {}
var oriental_stats := {}
var station_stats := {}
var oh_stats := {}                  # Oidong Valley's and the High Rift's prototypes (xa_oh.gd), once merged
var _oh_task := -1                  # their build on a worker
var _oh_lib := {}                   # what it built: {protos, by_species, stats}
var gh_stats := {}                  # God's Hearth's prototypes (xa_godshearth.gd): its four trees in five stages, three floor species
var opal_stats := {}                # Opal Valley's prototypes (xa_opal.gd): natives in their stages, the stations' floor
var _dream_air: Node3D = null


## THE STATIONS' KIN (xa_station_flora.gd's header): kin -> [base, crown (xz) scale, height scale], BIO.kin's own scales.
## The cloud forest (stations/cloud/87-host-cloud.js), the Rift floor's tall Vale cousins x1.35 to 2.2 (stations/floor/
## 87-host-floor.js), the cloud cherry (oidong's cherry: _take_proto takes it into the library under that name)
const KIN := {
	"cloudtrumpet": ["lotustrumpet", 1.1, 1.3],
	"cloudhaze": ["hazeblossom", 0.8, 1.25],
	"mistfern": ["cloudfern", 1.15, 1.35],
	"talldawnredwood": ["dawnredwood", 1.5, 1.8],
	"tallwingnut": ["wingnut", 1.6, 1.7],
	"tallhazeblossom": ["hazeblossom", 1.5, 1.6],
	"talllotustrumpet": ["lotustrumpet", 1.7, 2.0],
	"tallwisteria": ["wisteria", 1.6, 1.5],
	"tallagatetree": ["agatetree", 1.8, 2.2],
	"tallhyrcanoak": ["hyrcanoak", 1.6, 1.6],
	"tallcloudfern": ["cloudfern", 1.4, 1.8],
	"tallcacao": ["cacao", 1.3, 1.35],
	"tallvioletplantain": ["violetplantain", 1.5, 1.9],
}
## the floor's tall cousins stand where the Vale's species have come down to the Rift's floor: under this (drawn metres: height
## version c draws the floor's -1,362 to -1,706 m between -730 m, Lake Qiblai, and -907 m, the drawn region's lowest ground)
const FLOOR_Y := -700.0
const TALL := {"dawnredwood": "talldawnredwood", "wingnut": "tallwingnut", "hazeblossom": "tallhazeblossom",
	"lotustrumpet": "talllotustrumpet", "wisteria": "tallwisteria", "agatetree": "tallagatetree", "hyrcanoak": "tallhyrcanoak",
	"cloudfern": "tallcloudfern", "cacao": "tallcacao", "violetplantain": "tallvioletplantain"}
const CLOUDKIN := {"lotustrumpet": "cloudtrumpet", "hazeblossom": "cloudhaze", "cloudfern": "mistfern"}


## the library's prototypes: the Xanadu kit's, and oidong's cherry as the cloud cherry (EXCHANGES.md "oidong <-> xanadu")
func _take_proto(pr: Dictionary) -> bool:
	if str(pr.get("kit", "")) == "oidong" and str(pr.get("species", "")) == "cherry":
		pr["species"] = "cloudcherry"
		return true
	return super._take_proto(pr)


## each kin a view of its base's prototypes with its scale (on the library's worker, after the stations' species)
func _add_kin() -> void:
	var n := 0
	for k: String in KIN.keys():
		var row: Array = KIN[k]
		if not by_species.has(str(row[0])):
			continue
		var rec: Dictionary = (by_species[str(row[0])] as Dictionary).duplicate()
		rec["kin_scale"] = Vector2(float(row[1]), float(row[2]))
		by_species[k] = rec
		n += 1
	var st: Dictionary = get("station_stats")
	st["kin"] = n
# Six clean, 100% disjoint, balanced-luminance (195..235) botanical lotus blossom cells from biomes/xanadu/tex/lotus.albedo.webp
const LOTUS_CELLS := [
	Rect2(0.027, 0.039, 0.314, 0.291),
	Rect2(0.670, 0.037, 0.311, 0.285),
	Rect2(0.021, 0.361, 0.314, 0.273),
	Rect2(0.670, 0.348, 0.310, 0.304),
	Rect2(0.020, 0.662, 0.314, 0.295),
	Rect2(0.670, 0.660, 0.309, 0.285),
]
# Flush-top multi-cell cutouts stretched continuously across 2/3/4-segment BIO.geo.ribbon chains (zero mid-air horizontal breaks)
const BEARD_CELLS := [
	Rect2(0.049, 0.023, 0.252, 0.309), Rect2(0.383, 0.023, 0.236, 0.309), Rect2(0.713, 0.023, 0.227, 0.307),
	Rect2(0.053, 0.348, 0.248, 0.307), Rect2(0.375, 0.348, 0.250, 0.309), Rect2(0.734, 0.348, 0.184, 0.309),
	Rect2(0.037, 0.672, 0.266, 0.309), Rect2(0.375, 0.672, 0.250, 0.309), Rect2(0.701, 0.670, 0.262, 0.311),
]
const WILLOW_CELLS := [
	Rect2(0.086, 0.010, 0.197, 0.322), Rect2(0.414, 0.010, 0.170, 0.322), Rect2(0.697, 0.010, 0.223, 0.322),
	Rect2(0.078, 0.336, 0.201, 0.330), Rect2(0.408, 0.336, 0.184, 0.330), Rect2(0.697, 0.336, 0.219, 0.330),
	Rect2(0.066, 0.670, 0.232, 0.285), Rect2(0.414, 0.670, 0.164, 0.293), Rect2(0.699, 0.670, 0.236, 0.293),
]
const RACEME_CELLS := [
	Rect2(0.018, 0.658, 0.309, 0.322), Rect2(0.352, 0.658, 0.301, 0.324), Rect2(0.676, 0.658, 0.289, 0.324),
]
const HANG_CELLS := [Rect2(0.184, 0.016, 0.631, 0.936)]
# Individual bough-bush & sprig cells of every 3x3 atlas sheet so single quads never render a 9-sprig tic-tac-toe dot grid
const SHELFOAK_CELLS := [
	Rect2(0.019, 0.031, 0.291, 0.271), Rect2(0.350, 0.018, 0.297, 0.285), Rect2(0.678, 0.025, 0.308, 0.277),
	Rect2(0.015, 0.354, 0.301, 0.279), Rect2(0.350, 0.354, 0.301, 0.279), Rect2(0.680, 0.348, 0.308, 0.286),
	Rect2(0.012, 0.691, 0.308, 0.277), Rect2(0.347, 0.684, 0.301, 0.285), Rect2(0.680, 0.688, 0.308, 0.281),
]
const BEECH_CELLS := [
	Rect2(0.024, 0.014, 0.272, 0.308), Rect2(0.368, 0.014, 0.251, 0.309), Rect2(0.703, 0.014, 0.262, 0.307),
	Rect2(0.033, 0.343, 0.263, 0.307), Rect2(0.354, 0.343, 0.292, 0.308), Rect2(0.707, 0.343, 0.258, 0.308),
	Rect2(0.032, 0.672, 0.273, 0.310), Rect2(0.361, 0.672, 0.274, 0.310), Rect2(0.699, 0.672, 0.267, 0.312),
]
const NEEDLE_SHEET_CELLS := [
	Rect2(0.016, 0.016, 0.304, 0.304), Rect2(0.346, 0.016, 0.308, 0.304), Rect2(0.676, 0.016, 0.308, 0.304),
	Rect2(0.016, 0.346, 0.304, 0.308), Rect2(0.346, 0.346, 0.308, 0.308), Rect2(0.676, 0.346, 0.308, 0.308),
	Rect2(0.016, 0.676, 0.304, 0.308), Rect2(0.346, 0.676, 0.308, 0.308), Rect2(0.676, 0.676, 0.308, 0.308),
]
const GINKGO_SHEET_CELLS := [
	Rect2(0.018, 0.016, 0.302, 0.308), Rect2(0.348, 0.016, 0.304, 0.308), Rect2(0.678, 0.016, 0.306, 0.308),
	Rect2(0.018, 0.346, 0.302, 0.308), Rect2(0.348, 0.346, 0.304, 0.308), Rect2(0.678, 0.346, 0.306, 0.308),
	Rect2(0.018, 0.676, 0.302, 0.310), Rect2(0.348, 0.676, 0.304, 0.310), Rect2(0.678, 0.676, 0.306, 0.310),
]
const FEATHER_SHEET_CELLS := [
	Rect2(0.016, 0.016, 0.306, 0.306), Rect2(0.346, 0.016, 0.308, 0.306), Rect2(0.676, 0.016, 0.308, 0.306),
	Rect2(0.016, 0.346, 0.306, 0.308), Rect2(0.346, 0.346, 0.308, 0.308), Rect2(0.676, 0.346, 0.308, 0.308),
	Rect2(0.016, 0.676, 0.306, 0.310), Rect2(0.346, 0.676, 0.308, 0.310), Rect2(0.676, 0.676, 0.308, 0.310),
]
# Top 6 cherry/plum blossom spray cells only (rows 0-1; row 2 of blossom.albedo.webp holds hanging wisteria racemes!)
const BLOSSOM_SHEET_CELLS := [
	Rect2(0.016, 0.016, 0.306, 0.304), Rect2(0.346, 0.016, 0.308, 0.304), Rect2(0.676, 0.016, 0.308, 0.304),
	Rect2(0.016, 0.346, 0.306, 0.304), Rect2(0.346, 0.346, 0.308, 0.304), Rect2(0.676, 0.346, 0.308, 0.304),
]
const FAN_WHEEL_CELLS := [
	Rect2(0.344, 0.014, 0.312, 0.312),
	Rect2(0.344, 0.340, 0.312, 0.316),
	Rect2(0.344, 0.670, 0.312, 0.316),
]
const STRAIGHT_FROND_RECT := Rect2(0.060, 0.030, 0.880, 0.950)
const OLIVE_CELLS := [Rect2(0.037, 0.010, 0.926, 0.943)]


## Clean 0|31|* (flamecypress) spiral cones: strip the random protruding BIO.beam('rod') sticks and sparse 3x3 needle cards
## that poked out of the green cypress shell at random heights (reading as another plant trapped inside the cone), and round
## the 12-segment spiral xleaf lathe column to 24 smooth segments.
func _clean_cypress_cones() -> void:
	var t0 := Time.get_ticks_msec()
	var n_protos := 0
	var n_stripped := 0
	var n_cols := 0
	var col_done := {}
	for pkey: String in protos.keys():
		if not pkey.begins_with("0|31|"):
			continue
		var old_parts: Array = protos[pkey]["parts"]
		var kept: Array = []
		var touched := false
		for pt_v: Variant in old_parts:
			var pt: Dictionary = pt_v
			var sm := pt.get("material") as ShaderMaterial
			var mesh := pt.get("mesh") as ArrayMesh
			if sm != null and (sm.shader == KratorBiome.FOLIAGE or KratorKmat.is_lib(sm.shader)):
				n_stripped += 1
				touched = true
				continue
			if sm != null and sm.shader == KratorBiome.BARK and mesh != null and mesh.get_surface_count() > 0:
				var atex := sm.get_shader_parameter("albedo_tex") as Texture2D
				if atex != null and atex.get_width() == atex.get_height():
					if col_done.has(mesh):
						pt["mesh"] = col_done[mesh]
					else:
						var sub_m := _subdivide_lathe_column(mesh)
						col_done[mesh] = sub_m
						pt["mesh"] = sub_m
						if sub_m != mesh:
							n_cols += 1
							touched = true
			kept.append(pt)
		if touched:
			protos[pkey]["parts"] = kept
			n_protos += 1
	cypress_stats = {"protos": n_protos, "stripped": n_stripped, "columns": n_cols, "ms": Time.get_ticks_msec() - t0}


static func _subdivide_lathe_column(mesh: ArrayMesh) -> ArrayMesh:
	var arr := mesh.surface_get_arrays(0)
	if not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array) or not (arr[Mesh.ARRAY_NORMAL] is PackedVector3Array) or not (arr[Mesh.ARRAY_TEX_UV] is PackedVector2Array):
		return mesh
	var V_in: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var N_in: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var UV_in: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
	var C_in: PackedColorArray = arr[Mesh.ARRAY_COLOR] if arr[Mesh.ARRAY_COLOR] is PackedColorArray else PackedColorArray()
	var idx_in: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
	var has_col := C_in.size() == V_in.size()
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var UV0 := PackedVector2Array()
	var C := PackedColorArray()
	if not idx_in.is_empty():
		V.resize(idx_in.size())
		N.resize(idx_in.size())
		UV0.resize(idx_in.size())
		if has_col:
			C.resize(idx_in.size())
		for k in idx_in.size():
			var vi := idx_in[k]
			V[k] = V_in[vi]
			N[k] = N_in[vi]
			UV0[k] = UV_in[vi]
			if has_col:
				C[k] = C_in[vi]
	else:
		V = V_in
		N = N_in
		UV0 = UV_in
		C = C_in
	var n_tri := int(V.size() / 3)
	if n_tri < 12:
		return mesh
	var ring_sum := {}
	var ring_cnt := {}
	for i in V.size():
		var qy := roundi(V[i].y * 250.0)
		ring_sum[qy] = (ring_sum.get(qy, Vector3.ZERO) as Vector3) + V[i]
		ring_cnt[qy] = int(ring_cnt.get(qy, 0)) + 1
	var sv := PackedVector3Array()
	var sn := PackedVector3Array()
	var suv := PackedVector2Array()
	var sc := PackedColorArray()
	var any_split := false
	for t in n_tri:
		var i0 := t * 3
		var i1 := i0 + 1
		var i2 := i0 + 2
		var split_e := -1
		var pairs := [[i0, i1], [i1, i2], [i2, i0]]
		for e in 3:
			var a: int = pairs[e][0]
			var b: int = pairs[e][1]
			if absf(V[a].y - V[b].y) < 0.004 and V[a].distance_squared_to(V[b]) > 1e-6:
				split_e = e
				break
		if split_e < 0:
			for ik: int in [i0, i1, i2]:
				sv.append(V[ik]); sn.append(N[ik]); suv.append(UV0[ik])
				if has_col:
					sc.append(C[ik])
			continue
		any_split = true
		var ea := i0 if split_e == 0 else (i1 if split_e == 1 else i2)
		var eb := i1 if split_e == 0 else (i2 if split_e == 1 else i0)
		var qy_e := roundi(V[ea].y * 250.0)
		var ctr_r: Vector3 = (ring_sum.get(qy_e, Vector3.ZERO) as Vector3) / float(maxi(1, int(ring_cnt.get(qy_e, 1))))
		var ra := Vector2(V[ea].x - ctr_r.x, V[ea].z - ctr_r.z)
		var rb := Vector2(V[eb].x - ctr_r.x, V[eb].z - ctr_r.z)
		var r_mid := 0.5 * (ra.length() + rb.length())
		var r_dir := (ra + rb).normalized()
		var m_v := 0.5 * (V[ea] + V[eb])
		if r_dir.length_squared() > 0.25 and r_mid > 0.02:
			m_v = Vector3(ctr_r.x + r_dir.x * r_mid, 0.5 * (V[ea].y + V[eb].y), ctr_r.z + r_dir.y * r_mid)
		var m_n := (N[ea] + N[eb]).normalized()
		var m_uv := 0.5 * (UV0[ea] + UV0[eb])
		var m_c := 0.5 * (C[ea] + C[eb]) if has_col else Color.WHITE
		if split_e == 0:
			sv.append_array([V[i0], m_v, V[i2], m_v, V[i1], V[i2]])
			sn.append_array([N[i0], m_n, N[i2], m_n, N[i1], N[i2]])
			suv.append_array([UV0[i0], m_uv, UV0[i2], m_uv, UV0[i1], UV0[i2]])
			if has_col:
				sc.append_array([C[i0], m_c, C[i2], m_c, C[i1], C[i2]])
		elif split_e == 1:
			sv.append_array([V[i0], V[i1], m_v, V[i0], m_v, V[i2]])
			sn.append_array([N[i0], N[i1], m_n, N[i0], m_n, N[i2]])
			suv.append_array([UV0[i0], UV0[i1], m_uv, UV0[i0], m_uv, UV0[i2]])
			if has_col:
				sc.append_array([C[i0], C[i1], m_c, C[i0], m_c, C[i2]])
		else:
			sv.append_array([V[i0], V[i1], m_v, m_v, V[i1], V[i2]])
			sn.append_array([N[i0], N[i1], m_n, m_n, N[i1], N[i2]])
			suv.append_array([UV0[i0], UV0[i1], m_uv, m_uv, UV0[i1], UV0[i2]])
			if has_col:
				sc.append_array([C[i0], C[i1], m_c, m_c, C[i1], C[i2]])
	if not any_split:
		return mesh
	var out_arr := []
	out_arr.resize(Mesh.ARRAY_MAX)
	out_arr[Mesh.ARRAY_VERTEX] = sv
	out_arr[Mesh.ARRAY_NORMAL] = sn
	out_arr[Mesh.ARRAY_TEX_UV] = suv
	if has_col:
		out_arr[Mesh.ARRAY_COLOR] = sc
	var out_m := ArrayMesh.new()
	out_m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out_arr)
	return KratorCook.cook_mesh(out_m)


## THE PALM & TREE-FERN 3D CROWN PASS (0|23|* cloudfern, 0|36|* emberpalm, 0|25|* silverfan):
##   1. Replaces B[23]/B[36]'s flat 2D horizontal bigfrond planes (whose horizontal main crown vanished at grazing camera
##      angles and left 3..5 upper fronds hovering +0.5 m above the flat-cut trunk) with a 3-whorl 3D arched, V-folded,
##      parabolically drooping pinnate frond crown rooted directly inside a fibrous trunk-head collar (0.00 m gap), visible
##      cleanly from 1 m out to 1.5 km, plus tucks trunk moss mats onto the leaned trunk wall.
##   2. Seats 0|25|* (silverfan) fan-palm wheels directly onto their forked wood tips with 3D palm-cup camber and UV2 sway anchor.
func _upgrade_palms(use_sheet: bool) -> void:
	var t0 := Time.get_ticks_msec()
	var n_palms := 0
	var n_trunks := 0
	var n_fans := 0
	var trunk_info_cache := {}
	for pkey: String in protos.keys():
		if not pkey.begins_with("0|"):
			continue
		var sp_idx := int(pkey.get_slice("|", 1))
		if not (sp_idx in [23, 25, 36]):
			continue
		var is_hero := pkey.ends_with("|2")
		var seed_base := pkey.hash()
		var proto_parts: Array = protos[pkey]["parts"]
		if sp_idx in [23, 36]:
			var t_info := {}
			for pt_v: Variant in proto_parts:
				var pt: Dictionary = pt_v
				var wm := pt.get("mesh") as ArrayMesh
				var wsm := pt.get("material") as ShaderMaterial
				if wm == null or wsm == null or wm.get_surface_count() == 0:
					continue
				if wsm.shader == KratorBiome.BARK or KratorKmat.is_lib(wsm.shader):
					if trunk_info_cache.has(wm):
						t_info = trunk_info_cache[wm]
					else:
						t_info = _cap_palm_trunk(wm)
						trunk_info_cache[wm] = t_info
						if (t_info.get("mesh") as ArrayMesh) != wm:
							n_trunks += 1
					pt["mesh"] = t_info["mesh"]
					break
			if t_info.is_empty():
				continue
			var foot_ctr: Vector3 = t_info["foot_ctr"]
			var top_ctr: Vector3 = t_info["top_ctr"]
			var r_foot := float(t_info["r_foot"])
			var r_top := float(t_info["r_top"])
			var trunk_axis: Vector3 = t_info["axis"]
			for pt_v: Variant in proto_parts:
				var pt: Dictionary = pt_v
				var fm := pt.get("mesh") as ArrayMesh
				var fsm := pt.get("material") as ShaderMaterial
				if fm == null or fsm == null or fsm.shader != KratorBiome.FOLIAGE or fm.get_surface_count() == 0:
					continue
				var at := float(fsm.get_shader_parameter("alpha_test"))
				if absf(at - 0.30) < 0.025:
					pt["mesh"] = _tuck_palm_moss(fm, foot_ctr, top_ctr, r_foot, r_top)
				elif absf(at - 0.42) < 0.03:
					var bb := fm.get_aabb()
					var crown_r := clampf(0.46 * maxf(bb.size.x, bb.size.z), 2.5, 6.6)
					var base_col := _sample_mean_vcol(fm, Color(0.28, 0.72, 0.18) if sp_idx == 23 else Color(0.96, 0.32, 0.05))
					pt["mesh"] = _build_palm_crown_mesh(top_ctr, trunk_axis, r_top, crown_r, sp_idx, base_col, seed_base, is_hero, use_sheet)
					pt["palm_3d_crown"] = true
					pt["uv2_anchored"] = true
					n_palms += 1
		elif sp_idx == 25:
			var wood_pts := PackedVector3Array()
			for pt_v: Variant in proto_parts:
				var pt: Dictionary = pt_v
				var wm := pt.get("mesh") as ArrayMesh
				var wsm := pt.get("material") as ShaderMaterial
				if wm == null or wsm == null or wm.get_surface_count() == 0:
					continue
				if wsm.shader == KratorBiome.BARK or KratorKmat.is_lib(wsm.shader):
					_collect_dense_wood_points(wm, wood_pts)
			for pt_v: Variant in proto_parts:
				var pt: Dictionary = pt_v
				var fm := pt.get("mesh") as ArrayMesh
				var fsm := pt.get("material") as ShaderMaterial
				if fm == null or fsm == null or fsm.shader != KratorBiome.FOLIAGE or fm.get_surface_count() == 0:
					continue
				if absf(float(fsm.get_shader_parameter("alpha_test")) - 0.45) < 0.03:
					var fan_m := _rebuild_silverfan_mesh(fm, wood_pts, seed_base, use_sheet)
					if fan_m != fm:
						pt["mesh"] = fan_m
						if use_sheet:
							pt["fan_sheet"] = true
						pt["uv2_anchored"] = true
						n_fans += 1
	palm_stats = {"palms": n_palms, "trunks": n_trunks, "fans": n_fans, "ms": Time.get_ticks_msec() - t0}


static func _sample_mean_vcol(mesh: ArrayMesh, fallback: Color) -> Color:
	var arr := mesh.surface_get_arrays(0)
	if not (arr[Mesh.ARRAY_COLOR] is PackedColorArray):
		return fallback
	var C: PackedColorArray = arr[Mesh.ARRAY_COLOR]
	if C.is_empty():
		return fallback
	var acc := Color(0.0, 0.0, 0.0, 0.0)
	var cnt := mini(36, C.size())
	var step := maxi(1, int(C.size() / cnt))
	var taken := 0
	var i := 0
	while i < C.size() and taken < cnt:
		acc += C[i]
		taken += 1
		i += step
	return (acc / float(maxi(1, taken))) if taken > 0 else fallback


static func _cap_palm_trunk(mesh: ArrayMesh) -> Dictionary:
	var arr := mesh.surface_get_arrays(0)
	if not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array):
		return {"mesh": mesh, "foot_ctr": Vector3.ZERO, "top_ctr": Vector3(0.0, 8.0, 0.0), "r_foot": 0.45, "r_top": 0.25, "axis": Vector3.UP}
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var C: PackedColorArray = arr[Mesh.ARRAY_COLOR] if arr[Mesh.ARRAY_COLOR] is PackedColorArray else PackedColorArray()
	var has_col := C.size() == V.size()
	var min_y := 1e9
	var max_y := -1e9
	for p in V:
		if p.y < min_y:
			min_y = p.y
		if p.y > max_y:
			max_y = p.y
	var f_sum := Vector3.ZERO
	var f_cnt := 0
	var t_sum := Vector3.ZERO
	var t_cnt := 0
	var col_sum := Color(0.0, 0.0, 0.0, 0.0)
	for i in V.size():
		var p := V[i]
		if p.y <= min_y + 0.65:
			f_sum += p
			f_cnt += 1
		if p.y >= max_y - 0.22:
			t_sum += p
			t_cnt += 1
			if has_col:
				col_sum += C[i]
	var foot_ctr := (f_sum / float(f_cnt)) if f_cnt > 0 else Vector3(0.0, min_y, 0.0)
	var top_ctr := (t_sum / float(t_cnt)) if t_cnt > 0 else Vector3(0.0, max_y, 0.0)
	var top_col := (col_sum / float(t_cnt)) if (has_col and t_cnt > 0) else Color(0.32, 0.24, 0.18, 1.0)
	var rf_acc := 0.0
	var rt_acc := 0.0
	for p in V:
		if p.y <= min_y + 0.65:
			rf_acc += Vector2(p.x - foot_ctr.x, p.z - foot_ctr.z).length()
		if p.y >= max_y - 0.22:
			rt_acc += Vector2(p.x - top_ctr.x, p.z - top_ctr.z).length()
	var r_foot := clampf(rf_acc / float(maxi(1, f_cnt)), 0.22, 1.25)
	var r_top := clampf(rt_acc / float(maxi(1, t_cnt)), 0.12, 0.55)
	var axis_raw := top_ctr - foot_ctr
	var axis := axis_raw.normalized() if axis_raw.length_squared() > 0.04 else Vector3.UP
	# Append a dark fibrous petiolar crownhead sheath over top_ctr so the flat cylinder cut is never exposed from below
	var twigs := [[
		top_ctr - axis * 0.20,
		top_ctr + axis * 0.05,
		top_ctr + axis * 0.22,
		r_top * 1.08,
		r_top * 0.86,
		0.03,
		Color(top_col.r * 0.72, top_col.g * 0.68, top_col.b * 0.62, 1.0),
	]]
	var capped := _append_twigs_to_wood_mesh(mesh, twigs, 8)
	return {
		"mesh": capped,
		"foot_ctr": foot_ctr,
		"top_ctr": top_ctr,
		"r_foot": r_foot,
		"r_top": r_top,
		"axis": axis,
	}


static func _tuck_palm_moss(mesh: ArrayMesh, foot_ctr: Vector3, top_ctr: Vector3, r_foot: float, r_top: float) -> ArrayMesh:
	var arr := mesh.surface_get_arrays(0)
	if not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array):
		return mesh
	var V: PackedVector3Array = (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()
	var stride := 18 if (V.size() >= 18 and (V.size() % 18) == 0) else (6 if (V.size() >= 6 and (V.size() % 6) == 0) else 0)
	if stride == 0:
		return mesh
	var h_span := maxf(0.5, top_ctr.y - foot_ctr.y)
	var n_grp := int(V.size() / stride)
	for g in n_grp:
		var gb := g * stride
		var mc := Vector3.ZERO
		for k in stride:
			mc += V[gb + k]
		mc /= float(stride)
		var ty := clampf((mc.y - foot_ctr.y) / h_span, 0.08, 0.90)
		var ax_p := foot_ctr.lerp(top_ctr, ty)
		var r_here := lerpf(r_foot, r_top, ty)
		var rad_xz := Vector2(mc.x - ax_p.x, mc.z - ax_p.z)
		var dir_xz := rad_xz.normalized() if rad_xz.length_squared() > 1e-5 else Vector2.RIGHT
		var target := Vector3(ax_p.x + dir_xz.x * (r_here * 0.80), ax_p.y, ax_p.z + dir_xz.y * (r_here * 0.80))
		var delta := target - mc
		for k in stride:
			V[gb + k] += delta
	arr[Mesh.ARRAY_VERTEX] = V
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], _surface_lods(mesh, 0))
	if mesh.shadow_mesh != null:
		out.shadow_mesh = mesh.shadow_mesh
	return out


static func _build_palm_crown_mesh(top_ctr: Vector3, trunk_axis: Vector3, r_top: float, crown_r: float,
		_sp_idx: int, base_col: Color, seed_base: int, is_hero: bool, use_sheet: bool) -> ArrayMesh:
	var out_v := PackedVector3Array()
	var out_n := PackedVector3Array()
	var out_uv := PackedVector2Array()
	var out_uv2 := PackedVector2Array()
	var out_c := PackedColorArray()
	var out_idx := PackedInt32Array()
	var rc := STRAIGHT_FROND_RECT if use_sheet else Rect2(0.0, 0.0, 1.0, 1.0)
	var segs_l := 5 if is_hero else 3
	var e1_t := _ortho_fallback(trunk_axis)
	var e2_t := trunk_axis.cross(e1_t).normalized()
	# 3 interleaved whorls all rooted directly inside the fibrous trunk crownhead (zero floating gap!):
	#   whorl 0: gracefully drooping lower skirt (broad silhouette from 50 m .. 1.5 km hillsides)
	#   whorl 1: overarching main fountain umbrella
	#   whorl 2: ascending young inner fronds emerging directly from the crownhead heart
	var whorls := [
		[7 if is_hero else 5, -0.10, 0.42, 0.96, 1.12, 0.46, 0.24, 0.38, 0.66, 0.88, 0.16, 0.84],
		[8 if is_hero else 6, -0.02, 0.34, 1.04, 1.18, 0.50, 0.48, 0.68, 0.34, 0.54, 0.18, 1.02],
		[5 if is_hero else 4, 0.05, 0.20, 0.68, 0.84, 0.44, 0.86, 1.12, 0.06, 0.22, 0.20, 1.15],
	]
	var a_seed := KRand.unit(KRand.mix32(seed_base + 401)) * TAU
	var fi_global := 0
	for wi in whorls.size():
		var w: Array = whorls[wi]
		var nf := int(w[0])
		var y_off := float(w[1])
		var r_k := float(w[2])
		var az_phase := a_seed + float(wi) * 0.41
		for k in nf:
			var hf := KRand.cell(seed_base + 5501 + wi * 97, k, nf)
			var u0 := KRand.unit(hf)
			var u1 := KRand.unit(KRand.mix32(hf + 1))
			var u2 := KRand.unit(KRand.mix32(hf + 2))
			var u3 := KRand.unit(KRand.mix32(hf + 3))
			var u4 := KRand.unit(KRand.mix32(hf + 4))
			var az := az_phase + (float(k) + (u0 - 0.5) * 0.38) * TAU / float(nf)
			var radial := (e1_t * cos(az) + e2_t * sin(az)).normalized()
			var stem_pos := top_ctr + trunk_axis * y_off + radial * (r_top * r_k)
			var flen := crown_r * lerpf(float(w[3]), float(w[4]), u1)
			var fwid := flen * float(w[5]) * lerpf(0.92, 1.10, u2)
			var pitch0 := lerpf(float(w[6]), float(w[7]), u3)
			var droop1 := lerpf(float(w[8]), float(w[9]), 1.0 - u3 * 0.45)
			var v_fold := float(w[10])
			var sh := float(w[11]) * lerpf(0.93, 1.07, u4)
			var roll := (KRand.unit(KRand.mix32(hf + 5)) - 0.5) * 0.24
			var c_base := Color(base_col.r * 0.64 * sh, base_col.g * 0.66 * sh, base_col.b * 0.60 * sh, 1.0)
			var c_mid := Color(base_col.r * 1.02 * sh, base_col.g * 1.02 * sh, base_col.b * 0.98 * sh, 1.0)
			var c_tip := Color(base_col.r * 1.18 * sh, base_col.g * 1.14 * sh, base_col.b * 0.94 * sh, 1.0)
			_append_palm_frond(out_v, out_n, out_uv, out_uv2, out_c, out_idx,
				stem_pos, trunk_axis, radial, roll, pitch0, droop1, flen, fwid, v_fold, rc,
				c_base, c_mid, c_tip, segs_l, float(fi_global) * 0.73)
			fi_global += 1
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = out_v
	arr[Mesh.ARRAY_NORMAL] = out_n
	arr[Mesh.ARRAY_TEX_UV] = out_uv
	arr[Mesh.ARRAY_TEX_UV2] = out_uv2
	arr[Mesh.ARRAY_COLOR] = out_c
	arr[Mesh.ARRAY_INDEX] = out_idx
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return KratorCook.cook_mesh(out)


static func _append_palm_frond(out_v: PackedVector3Array, out_n: PackedVector3Array, out_uv: PackedVector2Array,
		out_uv2: PackedVector2Array, out_c: PackedColorArray, out_idx: PackedInt32Array,
		stem_pos: Vector3, up_axis: Vector3, radial_dir: Vector3, roll: float,
		pitch_rad: float, droop_rad: float, length: float, width: float, v_fold: float, rc: Rect2,
		col_base: Color, col_mid: Color, col_tip: Color, segs_l: int, phase: float) -> void:
	var side_raw := up_axis.cross(radial_dir).normalized()
	var side := (side_raw * cos(roll) + up_axis * sin(roll)).normalized()
	var b0 := out_v.size()
	var cur := stem_pos
	var step_l := length / float(segs_l)
	for r in range(segs_l + 1):
		var t := float(r) / float(segs_l)
		var ang := lerpf(pitch_rad, -droop_rad, pow(t, 1.22))
		var tan_r := (radial_dir * cos(ang) + up_axis * sin(ang)).normalized()
		var n_up := tan_r.cross(side).normalized()
		if n_up.dot(up_axis) < -0.25 and r == 0:
			n_up = -n_up
		var w_cur := width * sin(clampf(0.14 + 0.83 * t, 0.0, 1.0) * PI * 0.88)
		var col_t := col_base.lerp(col_mid, clampf(t * 2.0, 0.0, 1.0)) if t < 0.5 else col_mid.lerp(col_tip, clampf((t - 0.5) * 2.0, 0.0, 1.0))
		# With flip_v=false on frond.albedo.webp, bottom (rc.end.y) is the stem and top (rc.position.y) is the frond tip
		var v_uv := rc.position.y + (1.0 - t) * rc.size.y
		var sway_w := lerpf(0.02, 0.78, pow(t, 1.35))
		for wi in 3:
			var u := float(wi) * 0.5
			var s_x := (u - 0.5) * 2.0
			var fold_y := (1.0 - absf(s_x)) * v_fold * w_cur
			var p_w := cur + side * (s_x * w_cur * 0.5) + n_up * fold_y
			var n_w := (n_up + side * (s_x * 0.36)).normalized()
			out_v.append(p_w)
			out_n.append(n_w)
			out_uv.append(Vector2(rc.position.x + u * rc.size.x, v_uv))
			out_uv2.append(Vector2(sway_w, phase))
			out_c.append(col_t)
		if r < segs_l:
			cur += tan_r * step_l
	for r in segs_l:
		for wi in 2:
			var a := b0 + r * 3 + wi
			var b := a + 1
			var c_v := a + 3
			var d := c_v + 1
			var n_q := (out_n[a] + out_n[b] + out_n[c_v] + out_n[d]).normalized()
			if (out_v[d] - out_v[a]).cross(out_v[b] - out_v[a]).dot(n_q) >= 0.0:
				out_idx.append_array([a, b, d, a, d, c_v])
			else:
				out_idx.append_array([a, d, b, a, c_v, d])


static func _collect_dense_wood_points(wm: ArrayMesh, out_pts: PackedVector3Array) -> void:
	var warr := wm.surface_get_arrays(0)
	if not (warr[Mesh.ARRAY_VERTEX] is PackedVector3Array):
		return
	var wv: PackedVector3Array = warr[Mesh.ARRAY_VERTEX]
	var widx: PackedInt32Array = warr[Mesh.ARRAY_INDEX] if warr[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
	var n_tri := int(widx.size() / 3) if not widx.is_empty() else int(wv.size() / 3)
	var t_step := maxi(1, int(n_tri / 320))
	var ti := 0
	while ti < n_tri:
		var i0 := widx[ti * 3] if not widx.is_empty() else (ti * 3)
		var i1 := widx[ti * 3 + 1] if not widx.is_empty() else (ti * 3 + 1)
		var i2 := widx[ti * 3 + 2] if not widx.is_empty() else (ti * 3 + 2)
		var p0 := wv[i0]
		var p1 := wv[i1]
		var p2 := wv[i2]
		out_pts.append(p0)
		out_pts.append(0.333333 * (p0 + p1 + p2))
		for pair: Array in [[p0, p1], [p1, p2], [p2, p0]]:
			var pa: Vector3 = pair[0]
			var pb: Vector3 = pair[1]
			var elen := pa.distance_to(pb)
			if elen > 0.55:
				var n_sub := mini(10, int(ceil(elen / 0.45)))
				for s in range(1, n_sub):
					out_pts.append(pa.lerp(pb, float(s) / float(n_sub)))
		ti += t_step


static func _rebuild_silverfan_mesh(mesh: ArrayMesh, wood_pts: PackedVector3Array, seed_base: int, use_sheet: bool) -> ArrayMesh:
	var arr := mesh.surface_get_arrays(0)
	if not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array) or not (arr[Mesh.ARRAY_TEX_UV] is PackedVector2Array):
		return mesh
	var V: PackedVector3Array = (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()
	var N: PackedVector3Array = (arr[Mesh.ARRAY_NORMAL] as PackedVector3Array).duplicate() if arr[Mesh.ARRAY_NORMAL] is PackedVector3Array else PackedVector3Array()
	var UV0: PackedVector2Array = (arr[Mesh.ARRAY_TEX_UV] as PackedVector2Array).duplicate()
	if V.size() < 6 or (V.size() % 6) != 0:
		return mesh
	var UV2 := PackedVector2Array()
	UV2.resize(V.size())
	var nq := int(V.size() / 6)
	var cells: Array = FAN_WHEEL_CELLS if use_sheet else [Rect2(0.0, 0.0, 1.0, 1.0)]
	for q in nq:
		var qb := q * 6
		var qc := Vector3.ZERO
		for k in 6:
			qc += V[qb + k]
		qc /= 6.0
		var best_w := qc
		if not wood_pts.is_empty():
			var best_d2 := 1e18
			for wp in wood_pts:
				var d2 := qc.distance_squared_to(wp)
				if d2 < best_d2:
					best_d2 = d2
					best_w = wp
		# Find the vertex/edge closest to best_w (the stem side of the fan quad) and seat it right into the wood fork tip
		var stem_mid := best_w
		var min_v_d2 := 1e18
		for k in 6:
			var d2_k := V[qb + k].distance_squared_to(best_w)
			if d2_k < min_v_d2:
				min_v_d2 = d2_k
				stem_mid = V[qb + k]
		var pull := (best_w - stem_mid) * 0.72
		var p0 := V[qb] + pull
		var p1 := V[qb + 1] + pull
		var p2 := V[qb + 2] + pull
		var qn := (p1 - p0).cross(p2 - p0)
		qn = qn.normalized() if qn.length_squared() > 1e-6 else (N[qb] if N.size() == V.size() else Vector3.UP)
		var q_span := maxf(0.4, p0.distance_to(p2))
		var rc: Rect2 = cells[int(KRand.unit(KRand.cell(seed_base + 6211, q, nq)) * cells.size()) % cells.size()]
		for k in 6:
			var vp := V[qb + k] + pull
			var lu := Vector2(clampf(UV0[qb + k].x, 0.0, 1.0), clampf(UV0[qb + k].y, 0.0, 1.0))
			var cup := qn * (0.10 * q_span * (1.0 - absf(lu.x * 2.0 - 1.0)))
			vp += cup
			V[qb + k] = vp
			UV0[qb + k] = rc.position + lu * rc.size
			var dw := vp.distance_to(best_w)
			UV2[qb + k] = Vector2(clampf(0.03 + 0.65 * smoothstep(0.05, q_span, dw), 0.03, 0.68), float(q) * 0.57)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_TEX_UV] = UV0
	arr[Mesh.ARRAY_TEX_UV2] = UV2
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], _surface_lods(mesh, 0))
	if mesh.shadow_mesh != null:
		out.shadow_mesh = mesh.shadow_mesh
	return out


## Append tapered N-sided woody sub-twigs `[p0, p1, p2, r0, r1, r2, col]` directly into an existing wood ArrayMesh
## (`BARK` or `library_twosided`) so forked twigs share the limb's exact shader, PBR maps, and draw call (0 extra nodes!).
static func _append_twigs_to_wood_mesh(mesh: ArrayMesh, twigs: Array, segs := 5) -> ArrayMesh:
	if twigs.is_empty() or mesh == null or mesh.get_surface_count() == 0:
		return mesh
	var arr := mesh.surface_get_arrays(0)
	if not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array) or not (arr[Mesh.ARRAY_NORMAL] is PackedVector3Array):
		return mesh
	var V_orig: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var N_orig: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var has_uv := arr[Mesh.ARRAY_TEX_UV] is PackedVector2Array and (arr[Mesh.ARRAY_TEX_UV] as PackedVector2Array).size() == V_orig.size()
	var has_uv2 := arr[Mesh.ARRAY_TEX_UV2] is PackedVector2Array and (arr[Mesh.ARRAY_TEX_UV2] as PackedVector2Array).size() == V_orig.size()
	var has_col := arr[Mesh.ARRAY_COLOR] is PackedColorArray and (arr[Mesh.ARRAY_COLOR] as PackedColorArray).size() == V_orig.size()
	var has_tan := arr[Mesh.ARRAY_TANGENT] is PackedFloat32Array and (arr[Mesh.ARRAY_TANGENT] as PackedFloat32Array).size() == V_orig.size() * 4
	var is_indexed := arr[Mesh.ARRAY_INDEX] is PackedInt32Array and not (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).is_empty()
	var V := V_orig.duplicate()
	var N := N_orig.duplicate()
	var UV0: PackedVector2Array = (arr[Mesh.ARRAY_TEX_UV] as PackedVector2Array).duplicate() if has_uv else PackedVector2Array()
	var UV2: PackedVector2Array = (arr[Mesh.ARRAY_TEX_UV2] as PackedVector2Array).duplicate() if has_uv2 else PackedVector2Array()
	var C: PackedColorArray = (arr[Mesh.ARRAY_COLOR] as PackedColorArray).duplicate() if has_col else PackedColorArray()
	var T: PackedFloat32Array = (arr[Mesh.ARRAY_TANGENT] as PackedFloat32Array).duplicate() if has_tan else PackedFloat32Array()
	var IDX: PackedInt32Array = (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).duplicate() if is_indexed else PackedInt32Array()

	for tw_v: Variant in twigs:
		var tw: Array = tw_v
		var pts := [tw[0] as Vector3, tw[1] as Vector3, tw[2] as Vector3]
		var rads := [float(tw[3]), float(tw[4]), float(tw[5])]
		var col_b: Color = tw[6]
		var ring_v: Array = []
		var ring_n: Array = []
		var ring_uv: Array = []
		var ring_t: Array = []
		var ring_c: Array = []
		var arc := 0.0
		var e1 := Vector3.RIGHT
		var e2 := Vector3.BACK
		for ri in 3:
			if ri > 0:
				arc += (pts[ri] as Vector3).distance_to(pts[ri - 1] as Vector3)
			var tan_v: Vector3 = ((pts[1] as Vector3) - (pts[0] as Vector3)) if ri == 0 else (((pts[2] as Vector3) - (pts[1] as Vector3)) if ri == 2 else ((pts[2] as Vector3) - (pts[0] as Vector3)))
			tan_v = tan_v.normalized() if tan_v.length_squared() > 1e-7 else Vector3.UP
			if ri == 0:
				e1 = _ortho_fallback(tan_v)
			else:
				e1 = e1 - tan_v * tan_v.dot(e1)
				e1 = e1.normalized() if e1.length_squared() > 1e-6 else _ortho_fallback(tan_v)
			e2 = tan_v.cross(e1).normalized()
			var rv := PackedVector3Array()
			var rn := PackedVector3Array()
			var ruv := PackedVector2Array()
			var rt := PackedVector3Array()
			var sh_r := lerpf(0.96, 0.80, float(ri) * 0.5)
			var cr := Color(col_b.r * sh_r, col_b.g * sh_r, col_b.b * sh_r, col_b.a)
			for s in range(segs + 1):
				var u := float(s) / float(segs)
				var ang := u * TAU
				var d_out := (e1 * cos(ang) + e2 * sin(ang)).normalized()
				rv.append((pts[ri] as Vector3) + d_out * float(rads[ri]))
				rn.append(d_out)
				ruv.append(Vector2(u, arc * 1.4))
				rt.append((-e1 * sin(ang) + e2 * cos(ang)).normalized())
			ring_v.append(rv)
			ring_n.append(rn)
			ring_uv.append(ruv)
			ring_t.append(rt)
			ring_c.append(cr)
		if is_indexed:
			var base := V.size()
			var stride := segs + 1
			for ri in 3:
				var rv_i: PackedVector3Array = ring_v[ri]
				var rn_i: PackedVector3Array = ring_n[ri]
				var ruv_i: PackedVector2Array = ring_uv[ri]
				var rt_i: PackedVector3Array = ring_t[ri]
				var cr_i: Color = ring_c[ri]
				for s in stride:
					V.append(rv_i[s])
					N.append(rn_i[s])
					if has_uv:
						UV0.append(ruv_i[s])
					if has_uv2:
						UV2.append(Vector2(0.92, 0.0))
					if has_col:
						C.append(cr_i)
					if has_tan:
						var tv := rt_i[s]
						T.append_array([tv.x, tv.y, tv.z, 1.0])
			for ri in 2:
				for s in segs:
					var a := base + ri * stride + s
					var b := a + 1
					var c_i := a + stride
					var d := c_i + 1
					var n_q := (N[a] + N[b] + N[c_i] + N[d]).normalized()
					if (V[d] - V[a]).cross(V[b] - V[a]).dot(n_q) >= 0.0:
						IDX.append_array([a, b, d, a, d, c_i])
					else:
						IDX.append_array([a, d, b, a, c_i, d])
		else:
			for ri in 2:
				var rv0: PackedVector3Array = ring_v[ri]
				var rv1: PackedVector3Array = ring_v[ri + 1]
				var rn0: PackedVector3Array = ring_n[ri]
				var rn1: PackedVector3Array = ring_n[ri + 1]
				var ruv0: PackedVector2Array = ring_uv[ri]
				var ruv1: PackedVector2Array = ring_uv[ri + 1]
				var rt0: PackedVector3Array = ring_t[ri]
				var rt1: PackedVector3Array = ring_t[ri + 1]
				var c0: Color = ring_c[ri]
				var c1: Color = ring_c[ri + 1]
				for s in segs:
					var pa := rv0[s]; var pb := rv0[s + 1]; var pc := rv1[s]; var pd := rv1[s + 1]
					var na := rn0[s]; var nb := rn0[s + 1]; var nc := rn1[s]; var nd := rn1[s + 1]
					var ua := ruv0[s]; var ub := ruv0[s + 1]; var uc := ruv1[s]; var ud := ruv1[s + 1]
					var ta := rt0[s]; var tb := rt0[s + 1]; var tc := rt1[s]; var td := rt1[s + 1]
					var n_q := (na + nb + nc + nd).normalized()
					var flip_w := (pd - pa).cross(pb - pa).dot(n_q) < 0.0
					var tri_v := [pa, pd, pb, pa, pc, pd] if flip_w else [pa, pb, pd, pa, pd, pc]
					var tri_n := [na, nd, nb, na, nc, nd] if flip_w else [na, nb, nd, na, nd, nc]
					var tri_u := [ua, ud, ub, ua, uc, ud] if flip_w else [ua, ub, ud, ua, ud, uc]
					var tri_t := [ta, td, tb, ta, tc, td] if flip_w else [ta, tb, td, ta, td, tc]
					var tri_c := [c0, c1, c0, c0, c1, c1] if flip_w else [c0, c0, c1, c0, c1, c1]
					for k in 6:
						V.append(tri_v[k])
						N.append(tri_n[k])
						if has_uv:
							UV0.append(tri_u[k])
						if has_uv2:
							UV2.append(Vector2(0.92, 0.0))
						if has_col:
							C.append(tri_c[k])
						if has_tan:
							var tv2: Vector3 = tri_t[k]
							T.append_array([tv2.x, tv2.y, tv2.z, 1.0])
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	if has_uv:
		arr[Mesh.ARRAY_TEX_UV] = UV0
	if has_uv2:
		arr[Mesh.ARRAY_TEX_UV2] = UV2
	if has_col:
		arr[Mesh.ARRAY_COLOR] = C
	if has_tan:
		arr[Mesh.ARRAY_TANGENT] = T
	if is_indexed:
		arr[Mesh.ARRAY_INDEX] = IDX
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	for s in range(1, mesh.get_surface_count()):
		out.add_surface_from_arrays(mesh.surface_get_primitive_type(s), mesh.surface_get_arrays(s), [], _surface_lods(mesh, s))
		out.surface_set_material(out.get_surface_count() - 1, mesh.surface_get_material(s))
	return out


## THE SOFTENED EDGES (the owner's bevelling, 2026-12-08): the kit's solids (the topiary's and the moss's mounds, rocks,
## rods) and flat-faceted BIO.tube limbs average the normals of faces meeting at a shared vertex within the crease angle.
func _soften_lib() -> void:
	var t0 := Time.get_ticks_msec()
	var done := {}
	var nv := 0
	var nm := 0
	for pkey: String in protos.keys():
		for pt_v: Variant in (protos[pkey]["parts"] as Array):
			var pt: Dictionary = pt_v
			var mesh := pt.get("mesh") as ArrayMesh
			var sm := pt.get("material") as ShaderMaterial
			if mesh == null or (sm != null and sm.shader == KratorBiome.FOLIAGE):
				continue
			var cos_thr := BARK_SOFT_COS if (sm != null and sm.shader == KratorBiome.BARK) else SOFT_COS
			if done.has(mesh):
				pt["mesh"] = done[mesh]
				continue
			var sc := mesh.get_surface_count()
			var surf_arrs := []
			var changed := false
			for s in sc:
				var arr := mesh.surface_get_arrays(s)
				var ptype := mesh.surface_get_primitive_type(s)
				if ptype == Mesh.PRIMITIVE_TRIANGLES and arr[Mesh.ARRAY_NORMAL] is PackedVector3Array:
					var k := _soft_normals(arr, cos_thr)
					if k > 0:
						changed = true
						nv += k
				surf_arrs.append(arr)
			var use := mesh
			if changed:
				var out := ArrayMesh.new()
				for s in sc:
					out.add_surface_from_arrays(mesh.surface_get_primitive_type(s), surf_arrs[s], [], _surface_lods(mesh, s))
					out.surface_set_material(out.get_surface_count() - 1, mesh.surface_get_material(s))
				if mesh.shadow_mesh != null:
					out.shadow_mesh = mesh.shadow_mesh
				use = out
				nm += 1
			done[mesh] = use
			pt["mesh"] = use
	soft_stats = {"meshes": nm, "vertices": nv, "ms": Time.get_ticks_msec() - t0}


## a surface's LOD index lists as add_surface_from_arrays takes them ({edge length: indices}), read directly from the ArrayMesh's
## CPU `_surfaces` dictionary (zero worker-thread RenderingServer.mesh_get_surface main-frame sync stalls!).
static func _surface_lods(mesh: ArrayMesh, s: int) -> Dictionary:
	var out := {}
	var src: Variant = mesh.get("_surfaces")
	if src is Array and s < (src as Array).size() and (src as Array)[s] is Dictionary:
		var sd_cpu: Dictionary = (src as Array)[s]
		var flat: Array = sd_cpu.get("lods", [])
		var vc := int(sd_cpu.get("vertex_count", 0))
		if not flat.is_empty() and vc > 0:
			var wide_cpu := vc > 65536
			for l in range(0, flat.size() - 1, 2):
				var b_cpu: PackedByteArray = flat[l + 1]
				var idx_cpu := PackedInt32Array()
				if wide_cpu:
					idx_cpu = b_cpu.to_int32_array()
				else:
					idx_cpu.resize(b_cpu.size() / 2)
					for i in idx_cpu.size():
						idx_cpu[i] = b_cpu.decode_u16(i * 2)
				out[float(flat[l])] = idx_cpu
			return out
	var sd: Dictionary = RenderingServer.mesh_get_surface(mesh.get_rid(), s)
	var lods: Array = sd.get("lods", [])
	var ic := int(sd.get("index_count", 0))
	var ib: PackedByteArray = sd.get("index_data", PackedByteArray())
	if lods.is_empty() or ic <= 0 or ib.is_empty():
		return out
	var wide := ib.size() >= ic * 4     # 32-bit indices past 65535 vertices, else 16-bit
	for l_v: Variant in lods:
		var l: Dictionary = l_v
		var b: PackedByteArray = l.get("index_data", PackedByteArray())
		var idx := PackedInt32Array()
		if wide:
			idx = b.to_int32_array()
		else:
			idx.resize(b.size() / 2)
			for i in idx.size():
				idx[i] = b.decode_u16(i * 2)
		out[float(l.get("edge_length", 0.0))] = idx
	return out


## the normals of the vertices that share a place averaged over the faces that meet there within cos_thr; returns how many moved.
## Pre-screens already-smooth CylinderGeometry/lathe surfaces in <0.05 ms and uses an unboxed PackedInt32Array hash table (zero Dictionary boxing).
static func _soft_normals(arr: Array, cos_thr := SOFT_COS) -> int:
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var nv := V.size()
	if nv < 3:
		return 0
	var n_tri := int(nv / 3)
	var step := maxi(1, int(n_tri / 128))
	var has_flat := false
	var t_chk := 0
	while t_chk < n_tri:
		var b := t_chk * 3
		if N[b].dot(N[b + 1]) > 0.9999 and N[b].dot(N[b + 2]) > 0.9999:
			has_flat = true
			break
		t_chk += step
	if not has_flat and n_tri > 0:
		var bl := (n_tri - 1) * 3
		if N[bl].dot(N[bl + 1]) > 0.9999 and N[bl].dot(N[bl + 2]) > 0.9999:
			has_flat = true
	if not has_flat:
		return 0
	var cap := 64
	while cap < nv * 2:
		cap <<= 1
	var mask := cap - 1
	var buckets := PackedInt32Array()
	buckets.resize(cap)
	buckets.fill(-1)
	var nxt := PackedInt32Array()
	nxt.resize(nv)
	var touched := PackedByteArray()
	touched.resize(cap)
	var active_buckets := PackedInt32Array()
	for i in nv:
		var p := V[i]
		var qx := roundi(p.x * 2000.0)
		var qy := roundi(p.y * 2000.0)
		var kz := roundi(p.z * 2000.0)
		var h: int = ((qx * 73856093) ^ (qy * 19349663) ^ (kz * 83492791)) & mask
		var prev := buckets[h]
		nxt[i] = prev
		buckets[h] = i
		if prev != -1 and touched[h] == 0:
			touched[h] = 1
			active_buckets.append(h)
	if active_buckets.is_empty():
		return 0
	var N2 := N.duplicate()
	var moved := 0
	for bh in active_buckets:
		var first := buckets[bh]
		var i := first
		while i != -1:
			var pi := V[i]
			var ni := N[i]
			var s := Vector3.ZERO
			var matches := 0
			var j := first
			while j != -1:
				if pi.distance_squared_to(V[j]) < 1e-6:
					matches += 1
					if ni.dot(N[j]) >= cos_thr:
						s += N[j]
				j = nxt[j]
			if matches >= 2 and s.length_squared() > 1e-8:
				var n := s.normalized()
				if n.dot(ni) < 0.9999:
					moved += 1
				N2[i] = n
			i = nxt[i]
	if moved == 0:
		return 0
	arr[Mesh.ARRAY_NORMAL] = N2
	# a tangent made for the facet's normal is turned square to the new one (its handedness kept)
	if arr[Mesh.ARRAY_TANGENT] is PackedFloat32Array and (arr[Mesh.ARRAY_TANGENT] as PackedFloat32Array).size() == nv * 4:
		var T: PackedFloat32Array = arr[Mesh.ARRAY_TANGENT]
		for k in nv:
			var t := Vector3(T[k * 4], T[k * 4 + 1], T[k * 4 + 2])
			var t2 := t - N2[k] * N2[k].dot(t)
			if t2.length_squared() > 1e-10:
				t2 = t2.normalized()
				T[k * 4] = t2.x
				T[k * 4 + 1] = t2.y
				T[k * 4 + 2] = t2.z
		arr[Mesh.ARRAY_TANGENT] = T
	return moved


## THE LOTUS TRUMPET QUALITY PASS (0|2|*, lotustrumpet):
##   1. Rebuilds the rim's flat crossed-quad BIO.geo.bloom() flowers (which read as 4-point red crosses from eye level and
##      flat even-ring stickers from above) into 2-tier 3D upward-cupped lotus blossoms tilted outward and up over the rim,
##      with seeded uneven clustering, varied bloom sizes, and 5 distinct botanical lotus cells when libtex is active.
##   2. Smooths the aliased 14-rib-on-12-segment spoke striping on the green funnel rings, and rounds lv=1 12-segment
##      lampshade funnels into 24-segment circular-arc cups with cooked LODs.
func _upgrade_trumpets(use_sheet_cells: bool) -> void:
	var t0 := Time.get_ticks_msec()
	var n_cups := 0
	var n_blooms := 0
	var cup_done := {}
	var bloom_done := {}
	for pkey: String in protos.keys():
		if not pkey.begins_with("0|2|"):
			continue
		var is_hero := pkey.ends_with("|2")
		var seed_base := pkey.hash()
		var raw_parts: Array = protos[pkey]["parts"]
		var proto_parts: Array = []
		for pt_keep_v: Variant in raw_parts:
			var pt_keep: Dictionary = pt_keep_v
			var sm_keep := pt_keep.get("material") as ShaderMaterial
			# Drop 0|2|*|1's untextured white central cone rod: the central ribbed stem is built into the BARK mesh below
			if sm_keep != null and KratorKmat.is_lib(sm_keep.shader) and not bool(sm_keep.get_shader_parameter("has_albedo")):
				continue
			proto_parts.append(pt_keep)
		protos[pkey]["parts"] = proto_parts
		var cup_green := PackedVector3Array()
		var cup_shifts: Array = []
		# First pass on this prototype: rebuild sculpted ribbed candelabra trunk + central stem + concentric vertical-entry arms,
		# enforce saucer-to-saucer clearance, and subdivide the green saucer cups
		for pt_v: Variant in proto_parts:
			var pt: Dictionary = pt_v
			var mesh := pt.get("mesh") as ArrayMesh
			var sm := pt.get("material") as ShaderMaterial
			if mesh == null or sm == null or mesh.get_surface_count() == 0:
				continue
			if sm.shader == KratorBiome.BARK and int(sm.get_shader_parameter("mode")) == 1:
				var ckey := "%d|%d" % [mesh.get_instance_id(), 2 if is_hero else 1]
				var res_c: Dictionary
				if cup_done.has(ckey):
					res_c = cup_done[ckey]
				else:
					res_c = _rebuild_trumpet_candelabra_and_cups(mesh, is_hero)
					cup_done[ckey] = res_c
					if res_c["mesh"] != mesh:
						n_cups += 1
				pt["mesh"] = res_c["mesh"]
				cup_green = res_c["cup_green"]
				cup_shifts = res_c["shifts"]
		# Second pass on this prototype: shift inner cup blooms with nudged saucers & rebuild crossed-quad rim blooms into 3D lotus bowls
		for pt_v: Variant in proto_parts:
			var pt: Dictionary = pt_v
			var mesh := pt.get("mesh") as ArrayMesh
			var sm := pt.get("material") as ShaderMaterial
			if mesh == null or sm == null or mesh.get_surface_count() == 0:
				continue
			if sm.shader == KratorBiome.FOLIAGE and not bool(sm.get_shader_parameter("has_tex")) and not cup_shifts.is_empty():
				pt["mesh"] = _shift_mesh_by_cups(mesh, cup_shifts)
			elif sm.shader == KratorBiome.FOLIAGE and absf(float(sm.get_shader_parameter("alpha_test")) - 0.4) < 0.004:
				var src_m := _shift_mesh_by_cups(mesh, cup_shifts) if not cup_shifts.is_empty() else mesh
				var bkey := "%d|%d|%d" % [mesh.get_instance_id(), cup_green.size(), cup_shifts.size()]
				if bloom_done.has(bkey):
					pt["mesh"] = bloom_done[bkey]
					pt["trumpet_lotus_sheet"] = true
					pt["uv2_anchored"] = true
					continue
				var rebuilt := _rebuild_trumpet_lotuses(src_m, cup_green, seed_base, use_sheet_cells)
				bloom_done[bkey] = rebuilt
				pt["mesh"] = rebuilt
				if rebuilt != mesh:
					pt["trumpet_lotus_sheet"] = true
					pt["uv2_anchored"] = true
					n_blooms += 1
	trumpet_stats = {"cups": n_cups, "blooms": n_blooms, "ms": Time.get_ticks_msec() - t0}


static func _shift_mesh_by_cups(mesh: ArrayMesh, shifts: Array) -> ArrayMesh:
	if shifts.is_empty() or mesh == null or mesh.get_surface_count() == 0:
		return mesh
	var arr := mesh.surface_get_arrays(0)
	if not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array):
		return mesh
	var V := (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()
	var moved := false
	for i in V.size():
		var p := V[i]
		var best_d := 1e9
		var best_delta := Vector3.ZERO
		for s_v: Variant in shifts:
			var sr: Array = s_v
			var ctr_s: Vector3 = sr[0]
			var rad_s := float(sr[2])
			var d := Vector2(p.x - ctr_s.x, p.z - ctr_s.z).length() + absf(p.y - ctr_s.y) * 0.65
			if d <= rad_s and d < best_d:
				best_d = d
				best_delta = sr[1]
		if best_delta != Vector3.ZERO:
			V[i] = p + best_delta
			moved = true
	if not moved:
		return mesh
	arr[Mesh.ARRAY_VERTEX] = V
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return out


static func _rebuild_trumpet_candelabra_and_cups(mesh: ArrayMesh, is_hero: bool) -> Dictionary:
	var arr := mesh.surface_get_arrays(0)
	if not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array) or not (arr[Mesh.ARRAY_NORMAL] is PackedVector3Array) or not (arr[Mesh.ARRAY_COLOR] is PackedColorArray):
		return {"mesh": mesh, "cup_green": _extract_green_cup_verts(mesh), "shifts": []}
	var V_raw: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var N_raw: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var UV_raw: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV] if arr[Mesh.ARRAY_TEX_UV] is PackedVector2Array else PackedVector2Array()
	var C_raw: PackedColorArray = arr[Mesh.ARRAY_COLOR]
	var idx_raw: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
	var n_tri := int(idx_raw.size() / 3) if not idx_raw.is_empty() else int(V_raw.size() / 3)
	if n_tri < 12:
		return {"mesh": mesh, "cup_green": _extract_green_cup_verts(mesh), "shifts": []}
	var has_uv := UV_raw.size() == V_raw.size()

	var g_tris: Array[int] = []
	var pos_to_gt := {}
	var y_foot := 0.0
	var stem_col_acc := Color(0.0, 0.0, 0.0, 0.0)
	var stem_col_n := 0
	var base_r_sum := 0.0
	var base_r_n := 0
	for t in n_tri:
		var i0 := idx_raw[t * 3] if not idx_raw.is_empty() else (t * 3)
		var i1 := idx_raw[t * 3 + 1] if not idx_raw.is_empty() else (t * 3 + 1)
		var i2 := idx_raw[t * 3 + 2] if not idx_raw.is_empty() else (t * 3 + 2)
		var g_cnt := 0
		for vi: int in [i0, i1, i2]:
			var cv := C_raw[vi]
			if cv.g > cv.r * 1.005 and cv.g > cv.b * 1.12:
				g_cnt += 1
		if g_cnt >= 2:
			var gt_idx := g_tris.size()
			g_tris.append(t)
			for vi2: int in [i0, i1, i2]:
				var vp := V_raw[vi2]
				var pk := Vector3i(roundi(vp.x * 200.0), roundi(vp.y * 200.0), roundi(vp.z * 200.0))
				if not pos_to_gt.has(pk):
					pos_to_gt[pk] = PackedInt32Array()
				var bucket: PackedInt32Array = pos_to_gt[pk]
				bucket.append(gt_idx)
				pos_to_gt[pk] = bucket
		else:
			for vi3: int in [i0, i1, i2]:
				var sp := V_raw[vi3]
				y_foot = minf(y_foot, sp.y)
				if sp.y >= 0.2 and sp.y <= 5.2:
					stem_col_acc += C_raw[vi3]
					stem_col_n += 1
				if sp.y >= -0.3 and sp.y <= 1.2:
					base_r_sum += Vector2(sp.x, sp.z).length()
					base_r_n += 1
	if g_tris.is_empty():
		return {"mesh": mesh, "cup_green": _extract_green_cup_verts(mesh), "shifts": []}

	var col_stem := (stem_col_acc / float(stem_col_n)) if stem_col_n > 0 else Color(0.90, 0.88, 0.50, 1.0)
	col_stem.a = 1.0
	var r_base := clampf((base_r_sum / float(base_r_n)) * 1.08 if base_r_n > 0 else 0.98, 0.68, 1.48)
	y_foot = minf(y_foot, -3.2)

	# Connected green saucer components
	var seen_gt := PackedByteArray()
	seen_gt.resize(g_tris.size())
	var cups: Array = []
	for gi in g_tris.size():
		if seen_gt[gi] == 1:
			continue
		seen_gt[gi] = 1
		var q := PackedInt32Array([gi])
		var qi := 0
		var comp_tris := PackedInt32Array()
		var ymin := INF
		var ymax := -INF
		var comp_pts := PackedVector3Array()
		var comp_cols := PackedColorArray()
		while qi < q.size():
			var cur := q[qi]
			qi += 1
			var t_orig := g_tris[cur]
			comp_tris.append(t_orig)
			for e in 3:
				var vi := idx_raw[t_orig * 3 + e] if not idx_raw.is_empty() else (t_orig * 3 + e)
				var vp := V_raw[vi]
				comp_pts.append(vp)
				comp_cols.append(C_raw[vi])
				ymin = minf(ymin, vp.y)
				ymax = maxf(ymax, vp.y)
				var pk := Vector3i(roundi(vp.x * 200.0), roundi(vp.y * 200.0), roundi(vp.z * 200.0))
				for nb: int in (pos_to_gt.get(pk, PackedInt32Array()) as PackedInt32Array):
					if seen_gt[nb] == 0:
						seen_gt[nb] = 1
						q.append(nb)
		var top_sum := Vector2.ZERO
		var top_n := 0
		var bot_col := Color(0, 0, 0, 0)
		var bot_n := 0
		for pi in comp_pts.size():
			var pp := comp_pts[pi]
			if pp.y >= ymax - 0.18:
				top_sum += Vector2(pp.x, pp.z)
				top_n += 1
			if pp.y <= ymin + 0.22:
				bot_col += comp_cols[pi]
				bot_n += 1
		var ctr_xz := (top_sum / float(top_n)) if top_n > 0 else Vector2.ZERO
		var r_top := 0.5
		var r_bot := 0.22
		var r_bot_acc := 0.0
		var r_bot_cnt := 0
		for pi2 in comp_pts.size():
			var pp2 := comp_pts[pi2]
			var dr := Vector2(pp2.x - ctr_xz.x, pp2.z - ctr_xz.y).length()
			if pp2.y >= ymax - 0.20:
				r_top = maxf(r_top, dr)
			if pp2.y <= ymin + 0.18:
				r_bot_acc += dr
				r_bot_cnt += 1
		if r_bot_cnt > 0:
			r_bot = clampf(r_bot_acc / float(r_bot_cnt), 0.18, 0.95)
		var c_th := (bot_col / float(bot_n)) if bot_n > 0 else col_stem
		c_th.a = 1.0
		cups.append({
			"tris": comp_tris,
			"ymin": ymin,
			"ymax": ymax,
			"old_ctr": ctr_xz,
			"ctr": ctr_xz,
			"R": r_top,
			"r0": r_bot,
			"throat_col": c_th,
		})

	var top_idx := 0
	var min_cup_y := INF
	for ci in cups.size():
		var cd: Dictionary = cups[ci]
		if float(cd["ymax"]) > float((cups[top_idx] as Dictionary)["ymax"]):
			top_idx = ci
		min_cup_y = minf(min_cup_y, float(cd["ymin"]))

	# Relax lateral saucer positions so adjacent saucers never overlap or clip into the central vertical column
	var top_ctr: Vector2 = (cups[top_idx] as Dictionary)["ctr"]
	for _it in 2:
		for ci in cups.size():
			if ci == top_idx:
				continue
			var ca: Dictionary = cups[ci]
			var pa: Vector2 = ca["ctr"]
			var ra := float(ca["R"])
			var d_axis := (pa - top_ctr).length()
			var min_axis := ra + 0.52
			if d_axis < min_axis:
				var dir_a := (pa - top_ctr) / maxf(d_axis, 1e-3) if d_axis > 1e-3 else Vector2(cos(float(ci) * 2.1), sin(float(ci) * 2.1))
				pa = top_ctr + dir_a * min_axis
				ca["ctr"] = pa
		for ci in cups.size():
			if ci == top_idx:
				continue
			for cj in range(ci + 1, cups.size()):
				if cj == top_idx:
					continue
				var ca2: Dictionary = cups[ci]
				var cb2: Dictionary = cups[cj]
				if absf(float(ca2["ymax"]) - float(cb2["ymax"])) > 2.35:
					continue
				var pa2: Vector2 = ca2["ctr"]
				var pb2: Vector2 = cb2["ctr"]
				var sep_need := float(ca2["R"]) + float(cb2["R"]) + 0.44
				var diff := pb2 - pa2
				var d_ab := diff.length()
				if d_ab < sep_need:
					var push_dir := diff / maxf(d_ab, 1e-3) if d_ab > 1e-3 else Vector2(1.0, 0.0)
					var push := 0.52 * (sep_need - d_ab)
					ca2["ctr"] = pa2 - push_dir * push
					cb2["ctr"] = pb2 + push_dir * push

	var shifts: Array = []
	var cup_v := PackedVector3Array()
	var cup_n := PackedVector3Array()
	var cup_uv := PackedVector2Array()
	var cup_c := PackedColorArray()
	for ci in cups.size():
		var cd2: Dictionary = cups[ci]
		var d2: Vector2 = (cd2["ctr"] as Vector2) - (cd2["old_ctr"] as Vector2)
		var delta3 := Vector3(d2.x, 0.0, d2.y)
		if d2.length_squared() > 1e-4:
			var old_c: Vector2 = cd2["old_ctr"]
			shifts.append([Vector3(old_c.x, 0.5 * (float(cd2["ymin"]) + float(cd2["ymax"])), old_c.y), delta3, float(cd2["R"]) + 1.45])
		for t_orig: int in (cd2["tris"] as PackedInt32Array):
			for e in 3:
				var vi := idx_raw[t_orig * 3 + e] if not idx_raw.is_empty() else (t_orig * 3 + e)
				cup_v.append(V_raw[vi] + delta3)
				cup_n.append(N_raw[vi])
				cup_uv.append(UV_raw[vi] if has_uv else Vector2.ZERO)
				cup_c.append(C_raw[vi])

	var cup_arr := []
	cup_arr.resize(Mesh.ARRAY_MAX)
	cup_arr[Mesh.ARRAY_VERTEX] = cup_v
	cup_arr[Mesh.ARRAY_NORMAL] = cup_n
	cup_arr[Mesh.ARRAY_TEX_UV] = cup_uv
	cup_arr[Mesh.ARRAY_COLOR] = cup_c
	var n_sub := 2 if is_hero else 1
	for pass_i in n_sub:
		cup_arr = _subdivide_trumpet_ring_pass(cup_arr, pass_i == 0, true)
	_soft_normals(cup_arr, BARK_SOFT_COS)

	# Build sculpted ribbed candelabra trunk + central vertical stem + vertical-entry curved arms
	var y_fork := clampf(min_cup_y - 2.55, 3.8, 6.2)
	var r_fork := clampf(r_base * 0.72, 0.46, 1.02)
	var n_rad := 16 if is_hero else 12
	var st_v: PackedVector3Array = cup_arr[Mesh.ARRAY_VERTEX]
	var st_n: PackedVector3Array = cup_arr[Mesh.ARRAY_NORMAL]
	var st_uv: PackedVector2Array = cup_arr[Mesh.ARRAY_TEX_UV]
	var st_c: PackedColorArray = cup_arr[Mesh.ARRAY_COLOR]

	# 1. Buttressed bole from y_foot to y_fork
	var tr_pts := PackedVector3Array()
	var tr_tangs := PackedVector3Array()
	var tr_rads := PackedFloat32Array()
	var tr_cols := PackedColorArray()
	var n_tr := 7
	for r_i in range(n_tr):
		var tf := float(r_i) / float(n_tr - 1)
		var yy := lerpf(y_foot, y_fork + 0.24, tf)
		var flare := 1.0 + 0.34 * pow(clampf((1.4 - yy) / maxf(1.4 - y_foot, 1.0), 0.0, 1.0), 1.6)
		var rr := lerpf(r_base, r_fork, smoothstep(0.18, 1.0, tf)) * flare
		tr_pts.append(Vector3(top_ctr.x * 0.15 * tf, yy, top_ctr.y * 0.15 * tf))
		tr_tangs.append(Vector3.UP)
		tr_rads.append(rr)
		tr_cols.append(col_stem)
	_append_candelabra_tube(st_v, st_n, st_uv, st_c, tr_pts, tr_tangs, tr_rads, tr_cols, n_rad, 3.0, 0.10)

	# 2. Central ribbed vertical column into top central saucer (replaces the old white smooth cone on mid!)
	var top_cup: Dictionary = cups[top_idx]
	var top_y := float(top_cup["ymin"]) + 0.14
	var top_r_end := clampf(float(top_cup["r0"]) * 0.90, 0.22, 0.72)
	var top_th_col: Color = top_cup["throat_col"]
	var cc_pts := PackedVector3Array()
	var cc_tangs := PackedVector3Array()
	var cc_rads := PackedFloat32Array()
	var cc_cols := PackedColorArray()
	var n_cc := 7
	for r_i in range(n_cc):
		var tf := float(r_i) / float(n_cc - 1)
		var p_start := Vector3(top_ctr.x * 0.15, y_fork - 0.30, top_ctr.y * 0.15)
		var p_end := Vector3(top_ctr.x, top_y, top_ctr.y)
		cc_pts.append(p_start.lerp(p_end, tf))
		cc_tangs.append((p_end - p_start).normalized())
		cc_rads.append(lerpf(r_fork * 0.64, top_r_end, pow(tf, 0.78)))
		cc_cols.append(col_stem.lerp(top_th_col, smoothstep(0.76, 1.0, tf)))
	_append_candelabra_tube(st_v, st_n, st_uv, st_c, cc_pts, cc_tangs, cc_rads, cc_cols, n_rad, 2.0, 0.0)

	# 3. Curved candelabra lateral arms arriving strictly vertically into the exact geometric center of each lateral saucer
	var lat_indices: Array[int] = []
	for ci in cups.size():
		if ci != top_idx:
			lat_indices.append(ci)
	lat_indices.sort_custom(func(a: int, b: int) -> bool: return float((cups[a] as Dictionary)["ymin"]) < float((cups[b] as Dictionary)["ymin"]))
	for rank in lat_indices.size():
		var lcup: Dictionary = cups[lat_indices[rank]]
		var lc2: Vector2 = lcup["ctr"]
		var d_lat := lc2.length()
		var dir2 := (lc2 / d_lat) if d_lat > 1e-3 else Vector2(cos(float(rank) * 1.9), sin(float(rank) * 1.9))
		var p0 := Vector3(dir2.x * r_fork * 0.32, y_fork - 0.24 + 0.18 * float(rank), dir2.y * r_fork * 0.32)
		var p3 := Vector3(lc2.x, float(lcup["ymin"]) + 0.12, lc2.y)
		var dy_arm := maxf(1.5, p3.y - p0.y)
		var p1 := p0 + Vector3(dir2.x * (d_lat * 0.56), dy_arm * 0.20, dir2.y * (d_lat * 0.56))
		var p2 := p3 - Vector3(0.0, maxf(1.25, dy_arm * 0.54), 0.0)
		var r_arm0 := clampf(r_fork * 0.46, 0.25, 0.52)
		var r_arm1 := clampf(float(lcup["r0"]) * 0.88, 0.17, 0.46)
		var l_th_col: Color = lcup["throat_col"]
		var a_pts := PackedVector3Array()
		var a_tangs := PackedVector3Array()
		var a_rads := PackedFloat32Array()
		var a_cols := PackedColorArray()
		var n_arm := 9 if is_hero else 7
		for r_i in range(n_arm):
			var t := float(r_i) / float(n_arm - 1)
			var omt := 1.0 - t
			var pos := omt * omt * omt * p0 + 3.0 * omt * omt * t * p1 + 3.0 * omt * t * t * p2 + t * t * t * p3
			var deriv := 3.0 * omt * omt * (p1 - p0) + 6.0 * omt * t * (p2 - p1) + 3.0 * t * t * (p3 - p2)
			var tang := deriv.normalized() if deriv.length_squared() > 1e-6 else Vector3.UP
			a_pts.append(pos)
			a_tangs.append(tang)
			a_rads.append(lerpf(r_arm0, r_arm1, pow(t, 0.72)))
			a_cols.append(col_stem.lerp(l_th_col, smoothstep(0.76, 1.0, t)))
		_append_candelabra_tube(st_v, st_n, st_uv, st_c, a_pts, a_tangs, a_rads, a_cols, maxi(10, n_rad - 2), 1.0, 0.0)

	cup_arr[Mesh.ARRAY_VERTEX] = st_v
	cup_arr[Mesh.ARRAY_NORMAL] = st_n
	cup_arr[Mesh.ARRAY_TEX_UV] = st_uv
	cup_arr[Mesh.ARRAY_COLOR] = st_c
	var nv_tot := st_v.size()
	var seq_idx := PackedInt32Array()
	seq_idx.resize(nv_tot)
	for i in nv_tot:
		seq_idx[i] = i
	cup_arr[Mesh.ARRAY_INDEX] = seq_idx
	var out_m := ArrayMesh.new()
	out_m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, cup_arr)
	var cooked := KratorCook.cook_mesh(out_m)
	return {"mesh": cooked, "cup_green": _extract_green_cup_verts(cooked), "shifts": shifts}


static func _append_candelabra_tube(out_v: PackedVector3Array, out_n: PackedVector3Array, out_uv: PackedVector2Array,
		out_c: PackedColorArray, pts: PackedVector3Array, tangs: PackedVector3Array, radii: PackedFloat32Array,
		cols: PackedColorArray, n_rad: int, u_wraps: float, root_flute: float) -> void:
	var n_rings := pts.size()
	if n_rings < 2:
		return
	var t0 := tangs[0].normalized()
	var ref := Vector3.RIGHT if absf(t0.x) < 0.82 else Vector3.FORWARD
	var e1 := (ref - t0 * t0.dot(ref)).normalized()
	var e2 := t0.cross(e1).normalized()
	var ring_v: Array = []
	var ring_n: Array = []
	var ring_vcoord := PackedFloat32Array()
	ring_vcoord.resize(n_rings)
	var arc := 0.0
	for ri in range(n_rings):
		if ri > 0:
			arc += pts[ri].distance_to(pts[ri - 1])
			var tp := tangs[ri - 1].normalized()
			var tc := tangs[ri].normalized()
			var rot_ax := tp.cross(tc)
			var sin_a := rot_ax.length()
			if sin_a > 1e-5:
				var q_rot := Basis(rot_ax / sin_a, atan2(sin_a, clampf(tp.dot(tc), -1.0, 1.0)))
				e1 = (q_rot * e1).normalized()
			e1 = (e1 - tc * tc.dot(e1)).normalized()
			e2 = tc.cross(e1).normalized()
		ring_vcoord[ri] = arc * 0.42
		var rv := PackedVector3Array()
		var rn := PackedVector3Array()
		rv.resize(n_rad + 1)
		rn.resize(n_rad + 1)
		var flute_w := root_flute * (1.0 - smoothstep(0.0, 0.42, float(ri) / float(n_rings - 1)))
		for s in range(n_rad + 1):
			var ang := TAU * float(s % n_rad) / float(n_rad)
			var rad_dir := e1 * cos(ang) + e2 * sin(ang)
			var r_mod := radii[ri] * (1.0 + flute_w * cos(ang * 5.0))
			rv[s] = pts[ri] + rad_dir * r_mod
			rn[s] = rad_dir
		ring_v.append(rv)
		ring_n.append(rn)
	for ri in range(n_rings - 1):
		var rv0: PackedVector3Array = ring_v[ri]
		var rv1: PackedVector3Array = ring_v[ri + 1]
		var rn0: PackedVector3Array = ring_n[ri]
		var rn1: PackedVector3Array = ring_n[ri + 1]
		var c0_col := cols[ri]
		var c1_col := cols[ri + 1]
		var vc0 := ring_vcoord[ri]
		var vc1 := ring_vcoord[ri + 1]
		for s in range(n_rad):
			var u0 := float(s) / float(n_rad) * u_wraps
			var u1 := float(s + 1) / float(n_rad) * u_wraps
			var out_dir := (rn0[s] + rn0[s + 1] + rn1[s] + rn1[s + 1]).normalized()
			var quads := [
				[[rv0[s], rn0[s], Vector2(u0, vc0), c0_col], [rv1[s], rn1[s], Vector2(u0, vc1), c1_col], [rv0[s + 1], rn0[s + 1], Vector2(u1, vc0), c0_col]],
				[[rv0[s + 1], rn0[s + 1], Vector2(u1, vc0), c0_col], [rv1[s], rn1[s], Vector2(u0, vc1), c1_col], [rv1[s + 1], rn1[s + 1], Vector2(u1, vc1), c1_col]],
			]
			for tri_a: Array in quads:
				var a0: Array = tri_a[0]
				var a1: Array = tri_a[1]
				var a2: Array = tri_a[2]
				if ((a1[0] as Vector3) - (a0[0] as Vector3)).cross((a2[0] as Vector3) - (a0[0] as Vector3)).dot(out_dir) > 0.0:
					var tmp := a1
					a1 = a2
					a2 = tmp
				for av: Array in [a0, a1, a2]:
					out_v.append(av[0])
					out_n.append(av[1])
					out_uv.append(av[2])
					out_c.append(av[3])


static func _extract_green_cup_verts(mesh: ArrayMesh) -> PackedVector3Array:
	var out := PackedVector3Array()
	if mesh == null or mesh.get_surface_count() == 0:
		return out
	var arr := mesh.surface_get_arrays(0)
	if not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array) or not (arr[Mesh.ARRAY_COLOR] is PackedColorArray):
		return out
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var C: PackedColorArray = arr[Mesh.ARRAY_COLOR]
	var seen := {}
	for i in V.size():
		if C[i].g > C[i].r * 1.005 and C[i].g > C[i].b * 1.12:
			var p := V[i]
			var k: int = ((roundi(p.x * 500.0) + 524288) << 40) | (((roundi(p.y * 500.0) + 524288) & 0xFFFFF) << 20) | ((roundi(p.z * 500.0) + 524288) & 0xFFFFF)
			if not seen.has(k):
				seen[k] = true
				out.append(p)
	return out


static func _rebuild_trumpet_lotuses(mesh: ArrayMesh, cup_green: PackedVector3Array, seed_base: int, use_sheet_cells: bool) -> ArrayMesh:
	var arr := mesh.surface_get_arrays(0)
	if not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array) or not (arr[Mesh.ARRAY_COLOR] is PackedColorArray):
		return mesh
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var C: PackedColorArray = arr[Mesh.ARRAY_COLOR]
	if V.size() < 12 or (V.size() % 12) != 0:
		return mesh
	# Only replace raw BIO.geo.bloom() crossed-diamond pairs (v1==v7 top, v5==v11 bottom)
	if V[1].distance_squared_to(V[7]) > 1e-3 or V[5].distance_squared_to(V[11]) > 1e-3:
		return mesh
	var nf := int(V.size() / 12)
	var out_v := PackedVector3Array()
	var out_n := PackedVector3Array()
	var out_uv := PackedVector2Array()
	var out_uv2 := PackedVector2Array()
	var out_c := PackedColorArray()
	var out_idx := PackedInt32Array()
	var cells: Array = LOTUS_CELLS if use_sheet_cells else [Rect2(0.0, 0.0, 1.0, 1.0)]
	var has_cup := not cup_green.is_empty()
	for f in nf:
		var b := f * 12
		var v1 := V[b + 1]
		var v5 := V[b + 5]
		var v6 := V[b + 6]
		var v8 := V[b + 8]
		var h := KRand.cell(seed_base + 202612, f, nf)
		# Drop ~12% of blooms on dense hero rims so flowers cluster organically instead of an even necklace
		if nf >= 32 and KRand.unit(h) < 0.12:
			continue
		var ctr := 0.5 * (v1 + v5)
		var diam := clampf(v1.distance_to(v5), 0.25, 2.4)
		var out_xz := Vector3(v5.x - v1.x, 0.0, v5.z - v1.z)
		var t_raw := Vector3(v8.x - v6.x, 0.0, v8.z - v6.z)
		var t_rim := t_raw.normalized() if t_raw.length_squared() > 1e-6 else Vector3.RIGHT
		var r_out := out_xz.normalized() if out_xz.length_squared() > 1e-6 else Vector3(t_rim.z, 0.0, -t_rim.x)
		t_rim = Vector3(-r_out.z, 0.0, r_out.x)
		var u1 := KRand.unit(KRand.mix32(h + 1))
		var u2 := KRand.unit(KRand.mix32(h + 2))
		var u3 := KRand.unit(KRand.mix32(h + 3))
		var u4 := KRand.unit(KRand.mix32(h + 4))
		var u5 := KRand.unit(KRand.mix32(h + 5))
		var u6 := KRand.unit(KRand.mix32(h + 6))
		var u7 := KRand.unit(KRand.mix32(h + 7))
		var pos_try := ctr + t_rim * ((u1 - 0.5) * 0.56 * diam)
		var pos_f := pos_try + r_out * ((u2 - 0.75) * 0.14 * diam) - Vector3.UP * (lerpf(0.18, 0.30, u3) * diam)
		if has_cup:
			# Snap directly onto the actual green cup's top rim crest (highest y within local rim neighbourhood) so zero blooms float
			var best_score := -1e9
			var v_crest := pos_try
			var found_crest := false
			for gv in cup_green:
				var dy := absf(gv.y - ctr.y)
				if dy > 1.1:
					continue
				var dxz := Vector2(gv.x - pos_try.x, gv.z - pos_try.z).length()
				if dxz > 1.15:
					continue
				var score := gv.y - 0.92 * dxz
				if score > best_score:
					best_score = score
					v_crest = gv
					found_crest = true
			if found_crest:
				pos_f = v_crest - r_out * (lerpf(0.035, 0.085, u2) * diam) - Vector3.UP * (lerpf(0.065, 0.105, u3) * diam)
		var sc := lerpf(0.74, 1.34, u4)
		var tilt := lerpf(0.18, 0.46, u5)     # cradled upward and gently outward, belly embedded into the funnel lip
		var roll := (u6 - 0.5) * 0.26
		var n_up := (Vector3.UP * cos(tilt) + r_out * sin(tilt) + t_rim * roll).normalized()
		var e1_b := (t_rim - n_up * n_up.dot(t_rim)).normalized()
		var e2_b := n_up.cross(e1_b).normalized()
		var spin := u7 * TAU
		var e1 := e1_b * cos(spin) + e2_b * sin(spin)
		var e2 := -e1_b * sin(spin) + e2_b * cos(spin)
		var rc: Rect2 = cells[int(KRand.unit(KRand.mix32(h + 8)) * cells.size()) % cells.size()]
		var col_base := C[b]
		# Two-tone lotus palette with natural blush green/blue diffuse reflectance so petals stay luminous soft rose in dawn cliff shadow
		var c_heart := Color(1.08, 0.82, 0.32, 1.0)
		var r_lift := clampf(maxf(col_base.r, 0.76), 0.76, 1.15)
		var g_lift := clampf(maxf(col_base.g, 0.48 * r_lift), 0.38, 0.94)
		var b_lift := clampf(maxf(col_base.b, 0.56 * r_lift), 0.44, 0.98)
		var c_sepal := Color(0.48 * r_lift, 0.64, 0.40, 1.0)
		var c_outer_rim := Color(r_lift * 0.96, g_lift * 0.94, b_lift * 0.96, 1.0)
		var c_inner_rim := Color(minf(r_lift * 1.10 + 0.08, 1.32), minf(g_lift * 1.06 + 0.14, 1.24), minf(b_lift * 1.06 + 0.14, 1.28), 1.0)
		var r0 := 0.54 * diam * sc
		# Sepal chalice whorl cradling the underside of the blossom where seen from below
		_append_lotus_whorl(out_v, out_n, out_uv, out_uv2, out_c, out_idx, pos_f - n_up * (0.04 * r0), e1, e2, n_up, 0.72 * r0, 0.10 * r0, 6, 0.20, rc, c_sepal, c_outer_rim)
		# Whorl 0: 8-sided 3D cupped outer lotus chalice seated across a wide belly footprint in the green rim lip
		_append_lotus_whorl(out_v, out_n, out_uv, out_uv2, out_c, out_idx, pos_f, e1, e2, n_up, r0, 0.36 * r0, 8, 0.0, rc, c_heart, c_outer_rim)
		# Whorl 1: 6-sided steeper inner upright lotus corolla crown rising out of Whorl 0
		var r1 := 0.37 * diam * sc
		_append_lotus_whorl(out_v, out_n, out_uv, out_uv2, out_c, out_idx, pos_f + n_up * (0.06 * r0), e1, e2, n_up, r1, 0.78 * r1, 6, 0.42, rc, c_heart, c_inner_rim)
	if out_v.is_empty():
		return mesh
	var new_arr := []
	new_arr.resize(Mesh.ARRAY_MAX)
	new_arr[Mesh.ARRAY_VERTEX] = out_v
	new_arr[Mesh.ARRAY_NORMAL] = out_n
	new_arr[Mesh.ARRAY_TEX_UV] = out_uv
	new_arr[Mesh.ARRAY_TEX_UV2] = out_uv2
	new_arr[Mesh.ARRAY_COLOR] = out_c
	new_arr[Mesh.ARRAY_INDEX] = out_idx
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, new_arr)
	return KratorCook.cook_mesh(out)


static func _append_lotus_whorl(out_v: PackedVector3Array, out_n: PackedVector3Array, out_uv: PackedVector2Array,
		out_uv2: PackedVector2Array, out_c: PackedColorArray, out_idx: PackedInt32Array, p_ctr: Vector3, e1: Vector3, e2: Vector3,
		n_up: Vector3, rad: float, cup_lift: float, n_sides: int, phase: float, rc: Rect2, col_ctr: Color, col_rim: Color) -> void:
	var base := out_v.size()
	out_v.append(p_ctr)
	out_n.append(n_up)
	out_uv.append(rc.position + rc.size * 0.5)
	out_uv2.append(Vector2(0.03, phase))
	out_c.append(col_ctr)
	for k in n_sides:
		var a := phase + float(k) * TAU / float(n_sides)
		var ca := cos(a)
		var sa := sin(a)
		var dir := e1 * ca + e2 * sa
		var crown_wave := 0.88 + 0.24 * float(k & 1)
		out_v.append(p_ctr + dir * rad + n_up * (cup_lift * crown_wave))
		out_n.append((n_up * 0.82 + dir * 0.34).normalized())
		out_uv.append(rc.position + rc.size * Vector2(0.5 + 0.49 * ca, 0.5 + 0.49 * sa))
		out_uv2.append(Vector2(0.26, phase + float(k) * 0.17))
		out_c.append(col_rim)
	# Vulkan CW winding around +n_up where e1.cross(e2) == +n_up: (center, v_{k+1}, v_k)
	for k in n_sides:
		var k_next := (k + 1) % n_sides
		out_idx.append(base)
		out_idx.append(base + 1 + k_next)
		out_idx.append(base + 1 + k)


static func _upgrade_trumpet_cups(mesh: ArrayMesh, subdiv_passes: int) -> ArrayMesh:
	var arr := mesh.surface_get_arrays(0)
	if not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array) or not (arr[Mesh.ARRAY_NORMAL] is PackedVector3Array) or not (arr[Mesh.ARRAY_COLOR] is PackedColorArray):
		return mesh
	var cur_arr := arr.duplicate()
	var smooth_only := subdiv_passes <= 0
	var passes := maxi(1, subdiv_passes)
	for pass_i in passes:
		cur_arr = _subdivide_trumpet_ring_pass(cur_arr, pass_i == 0, not smooth_only)
	_soft_normals(cur_arr, BARK_SOFT_COS)
	var nv_s := (cur_arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var seq_idx := PackedInt32Array()
	seq_idx.resize(nv_s)
	for i in nv_s:
		seq_idx[i] = i
	cur_arr[Mesh.ARRAY_INDEX] = seq_idx
	var out_s := ArrayMesh.new()
	out_s.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, cur_arr)
	return KratorCook.cook_mesh(out_s)


static func _subdivide_trumpet_ring_pass(arr: Array, smooth_vcol: bool, do_split: bool) -> Array:
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var UV0: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
	var C: PackedColorArray = arr[Mesh.ARRAY_COLOR]
	var n_tri := int(V.size() / 3)
	var pos_id := PackedInt32Array()
	pos_id.resize(V.size())
	var pmap := {}
	var p_pos := PackedVector3Array()
	var p_green := PackedByteArray()
	var p_col: Array[Color] = []
	var p_cnt := PackedInt32Array()
	for i in V.size():
		var k := Vector3i(roundi(V[i].x * 1000.0), roundi(V[i].y * 1000.0), roundi(V[i].z * 1000.0))
		var pid: int
		if pmap.has(k):
			pid = int(pmap[k])
		else:
			pid = p_col.size()
			pmap[k] = pid
			p_pos.append(V[i])
			p_col.append(Color(0, 0, 0, 1))
			p_cnt.append(0)
			p_green.append(0)
		pos_id[i] = pid
		p_col[pid] += C[i]
		p_cnt[pid] += 1
		if C[i].g > C[i].r * 1.005 and C[i].g > C[i].b * 1.12:
			p_green[pid] = 1
	var np := p_col.size()
	for pid in np:
		if p_cnt[pid] > 0:
			p_col[pid] /= float(p_cnt[pid])
	var ring_nbrs: Array = []
	ring_nbrs.resize(np)
	for pid in np:
		ring_nbrs[pid] = PackedInt32Array()
	for t in n_tri:
		var b := t * 3
		for e in 3:
			var ia := b + e
			var ib := b + ((e + 1) % 3)
			var pa := pos_id[ia]
			var pb := pos_id[ib]
			if pa != pb and p_green[pa] == 1 and p_green[pb] == 1 and absf(V[ia].y - V[ib].y) < 0.004:
				var la: PackedInt32Array = ring_nbrs[pa]
				if not la.has(pb):
					la.append(pb)
					ring_nbrs[pa] = la
				var lb: PackedInt32Array = ring_nbrs[pb]
				if not lb.has(pa):
					lb.append(pa)
					ring_nbrs[pb] = lb
	if smooth_vcol:
		for _pass in 3:
			var nxt_c: Array[Color] = []
			nxt_c.resize(np)
			for pid in np:
				var nb: PackedInt32Array = ring_nbrs[pid]
				if p_green[pid] == 0 or nb.is_empty():
					nxt_c[pid] = p_col[pid]
					continue
				var acc := p_col[pid]
				for q in nb:
					acc += p_col[q]
				nxt_c[pid] = p_col[pid].lerp(acc / float(1 + nb.size()), 0.82)
			p_col = nxt_c
	var C2 := C.duplicate()
	for i in V.size():
		var pid := pos_id[i]
		if p_green[pid] == 1:
			C2[i] = Color(p_col[pid].r, p_col[pid].g, p_col[pid].b, C[i].a)
	if not do_split:
		arr[Mesh.ARRAY_COLOR] = C2
		return arr
	# Exact geometric centre of each closed horizontal lathe ring via connected components of ring_nbrs
	var ring_ctr := PackedVector3Array()
	ring_ctr.resize(np)
	var ring_valid := PackedByteArray()
	ring_valid.resize(np)
	var seen := PackedByteArray()
	seen.resize(np)
	for pid in np:
		if seen[pid] == 1 or p_green[pid] == 0 or (ring_nbrs[pid] as PackedInt32Array).is_empty():
			continue
		var comp := PackedInt32Array([pid])
		seen[pid] = 1
		var qi := 0
		var c_sum := Vector3.ZERO
		while qi < comp.size():
			var cur := comp[qi]
			qi += 1
			c_sum += p_pos[cur]
			for nb_id in (ring_nbrs[cur] as PackedInt32Array):
				if seen[nb_id] == 0:
					seen[nb_id] = 1
					comp.append(nb_id)
		if comp.size() >= 6:
			var ctr_p := c_sum / float(comp.size())
			for cid in comp:
				ring_ctr[cid] = ctr_p
				ring_valid[cid] = 1
	var sv := PackedVector3Array()
	var sn := PackedVector3Array()
	var suv := PackedVector2Array()
	var sc := PackedColorArray()
	for t in n_tri:
		var i0 := t * 3
		var i1 := i0 + 1
		var i2 := i0 + 2
		var split_e := -1
		var pairs := [[i0, i1], [i1, i2], [i2, i0]]
		for e in 3:
			var a: int = pairs[e][0]
			var b2: int = pairs[e][1]
			var pa := pos_id[a]
			var pb := pos_id[b2]
			if pa != pb and ring_valid[pa] == 1 and ring_valid[pb] == 1 and absf(V[a].y - V[b2].y) < 0.004:
				split_e = e
				break
		if split_e < 0:
			for idx_k: int in [i0, i1, i2]:
				sv.append(V[idx_k]); sn.append(N[idx_k]); suv.append(UV0[idx_k]); sc.append(C2[idx_k])
			continue
		var ea := i0 if split_e == 0 else (i1 if split_e == 1 else i2)
		var eb := i1 if split_e == 0 else (i2 if split_e == 1 else i0)
		var ctr_ring := ring_ctr[pos_id[ea]]
		var ra := Vector2(V[ea].x - ctr_ring.x, V[ea].z - ctr_ring.z)
		var rb := Vector2(V[eb].x - ctr_ring.x, V[eb].z - ctr_ring.z)
		var r_mid_len := 0.5 * (ra.length() + rb.length())
		var r_dir := (ra + rb).normalized()
		var m_v := 0.5 * (V[ea] + V[eb])
		if r_dir.length_squared() > 0.25 and r_mid_len > 0.03:
			m_v = Vector3(ctr_ring.x + r_dir.x * r_mid_len, 0.5 * (V[ea].y + V[eb].y), ctr_ring.z + r_dir.y * r_mid_len)
		var m_n := (N[ea] + N[eb]).normalized()
		var m_uv := 0.5 * (UV0[ea] + UV0[eb])
		var m_c := 0.5 * (C2[ea] + C2[eb])
		if split_e == 0:
			sv.append_array([V[i0], m_v, V[i2], m_v, V[i1], V[i2]])
			sn.append_array([N[i0], m_n, N[i2], m_n, N[i1], N[i2]])
			suv.append_array([UV0[i0], m_uv, UV0[i2], m_uv, UV0[i1], UV0[i2]])
			sc.append_array([C2[i0], m_c, C2[i2], m_c, C2[i1], C2[i2]])
		elif split_e == 1:
			sv.append_array([V[i0], V[i1], m_v, V[i0], m_v, V[i2]])
			sn.append_array([N[i0], N[i1], m_n, N[i0], m_n, N[i2]])
			suv.append_array([UV0[i0], UV0[i1], m_uv, UV0[i0], m_uv, UV0[i2]])
			sc.append_array([C2[i0], C2[i1], m_c, C2[i0], m_c, C2[i2]])
		else:
			sv.append_array([V[i0], V[i1], m_v, m_v, V[i1], V[i2]])
			sn.append_array([N[i0], N[i1], m_n, m_n, N[i1], N[i2]])
			suv.append_array([UV0[i0], UV0[i1], m_uv, m_uv, UV0[i1], UV0[i2]])
			sc.append_array([C2[i0], C2[i1], m_c, m_c, C2[i1], C2[i2]])
	var s_arr := []
	s_arr.resize(Mesh.ARRAY_MAX)
	s_arr[Mesh.ARRAY_VERTEX] = sv
	s_arr[Mesh.ARRAY_NORMAL] = sn
	s_arr[Mesh.ARRAY_TEX_UV] = suv
	s_arr[Mesh.ARRAY_COLOR] = sc
	return s_arr


## Stretch multi-segment BIO.geo.ribbon chains (Veil Oak & Beard Tree curtains, Frost Willow curtains, Wisteria racemes,
## aerial strands, Wingnut catkins) so ONE continuous cutout runs unbroken from bough to tip instead of 2-4 disconnected tiles.
func _stretch_ribbons(use_libtex: bool) -> void:
	var t0 := Time.get_ticks_msec()
	var use_libleaf := use_libtex and not OS.get_environment("KRATOR_XA_SKIP").split(",", false).has("libleaf")
	var slots := _discover_slots(protos)
	var card_of: Dictionary = slots["card"]
	var done := {}
	var n_meshes := 0
	var n_chains := 0
	for pkey: String in protos.keys():
		if not pkey.begins_with("0|"):
			continue
		var sp_idx := int(pkey.get_slice("|", 1))
		var seed_base := pkey.hash()
		for pt_v: Variant in (protos[pkey]["parts"] as Array):
			var pt: Dictionary = pt_v
			var mesh := pt.get("mesh") as ArrayMesh
			var sm := pt.get("material") as ShaderMaterial
			if mesh == null or sm == null or sm.shader != KratorBiome.FOLIAGE or bool(sm.get_shader_parameter("use_an")) or mesh.get_surface_count() == 0:
				continue
			var cslot := str(card_of.get(sm, ""))
			var at := float(sm.get_shader_parameter("alpha_test"))
			var is_catkin := (sp_idx == 12 and absf(at - 0.35) < 0.004)
			if not (cslot in ["beard", "willow", "raceme", "hang"]) and not is_catkin:
				continue
			var cells: Array = [Rect2(0.0, 0.0, 1.0, 1.0)]
			var sheet_baked := false
			if cslot == "raceme" and use_libtex:
				cells = RACEME_CELLS
				sheet_baked = true
			elif cslot == "beard" and use_libleaf:
				cells = BEARD_CELLS
				sheet_baked = true
			elif cslot == "willow" and use_libleaf:
				cells = WILLOW_CELLS
				sheet_baked = true
			elif cslot == "hang" and use_libleaf:
				cells = HANG_CELLS
				sheet_baked = true
			var dkey := "%d|%s|%d" % [mesh.get_instance_id(), cslot, 1 if sheet_baked else 0]
			if done.has(dkey):
				pt["mesh"] = done[dkey]
				if sheet_baked:
					pt["ribbon_sheet"] = true
				continue
			var res := _stretch_ribbon_mesh(mesh, cells, seed_base)
			var out_m: ArrayMesh = res[0]
			done[dkey] = out_m
			pt["mesh"] = out_m
			if out_m != mesh:
				n_meshes += 1
				n_chains += int(res[1])
				if sheet_baked:
					pt["ribbon_sheet"] = true
	ribbon_stats = {"meshes": n_meshes, "chains": n_chains, "ms": Time.get_ticks_msec() - t0}


static func _stretch_ribbon_mesh(mesh: ArrayMesh, cells: Array, seed_base: int) -> Array:
	var arr := mesh.surface_get_arrays(0)
	if not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array) or not (arr[Mesh.ARRAY_TEX_UV] is PackedVector2Array):
		return [mesh, 0]
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var UV0: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
	if V.size() < 12 or (V.size() % 6) != 0:
		return [mesh, 0]
	var nq := int(V.size() / 6)
	var UV2 := UV0.duplicate()
	var chains := 0
	var q0 := 0
	var any_stretched := false
	while q0 < nq:
		var q1 := q0 + 1
		while q1 < nq:
			var top_mid := 0.5 * (V[q1 * 6] + V[q1 * 6 + 2])
			var bot_prev := 0.5 * (V[(q1 - 1) * 6 + 1] + V[(q1 - 1) * 6 + 5])
			if top_mid.distance_squared_to(bot_prev) > 0.0025:
				break
			q1 += 1
		var clen := q1 - q0
		if clen >= 2:
			any_stretched = true
			var rc: Rect2 = cells[int(KRand.unit(KRand.cell(seed_base + 7717, chains, nq)) * cells.size()) % cells.size()]
			for q in range(q0, q1):
				var seg := float(q - q0)
				for k in 6:
					var vi := q * 6 + k
					var u_loc := clampf(UV0[vi].x, 0.0, 1.0)
					var v_loc := (seg + clampf(UV0[vi].y, 0.0, 1.0)) / float(clen)
					UV2[vi] = Vector2(rc.position.x + u_loc * rc.size.x, rc.position.y + v_loc * rc.size.y)
			chains += 1
		q0 = q1
	if not any_stretched:
		return [mesh, 0]
	arr[Mesh.ARRAY_TEX_UV] = UV2
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], _surface_lods(mesh, 0))
	if mesh.shadow_mesh != null:
		out.shadow_mesh = mesh.shadow_mesh
	return [out, chains]


## 1. Seat detached or hovering BIO.geo.clump() islands across all woody species directly onto dense triangle+edge wood
##    samples (closing 0.3..3.1 m gaps above blunt BIO.beam('rod') tips on cloudpine 0|3, ginkgo 0|1, dawnredwood 0|0,
##    wollemi 0|22, hazeblossom 0|18, oaks 0|11/0|37, etc.), and graft tapered 5-sided forked woody sub-twigs onto hero boughs.
## 2. De-grid all 3x3 9-cell sprite sheets (needle, ginkgo, feather, blossom, leaflet, broad_oak, broad_beech) + olive into
##    crisp single-sprig cells with 3D spherical-dome splay on hero crowns and UV2.x wood-pinned wind sway weights.
## THE RODS ROUND (the owner, 2026-12-14, 3.webp: the dawn redwood's boughs read as planks). BIO.beam puts a six-sided unit
## cylinder at the scale [2*r0, L, 2*r1] and the HTML's shader tapers it from r0 to r1; the library is baked, so it carries the
## ellipse (the redwood's boughs 0.56 m by 0.10 m, the same at both ends). Each such 12-triangle block is drawn again as a round
## tube, r0 at its base and r1 at its tip. Its first corner is on the tip ring at theta 0, the local z axis (three's
## CylinderGeometry order, kept by the bake and the import); the two rings are the same ellipse, one moved the rod's length.
const ROD_SIDES := 8
const ROD_TOL2 := 9e-6   # (3 mm)^2: the import stores positions compressed (16 bits across a 40 m tree, about 0.6 mm), so a ring
	# moved by the rod is matched to millimetres, not to float precision (2026-12-14: 79 of the redwood's 127 rods missed at 0.3 mm)

func _round_rods() -> int:
	var done := {}
	var n_rods := 0
	for pkey: String in protos.keys():
		if not pkey.begins_with("0|"):
			continue
		for pt_v: Variant in (protos[pkey]["parts"] as Array):
			var pt: Dictionary = pt_v
			var mesh := pt.get("mesh") as ArrayMesh
			var sm := pt.get("material") as ShaderMaterial
			if mesh == null or (sm != null and sm.shader == KratorBiome.FOLIAGE) or mesh.get_surface_count() != 1:
				continue
			if done.has(mesh):
				pt["mesh"] = done[mesh]
				continue
			var res := _round_rod_mesh(mesh)
			done[mesh] = res[0]
			pt["mesh"] = res[0]
			n_rods += int(res[1])
	return n_rods


static func _round_rod_mesh(mesh: ArrayMesh) -> Array:
	if mesh.surface_get_primitive_type(0) != Mesh.PRIMITIVE_TRIANGLES:
		return [mesh, 0]
	var arr := mesh.surface_get_arrays(0)
	if not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array) or not (arr[Mesh.ARRAY_NORMAL] is PackedVector3Array):
		return [mesh, 0]
	for skip_i in [Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_CUSTOM1, Mesh.ARRAY_CUSTOM2, Mesh.ARRAY_CUSTOM3, Mesh.ARRAY_BONES, Mesh.ARRAY_WEIGHTS]:
		if arr[skip_i] != null:
			return [mesh, 0]
	var V_in: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var N_in: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
	var n_corner := idx.size() if not idx.is_empty() else V_in.size()
	if n_corner == 0 or n_corner % 36 != 0:
		return [mesh, 0]
	var C_in: PackedColorArray = arr[Mesh.ARRAY_COLOR] if arr[Mesh.ARRAY_COLOR] is PackedColorArray else PackedColorArray()
	var UV_in: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV] if arr[Mesh.ARRAY_TEX_UV] is PackedVector2Array else PackedVector2Array()
	var UV2_in: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV2] if arr[Mesh.ARRAY_TEX_UV2] is PackedVector2Array else PackedVector2Array()
	var T_in: PackedFloat32Array = arr[Mesh.ARRAY_TANGENT] if arr[Mesh.ARRAY_TANGENT] is PackedFloat32Array else PackedFloat32Array()
	var has_c := C_in.size() == V_in.size()
	var has_uv := UV_in.size() == V_in.size()
	var has_uv2 := UV2_in.size() == V_in.size()
	var has_t := T_in.size() == V_in.size() * 4
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var C := PackedColorArray()
	var UV := PackedVector2Array()
	var UV2 := PackedVector2Array()
	var T := PackedFloat32Array()
	var n_round := 0
	var sin60 := sin(PI / 3.0)
	for b in range(0, n_corner, 36):
		# the block's twelve points, each with a corner that carries its colour and UVs
		var pts: Array[Vector3] = []
		var src: Array[int] = []
		for k in 36:
			var vi := idx[b + k] if not idx.is_empty() else (b + k)
			var p := V_in[vi]
			var seen := false
			for q: Vector3 in pts:
				if q.distance_squared_to(p) < 1e-6:
					seen = true
					break
			if not seen:
				pts.append(p)
				src.append(vi)
		var ok := pts.size() == 12
		var d := Vector3.ZERO
		if ok:
			# the move that carries the tip ring onto the base ring: from the first corner to the point that pairs every point
			ok = false
			for j in range(1, 12):
				var dj := pts[j] - pts[0]
				var pairs := 0
				for p: Vector3 in pts:
					for q: Vector3 in pts:
						if (q - p - dj).length_squared() < ROD_TOL2 or (p - q - dj).length_squared() < ROD_TOL2:
							pairs += 1
							break
				if pairs == 12:
					d = dj
					ok = true
					break
		var L := d.length()
		var r0 := 0.0
		var r1 := 0.0
		var cb := Vector3.ZERO
		var axis := Vector3.UP
		var ez := Vector3.FORWARD
		var ex := Vector3.RIGHT
		var tip_src := src[0] if not src.is_empty() else 0
		var base_src := tip_src
		if ok and L > 1e-4:
			axis = -d / L
			var tip: Array[Vector3] = []
			for j in 12:
				for q_i in 12:
					if (pts[q_i] - pts[j] - d).length_squared() < ROD_TOL2:
						tip.append(pts[j])
						if j == 0:
							base_src = src[q_i]
						break
			ok = tip.size() == 6
			if ok:
				for q: Vector3 in tip:
					cb += q
				cb /= 6.0
				var z0 := pts[0] - cb
				r1 = z0.length()
				ok = r1 > 1e-3 and absf(z0.dot(axis)) < 4e-3 * maxf(1.0, L)
				if ok:
					ez = z0 / r1
					ex = ez.cross(axis).normalized()
					for q: Vector3 in tip:
						r0 = maxf(r0, absf((q - cb).dot(ex)) / sin60)
					ok = r0 > 1e-5
		else:
			ok = false
		if not ok:
			for k in 36:
				var vi := idx[b + k] if not idx.is_empty() else (b + k)
				V.append(V_in[vi])
				N.append(N_in[vi])
				if has_c:
					C.append(C_in[vi])
				if has_uv:
					UV.append(UV_in[vi])
				if has_uv2:
					UV2.append(UV2_in[vi])
				if has_t:
					for t_k in 4:
						T.append(T_in[vi * 4 + t_k])
			continue
		n_round += 1
		var ca := cb + d
		var r_tip := minf(r1, maxf(r0 * 0.24, 0.015))
		var horiz := sqrt(maxf(0.0, 1.0 - axis.y * axis.y))
		var droop_amp := 0.068 * L * horiz
		var regen_uv := (not has_uv) or (UV_in[base_src].distance_squared_to(UV_in[tip_src]) < 1e-4)
		var u_wraps := maxf(1.0, roundf(TAU * r0 * 1.35))
		var seg_ts := [0.0, 0.36, 0.70, 1.0]
		for seg_i in 3:
			var t_a := float(seg_ts[seg_i])
			var t_b := float(seg_ts[seg_i + 1])
			var c_a := ca.lerp(cb, t_a) - Vector3.UP * (droop_amp * t_a * t_a)
			var c_b := ca.lerp(cb, t_b) - Vector3.UP * (droop_amp * t_b * t_b)
			var r_a := lerpf(r0, r_tip, pow(t_a, 0.82))
			var r_b := lerpf(r0, r_tip, pow(t_b, 0.82))
			var seg_vec := c_b - c_a
			var seg_len := maxf(seg_vec.length(), 1e-4)
			var seg_ax := seg_vec / seg_len
			var slope := (r_a - r_b) / seg_len
			var v_uv_a := t_a * L * 0.45
			var v_uv_b := t_b * L * 0.45
			for i in ROD_SIDES:
				var a0 := TAU * float(i) / float(ROD_SIDES)
				var a1 := TAU * float(i + 1) / float(ROD_SIDES)
				var u0 := ex * sin(a0) + ez * cos(a0)
				var u1 := ex * sin(a1) + ez * cos(a1)
				var n0 := (u0 + seg_ax * slope).normalized()
				var n1 := (u1 + seg_ax * slope).normalized()
				var qa0 := c_a + u0 * r_a
				var qa1 := c_a + u1 * r_a
				var qb0 := c_b + u0 * r_b
				var qb1 := c_b + u1 * r_b
				var out_n := (u0 + u1).normalized()
				var uva0 := Vector2(float(i) / float(ROD_SIDES) * u_wraps, v_uv_a) if regen_uv else UV_in[base_src]
				var uva1 := Vector2(float(i + 1) / float(ROD_SIDES) * u_wraps, v_uv_a) if regen_uv else UV_in[base_src]
				var uvb0 := Vector2(float(i) / float(ROD_SIDES) * u_wraps, v_uv_b) if regen_uv else UV_in[tip_src]
				var uvb1 := Vector2(float(i + 1) / float(ROD_SIDES) * u_wraps, v_uv_b) if regen_uv else UV_in[tip_src]
				# outward faces wind clockwise in Godot 4
				var tris := [
					[qa0, n0, base_src, uva0], [qb0, n0, tip_src, uvb0], [qa1, n1, base_src, uva1],
					[qa1, n1, base_src, uva1], [qb0, n0, tip_src, uvb0], [qb1, n1, tip_src, uvb1],
				]
				for t3 in 2:
					var c0: Array = tris[t3 * 3]
					var c1: Array = tris[t3 * 3 + 1]
					var c2: Array = tris[t3 * 3 + 2]
					if ((c1[0] as Vector3) - (c0[0] as Vector3)).cross((c2[0] as Vector3) - (c0[0] as Vector3)).dot(out_n) > 0.0:
						var sw := c1
						c1 = c2
						c2 = sw
					for c_v: Array in [c0, c1, c2]:
						var sv := int(c_v[2])
						V.append(c_v[0])
						N.append(c_v[1])
						if has_c:
							C.append(C_in[sv])
						UV.append(c_v[3])
						if has_uv2:
							UV2.append(UV2_in[sv])
						if has_t:
							T.append(seg_ax.x)
							T.append(seg_ax.y)
							T.append(seg_ax.z)
							T.append(1.0)
	if n_round == 0:
		return [mesh, 0]
	var out_arr := []
	out_arr.resize(Mesh.ARRAY_MAX)
	out_arr[Mesh.ARRAY_VERTEX] = V
	out_arr[Mesh.ARRAY_NORMAL] = N
	if has_c:
		out_arr[Mesh.ARRAY_COLOR] = C
	if not UV.is_empty():
		out_arr[Mesh.ARRAY_TEX_UV] = UV
	if has_uv2:
		out_arr[Mesh.ARRAY_TEX_UV2] = UV2
	if has_t:
		out_arr[Mesh.ARRAY_TANGENT] = T
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out_arr)
	out.surface_set_material(0, mesh.surface_get_material(0))
	return [out, n_round]


const TWIG_SPECIES := [0, 1, 3, 5, 6, 7, 8, 9, 10, 11, 12, 13, 18, 22, 24, 29, 32, 37]
const FORK_PAD_SPECIES := [1, 3, 5, 18, 29, 32]

func _upgrade_crowns(use_libleaf: bool) -> void:
	var t0 := Time.get_ticks_msec()
	var rods_rounded := _round_rods()
	var use_libtex := not OS.get_environment("KRATOR_XA_SKIP").split(",", false).has("libtex")
	var slots := _discover_slots(protos)
	var card_of: Dictionary = slots["card"]
	var seated_total := 0
	var twigs_total := 0
	var meshes_built := 0
	for pkey: String in protos.keys():
		if not pkey.begins_with("0|"):
			continue
		var sp_idx := int(pkey.get_slice("|", 1))
		if sp_idx in [2, 31]:
			continue
		var is_hero := pkey.ends_with("|2")
		var seed_base := pkey.hash()
		var proto_parts: Array = protos[pkey]["parts"]
		var wood_pts := PackedVector3Array()
		var wood_pidx := PackedInt32Array()
		var wood_cols := PackedColorArray()
		var max_wood_y := -1e9
		var tree_ctr_xz := Vector2.ZERO
		var tree_ctr_n := 0
		for pidx in proto_parts.size():
			var pt_w: Dictionary = proto_parts[pidx]
			var wm := pt_w.get("mesh") as ArrayMesh
			var wsm := pt_w.get("material") as ShaderMaterial
			if wm == null or wsm == null or wm.get_surface_count() == 0:
				continue
			var is_bark := wsm.shader == KratorBiome.BARK
			var is_lib_w := KratorKmat.is_lib(wsm.shader)
			if not is_bark and not is_lib_w:
				continue
			# Exclude small untextured fruit/berry/pod solids (short <0.50 m triangle edges) on fruit-bearing species
			var filter_long_rods := is_lib_w and not bool(wsm.get_shader_parameter("has_albedo")) and (sp_idx in [5, 13, 14, 15, 17, 21, 22, 24, 32, 35])
			var warr := wm.surface_get_arrays(0)
			if not (warr[Mesh.ARRAY_VERTEX] is PackedVector3Array):
				continue
			var wv: PackedVector3Array = warr[Mesh.ARRAY_VERTEX]
			var wc: PackedColorArray = warr[Mesh.ARRAY_COLOR] if warr[Mesh.ARRAY_COLOR] is PackedColorArray else PackedColorArray()
			var has_wc := wc.size() == wv.size()
			var widx: PackedInt32Array = warr[Mesh.ARRAY_INDEX] if warr[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
			var n_tri := int(widx.size() / 3) if not widx.is_empty() else int(wv.size() / 3)
			var t_step := maxi(1, int(n_tri / 360))
			var ti := 0
			while ti < n_tri:
				var i0 := widx[ti * 3] if not widx.is_empty() else (ti * 3)
				var i1 := widx[ti * 3 + 1] if not widx.is_empty() else (ti * 3 + 1)
				var i2 := widx[ti * 3 + 2] if not widx.is_empty() else (ti * 3 + 2)
				var p0 := wv[i0]
				var p1 := wv[i1]
				var p2 := wv[i2]
				var e01 := p0.distance_to(p1)
				var e12 := p1.distance_to(p2)
				var e20 := p2.distance_to(p0)
				var max_e := maxf(e01, maxf(e12, e20))
				if filter_long_rods and max_e < 0.50:
					ti += t_step
					continue
				var c_tri := wc[i0] if has_wc else Color(0.36, 0.26, 0.20, 1.0)
				for sample_p: Vector3 in [p0, 0.333333 * (p0 + p1 + p2)]:
					wood_pts.append(sample_p)
					wood_pidx.append(pidx)
					wood_cols.append(c_tri)
					if sample_p.y > max_wood_y:
						max_wood_y = sample_p.y
					if sample_p.y < 2.2:
						tree_ctr_xz += Vector2(sample_p.x, sample_p.z)
						tree_ctr_n += 1
				for pair: Array in [[p0, p1, e01], [p1, p2, e12], [p2, p0, e20]]:
					var elen := float(pair[2])
					if elen > 0.52:
						var pa: Vector3 = pair[0]
						var pb: Vector3 = pair[1]
						var n_sub := mini(10, int(ceil(elen / 0.44)))
						for s in range(1, n_sub):
							var sp_pt := pa.lerp(pb, float(s) / float(n_sub))
							wood_pts.append(sp_pt)
							wood_pidx.append(pidx)
							wood_cols.append(c_tri)
							if sp_pt.y > max_wood_y:
								max_wood_y = sp_pt.y
				ti += t_step
		var bole_xz := (tree_ctr_xz / float(tree_ctr_n)) if tree_ctr_n > 0 else Vector2.ZERO
		var twigs_by_part := {}
		var twigs_here := 0
		var tight_pad_sp: bool = sp_idx in [0, 1, 3, 5, 13, 17, 18, 22, 24, 29, 32]
		var can_graft := is_hero and (sp_idx in TWIG_SPECIES) and not wood_pts.is_empty()

		for pt_v: Variant in proto_parts:
			var pt: Dictionary = pt_v
			if bool(pt.get("ribbon_sheet", false)) or bool(pt.get("trumpet_lotus_sheet", false)) or bool(pt.get("palm_3d_crown", false)) or bool(pt.get("fan_sheet", false)):
				continue
			var mesh := pt.get("mesh") as ArrayMesh
			var sm := pt.get("material") as ShaderMaterial
			if mesh == null or sm == null or sm.shader != KratorBiome.FOLIAGE or not bool(sm.get_shader_parameter("has_tex")) or mesh.get_surface_count() == 0:
				continue
			var arr := mesh.surface_get_arrays(0)
			if not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array) or not (arr[Mesh.ARRAY_TEX_UV] is PackedVector2Array):
				continue
			var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			if V.size() < 18 or (V.size() % 18) != 0:
				continue
			var UV0: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
			if UV0[0].distance_squared_to(Vector2.ZERO) > 0.01 or UV0[2].distance_squared_to(Vector2.ONE) > 0.01:
				continue
			var V_work := V.duplicate()
			var n_clumps := int(V_work.size() / 18)
			var clump_anchor := PackedVector3Array()
			clump_anchor.resize(n_clumps)
			var seated_here := 0
			if not wood_pts.is_empty():
				for ci in n_clumps:
					var cb := ci * 18
					var c_sum := Vector3.ZERO
					var c_min := V_work[cb]
					var c_max := V_work[cb]
					for k in 18:
						var vp := V_work[cb + k]
						c_sum += vp
						c_min = c_min.min(vp)
						c_max = c_max.max(vp)
					var ctr := c_sum / 18.0
					var rad := maxf(0.35, 0.36 * c_min.distance_to(c_max))
					var best_i := 0
					var best_metric := 1e18
					for wi in wood_pts.size():
						var wp := wood_pts[wi]
						var dx := ctr.x - wp.x
						var dz := ctr.z - wp.z
						var dy := ctr.y - wp.y
						# Slightly favour wood directly below or level with the clump over higher limbs
						var wy := 1.05 if (dy >= -0.25 and dy <= 1.2) else 1.45
						var m_d2 := dx * dx + dz * dz + wy * dy * dy
						if m_d2 < best_metric:
							best_metric = m_d2
							best_i = wi
					var best_w := wood_pts[best_i]
					var off := ctr - best_w
					var d_off := off.length()
					var max_dist := clampf((0.28 if tight_pad_sp else 0.40) * rad, 0.20, 0.62 if tight_pad_sp else 1.02)
					var max_above := clampf((0.10 if tight_pad_sp else 0.22) * rad, 0.07, 0.26 if tight_pad_sp else 0.56)
					var new_ctr := ctr
					var moved := false
					if d_off > max_dist:
						new_ctr = best_w + (off / d_off) * max_dist
						moved = true
					if new_ctr.y - best_w.y > max_above:
						new_ctr.y = best_w.y + max_above
						moved = true
					if new_ctr.y > max_wood_y + max_above:
						new_ctr.y = max_wood_y + max_above
						moved = true
					if moved:
						var delta := new_ctr - ctr
						for k in 18:
							V_work[cb + k] += delta
						seated_here += 1
					clump_anchor[ci] = best_w
					if can_graft and twigs_here < 84:
						var wp_part := wood_pidx[best_i]
						var wp_col := wood_cols[best_i]
						var out_raw := Vector3(new_ctr.x - best_w.x, (new_ctr.y - best_w.y) * 0.65, new_ctr.z - best_w.z)
						if out_raw.length_squared() < 0.02:
							out_raw = Vector3(best_w.x - bole_xz.x, 0.18, best_w.z - bole_xz.y)
						var out_dir := out_raw.normalized() if out_raw.length_squared() > 1e-5 else Vector3.UP
						var p_root := best_w - out_dir * 0.07
						var p_mid := best_w.lerp(new_ctr, 0.65)
						var p_tip := new_ctr + out_dir * clampf(0.32 * rad, 0.16, 0.68)
						var r0 := clampf(0.036 * rad, 0.026, 0.072)
						if not twigs_by_part.has(wp_part):
							twigs_by_part[wp_part] = []
						var tlist: Array = twigs_by_part[wp_part]
						tlist.append([p_root, p_mid, p_tip, r0, r0 * 0.62, 0.012, wp_col])
						twigs_here += 1
						# Fork 2 short bonsai sub-branchlets into exposed horizontal pads (cloudpine, ginkgo, olive, hazeblossom)
						if (sp_idx in FORK_PAD_SPECIES) and rad >= 0.85 and twigs_here <= 80:
							var side_t := Vector3(-out_dir.z, 0.0, out_dir.x)
							side_t = side_t.normalized() if side_t.length_squared() > 1e-5 else Vector3.RIGHT
							for sgn: float in [-1.0, 1.0]:
								var f_dir := (out_dir * 0.72 + side_t * (0.66 * sgn) + Vector3.UP * 0.08).normalized()
								var f_end := p_mid + f_dir * clampf(0.42 * rad, 0.22, 0.78)
								tlist.append([p_mid - out_dir * 0.04, p_mid.lerp(f_end, 0.52), f_end, r0 * 0.64, r0 * 0.38, 0.010, wp_col])
								twigs_here += 1
			else:
				for ci in n_clumps:
					clump_anchor[ci] = V_work[ci * 18]

			var cslot := str(card_of.get(sm, ""))
			var cells: Array = []
			var isotropic := false
			var stem_at_top := false
			if use_libleaf and cslot == "broad_oak":
				cells = BEECH_CELLS if (sp_idx in [4, 7, 8, 9, 10, 12, 13, 24]) else SHELFOAK_CELLS
				isotropic = true
			elif use_libleaf and cslot == "needle":
				cells = NEEDLE_SHEET_CELLS
			elif use_libleaf and cslot == "ginkgo":
				cells = GINKGO_SHEET_CELLS
			elif use_libleaf and cslot in ["feather", "leaflet"]:
				cells = FEATHER_SHEET_CELLS
			elif use_libleaf and cslot == "olive":
				cells = OLIVE_CELLS
				stem_at_top = true
			elif use_libtex and cslot == "blossom":
				cells = BLOSSOM_SHEET_CELLS

			seated_total += seated_here
			if cells.is_empty():
				if seated_here > 0:
					arr[Mesh.ARRAY_VERTEX] = V_work
					var out_seated := ArrayMesh.new()
					out_seated.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], _surface_lods(mesh, 0))
					if mesh.shadow_mesh != null:
						out_seated.shadow_mesh = mesh.shadow_mesh
					pt["mesh"] = out_seated
					meshes_built += 1
				continue

			var N0: PackedVector3Array = (arr[Mesh.ARRAY_NORMAL] as PackedVector3Array).duplicate()
			var C0: PackedColorArray = (arr[Mesh.ARRAY_COLOR] as PackedColorArray).duplicate() if arr[Mesh.ARRAY_COLOR] is PackedColorArray else PackedColorArray()
			var UV_base := UV0.duplicate()
			var has_col := C0.size() == V_work.size()
			var grew_clumps := false
			# Clothe bare inner horizontal boughs of dawnredwood (0|0|*) with feathery copper-green sprays from trunk to tip
			if sp_idx == 0 and not wood_pts.is_empty():
				var orig_clumps := n_clumps
				for ci_r in orig_clumps:
					var anc_r := clump_anchor[ci_r]
					var reach_r := Vector2(anc_r.x - bole_xz.x, anc_r.z - bole_xz.y).length()
					if reach_r < 1.55:
						continue
					var bole_y := Vector3(bole_xz.x, anc_r.y + 0.24, bole_xz.y)
					var fracs: Array = [0.36, 0.68] if (is_hero and reach_r > 2.75) else [0.48]
					var cb_src := ci_r * 18
					var src_ctr := Vector3.ZERO
					for kv in 18:
						src_ctr += V_work[cb_src + kv]
					src_ctr /= 18.0
					for frac_v: Variant in fracs:
						var frac := float(frac_v)
						var want_p := bole_y.lerp(anc_r, frac)
						var best_wp := want_p
						var best_wd2 := 1.15
						for wpt in wood_pts:
							var wd2 := want_p.distance_squared_to(wpt)
							if wd2 < best_wd2:
								best_wd2 = wd2
								best_wp = wpt
						if best_wd2 >= 1.15:
							continue
						var yaw_r := 1.15 + frac * 2.1 + float(ci_r % 5) * 0.43
						var rot_b := Basis(Vector3.UP, yaw_r)
						var sc_in := lerpf(0.68, 0.84, frac)
						var dst_ctr := best_wp + Vector3(0.0, 0.08, 0.0)
						for kv2 in 18:
							V_work.append(dst_ctr + (rot_b * (V_work[cb_src + kv2] - src_ctr)) * sc_in)
							N0.append((rot_b * N0[cb_src + kv2]).normalized())
							UV_base.append(UV_base[cb_src + kv2])
							if has_col:
								C0.append(C0[cb_src + kv2])
						clump_anchor.append(best_wp)
						grew_clumps = true
				if grew_clumps:
					has_col = C0.size() == V_work.size()
			var nq := int(V_work.size() / 6)
			if not is_hero:
				# Mid tier (>200 m): 1 crisp single-sprig cell per quad + 3D saddle camber + UV2 sway pin
				var UV_mid := UV_base.duplicate()
				var UV2_mid := PackedVector2Array()
				UV2_mid.resize(V_work.size())
				for q in nq:
					var qb := q * 6
					var anchor_w := clump_anchor[int(q / 3)]
					var p00_m := V_work[qb]
					var p10_m := V_work[qb + 1]
					var p11_m := V_work[qb + 2]
					var p01_m := V_work[qb + 5]
					var ex_m := 0.25 * ((p10_m - p00_m) + (p11_m - p01_m))
					var ey_m := 0.25 * ((p01_m - p00_m) + (p11_m - p10_m))
					var q_rad_m := maxf(0.35, maxf(ex_m.length(), ey_m.length()))
					var qn_m := ex_m.cross(ey_m)
					qn_m = qn_m.normalized() if qn_m.length_squared() > 1e-6 else N0[qb]
					var cam_m := qn_m * (0.11 * q_rad_m)
					V_work[qb] = p00_m - cam_m
					V_work[qb + 1] = p10_m + cam_m
					V_work[qb + 2] = p11_m - cam_m
					V_work[qb + 3] = p00_m - cam_m
					V_work[qb + 4] = p11_m - cam_m
					V_work[qb + 5] = p01_m + cam_m
					var hq := KRand.cell(seed_base + 9137, q, nq)
					var rc_m: Rect2 = cells[int(KRand.unit(hq) * cells.size()) % cells.size()]
					var rot_q := (int(KRand.unit(KRand.mix32(hq + 1)) * 4.0) & 3) if isotropic else 0
					var flip_u := KRand.unit(KRand.mix32(hq + 2)) < 0.5
					var c_uvs := [Vector2(0.0, 0.0), Vector2(1.0, 0.0), Vector2(1.0, 1.0), Vector2(0.0, 1.0)]
					var map_idx := [0, 1, 2, 0, 2, 3]
					for k in 6:
						var ci_uv := (int(map_idx[k]) + rot_q) & 3
						var lu: Vector2 = c_uvs[ci_uv]
						if flip_u:
							lu.x = 1.0 - lu.x
						if stem_at_top:
							lu.y = 1.0 - lu.y
						UV_mid[qb + k] = rc_m.position + lu * rc_m.size
						var dw_m := V_work[qb + k].distance_to(anchor_w)
						UV2_mid[qb + k] = Vector2(clampf(0.05 + 0.72 * smoothstep(0.08, 1.8 * q_rad_m, dw_m), 0.05, 0.78), float(q) * 0.41)
				arr[Mesh.ARRAY_VERTEX] = V_work
				arr[Mesh.ARRAY_NORMAL] = N0
				if has_col:
					arr[Mesh.ARRAY_COLOR] = C0
				if grew_clumps:
					arr[Mesh.ARRAY_INDEX] = null
					arr[Mesh.ARRAY_TANGENT] = null
				arr[Mesh.ARRAY_TEX_UV] = UV_mid
				arr[Mesh.ARRAY_TEX_UV2] = UV2_mid
				var out_m := ArrayMesh.new()
				out_m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {} if grew_clumps else _surface_lods(mesh, 0))
				if not grew_clumps and mesh.shadow_mesh != null and out_m.get_surface_count() > 0:
					out_m.shadow_mesh = mesh.shadow_mesh
				pt["mesh"] = out_m
				pt["crown_sheet"] = true
				pt["uv2_anchored"] = true
				meshes_built += 1
			else:
				# Hero tier (<=90 m): splay 2x2 sub-cards across a 3D spherical dome (~28 deg out-of-plane) with outward
				# stem-to-tip orientation, 3D saddle camber, and UV2.x wood-anchoring across ALL clump species!
				var out_v := PackedVector3Array()
				var out_n := PackedVector3Array()
				var out_uv := PackedVector2Array()
				var out_uv2 := PackedVector2Array()
				var out_c := PackedColorArray()
				var out_idx := PackedInt32Array()
				var sub_offs := [Vector2(-0.35, -0.35), Vector2(0.35, -0.35), Vector2(-0.35, 0.35), Vector2(0.35, 0.35)]
				for q in nq:
					var qb := q * 6
					var anchor_h := clump_anchor[int(q / 3)]
					var p00 := V_work[qb]
					var p10 := V_work[qb + 1]
					var p11 := V_work[qb + 2]
					var p01 := V_work[qb + 5]
					var qc := 0.25 * (p00 + p10 + p11 + p01)
					var ex := 0.25 * ((p10 - p00) + (p11 - p01))
					var ey := 0.25 * ((p01 - p00) + (p11 - p10))
					var ex_len := ex.length()
					var ey_len := ey.length()
					var q_rad := maxf(0.25, maxf(ex_len, ey_len))
					var qn := N0[qb]
					var qn_face := ex.cross(ey)
					qn_face = qn_face.normalized() if qn_face.length_squared() > 1e-6 else qn
					var qcol := C0[qb] if has_col else Color.WHITE
					var hq := KRand.cell(seed_base + 9137, q, nq)
					if q_rad < 0.85 or stem_at_top:
						var rc_s: Rect2 = cells[int(KRand.unit(hq) * cells.size()) % cells.size()]
						var cam_s := qn_face * (0.12 * q_rad)
						var bv0 := out_v.size()
						var qv4 := [p00 - cam_s, p10 + cam_s, p11 - cam_s, p01 + cam_s]
						out_v.append_array(qv4)
						out_n.append_array([qn_face, qn_face, qn_face, qn_face])
						if stem_at_top and (p11.y + p01.y) < (p00.y + p10.y):
							out_uv.append_array([rc_s.position, Vector2(rc_s.end.x, rc_s.position.y), rc_s.end, Vector2(rc_s.position.x, rc_s.end.y)])
						elif stem_at_top:
							out_uv.append_array([Vector2(rc_s.position.x, rc_s.end.y), rc_s.end, Vector2(rc_s.end.x, rc_s.position.y), rc_s.position])
						else:
							out_uv.append_array([Vector2(rc_s.position.x, rc_s.end.y), rc_s.end, Vector2(rc_s.end.x, rc_s.position.y), rc_s.position])
						for pv_s: Vector3 in qv4:
							var dw_s := pv_s.distance_to(anchor_h)
							out_uv2.append(Vector2(clampf(0.04 + 0.74 * smoothstep(0.06, 1.8 * q_rad, dw_s), 0.04, 0.80), float(q) * 0.41))
						if has_col:
							out_c.append_array([C0[qb], C0[qb + 1], C0[qb + 2], C0[qb + 5]])
						out_idx.append_array([bv0, bv0 + 1, bv0 + 2, bv0, bv0 + 2, bv0 + 3])
					else:
						var ex_u := ex / maxf(ex_len, 1e-4)
						var ey_u := ey / maxf(ey_len, 1e-4)
						var flip_dome := 1.0 if KRand.unit(KRand.mix32(hq + 91)) < 0.5 else -1.0
						for si in 4:
							var hs := KRand.mix32(hq + si * 17 + 3)
							var off2: Vector2 = sub_offs[si]
							var jx := (KRand.unit(hs) - 0.5) * 0.20
							var jy := (KRand.unit(KRand.mix32(hs + 1)) - 0.5) * 0.20
							var jz := (KRand.unit(KRand.mix32(hs + 6)) - 0.5) * 0.14 * q_rad
							var sc_sub := lerpf(0.58, 0.68, KRand.unit(KRand.mix32(hs + 2)))
							var splay := (ex_u * (off2.x + jx) + ey_u * (off2.y + jy)) * (0.74 * flip_dome)
							var n_sub := (qn_face + splay).normalized()
							var dome_bow := (0.20 - 0.16 * off2.length_squared()) * q_rad * flip_dome + jz
							var sctr := qc + ex * (off2.x + jx) + ey * (off2.y + jy) + qn_face * dome_bow
							var sx: Vector3
							var sy: Vector3
							if isotropic:
								var ang := KRand.unit(KRand.mix32(hs + 3)) * TAU
								var u_sub := (ex_u - n_sub * n_sub.dot(ex_u))
								u_sub = u_sub.normalized() if u_sub.length_squared() > 1e-6 else _ortho_fallback(n_sub)
								var v_sub := n_sub.cross(u_sub).normalized()
								sx = (u_sub * cos(ang) + v_sub * sin(ang)) * (ex_len * sc_sub)
								sy = (-u_sub * sin(ang) + v_sub * cos(ang)) * (ey_len * sc_sub)
							else:
								# Radiate sprig tips (+sy -> rc.position.y) outward away from the branch anchor (`anchor_h`)!
								var out_v3 := sctr - anchor_h
								var out_proj := out_v3 - n_sub * n_sub.dot(out_v3)
								var v_out := out_proj.normalized() if out_proj.length_squared() > 1e-5 else _ortho_fallback(n_sub)
								var u_out := v_out.cross(n_sub).normalized()
								var j_ang := (KRand.unit(KRand.mix32(hs + 3)) - 0.5) * 0.72
								var cj := cos(j_ang)
								var sj := sin(j_ang)
								sx = (u_out * cj + v_out * sj) * (ex_len * sc_sub)
								sy = (-u_out * sj + v_out * cj) * (ey_len * sc_sub)
							var camber := n_sub * (0.12 * q_rad * sc_sub)
							var rc_h: Rect2 = cells[int(KRand.unit(KRand.mix32(hs + 4)) * cells.size()) % cells.size()]
							var flip_uh := KRand.unit(KRand.mix32(hs + 7)) < 0.5
							var u_l := rc_h.end.x if flip_uh else rc_h.position.x
							var u_r := rc_h.position.x if flip_uh else rc_h.end.x
							var bv := out_v.size()
							var sv4 := [sctr - sx - sy - camber, sctr + sx - sy + camber, sctr + sx + sy - camber, sctr - sx + sy + camber]
							out_v.append_array(sv4)
							out_n.append_array([n_sub, n_sub, n_sub, n_sub])
							# With flip_v=false: stem at bottom (rc_h.end.y) sits inward (-sy), outer leaf/needle tips (rc_h.position.y) fan outward (+sy)
							out_uv.append_array([
								Vector2(u_l, rc_h.end.y),
								Vector2(u_r, rc_h.end.y),
								Vector2(u_r, rc_h.position.y),
								Vector2(u_l, rc_h.position.y),
							])
							for pv_h: Vector3 in sv4:
								var dw_h := pv_h.distance_to(anchor_h)
								out_uv2.append(Vector2(clampf(0.04 + 0.76 * smoothstep(0.06, maxf(0.75, 1.85 * q_rad), dw_h), 0.04, 0.82), float(q * 4 + si) * 0.37))
							if has_col:
								var c_var := lerpf(0.93, 1.07, KRand.unit(KRand.mix32(hs + 5)))
								var qc_s := Color(qcol.r * c_var, qcol.g * c_var, qcol.b * c_var, qcol.a)
								out_c.append_array([qc_s, qc_s, qc_s, qc_s])
							if (sv4[2] - sv4[0]).cross(sv4[1] - sv4[0]).dot(n_sub) >= 0.0:
								out_idx.append_array([bv, bv + 1, bv + 2, bv, bv + 2, bv + 3])
							else:
								out_idx.append_array([bv, bv + 2, bv + 1, bv, bv + 3, bv + 2])
				var h_arr := []
				h_arr.resize(Mesh.ARRAY_MAX)
				h_arr[Mesh.ARRAY_VERTEX] = out_v
				h_arr[Mesh.ARRAY_NORMAL] = out_n
				h_arr[Mesh.ARRAY_TEX_UV] = out_uv
				h_arr[Mesh.ARRAY_TEX_UV2] = out_uv2
				if has_col:
					h_arr[Mesh.ARRAY_COLOR] = out_c
				h_arr[Mesh.ARRAY_INDEX] = out_idx
				var out_h := ArrayMesh.new()
				out_h.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, h_arr)
				pt["mesh"] = out_h
				pt["crown_sheet"] = true
				pt["uv2_anchored"] = true
				meshes_built += 1

		for wp_idx_v: Variant in twigs_by_part.keys():
			var wp_idx := int(wp_idx_v)
			var tlist_p: Array = twigs_by_part[wp_idx]
			var pt_wood: Dictionary = proto_parts[wp_idx]
			var wm_orig := pt_wood.get("mesh") as ArrayMesh
			pt_wood["mesh"] = _append_twigs_to_wood_mesh(wm_orig, tlist_p, 5)
			twigs_total += tlist_p.size()

	crown_stats = {"seated": seated_total, "twigs": twigs_total, "meshes": meshes_built, "rods": rods_rounded, "ms": Time.get_ticks_msec() - t0}


static func _ortho_fallback(n: Vector3) -> Vector3:
	var ref := Vector3.RIGHT if absf(n.x) < 0.82 else Vector3.BACK
	return (ref - n * n.dot(ref)).normalized()


const BARK_PBR := {
	"bark0": ["xa:bark0.albedo.webp", "bark.whorled/normal.jpg", "bark.whorled/roughness.png", Vector3.ONE, 1.05, 0.22],
	"bark1": ["xa:bark1.albedo.webp", "wood.petrified/normal.jpg", "wood.petrified/roughness.png", Vector3.ONE, 1.0, 0.12],
	"bark2": ["xa:bark2.albedo.webp", "bark.bark015/normal.jpg", "bark.bark015/roughness.png", Vector3.ONE, 1.1, 0.22],
	"bark3": ["xa:bark3.albedo.webp", "bark.juniper/normal.jpg", "bark.juniper/roughness.png", Vector3.ONE, 1.25, 0.18],
	"bark4_rib": ["lib:bark.frill.ribbed/albedo.jpg", "bark.frill.ribbed/normal.jpg", "bark.frill.ribbed/roughness.png", Vector3(1.47, 1.29, 1.44), 1.1, 0.16],
	"bark4_ring": ["lib:bark.banded.ring/albedo.jpg", "bark.banded.ring/normal.jpg", "bark.banded.ring/roughness.png", Vector3(0.644, 0.762, 1.044), 1.05, 0.16],
	"bark5": ["xa:bark5.albedo.webp", "bark.smooth/normal.jpg", "bark.smooth/roughness.png", Vector3.ONE, 0.95, 0.18],
	"bark6": ["xa:bark6.albedo.webp", "skin.cactus/normal.jpg", "skin.cactus/roughness.png", Vector3.ONE, 1.0, 0.18],
	"rock": ["xa:rock.albedo.webp", "rock.limestone.karst/normal.jpg", "rock.limestone.karst/roughness.png", Vector3.ONE, 1.15, 0.20],
	"cushion": ["grey:foliage.tea.clipped/albedo.jpg", "foliage.tea.clipped/normal.jpg", "foliage.tea.clipped/roughness.png", Vector3(1.82, 1.82, 1.82), 1.15, 0.12],
	"cypress_col": ["keep:", "foliage.tea.clipped/normal.jpg", "foliage.tea.clipped/roughness.png", Vector3.ONE, 1.32, 0.24],
}

const CARD_LIB := {
	"lotus": ["lotus.albedo.webp", Rect2(0.021, 0.361, 0.314, 0.273), true, 0.0],
	# the whole flower with a clear margin (2026-12-14: the old cell, 0.037, 0.305, 0.440, 0.340, cut its right and lower edges
	# straight and was 77% opaque white, so the owner saw square cards in the meadow, 2.webp)
	"bloom": ["bloom.albedo.webp", Rect2(0.016, 0.282, 0.505, 0.398), true, 0.0],
	"orchid": ["orchid.albedo.webp", Rect2(0.352, 0.316, 0.296, 0.332), true, 0.0],
	"star": ["star.albedo.webp", Rect2(0.342, 0.318, 0.314, 0.365), true, 0.0],
	"anemone": ["anemone.albedo.webp", Rect2(0.340, 0.025, 0.320, 0.308), true, 0.0],
	"banana": ["banana.albedo.webp", Rect2(0.338, 0.324, 0.328, 0.326), false, 0.0],
	"fan": ["fan.albedo.webp", Rect2(0.344, 0.340, 0.312, 0.316), false, 0.0],
	"raceme": ["raceme.albedo.webp", Rect2(0.352, 0.670, 0.301, 0.303), true, 0.0],
	"blossom": ["blossom.albedo.webp", Rect2(0.346, 0.016, 0.308, 0.304), true, 0.0],
	"feather": ["feather.albedo.webp", Rect2(0.346, 0.346, 0.308, 0.308), false, 0.0],
	"leaflet": ["leaflet.albedo.webp", Rect2(0.346, 0.346, 0.308, 0.308), false, 0.0],
	"ginkgo": ["ginkgo.albedo.webp", Rect2(0.348, 0.346, 0.304, 0.308), false, 0.0],
	"needle": ["needle.albedo.webp", Rect2(0.016, 0.016, 0.304, 0.304), false, 0.0],
	"broad_oak": ["lib:card.shelfoak/albedo.png", Rect2(0.350, 0.354, 0.301, 0.279), false, 2.85],
	"broad_beech": ["lib:card.beech.southern/albedo.png", Rect2(0.354, 0.343, 0.292, 0.308), false, 2.30],
	"olive": ["olive.albedo.webp", Rect2(0.037, 0.010, 0.926, 0.943), false, 0.0],
	"palm_frond": ["frond.albedo.webp", Rect2(0.060, 0.030, 0.880, 0.950), false, 0.0],
	"bigfrond": ["frond.albedo.webp", Rect2(0.060, 0.030, 0.880, 0.950), false, 0.0],
	"beard": ["beard.albedo.webp", Rect2(0.375, 0.348, 0.250, 0.309), false, 0.0],
	"willow": ["willow.albedo.webp", Rect2(0.408, 0.336, 0.184, 0.330), false, 0.0],
	"hang": ["hang.albedo.webp", Rect2(0.184, 0.016, 0.631, 0.936), false, 0.0],
	"moss": ["moss.albedo.webp", Rect2(0.024, 0.042, 0.952, 0.912), false, 0.0],
	"grass": ["grass.albedo.webp", Rect2(0.332, 0.332, 0.316, 0.332), false, 0.0],
	"plume": ["reed.albedo.webp", Rect2(0.666, 0.031, 0.314, 0.299), false, 0.0],
	"reed": ["reed.albedo.webp", Rect2(0.666, 0.332, 0.307, 0.320), false, 0.0],
	"sword_grass": ["reed.albedo.webp", Rect2(0.332, 0.666, 0.332, 0.307), false, 0.0],
	"frond": ["frond.albedo.webp", Rect2(0.089, 0.046, 0.822, 0.949), false, 0.0],
}


static func _is_lfs_or_missing(path: String) -> bool:
	if not FileAccess.file_exists(path):
		return true
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return true
	var len_b := f.get_length()
	f.close()
	return len_b < 256
static func _is_lfs_pointer_or_missing(path: String) -> bool:
	if not FileAccess.file_exists(path):
		return true
	var fa := FileAccess.open(path, FileAccess.READ)
	if fa == null:
		return true
	var sz := fa.get_length()
	fa.close()
	return sz < 256


static func _cook_tex(path: String, role: String, cache: Dictionary) -> Texture2D:
	var key := path + "|" + role
	if cache.has(key):
		return cache[key]
	if _is_lfs_or_missing(path):
		cache[key] = null
		return null
	var t := KratorCook.texture_file(path, role)
	cache[key] = t
	return t


static func _cook_grey_tex(path: String, cache: Dictionary) -> Texture2D:
	var key := path + "|grey_albedo"
	if cache.has(key):
		return cache[key]
	if _is_lfs_or_missing(path):
		cache[key] = null
		return null
	KratorCook.note_read(path)
	var img := Image.load_from_file(path)
	if img == null or img.is_empty():
		cache[key] = null
		return null
	img.convert(Image.FORMAT_L8)
	img.convert(Image.FORMAT_RGB8)
	img.generate_mipmaps()
	var t := ImageTexture.create_from_image(img)
	cache[key] = t
	return t


static func _discover_slots(p_protos: Dictionary) -> Dictionary:
	var bark_of := {}
	var card_of := {}
	for pkey: String in p_protos.keys():
		var sp_idx := int(pkey.get_slice("|", 1)) if pkey.begins_with("0|") else -1
		if sp_idx >= 38:
			continue
		for pt_v: Variant in (p_protos[pkey]["parts"] as Array):
			var pt: Dictionary = pt_v
			if pt.has("ori_mat"):
				continue
			var sm := pt.get("material") as ShaderMaterial
			if sm == null:
				continue
			if sm.shader == KratorBiome.BARK and (sm.get_shader_parameter("has_tex") == true) and not bark_of.has(sm):
				var atex := sm.get_shader_parameter("albedo_tex") as Texture2D
				if atex != null and atex.get_width() < atex.get_height():
					if sp_idx in [1, 3, 4, 5, 9, 18, 19, 29, 31, 33, 34]:
						bark_of[sm] = "bark0"
					elif sp_idx in [6, 32]:
						bark_of[sm] = "bark1"
					elif sp_idx in [8, 10]:
						bark_of[sm] = "bark2"
					elif sp_idx in [0, 11, 12, 30, 37]:
						bark_of[sm] = "bark3"
					elif sp_idx == 20:
						bark_of[sm] = "bark4_ring"
					elif sp_idx in [2, 26, 28]:
						bark_of[sm] = "bark4_rib"
					elif sp_idx in [7, 16, 17]:
						bark_of[sm] = "bark5"
				elif sp_idx == 31 and atex != null and atex.get_width() == atex.get_height():
					bark_of[sm] = "cypress_col"
			elif KratorKmat.is_lib(sm.shader) and bool(sm.get_shader_parameter("has_albedo")) and not bark_of.has(sm):
				if sp_idx == 4 or pkey.begins_with("ug|xa_box"):
					bark_of[sm] = "std:cushion"
				elif sp_idx == 24:
					bark_of[sm] = "std:bark0"
				elif sp_idx in [22, 23, 25, 36]:
					bark_of[sm] = "std:bark3"
				elif sp_idx in [14, 15]:
					bark_of[sm] = "std:bark6"
				elif pkey.begins_with("ug|xa_boulder"):
					bark_of[sm] = "std:rock"
			elif KratorKmat.is_lib(sm.shader) and not bool(sm.get_shader_parameter("has_albedo")) and not bark_of.has(sm):
				if sp_idx == 0:
					bark_of[sm] = "rodbark:bark3"
				elif sp_idx == 33:
					bark_of[sm] = "rodbark:bark0"
			elif sm.shader == KratorBiome.FOLIAGE and (sm.get_shader_parameter("has_tex") == true) and not card_of.has(sm):
				var at := float(sm.get_shader_parameter("alpha_test"))
				var swa := float(sm.get_shader_parameter("sway_a"))
				var atex_c := sm.get_shader_parameter("albedo_tex") as Texture2D
				var cw := atex_c.get_width() if atex_c != null else 0
				if sp_idx == 2 and absf(at - 0.40) < 0.004:
					card_of[sm] = "lotus"
				elif sp_idx in [2, 34] and not (sm.get_shader_parameter("use_an") == true) and absf(at - 0.42) < 0.004 and cw == 512:
					card_of[sm] = "hang"
				elif sp_idx == 32 and absf(at - 0.40) < 0.004:
					card_of[sm] = "bloom"
				elif sp_idx == 26 and absf(at - 0.40) < 0.004:
					card_of[sm] = "star"
				elif sp_idx == 29 and absf(at - 0.40) < 0.004:
					card_of[sm] = "orchid"
				elif sp_idx == 30 and absf(at - 0.30) < 0.004:
					card_of[sm] = "anemone"
				elif sp_idx in [20, 21] and absf(at - 0.45) < 0.004:
					card_of[sm] = "banana"
				elif sp_idx == 25 and absf(at - 0.45) < 0.004:
					card_of[sm] = "fan"
				elif sp_idx == 9 and absf(at - 0.38) < 0.004:
					card_of[sm] = "raceme"
				elif sp_idx == 0 and absf(at - 0.42) < 0.004 and cw == 512:
					card_of[sm] = "feather"
				elif sp_idx == 1 and absf(at - 0.42) < 0.004 and cw == 512:
					card_of[sm] = "ginkgo"
				elif sp_idx in [3, 22, 31] and absf(at - 0.42) < 0.004 and cw == 512:
					card_of[sm] = "needle"
				elif sp_idx in [18, 34] and absf(at - 0.42) < 0.004 and cw == 512:
					card_of[sm] = "blossom"
				elif sp_idx in [27, 29] and absf(at - 0.42) < 0.004 and cw == 512:
					card_of[sm] = "leaflet"
				elif sp_idx in [4, 6, 7, 8, 9, 10, 11, 12, 13, 24, 32, 37] and absf(at - 0.42) < 0.004 and cw == 512:
					card_of[sm] = "broad_oak"
				elif sp_idx == 5 and absf(at - 0.42) < 0.004 and cw == 512:
					card_of[sm] = "olive"
				elif sp_idx == 19 and absf(at - 0.35) < 0.004 and cw == 256:
					card_of[sm] = "willow"
				elif sp_idx in [29, 37] and absf(at - 0.35) < 0.004 and cw == 256:
					card_of[sm] = "beard"
				elif sp_idx in [23, 36] and absf(at - 0.42) < 0.02:
					card_of[sm] = "palm_frond"
				elif pkey.begins_with("ug|xa_"):
					if absf(at - 0.30) < 0.004:
						card_of[sm] = "moss"
					elif pkey.begins_with("ug|xa_fern") and absf(at - 0.42) < 0.004:
						card_of[sm] = "frond"
					elif absf(at - 0.40) < 0.004 and absf(swa - 0.12) < 0.004:
						card_of[sm] = "grass"
					elif absf(at - 0.40) < 0.004 and absf(swa - 0.11) < 0.004:
						card_of[sm] = "reed"
	return {"bark": bark_of, "card": card_of}


## Each step can be left out for a before/after pair: KRATOR_XA_SKIP=<step>[,<step>] (vcol, crown, petal, bark, libtex, libleaf, trumpet, palm, cypress, dream, oriental)
func _dress_lib() -> void:
	var skip := OS.get_environment("KRATOR_XA_SKIP").split(",", false)
	var want := OS.get_environment("KRATOR_XA_WANT").split(",", false)   # steps off by default (glow: CROWN_GLOW read muddy)
	var dream_val := 0.0 if skip.has("dream") else 1.0
	var repo := ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	var xa_tex := repo + "/biomes/xanadu/tex/"
	var lib_dir := repo + "/core/materials/library/"
	var tex_cache := {}
	var ori_bound := XaOrientalFlora.dress_materials(protos, repo, tex_cache, dream_val)
	if not opal_stats.is_empty():
		opal_stats["dressed"] = XaOpal.OvOpalFlora.dress_materials(protos, repo, tex_cache, dream_val)
	if not gh_stats.is_empty():
		gh_stats["dressed"] = XaGH.dress(protos, repo, tex_cache, dream_val)
	var slots := _discover_slots(protos)
	var bark_of: Dictionary = slots["bark"]
	var card_of: Dictionary = slots["card"]
	var dressed_mat := {}           # (orig_sm, variant_tag) -> dressed ShaderMaterial
	var crown_bark_cache := {}      # (bark_sm, q_foot, q_mid) -> ShaderMaterial with crown_ao
	var n := 0
	var nv := 0
	var np := 0
	var nb := 0
	var nc := 0
	var lin_seen := {}
	for pkey: String in protos.keys():
		var is_ug := pkey.begins_with("ug|")
		var sp_idx := int(pkey.get_slice("|", 1)) if pkey.begins_with("0|") else -1
		if sp_idx >= 38:
			continue
		var crown_bb := AABB()
		var has_crown_bb := false
		for pt_v: Variant in (protos[pkey]["parts"] as Array):
			var pt: Dictionary = pt_v
			if bool(pt.get("oriental_dressed", false)) or bool(pt.get("opal_dressed", false)) or bool(pt.get("gh_dressed", false)):
				continue
			var orig_sm := pt.get("material") as ShaderMaterial
			var mesh := pt.get("mesh") as Mesh
			if orig_sm == null:
				continue
			var is_palm3d := bool(pt.get("palm_3d_crown", false))
			var is_fan3d := bool(pt.get("fan_sheet", false))
			var is_uv2_anch := bool(pt.get("uv2_anchored", false))
			var sheet_baked := bool(pt.get("trumpet_lotus_sheet", false)) or bool(pt.get("ribbon_sheet", false)) or bool(pt.get("broad_sheet", false)) or bool(pt.get("crown_sheet", false)) or is_palm3d or is_fan3d
			var use_beech: bool = str(card_of.get(orig_sm, "")) == "broad_oak" and (sp_idx in [4, 7, 8, 9, 10, 12, 13, 24])
			var vtag := ("ug" if is_ug else "tr") + ("|sheet" if sheet_baked else "") + ("|beech" if use_beech else "") + ("|palm3d" if is_palm3d else "") + ("|fan3d" if is_fan3d else "") + ("|uv2w" if is_uv2_anch else "") + ("|trumpet" if (sp_idx == 2 and orig_sm.shader == KratorBiome.BARK) else "")
			var mkey := "%d|%s" % [orig_sm.get_instance_id(), vtag]
			var sm: ShaderMaterial
			if dressed_mat.has(mkey):
				sm = dressed_mat[mkey]
			else:
				sm = orig_sm.duplicate() as ShaderMaterial
				if sm.shader == KratorBiome.FOLIAGE or sm.shader == KratorBiome.BARK:
					sm.set_shader_parameter("dream_k", dream_val)
				if sm.shader == KratorBiome.FOLIAGE:
					# the distance terms (foliage.gdshader fol_dist_k, from Sierra Water, 2026-12-22): a mip bias by distance and a
					# far crown's shaded interior. --no-fol-dist: off
					if not OS.get_cmdline_user_args().has("--no-fol-dist"):
						sm.set_shader_parameter("fol_dist_k", 1.0)
					if is_uv2_anch:
						sm.set_shader_parameter("uv2_sway_weight", true)
					if is_palm3d:
						sm.set_shader_parameter("alpha_test", 0.30)
						sm.set_shader_parameter("back_light", 0.46)
						sm.set_shader_parameter("edge_fade_k", 0.0)
					elif is_fan3d or sp_idx in [16, 20, 21]:
						sm.set_shader_parameter("alpha_test", 0.34)
						sm.set_shader_parameter("edge_fade_k", 0.0)
				# 1. Linear vertex colours on foliage and bark, the ground clusters (ug|) too: their stored bytes are the kit's
				# colours made linear like the trees' (the moss 0x5a6e2c reads (0.11, 0.26, 0.06)); decoded again the moss and
				# ferns drew near black, the black sheets on every slope before 2026-12-22
				if not skip.has("vcol") and (sm.shader == KratorBiome.FOLIAGE or sm.shader == KratorBiome.BARK) and bool(sm.get_shader_parameter("srgb_vcol")):
					sm.set_shader_parameter("srgb_vcol", false)
					if not lin_seen.has(orig_sm):
						lin_seen[orig_sm] = true
						nv += 1
				# 2. Real 1K PBR bark, cushion & rock albedo, normal and roughness maps from biomes/xanadu/tex + core/materials/library
				if not skip.has("bark") and bark_of.has(orig_sm):
					var bslot := str(bark_of[orig_sm])
					var is_std := bslot.begins_with("std:")
					var is_rodbark := bslot.begins_with("rodbark:")
					var bkey := bslot.trim_prefix("std:").trim_prefix("rodbark:")
					var spec: Array = BARK_PBR[bkey]
					var asrc := str(spec[0])
					var atex: Texture2D = null
					if asrc == "keep:":
						atex = null
					elif asrc.begins_with("grey:"):
						atex = _cook_grey_tex(lib_dir + asrc.trim_prefix("grey:"), tex_cache)
					elif asrc.begins_with("xa:"):
						atex = _cook_tex(xa_tex + asrc.trim_prefix("xa:"), "albedo", tex_cache)
					else:
						atex = _cook_tex(lib_dir + asrc.trim_prefix("lib:"), "albedo", tex_cache)
					var ntex := _cook_tex(lib_dir + str(spec[1]), "normal", tex_cache)
					var rtex := _cook_tex(lib_dir + str(spec[2]), "data", tex_cache)
					if not skip.has("libtex") and atex != null:
						if bkey == "cushion" or is_rodbark:
							sm = ShaderMaterial.new()
							sm.shader = KratorBiome.BARK
							sm.set_shader_parameter("srgb_vcol", false)
							sm.set_shader_parameter("dream_k", dream_val)
							sm.set_shader_parameter("has_tex", true)
							sm.set_shader_parameter("albedo_tex", atex)
							if is_rodbark:
								# Calibrate untextured rod vertex colour (e.g. 0|0|* (0.309, 0.080, 0.028)) to match the furrowed bark trunk!
								sm.set_shader_parameter("colour", Vector3(1.45, 3.60, 2.50) if sp_idx == 0 else Vector3(1.35, 5.40, 5.20))
								sm.set_shader_parameter("uv_repeat", Vector2(1.0, 1.0))
							else:
								sm.set_shader_parameter("colour", Vector3(2.35, 2.35, 2.35))
								sm.set_shader_parameter("uv_repeat", Vector2(4.5, 4.5))
							if ntex != null:
								sm.set_shader_parameter("normal_tex", ntex)
								sm.set_shader_parameter("has_normal", true)
								sm.set_shader_parameter("normal_scale", float(spec[4]))
							if rtex != null:
								sm.set_shader_parameter("rough_tex", rtex)
								sm.set_shader_parameter("has_rough", true)
								sm.set_shader_parameter("rough_lift", float(spec[5]))
						else:
							sm.set_shader_parameter("albedo_tex", atex)
							var c_mul: Vector3 = spec[3]
							if c_mul != Vector3.ONE:
								sm.set_shader_parameter("colour", c_mul)
							if ntex != null:
								sm.set_shader_parameter("normal_tex", ntex)
								sm.set_shader_parameter("has_normal", true)
								sm.set_shader_parameter("normal_scale", float(spec[4]))
							if rtex != null:
								sm.set_shader_parameter("rough_tex", rtex)
								sm.set_shader_parameter("has_rough", true)
								if not is_std:
									sm.set_shader_parameter("rough_lift", float(spec[5]))
						nb += 1
				if sp_idx == 2 and sm.shader == KratorBiome.BARK and int(sm.get_shader_parameter("mode")) == 1 and not skip.has("trumpet"):
					sm.set_shader_parameter("leaf_cup_k", 1.0)
				# 3. Botanical flower & leaf library packs (restoring the packs openworld/xanadu-oidong-highrift's xapack overwrite dropped)
				if not skip.has("libtex") and card_of.has(orig_sm):
					var cslot := "broad_beech" if use_beech else str(card_of[orig_sm])
					var cspec: Array = CARD_LIB[cslot]
					var is_flower_card := bool(cspec[2])
					if is_flower_card or not skip.has("libleaf"):
						var cfile := str(cspec[0])
						var cpath := (lib_dir + cfile.trim_prefix("lib:")) if cfile.begins_with("lib:") else (xa_tex + cfile)
						var ctex := _cook_tex(cpath, "albedo", tex_cache)
						var fallback_rc := Rect2(0.0, 0.0, 1.0, 1.0)
						var fallback_desat := 0.0
						if ctex == null and cslot in ["palm_frond", "bigfrond"]:
							ctex = _cook_tex(lib_dir + "card.fern.green/albedo.png", "albedo", tex_cache)
							fallback_rc = Rect2(0.035, 0.362, 0.297, 0.293)
							fallback_desat = 2.35
						if ctex != null:
							sm.set_shader_parameter("albedo_tex", ctex)
							sm.set_shader_parameter("flip_v", false)
							var rc: Rect2
							if fallback_desat > 0.0:
								rc = fallback_rc
							elif sheet_baked:
								rc = Rect2(0.0, 0.0, 1.0, 1.0)
							else:
								rc = cspec[1] as Rect2
							sm.set_shader_parameter("uv_offset", rc.position)
							sm.set_shader_parameter("uv_repeat", rc.size)
							var d_gain := fallback_desat if fallback_desat > 0.0 else float(cspec[3])
							if d_gain > 0.0:
								sm.set_shader_parameter("desat_gain", d_gain)
							if is_flower_card and not skip.has("petal"):
								sm.set_shader_parameter("petal_irid", Vector4(0.96, 0.78, 0.88, 0.42) if cslot == "lotus" else Vector4(0.96, 0.86, 0.98, 0.48))
							nc += 1
				dressed_mat[mkey] = sm
			pt["material"] = sm
			if skip.has("crown"):
				continue
			if mesh == null or sm.shader != KratorBiome.FOLIAGE or bool(sm.get_shader_parameter("use_an")):
				continue
			# Untextured vertex-coloured 3D blooms/fruits (such as the lotus trumpet's inner G.cup blooms) are not leaf crowns
			if not bool(sm.get_shader_parameter("has_tex")):
				if sp_idx == 2 and not skip.has("petal"):
					var mp_u := sm.duplicate() as ShaderMaterial
					mp_u.set_shader_parameter("back_light", 0.52)
					mp_u.set_shader_parameter("petal_irid", Vector4(1.0, 0.88, 0.84, 0.36))
					pt["material"] = mp_u
					np += 1
				continue
			var bb := mesh.get_aabb()
			# a crown, not a ground card or a sprig: taller than a man and wider than a bush
			if bb.size.y < 2.2 or maxf(bb.size.x, bb.size.z) < 2.5:
				continue
			var at_cur := float(sm.get_shader_parameter("alpha_test"))
			var cslot_cur := str(card_of.get(orig_sm, ""))
			if absf(at_cur - 0.4) < 0.004 or cslot_cur in ["raceme", "anemone", "blossom"]:
				if not skip.has("petal"):
					var mp := sm.duplicate() as ShaderMaterial
					mp.set_shader_parameter("back_light", 0.50 if cslot_cur == "lotus" else PETAL_GLOW)
					var pi_v: Variant = mp.get_shader_parameter("petal_irid")
					if not (pi_v is Vector4) or (pi_v as Vector4).w <= 0.0:
						mp.set_shader_parameter("petal_irid", Vector4(0.96, 0.86, 0.98, 0.45))
					pt["material"] = mp
					np += 1
				continue
			if sp_idx == 2:
				continue
			crown_bb = bb if not has_crown_bb else crown_bb.merge(bb)
			has_crown_bb = true
			var m2 := sm.duplicate() as ShaderMaterial
			var c := bb.get_center()
			var cn_w := 0.14 if is_palm3d else CROWN_N
			var cs_w := 0.24 if is_palm3d else CROWN_SHADE
			m2.set_shader_parameter("crown_c", Vector4(c.x, c.y, c.z, cn_w))
			m2.set_shader_parameter("crown_b", Vector4(bb.position.y, bb.end.y, 0.5 * maxf(bb.size.x, bb.size.z), cs_w))
			if not OS.get_cmdline_user_args().has("--no-fol-dist"):
				m2.set_shader_parameter("fol_dist_k", 1.0)   # a far crown's shaded interior (foliage.gdshader THE DISTANCE TERMS)
			if want.has("glow"):
				m2.set_shader_parameter("back_light", CROWN_GLOW)
			pt["material"] = m2
			n += 1
		# 4. Crown-base AO on trunks & upper boughs entering the prototype's leaf canopy
		if has_crown_bb and not skip.has("bark") and not skip.has("crown") and sp_idx != 2:
			var qf := roundi((crown_bb.position.y - 1.2) * 2.0)
			var qm := roundi(lerpf(crown_bb.position.y, crown_bb.end.y, 0.55) * 2.0)
			for pt_v2: Variant in (protos[pkey]["parts"] as Array):
				var pt2: Dictionary = pt_v2
				var bsm := pt2.get("material") as ShaderMaterial
				if bsm == null or bsm.shader != KratorBiome.BARK:
					continue
				var ckey := "%d|%d|%d" % [bsm.get_instance_id(), qf, qm]
				if not crown_bark_cache.has(ckey):
					var bm2 := bsm.duplicate() as ShaderMaterial
					bm2.set_shader_parameter("crown_ao", Vector3(float(qf) * 0.5, float(qm) * 0.5, 0.46))
					crown_bark_cache[ckey] = bm2
				pt2["material"] = crown_bark_cache[ckey]
	dressed["crowns"] = n
	dressed["linear_vcol"] = nv
	dressed["petals"] = np
	dressed["bark_pbr"] = nb
	dressed["lib_cards"] = nc
	dressed["oriental_parts"] = ori_bound
	print("xa_flora: the look pass dressed %d crown parts, %d flower parts, %d materials read linear (%d bark/rock PBR, %d library cards, %d orientalist parts)" % [n, np, nv, nb, nc, ori_bound])


func _ensure_dream_air() -> void:
	if _dream_air != null or cam == null or OS.get_environment("KRATOR_XA_SKIP").split(",", false).has("dream"):
		return
	_dream_air = XaDreamAir.new()
	cam.add_child(_dream_air)


# lplant_stats inherited from oidong/ov_flora.gd
var lplant_far := {}                # a swapped mid prototype -> its impostor's (lplant_swap.gd's far tier, past IMP_R)
var _opal_lp_baked := {}
var _opal_lp_ms := 0


## THE STYLISED WILDFLOWERS (krator/wildflowers), off unless asked (the owner, 2026-12-16): KRATOR_XA_WILDFLOWERS=
## scatter (the meadow's drifts), clusters (carpets over 10% of the open land) or psychedelic (carpets of one turning hue,
## Xanadu's subtle touch), with iridescent for the prism gum's sheen ("scatter,iridescent", "clusters,iridescent"), a ring of 60 m round the walker laid again on a worker as it moves
var wildflowers: Node3D = null


func _ensure_wildflowers() -> void:
	var mode := OS.get_environment("KRATOR_XA_WILDFLOWERS").strip_edges()
	if wildflowers != null or cam == null or region == null or mode == "0":
		return
	var skip := OS.get_environment("KRATOR_XA_SKIP").split(",", false)
	var xa_on := mode != "" and mode != "0"
	var oi_on := OS.get_environment("KRATOR_OIDONG_WILDFLOWERS").strip_edges() != "0" and not skip.has("oh") and XaOH.load_masks()
	var op_on := OS.get_environment("KRATOR_OPAL_WILDFLOWERS").strip_edges() != "0" and not skip.has("opal") and XaOpal.load_mask()
	# THE SE EXPANSION'S MEADOWS (openworld/xanadu-sphere/PLAN-SE-EXPANSION.md): the biome plans' flowered ground there, the SE outer
	# wall's five tarn oases (feather-grass steppe and alpine meadow round each tarn: biomes/seouterwall/PLAN.md section 4), the
	# Stalker Gate's Lake Vapora and North Col (grass 0.78: stalker-gate PLAN.md section 5) and the Bowl's rim steppe: a disc of
	# SE_MEADOW_R round each station's drawn point (the drawn index's se_expansion pins). The desert floors have none (18 mm)
	var se_discs := _se_meadows() if OS.get_environment("KRATOR_SE_WILDFLOWERS").strip_edges() != "0" and not skip.has("se") else []
	var se_on := not se_discs.is_empty()
	# THE WEST EXPANSION'S FLOWERS (openworld/xanadu-sphere/PLAN-WEST-EXPANSION.md, the owner 2026-12-21): by region, from the
	# bake's region mask (xanadu/xa_west.gd): the Rift alien, the Labyrinth the meadow's, Firebliss red, orange and yellow,
	# the rift rim drifts of both. KRATOR_WEST_WILDFLOWERS=0 or KRATOR_XA_SKIP=west turns them off
	var we_on := OS.get_environment("KRATOR_WEST_WILDFLOWERS").strip_edges() != "0" and not skip.has("west") \
		and region.get("idx") is Dictionary and XaWest.load_mask(region.get("idx"))
	if not xa_on and not oi_on and not op_on and not se_on and not we_on:
		return
	wildflowers = (load("res://krator/wildflowers/wildflowers.gd") as Script).new()
	wildflowers.name = "Wildflowers"
	# a layout and a palette ("clusters,iridescent"); psychedelic alone means its carpets
	var mw := mode.split(",", false)
	var lay := ("clusters" if mw.has("clusters") or mw.has("psychedelic") else "scatter") if xa_on else "clusters"
	var xa_pal := "psychedelic" if mw.has("psychedelic") else ("iridescent" if mw.has("iridescent") else "meadow")
	var pal := xa_pal if xa_on else "pastel"
	var g := ground
	var reg := region
	var active_fn := func(at: Vector2, reach: float) -> bool:
		if xa_on:
			return true
		var sp: Vector2 = reg.call("scene_to_sphere", at.x, at.y)
		if op_on and XaOpal.d_at(sp.x, sp.y) <= reach + XaOpal.band + XaOpal.jitter + 40.0:
			return true
		if oi_on and XaOH.d_at("oidong", sp.x, sp.y) <= reach + XaOH.band + XaOH.jitter + 40.0:
			return true
		if se_on and (_se_meadow_w(se_discs, at.x, at.y, reach) > 0.0 or _se_box.grow(reach).has_point(at)):
			return true
		if we_on and XaWest.near(sp.x, sp.y, reach):
			return true
		return false
	var palette_fn := func(x: float, z: float) -> String:
		var sp: Vector2 = reg.call("scene_to_sphere", x, z)
		var u := KRand.unit(KRand.cell(7919, int(floor(x * 1.7)), int(floor(z * 1.7))))
		if op_on:
			var w_op := XaOpal.weight(sp.x, sp.y)
			if w_op > 0.0:
				var glac_k := smoothstep(0.05, 0.55, XaOpal.along(sp.x, sp.y)) * 0.78 + 0.22
				if u < w_op * glac_k:
					return "opalescent"
		if oi_on:
			var w_oi := XaOH.oidong_weight(sp.x, sp.y)
			if w_oi > 0.0 and u < w_oi:
				return "pastel"
		if se_on:
			var w_se := _se_meadow_w(se_discs, x, z, 0.0)
			if _se_box.has_point(Vector2(x, z)):
				w_se = maxf(w_se, SE_CLIM_FLOWERS * se_flower_w(x, z))
			if w_se > 0.0 and u < w_se:
				return "meadow"
		if we_on:
			# the region's edge wavers by a smooth 200 m and dithers over 60 m, flower by flower; the rim's drifts (alien or
			# meadow) are a smooth field's two halves, 50 m or so across, their border dithered (hashed 24 m and 36 m squares of
			# each drew carpets with straight edges and, from afar, small rectangles: the first shots, 2026-12-22)
			var jx := (Smp.vnoise2(x / 90.0, z / 90.0, 4513) - 0.5) * 400.0 + (u - 0.5) * 60.0
			var jz := (Smp.vnoise2(x / 90.0, z / 90.0, 4517) - 0.5) * 400.0 + (KRand.unit(KRand.cell(7927, int(floor(x * 1.7)), int(floor(z * 1.7)))) - 0.5) * 60.0
			var pw := XaWest.palette_at(sp.x + jx, sp.y + jz, Smp.vnoise2(x / 50.0, z / 50.0, 4519) + (u - 0.5) * 0.12)
			if pw != "":
				return pw
		return xa_pal if xa_on else ""
	var height_fn := func(x: float, z: float) -> float: return float(g.call("height_at", x, z))
	# HOW WELL THEY GROW (2026-12-25): fewer and lower toward a steep place, the snow, the water's edge and bare soil. Where they stopped at a
	# slope of 0.38 and at the snow's height, a drift ended in a ruled band along the hill (--old-flowers)
	var li := lie
	var grow_fn := func(x: float, z: float, y: float, steep: float) -> float:
		var w := (Smp.vnoise2(x / 23.0, z / 23.0, 4523) - 0.5) * 2.0
		var k := (1.0 - smoothstep(snow_m - 260.0, snow_m - 95.0, y + w * 60.0)) * (1.0 - smoothstep(0.20, 0.44, steep + w * 0.05))
		if k <= 0.0:
			return 0.0
		var wet := float(g.call("wet_at", x, z))
		k *= 1.0 - smoothstep(0.78, 0.94, wet)
		if li != null:
			# (on bare soil one here and there, thick where the turf is)
			var q: PackedFloat32Array = li.call("grass", x, z, y, 1.0 / sqrt(1.0 + steep * steep), wet)
			k *= lerpf(0.30, 1.0, smoothstep(0.04, 0.42, q[0])) * (1.0 - 0.55 * q[6])
		return k
	var Wf: GDScript = load("res://krator/wildflowers/wildflowers.gd")
	var ruled := bool(Wf.old_look)
	var water_fn := func(x: float, z: float) -> bool:
		if not (g.call("lake_at", x, z) as Dictionary).is_empty():
			return true
		if float(g.call("wet_at", x, z)) > 0.94:
			return true
		if we_on and _west_barren(x, z):
			return true
		if _in_house(x, z, 0.0):
			return true
		if not ruled:
			return false                 # (the slope and the snow: grow_fn)
		if float(g.call("height_at", x, z)) > snow_m - 80.0:
			return true
		var dhx := float(g.call("height_at", x + 2.0, z)) - float(g.call("height_at", x - 2.0, z))
		var dhz := float(g.call("height_at", x, z + 2.0)) - float(g.call("height_at", x, z - 2.0))
		return dhx * dhx + dhz * dhz > 1.52 * 1.52
	wildflowers.call("setup", 7, _eye(), 60.0, height_fn, water_fn)
	var opts := {
		"layout": lay,
		"palette": pal,
		"coverage": 0.14,
		"cluster_m": 44.0,
		"scatter_k": 0.28,
		"far_r": 900.0,
		"active_fn": active_fn,
		"palette_fn": palette_fn,
		"grow_fn": grow_fn,
	}
	wildflowers.call("configure", opts)
	add_child(wildflowers)
	wildflowers.call("follow", _eye)


const SE_MEADOW_R := 1100.0          # drawn metres round an SE meadow station's point (its flowers thin out over the outer 40 %)
const SE_MEADOW_STATIONS := ["station:seouterwall:gatetarn", "station:seouterwall:ambertarn", "station:seouterwall:mirrorscarp",
	"station:seouterwall:jadecrest", "station:seouterwall:coppertarn", "station:stalker-gate:vapora", "station:stalker-gate:north-col",
	"station:bowl-sedesert:steppe"]


## BEYOND THE DISCS (2026-12-22, the quality pass: "wildflowers where appropriate"): over the SE expansion's whole ground (the
## box round its pins, SE_BOX_PAD out) the flowers follow the climate, by se_flower_w: none on the desert floors (18 mm) and
## the dry wall (under SE_FLOWER_MM.x, where the ground still reads as desert), rising to the full drift by SE_FLOWER_MM.y (the Bowl's savanna, the tarns' meadows),
## thinning on frozen fell-field and under the forest's canopy. The rest of Greater Xanadu keeps the owner's off-unless-asked
const SE_BOX_PAD := 2000.0
const SE_FLOWER_MM := Vector2(420.0, 750.0)    # from where es_ground's desert look ends (desert_arid, 420 mm)
const SE_CLIM_FLOWERS := 0.7          # the climate's share at its fullest (the station discs stay at 1)
const SE_FLOWER_CELL := 32.0
var _se_box := Rect2()
var _se_fw := {}                      # Vector2i(32 m cell) -> weight (read on the flowers' worker)
var _se_fw_mx := Mutex.new()


## a point's climate weight for wildflowers (scene frame): bilinear between the SE_FLOWER_CELL cells' centres (a weight held
## per cell drew the far field's drifts as 32 m rectangles in the first RTX shot)
func se_flower_w(x: float, z: float) -> float:
	var fx := x / SE_FLOWER_CELL - 0.5
	var fz := z / SE_FLOWER_CELL - 0.5
	var ix := int(floor(fx))
	var iz := int(floor(fz))
	var tx := fx - float(ix)
	var tz := fz - float(iz)
	var a := lerpf(_se_fw_cell(ix, iz), _se_fw_cell(ix + 1, iz), tx)
	var b := lerpf(_se_fw_cell(ix, iz + 1), _se_fw_cell(ix + 1, iz + 1), tx)
	return lerpf(a, b, tz)


## one cell's weight, at its centre, cached
func _se_fw_cell(ix: int, iz: int) -> float:
	var k := Vector2i(ix, iz)
	_se_fw_mx.lock()
	var hit: Variant = _se_fw.get(k)
	_se_fw_mx.unlock()
	if hit != null:
		return float(hit)
	var cx := (float(k.x) + 0.5) * SE_FLOWER_CELL
	var cz := (float(k.y) + 0.5) * SE_FLOWER_CELL
	var Z := zones(cx, cz, float(ground.call("height_at", cx, cz)))
	var w := smoothstep(SE_FLOWER_MM.x, SE_FLOWER_MM.y, float(Z.get("rain", 0.0)))
	w *= smoothstep(-10.0, -5.0, float(Z.get("temp", 20.0))) * (1.0 - 0.85 * float(Z.get("forest", 0.0))) * (1.0 - float(Z.get("arid", 0.0)))
	w *= 1.0 - 0.6 * float(Z.get("crag", 0.0))
	_se_fw_mx.lock()
	_se_fw[k] = w
	_se_fw_mx.unlock()
	return w


## the SE expansion's meadow discs, scene frame: [x, z, r] (empty without the expansion); sets _se_box round every pin
func _se_meadows() -> Array:
	var out: Array = []
	var idx: Variant = region.get("idx")
	if not idx is Dictionary:
		return out
	var pins: Dictionary = ((idx as Dictionary).get("se_expansion", {}) as Dictionary).get("pins", {})
	var bb := Rect2()
	var first := true
	for p_v: Variant in pins.values():
		var pp: Dictionary = p_v
		if not pp.has("drawn"):
			continue
		var sp: Vector2 = region.call("sphere_to_scene", float(pp["drawn"][0]), float(pp["drawn"][1]))
		if first:
			bb = Rect2(sp, Vector2.ZERO)
			first = false
		else:
			bb = bb.expand(sp)
	_se_box = bb.grow(SE_BOX_PAD) if not first else Rect2()
	for id: String in SE_MEADOW_STATIONS:
		var p: Dictionary = pins.get(id, {})
		if p.has("drawn"):
			var sc: Vector2 = region.call("sphere_to_scene", float(p["drawn"][0]), float(p["drawn"][1]))
			out.append([sc.x, sc.y, SE_MEADOW_R])
	return out


## a point's share of the SE meadows (scene frame): 1 inside 60 % of a disc, 0 past it (and past reach more)
static func _se_meadow_w(discs: Array, x: float, z: float, reach: float) -> float:
	var w := 0.0
	for d_v: Variant in discs:
		var d: Array = d_v
		var r := Vector2(x - float(d[0]), z - float(d[1])).length() - reach
		w = maxf(w, 1.0 - smoothstep(0.6 * float(d[2]), float(d[2]), r))
	return w


## still reading the library: a caller waits by letting frames pass (xanadu_open holds its shot batch), never by joining it
func loading() -> bool:
	return _lib_task != -1


## the plants round the eye are not standing yet: the library reading, a lattice computing, or the eye moved off the last one
func stale() -> bool:
	return loading() or _task != -1 or _oh_task != -1 or not _rift_lend.is_empty() or (lib_ok and (_centre.x == INF or _eye().distance_to(_centre) > XMOVE))


## no lattice while the library reads (it would place from no species and stand as the eye's: the first shot of a batch drew
## no plants, wind1 garden-walk-rain)
func _request(centre: Vector2) -> void:
	if loading():
		return
	super._request(centre)


func settle() -> void:
	if loading():
		return
	super.settle()
	if wildflowers != null and cam != null and region != null:
		wildflowers.call("settle_at", _eye())


## the camera in the scene frame (x, z)
func _eye() -> Vector2:
	var s: Vector3 = region.call("local_to_scene", cam.global_position)
	return Vector2(s.x, s.z)


func _keep_outs() -> void:
	var idx: Dictionary = region.get("idx")
	var tw: Dictionary = idx.get("towns", {})
	for id: String in tw.keys():
		var v: Array = tw[id]
		var s: Vector2 = region.call("sphere_to_scene", float(v[0]), float(v[1]))
		var r := float(v[3]) if v.size() > 3 else 500.0
		towns_r.append([s.x, s.y, r * TOWN_K * CORE_K, r * TOWN_K])
	# the trails that are worn into the ground (krator/land_ways.gd) are asked by the metre (_in_house); their cells are the sward's
	_ways = region.get("land_ways")
	if _ways != null:
		for L: PackedVector2Array in _ways.get("lines"):
			for k in range(L.size() - 1):
				var n := maxi(1, ceili(L[k].distance_to(L[k + 1]) / 1.5))
				for f in range(n + 1):
					var p := L[k].lerp(L[k + 1], float(f) / n)
					for e: Vector2 in [Vector2(-1.6, -1.6), Vector2(1.6, -1.6), Vector2(-1.6, 1.6), Vector2(1.6, 1.6)]:
						way_bins[Vector2i(floori((p.x + e.x) / TRAIL_BIN), floori((p.y + e.y) / TRAIL_BIN))] = true
	for tr_v: Variant in (idx.get("trails", []) if _ways == null else []) as Array:
		var pts: Array = (tr_v as Dictionary)["pts"]
		for k in range(pts.size() - 1):
			var a: Vector2 = region.call("sphere_to_scene", float((pts[k] as Array)[0]), float((pts[k] as Array)[1]))
			var b: Vector2 = region.call("sphere_to_scene", float((pts[k + 1] as Array)[0]), float((pts[k + 1] as Array)[1]))
			var n := maxi(1, int(a.distance_to(b) / (TRAIL_BIN * 0.5)))
			for f in range(n + 1):
				var p := a.lerp(b, float(f) / n)
				trail_bins[Vector2i(floori(p.x / TRAIL_BIN), floori(p.y / TRAIL_BIN))] = true
	var ab: Dictionary = idx.get("abora", {})
	if not ab.is_empty() and ab.has("centre"):
		_abora_ctr = region.call("sphere_to_scene", float((ab["centre"] as Array)[0]), float((ab["centre"] as Array)[1]))
		_abora_r = maxf(float(ab.get("radius", 3600.0)), 3600.0)


var _abora_ctr := Vector2.INF
var _abora_r := 0.0


## in a town's core, on a trail (its tread and TRAIL_CLEAR either side), or in Theodiga's canyon and gorge (xa_region_ground dam_keep)
func _in_house(x: float, z: float, pad: float) -> bool:
	if region != null and bool(region.call("dam_keep", x, z)):
		return true
	for t_v: Variant in towns_r:
		var t: Array = t_v
		var dx := x - float(t[0])
		var dz := z - float(t[1])
		var r := float(t[2]) + pad
		if dx * dx + dz * dz < r * r:
			return true
	if _ways != null and pad > -WAY_CLEAR and absf(float(_ways.call("near", x, z, WAY_CLEAR + pad))) < WAY_CLEAR + pad:
		return true
	var c := Vector2i(floori(x / TRAIL_BIN), floori(z / TRAIL_BIN))
	var reach := int(ceil((TRAIL_CLEAR + pad) / TRAIL_BIN))
	for dj in range(-reach, reach + 1):
		for di in range(-reach, reach + 1):
			if trail_bins.has(c + Vector2i(di, dj)):
				return true
	return false


## THE SPHERE'S HILLS. The Vale's zones are its station's: the vale stops at `up` 0.22 (some 570 m over the lake on the flat)
## and the dry zone wants dry air, so the rim's moist hillsides between them grew nothing (look2: bare hills round every town).
## Here the low country reaches up the hills (the vale to `up` 0.45, fading), and its groves clump into woods (the forest
## where the grove noise is up): meadow with copses, a little dream-like, never a carpet
const HILL_UP := Vector2(0.48, 0.20)     # `up` where the hills' vale is gone, and where it is whole
const HILL_VALE := 0.85
const STEPPE_MM := Vector2(540.0, 300.0)   # rain (mm): the steppe begins under .x and is full by .y (zones; Koppen BS)
var steppe_on := OS.get_environment("KRATOR_XA_STEPPE") != "0"   # the steppe (zones); KRATOR_XA_STEPPE=0 or a test turns it off
const STEPPE_THIN := 0.88                  # the share of the vale's, the forest's and the dry pass's trees the full steppe takes
## the dry pass's and the vale's hot-country plants (succulents, palms, the olive and the strawberry tree): not on the cool steppe
const HOT_DRY := ["opuntia", "pitaya", "ponytail", "adenium", "barrelfrill", "silverfan", "whorlolive", "arbutus", "emberpalm",
	"travelers", "cacao"]
## the vale's garden-country ornamentals (the violet wisteria, the haze blossom, the dream crowns of the Erewhon export):
## a lowland orchard's trees, not the steppe's, cool or warm (the Gatehouse's purple and orange crowns, 2026-12-22)
const VALE_ORNAMENT := ["wisteria", "hazeblossom", "anemonestalk", "breakercrown", "braidcloud", "lanterntree", "topiary",
	"hivelily", "cloudfrill", "silkparasol", "peacockfan", "chrysanthemum", "prismgum", "chromaoak", "amethystgiant", "pagodabell",
	"royalmusa"]
## a cool-steppe town's garden trees (_tree_species, the town's ring)
const COOL_GARDEN := ["ginkgo", "frostwillow", "flamecypress", "cloudpine", "agatepine"]
const HILL_WOOD := 0.75


## THE COLD (2026-12-24). East of the High Rift, at -17 C and 144 mm of rain, tree ferns, moss and toadstools stood on the snow. The alpine zone
## ended at -13.5 C and gave the ground back to the valley's lists, the summits (0 mm, -40 C) were taken for cells with no data and guessed
## at 10 C and 1,150 mm, and the Vale's cloud forest goes by the height over the lake alone. Now the high ground is read as it is, what is
## colder than the alpine zone is alpine still, and past the cold any list has a plant for nothing stands (_too_cold).
## --flora-in-the-cold: as it was
const COLD := Vector2(-13.5, -8.5)       # none of the country's plants stand below the first, all of them over the second, C
const COLD_OH := Vector2(-22.0, -15.0)   # and Oidong's and the High Rift's own floor: snow lotus, poppies, bead-caps
var _cold_bare := not OS.get_cmdline_user_args().has("--flora-in-the-cold")


func _too_cold(x: float, z: float, y: float, Z: Dictionary, to := COLD) -> bool:
	if not _cold_bare or y < 255.0:
		return false
	# (low ground is warm whatever its cell says: zones' own gate)
	var lives := lerpf(1.0, _sm(to.x, to.y, float(Z["temp"])), smoothstep(255.0, 340.0, y))
	return KRand.unit(KRand.cell(SEED + 1433, int(floor(x / 3.0)), int(floor(z / 3.0)))) >= lives


func zones(x: float, z: float, y: float) -> Dictionary:
	var Z: Dictionary = super.zones(x, z, y)
	var c: Vector3 = ground.call("clim_at", x, z)
	# Guard against drawn-bake no-data cells (-40 C, 0 mm) and Abora's lowered lens (xanadu_open.gd:240, 526: Abora's flanks
	# sit at +110..+240 m warm tea-estate elevation while the un-lensed climate grid still stores pre-lens summit cold!)
	var clim_valid := (c.x > 5.0 and c.y > -28.0) or (_cold_bare and y >= 340.0)
	var in_abora_lens := _abora_ctr.x != INF and Vector2(x - _abora_ctr.x, z - _abora_ctr.y).length() < _abora_r * 1.45 and y < 550.0
	var lapse_temp := 20.0 - 0.0062 * maxf(0.0, y - LAKE)
	var rain := c.x if clim_valid else 1150.0
	var temp := lapse_temp if (not clim_valid or in_abora_lens) else c.y
	var up_v := float(Z["up"])
	var a_v := float(Z["a"])
	# Extreme climate poles of the Xanadu sphere (PLAN-STATIONS.md & wide_clim.bin):
	#   1. Cold subalpine treeline & high-alpine / subnival fell-field (ET/EF/Dsc: T < 6.5 C or a > 1,550 m)
	#   2. Hot arid rain-shadow & sun-baked saline basin flats (BSk/XS: rain < 480 mm & warm T > 11 C)
	var subalpine := maxf(_sm(7.2, 2.2, temp) * _sm(-3.5, 0.5, temp), smoothstep(0.46, 0.68, up_v) * _sm(2200.0, 1550.0, a_v))
	var alpine := maxf(_sm(2.6, -2.5, temp) * (1.0 if _cold_bare else _sm(-13.5, -8.5, temp)), smoothstep(1750.0, 2450.0, a_v))
	# Lowland valley & tea-estate foothills below +340 m ASL (>2,300 m below the 2,640 m treeline) are warm (+20..+27 C) even where
	# un-lensed 1:1 mountain cells in wide_clim.bin overlap drawn valleys (e.g. Viridian hillside at y ~ 245 m, +23.2 C)
	if y < 340.0:
		var warm_gate := smoothstep(255.0, 340.0, y)
		subalpine *= warm_gate
		alpine *= warm_gate
	var arid := maxf(
		smoothstep(10.5, 17.0, temp) * _sm(480.0, 170.0, rain) * (1.0 if rain >= 14.0 else 0.0),
		float(Z["dry"]) * _sm(580.0, 260.0, rain)
	)
	var hill := _sm(HILL_UP.x, HILL_UP.y, up_v) * (1.0 - float(Z["crag"])) * (1.0 - float(Z["dry"])) * (1.0 - 0.85 * arid) * (1.0 - alpine)
	Z["vale"] = maxf(float(Z["vale"]), HILL_VALE * hill)
	Z["forest"] = maxf(float(Z["forest"]), HILL_WOOD * hill * smoothstep(0.35, 0.8, float(Z["grove"])))
	# THE STEPPE (2026-12-21, the SE expansion's RTX shots: the wall and the Gate, 4-11 C and 80-400 mm, drew as hill woodland
	# with succulents): ev_flora's zones were written for Erewhon's shore (700 mm and more), so dry lowland reads as the vale
	# (moist 0 is its open meadow with trees) and its dry pass is the dry uplands' by height, not by rain. By rain alone, at
	# any warmth: under STEPPE_MM the vale, the forest and the dry pass thin (to 1 - STEPPE_THIN); the shore and the creeks'
	# strips stay (a desert's trees are by its water). Where it is cool too (cold_steppe), the dry pass's hot-desert plants
	# give way (_tree_species HOT_DRY) and the floor's halophyte coral does not grow
	var steppe := _sm(STEPPE_MM.x, STEPPE_MM.y, rain) if (clim_valid and steppe_on) else 0.0
	if steppe > 0.0:
		var thin := 1.0 - STEPPE_THIN * steppe
		Z["vale"] = float(Z["vale"]) * thin
		Z["forest"] = float(Z["forest"]) * thin
		Z["dry"] = float(Z["dry"]) * (1.0 - 0.65 * steppe)
	Z["steppe"] = steppe
	Z["cold_steppe"] = steppe * _sm(18.0, 13.0, temp)   # Koppen BSk under 18 C (BSh over it)
	Z["rain"] = rain
	Z["temp"] = temp
	Z["subalpine"] = clampf(subalpine, 0.0, 1.0)
	Z["alpine"] = clampf(alpine, 0.0, 1.0)
	Z["arid"] = clampf(arid, 0.0, 1.0)
	return Z


## the four shrubs' prototypes into the pools' species (main thread: the meshes are built here, a few ms)
func _add_maquis() -> void:
	var P: Dictionary = XaMaquis.protos()
	for pkey: String in P.keys():
		protos[pkey] = P[pkey]
		var sp := pkey.get_slice("|", 1)
		if not by_species.has(sp):
			by_species[sp] = {"hero": [], "mid": [], "ug": []}
		(by_species[sp]["ug"] as Array).append(pkey)


## the dry zone's floor: the kit's plantDry shares, the maquis drifting with the patch field
func _dry_cluster(x: float, z: float, u: float, u2: float, patch: float) -> String:
	if not maquis_on or not by_species.has("xa_lavender"):
		return super._dry_cluster(x, z, u, u2, patch)
	var drift := 0.55 + 0.9 * smoothstep(0.35, 0.7, patch)
	var acc := 0.0
	for m: Array in MAQUIS:
		acc += float(m[1]) * drift
		if u < acc:
			return str(m[0])
	if u < acc + 0.22:
		return "xa_garrigue"
	if u < acc + 0.32:
		return "xa_blood"
	return "xa_boulder" if u > 0.975 else ""


## in a town's ring (outside its core, inside its footprint)
func _in_ring(x: float, z: float) -> bool:
	for t_v: Variant in towns_r:
		var t: Array = t_v
		var d := Vector2(x - float(t[0]), z - float(t[1])).length()
		if d >= float(t[2]) and d < float(t[3]):
			return true
	return false


const GARDEN_TREES := {
	"orchard": ["hazeblossom", "wisteria", "silkparasol", "pagodabell"],
	"shade": ["ginkgo", "lotustrumpet", "silkparasol", "peacockfan", "chromaoak", "prismgum"],
	"tree": ["hazeblossom", "wisteria", "lanterntree", "braidcloud", "peacockfan", "chrysanthemum", "royalmusa", "amethystgiant", "prismgum"],
}


## OPAL VALLEY (xa_opal.gd): inside the valley's dithered weight, its own trees by the station a point falls to ("" where it
## grows none); "?" leaves the point to Xanadu's (outside the valley, or the kin's share inside it)
## the opal lotus pads float on the lake, as Xanadu's lotus does
func _cluster_y(sp: String, x: float, z: float, y: float) -> float:
	if sp == "oppad" or sp == XaOH.LOTUS:
		var L: Dictionary = ground.call("lake_at", x, z)
		if not L.is_empty():
			return float(L["level"]) + 0.01
	return super._cluster_y(sp, x, z, y)


## GOD'S HEARTH (xa_godshearth.gd): inside the caldera's dithered weight, its trees by the soil's heat (none over the boiling
## cores, the climax belt, the ghost fringe), its floor by the same; "?" leaves the point to Xanadu's (outside it, the cool rim)
func _gh_tree(x: float, z: float, y: float, u: float, u2: float, Z: Dictionary) -> String:
	if gh_stats.is_empty() or not XaGH.loaded():
		return "?"
	var sp2: Vector2 = region.call("scene_to_sphere", x, z)
	var w := XaGH.weight(sp2.x, sp2.y)
	if w <= 0.0:
		return "?"
	var hw := KRand.cell(SEED + 1301, int(floor(x / 3.0)), int(floor(z / 3.0)))
	if KRand.unit(hw) >= w:
		return "?"
	if float(Z["sl"]) > 0.34:
		return ""
	var sp := XaGH.tree_at(sp2.x, sp2.y, _kind(1, KRand.unit(KRand.mix32(hw + 2))), KRand.unit(KRand.mix32(hw + 1)))
	if sp == "?" or sp == "":
		return sp
	# the station's density: the Grove's continuous forest, elsewhere along the warm fissures (gh_station_look.gd: tree_prob x fiss)
	var grove := XaGH.station_at(sp2.x, sp2.y, KRand.unit(KRand.mix32(hw + 1))) == "ventgrove"
	var p := (0.4 if grove else 0.26) * (0.52 + 0.78 * XaGH.fissure(sp2.x, sp2.y))
	if u > p:
		return ""
	if u2 >= XaGH.OWN_SHARE:
		return "?"
	return sp if by_species.has(sp) else "?"


func _gh_cluster(x: float, z: float, y: float, u: float, u2: float, Z: Dictionary) -> String:
	if gh_stats.is_empty() or not XaGH.loaded():
		return "?"
	var sp2: Vector2 = region.call("scene_to_sphere", x, z)
	var w := XaGH.weight(sp2.x, sp2.y)
	if w <= 0.0:
		return "?"
	var hc := KRand.cell(SEED + 1303, int(floor(x / 2.0)), int(floor(z / 2.0)))
	if KRand.unit(hc) >= w:
		return "?"
	if u > 0.5 or float(Z["sl"]) > 0.34:
		return ""
	if u2 >= XaGH.FLOOR_SHARE:
		return "?"
	var sp := XaGH.floor_at(sp2.x, sp2.y, KRand.unit(KRand.mix32(hc + 2)))
	if sp == "?" or sp == "":
		return sp
	return sp if by_species.has(sp) else "?"


## THE WEST EXPANSION (xanadu/xa_west.gd; openworld/xanadu-sphere/PLAN-WEST-EXPANSION.md): nothing grows on its ice or its lava;
## in the Rift the open country grows the Rift's own plants (rift/rf_alien_flora.gd, as the stations' builder made and dressed
## them, lent by xanadu_open.gd), none of the old world's: the hot floor's guild at 19 C mean and over, the sky-islands'
## in the cool, the frost barrels over the trees. The rim keeps the climate's plants, a share of them the Rift's near its
## brink. "?" leaves the point to the climate: every region but these, and the whole world without the expansion
const RIFT_FLOOR := ["lacecap_pagoda", "abyssal_frill_column", "maw_trumpet_colony", "reef_chimney_coral"]
const RIFT_CLOUD := ["cloud_beard_lantern", "mantle_hood_palm", "glass_comb_frill", "horst_table_pine"]
const RIFT_MAX_SLOPE := 0.42
var rift_stats := {}                 # what was lent: {protos, species}
var _rift_lend := {}                 # waiting to join between lattices
var _west_state := -1                # -1 not asked, 0 no expansion, 1 on


func _west_on() -> bool:
	if _west_state < 0:
		_west_state = 1 if region != null and region.get("idx") is Dictionary and (region.get("idx") as Dictionary).has("west_expansion") \
			and OS.get_environment("KRATOR_XA_SKIP").split(",", false).has("west") == false and XaWest.load_mask(region.get("idx")) else 0
	return _west_state == 1


func _west_barren(x: float, z: float) -> bool:
	if not _west_on():
		return false
	var sp: Vector2 = region.call("scene_to_sphere", x, z)
	return XaWest.barren(sp.x, sp.y)


## the Rift's share of the open country at a scene point: 1 in it, a third on its rim, 0 elsewhere; its edge wavers
func _rift_w(x: float, z: float) -> float:
	var sp: Vector2 = region.call("scene_to_sphere", x, z)
	var jx := (Smp.vnoise2(x / 90.0, z / 90.0, 4513) - 0.5) * 400.0
	var jz := (Smp.vnoise2(x / 90.0, z / 90.0, 4517) - 0.5) * 400.0
	match XaWest.code_at(sp.x + jx, sp.y + jz):
		XaWest.RIFT:
			return 1.0
		XaWest.RIM:
			return 0.34
	return 0.0


func _west_tree(x: float, z: float, u: float, u2: float, Z: Dictionary) -> String:
	if not _west_on():
		return "?"
	if _west_barren(x, z):
		return ""
	if rift_stats.is_empty():
		return "?"
	var w := _rift_w(x, z)
	var hw := KRand.cell(SEED + 1321, int(floor(x / 3.0)), int(floor(z / 3.0)))
	if w <= 0.0 or KRand.unit(hw) >= w:
		return "?"
	if float(Z["sl"]) > RIFT_MAX_SLOPE:
		return ""
	var temp := float(Z.get("temp", 15.0))
	var grove := smoothstep(0.30, 0.72, Smp.vnoise2(x / 120.0, z / 120.0, 1327))
	var p := lerpf(0.04, 0.30, grove) * smoothstep(3.0, 8.0, temp) * lerpf(0.45, 1.0, smoothstep(350.0, 900.0, float(Z.get("rain", 800.0))))
	if u > p:
		return ""
	var hot := temp + (KRand.unit(KRand.mix32(hw + 3)) - 0.5) * 2.0 > 19.0
	var pool: Array = RIFT_FLOOR if hot else RIFT_CLOUD
	# a stand is mostly of one kind (a 160 m field), the rest mixed in
	var k := Smp.vnoise2(x / 160.0, z / 160.0, 1361) if (u2 if _stand == 0 else KRand.unit(KRand.mix32(hw + 4))) < 0.65 else KRand.unit(KRand.mix32(hw + 2))
	var sp := str(pool[clampi(int(k * 4.0), 0, 3)])
	return sp if by_species.has(sp) else ""


func _west_cluster(x: float, z: float, u: float, u2: float, Z: Dictionary) -> String:
	if not _west_on():
		return "?"
	if _west_barren(x, z):
		return ""
	if rift_stats.is_empty():
		return "?"
	var w := _rift_w(x, z)
	var hc := KRand.cell(SEED + 1323, int(floor(x / 2.0)), int(floor(z / 2.0)))
	if w <= 0.0 or KRand.unit(hc) >= w:
		return "?"
	if float(Z["sl"]) > 0.6:
		return ""
	var temp := float(Z.get("temp", 15.0))
	var patch := smoothstep(0.34, 0.70, Smp.vnoise2(x / 38.0, z / 38.0, 1367))
	if u > lerpf(0.05, 0.30, patch) * smoothstep(-6.0, 4.0, temp):
		return ""
	var sp := "rf_crown_barrel"
	if temp > 19.0:
		sp = "rf_blade_pear" if float(Z.get("rain", 800.0)) < 550.0 else ("rf_thornwhip_aroid" if u2 < 0.5 else "rf_slime_spore_mat")
	elif temp > 7.0:
		sp = "rf_cloud_mist_fern" if u2 < 0.7 else "rf_crown_barrel"
	return sp if by_species.has(sp) else ""


## the Rift's built and dressed library {protos, by_species} joins the placer, between lattices (_process_parts)
func lend_rift(lib: Dictionary) -> int:
	if lib.is_empty() or not _west_on():
		return 0
	_rift_lend = lib
	return (lib["protos"] as Dictionary).size()


func _merge_rift() -> void:
	var P: Dictionary = _rift_lend["protos"]
	var B: Dictionary = _rift_lend["by_species"]
	protos.merge(P, false)
	by_species.merge(B, false)
	rift_stats = {"protos": P.size(), "species": B.size()}
	_rift_lend = {}
	_far_cache_centre = Vector2(INF, INF)
	_centre = Vector2(INF, INF)
	print("xa_flora: the Rift's own flora lent by its stations: %d prototypes, %d species" % [rift_stats["protos"], rift_stats["species"]])


## OIDONG VALLEY AND THE HIGH RIFT (xa_oh.gd): inside their dithered weight, their nearest station's trees (none on the treeless
## passes and the Wedge, the woody ones under the treeline), its floor by the same; "?" leaves the point to Xanadu's
func _oh_tree(x: float, z: float, y: float, u: float, u2: float, Z: Dictionary) -> String:
	if oh_stats.is_empty() or not XaOH.loaded():
		return "?"
	var sp2: Vector2 = region.call("scene_to_sphere", x, z)
	var w := XaOH.weight(sp2.x, sp2.y)
	if w <= 0.0:
		return "?"
	var hw := KRand.cell(SEED + 1311, int(floor(x / 3.0)), int(floor(z / 3.0)))
	if KRand.unit(hw) >= w:
		return "?"
	if u2 >= XaOH.OWN_SHARE:
		return "?"
	if float(Z["sl"]) > XaOH.MAX_SLOPE:
		return ""
	var u_st := KRand.unit(KRand.mix32(hw + 1))
	if u > XaOH.tree_p(sp2.x, sp2.y, u_st):
		return ""
	var sp := XaOH.tree_at(sp2.x, sp2.y, _kind(1, KRand.unit(KRand.mix32(hw + 2))), u_st, float(Z.get("alpine", 0.0)))
	if sp == "?" or sp == "":
		return sp
	return sp if by_species.has(sp) else "?"


func _oh_cluster(x: float, z: float, y: float, u: float, u2: float, Z: Dictionary) -> String:
	if oh_stats.is_empty() or not XaOH.loaded():
		return "?"
	var sp2: Vector2 = region.call("scene_to_sphere", x, z)
	var w := XaOH.weight(sp2.x, sp2.y)
	if w <= 0.0:
		return "?"
	var hc := KRand.cell(SEED + 1313, int(floor(x / 2.0)), int(floor(z / 2.0)))
	if KRand.unit(hc) >= w:
		return "?"
	if u2 >= XaOH.FLOOR_SHARE:
		return "?"
	if u > 0.5 or float(Z["sl"]) > XaOH.MAX_SLOPE or _too_cold(x, z, y, Z, COLD_OH):
		return ""
	var sp := XaOH.floor_at(sp2.x, sp2.y, KRand.unit(KRand.mix32(hc + 2)), KRand.unit(KRand.mix32(hc + 1)))
	if sp == "?" or sp == "":
		return sp
	return sp if by_species.has(sp) else "?"


func _opal_tree(x: float, z: float, y: float, u: float, u2: float, Z: Dictionary) -> String:
	if opal_stats.is_empty() or not XaOpal.loaded():
		return "?"
	var sp2: Vector2 = region.call("scene_to_sphere", x, z)
	var w := XaOpal.weight(sp2.x, sp2.y)
	if w <= 0.0:
		return "?"
	var hw := KRand.cell(SEED + 1201, int(floor(x / 3.0)), int(floor(z / 3.0)))
	if KRand.unit(hw) >= w:
		return "?"
	if y > snow_m:
		return ""
	var st := XaOpal.station_at(sp2.x, sp2.y, KRand.unit(KRand.mix32(hw + 1)))
	var max_sl := 0.66 if st == "glacier" else (0.54 if st == "upperbed" else 0.5)
	if float(Z["sl"]) > max_sl:
		return ""
	var p := (0.11 if st == "glacier" else 0.2) * (0.55 + 0.9 * smoothstep(0.25, 0.75, Smp.vnoise2(x / 140.0, z / 140.0, 7711)))
	if u > p:
		return ""
	if u2 >= XaOpal.OWN_SHARE:
		return "?"
	var sp := XaOpal.pick(XaOpal.TREES[st], _kind(1, KRand.unit(KRand.mix32(hw + 2))))
	return sp if by_species.has(sp) else "?"


## the valley's floor: the station's own mix of floor species (its page's), the wet ones only by the water
func _opal_cluster(x: float, z: float, y: float, u: float, u2: float, Z: Dictionary, base: String) -> String:
	if opal_stats.is_empty() or not XaOpal.loaded():
		return "?"
	var sp2: Vector2 = region.call("scene_to_sphere", x, z)
	var w := XaOpal.weight(sp2.x, sp2.y)
	if w <= 0.0:
		return "?"
	var hc := KRand.cell(SEED + 1203, int(floor(x / 2.0)), int(floor(z / 2.0)))
	if KRand.unit(hc) >= w:
		return "?"
	# the lakes' still margins: the lower beds' opal lotus pads in place of Xanadu's lotus
	if base == "xa_lotus":
		var st_w := XaOpal.station_at(sp2.x, sp2.y, KRand.unit(KRand.mix32(hc + 1)))
		return "oppad" if st_w in ["middlebed", "lowerbed", "riftmouth"] and u2 < 0.7 and u < 0.4 and by_species.has("oppad") else "?"
	if y > snow_m:
		return ""
	if u > 0.5:
		return ""
	if u2 >= XaOpal.FLOOR_SHARE:
		return "?"
	var st := XaOpal.station_at(sp2.x, sp2.y, KRand.unit(KRand.mix32(hc + 1)))
	var damp := maxf(float(Z["rip"]) + float(Z["shore"]), smoothstep(0.4, 0.8, float(Z["wet"])))
	var sp := ""
	for k in 3:
		sp = XaOpal.floor_species(st, KRand.unit(KRand.mix32(hc + 2 + k)))
		if not XaOpal.WET.has(sp) or damp > 0.25:
			break
	return sp if by_species.has(sp) else "?"


## TREES STAND IN GROVES (2026-12-26). Every tree drew its kind for itself, and a dozen kinds shuffled tree by tree are confetti from three hundred metres.
## The land falls into stands now, some 60 to 140 m across and with wandering edges: most of a stand's trees are of one kind, the rest draw for themselves
## as before, and one stand is thicker than the next. What may grow where, and how much of each kind there is in all, stay as they were (--no-stands: every
## tree for itself). A point asked by itself, as the audits do, has no stand: only the lattice sets one
const STAND_M := 100.0
const STAND_OWN := Vector2(0.05, 0.35)       # how many of its trees draw their own kind: in the purest stand and in the most mixed
const STAND_THICK := Vector2(0.55, 1.45)     # how thick it stands against its land
var stands_on := not OS.get_cmdline_user_args().has("--no-stands")
var _stand := 0


## the stand that holds a place, by its number: the nearest of the points strewn one to a square, the place itself pushed about a little
static func stand_at(x: float, z: float) -> int:
	var px := (x + 44.0 * (Smp.vnoise2(x / 41.0, z / 41.0, 1501) - 0.5)) / STAND_M
	var pz := (z + 44.0 * (Smp.vnoise2(x / 41.0, z / 41.0, 1502) - 0.5)) / STAND_M
	var ci := int(floor(px - 0.5))
	var cj := int(floor(pz - 0.5))
	var best := INF
	var out := 1
	for j in range(cj, cj + 2):
		for i in range(ci, ci + 2):
			var h := KRand.cell(SEED + 1511, i, j)
			var d := Vector2(float(i) + 0.2 + 0.6 * KRand.unit(h) - px, float(j) + 0.2 + 0.6 * KRand.unit(KRand.mix32(h + 1)) - pz).length_squared()
			if d < best:
				best = d
				out = h
	return maxi(out, 1)


## the draw a tree picks its kind by (own: the one it would have made for itself; which: a list of its own gets a draw of its own). As even over 0 to 1 as `own` is
func _kind(which: int, own: float) -> float:
	if _stand == 0:
		return own
	var lone := lerpf(STAND_OWN.x, STAND_OWN.y, KRand.unit(KRand.mix32(_stand + 3)))
	if own < lone:
		return own / lone
	return fposmod(KRand.unit(KRand.mix32(_stand + 11 + which)) + 0.06 * ((own - lone) / (1.0 - lone) - 0.5), 1.0)


func _thick() -> float:
	return 1.0 if _stand == 0 else lerpf(STAND_THICK.x, STAND_THICK.y, KRand.unit(KRand.mix32(_stand + 5)))


## AND THEY GATHER (2026-12-27; --no-stands): each cell of the lattice drew for itself whether it bears a tree, so an open plain's were strewn over it like an
## orchard's, one by one. The draw leans on a field now that wanders over some 30 m. Where trees are few they stand in clumps with lone ones and clear ground
## between, and a wood has glades. The leaning draw is as even over 0 to 1 as each cell's own was (GATHER_AT: the field's levels at each sixteenth of the land),
## so a land has as many trees as it had, whatever its share of them
const GATHER := 0.70
const GATHER_AT: Array[float] = [0.0, 0.2475, 0.3030, 0.3447, 0.3805, 0.4126, 0.4427, 0.4717, 0.5003, 0.5288, 0.5579, 0.5879, 0.6203, 0.6559, 0.6973, 0.7526, 1.0]


static func gathered(x: float, z: float, own: float) -> float:
	var f := 0.7 * Smp.vnoise2(x / 30.0, z / 30.0, 1531) + 0.3 * Smp.vnoise2(x / 13.0, z / 13.0, 1532)
	var i := 8 if f >= GATHER_AT[8] else 0
	while i < 15 and f >= GATHER_AT[i + 1]:
		i += 1
	var v := (float(i) + (f - GATHER_AT[i]) / (GATHER_AT[i + 1] - GATHER_AT[i])) / 16.0
	# (the share of all pairs of even draws whose weighted sum is under this one's)
	var s := GATHER * v + (1.0 - GATHER) * own
	var a := 1.0 - GATHER
	if s < a:
		return s * s / (2.0 * a * GATHER)
	if s <= GATHER:
		return (s - 0.5 * a) / GATHER
	return 1.0 - (1.0 - s) * (1.0 - s) / (2.0 * a * GATHER)


## the country's tree, or in a town's ring on gentle ground a garden tree (the kit's orchard, shade and yard trees),
## extended to Xanadu's cold high-alpine/subnival & hot arid/saline climate extremes where ev_flora previously placed little.
func _tree_species(x: float, z: float, y: float, u: float, u2: float) -> String:
	var has_ori := by_species.has("silkparasol") and OS.get_environment("KRATOR_XA_PASS") != "0"
	var has_ext := has_ori and by_species.has("frostlantern")
	if Vector2(x, z).length() < CITY_R or _in_house(x, z, 0.0):
		return ""
	if not (ground.call("lake_at", x, z) as Dictionary).is_empty():
		return ""
	var Z := zones(x, z, y)
	var sl: float = Z["sl"]
	if sl > 0.75 or float(Z["wet"]) > 0.985:
		return ""
	# (where the ground is drawn by the biomes' rules nothing takes root on their bare rock and their scree)
	var by := Vector2.ONE
	if lie != null:
		by = lie.call("stand", x, z, y, 1.0 / sqrt(1.0 + sl * sl))
		if KRand.unit(KRand.cell(SEED + 1409, int(floor(x / 3.0)), int(floor(z / 3.0)))) >= by.x:
			return ""
	var wt := _west_tree(x, z, u, u2, Z)
	if wt != "?":
		return wt
	var gt := _gh_tree(x, z, y, u, u2, Z)
	if gt != "?":
		return gt
	var ov := _opal_tree(x, z, y, u, u2, Z)
	if ov != "?":
		return ov
	var oht := _oh_tree(x, z, y, u, u2, Z)
	if oht != "?":
		return oht
	# (a biome with no kit of its own has the country's trees as thick as its rules have woods: the Catch and the Bowl none)
	if by.y < 1.0 and KRand.unit(KRand.cell(SEED + 1423, int(floor(x / 3.0)), int(floor(z / 3.0)))) >= by.y:
		return ""
	if _too_cold(x, z, y, Z):
		return ""

	if _in_ring(x, z) and sl < 0.3:
		var h := KRand.cell(SEED + 77, int(floor(x / 3.0)), int(floor(z / 3.0)))
		if KRand.unit(h) < GARDEN and u < 0.6:
			var kinds: Array = ["orchard", "shade", "tree"]
			var gmap: Dictionary = GARDEN_TREES if has_ori else XPLANT
			var list: Array = gmap[kinds[int(KRand.unit(KRand.mix32(h + 1)) * 3.0) % 3]]
			# a town on the cool steppe (the Gatehouse) plants the hardy trees, not the lowland orchard's violet, amber and
			# parasol crowns (2026-12-22)
			if float(Z.get("cold_steppe", 0.0)) > 0.3:
				list = COOL_GARDEN
			var sp := str(list[int(u2 * list.size()) % list.size()])
			if by_species.has(sp):
				return sp

	var alpine := float(Z.get("alpine", 0.0))
	var subalpine := float(Z.get("subalpine", 0.0))
	var arid := float(Z.get("arid", 0.0))
	var crag := float(Z["crag"])

	# 0. THE RANGES' BELTS (stations/ranges): the conifer belt under the treeline, the agate pine where the summer is dry (Dsc,
	# Dsb), the mist spruce where it is wet (Dfc, ~830 mm); the agate pine's krummholz at the treeline itself
	var has_st := by_species.has("agatepine") and OS.get_environment("KRATOR_XA_STATIONS") != "0"
	if has_st and sl < 0.7:
		var belt := subalpine * (1.0 - smoothstep(0.35, 0.8, alpine))
		if belt > 0.2:
			var bp := smoothstep(0.25, 0.65, Smp.vnoise2(x / 160.0, z / 160.0, 401))
			if u < (0.18 + 0.32 * bp) * belt * (1.0 - smoothstep(0.5, 0.7, sl)):
				if by_species.has("swirlpine") and u2 >= 0.76:
					return "swirlpine"
				return "mistspruce" if float(Z.get("rain", 0.0)) >= 600.0 else "agatepine"
		var tl := alpine * (1.0 - smoothstep(0.6, 0.95, alpine))
		if tl > 0.15 and u < 0.22 * tl * smoothstep(0.2, 0.6, Smp.vnoise2(x / 90.0, z / 90.0, 409)):
			return "krummholz"

	# 1. Cold high-alpine / subnival extreme (above ev_flora's treeline): frostlantern pagodas & windbonsai krummholz
	if has_ext and alpine > 0.42 and sl < 0.72:
		var alp_patch := smoothstep(0.24, 0.72, Smp.vnoise2(x / 115.0, z / 115.0, 311))
		var p_alp := (0.12 + 0.28 * alp_patch) * alpine * (1.0 - smoothstep(0.50, 0.72, sl)) * (1.0 - 0.85 * _clearing(x, z))
		if u <= p_alp:
			return "frostlantern" if u2 < lerpf(0.54, 0.82, alpine) else "windbonsai"

	var base := super._tree_species(x, z, y, u, u2)
	# the cool steppe (zones): no hot-country plant; a share of them stands as the dry conifer, the rest is open ground
	var cold_st := float(Z.get("cold_steppe", 0.0))
	# THE TREELINE (2026-12-21): the alpine weight (zones, by the climate's temperature) adds the alpine plants above and here
	# takes the country's own trees away (ev_flora's passes know only the drawn height, which the lens keeps under its treeline:
	# jadecrest's polje at -7 C, treeless by its station, drew palms by its tarn); the belts and krummholz above stand
	if base != "" and alpine > 0.35 and KRand.unit(KRand.cell(SEED + 931, int(floor(x / 4.0)), int(floor(z / 4.0)))) < smoothstep(0.35, 0.75, alpine):
		return ""
	if base != "" and ((cold_st > 0.3 and HOT_DRY.has(base)) or (float(Z.get("steppe", 0.0)) > 0.3 and VALE_ORNAMENT.has(base))):
		return "agatepine" if (has_st and u2 < 0.25 * cold_st) else ""
	# the stations' kin of the country's species: the floor's tall cousins, the cloud forest's (in the fog belt and the wettest
	# cool air: Cfb, ~1,300 mm), the cloud cherry among them
	if has_st and base != "":
		if y < FLOOR_Y and TALL.has(base) and by_species.has(str(TALL[base])):
			return str(TALL[base])
		# the floor's damp ground (by its lakes and creeks) takes the tall tree fern and the tall violet plantain, whose own
		# bases grow in cooler, cloudier air than the floor's and so never reach it to be swapped
		if y < FLOOR_Y and maxf(float(Z["rip"]) + float(Z["shore"]), smoothstep(0.5, 0.8, float(Z["wet"]))) > 0.25 and u2 < 0.3:
			var fl := "tallcloudfern" if u2 < 0.15 else "tallvioletplantain"
			if by_species.has(fl):
				return fl
		var cloudy := maxf(float(Z["cloud"]), smoothstep(950.0, 1300.0, float(Z.get("rain", 0.0))) * _sm(17.0, 9.0, float(Z.get("temp", 20.0))))
		if cloudy > 0.35:
			if CLOUDKIN.has(base) and by_species.has(str(CLOUDKIN[base])):
				return str(CLOUDKIN[base])
			if by_species.has("cloudcherry") and KRand.unit(KRand.cell(SEED + 913, int(floor(x / 5.0)), int(floor(z / 5.0)))) < 0.16 * cloudy:
				return "cloudcherry"
		# the ring beech (the kit's record: temperate, humid, riparian both), which ev_flora's passes never seat: a share of the
		# trees by the water and in the humid temperate forest
		if by_species.has("ringbeech") and base not in ["lotustrumpet", "veiloak"]:
			var tmp := float(Z.get("temp", 20.0))
			var rb := maxf(smoothstep(0.2, 0.6, float(Z["rip"]) + float(Z["shore"])),
				_sm(3.0, 6.0, tmp) * _sm(22.0, 18.0, tmp) * smoothstep(700.0, 1000.0, float(Z.get("rain", 0.0))))
			if rb > 0.0 and KRand.unit(KRand.cell(SEED + 917, int(floor(x / 7.0)), int(floor(z / 7.0)))) < 0.14 * rb:
				return "ringbeech"

	# 2. Sparse climate margins where base pass returned empty: cold subalpine treeline spurs & hot arid rain-shadow benches
	if base == "":
		if not has_ext:
			return ""
		if subalpine > 0.36 and sl < 0.66:
			var p_sub := 0.13 * subalpine * smoothstep(0.32, 0.72, Smp.vnoise2(x / 130.0, z / 130.0, 317)) * (1.0 - smoothstep(0.44, 0.66, sl))
			if u <= p_sub:
				return "windbonsai" if u2 < 0.74 else "frostlantern"
		if arid > 0.36 and sl < 0.46:
			var p_arid := 0.12 * arid * smoothstep(0.30, 0.74, Smp.vnoise2(x / 150.0, z / 150.0, 331)) * (1.0 - smoothstep(0.28, 0.46, sl))
			if u <= p_arid:
				if by_species.has("pompomspire") and u2 >= 0.78:
					return "pompomspire"
				return "salinechalice"
		return ""

	if not has_ori or base in ["lotustrumpet", "veiloak"]:
		return base

	var ho := KRand.cell(SEED + 909, int(floor(x / 6.0)), int(floor(z / 6.0)))
	var up_p := _kind(2, KRand.unit(KRand.mix32(ho + 1)))
	var steppe_w := float(Z.get("steppe", 0.0))

	# 3. Wind-sheared crag & cold subalpine treeline enrichment (frostlantern only in cold subalpine/alpine air)
	if has_ext and (crag > 0.44 or subalpine > 0.36):
		if KRand.unit(ho) < 0.32 * maxf(crag, subalpine):
			return "frostlantern" if (maxf(alpine, subalpine) > 0.32 and up_p >= 0.74) else "windbonsai"
		return base
	if crag > 0.55:
		return base

	# 4. Hot arid / dry rain-shadow enrichment (not on the cool steppe: these are hot-country plants)
	if has_ext and (arid > 0.32 or float(Z["dry"]) > 0.38) and cold_st < 0.3:
		if KRand.unit(ho) < 0.28:
			if by_species.has("pompomspire") and up_p >= 0.78:
				return "pompomspire"
			# the steppe (by rain, warm or cool) takes the saline chalice only: the amber chrysanthemum tree and the blue
			# peacock fan are the vale's ornamentals (the Gatehouse's 2026-12-22 shots)
			if steppe_w > 0.3:
				return "salinechalice"
			return "salinechalice" if up_p < 0.58 else ("chrysanthemum" if up_p < 0.86 else "peacockfan")

	# the Oriental pass's ornamentals (the parasol, the peacock fan, the chrysanthemum, the prism gum, the chroma oak, the
	# amethyst giant) are the vale's and the gardens': not on the steppe
	if steppe_w > 0.3:
		return base
	var ori_drift := smoothstep(0.30, 0.72, Smp.vnoise2(x / 185.0, z / 185.0, 93))
	var share := (0.09 + 0.14 * ori_drift) * (0.65 + 0.55 * float(Z["grove"]))
	if KRand.unit(ho) > share:
		return base
	var wet_z := float(Z["shore"]) + float(Z["rip"]) + float(Z["chasm"])
	if float(Z["dry"]) > 0.35:
		if by_species.has("pompomspire") and up_p >= 0.78:
			return "pompomspire"
		if has_ext and up_p < 0.28:
			return "salinechalice"
		return "chrysanthemum" if up_p < 0.68 else ("peacockfan" if up_p < 0.90 else "silkparasol")
	var lp_patch := Smp.vnoise2(x / 210.0, z / 210.0, 521)
	if wet_z > 0.35:
		if up_p < 0.28:
			return "silkparasol"
		if up_p < 0.52:
			return "pagodabell"
		if up_p < 0.74:
			return "royalmusa"
		if up_p >= 0.84 and by_species.has("amethystgiant") and lp_patch > 0.48:
			return "amethystgiant"
		return "peacockfan"
	# Vale meadows, groves & forest flanks
	if up_p < 0.26:
		return "silkparasol"
	if up_p < 0.46:
		return "peacockfan"
	if up_p < 0.60:
		return "chrysanthemum"
	if up_p < 0.70:
		return "pagodabell"
	if up_p < 0.80:
		return "royalmusa"
	if up_p < 0.88 and by_species.has("prismgum"):
		return "prismgum"
	if up_p < 0.95 and by_species.has("chromaoak"):
		return "chromaoak"
	if by_species.has("amethystgiant"):
		return "amethystgiant"
	return "silkparasol"


## with the biomes' rules: whether this 2 m cell of the country's own floor is grown, as often as they have the place green or water makes it so
func _country_green(x: float, z: float, y: float, Z: Dictionary) -> bool:
	return KRand.unit(KRand.cell(SEED + 1429, int(floor(x / 2.0)), int(floor(z / 2.0)))) \
			< smoothstep(0.04, 0.40, float(lie.call("green", x, z, y)) + 0.5 * smoothstep(0.45, 0.80, float(Z["wet"])))


func _cluster_species(x: float, z: float, y: float, u: float, u2: float) -> String:
	var has_ori := by_species.has("xa_rainbowfern") and OS.get_environment("KRATOR_XA_PASS") != "0"
	var has_ext := has_ori and by_species.has("xa_frostcushion")
	var base := super._cluster_species(x, z, y, u, u2)
	if base == "xa_lotus":
		var pad0 := _opal_cluster(x, z, y, u, u2, {}, "xa_lotus")
		return pad0 if pad0 != "?" else base
	if base == "xa_boulder":
		# (a boulder under a mat of moss: with the biomes' rules it lies where the country is green. On the Catch's dunes the mat was a dark
		# plate on every stone; the loose rock there is the rock stream's, krator/rocks)
		if lie == null:
			return base
		if not boulders:
			return ""
		var zb := zones(x, z, y)
		return base if _country_green(x, z, y, zb) and not _too_cold(x, z, y, zb) else ""
	if not has_ori:
		return base

	if _in_house(x, z, 0.0) or Vector2(x, z).length() < CITY_R * 0.85:
		return base
	if not (ground.call("lake_at", x, z) as Dictionary).is_empty():
		# the Opal Valley's lower lakes and pools: its opal lotus pads (xa_opal.gd)
		var pad := _opal_cluster(x, z, y, u, u2, {}, "xa_lotus")
		if pad == "?" and not oh_stats.is_empty() and by_species.has(XaOH.LOTUS) and u < 0.3:
			# Oidong's lakes: the station's giant lotus (xa_oh.gd)
			var spl: Vector2 = region.call("scene_to_sphere", x, z)
			if XaOH.lotus_at(spl.x, spl.y):
				return XaOH.LOTUS
		return pad if pad != "?" else base
	var Z := zones(x, z, y)
	var sl := float(Z["sl"])
	if sl > 0.8 or float(Z["wet"]) > 0.985:
		return base
	# (where the ground is drawn by the biomes' rules nothing takes root on their bare rock and their scree, as for the trees)
	if lie != null and KRand.unit(KRand.cell(SEED + 1427, int(floor(x / 2.0)), int(floor(z / 2.0)))) >= (lie.call("stand", x, z, y, 1.0 / sqrt(1.0 + sl * sl)) as Vector2).x:
		return ""
	var wc := _west_cluster(x, z, u, u2, Z)
	if wc != "?":
		return wc
	var gc := _gh_cluster(x, z, y, u, u2, Z)
	if gc != "?":
		return gc
	var ov := _opal_cluster(x, z, y, u, u2, Z, base)
	if ov != "?":
		return ov
	var ohc := _oh_cluster(x, z, y, u, u2, Z)
	if ohc != "?":
		return ohc
	if _too_cold(x, z, y, Z):
		return ""
	# (and the country's own undergrowth as thick as they have the place green: none on the Catch's dunes)
	if lie != null and not _country_green(x, z, y, Z):
		return ""
	var alpine := float(Z.get("alpine", 0.0))
	var subalpine := float(Z.get("subalpine", 0.0))
	var arid := float(Z.get("arid", 0.0))

	# the ranges' dwarf frost willow (stations/ranges, ET): creeping mats on the fell-field over the treeline, among the fell-field's
	# own floor plants (a share of them, and of the bare cells)
	if base != "xa_lotus" and base != "xa_boulder" and alpine > 0.3 and by_species.has("xa_dwarfwillow") and OS.get_environment("KRATOR_XA_STATIONS") != "0":
		if (u if base == "" else u2) < 0.12 * alpine * smoothstep(0.3, 0.7, Smp.vnoise2(x / 37.0, z / 37.0, 419)):
			return "xa_dwarfwillow"

	# Cold alpine / subnival cushion mats & hot arid halophyte coral drifts where base floor flora thins out
	if has_ext and (alpine > 0.32 or (subalpine > 0.45 and float(Z["crag"]) > 0.35)):
		var p_fc := (0.14 + 0.22 * smoothstep(0.30, 0.75, Smp.vnoise2(x / 42.0, z / 42.0, 353))) * maxf(alpine, subalpine * 0.85)
		if base == "" and u < p_fc:
			return "xa_frostcushion" if u2 < 0.78 else "xa_jewelbells"
		if base == "xa_garrigue" and u2 < 0.52:
			return "xa_frostcushion"
	var cold_st := float(Z.get("cold_steppe", 0.0))
	# the cool steppe's floor: cushions and the garrigue's tufts where the floor is bare (zones)
	if has_ext and cold_st > 0.4 and base == "" and sl < 0.6 and u < 0.10 * cold_st:
		return "xa_frostcushion" if u2 < 0.45 else "xa_garrigue"
	if has_ext and (arid > 0.32 or (float(Z["dry"]) > 0.45 and cold_st < 0.3)):
		var p_sc := (0.12 + 0.20 * smoothstep(0.32, 0.76, Smp.vnoise2(x / 46.0, z / 46.0, 367))) * maxf(arid, float(Z["dry"]) * 0.8)
		if base == "" and u < p_sc and sl < 0.52:
			return "xa_saltcoral"
		if base in ["xa_garrigue", "xa_blood"] and u2 < 0.36:
			return "xa_saltcoral"

	if base == "":
		return ""
	var hc := KRand.cell(SEED + 947, int(floor(x / 2.5)), int(floor(z / 2.5)))
	var drift := smoothstep(0.34, 0.68, Smp.vnoise2(x / 95.0, z / 95.0, 107))
	if KRand.unit(hc) > (0.11 + 0.17 * drift):
		return base
	var pick := KRand.unit(KRand.mix32(hc + 1))
	if base in ["xa_fern", "xa_giantfern", "xa_moss", "xa_cobra"]:
		return "xa_rainbowfern" if pick < 0.52 else ("xa_jewelbells" if pick < 0.84 else "xa_chalicebloom")
	if base == "xa_reed":
		return "xa_chalicebloom" if pick < 0.58 else "xa_jewelbells"
	# Vale flower drifts, blood grass & boxwood glades
	if pick < 0.38:
		return "xa_chalicebloom"
	if pick < 0.72:
		return "xa_rainbowfern"
	return "xa_jewelbells"


## THE TILES (P5 perf gate, 2026-12-07). The Vale's placer draws each prototype as one MultiMesh over the lattice's whole
## 3 km disc, so nothing was culled: every tree behind the eye was drawn, the hero ones in every shadow pass (the open meadow
## 43 fps on the RTX lane, 21 ms with the sward off). Here the far ("mid") prototypes, 260 m to 1.5 km, are cut into the four
## quadrants round the lattice's centre, each its own MultiMeshInstance3D with a tight box: the camera's frustum and the
## shadow cascades take only the quadrants they see. The near ones (hero trees to 260 m, the ground's clusters to 190 m) stay
## one node each. Not finer: every node on the foliage and bark shaders takes 16 slots of the instance-uniform buffer (65536),
## and 1 km tiles overflowed it in the meadow (some 3,700 flora nodes; an overflowing node draws nothing). The lattice, its
## hashes and its counts are the Vale's, unchanged
## --flora-untiled: the Vale's one MultiMesh a prototype, for an A/B in the perf gate
var UNTILED := OS.get_cmdline_user_args().has("--flora-untiled")
var tile_pools := {}                # "pkey" (near) or "pkey@q" (far, quadrant q) -> Array of MultiMeshInstance3D (one a part)
var plant_lod_bias := 1.0           # the scene's (xa_look.gd plant_lod_bias), set before setup()
var tile_boxes := {}                # the same keys -> AABB of its instances (padded by the prototype's height)


func _tile_pool(tkey: String, pkey: String) -> Array:
	if tile_pools.has(tkey):
		return tile_pools[tkey]
	var nodes := []
	var no_shadow := OS.get_cmdline_user_args().has("--flora-no-shadow")
	var ON := GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var OFF := GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# shadows: the near heroes' tiles (_compute: "@s<quadrant>") and the ground's boulders and stones. A near hero casts from
	# its mid prototype (the same tree at a third of the cards), drawn shadows-only beside the hero, which casts none: the
	# hero's leaf cards in the sun's cascades were what the meadow's frame could not afford (fill, 2026-12-07)
	var draws := [[pkey, OFF]]
	if pkey.begins_with("ug|oid_boulder") or pkey.begins_with("ug|oid_stones") or pkey.begins_with("ug|xa_boulder"):
		draws = [[pkey, OFF if no_shadow else ON]]
	elif tkey.contains("@s") and not no_shadow:
		var mid := pkey.left(pkey.length() - 1) + "1"
		draws = [[pkey, OFF], [mid, GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY]] if protos.has(mid) else [[pkey, ON]]
	var pi := 0
	for dr: Array in draws:
		for pt_v: Variant in ((protos.get(str(dr[0]), {}) as Dictionary).get("parts", []) as Array):
			var pt: Dictionary = pt_v
			var mmi := MultiMeshInstance3D.new()
			mmi.name = ("Flora_%s_%d" % [tkey.replace("|", "_").replace("@", "_").replace(",", "_"), pi]).validate_node_name()
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_colors = bool(pt.get("use_colors", false))
			mm.mesh = pt["mesh"]
			mm.instance_count = 0
			mmi.multimesh = mm
			mmi.material_override = pt["material"]
			mmi.cast_shadow = dr[1]
			mmi.lod_bias = plant_lod_bias
			add_child(mmi)
			nodes.append(mmi)
			pi += 1
	# the boulders' and stones' contact shade on the ground round them (krator/rock_contact_ao.gd, 2026-12-22): one more node in
	# the pool, filled with the same transforms by _apply, its box fitted to the prototype's parts
	if pkey.begins_with("ug|oid_boulder") or pkey.begins_with("ug|oid_stones") or pkey.begins_with("ug|xa_boulder"):
		var fr := AABB()
		var has_fr := false
		for pt_v: Variant in ((protos.get(pkey, {}) as Dictionary).get("parts", []) as Array):
			var pm: Variant = (pt_v as Dictionary).get("mesh")
			if pm is Mesh:
				var bb := (pm as Mesh).get_aabb()
				fr = bb if not has_fr else fr.merge(bb)
				has_fr = true
		if has_fr:
			var ao := RockAO.instance_for(fr, PackedFloat32Array(), ("FloraAO_%s" % tkey.replace("|", "_").replace("@", "_").replace(",", "_")).validate_node_name())
			if ao != null:
				add_child(ao)
				nodes.append(ao)
	tile_pools[tkey] = nodes
	return nodes


static func _xform_3d(arr: PackedFloat32Array, x: float, y: float, z: float, yaw: float, sxz: float, sy: float) -> void:
	var c := cos(yaw) * sxz
	var sn := sin(yaw) * sxz
	arr.append_array([c, 0.0, sn, x, 0.0, sy, 0.0, y, -sn, 0.0, c, z])


const EXCL_BIN := 8.0
const LOW_SKIRT_TREES := [
	"flamecypress", "topiary", "pitaya", "opuntia", "adenium", "violetplantain",
	"barrelfrill", "silverscrub", "hivelily", "frostlantern", "windbonsai", "royalmusa", "pagodabell",
]
var tree_excl_bins := {}


static func _excl_key(bx: int, bz: int) -> int:
	return ((bx + 65536) << 18) | ((bz + 65536) & 0x3FFFF)


static func _tree_excl_radii(sp: String, stage_name: String, sxz: float) -> Vector2:
	if sp == "flamecypress":
		var rc := clampf(sxz, 0.45, 1.45)
		return Vector2(maxf(2.15, 2.80 * rc), maxf(2.55, 3.25 * rc))
	if sp in LOW_SKIRT_TREES:
		var rl := clampf(sxz, 0.40, 1.40)
		return Vector2(maxf(1.45, 2.20 * rl), maxf(1.65, 2.45 * rl))
	if stage_name in ["seedling", "sapling"]:
		var rs := clampf(sxz, 0.25, 0.75)
		return Vector2(clampf(2.10 * rs, 0.85, 1.50), clampf(2.20 * rs, 0.90, 1.60))
	return Vector2(clampf(1.80 * sxz, 1.15, 2.75), clampf(1.25 * sxz, 0.85, 1.80))


static func _excl_blocked(bins: Dictionary, x: float, z: float, r_self: float, is_ug: bool) -> bool:
	var bx := floori(x / EXCL_BIN)
	var bz := floori(z / EXCL_BIN)
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			var k := _excl_key(bx + dx, bz + dz)
			if not bins.has(k):
				continue
			var arr: PackedFloat32Array = bins[k]
			var i := 0
			while i < arr.size():
				var ddx := x - arr[i]
				var ddz := z - arr[i + 1]
				var r_need := (arr[i + 3] if is_ug else arr[i + 2]) + r_self
				if ddx * ddx + ddz * ddz < r_need * r_need:
					return true
				i += 4
	return false


static func _excl_add(bins: Dictionary, x: float, z: float, r_vs_tree: float, r_vs_ug: float) -> void:
	var k := _excl_key(floori(x / EXCL_BIN), floori(z / EXCL_BIN))
	var arr: PackedFloat32Array = bins.get(k, PackedFloat32Array())
	arr.append_array([x, z, r_vs_tree, r_vs_ug])
	bins[k] = arr


func tree_overlap_at(x: float, z: float, r_pad: float, is_ug := true) -> bool:
	return _excl_blocked(tree_excl_bins, x, z, r_pad, is_ug)


func _append_staged_tree(out: Dictionary, excl_bins: Dictionary, sp: String, stage_name: String, d: float,
		x: float, y: float, z: float, yaw: float, u_var: float, u_sz: float, dist_boost: float, is_halo_kid := false) -> bool:
	if not by_species.has(sp):
		return false
	var rec: Dictionary = by_species[sp]
	var has_arch_stages := rec.has("stages") and not (rec["stages"] as Dictionary).is_empty()
	var pkey := ""
	var sxz := 1.0
	var sy := 1.0
	var sink := 0.10

	if has_arch_stages:
		# Architectural 5-stage species (XaOrientalFlora): full stage-specific 3D meshes inside XHERO_R (0..90 m),
		# then shared `mature_mid` with stage-specific 3D allometric crown/height ratios from 90 m to 1.5 km to save ~480 tile nodes.
		if d <= XHERO_R:
			pkey = XaOrientalFlora.pick_stage_key(by_species, sp, stage_name, true, u_var)
			var sc := lerpf(0.86, 1.15, u_sz)
			sxz = sc * (1.06 if stage_name == "veteran" else 1.0)
			sy = sc
			sink = 0.03 if stage_name == "seedling" else (0.06 if stage_name == "sapling" else 0.11)
		else:
			pkey = XaOrientalFlora.pick_stage_key(by_species, sp, "mature", false, u_var)
			match stage_name:
				"seedling":
					sy = lerpf(0.16, 0.26, u_sz); sxz = sy * 0.85; sink = 0.03
				"sapling":
					sy = lerpf(0.32, 0.48, u_sz); sxz = sy * 0.86; sink = 0.06
				"juvenile":
					sy = lerpf(0.56, 0.72, u_sz) * dist_boost; sxz = sy * 0.86; sink = 0.09
				"veteran":
					sy = lerpf(1.14, 1.38, u_sz) * dist_boost; sxz = sy * 1.14; sink = 0.14
				_:
					sy = lerpf(0.86, 1.14, u_sz) * dist_boost; sxz = sy; sink = 0.11
	else:
		# Native 38 Xanadu library species: full 3D hero prototypes inside XHERO_R across all 5 growth stages!
		var use_mid := d > HERO_R
		var keys: Array = rec.get("mid" if use_mid else "hero", [])
		if keys.is_empty():
			keys = rec.get("hero", [])
		if keys.is_empty():
			return false
		pkey = str(keys[int(u_var * keys.size()) % keys.size()])
		match stage_name:
			"seedling":
				sy = lerpf(0.14, 0.25, u_sz)
				sxz = sy * 0.84
				sink = 0.03
			"sapling":
				sy = lerpf(0.28, 0.46, u_sz)
				sxz = sy * 0.85
				sink = 0.06
			"juvenile":
				sy = lerpf(0.50, 0.68, u_sz) * dist_boost
				sxz = sy * 0.87
				sink = 0.08
			"veteran":
				sy = lerpf(1.10, 1.36, u_sz) * dist_boost
				sxz = sy * lerpf(1.08, 1.22, u_var)
				sink = 0.15
			_:
				sy = lerpf(0.74, 1.04, u_sz) * dist_boost
				sxz = sy * lerpf(0.96, 1.05, u_var)
				sink = 0.12

	if pkey == "":
		return false
	if rec.has("kin_scale"):
		var ks: Vector2 = rec["kin_scale"]
		sxz *= ks.x
		sy *= ks.y
		sink *= ks.y
	if SHRUB_VARY.has(sp):
		# THE SHRUBS' SIZES (the owner, 2026-12-09: "those near-mid bushes need work, or maybe we need more variety in the shrub
		# size"): the library's four prototypes of a low shrub stood as one dome size across the Oidong table. Each plant takes
		# its own size from its place (not the stage's draw), wide and skewed small, its spread apart from its height
		var hs := KRand.cell(SEED + 977, int(round(x * 4.0)), int(round(z * 4.0)))
		var r := SHRUB_VARY[sp] as Vector2
		var k := lerpf(r.x, r.y, pow(KRand.unit(hs), 1.6))
		sy *= k
		sxz *= k * lerpf(0.8, 1.25, KRand.unit(KRand.mix32(hs + 1)))
		sink *= k
	if d <= HERO_R + 24.0 or sp == "flamecypress":
		var er := _tree_excl_radii(sp, stage_name, sxz)
		# Primary 12 m-cell trees only yield on direct trunk/cone collision; halo saplings respect full crown-skirt clearance
		var check_r := er.x if is_halo_kid else (er.x * 0.42)
		if _excl_blocked(excl_bins, x, z, check_r, false):
			return false
		_excl_add(excl_bins, x, z, er.x if is_halo_kid else (er.x * 0.72), er.y)
	if not out.has(pkey):
		out[pkey] = PackedFloat32Array()
	_xform_3d(out[pkey], x, y - sink, z, yaw, sxz, sy)
	return true


const FAR_RING_R := 660.0
const FAR_CACHE_INNER := 420.0
const FAR_CACHE_DRIFT := 240.0
var _far_cache_centre := Vector2(INF, INF)
var _far_cache_r := 0.0
var _far_cache_cells: Array = []


func _ensure_far_tree_cache(centre: Vector2, eff_tree_r: float) -> void:
	if eff_tree_r <= FAR_RING_R:
		_far_cache_centre = centre
		_far_cache_r = eff_tree_r
		_far_cache_cells = []
		return
	if _far_cache_centre.x != INF and _far_cache_r == eff_tree_r and centre.distance_to(_far_cache_centre) <= FAR_CACHE_DRIFT:
		return
	var cells: Array = []
	var old_lod := Swap.old_tree_lod()
	var max_fc := eff_tree_r + FAR_CACHE_DRIFT + 20.0
	var half_fc := int(ceil(max_fc / TREE_CELL))
	var ci := int(floor(centre.x / TREE_CELL))
	var cj := int(floor(centre.y / TREE_CELL))
	var check_riv := region != null and region.has_method("in_river") and not OS.get_cmdline_user_args().has("--flora-in-rivers")
	for j in range(cj - half_fc, cj + half_fc + 1):
		for i in range(ci - half_fc, ci + half_fc + 1):
			var h := KRand.cell(SEED + 3, i, j)
			var x := (float(i) + 0.1 + 0.8 * KRand.unit(h)) * TREE_CELL
			var z := (float(j) + 0.1 + 0.8 * KRand.unit(KRand.mix32(h + 1))) * TREE_CELL
			var d_fc := Vector2(x - centre.x, z - centre.y).length()
			if d_fc < FAR_CACHE_INNER or d_fc > max_fc:
				continue
			var d_min := maxf(0.0, d_fc - FAR_CACHE_DRIFT)
			var keep_max := (1.0 - 0.66 * smoothstep(HERO_R, TREE_R, d_min)) if old_lod else (1.0 - 0.24 * smoothstep(HERO_R, 1200.0, d_min) - 0.56 * smoothstep(1200.0, eff_tree_r, d_min))
			if KRand.unit(KRand.mix32(h + 2)) > keep_max:
				continue
			var y := float(ground.call("height_at", x, z))
			_stand = stand_at(x, z) if stands_on else 0
			var u_here := KRand.unit(KRand.mix32(h + 3))
			var sp := _tree_species(x, z, y, (gathered(x, z, u_here) if stands_on else u_here) / _thick(), _kind(0, KRand.unit(KRand.mix32(h + 4))))
			_stand = 0
			if sp == "" or not by_species.has(sp):
				continue
			if check_riv and bool(region.call("in_river", x, z, RIV_PAD)):
				continue
			cells.append([x, y, z, h, sp])
	_far_cache_centre = centre
	_far_cache_r = eff_tree_r
	_far_cache_cells = cells


## Multi-stage lattice across all 5 botanical stages of growth (`seedling`, `sapling`, `juvenile`, `mature`, `veteran`)
## plus conspecific seed-parent dispersal halos around near-camera mature & veteran elders, with spatial footprint exclusion
## so zero saplings, shrubs, or neighboring trees spawn inside flamecypress cones or tree trunks.
func _compute_staged_lattice(centre: Vector2) -> Dictionary:
	var out := {}
	var excl_bins := {}
	var stg_n := {"seedling": 0, "sapling": 0, "juvenile": 0, "mature": 0, "veteran": 0}
	var n := {"trees": 0, "clusters": 0, "planted": 0}
	var opal_tally := {}            # Opal Valley's species placed in this lattice (the audit's: xa_opal.gd)
	var gh_tally := {}              # God's Hearth's (xa_godshearth.gd)
	var oh_tally := {}              # Oidong's and the High Rift's (xa_oh.gd)

	var eff_tree_r := tree_r()
	var old_lod := Swap.old_tree_lod()
	_ensure_far_tree_cache(centre, eff_tree_r)
	var near_scan_r := minf(eff_tree_r, FAR_CACHE_INNER if centre.distance_squared_to(_far_cache_centre) < 1e-4 else FAR_RING_R)

	# 1. Town/hamlet planted stand-ins
	for e_v: Variant in planted:
		var e: Array = e_v
		var x := float(e[0])
		var z := float(e[2])
		var d := Vector2(x - centre.x, z - centre.y).length()
		var kind := str(e[3])
		var list: Array = _plant_map().get(kind, [])
		if list.is_empty() or d > (UG_R if kind == "flowers" else eff_tree_r):
			continue
		var hp := KRand.cell(SEED + 41, int(round(x * 8.0)), int(round(z * 8.0)))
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
		var s := 0.55 + 0.2 * KRand.unit(KRand.mix32(hp + 6))
		if kind != "flowers":
			s = clampf(float(e[4]) * (1.1 + 0.25 * KRand.unit(KRand.mix32(hp + 6))) / maxf(float((protos[pkey] as Dictionary)["H"]), 1.0), 0.22, 1.25)
			var er_p := _tree_excl_radii(sp, "mature", s)
			_excl_add(excl_bins, x, z, er_p.x, er_p.y)
		elif _excl_blocked(excl_bins, x, z, 0.55 * s, true):
			continue
		if not out.has(pkey):
			out[pkey] = PackedFloat32Array()
		_xform(out[pkey], x, float(e[1]) - (0.04 if kind == "flowers" else 0.1), z, TAU * KRand.unit(KRand.mix32(hp + 7)), s)
		n["planted"] += 1

	# 2a. Active near/mid ring (0..700 m) across all 5 growth stages (~13,700 cells -> <35 ms every 24 m!)
	var halo_parents: Array = []
	var half := int(ceil(near_scan_r / TREE_CELL))
	var ci := int(floor(centre.x / TREE_CELL))
	var cj := int(floor(centre.y / TREE_CELL))
	for j in range(cj - half, cj + half + 1):
		for i in range(ci - half, ci + half + 1):
			var h := KRand.cell(SEED + 3, i, j)
			var x := (float(i) + 0.1 + 0.8 * KRand.unit(h)) * TREE_CELL
			var z := (float(j) + 0.1 + 0.8 * KRand.unit(KRand.mix32(h + 1))) * TREE_CELL
			var d := Vector2(x - centre.x, z - centre.y).length()
			if d > near_scan_r:
				continue
			var keep := (1.0 - 0.66 * smoothstep(HERO_R, TREE_R, d)) if old_lod else (1.0 - 0.24 * smoothstep(HERO_R, 1200.0, d) - 0.56 * smoothstep(1200.0, eff_tree_r, d))
			if KRand.unit(KRand.mix32(h + 2)) > keep:
				continue
			var y := float(ground.call("height_at", x, z))
			_stand = stand_at(x, z) if stands_on else 0
			var u_here := KRand.unit(KRand.mix32(h + 3))
			var sp := _tree_species(x, z, y, (gathered(x, z, u_here) if stands_on else u_here) / _thick(), _kind(0, KRand.unit(KRand.mix32(h + 4))))
			_stand = 0
			if sp == "" or not by_species.has(sp):
				continue

			var u_stg := KRand.unit(KRand.mix32(h + 11))
			var u_var := KRand.unit(KRand.mix32(h + 5))
			var u_sz := KRand.unit(KRand.mix32(h + 6))
			var yaw := TAU * KRand.unit(KRand.mix32(h + 7))
			var dist_boost := (1.0 + 0.18 * smoothstep(HERO_R, TREE_R, d)) if old_lod else (1.0 + 0.28 * smoothstep(HERO_R, eff_tree_r, d))

			var stage_name := "mature"
			var climax_w := 0.0
			if d <= 220.0:
				var Zc := zones(x, z, y)
				climax_w = clampf(float(Zc["forest"]) + float(Zc["cloud"]) * 0.8, 0.0, 1.0)
				var p_seed := lerpf(0.11, 0.05, climax_w) if d <= 135.0 else 0.0
				var p_sap := p_seed + lerpf(0.16, 0.09, climax_w)
				var p_juv := p_sap + lerpf(0.21, 0.18, climax_w)
				var p_mat := p_juv + lerpf(0.36, 0.44, climax_w)
				if u_stg < p_seed:
					stage_name = "seedling"
				elif u_stg < p_sap:
					stage_name = "sapling"
				elif u_stg < p_juv:
					stage_name = "juvenile"
				elif u_stg < p_mat:
					stage_name = "mature"
				else:
					stage_name = "veteran"
			else:
				# Beyond 220 m sub-meter seedlings would be <1.5 px; draw sub-canopy juveniles, mature canopy & tall veterans
				stage_name = "juvenile" if u_stg < 0.18 else ("veteran" if u_stg > 0.78 else "mature")

			if _append_staged_tree(out, excl_bins, sp, stage_name, d, x, y, z, yaw, u_var, u_sz, dist_boost, false):
				n["trees"] += 1
				stg_n[stage_name] = int(stg_n[stage_name]) + 1
				if XaOpal.TREE_SPECIES.has(sp):
					opal_tally[sp] = int(opal_tally.get(sp, 0)) + 1
				elif XaGH.GhHearthFlora.TREE_SPECIES.has(sp):
					gh_tally[sp] = int(gh_tally.get(sp, 0)) + 1
				elif XaOH.OhFlora.WOODY_SPECIES.has(sp):
					oh_tally[sp] = int(oh_tally.get(sp, 0)) + 1
				if d <= HERO_R and stage_name in ["mature", "veteran"]:
					halo_parents.append([h, sp, stage_name, x, z, climax_w])

	# 2b. Seed-parent dispersal halos: placed AFTER all primary trees so halo saplings never evict primary trees!
	for hp_v: Variant in halo_parents:
		var hp_rec: Array = hp_v
		var h_p := int(hp_rec[0])
		var sp_p := str(hp_rec[1])
		var stg_p := str(hp_rec[2])
		var x_p := float(hp_rec[3])
		var z_p := float(hp_rec[4])
		var cw_p := float(hp_rec[5])
		var p_halo := (0.40 if stg_p == "veteran" else 0.26) * (1.0 - 0.55 * cw_p)
		var max_kids := 2 if (stg_p == "veteran" and KRand.unit(KRand.mix32(h_p + 13)) < 0.42) else 1
		if KRand.unit(KRand.mix32(h_p + 12)) < p_halo:
			for ki in max_kids:
				var hk := KRand.mix32(h_p + 17 + ki * 23)
				var base_az := KRand.unit(hk) * TAU
				var base_dist := lerpf(4.2, 8.2, KRand.unit(KRand.mix32(hk + 1)))
				var kid_stg := "seedling" if KRand.unit(KRand.mix32(hk + 2)) < 0.58 else "sapling"
				for attempt in 3:
					var r_az := base_az + float(attempt) * 2.399963
					var r_dist := base_dist + float(attempt) * 0.75
					var rx := x_p + cos(r_az) * r_dist
					var rz := z_p + sin(r_az) * r_dist
					if Vector2(rx, rz).length() < CITY_R or _in_house(rx, rz, 0.0):
						continue
					if not (ground.call("lake_at", rx, rz) as Dictionary).is_empty():
						continue
					var ry := float(ground.call("height_at", rx, rz))
					if _slope(rx, rz, ry) > 0.62 or float(ground.call("wet_at", rx, rz)) > 0.98:
						continue
					var rd := Vector2(rx - centre.x, rz - centre.y).length()
					if _append_staged_tree(out, excl_bins, sp_p, kid_stg, rd, rx, ry, rz,
							KRand.unit(KRand.mix32(hk + 3)) * TAU,
							KRand.unit(KRand.mix32(hk + 4)),
							KRand.unit(KRand.mix32(hk + 5)), 1.0, true):
						n["trees"] += 1
						stg_n[kid_stg] = int(stg_n[kid_stg]) + 1
						break

	# 3. Ground clusters across young sprout tufts (0.48..0.72), establishing clumps (0.80..1.08), and mature colonies (1.12..1.42)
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
			var u_cg := KRand.unit(KRand.mix32(h + 6))
			var sc_c := lerpf(0.48, 0.74, u_cg / 0.28) if u_cg < 0.28 else (lerpf(0.78, 1.10, (u_cg - 0.28) / 0.46) if u_cg < 0.74 else lerpf(1.12, 1.42, (u_cg - 0.74) / 0.26))
			# the Opal stations' floor species keep their pages' own size (their instances' median scale), a narrower spread
			if (by_species[sp] as Dictionary).has("ug_scale"):
				sc_c = float(by_species[sp]["ug_scale"]) * lerpf(0.8, 1.2, u_cg)
			# the jewel-bell mushrooms at a little over half size (the owner, 2026-12-16: "less rough if they were smaller")
			if sp == "xa_jewelbells":
				sc_c *= 0.55
			var r_ug_pad := 0.45 * sc_c if sp == "xa_boulder" else (0.72 * sc_c)
			if _excl_blocked(excl_bins, x, z, r_ug_pad, true):
				continue
			var pkey: String = keys[int(KRand.unit(KRand.mix32(h + 5)) * keys.size()) % keys.size()]
			if not out.has(pkey):
				out[pkey] = PackedFloat32Array()
			if sp.begins_with("op") or sp.begins_with("ov_"):
				opal_tally[sp] = int(opal_tally.get(sp, 0)) + 1
			elif sp.begins_with("gh_"):
				gh_tally[sp] = int(gh_tally.get(sp, 0)) + 1
			elif XaOH.OhFlora.UNDERSTORY_SPECIES.has(sp):
				oh_tally[sp] = int(oh_tally.get(sp, 0)) + 1
			_xform(out[pkey], x, _cluster_y(sp, x, z, y), z, TAU * KRand.unit(KRand.mix32(h + 7)), sc_c)
			if not (sp in FLAT_UG or sp == XaOH.LOTUS):
				_lay(out[pkey], float((protos[pkey] as Dictionary).get("crown_r", 1.0)) * sc_c)
			n["clusters"] += 1

	# Filter river overlaps on the near/mid active instances once, then append pre-river-filtered cached far apron (>700 m)
	var dropped_near := _drop_in_river(out)
	if eff_tree_r > near_scan_r:
		for fc_v: Variant in _far_cache_cells:
			var fc_rec: Array = fc_v
			var fx := float(fc_rec[0])
			var fy := float(fc_rec[1])
			var fz := float(fc_rec[2])
			var fd := Vector2(fx - centre.x, fz - centre.y).length()
			if fd <= near_scan_r or fd > eff_tree_r:
				continue
			var fh := int(fc_rec[3])
			var fkeep := (1.0 - 0.66 * smoothstep(HERO_R, TREE_R, fd)) if old_lod else (1.0 - 0.24 * smoothstep(HERO_R, 1200.0, fd) - 0.56 * smoothstep(1200.0, eff_tree_r, fd))
			if KRand.unit(KRand.mix32(fh + 2)) > fkeep:
				continue
			var fsp := str(fc_rec[4])
			var fu_stg := KRand.unit(KRand.mix32(fh + 11))
			var fstg := "juvenile" if fu_stg < 0.18 else ("veteran" if fu_stg > 0.78 else "mature")
			var fboost := (1.0 + 0.18 * smoothstep(HERO_R, TREE_R, fd)) if old_lod else (1.0 + 0.28 * smoothstep(HERO_R, eff_tree_r, fd))
			if _append_staged_tree(out, excl_bins, fsp, fstg, fd, fx, fy, fz,
					TAU * KRand.unit(KRand.mix32(fh + 7)),
					KRand.unit(KRand.mix32(fh + 5)),
					KRand.unit(KRand.mix32(fh + 6)), fboost, false):
				n["trees"] += 1
				stg_n[fstg] = int(stg_n[fstg]) + 1
				if XaOpal.TREE_SPECIES.has(fsp):
					opal_tally[fsp] = int(opal_tally.get(fsp, 0)) + 1
				elif XaGH.GhHearthFlora.TREE_SPECIES.has(fsp):
					gh_tally[fsp] = int(gh_tally.get(fsp, 0)) + 1
				elif XaOH.OhFlora.WOODY_SPECIES.has(fsp):
					oh_tally[fsp] = int(oh_tally.get(fsp, 0)) + 1
	return {"centre": centre, "pools": out, "n": n, "stages": stg_n, "opal": opal_tally, "gh": gh_tally, "oh": oh_tally, "excl_bins": excl_bins, "in_river": dropped_near, "river_done": true}


## THE FEET ON THE SLOPE (2026-12-22 and 2026-12-26). A cluster is two to ten metres of plants and was laid level: on a hillside half of it hung in the
## air, and a moss bed or a fern's mat stood out of the hill as a sheet. The last one in a pool's buffer is leaned with the ground under its four sides,
## read as far out as it reaches: a shear and not a turn (the X and Z columns get the ground's rise and nothing else changes), so what lies flat lies on
## the slope, the feet follow it and what stands upright stays upright. The pads on the water stay level; a boulder is not bent. r: how far it reaches
## from its middle
const FLAT_UG := ["xa_boulder", "xa_lotus", "oppad"]


func _lay(a: PackedFloat32Array, r: float) -> void:
	var n := a.size() - 12
	var x := a[n + 3]
	var z := a[n + 11]
	var e := maxf(0.5, 0.6 * r)
	var w := float(ground.call("height_at", x - e, z))
	var o := float(ground.call("height_at", x + e, z))
	var b := float(ground.call("height_at", x, z - e))
	var f := float(ground.call("height_at", x, z + e))
	var gx := clampf((o - w) / (2.0 * e), -LEAN_MOST, LEAN_MOST)
	var gz := clampf((f - b) / (2.0 * e), -LEAN_MOST, LEAN_MOST)
	a[n + 4] = gx * a[n] + gz * a[n + 8]
	a[n + 6] = gx * a[n + 2] + gz * a[n + 10]
	a[n + 7] = minf(a[n + 7], (w + o + b + f) * 0.25 - 0.04)


const LEAN_MOST := 1.1              # the steepest a cluster is leaned, metres up a metre along (none is laid past .8 at its middle)


## OUT OF THE RIVERS (2026-12-15): the lattices keep out of lakes and the baked wet field's wettest cells, but the drawn rivers
## are carved where that 32 m grid does not see them, and widened by their flow (xa_region_ground.river_widths): trees, flowers
## and stones stood in the water. Every placed instance whose foot lies in a carved river's water or within RIV_PAD m of its edge
## is dropped here, whichever pass placed it; the lotus pads float on the lakes and keep their places. Returns the count
const RIV_PAD := 0.6


func _drop_in_river(P: Dictionary) -> int:
	if region == null or not region.has_method("in_river") or OS.get_cmdline_user_args().has("--flora-in-rivers"):
		return 0
	var dropped := 0
	for pkey: String in P.keys():
		if pkey.contains("lotus") or pkey.contains("oppad"):
			continue
		var buf: PackedFloat32Array = P[pkey]
		var keep := PackedFloat32Array()
		var nk := 0
		for k in int(buf.size() / 12):
			if bool(region.call("in_river", buf[k * 12 + 3], buf[k * 12 + 11], RIV_PAD)):
				dropped += 1
				continue
			if keep.is_empty():
				keep.resize(buf.size())
			for q in 12:
				keep[nk * 12 + q] = buf[k * 12 + q]
			nk += 1
		if nk * 12 != buf.size():
			keep.resize(nk * 12)
			P[pkey] = keep
	return dropped


## the Vale's lattice, then (still on the worker) each prototype's buffer split by tile: R["tiles"], tkey -> [pkey, buffer, box]
func _compute(centre: Vector2) -> Dictionary:
	var R: Dictionary = super._compute(centre) if OS.get_environment("KRATOR_XA_PASS") == "0" else _compute_staged_lattice(centre)
	if not bool(R.get("river_done", false)):
		R["in_river"] = _drop_in_river(R["pools"])
	if UNTILED:
		return R
	var P: Dictionary = R["pools"]
	var T := {}
	for pkey: String in P.keys():
		var buf: PackedFloat32Array = P[pkey]
		var H := float((protos.get(pkey, {}) as Dictionary).get("H", 20.0))
		# the hero prototypes (to HERO_R), near orientalist seedlings/saplings (to XHERO_R), and ground clusters (to UG_R) stand round the eye: one node each
		var is_near_seed := pkey.contains("|s0|") or pkey.contains("|s1|")
		var near := pkey.ends_with("|2") or pkey.begins_with("ug|") or is_near_seed
		var mid_key := pkey.left(pkey.length() - 1) + "1" if pkey.ends_with("|2") else ""
		if mid_key != "" and not protos.has(mid_key):
			mid_key = ""
		for k in int(buf.size() / 12):
			var x := buf[k * 12 + 3]
			var y := buf[k * 12 + 7]
			var z := buf[k * 12 + 11]
			var sy_inst := absf(buf[k * 12 + 5])
			var sxz_inst := sqrt(buf[k * 12 + 0] * buf[k * 12 + 0] + buf[k * 12 + 2] * buf[k * 12 + 2])
			var reach := H * maxf(0.15, maxf(sy_inst, sxz_inst)) * 1.65 + 2.5
			var low := 2.0 + (absf(buf[k * 12 + 4]) + absf(buf[k * 12 + 6])) * 5.0   # a cluster on a slope reaches down it
			var tkey := pkey
			var draw := pkey
			var quad := (1 if x >= centre.x else 0) + (2 if z >= centre.y else 0)
			var d := Vector2(x, z).distance_to(centre)
			if not near:
				tkey = ("%s@h%d" if d <= XHERO_R else "%s@%d") % [pkey, quad]
				# KLPLANT's far tier: past IMP_R a swapped mid tree draws as its impostor, in the impostor's own tile
				if not lplant_far.is_empty():
					draw = Swap.far_key(lplant_far, pkey, d)
					if draw != pkey:
						tkey = "%s@%d" % [draw, quad]
			elif mid_key != "" and d > XHERO_R:
				draw = mid_key
				tkey = "%s@h%d" % [mid_key, quad]
			elif pkey.ends_with("|2") and d <= SHADOW_R:
				tkey = "%s@s%d" % [pkey, quad]
			elif undergrown and d > Undergrowth.FAR and protos.has(pkey + "|far"):
				draw = pkey + "|far"
				tkey = draw
			if not T.has(tkey):
				T[tkey] = [draw, [], AABB(Vector3(x, y, z), Vector3.ZERO)]
			var e: Array = T[tkey]
			(e[1] as Array).append([buf, k])
			var under := maxf(low, reach) if undergrown and pkey.begins_with("ug|") else low      # (a wide one leaned with the slope reaches down as far as out)
			e[2] = (e[2] as AABB).merge(AABB(Vector3(x - reach, y - under, z - reach), Vector3(2.0 * reach, reach + under + low, 2.0 * reach)))
	# each tile's buffer filled once from its [src_buf, index] pairs
	for tkey: String in T.keys():
		var e: Array = T[tkey]
		var pairs: Array = e[1]
		var out := PackedFloat32Array()
		out.resize(pairs.size() * 12)
		for n in pairs.size():
			var pr_entry: Array = pairs[n]
			var src: PackedFloat32Array = pr_entry[0]
			var k := int(pr_entry[1])
			for q in 12:
				out[n * 12 + q] = src[k * 12 + q]
		T[tkey] = [e[0], out, e[2]]
	R["tiles"] = T
	return R


func _apply(R: Dictionary) -> void:
	tree_excl_bins = R.get("excl_bins", {})
	if UNTILED:
		super._apply(R)
		return
	_centre = R["centre"]
	var T: Dictionary = R["tiles"]
	# a tile the lattice left is freed, never hidden: a hidden node still holds its 16 slots of the instance-uniform buffer
	for tkey: String in tile_pools.keys():
		if not T.has(tkey):
			for mmi_v: Variant in (tile_pools[tkey] as Array):
				(mmi_v as MultiMeshInstance3D).queue_free()
			tile_pools.erase(tkey)
			tile_boxes.erase(tkey)
	for tkey: String in T.keys():
		var e: Array = T[tkey]
		var buf: PackedFloat32Array = e[1]
		var cnt := int(buf.size() / 12)
		tile_boxes[tkey] = e[2]
		for mmi_v: Variant in _tile_pool(tkey, str(e[0])):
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
			mmi.custom_aabb = e[2]
			mmi.visible = cnt > 0
	# KRATOR_XA_LIB_DUMP: the lattice as applied (each tile's prototype, its count and its buffer's hash), appended a line a tile
	if OS.get_environment("KRATOR_XA_LIB_DUMP") != "":
		var tl: PackedStringArray = ["centre %s n %s" % [str(R["centre"]), str(R["n"])]]
		var tks: Array = T.keys()
		tks.sort()
		for tkey: String in tks:
			var e2: Array = T[tkey]
			tl.append("%s %s %d %s" % [tkey, str(e2[0]), int((e2[1] as PackedFloat32Array).size() / 12),
				str(hash(e2[1]))])
		var fl := FileAccess.open("%s-lattice.txt" % OS.get_environment("KRATOR_XA_LIB_DUMP"),
			FileAccess.READ_WRITE if FileAccess.file_exists("%s-lattice.txt" % OS.get_environment("KRATOR_XA_LIB_DUMP")) else FileAccess.WRITE)
		if fl != null:
			fl.seek_end()
			fl.store_string("\n".join(tl) + "\n----\n")
			fl.close()
	counts["trees"] = int((R["n"] as Dictionary)["trees"])
	counts["clusters"] = int((R["n"] as Dictionary)["clusters"])
	counts["planted"] = int((R["n"] as Dictionary).get("planted", 0))
	if R.has("stages"):
		counts["stages"] = R["stages"]
	counts["opal"] = R.get("opal", {})
	counts["gh"] = R.get("gh", {})
	counts["oh"] = R.get("oh", {})
	ready_once = true


## the main thread's time in this node's _process last frame, and in its parts (the perf gate reads it after a jump)
var process_us := {}


func _process(_dt: float) -> void:
	var t0 := Time.get_ticks_usec()
	_process_parts()
	if has_meta("perf_stall_us"):   # the perf gate's negative only (tests/xanadu_open_perf.gd --flora-stall-test)
		while Time.get_ticks_usec() - t0 < int(get_meta("perf_stall_us")):
			pass
	process_us["all"] = Time.get_ticks_usec() - t0


func _process_parts() -> void:
	var KW := preload("res://krator/kworkers.gd")
	if _lib_task != -1:
		if KW.pump(_lib_task):
			_adopt_lib()
		return
	if _task != -1:
		if WorkerThreadPool.is_task_completed(_task):
			WorkerThreadPool.wait_for_task_completion(_task)
			_task = -1
			_apply(_res)
		return
	if _oh_task != -1 and KW.pump(_oh_task):
		_merge_oh()
	if not _rift_lend.is_empty() and lib_ok:
		_merge_rift()
	if cam == null or region == null or not lib_ok:
		return
	var c := _eye()
	if _centre.x == INF or c.distance_to(_centre) > XMOVE:
		_request(c)


## Oidong's and the High Rift's library, built on its worker, joins the placer's: only here, with no lattice in flight (a
## lattice reads protos and by_species on its worker), and the lattice asked for again so it draws them
func _merge_oh() -> void:
	preload("res://krator/kworkers.gd").join(_oh_task)
	_oh_task = -1
	if _oh_lib.is_empty():
		return
	var t0 := Time.get_ticks_usec()
	var oh_protos: Dictionary = _oh_lib["protos"]
	var oh_lp_st: Dictionary = _oh_lib.get("lplant_stats", {})
	var oh_lp_ms := int(_oh_lib.get("lplant_ms", 0))
	if not oh_lp_st.is_empty():
		var oh_far: Dictionary = oh_lp_st.get("far", {})
		if not oh_far.is_empty():
			lplant_far.merge(oh_far, true)
	protos.merge(oh_protos, true)
	by_species.merge(_oh_lib["by_species"] as Dictionary, true)
	if undergrown and not _ug_grown.is_empty():
		var ug_st: Dictionary = Undergrowth.adopt(protos, by_species, _ug_grown)
		print("xa_flora: and Oidong's and the High Rift's low plants out of real leaves: %d kinds, %d prototypes" % [ug_st["kinds"], ug_st["protos"]])
	_ug_grown = {}
	var st: Dictionary = _oh_lib["stats"]
	if not oh_lp_st.is_empty():
		st["lplant"] = oh_lp_st
		print("xa_flora: lplant oidong/highrift: %d prototypes of %d species, %d triangles (old %d), in %d ms on worker, %d far impostors" % [oh_lp_st["protos"], oh_lp_st["species"], oh_lp_st["tris"], oh_lp_st["kit_tris"], oh_lp_ms, (oh_lp_st.get("far", {}) as Dictionary).size()])
	st["merge_us"] = Time.get_ticks_usec() - t0
	st["worker"] = true
	_oh_lib = {}
	oh_stats = st
	_far_cache_centre = Vector2(INF, INF)
	_centre = Vector2(INF, INF)
	print("xa_flora: Oidong & High Rift: %d prototypes (%d species in %d stages, %d vertices) in %d ms on a worker, merged in %d us" % [st["protos"], st["species"], st["stages"], st["vertices"], st["ms"], st["merge_us"]])


func _exit_tree() -> void:
	RenderingServer.global_shader_parameter_set("atm_snowline", 99999.0)
	if _lib_task != -1:
		preload("res://krator/kworkers.gd").join(_lib_task, "xa_flora library read")
		_lib_task = -1
	if _oh_task != -1:
		preload("res://krator/kworkers.gd").join(_oh_task, "xa_flora Oidong library")
		_oh_task = -1
	if _dream_air != null and is_instance_valid(_dream_air):
		_dream_air.queue_free()
		_dream_air = null
	super._exit_tree()
