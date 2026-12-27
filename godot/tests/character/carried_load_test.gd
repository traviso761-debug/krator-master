extends SceneTree
# What somebody in a crowd carries is drawn on him (krator/character/kchar_load.gd, KratorSimCrowd.loads_from): the goods that his town says he has, as
# many full-size units as the kilograms fill, in his hands or on his shoulder and not in his body or before his face, however far off he is seen. What is
# more than his arms take is on his back, all of it, his fists on the band over his head (kchar_pack.gd). It goes with him and not with his place in the
# pool, it is gone when he has put it down, and who has nothing walks with his arms at his sides. The porters of Girder and Mav's Refuge had walked for
# miles with their arms round nothing. Measured on the joints as posed and on points all over the load.
#   python tools/harness.py lock --lane auto --stall 60 --desc "loads" -- godot --headless --path godot --script res://tests/character/carried_load_test.gd
# (`-- male` or `-- female` after it: one body only, so that the two can go side by side)
const DT := 1.0 / 60.0
# the goods of the porters in both towns, and what each man has of it, kg
const GOODS := ["food", "dried-fruit", "beer", "cloth", "armor", "cookingoil", "scrap", "cordage", "weapons"]
const HAS := 4.0
const PACE := 1.35                         # metres a second: as the towns move a porter with a load
const SIZES := {"as most are": 1.0, "short": 0.92, "tall": 1.15}      # (a crowd's people are of one build; a people can be small or large)
# metres from the camera; and from where on the full step ends, the far mesh is worn, far people share a skeleton
const SEEN := {"up close": [4.0, 6.5, 0.0, 0.0], "near by": [11.0, 6.5, 0.0, 0.0], "farther off": [25.0, 6.5, 0.0, 0.0], "as a far mesh": [40.0, 6.5, 24.0, 0.0],
	"on a shared skeleton": [70.0, 6.5, 24.0, 36.0]}
const ONE_OF_EACH := ["cloth", "food", "weapons"]      # in his arms, over his shoulder, on it
const ON_BACK := {"food": 60.0, "beer": 60.0, "cloth": 50.0}         # and more than his arms take, kg: sacks, casks and bales
# cm:
const IN_HAND := 9.0                       # how far the middle of a palm may be from what it holds (it is two from its own skin),
const IN_BODY := 4.0                       # how deep a load may go into his trunk or his arms,
const SOFT := 8.0                          # and a sack, that gives,
const ON_HEAD := [0.2, 2.0]                # how far the outside of a band is over his skin,
const IN_HEAD := 3.0                       # and into his head
const HIDES := 2.0                         # how far over his eyes what is in his arms may come: the bung of a cask
const LAID := [14.0, 21.0]                 # how far over the joint of his shoulder what lies on it is: that is under the skin
const SLIPS := 2.0                         # how far a load may go in a frame, as he sees it (past 24 m he is stepped in every second one),
const SWAPS := 12.0                        # and in one that has him join the far ones, or leave them, whose stride is not his
const POINTS := 1500                       # all over a load
const CARRIES := ["walk_carry", "walk_laden", "walk_sack", "walk_armful", "walk_pack", "ual_carry"]      # (and what one stands in who is asked for these)
const TRUNK := ["Hips", "Spine1"]
# metres from the joint of his head, as it is turned: his eyes; and his skull and his jaw, and how large they are
const EYES := {"mpfb_male": Vector3(0.0, 0.098, 0.12), "mpfb_female": Vector3(0.0, 0.078, 0.10)}
const HEAD := [[Vector3(0.0, 0.11, 0.025), 0.088], [Vector3(0.0, 0.0, 0.04), 0.07]]
var bad := 0
var crowd: KratorSimCrowd
var cat: KratorItemCatalog
var e: Dictionary
var fig: KCharFigure
var at := Vector3.ZERO
var _points := {}                          # a good -> points on its load, in the load's own space


