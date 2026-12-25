extends "res://tests/character/walker_feet_test.gd"
# The feet of those who carry loads, and of a town's people, hold the ground they are moved over: the party's haulers and the one
# between a cart's shafts (krator/party/kparty.gd), the crowd's walkers and haulers in each of the ways it steps them
# (krator/sim_crowd.gd), the bearers of a palanquin and Skywatch's people with its carts and crates. Measured as walker_feet_test.gd
# measures the player's: how far the foot that bears moves over the floor, step by step, on the skeleton as posed. And the walk fits the
# load: the legs of two with a crate between them stay out of it, their hands on it, their elbows bent back and their backs still.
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
const STRIDE := 80                         # frames, of two with a crate between them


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
		_now_and_then(who[0], who[1])
		_far(who[0], who[1])
		_routes(who[0], who[1])
		_crate_of_skywatch(who[0], who[1])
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

# its back, its head and its hands are where walk_carry has them, on average over the clip; its knees bend forward; and
# whoever goes from the one into the other, or from a walk with nothing in his hands, goes on with the same foot ahead
func _load(who: String, g: String) -> void:
	var fig := KratorSimCrowd.create_cached_figure("mpfb_" + g)
	root.add_child(fig)
	fig.apply(KChar.blank(fig.kit))
	var sk := fig.skeleton
	var held := []
	var bent := INF                            # how far a knee is before the line from hip to ankle at the least, cm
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
			for side: String in ["Left", "Right"]:
				var hip := sk.get_bone_global_pose(sk.find_bone(side + "UpLeg")).origin
				var down := (sk.get_bone_global_pose(sk.find_bone(side + "Foot")).origin - hip).normalized()
				bent = minf(bent, (sk.get_bone_global_pose(sk.find_bone(side + "Leg")).origin - hip).slide(down).z * 100.0)
		held.append(sum)
	var off := []
	for k in 4:
		off.append((held[0][k] as Vector3).distance_to(held[1][k]))
	ok("%s at a walk with a load holds himself and it as in walk_carry" % who, off.max() < 3.0, "the neck %.1f cm off, the head %.1f, the hands %.1f and %.1f" % off)
	ok("%s with a load bends no knee backwards" % who, bent > 0.0, "%.1f cm forward at the least" % bent)
	var legs := KCharStride.new(fig)
	for c: Array in [["walk_carry", "walk_laden"], ["walk_laden", "walk_carry"], ["walk", "walk_laden"]]:
		var ahead := c.map(func(clip: String) -> PackedFloat32Array:   # the left foot of the right, key by key
			return KCharStride.KCharLaden._apart(KCharTread._legs(fig.player.get_animation(clip), sk)))
		var both := 0.0
		var each := [0.0, 0.0]
		for i in 24:
			fig.play(c[0])
			fig.player.seek(fig.player.current_animation_length * i / 24.0)
			legs.change(c[1])
			var then: float = ahead[0][ahead[0].size() * i / 24]
			var now: float = ahead[1][int(ahead[1].size() * fig.player.current_animation_position / fig.player.current_animation_length)]
			both += then * now
			each[0] += then * then
			each[1] += now * now
		var alike := both / sqrt(each[0] * each[1])
		ok("%s goes from %s into %s with the same foot ahead" % [who, c[0], c[1]], alike > 0.9, "%.2f alike" % alike)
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


func _clear(who: String, g: String) -> void:
	var party := _party_of([g, g])
	if not _lifted(party, KParty.KInventory.lift_cap_kg(party.members[0].strength)):
		ok("two of the party lift a crate", false)
		return
	var crate: Dictionary = party.things[party.hauls[0]["thing"]]
	_between("%s of two with a crate between them" % who, [party.members[0].fig, party.members[1].fig], func() -> Vector3:
		party.step(DT)
		return crate["pos"])
	party.queue_free()


