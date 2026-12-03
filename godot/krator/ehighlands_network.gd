# Eastern Highlands open-world network, monuments, highland trails & caravans (`godot/krator/ehighlands_network.gd`).
# Renders over the `e highlands` plateau terrain (`godot/krator/ehighlands_world.gd`):
#   - Ancient highways & polity/dirt roads (`Highways`, toggleable via R) + KBuild viaduct piers
#   - Modular highland trail pieces + basalt apacheta cairns (`Trails`, toggleable via T)
#   - All 26 MR-0 Megaliths & 3 MR-0 Wayside Eye-Stones built via `KMegalith` with live lunar phase sync
#   - LEY-1/2/3 chords + 15 MR-0 spurs (`LeyLines`, toggleable via L / `--ley=1`)
#   - Textured Guari & Hill Talei settlement bastions + 21 animated regional caravans (`ehighlands_sim.json`)
# Strict hygiene: 0 Label3D, 0 ConcavePolygonShape3D, 0 untextured opaque non-metal StandardMaterial3D.
class_name KratorEHighlandsNetwork
extends Node3D

const KBuild := preload("res://krator/kbuild.gd")
const KMegalith := preload("res://krator/kmegalith.gd")
const KRand := preload("res://tests/rand/krand.gd")

const TEX_BASE := "res://data/ground_layers/ehighlands/tex/"
const SIM_PATH := "res://data/ehighlands-world/ehighlands_sim.json"

var host: Node3D
var cam: Camera3D
var sky_node: Node

var highways_root: Node3D
var trails_root: Node3D
var megaliths_root: Node3D
var leys_root: Node3D
var settlements_root: Node3D
var caravans_root: Node3D

var highways_visible := true
var trails_visible := true
var ley_visible := false

var highway_count := 0
var trail_piece_count := 0
var apacheta_count := 0
var megalith_count := 0
var eye_stone_count := 0
var ley_count := 0
var spur_count := 0
var caravan_count := 0

var site_positions := {}       # id / lower name -> Vector3
var megalith_records := {}     # id -> {"pos": Vector3, "rec": Dictionary}
var eye_records := {}          # id -> {"pos": Vector3, "rec": Dictionary}
var apacheta_positions: Array[Vector3] = []

var _mats := {}
var _tex_cache := {}
var _mega_mats := {}
var _caravans: Array[Dictionary] = []
var _caravan_packs_mm: MultiMeshInstance3D = null
var _caravan_bells_mm: MultiMeshInstance3D = null
var _sim_t := 0.0

var _heights_ref := PackedFloat32Array()
var _nx_ref := 0
var _nz_ref := 0
var _m_ref := 2000.0
var _bx0_ref := 0.0
var _bz0_ref := 0.0


func bind(p_host: Node3D, p_cam: Camera3D, p_sky: Node) -> void:
	host = p_host
	cam = p_cam
	sky_node = p_sky
	_heights_ref = host.get("_heights")
	_nx_ref = int(host.get("_nx"))
	_nz_ref = int(host.get("_nz"))
	_m_ref = float(host.get("_m"))
	var bx: Array = host.meta.get("box_px", [0, 0, 0, 0])
	_bx0_ref = float(bx[0])
	_bz0_ref = float(bx[1])

	highways_root = Node3D.new(); highways_root.name = "Highways"; add_child(highways_root)
	trails_root = Node3D.new(); trails_root.name = "Trails"; add_child(trails_root)
	megaliths_root = Node3D.new(); megaliths_root.name = "Megaliths"; add_child(megaliths_root)
	leys_root = Node3D.new(); leys_root.name = "LeyLines"; add_child(leys_root)
	settlements_root = Node3D.new(); settlements_root.name = "Settlements"; add_child(settlements_root)
	caravans_root = Node3D.new(); caravans_root.name = "Caravans"; add_child(caravans_root)

	_build_materials()
	_build_routes_and_apachetas()
	_build_megaliths_and_eyes()
	_build_ley_lines()
	_build_settlements()
	_build_caravans()
	set_ley_visible(ley_visible)


func set_highways_visible(on: bool) -> void:
	highways_visible = on
	if highways_root != null:
		highways_root.visible = on


func set_trails_visible(on: bool) -> void:
	trails_visible = on
	if trails_root != null:
		trails_root.visible = on


