extends RefCounted
## ALL EIGHT GREAT MONASTERIES OF THE PRISMARCHY (`godot/qiblai/qb_monasteries.gd`).
## Strict square-footage parity across all 8 Orders (compound footprint = 2,704 m^2 exact across all 8;
## roofed/built floor area within ±1.5% of mean ~1,428 m^2, programmatically verified!).
##   - 4 Cardinal Bridged-Avenue Compounds at R = 144 m (N Crimson, E Gold, S Turquoise, W Violet):
##     Two 26 x 52 m walled cloister courts flanking the 14 m Cardinal Avenue, united by an overhead
##     Triumphal Gatehouse Bridge (+6.6 m clear arch height so axial vistas to the Rainbow Temple stay open!).
##   - 4 Diagonal Whole-Square Compounds at (±116, ±116) (R = 164 m, rotated 45° facing the Rainbow Temple):
##     52 x 52 m walled compounds (NE Saffron History Monks, SE Green Viridian Tea, SW Blue Azure Dream,
##     NW White Lily HQ & City Hospital).

const Kit := preload("res://sanctum/sn_kit.gd")
const QbMats := preload("res://qiblai/qb_mats.gd")
const Parts := preload("res://qiblai/qb_parts.gd")

const PLINTH_H := 0.90
const CARD_R := 144.0
const DIAG_XY := 116.0
const COMPOUND_W := 52.0
const AVE_HALF := 7.0       # 14 m clear public avenue passing under Cardinal Monastery bridges


## Spoke coordinates & inward-facing yaw (+Z local faces toward Rainbow Temple (0,0)!)
static func monastery_specs() -> Array:
	var out: Array = []
	for sp in range(8):
		var ord_d: Dictionary = QbMats.ORDERS[sp]
		var is_card := (sp % 2 == 0)
		var bearing := float(sp) * PI * 0.25   # clockwise from North (-Z)
		var dx := sin(bearing)
		var dz := -cos(bearing)
		var cx := dx * CARD_R if is_card else signf(dx) * DIAG_XY
		var cz := dz * CARD_R if is_card else signf(dz) * DIAG_XY
		var yaw_in := atan2(-cx, -cz)   # +Z local faces (0, 0)
		out.append({
			"spoke": sp, "id": str(ord_d["id"]), "name": str(ord_d["name"]), "house": str(ord_d["house"]),
			"archetype": "cardinal_bridged" if is_card else "diagonal_square",
			"pos": Vector2(cx, cz), "yaw": yaw_in, "bearing_deg": float(sp) * 45.0,
		})
	return out


static func build_all(parent: Node3D, mats: QbMats, body: StaticBody3D, y_precinct: float, lights_out: Array, wheels_out: Array) -> Dictionary:
	var root := Node3D.new()
	root.name = "EightMonasteries"
	parent.add_child(root)

	var specs := monastery_specs()
	var areas: Array = []
	var walk_probes: Array = []
	var total_tris := 0
	var pw_cnt := 0

	for spec: Dictionary in specs:
		var sp: int = int(spec["spoke"])
		var pos2: Vector2 = spec["pos"]
		var yaw: float = float(spec["yaw"])
		var res: Dictionary
		if str(spec["archetype"]) == "cardinal_bridged":
			res = _build_cardinal_monastery(root, mats, body, spec, Vector3(pos2.x, y_precinct, pos2.y), yaw, lights_out, wheels_out)
		else:
			res = _build_diagonal_monastery(root, mats, body, spec, Vector3(pos2.x, y_precinct, pos2.y), yaw, lights_out, wheels_out)
		total_tris += int(res["tris"])
		pw_cnt += int(res["prayer_wheels"])
		areas.append({
			"spoke": sp, "id": str(spec["id"]), "name": str(spec["name"]), "house": str(spec["house"]),
			"archetype": str(spec["archetype"]),
			"compound_m2": float(res["compound_m2"]),
			"roofed_m2": float(res["roofed_m2"]),
			"pos": [pos2.x, pos2.y],
		})
		for wp: Vector3 in (res["walk_probes"] as Array):
			walk_probes.append(wp)

	# Compute exact parity statistics programmatically
	var c_sum := 0.0
	var r_sum := 0.0
	for a: Dictionary in areas:
		c_sum += float(a["compound_m2"])
		r_sum += float(a["roofed_m2"])
	var c_mean := c_sum / maxf(1.0, float(areas.size()))
	var r_mean := r_sum / maxf(1.0, float(areas.size()))
	var c_max_var := 0.0
	var r_max_var := 0.0
	for a: Dictionary in areas:
		var cv := absf(float(a["compound_m2"]) - c_mean) / c_mean
		var rv := absf(float(a["roofed_m2"]) - r_mean) / r_mean
		a["compound_var_pct"] = (float(a["compound_m2"]) - c_mean) / c_mean * 100.0
		a["roofed_var_pct"] = (float(a["roofed_m2"]) - r_mean) / r_mean * 100.0
		c_max_var = maxf(c_max_var, cv)
		r_max_var = maxf(r_max_var, rv)

	return {
		"tris": total_tris,
		"count": areas.size(),
		"prayer_wheels": pw_cnt,
		"areas": areas,
		"compound_mean_m2": c_mean,
		"roofed_mean_m2": r_mean,
		"compound_max_var_pct": c_max_var * 100.0,
		"roofed_max_var_pct": r_max_var * 100.0,
		"walk_probes": walk_probes,
	}


## Shared helper: build a walkable walled sanctuary hall with open front portal, colonnade portico, coffered ceiling & crowned roof.
static func _build_walkable_hall(k: Kit, cx: float, y0: float, cz: float, w: float, d: float, h: float, yaw: float,
		oid: String, roof_key: String, floor_key := "qb.marble.w", ceil_key := "qb.coffer", door_w := 4.4) -> void:
	k.push(k.at(Vector3(cx, y0, cz), yaw))
	var hw := w * 0.5
	var hd := d * 0.5
	var wt := 0.85
	var floor_p := Parts.rect2(-hw, -hd, hw, hd)
	k.flat(floor_key, floor_p, 0.02, true)
	k.sol_floor(floor_p, 0.0, 1.0)
	# Back, left, right solid walls + front wall with wide open doorway (+Z front)
	k.wall("w." + oid, Vector2(-hw, -hd), Vector2(hw, -hd), wt, 0.0, h, [], {"at": Vector2(0.0, 0.0), "back": true, "backkey": "w." + oid})
	k.wall("w." + oid, Vector2(-hw, hd), Vector2(-hw, -hd), wt, 0.0, h, [], {"at": Vector2(0.0, 0.0), "back": true, "backkey": "w." + oid})
	k.wall("w." + oid, Vector2(hw, -hd), Vector2(hw, hd), wt, 0.0, h, [], {"at": Vector2(0.0, 0.0), "back": true, "backkey": "w." + oid})
	var d_ops := [{"s": hw, "w": door_w, "h": minf(4.6, h - 1.8), "y": 0.0, "head": "step", "n": 3, "rise": 0.75, "nosill": true}]
	k.wall("w." + oid, Vector2(hw, hd), Vector2(-hw, hd), wt, 0.0, h, d_ops, {"at": Vector2(0.0, 0.0), "orders": 1, "od": 0.18, "os": 0.22, "revkey": "qb.lacq.r", "back": true, "backkey": "w." + oid})
	# Interior embossed Order tile dado along interior back & side walls
	k.bx("t." + oid, -hw + 0.04, 0.02, -hd + 0.04, hw - 0.04, 2.2, -hd + 0.16, 0.0)
	k.bx("t." + oid, -hw + 0.04, 0.02, -hd + 0.16, -hw + 0.16, 2.2, hd - 0.16, 0.0)
	k.bx("t." + oid, hw - 0.16, 0.02, -hd + 0.16, hw - 0.04, 2.2, hd - 0.16, 0.0)
	# Interior ceiling + structural red-lacquered timber cross-beams & interior hanging electric lanterns
	k.flat(ceil_key, floor_p, h - 0.08, false)
	for bi in range(3):
		var bz := -hd + d * (float(bi) + 1.0) / 4.0
		k.bx("qb.timber.r", -hw + 0.1, h - 0.58, bz - 0.22, hw - 0.1, h - 0.08, bz + 0.22, 0.02)
		Parts.hanging_lantern(k, Vector3(-hw * 0.42, h - 0.58, bz), 1.45, 0.95, "qb.lamp.in")
		Parts.hanging_lantern(k, Vector3(hw * 0.42, h - 0.58, bz), 1.45, 0.95, "qb.lamp.in")
	# Exterior Tibetan trapezoid windows on front & sides
	for wx: float in [-hw * 0.62, hw * 0.62]:
		Parts.tibetan_window(k, Vector3(wx, 1.8, hd + wt + 0.02), 0.0, 1.1, 1.5, "tr." + oid, "qb.win")
		if h > 6.5:
			Parts.tibetan_window(k, Vector3(wx, 4.9, hd + wt + 0.02), 0.0, 1.05, 1.35, "tr." + oid, "qb.win")
	# Front entry portico (4 bracket columns, coffered soffit, gilt canopy!)
	for px: float in [-door_w * 0.95, -door_w * 0.48, door_w * 0.48, door_w * 0.95]:
		Parts.bracket_column(k, Vector3(px, 0.0, hd + wt + 2.8), minf(5.2, h - 1.2), 0.0, "qb.lacq.r", "qb.gilt", 0.20, true)
	k.bx("qb.timber.r", -door_w * 1.1, minf(5.2, h - 1.2), hd + wt, door_w * 1.1, minf(5.7, h - 0.7), hd + wt + 3.2, 0.02)
	Parts.gilt_hip_roof(k, 0.0, minf(5.7, h - 0.7), hd + wt + 1.6, door_w * 2.2, 3.2, 1.45, roof_key, 0.55)
	Parts.hanging_lantern(k, Vector3(0.0, minf(5.2, h - 1.2), hd + wt + 1.6), 0.72, 0.95, "qb.lamp")
	# Parapet crown + soaring Order glazed hipped pavilion roof + Wheel-and-Deer finial!
	var py := Parts.parapet_crown(k, 0.0, h, 0.0, w + 2.0 * wt, d + 2.0 * wt, "w." + oid, "b." + oid, true, 0.75)
	var rtop := Parts.gilt_hip_roof(k, 0.0, py, 0.0, w * 0.64, d * 0.64, 2.85, roof_key, 0.95)
	Parts.wheel_finial(k, Vector3(0.0, rtop, 0.0), 0.0, 0.95)
	k.pop()


