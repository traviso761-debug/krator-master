extends RefCounted
## The puna's animals round Guari (biomes/ehighlands/PLAN-PLATEAU.md; kits/guari/PLAN.md: the Guari keep llamas), from the
## fauna pack's own species (data/vehicles/fauna.glb, krator/vehicles_loader.gd: only these prototypes prepared), every one
## placed by core/rand's hashes on the baked ground, RIGGED and living (krator/fauna_autorig.gd: the pack's meshes skinned
## at run time to the anatomy in guari/gu_fauna_rigs.gd, with idle, walk and a third clip each):
##   THE HERDS       the Guari's llamas and alpacas (`cushion-llama`, `alpaca`) grazing the bofedales near the seat: a herd a
##                   bofedal, 10-24 head in a loose drift along the wet ground; they graze, stand, and walk on within it
##   THE VICUNAS     wild bands (a male and his females, 5-11 head) on the dry open puna farther out (PLAN-PLATEAU.md's
##                   "vicuna-like grazers"): the llama's mesh, slighter, in the wild one's cinnamon
##   THE FLAMINGOS   on the lagunas within 7 km: a flock a laguna, standing together in its shallows (the level a hand over
##                   their knees), filtering, wading on through the shallows (never out of them)
##   THE VISCACHAS   among the rocks of the block faces near the seat, in little colonies; they sit, nibble and hop
##   THE CONDORS     perched on the highest crag within 4 km; they look about and hold their wings out to the sun
##   THE PUMA        one, on a ledge above the nearest herd, crouched and watching it
## Only the animals within ACTIVE_R of the camera run (their players and their walks); the rest hold their last pose.

const KRand := preload("res://tests/rand/krand.gd")
const Rigs := preload("res://guari/gu_fauna_rigs.gd")
const Autorig := preload("res://krator/fauna_autorig.gd")
const SPECIES := ["cushion-llama", "alpaca", "flamingo", "plateau-viscacha", "mountain-condor", "thin-air-puma"]
## the rigged kinds: the pack's six and the vicuna (the llama's mesh)
const RIGGED := ["cushion-llama", "alpaca", "vicuna", "flamingo", "plateau-viscacha", "mountain-condor", "thin-air-puma"]
const PROTO_OF := {"vicuna": "cushion-llama"}
const SEED := 6120
const ACTIVE_R := 700.0
const SEEN_R := 2600.0

var loader: RefCounted = null
var xfs := {}          # kind -> Array[Transform3D] (where each stands at the start; the views and the tests read it)
var flocks: Array = []  # a bird of each flamingo flock (Vector3: the one nearest the flock's middle), for the views
var stats := {"herds": 0, "llamas": 0, "vicunas": 0, "vicuna_bands": 0, "flamingos": 0, "viscachas": 0, "condors": 0, "pumas": 0,
	"load_ms": 0, "rig_ms": 0, "rigged": 0, "missing": []}

var ready := false
var rigs := {}          # kind -> the rig (Autorig.rig)
var animals: Array = [] # {kind, role, node, ap, pos, yaw, home, reach, state, until, target, speed, i, step, lake}
var _parent: Node3D = null
var _ground: RefCounted = null
var _task := -1
var _ok := false
var _t0 := 0
var _clock := 0.0


## the placement now (the views read it), the pack and the rigs on a worker thread: its library materials decode their
## texture sets and the skinning weighs every vertex, the load's whole cost (seconds), so the scene does not wait for it;
## poll() puts the animals in when it is done
func build(scene: Node3D, ground: RefCounted, parent: Node3D) -> void:
	_t0 = Time.get_ticks_msec()
	_parent = parent
	_ground = ground
	for k in RIGGED:
		xfs[k] = []
	_herds(scene, ground)
	_vicunas(ground)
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
	_task = WorkerThreadPool.add_task(_load_and_rig)