# two who walk along +Z with a crate, the one behind it first: `step` takes them on and says where the middle of its foot is. The
# shoulders go up and down with every step and the crate does not: it is their elbows that give, not their backs
func _between(who: String, figs: Array, step: Callable) -> void:
	for i in 180:                              # (they straighten up once it is off the ground)
		step.call()
	var room := [INF, INF]                     # from each one's legs to the crate's end, metres
	var short := [0.0, 0.0]
	var elbow := [-INF, -INF]                  # how far an elbow is ahead of the line from its shoulder to its wrist, metres
	var cloth := [0.0, 0.0]                    # how far a hand is from where the clothes are told that it is, metres
	var told: Array[ShaderMaterial] = [ShaderMaterial.new(), ShaderMaterial.new()]
	for k in 2:
		(figs[k] as KCharFigure)._push_mats.append(told[k])
	var tips := [PackedVector2Array(), PackedVector2Array()]     # how far each back is tipped, sideways and forward, degrees
	for i in int(HEAVY / DT):
		var crate: Vector3 = step.call()
		for k in 2:
			var fig: KCharFigure = figs[k]
			var sk := fig.skeleton
			for side: String in ["Left", "Right"]:
				var at := []
				for joint: String in ["UpLeg", "Leg", "Foot"]:
					at.append(sk.global_transform * sk.get_bone_global_pose(sk.find_bone(side + joint)).origin - crate)
				for s in 16:
					var p: Vector3 = (at[0] as Vector3).lerp(at[1], s / 8.0) if s < 8 else (at[1] as Vector3).lerp(at[2], s / 8.0 - 1.0)
					if p.y > 0.0 and p.y < CRATE.y * 2.0:
						room[k] = minf(room[k], absf(p.z) - LEG - CRATE.z)
				var shoulder := sk.get_bone_global_pose(sk.find_bone(side + "Arm")).origin
				var to_wrist := sk.get_bone_global_pose(sk.find_bone(side + "Hand")).origin - shoulder
				elbow[k] = maxf(elbow[k], (sk.get_bone_global_pose(sk.find_bone(side + "ForeArm")).origin - shoulder).slide(to_wrist.normalized()).z)
				var arm: Vector4 = told[k].get_shader_parameter("kcB")[8 if side == "Left" else 9]
				cloth[k] = maxf(cloth[k], Vector3(arm.x, arm.y, arm.z).distance_to(shoulder + to_wrist))
			var back := sk.get_bone_global_pose(sk.find_bone("Neck")).origin - sk.get_bone_global_pose(sk.find_bone("Spine")).origin
			tips[k].append(Vector2(rad_to_deg(atan2(back.x, back.y)), rad_to_deg(atan2(back.z, back.y))))
			short[k] = maxf(short[k], maxf(fig.hands_short["R"], fig.hands_short["L"]))
	for k in 2:
		var one := "%s, the one %s" % [who, ["behind", "before"][k]]
		var tip: PackedVector2Array = tips[k]
		var sway := 0.0                          # within a stride: he goes on straightening up for some seconds, a degree in each
		var jerk := 0.0
		for i in range(1, tip.size()):
			jerk = maxf(jerk, tip[i].distance_to(tip[i - 1]))
			var least := tip[i]
			var most := tip[i]
			for t in tip.slice(maxi(0, i - STRIDE), i):
				least = least.min(t)
				most = most.max(t)
			sway = maxf(sway, maxf(most.x - least.x, most.y - least.y))
		ok("%s: the legs stay out of it" % one, room[k] > 0.0, "%.1f cm to spare" % (room[k] * 100.0))
		ok("%s: the hands on it, the back still" % one, short[k] < 0.01 and sway < 8.0 and jerk < 3.0,
			"a hand %.0f mm off; the back swings %.1f degrees within a stride, %.1f between two frames" % [short[k] * 1000.0, sway, jerk])
		ok("%s: the elbows bent back" % one, elbow[k] < 0.0, "%.1f cm behind the line from shoulder to wrist at the least" % (elbow[k] * -100.0))
		ok("%s: the clothes make way for the arms where they are" % one, cloth[k] < 0.01, "%.1f cm off" % (cloth[k] * 100.0))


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
	# and whoever is carried along at his work, on a deck or a wagon, keeps the time of it, while one who walks unannounced is a walker
	for clip: String in ["axe_chop", "shout", "walk_formal"]:
		var on: Callable = go.call(TOWN[1], "walk", 12.0)
		e["moving"] = false
		e["idle_clip"] = clip
		on.call()
		for i in 240:                          # (once he has come to stand there, or has got going)
			if e.get("turn") == null:
				break
			on.call()
		var from: float = fig.player.current_animation_position
		for i in 30:
			on.call()
		var ran := fposmod(fig.player.current_animation_position - from, fig.player.current_animation_length) / (30.0 * DT * fig.cadence)
		var asked: float = TOWN[1] / KCharStride.new(fig)._own(clip)[0] if clip == "walk_formal" else float(e["cadence_jitter"])
		ok("%s of a town carried along in %s goes at its own time" % [who, clip] if clip != "walk_formal" else "%s of a town whom nobody said to be moving holds the ground in %s" % [who, clip],
			fig._clip == clip and e.get("turn") == null and absf(ran / asked - 1.0) < 0.05, "%.2f times as fast as it is, for %.2f" % [ran, asked])
	e["moving"] = true
	(e["actor"] as Node3D).scale = Vector3(1.35, 1.36, 1.35)     # Skywatch's sasquatch
	_holds("%s of a town, a third larger" % who, _walk(fig, go.call(1.33, "walk", 12.0), STRIDES * 1.35), 1.35)
	(e["actor"] as Node3D).scale = Vector3.ONE
	# farther off the pose is taken a few times a second, so there the clip is held to the ground covered
	for off: float in [30.0, 55.0]:
		_keeps_up("%s of a town %d m off" % [who, off], e, go.call(TOWN[1], "walk", off))
	c.queue_free()


