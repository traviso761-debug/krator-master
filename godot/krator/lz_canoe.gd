extends RefCounted
## THE LIZARDMAN CANOE (2026-12-06; the owner: "give me a lizardman canoe, fishing boat, and cargo ferry for lake
## traffic in the rift"). A sleek double-ended Rift lake and fen canoe (6.6 m by 1.38 m, drawing 0.28 m), built
## procedurally here (no .glb, no paid calls) and bound in RideCars.WATERCRAFT_SPECS as `lizardman_canoe`. Also holds
## the shared Lizardman watercraft PBR material library (MATS) and sculptural motifs (pointed bone arch-ribs, curled
## horns, squared leiwen panels with the single deliberate fracture 'the Lie', round-whorl cast bronze spiral eyes,
## taotie stem plates, and clapperless Shang bronze bianzhong bells) reused by lz_fishing_boat.gd and lz_cargo_ferry.gd.
##
## STRICT CULTURAL & MATERIAL LAWS (kits/lizardmen/DESIGN.md, LIZARDMEN-CENSUS.md section 5.2):
##   - Zero sails, zero masts, zero flags/banners/pennants (a sail is too near a banner; silence made visible).
##   - Zero ferrous iron or steel (verdigris and cast Shang bronze only).
##   - Zero woven plant cloth (waterproofed black & oxblood lacquer over bundled marsh-reed, split cane, cured hide,
##     iridescent hexapod chitin, and carved bone/horn/ivory).
##   - Odd structural counts everywhere: 7 external bone ribs, 3 bone-and-cane thwarts, 3 paddles (2 side + 1 steering).
##   - Pointed arches and sharp double-ended prows (never round Marsh-Arab arches), mirrored chirality leiwen friezes.
const F := preload("res://krator/xa_longtail_ferry.gd")

const ZS := -3.3             # aft stem head (double-ended pointed hull)
const ZB := 3.3              # fore stem head
const Z_MID := 0.0
const BEAM := 1.38
const DRAFT := 0.28
const TH := 0.038
const DECK_Y := 0.10         # split-cane floor sole, clear above lake swell crests
const FLOOR_Z0 := -2.55
const FLOOR_Z1 := 2.55
const SEAT_Y := F.SEAT_Y     # 0.47 m over DECK_Y (matches XaLongtailFerry.sit_on)
const THWARTS := [[-2.15, 1.0, false], [-1.22, 1.0, true], [1.22, -1.0, true]]  # 3 thwarts (odd): [z, face_dir, seated]
const THWART_D := 0.24
const RIB_ZS := [-2.10, -1.40, -0.70, 0.0, 0.70, 1.40, 2.10]                    # 7 external bone ribs (odd)
const HELM := Vector3(0.0, DECK_Y, -1.72)
const RAIL_H := 0.85
const NZ := 40
const TS := F.TS

## Shared Lizardman watercraft PBR materials (core/materials/library/*, zero ferrous metal, zero woven cloth)
const MATS := {
	"lz_lacq_black": ["wood.lacquer", 1.4, 0x1a1612, 0.90, 0.0, false, 1.0],
	"lz_lacq_oxblood": ["wood.lacquer.crimson", 1.4, 0x5c1a16, 0.85, 0.0, false, 1.0],
	"lz_reed": ["reed.bundle", 1.2, 0xb89a5a, 0.65, 0.0, false, 1.0],
	"lz_reed_dark": ["reed.bundle", 1.2, 0x765e36, 0.70, 0.0, false, 1.0],
	"lz_cane": ["fibre.cane", 0.9, 0xc4aa70, 0.55, 0.0, false, 0.0],
	"lz_cane_along": ["fibre.cane", 0.9, 0xb89e66, 0.55, 0.0, false, 1.0],
	"lz_mat": ["fibre.reedmat", 0.9, 0xc8ae72, 0.60, 0.0, false, 0.0],
	"lz_mat_2s": ["reed.mat.woven", 0.8, 0xbca064, 0.65, 0.0, true, 0.0],
	"lz_bone": ["organic.bone", 0.9, 0xe2dac2, 0.55, 0.0, false, 0.0],
	"lz_bone_old": ["organic.bone", 0.9, 0xc4b48c, 0.65, 0.0, false, 0.0],
	"lz_ivory": ["bone.ivory", 0.8, 0xd8ccae, 0.50, 0.0, false, 0.0],
	"lz_horn": ["bone.horn", 0.7, 0xb4a078, 0.60, 0.0, false, 0.0],
	"lz_hide": ["hide.leather033c", 1.4, 0x866640, 0.70, 0.0, false, 0.0],
	"lz_hide_pale": ["hide.leather008", 1.2, 0xb49872, 0.65, 0.0, false, 0.0],
	"lz_chitin": ["organic.chitin.iridescent", 0.8, 0x384e54, 0.35, 0.12, false, 0.0],
	"lz_scale": ["organic.scale", 0.45, 0x4c6852, 0.55, 0.08, false, 0.0],
	"lz_bronze_verd": ["metal.bronze.verdigris", 0.8, 0x4a8a7a, 0.35, 0.55, false, 0.0],
	"lz_bronze_cast": ["metal.bronze.cast", 0.8, 0x7e6c3e, 0.50, 0.72, false, 0.0],
	"lz_rope": ["fibre.rope", 0.3, 0x725a34, 0.65, 0.0, false, 0.0],
	"lz_net": ["fibre.rope.twist", 0.12, 0x58462e, 0.75, 0.0, true, 0.0],
	"lz_clay": ["ceramic.terracotta", 0.45, 0x9c6e48, 0.55, 0.0, false, 0.0],
	"lz_jade": ["stone.amazonite", 0.5, 0x348268, 0.40, 0.0, false, 0.0],
	"lz_lakecake": ["fibre.reedmat", 0.4, 0x58723c, 0.85, 0.0, false, 0.0],
	"lz_halite": ["stone.basalt.polished", 0.5, 0xdcd6c8, 0.88, 0.0, false, 0.0],
	"lz_basalt": ["stone.basalt.polished", 1.2, 0x48524a, 0.70, 0.0, false, 0.0],
	"lz_gourd": ["organic.gourd", 0.35, 0xc29244, 0.55, 0.0, false, 0.0],
}

