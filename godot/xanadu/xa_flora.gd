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

const SHRUB_VARY := {"hivelily": Vector2(0.45, 1.5), "silverscrub": Vector2(0.5, 1.4), "adenium": Vector2(0.6, 1.3)}
const TRAIL_CLEAR := 5.0            # metres either side of a trail's line kept clear of trees and clusters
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
const XHERO_R := 90.0               # past this a hero tree draws as its mid prototype (ov_flora's 260 m cost the meadow ~2 ms
                                    # of leaves once the crowns were whole; the Oidong scenes keep theirs)
const XMOVE := 50.0                 # the eye's move that recomputes the lattice (ov_flora's 220 m left the shadowed heroes behind)

const XaMaquis := preload("res://xanadu/xa_maquis.gd")
const XaGH := preload("res://xanadu/xa_godshearth.gd")
const XaOH := preload("res://xanadu/xa_oh.gd")
## THE UPLANDS' MAQUIS (xanadu/xa_maquis.gd): the kit's plantDry mix on the dry zone's clusters, as the kit draws its share
## of each (the library's tuft 14 + 8 of the kit's grasses, its blood grass 10, the four shrubs 8, 8, 8 and 6 of 100, the
## limestone 7): every cluster cell of the zone planted, the maquis gathered where the patch field is up (its mounds stand
## in drifts, the tufts between them), so the ground reads as the station's garrigue, not bare tufts
const MAQUIS := [["xa_lavender", 0.08], ["xa_broom", 0.08], ["xa_cistus", 0.08], ["xa_rosemary", 0.06]]
var maquis_on := true

var region: RefCounted = null
var towns_r: Array = []             # [x, z, core r, footprint r] in the scene frame
var trail_bins := {}                # Vector2i (TRAIL_BIN cells, scene frame) -> true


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
	_keep_outs()
	# THE LIBRARY ON A WORKER (2.7 s warm from the cook's cache, 12 s cold: krator/cook.gd), so the scene opens at once and the
	# plants stand when it is read. The read needs the main thread's frames (a join from the main thread deadlocks it), so it
	# fills a helper of this script, never this node: nothing joins it, and a scene closed mid-read leaves only the helper
	if not FileAccess.file_exists(_lib_dir() + "protos.json") and not FileAccess.file_exists(_lib_dir() + "flora/protos.json"):
		push_warning("flora: no library at %s" % _lib_dir())
		return false
	var h: Node3D = (get_script() as GDScript).new()
	h.set("kit", kit)
	_lib_helper = h
	_lib_task = WorkerThreadPool.add_task(func() -> void:
		var t0 := Time.get_ticks_msec()
		h.set("lib_ok", h.call("_load_lib"))
		if bool(h.get("lib_ok")):
			h.call("_prune_foreign_protos")
			var skip_w := OS.get_environment("KRATOR_XA_SKIP").split(",", false)
			if OS.get_environment("KRATOR_XA_PASS") != "0":
				if not skip_w.has("soft"):
					h.call("_soften_lib")
				if not skip_w.has("trumpet"):
					h.call("_upgrade_trumpets", not skip_w.has("libtex"))
				h.call("_stretch_ribbons", not skip_w.has("libtex"))
				h.call("_upgrade_crowns", not skip_w.has("libtex") and not skip_w.has("libleaf"))
				if not skip_w.has("oriental"):
					h.set("oriental_stats", XaOrientalFlora.build_prototypes(h.get("protos"), h.get("by_species")))
				if not skip_w.has("stations"):
					h.set("station_stats", XaStationFlora.build_prototypes(h.get("protos"), h.get("by_species")))
					h.call("_add_kin")
				if not skip_w.has("opal") and XaOpal.load_mask():
					h.set("opal_stats", XaOpal.build_protos(h.get("protos"), h.get("by_species")))
				if not skip_w.has("gh") and XaGH.load_mask():
					h.set("gh_stats", XaGH.build_protos(h.get("protos"), h.get("by_species")))
		h.set("lib_ms", Time.get_ticks_msec() - t0))
	return true


var lib_ok := false                 # the library read
var lib_ms := -1
var _lib_task := -1
var _lib_helper: Node3D = null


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


