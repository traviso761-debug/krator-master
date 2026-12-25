class_name GirderHamletsRanches
extends RefCounted
## Builds Girder's Surrounding `2,000`-Resident Rural Network (`500` rural households):
##   - `4` Named Rural Hamlets (`1,100` residents = `290 + 280 + 270 + 260`):
##       1. Cascade Mill Hamlet (`-345, 250`, `290` pop)
##       2. North-Road Salvage & Charcoal Hamlet (`38, -555`, `280` pop)
##       3. East-Ridge Orchard & Silk Hamlet (`585, -135`, `270` pop)
##       4. Talia-Ford Border Hamlet (`365, 525`, `260` pop — mixed Beast-Rider + assimilated Izani `iziz-vernacular`!)
##   - `6` Named Beast-Rider Ranches & Stock-Kraals (`900` residents = `6 × 150`):
##       Longcrawler Millipede, Threehorn Grazing, Hardshell Osteoderm, Mammoth Salvage,
##       Ridge-Raptor Stud, and Staghorn Beetle & Honey Stead — complete with post-and-rail kraals,
##       great byres/stables, farmhouses, troughs, `CARGO.md` holds, and `27` live animated grazing herd beasts!
##   - Radial compacted laterite country roads linking all 4 gates, 3 brook bridges, hamlets, ranches & moot.

const MRTerrain := preload("res://mavs_refuge/mr_terrain_trees.gd")
const MRArch := preload("res://mavs_refuge/mr_arch_builder.gd")

var rural_br_city: Node3D = null
var rural_iz_city: Node3D = null
var herd_beasts: Array[Dictionary] = []
var mountable_beasts: Array[Dictionary] = []
var _anim_ctr: int = 0
var _light_acc: float = 99.0

var stats: Dictionary = {
	"hamlets_built": 0,
	"ranches_built": 0,
	"rural_br_lots": 0,
	"rural_izani_lots": 0,
	"herd_beasts_spawned": 0,
}