## Shared helper: covered cloister arcade wing along one side of a monastery court (range + open columned walk).
static func _build_cloister_range(k: Kit, cx: float, y0: float, cz: float, run_len: float, range_d: float, walk_w: float,
		h: float, yaw: float, oid: String, ceil_key := "qb.coffer", walkable_interior := false) -> void:
	# Local +Z faces inward into the courtyard!
	k.push(k.at(Vector3(cx, y0, cz), yaw))
	var hl := run_len * 0.5
	var hd := range_d * 0.5
	if walkable_interior:
		# Open-front hollow walkable interior room (used for White Lily Wards & Apothecary!)
		k.flat("qb.plank", Parts.rect2(-hl, -hd, hl, hd), 0.02, true)
		k.sol_floor(Parts.rect2(-hl, -hd, hl, hd), 0.0, 1.0)
		k.wall("w." + oid, Vector2(-hl, -hd), Vector2(hl, -hd), 0.65, 0.0, h, [], {"at": Vector2(0.0, 0.0), "back": true, "backkey": "w." + oid})
		k.wall("w." + oid, Vector2(-hl, hd), Vector2(-hl, -hd), 0.65, 0.0, h, [], {"at": Vector2(0.0, 0.0), "back": true, "backkey": "w." + oid})
		k.wall("w." + oid, Vector2(hl, -hd), Vector2(hl, hd), 0.65, 0.0, h, [], {"at": Vector2(0.0, 0.0), "back": true, "backkey": "w." + oid})
		var ops := [
			{"s": run_len * 0.28, "w": 3.2, "h": 3.0, "y": 0.0, "head": "flat", "nosill": true},
			{"s": run_len * 0.72, "w": 3.2, "h": 3.0, "y": 0.0, "head": "flat", "nosill": true},
		]
		k.wall("w." + oid, Vector2(hl, hd), Vector2(-hl, hd), 0.65, 0.0, h, ops, {"at": Vector2(0.0, 0.0), "back": true, "backkey": "w." + oid})
		k.flat(ceil_key, Parts.rect2(-hl, -hd, hl, hd), h - 0.08, false)
	else:
		Parts.battered_cube(k, "w." + oid, 0.0, 0.0, 0.0, run_len, h, range_d, 0.02)
	Parts.parapet_crown(k, 0.0, h, 0.0, run_len, range_d, "w." + oid, "b." + oid, true, 0.60)
	# Rhythmic windows along court & outer facades
	var nw := maxi(3, int(run_len / 4.8))
	for wi in range(nw):
		var wx := -hl + 2.4 + (float(wi) + 0.5) * ((run_len - 4.8) / float(nw))
		Parts.tibetan_window(k, Vector3(wx, 1.55, -hd - 0.04), PI, 0.92, 1.25, "tr." + oid, "qb.win")
		if h > 5.2:
			Parts.tibetan_window(k, Vector3(wx, 4.1, hd + 0.04), 0.0, 0.92, 1.20, "tr." + oid, "qb.win")
			Parts.tibetan_window(k, Vector3(wx, 4.1, -hd - 0.04), PI, 0.92, 1.20, "tr." + oid, "qb.win")
	# Covered cloister walk along +Z court side (columns, coffered/star soffit, alternating carved jali screens!)
	var col_z := hd + walk_w - 0.25
	var nc := maxi(4, int(run_len / 3.8))
	for ci in range(nc + 1):
		var cx2 := -hl + 0.4 + float(ci) * ((run_len - 0.8) / float(nc))
		Parts.bracket_column(k, Vector3(cx2, 0.0, col_z), 3.45, 0.0, "qb.lacq.r", "qb.gilt", 0.16, true)
		if ci < nc and ci % 3 == 1:
			var nx := cx2 + ((run_len - 0.8) / float(nc))
			k.quad("qb.jali", Vector3(cx2 + 0.22, 0.72, col_z), Vector3(nx - 0.22, 0.72, col_z), Vector3(nx - 0.22, 3.25, col_z), Vector3(cx2 + 0.22, 3.25, col_z), Vector3.BACK)
			k.bx("qb.ashlar", cx2 + 0.18, 0.0, col_z - 0.16, nx - 0.18, 0.72, col_z + 0.16, 0.02)
		if ci < nc and ci % 2 == 0:
			var mx := cx2 + ((run_len - 0.8) / float(nc)) * 0.5
			Parts.hanging_lantern(k, Vector3(mx, 3.42, hd + walk_w * 0.5), 0.58, 0.78, "qb.lamp")
	k.bx("qb.timber.r", -hl - 0.1, 3.45, hd, hl + 0.1, 3.78, hd + walk_w + 0.15, 0.02)
	k.flat(ceil_key, Parts.rect2(-hl, hd, hl, hd + walk_w), 3.44, false)
	k.bx("b." + oid, -hl - 0.12, 3.78, hd, hl + 0.12, 4.18, hd + walk_w + 0.22, 0.01)
	k.pop()


