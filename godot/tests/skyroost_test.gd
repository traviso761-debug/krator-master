extends SceneTree
## Skyroost's headless test: the valley (ring, river, falls, pads), the drawn ground against its collider, and the
## Great Tree (decks, ramp, bridges, limbs clear of the walks, a walker climbing the ramp, the lift), each with a
## negative case that proves the check can fail.
##
##   godot --headless --path godot -s res://tests/skyroost_test.gd

const SkLayout := preload("res://skyroost/sk_layout.gd")
const SkGround := preload("res://skyroost/sk_ground.gd")
const SkTree := preload("res://skyroost/sk_tree.gd")
const SkRider := preload("res://skyroost/sk_rider.gd")
const SkSites := preload("res://skyroost/sk_sites.gd")
const SkTown := preload("res://skyroost/sk_town.gd")
const SkFauna := preload("res://skyroost/sk_fauna.gd")
var S: SkSites

var fails := 0
var checks := 0
var L: SkLayout
var G: SkGround
var T: SkTree
var world: Node3D


func ok(cond: bool, what: String) -> void:
	checks += 1
	if not cond:
		fails += 1
		print("FAIL ", what)


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var t0 := Time.get_ticks_msec()
	L = SkLayout.new()
	_valley()
	world = Node3D.new()
	root.add_child(world)
	G = SkGround.new(L)
	G.build(world)
	T = SkTree.new(L.site("tree"))
	T.build(world)
	S = SkSites.new(L, G)
	S.build(world)
	print("skyroost_test: built in %d ms" % (Time.get_ticks_msec() - t0))
	for i in 3:
		await physics_frame
	_ground_collider()
	_tree_plan()
	await _walk_ramp()
	await _lift()
	await _sites()
	await _town()
	await _flight()
	print("skyroost_test: %d checks, %d failed" % [checks, fails])
	world.queue_free()
	await process_frame
	await process_frame
	# MyMesh's static texture and material caches would otherwise be reported as leaks at exit
	var mm: GDScript = load("res://mycelia/my_mesh.gd")
	(mm.get("_tex_cache") as Dictionary).clear()
	(mm.get("_mat_cache") as Dictionary).clear()
	quit(1 if fails > 0 else 0)


# ------------------------------------------------------------------------------------------------------------------

func _valley() -> void:
	# the ring: every side's crest stands well above the floor, the floor stays low
	for a_deg in range(0, 360, 15):
		var a := deg_to_rad(float(a_deg))
		var d := Vector2(cos(a), sin(a))
		# the crest along this bearing, on the square-ish ring
		var best := -INF
		for r in range(800, 1000, 10):
			var p := d * float(r) / maxf(absf(d.x), absf(d.y)) * 1.0
			if p.length() > 1400.0:
				continue
			best = maxf(best, L.height(p.x, p.y))
		# the river's two gaps (the hanging valley in the north, the gorge in the south) are lower by design
		var gap := (a_deg >= 255 and a_deg <= 270) or (a_deg >= 75 and a_deg <= 90)
		if not gap:
			ok(best > 260.0, "ring crest at %d deg stands high (%.0f m)" % [a_deg, best])
	var floor_max := -INF
	for x in range(-400, 401, 50):
		for z in range(-400, 401, 50):
			floor_max = maxf(floor_max, L.height(float(x), float(z)))
	ok(floor_max < 50.0, "valley floor stays low (max %.1f m)" % floor_max)
	# the falls: the lip stands ~90 m over the pool, and the cliff between them is steep
	var lip := L.lip()
	var pool := L.plunge()
	ok(lip.y - pool.y > 80.0, "falls drop more than 80 m (%.1f)" % (lip.y - pool.y))
	var h_top := L.height(lip.x + 30.0, lip.z - 6.0)
	var h_foot := L.height(lip.x + 30.0, lip.z + 18.0)
	ok(h_top - h_foot > 60.0, "falls' cliff is steep (%.1f m over 24 m)" % (h_top - h_foot))
	# the river: its bed below the water all along, its banks above it
	var dry := 0
	var flooded := 0
	for i in range(0, L.river_pts.size(), 7):
		var p: Vector3 = L.river_pts[i]
		if absf(p.x) > 990.0 or absf(p.z) > 990.0:
			continue
		if L.height(p.x, p.z) > p.y - 0.5:
			dry += 1
		var a: Vector3 = L.river_pts[maxi(0, i - 1)]
		var b: Vector3 = L.river_pts[mini(L.river_pts.size() - 1, i + 1)]
		var side := Vector3(b.z - a.z, 0, a.x - b.x).normalized()
		for s: float in [-1.0, 1.0]:
			var q := p + side * (SkLayout.RIVER_HALF_W + 8.0) * s
			var pool_d := Vector2(q.x - L.plunge().x, q.z - L.plunge().z).length()
			if L.height(q.x, q.z) < p.y + 0.3 and pool_d > 50.0:
				flooded += 1
				if flooded <= 4:
					print("  low bank at %s: ground %.2f, water %.2f" % [q, L.height(q.x, q.z), p.y])
	ok(dry == 0, "river bed below the water everywhere (%d dry points)" % dry)
	ok(flooded < 4, "river banks above the water (%d low bank points)" % flooded)
	# the pads are flat
	for k: String in ["tree", "farm", "tribal"]:
		var c := L.site(k)
		var pr: float = L.sites[k]["pad"]
		var worst := 0.0
		for j in 12:
			var a := TAU * float(j) / 12.0
			worst = maxf(worst, absf(L.height(c.x + cos(a) * pr * 0.6, c.z + sin(a) * pr * 0.6) - c.y))
		ok(worst < 1.5, "%s pad is flat (worst %.2f m)" % [k, worst])
	# negative: a ring check on a flat world fails
	ok(not (L.height(0.0, 0.0) > 260.0), "negative: the centre is not a crest")


