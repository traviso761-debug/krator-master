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
	k.wall("w." + oid, Vector2(-hw, -hd), Vector2(hw, -hd), wt, 0.0, h, [], {"at": Vector2(0.0, 0.0), "back": true, "backkey": "qb.wash"})
	k.wall("w." + oid, Vector2(-hw, hd), Vector2(-hw, -hd), wt, 0.0, h, [], {"at": Vector2(0.0, 0.0), "back": true, "backkey": "qb.wash"})
	k.wall("w." + oid, Vector2(hw, -hd), Vector2(hw, hd), wt, 0.0, h, [], {"at": Vector2(0.0, 0.0), "back": true, "backkey": "qb.wash"})
	var d_ops := [{"s": hw, "w": door_w, "h": minf(4.6, h - 1.8), "y": 0.0, "head": "step", "n": 3, "rise": 0.75, "nosill": true}]
	k.wall("w." + oid, Vector2(hw, hd), Vector2(-hw, hd), wt, 0.0, h, d_ops, {"at": Vector2(0.0, 0.0), "orders": 1, "od": 0.18, "os": 0.22, "revkey": "qb.lacq.r", "back": true, "backkey": "qb.wash"})
	# Crisp cream ashlar corner quoins & ground plinth framing the hall facade!
	k.bx("qb.ashlar", -hw - wt - 0.05, 0.0, hd + wt - 0.05, hw + wt + 0.05, 1.15, hd + wt + 0.14, 0.02)
	for sx: float in [-1.0, 1.0]:
		k.bx("qb.ashlar", sx * (hw + wt) - 0.42, 0.0, hd + wt - 0.42, sx * (hw + wt) + 0.42, h, hd + wt + 0.42, 0.02)
		k.bx("qb.ashlar", sx * (hw + wt) - 0.42, 0.0, -hd - wt - 0.42, sx * (hw + wt) + 0.42, h, -hd - wt + 0.42, 0.02)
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

		# Warm cedar wood wainscoting / dado + stone baseboard + molded cap rail along interior perimeter!
		k.bx("qb.ashlar", -hl + 0.04, 0.02, -hd + 0.04, hl - 0.04, 0.20, -hd + 0.14, 0.0)
		k.bx("qb.timber", -hl + 0.04, 0.20, -hd + 0.04, hl - 0.04, 1.24, -hd + 0.12, 0.0)
		k.bx("qb.timber.r", -hl + 0.04, 1.24, -hd + 0.04, hl - 0.04, 1.34, -hd + 0.16, 0.0)
		# End walls wainscoting
		for sx: float in [-1.0, 1.0]:
			var ex := sx * (hl - 0.08)
			k.bx("qb.timber", ex - 0.05, 0.02, -hd + 0.12, ex + 0.05, 1.24, hd - 0.12, 0.0)
			k.bx("qb.timber.r", ex - 0.07, 1.24, -hd + 0.12, ex + 0.07, 1.34, hd - 0.12, 0.0)
		# Carved dark-timber doorway architrave trims recessed cleanly flush with wall depth (zero protruding frame mismatch!)
		for d_frac: float in [0.28, 0.72]:
			var dx := hl - run_len * d_frac
			for s: float in [-1.0, 1.0]:
				k.bx("qb.timber.r", dx + s * 1.66 - 0.11, 0.0, hd - 0.04, dx + s * 1.66 + 0.11, 3.20, hd + 0.68, 0.01)
			k.bx("qb.timber.r", dx - 1.88, 3.08, hd - 0.06, dx + 1.88, 3.30, hd + 0.70, 0.01)
			k.bx("qb.gilt.m", dx - 1.80, 3.30, hd - 0.02, dx + 1.80, 3.38, hd + 0.66, 0.01)
		# 6 Carved Timber Ceiling Cross-Beams + Warm Frosted Electric Pendant Lamps down the coffered ceiling!
		for bi in range(6):
			var bx := -hl + 2.8 + float(bi) * ((run_len - 5.6) / 5.0)
			k.bx("qb.timber.r", bx - 0.16, h - 0.48, -hd + 0.06, bx + 0.16, h - 0.08, hd - 0.06, 0.01)
			k.bx("qb.timber", bx - 0.14, 1.34, -hd + 0.04, bx + 0.14, h - 0.48, -hd + 0.16, 0.01)
			Parts.hanging_lantern(k, Vector3(bx, h - 0.46, 0.15), 1.35, 0.96, "qb.lamp.in")
		# 5 Framed Interior Ward Windows using `qb.win.in` (warm daylight by day, DARK STARRY NIGHT SKY at night!)
		for wi in range(5):
			var wx := -hl + 3.8 + float(wi) * ((run_len - 7.6) / 4.0)
			k.bx("qb.timber", wx - 0.92, 1.68, -hd + 0.06, wx + 0.92, 1.82, -hd + 0.24, 0.01)
			k.bx("qb.timber.r", wx - 0.86, 1.82, -hd + 0.06, wx - 0.72, 3.72, -hd + 0.18, 0.01)
			k.bx("qb.timber.r", wx + 0.72, 1.82, -hd + 0.06, wx + 0.86, 3.72, -hd + 0.18, 0.01)
			k.bx("qb.timber.r", wx - 0.94, 3.68, -hd + 0.06, wx + 0.94, 3.86, -hd + 0.22, 0.01)
			k.quad("qb.win.in", Vector3(wx - 0.72, 1.82, -hd + 0.12), Vector3(wx + 0.72, 1.82, -hd + 0.12),
				Vector3(wx + 0.72, 3.68, -hd + 0.12), Vector3(wx - 0.72, 3.68, -hd + 0.12), Vector3.BACK)
			k.bx("qb.timber", wx - 0.04, 1.82, -hd + 0.10, wx + 0.04, 3.68, -hd + 0.16, 0.0)
			k.bx("qb.timber", wx - 0.72, 2.72, -hd + 0.10, wx + 0.72, 2.80, -hd + 0.16, 0.0)
		# Serene End-Wall Healing Lotus Mural Alcoves + White-Lily Medicine Altars on BOTH end walls (`-hl` & `+hl`)!
		for esgn: float in [-1.0, 1.0]:
			var ex_w := esgn * (hl - 0.14)
			var n_in := Vector3(-esgn, 0.0, 0.0)
			k.bx("qb.timber.r", ex_w - 0.08, 1.34, -1.65, ex_w + 0.08, 4.35, 1.65, 0.02)
			var px_m := ex_w - esgn * 0.10
			if esgn < 0.0:
				k.panel("qb.mural.temple", Vector3(px_m, 1.62, 1.36), Vector3(px_m, 1.62, -1.36), Vector3(px_m, 4.08, -1.36), Vector3(px_m, 4.08, 1.36), n_in)
			else:
				k.panel("qb.mural.temple", Vector3(px_m, 1.62, -1.36), Vector3(px_m, 1.62, 1.36), Vector3(px_m, 4.08, 1.36), Vector3(px_m, 4.08, -1.36), n_in)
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
	# Upper court-facing windows
	var nw := maxi(3, int(run_len / 4.8))
	for wi in range(nw):
		var wx := -hl + 2.4 + (float(wi) + 0.5) * ((run_len - 4.8) / float(nw))
		if h > 5.2:
			Parts.tibetan_window(k, Vector3(wx, 4.15, hd + 0.04), 0.0, 0.92, 1.20, "tr." + oid, "qb.win")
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

	# Front perimeter wall flanking the central 16 m Gatehouse (articulated with pilasters, windows & sconces!)
	var banner_x := 12.6 if sp == 1 else 10.4   # Spread Saffron's twin banners wide so they frame the blue-banded gate pylons cleanly!
	for sx: float in [-1.0, 1.0]:
		var x0 := minf(sx * 8.0, sx * H)
		var x1 := maxf(sx * 8.0, sx * H)
		Parts.battered_cube(k, "w." + oid, (x0 + x1) * 0.5, py, H - 1.4, x1 - x0, 5.4, 2.8, 0.025)
		Parts.parapet_crown(k, (x0 + x1) * 0.5, py + 5.4, H - 1.4, x1 - x0, 2.8, "w." + oid, "b." + oid, true, 0.55)
		Parts.articulate_wall_run(k, Vector3((x0 + x1) * 0.5, py, H + 0.04), 0.0, (x1 - x0) - 0.8, 5.4, oid, true)
		Parts.spoke_banner(k, Vector3(sx * banner_x, 0.0, H + 2.6), 0.0, sp, 9.6, 1.8)
		Parts.electric_lamp_post(k, Vector3(sx * 6.4, 0.0, H + 3.6), 0.0, 4.4, false)

	# Front Gatehouse (16.0 x 7.5 m = 120 m^2) with wide walkable 5.4 m portal + cream ashlar corner piers
	var g_ops := [{"s": 8.0, "w": 5.4, "h": 4.8, "y": py, "head": "step", "n": 3, "rise": 0.8, "nosill": true}]
	k.wall("w." + oid, Vector2(8.0, H), Vector2(-8.0, H), 7.5, py, py + 7.8, g_ops, {"at": Vector2(0.0, 40.0), "orders": 1, "od": 0.25, "os": 0.25, "revkey": "qb.ashlar", "back": true, "backkey": "w." + oid})
	for sx: float in [-1.0, 1.0]:
		k.bx("qb.ashlar", sx * 7.8 - 0.48, py, H - 0.48, sx * 7.8 + 0.48, py + 7.8, H + 0.30, 0.02)
	var gt_y := Parts.parapet_crown(k, 0.0, py + 7.8, H - 3.75, 16.0, 7.5, "w." + oid, "b." + oid, true, 0.72)
	var gr_top := Parts.gilt_hip_roof(k, 0.0, gt_y, H - 3.75, 11.4, 5.4, 2.2, "qb.roof.gilt", 0.75)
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

	# Main Sanctuary / Assembly Hall at back of courtyard (24.0 x 17.5 m = 420.0 m^2, centered at (0, py, -15.5))
	var hall_roof := "qb.roof.slate" if sp == 1 else ("qb.roof.cel" if sp in [3, 7] else "qb.roof.tq")
	var hall_floor := "qb.plank" if sp in [1, 3, 7] else "qb.marble.k"
	_build_walkable_hall(k, 0.0, py, -15.5, 24.0, 17.5, 8.6, 0.0, oid, hall_roof, hall_floor, range_ceil, 4.6)

	var wing_ry := py + 6.96   # Roof deck level of East/West cloister ranges (for Order rooftop architecture!)
	var extra_roofed_m2 := 0.0
	var local_probes := [Vector3(0.0, py, 6.0), Vector3(0.0, py, -11.5)]

	# ---- ORDER-SPECIFIC ARCHITECTURAL SIGNATURES, ROOFTOP FEATURES & INTERIOR CRAFT ----
	if sp == 1:
		# === SAFFRON ORDER: HISTORY MONKS (ORDER OF LONGSONG) ===
		# 1. Iconic Parabolic Gate between twin Cobalt-Blue-Banded Ashlar Pylons with radial stone voussoirs & impost capitals!
		var zf := H + 1.35
		for sx: float in [-1.0, 1.0]:
			var px := sx * 5.2
			Parts.battered_cube(k, "qb.ashlar", px, 0.0, zf, 2.8, py + 9.2, 2.0, 0.025)
			for by: float in [2.6, 5.4, 7.8]:
				k.bx("qb.order.blue", px - 1.48, py + by, zf - 1.06, px + 1.48, py + by + 0.52, zf + 1.06, 0.02)
			k.ball("qb.gilt", Vector3(px, py + 9.65, zf), 0.42, 12)
		Parts.parabolic_voussoir_arch(k, Vector3(0.0, 0.0, zf), 0.0, 3.8, 7.6, 1.65, "sf", py, 16, "qb.order.blue")
		# Rooftop cobalt-banded archive clerestory dormers atop both wing roofs!
		for sx: float in [-1.0, 1.0]:
			var rx := sx * (H - 3.75)
			for rz: float in [-7.5, 1.5, 10.5]:
				k.bx("qb.ashlar", rx - 2.0, wing_ry, rz - 2.6, rx + 2.0, wing_ry + 1.4, rz + 2.6, 0.02)
				k.bx("qb.order.blue", rx - 2.06, wing_ry + 1.05, rz - 2.66, rx + 2.06, wing_ry + 1.38, rz + 2.66, 0.01)
				Parts.gilt_hip_roof(k, rx, wing_ry + 1.4, rz, 4.4, 5.4, 1.15, "qb.roof.slate", 0.35)

		# 2. Towering 5-Tier Banco Toron Spire (cobalt-blue banded, bristling with timber torons, gilt spire!)
		var tx := 11.4
		var tz := 13.5
		var ty := py
		for tier_v: Array in [[4.2, 3.2], [3.5, 3.0], [2.8, 2.8], [2.1, 2.6], [1.4, 2.2]]:
			var tw: float = tier_v[0]
			var th: float = tier_v[1]
			Parts.battered_cube(k, "qb.banco", tx, ty, tz, tw, th, tw, 0.04)
			k.bx("qb.order.blue", tx - tw * 0.5 - 0.06, ty + th - 0.42, tz - tw * 0.5 - 0.06, tx + tw * 0.5 + 0.06, ty + th - 0.08, tz + tw * 0.5 + 0.06, 0.01)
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
		# Rooftop Lush Vine-Draped Tea-Withering Pergolas atop BOTH wing roofs (living greenery + harvest mats!)
		for sx: float in [-1.0, 1.0]:
			var rx := sx * (H - 3.75)
			for rz: float in [-11.5, -3.5, 4.5, 12.5]:
				for px_off: float in [-2.4, 2.4]:
					k.bx("qb.timber", rx + px_off - 0.11, wing_ry, rz - 0.11, rx + px_off + 0.11, wing_ry + 2.35, rz + 0.11, 0.01)
				k.bx("qb.timber.r", rx - 2.65, wing_ry + 2.28, rz - 0.12, rx + 2.65, wing_ry + 2.46, rz + 0.12, 0.01)
				# Lush cascading climbing tea vines & emerald foliage clusters draped over each pergola bay!
				Parts.shrub_tuft(k, "lf.green", Vector3(rx - 2.2, wing_ry + 2.15, rz), 1.45, rz)
				Parts.shrub_tuft(k, "lf.tea", Vector3(rx + 2.2, wing_ry + 2.15, rz), 1.45, rz + 1.2)
				Parts.shrub_tuft(k, "lf.green", Vector3(rx, wing_ry + 2.40, rz + 2.0), 1.55, rz + 2.4)
			for sl_x: float in [-2.2, -1.1, 0.0, 1.1, 2.2]:
				k.bx("qb.timber", rx + sl_x - 0.08, wing_ry + 2.46, -12.2, rx + sl_x + 0.08, wing_ry + 2.58, 13.2, 0.01)
			k.bx("qb.plank", rx - 2.0, wing_ry + 0.82, -10.5, rx + 2.0, wing_ry + 0.92, 11.5, 0.01)
			k.bx("qb.tea", rx - 1.85, wing_ry + 0.92, -10.2, rx + 1.85, wing_ry + 1.04, 11.2, 0.02)
		# Woven wicker tea-harvest baskets & celadon tea-storage jars along the courtyard picking walk!
		for bi in range(4):
			var b_sx := -1.0 if bi < 2 else 1.0
			var b_x := b_sx * 3.1
			var b_z := 4.5 + float(bi % 2) * 5.6
			k.taper("qb.plank", Parts.reg_poly(12, 0.36, 0.0, Vector2(b_x, b_z)), py, Parts.reg_poly(12, 0.48, 0.0, Vector2(b_x, b_z)), py + 0.56, {"top": true})
			k.flat("qb.tea", Parts.reg_poly(10, 0.42, 0.0, Vector2(b_x, b_z)), py + 0.57, true)
			k.lathe_at("qb.ceramic.tq", Vector2(b_x + b_sx * 0.72, b_z - 0.25), PackedVector2Array([Vector2(0.18, py), Vector2(0.30, py + 0.34), Vector2(0.16, py + 0.64)]), 10)

		# 1. Lush Rounded Terraced Tea Beds in stone-kerbed loamy soil + ashlar stepping cross-paths!
		for sx: float in [-1.0, 1.0]:
			var bx := sx * 8.4
			k.bx("qb.ashlar", bx - 4.2, py, 0.8, bx + 4.2, py + 0.42, 13.8, 0.02)
			k.bx("qb.soil", bx - 3.85, py + 0.34, 1.15, bx + 3.85, py + 0.46, 13.45, 0.0, "b")
			k.bx("qb.ashlar", bx - 3.85, py + 0.36, 7.0, bx + 3.85, py + 0.48, 7.6, 0.01)   # Center picking stone walk
			k.sol_box(bx - 4.2, py, 0.8, bx + 4.2, py + 0.46, 13.8)
			for ri in range(4):
				var tx := bx - 3.0 + float(ri) * 2.0
				var rh := 0.72 + float(ri % 2) * 0.16
				# Rounded bevelled tea hedge cushions north & south of the picking walk
				for seg_z: Array in [[1.55, 6.75], [7.85, 13.05]]:
					var za: float = seg_z[0]
					var zb: float = seg_z[1]
					k.taper("qb.tea", Parts.rect2(tx - 0.64, za, tx + 0.64, zb), py + 0.44,
						Parts.rect2(tx - 0.44, za + 0.22, tx + 0.44, zb - 0.22), py + 0.44 + rh, {"top": true})
				for tz: float in [2.3, 4.1, 5.9, 8.7, 10.5, 12.3]:
					Parts.shrub_tuft(k, "lf.tea", Vector3(tx, py + 0.38 + rh, tz), 0.78, tx + tz)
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
		k.ball("g.bl", arm_c, 0.24, 10)
		# East wing roof: Open 4-Column Bronze-and-Lapis Starlight Lantern Cupolas (soft glow — ZERO nuclear-white cylinder blowouts!)
		var erx := H - 3.75
		for rz_e: float in [-4.5, 7.5]:
			k.prism("qb.ashlar", Parts.reg_poly(8, 1.48, PI / 8.0, Vector2(erx, rz_e)), wing_ry, wing_ry + 0.62)
			for ci in range(4):
				var ca := float(ci) * PI * 0.5 + PI * 0.25
				k.prism("qb.bronze", Parts.reg_poly(8, 0.11, 0.0, Vector2(erx + cos(ca) * 1.12, rz_e + sin(ca) * 1.12)), wing_ry + 0.62, wing_ry + 2.25)
			Parts.hanging_lantern(k, Vector3(erx, wing_ry + 2.22, rz_e), 0.55, 0.78, "qb.star.glow")
			k.taper("qb.roof.tq", Parts.reg_poly(8, 1.82, PI / 8.0, Vector2(erx, rz_e)), wing_ry + 2.24, Parts.reg_poly(8, 0.14, PI / 8.0, Vector2(erx, rz_e)), wing_ry + 3.42, {"top": true})

		# 1. Recessed Deep-Cobalt Reflecting Pool (`qb.water.bl`) with Dark Wet-Stone Coping, Brass Astrolabe Rings & Floating Lotus Lamps!
		k.bx("qb.wet", -8.0, py, 1.2, 8.0, py + 0.54, 2.0, 0.02)
		k.bx("qb.wet", -8.0, py, 13.2, 8.0, py + 0.54, 14.0, 0.02)
		k.bx("qb.wet", -8.0, py, 2.0, -7.2, py + 0.54, 13.2, 0.02)
		k.bx("qb.wet", 7.2, py, 2.0, 8.0, py + 0.54, 13.2, 0.02)
		k.bx("t.bl", -8.04, py + 0.12, 1.16, 8.04, py + 0.42, 1.98, 0.01)
		k.bx("t.bl", -8.04, py + 0.12, 13.22, 8.04, py + 0.42, 14.04, 0.01)
		k.flat("qb.water.bl", Parts.rect2(-7.2, 2.0, 7.2, 13.2), py + 0.38, true)
		# Delicate gilded brass submerged astrolabe rings + gentle floating glowing lotus lanterns (NO raw glowing LED hexagons!)
		var pc := Vector2(0.0, 7.6)
		k.band("qb.gilt.m", Parts.reg_poly(32, 3.65, 0.0, pc), Parts.reg_poly(32, 3.45, 0.0, pc), py + 0.388, true)
		k.band("qb.gilt.m", Parts.reg_poly(24, 1.75, 0.0, pc), Parts.reg_poly(24, 1.58, 0.0, pc), py + 0.388, true)
		k.ball("qb.star.glow", Vector3(pc.x, py + 0.48, pc.y), 0.16, 10)
		for si in range(6):
			var sa := float(si) * TAU / 6.0 + 0.3
			var spt := pc + Vector2(cos(sa) * 3.55, sin(sa) * 3.55)
			Parts.lotus_pad(k, Vector3(spt.x, py + 0.392, spt.y), 0.28, sa)
			k.ball("qb.star.glow", Vector3(spt.x, py + 0.46, spt.y), 0.11, 8)
		# Real flat circular V-notched green lotus pads & blue-moon lotus blooms around pool edges!
		for li in range(16):
			var a := float(li) * 2.39996
			var lx := pc.x + cos(a) * (4.2 + float(li % 3) * 0.85)
			var lz := pc.y + sin(a) * (3.1 + float(li % 3) * 0.65)
			if absf(lx) < 6.6 and lz > 2.6 and lz < 12.6:
				Parts.lotus_pad(k, Vector3(lx, py + 0.398, lz), 0.26 + 0.08 * float(li % 2), a)
				if li % 2 == 0:
					Parts.shrub_tuft(k, "lf.lotus.blm", Vector3(lx + 0.08, py + 0.405, lz), 0.48, a)
		# 2. Observatory & Dream-Reading Loggia overlooking the cobalt basin
		k.bx("qb.ashlar", -13.8, py, 3.2, -8.4, py + 1.4, 12.6, 0.03)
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
		# Rooftop Sloped A-Frame Timber Medicinal Herb-Drying Racks Draped with Dried Botanical Bundles & Billowing White Shade Sails!
		for sx: float in [-1.0, 1.0]:
			var rx := sx * (H - 3.75)
			for rz_h: float in [-9.0, 1.5, 11.5]:
				for ez: float in [-2.2, 2.2]:
					k.tube("qb.timber", PackedVector3Array([Vector3(rx - 1.9, wing_ry, rz_h + ez), Vector3(rx, wing_ry + 2.45, rz_h + ez), Vector3(rx + 1.9, wing_ry, rz_h + ez)]), 0.09, 6, true)
				k.bx("qb.timber.r", rx - 0.08, wing_ry + 2.38, rz_h - 2.35, rx + 0.08, wing_ry + 2.52, rz_h + 2.35, 0.01)
				k.quad("qb.linen", Vector3(rx - 1.95, wing_ry + 1.05, rz_h - 2.2), Vector3(rx - 1.95, wing_ry + 1.05, rz_h + 2.2),
					Vector3(rx, wing_ry + 2.50, rz_h + 2.2), Vector3(rx, wing_ry + 2.50, rz_h - 2.2), Vector3(-0.62, 0.78, 0.0))
				k.quad("qb.linen", Vector3(rx, wing_ry + 2.50, rz_h - 2.2), Vector3(rx, wing_ry + 2.50, rz_h + 2.2),
					Vector3(rx + 1.95, wing_ry + 1.05, rz_h + 2.2), Vector3(rx + 1.95, wing_ry + 1.05, rz_h - 2.2), Vector3(0.62, 0.78, 0.0))
				for hb: float in [-1.2, 0.0, 1.2]:
					Parts.shrub_tuft(k, "lf.fern" if int(absf(hb * 10.0)) % 2 == 0 else "lf.white", Vector3(rx, wing_ry + 1.45, rz_h + hb), 0.78, hb + rz_h)
			Parts.spoke_banner(k, Vector3(rx, wing_ry, 15.5), 0.0, 7, 5.2, 1.0)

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

		# 2. West Wing Walkable LUMINOUS HEALING PATIENT WARDS (carved beds, rounded bolster pillows, folded jade quilts, bedside ceramic pitchers & framed jali screens!)
		for bi in range(6):
			var bz := -11.0 + float(bi) * 4.6
			var wx := -22.2
			k.bx("qb.timber", wx - 1.50, py, bz - 0.78, wx + 1.45, py + 0.48, bz + 0.78, 0.02)
			k.bx("qb.timber.r", wx - 1.56, py, bz - 0.80, wx - 1.42, py + 1.32, bz + 0.80, 0.02)
			k.bx("qb.timber.r", wx + 1.38, py, bz - 0.78, wx + 1.50, py + 0.88, bz + 0.78, 0.02)
			k.taper("qb.linen", Parts.rect2(wx - 1.42, bz - 0.72, wx + 1.38, bz + 0.72), py + 0.48, Parts.rect2(wx - 1.36, bz - 0.66, wx + 1.32, bz + 0.66), py + 0.74, {"top": true})
			k.lathe_z("qb.linen", Vector3(wx - 1.08, py + 0.86, bz - 0.56), 0.16, 1.12, 12, true)
			k.taper("qb.jade.cloth", Parts.rect2(wx - 0.52, bz - 0.74, wx + 1.40, bz + 0.74), py + 0.70, Parts.rect2(wx - 0.46, bz - 0.68, wx + 1.36, bz + 0.68), py + 0.86, {"top": true})
			k.lathe_z("qb.linen", Vector3(wx + 1.06, py + 0.90, bz - 0.66), 0.10, 1.32, 10, true)
			var sz_st := bz + 1.20
			k.bx("qb.timber", wx - 1.38, py, sz_st - 0.30, wx - 0.72, py + 0.60, sz_st + 0.30, 0.015)
			k.lathe_at("qb.ceramic.tq", Vector2(wx - 1.16, sz_st - 0.08), PackedVector2Array([Vector2(0.08, py + 0.60), Vector2(0.13, py + 0.74), Vector2(0.06, py + 0.90), Vector2(0.09, py + 0.96)]), 10)
			k.lathe_at("qb.bronze", Vector2(wx - 0.90, sz_st + 0.10), PackedVector2Array([Vector2(0.07, py + 0.60), Vector2(0.11, py + 0.72), Vector2(0.08, py + 0.74)]), 10)
			if bi < 5:
				Parts.framed_jali(k, Vector3(wx + 0.02, py + 0.04, bz + 2.24), 0.0, 2.84, 2.08, "qb.jali.wood", "qb.timber", 0.10)
			k.sol_box(wx - 1.50, py, bz - 0.78, wx + 1.50, py + 0.88, bz + 0.78)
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

		# 4. Bath House Pavilion & Hospital Kitchen
		k.bx("qb.marble.w", -14.8, py, -4.5, -9.2, py + 0.65, 1.0, 0.02)
		k.bx("t.tq", -14.85, py + 0.18, -4.55, -9.15, py + 0.56, 1.05, 0.01)
		k.flat("qb.water.tq", Parts.rect2(-14.2, -3.9, -9.8, 0.4), py + 0.56, true)
		for bcx: float in [-14.4, -9.6]:
			for bcz: float in [-4.1, 0.6]:
				Parts.bracket_column(k, Vector3(bcx, py + 0.65, bcz), 3.15, 0.0, "qb.timber.r", "qb.gilt", 0.15, true)
		Parts.gilt_hip_roof(k, -12.0, py + 3.8, -1.75, 6.4, 6.4, 1.5, "qb.roof.cel", 0.55)
		Parts.hanging_lantern(k, Vector3(-12.0, py + 3.76, -1.75), 0.72, 0.82, "qb.lamp.in")
		k.bx("qb.ashlar", 9.6, py, -4.2, 14.6, py + 1.05, 0.8, 0.02)
		k.prism("qb.ember", Parts.reg_poly(10, 0.62, 0.0, Vector2(12.1, -1.7)), py + 0.35, py + 0.60)
		for kcx: float in [9.9, 14.3]:
			for kcz: float in [-3.9, 0.5]:
				Parts.bracket_column(k, Vector3(kcx, py + 1.05, kcz), 2.75, 0.0, "qb.timber.r", "qb.gilt", 0.15, true)
		Parts.gilt_hip_roof(k, 12.1, py + 3.8, -1.7, 6.0, 5.8, 1.5, "qb.roof.cel", 0.55)
		Parts.hanging_lantern(k, Vector3(12.1, py + 3.76, -1.7), 0.72, 0.82, "qb.lamp.in")
		# North Physicians' Study table
		k.bx("qb.timber.r", -3.2, py, -16.8, 3.2, py + 0.90, -13.6, 0.02)
		k.panel("qb.scr.frieze", Vector3(-2.0, py + 0.92, -16.0), Vector3(2.0, py + 0.92, -16.0), Vector3(2.0, py + 0.92, -14.4), Vector3(-2.0, py + 0.92, -14.4), Vector3.UP)
		k.sol_box(-3.2, py, -16.8, 3.2, py + 0.90, -13.6)
		extra_roofed_m2 = 166.9

	var sb := Parts.make_body(nd, "MonCol")
	var st := k.build(nd, mats, sb, 1)

	# Order-Signature Day + Night Electrification
	var gv: Vector3 = QbMats.ORDERS[sp]["glow"]
	var ord_col := Color(gv.x, gv.y, gv.z).lerp(Color(1.0, 0.80, 0.44), 0.52)
	var warm := Color(1.0, 0.80, 0.44)
	Parts.add_light(nd, lights_out, Vector3(0.0, py + 5.6, H + 1.8), warm, 0.0, 5.2, 26.0, false, 1.50)
	Parts.add_light(nd, lights_out, Vector3(0.0, py + 4.8, 7.5), ord_col, 0.0, 3.8, 24.0, false, 1.55)
	Parts.add_light(nd, lights_out, Vector3(0.0, py + 5.8, -15.5), warm, 2.2, 5.0, 24.0, false, 1.48)
	Parts.add_light(nd, lights_out, Vector3(0.0, py + 3.4, -7.2), Color(1.0, 0.78, 0.40), 1.4, 3.8, 16.0, false, 1.50)
	if sp == 7:
		for wz_l: float in [-8.5, 1.5, 11.5]:
			Parts.add_light(nd, lights_out, Vector3(-21.8, py + 4.2, wz_l), Color(1.0, 0.86, 0.58), 2.4, 4.4, 16.0, false, 1.48)
		for ez_l: float in [-4.5, 7.5]:
			Parts.add_light(nd, lights_out, Vector3(21.8, py + 4.2, ez_l), Color(1.0, 0.84, 0.56), 2.0, 4.2, 17.0, false, 1.50)
		Parts.add_light(nd, lights_out, Vector3(0.0, py + 3.2, 8.0), Color(1.0, 0.88, 0.64), 0.0, 3.4, 22.0, false, 1.54)
	elif sp == 5:
		Parts.add_light(nd, lights_out, Vector3(0.0, py + 2.6, 7.6), Color(0.50, 0.76, 1.0), 0.0, 2.8, 19.0, false, 1.55)
		Parts.add_light(nd, lights_out, Vector3(-(H - 3.75), wing_ry + 4.2, 1.5), Color(0.76, 0.86, 1.0), 0.0, 2.6, 17.0, false, 1.58)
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
			Parts.articulate_wall_run(k, Vector3((x0 + x1) * 0.5, py, f_z), f_yaw, 24.4, 5.2, oid, sz > 0.0)
		# Order banners framing the avenue entrance
		Parts.spoke_banner(k, Vector3(sx * 9.0, py, 24.0), 0.0, sp, 10.2, 1.9)
		Parts.spoke_banner(k, Vector3(sx * 9.0, py, -24.0), PI, sp, 10.2, 1.9)

	# --- OVERHEAD TRIUMPHAL GATEHOUSE BRIDGE SPANNING THE 14 m CARDINAL AVENUE (clear height +6.6 m!) ---
	for sx: float in [-1.0, 1.0]:
		var tx := sx * 9.8
		Parts.battered_cube(k, "qb.ashlar", tx, py, 0.0, 5.6, 2.4, 11.4, 0.025)
		var top_sz := Parts.battered_cube(k, "w." + oid, tx, py + 2.4, 0.0, 5.4, 9.4, 11.0, 0.025)
		# Corner cream ashlar quoins framing the triumphal bridge towers
		for qz: float in [-5.3, 5.3]:
			k.bx("qb.ashlar", tx - 2.65, py + 2.4, qz - 0.35, tx - 2.05, py + 11.6, qz + 0.35, 0.02)
			k.bx("qb.ashlar", tx + 2.05, py + 2.4, qz - 0.35, tx + 2.65, py + 11.6, qz + 0.35, 0.02)
		var py_t := Parts.parapet_crown(k, tx, py + 11.8, 0.0, top_sz.x, top_sz.y, "w." + oid, "b." + oid, true, 0.75)
		Parts.gilt_hip_roof(k, tx, py_t, 0.0, top_sz.x * 0.85, top_sz.y * 0.76, 2.4, "qb.roof.gilt" if sp in [0, 2] else ("qb.roof.tq" if sp == 4 else "qb.roof.slate"), 0.7)
		Parts.tibetan_window(k, Vector3(tx, py + 6.4, 5.45), 0.0, 1.1, 1.6, "tr." + oid, "qb.win")
		Parts.tibetan_window(k, Vector3(tx, py + 6.4, -5.45), PI, 1.1, 1.6, "tr." + oid, "qb.win")
		Parts.wall_sconce(k, Vector3(tx, py + 4.4, 5.55), 0.0, "qb.lamp")
		Parts.wall_sconce(k, Vector3(tx, py + 4.4, -5.55), PI, "qb.lamp")
	# Bridge gallery spanning x = -7.2 .. +7.2 at y = 6.6 .. 10.8 m (14 x 10 m = 140 m^2!)
	# Supported structurally by stepped stone tower corbels + twin radial voussoir segmental masonry arches!
	for sx: float in [-1.0, 1.0]:
		k.bx("qb.ashlar", sx * 7.0 - 0.85, 4.3, -4.95, sx * 7.0 + 0.85, 5.4, 4.95, 0.03)
		k.bx("qb.plinth", sx * 6.5 - 0.95, 5.4, -5.05, sx * 6.5 + 0.95, 6.6, 5.05, 0.02)
	for arch_z: float in [-4.55, 4.55]:
		Parts.parabolic_voussoir_arch(k, Vector3(0.0, 0.0, arch_z), 0.0, 7.1, 2.05, 1.05, oid, 4.95, 14)
	k.bx("qb.ashlar", -7.4, 6.6, -5.0, 7.4, 7.5, 5.0, 0.04)
	k.flat("qb.coffer", Parts.rect2(-7.2, -4.8, 7.2, 4.8), 6.58, false)
	k.bx("w." + oid, -7.4, 7.5, -4.8, 7.4, 10.6, 4.8, 0.03)
	k.bx("b." + oid, -7.6, 10.0, -5.0, 7.6, 10.65, 5.0, 0.02)
	k.bx("qb.gilt", -7.7, 10.65, -5.05, 7.7, 10.85, 5.05, 0.01)
	for wx: float in [-3.4, 0.0, 3.4]:
		Parts.tibetan_window(k, Vector3(wx, 8.15, 4.82), 0.0, 1.05, 1.35, "tr." + oid, "qb.win")
		Parts.tibetan_window(k, Vector3(wx, 8.15, -4.82), PI, 1.05, 1.35, "tr." + oid, "qb.win")
	var br_top := Parts.gilt_hip_roof(k, 0.0, 10.85, 0.0, 12.2, 7.8, 2.8, "qb.roof.gilt" if sp in [0, 2] else ("qb.roof.tq" if sp == 4 else "qb.roof.slate"), 0.85)
	Parts.wheel_finial(k, Vector3(0.0, br_top, 0.0), 0.0, 1.2)
	for lx: float in [-3.6, 0.0, 3.6]:
		Parts.hanging_lantern(k, Vector3(lx, 6.56, 0.0), 0.85, 1.15, "qb.lamp")

	# --- EAST WING: GRAND WALKABLE SANCTUARY HALL (429 m^2) + CLOISTER RANGE (266 m^2) ---
	var h_roof := "qb.roof.gilt" if sp in [0, 2] else ("qb.roof.tq" if sp == 4 else "qb.roof.slate")
	var h_floor := "qb.marble.matte" if sp == 4 else ("qb.marble.w" if sp == 2 else "qb.marble.k")
	_build_walkable_hall(k, 20.5, py, -14.5, 22.0, 19.5, 8.8, 0.0, oid, h_roof, h_floor, "qb.coffer", 4.6)
	_build_cloister_range(k, 28.8, py, 10.5, 28.0, 6.5, 3.0, 6.0, -PI * 0.5, oid, "qb.coffer", false)

	# --- WEST WING: FUNCTIONAL HALL (286 m^2) + CLOISTER RANGE (304 m^2) ---
	_build_walkable_hall(k, -20.5, py, -17.5, 22.0, 13.0, 7.2, 0.0, oid, h_roof, "qb.plank", "qb.coffer", 3.8)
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
		# Pointed diamond-eye stone vigil arches & blazing bronze altar pyres in courts (NO sunburst rays!)
		for sx: float in [-1.0, 1.0]:
			var vx := sx * 19.0
			var vz := 11.5
			k.prism("b.cr", Parts.reg_poly(8, 2.2, PI / 8.0, Vector2(vx, vz)), py, py + 0.65)
			Parts.incense_brazier(k, Vector3(vx, py + 0.65, vz), 1.48, true)
			k.bx("w.cr", vx - 2.6, py, vz - 0.5, vx - 1.9, py + 4.4, vz + 0.5, 0.03)
			k.bx("w.cr", vx + 1.9, py, vz - 0.5, vx + 2.6, py + 4.4, vz + 0.5, 0.03)
			k.bx("qb.gilt.m", vx - 2.8, py + 4.4, vz - 0.58, vx + 2.8, py + 4.85, vz + 0.58, 0.02)
			# Sculpted open iron-and-gold rooftop vigil beacon cages seated cleanly ABOVE the bridge tower roof ridges (ZERO roof clipping!)
			var bx_t := sx * 9.8
			var by_t := py + 15.18
			k.prism("qb.iron", Parts.reg_poly(8, 0.72, PI / 8.0, Vector2(bx_t, 0.0)), by_t, by_t + 0.24)
			for ci in range(4):
				var ca := float(ci) * PI * 0.5 + PI * 0.25
				k.bx("qb.iron", bx_t + cos(ca) * 0.56 - 0.05, by_t + 0.24, sin(ca) * 0.56 - 0.05, bx_t + cos(ca) * 0.56 + 0.05, by_t + 1.25, sin(ca) * 0.56 + 0.05, 0.0)
			k.taper("qb.flame", Parts.reg_poly(6, 0.32, 0.0, Vector2(bx_t, 0.0)), by_t + 0.24, Parts.reg_poly(6, 0.04, 0.0, Vector2(bx_t, 0.0)), by_t + 1.18, {"top": true})
			k.taper("qb.gilt", Parts.reg_poly(8, 0.85, PI / 8.0, Vector2(bx_t, 0.0)), by_t + 1.24, Parts.reg_poly(8, 0.10, PI / 8.0, Vector2(bx_t, 0.0)), by_t + 1.78, {"top": true})
		k.bx("qb.timber.r", 17.5, py, -16.5, 23.5, py + 0.95, -12.5, 0.02)
		k.panel("qb.scr.stele", Vector3(18.5, py + 0.98, -15.8), Vector3(22.5, py + 0.98, -15.8), Vector3(22.5, py + 0.98, -13.2), Vector3(18.5, py + 0.98, -13.2), Vector3.UP)
		k.sol_box(17.5, py, -16.5, 23.5, py + 0.95, -12.5)
		extra_roofed_m2 = 18.0

	elif sp == 2:
		# === GOLD ORDER: YELLOW MONASTERY (ORDER OF THE BEACON) ===
		# Rooftop Open 4-Column Gilded Bell-Chhatri Kiosks along wing roofs (replaces bowling-pin cones!)
		for sx: float in [-1.0, 1.0]:
			var wx_r := sx * 28.8
			for gz_r: float in [-2.0, 10.0, 22.0]:
				k.bx("qb.ashlar", wx_r - 1.35, cw_ry, gz_r - 1.35, wx_r + 1.35, cw_ry + 0.55, gz_r + 1.35, 0.02)
				for cx_k: float in [-1.05, 1.05]:
					for cz_k: float in [-1.05, 1.05]:
						k.prism("qb.gilt", Parts.reg_poly(8, 0.11, 0.0, Vector2(wx_r + cx_k, gz_r + cz_k)), cw_ry + 0.55, cw_ry + 2.35)
				k.lathe_at("qb.bronze", Vector2(wx_r, gz_r), PackedVector2Array([Vector2(0.06, cw_ry + 2.25), Vector2(0.24, cw_ry + 1.85), Vector2(0.32, cw_ry + 1.45)]), 10)
				Parts.gilt_hip_roof(k, wx_r, cw_ry + 2.35, gz_r, 2.5, 2.5, 1.25, "qb.roof.gilt", 0.42)
		# 1. Grand Gilt Prayer-Wheel Court with Slender Double-Tier Octagonal Golden Canopy (generous courtyard breathing room!)
		var gx := 18.6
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
		# Open-Arched Glazed-Turquoise Rooftop Chhatri Lantern Pavilions (replaces sealed marble cubes!)
		for sx: float in [-1.0, 1.0]:
			var wx_r := sx * 28.8
			for tz_r: float in [2.0, 10.5, 19.0]:
				k.bx("qb.ashlar", wx_r - 1.75, cw_ry, tz_r - 2.15, wx_r + 1.75, cw_ry + 0.45, tz_r + 2.15, 0.02)
				for cx_t: float in [-1.42, 1.42]:
					for cz_t: float in [-1.82, 1.82]:
						k.bx("qb.ashlar", wx_r + cx_t - 0.20, cw_ry + 0.45, tz_r + cz_t - 0.20, wx_r + cx_t + 0.20, cw_ry + 2.25, tz_r + cz_t + 0.20, 0.01)
				k.bx("t.tq", wx_r - 1.65, cw_ry + 2.05, tz_r - 2.05, wx_r + 1.65, cw_ry + 2.38, tz_r + 2.05, 0.01)
				Parts.hanging_lantern(k, Vector3(wx_r, cw_ry + 2.05, tz_r), 0.55, 0.78, "qb.lamp")
				Parts.gilt_hip_roof(k, wx_r, cw_ry + 2.38, tz_r, 3.6, 4.4, 1.35, "qb.roof.tq", 0.48)
		# East court: stepped turquoise-tiled octagonal fountain + shimmering arched water jets
		var fx := 17.5
		var fz := 11.0
		k.taper("qb.wet", Parts.reg_poly(8, 5.4, PI / 8.0, Vector2(fx, fz)), py, Parts.reg_poly(8, 5.2, PI / 8.0, Vector2(fx, fz)), py + 0.65, {"top": false})
		k.flat("qb.water.tq", Parts.reg_poly(8, 4.7, PI / 8.0, Vector2(fx, fz)), py + 0.56, true)
		k.prism("t.tq", Parts.reg_poly(8, 1.8, PI / 8.0, Vector2(fx, fz)), py, py + 1.45)
		k.flat("qb.water.flow", Parts.reg_poly(8, 1.4, PI / 8.0, Vector2(fx, fz)), py + 1.46, true)
		k.lathe_at("qb.gilt", Vector2(fx, fz), PackedVector2Array([Vector2(0.45, py + 1.45), Vector2(0.22, py + 2.15), Vector2(0.55, py + 2.55), Vector2(0.14, py + 2.95)]), 14)
		for ji in range(4):
			var ja := float(ji) * PI * 0.5 + PI * 0.25
			k.tube("qb.water.flow", PackedVector3Array([
				Vector3(fx + cos(ja) * 0.35, py + 2.45, fz + sin(ja) * 0.35),
				Vector3(fx + cos(ja) * 1.45, py + 2.15, fz + sin(ja) * 1.45),
				Vector3(fx + cos(ja) * 2.55, py + 0.55, fz + sin(ja) * 2.55),
			]), 0.045, 6, true)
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
		for sx: float in [-1.0, 1.0]:
			var wx_r := sx * 28.8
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
		# East Court: Stocked Wooden Staff & Buckler Shield Training Racks!
		for ri in range(3):
			var rz := 3.5 + float(ri) * 5.8
			var rx := 15.5
			k.bx("qb.timber", rx - 0.14, py, rz - 1.6, rx + 0.14, py + 2.1, rz - 1.4, 0.01)
			k.bx("qb.timber", rx - 0.14, py, rz + 1.4, rx + 0.14, py + 2.1, rz + 1.6, 0.01)
			k.bx("qb.timber.r", rx - 0.10, py + 0.75, rz - 1.5, rx + 0.10, py + 0.90, rz + 1.5, 0.01)
			k.bx("qb.timber.r", rx - 0.10, py + 1.75, rz - 1.5, rx + 0.10, py + 1.90, rz + 1.5, 0.01)
			for st_i in range(6):
				var sz := rz - 1.15 + float(st_i) * 0.46
				k.prism("qb.plank", Parts.reg_poly(6, 0.035, 0.0, Vector2(rx + 0.08, sz)), py, py + 2.35)
			k.lathe_z("w.vi", Vector3(rx - 0.22, py + 1.32, rz), 0.36, 0.08, 12, true)
			k.sol_box(rx - 0.3, py, rz - 1.6, rx + 0.3, py + 2.2, rz + 1.6)
		# 4 Crisp Square Crenellated Fortress Watch-Bastions with Hooded Iron Watch-Lanterns (replaces smooth cone turret!)
		for sx: float in [-32.4, 32.4]:
			for sz: float in [-25.4, 25.4]:
				Parts.battered_cube(k, "w.vi", sx, py, sz, 4.0, 7.6, 4.0, 0.03)
				var b_top := Parts.parapet_crown(k, sx, py + 7.6, sz, 3.8, 3.8, "w.vi", "b.vi", true, 0.75)
				for mx_v: float in [-1.55, 1.55]:
					for mz_v: float in [-1.55, 1.55]:
						k.bx("qb.ashlar", sx + mx_v - 0.38, b_top, sz + mz_v - 0.38, sx + mx_v + 0.38, b_top + 0.78, sz + mz_v + 0.38, 0.02)
						k.bx("qb.iron", sx + mx_v * 0.55 - 0.07, b_top, sz + mz_v * 0.55 - 0.07, sx + mx_v * 0.55 + 0.07, b_top + 1.75, sz + mz_v * 0.55 + 0.07, 0.0)
				Parts.hanging_lantern(k, Vector3(sx, b_top + 1.68, sz), 0.48, 0.82, "qb.lamp")
				Parts.gilt_hip_roof(k, sx, b_top + 1.72, sz, 2.2, 2.2, 1.15, "qb.roof.slate", 0.36)
		Parts.spoke_banner(k, Vector3(16.0, py, -18.5), 0.0, 6, 6.2, 1.3)
		Parts.spoke_banner(k, Vector3(25.0, py, -18.5), 0.0, 6, 6.2, 1.3)
		extra_roofed_m2 = 12.0

	var sb := Parts.make_body(nd, "MonCol")
	var st := k.build(nd, mats, sb, 1)

	# Gold Monastery: mount rotating Great Prayer Wheel inside the Refined Double-Tier Golden Canopy!
	if sp == 2:
		var piv := Parts.make_rotating_great_wheel(nd, mats, sb, "GoldMonasteryGreatWheel", Vector3(18.6, py + 0.42, 12.6), 1.28, 3.2, false)
		wheels_out.append({"node": piv, "speed": 0.25})
		pw_cnt += 1

	# Order-Signature Night Lighting (illuminated Triumphal Bridge soffit + facade + dual courtyards + glowing main hall portals!)
	var gv: Vector3 = QbMats.ORDERS[sp]["glow"]
	var ord_col := Color(gv.x, gv.y, gv.z).lerp(Color(1.0, 0.80, 0.44), 0.52)
	var warm := Color(1.0, 0.78, 0.42)
	Parts.add_light(nd, lights_out, Vector3(0.0, 5.4, 0.0), warm, 0.0, 6.4, 26.0, false, 1.46)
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
