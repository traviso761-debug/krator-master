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
	# Bracketed timber eave soffit ring + projecting carved cedar rafter tails along all 4 eaves (eliminates flat paper roofs in `13`, `17`, `20`, `27`!)
	k.bx("qb.timber", cx - hw + 0.15, y0 - 0.18, cz - hd + 0.15, cx + hw - 0.15, y0 + 0.08, cz + hd - 0.15, 0.02)
	var nr_x := clampi(int(hw * 1.4), 3, 12)
	for rix in range(nr_x):
		var rx_t := lerpf(cx - hw + 0.45, cx + hw - 0.45, float(rix) / float(maxi(1, nr_x - 1)))
		k.bx("qb.timber.r", rx_t - 0.06, y0 - 0.24, cz - hd - 0.06, rx_t + 0.06, y0 - 0.02, cz + hd + 0.06, 0.01)
	var nr_z := clampi(int(hd * 1.4), 3, 12)
	for riz in range(nr_z):
		var rz_t := lerpf(cz - hd + 0.45, cz + hd - 0.45, float(riz) / float(maxi(1, nr_z - 1)))
		k.bx("qb.timber.r", cx - hw - 0.06, y0 - 0.24, rz_t - 0.06, cx + hw + 0.06, y0 - 0.02, rz_t + 0.06, 0.01)
	# Two-slope pagoda sweep (lower gentle, upper steeper)
	var mid_y := y0 + h * 0.44
	var mid_hw := hw * 0.56
	var mid_hd := hd * 0.56
	var top_hw := maxf(0.28, (w - d) * 0.28 if w > d else 0.28)
	var top_hd := maxf(0.28, (d - w) * 0.28 if d > w else 0.28)
	k.taper(roof_key, rect2(cx - hw, cz - hd, cx + hw, cz + hd), y0 + 0.06, rect2(cx - mid_hw, cz - mid_hd, cx + mid_hw, cz + mid_hd), mid_y, {"top": false})
	k.taper(roof_key, rect2(cx - mid_hw, cz - mid_hd, cx + mid_hw, cz + mid_hd), mid_y, rect2(cx - top_hw, cz - top_hd, cx + top_hw, cz + top_hd), y0 + h, {"top": true})
	# Gilded ridge beam, 4 raised hip ridge ribs sealing roof hip UV seams (`20`/`22`/`24`/`30`), & corner hip bosses!
	k.bx("qb.gilt", cx - top_hw - 0.18, y0 + h - 0.02, cz - top_hd - 0.18, cx + top_hw + 0.18, y0 + h + 0.28, cz + top_hd + 0.18, 0.04)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.tube("qb.gilt.m", PackedVector3Array([
				Vector3(cx + sx * (hw - 0.10), y0 + 0.12, cz + sz * (hd - 0.10)),
				Vector3(cx + sx * mid_hw, mid_y + 0.05, cz + sz * mid_hd),
				Vector3(cx + sx * top_hw, y0 + h + 0.04, cz + sz * top_hd),
			]), 0.11, 6, true)
			k.ball("qb.gilt", Vector3(cx + sx * (hw - 0.12), y0 + 0.26, cz + sz * (hd - 0.12)), 0.16, 10)
	return y0 + h + 0.28


## Deeply recessed battered Tibetan trapezoid window with shadowed 0.24 m reveal, splayed charcoal surround, carved lintel & sill.
static func tibetan_window(k: Kit, pos: Vector3, yaw: float, w := 1.05, h := 1.45, trim_key := "qb.ochre", win_key := "qb.win") -> void:
	k.push(k.at(pos, yaw))
	var hw := w * 0.5
	# Bold projecting stone window sill & shadow corbel
	k.bx("qb.plinth", -hw - 0.26, -0.14, -0.04, hw + 0.26, 0.04, 0.26, 0.02)
	k.bx("qb.ashlar", -hw - 0.20, -0.22, -0.02, hw + 0.20, -0.12, 0.16, 0.01)
	# Deeply splayed HOLLOW Tibetan black-lacquer surround framing a true 0.16 m deep recessed shadow reveal (glass sits proudly IN FRONT of thin backplate!)
	var b0_bk := PackedVector2Array([Vector2(-hw - 0.24, -0.02), Vector2(hw + 0.24, -0.02), Vector2(hw + 0.24, 0.03), Vector2(-hw - 0.24, 0.03)])
	var b1_bk := PackedVector2Array([Vector2(-hw - 0.14, -0.02), Vector2(hw + 0.14, -0.02), Vector2(hw + 0.14, 0.03), Vector2(-hw - 0.14, 0.03)])
	k.taper("qb.lacq.k", b0_bk, 0.04, b1_bk, h + 0.16, {"top": true})
	# Left & Right splayed protruding charcoal jambs (open aperture between -hw+0.02 and +hw-0.02 -> glowing night glass 100% VISIBLE!)
	var jl0 := PackedVector2Array([Vector2(-hw - 0.26, -0.02), Vector2(-hw + 0.02, -0.02), Vector2(-hw + 0.02, 0.22), Vector2(-hw - 0.26, 0.22)])
	var jl1 := PackedVector2Array([Vector2(-hw - 0.15, -0.02), Vector2(-hw + 0.02, -0.02), Vector2(-hw + 0.02, 0.22), Vector2(-hw - 0.15, 0.22)])
	k.taper("qb.lacq.k", jl0, 0.04, jl1, h + 0.16, {"top": true})
	var jr0 := PackedVector2Array([Vector2(hw - 0.02, -0.02), Vector2(hw + 0.26, -0.02), Vector2(hw + 0.26, 0.22), Vector2(hw - 0.02, 0.22)])
	var jr1 := PackedVector2Array([Vector2(hw - 0.02, -0.02), Vector2(hw + 0.15, -0.02), Vector2(hw + 0.15, 0.22), Vector2(hw - 0.02, 0.22)])
	k.taper("qb.lacq.k", jr0, 0.04, jr1, h + 0.16, {"top": true})
	# Top proud reveal header & bottom inner sill ledge
	k.bx("qb.lacq.k", -hw - 0.16, h - 0.02, -0.02, hw + 0.16, h + 0.17, 0.22, 0.01)
	k.bx("qb.lacq.k", -hw + 0.02, 0.04, 0.03, hw - 0.02, 0.09, 0.20, 0.0)
	# Tiered projecting carved timber & painted lintel hood with subtle gilt cornice dentils
	k.bx(trim_key, -hw - 0.30, h + 0.16, -0.02, hw + 0.30, h + 0.32, 0.28, 0.02)
	k.bx("qb.timber.r", -hw - 0.40, h + 0.32, -0.02, hw + 0.40, h + 0.48, 0.34, 0.02)
	k.bx("qb.gilt.m", -hw - 0.42, h + 0.46, 0.02, hw + 0.42, h + 0.53, 0.36, 0.01)
	# Recessed glowing window pane (`z = 0.068`, cleanly recessed 0.15 m behind outer jambs & NEVER occluded!) + crisp timber mullions!
	k.quad(win_key, Vector3(-hw + 0.02, 0.08, 0.068), Vector3(hw - 0.02, 0.08, 0.068), Vector3(hw - 0.02, h - 0.02, 0.068), Vector3(-hw + 0.02, h - 0.02, 0.068), Vector3.BACK)
	k.bx("qb.timber", -0.040, 0.08, 0.068, 0.040, h - 0.02, 0.155, 0.0)
	k.bx("qb.timber", -hw + 0.02, h * 0.56 - 0.036, 0.068, hw - 0.02, h * 0.56 + 0.036, 0.155, 0.0)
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