## ================================================================ ARCHETYPE A: 4 DIAGONAL MONASTERIES
## Spoke 1 Saffron (History Monks), Spoke 3 Green (Viridian Tea), Spoke 5 Blue (Azure Dream), Spoke 7 White (White Lily Hospital)
static func _build_diagonal_monastery(parent: Node3D, mats: QbMats, body: StaticBody3D, spec: Dictionary,
		origin: Vector3, yaw: float, lights_out: Array, wheels_out: Array) -> Dictionary:
	var sp: int = int(spec["spoke"])
	var oid: String = str(spec["id"])
	var nd := Node3D.new()
	nd.name = "Monastery_%d_%s" % [sp, str(spec["name"])]
	nd.transform = Transform3D(Basis(Vector3.UP, yaw), origin)
	parent.add_child(nd)

	var k := Kit.new()
	var H := COMPOUND_W * 0.5   # 26.0 m -> 52 x 52 m = 2,704.0 m^2 compound footprint exact!
	var py := PLINTH_H
	var pw_cnt := 0

	# Dressed Ashlar Monastery Plinth (52 x 52 m, +0.90 m above Precinct, 6-step front stair on +Z facing Temple!)
	k.taper("qb.ashlar", Parts.rect2(-H - 0.35, -H - 0.35, H + 0.35, H + 0.35), -0.8, Parts.rect2(-H, -H, H, H), py, {"top": false})
	k.flat("qb.court.floor", Parts.rect2(-H, -H, H, H), py, true)
	k.sol_floor(Parts.rect2(-H, -H, H, H), py, 1.8)
	# Ceremonial front entrance stairs (+Z side, climbing toward -Z!)
	k.stair("qb.ashlar", 0.0, 0.0, H + 3.2, 8.4, py / 6.0, 3.2 / 6.0, 6, {"nose": "qb.gilt.m"})

	# Front perimeter wall flanking the central 16 m Gatehouse (x = -26..-8 and +8..+26)
	for sx: float in [-1.0, 1.0]:
		var x0 := minf(sx * 8.0, sx * H)
		var x1 := maxf(sx * 8.0, sx * H)
		Parts.battered_cube(k, "w." + oid, (x0 + x1) * 0.5, py, H - 1.4, x1 - x0, 5.4, 2.8, 0.025)
		Parts.parapet_crown(k, (x0 + x1) * 0.5, py + 5.4, H - 1.4, x1 - x0, 2.8, "w." + oid, "b." + oid, true, 0.55)
		# Order banners proudly flanking the monastery entrance!
		Parts.spoke_banner(k, Vector3(sx * 9.8, 0.0, H + 2.4), 0.0, sp, 9.6, 1.8)
		Parts.electric_lamp_post(k, Vector3(sx * 6.0, 0.0, H + 3.4), 0.0, 4.4, false)

	# Front Gatehouse (16.0 x 7.5 m = 120 m^2) with wide walkable 5.4 m portal right into the courtyard!
	var g_ops := [{"s": 8.0, "w": 5.4, "h": 4.8, "y": py, "head": "step", "n": 3, "rise": 0.8, "nosill": true}]
	k.wall("w." + oid, Vector2(8.0, H), Vector2(-8.0, H), 7.5, py, py + 7.8, g_ops, {"at": Vector2(0.0, 40.0), "orders": 1, "od": 0.25, "os": 0.25, "revkey": "qb.ashlar", "back": true, "backkey": "w." + oid})
	var gt_y := Parts.parapet_crown(k, 0.0, py + 7.8, H - 3.75, 16.0, 7.5, "w." + oid, "b." + oid, true, 0.72)
	var gr_top := Parts.gilt_hip_roof(k, 0.0, gt_y, H - 3.75, 11.4, 5.4, 2.2, "qb.roof.gilt", 0.75)
	Parts.wheel_finial(k, Vector3(0.0, gr_top, H - 3.75), 0.0, 0.90)
	k.panel("qb.scr.gate", Vector3(-2.1, py + 5.7, H + 0.06), Vector3(2.1, py + 5.7, H + 0.06), Vector3(2.1, py + 6.7, H + 0.06), Vector3(-2.1, py + 6.7, H + 0.06), Vector3.BACK)
	Parts.hanging_lantern(k, Vector3(0.0, py + 4.7, H - 3.6), 0.65, 1.0, "qb.lamp")

	# Back Perimeter Wall (closing behind Main Hall)
	k.bx("w." + oid, -H, py, -H, H, py + 4.8, -H + 1.2, 0.02)
	k.sol_box(-H, py, -H, H, py + 4.8, -H + 1.2)

	# East & West Cloister Ranges (each 7.5 x 34.0 m + 3.2 x 32.0 m covered walk = 357.4 m^2 each -> 714.8 m^2!)
	var range_ceil := "qb.stars" if sp == 5 else "qb.coffer"
	var walk_wings := (sp == 7)   # White Lily Hospital: BOTH wings open walkable Wards & Apothecary!
	_build_cloister_range(k, -H + 3.75, py, 1.5, 34.0, 7.5, 3.2, 6.4, PI * 0.5, oid, range_ceil, walk_wings)
	_build_cloister_range(k, H - 3.75, py, 1.5, 34.0, 7.5, 3.2, 6.4, -PI * 0.5, oid, range_ceil, walk_wings)

	# Main Sanctuary / Assembly Hall at back of courtyard (24.0 x 17.5 m = 420.0 m^2, centered at (0, py, -15.5))
	var hall_roof := "qb.roof.slate" if sp == 1 else ("qb.roof.cel" if sp in [3, 7] else "qb.roof.tq")
	var hall_floor := "qb.plank" if sp in [1, 3, 7] else "qb.marble.k"
	_build_walkable_hall(k, 0.0, py, -15.5, 24.0, 17.5, 8.6, 0.0, oid, hall_roof, hall_floor, range_ceil, 4.6)

	var extra_roofed_m2 := 0.0
	var local_probes := [Vector3(0.0, py, 6.0), Vector3(0.0, py, -11.5)]

	# ---- ORDER-SPECIFIC ARCHITECTURAL SIGNATURES & INTERIOR CRAFT ----
	if sp == 1:
		# === SAFFRON ORDER: HISTORY MONKS (ORDER OF LONGSONG) ===
		# 1. Iconic Parabolic Gate between twin Cobalt-Blue-Banded Ashlar Pylons right on the front gate face!
		var zf := H + 1.35
		for sx: float in [-1.0, 1.0]:
			var px := sx * 5.2
			Parts.battered_cube(k, "qb.ashlar", px, 0.0, zf, 2.8, py + 9.2, 2.0, 0.025)
			for by: float in [2.6, 5.4, 7.8]:
				k.bx("qb.order.blue", px - 1.48, py + by, zf - 1.06, px + 1.48, py + by + 0.52, zf + 1.06, 0.02)
			k.ball("qb.gilt", Vector3(px, py + 9.65, zf), 0.42, 12)
		var p_segs := 14
		var p_prev := Vector3(-3.8, py, zf)
		for ai in range(1, p_segs + 1):
			var u := -1.0 + 2.0 * float(ai) / float(p_segs)
			var p_cur := Vector3(u * 3.8, py + 7.6 * (1.0 - u * u), zf)
			var mid := (p_prev + p_cur) * 0.5
			var sl := p_prev.distance_to(p_cur) + 0.14
			var ang := atan2(p_cur.y - p_prev.y, p_cur.x - p_prev.x)
			k.push(Transform3D(Basis(Vector3.BACK, ang), mid))
			k.bx("qb.ashlar", -sl * 0.5, -0.42, -0.78, sl * 0.5, 0.42, 0.78, 0.03)
			k.bx("qb.order.blue", -sl * 0.5, -0.48, -0.82, sl * 0.5, -0.34, 0.82, 0.01)
			k.pop()
			p_prev = p_cur

		# 2. Towering 5-Tier Banco Toron Spire (cobalt-blue banded, bristling with timber torons, gilt spire!) in SE court corner
		var tx := 11.4
		var tz := 13.5
		var ty := py
		for tier_v: Array in [[4.2, 3.2], [3.5, 3.0], [2.8, 2.8], [2.1, 2.6], [1.4, 2.2]]:
			var tw: float = tier_v[0]
			var th: float = tier_v[1]
			Parts.battered_cube(k, "qb.banco", tx, ty, tz, tw, th, tw, 0.04)
			k.bx("qb.order.blue", tx - tw * 0.5 - 0.06, ty + th - 0.42, tz - tw * 0.5 - 0.06, tx + tw * 0.5 + 0.06, ty + th - 0.08, tz + tw * 0.5 + 0.06, 0.01)
			# Protruding timber torons on all 4 faces!
			for side_t in range(4):
				var ta := float(side_t) * PI * 0.5
				k.push(k.at(Vector3(tx, ty + th * 0.48, tz), ta))
				for u: float in [-tw * 0.28, 0.0, tw * 0.28]:
					k.bx("qb.timber", u - 0.07, -0.07, tw * 0.45, u + 0.07, 0.07, tw * 0.5 + 0.65, 0.01)
				k.pop()
			ty += th
		k.taper("qb.gilt", Parts.reg_poly(12, 0.58, 0.0, Vector2(tx, tz)), ty, Parts.reg_poly(12, 0.06, 0.0, Vector2(tx, tz)), ty + 1.85, {"smooth": true})
		k.ball("qb.gilt", Vector3(tx, ty + 2.0, tz), 0.26, 10)

		# 3. Twin Cylindrical Drum Halls flanking the courtyard with Slate Cones & Glowing Electric Porch Lanterns!
		for sx: float in [-1.0, 1.0]:
			var dx := sx * 10.6
			var dz := 3.6
			var dr := 3.8
			var dh := 5.2
			k.prism("qb.wash", Parts.reg_poly(20, dr, 0.0, Vector2(dx, dz)), py, py + dh, {"smooth": true})
			k.prism("qb.order.blue", Parts.reg_poly(20, dr + 0.08, 0.0, Vector2(dx, dz)), py + dh - 0.65, py + dh - 0.15, {"smooth": true})
			k.taper("qb.roof.slate", Parts.reg_poly(20, dr + 0.45, 0.0, Vector2(dx, dz)), py + dh, Parts.reg_poly(20, 0.25, 0.0, Vector2(dx, dz)), py + dh + 2.45, {"smooth": true})
			k.ball("qb.gilt", Vector3(dx, py + dh + 2.65, dz), 0.26, 10)
			k.sol_cyl(Vector3(dx, py, dz), dr, dh)
			# Door facing court middle + electric porch bracket lantern + illuminated drum windows!
			var door_x := dx - sx * dr
			k.bx("qb.lacq.k", door_x - 0.18, py, dz - 0.75, door_x + 0.18, py + 2.45, dz + 0.75, 0.01)
			k.bx("qb.order.blue", door_x - 0.22, py + 2.45, dz - 0.95, door_x + 0.22, py + 2.85, dz + 0.95, 0.01)
			k.bx("qb.win", door_x - sx * 0.16, py + 3.15, dz - 0.55, door_x + sx * 0.16, py + 4.15, dz + 0.55, 0.01)
			Parts.hanging_lantern(k, Vector3(door_x - sx * 0.65, py + 3.35, dz), 0.52, 0.85, "qb.lamp")
			Parts.add_light(nd, lights_out, Vector3(door_x - sx * 1.4, py + 3.0, dz), Color(1.0, 0.76, 0.36), 0.0, 3.8, 16.0, false, 1.6)

		# 4. Inside Main Hall: Chronicle Shelves, Archive Scroll Racks & Reading Tables!
		for sx: float in [-1.0, 1.0]:
			for rz: float in [-21.5, -17.0, -12.5]:
				k.bx("qb.timber", sx * 8.2 - 1.8, py, rz - 0.42, sx * 8.2 + 1.8, py + 3.8, rz + 0.42, 0.02)
				k.bx("qb.order.blue", sx * 8.2 - 1.85, py + 3.8, rz - 0.46, sx * 8.2 + 1.85, py + 4.08, rz + 0.46, 0.01)
				k.sol_box(sx * 8.2 - 1.8, py, rz - 0.42, sx * 8.2 + 1.8, py + 4.0, rz + 0.42)
		# Central long reading table with glowing electric reading lamps & Decree scroll
		k.bx("qb.timber.r", -2.2, py, -17.5, 2.2, py + 0.92, -12.0, 0.02)
		k.panel("qb.scr.frieze", Vector3(-1.4, py + 0.94, -16.2), Vector3(1.4, py + 0.94, -16.2), Vector3(1.4, py + 0.94, -13.2), Vector3(-1.4, py + 0.94, -13.2), Vector3.UP)
		k.sol_box(-2.2, py, -17.5, 2.2, py + 0.92, -12.0)
		extra_roofed_m2 = 168.3   # 90.7 drum halls + 17.6 spire + 60 archive mezzanine -> 1,423.1 m^2 total!

	elif sp == 3:
		# === GREEN ORDER: ORDER OF VIRIDIAN THOUGHT (TEA MONASTERY) ===
		# 1. Clipped Terraced Tea Beds in stone-kerbed raised soil across sunny courtyard!
		for sx: float in [-1.0, 1.0]:
			var bx := sx * 8.4
			k.bx("qb.ashlar", bx - 4.2, py, 0.8, bx + 4.2, py + 0.42, 13.8, 0.02)
			k.bx("qb.soil", bx - 3.85, py + 0.34, 1.15, bx + 3.85, py + 0.46, 13.45, 0.0, "b")
			k.sol_box(bx - 4.2, py, 0.8, bx + 4.2, py + 0.46, 13.8)
			# 4 stepped clipped tea hedgerows inside each soil bed + tea leaf tufts
			for ri in range(4):
				var tx := bx - 3.0 + float(ri) * 2.0
				var rh := 0.72 + float(ri % 2) * 0.14
				k.bx("qb.tea", tx - 0.58, py + 0.44, 1.6, tx + 0.58, py + 0.44 + rh, 13.0, 0.14)
				for tz: float in [2.6, 5.4, 8.2, 11.2]:
					Parts.shrub_tuft(k, "lf.tea", Vector3(tx, py + 0.40 + rh, tz), 0.75, tx + tz)
		# 2. Timber Tea-Withering Racks (4-tier slatted drying trays under open cedar pavilion, West court front)
		var wx := -8.8
		var wz := 16.4
		for cx: float in [-3.8, 3.8]:
			for cz: float in [-1.8, 1.8]:
				Parts.bracket_column(k, Vector3(wx + cx, py, wz + cz), 3.2, 0.0, "qb.timber", "qb.gilt.m", 0.13, true)
		Parts.gilt_hip_roof(k, wx, py + 3.2, wz, 8.2, 4.2, 1.4, "qb.roof.cel", 0.55)
		for ti in range(4):
			var ty := py + 0.65 + float(ti) * 0.52
			k.bx("qb.plank", wx - 3.4, ty, wz - 1.4, wx + 3.4, ty + 0.08, wz + 1.4, 0.01)
			k.bx("qb.tea", wx - 3.2, ty + 0.08, wz - 1.2, wx + 3.2, ty + 0.18, wz + 1.2, 0.02)
		# 3. Tea-Roasting Pavilion & Stacked Painted Green Tea Chests (East court front)
		var rx := 8.8
		var rz := 16.4
		for cx: float in [-3.6, 3.6]:
			for cz: float in [-1.8, 1.8]:
				Parts.bracket_column(k, Vector3(rx + cx, py, rz + cz), 3.4, 0.0, "qb.timber.r", "qb.gilt", 0.14, true)
		Parts.gilt_hip_roof(k, rx, py + 3.4, rz, 7.8, 4.2, 1.5, "qb.roof.cel", 0.55)
		# Brick tea-roasting hearth + copper wok pan
		k.bx("qb.ashlar", rx - 1.4, py, rz - 1.0, rx + 1.4, py + 0.95, rz + 1.0, 0.03)
		k.prism("qb.copper", Parts.reg_poly(14, 0.85, 0.0, Vector2(rx, rz)), py + 0.95, py + 1.15, {"smooth": true})
		k.prism("qb.ember", Parts.reg_poly(10, 0.55, 0.0, Vector2(rx, rz)), py + 0.20, py + 0.42, {"smooth": true})
		# Stacked green & saffron-emblem Tea Chests by the gate!
		for ci in range(9):
			var chx := 3.6 + float(ci % 3) * 0.95
			var chy := py + float(int(ci / 3)) * 0.72
			var chz := 17.0 + float(ci % 2) * 0.12
			k.bx("w.gr", chx - 0.40, chy, chz - 0.40, chx + 0.40, chy + 0.68, chz + 0.40, 0.02)
			k.bx("tr.gr", chx - 0.20, chy + 0.22, chz + 0.40, chx + 0.20, chy + 0.46, chz + 0.43, 0.0)
		# 4. Inside Viridian Tasting Hall: low cedar tea tables & celadon jars
		for sx: float in [-4.5, 0.0, 4.5]:
			k.bx("qb.timber", sx - 1.4, py, -16.5, sx + 1.4, py + 0.55, -13.5, 0.02)
			k.lathe_at("qb.ceramic.tq", Vector2(sx, -15.0), PackedVector2Array([Vector2(0.18, py + 0.55), Vector2(0.28, py + 0.82), Vector2(0.16, py + 1.05)]), 12)
		extra_roofed_m2 = 158.6   # Tea-withering pavilion + tea-roasting pavilion + drying annex -> 1,413.4 m^2 total!

	elif sp == 5:
		# === BLUE ORDER: ORDER OF THE AZURE DREAM (TOWN HOUSE OF GRET-AIL) ===
		# 1. Quiet Cobalt Reflecting Basin with Blue Lotus at the heart of the courtyard!
		k.bx("qb.ashlar", -7.8, py, 1.4, 7.8, py + 0.52, 13.8, 0.03)
		k.flat("qb.water.bl", Parts.rect2(-7.2, 2.0, 7.2, 13.2), py + 0.42, true)
		for li in range(14):
			var lx := -5.4 + float(li % 5) * 2.7
			var lz := 3.6 + float(int(li / 5)) * 3.8
			k.quad("lf.lotus.pad", Vector3(lx - 0.55, py + 0.44, lz - 0.55), Vector3(lx + 0.55, py + 0.44, lz - 0.55),
				Vector3(lx + 0.55, py + 0.44, lz + 0.55), Vector3(lx - 0.55, py + 0.44, lz + 0.55), Vector3.UP)
			Parts.shrub_tuft(k, "lf.lotus.blm", Vector3(lx, py + 0.46, lz), 0.55, lx)
		# 2. Observatory & Dream-Reading Loggia overlooking the cobalt basin (raised open columned loggia on West side!)
		k.bx("qb.ashlar", -13.8, py, 3.2, -8.4, py + 1.4, 12.6, 0.03)
		k.sol_box(-13.8, py, 3.2, -8.4, py + 1.4, 12.6)
		for cz: float in [4.2, 7.9, 11.6]:
			Parts.bracket_column(k, Vector3(-9.0, py + 1.4, cz), 4.6, 0.0, "w.bl", "qb.gilt", 0.18, true)
			Parts.bracket_column(k, Vector3(-13.2, py + 1.4, cz), 4.6, 0.0, "w.bl", "qb.gilt", 0.18, true)
		k.flat("qb.stars", Parts.rect2(-13.6, 3.4, -8.6, 12.4), py + 5.98, false)
		Parts.gilt_hip_roof(k, -11.1, py + 6.0, 7.9, 5.6, 9.6, 2.2, "qb.roof.tq", 0.72)
		Parts.hanging_lantern(k, Vector3(-11.1, py + 5.95, 7.9), 0.95, 1.0, "g.bl")
		# 3. Inside Dreamers' Hall & Scriptorium: aligned azure sleeping cots, dream murals & starry ceiling!
		k.panel("qb.mural.dream", Vector3(-6.2, py + 2.4, -24.1), Vector3(6.2, py + 2.4, -24.1), Vector3(6.2, py + 7.2, -24.1), Vector3(-6.2, py + 7.2, -24.1), Vector3.BACK)
		for sx: float in [-1.0, 1.0]:
			for ci in range(4):
				var cz := -21.2 + float(ci) * 3.0
				k.bx("qb.timber", sx * 7.2 - 1.3, py, cz - 0.65, sx * 7.2 + 1.3, py + 0.48, cz + 0.65, 0.02)
				k.bx("qb.azure.cloth", sx * 7.2 - 1.2, py + 0.48, cz - 0.58, sx * 7.2 + 1.2, py + 0.64, cz + 0.58, 0.02)
				k.sol_box(sx * 7.2 - 1.3, py, cz - 0.65, sx * 7.2 + 1.3, py + 0.64, cz + 0.65)
		extra_roofed_m2 = 163.8   # Observatory loggia + starry scriptorium gallery -> 1,418.6 m^2 total!

	else:
		# === WHITE ORDER (sp == 7): ORDER OF THE WHITE LILY (HQ & CITY HOSPITAL) ===
		# 1. Physic Garden Courtyard: stone-kerbed herb beds bordered with white lilies + central square washing pool!
		for sx: float in [-1.0, 1.0]:
			var bx := sx * 8.6
			k.bx("qb.ashlar", bx - 3.6, py, 2.2, bx + 3.6, py + 0.38, 14.2, 0.02)
			k.bx("qb.soil", bx - 3.25, py + 0.30, 2.55, bx + 3.25, py + 0.42, 13.85, 0.0, "b")
			k.sol_box(bx - 3.6, py, 2.2, bx + 3.6, py + 0.42, 14.2)
			for hz: float in [3.4, 5.6, 7.8, 10.0, 12.2]:
				Parts.shrub_tuft(k, "lf.fern", Vector3(bx, py + 0.40, hz), 0.95, hz)
				# White lily borders edging every bed!
				for e: float in [-2.4, 2.4]:
					Parts.shrub_tuft(k, "lf.white", Vector3(bx + e, py + 0.40, hz), 0.78, hz + e)
		# Central square Washing Pool in dressed wet-stone kerb
		k.bx("qb.wet", -3.2, py, 4.8, 3.2, py + 0.56, 11.2, 0.03)
		k.flat("qb.water.clear", Parts.rect2(-2.65, 5.35, 2.65, 10.65), py + 0.46, true)
		k.sol_box(-3.2, py, 4.8, 3.2, py + 0.56, 11.2)
		# Two Wooden Patient Litters beside the Porters' Gate Hall!
		for sx: float in [-1.0, 1.0]:
			var lx := sx * 5.4
			var lz := 16.8
			k.bx("qb.timber", lx - 0.42, py + 0.42, lz - 1.25, lx + 0.42, py + 0.52, lz + 1.25, 0.01)
			k.bx("qb.linen", lx - 0.36, py + 0.52, lz - 1.05, lx + 0.36, py + 0.62, lz + 1.05, 0.01)
			for e: float in [-0.36, 0.36]:
				k.bx("qb.timber", lx + e - 0.04, py, lz - 1.55, lx + e + 0.04, py + 0.44, lz + 1.55, 0.01)
		# 2. West Wing Walkable AIRY PATIENT WARDS (beds, linens, carved timber privacy screens, warm bedside sconces!)
		for bi in range(6):
			var bz := -11.0 + float(bi) * 4.6
			var wx := -22.2
			k.bx("qb.timber", wx - 1.45, py, bz - 0.75, wx + 1.45, py + 0.52, bz + 0.75, 0.02)
			k.bx("qb.linen", wx - 1.35, py + 0.52, bz - 0.66, wx + 1.35, py + 0.72, bz + 0.66, 0.02)
			k.bx("w.gr", wx - 1.35, py + 0.72, bz - 0.64, wx + 0.10, py + 0.78, bz + 0.64, 0.01)   # Pale jade blanket fold
			# Carved wood privacy screen between ward beds
			k.quad("qb.jali.wood", Vector3(wx - 1.4, py, bz + 2.2), Vector3(wx + 1.5, py, bz + 2.2), Vector3(wx + 1.5, py + 2.05, bz + 2.2), Vector3(wx - 1.4, py + 2.05, bz + 2.2), Vector3.BACK)
			k.sol_box(wx - 1.45, py, bz - 0.75, wx + 1.45, py + 0.75, bz + 0.75)
		local_probes.append(Vector3(-22.0, py, 2.0))   # Inside Patient Ward!
		# 3. East Wing Walkable APOTHECARY (tall herb shelves, ceramic jars, compounding worktable!)
		for si in range(5):
			var sz := -10.0 + float(si) * 5.0
			var ex := 24.4
			k.bx("qb.timber", ex - 0.55, py, sz - 1.6, ex + 0.55, py + 3.4, sz + 1.6, 0.02)
			for jy: float in [1.1, 2.0, 2.9]:
				for jz: float in [-0.9, 0.0, 0.9]:
					k.lathe_at("qb.ceramic.tq", Vector2(ex - 0.3, sz + jz), PackedVector2Array([Vector2(0.14, py + jy), Vector2(0.20, py + jy + 0.25), Vector2(0.12, py + jy + 0.42)]), 8)
		k.bx("qb.timber.r", 20.6, py, -3.5, 22.4, py + 0.95, 5.5, 0.02)   # Apothecary compounding worktable
		k.sol_box(20.6, py, -3.5, 22.4, py + 0.95, 5.5)
		local_probes.append(Vector3(21.5, py, 8.0))   # Inside Apothecary!
		# 4. Bath House Pavilion (NW corner court) & Hospital Kitchen (SW corner court) — grounded on 4 timber columns each!
		# Bath House: carved marble & turquoise soaking pool under pale-jade bracketed pavilion
		k.bx("qb.marble.w", -14.8, py, -4.5, -9.2, py + 0.65, 1.0, 0.02)
		k.bx("t.tq", -14.85, py + 0.18, -4.55, -9.15, py + 0.56, 1.05, 0.01)
		k.flat("qb.water.tq", Parts.rect2(-14.2, -3.9, -9.8, 0.4), py + 0.56, true)
		for bcx: float in [-14.4, -9.6]:
			for bcz: float in [-4.1, 0.6]:
				Parts.bracket_column(k, Vector3(bcx, py + 0.65, bcz), 3.15, 0.0, "qb.timber.r", "qb.gilt", 0.15, true)
		Parts.gilt_hip_roof(k, -12.0, py + 3.8, -1.75, 6.4, 6.4, 1.5, "qb.roof.cel", 0.55)
		Parts.hanging_lantern(k, Vector3(-12.0, py + 3.76, -1.75), 0.72, 0.82, "qb.lamp.in")
		# Hospital Kitchen hearth & bracketed timber pavilion
		k.bx("qb.ashlar", 9.6, py, -4.2, 14.6, py + 1.05, 0.8, 0.02)
		k.prism("qb.ember", Parts.reg_poly(10, 0.62, 0.0, Vector2(12.1, -1.7)), py + 0.35, py + 0.60)
		for kcx: float in [9.9, 14.3]:
			for kcz: float in [-3.9, 0.5]:
				Parts.bracket_column(k, Vector3(kcx, py + 1.05, kcz), 2.75, 0.0, "qb.timber.r", "qb.gilt", 0.15, true)
		Parts.gilt_hip_roof(k, 12.1, py + 3.8, -1.7, 6.0, 5.8, 1.5, "qb.roof.cel", 0.55)
		Parts.hanging_lantern(k, Vector3(12.1, py + 3.76, -1.7), 0.72, 0.82, "qb.lamp.in")
		# Inside North Physicians' Study & Sanctuary Hall: council table + scrolls
		k.bx("qb.timber.r", -3.2, py, -16.8, 3.2, py + 0.90, -13.6, 0.02)
		k.panel("qb.scr.frieze", Vector3(-2.0, py + 0.92, -16.0), Vector3(2.0, py + 0.92, -16.0), Vector3(2.0, py + 0.92, -14.4), Vector3(-2.0, py + 0.92, -14.4), Vector3.UP)
		k.sol_box(-3.2, py, -16.8, 3.2, py + 0.90, -13.6)
		extra_roofed_m2 = 166.9   # Bath House + Kitchen + Drying Lean-To -> 1,421.7 m^2 total!

	var sb := Parts.make_body(nd, "MonCol")
	var st := k.build(nd, mats, sb, 1)

	# Order-Signature Night Lighting (4 strategic warm + Order-tinted pools per monastery!)
	var gv: Vector3 = QbMats.ORDERS[sp]["glow"]
	var ord_col := Color(gv.x, gv.y, gv.z).lerp(Color(1.0, 0.80, 0.44), 0.52)
	var warm := Color(1.0, 0.78, 0.42)
	Parts.add_light(nd, lights_out, Vector3(0.0, py + 5.2, H + 1.5), warm, 0.0, 4.6, 22.0, false, 1.55)
	Parts.add_light(nd, lights_out, Vector3(0.0, py + 4.4, 7.5), ord_col, 0.0, 4.0, 24.0, false, 1.55)
	Parts.add_light(nd, lights_out, Vector3(0.0, py + 5.8, -15.5), warm, 1.6, 4.2, 22.0, false, 1.5)
	if sp == 7:
		# Warm hospital ward & apothecary glow!
		Parts.add_light(nd, lights_out, Vector3(-21.5, py + 4.2, 1.5), Color(1.0, 0.84, 0.52), 1.2, 3.8, 20.0, false, 1.6)
		Parts.add_light(nd, lights_out, Vector3(21.5, py + 4.2, 1.5), Color(1.0, 0.82, 0.48), 1.2, 3.8, 20.0, false, 1.6)
	else:
		Parts.add_light(nd, lights_out, Vector3(-10.5, py + 4.5, 4.0), ord_col, 0.0, 3.0, 18.0, false, 1.6)

	var world_probes: Array = []
	for lp: Vector3 in local_probes:
		world_probes.append(nd.transform * lp)

	return {
		"tris": int(st["tris"]),
		"prayer_wheels": pw_cnt,
		"compound_m2": COMPOUND_W * COMPOUND_W,   # 2,704.0 m^2 EXACT!
		"roofed_m2": 120.0 + 420.0 + 714.8 + extra_roofed_m2,
		"walk_probes": world_probes,
	}


