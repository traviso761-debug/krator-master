extends RefCounted
## Hill Talei / Ausari upland fauna round Airuna (settlements/airuna/PLAN.md stage A4; biomes/ehighlands/PLAN-PLATEAU.md §4-5):
## Zero Guari llamas: renders valley transhumance sheep/goat flocks, compact Ausari mountain ponies, rocky ridge cliff-sheep &
## ridge-ibex, and summit crag-eagles via MultiMeshInstance3D from `godot/data/hill_talei/fauna/fauna.glb` (async WorkerThreadPool).

const KRand := preload("res://tests/rand/krand.gd")
const SPECIES := ["horse", "sheep", "goat", "cliff-sheep", "ridge-ibex", "crag-eagle"]
const SEED := 7419

var loader: RefCounted = null
var xfs := {}
var flocks: Array = []
var stats := {
	"flocks": 0, "ponies": 0, "sheep": 0, "goats": 0,
	"ibex": 0, "eagles": 0, "total": 0, "load_ms": 0, "missing": []
}

var ready := false
var _parent: Node3D = null
var _task := -1
var _ok := false
var _t0 := 0


func build(scene: Node3D, ground: RefCounted, parent: Node3D) -> void:
	_t0 = Time.get_ticks_msec()
	_parent = parent
	for k: String in SPECIES:
		xfs[k] = []
	_valley_pastures(scene, ground)
	_ridge_herds(scene, ground)
	_eagles(scene, ground)
	loader = KratorVehiclesLoader.new(
		"res://data/hill_talei/fauna" if FileAccess.file_exists("res://data/hill_talei/fauna/fauna.glb") else "res://data/vehicles"
	)
	stats["pack"] = loader.get("data_dir")
	loader.set("bevel", false)
	for k: String in SPECIES:
		(loader.get("only_protos") as Dictionary)["fauna:%s#0" % k] = true
	_task = WorkerThreadPool.add_task(func() -> void: _ok = bool(loader.call("ensure_collection", "fauna")))


func poll() -> bool:
	if ready:
		return true
	if _task < 0 or not WorkerThreadPool.is_task_completed(_task):
		return false
	WorkerThreadPool.wait_for_task_completion(_task)
	_task = -1
	_attach()
	return true


func _attach() -> void:
	ready = true
	if not _ok:
		(stats["missing"] as Array).append("the hill_talei fauna pack")
		return
	var root := Node3D.new()
	root.name = "HillTaleiFauna"
	_parent.add_child(root)
	for k: String in SPECIES:
		var X: Array = xfs[k]
		if X.is_empty():
			continue
		var P: Dictionary = loader.call("get_proto", "fauna", k, 0)
		if P.is_empty():
			(stats["missing"] as Array).append(k)
			continue
		var si := 0
		for s_v: Variant in (P["surfaces"] as Array):
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = (s_v as Dictionary)["array_mesh"]
			mm.instance_count = X.size()
			for i in range(X.size()):
				mm.set_instance_transform(i, X[i])
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "%s_%d" % [k, si]
			mmi.multimesh = mm
			var mat: Variant = (s_v as Dictionary).get("material")
			if mat is Material:
				mmi.material_override = mat
			root.add_child(mmi)
			si += 1
	stats["load_ms"] = Time.get_ticks_msec() - _t0


func _put(k: String, x: float, y: float, z: float, yaw: float, s: float = 1.0) -> void:
	(xfs[k] as Array).append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(s, s, s)), Vector3(x, y, z)))
	stats["total"] = int(stats["total"]) + 1


func _flat(ground: RefCounted, x: float, z: float) -> float:
	var h0: float = ground.call("height_at", x, z)
	return Vector2(float(ground.call("height_at", x + 3.0, z)) - h0, float(ground.call("height_at", x, z + 3.0)) - h0).length() / 3.0


func _clear_of_keepouts(ground: RefCounted, x: float, z: float) -> bool:
	if Vector2(x, z).length() < 460.0:
		return false
	if not (ground.call("lake_at", x, z) as Dictionary).is_empty():
		return false
	for ko_v: Variant in (ground.get_meta("keep_outs", []) as Array):
		var ko: Array = ko_v as Array
		if ko.size() < 5:
			continue
		var dx := x - float(ko[0])
		var dz := z - float(ko[1])
		var yaw := float(ko[4])
		var u := dx * cos(yaw) - dz * sin(yaw)
		var v := dx * sin(yaw) + dz * cos(yaw)
		if absf(u) <= float(ko[2]) + 4.0 and absf(v) <= float(ko[3]) + 4.0:
			return false
	return true