## Canonical Golden Eight-Spoked BROKEN Wheel of the Decree (8 crisp internal spokes + iconic fractured upper-right rim gap, ZERO external rays!).
static func wheel_finial(k: Kit, pos: Vector3, yaw: float, sc := 1.0, key := "qb.gilt", with_flankers := true) -> void:
	k.push(k.at(pos, yaw))
	# Stepped lotus pedestal (sleek compact circular lotus neck when flankerless atop Council Altar in `33`!)
	if with_flankers:
		k.bx("qb.gilt.m", -0.58 * sc, 0.0, -0.26 * sc, 0.58 * sc, 0.22 * sc, 0.26 * sc, 0.03 * sc)
		k.bx(key, -0.38 * sc, 0.22 * sc, -0.18 * sc, 0.38 * sc, 0.40 * sc, 0.18 * sc, 0.02 * sc)
	else:
		k.lathe(key, PackedVector2Array([
			Vector2(0.32 * sc, 0.0), Vector2(0.24 * sc, 0.16 * sc), Vector2(0.30 * sc, 0.30 * sc), Vector2(0.16 * sc, 0.44 * sc),
		]), 14)
	var cy := 1.18 * sc
	var R := 0.72 * sc
	var rim_t := 0.115 * sc
	var depth := 0.145 * sc
	var segs := 24
	# Canonical BROKEN outer rim: deliberate ~45-deg fractured gap in upper-right quadrant (segs 2, 3, 4) symbolizing the Broken Station!
	for j in range(segs):
		if j == 2 or j == 3 or j == 4:
			continue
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
	# Fractured gilded collar bosses capping the two broken rim ends cleanly
	for ba_end: float in [TAU * 2.0 / float(segs), TAU * 5.0 / float(segs)]:
		k.ball("qb.bronze", Vector3(cos(ba_end) * R, cy + sin(ba_end) * R, 0.0), 0.078 * sc, 8)
	# Central hub
	k.lathe_z(key, Vector3(0.0, cy, -depth * 0.55), 0.18 * sc, depth * 1.1, 14, true)
	# ALL 8 bold internal spokes radiating cleanly from hub (spoke 1 reaches gracefully toward the broken rim gap!)
	for sp in range(8):
		var ang := float(sp) * PI * 0.25
		var sp_len := (R * 0.80) if sp == 1 else (R - rim_t * 0.30)
		k.push(Transform3D(Basis(Vector3.BACK, ang), Vector3(0.0, cy, 0.0)))
		k.bx(key, 0.12 * sc, -0.046 * sc, -0.052 * sc, sp_len, 0.046 * sc, 0.052 * sc, 0.005 * sc)
		k.pop()
	# Twin stylized kneeling bracket flankers (omitted when seated atop a round reliquary lotus capital!)
	if with_flankers:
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
## Features visible cast-iron top & bottom axial spindles, gilded lower turn-ring handrail, and optional 4-column shrine canopy!
static func make_rotating_great_wheel(parent: Node3D, mats: QbMats, _body: StaticBody3D, nm: String, pos: Vector3, r := 1.25, h := 3.2, with_canopy := false) -> Node3D:
	var root := Node3D.new()
	root.name = nm
	root.position = pos
	parent.add_child(root)

	# Stationary octagonal stone base, lower iron pivot collar, gilded hand-turn rail & optional 4-column canopy anchoring top spindle!
	var k_stat := Kit.new()
	k_stat.prism("qb.ashlar", reg_poly(8, r * 1.44, PI / 8.0), 0.0, 0.36)
	k_stat.prism("qb.plinth", reg_poly(8, r * 1.22, PI / 8.0), 0.36, 0.48)
	# Heavy cast-bronze & iron lotus thrust-bearing pedestal socket anchoring drum solidly to plinth (ZERO hovering gap in `08`!)
	k_stat.lathe("qb.bronze", PackedVector2Array([
		Vector2(0.62, 0.46), Vector2(0.54, 0.56), Vector2(0.42, 0.64), Vector2(0.48, 0.72), Vector2(0.28, 0.74),
	]), 16)
	k_stat.prism("qb.iron", reg_poly(12, 0.16), 0.44, 0.90, {"smooth": true})
	# Structural 4-column wooden shrine canopy sheltering outdoor Kora Hero Wheels and bearing the upper iron axle!
	if with_canopy:
		var ch := h + 1.55
		var cr := r * 1.48
		for sx: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				bracket_column(k_stat, Vector3(sx * cr, 0.36, sz * cr), ch - 0.36, 0.0, "qb.lacq.r", "qb.gilt", 0.14, true)
		# Overhead cross-tie beams anchoring the upper iron bearing hub cleanly!
		k_stat.bx("qb.timber.r", -cr - 0.18, ch - 0.14, -0.16, cr + 0.18, ch + 0.16, 0.16, 0.02)
		k_stat.bx("qb.timber.r", -0.16, ch - 0.14, -cr - 0.18, 0.16, ch + 0.16, cr + 0.18, 0.02)
		k_stat.prism("qb.iron", reg_poly(12, 0.26), ch - 0.32, ch + 0.08, {"smooth": true})
		var ctop := gilt_hip_roof(k_stat, 0.0, ch + 0.12, 0.0, cr * 2.15, cr * 2.15, 1.35, "qb.roof.gilt", 0.58)
		k_stat.ball("qb.gilt", Vector3(0.0, ctop + 0.22, 0.0), 0.20, 10, 1.3)
		k_stat.sol_cyl(Vector3.ZERO, r * 1.18, h + 1.4)
	else:
		k_stat.sol_cyl(Vector3.ZERO, r * 1.25, h + 1.1)
	# Always build wheel colliders onto a LOCAL StaticBody3D on `root` (positioned at `pos`, NEVER parent's (0,0,0)!)
	k_stat.build(root, mats, make_body(root, "WheelCol"), 1)

	# Rotating cylinder pivot (clear vertical spindle gap visible above base collar!)
	var pivot := Node3D.new()
	pivot.name = "WheelDrumPivot"
	pivot.position = Vector3(0.0, 0.68, 0.0)
	root.add_child(pivot)

	var k_rot := Kit.new()
	# Visible iron axial shaft running cleanly from below drum up into the upper bearing collar
	k_rot.prism("qb.iron", reg_poly(10, 0.095), -0.22, h + 1.18, {"smooth": true})
	# Hammered copper & authentic Xanadui Song script drum body
	var drum_prof := PackedVector2Array([
		Vector2(r, 0.0), Vector2(r, h),
	])
	k_rot.lathe("qb.scr.drum", drum_prof, 24)
	# Gilt relief bands & lower circular hand-turn ring rail with 4 radial bronze spokes!
	for band_y: float in [0.02, h * 0.33, h * 0.66, h - 0.16]:
		k_rot.prism("qb.gilt", reg_poly(24, r + 0.05), band_y, band_y + 0.16, {"smooth": true})
	k_rot.band("qb.gilt.m", reg_poly(24, r + 0.22), reg_poly(24, r + 0.13), 0.42, true)
	k_rot.band("qb.gilt.m", reg_poly(24, r + 0.22), reg_poly(24, r + 0.13), 0.34, false)
	for spi in range(8):
		var a := float(spi) * PI * 0.25
		k_rot.push(k_rot.at(Vector3(0.0, 0.38, 0.0), a))
		k_rot.bx("qb.bronze", -0.03, -0.03, r - 0.02, 0.03, 0.03, r + 0.18, 0.0)
		k_rot.pop()
	# Beaded vertical brass ribs so spin is unmistakable to the eye!
	for rib_i in range(8):
		var a := float(rib_i) * PI * 0.25
		k_rot.push(k_rot.at(Vector3(cos(a) * (r + 0.02), 0.0, sin(a) * (r + 0.02)), -a))
		k_rot.bx("qb.gilt.m", -0.04, 0.12, -0.045, 0.04, h - 0.12, 0.045, 0.01)
		k_rot.pop()
	# Red-lacquered lotus dome cap + golden finial collar
	var dome_prof := PackedVector2Array([
		Vector2(r * 1.02, h), Vector2(r * 0.92, h + 0.26),
		Vector2(r * 0.56, h + 0.54), Vector2(r * 0.18, h + 0.68), Vector2(0.11, h + 0.72),
	])
	k_rot.lathe("qb.lacq.r", dome_prof, 20)
	k_rot.ball("qb.gilt", Vector3(0.0, h + 0.86, 0.0), 0.20, 12, 1.2)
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
		# Tiered bronze lantern hood + 4-ribbed forged-bronze Tibetan filigree cage cradling the frosted glowing globe (`03`, `18`, `19`)
		var hood_prof := PackedVector2Array([Vector2(0.0, 0.26), Vector2(0.19, 0.14), Vector2(0.30, 0.0), Vector2(0.25, -0.05)])
		k.push(Transform3D(Basis.IDENTITY, Vector3(arm_x, h - 0.38, 0.0)))
		k.lathe("qb.bronze", hood_prof, 12)
		k.prism("qb.gilt.m", reg_poly(8, 0.24), -0.06, -0.01)
		k.ball(glow_key, Vector3(0.0, -0.23, 0.0), 0.185, 12, 1.18)
		for ci_l in range(4):
			var ca_l := float(ci_l) * PI * 0.5 + PI * 0.25
			k.tube("qb.bronze", PackedVector3Array([
				Vector3(cos(ca_l) * 0.22, -0.03, sin(ca_l) * 0.22),
				Vector3(cos(ca_l) * 0.24, -0.22, sin(ca_l) * 0.24),
				Vector3(cos(ca_l) * 0.14, -0.43, sin(ca_l) * 0.14),
			]), 0.016, 5, false)
		k.prism("qb.bronze", reg_poly(8, 0.15), -0.46, -0.41)
		k.ball("qb.gilt", Vector3(0.0, -0.50, 0.0), 0.058, 8)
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

	# Gnarled curving trunk with flared surface root buttresses seated solidly into soil (`10`, `12`)
	var trunk_h := h * 0.44
	var r0 := clampf(h * 0.042, 0.16, 0.31)
	var lean_x := sin(float(seed_i) * 1.9) * 0.30
	var lean_z := cos(float(seed_i) * 2.3) * 0.30
	k.tube("qb.bark", PackedVector3Array([
		Vector3(0.0, base_y - 0.15, 0.0),
		Vector3(lean_x * 0.18, base_y + trunk_h * 0.34, lean_z * 0.18),
		Vector3(lean_x * 0.72, base_y + trunk_h * 0.72, lean_z * 0.62),
		Vector3(lean_x, base_y + trunk_h, lean_z),
	]), [r0 * 1.52, r0 * 0.96, r0 * 0.74, r0 * 0.56], 8, true)
	for ri_rt in range(3):
		var ra_rt := float(ri_rt) * TAU / 3.0 + float(seed_i) * 0.8
		k.tube("qb.bark", PackedVector3Array([
			Vector3(cos(ra_rt) * r0 * 0.5, base_y + 0.42, sin(ra_rt) * r0 * 0.5),
			Vector3(cos(ra_rt) * r0 * 1.95, base_y - 0.04, sin(ra_rt) * r0 * 1.95),
		]), [r0 * 0.48, r0 * 0.22], 5, true)
	k.sol_cyl(Vector3(0.0, base_y, 0.0), r0 * 1.2, trunk_h)

	# 7 staggered primary & forked sub-boughs + multi-tiered organic layered leaf-frond dome (zero bare straight sticks!)
	var crown_c := Vector3(lean_x, base_y + trunk_h, lean_z)
	for bi in range(7):
		var a := float(bi) * TAU / 7.0 + float(seed_i) * 0.73
		var jitter := fposmod(sin(float(seed_i * 11 + bi * 17)) * 43758.5, 1.0)
		var start_f := 0.70 + 0.30 * float(bi % 3) * 0.5
		var b_start := Vector3(lean_x * start_f, base_y + trunk_h * start_f, lean_z * start_f)
		var reach := h * (0.26 + 0.14 * jitter)
		var rise := h * (0.20 + 0.18 * (0.5 + 0.5 * sin(float(bi) * 2.1 + float(seed_i))))
		var tip := crown_c + Vector3(cos(a) * reach, rise, sin(a) * reach)
		var mid := b_start.lerp(tip, 0.52) + Vector3(cos(a + 0.4) * 0.24, 0.32, sin(a + 0.4) * 0.24)
		k.tube("qb.bark", PackedVector3Array([b_start, mid, tip]), [r0 * 0.48, r0 * 0.28, r0 * 0.10], 6, true)
		_leaf_cluster(k, leaf_key, tip, h * (0.28 + 0.08 * jitter), a)
		if bi % 2 == 0:
			var sub := mid + Vector3(cos(a + 0.62) * reach * 0.48, h * 0.15, sin(a + 0.62) * reach * 0.48)
			k.tube("qb.bark", PackedVector3Array([mid, sub]), [r0 * 0.22, r0 * 0.08], 5, true)
			_leaf_cluster(k, leaf_key, sub, h * 0.26, a + 1.1)
	# Layered organic upper dome (central apex + 3 slightly offset upper crown puffs)
	var apex := crown_c + Vector3(0.0, h * 0.42, 0.0)
	k.tube("qb.bark", PackedVector3Array([crown_c, apex]), [r0 * 0.42, r0 * 0.14], 6, true)
	_leaf_cluster(k, leaf_key, apex, h * 0.30, float(seed_i) * 1.1)
	for ui in range(3):
		var ua := float(ui) * TAU / 3.0 + float(seed_i) * 0.9
		_leaf_cluster(k, leaf_key, crown_c + Vector3(cos(ua) * h * 0.14, h * 0.33, sin(ua) * h * 0.14), h * 0.26, ua + 0.6)
	k.pop()