func ok(what: String, good: bool) -> void:
	if not good:
		bad += 1
	print(("ok   " if good else "FAIL "), what)


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	var only := OS.get_cmdline_user_args()
	var looked := 0
	cat = KratorItemCatalog.shared()
	for body: String in ["male", "female"]:
		if not only.is_empty() and not body in only:
			continue
		if not KratorSimCrowd.has_character_pieces():
			break
		looked += 1
		_spawn(body, SEEN["near by"])
		for build: String in SIZES:
			fig.record["scale"] = SIZES[build]
			fig.apply(fig.record)
			_held(body, build)
			_on_back(body, build)
		crowd.free()
		for how: String in SEEN:
			_seen(body, how)
		_takes_and_puts_down(body)
		_walks_away(body)
	ok("there was a body to look at", looked > 0)
	print("carried_load_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	quit(0 if bad == 0 else 1)


func _spawn(body: String, seen: Array, people := 1) -> void:
	crowd = KratorSimCrowd.new()
	crowd.external_sim_driven = true
	crowd.cloth_hero_dist = seen[1]
	crowd.far_mesh_dist = seen[2]
	crowd.far_share_dist = seen[3]
	crowd.far_build_ms = 1e6
	if "loads_from" in crowd:
		crowd.set("loads_from", cat)
	var specs: Array[Dictionary] = []
	for i in people:
		specs.append({"id": "w%d" % i, "people": "dasri", "tier": "peasant", "body": "mpfb_" + body, "seed": 4100 + i,
			"schedules": {"day": [KratorSimCrowd._wp(Vector3.ZERO, 5.0)]}, "exact_start": true})
	crowd.spawn_specs = specs
	root.add_child(crowd)
	crowd.flush_spawns()
	for one: Dictionary in crowd.npcs:
		one["exact_y"] = true
		(one["fig"] as KCharFigure).apply(_plain((one["fig"] as KCharFigure).record))
	e = crowd.npcs[0]
	fig = e["fig"]
	at = Vector3.ZERO


# nothing on: no clothes, hair or props to load
func _plain(rec: Dictionary) -> Dictionary:
	var none := {}
	for slot: String in (rec["armour"] as Dictionary):
		none[slot] = null
	rec["armour"] = none
	rec["hair"] = null
	rec["beard"] = null
	rec["hold"] = {"R": null, "L": null, "both": false}
	return rec


func _gives(one: Dictionary, good: String, kg := HAS) -> void:
	one["load"] = good
	one["load_kg"] = kg
	one["load_culture"] = "beast_riders"


# a frame in which he goes on at `speed`, or stands, `away` metres from the camera
func _step(speed: float, away: float) -> void:
	at.z += speed * DT
	e["world_pos"] = at
	e["yaw"] = 0.0
	e["moving"] = speed > 0.0
	e["move_clip"] = "walk"
	e["idle_clip"] = "idle"
	crowd.step_external_pool(DT, at + Vector3(0.0, 0.0, away), {0: "w0"})


# ---- a load on him

# the goods drawn on somebody
static func _loads(one: Dictionary) -> Array[Node3D]:
	var out: Array[Node3D] = []
	for child: Node in (one["actor"] as Node3D).get_children():
		if child is Node3D and child.has_meta("krator_good") and not child.is_queued_for_deletion():
			out.append(child)
	return out


# how many units of its good a load has
static func _units(load: Node3D) -> int:
	return load.get_children().filter(func(child: Node) -> bool: return child.name.begins_with("Unit_")).size()


# points all over what is drawn of a load, its units and the frame that they are on, in its own space: so many to a square metre
func _all_over(load: Node3D, good: String) -> PackedVector3Array:
	good += " x%d" % _units(load)
	if _points.has(good):
		return _points[good]
	var tris := PackedVector3Array()
	for part: MeshInstance3D in load.find_children("*", "MeshInstance3D", true, false):
		var to := part.transform
		var of := part as Node3D
		while of.get_parent() != load:
			of = of.get_parent() as Node3D
			to = of.transform * to
		if of.name == "Frame" or of.name.begins_with("Unit_"):
			tris.append_array(to * part.mesh.get_faces())
	var area := 0.0
	for i in range(0, tris.size(), 3):
		area += (tris[i + 1] - tris[i]).cross(tris[i + 2] - tris[i]).length() * 0.5
	var out := PackedVector3Array()
	var owed := 0.0
	for i in range(0, tris.size(), 3):
		owed += (tris[i + 1] - tris[i]).cross(tris[i + 2] - tris[i]).length() * 0.5 * POINTS / area
		while owed >= 1.0:
			owed -= 1.0
			var a := fmod(out.size() * 0.754877666, 1.0)
			var b := fmod(out.size() * 0.569840291, 1.0)
			if a + b > 1.0:
				a = 1.0 - a
				b = 1.0 - b
			out.append(tris[i] + (tris[i + 1] - tris[i]) * a + (tris[i + 2] - tris[i]) * b)
	_points[good] = out
	return out


# the joints of the skeleton that he is drawn on, in his own space, in metres (Skeleton3D's own answer comes a frame late)
func _joints() -> Array[Transform3D]:
	var sk := fig.skeleton
	var pose: Variant = e.get("far_pose_ref")
	if String(e.get("far_pose_key", "")) != "" and pose != null:
		sk = pose["sk"]
	var to := fig.transform * fig.skeleton.transform
	var out: Array[Transform3D] = []
	for b in sk.get_bone_count():
		var up := sk.get_bone_parent(b)
		out.append(sk.get_bone_pose(b) if up < 0 else out[up] * sk.get_bone_pose(b))
	for b in out.size():
		out[b] = to * out[b]
	return out


func _bone(joint: String) -> int:
	return fig.skeleton.find_bone(joint)


# how he has a load at this moment, cm: how far each palm is from it, how deep it is in his trunk, his thighs, his arms and his head, how far over
# the joint of his shoulder it is, and how far it comes over his eyes
func _how(load: Node3D, good: String) -> Dictionary:
	var joints := _joints()
	var pts := load.transform * _all_over(load, good)
	var out := {"R": INF, "L": INF, "trunk": -INF, "thighs": -INF, "arms": -INF, "head": -INF, "over": INF, "eyes": -INF}
	for side: String in ["R", "L"]:
		var arm := "Right" if side == "R" else "Left"
		var palm := (joints[_bone(arm + "Hand")].origin + joints[_bone(arm + "HandMiddle1")].origin) * 0.5
		for p in pts:
			out[side] = minf(out[side], p.distance_to(palm) * 100.0)
	var head := joints[_bone("Head")]
	var eyes := head * (EYES[fig.body] as Vector3)
	for cap: Dictionary in fig._caps:
		var from: String = fig.skeleton.get_bone_name(cap["a"])
		if from.begins_with("Left2") or from.begins_with("Right2") or cap["pa"] != null:
			continue
		var part := "trunk" if from in TRUNK else ("arms" if from.contains("Arm") else ("thighs" if from.contains("UpLeg") else ""))
		if part != "":
			out[part] = maxf(out[part], _deep(pts, joints[cap["a"]].origin, joints[cap["b"]].origin, float(cap["r"]) * fig.size))
	for ball: Array in HEAD:
		out["head"] = maxf(out["head"], _deep(pts, head * (ball[0] as Vector3), head * (ball[0] as Vector3), float(ball[1]) * fig.size))
	var shoulder := joints[_bone("RightArm")].origin
	for p in pts:
		out["eyes"] = maxf(out["eyes"], (p.y - eyes.y) * 100.0)
		if Vector2(p.x - shoulder.x, p.z - shoulder.z).length() < 0.12:
			out["over"] = minf(out["over"], (p.y - shoulder.y) * 100.0)
	return out


static func _deep(pts: PackedVector3Array, a: Vector3, b: Vector3, r: float) -> float:
	var out := -INF
	for p in pts:
		out = maxf(out, (r - p.distance_to(Geometry3D.get_closest_point_to_segment(p, a, b))) * 100.0)
	return out


# whether that is how a load is had that hangs from one hand, lies on a shoulder, or is held in both arms
func _well(how: Dictionary, good: String) -> bool:
	var well: bool = how["R"] <= IN_HAND and how["thighs"] <= 0.0 and how["arms"] <= IN_BODY and how["head"] <= IN_HEAD
	match good:
		"food":
			return well and how["trunk"] <= SOFT
		"weapons":
			return well and how["trunk"] <= IN_BODY and how["over"] >= LAID[0] * fig.size and how["over"] <= LAID[1] * fig.size
	return well and how["trunk"] <= IN_BODY and how["L"] <= IN_HAND and how["eyes"] <= HIDES


func _told(how: Dictionary) -> String:
	return "palms %.0f and %.0f from it, %.0f in his trunk, %.0f in an arm, %.0f in his head, %.0f over his shoulder, %.0f over his eyes" % [how["R"], how["L"],
		how["trunk"], how["arms"], how["head"], how["over"], how["eyes"]]


# ---- what is measured

# every good, as he goes and as he stands: how he has it all through a stride
func _held(body: String, size: String) -> void:
	for good: String in GOODS:
		_gives(e, good)
		var worst := {}
		for speed: float in [PACE, 0.0]:
			for f in 45:
				_step(speed, 11.0)
			if _loads(e).size() != 1:
				break
			for m in 8:
				for f in 8:
					_step(speed, 11.0)
				var now := _how(_loads(e)[0], good)
				for what: String in now:
					worst[what] = maxf(now[what], worst.get(what, -INF))
		if worst.is_empty():
			ok("%s, %s: his %s is drawn on him" % [body, size, good], false)
		else:
			ok("%s, %s: his %s is in his hands and not in him (cm at the worst: %s)" % [body, size, good, _told(worst)], _well(worst, good))


# more than his arms take: on his back, out of him, his fists on the ropes of the band, and that over the front of his head
func _on_back(body: String, size: String) -> void:
	for good: String in ON_BACK:
		_gives(e, good, ON_BACK[good])
		var worst := {"band": 0.0}
		var load: Node3D = null
		for speed: float in [PACE, 0.0]:
			for f in 45:
				_step(speed, 11.0)
			if _loads(e).size() != 1 or not _loads(e)[0].has_node("Band"):
				break
			load = _loads(e)[0]
			for m in 8:
				for f in 8:
					_step(speed, 11.0)
				var joints := _joints()
				var now := _how(load, good)
				for side: String in ["R", "L"]:
					var arm := "Right" if side == "R" else "Left"
					var palm := (joints[_bone(arm + "Hand")].origin + joints[_bone(arm + "HandMiddle1")].origin) * 0.5
					now[side] = INF
					for rope: Node3D in load.get_children().filter(func(n: Node) -> bool: return n.name.begins_with("Pull")):
						var to := load.transform * rope.transform
						now[side] = minf(now[side], palm.distance_to(Geometry3D.get_closest_point_to_segment(palm, to.origin, to * Vector3(0.0, 0.0, 1.0))) * 100.0)
				for what: String in now:
					worst[what] = maxf(now[what], worst.get(what, -INF))
				var band: Transform3D = joints[_bone("Head")].affine_inverse() * load.transform * (load.get_node("Band") as Node3D).transform
				for p: Vector3 in [Vector3(0.0, 0.2, 0.1), Vector3(0.1, 0.1, 0.0)]:
					worst["band"] = maxf(worst["band"], (band * p).distance_to(p) * 100.0)
		if load == null:
			ok("%s, %s: %.0f kg of %s are drawn on his back" % [body, size, ON_BACK[good], good], false)
			continue
		var units := ceili(ON_BACK[good] / float(cat.cargo_holds(good)["unit_kg"]))
		ok("%s, %s: he has all %.0f kg of %s on his back, %d of its units (%.1f kg too much), and goes under them (%s)" % [body, size, ON_BACK[good], good, _units(load),
			float(load.get_meta("cargo_overflow_kg", 0.0)), fig._clip], _units(load) == units and float(load.get_meta("cargo_overflow_kg", 0.0)) < 0.001 and _carries(e))
		ok("... out of him, his fists on the band (cm at the worst: %.1f and %.1f from it, %.1f in his trunk, %.1f in his thighs, %.1f in an arm, %.1f in his head)" % [worst["R"],
			worst["L"], worst["trunk"], worst["thighs"], worst["arms"], worst["head"]], worst["R"] <= IN_HAND and worst["L"] <= IN_HAND
			and worst["trunk"] <= (SOFT if good == "food" else IN_BODY) and worst["thighs"] <= 0.0 and worst["arms"] <= IN_BODY and worst["head"] <= IN_HEAD)
		ok("... which goes with his head (%.2f cm off it)" % worst["band"], worst["band"] < 0.1)
	if size == SIZES.keys()[0] and not _loads(e).is_empty() and _loads(e)[0].has_node("Band"):
		var off := _off_skin(_loads(e)[0].get_node("Band"))
		ok("%s: the band lies on it (its outside %.1f to %.1f cm over his skin)" % [body, off[0], off[1]], off[0] >= ON_HEAD[0] and off[1] <= ON_HEAD[1])


# how far the outside of a band is over his skin, cm, at the least and at the most, on the ways out from the middle of his head
func _off_skin(band: MeshInstance3D) -> Array[float]:
	const MIDDLE := Vector3(0.0, 0.10, 0.03)
	const ROUND := 11                          # (so many points of it lie round its middle, one such ring after another)
	var skin: Array = []                       # a mesh of his, and the space of his head in its own
	for part: Dictionary in KChar.parts(fig.record, fig.kit):
		for id: String in fig._live:
			if part["slot"] == "base" and id.get_slice("|", 0) == part["key"]:
				var mi: MeshInstance3D = fig._live[id]
				for k in mi.skin.get_bind_count():
					if mi.skin.get_bind_name(k) == "Head":
						skin.append([mi.mesh.generate_triangle_mesh(), mi.skin.get_bind_pose(k).affine_inverse()])
	var out: Array[float] = [INF, -INF]
	var points: PackedVector3Array = band.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for ring in range(0, points.size(), ROUND):
		var over := -INF
		for p in points.slice(ring, ring + ROUND):
			for one: Array in skin:
				var hit: Dictionary = one[0].intersect_ray(one[1] * MIDDLE, (one[1] as Transform3D).basis * (p - MIDDLE).normalized())
				if not hit.is_empty():
					over = maxf(over, (p.distance_to(MIDDLE) - ((one[1] as Transform3D) * MIDDLE).distance_to(hit["position"])) * 100.0)
		out = [minf(out[0], over), maxf(out[1], over)]
	return out


# and however far off he is: as many units as the kilograms fill, at their full size, drawn as far as he is
func _seen(body: String, how: String) -> void:
	_spawn(body, SEEN[how])
	var away: float = SEEN[how][0]
	for good: String in ONE_OF_EACH:
		_gives(e, good)
		for f in 90:
			_step(PACE, away)
		var loads := _loads(e)
		if loads.size() != 1:
			ok("%s, %s: his %s is drawn on him" % [body, how, good], false)
			continue
		var load := loads[0]
		var units := ceili(HAS / float(cat.cargo_holds(good)["unit_kg"]))
		ok("%s, %s: %.0f kg of %s are %d of its units, of %.0f kg each" % [body, how, HAS, good, load.get_child_count(), cat.cargo_holds(good)["unit_kg"]],
			str(load.get_meta("krator_good")) == good and absf(float(load.get_meta("cargo_kg")) - HAS) < 0.001 and load.get_child_count() == units
			and load.is_visible_in_tree())
		var most := 0.0                    # of its surface, and how much of that is not drawn so far off, or not as large as it is
		var gone := 0.0
		for part: MeshInstance3D in load.find_children("*", "MeshInstance3D", true, false):
			var area := part.get_aabb().size.length_squared()
			most += area
			if part.visibility_range_end > 0.0 and part.visibility_range_end < away:
				gone += area
		ok("... drawn as far as he is (all but %.0f %%) and at its full size" % (100.0 * gone / most), gone < 0.2 * most
			and load.global_transform.basis.get_scale().is_equal_approx(Vector3.ONE))
		var has := _how(load, good)
		ok("... and in his hands (cm: %s)" % _told(has), _well(has, good))
	crowd.free()


# whose arms are where, in a clip's name
static func _carries(one: Dictionary) -> bool:
	return CARRIES.any(func(clip: String) -> bool: return (one["fig"] as KCharFigure)._clip in [clip, "stand_" + clip])


# two people of a pool. What one of them carries is on whoever is drawn for him now; and who has nothing has his arms at his sides
func _takes_and_puts_down(body: String) -> void:
	_spawn(body, SEEN["near by"], 2)
	var other: Dictionary = crowd.npcs[1]
	var step := func(speed: float) -> void:
		at.z += speed * DT
		for one: Dictionary in [e, other]:
			one["world_pos"] = at + Vector3(0.0 if one == e else 2.0, 0.0, 0.0)
			one["yaw"] = 0.0
			one["moving"] = speed > 0.0
			one["move_clip"] = "walk"
			one["idle_clip"] = "idle"
		crowd.step_external_pool(DT, at + Vector3(0.0, 0.0, 11.0), {0: "one", 1: "two"})
	var has := func() -> String:
		return "%s and %s" % ["nothing" if _loads(e).is_empty() else str(_loads(e)[0].get_meta("krator_good")),
			"nothing" if _loads(other).is_empty() else str(_loads(other)[0].get_meta("krator_good"))]
	for f in 30:
		step.call(PACE)
	ok("%s: who has nothing carries nothing, and walks so (%s, in %s)" % [body, has.call(), fig._clip], has.call() == "nothing and nothing" and not _carries(e))
	# both have a hammer in their hands (its model is not in every checkout: here it is an empty one)
	var hammer := Node3D.new()
	var model := "%s/%s" % [fig.dir, (fig.props.get("hammer", {}) as Dictionary).get("glb", "pieces/props/hammer.glb")]
	KCharFigure._prop_cache[model] = hammer
	for one: Dictionary in [e, other]:
		(one["fig"] as KCharFigure).hold({"R": "hammer"})
	_gives(e, "cloth")
	step.call(PACE)
	ok("%s: he takes a load up and has it (%s, in %s)" % [body, has.call(), fig._clip], has.call() == "cloth and nothing" and _carries(e) and not _carries(other))
	ok("%s: and has put his hammer away (he holds %s, the other %s)" % [body, fig.held["R"], (other["fig"] as KCharFigure).held["R"]],
		fig.held["R"] == null and (other["fig"] as KCharFigure).held["R"] == "hammer")
	KCharFigure._prop_cache.erase(model)
	hammer.free()
	for f in 30:
		step.call(PACE)
	_gives(e, "")
	_gives(other, "cloth")
	step.call(PACE)
	ok("%s: another is drawn for him, and has it (%s)" % [body, has.call()], has.call() == "nothing and cloth" and not _carries(e) and _carries(other))
	_gives(other, "food")
	for f in 30:
		step.call(PACE)
	ok("%s: it is another good now (%s, in %s)" % [body, has.call(), (other["fig"] as KCharFigure)._clip], has.call() == "nothing and food" and _carries(other))
	for f in 60:
		step.call(0.0)
	ok("%s: he stands, and still has it (%s, in %s)" % [body, has.call(), (other["fig"] as KCharFigure)._clip], has.call() == "nothing and food" and _carries(other))
	# some of it goes
	_gives(other, "cookingoil", 4.0)
	step.call(PACE)
	_gives(other, "cookingoil", 3.0)
	step.call(PACE)
	ok("%s: he has less of it, and it is still one of its units, at its full size (%.0f kg, %d drawn)" % [body, float(_loads(other)[0].get_meta("cargo_kg")),
		_loads(other)[0].get_child_count()], _loads(other).size() == 1 and is_equal_approx(float(_loads(other)[0].get_meta("cargo_kg")), 3.0)
		and _loads(other)[0].get_child_count() == 1 and _loads(other)[0].global_transform.basis.get_scale().is_equal_approx(Vector3.ONE))
	_gives(other, "cookingoil", 0.0)
	step.call(PACE)
	ok("%s: he has none of it left (%s)" % [body, has.call()], has.call() == "nothing and nothing" and not _carries(other))
	# his back does not take more than it can
	_gives(e, "food", 300.0)
	step.call(PACE)
	var units := _units(_loads(e)[0]) if not _loads(e).is_empty() else 0
	var over := float(_loads(e)[0].get_meta("cargo_overflow_kg", 0.0)) if units > 0 else 0.0
	ok("%s: of 300 kg of food he has %d sacks, and is told of the %.0f kg that he has no room for" % [body, units, over],
		units > 1 and over > 1.0 and absf(over - 300.0 + units * float(cat.cargo_holds("food")["unit_kg"])) < 0.01)
	crowd.free()


# he goes from before the camera to where he shares a skeleton, and comes back: his load does not jump about in his hands
func _walks_away(body: String) -> void:
	for good: String in ONE_OF_EACH:
		_spawn(body, SEEN["on a shared skeleton"])
		_gives(e, good)
		var was := Vector3.INF
		var steady := 0.0
		var jump := 0.0
		var where := 0.0
		var far := false
		var swapped := 0                   # frames since he joined them or left them
		for f in 420:
			var away := 3.0 + 45.0 * (1.0 - absf(f / 210.0 - 1.0))
			_step(PACE, away)
			if _loads(e).is_empty() or f < 40:
				continue
			var now := _loads(e)[0].position
			var by := now.distance_to(was) * 100.0 if was != Vector3.INF else 0.0
			swapped = swapped + 1 if far == (String(e.get("far_pose_key", "")) != "") else 0
			far = String(e.get("far_pose_key", "")) != ""
			if swapped < 2:
				jump = maxf(jump, by)
			elif by > steady:
				steady = by
				where = away
			was = now
		ok("%s: his %s goes with him as he walks off and comes back (%.1f cm a frame at the most, %.0f m off; %.1f as he joins the far ones or leaves them)" % [body, good,
			steady, where, jump], was != Vector3.INF and steady <= SLIPS and jump <= SWAPS)
		crowd.free()