func _load_and_rig() -> void:
	_ok = bool(loader.call("ensure_collection", "fauna"))
	if not _ok:
		return
	var t := Time.get_ticks_msec()
	var S: Dictionary = Rigs.specs()
	for k: String in RIGGED:
		if (xfs[k] as Array).is_empty():
			continue
		var P: Dictionary = loader.call("get_proto", "fauna", String(PROTO_OF.get(k, k)), 0)
		if P.is_empty():
			continue
		rigs[k] = Autorig.rig(P, S[k])
	stats["rig_ms"] = Time.get_ticks_msec() - t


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
	var templates := {}
	for k: String in RIGGED:
		if not (xfs[k] as Array).is_empty() and not rigs.has(k):
			(stats["missing"] as Array).append(k)
	for a_v: Variant in animals:
		var A: Dictionary = a_v
		var k: String = A["kind"]
		if not rigs.has(k):
			continue
		if not templates.has(k):
			templates[k] = Autorig.instance(rigs[k])
		var n: Node3D = (templates[k] as Node3D).duplicate()
		n.name = "%s_%d" % [k, int(A["i"])]
		var s: float = A["scale"]
		n.scale = Vector3(s, s, s) * (A.get("shape", Vector3.ONE) as Vector3)
		n.position = A["pos"]
		n.rotation = Vector3(0.0, A["yaw"], 0.0)
		var mi := n.get_node("Skeleton3D/Body") as MeshInstance3D
		mi.visibility_range_end = SEEN_R
		root.add_child(n)
		var ap := n.get_node("AnimationPlayer") as AnimationPlayer
		A["node"] = n
		A["ap"] = ap
		A["mi"] = mi
		_begin(A, String(A["state"]), true)
		stats["rigged"] = int(stats["rigged"]) + 1
	for t_v: Variant in templates.values():
		(t_v as Node).free()
	stats["load_ms"] = Time.get_ticks_msec() - _t0


## the clips each kind has (the tests read it)
func clips_of(kind: String) -> PackedStringArray:
	if not rigs.has(kind):
		return PackedStringArray()
	return ((rigs[kind] as Dictionary)["library"] as AnimationLibrary).get_animation_list()


# ---------------------------------------------------------------------------------------------------------------------
# THE LIFE: each animal's round of clips; the walkers' steps on the ground
# ---------------------------------------------------------------------------------------------------------------------

## what each role does: [clip, min s, max s, weight] to draw from when a state ends
const ROUNDS := {
	"herd": [["graze", 9.0, 26.0, 0.62], ["idle", 3.0, 9.0, 0.18], ["walk", 0.0, 0.0, 0.20]],
	"band": [["graze", 7.0, 20.0, 0.55], ["idle", 3.0, 8.0, 0.25], ["walk", 0.0, 0.0, 0.20]],
	"flock": [["filter", 10.0, 30.0, 0.60], ["idle", 4.0, 10.0, 0.22], ["walk", 0.0, 0.0, 0.18]],
	"colony": [["idle", 4.0, 12.0, 0.45], ["graze", 4.0, 10.0, 0.35], ["walk", 0.0, 0.0, 0.20]],
	"perch": [["idle", 6.0, 16.0, 0.65], ["spread", 8.0, 8.0, 0.35]],
	"ledge": [["crouch", 10.0, 30.0, 0.7], ["idle", 5.0, 10.0, 0.3]],
}


func _rnd(A: Dictionary, salt: int) -> float:
	return KRand.unit(KRand.cell(SEED + 401 + salt, int(A["i"]), int(A["step"])))


func _next(A: Dictionary) -> void:
	A["step"] = int(A["step"]) + 1
	var R: Array = ROUNDS[A["role"]]
	var u := _rnd(A, 0)
	var acc := 0.0
	var pick: Array = R[R.size() - 1]
	for r_v: Variant in R:
		acc += float((r_v as Array)[3])
		if u <= acc:
			pick = r_v
			break
	var st := String(pick[0])
	if st == "walk" and not _pick_target(A):
		st = String(R[0][0])
		pick = R[0]
	A["state"] = st
	if st != "walk":
		A["until"] = _clock + lerpf(float(pick[1]), float(pick[2]), _rnd(A, 1))
	_begin(A, st, false)


func _begin(A: Dictionary, st: String, first: bool) -> void:
	var ap: AnimationPlayer = A.get("ap")
	if ap == null:
		return
	var nm := st
	if not ap.has_animation(nm):
		nm = "idle"
	ap.play(nm, 0.0 if first else 0.45)
	if first:
		# out of step with its neighbours
		ap.seek(_rnd(A, 7) * ap.current_animation_length, true)
	ap.speed_scale = 0.9 + 0.2 * _rnd(A, 8)


