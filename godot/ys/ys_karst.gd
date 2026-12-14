extends RefCounted
## Krabi / Phang Nga / k-guilin 3D Overhanging Karst, Enclosed Hongs, Travertine Gorge & Turquoise Lagoon Builder
## (`godot/ys/ys_karst.gd`).
##
## Builds the true 3D carbonate landforms recorded in `godot/data/ys/ground.json` (`meta["krabi"]`):
##   1. 47+ Undercut Sea-Notch Limestone Towers & Fengcong Ridges (concave y=0 tidal bio-erosion visors,
##      vertical dissolution fluting, horizontal bedding ledges, domed or landmark-flat crowns, sea-cave arches).
##   2. Two Enclosed "Hongs" (The Sacred Hong of the Deep & The Naval Wet-Pen Cove) meshed via `KHykSdf`
##      smooth-boolean Elastic Surface Nets so watercraft and swimmers pass cleanly through the waterline cave arches.
##   3. Ten Stepped Semuc-Champey Travertine Rimstone Terrace Dams & Turquoise Held-Water Basins descending the NW gorge.
##   4. High-detail Bathymetric Krabi Lagoon Water Surface (`hyk_water_lagoon.gdshader`) over the +-2,400 m near basin.

const KHykSdf := preload("res://krator/khyk_sdf.gd")
const KHyk := preload("res://krator/khykkousoi.gd")
const SHELL_SHADER := preload("res://krator/hyk_shell.gdshader")
const WATER_SHADER := preload("res://krator/hyk_water_lagoon.gdshader")

var mats := {}
var stack_surfaces: Array = []   # [{id, zone, mesh: ArrayMesh, xform: Transform3D, top_y: float, r: float, x: float, z: float, flat: bool}]
var stats := {
	"stacks": 0,
	"hongs": 0,
	"travertine_pools": 0,
	"tris": 0,
	"colliders": 0,
}


static func _hash2(x: float, z: float, s: float) -> float:
	var v := sin(x * 12.9898 + z * 78.233 + s * 37.719) * 43758.5453
	return v - floorf(v)


static func _vnoise2(x: float, z: float, s: float) -> float:
	var ix := floorf(x)
	var iz := floorf(z)
	var fx := x - ix
	var fz := z - iz
	var ux := fx * fx * (3.0 - 2.0 * fx)
	var uz := fz * fz * (3.0 - 2.0 * fz)
	var a := _hash2(ix, iz, s)
	var b := _hash2(ix + 1.0, iz, s)
	var c := _hash2(ix, iz + 1.0, s)
	var d := _hash2(ix + 1.0, iz + 1.0, s)
	return lerpf(lerpf(a, b, ux), lerpf(c, d, ux), uz)


static func _fbm2(x: float, z: float, s: float) -> float:
	return (_vnoise2(x, z, s) * 0.55 + _vnoise2(x * 2.13, z * 2.13, s + 11.0) * 0.30 + _vnoise2(x * 4.37, z * 4.37, s + 23.0) * 0.15) - 0.5


