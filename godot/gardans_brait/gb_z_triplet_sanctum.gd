extends RefCounted
## ZONE III: triplet_sanctum — THE OPEN-SKY HYPAETHRAL TRIO-MEGALITH COURT ("Sēh-Sang-e Charkh")!
## Houses:
##   - Three IDENTICAL revered Ancient Standing Megaliths via KMegalith.build() with dedicated
##     Station-locked ShaderMaterials driven live by sky.state["station"] (Dormant -> Blazing Cyan
##     Sunlit Pass -> Urgent Pulsing Saffron-Amber Umbra Shadow Pass!)
##   - Central Black-Basalt Water-Mirror Dish (d = 4.2 m) with live Weir height & sky reflection
##   - Suspended 14 m Brass Celestial Meridian Sight-Ring anchored on 8 octagonal travertine piers
##   - 12 Shadow-Pass Saffron Choir Braziers + 3 Harmonic Light-Arc Bridges + 3 Dynamic SpotLights!
## Floor split cleanly into 4 quadrants across BOTH x = 0.0 AND z = +3.10 for airtight section cuts!

const GbPlan := preload("res://gardans_brait/gb_plan.gd")
const Parts := preload("res://gardans_brait/gb_parts.gd")
const KMegalith := preload("res://krator/kmegalith.gd")


