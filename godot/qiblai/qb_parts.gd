extends RefCounted
## QIBLAI ARCHITECTURAL CRAFT PARTS (`godot/qiblai/qb_parts.gd`).
## Reusable Citadel-grade architectural components built on `SnKit` (`godot/sanctum/sn_kit.gd`):
## battered Tibetan cubes, bracketed columns, trapezoid windows, rotating Great Prayer Wheels,
## canonical 8-spoked Wheel finials (ZERO sunbursts/crosses), electrified lamp standards,
## kerbed multi-branched trees, chortens, Xanadui script steles, braziers, and animated banners.

const Kit := preload("res://sanctum/sn_kit.gd")
const QbMats := preload("res://qiblai/qb_mats.gd")


static func make_body(parent: Node3D, nm := "Col") -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.name = nm
	parent.add_child(sb)
	return sb


static func rect2(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)])


static func reg_poly(n: int, r: float, rot := 0.0, c := Vector2.ZERO) -> PackedVector2Array:
	var out := PackedVector2Array()
	for j in range(n):
		var a := rot + TAU * float(j) / float(n)
		out.append(c + Vector2(cos(a) * r, sin(a) * r))
	return out


## Battered Tibetan-Xanadu masonry volume centered at (cx, cz), rising y0..y0+h.
## Returns top dimensions Vector2(w_top, d_top).
static func battered_cube(k: Kit, key: String, cx: float, y0: float, cz: float, w: float, h: float, d: float, batter := 0.03, o := {}) -> Vector2:
	var hw := w * 0.5
	var hd := d * 0.5
	var dw := minf(h * batter, hw * 0.25)
	var dd := minf(h * batter, hd * 0.25)
	var p0 := rect2(cx - hw, cz - hd, cx + hw, cz + hd)
	var p1 := rect2(cx - (hw - dw), cz - (hd - dd), cx + (hw - dw), cz + (hd - dd))
	k.taper(key, p0, y0, p1, y0 + h, {"top": o.get("top", true), "bot": o.get("bot", false), "topkey": o.get("topkey", key)})
	if o.get("solid", true):
		k.sol_box(cx - hw, y0, cz - hd, cx + hw, y0 + h, cz + hd)
	return Vector2(w - 2.0 * dw, d - 2.0 * dd)


## Parapet frieze + dark maroon/Order twig band + gilt cornice trim capping a roofed cube.
static func parapet_crown(k: Kit, cx: float, y_top: float, cz: float, w: float, d: float, wall_key: String, band_key := "qb.band", gilt_trim := true, para_h := 0.72) -> float:
	var hw := w * 0.5
	var hd := d * 0.5
	# Protruding timber eave fascia
	k.bx("qb.timber", cx - hw - 0.14, y_top - 0.20, cz - hd - 0.14, cx + hw + 0.14, y_top + 0.02, cz + hd + 0.14, 0.02, "b")
	# Deep twig-band frieze
	k.bx(band_key, cx - hw - 0.18, y_top + 0.02, cz - hd - 0.18, cx + hw + 0.18, y_top + 0.44, cz + hd + 0.18, 0.02)
	if gilt_trim:
		k.bx("qb.gilt.m", cx - hw - 0.22, y_top + 0.44, cz - hd - 0.22, cx + hw + 0.22, y_top + 0.54, cz + hd + 0.22, 0.01)
	# Hollow parapet walls around roof perimeter (walkable roof deck if reached)
	var pt := 0.36
	var py0 := y_top + 0.54
	var py1 := py0 + para_h
	k.bx(wall_key, cx - hw, py0, cz - hd, cx + hw, py1, cz - hd + pt, 0.02)
	k.bx(wall_key, cx - hw, py0, cz + hd - pt, cx + hw, py1, cz + hd, 0.02)
	k.bx(wall_key, cx - hw, py0, cz - hd + pt, cx - hw + pt, py1, cz + hd - pt, 0.02)
	k.bx(wall_key, cx + hw - pt, py0, cz - hd + pt, cx + hw, py1, cz + hd - pt, 0.02)
	# Flat roof slab slightly recessed below parapet
	k.bx("qb.plinth", cx - hw + pt, y_top + 0.42, cz - hd + pt, cx + hw - pt, y_top + 0.56, cz + hd - pt, 0.0, "b")
	# Corner gilt coping bosses
	if gilt_trim:
		for sx: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				k.bx("qb.gilt", cx + sx * (hw - 0.18) - 0.22, py1, cz + sz * (hd - 0.18) - 0.22, cx + sx * (hw - 0.18) + 0.22, py1 + 0.22, cz + sz * (hd - 0.18) + 0.22, 0.03)
	return py1