func _ground_collider() -> void:
	var space := world.get_world_3d().direct_space_state
	var worst := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var misses := 0
	for i in 200:
		var x := rng.randf_range(-900.0, 900.0)
		var z := rng.randf_range(-900.0, 900.0)
		var q := PhysicsRayQueryParameters3D.create(Vector3(x, 900.0, z), Vector3(x, -100.0, z))
		q.exclude = [S.body.get_rid(), T.body.get_rid()]
		var hit := space.intersect_ray(q)
		if hit.is_empty():
			misses += 1
			continue
		# the tree stands on its pad: skip hits on it
		if Vector2(x, z).distance_to(Vector2(T.base.x, T.base.z)) < 60.0:
			continue
		worst = maxf(worst, absf((hit["position"] as Vector3).y - G.height_at(x, z)))
	ok(misses == 0, "ground collider covers the valley (%d misses)" % misses)
	ok(worst < 0.6, "ground collider matches the drawn ground (worst %.2f m)" % worst)
	# the drawn ground matches the layout at the grid's nodes
	var dmax := 0.0
	for i in 50:
		var x := -500.0 + float(i) * 20.0
		dmax = maxf(dmax, absf(G.height_at(x, 100.0) - L.height(x, 100.0)))
	ok(dmax < 0.01, "drawn ground on its grid nodes is the layout's (%.3f)" % dmax)


func _tree_plan() -> void:
	ok(T.decks.size() == 4, "four ring decks")
	ok(T.platforms.size() >= 6, "six or more hut platforms (%d)" % T.platforms.size())
	ok(T.bridges.size() >= T.platforms.size(), "a bridge to every platform (%d bridges)" % T.bridges.size())
	ok(T.tris > 50000, "tree has its detail (%d triangles)" % T.tris)
	ok(T.clumps > 300, "canopy has its leaves (%d clumps)" % T.clumps)
	# the ramp: each turn arrives within 0.3 m of its deck's level, no steeper than 24 degrees anywhere
	var steep := 0.0
	for k in T.ramps.size():
		var pts: Array = T.ramps[k]
		var end: Vector3 = pts[pts.size() - 1]
		ok(absf(end.y - float(T.decks[k]["y"])) < 0.3, "ramp %d arrives at deck %d" % [k, k])
		for i in pts.size() - 1:
			var a: Vector3 = pts[i]
			var b: Vector3 = pts[i + 1]
			var run := Vector2(b.x - a.x, b.z - a.z).length()
			steep = maxf(steep, rad_to_deg(atan2(absf(b.y - a.y), run)))
	ok(steep < 24.0, "ramp no steeper than 24 degrees (%.1f)" % steep)
	# headroom: nothing solid within 2.1 m above any ramp point (a walker's height and a bit)
	var space := world.get_world_3d().direct_space_state
	var blocked := 0
	for pts: Array in T.ramps:
		for i in range(2, pts.size() - 2):
			var p: Vector3 = pts[i]
			var q := PhysicsRayQueryParameters3D.create(p + Vector3(0, 0.3, 0), p + Vector3(0, 2.1, 0))
			var hit := space.intersect_ray(q)
			if not hit.is_empty():
				blocked += 1
				if blocked <= 6:
					var co := hit["collider"] as CollisionObject3D
					var own := co.shape_owner_get_owner(co.shape_find_owner(int(hit["shape"]))) as Node3D
					print("  ramp blocked at %s by %s shape at %s" % [p, co.name, own.global_position])
	ok(blocked == 0, "headroom over the ramp (%d blocked points)" % blocked)
	# bridges: each end meets its deck or platform level
	var loose := 0
	for b: Dictionary in T.bridges:
		for end: Vector3 in [b["a"], b["b"]]:
			var met := false
			for d: Dictionary in T.decks:
				if absf(end.y - float(d["y"])) < 0.3 and Vector2(end.x - T.base.x, end.z - T.base.z).length() < float(d["r_out"]) + 0.3:
					met = true
			for p: Dictionary in T.platforms:
				var c: Vector3 = p["ctr"]
				if absf(end.y - c.y) < 0.3 and Vector2(end.x - c.x, end.z - c.z).length() < float(p["r"]) + 0.3:
					met = true
			if not met:
				loose += 1
	ok(loose == 0, "every bridge end meets a deck or platform (%d loose)" % loose)
	# limbs clear of the decks' walking surface (no limb inside the slab between 0.3 m below and 2 m above a deck)
	ok(_limbs_through_decks(T) == 0, "no limb pokes through a deck (%d)" % _limbs_through_decks(T))
	# negative: a limb pushed up through deck 1 is caught
	var bad := SkTree.new(T.base)
	var d1: Dictionary = bad.decks[1]
	var fake_y: float = float(d1["y"]) + 0.5
	bad.limbs.append({"pts": [bad.base + Vector3(6.0, fake_y - bad.base.y, 0), bad.base + Vector3(14.0, fake_y - bad.base.y, 0)],
			"rads": [1.0, 1.0], "a": 0.0})
	ok(_limbs_through_decks(bad) > 0, "negative: a limb through a deck is caught")


static func _limbs_through_decks(t: SkTree) -> int:
	var n := 0
	for limb: Dictionary in t.limbs:
		var pts: Array = limb["pts"]
		var rads: Array = limb["rads"]
		for i in pts.size():
			var p: Vector3 = pts[i]
			var r: float = rads[i]
			for d: Dictionary in t.decks:
				var rc := Vector2(p.x - t.base.x, p.z - t.base.z).length()
				if rc < float(d["r_in"]) + 0.5 or rc > float(d["r_out"]):
					continue
				var top := p.y + r
				var bot := p.y - r
				if top > float(d["y"]) - 0.3 and bot < float(d["y"]) + 2.0:
					n += 1
	return n


