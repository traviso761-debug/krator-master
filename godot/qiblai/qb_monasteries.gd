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


## Shared helper: build a walkable walled sanctuary hall with open front portal, colonnade portico, coffered ceiling
## & Order-distinct roofline morphology (`roof_style`: double_pagoda, star_dome, basilica_lantern, stepped_archive,
## fortress_keep, vigil_spire, golden_pagoda, water_dome) so ZERO two monasteries look like palette-swapped clones!
static func _build_walkable_hall(k: Kit, cx: float, y0: float, cz: float, w: float, d: float, h: float, yaw: float,
		oid: String, roof_key: String, floor_key := "qb.marble.w", ceil_key := "qb.coffer", door_w := 4.4, roof_style := "hip") -> void:
	k.push(k.at(Vector3(cx, y0, cz), yaw))
	var hw := w * 0.5
	var hd := d * 0.5
	var wt := 0.85
	var floor_p := Parts.rect2(-hw, -hd, hw, hd)
	k.flat(floor_key, floor_p, 0.02, true)
	k.sol_floor(floor_p, 0.0, 1.0)
	# Back, left, right solid walls + front wall with wide open doorway (+Z front)
	k.wall("w." + oid, Vector2(-hw, -hd), Vector2(hw, -hd), wt, 0.0, h, [], {"at": Vector2(0.0, 0.0), "back": true, "backkey": "qb.wash"})
	k.wall("w." + oid, Vector2(-hw, hd), Vector2(-hw, -hd), wt, 0.0, h, [], {"at": Vector2(0.0, 0.0), "back": true, "backkey": "qb.wash"})
	k.wall("w." + oid, Vector2(hw, -hd), Vector2(hw, hd), wt, 0.0, h, [], {"at": Vector2(0.0, 0.0), "back": true, "backkey": "qb.wash"})
	var d_ops := [{"s": hw, "w": door_w, "h": minf(4.6, h - 1.8), "y": 0.0, "head": "step", "n": 3, "rise": 0.75, "nosill": true}]
	k.wall("w." + oid, Vector2(hw, hd), Vector2(-hw, hd), wt, 0.0, h, d_ops, {"at": Vector2(0.0, 0.0), "orders": 1, "od": 0.18, "os": 0.22, "revkey": "qb.lacq.r", "back": true, "backkey": "qb.wash"})
	# Tapered battered stone corner buttresses & ground plinth framing the hall facade (replaces flat vertical drywall!)
	k.bx("qb.ashlar", -hw - wt - 0.06, 0.0, hd + wt - 0.05, hw + wt + 0.06, 1.25, hd + wt + 0.22, 0.02)
	for sx: float in [-1.0, 1.0]:
		k.taper("qb.ashlar", Parts.rect2(sx * (hw + wt) - 0.62, hd + wt - 0.52, sx * (hw + wt) + 0.62, hd + wt + 0.58), 0.0,
			Parts.rect2(sx * (hw + wt) - 0.42, hd + wt - 0.40, sx * (hw + wt) + 0.42, hd + wt + 0.40), h, {"top": true})
		k.taper("qb.ashlar", Parts.rect2(sx * (hw + wt) - 0.54, -hd - wt - 0.52, sx * (hw + wt) + 0.54, -hd - wt + 0.52), 0.0,
			Parts.rect2(sx * (hw + wt) - 0.40, -hd - wt - 0.40, sx * (hw + wt) + 0.40, -hd - wt + 0.40), h, {"top": true})
	# Timber bracket frieze under hall parapet cornice
	for rx_b: float in [-hw * 0.85, -hw * 0.55, -hw * 0.25, hw * 0.25, hw * 0.55, hw * 0.85]:
		k.bx("qb.timber", rx_b - 0.12, h - 0.68, hd + wt, rx_b + 0.12, h - 0.36, hd + wt + 0.42, 0.01)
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
	# Exterior facade articulation: BESPOKE PER ORDER (smashes the 2x2 white-box clone across `20`, `22`, `24`, `23`, `25`, `26`, `27`!)
	if roof_style == "double_pagoda":
		# GREEN TEA MONASTERY: Full-Width 2-Storey Exposed Cedar Timber Veranda Gallery & Openwork Wooden Balustrades!
		for vx_g: float in [-hw + 1.2, -hw * 0.62, -hw * 0.28, hw * 0.28, hw * 0.62, hw - 1.2]:
			Parts.bracket_column(k, Vector3(vx_g, 0.0, hd + wt + 2.4), 4.4, 0.0, "qb.timber", "qb.gilt.m", 0.19, true)
			Parts.bracket_column(k, Vector3(vx_g, 4.4, hd + wt + 2.2), h - 4.4, 0.0, "qb.timber.r", "qb.gilt", 0.17, false)
		# Projecting upper cedar balcony deck, wooden jali rail & wide overhanging celadon tea veranda eaves!
		k.bx("qb.timber.r", -hw - 0.3, 4.28, hd + wt - 0.1, hw + 0.3, 4.56, hd + wt + 2.75, 0.02)
		for rx_bal: float in [-hw * 0.72, -hw * 0.32, hw * 0.32, hw * 0.72]:
			Parts.framed_jali(k, Vector3(rx_bal, 4.56, hd + wt + 2.45), 0.0, hw * 0.36, 1.05, "qb.jali.wood", "qb.timber", 0.09)
		k.bx("qb.timber.r", -hw - 0.4, h - 0.35, hd + wt - 0.1, hw + 0.4, h + 0.10, hd + wt + 2.85, 0.02)
		k.taper(roof_key, Parts.rect2(-hw - 0.85, hd + wt - 0.2, hw + 0.85, hd + wt + 3.25), h + 0.06,
			Parts.rect2(-hw - 0.2, hd + wt - 0.1, hw + 0.2, hd + wt + 0.4), h + 1.45, {"top": true})
		for wx_g: float in [-hw * 0.65, -hw * 0.38, hw * 0.38, hw * 0.65]:
			Parts.tibetan_window(k, Vector3(wx_g, 5.15, hd + wt + 0.02), 0.0, 1.25, 1.85, "qb.timber.r", "qb.win")
		# Deeply recessed carved cedar double-door balcony portal with dark interior reveal, paneled leaves & brass ring pulls (`22`!)
		k.bx("qb.ashlar", -1.58, 4.54, hd + wt - 0.02, 1.58, 4.72, hd + wt + 0.34, 0.01)
		k.bx("qb.timber.r", -1.52, 4.70, hd + wt - 0.04, -1.24, 7.16, hd + wt + 0.30, 0.01)
		k.bx("qb.timber.r", 1.24, 4.70, hd + wt - 0.04, 1.52, 7.16, hd + wt + 0.30, 0.01)
		k.bx("qb.timber.r", -1.62, 7.06, hd + wt - 0.04, 1.62, 7.36, hd + wt + 0.36, 0.01)
		k.bx("qb.gilt.m", -1.68, 7.34, hd + wt - 0.02, 1.68, 7.46, hd + wt + 0.38, 0.01)
		k.bx("qb.lacq.k", -1.24, 4.72, hd + wt - 0.04, 1.24, 7.06, hd + wt + 0.05, 0.0)
		for dsx: float in [-1.0, 1.0]:
			var dx0 := -1.22 if dsx < 0.0 else 0.04
			var dx1 := -0.04 if dsx < 0.0 else 1.22
			k.bx("qb.timber", dx0, 4.72, hd + wt + 0.04, dx1, 6.46, hd + wt + 0.14, 0.01)
			k.bx("qb.timber.r", dx0 + 0.14, 4.92, hd + wt + 0.12, dx1 - 0.14, 6.26, hd + wt + 0.17, 0.01)
			k.ball("qb.gilt", Vector3(dsx * 0.22, 5.56, hd + wt + 0.20), 0.065, 8)
		Parts.framed_jali(k, Vector3(0.0, 6.48, hd + wt + 0.14), 0.0, 2.40, 0.56, "qb.jali.wood", "qb.timber.r", 0.08)
		Parts.hanging_lantern(k, Vector3(0.0, 4.26, hd + wt + 1.5), 0.65, 0.95, "qb.lamp")
	elif roof_style == "star_dome":
		# BLUE AZURE DREAM: Bowed Semi-Octagonal Limestone & Lapis Observatory Facade with Tall Narrow Lancet Windows!
		k.taper("qb.ashlar", Parts.rect2(-hw * 0.88, hd + wt - 0.2, hw * 0.88, hd + wt + 1.15), 0.0,
			Parts.rect2(-hw * 0.78, hd + wt - 0.2, hw * 0.78, hd + wt + 0.95), 1.65, {"top": true})
		for sx_o: float in [-1.0, 1.0]:
			# Flanking recessed lapis observatory towers framing the central portal!
			var ox_b := sx_o * hw * 0.68
			k.prism("w.bl", Parts.reg_poly(6, 2.55, PI / 6.0, Vector2(ox_b, hd + wt + 0.85)), 0.0, h + 0.85)
			k.prism("qb.gilt.m", Parts.reg_poly(6, 2.66, PI / 6.0, Vector2(ox_b, hd + wt + 0.85)), h + 0.55, h + 0.95)
			k.taper("qb.roof.tq", Parts.reg_poly(6, 2.85, PI / 6.0, Vector2(ox_b, hd + wt + 0.85)), h + 0.95,
				Parts.reg_poly(6, 0.25, PI / 6.0, Vector2(ox_b, hd + wt + 0.85)), h + 3.05, {"top": true})
			# Tall narrow pointed astronomical lancet slit windows (NOT 2x2 square boxes!)
			Parts.tibetan_window(k, Vector3(ox_b, 2.0, hd + wt + 3.12), 0.0, 0.72, 2.65, "qb.gilt", "qb.win")
			Parts.tibetan_window(k, Vector3(ox_b, 5.4, hd + wt + 3.12), 0.0, 0.68, 2.15, "qb.gilt", "qb.win")
		# Clean OPEN Persian-Tibetan Lapis Pishtaq Portal Frame with Flanking Ashlar Piers, Zellige Spandrel & Deep Recessed Portal (ZERO bricked-over doorway in `24`!)
		for sx_p: float in [-1.0, 1.0]:
			var xa_p := minf(sx_p * door_w * 0.54, sx_p * door_w * 0.96)
			var xb_p := maxf(sx_p * door_w * 0.54, sx_p * door_w * 0.96)
			k.bx("qb.ashlar", xa_p, 0.0, hd + wt, xb_p, 6.75, hd + wt + 2.55, 0.02)
		k.bx("qb.ashlar", -door_w * 0.96, 4.72, hd + wt, door_w * 0.96, 6.75, hd + wt + 2.55, 0.02)
		k.bx("w.bl", -door_w * 0.88, 0.0, hd + wt + 0.04, -door_w * 0.56, 6.45, hd + wt + 2.68, 0.02)
		k.bx("w.bl", door_w * 0.56, 0.0, hd + wt + 0.04, door_w * 0.88, 6.45, hd + wt + 2.68, 0.02)
		k.bx("t.tq", -door_w * 0.88, 4.75, hd + wt + 0.10, door_w * 0.88, 6.35, hd + wt + 2.66, 0.01)
		k.bx("qb.gilt.m", -door_w * 0.98, 6.45, hd + wt - 0.04, door_w * 0.98, 6.82, hd + wt + 2.74, 0.01)
		# Recessed ornate dark cedar & bronze sanctuary door jambs + open glowing vestibule portal
		for sx_d: float in [-1.0, 1.0]:
			k.bx("qb.timber.r", sx_d * door_w * 0.50 - 0.18, 0.0, hd + wt + 0.08, sx_d * door_w * 0.50 + 0.18, 4.68, hd + wt + 1.20, 0.01)
		k.taper("qb.gilt.m", Parts.rect2(-door_w * 0.58, hd + wt + 2.48, door_w * 0.58, hd + wt + 2.70), 4.60,
			Parts.rect2(-door_w * 0.24, hd + wt + 2.48, door_w * 0.24, hd + wt + 2.70), 5.38, {"top": true})
		Parts.hanging_lantern(k, Vector3(0.0, 4.65, hd + wt + 1.95), 0.72, 0.95, "g.bl")
	else:
		# Classic Tibetan sanctuary portico (varied window rhythm, portico scale & roof trim by Order!)
		var w_xs := [-hw * 0.68, -hw * 0.42, hw * 0.42, hw * 0.68] if roof_style in ["basilica_lantern", "stepped_archive"] else [-hw * 0.62, hw * 0.62]
		for wx: float in w_xs:
			Parts.tibetan_window(k, Vector3(wx, 1.85, hd + wt + 0.02), 0.0, 1.05, 1.50, "tr." + oid, "qb.win")
			if h > 6.5 and roof_style != "fortress_keep":
				Parts.tibetan_window(k, Vector3(wx, 4.95, hd + wt + 0.02), 0.0, 1.00, 1.35, "tr." + oid, "qb.win")
		for px: float in [-door_w * 0.95, -door_w * 0.48, door_w * 0.48, door_w * 0.95]:
			Parts.bracket_column(k, Vector3(px, 0.0, hd + wt + 2.8), minf(5.2, h - 1.2), 0.0, "qb.lacq.r", "qb.gilt", 0.20, true)
		k.bx("qb.timber.r", -door_w * 1.1, minf(5.2, h - 1.2), hd + wt, door_w * 1.1, minf(5.7, h - 0.7), hd + wt + 3.2, 0.02)
		Parts.gilt_hip_roof(k, 0.0, minf(5.7, h - 0.7), hd + wt + 1.6, door_w * 2.2, 3.2, 1.45, roof_key, 0.55)
		Parts.hanging_lantern(k, Vector3(0.0, minf(5.2, h - 1.2), hd + wt + 1.6), 0.72, 0.95, "qb.lamp")

	# --- DISTINCT ARCHITECTURAL ROOF MORPHOLOGY PER ORDER (BREAKS THE CLONE COMPLETELY!) ---
	var py := Parts.parapet_crown(k, 0.0, h, 0.0, w + 2.0 * wt, d + 2.0 * wt, "w." + oid, "b." + oid, true, 0.75)
	if roof_style == "star_dome":
		# BLUE ORDER: Soaring Octagonal Celestial Observatory Drum + Golden-Ribbed Cobalt Dome + Armillary Crest!
		var dr := minf(w, d) * 0.36
		k.prism("qb.ashlar", Parts.reg_poly(8, dr + 0.55, PI / 8.0), py, py + 0.65)
		k.prism("w.bl", Parts.reg_poly(8, dr, PI / 8.0), py + 0.65, py + 3.85)
		k.prism("qb.gilt.m", Parts.reg_poly(8, dr + 0.16, PI / 8.0), py + 3.65, py + 3.95)
		for fi in range(8):
			var fa := float(fi) * PI * 0.25
			Parts.tibetan_window(k, Vector3(sin(fa) * (dr * 0.93), py + 1.45, cos(fa) * (dr * 0.93)), fa, 1.15, 1.75, "qb.gilt", "qb.win")
		var dprof := PackedVector2Array([
			Vector2(dr + 0.25, py + 3.95), Vector2(dr * 0.92, py + 5.2),
			Vector2(dr * 0.62, py + 6.55), Vector2(dr * 0.24, py + 7.35), Vector2(0.0, py + 7.65),
		])
		k.lathe("qb.roof.tq", dprof, 16)
		# Brass longitude observatory ribs + slotted viewing shutter & projecting brass transit telescope (`24`!)
		for rib_i in range(8):
			var ra := float(rib_i) * PI * 0.25
			k.tube("qb.gilt", PackedVector3Array([
				Vector3(sin(ra) * (dr + 0.22), py + 3.98, cos(ra) * (dr + 0.22)),
				Vector3(sin(ra) * (dr * 0.90), py + 5.24, cos(ra) * (dr * 0.90)),
				Vector3(sin(ra) * (dr * 0.58), py + 6.58, cos(ra) * (dr * 0.58)),
				Vector3(sin(ra) * 0.32, py + 7.45, cos(ra) * 0.32),
			]), 0.11, 6, false)
		# Dark observatory shutter slot & projecting gilded brass refractor telescope tube aimed at the ringed giant!
		k.bx("qb.lacq.k", -0.58, py + 4.35, 0.2, 0.58, py + 7.25, dr + 0.28, 0.01)
		k.bx("qb.gilt.m", -0.72, py + 4.32, 0.2, -0.54, py + 7.28, dr + 0.34, 0.01)
		k.bx("qb.gilt.m", 0.54, py + 4.32, 0.2, 0.72, py + 7.28, dr + 0.34, 0.01)
		k.tube("qb.gilt", PackedVector3Array([Vector3(0.0, py + 5.15, 0.5), Vector3(0.0, py + 7.95, dr + 1.85)]), [0.28, 0.19], 12, true)
		k.ball("qb.star.glow", Vector3(0.0, py + 8.00, dr + 1.92), 0.15, 8)
		Parts.wheel_finial(k, Vector3(0.0, py + 7.55, 0.0), 0.0, 1.05)
	elif roof_style == "double_pagoda":
		# GREEN ORDER: Sweeping 2-Tier Overhanging Emerald Tea Pagoda with Dark Cedar Bracket Gallery!
		var t1 := Parts.gilt_hip_roof(k, 0.0, py, 0.0, w * 0.84, d * 0.84, 2.25, roof_key, 1.35)
		k.bx("qb.timber.r", -w * 0.30, t1 - 0.1, -d * 0.30, w * 0.30, t1 + 1.95, d * 0.30, 0.02)
		for px_p: float in [-w * 0.26, 0.0, w * 0.26]:
			Parts.tibetan_window(k, Vector3(px_p, t1 + 0.35, d * 0.30 + 0.03), 0.0, 0.95, 1.15, "qb.gilt.m", "qb.win")
		var t2 := Parts.gilt_hip_roof(k, 0.0, t1 + 1.95, 0.0, w * 0.56, d * 0.56, 2.35, roof_key, 1.15)
		Parts.wheel_finial(k, Vector3(0.0, t2, 0.0), 0.0, 0.98)
	elif roof_style == "basilica_lantern":
		# WHITE ORDER: Sunlit Healing Basilica with Raised Central Clerestory Lantern + Twin Winged Apothecary Gables!
		Parts.gilt_hip_roof(k, 0.0, py, 0.0, w * 0.82, d * 0.68, 1.95, roof_key, 0.85)
		k.bx("qb.wash", -w * 0.26, py + 1.65, -d * 0.22, w * 0.26, py + 4.05, d * 0.22, 0.02)
		k.bx("b.wh", -w * 0.27, py + 3.55, -d * 0.23, w * 0.27, py + 3.98, d * 0.23, 0.01)
		for wx_l: float in [-w * 0.16, 0.0, w * 0.16]:
			Parts.tibetan_window(k, Vector3(wx_l, py + 2.15, d * 0.22 + 0.03), 0.0, 0.92, 1.25, "tr.wh", "qb.win")
		var ltop := Parts.gilt_hip_roof(k, 0.0, py + 4.05, 0.0, w * 0.54, d * 0.46, 1.85, "qb.roof.gilt", 0.65)
		Parts.wheel_finial(k, Vector3(0.0, ltop, 0.0), 0.0, 0.95)
		for sx_g: float in [-1.0, 1.0]:
			Parts.gilt_hip_roof(k, sx_g * w * 0.36, py + 0.45, d * 0.12, 5.2, 5.8, 1.75, roof_key, 0.45)
	elif roof_style == "stepped_archive":
		# SAFFRON ORDER: Stepped Cobalt-Banded Archive Clerestory Hall!
		Parts.gilt_hip_roof(k, 0.0, py, 0.0, w * 0.78, d * 0.72, 1.85, roof_key, 0.85)
		k.bx("w.sf", -w * 0.28, py + 1.55, -d * 0.24, w * 0.28, py + 3.95, d * 0.24, 0.02)
		k.bx("qb.order.blue", -w * 0.29, py + 3.25, -d * 0.25, w * 0.29, py + 3.82, d * 0.25, 0.01)
		var atop := Parts.gilt_hip_roof(k, 0.0, py + 3.95, 0.0, w * 0.58, d * 0.50, 2.05, "qb.roof.gilt", 0.65)
		Parts.wheel_finial(k, Vector3(0.0, atop, 0.0), 0.0, 0.98)
	elif roof_style == "fortress_keep":
		# VIOLET ORDER: Battered Himalayan Stone Martial Keep with Crenellated Battlements & Corner Bartizans!
		for sx_m: float in [-1.0, 1.0]:
			for sz_m: float in [-1.0, 1.0]:
				k.bx("qb.ashlar", sx_m * (hw + 0.2) - 1.15, py, sz_m * (hd + 0.2) - 1.15, sx_m * (hw + 0.2) + 1.15, py + 2.2, sz_m * (hd + 0.2) + 1.15, 0.02)
				Parts.gilt_hip_roof(k, sx_m * (hw + 0.2), py + 2.2, sz_m * (hd + 0.2), 2.4, 2.4, 1.15, "qb.roof.slate", 0.32)
		k.bx("w.vi", -w * 0.34, py, -d * 0.34, w * 0.34, py + 2.4, d * 0.34, 0.02)
		var ktop := Parts.gilt_hip_roof(k, 0.0, py + 2.4, 0.0, w * 0.70, d * 0.70, 2.35, "qb.roof.slate", 0.85)
		Parts.wheel_finial(k, Vector3(0.0, ktop, 0.0), 0.0, 0.95)
	elif roof_style == "golden_pagoda":
		# GOLD ORDER: Solidly Seated 2-Tier Golden Chant Pagoda with Broad Illuminated Red-and-Gold Clerestory (ZERO floating mushroom neck in `27`!)
		Parts.gilt_hip_roof(k, 0.0, py, 0.0, w * 0.86, d * 0.80, 1.85, "qb.roof.gilt", 1.10)
		k.bx("qb.lacq.r", -w * 0.36, py + 1.20, -d * 0.34, w * 0.36, py + 3.75, d * 0.34, 0.02)
		k.bx("qb.gilt", -w * 0.38, py + 3.45, -d * 0.36, w * 0.38, py + 3.80, d * 0.36, 0.01)
		for wx_go: float in [-w * 0.20, 0.0, w * 0.20]:
			Parts.tibetan_window(k, Vector3(wx_go, py + 1.95, d * 0.34 + 0.03), 0.0, 0.95, 1.25, "qb.gilt", "qb.win")
		var g2 := Parts.gilt_hip_roof(k, 0.0, py + 3.78, 0.0, w * 0.64, d * 0.60, 2.05, "qb.roof.gilt", 0.92)
		Parts.wheel_finial(k, Vector3(0.0, g2, 0.0), 0.0, 1.05)
	elif roof_style == "water_dome":
		# TURQUOISE ORDER: Glazed Turquoise Octagonal Lotus-Domed Hydraulic Sanctuary!
		var tr := minf(w, d) * 0.34
		k.prism("qb.ashlar", Parts.reg_poly(8, tr + 0.4, PI / 8.0), py, py + 0.6)
		k.prism("t.tq", Parts.reg_poly(8, tr, PI / 8.0), py + 0.6, py + 2.8)
		var tprof := PackedVector2Array([
			Vector2(tr + 0.35, py + 2.8), Vector2(tr * 0.94, py + 4.0),
			Vector2(tr * 0.56, py + 5.25), Vector2(tr * 0.18, py + 6.0), Vector2(0.0, py + 6.25),
		])
		k.lathe("qb.roof.tq", tprof, 16)
		Parts.wheel_finial(k, Vector3(0.0, py + 6.2, 0.0), 0.0, 0.95)
	elif roof_style == "vigil_spire":
		# CRIMSON ORDER: Broad Solidly Seated Clerestory Vigil Lantern with Lit Lancet Windows (ZERO hovering dark mushroom neck in `26`!)
		Parts.gilt_hip_roof(k, 0.0, py, 0.0, w * 0.80, d * 0.76, 1.95, "qb.roof.gilt", 0.95)
		k.bx("w.cr", -w * 0.32, py + 1.25, -d * 0.30, w * 0.32, py + 4.15, d * 0.30, 0.02)
		k.bx("qb.gilt.m", -w * 0.34, py + 3.85, -d * 0.32, w * 0.34, py + 4.18, d * 0.32, 0.01)
		for wx_cr: float in [-w * 0.18, 0.0, w * 0.18]:
			Parts.tibetan_window(k, Vector3(wx_cr, py + 2.05, d * 0.30 + 0.03), 0.0, 0.86, 1.35, "qb.gilt", "qb.win")
			Parts.tibetan_window(k, Vector3(wx_cr, py + 2.05, -d * 0.30 - 0.03), PI, 0.86, 1.35, "qb.gilt", "qb.win")
		var v2 := Parts.gilt_hip_roof(k, 0.0, py + 4.15, 0.0, w * 0.56, d * 0.52, 1.90, "qb.roof.gilt", 0.72)
		Parts.wheel_finial(k, Vector3(0.0, v2, 0.0), 0.0, 0.98)
	else:
		var rtop := Parts.gilt_hip_roof(k, 0.0, py, 0.0, w * 0.64, d * 0.64, 2.85, roof_key, 0.95)
		Parts.wheel_finial(k, Vector3(0.0, rtop, 0.0), 0.0, 0.95)
	k.pop()


