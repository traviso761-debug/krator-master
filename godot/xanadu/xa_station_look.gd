extends Node3D
## XANADU STATION QUALITY PASS (`godot/xanadu/xa_station_look.gd`).
## Brings the full `xanadu_open` Phase 1 + Phase 2 graphical quality, 1K PBR material restoration, de-linearized 3D crowns,
## smooth lotus-trumpet leaf bowls & 3D cupped lotus blooms, unbroken hanging ribbons, grounded ivory-travertine White Gills
## (`rock.lamina.pipe` 1K PBR), dreamlike drifting silk petals/motes (`XaDreamAir`), and AgX-calibrated psychedelic/orientalist
## flora (`XaOrientalFlora`) to all 6 Xanadu stations in `res://biome_testbed.tscn`:
##   - `steppe`  (Xanadu Valley Meadows & Orchard Woods)
##   - `floor`   (Climax Valley Floor Canopy & Streams)
##   - `cloud`   (Cloud-Belt Karst & Moss Forest)
##   - `descent` (Terraced River Descent & Gorges)
##   - `ranges`  (High Limestone Pinnacles & Subalpine)
##   - `gills`   (Karst White Gills & Breath-Pipes)

const XaOrientalFlora := preload("res://xanadu/xa_oriental_flora.gd")
const XaDreamAir := preload("res://xanadu/xa_dream_air.gd")
const XaFauna := preload("res://xanadu/xa_fauna.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const SamplerScript := preload("res://krator/biome_testbed_sampler.gd")

const LOTUS_CELL := Rect2(0.021, 0.361, 0.314, 0.273)
const RACEME_CELL := Rect2(0.352, 0.670, 0.301, 0.303)
const BEARD_CELL := Rect2(0.375, 0.348, 0.250, 0.309)
const WILLOW_CELL := Rect2(0.408, 0.336, 0.184, 0.330)
const HANG_CELL := Rect2(0.184, 0.016, 0.631, 0.936)
const SHELFOAK_CELLS := [
	Rect2(0.019, 0.031, 0.291, 0.271),
	Rect2(0.350, 0.354, 0.301, 0.279),
	Rect2(0.680, 0.688, 0.308, 0.281),
]

var _tex_cache := {}
var _ori_ready := false
var _ori_protos := {}
var _ori_by_species := {}
var _ori_root: Node3D = null
var _dream_air: Node3D = null
var _xa_fauna: RefCounted = null
var _active_sampler: RefCounted = null
var last_stats := {}

var _lotus_cup_mesh: ArrayMesh = null
var _broad_dome_mesh: ArrayMesh = null
var _topiary_dome_mesh: ArrayMesh = null


func _ready() -> void:
	_ori_root = Node3D.new()
	_ori_root.name = "XanaduOrientalFlora"
	add_child(_ori_root)
	set_process(true)


func clear_pass() -> void:
	_active_sampler = null
	if _xa_fauna != null:
		_xa_fauna.call("clear_all")
	if _ori_root != null:
		for ch: Node in _ori_root.get_children():
			_ori_root.remove_child(ch)
			ch.free()
		_ori_root.visible = false
	if _dream_air != null:
		_dream_air.visible = false


func _process(delta: float) -> void:
	if _ori_root != null and _ori_root.visible and _xa_fauna != null:
		_xa_fauna.call("step", clampf(delta, 0.0, 0.1), _active_sampler)


func _repo_root() -> String:
	return ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")


func _tex(abs_path: String, role: String) -> Texture2D:
	var key := abs_path + "|" + role
	if _tex_cache.has(key):
		return _tex_cache[key]
	if not FileAccess.file_exists(abs_path):
		_tex_cache[key] = null
		return null
	var t := KratorCook.texture_file(abs_path, role)
	_tex_cache[key] = t
	return t


func _grey_tex(abs_path: String) -> Texture2D:
	var key := abs_path + "|grey"
	if _tex_cache.has(key):
		return _tex_cache[key]
	if not FileAccess.file_exists(abs_path):
		_tex_cache[key] = null
		return null
	var img := Image.load_from_file(abs_path)
	if img == null or img.is_empty():
		_tex_cache[key] = null
		return null
	img.convert(Image.FORMAT_L8)
	img.convert(Image.FORMAT_RGB8)
	img.generate_mipmaps()
	var t := ImageTexture.create_from_image(img)
	_tex_cache[key] = t
	return t


func _ensure_shared_assets() -> void:
	if _lotus_cup_mesh == null:
		_lotus_cup_mesh = _build_unit_lotus_cup()
	if _topiary_dome_mesh == null:
		_topiary_dome_mesh = _build_unit_topiary_dome()
	if not _ori_ready:
		_ori_ready = true
		XaOrientalFlora.build_prototypes(_ori_protos, _ori_by_species)
		XaOrientalFlora.dress_materials(_ori_protos, _repo_root(), _tex_cache, 0.95)
	if _xa_fauna == null:
		_xa_fauna = XaFauna.new()
	_xa_fauna.call("ensure_materials", _repo_root() + "/core/materials/library/", Callable(self, "_tex"))


## Main entry point called by `biome_testbed.gd` when `current_biome_id == "xanadu"`.
func apply_station(station_id: String, world_root: Node3D, sampler: RefCounted, cam: Camera3D) -> Dictionary:
	clear_pass()
	if world_root == null or sampler == null:
		return {}
	_ensure_shared_assets()
	_active_sampler = sampler
	_ori_root.visible = true

	var repo := _repo_root()
	var xa_tex := repo + "/biomes/xanadu/tex/"
	var lib_dir := repo + "/core/materials/library/"
	var dream_k := 1.12 if station_id == "cloud" else (0.78 if station_id in ["ranges", "gills", "alph-head"] else 0.96)

	var stats := {
		"station": station_id,
		"buckets_dressed": 0,
		"items_dressed": 0,
		"pipes_grounded": 0,
		"oriental_trees": 0,
		"oriental_clusters": 0,
		"fauna_total": 0,
		"fauna_species": 0,
	}

	_dress_buckets(station_id, world_root, sampler, xa_tex, lib_dir, dream_k, stats)
	_dress_items(station_id, world_root, sampler, xa_tex, lib_dir, dream_k, stats)
	_populate_oriental_flora(station_id, sampler, stats)
	_populate_xanadu_fauna(station_id, sampler, stats)
	_ensure_dream_air(cam, station_id)
	last_stats = stats

	return stats


func _sp(fgrp: Node3D, sampler: RefCounted, sp: String, wx: float, wz: float, yaw: float, rr: float = 4.0, sc: float = 1.0, var_i: int = 0) -> int:
	var n: Node3D = _xa_fauna.call("spawn_species", fgrp, sampler, sp, wx, wz, yaw, rr, sc, var_i) as Node3D
	return 1 if n != null else 0


func _populate_xanadu_fauna(station_id: String, sampler: RefCounted, stats: Dictionary) -> void:
	if _xa_fauna == null or sampler == null:
		return
	var fgrp := Node3D.new()
	fgrp.name = "XanaduFauna"
	_ori_root.add_child(fgrp)
	var total := 0
	match station_id:
		"steppe":
			# Orchard meadows, dry outer spurs & Sacred River lotus shallows:
			# Imperial Peafowl (displaying 11-plume 3D-ocelli wheel!), Plateau Kiang band, Shaggy Yak & Alpaca pasture,
			# Dry-Margin Clubback 4-club hexapod, Shangri-La cranes, musk-deer, pheasants, Brocade Koi & Mandarin Ducks!
			total += _sp(fgrp, sampler, "imperial_peafowl", -467.8, 1927.2, -0.42, 0.0, 1.18)
			total += _sp(fgrp, sampler, "imperial_peafowl", -465.2, 1928.8, -0.85, 1.8, 1.06)
			total += _sp(fgrp, sampler, "plateau_kiang", -462.5, 1922.5, -0.55, 2.2, 1.04)
			total += _sp(fgrp, sampler, "plateau_kiang", -458.8, 1920.2, -0.35, 3.8, 0.98)
			total += _sp(fgrp, sampler, "plateau_kiang", -464.8, 1918.5, -0.68, 3.2, 1.02)
			total += _sp(fgrp, sampler, "yak", -471.2, 1923.8, 0.32, 1.8, 1.06)
			total += _sp(fgrp, sampler, "yak", -474.6, 1920.8, 0.12, 2.8, 0.98)
			total += _sp(fgrp, sampler, "alpaca", -469.2, 1919.4, 0.18, 2.0, 1.04)
			total += _sp(fgrp, sampler, "alpaca", -467.0, 1917.4, -0.15, 2.5, 0.96)
			total += _sp(fgrp, sampler, "clubback", -534.0, 1902.0, 0.72, 0.8, 1.0)
			total += _sp(fgrp, sampler, "shangri_crane", -468.6, 1929.4, -0.55, 0.8, 1.06)
			total += _sp(fgrp, sampler, "shangri_crane", -464.0, 1925.8, -0.35, 0.8, 1.02)
			total += _sp(fgrp, sampler, "cloud_musk_deer", -466.5, 1925.0, -0.75, 0.8, 1.06)
			total += _sp(fgrp, sampler, "eared_pheasant", -470.2, 1930.0, -0.65, 0.6, 1.08)
			# Sacred River shallows (`water:1` at `(-381.9, 1958.9)`..`(-361.8, 1952.1)`):
			total += _sp(fgrp, sampler, "lotus_koi_carp", -381.9, 1958.9, 0.4, 1.8, 1.15, 0)
			total += _sp(fgrp, sampler, "lotus_koi_carp", -380.8, 1958.3, 1.2, 1.8, 1.10, 1)
			total += _sp(fgrp, sampler, "lotus_koi_carp", -382.7, 1959.4, -0.7, 1.8, 1.12, 2)
			total += _sp(fgrp, sampler, "mandarin_teal", -379.8, 1957.9, 0.6, 1.5, 1.14)
			total += _sp(fgrp, sampler, "mandarin_teal", -383.2, 1959.8, 0.9, 1.5, 1.08)
			total += _sp(fgrp, sampler, "ice_lake_char", -361.8, 1952.1, 0.3, 2.5, 1.05)
			total += _sp(fgrp, sampler, "giant_pike", -321.9, 1942.1, -0.5, 1.8, 1.04)
		"floor":
			# Climax Valley Floor Canopy & Adjacent Salt Lake Bay:
			# Silken Cloud-Gibbons perched in climax tree crowns, Imperial Peafowl fan display, Red Pandas, Cranes,
			# Musk-Deer & Pheasants on the bamboo glade, plus Lake Plesiosaur, Sturgeon, Char & Divers in the Salt Lake bay!
			total += _sp(fgrp, sampler, "imperial_peafowl", -1291.2, -117.2, 0.65, 0.0, 1.20)
			total += _sp(fgrp, sampler, "imperial_peafowl", -1294.6, -120.2, 0.95, 1.6, 1.06)
			# Grounded mossy nurse-log in the sunlit glade with a pair of Silken Cloud-Gibbons + upper canopy gibbon!
			var log_p := OhSereneFauna._safe_ground_point(sampler, -1295.6, -121.0, false)
			var nlog := MeshInstance3D.new()
			var nmesh := CylinderMesh.new()
			nmesh.top_radius = 0.24
			nmesh.bottom_radius = 0.28
			nmesh.height = 2.6
			nlog.mesh = nmesh
			nlog.material_override = (_xa_fauna.get("_mats") as Dictionary).get("canopy_bough")
			nlog.position = log_p + Vector3(0.0, 0.16, 0.0)
			nlog.rotation_degrees = Vector3(0.0, -38.0, 90.0)
			fgrp.add_child(nlog)
			if _xa_fauna.call("spawn_perched_at", fgrp, "cloud_gibbon", log_p + Vector3(0.32, 0.34, -0.25), -0.92, 1.24) != null:
				total += 1
			if _xa_fauna.call("spawn_perched_at", fgrp, "cloud_gibbon", log_p + Vector3(-0.36, 0.36, 0.28), -0.72, 1.14) != null:
				total += 1
			total += _sp(fgrp, sampler, "cloud_gibbon", -1404.0, -220.0, 0.75, 0.0, 1.14)
			total += _sp(fgrp, sampler, "red_panda", -1292.4, -118.2, 0.85, 0.5, 1.16)
			total += _sp(fgrp, sampler, "red_panda", -1293.8, -119.4, 0.55, 0.5, 1.08)
			total += _sp(fgrp, sampler, "shangri_crane", -1297.5, -122.5, 0.75, 1.5, 1.06)
			total += _sp(fgrp, sampler, "cloud_musk_deer", -1296.0, -119.8, 0.95, 1.5, 1.05)
			total += _sp(fgrp, sampler, "eared_pheasant", -1290.0, -116.4, 0.70, 0.5, 1.10)
			# Salt Lake cove (`(-1040, -1024)` in FarWater / FarTerrain):
			total += _sp(fgrp, sampler, "lake_plesiosaur", -1040.0, -1024.0, -0.45, 4.5, 1.06)
			total += _sp(fgrp, sampler, "lake_sturgeon", -1034.0, -1018.0, 0.35, 3.5, 1.04)
			total += _sp(fgrp, sampler, "ice_lake_char", -1046.0, -1020.0, 0.85, 3.5, 1.05)
			total += _sp(fgrp, sampler, "lake_diver", -1036.0, -1028.0, -0.25, 2.5, 1.08)
		"cloud":
			# Cloud-Belt Karst & Moss Forest:
			# Cloud Leopard ambush felids on karst crags, Silken Cloud-Gibbons on mossy boughs, Highland Reindeer,
			# Golden Cloud-Takin, Red Pandas, Musk-Deer & Eared Pheasants
			total += _sp(fgrp, sampler, "cloud_leopard", 402.5, 1232.0, -0.65, 0.4, 1.12)
			total += _sp(fgrp, sampler, "cloud_leopard", 496.0, 1136.0, 0.55, 1.2, 1.06)
			total += _sp(fgrp, sampler, "cloud_gibbon", 398.5, 1230.5, -0.45, 0.0, 1.18)
			total += _sp(fgrp, sampler, "cloud_gibbon", 406.0, 1235.5, -0.95, 0.0, 1.12)
			total += _sp(fgrp, sampler, "reindeer", 413.0, 1236.0, -0.85, 2.0, 1.04)
			total += _sp(fgrp, sampler, "reindeer", 417.5, 1238.5, -0.60, 2.5, 0.98)
			total += _sp(fgrp, sampler, "red_panda", 396.0, 1230.0, 1.35, 1.5, 1.08)
			total += _sp(fgrp, sampler, "cloud_musk_deer", 408.0, 1234.0, 1.55, 2.5, 1.02)
			total += _sp(fgrp, sampler, "golden_takin", 424.0, 1239.0, 1.25, 4.0, 1.0)
			total += _sp(fgrp, sampler, "eared_pheasant", 393.5, 1228.5, 1.75, 1.5, 1.06)
		"descent":
			# Terraced River Descent & Deep Ālph Gorge Pools:
			# Deep Gorge Lake Plesiosaur, Armoured Lake Sturgeon, Brocade Lotus Koi Carp (`kohaku`, `yamabuki`, `jade_sanke`),
			# Jade-Winged Mandarin Ducks, Crested Lake Divers, Ice-Lake Char, Giant Reed-Pike, Dry-Bench Clubback,
			# Imperial Peafowl, Cloud Gibbons, Cloud Leopard & Soaring Bone-Eater!
			total += _sp(fgrp, sampler, "lake_plesiosaur", -1330.2, -1274.7, 0.78, 1.5, 1.05)
			total += _sp(fgrp, sampler, "lake_sturgeon", -1333.0, -1277.2, 0.65, 2.0, 1.04)
			total += _sp(fgrp, sampler, "lake_diver", -1327.8, -1272.4, 0.92, 1.2, 1.12)
			total += _sp(fgrp, sampler, "mandarin_teal", -1283.4, -1229.8, 0.55, 1.0, 1.18)
			total += _sp(fgrp, sampler, "mandarin_teal", -1284.6, -1230.9, 0.82, 1.0, 1.12)
			total += _sp(fgrp, sampler, "lotus_koi_carp", -1282.8, -1229.2, 0.35, 1.2, 1.22, 0)
			total += _sp(fgrp, sampler, "lotus_koi_carp", -1283.9, -1230.3, 1.15, 1.2, 1.18, 1)
			total += _sp(fgrp, sampler, "lotus_koi_carp", -1285.0, -1231.2, -0.45, 1.2, 1.20, 2)
			total += _sp(fgrp, sampler, "ice_lake_char", -1179.6, -1130.6, 0.45, 1.8, 1.08)
			total += _sp(fgrp, sampler, "ice_lake_char", -1181.2, -1131.8, 0.72, 1.8, 1.02)
			total += _sp(fgrp, sampler, "giant_pike", -1281.8, -1228.5, -0.65, 1.2, 1.06)
			total += _sp(fgrp, sampler, "clubback", -1224.0, -1248.0, 0.62, 0.6, 1.02)
			total += _sp(fgrp, sampler, "imperial_peafowl", -1219.5, -1251.5, 0.42, 0.0, 1.16)
			total += _sp(fgrp, sampler, "cloud_gibbon", -996.0, -1074.0, -1.8, 0.0, 1.14)
			total += _sp(fgrp, sampler, "cloud_leopard", -1256.0, -1188.0, 0.35, 1.0, 1.06)
			total += _sp(fgrp, sampler, "bone_eater", -1240.0, -1240.0, 0.0, 30.0, 1.08)
			total += _sp(fgrp, sampler, "shangri_crane", -994.0, -1072.0, -2.15, 2.5, 1.04)
			total += _sp(fgrp, sampler, "red_panda", -986.0, -1066.0, -2.35, 2.0, 1.05)
			total += _sp(fgrp, sampler, "eared_pheasant", -983.0, -1064.0, -1.95, 2.0, 1.04)
		"ranges":
			# High Limestone Pinnacles & Subalpine (`5,500-6,220 m`):
			# Woolly Frost Trunker 6-limbed cushion browsers, Highland Gapebill boulder ambusher (splitting cobalt-blue beak!),
			# Bearded Bone-Eaters (1 crag-perched + 2 thermal-soaring), Cloud Leopard, Plateau Kiang, Yak, Reindeer, Alpaca & Takin!
			total += _sp(fgrp, sampler, "frost_trunker", -84.8, 1973.6, -0.35, 0.3, 1.10)
			total += _sp(fgrp, sampler, "frost_trunker", -86.6, 1976.4, -0.15, 1.5, 1.02)
			total += _sp(fgrp, sampler, "frost_trunker", -89.8, 1979.4, 0.72, 1.8, 0.94)
			total += _sp(fgrp, sampler, "gapebill", -81.4, 1973.2, -0.62, 0.2, 1.04)
			total += _sp(fgrp, sampler, "bone_eater", -83.2, 1971.0, -0.45, 0.0, 1.16)
			total += _sp(fgrp, sampler, "bone_eater", -84.0, 1978.0, 0.0, 26.0, 1.12)
			total += _sp(fgrp, sampler, "bone_eater", -68.0, 1998.0, 1.8, 34.0, 1.06)
			total += _sp(fgrp, sampler, "cloud_leopard", -91.8, 1969.2, 0.62, 0.5, 1.08)
			total += _sp(fgrp, sampler, "plateau_kiang", -74.0, 1990.0, 0.22, 3.0, 1.04)
			total += _sp(fgrp, sampler, "plateau_kiang", -70.5, 1993.5, 0.08, 3.5, 0.98)
			total += _sp(fgrp, sampler, "yak", -66.5, 1997.5, -0.28, 2.5, 1.06)
			total += _sp(fgrp, sampler, "reindeer", -78.5, 1986.5, 0.35, 2.5, 1.04)
			total += _sp(fgrp, sampler, "alpaca", -76.0, 1988.8, 0.15, 2.2, 1.02)
			total += _sp(fgrp, sampler, "golden_takin", -80.0, 1984.0, -0.25, 3.5, 1.02)
			total += _sp(fgrp, sampler, "eared_pheasant", -93.5, 1967.5, 0.55, 2.0, 1.04)
		"gills":
			# Karst White Gills (`~5,500 m`, alongside native `breathrider`, `beadrunner`, `throatmaw` Gills hexapods):
			# Soaring & crag-perched Bearded Bone-Eaters, Woolly Frost Trunkers, Highland Gapebill, Golden Takin & Musk-Deer
			total += _sp(fgrp, sampler, "bone_eater", 172.0, -1242.0, 0.0, 32.0, 1.14)
			total += _sp(fgrp, sampler, "bone_eater", 198.8, -1188.8, -2.25, 0.0, 1.10)
			total += _sp(fgrp, sampler, "frost_trunker", 194.2, -1195.8, -2.40, 0.8, 1.06)
			total += _sp(fgrp, sampler, "frost_trunker", 190.8, -1199.4, -2.15, 1.8, 0.98)
			total += _sp(fgrp, sampler, "gapebill", 184.0, -1368.0, 0.55, 0.3, 1.02)
			total += _sp(fgrp, sampler, "golden_takin", 196.5, -1192.5, -2.45, 2.5, 1.0)
			total += _sp(fgrp, sampler, "cloud_musk_deer", 189.0, -1204.0, -2.55, 3.0, 0.98)
			total += _sp(fgrp, sampler, "eared_pheasant", 201.0, -1186.0, -2.20, 1.8, 1.04)
		"alph-head":
			# Alph's Head Subglacial Caldera Pool (`Alph's pool` 240 m lake at `4,547.1 m`, `3.83 m` deep at `(-436, -64)`) & Rim:
			# Solitary Lake Plesiosaur surfacing in Alph's Pool, Armoured Lake Sturgeon, Ice-Lake Char shoal, Lake Divers,
			# Mandarin Ducks, Brocade Koi in calm cove, plus Frost Trunkers, Gapebill, Yak & soaring Bone-Eaters on the rim!
			total += _sp(fgrp, sampler, "lake_plesiosaur", -436.0, -64.0, -2.35, 0.8, 1.08)
			total += _sp(fgrp, sampler, "lake_sturgeon", -433.0, -61.5, -2.10, 1.8, 1.05)
			total += _sp(fgrp, sampler, "ice_lake_char", -439.2, -66.5, -2.45, 2.0, 1.08)
			total += _sp(fgrp, sampler, "ice_lake_char", -437.8, -68.0, -2.20, 2.0, 1.02)
			total += _sp(fgrp, sampler, "lake_diver", -441.5, -67.8, -2.30, 1.2, 1.14)
			total += _sp(fgrp, sampler, "mandarin_teal", -440.2, -69.2, -2.15, 1.0, 1.18)
			total += _sp(fgrp, sampler, "mandarin_teal", -438.8, -70.0, -2.45, 1.0, 1.14)
			total += _sp(fgrp, sampler, "lotus_koi_carp", -441.0, -68.5, -2.0, 1.2, 1.22, 0)
			total += _sp(fgrp, sampler, "lotus_koi_carp", -439.8, -69.6, -1.6, 1.2, 1.18, 1)
			total += _sp(fgrp, sampler, "lotus_koi_carp", -442.2, -69.2, -2.4, 1.2, 1.20, 2)
			total += _sp(fgrp, sampler, "frost_trunker", -510.5, -168.0, 0.65, 1.2, 1.06)
			total += _sp(fgrp, sampler, "gapebill", -512.0, -228.0, 0.45, 0.3, 1.02)
			total += _sp(fgrp, sampler, "yak", -516.0, -164.0, 0.35, 2.2, 1.04)
			total += _sp(fgrp, sampler, "golden_takin", -506.0, -173.0, 0.85, 2.5, 1.0)
			total += _sp(fgrp, sampler, "bone_eater", -430.0, -70.0, 0.0, 32.0, 1.12)
	stats["fauna_total"] = total
	stats["fauna_species"] = (_xa_fauna.get("species_counts") as Dictionary).size()


## Curated sightlines & extra POIs for Xanadu stations where raw HTML coordinates sat in a narrow ditch or behind a convex brow.
static func curated_hero_override(station_id: String, sampler: RefCounted) -> Dictionary:
	if sampler == null:
		return {}
	if station_id == "steppe":
		# Frame the rolling emerald orchard meadow plateau overlooking the chasm rim, lotus trumpets & painted-silk parasols
		var ex := -488.0
		var ez := 1936.0
		var tx := -352.0
		var tz := 1888.0
		var ey := float(sampler.call("terrain_h", ex, ez)) + 5.8
		var ty := float(sampler.call("terrain_h", tx, tz)) + 6.5
		return {"eye": Vector3(ex, ey, ez), "target": Vector3(tx, ty, tz)}
	if station_id == "gills":
		# View 0 ("A breathing gill at the Bhlo") frames the soaring branching White Gills amphitheatre cleanly (the raw Suq
		# target [287, 5466, -1219] lay 39 m below the 4 m grid behind a hill brow)
		var ex2 := 209.08
		var ez2 := -1171.68
		var gh2 := float(sampler.call("terrain_h", ex2, ez2))
		return {"eye": Vector3(ex2, maxf(5544.76, gh2 + 3.5), ez2), "target": Vector3(135.0, 5518.0, -1315.0)}
	return {}


static func extra_station_pois(station_id: String, sampler: RefCounted) -> Array:
	if sampler == null:
		return []
	if station_id == "steppe":
		var ex := -488.0
		var ez := 1936.0
		var tx := -352.0
		var tz := 1888.0
		var f_eye := OhSereneFauna._safe_ground_point(sampler, -474.2, 1931.2, false)
		var f_tgt := OhSereneFauna._safe_ground_point(sampler, -466.8, 1924.8, false)
		var cb_hit: Dictionary = XaFauna.find_habitat_point(sampler, "land", -534.0, 1902.0, 0.0, 24.0)
		var cb_p: Vector3 = cb_hit["pos"] as Vector3
		var cb_eye := OhSereneFauna._safe_ground_point(sampler, cb_p.x + 7.4, cb_p.z - 3.6, false)
		return [
			{
				"label": "[View] Orchard Meadow & Chasm Rim",
				"eye": Vector3(ex, float(sampler.call("terrain_h", ex, ez)) + 5.8, ez),
				"target": Vector3(tx, float(sampler.call("terrain_h", tx, tz)) + 6.5, tz),
				"walk": false,
			},
			{
				"label": "[Fauna] Imperial Peafowl, Plateau Kiang & Yak Meadow",
				"eye": f_eye + Vector3(0.0, 1.55, 0.0),
				"target": f_tgt + Vector3(0.0, 0.85, 0.0),
				"walk": false,
			},
			{
				"label": "[Fauna] Dry-Margin Clubback 4-Club Hexapod",
				"eye": cb_eye + Vector3(0.0, 2.35, 0.0),
				"target": cb_p + Vector3(0.0, 1.75, 0.0),
				"walk": false,
			},
		]
	if station_id == "floor":
		var p_eye := OhSereneFauna._safe_ground_point(sampler, -1287.2, -113.8, false)
		var p_tgt := OhSereneFauna._safe_ground_point(sampler, -1292.2, -118.2, false)
		var gb_p := OhSereneFauna._safe_ground_point(sampler, -1295.6, -121.0, false)
		return [
			{
				"label": "[Fauna] Imperial Peafowl Fan, Red Pandas & Cranes",
				"eye": p_eye + Vector3(0.0, 1.42, 0.0),
				"target": p_tgt + Vector3(0.0, 0.68, 0.0),
				"walk": false,
			},
			{
				"label": "[Fauna] Silken Cloud-Gibbon Pair on Mossy Nurse-Log",
				"eye": gb_p + Vector3(-2.35, 1.18, 1.85),
				"target": gb_p + Vector3(0.0, 0.68, 0.0),
				"walk": false,
			},
		]
	if station_id == "cloud":
		var cl_hit: Dictionary = XaFauna.find_habitat_point(sampler, "crag", 402.5, 1232.0, 0.0, 44.0)
		var cl_p: Vector3 = cl_hit["pos"] as Vector3
		var cl_eye := OhSereneFauna._safe_ground_point(sampler, cl_p.x - 5.2, cl_p.z - 4.8, false)
		return [{
			"label": "[Fauna] Cloud Leopard, Canopy Gibbons & Reindeer",
			"eye": cl_eye + Vector3(0.0, 1.65, 0.0),
			"target": cl_p + Vector3(0.0, 0.85, 0.0),
			"walk": false,
		}]
	if station_id == "descent":
		var koi_hit: Dictionary = XaFauna.find_habitat_point(sampler, "shallow_water", -1283.4, -1229.8, 0.25, 90.0)
		var koi_p: Vector3 = koi_hit["pos"] as Vector3
		return [{
			"label": "[Fauna] Ālph Pool Brocade Koi, Mandarin Ducks & Reed-Pike",
			"eye": koi_p + Vector3(-3.8, 1.75, -3.6),
			"target": koi_p + Vector3(0.0, 0.05, 0.0),
			"walk": false,
		}]
	if station_id == "ranges":
		var rg_tgt := OhSereneFauna._safe_ground_point(sampler, -84.2, 1973.8, false)
		var rg_eye := OhSereneFauna._safe_ground_point(sampler, -90.8, 1966.8, false)
		return [{
			"label": "[Fauna] Frost Trunkers, Blue-Mawed Gapebill & Bone-Eater",
			"eye": rg_eye + Vector3(0.0, 2.05, 0.0),
			"target": rg_tgt + Vector3(0.0, 1.15, 0.0),
			"walk": false,
		}]
	if station_id == "gills":
		var gl_tgt := OhSereneFauna._safe_ground_point(sampler, 195.8, -1193.2, false)
		var gl_eye := OhSereneFauna._safe_ground_point(sampler, 203.2, -1185.4, false)
		return [{
			"label": "[Fauna] White Gills Bone-Eater, Frost Trunkers & Takin",
			"eye": gl_eye + Vector3(0.0, 1.85, 0.0),
			"target": gl_tgt + Vector3(0.0, 1.05, 0.0),
			"walk": false,
		}]
	if station_id == "alph-head":
		var pl_hit: Dictionary = XaFauna.find_habitat_point(sampler, "deep_water", -436.0, -64.0, 2.20, 90.0)
		var pl_p: Vector3 = pl_hit["pos"] as Vector3
		return [{
			"label": "[Fauna] Alph's Pool Lake Plesiosaur, Mandarin Ducks & Koi",
			"eye": pl_p + Vector3(-6.2, 1.95, -6.4),
			"target": pl_p + Vector3(0.0, 0.45, 0.0),
			"walk": false,
		}]
	return []


func _ensure_dream_air(cam: Camera3D, station_id: String) -> void:
	if cam == null:
		return
	if _dream_air == null or not is_instance_valid(_dream_air):
		_dream_air = XaDreamAir.new()
		cam.add_child(_dream_air)
	elif _dream_air.get_parent() != cam:
		if _dream_air.get_parent() != null:
			_dream_air.get_parent().remove_child(_dream_air)
		cam.add_child(_dream_air)
	_dream_air.visible = station_id in ["steppe", "floor", "cloud", "descent", "ranges"]


# ==============================================================================
# 1. BUCKETS DRESSING (1K PBR Bark, Smooth Trumpet Leaf Cups, Grounded White Gills)
# ==============================================================================

func _dress_buckets(station_id: String, world_root: Node3D, sampler: RefCounted,
		xa_tex: String, lib_dir: String, dream_k: float, stats: Dictionary) -> void:
	var buckets := world_root.get_node_or_null("Buckets")
	if buckets == null:
		return
	var mat_cache := {}
	for ch: Node in buckets.get_children():
		var mi := ch as MeshInstance3D
		if mi == null or not mi.visible or mi.mesh == null or mi.mesh.get_surface_count() == 0:
			continue
		var km: Dictionary = mi.get_meta("krator", {}) if mi.has_meta("krator") else {}
		var bname := str(km.get("name", "")).to_lower()
		var bid := str(km.get("id", "")).to_lower()

		# A. White Gills travertine breath-pipe chimneys (`host/host_solid_*` in `xanadu/gills`)
		if station_id == "gills" and (bname.begins_with("host_solid") or bid.contains("host_solid")):
			if mi.mesh is ArrayMesh:
				mi.mesh = _ground_and_uv_gills_pipes(mi.mesh as ArrayMesh, mi.position, sampler, stats)
			var gkey := "gills_lamina_pipe"
			if not mat_cache.has(gkey):
				var gsm := ShaderMaterial.new()
				gsm.shader = KratorBiome.BARK
				gsm.set_shader_parameter("srgb_vcol", false)
				gsm.set_shader_parameter("dream_k", dream_k)
				gsm.set_shader_parameter("colour", Vector3(2.68, 2.58, 2.40))
				gsm.set_shader_parameter("desat_gain", 2.22)
				gsm.set_shader_parameter("flip_v", false)
				var gat := _tex(lib_dir + "rock.lamina.pipe/albedo.jpg", "albedo")
				var gnt := _tex(lib_dir + "rock.lamina.pipe/normal.jpg", "normal")
				var grt := _tex(lib_dir + "rock.lamina.pipe/roughness.png", "data")
				if gat != null:
					gsm.set_shader_parameter("albedo_tex", gat)
					gsm.set_shader_parameter("has_tex", true)
				if gnt != null:
					gsm.set_shader_parameter("normal_tex", gnt)
					gsm.set_shader_parameter("has_normal", true)
					gsm.set_shader_parameter("normal_scale", 1.15)
				if grt != null:
					gsm.set_shader_parameter("rough_tex", grt)
					gsm.set_shader_parameter("has_rough", true)
					gsm.set_shader_parameter("rough_lift", 0.12)
				mat_cache[gkey] = gsm
			mi.material_override = mat_cache[gkey]
			stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1
			continue

		var orig_sm := mi.material_override as ShaderMaterial
		if orig_sm == null or (orig_sm.shader != KratorBiome.BARK and orig_sm.shader != KratorBiome.FOLIAGE):
			continue

		# B. Lotus Trumpet funnels (`xbarkT`): smooth radial normals & green funnel ring colours + smooth veined leaf-pad skin
		var is_trumpet := (bname == "xbarkt" or bid.contains("xbarkt"))
		if is_trumpet and mi.mesh is ArrayMesh:
			mi.mesh = _smooth_trumpet_bucket_mesh(mi.mesh as ArrayMesh)
		elif (bname in ["xwood", "xleaf"] or bname.begins_with("xbark")) and mi.mesh is ArrayMesh:
			mi.mesh = _soften_array_mesh(mi.mesh as ArrayMesh, 0.34)

		var pbr_slot := _bark_slot_for_name(bname)
		var mkey := "%d|%s|%d" % [orig_sm.get_instance_id(), pbr_slot, 1 if is_trumpet else 0]
		if not mat_cache.has(mkey):
			var sm := orig_sm.duplicate() as ShaderMaterial
			sm.set_shader_parameter("srgb_vcol", false)
			sm.set_shader_parameter("dream_k", dream_k)
			if is_trumpet:
				sm.set_shader_parameter("leaf_cup_k", 1.0)
			_bind_bark_pbr(sm, pbr_slot, xa_tex, lib_dir)
			mat_cache[mkey] = sm
		mi.material_override = mat_cache[mkey]
		stats["buckets_dressed"] = int(stats["buckets_dressed"]) + 1


static func _bark_slot_for_name(nm: String) -> String:
	match nm:
		"xbark0", "xwood", "rod":
			return "bark0"
		"xbark1", "xbarka":
			return "bark1"
		"xbark2":
			return "bark2"
		"xbark3", "trunk", "trunkw":
			return "bark3"
		"xbark4", "xbarkt":
			return "bark4_rib"
		"xbark5", "xbarkf":
			return "bark6"
		"boulder":
			return "rock"
		"ball", "cushion", "xleaf":
			return "cushion"
	return ""


func _bind_bark_pbr(sm: ShaderMaterial, slot: String, xa_tex: String, lib_dir: String) -> void:
	if slot == "" or sm.shader != KratorBiome.BARK:
		return
	var specs := {
		"bark0": ["xa:bark0.albedo.webp", "bark.whorled/normal.jpg", "bark.whorled/roughness.png", Vector3.ONE, 1.05, 0.20],
		"bark1": ["xa:bark1.albedo.webp", "wood.petrified/normal.jpg", "wood.petrified/roughness.png", Vector3.ONE, 1.0, 0.12],
		"bark2": ["xa:bark2.albedo.webp", "bark.bark015/normal.jpg", "bark.bark015/roughness.png", Vector3.ONE, 1.1, 0.20],
		"bark3": ["xa:bark3.albedo.webp", "bark.juniper/normal.png", "bark.juniper/roughness.png", Vector3.ONE, 1.22, 0.18],
		"bark4_rib": ["lib:bark.frill.ribbed/albedo.jpg", "bark.frill.ribbed/normal.jpg", "bark.frill.ribbed/roughness.png", Vector3(1.42, 1.26, 1.38), 1.08, 0.16],
		"bark6": ["xa:bark6.albedo.webp", "skin.cactus/normal.jpg", "skin.cactus/roughness.png", Vector3.ONE, 1.0, 0.18],
		"rock": ["xa:rock.albedo.webp", "rock.limestone.karst/normal.png", "rock.limestone.karst/roughness.png", Vector3.ONE, 1.15, 0.20],
		"cushion": ["grey:foliage.tea.clipped/albedo.jpg", "foliage.tea.clipped/normal.jpg", "foliage.tea.clipped/roughness.png", Vector3(1.80, 1.80, 1.80), 1.15, 0.12],
	}
	if not specs.has(slot):
		return
	var sp: Array = specs[slot]
	var asrc := str(sp[0])
	var atex: Texture2D = null
	if asrc.begins_with("grey:"):
		atex = _grey_tex(lib_dir + asrc.trim_prefix("grey:"))
	elif asrc.begins_with("xa:"):
		atex = _tex(xa_tex + asrc.trim_prefix("xa:"), "albedo")
	else:
		atex = _tex(lib_dir + asrc.trim_prefix("lib:"), "albedo")
	var ntex := _tex(lib_dir + str(sp[1]), "normal")
	var rtex := _tex(lib_dir + str(sp[2]), "data")
	if atex != null:
		sm.set_shader_parameter("albedo_tex", atex)
		sm.set_shader_parameter("has_tex", true)
		sm.set_shader_parameter("flip_v", false)
		var cm: Vector3 = sp[3]
		if cm != Vector3.ONE:
			sm.set_shader_parameter("colour", cm)
	if ntex != null:
		sm.set_shader_parameter("normal_tex", ntex)
		sm.set_shader_parameter("has_normal", true)
		sm.set_shader_parameter("normal_scale", float(sp[4]))
	if rtex != null:
		sm.set_shader_parameter("rough_tex", rtex)
		sm.set_shader_parameter("has_rough", true)
		sm.set_shader_parameter("rough_lift", float(sp[5]))


# ==============================================================================
# 2. ITEMS DRESSING (3D Lotus Cups, Dome-Cambered Crowns, Stretched Ribbons, Gills)
# ==============================================================================

func _dress_items(station_id: String, world_root: Node3D, sampler: RefCounted,
		xa_tex: String, lib_dir: String, dream_k: float, stats: Dictionary) -> void:
	var items := world_root.get_node_or_null("Items")
	if items == null:
		return
	var mat_cache := {}
	var broad_cache := {}
	var ribbon_cache := {}
	var soft_cache := {}

	for ch: Node in items.get_children():
		var mmi := ch as MultiMeshInstance3D
		if mmi == null or not mmi.visible or mmi.multimesh == null or mmi.multimesh.mesh == null:
			continue
		var km: Dictionary = mmi.get_meta("krator", {}) if mmi.has_meta("krator") else {}
		var iname := str(km.get("name", "")).to_lower()

		# White Gills items (`gdew`, `gcup`, `gturf`, `glamp`)
		if station_id == "gills":
			if iname == "glamp":
				if not mat_cache.has("glamp"):
					var lmat := StandardMaterial3D.new()
					lmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
					lmat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
					lmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
					lmat.cull_mode = BaseMaterial3D.CULL_DISABLED
					lmat.albedo_color = Color(0.32, 0.72, 1.0, 0.36)
					mat_cache["glamp"] = lmat
				mmi.material_override = mat_cache["glamp"]
				stats["items_dressed"] = int(stats["items_dressed"]) + 1
				continue
			if iname in ["gdew", "gcup"]:
				if mmi.multimesh.mesh is ArrayMesh:
					var m_id := mmi.multimesh.mesh.get_instance_id()
					if not soft_cache.has(m_id):
						soft_cache[m_id] = _soften_array_mesh(mmi.multimesh.mesh as ArrayMesh, 0.45)
					mmi.multimesh.mesh = soft_cache[m_id]
				if not mat_cache.has("gills_sinter"):
					var dsm := ShaderMaterial.new()
					dsm.shader = KratorBiome.BARK
					dsm.set_shader_parameter("srgb_vcol", false)
					dsm.set_shader_parameter("dream_k", dream_k)
					dsm.set_shader_parameter("colour", Vector3(1.25, 1.24, 1.20))
					dsm.set_shader_parameter("desat_gain", 2.10)
					var dat := _tex(lib_dir + "ground.travertine.white/albedo.jpg", "albedo")
					var dnt := _tex(lib_dir + "ground.travertine.white/normal.jpg", "normal")
					var drt := _tex(lib_dir + "ground.travertine.white/roughness.png", "data")
					if dat != null:
						dsm.set_shader_parameter("albedo_tex", dat)
						dsm.set_shader_parameter("has_tex", true)
					if dnt != null:
						dsm.set_shader_parameter("normal_tex", dnt)
						dsm.set_shader_parameter("has_normal", true)
					if drt != null:
						dsm.set_shader_parameter("rough_tex", drt)
						dsm.set_shader_parameter("has_rough", true)
						dsm.set_shader_parameter("rough_lift", 0.06)
					mat_cache["gills_sinter"] = dsm
				mmi.material_override = mat_cache["gills_sinter"]
				stats["items_dressed"] = int(stats["items_dressed"]) + 1
				continue

		var orig_sm := mmi.material_override as ShaderMaterial
		if orig_sm == null or (orig_sm.shader != KratorBiome.BARK and orig_sm.shader != KratorBiome.FOLIAGE):
			continue

		# 1. Prune elevated 4-point red-cross `star` sparkle stickers on lotus-trumpet rims while keeping ground wildflowers
		if iname == "star":
			_prune_elevated_rim_stars(mmi, sampler)
			if not mmi.visible:
				continue

		# 2. Replace flat crossed-quad `lotus` (and tree-elevated `bloom`) stickers with 3D 2-whorl upward-cupped lotus bowls!
		var is_tree_bloom := (iname == "lotus") or (iname == "bloom" and _mean_item_agl(mmi, sampler) > 2.2)
		if is_tree_bloom:
			mmi.multimesh.mesh = _lotus_cup_mesh
			if not mat_cache.has("lotus_3d_cup"):
				var lsm := orig_sm.duplicate() as ShaderMaterial
				lsm.shader = KratorBiome.FOLIAGE
				lsm.set_shader_parameter("srgb_vcol", false)
				lsm.set_shader_parameter("use_an", false)
				lsm.set_shader_parameter("dream_k", dream_k)
				lsm.set_shader_parameter("alpha_test", 0.34)
				lsm.set_shader_parameter("back_light", 0.74)
				lsm.set_shader_parameter("petal_irid", Vector4(1.04, 0.48, 0.78, 0.54))
				lsm.set_shader_parameter("flip_v", false)
				lsm.set_shader_parameter("uv_offset", Vector2.ZERO)
				lsm.set_shader_parameter("uv_repeat", Vector2.ONE)
				var ltex := _tex(xa_tex + "lotus.albedo.webp", "albedo")
				if ltex != null:
					lsm.set_shader_parameter("albedo_tex", ltex)
					lsm.set_shader_parameter("has_tex", true)
				mat_cache["lotus_3d_cup"] = lsm
			mmi.material_override = mat_cache["lotus_3d_cup"]
			stats["items_dressed"] = int(stats["items_dressed"]) + 1
			continue

		# 3. Replace 15-vertex low-poly `ball` topiary & dress `cushion` with smooth 3D organic domes + 1K `foliage.tea.clipped` PBR
		if iname in ["ball", "cushion"]:
			if iname == "ball":
				mmi.multimesh.mesh = _topiary_dome_mesh
			elif mmi.multimesh.mesh is ArrayMesh:
				var cid := mmi.multimesh.mesh.get_instance_id()
				if not soft_cache.has(cid):
					soft_cache[cid] = _soften_array_mesh(mmi.multimesh.mesh as ArrayMesh, 0.45)
				mmi.multimesh.mesh = soft_cache[cid]
			var tkey := "topiary_pbr_" + iname
			if not mat_cache.has(tkey):
				var tsm := orig_sm.duplicate() as ShaderMaterial
				tsm.shader = KratorBiome.BARK
				tsm.set_shader_parameter("srgb_vcol", false)
				tsm.set_shader_parameter("dream_k", dream_k)
				_bind_bark_pbr(tsm, "cushion", xa_tex, lib_dir)
				tsm.set_shader_parameter("uv_repeat", Vector2(3.5, 3.5) if iname == "ball" else Vector2(4.5, 4.5))
				mat_cache[tkey] = tsm
			mmi.material_override = mat_cache[tkey]
			stats["items_dressed"] = int(stats["items_dressed"]) + 1
			continue

		# 4. De-grid & 3D dome-camber `broad` broadleaf clumps onto 1K `card.shelfoak` single cells
		if iname == "broad" and mmi.multimesh.mesh is ArrayMesh:
			var bid_m := mmi.multimesh.mesh.get_instance_id()
			if not broad_cache.has(bid_m):
				broad_cache[bid_m] = _build_cambered_broad_clump(mmi.multimesh.mesh as ArrayMesh)
			mmi.multimesh.mesh = broad_cache[bid_m]
			var bm_key := "broad_1k_%d" % orig_sm.get_instance_id()
			if not mat_cache.has(bm_key):
				var bsm := orig_sm.duplicate() as ShaderMaterial
				bsm.set_shader_parameter("srgb_vcol", false)
				bsm.set_shader_parameter("dream_k", dream_k)
				bsm.set_shader_parameter("flip_v", false)
				bsm.set_shader_parameter("uv_offset", Vector2.ZERO)
				bsm.set_shader_parameter("uv_repeat", Vector2.ONE)
				bsm.set_shader_parameter("alpha_test", 0.34)
				bsm.set_shader_parameter("desat_gain", 2.75)
				bsm.set_shader_parameter("crown_b", Vector4(-0.45, 0.45, 0.72, 0.28))
				var stex := _tex(lib_dir + "card.shelfoak/albedo.png", "albedo")
				if stex != null:
					bsm.set_shader_parameter("albedo_tex", stex)
					bsm.set_shader_parameter("has_tex", true)
				mat_cache[bm_key] = bsm
			mmi.material_override = mat_cache[bm_key]
			stats["items_dressed"] = int(stats["items_dressed"]) + 1
			continue

		# 5. Stretch multi-segment hanging ribbons (`raceme`, `catkin`, `beard`, `willow`, `strand`, `strand1`) continuously 0 -> 1
		if iname in ["raceme", "catkin", "beard", "willow", "strand", "strand1"] and mmi.multimesh.mesh is ArrayMesh:
			var rid_m := "%d|%s" % [mmi.multimesh.mesh.get_instance_id(), iname]
			if not ribbon_cache.has(rid_m):
				ribbon_cache[rid_m] = _stretch_unit_ribbon(mmi.multimesh.mesh as ArrayMesh)
			mmi.multimesh.mesh = ribbon_cache[rid_m]
			var rkey := "ribbon_1k_%s_%d" % [iname, orig_sm.get_instance_id()]
			if not mat_cache.has(rkey):
				var rsm := orig_sm.duplicate() as ShaderMaterial
				rsm.set_shader_parameter("srgb_vcol", false)
				rsm.set_shader_parameter("dream_k", dream_k)
				rsm.set_shader_parameter("flip_v", false)
				var rfile := "hang.albedo.webp"
				var rcell := HANG_CELL
				var is_fl := false
				if iname in ["raceme", "catkin"]:
					rfile = "raceme.albedo.webp"
					rcell = RACEME_CELL
					is_fl = true
				elif iname == "beard":
					rfile = "beard.albedo.webp"
					rcell = BEARD_CELL
				elif iname == "willow":
					rfile = "willow.albedo.webp"
					rcell = WILLOW_CELL
				var rtex := _tex(xa_tex + rfile, "albedo")
				if rtex != null:
					rsm.set_shader_parameter("albedo_tex", rtex)
					rsm.set_shader_parameter("has_tex", true)
					rsm.set_shader_parameter("uv_offset", rcell.position)
					rsm.set_shader_parameter("uv_repeat", rcell.size)
				if is_fl:
					rsm.set_shader_parameter("back_light", 0.68)
					rsm.set_shader_parameter("petal_irid", Vector4(0.96, 0.84, 1.02, 0.46))
				mat_cache[rkey] = rsm
			mmi.material_override = mat_cache[rkey]
			stats["items_dressed"] = int(stats["items_dressed"]) + 1
			continue

		# 6. Boulders, tree-fern trunks, flowers & remaining foliage/bark items: linear vertex colours + PBR + dream sheen
		if iname in ["boulder", "trunk", "trunkw", "rod"] and mmi.multimesh.mesh is ArrayMesh:
			var sid_m := mmi.multimesh.mesh.get_instance_id()
			if not soft_cache.has(sid_m):
				soft_cache[sid_m] = _soften_array_mesh(mmi.multimesh.mesh as ArrayMesh, 0.36)
			mmi.multimesh.mesh = soft_cache[sid_m]

		var bslot_i := _bark_slot_for_name(iname)
		var is_petal_i := iname in ["blossom", "orchid", "anemone", "bloom", "pitayafruit", "baneberry"]
		var gkey_i := "%d|%s|%d" % [orig_sm.get_instance_id(), bslot_i, 1 if is_petal_i else 0]
		if not mat_cache.has(gkey_i):
			var gsm_i := orig_sm.duplicate() as ShaderMaterial
			gsm_i.set_shader_parameter("srgb_vcol", false)
			gsm_i.set_shader_parameter("dream_k", dream_k)
			if bslot_i != "":
				_bind_bark_pbr(gsm_i, bslot_i, xa_tex, lib_dir)
			elif is_petal_i and gsm_i.shader == KratorBiome.FOLIAGE:
				gsm_i.set_shader_parameter("back_light", 0.68)
				gsm_i.set_shader_parameter("petal_irid", Vector4(0.98, 0.84, 0.98, 0.45))
			mat_cache[gkey_i] = gsm_i
		mmi.material_override = mat_cache[gkey_i]
		stats["items_dressed"] = int(stats["items_dressed"]) + 1


# ==============================================================================
# 3. MULTI-STAGE ORIENTALIST, PSYCHEDELIC & EXTREME-CLIMATE FLORA PER STATION
# ==============================================================================

func _append_station_plant(proto_xf: Dictionary, pkey: String, wx: float, gh: float, wz: float,
		snrm: Vector3, tilt_k: float, yaw: float, sc_xz: float, sc_y: float, sink: float) -> void:
	if pkey == "" or not _ori_protos.has(pkey):
		return
	var up := Vector3(snrm.x * tilt_k, 1.0, snrm.z * tilt_k).normalized()
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var right := up.cross(fwd)
	right = right.normalized() if right.length_squared() > 1e-6 else Vector3.RIGHT
	fwd = right.cross(up).normalized()
	var xf := Transform3D(Basis(right * sc_xz, up * sc_y, fwd * sc_xz), Vector3(wx, gh - sink, wz))
	if not proto_xf.has(pkey):
		proto_xf[pkey] = []
	(proto_xf[pkey] as Array).append(xf)


func _populate_oriental_flora(station_id: String, sampler: RefCounted, stats: Dictionary) -> void:
	_ori_root.visible = true
	var bx: Vector4 = sampler.get("core_box")
	var ctr := Vector2(0.5 * (bx.x + bx.z), 0.5 * (bx.y + bx.w))
	var existing: PackedVector3Array = sampler.get("existing_crowns")
	var stg_tally := {"seedling": 0, "sapling": 0, "juvenile": 0, "mature": 0, "veteran": 0}

	var tree_pool: Array = []
	var ug_pool: Array = []
	var tree_step := 24.0
	var tree_prob := 0.0
	var ug_step := 10.0
	var ug_prob := 0.0
	var sc_range := Vector2(0.88, 1.16)
	var max_tree_y := 99999.0
	var max_tree_sl := 0.30
	var rad := 350.0
	var urad := 285.0
	var is_climax := false

	match station_id:
		"steppe":
			tree_pool = ["silkparasol", "silkparasol", "peacockfan", "chrysanthemum", "pagodabell"]
			ug_pool = ["xa_rainbowfern", "xa_jewelbells", "xa_chalicebloom"]
			tree_step = 23.0; tree_prob = 0.48
			ug_step = 9.2; ug_prob = 0.54
			max_tree_sl = 0.36
		"floor":
			# Hypertropic 1.9 atm Rift floor (-1,362 m): giant Vale/Orientalist elders + salinechalice & xa_saltcoral in salt-creek flats!
			tree_pool = ["royalmusa", "royalmusa", "silkparasol", "peacockfan", "pagodabell", "chrysanthemum"]
			ug_pool = ["xa_rainbowfern", "xa_chalicebloom", "xa_chalicebloom", "xa_jewelbells"]
			tree_step = 21.5; tree_prob = 0.54
			ug_step = 8.4; ug_prob = 0.64
			sc_range = Vector2(1.08, 1.36)
			is_climax = true
		"cloud":
			tree_pool = ["silkparasol", "pagodabell", "pagodabell", "peacockfan"]
			ug_pool = ["xa_rainbowfern", "xa_rainbowfern", "xa_jewelbells"]
			tree_step = 24.0; tree_prob = 0.46
			ug_step = 8.8; ug_prob = 0.58
			max_tree_sl = 0.38
			is_climax = true
		"descent":
			tree_pool = ["royalmusa", "silkparasol", "chrysanthemum", "pagodabell", "peacockfan"]
			ug_pool = ["xa_chalicebloom", "xa_rainbowfern", "xa_jewelbells"]
			tree_step = 24.0; tree_prob = 0.46
			ug_step = 9.2; ug_prob = 0.56
			max_tree_sl = 0.36
		"ranges":
			# Full subalpine -> ET alpine -> EF glacier forefield transect (5,500..6,220 m out to 620 m across the 54% mean-grade mountain face!):
			# windbonsai krummholz on treeline spurs + frostlantern glasshouse pagodas & xa_frostcushion across the upper alpine scree!
			tree_pool = ["frostlantern", "windbonsai", "chrysanthemum", "pagodabell"]
			ug_pool = ["xa_frostcushion", "xa_frostcushion", "xa_jewelbells", "xa_chalicebloom"]
			tree_step = 18.0; tree_prob = 0.64; max_tree_y = 6220.0; max_tree_sl = 0.74
			ug_step = 9.5; ug_prob = 0.62
			rad = 620.0; urad = 480.0
			sc_range = Vector2(0.88, 1.24)
		"gills", "alph-head":
			# High-alpine wind-scoured karst White Gills (4,500..5,680 m): stunted windbonsai & frostlantern + brucite frost-cushions!
			tree_pool = ["frostlantern", "windbonsai"]
			ug_pool = ["xa_frostcushion", "xa_frostcushion", "xa_chalicebloom", "xa_jewelbells"]
			tree_step = 21.5; tree_prob = 0.46; max_tree_sl = 0.64
			ug_step = 10.2; ug_prob = 0.54
			rad = 380.0; urad = 320.0
			sc_range = Vector2(0.76, 1.08)

	var proto_xf: Dictionary = {} # pkey -> Array[Transform3D]

	# A. All 5 Architectural Growth Stages (`seedling` -> `sapling` -> `juvenile` -> `mature` -> `veteran`) + Dispersal Halos
	if not tree_pool.is_empty() and tree_prob > 0.0:
		var i0 := int(floor((ctr.x - rad) / tree_step))
		var i1 := int(ceil((ctr.x + rad) / tree_step))
		var j0 := int(floor((ctr.y - rad) / tree_step))
		var j1 := int(ceil((ctr.y + rad) / tree_step))
		for j: int in range(j0, j1 + 1):
			for i: int in range(i0, i1 + 1):
				var wx := (float(i) + (SamplerScript.hash01(i, j, 7103) - 0.5) * 0.84) * tree_step
				var wz := (float(j) + (SamplerScript.hash01(i, j, 7151) - 0.5) * 0.84) * tree_step
				var d_ctr := Vector2(wx - ctr.x, wz - ctr.y).length()
				if d_ctr > rad:
					continue
				var gh := float(sampler.call("terrain_h", wx, wz))
				if gh > max_tree_y:
					continue
				var wh := float(sampler.call("water_h", wx, wz))
				if wh > gh - 0.22:
					continue
				var sl := float(sampler.call("slope", wx, wz))
				if sl > max_tree_sl:
					continue
				var grove_n := SamplerScript.vnoise2(wx * 0.022, wz * 0.022, 7207)
				var slope_fade := 1.0 - smoothstep(max_tree_sl * 0.62, max_tree_sl, sl)
				if SamplerScript.hash01(i, j, 7243) > tree_prob * (0.48 + 0.82 * grove_n) * slope_fade:
					continue
				var blocked := false
				for k: int in existing.size():
					var ec := existing[k]
					var dx := wx - ec.x
					var dz := wz - ec.y
					if dx * dx + dz * dz < 16.0:
						blocked = true
						break
				if blocked:
					continue

				# Micro-climate & elevation belt species selection (routes extreme niches cleanly!)
				var u_sp := SamplerScript.hash01(i, j, 7297)
				var sp_name := str(tree_pool[int(floor(u_sp * float(tree_pool.size()))) % tree_pool.size()])
				if station_id == "ranges":
					if gh > 5850.0:
						sp_name = "frostlantern" if u_sp < 0.82 else "windbonsai"
					elif gh > 5675.0 or sl > 0.27:
						sp_name = "windbonsai" if u_sp < 0.56 else "frostlantern"
					else:
						sp_name = "windbonsai" if u_sp < 0.34 else ("frostlantern" if u_sp < 0.56 else ("chrysanthemum" if u_sp < 0.80 else "pagodabell"))
				elif station_id == "gills":
					sp_name = "windbonsai" if (sl > 0.24 or u_sp < 0.48) else "frostlantern"
				elif station_id == "floor":
					# Low saline flats & dry salt-creek channels (`gh < 64.8 m` or shore margin) grow hypertropic `salinechalice`!
					var moist_f := float(sampler.call("shore_moisture", wx, wz))
					if gh < 64.8 or moist_f > 0.22:
						if u_sp < 0.68:
							sp_name = "salinechalice"
				elif station_id == "descent":
					# Dry upper/outer rain-shadow limestone benches grow `salinechalice`
					var moist_d := float(sampler.call("shore_moisture", wx, wz))
					if moist_d < 0.08 and grove_n < 0.48 and u_sp < 0.42:
						sp_name = "salinechalice"
				elif station_id == "cloud":
					if (gh > 2105.0 or sl > 0.25) and u_sp < 0.48:
						sp_name = "windbonsai"
				elif station_id == "steppe":
					if sl > 0.23:
						sp_name = "windbonsai" if u_sp < 0.55 else "salinechalice"
					elif grove_n < 0.36 and u_sp < 0.30:
						sp_name = "salinechalice"

				# Ecological growth-stage selection across all 5 stages (`seedling`, `sapling`, `juvenile`, `mature`, `veteran`)
				var r_stg := SamplerScript.hash01(i, j, 7313)
				var stg_name := "mature"
				if is_climax:
					var c_cov := float(sampler.call("canopy_cover", wx, wz))
					if c_cov < 0.42 and r_stg < 0.14:
						stg_name = "seedling" if r_stg < 0.06 else "sapling"
					elif r_stg < 0.30:
						stg_name = "juvenile"
					elif r_stg < 0.72:
						stg_name = "mature"
					else:
						stg_name = "veteran"
				else:
					if r_stg < 0.12:
						stg_name = "seedling"
					elif r_stg < 0.28:
						stg_name = "sapling"
					elif r_stg < 0.48:
						stg_name = "juvenile"
					elif r_stg < 0.80:
						stg_name = "mature"
					else:
						stg_name = "veteran"

				var pkey := XaOrientalFlora.pick_stage_key(_ori_by_species, sp_name, stg_name, d_ctr <= 300.0, SamplerScript.hash01(i, j, 7331))
				var sc := lerpf(sc_range.x, sc_range.y, SamplerScript.hash01(i, j, 7369))
				var yaw := SamplerScript.hash01(i, j, 7411) * TAU
				var snrm: Vector3 = sampler.call("terrain_normal", wx, wz, 2.0)
				var tilt_k := 0.28 if sp_name in ["frostlantern", "windbonsai"] else 0.16
				var sink := 0.03 if stg_name == "seedling" else (0.05 if stg_name == "sapling" else 0.09)
				_append_station_plant(proto_xf, pkey, wx, gh, wz, snrm, tilt_k, yaw,
					sc * (1.06 if stg_name == "veteran" else 1.0), sc, sink)
				stats["oriental_trees"] = int(stats["oriental_trees"]) + 1
				stg_tally[stg_name] = int(stg_tally[stg_name]) + 1

				# Conspecific seed-parent dispersal halo: mature & veteran parents disperse 1-2 seedlings/saplings nearby!
				if stg_name in ["mature", "veteran"] and d_ctr <= 320.0:
					var n_kids := (2 if (stg_name == "veteran" and SamplerScript.hash01(i, j, 7433) < 0.55) else 1) if not is_climax else (1 if SamplerScript.hash01(i, j, 7433) < 0.50 else 0)
					for ki in n_kids:
						var kaz := SamplerScript.hash01(i * 3 + ki, j * 5 + 1, 7451) * TAU
						var kdist := lerpf(2.6, 6.8, SamplerScript.hash01(i * 3 + ki, j * 5 + 2, 7477))
						var kx := wx + cos(kaz) * kdist
						var kz := wz + sin(kaz) * kdist
						var kgh := float(sampler.call("terrain_h", kx, kz))
						var kwh := float(sampler.call("water_h", kx, kz))
						var ksl := float(sampler.call("slope", kx, kz))
						if kwh > kgh - 0.14 or ksl > max_tree_sl + 0.06 or kgh > max_tree_y + 25.0:
							continue
						var k_stg := "seedling" if SamplerScript.hash01(i + ki, j, 7489) < 0.58 else "sapling"
						var k_pkey := XaOrientalFlora.pick_stage_key(_ori_by_species, sp_name, k_stg, true, SamplerScript.hash01(i, j + ki, 7499))
						var k_sc := sc * lerpf(0.85, 1.12, SamplerScript.hash01(i + ki * 7, j, 7501))
						var k_nrm: Vector3 = sampler.call("terrain_normal", kx, kz, 1.5)
						_append_station_plant(proto_xf, k_pkey, kx, kgh, kz, k_nrm, tilt_k + 0.08,
							SamplerScript.hash01(i, j + ki * 11, 7517) * TAU, k_sc, k_sc, 0.03 if k_stg == "seedling" else 0.05)
						stats["oriental_trees"] = int(stats["oriental_trees"]) + 1
						stg_tally[k_stg] = int(stg_tally[k_stg]) + 1

	# B. Floor & Extreme-Niche Ground Clusters (`xa_rainbowfern`, `xa_jewelbells`, `xa_chalicebloom`, `xa_frostcushion`, `xa_saltcoral`)
	if not ug_pool.is_empty() and ug_prob > 0.0:
		var ui0 := int(floor((ctr.x - urad) / ug_step))
		var ui1 := int(ceil((ctr.x + urad) / ug_step))
		var uj0 := int(floor((ctr.y - urad) / ug_step))
		var uj1 := int(ceil((ctr.y + urad) / ug_step))
		var max_ug_sl := 0.74 if station_id == "ranges" else (0.64 if station_id == "gills" else 0.38)
		for j: int in range(uj0, uj1 + 1):
			for i: int in range(ui0, ui1 + 1):
				var wx := (float(i) + (SamplerScript.hash01(i, j, 7507) - 0.5) * 0.88) * ug_step
				var wz := (float(j) + (SamplerScript.hash01(i, j, 7549) - 0.5) * 0.88) * ug_step
				if Vector2(wx - ctr.x, wz - ctr.y).length() > urad:
					continue
				var gh := float(sampler.call("terrain_h", wx, wz))
				if station_id == "ranges" and gh > 6240.0:
					continue
				var wh := float(sampler.call("water_h", wx, wz))
				if wh > gh - 0.08:
					continue
				var sl := float(sampler.call("slope", wx, wz))
				if sl > max_ug_sl:
					continue
				var patch_n := SamplerScript.vnoise2(wx * 0.042, wz * 0.042, 7591)
				if SamplerScript.hash01(i, j, 7639) > ug_prob * smoothstep(0.24, 0.80, patch_n) * (1.0 - smoothstep(max_ug_sl * 0.65, max_ug_sl, sl)):
					continue
				var u_usp := SamplerScript.hash01(i, j, 7681)
				var usp_name := str(ug_pool[int(floor(u_usp * float(ug_pool.size()))) % ug_pool.size()])
				if station_id == "ranges" and (gh > 5660.0 or sl > 0.26):
					usp_name = "xa_frostcushion" if u_usp < 0.78 else "xa_jewelbells"
				elif station_id == "gills" and sl > 0.22:
					usp_name = "xa_frostcushion"
				elif station_id == "floor" and (gh < 65.2 or float(sampler.call("shore_moisture", wx, wz)) > 0.20):
					if u_usp < 0.70:
						usp_name = "xa_saltcoral"
				elif station_id in ["descent", "steppe"] and float(sampler.call("shore_moisture", wx, wz)) < 0.06 and patch_n < 0.52 and u_usp < 0.35:
					usp_name = "xa_saltcoral"

				var ug_keys: Array = (_ori_by_species.get(usp_name, {}) as Dictionary).get("ug", [])
				if ug_keys.is_empty():
					continue
				var pkey_u := str(ug_keys[0])
				# Young sprout tufts (0.48..0.72), establishing clumps (0.78..1.08), and mature colonies (1.12..1.38)
				var u_cg := SamplerScript.hash01(i, j, 7717)
				var stage_sc := lerpf(0.48, 0.72, u_cg / 0.28) if u_cg < 0.28 else (lerpf(0.78, 1.08, (u_cg - 0.28) / 0.46) if u_cg < 0.74 else lerpf(1.12, 1.38, (u_cg - 0.74) / 0.26))
				var sc_u := stage_sc * (1.12 if station_id == "floor" else 1.0)
				var yaw_u := SamplerScript.hash01(i, j, 7753) * TAU
				var snrm_u: Vector3 = sampler.call("terrain_normal", wx, wz, 1.5)
				var tilt_u := 0.42 if usp_name == "xa_frostcushion" else 0.28
				_append_station_plant(proto_xf, pkey_u, wx, gh, wz, snrm_u, tilt_u, yaw_u, sc_u, sc_u, 0.04)
				stats["oriental_clusters"] = int(stats["oriental_clusters"]) + 1

	stats["stages"] = stg_tally

	# Emit compact MultiMeshInstance3D nodes per prototype part
	for pkey: String in proto_xf.keys():
		var xfs: Array = proto_xf[pkey]
		var cnt := xfs.size()
		if cnt <= 0 or not _ori_protos.has(pkey):
			continue
		var pr: Dictionary = _ori_protos[pkey]
		var is_tree := pkey.begins_with("0|")
		var is_shadow_tree := is_tree and not (pkey.contains("|s0|") or pkey.contains("|s1|"))
		var pi := 0
		for pt_v: Variant in (pr.get("parts", []) as Array):
			var pt: Dictionary = pt_v
			var mesh := pt.get("mesh") as ArrayMesh
			var mat := pt.get("material") as Material
			if mesh == null or mat == null:
				continue
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_colors = false
			mm.use_custom_data = false
			mm.mesh = mesh
			mm.instance_count = cnt
			for idx_i: int in cnt:
				mm.set_instance_transform(idx_i, xfs[idx_i] as Transform3D)
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "%s_p%d" % [pkey.replace("|", "_"), pi]
			mmi.multimesh = mm
			mmi.material_override = mat
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if is_shadow_tree else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mmi.visibility_range_end = (260.0 if not is_shadow_tree else 950.0) if is_tree else 380.0
			_ori_root.add_child(mmi)
			pi += 1


# ==============================================================================
# 4. GEOMETRY HELPERS (3D Lotus Bowl, Dome-Cambered Crowns, Grounded White Gills)
# ==============================================================================

static func _build_unit_lotus_cup() -> ArrayMesh:
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var UV0 := PackedVector2Array()
	var C := PackedColorArray()
	var IDX := PackedInt32Array()
	var whorls := [
		[Vector3(0.0, -0.10, 0.0), 0.62, 0.24, 8, 0.0, Color(1.06, 0.96, 0.86), Color(1.0, 0.92, 0.98)],
		[Vector3(0.0, -0.04, 0.0), 0.44, 0.34, 6, 0.39, Color(1.12, 1.00, 0.82), Color(1.04, 0.94, 1.0)],
	]
	for w_v: Variant in whorls:
		var w: Array = w_v
		var ctr: Vector3 = w[0]
		var rad := float(w[1])
		var lift := float(w[2])
		var ns := int(w[3])
		var ph := float(w[4])
		var c_ctr: Color = w[5]
		var c_rim: Color = w[6]
		var b0 := V.size()
		V.append(ctr)
		N.append(Vector3.UP)
		UV0.append(LOTUS_CELL.position + LOTUS_CELL.size * 0.5)
		C.append(c_ctr)
		for k: int in ns:
			var a := ph + float(k) * TAU / float(ns)
			var ca := cos(a)
			var sa := sin(a)
			var dir := Vector3(ca, 0.0, sa)
			var wave := 0.88 + 0.24 * float(k & 1)
			V.append(ctr + dir * rad + Vector3.UP * (lift * wave))
			N.append((Vector3.UP * 0.80 + dir * 0.36).normalized())
			UV0.append(LOTUS_CELL.position + LOTUS_CELL.size * Vector2(0.5 + 0.49 * ca, 0.5 + 0.49 * sa))
			C.append(c_rim)
		for k: int in ns:
			var kn := (k + 1) % ns
			# Vulkan CW front face seen from +UP (since X.cross(Z) == -UP, (b0, b0+1+k, b0+1+kn) winds CW from +UP)
			IDX.append(b0)
			IDX.append(b0 + 1 + k)
			IDX.append(b0 + 1 + kn)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TEX_UV] = UV0
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = IDX
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return KratorCook.cook_mesh(m)


