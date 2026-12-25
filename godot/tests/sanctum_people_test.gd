extends SceneTree
## The Sanctum's dressed people (KratorSimCrowd, driven by sanctum/sn_folk.gd and sn_sim_layer.gd `embody`) in the rooms themselves. Each body is one
## resident's for good; whoever has one is drawn by it and by nothing else; it goes no faster than he does, sits on his seat, holds what he carries,
## and every mesh of it stands on a layer the lamps of its room light (on 2026-12-25 they were black people in a lit hall).
##   python3 tools/harness.py lock --lane auto --stall 5 -- godot --headless --path godot --script res://tests/sanctum_people_test.gd [-- --side=near|far] [--seconds=30]
## The character pieces are built on the machine that draws them and are not in a checkout: without them there is nothing to look at, and it says so.
const KMover := preload("res://krator/kmover.gd")

## where one looks from, in turn: a place; "most": where most of them are about one; "carried": beside whoever has something in his hands
## (from ten past nine on: before that nothing is carried in. On the far side nobody with a body carries or sits in these rooms all morning)
const SIDES := {"near": ["gate,petitions,register", 9.2, [Vector3(-0.4, 2.1, 314.5), Vector3(-18.7, 2.1, 205.7), Vector3(-2.0, 2.1, 185.3), "carried"]],
	"far": ["roll,well", 10.0, ["most", Vector3(20.0, 77.0, -20.0), "most"]]}

var side := "near"
var seconds := 30.0
var host: Node3D = null
var passed := 0
var failed := 0
var done := false
var frame := 0
var stood := Vector3.INF
var carrier := {}
var asked := 0


func ok(name: String, cond: bool, why: String = "") -> void:
	if cond:
		passed += 1
		print("  ok   ", name)
	else:
		failed += 1
		print("  FAIL ", name, "  ", why)


func _initialize() -> void:
	for q: String in OS.get_cmdline_user_args():
		if q.begins_with("--side="):
			side = q.get_slice("=", 1)
		elif q.begins_with("--seconds="):
			seconds = float(q.get_slice("=", 1))
	if not KratorSimCrowd.has_character_pieces():
		print("  --   no character pieces on this disk (godot/data/characters/pieces): the robed figures are all there is, and nothing to look at here")
		_end()
		return
	host = (load("res://sanctum.tscn") as PackedScene).instantiate()
	(host.get("_opt") as Dictionary)["gi"] = false
	(host.get("_opt") as Dictionary)["zones"] = SIDES[side][0]
	host.set("_cli_hour", SIDES[side][1])
	root.add_child(host)


func _end() -> void:
	done = true
	print("sanctum_people: %d passed, %d failed" % [passed, failed])
	print("KTEST-END code=%d" % (1 if failed > 0 else 0))
	quit(1 if failed > 0 else 0)


func _process(_d: float) -> bool:
	if done:
		return true
	frame += 1
	if frame == 3:
		_people()
		_end()
	return false


func _eye(q: Variant, sim: Node3D, f: int, anew: bool) -> Vector3:
	if q is Vector3:
		return q
	var there: Array = (sim.get("citizens") as Array).filter(func(c: Dictionary) -> bool: return c.has("dressed") and str(c["side"]) == side and not bool(c.get("hid", true)) and host.call("_shown_at", c["mv_at"]))
	if q == "most":
		if anew:
			var best := -1
			for c: Dictionary in there:
				var at: Vector3 = c["mv_at"]
				var n: int = there.reduce(func(m: int, o: Dictionary) -> int: return m + (1 if (o["mv_at"] as Vector3).distance_to(at) < 12.0 else 0), 0)
				if n > best:
					best = n
					stood = at + Vector3(1.0, 1.6, 1.0)
		return stood
	if carrier.is_empty() or anew or (f % 40 == 0 and ((sim.call("body_of", carrier)["fig"] as KCharFigure).hands_on as Dictionary).is_empty()):
		var hands: Array = there.filter(func(c: Dictionary) -> bool: return str(c["act"]) == "DELIVER" or bool(c.get("tray", false)))
		if not hands.is_empty():
			asked += 1
			carrier = hands[asked % hands.size()]
	return (carrier["mv_at"] as Vector3) + Vector3(1.2, 1.6, 1.2) if not carrier.is_empty() else Vector3(0, 1.6, 0)


