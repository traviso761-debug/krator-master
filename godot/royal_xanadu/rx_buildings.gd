extends RefCounted
## ROYAL XANADU BUILDING SET (`godot/royal_xanadu/rx_buildings.gd`)
## Converts the Citadel build's colorful procedural town shells (`godot/citadel/cd_town.gd`) into a first-class,
## hollow, enterable, slope-safe, multi-room architectural building set for Erehwon City:
##   - Tier-0 Exterior MultiMeshes (`cd_town.gdshader` + `cd_plume.gdshader`):
##     Preserves 100% of the Citadel build's ward limewash palettes (`ward(x, zz)`), `DRESS` trims, murals,
##     battered walls (`LEAN = 0.055`), upper sun-galleries, rooftop second-son rooms, drying mats, clotheslines,
##     5-colour corner prayer poles, rooftop `kiosk` pavilions, inter-roof `flags`, hearth `TownSmoke`, and `_great`
##     ribbed glazed melon domes — UPGRADED with real cut open doorways & wide open bazaar shopfront arches,
##     3D recessed jambs, open carved wooden door leaves, and slope-safe stone entrance stoops!
##   - Tier-1 1K PBR Architectural Interior Envelopes (`RxInteriorShells`, `96 m` spatial cells):
##     Zero outdoor mossy terrain indoors! Raised dry hardwood, walnut-and-kashi, terracotta, or dressed flagstone
##     floors, `1.08 m` carved cedar or turquoise kashi wainscot dado, warm limewash plaster walls with 3D recessed
##     sunlit window embrasures, polychrome kashi cornice friezes, exposed dark-cedar ceiling beams & plank/coffered
##     soffits (cutaway `[X]`-aware!), interior partition walls for cozy human-scaled rooms, and wooden stairs!
##   - Walkable Doorway-Gapped `StaticBody3D` Colliders (`RxBuildingColliders`, `64 m` spatial cells).

