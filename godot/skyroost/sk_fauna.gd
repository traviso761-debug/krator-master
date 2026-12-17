extends Node3D
## Skyroost's wild things: giant spiders working their gully, the nightwing bats hanging under the cave's hood by day
## and pouring out over the valley at dusk, wild wingclaws and quetzals soaring by day, dragonflies skimming the river.
## All from beast_riders_mounts_rigged.glb (KratorCaravanSpawner), their clips advanced by hand at a distance LOD.
##
##   var f := SkFauna.new(); f.setup(layout, ground, sites); add_child(f)
##   f.step(dt, sun_alt_rad, cam_pos)

const SkLayout := preload("res://skyroost/sk_layout.gd")

var layout: SkLayout
var ground: RefCounted
var sites: RefCounted
var spawner: Node
var spiders: Array = []
var bats: Array = []
var soarers: Array = []
var _frame := 0
var dark := false


func setup(l: SkLayout, g: RefCounted, s: RefCounted) -> void:
	layout = l
	ground = g
	sites = s


func _ready() -> void:
	spawner = KratorCaravanSpawner.new()
	spawner.name = "WildSpawner"
	add_child(spawner)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5151
	for f: Dictionary in sites.get("fauna_spots"):
		match String(f["kind"]):
			"spider":
				var rec := _spawn("br_giant_spider", ["Slot_Tack_SilkWeaver"])
				if rec.is_empty():
					continue
				var at: Vector3 = f["at"]
				spiders.append({"rec": rec, "home": at, "pos": at, "target": at, "yaw": float(f["yaw"]), "wait": rng.randf_range(0, 6)})
			"bat":
				var rec2 := _spawn("br_nightwing_bat", [])
				if rec2.is_empty():
					continue
				var hang: Vector3 = f["at"]
				bats.append({"rec": rec2, "hang": hang, "yaw": float(f["yaw"]), "state": "hang", "t": 0.0,
						"orbit_c": Vector3(hang.x * 0.55, 0, hang.z * 0.55), "orbit_r": rng.randf_range(160.0, 280.0),
						"orbit_a": rng.randf_range(0, TAU), "alt": rng.randf_range(70.0, 140.0), "dir": 1.0 if rng.randf() < 0.5 else -1.0,
						"delay": rng.randf_range(0.0, 40.0)})
	# soaring wild flyers by day: wide circles over the valley at different heights
	var kinds := ["br_wingclaw_archaeopteryx", "br_quetzalcoatlus", "br_wingclaw_archaeopteryx", "br_quetzalcoatlus", "br_wingclaw_archaeopteryx"]
	for k in kinds.size():
		var rec3 := _spawn(String(kinds[k]), [])
		if rec3.is_empty():
			continue
		soarers.append({"rec": rec3, "c": Vector3(rng.randf_range(-350, 350), 0, rng.randf_range(-350, 350)),
				"r": rng.randf_range(120.0, 260.0), "a": rng.randf_range(0, TAU), "alt": rng.randf_range(160.0, 330.0),
				"dir": 1.0 if k % 2 == 0 else -1.0, "spd": 14.0, "river": false})
	# dragonflies skimming the river: they follow its line up and down
	for k in 3:
		var rec4 := _spawn("br_giant_dragonfly", [])
		if rec4.is_empty():
			continue
		soarers.append({"rec": rec4, "river": true, "s": rng.randf_range(0.2, 0.8), "dir": 1.0 if k % 2 == 0 else -1.0,
				"spd": 9.0, "alt": rng.randf_range(3.0, 7.0)})


func _spawn(species: String, tack: Array) -> Dictionary:
	var rec: Dictionary = spawner.call("spawn_fauna", species, tack)
	if rec.is_empty():
		return {}
	add_child(rec["root"] as Node3D)
	return rec


func count() -> int:
	return spiders.size() + bats.size() + soarers.size()


func step(dt: float, sun_alt_rad: float, cam_pos: Vector3) -> void:
	_frame += 1
	dark = sun_alt_rad < 0.08
	_step_spiders(dt, cam_pos)
	_step_bats(dt, cam_pos)
	_step_soarers(dt, cam_pos)


