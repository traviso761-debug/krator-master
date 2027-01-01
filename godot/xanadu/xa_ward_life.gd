extends RefCounted
## CITADEL-HARMONIZED WARD EXTERIOR LIFE FOR OPEN-WORLD EREHWON (`godot/xanadu/xa_ward_life.gd`)
## Brings the vibrant ward-by-ward visual character of `citadel/cd_town.gd` onto the open-world kit city:
##   1. Canonical 7-Ward Pigment & Trade Identity (`ward_info(x, z)` matching `cd_town.gd::ward` around `TOWN_Z = 404.0`);
##   2. Ward-Dyed Cloth Market Awnings & Tiered Heaped Trade Baskets outside active street-front shophouses & bazaars;
##   3. Hillside Lower-Lane Undercroft Portals (`below_0` donkey cargo arch, `below_1` shuttered shop counter,
##      `below_2` artisan door & stone bench) set flush into tall `XsLakePlinths` retaining walls (`drop >= 2.85 m`);
##   4. Flat-Roof Drying Mats (chillies, saffron, apricots, dyed indigo/cochineal wool) & Timber Drying Lines;
##   5. Inter-Roof Prayer-Flag Strings spanning narrow hillside lanes (`18 .. 38 m`) + `cd_plume.gdshader` Hearth Smoke.
## Batched into < 10 Tier-0 meshes across the entire city (~12 ms on worker thread, zero extra physics bodies on upper roofs).