static func _leaf_cluster(k: Kit, leaf_key: String, c: Vector3, sz: float, rot0: float) -> void:
	# Dense 9-card overlapping volumetric foliage cluster (hides bare stick tips & eliminates flat card look in `10`, `17`, `29`, `32`!)
	var hw := sz * 0.44
	var hh := sz * 0.40
	for ci in range(7):
		var a := rot0 + float(ci) * (TAU / 7.0)
		var tilt := 0.42 if (ci % 2 == 0) else -0.34
		var off := Vector3(cos(a) * sz * 0.16, (float(ci % 3) - 1.0) * sz * 0.09, sin(a) * sz * 0.16)
		k.push(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, tilt), c + off))
		k.panel(leaf_key, Vector3(-hw, -hh * 0.45, 0.0), Vector3(hw, -hh * 0.45, 0.0), Vector3(hw, hh * 0.72, 0.0), Vector3(-hw, hh * 0.72, 0.0), Vector3.BACK)
		k.pop()
	# Double overlapping domed upper canopy caps!
	for ui in range(2):
		k.push(Transform3D(Basis(Vector3.UP, rot0 + float(ui) * 1.1) * Basis(Vector3.RIGHT, -1.22 - float(ui) * 0.14), c + Vector3(0.0, hh * (0.20 + float(ui) * 0.16), 0.0)))
		k.panel(leaf_key, Vector3(-hw * 0.92, -hw * 0.92, 0.0), Vector3(hw * 0.92, -hw * 0.92, 0.0), Vector3(hw * 0.92, hw * 0.92, 0.0), Vector3(-hw * 0.92, hw * 0.92, 0.0), Vector3.BACK)
		k.pop()


## Organic feathered Himalayan cypress tree (spiraled botanical frond cards — ZERO stacked smooth cones!).
static func cypress_tree(k: Kit, pos: Vector3, h := 8.5, with_kerb := true, seed_i := 0) -> void:
	k.push(Transform3D(Basis.IDENTITY, pos))
	var by := 0.0
	if with_kerb:
		var kr := 1.05
		k.bx("qb.ashlar", -kr, 0.0, -kr, kr, 0.30, kr, 0.02)
		k.bx("qb.soil", -kr + 0.22, 0.24, -kr + 0.22, kr - 0.22, 0.32, kr - 0.22, 0.0)
		by = 0.26
	k.taper("qb.bark", reg_poly(8, 0.20), by - 0.2, reg_poly(8, 0.06), by + h * 0.76, {"smooth": true})
	var whorls := 7
	for wi in range(whorls):
		var t := float(wi) / float(whorls - 1)
		var y := by + h * (0.14 + t * 0.78)
		var profile := sin(pow(t, 0.72) * PI * 0.92) + 0.22 * (1.0 - t)
		var rad := maxf(0.28, profile * 1.18 * (h / 9.0))
		for ci in range(4):
			var a := float(seed_i) * 0.7 + float(wi) * 1.15 + float(ci) * (PI * 0.5)
			var hw := rad * 0.74
			var hh := h * 0.16 * (1.15 - 0.35 * t)
			k.push(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.28), Vector3(cos(a) * rad * 0.44, y, sin(a) * rad * 0.44)))
			k.panel("lf.cypress", Vector3(-hw, -hh * 0.35, 0.0), Vector3(hw, -hh * 0.35, 0.0), Vector3(hw, hh * 0.78, 0.0), Vector3(-hw, hh * 0.78, 0.0), Vector3.BACK)
			k.pop()
	k.sol_cyl(Vector3.ZERO, 0.45, h * 0.6)
	k.pop()


## Flat circular notched green floating lotus pad resting right on water surface (`y_water + 0.018`).
static func lotus_pad(k: Kit, pos: Vector3, r := 0.32, yaw := 0.0) -> void:
	var pts := PackedVector2Array([Vector2.ZERO])
	var segs := 12
	var notch := 0.34   # Classic V-notch cleft on one side
	for si in range(segs + 1):
		var a := yaw + notch + (TAU - 2.0 * notch) * (float(si) / float(segs))
		var rr := r * (0.96 + 0.05 * sin(float(si) * 2.3))
		pts.append(Vector2(cos(a) * rr, sin(a) * rr))
	k.push(Transform3D(Basis.IDENTITY, pos))
	k.flat("qb.lotus.pad", pts, 0.0, true)
	k.pop()