func ensure_materials(repo_root: String) -> void:
	if not mats.is_empty():
		return
	var ys_tex := repo_root.path_join("settlements/ys/tex")
	var nwb_tex := repo_root.path_join("biomes/nwbay/tex")
	var kg_tex := repo_root.path_join("biomes/k-guilin/tex")

	# 1. nwbay-karst grey-cream bedded limestone with ochre drip streaks & intertidal hkCrust oyster/barnacle band
	var sm_limestone := ShaderMaterial.new()
	sm_limestone.shader = SHELL_SHADER
	sm_limestone.resource_name = "ys_nwbay_karst"
	var wall_alb := "%s/rock.wall.albedo.webp" % kg_tex
	var wall_nrm := "%s/rock.wall.normal.webp" % kg_tex
	var wall_rgh := "%s/rock.wall.rough.webp" % kg_tex
	if not FileAccess.file_exists(wall_alb):
		wall_alb = "%s/concreteR.albedo.webp" % ys_tex
		wall_nrm = "%s/concreteR.normal.webp" % ys_tex
		wall_rgh = "%s/concreteR.rough.webp" % ys_tex
	sm_limestone.set_shader_parameter("albedo_tex", KratorCook.texture_file(wall_alb, "albedo"))
	sm_limestone.set_shader_parameter("normal_tex", KratorCook.texture_file(wall_nrm, "normal"))
	sm_limestone.set_shader_parameter("rough_tex", KratorCook.texture_file(wall_rgh, "data"))
	sm_limestone.set_shader_parameter("crust_albedo", KratorCook.texture_file("%s/hkCrust.albedo.webp" % ys_tex, "albedo"))
	sm_limestone.set_shader_parameter("crust_normal", KratorCook.texture_file("%s/hkCrust.normal.webp" % ys_tex, "normal"))
	sm_limestone.set_shader_parameter("crust_rough", KratorCook.texture_file("%s/hkCrust.rough.webp" % ys_tex, "data"))
	sm_limestone.set_shader_parameter("host_albedo", KratorCook.texture_file("%s/concreteR.albedo.webp" % ys_tex, "albedo"))
	sm_limestone.set_shader_parameter("host_normal", KratorCook.texture_file("%s/concreteR.normal.webp" % ys_tex, "normal"))
	sm_limestone.set_shader_parameter("host_rough", KratorCook.texture_file("%s/concreteR.rough.webp" % ys_tex, "data"))
	sm_limestone.set_shader_parameter("tile_m", Vector2(9.5, 9.5))
	sm_limestone.set_shader_parameter("base_tint", Vector3(0.43, 0.41, 0.38))
	sm_limestone.set_shader_parameter("warm_accent", Vector3(0.70, 0.42, 0.22))   # Krabi rust-ochre drip curtains
	sm_limestone.set_shader_parameter("source_mean", 0.56)
	sm_limestone.set_shader_parameter("tint_keep", 0.24)
	sm_limestone.set_shader_parameter("rough_base", 0.90)
	sm_limestone.set_shader_parameter("growth_ring_amp", 0.28)
	sm_limestone.set_shader_parameter("growth_ring_freq", 0.62)                    # Crisp horizontal carbonate strata
	sm_limestone.set_shader_parameter("barnacle_relief", 0.24)
	sm_limestone.set_shader_parameter("sss_amount", 0.02)
	sm_limestone.set_shader_parameter("nacre_amount", 0.0)
	sm_limestone.set_shader_parameter("clearcoat_amount", 0.0)
	sm_limestone.set_shader_parameter("sea_level_y", 0.0)
	sm_limestone.set_shader_parameter("splash_encrust_m", 5.4)
	sm_limestone.set_shader_parameter("crust_tint", Vector3(0.18, 0.16, 0.13))
	sm_limestone.set_shader_parameter("use_cavity_uv", 0.0)
	mats["karst_limestone"] = sm_limestone

	# 2. Travertine sinter rimstone material + full Hykkousoi material dictionary
	KHyk.build_materials(repo_root, mats)

	# 3. Krabi Lagoon Bathymetric Water ShaderMaterial
	var wm := ShaderMaterial.new()
	wm.shader = WATER_SHADER
	wm.resource_name = "ys_krabi_lagoon_water"
	wm.set_shader_parameter("sea_level_y", 0.0)
	wm.set_shader_parameter("shallow_color", Vector3(0.14, 0.78, 0.68))
	wm.set_shader_parameter("mid_color", Vector3(0.035, 0.42, 0.49))
	wm.set_shader_parameter("deep_color", Vector3(0.010, 0.11, 0.22))
	wm.set_shader_parameter("depth_beer", 0.19)
	wm.set_shader_parameter("foam_width", 0.95)
	wm.set_shader_parameter("wave_amp", 0.05)
	mats["lagoon_water"] = wm

	# Check optional nwbay moss/top reference so nwb_tex is validated if present
	if FileAccess.file_exists("%s/rock.top.albedo.webp" % nwb_tex):
		mats["has_nwbay_tex"] = true