## A walker climbs the first ramp turn from the ground to the first deck, steering point to point.
func _walk_ramp() -> void:
	var w := CharacterBody3D.new()
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.36
	cap.height = 1.8
	cs.shape = cap
	cs.position = Vector3(0, 0.9, 0)
	w.add_child(cs)
	w.floor_max_angle = deg_to_rad(46.0)
	w.floor_snap_length = 0.5
	world.add_child(w)
	var pts: Array = T.ramps[0]
	w.global_position = (pts[0] as Vector3) + Vector3(0, 0.3, 0)
	var target_i := 1
	var frames := 0
	var stuck := 0
	var last := w.global_position
	while target_i < pts.size() and frames < 7000:
		var tgt: Vector3 = pts[target_i]
		var to := Vector3(tgt.x - w.global_position.x, 0, tgt.z - w.global_position.z)
		if to.length() < 1.2:
			target_i += 1
			continue
		var v := to.normalized() * 4.0
		w.velocity = Vector3(v.x, w.velocity.y - 9.8 / 60.0, v.z)
		if w.is_on_floor():
			w.velocity.y = minf(w.velocity.y, 0.0)
		w.move_and_slide()
		await physics_frame
		frames += 1
		if frames % 120 == 0:
			if w.global_position.distance_to(last) < 0.5:
				stuck += 1
			last = w.global_position
	var deck_y: float = T.decks[0]["y"]
	ok(target_i >= pts.size(), "walker follows the ramp to its end (%d of %d points, %d frames)" % [target_i, pts.size(), frames])
	ok(absf(w.global_position.y - deck_y) < 1.0, "walker reaches the first deck's level (%.1f vs %.1f)" % [w.global_position.y, deck_y])
	ok(stuck == 0, "walker never stuck on the ramp (%d)" % stuck)
	w.queue_free()


## The lift visits every stop, ground to rookery.
func _lift() -> void:
	var seen := {}
	for i in 60 * 60 * 6:
		T.step(1.0 / 60.0)
		var y := T.lift_y
		for k in T.lift_stops.size():
			if absf(y - float(T.lift_stops[k])) < 0.05:
				seen[k] = true
		if seen.size() == T.lift_stops.size():
			break
	ok(seen.size() == T.lift_stops.size(), "lift reaches all %d stops (%d)" % [T.lift_stops.size(), seen.size()])
	ok(absf(float(T.lift_stops[T.lift_stops.size() - 1]) - float(T.rookery["y"])) < 0.01, "lift's top stop is the rookery")


## Flight: mount a rookery flyer, take wing, fly straight at the ring and be turned back short of the crest, stay
## under the ceiling while climbing, come down to the valley floor and land, dismount.
func _flight() -> void:
	var cam := Camera3D.new()
	world.add_child(cam)
	var r := SkRider.new()
	r.setup(L, G, T, cam)
	world.add_child(r)
	r.active = false    # no keyboard: the test drives r.step
	await physics_frame
	ok(r.mountable.size() >= 6, "rookery has its flyers to mount (%d)" % r.mountable.size())
	if r.mountable.is_empty():
		return
	# the flyers waiting on the rookery move at their idle (their players are manual: the rider steps them); one held
	# as ridden and not flown is not stepped, which shows the measure can see a frozen clip
	var held: Dictionary = r.mountable[r.mountable.size() - 1]
	held["ridden"] = true
	var t_before: Array = []
	for mbx: Dictionary in r.mountable:
		t_before.append(((mbx["rec"] as Dictionary)["anim_player"] as AnimationPlayer).current_animation_position)
	for i in 40:
		await process_frame
	var frozen := 0
	for k in r.mountable.size() - 1:
		var apx: AnimationPlayer = (r.mountable[k]["rec"] as Dictionary)["anim_player"]
		if absf(apx.current_animation_position - float(t_before[k])) < 0.001:
			frozen += 1
	ok(frozen == 0, "the rookery's waiting flyers move at their idle (%d of %d frozen)" % [frozen, r.mountable.size() - 1])
	var held_ap: AnimationPlayer = (held["rec"] as Dictionary)["anim_player"]
	ok(absf(held_ap.current_animation_position - float(t_before[t_before.size() - 1])) < 0.001,
			"negative: a flyer nobody steps stays frozen")
	held["ridden"] = false
	var mb: Dictionary = r.mountable[0]
	r.walker.global_position = (mb["root"] as Node3D).global_position + Vector3(1.5, 1.0, 0)
	var near := r.nearest_mountable(r.walker.global_position)
	ok(not near.is_empty(), "a flyer is within reach on the rookery")
	ok(r.mount(near), "mount succeeds")
	# take off and climb a little
	for i in 60:
		r.step(1.0 / 60.0, Vector2(0, 1), 1.0, false)
		await physics_frame
	ok(r.flying, "flyer is airborne after take-off")
	# fly level above the crests, straight east at the ring, fast, for 90 s (lower, the mountains' faces stop it first)
	r.walker.global_position = Vector3(T.base.x, 600.0, T.base.z)
	r.yaw = -PI * 0.5    # facing +x (fwd = (-sin(yaw), 0, -cos(yaw)))
	r.pitch = 0.0
	var max_d := 0.0
	var pushed := false
	for i in 60 * 90:
		r.step(1.0 / 60.0, Vector2(0, 1), 0.0, true)
		if i % 4 == 0:
			await physics_frame
		var p := r.walker.global_position
		max_d = maxf(max_d, SkLayout.ring_d(p.x, p.z))
		if r.bound_push.length() > 0.1:
			pushed = true
	ok(pushed, "the valley's wall pushed the flyer back")
	ok(max_d < SkLayout.FLY_WALL + 120.0, "flyer held inside the ring (max %.0f m vs crest %.0f)" % [max_d, SkLayout.RING_CREST])
	# climb hard for 60 s: held under the ceiling
	var max_y := -INF
	for i in 60 * 60:
		r.step(1.0 / 60.0, Vector2(0, 0.2), 1.0, false)
		if i % 4 == 0:
			await physics_frame
		max_y = maxf(max_y, r.walker.global_position.y)
	ok(max_y < SkLayout.FLY_CEIL + 30.0, "flyer held under the ceiling (max %.0f m)" % max_y)
	# fly back over the valley floor and descend to land
	r.walker.global_position = Vector3(-300.0, 120.0, 300.0)
	r.pitch = 0.0
	var landed := false
	for i in 60 * 40:
		r.step(1.0 / 60.0, Vector2.ZERO, -1.0, false)
		await physics_frame
		if not r.flying:
			landed = true
			break
	ok(landed, "flyer descends and lands on the valley floor")
	var gy := G.height_at(r.walker.global_position.x, r.walker.global_position.z)
	ok(absf(r.walker.global_position.y - 0.9 - gy) < 1.5, "landed on the ground (%.1f above it)" % (r.walker.global_position.y - 0.9 - gy))
	ok(r.dismount(), "dismount succeeds")
	ok(r.mounted.is_empty() and not bool(mb["ridden"]), "flyer is free again after dismount")
	r.queue_free()