## Weathered, craggy multi-strata mountain boulder (`suiseki`) — angular faceted cliff ledges in matte slate & grey stone
## (ZERO smooth shiny charcoal blobs or felt ovals!).
static func suiseki_boulder(k: Kit, pos: Vector3, rad: float, h_main: float, seed_i := 0) -> void:
	k.push(Transform3D(Basis.IDENTITY, pos))
	# Subtle irregular mossy crevice rim tucked tightly beneath rock base (not a wide flat felt oval!)
	var moss_pts := PackedVector2Array()
	var moss_top := PackedVector2Array()
	for mi in range(14):
		var a := TAU * float(mi) / 14.0
		var w := 0.88 + 0.22 * sin(a * 3.0 + float(seed_i)) + 0.12 * cos(a * 5.0 - float(seed_i) * 1.7)
		moss_pts.append(Vector2(cos(a) * rad * 0.98 * w, sin(a) * rad * 0.98 * w))
		moss_top.append(Vector2(cos(a) * rad * 0.78 * w, sin(a) * rad * 0.78 * w))
	k.taper("qb.moss", moss_pts, 0.11, moss_top, 0.22, {"smooth": false})

	# 5 genuinely DISTINCT suiseki geological formations keyed by `seed_i % 5` (ZERO cloned pyramids in `12`, `28`!):
	var variant := int(absi(seed_i)) % 5
	var lobe_specs: Array
	if variant == 0:
		# Reclining low broad horizontal mountain-ridge slab
		lobe_specs = [
			[Vector2(-0.22, 0.04), 0.72, h_main * 0.62, 0.28, 0.06, "qb.rock.grey"],
			[Vector2(0.46, -0.06), 0.54, h_main * 0.44, 0.22, -0.10, "qb.rock.slate"],
			[Vector2(-0.56, -0.14),0.44, h_main * 0.36, -0.24, 0.08, "qb.rock.grey"],
			[Vector2(0.10, 0.34),  0.42, h_main * 0.32, 0.12, 0.18, "qb.rock.slate"],
		]
	elif variant == 1:
		# Tall asymmetrical jagged leaning crag needle with lower talus shoulder
		lobe_specs = [
			[Vector2(0.0, 0.0),    0.58, h_main * 1.06, 0.34, -0.12, "qb.rock.slate"],
			[Vector2(-0.42, 0.18), 0.46, h_main * 0.52, -0.18, 0.14, "qb.rock.grey"],
			[Vector2(0.32, -0.28), 0.38, h_main * 0.38, 0.22, -0.18, "qb.rock.slate"],
		]
	elif variant == 2:
		# Twin-peak Himalayan saddle rock (two distinct peaks flanking a low notch!)
		lobe_specs = [
			[Vector2(-0.36, 0.08), 0.54, h_main * 0.88, -0.18, 0.10, "qb.rock.grey"],
			[Vector2(0.40, -0.10), 0.48, h_main * 0.72, 0.22, -0.14, "qb.rock.slate"],
			[Vector2(0.04, 0.0),   0.46, h_main * 0.42, 0.0, 0.08, "qb.rock.grey"],
			[Vector2(-0.12, -0.36),0.36, h_main * 0.34, -0.10, -0.20, "qb.rock.slate"],
		]
	elif variant == 3:
		# Low stepped terraced boulder cluster
		lobe_specs = [
			[Vector2(0.06, 0.06),  0.68, h_main * 0.54, 0.10, 0.10, "qb.rock.slate"],
			[Vector2(-0.42, -0.22),0.50, h_main * 0.68, -0.20, -0.12, "qb.rock.grey"],
			[Vector2(0.44, 0.26),  0.40, h_main * 0.36, 0.22, 0.18, "qb.rock.grey"],
		]
	else:
		# Broad angular cliff buttress with cantilevered shoulder
		lobe_specs = [
			[Vector2(0.0, 0.0),    0.66, h_main * 0.92, -0.26, 0.14, "qb.rock.grey"],
			[Vector2(0.42, 0.16),  0.48, h_main * 0.60, 0.20, 0.22, "qb.rock.slate"],
			[Vector2(-0.38, 0.22), 0.44, h_main * 0.44, -0.18, -0.16, "qb.rock.grey"],
			[Vector2(-0.14,-0.38), 0.42, h_main * 0.36, 0.16, -0.12, "qb.rock.slate"],
		]
	for li in range(lobe_specs.size()):
		var ls: Array = lobe_specs[li]
		var off: Vector2 = (ls[0] as Vector2) * rad
		var lrad := float(ls[1]) * rad
		var lh := float(ls[2])
		var tx := float(ls[3])
		var tz := float(ls[4])
		var mat_k: String = str(ls[5])
		var rot := float(seed_i) * 1.3 + float(li) * 1.9
		var segs := 7 + (li % 3)   # Angular faceted geological rock cleavage!
		var p0 := PackedVector2Array()
		var p1 := PackedVector2Array()
		var p2 := PackedVector2Array()
		var p3 := PackedVector2Array()
		var p4 := PackedVector2Array()
		for vi in range(segs):
			var a := rot + TAU * float(vi) / float(segs)
			var crag := 0.76 + 0.30 * absf(sin(a * 2.5 + float(seed_i + li * 3))) + 0.16 * cos(a * 4.0 - float(li))
			var crag_mid := 0.78 + 0.28 * absf(cos(a * 2.0 + float(seed_i + li * 2)))
			# Horizontal geological step shelves (cantilevered strata overhang at mid-height!)
			p0.append(off + Vector2(cos(a) * lrad * crag, sin(a) * lrad * crag))
			p1.append(off + Vector2(tx * lh * 0.18, tz * lh * 0.18) + Vector2(cos(a) * lrad * 0.94 * crag_mid, sin(a) * lrad * 0.94 * crag_mid))
			p2.append(off + Vector2(tx * lh * 0.42, tz * lh * 0.42) + Vector2(cos(a + 0.08) * lrad * 0.72 * crag, sin(a + 0.08) * lrad * 0.72 * crag))
			p3.append(off + Vector2(tx * lh * 0.68, tz * lh * 0.68) + Vector2(cos(a + 0.14) * lrad * 0.56 * crag_mid, sin(a + 0.14) * lrad * 0.56 * crag_mid))
			p4.append(off + Vector2(tx * lh * 0.84, tz * lh * 0.84) + Vector2(cos(a + 0.20) * lrad * 0.22 * crag, sin(a + 0.20) * lrad * 0.22 * crag))
		k.taper(mat_k, p0, 0.12, p1, 0.12 + lh * 0.28, {"top": false, "smooth": false})
		k.taper(mat_k, p1, 0.12 + lh * 0.28, p2, 0.12 + lh * 0.52, {"top": true, "smooth": false})
		k.taper(mat_k, p2, 0.12 + lh * 0.52, p3, 0.12 + lh * 0.80, {"top": false, "smooth": false})
		k.taper(mat_k, p3, 0.12 + lh * 0.80, p4, 0.12 + lh, {"top": true, "smooth": false})
	k.sol_cyl(Vector3(0.0, 0.14, 0.0), rad * 0.85, h_main)
	k.pop()


## Forged wrought-iron & cast-bronze architectural wall sconce lantern (substantial wall backplate, scroll arm, hooded cage — ZERO bare floating wall bulbs!).
static func wall_sconce(k: Kit, pos: Vector3, yaw := 0.0, glow_key := "qb.lamp") -> void:
	k.push(k.at(pos, yaw))
	# Ornate forged-iron mounting shield backplate + scrolled bracket arm + diagonal support strut
	k.bx("qb.iron", -0.14, -0.28, -0.03, 0.14, 0.26, 0.07, 0.015)
	k.bx("qb.gilt.m", -0.10, -0.22, 0.05, 0.10, 0.20, 0.09, 0.01)
	k.bx("qb.iron", -0.045, 0.10, 0.06, 0.045, 0.18, 0.52, 0.01)
	k.tube("qb.bronze", PackedVector3Array([Vector3(0.0, -0.22, 0.08), Vector3(0.0, -0.06, 0.26), Vector3(0.0, 0.12, 0.44)]), 0.032, 6)
	# Hooded hexagonal bronze lantern cage cradling the frosted glass globe
	k.lathe_at("qb.bronze", Vector2(0.0, 0.46), PackedVector2Array([Vector2(0.04, 0.26), Vector2(0.24, 0.12), Vector2(0.26, 0.06), Vector2(0.18, 0.04)]), 10)
	k.ball(glow_key, Vector3(0.0, -0.10, 0.46), 0.155, 10, 1.20)
	for ci in range(4):
		var ca := float(ci) * PI * 0.5 + PI * 0.25
		k.bx("qb.iron", cos(ca) * 0.16 - 0.015, -0.28, 0.46 + sin(ca) * 0.16 - 0.015, cos(ca) * 0.16 + 0.015, 0.06, 0.46 + sin(ca) * 0.16 + 0.015, 0.0)
	k.prism("qb.bronze", reg_poly(6, 0.17, 0.0, Vector2(0.0, 0.46)), -0.32, -0.26)
	k.ball("qb.gilt", Vector3(0.0, -0.37, 0.46), 0.048, 8)
	k.pop()


## Architectural articulation along any long exterior monastery wall face (+Z outward):
## rhythmic stone pilasters, cream plinth dado, recessed Tibetan clerestory windows or blind arches,
## bracketed dark-timber cornice & warm wall sconces!
static func articulate_wall_run(k: Kit, pos: Vector3, yaw: float, length: float, h: float, oid: String, with_windows := true) -> void:
	k.push(k.at(pos, yaw))
	var hl := length * 0.5
	# Cream dressed-stone ground dado course + molded base lip
	k.bx("qb.ashlar", -hl, 0.0, -0.04, hl, 1.05, 0.14, 0.02)
	k.bx("qb.plinth", -hl, 1.05, -0.02, hl, 1.22, 0.18, 0.01)
	# Dark carved timber eaves bracket band beneath the wall coping
	k.bx("qb.timber.r", -hl, h - 0.85, -0.02, hl, h - 0.52, 0.22, 0.02)
	var bays := maxi(3, int(round(length / 5.4)))
	var bay_w := length / float(bays)
	for bi in range(bays + 1):
		var px := -hl + float(bi) * bay_w
		# Crisp projecting cream ashlar pilaster with capital & base block (breaks up monotony!)
		k.bx("qb.ashlar", px - 0.34, 0.0, -0.04, px + 0.34, h - 0.45, 0.24, 0.02)
		k.bx("qb.gilt.m", px - 0.38, h - 0.62, -0.04, px + 0.38, h - 0.42, 0.28, 0.01)
		# Carved timber rafter bracket tails under cornice
		if bi < bays:
			var mx := px + bay_w * 0.5
			for r_off: float in [-bay_w * 0.28, 0.0, bay_w * 0.28]:
				k.bx("qb.timber", mx + r_off - 0.10, h - 0.96, 0.02, mx + r_off + 0.10, h - 0.72, 0.34, 0.01)
			if with_windows and h >= 4.4:
				tibetan_window(k, Vector3(mx, h * 0.54, 0.04), 0.0, 0.96, 1.28, "tr." + oid, "qb.win")
			else:
				# Recessed blind ornamental frame with embossed Order glazed tile inset
				k.bx("qb.ashlar", mx - 1.15, 1.55, 0.01, mx + 1.15, h - 1.25, 0.12, 0.01)
				k.bx("t." + oid, mx - 0.92, 1.78, 0.02, mx + 0.92, h - 1.48, 0.15, 0.01)
			if bi % 2 == 0:
				wall_sconce(k, Vector3(px, 3.05, 0.24), 0.0, "qb.lamp")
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