## Sweeping Tibetan-Xanadu hipped pavilion roof with dark timber rafter soffit & upturned gilt ridge.
static func gilt_hip_roof(k: Kit, cx: float, y0: float, cz: float, w: float, d: float, h: float, roof_key := "qb.roof.gilt", eave := 1.05) -> float:
	var hw := w * 0.5 + eave
	var hd := d * 0.5 + eave
	# Bracketed timber eave soffit ring
	k.bx("qb.timber", cx - hw + 0.15, y0 - 0.18, cz - hd + 0.15, cx + hw - 0.15, y0 + 0.08, cz + hd - 0.15, 0.02)
	# Two-slope pagoda sweep (lower gentle, upper steeper)
	var mid_y := y0 + h * 0.44
	var mid_hw := hw * 0.56
	var mid_hd := hd * 0.56
	var top_hw := maxf(0.28, (w - d) * 0.28 if w > d else 0.28)
	var top_hd := maxf(0.28, (d - w) * 0.28 if d > w else 0.28)
	k.taper(roof_key, rect2(cx - hw, cz - hd, cx + hw, cz + hd), y0 + 0.06, rect2(cx - mid_hw, cz - mid_hd, cx + mid_hw, cz + mid_hd), mid_y, {"top": false})
	k.taper(roof_key, rect2(cx - mid_hw, cz - mid_hd, cx + mid_hw, cz + mid_hd), mid_y, rect2(cx - top_hw, cz - top_hd, cx + top_hw, cz + top_hd), y0 + h, {"top": true})
	# Gilded ridge beam + corner hip bosses
	k.bx("qb.gilt", cx - top_hw - 0.18, y0 + h - 0.02, cz - top_hd - 0.18, cx + top_hw + 0.18, y0 + h + 0.28, cz + top_hd + 0.18, 0.04)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.ball("qb.gilt", Vector3(cx + sx * (hw - 0.12), y0 + 0.26, cz + sz * (hd - 0.12)), 0.16, 10)
	return y0 + h + 0.28


## Recessed Tibetan trapezoid window with dark charcoal frame, tiered wooden lintel, sill, and hour-coupled lit glass.
static func tibetan_window(k: Kit, pos: Vector3, yaw: float, w := 1.05, h := 1.45, trim_key := "qb.ochre", win_key := "qb.win") -> void:
	k.push(k.at(pos, yaw))
	var hw := w * 0.5
	# Stone sill proud of wall
	k.bx("qb.plinth", -hw - 0.22, -0.10, -0.02, hw + 0.22, 0.04, 0.16, 0.02)
	# Dark flared trapezoid surround (wider at bottom, crisp at top)
	var b0 := PackedVector2Array([Vector2(-hw - 0.24, 0.0), Vector2(hw + 0.24, 0.0), Vector2(hw + 0.24, 0.10), Vector2(-hw - 0.24, 0.10)])
	var b1 := PackedVector2Array([Vector2(-hw - 0.14, 0.0), Vector2(hw + 0.14, 0.0), Vector2(hw + 0.14, 0.10), Vector2(-hw - 0.14, 0.10)])
	k.taper("qb.lacq.k", b0, 0.04, b1, h + 0.16, {"top": true})
	# Tiered timber & painted lintel hood
	k.bx(trim_key, -hw - 0.28, h + 0.14, -0.02, hw + 0.28, h + 0.30, 0.18, 0.02)
	k.bx("qb.timber.r", -hw - 0.36, h + 0.30, -0.02, hw + 0.36, h + 0.44, 0.24, 0.02)
	# Glowing recessed window pane + timber mullions
	k.quad(win_key, Vector3(-hw, 0.06, 0.11), Vector3(hw, 0.06, 0.11), Vector3(hw, h, 0.11), Vector3(-hw, h, 0.11), Vector3.BACK)
	k.bx("qb.timber", -0.04, 0.06, 0.09, 0.04, h, 0.14, 0.0)
	k.bx("qb.timber", -hw, h * 0.56 - 0.035, 0.09, hw, h * 0.56 + 0.035, 0.14, 0.0)
	k.pop()


## Carved timber column with stone lotus plinth, lacquered shaft, and stepped Tibetan bracket capital.
static func bracket_column(k: Kit, pos: Vector3, h: float, yaw := 0.0, col_key := "qb.lacq.r", cap_key := "qb.gilt", r := 0.22, solid := true) -> void:
	k.push(k.at(pos, yaw))
	# Octagonal ashlar plinth + carved stone base ring
	k.prism("qb.ashlar", reg_poly(8, r * 1.65, PI / 8.0), 0.0, 0.32)
	k.taper("qb.plinth", reg_poly(12, r * 1.38), 0.32, reg_poly(12, r * 1.08), 0.52, {"smooth": true})
	# Slightly tapered round shaft
	var shaft_top := maxf(0.9, h - 0.58)
	k.taper(col_key, reg_poly(14, r), 0.52, reg_poly(14, r * 0.88), shaft_top, {"smooth": true})
	# Gilt necking collar
	k.prism(cap_key, reg_poly(14, r * 1.05), shaft_top - 0.06, shaft_top + 0.06, {"smooth": true})
	# Stepped twin-wing Tibetan bracket capital (supports beam along X)
	k.bx("qb.timber.r", -r * 1.6, shaft_top + 0.06, -r * 1.2, r * 1.6, shaft_top + 0.24, r * 1.2, 0.02)
	k.bx(cap_key, -r * 2.5, shaft_top + 0.24, -r * 1.1, r * 2.5, shaft_top + 0.40, r * 1.1, 0.02)
	k.bx("qb.timber", -r * 3.4, shaft_top + 0.40, -r * 1.15, r * 3.4, h, r * 1.15, 0.02)
	if solid:
		k.sol_cyl(Vector3.ZERO, r * 1.3, h)
	k.pop()


