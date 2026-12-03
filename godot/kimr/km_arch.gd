extends RefCounted
## Native Kimr KBuild Architecture (`godot/kimr/km_arch.gd`):
## Stepped adobe-and-bone mesa pueblo builders using volumetric colliders only (0 ConcavePolygonShape3D / 0 trimesh),
## sloped-terrain footing extension (`KBuild.ground_span`), and `keep_out` metadata.
## Pieces: `knob_plinth`, `clan_house` (variants v = 0, 1, 2), `round_kiva`, `tusk_pen`, `great_house`.

const KBuild := preload("res://krator/kbuild.gd")
const KRand := preload("res://tests/rand/krand.gd")

const YARD_WIDTHS := [8.0, 11.0, 14.0]


static func _default_ground(_x: float, _z: float) -> float:
	return 0.0


static func _gcb(ground: Variant) -> Callable:
	if ground is Callable and (ground as Callable).is_valid():
		return ground as Callable
	return Callable(KmArchDefaults, "_flat")


static func _add_ladder(B: KBuild, x: float, y0: float, y1: float, z_base: float, z_top: float, yaw: float = 0.0) -> void:
	var p0 := Vector3(x, y0, z_base)
	var p1 := Vector3(x, y1, z_top)
	var span := p1 - p0
	var length := span.length()
	if length < 0.2:
		return
	var tilt := atan2(z_base - z_top, y1 - y0)
	var mid := (p0 + p1) * 0.5
	B.push(Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, tilt), mid))
	for sx: float in [-0.26, 0.26]:
		B.box("timber", Vector3(sx, 0.0, 0.0), Vector3(0.11, length, 0.11), 0.0, true)
	var n_rungs := maxi(3, int(floor(length / 0.36)))
	for i: int in range(n_rungs):
		var ry := lerpf(-length * 0.42, length * 0.46, float(i) / float(maxi(1, n_rungs - 1)))
		B.box("timber", Vector3(0.0, ry, 0.0), Vector3(0.54, 0.07, 0.07), 0.0, false)
	B.pop()


static func _add_viga_row(B: KBuild, key_beam: String, key_cap: String, x0: float, x1: float, step: float, y: float, z_wall: float, z_dir: float, proj: float = 0.55) -> void:
	var n := maxi(2, int(round((x1 - x0) / maxf(step, 0.6))) + 1)
	for i: int in range(n):
		var vx := lerpf(x0, x1, float(i) / float(n - 1))
		B.box(key_beam, Vector3(vx, y, z_wall + z_dir * (proj * 0.45)), Vector3(0.18, 0.18, proj + 0.28), 0.0, false)
		B.box(key_cap, Vector3(vx, y, z_wall + z_dir * (proj + 0.06)), Vector3(0.22, 0.22, 0.14), 0.0, false)


static func _add_rib_parapet(B: KBuild, x0: float, x1: float, y: float, z: float, step: float = 0.95) -> void:
	B.box("timber", Vector3((x0 + x1) * 0.5, y + 0.72, z), Vector3(absf(x1 - x0), 0.10, 0.14), 0.0, true)
	var n := maxi(2, int(round(absf(x1 - x0) / step)) + 1)
	for i: int in range(n):
		var px := lerpf(x0, x1, float(i) / float(n - 1))
		B.box("bone_ivory", Vector3(px, y + 0.38, z), Vector3(0.10, 0.76, 0.12), 0.0, false)


static func _add_t_wall(B: KBuild, key: String, a: Vector2, b: Vector2, y0: float, y1: float, t: float, door_u_center: float, door_h: float = 2.05) -> void:
	var h := y1 - y0
	if h < 1.8:
		B.wall(key, a, b, y0, y1, t, true)
		return
	var split := y0 + minf(1.28, door_h * 0.62)
	var top_open := y0 + minf(door_h, h - 0.35)
	B.wall_openings(key, a, b, y0, split, t, [[door_u_center - 0.38, door_u_center + 0.38, 0.0, split - y0]], true)
	B.wall_openings(key, a, b, split, y1, t, [[door_u_center - 0.68, door_u_center + 0.68, 0.0, top_open - split]], true)


