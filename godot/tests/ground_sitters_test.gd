extends SceneTree
## Those who sit on the ground have their hips on it: each place in the game that seats people with nothing under them,
## taken through its own code to its own figures, the hips measured over the highest thing drawn under them. Headless:
##   python tools/harness.py lock --desc "ground sitters" --lane auto --stall 60 -- <godot> --headless --path godot -s res://tests/ground_sitters_test.gd
## A band's household in the tent's shade (krator/bands/band_people.gd); a captive in the cage and in the cell, out cold and
## come to (krator/party/kcaptives.gd); every meal in Skyroost, the packed lunches in the fields and on the bunds among them,
## its elders in council and those who sit in the evening's company (skyroost/sk_town.gd); Skywatch's porters at rest; the
## activities that name no furniture (activities.json); a crowd's children, whose hips go down as far as their legs are long.
## Every measured place has its negative: the same figure in the same place with the clip it used to play, `sit_floor`, whose
## label says cross-legged, or `ual_sit_talk`: both have the hips at a stool's height (0.61 m on the man, 0.51 m on the woman).
## One part alone, so that two can run side by side: -- --only=skyroost (or band,captives,children; the clips named are always checked).
## SKIP for the figures where the character pieces are not in this checkout (git-ignored); the clips named are checked anyway.
const Bands := preload("res://krator/catch_bowl_bands.gd")
const KCaptives := preload("res://krator/party/kcaptives.gd")
const SkLayout := preload("res://skyroost/sk_layout.gd")
const SkGround := preload("res://skyroost/sk_ground.gd")
const SkTree := preload("res://skyroost/sk_tree.gd")
const SkSites := preload("res://skyroost/sk_sites.gd")
const SkTown := preload("res://skyroost/sk_town.gd")
const SwSim := preload("res://skywatch/sw_sim_layer.gd")

const DIR := "res://data/characters"
const STOOL := "sit_floor"
const STOOL_TALK := "ual_sit_talk"
const ON_IT := Vector2(0.05, 0.26)      # the hips' joint over what is under them, sat down on it (it is some 0.1 m inside the body)
const OFF_IT := 0.42                    # and at a stool's height: the air under a sitter
const SETTLE := 14                      # tenths of a second, for the crossfade from the clip before to run out

var passes := 0
var fails := 0
var _tri := {}                          # Mesh -> TriangleMesh