func build_all(
	layout: RefCounted,
	mat_lib: RefCounted,
	interiors: RefCounted,
	fauna_stations: RefCounted,
	outskirts_root: Node3D,
	fauna_root: Node3D,
	interiors_root: Node3D
) -> void:
	layout_ref = layout
	var grp := Node3D.new()
	grp.name = "RuralHamletsAndRanches"
	outskirts_root.add_child(grp)

	var col_sb := StaticBody3D.new()
	col_sb.name = "RuralKraalsAndRoadsBody"
	grp.add_child(col_sb)

	var timber_st := SurfaceTool.new(); timber_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stone_st := SurfaceTool.new();  stone_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var crop_st := SurfaceTool.new();   crop_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var road_st := SurfaceTool.new();   road_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var br_lots: Array = []
	var iz_lots: Array = []

	# 1. Radial Country Road Verges & Paving Stones (`layout.ground_trails`)
	for tr_v: Variant in layout.get("ground_trails"):
		var tr_d: Dictionary = tr_v
		var pts: Array = tr_d["pts"]
		for pi: int in range(pts.size() - 1):
			var p0: Vector2 = pts[pi]
			var p1: Vector2 = pts[pi + 1]
			var seg_l: float = p0.distance_to(p1)
			var n_s: int = maxi(2, int(roundf(seg_l / 14.0)))
			for si: int in range(n_s):
				var u0: float = float(si) / float(n_s)
				var u1: float = float(si + 1) / float(n_s)
				var qm: Vector2 = p0.lerp(p1, 0.5 * (u0 + u1))
				var rv_rd: Vector2 = layout.call("river_near", qm.x, qm.y)
				if rv_rd.x < float(layout.call("river_half_at", rv_rd.y)) + 7.5:
					continue
				var q0: Vector2 = p0.lerp(p1, u0)
				var q1: Vector2 = p0.lerp(p1, u1)
				var a3 := Vector3(q0.x, float(layout.call("terrain_h", q0.x, q0.y)) - 0.06, q0.y)
				var b3 := Vector3(q1.x, float(layout.call("terrain_h", q1.x, q1.y)) - 0.06, q1.y)
				var dv: Vector3 = b3 - a3
				var dl: float = dv.length()
				if dl < 0.2:
					continue
				var fdir: Vector3 = dv / dl
				var side := Vector3(-fdir.z, 0.0, fdir.x).normalized()
				MRTerrain._add_oriented_box_mesh(road_st, (a3 + b3) * 0.5, fdir, side, dl + 0.35, 0.18, 4.8)

	# 2. Four Named Rural Hamlets (`1,100` pop total = `290 + 280 + 270 + 260`)
	for hm_v: Variant in layout.get("hamlets"):
		var hm: Dictionary = hm_v
		var hid: String = str(hm["id"])
		var hpos: Vector3 = hm["pos"]
		var htribe: String = str(hm["tribe"])
		var is_izani: bool = bool(hm.get("is_mixed_izani", false))

		MRArch._spawn_tlaai_totem_post(grp, mat_lib, hpos + Vector3(0.0, 0.0, -8.0), str(hm["tlaai"]), htribe, interiors.get("places"))
		interiors.call("place_prop", "br_common_hearth#0", hpos + Vector3(0.0, 0.04, 0.0), 0.0, 1.15, false, hid)
		for bi_h: int in range(3):
			var ba_h: float = float(bi_h) / 3.0 * TAU + 0.3
			var bp_h := hpos + Vector3(cos(ba_h) * 4.4, 0.04, sin(ba_h) * 4.4)
			interiors.call("place_prop", "br_common_bench#0", bp_h, atan2(-cos(ba_h), -sin(ba_h)), 1.05, false, hid)

		var bldgs: Array = hm["buildings"]
		for bi_b: int in range(bldgs.size()):
			var bd: Dictionary = bldgs[bi_b]
			var off2: Vector2 = bd["off"]
			var wx: float = hpos.x + off2.x
			var wz: float = hpos.z + off2.y
			var wy: float = float(layout.call("terrain_h", wx, wz))
			var yaw: float = float(bd["yaw"])
			var p_raw: String = str(bd["proto"]).split("#")[0]
			var kit_k: String = str(bd.get("kit", hm.get("kit", "beast-riders")))
			if kit_k == "mixed_izani":
				kit_k = "beast-riders"
			var lot_d := {
				"id": "%s_b%d" % [hid, bi_b],
				"key": kit_k + ":" + p_raw,
				"v": 0,
				"x": wx, "y": wy, "z": wz,
				"ry": yaw,
			}
			if kit_k == "iziz-vernacular":
				iz_lots.append(lot_d)
			else:
				br_lots.append(lot_d)

			var trade_b: String = str(bd["trade"])
			var fwd_b := Vector3(sin(yaw), 0.0, cos(yaw))
			var right_b := Vector3(cos(yaw), 0.0, -sin(yaw))
			var front_p := Vector3(wx, wy + 0.06, wz) + fwd_b * 5.8
			if trade_b == "home":
				for k_bed: int in range(8):
					interiors.get("bed_slots").append({
						"pos": Vector3(wx, wy + 0.2, wz) + right_b * float(k_bed - 4) * 1.1,
						"yaw": yaw,
						"zone": "rural",
						"site_id": hid,
						"tribe": "izani_quetzal" if (is_izani and kit_k == "iziz-vernacular") else htribe,
						"indoor": true,
					})
			else:
				interiors.get("workstation_slots").append({
					"id": "ws_%s_%d" % [hid, bi_b],
					"trade": trade_b,
					"pos": front_p,
					"zone": "rural",
					"site_id": hid,
				})
				interiors.call("register_hold_anchor", "hold_%s_%d" % [hid, bi_b], "hamlet", front_p + right_b * 3.0, _goods_for_rural_trade(trade_b), interiors_root, "rural")
				for k_bed2: int in range(4):
					interiors.get("bed_slots").append({
						"pos": Vector3(wx, wy + 0.2, wz) + right_b * float(k_bed2 - 2) * 1.2,
						"yaw": yaw,
						"zone": "rural",
						"site_id": hid,
						"tribe": "izani_quetzal" if (is_izani and kit_k == "iziz-vernacular") else htribe,
						"indoor": true,
					})

		# 2 Fenced Hamlet Crop / Orchard Terraces per Hamlet
		for cp_s: float in [-1.0, 1.0]:
			var f_c := Vector3(hpos.x + cp_s * 44.0, float(layout.call("terrain_h", hpos.x + cp_s * 44.0, hpos.z - 8.0)), hpos.z - 8.0)
			_emit_kraal_fence(timber_st, col_sb, f_c, 16.0, 14.0, true)
			for r_c: int in range(3):
				var row := f_c + Vector3(0.0, 0.0, -4.0 + float(r_c) * 4.0)
				MRTerrain._add_oriented_box_mesh(crop_st, row + Vector3(0.0, 0.45, 0.0), Vector3.RIGHT, Vector3.BACK, 13.5, 0.85, 1.5)
				interiors.get("places").block(row, 0.0, Vector3(13.5, 0.85, 1.5))         # (whoever works here walks between the rows)

		stats["hamlets_built"] = int(stats["hamlets_built"]) + 1

	# 3. Six Named Beast-Rider Ranches & Stock-Kraals (`900` pop total = `6 × 150`) + `27` Live Grazing Herd Beasts!
	herd_beasts.clear()
	mountable_beasts.clear()
	var herds_grp := Node3D.new()
	herds_grp.name = "RanchGrazingHerds"
	fauna_root.add_child(herds_grp)

	for rn_v: Variant in layout.get("ranches"):
		var rn: Dictionary = rn_v
		var rid: String = str(rn["id"])
		var rpos: Vector3 = rn["pos"]
		var rtribe: String = str(rn["tribe"])
		var barn_raw: String = str(rn["barn_proto"]).split("#")[0]
		var house_raw: String = str(rn["house_proto"]).split("#")[0]

		# Great Barn / Byre / Stable on north edge + 2 Ranch Farmhouses on west/east edges + Stock Kraal in center-south!
		var barn_p := Vector3(rpos.x, float(layout.call("terrain_h", rpos.x, rpos.z - 22.0)), rpos.z - 22.0)
		br_lots.append({"id": rid + "_barn", "key": "beast-riders:" + barn_raw, "v": 0, "x": barn_p.x, "y": barn_p.y, "z": barn_p.z, "ry": 0.0})
		for hs_s: float in [-1.0, 1.0]:
			var hp_r := Vector3(rpos.x + hs_s * 30.0, float(layout.call("terrain_h", rpos.x + hs_s * 30.0, rpos.z - 8.0)), rpos.z - 8.0)
			br_lots.append({"id": "%s_house_%d" % [rid, 0 if hs_s < 0.0 else 1], "key": "beast-riders:" + house_raw, "v": 0, "x": hp_r.x, "y": hp_r.y, "z": hp_r.z, "ry": -hs_s * PI * 0.5})
			for kb_r: int in range(10):
				interiors.get("bed_slots").append({
					"pos": hp_r + Vector3(0.0, 0.2, float(kb_r - 5) * 0.9),
					"yaw": 0.0,
					"zone": "rural",
					"site_id": rid,
					"tribe": rtribe,
					"indoor": true,
				})

		var kraal_c := Vector3(rpos.x, float(layout.call("terrain_h", rpos.x, rpos.z + 10.0)), rpos.z + 10.0)
		_emit_kraal_fence(timber_st, col_sb, kraal_c, 36.0, 26.0, true)
		interiors.get("places").block(kraal_c, 0.0, Vector3(36.0, 2.0, 26.0))         # (the herd's)
		# Watering & fodder troughs inside the kraal
		MRTerrain._add_oriented_box_mesh(stone_st, kraal_c + Vector3(-11.0, 0.32, -8.0), Vector3.RIGHT, Vector3.BACK, 4.6, 0.58, 1.1)
		MRTerrain._add_oriented_box_mesh(timber_st, kraal_c + Vector3(11.0, 0.42, -8.0), Vector3.RIGHT, Vector3.BACK, 4.4, 0.72, 1.0)
		MRArch._spawn_tlaai_totem_post(grp, mat_lib, kraal_c + Vector3(6.5, 0.0, 14.2), str(rn["tlaai"]), rtribe, interiors.get("places"))

		var rgood: String = str(rn["good"])
		interiors.call("register_hold_anchor", "hold_" + rid, "ranch", barn_p + Vector3(6.5, 0.08, 6.0), [rgood, "grain", "cured_hides"], interiors_root, "rural")
		for kw_r: int in range(3):
			interiors.get("workstation_slots").append({
				"id": "ws_%s_%d" % [rid, kw_r],
				"trade": "beast_handler",
				"pos": kraal_c + Vector3(float(kw_r - 1) * 6.0, 0.05, -9.5),
				"zone": "rural",
				"site_id": rid,
			})

		# Spawn Live Animated Grazing Herd inside the Kraal!
		var sp_key: String = str(rn["species"])
		var tack_arr: Array = rn["tack"]
		var hcount: int = int(rn["herd_count"])
		for hi: int in range(hcount):
			var rec: Dictionary = fauna_stations.call("spawn_convoy_beast", sp_key, tack_arr) if fauna_stations != null else {}
			if rec.is_empty():
				continue
			var broot: Node3D = rec["root"]
			var ha: float = float(hi) / float(maxi(1, hcount)) * TAU + 0.4
			var hrad: float = 6.2 + float(hi % 2) * 3.8
			var bx: float = kraal_c.x + cos(ha) * hrad
			var bz: float = kraal_c.z + sin(ha) * (hrad * 0.72)
			var by: float = float(layout.call("terrain_h", bx, bz))
			broot.position = Vector3(bx, by, bz)
			broot.rotation.y = ha + PI * 0.65
			herds_grp.add_child(broot)

			var entry := {
				"rec": rec,
				"root": broot,
				"species": sp_key,
				"kraal_c": kraal_c,
				"phase": float(hi) * 1.37 + float(stats["ranches_built"]) * 0.9,
				"home_pos": broot.position,
				"home_yaw": broot.rotation.y,
				"ridden": false,
			}
			herd_beasts.append(entry)
			if hi == 0 and sp_key in ["br_ridge_raptor", "br_threehorn_tricorn", "br_staghorn_beetle"]:
				mountable_beasts.append(entry)
			stats["herd_beasts_spawned"] = herd_beasts.size()

		stats["ranches_built"] = int(stats["ranches_built"]) + 1

	# Instantiate Batched Multikit Cities for all Rural Beast-Rider & Assimilated Izani Buildings!
	var br_city := KratorMultikitCity.new("res://data/kits", "beast-riders")
	rural_br_city = br_city.build_plan({"lots": br_lots})
	rural_br_city.name = "RuralBeastRidersBuildings"
	grp.add_child(rural_br_city)
	MRArch._build_kit_lot_colliders(br_city, br_lots, rural_br_city, interiors.get("places"))
	KratorMultikitCity.update_lighting(rural_br_city, Vector3.ZERO, 0.4, KratorKitLighting.MODE_TRADITIONAL, 0.0)
	stats["rural_br_lots"] = br_lots.size()

	if not iz_lots.is_empty():
		var iz_city := KratorMultikitCity.new("res://data/kits", "iziz-vernacular")
		rural_iz_city = iz_city.build_plan({"lots": iz_lots})
		rural_iz_city.name = "TaliaFordAssimilatedIzaniBuildings"
		grp.add_child(rural_iz_city)
		MRArch._build_kit_lot_colliders(iz_city, iz_lots, rural_iz_city, interiors.get("places"))
		KratorMultikitCity.update_lighting(rural_iz_city, Vector3.ZERO, 0.4, KratorKitLighting.MODE_TRADITIONAL, 0.0)
		stats["rural_izani_lots"] = iz_lots.size()

	MRArch._commit_st(grp, "RuralKraalFences", timber_st, mat_lib.get_mat("timber_dark"), 1)
	MRArch._commit_st(grp, "RuralKraalTroughs", stone_st, mat_lib.get_mat("concrete_plinth"), 1)
	MRArch._commit_st(grp, "RuralHamletCrops", crop_st, mat_lib.get_mat("crop_leaf"), 1)
	MRArch._commit_st(grp, "RuralCountryRoads", road_st, mat_lib.get_mat("road_laterite"), 1)