static func _add_tusk_crest(B: KBuild, center: Vector3, scale: float = 1.0, yaw: float = 0.0) -> void:
	B.push(Transform3D(Basis(Vector3.UP, yaw), center))
	B.box("bone_ivory", Vector3(0.0, 0.30 * scale, 0.0), Vector3(0.62 * scale, 0.58 * scale, 0.42 * scale), 0.0, false)
	for side: float in [-1.0, 1.0]:
		B.push(Transform3D(Basis(Vector3.FORWARD, side * 0.42), Vector3(side * 0.55 * scale, 0.46 * scale, 0.0)))
		B.box("bone_horn", Vector3(0.0, 0.0, 0.0), Vector3(0.75 * scale, 0.16 * scale, 0.16 * scale), 0.0, false)
		B.pop()
		B.push(Transform3D(Basis(Vector3.FORWARD, side * 0.95), Vector3(side * 0.98 * scale, 0.88 * scale, 0.0)))
		B.box("bone_horn", Vector3(0.0, 0.0, 0.0), Vector3(0.65 * scale, 0.12 * scale, 0.12 * scale), 0.0, false)
		B.pop()
	B.pop()


static func draw_knob_plinth(rec: Dictionary, mats: Dictionary, ground: Callable, B: KBuild, origin: Vector3 = Vector3.ZERO) -> Vector2:
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var rx := clampf(float(rec.get("rx", 16.0)), 9.0, 32.0)
	var rz := clampf(float(rec.get("rz", 14.0)), 8.0, 30.0)
	var h := clampf(float(rec.get("height", 8.2)), 6.5, 11.0)
	var span := KBuild.ground_span(ground, x, z, yaw, rx * 0.55, rz * 0.55)
	var y_floor := span.y + 0.05
	var foot := span.x - y_floor - 1.4
	var seed := KRand.hash_ints(4101, [int(round(x)), int(round(z)), int(rec.get("v", 0))])

	B.push(Transform3D(Basis(Vector3.UP, yaw), Vector3(x, y_floor, z) - origin))
	B.frustum("basalt_rock", 0.0, 0.0, foot, h * 0.58, rx * 1.18, rz * 1.18, rx * 1.02, rz * 1.02, true, true, false, "stone_course")
	B.frustum("basalt_rock", 0.0, 0.0, h * 0.56, h, rx * 1.03, rz * 1.03, rx * 0.88, rz * 0.88, true, true, false, "earth_floor")
	# Perimeter rock ledges & erratic boulders around plinth foot
	for i: int in range(8):
		var ang: float = TAU * float(i) / 8.0 + KRand.unit(KRand.mix32(seed + i * 17)) * 0.35
		var dist_x := (rx * 0.54) * cos(ang)
		var dist_z := (rz * 0.54) * sin(ang)
		var bw: float = 2.4 + KRand.unit(KRand.mix32(seed + i * 31)) * 2.2
		var bh: float = 1.4 + KRand.unit(KRand.mix32(seed + i * 47)) * 1.6
		B.frustum("stone_course", dist_x, dist_z, foot, h * 0.24 + bh, bw, bw * 0.85, bw * 0.72, bw * 0.65, true, true, false)
	# Twin angled front access ladders up the basalt escarpment (+z face)
	var z_top := rz * 0.44
	var z_bot := rz * 0.59 + 1.25
	for lx: float in [-2.2, 2.2]:
		_add_ladder(B, lx, 0.0, h + 0.55, z_bot, z_top, 0.0)
	B.pop()
	return Vector2(rx * 0.62, rz * 0.62)


static func build_knob_plinth(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Variant = null) -> Node3D:
	var B := KBuild.new()
	var g := _gcb(ground)
	var half := draw_knob_plinth(rec, mats, g, B, Vector3.ZERO)
	var n := B.commit(parent, mats, "KimrKnobPlinth")
	n.set_meta("keep_out", [float(rec.get("x", 0.0)), float(rec.get("z", 0.0)), half.x, half.y, float(rec.get("yaw", 0.0))])
	n.set_meta("kind", "knob_plinth")
	return n