## the helper's read done: its prototypes are this node's, and the first lattice is asked for
func _adopt_lib() -> void:
	WorkerThreadPool.wait_for_task_completion(_lib_task)
	_lib_task = -1
	lib_ok = bool(_lib_helper.get("lib_ok"))
	lib_ms = int(_lib_helper.get("lib_ms"))
	protos = _lib_helper.get("protos")
	by_species = _lib_helper.get("by_species")
	soft_stats = _lib_helper.get("soft_stats")
	trumpet_stats = _lib_helper.get("trumpet_stats")
	ribbon_stats = _lib_helper.get("ribbon_stats")
	crown_stats = _lib_helper.get("crown_stats")
	oriental_stats = _lib_helper.get("oriental_stats")
	station_stats = _lib_helper.get("station_stats")
	opal_stats = _lib_helper.get("opal_stats")
	gh_stats = _lib_helper.get("gh_stats")
	if not gh_stats.is_empty():
		print("xa_flora: God's Hearth: %d prototypes (%d species in %d stages) in %d ms" % [gh_stats["protos"], gh_stats["species"], gh_stats["stages"], gh_stats["ms"]])
	if not opal_stats.is_empty():
		print("xa_flora: Opal Valley: %d prototypes (%d native species, %d floor species, %d features) in %d ms" % [opal_stats["protos"], opal_stats["native"], opal_stats["floor"], opal_stats["features"], opal_stats["ms"]])
	if not station_stats.is_empty():
		print("xa_flora: built %d station-species prototypes (%d species) and %d kin in %d ms" % [station_stats["protos"], station_stats["species"], station_stats.get("kin", 0), station_stats["ms"]])
	if not soft_stats.is_empty():
		print("xa_flora: softened %d solid/bark meshes (%d vertices) in %d ms" % [soft_stats["meshes"], soft_stats["vertices"], soft_stats["ms"]])
	if not trumpet_stats.is_empty():
		print("xa_flora: upgraded %d trumpet funnel meshes and %d lotus bloom parts in %d ms" % [trumpet_stats["cups"], trumpet_stats["blooms"], trumpet_stats["ms"]])
	if not ribbon_stats.is_empty():
		print("xa_flora: stretched %d hanging ribbon parts (%d chains) in %d ms" % [ribbon_stats["meshes"], ribbon_stats["chains"], ribbon_stats["ms"]])
	if not crown_stats.is_empty():
		print("xa_flora: seated %d floating crown clumps and de-gridded %d broadleaf meshes in %d ms" % [crown_stats["seated"], crown_stats["meshes"], crown_stats["ms"]])
	if not oriental_stats.is_empty():
		print("xa_flora: built %d orientalist flora prototypes (%d species) in %d ms" % [oriental_stats["protos"], oriental_stats["species"], oriental_stats["ms"]])
	_lib_helper.free()
	if lib_ok and maquis_on:
		_add_maquis()
	_lib_helper = null
	# KRATOR_XA_PASS=0 draws the library as it came (the look pass's before shots)
	if lib_ok and OS.get_environment("KRATOR_XA_PASS") != "0":
		_dress_lib()
		_ensure_dream_air()
	# a lattice asked for while the library read was placed from no species: dropped, and the eye's asked for again (waited
	# on before the library grows below: that lattice reads protos and by_species on its worker)
	if _task != -1:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
	# Oidong Valley's and the High Rift's own flora (xa_oh.gd: oh_flora.gd's five-stage species, already dressed), after the
	# dresser so its passes never see their parts. Built on a worker into its own library (7.4 s on the main thread froze the
	# walk), merged in _process between lattices (_merge_oh)
	if lib_ok and not OS.get_environment("KRATOR_XA_SKIP").split(",", false).has("oh") and XaOH.load_masks():
		var repo_oh := ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
		_oh_lib = {}
		_oh_task = WorkerThreadPool.add_task(func() -> void:
			var P := {}
			var B := {}
			var st := XaOH.build_protos(P, B, repo_oh, {})
			_oh_lib = {"protos": P, "by_species": B, "stats": st}, true, "xa_flora: Oidong & High Rift")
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
var soft_stats := {}
var trumpet_stats := {}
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
# Individual bough-bush cells of card.shelfoak & card.beech.southern so single quads never render a 3x3 tic-tac-toe dot grid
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
	var cup_green_by_mesh := {}
	var bloom_done := {}
	for pkey: String in protos.keys():
		if not pkey.begins_with("0|2|"):
			continue
		var seed_base := pkey.hash()
		var proto_parts: Array = protos[pkey]["parts"]
		var cup_green := PackedVector3Array()
		# First pass on this prototype: upgrade the green funnel mesh (20->80 segs on hero, 12->48 segs on mid) & collect its green rim vertices
		for pt_v: Variant in proto_parts:
			var pt: Dictionary = pt_v
			var mesh := pt.get("mesh") as ArrayMesh
			var sm := pt.get("material") as ShaderMaterial
			if mesh == null or sm == null or mesh.get_surface_count() == 0:
				continue
			if sm.shader == KratorBiome.BARK and int(sm.get_shader_parameter("mode")) == 1:
				var upgraded: ArrayMesh
				if cup_done.has(mesh):
					upgraded = cup_done[mesh]
				else:
					upgraded = _upgrade_trumpet_cups(mesh, 2)
					cup_done[mesh] = upgraded
					cup_green_by_mesh[upgraded] = _extract_green_cup_verts(upgraded)
					if upgraded != mesh:
						n_cups += 1
				pt["mesh"] = upgraded
				cup_green = cup_green_by_mesh.get(upgraded, PackedVector3Array())
		# Second pass on this prototype: rebuild crossed-quad rim blooms into 3D lotus bowls snapped directly into `cup_green`'s rim crest
		for pt_v: Variant in proto_parts:
			var pt: Dictionary = pt_v
			var mesh := pt.get("mesh") as ArrayMesh
			var sm := pt.get("material") as ShaderMaterial
			if mesh == null or sm == null or mesh.get_surface_count() == 0:
				continue
			if sm.shader == KratorBiome.FOLIAGE and absf(float(sm.get_shader_parameter("alpha_test")) - 0.4) < 0.004:
				var bkey := "%d|%d" % [mesh.get_instance_id(), cup_green.size()]
				if bloom_done.has(bkey):
					pt["mesh"] = bloom_done[bkey]
					pt["trumpet_lotus_sheet"] = true
					continue
				var rebuilt := _rebuild_trumpet_lotuses(mesh, cup_green, seed_base, use_sheet_cells)
				bloom_done[bkey] = rebuilt
				pt["mesh"] = rebuilt
				if rebuilt != mesh:
					pt["trumpet_lotus_sheet"] = true
					n_blooms += 1
	trumpet_stats = {"cups": n_cups, "blooms": n_blooms, "ms": Time.get_ticks_msec() - t0}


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
		# Two-tone lotus palette: rich rose-coral chalice base -> luminous blush petal tips + golden-amber seed heart
		var c_heart := Color(1.06, 0.78, 0.26, 1.0)
		var c_outer_rim := Color(col_base.r * 0.96, col_base.g * 0.74, col_base.b * 0.80, 1.0)
		var c_inner_rim := Color(minf(col_base.r * 1.08 + 0.06, 1.35), minf(col_base.g * 0.92 + 0.08, 1.35), minf(col_base.b * 0.96 + 0.08, 1.35), 1.0)
		# Whorl 0: 8-sided 3D cupped outer lotus chalice seated across a wide belly footprint in the green rim lip
		var r0 := 0.54 * diam * sc
		_append_lotus_whorl(out_v, out_n, out_uv, out_c, out_idx, pos_f, e1, e2, n_up, r0, 0.36 * r0, 8, 0.0, rc, c_heart, c_outer_rim)
		# Whorl 1: 6-sided steeper inner upright lotus corolla crown rising out of Whorl 0
		var r1 := 0.37 * diam * sc
		_append_lotus_whorl(out_v, out_n, out_uv, out_c, out_idx, pos_f + n_up * (0.06 * r0), e1, e2, n_up, r1, 0.78 * r1, 6, 0.42, rc, c_heart, c_inner_rim)
	if out_v.is_empty():
		return mesh
	var new_arr := []
	new_arr.resize(Mesh.ARRAY_MAX)
	new_arr[Mesh.ARRAY_VERTEX] = out_v
	new_arr[Mesh.ARRAY_NORMAL] = out_n
	new_arr[Mesh.ARRAY_TEX_UV] = out_uv
	new_arr[Mesh.ARRAY_COLOR] = out_c
	new_arr[Mesh.ARRAY_INDEX] = out_idx
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, new_arr)
	return KratorCook.cook_mesh(out)


static func _append_lotus_whorl(out_v: PackedVector3Array, out_n: PackedVector3Array, out_uv: PackedVector2Array,
		out_c: PackedColorArray, out_idx: PackedInt32Array, p_ctr: Vector3, e1: Vector3, e2: Vector3, n_up: Vector3,
		rad: float, cup_lift: float, n_sides: int, phase: float, rc: Rect2, col_ctr: Color, col_rim: Color) -> void:
	var base := out_v.size()
	out_v.append(p_ctr)
	out_n.append(n_up)
	out_uv.append(rc.position + rc.size * 0.5)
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


