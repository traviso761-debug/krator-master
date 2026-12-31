extends SceneTree
## Headless verification suite for Open-World Highways, Graded Speed Bonus,
## Universal Click-to-Inspect (Dev vs Party Mode), and 5-Open-World Standards.

const MacroHighways := preload("res://krator/macro_highways.gd")
const WorldInspector := preload("res://krator/world_inspector.gd")
const PartyMember := preload("res://krator/party/kparty_member.gd")
const PartyHud := preload("res://krator/party/party_hud.gd")
const XaFlora := preload("res://xanadu/xa_flora.gd")
const SbFlora := preload("res://se_basins/sb_flora.gd")
const EhTrails := preload("res://krator/ehighlands_trails.gd")
const WorldStream := preload("res://krator/world_stream.gd")
const Swap := preload("res://krator/lplant/lplant_swap.gd")

var _pass := 0
var _fail := 0


class MockRegion extends RefCounted:
	var off := Vector2(-238000.0, -64200.0)

	func sphere_to_scene(sx: float, sz: float) -> Vector2:
		return Vector2(sx - off.x, sz - off.y)

	func local_to_scene(p: Vector3) -> Vector3:
		return p

	func height_at(_x: float, _z: float) -> float:
		return -510.0

	func lake_at(_x: float, _z: float) -> Dictionary:
		return {}


class MockOpenScene extends Node3D:
	var region: RefCounted = null
	var highways: KratorMacroHighways = null
	var town: RefCounted = null
	var sim: Node = null


class MockTown extends RefCounted:
	var laid: Dictionary = {}
	var city: KratorMultikitCity = null


func _check(cond: bool, msg: String) -> void:
	if cond:
		_pass += 1
		print("  PASS  " + msg)
	else:
		_fail += 1
		push_error("  FAIL  " + msg)
		print("  FAIL  " + msg)


func _init() -> void:
	print("=== openworld_standards_test ===")
	_test_highway_network_and_graded_speed()
	_test_party_member_road_pace()
	_test_world_inspector_dev_vs_party()
	_test_five_openworlds_and_lod_standards()
	print("=== SUMMARY: %d passed, %d failed ===" % [_pass, _fail])
	quit(0 if _fail == 0 else 1)