const Cd := preload("res://citadel/cd_kit.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const CdMats := preload("res://citadel/cd_mats.gd")
const CdCraft := preload("res://citadel/cd_craft.gd")
const Town := preload("res://citadel/cd_town.gd")
const Quarters := preload("res://citadel/cd_quarters.gd")
const White := preload("res://citadel/cd_white.gd")
const XaModularInteriors := preload("res://xanadu/xa_modular_interiors.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const XaShapeBody := preload("res://xanadu/xa_shape_body.gd")
const CutawayMat := preload("res://krator/cutaway_mat.gd")
const KBuildCache := preload("res://krator/kbuild_cache.gd")

const SHADER := preload("res://citadel/shaders/cd_town.gdshader")
const PLUME := preload("res://citadel/shaders/cd_plume.gdshader")

const TOWN_Z_OFF := 404.0
const LAKE_LVL := -520.0
const SIZES := Town.SIZES
const DEEP := Town.DEEP
const LEAN := Town.LEAN
const TILE := 450.0
const INT_CELL := 64.0
const COL_CELL := 64.0
const INT_VIS_END := 112.0
const WALL_T := 0.34
const FLOOR_T := 0.24

# Paint & part constants mirrored from cd_town.gd
const WHITE := Town.WHITE
const BLUE := Town.BLUE
const COBALT := Town.COBALT
const TURQ := Town.TURQ
const ROSE := Town.ROSE
const COCH := Town.COCH
const OCHRE := Town.OCHRE
const ORPI := Town.ORPI
const ORANGE := Town.ORANGE
const MADDER := Town.MADDER
const LEAF := Town.LEAF
const PIST := Town.PIST
const VIOLET := Town.VIOLET
const EARTH := Town.EARTH
const SKY := Town.SKY
const PEACH := Town.PEACH
const BLACK := Town.BLACK
const SLATE := Town.SLATE
const MALA := Town.MALA
const CINNA := Town.CINNA

const FOOT := Town.FOOT
const BODY := Town.BODY
const BAND := Town.BAND
const EAVE := Town.EAVE
const ROUND := Town.ROUND
const GLASS := Town.GLASS
const LIT := Town.LIT
const VAL := Town.VAL
const DOOR := Town.DOOR
const WOOD := Town.WOOD
const ROOF := Town.ROOF
const CLOTH := Town.CLOTH
const TILES := Town.TILES
const GILT := Town.GILT
const DRY := Town.DRY
const MELON := Town.MELON
const AWN := Town.AWN
const GOODS := Town.GOODS

static var _ext_meshes := {}
static var _ext_portals := {}      # mesh_key -> Array of normalized portal dicts on canonical size
static var _mesh_mutex := Mutex.new()
static var _shared_cd_mats: RefCounted = null


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func _r(c: int, p := -1) -> String:
	return "r%d" % c if p < 0 else "r%d.%d" % [c, p]


static func get_cd_mats() -> RefCounted:
	if _shared_cd_mats == null:
		_shared_cd_mats = CdMats.new()
		_shared_cd_mats.call("load_all", ["plaster.limewash.red", "rock.basalt.polygonal", "oak", "wal", "cal", "kash", "cobb"])
	return _shared_cd_mats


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


# ------------------------------------------------------------------------------------------------- 1. Deterministic Lot & Room Planning
## Plans every building lot in Erehwon City (`bldg_lots`) into Royal Xanadu architectural records.
## Updates each lot dictionary `L` in place with `L["rx_plan"]`, `L["y"]` (main floor datum), and `L["kit"] = "royal_xanadu"`.
static func plan_lots(bldg_lots: Array, h_fn: Callable, ways: Array = []) -> Array:
	var plans: Array = []
	var way_grid := _build_way_grid(ways)
	for idx in range(bldg_lots.size()):
		var L: Dictionary = bldg_lots[idx]
		var id := str(L.get("id", "rx_lot_%d" % idx))
		L["id"] = id
		var x := float(L.get("x", 0.0))
		var z := float(L.get("z", 0.0))
		var zz := z - TOWN_Z_OFF
		var w := maxf(4.0, float(L.get("w", 10.0)))
		var d := maxf(4.0, float(L.get("d", 10.0)))
		var h := maxf(4.0, float(L.get("h", 8.0)))
		var ry0 := float(L.get("ry", 0.0))
		var raw_key := str(L.get("key", "xa_mid_a"))
		var base_key := raw_key.get_slice("~", 0)
		var kind := str(L.get("kind", "house"))

		# Keep clear of White Water chute where standalone town trims overlaps
		if White.over(x, zz):
			continue

		var near_ways := _ways_near(way_grid, x, z)
		var cls := _normalize_lot_cls(L, XaModularInteriors.classify_lot(L, near_ways))
		var role := str(cls.get("role", "residential"))

		# Special non-house civic/infrastructure pieces
		if base_key in ["xa_slate_wall", "xa_quay", "xa_harbour_quay", "xa_ghat", "xa_bridge", "xa_orchard_plot", "xa_fish_racks", "qb_chorten", "xa_wayside_shrine"]:
			var y_sp := float(h_fn.call(x, z))
			if base_key == "xa_quay":
				y_sp = LAKE_LVL
			elif base_key == "xa_harbour_quay":
				y_sp = maxf(y_sp, LAKE_LVL + 2.1)
			elif base_key == "xa_ghat":
				y_sp = LAKE_LVL + 0.35
			L["y"] = y_sp
			var sp_plan := {
				"id": id, "lot": L, "special": base_key, "kind": kind, "cls": cls,
				"x": x, "y": y_sp, "z": z, "zz": zz, "w": w, "d": d, "h": h, "ry": ry0,
				"rooms": [], "doors_world": [], "commercial": false,
			}
			L["rx_plan"] = sp_plan
			plans.append(sp_plan)
			continue

		# Sample terrain across footprint to orient downhill (+z local faces downhill / streetward)
		var turn0 := Basis(Vector3.UP, ry0)
		var falls := _falls_on_terrain(Vector3(x, float(h_fn.call(x, z)), z), turn0, w, d, h_fn)
		var ry := ry0
		var best := _best_size_idx(w, d, h)
		var q_sz: Array = SIZES[best]
		var tall_k := h / float(q_sz[2])
		var deep := 0
		while deep < 3 and float(DEEP[deep]) * tall_k < falls.x + 0.8:
			deep += 1
		if int(falls.y) == 0 and deep > 0:
			ry = ry0 + PI
		# Also turn commercial buildings toward nearest street if gentle slope
		var best_way_yaw := _nearest_street_facing_yaw(x, z, ry, w, d, near_ways)
		if deep == 0 and best_way_yaw != INF:
			ry = best_way_yaw
		var turn := Basis(Vector3.UP, ry)

		# Sample 13 interior points + front/back street aprons in the final building orientation
		var y_center := float(h_fn.call(x, z))
		var y_uphill := y_center
		var y_low_corner := y_center
		for u_f: float in [-0.46, 0.0, 0.46]:
			for v_f: float in [-0.46, 0.0, 0.46]:
				var wp := Vector3(x, 0.0, z) + turn * Vector3(u_f * w, 0.0, v_f * d)
				var gh := float(h_fn.call(wp.x, wp.z))
				y_uphill = maxf(y_uphill, gh)
				y_low_corner = minf(y_low_corner, gh)
		var p_front_apron := Vector3(x, 0.0, z) + turn * Vector3(0.0, 0.0, d * 0.5 + 0.55)
		var p_back_apron := Vector3(x, 0.0, z) + turn * Vector3(0.0, 0.0, -d * 0.5 - 0.55)
		var y_front := float(h_fn.call(p_front_apron.x, p_front_apron.z))
		var y_back := float(h_fn.call(p_back_apron.x, p_back_apron.z))

		# Recompute deep so stone plinth always reaches below lowest corner
		var h_u := _unit(id, "hu")
		var h_r := _unit(id, "hr")
		var wealth := str(cls.get("wealth", L.get("wealth", "mid")))
		var h_vis := h * (0.88 + 0.26 * h_u + (0.12 if wealth == "rich" and h_r < 0.35 else 0.0))
		if kind != "house" and minf(w, d) > 11.0:
			h_vis = h

		# Slope-safe floor datum: y_main is ALWAYS >= y_uphill + 0.20 m so 0% of terrain ever enters the room!
		var slope_drop := y_uphill - y_front
		var steep_terrace := slope_drop > 1.45
		var y_main := (y_uphill + 0.20) if steep_terrace else (maxf(y_uphill, y_front) + 0.20)
		var max_plinth_need := y_main - y_low_corner + 1.2
		deep = 0
		while deep < 3 and float(DEEP[deep]) * (h_vis / float(q_sz[2])) < max_plinth_need:
			deep += 1
		if deep > 0:
			h_vis = maxf(h, h_vis)

		# Ward paints & dress (identical spirit to cd_town.gd)
		var paints := Town.ward(x, zz)
		var p_idx := _hash_u32(id + "|paint") % paints.size()
		var body_col: int = int(paints[p_idx]) if _unit(id, "pkeep") < 0.86 else int([WHITE, OCHRE, BLUE, ROSE, TURQ, ORANGE, PIST][_hash_u32(id + "|palt") % 7])
		if kind == "military":
			body_col = SLATE if (_hash_u32(id) % 2 == 0) else EARTH
		var dress_list: Array = Town.DRESS.get(body_col, Town.DRESS[WHITE])
		var dr: Array = dress_list[_hash_u32(id + "|dress") % dress_list.size()]
		var shows := (zz < -258.0 and _unit(id, "mural") < 0.30) or L.has("mural") or _unit(id, "mural2") < 0.07
		var pic := (1 + (_hash_u32(id + "|pic") % 3)) if (shows and body_col != SLATE) else 0
		var paint_custom := Color(
			float(body_col + 32 * int(dr[0])),
			float(int(dr[1]) + 32 * int(dr[2])),
			float(int(dr[3]) + 32 * pic),
			_unit(id, "seed")
		)

		var is_great := kind != "house" and minf(w, d) > 11.5 and h_vis >= (13.5 if kind == "landmark" else 8.5)
		var is_commercial := role in ["shop", "workshop", "tavern"]
		var arch_mode := "shop" if is_commercial else "house"
		var variant := _hash_u32(id + "|var") % 3

		# Build room boxes (in building local frame around (x, y_main, z) with rotation `ry`)
		var taper_in := LEAN * minf(h_vis, 4.2) + WALL_T
		var hw_in := maxf(1.8, w * 0.5 - taper_in)
		var hd_in := maxf(1.8, d * 0.5 - taper_in)
		var main_ceil := clampf(minf(h_vis - 0.85, 3.45 if wealth == "poor" else (3.85 if wealth == "mid" else 4.45)), 3.15, 5.2)
		if is_great:
			main_ceil = clampf(h_vis * 0.58, 4.8, 8.2)
		elif role in ["workshop", "tavern"]:
			main_ceil = clampf(minf(h_vis - 0.85, 4.15), 3.4, 4.8)

		var rooms: Array = []
		var doors_world: Array = []
		var sign_anchor := {}

		# Check if steep hillside lot gets a street-level vaulted lower room opening onto +z street!
		var has_lower_street_room := false
		var y_lower_world := y_front + 0.20
		var lower_depth := clampf(d * 0.45, 4.4, 7.6)
		var z_cut_local := hd_in - lower_depth
		if steep_terrace and (y_main - y_front) >= 2.65 and d >= 8.8 and not is_great:
			# Measure max terrain inside front strip [d*0.5 - lower_depth .. d*0.5]
			var max_front_g := y_front
			for u_s: float in [-0.42, 0.0, 0.42]:
				for z_s: float in [z_cut_local + 0.25, (z_cut_local + hd_in) * 0.5, hd_in - 0.15]:
					var p_s := Vector3(x, 0.0, z) + turn * Vector3(u_s * w, 0.0, z_s)
					max_front_g = maxf(max_front_g, float(h_fn.call(p_s.x, p_s.z)))
			if y_main - (max_front_g + 0.20) >= 2.60 and (max_front_g - y_front) <= 2.35:
				has_lower_street_room = true
				y_lower_world = max_front_g + 0.20
				var y_low_rel := y_lower_world - y_main
				var low_ceil_h := minf(3.35, -y_low_rel - 0.26)
				var low_door_w := 2.4 if is_commercial else 1.35
				var low_kind := role if is_commercial else ("storage" if wealth != "poor" else "residential")
				var low_doors := [{"wall": "front", "x": 0.0, "w": low_door_w, "h": minf(2.45, low_ceil_h - 0.25), "ground_drop": clampf(y_lower_world - y_front, 0.0, 2.45)}]
				rooms.append({
					"id": "street_lower",
					"role": low_kind,
					"cls": cls,
					"wealth": wealth,
					"box": [-hw_in, y_low_rel, z_cut_local, hw_in, y_low_rel + low_ceil_h, hd_in],
					"doors": low_doors,
					"windowed": true,
					"is_lower": true,
					"ext_walls": {"front": true, "back": false, "left": true, "right": true},
				})
				var low_door_wp := Vector3(x, y_front, z) + turn * Vector3(0.0, 0.0, d * 0.5 + 0.25)
				doors_world.append({"pos": low_door_wp, "dir": turn * Vector3.BACK, "role": low_kind})
				if is_commercial:
					var sign_x := minf(hw_in - 0.35, low_door_w * 0.5 + 0.65)
					var sign_wp := Vector3(x, y_lower_world + 2.35, z) + turn * Vector3(sign_x, 0.0, d * 0.5 + 0.52)
					sign_anchor = {
						"pos": sign_wp,
						"street_y": y_lower_world - 0.02,
						"front_center": Vector3(x, y_front + 0.04, z) + turn * Vector3(0.0, 0.0, d * 0.5 + 0.65),
						"yaw": ry,
						"door_w": low_door_w,
						"span_w": hw_in * 2.0,
					}

		# Main Floor & Full Multi-Storey / Multi-Wing Architectural Planning (claims 100% of enclosed height & monumental halls!)
		var main_role := "residential" if (has_lower_street_room and is_commercial) else role
		var main_front_open := not steep_terrace
		var main_door_wall := "front" if main_front_open else "back"
		var main_apron_y := y_front if main_front_open else y_back
		var sc_x_ext := (w / float(q_sz[0])) if not is_great else 1.0
		var proto_door_w := (2.6 if (main_role in ["shop", "workshop", "tavern"] and main_front_open) else 1.44)
		var main_door_w := minf(3.0, w * 0.34) if is_great else clampf(proto_door_w * minf(sc_x_ext, 1.15), 1.18, 2.85)
		var main_doors := [{
			"wall": main_door_wall,
			"x": 0.0,
			"w": main_door_w,
			"h": 2.55,
			"ground_drop": clampf(y_main - main_apron_y, 0.0, 1.85),
		}]
		# Match exact scaled prototype X coordinate of secondary bazaar shopfront arches in `_open_box`!
		var shop_arch_lim := hw_in - 0.45
		if hw_in * 2.0 >= 17.5 and hd_in * 2.0 >= 13.5:
			shop_arch_lim = clampf(hw_in * 0.32, 3.8, 8.2) - 0.35
		if (not is_great) and main_front_open and is_commercial and float(q_sz[0]) >= 9.2:
			var acx_p := minf(float(q_sz[0]) * 0.28, 3.35)
			if acx_p > 2.6 * 0.5 + 1.35:
				var aw_p := minf(2.2, float(q_sz[0]) * 0.22)
				var arch_cx_w := acx_p * sc_x_ext
				var arch_w_w := clampf(aw_p * minf(sc_x_ext, 1.15), 1.4, 2.4)
				if arch_cx_w + arch_w_w * 0.5 <= shop_arch_lim and arch_cx_w - arch_w_w * 0.5 > main_door_w * 0.5 + 0.30:
					for s_arch: float in [-1.0, 1.0]:
						main_doors.append({
							"wall": "front",
							"x": s_arch * arch_cx_w,
							"w": arch_w_w,
							"h": 2.45,
							"is_arch": true,
							"counter": main_role == "shop" and s_arch < 0.0,
							"ground_drop": 0.0,
						})

		_plan_all_upper_and_main_storeys(rooms, w, d, h_vis, q_sz, is_great, kind, main_role, wealth, cls, main_front_open, main_doors)

		var main_door_z := (d * 0.5 + 0.30) if main_front_open else (-d * 0.5 - 0.30)
		var main_door_dir := (turn * Vector3.BACK) if main_front_open else (turn * Vector3.FORWARD)
		doors_world.append({
			"pos": Vector3(x, main_apron_y, z) + turn * Vector3(0.0, 0.0, main_door_z),
			"dir": main_door_dir,
			"role": main_role,
		})

		if is_commercial and sign_anchor.is_empty():
			var s_face := 1.0 if main_front_open else -1.0
			var s_yaw := ry if main_front_open else (ry + PI)
			var s_turn := Basis(Vector3.UP, s_yaw)
			var s_x := minf(hw_in - 0.35, main_door_w * 0.5 + 0.72)
			var s_z_wall := d * 0.5 - LEAN * 2.35 + 0.04
			sign_anchor = {
				"pos": Vector3(x, y_main + 2.38, z) + s_turn * Vector3(s_x, 0.0, s_z_wall),
				"street_y": main_apron_y + 0.04,
				"front_center": Vector3(x, main_apron_y + 0.04, z) + s_turn * Vector3(0.0, 0.0, d * 0.5 + 0.68),
				"yaw": s_yaw,
				"door_w": main_door_w,
				"span_w": hw_in * 2.0,
				"on_back": s_face < 0.0,
			}

		# Precompute deterministic window u-positions & structural hall columns for every room so furniture never collides!
		for r_d: Dictionary in rooms:
			r_d["windows"] = _plan_room_windows(r_d)
			r_d["pillars"] = _plan_room_pillars(r_d)

		L["y"] = y_main
		L["ry"] = ry
		L["kit"] = "royal_xanadu"
		if not doors_world.is_empty():
			var d0_p: Vector3 = doors_world[0]["pos"]
			L["door_world"] = [d0_p.x, d0_p.y, d0_p.z]

		var b_plan := {
			"id": id,
			"lot": L,
			"special": "",
			"kind": kind,
			"cls": cls,
			"role": role,
			"wealth": wealth,
			"x": x,
			"y": y_main,
			"at_y": y_main - 0.40,
			"z": z,
			"zz": zz,
			"w": w,
			"d": d,
			"h": h,
			"h_vis": h_vis,
			"ry": ry,
			"size_idx": best,
			"variant": variant,
			"deep": deep,
			"arch_mode": arch_mode,
			"is_great": is_great,
			"steep_terrace": steep_terrace,
			"has_lower_street_room": has_lower_street_room,
			"y_lower_world": y_lower_world,
			"lower_cut_z": z_cut_local,
			"y_plinth_bot_rel": minf(-0.65, (y_low_corner - y_main) - 1.25),
			"y_front": y_front,
			"y_back": y_back,
			"paint": paint_custom,
			"body_paint": body_col,
			"rooms": rooms,
			"doors_world": doors_world,
			"commercial": is_commercial,
			"sign_anchor": sign_anchor,
		}
		L["rx_plan"] = b_plan
		plans.append(b_plan)
	return plans


static func _plan_all_upper_and_main_storeys(rooms: Array, w: float, d: float, h_vis: float, q_sz: Array, is_great: bool, kind: String, main_role: String, wealth: String, cls: Dictionary, main_front_open: bool, main_doors: Array) -> void:
	# 1. Build exact vertical tier envelopes matching `_build_open_house_mesh` / `_build_open_great_mesh` so 0% of enclosed height is ever missed or poked!
	var tiers: Array = []   # [y0_rel, ymax_rel, ins_x, ins_z, lean_k]
	if not is_great:
		var q_h := float(q_sz[2])
		var ext_roof_rel := (q_h - 0.35) * (h_vis / q_h) - 0.40
		tiers.append([0.0, maxf(3.05, ext_roof_rel - 0.18), 0.0, 0.0, LEAN])
	else:
		var least := minf(w, d)
		if kind == "landmark":
			var y_lm0 := maxf(3.8, h_vis * 0.36 - 0.96)
			tiers.append([0.0, y_lm0, 0.0, 0.0, 0.05])
			# Large domed landmark (e.g. Grand Bath 62x88x26): claim the 24.8m central turquoise dome drum as walkable rotunda galleries!
			var r_dm := least * 0.20
			var hw_rot := r_dm * 0.65
			var y_rot_bot := y_lm0 + FLOOR_T
			var y_rot_top := (h_vis * 0.36 + r_dm * 0.58) - 0.96
			if least >= 28.0 and hw_rot >= 3.2 and y_rot_top - y_rot_bot >= 3.0:
				tiers.append([y_rot_bot, y_rot_top, maxf(0.0, w * 0.5 - hw_rot - WALL_T), maxf(0.0, d * 0.5 - hw_rot - WALL_T), 0.0])
		elif kind == "sacred":
			var y_t0 := maxf(3.8, h_vis * 0.40 - 0.96)
			tiers.append([0.0, y_t0, 0.0, 0.0, 0.09])
			var y_t1_bot := y_t0 + FLOOR_T
			var y_t1_top := h_vis * 0.70 - 0.96
			var ins1 := least * 0.13
			if y_t1_top - y_t1_bot >= 2.95 and (minf(w, d) * 0.5 - ins1 - 0.07 * y_t1_top - WALL_T) >= 3.0:
				tiers.append([y_t1_bot, y_t1_top, ins1, ins1, 0.07])
				var y_t2_bot := y_t1_top + FLOOR_T
				var y_t2_top := h_vis * 0.84 - 0.96
				var ins2 := least * 0.27
				if y_t2_top - y_t2_bot >= 2.25 and (minf(w, d) * 0.5 - ins2 - 0.05 * y_t2_top - WALL_T) >= 2.3:
					tiers.append([y_t2_bot, y_t2_top, ins2, ins2, 0.05])
		elif kind == "civic":
			tiers.append([0.0, maxf(3.8, h_vis * 0.72 - 0.96), 0.0, 0.0, 0.05])
		elif kind == "trade":
			tiers.append([0.0, maxf(3.8, h_vis * 0.86 - 0.96), 0.0, 0.0, 0.045])
		else:
			tiers.append([0.0, maxf(3.8, h_vis * 0.80 - 0.96), 0.0, 0.0, 0.05])

	# 2. Expand tiers into discrete storeys [sy0, sy1, hw_s, hd_s]
	var storeys: Array = []
	for ti in range(tiers.size()):
		var td: Array = tiers[ti]
		var ty0 := float(td[0])
		var tymax := float(td[1])
		var t_ins_x := float(td[2])
		var t_ins_z := float(td[3])
		var t_lean := float(td[4])
		var span_h := tymax - ty0
		var target_st_h := 5.10 if is_great else (3.65 if wealth != "rich" else 3.95)
		var min_st_h := 3.10 if is_great else 2.75
		var n_st := maxi(1, int(floor((span_h + FLOOR_T) / target_st_h)))
		while n_st > 1:
			var each_h_chk := (span_h - float(n_st - 1) * FLOOR_T) / float(n_st)
			var top_y1_chk := ty0 + float(n_st) * each_h_chk + float(n_st - 1) * FLOOR_T
			var tap_x_top := t_ins_x + t_lean * (top_y1_chk + 0.40) + WALL_T
			var tap_z_top := t_ins_z + t_lean * (top_y1_chk + 0.40) + WALL_T
			if each_h_chk >= min_st_h and (w * 0.5 - tap_x_top) >= 1.35 and (d * 0.5 - tap_z_top) >= 1.55:
				break
			n_st -= 1
		var each_h := clampf((span_h - float(n_st - 1) * FLOOR_T) / float(n_st), 2.25, 8.80 if is_great else 5.80)
		for si in range(n_st):
			var sy0 := ty0 + float(si) * (each_h + FLOOR_T)
			var sy1 := minf(tymax, sy0 + each_h)
			if si == n_st - 1 and tymax - sy1 < 2.65:
				sy1 = tymax
			var tap_x := t_ins_x + t_lean * (sy1 + 0.40) + WALL_T
			var tap_z := t_ins_z + t_lean * (sy1 + 0.40) + WALL_T
			var hw_s := maxf(1.30, w * 0.5 - tap_x)
			var hd_s := maxf(1.45, d * 0.5 - tap_z)
			storeys.append([sy0, sy1, hw_s, hd_s])

	# 3. Compute central hall half-width per storey + alternating Left/Right walnut staircases connecting every storey 0 -> N-1!
	var corr_hws: Array = []
	for si in range(storeys.size()):
		var hw_s := float((storeys[si] as Array)[2])
		var hd_s := float((storeys[si] as Array)[3])
		if hw_s * 2.0 >= 17.5 and hd_s * 2.0 >= 13.5:
			corr_hws.append(clampf(hw_s * 0.32, 3.80, 8.20))
		else:
			corr_hws.append(hw_s)

	var stairs_up: Array = []
	stairs_up.resize(storeys.size())
	for si in range(storeys.size()):
		stairs_up[si] = {}
	for si in range(storeys.size() - 1):
		var cur_st: Array = storeys[si]
		var nxt_st: Array = storeys[si + 1]
		var c_corr := minf(float(corr_hws[si]), float(corr_hws[si + 1]))
		var hd_common := minf(float(cur_st[3]), float(nxt_st[3]))
		var use_right := (si % 2 == 1)
		if c_corr < 2.55 and si > 0:
			use_right = not (str((stairs_up[si - 1] as Dictionary).get("side", "left")) == "right")
		var st_w := clampf(minf(1.02, c_corr * 0.72), 0.68, 1.02)
		var st_mx := 0.08 if c_corr < 1.85 else 0.12
		var st_x0 := (c_corr - st_mx - st_w) if use_right else (-c_corr + st_mx)
		var st_x1 := (c_corr - st_mx) if use_right else (-c_corr + st_mx + st_w)
		# When either connected storey splits front/back (`hd * 2 >= 28 m`), keep stair cleanly inside the rear half (`[-hd_common .. -1.15]`)!
		var any_deep_split := (float(cur_st[3]) * 2.0 >= 28.0) or (float(nxt_st[3]) * 2.0 >= 28.0)
		var land_pad := 0.78 if hd_common < 2.45 else 1.15
		var rear_z_lim := (-1.15) if any_deep_split else (hd_common - (0.72 if hd_common < 2.45 else 1.05))
		var st_z0 := -hd_common + land_pad
		var st_z1 := minf(rear_z_lim, st_z0 + 3.45)
		if st_z1 - st_z0 >= 1.35 and st_x1 - st_x0 >= 0.68:
			stairs_up[si] = {
				"x0": st_x0, "x1": st_x1,
				"z0": st_z0, "z1": st_z1,
				"side": "right" if use_right else "left",
			}

	# 4. Emit connected rooms for every storey (3-wing subdivision for monumental/mansion footprints, human-scaled split for medium houses!)
	for si in range(storeys.size()):
		var st_rec: Array = storeys[si]
		var sy0 := float(st_rec[0])
		var sy1 := float(st_rec[1])
		var hw_s := float(st_rec[2])
		var hd_s := float(st_rec[3])
		var rh_s := sy1 - sy0
		var st_up: Dictionary = stairs_up[si]
		var st_well: Dictionary = stairs_up[si - 1] if si > 0 else {}
		var pfx := "ground" if si == 0 else ("upper_%d" % si)
		var s_doors: Array = []
		if si == 0:
			for md_v: Variant in main_doors:
				var md: Dictionary = (md_v as Dictionary).duplicate()
				md["h"] = minf(float(md.get("h", 2.55)), rh_s - 0.28)
				s_doors.append(md)
		var s_role := main_role if si == 0 else (main_role if (is_great and main_role in ["sacred", "bath", "civic", "military", "workshop"]) else "residential")
		var cx_h := float(corr_hws[si])

		if hw_s * 2.0 >= 17.5 and hd_s * 2.0 >= 13.5 and (hw_s - cx_h) >= 3.2:
			# 3-Wing Monumental / Mansion Layout: Central Hall(s) + West Wing + East Wing!
			var deep_split := hd_s * 2.0 >= 28.0
			var door_h_in := minf(2.65 if is_great else 2.28, rh_s - 0.28)
			var door_w_in := 2.20 if is_great else 1.32
			if deep_split:
				var dz_back := -hd_s * 0.48
				var dz_front := hd_s * 0.52
				var front_ext_d: Array = []
				var back_ext_d: Array = []
				for d_e: Dictionary in s_doors:
					if str(d_e.get("wall", "front")) == "front":
						front_ext_d.append(d_e)
					else:
						back_ext_d.append(d_e)
				var mid_door_f := {"wall": "back", "x": 0.0, "w": minf(2.8, cx_h * 0.9), "h": door_h_in, "internal": true}
				var mid_door_b := {"wall": "front", "x": 0.0, "w": minf(2.8, cx_h * 0.9), "h": door_h_in, "internal": true}
				rooms.append({
					"id": pfx + "_nave_front", "role": s_role, "sub_kind": "salon" if (s_role == "residential" and wealth == "rich") else "main",
					"cls": cls, "wealth": wealth, "box": [-cx_h, sy0, 0.10, cx_h, sy1, hd_s],
					"doors": front_ext_d + [
						mid_door_f,
						{"wall": "left", "x": dz_front, "w": door_w_in, "h": door_h_in, "internal": true},
						{"wall": "right", "x": dz_front, "w": door_w_in, "h": door_h_in, "internal": true},
					],
					"windowed": true, "stair": {}, "stair_well": {},
					"ext_walls": {"front": true, "back": false, "left": false, "right": false},
				})
				rooms.append({
					"id": pfx + "_nave_back", "role": s_role, "sub_kind": "salon" if (s_role == "residential" and wealth == "rich") else "main",
					"cls": cls, "wealth": wealth, "box": [-cx_h, sy0, -hd_s, cx_h, sy1, -0.10],
					"doors": back_ext_d + [
						mid_door_b,
						{"wall": "left", "x": dz_back, "w": door_w_in, "h": door_h_in, "internal": true},
						{"wall": "right", "x": dz_back, "w": door_w_in, "h": door_h_in, "internal": true},
					],
					"windowed": true, "stair": st_up, "stair_well": st_well,
					"ext_walls": {"front": false, "back": true, "left": false, "right": false},
				})
				var wing_role_f := s_role
				var wing_role_b := ("residential" if (si > 0 and s_role in ["shop", "tavern"]) else ("storage" if (si == 0 and main_role == "shop") else s_role))
				var wing_sub_b := "bedroom" if (wing_role_b == "residential" and si > 0) else ("kitchen" if wing_role_b == "residential" else "main")
				var wing_sub_f := "bedroom" if (wing_role_f == "residential" and si > 0) else "living"
				rooms.append({
					"id": pfx + "_west_front", "role": wing_role_f, "sub_kind": wing_sub_f, "cls": cls, "wealth": wealth,
					"box": [-hw_s, sy0, 0.10, -cx_h - 0.20, sy1, hd_s],
					"doors": [{"wall": "right", "x": dz_front, "w": door_w_in, "h": door_h_in, "internal": true}],
					"windowed": true, "stair": {}, "stair_well": {},
					"ext_walls": {"front": true, "back": false, "left": true, "right": false},
				})
				rooms.append({
					"id": pfx + "_west_back", "role": wing_role_b, "sub_kind": wing_sub_b, "cls": cls, "wealth": wealth,
					"box": [-hw_s, sy0, -hd_s, -cx_h - 0.20, sy1, -0.10],
					"doors": [{"wall": "right", "x": dz_back, "w": door_w_in, "h": door_h_in, "internal": true}],
					"windowed": true, "stair": {}, "stair_well": {},
					"ext_walls": {"front": false, "back": true, "left": true, "right": false},
				})
				rooms.append({
					"id": pfx + "_east_front", "role": wing_role_f, "sub_kind": wing_sub_f, "cls": cls, "wealth": wealth,
					"box": [cx_h + 0.20, sy0, 0.10, hw_s, sy1, hd_s],
					"doors": [{"wall": "left", "x": dz_front, "w": door_w_in, "h": door_h_in, "internal": true}],
					"windowed": true, "stair": {}, "stair_well": {},
					"ext_walls": {"front": true, "back": false, "left": false, "right": true},
				})
				rooms.append({
					"id": pfx + "_east_back", "role": wing_role_b, "sub_kind": wing_sub_b, "cls": cls, "wealth": wealth,
					"box": [cx_h + 0.20, sy0, -hd_s, hw_s, sy1, -0.10],
					"doors": [{"wall": "left", "x": dz_back, "w": door_w_in, "h": door_h_in, "internal": true}],
					"windowed": true, "stair": {}, "stair_well": {},
					"ext_walls": {"front": false, "back": true, "left": false, "right": true},
				})
			else:
				# Keep side-wing doorway Z clear of back staircases (`st_z1` reaches up to `-hd_s + 4.60`)!
				var min_clear_z := -hd_s + 2.0
				for sd_c: Dictionary in [st_up, st_well]:
					if not sd_c.is_empty():
						min_clear_z = maxf(min_clear_z, float(sd_c["z1"]) + 1.15)
				var dz_side := clampf(maxf(0.25 * hd_s, min_clear_z), -hd_s + 1.4, hd_s - 1.4)
				var w_role_l := ("residential" if (si > 0 and s_role in ["shop", "tavern"]) else s_role)
				var w_sub_l := "bedroom" if (w_role_l == "residential" and si > 0) else ("kitchen" if (w_role_l == "residential" and si == 0) else "main")
				var w_sub_r := "bedroom" if (w_role_l == "residential") else "main"
				rooms.append({
					"id": pfx + "_hall", "role": s_role, "sub_kind": "salon" if (s_role == "residential" and wealth == "rich" and si == 0) else "main",
					"cls": cls, "wealth": wealth, "box": [-cx_h, sy0, -hd_s, cx_h, sy1, hd_s],
					"doors": s_doors + [
						{"wall": "left", "x": dz_side, "w": door_w_in, "h": door_h_in, "internal": true},
						{"wall": "right", "x": dz_side, "w": door_w_in, "h": door_h_in, "internal": true},
					],
					"windowed": true, "stair": st_up, "stair_well": st_well,
					"ext_walls": {"front": true, "back": true, "left": false, "right": false},
				})
				rooms.append({
					"id": pfx + "_west", "role": w_role_l, "sub_kind": w_sub_l, "cls": cls, "wealth": wealth,
					"box": [-hw_s, sy0, -hd_s, -cx_h - 0.20, sy1, hd_s],
					"doors": [{"wall": "right", "x": dz_side, "w": door_w_in, "h": door_h_in, "internal": true}],
					"windowed": true, "stair": {}, "stair_well": {},
					"ext_walls": {"front": true, "back": true, "left": true, "right": false},
				})
				rooms.append({
					"id": pfx + "_east", "role": w_role_l, "sub_kind": w_sub_r, "cls": cls, "wealth": wealth,
					"box": [cx_h + 0.20, sy0, -hd_s, hw_s, sy1, hd_s],
					"doors": [{"wall": "left", "x": dz_side, "w": door_w_in, "h": door_h_in, "internal": true}],
					"windowed": true, "stair": {}, "stair_well": {},
					"ext_walls": {"front": true, "back": true, "left": false, "right": true},
				})
			continue

		# Medium/Compact Footprint Storey (Ground or Upper): split front/back when deep enough and stairs stay clear in rear room!
		var rear_need := 3.4
		for sd_r: Dictionary in [st_up, st_well]:
			if not sd_r.is_empty():
				rear_need = maxf(rear_need, (float(sd_r["z1"]) - (-hd_s)) + 1.45)
		var can_split_fb := (not is_great) and (hd_s * 2.0 >= rear_need + 4.4) and (
			(si == 0 and s_role == "residential" and wealth in ["poor", "mid"] and (hw_s * 2.0 > 7.8 or hd_s * 2.0 > 8.6))
			or (si == 0 and s_role == "shop" and hd_s * 2.0 > 10.5 and main_front_open)
			or (si > 0 and hd_s * 2.0 >= 12.2)
		)
		if can_split_fb and (si > 0 or main_front_open):
			var split_z := clampf(hd_s - (6.2 if s_role == "shop" else 5.4), -hd_s + rear_need, hd_s - 3.6)
			# Pick partition doorway X clear of both Left (`-hw_s..+1.3`) and Right (`+hw_s-1.3..+hw_s`) stairs!
			var side_door_x := 0.0
			if st_up.is_empty() and st_well.is_empty():
				side_door_x = clampf(hw_s - 1.15, 0.0, maxf(0.0, hw_s - 0.90))
			var p_dw := 1.22
			var p_dh := minf(2.24, rh_s - 0.28)
			var front_sub := "shop" if (si == 0 and s_role == "shop") else ("bedroom" if si > 0 else "living")
			var back_sub := "bedroom" if (si > 0 or storeys.size() == 1) else ("kitchen" if wealth == "mid" else "living")
			rooms.append({
				"id": pfx + "_front", "role": s_role, "sub_kind": front_sub, "cls": cls, "wealth": wealth,
				"box": [-hw_s, sy0, split_z + 0.09, hw_s, sy1, hd_s],
				"doors": s_doors + [{"wall": "back", "x": side_door_x, "w": p_dw, "h": p_dh, "internal": true}],
				"windowed": true, "stair": {}, "stair_well": {},
				"ext_walls": {"front": true, "back": false, "left": true, "right": true},
			})
			rooms.append({
				"id": pfx + "_back", "role": "residential", "sub_kind": back_sub, "cls": cls, "wealth": wealth,
				"box": [-hw_s, sy0, -hd_s, hw_s, sy1, split_z - 0.09],
				"doors": [{"wall": "front", "x": side_door_x, "w": p_dw, "h": p_dh, "internal": true}],
				"windowed": true, "stair": st_up, "stair_well": st_well,
				"ext_walls": {"front": false, "back": true, "left": true, "right": true},
			})
		else:
			var single_sub := "bedroom" if (si > 0 and s_role == "residential") else ("salon" if (s_role == "residential" and wealth == "rich" and storeys.size() > 1) else "main")
			rooms.append({
				"id": pfx,
				"role": s_role,
				"sub_kind": single_sub,
				"cls": cls,
				"wealth": wealth,
				"box": [-hw_s, sy0, -hd_s, hw_s, sy1, hd_s],
				"doors": s_doors,
				"windowed": true,
				"stair": st_up,
				"stair_well": st_well,
				"ext_walls": {"front": true, "back": true, "left": true, "right": true},
			})


static func _build_way_grid(ways: Array) -> Dictionary:
	var grid := {}
	const CELL := 64.0
	for w_v: Variant in ways:
		var wd: Dictionary = w_v
		var pts: Array = wd.get("pts", [])
		if pts.size() < 2:
			continue
		var min_x := INF
		var min_z := INF
		var max_x := -INF
		var max_z := -INF
		for pt: Array in pts:
			var px := float(pt[0])
			var pz := float(pt[1])
			min_x = minf(min_x, px)
			max_x = maxf(max_x, px)
			min_z = minf(min_z, pz)
			max_z = maxf(max_z, pz)
		var gx0 := floori((min_x - 28.0) / CELL)
		var gx1 := floori((max_x + 28.0) / CELL)
		var gz0 := floori((min_z - 28.0) / CELL)
		var gz1 := floori((max_z + 28.0) / CELL)
		for gx in range(gx0, gx1 + 1):
			for gz in range(gz0, gz1 + 1):
				(grid.get_or_add(Vector2i(gx, gz), []) as Array).append(wd)
	return grid


static func _ways_near(way_grid: Dictionary, x: float, z: float) -> Array:
	return way_grid.get(Vector2i(floori(x / 64.0), floori(z / 64.0)), [])


static func _normalize_lot_cls(L: Dictionary, raw: Dictionary) -> Dictionary:
	var cls := raw.duplicate()
	var id_s := str(L.get("id", ""))
	var cat := str(cls.get("category", "residential"))
	var spec := str(cls.get("specialty", ""))
	var raw_w := str(L.get("wealth", ""))
	var bkey := str(L.get("key", "")).get_slice("~", 0)
	var u_indep := _unit(id_s, "rx_spec_indep")
	var wid := str((cls.get("ward", {}) as Dictionary).get("id", ""))
	if raw_w == "" or raw_w == "none":
		raw_w = "poor" if ("poor" in bkey or spec.begins_with("poor_")) else ("rich" if ("rich" in bkey or "court" in bkey or "governor" in bkey or spec.begins_with("rich_")) else "mid")
	elif raw_w == "middle":
		raw_w = "mid"
	cls["wealth"] = raw_w

	var role := "residential"
	if cat in ["shophouse", "bazaar", "shop"]:
		role = "shop"
		# Re-pick with independent hash so all 14 shop specialties (including goldsmith_changer & bookseller_scribe) appear uniformly!
		spec = XaModularInteriors._pick_shop_specialty(bkey, wid, u_indep)
		cls["specialty"] = spec
	elif cat == "workshop":
		role = "workshop"
		spec = XaModularInteriors._pick_workshop_craft(bkey, wid, u_indep)
		cls["specialty"] = spec
		cls["craft"] = spec
	elif cat == "tavern":
		role = "tavern"
		var arch_map := {
			"grand_teahouse": "grand_samovar_teahouse",
			"caravan_taproom_inn": "caravanserai_inn",
			"patrician_wine_hall": "merchant_wine_hall",
		}
		var mapped_arch := str(arch_map.get(spec, spec))
		var min_lot_s := minf(float(L.get("w", 8.0)), float(L.get("d", 8.0)))
		if min_lot_s >= 9.4 and mapped_arch in ["neighbourhood_tavern", "merchant_wine_hall"] and u_indep < 0.38:
			mapped_arch = "caravanserai_inn"
		cls["archetype"] = mapped_arch
	elif cat == "civic":
		role = "bath" if spec == "bathhouse" else "civic"
	elif cat == "sacred":
		role = "sacred"
	elif cat == "military":
		role = "military"
	else:
		role = "residential"
		cls["persona"] = spec
	cls["role"] = role
	return cls


static func _plan_room_windows(R: Dictionary) -> Dictionary:
	var out := {"front": [], "back": [], "left": [], "right": []}
	if bool(R.get("is_lower", false)):
		return out
	var bx: Array = R["box"]
	var x0 := float(bx[0])
	var y0 := float(bx[1])
	var z0 := float(bx[2])
	var x1 := float(bx[3])
	var y1 := float(bx[4])
	var z1 := float(bx[5])
	var rh := y1 - y0
	if rh < 2.85:
		return out
	var doors: Array = R.get("doors", [])
	var st_up: Dictionary = R.get("stair", {})
	var st_well: Dictionary = R.get("stair_well", {})
	var has_ext_back := false
	var has_ext_front := false
	for dv: Variant in doors:
		var d_chk: Dictionary = dv
		if not bool(d_chk.get("internal", false)):
			if str(d_chk.get("wall", "")) == "back":
				has_ext_back = true
			elif str(d_chk.get("wall", "")) == "front":
				has_ext_front = true
	var focal_w := "front" if (has_ext_back and not has_ext_front) else "back"

	var ext_w: Dictionary = R.get("ext_walls", {})
	var specs := [
		["front", x0, x1],
		["back", x0, x1],
		["left", z0, z1],
		["right", z0, z1],
	]
	for ws: Array in specs:
		var wname := str(ws[0])
		var u_min := float(ws[1])
		var u_max := float(ws[2])
		if not ext_w.is_empty() and not bool(ext_w.get(wname, true)):
			continue
		var wdoors: Array = []
		for d_v: Variant in doors:
			var dd: Dictionary = d_v
			if str(dd.get("wall", "")) == wname:
				wdoors.append(dd)
		wdoors.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["x"]) < float(b["x"]))
		var spans: Array = []
		var cur := u_min
		for dd: Dictionary in wdoors:
			var du0 := clampf(float(dd["x"]) - float(dd["w"]) * 0.5, u_min, u_max)
			var du1 := clampf(float(dd["x"]) + float(dd["w"]) * 0.5, u_min, u_max)
			if du0 > cur + 0.04:
				spans.append([cur, du0])
			cur = maxf(cur, du1)
		if u_max > cur + 0.04:
			spans.append([cur, u_max])

		var wlist: Array = []
		for sp_u: Array in spans:
			var sa := float(sp_u[0])
			var sb := float(sp_u[1])
			if sb - sa < 2.6:
				continue
			var n_wins := clampi(int((sb - sa) / 3.6), 1, 2)
			for wi in range(n_wins):
				var w_u := lerpf(sa + 0.95, sb - 0.95, (float(wi) + 0.5) / float(n_wins)) if n_wins > 1 else (sa + sb) * 0.5
				# Keep center of focal wall clear for hearths, canopy beds, forges, bread ovens, samovars & tapestries!
				if wname == focal_w and absf(w_u - (u_min + u_max) * 0.5) < 2.15:
					continue
				# Keep left/right wall clear along staircase / stairwell run!
				if wname in ["left", "right"]:
					var hit_stair := false
					for sd: Dictionary in [st_up, st_well]:
						if not sd.is_empty():
							var sd_side := str(sd.get("side", "left"))
							if sd_side == wname and w_u > float(sd["z0"]) - 0.85 and w_u < float(sd["z1"]) + 0.55:
								hit_stair = true
					if hit_stair:
						continue
				wlist.append(w_u)
		out[wname] = wlist
	return out