## 1. Seat detached floating top BIO.geo.clump() islands (hyrcanoak 0|11, veiloak 0|37, ringbeech 0|7, arbutus 0|32) onto their
##    prototype's highest nearby boughs so zero foliage clumps hover in empty sky (forward-compatible: no-op if wood reaches them).
## 2. Map broad_oak (card.shelfoak) & broad_beech (card.beech.southern) quads to individual bush cells (1 rotated cell/quad at mid
##    tier for 0 extra triangles; 2x2 overlapping jittered sub-cards on wide hero quads) so single cards never show a 3x3 dot grid.
func _upgrade_crowns(use_libleaf: bool) -> void:
	var t0 := Time.get_ticks_msec()
	var slots := _discover_slots(protos)
	var card_of: Dictionary = slots["card"]
	var seated_total := 0
	var meshes_built := 0
	for pkey: String in protos.keys():
		if not pkey.begins_with("0|"):
			continue
		var sp_idx := int(pkey.get_slice("|", 1))
		if sp_idx == 2:
			continue
		var is_hero := pkey.ends_with("|2")
		var seed_base := pkey.hash()
		var proto_parts: Array = protos[pkey]["parts"]
		var wood_pts := PackedVector3Array()
		var max_wood_y := -1e9
		for pt_v: Variant in proto_parts:
			var pt: Dictionary = pt_v
			var wm := pt.get("mesh") as ArrayMesh
			var wsm := pt.get("material") as ShaderMaterial
			if wm == null or wsm == null or wm.get_surface_count() == 0:
				continue
			if wsm.shader == KratorBiome.BARK or KratorKmat.is_lib(wsm.shader):
				var warr := wm.surface_get_arrays(0)
				if warr[Mesh.ARRAY_VERTEX] is PackedVector3Array:
					var wv: PackedVector3Array = warr[Mesh.ARRAY_VERTEX]
					var wstep := maxi(1, int(wv.size() / 600))
					var wi := 0
					while wi < wv.size():
						var wp := wv[wi]
						wood_pts.append(wp)
						if wp.y > max_wood_y:
							max_wood_y = wp.y
						wi += wstep
		for pt_v: Variant in proto_parts:
			var pt: Dictionary = pt_v
			if bool(pt.get("ribbon_sheet", false)) or bool(pt.get("trumpet_lotus_sheet", false)):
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
			# Verify 6-vertex quad UV signature (0,0)-(1,0)-(1,1) of BIO.geo.clump()
			var UV0: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
			if UV0[0].distance_squared_to(Vector2.ZERO) > 0.01 or UV0[2].distance_squared_to(Vector2.ONE) > 0.01:
				continue
			var V_work := V.duplicate()
			var seated_here := 0
			if not wood_pts.is_empty():
				var n_clumps := int(V_work.size() / 18)
				for ci in n_clumps:
					var cb := ci * 18
					var c_sum := Vector3.ZERO
					var c_min := V_work[cb]
					var c_max := V_work[cb]
					var min_d2 := 1e18
					for k in 18:
						var vp := V_work[cb + k]
						c_sum += vp
						c_min = c_min.min(vp)
						c_max = c_max.max(vp)
					var ctr := c_sum / 18.0
					var rad := 0.5 * c_min.distance_to(c_max)
					if ctr.y < max_wood_y - 1.5:
						min_d2 = 0.0
					elif ctr.y > max_wood_y + 2.0:
						min_d2 = (ctr.y - max_wood_y) * (ctr.y - max_wood_y)
					else:
						for k in range(0, 18, 2):
							var vp2 := V_work[cb + k]
							for wp in wood_pts:
								var d2 := vp2.distance_squared_to(wp)
								if d2 < min_d2:
									min_d2 = d2
									if min_d2 <= 9.6:
										break
							if min_d2 <= 9.6:
								break
					if min_d2 > 9.6 or ctr.y > max_wood_y + 2.1:
						var best_w := wood_pts[0]
						var best_sc := -1e9
						for wp in wood_pts:
							var dxz := Vector2(wp.x - ctr.x, wp.z - ctr.z).length()
							var sc_w := wp.y - 0.65 * dxz
							if sc_w > best_sc:
								best_sc = sc_w
								best_w = wp
						var target := Vector3(lerpf(ctr.x, best_w.x, 0.75), best_w.y + 0.28 * clampf(rad, 1.0, 4.5), lerpf(ctr.z, best_w.z, 0.75))
						var delta := target - ctr
						for k in 18:
							V_work[cb + k] += delta
						seated_here += 1
			var cslot := str(card_of.get(sm, ""))
			var is_broad := use_libleaf and cslot == "broad_oak"
			if seated_here == 0 and not is_broad:
				continue
			seated_total += seated_here
			if not is_broad:
				arr[Mesh.ARRAY_VERTEX] = V_work
				var out_seated := ArrayMesh.new()
				out_seated.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], _surface_lods(mesh, 0))
				if mesh.shadow_mesh != null:
					out_seated.shadow_mesh = mesh.shadow_mesh
				pt["mesh"] = out_seated
				meshes_built += 1
				continue
			var use_beech_c: bool = sp_idx in [7, 8, 10, 12]
			var cells: Array = BEECH_CELLS if use_beech_c else SHELFOAK_CELLS
			var N0: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
			var C0: PackedColorArray = arr[Mesh.ARRAY_COLOR]
			var has_col := C0.size() == V_work.size()
			var nq := int(V_work.size() / 6)
			if not is_hero or not (sp_idx in [6, 11, 37]):
				# Mid tier (>96 m) & medium broadleaf crowns: 0 extra triangles, 1 rotated bush cell per quad + 3D corner camber
				var UV_mid := UV0.duplicate()
				for q in nq:
					var qb := q * 6
					var p00_m := V_work[qb]
					var p10_m := V_work[qb + 1]
					var p11_m := V_work[qb + 2]
					var p01_m := V_work[qb + 5]
					var ex_m := 0.25 * ((p10_m - p00_m) + (p11_m - p01_m))
					var ey_m := 0.25 * ((p01_m - p00_m) + (p11_m - p10_m))
					var qn_m := ex_m.cross(ey_m)
					qn_m = qn_m.normalized() if qn_m.length_squared() > 1e-6 else N0[qb]
					var cam_m := qn_m * (0.10 * maxf(ex_m.length(), ey_m.length()))
					V_work[qb] = p00_m - cam_m
					V_work[qb + 1] = p10_m + cam_m
					V_work[qb + 2] = p11_m - cam_m
					V_work[qb + 3] = p00_m - cam_m
					V_work[qb + 4] = p11_m - cam_m
					V_work[qb + 5] = p01_m + cam_m
					var hq := KRand.cell(seed_base + 9137, q, nq)
					var rc_m: Rect2 = cells[int(KRand.unit(hq) * cells.size()) % cells.size()]
					var rot_q := int(KRand.unit(KRand.mix32(hq + 1)) * 4.0) & 3
					var flip_u := KRand.unit(KRand.mix32(hq + 2)) < 0.5
					var c_uvs := [
						Vector2(0.0, 0.0), Vector2(1.0, 0.0), Vector2(1.0, 1.0), Vector2(0.0, 1.0)
					]
					var map_idx := [0, 1, 2, 0, 2, 3]
					for k in 6:
						var ci_uv := (int(map_idx[k]) + rot_q) & 3
						var lu: Vector2 = c_uvs[ci_uv]
						if flip_u:
							lu.x = 1.0 - lu.x
						UV_mid[qb + k] = rc_m.position + lu * rc_m.size
				arr[Mesh.ARRAY_VERTEX] = V_work
				arr[Mesh.ARRAY_TEX_UV] = UV_mid
				var out_m := ArrayMesh.new()
				out_m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], _surface_lods(mesh, 0))
				if mesh.shadow_mesh != null:
					out_m.shadow_mesh = mesh.shadow_mesh
				pt["mesh"] = out_m
				pt["broad_sheet"] = true
				meshes_built += 1
			else:
				# Hero tier (<=110 m): splay 2x2 sub-cards around a 3D spherical dome (~28 deg out of parent quad plane) with
				# 3D saddle camber & true per-subcard normals so looking up into crowns never aligns flat coplanar sheets!
				var out_v := PackedVector3Array()
				var out_n := PackedVector3Array()
				var out_uv := PackedVector2Array()
				var out_c := PackedColorArray()
				var out_idx := PackedInt32Array()
				var sub_offs := [Vector2(-0.38, -0.38), Vector2(0.38, -0.38), Vector2(-0.38, 0.38), Vector2(0.38, 0.38)]
				for q in nq:
					var qb := q * 6
					var p00 := V_work[qb]
					var p10 := V_work[qb + 1]
					var p11 := V_work[qb + 2]
					var p01 := V_work[qb + 5]
					var qc := 0.25 * (p00 + p10 + p11 + p01)
					var ex := 0.25 * ((p10 - p00) + (p11 - p01))
					var ey := 0.25 * ((p01 - p00) + (p11 - p10))
					var ex_len := ex.length()
					var ey_len := ey.length()
					var q_rad := maxf(ex_len, ey_len)
					var qn := N0[qb]
					var qn_face := ex.cross(ey)
					qn_face = qn_face.normalized() if qn_face.length_squared() > 1e-6 else qn
					var qcol := C0[qb] if has_col else Color.WHITE
					var hq := KRand.cell(seed_base + 9137, q, nq)
					if q_rad < 2.95:
						var rc_s: Rect2 = cells[int(KRand.unit(hq) * cells.size()) % cells.size()]
						var cam_s := qn_face * (0.11 * q_rad)
						var bv0 := out_v.size()
						out_v.append_array([p00 - cam_s, p10 + cam_s, p11 - cam_s, p01 + cam_s])
						out_n.append_array([qn_face, qn_face, qn_face, qn_face])
						out_uv.append_array([rc_s.position, Vector2(rc_s.end.x, rc_s.position.y), rc_s.end, Vector2(rc_s.position.x, rc_s.end.y)])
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
							var jx := (KRand.unit(hs) - 0.5) * 0.22
							var jy := (KRand.unit(KRand.mix32(hs + 1)) - 0.5) * 0.22
							var jz := (KRand.unit(KRand.mix32(hs + 6)) - 0.5) * 0.14 * q_rad
							var sc_sub := lerpf(0.56, 0.66, KRand.unit(KRand.mix32(hs + 2)))
							var ang := KRand.unit(KRand.mix32(hs + 3)) * TAU
							var ca := cos(ang)
							var sa := sin(ang)
							var splay := (ex_u * (off2.x + jx) + ey_u * (off2.y + jy)) * (0.72 * flip_dome)
							var n_sub := (qn_face + splay).normalized()
							var u_sub := (ex_u - n_sub * n_sub.dot(ex_u))
							u_sub = u_sub.normalized() if u_sub.length_squared() > 1e-6 else _ortho_fallback(n_sub)
							var v_sub := n_sub.cross(u_sub).normalized()
							var sx := (u_sub * ca + v_sub * sa) * (ex_len * sc_sub)
							var sy := (-u_sub * sa + v_sub * ca) * (ey_len * sc_sub)
							var dome_bow := (0.20 - 0.16 * off2.length_squared()) * q_rad * flip_dome + jz
							var sctr := qc + ex * (off2.x + jx) + ey * (off2.y + jy) + qn_face * dome_bow
							var camber := n_sub * (0.11 * q_rad * sc_sub)
							var rc_h: Rect2 = cells[int(KRand.unit(KRand.mix32(hs + 4)) * cells.size()) % cells.size()]
							var bv := out_v.size()
							out_v.append_array([sctr - sx - sy - camber, sctr + sx - sy + camber, sctr + sx + sy - camber, sctr - sx + sy + camber])
							out_n.append_array([n_sub, n_sub, n_sub, n_sub])
							out_uv.append_array([rc_h.position, Vector2(rc_h.end.x, rc_h.position.y), rc_h.end, Vector2(rc_h.position.x, rc_h.end.y)])
							if has_col:
								var c_var := lerpf(0.93, 1.07, KRand.unit(KRand.mix32(hs + 5)))
								var qc_s := Color(qcol.r * c_var, qcol.g * c_var, qcol.b * c_var, qcol.a)
								out_c.append_array([qc_s, qc_s, qc_s, qc_s])
							out_idx.append_array([bv, bv + 1, bv + 2, bv, bv + 2, bv + 3])
				var h_arr := []
				h_arr.resize(Mesh.ARRAY_MAX)
				h_arr[Mesh.ARRAY_VERTEX] = out_v
				h_arr[Mesh.ARRAY_NORMAL] = out_n
				h_arr[Mesh.ARRAY_TEX_UV] = out_uv
				if has_col:
					h_arr[Mesh.ARRAY_COLOR] = out_c
				h_arr[Mesh.ARRAY_INDEX] = out_idx
				var out_h := ArrayMesh.new()
				out_h.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, h_arr)
				pt["mesh"] = KratorCook.cook_mesh(out_h)
				pt["broad_sheet"] = true
				meshes_built += 1
	crown_stats = {"seated": seated_total, "meshes": meshes_built, "ms": Time.get_ticks_msec() - t0}