static func _build_unit_topiary_dome() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := 10
	var segs := 18
	var r_base := 0.86
	for r: int in rings:
		var t0 := float(r) / float(rings)
		var t1 := float(r + 1) / float(rings)
		var phi0 := lerpf(-0.42 * PI, 0.50 * PI, t0)
		var phi1 := lerpf(-0.42 * PI, 0.50 * PI, t1)
		for s: int in segs:
			var a0 := float(s) / float(segs) * TAU
			var a1 := float(s + 1) / float(segs) * TAU
			var pts: Array[Vector3] = []
			var nrms: Array[Vector3] = []
			var uvs: Array[Vector2] = []
			for pair_p: Array in [[phi0, a0], [phi0, a1], [phi1, a0], [phi1, a1]]:
				var ph := float(pair_p[0])
				var az := float(pair_p[1])
				var cp := cos(ph)
				var sp := sin(ph)
				var dir := Vector3(cp * cos(az), sp * 0.92, cp * sin(az))
				var lobe := 1.0 + 0.055 * sin(az * 3.0 + ph * 2.2) + 0.035 * cos(az * 5.0 - ph * 3.0)
				var p := dir * (r_base * lobe)
				pts.append(p)
				nrms.append(dir.normalized())
				uvs.append(Vector2(az / TAU, (ph + 0.5 * PI) / PI))
			var col := Color(0.92 + 0.08 * t0, 0.95 + 0.05 * t0, 0.90 + 0.08 * t0, 1.0)
			for tri_i: Array in [[0, 2, 3], [0, 3, 1]]:
				var ia := int(tri_i[0]); var ib := int(tri_i[1]); var ic := int(tri_i[2])
				if (pts[ic] - pts[ia]).cross(pts[ib] - pts[ia]).dot(nrms[ia]) < 0.0:
					var tmp := ib; ib = ic; ic = tmp
				for k_v: int in [ia, ib, ic]:
					st.set_normal(nrms[k_v])
					st.set_uv(uvs[k_v])
					st.set_color(col)
					st.add_vertex(pts[k_v])
	return KratorCook.cook_mesh(st.commit())


