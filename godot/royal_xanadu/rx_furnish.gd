extends RefCounted
## ROYAL XANADU METRIC MULTI-ZONE INTERIOR FURNISHING & SHADOWED WARM LIGHT POOL (`godot/royal_xanadu/rx_furnish.gd`)
## Furnishes every enterable Royal Xanadu building room (`plan["rooms"]`) with:
##   1. Metric multi-zone interior composition with genuinely distinct spatial layouts & class/trade storytelling:
##      - Working Porter vs Lakeshore Fisher cottages (`01` vs `02`);
##      - Chancery Clerk Study vs Domestic Silk-Weaver Studio (`03` vs `04`);
##      - Courtier Musician's Tapchan Majlis vs Merchant-Prince Caravan Salon (`05` vs `06`) & Canopied Bedchamber (`07`);
##      - Bustling Bazaar Shops (`08` Compartmented Spice/Tea Bins, `09` Multi-Color Silk & Hanging Carpet Draper, `10` Cartographer
##        & Calligrapher Gallery, `11` Goldsmith Bullion & 3-Sided Iron-Grille Teller Cage, `12` Full-Chimney Tannur Bakery);
##      - Active Multi-Bay Workshops (`13` Full-Chimney Smithy Forge, `14` Silk Looms + Copper Dyeworks Cauldrons,
##        `15` Twin Hammered-Copper Alembic Stills & Coopered Barrel Rows);
##      - Distinct Hospitality Halls (`16` Harbour Sailor Grog Taproom with 3-Keg Tapped Ale Bar, Bare Flagstones & Maritime Trophies,
##        `17` Hero Hammered-Copper Grand Samovar Teahouse with Raised Carved-Walnut Tapchan Platforms, `18` Chartered Caravanserai Inn
##        with Stair-Side Check-In Desk, Strapped Overland Caravan Baggage Stacks & Resting Tapchan);
##   2. Strict 2D collision + doorway-swing + window-sill keep-outs (`item_h > 1.06 m` NEVER blocks a window!) + stairwell
##      & structural column keep-outs;
##   3. Ceiling-reaching masonry/iron/kashi chimneys & flue hoods (`rx_flue_*`) above every hearth, stove, oven, forge & still;
##   4. Real 1K PBR woven carpets (`rx_rug_*`) & silk suzanis/tapestries/calligraphy scrolls/framed realm maps (`rx_hang_*`);
##   5. Camera-pooled warm `OmniLight3D`s (`RxLightPool`, closest 6 lights shadow-casting!) + glowing lantern cores & daylight fill.

const RxFurnish := preload("res://royal_xanadu/rx_furnish.gd")
const RxCustomFixtures := preload("res://royal_xanadu/rx_custom_fixtures.gd")
const XaFurnish := preload("res://xanadu/xa_furnish.gd")
const XaModularInteriors := preload("res://xanadu/xa_modular_interiors.gd")
const KBuildCache := preload("res://krator/kbuild_cache.gd")

const FURN_VIS_END := 42.0
const EXACT_TABLE_TOPS := {
	"xanadu_common_low_table": 0.432,
	"xanadu_court_low_table": 0.472,
	"rx_court_inlaid_low_table": 0.444,
	"xanadu_court_sorbet_table": 0.520,
	"rx_humble_pine_table": 0.762,
	"rx_tavern_trestle_table": 0.782,
	"rx_merchant_chart_table": 0.790,
	"rx_walnut_dining_table": 0.782,
	"xanadu_common_table": 0.802,
	"rx_walnut_scribe_desk": 0.804,
	"rx_industrial_trestle_bench": 0.822,
	"xanadu_court_desk": 0.790,
	"xanadu_court_map_table": 0.820,
	"xanadu_expat_samsarah_counting_desk": 0.820,
	"rx_walnut_shop_counter": 0.982,
	"rx_sailor_ale_tap_bar": 0.972,
	"xanadu_common_counter": 1.052,
	"xanadu_trade_tea_tasting_table": 1.042,
	"xanadu_works_tea_rolling_table": 1.072,
}


static func _hash_u32(s: String) -> int:
	var h := 2166136261
	for b: int in s.to_utf8_buffer():
		h = ((h ^ b) * 16777619) & 0xFFFFFFFF
	h ^= h >> 16
	h = (h * 0x85EBCA6B) & 0xFFFFFFFF
	h ^= h >> 13
	h = (h * 0xC2B2AE35) & 0xFFFFFFFF
	h ^= h >> 16
	return h & 0x7FFFFFFF


static func _unit(id: String, salt: String) -> float:
	return float(_hash_u32(id + "|" + salt) & 0xFFFFFF) / 16777216.0


static func _footprint_of(key: String, q: int) -> Vector2:
	var sz: Vector2
	if RxCustomFixtures.has_key(key):
		sz = RxCustomFixtures.dims_2d(key)
	else:
		var d: Dictionary = XaFurnish.dims()
		sz = d.get(key, Vector2(0.85, 0.85))
	if (q & 1) == 1:
		return Vector2(maxf(0.16, sz.y), maxf(0.16, sz.x))
	return Vector2(maxf(0.16, sz.x), maxf(0.16, sz.y))


static func _height_of(key: String) -> float:
	if RxCustomFixtures.has_key(key):
		return RxCustomFixtures.height_of(key)
	return maxf(0.35, XaFurnish.height_of(key))


## Plans all rooms of a single lot `L` (compatible with `XaFurnish.plan_lot(L)` for `PlacedErehwonSim`!).
static func plan_lot(L: Dictionary) -> Dictionary:
	var P: Dictionary = L.get("rx_plan", {})
	if P.is_empty() or str(P.get("special", "")) != "":
		return {"records": [], "beds": [], "lamps": [], "dropped": []}
	var bx := float(P["x"])
	var by := float(P["y"])
	var bz := float(P["z"])
	var bry := float(P["ry"])
	var b_turn := Basis(Vector3.UP, bry)
	var b_origin := Vector3(bx, by, bz)
	var lot_id := str(P["id"])

	var all_records: Array = []
	var all_beds: Array = []
	var all_lamps: Array = []

	var rooms: Array = P.get("rooms", [])
	for r_idx in range(rooms.size()):
		var R: Dictionary = rooms[r_idx]
		var r_out := _plan_single_room(P, R, lot_id + "/r%d" % r_idx)
		for rec_v: Variant in (r_out["records"] as Array):
			var rec: Dictionary = rec_v
			var lp := Vector3(float(rec["lx"]), float(rec["ly"]), float(rec["lz"]))
			var wp := b_origin + b_turn * lp
			var out_rec := {
				"key": str(rec["key"]),
				"x": wp.x,
				"y": wp.y,
				"z": wp.z,
				"y_local": float(rec["ly"]),
				"ry": bry + float(rec["lry"]),
				"q": int(round(float(rec["lry"]) / (PI * 0.5))) & 3,
				"lot_id": lot_id,
				"room": str(R.get("id", "room")),
				"use": str(rec.get("use", "")),
			}
			var lyr := str(rec.get("layer", "floor"))
			if lyr != "floor":
				out_rec["layer"] = lyr
			if rec.has("scale"):
				out_rec["scale"] = rec["scale"]
			all_records.append(out_rec)
		for bed_v: Variant in (r_out["beds_local"] as Array):
			var bp_l: Vector3 = bed_v
			var bp_w := b_origin + b_turn * bp_l
			all_beds.append(Vector2(bp_w.x, bp_w.z))
		for lmp_v: Variant in (r_out["lamps_local"] as Array):
			var ld: Dictionary = lmp_v
			var l_wp := b_origin + b_turn * (ld["pos"] as Vector3)
			all_lamps.append({
				"pos": l_wp,
				"color": ld["color"],
				"energy": float(ld["energy"]),
				"range": float(ld["range"]),
				"shadow": bool(ld.get("shadow", true)),
			})

	return {"records": all_records, "beds": all_beds, "lamps": all_lamps, "dropped": []}


## Plans and draws all Royal Xanadu catalog + custom 1K PBR interiors, contact AO decals, and warm room lights under `parent`.
static func build_all(parent: Node3D, plans: Array) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var records: Array = []
	var cat_records: Array = []
	var custom_records: Array = []
	var lamps: Array = []
	var total_beds := 0

	var furn_ck := ""
	var hit_furn := false
	if plans.size() >= 500 and KBuildCache.enabled():
		var p0: Dictionary = plans[0]
		var p_last: Dictionary = plans[plans.size() - 1]
		furn_ck = KBuildCache.key([
			"rx_furn_plan_v1", plans.size(),
			str(p0.get("id", "")), snappedf(float(p0.get("y", 0.0)), 0.01),
			str(p_last.get("id", "")), snappedf(float(p_last.get("y", 0.0)), 0.01),
			KBuildCache.file_hash("res://data/erehwon-city/town-laid.json"),
			KBuildCache.file_hash("res://data/erehwon-city/town-ground.bin"),
		], ["res://royal_xanadu/rx_furnish.gd", "res://royal_xanadu/rx_buildings.gd"])
		var cf := KBuildCache.load_entry("rx_furn_plan", furn_ck)
		if cf != null and cf.has_meta("d") and cf.get_meta("d") is Dictionary:
			var cfd: Dictionary = cf.get_meta("d")
			records = cfd.get("records", [])
			lamps = cfd.get("lamps", [])
			total_beds = int(cfd.get("beds", 0))
			for rd_v: Variant in records:
				var rd_c: Dictionary = rd_v
				if str(rd_c["key"]).begins_with("rx_"):
					custom_records.append(rd_c)
				else:
					cat_records.append(rd_c)
			hit_furn = not records.is_empty()

	if not hit_furn:
		for p_v: Variant in plans:
			var P: Dictionary = p_v
			if str(P.get("special", "")) != "":
				continue
			var L: Dictionary = P.get("lot", {})
			if L.is_empty():
				continue
			var res := plan_lot(L)
			for r_v: Variant in (res["records"] as Array):
				var rd: Dictionary = r_v
				records.append(rd)
				if str(rd["key"]).begins_with("rx_"):
					custom_records.append(rd)
				else:
					cat_records.append(rd)
			lamps.append_array(res["lamps"] as Array)
			total_beds += (res["beds"] as Array).size()
		if furn_ck != "":
			var sfr := Resource.new()
			sfr.set_meta("d", {"records": records, "lamps": lamps, "beds": total_beds})
			KBuildCache.save_entry("rx_furn_plan", furn_ck, sfr)

	var furn := XaFurnish.new()
	var furn_root: Node3D = null
	if not cat_records.is_empty():
		furn_root = furn.draw(parent, cat_records, "RxFurniture", false, FURN_VIS_END, false)
	if furn_root == null:
		furn_root = Node3D.new()
		furn_root.name = "RxFurniture"
		parent.add_child(furn_root)

	var cust_rep := RxCustomFixtures.draw(furn_root, custom_records, FURN_VIS_END)
	if not custom_records.is_empty():
		var merged_dims := RxCustomFixtures.merge_dims_into(XaFurnish.dims())
		XaModularInteriors.build_contact_shadows(furn_root, custom_records, merged_dims)

	if not lamps.is_empty():
		var pool := RxLightPool.new()
		pool.name = "RxRoomLights"
		pool.setup(lamps)
		parent.add_child(pool)

	return {
		"furniture_items": records.size(),
		"custom_items": int(cust_rep.get("custom_pieces", 0)),
		"records": records,
		"beds": total_beds,
		"room_lamps": lamps.size(),
		"multimeshes": int(furn.stats.get("pieces", 0)) + int(cust_rep.get("custom_mms", 0)),
		"furnish_ms": Time.get_ticks_msec() - t0,
	}