func build(terrain_root: Node3D, water_root: Node3D, ground: RefCounted, repo_root: String) -> void:
	ensure_materials(repo_root)
	var meta: Dictionary = ground.get("meta") if ground != null else {}
	var kr: Dictionary = meta.get("krabi", {}) if meta.get("krabi") is Dictionary else {}
	if kr.is_empty():
		return

	var karst_root := Node3D.new()
	karst_root.name = "KrabiKarstAndGorge"
	terrain_root.add_child(karst_root)

	var body := StaticBody3D.new()
	body.name = "KarstColliders"
	karst_root.add_child(body)

	# 1. Build all 3D overhanging sea-notch karst stacks & inland fenglin towers
	var stacks: Array = kr.get("karst_stacks", [])
	for st_v: Variant in stacks:
		var st: Dictionary = st_v
		if st.has("sea_tunnel"):
			_build_tunneled_stack_sdf(karst_root, body, st)
		else:
			_build_notched_stack(karst_root, body, st, ground)

	# 2. Build the two enclosed Hongs (The Sacred Hong & The Naval Wet-Pen Cove) via KHykSdf smooth booleans
	var hongs: Array = kr.get("hongs", [])
	for hg_v: Variant in hongs:
		_build_hong_sdf(karst_root, body, hg_v as Dictionary)

	# 3. Build the 10 stepped Semuc-Champey travertine rimstone dams & turquoise cascade pools
	var pools: Array = kr.get("travertine_pools", [])
	_build_travertine_gorge(karst_root, water_root, body, pools)

	# 4. Build the high-detail turquoise bathymetric lagoon water sheet over the +-2,400 m near basin
	_build_lagoon_water_sheet(water_root)