## Canonical Golden Eight-Spoked Wheel of the Decree (strict closed circular rim, 8 internal spokes, ZERO external rays).
static func wheel_finial(k: Kit, pos: Vector3, yaw: float, sc := 1.0, key := "qb.gilt") -> void:
	k.push(k.at(pos, yaw))
	# Stepped lotus pedestal
	k.bx("qb.gilt.m", -0.58 * sc, 0.0, -0.26 * sc, 0.58 * sc, 0.22 * sc, 0.26 * sc, 0.03 * sc)
	k.bx(key, -0.38 * sc, 0.22 * sc, -0.18 * sc, 0.38 * sc, 0.40 * sc, 0.18 * sc, 0.02 * sc)
	var cy := 1.18 * sc
	var R := 0.72 * sc
	var rim_t := 0.11 * sc
	var depth := 0.14 * sc
	var segs := 20
	# Closed outer ring (no protruding spikes!)
	for j in range(segs):
		var a0 := TAU * float(j) / float(segs)
		var a1 := TAU * float(j + 1) / float(segs)
		var p0 := Vector3(cos(a0) * R, cy + sin(a0) * R, 0.0)
		var p1 := Vector3(cos(a1) * R, cy + sin(a1) * R, 0.0)
		var mid := (p0 + p1) * 0.5
		var seg_l := p0.distance_to(p1) + 0.02 * sc
		var ang := atan2(p1.y - p0.y, p1.x - p0.x)
		k.push(Transform3D(Basis(Vector3.BACK, ang), mid))
		k.bx(key, -seg_l * 0.5, -rim_t * 0.5, -depth * 0.5, seg_l * 0.5, rim_t * 0.5, depth * 0.5, 0.01 * sc)
		k.pop()
	# Central hub
	k.lathe_z(key, Vector3(0.0, cy, -depth * 0.55), 0.17 * sc, depth * 1.1, 14, true)
	# 8 straight internal spokes stopping cleanly at the rim
	for sp in range(8):
		var ang := float(sp) * PI * 0.25
		k.push(Transform3D(Basis(Vector3.BACK, ang), Vector3(0.0, cy, 0.0)))
		k.bx("qb.gilt.m", 0.12 * sc, -0.036 * sc, -0.045 * sc, R - rim_t * 0.35, 0.036 * sc, 0.045 * sc, 0.0)
		k.pop()
	# Twin stylized kneeling bracket flankers (deer-silhouette abstract plinths)
	for side: float in [-1.0, 1.0]:
		k.bx("qb.gilt.m", side * 0.92 * sc - 0.16 * sc, 0.0, -0.18 * sc, side * 0.92 * sc + 0.16 * sc, 0.42 * sc, 0.18 * sc, 0.03 * sc)
		k.ball(key, Vector3(side * 0.86 * sc, 0.58 * sc, 0.0), 0.14 * sc, 10, 1.35)
	k.pop()


## Bank of hand-turned gilt/copper prayer drums set inside a carved timber shrine rail (for Kora arcades & temple stairs).
static func prayer_wheel_bank(k: Kit, pos: Vector3, yaw: float, length: float, count := 8, drum_r := 0.22, drum_h := 0.72) -> int:
	k.push(k.at(pos, yaw))
	var hl := length * 0.5
	# Stone bench plinth + upper timber rail
	k.bx("qb.ashlar", -hl, 0.0, -0.34, hl, 0.56, 0.34, 0.03)
	k.bx("qb.timber.r", -hl - 0.05, 0.56, -0.32, hl + 0.05, 0.68, 0.32, 0.02)
	k.bx("qb.timber.r", -hl - 0.05, 0.72 + drum_h, -0.32, hl + 0.05, 0.88 + drum_h, 0.32, 0.02)
	k.bx("qb.gilt.m", -hl - 0.06, 0.88 + drum_h, -0.34, hl + 0.06, 0.94 + drum_h, 0.34, 0.01)
	# End uprights
	for sx: float in [-1.0, 1.0]:
		k.bx("qb.lacq.r", sx * hl - 0.09, 0.56, -0.30, sx * hl + 0.09, 0.90 + drum_h, 0.30, 0.02)
	var step := (length - 0.45) / maxf(1.0, float(count))
	var prof := PackedVector2Array([
		Vector2(0.03, 0.0), Vector2(0.03, 0.08),
		Vector2(drum_r * 1.04, 0.08), Vector2(drum_r * 1.04, 0.14),
		Vector2(drum_r, 0.14), Vector2(drum_r, 0.14 + drum_h - 0.12),
		Vector2(drum_r * 1.04, 0.14 + drum_h - 0.12), Vector2(drum_r * 1.04, 0.14 + drum_h - 0.06),
		Vector2(0.03, 0.14 + drum_h - 0.06), Vector2(0.03, 0.14 + drum_h + 0.02),
	])
	for i in range(count):
		var u := -hl + 0.225 + (float(i) + 0.5) * step
		k.push(Transform3D(Basis.IDENTITY, Vector3(u, 0.64, 0.0)))
		k.lathe("qb.mantra", prof, 12)
		k.prism("qb.gilt", reg_poly(12, drum_r * 1.06), 0.08, 0.14, {"smooth": true})
		k.prism("qb.gilt", reg_poly(12, drum_r * 1.06), 0.14 + drum_h - 0.12, 0.14 + drum_h - 0.06, {"smooth": true})
		k.pop()
	k.sol_box(-hl, 0.0, -0.34, hl, 0.94 + drum_h, 0.34)
	k.pop()
	return count