static func _plan_room_pillars(R: Dictionary) -> Array:
	var role := str(R.get("role", "residential"))
	if not (role in ["shop", "workshop", "tavern", "civic", "sacred"]):
		return []
	if not (R.get("stair_well", {}) as Dictionary).is_empty():
		return []
	var bx: Array = R["box"]
	var x0 := float(bx[0])
	var z0 := float(bx[2])
	var x1 := float(bx[3])
	var z1 := float(bx[5])
	var rw := x1 - x0
	var rd := z1 - z0
	if rw < 10.2 or rd < 8.4:
		return []
	var st_up: Dictionary = R.get("stair", {})
	var px_off := clampf(rw * 0.25, 2.35, 3.85)
	var z_fracs := [0.34, 0.68] if rd >= 11.4 else [0.50]
	var pts: Array = []
	for zf: float in z_fracs:
		var pz := lerpf(z0, z1, zf)
		for sgn: float in [-1.0, 1.0]:
			var px := (x0 + x1) * 0.5 + sgn * px_off
			if not st_up.is_empty():
				if px > float(st_up["x0"]) - 0.65 and px < float(st_up["x1"]) + 0.65 and pz > float(st_up["z0"]) - 0.65 and pz < float(st_up["z1"]) + 0.75:
					continue
			pts.append(Vector2(px, pz))
	return pts


static func _best_size_idx(w: float, d: float, h: float) -> int:
	var best := 0
	var err := 1e9
	for i in SIZES.size():
		var s: Array = SIZES[i]
		var e := absf(log(w / float(s[0]))) + absf(log(d / float(s[1]))) + absf(log(h / float(s[2])))
		if e < err:
			err = e
			best = i
	return best


static func _falls_on_terrain(at: Vector3, turn: Basis, w: float, d: float, h_fn: Callable) -> Vector2:
	var worst := 0.0
	var side := 2
	var least := INF
	for s in 4:
		var sum := 0.0
		for j in 5:
			var u := (j - 2.0) * 0.25
			var off := Vector3(u * w, 0.0, (0.5 * d + 0.35) * (-1.0 if s == 0 else 1.0)) if (s % 2 == 0) else Vector3((0.5 * w + 0.35) * (1.0 if s == 1 else -1.0), 0.0, u * d)
			var p := at + turn * off
			var g := float(h_fn.call(p.x, p.z))
			sum += g / 5.0
			worst = maxf(worst, at.y - g)
		if sum < least:
			least = sum
			side = s
	return v2(worst, float(side))


static func _nearest_street_facing_yaw(x: float, z: float, ry0: float, w: float, d: float, ways: Array) -> float:
	if ways.is_empty():
		return INF
	var p := v2(x, z)
	var best_d := 22.0
	var best_seg := Vector2.ZERO
	var found := false
	for w_v: Variant in ways:
		var wd: Dictionary = w_v
		var pts: Array = wd.get("pts", [])
		for i in range(1, pts.size()):
			var a := v2(float(pts[i - 1][0]), float(pts[i - 1][1]))
			var b := v2(float(pts[i][0]), float(pts[i][1]))
			if absf(a.x - x) > 85.0 and absf(b.x - x) > 85.0:
				continue
			if absf(a.y - z) > 85.0 and absf(b.y - z) > 85.0:
				continue
			var cp := Geometry2D.get_closest_point_to_segment(p, a, b)
			var dist := cp.distance_to(p)
			if dist < best_d and dist > 1.5:
				best_d = dist
				best_seg = (cp - p).normalized()
				found = true
	if not found:
		return INF
	# Snap between ry0 and ry0 + PI (preserving lot W x D rectangle footprint!) so +z faces the street
	var fwd0 := v2(sin(ry0), cos(ry0))
	return ry0 if fwd0.dot(best_seg) >= 0.0 else (ry0 + PI)


# ------------------------------------------------------------------------------------------------- 2. Tier-0 Superficial Exterior MultiMeshes (< 0.8s!)
## Builds all Royal Xanadu exterior MultiMeshes (`cd_town.gdshader`), rooftop kiosks, prayer flags,
## hearth smoke plumes, city walls, quays, bridges, shrines, and moored boats!
static func build_superficial(parent: Node3D, plans: Array, boat_lots: Array, h_fn: Callable) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var ext_root := Node3D.new()
	ext_root.name = "RoyalXanaduExteriors"
	parent.add_child(ext_root)

	var put := {}       # mesh_key -> [[Transform3D, Color], ...]
	var roofs: Array = []
	var house_n := 0
	var great_n := 0
	var special_kit := Cd.new()
	var special_body := StaticBody3D.new()
	special_body.name = "RxSpecialColliders"

	_mesh_mutex.lock()
	if not _ext_meshes.has("kiosk"):
		_ext_meshes["kiosk"] = Town._kiosk()
	if not _ext_meshes.has("flags"):
		_ext_meshes["flags"] = Town._flags()
	for bk in 3:
		var b_nm := "rx_below_%d" % bk
		if not _ext_meshes.has(b_nm):
			_ext_meshes[b_nm] = _build_open_below_mesh(bk)
	_mesh_mutex.unlock()

	var rng := RandomNumberGenerator.new()
	rng.seed = 4040

	for p_v: Variant in plans:
		var P: Dictionary = p_v
		var sp := str(P.get("special", ""))
		if sp != "":
			_build_special_lot(special_kit, P, h_fn)
			continue

		var x := float(P["x"])
		var z := float(P["z"])
		var at_y := float(P["at_y"])
		var w := float(P["w"])
		var d := float(P["d"])
		var h_vis := float(P["h_vis"])
		var ry := float(P["ry"])
		var turn := Basis(Vector3.UP, ry)
		var at := Vector3(x, at_y, z)
		var paint: Color = P["paint"]

		if bool(P["is_great"]):
			var g_kind := str(P["kind"])
			var g_front := 1 if not bool(P["steep_terrace"]) else 0
			var g_nm := "rx_great_%s_%d_%d_%d_%d" % [g_kind, int(round(w)), int(round(d)), int(round(h_vis)), g_front]
			_mesh_mutex.lock()
			if not _ext_meshes.has(g_nm):
				var g_rng := RandomNumberGenerator.new()
				g_rng.seed = _hash_u32(g_nm)
				_ext_meshes[g_nm] = _build_open_great_mesh(g_kind, w, d, h_vis, g_front == 1, g_rng)
			_mesh_mutex.unlock()
			_lay_instance(put, g_nm, Transform3D(turn, at), Color(0.0, 0.0, 0.0, _unit(str(P["id"]), "gseed")))
			great_n += 1
			continue

		var sz_i := int(P["size_idx"])
		var var_i := int(P["variant"])
		var deep := int(P["deep"])
		var front_open := not bool(P["steep_terrace"])
		var shop_mode := bool(P["commercial"]) and front_open
		var back_open := bool(P["steep_terrace"])
		var back_shop := bool(P["commercial"]) and back_open and not bool(P["has_lower_street_room"])
		var has_below := bool(P["has_lower_street_room"])
		var q_sz: Array = SIZES[sz_i]
		var sc_y := h_vis / float(q_sz[2])
		var dh_q := clampi(roundi((3.20 / maxf(0.35, sc_y)) * 2.0), 5, 14)
		var m_nm := "rx_h_%d_%d_%d_%d_%d_%d_%d_%d" % [sz_i, var_i, deep, 1 if front_open else 0, 1 if shop_mode else 0, 2 if back_shop else (1 if back_open else 0), 1 if has_below else 0, dh_q]

		_mesh_mutex.lock()
		if not _ext_meshes.has(m_nm):
			_ext_meshes[m_nm] = _build_open_house_mesh(sz_i, var_i, deep, front_open, shop_mode, back_open, back_shop, has_below, float(dh_q) * 0.5)
		_mesh_mutex.unlock()

		var sc_basis := Basis.from_scale(Vector3(w / float(q_sz[0]), sc_y, d / float(q_sz[1])))
		_lay_instance(put, m_nm, Transform3D(turn * sc_basis, at), paint)
		house_n += 1

		# Lower-street open vaulted portal / bazaar shopfront on steep hillside lots!
		if bool(P["has_lower_street_room"]):
			var down := float(P["y"]) - float(P["y_lower_world"])
			var b_kind := 1 if bool(P["commercial"]) else (0 if w >= 12.0 else 2)
			var b_pos := Vector3(x, float(P["y_lower_world"]) - 0.18, z) + turn * Vector3(0.0, 0.0, d * 0.5 + LEAN * maxf(0.0, down))
			_lay_instance(put, "rx_below_%d" % b_kind, Transform3D(turn * Basis(Vector3.RIGHT, -atan(LEAN)), b_pos), paint)

		roofs.append([Vector3(x, at_y + h_vis, z), ry, w, d])
		if str(P["wealth"]) == "rich" and _unit(str(P["id"]), "kiosk") < 0.34 and w > 9.0 and d > 9.0:
			var ks := lerpf(1.15, 1.72, _unit(str(P["id"]), "ksc"))
			var sx_k := 1.0 if _unit(str(P["id"]), "ksx") < 0.5 else -1.0
			var sz_k := 1.0 if _unit(str(P["id"]), "ksz") < 0.5 else -1.0
			var ko := turn * Vector3((w * 0.5 - 2.1 - ks) * sx_k * 0.85, h_vis + 0.16, (d * 0.5 - 2.1 - ks) * sz_k * 0.85)
			var kc_i := int([TURQ, COBALT, MALA, TURQ, ORPI, WHITE][_hash_u32(str(P["id"]) + "|kc") % 6])
			var k_paint := Color(float(kc_i + 32 * MADDER), float(WHITE + 32 * CINNA), float([CINNA, TURQ, MALA][_hash_u32(str(P["id"]) + "|kc2") % 3]), _unit(str(P["id"]), "ksd"))
			_lay_instance(put, "kiosk", Transform3D(turn * Basis.from_scale(Vector3.ONE * ks), at + ko), k_paint)

	# String prayer flags between neighboring roofs across lanes
	var strung := 0
	for i in range(roofs.size()):
		if strung >= 260 or rng.randf() > 0.42:
			continue
		var ra: Vector3 = roofs[i][0]
		for j in range(i + 1, mini(i + 64, roofs.size())):
			var rb: Vector3 = roofs[j][0]
			var span := v2(ra.x - rb.x, ra.z - rb.z).length()
			if span > 18.5 and span < 40.0 and absf(ra.y - rb.y) < 7.0:
				var u_dir := (rb - ra).normalized()
				var side_dir := u_dir.cross(Vector3.UP).normalized()
				_lay_instance(put, "flags", Transform3D(Basis(u_dir * (span / 20.0), Vector3.UP, side_dir), ra + Vector3(0.0, 1.45, 0.0)), Color(0.0, 0.0, 0.0, rng.randf()))
				strung += 1
				break

	var mm_nodes := _draw_town_multimeshes(ext_root, put)
	_draw_smoke(ext_root, roofs)

	# Moored Royal Xanadu Boats (`Craft.barge` procedural fleet — zero 950 MB GLB load!)
	var boats_placed := _build_procedural_boats(special_kit, boat_lots)

	var mats := get_cd_mats()
	var needed_keys: Array = special_kit.bufs.keys()
	for part_k: Variant in special_kit.parts.values():
		for bk_s: String in ((part_k as Cd).bufs.keys()):
			if not needed_keys.has(bk_s):
				needed_keys.append(bk_s)
	if not needed_keys.is_empty():
		mats.call("load_all", needed_keys)
		var sp_holder := Node3D.new()
		sp_holder.name = "RxCivicWorksAndFleet"
		ext_root.add_child(sp_holder)
		ext_root.add_child(special_body)
		special_kit.build(sp_holder, mats, special_body, 1)

	return {
		"houses": house_n,
		"great_buildings": great_n,
		"multimeshes": mm_nodes,
		"flags": strung,
		"boats_placed": boats_placed,
		"superficial_ms": Time.get_ticks_msec() - t0,
	}


static func _lay_instance(put: Dictionary, nm: String, xf: Transform3D, c: Color) -> void:
	if not put.has(nm):
		put[nm] = []
	(put[nm] as Array).append([xf, c])


static func _draw_town_multimeshes(ext_root: Node3D, put: Dictionary) -> int:
	var mats := get_cd_mats()
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("alb", mats.call("tex", "plaster.limewash.red", "albedo"))
	m.set_shader_parameter("nrm", mats.call("tex", "plaster.limewash.red", "normal"))
	m.set_shader_parameter("stone", mats.call("tex", "rock.basalt.polygonal", "albedo"))
	var a: Color = mats.call("avg", "plaster.limewash.red")
	m.set_shader_parameter("mean_l", maxf(0.05, a.r * 0.2126 + a.g * 0.7152 + a.b * 0.0722))

	var count := 0
	for nm: String in put.keys():
		var mesh_ref: ArrayMesh = _ext_meshes.get(nm)
		if mesh_ref == null:
			continue
		var by := {}
		for q: Array in (put[nm] as Array):
			var p := (q[0] as Transform3D).origin
			var cell := Vector2i(floori(p.x / TILE), floori(p.z / TILE))
			if not by.has(cell):
				by[cell] = []
			(by[cell] as Array).append(q)
		for cell: Vector2i in by.keys():
			var all: Array = by[cell]
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_custom_data = true
			mm.mesh = mesh_ref
			mm.instance_count = all.size()
			for i in range(all.size()):
				mm.set_instance_transform(i, all[i][0])
				mm.set_instance_custom_data(i, all[i][1])
			var mi := MultiMeshInstance3D.new()
			mi.name = "RxTown_%s_%d_%d" % [nm, cell.x, cell.y]
			mi.multimesh = mm
			mi.material_override = m
			mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if nm == "flags" else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			mi.set_meta("krator_indoor_part", "shell")
			ext_root.add_child(mi)
			count += 1
	return count


static func _draw_smoke(ext_root: Node3D, roofs: Array) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9411
	var at: Array = []
	for r: Array in roofs:
		var p: Vector3 = r[0]
		if rng.randf() < 0.048 and at.size() < 64:
			var rw: float = r[2]
			var rd: float = r[3]
			var off := Basis(Vector3.UP, float(r[1])) * Vector3(rng.randf_range(-0.28, 0.28) * rw, 0.15, rng.randf_range(-0.28, 0.28) * rd)
			at.append([p + off, rng.randf_range(0.75, 1.45), rng.randf()])
	if at.is_empty():
		return
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var U := PackedVector2Array()
	var I := PackedInt32Array()
	const H := 17.0
	const SEG := 8
	for pl in 3:
		var ang := PI * float(pl) / 3.0
		var ca := cos(ang)
		var sa := sin(ang)
		var nrm := Vector3(-sa, 0.0, ca)
		var base := V.size()
		for j in SEG + 1:
			var t := float(j) / float(SEG)
			var hw := lerpf(0.38, 3.2, pow(t, 0.78))
			var dx := 4.4 * t * t + 0.55 * sin(t * PI * 1.6)
			var dz := -2.2 * t * t
			var y := H * t
			for s: float in [-1.0, 1.0]:
				V.append(Vector3(dx + s * hw * ca, y, dz + s * hw * sa))
				N.append(nrm)
				U.append(Vector2(s * 0.5, t))
		for j in SEG:
			var a := base + j * 2
			I.append_array(PackedInt32Array([a, a + 1, a + 3, a, a + 3, a + 2]))
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TEX_UV] = U
	arr[Mesh.ARRAY_INDEX] = I
	var me := ArrayMesh.new()
	me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = me
	mm.instance_count = at.size()
	for i in range(at.size()):
		var q: Array = at[i]
		var sc: float = q[1]
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * sc), q[0]))
		mm.set_instance_custom_data(i, Color(0.0, 0.0, 0.0, float(q[2])))
	var mat := ShaderMaterial.new()
	mat.shader = PLUME
	var mi := MultiMeshInstance3D.new()
	mi.name = "RxTownSmoke"
	mi.multimesh = mm
	mi.material_override = mat
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 1600.0
	ext_root.add_child(mi)