static func _ortho_fallback(n: Vector3) -> Vector3:
	var ref := Vector3.RIGHT if absf(n.x) < 0.82 else Vector3.BACK
	return (ref - n * n.dot(ref)).normalized()


const BARK_PBR := {
	"bark0": ["xa:bark0.albedo.webp", "bark.whorled/normal.jpg", "bark.whorled/roughness.png", Vector3.ONE, 1.05, 0.22],
	"bark1": ["xa:bark1.albedo.webp", "wood.petrified/normal.jpg", "wood.petrified/roughness.png", Vector3.ONE, 1.0, 0.12],
	"bark2": ["xa:bark2.albedo.webp", "bark.bark015/normal.jpg", "bark.bark015/roughness.png", Vector3.ONE, 1.1, 0.22],
	"bark3": ["xa:bark3.albedo.webp", "bark.juniper/normal.png", "bark.juniper/roughness.png", Vector3.ONE, 1.25, 0.18],
	"bark4_rib": ["lib:bark.frill.ribbed/albedo.jpg", "bark.frill.ribbed/normal.jpg", "bark.frill.ribbed/roughness.png", Vector3(1.47, 1.29, 1.44), 1.1, 0.16],
	"bark4_ring": ["lib:bark.banded.ring/albedo.jpg", "bark.banded.ring/normal.jpg", "bark.banded.ring/roughness.png", Vector3(0.644, 0.762, 1.044), 1.05, 0.16],
	"bark5": ["xa:bark5.albedo.webp", "bark.smooth/normal.jpg", "bark.smooth/roughness.png", Vector3.ONE, 0.95, 0.18],
	"bark6": ["xa:bark6.albedo.webp", "skin.cactus/normal.jpg", "skin.cactus/roughness.png", Vector3.ONE, 1.0, 0.18],
	"rock": ["xa:rock.albedo.webp", "rock.limestone.karst/normal.png", "rock.limestone.karst/roughness.png", Vector3.ONE, 1.15, 0.20],
	"cushion": ["grey:foliage.tea.clipped/albedo.jpg", "foliage.tea.clipped/normal.jpg", "foliage.tea.clipped/roughness.png", Vector3(1.82, 1.82, 1.82), 1.15, 0.12],
}