## a spot to walk to within the animal's ground: a herd's or a band's, the flock's shallows, the colony's rocks
func _pick_target(A: Dictionary) -> bool:
	var home: Vector2 = A["home"]
	var reach: float = A["reach"]
	for q in range(8):
		var a := _rnd(A, 20 + q) * TAU
		var r := reach * sqrt(_rnd(A, 40 + q))
		var x := home.x + cos(a) * r
		var z := home.y + sin(a) * r
		var p := Vector2(x, z)
		if p.distance_to(Vector2((A["pos"] as Vector3).x, (A["pos"] as Vector3).z)) < 2.0:
			continue
		if String(A["role"]) == "flock":
			var d := float(A["lake"]) - float(_ground.call("height_at", x, z))
			if d < 0.15 or d > 0.55:
				continue
		elif not (_ground.call("lake_at", x, z) as Dictionary).is_empty() or _flat(_ground, x, z) > 0.35:
			continue
		A["target"] = p
		return true
	return false


## call each frame: the animals near the camera live, the rest hold still
func update(cam_pos: Vector3, dt: float) -> void:
	if not ready:
		return
	_clock += dt
	var r2 := ACTIVE_R * ACTIVE_R
	for a_v: Variant in animals:
		var A: Dictionary = a_v
		var ap: AnimationPlayer = A.get("ap")
		if ap == null:
			continue
		var p: Vector3 = A["pos"]
		var near := (p.x - cam_pos.x) * (p.x - cam_pos.x) + (p.z - cam_pos.z) * (p.z - cam_pos.z) < r2
		if ap.active != near:
			ap.active = near
		if not near:
			continue
		if String(A["state"]) == "walk":
			_step(A, dt)
		elif _clock >= float(A["until"]):
			_next(A)
	# the few standing nearest the camera stand on the slope, and bend the grass (krator/kfauna_lod.gd)
	KratorFaunaLod.update_slope_ik_near(animals, rigs, cam_pos, Callable(_ground, "height_at"))


func _step(A: Dictionary, dt: float) -> void:
	var p: Vector3 = A["pos"]
	var t: Vector2 = A["target"]
	var d := Vector2(t.x - p.x, t.y - p.z)
	var dl := d.length()
	if dl < 0.4:
		_next(A)
		return
	# turn toward the target (a slow turn: an animal walks round, it does not spin), then step along its heading
	var want := atan2(d.x, d.y)
	var yaw: float = A["yaw"]
	var dy := wrapf(want - yaw, -PI, PI)
	yaw += clampf(dy, -1.4 * dt, 1.4 * dt)
	A["yaw"] = yaw
	var sp: float = float(A["speed"]) * ((A["ap"] as AnimationPlayer).speed_scale) * (0.35 if absf(dy) > 0.9 else 1.0)
	var nx := p.x + sin(yaw) * sp * dt
	var nz := p.z + cos(yaw) * sp * dt
	var ny: float = float(_ground.call("height_at", nx, nz)) + float(A["sink"])
	A["pos"] = Vector3(nx, ny, nz)
	var n: Node3D = A["node"]
	n.position = A["pos"]
	n.rotation = Vector3(0.0, yaw, 0.0)


# ---------------------------------------------------------------------------------------------------------------------
# THE PLACEMENT (unchanged from the static pass, each animal now a record the life runs)
# ---------------------------------------------------------------------------------------------------------------------

func _put(k: String, x: float, y: float, z: float, yaw: float, s: float, role: String, home: Vector2, reach: float, extra := {}) -> Dictionary:
	(xfs[k] as Array).append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(s, s, s)), Vector3(x, y, z)))
	var R: Array = ROUNDS[role]
	var A := {"kind": k, "role": role, "pos": Vector3(x, y, z), "yaw": yaw, "scale": s, "home": home, "reach": reach,
		"state": String(R[0][0]), "until": 0.0, "target": Vector2(x, z), "i": animals.size(), "step": 0,
		"sink": y - float(_ground.call("height_at", x, z)), "lake": 0.0}
	A.merge(extra, true)
	var spec: Dictionary = Rigs.specs().get(k, {})
	A["speed"] = Autorig.walk_speed(spec) * s * float((A.get("shape", Vector3.ONE) as Vector3).z) if not spec.is_empty() else 0.0
	# the first state runs a while before the round begins
	A["until"] = lerpf(2.0, 14.0, KRand.unit(KRand.cell(SEED + 399, animals.size(), 0)))
	animals.append(A)
	return A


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
			_put(sp, x, float(ground.call("height_at", x, z)) - 0.04, z, yaw, 0.92 + 0.16 * KRand.unit(KRand.mix32(h + 4)), "herd", c, 70.0)
			stats["llamas"] = int(stats["llamas"]) + 1
		stats["herds"] = int(stats["herds"]) + 1
	scene.set_meta("herds", found)