# ------------------------------------------------------------------------------------------------- 3. Open-Portal Exterior Prototype Builders
static func _build_open_house_mesh(sz_i: int, v: int, deep: int, front_open: bool, shop_front: bool, back_open: bool, back_shop: bool, has_below := false, p_door_h := 3.0) -> ArrayMesh:
	var q: Array = SIZES[sz_i]
	var w: float = float(q[0])
	var d: float = float(q[1])
	var h: float = float(q[2])
	var p := Cd.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 31 * sz_i + v
	var rect := Cd.rect2(-w * 0.5, -d * 0.5, w * 0.5, d * 0.5)
	_open_box(p, rng, rect, 0.0, h, LEAN, true, front_open, shop_front, back_open, back_shop, p_door_h)
	if has_below and deep > 0:
		_foot_with_below_cut(p, rect, LEAN, v, deep, w)
	else:
		Town._foot(p, rng, rect, LEAN, v, deep)

	var t := Cd.inset(rect, LEAN * h)
	var room := Rect2()
	if w > 11.0 and h > 7.0:
		var a := t[(v % 2) * 2]
		var c := a + (Vector2.ZERO - a) * 0.12
		var e := v2(-signf(a.x) * w * rng.randf_range(0.30, 0.44), -signf(a.y) * d * rng.randf_range(0.34, 0.60))
		room = Rect2(c, e).abs()
		# Open-sided 4-post rooftop timber belvedere shade pergola (zero sealed unenterable rooftop boxes!)
		var py0 := h - 0.36
		var py1 := h + rng.randf_range(2.25, 2.85)
		for px_c: float in [room.position.x + 0.18, room.end.x - 0.18]:
			for pz_c: float in [room.position.y + 0.18, room.end.y - 0.18]:
				p.bx(_r(WOOD), px_c - 0.11, py0, pz_c - 0.11, px_c + 0.11, py1, pz_c + 0.11, 0.0, "")
		p.bx(_r(BAND), room.position.x - 0.10, py1 - 0.24, room.position.y - 0.10, room.end.x + 0.10, py1 - 0.04, room.end.y + 0.10, 0.0, "")
		p.bx(_r(EAVE), room.position.x - 0.22, py1 - 0.04, room.position.y - 0.22, room.end.x + 0.22, py1 + 0.14, room.end.y + 0.22, 0.0, "")

	var top := h - 0.33
	for j in 9:
		var c := v2(rng.randf_range(-0.40, 0.40) * w, rng.randf_range(-0.40, 0.40) * d)
		var s := v2(rng.randf_range(0.7, 1.5), rng.randf_range(0.5, 1.1))
		if room.grow(1.6).has_point(c) or absf(c.x) + s.x > w * 0.5 - LEAN * h - 0.3 or absf(c.y) + s.y > d * 0.5 - LEAN * h - 0.3:
			continue
		p.push(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.2, 0.2)), Vector3(c.x, top + 0.03 + 0.004 * j, c.y)))
		p.flat(_r(DRY, [CINNA, ORPI, ORANGE, COCH, MADDER, LEAF, VIOLET, OCHRE][rng.randi() % 8]), Cd.rect2(-s.x, -s.y, s.x, s.y), 0.0)
		p.pop()
	if w > 7.0:
		var z0 := rng.randf_range(-0.30, 0.30) * d
		var x0 := -w * 0.5 + LEAN * h + 0.9
		var x1 := w * 0.5 - LEAN * h - 0.9
		p.tube(_r(WOOD), PackedVector3Array([Vector3(x0, top, z0), Vector3(x0, top + 2.3, z0)]), 0.05, 4)
		p.tube(_r(WOOD), PackedVector3Array([Vector3(x1, top, z0), Vector3(x1, top + 2.3, z0)]), 0.05, 4)
		var x := x0 + 0.3
		while x < x1 - 1.4:
			var s := rng.randf_range(0.8, 1.7)
			if not room.grow(0.8).has_point(v2(x + s * 0.5, z0)) and rng.randf() < 0.8:
				var key := _r(CLOTH, [WHITE, COCH, WHITE, PEACH, WHITE, ORPI, WHITE, SKY, COBALT, WHITE, MADDER, EARTH][rng.randi() % 12])
				var low := top + rng.randf_range(0.35, 0.9)
				for n: float in [-1.0, 1.0]:
					p.quad(key, Vector3(x, low, z0 + 0.12 * n), Vector3(x + s, low, z0 + 0.12 * n), Vector3(x + s, top + 2.25, z0), Vector3(x, top + 2.25, z0), Vector3(0, 0.05, n))
			x += s + 0.15
	for j in 2:
		var u := t[j * 2 + 1]
		var f := Vector3(u.x * 0.94, h - 0.3, u.y * 0.94)
		p.tube(_r(WOOD), PackedVector3Array([f, f + Vector3(0, 3.0, 0)]), 0.045, 4)
		for e in 5:
			var y := 2.95 - 0.44 * e
			for n: float in [-1.0, 1.0]:
				p.quad(_r(CLOTH, [BLUE, WHITE, CINNA, MALA, ORPI][e]), f + Vector3(0, y - 0.42, 0), f + Vector3(0.52, y - 0.46, 0.1), f + Vector3(0.50, y - 0.05, 0.06), f + Vector3(0, y, 0), Vector3(0, 0, n))
	return Town._fuse(p)


## Notice: `rect2(-hw, -hd, hw, hd)` has edges:
##   e = 0: (-hw,-hd) -> (+hw,-hd) = BACK (-z) wall
##   e = 1: (+hw,-hd) -> (+hw,+hd) = RIGHT (+x) wall
##   e = 2: (+hw,+hd) -> (-hw,+hd) = FRONT (+z) wall
##   e = 3: (-hw,+hd) -> (-hw,-hd) = LEFT (-x) wall
static func _open_box(p: Cd, rng: RandomNumberGenerator, c: PackedVector2Array, y0: float, h: float, lean: float, whole: bool, front_open: bool, shop_front: bool, back_open: bool, back_shop: bool, p_door_h := 3.0) -> void:
	for e in 4:
		var a := c[e]
		var b := c[(e + 1) % 4]
		var L := a.distance_to(b)
		var H := h - y0
		var fr := Shell.frame(a, b, (a + b) * 0.5 + (b - a).orthogonal() * 9.0, y0, lean)
		p.push(fr)

		var has_portal := whole and ((e == 2 and front_open) or (e == 0 and back_open))
		var is_shop_face := whole and ((e == 2 and shop_front) or (e == 0 and back_shop))
		var holes: Array = []

		var door_cx := L * 0.5
		var door_w := (2.6 if is_shop_face else 1.44)
		var door_h := clampf(p_door_h, 2.45, maxf(2.55, H - 1.20))
		var arch_h := clampf(door_h - 0.16, 2.35, maxf(2.45, H - 1.22))
		if has_portal:
			var d_hole := Cd.moved(Cd.outline("persian" if is_shop_face else "trap", door_w, door_h, 7), v2(door_cx, 0.02))
			holes.append(d_hole)
			if is_shop_face and L >= 9.2:
				for s_b: float in [-1.0, 1.0]:
					var acx := L * 0.5 + s_b * minf(L * 0.28, 3.35)
					if absf(acx - door_cx) > door_w * 0.5 + 1.35:
						var aw := minf(2.2, L * 0.22)
						var a_hole := Cd.moved(Cd.outline("persian", aw, arch_h, 7), v2(acx, 0.02))
						holes.append(a_hole)

		# Cut wall courses cleanly around open portals using Shell.course (calls Cd.skin)
		if whole:
			Shell.course(p, _r(FOOT), L, 0.0, 1.1, holes, 0.05, lean, lean)
		Shell.course(p, _r(BODY), L, 1.1 if whole else 0.0, H - 1.15, holes, 0.0, lean, lean)
		Shell.course(p, _r(BAND), L, H - 1.15, H - 0.25, [], 0.04, lean, lean)
		Shell.course(p, _r(EAVE), L, H - 0.25, H, [], 0.14, lean, lean)
		# Close inner parapet return down to roof deck & miter outer eave corners so zero sky slits ever show
		var y_dk_b := maxf(0.0, H - 0.42)
		p.quad(_r(EAVE), Vector3(lean * y_dk_b, y_dk_b, -0.02), Vector3(L - lean * y_dk_b, y_dk_b, -0.02), Vector3(L - lean * H, H, -0.02), Vector3(lean * H, H, -0.02), Vector3.FORWARD)
		for s_c: float in [-1.0, 1.0]:
			var xc0 := lean * (H - 0.25) if s_c < 0.0 else L - lean * (H - 0.25)
			var xc1 := lean * H if s_c < 0.0 else L - lean * H
			p.bx(_r(EAVE), minf(xc0, xc0 + s_c * 0.14), H - 0.25, -0.02, maxf(xc1, xc1 + s_c * 0.14), H, 0.14, 0.0, "")

		# Dress the open portals with 3D jambs, lintels, valances, open door leaves & shop awnings!
		if has_portal:
			var d_frame_out := Cd.moved(Cd.outline("persian" if is_shop_face else "trap", door_w + 0.52, door_h + 0.28, 7), v2(door_cx, 0.02))
			var d_inner := Cd.moved(Cd.outline("persian" if is_shop_face else "trap", door_w, door_h, 7), v2(door_cx, 0.02))
			p.rule(_r(ROUND), Cd.up3(d_frame_out, 0.075), Cd.up3(d_inner, 0.075), 1.0)
			p.rule(_r(ROUND), Cd.up3(d_inner, 0.075), Cd.up3(d_inner, -0.36), -1.0)
			p.bx(_r(WOOD), door_cx - door_w * 0.5 - 0.28, 0.02 + door_h, -0.05, door_cx + door_w * 0.5 + 0.28, 0.02 + door_h + 0.16, 0.18, 0.0, "n")
			p.bx(_r(VAL), door_cx - door_w * 0.5 - 0.34, 0.02 + door_h + 0.16, 0.0, door_cx + door_w * 0.5 + 0.34, 0.02 + door_h + 0.42, 0.14, 0.0, "n")
			p.bx(_r(FOOT), door_cx - door_w * 0.5 - 0.26, -0.45, -0.36, door_cx + door_w * 0.5 + 0.26, 0.04, 0.38, 0.0, "")
			# Carved wooden double door leaves swung invitingly open inward (76 deg)!
			var leaf_w := door_w * 0.46
			for s_lf: float in [-1.0, 1.0]:
				p.push(Transform3D(Basis(Vector3.UP, s_lf * 1.32), Vector3(door_cx + s_lf * (door_w * 0.5 - 0.04), 0.40, -0.06)))
				var lx0 := 0.0 if s_lf < 0.0 else -leaf_w
				var lx1 := leaf_w if s_lf < 0.0 else 0.0
				p.bx(_r(DOOR), lx0, 0.0, -0.035, lx1, minf(2.15, door_h - 0.65), 0.035, 0.0, "")
				p.bx(_r(WOOD), lx0, 0.35, -0.048, lx1, 0.46, 0.048, 0.0, "")
				p.bx(_r(WOOD), lx0, 1.62, -0.048, lx1, 1.73, 0.048, 0.0, "")
				p.pop()
			if is_shop_face:
				var skip_spans := [[door_cx - door_w * 0.5 - 0.16, door_cx + door_w * 0.5 + 0.16]]
				if L >= 9.2:
					for s_sk: float in [-1.0, 1.0]:
						var acx_sk := L * 0.5 + s_sk * minf(L * 0.28, 3.35)
						if absf(acx_sk - door_cx) > door_w * 0.5 + 1.35:
							var aw_sk := minf(2.2, L * 0.22)
							skip_spans.append([acx_sk - aw_sk * 0.5 - 0.12, acx_sk + aw_sk * 0.5 + 0.12])
				_shop_awning(p, maxf(0.65, door_cx - L * 0.42), minf(L - 0.65, door_cx + L * 0.42), door_h + 0.22, 0.72, 1.65, rng, skip_spans)
				if L >= 9.2:
					for s_b: float in [-1.0, 1.0]:
						var acx := L * 0.5 + s_b * minf(L * 0.28, 3.35)
						if absf(acx - door_cx) > door_w * 0.5 + 1.35:
							var aw := minf(2.2, L * 0.22)
							var ao := Cd.moved(Cd.outline("persian", aw + 0.42, arch_h + 0.20, 7), v2(acx, 0.02))
							var ai := Cd.moved(Cd.outline("persian", aw, arch_h, 7), v2(acx, 0.02))
							p.rule(_r(ROUND), Cd.up3(ao, 0.065), Cd.up3(ai, 0.065), 1.0)
							p.rule(_r(ROUND), Cd.up3(ai, 0.065), Cd.up3(ai, -0.36), -1.0)
							if s_b < 0.0:
								# Display counter sill across left bazaar arch with heaped spice/fruit baskets!
								p.bx(_r(WOOD), acx - aw * 0.5, 0.38, -0.25, acx + aw * 0.5, 1.12, 0.46, 0.0, "")
								for bj in 4:
									var bx_c := acx - aw * 0.36 + float(bj) * (aw * 0.24)
									var br := 0.14
									p.lathe_at(_r(DRY, EARTH), v2(bx_c, 0.24), PackedVector2Array([v2(br * 0.8, 1.12), v2(br, 1.20), v2(br - 0.01, 1.19)]), 8)
									p.lathe_at(_r(GOODS, bj), v2(bx_c, 0.24), PackedVector2Array([v2(br - 0.01, 1.18), v2(br * 0.6, 1.24), v2(0.0, 1.28)]), 8)

		var storeys := maxi(1, int((H - 1.4) / 2.95))
		for s in storeys:
			var y := (1.75 if whole else 0.7) + 2.95 * float(s)
			var up := float(s + 1) / float(storeys) if storeys > 1 else 1.0
			if s == 0 and whole and has_portal:
				continue
			if s == storeys - 1 and whole and (e % 2 == 0) and L > 9.0 and storeys > 1:
				var g := L * rng.randf_range(0.20, 0.30)
				p.bx(_r(WOOD), L * 0.5 - g, y - 0.35, 0.0, L * 0.5 + g, y + 2.05, 0.62, 0.0, "n")
				p.bx(_r(DOOR), L * 0.5 - g - 0.22, y + 2.05, 0.0, L * 0.5 + g + 0.22, y + 2.22, 0.86, 0.0, "n")
				p.bx(_r(BAND), L * 0.5 - g - 0.05, y - 0.55, 0.0, L * 0.5 + g + 0.05, y - 0.35, 0.68, 0.0, "n")
				var m := maxi(2, int(g * 2.0 / 1.05))
				for j in m:
					var xw := L * 0.5 - g + g * 2.0 * (float(j) + 0.5) / float(m)
					p.plate(_r(ROUND), Cd.rect2(xw - 0.43, y + 0.36, xw + 0.43, y + 1.84), 0.625)
					p.plate(_r(LIT) if rng.randf() < 0.45 else _r(GLASS), Cd.rect2(xw - 0.34, y + 0.45, xw + 0.34, y + 1.75), 0.632)
				continue
			var hw := lerpf(0.24, 0.50, up)
			var hh := lerpf(0.9, 1.60, up)
			var n := maxi(1, int((L - 1.6) / lerpf(3.7, 2.7, up)))
			for j in n:
				if rng.randf() < lerpf(0.30, 0.05, up) or y + hh + 0.5 > H - 1.10:
					continue
				var xw := L * 0.5 + (float(j) - (float(n) - 1.0) * 0.5) * (L - 2.4) / float(n) + rng.randf_range(-0.14, 0.14)
				p.plate(_r(ROUND), PackedVector2Array([v2(xw - hw - 0.30, y), v2(xw + hw + 0.30, y), v2(xw + hw + 0.17, y + hh + 0.25), v2(xw - hw - 0.17, y + hh + 0.25)]), 0.025)
				p.plate(_r(LIT) if rng.randf() < 0.32 else _r(GLASS), PackedVector2Array([v2(xw - hw, y + 0.28), v2(xw + hw, y + 0.28), v2(xw + hw * 0.92, y + hh), v2(xw - hw * 0.92, y + hh)]), 0.04)
				if up > 0.45:
					p.plate(_r(VAL), PackedVector2Array([v2(xw - hw - 0.28, y + hh + 0.16), v2(xw + hw + 0.28, y + hh + 0.16), v2(xw + hw + 0.28, y + hh + 0.48), v2(xw - hw - 0.28, y + hh + 0.48)]), 0.09)
		p.pop()
	p.flat(_r(ROOF), Cd.inset(c, lean * (h - y0)), h - 0.35)


static func _shop_awning(p: Cd, u0: float, u1: float, y: float, drop: float, out: float, rng: RandomNumberGenerator, skip_spans: Array = []) -> void:
	var bays := maxi(1, roundi((u1 - u0) / 2.1))
	var n := bays * 5
	var rows: Array = []
	for i in 6:
		var row := PackedVector3Array()
		var v := minf(float(i) / 4.0, 1.0)
		for j in n + 1:
			var u := float(j) / float(n)
			var at := Vector3(lerpf(u0, u1, u), y - drop * v - 0.10 * sin(PI * fmod(u * float(bays), 1.0)) * v - 0.06 * sin(PI * v), lerpf(0.06, out, v))
			if i == 5:
				at += Vector3(0.0, -0.19 - 0.08 * rng.randf(), 0.012)
			row.append(at)
		rows.append(row)
	p.sheet(_r(AWN), rows, false, -1.0, true)
	for j in bays + 1:
		var x := lerpf(u0 + 0.05, u1 - 0.05, float(j) / float(bays))
		var blocked := false
		for sp: Array in skip_spans:
			if x >= float(sp[0]) and x <= float(sp[1]):
				blocked = true
				break
		if not blocked:
			p.tube(_r(WOOD), PackedVector3Array([Vector3(x, y - drop - 0.92, 0.02), Vector3(x, y - drop - 0.03, out - 0.03)]), 0.025, 5)


static func _foot_with_below_cut(p: Cd, c: PackedVector2Array, lean: float, v: int, deep: int, _w_nom: float) -> void:
	var D: float = float(DEEP[deep])
	var limed := v == 1 and deep > 1
	for e in 4:
		var a := c[e]
		var b := c[(e + 1) % 4]
		var L := a.distance_to(b)
		p.push(Shell.frame(a, b, (a + b) * 0.5 + (b - a).orthogonal() * 9.0, 0.0, lean))
		var holes: Array = []
		if e == 2:
			var slot_w := minf(L * 0.62, 3.55)
			holes.append(Cd.rect2(L * 0.5 - slot_w * 0.5, -D - 0.5, L * 0.5 + slot_w * 0.5, 0.03))
		Shell.course(p, _r(FOOT), L, -D, -3.05 if limed else 0.02, holes, 0.05, lean, lean)
		if limed:
			Shell.course(p, _r(BODY), L, -3.05, 0.02, holes, 0.02, lean, lean)
		p.pop()


static func _build_open_below_mesh(kind: int) -> ArrayMesh:
	var p := Cd.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 50 + kind
	# Spandrel masonry header bridging up to main floor above the open lower-street arch
	var arch_w := 2.8 if kind == 1 else (2.1 if kind == 0 else 1.35)
	var arch_h := 2.55 if kind == 1 else (2.45 if kind == 0 else 2.30)
	var arch_head := "trap" if kind == 2 else "persian"
	var spandrel_holes := [Cd.moved(Cd.outline(arch_head, arch_w, arch_h, 9), v2(0.0, 0.0))]
	p.skin(_r(FOOT), -2.4, 2.4, -0.4, 6.2, spandrel_holes, 0.04)
	match kind:
		0:
			var ao := Cd.moved(Cd.outline("persian", 2.7, 2.75, 9), v2(0, 0.0))
			var ai := Cd.moved(Cd.outline("persian", 2.1, 2.45, 9), v2(0, 0.0))
			p.rule(_r(ROUND), Cd.up3(ao, 0.12), Cd.up3(ai, 0.12), 1.0)
			p.rule(_r(ROUND), Cd.up3(ai, 0.12), Cd.up3(ai, -0.45), -1.0)
			p.bx(_r(FOOT), -1.5, -0.6, -0.45, 1.5, 0.12, 0.62, 0.0, "")
		1:
			var so := Cd.moved(Cd.outline("persian", 3.4, 2.85, 9), v2(0, 0.0))
			var si := Cd.moved(Cd.outline("persian", 2.8, 2.55, 9), v2(0, 0.0))
			p.rule(_r(ROUND), Cd.up3(so, 0.12), Cd.up3(si, 0.12), 1.0)
			p.rule(_r(ROUND), Cd.up3(si, 0.12), Cd.up3(si, -0.45), -1.0)
			# Side display counter leaving 1.6m walk-in passage clear!
			p.bx(_r(WOOD), -1.95, 0.0, 0.05, -0.85, 0.88, 0.78, 0.0, "")
			for j in 5:
				var at_b := v2(-1.75 + float(j % 3) * 0.34, 0.25 + float(j / 3) * 0.32)
				var br := 0.135
				p.lathe_at(_r(DRY, EARTH), at_b, PackedVector2Array([v2(br * 0.8, 0.88), v2(br, 0.96), v2(br - 0.01, 0.95)]), 8)
				p.lathe_at(_r(GOODS, j), at_b, PackedVector2Array([v2(br - 0.01, 0.95), v2(br * 0.6, 1.01), v2(0.0, 1.05)]), 8)
			_shop_awning(p, -2.25, 2.25, 2.92, 0.55, 1.65, rng, [[-1.55, 1.55]])
		_:
			var do_o := Cd.moved(Cd.outline("trap", 1.85, 2.55, 5), v2(0, 0.0))
			var di_o := Cd.moved(Cd.outline("trap", 1.35, 2.30, 5), v2(0, 0.0))
			p.rule(_r(ROUND), Cd.up3(do_o, 0.12), Cd.up3(di_o, 0.12), 1.0)
			p.rule(_r(ROUND), Cd.up3(di_o, 0.12), Cd.up3(di_o, -0.45), -1.0)
			p.bx(_r(FOOT), -1.05, -0.6, -0.45, 1.05, 0.12, 0.48, 0.0, "")
			p.bx(_r(BODY), 1.15, -0.6, 0.0, 2.85, 0.46, 0.52, 0.0, "nb")
	return Town._fuse(p)