## The sites: built, seated on the ground, the arch open to fly through, the log bridge walkable over the river,
## the forest kept off the river, the pads and the rocks.
func _sites() -> void:
	ok(S.huts.size() >= 25, "the villages have their houses (%d)" % S.huts.size())
	ok(S.trees > 600, "the valley has its forest (%d trees)" % S.trees)
	ok(S.bamboo > 25, "the bamboo stand has its clumps (%d)" % S.bamboo)
	ok(S.rice > 3000, "the fields have their crops (%d tufts)" % S.rice)
	ok(S.rocks.size() >= 12, "the rock garden has its formations (%d)" % S.rocks.size())
	var spiders := 0
	var bats := 0
	for f: Dictionary in S.fauna_spots:
		if String(f["kind"]) == "spider":
			spiders += 1
		elif String(f["kind"]) == "bat":
			bats += 1
	ok(spiders >= 3 and bats >= 5, "spider nest and bat roost have their places (%d spiders, %d bats)" % [spiders, bats])
	# ground-level huts sit on the ground (stilt houses' decks 1.8 m over it)
	var floating := 0
	for h: Dictionary in S.huts:
		var at: Vector3 = h["at"]
		var gyv := G.height_at(at.x, at.z)
		var lift := at.y - gyv
		if String(h["site"]) == "farm":
			lift -= 1.8
		if absf(lift) > 0.8:
			floating += 1
	ok(floating == 0, "huts seated on the ground (%d off)" % floating)
	# paddies: level water over the highest ground under each, none cut into a slope (the owner saw one clip)
	var clipped := 0
	for pc: Vector3 in S.paddy_plots:
		for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(0, 0), Vector2(0.5, -0.5)]:
			if G.height_at(pc.x + q.x * 10.0, pc.z + q.y * 10.0) > pc.y - 0.02:
				clipped += 1
	ok(S.paddy_plots.size() >= 10 and clipped == 0, "paddies stand on the flat, none in a slope (%d plots, %d clipped)" % [S.paddy_plots.size(), clipped])
	# rocks stand into the ground (their feet below the surface)
	var perched := 0
	for r: Dictionary in S.rocks:
		var at: Vector3 = r["at"]
		if at.y > G.height_at(at.x, at.z) + 0.1:
			perched += 1
	ok(perched == 0, "rocks rooted in the ground (%d perched)" % perched)
	# the arch: a ray across its opening (along its normal) at 20 m above the ground is clear; one through the crown
	# is not (the negative)
	var space := world.get_world_3d().direct_space_state
	var ac: Vector3 = S.arch["centre"]
	var ax: Vector3 = S.arch["axis"]
	var perp := Vector3(-ax.z, 0, ax.x)
	var clear := 0
	for k in 5:
		var off := ax * (float(k) - 2.0) * 4.0
		var h := ac + off + Vector3(0, 20.0, 0)
		var q := PhysicsRayQueryParameters3D.create(h - perp * 16.0, h + perp * 16.0)
		var hit := space.intersect_ray(q)
		if hit.is_empty():
			clear += 1
		else:
			print("  arch ray %d blocked at %s by %s" % [k, hit["position"], (hit["collider"] as Node).name])
	ok(clear == 5, "the arch's opening is clear to fly through (%d of 5 rays)" % clear)
	var crown := Vector3(ac.x, float(S.arch["crown_y"]), ac.z)
	var qc := PhysicsRayQueryParameters3D.create(crown - perp * 16.0, crown + perp * 16.0)
	ok(not space.intersect_ray(qc).is_empty(), "negative: a ray through the arch's crown is blocked")
	# the log bridge spans the river above its water
	var lb: Dictionary = S.log_bridge
	var walk: Array = lb["walk"]
	var lowest := INF
	for p: Vector3 in walk:
		lowest = minf(lowest, p.y)
	ok(lowest > float(lb["river_y"]) + 1.0, "log bridge's walk stays above the water (%.1f over it)" % (lowest - float(lb["river_y"])))
	var a: Vector3 = lb["a"]
	var b: Vector3 = lb["b"]
	ok(float(L.river_near(a.x, a.z)["d"]) > SkLayout.RIVER_HALF_W and float(L.river_near(b.x, b.z)["d"]) > SkLayout.RIVER_HALF_W,
			"log bridge's ends rest on the banks")
	# walk the log
	var w := CharacterBody3D.new()
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.36
	cap.height = 1.8
	cs.shape = cap
	cs.position = Vector3(0, 0.9, 0)
	w.add_child(cs)
	w.floor_snap_length = 0.5
	world.add_child(w)
	w.global_position = (walk[0] as Vector3) + Vector3(0, 0.3, 0)
	var ti := 1
	var frames := 0
	while ti < walk.size() and frames < 3000:
		var tgt: Vector3 = walk[ti]
		var to := Vector3(tgt.x - w.global_position.x, 0, tgt.z - w.global_position.z)
		if to.length() < 0.8:
			ti += 1
			continue
		var v := to.normalized() * 2.0
		w.velocity = Vector3(v.x, w.velocity.y - 9.8 / 60.0, v.z)
		if w.is_on_floor():
			w.velocity.y = minf(w.velocity.y, 0.0)
		w.move_and_slide()
		await physics_frame
		frames += 1
	ok(ti >= walk.size() and w.global_position.y > float(lb["river_y"]) + 1.0,
			"a walker crosses the log bridge dry (%d of %d points, %.1f m)" % [ti, walk.size(), w.global_position.y])
	w.queue_free()
	# no tree on the river, in the villages or by the falls
	var bad := 0
	for p: Vector3 in S.tree_pts:
		if float(L.river_near(p.x, p.z)["d"]) < SkLayout.RIVER_HALF_W + 2.0:
			bad += 1
		for k: String in ["farm", "tribal", "tree"]:
			if Vector2(p.x, p.z).distance_to(L.sites[k]["at"] as Vector2) < float(L.sites[k]["pad"]) * 0.8:
				bad += 1
	ok(S.tree_pts.size() == S.trees, "every tree recorded (%d of %d)" % [S.tree_pts.size(), S.trees])
	ok(bad == 0, "no tree in the river or on a pad (%d)" % bad)