func _anim(rec: Dictionary, clip: String, dt: float, dist: float) -> void:
	var ap: AnimationPlayer = rec.get("anim_player") as AnimationPlayer
	if ap == null or dist > 400.0:
		return
	if String(rec.get("current_clip", "")) != clip and ap.has_animation(clip):
		ap.play(clip, 0.22)
		rec["current_clip"] = clip
	elif not ap.is_playing() and ap.has_animation(clip):
		ap.play(clip)
	if dist > 120.0:
		if (_frame + (ap.get_instance_id() & 0x7FFF)) % 4 != 0:
			return
		ap.advance(dt * 4.0)
		return
	ap.advance(dt)


## Spiders wander between points of their gully, pausing to work the silk.
func _step_spiders(dt: float, cam_pos: Vector3) -> void:
	for s: Dictionary in spiders:
		var root: Node3D = (s["rec"] as Dictionary)["root"]
		var pos: Vector3 = s["pos"]
		var clip := String((s["rec"] as Dictionary).get("idle_clip", "idle_graze"))
		if float(s["wait"]) > 0.0:
			s["wait"] = float(s["wait"]) - dt
			if float(s["wait"]) <= 0.0:
				var home: Vector3 = s["home"]
				var a := randf() * TAU
				var d := randf_range(4.0, 22.0)
				s["target"] = home + Vector3(cos(a) * d, 0, sin(a) * d)
		else:
			var tgt: Vector3 = s["target"]
			var to := Vector3(tgt.x - pos.x, 0, tgt.z - pos.z)
			if to.length() < 0.5:
				s["wait"] = randf_range(3.0, 9.0)
			else:
				pos += to.normalized() * minf(to.length(), 1.6 * dt)
				s["yaw"] = lerp_angle(float(s["yaw"]), atan2(to.x, to.z), clampf(dt * 3.0, 0.0, 1.0))
				clip = String((s["rec"] as Dictionary).get("move_clip", "walk"))
		pos.y = ground.call("height_at", pos.x, pos.z)
		s["pos"] = pos
		var n: Vector3 = ground.call("normal_at", pos.x, pos.z)
		var fwd := Vector3(sin(float(s["yaw"])), 0, cos(float(s["yaw"])))
		var side := n.cross(fwd).normalized()
		fwd = side.cross(n).normalized()
		root.global_transform = Transform3D(Basis(side, n, fwd), pos)
		_anim(s["rec"], clip, dt, pos.distance_to(cam_pos))