func set_ley_visible(on: bool) -> void:
	ley_visible = on
	if leys_root != null:
		leys_root.visible = on


func _load_tex(fname: String) -> ImageTexture:
	if _tex_cache.has(fname):
		return _tex_cache[fname] as ImageTexture
	var im := Image.new()
	if im.load(TEX_BASE + fname) != OK:
		return null
	im.generate_mipmaps()
	var tex := ImageTexture.create_from_image(im)
	_tex_cache[fname] = tex
	return tex


func _make_tex_mat(alb_file: String, nr_file: String, tint: Color, uv_scale := 1.0, rough := 0.88) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	var atex := _load_tex(alb_file)
	var ntex := _load_tex(nr_file)
	if atex != null:
		m.albedo_texture = atex
	if ntex != null:
		m.normal_enabled = true
		m.normal_texture = ntex
		m.roughness_texture = ntex
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_ALPHA
	m.albedo_color = tint
	m.roughness = rough
	m.uv1_scale = Vector3(uv_scale, uv_scale, uv_scale)
	return m


func _build_materials() -> void:
	_mats["highway"] = _make_tex_mat("layer_2_ignimbrite.albedo.webp", "layer_2_ignimbrite.nr.webp", Color(0.84, 0.78, 0.70), 0.15, 0.82)
	_mats["dirt_road"] = _make_tex_mat("layer_3_scree.albedo.webp", "layer_3_scree.nr.webp", Color(0.76, 0.66, 0.50), 0.25, 0.90)
	_mats["trail"] = _make_tex_mat("layer_0_puna.albedo.webp", "layer_0_puna.nr.webp", Color(0.92, 0.76, 0.44), 0.35, 0.92)
	_mats["apacheta_stone"] = _make_tex_mat("layer_2_ignimbrite.albedo.webp", "layer_2_ignimbrite.nr.webp", Color(0.72, 0.70, 0.68), 1.0, 0.90)
	_mats["apacheta_cap"] = _make_tex_mat("layer_3_scree.albedo.webp", "layer_3_scree.nr.webp", Color(0.56, 0.54, 0.52), 1.0, 0.88)
	_mats["bastion_stone"] = _make_tex_mat("layer_2_ignimbrite.albedo.webp", "layer_2_ignimbrite.nr.webp", Color(0.88, 0.83, 0.76), 1.0, 0.84)
	_mats["caravan_pack"] = _make_tex_mat("layer_0_puna.albedo.webp", "layer_0_puna.nr.webp", Color(0.94, 0.82, 0.62), 1.0, 0.86)

	var metal_guari := StandardMaterial3D.new()
	metal_guari.albedo_color = Color(0.86, 0.68, 0.28)
	metal_guari.metallic = 0.88
	metal_guari.roughness = 0.32
	_mats["bronze_guari"] = metal_guari

	var metal_talei := StandardMaterial3D.new()
	metal_talei.albedo_color = Color(0.72, 0.38, 0.24)
	metal_talei.metallic = 0.86
	metal_talei.roughness = 0.36
	_mats["copper_talei"] = metal_talei

	var metal_gate := StandardMaterial3D.new()
	metal_gate.albedo_color = Color(0.42, 0.46, 0.50)
	metal_gate.metallic = 0.85
	metal_gate.roughness = 0.38
	_mats["iron_gate"] = metal_gate

	var ley_cyan := StandardMaterial3D.new()
	ley_cyan.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ley_cyan.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ley_cyan.cull_mode = BaseMaterial3D.CULL_DISABLED
	ley_cyan.albedo_color = Color(0.24, 0.92, 0.96, 0.52)
	_mats["ley_cyan"] = ley_cyan

	var ley_amber := StandardMaterial3D.new()
	ley_amber.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ley_amber.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ley_amber.cull_mode = BaseMaterial3D.CULL_DISABLED
	ley_amber.albedo_color = Color(0.98, 0.66, 0.22, 0.54)
	_mats["ley_amber"] = ley_amber

	var repo_root := ProjectSettings.globalize_path("res://..").trim_suffix("/")
	KMegalith.build_materials(repo_root, _mega_mats)


func _world_from_px(px: float, py: float) -> Vector2:
	return Vector2((px - _bx0_ref) * _m_ref, (py - _bz0_ref) * _m_ref)