const SPEC := {
	"native": "lz_canoe", "variant": "", "culture": "lizardmen",
	"factions": ["lizardmen"],
	"bounds_whd": [2.028, 1.932, 6.861], "draft_m": DRAFT, "deck_y": DECK_Y,
	"hull_len_m": 6.6, "beam_m": BEAM,
	"helm_offset": HELM,
	"passenger_offsets": [Vector3(0.0, DECK_Y, -0.45), Vector3(0.0, DECK_Y, 0.45)],
	"deck": {"x": 0.32, "z": 0.75, "y": DECK_Y},
	"walk_deck": {"deck_size": Vector3(0.92, 0.20, 4.6), "deck_y": DECK_Y - 0.10},
	"speed_mps": 3.6, "turn_rate_rad_s": 0.72,
	"slots": [], "default_slots": [],
	"pivots": ["Pivot_Paddle_F", "Pivot_Paddle_R", "Pivot_SteeringSweep"],
	"crew": {"people": "lizardmen", "tiers": [["skink_forager", 0.45], ["iguana_fisher", 0.35], ["basilisk_stalker", 0.20]]},
	"bench_seats": [
		{"seat": Vector3(0.0, 0.57, -1.22), "yaw": 0.0000, "clip": "ual_sit"},
		{"seat": Vector3(0.0, 0.57, 1.22), "yaw": 3.1416, "clip": "ual_sit_talk"},
	],
}


static func register_mats() -> void:
	F.add_mats(MATS)


# ========================================================================================================== shared Lizardman motifs
## Tapered quadratic-bezier horn or tusk rising from `root_pos`, turned `yaw` around +Y (0 curls toward +Z, PI curls toward -Z).
static func add_horn(g: Dictionary, m: String, root_pos: Vector3, yaw: float, length: float, r0: float, curl: float = 0.62, lean: float = 0.16, seg: int = 8) -> void:
	var bs := Basis(Vector3.UP, yaw)
	var a := Vector3.ZERO
	var c := Vector3(0.0, length * 0.62 * cos(lean), length * 0.62 * sin(lean))
	var b := Vector3(0.0, length * cos(lean + curl * 0.9), length * (sin(lean + curl * 0.9) + curl * 0.24))
	var pts: Array = []
	var rads: Array = []
	var n := 9
	for i in n:
		var t := float(i) / float(n - 1)
		var u := 1.0 - t
		var p := u * u * a + 2.0 * u * t * c + t * t * b
		pts.append(root_pos + bs * p)
		rads.append(maxf(0.012, r0 * (1.0 - 0.86 * t)))
	F._tube(g, m, pts, rads, seg, true)


## Cast-bronze spiral-eye oculus (DESIGN.md 2.2 & 2.3a): round whorl winding in to a turquoise/jade spiral pupil.
static func add_spiral_eye(g: Dictionary, c: Vector3, normal_ax: Vector3, R: float, mir: bool = false) -> void:
	var ax := normal_ax.normalized()
	var u := (Vector3.UP if absf(ax.dot(Vector3.UP)) < 0.9 else Vector3.FORWARD).cross(ax).normalized()
	var w := ax.cross(u).normalized()
	var th := maxf(0.016, R * 0.16)
	F._tube(g, "lz_bronze_cast", [c - ax * (th * 0.6), c + ax * (th * 0.4)], R, 14, true)
	var sgn := -1.0 if mir else 1.0
	var whorl: Array = []
	var wrad: Array = []
	for k in 19:
		var t := float(k) / 18.0
		var ang := sgn * t * TAU * 2.15
		var rr := R * (0.82 - 0.64 * t)
		whorl.append(c + (u * cos(ang) + w * sin(ang)) * rr + ax * (th * 0.42 + 0.008 * t))
		wrad.append(maxf(0.006, R * 0.075 * (1.0 - 0.25 * t)))
	F._tube(g, "lz_bronze_verd", whorl, wrad, 5, true)
	F._ball(g, "lz_jade", c + ax * (th * 0.48), maxf(0.014, R * 0.22), 8, 5)


