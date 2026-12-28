extends RefCounted
## Reusable Open-World Mount for Both Godshearth Expedition Camps (`godot/xanadu/xa_godshearth_camps_mount.gd`):
##   - `mount_dalab_camp(parent, height_fn, season)` -> mounts *Grōv-Kāmp* (`px [835, 1390]`, `sphere (-238970.0, -81027.3)`)
##   - `mount_devisers_camp(parent, height_fn, season)` -> mounts *Kāmp* (`px [839, 1398]`, `sphere (-238477.9, -80229.9)`)
## Also provides streaming `setup(region, holder)` / `update(cam_global)` / `keep_plants(flora)` so `xanadu_open.gd` can
## stream both camps under `SceneAnchor` on the live Godshearth region ground (`region.height_at`).

const XaDalabCamp := preload("res://xanadu/xa_dalab_camp.gd")
const XaDevisersCamp := preload("res://xanadu/xa_devisers_camp.gd")

const DALAB_PX := Vector2(835.0, 1390.0)
const DALAB_SPHERE := Vector2(-238970.0, -81027.3)
const DEVISERS_PX := Vector2(839.0, 1398.0)
const DEVISERS_SPHERE := Vector2(-238477.9, -80229.9)
const KEEP_BIN := 4.0

var region: RefCounted = null
var holder: Node3D = null
var season: String = "summer"
var mount_r: float = 4800.0
var drop_r: float = 8400.0

var dalab_origin_sc: Vector2 = Vector2.ZERO
var devisers_origin_sc: Vector2 = Vector2.ZERO
var dalab_holder: Node3D = null
var devisers_holder: Node3D = null
var keep_bins: Dictionary = {}
var stats: Dictionary = {"dalab_mounted": 0, "devisers_mounted": 0, "dropped": 0, "keep_bins": 0}


## Direct static entry point to mount *Grōv-Kāmp* (`dalab-camp`, `px [835, 1390]`) under `parent` on `height_fn(x, z)`.
static func mount_dalab_camp(parent: Node3D, height_fn: Callable = Callable(), p_season: String = "summer") -> Node3D:
	if parent == null:
		return null
	XaDalabCamp.warm_materials()
	var builder: RefCounted = XaDalabCamp.new()
	var host := Node3D.new()
	host.name = "MountedDalabCamp"
	parent.add_child(host)
	var st: Dictionary = builder.call("build", host, height_fn, p_season) as Dictionary
	host.set_meta("camp_builder", builder)
	host.set_meta("camp_stats", st)
	host.set_meta("px", DALAB_PX)
	host.set_meta("sphere_origin", DALAB_SPHERE)
	return host


## Direct static entry point to mount *Kāmp* (`devisers-camp`, `px [839, 1398]`) under `parent` on `height_fn(x, z)`.
static func mount_devisers_camp(parent: Node3D, height_fn: Callable = Callable(), p_season: String = "summer") -> Node3D:
	if parent == null:
		return null
	XaDevisersCamp.warm_materials()
	var builder: RefCounted = XaDevisersCamp.new()
	var host := Node3D.new()
	host.name = "MountedDevisersCamp"
	parent.add_child(host)
	var st: Dictionary = builder.call("build", host, height_fn, p_season) as Dictionary
	host.set_meta("camp_builder", builder)
	host.set_meta("camp_stats", st)
	host.set_meta("px", DEVISERS_PX)
	host.set_meta("sphere_origin", DEVISERS_SPHERE)
	return host


func setup(p_region: RefCounted, p_holder: Node3D, p_season: String = "summer") -> bool:
	region = p_region
	holder = p_holder
	season = p_season
	if region == null or holder == null:
		return false
	dalab_origin_sc = region.call("sphere_to_scene", DALAB_SPHERE.x, DALAB_SPHERE.y) as Vector2
	devisers_origin_sc = region.call("sphere_to_scene", DEVISERS_SPHERE.x, DEVISERS_SPHERE.y) as Vector2
	XaDalabCamp.warm_materials()
	XaDevisersCamp.warm_materials()
	_stamp_keep_disc(dalab_origin_sc, 82.0)
	_stamp_keep_disc(devisers_origin_sc, 118.0)
	stats["keep_bins"] = keep_bins.size()
	return true


func _stamp_keep_disc(ctr_sc: Vector2, rad: float) -> void:
	var dx: float = -rad
	while dx <= rad + 0.01:
		var dz: float = -rad
		while dz <= rad + 0.01:
			if dx * dx + dz * dz <= rad * rad:
				var p: Vector2 = ctr_sc + Vector2(dx, dz)
				keep_bins[Vector2i(floori(p.x / KEEP_BIN), floori(p.y / KEEP_BIN))] = true
			dz += KEEP_BIN * 0.5
		dx += KEEP_BIN * 0.5


func keep_plants(flora: Object) -> void:
	if flora == null:
		return
	var tb_v: Variant = flora.get("trail_bins")
	if tb_v is Dictionary:
		(tb_v as Dictionary).merge(keep_bins)


func _dalab_scene_height(lx: float, lz: float) -> float:
	return float(region.call("height_at", dalab_origin_sc.x + lx, dalab_origin_sc.y + lz))


func _devisers_scene_height(lx: float, lz: float) -> float:
	return float(region.call("height_at", devisers_origin_sc.x + lx, devisers_origin_sc.y + lz))


func update(cam_global: Vector3) -> void:
	if region == null or holder == null or not holder.is_inside_tree():
		return
	var hxf: Transform3D = holder.global_transform

	var dalab_y: float = float(region.call("height_at", dalab_origin_sc.x, dalab_origin_sc.y))
	var d_dalab: float = (hxf * Vector3(dalab_origin_sc.x, dalab_y, dalab_origin_sc.y)).distance_to(cam_global)
	if dalab_holder == null and d_dalab < mount_r:
		var anchor_d := Node3D.new()
		anchor_d.name = "GodshearthDalabCampAnchor"
		anchor_d.position = Vector3(dalab_origin_sc.x, 0.0, dalab_origin_sc.y)
		holder.add_child(anchor_d)
		mount_dalab_camp(anchor_d, Callable(self, "_dalab_scene_height"), season)
		dalab_holder = anchor_d
		stats["dalab_mounted"] = int(stats["dalab_mounted"]) + 1
	elif dalab_holder != null and d_dalab > drop_r:
		dalab_holder.queue_free()
		dalab_holder = null
		stats["dropped"] = int(stats["dropped"]) + 1

	var dev_y: float = float(region.call("height_at", devisers_origin_sc.x, devisers_origin_sc.y))
	var d_dev: float = (hxf * Vector3(devisers_origin_sc.x, dev_y, devisers_origin_sc.y)).distance_to(cam_global)
	if devisers_holder == null and d_dev < mount_r:
		var anchor_k := Node3D.new()
		anchor_k.name = "GodshearthDevisersCampAnchor"
		anchor_k.position = Vector3(devisers_origin_sc.x, 0.0, devisers_origin_sc.y)
		holder.add_child(anchor_k)
		mount_devisers_camp(anchor_k, Callable(self, "_devisers_scene_height"), season)
		devisers_holder = anchor_k
		stats["devisers_mounted"] = int(stats["devisers_mounted"]) + 1
	elif devisers_holder != null and d_dev > drop_r:
		devisers_holder.queue_free()
		devisers_holder = null
		stats["dropped"] = int(stats["dropped"]) + 1