## Standalone rotating Hero Great Prayer Wheel (returns the rotating Node3D pivot for real-time spin!).
static func make_rotating_great_wheel(parent: Node3D, mats: QbMats, body: StaticBody3D, nm: String, pos: Vector3, r := 1.25, h := 3.2) -> Node3D:
	var root := Node3D.new()
	root.name = nm
	root.position = pos
	parent.add_child(root)

	# Stationary octagonal stone base + iron upper bearing spider
	var k_stat := Kit.new()
	k_stat.prism("qb.ashlar", reg_poly(8, r * 1.38, PI / 8.0), 0.0, 0.42)
	k_stat.prism("qb.gilt.m", reg_poly(16, r * 1.12), 0.42, 0.54, {"smooth": true})
	k_stat.sol_cyl(Vector3.ZERO, r * 1.25, h + 1.1)
	k_stat.build(root, mats, body, 1)

	# Rotating cylinder pivot
	var pivot := Node3D.new()
	pivot.name = "WheelDrumPivot"
	pivot.position = Vector3(0.0, 0.54, 0.0)
	root.add_child(pivot)

	var k_rot := Kit.new()
	# Hammered copper & authentic Xanadui Song script drum body
	var drum_prof := PackedVector2Array([
		Vector2(r, 0.0), Vector2(r, h),
	])
	k_rot.lathe("qb.scr.drum", drum_prof, 24)
	# Gilt relief bands & turned top lotus dome
	for band_y: float in [0.02, h * 0.33, h * 0.66, h - 0.16]:
		k_rot.prism("qb.gilt", reg_poly(24, r + 0.05), band_y, band_y + 0.16, {"smooth": true})
	# Beaded vertical brass ribs so spin is unmistakable to the eye!
	for rib_i in range(8):
		var a := float(rib_i) * PI * 0.25
		k_rot.push(k_rot.at(Vector3(cos(a) * (r + 0.02), 0.0, sin(a) * (r + 0.02)), -a))
		k_rot.bx("qb.gilt.m", -0.04, 0.12, -0.045, 0.04, h - 0.12, 0.045, 0.01)
		k_rot.pop()
	# Red-lacquered lotus dome cap + golden finial spire
	var dome_prof := PackedVector2Array([
		Vector2(r * 1.02, h), Vector2(r * 0.92, h + 0.28),
		Vector2(r * 0.56, h + 0.58), Vector2(r * 0.18, h + 0.72), Vector2(0.0, h + 0.76),
	])
	k_rot.lathe("qb.lacq.r", dome_prof, 20)
	k_rot.ball("qb.gilt", Vector3(0.0, h + 0.94, 0.0), 0.22, 12, 1.3)
	k_rot.prism("qb.iron", reg_poly(8, 0.08), -0.2, h + 1.25)
	k_rot.build(pivot, mats, null, 1)
	return pivot


