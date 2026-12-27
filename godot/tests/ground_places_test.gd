extends SceneTree
## Whoever the game sits down where there is no seat sits on what is there. Each such place is taken through its own code to its own people, and the
## underside of the body (the lowest skin of the buttocks and the thighs, as the pose and the build have it) is measured over what is drawn there:
##   band        a camp's households by day, in the shade of their tents (krator/bands/band_people.gd)
##   skyroost    every meal, the packed lunch in the fields with them, the elders in council, the evening's company (skyroost/sk_town.gd)
##   skywatch    the porters with nothing to carry, by the dock door (skywatch/sw_sim_layer.gd)
##   activities  the nine of activities.json that sit on the ground, by the table's own choice of a clip where no furniture is known
## (tests/character/ground_sitters_test.gd has the clips themselves on every build of body, and the captives in the cage and the cell.)
## In each place there is to be a man and a woman at least, and each place has its negative: the same one there in a chair's clip, which is to be found
## at fault. Nor is a group to look copied: who sits still does not sit just as the one beside them, and who does as another there does is at another
## moment of it. And nobody sits in something that stands there: a limb of the tree, a strut, the foot of a stair.
##   python tools/harness.py lock --lane auto --stall 60 --desc places -- godot --headless --path godot --script res://tests/ground_places_test.gd
## One part or more alone, so that they can run side by side: -- --only=band,skyroost
## Needs the characters' pieces (data/characters/pieces/mpfb_male, mpfb_female); without them it fails, for nothing is measured.
const Bands := preload("res://krator/catch_bowl_bands.gd")
const SkLayout := preload("res://skyroost/sk_layout.gd")
const SkGround := preload("res://skyroost/sk_ground.gd")
const SkTree := preload("res://skyroost/sk_tree.gd")
const SkSites := preload("res://skyroost/sk_sites.gd")
const SkTown := preload("res://skyroost/sk_town.gd")

const PARTS := ["band", "skyroost", "skywatch", "activities"]
const NINE := ["REST", "DEBATE", "LODGE", "CAMP", "STUDY", "WORSHIP", "MOURN", "JAIL", "MEND_NETS"]
const CHAIR := "ual_sit_talk"                # what somebody plays on a chair
# the skin of each part of the body by the bones it hangs on, and how low the lowest of it may be over the ground, and how high (cm)
const UNDER := {"seat": ["Hips", "LeftUpLeg", "RightUpLeg"], "shin": ["LeftLeg", "RightLeg"], "foot": ["LeftFoot", "LeftToeBase", "RightFoot", "RightToeBase"]}
const LOW_HIGH := {"seat": [-3.0, 4.0], "shin": [-3.0, 6.0], "foot": [-3.0, 6.0]}
const IN_THE_AIR := 20.0                     # cm: what a chair's clip has under it here at the least
const SETTLE := 14                           # tenths of a second, for one clip to give way to the next
const NEAR := 6.0                            # metres: measured from no further off than this, as the crowd poses those near the eye
const BESIDE := 4.0                          # metres from one to the next at a meal, at the most
const STILL := ["sit_floor", "sit_crosslegged"]    # hardly anything moves in these: two at different moments of one look the same
const APART := 0.25                          # of a second from where one is in any other clip to where the next is in it

var bad := 0
var _skin := {}                              # Mesh -> what of it is measured
var _tri := {}                               # Mesh -> TriangleMesh


class StubHost extends Node3D:
	var minute := 0.0
	var sky_node: Node = null
	var grass: Node3D = null

	func height_at(x: float, z: float) -> float:
		return 200.0 + 8.0 * sin(x * 0.0011) + 6.0 * cos(z * 0.0009)


