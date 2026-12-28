extends "res://tests/character/lying_test.gd"
## A town's people who sit on the ground (krator/sim_crowd.gd: an entry's `on_ground`) sit on it, headless:
##   python3 tools/harness.py lock --lane auto --stall 60 --desc "ground sit test" -- \
##     godot --headless --path godot --script res://tests/character/ground_sit_test.gd
## Both bodies, grown, nine and five years old, stood in the crowd's pool as a town stands them, at each of its ranges: the
## full step, the light one, the far mesh on its own pose and on a shared one. Measured on the mesh that is drawn there,
## through the whole of the clip: the seat and the legs are on the ground, no hand is in it, and all ranges sit alike. As
## one sits down and as one changes to another way of sitting nothing jumps or goes deep into the ground; on a slope they
## sit along it; up again, or on a bench, they are as those who never sat there. A skirt, a kilt and a long coat lie on the
## legs and the ground, not through it and not over them like a tent. PASS or FAIL per check; a garment whose git-ignored
## piece is not in the checkout, and a child's where no child can be drawn for want of its shapes, is skipped. (The towns' own
## people: tests/skyroost_test.gd, tests/catchbowl/bands_test.gd.)
const Lap := preload("res://tests/character/crowd_lap_test.gd")
const CLIPS := ["sit_crosslegged", "ual_sit_talk"]      # what the towns seat them in: one at rest, one who talks
const RANGES := {"near": 4.0, "light": 12.0, "far": 30.0, "shared": 60.0}
const SEAT := [-0.05, 0.03]      # metres the seat may be over the ground (flesh gives), a child's: as much less as it is
const LEG := [-0.04, 0.05]       # a leg's lowest point
const ARM := -0.03               # ... and a hand's
const ALIKE := 0.03              # a joint is where it is on the full step's figure at every other range, the arms aside
const STEP := 0.09               # metres a joint may go in a thirtieth of a second as one sits down ...
const DIP := -0.06               # ... and a leg into the ground on the way
const UP := KratorSimCrowd.DOWN_S + 0.2      # seconds: up from the ground, or down on it
const WALKS := 0.22              # ... as one walks up and off (a walker's own foot goes 0.18)
const CLOTH := -0.04             # a garment may be in the ground (what is sat on)
const ON := 0.17                 # metres from the middle of a thigh: what is farther off does not lie on it (Lap.cover_of: how much has to)
const HEM := 0.18                # metres its hem may go in a thirtieth of a second as one sits down and gets up
const TILT := Vector3(0.12, 1.0, -0.14)      # a slope of 10 degrees: its way up
# body, years (0: grown), top, legs, the garment looked at: its slot
const WORN := [
	["mpfb_male", 0, "brn_m_noble_deel", "brn_m_trade_trousers", "torso"],
	["mpfb_male", 0, "beast_m_peasant_shirt", "voth_m_trade_kilt", "legs"],
	["mpfb_male", 9, "beast_m_peasant_shirt", "voth_m_trade_kilt", "legs"],
	["mpfb_female", 0, "brn_f_noble_deel", "brn_f_trade_trousers", "torso"],
	["mpfb_female", 0, "beast_f_peasant_shirt", "voth_f_trade_skirt", "legs"],
	["mpfb_female", 9, "beast_f_peasant_shirt", "voth_f_trade_skirt", "legs"],
]

var crowd: Node3D = null
var cam: Camera3D = null
var up := Vector3.UP             # the ground's way up, through the origin
var _picks := {}                 # mesh -> what of its skin is measured


func _process(_dt: float) -> bool:
	f += 1
	if f < 3:
		return false
	if f > 3:
		ok("the test runs to its end", false, "a script error above")
		return _end()
	if not KratorSimCrowd.has_character_pieces():
		print("SKIP  no character pieces")
		return _end()
	cam = Camera3D.new()
	root.add_child(cam)
	cam.make_current()
	cam.position = Vector3(0.0, 1.7, 0.0)
	_people()
	_sits_everywhere()
	_down_and_up()
	_walk_there_and_off()
	_on_a_slope()
	_beside_the_ground()
	_garments()
	return _end()


