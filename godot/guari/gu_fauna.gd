extends RefCounted
## The puna's animals round Guari (biomes/ehighlands/PLAN-PLATEAU.md; kits/guari/PLAN.md: the Guari keep llamas), from the
## fauna pack's own species (data/vehicles/fauna.glb, krator/vehicles_loader.gd: only these prototypes prepared), every one
## placed by core/rand's hashes on the baked ground:
##   THE HERDS       the Guari's llamas and alpacas (`cushion-llama`, `alpaca`) grazing the bofedales near the seat: a herd a
##                   bofedal, 10-24 head in a loose drift along the wet ground
##   THE FLAMINGOS   on the lagunas within 7 km: a flock a laguna, standing together in its shallows (the level a hand over their knees)
##   THE VISCACHAS   among the rocks of the block faces near the seat, in little colonies
##   THE CONDORS     perched on the highest crag within 4 km
##   THE PUMA        one, on a ledge above the nearest herd
## Static meshes (one MultiMesh a species and surface), from Guari's own subset pack (godot/data/guari/fauna): the pack has no rigged camelid or flamingo yet (krator/caravan_spawner.gd's
## FAUNA_SPECS: the nearest rigs are a bactrian camel and a wader of the Gills), so they stand; the rigs are owed.

const KRand := preload("res://tests/rand/krand.gd")
const SPECIES := ["cushion-llama", "alpaca", "flamingo", "plateau-viscacha", "mountain-condor", "thin-air-puma"]
const SEED := 6120

var loader: RefCounted = null
var xfs := {}          # species -> Array[Transform3D]
var flocks: Array = []  # a bird of each flamingo flock (Vector3: the one nearest the flock's middle), for the views
var stats := {"herds": 0, "llamas": 0, "flamingos": 0, "viscachas": 0, "condors": 0, "pumas": 0, "load_ms": 0, "missing": []}


var ready := false
var _parent: Node3D = null
var _task := -1
var _ok := false
var _t0 := 0


## the placement now (the views read it), the pack on a worker thread: its library materials decode their texture sets, the
## load's whole cost (seconds), so the scene does not wait for it; poll() attaches the animals when it is done
func build(scene: Node3D, ground: RefCounted, parent: Node3D) -> void:
	_t0 = Time.get_ticks_msec()
	_parent = parent
	for k in SPECIES:
		xfs[k] = []
	_herds(scene, ground)
	_flamingos(ground)
	_viscachas(scene, ground)
	_condors_and_puma(scene, ground)
	# Guari's own pack of its six (tools/vehicles_pack.py --export-glb fauna --only <the six> --variants 1 --out
	# godot/data/guari/fauna: 2.5 MB against 126), the full pack as the fallback
	loader = KratorVehiclesLoader.new("res://data/guari/fauna" if FileAccess.file_exists("res://data/guari/fauna/fauna.glb") else "res://data/vehicles")
	stats["pack"] = loader.get("data_dir")
	loader.set("bevel", false)   # bodies have no crease to bevel
	for k in SPECIES:
		loader.get("only_protos")["fauna:%s#0" % k] = true
	_task = WorkerThreadPool.add_task(func() -> void: _ok = bool(loader.call("ensure_collection", "fauna")))


## call each frame (and from the tests); true once the animals stand
func poll() -> bool:
	if ready:
		return true
	if _task < 0 or not WorkerThreadPool.is_task_completed(_task):
		return false
	WorkerThreadPool.wait_for_task_completion(_task)
	_task = -1
	_attach()
	return true


## (no blocking wait: the loader's material setup needs the main thread, so waiting on the worker from it deadlocks; poll)


func _attach() -> void:
	ready = true
	if not _ok:
		(stats["missing"] as Array).append("the fauna pack")
		return
	var root := Node3D.new()
	root.name = "Fauna"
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
			# no visibility range: it is measured to the MultiMesh's box centre, and one species' box spans flocks kilometres apart
			# (the flamingos' over every laguna within 7 km), so a range culls a flock in front of the camera
			root.add_child(mmi)
			si += 1
	stats["load_ms"] = Time.get_ticks_msec() - _t0