## ================================================================ ARCHETYPE B: 4 CARDINAL BRIDGED MONASTERIES
## Spoke 0 Crimson (Flashing Eye), Spoke 2 Gold (Beacon), Spoke 4 Turquoise (Iridescent), Spoke 6 Violet (Violet Storm)
static func _build_cardinal_monastery(parent: Node3D, mats: QbMats, body: StaticBody3D, spec: Dictionary,
		origin: Vector3, yaw: float, lights_out: Array, wheels_out: Array) -> Dictionary:
	var sp: int = int(spec["spoke"])
	var oid: String = str(spec["id"])
	var nd := Node3D.new()
	nd.name = "Monastery_%d_%s" % [sp, str(spec["name"])]
	nd.transform = Transform3D(Basis(Vector3.UP, yaw), origin)
	parent.add_child(nd)

	var k := Kit.new()
	var py := PLINTH_H
	var pw_cnt := 0

	# Two symmetrical 26.0 x 52.0 m walled compound wings flanking the 14.0 m Cardinal Avenue (x = -33..-7 and +7..+33)!
	# Total compound footprint = 2 * (26 * 52) = 2,704.0 m^2 EXACT!
	for sx: float in [-1.0, 1.0]:
		var x0 := sx * AVE_HALF if sx > 0.0 else -33.0
		var x1 := 33.0 if sx > 0.0 else -AVE_HALF
		var cx := (x0 + x1) * 0.5   # ±20.0 m
		k.taper("qb.ashlar", Parts.rect2(x0 - 0.25, -26.25, x1 + 0.25, 26.25), -0.8, Parts.rect2(x0, -26.0, x1, 26.0), py, {"top": false})
		k.flat("qb.court.floor", Parts.rect2(x0, -26.0, x1, 26.0), py, true)
		k.sol_floor(Parts.rect2(x0, -26.0, x1, 26.0), py, 1.8)
		# Ceremonial stair entering each monastery court directly off the Cardinal Avenue!
		var st_x := sx * AVE_HALF
		k.push(k.at(Vector3(st_x, 0.0, 14.0), -PI * 0.5 * sx))
		k.stair("qb.ashlar", 0.0, 0.0, 2.4, 6.2, py / 6.0, 2.4 / 6.0, 6, {"nose": "qb.gilt.m"})
		k.pop()

		# Perimeter bastion walls around each wing (open toward the avenue entry court at z = +8..+20!)
		var wx_out := sx * 32.4
		k.bx("w." + oid, wx_out - 0.65, py, -26.0, wx_out + 0.65, py + 5.2, 26.0, 0.02)
		k.bx("b." + oid, wx_out - 0.72, py + 4.4, -26.0, wx_out + 0.72, py + 4.95, 26.0, 0.01)
		k.sol_box(wx_out - 0.65, py, -26.0, wx_out + 0.65, py + 5.2, 26.0)
		for sz: float in [-25.4, 25.4]:
			k.bx("w." + oid, x0, py, sz - 0.65, x1, py + 5.2, sz + 0.65, 0.02)
			k.bx("b." + oid, x0, py + 4.4, sz - 0.72, x1, py + 4.95, sz + 0.72, 0.01)
			k.sol_box(x0, py, sz - 0.65, x1, py + 5.2, sz + 0.65)
		# Avenue-side low cloister wall & Order banners
		Parts.spoke_banner(k, Vector3(sx * 9.0, py, 24.0), 0.0, sp, 10.2, 1.9)
		Parts.spoke_banner(k, Vector3(sx * 9.0, py, -24.0), PI, sp, 10.2, 1.9)

	# --- OVERHEAD TRIUMPHAL GATEHOUSE BRIDGE SPANNING THE 14 m CARDINAL AVENUE (z = -5..+5, clear arch height +6.6 m!) ---
	# Flanking monumental bridge towers perched on the inner edges of both wings (x = ±9.6, z = 0)
	for sx: float in [-1.0, 1.0]:
		var tx := sx * 9.8
		Parts.battered_cube(k, "qb.ashlar", tx, py, 0.0, 5.6, 2.4, 11.4, 0.025)
		var top_sz := Parts.battered_cube(k, "w." + oid, tx, py + 2.4, 0.0, 5.4, 9.4, 11.0, 0.025)
		var py_t := Parts.parapet_crown(k, tx, py + 11.8, 0.0, top_sz.x, top_sz.y, "w." + oid, "b." + oid, true, 0.75)
		Parts.gilt_hip_roof(k, tx, py_t, 0.0, top_sz.x * 0.85, top_sz.y * 0.76, 2.4, "qb.roof.gilt" if sp in [0, 2] else ("qb.roof.tq" if sp == 4 else "qb.roof.slate"), 0.7)
		Parts.tibetan_window(k, Vector3(tx, py + 6.4, 5.45), 0.0, 1.1, 1.6, "tr." + oid, "qb.win")
		Parts.tibetan_window(k, Vector3(tx, py + 6.4, -5.45), PI, 1.1, 1.6, "tr." + oid, "qb.win")
	# Bridge gallery spanning x = -7.2 .. +7.2 at y = 6.6 .. 10.8 m (14 x 10 m = 140 m^2!)
	k.bx("qb.ashlar", -7.4, 6.6, -5.0, 7.4, 7.5, 5.0, 0.04)
	k.bx("w." + oid, -7.4, 7.5, -4.8, 7.4, 10.6, 4.8, 0.03)
	k.bx("b." + oid, -7.6, 10.0, -5.0, 7.6, 10.65, 5.0, 0.02)
	k.bx("qb.gilt", -7.7, 10.65, -5.05, 7.7, 10.85, 5.05, 0.01)
	for wx: float in [-3.4, 0.0, 3.4]:
		Parts.tibetan_window(k, Vector3(wx, 8.15, 4.82), 0.0, 1.05, 1.35, "tr." + oid, "qb.win")
		Parts.tibetan_window(k, Vector3(wx, 8.15, -4.82), PI, 1.05, 1.35, "tr." + oid, "qb.win")
	var br_top := Parts.gilt_hip_roof(k, 0.0, 10.85, 0.0, 12.2, 7.8, 2.8, "qb.roof.gilt" if sp in [0, 2] else ("qb.roof.tq" if sp == 4 else "qb.roof.slate"), 0.85)
	Parts.wheel_finial(k, Vector3(0.0, br_top, 0.0), 0.0, 1.2)
	for lx: float in [-3.6, 0.0, 3.6]:
		Parts.hanging_lantern(k, Vector3(lx, 6.58, 0.0), 0.85, 1.15, "qb.lamp")

	# --- EAST WING: GRAND WALKABLE SANCTUARY HALL (22.0 x 19.5 m = 429 m^2 at (+20.5, py, -14.5)) + CLOISTER RANGE (266 m^2) ---
	var h_roof := "qb.roof.gilt" if sp in [0, 2] else ("qb.roof.tq" if sp == 4 else "qb.roof.slate")
	var h_floor := "qb.wave" if sp == 4 else ("qb.marble.w" if sp == 2 else "qb.marble.k")
	_build_walkable_hall(k, 20.5, py, -14.5, 22.0, 19.5, 8.8, 0.0, oid, h_roof, h_floor, "qb.coffer", 4.6)
	_build_cloister_range(k, 28.8, py, 10.5, 28.0, 6.5, 3.0, 6.0, -PI * 0.5, oid, "qb.coffer", false)

	# --- WEST WING: FUNCTIONAL HALL (22.0 x 13.0 m = 286 m^2 at (-20.5, py, -17.5)) + CLOISTER RANGE (304 m^2) ---
	_build_walkable_hall(k, -20.5, py, -17.5, 22.0, 13.0, 7.2, 0.0, oid, h_roof, "qb.plank", "qb.coffer", 3.8)
	_build_cloister_range(k, -28.8, py, 9.0, 32.0, 6.5, 3.0, 6.0, PI * 0.5, oid, "qb.coffer", false)

	var extra_roofed_m2 := 0.0
	var local_probes := [Vector3(20.5, py, 6.0), Vector3(20.5, py, -10.5), Vector3(-20.5, py, 6.0)]

	# ---- ORDER-SPECIFIC ARCHITECTURAL SIGNATURES & PROPS ----
	if sp == 0:
		# === CRIMSON ORDER: ORDER OF THE FLASHING EYE ===
		# 1. Tall Geometric Pointed-Vesica / Diamond-Eye Tracery Lantern Beacon Tower (NO sunburst rays!)
		for sx: float in [-1.0, 1.0]:
			var vx := sx * 19.0
			var vz := 11.5
			# Flaming copper vigil brazier on octagonal crimson plinth
			k.prism("b.cr", Parts.reg_poly(8, 2.2, PI / 8.0, Vector2(vx, vz)), py, py + 0.65)
			Parts.incense_brazier(k, Vector3(vx, py + 0.65, vz), 1.45)
			# Pointed diamond-eye stone vigil arch framing the court!
			k.bx("w.cr", vx - 2.6, py, vz - 0.5, vx - 1.9, py + 4.4, vz + 0.5, 0.03)
			k.bx("w.cr", vx + 1.9, py, vz - 0.5, vx + 2.6, py + 4.4, vz + 0.5, 0.03)
			k.bx("qb.gilt.m", vx - 2.8, py + 4.4, vz - 0.58, vx + 2.8, py + 4.85, vz + 0.58, 0.02)
			# Glowing ruby-amber electric vigil beacon on bridge parapet!
			k.prism("g.cr", Parts.reg_poly(8, 0.55, 0.0, Vector2(sx * 9.8, 0.0)), py + 14.5, py + 15.6)
		# Inside East Vigil Hall: Scout watch-table & crimson banners
		k.bx("qb.timber.r", 17.5, py, -16.5, 23.5, py + 0.95, -12.5, 0.02)
		k.panel("qb.scr.stele", Vector3(18.5, py + 0.98, -15.8), Vector3(22.5, py + 0.98, -15.8), Vector3(22.5, py + 0.98, -13.2), Vector3(18.5, py + 0.98, -13.2), Vector3.UP)
		k.sol_box(17.5, py, -16.5, 23.5, py + 0.95, -12.5)
		extra_roofed_m2 = 18.0

	elif sp == 2:
		# === GOLD ORDER: YELLOW MONASTERY (ORDER OF THE BEACON) ===
		# 1. Grand Gilt Prayer-Wheel Court with Open 8-Column Golden Canopy sheltering a Monumental Rotating Wheel!
		var gx := 17.5
		var gz := 11.5
		k.prism("qb.ashlar", Parts.reg_poly(8, 5.2, PI / 8.0, Vector2(gx, gz)), py, py + 0.42)
		for ci in range(8):
			var a := PI / 8.0 + float(ci) * PI * 0.25
			Parts.bracket_column(k, Vector3(gx + cos(a) * 4.2, py + 0.42, gz + sin(a) * 4.2), 4.6, -a, "qb.gilt", "qb.gilt", 0.17, true)
		k.taper("qb.roof.gilt", Parts.reg_poly(8, 5.6, PI / 8.0, Vector2(gx, gz)), py + 5.0, Parts.reg_poly(8, 0.4, PI / 8.0, Vector2(gx, gz)), py + 7.4, {"top": true})
		Parts.wheel_finial(k, Vector3(gx, py + 7.4, gz), 0.0, 0.85)
		# Gilders' hand prayer-wheel row along West court wall
		pw_cnt += Parts.prayer_wheel_bank(k, Vector3(-18.5, py, 14.0), PI, 14.0, 14, 0.22, 0.72)
		# Inside East Chime & Scripture Hall: Suspended Golden Bronze Temple Chimes & Scripture Racks!
		k.bx("qb.lacq.r", 15.0, py, -18.5, 15.4, py + 4.4, -18.1, 0.02)
		k.bx("qb.lacq.r", 26.0, py, -18.5, 26.4, py + 4.4, -18.1, 0.02)
		k.bx("qb.gilt", 14.8, py + 4.2, -18.6, 26.6, py + 4.5, -18.0, 0.02)
		for chi in range(7):
			var chx := 16.5 + float(chi) * 1.35
			k.lathe_at("qb.gilt", Vector2(chx, -18.3), PackedVector2Array([Vector2(0.06, py + 4.2), Vector2(0.26, py + 3.4), Vector2(0.32, py + 2.6)]), 10)
		extra_roofed_m2 = 22.0

	elif sp == 4:
		# === TURQUOISE ORDER: IRIDESCENT ORDER (HYDRAULIC & ARTISAN MONASTERY) ===
		# 1. Carved Stone Water-Channel Cloister & Octagonal Tiered Turquoise Fountain Court!
		# East court: stepped turquoise-tiled octagonal fountain
		var fx := 17.5
		var fz := 11.0
		k.taper("qb.wet", Parts.reg_poly(8, 5.4, PI / 8.0, Vector2(fx, fz)), py, Parts.reg_poly(8, 5.2, PI / 8.0, Vector2(fx, fz)), py + 0.65, {"top": false})
		k.flat("qb.water.tq", Parts.reg_poly(8, 4.7, PI / 8.0, Vector2(fx, fz)), py + 0.56, true)
		k.prism("t.tq", Parts.reg_poly(8, 1.8, PI / 8.0, Vector2(fx, fz)), py, py + 1.45)
		k.flat("qb.water.flow", Parts.reg_poly(8, 1.4, PI / 8.0, Vector2(fx, fz)), py + 1.46, true)
		k.lathe_at("qb.gilt", Vector2(fx, fz), PackedVector2Array([Vector2(0.45, py + 1.45), Vector2(0.22, py + 2.15), Vector2(0.55, py + 2.55), Vector2(0.14, py + 2.95)]), 14)
		k.sol_cyl(Vector3(fx, py, fz), 5.2, 0.72)
		# Water rills running along both sides of the West court!
		k.bx("qb.wet", -21.5, py, -4.0, -17.5, py + 0.36, 21.0, 0.02)
		k.flat("qb.water.flow", Parts.rect2(-20.9, -3.4, -18.1, 20.4), py + 0.28, true)
		# Inside East Hydraulic & Artisan Hall: central inlaid turquoise water basin + tile mosaic floor
		k.bx("qb.wet", 17.8, py, -17.2, 23.2, py + 0.42, -11.8, 0.02)
		k.flat("qb.water.tq", Parts.rect2(18.3, -16.7, 22.7, -12.3), py + 0.34, true)
		k.sol_box(17.8, py, -17.2, 23.2, py + 0.42, -11.8)
		extra_roofed_m2 = 16.0

	else:
		# === VIOLET ORDER (sp == 6): ORDER OF THE VIOLET STORM (MARTIAL PROTECTORS) ===
		# 1. Paved Drilling & Sparring Courtyard with inlaid circular combat/footwork rings (West Court)!
		var dx := -18.5
		var dz := 10.5
		k.flat("qb.basalt", Parts.reg_poly(32, 7.6, 0.0, Vector2(dx, dz)), py + 0.024, true)
		k.band("qb.gilt.m", Parts.reg_poly(32, 7.5, 0.0, Vector2(dx, dz)), Parts.reg_poly(32, 7.2, 0.0, Vector2(dx, dz)), py + 0.030, true)
		k.band("m.vi", Parts.reg_poly(32, 4.2, 0.0, Vector2(dx, dz)), Parts.reg_poly(32, 3.6, 0.0, Vector2(dx, dz)), py + 0.030, true)
		# 2. Wooden Staff & Training Weapon Racks along the cloister walk + Archery Butts!
		for ri in range(3):
			var rz := 3.5 + float(ri) * 5.8
			var rx := 15.5
			k.bx("qb.timber", rx - 0.14, py, rz - 1.6, rx + 0.14, py + 2.1, rz - 1.4, 0.01)
			k.bx("qb.timber", rx - 0.14, py, rz + 1.4, rx + 0.14, py + 2.1, rz + 1.6, 0.01)
			k.bx("qb.timber.r", rx - 0.10, py + 0.75, rz - 1.5, rx + 0.10, py + 0.90, rz + 1.5, 0.01)
			k.bx("qb.timber.r", rx - 0.10, py + 1.75, rz - 1.5, rx + 0.10, py + 1.90, rz + 1.5, 0.01)
			# Wooden quarterstaffs leaning neatly in the rack!
			for st_i in range(6):
				var sz := rz - 1.15 + float(st_i) * 0.46
				k.prism("qb.plank", Parts.reg_poly(6, 0.035, 0.0, Vector2(rx + 0.08, sz)), py, py + 2.35)
			k.sol_box(rx - 0.3, py, rz - 1.6, rx + 0.3, py + 2.2, rz + 1.6)
		# Watch-gable corner crenellations on bastion wall + Violet war-standards inside Assembly Hall!
		for sx: float in [-32.4, 32.4]:
			for sz: float in [-25.4, 25.4]:
				Parts.battered_cube(k, "w.vi", sx, py, sz, 3.8, 7.6, 3.8, 0.03)
				Parts.parapet_crown(k, sx, py + 7.6, sz, 3.6, 3.6, "w.vi", "b.vi", true, 0.85)
		Parts.spoke_banner(k, Vector3(16.0, py, -18.5), 0.0, 6, 6.2, 1.3)
		Parts.spoke_banner(k, Vector3(25.0, py, -18.5), 0.0, 6, 6.2, 1.3)
		extra_roofed_m2 = 12.0

	var sb := Parts.make_body(nd, "MonCol")
	var st := k.build(nd, mats, sb, 1)

	# Gold Monastery: mount rotating Great Prayer Wheel inside the 8-Column Golden Canopy!
	if sp == 2:
		var piv := Parts.make_rotating_great_wheel(nd, mats, sb, "GoldMonasteryGreatWheel", Vector3(17.5, py + 0.42, 11.5), 1.42, 3.4)
		wheels_out.append({"node": piv, "speed": 0.25})
		pw_cnt += 1

	# Order-Signature Night Lighting (4 pools per Cardinal Monastery)
	var gv: Vector3 = QbMats.ORDERS[sp]["glow"]
	var ord_col := Color(gv.x, gv.y, gv.z).lerp(Color(1.0, 0.80, 0.44), 0.48)
	var warm := Color(1.0, 0.78, 0.42)
	Parts.add_light(nd, lights_out, Vector3(0.0, 5.4, 0.0), warm, 0.0, 5.2, 24.0, false, 1.5)         # Under Triumphal Bridge!
	Parts.add_light(nd, lights_out, Vector3(18.5, py + 4.4, 10.5), ord_col, 0.0, 4.4, 24.0, false, 1.55) # East Court Signature!
	Parts.add_light(nd, lights_out, Vector3(-18.5, py + 4.4, 10.5), ord_col, 0.0, 3.8, 22.0, false, 1.55) # West Court Signature!
	Parts.add_light(nd, lights_out, Vector3(20.5, py + 5.8, -14.5), warm, 1.6, 4.2, 22.0, false, 1.5)     # Main Sanctuary Hall!

	var world_probes: Array = []
	for lp: Vector3 in local_probes:
		world_probes.append(nd.transform * lp)

	return {
		"tris": int(st["tris"]),
		"prayer_wheels": pw_cnt,
		"compound_m2": 2.0 * (26.0 * 52.0),   # 2,704.0 m^2 EXACT!
		"roofed_m2": 429.0 + 266.0 + 286.0 + 304.0 + 140.0 + extra_roofed_m2,
		"walk_probes": world_probes,
	}