## Bats: hang under the hood by day; at dusk drop out one by one, circle the valley at night, come home at dawn.
func _step_bats(dt: float, cam_pos: Vector3) -> void:
	for b: Dictionary in bats:
		var rec: Dictionary = b["rec"]
		var root: Node3D = rec["root"]
		var hang: Vector3 = b["hang"]
		var st := String(b["state"])
		b["t"] = float(b["t"]) + dt
		var clip := "idle_perch"
		match st:
			"hang":
				root.global_position = hang
				root.rotation = Vector3(0, float(b["yaw"]), 0)
				if dark and float(b["t"]) > float(b["delay"]):
					b["state"] = "out"
					b["t"] = 0.0
			"out":
				# drop and swoop out over the valley towards the orbit
				var u := clampf(float(b["t"]) / 6.0, 0.0, 1.0)
				var oc: Vector3 = b["orbit_c"]
				var start := Vector3(oc.x + cos(float(b["orbit_a"])) * float(b["orbit_r"]), float(b["alt"]),
						oc.z + sin(float(b["orbit_a"])) * float(b["orbit_r"]))
				var p := hang.lerp(start, u * u * (3.0 - 2.0 * u)) - Vector3(0, sin(u * PI) * 12.0, 0)
				var prev := root.global_position
				root.global_position = p
				var v := p - prev
				if v.length_squared() > 1e-6:
					root.rotation = Vector3(-clampf(v.y * 2.0, -0.4, 0.4), atan2(v.x, v.z), 0)
				clip = "fly_flap"
				if u >= 1.0:
					b["state"] = "night"
					b["t"] = 0.0
			"night":
				var oc2: Vector3 = b["orbit_c"]
				var r: float = b["orbit_r"]
				var a := float(b["orbit_a"]) + float(b["dir"]) * 12.0 / r * dt
				b["orbit_a"] = a
				var gy: float = ground.call("height_at", oc2.x + cos(a) * r, oc2.z + sin(a) * r)
				var p2 := Vector3(oc2.x + cos(a) * r, maxf(float(b["alt"]), gy + 40.0) + sin(a * 3.0) * 8.0, oc2.z + sin(a) * r)
				root.global_position = root.global_position.lerp(p2, clampf(dt * 2.0, 0.0, 1.0))
				var tang := Vector3(-sin(a) * float(b["dir"]), 0, cos(a) * float(b["dir"]))
				root.rotation = Vector3(0, atan2(tang.x, tang.z), -float(b["dir"]) * 0.3)
				clip = "fly_soar" if sin(a * 4.0) > -0.3 else "fly_flap"
				if not dark:
					b["state"] = "home"
					b["t"] = 0.0
					b["from"] = root.global_position
			"home":
				var u2 := clampf(float(b["t"]) / 8.0, 0.0, 1.0)
				var from: Vector3 = b["from"]
				var prev2 := root.global_position
				root.global_position = from.lerp(hang, u2 * u2 * (3.0 - 2.0 * u2)) + Vector3(0, sin(u2 * PI) * 10.0, 0)
				var v2 := root.global_position - prev2
				if v2.length_squared() > 1e-6:
					root.rotation = Vector3(0, atan2(v2.x, v2.z), 0)
				clip = "fly_flap"
				if u2 >= 1.0:
					b["state"] = "hang"
					b["t"] = 0.0
		_anim(rec, clip, dt, root.global_position.distance_to(cam_pos))


## Soarers by day (circling, gliding with a few flaps on the climbs); dragonflies along the river all day.
func _step_soarers(dt: float, cam_pos: Vector3) -> void:
	for s: Dictionary in soarers:
		var rec: Dictionary = s["rec"]
		var root: Node3D = rec["root"]
		var clip := "fly_soar"
		if bool(s["river"]):
			var pts: Array = layout.river_pts
			var n := pts.size()
			var sv := float(s["s"]) + float(s["dir"]) * float(s["spd"]) * dt / (4.0 * float(n))
			# keep to the valley reach below the falls
			var lo := 0.25
			var hi := 0.92
			if sv > hi or sv < lo:
				s["dir"] = -float(s["dir"])
				sv = clampf(sv, lo, hi)
			s["s"] = sv
			var fi := sv * float(n - 1)
			var p: Vector3 = (pts[int(fi)] as Vector3).lerp(pts[mini(n - 1, int(fi) + 1)], fi - floorf(fi))
			p += Vector3(sin(sv * 400.0) * 4.0, float(s["alt"]) + sin(sv * 900.0) * 1.0, cos(sv * 300.0) * 4.0)
			var prev := root.global_position
			root.global_position = p
			var v := p - prev
			if v.length_squared() > 1e-6:
				root.rotation = Vector3(0, atan2(v.x, v.z), 0)
			clip = "fly_flap"
			root.visible = true
		else:
			# by day only: at night they have gone to roost (hidden)
			root.visible = not dark
			if dark:
				continue
			var a := float(s["a"]) + float(s["dir"]) * float(s["spd"]) / float(s["r"]) * dt
			s["a"] = a
			var c: Vector3 = s["c"]
			var r: float = s["r"]
			var p2 := Vector3(c.x + cos(a) * r, float(s["alt"]) + sin(a * 2.0) * 12.0, c.z + sin(a) * r)
			root.global_position = p2
			var tang := Vector3(-sin(a) * float(s["dir"]), cos(a * 2.0) * 0.2, cos(a) * float(s["dir"])).normalized()
			root.rotation = Vector3(-tang.y * 0.5, atan2(tang.x, tang.z), -float(s["dir"]) * 0.28)
			clip = "fly_flap" if cos(a * 2.0) > 0.3 else "fly_soar"
		_anim(rec, clip, dt, root.global_position.distance_to(cam_pos))
