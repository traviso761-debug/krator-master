extends RefCounted
## Krator Hykkousoi Organic Grown-Architecture & Reef Accretion Generator (Godot 4.7.2)
## Implements Ys & Tethis's grown calcareous vocabulary (settlements/ys/DESIGN.md §4-§8):
##   1. accreted_pod_cluster      — Cut Ancient host shaft + smoothly fused porous urchin/barnacle pods + swept exterior stair
##   2. trabecular_bridge_arch    — Twin drowned Ancient towers wrapped in Voronoi coral bone-webs + tendril-rib bridge span
##   3. conch_spire_house         — Logarithmic-spiral fluted gastropod tower with flared iridescent nacre aperture & stair
##   4. bivalve_rib_pavilion      — Sweeping giant-clam bone-ribs over warm curved glazing & submerged coral root pilings
##   5. table_coral_canopy        — Anastomosing coral trunk flaring into a 16-ribbed Acropora market canopy with pearl lamps
##   6. travertine_rimstone_pools — Contour-striated sinter/travertine terrace dams holding stepped turquoise lagoon basins
##
## Architecture:
##   - [G data] first: `plan_record(rec)` rolls deterministic records from `KRand` (zero Three.js / Node3D dependencies).
##   - Smooth-boolean SDF Surface-Nets (`khyk_sdf.gd`) fuses coral/pods/tendrils seamlessly into Ancient concrete (`UV.x` blend).
##   - Hierarchical colony `MultiMesh` pass scatters mother+daughter fluted barnacle clusters, subsea table/brain corals,
##     and hanging cliff-fig/liana curtains onto generated surfaces via `MeshDataTool` (masked clear of floors & doorways).
##   - Volumetric colliders (`StaticBody3D` with segmented `BoxShape3D`/`CylinderShape3D` walls, floor slabs & walkable steps).

const KRand := preload("res://tests/rand/krand.gd")
const KHykSdf := preload("res://krator/khyk_sdf.gd")
const SHELL_SHADER := preload("res://krator/hyk_shell.gdshader")
const WATER_SHADER := preload("res://krator/hyk_water_lagoon.gdshader")

const KINDS := [
	"accreted_pod_cluster",
	"trabecular_bridge_arch",
	"conch_spire_house",
	"bivalve_rib_pavilion",
	"table_coral_canopy",
	"travertine_rimstone_pools",
]

static var _proto_cache := {}
static var _tex_cache := {}


static func clear_caches() -> void:
	_proto_cache.clear()
	_tex_cache.clear()


static func _load_tex(path: String, role := "albedo") -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path]
	var t: Texture2D = KratorCook.texture_file(path, role)
	_tex_cache[path] = t
	return t


static func _make_shell_mat(tex_dir: String, fam: String, opts := {}) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	if bool(opts.get("double_sided", false)):
		var sh := Shader.new()
		sh.code = SHELL_SHADER.code.replace("render_mode cull_back,", "render_mode cull_disabled,")
		sm.shader = sh
	else:
		sm.shader = SHELL_SHADER
	sm.resource_name = str(opts.get("name", fam))

	var alb_p := "%s/%s.albedo.webp" % [tex_dir, fam]
	var nrm_p := "%s/%s.normal.webp" % [tex_dir, fam]
	var rgh_p := "%s/%s.rough.webp" % [tex_dir, fam]
	sm.set_shader_parameter("albedo_tex", _load_tex(alb_p, "albedo"))
	sm.set_shader_parameter("normal_tex", _load_tex(nrm_p, "normal"))
	sm.set_shader_parameter("rough_tex", _load_tex(rgh_p, "data"))

	sm.set_shader_parameter("crust_albedo", _load_tex("%s/hkCrust.albedo.webp" % tex_dir, "albedo"))
	sm.set_shader_parameter("crust_normal", _load_tex("%s/hkCrust.normal.webp" % tex_dir, "normal"))
	sm.set_shader_parameter("crust_rough", _load_tex("%s/hkCrust.rough.webp" % tex_dir, "data"))

	sm.set_shader_parameter("host_albedo", _load_tex("%s/concreteR.albedo.webp" % tex_dir, "albedo"))
	sm.set_shader_parameter("host_normal", _load_tex("%s/concreteR.normal.webp" % tex_dir, "normal"))
	sm.set_shader_parameter("host_rough", _load_tex("%s/concreteR.rough.webp" % tex_dir, "data"))

	for k: String in opts.keys():
		if k != "name" and k != "double_sided":
			sm.set_shader_parameter(k, opts[k])
	return sm


## Load real Ys PBR materials into `mats` dictionary (zero untextured surfaces)
static func build_materials(repo_root: String, mats: Dictionary) -> void:
	var ys_tex := repo_root.path_join("settlements/ys/tex")

	mats["hyk_fused"] = _make_shell_mat(ys_tex, "hkShell", {
		"name": "hyk_fused",
		"tile_m": Vector2(3.4, 3.4),
		"base_tint": Vector3(0.94, 0.89, 0.80),
		"warm_accent": Vector3(0.90, 0.57, 0.44),
		"source_mean": 0.76,
		"tint_keep": 0.18,
		"use_host_blend": 1.0,
		"host_tint": Vector3(0.68, 0.67, 0.63),
		"growth_ring_amp": 0.25,
		"barnacle_relief": 0.30,
		"sss_amount": 0.46,
		"sss_color": Vector3(0.96, 0.56, 0.40),
	})

	mats["hyk_shell"] = _make_shell_mat(ys_tex, "hkShell", {
		"name": "hyk_shell",
		"tile_m": Vector2(3.0, 3.0),
		"base_tint": Vector3(0.95, 0.90, 0.82),
		"warm_accent": Vector3(0.92, 0.58, 0.46),
		"source_mean": 0.76,
		"tint_keep": 0.16,
		"use_host_blend": 0.0,
		"growth_ring_amp": 0.28,
		"growth_ring_freq": 3.0,
		"barnacle_relief": 0.24,
		"sss_amount": 0.52,
	})

	mats["hyk_nacre"] = _make_shell_mat(ys_tex, "hkNacre", {
		"name": "hyk_nacre",
		"tile_m": Vector2(2.6, 2.6),
		"base_tint": Vector3(0.96, 0.94, 0.92),
		"warm_accent": Vector3(0.95, 0.72, 0.76),
		"source_mean": 0.80,
		"tint_keep": 0.55,
		"rough_base": 0.20,
		"rough_lift": -0.08,
		"nacre_amount": 0.88,
		"clearcoat_amount": 0.85,
		"clearcoat_rough": 0.12,
		"sss_amount": 0.48,
		"barnacle_relief": 0.08,
	})

	mats["hyk_bone"] = _make_shell_mat(ys_tex, "hkBone", {
		"name": "hyk_bone",
		"tile_m": Vector2(2.2, 2.2),
		"base_tint": Vector3(0.93, 0.88, 0.77),
		"source_mean": 0.78,
		"tint_keep": 0.24,
		"rough_base": 0.44,
		"barnacle_relief": 0.16,
		"sss_amount": 0.42,
	})

	mats["hyk_barnacle"] = _make_shell_mat(ys_tex, "hkBarn", {
		"name": "hyk_barnacle",
		"tile_m": Vector2(1.6, 1.6),
		"base_tint": Vector3(0.84, 0.81, 0.75),
		"warm_accent": Vector3(0.82, 0.58, 0.50),
		"source_mean": 0.72,
		"tint_keep": 0.34,
		"rough_base": 0.76,
		"barnacle_relief": 0.48,
		"barnacle_freq": 5.2,
		"sss_amount": 0.28,
	})

	mats["hyk_reef_coral"] = _make_shell_mat(ys_tex, "hkBarn", {
		"name": "hyk_reef_coral",
		"tile_m": Vector2(1.4, 1.4),
		"base_tint": Vector3(0.86, 0.58, 0.46),
		"warm_accent": Vector3(0.32, 0.72, 0.64),
		"source_mean": 0.72,
		"tint_keep": 0.22,
		"rough_base": 0.68,
		"barnacle_relief": 0.55,
		"barnacle_freq": 6.5,
		"sss_amount": 0.58,
		"sss_color": Vector3(0.96, 0.48, 0.36),
	})

	mats["hyk_floor"] = _make_shell_mat(ys_tex, "hkMosaic", {
		"name": "hyk_floor",
		"tile_m": Vector2(2.8, 2.8),
		"base_tint": Vector3(0.88, 0.85, 0.78),
		"source_mean": 0.76,
		"tint_keep": 0.52,
		"rough_base": 0.34,
		"nacre_amount": 0.35,
		"clearcoat_amount": 0.35,
		"barnacle_relief": 0.05,
		"sss_amount": 0.12,
	})

	mats["hyk_travertine"] = _make_shell_mat(ys_tex, "trav", {
		"name": "hyk_travertine",
		"tile_m": Vector2(3.6, 3.6),
		"base_tint": Vector3(0.90, 0.87, 0.79),
		"warm_accent": Vector3(0.80, 0.75, 0.63),
		"source_mean": 0.74,
		"tint_keep": 0.45,
		"rough_base": 0.52,
		"growth_ring_amp": 0.34,
		"growth_ring_freq": 4.2,
		"barnacle_relief": 0.14,
		"sss_amount": 0.26,
	})

	mats["anc_concrete"] = _make_shell_mat(ys_tex, "concreteR", {
		"name": "anc_concrete",
		"tile_m": Vector2(6.4, 6.4),
		"base_tint": Vector3(0.72, 0.71, 0.67),
		"source_mean": 0.58,
		"tint_keep": 0.72,
		"rough_base": 0.84,
		"growth_ring_amp": 0.04,
		"barnacle_relief": 0.10,
		"sss_amount": 0.0,
	})

	mats["hyk_foliage"] = _make_shell_mat(ys_tex, "hkCloth", {
		"name": "hyk_foliage",
		"double_sided": true,
		"tile_m": Vector2(1.2, 1.2),
		"base_tint": Vector3(0.22, 0.44, 0.18),
		"warm_accent": Vector3(0.36, 0.56, 0.22),
		"source_mean": 0.70,
		"tint_keep": 0.15,
		"rough_base": 0.64,
		"growth_ring_amp": 0.08,
		"barnacle_relief": 0.06,
		"sss_amount": 0.55,
		"sss_color": Vector3(0.45, 0.78, 0.24),
		"tide_enable": 0.0,
	})

	mats["hyk_pearl_lamp"] = _make_shell_mat(ys_tex, "hkNacre", {
		"name": "hyk_pearl_lamp",
		"tile_m": Vector2(1.0, 1.0),
		"base_tint": Vector3(1.0, 0.92, 0.78),
		"nacre_amount": 0.55,
		"night_pearl_glow": 2.4,
		"night_glow_col": Vector3(1.0, 0.70, 0.34),
		"tide_enable": 0.0,
	})

	mats["hyk_glass_warm"] = _make_shell_mat(ys_tex, "hkNacre", {
		"name": "hyk_glass_warm",
		"double_sided": true,
		"tile_m": Vector2(1.8, 1.8),
		"base_tint": Vector3(0.42, 0.62, 0.58),
		"rough_base": 0.12,
		"nacre_amount": 0.45,
		"clearcoat_amount": 0.90,
		"night_pearl_glow": 0.52,
		"night_glow_col": Vector3(1.0, 0.68, 0.32),
		"tide_enable": 0.0,
	})

	var wm := ShaderMaterial.new()
	wm.shader = WATER_SHADER
	wm.resource_name = "hyk_water_lagoon"
	mats["hyk_water"] = wm


