extends RefCounted
## The random-view sampler: which views to take, whether a player can stand there, whether the place has loaded, and the replay
## record of each. tests/qa/random_views.gd drives it a frame at a time and saves the pictures; an adapter (esper_town.gd,
## xanadu_open.gd, stand_in.gd) answers for the scene.
##
## A VIEW is a slot: cluster c, group g, view i. Its random numbers come from hash(seed, scene, slot), never from how many draws
## came before it, so one slot's rejections move no other slot. For each slot a spot is proposed and then
##   1. refused from the ground alone where nobody could stand (past the edge, underwater, too steep): cheap, no loading;
##   2. gone to: the scene's walker is put there and left to the scene's own physics while the place loads;
##   3. refused where the walker is inside something, falls or slides away, is under the ground, or cannot walk LEAVE_M metres
##      off (shut in a rock, a wall's hollow, a sealed court);
##   4. looked at from the walker's own eye, on a drawn bearing; a bearing that faces something nearer than FACE_M is drawn again.
## Every refusal is kept in the record with its reason. A place that has not loaded in settle_s is "couldn't check": no picture is
## taken of it, because a picture of ground that never came is a picture of a flat plain.

const TRIES := 80                 # spots proposed for a slot before it is given up
const VISITS := 6                 # spots gone to for a slot (each may cost a load)
const STILL_FRAMES := 30          # frames in a row with nothing loading before the place counts as loaded
const POSE_FRAMES := 45           # frames drawn at the final pose before the picture (shaders, shadows, the air's history)
const STAND_TICKS := 90           # physics ticks the walker has to come to rest
const LEAVE_M := 10.0
const FACE_M := 1.6
const EYE_M := 1.62
const DRIFT_M := 1.5
const HOURS := {"dawn": [5.8, 8.0], "day": [9.5, 15.5], "dusk": [16.8, 18.8], "night": [20.5, 28.0]}
const BANDS: Array[String] = ["day", "dusk", "dawn", "day", "night"]   # the order hours are dealt in: two day views in five

enum {NEXT, LOADING, STANDING, POSING, SHOOT, DONE}

var ad: RefCounted = null
var set_name := "fresh"
var seed_text := ""
var clusters := 3
var settle_s := 600.0
var commit := ""
var scene_args: Array = []
var replaying := false
var probing := false
var slots: Array = []             # {cluster, group, i, hour, band} or a record to replay
var state := NEXT
var records: Array = []           # finished: taken, or with "unchecked"
var cur: Dictionary = {}          # the record being made
var _rng: RandomNumberGenerator = null
var _k := -1
var _tries := 0
var _visits := 0
var _prop: Dictionary = {}
var _t0 := 0
var _still := 0
var _ticks := 0
var _frames := 0
var _put := Vector3.ZERO
var _last_wait := ""


## the views of a new draw
func deal(p_ad: RefCounted, p_set: String, p_seed: String, p_clusters: int, only_groups: Array = []) -> void:
	ad = p_ad
	set_name = p_set
	seed_text = p_seed
	clusters = p_clusters
	var gs: Array = ad.call("groups")
	var n := 0
	for c in clusters:
		for g: String in gs:
			if only_groups.is_empty() or only_groups.has(g):
				slots.append({"cluster": c, "group": g, "band": BANDS[(n + c) % BANDS.size()]})
			n += 1


## the views of a list of records, at the poses they name
func replay(p_ad: RefCounted, p_set: String, recs: Array) -> void:
	ad = p_ad
	set_name = p_set
	replaying = true
	slots = recs.duplicate(true)


## spots known to be bad, to see each one refused in the real scene: a rule that never refuses anything proves nothing.
## Each is {what, at}; its record gets "refused" (the reason, or "") and "roofed" (it stands under something solid)
func probe(p_ad: RefCounted, spots: Array) -> void:
	ad = p_ad
	set_name = "probe"
	probing = true
	slots = spots.duplicate(true)


static func slot_rng(seed_text_: String, scene: String, what: String) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = ("%s|%s|%s" % [seed_text_, scene, what]).sha256_text().substr(0, 15).hex_to_int()
	return r


func wants_picture() -> bool:
	return state == SHOOT


func finished() -> bool:
	return state == DONE