func _valley_pastures(scene: Node3D, ground: RefCounted) -> void:
	var found: Array = []
	var r := 520.0
	while r < 2450.0 and found.size() < 3:
		var n := int(TAU * r / 65.0)
		for k in range(n):
			var a := TAU * float(k) / float(n) + 0.37 * float(found.size())
			var x := cos(a) * r
			var z := sin(a) * r
			if _clear_of_keepouts(ground, x, z) and _flat(ground, x, z) < 0.16:
				var far := true
				for f_v: Variant in found:
					if (f_v as Vector2).distance_to(Vector2(x, z)) < 480.0:
						far = false
				if far:
					found.append(Vector2(x, z))
					break
		r += 95.0

	for hi in range(found.size()):
		var c: Vector2 = found[hi]
		var drift := KRand.unit(KRand.cell(SEED, hi, 2)) * TAU
		var n_sheep := 12 + int(KRand.unit(KRand.cell(SEED, hi, 3)) * 9.0)
		var n_goat := 4 + int(KRand.unit(KRand.cell(SEED, hi, 4)) * 5.0)
		var n_pony := 2 + int(KRand.unit(KRand.cell(SEED, hi, 5)) * 3.0)
		for q in range(n_sheep + n_goat + n_pony):
			var h := KRand.cell(SEED + 11, hi, q)
			var along := (KRand.unit(h) - 0.5) * 95.0
			var across := (KRand.unit(KRand.mix32(h + 1)) - 0.5) * 48.0
			var x := c.x + cos(drift) * along - sin(drift) * across
			var z := c.y + sin(drift) * along + cos(drift) * across
			if not _clear_of_keepouts(ground, x, z) or _flat(ground, x, z) > 0.30:
				continue
			var yaw := drift + (KRand.unit(KRand.mix32(h + 3)) - 0.5) * 2.4
			var hy := float(ground.call("height_at", x, z)) - 0.03
			if q < n_sheep:
				_put("sheep", x, hy, z, yaw, 0.92 + 0.16 * KRand.unit(KRand.mix32(h + 4)))
				stats["sheep"] = int(stats["sheep"]) + 1
			elif q < n_sheep + n_goat:
				_put("goat", x, hy, z, yaw, 0.90 + 0.16 * KRand.unit(KRand.mix32(h + 4)))
				stats["goats"] = int(stats["goats"]) + 1
			else:
				_put("horse", x, hy, z, yaw, 0.78 + 0.08 * KRand.unit(KRand.mix32(h + 4)))
				stats["ponies"] = int(stats["ponies"]) + 1
		stats["flocks"] = int(stats["flocks"]) + 1
		flocks.append(Vector3(c.x, float(ground.call("height_at", c.x, c.y)), c.y))
	scene.set_meta("ht_flocks", found)


func _ridge_herds(_scene: Node3D, ground: RefCounted) -> void:
	var h0 := float(ground.call("height_at", 0.0, 0.0))
	for ci in range(10):
		var hk := KRand.cell(SEED + 31, ci, 0)
		var a := KRand.unit(hk) * TAU
		var r := 950.0 + KRand.unit(KRand.mix32(hk + 1)) * 2000.0
		var cx := cos(a) * r
		var cz := sin(a) * r
		var y := float(ground.call("height_at", cx, cz))
		var sl := _flat(ground, cx, cz)
		if y < h0 + 95.0 or sl < 0.14 or sl > 0.48:
			continue
		var want := 4 + int(KRand.unit(KRand.mix32(hk + 2)) * 5.0)
		for q in range(want):
			var h := KRand.cell(SEED + 33, ci, q)
			var x := cx + (KRand.unit(h) - 0.5) * 38.0
			var z := cz + (KRand.unit(KRand.mix32(h + 1)) - 0.5) * 38.0
			var sp := "ridge-ibex" if (ci % 2 == 0 or q % 3 == 0) else "cliff-sheep"
			_put(sp, x, float(ground.call("height_at", x, z)) - 0.03, z, KRand.unit(KRand.mix32(h + 2)) * TAU)
			stats["ibex"] = int(stats["ibex"]) + 1


func _eagles(scene: Node3D, ground: RefCounted) -> void:
	var top: Vector3 = scene.call("summit_near", 0.0, 0.0, 4000.0)
	for q in range(3):
		var x := top.x + (float(q) - 1.0) * 3.5
		var z := top.z + (float(q % 2) - 0.5) * 2.2
		_put("crag-eagle", x, float(ground.call("height_at", x, z)) - 0.02, z, 1.8 + float(q) * 1.6)
		stats["eagles"] = int(stats["eagles"]) + 1