## The townsfolk and the wild things: forty named Wingclaw riders, every one in bed at 02:00, every adult at work at
## 10:00 doing a trade (not idling), every plan reachable on the walk graph, a day at the game's clock in which every
## trade is at its place for its meals, work, company and sleep and nobody walks through the air; spiders, bats and
## soarers spawned; bats hanging by day and out by night.
func _town() -> void:
	var tw := SkTown.new()
	tw.setup(L, G, T, S)
	world.add_child(tw)
	await process_frame
	ok(tw.people.size() == 40, "forty townsfolk (%d)" % tw.people.size())
	var unnamed := 0
	var not_riders := 0
	var names := {}
	for p: Dictionary in tw.people:
		if String(p["person_name"]).strip_edges() == "":
			unnamed += 1
		if String(p["name_culture"]) != "riders":
			not_riders += 1
		names[String(p["person_name"])] = true
	ok(unnamed == 0, "every townsperson named (%d unnamed)" % unnamed)
	ok(not_riders == 0, "every name from the riders' tongue (%d not)" % not_riders)
	ok(names.size() >= 36, "names mostly distinct (%d distinct of %d)" % [names.size(), tw.people.size()])
	var first_word := String(tw.people[3]["person_name"]).split(" ")[0]
	ok(not tw.find_by_name(first_word).is_empty(), "find_by_name finds '%s'" % first_word)
	# beds and work by the hour
	tw.warp(2.0)
	ok(tw.off_bed_sleepers() == 0, "nobody asleep off their bed at 02:00 (%d)" % tw.off_bed_sleepers())
	var sleeping := 0
	for p: Dictionary in tw.people:
		if String(p["act"]) == "sleep":
			sleeping += 1
	ok(sleeping == 40, "everyone asleep at 02:00 (%d)" % sleeping)
	tw.warp(10.0)
	var idle_workers := 0
	var at_work := 0
	for p: Dictionary in tw.people:
		if String(p["act"]) == "work":
			at_work += 1
			if String(p["clip"]) in ["idle", "", "sleep"]:
				idle_workers += 1
	ok(at_work == 40, "everyone at work at 10:00 (%d)" % at_work)
	ok(idle_workers == 0, "no worker idling at a work spot (%d)" % idle_workers)
	# there are no seats on the decks: who sits down to a meal, to a council or to the evening's talk sits on the boards
	var sat := 0
	var on_air := {}
	for h: float in [6.3, 9.0, 12.3, 18.4, 20.0]:
		tw.warp(h)
		for p: Dictionary in tw.people:
			if String(p["clip"]).contains("sit"):
				sat += 1
				if not String(p["clip"]).begins_with("sit_floor"):
					on_air[String(p["clip"])] = true
	ok(sat > 60 and on_air.is_empty(), "who sits sits on the boards (%d do through the day; as on a chair: %s)" % [sat, ", ".join(PackedStringArray(on_air.keys()))])
	# every plan of the day reachable from home on the walk graph
	var unreachable := 0
	for p: Dictionary in tw.people:
		for h: float in [2.0, 6.3, 9.0, 12.3, 15.0, 18.4, 20.0]:
			var pl := tw.plan_for(p, h)
			if tw.astar.get_id_path(int(p["home"]), int(pl["node"])).is_empty():
				unreachable += 1
	ok(unreachable == 0, "every plan reachable on the walk graph (%d not)" % unreachable)
	# a day at the game's own clock (KGamePace: walks take their real time, 20 game seconds a world second), never a
	# rate of the test's own: a test at 6x passed while the farmers made 8% of their meals at the game's speed. Each
	# trade's share of every act's hours spent at its place, and nobody walking through the air on the way.
	var game_x: float = 1440.0 / float(load("res://krator/game_pace.gd").get("DAY_REAL_MIN"))
	ok(absf(tw.clock_x - game_x) < 0.01, "the town plans its walks at the game's clock (%.1fx)" % tw.clock_x)
	var day := _day_shares(tw, 5.0, 29.0)
	var shares: Dictionary = day["shares"]
	for r: String in shares:
		var line := "  day %-13s" % r
		for act: String in ["eat", "work", "company", "sleep"]:
			line += " %s %3.0f%%" % [act, 100.0 * float((shares[r] as Dictionary).get(act, 1.0))]
		line += "  walking %3.0f%% of the waking day" % (100.0 * float((day["way"] as Dictionary).get(r, 0.0)))
		print(line)
	# meals and bed start on time (people leave early for them); work and company give up the walks' time, so their
	# floors are lower; sleep gives up the walk to breakfast. Company is the lowest: the children's evening is an hour
	# and their walk home to the far platforms takes about half of it (measured 50% on 2026-12-17)
	var floors := {"eat": 0.9, "work": 0.75, "company": 0.4, "sleep": 0.85}
	var worst_way := 0.0
	var worst_way_r := ""
	for r: String in day["way"]:
		if float(day["way"][r]) > worst_way:
			worst_way = float(day["way"][r])
			worst_way_r = r
	ok(worst_way <= 0.15, "no trade walks more than 15%% of its waking day (worst %s %.0f%%; sim-integration C6b)" % [worst_way_r,
			100.0 * worst_way])
	for act: String in floors:
		var worst := 1.0
		var worst_r := ""
		for r: String in shares:
			var s: float = (shares[r] as Dictionary).get(act, 1.0)
			if s < worst:
				worst = s
				worst_r = r
		ok(worst >= float(floors[act]), "every trade at its place for %s (worst %s %.0f%%, floor %.0f%%)" % [act, worst_r,
				100.0 * worst, 100.0 * float(floors[act])])
	ok(int(day["airborne"]) == 0, "nobody walks through the air over the day (%d samples)" % int(day["airborne"]))
	ok(float(day["min_walk_sep"]) >= 0.55, "walkers do not walk inside one another over the day (min sep %.2f m, %d moving pairs checked)" % [
		float(day["min_walk_sep"]), int(day["walk_pairs"])])
	# negative: two walkers placed on the same spot are caught by the walker separation metric
	ok(_min_walker_sep([{"moving": true, "pos": Vector3(1, 10, 1)}, {"moving": true, "pos": Vector3(1.1, 10, 1)}]) < 0.55,
		"negative: two walkers 0.10 m apart are caught")
	# food stores (CARGO.md): meals draw food out of bounded stores with zero overflow, and an empty store draws no food
	ok(tw.meals_served >= 80 and tw.food_consumed_kg > 30.0,
		"meals draw real food out of bounded stores (%d meals served, %.1f kg consumed)" % [tw.meals_served, tw.food_consumed_kg])
	ok(tw.store_overflow_kg("hearth") <= 0.001 and tw.store_overflow_kg("granary") <= 0.001
		and tw.store_stock_kg("hearth") <= tw.store_cap_kg("hearth") + 0.01
		and tw.store_stock_kg("granary") <= tw.store_cap_kg("granary") + 0.01,
		"food stores respect container capacities with zero overflow (hearth %.1f/%.1f kg, granary %.1f/%.1f kg)" % [
			tw.store_stock_kg("hearth"), tw.store_cap_kg("hearth"), tw.store_stock_kg("granary"), tw.store_cap_kg("granary")])
	tw.warp(18.5)
	var fed_props := tw.people.filter(func(p: Dictionary) -> bool: return String(p["act"]) == "eat" and not (p.get("prop", {}) as Dictionary).is_empty()).size()
	ok(fed_props == 40, "all 40 diners have drawn food props when stores have food (%d/40)" % fed_props)
	var saved_hg := float((tw.stores["hearth"]["stock"] as Dictionary)["grain"])
	var saved_hm := float((tw.stores["hearth"]["stock"] as Dictionary)["meat"])
	tw.set_store_stock("hearth", 0.0, 0.0)
	tw.warp(18.5)
	var empty_tree_props := tw.people.filter(func(p: Dictionary) -> bool: return not bool(p["farm"]) and String(p["act"]) == "eat" and not (p.get("prop", {}) as Dictionary).is_empty()).size()
	ok(empty_tree_props == 0 and not (tw.stores["hearth"]["cargo_node"] as Node3D).visible,
		"negative: emptying the hearth larder leaves zero tree diners with drawn food (%d) and hides larder cargo" % empty_tree_props)
	tw.set_store_stock("hearth", saved_hg, saved_hm)
	# the evening's company as that day walked to it: the farmers and the children are there by seven, the tree's grown-ups
	# climb to the council deck for most of an hour, and the children are in bed by then
	var twos: Dictionary = day["twos"]
	ok(int(twos[19.0]) == 16 and int(twos[20.0]) == 34,
			"the evening's company is in twos, both sitting or both standing, turned to each other near enough to talk (%d of 16 at 19:00, %d of 34 at 20:00)" % [
			twos[19.0], twos[20.0]])
	# a jump of the clock sets them down the same way, and they stay so
	tw.warp(20.0)
	for k in 20:
		tw.step(0.25, 20.0, Vector3(0, 9999, 0))
	ok(_in_twos(tw) == int(twos[20.0]), "set down in the evening by a jump of the clock, they face each other still five seconds on (%d of 34)" % _in_twos(tw))
	var nearest := INF
	for p: Dictionary in tw.people:
		for q: Dictionary in tw.people:
			if int(q["i"]) > int(p["i"]) and String(p["act"]) == "company" and String(q["act"]) == "company":
				nearest = minf(nearest, (p["pos"] as Vector3).distance_to(q["pos"]))
	ok(nearest > 1.2, "nobody in it on top of anybody else (the nearest two %.2f m apart)" % nearest)
	# negative: one of them turned to the rail leaves two with nobody to talk to
	tw.people[0]["yaw"] = float(tw.people[0]["yaw"]) + PI * 0.5
	ok(_in_twos(tw) == int(twos[20.0]) - 2, "negative: one turned away leaves two with nobody to talk to (%d in twos)" % _in_twos(tw))
	# negative: the same day with nobody leaving early for meals falls below the floor
	tw.lead = false
	tw.set_clock(game_x)
	var late := _day_shares(tw, 5.0, 13.0)
	var late_eat := 1.0
	for r: String in late["shares"]:
		late_eat = minf(late_eat, float((late["shares"][r] as Dictionary).get("eat", 1.0)))
	ok(late_eat < 0.9, "negative: leaving at the meal's hour makes people late for it (worst %.0f%%)" % (100.0 * late_eat))
	tw.lead = true
	tw.set_clock(game_x)
	# negative: a walker lifted off the valley floor is caught
	tw.warp(10.0)
	var lifted: Dictionary = {}
	for p: Dictionary in tw.people:
		if bool(p["farm"]):
			lifted = p
			break
	var was: Vector3 = lifted["pos"]
	ok(tw.airborne_walkers() == 0, "everyone standing at their place at 10:00 (none counted in the air)")
	lifted["pos"] = was + Vector3(0, 2.0, 0)
	lifted["path"] = [was + Vector3(30.0, 0, 0)]
	lifted["path_i"] = 0
	ok(tw.airborne_walkers() >= 1, "negative: a farmer on the way 2 m above the field counts as in the air")
	lifted["pos"] = was
	lifted["path"] = []
	# the farmers live, eat and keep company at the farm: none of their day is on the tree
	var farm_on_tree := 0
	for p: Dictionary in tw.people:
		if not bool(p["farm"]):
			continue
		for s: Dictionary in p["slots"]:
			var at: Vector3 = s["at"]
			if Vector2(at.x - T.base.x, at.z - T.base.z).length() < 90.0:
				farm_on_tree += 1
	ok(farm_on_tree == 0, "the farmers' day is all at the farm (%d of it on the tree)" % farm_on_tree)
	# the figures (the embodied crowd; needs godot/data/characters/pieces), each where its own person is, also when one is missing
	# from among them
	ok(tw.figures() == 40, "forty figures in the crowd (%d)" % tw.figures())
	_sitting(tw)
	_facing(tw)
	var npcs: Array = tw.crowd.get("npcs")
	for gone in 2:
		tw.step(0.02, 10.0, Vector3.ZERO)
		var astray := 0
		for e: Dictionary in npcs:
			var own: Array = tw.people.filter(func(p: Dictionary) -> bool: return p["id"] == String(e["id"]))
			if own.size() != 1 or e["world_pos"] != own[0]["pos"] or e["talk_name"] != own[0]["person_name"]:
				astray += 1
		ok(astray == 0, "every figure is its own person's (%d of %d not%s)" % [astray, npcs.size(), ", one figure gone" if gone else ""])
		if gone == 0 and not npcs.is_empty():
			(npcs.pop_at(npcs.size() / 2)["actor"] as Node).queue_free()
	# lights: on only where people are awake after dark
	tw.warp(20.0)
	tw.sync_lights(-0.3)
	var lit := 0
	for l: Dictionary in tw.lights:
		if (l["light"] as Light3D).visible:
			lit += 1
	ok(lit >= 6, "council lanterns lit in the evening company (%d)" % lit)
	tw.warp(2.0)
	tw.sync_lights(-0.4)
	lit = 0
	for l: Dictionary in tw.lights:
		if (l["light"] as Light3D).visible:
			lit += 1
	ok(lit == 0, "every light out while all sleep (%d lit)" % lit)
	tw.warp(12.3)
	tw.sync_lights(0.9)
	lit = 0
	for l: Dictionary in tw.lights:
		if (l["light"] as Light3D).visible:
			lit += 1
	ok(lit == 0, "no lamp by day (%d lit)" % lit)
	# the wild things
	var fa := SkFauna.new()
	fa.setup(L, G, S)
	world.add_child(fa)
	await process_frame
	ok(fa.spiders.size() >= 3, "spiders in the nest (%d)" % fa.spiders.size())
	ok(fa.bats.size() >= 5, "bats in the roost (%d)" % fa.bats.size())
	ok(fa.soarers.size() >= 6, "wild flyers and dragonflies (%d)" % fa.soarers.size())
	for i in 30:
		fa.step(1.0 / 30.0, 0.6, Vector3.ZERO)
	var hanging := 0
	for b: Dictionary in fa.bats:
		if String(b["state"]) == "hang":
			hanging += 1
	ok(hanging == fa.bats.size(), "by day the bats hang in the roost (%d of %d)" % [hanging, fa.bats.size()])
	for i in 60 * 50:
		fa.step(1.0 / 30.0, -0.2, Vector3.ZERO)
	var out := 0
	for b: Dictionary in fa.bats:
		if String(b["state"]) in ["out", "night"]:
			out += 1
	ok(out == fa.bats.size(), "by night the bats are out (%d of %d)" % [out, fa.bats.size()])
	var off_ground := 0
	for s: Dictionary in fa.spiders:
		var sp: Vector3 = s["pos"]
		if absf(sp.y - G.height_at(sp.x, sp.z)) > 0.2:
			off_ground += 1
	ok(off_ground == 0, "spiders stand on the ground (%d off)" % off_ground)
	tw.queue_free()
	fa.queue_free()


