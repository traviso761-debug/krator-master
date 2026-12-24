# Biome Testbed Geological Landform, Outcrop, Talus Scree & Glacial Serac Pass (`godot/krator/biome_testbed_landforms.gd`).
# Places watertight, outward-wound geological formations with buried plinths (-0.55*H) and 4-corner slope seating on
# `catch_bowl_rock.gdshader` (+ crystalline glacial serac material for Copper Glacier) across both the core station box
# and mid-distance `far_terrain` (out to 1,100 m) so horizons and foregrounds read with crisp geological character.
extends Node3D

const ROCK_SHADER := preload("res://shaders/catch_bowl_rock.gdshader")
const KRand := preload("res://tests/rand/krand.gd")
const SamplerScript := preload("res://krator/biome_testbed_sampler.gd")

const OUTCROP_SHAPES := ["boulder", "basalt_column", "hoodoo", "mesa_rib", "breccia_crag", "karst_spire", "gills_pipe", "sinter_bench", "ice_serac"]

var sampler: RefCounted
## the station's boulders on the owner's rock packs (krator/rocks; the rock placement research, phase A): the same placement,
## seating by the meshes' own low points, the rock surface with the instance signal. Off by default (the icosphere boulders
## and their counts stay as they were); KRATOR_KTP_ROCKS=1, or set before the node enters the tree
var ktp_rocks := OS.get_environment("KRATOR_KTP_ROCKS") == "1"
var _ktp_keys: Array = []     # [mmi key, "set/rock", mirror]
const KTP_VARIANTS := 6
var _proto_ready := false
var _mmis := {}        # key -> MultiMeshInstance3D
var _mats := {}        # family key -> Material
var landform_counts := {"outcrops": 0, "boulders": 0, "far_outcrops": 0, "total": 0}
## the KTP boulders' instance buffers as last written (the audit reads these: a headless run's MultiMesh keeps no transforms)
var ktp_buffers := {}


func _ready() -> void:
	KratorGroundLayers.ensure_s4()
	_ensure_prototypes()


func bind(smp: RefCounted, center_pos: Vector3) -> void:
	_ensure_prototypes()
	sampler = smp
	rebuild_for_station(center_pos)


func _clear_all() -> void:
	for k: String in _mmis:
		var mmi: MultiMeshInstance3D = _mmis[k]
		if mmi != null and mmi.multimesh != null:
			mmi.multimesh.instance_count = 0
			mmi.visible = false
	landform_counts = {"outcrops": 0, "boulders": 0, "far_outcrops": 0, "total": 0}


static func _near_mvg_landmark(bid: String, sid: String, wx: float, wz: float) -> bool:
	if bid == "godthrone":
		if sid == "blood" and Vector2(wx - 8044.0, wz - 7315.0).length() < 64.0:
			return true
		if sid == "summit" and Vector2(wx - (-15595.0), wz - 15368.0).length() < 46.0:
			return true
	elif bid == "copperglacier":
		if sid == "snout" and Vector2(wx - 1662.0, wz - (-68.0)).length() < 68.0:
			return true
	elif bid == "firebliss":
		if sid == "mons" and Vector2(wx - 455.0, wz - 1198.0).length() < 58.0:
			return true
		if sid == "glen" and Vector2(wx - (-25.0), wz - 28.0).length() < 52.0:
			return true
	return false


static func _near_lb_landmark(sid: String, wx: float, wz: float) -> bool:
	if sid == "gate" and Vector2(wx, wz).length() < 355.0:
		return true
	if sid == "mesas" and Vector2(wx + 685.0, wz - 250.0).length() < 78.0:
		return true
	return false


static func _near_tb_landmark(bid: String, sid: String, wx: float, wz: float) -> bool:
	if bid == "loom-chasms":
		if sid == "loom" and Vector2(wx - 982.0, wz - (-22.0)).length() < 36.0:
			return true
		if sid == "cradle" and Vector2(wx - (-725.0), wz - 720.0).length() < 110.0:
			return true
		if sid == "spindle-fan" and (Vector2(wx - (-56.0), wz - (-18.0)).length() < 86.0 or Vector2(wx - 94.0, wz - (-20.0)).length() < 28.0):
			return true
		if sid == "monocline" and (Vector2(wx - (-415.0), wz - (-110.0)).length() < 68.0 or Vector2(wx - (-328.0), wz - (-142.0)).length() < 24.0):
			return true
		if sid == "whiteloom" and (Vector2(wx - (-615.0), wz - (-575.0)).length() < 52.0 or Vector2(wx - (-695.0), wz - (-645.0)).length() < 56.0):
			return true
	elif bid == "siphon-pits":
		if sid == "arete" and absf(wz) < 22.0:
			return true
		if sid == "pitfloor" and (Vector2(wx - 236.0, wz - (-192.0)).length() < 42.0 or Vector2(wx - 184.0, wz - (-152.0)).length() < 24.0):
			return true
		if sid == "terraces" and Vector2(wx - 185.0, wz - 115.0).length() < 115.0:
			return true
		if sid == "polynya" and Vector2(wx - 565.0, wz - (-48.0)).length() < 110.0:
			return true
		if sid == "scarp" and Vector2(wx - (-585.0), wz - (-185.0)).length() < 46.0:
			return true
		if sid == "gjar-siphon-hinge" and (Vector2(wx - (-96.0), wz - (-82.0)).length() < 64.0 or Vector2(wx - (-26.0), wz - 12.0).length() < 22.0):
			return true
	elif bid == "slabfields":
		if sid == "foot" and (Vector2(wx - 138.0, wz - 438.0).length() < 28.0 or Vector2(wx - 196.0, wz - 505.0).length() < 30.0):
			return true
		if sid == "leaner" and Vector2(wx - (-952.0), wz - (-422.0)).length() < 46.0:
			return true
		if sid == "halves" and Vector2(wx - 335.0, wz - 435.0).length() < 56.0:
			return true
		if sid == "siphon-breach" and (Vector2(wx - (-152.0), wz - 32.0).length() < 92.0 or Vector2(wx - 10.0, wz - (-152.0)).length() < 64.0):
			return true
		if sid == "warp-head" and Vector2(wx - (-130.0), wz - 15.0).length() < 120.0:
			return true
		if sid == "relay-corridor" and (Vector2(wx - (-84.0), wz - 28.0).length() < 95.0 or Vector2(wx - 28.0, wz - (-72.0)).length() < 26.0):
			return true
	elif bid == "ebadlands":
		if sid == "tundra" and wx > 872.0:
			return true
		if sid == "canyons" and Vector2(wx - 266.0, wz - 58.0).length() < 44.0:
			return true
	return false


static func _near_ctb_landmark(bid: String, sid: String, wx: float, wz: float) -> bool:
	if bid == "seouterwall":
		if sid == "babalhawa" and wx > -38.0 and wx < 28.0 and wz > -18.0 and wz < 56.0:
			return true
		if sid == "jadecrest" and Vector2(wx - 180.0, wz - (-555.0)).length() < 34.0:
			return true
		if sid == "ambertarn" and Vector2(wx - 228.0, wz - (-236.0)).length() < 32.0:
			return true
		if sid == "gatetarn" and Vector2(wx - (-342.0), wz - (-284.0)).length() < 28.0:
			return true
		if sid == "coppertarn" and Vector2(wx - 204.0, wz - (-396.0)).length() < 28.0:
			return true
	elif bid == "stalker-gate":
		if sid == "defiles" and absf(wx - 10.0) < 34.0 and absf(wz - (-21.0)) < 18.0:
			return true
		if sid == "gatehouse" and Vector2(wx - 35.0, wz - 27.0).length() < 28.0:
			return true
		if sid == "vapora" and Vector2(wx - (-116.0), wz - 74.0).length() < 32.0:
			return true
	elif bid == "catch":
		if sid == "kolli" and Vector2(wx - 310.0, wz - 2020.0).length() < 78.0:
			return true
		if sid == "arfwai" and Vector2(wx - (-636.0), wz - (-1398.0)).length() < 42.0:
			return true
		if sid == "stair" and (Vector2(wx - 96.0, wz - 12.0).length() < 72.0 or Vector2(wx - 320.0, wz - (-742.0)).length() < 34.0):
			return true
		if sid == "bitta" and Vector2(wx - 62.0, wz - 730.0).length() < 38.0:
			return true
		if sid == "lasso" and Vector2(wx - (-358.0), wz - (-1950.0)).length() < 46.0:
			return true
	elif bid == "bowl-sedesert":
		if sid == "jabal-solta" and Vector2(wx - (-676.0), wz - 358.0).length() < 44.0:
			return true
		if sid == "mantis" and Vector2(wx - (-1128.0), wz - 702.0).length() < 86.0:
			return true
		if sid == "oasis" and Vector2(wx - 590.0, wz - 86.0).length() < 34.0:
			return true
		if sid == "parabola-apron" and Vector2(wx - (-700.0), wz - (-280.0)).length() < 36.0:
			return true
	elif bid == "rheolith":
		if sid == "throat" and Vector2(wx, wz).length() < 44.0:
			return true
	return false