class StubHost:
	extends Node3D
	var minute := 0.0
	var sky_node: Node = null
	var grass: Node3D = null

	func height_at(x: float, z: float) -> float:
		return 200.0 + 8.0 * sin(x * 0.0011) + 6.0 * cos(z * 0.0009)


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var only := PackedStringArray(["children", "band", "captives", "skyroost"])
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.get_slice("=", 1).split(",")
	for i in 3:
		await process_frame                  # (a pose is not applied before the tree has run a frame)
	_tables()
	if not KratorSimCrowd.has_character_pieces():
		print("SKIP  the hips: no character pieces in this checkout")
	else:
		if only.has("children"):
			_children()
		if only.has("band"):
			_band()
		if only.has("captives"):
			await _captives()
		if only.has("skyroost"):
			_skyroost()
	print("ground_sitters_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


# ------------------------------------------------------------------------------------------------------------------
# Measuring

func _hips(fig: KCharFigure) -> Vector3:
	return fig.skeleton.global_transform * fig.skeleton.get_bone_global_pose(fig.skeleton.find_bone("Hips")).origin


## the meshes drawn under these nodes, each with its box in the world
func _drawn(nodes: Array) -> Array:
	var out: Array = []
	for n: Node in nodes:
		for v: Node in n.find_children("*", "MeshInstance3D", true, false):
			var mi := v as MeshInstance3D
			if mi.mesh != null and mi.is_visible_in_tree():
				out.append([mi, mi.global_transform * mi.get_aabb()])
	return out


## where a ray first meets the drawn meshes: metres along it, INF for nothing
func _ray(drawn: Array, from: Vector3, dir: Vector3) -> float:
	var best := INF
	for d: Array in drawn:
		if (d[1] as AABB).grow(0.01).intersects_ray(from, dir) == null:
			continue
		var mi: MeshInstance3D = d[0]
		if not _tri.has(mi.mesh):
			_tri[mi.mesh] = mi.mesh.generate_triangle_mesh()
		var tm: TriangleMesh = _tri[mi.mesh]
		if tm == null:
			continue
		var inv := mi.global_transform.affine_inverse()
		var hit := tm.intersect_ray(inv * from, (inv.basis * dir).normalized())
		if not hit.is_empty():
			best = minf(best, (mi.global_transform * (hit["position"] as Vector3)).distance_to(from))
	return best


static func _sat(h: float) -> bool:
	return h > ON_IT.x and h < ON_IT.y


## the figure's hips over the drawn meshes with the stool-height clip in the place of its own: the negative of its check
func _neg(fig: KCharFigure, drawn: Array, clip := STOOL) -> float:
	fig.play(clip)
	for k in SETTLE:
		fig._process(0.1)
	return _ray(drawn, _hips(fig), Vector3.DOWN)


# ------------------------------------------------------------------------------------------------------------------
# What needs no figure: the clips each place names

func _tables() -> void:
	var held: Array = []
	for kind: String in KCaptives.KINDS:
		if str((KCaptives.KINDS[kind] as Dictionary)["hold"]) == "sit":
			held.append(kind)
	ok("captives sit on the floor of %s in %s" % [" and ".join(held), KCaptives.SIT_CLIP], KCaptives.SIT_CLIP != STOOL and held.has("cage") and held.has("cell"))
	var sk: Array = [SkTown.GROUND_SIT, SkTown.GROUND_TALK]
	for r: Dictionary in SkTown.ROLES:
		sk.append_array(r["clips"])
	ok("Skyroost, with no seat drawn in it, eats sitting in %s and keeps company in %s, and no trade there works on a stool" % [SkTown.GROUND_SIT, SkTown.GROUND_TALK],
		not sk.has(STOOL) and not sk.has(STOOL_TALK))
	var rest: Array = []
	for i in 5:
		rest.append(SwSim._clip_for_citizen_activity({"role": "Dock Porter", "act": "WORK", "porter_state": "rest", "idx": i, "seed": i}))
	ok("Skywatch's porters at rest on the yard: none at a stool's height, some sitting, some standing (%s)" % ", ".join(rest),
		not rest.has(STOOL) and rest.has("sit_crosslegged") and rest.has("ual_talk"))
	# the activities: a base list is what is played with no furniture known; STUDY's others are read in a chair, at a desk
	var acts: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string(DIR + "/activities.json")) as Dictionary)["activities"]
	var stool: Array = []
	for act: String in acts:
		if acts[act] is Dictionary and ((acts[act] as Dictionary).get("clips", []) as Array).has(STOOL):
			stool.append(act)
	ok("of the activities only STUDY, at its desk, may still sit at a stool's height (%s)" % ", ".join(stool), stool == ["STUDY"])
	for act2: String in ["REST", "CAMP", "JAIL", "MOURN", "WORSHIP", "MEND_NETS", "LODGE", "DEBATE"]:
		if not ((acts[act2] as Dictionary)["clips"] as Array).has("sit_crosslegged"):
			ok("%s sits on the ground" % act2, false)


# ------------------------------------------------------------------------------------------------------------------
# A crowd's children (KCharFigure.apply, _ages). Their joints alone: whether their clothes are in this checkout does not matter

func _children() -> void:
	for body: String in ["mpfb_male", "mpfb_female"]:
		var at := PackedStringArray()
		var all := true
		var under := -INF
		for years: float in [4.0, 8.0, 12.0]:
			var fig := KratorSimCrowd.create_cached_figure(body)
			root.add_child(fig)
			var rec := KratorSimCrowd.build_child_record(5, fig.kit, "beast_riders", years)
			rec["armour"] = {}
			rec["hair"] = null
			fig.apply(rec)
			for clip: String in ["sit_crosslegged", "monk_debate_listen_seated"]:
				fig.play(clip)
				for k in SETTLE:
					fig.step_crowd_lod(0.1, false)
				var h := _hips(fig).y
				all = all and h > ON_IT.x * fig.size and h < ON_IT.y
				at.append("%.2f" % h)
			# with a grown one's drop
			fig.hips_k = 1.0
			fig.step_crowd_lod(0.1, false)
			under = maxf(under, _hips(fig).y)
			fig.queue_free()
		ok("%s of 4, 8 and 12 in a crowd sit cross-legged on the ground: hips %s m over it" % ["boys" if body == "mpfb_male" else "girls", ", ".join(at)], all)
		ok("negative: with the way a grown one's hips go down they are %.2f m under it and more" % -under, under < 0.0)