## Squared Shang-bronze leiwen spiral panel on local XY plane of `bs` (+Z outward), width `W` by height `H`, `ncells` along X.
## Enforces paired chirality (`mirror`) and omits stroke #3 in one cell ("the Lie" / "the Flaw", DESIGN.md 2.2).
static func add_leiwen_panel(g: Dictionary, c: Vector3, bs: Basis, W: float, H: float, ncells: int = 3, mirror: bool = false, back_m: String = "lz_lacq_black") -> void:
	if back_m != "":
		F._box(g, back_m, c, Vector3(W, H, 0.024), bs)
	var cw := W / float(maxi(ncells, 1))
	var ch := H
	var s_sz := minf(cw, ch) * 0.82
	var bar_t := maxf(0.012, s_sz * 0.11)
	var bar_d := 0.020
	var flaw_idx := ncells / 2
	for ci in ncells:
		var cx := -W * 0.5 + cw * (float(ci) + 0.5)
		var chir := (-1.0 if mirror else 1.0) * (1.0 if (ci < (ncells + 1) / 2) else -1.0)
		var hs := s_sz * 0.44
		var pts := [
			Vector2(-chir * hs, -hs),
			Vector2(chir * hs, -hs),
			Vector2(chir * hs, hs),
			Vector2(-chir * 0.70 * hs, hs),
			Vector2(-chir * 0.70 * hs, -0.52 * hs),
			Vector2(chir * 0.44 * hs, -0.52 * hs),
			Vector2(chir * 0.44 * hs, 0.40 * hs),
			Vector2(-chir * 0.18 * hs, 0.40 * hs),
		]
		for si in pts.size() - 1:
			if ci == flaw_idx and si == 3:
				continue   # deliberate single break in the leiwen band ("the Lie")
			var a: Vector2 = pts[si]
			var b: Vector2 = pts[si + 1]
			var mid := (a + b) * 0.5
			var sx := absf(b.x - a.x) + bar_t
			var sy := absf(b.y - a.y) + bar_t
			F._box(g, "lz_bronze_verd", c + bs * Vector3(cx + mid.x, mid.y, 0.018), Vector3(sx, sy, bar_d), bs)


## Bilateral Shang taotie bronze mask escutcheon (dissolving face-into-pattern, DESIGN.md 2.1).
static func add_taotie_plate(g: Dictionary, c: Vector3, bs: Basis, W: float, H: float) -> void:
	F._box(g, "lz_lacq_oxblood", c, Vector3(W, H, 0.028), bs)
	F._box(g, "lz_bronze_verd", c + bs * Vector3(0.0, 0.0, 0.016), Vector3(W * 0.10, H * 0.88, 0.024), bs)
	for s: float in [-1.0, 1.0]:
		# curled brow-horn bar & cheek hook
		F._box(g, "lz_bronze_verd", c + bs * Vector3(s * W * 0.26, H * 0.30, 0.018), Vector3(W * 0.36, H * 0.12, 0.024), bs)
		F._box(g, "lz_bronze_verd", c + bs * Vector3(s * W * 0.40, H * 0.12, 0.018), Vector3(W * 0.10, H * 0.32, 0.024), bs)
		F._box(g, "lz_bronze_verd", c + bs * Vector3(s * W * 0.24, -H * 0.28, 0.018), Vector3(W * 0.32, H * 0.11, 0.024), bs)
		add_spiral_eye(g, c + bs * Vector3(s * W * 0.24, H * 0.02, 0.022), bs * Vector3(0.0, 0.0, 1.0), minf(W, H) * 0.16, s < 0.0)


## Clapperless Shang bianzhong bronze bell hung from `top_pos` ("Silence made visible", DESIGN.md 2.2: hollow rim, no clapper).
static func add_clapperless_bell(g: Dictionary, top_pos: Vector3, bh: float, br: float) -> void:
	F._tube(g, "lz_rope", [top_pos, top_pos + Vector3(0.0, -0.09, 0.0)], 0.011, 5, true)
	var y0 := top_pos.y - 0.09
	# Outer bell shell tapering outward to mouth, with verdigris bands (capped cleanly, no hanging clapper)
	F._tube(g, "lz_bronze_cast", [
		Vector3(top_pos.x, y0, top_pos.z),
		Vector3(top_pos.x, y0 - bh * 0.18, top_pos.z),
		Vector3(top_pos.x, y0 - bh * 0.68, top_pos.z),
		Vector3(top_pos.x, y0 - bh, top_pos.z),
	], [br * 0.32, br * 0.76, br * 0.94, br], 12, true)
	for f: float in [0.42, 0.80]:
		var ry := y0 - bh * f
		var rr := br * lerpf(0.76, 1.0, f) + 0.008
		var ring: Array = []
		for k in 13:
			var a := TAU * float(k) / 12.0
			ring.append(Vector3(top_pos.x + cos(a) * rr, ry, top_pos.z + sin(a) * rr))
		F._tube(g, "lz_bronze_verd", ring, 0.009, 5, false)