static func _build_cambered_broad_clump(src: ArrayMesh) -> ArrayMesh:
	var arr := src.surface_get_arrays(0)
	if not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array) or not (arr[Mesh.ARRAY_NORMAL] is PackedVector3Array):
		return src
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	if V.size() < 4 or (V.size() % 4) != 0:
		return src
	var n_quads := int(V.size() / 4)
	var out_v := PackedVector3Array()
	var out_n := PackedVector3Array()
	var out_uv := PackedVector2Array()
	var out_idx := PackedInt32Array()

	for q: int in n_quads:
		var b := q * 4
		var p00 := V[b]
		var p10 := V[b + 1]
		var p11 := V[b + 2]
		var p01 := V[b + 3]
		var n_q := (N[b] + N[b + 1] + N[b + 2] + N[b + 3]).normalized()
		if n_q.length_squared() < 1e-6:
			n_q = Vector3.UP
		var rc: Rect2 = SHELFOAK_CELLS[q % SHELFOAK_CELLS.size()]
		var span := 0.5 * (p00.distance_to(p10) + p00.distance_to(p01))
		var camber := span * 0.22
		var base_i := out_v.size()
		# 3x3 dome-cambered sub-grid per quad so intersecting planes become 3D convex leaf pillows!
		for ry: int in 3:
			var ty := float(ry) * 0.5
			var left_p := p00.lerp(p01, ty)
			var right_p := p10.lerp(p11, ty)
			for rx: int in 3:
				var tx := float(rx) * 0.5
				var pos := left_p.lerp(right_p, tx)
				var dx_c := (tx - 0.5) * 2.0
				var dy_c := (ty - 0.5) * 2.0
				var dome := maxf(0.0, 1.0 - 0.55 * (dx_c * dx_c + dy_c * dy_c))
				pos += n_q * (camber * (dome - 0.35))
				var side_u := (p10 - p00).normalized()
				var side_v := (p01 - p00).normalized()
				var n_sub := (n_q + side_u * (dx_c * 0.34) + side_v * (dy_c * 0.34)).normalized()
				out_v.append(pos)
				out_n.append(n_sub)
				out_uv.append(Vector2(rc.position.x + tx * rc.size.x, rc.position.y + (1.0 - ty) * rc.size.y))
		for ry2: int in 2:
			for rx2: int in 2:
				var a := base_i + ry2 * 3 + rx2
				var b2 := a + 1
				var c := a + 3
				var d := c + 1
				if (out_v[d] - out_v[a]).cross(out_v[b2] - out_v[a]).dot(n_q) >= 0.0:
					out_idx.append_array([a, b2, d, a, d, c])
				else:
					out_idx.append_array([a, d, b2, a, c, d])
	var out_arr := []
	out_arr.resize(Mesh.ARRAY_MAX)
	out_arr[Mesh.ARRAY_VERTEX] = out_v
	out_arr[Mesh.ARRAY_NORMAL] = out_n
	out_arr[Mesh.ARRAY_TEX_UV] = out_uv
	out_arr[Mesh.ARRAY_INDEX] = out_idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out_arr)
	return KratorCook.cook_mesh(m)


