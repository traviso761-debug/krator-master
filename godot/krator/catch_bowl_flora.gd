# Catch & Bowl Oidong-Grade Multi-Biome 3D Flora & LOD Streamer (`godot/krator/catch_bowl_flora.gd`)
#   - Replaces untextured crossed-plane sticks and geometric cones with genuine multi-part 3D woody skeletons
#     (`bark.gdshader` + seamless WebP bark maps + `UV2` twig wind sway) and stem-pivoted 3-card cupped leaf sprays /
#     3D V-ribbed arched fronds (`foliage.gdshader` + mip-bled WebP cutouts + backlight translucency).
#   - Strict distance LODs with zero up-close impostors:
#       * Hero (`lv=2`): `0..290 m` (full multi-order branching boughs/twigs + 40..85 cupped leaf sprays / fronds)
#       * Mid  (`lv=1`): `290..2500 m` (simplified 3D branching trunk + 14..24 volumetric leaf clusters, same shaders!)
#       * Undergrowth & Ground Flora: `0..210 m` (dense ferns, cycads, shrubs, fallen logs, wildflowers, desert broom,
#         ironwood, saltbush, brinelamps, White Gills limewood/bellows/candles, Twins oases flora, Stalker Gate & Puya)
#   - Streamed off-thread via `WorkerThreadPool` into camera-snapped 64 m local buffers (zero main-thread stutter!).
class_name KratorCatchBowlFlora
extends Node3D

const ReliefScript := preload("res://krator/catch_bowl_relief.gd")

const KRand := preload("res://tests/rand/krand.gd")
const BARK_SHADER := preload("res://shaders/bark.gdshader")
const FOLIAGE_SHADER := preload("res://shaders/foliage.gdshader")

const SEED := 4409
const TREE_CELL := 105.0
const TREE_REACH := 23          # 2.415 km tree canopy horizon
const HERO_DIST := 290.0
const UNDER_CELL := 17.5
const UNDER_REACH := 11         # 192.5 m dense understory & ground flora ring
const MOVED := 36.0
const TEX_DIR := "res://data/catch-bowl/tex/"
const OASIS_SITES := ["Kolli", "Arfwai", "Stair", "Bitta", "Lasso"]

# Species metadata: `tier`: "tree" (Hero 0..290 m + Mid 290..2500 m) or "under" (0..210 m)
const SPECIES := {
	# --- Zone A: Mantis Monsoon Forest (`rain >= 920 mm`) ---
	"mantis_fig": {"tier": "tree", "h": [18.0, 34.0], "cr": [14.0, 26.0], "bark": "bark_monsoon.webp", "leaf": "leaf_fig.webp",
		"bcol": Color(0.56, 0.50, 0.44), "lcol": Color(0.52, 0.80, 0.42), "arch": "fig"},
	"monsoon_canopy": {"tier": "tree", "h": [13.0, 24.0], "cr": [10.0, 19.0], "bark": "bark_monsoon.webp", "leaf": "leaf_canopy.webp",
		"bcol": Color(0.50, 0.45, 0.40), "lcol": Color(0.58, 0.84, 0.46), "arch": "canopy"},
	"dragons_blood": {"tier": "tree", "h": [10.0, 20.0], "cr": [9.5, 18.0], "bark": "bark_incense.webp", "leaf": "leaf_strap.webp",
		"bcol": Color(0.74, 0.66, 0.58), "lcol": Color(0.46, 0.68, 0.38), "arch": "dragon"},
	"frankincense": {"tier": "tree", "h": [8.0, 15.5], "cr": [7.5, 14.0], "bark": "bark_incense.webp", "leaf": "leaf_acacia.webp",
		"bcol": Color(0.78, 0.70, 0.58), "lcol": Color(0.62, 0.82, 0.46), "arch": "gnarled"},
	"frankincense_tapped": {"tier": "tree", "h": [7.5, 14.5], "cr": [7.2, 13.5], "bark": "bark_incense.webp", "leaf": "leaf_acacia.webp",
		"bcol": Color(0.78, 0.70, 0.58), "lcol": Color(0.62, 0.82, 0.46), "arch": "frankincense_tapped"},
	"myrrh": {"tier": "tree", "h": [2.0, 4.0], "cr": [2.2, 4.4], "bark": "bark_incense.webp", "leaf": "leaf_scrub.webp",
		"bcol": Color(0.70, 0.66, 0.58), "lcol": Color(0.58, 0.70, 0.46), "arch": "myrrh"},
	"myrrh_tapped": {"tier": "tree", "h": [2.0, 4.0], "cr": [2.2, 4.4], "bark": "bark_incense.webp", "leaf": "leaf_scrub.webp",
		"bcol": Color(0.70, 0.66, 0.58), "lcol": Color(0.58, 0.70, 0.46), "arch": "myrrh_tapped"},
	"monsoon_palm": {"tier": "tree", "h": [11.0, 21.0], "cr": [6.5, 11.0], "bark": "bark_palm.webp", "leaf": "leaf_palm.webp",
		"bcol": Color(0.66, 0.60, 0.52), "lcol": Color(0.56, 0.82, 0.42), "arch": "palm"},
	"monsoon_fern": {"tier": "under", "h": [0.9, 2.1], "cr": [1.2, 2.6], "bark": "", "leaf": "leaf_fern.webp",
		"bcol": Color.WHITE, "lcol": Color(0.58, 0.88, 0.44), "arch": "fern"},
	"monsoon_cycad": {"tier": "under", "h": [1.4, 3.1], "cr": [1.8, 3.4], "bark": "bark_cycad.webp", "leaf": "leaf_cycad.webp",
		"bcol": Color(0.48, 0.42, 0.36), "lcol": Color(0.52, 0.78, 0.40), "arch": "cycad"},
	"monsoon_shrub": {"tier": "under", "h": [1.5, 3.6], "cr": [1.8, 3.8], "bark": "bark_monsoon.webp", "leaf": "leaf_fig.webp",
		"bcol": Color(0.52, 0.46, 0.38), "lcol": Color(0.56, 0.84, 0.44), "arch": "shrub"},
	"fallen_log": {"tier": "under", "h": [0.7, 1.4], "cr": [3.2, 6.5], "bark": "bark_monsoon.webp", "leaf": "leaf_fern.webp",
		"bcol": Color(0.42, 0.38, 0.30), "lcol": Color(0.54, 0.82, 0.40), "arch": "log"},
	"monsoon_forb": {"tier": "under", "h": [0.45, 1.05], "cr": [0.55, 1.25], "bark": "", "leaf": "leaf_forb.webp",
		"bcol": Color.WHITE, "lcol": Color(0.96, 0.92, 0.86), "arch": "tuft"},

	# --- Zone B: Savannah & Gallery Woodland (`rain 450..920 mm` & shores) ---
	"savanna_acacia": {"tier": "tree", "h": [9.0, 18.5], "cr": [11.0, 21.0], "bark": "bark_acacia.webp", "leaf": "leaf_acacia.webp",
		"bcol": Color(0.58, 0.50, 0.40), "lcol": Color(0.68, 0.80, 0.42), "arch": "umbrella"},
	"cucumber_tree": {"tier": "tree", "h": [7.5, 15.0], "cr": [6.0, 11.5], "bark": "bark_baobab.webp", "leaf": "leaf_canopy.webp",
		"bcol": Color(0.84, 0.78, 0.70), "lcol": Color(0.62, 0.82, 0.44), "arch": "bottle"},
	"fever_tree": {"tier": "tree", "h": [10.0, 19.5], "cr": [9.5, 17.5], "bark": "bark_incense.webp", "leaf": "leaf_acacia.webp",
		"bcol": Color(0.82, 0.84, 0.52), "lcol": Color(0.66, 0.84, 0.44), "arch": "umbrella"},
	"savanna_grass": {"tier": "under", "h": [0.9, 1.9], "cr": [1.1, 2.2], "bark": "", "leaf": "leaf_sedge.webp",
		"bcol": Color.WHITE, "lcol": Color(0.84, 0.80, 0.48), "arch": "tuft"},
	"thorn_scrub": {"tier": "under", "h": [1.1, 2.7], "cr": [1.4, 3.1], "bark": "bark_acacia.webp", "leaf": "leaf_scrub.webp",
		"bcol": Color(0.56, 0.48, 0.40), "lcol": Color(0.66, 0.74, 0.46), "arch": "shrub"},
	"desert_aloe": {"tier": "under", "h": [0.8, 1.8], "cr": [0.9, 1.9], "bark": "", "leaf": "leaf_aloe.webp",
		"bcol": Color.WHITE, "lcol": Color(0.76, 0.82, 0.66), "arch": "rosette"},
	"shore_reed": {"tier": "under", "h": [1.3, 2.7], "cr": [1.0, 2.1], "bark": "", "leaf": "leaf_reed.webp",
		"bcol": Color.WHITE, "lcol": Color(0.74, 0.82, 0.54), "arch": "tuft"},

	# --- Zone C: Arid Catch & Bitta Semiarid Scrub (`rain 15..450 mm`) ---
	"poplar_live": {"tier": "tree", "h": [8.0, 16.0], "cr": [5.5, 10.5], "bark": "bark_poplar.webp", "leaf": "leaf_poplar.webp",
		"bcol": Color(0.78, 0.74, 0.68), "lcol": Color(0.95, 0.86, 0.46), "arch": "poplar"},
	"poplar_dead": {"tier": "tree", "h": [6.5, 13.5], "cr": [3.8, 7.2], "bark": "bark_poplar.webp", "leaf": "",
		"bcol": Color(0.84, 0.80, 0.74), "lcol": Color.WHITE, "arch": "snag"},
	"tamarisk": {"tier": "tree", "h": [2.8, 6.2], "cr": [3.0, 5.8], "bark": "bark_desert.webp", "leaf": "leaf_tamarisk.webp",
		"bcol": Color(0.60, 0.52, 0.46), "lcol": Color(0.72, 0.80, 0.68), "arch": "tamarisk"},
	"desert_ironwood": {"tier": "tree", "h": [2.4, 5.6], "cr": [3.0, 6.4], "bark": "bark_desert.webp", "leaf": "leaf_scrub.webp",
		"bcol": Color(0.52, 0.46, 0.40), "lcol": Color(0.66, 0.74, 0.52), "arch": "gnarled"},
	"candelabra_cactus": {"tier": "tree", "h": [2.6, 6.6], "cr": [1.8, 3.8], "bark": "bark_ribbed.webp", "leaf": "",
		"bcol": Color(0.42, 0.58, 0.34), "lcol": Color.WHITE, "arch": "cactus"},
	"joshua_yucca": {"tier": "tree", "h": [3.0, 6.4], "cr": [2.4, 4.8], "bark": "bark_palm.webp", "leaf": "leaf_puya.webp",
		"bcol": Color(0.64, 0.58, 0.48), "lcol": Color(0.72, 0.78, 0.54), "arch": "yucca"},
	"broom": {"tier": "under", "h": [0.85, 1.95], "cr": [0.95, 2.1], "bark": "bark_desert.webp", "leaf": "leaf_needle.webp",
		"bcol": Color(0.50, 0.56, 0.38), "lcol": Color(0.66, 0.78, 0.48), "arch": "broom"},
	"saltbush": {"tier": "under", "h": [0.45, 1.15], "cr": [0.75, 1.65], "bark": "bark_desert.webp", "leaf": "leaf_saltbush.webp",
		"bcol": Color(0.66, 0.64, 0.58), "lcol": Color(0.78, 0.84, 0.76), "arch": "shrub"},
	"brinelamp": {"tier": "under", "h": [0.28, 0.62], "cr": [0.45, 0.95], "bark": "", "leaf": "leaf_brinelamp.webp",
		"bcol": Color.WHITE, "lcol": Color(0.74, 0.88, 0.80), "arch": "rosette"},

	# --- Zone D: White Gills (`biomes/gills` White country) ---
	"gills_limewood": {"tier": "tree", "h": [2.8, 5.8], "cr": [2.4, 4.8], "bark": "gills_collar.webp", "leaf": "",
		"bcol": Color(0.86, 0.85, 0.80), "lcol": Color.WHITE, "arch": "limewood"},
	"gills_bellows": {"tier": "under", "h": [0.55, 1.25], "cr": [1.4, 3.2], "bark": "gills_collar.webp", "leaf": "",
		"bcol": Color(0.84, 0.84, 0.78), "lcol": Color.WHITE, "arch": "bellows"},
	"gills_turf": {"tier": "under", "h": [0.45, 1.05], "cr": [0.65, 1.35], "bark": "", "leaf": "gills_turf.webp",
		"bcol": Color.WHITE, "lcol": Color(0.88, 0.88, 0.82), "arch": "tuft"},
	"gills_fringe": {"tier": "under", "h": [0.65, 1.45], "cr": [0.85, 1.65], "bark": "", "leaf": "gills_fringe.webp",
		"bcol": Color.WHITE, "lcol": Color(0.92, 0.70, 0.48), "arch": "rosette"},
	"gills_candle": {"tier": "under", "h": [0.65, 1.55], "cr": [1.6, 3.4], "bark": "gills_collar.webp", "leaf": "",
		"bcol": Color(0.16, 0.15, 0.14), "lcol": Color(0.45, 0.74, 1.0), "arch": "candle"},

	# --- Zone E: Montane Twins & Five Geothermal Oases (`biomes/twins`) ---
	"agate_krummholz": {"tier": "tree", "h": [2.0, 4.2], "cr": [2.8, 5.6], "bark": "bark_incense.webp", "leaf": "leaf_needle.webp",
		"bcol": Color(0.76, 0.50, 0.34), "lcol": Color(0.42, 0.58, 0.36), "arch": "krummholz"},
	"pocket_hearth": {"tier": "under", "h": [1.4, 3.0], "cr": [1.8, 3.6], "bark": "bark_acacia.webp", "leaf": "",
		"bcol": Color(0.68, 0.42, 0.26), "lcol": Color.WHITE, "arch": "hearth"},
	"sinter_cone": {"tier": "under", "h": [0.9, 2.4], "cr": [1.3, 2.8], "bark": "gills_collar.webp", "leaf": "",
		"bcol": Color(0.88, 0.84, 0.76), "lcol": Color.WHITE, "arch": "sinter"},
	"fumarole_fern": {"tier": "under", "h": [0.5, 1.15], "cr": [0.7, 1.5], "bark": "", "leaf": "leaf_fern.webp",
		"bcol": Color.WHITE, "lcol": Color(0.62, 0.92, 0.46), "arch": "fern"},
	"bobby_sedge": {"tier": "under", "h": [0.4, 0.85], "cr": [0.55, 1.15], "bark": "", "leaf": "leaf_sedge.webp",
		"bcol": Color.WHITE, "lcol": Color(0.78, 0.88, 0.66), "arch": "tuft"},

	# --- Zone F: Stalker Gate, Stalker Range & SE Outer Wall ---
	"gate_krummholz": {"tier": "tree", "h": [1.4, 3.1], "cr": [2.2, 4.6], "bark": "bark_desert.webp", "leaf": "leaf_needle.webp",
		"bcol": Color(0.48, 0.44, 0.40), "lcol": Color(0.46, 0.56, 0.38), "arch": "krummholz"},
	"shear_cushion": {"tier": "under", "h": [0.35, 0.85], "cr": [0.65, 1.55], "bark": "bark_ribbed.webp", "leaf": "",
		"bcol": Color(0.44, 0.58, 0.34), "lcol": Color.WHITE, "arch": "cushion"},
	"rime_fern": {"tier": "under", "h": [0.5, 1.1], "cr": [0.7, 1.4], "bark": "", "leaf": "leaf_fern.webp",
		"bcol": Color.WHITE, "lcol": Color(0.78, 0.88, 0.84), "arch": "fern"},
	"giant_puya": {"tier": "tree", "h": [1.8, 3.6], "cr": [1.4, 2.6], "bark": "", "leaf": "leaf_puya.webp",
		"bcol": Color.WHITE, "lcol": Color(0.76, 0.82, 0.62), "arch": "puya"},
	"alpine_poppy": {"tier": "under", "h": [0.35, 0.75], "cr": [0.45, 0.95], "bark": "", "leaf": "leaf_goldpoppy.webp",
		"bcol": Color.WHITE, "lcol": Color(0.96, 0.92, 0.82), "arch": "tuft"},
	# --- Zone G: Highland Puna Resinous Shrubland (Guari G1 `puna_tola`, Parastrephia / Baccharis) ---
	"puna_tola": {"tier": "under", "h": [0.45, 1.10], "cr": [0.65, 1.45], "bark": "bark_desert.webp", "leaf": "leaf_tamarisk.webp",
		"bcol": Color(0.46, 0.40, 0.32), "lcol": Color(0.52, 0.60, 0.36), "arch": "puna_tola"},

	# --- The puna (godot/guari/gu_puna.gd) ---
	# TOLA (Parastrephia lepidophylla, Baccharis tola): the resinous puna shrub, a knee-to-waist dome of fine dark-olive scale
	# leaves on many woody stems from one root crown; three LODs (TOLA_LODS: near, mid, far), chosen by the host by distance
	"tola": {"tier": "under", "h": [0.45, 1.15], "cr": [0.60, 1.35], "bark": "bark_desert.webp", "leaf": "leaf_needle.webp",
		"bcol": Color(0.44, 0.37, 0.30), "lcol": Color(0.68, 0.68, 0.40), "arch": "tola"},
}
## the tola's levels of detail: [tag, bucket suffix the host pushes to, near edge (m), far edge (m)]
const TOLA_LODS := [["u", 0.0, 45.0], ["m", 45.0, 120.0], ["f", 120.0, 260.0]]