## [G data] deterministic site planner (free of Node3D / Mesh resources)
static func plan_record(rec: Dictionary) -> Dictionary:
	var kind := str(rec.get("kind", "accreted_pod_cluster"))
	if not KINDS.has(kind):
		kind = "accreted_pod_cluster"
	var sd := int(rec.get("seed", 30107))
	var rng := KRand.Stream.new(KRand.child(sd, kind))
	var out := {
		"kind": kind,
		"seed": sd,
		"sea_y": float(rec.get("sea_y", 0.0)),
		"porosity": clampf(float(rec.get("porosity", 1.0)), 0.35, 1.65),
		"encrust": clampf(float(rec.get("encrust", 1.0)), 0.0, 2.0),
		"pods": [],
		"ribs": [],
		"lamps": [],
		"terraces": [],
		"walk_test": {},
	}

	if kind == "accreted_pod_cluster":
		var r0 := rng.range_f(4.1, 4.7)
		var r1 := rng.range_f(3.3, 3.8)
		var r2 := rng.range_f(2.7, 3.2)
		out["host_w"] = rng.range_f(8.6, 9.8)
		out["host_h"] = rng.range_f(22.0, 26.0)
		out["pods"] = [
			{"pos": Vector3(0.0, 3.1, 5.2), "rad": Vector3(r0, r0 * 0.84, r0 * 0.96), "floor_y": 1.35, "door_dir": Vector3(0.0, -0.10, 1.0), "wealth": "rich"},
			{"pos": Vector3(4.6, 8.4, 3.6), "rad": Vector3(r1, r1 * 0.86, r1 * 0.94), "floor_y": 6.95, "door_dir": Vector3(0.65, -0.08, 0.76), "wealth": "middle"},
			{"pos": Vector3(-3.9, 13.0, 3.8), "rad": Vector3(r2, r2 * 0.88, r2 * 0.92), "floor_y": 11.75, "door_dir": Vector3(-0.55, -0.08, 0.83), "wealth": "middle"},
		]
		out["walk_test"] = {
			"outside": Vector3(0.0, 1.45, 11.4),
			"inside": Vector3(0.0, 1.45, 5.4),
			"floor_y": 1.35,
		}
	elif kind == "trabecular_bridge_arch":
		out["span_x"] = rng.range_f(11.5, 13.0)
		out["bridge_y"] = rng.range_f(6.8, 7.6)
		out["arch_rise"] = rng.range_f(3.2, 4.0)
		out["walk_test"] = {
			"outside": Vector3(-8.0, float(out["bridge_y"]) + 0.35, 0.0),
			"inside": Vector3(0.0, float(out["bridge_y"]) + float(out["arch_rise"]) * 0.25 + 0.35, 0.0),
			"floor_y": float(out["bridge_y"]),
		}
	elif kind == "conch_spire_house":
		out["turns"] = 3.15
		out["aperture_r"] = rng.range_f(3.3, 3.7)
		out["spire_h"] = rng.range_f(14.5, 16.8)
		out["walk_test"] = {
			"outside": Vector3(0.0, 1.65, 8.5),
			"inside": Vector3(0.0, 1.65, 1.8),
			"floor_y": 1.50,
		}
	elif kind == "bivalve_rib_pavilion":
		out["rib_count"] = 9
		out["vault_w"] = rng.range_f(11.8, 13.2)
		out["vault_h"] = rng.range_f(9.2, 10.6)
		out["walk_test"] = {
			"outside": Vector3(0.0, 1.85, 8.8),
			"inside": Vector3(0.0, 1.85, 0.5),
			"floor_y": 1.70,
		}
	elif kind == "table_coral_canopy":
		out["canopy_r"] = rng.range_f(8.4, 9.6)
		out["canopy_y"] = rng.range_f(6.4, 7.2)
		out["rib_count"] = 16
		out["walk_test"] = {
			"outside": Vector3(0.0, 1.45, 8.2),
			"inside": Vector3(2.6, 1.45, 2.2),
			"floor_y": 1.30,
		}
	elif kind == "travertine_rimstone_pools":
		var levels := [5.2, 3.9, 2.6, 1.3, 0.15]
		var z_off := -10.5
		for i in range(levels.size()):
			var rx := rng.range_f(5.8, 7.6) + float(i) * 0.65
			var rz := rng.range_f(4.2, 5.2)
			var cx := (rng.next() - 0.5) * 3.6
			out["terraces"].append({
				"center": Vector2(cx, z_off),
				"radii": Vector2(rx, rz),
				"water_y": levels[i],
				"steps": 9,
				"drop": 1.38,
				"lobe_ph": rng.range_f(0.0, TAU),
			})
			z_off += rz * 1.48
		out["walk_test"] = {
			"outside": Vector3(-7.8, 4.2, -5.0),
			"inside": Vector3(-7.8, 4.2, -3.2),
			"floor_y": 3.9,
		}
	return out


## Main entry: build `rec` under `parent` using `mats`, returning the root Node3D with metadata stats
static func build(rec: Dictionary, mats: Dictionary, parent: Node3D) -> Node3D:
	var plan := plan_record(rec)
	var root := Node3D.new()
	root.name = "Hyk_" + str(plan["kind"])
	parent.add_child(root)

	var body := StaticBody3D.new()
	body.name = "Collider"
	root.add_child(body)

	var stats := {"tris": 0, "barnacles": 0, "corals": 0, "vines": 0}
	var exclude_zones: Array = []   # Array of AABBs kept clear of barnacle scatter (floors & doorways)

	var kind := str(plan["kind"])
	if kind == "accreted_pod_cluster":
		_build_accreted_pod_cluster(root, body, plan, mats, stats, exclude_zones)
	elif kind == "trabecular_bridge_arch":
		_build_trabecular_bridge_arch(root, body, plan, mats, stats, exclude_zones)
	elif kind == "conch_spire_house":
		_build_conch_spire_house(root, body, plan, mats, stats, exclude_zones)
	elif kind == "bivalve_rib_pavilion":
		_build_bivalve_rib_pavilion(root, body, plan, mats, stats, exclude_zones)
	elif kind == "table_coral_canopy":
		_build_table_coral_canopy(root, body, plan, mats, stats, exclude_zones)
	elif kind == "travertine_rimstone_pools":
		_build_travertine_rimstone_pools(root, body, plan, mats, stats, exclude_zones)

	if float(plan["encrust"]) > 0.02 and kind != "travertine_rimstone_pools":
		_scatter_accretion(root, plan, mats, stats, exclude_zones)

	root.set_meta("hyk_plan", plan)
	root.set_meta("hyk_stats", stats)
	return root


## Helper: add a clockwise-wound SurfaceTool parametric mesh (`fn(u, v) -> Vector3`) with outward normal verification
static func _add_param_surface(parent: Node3D, name_s: String, nu: int, nv: int, fn: Callable, mat: Material,
		outward_ref: Callable, stats: Dictionary, double_skin_t := 0.0) -> MeshInstance3D:
	var verts := PackedVector3Array()
	var nrms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var cols := PackedColorArray()
	var indices := PackedInt32Array()

	var stride := nu + 1
	var eps := 0.004
	for j in range(nv + 1):
		var v := float(j) / float(nv)
		for i in range(nu + 1):
			var u := float(i) / float(nu)
			var p: Vector3 = fn.call(u, v)
			var pu: Vector3 = fn.call(minf(1.0, u + eps), v) - fn.call(maxf(0.0, u - eps), v)
			var pv: Vector3 = fn.call(u, minf(1.0, v + eps)) - fn.call(u, maxf(0.0, v - eps))
			var n := pu.cross(pv)
			if n.length_squared() < 1e-12:
				n = Vector3.UP
			else:
				n = n.normalized()
			var ref_dir: Vector3 = outward_ref.call(u, v, p)
			if n.dot(ref_dir) < 0.0:
				n = -n
			verts.append(p)
			nrms.append(n)
			uvs.append(Vector2(1.0, clampf(0.55 + 0.45 * n.y, 0.35, 1.0)))
			cols.append(Color.WHITE)

	for j in range(nv):
		for i in range(nu):
			var a := j * stride + i
			var b := a + 1
			var c := (j + 1) * stride + (i + 1)
			var d := (j + 1) * stride + i
			for tri: Array in [[a, b, c], [a, c, d]]:
				var i0: int = tri[0]
				var i1: int = tri[1]
				var i2: int = tri[2]
				var cr := (verts[i1] - verts[i0]).cross(verts[i2] - verts[i0])
				if cr.length_squared() < 1e-12:
					continue
				var navg := (nrms[i0] + nrms[i1] + nrms[i2]).normalized()
				if cr.dot(navg) > 0.0:
					indices.append_array([i0, i2, i1])
				else:
					indices.append_array([i0, i1, i2])
				stats["tris"] = int(stats["tris"]) + 1

	# Optional inward-facing inner shell thickness so single-pass cull_back shells have solid physical wall depth
	if double_skin_t > 0.005:
		var base_v := verts.size()
		for k in range(base_v):
			verts.append(verts[k] - nrms[k] * double_skin_t)
			nrms.append(-nrms[k])
			uvs.append(Vector2(1.0, 0.55))
			cols.append(Color(0.92, 0.88, 0.82, 1.0))
		for j in range(nv):
			for i in range(nu):
				var a := base_v + j * stride + i
				var b := a + 1
				var c := base_v + (j + 1) * stride + (i + 1)
				var d := base_v + (j + 1) * stride + i
				for tri: Array in [[a, b, c], [a, c, d]]:
					var i0: int = tri[0]
					var i1: int = tri[1]
					var i2: int = tri[2]
					var cr := (verts[i1] - verts[i0]).cross(verts[i2] - verts[i0])
					if cr.length_squared() < 1e-12:
						continue
					var navg := (nrms[i0] + nrms[i1] + nrms[i2]).normalized()
					if cr.dot(navg) > 0.0:
						indices.append_array([i0, i2, i1])
					else:
						indices.append_array([i0, i1, i2])
					stats["tris"] = int(stats["tris"]) + 1

	var am := ArrayMesh.new()
	if indices.size() >= 3:
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = verts
		arr[Mesh.ARRAY_NORMAL] = nrms
		arr[Mesh.ARRAY_TEX_UV] = uvs
		arr[Mesh.ARRAY_COLOR] = cols
		arr[Mesh.ARRAY_INDEX] = indices
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		am.surface_set_material(0, mat)
	var mi := MeshInstance3D.new()
	mi.name = name_s
	mi.mesh = am
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	parent.add_child(mi)
	return mi