# people whom a town moves only now and then: ten times a second; all but every sixth frame (Girder and Mav's Refuge set their sim's clock by
# the sky each time they renew the sky: no time is left for that frame); or by the coarse steps a place has 600 km out, along each axis by
# itself (to the side the feet go with the body, there it is the way end to end that has to hold). Between two moves the feet stay where they
# are, and nobody is taken for one who stopped and set off anew
func _now_and_then(who: String, g: String) -> void:
	var specs: Array[Dictionary] = [_person(g, 4100, [KratorSimCrowd._wp(Vector3.ZERO, 5.0)])]
	var c := _crowd(specs)
	var e: Dictionary = c.npcs[0]
	e["exact_y"] = true
	var f := [0]
	var at := [Vector3.ZERO]                   # where he would be by now
	for how: String in ["ten times a second", "all but every sixth frame", "on a grid of 6 cm"]:
		for by: Array in [["walk", 1.24], ["walk_carry", 0.9], ["walk_carry", 1.35], ["walk_sack", 0.9]]:
			for said: bool in [true, false]:   # (the children of a camp who bring in fuel: nobody says that they are moving)
				if not said and by[0] != "walk_carry":
					continue
				e["moving"] = said
				e["move_clip" if said else "idle_clip"] = by[0]
				var step := func() -> void:
					f[0] += 1
					var sixth: bool = f[0] % 6 == 0
					if how != "all but every sixth frame" or not sixth:
						at[0] += (Vector3(0.6, 0.0, 0.8) if how == "on a grid of 6 cm" else Vector3(0.0, 0.0, 1.0)) * float(by[1]) * DT
					if how == "on a grid of 6 cm":
						e["world_pos"] = (at[0] as Vector3).snapped(Vector3.ONE * 0.0625)
						e["yaw"] = atan2(0.6, 0.8)
					elif how != "ten times a second" or sixth:
						e["world_pos"] = at[0]
					c.step_external_pool(DT, (e["world_pos"] as Vector3) + Vector3(12.0, 0.0, 0.0), {0: "one"})
				for i in 120:                  # (until he has got going)
					step.call()
					if e.get("turn") == null:
						break
				var r := _walk(e["fig"], step, HEAVY)
				ok("%s of a town moved %s, in %s at %.2f m/s%s: the foot that bears holds" % [who, how, by[0], by[1], "" if said else ", nobody said to be moving"],
					r["steps"] >= 2 and (r["clips"] as Array).size() == 1 and (r["drift"] <= HELD if how == "on a grid of 6 cm" else r["down"].x <= HELD and r["down"].y <= 2.0 * HELD),
					"%s; while it is down %.1f, there and back %.1f" % [_said(r), r["down"].x, r["down"].y])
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


# its porters with a crate between them, as the town lays their hands on it. It has the crowd step everybody the cheap way, however near
func _crate_of_skywatch(who: String, g: String) -> void:
	var sim: Node = SkywatchSim.new()
	sim._team_crate_half = CRATE
	var rear := Vector3(0.0, 0.0, -2.0 * CRATE.z - SkywatchSim.TEAM_STAND_OFF[0] - SkywatchSim.TEAM_STAND_OFF[1])
	var pair: Array[Dictionary] = [{"idx": 0, "pos": Vector3.ZERO, "yaw": 0.0, "team_role": "lead"},
		{"idx": 1, "pos": rear, "yaw": 0.0, "team_role": "mate", "team_lead": 0}]
	var team := {"lead": 0, "mate": 1, "carried": true, "up": 1.0}
	sim.citizens = pair
	sim.team_hauls = [team]
	var specs: Array[Dictionary] = [_person(g, 4100, [KratorSimCrowd._wp(Vector3.ZERO, 5.0)]), _person(g, 4137, [KratorSimCrowd._wp(rear, 5.0)])]
	var c := _crowd(specs)
	c.cloth_hero_dist = 0.0
	var step := func() -> Vector3:
		for i in 2:
			pair[i]["pos"] += Vector3(0.0, 0.0, SkywatchSim.WALK_M_PER_MIN / 60.0 * DT)
			c.npcs[i].merge({"world_pos": pair[i]["pos"], "exact_y": true, "moving": true, "move_clip": "walk_carry"}, true)
		for i in 2:
			sim._team_hands(pair[i], c.npcs[i])
		c.step_external_pool(DT, (pair[0]["pos"] as Vector3) + Vector3(2.5, 1.6, 0.0), {0: "one", 1: "two"})
		return sim._team_pose(team)["center"]
	var two := "%s of Skywatch's porters with a crate between them" % who
	for k in 2:
		_holds("%s, the one %s" % [two, ["behind", "before"][k]], _walk(c.npcs[1 - k]["fig"], step, STRIDES))
	_between(two, [c.npcs[1]["fig"], c.npcs[0]["fig"]], step)
	sim.free()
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