var host: Node3D
var cam: Camera3D
var _buckets := {}                  # bucket_id -> MultiMeshInstance3D
var _tex_cache := {}                # filename -> ImageTexture
var _last := Vector3(1e12, 1e12, 1e12)
var _springs: PackedVector2Array = PackedVector2Array()
var _thermal_sites: Array = []
var _snap_static := {}
var _task_id := -1
var _pending_res := {}
var _mutex := Mutex.new()
var _said := 0


func _ready() -> void:
	if _buckets.is_empty():
		_build_prototypes()


func has_real_protos() -> bool:
	return not _buckets.is_empty() or FileAccess.file_exists(TEX_DIR + "bark_monsoon.webp")


func proto_count() -> int:
	return SPECIES.size()


func _exit_tree() -> void:
	if _task_id >= 0:
		WorkerThreadPool.wait_for_task_completion(_task_id)
		_task_id = -1


func is_busy() -> bool:
	return _task_id >= 0


func bind(h: Node3D, c: Camera3D) -> void:
	host = h
	cam = c
	_springs.clear()
	_thermal_sites.clear()

	var meta: Dictionary = h.meta if "meta" in h else {}
	var off: Array = meta.get("origin_offset_m", [0, 0])
	var ox := float(off[0])
	var oz := float(off[1])
	for st_any in meta.get("sites", []):
		if st_any is Dictionary:
			var st_d: Dictionary = st_any
			var nm := String(st_d.get("name", ""))
			for o: String in OASIS_SITES:
				if nm.begins_with(o):
					_springs.append(Vector2(float(st_d["x"]) - ox, float(st_d["z"]) - oz))
					break
			if String(st_d.get("id", "")) == "sz85a8i5js":
				# Ranger HQ on Lake Vapora hydrothermal shore
				_thermal_sites.append(Vector4(float(st_d["x"]) - ox, float(st_d["z"]) - oz, 1100.0, 0.85))

	for sp_any in meta.get("stops", []):
		if sp_any is Dictionary:
			var sp_d: Dictionary = sp_any
			var sid := String(sp_d.get("id", ""))
			if sid in ["twins.sinter", "twins.kettle", "twins.brazier", "twins.tarn", "twins.lookout"]:
				var rad := 780.0 if sid == "twins.brazier" else 560.0
				_thermal_sites.append(Vector4(float(sp_d["x"]) - ox, float(sp_d["z"]) - oz, rad, 1.0))

	if _buckets.is_empty():
		_build_prototypes()

	var coast_obj: RefCounted = h.coast if ("coast" in h and h.coast != null) else null
	_snap_static = {
		"nx": int(h._nx),
		"nz": int(h._nz),
		"step_m": float(h._m),
		"heights": h._heights,
		"relief": (coast_obj.relief.call("snap") if (coast_obj != null and coast_obj.relief != null) else {}),
		"rain_mm": h._rain_mm,
		"temp_c": h._temp_c,
		"cnx": int(coast_obj.cnx) if coast_obj != null else 0,
		"cnz": int(coast_obj.cnz) if coast_obj != null else 0,
		"c_step_m": float(coast_obj.c_step_m) if coast_obj != null else 1000.0,
		"c0_grid": coast_obj.c0_grid if coast_obj != null else PackedFloat32Array(),
		"cwlev_grid": coast_obj.cwlev_grid if coast_obj != null else PackedFloat32Array(),
		"crock_grid": coast_obj.crock_grid if coast_obj != null else PackedFloat32Array(),
		"cmarsh_grid": coast_obj.cmarsh_grid if coast_obj != null else PackedFloat32Array(),
		"clanh_grid": coast_obj.clanh_grid if coast_obj != null else PackedFloat32Array(),
		"f_raw_m": coast_obj.f_raw_m if coast_obj != null else PackedFloat32Array(),
		"bio_twins": coast_obj.bio_twins if coast_obj != null else PackedFloat32Array(),
		"bio_gills": coast_obj.bio_gills if coast_obj != null else PackedFloat32Array(),
		"bio_sgate": coast_obj.bio_sgate if coast_obj != null else PackedFloat32Array(),
		"bio_srange": coast_obj.bio_srange if coast_obj != null else PackedFloat32Array(),
		"springs": _springs,
		"thermal_sites": _thermal_sites,
	}

	if cam != null:
		rebuild_now(cam.global_position)
	print("  flora: %d 3D bark/foliage LOD buckets built (%d springs, %d geothermal oases)"
		% [_buckets.size(), _springs.size(), _thermal_sites.size()])


func rebuild_now(cam_pos: Vector3) -> void:
	if _task_id >= 0:
		WorkerThreadPool.wait_for_task_completion(_task_id)
		_task_id = -1
	_pending_res.clear()
	_last = cam_pos
	if _snap_static.is_empty():
		return
	var built := _build_flora_buffers(_snap_static, cam_pos)
	_apply_buffers(built)


func _process(_d: float) -> void:
	if host == null or cam == null or _snap_static.is_empty():
		return
	if _task_id >= 0 and WorkerThreadPool.is_task_completed(_task_id):
		WorkerThreadPool.wait_for_task_completion(_task_id)
		_task_id = -1
		_mutex.lock()
		var done := _pending_res
		_pending_res = {}
		_mutex.unlock()
		if not done.is_empty():
			_apply_buffers(done)

	if _task_id >= 0:
		return

	var p := cam.global_position
	if Vector2(p.x - _last.x, p.z - _last.z).length() < MOVED:
		return
	_last = p
	var snap_c := _snap_static
	var cam_c := p
	_task_id = WorkerThreadPool.add_task(func() -> void:
		var res := _build_flora_buffers(snap_c, cam_c)
		_mutex.lock()
		_pending_res = res
		_mutex.unlock()
	)


func _apply_buffers(res: Dictionary) -> void:
	var origin_v: Vector3 = res["origin"]
	global_position = origin_v
	var bufs: Dictionary = res["bufs"]
	var total_inst := 0
	for bid: String in _buckets:
		var mmi: MultiMeshInstance3D = _buckets[bid]
		if bufs.has(bid):
			var b: PackedFloat32Array = bufs[bid]
			var cnt := int(b.size() / 16)
			mmi.multimesh.instance_count = cnt
			if cnt > 0:
				mmi.multimesh.buffer = b
			mmi.visible = cnt > 0
			total_inst += cnt
		else:
			mmi.multimesh.instance_count = 0
			mmi.visible = false
	if _said < 3:
		_said += 1
		print("  flora streamed around (%.0f, %.0f): %d 3D multi-part instances" % [_last.x, _last.z, total_inst])


# Backward-compatible 4..6 arg signature validated by `catch_bowl_test.gd` Check #18!
# Mantis's Socotran monsoon forest & savanna species rule (900..1,553 mm/yr pocket on the Bowl's SW shore)
func _mantis_species_for(rain_mm: float, slope: float, u: float, u_sp: float) -> String:
	if slope > 0.36 or rain_mm < 900.0:
		return ""
	if rain_mm >= 1260.0:
		if u < 0.24:
			return ""
		if u_sp < 0.14:
			return "mantis_fig"
		if u_sp < 0.36:
			return "dragon_blood"
		if u_sp < 0.56:
			return "sterculia"
		if u_sp < 0.74:
			return "frankincense"
		if u_sp < 0.88:
			return "pomegranate"
		return "date_palm"
	if rain_mm >= 1060.0:
		if u < 0.42:
			return ""
		if u_sp < 0.30:
			return "dragon_blood"
		if u_sp < 0.48:
			return "frankincense"
		if u_sp < 0.64:
			return "cucumber_tree"
		if u_sp < 0.78:
			return "mesquite"
		if u_sp < 0.90:
			return "date_palm"
		return "bottle_tree"
	if u < 0.66:
		return ""
	if u_sp < 0.28:
		return "mesquite"
	if u_sp < 0.50:
		return "cucumber_tree"
	if u_sp < 0.68:
		return "bottle_tree"
	if u_sp < 0.84:
		return "candelabra"
	return "desert_rose"


func _species_for(g: float, slope: float, wkm: float, u: float, rain_mm := 40.0, temp_c := 20.0) -> String:
	if rain_mm >= 780.0 and temp_c >= 14.0:
		if slope > 0.34:
			return ""
		if rain_mm >= 1020.0:
			if slope > 0.18:
				return "dragons_blood" if u > 0.45 else "frankincense"
			if u > 0.72:
				return "mantis_fig"
			if u > 0.50:
				return "monsoon_canopy"
			if u > 0.34:
				return "dragons_blood"
			if u > 0.20:
				return "monsoon_palm"
			if u > 0.08:
				return "frankincense"
			return "cucumber_tree"
		if slope > 0.22:
			return "frankincense" if u > 0.50 else ""
		if u > 0.68:
			return "savanna_acacia"
		if u > 0.50:
			return "fever_tree" if wkm < 3.5 else "dragons_blood"
		if u > 0.34:
			return "cucumber_tree"
		if u > 0.16:
			return "frankincense"
		return ""

	if slope > 0.12:
		return ""
	if g < -800.0 and slope < 0.03:
		if u > 0.93:
			return "brinelamp"
		if u > 0.84:
			return "saltbush"
		return ""
	if wkm < 8.0:
		if u > 0.62:
			return "poplar_live"
		if u > 0.46:
			return "tamarisk"
		if u > 0.34:
			return "desert_ironwood"
		return ""
	if wkm < 40.0:
		if u > 0.88:
			return "poplar_dead"
		if u > 0.76:
			return "tamarisk"
		if u > 0.64:
			return "broom"
		return ""
	if g < 2600.0:
		if u > 0.90:
			return "broom"
		if u > 0.86:
			return "saltbush"
		return ""
	return ""


# ==============================================================================
# OFF-THREAD SPATIAL STREAMING (`WorkerThreadPool` safe — reads only `snap`)
# ==============================================================================

static func _bilerp_f(g: PackedFloat32Array, w: int, h: int, fx: float, fz: float) -> float:
	var ix := clampi(int(fx), 0, w - 2)
	var iz := clampi(int(fz), 0, h - 2)
	var tx := clampf(fx - float(ix), 0.0, 1.0)
	var tz := clampf(fz - float(iz), 0.0, 1.0)
	var i00 := iz * w + ix
	return lerpf(lerpf(g[i00], g[i00 + 1], tx), lerpf(g[i00 + w], g[i00 + w + 1], tx), tz)


static func _sample_h(snap: Dictionary, wx: float, wz: float) -> float:
	var nx: int = int(snap["nx"])
	var nz: int = int(snap["nz"])
	var step_m: float = float(snap["step_m"])
	var heights: PackedFloat32Array = snap["heights"]
	if nx < 2:
		return 0.0
	var fx0 := clampf(wx / step_m, 0.0, float(nx - 1))
	var fz0 := clampf(wz / step_m, 0.0, float(nz - 1))
	var ix := mini(int(fx0), nx - 2)
	var iz := mini(int(fz0), nz - 2)
	var tx := fx0 - float(ix)
	var tz := fz0 - float(iz)
	var h00 := heights[iz * nx + ix]
	var h10 := heights[iz * nx + ix + 1]
	var h01 := heights[(iz + 1) * nx + ix]
	var h11 := heights[(iz + 1) * nx + ix + 1]
	var h_raw := (h00 + tx * (h10 - h00) + tz * (h01 - h00)) if (tx + tz <= 1.0) else (h11 + (1.0 - tx) * (h01 - h11) + (1.0 - tz) * (h10 - h11))
	if snap.has("relief"):
		h_raw += ReliefScript.at_snap(snap["relief"], wx, wz)

	var cnx: int = int(snap["cnx"])
	if cnx < 2:
		return h_raw
	var f_raw_m: PackedFloat32Array = snap["f_raw_m"]
	if absf(f_raw_m[iz * nx + ix]) > 5800.0:
		return h_raw
	var cnz: int = int(snap["cnz"])
	var c_step_m: float = float(snap["c_step_m"])
	var cgx := clampf(wx / c_step_m, 0.0, float(cnx - 1))
	var cgz := clampf(wz / c_step_m, 0.0, float(cnz - 1))
	var c := _bilerp_f(snap["c0_grid"], cnx, cnz, cgx, cgz)
	if absf(c) > 4600.0:
		return h_raw
	var rw := _bilerp_f(snap["crock_grid"], cnx, cnz, cgx, cgz)
	var mw := _bilerp_f(snap["cmarsh_grid"], cnx, cnz, cgx, cgz)
	var lv := _bilerp_f(snap["cwlev_grid"], cnx, cnz, cgx, cgz)
	var h_land := _bilerp_f(snap["clanh_grid"], cnx, cnz, cgx, cgz)
	var beach_slope := lerpf(lerpf(0.034, 0.011, mw), 0.26, rw)
	var shoal_slope := lerpf(lerpf(0.026, 0.014, mw), 0.16, rw)
	var h_prof := h_raw
	if c >= 0.0:
		var rise := 0.38 + c * beach_slope
		if h_raw < lv + 1.5:
			var spit_t := smoothstep(80.0, lerpf(1100.0, 550.0, rw), c)
			h_prof = lerpf(lv + rise, maxf(h_land, lv + rise), spit_t)
		else:
			h_prof = lerpf(lv + rise, h_raw, smoothstep(0.0, 160.0, c))
		h_prof = maxf(h_prof, lv + minf(0.38 + c * 0.018, 4.5))
	else:
		var d_s := -c
		var drop := 0.45 + d_s * shoal_slope
		h_prof = minf(lerpf(lv - drop, minf(minf(h_raw, lv - 1.2), lv - drop * 0.55), smoothstep(90.0, 1500.0, d_s)), lv - minf(0.42 + d_s * 0.020, 6.0))
	return lerpf(h_raw, h_prof, 1.0 - smoothstep(3200.0, 4500.0, absf(c)))