func ok(what: String, good: bool, more := "") -> void:
	print(("ok   " if good else "FAIL ") + what + ("  (%s)" % more if more != "" else ""))
	if not good:
		bad += 1


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var only := PackedStringArray(PARTS)
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.get_slice("=", 1).split(",")
	for i in 3:
		await process_frame                  # (a pose is not applied before the tree has run a frame)
	if not KratorSimCrowd.has_character_pieces():
		ok("the characters' pieces are in this checkout", false)
	else:
		if only.has("activities"):
			_activities()
		if only.has("band"):
			_band()
		if only.has("skyroost"):
			_skyroost()
		if only.has("skywatch"):
			await _skywatch()
	print("ground_places_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	quit(0 if bad == 0 else 1)


# ------------------------------------------------------------------------------------------------------------------
# Measuring

## of the body's own mesh, every third point of the parts that come to lie on the ground: [the part, the point, [bone, bind, weight] .., its shapes]
func _points(mi: MeshInstance3D, sk: Skeleton3D) -> Array:
	if _skin.has(mi.mesh):
		return _skin[mi.mesh]
	var out: Array = []
	var bones := PackedInt32Array()
	var part := PackedStringArray()
	for k in mi.skin.get_bind_count():
		bones.append(mi.skin.get_bind_bone(k) if mi.skin.get_bind_bone(k) >= 0 else sk.find_bone(mi.skin.get_bind_name(k)))
		part.append("")
		for p: String in UNDER:
			if String(sk.get_bone_name(bones[-1])) in UNDER[p]:
				part[-1] = p
	var whole: bool = (mi.mesh as ArrayMesh).blend_shape_mode == Mesh.BLEND_SHAPE_MODE_NORMALIZED
	for s in mi.mesh.get_surface_count():
		var a := mi.mesh.surface_get_arrays(s)
		var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var B: PackedInt32Array = a[Mesh.ARRAY_BONES]
		var W: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
		var per := B.size() / maxi(V.size(), 1)
		var made: Array = mi.mesh.surface_get_blend_shape_arrays(s) if mi.mesh.get_blend_shape_count() > 0 else []
		for i in range(0, V.size(), 3):
			var most := i * per
			for q in range(i * per, i * per + per):
				most = q if W[q] > W[most] else most
			if part[B[most]] == "" or W[most] <= 0.0:
				continue
			var on := []
			var all := 0.0
			for q in range(i * per, i * per + per):
				if W[q] > 0.0:
					on.append([bones[B[q]], B[q], W[q]])
					all += W[q]
			for o: Array in on:
				o[2] /= all
			var shapes := []
			for k in made.size():
				var to: Vector3 = (made[k][Mesh.ARRAY_VERTEX] as PackedVector3Array)[i]
				var d := to - V[i] if whole else to
				if d.length_squared() > 1e-8:
					shapes.append([k, d])
			out.append([part[B[most]], V[i], on, shapes])
	_skin[mi.mesh] = out
	return out


## the lowest of each part over the ground (cm); `ground` has the height of it under a point
func _lowest(fig: KCharFigure, ground: Callable) -> Dictionary:
	var sk := fig.skeleton
	var out := {}
	for p: String in UNDER:
		out[p] = INF
	for mi: MeshInstance3D in sk.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null or mi.skin == null or not mi.has_meta("part") or mi.get_meta("part")["role"] != "base":
			continue
		var at: Array[Transform3D] = []
		for k in mi.skin.get_bind_count():
			var b := mi.skin.get_bind_bone(k) if mi.skin.get_bind_bone(k) >= 0 else sk.find_bone(mi.skin.get_bind_name(k))
			at.append(sk.global_transform * sk.get_bone_global_pose(b) * mi.skin.get_bind_pose(k))
		for pt: Array in _points(mi, sk):
			var v: Vector3 = pt[1]
			for sh: Array in pt[3]:
				v += (sh[1] as Vector3) * mi.get_blend_shape_value(sh[0])
			var is_at := Vector3.ZERO
			for o: Array in pt[2]:
				is_at += (at[o[1]] * v) * float(o[2])
			out[pt[0]] = minf(out[pt[0]], (is_at.y - float(ground.call(is_at))) * 100.0)
	return out


## what is amiss with those lows, in words; "" when it sits on the ground
func _amiss(low: Dictionary) -> String:
	var off := PackedStringArray()
	for p: String in UNDER:
		if low[p] < LOW_HIGH[p][0] or low[p] > LOW_HIGH[p][1]:
			off.append("%s %+.0f cm" % [p, low[p]])
	return ", ".join(off)


## the meshes drawn under these nodes, each with its box in the world
func _drawn(nodes: Array) -> Array:
	var out: Array = []
	for n: Node in nodes:
		for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			if mi.mesh != null and mi.is_visible_in_tree():
				out.append([mi, mi.global_transform * mi.get_aabb()])
	return out


## how high the drawn meshes come under `from`; NAN where there is nothing
func _top_under(drawn: Array, from: Vector3) -> float:
	var top := NAN
	for d: Array in drawn:
		var box: AABB = d[1]
		if from.x < box.position.x or from.x > box.end.x or from.z < box.position.z or from.z > box.end.z or box.position.y > from.y:
			continue
		var mi: MeshInstance3D = d[0]
		if not _tri.has(mi.mesh):
			_tri[mi.mesh] = mi.mesh.generate_triangle_mesh()
		if _tri[mi.mesh] == null:
			continue
		var inv := mi.global_transform.affine_inverse()
		var hit: Dictionary = (_tri[mi.mesh] as TriangleMesh).intersect_ray(inv * from, (inv.basis * Vector3.DOWN).normalized())
		if not hit.is_empty():
			var y := (mi.global_transform * (hit["position"] as Vector3)).y
			top = y if is_nan(top) else maxf(top, y)
	return top


## the ground as it is drawn round somebody at `at`: as high as most of five looks straight down from a chair's height have it (a strut that comes
## through a deck there is not the deck), and sloping where it does so from one side to the other
func _ground_at(drawn: Array, at: Vector3) -> Callable:
	const R := 0.35
	var from := at + Vector3.UP * 0.45
	var h := []
	for d: Vector3 in [Vector3.ZERO, Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
		h.append(_top_under(drawn, from + d * R))
	var seen := h.filter(func(y: float) -> bool: return not is_nan(y))
	seen.sort()
	var y: float = seen[seen.size() / 2] if not seen.is_empty() else NAN
	var slope := func(a: float, b: float) -> float: return (b - a) / (2.0 * R) if absf((a + b) * 0.5 - y) < 0.03 else 0.0
	var gx: float = slope.call(h[1], h[2])
	var gz: float = slope.call(h[3], h[4])
	return func(p: Vector3) -> float: return y + gx * (p.x - at.x) + gz * (p.z - at.z)


## what stands in the place of somebody who sits at `at`, in words: whatever is drawn there that comes up over the ground, as far as the chin
func _in_place(drawn: Array, at: Vector3, ground: Callable) -> String:
	var up := 0.0
	for k in 7:
		var p := at if k == 0 else at + Vector3(cos(k * PI / 3.0), 0.0, sin(k * PI / 3.0)) * 0.25
		var y := _top_under(drawn, p + Vector3.UP * 0.95)
		up = up if is_nan(y) else maxf(up, y - float(ground.call(p)))
	return "sits in something %.0f cm high" % (up * 100.0) if up > 0.1 else ""


## what goes through somebody, from the hips to the crown, by its name; "" when nothing does. (Skywatch draws its masonry in batches, and of a MultiMesh
## a headless run keeps nothing: so it is asked of the colliders, of which the people too have one each, to be clicked on)
func _runs_through(fig: KCharFigure) -> String:
	var sk := fig.skeleton
	var hips := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Hips")).origin
	var head := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Head")).origin
	var up := (head - hips).normalized()
	var trunk := CapsuleShape3D.new()
	trunk.radius = 0.12
	trunk.height = hips.distance_to(head) + 0.2              # (the head's bone is at the top of the neck)
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = trunk
	q.transform = Transform3D(Basis(Quaternion(Vector3.UP, up)), hips + up * trunk.height * 0.5)
	for hit: Dictionary in fig.get_world_3d().direct_space_state.intersect_shape(q, 16):
		if not _is_somebody(hit["collider"]):
			var named := Array(String((hit["collider"] as Node).get_path()).split("/")).filter(func(s: String) -> bool: return s != "Col" and not s.begins_with("@"))
			return String(named[-1])
	return ""


## some who sit, measured: how many, men and women, and the range of the lowest of each part, and whoever is not on the ground
class Sat:
	var n := 0
	var men := 0
	var women := 0
	var off := PackedStringArray()
	var from_to := {}
	var clips := {}

	func add(fig: KCharFigure, clip: String, low: Dictionary, amiss: String, who: String) -> void:
		n += 1
		men += 1 if String(fig.body) == "mpfb_male" else 0
		women += 1 if String(fig.body) == "mpfb_female" else 0
		clips[clip] = int(clips.get(clip, 0)) + 1
		for p: String in low:
			var r: Array = from_to.get(p, [INF, -INF])
			from_to[p] = [minf(r[0], low[p]), maxf(r[1], low[p])]
		if amiss != "":
			off.append("%s, %s: %s" % [who, clip, amiss])

	func said() -> String:
		var parts := PackedStringArray()
		for p: String in from_to:
			parts.append("%s %+.1f to %+.1f cm" % [p, from_to[p][0], from_to[p][1]])
		var played := PackedStringArray()
		for c: String in clips:
			played.append("%d %s" % [clips[c], c])
		var wrong := "%d OFF IT, as %s; " % [off.size(), "; ".join(off.slice(0, 3))] if not off.is_empty() else ""
		return wrong + ", ".join(parts) + "; " + ", ".join(played)


func _judge(where: String, s: Sat, least: int) -> void:
	ok("%s: %d men and %d women sit on the ground" % [where, s.men, s.women], s.n >= least and s.men > 0 and s.women > 0 and s.off.is_empty(), s.said())


## the same one there in a chair's clip
func _negative(where: String, fig: KCharFigure, ground: Callable) -> void:
	fig.play(CHAIR)
	for k in SETTLE:
		fig._process(0.1)
	var low := _lowest(fig, ground)
	ok("... and in a chair's clip %s is found in the air there" % where, low["seat"] > IN_THE_AIR, "%.0f cm up" % low["seat"])


## of those of `figs` who are within BESIDE of each other, one of them sat down: [how many pairs, how many sit still in the same clip as whoever is
## next to them, and of all pairs in the same moving clip the least time from the moment one is at to the other's]; added to `so_far`
func _alike(figs: Array, so_far := [0, 0, INF]) -> Array:
	var out := so_far.duplicate()
	for i in figs.size():
		var a: AnimationPlayer = figs[i].player
		if not a.current_animation.contains("sit"):
			continue
		var next := -1
		for j in figs.size():
			if j == i or _between(figs[i], figs[j]) > BESIDE:
				continue
			if next < 0 or _between(figs[i], figs[j]) < _between(figs[i], figs[next]):
				next = j
			var b: AnimationPlayer = figs[j].player
			out[0] += 1 if j > i or not b.current_animation.contains("sit") else 0
			if b.current_animation == a.current_animation and not a.current_animation in STILL:
				var d := fposmod(a.current_animation_position - b.current_animation_position, a.current_animation_length)
				out[2] = minf(out[2], minf(d, a.current_animation_length - d))
		out[1] += 1 if next >= 0 and a.current_animation in STILL and figs[next].player.current_animation == a.current_animation else 0
	return out


func _between(a: KCharFigure, b: KCharFigure) -> float:
	return a.global_position.distance_to(b.global_position)


## as they have just sat down (from then on each goes through it at a pace of their own)
func _judge_group(where: String, got: Array) -> void:
	ok("%s: nobody there looks copied from the one beside them" % where, got[0] > 0 and got[1] == 0 and got[2] >= APART,
		"%d pairs within %.0f m, %d of them sit still alike%s" % [got[0], BESIDE, got[1], "" if got[2] == INF else ", those who do the same thing %.1f s from each other in it at the least" % got[2]])


# ------------------------------------------------------------------------------------------------------------------
# A band's households by day, in the shade of their tents

func _band() -> void:
	var host := StubHost.new()
	root.add_child(host)
	var cam := Camera3D.new()
	host.add_child(cam)
	var B: Node3D = Bands.new()
	host.add_child(B)
	B.set_process(false)
	B.call("bind", host, cam)
	var people: Node3D = B.get("people")
	var crowd: Node3D = people.get("crowd")
	crowd.set_process(false)
	# (the stub's ground is not drawn, and the tents, the kits', stand on it: measured over the ground's height)
	var ground := func(p: Vector3) -> float: return host.height_at(p.x, p.z)
	var b: Dictionary = (B.get("bands") as Array)[0]
	var t := 30.0 * 1440.0 + 12.5 * 60.0
	var s: Dictionary = B.call("op_at", b, t)
	var prog: Dictionary = B.call("tent_progress", b, s)
	var list: Array = people.call("actors", b, s, prog)
	crowd.call("_ensure_peoples")
	crowd.call("_spawn_next_batch", list.size())
	var npcs: Array = crowd.get("npcs")
	var seen := {}
	var sat := Sat.new()
	var one: KCharFigure = null
	var middle := Vector3.ZERO
	for a: Dictionary in list:
		middle += Vector3(a["pos"].x, host.height_at(a["pos"].x, a["pos"].y) + 1.6, a["pos"].y) / list.size()
	people.call("step", 0.1, middle, b, s, prog)
	var all := []
	for i: int in people.get("_slots"):
		if not bool(npcs[i]["moving"]):
			all.append(npcs[i]["fig"])
	_judge_group("a camp's households at noon", _alike(all))
	for a: Dictionary in list:
		if seen.has(a["id"]) or not String(a.get("clip", "")).begins_with("sit"):
			continue
		var eye := Vector3(a["pos"].x + 1.0, host.height_at(a["pos"].x, a["pos"].y) + 1.6, a["pos"].y + 1.0)
		for k in SETTLE:
			people.call("step", 0.1, eye, b, s, prog)
		var slots: Dictionary = people.get("_slots")
		for i: int in slots:
			var e: Dictionary = npcs[i]
			if seen.has(slots[i]) or not String(e["idle_clip"]).begins_with("sit") or bool(e["moving"]) or (e["world_pos"] as Vector3).distance_to(eye) > NEAR:
				continue
			seen[slots[i]] = true
			one = e["fig"]
			var low := _lowest(one, ground)
			sat.add(one, String(e["idle_clip"]), low, _amiss(low), "one")
	_judge("a camp's households at noon", sat, 8)
	if one != null:
		_negative("one of them", one, ground)
	host.queue_free()


# ------------------------------------------------------------------------------------------------------------------
# Skyroost

func _skyroost() -> void:
	var L := SkLayout.new()
	var world := Node3D.new()
	root.add_child(world)
	var G := SkGround.new(L)
	G.build(world)
	var T := SkTree.new(L.site("tree"))
	T.build(world)
	var S := SkSites.new(L, G)
	S.build(world)
	var drawn := _drawn([world])
	var town := SkTown.new()
	town.setup(L, G, T, S)
	root.add_child(town)
	town.set_process(false)
	(town.crowd as Node).set_process(false)
	var eats := func(p: Dictionary) -> bool: return String(p["act"]) == "eat"
	for when: Array in [["breakfast at Skyroost", 6.4, eats, 40], ["the packed lunch, and the others', at Skyroost", 12.3, eats, 40], ["supper at Skyroost", 18.4, eats, 40],
			["Skyroost's elders in council", 8.5, func(p: Dictionary) -> bool: return String(p["role"]) == "elder" and String(p["act"]) == "work", 0],
			["the evening's company at Skyroost", 19.1, func(p: Dictionary) -> bool: return String(p["act"]) == "company" and String(p["clip"]) != "ual_talk", 20]]:
		var npcs: Array = (town.crowd as Node).get("npcs")
		var sat := Sat.new()
		var done := {}
		var one := -1
		var over := Callable()
		town.warp(when[1])
		if when[1] in [6.4, 18.4, 19.1]:
			var got := [0, 0, INF]
			# (seen from the middle of the hearth's deck, of the council's, and of the farm's floor)
			for at: Vector3 in [Vector3(T.base.x, T.decks[1]["y"], T.base.z), Vector3(T.base.x, T.decks[2]["y"], T.base.z), S.farm_floor]:
				var there := []
				for k in 3:
					town.step(0.1, when[1], at + Vector3.UP * 1.5)
				for i in town.people.size():
					if String(town.people[i]["act"]) in ["eat", "company"] and (town.people[i]["pos"] as Vector3).distance_to(at) < 16.0:
						there.append(npcs[i]["fig"])
				got = _alike(there, got)
			_judge_group(when[0], got)
		for i in town.people.size():
			if done.has(i) or not bool(when[2].call(town.people[i])):
				continue
			var eye: Vector3 = (town.people[i]["pos"] as Vector3) + Vector3(0.0, 1.2, 0.0)
			for k in SETTLE:
				town.step(0.1, when[1], eye)
			for j in town.people.size():
				var p: Dictionary = town.people[j]
				if done.has(j) or not bool(when[2].call(p)) or (p["pos"] as Vector3).distance_to(eye) > NEAR:
					continue
				var fig: KCharFigure = npcs[j]["fig"]
				done[j] = true
				var ground := _ground_at(drawn, fig.global_position)
				var low := _lowest(fig, ground)
				sat.add(fig, String(p["clip"]), low, _amiss(low) + _in_place(drawn, fig.global_position, ground), String(p["role"]))
				one = j
				over = ground
		if int(when[3]) > 0:
			_judge(when[0], sat, when[3])
		else:                                        # (four elders, whoever they are)
			ok("%s: all %d sit on the deck" % [when[0], sat.n], sat.n == 4 and sat.off.is_empty(), sat.said())
		if one >= 0 and when[1] in [12.3, 18.4]:
			_negative("one of them", npcs[one]["fig"], over)
			npcs[one]["playing_clip"] = ""               # (the crowd has it sit down again)
	town.queue_free()
	world.queue_free()


# ------------------------------------------------------------------------------------------------------------------
# Skywatch's porters with nothing to carry

func _skywatch() -> void:
	var sw: Node3D = (load("res://skywatch.tscn") as PackedScene).instantiate()
	root.add_child(sw)
	for i in 8:
		await physics_frame
	var sim: Node3D = sw.get("sim_layer")
	var crowd: KratorSimCrowd = sim.get("sim_crowd")
	sw.set("clock_rate", 0.0)
	crowd.flush_spawns()
	# by eleven in the morning the dock's stock is carried up, and the porters wait by its door
	sim.call("jump_to_clock", 45.0, 6.0)
	for i in 20:
		sim.call("step_minutes", 15.0)
	var eye: Vector3 = sim.get("PORTER_REST_AT") + Vector3.UP * 1.4
	sim.call("_update_embodiment", eye, 0.1, true)
	for k in SETTLE:
		sim.call("_update_embodiment", eye, 0.1, false)
	var drawn := _drawn([sw]).filter(func(d: Array) -> bool: return (d[1] as AABB).grow(3.0).has_point(eye) and not _is_somebody(d[0]))
	var slot: Dictionary = sim.get("_citizen_to_slot")
	var sat := Sat.new()
	var up := 0
	var within := PackedStringArray()
	var one: KCharFigure = null
	var over := Callable()
	for ci: int in (sim.call("_porters") as Array):
		var c: Dictionary = (sim.get("citizens") as Array)[ci]
		if str(c.get("porter_state", "")) != "rest" or str(c["act"]) != "WORK" or bool(c["moving"]) or bool(c["hidden"]) or not slot.has(ci):
			continue
		var e: Dictionary = crowd.npcs[int(slot[ci])]
		var what := _runs_through(e["fig"])
		if what != "":
			within.append("%s, %s" % [e["idle_clip"], what])
		if not String(e["idle_clip"]).begins_with("sit"):
			up += 1
			continue
		one = e["fig"]
		over = _ground_at(drawn, one.global_position)
		var low := _lowest(one, over)
		sat.add(one, String(e["idle_clip"]), low, _amiss(low) + _in_place(drawn, one.global_position, over), "a porter")
	_judge("Skywatch's porters by the dock door", sat, 2)
	ok("... and others of them stand there", up > 0, str(up))
	ok("... and nothing runs through any of them, sitting or standing", within.is_empty(), "through %d of them: %s" % [within.size(), "; ".join(within)] if not within.is_empty() else "")
	if one != null:
		_negative("one of them", one, over)
		one.global_position = Vector3(-8.3, 4.64, 86.0)
		ok("... and at the foot of the terraces' stair they are found to be in it", _runs_through(one) != "", _runs_through(one))
	sw.queue_free()


func _is_somebody(n: Node) -> bool:
	while n != null:
		if n is KCharFigure or n is KratorSimCrowd:
			return true
		n = n.get_parent()
	return false


# ------------------------------------------------------------------------------------------------------------------
# The activities, where nothing is known of any furniture

func _activities() -> void:
	var table: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters/activities.json"))
	var clips := {}
	var by := PackedStringArray()
	var never := PackedStringArray()
	for act: String in NINE:
		var its := {}
		for seed_i in 60:
			var clip := String(KChar.activity(table, act, {"seed": seed_i})["clip"])
			if clip.begins_with("sit_floor") or clip == "sit_crosslegged":
				its[clip] = true
				clips[clip] = true
		by.append("%s %s" % [act, " or ".join(PackedStringArray(its.keys()))])
		if its.is_empty():
			never.append(act)
	ok("each of the nine activities sits on the ground at times", never.is_empty(), "never: " + ", ".join(never) if not never.is_empty() else "; ".join(by))
	var ground := func(_p: Vector3) -> float: return 0.0
	var sat := Sat.new()
	for body: String in ["male", "female"]:
		var fig: KCharFigure = KratorSimCrowd.create_cached_figure("mpfb_" + body)
		fig.ready.connect(fig.set_process.bind(false), CONNECT_ONE_SHOT)
		root.add_child(fig)
		fig.apply(KChar.blank(fig.kit))
		for clip: String in clips:
			fig.play(clip)
			for k in SETTLE:
				fig.step_crowd_lod(0.1, true)
			var low := _lowest(fig, ground)
			sat.add(fig, clip, low, _amiss(low), "a man" if body == "male" else "a woman")
		if body == "female":
			_judge("the nine activities, with no furniture", sat, 2)
			_negative("she", fig, ground)
		fig.queue_free()