## Canonical Qiblai Chorten (stepped lotus ashlar base, white plastered bumpa dome, sculpted harmika niches, 13-ring gilt spire).
static func chorten(k: Kit, pos: Vector3, sc := 1.0, accent_key := "qb.band") -> void:
	k.push(Transform3D(Basis.IDENTITY, pos))
	# Three-stepped ashlar lion-throne base with carved cornice moldings
	k.bx("qb.ashlar", -2.25 * sc, 0.0, -2.25 * sc, 2.25 * sc, 0.42 * sc, 2.25 * sc, 0.04 * sc)
	k.bx("qb.plinth", -2.00 * sc, 0.42 * sc, -2.00 * sc, 2.00 * sc, 0.72 * sc, 2.00 * sc, 0.03 * sc)
	k.bx("qb.wash", -1.72 * sc, 0.72 * sc, -1.72 * sc, 1.72 * sc, 1.88 * sc, 1.72 * sc, 0.03 * sc)
	k.bx(accent_key, -1.80 * sc, 1.52 * sc, -1.80 * sc, 1.80 * sc, 1.80 * sc, 1.80 * sc, 0.02 * sc)
	# Carved golden lotus-petal molding ring beneath bumpa
	k.taper("qb.gilt.m", rect2(-1.62 * sc, -1.62 * sc, 1.62 * sc, 1.62 * sc), 1.88 * sc, rect2(-1.42 * sc, -1.42 * sc, 1.42 * sc, 1.42 * sc), 2.18 * sc, {"top": true})
	# High-resolution smooth 32-seg plastered bumpa dome with carved gilded prayer niches on ALL 4 cardinal faces (`15`/`16`!)
	var bumpa := PackedVector2Array([
		Vector2(1.22 * sc, 2.18 * sc), Vector2(1.38 * sc, 2.74 * sc), Vector2(1.37 * sc, 3.30 * sc),
		Vector2(1.18 * sc, 3.82 * sc), Vector2(0.86 * sc, 4.18 * sc), Vector2(0.56 * sc, 4.30 * sc),
	])
	k.lathe("qb.wash", bumpa, 32)
	k.prism("qb.gilt.m", reg_poly(28, 1.32 * sc), 2.18 * sc, 2.32 * sc, {"smooth": true})
	for nf_i in range(4):
		k.push(k.at(Vector3.ZERO, float(nf_i) * PI * 0.5))
		k.bx("qb.gilt.m", -0.38 * sc, 2.68 * sc, 1.24 * sc, 0.38 * sc, 3.56 * sc, 1.42 * sc, 0.02 * sc)
		k.taper("qb.gilt", rect2(-0.42 * sc, 1.22 * sc, 0.42 * sc, 1.44 * sc), 3.56 * sc, rect2(-0.18 * sc, 1.20 * sc, 0.18 * sc, 1.40 * sc), 3.82 * sc, {"top": true})
		k.bx(accent_key, -0.24 * sc, 2.78 * sc, 1.36 * sc, 0.24 * sc, 3.44 * sc, 1.44 * sc, 0.01 * sc)
		k.pop()
	# Harmika relic cube with stepped cornice + recessed gilded relic moldings + draped prayer-flag garlands down to plinth corners (`15`/`16`!)
	k.bx("qb.gilt.m", -0.60 * sc, 4.28 * sc, -0.60 * sc, 0.60 * sc, 4.90 * sc, 0.60 * sc, 0.02 * sc)
	k.bx("qb.lacq.r", -0.44 * sc, 4.44 * sc, -0.63 * sc, 0.44 * sc, 4.74 * sc, 0.63 * sc, 0.01 * sc)
	k.bx("qb.lacq.r", -0.63 * sc, 4.44 * sc, -0.44 * sc, 0.63 * sc, 4.74 * sc, 0.44 * sc, 0.01 * sc)
	k.bx("qb.gilt", -0.68 * sc, 4.86 * sc, -0.68 * sc, 0.68 * sc, 5.00 * sc, 0.68 * sc, 0.01 * sc)
	for gar_i in range(4):
		var ga_c := float(gar_i) * PI * 0.5 + PI * 0.25
		var p_top_g := Vector3(cos(ga_c) * 0.56 * sc, 4.92 * sc, sin(ga_c) * 0.56 * sc)
		var p_bot_g := Vector3(cos(ga_c) * 2.15 * sc, 1.82 * sc, sin(ga_c) * 2.15 * sc)
		prayer_flag_line(k, p_top_g, p_bot_g, 0.28 * sc, 6)
	# Authentic 13-Step Tapering Golden Parasol Rings (serrated horizontal rings, NOT a smooth cone!)
	var spire := PackedVector2Array()
	var rings := 13
	for ri in range(rings):
		var t0 := float(ri) / float(rings)
		var t1 := float(ri + 1) / float(rings)
		var y0 := lerpf(5.00, 6.72, t0) * sc
		var ym := lerpf(5.00, 6.72, t0 + (t1 - t0) * 0.55) * sc
		var r_out := lerpf(0.48, 0.16, t0) * sc
		var r_in := r_out * 0.76
		spire.append(Vector2(r_out, y0))
		spire.append(Vector2(r_out * 0.96, ym))
		spire.append(Vector2(r_in, ym + 0.02 * sc))
	# Umbrella canopy disc + flame/jewel drop crown!
	spire.append(Vector2(0.36 * sc, 6.80 * sc))
	spire.append(Vector2(0.36 * sc, 6.90 * sc))
	spire.append(Vector2(0.09 * sc, 7.04 * sc))
	spire.append(Vector2(0.0, 7.12 * sc))
	k.lathe("qb.gilt", spire, 18)
	k.ball("qb.gilt", Vector3(0.0, 7.30 * sc, 0.0), 0.17 * sc, 10, 1.35)
	k.sol_box(-2.25 * sc, 0.0, -2.25 * sc, 2.25 * sc, 4.9 * sc, 2.25 * sc)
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


## Layered 6-blade volumetric curling fire & subtle swirling incense smoke (ZERO crossed X-quads or V-notched flat bases!).
static func flame_plume(k: Kit, pos: Vector3, w: float, h: float, with_smoke := true) -> void:
	k.push(Transform3D(Basis.IDENTITY, pos))
	var hw := w * 0.52
	# 6 staggered radial translucent flame sheets tilted gently inward forming a lush continuous volumetric fire cone!
	for fi in range(6):
		var fa := float(fi) * (PI / 3.0) + 0.18
		var sc_f := 1.0 if fi < 3 else 0.76
		var r_off := (0.04 if fi < 3 else 0.10) * w
		var off := Vector3(cos(fa) * r_off, -0.04 * h, sin(fa) * r_off)
		k.push(Transform3D(Basis(Vector3.UP, fa) * Basis(Vector3.RIGHT, 0.08 if fi % 2 == 0 else -0.08), off))
		k.panel("qb.flame",
			Vector3(-hw * sc_f, 0.0, 0.0), Vector3(hw * sc_f, 0.0, 0.0),
			Vector3(hw * sc_f, h * sc_f, 0.0), Vector3(-hw * sc_f, h * sc_f, 0.0), Vector3.BACK)
		k.pop()
	# Delicate curling translucent incense smoke rising softly above the flame tip (3 rotated soft wisps -> zero rigid stripe!)
	if with_smoke:
		var sw := w * 0.84
		var sh := h * 1.80
		for si in range(3):
			k.push(Transform3D(Basis(Vector3.UP, float(si) * (PI / 3.0) + 0.4), Vector3(0.0, h * 0.52, 0.0)))
			k.panel("qb.smoke",
				Vector3(-sw, 0.0, 0.0), Vector3(sw, 0.0, 0.0),
				Vector3(sw, sh, 0.0), Vector3(-sw, sh, 0.0), Vector3.BACK)
			k.pop()
	k.pop()


## High-resolution 28-sided cast-bronze lotus fire brazier with rolled lip, glowing ember dome & volumetric flame!
static func incense_brazier(k: Kit, pos: Vector3, sc := 1.0, tall_fire := false) -> void:
	k.push(Transform3D(Basis.IDENTITY, pos))
	k.prism("qb.ashlar", reg_poly(12, 0.66 * sc, PI / 12.0), 0.0, 0.34 * sc)
	# Smooth 28-segment sculpted bronze lotus cauldron with turned pedestal & rolled gadrooned rim (ZERO 10-sided facets in `07`–`09`!)
	var prof := PackedVector2Array([
		Vector2(0.42 * sc, 0.34 * sc), Vector2(0.32 * sc, 0.48 * sc), Vector2(0.24 * sc, 0.64 * sc),
		Vector2(0.46 * sc, 0.82 * sc), Vector2(0.60 * sc, 1.00 * sc), Vector2(0.66 * sc, 1.18 * sc),
		Vector2(0.62 * sc, 1.26 * sc), Vector2(0.54 * sc, 1.24 * sc), Vector2(0.48 * sc, 1.02 * sc),
	])
	k.lathe("qb.bronze", prof, 28)
	k.band("qb.gilt.m", reg_poly(28, 0.67 * sc), reg_poly(28, 0.54 * sc), 1.25 * sc, true)
	# Sculpted dark-charcoal ash bed + mounded glowing charcoal ember nuggets (`07`–`09`, `26` — real textured fuel bed!)
	k.lathe("qb.ash", PackedVector2Array([
		Vector2(0.50 * sc, 0.96 * sc), Vector2(0.46 * sc, 1.08 * sc), Vector2(0.28 * sc, 1.13 * sc), Vector2(0.18 * sc, 1.08 * sc), Vector2(0.0, 1.06 * sc),
	]), 22)
	k.lathe("qb.ember", PackedVector2Array([
		Vector2(0.22 * sc, 1.05 * sc), Vector2(0.16 * sc, 1.11 * sc), Vector2(0.08 * sc, 1.13 * sc), Vector2(0.0, 1.135 * sc),
	]), 16)
	for ci_e in range(9):
		var ea := float(ci_e) * TAU / 9.0 + 0.35
		var er := (0.11 + 0.15 * float(ci_e % 2)) * sc
		var ek := "qb.ember" if ci_e % 2 == 0 else "qb.ash"
		k.push(Transform3D(Basis.from_scale(Vector3(1.15, 0.58, 0.92)), Vector3(cos(ea) * er, 1.09 * sc, sin(ea) * er)))
		k.ball(ek, Vector3.ZERO, (0.062 + 0.014 * float(ci_e % 3)) * sc, 10)
		k.pop()
	var fw := (0.96 if tall_fire else 0.76) * sc
	var fh := (1.38 if tall_fire else 0.94) * sc
	flame_plume(k, Vector3(0.0, 1.05 * sc, 0.0), fw, fh, true)
	k.sol_cyl(Vector3.ZERO, 0.66 * sc, 1.26 * sc)
	k.pop()