static func _stretch_unit_ribbon(src: ArrayMesh) -> ArrayMesh:
	var arr := src.surface_get_arrays(0)
	if not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array) or not (arr[Mesh.ARRAY_TEX_UV] is PackedVector2Array):
		return src
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var UV0: PackedVector2Array = (arr[Mesh.ARRAY_TEX_UV] as PackedVector2Array).duplicate()
	var min_y := INF
	var max_y := -INF
	for p: Vector3 in V:
		min_y = minf(min_y, p.y)
		max_y = maxf(max_y, p.y)
	var span_y := max_y - min_y
	if span_y < 0.05:
		return src
	for i: int in V.size():
		# Top attachment (max_y ~ 0.0) -> v = 0.0; hanging tip (min_y ~ -1.0) -> v = 1.0 continuously!
		var t_down := clampf((max_y - V[i].y) / span_y, 0.0, 1.0)
		UV0[i] = Vector2(clampf(UV0[i].x, 0.0, 1.0), t_down)
	var new_arr := arr.duplicate()
	new_arr[Mesh.ARRAY_TEX_UV] = UV0
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, new_arr)
	return out


static func _mean_item_agl(mmi: MultiMeshInstance3D, sampler: RefCounted) -> float:
	var mm := mmi.multimesh
	var n := mm.instance_count
	if n <= 0:
		return 0.0
	var buf := mm.buffer
	var stride := 12 + (4 if mm.use_colors else 0) + (4 if mm.use_custom_data else 0)
	var cnt := mini(n, 24)
	var acc := 0.0
	for i: int in cnt:
		var o := i * stride
		if o + 11 >= buf.size():
			break
		var wx := mmi.position.x + buf[o + 3]
		var wy := mmi.position.y + buf[o + 7]
		var wz := mmi.position.z + buf[o + 11]
		acc += (wy - float(sampler.call("terrain_h", wx, wz)))
	return acc / float(maxi(cnt, 1))