## Analytic 3D overhanging Krabi/k-guilin limestone stack with deep y=0 tidal bio-erosion visor & craggy multi-peak crown
func _build_notched_stack(parent: Node3D, body: StaticBody3D, st: Dictionary, ground: RefCounted) -> void:
	var cx := float(st["x"])
	var cz := float(st["z"])
	var r0 := float(st["r"])
	var ecc := maxf(1.0, float(st.get("e", 1.0)))
	var az := float(st.get("a", 0.0))
	var h_top := float(st["h"])
	var is_flat := bool(st.get("flat", false))
	var notch_m := float(st.get("notch_m", 4.2))
	var zone := str(st.get("zone", "lagoon_sea"))
	var base_g: float = float(ground.call("height_at", cx, cz)) if ground != null else -4.0
	var y_bot := minf(base_g - 5.0, -9.0 if base_g < 1.5 else base_g - 4.5)
	var is_marine := (base_g < 2.6)

	var nu := 52 if r0 * ecc < 95.0 else 64
	# rows: the strata benches repeat every ~11 m (sin(y * 0.56)); a fixed 34 rows put ~5.5 m between rows on the tall
	# towers, two per bench, and the benches aliased into a sawtooth of folded facets. Keep the wall rows <= 2.2 m apart
	var nv := clampi(ceili((h_top * 0.88 - y_bot) / 2.2 / 0.82), 34, 110)
	var verts := PackedVector3Array()
	var nrms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var cols := PackedColorArray()
	var indices := PackedInt32Array()

	var sd := absf(cx * 0.13 + cz * 0.07) + r0
	var eval_pt := func(u_ang: float, v_t: float) -> Vector3:
		var th := u_ang * TAU
		# Bold angular buttresses & deep vertical karst dissolution chutes!
		var plan_amp := 0.08 if is_flat else 0.28
		var buttress := 0.11 * absf(sin(th * 3.0 + sd * 0.7)) - 0.07 * maxf(0.0, cos(th * 7.0 - sd * 1.3))
		var fluting := 0.055 * sin(th * 11.0 + sd) + 0.032 * cos(th * 19.0 - sd * 1.7)
		var wander := 1.0 + plan_amp * _fbm2(cos(th) * 2.1 + sd * 0.1, sin(th) * 2.1 - sd * 0.1, sd) + (buttress + fluting) * (0.35 if is_flat else 1.0)

		# Asymmetric multi-pinnacle crown modulation (3-5 jagged sub-spires per wild stack!)
		var peak_mod := (
			0.55 * maxf(0.0, sin(th * 2.0 + sd * 1.1))
			+ 0.35 * maxf(0.0, cos(th * 3.0 - sd * 0.8))
			+ 0.22 * absf(sin(th * 5.0 + sd * 2.3))
		)
		var local_h := h_top if is_flat else h_top * (0.74 + 0.32 * peak_mod)

		var y: float
		var rad_scale: float
		if v_t <= 0.82:
			var wt := v_t / 0.82
			y = lerpf(y_bot, local_h * (0.95 if is_flat else 0.88), wt)
			# Sheer vertical Krabi tower profile with slight upper overhang & crisp horizontal strata benches every ~11 m
			var taper := 1.02 + 0.05 * sin(wt * PI) - 0.14 * pow(wt, 1.8)
			var step_ledge := 0.042 * tanh(sin(y * 0.56) * 2.6)
			rad_scale = taper + step_ledge
			if is_marine and notch_m > 0.1:
				# Deep concave bio-erosion overhang visor centered at y = +0.85 m!
				var dy_n := (y - 0.85) / 2.35
				var notch_k := exp(-dy_n * dy_n)
				var notch_frac := clampf((notch_m * 2.3) / maxf(r0, 14.0), 0.24, 0.44)
				rad_scale -= notch_frac * notch_k
		else:
			# Craggy pinnacle summit closure (`v_t` in 0.82..1.0)
			var ct := (v_t - 0.82) / 0.18
			var rim_y := local_h * (0.95 if is_flat else 0.88)
			var rim_scale := (1.02 - 0.14) + 0.042 * tanh(sin(rim_y * 0.56) * 2.6)
			rad_scale = rim_scale * pow(maxf(0.0, 1.0 - ct), 0.72 if not is_flat else 1.0)
			if is_flat:
				y = lerpf(rim_y, h_top, sin(ct * PI * 0.5)) + 0.45 * (1.0 - ct) * _fbm2(cos(th) * 2.0, sin(th) * 2.0, sd + 5.0)
			else:
				var crag := 1.0 - pow(ct, 1.45)
				y = lerpf(rim_y, local_h, 1.0 - crag * crag) + 1.8 * (1.0 - ct) * _fbm2(cos(th) * 3.0, sin(th) * 3.0, sd + 9.0)

		var rx := r0 * ecc * rad_scale * wander
		var rz := r0 * rad_scale * wander
		return Vector3(cos(th) * rx, y, sin(th) * rz)

	var stride := nu + 1
	var eps_u := 0.004
	var eps_v := 0.005
	for j in range(nv + 1):
		var vt := float(j) / float(nv)
		for i in range(nu + 1):
			var ut := float(i) / float(nu)
			var p: Vector3 = eval_pt.call(ut, vt)
			var pu: Vector3 = eval_pt.call(ut + eps_u, vt) - eval_pt.call(ut - eps_u, vt)
			var pv: Vector3 = eval_pt.call(ut, minf(1.0, vt + eps_v)) - eval_pt.call(ut, maxf(0.0, vt - eps_v))
			var n := pu.cross(pv)
			if n.length_squared() < 1e-10:
				n = Vector3.UP
			else:
				n = n.normalized()
			var out_ref := Vector3(p.x / (ecc * ecc), 0.35 if vt > 0.82 else 0.0, p.z)
			if out_ref.length_squared() < 0.01:
				out_ref = Vector3.UP
			if n.dot(out_ref) < 0.0:
				n = -n
			verts.append(p)
			nrms.append(n)
			# UV.x = 1.0 (limestone/crust palette), UV.y = deep cavity AO inside the y=0 tidal visor & vertical chutes!
			var notch_ao := 1.0
			if is_marine:
				var dn := (p.y - 0.85) / 2.4
				notch_ao = 1.0 - 0.68 * exp(-dn * dn)
			var chute_ao := 0.82 + 0.18 * sin(ut * TAU * 11.0 + sd)
			uvs.append(Vector2(1.0, clampf(notch_ao * chute_ao * (0.58 + 0.42 * maxf(0.0, n.y * 0.7 + 0.3)), 0.14, 1.0)))
			# Dramatic Krabi vertical black-algae & rust-ochre drip streaks!
			var drip := _fbm2(cos(ut * TAU) * 3.6, sin(ut * TAU) * 3.6, sd + 31.0)
			var r_col := clampf(0.76 + 0.48 * drip, 0.48, 1.15)
			var g_col := clampf(0.72 + 0.28 * drip, 0.45, 1.02)
			var b_col := clampf(0.68 + 0.12 * drip, 0.42, 0.94)
			cols.append(Color(r_col, g_col, b_col, 1.0))

	indices = grid_indices(verts, nrms, nu, nv)

	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = nrms
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_COLOR] = cols
	arr[Mesh.ARRAY_INDEX] = indices
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	am.surface_set_material(0, mats["karst_limestone"])

	var mi := MeshInstance3D.new()
	mi.name = str(st.get("id", "KarstStack"))
	mi.mesh = am
	var xf := Transform3D(Basis(Vector3.UP, az), Vector3(cx, 0.0, cz))
	mi.transform = xf
	parent.add_child(mi)

	# Trimesh collider so players, boats, and raycasts respect the overhanging notch & flat acropolis top
	var shape := am.create_trimesh_shape()
	var cs := CollisionShape3D.new()
	cs.name = mi.name + "_Col"
	cs.shape = shape
	cs.transform = xf
	body.add_child(cs)

	stack_surfaces.append({
		"id": mi.name, "zone": zone, "mesh": am, "xform": xf,
		"top_y": h_top, "r": r0, "e": ecc, "x": cx, "z": cz, "flat": is_flat,
	})
	stats["stacks"] = int(stats["stacks"]) + 1
	stats["tris"] = int(stats["tris"]) + indices.size() / 3
	stats["colliders"] = int(stats["colliders"]) + 1