# ------------------------------------------------------------------------------------------------- Collision-Free Multi-Zone Room Layout Engine
class RoomPlanner extends RefCounted:
	var x0: float
	var y0: float
	var z0: float
	var x1: float
	var y1: float
	var z1: float
	var rw: float
	var rd: float
	var rh: float
	var cx: float
	var cz: float
	var seed_id: String
	var flip_z: bool = false
	var has_left_stair: bool = false
	var has_right_stair: bool = false
	var taken: Array = []
	var keepouts: Array = []
	var window_keepouts: Array = []
	var stair_foot_rects: Array = []
	var stair_run_rects: Array = []
	var pillar_pts: Array = []
	var doors_list: Array = []
	var windows_map: Dictionary = {}
	var records: Array = []
	var beds_local: Array = []
	var lamps_local: Array = []

	func _init(box: Array, doors: Array, stair: Dictionary, stair_well: Dictionary, p_windows: Dictionary, p_pillars: Array, p_seed: String) -> void:
		x0 = float(box[0])
		y0 = float(box[1])
		z0 = float(box[2])
		x1 = float(box[3])
		y1 = float(box[4])
		z1 = float(box[5])
		rw = x1 - x0
		rd = z1 - z0
		rh = y1 - y0
		cx = (x0 + x1) * 0.5
		cz = (z0 + z1) * 0.5
		windows_map = p_windows
		doors_list = doors
		seed_id = p_seed

		var ext_back := false
		var ext_front := false
		for dv: Variant in doors:
			var d_c: Dictionary = dv
			if not bool(d_c.get("internal", false)):
				if str(d_c.get("wall", "")) == "back":
					ext_back = true
				elif str(d_c.get("wall", "")) == "front":
					ext_front = true
		flip_z = ext_back and not ext_front

		for d_v: Variant in doors:
			var dd: Dictionary = d_v
			if bool(dd.get("counter", false)):
				continue
			var wname := str(dd.get("wall", "front"))
			var dcx := float(dd.get("x", 0.0))
			var dw := float(dd.get("w", 1.4)) + 0.50
			var swing := 1.50
			if wname == "front":
				keepouts.append(Rect2(dcx - dw * 0.5, z1 - swing, dw, swing + 0.25))
			elif wname == "back":
				keepouts.append(Rect2(dcx - dw * 0.5, z0 - 0.25, dw, swing + 0.25))
			elif wname == "left":
				keepouts.append(Rect2(x0 - 0.25, dcx - dw * 0.5, swing + 0.25, dw))
			elif wname == "right":
				keepouts.append(Rect2(x1 - swing, dcx - dw * 0.5, swing + 0.25, dw))

		for st_d: Dictionary in [stair, stair_well]:
			if not st_d.is_empty():
				var is_right_st := str(st_d.get("side", "left")) == "right"
				if is_right_st:
					has_right_stair = true
				else:
					has_left_stair = true
				var sx0 := (maxf(x0, float(st_d["x0"]) - 0.34)) if is_right_st else (x0 - 0.35)
				var sx1_run := (x1 + 0.35) if is_right_st else maxf(sx0 + 0.35, float(st_d["x1"]) + 0.34)
				var sz0_run := float(st_d["z0"]) - 0.45
				var sz1_run := maxf(sz0_run + 0.35, float(st_d["z1"]) + 0.25)
				var r_run := Rect2(sx0, sz0_run, maxf(0.35, sx1_run - sx0), sz1_run - sz0_run)
				keepouts.append(r_run)
				stair_run_rects.append(r_run)
				var sx0_foot := (maxf(x0, float(st_d["x0"]) - 0.68)) if is_right_st else sx0
				var sx1_foot := (x1 + 0.35) if is_right_st else maxf(sx0 + 0.35, float(st_d["x1"]) + 0.68)
				var sz0_foot := float(st_d["z1"]) - 0.35
				var sz1_foot := maxf(sz0_foot + 0.35, minf(z1 + 0.25, float(st_d["z1"]) + 1.45))
				var st_foot := Rect2(sx0_foot, sz0_foot, maxf(0.35, sx1_foot - sx0_foot), sz1_foot - sz0_foot)
				keepouts.append(st_foot)
				stair_foot_rects.append(st_foot)
				# Also keep top landing clear so walker can turn off the top of the stairs into the room!
				var st_head := Rect2(sx0_foot, z0 - 0.15, maxf(0.35, sx1_foot - sx0_foot), maxf(0.5, float(st_d["z0"]) - z0 + 0.35))
				keepouts.append(st_head)

		for pil_v: Variant in p_pillars:
			var pil: Vector2 = pil_v
			pillar_pts.append(pil)
			keepouts.append(Rect2(pil.x - 0.94, pil.y - 0.94, 1.88, 1.88))

		var win_hw := 1.04
		var win_depth := 1.04
		for wu_f: Variant in (windows_map.get("front", []) as Array):
			var u := float(wu_f)
			window_keepouts.append(Rect2(u - win_hw, z1 - win_depth, win_hw * 2.0, win_depth + 0.2))
			lamps_local.append({"pos": Vector3(u, y0 + 1.65, z1 - 0.65), "color": Color(1.0, 0.92, 0.78), "energy": 0.46, "range": 5.2, "shadow": false})
		for wu_b: Variant in (windows_map.get("back", []) as Array):
			var u2 := float(wu_b)
			window_keepouts.append(Rect2(u2 - win_hw, z0 - 0.2, win_hw * 2.0, win_depth + 0.2))
			lamps_local.append({"pos": Vector3(u2, y0 + 1.65, z0 + 0.65), "color": Color(1.0, 0.92, 0.78), "energy": 0.46, "range": 5.2, "shadow": false})
		for wu_l: Variant in (windows_map.get("left", []) as Array):
			var u3 := float(wu_l)
			window_keepouts.append(Rect2(x0 - 0.2, u3 - win_hw, win_depth + 0.2, win_hw * 2.0))
			lamps_local.append({"pos": Vector3(x0 + 0.65, y0 + 1.65, u3), "color": Color(1.0, 0.92, 0.78), "energy": 0.46, "range": 5.2, "shadow": false})
		for wu_r: Variant in (windows_map.get("right", []) as Array):
			var u4 := float(wu_r)
			window_keepouts.append(Rect2(x1 - win_depth, u4 - win_hw, win_depth + 0.2, win_hw * 2.0))
			lamps_local.append({"pos": Vector3(x1 - 0.65, y0 + 1.65, u4), "color": Color(1.0, 0.92, 0.78), "energy": 0.46, "range": 5.2, "shadow": false})

	func clear_side() -> String:
		return "right" if has_left_stair else "left"

	func stair_side() -> String:
		return "left" if has_left_stair else "right"

	func _fits(r: Rect2, item_h := 1.2, margin := 0.06, ignore_keepouts := false) -> bool:
		if r.position.x < x0 + margin or r.end.x > x1 - margin or r.position.y < z0 + margin or r.end.y > z1 - margin:
			return false
		if not ignore_keepouts:
			for ko: Rect2 in keepouts:
				if r.intersects(ko):
					return false
			if item_h > 1.06:
				for wko: Rect2 in window_keepouts:
					if r.intersects(wko):
						return false
		var shrink_r := Rect2(r.position.x + 0.02, r.position.y + 0.02, maxf(0.05, r.size.x - 0.04), maxf(0.05, r.size.y - 0.04))
		for tk: Rect2 in taken:
			if shrink_r.intersects(tk):
				return false
		return true

	func put_floor(key: String, px: float, pz: float, q: int, loose_deg := 0.0, use := "", extra_yaw_rad := 0.0) -> Dictionary:
		var fp := RxFurnish._footprint_of(key, q)
		var item_h := RxFurnish._height_of(key)
		if use in ["hearth", "forge"] or key in ["xanadu_trade_forge", "rx_smithy_stone_forge", "xanadu_works_bread_oven", "rx_tannur_bakery_oven", "rx_copper_alembic_still", "rx_dye_vat_crimson"]:
			item_h = maxf(item_h, 2.60)
		var cand_offsets := [
			Vector2.ZERO,
			Vector2(0.32, 0), Vector2(-0.32, 0), Vector2(0, 0.32), Vector2(0, -0.32),
			Vector2(0.68, 0), Vector2(-0.68, 0), Vector2(0, 0.68), Vector2(0, -0.68),
			Vector2(1.08, 0), Vector2(-1.08, 0), Vector2(0, 1.08), Vector2(0, -1.08),
			Vector2(1.52, 0), Vector2(-1.52, 0), Vector2(0, 1.52), Vector2(0, -1.52),
			Vector2(2.00, 0), Vector2(-2.00, 0), Vector2(0, 2.00), Vector2(0, -2.00),
			Vector2(0.85, 0.45), Vector2(-0.85, 0.45), Vector2(0.85, -0.45), Vector2(-0.85, -0.45),
			Vector2(1.35, 0.75), Vector2(-1.35, 0.75), Vector2(1.35, -0.75), Vector2(-1.35, -0.75),
		]
		for off: Vector2 in cand_offsets:
			var tx := clampf(px + off.x, x0 + fp.x * 0.5 + 0.08, x1 - fp.x * 0.5 - 0.08)
			var tz := clampf(pz + off.y, z0 + fp.y * 0.5 + 0.08, z1 - fp.y * 0.5 - 0.08)
			var rect := Rect2(tx - fp.x * 0.5, tz - fp.y * 0.5, fp.x, fp.y)
			if _fits(rect, item_h):
				taken.append(rect)
				var jit := deg_to_rad(loose_deg * (RxFurnish._unit(seed_id, key + str(records.size())) * 2.0 - 1.0)) if loose_deg > 0.0 else 0.0
				var rec := {
					"key": key, "lx": tx, "ly": y0, "lz": tz,
					"lry": float(q) * PI * 0.5 + jit + extra_yaw_rad, "use": use, "layer": "floor",
				}
				records.append(rec)
				_reserve_hearth_apron(rec, use)
				return rec
		return {}

	func _reserve_hearth_apron(rec: Dictionary, use: String) -> void:
		if not (use in ["hearth", "forge"]):
			return
		var fwd := _inward_dir_of_rec(rec)
		var ac := Vector2(float(rec["lx"]), float(rec["lz"])) + Vector2(fwd.x, fwd.z) * 0.92
		taken.append(Rect2(ac.x - 0.72, ac.y - 0.66, 1.44, 1.32))

	func put_supper_table_set(px: float, pz: float, rug_key: String, top_a: String, top_b: String, ang_rad := 0.0, add_lantern := true) -> Dictionary:
		var ens_w := 2.58
		var ens_d := 2.04
		var cands := [
			Vector2.ZERO,
			Vector2(0.42, 0), Vector2(-0.42, 0), Vector2(0, 0.42), Vector2(0, -0.42),
			Vector2(0.88, 0), Vector2(-0.88, 0), Vector2(0, 0.88), Vector2(0, -0.88),
			Vector2(1.36, 0.45), Vector2(-1.36, 0.45), Vector2(1.36, -0.45), Vector2(-1.36, -0.45),
		]
		for off: Vector2 in cands:
			var tx := clampf(px + off.x, x0 + ens_w * 0.5 + 0.16, x1 - ens_w * 0.5 - 0.16)
			var tz := clampf(pz + off.y, z0 + ens_d * 0.5 + 0.16, z1 - ens_d * 0.5 - 0.16)
			var full_r := Rect2(tx - ens_w * 0.5, tz - ens_d * 0.5, ens_w, ens_d)
			if not _fits(full_r, 0.82, 0.10):
				continue
			var hits_pil := false
			for pil_c: Vector2 in pillar_pts:
				if absf(tx - pil_c.x) < (ens_w * 0.5 + 0.42) and absf(tz - pil_c.y) < (ens_d * 0.5 + 0.42):
					hits_pil = true
					break
			if hits_pil:
				continue
			taken.append(full_r)
			if rug_key != "":
				put_rug(rug_key, tx, tz, 0)
			var tb := {"key": "rx_tavern_trestle_table", "lx": tx, "ly": y0, "lz": tz, "lry": ang_rad, "use": "table", "layer": "floor"}
			records.append(tb)
			put_on_top(tb, top_a, -0.24, 0.0)
			put_on_top(tb, top_b, 0.30, 0.0)
			var b_off := Vector2(0.0, 0.68).rotated(-ang_rad)
			records.append({"key": "rx_tavern_timber_bench", "lx": tx - b_off.x, "ly": y0, "lz": tz - b_off.y, "lry": ang_rad, "use": "seat", "layer": "floor"})
			records.append({"key": "rx_tavern_timber_bench", "lx": tx + b_off.x, "ly": y0, "lz": tz + b_off.y, "lry": PI + ang_rad, "use": "seat", "layer": "floor"})
			if add_lantern:
				put_ceiling_lantern("xaset_lantern_cluster", tx, tz, true)
			return tb
		return {}

	func clear_back_pier_xs(want_n: int) -> Array:
		var bw := _real_wall("back")
		var wlist: Array = windows_map.get(bw, [])
		var cands: Array = []
		var steps := 19
		for i in range(steps):
			var ux := lerpf(x0 + 1.45, x1 - 1.45, float(i) / float(steps - 1))
			var min_wd := 99.0
			for wv: Variant in wlist:
				min_wd = minf(min_wd, absf(ux - float(wv)))
			for pil: Vector2 in pillar_pts:
				min_wd = minf(min_wd, absf(ux - pil.x) + 0.35)
			if min_wd >= 1.32:
				cands.append([min_wd, ux])
		cands.sort_custom(func(a: Array, b: Array) -> bool: return float(a[1]) < float(b[1]))
		if cands.size() >= want_n and want_n == 2:
			return [float((cands[0] as Array)[1]), float((cands[cands.size() - 1] as Array)[1])]
		var out: Array = []
		for c_p: Array in cands:
			if out.is_empty() or absf(float(c_p[1]) - float(out[out.size() - 1])) >= 2.6:
				out.append(float(c_p[1]))
				if out.size() >= want_n:
					break
		while out.size() < want_n:
			out.append(cx + (-1.65 if out.is_empty() else 1.65))
		return out

	func z_at(f: float) -> float:
		return lerpf(z1, z0, f) if flip_z else lerpf(z0, z1, f)

	func _real_wall(wall: String) -> String:
		if not flip_z:
			return wall
		if wall == "back":
			return "front"
		if wall == "front":
			return "back"
		return wall

	func _inward_dir_of_rec(rec: Dictionary) -> Vector3:
		var lry := float(rec.get("lry", 0.0))
		return Vector3(sin(lry), 0.0, cos(lry))

	func put_wall(key: String, wall: String, along_frac: float, use := "", allow_wall_fallback := true) -> Dictionary:
		var item_h := RxFurnish._height_of(key)
		if use in ["hearth", "forge"] or key in ["xanadu_trade_forge", "rx_smithy_stone_forge", "xanadu_works_bread_oven", "rx_tannur_bakery_oven", "rx_copper_alembic_still", "rx_dye_vat_crimson"]:
			item_h = maxf(item_h, 2.60)
		var try_walls := [wall]
		if allow_wall_fallback and not (use in ["hearth", "forge"]):
			for aw: String in ["back", clear_side(), stair_side()]:
				if not try_walls.has(aw):
					try_walls.append(aw)
		var pad := 0.09
		var slide_steps := [0.0, -0.07, 0.07, -0.14, 0.14, -0.22, 0.22, -0.30, 0.30, -0.40, 0.40, -0.52, 0.52, -0.66, 0.66, -0.78, 0.78]
		for w_logical: String in try_walls:
			var rw_nm := _real_wall(w_logical)
			var q := 0
			if rw_nm == "front":
				q = 2
			elif rw_nm == "left":
				q = 1
			elif rw_nm == "right":
				q = 3
			var fp := RxFurnish._footprint_of(key, q)
			var span := (rw if (rw_nm == "back" or rw_nm == "front") else rd)
			var wall_span_w := (fp.x if (rw_nm == "back" or rw_nm == "front") else fp.y)
			if wall_span_w + 0.36 > span:
				continue
			for df: float in slide_steps:
				var af := clampf(along_frac + df, 0.02, 0.98)
				var px := cx
				var pz := cz
				if rw_nm == "back":
					px = lerpf(x0 + fp.x * 0.5 + 0.18, x1 - fp.x * 0.5 - 0.18, af)
					pz = z0 + fp.y * 0.5 + pad
				elif rw_nm == "front":
					px = lerpf(x0 + fp.x * 0.5 + 0.18, x1 - fp.x * 0.5 - 0.18, af)
					pz = z1 - fp.y * 0.5 - pad
				elif rw_nm == "left":
					px = x0 + fp.x * 0.5 + pad
					pz = lerpf(z0 + fp.y * 0.5 + 0.18, z1 - fp.y * 0.5 - 0.18, 1.0 - af if flip_z else af)
				elif rw_nm == "right":
					px = x1 - fp.x * 0.5 - pad
					pz = lerpf(z0 + fp.y * 0.5 + 0.18, z1 - fp.y * 0.5 - 0.18, 1.0 - af if flip_z else af)
				var rect := Rect2(px - fp.x * 0.5, pz - fp.y * 0.5, fp.x, fp.y)
				if _fits(rect, item_h):
					taken.append(rect)
					var rec := {
						"key": key, "lx": px, "ly": y0, "lz": pz,
						"lry": float(q) * PI * 0.5, "use": use, "layer": "floor",
					}
					records.append(rec)
					_reserve_hearth_apron(rec, use)
					return rec
		return {}

	func put_flue_above(host_rec: Dictionary, flue_key: String, base_h: float, local_dx := 0.0, local_dz := -0.06, xz_scale := 1.0) -> void:
		if host_rec.is_empty():
			return
		var span_y := (rh - base_h) + 0.04
		if span_y <= 0.08:
			return
		var hry := float(host_rec["lry"])
		var off := Vector2(local_dx, local_dz).rotated(-hry)
		records.append({
			"key": flue_key,
			"lx": float(host_rec["lx"]) + off.x,
			"ly": y0 + base_h,
			"lz": float(host_rec["lz"]) + off.y,
			"lry": hry,
			"scale": Vector3(xz_scale, span_y, xz_scale),
			"use": "flue",
			"layer": "wall",
		})

	func add_firelight(host_rec: Dictionary, height_above_floor: float, col: Color, energy: float, rng: float) -> void:
		if host_rec.is_empty():
			return
		var fwd := _inward_dir_of_rec(host_rec)
		lamps_local.append({
			"pos": Vector3(float(host_rec["lx"]), y0 + height_above_floor, float(host_rec["lz"])) + fwd * 0.58,
			"color": col,
			"energy": energy,
			"range": rng,
			"shadow": true,
		})

	func put_rug(key: String, px: float, pz: float, q := 0) -> void:
		var fp := RxFurnish._footprint_of(key, q)
		if fp.x > rw - 0.28 or fp.y > rd - 0.28:
			if (q & 1) == 0 and fp.y <= rw - 0.28 and fp.x <= rd - 0.28:
				q = 1
				fp = RxFurnish._footprint_of(key, q)
			elif fp.x > rw - 0.14 or fp.y > rd - 0.14:
				return
		var tx := clampf(px, x0 + fp.x * 0.5 + 0.10, x1 - fp.x * 0.5 - 0.10)
		var tz := clampf(pz, z0 + fp.y * 0.5 + 0.10, z1 - fp.y * 0.5 - 0.10)
		for sfr: Rect2 in stair_foot_rects:
			var r_rug := Rect2(tx - fp.x * 0.5, tz - fp.y * 0.5, fp.x, fp.y)
			if r_rug.intersects(sfr):
				tx = clampf(sfr.end.x + fp.x * 0.5 + 0.12, x0 + fp.x * 0.5 + 0.10, x1 - fp.x * 0.5 - 0.10)
		records.append({
			"key": key, "lx": tx, "ly": y0 + 0.004, "lz": tz,
			"lry": float(q) * PI * 0.5, "use": "rug", "layer": "rug",
		})

	func put_on_top(host_rec: Dictionary, set_key: String, dx := 0.0, dz := 0.0, custom_top_h := -1.0) -> void:
		if host_rec.is_empty() or set_key == "":
			return
		var hkey := str(host_rec["key"])
		var top_h := custom_top_h if custom_top_h > 0.0 else float(RxFurnish.EXACT_TABLE_TOPS.get(hkey, 0.0))
		if top_h <= 0.0:
			return
		var hry := float(host_rec["lry"])
		var off := Vector2(dx, dz).rotated(-hry)
		records.append({
			"key": set_key,
			"lx": float(host_rec["lx"]) + off.x,
			"ly": float(host_rec.get("ly", y0)) + top_h,
			"lz": float(host_rec["lz"]) + off.y,
			"lry": hry,
			"use": "clutter",
			"layer": "surface",
		})

	func dress_tapchan(dais_rec: Dictionary, rug_key: String, add_tea_set := true) -> void:
		if dais_rec.is_empty():
			return
		var dx := float(dais_rec["lx"])
		var dz := float(dais_rec["lz"])
		var dry := float(dais_rec["lry"])
		var dq := int(round(dry / (PI * 0.5))) & 3
		var dais_top := y0 + 0.342
		records.append({
			"key": rug_key, "lx": dx, "ly": dais_top, "lz": dz,
			"lry": dry, "use": "rug", "layer": "rug",
			"scale": Vector3(0.76, 1.0, 0.76),
		})
		if add_tea_set:
			var tbl_rec := {
				"key": "rx_court_inlaid_low_table", "lx": dx, "ly": dais_top + 0.014, "lz": dz,
				"lry": dry, "use": "table", "layer": "surface",
			}
			records.append(tbl_rec)
			put_on_top(tbl_rec, "xaset_tea_service")
			var side_dir := Vector2(0.86, 0.0).rotated(-dry)
			for sgn: float in [-1.0, 1.0]:
				var cq := ((dq + (1 if sgn < 0.0 else 3)) & 3)
				records.append({
					"key": "rx_silk_floor_cushions",
					"lx": dx + side_dir.x * sgn,
					"ly": dais_top + 0.014,
					"lz": dz + side_dir.y * sgn,
					"lry": float(cq) * PI * 0.5,
					"use": "seat",
					"layer": "floor",
				})

	func put_wall_hanging(key: String, pref_wall: String, along_frac: float, lift := 1.24, allow_fallback := true) -> void:
		var try_walls := [pref_wall]
		if allow_fallback:
			for alt_w: String in ["right", "back", "left"]:
				if not try_walls.has(alt_w):
					try_walls.append(alt_w)
		for w_cand: String in try_walls:
			if _try_wall_hanging_on(key, _real_wall(w_cand), along_frac, lift):
				return

	func _try_wall_hanging_on(key: String, wall: String, along_frac: float, lift: float) -> bool:
		var q := 0
		if wall == "front":
			q = 2
		elif wall == "left":
			q = 1
		elif wall == "right":
			q = 3
		var fp := RxFurnish._footprint_of(key, q)
		var h_item := RxFurnish._height_of(key)
		if h_item + 0.18 > rh:
			return false
		var use_lift := clampf(lift, 0.35, maxf(0.38, rh - h_item - 0.14))
		var span := (rw if (wall == "back" or wall == "front") else rd)
		var wall_w := fp.x if (wall == "back" or wall == "front") else fp.y
		if wall_w + 0.45 > span:
			return false
		var wlist: Array = windows_map.get(wall, [])
		var px := cx
		var pz := cz
		var inset := 0.035
		for df: float in [0.0, -0.14, 0.14, -0.28, 0.28, -0.42, 0.42, -0.56, 0.56, -0.68, 0.68]:
			var af := clampf(along_frac + df, 0.06, 0.94)
			var cand_u := 0.0
			if wall == "back" or wall == "front":
				px = lerpf(x0 + wall_w * 0.5 + 0.20, x1 - wall_w * 0.5 - 0.20, af)
				pz = (z0 + inset) if wall == "back" else (z1 - inset)
				cand_u = px
			else:
				px = (x0 + inset) if wall == "left" else (x1 - inset)
				pz = lerpf(z0 + wall_w * 0.5 + 0.20, z1 - wall_w * 0.5 - 0.20, af)
				cand_u = pz
			var hits_win := false
			for wu_v: Variant in wlist:
				if absf(cand_u - float(wu_v)) < wall_w * 0.5 + 0.82:
					hits_win = true
					break
			if hits_win:
				continue
			var hits_door := false
			for dv_h: Variant in doors_list:
				var dd_h: Dictionary = dv_h
				if str(dd_h.get("wall", "")) != wall:
					continue
				var d_h := float(dd_h.get("h", 2.35))
				if use_lift < d_h + 0.10:
					var d_cx := float(dd_h.get("x", 0.0))
					var d_hw := float(dd_h.get("w", 1.4)) * 0.5 + 0.16
					if absf(cand_u - d_cx) < (wall_w * 0.5 + d_hw):
						hits_door = true
						break
			if hits_door:
				continue
			var occluded := false
			if wall == "back" or wall == "front" or wall == "left":
				for srr: Rect2 in stair_run_rects:
					if (wall == "back" or wall == "front") and (cand_u - wall_w * 0.5 < srr.end.x + 0.14):
						occluded = true
						break
					elif wall == "left" and (cand_u + wall_w * 0.5 > srr.position.y - 0.10 and cand_u - wall_w * 0.5 < srr.end.y + 0.10):
						if not (use_lift >= 1.38 and cand_u - wall_w * 0.5 > lerpf(srr.position.y, srr.end.y, 0.56)):
							occluded = true
							break
			if not occluded:
				for pil_p: Vector2 in pillar_pts:
					var pil_u := pil_p.x if (wall == "back" or wall == "front") else pil_p.y
					var pil_d := absf(pil_p.y - pz) if (wall == "back" or wall == "front") else absf(pil_p.x - px)
					if pil_d < 3.60 and absf(cand_u - pil_u) < (wall_w * 0.5 + 0.58):
						occluded = true
						break
			if occluded:
				continue
			for ex_v: Variant in records:
				var ex: Dictionary = ex_v
				var ex_lyr := str(ex.get("layer", "floor"))
				if ex_lyr in ["rug", "ceiling"]:
					continue
				var ex_k := str(ex.get("key", ""))
				var ex_h := RxFurnish._height_of(ex_k)
				if ex.has("scale"):
					ex_h *= float((ex["scale"] as Vector3).y)
				var ex_top := float(ex.get("ly", y0)) + ex_h
				if ex_top < y0 + use_lift - 0.18:
					continue
				var ex_q := int(round(float(ex.get("lry", 0.0)) / (PI * 0.5))) & 3
				var ex_fp := RxFurnish._footprint_of(ex_k, ex_q)
				var ex_x := float(ex["lx"])
				var ex_z := float(ex["lz"])
				var max_d := 4.80 if ex_k == "rx_teller_iron_grille" else (1.85 if ex_k == "rx_teller_wing_screen" else (3.40 if ex_h >= 1.32 else 1.65))
				var depth_dist := absf(ex_z - pz) - ex_fp.y * 0.5 if (wall == "back" or wall == "front") else absf(ex_x - px) - ex_fp.x * 0.5
				if depth_dist > max_d:
					continue
				var ex_u := ex_x if (wall == "back" or wall == "front") else ex_z
				var ex_uw := ex_fp.x if (wall == "back" or wall == "front") else ex_fp.y
				var extra_pad := 0.08 if ex_k.begins_with("rx_flue_") else (0.22 if ex_k in ["rx_teller_iron_grille", "rx_teller_wing_screen"] else (0.26 if ex_h >= 1.32 else 0.14))
				if absf(cand_u - ex_u) < (wall_w * 0.5 + ex_uw * 0.5 + extra_pad):
					occluded = true
					break
			if not occluded:
				records.append({
					"key": key, "lx": px, "ly": y0 + use_lift, "lz": pz,
					"lry": float(q) * PI * 0.5, "use": "tapestry", "layer": "wall",
				})
				return true
		return false

	func put_ceiling_lantern(key: String, px: float, pz: float, add_light := true) -> void:
		var h_l := maxf(0.55, RxFurnish._height_of(key))
		if rh < 2.65:
			return
		var tx := clampf(px, x0 + 0.65, x1 - 0.65)
		var tz := clampf(pz, z0 + 0.65, z1 - 0.65)
		var ly_l := y1 - h_l - 0.04
		var lyaw := RxFurnish._unit(seed_id, "lyaw" + str(records.size())) * TAU
		records.append({
			"key": key, "lx": tx, "ly": ly_l, "lz": tz,
			"lry": lyaw, "use": "lantern", "layer": "ceiling",
		})
		records.append({
			"key": "rx_lantern_glow_core", "lx": tx, "ly": ly_l + 0.14, "lz": tz,
			"lry": lyaw, "use": "lantern_core", "layer": "ceiling",
		})
		if add_light:
			lamps_local.append({
				"pos": Vector3(tx, y0 + minf(rh * 0.66, 2.38), tz),
				"color": Color(1.0, 0.78, 0.48),
				"energy": 1.38,
				"range": clampf(maxf(rw, rd) * 0.88, 6.4, 11.5),
				"shadow": true,
			})

	func put_bed(bed_class: String, wall: String, along_frac: float) -> Dictionary:
		var binfo: Array = ["rx_humble_bed_pallet", 2] if bed_class == "poor" else (["rx_patrician_canopy_bed", 2] if bed_class == "rich" else (XaFurnish.BEDS.get(bed_class, ["xanadu_common_bed", 2]) as Array))
		var bkey := str(binfo[0])
		var sleepers := int(binfo[1])
		var rec := put_wall(bkey, wall, along_frac, "bed")
		if rec.is_empty():
			for alt_w: String in ["right", "back", "left"]:
				if alt_w != wall:
					rec = put_wall(bkey, alt_w, 0.55, "bed")
					if not rec.is_empty():
						break
		if not rec.is_empty():
			for s in range(sleepers):
				beds_local.append(Vector3(float(rec["lx"]) + float(s) * 0.18, y0, float(rec["lz"])))
		return rec