func _put(k: String, x: float, y: float, z: float, yaw: float, s: float = 1.0) -> void:
	(xfs[k] as Array).append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(s, s, s)), Vector3(x, y, z)))


func _flat(ground: RefCounted, x: float, z: float) -> float:
	var h0: float = ground.call("height_at", x, z)
	return Vector2(float(ground.call("height_at", x + 3.0, z)) - h0, float(ground.call("height_at", x, z + 3.0)) - h0).length() / 3.0


## a herd on each of the three bofedales nearest the seat (the wet, gentle ground the bake marks), drifting along it
func _herds(scene: Node3D, ground: RefCounted) -> void:
	var found: Array = []
	var r := 450.0
	while r < 2350.0 and found.size() < 3:
		var n := int(TAU * r / 50.0)
		for k in range(n):
			var a := TAU * float(k) / float(n)
			var x := cos(a) * r
			var z := sin(a) * r
			if float(ground.call("wet_at", x, z)) > 0.6 and _flat(ground, x, z) < 0.12 and (ground.call("lake_at", x, z) as Dictionary).is_empty():
				var far := true
				for f_v: Variant in found:
					if (f_v as Vector2).distance_to(Vector2(x, z)) < 500.0:
						far = false
				if far:
					found.append(Vector2(x, z))
					break
		r += 70.0
	for hi in range(found.size()):
		var c: Vector2 = found[hi]
		var nh := 10 + int(KRand.unit(KRand.cell(SEED, hi, 1)) * 15.0)
		var drift := KRand.unit(KRand.cell(SEED, hi, 2)) * TAU
		for q in range(nh):
			var h := KRand.cell(SEED + 11, hi, q)
			var along := (KRand.unit(h) - 0.5) * 120.0
			var across := (KRand.unit(KRand.mix32(h + 1)) - 0.5) * 50.0
			var x: float = c.x + cos(drift) * along - sin(drift) * across
			var z: float = c.y + sin(drift) * along + cos(drift) * across
			if not (ground.call("lake_at", x, z) as Dictionary).is_empty() or _flat(ground, x, z) > 0.35:
				continue
			var sp := "alpaca" if KRand.unit(KRand.mix32(h + 2)) < 0.4 else "cushion-llama"
			# grazing heads all ways, most along the drift
			var yaw := drift + (KRand.unit(KRand.mix32(h + 3)) - 0.5) * 2.4
			_put(sp, x, float(ground.call("height_at", x, z)) - 0.04, z, yaw, 0.92 + 0.16 * KRand.unit(KRand.mix32(h + 4)))
			stats["llamas"] = int(stats["llamas"]) + 1
		stats["herds"] = int(stats["herds"]) + 1
	scene.set_meta("herds", found)