func _test_highway_network_and_graded_speed() -> void:
	var reg := MockRegion.new()
	var hwy := MacroHighways.new()
	var ok_xa := hwy.setup(reg, "xanadu_drawn")
	_check(ok_xa and hwy.roads.size() >= 350, "Greater Xanadu mounts >= 350 terrain-routed macro highways (%d)" % hwy.roads.size())
	_check(int(hwy.stats["tier_1"]) > 0 and int(hwy.stats["tier_2"]) > 0 and int(hwy.stats["tier_3"]) > 0,
		"All 3 modern highway tiers present (T1=%d, T2=%d, T3=%d, ExAnc=%d)" % [
			int(hwy.stats["tier_1"]), int(hwy.stats["tier_2"]), int(hwy.stats["tier_3"]), int(hwy.stats["ex_ancient"])
		])

	# Negative check: 0 Lizardman Coil roads & 0 underground_line bores on surface
	var leaked := 0
	for r_v: Variant in hwy.roads:
		var r: Dictionary = r_v
		if str(r.get("mode", "")) == "underground_line" or str(r.get("from", "")).begins_with("lz.") or str(r.get("to", "")).begins_with("lz.") \
				or str(r.get("from", "")) == "sodpa02bfv" or str(r.get("to", "")) == "sodpa02bfv":
			leaked += 1
	_check(leaked == 0, "Strict Lizardman autarky, Hub 01 concealment & 0 surface underground_line bores (%d leaks)" % leaked)

	# Monotonic graded speed bonus check + off-road negative check
	var r_t1: Dictionary = {}
	var r_t2: Dictionary = {}
	var r_t3: Dictionary = {}
	for r_v2: Variant in hwy.roads:
		var rd: Dictionary = r_v2
		if int(rd["quality_rank"]) == 3 and r_t1.is_empty():
			r_t1 = rd
		elif int(rd["quality_rank"]) == 2 and r_t2.is_empty():
			r_t2 = rd
		elif int(rd["quality_rank"]) == 1 and r_t3.is_empty():
			r_t3 = rd

	var p1: Vector2 = (r_t1["pts"] as PackedVector2Array)[0]
	var p2 := Vector2.ZERO
	for r_v_2: Variant in hwy.roads:
		var rd2: Dictionary = r_v_2
		if int(rd2["quality_rank"]) == 2:
			var pts2: PackedVector2Array = rd2["pts"]
			var cand2 := pts2[pts2.size() / 2]
			if is_equal_approx(hwy.speed_mult_at(cand2.x, cand2.y), MacroHighways.SPEED_TIER_2):
				p2 = cand2
				break
	var p3 := Vector2.ZERO
	for r_v_3: Variant in hwy.roads:
		var rd3: Dictionary = r_v_3
		if int(rd3["quality_rank"]) == 1:
			var pts3: PackedVector2Array = rd3["pts"]
			var cand3 := pts3[pts3.size() / 2]
			if is_equal_approx(hwy.speed_mult_at(cand3.x, cand3.y), MacroHighways.SPEED_TIER_3):
				p3 = cand3
				break
	var s1 := hwy.speed_mult_at(p1.x, p1.y)
	var s2 := hwy.speed_mult_at(p2.x, p2.y)
	var s3 := hwy.speed_mult_at(p3.x, p3.y)
	var s_off := hwy.speed_mult_at(987654.0, -987654.0)
	_check(s1 > s2 and s2 > s3 and s3 > s_off and is_equal_approx(s1, 1.22) and is_equal_approx(s2, 1.15) and is_equal_approx(s3, 1.08) and is_equal_approx(s_off, 1.0),
		"Strictly monotonic road-quality speed bonus: T1=%.2fx > T2=%.2fx > T3=%.2fx > Off-road=%.2fx" % [s1, s2, s3, s_off])

	# Map lines check
	var mlines := hwy.map_line_specs()
	_check(mlines.size() == hwy.roads.size(), "Region Map receives cartographic line specs for all %d highways" % mlines.size())

	# SE Basins & Eastern Highlands highway networks
	var hwy_sb := MacroHighways.new()
	_check(hwy_sb.setup(reg, "se_basins_drawn") and hwy_sb.roads.size() >= 20,
		"SE Basins mounts terrain-routed macro highways (%d)" % hwy_sb.roads.size())
	var hwy_eh := MacroHighways.new()
	_check(hwy_eh.setup(reg, "ehighlands") and hwy_eh.roads.size() >= 15,
		"Eastern Highlands mounts terrain-routed macro highways (%d)" % hwy_eh.roads.size())
	hwy.free()
	hwy_sb.free()
	hwy_eh.free()


func _test_party_member_road_pace() -> void:
	var m := PartyMember.new()
	m.inv = preload("res://krator/items/kinventory.gd").new(15.0)
	var base_spd := m.speed_now()
	m.road_pace = MacroHighways.SPEED_TIER_1
	var hwy_spd := m.speed_now()
	_check(is_equal_approx(hwy_spd / maxf(base_spd, 1e-5), MacroHighways.SPEED_TIER_1),
		"KPartyMember.speed_now() scales cleanly by road_pace (%.3f -> %.3f m/s)" % [base_spd, hwy_spd])
	m.free()