static func _emit_kraal_fence(timber_st: SurfaceTool, col_sb: StaticBody3D, center: Vector3, w: float, d: float, south_gate: bool) -> void:
	var hw: float = w * 0.5
	var hd: float = d * 0.5
	var corners: Array[Vector3] = [
		center + Vector3(-hw, 0.0, -hd),
		center + Vector3(hw, 0.0, -hd),
		center + Vector3(hw, 0.0, hd),
		center + Vector3(-hw, 0.0, hd),
	]
	for si: int in range(4):
		var a: Vector3 = corners[si]
		var b: Vector3 = corners[(si + 1) % 4]
		var seg_l: float = a.distance_to(b)
		var n_p: int = maxi(3, int(roundf(seg_l / 3.4)))
		for pi: int in range(n_p):
			var u0: float = float(pi) / float(n_p)
			var u1: float = float(pi + 1) / float(n_p)
			if south_gate and si == 2 and absf(0.5 * (u0 + u1) - 0.5) < 0.16:
				continue
			var p0: Vector3 = a.lerp(b, u0)
			var p1: Vector3 = a.lerp(b, u1)
			var dir: Vector3 = (p1 - p0).normalized()
			var side := Vector3(-dir.z, 0.0, dir.x)
			var plen: float = p0.distance_to(p1)
			MRTerrain._add_oriented_box_mesh(timber_st, p0 + Vector3(0.0, 0.72, 0.0), Vector3.UP, side, 1.48, 0.18, 0.18)
			MRTerrain._add_oriented_box_mesh(timber_st, (p0 + p1) * 0.5 + Vector3(0.0, 1.18, 0.0), dir, side, plen, 0.11, 0.11)
			MRTerrain._add_oriented_box_mesh(timber_st, (p0 + p1) * 0.5 + Vector3(0.0, 0.64, 0.0), dir, side, plen, 0.10, 0.10)
			MRTerrain._add_oriented_box_collider(col_sb, (p0 + p1) * 0.5 + Vector3(0.0, 0.72, 0.0), dir, side, plen, 1.45, 0.24)