## Helper: flat walkable disc mesh + volumetric CylinderShape3D collider
static func _add_floor_disc(parent: Node3D, body: StaticBody3D, center: Vector3, radius: float, thick: float,
		mat: Material, stats: Dictionary, exclude_zones: Array, lobes := 0, lobe_amp := 0.0) -> void:
	var nu := 36
	var fn := func(u: float, v: float) -> Vector3:
		var th := u * TAU
		var r := radius * v * (1.0 + (lobe_amp * cos(float(lobes) * th) * v if lobes > 0 else 0.0))
		return center + Vector3(cos(th) * r, 0.0, sin(th) * r)
	_add_param_surface(parent, "FloorDisc", nu, 3, fn, mat, func(_u: float, _v: float, _p: Vector3) -> Vector3: return Vector3.UP, stats, thick)

	var cs := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = radius * (1.0 + absf(lobe_amp) * 0.5)
	cyl.height = maxf(0.24, thick)
	cs.shape = cyl
	cs.position = center - Vector3(0.0, cyl.height * 0.5, 0.0)
	body.add_child(cs)
	exclude_zones.append(AABB(center - Vector3(radius + 0.4, 0.2, radius + 0.4), Vector3((radius + 0.4) * 2.0, 2.7, (radius + 0.4) * 2.0)))


## Helper: segmented volumetric ring wall collider around `center` leaving an open doorway passage toward `door_dir_xz`
static func _add_ring_wall_colliders(body: StaticBody3D, center: Vector3, radius: float, height: float,
		door_dir_xz: Vector2, door_width := 2.4, segments := 14) -> void:
	var door_ang := atan2(door_dir_xz.y, door_dir_xz.x)
	var half_gap := asin(clampf(door_width * 0.55 / maxf(radius, 1.2), 0.15, 0.85))
	var d_th := TAU / float(segments)
	var seg_len := 2.0 * radius * sin(d_th * 0.5) + 0.16
	for i in range(segments):
		var th := (float(i) + 0.5) * d_th
		var diff := absf(wrapf(th - door_ang, -PI, PI))
		if diff < half_gap:
			continue
		var cs := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = Vector3(0.42, height, seg_len)
		cs.shape = bx
		cs.position = center + Vector3(cos(th) * radius, height * 0.5, sin(th) * radius)
		cs.rotation.y = -th
		body.add_child(cs)


## Helper: warm pearl lamp + AreaLight3D / OmniLight3D physically anchored on a bracket tube (zero floating lamps!)
static func _add_pearl_lamp(parent: Node3D, anchor: Vector3, pos: Vector3, mats: Dictionary, stats: Dictionary, area_w := 1.6) -> void:
	var fn := func(u: float, v: float) -> Vector3:
		var c := anchor.lerp(pos, v)
		c.y += sin(v * PI) * 0.12
		var dir := (pos - anchor).normalized()
		var up := Vector3.UP if absf(dir.y) < 0.9 else Vector3.RIGHT
		var nx := up.cross(dir).normalized()
		var ny := dir.cross(nx).normalized()
		var r := lerpf(0.09, 0.045, v)
		var th := u * TAU
		return c + (nx * cos(th) + ny * sin(th)) * r
	_add_param_surface(parent, "LampBracket", 8, 5, fn, mats["hyk_bone"],
		func(u: float, _v: float, _p: Vector3) -> Vector3: return Vector3(cos(u * TAU), 0.2, sin(u * TAU)), stats)

	var sp := SphereMesh.new()
	sp.radius = 0.20
	sp.height = 0.40
	sp.radial_segments = 14
	sp.rings = 8
	var mi := MeshInstance3D.new()
	mi.name = "PearlOrb"
	mi.mesh = sp
	mi.material_override = mats["hyk_pearl_lamp"]
	mi.position = pos
	parent.add_child(mi)
	stats["tris"] = int(stats["tris"]) + 14 * 8 * 2

	var omni := OmniLight3D.new()
	omni.light_color = Color(1.0, 0.74, 0.42)
	omni.light_energy = 1.65
	omni.omni_range = 10.5
	omni.omni_attenuation = 1.35
	omni.shadow_enabled = false
	omni.position = pos - Vector3(0.0, 0.12, 0.0)
	parent.add_child(omni)

	if area_w > 0.2:
		var al := AreaLight3D.new()
		al.light_color = Color(1.0, 0.76, 0.46)
		al.light_energy = 1.15
		al.area_size = Vector2(area_w, area_w * 0.75)
		al.area_range = 13.0
		al.position = pos
		parent.add_child(al)


## Helper: organic stepped calcareous staircase along a 3D polyline with walkable BoxShape3D treads
static func _add_coral_stair(parent: Node3D, body: StaticBody3D, pts: PackedVector3Array, width: float,
		mats: Dictionary, stats: Dictionary, exclude_zones: Array) -> void:
	if pts.size() < 2:
		return
	var curve := Curve3D.new()
	for p: Vector3 in pts:
		curve.add_point(p)
	var total_len := curve.get_baked_length()
	var n_steps := maxi(4, ceili(total_len / 0.42))
	for i in range(n_steps):
		var t := (float(i) + 0.5) / float(n_steps)
		var xf := curve.sample_baked_with_rotation(t * total_len, true, false)
		var pos := xf.origin
		var fwd := -xf.basis.z
		fwd.y = 0.0
		if fwd.length_squared() < 1e-4:
			fwd = Vector3(0, 0, 1)
		fwd = fwd.normalized()
		var yaw := atan2(fwd.x, fwd.z)

		# Organic rounded calcareous tread slab
		var tread_fn := func(u: float, v: float) -> Vector3:
			var th := u * TAU
			var phi := (v - 0.5) * PI
			var lx := cos(phi) * sin(th) * (width * 0.52)
			var ly := sin(phi) * 0.13
			var lz := cos(phi) * cos(th) * 0.28
			return pos + Basis(Vector3.UP, yaw) * Vector3(lx, ly - 0.05, lz)
		_add_param_surface(parent, "StairTread_%d" % i, 12, 5, tread_fn, mats["hyk_bone"],
			func(_u: float, _v: float, p: Vector3) -> Vector3: return (p - pos).normalized(), stats)

		var cs := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = Vector3(width, 0.24, 0.50)
		cs.shape = bx
		cs.position = pos - Vector3(0.0, 0.08, 0.0)
		cs.rotation.y = yaw
		body.add_child(cs)
		exclude_zones.append(AABB(pos - Vector3(width * 0.6, 0.15, 0.4), Vector3(width * 1.2, 2.3, 0.8)))

	# Continuous organic bone-rib spine under the stair treads
	var spine_fn := func(u: float, v: float) -> Vector3:
		var xf := curve.sample_baked_with_rotation(v * total_len, true, false)
		var th := u * TAU
		var r := lerpf(0.38, 0.24, v) * (1.0 + 0.14 * cos(v * float(n_steps) * TAU * 0.5))
		var c := xf.origin - Vector3(0.0, 0.28, 0.0)
		return c + (xf.basis.x * cos(th) + xf.basis.y * sin(th)) * r
	_add_param_surface(parent, "StairSpine", 10, maxi(12, n_steps), spine_fn, mats["hyk_bone"],
		func(u: float, v: float, p: Vector3) -> Vector3:
			var xf := curve.sample_baked_with_rotation(v * total_len, true, false)
			return (p - (xf.origin - Vector3(0.0, 0.28, 0.0))).normalized(), stats)


## Helper: sea water plane + seabed floor for marine cells
static func _add_lagoon_stage(parent: Node3D, half_ext: float, bed_y: float, sea_y: float, mats: Dictionary, stats: Dictionary) -> void:
	var bed_fn := func(u: float, v: float) -> Vector3:
		var x := (u - 0.5) * 2.0 * half_ext
		var z := (v - 0.5) * 2.0 * half_ext
		var r := Vector2(x, z).length()
		var h := bed_y + 1.4 * exp(-r * r / 140.0) + 0.55 * sin(x * 0.18) * cos(z * 0.16)
		return Vector3(x, h, z)
	_add_param_surface(parent, "ReefSeabed", 36, 36, bed_fn, mats["hyk_travertine"],
		func(_u: float, _v: float, _p: Vector3) -> Vector3: return Vector3.UP, stats)

	var pm := PlaneMesh.new()
	pm.size = Vector2(half_ext * 2.0, half_ext * 2.0)
	pm.subdivide_width = 48
	pm.subdivide_depth = 48
	var wmi := MeshInstance3D.new()
	wmi.name = "LagoonWater"
	wmi.mesh = pm
	wmi.material_override = mats["hyk_water"]
	wmi.position.y = sea_y
	wmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(wmi)