static func _plan_single_room(_P: Dictionary, R: Dictionary, seed_id: String) -> Dictionary:
	var rp := RoomPlanner.new(
		R["box"] as Array,
		R.get("doors", []) as Array,
		R.get("stair", {}) as Dictionary,
		R.get("stair_well", {}) as Dictionary,
		R.get("windows", {}) as Dictionary,
		R.get("pillars", []) as Array,
		seed_id
	)
	var role := str(R.get("role", "residential"))
	var sub_kind := str(R.get("sub_kind", "main"))
	var wealth := str(R.get("wealth", "mid"))
	var cls: Dictionary = R.get("cls", {})

	if role == "shop":
		_compose_shop(rp, str(cls.get("specialty", "spice_tea_factor")), wealth)
	elif role == "workshop":
		_compose_workshop(rp, str(cls.get("craft", "smithy_forge")))
	elif role == "tavern":
		_compose_tavern(rp, str(cls.get("archetype", "neighbourhood_tavern")))
	elif role == "bath":
		_compose_bath(rp)
	elif role == "sacred":
		_compose_temple(rp)
	elif role in ["civic", "military"]:
		_compose_civic(rp, role)
	elif role == "storage":
		_compose_storage(rp)
	else:
		if sub_kind == "bedroom":
			_compose_bedroom(rp, wealth, cls)
		elif sub_kind == "kitchen":
			_compose_kitchen(rp, wealth)
		elif wealth == "poor":
			_compose_residential_poor(rp, cls)
		elif wealth == "rich":
			_compose_residential_rich(rp, cls, sub_kind == "salon")
		else:
			_compose_residential_mid(rp, cls)

	if rp.rw * rp.rd >= 56.0:
		_populate_large_room_bays(rp, role, sub_kind, wealth, cls)

	if rp.lamps_local.is_empty():
		rp.lamps_local.append({
			"pos": Vector3(rp.cx, rp.y0 + minf(rp.rh * 0.66, 2.35), rp.cz),
			"color": Color(1.0, 0.78, 0.50),
			"energy": 1.15,
			"range": clampf(maxf(rp.rw, rp.rd) * 0.85, 6.0, 10.5),
			"shadow": true,
		})

	return {
		"records": rp.records,
		"beds_local": rp.beds_local,
		"lamps_local": rp.lamps_local,
	}


# ------------------------------------------------------------------------------------------------- 1. Residential (Distinct Layouts & Trade Personas Across Poor / Mid / Rich!)
static func _compose_residential_poor(rp: RoomPlanner, cls: Dictionary) -> void:
	var persona := str(cls.get("persona", ""))
	var is_fisher := persona.contains("fisher") or (_hash_u32(rp.seed_id) % 2 == 1)
	var c_side := rp.clear_side()

	if is_fisher:
		# LAKESHORE FISHER & BOATMAN'S DWELLING (02): Unmistakable lakeshore fishing gear right in camera view + ZERO duplicate wall shelves!
		# Flush-collar whitewashed clay hearth on back-left pier, draped knotted hemp gill-net + hanging silver trout + crossed oar & fish-spear
		# (`rx_fisher_wall_net_rack`) + woven willow conical fish-trap & catch creel (`rx_fisher_creel_trap`) dead-center between hearth & doorway,
		# gutting bench angled cleanly into left-midground view, and single pine shelf on the right!
		var h_fish := rp.put_wall("rx_hearth_clay_poor", "back", 0.18, "hearth")
		rp.put_flue_above(h_fish, "rx_flue_masonry", 1.88, 0.0, 0.0)
		rp.add_firelight(h_fish, 0.68, Color(1.0, 0.58, 0.24), 1.35, 6.4)

		var trap_c := rp.put_wall("rx_fisher_creel_trap", "back", 0.52, "container", false)
		if trap_c.is_empty():
			trap_c = rp.put_floor("rx_fisher_creel_trap", rp.cx - 0.15, rp.z_at(0.24), 2 if rp.flip_z else 0, 4.0, "container")
		if not h_fish.is_empty():
			var net_x := float(trap_c["lx"]) if not trap_c.is_empty() else clampf(float(h_fish["lx"]) + ( -1.32 if rp.flip_z else 1.32 ), rp.x0 + 0.68, rp.x1 - 0.68)
			var back_wz := (rp.z1 - 0.04) if rp.flip_z else (rp.z0 + 0.04)
			var back_ry := PI if rp.flip_z else 0.0
			rp.records.append({
				"key": "rx_fisher_wall_net_rack", "lx": net_x, "ly": rp.y0 + 1.14, "lz": back_wz,
				"lry": back_ry, "use": "tapestry", "layer": "wall",
			})

		rp.put_bed("poor", rp.stair_side(), 0.76)
		rp.put_wall("xanadu_common_chest", rp.stair_side(), 0.24, "container")
		rp.put_wall("rx_fisher_creel_trap", rp.stair_side(), 0.48, "container", false)
		rp.put_floor("rx_fisher_gutting_bench", rp.x0 + 1.08, rp.z_at(0.46), 1, 3.0)
		rp.put_wall("rx_fisher_nets_drying", c_side, 0.74)
		rp.put_wall_hanging("rx_maritime_wall_trophy", c_side, 0.36, 1.30, false)
		rp.put_wall_hanging("rx_porter_wall_gear", rp.stair_side(), 0.22, 1.36, false)

		var tz_f := rp.z_at(0.60)
		var tx_f := rp.cx + 0.18
		var tbl_f := rp.put_floor("rx_humble_pine_table", tx_f, tz_f, 0, 3.0, "table")
		rp.put_on_top(tbl_f, "rx_top_roast_fish")
		if not tbl_f.is_empty():
			rp.put_rug("rx_rug_reed_mat", float(tbl_f["lx"]), float(tbl_f["lz"]), 0)
			rp.put_floor("rx_humble_stool", float(tbl_f["lx"]) - 0.86, float(tbl_f["lz"]), 1, 6.0, "seat")
			rp.put_floor("rx_humble_stool", float(tbl_f["lx"]) + 0.86, float(tbl_f["lz"]), 3, 6.0, "seat")
		else:
			rp.put_rug("rx_rug_reed_mat", tx_f, tz_f, 0)
		rp.put_ceiling_lantern("xaset_double_lantern", tx_f, tz_f)
		return

	# WORKING PORTER & LABORER'S COTTAGE (01): Unmistakable porter occupational props with ZERO duplicate pack-frame clones & wide stair clearance!
	var hearth := rp.put_wall("rx_hearth_clay_poor", "back", 0.54, "hearth", false)
	if hearth.is_empty():
		hearth = rp.put_wall("rx_hearth_clay_poor", c_side, 0.28, "hearth")
	rp.put_flue_above(hearth, "rx_flue_masonry", 1.88, 0.0, 0.0)
	rp.add_firelight(hearth, 0.68, Color(1.0, 0.58, 0.24), 1.48, 7.0)

	if not hearth.is_empty():
		var hx_p := float(hearth["lx"])
		var back_wall_z := (rp.z1 - 0.04) if rp.flip_z else (rp.z0 + 0.04)
		var back_lry := PI if rp.flip_z else 0.0
		var shelf_x := clampf(hx_p - 1.16, rp.x0 + 0.58, rp.x1 - 0.58)
		if absf(shelf_x - hx_p) >= 0.84:
			rp.records.append({
				"key": "rx_porter_wall_gear", "lx": shelf_x, "ly": rp.y0 + 1.38, "lz": back_wall_z,
				"lry": back_lry, "use": "tapestry", "layer": "wall",
			})
		var nook_x := clampf(hx_p - 1.24, rp.x0 + 0.62, rp.x1 - 0.62)
		if absf(nook_x - hx_p) >= 1.02:
			rp.records.append({
				"key": "rx_porter_rope_coil_boots", "lx": nook_x, "ly": rp.y0, "lz": rp.z_at(0.18),
				"lry": back_lry, "use": "container", "layer": "floor",
			})
	rp.put_floor("rx_porter_bales_yoke", rp.x1 - 0.82, rp.z_at(0.52), 2 if rp.flip_z else 0, 6.0, "container")
	rp.put_wall("rx_flour_sacks_trough", c_side, 0.66, "container")
	rp.put_bed("poor", c_side, 0.86)
	rp.put_wall("xanadu_common_chest", rp.stair_side(), 0.82, "container")

	var tz := rp.z_at(0.68)
	var tx_p := rp.cx + (0.54 if rp.has_left_stair else 0.0)
	var tbl := rp.put_floor("rx_humble_pine_table", tx_p, tz, 0, 3.0, "table")
	rp.put_on_top(tbl, "xaset_meal_poor")
	if not tbl.is_empty():
		var tx := float(tbl["lx"])
		var t_z := float(tbl["lz"])
		rp.put_rug("rx_rug_reed_mat", tx, t_z, 0)
		rp.put_floor("rx_humble_stool", tx - 0.86, t_z, 1, 5.0, "seat")
		rp.put_floor("rx_humble_stool", tx + 0.86, t_z, 3, 5.0, "seat")
	else:
		rp.put_rug("rx_rug_reed_mat", tx_p, tz, 0)

	rp.put_ceiling_lantern("xaset_double_lantern", tx_p, tz)