static func _prune_elevated_rim_stars(mmi: MultiMeshInstance3D, sampler: RefCounted) -> void:
	var mm := mmi.multimesh
	var n := mm.instance_count
	if n <= 0:
		return
	var buf := mm.buffer
	var stride := 12 + (4 if mm.use_colors else 0) + (4 if mm.use_custom_data else 0)
	var keep := PackedInt32Array()
	for i: int in n:
		var o := i * stride
		if o + 11 >= buf.size():
			break
		var wx := mmi.position.x + buf[o + 3]
		var wy := mmi.position.y + buf[o + 7]
		var wz := mmi.position.z + buf[o + 11]
		var gh := float(sampler.call("terrain_h", wx, wz))
		if wy <= gh + 2.0:
			keep.append(i)
	if keep.size() == n:
		return
	if keep.is_empty():
		mmi.visible = false
		return
	var out := PackedFloat32Array()
	out.resize(keep.size() * stride)
	for dst_i: int in keep.size():
		var src_o := keep[dst_i] * stride
		var dst_o := dst_i * stride
		for k: int in stride:
			out[dst_o + k] = buf[src_o + k]
	mm.instance_count = keep.size()
	mm.buffer = out


static func _soften_array_mesh(src: ArrayMesh, cos_thr: float) -> ArrayMesh:
	var arr := src.surface_get_arrays(0)
	if not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array) or not (arr[Mesh.ARRAY_NORMAL] is PackedVector3Array):
		return src
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = (arr[Mesh.ARRAY_NORMAL] as PackedVector3Array).duplicate()
	var IDX: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if (arr[Mesh.ARRAY_INDEX] is PackedInt32Array and not (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).is_empty()) else PackedInt32Array()
	var nv := V.size()
	if nv < 3:
		return src
	# Recompute area-weighted face normals first so flat triangles carry clean geometric normals
	var face_n := PackedVector3Array()
	face_n.resize(nv)
	if not IDX.is_empty():
		var nt := int(IDX.size() / 3)
		for t: int in nt:
			var i0 := IDX[t * 3]; var i1 := IDX[t * 3 + 1]; var i2 := IDX[t * 3 + 2]
			var fn := (V[i2] - V[i0]).cross(V[i1] - V[i0])
			if fn.dot(N[i0] + N[i1] + N[i2]) < 0.0:
				fn = -fn
			face_n[i0] += fn; face_n[i1] += fn; face_n[i2] += fn
	else:
		var nt2 := int(nv / 3)
		for t2: int in nt2:
			var b := t2 * 3
			var fn2 := (V[b + 2] - V[b]).cross(V[b + 1] - V[b])
			if fn2.dot(N[b] + N[b + 1] + N[b + 2]) < 0.0:
				fn2 = -fn2
			face_n[b] = fn2; face_n[b + 1] = fn2; face_n[b + 2] = fn2
	for i: int in nv:
		if face_n[i].length_squared() > 1e-12:
			N[i] = face_n[i].normalized()

	# Spatial weld within cos_thr
	var buckets := {}
	for i: int in nv:
		var p := V[i]
		var k := Vector3i(roundi(p.x * 200.0), roundi(p.y * 200.0), roundi(p.z * 200.0))
		var grp0: PackedInt32Array = buckets.get(k, PackedInt32Array())
		grp0.append(i)
		buckets[k] = grp0
	var N_out := N.duplicate()
	for k_v: Variant in buckets.keys():
		var grp: PackedInt32Array = buckets[k_v]
		if grp.size() < 2:
			continue
		for ii: int in grp.size():
			var idx_a := grp[ii]
			var na := N[idx_a]
			var acc := Vector3.ZERO
			for jj: int in grp.size():
				var nb := N[grp[jj]]
				if na.dot(nb) >= cos_thr:
					acc += nb
			if acc.length_squared() > 1e-10:
				N_out[idx_a] = acc.normalized()
	var new_arr := arr.duplicate()
	new_arr[Mesh.ARRAY_NORMAL] = N_out
	new_arr[Mesh.ARRAY_TANGENT] = null
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, new_arr)
	return out