## 1. ACCRETED POD CLUSTER ON CUT ANCIENT HOST (Ref: 06_34_40_AM.png)
static func _build_accreted_pod_cluster(root: Node3D, body: StaticBody3D, plan: Dictionary, mats: Dictionary,
		stats: Dictionary, exclude_zones: Array) -> void:
	_add_lagoon_stage(root, 26.0, -9.5, float(plan["sea_y"]), mats, stats)

	var hw := float(plan["host_w"]) * 0.5
	var hh := float(plan["host_h"])
	var por := float(plan["porosity"])
	var sdf := KHykSdf.new()
	sdf.noise_amp = 0.055
	sdf.noise_freq = 0.62
	sdf.noise_seed = float(int(plan["seed"]) % 997)

	# Cut Ancient tower core + corner brutalist piers + floor-plate ribs plunging to y = -9.5 m
	sdf.add_host_box(Vector3(0.0, (hh - 9.5) * 0.5 - 9.5, -1.2), Vector3(hw, (hh + 9.5) * 0.5, hw * 0.86), 0.18, 0.25)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			sdf.add_host_box(Vector3(sx * hw * 0.96, (hh - 9.5) * 0.5 - 9.5, -1.2 + sz * hw * 0.84),
				Vector3(0.75, (hh + 9.5) * 0.5, 0.75), 0.10, 0.22)
	for fy: float in [-5.0, 0.8, 6.6, 12.4, 18.2]:
		sdf.add_host_box(Vector3(0.0, fy, -1.2), Vector3(hw + 0.45, 0.32, hw * 0.86 + 0.45), 0.08, 0.20)
	# Submerged arcade cutouts under the Ancient tower base (visible in underwater / split shots!)
	sdf.subtract_capsule(Vector3(0.0, -4.8, -8.0), Vector3(0.0, -4.8, 6.0), 2.5, 0.25)
	sdf.subtract_capsule(Vector3(-8.0, -4.8, -1.2), Vector3(8.0, -4.8, -1.2), 2.3, 0.25)
	# Upper Ancient window bays & jagged ruin crown bites
	for wy: float in [9.5, 15.3, 20.5]:
		for wx: float in [-2.4, 0.0, 2.4]:
			sdf.subtract_box(Vector3(wx, wy, hw * 0.86 - 1.1), Vector3(0.72, 1.55, 1.1), 0.08, 0.12)
	sdf.subtract_ellipsoid(Vector3(hw * 0.7, hh + 0.4, 1.5), Vector3(3.4, 2.8, 3.6), 0.35)

	# Three multi-level porous calcareous pods smoothly fused (smin) onto the host concrete!
	var pods: Array = plan["pods"]
	for idx in range(pods.size()):
		var pd: Dictionary = pods[idx]
		var pc: Vector3 = pd["pos"]
		var pr: Vector3 = pd["rad"]
		var ddir: Vector3 = (pd["door_dir"] as Vector3).normalized()
		var side := Vector3(-ddir.z, 0.0, ddir.x).normalized()
		var ops := [
			{"dir": ddir, "r": 1.38, "ky": 1.18, "lip": true, "lip_r": 0.26},
			{"dir": (ddir * 0.55 + side * 0.82 + Vector3(0, 0.22, 0)).normalized(), "r": 0.86 * por, "ky": 0.92, "lip": true},
			{"dir": (ddir * 0.55 - side * 0.82 + Vector3(0, 0.20, 0)).normalized(), "r": 0.82 * por, "ky": 0.95, "lip": true},
			{"dir": (ddir * 0.35 + Vector3(0.25, 0.88, 0)).normalized(), "r": 0.62 * por, "ky": 1.0, "lip": true},
			{"dir": (ddir * 0.25 + Vector3(-0.42, 0.78, 0.2)).normalized(), "r": 0.54 * por, "ky": 1.0, "lip": true},
			{"dir": (side * 0.92 + Vector3(0, 0.48, 0)).normalized(), "r": 0.50 * por, "ky": 1.0, "lip": true},
		]
		var tint := Color(1.0, 0.95, 0.90, 1.0) if idx == 0 else Color(0.96, 0.93, 0.88, 1.0)
		sdf.add_porous_pod(pc, pr, 0.52, ops, 1.08, tint)

		# Satellite daughter barnacle-pods & calcified root ribs under each pod
		var sat_c := pc + side * (pr.x * 0.88) + Vector3(0.0, -0.55, -0.35)
		sdf.add_porous_pod(sat_c, pr * 0.46, 0.38, [
			{"dir": (ddir * 0.7 + side * 0.7).normalized(), "r": 0.46, "ky": 1.0, "lip": true}
		], 0.82, Color(0.95, 0.88, 0.84, 1.0))

		var rib_top := pc + Vector3(0.0, -pr.y * 0.72, ddir.z * pr.z * 0.45)
		var rib_bot := Vector3(pc.x * 0.65, pc.y - pr.y * 1.65, -1.2 + hw * 0.82)
		sdf.add_coral_capsule(rib_top, rib_bot, 0.46, 0.78, tint)

	# Submerged coral buttress roots flaring into the reef below y = 0
	for k in range(5):
		var ang := -0.85 + float(k) * 0.42
		var rt_a := Vector3(sin(ang) * (hw * 0.9), 1.4, -1.2 + cos(ang) * (hw * 0.85))
		var rt_b := Vector3(sin(ang) * (hw + 3.6), -6.5, -1.2 + cos(ang) * (hw + 3.4))
		sdf.add_coral_capsule(rt_a, rt_b, 0.72, 0.95, Color(0.90, 0.86, 0.80, 1.0))

	var res := sdf.build_mesh(AABB(Vector3(-11.5, -9.4, -8.5), Vector3(23.0, hh + 11.2, 21.5)), 0.34, mats["hyk_fused"])
	var mi := MeshInstance3D.new()
	mi.name = "FusedHostAndPods"
	mi.mesh = res["mesh"]
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	root.add_child(mi)
	stats["tris"] = int(stats["tris"]) + int(res["tris"])

	# Walkable floors, volumetric doorway-gapped wall colliders, lily-pad water dock & exterior swept stair
	for idx in range(pods.size()):
		var pd: Dictionary = pods[idx]
		var pc: Vector3 = pd["pos"]
		var pr: Vector3 = pd["rad"]
		var fy := float(pd["floor_y"])
		var ddir: Vector3 = pd["door_dir"]
		_add_floor_disc(root, body, Vector3(pc.x, fy, pc.z), pr.x - 0.50, 0.30, mats["hyk_floor"], stats, exclude_zones)
		_add_ring_wall_colliders(body, Vector3(pc.x, fy, pc.z), pr.x - 0.32, pr.y * 1.45, Vector2(ddir.x, ddir.z), 2.5)
		_add_pearl_lamp(root, pc + Vector3(0.0, pr.y * 0.62, -0.4), pc + Vector3(0.0, pr.y * 0.35, 0.1), mats, stats, 2.1)

	# Waterline lily-pad landing dock in front of the lower pod (walkable entry!)
	_add_floor_disc(root, body, Vector3(0.0, 1.35, 10.6), 3.4, 0.38, mats["hyk_shell"], stats, exclude_zones, 5, 0.08)
	_add_coral_stair(root, body, PackedVector3Array([
		Vector3(3.1, 1.35, 9.6),
		Vector3(5.6, 3.6, 7.6),
		Vector3(6.8, 5.4, 5.4),
		Vector3(6.4, 6.95, 4.4),
	]), 1.65, mats, stats, exclude_zones)