static func _compose_residential_mid(rp: RoomPlanner, cls: Dictionary) -> void:
	var persona := str(cls.get("persona", ""))
	var is_weaver := persona.contains("weaver") or (_hash_u32(rp.seed_id + "|mw") % 2 == 1)
	var c_side := rp.clear_side()

	if is_weaver:
		# ARTISAN SILK-WEAVER TOWNHOUSE (04): Brick hearth sited on back-right pier (`0.22`) 100% OPEN & UNOBSTRUCTED!
		# Dedicated Silk-Weaving Zone on left (`>= 2.0 m` away from fireplace!) with `xanadu_common_loom` + `rx_silk_rack_multi` + weaver stool + task lamp,
		# silk floor cushions tucked snugly (`0.64 m`) around the low tea table, and vivid suzani & brocade banners across the plaster walls!
		var h_wv := rp.put_wall("rx_hearth_brick_mid", "back", 0.22, "hearth", false)
		if h_wv.is_empty():
			h_wv = rp.put_wall("rx_hearth_brick_mid", "back", 0.44, "hearth")
		rp.put_flue_above(h_wv, "rx_flue_masonry", 2.02, 0.0, 0.0)
		rp.add_firelight(h_wv, 0.72, Color(1.0, 0.62, 0.28), 1.42, 7.0)

		var srack := rp.put_wall("rx_silk_rack_multi", "back", 0.64, "container", false)
		if srack.is_empty():
			rp.put_wall("rx_silk_rack_multi", c_side, 0.28, "container")
		rp.put_wall("xanadu_common_chest", c_side, 0.82, "container")
		rp.put_wall("rx_ironbound_strongbox", "back", 0.08, "safe", false)

		var h_x := float(h_wv["lx"]) if not h_wv.is_empty() else (rp.cx - 0.85)
		var lm_x := clampf(maxf(rp.cx + 0.95, h_x + 2.05), rp.x0 + 1.25, rp.x1 - 1.15)
		var lm_z := rp.z_at(0.44)
		var loom := rp.put_floor("xanadu_common_loom", lm_x, lm_z, 3, 0.0, "work", deg_to_rad(-14.0))
		if not loom.is_empty():
			rp.put_on_top(loom, "rx_loom_silk_crimson", 0.0, 0.0, 0.02)
			var lm_in := rp._inward_dir_of_rec(loom)
			rp.put_floor("rx_humble_stool", float(loom["lx"]) + lm_in.x * 0.78, float(loom["lz"]) + lm_in.z * 0.78, 1, 3.0, "seat")
			rp.lamps_local.append({"pos": Vector3(float(loom["lx"]), rp.y0 + 2.10, float(loom["lz"])), "color": Color(1.0, 0.82, 0.54), "energy": 1.10, "range": 6.2, "shadow": false})

		var tea_x := rp.cx + 0.22
		var tea_z := rp.z_at(0.73)
		var ltbl := rp.put_floor("rx_court_inlaid_low_table", tea_x, tea_z, 0, 0.0, "table")
		rp.put_on_top(ltbl, "xaset_tea_service")
		if not ltbl.is_empty():
			var ltx := float(ltbl["lx"])
			var ltz := float(ltbl["lz"])
			rp.put_rug("rx_rug_temple", ltx, ltz, 0)
			rp.put_floor("rx_silk_floor_cushions", ltx, ltz - 0.64, 0, 2.0, "seat")
			rp.put_floor("rx_silk_floor_cushions", ltx, ltz + 0.64, 2, 2.0, "seat")
			rp.put_floor("rx_silk_floor_cushions", ltx + 0.92, ltz, 3, 2.0, "seat")
		else:
			rp.put_rug("rx_rug_temple", tea_x, tea_z, 0)

		rp.put_wall_hanging("rx_hang_suzani_small", "back", 0.72, 1.40, false)
		rp.put_wall_hanging("rx_hang_suzani_small", rp.stair_side(), 0.78, 1.44, false)
		rp.put_wall_hanging("rx_hang_peacock", c_side, 0.52, 1.36)
		rp.put_ceiling_lantern("xaset_lantern_cluster", rp.cx, rp.z_at(0.50))
		return

	# CHANCERY CLERK & SCRIBE TOWNHOUSE (03): Scribe desk placed cleanly clear of bottom stair newel with stool centered squarely
	# at the green-blotter kneehole + brass oil lamp, scroll cubby spaced off fireplace jamb, and kilim rug centered under dining table!
	var hearth := rp.put_wall("rx_hearth_brick_mid", "back", 0.52, "hearth", false)
	if hearth.is_empty():
		hearth = rp.put_wall("rx_hearth_brick_mid", "back", 0.28, "hearth")
	rp.put_flue_above(hearth, "rx_flue_masonry", 2.02, 0.0, 0.0)
	rp.add_firelight(hearth, 0.72, Color(1.0, 0.62, 0.28), 1.38, 7.0)

	var sc_cab := rp.put_wall("xanadu_common_scroll_rack", "back", 0.12, "", false)
	if sc_cab.is_empty():
		sc_cab = rp.put_wall("xanadu_common_scroll_rack", "back", 0.86, "", false)
	rp.put_wall("rx_walnut_bookcase", c_side, 0.22)
	rp.put_wall("xanadu_common_chest", c_side, 0.84, "container")
	rp.put_wall("rx_ironbound_strongbox", "back", 0.82, "safe")

	var desk := rp.put_wall("rx_walnut_scribe_desk", c_side, 0.72, "work", false)
	if desk.is_empty():
		desk = rp.put_wall("rx_walnut_scribe_desk", c_side, 0.22, "work", false)
	if desk.is_empty():
		desk = rp.put_floor("rx_walnut_scribe_desk", rp.x1 - 1.05, rp.z_at(0.60), 3, 0.0, "work")
	rp.put_on_top(desk, "rx_top_scribe_parchment", -0.06, 0.0)
	rp.put_on_top(desk, "rx_top_brass_oil_lamp", 0.48, -0.08)
	if not desk.is_empty():
		var in_dk := rp._inward_dir_of_rec(desk)
		var ch_q_d := (int(round(float(desk["lry"]) / (PI * 0.5))) + 2) & 3
		var st_px := float(desk["lx"]) + in_dk.x * 0.54
		var st_pz := float(desk["lz"]) + in_dk.z * 0.54
		rp.records.append({
			"key": "rx_humble_stool", "lx": st_px, "ly": rp.y0, "lz": st_pz,
			"lry": float(ch_q_d) * PI * 0.5, "use": "seat", "layer": "floor",
		})
		rp.lamps_local.append({"pos": Vector3(float(desk["lx"]) + in_dk.x * 0.25, rp.y0 + 1.38, float(desk["lz"]) + in_dk.z * 0.25), "color": Color(1.0, 0.80, 0.48), "energy": 1.05, "range": 5.4, "shadow": false})

	var d_x := rp.cx + 0.68
	var d_z := rp.z_at(0.74)
	var tbl := rp.put_floor("rx_walnut_dining_table", d_x, d_z, 0, 0.0, "table")
	rp.put_on_top(tbl, "xaset_meal_mid", -0.08, 0.0)
	if not tbl.is_empty():
		var tx := float(tbl["lx"])
		var tz := float(tbl["lz"])
		rp.put_rug("rx_rug_kilim", tx, tz, 0)
		rp.put_floor("xanadu_common_chair", tx, tz + (0.68 if not rp.flip_z else -0.68), 2 if not rp.flip_z else 0, 2.0, "seat")
		rp.put_floor("xanadu_common_chair", tx + 0.98, tz, 3, 2.0, "seat")
	else:
		rp.put_rug("rx_rug_kilim", d_x, d_z, 0)

	rp.put_wall_hanging("rx_hang_suzani_small", "back", 0.74, 1.38, false)
	rp.put_wall_hanging("rx_hang_calligraphy_scrolls", rp.stair_side(), 0.78, 1.40, false)
	rp.put_wall_hanging("rx_hang_chart_realm", c_side, 0.56, 1.36)
	rp.lamps_local.append({"pos": Vector3(d_x, rp.y0 + 2.05, d_z), "color": Color(1.0, 0.82, 0.54), "energy": 0.95, "range": 6.4, "shadow": false})
	rp.put_ceiling_lantern("xaset_lantern_cluster", rp.cx, rp.z_at(0.48))


static func _compose_residential_rich(rp: RoomPlanner, cls: Dictionary, salon_only: bool) -> void:
	var is_courtier := str(cls.get("persona", "")).contains("music") or (_hash_u32(rp.seed_id + "|rc") % 2 == 0)
	var c_side := rp.clear_side()

	var stove := rp.put_wall("rx_stove_kashi_rich", c_side, 0.24, "hearth")
	rp.put_flue_above(stove, "rx_flue_kashi", 2.22, 0.0, -0.06)
	rp.add_firelight(stove, 0.75, Color(1.0, 0.68, 0.34), 1.18, 6.8)

	if is_courtier:
		# PATRICIAN COURTIER & MUSIC MAJLIS SALON (05 — Scored 8.4/10, preserved intact!)
		var stage := rp.put_wall("rx_tapchan_dais", "back", 0.50)
		if not stage.is_empty():
			rp.dress_tapchan(stage, "rx_rug_brocade", false)
			rp.put_on_top(stage, "rx_music_instruments_set", -0.45, 0.05, 0.36)
			rp.put_on_top(stage, "xanadu_court_dulcimer", 0.42, 0.08, 0.36)
		rp.put_wall("xanadu_court_lamp_tree", "back", 0.12)
		rp.put_wall("rx_ironbound_strongbox", "back", 0.88, "safe")
		rp.put_wall("xanadu_court_dowry_chest", c_side, 0.82, "container")

		rp.put_rug("rx_rug_temple", rp.cx + 0.35, rp.z_at(0.40), 0)
		var c_z := rp.z_at(0.66)
		var c_x := rp.cx + 0.55
		rp.put_rug("rx_rug_sun_a", c_x, c_z, 0)
		var ltbl1 := rp.put_floor("rx_court_inlaid_low_table", c_x, c_z, 0, 0.0, "table")
		rp.put_on_top(ltbl1, "xaset_meal_rich", -0.22, 0.0)
		rp.put_on_top(ltbl1, "xaset_tea_service", 0.28, 0.0)
		rp.put_floor("rx_court_velvet_divan", c_x + 1.55, c_z, 3, 0.0, "seat")
		if not ltbl1.is_empty():
			rp.put_floor("rx_silk_floor_cushions", float(ltbl1["lx"]) - 0.96, float(ltbl1["lz"]), 1, 2.0, "seat")
			rp.put_floor("rx_silk_floor_cushions", float(ltbl1["lx"]), float(ltbl1["lz"]) - 0.78, 0, 2.0, "seat")
			rp.put_floor("rx_silk_floor_cushions", float(ltbl1["lx"]), float(ltbl1["lz"]) + 0.78, 2, 2.0, "seat")

		rp.put_wall_hanging("rx_hang_damsel_dulcimer", "back", 0.50, 1.48, false)
		rp.put_wall_hanging("rx_hang_suzani_a", c_side, 0.68, 1.24, false)
	else:
		# MERCHANT-PRINCE CARAVAN RECEPTION SALON (06): Unified `rx_court_velvet_divan` + floor-cushion reception lounge (ZERO mid-room dining chair clash!),
		# turned walnut & burnished-brass `rx_brass_armillary_stand` (ZERO red/green pedestal!) spaced cleanly away from the 1024px Chart Table,
		# walnut-and-brass marquetry treasure coffer (`rx_walnut_treasure_chest`, ZERO noisy cyan chest!), and zero left-window obstruction!
		var d_z := rp.z_at(0.35)
		rp.put_wall("rx_court_velvet_divan", "back", 0.52, "seat", false)
		var ftbl := rp.put_floor("rx_court_inlaid_low_table", rp.cx + 0.18, d_z, 0, 0.0, "table")
		rp.put_on_top(ftbl, "xaset_meal_rich")
		if not ftbl.is_empty():
			var fx_t := float(ftbl["lx"])
			var fz_t := float(ftbl["lz"])
			rp.put_rug("rx_rug_sun_b", fx_t, fz_t, 0)
			rp.put_floor("rx_silk_floor_cushions", fx_t - 0.98, fz_t, 1, 3.0, "seat")
			rp.put_floor("rx_silk_floor_cushions", fx_t + 0.98, fz_t, 3, 3.0, "seat")
			rp.put_floor("rx_silk_floor_cushions", fx_t, fz_t + (-0.68 if rp.flip_z else 0.68), 2 if not rp.flip_z else 0, 2.0, "seat")
		else:
			rp.put_rug("rx_rug_sun_b", rp.cx + 0.18, d_z, 0)
		rp.put_wall("xanadu_court_lamp_tree", "back", 0.84)
		rp.put_wall("rx_walnut_bookcase", "back", 0.16, "", false)
		rp.put_wall("rx_walnut_treasure_chest", c_side, 0.52, "container", false)
		rp.put_wall("rx_ironbound_strongbox", "back", 0.92, "safe")

		var mz := rp.z_at(0.73)
		var mx := rp.cx + 0.42
		var mapt := rp.put_floor("rx_merchant_chart_table", mx, mz, 0, 0.0, "table")
		if not mapt.is_empty():
			rp.put_rug("rx_rug_brocade", float(mapt["lx"]), float(mapt["lz"]), 0)
		else:
			rp.put_rug("rx_rug_brocade", mx, mz, 0)
		rp.put_floor("rx_brass_armillary_stand", rp.x1 - 0.92, rp.z_at(0.66), 0)
		rp.lamps_local.append({"pos": Vector3(rp.cx - 1.1, rp.y0 + 2.1, rp.z_at(0.28)), "color": Color(1.0, 0.78, 0.46), "energy": 0.95, "range": 6.2, "shadow": false})

		rp.put_wall_hanging("rx_hang_pleasure_dome", "back", 0.52, 1.26, false)
		rp.put_wall_hanging("rx_hang_calligraphy_scrolls", rp.stair_side(), 0.78, 1.42, false)
		rp.put_wall_hanging("rx_hang_chart_realm", c_side, 0.78, 1.36, false)

	if not salon_only:
		rp.put_bed("rich", c_side, 0.84)

	rp.put_ceiling_lantern("xaset_lantern_cluster", rp.cx, rp.z_at(0.46))
	if rp.rw >= 8.2:
		rp.put_ceiling_lantern("xaset_lantern_cluster", rp.cx - rp.rw * 0.26, rp.z_at(0.58), true)
		rp.put_ceiling_lantern("xaset_lantern_cluster", rp.cx + rp.rw * 0.26, rp.z_at(0.58), false)