func rebuild_for_station(center_pos: Vector3) -> void:
	_clear_all()
	if sampler == null:
		return

	var bid: String = str(sampler.get("biome_id"))
	var sid: String = str(sampler.get("station_id")) if sampler.get("station_id") != null else ""
	var lkind: String = str(sampler.get("landform_kind"))
	var cbox_v: Variant = sampler.get("core_box")
	var cbox: Vector4 = cbox_v as Vector4 if cbox_v is Vector4 else Vector4(-240.0, -240.0, 240.0, 240.0)
	var is_xa := (bid == "xanadu")
	var is_ov := (bid == "opalvalley")
	var is_gh := (bid == "godshearth")
	var is_mvg := (bid in ["godthrone", "copperglacier", "firebliss"] and OS.get_environment("KRATOR_MVG_PASS") != "0")
	var is_gv := (bid == "galvanic" and OS.get_environment("KRATOR_GV_PASS") != "0")
	var is_lb := (bid == "labyrinth" and OS.get_environment("KRATOR_LB_PASS") != "0")
	var is_ae := (bid in ["ebadlands", "eastabyss", "bowl-sedesert"] and OS.get_environment("KRATOR_AE_PASS") != "0")
	var is_tb := (bid in ["loom-chasms", "siphon-pits", "slabfields"] and OS.get_environment("KRATOR_TB_PASS") != "0") or is_ae
	var is_rs := ((bid in ["geyser", "k-guilin", "northern-hyperjungle", "nwbay", "ringisles", "savage-hyperjungle", "swbay", "throne"] and OS.get_environment("KRATOR_RS_PASS") != "0") or (bid in ["nhighlands", "nwlowlands", "shighlands", "swhighlands", "swlowlands"] and OS.get_environment("KRATOR_HL_PASS") != "0") or (bid == "korona" and OS.get_environment("KRATOR_KR_PASS") != "0") or (bid == "clivobredos" and OS.get_environment("KRATOR_CB_PASS") != "0"))
	var ov_vein_mode := 0.0
	if is_ov:
		ov_vein_mode = 2.0 if sid in ["lowerbed", "riftmouth"] else 1.0
	elif is_gh:
		ov_vein_mode = 3.0
	elif is_mvg:
		if bid == "godthrone":
			ov_vein_mode = 4.0
		elif bid == "copperglacier":
			ov_vein_mode = 5.0
		elif bid == "firebliss":
			ov_vein_mode = 6.0
	for mk: String in ["frac", "strata", "karst"]:
		if _mats.has(mk) and _mats[mk] is ShaderMaterial:
			(_mats[mk] as ShaderMaterial).set_shader_parameter("opal_vein_mode", ov_vein_mode)
	if not _ktp_keys.is_empty():
		_ktp_look(bid, lkind)
	var bufs := {}
	for k: String in _mmis:
		bufs[k] = PackedFloat32Array()

	var n_outcrops := 0
	var n_boulders := 0
	var n_far_outcrops := 0
	# a sampler may tune the outcrops (godot/guari/gu_sampler.gd: the megabreccia's clasts, blocky and sparse): outcrop_density,
	# outcrop_height, outcrop_width, multipliers; the testbed's sampler takes outcrop_density from the station (default 1), a sampler without one keeps 1
	var od: Variant = sampler.get("outcrop_density")
	var oh: Variant = sampler.get("outcrop_height")
	var ow: Variant = sampler.get("outcrop_width")
	var o_dens: float = float(od) if od != null else 1.0
	var o_h: float = float(oh) if oh != null else 1.0
	var o_w: float = float(ow) if ow != null else 1.0

	# 1. Major & Medium Landform Outcrops (18..980 m from station center — adds foreground crags + mid-ground horizon relief!)
	var out_step := 34.0
	var out_r := 920.0
	var oi0 := int(floor((center_pos.x - out_r) / out_step))
	var oi1 := int(ceil((center_pos.x + out_r) / out_step))
	var oj0 := int(floor((center_pos.z - out_r) / out_step))
	var oj1 := int(ceil((center_pos.z + out_r) / out_step))

	for j: int in range(oj0, oj1 + 1):
		for i: int in range(oi0, oi1 + 1):
			var wx := (float(i) + (SamplerScript.hash01(i, j, 2011) - 0.5) * 0.82) * out_step
			var wz := (float(j) + (SamplerScript.hash01(i, j, 2053) - 0.5) * 0.82) * out_step
			var dist := Vector2(wx - center_pos.x, wz - center_pos.z).length()
			var min_out_d := 34.0 if is_xa else 16.0
			if dist < min_out_d or dist > out_r:
				continue
			# `xanadu/gills` & `godthrone/gills` export authentic White/Red Gills chimneys inside `core_box`; only extend onto `far_terrain`
			if (is_xa or (is_mvg and bid == "godthrone")) and lkind == "gills":
				if wx > cbox.x - 12.0 and wx < cbox.z + 12.0 and wz > cbox.y - 12.0 and wz < cbox.w + 12.0:
					continue
			if is_mvg and _near_mvg_landmark(bid, sid, wx, wz):
				continue
			if is_lb and _near_lb_landmark(sid, wx, wz):
				continue
			if is_tb and _near_tb_landmark(bid, sid, wx, wz):
				continue
			if _near_ctb_landmark(bid, sid, wx, wz):
				continue
			if (is_rs or is_ae) and wx > cbox.x - 16.0 and wx < cbox.z + 16.0 and wz > cbox.y - 16.0 and wz < cbox.w + 16.0:
				continue
			if is_gv and ((sid == "deep" and dist < 95.0) or (sid == "strand" and dist < 68.0)):
				continue
			var gh: float = float(sampler.call("terrain_h", wx, wz))
			var wh: float = float(sampler.call("water_h", wx, wz))
			if wh > gh + 0.15:
				continue
			var sl: float = float(sampler.call("slope", wx, wz))
			if sl > 0.72:
				continue
			var ridge_n := SamplerScript.vnoise2(wx * 0.016, wz * 0.016, 2099)
			# Prefer slope breaks, ridges, steep bluffs, and mid-ground framing while keeping flat core interiors open
			var p_out := 0.11 + 0.34 * sl + 0.14 * smoothstep(0.52, 0.85, ridge_n)
			if is_xa:
				# Group Xanadu karst outcrops into coherent ridge & bluff ribs instead of uniform open-slope dots
				p_out = (0.04 + 0.30 * sl) * smoothstep(0.54, 0.86, ridge_n)
				if dist > 220.0 and ridge_n < 0.58:
					continue
			elif is_ov:
				# Keep Prism Glacier ice tongue & snowy calving apron completely clean of tall spike cones
				if sid == "glacier" and wx > -358.0 and absf(wz) < 342.0:
					continue
				else:
					if sl < 0.13:
						continue
					p_out = (0.06 + 0.36 * sl) * smoothstep(0.46, 0.82, ridge_n)
					if dist > 260.0 and ridge_n < 0.54:
						continue
			elif is_gh:
				# Keep flat beaches, sinter aprons, and terrace flanks free of tall rectangular hoodoo pillars; place low tabular obsidian/sinter benches on slope breaks
				if sl < 0.14 or sl > 0.44:
					continue
				p_out = (0.05 + 0.30 * sl) * smoothstep(0.50, 0.84, ridge_n)
				if dist > 250.0 and ridge_n < 0.56:
					continue
			elif is_mvg or is_gv or is_lb or is_tb:
				# Prevent tall tombstone/wedding-cake pillars on flat lava shields, crater floors, outwash plains & meadows!
				if sl < 0.14 and ridge_n < 0.70:
					continue
				p_out = (0.06 + 0.38 * sl) * smoothstep(0.46, 0.82, ridge_n)
				if dist > 260.0 and ridge_n < 0.52:
					continue
			elif dist > 250.0:
				p_out *= 1.35 # Enrich far_terrain transition zone
			p_out *= o_dens
			if SamplerScript.hash01(i, j, 2137) > p_out:
				continue

			var gcol_lin: Color = sampler.call("ground_color_linear", wx, wz)
			var gcol_srgb := gcol_lin.linear_to_srgb()
			var on_snow_ice := gcol_srgb.b > 0.54 and gcol_srgb.r > 0.46
			var u_sz := SamplerScript.hash01(i, j, 2179)
			var yaw := SamplerScript.hash01(i, j, 2213) * TAU
			var key := _pick_outcrop_key(bid, lkind, SamplerScript.hash01(i, j, 2251))
			if is_xa:
				if lkind == "gills":
					key = "gills_pipe"
				elif key == "karst_spire" and not (sid == "cloud" or (ridge_n > 0.70 and sl > 0.18 and sl <= 0.36)):
					key = "mesa_rib"
			elif is_ov:
				if sid == "glacier" and wx > -358.0 and absf(wz) < 342.0:
					key = "ice_serac"
				else:
					key = "sinter_bench" if SamplerScript.hash01(i, j, 2267) < 0.52 else "mesa_rib"
			elif is_gh:
				key = "sinter_bench" if SamplerScript.hash01(i, j, 2267) < 0.64 else "mesa_rib"
			elif is_mvg:
				if bid == "copperglacier":
					if on_snow_ice and SamplerScript.hash01(i, j, 2267) < 0.58:
						key = "ice_serac"
					else:
						key = "mesa_rib" if sl < 0.28 or SamplerScript.hash01(i, j, 2269) < 0.58 else "breccia_crag"
				elif bid == "firebliss":
					key = "mesa_rib" if sl < 0.28 or SamplerScript.hash01(i, j, 2267) < 0.62 else ("basalt_column" if SamplerScript.hash01(i, j, 2269) < 0.45 else "breccia_crag")
				else: # godthrone
					key = "mesa_rib" if sl < 0.28 or SamplerScript.hash01(i, j, 2267) < 0.60 else ("breccia_crag" if sid == "rim" or SamplerScript.hash01(i, j, 2269) < 0.55 else "basalt_column")
			elif is_gv or is_lb or is_tb:
				key = "mesa_rib" if sl < 0.30 or SamplerScript.hash01(i, j, 2267) < 0.68 else ("basalt_column" if ((is_lb or is_tb) and SamplerScript.hash01(i, j, 2269) < 0.55) else "breccia_crag")
			elif bid == "riftrim" and sid in ["barrens", "pass"]:
				key = "mesa_rib"
			# Keep tall pointed spires on ridge crests, shoulders & valley benches; steep gorge walls take horizontal strata ledges
			if sl > 0.36 and key in ["karst_spire", "hoodoo"]:
				key = "mesa_rib"
			var sxz := lerpf(2.8, 7.6, u_sz) * (1.35 if dist > 260.0 else 1.0) * o_w
			var sy := lerpf(3.4, 12.5, u_sz) * (1.45 if dist > 260.0 else 1.0) * o_h
			if key in ["sinter_bench", "mesa_rib"]:
				sxz *= (1.55 if (is_mvg or is_gv) else 1.45)
				sy *= (0.36 if (is_gh or is_mvg or is_gv) else (0.42 if (is_xa or is_ov) else 0.52))
			elif key == "ice_serac":
				sxz *= (1.32 if is_mvg else 0.82)
				sy *= (0.48 if is_mvg else 0.56)
			elif is_mvg and key in ["breccia_crag", "basalt_column"]:
				sxz *= 1.12
				sy *= 0.66
			elif key in ["hoodoo", "karst_spire", "gills_pipe", "basalt_column"]:
				sxz *= 0.72
				sy *= 1.22

			# 4-point perimeter check + deep slope embedment on steep valley walls
			var min_h := _min_perimeter_h(sampler, wx, wz, sxz * 0.42, gh)
			if gh - min_h > sy * 0.78:
				continue
			var snrm: Vector3 = sampler.call("terrain_normal", wx, wz, 2.2)
			var embed_k := 0.44 if (is_xa or is_mvg) else 0.28
			var embed_xz := Vector3(-snrm.x, 0.0, -snrm.z) * (sxz * embed_k * smoothstep(0.22, 0.62, sl))
			var up_tilt := Vector3.UP if (is_xa and key == "mesa_rib") else (Vector3(snrm.x * 0.38, 1.0, snrm.z * 0.38).normalized() if (is_mvg and key == "ice_serac") else Vector3(snrm.x * 0.22, 1.0, snrm.z * 0.22).normalized())
			var rcol := _rock_color_srgb(bid, lkind, key, gcol_srgb, SamplerScript.hash01(i, j, 2293))
			var seat_drop := (sy * 0.24) if key == "ice_serac" else 0.18
			var custom := Color(gcol_srgb.r, gcol_srgb.g, gcol_srgb.b, min_h)
			_append_rock_inst(bufs[key], up_tilt, yaw, sxz, sy, Vector3(wx + embed_xz.x, lerpf(min_h, gh, 0.35) - seat_drop, wz + embed_xz.z), rcol, custom)
			n_outcrops += 1

	# 1B. Steep-Slope Cliff Buttresses, Stepped Rock Ribs & Escarpment Crags (6..310 m — gives steep valley walls true 3D relief!)
	var c_step := 11.5
	var c_rad := 310.0
	var ci0 := int(floor((center_pos.x - c_rad) / c_step))
	var ci1 := int(ceil((center_pos.x + c_rad) / c_step))
	var cj0 := int(floor((center_pos.z - c_rad) / c_step))
	var cj1 := int(ceil((center_pos.z + c_rad) / c_step))

	for j: int in range(cj0, cj1 + 1):
		for i: int in range(ci0, ci1 + 1):
			if (is_xa or (is_mvg and bid == "godthrone")) and lkind == "gills":
				continue
			var wx := (float(i) + (SamplerScript.hash01(i, j, 2711) - 0.5) * 0.86) * c_step
			var wz := (float(j) + (SamplerScript.hash01(i, j, 2753) - 0.5) * 0.86) * c_step
			var dist_c := Vector2(wx - center_pos.x, wz - center_pos.z).length()
			var min_cd := 34.0 if is_xa else 5.0
			if dist_c < min_cd or dist_c > c_rad:
				continue
			if is_ov and sid == "glacier" and wx > -358.0 and absf(wz) < 342.0:
				continue
			if is_mvg and _near_mvg_landmark(bid, sid, wx, wz):
				continue
			if is_lb and _near_lb_landmark(sid, wx, wz):
				continue
			if is_tb and _near_tb_landmark(bid, sid, wx, wz):
				continue
			if _near_ctb_landmark(bid, sid, wx, wz):
				continue
			if (is_rs or is_ae) and wx > cbox.x - 16.0 and wx < cbox.z + 16.0 and wz > cbox.y - 16.0 and wz < cbox.w + 16.0:
				continue
			var gh_c: float = float(sampler.call("terrain_h", wx, wz))
			var wh_c: float = float(sampler.call("water_h", wx, wz))
			if wh_c > gh_c - 0.25:
				continue
			var sl_c: float = float(sampler.call("slope", wx, wz))
			var min_sl_c := 0.17 if is_ov else (0.22 if is_mvg else 0.26)
			if sl_c < min_sl_c or sl_c > 0.94:
				continue
			var band_n := SamplerScript.vnoise2(wx * 0.045 + gh_c * 0.03, wz * 0.045 - gh_c * 0.02, 2797)
			var p_cliff := smoothstep(min_sl_c, min_sl_c + 0.26, sl_c) * (0.38 + 0.52 * band_n)
			if is_xa:
				p_cliff = smoothstep(0.32, 0.58, sl_c) * smoothstep(0.52, 0.86, band_n) * 0.42
			elif is_gh:
				p_cliff = smoothstep(0.34, 0.62, sl_c) * smoothstep(0.54, 0.86, band_n) * 0.36
			if SamplerScript.hash01(i, j, 2833) > p_cliff:
				continue
			var cg_lin: Color = sampler.call("ground_color_linear", wx, wz)
			var cg_srgb := cg_lin.linear_to_srgb()
			var c_on_snow := cg_srgb.b > 0.54 and cg_srgb.r > 0.46
			var cnrm: Vector3 = sampler.call("terrain_normal", wx, wz, 2.0)
			var strike_yaw := atan2(cnrm.x, cnrm.z) + PI * 0.5 + (SamplerScript.hash01(i, j, 2879) - 0.5) * 0.55
			var u_csz := SamplerScript.hash01(i, j, 2909)
			var r_ck := SamplerScript.hash01(i, j, 2953)
			var ckey := "mesa_rib" if (is_xa or is_gh or is_gv or (is_mvg and r_ck < 0.64) or (is_ov and r_ck < 0.62) or r_ck < 0.46) else (("sinter_bench" if is_ov else "breccia_crag") if r_ck < 0.86 else _pick_outcrop_key(bid, lkind, r_ck))
			if bid == "copperglacier":
				ckey = "ice_serac" if (c_on_snow and r_ck > 0.52) else ("mesa_rib" if r_ck < 0.65 else "breccia_crag")
			var csxz := lerpf(2.6, 6.8, u_csz)
			var csy := lerpf(2.2, 6.4, SamplerScript.hash01(i, j, 2999))
			if ckey in ["mesa_rib", "sinter_bench"]:
				csxz *= 1.35
				csy *= (0.34 if (is_xa or is_gh) else (0.44 if (is_mvg or is_gv) else (0.46 if is_ov else 0.62)))
			elif ckey == "ice_serac":
				csxz *= 1.25
				csy *= 0.48
			# Seat deep into the cliff face along -cnrm.xz so back half anchors inside rock and front ledge juts out cleanly!
			var into_wall := Vector3(-cnrm.x, 0.0, -cnrm.z)
			if into_wall.length_squared() > 1e-4:
				into_wall = into_wall.normalized()
			var wall_embed := 0.58 if (is_xa or is_gh) else (0.48 if (is_ov or is_mvg) else 0.34)
			var seat_pos := Vector3(wx, gh_c - csy * (0.12 if is_xa else 0.28), wz) + into_wall * (csxz * wall_embed)
			var lean_up := Vector3.UP if (is_xa or is_ov) else Vector3(cnrm.x * 0.32, 1.0, cnrm.z * 0.32).normalized()
			var crcol := _rock_color_srgb(bid, lkind, ckey, cg_srgb, SamplerScript.hash01(i, j, 3037))
			var ccustom := Color(cg_srgb.r, cg_srgb.g, cg_srgb.b, gh_c - csy * 0.35)
			_append_rock_inst(bufs[ckey], lean_up, strike_yaw, csxz, csy, seat_pos, crcol, ccustom)
			n_outcrops += 1

	# 2. Foreground Talus / Scree / Moraine Boulders (4..190 m around station center — grounds cliffs, shores & slopes!)
	var b_step := 7.2
	var b_rad := 185.0
	var bi0 := int(floor((center_pos.x - b_rad) / b_step))
	var bi1 := int(ceil((center_pos.x + b_rad) / b_step))
	var bj0 := int(floor((center_pos.z - b_rad) / b_step))
	var bj1 := int(ceil((center_pos.z + b_rad) / b_step))

	for j: int in range(bj0, bj1 + 1):
		for i: int in range(bi0, bi1 + 1):
			var wx := (float(i) + (SamplerScript.hash01(i, j, 2339) - 0.5) * 0.88) * b_step
			var wz := (float(j) + (SamplerScript.hash01(i, j, 2381) - 0.5) * 0.88) * b_step
			var dist2 := (wx - center_pos.x) * (wx - center_pos.x) + (wz - center_pos.z) * (wz - center_pos.z)
			if dist2 < 16.0 or dist2 > b_rad * b_rad:
				continue
			if is_ov and sid == "glacier" and wx > -358.0 and absf(wz) < 340.0:
				continue
			if is_mvg and _near_mvg_landmark(bid, sid, wx, wz):
				continue
			if is_lb and _near_lb_landmark(sid, wx, wz):
				continue
			if is_tb and _near_tb_landmark(bid, sid, wx, wz):
				continue
			if _near_ctb_landmark(bid, sid, wx, wz):
				continue
			if (is_rs or is_ae) and wx > cbox.x - 16.0 and wx < cbox.z + 16.0 and wz > cbox.y - 16.0 and wz < cbox.w + 16.0:
				continue
			var gh: float = float(sampler.call("terrain_h", wx, wz))
			var wh: float = float(sampler.call("water_h", wx, wz))
			if wh > gh + 0.08:
				continue
			var sl: float = float(sampler.call("slope", wx, wz))
			if sl > 0.78:
				continue
			var moist: float = float(sampler.call("shore_moisture", wx, wz))
			var cl_n := SamplerScript.vnoise2(wx * 0.065, wz * 0.065, 2423)
			# Concentrate talus boulders near slope toes, steep scree chutes, rocky patches, and river/lake boulder bars
			var p_b := (0.06 + 0.56 * sl + 0.22 * moist) * smoothstep(0.34, 0.74, cl_n)
			if is_xa:
				p_b = (0.03 + 0.42 * sl + 0.22 * moist) * smoothstep(0.48, 0.82, cl_n)
			elif bid in ["copperglacier", "godthrone", "firebliss", "galvanic", "throne", "rheolith", "eastabyss", "seouterwall", "stalker-gate", "ebadlands"]:
				p_b *= 1.65
			elif bid == "ringisles":
				p_b *= 1.25
			elif is_ov:
				p_b *= 1.40
			if SamplerScript.hash01(i, j, 2467) > p_b:
				continue

			var u_b := SamplerScript.hash01(i, j, 2503)
			var sxz := lerpf(0.55, 2.45, u_b * u_b)
			var sy := sxz * lerpf(0.54, 0.96, SamplerScript.hash01(i, j, 2543))
			var min_h := _min_perimeter_h(sampler, wx, wz, sxz * 0.36, gh)
			var nrm: Vector3 = sampler.call("terrain_normal", wx, wz, 1.5)
			var into_b := Vector3(-nrm.x, 0.0, -nrm.z) * (sxz * 0.25 * smoothstep(0.24, 0.65, sl))
			nrm = Vector3(nrm.x * 0.55, 1.0, nrm.z * 0.55).normalized()
			var yaw := SamplerScript.hash01(i, j, 2579) * TAU
			var gcol_lin: Color = sampler.call("ground_color_linear", wx, wz)
			var gcol_srgb := gcol_lin.linear_to_srgb()
			var b_on_snow := gcol_srgb.b > 0.54 and gcol_srgb.r > 0.46
			var bkey := "ice_serac" if (bid == "copperglacier" and b_on_snow and SamplerScript.hash01(i, j, 2609) < 0.32) else "boulder"
			if bkey == "ice_serac":
				sy *= 0.62
			var rcol := _rock_color_srgb(bid, lkind, bkey, gcol_srgb, SamplerScript.hash01(i, j, 2647))
			if bkey == "boulder" and not _ktp_keys.is_empty():
				var kv: Array = _ktp_keys[int(SamplerScript.hash01(i, j, 2671) * _ktp_keys.size()) % _ktp_keys.size()]
				_append_ktp_boulder(bufs[kv[0]], str(kv[1]), bool(kv[2]), Vector2(wx + into_b.x, wz + into_b.z), nrm, yaw, sxz, sy, sl, rcol, gcol_lin, SamplerScript.hash01(i, j, 2689))
				n_boulders += 1
				continue
			var seat_y := lerpf(min_h, gh, smoothstep(0.30, 0.70, sl) * 0.55) - (sy * 0.24 if bkey == "ice_serac" else 0.08)
			var custom := Color(gcol_srgb.r, gcol_srgb.g, gcol_srgb.b, seat_y)
			_append_rock_inst(bufs[bkey], nrm, yaw, sxz, sy, Vector3(wx + into_b.x, seat_y, wz + into_b.z), rcol, custom)
			n_boulders += 1

	# 3. Tier-3 Far-Horizon Skyline Landforms (820..2,150 m — craggy ridge ribs, volcanic dykes & nunatak outcrops on FarTerrain!)
	var f_step := 86.0
	var f_rad := 2150.0
	var fi0 := int(floor((center_pos.x - f_rad) / f_step))
	var fi1 := int(ceil((center_pos.x + f_rad) / f_step))
	var fj0 := int(floor((center_pos.z - f_rad) / f_step))
	var fj1 := int(ceil((center_pos.z + f_rad) / f_step))

	for j: int in range(fj0, fj1 + 1):
		for i: int in range(fi0, fi1 + 1):
			var wx := (float(i) + (SamplerScript.hash01(i, j, 3119) - 0.5) * 0.84) * f_step
			var wz := (float(j) + (SamplerScript.hash01(i, j, 3163) - 0.5) * 0.84) * f_step
			var dist_f := Vector2(wx - center_pos.x, wz - center_pos.z).length()
			if dist_f < 820.0 or dist_f > f_rad:
				continue
			var gh_f: float = float(sampler.call("terrain_h", wx, wz))
			var wh_f: float = float(sampler.call("water_h", wx, wz))
			if wh_f > gh_f + 0.35:
				continue
			var sl_f: float = float(sampler.call("slope", wx, wz))
			if sl_f > 0.84:
				continue
			var ridge_f := SamplerScript.vnoise2(wx * 0.0095, wz * 0.0095, 3203)
			if sl_f < 0.13 and ridge_f < 0.62:
				continue
			var p_far := (0.14 + 0.48 * sl_f) * smoothstep(0.46, 0.80, ridge_f) * o_dens
			if is_mvg or is_gv:
				p_far = maxf(p_far * 1.35, 0.24 * smoothstep(0.56, 0.82, ridge_f))
			if SamplerScript.hash01(i, j, 3251) > p_far:
				continue
			var u_fsz := SamplerScript.hash01(i, j, 3299)
			var fkey := "far_mesa_rib" if (sl_f < 0.26 or SamplerScript.hash01(i, j, 3323) < 0.62) else "far_breccia_crag"
			var fsxz := lerpf(12.5, 26.5, u_fsz) * o_w
			var fsy := lerpf(6.5, 18.0, u_fsz) * o_h * (0.46 if fkey == "far_mesa_rib" else 0.76)
			var fmin_h := _min_perimeter_h(sampler, wx, wz, fsxz * 0.40, gh_f)
			if gh_f - fmin_h > fsy * 0.88:
				continue
			var fnrm: Vector3 = sampler.call("terrain_normal", wx, wz, 12.0)
			var fyaw := atan2(fnrm.x, fnrm.z) + PI * 0.5 + (SamplerScript.hash01(i, j, 3361) - 0.5) * 0.85
			var fup := Vector3(fnrm.x * 0.20, 1.0, fnrm.z * 0.20).normalized()
			var fg_lin: Color = sampler.call("ground_color_linear", wx, wz)
			var fg_srgb := fg_lin.linear_to_srgb()
			var base_shape := "mesa_rib" if fkey == "far_mesa_rib" else "breccia_crag"
			var frcol := _rock_color_srgb(bid, lkind, base_shape, fg_srgb, SamplerScript.hash01(i, j, 3391))
			var fseat_y := lerpf(fmin_h, gh_f, 0.30) - fsy * 0.30
			var fcustom := Color(fg_srgb.r, fg_srgb.g, fg_srgb.b, fmin_h)
			_append_rock_inst(bufs[fkey], fup, fyaw, fsxz, fsy, Vector3(wx, fseat_y, wz), frcol, fcustom)
			n_far_outcrops += 1

	ktp_buffers = {}
	for k: String in _mmis:
		var b: PackedFloat32Array = bufs[k]
		if k.begins_with("ktp|"):
			ktp_buffers[k] = b
		var cnt := int(b.size() / 20)
		var mmi: MultiMeshInstance3D = _mmis[k]
		mmi.multimesh.instance_count = cnt
		if cnt > 0:
			mmi.multimesh.buffer = b
		mmi.visible = cnt > 0

	landform_counts = {
		"outcrops": n_outcrops,
		"boulders": n_boulders,
		"far_outcrops": n_far_outcrops,
		"total": n_outcrops + n_boulders + n_far_outcrops,
	}