func _end() -> bool:
	print("ground_sit_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


## six of a town's people, in nothing (measured, never drawn)
func _people() -> void:
	crowd = KratorSimCrowd.new()
	crowd.set("external_sim_driven", true)
	crowd.set("cloth_hero_dist", 6.5)
	crowd.set("far_mesh_dist", 24.0)
	crowd.set("far_share_dist", 36.0)
	crowd.set("cull_dist", 120.0)
	crowd.set("far_build_ms", 60000.0)
	var specs: Array[Dictionary] = []
	for body: String in BODIES:
		for years: int in [0, 9, 5]:
			var spec := {"id": "%s_%d" % [body, years], "people": "beast_riders", "tier": "peasant", "body": body, "seed": 8800 + 71 * specs.size(),
				"schedules": {"day": [KratorSimCrowd._wp(Vector3.ZERO, 5.0)]}}
			if years > 0:
				spec["age"] = float(years)
			specs.append(spec)
	crowd.set("spawn_specs", specs)
	root.add_child(crowd)
	crowd.call("flush_spawns")
	for e: Dictionary in crowd.get("npcs"):
		_strip(e["fig"])


func _strip(fig: KCharFigure, wears := {}) -> void:
	var rec := fig.record.duplicate(true)
	rec["hair"] = null
	rec["beard"] = null
	for slot: String in rec["armour"]:
		rec["armour"][slot] = wears.get(slot)
	fig.apply(rec)
	fig.visible = true


## stood in a row `far` ahead, doing `clip` (on the ground, or "" for one on a bench), the crowd run for `seconds`
func _run(far: float, clip: String, seconds: float, on := true, dt := 1.0 / 30.0) -> void:
	var slots := {}
	var i := 0
	for e: Dictionary in crowd.get("npcs"):
		var at := Vector3(1.5 * (float(i) - 2.5) * minf(far / 12.0, 1.0), 0.0, -far)
		at.y = -(up.x * at.x + up.z * at.z) / up.y
		e["exact_y"] = true
		e["world_pos"] = at
		e["yaw"] = 0.6 * float(i)
		e["moving"] = clip == "walk"
		e["idle_clip"] = clip
		e["on_ground"] = on
		e["ground_up"] = up.normalized()
		slots[i] = "p%d" % i
		i += 1
	for k in maxi(1, roundi(seconds / dt)):
		crowd.call("step_external_pool", dt, cam.global_position, slots)


func _who(e: Dictionary) -> String:
	return "%s, %s" % [e["body"], "grown" if e.get("age") == null else "%d years" % int(e["age"])]


# ---- the checks

func _sits_everywhere() -> void:
	for clip: String in CLIPS:
		var near := []
		for range_: String in RANGES:
			_run(RANGES[range_], "idle", 0.5, false)
			_run(RANGES[range_], clip, 1.5)
			var all: Array = []
			for k in 6:
				_run(RANGES[range_], clip, 0.5, true, 0.1)
				var i := 0
				for e: Dictionary in crowd.get("npcs"):
					var g := _over(e)
					if k == 0:
						all.append(g)
					for part: String in g:
						all[i][part] = Vector2(minf(all[i].get(part, g[part]).x, g[part].x), maxf(all[i].get(part, g[part]).y, g[part].y))
					i += 1
			var i := 0
			for e: Dictionary in crowd.get("npcs"):
				_rests("%s, %s, %s" % [_who(e), clip, range_], all[i], (e["fig"] as KCharFigure).size)
				i += 1
			if range_ == "shared":
				ok("%s: the far ones share their poses" % clip, (crowd.get("npcs") as Array).all(func(e: Dictionary) -> bool: return String(e.get("far_pose_key", "")) != ""))
			# (the arms go on talking, each range at its own moment)
			var here := []
			for e: Dictionary in crowd.get("npcs"):
				here.append(_joints_of(e, ["Hips", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot"]))
			if near.is_empty():
				near = here
				continue
			var off := 0.0
			for n in here.size():
				off = maxf(off, _apart(near[n], here[n]))
			ok("%s: %s they sit as near by" % [clip, range_], off <= ALIKE, "a joint is %.0f mm off" % (off * 1000.0))


## one sits down, talks, rests again and gets up: at the light step and the full one
func _down_and_up() -> void:
	for range_: String in ["near", "light"]:
		_run(RANGES[range_], "idle", UP, false)
		var most := []
		var dip := []
		var was := []
		for e: Dictionary in crowd.get("npcs"):
			most.append(0.0)
			dip.append(INF)
			was.append(_joints(e["fig"]))
		var steps := 0
		for clip: String in ["sit_crosslegged", "ual_sit_talk", "sit_crosslegged", "idle"]:
			for k in 45:
				_run(RANGES[range_], clip, 0.0, clip != "idle")
				steps += 1
				var i := 0
				for e: Dictionary in crowd.get("npcs"):
					var now := _joints(e["fig"])
					if k > 0:                    # (the crowd takes a new clip up to 0.4 s in at once)
						most[i] = maxf(most[i], _apart(was[i], now) / (e["fig"] as KCharFigure).size)
					was[i] = now
					if k % 3 == 0:
						var g := _over(e)
						dip[i] = minf(dip[i], minf(g["left leg"].x, g["right leg"].x) / (e["fig"] as KCharFigure).size)
					i += 1
		var i := 0
		for e: Dictionary in crowd.get("npcs"):
			ok("%s, %s: down, to talk, to rest and up again, nothing jumps" % [_who(e), range_], most[i] <= STEP and dip[i] >= DIP,
				"a joint goes %.0f mm at most in a step, a leg is %.0f mm in the ground at most" % [most[i] * 1000.0, -dip[i] * 1000.0])
			i += 1


## as a town has it: one walks up, sits down while still turning to the way it is to face, and later is up and off another
## way, walking from the moment it is told to
func _walk_there_and_off() -> void:
	const WALK := 1.4 / 30.0
	var slots := {}
	for i in (crowd.get("npcs") as Array).size():
		slots[i] = "w%d" % i
	for range_: String in ["near", "light"]:
		_run(RANGES[range_], "idle", 0.5, false)
		var most := []
		var dip := []
		var was := []
		for e: Dictionary in crowd.get("npcs"):
			most.append(0.0)
			dip.append(INF)
			was.append(_joints(e["fig"]))
		for k in 170:
			var i := 0
			for e: Dictionary in crowd.get("npcs"):
				var goes := k < 50 or k >= 125
				e["moving"] = goes
				e["on_ground"] = k >= 50 and k < 125
				e["idle_clip"] = "sit_crosslegged" if e["on_ground"] else "idle"
				if goes:
					e["yaw"] = PI * 0.5 if k < 50 else PI
					e["world_pos"] += Vector3(sin(e["yaw"]), 0.0, cos(e["yaw"])) * WALK
				else:
					e["yaw"] = lerp_angle(e["yaw"], -0.5 * PI, 4.0 / 30.0)
			crowd.call("step_external_pool", 1.0 / 30.0, cam.global_position, slots)
			for e: Dictionary in crowd.get("npcs"):
				var now := _joints(e["fig"])
				var size := (e["fig"] as KCharFigure).size
				if k > 20:                       # (it has come out of its stand into the walk)
					most[i] = maxf(most[i], _apart(was[i], now) / size)
				was[i] = now
				if k % 3 == 0:
					var g := _over(e)
					dip[i] = minf(dip[i], minf(g["left leg"].x, g["right leg"].x) / size)
				i += 1
		var i := 0
		for e: Dictionary in crowd.get("npcs"):
			ok("%s, %s: walks up, sits down, is up and off, and nothing jumps" % [_who(e), range_], most[i] <= WALKS and dip[i] >= DIP,
				"a joint goes %.0f mm at most in a step, a leg is %.0f mm in the ground at most" % [most[i] * 1000.0, -dip[i] * 1000.0])
			i += 1


func _on_a_slope() -> void:
	for clip: String in CLIPS:
		for range_: String in RANGES:
			_run(RANGES[range_], "idle", 0.5, false)
			up = TILT.normalized()
			_run(RANGES[range_], clip, 2.0)
			for e: Dictionary in crowd.get("npcs"):
				if e.get("age") == null:
					_rests("%s, %s, %s, on a slope" % [_who(e), clip, range_], _over(e), (e["fig"] as KCharFigure).size)
			# up again: as straight as before
			_run(RANGES[range_], "idle", UP, false)
			var lean := 0.0
			for e: Dictionary in crowd.get("npcs"):
				lean = maxf(lean, rad_to_deg((e["fig"] as KCharFigure).skeleton.global_basis.y.normalized().angle_to(Vector3.UP)))
			ok("%s, %s: up from a slope, they stand straight" % [clip, range_], lean < 0.01, "%.1f degrees off" % lean)
			up = Vector3.UP


## on a bench they are left on it; one who sat on the ground gets up as one who never did; and one of the pool who is
## another person from one step to the next sits there at once
func _beside_the_ground() -> void:
	for range_: String in RANGES:
		_run(RANGES[range_], "ual_sit_talk", 1.0, false)
		var least := INF
		for e: Dictionary in crowd.get("npcs"):
			least = minf(least, _over(e)["seat"].x / (e["fig"] as KCharFigure).size)
		ok("%s: one whose clip is a bench's, not on the ground, keeps its height" % range_, least > 0.15, "the lowest %.0f mm up" % (least * 1000.0))
		_run(RANGES[range_], "idle", UP, false, 0.05)
		var free := []
		for e: Dictionary in crowd.get("npcs"):
			free.append([_joints_of(e, []), _over(e)])
		_run(RANGES[range_], "sit_crosslegged", UP)
		_run(RANGES[range_], "idle", UP, false, 0.05)
		var off := 0.0
		var i := 0
		for e: Dictionary in crowd.get("npcs"):
			var now := _over(e)
			for leg: String in ["left leg", "right leg"]:
				off = maxf(off, absf(now[leg].x - free[i][1][leg].x))
			if range_ != "shared":                  # (the pose they share has moved on by then)
				off = maxf(off, _apart(free[i][0], _joints_of(e, [])))
			i += 1
		ok("%s: up again they stand as before" % range_, off <= 0.05, "%.0f mm off" % (off * 1000.0))
	_run(12.0, "walk", 1.0, false)
	_run(16.0, "sit_crosslegged", 0.0)
	_run(16.0, "sit_crosslegged", 0.3)
	for e: Dictionary in crowd.get("npcs"):
		_rests("%s: another person now, sat down over there" % _who(e), _over(e), (e["fig"] as KCharFigure).size)


func _garments() -> void:
	var seen := 0
	for row: Array in WORN:
		var who := "%s, %s, %s" % [row[0], "grown" if row[1] == 0 else "%d years" % row[1], row[2] if row[4] == "torso" else row[3]]
		var of: Array = (crowd.get("npcs") as Array).filter(func(o: Dictionary) -> bool: return o["body"] == row[0] and int(o["age"] if o.get("age") != null else 0) == row[1])
		if of.is_empty():
			print("SKIP  ", who, ": no child can be drawn in this checkout, a grown one stands in")
			continue
		var fig: KCharFigure = of[0]["fig"]
		_strip(fig, {"torso": row[2], "legs": row[3]})
		var there := true
		for slot: String in ["torso", "legs"]:
			var it: Variant = KChar.item(fig.record, fig.kit, slot)
			there = there and it != null and FileAccess.file_exists("%s/%s" % [fig.dir, it["glb"]])
		if not there:
			print("SKIP  ", who, ": a piece of it is not in this checkout")
			_strip(fig)
			continue
		seen += 1
		var worn: Array[MeshInstance3D] = []
		for mi: MeshInstance3D in fig._live.values():
			var part: Dictionary = mi.get_meta("part") if mi.has_meta("part") else {}
			if mi.visible and part.get("role") == "armour" and String(part.get("slot", "")) == row[4]:
				worn.append(mi)
		for clip: String in CLIPS:
			for range_: String in ["near", "light"]:
				_run(RANGES[range_], "idle", UP, false)
				var down := _hem_goes(fig, range_, clip, 60, worn)
				var tri := Lap.held(fig, worn)
				var low := INF
				for p in tri:
					low = minf(low, (fig.skeleton.global_transform * p).y)
				var c := Lap.covered(fig, tri, ON * fig.size)
				ok("%s, %s, %s: it lies on the legs and the ground" % [who, clip, range_], low >= CLOTH * fig.size and c >= Lap.cover_of(row[3] if row[4] == "legs" else row[2]),
					"%.0f mm over the ground at the lowest, on %d %% of the thighs" % [low * 1000.0, roundi(c * 100.0)])
				var again := _hem_goes(fig, range_, "idle", 45, worn)
				var most := maxf(down.x, again.x)
				low = minf(down.y, again.y)
				ok("%s, %s, %s: it goes down and up with the one who wears it" % [who, clip, range_], most <= HEM and low >= CLOTH * fig.size,
					"its hem goes %.0f mm at most in a step, and it is %.0f mm over the ground at the lowest" % [most * 1000.0, low * 1000.0])
		_strip(fig)
	if seen == 0:
		print("SKIP  no garment of the row is in this checkout")


## run through a change of clip -> the furthest a hem goes in a step, and how high over the ground the lowest of the garment is
func _hem_goes(fig: KCharFigure, range_: String, clip: String, steps: int, worn: Array[MeshInstance3D]) -> Vector2:
	var most := 0.0
	var low := INF
	var was := PackedVector3Array()
	for k in steps:
		_run(RANGES[range_], clip, 0.0, clip != "idle")
		fig.skeleton.force_update_all_bone_transforms()
		var now := PackedVector3Array()
		for c: Dictionary in fig._cloth.values():
			for ch: Dictionary in c["chains"] if c["on"] else []:
				now.append(fig.skeleton.get_bone_global_pose((ch["bones"] as Array)[-1]).origin)
		if k > 0:                            # (the crowd takes a new clip up to 0.4 s in at once)
			most = maxf(most, _apart(was, now))
		was = now
		if k % 3 == 0 and k < 30:
			for p in Lap.held(fig, worn):
				low = minf(low, (fig.skeleton.global_transform * p).y)
	return Vector2(most, low)


func _rests(who: String, g: Dictionary, size: float) -> void:
	var good: bool = g["seat"].x >= SEAT[0] * size and g["seat"].y <= SEAT[1] * size
	for leg: String in ["left leg", "right leg"]:
		good = good and g[leg].x >= LEG[0] * size and g[leg].y <= LEG[1] * size
	var said := PackedStringArray()
	for part: String in ["seat", "left leg", "right leg", "left arm", "right arm"]:
		said.append(part + (" %.0f" % (g[part].x * 1000.0) if g[part].y - g[part].x < 0.002 else " %.0f to %.0f" % [g[part].x * 1000.0, g[part].y * 1000.0]))
	ok(who + ": sits on the ground", good and g["left arm"].x >= ARM and g["right arm"].x >= ARM, ", ".join(said) + " mm over it")


# ---- measures

## for a town's own test, of one of its crowd who sits on the ground, as it is drawn: how high its hips are over the ground it
## sits on, in its own size, and how many degrees it leans from that ground
static func seat_of(e: Dictionary) -> Vector2:
	var fig: KCharFigure = e["fig"]
	var at: Node3D = e["far_mesh"] if bool(e.get("far_on", false)) else fig.skeleton
	var sk: Skeleton3D = at.get_node((at as MeshInstance3D).skeleton) if at is MeshInstance3D else at
	var on: Vector3 = e.get("ground_up", Vector3.UP)
	var hips := at.global_transform * sk.get_bone_global_pose(sk.find_bone("Hips")).origin
	return Vector2((hips - (e["actor"] as Node3D).global_position).dot(on) / fig.size, rad_to_deg(at.global_basis.y.normalized().angle_to(on)))


## the meshes that are drawn of one of the crowd: its body's, or its far one
func _shown(e: Dictionary) -> Array:
	if bool(e.get("far_on", false)):
		return [e["far_mesh"]]
	return (e["fig"] as KCharFigure)._live.values().filter(func(mi: MeshInstance3D) -> bool:
		return mi.visible and mi.has_meta("part") and String((mi.get_meta("part") as Dictionary).get("role", "")) == "base")


## some joints of the pose it is drawn in, from its place (none named: those of _joints)
func _joints_of(e: Dictionary, names: Array) -> PackedVector3Array:
	var mi: MeshInstance3D = _shown(e)[0]
	var sk := mi.get_node(mi.skeleton) as Skeleton3D
	sk.force_update_all_bone_transforms()
	var home := (e["actor"] as Node3D).global_transform.affine_inverse() * mi.global_transform
	var out := PackedVector3Array()
	for n: String in names if not names.is_empty() else ["Head", "Hips", "Spine2", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot"]:
		out.append(home * sk.get_bone_global_pose(sk.find_bone(n)).origin)
	return out


## part -> how far its lowest skin is over the ground (twice, for the least and the most); "seat": the trunk with the buttocks
func _over(e: Dictionary) -> Dictionary:
	var fig: KCharFigure = e["fig"]
	var low := {}
	for mi: MeshInstance3D in _shown(e):
		var sk := mi.get_node(mi.skeleton) as Skeleton3D
		sk.force_update_all_bone_transforms()
		var at := mi.global_transform
		var hip := [at * sk.get_bone_global_pose(sk.find_bone("LeftUpLeg")).origin, at * sk.get_bone_global_pose(sk.find_bone("RightUpLeg")).origin]
		var M: Array[Transform3D] = []
		for k in mi.skin.get_bind_count():
			M.append(at * sk.get_bone_global_pose(mi.skin.get_bind_bone(k)) * mi.skin.get_bind_pose(k))
		if not _picks.has(mi):
			_picks[mi] = _pick(mi, fig.skeleton)
		for s: Array in _picks[mi]:
			var verts: PackedVector3Array = s[0]
			var bones: PackedInt32Array = s[1]
			var weights: PackedFloat32Array = s[2]
			var parts: PackedStringArray = s[3]
			var per := bones.size() / verts.size()
			for i in verts.size():
				var p := Vector3.ZERO
				for q in range(i * per, i * per + per):
					if weights[q] > 0.0:
						p += weights[q] * (M[bones[q]] * verts[i])
				var h := p.dot(up.normalized())
				low[parts[i]] = minf(low.get(parts[i], INF), h)
				if parts[i] == "trunk" or parts[i].ends_with("leg") and minf(p.distance_to(hip[0]), p.distance_to(hip[1])) < 0.17 * fig.size:
					low["seat"] = minf(low.get("seat", INF), h)
	for part: String in low:
		low[part] = Vector2.ONE * float(low[part])
	return low


## every fourth vertex of a mesh, by its surfaces: [places, joints, weights, the parts of the body they are on]
func _pick(mi: MeshInstance3D, sk: Skeleton3D) -> Array:
	var out := []
	for s in mi.mesh.get_surface_count():
		var a := mi.mesh.surface_get_arrays(s)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var bones: PackedInt32Array = a[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
		var per := bones.size() / v.size()
		var row := [PackedVector3Array(), PackedInt32Array(), PackedFloat32Array(), PackedStringArray()]
		for i in range(0, v.size(), 1 if v.size() < 4000 else 4):
			var best := i * per
			for q in range(i * per, i * per + per):
				if weights[q] > weights[best]:
					best = q
			var part := _part(sk, mi.skin.get_bind_bone(bones[best]))
			if part == "":
				continue
			row[0].append(v[i])
			row[1].append_array(bones.slice(i * per, i * per + per))
			row[2].append_array(weights.slice(i * per, i * per + per))
			row[3].append(part)
		if not row[0].is_empty():
			out.append(row)
	return out
