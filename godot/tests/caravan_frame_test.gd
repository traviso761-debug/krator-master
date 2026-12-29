extends SceneTree
## A caravan stands where its station does (krator/caravan_spawner.gd, own_frame). A station's builder lays its caravans' tracks in the station's own
## frame. On the station's page that frame is the world's; the open world stands the station tens of kilometres off, and until 2026-12-29 the beasts,
## the carts and the leaders on foot of 37 stations of the Twins, the Catch and the Bowl, and the Devisers' pack mules, went round the world's origin
## instead of their stations:
##   godot --headless --path godot --script res://tests/caravan_frame_test.gd
## Needs the animals and the carts (data/vehicles/fauna.glb, fauna_rigged.glb, carts-sleds.glb: Git LFS); without them it says so and leaves with 77.

const Living := preload("res://catch_twins_bowl/ctb_caravans_and_fauna.gd")
const CampsMount := preload("res://xanadu/xa_godshearth_camps_mount.gd")
const OFF := Vector3(23364.6, 410.0, -18158.4)        # where the Catch's Kolli stands in the open world
const TURN := 0.7
const FRAME_S := 1.0 / 30.0
const TRACK := [Vector2(-70.0, 0.0), Vector2(-10.0, 24.0), Vector2(70.0, -6.0)]
const MOVING := ["yuni_high_wagon", "dasri_nomad_dromedary", "donkey"]
const HALTED := ["donkey", "xanadu_camel_caravan"]
const WELL := Vector2(24.0, 60.0)

var passes := 0
var fails := 0


## the ground of the station, in its own frame
class Slope extends RefCounted:
	func terrain_h(x: float, z: float) -> float:
		return 2.0 * sin(x * 0.03) + 0.05 * z

	func water_h(_x: float, _z: float) -> float:
		return -1.0e6


func ok(label: String, good: bool, detail := "") -> void:
	passes += 1 if good else 0
	fails += 0 if good else 1
	print("%s  %s  (%s)" % ["PASS" if good else "FAIL", label, detail])


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	var home := _station(Transform3D.IDENTITY, true)
	if home["n"] < MOVING.size() + HALTED.size():
		print("NOT CHECKED: the animals' or the carts' pack is not here (%d of %d stand; git lfs pull --include=\"godot/data/vehicles/*\")" % [home["n"], MOVING.size() + HALTED.size()])
		quit(77)
		return
	var far := _station(Transform3D(Basis(Vector3.UP, TURN), OFF), true)
	var old := _station(Transform3D(Basis(Vector3.UP, TURN), OFF), false)

	ok("a caravan of a station far off, on its way and at the well, stands on its track and on its station's ground", far["off"] < 3.0 and far["up"] < 0.6,
		"%d animals, carts and leaders: %.2f m off the track at most, %.2f m over or under the ground" % [far["at"].size(), far["off"], far["up"]])
	ok("  as on the station's own page", home["off"] < 3.0 and home["up"] < 0.6, "%.2f m and %.2f m" % [home["off"], home["up"]])
	var most := 0.0
	var turned := 0.0
	for i in mini(home["at"].size(), far["at"].size()):
		var a: Transform3D = home["at"][i]
		var b: Transform3D = far["at"][i]
		most = maxf(most, a.origin.distance_to(b.origin))
		turned = maxf(turned, a.basis.get_rotation_quaternion().angle_to(b.basis.get_rotation_quaternion()))
	ok("each at the same place of the station as there, turned as there, the world shifted under them half way", home["at"].size() == far["at"].size() and most < 0.05 and rad_to_deg(turned) < 0.5,
		"%.1f cm and %.2f degrees at most" % [100.0 * most, rad_to_deg(turned)])
	ok("  negative: with the track read in the world's frame they are kilometres off", old["off"] > 1000.0, "%.0f m" % old["off"])

	# the Devisers' camp, whose eight pack mules walk from its yard to the gorge road
	var anchor := Node3D.new()
	anchor.transform = Transform3D(Basis(Vector3.UP, TURN), OFF)
	root.add_child(anchor)
	var slope := Slope.new()
	var host := CampsMount.mount_devisers_camp(anchor, Callable(slope, "terrain_h"), "summer")
	await process_frame
	var camp: RefCounted = host.get_meta("camp_builder")
	var units: Array = camp.get("mule_units")
	var rigged := units.filter(func(u: Dictionary) -> bool: return not bool(u["procedural"]))
	ok("the Devisers' camp has its pack mules", units.size() == 8 and rigged.size() == 8, "%d, %d of them animals of the pack" % [units.size(), rigged.size()])
	if not rigged.is_empty():
		var route: PackedVector3Array = camp.get("mule_route")
		for own: bool in [true, false]:
			(camp.get("caravan_spawner") as KratorCaravanSpawner).own_frame = own
			for k in 30:
				camp.call("_step_mules", FRAME_S)
			var worst := 0.0
			for u: Dictionary in rigged:
				worst = maxf(worst, _off(route, host.to_local((u["root"] as Node3D).global_position)))
			if own:
				ok("  they walk their road", worst < 1.0, "%.2f m off it at most" % worst)
			else:
				ok("  negative: with the road read in the world's frame they are kilometres off", worst > 1000.0, "%.0f m" % worst)
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