static func _min_perimeter_h(smp: RefCounted, wx: float, wz: float, rad: float, center_h: float) -> float:
	var m := center_h
	m = minf(m, float(smp.call("terrain_h", wx + rad, wz)))
	m = minf(m, float(smp.call("terrain_h", wx - rad, wz)))
	m = minf(m, float(smp.call("terrain_h", wx, wz + rad)))
	m = minf(m, float(smp.call("terrain_h", wx, wz - rad)))
	return m


static func _pick_outcrop_key(bid: String, lkind: String, r: float) -> String:
	if lkind in ["copper_glacier", "opal_glacier"] or bid == "copperglacier":
		return "mesa_rib" if r < 0.56 else "breccia_crag"
	if bid == "firebliss":
		return "mesa_rib" if r < 0.62 else ("basalt_column" if r < 0.84 else "breccia_crag")
	if bid == "galvanic":
		return "mesa_rib" if r < 0.68 else "breccia_crag"
	if bid == "loom-chasms":
		if lkind == "evaporite":
			return "sinter_bench" if r < 0.72 else "mesa_rib"
		return "basalt_column" if r < 0.62 else "mesa_rib"
	if bid == "siphon-pits":
		if lkind == "hydrothermal":
			return "sinter_bench" if r < 0.46 else ("basalt_column" if r < 0.80 else "mesa_rib")
		return "basalt_column" if r < 0.58 else "breccia_crag"
	if bid == "slabfields":
		return "mesa_rib" if r < 0.58 else ("basalt_column" if r < 0.82 else "breccia_crag")
	if bid == "opalvalley":
		if lkind == "hydrothermal":
			return "sinter_bench" if r < 0.54 else ("basalt_column" if r < 0.80 else "mesa_rib")
		if lkind == "breccia":
			return "mesa_rib" if r < 0.45 else ("sinter_bench" if r < 0.72 else "breccia_crag")
		return "breccia_crag" if r < 0.58 else "basalt_column"
	if bid == "throne":
		if r < 0.50:
			return "basalt_column"
		elif r < 0.78:
			return "gills_pipe" # volcanic fumarole sulfur chimney
		return "breccia_crag"
	if bid == "rheolith":
		if r < 0.48:
			return "hoodoo"
		elif r < 0.84:
			return "mesa_rib" # welded rheomorphic ignimbrite rib
		return "sinter_bench"
	if bid == "ringisles":
		if r < 0.48:
			return "karst_spire" # weathered coastal coral-limestone pinnacle
		elif r < 0.80:
			return "basalt_column" # island sea-stack basalt
		return "breccia_crag"
	if lkind == "gills":
		return "gills_pipe" if r < 0.72 else "karst_spire"
	if lkind == "hydrothermal":
		return "sinter_bench" if r < 0.65 else ("basalt_column" if bid in ["godshearth", "highrift", "godstep", "throne", "godthrone", "firebliss"] else "karst_spire")
	if lkind == "basalt":
		return "basalt_column" if r < 0.68 else "breccia_crag"
	if lkind == "hoodoo":
		return "hoodoo" if r < 0.65 else "mesa_rib"
	if lkind in ["mesa", "pedestal"]:
		return "mesa_rib" if r < 0.64 else "hoodoo"
	if lkind in ["karst", "evaporite"]:
		return "karst_spire" if r < 0.68 else "mesa_rib"
	return "breccia_crag"