## one frame
func step() -> void:
	match state:
		NEXT:
			if cur.is_empty() and not _begin():
				state = DONE
				return
			if probing:
				var no := str(ad.call("refuse", _prop["at"]))
				if no != "":
					cur["refused"] = no
					_finish()
				else:
					_go(_prop["at"], 0.0, 0.0)
			elif replaying:
				_visit_record()
			else:
				_propose()
		LOADING:
			_load_step()
		STANDING:
			_stand_step()
		POSING:
			var why := str(ad.call("not_loaded"))
			if why != "":        # something more came into range at the new bearing or a tick later
				state = LOADING
				_still = 0
				return
			_frames += 1
			if _frames >= POSE_FRAMES:
				state = SHOOT


## the picture of the pose was saved as `file` (or not: "" and why)
func taken(file: String, why: String = "") -> void:
	if file == "":
		cur["unchecked"] = why
	else:
		cur["file"] = file
		cur.merge(ad.call("light"), true)
	_finish()


func _begin() -> bool:
	_k += 1
	if _k >= slots.size():
		return false
	var s: Dictionary = slots[_k]
	_tries = 0
	_visits = 0
	if probing:
		_prop = {"at": s["at"]}
		cur = {"id": "probe-%d %s" % [_k, s["what"]], "scene": ad.call("scene_path"), "group": "probe", "hour": 12.0,
			"at": [(s["at"] as Vector2).x, (s["at"] as Vector2).y], "rejected": [], "tries": 1}
	elif replaying:
		cur = s.duplicate(true)
		cur["replay_of"] = {"commit": s.get("commit", ""), "set": s.get("set", ""), "file": s.get("file", "")}
		cur.erase("file")
		cur.erase("unchecked")
	else:
		var what := "c%d.%s" % [int(s["cluster"]), s["group"]]
		_rng = slot_rng(seed_text, str(ad.call("scene_path")), what)
		var h: Array = HOURS[s["band"]]
		cur = {"id": "%s-c%d-%s" % [set_name, int(s["cluster"]), s["group"]], "scene": ad.call("scene_path"), "seed": seed_text,
			"cluster": s["cluster"], "group": s["group"], "band": s["band"],
			"hour": snappedf(fmod(_rng.randf_range(float(h[0]), float(h[1])), 24.0), 0.01), "rejected": [], "tries": 0}
		# the cluster's own place: the same for all its groups
		ad.call("start_cluster", slot_rng(seed_text, str(ad.call("scene_path")), "c%d" % int(s["cluster"])), int(s["cluster"]))
		cur["cluster_at"] = str(ad.get("home_name"))
	cur["set"] = set_name
	cur["commit"] = commit
	cur["scene_args"] = scene_args
	return true


func _finish() -> void:
	records.append(cur)
	cur = {}
	state = NEXT


func _reject(at: Variant, why: String) -> void:
	(cur["rejected"] as Array).append({"at": [snappedf((at as Vector2).x, 0.1), snappedf((at as Vector2).y, 0.1)] if at is Vector2 else null, "why": why})
	state = NEXT


## spots proposed until one passes the cheap rules, a few a frame
func _propose() -> void:
	for k in 8:
		if _tries >= TRIES or _visits >= VISITS:
			var tally := {}
			for r_v: Variant in (cur["rejected"] as Array):
				var w := str((r_v as Dictionary)["why"]).get_slice(" (", 0)
				tally[w] = int(tally.get(w, 0)) + 1
			cur["unchecked"] = "no spot a player can stand on in %d tries: %s" % [_tries, JSON.stringify(tally)]
			_finish()
			return
		_tries += 1
		cur["tries"] = _tries
		_prop = ad.call("propose", cur["group"], _rng)
		if _prop.has("no"):
			_reject(_prop.get("at"), _prop["no"])
			continue
		var why := str(ad.call("refuse", _prop["at"]))
		if why != "":
			_reject(_prop["at"], why)
			continue
		_visits += 1
		_go(_prop["at"], float(_prop["yaw"]), 0.0)
		return


func _visit_record() -> void:
	var f: Array = cur["feet"]
	_go(Vector2(float(f[0]), float(f[2])), float(cur["yaw"]), float(cur["pitch"]))