## a station with a caravan on its way and one at the well, stood at `xf`, looked at after ten seconds: where each stands in the station's frame
func _station(xf: Transform3D, own: bool) -> Dictionary:
	var stand := Node3D.new()
	stand.transform = xf
	root.add_child(stand)
	var slope := Slope.new()
	var living: RefCounted = Living.new()
	var spawner: KratorCaravanSpawner = living.call("ensure_spawner", stand)
	spawner.own_frame = own
	var n := int(living.call("spawn_moving_convoy", stand, slope, MOVING, TRACK, 1.25, 13.5))
	n += int(living.call("spawn_halted_caravan", stand, slope, HALTED, WELL.x, WELL.y, 9.5))
	for k in 300:
		if k == 150:
			stand.position += Vector3(-4096.0, 0.0, 4096.0)        # the open world's origin moves with the walker
		living.call("step", FRAME_S, slope, Vector3.ZERO)
	var got: Array[Transform3D] = []
	var off := 0.0
	var up := 0.0
	var inv := stand.global_transform.affine_inverse()
	for cv: Dictionary in living.get("_convoys"):
		var L: Array = [cv["lead_walker"]]
		for r: Dictionary in cv["rigs"]:
			L.append_array([r["rig"]["beast_root"], r["rig"]["trailer_root"]])
		for nd: Node3D in L.filter(func(q: Variant) -> bool: return q != null):
			var t := inv * nd.global_transform
			got.append(t)
			off = maxf(off, _off(cv["pts"], t.origin))
			up = maxf(up, absf(t.origin.y - slope.terrain_h(t.origin.x, t.origin.z)))
	for hb: Dictionary in living.get("_halted_beasts"):
		for nd: Node3D in [hb["rig"]["beast_root"], hb["rig"]["trailer_root"]].filter(func(q: Variant) -> bool: return q != null):
			var t := inv * nd.global_transform
			got.append(t)
			off = maxf(off, _off(hb["line"], t.origin))
			up = maxf(up, absf(t.origin.y - slope.terrain_h(t.origin.x, t.origin.z)))
	living.call("clear_all")
	stand.queue_free()
	return {"n": n, "at": got, "off": off, "up": up}


## how far a point is from a track, over the ground
func _off(track: PackedVector3Array, p: Vector3) -> float:
	var best := INF
	for i in range(1, track.size()):
		var q := Geometry2D.get_closest_point_to_segment(Vector2(p.x, p.z), Vector2(track[i - 1].x, track[i - 1].z), Vector2(track[i].x, track[i].z))
		best = minf(best, q.distance_to(Vector2(p.x, p.z)))
	return best
