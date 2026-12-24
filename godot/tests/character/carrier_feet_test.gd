extends "res://tests/character/walker_feet_test.gd"
# The feet of those who carry loads, and of a town's people, hold the ground they are moved over: the party's haulers and the one
# between a cart's shafts (krator/party/kparty.gd), the crowd's walkers and haulers in each of the ways it steps them
# (krator/sim_crowd.gd), the bearers of a palanquin and Skywatch's people with its carts. Measured as walker_feet_test.gd measures the
# player's: how far the foot that bears moves over the floor, step by step, on the skeleton as posed. And the walk fits the load: the
# legs of two with a crate between them stay out of it, their hands on it and their backs still.
#   python tools/harness.py lock --lane auto --stall 60 --desc "carriers' feet" -- godot --headless --path godot --script res://tests/character/carrier_feet_test.gd
const KParty := preload("res://krator/party/kparty.gd")
const SkywatchSim := preload("res://skywatch/sw_sim_layer.gd")
const BODIES := [["a man", "male"], ["a woman", "female"]]
const STRIDES := 2.6                       # seconds each is walked,
const HEAVY := 5.2                         # and those whose load slows them to two seconds and more a stride
# the towns' paces, metres a second: step_crowd's slowest walker, town.walk_ms (KGamePace), Girder's and Mav's Refuge's
const TOWN := [1.24, 1.43, 1.65]
const HAUL := [1.35, 1.65]                 # and their porters with a load, and their people hauling
const CRATE := Vector3(0.38, 0.36, 0.46)   # half of data/props/trade/container_slatted_crate.glb, the crate the party's yard and Skywatch have
const LEG := 0.06                          # metres from the middle of a leg to its front, or its back