func _ground_at(wx: float, wz: float) -> float:
	if _nx_ref == 0:
		return 0.0
	var fx := clampf(wx / _m_ref, 0.0, float(_nx_ref - 1))
	var fz := clampf(wz / _m_ref, 0.0, float(_nz_ref - 1))
	var x0 := int(floorf(fx))
	var z0 := int(floorf(fz))
	var x1 := mini(x0 + 1, _nx_ref - 1)
	var z1 := mini(z0 + 1, _nz_ref - 1)
	var tx := fx - float(x0)
	var tz := fz - float(z0)
	var r0 := z0 * _nx_ref
	var r1 := z1 * _nx_ref
	var h00 := _heights_ref[r0 + x0]
	var h10 := _heights_ref[r0 + x1]
	var h01 := _heights_ref[r1 + x0]
	var h11 := _heights_ref[r1 + x1]
	return (h00 + (h10 - h00) * tx) * (1.0 - tz) + (h01 + (h11 - h01) * tx) * tz


func _sample_polyline(px_pts: Array, max_step_m := 950.0) -> PackedVector2Array:
	var out := PackedVector2Array()
	if px_pts.size() < 2:
		return out
	var prev := _world_from_px(float(px_pts[0][0]), float(px_pts[0][1]))
	out.append(prev)
	for i in range(1, px_pts.size()):
		var cur := _world_from_px(float(px_pts[i][0]), float(px_pts[i][1]))
		var d := prev.distance_to(cur)
		var segs := maxi(1, int(ceilf(d / max_step_m)))
		for s in range(1, segs + 1):
			var t := float(s) / float(segs)
			out.append(prev.lerp(cur, t))
		prev = cur
	return out


func _new_ribbon_acc() -> Dictionary:
	return {
		"v": PackedVector3Array(),
		"n": PackedVector3Array(),
		"uv": PackedVector2Array(),
		"idx": PackedInt32Array(),
	}


func _append_ribbon(acc: Dictionary, pts_2d: PackedVector2Array, width_m: float, y_offset: float) -> void:
	var n := pts_2d.size()
	if n < 2:
		return
	var v_arr: PackedVector3Array = acc["v"]
	var n_arr: PackedVector3Array = acc["n"]
	var uv_arr: PackedVector2Array = acc["uv"]
	var i_arr: PackedInt32Array = acc["idx"]
	var v_base := v_arr.size()
	var i_base := i_arr.size()
	v_arr.resize(v_base + n * 2)
	n_arr.resize(v_base + n * 2)
	uv_arr.resize(v_base + n * 2)
	i_arr.resize(i_base + (n - 1) * 6)

	var acc_len := 0.0
	var hw := width_m * 0.5
	var inv_w := 1.0 / maxf(width_m, 10.0)
	for i in range(n):
		var p := pts_2d[i]
		if i > 0:
			acc_len += p.distance_to(pts_2d[i - 1])
		var dir: Vector2
		if i == 0:
			dir = (pts_2d[1] - p).normalized()
		elif i == n - 1:
			dir = (p - pts_2d[i - 1]).normalized()
		else:
			dir = (pts_2d[i + 1] - pts_2d[i - 1]).normalized()
		if dir.length_squared() < 1e-6:
			dir = Vector2(1.0, 0.0)
		var perp := Vector2(-dir.y, dir.x)
		var pl := p - perp * hw
		var pr := p + perp * hw
		var yl := _ground_at(pl.x, pl.y) + y_offset
		var yr := _ground_at(pr.x, pr.y) + y_offset
		var yc := _ground_at(p.x, p.y) + y_offset
		var ym := maxf(yc, maxf(yl, yr) - 2.0)
		var vi := v_base + i * 2
		v_arr[vi] = Vector3(pl.x, maxf(yl, ym), pl.y)
		v_arr[vi + 1] = Vector3(pr.x, maxf(yr, ym), pr.y)
		n_arr[vi] = Vector3.UP
		n_arr[vi + 1] = Vector3.UP
		var u := acc_len * inv_w
		uv_arr[vi] = Vector2(u, 0.0)
		uv_arr[vi + 1] = Vector2(u, 1.0)
		if i > 0:
			var ii := i_base + (i - 1) * 6
			var p0 := vi - 2
			i_arr[ii] = p0
			i_arr[ii + 1] = vi
			i_arr[ii + 2] = p0 + 1
			i_arr[ii + 3] = p0 + 1
			i_arr[ii + 4] = vi
			i_arr[ii + 5] = vi + 1