static func draw_clan_house(rec: Dictionary, mats: Dictionary, ground: Callable, B: KBuild, origin: Vector3 = Vector3.ZERO) -> Vector2:
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var v := clampi(int(rec.get("v", 1)), 0, 2)
	var yard_w: float = YARD_WIDTHS[v]
	var wing_w := 4.4
	var wing_d := 11.2
	var total_w := yard_w + wing_w * 2.0
	var rear_d := 5.4
	var total_d := rear_d + wing_d
	var span := KBuild.ground_span(ground, x, z, yaw, total_w * 0.55, total_d * 0.55)
	var y_floor := span.y + 0.05
	var foot := span.x - y_floor - 1.2
	var sh := 2.75

	B.push(Transform3D(Basis(Vector3.UP, yaw), Vector3(x, y_floor, z) - origin))
	# Stone foundation & sunken central packed-earth yard
	B.box("stone_course", Vector3(0.0, (foot + 0.15) * 0.5, 0.0), Vector3(total_w + 0.8, 0.15 - foot, total_d + 0.8), 0.0, true)
	B.box("earth_floor", Vector3(0.0, 0.08, rear_d * 0.5), Vector3(yard_w + 0.4, 0.16, wing_d + 0.4), 0.0, true)

	# Rear block (4 storeys stepping up: S1+S2 wide bottom, S3 stepped back, S4 Kaolin Hero Room at top)
	var z_rear_c := -wing_d * 0.5
	var t := 0.46
	# Storey 1..2 rear block with front T-doorway into central courtyard
	B.wall("adobe", Vector2(-total_w * 0.5, z_rear_c - rear_d * 0.5), Vector2(total_w * 0.5, z_rear_c - rear_d * 0.5), 0.0, sh * 2.0, t, true)
	B.wall("adobe", Vector2(-total_w * 0.5, z_rear_c - rear_d * 0.5), Vector2(-total_w * 0.5, z_rear_c + rear_d * 0.5), 0.0, sh * 2.0, t, true)
	B.wall("adobe", Vector2(total_w * 0.5, z_rear_c - rear_d * 0.5), Vector2(total_w * 0.5, z_rear_c + rear_d * 0.5), 0.0, sh * 2.0, t, true)
	_add_t_wall(B, "adobe", Vector2(-total_w * 0.5, z_rear_c + rear_d * 0.5), Vector2(total_w * 0.5, z_rear_c + rear_d * 0.5), 0.0, sh * 2.0, t, total_w * 0.5, 2.15)
	# 2nd-floor terrace deck on rear block
	B.box("earth_floor", Vector3(0.0, sh * 2.0, z_rear_c), Vector3(total_w, 0.24, rear_d), 0.0, true)
	_add_viga_row(B, "timber", "bone_horn", -total_w * 0.46, total_w * 0.46, 1.35, sh * 2.0 - 0.10, z_rear_c + rear_d * 0.5, 1.0, 0.52)

	# Storey 3 rear block (stepped slightly inward)
	var s3_w := total_w * 0.78
	var s3_d := rear_d * 0.78
	var s3_zc := z_rear_c - (rear_d - s3_d) * 0.45
	B.wall("adobe_pale", Vector2(-s3_w * 0.5, s3_zc - s3_d * 0.5), Vector2(s3_w * 0.5, s3_zc - s3_d * 0.5), sh * 2.0, sh * 3.0, t, true)
	B.wall("adobe_pale", Vector2(-s3_w * 0.5, s3_zc - s3_d * 0.5), Vector2(-s3_w * 0.5, s3_zc + s3_d * 0.5), sh * 2.0, sh * 3.0, t, true)
	B.wall("adobe_pale", Vector2(s3_w * 0.5, s3_zc - s3_d * 0.5), Vector2(s3_w * 0.5, s3_zc + s3_d * 0.5), sh * 2.0, sh * 3.0, t, true)
	_add_t_wall(B, "adobe_pale", Vector2(-s3_w * 0.5, s3_zc + s3_d * 0.5), Vector2(s3_w * 0.5, s3_zc + s3_d * 0.5), sh * 2.0, sh * 3.0, t, s3_w * 0.5, 2.05)
	B.box("earth_floor", Vector3(0.0, sh * 3.0, s3_zc), Vector3(s3_w, 0.24, s3_d), 0.0, true)
	_add_rib_parapet(B, -s3_w * 0.46, s3_w * 0.46, sh * 2.0 + 0.12, z_rear_c + rear_d * 0.48)
	_add_viga_row(B, "timber", "bone_horn", -s3_w * 0.44, s3_w * 0.44, 1.25, sh * 3.0 - 0.10, s3_zc + s3_d * 0.5, 1.0, 0.50)

	# Storey 4 Kaolin-white Sovereign / Hero Room crowning the rear mass
	var s4_w := yard_w * 0.85
	var s4_d := rear_d * 0.62
	var s4_zc := z_rear_c - (rear_d - s4_d) * 0.42
	B.wall("kaolin", Vector2(-s4_w * 0.5, s4_zc - s4_d * 0.5), Vector2(s4_w * 0.5, s4_zc - s4_d * 0.5), sh * 3.0, sh * 4.0, 0.42, true)
	B.wall("kaolin", Vector2(-s4_w * 0.5, s4_zc - s4_d * 0.5), Vector2(-s4_w * 0.5, s4_zc + s4_d * 0.5), sh * 3.0, sh * 4.0, 0.42, true)
	B.wall("kaolin", Vector2(s4_w * 0.5, s4_zc - s4_d * 0.5), Vector2(s4_w * 0.5, s4_zc + s4_d * 0.5), sh * 3.0, sh * 4.0, 0.42, true)
	_add_t_wall(B, "kaolin", Vector2(-s4_w * 0.5, s4_zc + s4_d * 0.5), Vector2(s4_w * 0.5, s4_zc + s4_d * 0.5), sh * 3.0, sh * 4.0, 0.42, s4_w * 0.5, 2.0)
	B.box("earth_floor", Vector3(0.0, sh * 4.0, s4_zc), Vector3(s4_w, 0.24, s4_d), 0.0, true)
	_add_viga_row(B, "timber", "bone_horn", -s4_w * 0.44, s4_w * 0.44, 1.15, sh * 4.0 - 0.08, s4_zc + s4_d * 0.5, 1.0, 0.55)
	_add_rib_parapet(B, -s4_w * 0.45, s4_w * 0.45, sh * 4.0 + 0.12, s4_zc + s4_d * 0.48)
	_add_tusk_crest(B, Vector3(0.0, sh * 4.0 + 0.42, s4_zc + s4_d * 0.52), 1.15, 0.0)

	# Flanking 3-storey stepped side wings framing the U-yard
	for side: float in [-1.0, 1.0]:
		var wx_c := side * (yard_w * 0.5 + wing_w * 0.5)
		var wz_start := z_rear_c + rear_d * 0.5
		var wz_mid := wz_start + wing_d * 0.52
		var wz_end := wz_start + wing_d
		var x_in := wx_c - side * wing_w * 0.5
		var x_out := wx_c + side * wing_w * 0.5
		# Back half of wing: 3 storeys
		B.wall("adobe", Vector2(x_out, wz_start), Vector2(x_out, wz_end), 0.0, sh * 2.0, t, true)
		_add_t_wall(B, "adobe", Vector2(x_in, wz_start), Vector2(x_in, wz_mid), 0.0, sh * 2.0, t, (wz_mid - wz_start) * 0.5, 2.05)
		B.box("earth_floor", Vector3(wx_c, sh * 2.0, (wz_start + wz_end) * 0.5), Vector3(wing_w, 0.24, wing_d), 0.0, true)
		# Upper 3rd tier over back wing half
		B.wall("adobe_pale", Vector2(x_out, wz_start), Vector2(x_out, wz_mid), sh * 2.0, sh * 3.0, t, true)
		_add_t_wall(B, "adobe_pale", Vector2(x_in, wz_start), Vector2(x_in, wz_mid), sh * 2.0, sh * 3.0, t, (wz_mid - wz_start) * 0.5, 1.95)
		B.wall("adobe_pale", Vector2(x_in, wz_mid), Vector2(x_out, wz_mid), sh * 2.0, sh * 3.0, t, true)
		B.box("earth_floor", Vector3(wx_c, sh * 3.0, (wz_start + wz_mid) * 0.5), Vector3(wing_w, 0.22, wing_d * 0.52), 0.0, true)
		# Front spur room (2 storeys with T-door facing courtyard + end wall)
		_add_t_wall(B, "adobe", Vector2(x_in, wz_mid), Vector2(x_in, wz_end), 0.0, sh * 2.0, t, (wz_end - wz_mid) * 0.5, 2.0)
		B.wall("adobe", Vector2(x_in, wz_end), Vector2(x_out, wz_end), 0.0, sh * 2.0, t, true)
		_add_rib_parapet(B, wx_c - wing_w * 0.44, wx_c + wing_w * 0.44, sh * 2.0 + 0.12, wz_end - 0.14)

	# Courtyard & upper-terrace angled ladders
	_add_ladder(B, -2.1, 0.0, sh * 2.0 + 0.65, z_rear_c + rear_d * 0.5 + 1.55, z_rear_c + rear_d * 0.5 + 0.25, 0.0)
	_add_ladder(B, 2.1, sh * 2.0, sh * 3.0 + 0.60, s3_zc + s3_d * 0.5 + 1.15, s3_zc + s3_d * 0.5 + 0.15, 0.0)
	_add_ladder(B, 0.0, sh * 3.0, sh * 4.0 + 0.55, s4_zc + s4_d * 0.5 + 1.05, s4_zc + s4_d * 0.5 + 0.15, 0.0)
	B.pop()
	return Vector2(total_w * 0.55, total_d * 0.55)