static func _rock_color_srgb(bid: String, lkind: String, key: String, gcol_srgb: Color, r: float) -> Color:
	if key == "ice_serac":
		return Color(0.62 + 0.14 * r, 0.82 + 0.10 * r, 0.92 + 0.05 * r, 1.0)
	if bid == "opalvalley":
		# Bimodal `outland-tuff` cream-rose ignimbrite & fire-opal tuff over dark `tibasalt` colonnades & opaline sinter
		if key == "sinter_bench":
			return Color(0.86, 0.84, 0.80, 1.0).lerp(Color(0.72, 0.88, 0.86, 1.0), r * 0.45)
		if key == "basalt_column":
			return Color(0.22 + 0.06 * r, 0.23 + 0.06 * r, 0.28 + 0.08 * r, 1.0) # dark titanium basalt (Rift Black Opal host)
		if r < 0.42:
			return Color(0.84, 0.78, 0.72, 1.0) # cream rhyolitic outland-tuff
		elif r < 0.76:
			return Color(0.78, 0.52, 0.38, 1.0) # cherry-ochre fire-opal tuff
		return Color(0.32, 0.34, 0.40, 1.0)     # potch-veined basaltic breccia
	if bid == "copperglacier":
		# Natural dark banded gneiss, granodiorite & contact-marble skarn host rock (malachite/azurite veins come from `opal_vein_mode = 5.0`!)
		if r < 0.42:
			return Color(0.28, 0.31, 0.36, 1.0).lerp(gcol_srgb, 0.22)
		elif r < 0.76:
			return Color(0.36, 0.38, 0.41, 1.0).lerp(gcol_srgb, 0.22)
		return Color(0.42, 0.36, 0.32, 1.0).lerp(gcol_srgb, 0.20) # oxidized cuprite-stained skarn
	if bid == "firebliss":
		# Vitreous black-mahogany `obsidian-pancake` & dark titanium-basalt flows (`opal_vein_mode = 6.0` adds peacock iridescence & sulfur seams!)
		if r < 0.52:
			return Color(0.18 + 0.06 * r, 0.18 + 0.06 * r, 0.21 + 0.06 * r, 1.0)
		elif r < 0.82:
			return Color(0.32, 0.28, 0.26, 1.0).lerp(gcol_srgb, 0.25)
		return Color(0.46, 0.36, 0.26, 1.0).lerp(gcol_srgb, 0.22)
	if bid == "godthrone":
		# High-vacuum dark ilmenite-basalt, rust-hematite scoria & polychrome impact/caldera megabreccia (`opal_vein_mode = 4.0`!)
		if r < 0.56:
			return Color(0.18 + 0.07 * r, 0.18 + 0.06 * r, 0.22 + 0.07 * r, 1.0)
		elif r < 0.80:
			return Color(0.44, 0.24, 0.16, 1.0).lerp(gcol_srgb, 0.22)
		return Color(0.48, 0.43, 0.36, 1.0).lerp(gcol_srgb, 0.24)
	if bid == "galvanic":
		# Red leached "iron hat" gossan (`rock.gossan`) & dark oxidized pyrite/sulfide rock (`rock.sulfide.chimney`)
		if r < 0.48:
			return Color(0.48, 0.20, 0.13, 1.0).lerp(gcol_srgb, 0.22)
		elif r < 0.80:
			return Color(0.23, 0.21, 0.20, 1.0)
		return Color(0.56, 0.35, 0.14, 1.0).lerp(gcol_srgb, 0.22)
	if bid == "loom-chasms":
		if lkind == "evaporite":
			return Color(0.90, 0.87, 0.80, 1.0).lerp(gcol_srgb, 0.22) # Lake Nim halite crust
		if r < 0.72:
			return Color(0.22 + 0.07 * r, 0.22 + 0.06 * r, 0.25 + 0.06 * r, 1.0) # flood-basalt entablature/colonnade
		return Color(0.50, 0.24, 0.17, 1.0).lerp(gcol_srgb, 0.20) # brick-red baked bole horizon
	if bid == "siphon-pits":
		if r < 0.54:
			return Color(0.23 + 0.06 * r, 0.23 + 0.06 * r, 0.26 + 0.06 * r, 1.0) # maar flood-basalt
		elif r < 0.84:
			return Color(0.68, 0.64, 0.56, 1.0).lerp(gcol_srgb, 0.24) # pale base-surge ash-tuff
		return Color(0.78, 0.64, 0.36, 1.0).lerp(gcol_srgb, 0.22)     # sulfur-wax geyserite sinter
	if bid == "slabfields":
		if r < 0.62:
			return Color(0.24 + 0.07 * r, 0.24 + 0.06 * r, 0.27 + 0.06 * r, 1.0) # tilted flood-basalt slab clast
		elif r < 0.84:
			return Color(0.48, 0.24, 0.18, 1.0).lerp(gcol_srgb, 0.22) # red bole slide-plane clast
		return Color(0.64, 0.50, 0.34, 1.0).lerp(gcol_srgb, 0.22)     # fresh ochre collapse-scar breccia
	if key == "gills_pipe":
		if bid in ["godthrone", "throne"]:
			return Color(0.84, 0.78, 0.38, 1.0) # sulphur fumarole chimney
		return Color(0.88, 0.87, 0.82, 1.0)     # brucite-aragonite White Gill
	if key == "sinter_bench":
		return Color(0.84, 0.80, 0.72, 1.0).lerp(Color(0.82, 0.62, 0.38, 1.0), r * 0.35)
	if bid == "throne":
		if r < 0.62:
			return Color(0.22 + 0.07 * r, 0.21 + 0.06 * r, 0.23 + 0.06 * r, 1.0) # dark titanium basalt
		elif r < 0.84:
			return Color(0.58, 0.28, 0.20, 1.0) # red iron-oxide scoria
		return Color(0.82, 0.76, 0.58, 1.0)     # cream fumarole-altered tuff
	if bid == "rheolith":
		if r < 0.46:
			return Color(0.86, 0.79, 0.66, 1.0) # welded cream tuff
		elif r < 0.82:
			return Color(0.74, 0.42, 0.30, 1.0) # rose-cinnabar rheomorphic tuff
		return Color(0.18, 0.17, 0.19, 1.0)     # glassy obsidian flow band
	if bid == "ringisles":
		if key == "karst_spire" or r > 0.52:
			return Color(0.84, 0.80, 0.70, 1.0).lerp(gcol_srgb, 0.25) # sun-bleached coral limestone
		return Color(0.28 + 0.08 * r, 0.28 + 0.07 * r, 0.30 + 0.07 * r, 1.0) # island basalt
	if bid in ["godthrone", "godstep", "highrift"] and key == "basalt_column":
		return Color(0.26 + 0.08 * r, 0.26 + 0.07 * r, 0.28 + 0.07 * r, 1.0)
	if bid in ["ebadlands", "bowl-sedesert"]:
		return gcol_srgb.lerp(Color(0.72, 0.52, 0.38, 1.0), 0.45 + 0.25 * r)
	if lkind == "evaporite":
		return gcol_srgb.lerp(Color(0.82, 0.80, 0.75, 1.0), 0.55)
	if bid == "riftrim":
		if r < 0.48:
			return Color(0.18, 0.17, 0.23, 1.0) # dark pseudotachylite / black quartzite
		elif r < 0.78:
			return Color(0.32, 0.30, 0.36, 1.0) # slate-violet rim granite
		return Color(0.46, 0.42, 0.38, 1.0)
	if bid == "xanadu":
		var xa_limestone := Color(0.55, 0.54, 0.48, 1.0) if key != "gills_pipe" else Color(0.90, 0.89, 0.84, 1.0)
		var xa_base := gcol_srgb.lerp(xa_limestone, 0.38 + 0.16 * r)
		var xv := 0.88 + 0.16 * r
		return Color(clampf(xa_base.r * xv, 0.16, 0.95), clampf(xa_base.g * xv, 0.16, 0.95), clampf(xa_base.b * xv, 0.16, 0.95), 1.0)
	var base := gcol_srgb.lerp(Color(0.50, 0.48, 0.45, 1.0), 0.52)
	var v := 0.88 + 0.24 * r
	return Color(clampf(base.r * v, 0.12, 0.95), clampf(base.g * v, 0.12, 0.95), clampf(base.b * v, 0.12, 0.95), 1.0)