func _commit_ribbon_batch(parent: Node3D, node_name: String, acc: Dictionary, mat: Material) -> void:
	var v_arr: PackedVector3Array = acc["v"]
	if v_arr.is_empty():
		return
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v_arr
	arr[Mesh.ARRAY_NORMAL] = acc["n"]
	arr[Mesh.ARRAY_TEX_UV] = acc["uv"]
	arr[Mesh.ARRAY_INDEX] = acc["idx"]
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = m
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


func _build_routes_and_apachetas() -> void:
	var meta: Dictionary = host.meta
	var routes: Array = meta.get("routes", [])
	var pier_B := KBuild.new()
	var pier_count := 0

	var hw_acc := _new_ribbon_acc()
	var dirt_acc := _new_ribbon_acc()
	var tr_acc := _new_ribbon_acc()

	for r_v in routes:
		if not (r_v is Dictionary):
			continue
		var r: Dictionary = r_v
		if bool(r.get("underground", false)):
			continue
		var kind := str(r.get("kind", "highway"))
		var pts_raw: Array = r.get("px", [])
		var sampled := _sample_polyline(pts_raw, 950.0)
		if sampled.size() < 2:
			continue
		if kind == "trail":
			_append_ribbon(tr_acc, sampled, 68.0, 0.75)
			trail_piece_count += 1
		else:
			var is_hw := (kind == "highway")
			_append_ribbon(hw_acc if is_hw else dirt_acc, sampled, 140.0 if is_hw else 80.0, 1.15)
			highway_count += 1
			# Add dressed stone viaduct piers along steep Ancient highway spans
			if is_hw and pier_count < 140:
				for idx in range(2, sampled.size() - 2, 4):
					var p := sampled[idx]
					var sl: float = float(host.call("_slope", p.x, p.y))
					if sl > 0.24:
						var y := _ground_at(p.x, p.y)
						pier_B.push(Transform3D(Basis.IDENTITY, Vector3(p.x, y, p.y)))
						pier_B.frustum("highway", 0.0, 0.0, -40.0, 58.0, 110.0, 110.0, 75.0, 75.0, true, true, false)
						pier_B.pop()
						pier_count += 1

	_commit_ribbon_batch(highways_root, "HighwayRibbons", hw_acc, _mats["highway"])
	_commit_ribbon_batch(highways_root, "DirtRoadRibbons", dirt_acc, _mats["dirt_road"])
	_commit_ribbon_batch(trails_root, "TrailRibbons", tr_acc, _mats["trail"])

	if not pier_B.parts.is_empty():
		pier_B.commit(highways_root, _mats, "HighwayViaductPiers", false)

	# Faceted stone Apacheta cairns with KBuild volumetric colliders along highland trail crests
	var ap_B := KBuild.new()
	for ap_v in meta.get("apachetas", []):
		if not (ap_v is Dictionary):
			continue
		var ap: Dictionary = ap_v
		var wpos := _world_from_px(float(ap["px"]), float(ap["py"]))
		var gy := _ground_at(wpos.x, wpos.y)
		apacheta_positions.append(Vector3(wpos.x, gy, wpos.y))
		var seed := KRand.hash_ints(7103, [apacheta_count, int(round(wpos.x))])
		var yaw := KRand.unit(seed) * TAU
		var sc := 2.0 + KRand.unit(KRand.mix32(seed + 1)) * 0.9
		ap_B.push(Transform3D(Basis(Vector3.UP, yaw), Vector3(wpos.x, gy, wpos.y)))
		# Stepped volcanic basalt cairn stack + bronze/copper votive band + cap stone
		ap_B.frustum("apacheta_stone", 0.0, 0.0, -4.0, 4.0 + 2.8 * sc, 3.6 * sc, 3.4 * sc, 2.5 * sc, 2.4 * sc, true, true, true)
		ap_B.frustum("apacheta_cap", 0.0, 0.0, 2.8 * sc, 2.2 * sc, 2.3 * sc, 2.2 * sc, 1.4 * sc, 1.3 * sc, true, true, false)
		ap_B.frustum("apacheta_stone", 0.0, 0.0, 5.0 * sc, 1.6 * sc, 1.3 * sc, 1.2 * sc, 0.65 * sc, 0.65 * sc, true, true, false)
		ap_B.box("bronze_guari" if apacheta_count % 2 == 0 else "copper_talei", Vector3(0.0, 4.0 * sc, 0.0), Vector3(1.9 * sc, 0.40 * sc, 1.9 * sc), 0.0, false)
		ap_B.pop()
		apacheta_count += 1
	if not ap_B.parts.is_empty():
		ap_B.commit(trails_root, _mats, "ApachetaCairns")