static func build_clan_house(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Variant = null) -> Node3D:
	var B := KBuild.new()
	var g := _gcb(ground)
	var half := draw_clan_house(rec, mats, g, B, Vector3.ZERO)
	var n := B.commit(parent, mats, "KimrClanHouse_v" + str(clampi(int(rec.get("v", 1)), 0, 2)))
	n.set_meta("keep_out", [float(rec.get("x", 0.0)), float(rec.get("z", 0.0)), half.x, half.y, float(rec.get("yaw", 0.0))])
	n.set_meta("kind", "clan_house")
	return n


static func draw_round_kiva(rec: Dictionary, mats: Dictionary, ground: Callable, B: KBuild, origin: Vector3 = Vector3.ZERO) -> Vector2:
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var rad := clampf(float(rec.get("radius", 4.5)), 3.2, 7.0)
	var wall_h := clampf(float(rec.get("wall_h", 2.8)), 2.2, 4.0)
	var span := KBuild.ground_span(ground, x, z, yaw, rad + 1.2, rad + 1.2)
	var y_floor := span.y + 0.05
	var foot := span.x - y_floor - 1.2

	B.push(Transform3D(Basis(Vector3.UP, yaw), Vector3(x, y_floor, z) - origin))
	# Stone plinth drum base & sunken packed earth floor (leaves hollow center at y = 0.08..2.8)
	B.frustum("stone_course", 0.0, 0.0, foot, 0.08, (rad + 0.65) * 2.0, (rad + 0.65) * 2.0, (rad + 0.45) * 2.0, (rad + 0.45) * 2.0, true, true, false, "earth_floor")
	# Hollow cylindrical stone-course kiva wall with open south (+z = PI*0.5) entrance gap
	B.shell("stone_course", 0.0, 0.0, 0.05, wall_h, rad + 0.35, rad + 0.25, rad - 0.42, rad - 0.42, 20, PI * 0.5, 0.26, true, true)
	# Interior adobe banquette bench ring (leaves hollow middle with door clearance)
	B.shell("adobe_pale", 0.0, 0.0, 0.05, 0.52, rad - 0.42, rad - 0.42, rad - 0.96, rad - 0.92, 20, PI * 0.5, 0.30, true, true)
	# Lintel ring closing doorway top so dome seats cleanly all around
	B.shell("adobe", 0.0, 0.0, wall_h, wall_h + 0.45, rad + 0.28, rad + 0.12, rad - 0.44, rad - 0.44, 20, 0.0, 0.0, true, true)

	# Central stone firepit collar + glowing ember bed + offset deflector slab (small, leaves walkable space)
	B.shell("stone_course", 0.0, 0.0, 0.05, 0.32, 0.68, 0.64, 0.42, 0.42, 12, 0.0, 0.0, true, true)
	B.cone("hearth_ember", 0.0, 0.0, 0.08, 0.18, 0.40, 0.24, 10, true, false, false)
	B.box("stone_course", Vector3(0.0, 0.38, 1.08), Vector3(0.92, 0.66, 0.22), 0.0, true)

	# Corbelled Glyptodont carapace dome arching inward via hollow shell tiers, leaving 0.95 m hatch oculus
	var dome_base := wall_h + 0.45
	var dome_steps := 4
	var dome_h := 2.25
	for i: int in range(dome_steps):
		var f0 := float(i) / float(dome_steps)
		var f1 := float(i + 1) / float(dome_steps)
		var y0 := dome_base + f0 * dome_h
		var y1 := dome_base + f1 * dome_h
		var r_o0 := lerpf(rad + 0.12, 1.35, pow(f0, 0.85))
		var r_o1 := lerpf(rad + 0.12, 1.18, pow(f1, 0.85))
		var r_i0 := maxf(0.95, r_o0 - 0.48)
		var r_i1 := maxf(0.90, r_o1 - 0.42)
		B.shell("shell_dome", 0.0, 0.0, y0, y1, r_o0, r_o1, r_i0, r_i1, 20, 0.0, 0.0, true, true)

	# Ceremonial access ladder descending through the smoke-hatch oculus
	_add_ladder(B, 0.95, 0.08, dome_base + dome_h + 1.15, 0.65, 0.25, 0.0)
	B.pop()
	return Vector2(rad + 0.9, rad + 0.9)