## Electrified Qiblai Avenue Lamp Standard (modeled bronze post, conduit rings, scrolled bracket(s), glowing globe(s)).
static func electric_lamp_post(k: Kit, pos: Vector3, yaw := 0.0, h := 4.8, double_arm := false, glow_key := "qb.lamp") -> void:
	k.push(k.at(pos, yaw))
	# Octagonal ashlar plinth + cast-bronze base bell
	k.prism("qb.ashlar", reg_poly(8, 0.34, PI / 8.0), 0.0, 0.45)
	k.taper("qb.bronze", reg_poly(10, 0.22), 0.45, reg_poly(10, 0.11), 0.95, {"smooth": true})
	k.taper("qb.iron", reg_poly(10, 0.095), 0.95, reg_poly(10, 0.068), h, {"smooth": true})
	# Brass conduit collar rings
	for ry: float in [1.6, 3.0, h - 0.35]:
		k.prism("qb.gilt.m", reg_poly(10, 0.105), ry, ry + 0.09, {"smooth": true})
	# Crown finial
	k.ball("qb.gilt", Vector3(0.0, h + 0.16, 0.0), 0.12, 10, 1.4)
	var sides := [-1.0, 1.0] if double_arm else [1.0]
	for s: float in sides:
		var arm_x := s * 0.72
		k.bx("qb.iron", minf(0.0, arm_x), h - 0.24, -0.04, maxf(0.0, arm_x), h - 0.15, 0.04, 0.01)
		# Diagonal scroll brace
		k.tube("qb.bronze", PackedVector3Array([Vector3(s * 0.06, h - 0.78, 0.0), Vector3(s * 0.34, h - 0.50, 0.0), Vector3(arm_x * 0.85, h - 0.22, 0.0)]), 0.028, 6)
		# Tiered bronze lantern hood + frosted glowing globe
		var hood_prof := PackedVector2Array([Vector2(0.0, 0.24), Vector2(0.18, 0.12), Vector2(0.28, 0.0), Vector2(0.24, -0.04)])
		k.push(Transform3D(Basis.IDENTITY, Vector3(arm_x, h - 0.38, 0.0)))
		k.lathe("qb.bronze", hood_prof, 10)
		k.ball(glow_key, Vector3(0.0, -0.22, 0.0), 0.19, 12, 1.15)
		k.ball("qb.gilt.m", Vector3(0.0, -0.44, 0.0), 0.055, 8)
		k.pop()
	k.sol_cyl(Vector3.ZERO, 0.34, h)
	k.pop()


## Hanging electrified arcade / hall lantern suspended from ceiling/beam at `pos`.
static func hanging_lantern(k: Kit, pos: Vector3, drop := 0.85, sc := 1.0, glow_key := "qb.lamp") -> void:
	k.push(Transform3D(Basis.IDENTITY, pos))
	k.prism("qb.iron", reg_poly(6, 0.022 * sc), -drop, 0.0)
	var hood := PackedVector2Array([Vector2(0.0, 0.18 * sc), Vector2(0.22 * sc, 0.08 * sc), Vector2(0.32 * sc, 0.0), Vector2(0.26 * sc, -0.05 * sc)])
	k.push(Transform3D(Basis.IDENTITY, Vector3(0.0, -drop, 0.0)))
	k.lathe("qb.bronze", hood, 10)
	k.prism("qb.gilt.m", reg_poly(8, 0.24 * sc), -0.05 * sc, 0.0)
	k.ball(glow_key, Vector3(0.0, -0.26 * sc, 0.0), 0.20 * sc, 12, 1.25)
	k.prism("qb.gilt.m", reg_poly(8, 0.18 * sc), -0.50 * sc, -0.44 * sc)
	k.ball("qb.gilt", Vector3(0.0, -0.56 * sc, 0.0), 0.06 * sc, 8)
	k.pop()
	k.pop()


## Low stone garden pathway bollard lantern (walkable garden borders & labyrinth rings).
static func garden_bollard_lamp(k: Kit, pos: Vector3, yaw := 0.0, glow_key := "qb.lamp") -> void:
	k.push(k.at(pos, yaw))
	k.prism("qb.ashlar", reg_poly(6, 0.24), 0.0, 0.56)
	k.prism("qb.bronze", reg_poly(6, 0.20), 0.56, 0.64)
	k.prism(glow_key, reg_poly(6, 0.14), 0.64, 0.92)
	k.taper("qb.bronze", reg_poly(6, 0.26), 0.92, reg_poly(6, 0.04), 1.14)
	k.sol_cyl(Vector3.ZERO, 0.24, 1.14)
	k.pop()