func _run() -> void:
	await process_frame
	for who: Array in BODIES:
		if not FileAccess.file_exists("%s/pieces/mpfb_%s/base.glb" % [DIR, who[1]]):
			print("     %s: the body's pieces are not in this checkout" % who[0])
			continue
		walked += 1
		_load(who[0], who[1])
		_hauls(who[0], who[1])
		_clear(who[0], who[1])
		_cart(who[0], who[1])
		_points(who[0], who[1])
		_pool(who[0], who[1])
		_far(who[0], who[1])
		_routes(who[0], who[1])
	if walked > 0:
		_cheap()
		_bearers()
		_carts_of_skywatch()
	ok("a body was there to walk", walked > 0)
	print("carrier_feet_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	quit(0 if bad == 0 else 1)


# the foot that bears held to a walk's few centimetres, at a pace the figure was really moved at
func _holds(what: String, r: Dictionary, size := 1.0) -> void:
	ok("%s at %.2f m/s: the foot that bears holds" % [what, r["speed"]], r["steps"] >= 2 and r["drift"] <= HELD * size and r["speed"] > 0.2, _said(r))


# ---- the walk with a load (krator/character/kchar_laden.gd)

# its back, its head and its hands are where the captured carrying walk has them, on average over the clip
func _load(who: String, g: String) -> void:
	var fig := KratorSimCrowd.create_cached_figure("mpfb_" + g)
	root.add_child(fig)
	fig.apply(KChar.blank(fig.kit))
	var sk := fig.skeleton
	var held := []
	for clip: String in ["walk_carry", "walk_laden"]:
		fig.play(clip)
		var n := roundi(fig.player.current_animation_length / DT)
		var sum: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
		for i in 30 + n:
			fig._process(DT)
			if i < 30:
				continue
			var base := sk.get_bone_global_pose(sk.find_bone("Spine")).origin
			for k in 4:
				sum[k] += (sk.get_bone_global_pose(sk.find_bone(["Neck", "Head", "LeftHand", "RightHand"][k])).origin - base) * 100.0 / n
		held.append(sum)
	var off := []
	for k in 4:
		off.append((held[0][k] as Vector3).distance_to(held[1][k]))
	ok("%s at a walk with a load holds himself and it as in the captured clip" % who, off.max() < 3.0, "the neck %.1f cm off, the head %.1f, the hands %.1f and %.1f" % off)
	fig.queue_free()


# ---- the party

func _party_of(sexes: Array) -> Node3D:
	var party := KParty.new()
	party.set_meta("stepped_by_host", true)
	root.add_child(party)
	for i in sexes.size():
		party.add_member({"id": "carrier%d" % i, "culture": "iziz", "gender": sexes[i]}, Vector3(0.8 * i, 0.0, -1.5), 0.0)
	return party


# a crate of `kg` lifted by those of the party and carried off along +Z
func _lifted(party: Node3D, kg: float) -> bool:
	var id: String = party.add_haulable(Node3D.new(), Vector3.ZERO, "a crate", kg, CRATE)
	var asked: Dictionary = party.order_interact(id, party.members, true)
	for i in 400:
		party.step(DT)
		if not party.hauls.is_empty() and str(party.hauls[0]["state"]) == "carried":
			break
	party.order_move(Vector3(0.0, 0.0, 60.0), party.members)
	return bool(asked["ok"]) and str(party.hauls[0]["state"]) == "carried"


func _hauls(who: String, g: String) -> void:
	# [the load as a share of what one of them lifts, whether they walk as one with a body over the shoulder (kcaptives.gd)]
	for h: Array in [[0.15, false], [0.95, false], [0.5, true]]:
		var party := _party_of([g])
		var m: Node3D = party.members[0]
		if not _lifted(party, float(h[0]) * KParty.KInventory.lift_cap_kg(m.strength)):
			ok("%s of the party lifts a crate" % who, false)
			return
		if h[1]:
			m.carry_walk = "walk"
		var r := _walk(m.fig, func() -> void: party.step(DT), HEAVY)
		_holds("%s of the party with %s" % [who, "a body over the shoulder" if h[1] else ("a light crate" if h[0] < 0.5 else "all that one can lift")], r)
		party.queue_free()
	var pair := _party_of([g, g])
	if _lifted(pair, KParty.KInventory.lift_cap_kg(pair.members[0].strength)):
		for k in 2:
			_holds("%s of two with a coffer between them, the one %s" % [who, ["behind", "before"][k]], _walk(pair.members[k].fig, func() -> void: pair.step(DT), HEAVY))
	else:
		ok("two of the party lift a coffer", false)
	pair.queue_free()


# the shoulders go up and down with every step and the crate between the two does not: it is their elbows that give, not their backs
func _clear(who: String, g: String) -> void:
	var party := _party_of([g, g])
	if not _lifted(party, KParty.KInventory.lift_cap_kg(party.members[0].strength)):
		ok("two of the party lift a crate", false)
		return
	for i in 180:                              # (they straighten up once it is off the ground)
		party.step(DT)
	var crate: Dictionary = party.things[party.hauls[0]["thing"]]
	var room := [INF, INF]                     # from each one's legs to the crate's end, metres
	var short := [0.0, 0.0]
	var least := [Vector2.INF, Vector2.INF]    # how far each back is tipped, sideways and forward, degrees
	var most := [-Vector2.INF, -Vector2.INF]
	var jerk := [0.0, 0.0]
	var was := [Vector2.INF, Vector2.INF]
	for i in int(HEAVY / DT):
		party.step(DT)
		for k in 2:
			var fig: KCharFigure = party.members[k].fig
			var sk := fig.skeleton
			for side: String in ["Left", "Right"]:
				var at := []
				for joint: String in ["UpLeg", "Leg", "Foot"]:
					at.append(sk.global_transform * sk.get_bone_global_pose(sk.find_bone(side + joint)).origin - (crate["pos"] as Vector3))
				for s in 16:
					var p: Vector3 = (at[0] as Vector3).lerp(at[1], s / 8.0) if s < 8 else (at[1] as Vector3).lerp(at[2], s / 8.0 - 1.0)
					if p.y > 0.0 and p.y < CRATE.y * 2.0:
						room[k] = minf(room[k], absf(p.z) - LEG - CRATE.z)
			var back := sk.get_bone_global_pose(sk.find_bone("Neck")).origin - sk.get_bone_global_pose(sk.find_bone("Spine")).origin
			var tip := Vector2(rad_to_deg(atan2(back.x, back.y)), rad_to_deg(atan2(back.z, back.y)))
			least[k] = (least[k] as Vector2).min(tip)
			most[k] = (most[k] as Vector2).max(tip)
			jerk[k] = maxf(jerk[k], (tip - (was[k] as Vector2)).length() if i > 0 else 0.0)
			was[k] = tip
			short[k] = maxf(short[k], maxf(fig.hands_short["R"], fig.hands_short["L"]))
	for k in 2:
		var one := "%s of two with a crate between them, the one %s" % [who, ["behind", "before"][k]]
		var sway: Vector2 = most[k] - least[k]
		ok("%s: the legs stay out of it" % one, room[k] > 0.0, "%.1f cm to spare" % (room[k] * 100.0))
		ok("%s: the hands on it, the back still" % one, short[k] < 0.01 and sway[sway.max_axis_index()] < 10.0 and jerk[k] < 3.0,
			"a hand %.0f mm off; the back %.1f to %.1f degrees forward, %.1f to %.1f sideways, %.1f between two frames" % [short[k] * 1000.0, least[k].y, most[k].y, least[k].x, most[k].x, jerk[k]])
	party.queue_free()


func _cart(who: String, g: String) -> void:
	for full: float in [0.1, 0.8]:           # of what one can pull
		var party := _party_of([g])
		var m: Node3D = party.members[0]
		var kg := full * KParty.KInventory.pull_cap_kg(m.strength, KParty.ROLLING)
		var id: String = party.add_cart(Node3D.new(), Vector3(0.0, 0.0, -4.0), "a cart", 8, kg, 1.6, 0.4)
		party.order_interact(id, [m], true)
		for i in 600:
			party.step(DT)
			if m.pull_clip:
				break
		party.order_move(Vector3(0.0, 0.0, 60.0), [m])
		var r := _walk(m.fig, func() -> void: party.step(DT), STRIDES)
		_holds("%s of the party between the shafts of %s cart" % [who, "a light" if full < 0.5 else "a laden"], r)
		party.queue_free()


# a path is a row of points. Past each of them they go on in their stride: no clip is begun anew there
func _points(who: String, g: String) -> void:
	for how: String in ["with a crate", "at a run"]:
		var party := _party_of([g])
		var m: Node3D = party.members[0]
		var path: Array = m.path
		if how == "at a run":
			m._run = true
		elif _lifted(party, 0.15 * KParty.KInventory.lift_cap_kg(m.strength)):
			path = party.hauls[0]["path"]
		else:
			ok("%s of the party lifts a crate" % who, false)
			return
		path.clear()
		for i in 40:
			path.append(Vector3(0.0, 0.0, 1.13 * (i + 1)))
		var begun := 0
		var was := ""
		for i in 300:
			party.step(DT)
			if i > 60 and m.fig._clip != was:
				begun += 1
			was = m.fig._clip
		ok("%s of the party %s goes on in his stride past the points of his path" % [who, how], begun == 0 and path.size() < 38, "%d points passed; another clip begun %d times" % [40 - path.size(), begun])
		party.queue_free()


# ---- a town's people

func _crowd(specs: Array[Dictionary]) -> KratorSimCrowd:
	var c := KratorSimCrowd.new()
	c.external_sim_driven = true
	c.spawn_specs = specs
	root.add_child(c)
	c.flush_spawns()
	return c


func _person(g: String, seed_v: int, route: Array, more := {}) -> Dictionary:
	var spec := {"id": "w%d" % seed_v, "people": "dasri", "tier": "peasant", "body": "mpfb_" + g, "seed": seed_v, "schedules": {"day": route}, "exact_start": true}
	spec.merge(more)
	return spec


# people whom a town's simulation moves (step_external_pool)
func _pool(who: String, g: String) -> void:
	var specs: Array[Dictionary] = [_person(g, 4100, [KratorSimCrowd._wp(Vector3.ZERO, 5.0)])]
	var c := _crowd(specs)
	var e: Dictionary = c.npcs[0]
	var fig: KCharFigure = e["fig"]
	e["exact_y"] = true
	e["moving"] = true
	var go := func(v: float, clip: String, off: float) -> Callable:
		e["move_clip"] = clip
		return func() -> void:
			e["world_pos"] = (e["world_pos"] as Vector3) + Vector3(0.0, 0.0, v * DT)
			c.step_external_pool(DT, (e["world_pos"] as Vector3) + Vector3(off, 0.0, 0.0), {0: "one"})
	for v: float in TOWN:
		_holds("%s of a town" % who, _walk(fig, go.call(v, "walk", 12.0), STRIDES))
	_holds("%s of a town, near by" % who, _walk(fig, go.call(TOWN[1], "walk", 4.0), STRIDES))
	for clip: String in ["walk_carry", "walk_sack"]:
		for v: float in HAUL:
			_holds("%s of a town, hauling (%s)" % [who, clip], _walk(fig, go.call(v, clip, 12.0), STRIDES))
	(e["actor"] as Node3D).scale = Vector3(1.35, 1.36, 1.35)     # Skywatch's sasquatch
	_holds("%s of a town, a third larger" % who, _walk(fig, go.call(1.33, "walk", 12.0), STRIDES * 1.35), 1.35)
	(e["actor"] as Node3D).scale = Vector3.ONE
	# farther off the pose is taken a few times a second, so there the clip is held to the ground covered
	for off: float in [30.0, 55.0]:
		_keeps_up("%s of a town %d m off" % [who, off], e, go.call(TOWN[1], "walk", off))
	c.queue_free()


# the same drawn as its far mesh: in a pose of its own, and past far_share_dist in one it shares with all of its body who go in that clip
func _far(who: String, g: String) -> void:
	var specs: Array[Dictionary] = [_person(g, 4100, [KratorSimCrowd._wp(Vector3.ZERO, 5.0)])]
	var c := _crowd(specs)
	c.far_mesh_dist = 24.0
	c.far_share_dist = 36.0
	c.far_build_ms = 1.0e6
	var e: Dictionary = c.npcs[0]
	e["exact_y"] = true
	e["moving"] = true
	for far: Array in [[30.0, "walk", 1.43], [30.0, "walk_carry", 1.35], [45.0, "walk", 1.43], [70.0, "walk_carry", 1.35]]:
		e["move_clip"] = far[1]
		var step := func() -> void:
			e["world_pos"] = (e["world_pos"] as Vector3) + Vector3(0.0, 0.0, float(far[2]) * DT)
			c.step_external_pool(DT, (e["world_pos"] as Vector3) + Vector3(float(far[0]), 0.0, 0.0), {0: "one"})
		_keeps_up("%s of a town as its far mesh, %d m off in %s" % [who, far[0], far[1]], e, step, far[0] > 36.0)
	c.queue_free()


# how much ground the clip's own strides would cover in as long as somebody of the pool takes over it, against the ground he does cover;
# and he goes in that one clip all the way
func _keeps_up(what: String, e: Dictionary, step: Callable, shared := false) -> void:
	for i in 60:
		step.call()
	var player: AnimationPlayer = e["far_pose_ref"]["player"] if shared else e["fig"].player
	var clip := str(e["playing_clip"])
	var own: float = KCharStride.new(e["fig"])._own(clip)[0]
	var from: Vector3 = e["actor"].position
	var was := player.current_animation_position
	var played := 0.0
	var steady := true
	for i in 360:
		step.call()
		steady = steady and str(e["playing_clip"]) == clip and (str(e.get("far_pose_key", "")) != "") == shared
		var now := player.current_animation_position
		played += fposmod(now - was, player.current_animation_length)
		was = now
	var went := from.distance_to(e["actor"].position)
	ok("%s: its strides cover the ground it covers" % what, steady and absf(played * own / went - 1.0) < 0.05, "%.2f m of strides (%s%s) over %.2f m of ground" % [
		played * own, clip, ", a shared pose" if shared else "", went])


# what a crowd spends on it: a clip is measured once for all on one pair of legs, and one who sets off leaves the others' clips alone (a
# clip that says it has changed has every figure on that body find its tracks again)
func _cheap() -> void:
	var specs: Array[Dictionary] = []
	for i in 6:
		specs.append(_person("male" if i % 2 == 0 else "female", 4100 + 37 * i, [KratorSimCrowd._wp(Vector3(2.0 * i, 0.0, 0.0), 5.0)]))
	var c := _crowd(specs)
	KCharStride._known.clear()
	var said := [0]
	var hear := func() -> void: said[0] += 1
	var clip: Animation = (c.npcs[0]["fig"] as KCharFigure).player.get_animation("walk")
	clip.changed.connect(hear)
	var all := {}
	for i in c.npcs.size():
		all[i] = "one"
	for f in 60:
		for i in c.npcs.size():
			var e: Dictionary = c.npcs[i]
			e["exact_y"] = true
			e["moving"] = f > 5 * i
			if e["moving"]:
				e["world_pos"] = (e["world_pos"] as Vector3) + Vector3(0.0, 0.0, TOWN[1] * DT)
		c.step_external_pool(DT, Vector3(5.0, 1.7, -12.0), all)
	clip.changed.disconnect(hear)            # (the clip is the body's, and outlives this script)
	var bodies := {}
	for e: Dictionary in c.npcs:
		bodies[(e["fig"] as KCharFigure).body] = true
	ok("a clip is measured once for each body, not for each walker", KCharStride._known.size() == bodies.size(), "%d walkers on %d bodies: %s" % [c.npcs.size(), bodies.size(), ", ".join(KCharStride._known.keys())])
	ok("one who sets off leaves the others' clips as they are", said[0] == 0, "the walk said to have changed %d times" % said[0])
	c.queue_free()


# people whom the crowd walks along its own routes (step_crowd), at their own speeds; and with the clock hurried on
func _routes(who: String, g: String) -> void:
	var route := [KratorSimCrowd._wp(Vector3.ZERO, 0.0), KratorSimCrowd._wp(Vector3(0.0, 0.0, 400.0), 0.0)]
	var specs: Array[Dictionary] = [_person(g, 4100, route, {"walk_speed": 1.24}), _person(g, 4137, route, {"walk_speed": 1.52})]
	var c := _crowd(specs)
	for rate: float in [0.0, 20.0]:
		for e: Dictionary in c.npcs:
			var step := func() -> void: c.step_crowd(DT, 12.0, rate, (e["world_pos"] as Vector3) + Vector3(12.0, 0.0, 0.0))
			_holds("%s on a route of the crowd's%s" % [who, "" if rate < 1.0 else ", the clock at %d" % rate], _walk(e["fig"], step, STRIDES))
	c.queue_free()


func _bearers() -> void:
	var none: Array[Dictionary] = []
	var c := _crowd(none)
	var pp: Dictionary = c.spawn_palanquin_party([Vector3.ZERO, Vector3(0.0, 0.0, 400.0)], {"spawn_rider": false})
	for k: int in [0, 3]:
		var step := func() -> void: c.step_crowd(DT, 12.0, 0.0, (pp["world_pos"] as Vector3) + Vector3(12.0, 0.0, 0.0))
		_holds("a bearer of a palanquin (%s)" % pp["porters"][k]["key"], _walk(pp["porters"][k]["fig"], step, STRIDES))
	c.queue_free()


# Skywatch steps its drovers, its guards and those between the shafts of its hand carts itself
func _carts_of_skywatch() -> void:
	var sim: Node = SkywatchSim.new()
	for clip: String in ["walk", "pull_handcart"]:
		var actor := Node3D.new()
		root.add_child(actor)
		var fig := KratorSimCrowd.create_cached_figure("mpfb_male")
		actor.add_child(fig)
		fig.apply(KChar.blank(fig.kit))
		var ce := {"actor": actor, "fig": fig, "seed": 7, "cadence_jitter": 1.0, "playing_clip": "", "pose_acc": 0.0}
		var step := func() -> void:
			var to := actor.position + Vector3(0.0, 0.0, SkywatchSim.WALK_M_PER_MIN / 60.0 * DT)
			sim._step_caravaneer_actor(ce, to, 0.0, true, "idle", to + Vector3(12.0, 0.0, 0.0), DT, clip)
		_holds("a man of Skywatch with a cart (%s)" % clip, _walk(fig, step, STRIDES))
		actor.queue_free()
	sim.free()