static func _append_rock_inst(buf: PackedFloat32Array, up_n: Vector3, yaw: float, sxz: float, sy: float, pos: Vector3, col: Color, custom: Color) -> void:
	var up := up_n.normalized()
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var right := up.cross(fwd)
	if right.length_squared() < 1e-5:
		right = Vector3.RIGHT
	else:
		right = right.normalized()
	fwd = right.cross(up).normalized()
	var bx := right * sxz
	var by := up * sy
	var bz := fwd * sxz
	buf.append_array(PackedFloat32Array([
		bx.x, by.x, bz.x, pos.x,
		bx.y, by.y, bz.y, pos.y,
		bx.z, by.z, bz.z, pos.z,
		col.r, col.g, col.b, col.a,
		custom.r, custom.g, custom.b, custom.a,
	]))


func _make_rock_mat(fmode: int, skirt_h: float, varnish: float) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = ROCK_SHADER
	mat.set_shader_parameter("family_mode", fmode)
	mat.set_shader_parameter("has_height_tex", false)
	mat.set_shader_parameter("skirt_height", skirt_h)
	mat.set_shader_parameter("varnish_strength", varnish)
	mat.set_shader_parameter("crease_uv2", true)
	mat.set_shader_parameter("edge_bevel", 0.12)
	if KratorGroundLayers.albedo_arr != null and KratorGroundLayers.nr_arr != null:
		mat.set_shader_parameter("has_layers", true)
		mat.set_shader_parameter("gl_albedo", KratorGroundLayers.albedo_arr)
		mat.set_shader_parameter("gl_nr", KratorGroundLayers.nr_arr)
	return mat