## a flock on each laguna within 7 km: in the shallows, where the ground under the water is 0.15-0.55 m down
func _flamingos(ground: RefCounted) -> void:
	var li := 0
	for L_v: Variant in (ground.get("lakes") as Array):
		var L: Dictionary = L_v
		li += 1
		if Vector2(float(L["x"]), float(L["z"])).length() > 7000.0:
			continue
		var lvl := float(L["level"])
		var b: Array = L["box"]
		var want := 18 + int(KRand.unit(KRand.cell(SEED + 21, li, 0)) * 40.0)
		var got := 0
		var fc := Vector3.ZERO
		# the flock's ground: the first shallow the hashes find; the birds stand together round it (within 45 m), as a flock does
		var anchor := Vector2(INF, INF)
		for q in range(400):
			var ha := KRand.cell(SEED + 27, li, q)
			var ax := lerpf(float(b[0]), float(b[2]), KRand.unit(ha))
			var az := lerpf(float(b[1]), float(b[3]), KRand.unit(KRand.mix32(ha + 1)))
			var da := lvl - float(ground.call("height_at", ax, az))
			if da >= 0.15 and da <= 0.55:
				anchor = Vector2(ax, az)
				break
		if anchor.x == INF:
			continue
		for q in range(want * 14):
			if got >= want:
				break
			var h := KRand.cell(SEED + 23, li, q)
			var r := 45.0 * sqrt(KRand.unit(h))
			var ang := KRand.unit(KRand.mix32(h + 1)) * TAU
			var x := anchor.x + cos(ang) * r
			var z := anchor.y + sin(ang) * r
			var d := lvl - float(ground.call("height_at", x, z))
			if d < 0.15 or d > 0.55:
				continue
			_put("flamingo", x, lvl - d, z, KRand.unit(KRand.mix32(h + 2)) * TAU, 0.9 + 0.2 * KRand.unit(KRand.mix32(h + 3)))
			fc += Vector3(x, lvl, z)
			got += 1
		stats["flamingos"] = int(stats["flamingos"]) + got
		if got > 0:
			# the bird nearest the flock's middle (a mean of birds round the shallows lies in open water)
			var mid := fc / float(got)
			var X: Array = xfs["flamingo"]
			var best: Vector3 = (X[X.size() - 1] as Transform3D).origin
			for q in range(X.size() - got, X.size()):
				var o: Vector3 = (X[q] as Transform3D).origin
				if o.distance_to(mid) < best.distance_to(mid):
					best = o
			flocks.append(best)


## viscacha colonies on the rocky faces within 2.2 km: on the steep ground's ledges (a slope of 0.35-0.8)
func _viscachas(_scene: Node3D, ground: RefCounted) -> void:
	for ci in range(10):
		var h0 := KRand.cell(SEED + 31, ci, 0)
		var a := KRand.unit(h0) * TAU
		var r := 500.0 + KRand.unit(KRand.mix32(h0 + 1)) * 1700.0
		var cx := cos(a) * r
		var cz := sin(a) * r
		var sl := _flat(ground, cx, cz)
		if sl < 0.3 or sl > 0.9:
			continue
		for q in range(3 + int(KRand.unit(KRand.mix32(h0 + 2)) * 5.0)):
			var h := KRand.cell(SEED + 33, ci, q)
			var x := cx + (KRand.unit(h) - 0.5) * 30.0
			var z := cz + (KRand.unit(KRand.mix32(h + 1)) - 0.5) * 30.0
			_put("plateau-viscacha", x, float(ground.call("height_at", x, z)) - 0.03, z, KRand.unit(KRand.mix32(h + 2)) * TAU)
			stats["viscachas"] = int(stats["viscachas"]) + 1


## the condors on the highest crag within 4 km, the puma on a ledge above the nearest herd
func _condors_and_puma(scene: Node3D, ground: RefCounted) -> void:
	var top: Vector3 = scene.call("summit_near", 0.0, 0.0, 4000.0)
	for q in range(2):
		var x := top.x + (q - 0.5) * 3.2
		var z := top.z + (q - 0.5) * 1.4
		_put("mountain-condor", x, float(ground.call("height_at", x, z)) - 0.02, z, 2.4 + q * 1.9)
		stats["condors"] = int(stats["condors"]) + 1
	var herds: Array = scene.get_meta("herds", [])
	if herds.is_empty():
		return
	var c: Vector2 = herds[0]
	var best := Vector3(c.x, -1e9, c.y)
	for k in range(36):
		var a := TAU * float(k) / 36.0
		for rr: float in [120.0, 180.0, 240.0]:
			var x: float = c.x + cos(a) * rr
			var z: float = c.y + sin(a) * rr
			var h: float = ground.call("height_at", x, z)
			if h > best.y and _flat(ground, x, z) < 0.25:
				best = Vector3(x, h, z)
	_put("thin-air-puma", best.x, best.y - 0.03, best.z, atan2(c.x - best.x, c.y - best.z))
	stats["pumas"] = 1
