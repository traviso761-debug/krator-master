extends "res://tests/character/setting_off_test.gd"
# Who takes a seat in a town walks up to it, comes to stand before it with his back to it, and sits down: on his feet all the way
# (KratorSimCrowd.seat_person, krator/character/kchar_turn.gd). The town has him in the seat from the very frame in which its place for him is
# before it; the figure that is drawn may be a step or two behind then, for it has first turned about, and it does not swing round on the spot nor
# is it put into the seat from there. Here he is sent to a bench from all sides as Girder's sim sends him (gi_sim_layer.gd), and measured on the
# skeleton as posed. And who gets up again goes off on his feet too.
#   python tools/harness.py lock --lane auto --stall 60 --desc "sitting down" -- godot --headless --path godot --script res://tests/character/sits_down_test.gd
const HIPS := 7.0                          # cm in a sixtieth of a second: his hips against the ground (a walker's go 3, and one's who sits down 5)
const AWAY := 9.0                          # metres to a place he goes to afterwards


## a town that has somebody stand `at`, and at `goes` seconds go to the seat `id` and sit; at `leaves` seconds he goes `off` again
class Town:
	var seats: RefCounted
	var id: String
	var sat: Dictionary
	var stand: Vector3
	var at: Vector3
	var yaw := 0.0
	var moving := false
	var t := 0.0
	var goes := 1.5
	var leaves := INF
	var off := Vector3.ZERO
	var speed := 1.65
	var hops := 1                          # moved only in every so many frames
	var held := false                      # the seat is his: from the slice on in which he sets off for it
	var _hop := 0
	var _dt := 0.0

	func _init(p_seats: RefCounted, p_id: String, from: Vector3, faces: float) -> void:
		seats = p_seats
		id = p_id
		sat = seats.call("frame", id, "social", INF)
		stand = seats.call("stand_spot", id)
		at = from
		yaw = faces

	func step(dt: float) -> void:
		t += dt
		_hop += 1
		_dt += dt
		if _hop % hops != 0:
			return
		held = t >= goes and t < leaves
		var to: Vector3 = stand if held else off
		if held and at != sat["pos"] or t >= leaves:
			if at.distance_to(to) > 0.18:
				var next := at.move_toward(to, speed * _dt)
				yaw = atan2(next.x - at.x, next.z - at.z)
				at = next
				moving = at.distance_to(to) > 0.12
			else:
				at = to
				moving = false
			if held and at == to:
				at = sat["pos"]
				yaw = sat["yaw"]
		_dt = 0.0

	func hand(e: Dictionary, dt: float) -> void:
		e["world_pos"] = at
		e["yaw"] = yaw
		e["moving"] = moving
		e["move_clip"] = "walk"
		if held and not moving:
			KratorSimCrowd.seat_person(e, seats, id, "social", dt)
		else:
			e.erase("seat")
			e["idle_clip"] = "ual_talk"