func _build_megaliths_and_eyes() -> void:
	var meta: Dictionary = host.meta
	var ground_cb := Callable(host, "height_at")
	var mega_B := KBuild.new()

	for m_v in meta.get("megaliths", []):
		if not (m_v is Dictionary):
			continue
		var m: Dictionary = m_v
		var px_arr: Array = m.get("px", [0, 0])
		var wp := _world_from_px(float(px_arr[0]), float(px_arr[1]))
		var form := str(m.get("formation", "solo"))
		if form.begins_with("circle"):
			form = "circle"
		var rec := {
			"x": wp.x,
			"z": wp.y,
			"formation": form,
			"sil": str(m.get("sil", "wafer_caged")),
			"state": str(m.get("state", "intact")),
			"glow": str(m.get("glow", "cyan")),
			"cycle": str(m.get("cycle", "lunar (double)")),
			"revered": bool(m.get("revered", false)),
			"yaw": float(m.get("yaw", deg_to_rad(float(m.get("az_deg", 66.0))))),
			"scale": 1.65,
			"spacing": 24.0,
			"radius": 28.0 if form == "circle" else 18.0,
			"count": 7 if str(m.get("id", "")).contains("umapampa") else 5,
			"design_seed": KRand.hash_ints(4409, [megalith_count, str(m.get("id", "")).hash()]),
		}
		KMegalith.draw_into(rec, _mega_mats, megaliths_root, ground_cb, mega_B, Vector3.ZERO)
		var gy := _ground_at(wp.x, wp.y)
		megalith_records[str(m.get("id", ""))] = {"pos": Vector3(wp.x, gy, wp.y), "rec": m}
		megalith_count += 1

	for e_v in meta.get("eye_stones", []):
		if not (e_v is Dictionary):
			continue
		var e: Dictionary = e_v
		var px_arr: Array = e.get("px", [0, 0])
		var wp := _world_from_px(float(px_arr[0]), float(px_arr[1]))
		var rec := {
			"x": wp.x,
			"z": wp.y,
			"glow": str(e.get("glow", "cyan")),
			"yaw": float(e.get("yaw", deg_to_rad(float(e.get("az_deg", 66.0))))),
			"scale": 1.45,
			"design_seed": KRand.hash_ints(6131, [eye_stone_count, str(e.get("id", "")).hash()]),
		}
		KMegalith.draw_eye_stone(rec, _mega_mats, ground_cb, mega_B, Vector3.ZERO)
		var gy := _ground_at(wp.x, wp.y)
		eye_records[str(e.get("id", ""))] = {"pos": Vector3(wp.x, gy, wp.y), "rec": e}
		eye_stone_count += 1

	if not mega_B.parts.is_empty():
		mega_B.commit(megaliths_root, _mega_mats, "MR0_Megaliths_And_EyeStones")


func _build_ley_lines() -> void:
	var meta: Dictionary = host.meta
	var cyan_acc := _new_ribbon_acc()
	var amber_acc := _new_ribbon_acc()

	for ll_v in meta.get("ley_lines", []):
		if not (ll_v is Dictionary):
			continue
		var ll: Dictionary = ll_v
		var pts_raw: Array = ll.get("px", [])
		var sampled := _sample_polyline(pts_raw, 2200.0)
		if sampled.size() >= 2:
			_append_ribbon(amber_acc if str(ll.get("color", "cyan")) == "amber" else cyan_acc, sampled, 750.0, 220.0)
			ley_count += 1

	for sp_v in meta.get("ley_spurs", []):
		if not (sp_v is Dictionary):
			continue
		var sp: Dictionary = sp_v
		var pts_raw: Array = sp.get("px", [])
		var sampled := _sample_polyline(pts_raw, 2200.0)
		if sampled.size() >= 2:
			_append_ribbon(amber_acc if str(sp.get("color", "cyan")) == "amber" else cyan_acc, sampled, 420.0, 145.0)
			spur_count += 1

	_commit_ribbon_batch(leys_root, "LeyLinesCyan", cyan_acc, _mats["ley_cyan"])
	_commit_ribbon_batch(leys_root, "LeyLinesAmber", amber_acc, _mats["ley_amber"])