const CARD_LIB := {
	"lotus": ["lotus.albedo.webp", Rect2(0.021, 0.361, 0.314, 0.273), true, 0.0],
	"bloom": ["bloom.albedo.webp", Rect2(0.037, 0.305, 0.440, 0.340), true, 0.0],
	"orchid": ["orchid.albedo.webp", Rect2(0.352, 0.316, 0.296, 0.332), true, 0.0],
	"star": ["star.albedo.webp", Rect2(0.342, 0.318, 0.314, 0.365), true, 0.0],
	"anemone": ["anemone.albedo.webp", Rect2(0.340, 0.025, 0.320, 0.308), true, 0.0],
	"banana": ["banana.albedo.webp", Rect2(0.338, 0.324, 0.328, 0.326), false, 0.0],
	"fan": ["fan.albedo.webp", Rect2(0.345, 0.335, 0.305, 0.325), false, 0.0],
	"raceme": ["raceme.albedo.webp", Rect2(0.352, 0.670, 0.301, 0.303), true, 0.0],
	"blossom": ["blossom.albedo.webp", Rect2(0.0, 0.0, 1.0, 1.0), true, 0.0],
	"feather": ["feather.albedo.webp", Rect2(0.0, 0.0, 1.0, 1.0), false, 0.0],
	"ginkgo": ["ginkgo.albedo.webp", Rect2(0.0, 0.0, 1.0, 1.0), false, 0.0],
	"needle": ["needle.albedo.webp", Rect2(0.0, 0.0, 1.0, 1.0), false, 0.0],
	"broad_oak": ["lib:card.shelfoak/albedo.png", Rect2(0.0, 0.0, 1.0, 1.0), false, 2.85],
	"broad_beech": ["lib:card.beech.southern/albedo.png", Rect2(0.0, 0.0, 1.0, 1.0), false, 2.30],
	"olive": ["olive.albedo.webp", Rect2(0.037, 0.010, 0.926, 0.943), false, 0.0],
	"bigfrond": ["bigfrond.albedo.webp", Rect2(0.024, 0.112, 0.954, 0.881), false, 0.0],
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
			elif KratorKmat.is_lib(sm.shader) and (sm.get_shader_parameter("has_albedo") == true) and not bark_of.has(sm):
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
				elif sp_idx == 18 and absf(at - 0.42) < 0.004 and cw == 512:
					card_of[sm] = "blossom"
				elif sp_idx in [6, 7, 8, 10, 11, 12, 32, 37] and absf(at - 0.42) < 0.004 and cw == 512:
					card_of[sm] = "broad_oak"
				elif sp_idx == 5 and absf(at - 0.42) < 0.004 and cw == 512:
					card_of[sm] = "olive"
				elif sp_idx == 19 and absf(at - 0.35) < 0.004 and cw == 256:
					card_of[sm] = "willow"
				elif sp_idx in [29, 37] and absf(at - 0.35) < 0.004 and cw == 256:
					card_of[sm] = "beard"
				elif sp_idx in [23, 36] and absf(at - 0.42) < 0.004 and cw == 256:
					card_of[sm] = "bigfrond"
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


## Each step can be left out for a before/after pair: KRATOR_XA_SKIP=<step>[,<step>] (vcol, crown, petal, bark, libtex, libleaf, trumpet, dream, oriental)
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
			var sheet_baked := bool(pt.get("trumpet_lotus_sheet", false)) or bool(pt.get("ribbon_sheet", false)) or bool(pt.get("broad_sheet", false))
			var use_beech: bool = str(card_of.get(orig_sm, "")) == "broad_oak" and (sp_idx in [7, 8, 10, 12])
			var vtag := ("ug" if is_ug else "tr") + ("|sheet" if sheet_baked else "") + ("|beech" if use_beech else "") + ("|trumpet" if (sp_idx == 2 and orig_sm.shader == KratorBiome.BARK) else "")
			var mkey := "%d|%s" % [orig_sm.get_instance_id(), vtag]
			var sm: ShaderMaterial
			if dressed_mat.has(mkey):
				sm = dressed_mat[mkey]
			else:
				sm = orig_sm.duplicate() as ShaderMaterial
				if sm.shader == KratorBiome.FOLIAGE or sm.shader == KratorBiome.BARK:
					sm.set_shader_parameter("dream_k", dream_val)
				# 1. Linear vertex colours on non-ug foliage and bark (ug| ground clusters keep sRGB byte decode)
				if not skip.has("vcol") and not is_ug and (sm.shader == KratorBiome.FOLIAGE or sm.shader == KratorBiome.BARK) and bool(sm.get_shader_parameter("srgb_vcol")):
					sm.set_shader_parameter("srgb_vcol", false)
					if not lin_seen.has(orig_sm):
						lin_seen[orig_sm] = true
						nv += 1
				# 2. Real 1K PBR bark, cushion & rock albedo, normal and roughness maps from biomes/xanadu/tex + core/materials/library
				if not skip.has("bark") and bark_of.has(orig_sm):
					var bslot := str(bark_of[orig_sm])
					var is_std := bslot.begins_with("std:")
					var bkey := bslot.trim_prefix("std:")
					var spec: Array = BARK_PBR[bkey]
					var asrc := str(spec[0])
					var atex: Texture2D = null
					if asrc.begins_with("grey:"):
						atex = _cook_grey_tex(lib_dir + asrc.trim_prefix("grey:"), tex_cache)
					elif asrc.begins_with("xa:"):
						atex = _cook_tex(xa_tex + asrc.trim_prefix("xa:"), "albedo", tex_cache)
					else:
						atex = _cook_tex(lib_dir + asrc.trim_prefix("lib:"), "albedo", tex_cache)
					var ntex := _cook_tex(lib_dir + str(spec[1]), "normal", tex_cache)
					var rtex := _cook_tex(lib_dir + str(spec[2]), "data", tex_cache)
					if not skip.has("libtex") and atex != null:
						if bkey == "cushion":
							sm = ShaderMaterial.new()
							sm.shader = KratorBiome.BARK
							sm.set_shader_parameter("srgb_vcol", false)
							sm.set_shader_parameter("dream_k", dream_val)
							sm.set_shader_parameter("has_tex", true)
							sm.set_shader_parameter("albedo_tex", atex)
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
						if ctex != null:
							sm.set_shader_parameter("albedo_tex", ctex)
							sm.set_shader_parameter("flip_v", false)
							var rc: Rect2 = Rect2(0.0, 0.0, 1.0, 1.0) if sheet_baked else (cspec[1] as Rect2)
							sm.set_shader_parameter("uv_offset", rc.position)
							sm.set_shader_parameter("uv_repeat", rc.size)
							if float(cspec[3]) > 0.0:
								sm.set_shader_parameter("desat_gain", float(cspec[3]))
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
			if bb.size.y < 2.5 or maxf(bb.size.x, bb.size.z) < 2.5:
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
			m2.set_shader_parameter("crown_c", Vector4(c.x, c.y, c.z, CROWN_N))
			m2.set_shader_parameter("crown_b", Vector4(bb.position.y, bb.end.y, 0.5 * maxf(bb.size.x, bb.size.z), CROWN_SHADE))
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


## still reading the library: a caller waits by letting frames pass (xanadu_open holds its shot batch), never by joining it
func loading() -> bool:
	return _lib_task != -1


## the plants round the eye are not standing yet: the library reading, a lattice computing, or the eye moved off the last one
func stale() -> bool:
	return loading() or _task != -1 or _oh_task != -1 or (lib_ok and (_centre.x == INF or _eye().distance_to(_centre) > XMOVE))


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
	for tr_v: Variant in (idx.get("trails", []) as Array):
		var pts: Array = (tr_v as Dictionary)["pts"]
		for k in range(pts.size() - 1):
			var a: Vector2 = region.call("sphere_to_scene", float((pts[k] as Array)[0]), float((pts[k] as Array)[1]))
			var b: Vector2 = region.call("sphere_to_scene", float((pts[k + 1] as Array)[0]), float((pts[k + 1] as Array)[1]))
			var n := maxi(1, int(a.distance_to(b) / (TRAIL_BIN * 0.5)))
			for f in range(n + 1):
				var p := a.lerp(b, float(f) / n)
				trail_bins[Vector2i(floori(p.x / TRAIL_BIN), floori(p.y / TRAIL_BIN))] = true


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
const HILL_WOOD := 0.75


func zones(x: float, z: float, y: float) -> Dictionary:
	var Z: Dictionary = super.zones(x, z, y)
	var c: Vector3 = ground.call("clim_at", x, z)
	var rain := c.x if c.x >= 0.0 else 1150.0
	var temp := c.y if c.x >= 0.0 else (20.0 - 0.0062 * maxf(0.0, y - LAKE))
	var up_v := float(Z["up"])
	var a_v := float(Z["a"])
	# Extreme climate poles of the Xanadu sphere (PLAN-STATIONS.md & wide_clim.bin):
	#   1. Cold subalpine treeline & high-alpine / subnival fell-field (ET/EF/Dsc: T < 6.5 C or a > 1,550 m)
	#   2. Hot arid rain-shadow & sun-baked saline basin flats (BSk/XS: rain < 480 mm & warm T > 11 C)
	var subalpine := maxf(_sm(7.2, 2.2, temp) * _sm(-3.5, 0.5, temp), smoothstep(0.46, 0.68, up_v) * _sm(2200.0, 1550.0, a_v))
	var alpine := maxf(_sm(2.6, -2.5, temp) * _sm(-13.5, -8.5, temp), smoothstep(1750.0, 2450.0, a_v))
	var arid := maxf(
		smoothstep(10.5, 17.0, temp) * _sm(480.0, 170.0, rain) * (1.0 if rain >= 14.0 else 0.0),
		float(Z["dry"]) * _sm(580.0, 260.0, rain)
	)
	var hill := _sm(HILL_UP.x, HILL_UP.y, up_v) * (1.0 - float(Z["crag"])) * (1.0 - float(Z["dry"])) * (1.0 - 0.85 * arid) * (1.0 - alpine)
	Z["vale"] = maxf(float(Z["vale"]), HILL_VALE * hill)
	Z["forest"] = maxf(float(Z["forest"]), HILL_WOOD * hill * smoothstep(0.35, 0.8, float(Z["grove"])))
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
	"shade": ["ginkgo", "lotustrumpet", "silkparasol", "peacockfan"],
	"tree": ["hazeblossom", "wisteria", "lanterntree", "braidcloud", "peacockfan", "chrysanthemum", "royalmusa"],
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
	var sp := XaGH.tree_at(sp2.x, sp2.y, KRand.unit(KRand.mix32(hw + 2)), KRand.unit(KRand.mix32(hw + 1)))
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
	var sp := XaOH.tree_at(sp2.x, sp2.y, KRand.unit(KRand.mix32(hw + 2)), u_st, float(Z.get("alpine", 0.0)))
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
	if u > 0.5 or float(Z["sl"]) > XaOH.MAX_SLOPE:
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
	var sp := XaOpal.pick(XaOpal.TREES[st], KRand.unit(KRand.mix32(hw + 2)))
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
	var gt := _gh_tree(x, z, y, u, u2, Z)
	if gt != "?":
		return gt
	var ov := _opal_tree(x, z, y, u, u2, Z)
	if ov != "?":
		return ov
	var oht := _oh_tree(x, z, y, u, u2, Z)
	if oht != "?":
		return oht

	if _in_ring(x, z) and sl < 0.3:
		var h := KRand.cell(SEED + 77, int(floor(x / 3.0)), int(floor(z / 3.0)))
		if KRand.unit(h) < GARDEN and u < 0.6:
			var kinds: Array = ["orchard", "shade", "tree"]
			var gmap: Dictionary = GARDEN_TREES if has_ori else XPLANT
			var list: Array = gmap[kinds[int(KRand.unit(KRand.mix32(h + 1)) * 3.0) % 3]]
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
				return "salinechalice"
		return ""

	if not has_ori or base in ["lotustrumpet", "veiloak"]:
		return base

	var ho := KRand.cell(SEED + 909, int(floor(x / 6.0)), int(floor(z / 6.0)))
	var up_p := KRand.unit(KRand.mix32(ho + 1))

	# 3. Wind-sheared crag & cold subalpine treeline enrichment (frostlantern only in cold subalpine/alpine air)
	if has_ext and (crag > 0.44 or subalpine > 0.36):
		if KRand.unit(ho) < 0.32 * maxf(crag, subalpine):
			return "frostlantern" if (maxf(alpine, subalpine) > 0.32 and up_p >= 0.74) else "windbonsai"
		return base
	if crag > 0.55:
		return base

	# 4. Hot arid / dry rain-shadow enrichment
	if has_ext and (arid > 0.32 or float(Z["dry"]) > 0.38):
		if KRand.unit(ho) < 0.28:
			return "salinechalice" if up_p < 0.58 else ("chrysanthemum" if up_p < 0.86 else "peacockfan")

	var ori_drift := smoothstep(0.30, 0.72, Smp.vnoise2(x / 185.0, z / 185.0, 93))
	var share := (0.09 + 0.14 * ori_drift) * (0.65 + 0.55 * float(Z["grove"]))
	if KRand.unit(ho) > share:
		return base
	var wet_z := float(Z["shore"]) + float(Z["rip"]) + float(Z["chasm"])
	if float(Z["dry"]) > 0.35:
		if has_ext and up_p < 0.28:
			return "salinechalice"
		return "chrysanthemum" if up_p < 0.68 else ("peacockfan" if up_p < 0.90 else "silkparasol")
	if wet_z > 0.35:
		if up_p < 0.30:
			return "silkparasol"
		if up_p < 0.56:
			return "pagodabell"
		if up_p < 0.80:
			return "royalmusa"
		return "peacockfan"
	# Vale meadows, groves & forest flanks
	if up_p < 0.30:
		return "silkparasol"
	if up_p < 0.56:
		return "peacockfan"
	if up_p < 0.74:
		return "chrysanthemum"
	if up_p < 0.88:
		return "pagodabell"
	return "royalmusa"


func _cluster_species(x: float, z: float, y: float, u: float, u2: float) -> String:
	var has_ori := by_species.has("xa_rainbowfern") and OS.get_environment("KRATOR_XA_PASS") != "0"
	var has_ext := has_ori and by_species.has("xa_frostcushion")
	var base := super._cluster_species(x, z, y, u, u2)
	if base == "xa_lotus":
		var pad0 := _opal_cluster(x, z, y, u, u2, {}, "xa_lotus")
		return pad0 if pad0 != "?" else base
	if base == "xa_boulder":
		return base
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
	var gc := _gh_cluster(x, z, y, u, u2, Z)
	if gc != "?":
		return gc
	var ov := _opal_cluster(x, z, y, u, u2, Z, base)
	if ov != "?":
		return ov
	var ohc := _oh_cluster(x, z, y, u, u2, Z)
	if ohc != "?":
		return ohc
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
	if has_ext and (arid > 0.32 or float(Z["dry"]) > 0.45):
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
			add_child(mmi)
			nodes.append(mmi)
			pi += 1
	tile_pools[tkey] = nodes
	return nodes


static func _xform_3d(arr: PackedFloat32Array, x: float, y: float, z: float, yaw: float, sxz: float, sy: float) -> void:
	var c := cos(yaw) * sxz
	var sn := sin(yaw) * sxz
	arr.append_array([c, 0.0, sn, x, 0.0, sy, 0.0, y, -sn, 0.0, c, z])


func _append_staged_tree(out: Dictionary, sp: String, stage_name: String, d: float,
		x: float, y: float, z: float, yaw: float, u_var: float, u_sz: float, dist_boost: float) -> bool:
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
		# Native 38 Xanadu library species: lightweight `mid` (`|1`) mesh for compact seedlings/saplings, allometric 3D crown/height ratios across all 5 stages!
		var use_mid := (stage_name in ["seedling", "sapling"]) or (d > HERO_R)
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
	if not out.has(pkey):
		out[pkey] = PackedFloat32Array()
	_xform_3d(out[pkey], x, y - sink, z, yaw, sxz, sy)
	return true


## Multi-stage lattice across all 5 botanical stages of growth (`seedling`, `sapling`, `juvenile`, `mature`, `veteran`)
## plus conspecific seed-parent dispersal halos around near-camera mature & veteran elders.
func _compute_staged_lattice(centre: Vector2) -> Dictionary:
	var out := {}
	var stg_n := {"seedling": 0, "sapling": 0, "juvenile": 0, "mature": 0, "veteran": 0}
	var n := {"trees": 0, "clusters": 0, "planted": 0}
	var opal_tally := {}            # Opal Valley's species placed in this lattice (the audit's: xa_opal.gd)
	var gh_tally := {}              # God's Hearth's (xa_godshearth.gd)
	var oh_tally := {}              # Oidong's and the High Rift's (xa_oh.gd)

	# 1. Town/hamlet planted stand-ins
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

	# 2. Country & extreme-climate tree lattice across all 5 growth stages + near-eye parent dispersal halos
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
			var keep := 1.0 - 0.66 * smoothstep(HERO_R, TREE_R, d)
			if KRand.unit(KRand.mix32(h + 2)) > keep:
				continue
			var y := float(ground.call("height_at", x, z))
			var sp := _tree_species(x, z, y, KRand.unit(KRand.mix32(h + 3)), KRand.unit(KRand.mix32(h + 4)))
			if sp == "" or not by_species.has(sp):
				continue

			var u_stg := KRand.unit(KRand.mix32(h + 11))
			var u_var := KRand.unit(KRand.mix32(h + 5))
			var u_sz := KRand.unit(KRand.mix32(h + 6))
			var yaw := TAU * KRand.unit(KRand.mix32(h + 7))
			var dist_boost := 1.0 + 0.18 * smoothstep(HERO_R, TREE_R, d)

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

			if _append_staged_tree(out, sp, stage_name, d, x, y, z, yaw, u_var, u_sz, dist_boost):
				n["trees"] += 1
				stg_n[stage_name] = int(stg_n[stage_name]) + 1
				if XaOpal.TREE_SPECIES.has(sp):
					opal_tally[sp] = int(opal_tally.get(sp, 0)) + 1
				elif XaGH.GhHearthFlora.TREE_SPECIES.has(sp):
					gh_tally[sp] = int(gh_tally.get(sp, 0)) + 1
				elif XaOH.OhFlora.WOODY_SPECIES.has(sp):
					oh_tally[sp] = int(oh_tally.get(sp, 0)) + 1

				# Seed-parent dispersal halo: mature & veteran parents within 90 m recruit 1-2 seedlings/saplings at their feet
				if d <= XHERO_R and stage_name in ["mature", "veteran"]:
					var p_halo := (0.40 if stage_name == "veteran" else 0.26) * (1.0 - 0.55 * climax_w)
					var max_kids := 2 if (stage_name == "veteran" and KRand.unit(KRand.mix32(h + 13)) < 0.42) else 1
					if KRand.unit(KRand.mix32(h + 12)) < p_halo:
						for ki in max_kids:
							var hk := KRand.mix32(h + 17 + ki * 23)
							var r_az := KRand.unit(hk) * TAU
							var r_dist := lerpf(3.4, 7.8, KRand.unit(KRand.mix32(hk + 1)))
							var rx := x + cos(r_az) * r_dist
							var rz := z + sin(r_az) * r_dist
							if Vector2(rx, rz).length() < CITY_R or _in_house(rx, rz, 0.0):
								continue
							if not (ground.call("lake_at", rx, rz) as Dictionary).is_empty():
								continue
							var ry := float(ground.call("height_at", rx, rz))
							if _slope(rx, rz, ry) > 0.62 or float(ground.call("wet_at", rx, rz)) > 0.98:
								continue
							var kid_stg := "seedling" if KRand.unit(KRand.mix32(hk + 2)) < 0.58 else "sapling"
							var rd := Vector2(rx - centre.x, rz - centre.y).length()
							if _append_staged_tree(out, sp, kid_stg, rd, rx, ry, rz,
									KRand.unit(KRand.mix32(hk + 3)) * TAU,
									KRand.unit(KRand.mix32(hk + 4)),
									KRand.unit(KRand.mix32(hk + 5)), 1.0):
								n["trees"] += 1
								stg_n[kid_stg] = int(stg_n[kid_stg]) + 1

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
			var pkey: String = keys[int(KRand.unit(KRand.mix32(h + 5)) * keys.size()) % keys.size()]
			if not out.has(pkey):
				out[pkey] = PackedFloat32Array()
			var u_cg := KRand.unit(KRand.mix32(h + 6))
			var sc_c := lerpf(0.48, 0.74, u_cg / 0.28) if u_cg < 0.28 else (lerpf(0.78, 1.10, (u_cg - 0.28) / 0.46) if u_cg < 0.74 else lerpf(1.12, 1.42, (u_cg - 0.74) / 0.26))
			# the Opal stations' floor species keep their pages' own size (their instances' median scale), a narrower spread
			if (by_species[sp] as Dictionary).has("ug_scale"):
				sc_c = float(by_species[sp]["ug_scale"]) * lerpf(0.8, 1.2, u_cg)
			if sp.begins_with("op") or sp.begins_with("ov_"):
				opal_tally[sp] = int(opal_tally.get(sp, 0)) + 1
			elif sp.begins_with("gh_"):
				gh_tally[sp] = int(gh_tally.get(sp, 0)) + 1
			elif XaOH.OhFlora.UNDERSTORY_SPECIES.has(sp):
				oh_tally[sp] = int(oh_tally.get(sp, 0)) + 1
			_xform(out[pkey], x, _cluster_y(sp, x, z, y), z, TAU * KRand.unit(KRand.mix32(h + 7)), sc_c)
			n["clusters"] += 1
	return {"centre": centre, "pools": out, "n": n, "stages": stg_n, "opal": opal_tally, "gh": gh_tally, "oh": oh_tally}


## the Vale's lattice, then (still on the worker) each prototype's buffer split by tile: R["tiles"], tkey -> [pkey, buffer, box]
func _compute(centre: Vector2) -> Dictionary:
	var R: Dictionary = super._compute(centre) if OS.get_environment("KRATOR_XA_PASS") == "0" else _compute_staged_lattice(centre)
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
			var tkey := pkey
			var draw := pkey
			var quad := (1 if x >= centre.x else 0) + (2 if z >= centre.y else 0)
			var d := Vector2(x, z).distance_to(centre)
			if not near:
				tkey = ("%s@h%d" if d <= HERO_R else "%s@%d") % [pkey, quad]
			elif mid_key != "" and d > XHERO_R:
				draw = mid_key
				tkey = "%s@h%d" % [mid_key, quad]
			elif pkey.ends_with("|2") and d <= SHADOW_R:
				tkey = "%s@s%d" % [pkey, quad]
			if not T.has(tkey):
				T[tkey] = [draw, [], AABB(Vector3(x, y, z), Vector3.ZERO)]
			var e: Array = T[tkey]
			(e[1] as Array).append([buf, k])
			e[2] = (e[2] as AABB).merge(AABB(Vector3(x - reach, y - 2.0, z - reach), Vector3(2.0 * reach, reach + 2.0, 2.0 * reach)))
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
	if _lib_task != -1:
		if WorkerThreadPool.is_task_completed(_lib_task):
			_adopt_lib()
		return
	if _task != -1:
		if WorkerThreadPool.is_task_completed(_task):
			WorkerThreadPool.wait_for_task_completion(_task)
			_task = -1
			_apply(_res)
		return
	if _oh_task != -1 and WorkerThreadPool.is_task_completed(_oh_task):
		_merge_oh()
	if cam == null or region == null or not lib_ok:
		return
	var c := _eye()
	if _centre.x == INF or c.distance_to(_centre) > XMOVE:
		_request(c)


## Oidong's and the High Rift's library, built on its worker, joins the placer's: only here, with no lattice in flight (a
## lattice reads protos and by_species on its worker), and the lattice asked for again so it draws them
func _merge_oh() -> void:
	WorkerThreadPool.wait_for_task_completion(_oh_task)
	_oh_task = -1
	if _oh_lib.is_empty():
		return
	var t0 := Time.get_ticks_usec()
	protos.merge(_oh_lib["protos"] as Dictionary, true)
	by_species.merge(_oh_lib["by_species"] as Dictionary, true)
	var st: Dictionary = _oh_lib["stats"]
	st["merge_us"] = Time.get_ticks_usec() - t0
	st["worker"] = true
	_oh_lib = {}
	oh_stats = st
	_centre = Vector2(INF, INF)
	print("xa_flora: Oidong & High Rift: %d prototypes (%d species in %d stages, %d vertices) in %d ms on a worker, merged in %d us" % [st["protos"], st["species"], st["stages"], st["vertices"], st["ms"], st["merge_us"]])


func _exit_tree() -> void:
	if _oh_task != -1:
		WorkerThreadPool.wait_for_task_completion(_oh_task)
		_oh_task = -1
	if _dream_air != null and is_instance_valid(_dream_air):
		_dream_air.queue_free()
		_dream_air = null
	super._exit_tree()