## Whoever sits (at a meal, in the evening's company) sits on the deck, the threshing floor or the field: there is nothing else
## there to sit on. As they are drawn: from among them, from 45 m off (the far meshes) and at the farm.
func _sitting(tw: SkTown) -> void:
	var GroundSit: GDScript = load("res://tests/character/ground_sit_test.gd")
	var farm := Vector3.ZERO
	for p: Dictionary in tw.people:
		if bool(p["farm"]):
			farm = (p["floor_seat"] as Dictionary)["at"]
	for h: float in [12.3, 18.5, 20.0]:
		tw.warp(h)
		var seen := {}
		var worst := 0.0
		var nearest := INF
		for from: Vector3 in [tw.hearth + Vector3(0, 1.6, 0), tw.hearth + Vector3(45.0, 4.0, 0), farm + Vector3(3.0, 1.6, 3.0)]:
			for k in 20:
				tw.call("_sync_crowd", 1.0 / 30.0, from)
			var npcs: Array = tw.crowd.get("npcs")
			for i in tw.people.size():
				if String(tw.people[i]["clip"]).contains("sit") and (npcs[i]["actor"] as Node3D).visible:
					seen[i] = true
					worst = maxf(worst, GroundSit.seat_of(npcs[i]).x)
		for i: int in seen:
			for j: int in seen:
				if i < j:
					nearest = minf(nearest, (tw.people[i]["pos"] as Vector3).distance_to(tw.people[j]["pos"]))
		ok(seen.size() >= 15 and worst < 0.25, "at %.1f h the %d who sit do so on what is under them (the highest hips %.0f cm over it)" % [h, seen.size(), worst * 100.0])
		ok(nearest > 0.8, "and none of them in another's place (the nearest two %.2f m apart)" % nearest)