static func _append_inst(lists: Dictionary, bid: String, b: Basis, pos: Vector3, col: Color) -> void:
	# a host's cleared grounds (`snap.clear_discs`: [Vector3(x, z, r)] in world metres; the bands' camp grounds): nothing
	# grows on them. Absent for every host that sets none, as before
	if lists.has("__clear"):
		var o: Vector3 = lists["__origin"]
		for d: Vector3 in (lists["__clear"] as Array):
			var dx: float = pos.x + o.x - d.x
			var dz: float = pos.z + o.z - d.y
			if dx * dx + dz * dz < d.z * d.z:
				return
	var arr: Array
	if lists.has(bid):
		arr = lists[bid]
	else:
		arr = []
		lists[bid] = arr
	arr.append(b.x.x); arr.append(b.y.x); arr.append(b.z.x); arr.append(pos.x)
	arr.append(b.x.y); arr.append(b.y.y); arr.append(b.z.y); arr.append(pos.y)
	arr.append(b.x.z); arr.append(b.y.z); arr.append(b.z.z); arr.append(pos.z)
	arr.append(col.r); arr.append(col.g); arr.append(col.b); arr.append(1.0)


static func _push_species_inst(lists: Dictionary, sp_key: String, lod_tag: String, b: Basis, pos: Vector3, col: Color) -> void:
	var sp: Dictionary = SPECIES[sp_key]
	var has_bark := String(sp["bark"]) != "" or sp_key == "gills_candle"
	var has_leaf := String(sp["leaf"]) != ""
	if sp_key in ["candelabra_cactus", "gills_limewood", "gills_bellows", "pocket_hearth", "sinter_cone", "shear_cushion"]:
		has_bark = true
	if sp_key == "gills_candle":
		_append_inst(lists, sp_key + "_" + lod_tag + "_bark", b, pos, Color.WHITE)
		_append_inst(lists, sp_key + "_" + lod_tag + "_flame", b, pos, Color.WHITE)
		return
	if has_bark:
		_append_inst(lists, sp_key + "_" + lod_tag + "_bark", b, pos, col)
	if has_leaf:
		_append_inst(lists, sp_key + "_" + lod_tag + "_leaf", b, pos, col)


static func _build_flora_buffers(snap: Dictionary, cam_pos: Vector3) -> Dictionary:
	var ox := floorf(cam_pos.x / 64.0) * 64.0
	var oy := floorf(cam_pos.y / 64.0) * 64.0
	var oz := floorf(cam_pos.z / 64.0) * 64.0
	var origin_v := Vector3(ox, oy, oz)

	var nx: int = int(snap["nx"])
	var nz: int = int(snap["nz"])
	var step_m: float = float(snap["step_m"])
	var max_wx := float(nx - 1) * step_m
	var max_wz := float(nz - 1) * step_m
	var cnx: int = int(snap["cnx"])
	var cnz: int = int(snap["cnz"])
	var c_step_m: float = float(snap["c_step_m"])
	var springs: PackedVector2Array = snap["springs"]
	var therm_sites: Array = snap["thermal_sites"]

	var lists := {}   # bucket_id -> Array
	var clear_all: Array = snap.get("clear_discs", [])
	if not clear_all.is_empty():
		# only the discs within the flora's reach of the camera
		var near_d: Array = []
		for d: Vector3 in clear_all:
			if Vector2(d.x - cam_pos.x, d.y - cam_pos.z).length() < 6000.0 + d.z:
				near_d.append(d)
		if not near_d.is_empty():
			lists["__clear"] = near_d
			lists["__origin"] = origin_v

	# --- PASS 1: MACRO TREE & TALL SUCCULENT / KRUMMHOLZ GRID (`0..2420 m`, split into Hero `lv2` + Mid `lv1`) ---
	var cx := int(floorf(cam_pos.x / TREE_CELL))
	var cz := int(floorf(cam_pos.z / TREE_CELL))
	var max_tree_d := TREE_CELL * float(TREE_REACH)

	for dz: int in range(-TREE_REACH, TREE_REACH + 1):
		for dx: int in range(-TREE_REACH, TREE_REACH + 1):
			var ix := cx + dx
			var iz := cz + dz
			var wx0 := (float(ix) + 0.5) * TREE_CELL
			var wz0 := (float(iz) + 0.5) * TREE_CELL
			if wx0 < 20.0 or wz0 < 20.0 or wx0 > max_wx - 20.0 or wz0 > max_wz - 20.0:
				continue
			var cell_d := Vector2(wx0 - cam_pos.x, wz0 - cam_pos.z).length()
			if cell_d > max_tree_d + TREE_CELL:
				continue

			var gx := clampf(wx0 / step_m, 0.0, float(nx - 1))
			var gz := clampf(wz0 / step_m, 0.0, float(nz - 1))
			var coast_c := 9999.0
			if cnx >= 2:
				coast_c = _bilerp_f(snap["c0_grid"], cnx, cnz, clampf(wx0 / c_step_m, 0.0, float(cnx - 1)), clampf(wz0 / c_step_m, 0.0, float(cnz - 1)))
				if coast_c < 4.0:
					continue

			var rain := _bilerp_f(snap["rain_mm"], nx, nz, gx, gz)
			var temp := _bilerp_f(snap["temp_c"], nx, nz, gx, gz)
			var twins_w := _bilerp_f(snap["bio_twins"], nx, nz, gx, gz)
			var gills_w := _bilerp_f(snap["bio_gills"], nx, nz, gx, gz)
			var sgate_w := _bilerp_f(snap["bio_sgate"], nx, nz, gx, gz)
			var srange_w := _bilerp_f(snap["bio_srange"], nx, nz, gx, gz)

			var g0 := _sample_h(snap, wx0, wz0)
			var dhx := (_sample_h(snap, wx0 + 35.0, wz0) - _sample_h(snap, wx0 - 35.0, wz0)) / 70.0
			var dhz := (_sample_h(snap, wx0, wz0 + 35.0) - _sample_h(snap, wx0, wz0 - 35.0)) / 70.0
			var slope := sqrt(dhx * dhx + dhz * dhz)
			if slope > 0.36:
				continue

			var wkm := maxf(0.0, coast_c) / 1000.0
			for sp: Vector2 in springs:
				var dk := Vector2(wx0 - sp.x, wz0 - sp.y).length() / 1000.0
				if dk < wkm:
					wkm = dk

			var therm_w := 0.0
			for ts_any in therm_sites:
				var ts: Vector4 = ts_any
				var dr := Vector2(wx0 - ts.x, wz0 - ts.y).length() / maxf(ts.z, 50.0)
				if dr < 1.25:
					therm_w = maxf(therm_w, (1.0 - smoothstep(0.35, 1.25, dr)) * ts.w)

			var h0 := KRand.cell(SEED, ix, iz)
			var clump := KRand.unit(KRand.cell(SEED + 77, ix >> 2, iz >> 2))

			# Determine tree count & candidate pool for this 105 m cell
			var n_trees := 0
			var zone := "arid"
			if rain >= 920.0 and temp >= 13.0:
				zone = "monsoon"
				n_trees = 7 if rain >= 1150.0 else 5
				if clump < 0.14:
					n_trees = 2
			elif rain >= 460.0 and temp >= 12.0:
				zone = "savanna"
				n_trees = 3 if clump > 0.24 else 1
			elif gills_w > 0.24 and g0 >= 2900.0 and g0 <= 5600.0:
				zone = "gills"
				n_trees = 2 if clump > 0.32 else 0
			elif therm_w > 0.18 and twins_w > 0.20:
				zone = "twins_oasis"
				n_trees = 3
			elif sgate_w > 0.28 and g0 < 3050.0 and slope < 0.24:
				zone = "sgate"
				n_trees = 2 if clump > 0.36 else 0
			elif srange_w > 0.18 and srange_w < 0.70 and g0 >= 2700.0 and g0 <= 4900.0 and rain >= 55.0:
				zone = "outer_wall"
				n_trees = 2 if clump > 0.38 else 0
			elif wkm < 7.5 and g0 > -700.0 and g0 < 4800.0 and twins_w < 0.35:
				zone = "oasis"
				n_trees = 3 if wkm < 2.8 else (2 if clump > 0.28 else 1)
			elif wkm < 38.0 and g0 > -650.0 and g0 < 2800.0 and slope < 0.14 and twins_w < 0.25 and srange_w < 0.30:
				zone = "semiarid"
				n_trees = 1 if (clump > 0.52 and KRand.unit(h0) > 0.42) else 0

			for j: int in n_trees:
				var hj := KRand.mix32(h0 + j * 40503 + 17)
				var jx := wx0 + (KRand.unit(hj) - 0.5) * TREE_CELL * 0.92
				var jz := wz0 + (KRand.unit(KRand.mix32(hj + 1)) - 0.5) * TREE_CELL * 0.92
				var d_cam := Vector2(jx - cam_pos.x, jz - cam_pos.z).length()
				if d_cam > max_tree_d or d_cam < 2.4:
					continue
				if cnx >= 2 and _bilerp_f(snap["c0_grid"], cnx, cnz, clampf(jx / c_step_m, 0.0, float(cnx - 1)), clampf(jz / c_step_m, 0.0, float(cnz - 1))) < 3.5:
					continue

				var u_sp := KRand.unit(KRand.mix32(hj + 2))
				var sp_key := ""
				if zone == "monsoon":
					if slope > 0.18:
						sp_key = "dragons_blood" if u_sp > 0.42 else "frankincense"
					elif u_sp > 0.72:
						sp_key = "mantis_fig"
					elif u_sp > 0.46:
						sp_key = "monsoon_canopy"
					elif u_sp > 0.28:
						sp_key = "dragons_blood"
					elif u_sp > 0.14:
						sp_key = "monsoon_palm"
					else:
						sp_key = "frankincense"
				elif zone == "savanna":
					if coast_c < 260.0 and u_sp > 0.35:
						sp_key = "fever_tree" if u_sp > 0.62 else "monsoon_palm"
					elif u_sp > 0.54:
						sp_key = "savanna_acacia"
					elif u_sp > 0.28:
						sp_key = "cucumber_tree"
					else:
						sp_key = "dragons_blood" if rain > 680.0 else "desert_ironwood"
				elif zone == "gills":
					var rf := absf(sin((jx * 0.0042 + jz * 0.0031) + 1.8 * sin(jx * 0.0011 - jz * 0.0014)))
					if rf > 0.14 and rf < 0.65:
						sp_key = "gills_limewood"
				elif zone == "twins_oasis":
					sp_key = "agate_krummholz"
				elif zone == "sgate":
					sp_key = "gate_krummholz"
				elif zone == "outer_wall":
					sp_key = "giant_puya" if u_sp > 0.38 else "gate_krummholz"
				elif zone == "oasis":
					if u_sp > 0.64:
						sp_key = "poplar_live"
					elif u_sp > 0.42:
						sp_key = "tamarisk"
					elif u_sp > 0.24:
						sp_key = "desert_ironwood"
					elif u_sp > 0.11:
						sp_key = "candelabra_cactus" if g0 < 2200.0 else "joshua_yucca"
					else:
						sp_key = "joshua_yucca"
				elif zone == "semiarid":
					if u_sp > 0.72:
						sp_key = "poplar_dead"
					elif u_sp > 0.46:
						sp_key = "desert_ironwood"
					elif u_sp > 0.24:
						sp_key = "candelabra_cactus"
					else:
						sp_key = "joshua_yucca"

				if sp_key == "":
					continue
				var gy := _sample_h(snap, jx, jz)
				var sp_d: Dictionary = SPECIES[sp_key]
				var h_rng: Array = sp_d["h"]
				var cr_rng: Array = sp_d["cr"]
				var hh := lerpf(float(h_rng[0]), float(h_rng[1]), KRand.unit(KRand.mix32(hj + 3)))
				var cr := lerpf(float(cr_rng[0]), float(cr_rng[1]), KRand.unit(KRand.mix32(hj + 4)))
				var yaw := KRand.unit(KRand.mix32(hj + 5)) * TAU
				var tilt_x := (KRand.unit(KRand.mix32(hj + 6)) - 0.5) * 0.08
				var b_tf := (Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, tilt_x)).scaled(Vector3(cr, hh, cr))
				var sh := 0.86 + 0.26 * KRand.unit(KRand.mix32(hj + 7))
				var warm := 0.94 + 0.12 * KRand.unit(KRand.mix32(hj + 8))
				var vcol := Color(sh * warm, sh, sh * (2.0 - warm))
				var lod_tag := "lv2" if d_cam <= HERO_DIST else "lv1"
				_push_species_inst(lists, sp_key, lod_tag, b_tf, Vector3(jx - ox, gy - oy - 0.08, jz - oz), vcol)

	# --- PASS 2: DENSE CLOSE UNDERGROWTH & GROUND FLORA RING (`0..192 m`) ---
	var gh_cam := _sample_h(snap, cam_pos.x, cam_pos.z)
	if cam_pos.y - gh_cam < 220.0:
		var ucx := int(floorf(cam_pos.x / UNDER_CELL))
		var ucz := int(floorf(cam_pos.z / UNDER_CELL))
		var max_u_d := UNDER_CELL * float(UNDER_REACH)

		for udz: int in range(-UNDER_REACH, UNDER_REACH + 1):
			for udx: int in range(-UNDER_REACH, UNDER_REACH + 1):
				var uix := ucx + udx
				var uiz := ucz + udz
				var ux0 := (float(uix) + 0.5) * UNDER_CELL
				var uz0 := (float(uiz) + 0.5) * UNDER_CELL
				if ux0 < 10.0 or uz0 < 10.0 or ux0 > max_wx - 10.0 or uz0 > max_wz - 10.0:
					continue
				if Vector2(ux0 - cam_pos.x, uz0 - cam_pos.z).length() > max_u_d:
					continue

				var gx := clampf(ux0 / step_m, 0.0, float(nx - 1))
				var gz := clampf(uz0 / step_m, 0.0, float(nz - 1))
				var coast_c := 9999.0
				if cnx >= 2:
					coast_c = _bilerp_f(snap["c0_grid"], cnx, cnz, clampf(ux0 / c_step_m, 0.0, float(cnx - 1)), clampf(uz0 / c_step_m, 0.0, float(cnz - 1)))
					if coast_c < 1.8:
						continue

				var rain := _bilerp_f(snap["rain_mm"], nx, nz, gx, gz)
				var temp := _bilerp_f(snap["temp_c"], nx, nz, gx, gz)
				var twins_w := _bilerp_f(snap["bio_twins"], nx, nz, gx, gz)
				var gills_w := _bilerp_f(snap["bio_gills"], nx, nz, gx, gz)
				var sgate_w := _bilerp_f(snap["bio_sgate"], nx, nz, gx, gz)
				var srange_w := _bilerp_f(snap["bio_srange"], nx, nz, gx, gz)
				var g0 := _sample_h(snap, ux0, uz0)
				var dhx := (_sample_h(snap, ux0 + 12.0, uz0) - _sample_h(snap, ux0 - 12.0, uz0)) / 24.0
				var dhz := (_sample_h(snap, ux0, uz0 + 12.0) - _sample_h(snap, ux0, uz0 - 12.0)) / 24.0
				var slope := sqrt(dhx * dhx + dhz * dhz)
				if slope > 0.36:
					continue

				var d_spring := 1.0e9
				for sp: Vector2 in springs:
					var ds := Vector2(ux0 - sp.x, uz0 - sp.y).length()
					if ds < d_spring:
						d_spring = ds

				var therm_dr := 99.0
				for ts_any in therm_sites:
					var ts: Vector4 = ts_any
					var dr := Vector2(ux0 - ts.x, uz0 - ts.y).length() / maxf(ts.z, 50.0)
					if dr < therm_dr:
						therm_dr = dr

				var hu0 := KRand.cell(SEED + 991, uix, uiz)
				var n_u := 0
				var u_mode := ""
				if rain >= 920.0 and temp >= 13.0:
					u_mode = "monsoon"
					n_u = 4
				elif rain >= 460.0 and temp >= 12.0:
					u_mode = "savanna"
					n_u = 2 if KRand.unit(hu0) > 0.25 else 1
				elif coast_c < 95.0 and g0 > -1200.0 and g0 < 2600.0 and rain >= 180.0:
					u_mode = "shore"
					n_u = 3
				elif therm_dr < 1.15:
					u_mode = "thermal"
					n_u = 3
				elif gills_w > 0.22 and g0 >= 2900.0 and g0 <= 5800.0:
					u_mode = "gills"
					n_u = 2 if KRand.unit(hu0) > 0.28 else 1
				elif twins_w > 0.30 and g0 < 5400.0:
					u_mode = "twins_cold"
					n_u = 1 if KRand.unit(hu0) > 0.62 else 0
				elif sgate_w > 0.25 and g0 < 3400.0:
					u_mode = "sgate"
					n_u = 2 if KRand.unit(hu0) > 0.35 else 1
				elif srange_w > 0.20 and g0 < 6100.0:
					u_mode = "alpine"
					n_u = 1 if KRand.unit(hu0) > 0.55 else 0
				elif d_spring < 7500.0:
					u_mode = "bitta_oasis"
					n_u = 2 if KRand.unit(hu0) > 0.22 else 1
				elif g0 < -800.0 and slope < 0.03:
					u_mode = "saltpan"
					n_u = 1 if KRand.unit(hu0) > 0.86 else 0
				elif g0 < 2700.0 and slope < 0.14:
					u_mode = "desert_scrub"
					n_u = 1 if KRand.unit(hu0) > 0.68 else 0

				for k: int in n_u:
					var hk := KRand.mix32(hu0 + k * 29791 + 5)
					var px := ux0 + (KRand.unit(hk) - 0.5) * UNDER_CELL * 0.90
					var pz := uz0 + (KRand.unit(KRand.mix32(hk + 1)) - 0.5) * UNDER_CELL * 0.90
					var dc := Vector2(px - cam_pos.x, pz - cam_pos.z).length()
					if dc > max_u_d or dc < 1.5:
						continue
					var u_s := KRand.unit(KRand.mix32(hk + 2))
					var sk := ""
					if u_mode == "monsoon":
						if coast_c < 55.0 and u_s > 0.55:
							sk = "shore_reed"
						elif u_s > 0.62:
							sk = "monsoon_fern"
						elif u_s > 0.36:
							sk = "monsoon_shrub"
						elif u_s > 0.18:
							sk = "monsoon_cycad"
						elif u_s > 0.07:
							sk = "monsoon_forb"
						else:
							sk = "fallen_log"
					elif u_mode == "savanna":
						if coast_c < 70.0 and u_s > 0.45:
							sk = "shore_reed"
						elif u_s > 0.58:
							sk = "thorn_scrub"
						elif u_s > 0.30:
							sk = "savanna_grass"
						elif u_s > 0.12:
							sk = "desert_aloe"
						else:
							sk = "monsoon_forb"
					elif u_mode == "shore":
						sk = "shore_reed" if u_s > 0.30 else "tamarisk"
					elif u_mode == "thermal":
						if therm_dr < 0.32:
							sk = "sinter_cone" if u_s > 0.55 else "bobby_sedge"
						elif u_s > 0.68:
							sk = "pocket_hearth"
						elif u_s > 0.36:
							sk = "fumarole_fern"
						else:
							sk = "bobby_sedge"
					elif u_mode == "gills":
						var fiss := sin((px * 0.0042 + pz * 0.0031) + 1.8 * sin(px * 0.0011 - pz * 0.0014))
						var dry_gill := sin(px * 0.0017 - pz * 0.0023) > 0.35
						if absf(fiss) < 0.16 and dry_gill and dc > 8.0:
							sk = "gills_candle"
						elif absf(fiss) < 0.24:
							sk = "gills_bellows" if u_s > 0.48 else "gills_fringe"
						else:
							sk = "gills_turf"
					elif u_mode == "twins_cold":
						sk = "shear_cushion"
					elif u_mode == "sgate":
						if coast_c < 220.0:
							sk = "rime_fern" if u_s > 0.40 else "bobby_sedge"
						else:
							sk = "shear_cushion" if u_s > 0.42 else "savanna_grass"
					elif u_mode == "alpine":
						sk = "alpine_poppy" if (g0 < 4600.0 and u_s > 0.58) else "shear_cushion"
					elif u_mode == "bitta_oasis":
						if u_s > 0.62:
							sk = "broom"
						elif u_s > 0.34:
							sk = "saltbush"
						elif u_s > 0.14:
							sk = "thorn_scrub"
						else:
							sk = "desert_aloe"
					elif u_mode == "saltpan":
						sk = "brinelamp" if u_s > 0.52 else "saltbush"
					elif u_mode == "desert_scrub":
						sk = "broom" if u_s > 0.45 else "saltbush"

					if sk == "":
						continue
					var gy_u := _sample_h(snap, px, pz)
					var usd: Dictionary = SPECIES[sk]
					var hr: Array = usd["h"]
					var cr_a: Array = usd["cr"]
					var uh := lerpf(float(hr[0]), float(hr[1]), KRand.unit(KRand.mix32(hk + 3)))
					var ucr := lerpf(float(cr_a[0]), float(cr_a[1]), KRand.unit(KRand.mix32(hk + 4)))
					var uyaw := KRand.unit(KRand.mix32(hk + 5)) * TAU
					var ub := Basis(Vector3.UP, uyaw).scaled(Vector3(ucr, uh, ucr))
					var ush := 0.86 + 0.26 * KRand.unit(KRand.mix32(hk + 6))
					var ucol := Color(ush, ush, ush)
					var lt := "u" if String(usd["tier"]) == "under" else "lv2"
					_push_species_inst(lists, sk, lt, ub, Vector3(px - ox, gy_u - oy - 0.04, pz - oz), ucol)

	var out_bufs := {}
	for bid: String in lists:
		if bid.begins_with("__"):
			continue
		out_bufs[bid] = PackedFloat32Array(lists[bid] as Array)
	return {"origin": origin_v, "bufs": out_bufs}