static func _set_layers_recursive(n: Node, mask: int) -> void:
	if n is VisualInstance3D:
		(n as VisualInstance3D).layers = mask
	for ch: Node in n.get_children():
		_set_layers_recursive(ch, mask)


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Solid 1.38 m Basalt & Travertine Sanctum Slab (y = +1.42 .. +2.80 m!)
	# Edge-to-edge quadrants across x = 0.0 & z = +3.10 -> ZERO floor hairline gaps & crisp cuts!
	k.call("bx", "gb.basalt", Vector3(-6.0, 2.11, -4.45), Vector3(12.0, 1.38, 15.10), true)
	k.call("bx", "gb.basalt", Vector3( 6.0, 2.11, -4.45), Vector3(12.0, 1.38, 15.10), true)
	k.call("bx", "gb.basalt", Vector3(-6.0, 2.11,  7.55), Vector3(12.0, 1.38,  8.90), true)
	k.call("bx", "gb.basalt", Vector3( 6.0, 2.11,  7.55), Vector3(12.0, 1.38,  8.90), true)
	# South & North Pishtaq floor thresholds (edge-to-edge at x = 0.0!)
	k.call("bx", "gb.trav", Vector3(-2.0, 2.11,  13.0), Vector3(4.0, 1.38, 2.0), true)
	k.call("bx", "gb.trav", Vector3( 2.0, 2.11,  13.0), Vector3(4.0, 1.38, 2.0), true)
	k.call("bx", "gb.trav", Vector3(-2.0, 2.11, -13.0), Vector3(4.0, 1.38, 2.0), true)
	k.call("bx", "gb.trav", Vector3( 2.0, 2.11, -13.0), Vector3(4.0, 1.38, 2.0), true)

	# Section-cut poché strips embedded inside the 1.38 m Sanctum slab right behind x = 0.0 & z = +3.10 (ZERO hairline seams in 19 & 20!)
	k.call("bx", "gb.poche", Vector3(-0.08, 2.08,  0.00), Vector3(0.12, 1.30, 27.60), false)
	k.call("bx", "gb.poche", Vector3( 0.00, 2.08,  3.04), Vector3(23.80, 1.30, 0.10), false)

	# Octagonal Inlaid Travertine & Brass Azimuth Floor Rings framing the Megalith Triangle (staggered base_y -> ZERO coplanar!)
	var outer_apron_p: Array[Vector2] = [Vector2(9.60, 0.00), Vector2(9.60, 0.085), Vector2(8.35, 0.085), Vector2(8.35, 0.00)]
	k.call("lathe_at", "gb.trav", Vector2(0.0, 0.0), outer_apron_p, 8, 2.76)
	var compass_ring_p: Array[Vector2] = [Vector2(8.34, 0.00), Vector2(8.34, 0.148), Vector2(7.92, 0.148), Vector2(7.92, 0.00)]
	k.call("lathe_at", "gb.brass", Vector2(0.0, 0.0), compass_ring_p, 32, 2.72)

	# ---- 2. Eight Octagonal Carved Travertine & Walnut Piers Anchoring the Overhead 17.5 m Brass Meridian Ring!
	for pi in 8:
		var a := float(pi) * TAU / 8.0 + PI / 8.0
		var px := cos(a) * 11.45
		var pz := sin(a) * 11.45
		k.call("bx", "gb.trav.d", Vector3(px, 3.30, pz), Vector3(1.55, 1.00, 1.55), true)
		k.call("bx", "gb.trav",   Vector3(px, 6.80, pz), Vector3(1.18, 6.10, 1.18), true)
		k.call("bx", "gb.kashi",  Vector3(px, 6.80, pz), Vector3(1.24, 1.40, 0.62), false)
		k.call("bx", "gb.kashi",  Vector3(px, 6.80, pz), Vector3(0.62, 1.40, 1.24), false)
		k.call("bx", "gb.walnut", Vector3(px, 10.10, pz), Vector3(1.36, 0.52, 1.36), false)
		k.call("bx", "gb.gilt",   Vector3(px, 10.42, pz), Vector3(1.42, 0.14, 1.42), false)

	# Glazed Cobalt-and-Turquoise North & South Pishtaq Portal Crowns (with moulded bases & impost capitals -> refined piers in Shot 04!)
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "gb.trav.d", Vector3(sx * 3.25, 4.55,  13.0), Vector3(1.50, 3.50, 2.0), true)
		k.call("bx", "gb.trav",   Vector3(sx * 3.25, 2.66,  13.0), Vector3(1.74, 0.44, 2.24), false)
		k.call("bx", "gb.trav",   Vector3(sx * 3.25, 6.12,  13.0), Vector3(1.72, 0.34, 2.20), false)
		k.call("bx", "gb.kashi",  Vector3(sx * 3.25, 5.56,  13.0), Vector3(1.60, 0.36, 2.08), false)
		k.call("bx", "gb.kashi",  Vector3(sx * 3.25, 4.55,  11.96), Vector3(1.05, 2.80, 0.08), false)
		k.call("bx", "gb.trav.d", Vector3(sx * 3.25, 5.50, -13.0), Vector3(1.50, 5.40, 2.0), true)
		k.call("bx", "gb.cobalt", Vector3(sx * 3.25, 5.50, -11.96), Vector3(1.05, 4.40, 0.08), false)
	# South Pishtaq underside ceiling (y = 6.30 m, edge-to-edge at x = 0.0!)
	k.call("bx", "gb.walnut", Vector3(-2.0, 6.42, 13.0), Vector3(4.0, 0.24, 2.10), true)
	k.call("bx", "gb.walnut", Vector3( 2.0, 6.42, 13.0), Vector3(4.0, 0.24, 2.10), true)
	# North Pishtaq decorative upper arch spandrel (tucked cleanly between x=±2.50 piers, edge-to-edge at x=0!)
	k.call("bx", "gb.trav",   Vector3(-1.24,  7.85, -13.0), Vector3(2.48, 1.35, 1.85), false)
	k.call("bx", "gb.trav",   Vector3( 1.24,  7.85, -13.0), Vector3(2.48, 1.35, 1.85), false)
	k.call("bx", "gb.cobalt", Vector3(-1.18,  7.85, -12.02), Vector3(2.36, 0.88, 0.08), false)
	k.call("bx", "gb.cobalt", Vector3( 1.18,  7.85, -12.02), Vector3(2.36, 0.88, 0.08), false)
	k.call("bx", "gb.poche",  Vector3(-0.10,  7.85, -13.0), Vector3(0.14, 1.18, 1.40), false)

	# ---- 3. SUSPENDED 17.5 m BRASS CELESTIAL MERIDIAN SIGHT-RING (r = 8.75 m, +1.40 m clear OUTSIDE all 3 Megaliths!)
	var ring_rig: Dictionary = Parts.meridian_sky_ring(k, z, Vector3(0.0, 2.8, 0.0), 8.75, 10.30, lmask)

	# ---- 4. CENTRAL BLACK-BASALT WATER-MIRROR DISH (d = 4.2 m at (0, 2.8, 0)!)
	var mirror_rig: Dictionary = Parts.water_mirror_dish(k, z, Vector3(0.0, 2.8, 0.0), lmask)

	# ---- 5. THE THREE IDENTICAL REVERED ANCIENT MEGALITHS (KMegalith.build + Live Station Shader!)
	var repo_root := ProjectSettings.globalize_path("res://").path_join("..").simplify_path()
	var mega_mats := {}
	KMegalith.build_materials(repo_root, mega_mats)
	var st_stone_mat: ShaderMaterial = (mega_mats["mega_lunar_cyan"] as ShaderMaterial).duplicate()
	var st_slit_mat: ShaderMaterial = (mega_mats["mega_slit_lunar"] as ShaderMaterial).duplicate()
	st_stone_mat.set_shader_parameter("lunar_mode", 1.0)
	st_stone_mat.set_shader_parameter("lunar_phase", 0.05)
	st_stone_mat.set_shader_parameter("glow_strength", 1.15)
	st_slit_mat.set_shader_parameter("lunar_mode", 1.0)
	st_slit_mat.set_shader_parameter("lunar_phase", 0.05)
	st_slit_mat.set_shader_parameter("glow_strength", 2.40)
	mega_mats["mega_lunar_cyan"] = st_stone_mat
	mega_mats["mega_slit_lunar"] = st_slit_mat

	var flat_ground := func(_x: float, _z: float) -> float: return 2.80
	var mega_root := Node3D.new()
	mega_root.name = "MegalithTriplet"
	z.add_child(mega_root)

	var yaws := [0.0, atan2(5.37, -3.10), atan2(-5.37, -3.10)]
	# Crisp architectural multi-stepped octagonal honed-basalt & brass plinths (ZERO bloated black rubber tires!)
	var m_brass_p: Array[Vector2] = [Vector2(2.20, 0.00), Vector2(2.20, 0.14), Vector2(1.98, 0.14), Vector2(1.98, 0.00)]
	var m_basalt_p: Array[Vector2] = [
		Vector2(1.96, 0.00), Vector2(1.96, 0.24), Vector2(1.80, 0.30),
		Vector2(1.48, 0.30), Vector2(1.42, 0.24), Vector2(1.42, 0.00),
	]
	var mega_nodes: Array[Node3D] = []
	for mi in 3:
		var xz: Vector2 = GbPlan.MEGALITH_XZ[mi]
		k.call("lathe_at", "gb.brass",   xz, m_brass_p,  16, 2.68)
		k.call("lathe_at", "gb.basalt",  xz, m_basalt_p, 12, 2.64)
		var rec := {
			"x": xz.x,
			"z": xz.y,
			"yaw": float(yaws[mi]),
			"formation": "solo",
			"state": "intact",
			"glow": "cyan",
			"cycle": "lunar",
			"revered": false,
			"wear": 0.24,
			"scale": 0.44,          # ~7.8 m tall sculptural monoliths matching blueprint!
			"design_seed": 77419,   # IDENTICAL DNA across all 3 triplet monoliths!
			"sil": "spomenik_fin",  # Iconic split-cleft Ancient monolith silhouette with blazing central slit!
		}
		var mnode: Node3D = KMegalith.build(rec, mega_mats, mega_root, flat_ground)
		mnode.name = "Megalith_%d" % (mi + 1)
		_set_layers_recursive(mnode, lmask)
		mega_nodes.append(mnode)

	# ---- 6. Three Translucent Harmonic Plasma Energy Arcs + Soft Halo Sheaths terminating cleanly INSIDE Megalith clefts!
	var arc_mat := StandardMaterial3D.new()
	arc_mat.albedo_color = Color(0.24, 0.94, 0.98, 0.0)
	arc_mat.emission_enabled = true
	arc_mat.emission = Color(0.24, 0.94, 0.98)
	arc_mat.emission_energy_multiplier = 0.0
	arc_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	arc_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var arc_halo_mat := StandardMaterial3D.new()
	arc_halo_mat.albedo_color = Color(0.24, 0.94, 0.98, 0.0)
	arc_halo_mat.emission_enabled = true
	arc_halo_mat.emission = Color(0.24, 0.94, 0.98)
	arc_halo_mat.emission_energy_multiplier = 0.0
	arc_halo_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	arc_halo_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var arc_meshes: Array[MeshInstance3D] = []
	for pair: Array in [[0, 1], [1, 2], [2, 0]]:
		var p0: Vector2 = GbPlan.MEGALITH_XZ[int(pair[0])]
		var p1: Vector2 = GbPlan.MEGALITH_XZ[int(pair[1])]
		var a3 := Vector3(p0.x, 7.6, p0.y)
		var b3 := Vector3(p1.x, 7.6, p1.y)
		var dv := b3 - a3
		var L := dv.length()
		var core := MeshInstance3D.new()
		var ccm := CylinderMesh.new(); ccm.top_radius = 0.028; ccm.bottom_radius = 0.028; ccm.height = L - 0.16; ccm.radial_segments = 10
		core.mesh = ccm; core.material_override = arc_mat
		core.transform = Transform3D(Basis.looking_at(dv.normalized(), Vector3.UP) * Basis(Vector3.RIGHT, PI * 0.5), (a3 + b3) * 0.5)
		core.layers = lmask; core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		z.add_child(core); arc_meshes.append(core)
		var halo := MeshInstance3D.new()
		var hcm := CylinderMesh.new(); hcm.top_radius = 0.095; hcm.bottom_radius = 0.095; hcm.height = L - 0.30; hcm.radial_segments = 10
		halo.mesh = hcm; halo.material_override = arc_halo_mat
		halo.transform = core.transform
		halo.layers = lmask; halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		z.add_child(halo); arc_meshes.append(halo)

	# ---- 7. Twelve Living-Flame Shadow-Pass Saffron Choir Braziers around the Octagonal Perimeter!
	var brazier_mat := StandardMaterial3D.new()
	brazier_mat.albedo_color = Color(1.00, 0.56, 0.12)
	brazier_mat.emission_enabled = true
	brazier_mat.emission = Color(1.00, 0.44, 0.08)
	brazier_mat.emission_energy_multiplier = 1.65
	brazier_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var brazier_nodes: Array[Node3D] = []
	var flame_nodes: Array[Node3D] = []
	for bp: Vector3 in [
		Vector3(-2.8, 2.8,  10.2), Vector3( 2.8, 2.8,  10.2),
		Vector3(-2.8, 2.8, -10.2), Vector3( 2.8, 2.8, -10.2),
		Vector3(-10.2, 2.8, -2.8), Vector3(-10.2, 2.8,  2.8),
		Vector3( 10.2, 2.8, -2.8), Vector3( 10.2, 2.8,  2.8),
		Vector3(-7.4, 2.8,  -7.4), Vector3( 7.4, 2.8,  -7.4),
		Vector3(-7.4, 2.8,   7.4), Vector3( 7.4, 2.8,   7.4),
	]:
		var br: Dictionary = Parts.choir_brazier(k, z, bp, lmask, brazier_mat)
		brazier_nodes.append(br["root"] as Node3D)
		flame_nodes.append(br["flames"] as Node3D)

	# ---- 8. Dynamic Station-Pass Megalith Lights (4 lamps within budget; wash travertine in Cyan or Amber!)
	var pass_lights: Array[OmniLight3D] = []
	for mi in 3:
		var xz: Vector2 = GbPlan.MEGALITH_XZ[mi]
		var l: OmniLight3D = z.call("lamp", Vector3(xz.x * 0.72, 6.2, xz.y * 0.72), Color(0.24, 0.94, 0.98), 0.15, 22.0, false)
		z.call("lights_too", l, ["kora_cloister", "ephemeris_gallery"])
		pass_lights.append(l)
	var mirror_light: OmniLight3D = z.call("lamp", Vector3(0.0, 4.2, 0.0), Color(0.24, 0.94, 0.98), 0.25, 18.0, false)
	z.call("lights_too", mirror_light, ["kora_cloister", "ephemeris_gallery"])
	pass_lights.append(mirror_light)

	z.set_meta("sanctum_rig", {
		"stone_mat": st_stone_mat,
		"slit_mat": st_slit_mat,
		"mirror": mirror_rig,
		"ring": ring_rig,
		"arc_mat": arc_mat,
		"arc_halo_mat": arc_halo_mat,
		"arc_meshes": arc_meshes,
		"brazier_mat": brazier_mat,
		"flame_nodes": flame_nodes,
		"pass_lights": pass_lights,
	})

	# ---- 9. Interactive Prompts ([E] & [Alt] — Megaliths [use], Water Mirror [look], Braziers [use]!)
	z.call("u", "megalith_north", Vector3(0.0, 4.1, -4.5), "Lay hand on the North Apex Ancient Megalith", func() -> void:
		host.call("action_touch_megalith", 0)
	, "use", {"shapes": [mega_nodes[0]]})
	z.call("u", "megalith_sw", Vector3(-3.8, 4.1, 2.2), "Lay hand on the South-West Ancient Megalith", func() -> void:
		host.call("action_touch_megalith", 1)
	, "use", {"shapes": [mega_nodes[1]]})
	z.call("u", "megalith_se", Vector3(3.8, 4.1, 2.2), "Lay hand on the South-East Ancient Megalith", func() -> void:
		host.call("action_touch_megalith", 2)
	, "use", {"shapes": [mega_nodes[2]]})
	z.call("u", "water_mirror", Vector3(0.0, 3.6, 2.6), "Gaze into the Black-Basalt Water-Mirror Dish", func() -> void:
		host.call("action_gaze_mirror")
	, "look", {"shapes": [mirror_rig["mesh"], mirror_rig["rim"]]})
	z.call("u", "choir_braziers", Vector3(-2.6, 3.9, 10.2), "Stoke the Shadow-Pass Saffron Choir Braziers", func() -> void:
		host.call("action_stoke_braziers")
	, "use", {"shapes": brazier_nodes})