## the wild vicunas: two or three bands on the dry, open, gentle puna 1.2-4 km out (not the bofedales: the herds' ground),
## a band a male and his females, 5-11 head spread over 60 m
func _vicunas(ground: RefCounted) -> void:
	var bands: Array = []
	for q in range(60):
		if bands.size() >= 3:
			break
		var h0 := KRand.cell(SEED + 51, q, 0)
		var a := KRand.unit(h0) * TAU
		var r := 1200.0 + KRand.unit(KRand.mix32(h0 + 1)) * 2800.0
		var x := cos(a) * r
		var z := sin(a) * r
		if float(ground.call("wet_at", x, z)) > 0.3 or _flat(ground, x, z) > 0.12 or not (ground.call("lake_at", x, z) as Dictionary).is_empty():
			continue
		var far := true
		for b_v: Variant in bands:
			if (b_v as Vector2).distance_to(Vector2(x, z)) < 900.0:
				far = false
		if not far:
			continue
		bands.append(Vector2(x, z))
	for bi in range(bands.size()):
		var c: Vector2 = bands[bi]
		var nb := 5 + int(KRand.unit(KRand.cell(SEED + 53, bi, 0)) * 7.0)
		for q in range(nb):
			var h := KRand.cell(SEED + 55, bi, q)
			var x: float = c.x + (KRand.unit(h) - 0.5) * 60.0
			var z: float = c.y + (KRand.unit(KRand.mix32(h + 1)) - 0.5) * 60.0
			if not (ground.call("lake_at", x, z) as Dictionary).is_empty() or _flat(ground, x, z) > 0.3:
				continue
			# slighter than a llama: shorter, narrower, the neck as long; the male (the first) a little bigger
			var s := (0.80 if q == 0 else 0.72) + 0.06 * KRand.unit(KRand.mix32(h + 2))
			_put("vicuna", x, float(ground.call("height_at", x, z)) - 0.04, z, KRand.unit(KRand.mix32(h + 3)) * TAU, s, "band", c, 90.0,
				{"shape": Vector3(0.86, 1.0, 1.0)})
			stats["vicunas"] = int(stats["vicunas"]) + 1
		stats["vicuna_bands"] = int(stats["vicuna_bands"]) + 1
	set_meta("vicuna_bands", bands)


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
			_put("flamingo", x, lvl - d, z, KRand.unit(KRand.mix32(h + 2)) * TAU, 0.9 + 0.2 * KRand.unit(KRand.mix32(h + 3)), "flock", anchor, 45.0, {"lake": lvl})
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
			_put("plateau-viscacha", x, float(ground.call("height_at", x, z)) - 0.03, z, KRand.unit(KRand.mix32(h + 2)) * TAU, 1.0, "colony", Vector2(cx, cz), 15.0)
			stats["viscachas"] = int(stats["viscachas"]) + 1


## the condors on the highest crag within 4 km, the puma on a ledge above the nearest herd
func _condors_and_puma(scene: Node3D, ground: RefCounted) -> void:
	var top: Vector3 = scene.call("summit_near", 0.0, 0.0, 4000.0)
	for q in range(2):
		var x := top.x + (q - 0.5) * 3.2
		var z := top.z + (q - 0.5) * 1.4
		_put("mountain-condor", x, float(ground.call("height_at", x, z)) - 0.02, z, 2.4 + q * 1.9, 1.0, "perch", Vector2(x, z), 0.0)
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
	_put("thin-air-puma", best.x, best.y - 0.03, best.z, atan2(c.x - best.x, c.y - best.z), 1.0, "ledge", Vector2(best.x, best.z), 0.0)
	stats["pumas"] = 1