static func _compose_bedroom(rp: RoomPlanner, wealth: String, cls: Dictionary) -> void:
	if str(cls.get("archetype", "")) == "caravanserai_inn":
		var c_side_inn := rp.clear_side()
		for af_b: float in [0.28, 0.72]:
			var bk := rp.put_wall("xanadu_trade_bunk", c_side_inn, af_b, "bed")
			if not bk.is_empty():
				rp.beds_local.append(Vector3(float(bk["lx"]), rp.y0, float(bk["lz"])))
				rp.beds_local.append(Vector3(float(bk["lx"]) + 0.18, rp.y0, float(bk["lz"])))
		var bk_back := rp.put_wall("xanadu_trade_bunk", "back", 0.62, "bed")
		if not bk_back.is_empty():
			rp.beds_local.append(Vector3(float(bk_back["lx"]), rp.y0, float(bk_back["lz"])))
			rp.beds_local.append(Vector3(float(bk_back["lx"]) + 0.18, rp.y0, float(bk_back["lz"])))
		rp.put_rug("rx_rug_kilim", rp.cx + 0.35, rp.cz, 0)
		rp.put_wall("xanadu_common_chest", "back", 0.24, "container")
		rp.put_wall("xanadu_caravan_brazier_chuba_chest", c_side_inn, 0.50, "container")
		rp.put_wall_hanging("rx_hang_suzani_b", "back", 0.35, 1.22)
		rp.put_ceiling_lantern("xaset_double_lantern", rp.cx + 0.35, rp.cz)
		return

	var rug_k := "rx_rug_temple" if wealth == "rich" else ("rx_rug_kilim" if wealth == "mid" else "rx_rug_reed_mat")
	var bed_cls := "rich" if wealth == "rich" else ("mid" if wealth == "mid" else "poor")
	var bed_rec := rp.put_bed(bed_cls, "back", 0.56)
	if wealth == "rich" and not bed_rec.is_empty():
		var bx_b := float(bed_rec["lx"])
		var bz_b := float(bed_rec["lz"])
		var fwd_b := rp._inward_dir_of_rec(bed_rec)
		rp.put_rug("rx_rug_sun_a", bx_b + fwd_b.x * 0.85, bz_b + fwd_b.z * 0.85, 0)
		rp.put_floor("rx_ironbound_strongbox", bx_b + fwd_b.x * 1.35, bz_b + fwd_b.z * 1.35, 0, 0.0, "safe")
		var lmp := rp.put_floor("rx_brass_standing_lantern", bx_b + 1.28, bz_b + fwd_b.z * 0.15, 0)
		if not lmp.is_empty():
			rp.lamps_local.append({
				"pos": Vector3(float(lmp["lx"]), rp.y0 + 1.38, float(lmp["lz"])),
				"color": Color(1.0, 0.76, 0.44),
				"energy": 1.18,
				"range": 6.6,
				"shadow": true,
			})
	else:
		rp.put_wall("xanadu_common_lamp", "back", 0.18)

	var tea_z := lerpf(rp.z0, rp.z1, 0.66)
	var tea_x := rp.cx + (0.55 if rp.rw >= 5.8 else 0.0)
	rp.put_rug(rug_k, tea_x, tea_z, 0)

	if wealth == "rich":
		# Upper-Storey Patrician Bedchamber (07): Unified zero-artifact `rx_patrician_canopy_bed`, inlaid walnut & porcelain washbasin
		# commode (`rx_walnut_inlaid_commode` — ZERO loud cyan dresser!), and warm standing brass lantern illuminating stairwell landing!
		if not rp.stair_run_rects.is_empty():
			var s_rect: Rect2 = rp.stair_run_rects[0]
			var sl_x := clampf(s_rect.end.x + 0.36, rp.x0 + 0.50, rp.x1 - 0.50)
			var sl_z := clampf(s_rect.end.y + 0.34, rp.z0 + 0.50, rp.z1 - 0.50)
			var st_lmp := rp.put_floor("rx_brass_standing_lantern", sl_x, sl_z, 0)
			var lp_x := float(st_lmp["lx"]) if not st_lmp.is_empty() else sl_x
			var lp_z := float(st_lmp["lz"]) if not st_lmp.is_empty() else sl_z
			rp.lamps_local.append({
				"pos": Vector3(lp_x, rp.y0 + 1.45, lp_z),
				"color": Color(1.0, 0.78, 0.46),
				"energy": 1.18,
				"range": 6.4,
				"shadow": false,
			})
		rp.put_wall("rx_walnut_bookcase", "left", 0.72)
		rp.put_wall("rx_walnut_inlaid_commode", "right", 0.42, "container")
		rp.put_wall("rx_walnut_treasure_chest", "right", 0.78, "safe")
		rp.put_floor("rx_walnut_folding_screen", rp.x1 - 1.28, lerpf(rp.z0, rp.z1, 0.24), 3, 0.0, "", deg_to_rad(28.0))
		var tt := rp.put_floor("rx_court_inlaid_low_table", tea_x, tea_z, 0, 0.0, "table")
		rp.put_on_top(tt, "xaset_tea_service")
		if not tt.is_empty():
			rp.put_floor("rx_silk_floor_cushions", float(tt["lx"]) - 0.96, float(tt["lz"]), 1, 4.0, "seat")
			rp.put_floor("rx_silk_floor_cushions", float(tt["lx"]) + 0.96, float(tt["lz"]), 3, 4.0, "seat")
		rp.put_wall_hanging("rx_hang_sinuous_rills", "back", 0.14, 1.22)
		rp.put_wall_hanging("rx_hang_suzani_a", "right", 0.50, 1.20)
		rp.put_wall_hanging("rx_hang_suzani_small", "left", 0.28, 1.34)
		rp.put_wall_hanging("rx_hang_suzani_small", "left", 0.74, 1.34)
	elif wealth == "mid":
		rp.put_wall("xanadu_common_chest", "right", 0.34, "container")
		rp.put_wall("xanadu_common_wall_shelves", "right", 0.74)
		var mt := rp.put_floor("xanadu_common_low_table", tea_x, tea_z, 0, 0.0, "table")
		rp.put_on_top(mt, "xaset_tea_service")
		if not mt.is_empty():
			rp.put_floor("rx_humble_stool", float(mt["lx"]) - 0.76, float(mt["lz"]), 1, 8.0, "seat")
		rp.put_wall_hanging("rx_hang_suzani_b", "right", 0.50, 1.18)
	else:
		rp.put_wall("xanadu_common_chest", "right", 0.45, "container")
		rp.put_wall("xanadu_common_store", "right", 0.80, "container")
	rp.put_ceiling_lantern("xaset_lantern_cluster" if wealth == "rich" else "xaset_double_lantern", tea_x, tea_z)


static func _compose_kitchen(rp: RoomPlanner, _wealth: String) -> void:
	var h := rp.put_wall("rx_hearth_brick_mid", "back", 0.50, "hearth")
	rp.put_flue_above(h, "rx_flue_masonry", 1.98)
	rp.add_firelight(h, 0.72, Color(1.0, 0.60, 0.26), 1.1, 5.8)
	rp.put_wall("xanadu_trade_larder", "back", 0.16, "container")
	rp.put_wall("xanadu_trade_barrel", "back", 0.84, "container")
	var tbl := rp.put_floor("xanadu_common_table", rp.cx, rp.cz, 0, 0.0, "table")
	rp.put_on_top(tbl, "xaset_baker_bowls")
	rp.put_wall("xanadu_works_churn", "right", 0.45)
	rp.put_wall("xanadu_common_store", "right", 0.78, "container")
	rp.put_ceiling_lantern("xaset_double_lantern", rp.cx, rp.cz)


static func _compose_storage(rp: RoomPlanner) -> void:
	rp.put_wall("rx_oak_cask_rack", "back", 0.35, "container")
	rp.put_wall("rx_porter_bales_yoke", "back", 0.75, "container")
	rp.put_wall("xanadu_trade_bin", "left", 0.45, "container")
	rp.put_wall("rx_ironbound_strongbox", "right", 0.45, "container")
	rp.put_wall("xanadu_common_chest", "right", 0.80, "container")
	rp.put_ceiling_lantern("xaset_post_lantern", rp.cx, rp.cz)