## Graceful catenary string of 5-color fluttering Xanadu prayer flags suspended between world/local `p0` and `p1`.
static func prayer_flag_line(k: Kit, p0: Vector3, p1: Vector3, sag := 1.1, count := 12) -> void:
	var segs := maxi(count, 8)
	var rope_pts := PackedVector3Array()
	var flag_cols := ["w.bl", "qb.linen", "w.cr", "w.gr", "w.go"]
	var span_dir := (p1 - p0)
	span_dir.y = 0.0
	var yaw := atan2(span_dir.x, span_dir.z) + PI * 0.5
	for i in range(segs + 1):
		var t := float(i) / float(segs)
		var pt := p0.lerp(p1, t) - Vector3(0.0, sin(t * PI) * sag, 0.0)
		rope_pts.append(pt)
		if i > 0 and i < segs:
			var fk: String = flag_cols[i % flag_cols.size()]
			var fw := 0.33 + 0.03 * sin(float(i) * 1.9)
			var fh := 0.42 + 0.06 * cos(float(i) * 2.3)
			var billow := (0.10 if i % 2 == 0 else -0.08)
			k.push(k.at(pt, yaw + sin(float(i) * 1.3) * 0.20))
			# 3-segment scalloped wind-rippled cloth flag silhouette (soft tapered woven flutter!)
			var y1 := -fh * 0.36
			var y2 := -fh * 0.72
			var y3 := -fh
			k.quad(fk, Vector3(-fw * 0.50, y1, billow * 0.5), Vector3(fw * 0.50, y1, -billow * 0.3), Vector3(fw * 0.50, 0.0, 0.0), Vector3(-fw * 0.50, 0.0, 0.0), Vector3.BACK)
			k.quad(fk, Vector3(-fw * 0.46, y2, -billow * 0.6), Vector3(fw * 0.46, y2, billow * 0.8), Vector3(fw * 0.50, y1, -billow * 0.3), Vector3(-fw * 0.50, y1, billow * 0.5), Vector3.BACK)
			k.quad(fk, Vector3(-fw * 0.34, y3, billow * 0.9), Vector3(fw * 0.38, y3 * 0.96, -billow * 0.7), Vector3(fw * 0.46, y2, billow * 0.8), Vector3(-fw * 0.46, y2, -billow * 0.6), Vector3.BACK)
			k.quad(fk, Vector3(fw * 0.50, y1, -billow * 0.3), Vector3(-fw * 0.50, y1, billow * 0.5), Vector3(-fw * 0.50, 0.0, 0.0), Vector3(fw * 0.50, 0.0, 0.0), Vector3.FORWARD)
			k.quad(fk, Vector3(fw * 0.46, y2, billow * 0.8), Vector3(-fw * 0.46, y2, -billow * 0.6), Vector3(-fw * 0.50, y1, billow * 0.5), Vector3(fw * 0.50, y1, -billow * 0.3), Vector3.FORWARD)
			k.quad(fk, Vector3(fw * 0.38, y3 * 0.96, -billow * 0.7), Vector3(-fw * 0.34, y3, billow * 0.9), Vector3(-fw * 0.46, y2, -billow * 0.6), Vector3(fw * 0.46, y2, billow * 0.8), Vector3.FORWARD)
			k.pop()
	k.tube("qb.iron", rope_pts, 0.022, 5, false)


## Framed physical Jali lattice panel (adds top/bottom/side carved timber or marble stiles so ZERO paper-thin floating planes!).
static func framed_jali(k: Kit, pos: Vector3, yaw: float, w: float, h: float, jali_key := "qb.jali", frame_key := "qb.marble.w", thick := 0.10) -> void:
	k.push(k.at(pos, yaw))
	var hw := w * 0.5
	var ht := thick * 0.5
	var st := 0.10
	k.bx(frame_key, -hw, 0.0, -ht, hw, st, ht, 0.01)
	k.bx(frame_key, -hw, h - st, -ht, hw, h, ht, 0.01)
	k.bx(frame_key, -hw, st, -ht, -hw + st, h - st, ht, 0.01)
	k.bx(frame_key, hw - st, st, -ht, hw, h - st, ht, 0.01)
	k.quad(jali_key, Vector3(-hw + st * 0.8, st * 0.8, 0.0), Vector3(hw - st * 0.8, st * 0.8, 0.0),
		Vector3(hw - st * 0.8, h - st * 0.8, 0.0), Vector3(-hw + st * 0.8, h - st * 0.8, 0.0), Vector3.BACK)
	k.pop()


## Helper: emit one watertight true-radial tapered masonry voussoir wedge prism spanning XY corners `(a_in, b_in, b_out, a_out)` across `z0..z1`.
static func _arch_wedge(k: Kit, mat_k: String, a_in: Vector2, b_in: Vector2, b_out: Vector2, a_out: Vector2, z0: float, z1: float, cap_ends := false) -> void:
	var n_out := Vector3(-(b_out.y - a_out.y), b_out.x - a_out.x, 0.0).normalized()
	var n_in := Vector3(b_in.y - a_in.y, -(b_in.x - a_in.x), 0.0).normalized()
	# Front & back wedge faces
	k.quad(mat_k, Vector3(a_in.x, a_in.y, z1), Vector3(b_in.x, b_in.y, z1), Vector3(b_out.x, b_out.y, z1), Vector3(a_out.x, a_out.y, z1), Vector3.BACK)
	k.quad(mat_k, Vector3(b_in.x, b_in.y, z0), Vector3(a_in.x, a_in.y, z0), Vector3(a_out.x, a_out.y, z0), Vector3(b_out.x, b_out.y, z0), Vector3.FORWARD)
	# Continuous smooth intrados soffit & extrados back faces
	k.quad(mat_k, Vector3(a_in.x, a_in.y, z0), Vector3(b_in.x, b_in.y, z0), Vector3(b_in.x, b_in.y, z1), Vector3(a_in.x, a_in.y, z1), n_in)
	k.quad(mat_k, Vector3(a_out.x, a_out.y, z1), Vector3(b_out.x, b_out.y, z1), Vector3(b_out.x, b_out.y, z0), Vector3(a_out.x, a_out.y, z0), n_out)
	if cap_ends:
		var n_a := Vector3(-(a_out.y - a_in.y), a_out.x - a_in.x, 0.0).normalized()
		var n_b := Vector3(b_out.y - b_in.y, -(b_out.x - b_in.x), 0.0).normalized()
		k.quad(mat_k, Vector3(a_in.x, a_in.y, z0), Vector3(a_out.x, a_out.y, z0), Vector3(a_out.x, a_out.y, z1), Vector3(a_in.x, a_in.y, z1), n_a)
		k.quad(mat_k, Vector3(b_in.x, b_in.y, z1), Vector3(b_out.x, b_out.y, z1), Vector3(b_out.x, b_out.y, z0), Vector3(b_in.x, b_in.y, z0), n_b)