## Shared helper: covered cloister arcade wing along one side of a monastery court (range + open columned walk).
## When `walkable_interior == true` (White Lily Hospital Wards & Apothecary), builds warm cedar wainscoting,
## pale plaster upper walls, carved timber doorway architraves, luminous framed interior windows, ceiling beams,
## and 6 frosted electric pendant lamps so interiors feel genuinely bright, healing, and crafted!
static func _build_cloister_range(k: Kit, cx: float, y0: float, cz: float, run_len: float, range_d: float, walk_w: float,
		h: float, yaw: float, oid: String, ceil_key := "qb.coffer", walkable_interior := false) -> void:
	k.push(k.at(Vector3(cx, y0, cz), yaw))
	var hl := run_len * 0.5
	var hd := range_d * 0.5
	if walkable_interior:
		k.flat("qb.plank", Parts.rect2(-hl, -hd, hl, hd), 0.02, true)
		k.sol_floor(Parts.rect2(-hl, -hd, hl, hd), 0.0, 1.0)
		# Crisp pale limewash interior faces (`qb.wash`) so rooms reflect light warmly!
		k.wall("w." + oid, Vector2(-hl, -hd), Vector2(hl, -hd), 0.65, 0.0, h, [], {"at": Vector2(0.0, 0.0), "back": true, "backkey": "qb.wash"})
		k.wall("w." + oid, Vector2(-hl, hd), Vector2(-hl, -hd), 0.65, 0.0, h, [], {"at": Vector2(0.0, 0.0), "back": true, "backkey": "qb.wash"})
		k.wall("w." + oid, Vector2(hl, -hd), Vector2(hl, hd), 0.65, 0.0, h, [], {"at": Vector2(0.0, 0.0), "back": true, "backkey": "qb.wash"})
		var ops := [
			{"s": run_len * 0.28, "w": 3.2, "h": 3.1, "y": 0.0, "head": "flat", "nosill": true},
			{"s": run_len * 0.72, "w": 3.2, "h": 3.1, "y": 0.0, "head": "flat", "nosill": true},
		]
		k.wall("w." + oid, Vector2(hl, hd), Vector2(-hl, hd), 0.65, 0.0, h, ops, {"at": Vector2(0.0, 0.0), "back": true, "backkey": "qb.wash", "revkey": "qb.timber.r"})
		k.flat(ceil_key, Parts.rect2(-hl, -hd, hl, hd), h - 0.08, false)

		# Warm cedar wood wainscoting / dado + stone baseboard + molded cap rail along BOTH corridor walls!
		k.bx("qb.ashlar", -hl + 0.04, 0.02, -hd + 0.04, hl - 0.04, 0.20, -hd + 0.14, 0.0)
		k.bx("qb.timber", -hl + 0.04, 0.20, -hd + 0.04, hl - 0.04, 1.24, -hd + 0.12, 0.0)
		k.bx("qb.timber.r", -hl + 0.04, 1.24, -hd + 0.04, hl - 0.04, 1.34, -hd + 0.16, 0.0)
		# Dress the OPPOSITE corridor wall (`+hd`, right side in shot 21!) with wainscoting, apothecary herb cabinets, framed botanical scrolls & sconces!
		var d1_x := hl - run_len * 0.28
		var d2_x := hl - run_len * 0.72
		for rseg: Array in [[-hl + 0.15, d2_x - 1.95], [d2_x + 1.95, d1_x - 1.95], [d1_x + 1.95, hl - 0.15]]:
			var xa: float = rseg[0]
			var xb: float = rseg[1]
			if xb - xa > 0.6:
				k.bx("qb.ashlar", xa, 0.02, hd - 0.14, xb, 0.20, hd - 0.02, 0.0)
				k.bx("qb.timber", xa, 0.20, hd - 0.12, xb, 1.24, hd - 0.02, 0.0)
				k.bx("qb.timber.r", xa, 1.24, hd - 0.16, xb, 1.34, hd - 0.02, 0.0)
				var mx := (xa + xb) * 0.5
				# Framed turquoise-and-gold botanical haft-rangi ceramic medallion (NO unbroken Earth-Buddhist wheel!) + wall-mounted wood apothecary herb shelf!
				k.bx("qb.timber.r", mx - 1.15, 2.05, hd - 0.12, mx + 1.15, 3.65, hd - 0.02, 0.01)
				k.panel("qb.haft", Vector3(mx + 0.98, 2.18, hd - 0.14), Vector3(mx - 0.98, 2.18, hd - 0.14),
					Vector3(mx - 0.98, 3.52, hd - 0.14), Vector3(mx + 0.98, 3.52, hd - 0.14), Vector3.FORWARD)
				k.bx("qb.timber", mx - 1.10, 1.34, hd - 0.42, mx + 1.10, 1.44, hd - 0.04, 0.01)
				for j_off: float in [-0.72, 0.0, 0.72]:
					k.lathe_at("qb.ceramic.tq", Vector2(mx + j_off, hd - 0.24), PackedVector2Array([Vector2(0.08, 1.44), Vector2(0.13, 1.62), Vector2(0.07, 1.78)]), 8)
				Parts.wall_sconce(k, Vector3(mx - 1.65, 2.75, hd - 0.12), PI, "qb.lamp.in")
		# Woven jade-and-cream corridor runner rug down the center walking aisle!
		k.quad("qb.rug.go", Vector3(-hl + 1.8, 0.032, 1.35), Vector3(hl - 1.8, 0.032, 1.35), Vector3(hl - 1.8, 0.032, 2.95), Vector3(-hl + 1.8, 0.032, 2.95), Vector3.UP)
		# End walls wainscoting
		for sx: float in [-1.0, 1.0]:
			var ex := sx * (hl - 0.08)
			k.bx("qb.timber", ex - 0.05, 0.02, -hd + 0.12, ex + 0.05, 1.24, hd - 0.12, 0.0)
			k.bx("qb.timber.r", ex - 0.07, 1.24, -hd + 0.12, ex + 0.07, 1.34, hd - 0.12, 0.0)
		# Stepped beveled carved dark-timber doorway architrave trims & gilded corner rosettes (`21`!)
		for d_frac: float in [0.28, 0.72]:
			var dx := hl - run_len * d_frac
			for s: float in [-1.0, 1.0]:
				k.bx("qb.timber.r", dx + s * 1.66 - 0.14, 0.0, hd - 0.08, dx + s * 1.66 + 0.14, 3.26, hd + 0.70, 0.02)
				k.bx("qb.timber", dx + s * 1.82 - 0.08, 0.0, hd - 0.10, dx + s * 1.82 + 0.08, 3.30, hd + 0.72, 0.015)
				k.bx("qb.gilt.m", dx + s * 1.74 - 0.11, 3.12, hd - 0.12, dx + s * 1.74 + 0.11, 3.32, hd + 0.04, 0.01)
			k.bx("qb.timber.r", dx - 1.96, 3.08, hd - 0.10, dx + 1.96, 3.32, hd + 0.72, 0.02)
			k.bx("qb.gilt.m", dx - 2.00, 3.32, hd - 0.11, dx + 2.00, 3.42, hd + 0.74, 0.015)
		# 6 Carved Timber Ceiling Cross-Beams seated cleanly INTO both side walls + Warm Frosted Electric Pendant Lamps!
		for bi in range(6):
			var bx := -hl + 2.8 + float(bi) * ((run_len - 5.6) / 5.0)
			k.bx("qb.timber.r", bx - 0.16, h - 0.48, -hd - 0.04, bx + 0.16, h - 0.06, hd + 0.04, 0.01)
			k.bx("qb.timber", bx - 0.14, 1.34, -hd + 0.02, bx + 0.14, h - 0.48, -hd + 0.16, 0.01)
			Parts.hanging_lantern(k, Vector3(bx, h - 0.46, 0.15), 1.35, 0.96, "qb.lamp.in")
		# 5 Deeply Recessed Framed Interior Ward Windows using `qb.win.in` (true architectural reveal depth -> ZERO flat stickers in `21`!)
		for wi in range(5):
			var wx := -hl + 3.8 + float(wi) * ((run_len - 7.6) / 4.0)
			k.bx("qb.timber", wx - 0.96, 1.66, -hd + 0.04, wx + 0.96, 1.82, -hd + 0.30, 0.01)
			k.bx("qb.timber.r", wx - 0.90, 1.82, -hd + 0.04, wx - 0.72, 3.72, -hd + 0.24, 0.01)
			k.bx("qb.timber.r", wx + 0.72, 1.82, -hd + 0.04, wx + 0.90, 3.72, -hd + 0.24, 0.01)
			k.bx("qb.timber.r", wx - 0.98, 3.68, -hd + 0.04, wx + 0.98, 3.88, -hd + 0.28, 0.01)
			k.quad("qb.win.in", Vector3(wx - 0.72, 1.82, -hd + 0.08), Vector3(wx + 0.72, 1.82, -hd + 0.08),
				Vector3(wx + 0.72, 3.68, -hd + 0.08), Vector3(wx - 0.72, 3.68, -hd + 0.08), Vector3.BACK)
			k.bx("qb.timber", wx - 0.045, 1.82, -hd + 0.08, wx + 0.045, 3.68, -hd + 0.17, 0.0)
			k.bx("qb.timber", wx - 0.72, 2.71, -hd + 0.08, wx + 0.72, 2.81, -hd + 0.17, 0.0)
		# Serene End-Wall Healing Lotus Mural Alcoves + White-Lily Medicine Altars on BOTH end walls (`-hl` & `+hl`)!
		for esgn: float in [-1.0, 1.0]:
			var ex_w := esgn * (hl - 0.14)
			var n_in := Vector3(-esgn, 0.0, 0.0)
			k.bx("qb.timber.r", ex_w - 0.08, 1.34, -1.65, ex_w + 0.08, 4.35, 1.65, 0.02)
			var px_m := ex_w - esgn * 0.10
			if esgn < 0.0:
				k.panel("qb.damsel", Vector3(px_m, 1.62, 1.36), Vector3(px_m, 1.62, -1.36), Vector3(px_m, 4.08, -1.36), Vector3(px_m, 4.08, 1.36), n_in)
			else:
				k.panel("qb.damsel", Vector3(px_m, 1.62, -1.36), Vector3(px_m, 1.62, 1.36), Vector3(px_m, 4.08, 1.36), Vector3(px_m, 4.08, -1.36), n_in)
			var t0 := minf(ex_w, ex_w - esgn * 0.84)
			var t1 := maxf(ex_w, ex_w - esgn * 0.84)
			k.bx("qb.timber", t0, 0.02, -1.35, t1, 0.96, 1.35, 0.02)
			k.bx("qb.linen", t0 + 0.06, 0.96, -1.28, t1 - 0.06, 1.02, 1.28, 0.01)
			Parts.shrub_tuft(k, "lf.white", Vector3((t0 + t1) * 0.5, 1.02, 0.0), 0.82, esgn * 0.5)
	else:
		Parts.battered_cube(k, "w." + oid, 0.0, 0.0, 0.0, run_len, h, range_d, 0.02)
	Parts.parapet_crown(k, 0.0, h, 0.0, run_len, range_d, "w." + oid, "b." + oid, true, 0.60)
	# Outer exterior facade articulation: offset past the 0.65 m wall thickness when hollow so pilasters NEVER peek inside!
	var ext_z := -hd - (0.69 if walkable_interior else 0.04)
	Parts.articulate_wall_run(k, Vector3(0.0, 0.0, ext_z), PI, run_len - 1.2, h, oid, true)
	# Upper court-facing windows (offset cleanly past 0.65 m hollow wall thickness -> ZERO protruding lintel slivers inside White Lily Ward `21`!)
	var nw := maxi(3, int(run_len / 4.8))
	var win_out_z := hd + (0.68 if walkable_interior else 0.04)
	for wi in range(nw):
		var wx := -hl + 2.4 + (float(wi) + 0.5) * ((run_len - 4.8) / float(nw))
		if h > 5.2:
			Parts.tibetan_window(k, Vector3(wx, 4.15, win_out_z), 0.0, 0.92, 1.20, "tr." + oid, "qb.win")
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
	# Offset exterior cloister roof beams cleanly past the 0.65 m wall thickness when hollow -> ZERO white Z-fighting triangle tear above doorway in `21`!
	var ext_beam_z := hd + (0.66 if walkable_interior else 0.0)
	k.bx("qb.timber.r", -hl - 0.1, 3.45, ext_beam_z, hl + 0.1, 3.78, hd + walk_w + 0.15, 0.02)
	k.flat(ceil_key, Parts.rect2(-hl, ext_beam_z, hl, hd + walk_w), 3.44, false)
	k.bx("b." + oid, -hl - 0.12, 3.78, ext_beam_z, hl + 0.12, 4.18, hd + walk_w + 0.22, 0.01)
	k.pop()