## Multi-branched ornamental tree rooted in a dressed stone-kerbed soil bed (ZERO floating plants, ZERO spheres-on-sticks!).
static func kerbed_tree(k: Kit, pos: Vector3, yaw := 0.0, leaf_key := "lf.ginkgo", h := 6.2, kerb_r := 1.4, with_kerb := true, seed_i := 0) -> void:
	k.push(k.at(pos, yaw))
	var base_y := 0.0
	if with_kerb:
		# Square or octagonal dressed ashlar kerb + dark soil bed
		var kr := kerb_r
		k.bx("qb.ashlar", -kr, 0.0, -kr, kr, 0.36, -kr + 0.26, 0.02)
		k.bx("qb.ashlar", -kr, 0.0, kr - 0.26, kr, 0.36, kr, 0.02)
		k.bx("qb.ashlar", -kr, 0.0, -kr + 0.26, -kr + 0.26, 0.36, kr - 0.26, 0.02)
		k.bx("qb.ashlar", kr - 0.26, 0.0, -kr + 0.26, kr, 0.36, kr - 0.26, 0.02)
		k.bx("qb.soil", -kr + 0.24, 0.0, -kr + 0.24, kr - 0.24, 0.28, kr - 0.24, 0.0, "b")
		k.sol_box(-kr, 0.0, -kr, kr, 0.36, kr)
		base_y = 0.24

	# Tapered trunk with root flare seated solidly into soil
	var trunk_h := h * 0.56
	var r0 := clampf(h * 0.042, 0.16, 0.32)
	var lean_x := sin(float(seed_i) * 1.9) * 0.25
	var lean_z := cos(float(seed_i) * 2.3) * 0.25
	k.tube("qb.bark", PackedVector3Array([
		Vector3(0.0, base_y - 0.15, 0.0),
		Vector3(lean_x * 0.3, base_y + trunk_h * 0.45, lean_z * 0.3),
		Vector3(lean_x, base_y + trunk_h, lean_z),
	]), [r0 * 1.35, r0 * 0.85, r0 * 0.56], 8, true)
	k.sol_cyl(Vector3(0.0, base_y, 0.0), r0 * 1.2, trunk_h)

	# 5 radiating primary boughs + layered angled botanical leaf-card fans
	var crown_c := Vector3(lean_x, base_y + trunk_h, lean_z)
	for bi in range(5):
		var a := float(bi) * TAU / 5.0 + float(seed_i) * 0.73
		var reach := h * (0.30 + 0.08 * fposmod(sin(float(seed_i * 7 + bi * 13)), 1.0))
		var rise := h * (0.24 + 0.12 * float(bi % 2))
		var tip := crown_c + Vector3(cos(a) * reach, rise, sin(a) * reach)
		var mid := crown_c.lerp(tip, 0.52) + Vector3(0.0, 0.25, 0.0)
		k.tube("qb.bark", PackedVector3Array([crown_c - Vector3(0.0, 0.22, 0.0), mid, tip]), [r0 * 0.48, r0 * 0.30, r0 * 0.12], 6, true)
		_leaf_cluster(k, leaf_key, tip, h * 0.34, a)
		_leaf_cluster(k, leaf_key, mid + Vector3(0.0, 0.35, 0.0), h * 0.28, a + 0.8)
	# Upper apical crown bough
	var apex := crown_c + Vector3(0.0, h * 0.38, 0.0)
	k.tube("qb.bark", PackedVector3Array([crown_c, apex]), [r0 * 0.42, r0 * 0.14], 6, true)
	_leaf_cluster(k, leaf_key, apex, h * 0.36, float(seed_i) * 1.1)
	k.pop()


static func _leaf_cluster(k: Kit, leaf_key: String, c: Vector3, sz: float, rot0: float) -> void:
	# 3 crossed curved-pitch botanical cards (rich full volume from every angle, zero boxiness)
	var hw := sz * 0.52
	var hh := sz * 0.48
	for ci in range(3):
		var a := rot0 + float(ci) * (PI / 3.0)
		var tilt := 0.22 if ci == 0 else (-0.18 if ci == 1 else 0.12)
		k.push(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, tilt), c))
		k.panel(leaf_key, Vector3(-hw, -hh * 0.45, 0.0), Vector3(hw, -hh * 0.45, 0.0), Vector3(hw, hh * 0.75, 0.0), Vector3(-hw, hh * 0.75, 0.0), Vector3.BACK)
		k.pop()
	# Horizontal canopy fan for overhead aerial view richness
	k.push(Transform3D(Basis(Vector3.UP, rot0 + 0.4) * Basis(Vector3.RIGHT, -1.22), c + Vector3(0.0, hh * 0.25, 0.0)))
	k.panel(leaf_key, Vector3(-hw * 0.9, -hw * 0.9, 0.0), Vector3(hw * 0.9, -hw * 0.9, 0.0), Vector3(hw * 0.9, hw * 0.9, 0.0), Vector3(-hw * 0.9, hw * 0.9, 0.0), Vector3.BACK)
	k.pop()


## Grounded shrub / flower clump inside an existing soil bed.
static func shrub_tuft(k: Kit, leaf_key: String, pos: Vector3, sz := 1.0, rot0 := 0.0) -> void:
	var hw := sz * 0.55
	var hh := sz * 0.85
	for ci in range(3):
		var a := rot0 + float(ci) * (PI / 3.0)
		k.push(Transform3D(Basis(Vector3.UP, a), pos))
		k.panel(leaf_key, Vector3(-hw, -0.04, 0.0), Vector3(hw, -0.04, 0.0), Vector3(hw, hh, 0.0), Vector3(-hw, hh, 0.0), Vector3.BACK)
		k.pop()