## 2. TRABECULAR VORONOI EXOSKELETON & TENDRIL RIB-BRIDGE (Ref: reef.jpg & 06_31_35_AM.png)
static func _build_trabecular_bridge_arch(root: Node3D, body: StaticBody3D, plan: Dictionary, mats: Dictionary,
		stats: Dictionary, exclude_zones: Array) -> void:
	_add_lagoon_stage(root, 30.0, -9.8, float(plan["sea_y"]), mats, stats)

	var span_x := float(plan["span_x"])
	var by := float(plan["bridge_y"])
	var rise := float(plan["arch_rise"])
	var por := float(plan["porosity"])

	var sdf := KHykSdf.new()
	sdf.noise_amp = 0.05
	sdf.noise_freq = 0.58
	sdf.noise_seed = float(int(plan["seed"]) % 887)

	# Twin drowned Ancient piers + submerged arches
	for sgn: float in [-1.0, 1.0]:
		var tx := sgn * span_x
		sdf.add_host_box(Vector3(tx, 3.5, 0.0), Vector3(4.2, 13.0, 4.2), 0.18, 0.25)
		sdf.subtract_capsule(Vector3(tx, -3.6, -6.0), Vector3(tx, -3.6, 6.0), 2.1, 0.22)

		# Trabecular Voronoi coral exoskeleton sleeve grown around each tower & flaring into the bridge!
		sdf.add_coral_ellipsoid(Vector3(tx - sgn * 1.4, by - 0.5, 0.0), Vector3(5.4, 8.8, 5.6), 0.95, Color(0.98, 0.94, 0.87, 1.0))
		sdf.subtract_box(Vector3(tx, 3.5, 0.0), Vector3(3.6, 14.0, 3.6), 0.15, 0.20)
		# Carve organic Voronoi trabecular cells through the coral sleeve!
		var cell_y := [-5.2, -1.8, 1.8, 5.2, 8.8, 11.8]
		for yi in range(cell_y.size()):
			var cy: float = cell_y[yi]
			for ai in range(6):
				var ang := float(ai) * TAU / 6.0 + float(yi % 2) * (PI / 6.0)
				var hole_p := Vector3(tx - sgn * 1.1 + cos(ang) * 4.8, cy, sin(ang) * 4.9)
				var hr := (1.28 + 0.24 * sin(float(yi * 3 + ai))) * por
				sdf.subtract_ellipsoid(hole_p, Vector3(hr * 1.15, hr * 1.38, hr * 1.15), 0.28)

		# Perched lookout pod on each tower shoulder
		var pod_p := Vector3(tx - sgn * 2.2, by + 4.4, 2.8)
		sdf.add_porous_pod(pod_p, Vector3(2.8, 2.5, 2.8), 0.45, [
			{"dir": Vector3(-sgn * 0.6, -0.08, 0.8).normalized(), "r": 1.05, "ky": 1.15, "lip": true},
			{"dir": Vector3(0.0, 0.45, 0.89).normalized(), "r": 0.65, "ky": 1.0, "lip": true},
		], 0.92)
		_add_pearl_lamp(root, pod_p + Vector3(0, 1.3, -0.2), pod_p + Vector3(0, 0.7, 0.2), mats, stats, 1.6)

	# Multi-strand trabecular parabolic bone-rib arch spanning between the two towers!
	var n_seg := 14
	for z_rib: float in [-1.85, 0.0, 1.85]:
		var prev_top := Vector3.ZERO
		var prev_bot := Vector3.ZERO
		for i in range(n_seg + 1):
			var t := float(i) / float(n_seg)
			var x := lerpf(-span_x + 3.2, span_x - 3.2, t)
			var arch := 4.0 * t * (1.0 - t)
			var y_deck := by + rise * 0.30 * arch
			var y_sub := (by - 3.8) + (rise + 2.6) * arch
			var p_top := Vector3(x, y_deck, z_rib * (1.0 + 0.28 * (1.0 - arch)))
			var p_bot := Vector3(x, y_sub, z_rib * (0.72 + 0.35 * (1.0 - arch)))
			if i > 0:
				var r_top := lerpf(0.55, 0.32, arch)
				var r_bot := lerpf(0.72, 0.38, arch)
				sdf.add_coral_capsule(prev_top, p_top, r_top, 0.55)
				if absf(z_rib) > 0.5:
					sdf.add_coral_capsule(prev_bot, p_bot, r_bot, 0.65)
					# Diagonal Voronoi web struts linking lower arch rib to upper deck rib!
					if i % 2 == 1:
						sdf.add_coral_capsule(prev_bot, p_top, 0.26, 0.48)
					else:
						sdf.add_coral_capsule(p_bot, prev_top, 0.26, 0.48)
			prev_top = p_top
			prev_bot = p_bot

	var res := sdf.build_mesh(AABB(Vector3(-span_x - 6.8, -9.4, -7.2), Vector3((span_x + 6.8) * 2.0, 26.5, 14.4)), 0.36, mats["hyk_fused"])
	var mi := MeshInstance3D.new()
	mi.name = "TrabecularTowersAndSpan"
	mi.mesh = res["mesh"]
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	root.add_child(mi)
	stats["tris"] = int(stats["tris"]) + int(res["tris"])

	# Continuous walkable cambered nacre-inlaid promenade deck + volumetric colliders across the arch
	var deck_fn := func(u: float, v: float) -> Vector3:
		var x := lerpf(-span_x + 1.5, span_x - 1.5, u)
		var arch := 4.0 * u * (1.0 - u)
		var w := 3.6 * (1.0 + 0.24 * (1.0 - arch))
		var z := (v - 0.5) * w
		var y := by + rise * 0.30 * arch + 0.24 + 0.06 * (1.0 - 4.0 * (v - 0.5) * (v - 0.5))
		return Vector3(x, y, z)
	_add_param_surface(root, "PromenadeDeck", 28, 6, deck_fn, mats["hyk_floor"],
		func(_u: float, _v: float, _p: Vector3) -> Vector3: return Vector3.UP, stats, 0.26)

	for i in range(14):
		var u0 := float(i) / 14.0
		var u1 := float(i + 1) / 14.0
		var p0 := Vector3(lerpf(-span_x + 1.5, span_x - 1.5, u0), by + rise * 0.30 * 4.0 * u0 * (1.0 - u0) + 0.12, 0.0)
		var p1 := Vector3(lerpf(-span_x + 1.5, span_x - 1.5, u1), by + rise * 0.30 * 4.0 * u1 * (1.0 - u1) + 0.12, 0.0)
		var mid := (p0 + p1) * 0.5
		var cs := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = Vector3(p0.distance_to(p1) + 0.15, 0.32, 3.6)
		cs.shape = bx
		cs.position = mid
		cs.rotation.z = atan2(p1.y - p0.y, p1.x - p0.x)
		body.add_child(cs)
		exclude_zones.append(AABB(mid - Vector3(1.6, 0.2, 2.0), Vector3(3.2, 2.6, 4.0)))


## 3. LOGARITHMIC-SPIRAL CONCH SPIRE HOUSE (Ref: 06_38_35_AM.png top-left & top-right)
static func _build_conch_spire_house(root: Node3D, body: StaticBody3D, plan: Dictionary, mats: Dictionary,
		stats: Dictionary, exclude_zones: Array) -> void:
	_add_lagoon_stage(root, 24.0, -7.5, float(plan["sea_y"]), mats, stats)

	# Sculpted coral reef & archway island plinth rising from -7.5 m to +1.50 m
	var sdf := KHykSdf.new()
	sdf.noise_amp = 0.08
	sdf.noise_freq = 0.52
	sdf.add_coral_ellipsoid(Vector3(0.0, -2.2, 0.8), Vector3(8.2, 4.4, 9.2), 0.95, Color(0.92, 0.88, 0.82, 1.0))
	sdf.subtract_capsule(Vector3(-9.0, -2.0, 2.2), Vector3(9.0, -2.0, 2.2), 1.9, 0.35)
	sdf.subtract_capsule(Vector3(0.0, -2.2, -9.0), Vector3(0.0, -2.2, 9.5), 1.8, 0.35)
	var plinth_res := sdf.build_mesh(AABB(Vector3(-9.5, -7.2, -9.5), Vector3(19.0, 9.4, 19.5)), 0.36, mats["hyk_shell"])
	var pmi := MeshInstance3D.new()
	pmi.name = "CoralReefPlinth"
	pmi.mesh = plinth_res["mesh"]
	root.add_child(pmi)
	stats["tris"] = int(stats["tris"]) + int(plinth_res["tris"])

	_add_floor_disc(root, body, Vector3(0.0, 1.50, 0.8), 6.4, 0.36, mats["hyk_floor"], stats, exclude_zones, 6, 0.06)

	# True logarithmic spiral gastropod tower: overlapping fluted whorls climbing to spire_h, flaring into +Z aperture!
	var turns := float(plan["turns"])
	var R0 := float(plan["aperture_r"])
	var H := float(plan["spire_h"])
	var g := 0.56

	var cen_fn := func(t: float) -> Vector3:
		# t = 0 at apex (top), t = 1 at wide ground aperture
		var rho := R0 * exp(g * turns * (t - 1.0))
		var ang := (1.0 - t) * turns * TAU + PI * 0.5
		var rad_orbit := rho * 0.82
		var y := 1.50 + H * pow(1.0 - t, 0.84) + rho * 0.72 * t
		return Vector3(cos(ang) * rad_orbit * (1.0 - 0.35 * pow(t, 3.0)), y, sin(ang) * rad_orbit * (1.0 - 0.25 * pow(t, 3.0)) - 0.6)

	var conch_fn := func(u: float, v: float) -> Vector3:
		# v along spiral apex->aperture (0..1), u around tube cross-section (0..1)
		var t := clampf(v, 0.002, 1.0)
		var c: Vector3 = cen_fn.call(t)
		var c_next: Vector3 = cen_fn.call(minf(1.0, t + 0.004))
		var tang := (c_next - c).normalized()
		if tang.length_squared() < 0.1:
			tang = Vector3(0, -1, 0.2).normalized()
		var out_r := Vector3(c.x, 0.0, c.z + 0.6)
		if out_r.length_squared() < 1e-4:
			out_r = Vector3(1, 0, 0)
		out_r = (out_r - tang * out_r.dot(tang)).normalized()
		var bin := tang.cross(out_r).normalized()

		var rho := R0 * exp(g * turns * (t - 1.0))
		var flare := 1.0 + 0.30 * pow(clampf((t - 0.88) / 0.12, 0.0, 1.0), 2.0)
		var ph := u * TAU
		# Helical nodules/ribs + fine transverse growth rings
		var nodule := 1.0 + 0.11 * pow(0.5 + 0.5 * cos(11.0 * ph + t * turns * 6.0), 2.2)
		var gring := 1.0 + 0.028 * sin(t * turns * 26.0 * TAU)
		var r := rho * flare * nodule * gring
		var pt := c + (out_r * cos(ph) + bin * sin(ph)) * r
		pt.y = maxf(1.46, pt.y)
		return pt

	_add_param_surface(root, "ConchSpireBody", 44, 150, conch_fn, mats["hyk_shell"],
		func(_u: float, v: float, p: Vector3) -> Vector3:
			var c_ref: Vector3 = cen_fn.call(clampf(v, 0.002, 1.0))
			return (p - c_ref).normalized(), stats, 0.22)

	# Iridescent mother-of-pearl flared lip collar & recessed warm arched glazing at the conch aperture
	var ap_c := Vector3(0.0, 1.50 + R0 * 0.78, 1.65)
	var lip_fn := func(u: float, v: float) -> Vector3:
		var ang := lerpf(-0.22 * PI, 1.22 * PI, u)
		var ph := v * TAU
		var R_maj := R0 * 1.18
		var r_min := 0.34 * (0.65 + 0.45 * sin(u * PI))
		var ring_p := Vector3(cos(ang) * R_maj, sin(ang) * R_maj * 1.08, 0.0)
		var n_rad := Vector3(cos(ang), sin(ang), 0.0).normalized()
		var pt := ap_c + ring_p + (n_rad * cos(ph) + Vector3(0, 0, 1) * sin(ph)) * r_min
		pt.y = maxf(1.48, pt.y)
		return pt
	_add_param_surface(root, "ConchNacreLip", 40, 14, lip_fn, mats["hyk_nacre"],
		func(_u: float, _v: float, p: Vector3) -> Vector3: return (p - ap_c).normalized(), stats)

	_add_ring_wall_colliders(body, Vector3(0.0, 1.50, 0.2), 3.6, 4.2, Vector2(0.0, 1.0), 2.8)
	_add_pearl_lamp(root, Vector3(0.0, 4.8, 0.6), Vector3(0.0, 4.0, 1.1), mats, stats, 2.6)
	_add_coral_stair(root, body, PackedVector3Array([
		Vector3(0.0, 0.35, 9.2),
		Vector3(0.0, 0.95, 7.5),
		Vector3(0.0, 1.50, 5.8),
	]), 2.1, mats, stats, exclude_zones)