func _people() -> void:
	host.set_process(false)
	host.set_physics_process(false)
	for id: String in host.get("zones"):      # (nobody is drawn in a room that is not: and the host shows only the rooms about the visitor)
		((host.get("zones") as Dictionary)[id] as Node3D).visible = true
	var sim: Node3D = host.get("sim")
	var folk: Node3D = host.get("folk")
	var crowd: KratorSimCrowd = host.get("crowd")
	var cits: Array = sim.get("citizens")
	var whose := {}
	var twice := 0
	var other := 0
	for c: Dictionary in cits:
		var e: Dictionary = sim.call("body_of", c)
		if e.is_empty():
			continue
		var k := "%s|%s" % [e["id"], c["side"]]
		twice += 1 if whose.has(k) else 0
		whose[k] = c["id"]
		other += 0 if str(e["body"]) == str(c["body"]) and str((crowd.spawn_specs[int(c["dressed"])] as Dictionary)["tier"]) == str(sim.call("worn_tier", c)) else 1
	ok("a body is one resident's of a side, of his rank and sex (%d bodies, %d residents)" % [crowd.npcs.size(), whose.size()], crowd.npcs.size() > 100 and twice == 0 and other == 0, "%d shared, %d of another rank or sex" % [twice, other])
	# ------------------------------------------------------------------ a while at the game's pace, a frame at a time, from three places in turn
	var eyes: Array = SIDES[side][2]
	var dt := 1.0 / 30.0
	var hour: float = SIDES[side][1]
	var day: float = host.get("sim_day")
	sim.set("side_seen", side)
	var swaps := 0
	var both := 0
	var leaps := {}
	var fast := 0.0
	var spun := {}
	var wrong_clip := {}
	var was := {}
	var worn := {}
	var held := [0, 0, 0.0]
	var seated := [0, 0.0, ""]
	var dark := {}
	var seen := {}
	var us := 0
	var frames := int(seconds / dt)
	var eye := Vector3.INF
	for f in frames:
		hour += dt * KGamePace.game_min_per_s() / 60.0
		var from := eye
		eye = _eye(eyes[f * eyes.size() / frames], sim, f, f == 0 or f * eyes.size() / frames != (f - 1) * eyes.size() / frames)
		sim.call("tick_frame", dt, day, hour, eye)
		var t := Time.get_ticks_usec()
		folk.call("draw", dt, eye, Callable(host, "_shown_at"))
		us += Time.get_ticks_usec() - t
		var bound: Dictionary = sim.get("_slot_to_cit")
		var st: Dictionary = folk.get("_st")
		for i: int in bound:
			var who := str(bound[i])
			var e: Dictionary = crowd.npcs[i]
			var c: Dictionary = sim.call("_cit", who)
			var fig: KCharFigure = e["fig"]
			var s: Dictionary = st[who]
			seen[who] = true
			if worn.has(i) and worn[i] != who:
				swaps += 1
			worn[i] = who
			var p: Vector3 = (e["actor"] as Node3D).position
			var near := p.distance_to(eye) < 44.0
			if was.has(who) and int(was[who][2]) == f - 1 and near and eye.distance_to(from) < 2.0:      # (who is far off moves in every third frame: when the eye has jumped, that shows)
				var d := p.distance_to(was[who][0])
				# (a walker's step; and the ways down onto a seat and up from it, which the seats' own movements take)
				var may := KMover.m_min("porter" if str(c["role"]) == "porter" else "walk") * dt * KGamePace.game_min_per_s() * KMover.REACH_K + KMover.SLACK_M + 0.03
				if d > may:
					leaps[who] = [snappedf(d, 0.01), c["role"], c["act"], f, e["idle_clip"], e["moving"]]
				fast = maxf(fast, d)
				var turn := absf(wrapf(float(e["yaw"]) - float(was[who][1]), -PI, PI))
				if turn > 0.6:
					spun[who] = [snappedf(rad_to_deg(turn), 1.0), c["role"], c["act"], f, e["idle_clip"], e["moving"]]
			was[who] = [p, float(e["yaw"]), f]
			var clip := str(e["move_clip"] if bool(e["moving"]) else e["idle_clip"])
			if not fig.player.has_animation(clip):
				wrong_clip[clip] = int(wrong_clip.get(clip, 0)) + 1
			if f % 30 != 0:
				continue
			# --- lit by the lamps of the room he is in
			if near and not dark.has(who):
				var z: String = host.call("zone_of", p + Vector3(0, 0.8, 0))
				var lamps: Array = []
				if z != "":
					lamps = ((host.get("zones") as Dictionary)[z] as Node).find_children("*", "Light3D", true, false)
				for g: GeometryInstance3D in fig.find_children("*", "GeometryInstance3D", true, false):
					for l: Light3D in lamps:
						if (l.light_cull_mask & g.layers) == 0:
							dark[who] = "%s's %s in %s (layers %x, a lamp's %x)" % [who, g.name, z, g.layers, l.light_cull_mask]
							break
			# --- on his seat: the hips over it, neither beside it nor sunk in
			var b: Dictionary = c.get("is_at", {})
			if near and b.has("seat") and not b.has("up") and float(b["sat"]) > 3.0 and p.distance_to(eye) < 17.0:
				var q: Dictionary = (sim.get("seats") as RefCounted).get("by_id")[str(b["seat"])]
				var hips := fig.skeleton.global_transform * fig.skeleton.get_bone_global_pose(int(fig.get("_hips"))).origin
				var off := Vector2(hips.x - (q["at"] as Vector3).x, hips.z - (q["at"] as Vector3).z).length()
				var over := hips.y - (float(q["floor_y"]) + float(q["h"]))
				seated[0] = int(seated[0]) + 1
				if off > float(seated[1]) or over < 0.02 or over > 0.30:
					seated[1] = maxf(off, float(seated[1]))
					seated[2] = "%s, %s, %.2f m beside its middle, %.2f over it, %s" % [who, b["seat"], off, over, e["idle_clip"]]
					if over < 0.02 or over > 0.30:
						seated[1] = maxf(float(seated[1]), 1.0)
			# --- his hands on what he carries
			if not fig.hands_on.is_empty() and p.distance_to(eye) < 17.0:
				held[0] = int(held[0]) + 1
				held[2] = maxf(float(held[2]), maxf(float(fig.hands_short["R"]), float(fig.hands_short["L"])))
		if f % 30 == 0:
			var drawn := 0
			var robes := 0
			for k: String in folk.get("_n"):
				robes += int((folk.get("_n") as Dictionary)[k])
			drawn = bound.size() + robes
			both += absi(drawn - int(folk.get("drawn")))
	ok("nobody's body was given to another in %.0f s (%d residents seen in theirs)" % [seconds, seen.size()], swaps == 0 and seen.size() > 30, "%d times" % swaps)
	ok("whoever has a body is not drawn as a robe as well", both == 0, str(both))
	ok("nobody leaps: %.2f m the longest step" % fast, leaps.is_empty(), "%d: %s" % [leaps.size(), str(leaps).left(900)])
	ok("nobody spins on the spot", spun.is_empty(), "%d: %s" % [spun.size(), str(spun).left(900)])
	ok("nobody is asked for a movement he has not got", wrong_clip.is_empty(), str(wrong_clip))
	ok("every one of them is lit by every lamp of his room", dark.is_empty(), "%d: %s" % [dark.size(), str(dark.values().slice(0, 4))])
	ok("who sits, sits on his seat (%d looked at)" % int(seated[0]), float(seated[1]) < 0.12 and (int(seated[0]) > 0 or side == "far"), str(seated[2]))
	ok("hands hold what is carried (%d looked at)" % int(held[0]), float(held[2]) < 0.03 and (int(held[0]) > 0 or side == "far"), "%.2f m short" % float(held[2]))
	print("  --   %.2f ms a frame for the lot of them here, figures and all" % (us / 1000.0 / frames))