## Pointed-arch exoskeletal shelter (NEVER round mudhif arches: y = y0 + rise * (1 - u^0.72), odd rib count `n_ribs`,
## external bone arch-ribs crossing past the ridge as horns, solid outer hide + separate inset inner cane liner).
static func pointed_shelter_y(x: float, hw: float, y_eave: float, y_ridge: float) -> float:
	var u := clampf(absf(x) / maxf(hw, 0.05), 0.0, 1.0)
	return y_eave + (y_ridge - y_eave) * (1.0 - pow(u, 0.72))


static func add_pointed_shelter(g: Dictionary, z0: float, z1: float, hw_fn: Callable, eave_fn: Callable, y_ridge: float, n_ribs: int, rib_r: float = 0.042, past: float = 0.22) -> void:
	assert(n_ribs % 2 == 1, "Lizardman shelters require an odd rib count")
	var nu := 10
	var nz_s := maxi(6, n_ribs + 1)
	for side_s: float in [-1.0, 1.0]:
		var outer_grid: Array = []
		var inner_grid: Array = []
		var norm_grid: Array = []
		for iz in nz_s + 1:
			var z := lerpf(z0, z1, float(iz) / float(nz_s))
			var hw := float(hw_fn.call(z))
			var ye := float(eave_fn.call(z))
			var orow: Array = []
			var irow: Array = []
			var nrow: Array = []
			for iu in nu + 1:
				var u := float(iu) / float(nu)   # 0 at ridge cusp, 1 at eave
				var x := side_s * hw * u
				var y := pointed_shelter_y(x, hw, ye, y_ridge)
				var u_eps := maxf(u, 0.04)
				var dydx := -side_s * (y_ridge - ye) * 0.72 * pow(u_eps, -0.28) / maxf(hw, 0.05)
				var n := Vector3(-dydx, 1.0, 0.0).normalized()
				orow.append(Vector3(x, y, z))
				irow.append(Vector3(x, y, z) - n * 0.042)
				nrow.append(n)
			outer_grid.append(orow)
			inner_grid.append(irow)
			norm_grid.append(nrow)
		for iz in nz_s:
			for iu in nu:
				var n00: Vector3 = norm_grid[iz][iu]
				var n10: Vector3 = norm_grid[iz + 1][iu]
				var n11: Vector3 = norm_grid[iz + 1][iu + 1]
				var n01: Vector3 = norm_grid[iz][iu + 1]
				F._quad(g, "lz_hide", [outer_grid[iz][iu], outer_grid[iz + 1][iu], outer_grid[iz + 1][iu + 1], outer_grid[iz][iu + 1]], [n00, n10, n11, n01])
				F._quad(g, "lz_cane", [inner_grid[iz][iu], inner_grid[iz][iu + 1], inner_grid[iz + 1][iu + 1], inner_grid[iz + 1][iu]], [-n00, -n01, -n11, -n10])
	# Odd-count external bone arch-ribs clasping outside the hide and crossing past the ridge as pointed horns
	for ri in n_ribs:
		var rz := lerpf(z0 + 0.06, z1 - 0.06, float(ri) / float(maxi(n_ribs - 1, 1)))
		var rhw := float(hw_fn.call(rz)) + 0.045
		var rye := float(eave_fn.call(rz)) - 0.04
		var rtop := y_ridge + 0.045
		for s: float in [-1.0, 1.0]:
			var pts: Array = []
			var rads: Array = []
			var n_pt := 10
			for k in n_pt:
				var v := float(k) / float(n_pt - 1) * (1.0 + past)
				if v <= 1.0:
					var u := 1.0 - v
					pts.append(Vector3(s * rhw * u, rye + (rtop - rye) * (1.0 - pow(u, 0.72)), rz))
				else:
					var p_apex := Vector3(0.0, rtop, rz)
					var u_prev := 0.06
					var p_prev := Vector3(s * rhw * u_prev, rye + (rtop - rye) * (1.0 - pow(u_prev, 0.72)), rz)
					var tang := (p_apex - p_prev).normalized()
					pts.append(p_apex + tang * ((v - 1.0) * rhw * 1.15))
				rads.append(maxf(0.012, rib_r * (1.0 - 0.52 * (float(k) / float(n_pt - 1)))))
			F._tube(g, "lz_bone", pts, rads, 7, true)
		# Bronze leiwen collar & rope lashing at the crossing
		F._box(g, "lz_bronze_verd", Vector3(0.0, rtop + 0.02, rz), Vector3(rib_r * 2.5, rib_r * 2.2, rib_r * 2.2), Basis(Vector3.FORWARD, PI * 0.25))
	F._tube(g, "lz_bone_old", [Vector3(0.0, y_ridge + 0.045, z0 - 0.10), Vector3(0.0, y_ridge + 0.045, z1 + 0.10)], rib_r * 0.85, 7, true)
	for s_e: float in [-1.0, 1.0]:
		var epts: Array = []
		for iz in 9:
			var z := lerpf(z0 - 0.06, z1 + 0.06, float(iz) / 8.0)
			epts.append(Vector3(s_e * (float(hw_fn.call(z)) + 0.02), float(eave_fn.call(z)), z))
		F._tube(g, "lz_reed_dark", epts, rib_r * 0.72, 6, true)