func _go(at: Vector2, yaw: float, pitch: float) -> void:
	ad.call("go", at, yaw, pitch, float(cur["hour"]))
	_put = Vector3(at.x, 0.0, at.y)
	_t0 = Time.get_ticks_msec()
	_still = 0
	_last_wait = ""
	state = LOADING


func _load_step() -> void:
	var why := str(ad.call("not_loaded"))
	if why == "":
		_still += 1
		if _still >= STILL_FRAMES:
			cur["load_s"] = snappedf(float(Time.get_ticks_msec() - _t0) / 1000.0, 0.1)
			_ticks = Engine.get_physics_frames()
			state = STANDING
		return
	_still = 0
	_last_wait = why
	if Time.get_ticks_msec() - _t0 > int(settle_s * 1000.0):
		cur["unchecked"] = "never loaded in %.0f s: %s" % [settle_s, why]
		_finish()


func _stand_step() -> void:
	if Engine.get_physics_frames() - _ticks < STAND_TICKS:
		return
	if replaying:
		# the place as it was seen: the feet put back on the recorded spot (a street, a step), then the same bearing
		var f: Array = cur["feet"]
		var q: Vector3 = ad.call("to_local", Vector3(float(f[0]), float(f[1]), float(f[2])))
		var now := (ad.call("walker") as CharacterBody3D).global_position
		cur["moved_m"] = snappedf(now.distance_to(q), 0.01)
		var bad := standing_fault()
		if bad != "":
			cur["pose_now"] = bad        # still taken: what the recorded pose shows today is the point of the replay
		_pose(float(cur["yaw"]), float(cur["pitch"]))
		return
	var why := standing_fault()
	if probing:
		var wp := (ad.call("walker") as CharacterBody3D).global_position
		cur["refused"] = why
		cur["roofed"] = _ray(wp + Vector3.UP * 1.7, wp + Vector3.UP * 40.0)
		_finish()
		return
	if why != "":
		_reject(_prop["at"], why)
		return
	var g := str(cur["group"])
	for k in 10:
		var yaw := float(_prop["yaw"]) + _rng.randf_range(-1.0, 1.0) * float(_prop["spread"])
		var pitch := deg_to_rad(_rng.randf_range(-14.0, 0.0) if g == "high_ground" else _rng.randf_range(-7.0, 5.0))
		if _clear_ahead(yaw, pitch):
			_pose(yaw, pitch)
			return
	_reject(_prop["at"], "every bearing drawn faces something nearer than %.1f m" % FACE_M)


func _pose(yaw: float, pitch: float) -> void:
	ad.call("aim", yaw, pitch)
	var w: CharacterBody3D = ad.call("walker")
	var feet: Vector3 = ad.call("to_scene", w.global_position)
	if not replaying:
		cur["feet"] = [snappedf(feet.x, 0.001), snappedf(feet.y, 0.001), snappedf(feet.z, 0.001)]
		cur["eye"] = [snappedf(feet.x, 0.001), snappedf(feet.y + EYE_M, 0.001), snappedf(feet.z, 0.001)]
		cur["yaw"] = snappedf(wrapf(yaw, -PI, PI), 0.0001)
		cur["pitch"] = snappedf(pitch, 0.0001)
		cur["fov"] = (ad.call("camera") as Camera3D).fov
		cur["near"] = _prop.get("near", "")
		cur["over_ground_m"] = snappedf(feet.y - float(ad.call("height", Vector2(feet.x, feet.z))), 0.01)
		cur["roofed"] = _ray(w.global_position + Vector3.UP * 1.7, w.global_position + Vector3.UP * 40.0)
	_frames = 0
	state = POSING