## Who eats or keeps company looks at somebody: at a meal at the one across, in the evening and in council at one who looks
## back. The farmers look over their threshing floor. (Yaw 0 looks along +Z: turned as the ring's angle, half of them looked
## at the trunk or over the rail.)
func _facing(tw: SkTown) -> void:
	for at: Array in [[6.6, "eat"], [12.3, "eat"], [18.5, "eat"], [19.2, "company"], [10.0, "council"], [10.0, "play"]]:
		tw.warp(at[0])
		var here: Array = tw.people.filter(func(p: Dictionary) -> bool:
			if bool(p["farm"]):
				return false
			if at[1] == "council":
				return String(p["role"]) == "elder"
			if at[1] == "play":
				return String(p["role"]) == "child"
			if at[1] == "eat" and absf(float(at[0]) - 12.3) < 0.2:
				return String(p["act"]) == "eat" and int(p.get("lunch_k", -1)) >= 0
			return String(p["act"]) == at[1])
		var alone := 0
		var off := 0.0
		for p: Dictionary in here:
			var best := INF
			for q: Dictionary in here:
				if q != p and _off_of(p, q["pos"]) < best and (p["pos"] as Vector3).distance_to(q["pos"]) < 2.6 and _off_of(q, p["pos"]) < 50.0:
					best = _off_of(p, q["pos"])
			if best > 35.0:
				alone += 1
			else:
				off = maxf(off, best)
		ok(here.size() >= 4 and alone == 0, "at %.1f h each of the %d at %s looks at one who looks back (%d do not; at most %.0f degrees off)" % [at[0],
				here.size(), at[1], alone, off])
	# negative: a child turned away at play is caught
	tw.warp(10.0)
	var kids: Array = tw.people.filter(func(p: Dictionary) -> bool: return String(p["role"]) == "child")
	var saved_yaw := float(kids[0]["yaw"])
	kids[0]["yaw"] = saved_yaw + PI
	var kid_alone := 0
	for p: Dictionary in kids:
		var best_k := INF
		for q: Dictionary in kids:
			if q != p and (p["pos"] as Vector3).distance_to(q["pos"]) < 2.6 and _off_of(q, p["pos"]) < 50.0:
				best_k = minf(best_k, _off_of(p, q["pos"]))
		if best_k > 35.0:
			kid_alone += 1
	kids[0]["yaw"] = saved_yaw
	ok(kid_alone >= 2, "negative: a child turned away at play leaves a pair without facing partners (%d)" % kid_alone)
	tw.warp(18.5)
	var floor_at := Vector3.ZERO
	var farmers: Array = tw.people.filter(func(p: Dictionary) -> bool: return bool(p["farm"]))
	for p: Dictionary in farmers:
		floor_at += (p["pos"] as Vector3) / float(farmers.size())
	var away := 0
	for p: Dictionary in farmers:
		away += int(_off_of(p, floor_at) > 60.0)
	ok(away == 0, "the farmers at supper look over their threshing floor (%d do not)" % away)
	# one who walks there and sits down is turned the same way
	var one: Dictionary = tw.people[0]
	var want: float = one["yaw"]
	one["yaw"] = want + 2.0
	for k in 90:
		tw.call("_move", one, 1.0 / 30.0)
	ok(absf(angle_difference(float(one["yaw"]), want)) < 0.02, "and one who comes to their seat turns so")