## Tectonically honest SMOOTH CONTINUOUS RADIAL WEDGE-VOUSSOIR PARABOLIC ARCH (`10`, `11`, `18`, `19`):
## Shared radial knot vertices eliminate ALL jagged sawtooth boxes & overhanging springing corners,
## springing 100% horizontally flush out of moulded stone impost capitals with a sculpted proud keystone!
static func parabolic_voussoir_arch(k: Kit, pos: Vector3, yaw: float, span_half: float, rise: float, depth: float, oid: String, y_spring := 0.4, segs := 36, trim_override := "") -> void:
	var trim_k := trim_override if trim_override != "" else ("b." + oid)
	k.push(k.at(pos, yaw))
	var pier_h := clampf(rise * 0.24, 1.4, 2.35)
	var arch_y0 := y_spring + pier_h
	var arch_rise := maxf(2.0, rise - pier_h)
	var hd := depth * 0.5
	# Bold projecting vertical ashlar springer piers & WIDE stepped stone impost capitals cradling BOTH inner & outer arch springings cleanly!
	for sx: float in [-1.0, 1.0]:
		var px := sx * span_half
		k.bx("qb.plinth", px - 0.94, y_spring - 0.35, -hd - 0.24, px + 0.94, y_spring + 0.42, hd + 0.24, 0.02)
		k.bx("qb.ashlar", px - 0.84, y_spring + 0.42, -hd - 0.16, px + 0.84, arch_y0 - 0.44, hd + 0.16, 0.02)
		k.bx("qb.plinth", px - 1.08, arch_y0 - 0.44, -hd - 0.26, px + 1.08, arch_y0 - 0.14, hd + 0.26, 0.02)
		k.bx(trim_k, px - 1.18, arch_y0 - 0.14, -hd - 0.30, px + 1.18, arch_y0 + 0.12, hd + 0.30, 0.01)
		k.bx("qb.gilt.m", px - 1.24, arch_y0 + 0.12, -hd - 0.32, px + 1.24, arch_y0 + 0.24, hd + 0.32, 0.01)
	# Precompute smooth continuous radial curve knots (even segment count -> exact centered keystone!)
	var n_seg := clampi(segs, 36, 44)
	if n_seg % 2 == 1:
		n_seg += 1
	var v_in := 0.48
	var v_out := 0.52
	var p_in: Array[Vector2] = []
	var p_out: Array[Vector2] = []
	var p_tr: Array[Vector2] = []
	var p_gl: Array[Vector2] = []
	var y_floor := arch_y0 + 0.22
	for i in range(n_seg + 1):
		var u := -1.0 + 2.0 * float(i) / float(n_seg)
		var cx := u * span_half
		var cy := arch_y0 + 0.22 + arch_rise * (1.0 - pow(absf(u), 2.15))
		var dy := 0.0 if absf(u) < 1e-4 else (-2.15 * arch_rise * signf(u) * pow(absf(u), 1.15))
		var n2 := Vector2(-dy, span_half).normalized()
		if i == 0 or i == n_seg:
			var sgn := -1.0 if i == 0 else 1.0
			var dx_i := clampf(v_in / maxf(absf(n2.x), 0.72), v_in, v_in * 1.22)
			var dx_o := clampf(v_out / maxf(absf(n2.x), 0.72), v_out, v_out * 1.22)
			p_in.append(Vector2(sgn * (span_half - dx_i), y_floor))
			p_out.append(Vector2(sgn * (span_half + dx_o), y_floor))
			p_tr.append(Vector2(sgn * (span_half - dx_i - 0.085), y_floor))
			p_gl.append(Vector2(sgn * (span_half + dx_o + 0.105), y_floor))
		else:
			var c2 := Vector2(cx, cy)
			var vi2 := c2 - n2 * v_in
			var vo2 := c2 + n2 * v_out
			var ti2 := c2 - n2 * (v_in + 0.085)
			var go2 := c2 + n2 * (v_out + 0.105)
			vi2.y = maxf(vi2.y, y_floor + 0.04)
			vo2.y = maxf(vo2.y, y_floor + 0.04)
			ti2.y = maxf(ti2.y, y_floor + 0.04)
			go2.y = maxf(go2.y, y_floor + 0.04)
			p_in.append(vi2)
			p_out.append(vo2)
			p_tr.append(ti2)
			p_gl.append(go2)
	var mid_lo := int(n_seg / 2) - 1
	var mid_hi := int(n_seg / 2)
	for ai in range(n_seg):
		var is_key := (ai == mid_lo or ai == mid_hi)
		var is_alt := (ai % 2 == 0)
		var v_mat := "qb.plinth" if is_key else ("qb.cut.stone" if is_alt else "qb.plinth")
		# 1. Continuous smooth masonry arch core (`-hd..+hd`)!
		_arch_wedge(k, v_mat, p_in[ai], p_in[ai + 1], p_out[ai + 1], p_out[ai], -hd, hd, false)
		# 2. Bold sculpted alternating radial cut-stone facade voussoir wedges with recessed radial shadow joints (`10`, `11`, `18`, `19` — matches bridge stereotomy!)
		if not is_key and ai > 0 and ai < n_seg - 1:
			var v_face := "qb.cut.stone" if is_alt else "qb.plinth"
			var proj_z := 0.24 if is_alt else 0.10
			var vi_a := p_in[ai].lerp(p_in[ai + 1], 0.055 if is_alt else 0.0)
			var vi_b := p_in[ai + 1].lerp(p_in[ai], 0.055 if is_alt else 0.0)
			var vo_a := p_out[ai].lerp(p_out[ai + 1], 0.055 if is_alt else 0.0)
			var vo_b := p_out[ai + 1].lerp(p_out[ai], 0.055 if is_alt else 0.0)
			for fz_v: float in [-1.0, 1.0]:
				var zv0 := fz_v * hd - (proj_z if fz_v < 0.0 else 0.02)
				var zv1 := fz_v * hd + (proj_z if fz_v > 0.0 else 0.02)
				_arch_wedge(k, v_face, vi_a, vi_b, vo_b, vo_a, zv0, zv1, true)
		# 3. Continuous unbroken Order-colored intrados archivolt trim & continuous golden extrados drip moulding!
		_arch_wedge(k, trim_k, p_tr[ai], p_tr[ai + 1], p_in[ai + 1], p_in[ai], -hd - 0.16, hd + 0.16, false)
		_arch_wedge(k, "qb.gilt.m", p_out[ai], p_out[ai + 1], p_gl[ai + 1], p_gl[ai], -hd - 0.18, hd + 0.18, false)
	# Stepped masonry spandrel haunch corbels structurally tying the lower arch extrados flanks into flanking gate towers (`10`, `11`, `18`, `19`)!
	for sx_h: float in [-1.0, 1.0]:
		var hx_in := sx_h * (span_half - 0.08)
		var hx_out := sx_h * (span_half + 1.15)
		k.bx("qb.ashlar", minf(hx_in, hx_out), arch_y0 + 0.24, -hd - 0.06, maxf(hx_in, hx_out), arch_y0 + arch_rise * 0.42, hd + 0.06, 0.02)
		k.bx("qb.plinth", minf(hx_in, hx_out) - 0.05, arch_y0 + arch_rise * 0.42, -hd - 0.12, maxf(hx_in, hx_out) + 0.05, arch_y0 + arch_rise * 0.42 + 0.26, hd + 0.12, 0.02)
	# Bold sculpted triple-stepped radial keystone boss strictly flush on intrados underside (ZERO white downward block poking through dark teal intrados in `10`/`11`!)
	var ka_in := p_in[mid_lo]
	var kb_in := p_in[mid_hi + 1]
	var ka_out := p_out[mid_lo] + Vector2(-0.10, 0.34)
	var kb_out := p_out[mid_hi + 1] + Vector2(0.10, 0.34)
	for fz_k: float in [-1.0, 1.0]:
		var zk0 := fz_k * hd - (0.34 if fz_k < 0.0 else 0.02)
		var zk1 := fz_k * hd + (0.34 if fz_k > 0.0 else 0.02)
		_arch_wedge(k, "qb.cut.stone", ka_in, kb_in, kb_out, ka_out, zk0, zk1, true)
	k.bx("qb.gilt", ka_out.x - 0.08, ka_out.y - 0.02, -hd - 0.36, kb_out.x + 0.08, ka_out.y + 0.12, hd + 0.36, 0.01)
	# Ornate forged-bronze lantern suspension rosette seated cleanly on the arch intrados soffit center!
	var apex_in_y := p_tr[mid_hi].y
	k.lathe_at("qb.bronze", Vector2(0.0, 0.0), PackedVector2Array([
		Vector2(0.32, apex_in_y + 0.02), Vector2(0.28, apex_in_y - 0.06), Vector2(0.14, apex_in_y - 0.14), Vector2(0.07, apex_in_y - 0.22),
	]), 12)
	k.pop()


## True full-depth SMOOTH CONTINUOUS RADIAL BARREL-VAULTED MASONRY SKYBRIDGE ARCH (`23`, `25`, `26`, `27`):
## Continuous shared-vertex stone vault intrados + sculpted proud facade archivolt rings + solid masonry spandrel wall infill
## tying the curved extrados seamlessly into the horizontal bridge entablature (ZERO sawtooth blocks or hollow gaps!).
static func barrel_bridge_arch(k: Kit, pos: Vector3, yaw: float, span_half: float, rise: float, vault_depth: float, oid: String, y_spring := 4.4, segs := 36) -> void:
	k.push(k.at(pos, yaw))
	var hd := vault_depth * 0.5
	# Massive stepped stone springer abutments & moulded impost corbels projecting cleanly from flanking towers!
	for sx: float in [-1.0, 1.0]:
		var px := sx * (span_half + 0.34)
		k.bx("qb.ashlar", px - 0.72, y_spring - 1.35, -hd - 0.15, px + 0.72, y_spring - 0.12, hd + 0.15, 0.03)
		k.bx("qb.plinth", px - 0.86, y_spring - 0.12, -hd - 0.22, px + 0.86, y_spring + 0.20, hd + 0.22, 0.02)
		k.bx("b." + oid, px - 0.90, y_spring + 0.20, -hd - 0.24, px + 0.90, y_spring + 0.38, hd + 0.24, 0.01)
	var n_seg := clampi(segs, 36, 44)
	if n_seg % 2 == 1:
		n_seg += 1
	var y_base := y_spring + 0.36
	var y_deck := y_base + rise + 0.56
	var p_in: Array[Vector2] = []
	var p_out: Array[Vector2] = []
	var p_tr: Array[Vector2] = []
	var p_gl: Array[Vector2] = []
	for i in range(n_seg + 1):
		var u := -1.0 + 2.0 * float(i) / float(n_seg)
		var cx := u * span_half
		var cy := y_base + rise * (1.0 - u * u)
		var dy := -2.0 * rise * u
		var n2 := Vector2(-dy, span_half).normalized()
		if i == 0 or i == n_seg:
			var sgn := -1.0 if i == 0 else 1.0
			p_in.append(Vector2(sgn * (span_half - 0.34), y_base))
			p_out.append(Vector2(sgn * (span_half + 0.44), y_base))
			p_tr.append(Vector2(sgn * (span_half - 0.43), y_base))
			p_gl.append(Vector2(sgn * (span_half + 0.55), y_base))
		else:
			var c2 := Vector2(cx, cy)
			var vi2 := c2 - n2 * 0.34
			var vo2 := c2 + n2 * 0.46
			var ti2 := c2 - n2 * 0.42
			var go2 := c2 + n2 * 0.56
			vi2.y = maxf(vi2.y, y_base + 0.03)
			vo2.y = maxf(vo2.y, y_base + 0.03)
			ti2.y = maxf(ti2.y, y_base + 0.03)
			go2.y = maxf(go2.y, y_base + 0.03)
			p_in.append(vi2)
			p_out.append(vo2)
			p_tr.append(ti2)
			p_gl.append(go2)
	var mid_lo := int(n_seg / 2) - 1
	var mid_hi := int(n_seg / 2)
	for ai in range(n_seg):
		var v_mat := "qb.cut.stone" if ai % 2 == 0 else "qb.plinth"
		# 1. Full-depth smooth continuous masonry barrel vault shell (`-hd..+hd`)!
		_arch_wedge(k, v_mat, p_in[ai], p_in[ai + 1], p_out[ai + 1], p_out[ai], -hd, hd, false)
		# 2. Solid cut-stone spandrel wall infill tying the curved extrados seamlessly UP into the flat bridge soffit (`y_deck`)!
		if p_out[ai].y < y_deck - 0.04 or p_out[ai + 1].y < y_deck - 0.04:
			var sp_a := Vector2(p_out[ai].x, minf(p_out[ai].y, y_deck - 0.02))
			var sp_b := Vector2(p_out[ai + 1].x, minf(p_out[ai + 1].y, y_deck - 0.02))
			var top_a := Vector2(sp_a.x, y_deck)
			var top_b := Vector2(sp_b.x, y_deck)
			if absf(sp_b.x - sp_a.x) > 0.02:
				k.quad("qb.ashlar", Vector3(sp_a.x, sp_a.y, hd - 0.04), Vector3(sp_b.x, sp_b.y, hd - 0.04), Vector3(top_b.x, top_b.y, hd - 0.04), Vector3(top_a.x, top_a.y, hd - 0.04), Vector3.BACK)
				k.quad("qb.ashlar", Vector3(sp_b.x, sp_b.y, -hd + 0.04), Vector3(sp_a.x, sp_a.y, -hd + 0.04), Vector3(top_a.x, top_a.y, -hd + 0.04), Vector3(top_b.x, top_b.y, -hd + 0.04), Vector3.FORWARD)
		# 3. Bold sculpted alternating radial stone voussoir face blocks with crisp recessed radial reveal joints (`23`, `25`, `26`, `27`!)
		var is_alt := (ai % 2 == 0)
		var v_face_mat := "qb.cut.stone" if is_alt else "qb.plinth"
		var proj_z := 0.28 if is_alt else 0.11
		var vi_a := p_in[ai].lerp(p_in[ai + 1], 0.05 if is_alt else 0.0)
		var vi_b := p_in[ai + 1].lerp(p_in[ai], 0.05 if is_alt else 0.0)
		var vo_a := p_out[ai].lerp(p_out[ai + 1], 0.05 if is_alt else 0.0)
		var vo_b := p_out[ai + 1].lerp(p_out[ai], 0.05 if is_alt else 0.0)
		for fz_s: float in [-1.0, 1.0]:
			var z0_f := fz_s * hd - (proj_z if fz_s < 0.0 else 0.02)
			var z1_f := fz_s * hd + (proj_z if fz_s > 0.0 else 0.02)
			_arch_wedge(k, v_face_mat, vi_a, vi_b, vo_b, vo_a, z0_f, z1_f, true)
			_arch_wedge(k, "b." + oid, p_tr[ai], p_tr[ai + 1], p_in[ai + 1], p_in[ai], fz_s * hd - (0.20 if fz_s < 0.0 else 0.02), fz_s * hd + (0.20 if fz_s > 0.0 else 0.02), false)
			_arch_wedge(k, "qb.gilt.m", p_out[ai], p_out[ai + 1], p_gl[ai + 1], p_gl[ai], fz_s * hd - (0.22 if fz_s < 0.0 else 0.02), fz_s * hd + (0.22 if fz_s > 0.0 else 0.02), false)
	# Sculpted proud triple-stepped bridge keystone boss on both facades (`23`, `25`, `26`, `27`!)
	var ka_in := p_in[mid_lo] - Vector2(0.0, 0.04)
	var kb_in := p_in[mid_hi + 1] - Vector2(0.0, 0.04)
	var ka_out := p_out[mid_lo] + Vector2(-0.06, 0.24)
	var kb_out := p_out[mid_hi + 1] + Vector2(0.06, 0.24)
	for fz_k: float in [-1.0, 1.0]:
		var zk0 := fz_k * hd - (0.30 if fz_k < 0.0 else 0.02)
		var zk1 := fz_k * hd + (0.30 if fz_k > 0.0 else 0.02)
		_arch_wedge(k, "qb.ashlar", ka_in, kb_in, kb_out, ka_out, zk0, zk1, true)
		k.bx("qb.gilt", ka_out.x - 0.06, ka_out.y - 0.04, zk0 - 0.03, kb_out.x + 0.06, ka_out.y + 0.08, zk1 + 0.03, 0.01)
	k.pop()