static func build_round_kiva(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Variant = null) -> Node3D:
	var B := KBuild.new()
	var g := _gcb(ground)
	var half := draw_round_kiva(rec, mats, g, B, Vector3.ZERO)
	var n := B.commit(parent, mats, "KimrRoundKiva")
	n.set_meta("keep_out", [float(rec.get("x", 0.0)), float(rec.get("z", 0.0)), half.x, half.y, float(rec.get("yaw", 0.0))])
	n.set_meta("kind", "round_kiva")
	return n


static func _add_arch_tusk(B: KBuild, side: float, z_pos: float, span_x: float) -> void:
	# Multi-segment curved upright tusk forming a sweeping corral arch
	var pts := [
		Vector3(side * span_x * 0.5, 0.15, z_pos),
		Vector3(side * (span_x * 0.46), 1.55, z_pos),
		Vector3(side * (span_x * 0.30), 2.85, z_pos),
		Vector3(side * 0.22, 3.65, z_pos),
	]
	for i: int in range(pts.size() - 1):
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var seg := b - a
		var L := seg.length()
		var ang := atan2(seg.x, seg.y)
		var r := lerpf(0.24, 0.13, float(i) / float(pts.size() - 1))
		B.push(Transform3D(Basis(Vector3.FORWARD, -ang), (a + b) * 0.5))
		B.box("bone_ivory", Vector3.ZERO, Vector3(r * 2.0, L + 0.12, r * 2.0), 0.0, true)
		B.box("bone_horn", Vector3(0.0, -L * 0.35, 0.0), Vector3(r * 2.25, 0.14, r * 2.25), 0.0, false)
		B.pop()