## Through-arch sea stack meshed via KHykSdf smooth-boolean subtraction so boats/swimmers pass right through
func _build_tunneled_stack_sdf(parent: Node3D, body: StaticBody3D, st: Dictionary) -> void:
	var cx := float(st["x"])
	var cz := float(st["z"])
	var r0 := float(st["r"])
	var ecc := maxf(1.0, float(st.get("e", 1.3)))
	var h_top := float(st["h"])
	var tun: Dictionary = st["sea_tunnel"]
	var t_az := float(tun.get("azimuth", 0.0))
	var tw := float(tun.get("width_m", 14.0))
	var th := float(tun.get("height_m", 6.5))

	var sdf := KHykSdf.new()
	sdf.noise_amp = 1.35
	sdf.noise_freq = 0.09
	sdf.noise_seed = 41.0
	# Broad submerged bedrock pedestal (`y = -11 .. +4 m`) so the sea stack flares outward into the seabed!
	sdf.add_coral_ellipsoid(Vector3(0.0, -3.5, 0.0), Vector3(r0 * ecc * 1.18, 12.5, r0 * 1.18), 5.0)
	sdf.add_coral_ellipsoid(Vector3(0.0, h_top * 0.34, 0.0), Vector3(r0 * ecc, h_top * 0.66, r0), 5.5)
	sdf.add_coral_ellipsoid(Vector3(r0 * 0.35, h_top * 0.66, -r0 * 0.15), Vector3(r0 * 0.65, h_top * 0.38, r0 * 0.62), 6.0)
	# Subtract y=0 tidal bio-erosion sea-cave through-tunnel
	var dir := Vector3(cos(t_az), 0.0, sin(t_az))
	sdf.subtract_capsule(-dir * (r0 * ecc * 1.4), dir * (r0 * ecc * 1.4), maxf(tw * 0.5, th), 3.2)

	var ext := Vector3(r0 * ecc * 1.24 + 8.0, h_top * 0.55 + 8.0, r0 * 1.24 + 8.0)
	var box := AABB(Vector3(-ext.x, -12.0, -ext.z), Vector3(ext.x * 2.0, h_top + 18.0, ext.z * 2.0))
	var res: Dictionary = sdf.build_mesh(box, 3.2, mats["karst_limestone"])
	var am: ArrayMesh = res["mesh"]
	var mi := MeshInstance3D.new()
	mi.name = str(st.get("id", "SeaArchStack"))
	mi.mesh = am
	var xf := Transform3D(Basis.IDENTITY, Vector3(cx, 0.0, cz))
	mi.transform = xf
	parent.add_child(mi)

	if am.get_surface_count() > 0:
		var cs := CollisionShape3D.new()
		cs.shape = am.create_trimesh_shape()
		cs.transform = xf
		body.add_child(cs)
		stats["tris"] = int(stats["tris"]) + int(res["tris"])
		stats["colliders"] = int(stats["colliders"]) + 1
	stack_surfaces.append({
		"id": mi.name, "zone": "lagoon_sea", "mesh": am, "xform": xf,
		"top_y": h_top, "r": r0, "e": ecc, "x": cx, "z": cz, "flat": false,
	})
	stats["stacks"] = int(stats["stacks"]) + 1