## Lived-in woven silk / brocade market & pilgrim shade canopy stall (wood poles, sloped canopy, goods table & ceramic jars).
static func market_awning(k: Kit, pos: Vector3, yaw: float, w := 4.4, d := 2.8, cloth_key := "qb.rug.cr") -> void:
	k.push(k.at(pos, yaw))
	var hw := w * 0.5
	var hd := d * 0.5
	for sx: float in [-1.0, 1.0]:
		k.bx("qb.timber", sx * hw - 0.08, 0.0, -hd - 0.08, sx * hw + 0.08, 3.15, -hd + 0.08, 0.01)
		k.bx("qb.timber", sx * hw - 0.08, 0.0, hd - 0.08, sx * hw + 0.08, 2.55, hd + 0.08, 0.01)
	# Sloped pitched woven fabric canopy + hanging front valance!
	k.quad(cloth_key, Vector3(-hw - 0.25, 3.15, -hd - 0.20), Vector3(hw + 0.25, 3.15, -hd - 0.20),
		Vector3(hw + 0.25, 2.52, hd + 0.30), Vector3(-hw - 0.25, 2.52, hd + 0.30), Vector3(0.0, 0.96, 0.28).normalized())
	k.quad(cloth_key, Vector3(-hw - 0.25, 2.52, hd + 0.30), Vector3(hw + 0.25, 2.52, hd + 0.30),
		Vector3(hw + 0.25, 2.18, hd + 0.30), Vector3(-hw - 0.25, 2.18, hd + 0.30), Vector3.BACK)
	# Timber offering/tea counter + ceramic vessels & warm brass lantern
	k.bx("qb.timber.r", -hw + 0.35, 0.0, -hd + 0.35, hw - 0.35, 0.88, 0.25, 0.02)
	k.bx("qb.linen", -hw + 0.45, 0.88, -hd + 0.42, hw - 0.45, 0.94, 0.18, 0.01)
	for ji in range(3):
		var jx := -hw * 0.55 + float(ji) * (hw * 0.55)
		k.lathe_at("qb.ceramic.tq" if ji % 2 == 0 else "qb.bronze", Vector2(jx, -0.35),
			PackedVector2Array([Vector2(0.14, 0.94), Vector2(0.22, 1.18), Vector2(0.12, 1.38)]), 10)
	hanging_lantern(k, Vector3(0.0, 2.86, 0.15), 0.35, 0.65, "qb.lamp")
	k.sol_box(-hw, 0.0, -hd, hw, 1.0, hd * 0.4)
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
	# Multi-column organically billowing 3D silk drape mesh (5 cols x 16 rows with supple S-curve wind ripple & curved normals — kills flat rigid board look in `03`/`18`/`25`/`26`/`27`!)
	var cloth_h := pole_h * 0.56
	var y_top := pole_h - 0.52
	var rows := 16
	var cols := 5
	var bk := "bn." + oid
	var bf := k.buf(bk)
	var base := bf.v.size()
	var T := (k.xf.basis * Vector3.RIGHT).normalized()
	for r in range(rows + 1):
		var v := float(r) / float(rows)
		var y := y_top - v * cloth_h
		var w_scale := 1.0 - 0.14 * smoothstep(0.76, 1.0, v)
		var hang_k := smoothstep(0.0, 0.88, v)
		var x_sway := sin(v * PI * 1.45 + float(ord_idx) * 0.9) * (cloth_w * 0.09) * hang_k
		for c in range(cols):
			var u := float(c) / float(cols - 1)
			var x_loc := lerpf(-hw, hw, u) * w_scale + x_sway
			var cup := sin(u * PI) * 0.10 * hang_k
			var ripple := (sin(v * PI * 2.2 + float(ord_idx) * 0.7) * 0.14 + sin(v * PI * 4.5 + u * 2.6) * 0.04) * hang_k
			var z_drape := 0.32 + cup + ripple
			var dz_dv := (cos(v * PI * 2.2 + float(ord_idx) * 0.7) * 0.14 * PI * 2.2) * hang_k / maxf(cloth_h, 1.0)
			var dz_du := (cos(u * PI) * PI * 0.10) * hang_k / maxf(cloth_w, 0.5)
			var n_loc := Vector3(-dz_du, dz_dv, 1.0).normalized()
			var N := (k.xf.basis * n_loc).normalized()
			bf.v.append(k.xf * Vector3(x_loc, y, z_drape))
			bf.n.append(N)
			bf.t.append_array(PackedFloat32Array([T.x, T.y, T.z, 1.0]))
			bf.u.append(Vector2(u, v))
	for r in range(rows):
		for c in range(cols - 1):
			var i0 := base + r * cols + c
			var i1 := i0 + 1
			var i2 := i0 + cols
			var i3 := i2 + 1
			bf.i.append_array(PackedInt32Array([i0, i2, i1, i1, i2, i3]))
	# Twin hanging gilt silk fringe tassels at crossbar ends!
	for sx_t: float in [-1.0, 1.0]:
		k.bx("qb.gilt.m", sx_t * (hw + 0.14) - 0.03, y_top - 0.65, -0.03, sx_t * (hw + 0.14) + 0.03, y_top, 0.03, 0.0)
		k.taper("qb.lacq.r", reg_poly(8, 0.03, 0.0, Vector2(sx_t * (hw + 0.14), 0.0)), y_top - 0.62, reg_poly(8, 0.08, 0.0, Vector2(sx_t * (hw + 0.14), 0.0)), y_top - 0.92)
	k.sol_cyl(Vector3.ZERO, 0.42, 4.0)
	k.pop()


## Add a clean non-shadow or selective-shadow OmniLight3D / SpotLight3D and register it in `lights_out` for night coupling.
static func add_light(parent: Node3D, lights_out: Array, pos: Vector3, col: Color, day_e: float, night_e: float, rng := 18.0, shadow := false, att := 1.65, spec := 1.0) -> OmniLight3D:
	var L := OmniLight3D.new()
	L.position = pos
	L.light_color = col
	L.light_energy = day_e
	L.light_specular = spec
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