func _test_world_inspector_dev_vs_party() -> void:
	var sc := MockOpenScene.new()
	sc.region = MockRegion.new()
	var tw := MockTown.new()
	tw.laid = {
		"frame": {"datum_m": -510.0},
		"lots": [
			{
				"id": "gihon.mint.01",
				"kit": "xanadu",
				"key": "royal_mint_hall",
				"role": "mint_workshop",
				"x": 40.0,
				"y": -510.0,
				"z": -20.0,
				"ry": 0.0,
				"w": 18.0,
				"d": 14.0,
				"h": 9.0,
				"v": 2,
			}
		],
	}
	sc.town = tw
	sc.set_script(sc.get_script())

	# 1. Inspect a forge/press inside the building in Dev Mode (`dev_mode = true`)
	var dev_card := WorldInspector.inspect_world_point(
		sc,
		Vector3(41.0, -508.5, -19.0),
		{"name": "xanadu_trade_forge", "tags": "catalog:xanadu_trade_forge", "is_ground": false},
		true
	)
	var dev_props: Array = dev_card.get("properties", [])
	var prop_keys_dev := PackedStringArray()
	var made_val := ""
	var inside_val := ""
	var owner_val := ""
	var nation_val := ""
	var subfac_val := ""
	var cond_val := ""
	for p_v: Variant in dev_props:
		var pa: Array = p_v
		prop_keys_dev.append(str(pa[0]))
		match str(pa[0]):
			"Made of": made_val = str(pa[1])
			"Inside": inside_val = str(pa[1])
			"Owner": owner_val = str(pa[1])
			"Nation": nation_val = str(pa[1])
			"Subfaction": subfac_val = str(pa[1])
			"Condition": cond_val = str(pa[1])

	_check(str(dev_card.get("name", "")).contains("Forge") and made_val.to_lower().contains("firebrick"),
		"Inspector resolves object Name ('%s') & Made of ('%s')" % [str(dev_card.get("name", "")), made_val])
	_check(inside_val != "" and owner_val != "" and nation_val != "" and subfac_val != "" and cond_val != "",
		"Inspector resolves Containing Building ('%s') + Owner/Nation/Subfaction/Condition ('%s' | '%s' | '%s' | '%s')" % [
			inside_val, owner_val, nation_val, subfac_val, cond_val
		])
	_check(prop_keys_dev.has("Item Tags"), "Dev Mode includes 'Item Tags' row in inspection card")

	# 2. Negative-paired Party Mode check (`dev_mode = false`): full player info shown, raw 'Item Tags' omitted!
	var party_card := WorldInspector.inspect_world_point(
		sc,
		Vector3(41.0, -508.5, -19.0),
		{"name": "xanadu_trade_forge", "tags": "catalog:xanadu_trade_forge", "is_ground": false},
		false
	)
	var prop_keys_party := PackedStringArray()
	for p_v2: Variant in (party_card.get("properties", []) as Array):
		prop_keys_party.append(str((p_v2 as Array)[0]))
	_check(prop_keys_party.has("Made of") and prop_keys_party.has("Inside") and prop_keys_party.has("Owner") \
			and prop_keys_party.has("Nation") and prop_keys_party.has("Condition") and not prop_keys_party.has("Item Tags"),
		"Party Mode shows Name, Made of, Inside Building & Building Status while omitting raw Dev Item Tags")

	# 3. Direct building shell click (`is_ground = true` / `TownColliders`)
	var bld_card := WorldInspector.inspect_world_point(
		sc,
		Vector3(40.0, -505.0, -20.0),
		{"name": "TownColliders", "is_ground": false},
		false
	)
	_check(str(bld_card.get("badge", "")) == "BUILDING" and str(bld_card.get("name", "")).to_lower().contains("mint"),
		"Clicking merged TownColliders resolves directly to the Building record ('%s')" % str(bld_card.get("name", "")))
	sc.free()


func _test_five_openworlds_and_lod_standards() -> void:
	_check(is_equal_approx(XaFlora.tree_r(), 3200.0) and is_equal_approx(Swap.imp_r(), 440.0),
		"Greater Xanadu extended tree LODs active (3D mid=440 m, impostor=3200 m)")
	_check(is_equal_approx(SbFlora.effective_r_plants(), 2400.0),
		"SE Basins extended plant LOD reach active (2400 m)")
	_check(is_equal_approx(EhTrails.effective_piece_r(), 3600.0),
		"Eastern Highlands extended trail/highway LOD reach active (3600 m)")
	_check(is_equal_approx(WorldStream.default_flora_mid_r(), 3400.0),
		"Oidong/Pinnacle WorldStream extended mid-far tree LOD reach active (3400 m)")

	for sp: String in [
		"res://se_basins_open.gd",
		"res://walk.gd",
		"res://krator/catch_bowl.gd",
		"res://krator/macro_highways.gd",
		"res://krator/world_inspector.gd",
	]:
		var scr := load(sp) as GDScript
		_check(scr != null and scr.can_instantiate(), "Script loads and compiles cleanly: " + sp)
	var xa_src := FileAccess.get_file_as_string("res://xanadu_open.gd")
	var es_src := FileAccess.get_file_as_string("res://esper.gd")
	var eh_src := FileAccess.get_file_as_string("res://ehighlands_open.gd")
	_check(xa_src.contains("KratorMacroHighways") and xa_src.contains("is_near_settled") and xa_src.contains("_active_city_roots") and es_src.contains("update_interiors"),
		"Greater Xanadu & Esper base integrate KratorMacroHighways, progressive settle & interior room culling")
	_check(eh_src.contains("KratorMacroHighways") and eh_src.contains("is_near_settled") and eh_src.contains("_active_city_roots"),
		"Eastern Highlands open world integrates KratorMacroHighways, progressive settle & interior room culling")