func _ensure_prototypes() -> void:
	if _proto_ready:
		return
	_proto_ready = true

	_mats["frac"] = _make_rock_mat(0, 1.1, 0.35)
	_mats["strata"] = _make_rock_mat(1, 1.6, 0.55)
	_mats["karst"] = _make_rock_mat(2, 1.4, 0.12)
	_mats["gills"] = _make_rock_mat(3, 1.2, 0.0)

	var ice_mat := StandardMaterial3D.new()
	ice_mat.vertex_color_use_as_albedo = true
	ice_mat.albedo_color = Color(0.84, 0.94, 1.0, 1.0)
	ice_mat.roughness = 0.20
	ice_mat.metallic = 0.03
	ice_mat.emission_enabled = false
	ice_mat.rim_enabled = true
	ice_mat.rim = 0.38
	ice_mat.rim_tint = 0.30
	var repo_root := ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	var ice_alb_p := repo_root + "/core/materials/library/ice.glacier.verdigris/albedo.jpg"
	var ice_nrm_p := repo_root + "/core/materials/library/ice.glacier.verdigris/normal.jpg"
	if FileAccess.file_exists(ice_alb_p):
		var img_ia := Image.load_from_file(ice_alb_p)
		if img_ia != null and not img_ia.is_empty():
			img_ia.generate_mipmaps()
			ice_mat.albedo_texture = ImageTexture.create_from_image(img_ia)
			ice_mat.uv1_triplanar = true
			ice_mat.uv1_world_triplanar = true
			ice_mat.uv1_scale = Vector3(0.085, 0.085, 0.085)
	if FileAccess.file_exists(ice_nrm_p):
		var img_in := Image.load_from_file(ice_nrm_p)
		if img_in != null and not img_in.is_empty():
			img_in.generate_mipmaps()
			ice_mat.normal_enabled = true
			ice_mat.normal_texture = ImageTexture.create_from_image(img_in)
			ice_mat.normal_scale = 0.85
	_mats["ice"] = ice_mat

	var shape_mat := {
		"boulder": "frac",
		"basalt_column": "frac",
		"breccia_crag": "frac",
		"hoodoo": "strata",
		"mesa_rib": "strata",
		"karst_spire": "karst",
		"sinter_bench": "karst",
		"gills_pipe": "gills",
		"ice_serac": "ice",
	}

	for sh: String in OUTCROP_SHAPES:
		var mesh := _build_outcrop_mesh(sh)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = mesh
		mm.instance_count = 0
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "Landform_" + sh
		mmi.multimesh = mm
		mmi.material_override = _mats[shape_mat[sh]]
		mmi.visibility_range_end = 260.0 if sh == "boulder" else 1350.0
		mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		mmi.visible = false
		add_child(mmi)
		_mmis[sh] = mmi

	if ktp_rocks:
		_ensure_ktp_prototypes()

	for fdef: Array in [["far_mesa_rib", "mesa_rib", "strata"], ["far_breccia_crag", "breccia_crag", "frac"]]:
		var fk := str(fdef[0])
		var fmesh := _build_outcrop_mesh(str(fdef[1]))
		var fmm := MultiMesh.new()
		fmm.transform_format = MultiMesh.TRANSFORM_3D
		fmm.use_colors = true
		fmm.use_custom_data = true
		fmm.mesh = fmesh
		fmm.instance_count = 0
		var fmmi := MultiMeshInstance3D.new()
		fmmi.name = "LandformFar_" + str(fdef[1])
		fmmi.multimesh = fmm
		fmmi.material_override = _mats[str(fdef[2])]
		fmmi.visibility_range_begin = 760.0
		fmmi.visibility_range_end = 2750.0
		fmmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
		fmmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		fmmi.visible = false
		add_child(fmmi)
		_mmis[fk] = fmmi