# ==============================================================================
# PROTOTYPE MESH & SHADER BUILDERS (3D Branching Bark + Stem-Pivoted Foliage)
# ==============================================================================

func _get_tex(fn: String) -> ImageTexture:
	if fn == "":
		return null
	if _tex_cache.has(fn):
		return _tex_cache[fn]
	var path := TEX_DIR + fn
	if not FileAccess.file_exists(path):
		return null
	var bytes := FileAccess.get_file_as_bytes(path)
	if bytes.is_empty():
		return null
	var im := Image.new()
	if im.load_webp_from_buffer(bytes) != OK:
		return null
	im.generate_mipmaps()
	var tex := ImageTexture.create_from_image(im)
	_tex_cache[fn] = tex
	return tex


static func _srgb_color_to_vec3_lin(c: Color) -> Vector3:
	var r := c.r / 12.92 if c.r <= 0.04045 else pow((c.r + 0.055) / 1.055, 2.4)
	var g := c.g / 12.92 if c.g <= 0.04045 else pow((c.g + 0.055) / 1.055, 2.4)
	var b := c.b / 12.92 if c.b <= 0.04045 else pow((c.b + 0.055) / 1.055, 2.4)
	return Vector3(r, g, b)


func _make_bark_mat(tex_fn: String, tint_srgb: Color, wind_amp := 0.028) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = BARK_SHADER
	var tx := _get_tex(tex_fn)
	mat.set_shader_parameter("has_tex", tx != null)
	if tx != null:
		mat.set_shader_parameter("albedo_tex", tx)
	mat.set_shader_parameter("colour", _srgb_color_to_vec3_lin(tint_srgb) * (1.85 if tx != null else 1.0))
	mat.set_shader_parameter("srgb_vcol", true)
	mat.set_shader_parameter("wind_uv2", true)
	mat.set_shader_parameter("wind_a", wind_amp)
	return mat


func _make_leaf_mat(tex_fn: String, tint_srgb: Color, sway_amp := 0.048) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = FOLIAGE_SHADER
	var tx := _get_tex(tex_fn)
	mat.set_shader_parameter("has_tex", tx != null)
	if tx != null:
		mat.set_shader_parameter("albedo_tex", tx)
	mat.set_shader_parameter("colour", _srgb_color_to_vec3_lin(tint_srgb) * 1.42)
	mat.set_shader_parameter("flip_v", true)
	mat.set_shader_parameter("alpha_test", 0.36)
	mat.set_shader_parameter("srgb_vcol", true)
	mat.set_shader_parameter("sway_a", sway_amp)
	mat.set_shader_parameter("sway_c", 0.0)
	mat.set_shader_parameter("sway_w", Vector3(0.0, 1.0, 0.0))
	mat.set_shader_parameter("back_light", 0.34)
	return mat


func _register_bucket(bid: String, mesh: ArrayMesh, mat: ShaderMaterial, r_begin: float, r_end: float, cast_sh: bool) -> void:
	if mesh == null or mesh.get_surface_count() == 0:
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = false
	mm.mesh = mesh
	mm.instance_count = 0
	var mmi := MultiMeshInstance3D.new()
	mmi.name = bid
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.visibility_range_begin = r_begin
	mmi.visibility_range_end = r_end
	mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_sh else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.visible = false
	add_child(mmi)
	_buckets[bid] = mmi


func _build_prototypes() -> void:
	for sp_key: String in SPECIES:
		var sp: Dictionary = SPECIES[sp_key]
		var tier := String(sp["tier"])
		var b_fn := String(sp["bark"])
		var l_fn := String(sp["leaf"])
		var b_col: Color = sp["bcol"]
		var l_col: Color = sp["lcol"]
		var arch := String(sp["arch"])

		if arch == "tola":
			# three meshes, one bucket pair each; the host tags each plant by its distance (gu_puna.gd)
			var tb := _make_bark_mat(b_fn, b_col, 0.012)
			var tl := _make_leaf_mat(l_fn, l_col, 0.026)
			for li: int in TOLA_LODS.size():
				var tp := _build_arch_meshes(arch, li == 0, sp_key.hash(), li)
				var tag := String((TOLA_LODS[li] as Array)[0])
				if tp[0] != null:
					_register_bucket(sp_key + "_" + tag + "_bark", tp[0], tb, 0.0, 260.0, li == 0)
				if tp[1] != null:
					_register_bucket(sp_key + "_" + tag + "_leaf", tp[1], tl, 0.0, 260.0, li < 2)
			continue

		if sp_key == "gills_candle":
			var crust_mat := _make_bark_mat(b_fn, b_col, 0.0)
			var flame_mat := ShaderMaterial.new()
			flame_mat.shader = BARK_SHADER
			flame_mat.set_shader_parameter("has_tex", false)
			flame_mat.set_shader_parameter("mode", 5)
			flame_mat.set_shader_parameter("colour", Vector3(0.18, 0.42, 0.95))
			flame_mat.set_shader_parameter("emissive", Vector3(0.28, 0.62, 1.35))
			flame_mat.set_shader_parameter("night_k", Vector2(0.55, 1.65))
			flame_mat.set_shader_parameter("hang_a", 0.06)
			flame_mat.set_shader_parameter("srgb_vcol", true)
			var pair_c := _build_arch_meshes(arch, true, sp_key.hash())
			_register_bucket(sp_key + "_u_bark", pair_c[0], crust_mat, 0.0, 220.0, false)
			_register_bucket(sp_key + "_u_flame", pair_c[1], flame_mat, 0.0, 220.0, false)
			continue

		var b_mat := _make_bark_mat(b_fn, b_col) if (b_fn != "" or arch in ["cactus", "limewood", "bellows", "hearth", "sinter", "cushion"]) else null
		var l_mat := _make_leaf_mat(l_fn, l_col, 0.052 if tier == "tree" else 0.036) if l_fn != "" else null

		if tier == "tree":
			var hero_pair := _build_arch_meshes(arch, true, sp_key.hash())
			var mid_pair := _build_arch_meshes(arch, false, sp_key.hash() + 31)
			if b_mat != null and hero_pair[0] != null:
				_register_bucket(sp_key + "_lv2_bark", hero_pair[0], b_mat, 0.0, HERO_DIST, true)
			if l_mat != null and hero_pair[1] != null:
				_register_bucket(sp_key + "_lv2_leaf", hero_pair[1], l_mat, 0.0, HERO_DIST, true)
			if b_mat != null and mid_pair[0] != null:
				_register_bucket(sp_key + "_lv1_bark", mid_pair[0], b_mat, HERO_DIST, 2500.0, false)
			if l_mat != null and mid_pair[1] != null:
				_register_bucket(sp_key + "_lv1_leaf", mid_pair[1], l_mat, HERO_DIST, 2500.0, false)
		else:
			var u_pair := _build_arch_meshes(arch, true, sp_key.hash())
			if b_mat != null and u_pair[0] != null:
				_register_bucket(sp_key + "_u_bark", u_pair[0], b_mat, 0.0, 215.0, false)
			if l_mat != null and u_pair[1] != null:
				_register_bucket(sp_key + "_u_leaf", u_pair[1], l_mat, 0.0, 215.0, false)


# ==============================================================================
# PROCEDURAL 3D BOTANICAL GEOMETRY PRIMITIVES (Unit space: crown radius ~0.5, height 0..1)
# ==============================================================================