static func _build_open_great_mesh(kind: String, w: float, d: float, h: float, front_open: bool, rng: RandomNumberGenerator) -> ArrayMesh:
	var p := Cd.new()
	var least := minf(w, d)
	var rect0 := Cd.rect2(-w * 0.5, -d * 0.5, w * 0.5, d * 0.5)
	var portal_e := 2 if front_open else 0
	match kind:
		"landmark":
			var y := h * 0.36
			var r := least * 0.20
			var hw_rot := r * 0.65
			var has_rot := least >= 28.0 and hw_rot >= 3.2 and ((y + r * 0.58 - 0.96) - (maxf(3.8, y - 0.96) + FLOOR_T)) >= 3.0
			var lm_cut := Rect2(-hw_rot - 0.15, -hw_rot - 0.15, (hw_rot + 0.15) * 2.0, (hw_rot + 0.15) * 2.0) if has_rot else Rect2()
			_open_great_block(p, rect0, 0.0, y, 0.05, {"body": WHITE, "tile": TURQ, "band": COBALT, "round": OCHRE, "in": COBALT, "frieze": 2.4, "cope": COBALT, "portal_e": portal_e}, lm_cut)
			p.lathe(_r(TILES, COBALT), PackedVector2Array([v2(r * 1.05, y - 0.5), v2(r * 1.05, y + r * 0.55), v2(r * 0.96, y + r * 0.60)]), 24)
			Town._dome(p, TURQ, Vector2.ZERO, y + r * 0.58, r, 22)
			for sx: float in [-1.0, 1.0]:
				for j in 4:
					var zc := (float(j) - 1.5) * d * 0.235
					var c := v2(sx * w * 0.33, zc)
					var qr := least * (0.105 if (j % 3) != 0 else 0.085)
					p.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0.0, c.y)))
					p.lathe(_r(TILES, WHITE), PackedVector2Array([v2(qr * 1.05, y - 0.5), v2(qr * 1.05, y + qr * 0.6), v2(qr * 0.95, y + qr * 0.64)]), 16)
					p.pop()
					Town._dome(p, [MALA, COBALT, COBALT, MALA][j], c, y + qr * 0.62, qr, 14)
		"sacred":
			var ins1 := least * 0.13
			var ins2 := least * 0.27
			var cut1 := Rect2(-w * 0.5 + ins1, -d * 0.5 + ins1, w - ins1 * 2.0, d - ins1 * 2.0)
			var cut2 := Rect2(-w * 0.5 + ins2, -d * 0.5 + ins2, w - ins2 * 2.0, d - ins2 * 2.0)
			_open_great_block(p, rect0, 0.0, h * 0.40, 0.09, {"body": WHITE, "tile": MADDER, "band": ORPI, "round": BLACK, "in": MADDER, "frieze": 1.4, "arch": false, "storey": 4.2, "bay": 4.0, "portal_e": portal_e}, cut1)
			var r1 := Cd.rect2(-w * 0.5 + ins1, -d * 0.5 + ins1, w * 0.5 - ins1, d * 0.5 - ins1)
			var r2 := Cd.rect2(-w * 0.5 + ins2, -d * 0.5 + ins2, w * 0.5 - ins2, d * 0.5 - ins2)
			_open_great_block(p, r1, h * 0.40 - 0.5, h * 0.70, 0.07, {"body": MADDER, "tile": COBALT, "band": WHITE, "round": BLACK, "in": MADDER, "frieze": 1.4, "arch": false, "storey": 3.8, "bay": 3.8, "portal_e": -1}, cut2)
			_open_great_block(p, r2, h * 0.70 - 0.5, h * 0.84, 0.05, {"body": ORPI, "tile": TURQ, "band": MADDER, "round": CINNA, "in": COBALT, "frieze": 1.0, "arch": false, "storey": 3.4, "bay": 3.4, "portal_e": -1})
			Town._dome(p, ORPI, Vector2.ZERO, h * 0.84 - 0.3, maxf(1.4, least * 0.085), 12)
		"civic":
			var bc: int = [COBALT, COCH, OCHRE, ROSE][rng.randi() % 4]
			var tc: int = {COBALT: ORPI, COCH: TURQ, OCHRE: COBALT, ROSE: TURQ}[bc]
			_open_great_block(p, rect0, 0.0, h * 0.72, 0.05, {"body": bc, "tile": tc, "band": WHITE, "round": WHITE, "in": (COBALT if bc != COBALT else TURQ), "frieze": 1.5, "portal_e": portal_e})
			Town._dome(p, MALA if bc == COCH else TURQ, Vector2.ZERO, h * 0.72 - 0.6, least * 0.24, 18)
			for s: float in [-1.0, 1.0]:
				Town._dome(p, ORPI if bc != OCHRE else MALA, v2(s * (w * 0.5 - 3.2), -d * 0.5 + 3.2), h * 0.72 - 0.6, 1.7, 10)
		"trade":
			var bt: int = [OCHRE, ORANGE, COCH, ORPI][rng.randi() % 4]
			_open_great_block(p, rect0, 0.0, h * 0.86, 0.045, {"body": bt, "tile": (COBALT if bt != COCH else TURQ), "band": WHITE, "round": WHITE, "in": COBALT, "frieze": 1.4, "bay": 4.4, "portal_e": portal_e})
		_:
			var bw: int = ([EARTH, ROSE, PEACH, TURQ][rng.randi() % 4]) if kind == "work" else (SLATE if kind == "military" else OCHRE)
			_open_great_block(p, rect0, 0.0, h * 0.80, 0.05, {"body": bw, "tile": (MADDER if bw != ROSE else COBALT), "band": WHITE, "round": WHITE, "in": COBALT, "frieze": 1.0, "arch": kind == "work", "storey": 4.0, "portal_e": portal_e})
	# Deep stone plinth skirt around outside, gapped at the entrance portal!
	for e in 4:
		var a := rect0[e]
		var b := rect0[(e + 1) % 4]
		var L := a.distance_to(b)
		p.push(Shell.frame(a, b, (a + b) * 0.5 + (b - a).orthogonal() * 9.0, 0.0, 0.05))
		var pholes: Array = [Cd.moved(Cd.outline("persian", 3.0, 3.7, 9), v2(L * 0.5, 0.02))] if e == portal_e else []
		Shell.course(p, _r(FOOT), L, -5.5, 0.6, pholes, 0.12, 0.05, 0.05)
		p.pop()
	return Town._fuse(p)


static func _open_great_block(p: Cd, c: PackedVector2Array, y0: float, y1: float, lean: float, o: Dictionary, inner_cut: Rect2 = Rect2()) -> void:
	var H := y1 - y0
	var frz: float = float(o.get("frieze", 1.8))
	var body: int = int(o["body"])
	var portal_e: int = int(o.get("portal_e", 2))
	for e in 4:
		var a := c[e]
		var b := c[(e + 1) % 4]
		var L := a.distance_to(b)
		p.push(Shell.frame(a, b, (a + b) * 0.5 + (b - a).orthogonal() * 9.0, y0, lean))
		var holes: Array = []
		if e == portal_e:
			var pw := minf(3.0, L * 0.34)
			var ph := minf(3.75, H - frz - 0.55)
			var p_in := Cd.moved(Cd.outline("persian", pw, ph, 9), v2(L * 0.5, 0.02))
			var p_out := Cd.moved(Cd.outline("persian", pw + 0.72, ph + 0.45, 9), v2(L * 0.5, 0.02))
			holes.append(p_in)
			p.rule(_r(TILES, int(o["tile"])), Cd.up3(p_out, 0.09), Cd.up3(p_in, 0.09), 1.0)
			p.rule(_r(ROUND, int(o["round"])), Cd.up3(p_in, 0.09), Cd.up3(p_in, -0.42), -1.0)
		Shell.course(p, _r(BODY, body), L, 0.0, H - frz - 0.5, holes, 0.0, lean, lean)
		Shell.course(p, _r(TILES, int(o["tile"])), L, H - frz - 0.5, H - 0.5, [], 0.05, lean, lean)
		Shell.course(p, _r(BAND, int(o["band"])), L, H - frz - 0.95, H - frz - 0.5, [], 0.09, lean, lean)
		var cope_k := _r(EAVE, int(o.get("cope", SLATE)))
		Shell.course(p, cope_k, L, H - 0.5, H, [], 0.30, lean, lean)
		var y_dk_g := maxf(0.0, H - 0.56)
		p.quad(cope_k, Vector3(lean * y_dk_g, y_dk_g, -0.03), Vector3(L - lean * y_dk_g, y_dk_g, -0.03), Vector3(L - lean * H, H, -0.03), Vector3(lean * H, H, -0.03), Vector3.FORWARD)
		for s_cg: float in [-1.0, 1.0]:
			var xg0 := lean * (H - 0.5) if s_cg < 0.0 else L - lean * (H - 0.5)
			var xg1 := lean * H if s_cg < 0.0 else L - lean * H
			p.bx(cope_k, minf(xg0, xg0 + s_cg * 0.30), H - 0.5, -0.03, maxf(xg1, xg1 + s_cg * 0.30), H, 0.30, 0.0, "")
		var storey: float = float(o.get("storey", 5.0))
		var rows := maxi(1, int((H - frz - 1.4) / storey))
		var m := maxi(1, int((L - 3.0) / float(o.get("bay", 5.0))))
		for s in rows:
			var y := 0.8 + storey * float(s)
			for j in m:
				var xw := L * 0.5 + (float(j) - (float(m) - 1.0) * 0.5) * (L - 3.0) / float(m)
				if e == portal_e and s == 0 and absf(xw - L * 0.5) < 2.6:
					continue
				if bool(o.get("arch", true)):
					var aw := minf(3.1, (L - 3.0) / float(m) - 1.0)
					var ah := minf(storey - 0.9, aw * 1.35)
					p.push(Transform3D(Basis.IDENTITY, Vector3(xw, y, 0.0)))
					p.plate(_r(ROUND, int(o["round"])), Cd.outline("persian", aw + 0.7, ah + 0.45, 5), 0.06)
					p.plate(_r(TILES, int(o["in"])) if ((j + s) % 3) != 0 else _r(LIT), Cd.outline("persian", aw, ah, 5), 0.10)
					p.pop()
				else:
					p.plate(_r(ROUND, int(o["round"])), PackedVector2Array([v2(xw - 0.95, y), v2(xw + 0.95, y), v2(xw + 0.76, y + 2.6), v2(xw - 0.76, y + 2.6)]), 0.05)
					p.plate(_r(LIT) if ((j * 7 + s * 3) % 5) < 2 else _r(GLASS), PackedVector2Array([v2(xw - 0.55, y + 0.3), v2(xw + 0.55, y + 0.3), v2(xw + 0.48, y + 2.3), v2(xw - 0.48, y + 2.3)]), 0.08)
		p.pop()
	var top_poly := Cd.inset(c, lean * H)
	if inner_cut.size.x > 0.2 and inner_cut.size.y > 0.2:
		var rx0 := top_poly[0].x
		var rz0 := top_poly[0].y
		var rx1 := top_poly[2].x
		var rz1 := top_poly[2].y
		var cx0 := clampf(inner_cut.position.x, rx0, rx1)
		var cz0 := clampf(inner_cut.position.y, rz0, rz1)
		var cx1 := clampf(inner_cut.end.x, rx0, rx1)
		var cz1 := clampf(inner_cut.end.y, rz0, rz1)
		for strip: Array in [[rx0, rz0, cx0, rz1], [cx1, rz0, rx1, rz1], [cx0, rz0, cx1, cz0], [cx0, cz1, cx1, rz1]]:
			if float(strip[2]) - float(strip[0]) > 0.04 and float(strip[3]) - float(strip[1]) > 0.04:
				p.flat(_r(ROOF), Cd.rect2(float(strip[0]), float(strip[1]), float(strip[2]), float(strip[3])), y1 - 0.5)
	else:
		p.flat(_r(ROOF), top_poly, y1 - 0.5)


static func _build_special_lot(k: Cd, P: Dictionary, _h_fn: Callable) -> void:
	var sp := str(P["special"])
	var xf := Transform3D(Basis(Vector3.UP, float(P["ry"])), Vector3(float(P["x"]), float(P["y"]), float(P["z"])))
	var hw := float(P["w"]) * 0.5
	var hd := float(P["d"]) * 0.5
	var hh := float(P["h"])
	k.push(xf)
	if sp == "xa_slate_wall":
		k.sb("tuffa", -hw, -3.0, -hd, hw, hh - 0.55, hd, 0.04, "b")
		k.bx("pt.ma", -hw - 0.04, hh - 1.15, -hd - 0.04, hw + 0.04, hh - 0.55, hd + 0.04, 0.0, "")
		var merlons := maxi(2, int(float(P["w"]) / 1.8))
		for m in merlons:
			var mx := -hw + (float(m) + 0.5) * (float(P["w"]) / float(merlons))
			k.bx("tuffa", mx - 0.48, hh - 0.55, -hd, mx + 0.48, hh + 0.15, hd, 0.02, "b")
	elif sp in ["xa_quay", "xa_harbour_quay", "xa_ghat"]:
		var q_top := 2.05 if sp == "xa_quay" else (0.25 if sp == "xa_harbour_quay" else 1.25)
		k.sb("poly", -hw, -4.5, -hd, hw, q_top, hd, 0.03, "b")
		k.bx("trav", -hw - 0.08, q_top - 0.18, -hd - 0.08, hw + 0.08, q_top + 0.04, hd + 0.08, 0.02, "b")
	elif sp == "xa_bridge":
		k.sb("trav", -hw, 0.0, -hd, hw, 0.65, hd, 0.03, "")
		for s: float in [-1.0, 1.0]:
			k.sb("cal", -hw, 0.65, minf(s * (hd - 0.25), s * hd), hw, 1.55, maxf(s * (hd - 0.25), s * hd), 0.02, "b")
			k.bx("kash", -hw, 1.15, minf(s * (hd - 0.27), s * (hd + 0.02)), hw, 1.42, maxf(s * (hd - 0.27), s * (hd + 0.02)), 0.0, "")
	elif sp in ["qb_chorten", "xa_wayside_shrine"]:
		var r_s := minf(hw, hd) * 0.85
		k.sb("poly", -r_s, -1.8, -r_s, r_s, 1.1, r_s, 0.03, "b")
		k.sb("pt.wh", -r_s * 0.78, 1.1, -r_s * 0.78, r_s * 0.78, 2.8, r_s * 0.78, 0.02, "b")
		k.lathe("pt.wh", PackedVector2Array([v2(r_s * 0.72, 2.8), v2(r_s * 0.78, 3.6), v2(r_s * 0.52, 4.35), v2(0.0, 4.6)]), 16)
		k.lathe("leafg", PackedVector2Array([v2(0.0, 4.55), v2(r_s * 0.22, 4.6), v2(r_s * 0.08, 5.8), v2(0.0, 6.2)]), 12)
	elif sp == "xa_fish_racks":
		for rx_i in [-hw * 0.6, 0.0, hw * 0.6]:
			k.tube("oak", PackedVector3Array([Vector3(rx_i, -0.4, -hd * 0.7), Vector3(rx_i, 2.1, -hd * 0.7)]), 0.07, 6)
			k.tube("oak", PackedVector3Array([Vector3(rx_i, -0.4, hd * 0.7), Vector3(rx_i, 2.1, hd * 0.7)]), 0.07, 6)
			k.tube("oak", PackedVector3Array([Vector3(rx_i, 2.0, -hd * 0.75), Vector3(rx_i, 2.0, hd * 0.75)]), 0.055, 6)
	k.pop()


static func _build_procedural_boats(k: Cd, boat_lots: Array) -> int:
	if boat_lots.is_empty():
		return 0
	var barge_part := CdCraft.barge(k)
	var n := 0
	for b_v: Variant in boat_lots:
		var b: Dictionary = b_v
		var bkey := str(b.get("key", "xa_lake_barge"))
		var sc := 2.8 if bkey == "xa_barge" else (1.95 if bkey.contains("barge") else (1.15 if bkey.contains("launch") else 0.75))
		var bx := float(b.get("x", 0.0))
		var by := float(b.get("y", LAKE_LVL + 0.1))
		var bz := float(b.get("z", -80.0))
		var bry := float(b.get("ry", 0.0))
		k.put(barge_part, Transform3D(Basis(Vector3.UP, bry) * Basis.from_scale(Vector3.ONE * sc), Vector3(bx, by, bz)))
		n += 1
	return n


# ------------------------------------------------------------------------------------------------- 4. Tier-1 1K PBR Interior Envelopes & Walkable Doorway-Gapped Colliders
## Builds all inward-facing 1K PBR interior architectural envelopes (`RxInteriorShells`, `96 m` cells,
## cutaway-linked) and walkable doorway-gapped `StaticBody3D` colliders (`RxBuildingColliders`, `64 m` cells).
static func _uv_pbr(hlp: RefCounted, fam: String, tile_m: float, tint: Color, rough := -1.0, metal := 0.0) -> Material:
	# `_add_quad` emits world-metre tangent UVs with `uv_scale = 0.5` (1.0 UV = 2.0 m), so `uv1_scale = 2.0 / tile_m`
	# tiles seamlessly along every rotated wall & floor with ZERO triplanar diagonal smear!
	var sc := 2.0 / maxf(0.25, tile_m)
	var m: StandardMaterial3D = hlp.make_uv_material(fam, Vector2(sc, sc), tint)
	if rough >= 0.0:
		m.roughness = rough
	if metal > 0.0:
		m.metallic = metal
	else:
		m.metallic_specular = 0.18
	return m


static func build_interiors_and_colliders(parent: Node3D, plans: Array) -> Dictionary:
	var t0 := Time.get_ticks_msec()
	var hlp := XaPbrMaterials.get_helper()

	var mat_map := {
		"wood_floor": _uv_pbr(hlp, "wood.old_wooden_floor_02", 2.2, Color(0.74, 0.56, 0.40), 0.66),
		"rough_wood_floor": _uv_pbr(hlp, "wood.plank.smoked", 2.0, Color(0.64, 0.52, 0.40), 0.86),
		"marble_floor": _uv_pbr(hlp, "paving.marble_mosaic_tiles", 3.6, Color(0.90, 0.87, 0.81), 0.52),
		"terracotta": _uv_pbr(hlp, "paving.flagstone", 1.8, Color(0.68, 0.43, 0.29), 0.78),
		"flagstone": _uv_pbr(hlp, "paving.flagstone", 2.2, Color(0.58, 0.55, 0.50), 0.82),
		"walnut_wood": _uv_pbr(hlp, "wood.timber", 1.4, Color(0.45, 0.29, 0.18), 0.58),
		"wainscot_panel": _uv_pbr(hlp, "wood.timber", 1.5, Color(0.54, 0.36, 0.23), 0.64),
		"smoked_beam": _uv_pbr(hlp, "wood.beam", 1.8, Color(0.40, 0.28, 0.18), 0.74),
		"cedar_beam": _uv_pbr(hlp, "wood.cedar.moorish", 2.0, Color(0.84, 0.72, 0.60), 0.58),
		"plaster_cream": _uv_pbr(hlp, "plaster.white_stucco_02", 2.4, Color(0.93, 0.89, 0.81), 0.86),
		"plaster_ochre": _uv_pbr(hlp, "plaster.white_stucco_02", 2.4, Color(0.87, 0.75, 0.56), 0.86),
		"plaster_rose": _uv_pbr(hlp, "plaster.white_stucco_02", 2.2, Color(0.74, 0.47, 0.38), 0.84),
		"kashi_dado": _uv_pbr(hlp, "patterns/common/zellige-lotus-teal", 1.2, Color(0.90, 0.94, 0.94), 0.34),
		"kashi_teal": _uv_pbr(hlp, "tile.kashi.teal_relief", 1.4, Color(0.32, 0.68, 0.72), 0.36),
		"kashi_cobalt": _uv_pbr(hlp, "patterns/xanadu/wave-mosaic", 1.1, Color(0.94, 0.94, 0.96), 0.36),
		"stone_ashlar": _uv_pbr(hlp, "stone.sandstone.ashlar", 2.0, Color(0.70, 0.59, 0.46), 0.82),
		"gilt_trim": _uv_pbr(hlp, "metal.gold.sheet.beaten", 1.2, Color(0.90, 0.72, 0.28), 0.28, 0.82),
		"coffer_ceil": _uv_pbr(hlp, "patterns/xanadu/coffer-ceiling", 1.4, Color(0.94, 0.92, 0.88), 0.62),
		"window_glow": _make_window_lattice_mat(),
	}
	# Cutaway-aware ceiling materials so [X] cutaway reveals Royal Xanadu rooms cleanly from above!
	var ceil_mats := {}
	for ck: String in ["wood_floor", "rough_wood_floor", "coffer_ceil", "plaster_cream", "kashi_teal", "smoked_beam"]:
		var base_cm: Material = mat_map.get(ck)
		var cut_cm: Material = CutawayMat.to_cutaway(base_cm) if base_cm != null else null
		ceil_mats[ck] = cut_cm if cut_cm != null else base_cm

	var shells_root := Node3D.new()
	shells_root.name = "RxInteriorShells"
	shells_root.set_meta("krator_indoor_part", "in")
	parent.add_child(shells_root)

	var col_root := Node3D.new()
	col_root.name = "RxBuildingColliders"
	parent.add_child(col_root)

	var int_ck := ""
	if plans.size() >= 500 and KBuildCache.enabled():
		var p0: Dictionary = plans[0]
		var p_last: Dictionary = plans[plans.size() - 1]
		int_ck = KBuildCache.key([
			"rx_int_shells_v1", plans.size(), INT_CELL, COL_CELL,
			str(p0.get("id", "")), snappedf(float(p0.get("y", 0.0)), 0.01),
			str(p_last.get("id", "")), snappedf(float(p_last.get("y", 0.0)), 0.01),
			KBuildCache.file_hash("res://data/erehwon-city/town-laid.json"),
			KBuildCache.file_hash("res://data/erehwon-city/town-ground.bin"),
		], ["res://royal_xanadu/rx_buildings.gd"])
		var cached_res := KBuildCache.load_entry("rx_int_shells", int_ck)
		if cached_res != null and cached_res.has_meta("d") and cached_res.get_meta("d") is Dictionary:
			var cd: Dictionary = cached_res.get_meta("d")
			return _instantiate_cached_interiors(cd, shells_root, col_root, mat_map, ceil_mats, t0)

	var cell_tools := {}      # Vector2i -> {mat_key -> QuadBuf}
	var ceil_tools := {}      # Vector2i -> {mat_key -> QuadBuf}
	var col_specs_by_cell := {}   # Vector2i -> Array of [Vector3i_mm, Transform3D]
	var dummy_pool := {}
	var rooms_built := 0

	for p_v: Variant in plans:
		var P: Dictionary = p_v
		if str(P.get("special", "")) != "":
			continue
		var rooms: Array = P.get("rooms", [])
		if rooms.is_empty():
			continue
		var bx := float(P["x"])
		var by := float(P["y"])
		var bz := float(P["z"])
		var bry := float(P["ry"])
		var b_xf := Transform3D(Basis(Vector3.UP, bry), Vector3(bx, by, bz))
		var cell_k := Vector2i(floori(bx / INT_CELL), floori(bz / INT_CELL))
		var col_k := Vector2i(floori(bx / COL_CELL), floori(bz / COL_CELL))
		var tools: Dictionary = cell_tools.get_or_add(cell_k, {})
		var ctools: Dictionary = ceil_tools.get_or_add(cell_k, {})
		var cspecs: Array = col_specs_by_cell.get_or_add(col_k, [])

		var hw_pl := float(P["w"]) * 0.5
		var hd_pl := float(P["d"]) * 0.5
		var y_pl_bot := float(P.get("y_plinth_bot_rel", -2.5))
		if y_pl_bot < -FLOOR_T - 0.08:
			if bool(P.get("has_lower_street_room", false)):
				var z_cut_p := clampf(float(P.get("lower_cut_z", 0.0)), -hd_pl + 0.4, hd_pl - 0.4)
				_push_col_box(cspecs, dummy_pool, b_xf, -hw_pl, y_pl_bot, -hd_pl, hw_pl, -FLOOR_T, z_cut_p)
			else:
				_push_col_box(cspecs, dummy_pool, b_xf, -hw_pl, y_pl_bot, -hd_pl, hw_pl, -FLOOR_T, hd_pl)

		for r_v: Variant in rooms:
			var R: Dictionary = r_v
			_emit_room_envelope_and_colliders(P, R, b_xf, tools, ctools, cspecs, dummy_pool)
			rooms_built += 1

	var cache_cells: Array = []
	var mesh_nodes := 0
	for ck_v: Vector2i in cell_tools.keys():
		var cell_node := Node3D.new()
		cell_node.name = "RxIntCell_%d_%d" % [ck_v.x, ck_v.y]
		shells_root.add_child(cell_node)
		var c_meshes := {}
		var c_cmeshes := {}
		var t_dict: Dictionary = cell_tools[ck_v]
		for mk: String in t_dict.keys():
			var qb: QuadBuf = t_dict[mk]
			var am := qb.commit_mesh()
			if am == null or am.get_surface_count() == 0:
				continue
			if int_ck != "":
				c_meshes[mk] = am
			var mi := MeshInstance3D.new()
			mi.name = "Int_" + mk
			mi.mesh = am
			mi.material_override = mat_map.get(mk)
			mi.visibility_range_end = INT_VIS_END
			mi.visibility_range_end_margin = 10.0
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.gi_mode = GeometryInstance3D.GI_MODE_STATIC
			mi.set_meta("krator_indoor_part", "in")
			cell_node.add_child(mi)
			mesh_nodes += 1
		if ceil_tools.has(ck_v):
			var ct_dict: Dictionary = ceil_tools[ck_v]
			for cmk: String in ct_dict.keys():
				var cqb: QuadBuf = ct_dict[cmk]
				var cam_m := cqb.commit_mesh()
				if cam_m == null or cam_m.get_surface_count() == 0:
					continue
				if int_ck != "":
					c_cmeshes[cmk] = cam_m
				var cmi := MeshInstance3D.new()
				cmi.name = "Ceil_" + cmk
				cmi.mesh = cam_m
				cmi.material_override = ceil_mats.get(cmk, mat_map.get(cmk))
				cmi.visibility_range_end = INT_VIS_END
				cmi.visibility_range_end_margin = 10.0
				cmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				cmi.set_meta("krator_indoor_part", "roof")
				cell_node.add_child(cmi)
				mesh_nodes += 1
		if int_ck != "":
			cache_cells.append([ck_v, c_meshes, c_cmeshes])

	var shape_pool := {}      # Vector3i_mm -> BoxShape3D
	var shape_idx_map := {}   # Vector3i_mm -> int
	var cache_shape_keys: Array = []
	var cache_col_cells: Array = []
	var shapes_built := 0

	for col_v: Vector2i in col_specs_by_cell.keys():
		var specs: Array = col_specs_by_cell[col_v]
		if specs.is_empty():
			continue
		var sb: StaticBody3D = XaShapeBody.new()
		sb.name = "RxCol_%d_%d" % [col_v.x, col_v.y]
		var idxs := PackedInt32Array()
		var xfs: Array = []
		if int_ck != "":
			idxs.resize(specs.size())
			xfs.resize(specs.size())
		for si in range(specs.size()):
			var pr: Array = specs[si]
			var skey: Vector3i = pr[0]
			var sxf: Transform3D = pr[1]
			var sh: BoxShape3D = shape_pool.get(skey)
			if sh == null:
				sh = BoxShape3D.new()
				sh.size = Vector3(float(skey.x) * 0.001, float(skey.y) * 0.001, float(skey.z) * 0.001)
				shape_pool[skey] = sh
				if int_ck != "":
					shape_idx_map[skey] = cache_shape_keys.size()
					cache_shape_keys.append(skey)
			sb.call("queue_shape", sh, sxf)
			if int_ck != "":
				idxs[si] = int(shape_idx_map[skey])
				xfs[si] = sxf
		col_root.add_child(sb)
		shapes_built += specs.size()
		if int_ck != "":
			cache_col_cells.append([col_v, idxs, xfs])

	if int_ck != "":
		var sr := Resource.new()
		sr.set_meta("d", {
			"rooms_built": rooms_built,
			"cells": cache_cells,
			"shape_keys": cache_shape_keys,
			"col_cells": cache_col_cells,
		})
		KBuildCache.save_entry("rx_int_shells", int_ck, sr)

	return {
		"rooms_built": rooms_built,
		"interior_mesh_nodes": mesh_nodes,
		"collider_shapes": shapes_built,
		"interiors_ms": Time.get_ticks_msec() - t0,
	}