## Enclosed "Hong" (collapsed-cenote ring island with sheer inner amphitheatre & waterline cave arch)
func _build_hong_sdf(parent: Node3D, body: StaticBody3D, hg: Dictionary) -> void:
	var cx := float(hg["x"])
	var cz := float(hg["z"])
	var out_r := float(hg["outer_r"])
	var in_r := float(hg["inner_r"])
	var h_top := float(hg["height_m"])
	var arch_az := float(hg["arch_azimuth"])
	var arch_w := float(hg["arch_width_m"])
	var arch_h := float(hg["arch_height_m"])

	var sdf := KHykSdf.new()
	sdf.noise_amp = 1.85
	sdf.noise_freq = 0.065
	sdf.noise_seed = absf(cx * 0.11 + cz * 0.05)
	# Outer ring of overlapping fengcong limestone peaks + flared submerged reef footings (`y = -12 .. +4 m`)
	var n_lobes := 10
	for k in range(n_lobes):
		var a := float(k) / float(n_lobes) * TAU + 0.25
		var mid_r := (out_r + in_r) * 0.5
		var wall_t := (out_r - in_r) * 0.58
		var lh := h_top * (0.82 + 0.22 * _hash2(float(k), cx, 7.0))
		var lp := Vector3(cos(a) * mid_r, lh * 0.36, sin(a) * mid_r)
		sdf.add_coral_ellipsoid(lp, Vector3(wall_t * 1.24, lh * 0.68, wall_t * 1.24), 9.5)
		# Flared seabed limestone footing so the Hong cliff stands rooted in the sea floor!
		var fp := Vector3(cos(a) * (mid_r + 6.0), -3.5, sin(a) * (mid_r + 6.0))
		sdf.add_coral_ellipsoid(fp, Vector3(wall_t * 1.46, 13.5, wall_t * 1.46), 8.5)

	# Subtract the sheer central collapsed-cenote lagoon shaft
	sdf.subtract_capsule(Vector3(0.0, -18.0, 0.0), Vector3(0.0, h_top + 25.0, 0.0), in_r, 5.5)

	# Subtract the waterline sea-cave arch / harbour-boom throat
	var adir := Vector3(cos(arch_az), 0.0, sin(arch_az))
	var arch_rad := maxf(arch_w * 0.48, arch_h * 0.72)
	var arch_y := arch_h - arch_rad * 0.42
	sdf.subtract_capsule(adir * (in_r * 0.55) + Vector3(0.0, arch_y, 0.0), adir * (out_r * 1.45) + Vector3(0.0, arch_y, 0.0), arch_rad, 3.0)

	var pad := out_r + 24.0
	var box := AABB(Vector3(-pad, -13.0, -pad), Vector3(pad * 2.0, h_top + 22.0, pad * 2.0))
	var res: Dictionary = sdf.build_mesh(box, 4.2, mats["karst_limestone"])
	var am: ArrayMesh = res["mesh"]

	var mi := MeshInstance3D.new()
	mi.name = str(hg.get("id", "HongRing"))
	mi.mesh = am
	var xf := Transform3D(Basis.IDENTITY, Vector3(cx, 0.0, cz))
	mi.transform = xf
	parent.add_child(mi)

	if am.get_surface_count() > 0:
		var cs := CollisionShape3D.new()
		cs.shape = am.create_trimesh_shape()
		cs.transform = xf
		body.add_child(cs)
		stats["tris"] = int(stats["tris"]) + int(res["tris"])
		stats["colliders"] = int(stats["colliders"]) + 1
	stack_surfaces.append({
		"id": mi.name, "zone": "hong_ring", "mesh": am, "xform": xf,
		"top_y": h_top, "r": out_r, "e": 1.0, "x": cx, "z": cz, "flat": false,
	})
	stats["hongs"] = int(stats["hongs"]) + 1