## Pointed diamond/lance paddle or sweep in its pivot's frame: loom from `p_grip` through origin `(0,0,0)` to `p_tip`.
static func add_paddle(g: Dictionary, p_grip: Vector3, p_tip: Vector3, shaft_r: float = 0.024, blade_w: float = 0.17, blade_l: float = 0.58) -> void:
	var dir := (p_tip - p_grip).normalized()
	var throat := p_tip - dir * blade_l
	F._tube(g, "lz_bone_old", [p_grip + dir * 0.04, p_grip - dir * 0.10], shaft_r * 1.25, 7, true)
	F._tube(g, "lz_lacq_oxblood", [p_grip, Vector3.ZERO, throat], [shaft_r, shaft_r * 1.08, shaft_r * 0.82], 8, true)
	F._tube(g, "lz_bronze_cast", [-dir * 0.05, dir * 0.05], shaft_r * 1.45, 8, true)
	F._tube(g, "lz_bronze_verd", [throat - dir * 0.03, throat + dir * 0.03], shaft_r * 1.32, 8, true)
	# Sharp pointed leaf/lance blade (two tapered facets meeting at a pointed tip)
	var up_ref := Vector3.UP if absf(dir.dot(Vector3.UP)) < 0.92 else Vector3.RIGHT
	var bs := Basis.looking_at(dir, up_ref)
	F._box(g, "lz_lacq_black", throat + dir * (blade_l * 0.36), Vector3(0.022, blade_w, blade_l * 0.68), bs)
	F._box(g, "lz_bronze_verd", throat + dir * (blade_l * 0.80), Vector3(0.020, blade_w * 0.58, blade_l * 0.34), bs)


# ========================================================================================================== canoe hull lines
static func half_beam(z: float) -> float:
	var u := clampf(absf(z) / ZB, 0.0, 1.0)
	return BEAM * 0.5 * pow(maxf(1.0 - pow(u, 1.85), 0.0), 0.78)


static func sheer(z: float) -> float:
	var u := clampf(absf(z) / ZB, 0.0, 1.0)
	var fore_lift := 0.52 if z >= 0.0 else 0.44
	return 0.50 + fore_lift * pow(u, 2.25)


static func keel(z: float) -> float:
	var u := clampf(absf(z) / ZB, 0.0, 1.0)
	return -DRAFT + (DRAFT + 0.12) * pow(u, 2.6)


static func section(z: float, t: float, s: float) -> Vector3:
	var k := keel(z)
	var h := sheer(z)
	var x := half_beam(z) * pow(sin(t * PI * 0.5), 0.84)
	var y := k + (h - k) * (1.0 - cos(t * PI * 0.5))
	return Vector3(s * x, y, z)


static func outer_half_width(z: float, y: float) -> float:
	var k := keel(z)
	var h := sheer(z)
	var c := clampf(1.0 - (y - k) / maxf(h - k, 1e-4), 0.0, 1.0)
	var t := acos(c) * 2.0 / PI
	return half_beam(z) * pow(sin(t * PI * 0.5), 0.84)


static func deck_half_width(z: float, y: float) -> float:
	return maxf(outer_half_width(z, y) - TH, 0.0)


static func _z_at(i: int) -> float:
	return ZS + (ZB - ZS) * float(i) / float(NZ)