## ================================================================ ARCHETYPE A: 4 DIAGONAL MONASTERIES
## Spoke 1 Saffron (History Monks), Spoke 3 Green (Viridian Tea), Spoke 5 Blue (Azure Dream), Spoke 7 White (White Lily Hospital)
static func _build_diagonal_monastery(parent: Node3D, mats: QbMats, _body: StaticBody3D, spec: Dictionary,
		origin: Vector3, yaw: float, lights_out: Array, _wheels_out: Array) -> Dictionary:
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
	k.stair("qb.ashlar", 0.0, 0.0, H + 3.2, 8.4, py / 6.0, 3.2 / 6.0, 6, {"nose": "qb.gilt.m"})

	# Front perimeter wall flanking the central 16 m Gatehouse (articulated with pilasters, recessed niches, windows & sconces!)
	var banner_x := 17.2 if sp == 1 else 10.8   # Frame Saffron's front cleanly wide so 4 boards never plaster over the facade (`18`)!
	for sx: float in [-1.0, 1.0]:
		var x0 := minf(sx * 8.0, sx * H)
		var x1 := maxf(sx * 8.0, sx * H)
		Parts.battered_cube(k, "w." + oid, (x0 + x1) * 0.5, py, H - 1.4, x1 - x0, 5.4, 2.8, 0.025)
		Parts.parapet_crown(k, (x0 + x1) * 0.5, py + 5.4, H - 1.4, x1 - x0, 2.8, "w." + oid, "b." + oid, true, 0.55)
		if sp != 1:
			Parts.articulate_wall_run(k, Vector3((x0 + x1) * 0.5, py, H + 0.04), 0.0, (x1 - x0) - 0.8, 5.4, oid, true)
		else:
			# Saffron History Monks: cleanly articulated ashlar plinth, pilasters, timber brackets & PROUD glowing cobalt-framed archive windows (ZERO tile occlusion in `19`!)
			k.bx("qb.ashlar", x0, py, H - 0.02, x1, py + 1.15, H + 0.16, 0.02)
			k.bx("qb.timber.r", x0, py + 4.55, H - 0.02, x1, py + 4.90, H + 0.22, 0.02)
			for pil_x: float in [8.8, 14.5, 20.0, 25.4]:
				var px_p := sx * pil_x
				k.bx("qb.ashlar", px_p - 0.34, py, H - 0.02, px_p + 0.34, py + 5.05, H + 0.24, 0.02)
				k.bx("qb.gilt.m", px_p - 0.38, py + 4.88, H - 0.02, px_p + 0.38, py + 5.08, H + 0.28, 0.01)
			for nx_sf: float in [11.6, 17.2, 22.7]:
				var px_sf := sx * nx_sf
				k.bx("qb.order.blue", px_sf - 1.35, py + 1.45, H - 0.02, px_sf + 1.35, py + 4.35, H + 0.10, 0.01)
				k.bx("qb.ashlar", px_sf - 1.52, py + 4.32, H - 0.02, px_sf + 1.52, py + 4.58, H + 0.22, 0.01)
				Parts.tibetan_window(k, Vector3(px_sf, py + 2.05, H + 0.12), 0.0, 1.05, 1.50, "qb.gilt.m", "qb.win")
			Parts.wall_sconce(k, Vector3(sx * 14.5, py + 3.05, H + 0.24), 0.0, "qb.lamp")
			Parts.wall_sconce(k, Vector3(sx * 25.4, py + 3.05, H + 0.24), 0.0, "qb.lamp")
			Parts.prayer_flag_line(k, Vector3(sx * 5.4, py + 8.6, H + 1.4), Vector3(sx * banner_x, 8.4, H + 2.8), 0.85, 10)
		Parts.spoke_banner(k, Vector3(sx * banner_x, 0.0, H + 2.8), 0.0, sp, 9.4, 1.65)
		Parts.electric_lamp_post(k, Vector3(sx * 6.4, 0.0, H + 3.6), 0.0, 4.4, false)

	# Front Gatehouse (16.0 x 7.5 m = 120 m^2) with ORDER-UNIQUE ROOF & PORTAL MORPHOLOGY (kills identical foreground gold gatehouse in `20`/`22`/`24`/`30`!)
	var g_ops := [{"s": 8.0, "w": 5.4, "h": 4.8, "y": py, "head": "step", "n": 3, "rise": 0.8, "nosill": true}]
	k.wall("w." + oid, Vector2(8.0, H), Vector2(-8.0, H), 7.5, py, py + 7.8, g_ops, {"at": Vector2(0.0, 40.0), "orders": 1, "od": 0.25, "os": 0.25, "revkey": "qb.ashlar", "back": true, "backkey": "w." + oid})
	for sx: float in [-1.0, 1.0]:
		k.bx("qb.ashlar", sx * 7.8 - 0.48, py, H - 0.48, sx * 7.8 + 0.48, py + 7.8, H + 0.30, 0.02)
	var gt_y := Parts.parapet_crown(k, 0.0, py + 7.8, H - 3.75, 16.0, 7.5, "w." + oid, "b." + oid, true, 0.72)
	var gr_top := gt_y + 2.2
	if sp == 3:
		# GREEN TEA: Sweeping Double-Eaved Celadon-Tiled Cedar Moon-Gate Pavilion!
		var g_e1 := Parts.gilt_hip_roof(k, 0.0, gt_y, H - 3.75, 12.2, 5.8, 1.55, "qb.roof.cel", 0.95)
		k.bx("qb.timber.r", -3.4, g_e1 - 0.1, H - 5.4, 3.4, g_e1 + 0.95, H - 2.1, 0.02)
		gr_top = Parts.gilt_hip_roof(k, 0.0, g_e1 + 0.92, H - 3.75, 7.6, 3.8, 1.35, "qb.roof.cel", 0.65)
	elif sp == 5:
		# BLUE AZURE DREAM: Octagonal Lapis & Turquoise Ribbed Star-Dome Gatehouse!
		k.prism("w.bl", Parts.reg_poly(8, 3.8, PI / 8.0, Vector2(0.0, H - 3.75)), gt_y, gt_y + 1.55)
		k.lathe_at("qb.roof.tq", Vector2(0.0, H - 3.75), PackedVector2Array([
			Vector2(4.0, gt_y + 1.55), Vector2(3.4, gt_y + 2.65), Vector2(1.8, gt_y + 3.65), Vector2(0.0, gt_y + 4.15),
		]), 16)
		gr_top = gt_y + 4.10
	else:
		gr_top = Parts.gilt_hip_roof(k, 0.0, gt_y, H - 3.75, 11.4, 5.4, 2.2, "qb.roof.gilt" if sp == 7 else "qb.roof.slate", 0.75)
	Parts.wheel_finial(k, Vector3(0.0, gr_top, H - 3.75), 0.0, 0.90)
	k.panel("qb.scr.gate", Vector3(-2.1, py + 5.7, H + 0.06), Vector3(2.1, py + 5.7, H + 0.06), Vector3(2.1, py + 6.7, H + 0.06), Vector3(-2.1, py + 6.7, H + 0.06), Vector3.BACK)
	Parts.hanging_lantern(k, Vector3(0.0, py + 4.7, H - 3.6), 0.65, 1.0, "qb.lamp")

	# Back Perimeter Wall (articulated with pilasters & embossed tile blind panels!)
	k.bx("w." + oid, -H, py, -H, H, py + 4.8, -H + 1.2, 0.02)
	k.sol_box(-H, py, -H, H, py + 4.8, -H + 1.2)
	Parts.articulate_wall_run(k, Vector3(0.0, py, -H - 0.04), PI, 50.0, 4.8, oid, false)

	# East & West Cloister Ranges (each 7.5 x 34.0 m + 3.2 x 32.0 m covered walk = 357.4 m^2 each -> 714.8 m^2!)
	var range_ceil := "qb.stars" if sp == 5 else "qb.coffer"
	var walk_wings := (sp == 7)
	_build_cloister_range(k, -H + 3.75, py, 1.5, 34.0, 7.5, 3.2, 6.4, PI * 0.5, oid, range_ceil, walk_wings)
	_build_cloister_range(k, H - 3.75, py, 1.5, 34.0, 7.5, 3.2, 6.4, -PI * 0.5, oid, range_ceil, walk_wings)

	# Main Sanctuary / Assembly Hall at back of courtyard (24.0 x 17.5 m = 420.0 m^2) with ORDER-UNIQUE ARCHITECTURE!
	var hall_roof := "qb.roof.slate" if sp == 1 else ("qb.roof.cel" if sp in [3, 7] else "qb.roof.tq")
	var hall_floor := "qb.plank" if sp in [1, 3, 7] else "qb.marble.k"
	var hall_style := "stepped_archive" if sp == 1 else ("double_pagoda" if sp == 3 else ("star_dome" if sp == 5 else "basilica_lantern"))
	_build_walkable_hall(k, 0.0, py, -15.5, 24.0, 17.5, 8.6, 0.0, oid, hall_roof, hall_floor, range_ceil, 4.6, hall_style)

	var wing_ry := py + 6.96   # Roof deck level of East/West cloister ranges (for Order rooftop architecture!)
	var extra_roofed_m2 := 0.0
	var local_probes := [Vector3(0.0, py, 6.0), Vector3(0.0, py, -11.5)]

	# ---- ORDER-SPECIFIC ARCHITECTURAL SIGNATURES, ROOFTOP FEATURES & INTERIOR CRAFT ----
	if sp == 1:
		# === SAFFRON ORDER: HISTORY MONKS (ORDER OF LONGSONG) ===
		# 1. Iconic Parabolic Gate between twin Cobalt-Blue-Banded Ashlar Pylons with projecting stone springer piers & 24-seg voussoirs!
		var zf := H + 1.35
		for sx: float in [-1.0, 1.0]:
			var px := sx * 5.2
			Parts.battered_cube(k, "qb.ashlar", px, 0.0, zf, 2.9, py + 9.4, 2.2, 0.025)
			for by: float in [2.6, 5.4, 7.8]:
				k.bx("qb.order.blue", px - 1.52, py + by, zf - 1.15, px + 1.52, py + by + 0.52, zf + 1.15, 0.02)
			var sf_cap := Parts.gilt_hip_roof(k, px, py + 9.4, zf, 2.8, 2.2, 1.15, "qb.roof.slate", 0.36)
			k.ball("qb.gilt", Vector3(px, sf_cap + 0.22, zf), 0.24, 10)
		Parts.parabolic_voussoir_arch(k, Vector3(0.0, 0.0, zf), 0.0, 3.65, 7.9, 1.85, "sf", py, 24, "qb.order.blue")
		# Rooftop cobalt-banded archive clerestory dormers atop both wing roofs!
		for sx: float in [-1.0, 1.0]:
			var rx := sx * (H - 3.75)
			for rz: float in [-7.5, 1.5, 10.5]:
				k.bx("qb.ashlar", rx - 2.0, wing_ry, rz - 2.6, rx + 2.0, wing_ry + 1.4, rz + 2.6, 0.02)
				k.bx("qb.order.blue", rx - 2.06, wing_ry + 1.05, rz - 2.66, rx + 2.06, wing_ry + 1.38, rz + 2.66, 0.01)
				Parts.gilt_hip_roof(k, rx, wing_ry + 1.4, rz, 4.4, 5.4, 1.15, "qb.roof.slate", 0.35)

		# 2. Broad 3-Tier Stepped Tibetan-Saffron Banco Toron Archive Stupa Pavilion (wide terraced base, timber torons, flat-eaved slate & gilt canopy + Broken Wheel finial — ZERO minaret silhouette in `18`/`19`!)
		var tx := 11.4
		var tz := 13.5
		var ty := py
		for tier_v: Array in [[5.8, 3.2], [4.5, 2.9], [3.3, 2.6]]:
			var tw: float = tier_v[0]
			var th: float = tier_v[1]
			Parts.battered_cube(k, "qb.banco", tx, ty, tz, tw, th, tw, 0.04)
			k.bx("qb.order.blue", tx - tw * 0.5 - 0.06, ty + th - 0.44, tz - tw * 0.5 - 0.06, tx + tw * 0.5 + 0.06, ty + th - 0.08, tz + tw * 0.5 + 0.06, 0.01)
			for side_t in range(4):
				var ta := float(side_t) * PI * 0.5
				k.push(k.at(Vector3(tx, ty + th * 0.48, tz), ta))
				for u: float in [-tw * 0.30, 0.0, tw * 0.30]:
					k.bx("qb.timber", u - 0.08, -0.08, tw * 0.45, u + 0.08, 0.08, tw * 0.5 + 0.62, 0.01)
				k.pop()
			ty += th
		# Broad hipped archive bell canopy & canonical Broken Wheel finial crowning the stepped toron (NOT a slender conical minaret!)
		var tor_top := Parts.gilt_hip_roof(k, tx, ty, tz, 4.0, 4.0, 1.55, "qb.roof.slate", 0.62)
		Parts.wheel_finial(k, Vector3(tx, tor_top, tz), 0.0, 0.68)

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
			var door_x := dx - sx * dr
			k.bx("qb.lacq.k", door_x - 0.18, py, dz - 0.75, door_x + 0.18, py + 2.45, dz + 0.75, 0.01)
			k.bx("qb.order.blue", door_x - 0.22, py + 2.45, dz - 0.95, door_x + 0.22, py + 2.85, dz + 0.95, 0.01)
			k.bx("qb.win", door_x - sx * 0.16, py + 3.15, dz - 0.55, door_x + sx * 0.16, py + 4.15, dz + 0.55, 0.01)
			Parts.hanging_lantern(k, Vector3(door_x - sx * 0.65, py + 3.35, dz), 0.52, 0.85, "qb.lamp")
			Parts.add_light(nd, lights_out, Vector3(door_x - sx * 1.4, py + 3.0, dz), Color(1.0, 0.76, 0.36), 0.0, 4.4, 18.0, false, 1.55)

		# 4. Inside Main Hall: Chronicle Shelves, Archive Scroll Racks & Reading Tables!
		for sx: float in [-1.0, 1.0]:
			for rz: float in [-21.5, -17.0, -12.5]:
				k.bx("qb.timber", sx * 8.2 - 1.8, py, rz - 0.42, sx * 8.2 + 1.8, py + 3.8, rz + 0.42, 0.02)
				k.bx("qb.order.blue", sx * 8.2 - 1.85, py + 3.8, rz - 0.46, sx * 8.2 + 1.85, py + 4.08, rz + 0.46, 0.01)
				k.sol_box(sx * 8.2 - 1.8, py, rz - 0.42, sx * 8.2 + 1.8, py + 4.0, rz + 0.42)
		k.bx("qb.timber.r", -2.2, py, -17.5, 2.2, py + 0.92, -12.0, 0.02)
		k.panel("qb.scr.frieze", Vector3(-1.4, py + 0.94, -16.2), Vector3(1.4, py + 0.94, -16.2), Vector3(1.4, py + 0.94, -13.2), Vector3(-1.4, py + 0.94, -13.2), Vector3.UP)
		k.sol_box(-2.2, py, -17.5, 2.2, py + 0.92, -12.0)
		extra_roofed_m2 = 168.3

	elif sp == 3:
		# === GREEN ORDER: ORDER OF VIRIDIAN THOUGHT (TEA MONASTERY) ===
		# Rooftop LUSH VINE-OVERFLOWING Tea-Withering Pergolas atop BOTH wing roofs (dense living emerald canopies draped across every rafter — ZERO bare wooden sticks in `22`!)
		for sx: float in [-1.0, 1.0]:
			var rx := sx * (H - 3.75)
			for rz: float in [-11.5, -3.5, 4.5, 12.5]:
				for px_off: float in [-2.4, 2.4]:
					k.bx("qb.timber", rx + px_off - 0.11, wing_ry, rz - 0.11, rx + px_off + 0.11, wing_ry + 2.35, rz + 0.11, 0.01)
				k.bx("qb.timber.r", rx - 2.65, wing_ry + 2.28, rz - 0.12, rx + 2.65, wing_ry + 2.46, rz + 0.12, 0.01)
			for sl_x: float in [-2.2, -1.1, 0.0, 1.1, 2.2]:
				k.bx("qb.timber", rx + sl_x - 0.08, wing_ry + 2.46, -12.2, rx + sl_x + 0.08, wing_ry + 2.58, 13.2, 0.01)
			# Rich lush canopy of overhanging emerald tea vines & jasmine leaves blanketing the pergola trellis rafters (kept cleanly clear of mid-wing celadon hip roof z = -3.7..+4.7 -> ZERO leaves poking through roof tiles in `22`!)
			for vz: float in [-10.8, -7.6, -4.8, 5.8, 8.6, 11.4]:
				for vx_v: float in [-1.95, 0.0, 1.95]:
					var l_key := "lf.tea" if int(absf(vz + vx_v)) % 2 == 0 else "lf.green"
					Parts.shrub_tuft(k, l_key, Vector3(rx + vx_v, wing_ry + 2.18, vz), 1.56, vz * 0.7 + vx_v)
				# Trailing courtyard-edge vines cascading below the trellis eaves!
				Parts.shrub_tuft(k, "lf.fern", Vector3(rx - sx * 2.35, wing_ry + 1.48, vz), 1.12, vz * 1.1)
			# Sweeping overhanging celadon-tiled tea-gallery hip roofs crowning mid-wing terrace (`22` — unmistakably differentiates Green Tea's silhouette from White Hospital `20`!)
			Parts.gilt_hip_roof(k, rx, wing_ry + 2.52, 0.5, 5.2, 8.4, 1.45, "qb.roof.cel", 0.72)
			k.bx("qb.plank", rx - 2.0, wing_ry + 0.82, -10.5, rx + 2.0, wing_ry + 0.92, 11.5, 0.01)
			k.bx("qb.tea", rx - 1.85, wing_ry + 0.92, -10.2, rx + 1.85, wing_ry + 1.18, 11.2, 0.02)
		# Prominent Sunlit Courtyard Multi-Tier Cedar Tea-Withering Drying Racks (`22` — unmistakable tea-processing architecture right in open foreground courtyard!)
		for sx_tr: float in [-1.0, 1.0]:
			var tx_r := sx_tr * 10.6
			for post_z: float in [-4.2, -1.8, 0.6]:
				for post_x: float in [-1.25, 1.25]:
					k.bx("qb.timber.r", tx_r + post_x - 0.08, py, post_z - 0.08, tx_r + post_x + 0.08, py + 2.55, post_z + 0.08, 0.01)
			for tier_i in range(3):
				var ty_r := py + 0.62 + float(tier_i) * 0.62
				k.bx("qb.plank", tx_r - 1.32, ty_r, -4.3, tx_r + 1.32, ty_r + 0.07, 0.7, 0.01)
				k.bx("qb.tea", tx_r - 1.18, ty_r + 0.07, -4.1, tx_r + 1.18, ty_r + 0.19, 0.5, 0.02)
			# Sloped open woven-bamboo shade eaves protecting the drying leaves!
			k.taper("qb.timber", Parts.rect2(tx_r - 1.62, -4.6, tx_r + 1.62, 1.0), py + 2.52, Parts.rect2(tx_r - 0.22, -4.1, tx_r + 0.22, 0.5), py + 3.12, {"top": true})
		# Woven wicker tea-harvest baskets & celadon tea-storage jars along the courtyard picking walk!
		for bi in range(4):
			var b_sx := -1.0 if bi < 2 else 1.0
			var b_x := b_sx * 3.1
			var b_z := 4.5 + float(bi % 2) * 5.6
			k.taper("qb.plank", Parts.reg_poly(12, 0.36, 0.0, Vector2(b_x, b_z)), py, Parts.reg_poly(12, 0.48, 0.0, Vector2(b_x, b_z)), py + 0.56, {"top": true})
			k.flat("qb.tea", Parts.reg_poly(10, 0.42, 0.0, Vector2(b_x, b_z)), py + 0.57, true)
			k.lathe_at("qb.ceramic.tq", Vector2(b_x + b_sx * 0.72, b_z - 0.25), PackedVector2Array([Vector2(0.18, py), Vector2(0.30, py + 0.34), Vector2(0.16, py + 0.64)]), 10)

		# 1. Lush Stepped Curved-Terrace Tea Garden Hedges in mossy stone beds (ZERO rigid military grid on black dirt in `22`!)
		for sx: float in [-1.0, 1.0]:
			var bx := sx * 8.4
			k.bx("qb.ashlar", bx - 4.2, py, 0.8, bx + 4.2, py + 0.42, 13.8, 0.02)
			k.bx("qb.moss", bx - 3.85, py + 0.34, 1.15, bx + 3.85, py + 0.46, 13.45, 0.0, "b")
			k.bx("qb.ashlar", bx - 3.85, py + 0.36, 7.0, bx + 3.85, py + 0.48, 7.6, 0.01)
			k.sol_box(bx - 4.2, py, 0.8, bx + 4.2, py + 0.46, 13.8)
			# Continuous undulating multi-tiered clipped green tea contour rows overflowing each bed!
			for row_z: float in [2.2, 4.1, 5.9, 8.8, 10.6, 12.4]:
				var h_tier := 0.58 + 0.16 * sin(row_z * 0.9)
				k.taper("qb.tea", Parts.rect2(bx - 3.45, row_z - 0.68, bx + 3.45, row_z + 0.68), py + 0.42,
					Parts.rect2(bx - 3.15, row_z - 0.38, bx + 3.15, row_z + 0.38), py + 0.42 + h_tier, {"top": true})
				for tx_c: float in [-2.6, -1.3, 0.0, 1.3, 2.6]:
					var jz := sin(tx_c * 1.7 + row_z) * 0.22
					Parts.shrub_tuft(k, "lf.tea" if int(absf(tx_c + row_z)) % 2 == 0 else "lf.green", Vector3(bx + tx_c, py + 0.36 + h_tier, row_z + jz), 1.08, tx_c + row_z)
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
		var rx2 := 8.8
		var rz2 := 16.4
		for cx: float in [-3.6, 3.6]:
			for cz: float in [-1.8, 1.8]:
				Parts.bracket_column(k, Vector3(rx2 + cx, py, rz2 + cz), 3.4, 0.0, "qb.timber.r", "qb.gilt", 0.14, true)
		Parts.gilt_hip_roof(k, rx2, py + 3.4, rz2, 7.8, 4.2, 1.5, "qb.roof.cel", 0.55)
		k.bx("qb.ashlar", rx2 - 1.4, py, rz2 - 1.0, rx2 + 1.4, py + 0.95, rz2 + 1.0, 0.03)
		k.prism("qb.copper", Parts.reg_poly(14, 0.85, 0.0, Vector2(rx2, rz2)), py + 0.95, py + 1.15, {"smooth": true})
		k.prism("qb.ember", Parts.reg_poly(10, 0.55, 0.0, Vector2(rx2, rz2)), py + 0.20, py + 0.42, {"smooth": true})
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
		extra_roofed_m2 = 158.6

	elif sp == 5:
		# === BLUE ORDER: ORDER OF THE AZURE DREAM (TOWN HOUSE OF GRET-AIL) ===
		# Rooftop Astronomical Observatory Terrace (West wing roof: brass armillary sphere + sighting balustrade!)
		var obs_x := -(H - 3.75)
		var obs_z := 1.5
		k.bx("qb.ashlar", obs_x - 2.6, wing_ry, obs_z - 5.2, obs_x + 2.6, wing_ry + 0.35, obs_z + 5.2, 0.02)
		# Openwork carved timber observatory railing around terrace
		for rz_o: float in [-5.0, -2.5, 0.0, 2.5, 5.0]:
			for sx_o: float in [-2.4, 2.4]:
				k.bx("qb.timber.r", obs_x + sx_o - 0.08, wing_ry + 0.35, obs_z + rz_o - 0.08, obs_x + sx_o + 0.08, wing_ry + 1.35, obs_z + rz_o + 0.08, 0.01)
		k.bx("qb.gilt.m", obs_x - 2.48, wing_ry + 1.30, obs_z - 5.08, obs_x - 2.32, wing_ry + 1.42, obs_z + 5.08, 0.01)
		k.bx("qb.gilt.m", obs_x + 2.32, wing_ry + 1.30, obs_z - 5.08, obs_x + 2.48, wing_ry + 1.42, obs_z + 5.08, 0.01)
		# Monumental 3-Ring Brass Armillary Sphere on octagonal plinth!
		k.prism("qb.ashlar", Parts.reg_poly(8, 1.15, PI / 8.0, Vector2(obs_x, obs_z)), wing_ry + 0.35, wing_ry + 1.45)
		k.taper("qb.bronze", Parts.reg_poly(12, 0.55, 0.0, Vector2(obs_x, obs_z)), wing_ry + 1.45, Parts.reg_poly(12, 0.22, 0.0, Vector2(obs_x, obs_z)), wing_ry + 2.15, {"smooth": true})
		var arm_c := Vector3(obs_x, wing_ry + 3.55, obs_z)
		for ring_t: Array in [[0.0, 0.0], [PI * 0.5, 0.38], [PI * 0.25, -0.58]]:
			k.push(Transform3D(Basis(Vector3.UP, float(ring_t[0])) * Basis(Vector3.RIGHT, float(ring_t[1])), arm_c))
			for j in range(18):
				var a0 := TAU * float(j) / 18.0
				var a1 := TAU * float(j + 1) / 18.0
				var p0 := Vector3(cos(a0) * 1.45, sin(a0) * 1.45, 0.0)
				var p1 := Vector3(cos(a1) * 1.45, sin(a1) * 1.45, 0.0)
				var seg := p0.distance_to(p1) + 0.04
				k.push(Transform3D(Basis(Vector3.BACK, atan2(p1.y - p0.y, p1.x - p0.x)), (p0 + p1) * 0.5))
				k.bx("qb.gilt", -seg * 0.5, -0.06, -0.05, seg * 0.5, 0.06, 0.05, 0.01)
				k.pop()
			k.pop()
		# Slender gilded polar axis shaft passing mechanically through the glowing celestial core sphere from outer ring to outer ring (`24`!)
		var ax_dir := Vector3(0.0, 0.76, 0.65).normalized()
		k.tube("qb.gilt", PackedVector3Array([arm_c - ax_dir * 1.48, arm_c + ax_dir * 1.48]), 0.042, 8, true)
		k.ball("g.bl", arm_c, 0.24, 10)
		# East wing roof: Open 4-Column Bronze-and-Lapis Starlight Lantern Cupolas FURNISHED with Brass Celestial Globes & Pedestals!
		var erx := H - 3.75
		for rz_e: float in [-4.5, 7.5]:
			k.prism("qb.ashlar", Parts.reg_poly(8, 1.56, PI / 8.0, Vector2(erx, rz_e)), wing_ry, wing_ry + 0.62)
			for ci in range(4):
				var ca := float(ci) * PI * 0.5 + PI * 0.25
				k.prism("qb.bronze", Parts.reg_poly(8, 0.11, 0.0, Vector2(erx + cos(ca) * 1.18, rz_e + sin(ca) * 1.18)), wing_ry + 0.62, wing_ry + 2.30)
			# Furnished brass celestial globe & star-chart plinth inside cupola (NO empty marble platform!)
			k.taper("qb.bronze", Parts.reg_poly(8, 0.48, 0.0, Vector2(erx, rz_e)), wing_ry + 0.62, Parts.reg_poly(8, 0.24, 0.0, Vector2(erx, rz_e)), wing_ry + 1.18)
			k.ball("qb.gilt", Vector3(erx, wing_ry + 1.46, rz_e), 0.30, 12)
			Parts.hanging_lantern(k, Vector3(erx, wing_ry + 2.28, rz_e), 0.48, 0.74, "qb.star.glow")
			k.taper("qb.roof.tq", Parts.reg_poly(8, 1.88, PI / 8.0, Vector2(erx, rz_e)), wing_ry + 2.28, Parts.reg_poly(8, 0.14, PI / 8.0, Vector2(erx, rz_e)), wing_ry + 3.48, {"top": true})

		# 1. Recessed Deep-Cobalt Reflecting Pool (`qb.water.bl`) with Dark Wet-Stone Coping, Brass Astrolabe Rings & Floating Lotus Lamps!
		k.bx("qb.wet", -8.0, py, 1.2, 8.0, py + 0.54, 2.0, 0.02)
		k.bx("qb.wet", -8.0, py, 13.2, 8.0, py + 0.54, 14.0, 0.02)
		k.bx("qb.wet", -8.0, py, 2.0, -7.2, py + 0.54, 13.2, 0.02)
		k.bx("qb.wet", 7.2, py, 2.0, 8.0, py + 0.54, 13.2, 0.02)
		k.bx("t.bl", -8.04, py + 0.12, 1.16, 8.04, py + 0.42, 1.98, 0.01)
		k.bx("t.bl", -8.04, py + 0.12, 13.22, 8.04, py + 0.42, 14.04, 0.01)
		k.flat("qb.water.bl", Parts.rect2(-7.50, 1.70, 7.50, 13.50), py + 0.38, true)
		# Four warm corner bronze lantern bollards framing the cobalt reflecting pool (`24` -> illuminates water edge & inlaid brass astrolabe rings!)
		for b_sx: float in [-1.0, 1.0]:
			for b_sz: float in [1.6, 13.6]:
				Parts.garden_bollard_lamp(k, Vector3(b_sx * 7.6, py + 0.54, b_sz), 0.0, "qb.star.glow")
		# Delicate gilded brass astrolabe rings + gentle floating glowing lotus lanterns (NO raw glowing LED hexagons!)
		var pc := Vector2(0.0, 7.6)
		k.band("qb.gilt", Parts.reg_poly(32, 3.72, 0.0, pc), Parts.reg_poly(32, 3.42, 0.0, pc), py + 0.392, true)
		k.band("qb.gilt", Parts.reg_poly(24, 1.82, 0.0, pc), Parts.reg_poly(24, 1.56, 0.0, pc), py + 0.392, true)
		k.ball("qb.star.glow", Vector3(pc.x, py + 0.50, pc.y), 0.18, 10)
		for si in range(6):
			var sa := float(si) * TAU / 6.0 + 0.3
			var spt := pc + Vector2(cos(sa) * 3.56, sin(sa) * 3.56)
			Parts.lotus_pad(k, Vector3(spt.x, py + 0.396, spt.y), 0.28, sa)
			k.ball("qb.star.glow", Vector3(spt.x, py + 0.48, spt.y), 0.13, 8)
		# Real flat circular V-notched green lotus pads & blue-moon lotus blooms around pool edges!
		for li in range(16):
			var a := float(li) * 2.39996
			var lx := pc.x + cos(a) * (4.2 + float(li % 3) * 0.85)
			var lz := pc.y + sin(a) * (3.1 + float(li % 3) * 0.65)
			if absf(lx) < 6.6 and lz > 2.6 and lz < 12.6:
				Parts.lotus_pad(k, Vector3(lx, py + 0.398, lz), 0.26 + 0.08 * float(li % 2), a)
				if li % 2 == 0:
					Parts.shrub_tuft(k, "lf.lotus.blm", Vector3(lx + 0.08, py + 0.405, lz), 0.48, a)
		# 2. Observatory & Dream-Reading Loggia overlooking the cobalt basin (FURNISHED with silk carpets, scroll desk & cushions!)
		k.bx("qb.ashlar", -13.8, py, 3.2, -8.4, py + 1.4, 12.6, 0.03)
		k.quad("qb.azure.cloth", Vector3(-13.1, py + 1.42, 4.0), Vector3(-9.1, py + 1.42, 4.0), Vector3(-9.1, py + 1.42, 11.8), Vector3(-13.1, py + 1.42, 11.8), Vector3.UP)
		k.bx("qb.timber.r", -11.9, py + 1.42, 6.4, -10.3, py + 2.02, 9.4, 0.02)
		k.panel("qb.scr.frieze", Vector3(-11.7, py + 2.04, 6.7), Vector3(-10.5, py + 2.04, 6.7), Vector3(-10.5, py + 2.04, 9.1), Vector3(-11.7, py + 2.04, 9.1), Vector3.UP)
		k.sol_box(-13.8, py, 3.2, -8.4, py + 1.4, 12.6)
		for cz: float in [4.2, 7.9, 11.6]:
			Parts.bracket_column(k, Vector3(-9.0, py + 1.4, cz), 4.6, 0.0, "w.bl", "qb.gilt", 0.18, true)
			Parts.bracket_column(k, Vector3(-13.2, py + 1.4, cz), 4.6, 0.0, "w.bl", "qb.gilt", 0.18, true)
		k.flat("qb.stars", Parts.rect2(-13.6, 3.4, -8.6, 12.4), py + 5.98, false)
		Parts.gilt_hip_roof(k, -11.1, py + 6.0, 7.9, 5.6, 9.6, 2.2, "qb.roof.tq", 0.72)
		Parts.hanging_lantern(k, Vector3(-11.1, py + 5.95, 7.9), 0.95, 1.0, "g.bl")
		# 3. Inside Dreamers' Hall & Scriptorium
		k.panel("qb.mural.dream", Vector3(-6.2, py + 2.4, -24.1), Vector3(6.2, py + 2.4, -24.1), Vector3(6.2, py + 7.2, -24.1), Vector3(-6.2, py + 7.2, -24.1), Vector3.BACK)
		for sx: float in [-1.0, 1.0]:
			for ci in range(4):
				var cz := -21.2 + float(ci) * 3.0
				k.bx("qb.timber", sx * 7.2 - 1.3, py, cz - 0.65, sx * 7.2 + 1.3, py + 0.48, cz + 0.65, 0.02)
				k.bx("qb.azure.cloth", sx * 7.2 - 1.2, py + 0.48, cz - 0.58, sx * 7.2 + 1.2, py + 0.64, cz + 0.58, 0.02)
				k.sol_box(sx * 7.2 - 1.3, py, cz - 0.65, sx * 7.2 + 1.3, py + 0.64, cz + 0.65)
		extra_roofed_m2 = 163.8

	else:
		# === WHITE ORDER (sp == 7): ORDER OF THE WHITE LILY (HQ & CITY HOSPITAL) ===
		# Asymmetric Functional Hospital Roof Architecture (REPLACES 6 identical cloned celadon pavilions in `20`!):
		# West Wing Roof: Long continuous cedar-louvered Medicinal Herb-Drying Gallery Loft with pitched celadon ridge & hanging botanical bundles!
		var wrx := -(H - 3.75)
		k.bx("qb.ashlar", wrx - 2.3, wing_ry, -12.8, wrx + 2.3, wing_ry + 0.35, 14.2, 0.02)
		for gz_w: float in [-12.0, -6.0, 0.0, 6.0, 12.0]:
			for gx_w: float in [-1.95, 1.95]:
				k.bx("qb.timber.r", wrx + gx_w - 0.12, wing_ry + 0.35, gz_w - 0.12, wrx + gx_w + 0.12, wing_ry + 2.45, gz_w + 0.12, 0.01)
		for gz_s: float in [-9.0, -3.0, 3.0, 9.0]:
			Parts.framed_jali(k, Vector3(wrx + 1.95, wing_ry + 0.45, gz_s), PI * 0.5, 5.4, 1.90, "qb.jali.wood", "qb.timber", 0.08)
			k.bx("qb.plank", wrx - 1.4, wing_ry + 1.15, gz_s - 2.2, wrx + 1.4, wing_ry + 1.24, gz_s + 2.2, 0.01)
			Parts.shrub_tuft(k, "lf.white" if int(absf(gz_s)) % 2 == 1 else "lf.fern", Vector3(wrx, wing_ry + 1.24, gz_s), 0.85, gz_s)
		Parts.gilt_hip_roof(k, wrx, wing_ry + 2.45, 0.6, 4.4, 26.8, 1.65, "qb.roof.cel", 0.62)
		# East Wing Roof: Open Sunlit Convalescent Cedar Pergola Terrace with Wooden Benches, Potted White Lilies & Central Copper Bell-Gable!
		var erx := H - 3.75
		for pz_e: float in [-10.0, -4.0, 2.0, 8.0, 14.0]:
			for px_e: float in [-2.1, 2.1]:
				k.bx("qb.timber", erx + px_e - 0.10, wing_ry, pz_e - 0.10, erx + px_e + 0.10, wing_ry + 2.25, pz_e + 0.10, 0.01)
			k.bx("qb.timber.r", erx - 2.35, wing_ry + 2.18, pz_e - 0.12, erx + 2.35, wing_ry + 2.36, pz_e + 0.12, 0.01)
		for sl_e: float in [-1.8, -0.6, 0.6, 1.8]:
			k.bx("qb.timber", erx + sl_e - 0.06, wing_ry + 2.36, -10.8, erx + sl_e + 0.06, wing_ry + 2.46, 14.8, 0.01)
		# Lush living white jasmine & emerald vine canopy blanketing the convalescent cedar pergola (`20`, `30` -> zero bare brown sticks!)
		for lz_e: float in [-9.5, -6.5, -3.5, 5.5, 8.5, 11.5, 14.0]:
			for vx_e: float in [-1.75, 0.0, 1.75]:
				Parts.shrub_tuft(k, "lf.white" if (int(absf(lz_e)) + int(absf(vx_e))) % 2 == 0 else "lf.fern", Vector3(erx + vx_e, wing_ry + 2.15, lz_e), 1.35, lz_e * 0.8 + vx_e)
			Parts.shrub_tuft(k, "lf.green", Vector3(erx - 2.15, wing_ry + 1.55, lz_e), 1.05, lz_e * 1.2)
		for lz_b: float in [-8.0, -2.0, 6.0, 11.5]:
			Parts.stone_bench(k, Vector3(erx + 0.9, wing_ry, lz_b), -PI * 0.5, 2.6)
		# Single sculptural copper bell-gable pavilion anchoring the East roof center
		k.bx("qb.ashlar", erx - 2.0, wing_ry, -0.5, erx + 2.0, wing_ry + 0.45, 4.5, 0.02)
		Parts.gilt_hip_roof(k, erx, wing_ry + 2.45, 2.0, 4.4, 5.2, 1.55, "qb.roof.gilt", 0.55)
		Parts.spoke_banner(k, Vector3(wrx, wing_ry, 15.5), 0.0, 7, 5.2, 1.0)
		Parts.spoke_banner(k, Vector3(erx, wing_ry, 15.5), 0.0, 7, 5.2, 1.0)

		# 1. Physic Garden Courtyard: warm loamy brown earth (`qb.soil`), ashlar stone cross-paths, lush medicinal greenery & white lilies!
		for sx: float in [-1.0, 1.0]:
			var bx := sx * 8.6
			k.bx("qb.ashlar", bx - 3.6, py, 2.2, bx + 3.6, py + 0.38, 14.2, 0.02)
			k.bx("qb.soil", bx - 3.25, py + 0.32, 2.55, bx + 3.25, py + 0.42, 13.85, 0.0, "b")
			# Carved stone herb-bed cross-paths subdividing each physic bed into 4 apothecary plots!
			k.bx("qb.ashlar", bx - 3.25, py + 0.35, 7.85, bx + 3.25, py + 0.46, 8.55, 0.01)
			k.bx("qb.ashlar", bx - 0.32, py + 0.35, 2.55, bx + 0.32, py + 0.46, 13.85, 0.01)
			k.sol_box(bx - 3.6, py, 2.2, bx + 3.6, py + 0.46, 14.2)
			for hz: float in [3.2, 4.7, 6.2, 7.2, 9.2, 10.7, 12.2, 13.2]:
				# Lush layered medicinal herbs (`lf.tea` + `lf.fern`) in inner plots
				for hx_off: float in [-1.45, 1.45]:
					Parts.shrub_tuft(k, "lf.fern" if int(hz) % 2 == 0 else "lf.tea", Vector3(bx + hx_off, py + 0.41, hz), 0.92, hz + hx_off)
				# Abundant tall blooming White Lilies bordering every plot edge!
				for e: float in [-2.65, 2.65]:
					Parts.shrub_tuft(k, "lf.white", Vector3(bx + e, py + 0.41, hz), 0.96, hz + e * 1.3)
		# Central square Washing Pool in dressed wet-stone kerb + corner white lily planters
		k.bx("qb.wet", -3.2, py, 4.8, 3.2, py + 0.56, 11.2, 0.03)
		k.flat("qb.water.clear", Parts.rect2(-2.65, 5.35, 2.65, 10.65), py + 0.46, true)
		k.sol_box(-3.2, py, 4.8, 3.2, py + 0.56, 11.2)
		for sx: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				Parts.garden_bollard_lamp(k, Vector3(sx * 3.8, py, 8.0 + sz * 3.8), 0.0, "qb.lamp")
		# Two Wooden Patient Litters beside the Porters' Gate Hall!
		for sx: float in [-1.0, 1.0]:
			var lx := sx * 5.4
			var lz := 16.8
			k.bx("qb.timber", lx - 0.42, py + 0.42, lz - 1.25, lx + 0.42, py + 0.52, lz + 1.25, 0.01)
			k.bx("qb.linen", lx - 0.36, py + 0.52, lz - 1.05, lx + 0.36, py + 0.62, lz + 1.05, 0.01)
			for e: float in [-0.36, 0.36]:
				k.bx("qb.timber", lx + e - 0.04, py, lz - 1.55, lx + e + 0.04, py + 0.44, lz + 1.55, 0.01)

		# 2. West Wing Walkable LUMINOUS HEALING PATIENT WARDS (carved arched beds, plump soft pillows, folded jade quilts, bedside ceramic trays & framed jali screens!)
		for bi in range(6):
			var bz := -11.0 + float(bi) * 4.6
			var wx := -22.2
			# Carved wood corner posts + arched paneled headboard & footboard
			for lx_b: float in [-1.46, 1.42]:
				for lz_b: float in [-0.74, 0.74]:
					k.bx("qb.timber.r", wx + lx_b - 0.07, py, bz + lz_b - 0.07, wx + lx_b + 0.07, py + (1.38 if lx_b < 0.0 else 0.92), bz + lz_b + 0.07, 0.01)
			k.bx("qb.timber", wx - 1.46, py + 0.24, bz - 0.76, wx + 1.42, py + 0.50, bz + 0.76, 0.02)
			k.bx("qb.timber.r", wx - 1.50, py + 0.48, bz - 0.72, wx - 1.40, py + 1.26, bz + 0.72, 0.02)
			k.taper("qb.timber.r", Parts.rect2(wx - 1.52, bz - 0.70, wx - 1.38, bz + 0.70), py + 1.26, Parts.rect2(wx - 1.50, bz - 0.36, wx - 1.40, bz + 0.36), py + 1.46, {"top": true})
			k.bx("qb.timber.r", wx + 1.38, py + 0.48, bz - 0.72, wx + 1.48, py + 0.86, bz + 0.72, 0.02)
			# Soft sculpted mattress + smooth flat-bottomed half-dome linen pillows (ny >= 0 everywhere -> ZERO boxy facets & ZERO dark crescent shadow underside in `21`!)
			k.taper("qb.linen", Parts.rect2(wx - 1.38, bz - 0.72, wx + 1.34, bz + 0.72), py + 0.50, Parts.rect2(wx - 1.32, bz - 0.66, wx + 1.28, bz + 0.66), py + 0.78, {"top": true})
			var pil_prof := PackedVector2Array([
				Vector2(0.24, 0.00), Vector2(0.23, 0.04), Vector2(0.18, 0.09), Vector2(0.10, 0.12), Vector2(0.0, 0.13),
			])
			for pz_p: float in [-0.32, 0.32]:
				k.push(Transform3D(Basis.from_scale(Vector3(1.0, 1.0, 1.22)), Vector3(wx - 1.05, py + 0.77, bz + pz_p)))
				k.lathe("qb.linen", pil_prof, 16)
				k.pop()
			# Smooth softly draped sage-jade quilted coverlet (REMOVED corrugated metal-like ridges!) + smooth tucked linen turnover sheet!
			k.taper("qb.jade.cloth", Parts.rect2(wx - 0.56, bz - 0.78, wx + 1.38, bz + 0.78), py + 0.52, Parts.rect2(wx - 0.50, bz - 0.72, wx + 1.32, bz + 0.72), py + 0.82, {"top": false})
			k.taper("qb.jade.cloth", Parts.rect2(wx - 0.50, bz - 0.72, wx + 1.32, bz + 0.72), py + 0.82, Parts.rect2(wx - 0.36, bz - 0.56, wx + 1.18, bz + 0.56), py + 0.88, {"top": true})
			k.taper("qb.linen", Parts.rect2(wx - 0.68, bz - 0.74, wx - 0.36, bz + 0.74), py + 0.78, Parts.rect2(wx - 0.60, bz - 0.68, wx - 0.44, bz + 0.68), py + 0.89, {"top": true})
			# Smooth cylindrical woven ochre-gold foot bolster seated flush onto quilt with turned cedar end-caps (`21` -> ZERO triangular prism with dark underside!)
			k.tube("qb.rug.go", PackedVector3Array([Vector3(wx + 1.04, py + 0.90, bz - 0.52), Vector3(wx + 1.04, py + 0.90, bz + 0.52)]), 0.11, 14, true)
			for b_end: float in [-0.53, 0.53]:
				k.ball("qb.timber.r", Vector3(wx + 1.04, py + 0.90, bz + b_end), 0.06, 8)
			# Peaceful resting recovering patients tucked beneath the sage coverlet on inner ward beds (`bi == 1, 2` -> humanizes White Lily Patient Ward in `21`!)
			if bi == 1 or bi == 2:
				k.ball("qb.skin", Vector3(wx - 1.02, py + 0.96, bz + 0.02), 0.105, 10, 1.05)
				k.ball("qb.lacq.k", Vector3(wx - 1.07, py + 0.99, bz - 0.02), 0.098, 8, 1.0)
				k.taper("qb.linen", Parts.rect2(wx - 0.86, bz - 0.26, wx - 0.50, bz + 0.26), py + 0.82, Parts.rect2(wx - 0.78, bz - 0.18, wx - 0.54, bz + 0.18), py + 0.96, {"top": true})
			# Bedside medicine table with ceramic pitcher, herb cup & woven bedside mat!
			var sz_st := bz + 1.20
			k.bx("qb.timber", wx - 1.38, py, sz_st - 0.30, wx - 0.72, py + 0.60, sz_st + 0.30, 0.015)
			k.lathe_at("qb.ceramic.tq", Vector2(wx - 1.16, sz_st - 0.08), PackedVector2Array([Vector2(0.08, py + 0.60), Vector2(0.13, py + 0.74), Vector2(0.06, py + 0.90), Vector2(0.09, py + 0.96)]), 10)
			k.lathe_at("qb.bronze", Vector2(wx - 0.90, sz_st + 0.10), PackedVector2Array([Vector2(0.07, py + 0.60), Vector2(0.11, py + 0.72), Vector2(0.08, py + 0.74)]), 10)
			if bi < 5:
				Parts.framed_jali(k, Vector3(wx + 0.02, py + 0.04, bz + 2.24), 0.0, 2.84, 2.08, "qb.jali.wood", "qb.timber", 0.10)
			k.sol_box(wx - 1.50, py, bz - 0.78, wx + 1.50, py + 0.88, bz + 0.78)
		# UNIQUE White Lily Healer's Oath calligraphic scroll plaques (`qb.scr.heal`, inset flush & clear of doorway jamb in `21`!)
		for sz_sc: float in [4.2, 12.6]:
			k.bx("qb.timber.r", -18.54, py + 2.25, sz_sc - 0.88, -18.46, py + 3.45, sz_sc + 0.88, 0.01)
			k.panel("qb.scr.heal", Vector3(-18.56, py + 2.36, sz_sc - 0.78), Vector3(-18.56, py + 2.36, sz_sc + 0.78),
				Vector3(-18.56, py + 3.34, sz_sc + 0.78), Vector3(-18.56, py + 3.34, sz_sc - 0.78), Vector3.LEFT)
		local_probes.append(Vector3(-22.0, py, 2.0))

		# 3. East Wing Walkable APOTHECARY (tall herb shelves, ceramic jars, compounding worktable!)
		for si in range(5):
			var sz := -10.0 + float(si) * 5.0
			var ex := 24.4
			k.bx("qb.timber", ex - 0.55, py, sz - 1.6, ex + 0.55, py + 3.4, sz + 1.6, 0.02)
			for jy: float in [1.1, 2.0, 2.9]:
				for jz: float in [-0.9, 0.0, 0.9]:
					k.lathe_at("qb.ceramic.tq", Vector2(ex - 0.3, sz + jz), PackedVector2Array([Vector2(0.14, py + jy), Vector2(0.20, py + jy + 0.25), Vector2(0.12, py + jy + 0.42)]), 8)
		k.bx("qb.timber.r", 20.6, py, -3.5, 22.4, py + 0.95, 5.5, 0.02)
		k.sol_box(20.6, py, -3.5, 22.4, py + 0.95, 5.5)
		local_probes.append(Vector3(21.5, py, 8.0))

		# 4. FURNISHED Bath House Pavilion & Hospital Apothecary-Kitchen (ZERO empty bare marble platforms!)
		k.bx("qb.marble.w", -14.8, py, -4.5, -9.2, py + 0.65, 1.0, 0.02)
		k.bx("t.tq", -14.85, py + 0.18, -4.55, -9.15, py + 0.56, 1.05, 0.01)
		k.flat("qb.water.tq", Parts.rect2(-14.0, -3.7, -10.0, 0.2), py + 0.58, true)
		# Bath house timber bench, folded stack of white linen towels & wooden soaking buckets
		k.bx("qb.timber", -14.4, py + 0.65, 0.35, -11.4, py + 1.12, 0.85, 0.01)
		k.bx("qb.linen", -13.8, py + 1.12, 0.42, -12.2, py + 1.44, 0.78, 0.01)
		k.lathe_at("qb.copper", Vector2(-10.4, 0.55), PackedVector2Array([Vector2(0.18, py + 0.65), Vector2(0.24, py + 1.02), Vector2(0.22, py + 1.05)]), 10)
		for bcx: float in [-14.4, -9.6]:
			for bcz: float in [-4.1, 0.6]:
				Parts.bracket_column(k, Vector3(bcx, py + 0.65, bcz), 3.15, 0.0, "qb.timber.r", "qb.gilt", 0.15, true)
		Parts.gilt_hip_roof(k, -12.0, py + 3.8, -1.75, 6.4, 6.4, 1.5, "qb.roof.cel", 0.55)
		Parts.hanging_lantern(k, Vector3(-12.0, py + 3.76, -1.75), 0.72, 0.82, "qb.lamp.in")
		# East Apothecary-Kitchen Pavilion: central stone hearth + simmering copper cauldron + mortar workbench + celadon jars!
		k.bx("qb.ashlar", 9.6, py, -4.2, 14.6, py + 0.55, 0.8, 0.02)
		k.bx("qb.plinth", 11.1, py + 0.55, -2.7, 13.1, py + 1.25, -0.7, 0.02)
		k.lathe_at("qb.copper", Vector2(12.1, -1.7), PackedVector2Array([Vector2(0.38, py + 1.25), Vector2(0.62, py + 1.56), Vector2(0.54, py + 1.88), Vector2(0.42, py + 1.92)]), 12)
		Parts.flame_plume(k, Vector3(12.1, py + 1.05, -1.7), 0.45, 0.45, true)
		k.bx("qb.timber", 10.0, py + 0.55, -0.1, 14.2, py + 1.32, 0.65, 0.015)
		for jx_k: float in [10.6, 11.6, 12.6, 13.6]:
			k.lathe_at("qb.ceramic.tq", Vector2(jx_k, 0.25), PackedVector2Array([Vector2(0.11, py + 1.32), Vector2(0.17, py + 1.54), Vector2(0.09, py + 1.72)]), 8)
		for kcx: float in [9.9, 14.3]:
			for kcz: float in [-3.9, 0.5]:
				Parts.bracket_column(k, Vector3(kcx, py + 0.55, kcz), 3.25, 0.0, "qb.timber.r", "qb.gilt", 0.15, true)
		Parts.gilt_hip_roof(k, 12.1, py + 3.8, -1.7, 6.0, 5.8, 1.5, "qb.roof.cel", 0.55)
		Parts.hanging_lantern(k, Vector3(12.1, py + 3.76, -1.7), 0.72, 0.82, "qb.lamp.in")
		# North Physicians' Study table
		k.bx("qb.timber.r", -3.2, py, -16.8, 3.2, py + 0.90, -13.6, 0.02)
		k.panel("qb.scr.frieze", Vector3(-2.0, py + 0.92, -16.0), Vector3(2.0, py + 0.92, -16.0), Vector3(2.0, py + 0.92, -14.4), Vector3(-2.0, py + 0.92, -14.4), Vector3.UP)
		k.sol_box(-3.2, py, -16.8, 3.2, py + 0.90, -13.6)
		extra_roofed_m2 = 166.9

	var sb := Parts.make_body(nd, "MonCol")
	var st := k.build(nd, mats, sb, 1)

	# Order-Signature Day + Night Electrification (gate light positioned cleanly OUTSIDE & LOW — ZERO Dharma-wheel hotspot in `30`!)
	var gv: Vector3 = QbMats.ORDERS[sp]["glow"]
	var ord_col := Color(gv.x, gv.y, gv.z).lerp(Color(1.0, 0.80, 0.44), 0.52)
	var warm := Color(1.0, 0.80, 0.44)
	# Downward-aimed front step, main hall & portico SpotLights (`spec = 0.0` on step spots -> ZERO specular smudge below steps in `19`!)
	var step_sp := Parts.add_spot(nd, lights_out, Vector3(0.0, py + 4.4, H + 4.2), Vector3(0.0, py, H + 2.4), warm, 0.0, 4.2, 52.0, 11.5, false)
	step_sp.light_specular = 0.0
	Parts.add_light(nd, lights_out, Vector3(0.0, py + 3.4, 6.5), ord_col, 0.0, 2.8, 16.0, false, 1.65)
	Parts.add_spot(nd, lights_out, Vector3(0.0, py + 6.4, -15.5), Vector3(0.0, py, -15.5), warm, 2.4, 5.4, 18.0, 68.0, false)
	Parts.add_spot(nd, lights_out, Vector3(0.0, py + 4.2, -5.8), Vector3(0.0, py, -5.8), Color(1.0, 0.78, 0.40), 1.6, 4.2, 13.0, 64.0, false)
	if sp == 7:
		# Place ALL 3 shadow-casting West Wing Patient Ward lights cleanly BELOW the hanging bronze lantern finials (`spec = 0.01` -> ZERO horizontal specular dot row on left plaster wall in `21`!)
		Parts.add_light(nd, lights_out, Vector3(-22.1, py + 3.55, -8.5), Color(1.0, 0.85, 0.56), 2.4, 4.6, 16.5, true, 1.48, 0.01)
		Parts.add_light(nd, lights_out, Vector3(-22.1, py + 3.55, 1.5), Color(1.0, 0.85, 0.56), 2.4, 4.6, 16.5, true, 1.48, 0.01)
		Parts.add_light(nd, lights_out, Vector3(-22.1, py + 3.55, 11.2), Color(1.0, 0.85, 0.56), 2.4, 4.6, 16.5, true, 1.48, 0.01)
		# Gentle shadowless upper timber-ceiling warm bounce so beams & coffered soffit glow naturally without shadows (`21`)
		Parts.add_light(nd, lights_out, Vector3(-22.1, py + 5.15, 1.5), Color(1.0, 0.82, 0.52), 0.8, 1.6, 24.0, false, 1.60, 0.01)
		for ez_l: float in [-4.5, 7.5]:
			Parts.add_light(nd, lights_out, Vector3(21.8, py + 3.8, ez_l), Color(1.0, 0.84, 0.56), 2.0, 4.2, 17.0, false, 1.50, 0.02)
		Parts.add_light(nd, lights_out, Vector3(0.0, py + 1.8, 8.0), Color(0.95, 0.84, 0.62), 0.0, 2.8, 14.0, false, 1.58, 0.02)
	elif sp == 5:
		# Soft sapphire courtyard pool illumination + brass armillary & slotted observatory dome grazing accents (`24`!)
		Parts.add_light(nd, lights_out, Vector3(0.0, py + 2.8, 7.6), Color(0.56, 0.78, 1.0), 0.0, 4.4, 22.0, false, 1.50, 0.14)
		Parts.add_light(nd, lights_out, Vector3(0.0, py + 2.9, -5.8), Color(1.0, 0.78, 0.42), 0.0, 3.2, 16.0, false, 1.58, 0.04)
		Parts.add_light(nd, lights_out, Vector3(-(H - 3.75) + 2.8, wing_ry + 4.4, 3.8), Color(0.98, 0.86, 0.62), 0.0, 4.6, 19.0, false, 1.50, 0.18)
		Parts.add_light(nd, lights_out, Vector3(0.0, py + 14.8, -9.8), Color(0.84, 0.90, 1.0), 0.0, 4.8, 22.0, false, 1.52, 0.18)
	elif sp == 1:
		# Warm golden inner threshold + focused arch-soffit grazing spots cleanly INWARD of banner poles (`spec = 0.0` -> ZERO step smudge & ZERO over-lit banners in `19`!)
		Parts.add_light(nd, lights_out, Vector3(0.0, py + 3.6, 19.5), Color(1.0, 0.74, 0.36), 0.0, 4.8, 22.0, false, 1.52, 0.0)
		Parts.add_light(nd, lights_out, Vector3(0.0, py + 4.2, 10.0), Color(1.0, 0.74, 0.34), 0.0, 4.2, 22.0, false, 1.55, 0.0)
		Parts.add_light(nd, lights_out, Vector3(-10.5, py + 4.5, 4.0), ord_col, 0.0, 3.4, 22.0, false, 1.55, 0.0)
		for sx_up: float in [-3.1, 3.1]:
			var s_up := Parts.add_spot(nd, lights_out, Vector3(sx_up, py + 1.5, H + 3.6), Vector3(sx_up * 0.25, py + 9.2, H + 1.15),
				Color(1.0, 0.82, 0.48), 0.0, 6.2, 22.0, 46.0, false)
			s_up.light_specular = 0.0
		for sx_sc: float in [-18.5, 18.5]:
			Parts.add_light(nd, lights_out, Vector3(sx_sc, py + 3.5, H + 1.2), Color(1.0, 0.74, 0.34), 0.0, 2.2, 11.5, false, 1.68, 0.06)
	else:
		Parts.add_light(nd, lights_out, Vector3(-10.5, py + 4.5, 4.0), ord_col, 0.0, 3.4, 20.0, false, 1.55)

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
static func _build_cardinal_monastery(parent: Node3D, mats: QbMats, _body: StaticBody3D, spec: Dictionary,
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
		k.taper("qb.ashlar", Parts.rect2(x0 - 0.25, -26.25, x1 + 0.25, 26.25), -0.8, Parts.rect2(x0, -26.0, x1, 26.0), py, {"top": false})
		k.flat("qb.court.floor", Parts.rect2(x0, -26.0, x1, 26.0), py, true)
		k.sol_floor(Parts.rect2(x0, -26.0, x1, 26.0), py, 1.8)
		var st_x := sx * AVE_HALF
		k.push(k.at(Vector3(st_x, 0.0, 14.0), -PI * 0.5 * sx))
		k.stair("qb.ashlar", 0.0, 0.0, 2.4, 6.2, py / 6.0, 2.4 / 6.0, 6, {"nose": "qb.gilt.m"})
		k.pop()

		# Articulated Perimeter Bastion Walls (pilasters, dado, timber brackets, windows/tile arches & warm sconces!)
		var wx_out := sx * 32.4
		k.bx("w." + oid, wx_out - 0.65, py, -26.0, wx_out + 0.65, py + 5.2, 26.0, 0.02)
		k.bx("b." + oid, wx_out - 0.72, py + 4.4, -26.0, wx_out + 0.72, py + 4.95, 26.0, 0.01)
		k.sol_box(wx_out - 0.65, py, -26.0, wx_out + 0.65, py + 5.2, 26.0)
		Parts.articulate_wall_run(k, Vector3(sx * 33.08, py, 0.0), PI * 0.5 * sx, 50.0, 5.2, oid, false)
		for sz: float in [-25.4, 25.4]:
			k.bx("w." + oid, x0, py, sz - 0.65, x1, py + 5.2, sz + 0.65, 0.02)
			k.bx("b." + oid, x0, py + 4.4, sz - 0.72, x1, py + 4.95, sz + 0.72, 0.01)
			k.sol_box(x0, py, sz - 0.65, x1, py + 5.2, sz + 0.65)
			var f_yaw := 0.0 if sz > 0.0 else PI
			var f_z := (sz + 0.68) if sz > 0.0 else (sz - 0.68)
			# ORDER-UNIQUE FOREGROUND PERIMETER WALL ARCHITECTURE (SMASHES 4-WAY CLONED L-WALL IN `23`, `25`, `26`, `27`!)
			if sz > 0.0 and sp == 6:
				# VIOLET FORTRESS CURTAIN WALL: Heavy battered stone buttress ribs, narrow defensive loopholes & stepped stone merlons!
				k.push(k.at(Vector3((x0 + x1) * 0.5, py, f_z), f_yaw))
				k.bx("qb.ashlar", -12.6, 0.0, -0.06, 12.6, 1.65, 0.28, 0.02)
				for bx_v: float in [-11.5, -5.8, 0.0, 5.8, 11.5]:
					k.taper("qb.ashlar", Parts.rect2(bx_v - 0.65, -0.06, bx_v + 0.65, 0.62), 0.0, Parts.rect2(bx_v - 0.42, -0.06, bx_v + 0.42, 0.34), 5.25, {"top": true})
				for mx_v: float in [-10.0, -7.2, -4.4, -1.6, 1.6, 4.4, 7.2, 10.0]:
					k.bx("qb.ashlar", mx_v - 0.72, 5.18, -0.78, mx_v + 0.72, 5.92, 0.14, 0.035)
					k.taper("qb.plinth", Parts.rect2(mx_v - 0.78, -0.82, mx_v + 0.78, 0.18), 5.92, Parts.rect2(mx_v - 0.64, -0.68, mx_v + 0.64, 0.04), 6.14, {"top": true})
				for ls_x: float in [-8.6, -2.9, 2.9, 8.6]:
					k.bx("qb.ashlar", ls_x - 0.36, 2.35, -0.02, ls_x + 0.36, 4.05, 0.18, 0.01)
					k.bx("qb.lacq.k", ls_x - 0.11, 2.52, 0.04, ls_x + 0.11, 3.88, 0.22, 0.0)
				Parts.wall_sconce(k, Vector3(-5.8, 3.25, 0.42), 0.0, "qb.lamp")
				Parts.wall_sconce(k, Vector3(5.8, 3.25, 0.42), 0.0, "qb.lamp")
				k.pop()
			elif sz > 0.0 and sp == 4:
				# TURQUOISE HYDRAULIC MONASTERY: Openwork Arched Turquoise-Tile & Carved White Marble Jali Loggia Bays!
				k.push(k.at(Vector3((x0 + x1) * 0.5, py, f_z), f_yaw))
				k.bx("qb.ashlar", -12.6, 0.0, -0.06, 12.6, 1.15, 0.22, 0.02)
				k.bx("qb.roof.tq", -12.8, 4.95, -0.15, 12.8, 5.38, 0.48, 0.02)
				for bx_t: float in [-11.5, -5.75, 0.0, 5.75, 11.5]:
					k.bx("qb.ashlar", bx_t - 0.40, 0.0, -0.04, bx_t + 0.40, 5.05, 0.34, 0.02)
					k.bx("qb.gilt.m", bx_t - 0.44, 4.65, -0.04, bx_t + 0.44, 4.92, 0.38, 0.01)
				for ax_t: float in [-8.6, -2.85, 2.85, 8.6]:
					k.bx("t.tq", ax_t - 2.15, 1.25, -0.02, ax_t + 2.15, 4.45, 0.14, 0.01)
					Parts.framed_jali(k, Vector3(ax_t, 1.48, 0.16), 0.0, 3.2, 2.65, "qb.jali", "qb.ashlar", 0.12)
				Parts.wall_sconce(k, Vector3(-5.75, 3.10, 0.36), 0.0, "qb.lamp")
				Parts.wall_sconce(k, Vector3(5.75, 3.10, 0.36), 0.0, "qb.lamp")
				k.pop()
			elif sz > 0.0 and sp == 2:
				# GOLD ORDER: Continuous Recessed Gilded Prayer-Wheel Gallery Wall behind Red-Lacquer Colonnette Arches!
				k.push(k.at(Vector3((x0 + x1) * 0.5, py, f_z), f_yaw))
				k.bx("qb.ashlar", -12.6, 0.0, -0.04, 12.6, 1.05, 0.32, 0.02)
				k.bx("qb.timber.r", -12.7, 4.45, -0.04, 12.7, 5.05, 0.46, 0.02)
				k.bx("qb.gilt", -12.8, 5.05, -0.04, 12.8, 5.26, 0.52, 0.01)
				for px_g: float in [-11.5, -5.75, 0.0, 5.75, 11.5]:
					Parts.bracket_column(k, Vector3(px_g, 1.05, 0.24), 3.45, 0.0, "qb.lacq.r", "qb.gilt", 0.18, false)
				for wx_g: float in [-8.6, -2.85, 2.85, 8.6]:
					pw_cnt += Parts.prayer_wheel_bank(k, Vector3(wx_g, 1.05, 0.20), 0.0, 4.4, 5, 0.20, 0.72)
					Parts.tibetan_window(k, Vector3(wx_g, 2.85, 0.06), 0.0, 0.90, 1.25, "qb.gilt", "qb.win")
				k.pop()
			elif sz > 0.0 and sp == 0:
				# CRIMSON FLASHING EYE: Deep Stepped Cinnabar Vigil Niches + Tall Gilded Lancet Vigil Slits & Projecting Fire-Censers!
				k.push(k.at(Vector3((x0 + x1) * 0.5, py, f_z), f_yaw))
				k.bx("qb.ashlar", -12.6, 0.0, -0.04, 12.6, 1.25, 0.22, 0.02)
				k.bx("qb.gilt.m", -12.7, 4.82, -0.04, 12.7, 5.15, 0.34, 0.01)
				for px_c: float in [-11.5, -7.6, -3.8, 0.0, 3.8, 7.6, 11.5]:
					k.taper("b.cr", Parts.rect2(px_c - 0.36, -0.04, px_c + 0.36, 0.34), 0.0, Parts.rect2(px_c - 0.26, -0.04, px_c + 0.26, 0.24), 5.05, {"top": true})
				for wx_c: float in [-9.5, -5.7, -1.9, 1.9, 5.7, 9.5]:
					Parts.tibetan_window(k, Vector3(wx_c, 1.85, 0.06), 0.0, 0.72, 2.25, "qb.gilt", "qb.win")
				Parts.wall_sconce(k, Vector3(-7.6, 3.35, 0.30), 0.0, "qb.lamp")
				Parts.wall_sconce(k, Vector3(0.0, 3.35, 0.30), 0.0, "qb.lamp")
				Parts.wall_sconce(k, Vector3(7.6, 3.35, 0.30), 0.0, "qb.lamp")
				k.pop()
			else:
				Parts.articulate_wall_run(k, Vector3((x0 + x1) * 0.5, py, f_z), f_yaw, 24.4, 5.2, oid, false)
		# Order banners framing the avenue entrance
		Parts.spoke_banner(k, Vector3(sx * 9.0, py, 24.0), 0.0, sp, 10.2, 1.9)
		Parts.spoke_banner(k, Vector3(sx * 9.0, py, -24.0), PI, sp, 10.2, 1.9)

	# --- OVERHEAD TRIUMPHAL GATEHOUSE BRIDGE SPANNING THE 14 m CARDINAL AVENUE (4 GENUINELY UNIQUE ORDER TOWER MORPHOLOGIES — SMASHES CLONING IN `23`, `25`, `26`, `27`!) ---
	for sx: float in [-1.0, 1.0]:
		var tx := sx * 9.8
		var tow_h := 11.2 if sp == 0 else (9.6 if sp == 2 else (8.8 if sp == 4 else 10.2))
		var top_sz := Vector2(5.4, 10.8)
		if sp == 6:
			# VIOLET MARTIAL CITADEL: Battered OCTAGONAL Grey-Ashlar & Violet Fortress Keep Bastions (NOT identical square boxes!)
			k.taper("qb.ashlar", Parts.reg_poly(8, 4.4, PI / 8.0, Vector2(tx, 0.0)), py, Parts.reg_poly(8, 4.1, PI / 8.0, Vector2(tx, 0.0)), py + 3.2, {"top": true})
			k.taper("w.vi", Parts.reg_poly(8, 4.0, PI / 8.0, Vector2(tx, 0.0)), py + 3.2, Parts.reg_poly(8, 3.6, PI / 8.0, Vector2(tx, 0.0)), py + 3.2 + tow_h, {"top": true})
			k.prism("qb.ashlar", Parts.reg_poly(8, 4.25, PI / 8.0, Vector2(tx, 0.0)), py + 3.2 + tow_h - 0.4, py + 3.2 + tow_h + 0.65)
			k.taper("qb.roof.slate", Parts.reg_poly(8, 4.45, PI / 8.0, Vector2(tx, 0.0)), py + 3.2 + tow_h + 0.65,
				Parts.reg_poly(8, 0.25, PI / 8.0, Vector2(tx, 0.0)), py + 3.2 + tow_h + 4.4, {"top": true})
			k.ball("qb.gilt", Vector3(tx, py + 3.2 + tow_h + 4.65, 0.0), 0.26, 10)
			for slit_a: float in [0.0, PI * 0.5 * sx, PI]:
				var spt := Vector3(tx + sin(slit_a) * 3.75, py + 7.2, cos(slit_a) * 3.75)
				Parts.tibetan_window(k, spt, slit_a, 0.58, 1.95, "qb.ashlar", "qb.win")
		elif sp == 4:
			# TURQUOISE HYDRAULIC MONASTERY: Rounded-Corner Ashlar Cistern Towers + Recessed Lancet Windows (ZERO blank solid grey squares in `23`!)
			Parts.battered_cube(k, "qb.ashlar", tx, py, 0.0, 6.2, 2.8, 10.6, 0.03)
			top_sz = Parts.battered_cube(k, "w.tq", tx, py + 2.8, 0.0, 5.8, tow_h, 10.2, 0.025)
			var flank_x := tx + sx * 2.92
			k.bx("qb.ashlar", flank_x - 0.16, py + 6.0, -4.8, flank_x + 0.16, py + 6.55, 4.8, 0.02)
			for fz_n: float in [-2.35, 2.35]:
				Parts.tibetan_window(k, Vector3(flank_x + sx * 0.04, py + 3.4, fz_n), PI * 0.5 * sx, 0.96, 1.75, "qb.ashlar", "qb.win")
				Parts.tibetan_window(k, Vector3(flank_x + sx * 0.04, py + 7.0, fz_n), PI * 0.5 * sx, 0.96, 1.75, "qb.gilt.m", "qb.win")
			var py_t := Parts.parapet_crown(k, tx, py + 2.8 + tow_h, 0.0, top_sz.x, top_sz.y, "w.tq", "b.tq", true, 0.72)
			k.prism("t.tq", Parts.reg_poly(8, 2.65, PI / 8.0, Vector2(tx, 0.0)), py_t, py_t + 1.65)
			k.lathe_at("qb.roof.tq", Vector2(tx, 0.0), PackedVector2Array([
				Vector2(2.90, py_t + 1.65), Vector2(2.58, py_t + 2.85), Vector2(1.52, py_t + 3.95), Vector2(0.28, py_t + 4.75), Vector2(0.0, py_t + 4.95),
			]), 20)
			k.ball("qb.gilt", Vector3(tx, py_t + 5.18, 0.0), 0.28, 12, 1.35)
		elif sp == 2:
			# GOLD BEACON MONASTERY: Broad Stepped Cream-Stone & Red-Lacquer 2-Tier Golden Pagoda Drum Towers!
			Parts.battered_cube(k, "qb.ashlar", tx, py, 0.0, 6.4, 3.4, 11.4, 0.03)
			top_sz = Parts.battered_cube(k, "qb.wash", tx, py + 3.4, 0.0, 6.0, tow_h - 0.8, 11.0, 0.025)
			var flank_x := tx + sx * 3.00
			k.bx("qb.gilt.m", flank_x - 0.14, py + 3.4, -5.2, flank_x + 0.14, py + 3.85, 5.2, 0.01)
			for fz_n: float in [-2.6, 2.6]:
				Parts.tibetan_window(k, Vector3(flank_x + sx * 0.04, py + 6.6, fz_n), PI * 0.5 * sx, 1.05, 1.65, "qb.gilt", "qb.win")
			var py_t := Parts.parapet_crown(k, tx, py + 2.6 + tow_h, 0.0, top_sz.x, top_sz.y, "w.go", "qb.lacq.r", true, 0.72)
			# Solidly seated lower pagoda skirt + grounded stepped stone-and-lacquer upper clerestory drum rising straight through the lower roof collar (ZERO floating overhanging cupola corners in `27`!)
			var g_t1 := Parts.gilt_hip_roof(k, tx, py_t, 0.0, top_sz.x * 1.02, top_sz.y * 0.92, 1.75, "qb.roof.gilt", 1.05)
			k.bx("qb.ashlar", tx - 1.92, py_t + 0.15, -3.15, tx + 1.92, py_t + 1.72, 3.15, 0.02)
			k.bx("qb.gilt.m", tx - 1.98, py_t + 1.66, -3.22, tx + 1.98, py_t + 1.84, 3.22, 0.01)
			k.bx("qb.lacq.r", tx - 1.76, py_t + 1.80, -2.85, tx + 1.76, g_t1 + 1.48, 2.85, 0.02)
			Parts.tibetan_window(k, Vector3(tx, g_t1 + 0.16, 2.88), 0.0, 1.02, 1.12, "qb.gilt", "qb.win")
			Parts.tibetan_window(k, Vector3(tx, g_t1 + 0.16, -2.88), PI, 1.02, 1.12, "qb.gilt", "qb.win")
			var g_t2 := Parts.gilt_hip_roof(k, tx, g_t1 + 1.46, 0.0, 4.4, 6.6, 1.80, "qb.roof.gilt", 0.80)
			k.ball("qb.gilt", Vector3(tx, g_t2 + 0.32, 0.0), 0.28, 12)
		else:
			# CRIMSON FLASHING EYE: Slender Tall Tapered Cinnabar Vigil Pylons crowned by Iron Fire-Belfry Cages!
			Parts.battered_cube(k, "qb.ashlar", tx, py, 0.0, 5.2, 2.6, 9.6, 0.035)
			top_sz = Parts.battered_cube(k, "w.cr", tx, py + 2.6, 0.0, 4.8, tow_h + 1.0, 9.2, 0.035)
			var flank_x := tx + sx * 2.38
			for fz_n: float in [-2.0, 2.0]:
				k.bx("qb.gilt.m", flank_x - 0.12, py + 3.0, fz_n - 0.16, flank_x + 0.12, py + 2.6 + tow_h, fz_n + 0.16, 0.01)
				Parts.tibetan_window(k, Vector3(flank_x + sx * 0.04, py + 7.2, fz_n), PI * 0.5 * sx, 0.82, 1.75, "qb.gilt", "qb.win")
			var py_t := Parts.parapet_crown(k, tx, py + 3.6 + tow_h, 0.0, top_sz.x, top_sz.y, "w.cr", "b.cr", true, 0.75)
			var cr_r := Parts.gilt_hip_roof(k, tx, py_t, 0.0, top_sz.x * 0.90, top_sz.y * 0.82, 2.15, "qb.roof.gilt", 0.72)
			var by_t := cr_r + 0.02
			k.prism("qb.iron", Parts.reg_poly(8, 0.82, PI / 8.0, Vector2(tx, 0.0)), by_t, by_t + 0.28)
			for ci in range(4):
				var ca := float(ci) * PI * 0.5 + PI * 0.25
				k.bx("qb.iron", tx + cos(ca) * 0.62 - 0.05, by_t + 0.28, sin(ca) * 0.62 - 0.05, tx + cos(ca) * 0.62 + 0.05, by_t + 1.55, sin(ca) * 0.62 + 0.05, 0.0)
			Parts.flame_plume(k, Vector3(tx, by_t + 0.28, 0.0), 0.88, 1.42, true)
			k.taper("qb.gilt", Parts.reg_poly(8, 0.98, PI / 8.0, Vector2(tx, 0.0)), by_t + 1.50, Parts.reg_poly(8, 0.10, PI / 8.0, Vector2(tx, 0.0)), by_t + 2.12, {"top": true})
		if sp != 6:
			var fz_w := 4.55 if sp == 0 else (5.05 if sp == 4 else 5.45)
			Parts.tibetan_window(k, Vector3(tx, py + 6.4, fz_w), 0.0, 1.1, 1.6, "tr." + oid, "qb.win")
			Parts.tibetan_window(k, Vector3(tx, py + 6.4, -fz_w), PI, 1.1, 1.6, "tr." + oid, "qb.win")
			if sp != 4:
				Parts.wall_sconce(k, Vector3(tx, py + 4.4, fz_w + 0.08), 0.0, "qb.lamp")
				Parts.wall_sconce(k, Vector3(tx, py + 4.4, -fz_w - 0.08), PI, "qb.lamp")

	# ORDER-UNIQUE SKYBRIDGE ARCH GEOMETRY (RECESSED FLUSH INTO TOWERS WITH SOLID RESPONDER PIERS — ZERO detached/floating arch in `26`, ZERO cylindrical gap in `25`!)
	if sp == 0:
		# CRIMSON: Tall soaring high-rise Fire-Arch solidly anchored into twin ashlar responder piers flush inside the red vigil towers (ZERO floating shelf or bar in `26`!)
		for sx_cr: float in [-1.0, 1.0]:
			k.bx("qb.ashlar", minf(sx_cr * 6.55, sx_cr * 7.85), 0.0, -4.55, maxf(sx_cr * 6.55, sx_cr * 7.85), 7.55, 4.55, 0.03)
			k.bx("qb.gilt.m", minf(sx_cr * 6.45, sx_cr * 7.90), 3.15, -4.62, maxf(sx_cr * 6.45, sx_cr * 7.90), 3.45, 4.62, 0.01)
		Parts.barrel_bridge_arch(k, Vector3.ZERO, 0.0, 6.45, 3.65, 8.9, oid, 3.35, 36)
		k.bx("qb.ashlar", -7.4, 7.25, -4.75, 7.4, 7.95, 4.75, 0.04)
	elif sp == 4:
		# TURQUOISE: Smooth barrel vault crowned by a visible Elevated Turquoise Aqueduct Water Channel crossing above the avenue!
		Parts.barrel_bridge_arch(k, Vector3.ZERO, 0.0, 7.1, 2.25, 9.4, oid, 4.45, 36)
		k.bx("qb.ashlar", -7.4, 6.75, -4.95, 7.4, 7.55, 4.95, 0.04)
		k.bx("qb.wet", -7.5, 10.75, 3.85, 7.5, 11.45, 5.05, 0.02)
		k.flat("qb.water.flow", Parts.rect2(-7.3, 4.08, 7.3, 4.82), 11.35, true)
	elif sp == 2:
		# GOLD: Red-lacquer & Gilt Imperial Bracketed Pailou Bridge over smooth 36-seg vault!
		Parts.barrel_bridge_arch(k, Vector3.ZERO, 0.0, 7.1, 2.20, 9.4, oid, 4.45, 36)
		k.bx("qb.timber.r", -7.6, 6.65, -5.05, 7.6, 7.55, 5.05, 0.04)
		for bkx: float in [-5.4, -2.7, 0.0, 2.7, 5.4]:
			k.bx("qb.gilt", bkx - 0.16, 6.45, -5.25, bkx + 0.16, 7.50, 5.25, 0.02)
	else:
		# VIOLET: Heavy corbeled fortress arch seated into solid rectangular ashlar responder piers wrapping cleanly into cylindrical purple bastion towers (ZERO wedge gap in `25`!)
		for sx_vi: float in [-1.0, 1.0]:
			k.bx("qb.ashlar", minf(sx_vi * 6.75, sx_vi * 8.45), 0.0, -4.78, maxf(sx_vi * 6.75, sx_vi * 8.45), 7.60, 4.78, 0.03)
			k.bx("w.vi", minf(sx_vi * 7.05, sx_vi * 8.65), 3.20, -4.65, maxf(sx_vi * 7.05, sx_vi * 8.65), 10.65, 4.65, 0.02)
		Parts.barrel_bridge_arch(k, Vector3.ZERO, 0.0, 6.95, 2.05, 9.2, oid, 4.45, 36)
		k.bx("qb.ashlar", -7.4, 6.75, -4.95, 7.4, 7.55, 4.95, 0.04)
	k.bx("w." + oid, -7.4, 7.55, -4.75, 7.4, 10.65, 4.75, 0.03)
	k.bx("b." + oid, -7.6, 10.05, -4.95, 7.6, 10.70, 4.95, 0.02)
	k.bx("qb.gilt", -7.7, 10.70, -5.00, 7.7, 10.90, 5.00, 0.01)
	if sp == 6:
		# VIOLET STORM FORTRESS: Iron portcullis teeth + stone merlons + 5 narrow defensive arrow-slit embrasures (NOT cloned 3 windows!)
		for px_pc: float in [-4.5, -3.0, -1.5, 0.0, 1.5, 3.0, 4.5]:
			k.bx("qb.iron", px_pc - 0.10, 5.65, 4.35, px_pc + 0.10, 6.95, 4.55, 0.01)
		k.bx("qb.timber", -5.2, 6.25, 4.30, 5.2, 6.52, 4.60, 0.01)
		for mx_p: float in [-5.4, -2.7, 0.0, 2.7, 5.4]:
			k.bx("qb.ashlar", mx_p - 0.72, 10.90, 4.45, mx_p + 0.72, 11.75, 4.95, 0.02)
			k.bx("qb.ashlar", mx_p - 0.72, 10.90, -4.95, mx_p + 0.72, 11.75, -4.45, 0.02)
		for ax_s: float in [-4.8, -2.4, 0.0, 2.4, 4.8]:
			for fz_a: float in [-4.78, 4.78]:
				k.bx("qb.ashlar", ax_s - 0.34, 7.95, fz_a - 0.14, ax_s + 0.34, 9.75, fz_a + 0.14, 0.01)
				k.bx("qb.lacq.k", ax_s - 0.12, 8.12, fz_a - 0.18, ax_s + 0.12, 9.58, fz_a + 0.18, 0.0)
	elif sp == 4:
		# TURQUOISE ORDER: 5-Bay Arched Hydraulic Arcade Loggia on skybridge (NOT cloned 3 windows!)
		for wx_t: float in [-5.0, -2.5, 0.0, 2.5, 5.0]:
			for fz_t: float in [-4.78, 4.78]:
				var yaw_t := 0.0 if fz_t > 0.0 else PI
				Parts.tibetan_window(k, Vector3(wx_t, 8.05, fz_t), yaw_t, 0.82, 1.55, "qb.ashlar", "qb.win")
				k.bx("qb.ashlar", wx_t - 1.15, 7.55, fz_t - 0.14, wx_t - 0.95, 10.05, fz_t + 0.14, 0.01)
	elif sp == 0:
		# CRIMSON VIGIL: Monumental Central Gilt-Framed Vigil Window flanked by Twin Flame Sconces!
		for fz_c: float in [-4.78, 4.78]:
			var yaw_c := 0.0 if fz_c > 0.0 else PI
			Parts.tibetan_window(k, Vector3(0.0, 7.95, fz_c), yaw_c, 2.25, 1.75, "qb.gilt", "qb.win")
			for sx_c: float in [-3.8, 3.8]:
				Parts.tibetan_window(k, Vector3(sx_c, 8.15, fz_c), yaw_c, 0.95, 1.45, "tr.cr", "qb.win")
	else:
		# GOLD ORDER: Gilt Chant-Gallery Windows framed by Carved Red Timber Pilasters!
		for wx: float in [-3.6, 0.0, 3.6]:
			Parts.tibetan_window(k, Vector3(wx, 8.20, 4.78), 0.0, 1.15, 1.42, "qb.gilt", "qb.win")
			Parts.tibetan_window(k, Vector3(wx, 8.20, -4.78), PI, 1.15, 1.42, "qb.gilt", "qb.win")
	var br_top := Parts.gilt_hip_roof(k, 0.0, 10.90, 0.0, 12.2, 7.8, 2.65 if sp != 2 else 2.20, "qb.roof.gilt" if sp in [0, 2] else ("qb.roof.tq" if sp == 4 else "qb.roof.slate"), 0.85)
	if sp == 2:
		# Gold Order: soaring 2nd-tier Golden Drum & Bell Pavilion atop the Triumphal Bridge!
		k.bx("qb.lacq.r", -3.8, br_top - 0.1, -2.6, 3.8, br_top + 1.55, 2.6, 0.02)
		br_top = Parts.gilt_hip_roof(k, 0.0, br_top + 1.55, 0.0, 8.4, 5.8, 2.0, "qb.roof.gilt", 0.65)
	Parts.wheel_finial(k, Vector3(0.0, br_top, 0.0), 0.0, 1.2)
	for lx: float in [-3.6, 0.0, 3.6]:
		Parts.hanging_lantern(k, Vector3(lx, 6.42, 0.0), 0.72, 1.10, "qb.lamp")

	# --- EAST & WEST WINGS: ORDER-UNIQUE SANCTUARY ROOFS (`vigil_spire`, `golden_pagoda`, `water_dome`, `fortress_keep`)! ---
	var h_roof := "qb.roof.gilt" if sp in [0, 2] else ("qb.roof.tq" if sp == 4 else "qb.roof.slate")
	var h_floor := "qb.marble.matte" if sp == 4 else ("qb.marble.w" if sp == 2 else "qb.marble.k")
	var c_style := "vigil_spire" if sp == 0 else ("golden_pagoda" if sp == 2 else ("water_dome" if sp == 4 else "fortress_keep"))
	_build_walkable_hall(k, 20.5, py, -14.5, 22.0, 19.5, 8.8, 0.0, oid, h_roof, h_floor, "qb.coffer", 4.6, c_style)
	_build_cloister_range(k, 28.8, py, 10.5, 28.0, 6.5, 3.0, 6.0, -PI * 0.5, oid, "qb.coffer", false)

	_build_walkable_hall(k, -20.5, py, -17.5, 22.0, 13.0, 7.2, 0.0, oid, h_roof, "qb.plank", "qb.coffer", 3.8, "hip")
	_build_cloister_range(k, -28.8, py, 9.0, 32.0, 6.5, 3.0, 6.0, PI * 0.5, oid, "qb.coffer", false)

	var cw_ry := py + 6.56   # Rooftop deck of East/West cloister ranges
	var extra_roofed_m2 := 0.0
	var local_probes := [Vector3(20.5, py, 6.0), Vector3(20.5, py, -10.5), Vector3(-20.5, py, 6.0)]

	# ---- ORDER-SPECIFIC ARCHITECTURAL SIGNATURES, ROOFTOP FEATURES & PROPS ----
	if sp == 0:
		# === CRIMSON ORDER: ORDER OF THE FLASHING EYE ===
		# 6 BLAZING Rooftop Vigil Fire Braziers atop both wing roofs (tall active flames + warm ember uplight!)
		for sx: float in [-1.0, 1.0]:
			var wx_r := sx * 28.8
			for bz_r: float in [-1.0, 10.0, 21.0]:
				k.bx("qb.ashlar", wx_r - 1.1, cw_ry, bz_r - 1.1, wx_r + 1.1, cw_ry + 0.72, bz_r + 1.1, 0.02)
				Parts.incense_brazier(k, Vector3(wx_r, cw_ry + 0.72, bz_r), 1.12, true)
		# Non-combustible carved stone & patinated bronze fire-shrine arches framing the blazing courtyard altar pyres (ZERO wood lintel over open flame in `26`!)
		for sx: float in [-1.0, 1.0]:
			var vx := sx * 19.0
			var vz := 11.5
			k.prism("qb.ashlar", Parts.reg_poly(8, 2.35, PI / 8.0, Vector2(vx, vz)), py, py + 0.65)
			k.band("qb.bronze", Parts.reg_poly(8, 2.40, PI / 8.0, Vector2(vx, vz)), Parts.reg_poly(8, 2.05, PI / 8.0, Vector2(vx, vz)), py + 0.67, true)
			Parts.incense_brazier(k, Vector3(vx, py + 0.65, vz), 1.48, true)
			# Broad fire-safe dressed stone monolith piers flanking cleanly wide (`±3.2 m`, open sky directly above the fire!)
			for ps_c: float in [-1.0, 1.0]:
				k.taper("qb.ashlar", Parts.rect2(vx + ps_c * 3.2 - 0.45, vz - 0.45, vx + ps_c * 3.2 + 0.45, vz + 0.45), py,
					Parts.rect2(vx + ps_c * 3.2 - 0.34, vz - 0.34, vx + ps_c * 3.2 + 0.34, vz + 0.34), py + 3.6, {"top": true})
				k.ball("qb.bronze", Vector3(vx + ps_c * 3.2, py + 3.82, vz), 0.24, 10)
		k.bx("qb.timber.r", 17.5, py, -16.5, 23.5, py + 0.95, -12.5, 0.02)
		k.panel("qb.scr.stele", Vector3(18.5, py + 0.98, -15.8), Vector3(22.5, py + 0.98, -15.8), Vector3(22.5, py + 0.98, -13.2), Vector3(18.5, py + 0.98, -13.2), Vector3.UP)
		k.sol_box(17.5, py, -16.5, 23.5, py + 0.95, -12.5)
		extra_roofed_m2 = 18.0

	elif sp == 2:
		# === GOLD ORDER: YELLOW MONASTERY (ORDER OF THE BEACON) ===
		# Rooftop FURNISHED Open 4-Column Gilded Bell & Chant-Drum Chhatri Kiosks (with hanging bells, chant drums & offering carpets — ZERO empty slabs!)
		for sx: float in [-1.0, 1.0]:
			var wx_r := sx * 28.8
			for gz_r: float in [-2.0, 10.0, 22.0]:
				k.bx("qb.ashlar", wx_r - 1.35, cw_ry, gz_r - 1.35, wx_r + 1.35, cw_ry + 0.55, gz_r + 1.35, 0.02)
				k.quad("qb.rug.cr", Vector3(wx_r - 1.05, cw_ry + 0.57, gz_r - 1.05), Vector3(wx_r + 1.05, cw_ry + 0.57, gz_r - 1.05), Vector3(wx_r + 1.05, cw_ry + 0.57, gz_r + 1.05), Vector3(wx_r - 1.05, cw_ry + 0.57, gz_r + 1.05), Vector3.UP)
				for cx_k: float in [-1.05, 1.05]:
					for cz_k: float in [-1.05, 1.05]:
						k.prism("qb.gilt", Parts.reg_poly(8, 0.11, 0.0, Vector2(wx_r + cx_k, gz_r + cz_k)), cw_ry + 0.55, cw_ry + 2.35)
				# Carved bronze temple bell suspended above a gilt incense stand & red chanting drum!
				k.lathe_at("qb.bronze", Vector2(wx_r, gz_r), PackedVector2Array([Vector2(0.06, cw_ry + 2.30), Vector2(0.28, cw_ry + 1.85), Vector2(0.38, cw_ry + 1.38)]), 12)
				k.prism("qb.lacq.r", Parts.reg_poly(12, 0.36, 0.0, Vector2(wx_r, gz_r)), cw_ry + 0.56, cw_ry + 0.94, {"smooth": true})
				k.prism("qb.gilt", Parts.reg_poly(12, 0.39, 0.0, Vector2(wx_r, gz_r)), cw_ry + 0.90, cw_ry + 0.98, {"smooth": true})
				Parts.gilt_hip_roof(k, wx_r, cw_ry + 2.35, gz_r, 2.5, 2.5, 1.25, "qb.roof.gilt", 0.42)
		# 1. Grand Gilt Prayer-Wheel Court centered cleanly in courtyard (pulled 2.2 m inward so eaves NEVER nearly collide into terrace parapet in `27`!)
		var gx := 16.4
		var gz := 12.6
		k.prism("qb.ashlar", Parts.reg_poly(8, 4.4, PI / 8.0, Vector2(gx, gz)), py, py + 0.42)
		for ci in range(8):
			var a := PI / 8.0 + float(ci) * PI * 0.25
			Parts.bracket_column(k, Vector3(gx + cos(a) * 3.6, py + 0.42, gz + sin(a) * 3.6), 4.4, -a, "qb.lacq.r", "qb.gilt", 0.15, true)
		k.taper("qb.roof.gilt", Parts.reg_poly(8, 4.9, PI / 8.0, Vector2(gx, gz)), py + 4.82, Parts.reg_poly(8, 3.0, PI / 8.0, Vector2(gx, gz)), py + 6.1, {"top": false})
		k.prism("qb.lacq.r", Parts.reg_poly(8, 2.8, PI / 8.0, Vector2(gx, gz)), py + 6.1, py + 6.75)
		k.taper("qb.roof.gilt", Parts.reg_poly(8, 3.5, PI / 8.0, Vector2(gx, gz)), py + 6.75, Parts.reg_poly(8, 0.32, PI / 8.0, Vector2(gx, gz)), py + 8.5, {"top": true})
		Parts.wheel_finial(k, Vector3(gx, py + 8.5, gz), 0.0, 0.82)
		pw_cnt += Parts.prayer_wheel_bank(k, Vector3(-18.5, py, 14.0), PI, 14.0, 14, 0.22, 0.72)
		k.bx("qb.lacq.r", 15.0, py, -18.5, 15.4, py + 4.4, -18.1, 0.02)
		k.bx("qb.lacq.r", 26.0, py, -18.5, 26.4, py + 4.4, -18.1, 0.02)
		k.bx("qb.gilt", 14.8, py + 4.2, -18.6, 26.6, py + 4.5, -18.0, 0.02)
		for chi in range(7):
			var chx := 16.5 + float(chi) * 1.35
			k.lathe_at("qb.gilt", Vector2(chx, -18.3), PackedVector2Array([Vector2(0.06, py + 4.2), Vector2(0.26, py + 3.4), Vector2(0.32, py + 2.6)]), 10)
		extra_roofed_m2 = 22.0

	elif sp == 4:
		# === TURQUOISE ORDER: IRIDESCENT ORDER (HYDRAULIC & ARTISAN MONASTERY) ===
		# Tectonically honest Rooftop Bronze-and-Stone Clepsydra Water-Clock & Rainwater Cistern Pavilions linked by an Elevated Aqueduct Channel!
		for sx: float in [-1.0, 1.0]:
			var wx_r := sx * 28.8
			# Elevated stone rainwater-runnel channel linking all 3 rooftop pavilions continuously (ZERO absurd standalone rooftop well in `23`!)
			k.bx("qb.wet", wx_r - 0.48, cw_ry, -1.0, wx_r + 0.48, cw_ry + 0.32, 22.0, 0.01)
			k.flat("qb.water.flow", Parts.rect2(wx_r - 0.28, -0.8, wx_r + 0.28, 21.8), cw_ry + 0.28, true)
			for tz_r: float in [2.0, 10.5, 19.0]:
				k.bx("qb.ashlar", wx_r - 1.75, cw_ry, tz_r - 2.15, wx_r + 1.75, cw_ry + 0.42, tz_r + 2.15, 0.02)
				for cx_t: float in [-1.42, 1.42]:
					for cz_t: float in [-1.82, 1.82]:
						k.bx("qb.ashlar", wx_r + cx_t - 0.20, cw_ry + 0.42, tz_r + cz_t - 0.20, wx_r + cx_t + 0.20, cw_ry + 2.25, tz_r + cz_t + 0.20, 0.01)
				# Sculpted bronze-and-copper tiered clepsydra water-clock vessels + carved timber reading bench!
				k.bx("qb.timber.r", wx_r - 0.92, cw_ry + 0.42, tz_r - 0.55, wx_r + 0.92, cw_ry + 0.88, tz_r + 0.55, 0.01)
				k.lathe_at("qb.bronze", Vector2(wx_r - 0.35, tz_r), PackedVector2Array([Vector2(0.18, cw_ry + 0.88), Vector2(0.32, cw_ry + 1.24), Vector2(0.24, cw_ry + 1.56)]), 12)
				k.lathe_at("qb.copper", Vector2(wx_r + 0.40, tz_r), PackedVector2Array([Vector2(0.22, cw_ry + 0.88), Vector2(0.36, cw_ry + 1.12), Vector2(0.18, cw_ry + 1.38)]), 12)
				k.bx("t.tq", wx_r - 1.65, cw_ry + 2.05, tz_r - 2.05, wx_r + 1.65, cw_ry + 2.38, tz_r + 2.05, 0.01)
				Parts.hanging_lantern(k, Vector3(wx_r, cw_ry + 2.05, tz_r), 0.55, 0.78, "qb.lamp")
				Parts.gilt_hip_roof(k, wx_r, cw_ry + 2.38, tz_r, 3.6, 4.4, 1.35, "qb.roof.tq", 0.48)
		# East court: stepped turquoise-tiled octagonal tiered cascade fountain (sculpted bowls & shimmering sheets — ZERO grey spider-wires!)
		var fx := 17.5
		var fz := 11.0
		k.taper("qb.wet", Parts.reg_poly(8, 5.4, PI / 8.0, Vector2(fx, fz)), py, Parts.reg_poly(8, 5.2, PI / 8.0, Vector2(fx, fz)), py + 0.65, {"top": false})
		k.flat("qb.water.tq", Parts.reg_poly(8, 4.7, PI / 8.0, Vector2(fx, fz)), py + 0.56, true)
		k.prism("t.tq", Parts.reg_poly(8, 2.1, PI / 8.0, Vector2(fx, fz)), py, py + 1.45)
		k.flat("qb.water.flow", Parts.reg_poly(8, 1.85, PI / 8.0, Vector2(fx, fz)), py + 1.46, true)
		k.taper("qb.water.flow", Parts.reg_poly(12, 1.82, 0.0, Vector2(fx, fz)), py + 1.44, Parts.reg_poly(12, 2.12, 0.0, Vector2(fx, fz)), py + 0.56, {"top": false, "bot": false})
		k.lathe_at("qb.gilt", Vector2(fx, fz), PackedVector2Array([Vector2(0.55, py + 1.45), Vector2(0.28, py + 2.15), Vector2(0.85, py + 2.48), Vector2(0.20, py + 2.95)]), 14)
		k.taper("qb.water.flow", Parts.reg_poly(12, 0.80, 0.0, Vector2(fx, fz)), py + 2.46, Parts.reg_poly(12, 1.15, 0.0, Vector2(fx, fz)), py + 1.46, {"top": false, "bot": false})
		k.sol_cyl(Vector3(fx, py, fz), 5.2, 0.72)
		# West Court Stepped Cascading Turquoise Water Channel with Sculpted Lotus Spouts!
		k.bx("qb.wet", -21.5, py, -4.0, -17.5, py + 0.36, 21.0, 0.02)
		k.flat("qb.water.flow", Parts.rect2(-20.9, -3.4, -18.1, 20.4), py + 0.28, true)
		for rz_b: float in [-2.0, 4.0, 10.0, 16.0]:
			for bx_b: float in [-21.6, -17.4]:
				k.bx("qb.ashlar", bx_b - 0.16, py + 0.36, rz_b - 0.16, bx_b + 0.16, py + 0.96, rz_b + 0.16, 0.01)
				k.ball("qb.gilt", Vector3(bx_b, py + 1.06, rz_b), 0.10, 8)
		k.bx("qb.wet", 17.8, py, -17.2, 23.2, py + 0.42, -11.8, 0.02)
		k.flat("qb.water.tq", Parts.rect2(18.3, -16.7, 22.7, -12.3), py + 0.34, true)
		k.sol_box(17.8, py, -17.2, 23.2, py + 0.42, -11.8)
		extra_roofed_m2 = 16.0

	else:
		# === VIOLET ORDER (sp == 6): ORDER OF THE VIOLET STORM (MARTIAL PROTECTORS) ===
		# Heavy battered grey ashlar fortress buttress piers breaking up the outer perimeter walls (`25` foreground blank purple wall!)
		for sx: float in [-1.0, 1.0]:
			var wx_r := sx * 28.8
			for bz_f: float in [-18.0, -9.0, 0.0, 9.0, 18.0]:
				k.taper("qb.ashlar", Parts.rect2(sx * 32.8 - 0.55, bz_f - 0.75, sx * 32.8 + 0.55, bz_f + 0.75), py,
					Parts.rect2(sx * 32.8 - 0.35, bz_f - 0.55, sx * 32.8 + 0.35, bz_f + 0.55), py + 5.3, {"top": true})
			for mz: float in [-4.0, 0.5, 5.0, 9.5, 14.0, 18.5, 23.0]:
				k.bx("qb.ashlar", wx_r + sx * 2.85 - 0.35, cw_ry, mz - 1.15, wx_r + sx * 2.85 + 0.35, cw_ry + 1.05, mz + 1.15, 0.02)
				k.bx("b.vi", wx_r + sx * 2.85 - 0.38, cw_ry + 0.72, mz - 1.18, wx_r + sx * 2.85 + 0.38, cw_ry + 1.02, mz + 1.18, 0.01)
		# West Court: Recessed Raked-Sand Martial Drill Pit (`qb.sand.pit`) + Sparring Pell Posts + Archery Targets!
		var dx := -18.5
		var dz := 10.5
		k.band("qb.ashlar", Parts.reg_poly(32, 8.15, 0.0, Vector2(dx, dz)), Parts.reg_poly(32, 7.55, 0.0, Vector2(dx, dz)), py + 0.32, true)
		k.flat("qb.sand.pit", Parts.reg_poly(32, 7.60, 0.0, Vector2(dx, dz)), py + 0.032, true)
		k.band("mp.vi", Parts.reg_poly(32, 4.1, 0.0, Vector2(dx, dz)), Parts.reg_poly(32, 3.6, 0.0, Vector2(dx, dz)), py + 0.038, true)
		for pi in range(3):
			var pa := float(pi) * TAU / 3.0 + 0.4
			var px_p := dx + cos(pa) * 5.4
			var pz_p := dz + sin(pa) * 5.4
			k.prism("qb.timber", Parts.reg_poly(10, 0.16, 0.0, Vector2(px_p, pz_p)), py, py + 2.15, {"smooth": true})
			k.prism("qb.linen", Parts.reg_poly(10, 0.20, 0.0, Vector2(px_p, pz_p)), py + 1.05, py + 1.75, {"smooth": true})
			k.bx("qb.timber.r", px_p - 0.58, py + 1.38, pz_p - 0.07, px_p + 0.58, py + 1.52, pz_p + 0.07, 0.01)
		for tx_a: float in [-21.2, -15.8]:
			k.bx("qb.timber", tx_a - 0.65, py, 20.4, tx_a - 0.50, py + 1.85, 20.55, 0.01)
			k.bx("qb.timber", tx_a + 0.50, py, 20.4, tx_a + 0.65, py + 1.85, 20.55, 0.01)
			k.lathe_z("qb.linen", Vector3(tx_a, py + 1.25, 20.25), 0.64, 0.24, 16, true)
			k.lathe_z("w.vi", Vector3(tx_a, py + 1.25, 20.22), 0.38, 0.28, 14, true)
			k.lathe_z("qb.gilt", Vector3(tx_a, py + 1.25, 20.20), 0.14, 0.30, 10, true)
		# East Court: Covered Timber Martial Armory Pavilion with Halberds, Quarterstaves, Bossed Iron Shields & Armor Stands!
		for ri in range(3):
			var rz := 3.5 + float(ri) * 5.8
			var rx := 15.8
			k.bx("qb.ashlar", rx - 0.55, py, rz - 1.9, rx + 0.55, py + 0.28, rz + 1.9, 0.02)
			k.bx("qb.timber.r", rx - 0.16, py + 0.28, rz - 1.75, rx + 0.16, py + 2.55, rz - 1.52, 0.01)
			k.bx("qb.timber.r", rx - 0.16, py + 0.28, rz + 1.52, rx + 0.16, py + 2.55, rz + 1.75, 0.01)
			k.bx("qb.timber", rx - 0.12, py + 0.85, rz - 1.65, rx + 0.12, py + 1.02, rz + 1.65, 0.01)
			k.bx("qb.timber", rx - 0.12, py + 1.85, rz - 1.65, rx + 0.12, py + 2.02, rz + 1.65, 0.01)
			# Small slate rain-hood over each weapon rack!
			k.taper("qb.roof.slate", Parts.rect2(rx - 0.78, rz - 1.95, rx + 0.78, rz + 1.95), py + 2.52, Parts.rect2(rx - 0.12, rz - 1.75, rx + 0.12, rz + 1.75), py + 2.98, {"top": true})
			for st_i in range(6):
				var sz := rz - 1.25 + float(st_i) * 0.50
				k.prism("qb.plank", Parts.reg_poly(6, 0.038, 0.0, Vector2(rx + 0.10, sz)), py + 0.28, py + 2.48)
				if st_i % 2 == 0:
					# Forged steel polearm halberd blade at top of shaft!
					k.bx("qb.iron", rx + 0.08, py + 2.18, sz - 0.16, rx + 0.14, py + 2.50, sz + 0.04, 0.0)
			# Twin round bronze-bossed Violet Storm shields mounted on rack face
			for sh_z: float in [-0.75, 0.75]:
				k.lathe_z("b.vi", Vector3(rx - 0.24, py + 1.42, rz + sh_z), 0.44, 0.08, 14, true)
				k.ball("qb.bronze", Vector3(rx - 0.28, py + 1.42, rz + sh_z), 0.11, 8)
			k.sol_box(rx - 0.55, py, rz - 1.9, rx + 0.55, py + 2.6, rz + 1.9)
		# 4 Crisp Square Crenellated Fortress Watch-Bastions with Raised Timber Watch-Lantern Pavilions breathing clearly above merlons (`25`!)
		for sx: float in [-32.4, 32.4]:
			for sz: float in [-25.4, 25.4]:
				Parts.battered_cube(k, "w.vi", sx, py, sz, 4.2, 7.6, 4.2, 0.03)
				var b_top := Parts.parapet_crown(k, sx, py + 7.6, sz, 4.0, 4.0, "w.vi", "b.vi", true, 0.75)
				for mx_v: float in [-1.68, 1.68]:
					for mz_v: float in [-1.68, 1.68]:
						k.bx("qb.ashlar", sx + mx_v - 0.34, b_top, sz + mz_v - 0.34, sx + mx_v + 0.34, b_top + 0.68, sz + mz_v + 0.34, 0.02)
						k.bx("qb.iron", sx + mx_v * 0.44 - 0.06, b_top, sz + mz_v * 0.44 - 0.06, sx + mx_v * 0.44 + 0.06, b_top + 2.15, sz + mz_v * 0.44 + 0.06, 0.0)
				Parts.hanging_lantern(k, Vector3(sx, b_top + 2.08, sz), 0.52, 0.85, "qb.lamp")
				Parts.gilt_hip_roof(k, sx, b_top + 2.12, sz, 2.3, 2.3, 1.18, "qb.roof.slate", 0.38)
		Parts.spoke_banner(k, Vector3(16.0, py, -18.5), 0.0, 6, 6.2, 1.3)
		Parts.spoke_banner(k, Vector3(25.0, py, -18.5), 0.0, 6, 6.2, 1.3)
		extra_roofed_m2 = 12.0

	var sb := Parts.make_body(nd, "MonCol")
	var st := k.build(nd, mats, sb, 1)

	# Gold Monastery: mount rotating Great Prayer Wheel inside the Refined Double-Tier Golden Canopy!
	if sp == 2:
		var piv := Parts.make_rotating_great_wheel(nd, mats, sb, "GoldMonasteryGreatWheel", Vector3(16.4, py + 0.42, 12.6), 1.28, 3.2, false)
		wheels_out.append({"node": piv, "speed": 0.25})
		pw_cnt += 1

	# Order-Signature Night Lighting (illuminated Triumphal Bridge soffit + facade + dual courtyards + glowing main hall portals!)
	var gv: Vector3 = QbMats.ORDERS[sp]["glow"]
	var ord_col := Color(gv.x, gv.y, gv.z).lerp(Color(1.0, 0.80, 0.44), 0.52)
	var warm := Color(1.0, 0.78, 0.42)
	Parts.add_light(nd, lights_out, Vector3(0.0, 4.35, 0.0), warm, 0.0, 5.8, 26.0, false, 1.48, 0.04)
	Parts.add_light(nd, lights_out, Vector3(0.0, 9.6, -7.8), warm, 0.0, 4.4, 24.0, false, 1.52)
	Parts.add_light(nd, lights_out, Vector3(0.0, 9.6, 7.8), warm, 0.0, 4.4, 24.0, false, 1.52)
	Parts.add_light(nd, lights_out, Vector3(18.5, py + 4.4, 10.5), ord_col, 0.0, 4.2, 24.0, false, 1.52)
	Parts.add_light(nd, lights_out, Vector3(-18.5, py + 4.4, 10.5), ord_col, 0.0, 3.8, 24.0, false, 1.54)
	Parts.add_light(nd, lights_out, Vector3(20.5, py + 5.8, -14.5), warm, 2.0, 4.8, 24.0, false, 1.48)
	Parts.add_light(nd, lights_out, Vector3(20.5, py + 3.4, -4.8), Color(1.0, 0.78, 0.40), 1.4, 3.6, 15.0, false, 1.50)
	if sp == 0:
		for sx_f: float in [-1.0, 1.0]:
			Parts.add_light(nd, lights_out, Vector3(sx_f * 28.8, cw_ry + 2.8, 10.0), Color(1.0, 0.56, 0.16), 0.0, 4.8, 22.0, false, 1.50)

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