## 4. RIBBED BIVALVE / SCALLOP VAULT PAVILION (Ref: 06_38_35_AM.png middle-right & top-center)
static func _build_bivalve_rib_pavilion(root: Node3D, body: StaticBody3D, plan: Dictionary, mats: Dictionary,
		stats: Dictionary, exclude_zones: Array) -> void:
	_add_lagoon_stage(root, 25.0, -8.2, float(plan["sea_y"]), mats, stats)

	var vw := float(plan["vault_w"])
	var vh := float(plan["vault_h"])
	var n_ribs := int(plan["rib_count"])

	# Submerged stalactite/coral colonnade & scalloped terrace platform (+1.70 m)
	var sdf := KHykSdf.new()
	sdf.noise_amp = 0.06
	sdf.add_coral_ellipsoid(Vector3(0.0, 1.1, 0.0), Vector3(vw * 0.68, 0.95, vw * 0.62), 0.75)
	for i in range(8):
		var th := float(i) * TAU / 8.0
		var px := cos(th) * (vw * 0.50)
		var pz := sin(th) * (vw * 0.45)
		sdf.add_coral_capsule(Vector3(px, 1.3, pz), Vector3(px * 1.16, -7.8, pz * 1.16), 0.72, 0.92)
		var th_n := float(i + 1) * TAU / 8.0
		sdf.add_coral_capsule(Vector3(px, 0.6, pz), Vector3(cos(th_n) * vw * 0.50, 0.6, sin(th_n) * vw * 0.45), 0.52, 0.80)
	var base_res := sdf.build_mesh(AABB(Vector3(-vw * 0.78, -8.0, -vw * 0.74), Vector3(vw * 1.56, 10.6, vw * 1.48)), 0.36, mats["hyk_shell"])
	var bmi := MeshInstance3D.new()
	bmi.name = "ReefVaultTerrace"
	bmi.mesh = base_res["mesh"]
	root.add_child(bmi)
	stats["tris"] = int(stats["tris"]) + int(base_res["tris"])

	_add_floor_disc(root, body, Vector3(0.0, 1.70, 0.0), vw * 0.54, 0.32, mats["hyk_floor"], stats, exclude_zones, 9, 0.05)

	# 9 soaring crescent bivalve ribs + translucent recessed calcareous shell webbing & warm glazed clerestories
	for k in range(n_ribs):
		var f := float(k) / float(n_ribs - 1)   # 0..1 across width X
		var x_base := lerpf(-vw * 0.46, vw * 0.46, f)
		var env := sin(PI * (0.12 + 0.76 * f))
		var h_rib := vh * (0.58 + 0.42 * env)
		var z_span := vw * (0.34 + 0.16 * env)
		var lean_x := (f - 0.5) * 2.8

		var rib_fn := func(u: float, v: float) -> Vector3:
			var s := v * PI   # 0 (back -Z) .. PI (front +Z)
			var c := Vector3(
				x_base + lean_x * sin(s),
				1.65 + sin(s) * h_rib,
				-cos(s) * z_span
			)
			var s2 := minf(PI, s + 0.02)
			var c2 := Vector3(x_base + lean_x * sin(s2), 1.65 + sin(s2) * h_rib, -cos(s2) * z_span)
			var tang := (c2 - c).normalized()
			if tang.length_squared() < 0.1:
				tang = Vector3(0, -1, 0)
			var bx := Vector3(1, 0, 0)
			bx = (bx - tang * bx.dot(tang)).normalized()
			var by_v := tang.cross(bx).normalized()

			var th := u * TAU
			# Sharp blade-like dorsal crest on each clam rib!
			var rx := lerpf(0.32, 0.17, sin(s))
			var ry := lerpf(0.55, 0.48, sin(s)) * (1.0 + 0.42 * maxf(0.0, sin(th)))
			return c + bx * (cos(th) * rx) + by_v * (sin(th) * ry)
		_add_param_surface(root, "BivalveRib_%d" % k, 14, 34, rib_fn, mats["hyk_bone"],
			func(_u: float, _v: float, p: Vector3) -> Vector3: return (p - Vector3(x_base, 1.8, 0.0)).normalized(), stats)

	# Recessed scalloped inner shell vault stretched under the ribs (leaving glowing clerestory slits & grand front arch)
	var web_fn := func(u: float, v: float) -> Vector3:
		var f := u
		var s := lerpf(0.14 * PI, 0.84 * PI, v)
		var env := sin(PI * (0.12 + 0.76 * f))
		var h_rib := vh * (0.58 + 0.42 * env) - 0.36
		var z_span := vw * (0.34 + 0.16 * env) - 0.30
		var scallop := -0.26 * absf(sin(f * float(n_ribs - 1) * PI))
		return Vector3(
			lerpf(-vw * 0.44, vw * 0.44, f) + (f - 0.5) * 2.5 * sin(s),
			1.65 + sin(s) * (h_rib + scallop),
			-cos(s) * z_span
		)
	_add_param_surface(root, "ScallopWebVault", 48, 28, web_fn, mats["hyk_nacre"],
		func(_u: float, _v: float, p: Vector3) -> Vector3: return (p - Vector3(0.0, 2.0, 0.0)).normalized(), stats, 0.18)

	_add_ring_wall_colliders(body, Vector3(0.0, 1.70, 0.0), vw * 0.44, 3.6, Vector2(0.0, 1.0), 3.6)
	# Front lily-pad dock landing & water steps so boats and walkers enter smoothly along +Z
	_add_floor_disc(root, body, Vector3(0.0, 1.70, 7.6), 2.9, 0.34, mats["hyk_shell"], stats, exclude_zones, 5, 0.07)
	_add_coral_stair(root, body, PackedVector3Array([
		Vector3(0.0, 0.35, 11.8),
		Vector3(0.0, 1.05, 10.6),
		Vector3(0.0, 1.70, 9.5),
	]), 2.2, mats, stats, exclude_zones)
	_add_pearl_lamp(root, Vector3(0.0, vh * 0.72, 0.0), Vector3(0.0, vh * 0.56, 0.0), mats, stats, 3.2)
	_add_pearl_lamp(root, Vector3(-2.6, vh * 0.55, 1.2), Vector3(-2.6, vh * 0.42, 1.2), mats, stats, 1.8)
	_add_pearl_lamp(root, Vector3(2.6, vh * 0.55, 1.2), Vector3(2.6, vh * 0.42, 1.2), mats, stats, 1.8)


## 5. TABLE-CORAL CANOPY MUSHROOM PAVILION (Ref: 06_38_35_AM.png bottom-left)
static func _build_table_coral_canopy(root: Node3D, body: StaticBody3D, plan: Dictionary, mats: Dictionary,
		stats: Dictionary, exclude_zones: Array) -> void:
	_add_lagoon_stage(root, 24.0, -7.0, float(plan["sea_y"]), mats, stats)

	var cr := float(plan["canopy_r"])
	var cy := float(plan["canopy_y"])
	var n_ribs := int(plan["rib_count"])

	# Quay platform + anastomosing multi-tendril coral trunk + 16 radial soffit ribs fused smoothly via SDF!
	var sdf := KHykSdf.new()
	sdf.noise_amp = 0.05
	sdf.add_coral_ellipsoid(Vector3(0.0, 0.65, 0.0), Vector3(cr * 0.86, 0.95, cr * 0.86), 0.65)
	for i in range(6):
		var th := float(i) * TAU / 6.0
		sdf.add_coral_capsule(Vector3(cos(th) * cr * 0.65, 0.9, sin(th) * cr * 0.65),
			Vector3(cos(th) * cr * 0.78, -6.8, sin(th) * cr * 0.78), 0.65, 0.85)
		# Braided central trunk tendrils twisting upward into the umbrella crown!
		var p0 := Vector3(cos(th) * 1.45, 1.1, sin(th) * 1.45)
		var p1 := Vector3(cos(th + 0.55) * 0.82, cy * 0.52, sin(th + 0.55) * 0.82)
		var p2 := Vector3(cos(th + 1.05) * 2.35, cy - 0.55, sin(th + 1.05) * 2.35)
		sdf.add_coral_capsule(p0, p1, 0.42, 0.58)
		sdf.add_coral_capsule(p1, p2, 0.36, 0.62)
	# Perforate the braided stem core for true organic coral fenestration
	for i in range(4):
		var th := float(i) * PI * 0.5 + 0.3
		sdf.subtract_capsule(Vector3(-cos(th) * 2.5, 3.3 + float(i % 2) * 1.1, -sin(th) * 2.5),
			Vector3(cos(th) * 2.5, 3.3 + float(i % 2) * 1.1, sin(th) * 2.5), 0.42, 0.18)

	for i in range(n_ribs):
		var th := float(i) * TAU / float(n_ribs)
		var r_mid := Vector3(cos(th) * cr * 0.52, cy + 0.15, sin(th) * cr * 0.52)
		var r_tip := Vector3(cos(th) * cr * 0.94, cy - 0.15, sin(th) * cr * 0.94)
		sdf.add_coral_capsule(Vector3(cos(th) * 1.3, cy - 1.25, sin(th) * 1.3), r_mid, 0.28, 0.52)
		sdf.add_coral_capsule(r_mid, r_tip, 0.18, 0.42)

	var stem_res := sdf.build_mesh(AABB(Vector3(-cr - 1.2, -6.8, -cr - 1.2), Vector3((cr + 1.2) * 2.0, cy + 8.6, (cr + 1.2) * 2.0)), 0.34, mats["hyk_shell"])
	var smi := MeshInstance3D.new()
	smi.name = "CoralTrunkAndSoffit"
	smi.mesh = stem_res["mesh"]
	root.add_child(smi)
	stats["tris"] = int(stats["tris"]) + int(stem_res["tris"])

	# Scalloped translucent table-coral umbrella dome cap above the radial ribs
	var cap_fn := func(u: float, v: float) -> Vector3:
		var th := u * TAU
		var lobe := 1.0 + 0.045 * cos(float(n_ribs) * th) * pow(v, 1.5)
		var r := cr * v * lobe
		var dome_y := cy + 1.35 * (1.0 - pow(v, 1.85)) - 0.18 * pow(v, 4.0) + 0.08 * cos(float(n_ribs) * th) * v
		return Vector3(cos(th) * r, dome_y, sin(th) * r)
	_add_param_surface(root, "TableCoralCap", 64, 18, cap_fn, mats["hyk_shell"],
		func(_u: float, _v: float, _p: Vector3) -> Vector3: return Vector3.UP, stats, 0.20)

	_add_floor_disc(root, body, Vector3(0.0, 1.30, 0.0), cr * 0.78, 0.32, mats["hyk_floor"], stats, exclude_zones, 8, 0.04)
	# Central trunk collision cylinder so walker navigates cleanly around the braided stem
	var tcs := CollisionShape3D.new()
	var tcyl := CylinderShape3D.new()
	tcyl.radius = 1.45
	tcyl.height = 4.0
	tcs.shape = tcyl
	tcs.position = Vector3(0.0, 3.3, 0.0)
	body.add_child(tcs)

	for i in range(4):
		var th := float(i) * TAU / 4.0 + PI * 0.25
		var anc := Vector3(cos(th) * cr * 0.56, cy - 0.05, sin(th) * cr * 0.56)
		_add_pearl_lamp(root, anc, anc - Vector3(0.0, 0.85, 0.0), mats, stats, 1.8)