static func _instantiate_cached_interiors(cd: Dictionary, shells_root: Node3D, col_root: Node3D, mat_map: Dictionary, ceil_mats: Dictionary, t0: int) -> Dictionary:
	var rooms_built := int(cd.get("rooms_built", 0))
	var mesh_nodes := 0
	for c_entry: Array in (cd.get("cells", []) as Array):
		var ck_v: Vector2i = c_entry[0]
		var c_meshes: Dictionary = c_entry[1]
		var c_cmeshes: Dictionary = c_entry[2]
		var cell_node := Node3D.new()
		cell_node.name = "RxIntCell_%d_%d" % [ck_v.x, ck_v.y]
		shells_root.add_child(cell_node)
		for mk: String in c_meshes.keys():
			var am: ArrayMesh = c_meshes[mk]
			if am == null or am.get_surface_count() == 0:
				continue
			var mi := MeshInstance3D.new()
			mi.name = "Int_" + mk
			mi.mesh = am
			mi.material_override = mat_map.get(mk)
			mi.visibility_range_end = INT_VIS_END
			mi.visibility_range_end_margin = 10.0
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.gi_mode = GeometryInstance3D.GI_MODE_STATIC
			mi.set_meta("krator_indoor_part", "in")
			cell_node.add_child(mi)
			mesh_nodes += 1
		for cmk: String in c_cmeshes.keys():
			var cam_m: ArrayMesh = c_cmeshes[cmk]
			if cam_m == null or cam_m.get_surface_count() == 0:
				continue
			var cmi := MeshInstance3D.new()
			cmi.name = "Ceil_" + cmk
			cmi.mesh = cam_m
			cmi.material_override = ceil_mats.get(cmk, mat_map.get(cmk))
			cmi.visibility_range_end = INT_VIS_END
			cmi.visibility_range_end_margin = 10.0
			cmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			cmi.set_meta("krator_indoor_part", "roof")
			cell_node.add_child(cmi)
			mesh_nodes += 1

	var skeys: Array = cd.get("shape_keys", [])
	var shapes_list: Array = []
	shapes_list.resize(skeys.size())
	for ki in range(skeys.size()):
		var sk: Vector3i = skeys[ki]
		var sh := BoxShape3D.new()
		sh.size = Vector3(float(sk.x) * 0.001, float(sk.y) * 0.001, float(sk.z) * 0.001)
		shapes_list[ki] = sh

	var shapes_built := 0
	for col_entry: Array in (cd.get("col_cells", []) as Array):
		var col_v: Vector2i = col_entry[0]
		var idxs: PackedInt32Array = col_entry[1]
		var xfs: Array = col_entry[2]
		if idxs.is_empty():
			continue
		var sb: StaticBody3D = XaShapeBody.new()
		sb.name = "RxCol_%d_%d" % [col_v.x, col_v.y]
		for si in range(idxs.size()):
			sb.call("queue_shape", shapes_list[idxs[si]], xfs[si])
		col_root.add_child(sb)
		shapes_built += idxs.size()

	return {
		"rooms_built": rooms_built,
		"interior_mesh_nodes": mesh_nodes,
		"collider_shapes": shapes_built,
		"interiors_ms": Time.get_ticks_msec() - t0,
		"cached": true,
	}


static func _make_window_lattice_mat() -> StandardMaterial3D:
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0.95, 0.88, 0.74, 1.0)
	sm.roughness = 0.45
	sm.emission_enabled = true
	sm.emission = Color(1.0, 0.86, 0.60)
	sm.emission_energy_multiplier = 0.72
	return sm


class QuadBuf extends RefCounted:
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var U := PackedVector2Array()
	var I := PackedInt32Array()

	func commit_mesh() -> ArrayMesh:
		if V.is_empty():
			return null
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = V
		arr[Mesh.ARRAY_NORMAL] = N
		arr[Mesh.ARRAY_TEX_UV] = U
		arr[Mesh.ARRAY_INDEX] = I
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		return am


static func _st_for(tools: Dictionary, key: String) -> QuadBuf:
	var existing: Variant = tools.get(key)
	if existing != null:
		return existing as QuadBuf
	var qb := QuadBuf.new()
	tools[key] = qb
	return qb


## Appends an indexed quad (a -> b -> c -> d) directly to `QuadBuf` with fast axis-aligned normal/UV shortcuts!
static func _add_quad(st: QuadBuf, xf: Transform3D, a: Vector3, b: Vector3, c: Vector3, d: Vector3, want_n_local: Vector3, uv_scale := 0.5) -> void:
	var wa := xf * a
	var wb := xf * b
	var wc := xf * c
	var wd := xf * d
	var wn: Vector3
	var ua0: Vector2
	var ub0: Vector2
	var uc0: Vector2
	var ud0: Vector2
	if want_n_local.y > 0.99:
		wn = Vector3.UP
		ua0 = Vector2(wa.x * uv_scale, wa.z * uv_scale)
		ub0 = Vector2(wb.x * uv_scale, wb.z * uv_scale)
		uc0 = Vector2(wc.x * uv_scale, wc.z * uv_scale)
		ud0 = Vector2(wd.x * uv_scale, wd.z * uv_scale)
	elif want_n_local.y < -0.99:
		wn = Vector3.DOWN
		ua0 = Vector2(wa.x * uv_scale, -wa.z * uv_scale)
		ub0 = Vector2(wb.x * uv_scale, -wb.z * uv_scale)
		uc0 = Vector2(wc.x * uv_scale, -wc.z * uv_scale)
		ud0 = Vector2(wd.x * uv_scale, -wd.z * uv_scale)
	elif want_n_local.y == 0.0:
		wn = xf.basis * want_n_local
		var ux := wn.z * uv_scale
		var uz := -wn.x * uv_scale
		var vy := -uv_scale
		ua0 = Vector2(wa.x * ux + wa.z * uz, wa.y * vy)
		ub0 = Vector2(wb.x * ux + wb.z * uz, wb.y * vy)
		uc0 = Vector2(wc.x * ux + wc.z * uz, wc.y * vy)
		ud0 = Vector2(wd.x * ux + wd.z * uz, wd.y * vy)
	else:
		wn = (xf.basis * want_n_local).normalized()
		var ua := Vector3.UP.cross(wn).normalized() if absf(wn.y) < 0.92 else (Vector3.RIGHT - wn * wn.x).normalized()
		var ub := wn.cross(ua)
		ua0 = Vector2(wa.dot(ua), -wa.dot(ub)) * uv_scale
		ub0 = Vector2(wb.dot(ua), -wb.dot(ub)) * uv_scale
		uc0 = Vector2(wc.dot(ua), -wc.dot(ub)) * uv_scale
		ud0 = Vector2(wd.dot(ua), -wd.dot(ub)) * uv_scale
	var base := st.V.size()
	st.V.append(wa)
	st.V.append(wb)
	st.V.append(wc)
	st.V.append(wd)
	st.N.append(wn)
	st.N.append(wn)
	st.N.append(wn)
	st.N.append(wn)
	st.U.append(ua0)
	st.U.append(ub0)
	st.U.append(uc0)
	st.U.append(ud0)
	if (wb - wa).cross(wc - wa).dot(wn) > 0.0:
		st.I.append(base)
		st.I.append(base + 2)
		st.I.append(base + 1)
		st.I.append(base)
		st.I.append(base + 3)
		st.I.append(base + 2)
	else:
		st.I.append(base)
		st.I.append(base + 1)
		st.I.append(base + 2)
		st.I.append(base)
		st.I.append(base + 2)
		st.I.append(base + 3)


static func _add_box_local(st: QuadBuf, xf: Transform3D, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, skip := "") -> void:
	if x1 - x0 < 0.004 or y1 - y0 < 0.004 or z1 - z0 < 0.004:
		return
	if not skip.contains("t"):
		_add_quad(st, xf, Vector3(x0, y1, z0), Vector3(x1, y1, z0), Vector3(x1, y1, z1), Vector3(x0, y1, z1), Vector3.UP)
	if not skip.contains("b"):
		_add_quad(st, xf, Vector3(x0, y0, z0), Vector3(x1, y0, z0), Vector3(x1, y0, z1), Vector3(x0, y0, z1), Vector3.DOWN)
	if not skip.contains("s"):
		_add_quad(st, xf, Vector3(x0, y0, z1), Vector3(x1, y0, z1), Vector3(x1, y1, z1), Vector3(x0, y1, z1), Vector3.BACK)
	if not skip.contains("n"):
		_add_quad(st, xf, Vector3(x0, y0, z0), Vector3(x1, y0, z0), Vector3(x1, y1, z0), Vector3(x0, y1, z0), Vector3.FORWARD)
	if not skip.contains("e"):
		_add_quad(st, xf, Vector3(x1, y0, z0), Vector3(x1, y1, z0), Vector3(x1, y1, z1), Vector3(x1, y0, z1), Vector3.RIGHT)
	if not skip.contains("w"):
		_add_quad(st, xf, Vector3(x0, y0, z0), Vector3(x0, y1, z0), Vector3(x0, y1, z1), Vector3(x0, y0, z1), Vector3.LEFT)


static func _push_col_box(cshapes: Array, _shape_pool: Dictionary, xf: Transform3D, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float) -> void:
	var sx := x1 - x0
	var sy := y1 - y0
	var sz := z1 - z0
	if sx < 0.05 or sy < 0.05 or sz < 0.05:
		return
	var key := Vector3i(maxi(50, roundi(sx * 50.0)) * 20, maxi(50, roundi(sy * 50.0)) * 20, maxi(50, roundi(sz * 50.0)) * 20)
	var mid := Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5)
	cshapes.append([key, xf * Transform3D(Basis.IDENTITY, mid)])