## the KTP boulders' prototypes: KTP_VARIANTS boulders and medium rocks of the enabled sets (rocks.json order, every second one
## a mirror twin), one MultiMesh each; their look is set per station (_ktp_look)
func _ensure_ktp_prototypes() -> void:
	var Cat := load("res://krator/rocks/krock_catalog.gd")
	var D: Dictionary = Cat.call("data")
	var pool: Array = []
	for kd: String in ["boulder", "med"]:
		pool.append_array(Cat.call("rocks_for", D, kd, ""))
	_ktp_keys = []
	for vi in mini(KTP_VARIANTS, pool.size() * 2):
		var key: String = pool[(vi * 7) % pool.size()]
		var mir := vi % 2 == 1
		var mk := "ktp|%s|%d" % [key, int(mir)]
		if _mmis.has(mk):
			continue
		var va: Dictionary = Cat.call("variant", key, mir)
		if va.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = va["mesh"]
		mm.instance_count = 0
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "LandformKtp_%d" % vi
		mmi.multimesh = mm
		mmi.visibility_range_end = 260.0
		mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		mmi.visible = false
		add_child(mmi)
		_mmis[mk] = mmi
		_ktp_keys.append([mk, key, mir])


## the station's look for the KTP boulders: the geology from its own rock colour (_rock_color_srgb), the cover from its biome
func _ktp_look(bid: String, lkind: String) -> void:
	var Cat := load("res://krator/rocks/krock_catalog.gd")
	var Scatter := load("res://krator/rocks/krock_scatter.gd")
	var rc := _rock_color_srgb(bid, lkind, "boulder", Color(0.5, 0.48, 0.45), 0.5)
	var geo: String = (Scatter.call("look_for", rc, Vector3(-1.0, 0.0, 0.0)) as Array)[0]
	var cover := "lichen"
	if bid in ["copperglacier", "opalvalley", "nhighlands", "shighlands"]:
		cover = "snow"
	elif bid in ["northern-hyperjungle", "savage-hyperjungle", "swbay", "nwbay", "k-guilin", "nwlowlands", "swlowlands", "ringisles", "geyser"]:
		cover = "moss"
	elif bid in ["ebadlands", "bowl-sedesert", "eastabyss", "xanadu"]:
		cover = "sand"
	for kv: Array in _ktp_keys:
		(_mmis[kv[0]] as MultiMeshInstance3D).material_override = Cat.call("material", str(kv[1]).get_slice("/", 0), geo, cover)


## one KTP boulder: the icosphere's plan radius (sxz) and height ratio kept, seated by the mesh's own low points on the
## station's ground, sunk 8-30 % by slope; the rock surface's instance signal (the station's rock colour, the ground's)
func _append_ktp_boulder(buf: PackedFloat32Array, key: String, mir: bool, p: Vector2, nrm: Vector3, yaw: float, sxz: float, sy: float, sl: float, rcol_srgb: Color, gcol_lin: Color, r: float) -> void:
	var Cat := load("res://krator/rocks/krock_catalog.gd")
	var Scatter := load("res://krator/rocks/krock_scatter.gd")
	var Form := load("res://krator/rocks/krock_formation.gd")
	var D: Dictionary = Cat.call("data")
	var m: Dictionary = (D["meta"] as Dictionary)[key]
	var s := sxz / maxf(float(m["r"]), 0.05)
	var hk := sy / sxz / 0.75
	var B := Basis(Quaternion(Vector3.UP, nrm.normalized())) * Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3(s, s * hk, s * lerpf(0.85, 1.15, r)))
	var sup: Array = Form.call("sup_of", D, key, mir)
	var y := INF
	var gmin := INF
	for q: Vector3 in (Scatter.call("low_points", B, sup) as Array):
		var g: float = float(sampler.call("terrain_h", p.x + q.x, p.y + q.y))
		y = minf(y, g - q.y)
		gmin = minf(gmin, g)
	var lo := INF
	var hi := -INF
	for q: Vector3 in sup:
		lo = minf(lo, (B * q).y)
		hi = maxf(hi, (B * q).y)
	y -= (hi - lo) * lerpf(0.08, 0.30, smoothstep(0.1, 0.6, sl))
	var c := rcol_srgb.srgb_to_linear()
	var pk: float = Scatter.call("pack_signal", r, fposmod(r * 7.31, 1.0), null)
	buf.append_array(PackedFloat32Array([
		B.x.x, B.y.x, B.z.x, p.x, B.x.y, B.y.y, B.z.y, y, B.x.z, B.y.z, B.z.z, p.y,
		c.r, c.g, c.b, gmin, gcol_lin.r, gcol_lin.g, gcol_lin.b, pk]))


static func _emit_outward_tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, ctr: Vector3) -> void:
	var fn := (a - c).cross(a - b)
	var mid := (a + b + c) * 0.333333
	st.set_color(Color.WHITE)
	if fn.dot(mid - ctr) < 0.0:
		st.add_vertex(a); st.add_vertex(c); st.add_vertex(b)
	else:
		st.add_vertex(a); st.add_vertex(b); st.add_vertex(c)


static func _add_lofted_pillar(st: SurfaceTool, offset: Vector3, sides: int, profile: Array, twist: float, seed_i: int) -> void:
	# profile: Array of [y, radius] from bottom plinth (-0.55) to top (1.0)
	var rings: Array = []
	var ctrs: Array[Vector3] = []
	for p_idx: int in profile.size():
		var py := float(profile[p_idx][0])
		var pr := float(profile[p_idx][1])
		var ctr := offset + Vector3(0, py, 0)
		ctrs.append(ctr)
		var ring: Array[Vector3] = []
		for s: int in sides:
			var ang := TAU * float(s) / float(sides) + twist * maxf(0.0, py)
			var wob := 1.0 + 0.14 * sin(ang * 3.0 + float(seed_i) * 1.7 + py * 4.0)
			if sides == 6:
				wob = 1.0 + 0.03 * cos(ang * 2.0) # Crisp hexagonal basalt column facets!
			ring.append(ctr + Vector3(cos(ang) * pr * wob, 0.0, sin(ang) * pr * wob))
		rings.append(ring)

	var mid_ctr := offset + Vector3(0, 0.25, 0)
	for r: int in profile.size() - 1:
		var ra: Array = rings[r]
		var rb: Array = rings[r + 1]
		var seg_ctr := 0.5 * (ctrs[r] + ctrs[r + 1])
		for s: int in sides:
			var ns := (s + 1) % sides
			_emit_outward_tri(st, ra[s], ra[ns], rb[ns], seg_ctr)
			_emit_outward_tri(st, ra[s], rb[ns], rb[s], seg_ctr)

	# Cap top & bottom so solid is 100% watertight
	var top_ring: Array = rings[rings.size() - 1]
	var top_apex := ctrs[ctrs.size() - 1] + Vector3(0, 0.06, 0)
	for s: int in sides:
		_emit_outward_tri(st, top_ring[s], top_ring[(s + 1) % sides], top_apex, mid_ctr)
	var bot_ring: Array = rings[0]
	var bot_apex := ctrs[0] - Vector3(0, 0.04, 0)
	for s: int in sides:
		_emit_outward_tri(st, bot_ring[(s + 1) % sides], bot_ring[s], bot_apex, mid_ctr)