# ------------------------------------------------------------------------------------------------------- can a player be here
## why the walker is not standing somewhere a player could be ("" when it is)
func standing_fault() -> String:
	var w: CharacterBody3D = ad.call("walker")
	var p := w.global_position
	var s: Vector3 = ad.call("to_scene", p)
	var gy := float(ad.call("height", Vector2(s.x, s.z)))
	var inside := _inside(w)
	if inside != "":
		return "inside %s" % inside
	if s.y < gy - 1.5 and not _ray(p + Vector3.UP * 0.4, p + Vector3.DOWN * 0.6):
		return "under the ground (%.1f m)" % (gy - s.y)
	if not _ray(p + Vector3.UP * 0.4, p + Vector3.DOWN * 0.6):
		return "nothing to stand on: it is falling"
	if not replaying and Vector2(s.x - _put.x, s.z - _put.z).length() > DRIFT_M:
		return "it does not hold: slid %.1f m" % Vector2(s.x - _put.x, s.z - _put.z).length()
	var wd := float(ad.call("water_depth", Vector2(s.x, s.z))) - maxf(s.y - gy, 0.0)
	if wd > float(ad.get("wade_m")):
		return "underwater (%.1f m)" % wd
	var out := can_leave(w)
	if out < LEAVE_M:
		return "shut in (it can walk only %.0f m off)" % out
	return ""


## the body the walker's own capsule stands in, or ""
func _inside(w: CharacterBody3D) -> String:
	var q := PhysicsShapeQueryParameters3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.28
	cap.height = 1.30
	q.shape = cap
	q.transform = Transform3D(Basis.IDENTITY, w.global_position + Vector3(0.0, 1.05, 0.0))
	q.exclude = [w.get_rid()]
	q.collision_mask = w.collision_mask
	for h_v: Variant in w.get_world_3d().direct_space_state.intersect_shape(q, 4):
		var c: Object = (h_v as Dictionary).get("collider")
		return str((c as Node).name) if c is Node else "something solid"
	return ""


func _ray(a: Vector3, b: Vector3) -> bool:
	var w: CharacterBody3D = ad.call("walker")
	var q := PhysicsRayQueryParameters3D.create(a, b, w.collision_mask, [w.get_rid()])
	return not w.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


## how far off the walker's own body can walk from here, up to LEAVE_M: a flood of 1 m steps, each swept with the body at step
## height and set down on what is under it
func can_leave(w: CharacterBody3D) -> float:
	var sp := w.get_world_3d().direct_space_state
	var from := w.global_position
	var seen := {Vector2i.ZERO: true}
	var queue: Array = [[Vector2i.ZERO, from]]
	var best := 0.0
	var n := 0
	while not queue.is_empty() and n < 700:
		# the farthest first: out of an open place in a dozen steps
		var bi := 0
		for k in queue.size():
			if (queue[k][0] as Vector2i).length_squared() > (queue[bi][0] as Vector2i).length_squared():
				bi = k
		var e: Array = queue.pop_at(bi)
		n += 1
		var c: Vector2i = e[0]
		var at: Vector3 = e[1]
		best = maxf(best, Vector2(c).length())
		if best >= LEAVE_M:
			return best
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if seen.has(c + d):
				continue
			seen[c + d] = true
			var up := Transform3D(Basis.IDENTITY, at + Vector3.UP * 0.65)
			if w.test_move(up, Vector3(d.x, 0.0, d.y)):
				continue
			var top := at + Vector3(d.x, 1.0, d.y)
			var h := sp.intersect_ray(PhysicsRayQueryParameters3D.create(top, top + Vector3.DOWN * 3.0, w.collision_mask, [w.get_rid()]))
			if h.is_empty() or acos(clampf((h["normal"] as Vector3).y, -1.0, 1.0)) > w.floor_max_angle:
				continue
			queue.append([c + d, h["position"]])
	return best


func _clear_ahead(yaw: float, pitch: float) -> bool:
	var w: CharacterBody3D = ad.call("walker")
	var eye := w.global_position + Vector3.UP * EYE_M
	for side: float in [-0.35, 0.0, 0.35]:
		var y := yaw + side
		if _ray(eye, eye + Vector3(-sin(y) * cos(pitch), sin(pitch), -cos(y) * cos(pitch)) * FACE_M):
			return false
	return true


# ------------------------------------------------------------------------------------------------------------------- report
## views asked, taken and not, by group: read this before any score
func coverage() -> Dictionary:
	var out := {}
	for r_v: Variant in records:
		var r: Dictionary = r_v
		var g: Dictionary = out.get_or_add(str(r["group"]), {"asked": 0, "taken": 0, "tries": 0, "rejected": 0})
		g["asked"] += 1
		g["taken"] += 1 if r.has("file") else 0
		g["tries"] += int(r.get("tries", 0))
		g["rejected"] += (r.get("rejected", []) as Array).size()
	return out