static func _emit_room_envelope_and_colliders(P: Dictionary, R: Dictionary, b_xf: Transform3D, tools: Dictionary, ctools: Dictionary, cshapes: Array, shape_pool: Dictionary) -> void:
	var bx: Array = R["box"]
	var x0 := float(bx[0])
	var y0 := float(bx[1])
	var z0 := float(bx[2])
	var x1 := float(bx[3])
	var y1 := float(bx[4])
	var z1 := float(bx[5])
	var rw := x1 - x0
	var rd := z1 - z0
	var rh := y1 - y0
	var role := str(R.get("role", "residential"))
	var wealth := str(R.get("wealth", "mid"))

	# Pick architectural finishes by room class & function (ZERO outdoor moss, ZERO cyan floor moats, ZERO floral stairs!)
	var floor_key := "wood_floor"
	var dado_key := "wainscot_panel"
	var dado_panelled := true
	var wall_key := "plaster_cream"
	var frieze_key := "kashi_teal"
	var ceil_key := "wood_floor"
	var beam_key := "smoked_beam"

	if role == "workshop":
		floor_key = "flagstone"
		dado_key = "stone_ashlar"
		dado_panelled = false
		wall_key = "plaster_ochre"
		frieze_key = "walnut_wood"
		ceil_key = "wood_floor"
		beam_key = "smoked_beam"
	elif role == "shop":
		var spec_s := str((R.get("cls", {}) as Dictionary).get("specialty", ""))
		var lux_shop := spec_s in ["silk_carpet_draper", "goldsmith_changer", "bookseller_scribe", "spice_tea_factor", "apothecary_perfumer"]
		floor_key = "marble_floor" if spec_s == "goldsmith_changer" else ("wood_floor" if lux_shop else "terracotta")
		dado_key = "wainscot_panel" if lux_shop else "stone_ashlar"
		dado_panelled = lux_shop
		wall_key = "plaster_cream" if lux_shop else "plaster_ochre"
		frieze_key = "kashi_cobalt" if lux_shop else "kashi_teal"
		ceil_key = "coffer_ceil" if lux_shop else "wood_floor"
		beam_key = "cedar_beam" if lux_shop else "smoked_beam"
	elif role == "tavern":
		var arch_t := str((R.get("cls", {}) as Dictionary).get("archetype", ""))
		var is_tea := arch_t.contains("teahouse") or arch_t.contains("wine_hall")
		floor_key = "wood_floor" if is_tea else "terracotta"
		dado_key = "kashi_dado" if is_tea else "wainscot_panel"
		dado_panelled = not is_tea
		wall_key = "plaster_cream" if is_tea else "plaster_ochre"
		frieze_key = "kashi_cobalt" if is_tea else "walnut_wood"
		ceil_key = "coffer_ceil" if is_tea else "wood_floor"
		beam_key = "cedar_beam" if is_tea else "smoked_beam"
	elif role in ["bath", "sacred", "civic"]:
		floor_key = "marble_floor"
		dado_key = "kashi_dado"
		dado_panelled = false
		wall_key = "plaster_cream"
		frieze_key = "gilt_trim"
		ceil_key = "coffer_ceil"
		beam_key = "cedar_beam"
	else:
		if wealth == "poor":
			floor_key = "rough_wood_floor"
			dado_key = "stone_ashlar"
			dado_panelled = false
			wall_key = "plaster_ochre"
			frieze_key = "plaster_rose"
			ceil_key = "rough_wood_floor"
			beam_key = "smoked_beam"
		elif wealth == "rich":
			var is_music := str((R.get("cls", {}) as Dictionary).get("persona", "")).contains("music") or (_hash_u32(str(P["id"]) + "|rd") % 2 == 0)
			floor_key = "marble_floor" if (str(R.get("sub_kind", "")) == "salon" and is_music) else "wood_floor"
			dado_key = "kashi_dado" if (str(R.get("sub_kind", "")) == "salon" and is_music) else "wainscot_panel"
			dado_panelled = (dado_key == "wainscot_panel")
			wall_key = "plaster_cream"
			frieze_key = "kashi_cobalt"
			ceil_key = "coffer_ceil"
			beam_key = "cedar_beam"
		else:
			floor_key = "wood_floor"
			dado_key = "wainscot_panel"
			dado_panelled = true
			wall_key = "plaster_cream" if (_hash_u32(str(P["id"]) + "|mw") % 2 == 0) else "plaster_ochre"
			frieze_key = "kashi_teal"
			ceil_key = "wood_floor"
			beam_key = "smoked_beam"

	var st_floor := _st_for(tools, floor_key)
	var st_stoop := _st_for(tools, "stone_ashlar")
	var st_wood := _st_for(tools, "walnut_wood")
	var st_dado := _st_for(tools, dado_key)
	var st_wall := _st_for(tools, wall_key)
	var st_frieze := _st_for(tools, frieze_key)
	var st_beam := _st_for(tools, beam_key)
	var st_win := _st_for(tools, "window_glow")
	var st_ceil := _st_for(ctools, ceil_key)

	# 1. Flush Full-Room Floor Slab (ZERO perimeter moats or stone edge gaps!) + General Left/Right Stairwell Opening & Open Top Landing!
	var sw: Dictionary = R.get("stair_well", {})
	if sw.is_empty():
		_add_quad(st_floor, b_xf, Vector3(x0 - 0.04, y0, z0 - 0.04), Vector3(x1 + 0.04, y0, z0 - 0.04), Vector3(x1 + 0.04, y0, z1 + 0.04), Vector3(x0 - 0.04, y0, z1 + 0.04), Vector3.UP)
		_push_col_box(cshapes, shape_pool, b_xf, x0 - 0.25, y0 - FLOOR_T, z0 - 0.25, x1 + 0.25, y0, z1 + 0.25)
	else:
		var sw_right := str(sw.get("side", "left")) == "right"
		var sw_x0_raw := float(sw["x0"])
		var sw_x1_raw := float(sw["x1"])
		var hx0 := (x0 - 0.04) if (sw_x0_raw - x0 < 0.25) else (sw_x0_raw - 0.06)
		var hx1 := (x1 + 0.04) if (x1 - sw_x1_raw < 0.25) else (sw_x1_raw + 0.06)
		var hz0 := clampf(float(sw["z0"]), z0 + 0.35, z1 - 0.65)
		var hz1 := clampf(float(sw["z1"]) + 0.06, hz0 + 0.40, z1 - 0.20)
		_emit_slab_with_hole(st_floor, cshapes, shape_pool, b_xf, x0 - 0.04, z0 - 0.04, x1 + 0.04, z1 + 0.04, hx0, hz0, hx1, hz1, y0, Vector3.UP, true, y0 - FLOOR_T, y0)
		# Airtight dark-walnut stairwell slab-edge fascia apron sealing floor thickness around opening!
		var guard_xs: Array = []
		if hx0 > x0 + 0.15:
			guard_xs.append(hx0)
		if hx1 < x1 - 0.15:
			guard_xs.append(hx1)
		if guard_xs.is_empty():
			guard_xs.append(hx0 if sw_right else hx1)
		for inner_x: float in guard_xs:
			_add_box_local(st_wood, b_xf, inner_x - 0.065, y0 - FLOOR_T - 0.16, hz0 - 0.06, inner_x + 0.065, y0 + 0.04, hz1 + 0.065, "")
			_add_box_local(st_wood, b_xf, inner_x - 0.065, y0, hz1 - 0.065, inner_x + 0.065, y0 + 1.04, hz1 + 0.065, "")
			_add_box_local(st_wood, b_xf, inner_x - 0.055, y0, hz0 - 0.055, inner_x + 0.055, y0 + 1.02, hz0 + 0.055, "")
			_add_box_local(st_wood, b_xf, inner_x - 0.045, y0 + 0.90, hz0, inner_x + 0.045, y0 + 0.97, hz1 + 0.045, "")
			_add_box_local(st_wood, b_xf, inner_x - 0.035, y0 + 0.07, hz0, inner_x + 0.035, y0 + 0.13, hz1 + 0.045, "")
			var bz_sp := hz0 + 0.24
			while bz_sp < hz1 - 0.16:
				_add_box_local(st_wood, b_xf, inner_x - 0.020, y0 + 0.13, bz_sp - 0.020, inner_x + 0.020, y0 + 0.90, bz_sp + 0.020, "tb")
				bz_sp += 0.28
			_push_col_box(cshapes, shape_pool, b_xf, inner_x - 0.06, y0, hz0, inner_x + 0.06, y0 + 1.0, hz1 + 0.06)
		_add_box_local(st_wood, b_xf, hx0 - 0.06, y0 - FLOOR_T - 0.16, hz1 - 0.065, hx1 + 0.065, y0 + 0.04, hz1 + 0.065, "")
		_add_box_local(st_wood, b_xf, hx0 - 0.06, y0 - FLOOR_T - 0.16, hz0 - 0.065, hx1 + 0.065, y0 + 0.04, hz0 + 0.065, "")
		var wall_end_x := (hx1 - 0.08) if sw_right else (hx0 + 0.08)
		_add_box_local(st_wood, b_xf, wall_end_x - 0.055, y0, hz1 - 0.055, wall_end_x + 0.055, y0 + 1.02, hz1 + 0.055, "")
		_add_box_local(st_wood, b_xf, hx0, y0 + 0.90, hz1 - 0.045, hx1, y0 + 0.97, hz1 + 0.045, "")
		_add_box_local(st_wood, b_xf, hx0, y0 + 0.07, hz1 - 0.035, hx1, y0 + 0.13, hz1 + 0.035, "")
		var bx_sp := hx0 + 0.24
		while bx_sp < hx1 - 0.16:
			_add_box_local(st_wood, b_xf, bx_sp - 0.020, y0 + 0.13, hz1 - 0.020, bx_sp + 0.020, y0 + 0.90, hz1 + 0.020, "tb")
			bx_sp += 0.28
		_push_col_box(cshapes, shape_pool, b_xf, hx0, y0, hz1 - 0.06, hx1, y0 + 1.0, hz1 + 0.06)

	# 4 corner dark-walnut architectural pilasters framing the room!
	for cx_p: float in [x0, x1 - 0.13]:
		for cz_p: float in [z0, z1 - 0.13]:
			_add_box_local(st_wood, b_xf, cx_p, y0, cz_p, cx_p + 0.13, y1, cz_p + 0.13, "tb")

	# Structural carved dark-walnut columns + stone plinths + corbel capitals in large commercial/tavern/workshop halls!
	for pil_v: Variant in (R.get("pillars", []) as Array):
		var pil: Vector2 = pil_v
		_add_box_local(st_stoop, b_xf, pil.x - 0.20, y0, pil.y - 0.20, pil.x + 0.20, y0 + 0.26, pil.y + 0.20, "b")
		_add_box_local(st_wood, b_xf, pil.x - 0.13, y0 + 0.26, pil.y - 0.13, pil.x + 0.13, y1 - 0.22, pil.y + 0.13, "tb")
		_add_box_local(st_wood, b_xf, pil.x - 0.36, y1 - 0.34, pil.y - 0.15, pil.x + 0.36, y1 - 0.18, pil.y + 0.15, "")
		_add_box_local(st_wood, b_xf, pil.x - 0.15, y1 - 0.34, pil.y - 0.36, pil.x + 0.15, y1 - 0.18, pil.y + 0.36, "")
		_push_col_box(cshapes, shape_pool, b_xf, pil.x - 0.18, y0, pil.y - 0.18, pil.x + 0.18, y1, pil.y + 0.18)

	# 2. Ceiling soffit (cutaway-tagged!) + Grounded Spandrel Walnut Staircase + Exposed Ceiling Beams!
	var sw_up: Dictionary = R.get("stair", {})
	if sw_up.is_empty():
		_add_quad(st_ceil, b_xf, Vector3(x0, y1, z0), Vector3(x1, y1, z0), Vector3(x1, y1, z1), Vector3(x0, y1, z1), Vector3.DOWN)
		_push_col_box(cshapes, shape_pool, b_xf, x0 - 0.2, y1, z0 - 0.2, x1 + 0.2, y1 + FLOOR_T, z1 + 0.2)
	else:
		var up_right := str(sw_up.get("side", "left")) == "right"
		var st_x0 := float(sw_up["x0"])
		var st_x1 := float(sw_up["x1"])
		var st_z0 := float(sw_up["z0"])
		var st_z1 := float(sw_up["z1"])
		var uhx0 := x0 if (st_x0 - x0 < 0.25) else (st_x0 - 0.06)
		var uhx1 := x1 if (x1 - st_x1 < 0.25) else (st_x1 + 0.06)
		var uhz0 := clampf(st_z0, z0 + 0.35, z1 - 0.65)
		var uhz1 := clampf(st_z1 + 0.06, uhz0 + 0.40, z1 - 0.20)
		_emit_slab_with_hole(st_ceil, cshapes, shape_pool, b_xf, x0, z0, x1, z1, uhx0, uhz0, uhx1, uhz1, y1, Vector3.DOWN, true, y1, y1 + FLOOR_T)
		for u_in_x: float in ([uhx0, uhx1] if (uhx0 > x0 + 0.15 and uhx1 < x1 - 0.15) else [uhx0 if up_right else uhx1]):
			_add_box_local(st_wood, b_xf, u_in_x - 0.06, y1 - 0.18, uhz0 - 0.06, u_in_x + 0.06, y1 + FLOOR_T + 0.06, uhz1 + 0.06, "t")
		_add_box_local(st_wood, b_xf, uhx0, y1 - 0.18, uhz1 - 0.06, uhx1, y1 + FLOOR_T + 0.06, uhz1 + 0.06, "t")
		_add_box_local(st_wood, b_xf, uhx0, y1 - 0.18, uhz0 - 0.06, uhx1, y1 + FLOOR_T + 0.06, uhz0 + 0.06, "t")
		var st_dado_h := minf(1.06, rh * 0.32)
		_emit_grounded_walnut_staircase(st_wood, st_dado, st_wall, cshapes, shape_pool, b_xf, x0, x1, y0, y1, st_dado_h, st_x0, st_x1, st_z0, st_z1, up_right)

	var beam_step := clampf(rd / float(maxi(3, roundi(rd / 1.85))), 1.45, 2.25)
	var bz_cur := z0 + beam_step * 0.65
	while bz_cur < z1 - 0.45:
		if sw_up.is_empty() or bz_cur > float(sw_up["z1"]) + 0.15 or bz_cur < float(sw_up["z0"]) - 0.15:
			_add_box_local(st_beam, b_xf, x0, y1 - 0.22, bz_cur - 0.09, x1, y1, bz_cur + 0.09, "tew")
		bz_cur += beam_step

	# 3. Four Inward-Facing Walls (Skirting Baseboard, Stile-and-Rail Wainscot, Plaster Wall, Cornice Frieze, 3D Recessed Windows & Doorways!)
	var doors: Array = R.get("doors", [])
	var dado_h := minf(1.06, rh * 0.32)
	var frieze_y0 := y1 - 0.30

	var wall_specs := [
		["front", x0, x1, z1, true, Vector3.FORWARD, 1.0],
		["back", x0, x1, z0, true, Vector3.BACK, -1.0],
		["left", z0, z1, x0, false, Vector3.RIGHT, -1.0],
		["right", z0, z1, x1, false, Vector3.LEFT, 1.0],
	]

	for ws: Array in wall_specs:
		var wname := str(ws[0])
		var u_min := float(ws[1])
		var u_max := float(ws[2])
		var fixed_c := float(ws[3])
		var is_z := bool(ws[4])
		var in_n: Vector3 = ws[5]
		var out_sgn := float(ws[6])

		var wdoors: Array = []
		for d_v: Variant in doors:
			var dd: Dictionary = d_v
			if str(dd.get("wall", "")) == wname:
				wdoors.append(dd)
		wdoors.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["x"]) < float(b["x"]))

		var spans: Array = []
		var cur_u := u_min
		for dd: Dictionary in wdoors:
			var d_cx := float(dd["x"])
			var d_hw := float(dd["w"]) * 0.5
			var du0 := clampf(d_cx - d_hw, u_min, u_max)
			var du1 := clampf(d_cx + d_hw, u_min, u_max)
			if du0 > cur_u + 0.04:
				spans.append([cur_u, du0])
			var dh := minf(float(dd.get("h", 2.4)), rh - 0.25)
			var dy_top := y0 + dh
			if y1 > dy_top + 0.05:
				_emit_wall_band(st_wall, b_xf, du0, du1, dy_top, minf(frieze_y0, y1), fixed_c, is_z, in_n)
				if y1 > frieze_y0:
					_emit_wall_band(st_frieze, b_xf, du0, du1, maxf(dy_top, frieze_y0), y1, fixed_c, is_z, in_n)
				if not bool(dd.get("internal", false)) or wname in ["back", "left"]:
					_push_wall_collider(cshapes, shape_pool, b_xf, du0, du1, dy_top, y1, fixed_c, is_z, out_sgn)
			if not bool(dd.get("internal", false)):
				_emit_exterior_door_reveal(st_wood, b_xf, du0, du1, y0, dy_top, fixed_c, is_z, out_sgn)
				# Extend floor threshold seamlessly into exterior doorway reveal!
				if is_z:
					_add_quad(st_floor, b_xf, Vector3(du0, y0, minf(fixed_c, fixed_c + out_sgn * 0.34)), Vector3(du1, y0, minf(fixed_c, fixed_c + out_sgn * 0.34)), Vector3(du1, y0, maxf(fixed_c, fixed_c + out_sgn * 0.34)), Vector3(du0, y0, maxf(fixed_c, fixed_c + out_sgn * 0.34)), Vector3.UP)
				else:
					_add_quad(st_floor, b_xf, Vector3(minf(fixed_c, fixed_c + out_sgn * 0.34), y0, du0), Vector3(maxf(fixed_c, fixed_c + out_sgn * 0.34), y0, du0), Vector3(maxf(fixed_c, fixed_c + out_sgn * 0.34), y0, du1), Vector3(minf(fixed_c, fixed_c + out_sgn * 0.34), y0, du1), Vector3.UP)
				if bool(dd.get("counter", false)):
					_push_wall_collider(cshapes, shape_pool, b_xf, du0, du1, y0, y0 + 1.05, fixed_c, is_z, out_sgn)
				else:
					_emit_exterior_stoop(st_stoop, cshapes, shape_pool, b_xf, du0 - 0.18, du1 + 0.18, y0, float(dd.get("ground_drop", 0.20)), fixed_c, is_z, out_sgn)
			else:
				_emit_internal_doorframe(st_wood, b_xf, du0, du1, y0, dy_top, fixed_c, is_z)
				# Bridge partition floor threshold so zero white floor gap ever shows between adjoining rooms!
				if is_z:
					_add_quad(st_floor, b_xf, Vector3(du0 - 0.08, y0 + 0.001, fixed_c - 0.24), Vector3(du1 + 0.08, y0 + 0.001, fixed_c - 0.24), Vector3(du1 + 0.08, y0 + 0.001, fixed_c + 0.24), Vector3(du0 - 0.08, y0 + 0.001, fixed_c + 0.24), Vector3.UP)
				else:
					_add_quad(st_floor, b_xf, Vector3(fixed_c - 0.24, y0 + 0.001, du0 - 0.08), Vector3(fixed_c + 0.24, y0 + 0.001, du0 - 0.08), Vector3(fixed_c + 0.24, y0 + 0.001, du1 + 0.08), Vector3(fixed_c - 0.24, y0 + 0.001, du1 + 0.08), Vector3.UP)
			cur_u = maxf(cur_u, du1)
		if u_max > cur_u + 0.04:
			spans.append([cur_u, u_max])

		var win_dict: Dictionary = R.get("windows", {})
		var w_list: Array = win_dict.get(wname, []) as Array

		for sp_u: Array in spans:
			var sa := float(sp_u[0])
			var sb := float(sp_u[1])
			_emit_wall_band(st_dado, b_xf, sa, sb, y0 + 0.10, y0 + dado_h, fixed_c, is_z, in_n)
			_emit_skirting_and_stiles(st_wood, b_xf, sa, sb, y0, y0 + dado_h, fixed_c, is_z, in_n, dado_panelled)
			_emit_dado_rail(st_wood, b_xf, sa, sb, y0 + dado_h, fixed_c, is_z, in_n)
			_emit_wall_with_recessed_windows(st_wall, st_wood, st_win, b_xf, sa, sb, y0 + dado_h, frieze_y0, rh, dado_h, fixed_c, is_z, in_n, w_list)
			_emit_wall_band(st_frieze, b_xf, sa, sb, frieze_y0, y1, fixed_c, is_z, in_n)
			_push_wall_collider(cshapes, shape_pool, b_xf, sa, sb, y0, y1, fixed_c, is_z, out_sgn)


static func _emit_slab_with_hole(st: QuadBuf, cshapes: Array, shape_pool: Dictionary, b_xf: Transform3D, x0: float, z0: float, x1: float, z1: float, hx0: float, hz0: float, hx1: float, hz1: float, y_s: float, nrm: Vector3, make_col: bool, col_y0: float, col_y1: float) -> void:
	var cx0 := clampf(hx0, x0, x1)
	var cx1 := clampf(hx1, x0, x1)
	var cz0 := clampf(hz0, z0, z1)
	var cz1 := clampf(hz1, z0, z1)
	var strips := [
		[x0, z0, cx0, z1],
		[cx1, z0, x1, z1],
		[cx0, z0, cx1, cz0],
		[cx0, cz1, cx1, z1],
	]
	for sp: Array in strips:
		var sx0 := float(sp[0])
		var sz0 := float(sp[1])
		var sx1 := float(sp[2])
		var sz1 := float(sp[3])
		if sx1 - sx0 > 0.03 and sz1 - sz0 > 0.03:
			_add_quad(st, b_xf, Vector3(sx0, y_s, sz0), Vector3(sx1, y_s, sz0), Vector3(sx1, y_s, sz1), Vector3(sx0, y_s, sz1), nrm)
			if make_col:
				_push_col_box(cshapes, shape_pool, b_xf, sx0, col_y0, sz0, sx1, col_y1, sz1)


static func _emit_grounded_walnut_staircase(st_wood: QuadBuf, st_dado: QuadBuf, st_wall: QuadBuf, cshapes: Array, shape_pool: Dictionary, b_xf: Transform3D, room_x0: float, room_x1: float, y0: float, y1: float, dado_h: float, st_x0: float, st_x1: float, st_z0: float, st_z1: float, on_right := false) -> void:
	var rise_tot := (y1 - y0) + FLOOR_T
	var n_steps := maxi(10, roundi(rise_tot / 0.195))
	var wx0 := minf(room_x0, st_x0) if (st_x0 - room_x0 < 0.25) else st_x0
	var wx1 := maxf(room_x1, st_x1) if (room_x1 - st_x1 < 0.25) else st_x1
	var sp_x := (st_x0 + 0.035) if on_right else (st_x1 - 0.035)
	var in_nrm := Vector3.LEFT if on_right else Vector3.RIGHT
	var t_dado := clampf(1.0 - dado_h / maxf(0.5, rise_tot), 0.08, 0.92)
	var z_dado_hit := lerpf(st_z0, st_z1, t_dado)
	# 1. Seamless Triangular Under-Stair Spandrel Wall + Solid Top Landing Platform (`[st_z0 - 1.15 .. st_z0]` -> no floating top tread!)
	_add_quad(st_dado, b_xf, Vector3(sp_x, y0 + 0.10, st_z0), Vector3(sp_x, y0 + 0.10, z_dado_hit), Vector3(sp_x, y0 + dado_h, z_dado_hit), Vector3(sp_x, y0 + dado_h, st_z0), in_nrm)
	_add_quad(st_dado, b_xf, Vector3(sp_x, y0 + 0.10, z_dado_hit), Vector3(sp_x, y0 + 0.10, st_z1 - 0.08), Vector3(sp_x, y0 + 0.14, st_z1 - 0.08), Vector3(sp_x, y0 + dado_h, z_dado_hit), in_nrm)
	_add_box_local(st_wood, b_xf, sp_x - 0.015, y0, st_z0, sp_x + 0.015, y0 + 0.11, st_z1 - 0.06, "b")
	_add_box_local(st_wood, b_xf, sp_x - 0.020, y0 + dado_h - 0.030, st_z0, sp_x + 0.020, y0 + dado_h + 0.030, z_dado_hit, "")
	_add_quad(st_wall, b_xf, Vector3(sp_x, y0 + dado_h, st_z0), Vector3(sp_x, y0 + dado_h, z_dado_hit), Vector3(sp_x, y0 + dado_h + 0.02, z_dado_hit), Vector3(sp_x, y0 + rise_tot - 0.08, st_z0), in_nrm)
	_add_box_local(st_wall, b_xf, wx0, y0, st_z0 - 0.04, wx1, y0 + rise_tot, st_z0 + 0.04, "tb")

	# 2. True Diagonal Sloped Outer & Inner Dark-Walnut Stringer Beams!
	var str_drop := 0.24
	for sx_pair: Array in [[st_x1 - 0.055, st_x1 + 0.02], [st_x0 - 0.02, st_x0 + 0.055]]:
		var sxa := float(sx_pair[0])
		var sxb := float(sx_pair[1])
		var p_b0 := Vector3(sxb, y0, st_z1)
		var p_t0 := Vector3(sxb, y0 + rise_tot, st_z0)
		var p_t1 := Vector3(sxb, maxf(y0, y0 + rise_tot - str_drop), st_z0)
		var p_b1 := Vector3(sxb, y0, maxf(st_z0, st_z1 - 0.28))
		_add_quad(st_wood, b_xf, p_t1, p_b1, p_b0, p_t0, Vector3.RIGHT)
		_add_quad(st_wood, b_xf, Vector3(sxa, p_t0.y, p_t0.z), Vector3(sxa, p_b0.y, p_b0.z), Vector3(sxa, p_b1.y, p_b1.z), Vector3(sxa, p_t1.y, p_t1.z), Vector3.LEFT)
		_add_quad(st_wood, b_xf, Vector3(sxa, p_t0.y, p_t0.z), p_t0, p_b0, Vector3(sxa, p_b0.y, p_b0.z), Vector3(0.0, 0.7, 0.7))

	# 3. Closed Satin-Walnut Risers + Overhanging Bullnose Dark-Walnut Treads + Walkable Step Colliders
	for si in range(n_steps):
		var t0_s := float(si) / float(n_steps)
		var t1_s := float(si + 1) / float(n_steps)
		var sy_a := y0 + t0_s * rise_tot
		var sy_b := y0 + t1_s * rise_tot
		var sz_a := lerpf(st_z1, st_z0, t0_s)
		var sz_b := lerpf(st_z1, st_z0, t1_s)
		var z_lo := minf(sz_a, sz_b)
		var z_hi := maxf(sz_a, sz_b)
		_add_box_local(st_wood, b_xf, wx0 + 0.02, sy_a, z_lo, wx1 - 0.02, sy_b - 0.038, z_hi, "bt")
		_add_box_local(st_wood, b_xf, wx0 - (0.025 if on_right else 0.0), sy_b - 0.040, z_lo, wx1 + (0.0 if on_right else 0.025), sy_b, z_hi + 0.034, "")
		_push_col_box(cshapes, shape_pool, b_xf, wx0, y0, z_lo, wx1, sy_b, z_hi)

	# 4. Prominent Chamfered Bottom & Top Newel Posts + Crisp Balusters + Wide Sloped Handrail on Room-Facing Side!
	var nw_x0 := (st_x0 - 0.035) if on_right else (st_x1 - 0.095)
	var nw_x1 := (st_x0 + 0.095) if on_right else (st_x1 + 0.035)
	_add_box_local(st_wood, b_xf, nw_x0, y0, st_z1 - 0.065, nw_x1, y0 + 1.06, st_z1 + 0.065, "")
	_add_box_local(st_wood, b_xf, nw_x0 - 0.016, y0 + 1.06, st_z1 - 0.080, nw_x1 + 0.016, y0 + 1.13, st_z1 + 0.080, "")
	_add_box_local(st_wood, b_xf, nw_x0, y0 + rise_tot - 0.25, st_z0 - 0.065, nw_x1, y0 + rise_tot + 1.02, st_z0 + 0.065, "")
	_add_box_local(st_wood, b_xf, nw_x0 - 0.016, y0 + rise_tot + 1.02, st_z0 - 0.080, nw_x1 + 0.016, y0 + rise_tot + 1.09, st_z0 + 0.080, "")

	var rail_h := 0.90
	var bal_x0 := (st_x0 + 0.008) if on_right else (st_x1 - 0.056)
	var bal_x1 := (st_x0 + 0.056) if on_right else (st_x1 - 0.008)
	for bi in range(1, n_steps, 2):
		var tb := float(bi) / float(n_steps)
		var by_base := y0 + tb * rise_tot - 0.02
		var by_top := y0 + tb * rise_tot + rail_h - 0.03
		var bzc := lerpf(st_z1, st_z0, tb)
		_add_box_local(st_wood, b_xf, bal_x0, by_base, bzc - 0.026, bal_x1, by_top, bzc + 0.026, "tb")

	var rx0 := (st_x0 - 0.030) if on_right else (st_x1 - 0.085)
	var rx1 := (st_x0 + 0.085) if on_right else (st_x1 + 0.030)
	var ry_b0 := y0 + rail_h - 0.042
	var ry_b1 := y0 + rail_h + 0.042
	var ry_t0 := y0 + rise_tot + rail_h - 0.042
	var ry_t1 := y0 + rise_tot + rail_h + 0.042
	_add_quad(st_wood, b_xf, Vector3(rx0, ry_t1, st_z0), Vector3(rx1, ry_t1, st_z0), Vector3(rx1, ry_b1, st_z1), Vector3(rx0, ry_b1, st_z1), Vector3(0.0, 0.85, 0.52))
	_add_quad(st_wood, b_xf, Vector3(rx0, ry_b0, st_z1), Vector3(rx1, ry_b0, st_z1), Vector3(rx1, ry_t0, st_z0), Vector3(rx0, ry_t0, st_z0), Vector3(0.0, -0.85, -0.52))
	_add_quad(st_wood, b_xf, Vector3(rx1, ry_t0, st_z0), Vector3(rx1, ry_b0, st_z1), Vector3(rx1, ry_b1, st_z1), Vector3(rx1, ry_t1, st_z0), Vector3.RIGHT)
	_add_quad(st_wood, b_xf, Vector3(rx0, ry_b0, st_z1), Vector3(rx0, ry_t0, st_z0), Vector3(rx0, ry_t1, st_z0), Vector3(rx0, ry_b1, st_z1), Vector3.LEFT)