static func _mid_ico(verts: Array[Vector3], cache: Dictionary, a: int, b: int) -> int:
	var key := (mini(a, b) << 16) | maxi(a, b)
	if cache.has(key):
		return int(cache[key])
	var idx := verts.size()
	verts.append((verts[a] + verts[b]).normalized())
	cache[key] = idx
	return idx


static func _build_icoboulder_mesh(seed_i: int) -> ArrayMesh:
	var tg := (1.0 + sqrt(5.0)) * 0.5
	var bv: Array[Vector3] = [
		Vector3(-1,  tg, 0).normalized(), Vector3( 1,  tg, 0).normalized(),
		Vector3(-1, -tg, 0).normalized(), Vector3( 1, -tg, 0).normalized(),
		Vector3(0, -1,  tg).normalized(), Vector3(0,  1,  tg).normalized(),
		Vector3(0, -1, -tg).normalized(), Vector3(0,  1, -tg).normalized(),
		Vector3( tg, 0, -1).normalized(), Vector3( tg, 0,  1).normalized(),
		Vector3(-tg, 0, -1).normalized(), Vector3(-tg, 0,  1).normalized(),
	]
	var tris: Array[Vector3i] = [
		Vector3i(0, 11, 5), Vector3i(0, 5, 1), Vector3i(0, 1, 7), Vector3i(0, 7, 10), Vector3i(0, 10, 11),
		Vector3i(1, 5, 9), Vector3i(5, 11, 4), Vector3i(11, 10, 2), Vector3i(10, 7, 6), Vector3i(7, 1, 8),
		Vector3i(3, 9, 4), Vector3i(3, 4, 2), Vector3i(3, 2, 6), Vector3i(3, 6, 8), Vector3i(3, 8, 9),
		Vector3i(4, 9, 5), Vector3i(2, 4, 11), Vector3i(6, 2, 10), Vector3i(8, 6, 7), Vector3i(9, 8, 1),
	]
	for _s: int in 2:
		var mc := {}
		var nt: Array[Vector3i] = []
		for tri: Vector3i in tris:
			var mab := _mid_ico(bv, mc, tri.x, tri.y)
			var mbc := _mid_ico(bv, mc, tri.y, tri.z)
			var mca := _mid_ico(bv, mc, tri.z, tri.x)
			nt.append(Vector3i(tri.x, mab, mca))
			nt.append(Vector3i(tri.y, mbc, mab))
			nt.append(Vector3i(tri.z, mca, mbc))
			nt.append(Vector3i(mab, mbc, mca))
		tris = nt
	var planes: Array[Vector4] = []
	for p_i: int in 4:
		var hp := KRand.cell(991 + seed_i * 71, p_i, 13)
		var pa := KRand.unit(hp) * TAU
		var py := (KRand.unit(KRand.mix32(hp + 1)) - 0.2) * 1.1
		var pn := Vector3(cos(pa), py, sin(pa)).normalized()
		planes.append(Vector4(pn.x, pn.y, pn.z, 0.44 + 0.12 * KRand.unit(KRand.mix32(hp + 2))))
	var dv := PackedVector3Array(); dv.resize(bv.size())
	for i: int in bv.size():
		var d := bv[i]
		var r := 0.52 + 0.11 * sin(d.x * 3.7 + float(seed_i)) * cos(d.z * 3.3 - d.y * 2.1)
		for pl: Vector4 in planes:
			var proj := d.dot(Vector3(pl.x, pl.y, pl.z))
			if proj > 0.18:
				r = minf(r, pl.w / maxf(proj, 0.38))
		var vy := d.y * r * 0.82 + 0.24
		if d.y < -0.12:
			vy -= (-d.y - 0.12) * 0.45
		dv[i] = Vector3(d.x * r, vy, d.z * r * 0.94)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ctr := Vector3(0.0, 0.20, 0.0)
	for tri2: Vector3i in tris:
		_emit_outward_tri(st, dv[tri2.x], dv[tri2.y], dv[tri2.z], ctr)
	st.generate_normals()
	return KratorKmat.smooth_and_bevel_rock_mesh(st.commit(), 0.42)


static func _build_outcrop_mesh(sh: String) -> ArrayMesh:
	if sh == "boulder":
		return _build_icoboulder_mesh(3)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cos_crease := 0.46
	if sh == "basalt_column":
		# Clustered 3-column hexagonal basalt colonnade with crisp beveled hexagonal arrises!
		cos_crease = 0.78
		_add_lofted_pillar(st, Vector3(0.0, 0.0, 0.0), 6, [[-0.55, 0.30], [0.91, 0.28], [0.96, 0.24]], 0.0, 7)
		_add_lofted_pillar(st, Vector3(0.28, 0.0, 0.16), 6, [[-0.55, 0.26], [0.69, 0.25], [0.73, 0.21]], 0.0, 11)
		_add_lofted_pillar(st, Vector3(-0.24, 0.0, 0.20), 6, [[-0.55, 0.24], [0.51, 0.23], [0.55, 0.19]], 0.0, 17)
	elif sh == "hoodoo":
		# Angular stratified tabular rock pillar (zero rounded bowling-pin balls on top!)
		cos_crease = 0.72
		_add_lofted_pillar(st, Vector3.ZERO, 10, [[-0.55, 0.58], [0.0, 0.48], [0.36, 0.36], [0.64, 0.30], [0.76, 0.34], [0.92, 0.32], [0.98, 0.14]], 0.05, 23)
	elif sh == "mesa_rib":
		_add_lofted_pillar(st, Vector3.ZERO, 16, [[-0.55, 0.64], [0.0, 0.56], [0.46, 0.46], [0.54, 0.49], [0.88, 0.43], [0.95, 0.34]], 0.04, 31)
	elif sh == "karst_spire":
		_add_lofted_pillar(st, Vector3.ZERO, 16, [[-0.55, 0.50], [0.0, 0.45], [0.55, 0.34], [0.88, 0.21], [0.97, 0.12]], 0.18, 41)
	elif sh == "gills_pipe":
		# Flared White Gills breath-pipe chimney
		_add_lofted_pillar(st, Vector3.ZERO, 16, [[-0.55, 0.48], [0.0, 0.36], [0.50, 0.24], [0.85, 0.28], [0.95, 0.25], [0.99, 0.18]], 0.05, 53)
	elif sh == "sinter_bench":
		# Stepped rimstone travertine / silica sinter terrace with rounded sinter lips
		_add_lofted_pillar(st, Vector3.ZERO, 18, [[-0.55, 0.65], [0.20, 0.59], [0.25, 0.53], [0.30, 0.46], [0.58, 0.44], [0.63, 0.37], [0.68, 0.30], [0.93, 0.28], [0.97, 0.21]], 0.02, 61)
	elif sh == "ice_serac":
		cos_crease = 0.68
		_add_lofted_pillar(st, Vector3(0.04, 0.0, -0.02), 10, [[-0.50, 0.52], [0.15, 0.46], [0.65, 0.30], [0.98, 0.09]], 0.26, 71)
	else: # breccia_crag
		_add_lofted_pillar(st, Vector3.ZERO, 14, [[-0.55, 0.58], [0.10, 0.52], [0.58, 0.38], [0.90, 0.23], [0.97, 0.14]], 0.22, 83)
		_add_lofted_pillar(st, Vector3(0.28, 0.0, -0.18), 12, [[-0.55, 0.36], [0.48, 0.26], [0.68, 0.12]], -0.15, 89)
	st.generate_normals()
	return KratorKmat.smooth_and_bevel_rock_mesh(st.commit(), cos_crease)