# ------------------------------------------------------------------------------------------------------------------
# A band's household by day, in the shade of its tent

func _band() -> void:
	var host := StubHost.new()
	root.add_child(host)
	var cam := Camera3D.new()
	host.add_child(cam)
	var B: Node3D = Bands.new()
	B.set_process(false)
	host.add_child(B)
	B.call("bind", host, cam)
	var people: Node3D = B.get("people")
	var crowd: Node3D = people.get("crowd")
	crowd.set_process(false)
	# its tents are the kits' (git-ignored) and the stub's ground is not drawn: the hips are measured over the ground's height
	var b: Dictionary = (B.get("bands") as Array)[0]
	var t := 30.0 * 1440.0 + 12.5 * 60.0
	var s: Dictionary = B.call("op_at", b, t)
	var prog: Dictionary = B.call("tent_progress", b, s)
	var list: Array = people.call("actors", b, s, prog)
	var sat := list.filter(func(a: Dictionary) -> bool: return String(a.get("clip", "")).begins_with("sit"))
	ok("at midday in the summer camp %d of the band's %d are sat down by their tents" % [sat.size(), list.size()], sat.size() >= 4)
	if sat.is_empty():
		host.queue_free()
		return
	crowd.call("_ensure_peoples")
	crowd.call("_spawn_next_batch", 16)
	var npcs: Array = crowd.get("npcs")
	var seen := {}
	var lo := INF
	var hi := -INF
	var off := 0
	var first: Dictionary = {}
	for a: Dictionary in sat:
		if seen.size() >= 12 or seen.has(a["id"]):
			continue
		var p: Vector2 = a["pos"]
		var eye := Vector3(p.x + 1.0, float(host.height_at(p.x, p.y)) + 1.6, p.y + 1.0)
		for k in SETTLE:
			people.call("step", 0.1, eye, b, s, prog)
		var slots: Dictionary = people.get("_slots")
		for i: int in slots:
			var e: Dictionary = npcs[i]
			if not String(e["idle_clip"]).begins_with("sit") or bool(e["moving"]) or seen.has(slots[i]):
				continue
			if (e["world_pos"] as Vector3).distance_to(eye) > 12.0:
				continue
			seen[slots[i]] = true
			var at := _hips(e["fig"])
			var h := at.y - float(host.height_at(at.x, at.z))
			lo = minf(lo, h)
			hi = maxf(hi, h)
			off += 0 if _sat(h) else 1
			if first.is_empty():
				first = e
	ok("a band's household in the tent's shade sits on the ground: %d of them, hips %.2f to %.2f m over it" % [seen.size(), lo, hi], seen.size() >= 4 and off == 0)
	var fig: KCharFigure = first["fig"]
	fig.play(STOOL)
	for k in SETTLE:
		fig._process(0.1)
	var hn := _hips(fig).y - float(host.height_at(_hips(fig).x, _hips(fig).z))
	ok("negative: with %s the same one sits on air, hips %.2f m up" % [STOOL, hn], hn > OFF_IT)
	host.queue_free()


# ------------------------------------------------------------------------------------------------------------------
# Captives in the cage and the cell