func _build_settlements() -> void:
	var B := KBuild.new()
	for s_v in host.meta.get("sites", []):
		if not (s_v is Dictionary):
			continue
		var s: Dictionary = s_v
		var wp := _world_from_px(float(s["px"]), float(s["py"]))
		var gy := _ground_at(wp.x, wp.y)
		var pos := Vector3(wp.x, gy, wp.y)
		var sid := str(s.get("id", ""))
		var sname := str(s.get("name", sid))
		site_positions[sid] = pos
		site_positions[sname.to_lower()] = pos

		var polity := str(s.get("polity", "highlands"))
		var is_gate := (str(s.get("type", "")) == "gate")
		var metal_k := "iron_gate" if is_gate else ("copper_talei" if polity == "talei" else "bronze_guari")
		var rad := 75.0 if is_gate else (120.0 if sid == "s5p5j083tj" or sid == "stalei000001" else 95.0)
		var h_spire := 52.0 if is_gate else 82.0

		# Avoid placing settlement bastion frustum on top of an existing megalith ring/monument
		var near_mega := false
		for mk in megalith_records.keys():
			var mp: Vector3 = megalith_records[mk]["pos"]
			if Vector2(mp.x, mp.z).distance_to(wp) < rad + 180.0:
				near_mega = true
				break
		for ek in eye_records.keys():
			var ep: Vector3 = eye_records[ek]["pos"]
			if Vector2(ep.x, ep.z).distance_to(wp) < rad + 120.0:
				near_mega = true
				break
		var b_wx := wp.x - (340.0 if near_mega else 0.0)
		var b_wz := wp.y + (260.0 if near_mega else 0.0)
		var b_gy := _ground_at(b_wx, b_wz)

		B.push(Transform3D(Basis.IDENTITY, Vector3(b_wx, b_gy, b_wz)))
		B.frustum("bastion_stone", 0.0, 0.0, -35.0, 56.0, rad, rad, rad * 0.78, rad * 0.78, true, true, true)
		B.frustum(metal_k, 0.0, 0.0, 21.0, h_spire, rad * 0.24, rad * 0.24, rad * 0.06, rad * 0.06, true, true, false)
		B.pop()

	if not B.parts.is_empty():
		B.commit(settlements_root, _mats, "SettlementBastions")


func _resolve_sim_site(key: String) -> Vector3:
	const SIM_MAP := {
		"guari": "s5p5j083tj",
		"viejo": "sguariviejo1",
		"qoripata": "sguariqorip1",
		"umapampa": "sguariumapa1",
		"kallpamarca": "sguarikallp1",
		"chakipunku": "sguarichaki1",
		"airuna": "stalei000001",
		"samarfera": "stalei000002",
		"nurzkeita": "stalei000003",
		"uintarfera": "stalei000004",
		"furtxa": "stalei000005",
		"gate.talia": "gate.talia",
		"gate.dasri": "gate.dasri",
		"gate.catch": "gate.catch",
		"gate.jimjam": "gate.jimjam",
	}
	var mapped := str(SIM_MAP.get(key, key))
	if site_positions.has(mapped):
		return site_positions[mapped]
	if site_positions.has(key.to_lower()):
		return site_positions[key.to_lower()]
	return Vector3.ZERO