static func _add_limb(
		st: SurfaceTool, p0: Vector3, p1: Vector3, r0: float, r1: float,
		sides: int, segs: int, bow: Vector3, stiff0: float, stiff1: float, phase: float,
		buttress := 0.0, shade_base := 0.72) -> void:
	var dir_main := (p1 - p0)
	var len_m := maxf(dir_main.length(), 1e-4)
	var axis := dir_main / len_m
	var ref := Vector3.RIGHT if absf(axis.y) > 0.92 else Vector3.UP
	var u := axis.cross(ref).normalized()
	var v := axis.cross(u).normalized()

	var rings: Array = []
	var uvs_y: Array[float] = []
	var stiffs: Array[float] = []
	var shades: Array[float] = []

	for i: int in (segs + 1):
		var t := float(i) / float(segs)
		var ctr := p0.lerp(p1, t) + bow * (4.0 * t * (1.0 - t))
		var rad := lerpf(r0, r1, pow(t, 0.82))
		var ring: Array[Vector3] = []
		for s: int in sides:
			var ang := TAU * float(s) / float(sides)
			var fl := 1.0
			if buttress > 0.01 and t < 0.38:
				var bt := 1.0 - t / 0.38
				fl += buttress * bt * bt * maxf(0.0, cos(ang * 5.0))
			var off := (u * cos(ang) + v * sin(ang)) * (rad * fl)
			ring.append(ctr + off)
		rings.append(ring)
		uvs_y.append(t * len_m * 2.2)
		stiffs.append(lerpf(stiff0, stiff1, t))
		shades.append(lerpf(shade_base, 1.0, smoothstep(0.0, 0.45, t)))

	for i: int in segs:
		var ra: Array = rings[i]
		var rb: Array = rings[i + 1]
		var c0 := Color(shades[i], shades[i], shades[i])
		var c1 := Color(shades[i + 1], shades[i + 1], shades[i + 1])
		for s: int in sides:
			var ns := (s + 1) % sides
			var u0 := float(s) / float(sides) * 2.0
			var u1 := float(s + 1) / float(sides) * 2.0
			# Outward winding around `p0 -> p1` (`u x v = -axis`? Verify `(v0-v2)x(v0-v1)`!)
			var p00: Vector3 = ra[s]; var p10: Vector3 = ra[ns]
			var p01: Vector3 = rb[s]; var p11: Vector3 = rb[ns]
			var ctr_m := 0.25 * (p00 + p10 + p01 + p11) - ((u * cos((float(s) + 0.5) / float(sides) * TAU) + v * sin((float(s) + 0.5) / float(sides) * TAU)) * maxf(r0, r1))
			var fn := (p00 - p11).cross(p00 - p10)
			var flip := fn.dot(0.333 * (p00 + p10 + p11) - ctr_m) < 0.0
			if flip:
				st.set_color(c0); st.set_uv(Vector2(u0, uvs_y[i])); st.set_uv2(Vector2(stiffs[i], phase)); st.add_vertex(p00)
				st.set_color(c1); st.set_uv(Vector2(u1, uvs_y[i + 1])); st.set_uv2(Vector2(stiffs[i + 1], phase)); st.add_vertex(p11)
				st.set_color(c0); st.set_uv(Vector2(u1, uvs_y[i])); st.set_uv2(Vector2(stiffs[i], phase)); st.add_vertex(p10)

				st.set_color(c0); st.set_uv(Vector2(u0, uvs_y[i])); st.set_uv2(Vector2(stiffs[i], phase)); st.add_vertex(p00)
				st.set_color(c1); st.set_uv(Vector2(u0, uvs_y[i + 1])); st.set_uv2(Vector2(stiffs[i + 1], phase)); st.add_vertex(p01)
				st.set_color(c1); st.set_uv(Vector2(u1, uvs_y[i + 1])); st.set_uv2(Vector2(stiffs[i + 1], phase)); st.add_vertex(p11)
			else:
				st.set_color(c0); st.set_uv(Vector2(u0, uvs_y[i])); st.set_uv2(Vector2(stiffs[i], phase)); st.add_vertex(p00)
				st.set_color(c0); st.set_uv(Vector2(u1, uvs_y[i])); st.set_uv2(Vector2(stiffs[i], phase)); st.add_vertex(p10)
				st.set_color(c1); st.set_uv(Vector2(u1, uvs_y[i + 1])); st.set_uv2(Vector2(stiffs[i + 1], phase)); st.add_vertex(p11)

				st.set_color(c0); st.set_uv(Vector2(u0, uvs_y[i])); st.set_uv2(Vector2(stiffs[i], phase)); st.add_vertex(p00)
				st.set_color(c1); st.set_uv(Vector2(u1, uvs_y[i + 1])); st.set_uv2(Vector2(stiffs[i + 1], phase)); st.add_vertex(p11)
				st.set_color(c1); st.set_uv(Vector2(u0, uvs_y[i + 1])); st.set_uv2(Vector2(stiffs[i + 1], phase)); st.add_vertex(p01)


# Stem-pivoted 3-card cupped & curved leaf spray (`31b-core-leafset.js` `BIO.geo.spray` twin: ZERO X-plane intersections!)
static func _add_leaf_spray(
		st: SurfaceTool, pivot: Vector3, out_dir: Vector3, card_w: float, card_h: float,
		n_cards: int, spread_rad: float, droop: float, seed_i: int) -> void:
	var dir := (out_dir.normalized() + Vector3(0.0, -droop, 0.0)).normalized()
	var sky_bias := Vector3(0.0, 1.0, 0.0)
	var face_n := sky_bias - dir * sky_bias.dot(dir)
	if face_n.length_squared() < 1e-5:
		face_n = Vector3(1.0, 0.0, 0.0) - dir * dir.x
	face_n = face_n.normalized()
	var side_x := dir.cross(face_n).normalized()
	var basis := Basis(side_x, dir, face_n)

	for k: int in n_cards:
		var f := 0.0 if n_cards == 1 else (float(k) / float(n_cards - 1) - 0.5) * 2.0
		var fan_a := -f * spread_rad
		var cup_a := 0.24 * (-1.0 if (k % 2 == 1) else 1.0) * (0.0 if n_cards == 1 else 1.0)
		var roll_a := (fmod(float(seed_i * 17 + k * 31) * 0.137, 1.0) - 0.5) * 0.35
		var c_bas := basis * Basis(Vector3.FORWARD, fan_a) * Basis(Vector3.RIGHT, cup_a) * Basis(Vector3.UP, roll_a)

		var hw := card_w * 0.5
		var bend := card_h * 0.20
		# 2-segment curved card (`y: 0 -> 0.5*h -> h`, stem at `y=0, UV.y=0`, tip at `y=h, UV.y=1`)
		var p_b0 := pivot + c_bas * Vector3(-hw, -0.02 * card_h, 0.0)
		var p_b1 := pivot + c_bas * Vector3( hw, -0.02 * card_h, 0.0)
		var p_m0 := pivot + c_bas * Vector3(-hw * 1.04, 0.52 * card_h, bend * 0.32)
		var p_m1 := pivot + c_bas * Vector3( hw * 1.04, 0.52 * card_h, bend * 0.32)
		var p_t0 := pivot + c_bas * Vector3(-hw * 0.82, card_h, bend)
		var p_t1 := pivot + c_bas * Vector3( hw * 0.82, card_h, bend)

		var nrm := (c_bas.z + Vector3(0.0, 0.45, 0.0)).normalized()
		var c_root := Color(0.74, 0.76, 0.72)
		var c_mid := Color(0.94, 0.96, 0.92)
		var c_tip := Color(1.08, 1.08, 1.02)

		st.set_normal(nrm)
		st.set_color(c_root); st.set_uv(Vector2(0.0, 0.02)); st.add_vertex(p_b0)
		st.set_color(c_root); st.set_uv(Vector2(1.0, 0.02)); st.add_vertex(p_b1)
		st.set_color(c_mid);  st.set_uv(Vector2(1.0, 0.52)); st.add_vertex(p_m1)

		st.set_color(c_root); st.set_uv(Vector2(0.0, 0.02)); st.add_vertex(p_b0)
		st.set_color(c_mid);  st.set_uv(Vector2(1.0, 0.52)); st.add_vertex(p_m1)
		st.set_color(c_mid);  st.set_uv(Vector2(0.0, 0.52)); st.add_vertex(p_m0)

		st.set_color(c_mid);  st.set_uv(Vector2(0.0, 0.52)); st.add_vertex(p_m0)
		st.set_color(c_mid);  st.set_uv(Vector2(1.0, 0.52)); st.add_vertex(p_m1)
		st.set_color(c_tip);  st.set_uv(Vector2(0.92, 0.98)); st.add_vertex(p_t1)

		st.set_color(c_mid);  st.set_uv(Vector2(0.0, 0.52)); st.add_vertex(p_m0)
		st.set_color(c_tip);  st.set_uv(Vector2(0.92, 0.98)); st.add_vertex(p_t1)
		st.set_color(c_tip);  st.set_uv(Vector2(0.08, 0.98)); st.add_vertex(p_t0)


# Multi-segment 3D arched & V-folded frond / blade (for palms, cycads, ferns, aloes, puya, dragon's-blood rosettes!)
static func _add_arched_frond(
		st: SurfaceTool, origin: Vector3, azim: float, elev_ang: float, droop_ang: float,
		length_f: float, width_f: float, segs: int) -> void:
	var rad_dir := Vector3(cos(azim), 0.0, sin(azim))
	var side := Vector3(-sin(azim), 0.0, cos(azim))
	var v_fold := width_f * 0.14

	for s: int in segs:
		var t0 := float(s) / float(segs)
		var t1 := float(s + 1) / float(segs)
		var a0 := lerpf(elev_ang, elev_ang - droop_ang, t0 * t0)
		var a1 := lerpf(elev_ang, elev_ang - droop_ang, t1 * t1)

		var c0 := origin + rad_dir * (cos(a0) * length_f * t0) + Vector3(0.0, sin(a0) * length_f * t0, 0.0)
		var c1 := origin + rad_dir * (cos(a1) * length_f * t1) + Vector3(0.0, sin(a1) * length_f * t1, 0.0)

		var w0 := width_f * sin(clampf(t0 * 0.85 + 0.15, 0.0, 1.0) * PI * 0.82)
		var w1 := width_f * sin(clampf(t1 * 0.85 + 0.15, 0.0, 1.0) * PI * 0.82)
		var l0 := c0 - side * (w0 * 0.5) + Vector3(0.0, v_fold, 0.0)
		var r0 := c0 + side * (w0 * 0.5) + Vector3(0.0, v_fold, 0.0)
		var l1 := c1 - side * (w1 * 0.5) + Vector3(0.0, v_fold * (1.0 - 0.5 * t1), 0.0)
		var r1 := c1 + side * (w1 * 0.5) + Vector3(0.0, v_fold * (1.0 - 0.5 * t1), 0.0)

		var nrm := Vector3(rad_dir.x * 0.25, 0.94, rad_dir.z * 0.25).normalized()
		var col0 := Color.WHITE * lerpf(0.72, 1.08, t0)
		var col1 := Color.WHITE * lerpf(0.72, 1.08, t1)
		st.set_normal(nrm)
		# Left vane
		st.set_color(col0); st.set_uv(Vector2(0.0, t0)); st.add_vertex(l0)
		st.set_color(col0); st.set_uv(Vector2(0.5, t0)); st.add_vertex(c0)
		st.set_color(col1); st.set_uv(Vector2(0.5, t1)); st.add_vertex(c1)
		st.set_color(col0); st.set_uv(Vector2(0.0, t0)); st.add_vertex(l0)
		st.set_color(col1); st.set_uv(Vector2(0.5, t1)); st.add_vertex(c1)
		st.set_color(col1); st.set_uv(Vector2(0.0, t1)); st.add_vertex(l1)
		# Right vane
		st.set_color(col0); st.set_uv(Vector2(0.5, t0)); st.add_vertex(c0)
		st.set_color(col0); st.set_uv(Vector2(1.0, t0)); st.add_vertex(r0)
		st.set_color(col1); st.set_uv(Vector2(1.0, t1)); st.add_vertex(r1)
		st.set_color(col0); st.set_uv(Vector2(0.5, t0)); st.add_vertex(c0)
		st.set_color(col1); st.set_uv(Vector2(1.0, t1)); st.add_vertex(r1)
		st.set_color(col1); st.set_uv(Vector2(0.5, t1)); st.add_vertex(c1)


static func _add_lathe_dome(
		st: SurfaceTool, ctr: Vector3, prof: Array, sides: int, sh_mul := 1.0) -> void:
	var rings: Array = []
	for i: int in prof.size():
		var p: Vector2 = prof[i]
		var ring: Array[Vector3] = []
		for s: int in sides:
			var a := TAU * float(s) / float(sides)
			ring.append(ctr + Vector3(cos(a) * p.x, p.y, sin(a) * p.x))
		rings.append(ring)
	for i: int in rings.size() - 1:
		var ra: Array = rings[i]
		var rb: Array = rings[i + 1]
		var py0 := float((prof[i] as Vector2).y)
		var py1 := float((prof[i + 1] as Vector2).y)
		var c0 := Color.WHITE * (sh_mul * lerpf(0.76, 1.04, float(i) / maxf(1.0, float(rings.size() - 1))))
		var c1 := Color.WHITE * (sh_mul * lerpf(0.76, 1.04, float(i + 1) / maxf(1.0, float(rings.size() - 1))))
		var ref_c := ctr + Vector3(0.0, 0.5 * (py0 + py1) - 0.05, 0.0)
		for s: int in sides:
			var ns := (s + 1) % sides
			var p00: Vector3 = ra[s]; var p10: Vector3 = ra[ns]
			var p01: Vector3 = rb[s]; var p11: Vector3 = rb[ns]
			if p00.distance_squared_to(p10) > 1e-9:
				var fn := (p00 - p11).cross(p00 - p10)
				if fn.dot(0.333 * (p00 + p10 + p11) - ref_c) < 0.0:
					st.set_color(c0); st.set_uv(Vector2(float(s) / float(sides), float(i) * 0.3)); st.set_uv2(Vector2(1.0, 0.0)); st.add_vertex(p00)
					st.set_color(c1); st.set_uv(Vector2(float(s + 1) / float(sides), float(i + 1) * 0.3)); st.set_uv2(Vector2(1.0, 0.0)); st.add_vertex(p11)
					st.set_color(c0); st.set_uv(Vector2(float(s + 1) / float(sides), float(i) * 0.3)); st.set_uv2(Vector2(1.0, 0.0)); st.add_vertex(p10)
				else:
					st.set_color(c0); st.set_uv(Vector2(float(s) / float(sides), float(i) * 0.3)); st.set_uv2(Vector2(1.0, 0.0)); st.add_vertex(p00)
					st.set_color(c0); st.set_uv(Vector2(float(s + 1) / float(sides), float(i) * 0.3)); st.set_uv2(Vector2(1.0, 0.0)); st.add_vertex(p10)
					st.set_color(c1); st.set_uv(Vector2(float(s + 1) / float(sides), float(i + 1) * 0.3)); st.set_uv2(Vector2(1.0, 0.0)); st.add_vertex(p11)
			if p01.distance_squared_to(p11) > 1e-9:
				var fn2 := (p00 - p01).cross(p00 - p11)
				if fn2.dot(0.333 * (p00 + p11 + p01) - ref_c) < 0.0:
					st.set_color(c0); st.set_uv(Vector2(float(s) / float(sides), float(i) * 0.3)); st.set_uv2(Vector2(1.0, 0.0)); st.add_vertex(p00)
					st.set_color(c1); st.set_uv(Vector2(float(s) / float(sides), float(i + 1) * 0.3)); st.set_uv2(Vector2(1.0, 0.0)); st.add_vertex(p01)
					st.set_color(c1); st.set_uv(Vector2(float(s + 1) / float(sides), float(i + 1) * 0.3)); st.set_uv2(Vector2(1.0, 0.0)); st.add_vertex(p11)
				else:
					st.set_color(c0); st.set_uv(Vector2(float(s) / float(sides), float(i) * 0.3)); st.set_uv2(Vector2(1.0, 0.0)); st.add_vertex(p00)
					st.set_color(c1); st.set_uv(Vector2(float(s + 1) / float(sides), float(i + 1) * 0.3)); st.set_uv2(Vector2(1.0, 0.0)); st.add_vertex(p11)
					st.set_color(c1); st.set_uv(Vector2(float(s) / float(sides), float(i + 1) * 0.3)); st.set_uv2(Vector2(1.0, 0.0)); st.add_vertex(p01)