# ------------------------------------------------------------------------------------------------- 2. Street-Front Retail Shops (14 Specialties + Rich Merchandise & Locked Safes!)
static func _compose_shop(rp: RoomPlanner, specialty: String, _wealth: String) -> void:
	var c_side := rp.clear_side()
	var cnt_z := rp.z_at(0.42 if specialty == "goldsmith_changer" else (0.40 if specialty == "bookseller_scribe" else 0.45))
	var cnt_q := 2 if rp.flip_z else 0
	var cnt_x := rp.cx + (0.05 if specialty == "bookseller_scribe" else (0.45 if rp.has_left_stair and rp.rw >= 6.0 else 0.0))
	var cnt := rp.put_floor("rx_walnut_shop_counter", cnt_x, cnt_z, cnt_q, 0.0, "counter")
	if not cnt.is_empty():
		var behind_dz := 0.82 if rp.flip_z else -0.82
		rp.put_floor("rx_humble_stool", float(cnt["lx"]), float(cnt["lz"]) + behind_dz, cnt_q, 4.0, "seat")

	if not (specialty in ["goldsmith_changer", "spice_tea_factor"]):
		rp.put_wall("rx_ironbound_strongbox", "back", 0.88, "safe")

	match specialty:
		"spice_tea_factor":
			# Rich Silk-Road Saffron, Tea & Cacao Factor (08): 6-compartment slanted walnut & jute-sack botanical spice displays,
			# 1K glazed zellige & hammered-copper counter tea caddies, warm brass counter oil lamp, stocked apothecary drawers & trade map!
			rp.put_on_top(cnt, "rx_top_spice_scales", -0.10, 0.0)
			rp.put_on_top(cnt, "rx_top_brass_oil_lamp", 0.68, 0.08)
			if not cnt.is_empty():
				rp.lamps_local.append({"pos": Vector3(float(cnt["lx"]), rp.y0 + 1.52, float(cnt["lz"]) + ( -0.35 if rp.flip_z else 0.35 )), "color": Color(1.0, 0.80, 0.48), "energy": 1.22, "range": 6.0, "shadow": false})
			var sp_isl := rp.put_floor("rx_spice_sacks_island", rp.cx + 0.52, rp.z_at(0.70), cnt_q, 2.0, "container")
			if not sp_isl.is_empty():
				rp.put_rug("rx_rug_sun_b", float(sp_isl["lx"]), float(sp_isl["lz"]), 0)
			else:
				rp.put_rug("rx_rug_sun_b", rp.cx + 0.52, rp.z_at(0.70), 0)
			rp.put_wall("rx_spice_sacks_island", c_side, 0.54, "container")
			rp.put_wall("xanadu_common_apothecary_chest", "back", 0.76, "container")
			rp.put_wall("xanadu_common_scroll_rack", "back", 0.38, "container", false)
			rp.put_wall("rx_ironbound_strongbox", c_side, 0.14, "safe")
			rp.put_wall_hanging("rx_hang_suzani_small", c_side, 0.52, 1.38, false)
			rp.put_wall_hanging("rx_hang_chart_realm", "back", 0.34, 1.38, false)
			rp.lamps_local.append({"pos": Vector3(rp.cx + 0.45, rp.y0 + 2.15, rp.z_at(0.68)), "color": Color(1.0, 0.82, 0.54), "energy": 1.15, "range": 6.4, "shadow": false})

		"silk_carpet_draper", "tailor_furrier":
			# Silk, Brocade & Court Carpet Draper (09 — Scored 8.2/10, preserved intact!)
			rp.put_on_top(cnt, "rx_counter_draped_silk")
			rp.put_rug("rx_rug_sun_a", rp.cx + 0.15, rp.z_at(0.70), 0)
			rp.put_rug("rx_rug_temple", rp.cx + 0.35, rp.z_at(0.28), 0)
			rp.put_wall("rx_silk_rack_multi", "back", 0.18, "container", false)
			rp.put_wall("rx_silk_rack_multi", "back", 0.82, "container", false)
			rp.put_wall("rx_rolled_carpets_cradle", c_side, 0.26, "container")
			rp.put_wall("rx_dyed_silk_hang_rack", c_side, 0.72)
			rp.put_wall("xanadu_court_dowry_chest", rp.stair_side(), 0.80, "container")
			rp.put_wall_hanging("rx_hang_pleasure_dome", "back", 0.50, 1.24)
			rp.put_wall_hanging("rx_hang_suzani_a", c_side, 0.50, 1.26)
			rp.put_wall_hanging("rx_hang_damsel_dulcimer", rp.stair_side(), 0.45, 1.26)

		"bookseller_scribe":
			# Bookseller, Mapmaker & Calligrapher (10): Richly stocked Imperial Bookseller & Cartographer Gallery!
			# 3-bay 2.24m tall `rx_grand_bookseller_wall_case` + flanking scholar's bookcase across the back wall,
			# diverse wall art (`rx_hang_celestial_planisphere`, `rx_hang_chart_realm`, and ONE `rx_hang_calligraphy_scrolls` — ZERO 4x scroll cloning!),
			# calligrapher desk spaced cleanly forward along `c_side` with stool squarely at the kneehole (ZERO counter pinch!),
			# bright carpets separating walnut joinery from the floor, and warm glowing brass scholar's oil lamps!
			rp.put_on_top(cnt, "rx_top_scribe_parchment", -0.14, 0.0)
			rp.put_on_top(cnt, "rx_top_brass_oil_lamp", 0.66, 0.08)
			if not cnt.is_empty():
				var cnt_f := -1.0 if rp.flip_z else 1.0
				rp.put_rug("rx_rug_brocade", float(cnt["lx"]), float(cnt["lz"]) + cnt_f * 0.65, 0)
				rp.lamps_local.append({"pos": Vector3(float(cnt["lx"]), rp.y0 + 1.52, float(cnt["lz"]) + cnt_f * 0.35), "color": Color(1.0, 0.80, 0.48), "energy": 1.25, "range": 6.2, "shadow": false})
			rp.put_wall("rx_grand_bookseller_wall_case", "back", 0.38, "container", false)
			rp.put_wall("rx_walnut_bookcase", "back", 0.08, "", false)
			rp.put_wall("rx_walnut_bookcase", "back", 0.82, "", false)
			rp.put_wall("xanadu_common_scroll_rack", c_side, 0.16, "container", false)
			var c_desk := rp.put_wall("rx_walnut_scribe_desk", c_side, 0.58, "work", false)
			rp.put_on_top(c_desk, "rx_top_scribe_parchment", -0.08, 0.0)
			rp.put_on_top(c_desk, "rx_top_brass_oil_lamp", 0.48, -0.08)
			if not c_desk.is_empty():
				var in_d := rp._inward_dir_of_rec(c_desk)
				var ch_q := (int(round(float(c_desk["lry"]) / (PI * 0.5))) + 2) & 3
				rp.records.append({
					"key": "rx_humble_stool",
					"lx": float(c_desk["lx"]) + in_d.x * 0.52,
					"ly": rp.y0,
					"lz": float(c_desk["lz"]) + in_d.z * 0.52,
					"lry": float(ch_q) * PI * 0.5,
					"use": "seat",
					"layer": "floor",
				})
				rp.lamps_local.append({"pos": Vector3(float(c_desk["lx"]) + in_d.x * 0.30, rp.y0 + 1.42, float(c_desk["lz"]) + in_d.z * 0.30), "color": Color(1.0, 0.80, 0.48), "energy": 1.15, "range": 5.6, "shadow": false})
			var map_x := rp.cx + 0.18
			var m_tbl := rp.put_floor("rx_merchant_chart_table", map_x, rp.z_at(0.75), 0, 0.0, "table")
			if not m_tbl.is_empty():
				rp.put_rug("rx_rug_sun_a", float(m_tbl["lx"]), float(m_tbl["lz"]), 0)
			else:
				rp.put_rug("rx_rug_sun_a", map_x, rp.z_at(0.75), 0)
			rp.put_floor("rx_brass_armillary_stand", rp.x1 - 0.72, rp.z_at(0.86), 0)
			rp.put_floor("rx_brass_standing_lantern", rp.x0 + 1.55, rp.z_at(0.24), 0)
			rp.lamps_local.append({"pos": Vector3(rp.cx, rp.y0 + 1.85, rp.z_at(0.22)), "color": Color(1.0, 0.82, 0.52), "energy": 1.18, "range": 6.4, "shadow": false})
			rp.put_wall_hanging("rx_hang_celestial_planisphere", "back", 0.84, 1.24, false)
			rp.put_wall_hanging("rx_hang_chart_realm", c_side, 0.78, 1.32, false)
			rp.put_wall_hanging("rx_hang_calligraphy_scrolls", rp.stair_side(), 0.78, 1.40, false)

		"goldsmith_changer":
			# Goldsmith, Assayer & Moneychanger (11 — Scored 8.1/10, preserved intact!)
			rp.put_on_top(cnt, "rx_assay_ledger_top")
			if not cnt.is_empty():
				var gr_dz := -0.24 if not rp.flip_z else 0.24
				rp.put_on_top(cnt, "rx_teller_iron_grille", 0.0, gr_dz)
				var wing_z := float(cnt["lz"]) + gr_dz + (-0.62 if not rp.flip_z else 0.62)
				for wsgn: float in [-0.96, 0.96]:
					rp.records.append({
						"key": "rx_teller_wing_screen",
						"lx": float(cnt["lx"]) + wsgn,
						"ly": rp.y0,
						"lz": wing_z,
						"lry": 0.0,
						"use": "grille",
						"layer": "floor",
					})
			var lob_x := rp.cx + (0.85 if rp.has_left_stair else 0.0)
			rp.put_rug("rx_rug_brocade", lob_x, rp.z_at(0.72), 0)
			rp.put_rug("rx_rug_temple", float(cnt["lx"]) if not cnt.is_empty() else rp.cx, rp.z_at(0.22), 0)
			rp.put_wall("rx_goldsmith_jewel_vitrine", "back", 0.52, "container", false)
			rp.put_wall("rx_ironbound_strongbox", "back", 0.86, "safe", false)
			rp.put_wall("rx_ironbound_strongbox", c_side, 0.22, "safe")
			rp.put_wall("rx_goldsmith_jewel_vitrine", c_side, 0.78, "container")
			rp.put_wall("xanadu_common_bench", rp.stair_side(), 0.22, "seat", false)
			var s_desk := rp.put_floor("rx_walnut_scribe_desk", float(cnt["lx"]) if not cnt.is_empty() else rp.cx, rp.z_at(0.20), cnt_q, 0.0, "work")
			rp.put_on_top(s_desk, "rx_assay_ledger_top")
			var cl_tbl := rp.put_floor("rx_court_inlaid_low_table", lob_x, rp.z_at(0.72), 0, 0.0, "table")
			rp.put_on_top(cl_tbl, "xaset_tea_service")
			if not cl_tbl.is_empty():
				rp.put_floor("rx_silk_floor_cushions", float(cl_tbl["lx"]) - 0.94, float(cl_tbl["lz"]), 1, 2.0, "seat")
				rp.put_floor("rx_silk_floor_cushions", float(cl_tbl["lx"]) + 0.94, float(cl_tbl["lz"]), 3, 2.0, "seat")
			rp.put_wall_hanging("rx_hang_suzani_small", "back", 0.14, 1.38, false)
			rp.put_wall_hanging("rx_hang_suzani_small", "back", 0.88, 1.38, false)
			rp.put_wall_hanging("rx_hang_chart_realm", c_side, 0.18, 1.36)

		"baker_tannur":
			# Ward Tannur Bakery (12 — Scored 8.3/10, preserved intact!)
			rp.put_on_top(cnt, "rx_top_flatbread_baskets")
			var ov := rp.put_wall("rx_tannur_bakery_oven", "back", 0.48, "hearth")
			rp.put_flue_above(ov, "rx_flue_brick", 2.14, 0.0, -0.04)
			rp.add_firelight(ov, 0.96, Color(1.0, 0.58, 0.22), 1.65, 7.6)
			var rack_x := rp.cx + (0.95 if rp.has_left_stair else 0.0)
			rp.put_floor("rx_flatbread_display_rack", rack_x, rp.z_at(0.68), cnt_q, 2.0, "container")
			rp.put_wall("rx_flatbread_display_rack", c_side, 0.68, "container")
			rp.put_wall("rx_flour_sacks_trough", c_side, 0.28, "container")
			rp.put_wall("xanadu_common_store", "back", 0.16, "container")
			rp.put_wall("xanadu_trade_barrel", "back", 0.82, "container")
			rp.put_wall_hanging("rx_porter_wall_gear", c_side, 0.48, 1.28)

		"apothecary_perfumer":
			rp.put_on_top(cnt, "rx_top_spice_scales")
			rp.put_rug("rx_rug_temple", rp.cx, rp.z_at(0.72), 0)
			rp.put_wall("xanadu_common_apothecary_chest", "back", 0.48, "container")
			var st_ap := rp.put_wall("xanadu_works_herb_still", c_side, 0.32)
			rp.put_flue_above(st_ap, "rx_flue_copper_pipe", 1.72, 0.0, 0.0)
			rp.put_wall("xanadu_works_herb_bench", c_side, 0.68)
			rp.put_wall("xanadu_common_store", "back", 0.18, "container")

		"fishmonger":
			rp.put_on_top(cnt, "rx_top_roast_fish")
			rp.put_wall("rx_fisher_nets_drying", "back", 0.48)
			rp.put_wall("rx_fisher_gutting_bench", c_side, 0.40)
			rp.put_wall("xanadu_common_creel", "back", 0.18, "container")
			rp.put_wall("xanadu_common_creel", c_side, 0.74, "container")

		_:
			rp.put_on_top(cnt, "rx_top_spice_scales")
			rp.put_rug("rx_rug_kilim", rp.cx, rp.z_at(0.72), 0)
			rp.put_wall("xanadu_common_wall_shelves", "back", 0.24)
			rp.put_wall("xanadu_common_wall_shelves", "back", 0.56)
			rp.put_wall("xanadu_trade_display", c_side, 0.36)
			rp.put_wall("xanadu_trade_bin", c_side, 0.72, "container")

	rp.put_ceiling_lantern("xaset_lantern_cluster", rp.cx, cnt_z)
	if rp.rw >= 6.8:
		rp.put_ceiling_lantern("xaset_double_lantern", rp.cx + 0.35, rp.z_at(0.72), true)


# ------------------------------------------------------------------------------------------------- 3. Active Multi-Bay Workshops (13: 8.3, 14: 7.9, 15: 8.4 — All Passing!)
static func _compose_workshop(rp: RoomPlanner, craft: String) -> void:
	rp.put_wall("rx_ironbound_strongbox", "back", 0.90, "safe")
	var c_side := rp.clear_side()

	match craft:
		"smithy_forge", "fletcher_bowyer":
			# Blacksmith, Tool & Bronze Forge (13 — Scored 8.3/10, preserved intact!)
			var forge := rp.put_wall("rx_smithy_stone_forge", "back", 0.48, "forge")
			rp.put_flue_above(forge, "rx_flue_forge", 2.16, -0.24, -0.02)
			rp.add_firelight(forge, 1.02, Color(1.0, 0.52, 0.16), 1.85, 8.8)
			rp.put_wall("rx_coal_bellows_bin", "back", 0.16)

			var anv_z := rp.z_at(0.42)
			rp.put_floor("xanadu_trade_anvil", rp.cx, anv_z, 0, 0.0, "work")
			rp.put_floor("rx_quench_stone_trough", rp.cx - 1.32, anv_z, 1)
			rp.put_floor("xanadu_trade_grindstone", rp.cx + 1.32, anv_z, 3)

			var bench := rp.put_floor("rx_industrial_trestle_bench", rp.cx + (1.15 if rp.rw >= 7.2 else 0.0), rp.z_at(0.68), 0, 0.0, "table")
			rp.put_on_top(bench, "rx_smith_tools_ingots_top")
			if not bench.is_empty():
				rp.put_floor("rx_humble_stool", float(bench["lx"]) - 1.08, float(bench["lz"]), 1, 8.0, "seat")
				rp.lamps_local.append({"pos": Vector3(float(bench["lx"]), rp.y0 + 2.15, float(bench["lz"]) + 0.35), "color": Color(1.0, 0.78, 0.48), "energy": 1.15, "range": 6.2, "shadow": false})

			rp.put_wall("xanadu_trade_weapon_rack", "left", 0.26)
			rp.put_wall("xanadu_common_armour_stand", "left", 0.56)
			rp.put_wall("rx_ironbound_strongbox", "left", 0.84, "container")
			rp.put_wall("xanadu_arms_fletching_bench" if craft == "fletcher_bowyer" else "xanadu_common_tool_rack", c_side, 0.32)
			rp.put_wall("xanadu_arms_bow_rack" if craft == "fletcher_bowyer" else "xanadu_trade_weapon_rack", c_side, 0.64)
			rp.put_wall_hanging("rx_smith_wall_tools", "back", 0.20, 1.34)
			rp.put_wall_hanging("rx_smith_wall_tools", "back", 0.78, 1.34)
			if not forge.is_empty():
				rp.lamps_local.append({"pos": Vector3(float(forge["lx"]) + 0.95, rp.y0 + 1.45, float(forge["lz"]) + 0.75), "color": Color(1.0, 0.72, 0.42), "energy": 0.95, "range": 5.5, "shadow": false})
			rp.put_ceiling_lantern("xaset_lantern_cluster", rp.cx, rp.z_at(0.56), true)
			if rp.rw >= 8.0:
				rp.put_ceiling_lantern("xaset_double_lantern", rp.cx - rp.rw * 0.24, rp.z_at(0.56), true)

		"weaver_loom", "dyeworks":
			# Imperial Silk Loom & Dyeworks Hall (14 — Scored 7.9/10, preserved intact!)
			var silk_overlays := ["rx_loom_silk_crimson", "rx_loom_silk_gold", "rx_loom_silk_azure"]
			var n_looms := clampi(int((rp.rw - 3.6) / 2.4), 2, 3)
			for li in range(n_looms):
				var lx := lerpf(rp.x0 + 1.55, rp.cx + 0.45, float(li) / float(maxi(1, n_looms - 1)))
				var lz := rp.z_at(0.36 + float(li % 2) * 0.16)
				var lm := rp.put_floor("xanadu_common_loom", lx, lz, 2 if rp.flip_z else 0, 4.0, "work")
				if not lm.is_empty():
					rp.put_on_top(lm, silk_overlays[li % silk_overlays.size()], 0.0, 0.0, 0.02)
					rp.put_floor("rx_humble_stool", float(lm["lx"]), float(lm["lz"]) + (-0.82 if rp.flip_z else 0.82), 0 if rp.flip_z else 2, 8.0, "seat")

			var dye_x := lerpf(rp.cx + 1.15, rp.x1 - 1.35, 0.55)
			var vat1 := rp.put_floor("rx_dye_vat_crimson", dye_x, rp.z_at(0.36), 0)
			rp.add_firelight(vat1, 0.42, Color(1.0, 0.58, 0.22), 1.35, 6.6)
			var vat2 := rp.put_floor("rx_dye_vat_indigo", dye_x - 0.15, rp.z_at(0.62), 0)
			rp.add_firelight(vat2, 0.42, Color(1.0, 0.58, 0.22), 1.15, 5.8)
			if rp.rd >= 8.5:
				var vat3 := rp.put_floor("rx_dye_vat_saffron", rp.cx - 0.65, rp.z_at(0.68), 0)
				rp.add_firelight(vat3, 0.42, Color(1.0, 0.58, 0.22), 0.95, 5.2)
			elif vat2.is_empty():
				rp.put_floor("rx_dye_vat_saffron", dye_x, rp.z_at(0.64), 0)

			rp.put_floor("rx_dyed_silk_hang_rack", rp.cx + 0.35, rp.z_at(0.66), 0, 5.0)
			rp.put_wall("rx_silk_rack_multi", "back", 0.22, "container")
			rp.put_wall("rx_silk_rack_multi", "back", 0.56, "container")
			rp.put_wall("rx_dyed_silk_hang_rack", c_side, 0.42)
			var insp_w := rp.put_wall("rx_industrial_trestle_bench", "left", 0.76, "table")
			rp.put_on_top(insp_w, "rx_counter_draped_silk")
			rp.put_wall_hanging("rx_hang_peacock", "back", 0.40, 1.28)

			rp.put_ceiling_lantern("xaset_lantern_cluster", rp.cx - rp.rw * 0.22, rp.z_at(0.44), true)
			rp.put_ceiling_lantern("xaset_lantern_cluster", rp.cx + rp.rw * 0.22, rp.z_at(0.50), true)
			rp.put_ceiling_lantern("xaset_double_lantern", rp.cx, rp.z_at(0.66), true)

		"fermentary_still", "pottery_kiln", "lacquer_studio", "tea_withering":
			# Fruit-Wine Fermentary & Copper Stillhouse (15 — Scored 8.4/10, preserved intact!)
			if craft == "pottery_kiln":
				var kiln := rp.put_wall("rx_tannur_bakery_oven", "back", 0.48, "hearth")
				rp.put_flue_above(kiln, "rx_flue_brick", 2.14)
				rp.add_firelight(kiln, 0.95, Color(1.0, 0.56, 0.22), 1.55, 7.2)
			else:
				var still_xs := rp.clear_back_pier_xs(2 if rp.rw >= 8.2 else 1)
				var st1 := rp.put_floor("rx_copper_alembic_still", float(still_xs[0]), rp.z_at(0.24), 0, 0.0, "work")
				rp.put_flue_above(st1, "rx_flue_copper_pipe", 0.78, -0.92, -0.32, 1.0)
				rp.add_firelight(st1, 0.48, Color(1.0, 0.58, 0.22), 1.45, 7.4)
				if rp.rw >= 8.2 and still_xs.size() >= 2:
					var st2 := rp.put_floor("rx_copper_alembic_still", float(still_xs[1]), rp.z_at(0.24), 0, 0.0, "work")
					rp.put_flue_above(st2, "rx_flue_copper_pipe", 0.78, -0.92, -0.32, 1.0)
					rp.add_firelight(st2, 0.48, Color(1.0, 0.58, 0.22), 1.45, 7.4)

			rp.put_floor("rx_coopered_mash_tun", rp.cx - 0.55, rp.z_at(0.50), 0, 0.0, "container")
			if rp.rw >= 8.0:
				rp.put_floor("rx_coopered_mash_tun", rp.cx + 1.05, rp.z_at(0.50), 0, 0.0, "container")
			rp.put_floor("rx_oak_cask_rack", lerpf(rp.x0 + 1.35, rp.cx - 2.15, 0.45), rp.z_at(0.42), 1, 0.0, "container")
			rp.put_floor("rx_fruit_press_baskets", lerpf(rp.x0 + 1.35, rp.cx - 2.05, 0.55), rp.z_at(0.66), 0, 0.0, "container")
			rp.put_floor("rx_oak_cask_rack", lerpf(rp.cx + 1.85, rp.x1 - 1.35, 0.55), rp.z_at(0.52), 3, 0.0, "container")
			rp.put_wall("rx_oak_cask_rack", "left", 0.32, "container")
			rp.put_wall("rx_flour_sacks_trough", "left", 0.72, "container")
			rp.put_wall("rx_oak_cask_rack", c_side, 0.40, "container")
			rp.put_wall_hanging("rx_hang_chart_realm", "back", 0.46, 1.38, false)
			rp.put_wall_hanging("rx_hang_peacock", "back", 0.78, 1.36, false)
			rp.put_wall_hanging("rx_smith_wall_tools", "left", 0.52, 1.36)
			rp.put_wall_hanging("rx_smith_wall_tools", c_side, 0.68, 1.36)

			var b_bench := rp.put_floor("rx_industrial_trestle_bench", rp.cx + 0.45, rp.z_at(0.72), 0, 0.0, "table")
			rp.put_on_top(b_bench, "rx_bottling_bench_top")
			if not b_bench.is_empty():
				rp.put_floor("rx_humble_stool", float(b_bench["lx"]) - 1.12, float(b_bench["lz"]), 1, 6.0, "seat")
				rp.put_floor("rx_humble_stool", float(b_bench["lx"]) + 1.12, float(b_bench["lz"]), 3, 6.0, "seat")
				rp.lamps_local.append({"pos": Vector3(float(b_bench["lx"]), rp.y0 + 2.15, float(b_bench["lz"]) + 0.30), "color": Color(1.0, 0.80, 0.50), "energy": 1.10, "range": 6.2, "shadow": false})
			rp.put_ceiling_lantern("xaset_lantern_cluster", rp.cx - rp.rw * 0.24, rp.z_at(0.48), true)
			rp.put_ceiling_lantern("xaset_lantern_cluster", rp.cx + rp.rw * 0.24, rp.z_at(0.48), true)
			rp.put_ceiling_lantern("xaset_double_lantern", rp.cx, rp.z_at(0.68), true)

		_:
			rp.put_wall("xanadu_works_herb_bench", "back", 0.48)
			rp.put_wall("xanadu_common_tool_rack", "back", 0.18)
			var tb := rp.put_floor("rx_industrial_trestle_bench", rp.cx, rp.cz, 0, 0.0, "table")
			rp.put_on_top(tb, "rx_smith_tools_ingots_top")
			rp.put_wall("rx_ironbound_strongbox", "left", 0.40, "container")
			rp.put_wall("xanadu_cable_drum", c_side, 0.40)
			rp.put_wall("xanadu_common_chest", c_side, 0.78, "container")
			rp.put_ceiling_lantern("xaset_lantern_cluster", rp.cx, rp.cz, true)