func _build_caravans() -> void:
	if not FileAccess.file_exists(SIM_PATH):
		return
	var f := FileAccess.open(SIM_PATH, FileAccess.READ)
	var doc = JSON.parse_string(f.get_as_text())
	f.close()
	if not (doc is Dictionary):
		return
	var routes: Array = (doc as Dictionary).get("roads", (doc as Dictionary).get("routes", []))
	for idx in routes.size():
		var r_v: Variant = routes[idx]
		if not (r_v is Dictionary):
			continue
		var r: Dictionary = r_v
		var a := Vector3.ZERO
		var b := Vector3.ZERO
		if r.get("from_px") is Array and (r["from_px"] as Array).size() >= 2:
			var fp: Array = r["from_px"]
			var wa := _world_from_px(float(fp[0]), float(fp[1]))
			a = Vector3(wa.x, _ground_at(wa.x, wa.y), wa.y)
		else:
			a = _resolve_sim_site(str(r.get("from", "")))
		if r.get("to_px") is Array and (r["to_px"] as Array).size() >= 2:
			var tp: Array = r["to_px"]
			var wb := _world_from_px(float(tp[0]), float(tp[1]))
			b = Vector3(wb.x, _ground_at(wb.x, wb.y), wb.y)
		else:
			b = _resolve_sim_site(str(r.get("to", "")))
		if a == Vector3.ZERO or b == Vector3.ZERO:
			continue
		var phase := fposmod(float(idx) * 0.37, 1.0)
		var speed := 0.025 + float(idx % 5) * 0.004
		_caravans.append({
			"a": a,
			"b": b,
			"phase": phase,
			"speed": speed,
			"pos": a,
			"id": "%s->%s" % [str(r.get("from", "")), str(r.get("to", ""))],
		})
		caravan_count += 1
	if caravan_count == 0:
		return

	var pack_mesh := BoxMesh.new()
	pack_mesh.size = Vector3(32.0, 24.0, 36.0)
	var packs_mm := MultiMesh.new()
	packs_mm.transform_format = MultiMesh.TRANSFORM_3D
	packs_mm.mesh = pack_mesh
	packs_mm.instance_count = caravan_count * 3
	_caravan_packs_mm = MultiMeshInstance3D.new()
	_caravan_packs_mm.name = "CaravanPacksMM"
	_caravan_packs_mm.multimesh = packs_mm
	_caravan_packs_mm.material_override = _mats["caravan_pack"]
	_caravan_packs_mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	caravans_root.add_child(_caravan_packs_mm)

	var bell_mesh := BoxMesh.new()
	bell_mesh.size = Vector3(16.0, 8.0, 16.0)
	var bells_mm := MultiMesh.new()
	bells_mm.transform_format = MultiMesh.TRANSFORM_3D
	bells_mm.mesh = bell_mesh
	bells_mm.instance_count = caravan_count * 3
	_caravan_bells_mm = MultiMeshInstance3D.new()
	_caravan_bells_mm.name = "CaravanBellsMM"
	_caravan_bells_mm.multimesh = bells_mm
	_caravan_bells_mm.material_override = _mats["bronze_guari"]
	_caravan_bells_mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	caravans_root.add_child(_caravan_bells_mm)

	step_caravans(0.0)


func step_caravans(dt: float) -> void:
	if _caravan_packs_mm == null or _caravan_bells_mm == null:
		return
	var pm: MultiMesh = _caravan_packs_mm.multimesh
	var bm: MultiMesh = _caravan_bells_mm.multimesh
	for ci in range(_caravans.size()):
		var c: Dictionary = _caravans[ci]
		var phase := fposmod(float(c["phase"]) + float(c["speed"]) * dt, 2.0)
		c["phase"] = phase
		var t := phase if phase <= 1.0 else (2.0 - phase)
		var a: Vector3 = c["a"]
		var b: Vector3 = c["b"]
		var x := lerpf(a.x, b.x, t)
		var z := lerpf(a.z, b.z, t)
		var y := _ground_at(x, z)
		var pos := Vector3(x, y, z)
		c["pos"] = pos
		var dir := ((b - a) if phase <= 1.0 else (a - b))
		dir.y = 0.0
		var basis := Basis(Vector3.UP, atan2(-dir.x, -dir.z)) if dir.length_squared() > 1.0 else Basis.IDENTITY
		for wi in range(3):
			var inst_idx := ci * 3 + wi
			var zoff := -45.0 * float(wi)
			var w_p := pos + basis * Vector3(0.0, 12.0, zoff)
			var w_b := pos + basis * Vector3(0.0, 26.0, zoff)
			pm.set_instance_transform(inst_idx, Transform3D(basis, w_p))
			bm.set_instance_transform(inst_idx, Transform3D(basis, w_b))


func _process(dt: float) -> void:
	_sim_t += dt
	KMegalith.update_lunar_phase(_mega_mats, sky_node, "double")
	step_caravans(dt)