func _captives() -> void:
	var yard: Node3D = (load("res://party_yard.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(yard)
	for i in 4:
		await process_frame
	yard.set_process(false)
	var cap: Node = yard.get("captives")
	var ids: Dictionary = yard.get("ids")
	var step := func(seconds: float) -> void:
		for k in int(seconds / 0.05):
			for part: String in ["party", "combat", "law", "captives"]:
				if part == "party":
					yard.get(part).call("step", 0.05, Vector3.ZERO)
				else:
					yard.get(part).call("step", 0.05)
	var taken: Array = []
	for i in 4:
		var m: Node3D = yard.call("spawn", {"people": "dasri", "sex": "female" if i % 2 == 1 else "male", "skill": 0.4, "status": [], "stance": "hostile"},
			Vector3(-11.0 + 1.7 * float(i), 0.0, -5.0))
		if m != null:
			taken.append(m)
	if taken.size() < 4:
		print("SKIP  the captives: no one to take in this checkout")
		yard.queue_free()
		return
	step.call(0.5)
	for m: Node3D in taken:
		yard.call("knock_out", m, false)
	step.call(0.5)
	for i in 4:
		ok("%s is locked in the %s" % [str((taken[i] as Node3D).get("who")), "cage" if i == 0 else "cell"], bool(cap.call("bind", taken[i], str(ids["cage" if i == 0 else "cell"]))))
	for awake: bool in [false, true]:
		if awake:
			for m: Node3D in taken:
				((cap.get("fallen") as Dictionary)[m] as Dictionary)["wake_at"] = 0.0
			step.call(0.1 * SETTLE + 0.5)
		for i in 4:
			var m: Node3D = taken[i]
			var where := "cage" if i == 0 else "cell"
			var rec: Dictionary = (cap.get("captives") as Dictionary)[m]
			var node: Node3D = ((cap.get("restraints") as Dictionary)[str(ids[where])] as Dictionary)["node"]
			var drawn := _drawn([node])
			var fig: KCharFigure = m.get("fig")
			var h := _ray(drawn, _hips(fig), Vector3.DOWN)
			ok("%s in the %s sits on its floor: hips %.2f m over the boards or stone" % ["come to, one" if awake else "out cold, one", where, h],
				_sat(h) and bool(rec["awake"]) == awake)
			# nothing at their backs but air: the bench along the cell's back wall, the cage's bars
			var back := INF
			var neck := fig.skeleton.global_transform * fig.skeleton.get_bone_global_pose(fig.skeleton.find_bone("Neck")).origin
			for k in 9:
				back = minf(back, _ray(drawn, _hips(fig).lerp(neck, float(k) / 8.0), node.global_transform.basis * Vector3.FORWARD))
			ok("... clear of what is behind (the back %.2f m from it)" % back, back > 0.13)
			if not awake:
				# a still figure is stepped by no clip: its head hangs the way it faces, not into its own chest or down its back,
				# and its trousers and boots are drawn round the legs as they are now
				var bow := _bow(fig, node.global_transform.basis * Vector3.BACK)
				ok("... the head hanging forward over the chest (%.0f degrees from upright)" % bow, bow > 45.0 and bow < 105.0)
				ok("... clothes drawn round the legs as they lie (%.2f m off them)" % _legs_off(fig), _legs_off(fig) < 0.02)
			if awake and i < 2:
				var hn := _neg(fig, drawn)
				ok("negative: with %s the hips are %.2f m over the %s's floor" % [STOOL, hn, where], hn > OFF_IT)
	yard.queue_free()


## how far the neck leans from upright toward `front`, in degrees (past 180 or under 0: the head is behind)
func _bow(fig: KCharFigure, front: Vector3) -> float:
	var sk := fig.skeleton
	var d := sk.global_transform.basis * (sk.get_bone_global_pose(sk.find_bone("Head")).origin - sk.get_bone_global_pose(sk.find_bone("Neck")).origin)
	return fposmod(rad_to_deg(atan2(d.dot(front.normalized()), d.y)), 360.0)


## the furthest a thigh or shin is from where the garments' shader was last told it is (metres)
func _legs_off(fig: KCharFigure) -> float:
	if fig._push_mats.is_empty():
		return 0.0
	var sk := fig.skeleton
	var told: Array = (fig._push_mats[0] as ShaderMaterial).get_shader_parameter("kcA")
	var off := 0.0
	for i in 4:
		var at := sk.get_bone_global_pose(sk.find_bone(["LeftUpLeg", "RightUpLeg", "LeftLeg", "RightLeg"][i])).origin
		var t: Vector4 = told[i]
		off = maxf(off, at.distance_to(Vector3(t.x, t.y, t.z)) * fig.size)
	return off


# ------------------------------------------------------------------------------------------------------------------
# Skyroost's meals, its elders in council, its evenings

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
	var crowd: Node = town.crowd
	crowd.set_process(false)
	var figs := _figs(town)
	for meal: Array in [["the morning meal", 6.4], ["the midday meal", 12.3], ["the evening meal", 18.4]]:
		var m := _sitters(town, drawn, meal[1], func(p: Dictionary) -> bool: return String(p["act"]) == "eat")
		ok("%s in Skyroost: all %d who sit to it are on the ground, the bund or the deck, hips %.2f to %.2f m over it" % [meal[0], m["n"], m["lo"], m["hi"]],
			int(m["n"]) >= 30 and (m["bad"] as Array).is_empty(), m["told"])
	# the four elders' first and last stretch of the day, and the evening: every other one sits, the rest stand and talk
	var c := _sitters(town, drawn, 8.5, func(p: Dictionary) -> bool: return String(p["role"]) == "elder" and String(p["act"]) == "work")
	ok("in council by day: all %d elders sit on their deck, hips %.2f to %.2f m over it" % [c["n"], c["lo"], c["hi"]],
		int(c["n"]) == 4 and (c["bad"] as Array).is_empty(), c["told"])
	var elder: int = c["last"]
	if elder >= 0:
		var he := _neg(figs[town.people[elder]["id"]], drawn, STOOL_TALK)
		ok("negative: with %s an elder in council sits %.2f m over the deck" % [STOOL_TALK, he], he > OFF_IT)
	var v := _sitters(town, drawn, 19.1, func(p: Dictionary) -> bool: return String(p["act"]) == "company" and String(p["clip"]) != "ual_talk")
	var up := town.people.filter(func(p: Dictionary) -> bool: return String(p["act"]) == "company" and String(p["clip"]) == "ual_talk").size()
	ok("the evening's company: all %d who sit are on the ground or the deck, hips %.2f to %.2f m over it, with %d stood talking" % [v["n"], v["lo"], v["hi"], up],
		int(v["n"]) >= 15 and up >= 15 and (v["bad"] as Array).is_empty(), v["told"])
	# the packed lunch in the field, with the clip it used to have
	town.warp(12.3)
	for i in town.people.size():
		if String(town.people[i]["role"]) == "farmer":
			for k in 3:
				town.step(0.1, 12.3, (town.people[i]["pos"] as Vector3) + Vector3.UP)
			var hn := _neg(figs[town.people[i]["id"]], drawn)
			ok("negative: with %s a farmer at the packed lunch sits %.2f m over the field" % [STOOL, hn], hn > OFF_IT)
			break
	town.queue_free()
	world.queue_free()


## the town's figures by whose they are (a child whose clothes are not in this checkout has none: KratorSimCrowd)
func _figs(town: SkTown) -> Dictionary:
	var out := {}
	for e: Dictionary in town.crowd.get("npcs"):
		out[e["id"]] = e["fig"]
	return out


## those of the town whom `who` picks at this hour, each stepped from close by and measured over what is drawn under them:
## how many, the lowest and the highest hips, who is off it, who sat where (told), and the last one's index
func _sitters(town: SkTown, drawn: Array, hour: float, who: Callable) -> Dictionary:
	var figs := _figs(town)
	var out := {"n": 0, "lo": INF, "hi": -INF, "bad": [], "told": "", "last": -1}
	var done := {}
	var places := {}
	town.warp(hour)
	for i in town.people.size():
		if done.has(i) or not figs.has(town.people[i]["id"]) or not bool(who.call(town.people[i])):
			continue
		var eye: Vector3 = (town.people[i]["pos"] as Vector3) + Vector3(0.0, 1.2, 0.0)
		for k in SETTLE:
			town.step(0.1, hour, eye)
		for j in town.people.size():
			var p: Dictionary = town.people[j]
			if done.has(j) or not figs.has(p["id"]) or not bool(who.call(p)) or (p["pos"] as Vector3).distance_to(eye) > 12.0:
				continue
			done[j] = true
			out["last"] = j
			var h := _ray(drawn, _hips(figs[p["id"]]), Vector3.DOWN)
			out["lo"] = minf(out["lo"], h)
			out["hi"] = maxf(out["hi"], h)
			var at_work := false
			for w: Dictionary in p["work"]:
				at_work = at_work or (p["pos"] as Vector3).distance_to(w["at"]) < 0.1
			var on := "round the hearth" if absf((p["pos"] as Vector3).y - town.hearth.y) < 1.0 else "on the council deck"
			var k2 := "%s, %s" % [p["role"], "at work" if at_work else ("on the threshing floor" if bool(p["farm"]) else on)]
			places[k2] = int(places.get(k2, 0)) + 1
			if not _sat(h):
				(out["bad"] as Array).append("%s %.2f" % [k2, h])
	out["n"] = done.size()
	var told := PackedStringArray()
	for k3: String in places:
		told.append("%d %s" % [places[k3], k3])
	out["told"] = ("OFF IT: " + "; ".join(out["bad"])) if not (out["bad"] as Array).is_empty() else "; ".join(told)
	return out