func _run() -> void:
	await process_frame
	var only := OS.get_cmdline_user_args()
	for who: Array in BODIES:
		if not only.is_empty() and not who[1] in only:
			continue
		if not FileAccess.file_exists("%s/pieces/mpfb_%s/base.glb" % [DIR, who[1]]):
			print("     %s: the body's pieces are not in this checkout" % who[0])
			continue
		walked += 1
		for r: Array in [
				["on a bench from in front of it", 0.46, Vector3(0.0, 0.0, 5.0), PI, 1, DT],
				["on a bench from the side", 0.46, Vector3(4.0, 0.0, 0.3), -PI / 2.0, 1, DT],
				["on a bench from behind it", 0.46, Vector3(2.6, 0.0, -3.0), 0.0, 1, DT],
				["on a bench two steps off, his back to it", 0.46, Vector3(0.3, 0.0, 1.9), 0.0, 1, DT],
				["on a bench three steps off, facing past it", 0.46, Vector3(-1.9, 0.0, 1.6), -PI / 2.0, 1, DT],
				["on a bench a step off", 0.46, Vector3(0.7, 0.0, 0.5), 0.6, 1, DT],
				["on a bench from right before it", 0.46, Vector3(0.1, 0.0, 0.35), PI, 1, DT],
				["onto a cushion", 0.2, Vector3(-3.0, 0.0, 2.0), 0.5, 1, DT],
				["on a bench moved ten times a second", 0.46, Vector3(2.4, 0.0, 2.4), 0.0, 6, DT],
				["on a bench at thirty frames a second", 0.46, Vector3(2.4, 0.0, 2.4), 0.0, 1, 2.0 * DT]]:
			_sits(who[0], who[1], r)
	ok("a body was there to sit down", walked > 0)
	print("sits_down_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	quit(0 if bad == 0 else 1)


func _sits(who: String, g: String, r: Array) -> void:
	var seats := KSeats.new()
	seats.call("add_piece", "hl_rus_log_bench", Vector3.ZERO, 0.0, Vector3(0.62, r[1], 0.3), "", r[1])
	seats.call("link")
	var id := str((seats.get("seats") as Array)[0]["id"])
	var town := Town.new(seats, id, r[2], r[3])
	town.hops = r[4]
	town.leaves = 11.0
	town.off = Vector3(AWAY, 0.0, 3.0)
	var crowd := _pool(g)
	var e: Dictionary = crowd.npcs[0]
	town.sat = seats.call("frame", id, "social", INF, KSeats.legs_of(e["fig"]))      # (on shorter legs one sits so much less far back)
	town.hand(e, 0.0)
	var dt: float = r[5]
	var step := func() -> void:
		town.step(dt)
		town.hand(e, dt)
		crowd.step_external_pool(dt, (e["world_pos"] as Vector3) + Vector3(8.0, 0.0, 0.0), {0: "one"})
	for i in int(1.3 / dt):
		step.call()
	var down := _followed(e, step, 9.0, dt)
	var at_it: float = (e["actor"] as Node3D).position.distance_to(town.sat["pos"])
	var faces: float = absf(angle_difference((e["actor"] as Node3D).rotation.y, town.sat["yaw"]))
	var k := dt / DT
	ok("%s sits down %s: on his feet to it" % [who, r[0]], down["foot"] <= FOOT * k and down["hips"] <= HIPS * k and (r[1] < 0.3 or down["slides"] <= ONE), _said(down))
	ok("... and is in it then, as it is sat in", at_it < 0.01 and faces < 0.02 and e["playing_clip"] == str(town.sat["clip"]), "%.3f m off, %.2f rad, %s" % [at_it, faces, e["playing_clip"]])
	for i in int(0.4 / dt):
		step.call()
	var up := _followed(e, step, 4.0, dt, true)
	ok("... and gets up and goes off", up["foot"] <= FOOT * k and up["hips"] <= HIPS * k, _said(up))
	crowd.free()


# he is watched for `secs`, or as he goes `off`, till he has got going: how far the farthest point of a foot goes in one frame, and his hips, against
# the ground, cm, and when; and how far a foot that stands on the ground slides until he lifts it. (Who goes down onto a cushion crosses his legs)
func _followed(e: Dictionary, step: Callable, secs: float, dt: float, off := false) -> Dictionary:
	var fig: KCharFigure = e["fig"]
	var actor: Node3D = e["actor"]
	var sk := fig.skeleton
	var soles := _soles(fig)
	var out := {"foot": 0.0, "hips": 0.0, "slides": 0.0, "when": 0.0, "clip": ""}
	var was := [[], []]
	var hips_was := Vector3.ZERO
	var on := [false, false]
	var sums := [Vector3.ZERO, Vector3.ZERO]
	for i in int(secs / dt) + 1:
		if i > 0:
			var goes: bool = e.has("turn")
			step.call()
			if off and goes and not e.has("turn"):
				break
		var onto := actor.transform * fig.transform * sk.transform
		var hips := onto * fig._gp(0).origin
		if i > 0:
			out["hips"] = maxf(out["hips"], hips.distance_to(hips_was) * 100.0)
		hips_was = hips
		for side in 2:
			var now := []
			var least := INF
			var low := 0
			for p: Array in soles[side]:
				now.append(onto * (fig._gp(p[0]) * (p[1] as Vector3)))
				if (now[-1] as Vector3).y < least:
					least = (now[-1] as Vector3).y
					low = now.size() - 1
			var stands := least < 0.012 * fig.size
			if i > 0:
				for k in now.size():
					var goes: float = (now[k] as Vector3).distance_to(was[side][k]) * 100.0
					if goes > out["foot"]:
						out["foot"] = goes
						out["when"] = i * dt
						out["clip"] = str(e["playing_clip"])
				if stands and on[side]:
					var k: int = was[side][-1]
					sums[side] += ((now[k] as Vector3) - (was[side][k] as Vector3)) * Vector3(1, 0, 1)
					out["slides"] = maxf(out["slides"], (sums[side] as Vector3).length() * 100.0)
			if not stands:
				sums[side] = Vector3.ZERO
			on[side] = stands
			now.append(low)
			was[side] = now
	return out


func _said(d: Dictionary) -> String:
	return "in one frame a foot goes %.1f cm at most (%.1f s on, in %s) and his hips %.1f, a foot that stands slides %.1f" % [d["foot"], d["when"], d["clip"], d["hips"], d["slides"]]