static func _emit_skirting_and_stiles(st_wood: QuadBuf, xf: Transform3D, u0: float, u1: float, y0: float, y_dado: float, fixed_c: float, is_z: bool, in_n: Vector3, add_stiles: bool) -> void:
	if u1 - u0 < 0.05:
		return
	var sk_p := 0.026
	if is_z:
		var z_s := fixed_c + in_n.z * sk_p
		_add_box_local(st_wood, xf, u0, y0, minf(fixed_c, z_s), u1, y0 + 0.11, maxf(fixed_c, z_s), "b")
		if add_stiles and u1 - u0 >= 0.85:
			var n_pan := maxi(1, roundi((u1 - u0) / 1.40))
			for pi in range(n_pan + 1):
				var su := lerpf(u0 + 0.04, u1 - 0.04, float(pi) / float(n_pan))
				var z_st := fixed_c + in_n.z * 0.018
				_add_box_local(st_wood, xf, su - 0.035, y0 + 0.11, minf(fixed_c, z_st), su + 0.035, y_dado - 0.03, maxf(fixed_c, z_st), "tb")
	else:
		var x_s := fixed_c + in_n.x * sk_p
		_add_box_local(st_wood, xf, minf(fixed_c, x_s), y0, u0, maxf(fixed_c, x_s), y0 + 0.11, u1, "b")
		if add_stiles and u1 - u0 >= 0.85:
			var n_pan2 := maxi(1, roundi((u1 - u0) / 1.40))
			for pi2 in range(n_pan2 + 1):
				var su2 := lerpf(u0 + 0.04, u1 - 0.04, float(pi2) / float(n_pan2))
				var x_st := fixed_c + in_n.x * 0.018
				_add_box_local(st_wood, xf, minf(fixed_c, x_st), y0 + 0.11, su2 - 0.035, maxf(fixed_c, x_st), y_dado - 0.03, su2 + 0.035, "tb")


static func _emit_wall_with_recessed_windows(st_wall: QuadBuf, st_wood: QuadBuf, st_win: QuadBuf, xf: Transform3D, sa: float, sb: float, y_bot: float, y_top: float, rh: float, dado_h: float, fixed_c: float, is_z: bool, in_n: Vector3, w_list: Array) -> void:
	var wy0 := (y_bot - dado_h) + maxf(dado_h + 0.16, 1.20)
	var wh := minf(1.32, rh - dado_h - 0.62)
	var wy1 := minf(y_top - 0.08, wy0 + wh)
	var ww := 0.46
	var wins: Array = []
	if wy1 - wy0 >= 0.55:
		for wv: Variant in w_list:
			var wu := float(wv)
			if wu - ww >= sa + 0.22 and wu + ww <= sb - 0.22:
				wins.append(wu)
	wins.sort()
	if wins.is_empty():
		_emit_wall_band(st_wall, xf, sa, sb, y_bot, y_top, fixed_c, is_z, in_n)
		return

	# Cut actual openings in the plaster wall band so every window is genuinely recessed 0.16 m into the masonry!
	var cur := sa
	for wu: float in wins:
		var wa := wu - ww
		var wb := wu + ww
		if wa > cur + 0.01:
			_emit_wall_band(st_wall, xf, cur, wa, y_bot, y_top, fixed_c, is_z, in_n)
		if wy0 > y_bot + 0.01:
			_emit_wall_band(st_wall, xf, wa, wb, y_bot, wy0, fixed_c, is_z, in_n)
		if y_top > wy1 + 0.01:
			_emit_wall_band(st_wall, xf, wa, wb, wy1, y_top, fixed_c, is_z, in_n)
		_emit_recessed_window_embrasure(st_wall, st_wood, st_win, xf, wu, ww, wy0, wy1 - wy0, fixed_c, is_z, in_n)
		cur = wb
	if sb > cur + 0.01:
		_emit_wall_band(st_wall, xf, cur, sb, y_bot, y_top, fixed_c, is_z, in_n)


static func _emit_wall_band(st: QuadBuf, xf: Transform3D, u0: float, u1: float, ya: float, yb: float, fixed_c: float, is_z: bool, in_n: Vector3) -> void:
	if u1 - u0 < 0.01 or yb - ya < 0.01:
		return
	if is_z:
		_add_quad(st, xf, Vector3(u0, ya, fixed_c), Vector3(u1, ya, fixed_c), Vector3(u1, yb, fixed_c), Vector3(u0, yb, fixed_c), in_n)
	else:
		_add_quad(st, xf, Vector3(fixed_c, ya, u0), Vector3(fixed_c, ya, u1), Vector3(fixed_c, yb, u1), Vector3(fixed_c, yb, u0), in_n)


static func _emit_dado_rail(st: QuadBuf, xf: Transform3D, u0: float, u1: float, y_rail: float, fixed_c: float, is_z: bool, in_n: Vector3) -> void:
	var pr := 0.036
	if is_z:
		var z_a := fixed_c + in_n.z * pr
		_add_box_local(st, xf, u0, y_rail - 0.032, minf(fixed_c, z_a), u1, y_rail + 0.032, maxf(fixed_c, z_a), "")
	else:
		var x_a := fixed_c + in_n.x * pr
		_add_box_local(st, xf, minf(fixed_c, x_a), y_rail - 0.032, u0, maxf(fixed_c, x_a), y_rail + 0.032, u1, "")


static func _emit_recessed_window_embrasure(st_wall: QuadBuf, st_frame: QuadBuf, st_pane: QuadBuf, xf: Transform3D, u_c: float, ww: float, wy0: float, wh: float, fixed_c: float, is_z: bool, in_n: Vector3) -> void:
	# 0.16 m deep recessed embrasure + projecting walnut sill + panjara lattice mullions + 38°-open interior shutters!
	var rec := 0.16
	var pr := 0.045
	var sill_pr := 0.095
	var sh_w := 0.22
	var sh_in := 0.14   # sin(38°) * 0.22
	var sh_al := 0.17   # cos(38°) * 0.22

	if is_z:
		var z_back := fixed_c - in_n.z * rec
		var z_mid := fixed_c - in_n.z * (rec * 0.55)
		var z_f := fixed_c + in_n.z * pr
		var z_sill := fixed_c + in_n.z * sill_pr
		var z_sh := fixed_c + in_n.z * (pr + sh_in)
		# Plaster reveal jambs & soffit inside the 0.16 m masonry recess
		_add_quad(st_wall, xf, Vector3(u_c - ww, wy0, fixed_c), Vector3(u_c - ww, wy0, z_back), Vector3(u_c - ww, wy0 + wh, z_back), Vector3(u_c - ww, wy0 + wh, fixed_c), Vector3.RIGHT)
		_add_quad(st_wall, xf, Vector3(u_c + ww, wy0, z_back), Vector3(u_c + ww, wy0, fixed_c), Vector3(u_c + ww, wy0 + wh, fixed_c), Vector3(u_c + ww, wy0 + wh, z_back), Vector3.LEFT)
		_add_quad(st_wall, xf, Vector3(u_c - ww, wy0 + wh, fixed_c), Vector3(u_c + ww, wy0 + wh, fixed_c), Vector3(u_c + ww, wy0 + wh, z_back), Vector3(u_c - ww, wy0 + wh, z_back), Vector3.DOWN)
		# Sunlit pane deep inside the recess
		_add_quad(st_pane, xf, Vector3(u_c - ww, wy0, z_back), Vector3(u_c + ww, wy0, z_back), Vector3(u_c + ww, wy0 + wh, z_back), Vector3(u_c - ww, wy0 + wh, z_back), in_n)
		# Projecting walnut bottom sill + outer casing + panjara mullions inside recess
		_add_box_local(st_frame, xf, u_c - ww - 0.10, wy0 - 0.055, minf(z_back, z_sill), u_c + ww + 0.10, wy0 + 0.01, maxf(z_back, z_sill), "")
		_add_box_local(st_frame, xf, u_c - ww - 0.08, wy0 + wh, minf(fixed_c, z_f + in_n.z * 0.02), u_c + ww + 0.08, wy0 + wh + 0.085, maxf(fixed_c, z_f + in_n.z * 0.02), "")
		_add_box_local(st_frame, xf, u_c - ww - 0.075, wy0, minf(fixed_c, z_f), u_c - ww, wy0 + wh, maxf(fixed_c, z_f), "")
		_add_box_local(st_frame, xf, u_c + ww, wy0, minf(fixed_c, z_f), u_c + ww + 0.075, wy0 + wh, maxf(fixed_c, z_f), "")
		for mu: float in [-ww * 0.36, 0.0, ww * 0.36]:
			_add_box_local(st_frame, xf, u_c + mu - 0.018, wy0, minf(z_back, z_mid), u_c + mu + 0.018, wy0 + wh, maxf(z_back, z_mid), "tb")
		for ty_f: float in [0.34, 0.68]:
			_add_box_local(st_frame, xf, u_c - ww, wy0 + wh * ty_f - 0.016, minf(z_back, z_mid), u_c + ww, wy0 + wh * ty_f + 0.016, maxf(z_back, z_mid), "ew")
		# Twin angled open paneled dark-walnut interior shutters!
		_add_quad(st_frame, xf, Vector3(u_c - ww - 0.02, wy0 + 0.02, z_f), Vector3(u_c - ww - 0.02 - sh_al, wy0 + 0.02, z_sh), Vector3(u_c - ww - 0.02 - sh_al, wy0 + wh - 0.02, z_sh), Vector3(u_c - ww - 0.02, wy0 + wh - 0.02, z_f), (in_n + Vector3.RIGHT * 0.6).normalized())
		_add_quad(st_frame, xf, Vector3(u_c - ww - 0.02 - sh_al, wy0 + 0.02, z_sh), Vector3(u_c - ww - 0.02, wy0 + 0.02, z_f), Vector3(u_c - ww - 0.02, wy0 + wh - 0.02, z_f), Vector3(u_c - ww - 0.02 - sh_al, wy0 + wh - 0.02, z_sh), (-in_n - Vector3.RIGHT * 0.6).normalized())
		_add_quad(st_frame, xf, Vector3(u_c + ww + 0.02, wy0 + 0.02, z_f), Vector3(u_c + ww + 0.02 + sh_al, wy0 + 0.02, z_sh), Vector3(u_c + ww + 0.02 + sh_al, wy0 + wh - 0.02, z_sh), Vector3(u_c + ww + 0.02, wy0 + wh - 0.02, z_f), (in_n + Vector3.LEFT * 0.6).normalized())
		_add_quad(st_frame, xf, Vector3(u_c + ww + 0.02 + sh_al, wy0 + 0.02, z_sh), Vector3(u_c + ww + 0.02, wy0 + 0.02, z_f), Vector3(u_c + ww + 0.02, wy0 + wh - 0.02, z_f), Vector3(u_c + ww + 0.02 + sh_al, wy0 + wh - 0.02, z_sh), (-in_n - Vector3.LEFT * 0.6).normalized())
	else:
		var x_back := fixed_c - in_n.x * rec
		var x_mid := fixed_c - in_n.x * (rec * 0.55)
		var x_f := fixed_c + in_n.x * pr
		var x_sill := fixed_c + in_n.x * sill_pr
		var x_sh := fixed_c + in_n.x * (pr + sh_in)
		_add_quad(st_wall, xf, Vector3(fixed_c, wy0, u_c - ww), Vector3(x_back, wy0, u_c - ww), Vector3(x_back, wy0 + wh, u_c - ww), Vector3(fixed_c, wy0 + wh, u_c - ww), Vector3.BACK)
		_add_quad(st_wall, xf, Vector3(x_back, wy0, u_c + ww), Vector3(fixed_c, wy0, u_c + ww), Vector3(fixed_c, wy0 + wh, u_c + ww), Vector3(x_back, wy0 + wh, u_c + ww), Vector3.FORWARD)
		_add_quad(st_wall, xf, Vector3(fixed_c, wy0 + wh, u_c - ww), Vector3(fixed_c, wy0 + wh, u_c + ww), Vector3(x_back, wy0 + wh, u_c + ww), Vector3(x_back, wy0 + wh, u_c - ww), Vector3.DOWN)
		_add_quad(st_pane, xf, Vector3(x_back, wy0, u_c - ww), Vector3(x_back, wy0, u_c + ww), Vector3(x_back, wy0 + wh, u_c + ww), Vector3(x_back, wy0 + wh, u_c - ww), in_n)
		_add_box_local(st_frame, xf, minf(x_back, x_sill), wy0 - 0.055, u_c - ww - 0.10, maxf(x_back, x_sill), wy0 + 0.01, u_c + ww + 0.10, "")
		_add_box_local(st_frame, xf, minf(fixed_c, x_f + in_n.x * 0.02), wy0 + wh, u_c - ww - 0.08, maxf(fixed_c, x_f + in_n.x * 0.02), wy0 + wh + 0.085, u_c + ww + 0.08, "")
		_add_box_local(st_frame, xf, minf(fixed_c, x_f), wy0, u_c - ww - 0.075, maxf(fixed_c, x_f), wy0 + wh, u_c - ww, "")
		_add_box_local(st_frame, xf, minf(fixed_c, x_f), wy0, u_c + ww, maxf(fixed_c, x_f), wy0 + wh, u_c + ww + 0.075, "")
		for mu2: float in [-ww * 0.36, 0.0, ww * 0.36]:
			_add_box_local(st_frame, xf, minf(x_back, x_mid), wy0, u_c + mu2 - 0.018, maxf(x_back, x_mid), wy0 + wh, u_c + mu2 + 0.018, "tb")
		for ty_f2: float in [0.34, 0.68]:
			_add_box_local(st_frame, xf, minf(x_back, x_mid), wy0 + wh * ty_f2 - 0.016, u_c - ww, maxf(x_back, x_mid), wy0 + wh * ty_f2 + 0.016, u_c + ww, "ns")
		_add_quad(st_frame, xf, Vector3(x_f, wy0 + 0.02, u_c - ww - 0.02), Vector3(x_sh, wy0 + 0.02, u_c - ww - 0.02 - sh_al), Vector3(x_sh, wy0 + wh - 0.02, u_c - ww - 0.02 - sh_al), Vector3(x_f, wy0 + wh - 0.02, u_c - ww - 0.02), (in_n + Vector3.BACK * 0.6).normalized())
		_add_quad(st_frame, xf, Vector3(x_sh, wy0 + 0.02, u_c - ww - 0.02 - sh_al), Vector3(x_f, wy0 + 0.02, u_c - ww - 0.02), Vector3(x_f, wy0 + wh - 0.02, u_c - ww - 0.02), Vector3(x_sh, wy0 + wh - 0.02, u_c - ww - 0.02 - sh_al), (-in_n - Vector3.BACK * 0.6).normalized())
		_add_quad(st_frame, xf, Vector3(x_f, wy0 + 0.02, u_c + ww + 0.02), Vector3(x_sh, wy0 + 0.02, u_c + ww + 0.02 + sh_al), Vector3(x_sh, wy0 + wh - 0.02, u_c + ww + 0.02 + sh_al), Vector3(x_f, wy0 + wh - 0.02, u_c + ww + 0.02), (in_n + Vector3.FORWARD * 0.6).normalized())
		_add_quad(st_frame, xf, Vector3(x_sh, wy0 + 0.02, u_c + ww + 0.02 + sh_al), Vector3(x_f, wy0 + 0.02, u_c + ww + 0.02), Vector3(x_f, wy0 + wh - 0.02, u_c + ww + 0.02), Vector3(x_sh, wy0 + wh - 0.02, u_c + ww + 0.02 + sh_al), (-in_n - Vector3.FORWARD * 0.6).normalized())


static func _emit_exterior_door_reveal(st: QuadBuf, xf: Transform3D, u0: float, u1: float, y0: float, y_top: float, fixed_c: float, is_z: bool, out_sgn: float) -> void:
	var c_in := fixed_c - out_sgn * 0.06
	var c_out := fixed_c + out_sgn * (WALL_T + 0.24)
	if is_z:
		_add_box_local(st, xf, u0 - 0.10, y0, minf(c_in, c_out), u0, y_top + 0.10, maxf(c_in, c_out), "b")
		_add_box_local(st, xf, u1, y0, minf(c_in, c_out), u1 + 0.10, y_top + 0.10, maxf(c_in, c_out), "b")
		_add_box_local(st, xf, u0 - 0.12, y_top, minf(c_in, c_out), u1 + 0.12, y_top + 0.12, maxf(c_in, c_out), "")
	else:
		_add_box_local(st, xf, minf(c_in, c_out), y0, u0 - 0.10, maxf(c_in, c_out), y_top + 0.10, u0, "b")
		_add_box_local(st, xf, minf(c_in, c_out), y0, u1, maxf(c_in, c_out), y_top + 0.10, u1 + 0.10, "b")
		_add_box_local(st, xf, minf(c_in, c_out), y_top, u0 - 0.12, maxf(c_in, c_out), y_top + 0.12, u1 + 0.12, "")


static func _emit_internal_doorframe(st: QuadBuf, xf: Transform3D, u0: float, u1: float, y0: float, y_top: float, fixed_c: float, is_z: bool) -> void:
	if is_z:
		_add_box_local(st, xf, u0 - 0.08, y0, fixed_c - 0.22, u0, y_top + 0.08, fixed_c + 0.22, "")
		_add_box_local(st, xf, u1, y0, fixed_c - 0.22, u1 + 0.08, y_top + 0.08, fixed_c + 0.22, "")
		_add_box_local(st, xf, u0 - 0.08, y_top, fixed_c - 0.22, u1 + 0.08, y_top + 0.10, fixed_c + 0.22, "")
	else:
		_add_box_local(st, xf, fixed_c - 0.22, y0, u0 - 0.08, fixed_c + 0.22, y_top + 0.08, u0, "")
		_add_box_local(st, xf, fixed_c - 0.22, y0, u1, fixed_c + 0.22, y_top + 0.08, u1 + 0.08, "")
		_add_box_local(st, xf, fixed_c - 0.22, y_top, u0 - 0.08, fixed_c + 0.22, y_top + 0.10, u1 + 0.08, "")


static func _emit_exterior_stoop(st: QuadBuf, cshapes: Array, shape_pool: Dictionary, xf: Transform3D, u0: float, u1: float, y_sill: float, drop: float, fixed_c: float, is_z: bool, out_sgn: float) -> void:
	var n_steps := clampi(ceili(maxf(0.18, drop) / 0.22), 1, 7)
	var tread := 0.34
	for i in range(n_steps):
		var sy_top := y_sill - float(i) * (maxf(0.18, drop) / float(n_steps))
		var sy_bot := y_sill - maxf(0.24, drop) - 0.35
		var d_a := fixed_c + out_sgn * (0.02 + float(i) * tread)
		var d_b := fixed_c + out_sgn * (0.42 + float(i + 1) * tread)
		if is_z:
			_add_box_local(st, xf, u0, sy_bot, minf(d_a, d_b), u1, sy_top, maxf(d_a, d_b), "b")
			_push_col_box(cshapes, shape_pool, xf, u0, sy_bot, minf(d_a, d_b), u1, sy_top, maxf(d_a, d_b))
		else:
			_add_box_local(st, xf, minf(d_a, d_b), sy_bot, u0, maxf(d_a, d_b), sy_top, u1, "b")
			_push_col_box(cshapes, shape_pool, xf, minf(d_a, d_b), sy_bot, u0, maxf(d_a, d_b), sy_top, u1)


static func _push_wall_collider(cshapes: Array, shape_pool: Dictionary, xf: Transform3D, u0: float, u1: float, ya: float, yb: float, fixed_c: float, is_z: bool, out_sgn: float) -> void:
	var c_a := fixed_c
	var c_b := fixed_c + out_sgn * WALL_T
	if is_z:
		_push_col_box(cshapes, shape_pool, xf, u0, ya, minf(c_a, c_b), u1, yb, maxf(c_a, c_b))
	else:
		_push_col_box(cshapes, shape_pool, xf, minf(c_a, c_b), ya, u0, maxf(c_a, c_b), yb, u1)