## Degrees between where a person looks and a place.
static func _off_of(p: Dictionary, to: Vector3) -> float:
	var d := to - (p["pos"] as Vector3)
	return rad_to_deg(absf(angle_difference(float(p["yaw"]), atan2(d.x, d.z))))


## Steps the town from `from_h` to `to_h` at its own clock in one-second steps. For each trade and act: the share of the
## act's scheduled hours (SkTown.scheduled) its people spent standing at the act's place; and the share of its waking
## hours spent on the way (walking or on the lift). Also counts the samples with someone in the air
## (SkTown.airborne_walkers), and those in twos (_in_twos) at two hours of the evening.
func _day_shares(tw: SkTown, from_h: float, to_h: float) -> Dictionary:
	tw.warp(from_h)
	var hr := from_h
	var dt := 1.0
	var tally := {}
	var way := {}
	var airborne := 0
	var twos := {}
	var min_walk_sep := INF
	var walk_pairs := 0
	while hr < to_h:
		hr += tw.clock_x * dt / 3600.0
		tw.step(dt, hr, Vector3(0, 9999, 0))
		airborne += tw.airborne_walkers()
		var ws := _min_walker_sep(tw.people)
		if is_finite(ws):
			min_walk_sep = minf(min_walk_sep, ws)
			walk_pairs += 1
		for h: float in [19.0, 20.0]:
			if hr >= h and not twos.has(h):
				twos[h] = _in_twos(tw)
		for p: Dictionary in tw.people:
			var s := tw.scheduled(p, hr)
			var key := "%s|%s" % [p["role"], s["act"]]
			if not tally.has(key):
				tally[key] = [0, 0]
			(tally[key] as Array)[0] += 1
			if not bool(p["moving"]) and (p["pos"] as Vector3).distance_to(s["at"] as Vector3) < 0.6:
				(tally[key] as Array)[1] += 1
			if String(s["act"]) != "sleep":
				var r: String = p["role"]
				if not way.has(r):
					way[r] = [0, 0]
				(way[r] as Array)[0] += 1
				if int(p["path_i"]) < (p["path"] as Array).size():
					(way[r] as Array)[1] += 1
	var way_share := {}
	for r: String in way:
		way_share[r] = float(way[r][1]) / float(maxi(1, int(way[r][0])))
	var shares := {}
	for key: String in tally:
		var r := key.get_slice("|", 0)
		if not shares.has(r):
			shares[r] = {}
		var v: Array = tally[key]
		(shares[r] as Dictionary)[key.get_slice("|", 1)] = float(v[1]) / float(maxi(1, int(v[0])))
	return {"shares": shares, "airborne": airborne, "way": way_share, "twos": twos, "min_walk_sep": min_walk_sep, "walk_pairs": walk_pairs}


static func _min_walker_sep(people: Array) -> float:
	var best := INF
	for i in range(people.size()):
		var p: Dictionary = people[i]
		if not bool(p.get("moving", false)):
			continue
		var pp: Vector3 = p["pos"]
		for j in range(i + 1, people.size()):
			var q: Dictionary = people[j]
			if not bool(q.get("moving", false)):
				continue
			var qp: Vector3 = q["pos"]
			if absf(pp.y - qp.y) > 1.25:
				continue
			best = minf(best, Vector2(pp.x - qp.x, pp.z - qp.z).length())
	return best


## Those of the evening's company who have someone within 2.4 m (the children keep their places across the hearth's ring), sitting
## or standing as they do, each looking at the other (within 9 degrees).
func _in_twos(tw: SkTown) -> int:
	var here := tw.people.filter(func(p: Dictionary) -> bool: return String(p["act"]) == "company" and not bool(p["moving"]))
	var n := 0
	for p: Dictionary in here:
		for q: Dictionary in here:
			var to := (q["pos"] as Vector3) - (p["pos"] as Vector3)
			if q == p or String(q["clip"]) != String(p["clip"]) or to.length() > 2.4:
				continue
			if absf(angle_difference(float(p["yaw"]), atan2(to.x, to.z))) < 0.16 and absf(angle_difference(float(q["yaw"]), atan2(-to.x, -to.z))) < 0.16:
				n += 1
				break
	return n