static func _add_tinted_dome(
		st: SurfaceTool, ctr: Vector3, prof: Array, sides: int, tint: Color, stiff := 0.95, phase := 0.0) -> void:
	var rings: Array = []
	for i: int in prof.size():
		var p: Vector2 = prof[i]
		var ring: Array[Vector3] = []
		for s: int in sides:
			var a := TAU * float(s) / float(sides)
			ring.append(ctr + Vector3(cos(a) * p.x, p.y, sin(a) * p.x))
		rings.append(ring)
	for i: int in rings.size() - 1:
		var ra: Array = rings[i]
		var rb: Array = rings[i + 1]
		var py0 := float((prof[i] as Vector2).y)
		var py1 := float((prof[i + 1] as Vector2).y)
		var g0 := lerpf(0.84, 1.06, float(i) / maxf(1.0, float(rings.size() - 1)))
		var g1 := lerpf(0.84, 1.06, float(i + 1) / maxf(1.0, float(rings.size() - 1)))
		var c0 := Color(tint.r * g0, tint.g * g0, tint.b * g0)
		var c1 := Color(tint.r * g1, tint.g * g1, tint.b * g1)
		var uv2 := Vector2(stiff, phase)
		var ref_c := ctr + Vector3(0.0, 0.5 * (py0 + py1), 0.0)
		for s: int in sides:
			var ns := (s + 1) % sides
			var p00: Vector3 = ra[s]; var p10: Vector3 = ra[ns]
			var p01: Vector3 = rb[s]; var p11: Vector3 = rb[ns]
			if p00.distance_squared_to(p10) > 1e-9:
				var fn := (p00 - p11).cross(p00 - p10)
				if fn.dot(0.333 * (p00 + p10 + p11) - ref_c) < 0.0:
					st.set_color(c0); st.set_uv(Vector2(float(s) / float(sides), float(i) * 0.25)); st.set_uv2(uv2); st.add_vertex(p00)
					st.set_color(c1); st.set_uv(Vector2(float(s + 1) / float(sides), float(i + 1) * 0.25)); st.set_uv2(uv2); st.add_vertex(p11)
					st.set_color(c0); st.set_uv(Vector2(float(s + 1) / float(sides), float(i) * 0.25)); st.set_uv2(uv2); st.add_vertex(p10)
				else:
					st.set_color(c0); st.set_uv(Vector2(float(s) / float(sides), float(i) * 0.25)); st.set_uv2(uv2); st.add_vertex(p00)
					st.set_color(c0); st.set_uv(Vector2(float(s + 1) / float(sides), float(i) * 0.25)); st.set_uv2(uv2); st.add_vertex(p10)
					st.set_color(c1); st.set_uv(Vector2(float(s + 1) / float(sides), float(i + 1) * 0.25)); st.set_uv2(uv2); st.add_vertex(p11)
			if p01.distance_squared_to(p11) > 1e-9:
				var fn2 := (p00 - p01).cross(p00 - p11)
				if fn2.dot(0.333 * (p00 + p11 + p01) - ref_c) < 0.0:
					st.set_color(c0); st.set_uv(Vector2(float(s) / float(sides), float(i) * 0.25)); st.set_uv2(uv2); st.add_vertex(p00)
					st.set_color(c1); st.set_uv(Vector2(float(s) / float(sides), float(i + 1) * 0.25)); st.set_uv2(uv2); st.add_vertex(p01)
					st.set_color(c1); st.set_uv(Vector2(float(s + 1) / float(sides), float(i + 1) * 0.25)); st.set_uv2(uv2); st.add_vertex(p11)
				else:
					st.set_color(c0); st.set_uv(Vector2(float(s) / float(sides), float(i) * 0.25)); st.set_uv2(uv2); st.add_vertex(p00)
					st.set_color(c1); st.set_uv(Vector2(float(s + 1) / float(sides), float(i + 1) * 0.25)); st.set_uv2(uv2); st.add_vertex(p11)
					st.set_color(c1); st.set_uv(Vector2(float(s) / float(sides), float(i + 1) * 0.25)); st.set_uv2(uv2); st.add_vertex(p01)