static func draw_tusk_pen(rec: Dictionary, mats: Dictionary, ground: Callable, B: KBuild, origin: Vector3 = Vector3.ZERO) -> Vector2:
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var w := clampf(float(rec.get("w", 14.0)), 9.0, 22.0)
	var d := clampf(float(rec.get("d", 11.0)), 8.0, 18.0)
	var hw := w * 0.5
	var hd := d * 0.5
	var span := KBuild.ground_span(ground, x, z, yaw, hw + 0.8, hd + 0.8)
	var y_floor := span.y + 0.05
	var foot := span.x - y_floor - 1.0

	B.push(Transform3D(Basis(Vector3.UP, yaw), Vector3(x, y_floor, z) - origin))
	B.box("earth_floor", Vector3(0.0, (foot + 0.08) * 0.5, 0.0), Vector3(w + 0.8, 0.08 - foot, d + 0.8), 0.0, true)
	# Perimeter stone footing + stacked dung windbreak wall (gate opening centered on +z front)
	B.wall("stone_course", Vector2(-hw, -hd), Vector2(hw, -hd), 0.0, 1.35, 0.58, true)
	B.wall("dung_wall", Vector2(-hw, -hd), Vector2(hw, -hd), 1.35, 2.25, 0.44, true)
	for side: float in [-1.0, 1.0]:
		B.wall("stone_course", Vector2(side * hw, -hd), Vector2(side * hw, hd), 0.0, 1.15, 0.52, true)
		B.wall("dung_wall", Vector2(side * hw, -hd), Vector2(side * hw, hd), 1.15, 1.85, 0.40, true)
	B.wall_openings("stone_course", Vector2(-hw, hd), Vector2(hw, hd), 0.0, 1.25, 0.52, [[hw - 1.8, hw + 1.8, 0.0, 1.25]], true)

	# Palisade of upright mammoth bone/rib posts along rear and side walls
	for i: int in range(7):
		var px := lerpf(-hw + 0.8, hw - 0.8, float(i) / 6.0)
		B.box("bone_ivory", Vector3(px, 1.45, -hd + 0.34), Vector3(0.16, 2.8, 0.16), 0.0, false)
	for j: int in range(5):
		var pz := lerpf(-hd + 0.9, hd - 0.9, float(j) / 4.0)
		for side: float in [-1.0, 1.0]:
			B.box("bone_ivory", Vector3(side * (hw - 0.32), 1.25, pz), Vector3(0.14, 2.4, 0.14), 0.0, false)

	# Hide-screened shelter lean-to along back corner
	B.box("timber", Vector3(-hw + 2.4, 2.25, -hd + 1.6), Vector3(4.2, 0.14, 2.8), 0.0, true)
	B.box("hide_screen", Vector3(-hw + 2.4, 2.34, -hd + 1.6), Vector3(4.3, 0.08, 2.9), 0.0, false)
	for px: float in [-hw + 0.6, -hw + 4.2]:
		B.box("timber", Vector3(px, 1.15, -hd + 2.8), Vector3(0.18, 2.3, 0.18), 0.0, true)

	# Monumental twin mammoth-tusk entrance arch on front gate
	_add_arch_tusk(B, -1.0, hd, 4.2)
	_add_arch_tusk(B, 1.0, hd, 4.2)
	_add_tusk_crest(B, Vector3(0.0, 3.85, hd + 0.10), 0.85, 0.0)
	B.pop()
	return Vector2(hw + 0.7, hd + 0.7)