## 6. CONTOUR-STEPPED TRAVERTINE RIMSTONE LAGOONS (Ref: reef2.jpg & Ys Semuc Champey river terraces)
static func _build_travertine_rimstone_pools(root: Node3D, body: StaticBody3D, plan: Dictionary, mats: Dictionary,
		stats: Dictionary, exclude_zones: Array) -> void:
	_add_lagoon_stage(root, 30.0, -4.5, float(plan["sea_y"]), mats, stats)

	var terraces: Array = plan["terraces"]
	for idx in range(terraces.size()):
		var tr: Dictionary = terraces[idx]
		var ctr: Vector2 = tr["center"]
		var rad: Vector2 = tr["radii"]
		var wy := float(tr["water_y"])
		var n_steps := int(tr["steps"])
		var drop := float(tr["drop"])
		var ph := float(tr["lobe_ph"])

		var r_at := func(th: float, expand_m: float) -> Vector2:
			var wob := 1.0 + 0.14 * sin(3.0 * th + ph) + 0.08 * cos(5.0 * th - ph * 0.7)
			return Vector2((rad.x + expand_m) * wob, (rad.y + expand_m) * wob)

		# Contour-striated horizontal sinter micro-terraces stepping outward & downward around each kidney pool!
		var step_h := drop / float(n_steps)
		var step_tread := 0.34
		for s in range(n_steps):
			var y_top := wy + 0.16 - float(s) * step_h
			var y_bot := y_top - step_h - 0.06
			var exp_in := float(s) * step_tread
			var exp_out := exp_in + step_tread + 0.08

			var step_fn := func(u: float, v: float) -> Vector3:
				var th := u * TAU
				# v: 0 = inner top, 0.45 = outer top lip, 1.0 = outer bottom riser
				var ex := lerpf(exp_in, exp_out, clampf(v / 0.48, 0.0, 1.0))
				var y := y_top if v <= 0.48 else lerpf(y_top, y_bot, (v - 0.48) / 0.52)
				var rv: Vector2 = r_at.call(th, ex)
				return Vector3(ctr.x + cos(th) * rv.x, y, ctr.y + sin(th) * rv.y)
			_add_param_surface(root, "RimstoneStep_%d_%d" % [idx, s], 56, 4, step_fn, mats["hyk_travertine"],
				func(u: float, v: float, _p: Vector3) -> Vector3:
					return Vector3.UP if v <= 0.48 else Vector3(cos(u * TAU), 0.15, sin(u * TAU)).normalized(), stats)

		# Pale travertine pool bowl floor (1.45 m deep turquoise water!)
		var bowl_fn := func(u: float, v: float) -> Vector3:
			var th := u * TAU
			var rv: Vector2 = r_at.call(th, 0.05) * v
			var depth := 1.48 * (1.0 - v * v * 0.88)
			return Vector3(ctr.x + cos(th) * rv.x, wy - depth, ctr.y + sin(th) * rv.y)
		_add_param_surface(root, "PoolBowl_%d" % idx, 48, 8, bowl_fn, mats["hyk_travertine"],
			func(_u: float, _v: float, _p: Vector3) -> Vector3: return Vector3.UP, stats)

		# Basin water surface at exact rimstone level `wy`
		var water_fn := func(u: float, v: float) -> Vector3:
			var th := u * TAU
			var rv: Vector2 = r_at.call(th, 0.02) * v
			return Vector3(ctr.x + cos(th) * rv.x, wy, ctr.y + sin(th) * rv.y)
		var wmi := _add_param_surface(root, "PoolWater_%d" % idx, 44, 4, water_fn, mats["hyk_water"],
			func(_u: float, _v: float, _p: Vector3) -> Vector3: return Vector3.UP, stats)
		wmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# Walkable sinter promenade shelf along the western bank
	var pcs := CollisionShape3D.new()
	var pbx := BoxShape3D.new()
	pbx.size = Vector3(3.2, 0.5, 16.0)
	pcs.shape = pbx
	pcs.position = Vector3(-7.8, 3.65, -2.0)
	body.add_child(pcs)
	exclude_zones.append(AABB(Vector3(-9.5, 3.5, -10.0), Vector3(3.4, 3.0, 16.0)))


## Build 3D biological prototype meshes once (fluted volcano barnacle, bracket table-coral, draped coastal vine tuft)
static func _ensure_protos() -> void:
	if not _proto_cache.is_empty():
		return

	# 1. Fluted volcano barnacle (truncated 6-plate calcareous cone + oblique rim + recessed opercular crater)
	var b_st := SurfaceTool.new()
	b_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nu := 18
	var profile: Array[Vector2] = [
		Vector2(1.05, -0.08),
		Vector2(0.88, 0.35),
		Vector2(0.56, 0.88),
		Vector2(0.42, 0.96),
		Vector2(0.24, 0.42),
		Vector2(0.02, 0.36),
	]
	for j in range(profile.size() - 1):
		var r0 := profile[j].x
		var y0 := profile[j].y
		var r1 := profile[j + 1].x
		var y1 := profile[j + 1].y
		for i in range(nu):
			var th0 := float(i) * TAU / float(nu)
			var th1 := float(i + 1) * TAU / float(nu)
			var fl0 := 1.0 + (0.14 * absf(cos(3.0 * th0)) if j < 3 else 0.0)
			var fl1 := 1.0 + (0.14 * absf(cos(3.0 * th1)) if j < 3 else 0.0)
			var tilt0 := 1.0 + (0.14 * cos(th0) if j in [2, 3] else 0.0)
			var tilt1 := 1.0 + (0.14 * cos(th1) if j in [2, 3] else 0.0)
			var p00 := Vector3(cos(th0) * r0 * fl0, y0 * tilt0, sin(th0) * r0 * fl0)
			var p10 := Vector3(cos(th1) * r0 * fl1, y0 * tilt1, sin(th1) * r0 * fl1)
			var p11 := Vector3(cos(th1) * r1 * fl1, y1 * tilt1, sin(th1) * r1 * fl1)
			var p01 := Vector3(cos(th0) * r1 * fl0, y1 * tilt0, sin(th0) * r1 * fl0)
			var ao := 0.32 if j >= 4 else 1.0
			var n_out := Vector3(cos((th0 + th1) * 0.5), 0.35 if j < 4 else -0.65, sin((th0 + th1) * 0.5)).normalized()
			for tri: Array in [[p00, p10, p11], [p00, p11, p01]]:
				var a: Vector3 = tri[0]
				var b: Vector3 = tri[1]
				var c: Vector3 = tri[2]
				if (b - a).cross(c - a).dot(n_out) > 0.0:
					var tmp := b
					b = c
					c = tmp
				for v: Vector3 in [a, b, c]:
					b_st.set_uv(Vector2(1.0, ao))
					b_st.set_color(Color.WHITE)
					b_st.add_vertex(v)
	b_st.generate_normals()
	_proto_cache["barnacle"] = b_st.commit()

	# 2. Subsea bracket table-coral / brain-coral polyp shelf (oriented +Y out from wall, flattened fan along +Z/X)
	var c_st := SurfaceTool.new()
	c_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cnu := 16
	var cnv := 6
	var c_fn := func(u: float, v: float) -> Vector3:
		var th := u * TAU
		var ph := (v - 0.5) * PI
		var lobe := 1.0 + 0.22 * cos(5.0 * th) * cos(ph)
		return Vector3(cos(th) * cos(ph) * 0.85 * lobe, 0.35 + sin(ph) * 0.26, sin(th) * cos(ph) * 0.85 * lobe)
	for j in range(cnv):
		var v0 := float(j) / float(cnv)
		var v1 := float(j + 1) / float(cnv)
		for i in range(cnu):
			var u0 := float(i) / float(cnu)
			var u1 := float(i + 1) / float(cnu)
			var q00: Vector3 = c_fn.call(u0, v0)
			var q10: Vector3 = c_fn.call(u1, v0)
			var q11: Vector3 = c_fn.call(u1, v1)
			var q01: Vector3 = c_fn.call(u0, v1)
			var n_ref := ((q00 + q11) * 0.5 - Vector3(0, 0.35, 0)).normalized()
			for tri: Array in [[q00, q10, q11], [q00, q11, q01]]:
				var a: Vector3 = tri[0]
				var b: Vector3 = tri[1]
				var c: Vector3 = tri[2]
				if (b - a).cross(c - a).dot(n_ref) > 0.0:
					var tmp := b
					b = c
					c = tmp
				for pv: Vector3 in [a, b, c]:
					c_st.set_uv(Vector2(1.0, 0.88))
					c_st.set_color(Color.WHITE)
					c_st.add_vertex(pv)
	c_st.generate_normals()
	_proto_cache["coral"] = c_st.commit()

	# 3. 3D Coastal Fern / Palm-Shrub Rosette + Delicate Trailing Liana Tendrils (sits in upward shell pockets & ledges)
	var v_st := SurfaceTool.new()
	v_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# 7 arching coastal fern/palm fronds radiating outward in a lush crown cushion
	for k in range(7):
		var yaw := float(k) * TAU / 7.0 + 0.15
		var b_rot := Basis(Vector3.UP, yaw)
		var segs := 5
		for s in range(segs):
			var t0 := float(s) / float(segs)
			var t1 := float(s + 1) / float(segs)
			var w0 := 0.14 * sin(PI * (0.12 + 0.82 * t0))
			var w1 := 0.14 * sin(PI * (0.12 + 0.82 * t1))
			var r0 := 0.06 + t0 * 0.72
			var r1 := 0.06 + t1 * 0.72
			var y0 := sin(t0 * PI * 0.78) * 0.42 - t0 * t0 * 0.16
			var y1 := sin(t1 * PI * 0.78) * 0.42 - t1 * t1 * 0.16
			var a := b_rot * Vector3(-w0, y0, r0)
			var b := b_rot * Vector3(w0, y0, r0)
			var c := b_rot * Vector3(w1, y1, r1)
			var d := b_rot * Vector3(-w1, y1, r1)
			for tri: Array in [[a, b, c], [a, c, d]]:
				for pv: Vector3 in tri:
					v_st.set_uv(Vector2(1.0, 0.92))
					v_st.set_color(Color.WHITE)
					v_st.add_vertex(pv)
	# 2 delicate thin trailing vine tendrils (0.055 m wide) spilling gently over the ledge
	for k in range(2):
		var yaw := float(k) * 1.1 - 0.55
		var b_rot := Basis(Vector3.UP, yaw)
		for s in range(5):
			var t0 := float(s) / 5.0
			var t1 := float(s + 1) / 5.0
			var w0 := 0.055 * (1.0 - 0.65 * t0)
			var w1 := 0.055 * (1.0 - 0.65 * t1)
			var a := b_rot * Vector3(-w0, 0.10 - t0 * 1.35, 0.45 + sin(t0 * 5.0) * 0.08)
			var b := b_rot * Vector3(w0, 0.10 - t0 * 1.35, 0.45 + sin(t0 * 5.0) * 0.08)
			var c := b_rot * Vector3(w1, 0.10 - t1 * 1.35, 0.45 + sin(t1 * 5.0) * 0.08)
			var d := b_rot * Vector3(-w1, 0.10 - t1 * 1.35, 0.45 + sin(t1 * 5.0) * 0.08)
			for tri: Array in [[a, b, c], [a, c, d]]:
				for pv: Vector3 in tri:
					v_st.set_uv(Vector2(1.0, 0.86))
					v_st.set_color(Color.WHITE)
					v_st.add_vertex(pv)
	v_st.generate_normals()
	_proto_cache["vine"] = v_st.commit()