# Master species architecture builder -> returns `[bark_mesh, leaf_mesh]`
static func _build_arch_meshes(arch: String, is_hero: bool, seed_val: int, lod := 0) -> Array:
	var stb := SurfaceTool.new()
	stb.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stl := SurfaceTool.new()
	stl.begin(Mesh.PRIMITIVE_TRIANGLES)
	var has_b := false
	var has_l := false
	var golden := 2.39996323   # 137.508 deg golden phyllotaxy angle

	if arch in ["fig", "canopy", "poplar", "gnarled", "snag"]:
		has_b = true
		has_l = (arch != "snag")
		var is_fig := (arch == "fig")
		var is_pop := (arch == "poplar" or arch == "snag")
		var b_sides := (9 if is_fig else 7) if is_hero else 5
		var tr_r0 := 0.075 if is_fig else (0.048 if is_pop else 0.056)
		var fork_y := 0.38 if is_fig else (0.34 if is_pop else 0.30)
		var top_trunk := Vector3(0.015, fork_y, -0.01)
		_add_limb(stb, Vector3(0.0, -0.04, 0.0), top_trunk, tr_r0, tr_r0 * 0.68, b_sides, 4 if is_hero else 2,
			Vector3(0.02, 0.0, 0.01), 1.0, 0.85, 0.1, 0.85 if is_fig else 0.15)

		var n_boughs := (6 if is_fig else 5) if is_hero else 4
		for b: int in n_boughs:
			var a := float(b) / float(n_boughs) * TAU + 0.35
			var spread := (0.36 if is_pop else 0.46) * (0.85 + 0.25 * fmod(float(b * 7 + 3) * 0.29, 1.0))
			var by1 := lerpf(0.66, 0.84, fmod(float(b * 5 + 1) * 0.37, 1.0))
			var b_end := Vector3(cos(a) * spread, by1, sin(a) * spread)
			var bow := Vector3(cos(a + 0.6) * 0.05, 0.05, sin(a + 0.6) * 0.05)
			_add_limb(stb, top_trunk - Vector3(0.0, 0.03, 0.0), b_end, tr_r0 * 0.56, tr_r0 * 0.24,
				maxi(4, b_sides - 2), 3 if is_hero else 2, bow, 0.85, 0.48, float(b) * 0.19)

			var n_sub := (3 if is_hero else 1)
			for sb: int in n_sub:
				var sa := a + (float(sb) - float(n_sub - 1) * 0.5) * 0.72
				var t_attach := 0.58 + 0.36 * float(sb) / maxf(1.0, float(n_sub))
				var s_orig := top_trunk.lerp(b_end, t_attach)
				var s_rad := spread * (0.45 + 0.35 * float(sb + 1) / float(n_sub))
				var sy1 := minf(0.98, s_orig.y + 0.18 + 0.08 * float((b + sb) % 2))
				var s_end := s_orig + Vector3(cos(sa) * s_rad * 0.55, sy1 - s_orig.y, sin(sa) * s_rad * 0.55)
				if is_hero:
					_add_limb(stb, s_orig, s_end, tr_r0 * 0.22, tr_r0 * 0.08, 4, 2, Vector3(0, 0.02, 0), 0.48, 0.18, float(b + sb) * 0.31)
				if has_l:
					var cw := (0.24 if is_pop else 0.30) * (1.0 if is_hero else 1.45)
					var ch := (0.24 if is_pop else 0.28) * (1.0 if is_hero else 1.40)
					var sprays_per := 3 if is_hero else 2
					for sp_i: int in sprays_per:
						var la := sa + float(sp_i) * golden
						var lp := s_orig.lerp(s_end, 0.55 + 0.45 * float(sp_i) / float(sprays_per))
						var ldir := Vector3(cos(la) * 0.85, 0.55, sin(la) * 0.85)
						_add_leaf_spray(stl, lp, ldir, cw, ch, 3 if is_hero else 2, 0.58, 0.28 if is_pop else 0.18, seed_val + b * 19 + sb * 7 + sp_i)
		# Central crown apex sprays
		if has_l:
			for ap: int in (5 if is_hero else 3):
				var aa := float(ap) * golden
				var ap_p := Vector3(cos(aa) * 0.10, 0.82 + 0.04 * float(ap % 3), sin(aa) * 0.10)
				_add_leaf_spray(stl, ap_p, Vector3(cos(aa) * 0.65, 0.78, sin(aa) * 0.65), 0.30, 0.28, 3 if is_hero else 2, 0.55, 0.12, seed_val + 90 + ap)

	elif arch == "umbrella":
		# Flat-topped Savanna Acacia / Fever Tree: leaning trunk + wide horizontal forks + flat tiered foliage pads
		has_b = true; has_l = true
		var p_fork := Vector3(0.03, 0.42, -0.02)
		_add_limb(stb, Vector3(0, -0.04, 0), p_fork, 0.048, 0.032, 7 if is_hero else 5, 3, Vector3(0.02, 0, 0.01), 1.0, 0.84, 0.1, 0.2)
		var nb := 6 if is_hero else 4
		for b: int in nb:
			var a := float(b) / float(nb) * TAU + 0.2
			var r_out := 0.48 + 0.08 * float(b % 2)
			var y_pad := 0.84 + 0.09 * float(b % 2)
			var b_end := Vector3(cos(a) * r_out, y_pad, sin(a) * r_out)
			_add_limb(stb, p_fork, b_end, 0.028, 0.010, 5 if is_hero else 4, 3 if is_hero else 2, Vector3(0, -0.04, 0), 0.84, 0.25, float(b) * 0.23)
			var pad_n := 5 if is_hero else 2
			for p_i: int in pad_n:
				var pa := a + float(p_i) * golden
				var pr := 0.12 * float(p_i) / float(pad_n)
				var pp := b_end + Vector3(cos(pa) * pr, 0.01 * float(p_i % 2), sin(pa) * pr)
				_add_leaf_spray(stl, pp, Vector3(cos(pa) * 0.95, 0.22, sin(pa) * 0.95),
					0.30 if is_hero else 0.44, 0.20 if is_hero else 0.30, 3 if is_hero else 2, 0.68, 0.08, seed_val + b * 13 + p_i)
		# Upper central umbrella table pad
		for c_i: int in (6 if is_hero else 3):
			var ca := float(c_i) * golden
			_add_leaf_spray(stl, Vector3(cos(ca) * 0.16, 0.92, sin(ca) * 0.16), Vector3(cos(ca) * 0.90, 0.26, sin(ca) * 0.90),
				0.32 if is_hero else 0.46, 0.22, 3 if is_hero else 2, 0.65, 0.06, seed_val + 200 + c_i)

	elif arch == "dragon":
		# Socotran Dragon's-Blood (`Dracaena cinnabari`): smooth stout trunk -> dichotomous candelabra forks -> sword-rosette dome!
		has_b = true; has_l = true
		var p_top := Vector3(0.0, 0.52, 0.0)
		_add_limb(stb, Vector3(0, -0.04, 0), p_top, 0.062, 0.046, 8 if is_hero else 5, 3, Vector3(0.01, 0, 0), 1.0, 0.88, 0.0, 0.22)
		var n1 := 5 if is_hero else 4
		for i: int in n1:
			var a1 := float(i) / float(n1) * TAU
			var m1 := Vector3(cos(a1) * 0.22, 0.72, sin(a1) * 0.22)
			_add_limb(stb, p_top - Vector3(0, 0.02, 0), m1, 0.034, 0.020, 5 if is_hero else 4, 2, Vector3.ZERO, 0.88, 0.55, float(i) * 0.2)
			var n2 := 3 if is_hero else 2
			for j: int in n2:
				var a2 := a1 + (float(j) - float(n2 - 1) * 0.5) * 0.78
				var r2 := 0.36 + 0.10 * float((i + j) % 2)
				var y2 := 0.88 + 0.06 * (1.0 - r2)
				var tip := Vector3(cos(a2) * r2, y2, sin(a2) * r2)
				_add_limb(stb, m1, tip, 0.018, 0.010, 4, 1, Vector3.ZERO, 0.55, 0.25, float(i + j) * 0.3)
				var blades := 6 if is_hero else 3
				for bl: int in blades:
					var ba := float(bl) / float(blades) * TAU + a2
					_add_arched_frond(stl, tip, ba, 0.95, 0.35, 0.18 if is_hero else 0.26, 0.07 if is_hero else 0.11, 2)
		# Center dome cap rosettes
		for c: int in (5 if is_hero else 2):
			var ca := float(c) * golden
			var cp := Vector3(cos(ca) * 0.12, 0.93, sin(ca) * 0.12)
			if is_hero:
				_add_limb(stb, p_top, cp, 0.022, 0.010, 4, 1, Vector3.ZERO, 0.88, 0.30, 0.5)
			for bl2: int in (5 if is_hero else 3):
				_add_arched_frond(stl, cp, float(bl2) / 5.0 * TAU + ca, 1.05, 0.30, 0.18, 0.075, 2)

	elif arch == "bottle":
		# Swollen Baobab / Socotran Cucumber Pachycaul Tree
		has_b = true; has_l = true
		var prof := [
			Vector2(0.16, -0.04), Vector2(0.15, 0.06), Vector2(0.21, 0.24),
			Vector2(0.20, 0.44), Vector2(0.13, 0.62), Vector2(0.08, 0.72),
		]
		_add_lathe_dome(stb, Vector3.ZERO, prof, 10 if is_hero else 6)
		var nb := 5 if is_hero else 3
		for b: int in nb:
			var a := float(b) / float(nb) * TAU + 0.4
			var b0 := Vector3(cos(a) * 0.06, 0.68, sin(a) * 0.06)
			var b1 := Vector3(cos(a) * 0.34, 0.88, sin(a) * 0.34)
			_add_limb(stb, b0, b1, 0.042, 0.016, 5, 2, Vector3(0, 0.03, 0), 0.9, 0.35, float(b) * 0.2)
			for s_i: int in (4 if is_hero else 2):
				var sa := a + float(s_i) * golden
				_add_leaf_spray(stl, b0.lerp(b1, 0.65 + 0.35 * float(s_i) / 4.0), Vector3(cos(sa) * 0.8, 0.6, sin(sa) * 0.8),
					0.28 if is_hero else 0.40, 0.26, 3 if is_hero else 2, 0.58, 0.16, seed_val + b * 11 + s_i)

	elif arch in ["palm", "cycad", "puya", "yucca"]:
		has_b = (arch != "puya")
		has_l = true
		var crown_p := Vector3(0.05, 0.82, 0.02) if arch == "palm" else (Vector3(0.0, 0.42, 0.0) if arch == "cycad" else Vector3(0.0, 0.12, 0.0))
		if arch == "palm":
			_add_limb(stb, Vector3(0, -0.04, 0), crown_p, 0.048, 0.030, 7 if is_hero else 5, 5 if is_hero else 3,
				Vector3(0.06, 0.0, 0.02), 1.0, 0.45, 0.15)
			var nf := 18 if is_hero else 9
			for f: int in nf:
				var fa := float(f) * golden
				var tier := float(f) / float(nf)
				_add_arched_frond(stl, crown_p, fa, lerpf(1.05, 0.25, tier), lerpf(0.75, 1.35, tier),
					0.52, 0.16 if is_hero else 0.22, 4 if is_hero else 2)
		elif arch == "cycad":
			_add_limb(stb, Vector3(0, -0.04, 0), crown_p, 0.09, 0.075, 7, 2, Vector3.ZERO, 1.0, 0.9, 0.0)
			for f: int in 14:
				var fa := float(f) * golden
				var tier := float(f) / 14.0
				_add_arched_frond(stl, crown_p, fa, lerpf(1.0, 0.35, tier), 0.72, 0.56, 0.15, 3)
		elif arch == "yucca":
			var p_mid := Vector3(0.0, 0.44, 0.0)
			_add_limb(stb, Vector3(0, -0.04, 0), p_mid, 0.055, 0.038, 6 if is_hero else 4, 2, Vector3(0.02, 0, 0), 1.0, 0.8, 0.1)
			var arms := 3 if is_hero else 2
			for a_i: int in arms:
				var aa := float(a_i) / float(arms) * TAU + 0.5
				var tip := Vector3(cos(aa) * 0.24, 0.80 + 0.08 * float(a_i % 2), sin(aa) * 0.24)
				_add_limb(stb, p_mid, tip, 0.034, 0.022, 5, 2, Vector3(0, 0.03, 0), 0.8, 0.35, float(a_i) * 0.3)
				for f2: int in (9 if is_hero else 5):
					_add_arched_frond(stl, tip, float(f2) * golden, 0.75 - 0.9 * (float(f2) / 9.0), 0.35, 0.24, 0.09, 2)
		else:
			# Giant SE Outer Wall Puya rosette + tall central flowering spike!
			for f3: int in (16 if is_hero else 8):
				var fa3 := float(f3) * golden
				var t3 := float(f3) / 16.0
				_add_arched_frond(stl, Vector3(0, 0.04, 0), fa3, lerpf(1.15, 0.20, t3), 0.65, 0.48, 0.13, 3 if is_hero else 2)
			# Tall central Puya flower spike (`0.15..1.0`)
			for sp_q: int in 3:
				var qa := float(sp_q) * PI / 3.0
				_add_arched_frond(stl, Vector3(0, 0.20, 0), qa, 1.54, 0.04, 0.80, 0.16, 2)

	elif arch == "cactus":
		# Solid 3D 8-ribbed Euphorbia / Cardon Candelabra Succulent (100% solid 3D ribbed columns!)
		has_b = true; has_l = false
		_add_limb(stb, Vector3(0, -0.05, 0), Vector3(0, 0.98, 0), 0.095, 0.068, 8 if is_hero else 6, 4 if is_hero else 2,
			Vector3.ZERO, 1.0, 0.75, 0.0, 0.35, 0.78)
		var n_arms := 4 if is_hero else 2
		for a_i: int in n_arms:
			var ang := float(a_i) / float(n_arms) * TAU + 0.4
			var y_j := 0.26 + 0.11 * float(a_i)
			var elbow := Vector3(cos(ang) * 0.26, y_j + 0.06, sin(ang) * 0.26)
			var top_a := Vector3(cos(ang) * 0.28, 0.76 + 0.07 * float(a_i % 2), sin(ang) * 0.28)
			_add_limb(stb, Vector3(0, y_j, 0), elbow, 0.065, 0.062, 7 if is_hero else 5, 2, Vector3(0, -0.04, 0), 0.9, 0.75, float(a_i) * 0.2, 0.25, 0.80)
			_add_limb(stb, elbow - Vector3(0, 0.02, 0), top_a, 0.064, 0.048, 7 if is_hero else 5, 3 if is_hero else 2, Vector3.ZERO, 0.75, 0.45, float(a_i) * 0.2, 0.25, 0.85)

	elif arch in ["tamarisk", "shrub", "broom"]:
		# Multi-stemmed desert/understory shrub (ZERO crossed X-planes!)
		has_b = true; has_l = true
		var n_stems := (7 if arch == "broom" else 5) if is_hero else 3
		for s_i: int in n_stems:
			var sa := float(s_i) / float(n_stems) * TAU + 0.25
			var rad := 0.34 + 0.14 * float(s_i % 2)
			var sy := 0.72 + 0.22 * float((s_i + 1) % 2)
			var tip := Vector3(cos(sa) * rad, sy, sin(sa) * rad)
			_add_limb(stb, Vector3(cos(sa) * 0.03, -0.03, sin(sa) * 0.03), tip, 0.028 if arch != "broom" else 0.016, 0.008,
				5 if is_hero else 4, 2, Vector3(cos(sa) * 0.05, 0.04, sin(sa) * 0.05), 1.0, 0.22, float(s_i) * 0.27)
			var sp_n := 3 if is_hero else 2
			for k: int in sp_n:
				var ka := sa + float(k) * golden
				var kp := Vector3.ZERO.lerp(tip, 0.48 + 0.50 * float(k + 1) / float(sp_n))
				_add_leaf_spray(stl, kp, Vector3(cos(ka) * 0.85, 0.58, sin(ka) * 0.85),
					0.32 if arch != "broom" else 0.26, 0.30, 3 if is_hero else 2, 0.62, 0.24 if arch == "tamarisk" else 0.14, seed_val + s_i * 11 + k)

	elif arch == "krummholz":
		# Wind-flagged Dwarf Agate-Pine / Stalker Gate Krummholz (twisted bole + all branches swept downwind +X!)
		has_b = true; has_l = true
		var p_lean := Vector3(0.32, 0.62, 0.04)
		_add_limb(stb, Vector3(-0.08, -0.04, 0.0), p_lean, 0.065, 0.028, 6 if is_hero else 4, 3, Vector3(-0.04, 0.12, 0.05), 1.0, 0.55, 0.1)
		var nb := 4 if is_hero else 2
		for b: int in nb:
			var z_off := (float(b) - float(nb - 1) * 0.5) * 0.18
			var b_start := Vector3(-0.02, 0.28, 0.0).lerp(p_lean, float(b + 1) / float(nb))
			var b_tip := b_start + Vector3(0.34, 0.14 + 0.05 * float(b % 2), z_off)
			_add_limb(stb, b_start, b_tip, 0.026, 0.010, 4, 2, Vector3(0, 0.03, 0), 0.6, 0.2, float(b) * 0.25)
			for sp_i: int in (4 if is_hero else 2):
				var pp := b_start.lerp(b_tip, 0.45 + 0.55 * float(sp_i) / 4.0)
				_add_leaf_spray(stl, pp, Vector3(0.92, 0.32, z_off * 1.4), 0.34, 0.24, 3 if is_hero else 2, 0.65, 0.08, seed_val + b * 9 + sp_i)

	elif arch in ["fern", "rosette"]:
		has_b = false; has_l = true
		var nf := 13 if arch == "fern" else 11
		for f: int in nf:
			var fa := float(f) * golden
			var tier := float(f) / float(nf)
			var el := lerpf(1.08, 0.32, tier) if arch == "fern" else lerpf(1.15, 0.25, tier)
			var dr := 0.82 if arch == "fern" else 0.42
			_add_arched_frond(stl, Vector3(0, 0.02, 0), fa, el, dr, 0.54, 0.20, 3)

	elif arch == "tuft":
		has_b = false; has_l = true
		for c_i: int in 4:
			var ca := float(c_i) * golden
			var off := Vector3(cos(ca) * 0.08, 0.0, sin(ca) * 0.08)
			_add_leaf_spray(stl, off, Vector3(cos(ca) * 0.45, 0.92, sin(ca) * 0.45), 0.46, 0.88, 2, 0.52, 0.12, seed_val + c_i * 13)

	elif arch == "log":
		# Fallen moss-draped monsoon log + sprouting ferns!
		has_b = true; has_l = true
		_add_limb(stb, Vector3(-0.48, 0.06, -0.05), Vector3(0.48, 0.04, 0.06), 0.14, 0.10, 7, 3, Vector3(0.0, 0.03, 0.02), 1.0, 1.0, 0.0)
		for f: int in 6:
			var fx := lerpf(-0.30, 0.32, float(f) / 5.0)
			_add_arched_frond(stl, Vector3(fx, 0.16, 0.0), float(f) * golden, 1.05, 0.65, 0.36, 0.14, 2)

	elif arch == "limewood":
		# White Gills (`biomes/gills` `whitewood`): stubby fungoid trunk + 4 mineral-crusted umbrella caps!
		has_b = true; has_l = false
		_add_limb(stb, Vector3(0, -0.04, 0), Vector3(0.02, 0.72, 0.0), 0.095, 0.058, 7 if is_hero else 5, 3, Vector3(0.02, 0, 0), 1.0, 0.85, 0.0, 0.25)
		var caps := [[Vector3(0.02, 0.72, 0.0), 0.34, 0.24], [Vector3(0.22, 0.56, 0.12), 0.24, 0.18],
			[Vector3(-0.20, 0.62, 0.14), 0.22, 0.16], [Vector3(0.04, 0.88, -0.12), 0.26, 0.19]]
		for ci: int in (4 if is_hero else 2):
			var cd: Array = caps[ci]
			var cp: Vector3 = cd[0]
			var cr := float(cd[1])
			var ch := float(cd[2])
			var cprof := [Vector2(0.04, -0.02), Vector2(cr * 0.92, 0.0), Vector2(cr, ch * 0.35), Vector2(cr * 0.68, ch * 0.80), Vector2(0.0, ch)]
			_add_lathe_dome(stb, cp, cprof, 9 if is_hero else 6, 1.06)

	elif arch == "bellows":
		# White Gills Bellows Pad + Condensate Salt Cup (`Bhlo-watar`) beside it!
		has_b = true; has_l = false
		var bprof := [Vector2(0.46, -0.05), Vector2(0.44, 0.12), Vector2(0.36, 0.38), Vector2(0.18, 0.58), Vector2(0.0, 0.65)]
		_add_lathe_dome(stb, Vector3(-0.08, 0.0, 0.0), bprof, 10, 1.0)
		var cup_p := [Vector2(0.0, 0.0), Vector2(0.16, 0.04), Vector2(0.22, 0.28), Vector2(0.20, 0.38), Vector2(0.13, 0.18), Vector2(0.0, 0.12)]
		_add_lathe_dome(stb, Vector3(0.38, 0.0, 0.18), cup_p, 9, 0.96)

	elif arch == "candle":
		# White Gills Dry-Throat Candle (`Qadal`): black baked carbonate crust in `stb`, 3-tongue pale-blue flame in `stl`!
		has_b = true; has_l = true
		var cr_p := [Vector2(0.50, -0.03), Vector2(0.46, 0.03), Vector2(0.22, 0.08), Vector2(0.08, 0.02), Vector2(0.0, -0.04)]
		_add_lathe_dome(stb, Vector3.ZERO, cr_p, 10, 0.85)
		for q: int in 3:
			var qa := float(q) * PI / 3.0
			var sx := cos(qa) * 0.11; var sz := sin(qa) * 0.11
			var nrm := Vector3(-sin(qa), 0.2, cos(qa)).normalized()
			var b0 := Vector3(-sx, 0.02, -sz); var b1 := Vector3(sx, 0.02, sz)
			var m0 := Vector3(-sx * 0.65, 0.52, -sz * 0.65); var m1 := Vector3(sx * 0.65, 0.52, sz * 0.65)
			var tp := Vector3(0.0, 1.0, 0.0)
			stl.set_normal(nrm)
			var cb := Color(0.25, 0.48, 1.0); var cm := Color(0.55, 0.78, 1.0); var ct := Color(0.92, 0.96, 1.0)
			for tri: Array in [[b0, b1, m1, cb, cb, cm], [b0, m1, m0, cb, cm, cm], [m0, m1, tp, cm, cm, ct],
					[b1, b0, m0, cb, cb, cm], [b1, m0, m1, cb, cm, cm], [m1, m0, tp, cm, cm, ct]]:
				stl.set_color(tri[3]); stl.set_uv(Vector2(0, 0)); stl.add_vertex(tri[0])
				stl.set_color(tri[4]); stl.set_uv(Vector2(1, 0)); stl.add_vertex(tri[1])
				stl.set_color(tri[5]); stl.set_uv(Vector2(0.5, 1)); stl.add_vertex(tri[2])

	elif arch == "hearth":
		# Twins Dwarf Pocket-Hearth (`biomes/twins` §5.1): copper-ribbed stems + dark night-radiator parasols
		has_b = true; has_l = false
		for s_i: int in 3:
			var sa := float(s_i) / 3.0 * TAU + 0.3
			var top_p := Vector3(cos(sa) * 0.18, 0.68 + 0.14 * float(s_i % 2), sin(sa) * 0.18)
			_add_limb(stb, Vector3(0, -0.03, 0), top_p, 0.042, 0.024, 5, 2, Vector3(cos(sa) * 0.04, 0, sin(sa) * 0.04), 1.0, 0.6, float(s_i) * 0.3)
			var pprof := [Vector2(0.03, -0.02), Vector2(0.28, 0.02), Vector2(0.32, 0.08), Vector2(0.16, 0.13), Vector2(0.0, 0.15)]
			_add_lathe_dome(stb, top_p, pprof, 8, 0.38)

	elif arch == "sinter":
		# Twins Steaming Geyserite Sinter Cone
		has_b = true; has_l = false
		var sprof := [Vector2(0.48, -0.06), Vector2(0.42, 0.18), Vector2(0.26, 0.72), Vector2(0.19, 0.98), Vector2(0.10, 0.84), Vector2(0.0, 0.75)]
		_add_lathe_dome(stb, Vector3.ZERO, sprof, 11, 1.02)

	elif arch == "tola":
		# TOLA: many woody stems from one crown, up and out to an inner dome, and on them a dense dome of fine scale-leaf
		# sprays down to the ground (the shrub's skirt); lod 0 near (9 stems, 30 sprays), 1 mid (5, 14), 2 far (no wood, 7)
		var ns: int = [9, 5, 0][lod]
		var nsp: int = [30, 14, 7][lod]
		has_b = ns > 0; has_l = true
		for s_i: int in ns:
			var sa := float(s_i) * golden + 0.4
			var rr := 0.26 + 0.12 * fmod(float(s_i) * 0.618, 1.0)
			var top := Vector3(cos(sa) * rr, 0.48 + 0.30 * fmod(float(s_i) * 0.382 + 0.2, 1.0), sin(sa) * rr)
			var base := Vector3(cos(sa) * 0.035, -0.04, sin(sa) * 0.035)
			_add_limb(stb, base, top, 0.026 if lod == 0 else 0.032, 0.007, 5 if lod == 0 else 4, 3 if lod == 0 else 2,
				Vector3(cos(sa) * 0.06, 0.02, sin(sa) * 0.06), 1.0, 0.35, float(s_i) * 0.31, 0.0, 0.62)
			if lod == 0:
				# a side twig off each stem's upper third
				var mid := base.lerp(top, 0.55)
				var tw := mid + Vector3(cos(sa + 0.9) * 0.14, 0.12, sin(sa + 0.9) * 0.14)
				_add_limb(stb, mid, tw, 0.012, 0.005, 4, 2, Vector3(0, 0.02, 0), 0.6, 0.25, float(s_i) * 0.17, 0.0, 0.7)
		var cw: float = [0.26, 0.36, 0.52][lod]
		var ch: float = [0.24, 0.32, 0.46][lod]
		var nc: int = [3, 3, 2][lod]
		for k: int in nsp:
			# a golden spiral over the dome (y = 0.92 at the crown, the skirt at 0.1), each spray standing out from it
			var f := (float(k) + 0.5) / float(nsp)
			var yy := lerpf(0.88, 0.10, pow(f, 0.85))
			var rr2 := 0.47 * sqrt(clampf(1.0 - pow((yy - 0.02) / 0.92, 2.0), 0.05, 1.0))
			var ka := float(k) * golden + 0.17 * float(seed_val % 7)
			var outw := Vector3(cos(ka) * rr2, yy, sin(ka) * rr2)
			var nrm := Vector3(cos(ka) * rr2 / 0.47, maxf(0.25, yy * 1.1), sin(ka) * rr2 / 0.47).normalized()
			var piv := outw * 0.78
			_add_leaf_spray(stl, piv, nrm, cw, ch, nc, 0.7, 0.05 + 0.15 * (1.0 - yy), seed_val + k * 7)

	elif arch == "cushion":
		# Hemispherical Alpine / Cinder / Shear Cushion Dome
		has_b = true; has_l = false
		var cprof := [Vector2(0.48, -0.08), Vector2(0.49, 0.14), Vector2(0.42, 0.48), Vector2(0.26, 0.80), Vector2(0.0, 0.96)]
		_add_lathe_dome(stb, Vector3.ZERO, cprof, 10, 0.98)

	elif arch == "frankincense_tapped":
		# Tapped Boswellia sacra (#41): swollen rock-clinging holdfast, papery-barked multi-stem crown,
		# pale scored cambium tapping bands & gleaming hardened white-gold hojari resin-tear clusters!
		has_b = true; has_l = true
		var b_sides := 8 if is_hero else 5
		var hold_prof := [Vector2(0.115, -0.04), Vector2(0.105, 0.02), Vector2(0.072, 0.07)]
		_add_lathe_dome(stb, Vector3.ZERO, hold_prof, b_sides, 0.92)
		var p_fork := Vector3(0.015, 0.27, -0.01)
		_add_limb(stb, Vector3(0.0, -0.02, 0.0), p_fork, 0.064, 0.046, b_sides, 4 if is_hero else 2,
			Vector3(0.018, 0.0, 0.01), 1.0, 0.88, 0.08, 0.18)
		# Pale scored bark shaving bands around bole + protruding white-gold resin-tear clusters
		var scar_col := Color(1.42, 1.35, 1.14)
		var tear_white := Color(1.68, 1.60, 1.24)
		var tear_gold := Color(1.56, 1.32, 0.78)
		var tear_prof := [Vector2(0.0, -0.014), Vector2(0.016, -0.006), Vector2(0.018, 0.005), Vector2(0.009, 0.014), Vector2(0.0, 0.018)]
		for band_i: int in (3 if is_hero else 2):
			var by := 0.085 + float(band_i) * 0.062
			var br := lerpf(0.062, 0.050, float(band_i) / 3.0)
			var bx := 0.015 * (by / 0.27)
			var s_prof := [Vector2(br * 0.98, -0.012), Vector2(br * 1.06, 0.0), Vector2(br * 0.98, 0.012)]
			_add_tinted_dome(stb, Vector3(bx, by, 0.0), s_prof, b_sides, scar_col, 0.96, 0.08)
			var n_tears := 3 if is_hero else 2
			for t_i: int in n_tears:
				var ta := float(band_i) * 1.15 + float(t_i) * (TAU / float(n_tears))
				var tc := Vector3(bx + cos(ta) * (br * 1.02), by - 0.006, sin(ta) * (br * 1.02))
				_add_tinted_dome(stb, tc, tear_prof, 6 if is_hero else 4, tear_white if (t_i + band_i) % 2 == 0 else tear_gold, 0.96, 0.08)
		# Multi-stem Boswellia crown boughs with scored lower forks & pinnate leaf sprays
		var n_boughs := 5 if is_hero else 4
		for b: int in n_boughs:
			var a := float(b) / float(n_boughs) * TAU + 0.30
			var spread := 0.45 * (0.86 + 0.22 * fmod(float(b * 7 + 3) * 0.29, 1.0))
			var by1 := lerpf(0.68, 0.86, fmod(float(b * 5 + 1) * 0.37, 1.0))
			var b_end := Vector3(cos(a) * spread, by1, sin(a) * spread)
			var bow := Vector3(cos(a + 0.5) * 0.045, 0.04, sin(a + 0.5) * 0.045)
			_add_limb(stb, p_fork - Vector3(0, 0.02, 0), b_end, 0.036, 0.015,
				maxi(4, b_sides - 2), 3 if is_hero else 2, bow, 0.88, 0.46, float(b) * 0.19)
			# Tapped score & hardened tear bead on each primary bough's lower third
			var sc_p := p_fork.lerp(b_end, 0.28) + bow * 0.80
			var b_scar := [Vector2(0.028, -0.010), Vector2(0.033, 0.0), Vector2(0.028, 0.010)]
			_add_tinted_dome(stb, sc_p, b_scar, 6 if is_hero else 4, scar_col, 0.76, float(b) * 0.19)
			if is_hero or b % 2 == 0:
				var out_t := sc_p + Vector3(cos(a) * 0.028, -0.008, sin(a) * 0.028)
				_add_tinted_dome(stb, out_t, tear_prof, 6 if is_hero else 4, tear_white if b % 2 == 0 else tear_gold, 0.76, float(b) * 0.19)
			var n_sub := 3 if is_hero else 1
			for sb: int in n_sub:
				var sa := a + (float(sb) - float(n_sub - 1) * 0.5) * 0.74
				var s_orig := p_fork.lerp(b_end, 0.56 + 0.36 * float(sb) / maxf(1.0, float(n_sub)))
				var s_end := s_orig + Vector3(cos(sa) * spread * 0.42, 0.16 + 0.06 * float((b + sb) % 2), sin(sa) * spread * 0.42)
				if is_hero:
					_add_limb(stb, s_orig, s_end, 0.014, 0.006, 4, 2, Vector3(0, 0.015, 0), 0.46, 0.18, float(b + sb) * 0.31)
				var sprays_per := 3 if is_hero else 2
				for sp_i: int in sprays_per:
					var la := sa + float(sp_i) * golden
					var lp := s_orig.lerp(s_end, 0.52 + 0.48 * float(sp_i) / float(sprays_per))
					_add_leaf_spray(stl, lp, Vector3(cos(la) * 0.86, 0.52, sin(la) * 0.86),
						0.28 if is_hero else 0.40, 0.25 if is_hero else 0.36, 3 if is_hero else 2, 0.58, 0.16, seed_val + b * 19 + sb * 7 + sp_i)
		for ap: int in (4 if is_hero else 2):
			var aa := float(ap) * golden
			_add_leaf_spray(stl, Vector3(cos(aa) * 0.10, 0.84 + 0.04 * float(ap % 2), sin(aa) * 0.10),
				Vector3(cos(aa) * 0.70, 0.72, sin(aa) * 0.70), 0.28, 0.26, 3 if is_hero else 2, 0.55, 0.12, seed_val + 95 + ap)

	elif arch in ["myrrh", "myrrh_tapped"]:
		# Commiphora myrrha (#40, 2-4 m): stout peeling papery grey-tan trunk, knotted zig-zagging
		# divaricate branches armed with sharp woody spines, sparse small trifoliate leaves, and
		# dark amber-red resin beads on `myrrh_tapped`!
		has_b = true; has_l = true
		var is_tapped := (arch == "myrrh_tapped")
		var b_sides := 7 if is_hero else 5
		var p_fork := Vector3(-0.01, 0.26, 0.015)
		_add_limb(stb, Vector3(0.0, -0.04, 0.0), p_fork, 0.070, 0.052, b_sides, 3 if is_hero else 2,
			Vector3(-0.015, 0.0, 0.012), 1.0, 0.90, 0.05, 0.22)
		# Peeling papery grey-cream bark collars on trunk
		var peel_col := Color(1.26, 1.20, 1.06)
		for pc_i: int in 2:
			var py := 0.08 + float(pc_i) * 0.10
			var p_prof := [Vector2(0.060 - float(pc_i) * 0.005, -0.008), Vector2(0.068 - float(pc_i) * 0.005, 0.002), Vector2(0.058 - float(pc_i) * 0.005, 0.010)]
			_add_tinted_dome(stb, Vector3(0.0, py, 0.0), p_prof, b_sides, peel_col, 0.96, 0.05)
		var myrrh_red := Color(1.46, 0.34, 0.14)
		var myrrh_amb := Color(1.62, 0.56, 0.18)
		var cut_col := Color(1.18, 0.62, 0.40)
		var bead_prof := [Vector2(0.0, -0.018), Vector2(0.020, -0.007), Vector2(0.022, 0.006), Vector2(0.011, 0.017), Vector2(0.0, 0.022)]
		if is_tapped:
			for tb_i: int in (3 if is_hero else 2):
				var ty := 0.07 + float(tb_i) * 0.065
				var cut_p := [Vector2(0.058, -0.010), Vector2(0.064, 0.0), Vector2(0.058, 0.010)]
				_add_tinted_dome(stb, Vector3(0.0, ty, 0.0), cut_p, b_sides, cut_col, 0.96, 0.05)
				for d_i: int in (2 if is_hero else 1):
					var da := float(tb_i) * 1.4 + float(d_i) * PI * 0.85
					var dc := Vector3(cos(da) * 0.062, ty - 0.005, sin(da) * 0.062)
					_add_tinted_dome(stb, dc, bead_prof, 6 if is_hero else 4, myrrh_red if (tb_i + d_i) % 2 == 0 else myrrh_amb, 0.96, 0.05)
		# Knotted zig-zagging thorny primary & secondary Commiphora boughs
		var n_b := 5 if is_hero else 4
		for b: int in n_b:
			var a := float(b) / float(n_b) * TAU + 0.42
			var elbow := Vector3(cos(a) * 0.24, 0.48 + 0.06 * float(b % 2), sin(a) * 0.24)
			var zig_a := a + (0.38 if b % 2 == 0 else -0.38)
			var b_tip := Vector3(cos(zig_a) * 0.46, 0.78 + 0.12 * float((b + 1) % 2), sin(zig_a) * 0.46)
			_add_limb(stb, p_fork, elbow, 0.040, 0.025, 5 if is_hero else 4, 2, Vector3(0, 0.02, 0), 0.90, 0.62, float(b) * 0.21)
			_add_limb(stb, elbow, b_tip, 0.024, 0.010, 4, 2, Vector3(0, -0.02, 0), 0.62, 0.28, float(b) * 0.21)
			if is_tapped and (is_hero or b % 2 == 0):
				var bp := p_fork.lerp(elbow, 0.52) + Vector3(cos(a) * 0.026, -0.008, sin(a) * 0.026)
				_add_tinted_dome(stb, bp, bead_prof, 6 if is_hero else 4, myrrh_amb if b % 2 == 0 else myrrh_red, 0.75, float(b) * 0.21)
			# Divaricate thorny lateral branchlets + sharp spines (`is_hero`) + sparse small trifoliate foliage tufts
			var n_tw := 3 if is_hero else 1
			for tw: int in n_tw:
				var ta2 := zig_a + (float(tw) - 1.0) * 0.92
				var tw_o := elbow.lerp(b_tip, 0.25 + 0.32 * float(tw))
				var tw_e := tw_o + Vector3(cos(ta2) * 0.18, 0.09 + 0.05 * float(tw % 2), sin(ta2) * 0.18)
				if is_hero:
					_add_limb(stb, tw_o, tw_e, 0.012, 0.004, 4, 1, Vector3.ZERO, 0.45, 0.18, float(b + tw) * 0.29)
					# Sharp woody Commiphora spine projecting at ~80 deg
					var sp_a := ta2 + (1.35 if tw % 2 == 0 else -1.35)
					var sp_o := tw_o.lerp(tw_e, 0.45)
					_add_limb(stb, sp_o, sp_o + Vector3(cos(sp_a) * 0.065, 0.025, sin(sp_a) * 0.065),
						0.006, 0.0015, 4, 1, Vector3.ZERO, 0.35, 0.30, float(b + tw) * 0.29, 0.0, 0.92)
				# Sparse small trifoliate leaf clusters leaving knotted thorny silhouette clearly readable
				_add_leaf_spray(stl, tw_e, Vector3(cos(ta2) * 0.85, 0.55, sin(ta2) * 0.85),
					0.19 if is_hero else 0.28, 0.17 if is_hero else 0.25, 2, 0.52, 0.12, seed_val + b * 17 + tw * 5)
			_add_leaf_spray(stl, b_tip, Vector3(cos(zig_a) * 0.78, 0.62, sin(zig_a) * 0.78),
				0.20 if is_hero else 0.28, 0.18 if is_hero else 0.25, 2, 0.54, 0.10, seed_val + 80 + b)

	elif arch == "puna_tola":
		# Guari G1 Highland Puna Tola (`Parastrephia lepidophylla / Baccharis`, 0.45-1.10 m):
		# Low, compact, multi-twigged resinous olive-sage hemispherical shrub dome (NOT a fan-crowned mini-tree!)
		has_b = true; has_l = true
		var n_stems := 10
		for s_i: int in n_stems:
			var sa := float(s_i) / float(n_stems) * TAU + 0.18 * float(s_i % 2)
			var r_out := 0.32 + 0.12 * float(s_i % 3) * 0.5
			var sy := 0.36 + 0.20 * float((s_i + 1) % 3) * 0.5
			var s_orig := Vector3(cos(sa) * 0.04, -0.02, sin(sa) * 0.04)
			var s_mid := Vector3(cos(sa) * (r_out * 0.65), sy * 0.55, sin(sa) * (r_out * 0.65))
			var s_tip := Vector3(cos(sa) * r_out, sy, sin(sa) * r_out)
			_add_limb(stb, s_orig, s_mid, 0.024, 0.014, 4, 1, Vector3.ZERO, 1.0, 0.55, float(s_i) * 0.23)
			_add_limb(stb, s_mid, s_tip, 0.014, 0.006, 4, 1, Vector3.ZERO, 0.55, 0.22, float(s_i) * 0.23)
			# Upright secondary resinous twiglet rising into the upper shrub dome
			var up_tip := s_mid + Vector3(cos(sa + 0.25) * 0.10, 0.30 + 0.08 * float(s_i % 2), sin(sa + 0.25) * 0.10)
			_add_limb(stb, s_mid, up_tip, 0.011, 0.005, 4, 1, Vector3.ZERO, 0.55, 0.18, float(s_i) * 0.31)
		# Dense low rounded dome of upward-cupped resinous micro-foliage tufts from y=0.14 skirt to y=0.88 crown
		for ring_i: int in 3:
			var n_ring := 9 if ring_i == 0 else (7 if ring_i == 1 else 4)
			var r_ring := 0.38 if ring_i == 0 else (0.24 if ring_i == 1 else 0.08)
			var y_ring := 0.18 if ring_i == 0 else (0.44 if ring_i == 1 else 0.66)
			for k: int in n_ring:
				var ka := float(k) / float(n_ring) * TAU + float(ring_i) * 0.65
				var pivot := Vector3(cos(ka) * r_ring, y_ring + 0.03 * float(k % 2), sin(ka) * r_ring)
				var out_d := Vector3(cos(ka) * (0.82 - 0.28 * float(ring_i)), 0.58 + 0.22 * float(ring_i), sin(ka) * (0.82 - 0.28 * float(ring_i)))
				_add_leaf_spray(stl, pivot, out_d, 0.25, 0.26, 2, 0.56, 0.06, seed_val + ring_i * 23 + k * 7)

	var b_mesh: ArrayMesh = null
	var l_mesh: ArrayMesh = null
	if has_b:
		stb.generate_normals()
		b_mesh = stb.commit()
	if has_l:
		l_mesh = stl.commit()
	return [b_mesh, l_mesh]