## a packed array is a value: read the cell, append, store it back
static func _adj_link(adj: Array, a: int, b: int) -> void:
	var na: PackedInt32Array = adj[a]
	na.append(b)
	adj[a] = na
	var nb: PackedInt32Array = adj[b]
	nb.append(a)
	adj[b] = nb


static func _smooth_trumpet_bucket_mesh(src: ArrayMesh) -> ArrayMesh:
	var softened := _soften_array_mesh(src, 0.25)
	var arr := softened.surface_get_arrays(0)
	if not (arr[Mesh.ARRAY_COLOR] is PackedColorArray) or not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array):
		return softened
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var C: PackedColorArray = (arr[Mesh.ARRAY_COLOR] as PackedColorArray).duplicate()
	var IDX: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if (arr[Mesh.ARRAY_INDEX] is PackedInt32Array and not (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).is_empty()) else PackedInt32Array()
	if C.size() != V.size():
		return softened
	# Map coincident vertices to one spatial ID, then run 2 passes of green-funnel neighbour smoothing (eliminates 14-rib spoke beating)
	var pid := PackedInt32Array()
	pid.resize(V.size())
	var pmap := {}
	var np := 0
	for i: int in V.size():
		var p := V[i]
		var k := Vector3i(roundi(p.x * 100.0), roundi(p.y * 100.0), roundi(p.z * 100.0))
		if pmap.has(k):
			pid[i] = int(pmap[k])
		else:
			pmap[k] = np
			pid[i] = np
			np += 1
	var p_col := PackedColorArray()
	p_col.resize(np)
	var p_green := PackedByteArray()
	p_green.resize(np)
	for i: int in V.size():
		var id := pid[i]
		p_col[id] = C[i]
		if C[i].g > C[i].r * 0.92 and C[i].g > C[i].b * 1.05:
			p_green[id] = 1
	var adj: Array = []
	adj.resize(np)
	for id2: int in np:
		adj[id2] = PackedInt32Array()
	var nt := int(IDX.size() / 3) if not IDX.is_empty() else int(V.size() / 3)
	for t: int in nt:
		var a := pid[IDX[t * 3]] if not IDX.is_empty() else pid[t * 3]
		var b := pid[IDX[t * 3 + 1]] if not IDX.is_empty() else pid[t * 3 + 1]
		var c := pid[IDX[t * 3 + 2]] if not IDX.is_empty() else pid[t * 3 + 2]
		if p_green[a] == 1 and p_green[b] == 1 and a != b:
			_adj_link(adj, a, b)
		if p_green[b] == 1 and p_green[c] == 1 and b != c:
			_adj_link(adj, b, c)
		if p_green[c] == 1 and p_green[a] == 1 and c != a:
			_adj_link(adj, c, a)
	for _pass_i: int in 2:
		var nxt := p_col.duplicate()
		for id3: int in np:
			if p_green[id3] == 0:
				continue
			var nbs: PackedInt32Array = adj[id3]
			if nbs.is_empty():
				continue
			var acc := p_col[id3] * 2.0
			var wsum := 2.0
			for nb: int in nbs:
				acc += p_col[nb]
				wsum += 1.0
			nxt[id3] = acc / wsum
		p_col = nxt
	for i: int in V.size():
		if p_green[pid[i]] == 1:
			C[i] = p_col[pid[i]]
	var new_arr := arr.duplicate()
	new_arr[Mesh.ARRAY_COLOR] = C
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, new_arr)
	return out