## Canonical Qiblai Chorten (stepped ashlar base, white plastered bumpa dome, 13-ring gilt spire).
static func chorten(k: Kit, pos: Vector3, sc := 1.0, accent_key := "qb.band") -> void:
	k.push(Transform3D(Basis.IDENTITY, pos))
	k.bx("qb.ashlar", -2.2 * sc, 0.0, -2.2 * sc, 2.2 * sc, 0.55 * sc, 2.2 * sc, 0.05 * sc)
	k.bx("qb.wash", -1.75 * sc, 0.55 * sc, -1.75 * sc, 1.75 * sc, 1.85 * sc, 1.75 * sc, 0.04 * sc)
	k.bx(accent_key, -1.82 * sc, 1.50 * sc, -1.82 * sc, 1.82 * sc, 1.78 * sc, 1.82 * sc, 0.02 * sc)
	k.bx("qb.gilt.m", -1.52 * sc, 1.85 * sc, -1.52 * sc, 1.52 * sc, 2.18 * sc, 1.52 * sc, 0.03 * sc)
	# Round bumpa dome
	var bumpa := PackedVector2Array([
		Vector2(1.22 * sc, 2.18 * sc), Vector2(1.36 * sc, 2.85 * sc),
		Vector2(1.32 * sc, 3.55 * sc), Vector2(0.88 * sc, 4.15 * sc), Vector2(0.55 * sc, 4.30 * sc),
	])
	k.lathe("qb.wash", bumpa, 20)
	# Harmika box + golden conical spire rings
	k.bx("qb.gilt.m", -0.58 * sc, 4.28 * sc, -0.58 * sc, 0.58 * sc, 4.88 * sc, 0.58 * sc, 0.02 * sc)
	var spire := PackedVector2Array([
		Vector2(0.46 * sc, 4.88 * sc), Vector2(0.14 * sc, 6.75 * sc),
		Vector2(0.34 * sc, 6.82 * sc), Vector2(0.06 * sc, 7.02 * sc),
	])
	k.lathe("qb.gilt", spire, 16)
	k.ball("qb.gilt", Vector3(0.0, 7.22 * sc, 0.0), 0.18 * sc, 10, 1.2)
	k.sol_box(-2.2 * sc, 0.0, -2.2 * sc, 2.2 * sc, 4.8 * sc, 2.2 * sc)
	k.pop()


## Canonical Xanadui Decree Script Stele under a gilt roofed canopy (ZERO English!).
static func script_stele(k: Kit, pos: Vector3, yaw := 0.0, sc := 1.0) -> void:
	k.push(k.at(pos, yaw))
	k.bx("qb.ashlar", -0.95 * sc, 0.0, -0.62 * sc, 0.95 * sc, 0.45 * sc, 0.62 * sc, 0.04 * sc)
	k.bx("qb.basalt", -0.78 * sc, 0.45 * sc, -0.26 * sc, 0.78 * sc, 2.95 * sc, 0.26 * sc, 0.03 * sc)
	# Front & back canonical Xanadui script tablets
	k.panel("qb.scr.stele", Vector3(-0.66 * sc, 0.68 * sc, 0.275 * sc), Vector3(0.66 * sc, 0.68 * sc, 0.275 * sc), Vector3(0.66 * sc, 2.72 * sc, 0.275 * sc), Vector3(-0.66 * sc, 2.72 * sc, 0.275 * sc), Vector3.BACK)
	k.panel("qb.scr.stele", Vector3(0.66 * sc, 0.68 * sc, -0.275 * sc), Vector3(-0.66 * sc, 0.68 * sc, -0.275 * sc), Vector3(-0.66 * sc, 2.72 * sc, -0.275 * sc), Vector3(0.66 * sc, 2.72 * sc, -0.275 * sc), Vector3.FORWARD)
	gilt_hip_roof(k, 0.0, 2.96 * sc, 0.0, 1.8 * sc, 0.9 * sc, 0.72 * sc, "qb.roof.gilt", 0.32 * sc)
	k.sol_box(-0.95 * sc, 0.0, -0.62 * sc, 0.95 * sc, 3.6 * sc, 0.62 * sc)
	k.pop()


## Cast-bronze lotus incense brazier with glowing ember bed.
static func incense_brazier(k: Kit, pos: Vector3, sc := 1.0) -> void:
	k.push(Transform3D(Basis.IDENTITY, pos))
	k.prism("qb.ashlar", reg_poly(8, 0.62 * sc, PI / 8.0), 0.0, 0.36 * sc)
	var prof := PackedVector2Array([
		Vector2(0.32 * sc, 0.36 * sc), Vector2(0.24 * sc, 0.64 * sc),
		Vector2(0.56 * sc, 0.88 * sc), Vector2(0.62 * sc, 1.18 * sc),
		Vector2(0.52 * sc, 1.24 * sc), Vector2(0.46 * sc, 1.06 * sc),
	])
	k.lathe("qb.bronze", prof, 14)
	k.prism("qb.gilt.m", reg_poly(14, 0.63 * sc), 1.14 * sc, 1.22 * sc, {"smooth": true})
	k.prism("qb.ember", reg_poly(12, 0.44 * sc), 1.02 * sc, 1.12 * sc, {"smooth": true})
	k.sol_cyl(Vector3.ZERO, 0.62 * sc, 1.24 * sc)
	k.pop()