## Ten stepped Semuc-Champey travertine sinter rimstone terrace dams & turquoise cascade basins
func _build_travertine_gorge(parent: Node3D, water_root: Node3D, body: StaticBody3D, pools: Array) -> void:
	if pools.is_empty():
		return
	var gorge_node := Node3D.new()
	gorge_node.name = "TravertineGorge"
	parent.add_child(gorge_node)

	for p_v: Variant in pools:
		var P: Dictionary = p_v
		var px := float(P["x"])
		var pz := float(P["z"])
		var rad := float(P["r"])
		var ly := float(P["level_y"])
		var wh := float(P["wall_h"])
		var az := float(P.get("azimuth", 0.4))

		# Curved striated travertine rimstone dam crescent (`nu=36, nv=10`)
		var nu := 36
		var nv := 10
		var verts := PackedVector3Array()
		var nrms := PackedVector3Array()
		var uvs := PackedVector2Array()
		var cols := PackedColorArray()
		var indices := PackedInt32Array()

		var eval_dam := func(ut: float, vt: float) -> Vector3:
			var th := az + (ut - 0.5) * PI * 1.18
			var lobe := 1.0 + 0.11 * sin(ut * PI * 5.0) + 0.05 * cos(ut * PI * 9.0)
			# Profile wraps from inner pool floor -> rounded rimstone lip -> striated outer sinter curtain
			var prof_r: float
			var prof_y: float
			if vt < 0.30:
				var k := vt / 0.30
				prof_r = rad * lerpf(0.86, 0.98, k)
				prof_y = ly + lerpf(-1.2, 0.22, sin(k * PI * 0.5))
			elif vt < 0.48:
				var k := (vt - 0.30) / 0.18
				prof_r = rad * lerpf(0.98, 1.05, k)
				prof_y = ly + lerpf(0.22, 0.05, k)
			else:
				var k := (vt - 0.48) / 0.52
				var micro_step := 0.08 * sin(k * PI * 8.0)
				prof_r = rad * (lerpf(1.05, 1.24, k) + micro_step * 0.04)
				prof_y = ly + 0.05 - (wh + 1.4) * k
			return Vector3(cos(th) * prof_r * lobe, prof_y, sin(th) * prof_r * lobe)

		var stride := nu + 1
		for j in range(nv + 1):
			var vt := float(j) / float(nv)
			for i in range(nu + 1):
				var ut := float(i) / float(nu)
				var pt: Vector3 = eval_dam.call(ut, vt)
				var pu: Vector3 = eval_dam.call(minf(1.0, ut + 0.008), vt) - eval_dam.call(maxf(0.0, ut - 0.008), vt)
				var pv: Vector3 = eval_dam.call(ut, minf(1.0, vt + 0.015)) - eval_dam.call(ut, maxf(0.0, vt - 0.015))
				var n := pu.cross(pv)
				n = Vector3.UP if n.length_squared() < 1e-10 else n.normalized()
				if n.dot(Vector3(pt.x, 0.6, pt.z)) < 0.0:
					n = -n
				verts.append(pt)
				nrms.append(n)
				uvs.append(Vector2(1.0, 0.85))
				cols.append(Color.WHITE)

		indices = grid_indices(verts, nrms, nu, nv)

		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = verts
		arr[Mesh.ARRAY_NORMAL] = nrms
		arr[Mesh.ARRAY_TEX_UV] = uvs
		arr[Mesh.ARRAY_COLOR] = cols
		arr[Mesh.ARRAY_INDEX] = indices
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		am.surface_set_material(0, mats["hyk_travertine"])

		var mi := MeshInstance3D.new()
		mi.name = str(P.get("id", "TravDam"))
		mi.mesh = am
		mi.position = Vector3(px, 0.0, pz)
		gorge_node.add_child(mi)

		var cs := CollisionShape3D.new()
		cs.shape = am.create_trimesh_shape()
		cs.position = mi.position
		body.add_child(cs)

		# Turquoise held-water disc inside each sinter rimstone basin
		var w_mesh := CylinderMesh.new()
		w_mesh.top_radius = rad * 0.94
		w_mesh.bottom_radius = rad * 0.90
		w_mesh.height = 0.06
		w_mesh.radial_segments = 28
		var w_mi := MeshInstance3D.new()
		w_mi.name = mi.name + "_Water"
		w_mi.mesh = w_mesh
		w_mi.position = Vector3(px, ly - 0.03, pz)
		var pm := (mats["lagoon_water"] as ShaderMaterial).duplicate() as ShaderMaterial
		pm.set_shader_parameter("sea_level_y", ly)
		pm.set_shader_parameter("wave_amp", 0.015)
		w_mi.material_override = pm
		water_root.add_child(w_mi)

		stats["travertine_pools"] = int(stats["travertine_pools"]) + 1
		stats["tris"] = int(stats["tris"]) + indices.size() / 3
		stats["colliders"] = int(stats["colliders"]) + 1