static func _in_excluded(p: Vector3, zones: Array) -> bool:
	for z: AABB in zones:
		if z.has_point(p):
			return true
	return false


static func _basis_from_normal(n: Vector3, spin: float) -> Basis:
	var ny := n.normalized()
	if ny.length_squared() < 0.1:
		ny = Vector3.UP
	var ref := Vector3.UP if absf(ny.y) < 0.92 else Vector3.RIGHT
	var nx := ref.cross(ny).normalized()
	var nz := ny.cross(nx).normalized()
	return Basis(nx, ny, nz) * Basis(Vector3.UP, spin)


## Hierarchical MultiMesh Colony Scatterer: Mother + Daughter barnacles, subsea reef corals & coastal shrub pockets
static func _scatter_accretion(root: Node3D, plan: Dictionary, mats: Dictionary, stats: Dictionary, exclude_zones: Array) -> void:
	_ensure_protos()
	var rng := KRand.Stream.new(KRand.child(int(plan["seed"]), "accretion"))
	var encrust := float(plan["encrust"])
	var sea_y := float(plan["sea_y"])

	# Collect candidate surface triangles from structural MeshInstance3Ds
	var cand_pts: Array = []   # [pos, normal, uv]
	for ch: Node in root.get_children():
		if not (ch is MeshInstance3D):
			continue
		var mi := ch as MeshInstance3D
		if mi.name in ["LagoonWater", "ReefSeabed", "FloorDisc", "PromenadeDeck"] or mi.name.begins_with("StairTread"):
			continue
		if not (mi.mesh is ArrayMesh) or mi.mesh.get_surface_count() == 0:
			continue
		var mdt := MeshDataTool.new()
		if mdt.create_from_surface(mi.mesh as ArrayMesh, 0) != OK:
			continue
		var xf := mi.transform
		var f_cnt := mdt.get_face_count()
		var stride := maxi(1, f_cnt / 850)
		for fi in range(0, f_cnt, stride):
			var i0 := mdt.get_face_vertex(fi, 0)
			var i1 := mdt.get_face_vertex(fi, 1)
			var i2 := mdt.get_face_vertex(fi, 2)
			var p0 := xf * mdt.get_vertex(i0)
			var p1 := xf * mdt.get_vertex(i1)
			var p2 := xf * mdt.get_vertex(i2)
			var ctr := (p0 + p1 + p2) / 3.0
			if _in_excluded(ctr, exclude_zones):
				continue
			var nrm := (xf.basis * mdt.get_face_normal(fi)).normalized()
			var uv := (mdt.get_vertex_uv(i0) + mdt.get_vertex_uv(i1) + mdt.get_vertex_uv(i2)) / 3.0
			cand_pts.append([ctr, nrm, uv])

	if cand_pts.is_empty():
		return

	var barn_xfs: Array = []
	var barn_cust: Array = []
	var coral_xfs: Array = []
	var coral_cust: Array = []
	var vine_xfs: Array = []
	var vine_cust: Array = []

	for item: Array in cand_pts:
		var p: Vector3 = item[0]
		var n: Vector3 = item[1]
		var uv: Vector2 = item[2]
		var dy := p.y - sea_y

		# 1. Barnacle mother + daughter colonies: ecologically concentrated in the splash/tide zone [-2.5..+3.2 m]
		#    and right along host-to-pod calcified root collars (uv.x in 0.15..0.80), keeping high vaults sculptural!
		var tide_w := exp(-pow((dy - 0.10) / 1.95, 2.0))
		var seam_w := (1.0 - absf(uv.x - 0.48) * 2.3) if uv.x < 0.92 else 0.0
		var low_crevice := clampf(1.05 - uv.y, 0.0, 0.7) * clampf(1.0 - maxf(0.0, dy - 3.5) * 0.25, 0.12, 1.0)
		var prob_b := clampf((0.52 * tide_w + 0.34 * maxf(0.0, seam_w) + 0.14 * low_crevice) * encrust, 0.0, 0.85)
		if dy > -5.5 and n.y < 0.80 and rng.chance(prob_b):
			var s_mom := rng.range_f(0.16, 0.38) * (1.0 + 0.22 * tide_w)
			var b_mom := _basis_from_normal(n, rng.range_f(0.0, TAU))
			barn_xfs.append(Transform3D(b_mom.scaled(Vector3(s_mom, s_mom * rng.range_f(0.68, 1.05), s_mom)), p - n * (s_mom * 0.06)))
			barn_cust.append(Color(rng.next(), clampf(tide_w, 0.1, 1.0), 0.08 * rng.next(), 1.0))

			# 3-6 tight daughter barnacles hugging the mother cone!
			var t1 := b_mom.x.normalized()
			var t2 := b_mom.z.normalized()
			var n_kids := rng.int_in(3, 6)
			for _k in range(n_kids):
				var kang := rng.range_f(0.0, TAU)
				var kdist := s_mom * rng.range_f(0.65, 1.35)
				var kp := p + (t1 * cos(kang) + t2 * sin(kang)) * kdist - n * (s_mom * 0.08)
				if _in_excluded(kp, exclude_zones):
					continue
				var ks := s_mom * rng.range_f(0.32, 0.64)
				var kb := _basis_from_normal((n + (t1 * cos(kang) + t2 * sin(kang)) * 0.22).normalized(), rng.range_f(0.0, TAU))
				barn_xfs.append(Transform3D(kb.scaled(Vector3(ks, ks * rng.range_f(0.7, 1.1), ks)), kp))
				barn_cust.append(Color(rng.next(), clampf(tide_w + 0.2, 0.1, 1.0), 0.05, 1.0))

		# 2. Subsea table-corals & brain-coral polyps below waterline [-9.0..-0.45 m]
		if dy < -0.45 and dy > -9.2 and n.y > -0.35 and rng.chance(0.32 * encrust):
			var cs := rng.range_f(0.48, 1.30)
			var is_table := rng.chance(0.60)
			var cb: Basis
			if is_table:
				var out_h := Vector3(n.x, 0.22, n.z)
				if out_h.length_squared() < 0.05:
					out_h = Vector3(1, 0.2, 0)
				cb = Basis(Vector3.UP, rng.range_f(0.0, TAU)).scaled(Vector3(cs * 1.25, cs * 0.42, cs * 1.25))
				coral_xfs.append(Transform3D(cb, p + out_h.normalized() * (cs * 0.45)))
			else:
				cb = _basis_from_normal(n, rng.range_f(0.0, TAU)).scaled(Vector3(cs * 0.85, cs * 0.95, cs * 0.85))
				coral_xfs.append(Transform3D(cb, p - n * 0.12))
			coral_cust.append(Color(rng.next(), rng.next() * 0.5, 0.12, 1.0))

		# 3. Coastal fern/palm bush pockets & gentle trailing tendrils on upward ledges/shoulders only [n.y > 0.48, dy > 1.8 m]
		if dy > 1.8 and n.y > 0.48 and rng.chance(0.09 * encrust):
			var vs := rng.range_f(0.75, 1.35)
			var out_az := atan2(n.x, n.z) if Vector2(n.x, n.z).length_squared() > 0.02 else rng.range_f(0.0, TAU)
			var vb := Basis(Vector3.UP, out_az).scaled(Vector3(vs, vs * rng.range_f(0.85, 1.25), vs))
			vine_xfs.append(Transform3D(vb, p - Vector3(0.0, 0.05, 0.0)))
			vine_cust.append(Color(rng.next(), 0.2, 0.0, 1.0))

	_emit_multimesh(root, "BarnacleColonies", _proto_cache["barnacle"], mats["hyk_barnacle"], barn_xfs, barn_cust)
	_emit_multimesh(root, "SubseaReefCorals", _proto_cache["coral"], mats["hyk_reef_coral"], coral_xfs, coral_cust)
	_emit_multimesh(root, "HangingCoastalVines", _proto_cache["vine"], mats["hyk_foliage"], vine_xfs, vine_cust)

	stats["barnacles"] = barn_xfs.size()
	stats["corals"] = coral_xfs.size()
	stats["vines"] = vine_xfs.size()


static func _emit_multimesh(parent: Node3D, name_s: String, proto: Mesh, mat: Material, xfs: Array, cust: Array) -> void:
	if xfs.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = proto
	mm.instance_count = xfs.size()
	for i in range(xfs.size()):
		mm.set_instance_transform(i, xfs[i])
		mm.set_instance_custom_data(i, cust[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = name_s
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(mmi)