## Carved stone seating bench plinth.
static func stone_bench(k: Kit, pos: Vector3, yaw := 0.0, w := 2.8) -> void:
	k.push(k.at(pos, yaw))
	var hw := w * 0.5
	k.bx("qb.ashlar", -hw + 0.14, 0.0, -0.32, -hw + 0.52, 0.44, 0.32, 0.02)
	k.bx("qb.ashlar", hw - 0.52, 0.0, -0.32, hw - 0.14, 0.44, 0.32, 0.02)
	k.bx("qb.plinth", -hw, 0.44, -0.38, hw, 0.56, 0.38, 0.02)
	k.bx("qb.timber", -hw + 0.08, 0.56, -0.30, hw - 0.08, 0.61, 0.30, 0.01)
	k.sol_box(-hw, 0.0, -0.38, hw, 0.62, 0.38)
	k.pop()


## Tall cedar & gilt mast flying an Order's canonical wind-animated silk banner facing `+Z` in local space.
static func spoke_banner(k: Kit, pos: Vector3, yaw: float, ord_idx: int, pole_h := 12.0, cloth_w := 2.4) -> void:
	var oid: String = str(QbMats.ORDERS[ord_idx % 8]["id"])
	k.push(k.at(pos, yaw))
	k.prism("qb.ashlar", reg_poly(8, 0.44, PI / 8.0), 0.0, 0.55)
	k.taper("qb.timber", reg_poly(10, 0.16), 0.55, reg_poly(10, 0.09), pole_h, {"smooth": true})
	k.ball("qb.gilt", Vector3(0.0, pole_h + 0.28, 0.0), 0.20, 10, 1.4)
	# Crossbar
	var hw := cloth_w * 0.5
	k.bx("qb.lacq.r", -hw - 0.25, pole_h - 0.52, -0.09, hw + 0.25, pole_h - 0.36, 0.09, 0.02)
	k.ball("qb.gilt", Vector3(-hw - 0.28, pole_h - 0.44, 0.0), 0.11, 8)
	k.ball("qb.gilt", Vector3(hw + 0.28, pole_h - 0.44, 0.0), 0.11, 8)
	# Subdivided cloth strip for graceful vertex-shader wind ripple (UV.y 0 top -> 1 bottom)
	var cloth_h := pole_h * 0.54
	var y_top := pole_h - 0.52
	var segs := 8
	var bk := "bn." + oid
	var bf := k.buf(bk)
	var base := bf.v.size()
	var N := (k.xf.basis * Vector3.BACK).normalized()
	var T := (k.xf.basis * Vector3.RIGHT).normalized()
	for r in range(segs + 1):
		var v := float(r) / float(segs)
		var y := y_top - v * cloth_h
		for c in range(2):
			var u := float(c)
			var x := -hw if c == 0 else hw
			bf.v.append(k.xf * Vector3(x, y, 0.14))
			bf.n.append(N)
			bf.t.append_array(PackedFloat32Array([T.x, T.y, T.z, 1.0]))
			bf.u.append(Vector2(u, v))
	for r in range(segs):
		var i0 := base + r * 2
		var i1 := i0 + 1
		var i2 := i0 + 2
		var i3 := i0 + 3
		bf.i.append_array(PackedInt32Array([i0, i2, i1, i1, i2, i3]))
	k.sol_cyl(Vector3.ZERO, 0.42, 4.0)
	k.pop()


## Add a clean non-shadow or selective-shadow OmniLight3D / SpotLight3D and register it in `lights_out` for night coupling.
static func add_light(parent: Node3D, lights_out: Array, pos: Vector3, col: Color, day_e: float, night_e: float, rng := 18.0, shadow := false, att := 1.65) -> OmniLight3D:
	var L := OmniLight3D.new()
	L.position = pos
	L.light_color = col
	L.light_energy = day_e
	L.omni_range = rng
	L.omni_attenuation = att
	L.shadow_enabled = shadow
	if shadow:
		L.shadow_bias = 0.04
		L.shadow_normal_bias = 1.4
		L.shadow_blur = 1.8
	parent.add_child(L)
	lights_out.append({"node": L, "day": day_e, "night": night_e})
	return L


static func add_spot(parent: Node3D, lights_out: Array, pos: Vector3, target: Vector3, col: Color, day_e: float, night_e: float, rng := 26.0, angle_deg := 42.0, shadow := false) -> SpotLight3D:
	var L := SpotLight3D.new()
	L.position = pos
	L.light_color = col
	L.light_energy = day_e
	L.spot_range = rng
	L.spot_angle = angle_deg
	L.spot_angle_attenuation = 1.4
	L.spot_attenuation = 1.35
	L.shadow_enabled = shadow
	if shadow:
		L.shadow_bias = 0.02
		L.shadow_normal_bias = 0.8
		L.shadow_blur = 1.6
	parent.add_child(L)
	var up := Vector3.UP if absf((target - pos).normalized().y) < 0.98 else Vector3.FORWARD
	L.look_at_from_position(pos, target, up)
	lights_out.append({"node": L, "day": day_e, "night": night_e})
	return L