## Triangle indices for a (nu x nv) parametric grid starting at vertex `base`, all wound one way. The way is chosen once
## per grid by an area-weighted vote of the triangles' facets against their vertex normals, so the grid stays one
## consistently oriented surface. (Choosing per triangle flipped facets on folds and stepped ledges, where a facet leans
## away from its vertices' normals: back-face culling then dropped them and the sky showed through the karst towers. The
## Hykkousoi shell builders keep their own per-triangle rule: their shells fold on purpose)
static func grid_indices(verts: PackedVector3Array, nrms: PackedVector3Array, nu: int, nv: int, base := 0) -> PackedInt32Array:
	var stride := nu + 1
	var tris := PackedInt32Array()
	var vote := 0.0
	for j in range(nv):
		for i in range(nu):
			var a := base + j * stride + i
			var b := a + 1
			var c := base + (j + 1) * stride + (i + 1)
			var d := base + (j + 1) * stride + i
			for t in [[a, b, c], [a, c, d]]:
				var i0: int = t[0]
				var i1: int = t[1]
				var i2: int = t[2]
				var cr := (verts[i1] - verts[i0]).cross(verts[i2] - verts[i0])
				if cr.length_squared() < 1e-12:
					continue
				vote += cr.dot(nrms[i0] + nrms[i1] + nrms[i2])
				tris.append_array([i0, i1, i2])
	if vote > 0.0:
		for k in range(0, tris.size(), 3):
			var s := tris[k + 1]
			tris[k + 1] = tris[k + 2]
			tris[k + 2] = s
	return tris

## Replace a whole-map lake quad with four strips that leave a (+-hole) square open for the lagoon sheet
func _frame_lake_around_sheet(water_root: Node3D, lq: MeshInstance3D, hole: float) -> void:
	var sz: Vector2 = (lq.mesh as PlaneMesh).size
	var c := lq.position
	var x0 := c.x - sz.x * 0.5
	var x1 := c.x + sz.x * 0.5
	var z0 := c.z - sz.y * 0.5
	var z1 := c.z + sz.y * 0.5
	if x0 >= -hole or x1 <= hole or z0 >= -hole or z1 <= hole:
		return   # the lake doesn't reach past the sheet all round: leave it be
	lq.visible = false
	# [x_min, z_min, x_max, z_max]: south and north strips full width, west and east strips between them
	var strips := [[x0, z0, x1, -hole], [x0, hole, x1, z1], [x0, -hole, -hole, hole], [hole, -hole, x1, hole]]
	for k in range(strips.size()):
		var s: Array = strips[k]
		var w := float(s[2]) - float(s[0])
		var d := float(s[3]) - float(s[1])
		var pm := PlaneMesh.new()
		pm.size = Vector2(w, d)
		var mi := MeshInstance3D.new()
		mi.name = "%s_Frame%d" % [lq.name, k]
		mi.mesh = pm
		mi.material_override = lq.material_override
		mi.cast_shadow = lq.cast_shadow
		mi.position = Vector3((float(s[0]) + float(s[2])) * 0.5, c.y, (float(s[1]) + float(s[3])) * 0.5)
		water_root.add_child(mi)


## Subdivided Krabi turquoise bathymetric water plane (`hyk_water_lagoon.gdshader`) over +-2,400 m near ring
func _build_lagoon_water_sheet(water_root: Node3D) -> void:
	# es_ground's Ring Sea lake is one flat quad over the whole map at sea level. Under the lagoon sheet it is cut away:
	# it was only lowered 6 cm, and at a few hundred metres the depth buffer can't tell 6 cm (or the shoals and tombolo
	# spits that sit at sea level) apart, so it z-fought them in sand/water speckle that crawled as the camera moved. The
	# quad is hidden and four strips frame the sheet's +-2,400 m square in its place. Other water (streams) keeps -0.06
	var lake_quads: Array[MeshInstance3D] = []
	for ch: Node in water_root.get_children():
		if ch is MeshInstance3D and not ch.name.ends_with("_Water"):
			var cmi := ch as MeshInstance3D
			if cmi.mesh is PlaneMesh and (cmi.mesh as PlaneMesh).size.x > 4800.0 and (cmi.mesh as PlaneMesh).size.y > 4800.0:
				lake_quads.append(cmi)
			else:
				cmi.position.y = -0.06
	for lq: MeshInstance3D in lake_quads:
		_frame_lake_around_sheet(water_root, lq, 2400.0)

	var pm := PlaneMesh.new()
	pm.size = Vector2(4800.0, 4800.0)
	pm.subdivide_width = 160
	pm.subdivide_depth = 160
	var mi := MeshInstance3D.new()
	mi.name = "KrabiLagoonWater"
	mi.mesh = pm
	mi.position = Vector3(0.0, 0.0, 0.0)
	mi.material_override = mats["lagoon_water"]
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	water_root.add_child(mi)