static func _goods_for_rural_trade(trade_s: String) -> Array[String]:
	match trade_s:
		"scrap_smith": return ["scrap_iron", "bone_spears"]
		"miller", "baker", "granary", "bough_farmer": return ["grain", "roasted_meat"]
		"weaver", "silk_spinner": return ["silk_cloth", "cordage"]
		"fletcher": return ["cordage", "bone_spears"]
		"orchard_farmer": return ["grain", "glow_fungus", "fungus_ale"]
		_: return ["grain", "cured_hides", "scrap_iron"]


func step_rural(dt: float, cam_pos: Vector3, sun_alt_rad: float, time_sec: float, fauna_stations: RefCounted, lighting_off: bool = false) -> void:
	_anim_ctr += 1
	if rural_br_city != null and cam_pos.y < 140.0:
		KratorMultikitCity.update_doors(rural_br_city, dt)
	if rural_iz_city != null and Vector2(cam_pos.x - 365.0, cam_pos.z - 525.0).length() < 260.0:
		KratorMultikitCity.update_doors(rural_iz_city, dt)

	_light_acc += dt
	if _light_acc >= 0.15:
		_light_acc = 0.0
		var lmode: String = KratorKitLighting.MODE_OFF if lighting_off else KratorKitLighting.MODE_TRADITIONAL
		if rural_br_city != null:
			KratorMultikitCity.update_lighting(rural_br_city, cam_pos, sun_alt_rad, lmode, time_sec)
		if rural_iz_city != null:
			KratorMultikitCity.update_lighting(rural_iz_city, cam_pos, sun_alt_rad, lmode, time_sec)

	if fauna_stations == null:
		return
	for hb: Dictionary in herd_beasts:
		if bool(hb.get("ridden", false)):
			continue
		var broot: Node3D = hb["root"]
		if broot == null or not is_instance_valid(broot):
			continue
		var d_cam: float = broot.position.distance_to(cam_pos)
		if d_cam > 230.0:
			continue
		# Gentle kraal grazing stroll + trough visit + alert call + terrain-normal slope grounding!
		var ph: float = float(hb["phase"]) + dt * 0.26
		hb["phase"] = ph
		var walking: bool = sin(ph * 0.72) > 0.36
		var kc: Vector3 = hb["kraal_c"]
		var hp: Vector3 = hb["home_pos"]
		if walking:
			var target := Vector3(
				clampf(hp.x + cos(ph * 0.85) * 4.4, kc.x - 14.0, kc.x + 14.0),
				hp.y,
				clampf(hp.z + sin(ph * 1.15) * 3.4, kc.z - 9.0, kc.z + 9.5)
			)
			target.y = float(layout_ref.call("terrain_h", target.x, target.z)) if layout_ref != null else hp.y
			var delta: Vector3 = target - broot.position
			if Vector2(delta.x, delta.z).length_squared() > 0.02:
				broot.position = broot.position.lerp(target, minf(1.0, dt * 0.65))
				var wyaw: float = lerp_angle(broot.rotation.y, atan2(delta.x, delta.z), minf(1.0, dt * 2.4))
				broot.rotation = _ground_rot(broot.position.x, broot.position.z, wyaw)
		else:
			var iyaw: float = float(hb["home_yaw"]) + sin(ph * 0.5) * 0.18
			broot.rotation = _ground_rot(broot.position.x, broot.position.z, lerp_angle(broot.rotation.y, iyaw, minf(1.0, dt * 1.5)))
		var rec_h: Dictionary = hb["rec"] as Dictionary
		var ap_h: AnimationPlayer = rec_h.get("anim_player") as AnimationPlayer
		if not walking and sin(ph * 1.15) > 0.89 and ap_h != null and ap_h.has_animation("rear_roar"):
			fauna_stations.call("_advance_fauna_anim", rec_h, "rear_roar", dt, d_cam)
		else:
			fauna_stations.call("animate_external_beast", rec_h, dt, 0.9 if walking else 0.0)


var layout_ref: RefCounted = null


func _ground_rot(x: float, z: float, yaw_r: float) -> Vector3:
	if layout_ref == null:
		return Vector3(0.0, yaw_r, 0.0)
	var fwd := Vector2(sin(yaw_r), cos(yaw_r))
	var rgt := Vector2(cos(yaw_r), -sin(yaw_r))
	var hf: float = float(layout_ref.call("terrain_h", x + fwd.x * 1.1, z + fwd.y * 1.1))
	var hb_v: float = float(layout_ref.call("terrain_h", x - fwd.x * 1.1, z - fwd.y * 1.1))
	var hr: float = float(layout_ref.call("terrain_h", x + rgt.x * 0.8, z + rgt.y * 0.8))
	var hl: float = float(layout_ref.call("terrain_h", x - rgt.x * 0.8, z - rgt.y * 0.8))
	return Vector3(clampf(-atan2(hf - hb_v, 2.2), -0.28, 0.28), yaw_r, clampf(atan2(hl - hr, 1.6), -0.22, 0.22))