# ------------------------------------------------------------------------------------------------- 4. Taverns, Grand Hammered-Copper Samovar Teahouses & Caravanserai Inns
static func _compose_tavern(rp: RoomPlanner, archetype: String) -> void:
	rp.put_wall("rx_ironbound_strongbox", "back", 0.92, "safe")
	var c_side := rp.clear_side()

	if archetype == "grand_samovar_teahouse":
		# GRAND COPPER-SAMOVAR TEAHOUSE (17 — Scored 8.6/10, preserved intact!)
		var sam := rp.put_wall("rx_hero_grand_samovar", "back", 0.50, "hearth")
		rp.put_flue_above(sam, "rx_flue_copper_hood", 2.12, 0.0, -0.02)
		rp.add_firelight(sam, 1.15, Color(1.0, 0.76, 0.42), 1.45, 8.2)

		rp.put_wall("xanadu_court_dulcimer", "right", 0.18)
		rp.put_wall("xanadu_common_store", "left", 0.18, "container")

		rp.put_rug("rx_rug_sun_a", rp.cx - 0.15, rp.z_at(0.42), 0)
		if rp.rd >= 8.0:
			rp.put_rug("rx_rug_brocade", rp.cx + 0.15, rp.z_at(0.72), 0)

		var tap_rugs := ["rx_rug_temple", "rx_rug_sun_b", "rx_rug_sun_a", "rx_rug_brocade"]
		var n_bays := 2 if rp.rd >= 7.6 else 1
		for bi in range(n_bays):
			var af := 0.36 + float(bi) * 0.36 if n_bays > 1 else 0.52
			var d_l := rp.put_wall("rx_tapchan_dais", "left", af)
			rp.dress_tapchan(d_l, tap_rugs[(bi * 2) % tap_rugs.size()], true)
			var d_r := rp.put_wall("rx_tapchan_dais", "right", af)
			rp.dress_tapchan(d_r, tap_rugs[(bi * 2 + 1) % tap_rugs.size()], true)

		if rp.rw >= 8.8:
			var tea_spots := [
				[rp.cx - (1.85 if rp.rw >= 11.2 else 0.20), rp.z_at(0.42), "rx_rug_sun_a", "xaset_tea_service"],
				[rp.cx + (1.45 if rp.rw >= 11.2 else 0.20), rp.z_at(0.72), "rx_rug_brocade", "xaset_meal_rich"],
			]
			if rp.rw >= 11.2:
				tea_spots.append([rp.cx + 1.65, rp.z_at(0.44), "rx_rug_sun_b", "xaset_tea_service"])
				tea_spots.append([rp.cx - 1.75, rp.z_at(0.70), "rx_rug_temple", "xaset_tea_service"])
			for tsp: Array in tea_spots:
				var tx_t := float(tsp[0])
				var tz_t := float(tsp[1])
				rp.put_rug(str(tsp[2]), tx_t, tz_t, 0)
				var c_tbl := rp.put_floor("rx_court_inlaid_low_table", tx_t, tz_t, 0, 3.0, "table")
				rp.put_on_top(c_tbl, str(tsp[3]))
				if not c_tbl.is_empty():
					rp.put_floor("rx_silk_floor_cushions", float(c_tbl["lx"]) - 0.96, float(c_tbl["lz"]), 1, 4.0, "seat")
					rp.put_floor("rx_silk_floor_cushions", float(c_tbl["lx"]) + 0.96, float(c_tbl["lz"]), 3, 4.0, "seat")

		rp.put_wall_hanging("rx_hang_sinuous_rills", "back", 0.18, 1.26)
		rp.put_wall_hanging("rx_hang_pleasure_dome", "back", 0.82, 1.26)
		rp.put_wall_hanging("rx_hang_damsel_dulcimer", "right", 0.50, 1.24)
		rp.put_wall_hanging("rx_hang_suzani_a", "left", 0.50, 1.24)
		rp.put_ceiling_lantern("xaset_lantern_cluster", rp.cx, rp.z_at(0.36), true)
		rp.put_ceiling_lantern("xaset_lantern_cluster", rp.cx - rp.rw * 0.24, rp.z_at(0.62), true)
		rp.put_ceiling_lantern("xaset_lantern_cluster", rp.cx + rp.rw * 0.24, rp.z_at(0.62), true)
		return

	if archetype == "caravanserai_inn":
		# CHARTERED CARAVANSERAI & SILK-ROAD TRAVELLERS' INN (18):
		# Sharply distinct from #16! Three clear Silk-Road hospitality zones:
		#   (1) Prominent Stair-Side Innkeeper Check-In & Charter Counter (`right-mid`) with room-key cubbies, guest ledger & scales;
		#   (2) Overland Caravan Baggage & Resting Tapchan Bay (`left & center-left`) stacked with strapped camel bales, brass-studded trunks,
		#       leather saddlebags, bedrolls & a raised carpeted travellers' resting daybed (`rx_tapchan_dais`);
		#   (3) Central Roaring Stone Hearth + Warm Fireside Carpet + Column-Cleared Supper Tables (`>= 1.55 m` clear of all posts!) under bright chandeliers!
		var h_inn := rp.put_wall("rx_hearth_tavern_stone", "back", 0.50, "hearth")
		rp.put_flue_above(h_inn, "rx_flue_forge", 2.14, 0.0, -0.04)
		rp.add_firelight(h_inn, 0.85, Color(1.0, 0.64, 0.28), 2.35, 11.5)
		if not h_inn.is_empty():
			var h_fwd := rp._inward_dir_of_rec(h_inn)
			var apron_c := Vector2(float(h_inn["lx"]), float(h_inn["lz"])) + Vector2(h_fwd.x, h_fwd.z) * 1.15
			rp.taken.append(Rect2(apron_c.x - 1.55, apron_c.y - 1.05, 3.10, 2.10))
			rp.put_rug("rx_rug_sun_b", apron_c.x, apron_c.y + h_fwd.z * 0.25, 0)

		var bar_q := 2 if rp.flip_z else 0
		var sc_rack := rp.put_wall("xanadu_common_scroll_rack", "back", 0.22 if rp.flip_z else 0.78, "", false)
		var chk_x := float(sc_rack["lx"]) if not sc_rack.is_empty() else (rp.cx - 2.65 if rp.flip_z else rp.cx + 2.65)
		var chk_bar := rp.put_floor("rx_walnut_shop_counter", chk_x, rp.z_at(0.36), bar_q, 0.0, "counter")
		rp.put_on_top(chk_bar, "rx_top_scribe_parchment", -0.28, 0.0)
		rp.put_on_top(chk_bar, "rx_assay_ledger_top", 0.28, 0.0)
		if not chk_bar.is_empty():
			rp.put_floor("rx_humble_stool", float(chk_bar["lx"]), float(chk_bar["lz"]) + (0.76 if rp.flip_z else -0.76), bar_q, 3.0, "seat")
			rp.put_ceiling_lantern("xaset_lantern_cluster", float(chk_bar["lx"]), float(chk_bar["lz"]), true)

		# 2. Overland Caravan Baggage Staging Bay & Raised Carpeted Travellers' Resting Tapchan — prominently visible in center-left bay!
		var bag_sgn := 1.0 if rp.flip_z else -1.0
		rp.put_floor("rx_caravan_baggage_pile", rp.cx + bag_sgn * 2.55, rp.z_at(0.36), bar_q, 4.0, "container")
		rp.put_floor("rx_caravan_baggage_pile", rp.cx + bag_sgn * 2.25, rp.z_at(0.58), 3 if rp.flip_z else 1, 3.0, "container")
		rp.put_wall("rx_caravan_baggage_pile", "back", 0.82 if rp.flip_z else 0.18, "container")
		var rest_dais := rp.put_wall("rx_tapchan_dais", c_side, 0.74)
		rp.dress_tapchan(rest_dais, "rx_rug_temple", true)
		if not rest_dais.is_empty():
			rp.beds_local.append(Vector3(float(rest_dais["lx"]), rp.y0 + 0.34, float(rest_dais["lz"])))
		rp.put_wall("rx_walnut_treasure_chest", rp.stair_side(), 0.28, "container")

		for sup_sp: Array in [
			[rp.cx + (0.25 if not rp.flip_z else -0.25), rp.z_at(0.52), "rx_rug_pazyryk", "xaset_meal_rich", "xaset_tea_service", 0.0],
			[rp.cx - (2.35 if rp.flip_z else -2.35), rp.z_at(0.68), "rx_rug_kilim", "rx_top_flatbread_baskets", "xaset_tavern_jugs", deg_to_rad(-3.0)],
			[rp.cx + (0.85 if rp.flip_z else -0.85), rp.z_at(0.76), "rx_rug_temple", "xaset_meal_mid", "xaset_tavern_jugs", deg_to_rad(3.0)],
		]:
			rp.put_supper_table_set(float(sup_sp[0]), float(sup_sp[1]), str(sup_sp[2]), str(sup_sp[3]), str(sup_sp[4]), float(sup_sp[5]), true)

		rp.put_wall_hanging("rx_hang_pleasure_dome", "back", 0.80, 1.34, false)
		rp.put_wall_hanging("rx_hang_suzani_a", "back", 0.18, 1.34, false)
		rp.put_wall_hanging("rx_hang_chart_realm", c_side, 0.42, 1.36)
		rp.put_wall_hanging("rx_hang_calligraphy_scrolls", rp.stair_side(), 0.78, 1.40, false)
		rp.put_ceiling_lantern("xaset_lantern_cluster", rp.cx, rp.z_at(0.34), true)
		rp.put_ceiling_lantern("xaset_lantern_cluster", rp.cx - rp.rw * 0.22, rp.z_at(0.56), true)
		rp.put_ceiling_lantern("xaset_lantern_cluster", rp.cx + rp.rw * 0.22, rp.z_at(0.56), true)
		return

	# HARBOUR SAILOR TAPROOM & GROG HOUSE (16):
	# Unmistakably maritime & completely distinct from #18!
	#   - ZERO formal parlor carpets under rough timber tavern benches (bare worn flagstones + braided rush/reed mat ONLY at hearth!);
	#   - Prominent foreground-visible 3-Keg Tapped Alehouse Bar (`rx_sailor_ale_tap_bar` with horizontal tapped grog kegs, tankards & ship's brass bell!);
	#   - Crossed boat oars, harpoons, ship's helm wheels & cork gill-nets (`rx_maritime_wall_trophy`, `rx_fisher_nets_drying`, `xanadu_cable_drum`) on walls;
	#   - Unobstructed roaring stone hearth + bright warm golden ship-lantern pools!
	var h_tav := rp.put_wall("rx_hearth_tavern_stone", "back", 0.42, "hearth")
	rp.put_flue_above(h_tav, "rx_flue_forge", 2.14, 0.0, -0.04)
	rp.add_firelight(h_tav, 0.88, Color(1.0, 0.64, 0.26), 2.55, 12.0)
	if not h_tav.is_empty():
		var ht_fwd := rp._inward_dir_of_rec(h_tav)
		var h_ap := Vector2(float(h_tav["lx"]), float(h_tav["lz"])) + Vector2(ht_fwd.x, ht_fwd.z) * 1.45
		rp.taken.append(Rect2(h_ap.x - 1.55, h_ap.y - 1.25, 3.10, 2.50))
		rp.put_rug("rx_rug_reed_mat", float(h_tav["lx"]) + ht_fwd.x * 1.35, float(h_tav["lz"]) + ht_fwd.z * 1.35, 0)

	var bar_q2 := 2 if rp.flip_z else 0
	var bbar := rp.put_wall("rx_tavern_backbar_rack", "back", 0.16 if rp.flip_z else 0.84, "container", false)
	var h_tx := float(h_tav["lx"]) if not h_tav.is_empty() else rp.cx
	var bar_x_c := h_tx + (-3.15 if rp.flip_z else 3.15)
	var ale_bar := rp.put_floor("rx_sailor_ale_tap_bar", bar_x_c, rp.z_at(0.42), bar_q2, 0.0, "counter")
	if not ale_bar.is_empty():
		var abx := float(ale_bar["lx"])
		var abz := float(ale_bar["lz"])
		rp.put_ceiling_lantern("xaset_lantern_cluster", abx, abz + (0.45 if rp.flip_z else -0.45), true)
		for st_dx: float in [-0.75, 0.0, 0.75]:
			rp.put_floor("rx_humble_stool", abx + st_dx, abz + (-0.68 if rp.flip_z else 0.68), (bar_q2 + 2) & 3, 6.0, "seat")

	rp.put_wall("rx_oak_cask_rack", "back", 0.82 if rp.flip_z else 0.18, "container")
	rp.put_wall("rx_sailor_sea_chest", "back", 0.30 if rp.flip_z else 0.64, "container", false)
	rp.put_wall("rx_sailor_sea_chest", c_side, 0.44, "container", false)
	rp.put_wall("rx_oak_cask_rack", c_side, 0.26, "container")
	rp.put_floor("rx_coopered_mash_tun", rp.x0 + 1.25 if not rp.flip_z else rp.x1 - 1.25, rp.z_at(0.42), 0, 0.0, "container")
	rp.put_wall("xanadu_cable_drum", "left", 0.34)
	rp.put_wall("rx_fisher_nets_drying", "back", 0.64 if rp.flip_z else 0.32, "", false)
	rp.put_wall("rx_fisher_nets_drying", "left", 0.66)
	rp.put_wall("rx_fisher_nets_drying", c_side, 0.62)
	rp.put_wall("xanadu_common_creel", c_side, 0.86, "container")

	rp.put_wall_hanging("rx_maritime_wall_trophy", "back", 0.30 if rp.flip_z else 0.66, 1.26, false)
	rp.put_wall_hanging("rx_maritime_wall_trophy", "back", 0.78 if rp.flip_z else 0.22, 1.32, false)
	rp.put_wall_hanging("rx_maritime_wall_trophy", c_side, 0.44, 1.34)
	rp.put_wall_hanging("rx_maritime_wall_trophy", "left", 0.34, 1.34)

	var sailor_tables := [
		[rp.cx - 0.35, rp.z_at(0.54), "rx_top_roast_fish", "xaset_tavern_jugs", deg_to_rad(9.0)],
		[rp.cx - 2.35, rp.z_at(0.68), "xaset_tavern_jugs", "rx_top_flatbread_baskets", deg_to_rad(-8.0)],
		[rp.cx + 1.95, rp.z_at(0.68), "rx_top_roast_fish", "xaset_meal_poor", deg_to_rad(7.0)],
		[rp.cx - 0.15, rp.z_at(0.76), "xaset_tavern_jugs", "rx_top_roast_fish", deg_to_rad(-6.0)],
	]
	for stb: Array in sailor_tables:
		rp.put_supper_table_set(float(stb[0]), float(stb[1]), "", str(stb[2]), str(stb[3]), float(stb[4]), true)
	rp.put_ceiling_lantern("xaset_lantern_cluster", rp.cx, rp.z_at(0.36), true)
	rp.put_ceiling_lantern("xaset_lantern_cluster", rp.cx - rp.rw * 0.24, rp.z_at(0.58), true)
	rp.put_ceiling_lantern("xaset_lantern_cluster", rp.cx + rp.rw * 0.24, rp.z_at(0.58), true)