const CdPlace := preload("res://citadel/cd_place.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const PLUME_SHADER := preload("res://citadel/shaders/cd_plume.gdshader")

const TOWN_Z := 404.0   # Citadel plan origin Z in Erehwon City coordinates


## Canonical 7 wards of Erehwon City in town coordinates `(x, z)`, returning `{id, name, subfaction, colors, goods_colors}`
static func ward_info(x: float, z: float) -> Dictionary:
	var zz := z - TOWN_Z
	if zz < -372.0:
		return {
			"id": "harbour",
			"name": "Lake Gate Harbour Ward",
			"subfaction": "Lake Erehwon Mariners & Barge Guilds",
			"awning": Color(0.14, 0.32, 0.62),
			"accent": Color(0.88, 0.86, 0.80),
			"goods": [Color(0.72, 0.66, 0.52), Color(0.42, 0.50, 0.56), Color(0.82, 0.54, 0.22)],
		}
	if zz < -258.0:
		var west_bz := x < 0.0
		return {
			"id": "bazaar_west" if west_bz else "bazaar_east",
			"name": "Lower Spice & Caravan Bazaar" if west_bz else "Lower Silk & Draper Souk",
			"subfaction": "Grand Bazaar Factors & Spice Guild" if west_bz else "Silk Drapers & Kashi Guild",
			"awning": Color(0.82, 0.34, 0.12) if west_bz else Color(0.86, 0.58, 0.10),
			"accent": Color(0.68, 0.14, 0.18) if west_bz else Color(0.14, 0.52, 0.56),
			"goods": [Color(0.90, 0.54, 0.06), Color(0.68, 0.12, 0.14), Color(0.24, 0.46, 0.14), Color(0.84, 0.68, 0.34)],
		}
	if absf(x) < 420.0 and zz < -180.0:
		var band := 0 if zz < -236.0 else (1 if zz < -210.0 else 2)
		var bnames := ["Turquoise Terrace Ward", "Orpiment Terrace Ward", "Rose Terrace Ward"]
		var bcols := [Color(0.14, 0.54, 0.56), Color(0.84, 0.58, 0.14), Color(0.74, 0.32, 0.38)]
		return {
			"id": ["terrace_turq", "terrace_orpi", "terrace_rose"][band],
			"name": bnames[band],
			"subfaction": "Imperial Terrace Burghers & Guild Clerks",
			"awning": bcols[band],
			"accent": Color(0.90, 0.86, 0.78),
			"goods": [Color(0.86, 0.56, 0.12), Color(0.66, 0.14, 0.16), Color(0.18, 0.52, 0.54)],
		}
	if absf(x) < 240.0 and zz < 0.0:
		return {
			"id": "citadel_approach",
			"name": "Golden Way & Chancery Approach",
			"subfaction": "Chancery Scribes, Goldsmiths & Court Purveyors",
			"awning": Color(0.16, 0.28, 0.58) if zz < -68.0 else Color(0.64, 0.16, 0.18),
			"accent": Color(0.88, 0.70, 0.24),
			"goods": [Color(0.88, 0.68, 0.20), Color(0.68, 0.14, 0.16), Color(0.20, 0.48, 0.56)],
		}
	if zz > 246.0 and absf(x) < 450.0:
		var blk := posmod(floori((x + 420.0) / 131.0) * 3 + floori((zz - 252.0) / 93.0) * 5, 4)
		var ucols := [Color(0.78, 0.54, 0.16), Color(0.70, 0.30, 0.36), Color(0.18, 0.40, 0.62), Color(0.28, 0.54, 0.34)]
		return {
			"id": "upper_grid",
			"name": "Upper Citadel Grid & Orchard Quarters",
			"subfaction": "Upper Ward Households & Orcharders",
			"awning": ucols[blk],
			"accent": Color(0.88, 0.85, 0.78),
			"goods": [Color(0.84, 0.66, 0.34), Color(0.32, 0.54, 0.20), Color(0.74, 0.22, 0.18)],
		}
	if x < 0.0:
		return {
			"id": "west_fondaco",
			"name": "West Fondaco & Embassy Quarter",
			"subfaction": "Chartered Caravan Fondacos & Foreign Missions",
			"awning": Color(0.76, 0.38, 0.20),
			"accent": Color(0.46, 0.24, 0.48),
			"goods": [Color(0.86, 0.52, 0.08), Color(0.52, 0.24, 0.12), Color(0.78, 0.68, 0.44)],
		}
	return {
		"id": "east_artisans",
		"name": "East Artisans, Kilns & Scrap Ward",
		"subfaction": "Master Weavers, Potters & Salvage Artificers",
		"awning": Color(0.22, 0.50, 0.38),
		"accent": Color(0.80, 0.52, 0.16),
		"goods": [Color(0.18, 0.54, 0.56), Color(0.78, 0.44, 0.22), Color(0.84, 0.62, 0.14)],
	}


static func _hash01(seed_s: String) -> float:
	var h := 2166136261
	for b: int in seed_s.to_utf8_buffer():
		h = ((h ^ b) * 16777619) & 0xFFFFFFFF
	h ^= h >> 16
	h = (h * 0x85EBCA6B) & 0xFFFFFFFF
	h ^= h >> 13
	return float(h & 0xFFFFFF) / 16777216.0


static func _add_colored_box(st: SurfaceTool, xf: Transform3D, size: Vector3, col: Color) -> void:
	var hx := size.x * 0.5
	var hy := size.y * 0.5
	var hz := size.z * 0.5
	var corners := [
		xf * Vector3(-hx, -hy, -hz), xf * Vector3(hx, -hy, -hz), xf * Vector3(hx, -hy, hz), xf * Vector3(-hx, -hy, hz),
		xf * Vector3(-hx, hy, -hz),  xf * Vector3(hx, hy, -hz),  xf * Vector3(hx, hy, hz),  xf * Vector3(-hx, hy, hz),
	]
	var faces := [
		[[4, 5, 6, 7], xf.basis.y],
		[[0, 3, 2, 1], -xf.basis.y],
		[[3, 7, 6, 2], xf.basis.z],
		[[1, 5, 4, 0], -xf.basis.z],
		[[2, 6, 5, 1], xf.basis.x],
		[[0, 4, 7, 3], -xf.basis.x],
	]
	st.set_color(col)
	for f: Array in faces:
		var q: Array = f[0]
		var nrm: Vector3 = (f[1] as Vector3).normalized()
		st.set_normal(nrm)
		st.set_uv(Vector2(0, 0)); st.add_vertex(corners[q[0]])
		st.set_uv(Vector2(1, 0)); st.add_vertex(corners[q[1]])
		st.set_uv(Vector2(1, 1)); st.add_vertex(corners[q[2]])
		st.set_uv(Vector2(0, 0)); st.add_vertex(corners[q[0]])
		st.set_uv(Vector2(1, 1)); st.add_vertex(corners[q[2]])
		st.set_uv(Vector2(0, 1)); st.add_vertex(corners[q[3]])


static func _add_cloth_quad(st: SurfaceTool, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, col: Color) -> void:
	var nrm := (p1 - p0).cross(p3 - p0).normalized()
	if nrm.length_squared() < 1e-6:
		nrm = Vector3.UP
	st.set_color(col)
	st.set_normal(nrm)
	st.set_uv(Vector2(0, 0)); st.add_vertex(p0)
	st.set_uv(Vector2(1, 0)); st.add_vertex(p1)
	st.set_uv(Vector2(1, 1)); st.add_vertex(p2)
	st.set_uv(Vector2(0, 0)); st.add_vertex(p0)
	st.set_uv(Vector2(1, 1)); st.add_vertex(p2)
	st.set_uv(Vector2(0, 1)); st.add_vertex(p3)
	# Backface so cloth awnings, drying lines & prayer flags render cleanly from both below and above
	st.set_normal(-nrm)
	st.set_uv(Vector2(0, 0)); st.add_vertex(p0)
	st.set_uv(Vector2(1, 1)); st.add_vertex(p2)
	st.set_uv(Vector2(1, 0)); st.add_vertex(p1)
	st.set_uv(Vector2(0, 0)); st.add_vertex(p0)
	st.set_uv(Vector2(0, 1)); st.add_vertex(p3)
	st.set_uv(Vector2(1, 1)); st.add_vertex(p2)


static func _make_vertex_tinted_cloth_mat() -> StandardMaterial3D:
	var hlp := XaPbrMaterials.get_helper()
	var m: StandardMaterial3D = null
	if hlp != null:
		m = hlp.call("make_uv_material", "cloth.linen.natural", Vector2(2.0, 2.0), Color.WHITE) as StandardMaterial3D
	if m == null:
		m = StandardMaterial3D.new()
	else:
		m = m.duplicate() as StandardMaterial3D
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = false
	m.roughness = 0.86
	return m


static func build(parent: Node3D, lots: Array, h_fn: Callable, lot_roles: Dictionary = {}) -> Dictionary:
	if OS.get_cmdline_user_args().has("--no-ward-life"):
		return {"enabled": false}
	var t0 := Time.get_ticks_msec()
	var root := Node3D.new()
	root.name = "WardExteriorLife"
	parent.add_child(root)

	var pal := XaPbrMaterials.get_palette()
	var st_cloth := SurfaceTool.new(); st_cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_wood := SurfaceTool.new();  st_wood.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_stone := SurfaceTool.new(); st_stone.begin(Mesh.PRIMITIVE_TRIANGLES)

	var n_cloth := 0
	var n_wood := 0
	var n_stone := 0
	var awnings := 0
	var undercrofts := 0
	var roof_life := 0
	var flag_spans := 0

	var flat_roofs: Array = []
	var smoke_pts: Array = []

	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if bool(L.get("garden", false)) or bool(L.get("bridge", false)) or bool(L.get("gate", false)):
			continue
		var lid := str(L.get("id", ""))
		var key := str(L.get("key", ""))
		var bkey := key.get_slice("~", 0)
		if bkey in ["xa_quay", "xa_harbour_quay", "xa_ghat", "xa_slate_wall", "xa_orchard_plot", "xa_corral", "xa_drydock", "xa_slipway"]:
			continue
		var lx := float(L["x"])
		var ly := float(L["y"])
		var lz := float(L["z"])
		var lw := float(L.get("w", 10.0))
		var ld := float(L.get("d", 10.0))
		var rx_p: Dictionary = L.get("rx_plan", {})
		var lh := float(rx_p.get("h_vis", L.get("h", 6.0)))
		var lry := float(L.get("ry", 0.0))
		var basis := Basis(Vector3.UP, lry)
		var origin := Vector3(lx, ly, lz)
		var winfo := ward_info(lx, lz)
		var role_d: Dictionary = lot_roles.get(lid, {})
		var cat := str(role_d.get("category", ""))

		# 1. Ward-Dyed Street Awnings & Heaped Baskets on Shophouses, Bazaars & Taverns
		if cat in ["shophouse", "bazaar", "tavern"] and lw >= 7.0:
			var h0 := _hash01(lid + "|awn")
			var awn_col: Color = (winfo["awning"] as Color) if h0 < 0.72 else (winfo["accent"] as Color)
			var aw_w := clampf(lw * 0.42, 3.2, 6.8)
			var side_u := (-lw * 0.22 if h0 < 0.5 else lw * 0.22) if lw > 12.0 else 0.0
			# Keep central 2.2 m door portal uncovered if centered, or mount awning high at +2.78 m dropping to +2.28 m
			var z_wall := ld * 0.5 + 0.06
			var z_out := z_wall + 1.45
			var y_top := 2.86
			var y_tip := 2.30
			var p0 := origin + basis * Vector3(side_u - aw_w * 0.5, y_top, z_wall)
			var p1 := origin + basis * Vector3(side_u + aw_w * 0.5, y_top, z_wall)
			var p2 := origin + basis * Vector3(side_u + aw_w * 0.5, y_tip, z_out)
			var p3 := origin + basis * Vector3(side_u - aw_w * 0.5, y_tip, z_out)
			_add_cloth_quad(st_cloth, p0, p1, p2, p3, awn_col)
			# Front hanging valance strip
			var p2v := p2 - Vector3(0.0, 0.20, 0.0)
			var p3v := p3 - Vector3(0.0, 0.20, 0.0)
			_add_cloth_quad(st_cloth, p3, p2, p2v, p3v, (winfo["accent"] as Color))
			n_cloth += 2
			# Timber strut poles supporting awning
			for su: float in [-0.46, 0.46]:
				var sx_u := side_u + su * aw_w
				var strut_c := origin + basis * Vector3(sx_u, 2.12, z_wall + 0.72)
				var strut_b := basis * Basis(Vector3.RIGHT, deg_to_rad(32.0))
				_add_colored_box(st_wood, Transform3D(strut_b, strut_c), Vector3(0.06, 0.06, 1.55), Color.WHITE)
				n_wood += 1
			# Low display bench & 3 heaped ward-good baskets tucked right against the shopfront wall (off the doorway & road)
			var bx_u := (-lw * 0.28) if side_u >= 0.0 else (lw * 0.28)
			if absf(bx_u) > 1.8:
				var bench_p := origin + basis * Vector3(bx_u, 0.28, z_wall + 0.36)
				_add_colored_box(st_wood, Transform3D(basis, bench_p), Vector3(1.95, 0.56, 0.62), Color.WHITE)
				n_wood += 1
				var gcols: Array = winfo["goods"]
				for bi in 3:
					var bu := bx_u + (float(bi) - 1.0) * 0.58
					var bp := origin + basis * Vector3(bu, 0.64, z_wall + 0.36)
					_add_colored_box(st_wood, Transform3D(basis, bp), Vector3(0.46, 0.16, 0.46), Color(0.76, 0.60, 0.38))
					_add_colored_box(st_cloth, Transform3D(basis, bp + Vector3(0.0, 0.12, 0.0)), Vector3(0.38, 0.15, 0.38), gcols[(bi + int(h0 * 7.0)) % gcols.size()] as Color)
					n_wood += 1
					n_cloth += 1
			awnings += 1

		# 2. Hillside Lower-Lane Undercroft Doors (`cd_town.gd::_below`) where the downhill plinth drops >= 2.85 m!
		var front_probe := origin + basis * Vector3(0.0, 0.0, ld * 0.5 + 0.85)
		var g_front := float(h_fn.call(front_probe.x, front_probe.z))
		var drop := ly - g_front
		if drop >= 2.85 and drop <= 11.5 and lw >= 8.0:
			var uk := int(_hash01(lid + "|under") * 3.0) % 3
			var u_off := (_hash01(lid + "|uo") - 0.5) * lw * 0.34
			var sill := Vector3(lx, g_front + 0.04, lz) + basis * Vector3(u_off, 0.0, ld * 0.5 + 0.16)
			# Dressed stone portal surround + recessed dark timber door + stone threshold step (+ bench for kind 2, shutter counter for kind 1)
			var dw := 2.05 if uk == 0 else (2.85 if uk == 1 else 1.25)
			var dh := 2.35 if uk == 0 else 2.10
			_add_colored_box(st_stone, Transform3D(basis, sill + Vector3(0.0, dh * 0.5, 0.0)), Vector3(dw + 0.46, dh + 0.28, 0.28), Color.WHITE)
			_add_colored_box(st_stone, Transform3D(basis, sill + basis * Vector3(0.0, 0.08, 0.22)), Vector3(dw + 0.65, 0.18, 0.48), Color.WHITE)
			_add_colored_box(st_wood, Transform3D(basis, sill + basis * Vector3(0.0, dh * 0.48, 0.06)), Vector3(dw - 0.08, dh - 0.10, 0.24), Color(0.46, 0.30, 0.18))
			n_stone += 2
			n_wood += 1
			if uk == 1:
				# Folded-down timber counter & ward awning over lower-lane cellar shop!
				_add_colored_box(st_wood, Transform3D(basis, sill + basis * Vector3(0.0, 0.84, 0.34)), Vector3(dw - 0.15, 0.10, 0.58), Color.WHITE)
				var ap0 := sill + basis * Vector3(-dw * 0.55, 2.38, 0.10)
				var ap1 := sill + basis * Vector3(dw * 0.55, 2.38, 0.10)
				var ap2 := sill + basis * Vector3(dw * 0.55, 1.96, 1.15)
				var ap3 := sill + basis * Vector3(-dw * 0.55, 1.96, 1.15)
				_add_cloth_quad(st_cloth, ap0, ap1, ap2, ap3, winfo["awning"] as Color)
				n_wood += 1
				n_cloth += 1
			elif uk == 2 and lw >= 11.0:
				# Stone neighbour bench beside lower-lane weaver/lodger door
				_add_colored_box(st_stone, Transform3D(basis, sill + basis * Vector3(dw * 0.5 + 1.05, 0.24, 0.24)), Vector3(1.55, 0.48, 0.48), Color.WHITE)
				n_stone += 1
			undercrofts += 1

		# 3. Flat-Roof Drying Mats, Dyed Cloth Lines & Prayer-Flag Anchors (only on flat-roofed vernacular kits!)
		var flat_kit := bkey.begins_with("xa_poor") or bkey.begins_with("xa_mid") or bkey.begins_with("xa_andean") \
			or bkey.begins_with("xa_atl_") or bkey.begins_with("qb_row") or bkey == "qb_corner_house"
		if flat_kit and lw >= 6.5 and ld >= 6.5:
			var r_top := ly + lh
			flat_roofs.append([Vector3(lx, r_top, lz), lry, lw, ld, winfo])
			var hr := _hash01(lid + "|roof")
			if hr < 0.46:
				var gcols_r: Array = winfo["goods"]
				for mi in 2:
					var mu := (_hash01(lid + "|rmu" + str(mi)) - 0.5) * (lw * 0.46)
					var mv := (_hash01(lid + "|rmv" + str(mi)) - 0.5) * (ld * 0.46)
					var mp := Vector3(lx, r_top + 0.04, lz) + basis * Vector3(mu, 0.0, mv)
					_add_colored_box(st_cloth, Transform3D(basis * Basis(Vector3.UP, hr * 0.5), mp), Vector3(1.45, 0.05, 1.05), gcols_r[mi % gcols_r.size()] as Color)
					n_cloth += 1
				if lw >= 8.5 and hr < 0.26:
					var lx0 := -lw * 0.30
					var lx1 := lw * 0.30
					_add_colored_box(st_wood, Transform3D(basis, Vector3(lx, r_top + 0.95, lz) + basis * Vector3(lx0, 0.0, 0.0)), Vector3(0.08, 1.9, 0.08), Color.WHITE)
					_add_colored_box(st_wood, Transform3D(basis, Vector3(lx, r_top + 0.95, lz) + basis * Vector3(lx1, 0.0, 0.0)), Vector3(0.08, 1.9, 0.08), Color.WHITE)
					n_wood += 2
					var cl_a := Vector3(lx, r_top + 1.75, lz) + basis * Vector3(lx0 + 0.25, 0.0, 0.0)
					var cl_b := Vector3(lx, r_top + 1.75, lz) + basis * Vector3(lx1 - 0.25, 0.0, 0.0)
					_add_cloth_quad(st_cloth, cl_a, cl_b, cl_b - Vector3(0, 1.05, 0.08), cl_a - Vector3(0, 1.05, 0.08), winfo["awning"] as Color)
					n_cloth += 1
				roof_life += 1

		# 4. Hearth, Bakery Oven, Forge & Bathhouse Drifting Smoke Plumes
		var smoke_chance := 0.28 if cat in ["workshop", "tavern"] else 0.042
		if smoke_pts.size() < 64 and _hash01(lid + "|smoke") < smoke_chance:
			var sp := Vector3(lx, ly + lh + 0.25, lz) + basis * Vector3((_hash01(lid + "|sx") - 0.5) * lw * 0.35, 0.0, (_hash01(lid + "|sz") - 0.5) * ld * 0.35)
			smoke_pts.append([sp, 0.80 + 0.65 * _hash01(lid + "|ssc"), _hash01(lid + "|sph")])

	# 5. Inter-Roof Five-Colour Prayer Flag Strings across Narrow Hillside Lanes (`cd_town.gd::_flags`)
	var flag_cols := [
		Color(0.16, 0.34, 0.68), # blue
		Color(0.92, 0.90, 0.84), # white
		Color(0.76, 0.18, 0.16), # cinnabar
		Color(0.18, 0.54, 0.36), # malachite
		Color(0.88, 0.62, 0.12), # orpiment
	]
	for i in range(0, flat_roofs.size(), 2):
		if flag_spans >= 110:
			break
		var ra: Array = flat_roofs[i]
		var pa: Vector3 = ra[0]
		if _hash01("flg|" + str(i)) > 0.36:
			continue
		for j in range(i + 1, mini(i + 28, flat_roofs.size())):
			var rb: Array = flat_roofs[j]
			var pb: Vector3 = rb[0]
			var dist_xz := Vector2(pa.x - pb.x, pa.z - pb.z).length()
			if dist_xz >= 17.5 and dist_xz <= 34.0 and absf(pa.y - pb.y) < 5.5:
				var a_anc := pa + Vector3(0.0, 1.35, 0.0)
				var b_anc := pb + Vector3(0.0, 1.35, 0.0)
				var n_fl := 9
				for fk in n_fl:
					var t0_f := (float(fk) + 0.15) / float(n_fl)
					var t1_f := (float(fk) + 0.72) / float(n_fl)
					var sag0 := 0.85 * sin(PI * t0_f)
					var sag1 := 0.85 * sin(PI * t1_f)
					var fp0 := a_anc.lerp(b_anc, t0_f) - Vector3(0.0, sag0, 0.0)
					var fp1 := a_anc.lerp(b_anc, t1_f) - Vector3(0.0, sag1, 0.0)
					_add_cloth_quad(st_cloth, fp0, fp1, fp1 - Vector3(0.0, 0.46, 0.06), fp0 - Vector3(0.0, 0.46, 0.06), flag_cols[fk % 5])
					n_cloth += 1
				flag_spans += 1
				break

	if n_cloth > 0:
		var mi_c := MeshInstance3D.new()
		mi_c.name = "WardAwningsAndFlags"
		mi_c.mesh = st_cloth.commit()
		mi_c.material_override = _make_vertex_tinted_cloth_mat()
		mi_c.visibility_range_end = 420.0
		mi_c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi_c)
	if n_wood > 0:
		var mi_w := MeshInstance3D.new()
		mi_w.name = "WardTimberFrames"
		mi_w.mesh = st_wood.commit()
		mi_w.material_override = pal["timber_beam"] as Material
		mi_w.visibility_range_end = 320.0
		root.add_child(mi_w)
	if n_stone > 0:
		var mi_s := MeshInstance3D.new()
		mi_s.name = "WardUndercroftPortals"
		mi_s.mesh = st_stone.commit()
		mi_s.material_override = pal["ashlar_plinth"] as Material
		mi_s.visibility_range_end = 420.0
		root.add_child(mi_s)

	if not smoke_pts.is_empty():
		_build_smoke_multimesh(root, smoke_pts)

	return {
		"enabled": true,
		"awnings": awnings,
		"undercrofts": undercrofts,
		"roof_life": roof_life,
		"prayer_flag_spans": flag_spans,
		"smoke_plumes": smoke_pts.size(),
		"ms": Time.get_ticks_msec() - t0,
	}


static func _build_smoke_multimesh(parent: Node3D, at: Array) -> void:
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var U := PackedVector2Array()
	var I := PackedInt32Array()
	const H := 16.0
	const SEG := 8
	for pl in 3:
		var ang := PI * float(pl) / 3.0
		var ca := cos(ang)
		var sa := sin(ang)
		var nrm := Vector3(-sa, 0.0, ca)
		var base := V.size()
		for j in SEG + 1:
			var t := float(j) / float(SEG)
			var hw := lerpf(0.36, 3.0, pow(t, 0.78))
			var dx := 4.2 * t * t + 0.50 * sin(t * PI * 1.6)
			var dz := -2.0 * t * t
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
	for i in at.size():
		var q: Array = at[i]
		var sc := float(q[1])
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(sc, sc, sc)), q[0] as Vector3))
		mm.set_instance_custom_data(i, Color(0.0, 0.0, 0.0, float(q[2])))
	var mat := ShaderMaterial.new()
	mat.shader = PLUME_SHADER
	var mi := MultiMeshInstance3D.new()
	mi.name = "WardHearthSmoke"
	mi.multimesh = mm
	mi.material_override = mat
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 1400.0
	parent.add_child(mi)