static func build_tusk_pen(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Variant = null) -> Node3D:
	var B := KBuild.new()
	var g := _gcb(ground)
	var half := draw_tusk_pen(rec, mats, g, B, Vector3.ZERO)
	var n := B.commit(parent, mats, "KimrTuskPen")
	n.set_meta("keep_out", [float(rec.get("x", 0.0)), float(rec.get("z", 0.0)), half.x, half.y, float(rec.get("yaw", 0.0))])
	n.set_meta("kind", "tusk_pen")
	return n


static func draw_great_house(rec: Dictionary, mats: Dictionary, ground: Callable, B: KBuild, origin: Vector3 = Vector3.ZERO) -> Vector2:
	var x := float(rec.get("x", 0.0))
	var z := float(rec.get("z", 0.0))
	var yaw := float(rec.get("yaw", 0.0))
	var span := KBuild.ground_span(ground, x, z, yaw, 13.5, 11.0)
	var y_floor := span.y + 0.05
	var foot := span.x - y_floor - 1.5
	var sh := 2.9

	B.push(Transform3D(Basis(Vector3.UP, yaw), Vector3(x, y_floor, z) - origin))
	# Citadel battered stone plinth supporting 5-storey sovereign seat
	B.frustum("stone_course", 0.0, 0.0, foot, 1.15, 25.0, 19.5, 23.8, 18.2, true, true, false, "earth_floor")
	# Curved ceremonial D-apse wall behind main mass
	B.shell("stone_course", 0.0, -7.2, 1.15, 1.15 + sh * 3.0, 9.5, 8.9, 8.2, 8.1, 20, PI * 0.5, 1.25, true, true)

	# Lower 2-storey monumental hall (1.15 .. 1.15 + 2*sh) with wide T-portal colonnade on +z
	var hw1 := 11.2
	var hd1 := 7.8
	var y0 := 1.15
	B.wall("adobe", Vector2(-hw1, -hd1), Vector2(hw1, -hd1), y0, y0 + sh * 2.0, 0.58, true)
	B.wall("adobe", Vector2(-hw1, -hd1), Vector2(-hw1, hd1), y0, y0 + sh * 2.0, 0.58, true)
	B.wall("adobe", Vector2(hw1, -hd1), Vector2(hw1, hd1), y0, y0 + sh * 2.0, 0.58, true)
	_add_t_wall(B, "adobe", Vector2(-hw1, hd1), Vector2(hw1, hd1), y0, y0 + sh * 2.0, 0.58, hw1, 2.35)
	B.box("earth_floor", Vector3(0.0, y0 + sh * 2.0, 0.0), Vector3(hw1 * 2.0, 0.28, hd1 * 2.0), 0.0, true)
	_add_viga_row(B, "timber", "bone_horn", -hw1 + 1.0, hw1 - 1.0, 1.45, y0 + sh * 2.0 - 0.12, hd1, 1.0, 0.62)

	# Broad stepped ceremonial ramp from forecourt to citadel plinth
	B.ramp_solid("stone_course", Vector3(0.0, 0.0, hd1 + 4.4), Vector3(0.0, y0, hd1 + 0.55), 4.6, foot, 0.35, "stone_course", true)

	# Storey 3..4 pale adobe setback block
	var y2 := y0 + sh * 2.0
	var hw2 := 8.6
	var hd2 := 5.6
	B.wall("adobe_pale", Vector2(-hw2, -hd2), Vector2(hw2, -hd2), y2, y2 + sh * 2.0, 0.50, true)
	B.wall("adobe_pale", Vector2(-hw2, -hd2), Vector2(-hw2, hd2), y2, y2 + sh * 2.0, 0.50, true)
	B.wall("adobe_pale", Vector2(hw2, -hd2), Vector2(hw2, hd2), y2, y2 + sh * 2.0, 0.50, true)
	_add_t_wall(B, "adobe_pale", Vector2(-hw2, hd2), Vector2(hw2, hd2), y2, y2 + sh * 2.0, 0.50, hw2, 2.15)
	B.box("earth_floor", Vector3(0.0, y2 + sh * 2.0, 0.0), Vector3(hw2 * 2.0, 0.26, hd2 * 2.0), 0.0, true)
	_add_rib_parapet(B, -hw1 + 0.6, hw1 - 0.6, y2 + 0.14, hd1 - 0.22)
	_add_viga_row(B, "timber", "bone_horn", -hw2 + 0.8, hw2 - 0.8, 1.35, y2 + sh * 2.0 - 0.10, hd2, 1.0, 0.58)

	# Storey 5 Kaolin council keep + twin bone tusk standards + Aurochs crest
	var y4 := y2 + sh * 2.0
	var hw3 := 5.2
	var hd3 := 3.6
	B.wall("kaolin", Vector2(-hw3, -hd3), Vector2(hw3, -hd3), y4, y4 + sh, 0.44, true)
	B.wall("kaolin", Vector2(-hw3, -hd3), Vector2(-hw3, hd3), y4, y4 + sh, 0.44, true)
	B.wall("kaolin", Vector2(hw3, -hd3), Vector2(hw3, hd3), y4, y4 + sh, 0.44, true)
	_add_t_wall(B, "kaolin", Vector2(-hw3, hd3), Vector2(hw3, hd3), y4, y4 + sh, 0.44, hw3, 2.05)
	B.box("earth_floor", Vector3(0.0, y4 + sh, 0.0), Vector3(hw3 * 2.0, 0.24, hd3 * 2.0), 0.0, true)
	_add_rib_parapet(B, -hw2 + 0.6, hw2 - 0.6, y4 + 0.13, hd2 - 0.20)
	_add_viga_row(B, "timber", "bone_horn", -hw3 + 0.7, hw3 - 0.7, 1.15, y4 + sh - 0.08, hd3, 1.0, 0.55)
	_add_tusk_crest(B, Vector3(0.0, y4 + sh + 0.46, hd3 + 0.12), 1.45, 0.0)

	# Twin flanking tusk standards on terrace wings
	for sx: float in [-1.0, 1.0]:
		B.box("stone_course", Vector3(sx * 9.8, y2 + 0.65, hd1 - 1.0), Vector3(1.1, 1.2, 1.1), 0.0, true)
		B.box("bone_ivory", Vector3(sx * 9.8, y2 + 2.35, hd1 - 1.0), Vector3(0.28, 2.8, 0.28), sx * 0.18, true)

	_add_ladder(B, -3.4, y2, y4 + 0.65, hd2 + 1.35, hd2 + 0.20, 0.0)
	_add_ladder(B, 0.0, y4, y4 + sh + 0.60, hd3 + 1.10, hd3 + 0.18, 0.0)
	B.pop()
	return Vector2(13.2, 11.2)


static func build_great_house(rec: Dictionary, mats: Dictionary, parent: Node3D, ground: Variant = null) -> Node3D:
	var B := KBuild.new()
	var g := _gcb(ground)
	var half := draw_great_house(rec, mats, g, B, Vector3.ZERO)
	var n := B.commit(parent, mats, "KimrGreatHouse")
	n.set_meta("keep_out", [float(rec.get("x", 0.0)), float(rec.get("z", 0.0)), half.x, half.y, float(rec.get("yaw", 0.0))])
	n.set_meta("kind", "great_house")
	return n


class KmArchDefaults extends RefCounted:
	static func _flat(_x: float, _z: float) -> float:
		return 0.0