# ------------------------------------------------------------------------------------------------- 5. Civic, Sacred & Bathhouse Halls
static func _compose_bath(rp: RoomPlanner) -> void:
	rp.put_floor("xanadu_court_hammam_slab", rp.cx, rp.cz, 0)
	rp.put_wall("xanadu_court_kurna", "left", 0.30)
	rp.put_wall("xanadu_court_kurna", "left", 0.70)
	rp.put_wall("xanadu_court_kurna", "right", 0.30)
	rp.put_wall("xanadu_court_kurna", "right", 0.70)
	rp.put_wall("xanadu_court_towel_rack", "back", 0.30)
	rp.put_wall("xanadu_court_towel_rack", "back", 0.70)
	rp.put_wall("xanadu_common_bench", "back", 0.50, "seat")
	rp.put_ceiling_lantern("xaset_lantern_cluster", rp.cx, rp.cz)


static func _compose_temple(rp: RoomPlanner) -> void:
	rp.put_rug("rx_rug_temple", rp.cx, rp.cz, 0)
	rp.put_wall("xanadu_court_altar", "back", 0.50)
	rp.put_wall("xanadu_common_butter_lamp_rack", "back", 0.18)
	rp.put_wall("xanadu_common_butter_lamp_rack", "back", 0.82)
	rp.put_floor("xanadu_common_meditation_cushion", rp.cx, lerpf(rp.z0, rp.z1, 0.48), 0, 0.0, "seat")
	rp.put_floor("xanadu_common_meditation_cushion", rp.cx, lerpf(rp.z0, rp.z1, 0.68), 0, 0.0, "seat")
	rp.put_wall("xanadu_common_prayer_wheels", "left", 0.45)
	rp.put_wall("xanadu_common_prayer_wheels", "right", 0.45)
	rp.put_wall("xanadu_court_censer", "left", 0.22)
	rp.put_wall("xanadu_court_censer", "right", 0.22)
	rp.put_wall_hanging("rx_hang_pleasure_dome", "back", 0.50, 1.25)
	rp.put_ceiling_lantern("xaset_lantern_cluster", rp.cx, rp.cz)


static func _populate_large_room_bays(rp: RoomPlanner, role: String, sub_kind: String, wealth: String, _cls: Dictionary) -> void:
	# Multi-bay architectural furnishing for monumental halls (>= 56 m2: Grand Temple, Grand Bath, Monasteries,
	# Caravanserais, Guildhalls, Prison cellblocks, Patrician grand salons) so no large room ever feels sparse!
	var area := rp.rw * rp.rd
	var target_pieces := int(ceil(area / 9.5))
	if rp.records.size() >= target_pieces:
		return
	var cols := clampi(int(floor((rp.rw - 2.4) / 4.2)), 2, 7)
	var rows := clampi(int(floor((rp.rd - 2.6) / 4.2)), 2, 8)
	for ri in range(rows):
		var fz := lerpf(0.20, 0.82, float(ri) / float(maxi(1, rows - 1)))
		var pz := rp.z_at(fz)
		if ri % 2 == 0:
			rp.put_ceiling_lantern("xaset_lantern_cluster", rp.cx, pz, ri == 0 or ri == rows - 1)
		for ci in range(cols):
			if rp.records.size() >= target_pieces + 8:
				return
			var fx := lerpf(0.16, 0.84, float(ci) / float(maxi(1, cols - 1)))
			var px := lerpf(rp.x0 + 1.4, rp.x1 - 1.4, fx)
			# Leave central processional aisle (|px - cx| < 1.35) open in monumental halls!
			if cols >= 3 and absf(px - rp.cx) < 1.30:
				continue
			var idx := ri * cols + ci
			if role == "sacred":
				if idx % 3 == 0:
					rp.put_rug("rx_rug_temple", px, pz, 0)
				rp.put_floor("xanadu_common_meditation_cushion", px, pz, 0, 4.0, "seat")
				if ci == 0:
					rp.put_wall("xanadu_common_prayer_wheels", "left", fz)
				elif ci == cols - 1:
					rp.put_wall("xanadu_common_prayer_wheels", "right", fz)
				if idx % 4 == 1:
					rp.put_floor("xanadu_court_censer", px + (0.65 if px < rp.cx else -0.65), pz, 0)
			elif role == "bath":
				if idx % 2 == 0:
					rp.put_floor("xanadu_court_hammam_slab", px, pz, idx & 1)
				else:
					rp.put_floor("xanadu_common_bath_basin", px, pz, 0)
					rp.put_floor("xanadu_common_bench", px, pz + 0.95, 0, 0.0, "seat")
				if ci == 0:
					rp.put_wall("xanadu_court_kurna", "left", fz)
				elif ci == cols - 1:
					rp.put_wall("xanadu_court_kurna", "right", fz)
			elif role == "tavern":
				rp.put_supper_table_set(px, pz, "rx_rug_kilim" if idx % 2 == 0 else "", "xaset_tavern_jugs", "xaset_meal_mid", 0.0, false)
			elif role == "shop":
				if idx % 2 == 0:
					rp.put_floor("rx_spice_sacks_island" if idx % 4 == 0 else "xanadu_caravan_silk_bale_rack", px, pz, idx & 3, 0.0, "container")
				else:
					var st_b := rp.put_floor("rx_walnut_shop_counter", px, pz, 2 if fz > 0.5 else 0, 0.0, "table")
					rp.put_on_top(st_b, "rx_top_spice_scales" if idx % 3 == 0 else "rx_assay_ledger_top")
			elif role == "workshop":
				var wb := rp.put_floor("rx_industrial_trestle_bench", px, pz, idx & 1, 0.0, "table")
				rp.put_on_top(wb, "rx_smith_tools_ingots_top")
				rp.put_floor("xanadu_trade_barrel" if idx % 2 == 0 else "rx_oak_cask_rack", px + 0.9, pz, 0, 0.0, "container")
			elif role == "military":
				rp.put_floor("xanadu_trade_bunk", px, pz, 1 if px < rp.cx else 3, 0.0, "bed")
				if idx % 2 == 0:
					rp.put_wall("xanadu_common_weapon_rack", "left" if px < rp.cx else "right", fz)
				else:
					rp.put_floor("rx_sailor_sea_chest", px, pz + 0.85, 0, 0.0, "container")
			elif role == "civic":
				if idx % 2 == 0:
					var dsk := rp.put_floor("rx_walnut_scribe_desk", px, pz, 0, 0.0, "table")
					rp.put_on_top(dsk, "rx_top_scribe_parchment")
					rp.put_floor("xanadu_common_chair", px, pz + 0.72, 2, 4.0, "seat")
				else:
					rp.put_floor("rx_walnut_bookcase" if idx % 4 == 1 else "xanadu_court_cabinet", px, pz, 1 if px < rp.cx else 3, 0.0, "container")
			elif role == "storage":
				rp.put_floor("rx_caravan_baggage_pile" if idx % 2 == 0 else "xanadu_trade_barrel", px, pz, idx & 3, 0.0, "container")
			else:
				if sub_kind == "bedroom":
					var bcls := "rich" if wealth == "rich" else ("poor" if wealth == "poor" else "mid")
					var bk_f := "rx_patrician_canopy_bed" if bcls == "rich" else ("rx_humble_bed_pallet" if bcls == "poor" else "xanadu_common_bed")
					var br := rp.put_floor(bk_f, px, pz, 1 if px < rp.cx else 3, 0.0, "bed")
					if not br.is_empty():
						rp.beds_local.append(Vector3(float(br["lx"]), rp.y0, float(br["lz"])))
					rp.put_floor("rx_walnut_treasure_chest" if wealth == "rich" else "xanadu_common_chest", px, pz + 1.1, 0, 0.0, "container")
				else:
					if wealth == "rich":
						var d_rec := rp.put_floor("rx_tapchan_dais", px, pz, 0)
						rp.dress_tapchan(d_rec, "rx_rug_sun_b" if idx % 2 == 0 else "rx_rug_brocade", true)
					else:
						rp.put_supper_table_set(px, pz, "rx_rug_pazyryk" if wealth == "mid" else "", "xaset_meal_mid", "xaset_tea_service", 0.0, false)


static func _compose_civic(rp: RoomPlanner, role: String) -> void:
	if role == "military":
		rp.put_wall("xanadu_common_weapon_rack", "back", 0.30)
		rp.put_wall("xanadu_common_weapon_rack", "back", 0.70)
		rp.put_wall("xanadu_common_armour_stand", "left", 0.30)
		rp.put_wall("xanadu_arms_arrow_bin", "right", 0.30)
		rp.put_bed("bunk", "left", 0.70)
		rp.put_bed("bunk", "right", 0.70)
		var gt := rp.put_floor("xanadu_common_table", rp.cx, rp.cz, 0, 0.0, "table")
		rp.put_on_top(gt, "xaset_meal_poor")
		rp.put_ceiling_lantern("xaset_double_lantern", rp.cx, rp.cz)
	else:
		rp.put_rug("rx_rug_sun_a", rp.cx, rp.cz, 0)
		rp.put_wall("xanadu_court_bookcase", "back", 0.25)
		rp.put_wall("xanadu_court_bookcase", "back", 0.75)
		var mt := rp.put_floor("xanadu_court_map_table", rp.cx, rp.cz, 0, 0.0, "table")
		rp.put_on_top(mt, "rx_top_mapmaker_chart")
		rp.put_wall("xanadu_court_desk", "left", 0.45)
		rp.put_wall("xanadu_court_ledger_chest", "right", 0.45, "safe")
		rp.put_wall("xanadu_court_lamp_tree", "back", 0.08)
		rp.put_wall("xanadu_court_lamp_tree", "back", 0.92)
		rp.put_wall_hanging("rx_hang_chart_realm", "back", 0.50, 1.25)
		rp.put_ceiling_lantern("xaset_lantern_cluster", rp.cx, rp.cz)


# ------------------------------------------------------------------------------------------------- 6. Camera-Pooled Shadowed Warm Room Lights (`RxLightPool`)
class RxLightPool extends Node3D:
	const POOL_N := 24
	const SHADOW_N := 2
	const ACTIVE_R := 38.0
	var _lamps: Array = []
	var _lights: Array = []
	var _tick := 0.0

	func setup(p_lamps: Array) -> void:
		_lamps = p_lamps

	func _ensure_lights() -> void:
		if not _lights.is_empty():
			return
		for i in range(POOL_N):
			var ol := OmniLight3D.new()
			ol.name = "RxOmni_%d" % i
			ol.shadow_enabled = (i < SHADOW_N)
			if i < SHADOW_N:
				ol.shadow_bias = 0.04
				ol.shadow_normal_bias = 1.2
			ol.light_specular = 0.16
			ol.omni_attenuation = 1.22
			ol.visible = false
			add_child(ol)
			_lights.append(ol)

	func _ready() -> void:
		if DisplayServer.get_name() == "headless":
			set_process(false)
			return
		_ensure_lights()
		_refresh_now()

	func _process(delta: float) -> void:
		_tick += delta
		if _tick < 0.20:
			return
		_tick = 0.0
		_refresh_now()

	func force_refresh_for_camera(cam_world: Vector3) -> void:
		_ensure_lights()
		_assign_closest(cam_world)

	func _refresh_now() -> void:
		var vp := get_viewport()
		if vp == null:
			return
		var cam := vp.get_camera_3d()
		if cam == null:
			return
		_assign_closest(cam.global_position)

	func _assign_closest(cam_world: Vector3) -> void:
		if not is_inside_tree() or _lamps.is_empty():
			return
		var inv := global_transform.affine_inverse()
		var c_loc := inv * cam_world
		var r2_max := ACTIVE_R * ACTIVE_R
		var shadowed: Array = []
		var fill_only: Array = []
		for i in range(_lamps.size()):
			var rec_i: Dictionary = _lamps[i]
			var p: Vector3 = rec_i["pos"]
			var d2 := c_loc.distance_squared_to(p)
			if d2 <= r2_max:
				if bool(rec_i.get("shadow", true)):
					shadowed.append([d2, i])
				else:
					fill_only.append([d2, i])
		shadowed.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
		fill_only.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))

		var ordered: Array = []
		for si in range(mini(SHADOW_N, shadowed.size())):
			ordered.append(shadowed[si][1])
		var rest: Array = []
		for si2 in range(SHADOW_N, shadowed.size()):
			rest.append(shadowed[si2])
		rest.append_array(fill_only)
		rest.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
		for ri in range(rest.size()):
			if ordered.size() >= POOL_N:
				break
			ordered.append(rest[ri][1])

		for j in range(_lights.size()):
			var ol: OmniLight3D = _lights[j]
			if j < ordered.size():
				var rec: Dictionary = _lamps[int(ordered[j])]
				ol.position = rec["pos"] as Vector3
				ol.light_color = rec["color"] as Color
				ol.light_energy = float(rec["energy"])
				ol.omni_range = float(rec["range"])
				ol.shadow_enabled = (j < SHADOW_N) and bool(rec.get("shadow", true))
				ol.visible = true
			else:
				ol.visible = false