# ========================================================================================================== canoe geometry
static func _hull(g: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		var P: Array = []
		var N: Array = []
		for i in NZ + 1:
			var row: Array = []
			for t: float in TS:
				row.append(section(_z_at(i), t, s))
			P.append(row)
		for i in NZ + 1:
			var nrow: Array = []
			for j in TS.size():
				var dz: Vector3 = (P[mini(i + 1, NZ)][j] as Vector3) - (P[maxi(i - 1, 0)][j] as Vector3)
				var dt: Vector3 = (P[i][mini(j + 1, TS.size() - 1)] as Vector3) - (P[i][maxi(j - 1, 0)] as Vector3)
				var n := dz.cross(dt)
				if n.length() < 1e-8:
					n = Vector3(s, 0.0, 0.0)
				n = n.normalized()
				var tj: float = TS[j]
				if n.dot(Vector3(s * sin(tj * PI * 0.5), -cos(tj * PI * 0.5), 0.0)) < 0.0:
					n = -n
				nrow.append(n)
			N.append(nrow)
		for i in NZ:
			var zm := (_z_at(i) + _z_at(i + 1)) * 0.5
			for j in TS.size() - 1:
				var tm: float = (float(TS[j]) + float(TS[j + 1])) * 0.5
				var m := "lz_lacq_black" if tm < 0.58 else ("lz_reed" if tm < 0.84 else "lz_lacq_oxblood")
				F._quad(g, m, [P[i][j], P[i + 1][j], P[i + 1][j + 1], P[i][j + 1]], [N[i][j], N[i + 1][j], N[i + 1][j + 1], N[i][j + 1]])
				if j >= 4 and absf(zm) < FLOOR_Z1 + 0.15:
					var q: Array = []
					var qn: Array = []
					var folded := false
					for ij: Array in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]:
						var pin: Vector3 = (P[ij[0]][ij[1]] as Vector3) - (N[ij[0]][ij[1]] as Vector3) * TH
						if pin.x * s < 0.012:
							folded = true
						q.append(pin)
						qn.append(-(N[ij[0]][ij[1]] as Vector3))
					if not folded and ((q[1] as Vector3).z - (q[0] as Vector3).z) > 0.01 and ((q[2] as Vector3).z - (q[3] as Vector3).z) > 0.01:
						F._quad(g, "lz_cane_along", q, qn)
		# Gunwale cap & dark reed wale
		var top := TS.size() - 1
		var wale: Array = []
		for i in range(1, NZ - 1):
			var a: Vector3 = P[i][top]
			var b: Vector3 = P[i + 1][top]
			var ai: Vector3 = a - (N[i][top] as Vector3) * TH
			var bi: Vector3 = b - (N[i + 1][top] as Vector3) * TH
			if ai.x * s < 0.005 or bi.x * s < 0.005:
				continue
			F._quad(g, "lz_reed_dark", [a, b, bi, ai], [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
		for i in NZ + 1:
			wale.append((P[i][top] as Vector3) + (N[i][top] as Vector3) * 0.012 + Vector3(0.0, -0.02, 0.0))
		F._tube(g, "lz_reed_dark", wale, 0.022, 6, true)

	# 7 external curved bone ribs (odd count 7!) clasping the outside of the hull and jutting slightly above the sheer
	for rz: float in RIB_ZS:
		var rpts: Array = []
		var rrads: Array = []
		var yh := sheer(rz)
		var wo := outer_half_width(rz, yh) + 0.024
		rpts.append(Vector3(-wo - 0.035, yh + 0.075, rz))
		for k in 13:
			var u := -1.0 + 2.0 * float(k) / 12.0
			var s := -1.0 if u < 0.0 else 1.0
			var t := clampf(absf(u), 0.0, 1.0)
			var sp := section(rz, t, s)
			var out_n := Vector3(s * sin(t * PI * 0.5), -cos(t * PI * 0.5), 0.0).normalized()
			rpts.append(sp + out_n * 0.020)
		rpts.append(Vector3(wo + 0.035, yh + 0.075, rz))
		for k in rpts.size():
			var edge := absf(float(k) / float(rpts.size() - 1) - 0.5) * 2.0
			rrads.append(lerpf(0.026, 0.018, pow(edge, 2.0)))
		F._tube(g, "lz_bone", rpts, rrads, 6, true)
		for s: float in [-1.0, 1.0]:
			var gp := section(rz, 1.0, s)
			F._tube(g, "lz_rope", [gp + Vector3(0.0, -0.025, -0.03), gp + Vector3(0.0, -0.025, 0.03)], 0.030, 6, true)

	# Pointed curled horn stem (+Z) and sternpost (-Z), mirrored bronze leiwen panels and spiral eyes on the bows
	add_horn(g, "lz_horn", Vector3(0.0, sheer(ZB) - 0.08, ZB - 0.14), PI, 0.92, 0.068, 0.66, 0.18)
	add_horn(g, "lz_horn", Vector3(0.0, sheer(ZS) - 0.08, ZS + 0.14), 0.0, 0.78, 0.060, 0.58, 0.16)
	for s: float in [-1.0, 1.0]:
		var ez := 2.38
		var ey := 0.58
		var ex := s * (outer_half_width(ez, ey) + 0.012)
		var slope_yaw := -s * atan2(outer_half_width(ez - 0.2, ey) - outer_half_width(ez + 0.2, ey), 0.4)
		var bs := Basis(Vector3.UP, s * PI * 0.5 + slope_yaw)
		add_spiral_eye(g, Vector3(ex, ey, ez), bs * Vector3(0, 0, 1), 0.095, s < 0.0)
		var lz_z := 1.72
		var lz_y := 0.48
		var lz_x := s * (outer_half_width(lz_z, lz_y) + 0.010)
		var bs2 := Basis(Vector3.UP, s * PI * 0.5)
		add_leiwen_panel(g, Vector3(lz_x, lz_y, lz_z), bs2, 0.46, 0.16, 3, s < 0.0, "lz_lacq_black")


static func _decks(g: Dictionary) -> void:
	var nseg := 28
	for k in nseg:
		var z0 := FLOOR_Z0 + (FLOOR_Z1 - FLOOR_Z0) * float(k) / float(nseg)
		var z1 := FLOOR_Z0 + (FLOOR_Z1 - FLOOR_Z0) * float(k + 1) / float(nseg)
		var w0 := deck_half_width(z0, DECK_Y)
		var w1 := deck_half_width(z1, DECK_Y)
		F._quad(g, "lz_cane", [Vector3(-w0, DECK_Y, z0), Vector3(w0, DECK_Y, z0), Vector3(w1, DECK_Y, z1), Vector3(-w1, DECK_Y, z1)],
			[Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
	# Fore & aft stem decking + bulkheads
	for end_s: float in [-1.0, 1.0]:
		var z_in := FLOOR_Z1 if end_s > 0.0 else FLOOR_Z0
		var z_tip := (ZB - 0.12) if end_s > 0.0 else (ZS + 0.12)
		var nf := 6
		for k in nf:
			var za := lerpf(z_in, z_tip, float(k) / float(nf))
			var zb := lerpf(z_in, z_tip, float(k + 1) / float(nf))
			if za > zb:
				var tmp := za; za = zb; zb = tmp
			var ya := sheer(za) - 0.045
			var yb := sheer(zb) - 0.045
			var wa := deck_half_width(za, ya)
			var wb := deck_half_width(zb, yb)
			var nn := Vector3(0.0, yb - ya, zb - za).cross(Vector3.RIGHT).normalized()
			if nn.y < 0.0:
				nn = -nn
			F._quad(g, "lz_lacq_oxblood", [Vector3(-wa, ya, za), Vector3(wa, ya, za), Vector3(wb, yb, zb), Vector3(-wb, yb, zb)], [nn, nn, nn, nn])
		var yf := sheer(z_in) - 0.045
		var wf := deck_half_width(z_in, yf)
		var wd := deck_half_width(z_in, DECK_Y)
		F._face(g, "lz_lacq_black", [Vector3(-wd, DECK_Y, z_in), Vector3(wd, DECK_Y, z_in), Vector3(wf, yf, z_in), Vector3(-wf, yf, z_in)],
			Vector3(0.0, 0.3, z_in + end_s * 0.8))

	# 3 bone-and-cane thwarts (odd count 3)
	for th: Array in THWARTS:
		var z: float = th[0]
		var yt := DECK_Y + (SEAT_Y if bool(th[2]) else 0.34)
		var w := deck_half_width(z, yt)
		F._box(g, "lz_bone_old", Vector3(0.0, yt - 0.022, z), Vector3(2.0 * w, 0.044, THWART_D))
		if bool(th[2]):
			F._box(g, "lz_mat", Vector3(0.0, yt + 0.006, z), Vector3(minf(0.42, 1.5 * w), 0.012, THWART_D - 0.03))
		for s: float in [-1.0, 1.0]:
			F._box(g, "lz_lacq_oxblood", Vector3(s * maxf(w - 0.04, 0.06), yt - 0.10, z), Vector3(0.05, 0.16, 0.14))

	# Bronze-and-bone thole forks for the 3 paddles (port fore, starboard aft-mid, starboard quarter steering pin)
	for pin_p: Vector3 in [paddle_fore_pin(), paddle_aft_pin(), steer_pin()]:
		var s := signf(pin_p.x)
		F._box(g, "lz_bone", pin_p + Vector3(-s * 0.02, -0.06, 0.0), Vector3(0.07, 0.10, 0.11))
		for dz: float in [-0.032, 0.032]:
			F._tube(g, "lz_bronze_cast", [pin_p + Vector3(0.0, -0.02, dz), pin_p + Vector3(0.0, 0.09, dz)], 0.012, 6, true)


static func _gear(g: Dictionary) -> void:
	# Racked barbed Shang-bronze harpoon inboard along the port side (strictly inside planking, above floor)
	F._tube(g, "lz_lacq_oxblood", [Vector3(-0.34, DECK_Y + 0.18, -0.85), Vector3(-0.30, DECK_Y + 0.22, 0.92)], 0.014, 6, true)
	F._tube(g, "lz_bronze_verd", [Vector3(-0.30, DECK_Y + 0.22, 0.92), Vector3(-0.29, DECK_Y + 0.23, 1.12)], [0.018, 0.008], 6, true)
	for rz: float in [-0.55, 0.55]:
		F._box(g, "lz_bone_old", Vector3(-0.33, DECK_Y + 0.10, rz), Vector3(0.05, 0.18, 0.04))
	# Woven split-cane tally basket & coiled whorl clay ration jar stowed forward of the aft-most brace
	var jc := Vector3(0.18, DECK_Y, -1.78)
	F._tube(g, "lz_clay", [jc, jc + Vector3(0, 0.07, 0), jc + Vector3(0, 0.18, 0), jc + Vector3(0, 0.27, 0), jc + Vector3(0, 0.31, 0)],
		[0.06, 0.10, 0.11, 0.07, 0.05], 12, true)
	F._tube(g, "lz_hide_pale", [jc + Vector3(0, 0.29, 0), jc + Vector3(0, 0.33, 0)], [0.055, 0.028], 10, true)
	# Iridescent chitin round buckler stowed against forward thwart knee
	F._tube(g, "lz_chitin", [Vector3(0.20, DECK_Y + 0.21, 0.98), Vector3(0.20, DECK_Y + 0.21, 1.01)], 0.17, 12, true)
	F._ball(g, "lz_bronze_cast", Vector3(0.20, DECK_Y + 0.21, 0.97), 0.038, 8, 4)


static func paddle_fore_pin() -> Vector3:
	var z := 0.88
	var y := sheer(z)
	return Vector3(-(outer_half_width(z, y) + 0.01), y + 0.03, z)


static func paddle_aft_pin() -> Vector3:
	var z := -0.88
	var y := sheer(z)
	return Vector3(outer_half_width(z, y) + 0.01, y + 0.03, z)


static func steer_pin() -> Vector3:
	var z := -2.35
	var y := sheer(z)
	return Vector3(outer_half_width(z, y) + 0.02, y + 0.03, z)


static func bench_seats() -> Array:
	var out: Array = []
	var i := 0
	for th: Array in THWARTS:
		if not bool(th[2]):
			continue
		var z: float = th[0]
		var f: float = th[1]
		var yaw := 0.0 if f > 0.0 else PI
		out.append({"seat": Vector3(0.0, DECK_Y + SEAT_Y, z), "yaw": snappedf(yaw, 0.0001), "clip": F.SIT_CLIPS[i % 2]})
		i += 1
	return out


static func gather(part: String) -> Dictionary:
	register_mats()
	var g := {}
	match part:
		"hull":
			_hull(g)
			_decks(g)
		"gear":
			_gear(g)
		"paddle_port":
			add_paddle(g, Vector3(0.28, 0.30, 0.32), Vector3(-0.34, -0.78, -0.45), 0.021, 0.15, 0.54)
		"paddle_starboard":
			add_paddle(g, Vector3(-0.28, 0.30, 0.32), Vector3(0.34, -0.78, -0.45), 0.021, 0.15, 0.54)
		"steering_sweep":
			add_paddle(g, Vector3(-0.22, 0.32, 0.72), Vector3(0.18, -0.92, -1.18), 0.024, 0.18, 0.68)
	return g


const PARTS := ["hull", "gear", "paddle_port", "paddle_starboard", "steering_sweep"]


static func inverted() -> int:
	var bad := 0
	for p: String in PARTS:
		bad += F.inverted_in(gather(p))
	return bad


static func _mi(parent: Node3D, nm: String, part: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = F.mesh_of(gather(part))
	parent.add_child(mi)
	return mi


static func _pivot(parent: Node3D, nm: String, pos: Vector3, part: String) -> Node3D:
	var pv := Node3D.new()
	pv.name = nm
	pv.position = pos
	parent.add_child(pv)
	_mi(pv, part.capitalize().replace(" ", ""), part)
	return pv


static func deck_shapes() -> Array:
	var out: Array = []
	var add := func(c: Vector3, sz: Vector3) -> void:
		var b := BoxShape3D.new()
		b.size = sz
		out.append({"shape": b, "transform": Transform3D(Basis.IDENTITY, c)})
	var step := 0.42
	var z := FLOOR_Z0
	while z < FLOOR_Z1 - 1e-4:
		var z1 := minf(z + step, FLOOR_Z1)
		var zc := (z + z1) * 0.5
		var yr := DECK_Y + 0.36
		var w := maxf(0.28, minf(deck_half_width(z, yr), deck_half_width(z1, yr)))
		add.call(Vector3(0.0, DECK_Y - 0.10, zc), Vector3(2.0 * w, 0.20, z1 - z))
		for s: float in [-1.0, 1.0]:
			add.call(Vector3(s * (w + 0.05), DECK_Y + RAIL_H * 0.5, zc), Vector3(0.10, RAIL_H, z1 - z))
		z = z1
	var ws := maxf(0.28, deck_half_width(FLOOR_Z0, DECK_Y + 0.36))
	add.call(Vector3(0.0, DECK_Y + RAIL_H * 0.5, FLOOR_Z0 - 0.05), Vector3(2.0 * ws + 0.20, RAIL_H, 0.10))
	var wf := maxf(0.28, deck_half_width(FLOOR_Z1, DECK_Y + 0.36))
	add.call(Vector3(0.0, DECK_Y + RAIL_H * 0.5, FLOOR_Z1 + 0.05), Vector3(2.0 * wf + 0.20, RAIL_H, 0.10))
	for th: Array in THWARTS:
		var tz: float = th[0]
		var th_h := SEAT_Y if bool(th[2]) else 0.34
		var wb := maxf(0.24, deck_half_width(tz, DECK_Y + th_h))
		add.call(Vector3(0.0, DECK_Y + th_h * 0.5, tz), Vector3(2.0 * wb, th_h, THWART_D))
	return out


static func build(_variant: String = "") -> Dictionary:
	var root := Node3D.new()
	root.name = "LzCanoe"
	_mi(root, "Hull", "hull")
	_mi(root, "Gear", "gear")
	_pivot(root, "Pivot_Paddle_F", paddle_fore_pin(), "paddle_port")
	_pivot(root, "Pivot_Paddle_R", paddle_aft_pin(), "paddle_starboard")
	_pivot(root, "Pivot_SteeringSweep", steer_pin(), "steering_sweep")
	return {"proto": root, "shapes": deck_shapes()}


static func extent() -> Dictionary:
	var e: Dictionary = build()
	var root: Node3D = e["proto"]
	var lo := Vector3(INF, INF, INF)
	var hi := -lo
	var hlo := lo
	var hhi := hi
	for mi_v: Node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := mi_v as MeshInstance3D
		var xf := Transform3D.IDENTITY
		var cur: Node = mi
		while cur != null and cur != root:
			xf = (cur as Node3D).transform * xf
			cur = cur.get_parent()
		var ab := xf * mi.mesh.get_aabb()
		lo = lo.min(ab.position)
		hi = hi.max(ab.end)
		if mi.name == "Hull":
			hlo = ab.position
			hhi = ab.end
	root.free()
	return {"lo": lo, "hi": hi, "hull_lo": hlo, "hull_hi": hhi}