## Grounds every White Gills pipe component (`host/host_solid_*`) deep into the steep karst slope so zero pipes float,
## smooths 12-sided cylindrical facets while keeping crisp mouth lips, and writes daily lamina couplet UVs.
static func _ground_and_uv_gills_pipes(src: ArrayMesh, node_pos: Vector3, sampler: RefCounted, stats: Dictionary) -> ArrayMesh:
	var arr := src.surface_get_arrays(0)
	if not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array) or not (arr[Mesh.ARRAY_NORMAL] is PackedVector3Array):
		return src
	var V: PackedVector3Array = (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()
	var IDX: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if (arr[Mesh.ARRAY_INDEX] is PackedInt32Array and not (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).is_empty()) else PackedInt32Array()
	var nv := V.size()
	if nv < 3:
		return src

	# Union-find connected pipe components (welding 0.25 m seam vertices)
	var parent := PackedInt32Array()
	parent.resize(nv)
	for i: int in nv:
		parent[i] = i
	var wmap := {}
	for i: int in nv:
		var wp := node_pos + V[i]
		var qk := Vector3i(int(floor(wp.x * 4.0)), int(floor(wp.y * 4.0)), int(floor(wp.z * 4.0)))
		if wmap.has(qk):
			var ra := _uf_find(parent, i)
			var rb := _uf_find(parent, int(wmap[qk]))
			if ra != rb:
				parent[ra] = rb
		else:
			wmap[qk] = i
	if not IDX.is_empty():
		for t: int in int(IDX.size() / 3):
			var a0 := _uf_find(parent, IDX[t * 3])
			var a1 := _uf_find(parent, IDX[t * 3 + 1])
			var a2 := _uf_find(parent, IDX[t * 3 + 2])
			if a0 != a1: parent[a1] = a0
			if a0 != a2: parent[a2] = a0
	else:
		for t2: int in int(nv / 3):
			var a0 := _uf_find(parent, t2 * 3)
			var a1 := _uf_find(parent, t2 * 3 + 1)
			var a2 := _uf_find(parent, t2 * 3 + 2)
			if a0 != a1: parent[a1] = a0
			if a0 != a2: parent[a2] = a0

	var comp_min_y := {}
	var comp_max_y := {}
	for i: int in nv:
		var r := _uf_find(parent, i)
		parent[i] = r
		var wy := node_pos.y + V[i].y
		if not comp_min_y.has(r) or wy < float(comp_min_y[r]):
			comp_min_y[r] = wy
		if not comp_max_y.has(r) or wy > float(comp_max_y[r]):
			comp_max_y[r] = wy

	var grounded_comps := {}
	var UV0 := PackedVector2Array()
	UV0.resize(nv)
	for i: int in nv:
		var r := parent[i]
		var wp := node_pos + V[i]
		var min_y := float(comp_min_y[r])
		var span_h := float(comp_max_y[r]) - min_y
		# Pull the bottom foot ring of every upright pipe below the local slope so downhill sides on 45 deg cliffs never float!
		if span_h > 2.0 and wp.y <= min_y + 1.45:
			var gh := float(sampler.call("terrain_h", wp.x, wp.z))
			var t_foot := 1.0 - clampf((wp.y - min_y) / 1.45, 0.0, 1.0)
			var target_y := minf(wp.y, gh - 2.2)
			if target_y < wp.y - 0.02:
				wp.y = lerpf(wp.y, target_y, t_foot)
				V[i].y = wp.y - node_pos.y
				grounded_comps[r] = true
		# Canonical daily couplet lamina UVs matching 87-host-gills.js: diagonal across plan, depth along height
		UV0[i] = Vector2((wp.x + wp.z) * 0.47, wp.y * 0.55)

	stats["pipes_grounded"] = int(stats["pipes_grounded"]) + grounded_comps.size()
	var new_arr := arr.duplicate()
	new_arr[Mesh.ARRAY_VERTEX] = V
	new_arr[Mesh.ARRAY_TEX_UV] = UV0
	var tmp := ArrayMesh.new()
	tmp.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, new_arr)
	return _soften_array_mesh(tmp, 0.42)


static func _uf_find(parent: PackedInt32Array, x: int) -> int:
	var r := x
	while parent[r] != r:
		r = parent[r]
	var cur := x
	while cur != r:
		var nxt := parent[cur]
		parent[cur] = r
		cur = nxt
	return r
