extends RefCounted
## 18-STATION HERO GEOLOGICAL, ARCHITECTURAL, SUNKEN-FLEET, AIR-BELL, CAVERN-VAULT & SUBGLACIAL SETPIECES
## (`godot/deeps/dp_setpieces_and_wrecks.gd`).
##
## Hydrates selective prototypes from `port-ships.glb` (`slCarrier#0` 328 m carrier, `slSub#0/#1` 150 m subs,
## `vsGiant#0`, `vsPanamax#0`, `vsFeeder#0`), `ringsea.glb` (`hykPearl`, `hykTrireme`, `arkDiveTender`,
## `arkCatamaran`, `salvageTug`), `ys-landmarks.glb` (`hyk_amphitriton`, `hyk_temple_tides`), `hykkousoi.glb`,
## `noahs-regret.glb`, and `props/trade/*.glb`, paired with bespoke 1K-PBR `OrganicLoft` & `KScript` setpieces.
##
## Guarantees (`godot-worldbuilding` Pitfalls §1, §2, §10, §12, §13, §15, §16):
##   - Zero raw untextured white blocks (`KitPbrHydrator` + `KratorVehiclesLoader` + `KratorMultikitCity`)
##   - Zero English `Label3D`s (`KScript` non-ASCII engraved steles only)
##   - Soft radial-alpha shaded `GPUParticles3D` (`billboard_keep_scale = true`, `SHADING_MODE_PER_VERTEX`)
##   - All spotlights lock `light_volumetric_fog_energy = 0.0` (`0` volumetric night/abyss self-glow!)

const KTexWire := preload("res://krator/ktex_wire.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const KScript := preload("res://krator/kscript_plaques.gd")
const KHazard := preload("res://krator/hazard/khazard.gd")
const DpFloraFauna := preload("res://deeps/dp_flora_and_fauna.gd")
const CHEMOCLINE_SHADER := preload("res://shaders/deeps_chemocline.gdshader")

const SHIP_PROTOS := [
	"port-ships:slCarrier#0",
	"port-ships:slSub#0",
	"port-ships:slSub#1",
	"port-ships:vsGiant#0",
	"port-ships:vsPanamax#0",
	"port-ships:vsFeeder#0",
]

const RINGSEA_PROTOS := [
	"ringsea:hykPearl#0",
	"ringsea:hykTrireme#0",
	"ringsea:arkDiveTender#0",
	"ringsea:arkCatamaran#0",
	"ringsea:salvageTug#0",
]

const FAUNA_PROTOS := [
	"fauna:ring-whale#0",
	"fauna:ring-squid#0",
	"fauna:ring-shark#0",
	"fauna:ring-dolphin#0",
	"fauna:manta-ray#0",
	"fauna:blue-marlin#0",
	"fauna:giant-sea-turtle#0",
	"fauna:giant-sea-lion#0",
	"fauna:reef-octopus#0",
	"fauna:banner-reef-fish#0",
	"fauna:glass-jelly#0",
	"fauna:lake-plesiosaur#0",
	"fauna:lake-sturgeon#0",
	"fauna:giant-catfish#0",
	"fauna:giant-pike#0",
	"fauna:ice-lake-char#0",
	"fauna:giant-hellbender#0",
	"fauna:hot-spring-axolotl#0",
]

const KIT_PROTOS := [
	"ys-landmarks:hyk_amphitriton#0",
	"ys-landmarks:hyk_temple_tides#0",
	"hykkousoi:hyk_aquaculture_pen#0",
	"hykkousoi:hyk_pier#0",
	"hykkousoi:hyk_wet_cells#0",
	"hykkousoi:hyk_span_l1#0",
	"hykkousoi:hyk_house_mid_1#0",
	"hykkousoi:hyk_house_mid_2#0",
	"noahs-regret:nr-anc-apt-drum#0",
	"noahs-regret:nr-anc-office-lens#0",
	"noahs-regret:nr-anc-apt-ribbon#0",
	"noahs-regret:nr-anc-reliquary#0",
]

static var _vloader: KratorVehiclesLoader = null
static var _multikit: KratorMultikitCity = null
static var _puff_tex: ImageTexture = null
static var _trade_cache: Dictionary = {}


static func ensure_loaders() -> void:
	if _vloader == null:
		_vloader = KratorVehiclesLoader.new("res://data/vehicles")
		_vloader.bevel = false
		for sp: String in SHIP_PROTOS:
			_vloader.only_protos[sp] = true
		for rp: String in RINGSEA_PROTOS:
			_vloader.only_protos[rp] = true
		for fp: String in FAUNA_PROTOS:
			_vloader.only_protos[fp] = true
		_vloader.ensure_collection("port-ships")
		_vloader.ensure_collection("ringsea")
		_vloader.ensure_collection("fauna")
	if _multikit == null:
		_multikit = KratorMultikitCity.new("res://data/kits", "hykkousoi")
		for kp: String in KIT_PROTOS:
			_multikit.only_protos[kp] = true
		_multikit.ensure_kit("ys-landmarks")
		_multikit.ensure_kit("hykkousoi")
		_multikit.ensure_kit("noahs-regret")


static func release_static_caches() -> void:
	_vloader = null
	_multikit = null
	_puff_tex = null
	for v_node: Variant in _trade_cache.values():
		if v_node is Node and is_instance_valid(v_node):
			(v_node as Node).free()
	_trade_cache.clear()


static func soft_puff_texture() -> ImageTexture:
	if _puff_tex != null:
		return _puff_tex
	var sz := 64
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	for y: int in range(sz):
		var ny := (float(y) + 0.5) / float(sz) * 2.0 - 1.0
		for x: int in range(sz):
			var nx := (float(x) + 0.5) / float(sz) * 2.0 - 1.0
			var r2 := nx * nx + ny * ny
			var a := clampf(pow(maxf(0.0, 1.0 - r2), 2.35), 0.0, 1.0)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	img.generate_mipmaps()
	_puff_tex = ImageTexture.create_from_image(img)
	return _puff_tex


static func instantiate_vehicle_proto(collection: String, key: String, variant: int, fallback_mat: Material) -> Node3D:
	ensure_loaders()
	var rec := _vloader.get_proto(collection, key, variant)
	if rec.is_empty():
		return null
	var root := Node3D.new()
	root.name = ("%s_%s_v%d" % [collection, key, variant]).validate_node_name()
	var am := ArrayMesh.new()
	for s_v: Variant in rec.get("surfaces", []):
		var sd: Dictionary = s_v
		var si := am.get_surface_count()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, sd["arrays"])
		var mat: Material = sd.get("material", null)
		if mat is StandardMaterial3D:
			var dm := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
			dm.emission_enabled = false
			dm.clearcoat_enabled = false
			dm.roughness = maxf(dm.roughness, 0.76)
			mat = dm
		elif mat == null:
			mat = fallback_mat
		if mat != null:
			am.surface_set_material(si, mat)
	var mi := MeshInstance3D.new()
	mi.name = "ProtoMesh"
	mi.mesh = am
	root.add_child(mi)
	return root


static func instantiate_kit_proto(kit_id: String, key: String, fallback_mat: Material) -> Node3D:
	ensure_loaders()
	var full_k := "%s:%s#0" % [kit_id, key]
	if not _multikit.protos.has(full_k):
		return null
	var rec: Dictionary = _multikit.protos[full_k]
	var root := Node3D.new()
	root.name = ("%s_%s" % [kit_id, key]).validate_node_name()
	var am := ArrayMesh.new()
	for s_v: Variant in rec.get("surfaces", []):
		var sd: Dictionary = s_v
		var si := am.get_surface_count()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, sd["arrays"])
		var mat: Material = sd.get("material", null)
		if mat is StandardMaterial3D:
			var dm := (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
			dm.emission_enabled = false
			dm.clearcoat_enabled = false
			dm.roughness = maxf(dm.roughness, 0.78)
			mat = dm
		elif mat == null or (mat is ShaderMaterial):
			mat = fallback_mat
		if mat != null:
			am.surface_set_material(si, mat)
	var mi := MeshInstance3D.new()
	mi.name = "KitMesh"
	mi.mesh = am
	root.add_child(mi)
	return root


static func spawn_trade_good(parent: Node3D, glb_file: String, pos: Vector3, yaw: float, scale_u: float = 1.0) -> Node3D:
	var n := KitPbrHydrator.load_runtime_glb_cached("res://data/props/trade/" + glb_file, _trade_cache)
	if n == null:
		return null
	n.name = ("Trade_" + glb_file.get_basename()).validate_node_name()
	n.position = pos
	n.rotation.y = yaw
	n.scale = Vector3.ONE * scale_u
	parent.add_child(n)
	return n


## 8-point perimeter terrain seating helper (`HillsideTerracePlinth` auto-extruded when relief > 0.35 m, Pitfall §2).
static func seat_structure_8pt(
	parent: Node3D,
	node: Node3D,
	sampler: RefCounted,
	cx: float,
	cz: float,
	half_ext: float,
	yaw: float,
	plinth_mat: Material,
	sink_m: float = 0.08
) -> Vector3:
	var min_y := INF
	var max_y := -INF
	var sum_y := 0.0
	for i: int in range(8):
		var a := float(i) * TAU / 8.0
		var h := float(sampler.call("terrain_h", cx + cos(a) * half_ext, cz + sin(a) * half_ext))
		min_y = minf(min_y, h)
		max_y = maxf(max_y, h)
		sum_y += h
	var hc := float(sampler.call("terrain_h", cx, cz))
	var seat_y := maxf(hc, sum_y / 8.0) - sink_m
	node.position = Vector3(cx, seat_y, cz)
	node.rotation.y = yaw
	parent.add_child(node)
	if max_y - min_y > 0.35 and plinth_mat != null:
		var ph := maxf(0.5, (seat_y - min_y) + 0.65)
		var cyl := CylinderMesh.new()
		cyl.top_radius = half_ext * 1.04
		cyl.bottom_radius = half_ext * 1.14
		cyl.height = ph
		cyl.radial_segments = 18
		cyl.material = plinth_mat
		var pmi := MeshInstance3D.new()
		pmi.name = node.name + "_TerracePlinth"
		pmi.mesh = cyl
		pmi.position = Vector3(cx, seat_y - ph * 0.5 + 0.04, cz)
		parent.add_child(pmi)
	return node.position


static func _make_plume_particles(
	parent: Node3D,
	pos: Vector3,
	col_core: Color,
	col_fade: Color,
	amount: int,
	lifetime: float,
	vel_up: float,
	scale_min: float,
	scale_max: float
) -> GPUParticles3D:
	var gp := GPUParticles3D.new()
	gp.position = pos
	gp.amount = amount
	gp.lifetime = lifetime
	gp.visibility_aabb = AABB(Vector3(-45, -10, -45), Vector3(90, 110, 90))

	var ppm := ParticleProcessMaterial.new()
	ppm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	ppm.emission_sphere_radius = 0.85
	ppm.direction = Vector3(0, 1, 0)
	ppm.spread = 14.0
	ppm.initial_velocity_min = vel_up * 0.75
	ppm.initial_velocity_max = vel_up * 1.25
	ppm.gravity = Vector3(0.35, 0.45, 0.15)
	ppm.scale_min = scale_min
	ppm.scale_max = scale_max

	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.22, 0.72, 1.0])
	grad.colors = PackedColorArray([
		Color(col_core.r, col_core.g, col_core.b, 0.0),
		Color(col_core.r, col_core.g, col_core.b, col_core.a),
		Color(col_fade.r, col_fade.g, col_fade.b, col_fade.a),
		Color(col_fade.r, col_fade.g, col_fade.b, 0.0),
	])
	var gtex := GradientTexture1D.new()
	gtex.gradient = grad
	ppm.color_ramp = gtex
	gp.process_material = ppm

	var qm := QuadMesh.new()
	qm.size = Vector2(1.0, 1.0)
	var sm := StandardMaterial3D.new()
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	sm.vertex_color_use_as_albedo = true
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	sm.billboard_keep_scale = true # Pitfall §10: mandatory so scale_min/max apply and never draw 1m white dots!
	sm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	sm.albedo_texture = soft_puff_texture()
	sm.roughness = 0.92
	sm.emission_enabled = false
	qm.material = sm
	gp.draw_pass_1 = qm
	parent.add_child(gp)
	return gp


static func _add_spotlight(parent: Node3D, pos: Vector3, target_dir: Vector3, col: Color, energy: float, rng: float, angle_deg: float = 38.0) -> SpotLight3D:
	var sp := SpotLight3D.new()
	sp.light_color = col
	sp.light_energy = energy
	sp.spot_range = rng
	sp.spot_angle = angle_deg
	sp.spot_attenuation = 1.15
	sp.shadow_enabled = false
	sp.light_volumetric_fog_energy = 0.0 # Pitfall §1: zero volumetric self-glow!
	parent.add_child(sp)
	sp.position = pos
	var d := target_dir.normalized() if target_dir.length_squared() > 1e-4 else Vector3.FORWARD
	var up_v := Vector3.FORWARD if absf(d.y) > 0.94 else Vector3.UP
	sp.look_at_from_position(pos, pos + d * 10.0, up_v)
	return sp


## Builds an interactive/walkable Winched Open-Bottom Paktong & 360-deg Rock-Crystal Air-Pocket Diving Bell
## (`air_pockets.append(Vector4(pos.x, pos.y + 1.35, pos.z, 1.48))`).
static func build_paktong_diving_bell(parent: Node3D, world_pos: Vector3, cable_top_y: float, mats: Dictionary, air_pockets: Array) -> Node3D:
	var bell := Node3D.new()
	bell.name = "PaktongCrystalDivingBell"
	bell.position = world_pos
	parent.add_child(bell)

	var paktong_mat: Material = mats["copper_dend"]
	var nephrite_mat: Material = mats["fauna_chitin"]

	# Winch umbilical cable up to surface tender / cavern roof
	var cab_h := maxf(4.0, cable_top_y - (world_pos.y + 3.1))
	var cab_m := CylinderMesh.new()
	cab_m.top_radius = 0.055
	cab_m.bottom_radius = 0.055
	cab_m.height = cab_h
	cab_m.material = paktong_mat
	var cab_mi := MeshInstance3D.new()
	cab_mi.name = "WinchCable"
	cab_mi.mesh = cab_m
	cab_mi.position = Vector3(0, 3.1 + cab_h * 0.5, 0)
	bell.add_child(cab_mi)

	# Walkable annular crew platform + StaticBody3D floor collider so `walk_mode` stands inside!
	var plat_m := CylinderMesh.new()
	plat_m.top_radius = 1.38
	plat_m.bottom_radius = 1.38
	plat_m.height = 0.18
	plat_m.radial_segments = 18
	plat_m.material = paktong_mat
	var plat_mi := MeshInstance3D.new()
	plat_mi.mesh = plat_m
	plat_mi.position = Vector3(0, -0.09, 0)
	bell.add_child(plat_mi)

	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var cshape := CylinderShape3D.new()
	cshape.radius = 1.38
	cshape.height = 0.22
	cs.shape = cshape
	cs.position = Vector3(0, -0.10, 0)
	sb.add_child(cs)
	bell.add_child(sb)

	# Cast-Paktong Crown Dome & Nephrite Ballast Ring
	var dome_m := CylinderMesh.new()
	dome_m.bottom_radius = 1.44
	dome_m.top_radius = 0.74
	dome_m.height = 0.78
	dome_m.radial_segments = 18
	dome_m.material = paktong_mat
	var dome_mi := MeshInstance3D.new()
	dome_mi.mesh = dome_m
	dome_mi.position = Vector3(0, 2.72, 0)
	bell.add_child(dome_mi)

	var bal_m := TorusMesh.new()
	bal_m.inner_radius = 1.24
	bal_m.outer_radius = 1.50
	bal_m.material = nephrite_mat
	var bal_mi := MeshInstance3D.new()
	bal_mi.mesh = bal_m
	bal_mi.position = Vector3(0, 0.22, 0)
	bell.add_child(bal_mi)

	for mi_i: int in range(6):
		var a := float(mi_i) * TAU / 6.0
		var mul := CylinderMesh.new()
		mul.top_radius = 0.07
		mul.bottom_radius = 0.07
		mul.height = 2.15
		mul.material = paktong_mat
		var mmi := MeshInstance3D.new()
		mmi.mesh = mul
		mmi.position = Vector3(cos(a) * 1.35, 1.28, sin(a) * 1.35)
		bell.add_child(mmi)

	var glass_m := CylinderMesh.new()
	glass_m.bottom_radius = 1.32
	glass_m.top_radius = 1.29
	glass_m.height = 2.08
	glass_m.radial_segments = 20
	glass_m.cap_top = false
	glass_m.cap_bottom = false
	var gm := StandardMaterial3D.new()
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gm.albedo_color = Color(0.82, 0.94, 0.98, 0.24)
	gm.roughness = 0.05
	gm.metallic = 0.12
	gm.cull_mode = BaseMaterial3D.CULL_DISABLED
	gm.emission_enabled = false
	glass_m.material = gm
	var gmi := MeshInstance3D.new()
	gmi.mesh = glass_m
	gmi.position = Vector3(0, 1.28, 0)
	bell.add_child(gmi)

	# Warm crystal-prism interior fill + outward forward/downward observation spotlights (`volumetric_fog_energy = 0.0`)
	var omni := OmniLight3D.new()
	omni.light_color = Color(1.0, 0.88, 0.68)
	omni.light_energy = 2.2
	omni.omni_range = 16.0
	omni.light_volumetric_fog_energy = 0.0
	omni.position = Vector3(0, 2.05, 0)
	bell.add_child(omni)
	_add_spotlight(bell, Vector3(0, 1.4, 1.3), Vector3(0, -0.32, 1.0), Color(0.95, 0.96, 1.0), 8.5, 85.0, 44.0)
	_add_spotlight(bell, Vector3(0, 1.4, -1.3), Vector3(0, -0.32, -1.0), Color(0.95, 0.96, 1.0), 6.5, 75.0, 44.0)

	air_pockets.append(Vector4(world_pos.x, world_pos.y + 1.35, world_pos.z, 1.48))
	return bell


## Builds the High-Pressure `210 atm` Dalab (`Ledge`) Titanium & Rock-Crystal Bathysphere (`Stations 04, 05, 11, 12, 13, 18`).
## Zero disconnected parts: solid forged titanium pressure sphere + flanged crystal observation cowls + 4 welded landing struts + hoist shackle!
static func build_dalab_bathysphere(parent: Node3D, world_pos: Vector3, yaw: float, mats: Dictionary, air_pockets: Array) -> Node3D:
	var pod := Node3D.new()
	pod.name = "DalabHighBaricBathysphere"
	pod.position = world_pos
	pod.rotation.y = yaw
	parent.add_child(pod)

	var ti_mat := StandardMaterial3D.new()
	ti_mat.albedo_color = Color(0.38, 0.42, 0.46)
	ti_mat.roughness = 0.48
	ti_mat.metallic = 0.58
	KTexWire.dress(ti_mat, "metal.steel.brushed", 1.2)
	var bz_mat: Material = mats["copper_dend"]

	# Solid 18 cm forged titanium-paktong pressure sphere
	var hull_sph := SphereMesh.new()
	hull_sph.radius = 1.72
	hull_sph.height = 3.44
	hull_sph.radial_segments = 28
	hull_sph.rings = 16
	hull_sph.material = ti_mat
	var h_mi := MeshInstance3D.new()
	h_mi.name = "TitaniumPressureSphere"
	h_mi.mesh = hull_sph
	pod.add_child(h_mi)

	# Thick forged equatorial bronze-paktong collar + top hoisting turret welded into sphere
	var eq := TorusMesh.new()
	eq.inner_radius = 1.56
	eq.outer_radius = 1.94
	eq.material = bz_mat
	var eq_mi := MeshInstance3D.new()
	eq_mi.mesh = eq
	pod.add_child(eq_mi)

	var hatch := CylinderMesh.new()
	hatch.top_radius = 0.52
	hatch.bottom_radius = 0.68
	hatch.height = 0.75
	hatch.material = bz_mat
	var hatch_mi := MeshInstance3D.new()
	hatch_mi.mesh = hatch
	hatch_mi.position = Vector3(0, 1.72, 0)
	pod.add_child(hatch_mi)

	# Front & twin side bevelled Paktong rock-crystal observation viewport cowls
	var lens_mat := StandardMaterial3D.new()
	lens_mat.albedo_color = Color(0.56, 0.84, 0.94)
	lens_mat.roughness = 0.08
	lens_mat.metallic = 0.22
	for vp_rot: Vector3 in [Vector3(PI * 0.5, 0.0, 0.0), Vector3(PI * 0.5, 1.05, 0.0), Vector3(PI * 0.5, -1.05, 0.0)]:
		var vp_piv := Node3D.new()
		vp_piv.rotation.y = vp_rot.y
		pod.add_child(vp_piv)
		var bezel := CylinderMesh.new()
		bezel.top_radius = 0.56
		bezel.bottom_radius = 0.72
		bezel.height = 0.42
		bezel.material = bz_mat
		var b_mi := MeshInstance3D.new()
		b_mi.mesh = bezel
		b_mi.rotation.x = PI * 0.5
		b_mi.position = Vector3(0, 0.12, 1.58)
		vp_piv.add_child(b_mi)
		var lens := SphereMesh.new()
		lens.radius = 0.48
		lens.height = 0.96
		lens.material = lens_mat
		var l_mi := MeshInstance3D.new()
		l_mi.mesh = lens
		l_mi.scale = Vector3(1.0, 1.0, 0.45)
		l_mi.position = Vector3(0, 0.12, 1.74)
		vp_piv.add_child(l_mi)

	# Twin lower landing skids + 4 diagonal struts welded solidly into the pressure sphere belly!
	for sgn: float in [-1.0, 1.0]:
		OrganicLoft.build_continuous_limb(
			pod,
			[Vector3(sgn * 1.25, -1.55, -1.55), Vector3(sgn * 1.32, -1.92, 0.0), Vector3(sgn * 1.25, -1.72, 1.75)],
			[0.14, 0.16, 0.12],
			[Color(0.35, 0.38, 0.42), Color(0.45, 0.48, 0.52), Color(0.55, 0.58, 0.62)],
			ti_mat, 10, 2
		)
		for z_st: float in [-0.85, 0.85]:
			OrganicLoft.build_continuous_limb(
				pod,
				[Vector3(sgn * 0.78, -1.15, z_st * 0.75), Vector3(sgn * 1.30, -1.86, z_st)],
				[0.13, 0.11],
				[Color(0.42, 0.45, 0.48), Color(0.36, 0.39, 0.42)],
				bz_mat, 8, 1
			)

	# Umbilical tether cable anchored directly into the top hoisting turret
	var u_cab := CylinderMesh.new()
	u_cab.top_radius = 0.065
	u_cab.bottom_radius = 0.065
	u_cab.height = 140.0
	u_cab.material = bz_mat
	var u_mi := MeshInstance3D.new()
	u_mi.mesh = u_cab
	u_mi.position = Vector3(0, 71.9, 0)
	pod.add_child(u_mi)

	var om := OmniLight3D.new()
	om.light_color = Color(0.90, 0.95, 1.0)
	om.light_energy = 2.8
	om.omni_range = 24.0
	om.light_volumetric_fog_energy = 0.0
	om.position = Vector3(0, 0.2, 2.3)
	pod.add_child(om)
	_add_spotlight(pod, Vector3(-0.85, 0.35, 1.85), Vector3(0.05, -0.16, 1.0), Color(0.92, 0.97, 1.0), 16.0, 145.0, 40.0)
	_add_spotlight(pod, Vector3(0.85, 0.35, 1.85), Vector3(-0.05, 0.10, 1.0), Color(0.92, 0.97, 1.0), 14.0, 145.0, 44.0)

	air_pockets.append(Vector4(world_pos.x, world_pos.y, world_pos.z, 1.72))
	return pod


static func add_chemocline_sheet(
	parent: Node3D,
	y_level: float,
	mode: int,
	col_a: Color,
	col_b: Color,
	amp: float,
	opacity: float,
	tilt_x: float = 0.0
) -> ShaderMaterial:
	var pm := PlaneMesh.new()
	pm.size = Vector2(1400.0, 1400.0)
	pm.subdivide_width = 96
	pm.subdivide_depth = 96
	var sm := ShaderMaterial.new()
	sm.shader = CHEMOCLINE_SHADER
	sm.set_shader_parameter("layer_mode", mode)
	sm.set_shader_parameter("primary_col", col_a)
	sm.set_shader_parameter("secondary_col", col_b)
	sm.set_shader_parameter("wave_amp", amp)
	sm.set_shader_parameter("opacity_max", opacity)
	sm.render_priority = 4
	var mi := MeshInstance3D.new()
	mi.name = "ChemoclineInterfaceSheet_%d" % mode
	mi.mesh = pm
	mi.material_override = sm
	mi.position = Vector3(0, y_level, 0)
	mi.rotation.z = tilt_x
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return sm


## Enclosed `CULL_DISABLED` subterranean cavern rock ceiling dome + hanging stalactites for `sunless_alph` & `phreatic_karst` (Pitfall §10: 0 sky leak!).
static func add_enclosed_cavern_vault(parent: Node3D, crown_y: float, arch_drop: float, radius_xz: float, rock_mat: Material) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n_az := 36
	var n_r := 14
	var grid: Array = []
	for ir: int in range(n_r + 1):
		var u := float(ir) / float(n_r)
		var r := radius_xz * u
		var arch_y := crown_y - arch_drop * pow(u, 2.05)
		var row: Array = []
		for ia: int in range(n_az + 1):
			var th := float(ia % n_az) / float(n_az) * TAU
			var rough := 2.4 * sin(th * 5.0 + u * 8.0) * sin(u * PI) + 1.4 * cos(th * 9.0 - u * 6.0) * sin(u * PI)
			var p := Vector3(cos(th) * r, arch_y + rough, sin(th) * r)
			var nrm := Vector3(-cos(th) * 0.45, -1.0, -sin(th) * 0.45).normalized()
			var c := Color(0.36, 0.40, 0.42).lerp(Color(0.62, 0.66, 0.68), 1.0 - u * 0.55)
			row.append([p, nrm, Vector2(float(ia) / float(n_az) * 8.0, u * 6.0), c])
		grid.append(row)
	for ir2: int in range(n_r):
		for ia2: int in range(n_az):
			OrganicLoft._tri(st, grid[ir2][ia2], grid[ir2][ia2 + 1], grid[ir2 + 1][ia2])
			OrganicLoft._tri(st, grid[ir2][ia2 + 1], grid[ir2 + 1][ia2 + 1], grid[ir2 + 1][ia2])
	# Add 18 sculpted hanging marble stalactites welded into the cavern roof!
	for si: int in range(18):
		var sa := float(si) * 2.39996
		var sr := 10.0 + float(si) * 4.2
		var su := clampf(sr / radius_xz, 0.0, 0.85)
		var sy0 := crown_y - arch_drop * pow(su, 2.05) + 0.8
		var sh := 4.5 + float(si % 4) * 2.4
		var sx := cos(sa) * sr
		var sz := sin(sa) * sr
		OrganicLoft.append_tube_to_st(
			st,
			[Vector3(sx, sy0, sz), Vector3(sx, sy0 - sh * 0.55, sz), Vector3(sx, sy0 - sh, sz)],
			[1.35, 0.62, 0.10],
			[Color(0.45, 0.50, 0.52), Color(0.64, 0.68, 0.70), Color(0.76, 0.80, 0.82)],
			10, 2
		)
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.name = "EnclosedCavernVaultDome"
	mi.mesh = st.commit()
	var dm := (rock_mat as StandardMaterial3D).duplicate() as StandardMaterial3D
	dm.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = dm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


## Builds all bespoke geological, architectural, wreck, vehicle, trade-good & hazard setpieces for `station_id`.
static func build_station_setpieces(
	station_id: String,
	root: Node3D,
	sampler: RefCounted,
	mats: Dictionary,
	tex_cache: Dictionary,
	hazard_world: Variant,
	hazard_ids: Array[String],
	air_pockets: Array,
	chemocline_mats: Array[ShaderMaterial]
) -> Dictionary:
	var counts := {
		"structures": 0,
		"wrecks": 0,
		"landforms": 0,
		"trade_goods": 0,
		"hazards": 0,
		"air_pockets": 0,
	}
	var rock_dark := DpFloraFauna.make_pbr_mat("rock.basalt", Color(0.56, 0.58, 0.60), 0.86, 0.02, 0.35, tex_cache, false)
	var marble_mat := DpFloraFauna.make_pbr_mat("rock.marble.white", Color(0.88, 0.90, 0.88), 0.80, 0.02, 0.42, tex_cache, false)
	var hull_sulfide := DpFloraFauna.make_pbr_mat("rock.basalt", Color(0.32, 0.35, 0.38), 0.80, 0.28, 0.55, tex_cache, false)

	var add_hz := func(hid: String, pos: Vector3, h_dict: Dictionary) -> void:
		if hazard_world == null or hazard_world.get("hazards") == null:
			return
		var hz_set: Variant = hazard_world.get("hazards")
		if hz_set.has_method("add"):
			hz_set.call("add", KHazard.record(hid, [pos.x, pos.y, pos.z], h_dict))
			hazard_ids.append(hid)
			counts["hazards"] = int(counts["hazards"]) + 1

	match station_id:
		"ys_shelf":
			# Drowned Hykkousoi streets, Temple of Tides, giant-oyster aquaculture pens, amphora middens & overhead boats
			for spec: Array in [
				["ys-landmarks", "hyk_temple_tides", 8.0, 18.0, 16.0, -0.35],
				["hykkousoi", "hyk_aquaculture_pen", -22.0, -18.0, 9.0, 0.25],
				["hykkousoi", "hyk_aquaculture_pen", 28.0, -24.0, 9.0, -0.45],
				["hykkousoi", "hyk_house_mid_1", -38.0, 12.0, 8.0, 0.85],
				["hykkousoi", "hyk_house_mid_2", 42.0, 6.0, 8.0, -1.10],
				["hykkousoi", "hyk_wet_cells", -12.0, 44.0, 8.5, 0.15],
				["hykkousoi", "hyk_span_l1", 6.0, -12.0, 11.0, 0.40],
			]:
				var kp := instantiate_kit_proto(str(spec[0]), str(spec[1]), marble_mat)
				if kp != null:
					seat_structure_8pt(root, kp, sampler, float(spec[2]), float(spec[3]), float(spec[4]), float(spec[5]), marble_mat, 0.22)
					counts["structures"] = int(counts["structures"]) + 1
			# Overhead floating pearling baghlahs & trireme at `y = 0.0` (casting hull silhouettes under Snell's window!)
			for vspec: Array in [["hykPearl", -14.0, -28.0, 0.5], ["hykPearl", 24.0, -8.0, -0.8], ["hykTrireme", -6.0, 28.0, 1.2]]:
				var vp := instantiate_vehicle_proto("ringsea", str(vspec[0]), 0, marble_mat)
				if vp != null:
					vp.position = Vector3(float(vspec[1]), -0.35, float(vspec[2]))
					vp.rotation.y = float(vspec[3])
					root.add_child(vp)
					counts["structures"] = int(counts["structures"]) + 1
			for tg: Array in [
				["pearl_nacre_ambergris_strongbox.glb", -18.0, -16.0, 0.4],
				["bay_murex_royal_dye_amphora.glb", 4.0, -8.0, 1.1],
				["bay_murex_royal_dye_amphora.glb", 5.5, -7.2, 2.3],
			]:
				var th := float(sampler.call("terrain_h", float(tg[1]), float(tg[2])))
				if spawn_trade_good(root, str(tg[0]), Vector3(float(tg[1]), th + 0.02, float(tg[2])), float(tg[3]), 1.35) != null:
					counts["trade_goods"] = int(counts["trade_goods"]) + 1
			add_hz.call("ys_cenote_current", Vector3(36.0, -52.0, 62.0), {"kind": "drown", "danger": 0.75, "dose": 0.4, "shape": {"type": "cyl", "r": 22.0, "h": 34.0}, "look": false})

		"still_edge":
			# Grown Nacreous Cantilever Terraces & Temple of Amphitriton at `+11.5 m` (`168.5 m` depth) over the `y = -4.0 m` (`184 m`) pink-milky Still!
			var sm_still := add_chemocline_sheet(root, -4.0, 0, Color(0.78, 0.56, 0.64), Color(0.46, 0.28, 0.38), 2.1, 0.90)
			chemocline_mats.append(sm_still)
			var amph := instantiate_kit_proto("ys-landmarks", "hyk_amphitriton", marble_mat)
			if amph != null:
				amph.scale = Vector3.ONE * 0.48
				seat_structure_8pt(root, amph, sampler, 2.0, -16.0, 18.0, 0.08, marble_mat, 0.25)
				counts["structures"] = int(counts["structures"]) + 1
			# Grown organic nacreous shelf brackets cantilevering out over the drop-off lip
			for ni: int in range(7):
				var nx := -42.0 + float(ni) * 14.5
				var nz := -2.0 + 5.0 * sin(float(ni) * 1.1)
				var ny := float(sampler.call("terrain_h", nx, nz))
				var st_n := SurfaceTool.new()
				st_n.begin(Mesh.PRIMITIVE_TRIANGLES)
				OrganicLoft.append_blade_or_petal_to_st(st_n, Vector3.ZERO, Vector3(0, 0, 1), 11.5, 13.0, 0.85, 0.25, Color(0.68, 0.64, 0.72), Color(0.94, 0.90, 0.96))
				st_n.generate_tangents()
				var nmi := MeshInstance3D.new()
				nmi.name = "GrownNacreCantilever_%d" % ni
				nmi.mesh = st_n.commit()
				nmi.material_override = mats["nacre_shell"]
				nmi.position = Vector3(nx, maxf(2.5, ny + 0.5), nz)
				root.add_child(nmi)
				counts["landforms"] = int(counts["landforms"]) + 1
			# Subtle nacre shrine lantern spot illuminating Amphitriton above the pink cloud
			_add_spotlight(root, Vector3(-18.0, 22.0, -30.0), Vector3(0.45, -0.35, 0.75), Color(0.84, 0.92, 1.0), 7.5, 95.0, 48.0)
			var th_st := float(sampler.call("terrain_h", -8.0, -4.0))
			if spawn_trade_good(root, "pearl_nacre_ambergris_strongbox.glb", Vector3(-8.0, th_st + 0.04, -4.0), 0.3, 1.5) != null:
				counts["trade_goods"] = int(counts["trade_goods"]) + 1
			add_hz.call("still_h2s_abyss", Vector3(0.0, -48.0, 35.0), {"kind": "gas", "danger": 1.0, "dose": 3.2, "shape": {"type": "cyl", "r": 260.0, "h": 44.0}, "look": false})
			add_hz.call("still_veilrider_prowl", Vector3(6.0, -6.0, 18.0), {"kind": "hunter", "danger": 0.92, "dose": 0.0, "shape": {"type": "sphere", "r": 38.0}, "look": false})

		"black_tide":
			# Cyclone-tilted H2S Still sheet sloshing into the shallow coral reef + Winched Paktong Diving Bell!
			var sm_bt := add_chemocline_sheet(root, -26.0, 0, Color(0.74, 0.54, 0.58), Color(0.42, 0.30, 0.34), 2.6, 0.84, 0.14)
			chemocline_mats.append(sm_bt)
			var tender := instantiate_vehicle_proto("ringsea", "arkDiveTender", 0, rock_dark)
			if tender != null:
				tender.position = Vector3(-16.0, -0.30, -14.0)
				tender.rotation.y = 0.45
				root.add_child(tender)
				counts["structures"] = int(counts["structures"]) + 1
			var bh_bt := float(sampler.call("terrain_h", -16.0, -14.0))
			build_paktong_diving_bell(root, Vector3(-16.0, bh_bt + 3.2, -14.0), 0.0, mats, air_pockets)
			counts["structures"] = int(counts["structures"]) + 1
			counts["air_pockets"] = air_pockets.size()
			# Submerged makatea coral pinnacles (half-bleached pale white where washed by H2S!)
			for ci: int in range(10):
				var ca := float(ci) * 2.39996
				var cr := 18.0 + float(ci) * 8.5
				var cx := cos(ca) * cr
				var cz := sin(ca) * cr
				var cy := float(sampler.call("terrain_h", cx, cz))
				var rmesh := OrganicLoft.build_bevelled_rock_mesh(Vector3(4.2, 8.5 + float(ci % 3) * 3.0, 4.0), 0.28, mats["brucite_alk"] if cx > -8.0 else mats["sponge_silica"], 301 + ci)
				var rmi := MeshInstance3D.new()
				rmi.mesh = rmesh
				rmi.position = Vector3(cx, cy - 0.6, cz)
				root.add_child(rmi)
				counts["landforms"] = int(counts["landforms"]) + 1
			var bt_ty := float(sampler.call("terrain_h", -12.0, -10.0))
			if spawn_trade_good(root, "pearl_nacre_ambergris_strongbox.glb", Vector3(-12.0, bt_ty + 0.04, -10.0), 0.5, 1.45) != null:
				counts["trade_goods"] = int(counts["trade_goods"]) + 1
			add_hz.call("black_tide_upwelling", Vector3(28.0, -28.0, 10.0), {"kind": "gas", "danger": 0.95, "dose": 2.4, "shape": {"type": "cyl", "r": 95.0, "h": 38.0}, "look": false})

		"hook_fleet":
			# Anoxic H2S Preserved Cataclysm Naval Task-Force (`slCarrier#0` 328 m, `slSub#0`, `slSub#1`, `vsGiant#0`, `vsPanamax#0`)!
			for ship_spec: Array in [
				["slCarrier", 0, 12.0, 26.0, 0.34, 0.04, 0.02, 0.52],
				["slSub", 0, -28.0, -16.0, -0.48, 0.03, -0.02, 0.72],
				["slSub", 1, 56.0, -48.0, 1.15, 0.42, 0.06, 0.68],
				["vsGiant", 0, -96.0, 58.0, 0.78, -0.08, 0.04, 0.50],
				["vsPanamax", 0, 108.0, 72.0, -0.92, 0.14, -0.03, 0.55],
			]:
				var sh_node := instantiate_vehicle_proto("port-ships", str(ship_spec[0]), int(ship_spec[1]), hull_sulfide)
				if sh_node != null:
					var sx := float(ship_spec[2])
					var sz := float(ship_spec[3])
					var sy := float(sampler.call("terrain_h", sx, sz))
					sh_node.scale = Vector3.ONE * float(ship_spec[7])
					sh_node.position = Vector3(sx, sy + 1.8, sz)
					sh_node.rotation = Vector3(float(ship_spec[6]), float(ship_spec[4]), float(ship_spec[5]))
					root.add_child(sh_node)
					counts["wrecks"] = int(counts["wrecks"]) + 1
			# Active Ancient/Deviser salvage bathysphere hovering off to port of the carrier's ski-jump bow with powerful dual spotlights!
			var sub_y := float(sampler.call("terrain_h", -22.0, -34.0)) + 14.5
			build_dalab_bathysphere(root, Vector3(-22.0, sub_y, -34.0), 0.42, mats, air_pockets)
			counts["structures"] = int(counts["structures"]) + 1
			counts["air_pockets"] = air_pockets.size()
			_add_spotlight(root, Vector3(-18.0, sub_y + 4.0, -28.0), Vector3(0.42, -0.18, 0.88), Color(0.92, 0.96, 1.0), 22.0, 185.0, 46.0)
			for tg2: Array in [
				["hookfleet_salvage_alloy_bundle.glb", -14.0, -26.0, 0.5],
				["ancient_salvage_crate.glb", -10.5, -24.0, 1.3],
			]:
				var ty2 := float(sampler.call("terrain_h", float(tg2[1]), float(tg2[2])))
				if spawn_trade_good(root, str(tg2[0]), Vector3(float(tg2[1]), ty2 + 0.05, float(tg2[2])), float(tg2[3]), 1.6) != null:
					counts["trade_goods"] = int(counts["trade_goods"]) + 1
			add_hz.call("hook_abyss_crush", Vector3(0.0, -15.0, 0.0), {"kind": "gravity", "danger": 1.0, "dose": 5.5, "shape": {"type": "cyl", "r": 280.0, "h": 90.0}, "look": false})

		"ring_smokers":
			# 7 Towering 18-38 m (0.75 g) Chalcopyrite-Anhydrite Black-Smoker Chimneys + Superheated 275 C Black Plumes!
			var smoker_sites := [
				Vector3(4.0, 0, 14.0), Vector3(-16.0, 0, -18.0), Vector3(22.0, 0, -12.0),
				Vector3(-24.0, 0, 32.0), Vector3(28.0, 0, 48.0), Vector3(-8.0, 0, -52.0), Vector3(14.0, 0, 74.0),
			]
			for si: int in range(smoker_sites.size()):
				var sp: Vector3 = smoker_sites[si]
				var by := float(sampler.call("terrain_h", sp.x, sp.z))
				var ch_h := 19.0 + float(si % 4) * 5.8
				var st_c := SurfaceTool.new()
				st_c.begin(Mesh.PRIMITIVE_TRIANGLES)
				var c_b := Color(0.10, 0.09, 0.10)
				var c_m := Color(0.46, 0.24, 0.08)
				var c_t := Color(0.68, 0.44, 0.14)
				OrganicLoft.append_tube_to_st(
					st_c,
					[Vector3(0, -1.2, 0), Vector3(0.3, ch_h * 0.35, -0.2), Vector3(-0.2, ch_h * 0.72, 0.3), Vector3(0, ch_h, 0)],
					[3.2, 2.0, 1.35, 0.72],
					[c_b, c_m, c_m, c_t],
					16, 3
				)
				# Fluted parasitic vent spires welded into main chimney trunk
				for pi: int in range(3):
					var pa := float(pi) * 2.1 + float(si)
					var py := ch_h * (0.28 + 0.20 * float(pi))
					var pd := Vector3(cos(pa), 0.0, sin(pa))
					OrganicLoft.append_tube_to_st(
						st_c,
						[pd * 0.6 + Vector3(0, py - 1.5, 0), pd * 1.5 + Vector3(0, py + 1.8, 0), pd * 1.7 + Vector3(0, py + 4.8, 0)],
						[0.85, 0.55, 0.28],
						[c_b, c_m, c_t],
						10, 2
					)
				st_c.generate_tangents()
				var cmi := MeshInstance3D.new()
				cmi.name = "BlackSmokerChimney_%d" % si
				cmi.mesh = st_c.commit()
				cmi.material_override = rock_dark
				cmi.position = Vector3(sp.x, by, sp.z)
				root.add_child(cmi)
				counts["landforms"] = int(counts["landforms"]) + 1
				_make_plume_particles(root, Vector3(sp.x, by + ch_h + 0.3, sp.z), Color(0.24, 0.22, 0.20, 0.90), Color(0.14, 0.13, 0.15, 0.42), 56, 5.5, 6.2, 1.8, 5.8)
				add_hz.call("smoker_scald_%d" % si, Vector3(sp.x, by + ch_h + 4.0, sp.z), {"kind": "heat", "danger": 0.95, "dose": 4.5, "shape": {"type": "cyl", "r": 5.5, "h": 14.0}, "look": false})
			var sub_sm := float(sampler.call("terrain_h", 14.0, -18.0)) + 10.5
			build_dalab_bathysphere(root, Vector3(14.0, sub_sm, -18.0), -0.45, mats, air_pockets)
			counts["structures"] = int(counts["structures"]) + 1
			counts["air_pockets"] = air_pockets.size()
			_add_spotlight(root, Vector3(-18.0, sub_sm + 2.0, -28.0), Vector3(0.36, 0.18, 0.91), Color(1.0, 0.94, 0.84), 26.0, 165.0, 52.0)
			var sy_tr := float(sampler.call("terrain_h", -10.0, -8.0))
			if spawn_trade_good(root, "sulfur_block_stack.glb", Vector3(-10.0, sy_tr + 0.05, -8.0), 0.4, 1.6) != null:
				counts["trade_goods"] = int(counts["trade_goods"]) + 1

		"farside_kelp":
			# Overhead whaling / coastal catamarans at `y = 0.0` + submerged basalt stacks + trade barrels
			for vspec2: Array in [["arkCatamaran", -16.0, -12.0, 0.35], ["arkDiveTender", 12.0, 22.0, -0.75]]:
				var vk := instantiate_vehicle_proto("ringsea", str(vspec2[0]), 0, rock_dark)
				if vk != null:
					vk.position = Vector3(float(vspec2[1]), -0.35, float(vspec2[2]))
					vk.rotation.y = float(vspec2[3])
					root.add_child(vk)
					counts["structures"] = int(counts["structures"]) + 1
			for bi: int in range(8):
				var bx := -48.0 + float(bi) * 14.0
				var bz := -32.0 + 26.0 * sin(float(bi) * 1.4)
				var by2 := float(sampler.call("terrain_h", bx, bz))
				var bm := OrganicLoft.build_bevelled_rock_mesh(Vector3(4.5, 5.2, 4.0), 0.25, rock_dark, 401 + bi)
				var bmi := MeshInstance3D.new()
				bmi.mesh = bm
				bmi.position = Vector3(bx, by2 - 0.5, bz)
				root.add_child(bmi)
				counts["landforms"] = int(counts["landforms"]) + 1
			var ky_tr := float(sampler.call("terrain_h", -18.0, -16.0))
			if spawn_trade_good(root, "farside_kelp_potash_coral_lime_barrel.glb", Vector3(-18.0, ky_tr + 0.05, -16.0), 0.7, 1.5) != null:
				counts["trade_goods"] = int(counts["trade_goods"]) + 1
			add_hz.call("farside_swell_race", Vector3(-10.0, -10.0, 0.0), {"kind": "drown", "danger": 0.65, "dose": 0.35, "shape": {"type": "cyl", "r": 80.0, "h": 18.0}, "look": false})

		"arch_lostcity":
			# 6 Towering 42-66 m Chalk-White pH 11.5 Lost-City Brucite-Aragonite Towers + Fleetborn Ark Chains & Hydrophone Jars!
			var lc_sites := [
				Vector3(4.0, 0, 16.0), Vector3(-14.0, 0, -6.0), Vector3(18.0, 0, -28.0),
				Vector3(-20.0, 0, 44.0), Vector3(24.0, 0, 56.0), Vector3(-6.0, 0, 78.0),
			]
			for li: int in range(lc_sites.size()):
				var lp: Vector3 = lc_sites[li]
				var ly := float(sampler.call("terrain_h", lp.x, lp.z))
				var lh := 38.0 + float(li % 3) * 11.5
				var st_l := SurfaceTool.new()
				st_l.begin(Mesh.PRIMITIVE_TRIANGLES)
				var cw0 := Color(0.70, 0.86, 0.84)
				var cw1 := Color(0.96, 0.98, 0.97)
				OrganicLoft.append_tube_to_st(
					st_l,
					[Vector3(0, -1.8, 0), Vector3(0, lh * 0.35, 0), Vector3(0.2, lh * 0.72, -0.2), Vector3(0, lh, 0)],
					[3.8, 2.7, 1.9, 1.1],
					[cw0, cw1, cw1, cw1],
					18, 3
				)
				# Beehive carbonate flanges up the Lost-City spire
				for fi: int in range(7):
					var fa := float(fi) * 2.39996
					var fy := lh * (0.16 + 0.11 * float(fi))
					OrganicLoft.append_blade_or_petal_to_st(st_l, Vector3(0, fy, 0), Vector3(cos(fa), 0, sin(fa)), 3.4, 3.2, 0.55, 0.15, cw0, cw1)
				st_l.generate_tangents()
				var lmi := MeshInstance3D.new()
				lmi.name = "LostCityBruciteTower_%d" % li
				lmi.mesh = st_l.commit()
				lmi.material_override = mats["brucite_alk"]
				lmi.position = Vector3(lp.x, ly, lp.z)
				root.add_child(lmi)
				counts["landforms"] = int(counts["landforms"]) + 1
				_make_plume_particles(root, Vector3(lp.x, ly + lh + 0.2, lp.z), Color(0.75, 0.96, 0.95, 0.48), Color(0.65, 0.90, 0.92, 0.16), 28, 5.0, 2.8, 1.2, 3.8)
			# Fleetborn Ark-Ward mooring chains & 260 Hz nephrite tsunami-hydrophone jars + Winched Paktong Bell!
			for ci2: int in range(3):
				var cx2 := -18.0 + float(ci2) * 18.0
				var cz2 := -24.0 + float(ci2) * 20.0
				var cy2 := float(sampler.call("terrain_h", cx2, cz2))
				OrganicLoft.build_continuous_limb(
					root,
					[Vector3(cx2, cy2 - 0.5, cz2), Vector3(cx2 + 1.5, cy2 + 45.0, cz2), Vector3(cx2 + 2.5, 110.0, cz2)],
					[0.18, 0.15, 0.15],
					[Color(0.35, 0.42, 0.40), Color(0.45, 0.52, 0.48), Color(0.45, 0.52, 0.48)],
					mats["copper_dend"], 8, 2
				)
				counts["structures"] = int(counts["structures"]) + 1
			var bell_y := float(sampler.call("terrain_h", -20.0, -36.0)) + 16.0
			build_paktong_diving_bell(root, Vector3(-20.0, bell_y, -36.0), 115.0, mats, air_pockets)
			counts["structures"] = int(counts["structures"]) + 1
			counts["air_pockets"] = air_pockets.size()
			var lc_ty := float(sampler.call("terrain_h", -8.0, -14.0))
			if spawn_trade_good(root, "farport_pelagic_monopoly_strongbox.glb", Vector3(-8.0, lc_ty + 0.05, -14.0), 0.6, 1.5) != null:
				counts["trade_goods"] = int(counts["trade_goods"]) + 1
			add_hz.call("lostcity_alkali_plume", Vector3(4.0, -32.0, 16.0), {"kind": "acid", "danger": 0.72, "dose": 0.85, "shape": {"type": "cyl", "r": 12.0, "h": 42.0}, "look": false})

		"tsunami_hadal":
			# 30 m Sculpted Leviathan Whale-Fall Skeleton at `1,040 m` (`80 atm`) + Megatsunami Nephrite/Serpentinite Boulders!
			var st_w := SurfaceTool.new()
			st_w.begin(Mesh.PRIMITIVE_TRIANGLES)
			var cb0 := Color(0.72, 0.70, 0.64)
			var cb1 := Color(0.90, 0.88, 0.82)
			var wf_y := float(sampler.call("terrain_h", 2.0, 10.0)) + 0.35
			# 6.5 m Cranium & twin curved mandibles
			OrganicLoft._append_organic_spheroid(st_w, Vector3(0, 1.35, 11.5), 1.65, 1.25, cb0, cb1, 16, 8, 501)
			for sgn_j: float in [-1.0, 1.0]:
				OrganicLoft.append_tube_to_st(
					st_w,
					[Vector3(sgn_j * 1.1, 0.9, 11.8), Vector3(sgn_j * 1.55, 0.45, 14.8), Vector3(sgn_j * 0.45, 0.35, 17.6)],
					[0.34, 0.26, 0.14],
					[cb0, cb1, cb1],
					10, 2
				)
			# 24 Vertebral centrum discs + neural spines + 16 pairs of arching rib cages!
			for vi: int in range(24):
				var vt := float(vi) / 23.0
				var vz := lerpf(10.2, -14.5, vt)
				var vr := lerpf(0.68, 0.18, vt)
				var vy := lerpf(1.45, 0.45, vt) + 0.35 * sin(vt * PI)
				OrganicLoft._append_organic_spheroid(st_w, Vector3(0, vy, vz), vr, vr * 0.95, cb0, cb1, 10, 5, 520 + vi)
				OrganicLoft.append_tube_to_st(st_w, [Vector3(0, vy, vz), Vector3(0, vy + vr * 2.1, vz - 0.18)], [vr * 0.32, vr * 0.12], [cb0, cb1], 6, 1)
				if vi >= 1 and vi <= 16:
					var rib_w := sin(float(vi) / 17.0 * PI) * 3.2 + 0.9
					for sgn_r: float in [-1.0, 1.0]:
						OrganicLoft.append_tube_to_st(
							st_w,
							[Vector3(sgn_r * vr * 0.5, vy, vz), Vector3(sgn_r * rib_w, vy - 0.15, vz - 0.25), Vector3(sgn_r * rib_w * 0.82, -0.35, vz - 0.4)],
							[0.20, 0.16, 0.09],
							[cb0, cb1, cb0],
							8, 2
						)
			st_w.generate_tangents()
			var wmi := MeshInstance3D.new()
			wmi.name = "LeviathanWhaleFallSkeleton"
			wmi.mesh = st_w.commit()
			wmi.material_override = mats["nacre_shell"]
			wmi.position = Vector3(2.0, wf_y, 10.0)
			wmi.rotation.y = 0.24
			root.add_child(wmi)
			counts["landforms"] = int(counts["landforms"]) + 1
			# Megatsunami turbidite boulders
			for ti2: int in range(12):
				var tx := -36.0 + float(ti2 % 4) * 24.0 + sin(float(ti2)) * 6.0
				var tz := -38.0 + float(ti2 / 4) * 32.0
				if Vector2(tx - 2.0, tz - 10.0).length() < 16.0:
					tx += 22.0
				var ty3 := float(sampler.call("terrain_h", tx, tz))
				var bm2 := OrganicLoft.build_bevelled_rock_mesh(Vector3(3.2, 2.4, 2.8), 0.26, mats["fauna_chitin"], 550 + ti2)
				var bmi2 := MeshInstance3D.new()
				bmi2.mesh = bm2
				bmi2.position = Vector3(tx, ty3 - 0.4, tz)
				root.add_child(bmi2)
				counts["landforms"] = int(counts["landforms"]) + 1
			var sub_h := instantiate_vehicle_proto("port-ships", "slSub", 0, hull_sulfide)
			var sub_hy := float(sampler.call("terrain_h", -18.0, -32.0)) + 8.5
			if sub_h != null:
				sub_h.scale = Vector3.ONE * 0.18
				sub_h.position = Vector3(-18.0, sub_hy, -32.0)
				sub_h.rotation.y = 0.48
				root.add_child(sub_h)
				counts["structures"] = int(counts["structures"]) + 1
			_add_spotlight(root, Vector3(-14.0, sub_hy, -24.0), Vector3(0.38, -0.22, 0.90), Color(0.90, 0.96, 1.0), 18.0, 145.0, 44.0)
			air_pockets.append(Vector4(-18.0, sub_hy, -32.0, 3.2))
			counts["air_pockets"] = air_pockets.size()
			var th_ty := float(sampler.call("terrain_h", -4.0, 4.0))
			if spawn_trade_good(root, "pearl_nacre_ambergris_strongbox.glb", Vector3(-4.0, th_ty + 0.05, 4.0), 0.35, 1.5) != null:
				counts["trade_goods"] = int(counts["trade_goods"]) + 1
			add_hz.call("hadal_trench_crush", Vector3(0.0, -75.0, 0.0), {"kind": "gravity", "danger": 1.0, "dose": 6.5, "shape": {"type": "cyl", "r": 260.0, "h": 110.0}, "look": false})

		"dorado_sunken":
			# Dorado Drowned Metropolis (`noahs-regret.glb` towers + flooded glass skybridges + breached reactor crater + Yusar bell)
			for ar_spec: Array in [
				["noahs-regret", "nr-anc-apt-drum", -32.0, 14.0, 18.0, 0.2, 0.55],
				["noahs-regret", "nr-anc-office-lens", 52.0, -18.0, 18.0, -0.5, 0.58],
				["noahs-regret", "nr-anc-apt-ribbon", -18.0, -68.0, 20.0, 0.7, 0.52],
				["noahs-regret", "nr-anc-reliquary", 18.0, 24.0, 14.0, 0.0, 0.65],
			]:
				var an := instantiate_kit_proto(str(ar_spec[0]), str(ar_spec[1]), rock_dark)
				if an != null:
					an.scale = Vector3.ONE * float(ar_spec[6])
					seat_structure_8pt(root, an, sampler, float(ar_spec[2]), float(ar_spec[3]), float(ar_spec[4]), float(ar_spec[5]), rock_dark, 0.4)
					counts["structures"] = int(counts["structures"]) + 1
			# Two procedural drowned skyscraper monoliths rising through `y = 0.0` joined by an intact `-26 m` glass transit skybridge!
			for tw_pos: Vector3 in [Vector3(-24.0, -38.0, -10.0), Vector3(36.0, -38.0, -10.0)]:
				var tm := OrganicLoft.build_bevelled_rock_mesh(Vector3(11.0, 46.0, 11.0), 0.05, rock_dark, 601)
				var tmi := MeshInstance3D.new()
				tmi.name = "DrownedSkyscraperTower"
				tmi.mesh = tm
				tmi.position = tw_pos
				root.add_child(tmi)
				counts["structures"] = int(counts["structures"]) + 1
			var br_cyl := CylinderMesh.new()
			br_cyl.top_radius = 2.6
			br_cyl.bottom_radius = 2.6
			br_cyl.height = 56.0
			var br_mat := StandardMaterial3D.new()
			br_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			br_mat.albedo_color = Color(0.55, 0.82, 0.86, 0.42)
			br_mat.roughness = 0.12
			br_mat.emission_enabled = false
			br_cyl.material = br_mat
			var br_mi := MeshInstance3D.new()
			br_mi.name = "FloodedGlassTransitSkybridge"
			br_mi.mesh = br_cyl
			br_mi.position = Vector3(6.0, -22.0, -10.0)
			br_mi.rotation.z = PI * 0.5
			root.add_child(br_mi)
			counts["structures"] = int(counts["structures"]) + 1
			build_paktong_diving_bell(root, Vector3(-16.0, -28.0, -26.0), 0.0, mats, air_pockets)
			counts["structures"] = int(counts["structures"]) + 1
			counts["air_pockets"] = air_pockets.size()
			var dy_tr := float(sampler.call("terrain_h", -8.0, -22.0))
			if spawn_trade_good(root, "theodiga_deviser_artifact_crate.glb", Vector3(-8.0, dy_tr + 0.05, -22.0), 0.5, 1.5) != null:
				counts["trade_goods"] = int(counts["trade_goods"]) + 1
			add_hz.call("dorado_reactor_throat", Vector3(18.0, -110.0, 24.0), {"kind": "rad", "danger": 0.72, "dose": 0.9, "shape": {"type": "sphere", "r": 32.0}, "look": false})

		"shim_fjord_deep":
			# Drowned Iron Republic Granite Hydro-Lock Intake Tower, Twin Riveted Penstocks & Clockwork Paktong Bell!
			var h_lock := float(sampler.call("terrain_h", 4.0, -22.0))
			var tw_lock := OrganicLoft.build_bevelled_rock_mesh(Vector3(8.5, 28.0, 8.5), 0.06, marble_mat, 641)
			var l_mi := MeshInstance3D.new()
			l_mi.name = "DrownedHydroLockIntakeTower"
			l_mi.mesh = tw_lock
			l_mi.position = Vector3(4.0, h_lock - 1.2, -22.0)
			root.add_child(l_mi)
			counts["structures"] = int(counts["structures"]) + 1
			for sgn_p: float in [-1.0, 1.0]:
				var px_p := 4.0 + sgn_p * 3.4
				OrganicLoft.build_continuous_limb(
					root,
					[
						Vector3(px_p, h_lock + 6.0, -18.0),
						Vector3(px_p, float(sampler.call("terrain_h", px_p, 12.0)) + 2.2, 12.0),
						Vector3(px_p, float(sampler.call("terrain_h", px_p, 56.0)) + 1.8, 56.0),
					],
					[1.45, 1.45, 1.40],
					[Color(0.45, 0.36, 0.28), Color(0.52, 0.42, 0.32), Color(0.38, 0.32, 0.26)],
					mats["copper_dend"], 14, 3
				)
				counts["structures"] = int(counts["structures"]) + 1
			for ei: int in range(10):
				var ex := -44.0 + float(ei) * 10.5
				var ez := -8.0 + float(ei % 3) * 18.0
				var ey := float(sampler.call("terrain_h", ex, ez))
				var em := OrganicLoft.build_bevelled_rock_mesh(Vector3(3.4, 2.8, 3.0), 0.28, rock_dark, 660 + ei)
				var emi := MeshInstance3D.new()
				emi.mesh = em
				emi.position = Vector3(ex, ey - 0.4, ez)
				root.add_child(emi)
				counts["landforms"] = int(counts["landforms"]) + 1
			var by_sh := float(sampler.call("terrain_h", -18.0, -36.0)) + 8.0
			build_paktong_diving_bell(root, Vector3(-18.0, by_sh, -36.0), 120.0, mats, air_pockets)
			counts["structures"] = int(counts["structures"]) + 1
			counts["air_pockets"] = air_pockets.size()
			var sf_ty := float(sampler.call("terrain_h", -6.0, -18.0))
			if spawn_trade_good(root, "ancient_salvage_crate.glb", Vector3(-6.0, sf_ty + 0.05, -18.0), 0.4, 1.55) != null:
				counts["trade_goods"] = int(counts["trade_goods"]) + 1
			add_hz.call("fjord_thermocline_chill", Vector3(0.0, -65.0, 40.0), {"kind": "cold", "danger": 0.55, "dose": 0.35, "shape": {"type": "cyl", "r": 180.0, "h": 95.0}, "look": false})

		"silkhead_brine":
			# 420 m Underwater Hypersaline Brine-Lake Shoreline (`y = +5.0 m`, `layer_mode = 1`) + Trona-Encrusted Megadam Towers & Barge!
			var sm_br := add_chemocline_sheet(root, 5.0, 1, Color(0.70, 0.82, 0.78), Color(0.24, 0.36, 0.34), 0.85, 0.92)
			chemocline_mats.append(sm_br)
			for tx_m: float in [-16.0, 18.0]:
				var ty_m := float(sampler.call("terrain_h", tx_m, -8.0))
				var dm_m := OrganicLoft.build_bevelled_rock_mesh(Vector3(6.8, 34.0, 6.8), 0.08, mats["trona_salt"], 701 + int(absf(tx_m)))
				var dm_mi := MeshInstance3D.new()
				dm_mi.name = "TronaEncrustedMegadamIntake"
				dm_mi.mesh = dm_m
				dm_mi.position = Vector3(tx_m, ty_m - 2.0, -8.0)
				root.add_child(dm_mi)
				counts["structures"] = int(counts["structures"]) + 1
			var barge := instantiate_vehicle_proto("port-ships", "vsFeeder", 0, mats["trona_salt"])
			if barge != null:
				var bgy := float(sampler.call("terrain_h", 8.0, 26.0))
				barge.scale = Vector3.ONE * 0.42
				barge.position = Vector3(8.0, bgy + 1.4, 26.0)
				barge.rotation = Vector3(0.08, 0.65, -0.18)
				root.add_child(barge)
				counts["wrecks"] = int(counts["wrecks"]) + 1
			var sub_br := float(sampler.call("terrain_h", -8.0, -14.0)) + 7.5
			build_dalab_bathysphere(root, Vector3(-8.0, sub_br, -14.0), 0.42, mats, air_pockets)
			counts["structures"] = int(counts["structures"]) + 1
			counts["air_pockets"] = air_pockets.size()
			_add_spotlight(root, Vector3(-14.0, sub_br + 4.0, -18.0), Vector3(0.38, -0.32, 0.86), Color(0.95, 0.96, 0.92), 20.0, 150.0, 48.0)
			if spawn_trade_good(root, "ancient_salvage_crate.glb", Vector3(-12.0, float(sampler.call("terrain_h", -12.0, -16.0)) + 0.05, -16.0), 0.3, 1.5) != null:
				counts["trade_goods"] = int(counts["trade_goods"]) + 1
			add_hz.call("silkhead_pickled_brine_pool", Vector3(0.0, -26.0, 35.0), {"kind": "acid", "danger": 0.88, "dose": 1.6, "shape": {"type": "cyl", "r": 220.0, "h": 62.0}, "look": false})

		"baikal_glass_abyss":
			# 2,448 m (184.3 atm) Ultra-Clear Rift-Rim Graben Floor: Dalab Bathysphere, Drowned Glass-Tree Relicts & Floor Thermal Seeps!
			var bath_y := float(sampler.call("terrain_h", -6.0, 12.0)) + 8.5
			build_dalab_bathysphere(root, Vector3(-6.0, bath_y, 12.0), -0.65, mats, air_pockets)
			counts["structures"] = int(counts["structures"]) + 1
			counts["air_pockets"] = air_pockets.size()
			_add_spotlight(root, Vector3(-10.0, bath_y + 2.0, 10.0), Vector3(0.25, 0.22, -0.94), Color(0.88, 0.96, 1.0), 24.0, 195.0, 48.0)
			# Drowned Rift-Rim hexagonal glass-tree silica columns resting along the fault-mirror talus toe
			var glass_mat := StandardMaterial3D.new()
			glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			glass_mat.albedo_color = Color(0.62, 0.88, 0.96, 0.68)
			glass_mat.roughness = 0.14
			glass_mat.metallic = 0.10
			glass_mat.emission_enabled = false
			for gi: int in range(9):
				var gx := -46.0 + float(gi) * 11.5
				var gz := -12.0 - float(gi % 3) * 8.0
				var gy := float(sampler.call("terrain_h", gx, gz))
				var st_g := SurfaceTool.new()
				st_g.begin(Mesh.PRIMITIVE_TRIANGLES)
				var gh := 9.0 + float(gi % 4) * 3.5
				OrganicLoft.append_tube_to_st(
					st_g,
					[Vector3(0, -0.8, 0), Vector3(0.2, gh * 0.5, 0.4), Vector3(0.4, gh, 0.9)],
					[0.58, 0.42, 0.18],
					[Color(0.55, 0.82, 0.92), Color(0.78, 0.94, 0.98), Color(0.90, 0.98, 1.0)],
					6, 2
				)
				st_g.generate_tangents()
				var gmi := MeshInstance3D.new()
				gmi.name = "SubmergedGlassTreeRelict_%d" % gi
				gmi.mesh = st_g.commit()
				gmi.material_override = glass_mat
				gmi.position = Vector3(gx, gy, gz)
				gmi.rotation = Vector3(0.18 * float(gi % 3), float(gi), -0.12)
				root.add_child(gmi)
				counts["landforms"] = int(counts["landforms"]) + 1
			# Sub-lacustrine warm floor mineral seeps at -68 m (`2,448 m` depth!)
			for vs_x: float in [-8.0, 14.0]:
				var vs_y := float(sampler.call("terrain_h", vs_x, -6.0))
				_make_plume_particles(root, Vector3(vs_x, vs_y + 0.4, -6.0), Color(0.72, 0.92, 0.98, 0.52), Color(0.52, 0.78, 0.92, 0.15), 26, 5.5, 2.6, 0.8, 2.8)
			if spawn_trade_good(root, "frost_coral_brine_carboy.glb", Vector3(-6.0, float(sampler.call("terrain_h", -6.0, 6.0)) + 0.05, 6.0), 0.8, 1.6) != null:
				counts["trade_goods"] = int(counts["trade_goods"]) + 1
			add_hz.call("baikal_184atm_crush", Vector3(0.0, -50.0, 0.0), {"kind": "gravity", "danger": 1.0, "dose": 12.0, "shape": {"type": "cyl", "r": 280.0, "h": 140.0}, "look": false})

		"cthonos_limnic":
			# 1,153 m (88.2 atm) Cthonos Gas-Charged Rift Graben: Ascending CO2/CH4 Limnic Bubble Curtains + Sunken Cthonos Buttresses!
			for bp_xz: Vector2 in [Vector2(0.0, 8.0), Vector2(-28.0, -18.0), Vector2(26.0, 32.0), Vector2(14.0, -24.0)]:
				var bpy := float(sampler.call("terrain_h", bp_xz.x, bp_xz.y))
				_make_plume_particles(root, Vector3(bp_xz.x, bpy + 0.3, bp_xz.y), Color(0.76, 0.94, 0.98, 0.65), Color(0.55, 0.82, 0.92, 0.22), 48, 6.0, 6.5, 0.55, 2.2)
				add_hz.call("cthonos_limnic_plume_%d" % int(absf(bp_xz.x) + absf(bp_xz.y)), Vector3(bp_xz.x, bpy + 22.0, bp_xz.y), {
					"kind": "gas", "danger": 0.98, "dose": 3.4,
					"move": {"speed": 0.45, "pull": [0.0, -4.8, 0.0]},
					"shape": {"type": "cyl", "r": 12.0, "h": 48.0}, "look": false
				})
			for bi2: int in range(6):
				var bx2 := -44.0 + float(bi2) * 18.0
				var bz2 := -12.0 + 22.0 * cos(float(bi2) * 1.3)
				var by3 := float(sampler.call("terrain_h", bx2, bz2))
				var bm3 := OrganicLoft.build_bevelled_rock_mesh(Vector3(4.5, 11.0, 3.8), 0.10, rock_dark, 780 + bi2)
				var bmi3 := MeshInstance3D.new()
				bmi3.name = "FallenCthonosArcologyButtress_%d" % bi2
				bmi3.mesh = bm3
				bmi3.position = Vector3(bx2, by3 - 0.8, bz2)
				bmi3.rotation = Vector3(0.28, float(bi2), -0.22)
				root.add_child(bmi3)
				counts["structures"] = int(counts["structures"]) + 1
			var cth_sub_y := float(sampler.call("terrain_h", 14.0, -16.0)) + 8.5
			build_dalab_bathysphere(root, Vector3(14.0, cth_sub_y, -16.0), -0.48, mats, air_pockets)
			counts["structures"] = int(counts["structures"]) + 1
			counts["air_pockets"] = air_pockets.size()
			_add_spotlight(root, Vector3(-16.0, cth_sub_y + 2.5, -24.0), Vector3(0.42, 0.05, 0.90), Color(0.90, 0.96, 1.0), 22.0, 165.0, 48.0)
			if spawn_trade_good(root, "theodiga_deviser_artifact_crate.glb", Vector3(-10.0, float(sampler.call("terrain_h", -10.0, -14.0)) + 0.05, -14.0), 0.9, 1.5) != null:
				counts["trade_goods"] = int(counts["trade_goods"]) + 1

		"spider_airbells":
			# 12 Silvery Translucent Breathable Spider-Silk Air-Bell Domes (`1.4-4.2 m` diameter, real 3D `air_pocket` cutouts!) + Travertine Vents!
			var silk_mat := StandardMaterial3D.new()
			silk_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			silk_mat.albedo_color = Color(0.86, 0.94, 0.96, 0.48)
			silk_mat.roughness = 0.28
			silk_mat.metallic = 0.22
			silk_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			silk_mat.emission_enabled = false

			var bell_coords := [
				Vector3(-18.0, 0, -12.0), Vector3(6.0, 0, 8.0), Vector3(-24.0, 0, 6.0),
				Vector3(26.0, 0, 14.0), Vector3(2.0, 0, -26.0), Vector3(-8.0, 0, 24.0),
				Vector3(18.0, 0, -14.0), Vector3(-34.0, 0, -24.0), Vector3(36.0, 0, -8.0),
				Vector3(-12.0, 0, 42.0), Vector3(14.0, 0, 38.0), Vector3(0.0, 0, -6.0),
			]
			for ai: int in range(bell_coords.size()):
				var ap: Vector3 = bell_coords[ai]
				var ay := float(sampler.call("terrain_h", ap.x, ap.z))
				var rad := 2.15 if ai < 6 else 1.25
				var hover_y := ay + 3.4 + float(ai % 3) * 1.1
				var dome := SphereMesh.new()
				dome.radius = rad
				dome.height = rad * 1.55
				dome.is_hemisphere = true
				dome.radial_segments = 22
				dome.rings = 10
				dome.material = silk_mat
				var dmi := MeshInstance3D.new()
				dmi.name = "SpiderSilkAirBellDome_%d" % ai
				dmi.mesh = dome
				dmi.position = Vector3(ap.x, hover_y, ap.z)
				root.add_child(dmi)
				counts["structures"] = int(counts["structures"]) + 1
				# 5 radial spider-silk guy-cables anchoring the air-bell dome down to the basalt crater bed!
				for gi2: int in range(5):
					var ga := float(gi2) * TAU / 5.0 + float(ai) * 0.3
					var gx2 := ap.x + cos(ga) * (rad * 1.85)
					var gz2 := ap.z + sin(ga) * (rad * 1.85)
					var gy2 := float(sampler.call("terrain_h", gx2, gz2))
					OrganicLoft.build_continuous_limb(
						root,
						[Vector3(ap.x + cos(ga) * rad * 0.92, hover_y + 0.08, ap.z + sin(ga) * rad * 0.92), Vector3(gx2, gy2 - 0.15, gz2)],
						[0.035, 0.025],
						[Color(0.92, 0.95, 0.96), Color(0.82, 0.88, 0.86)],
						mats["brucite_alk"], 6, 1
					)
				if ai < 7:
					air_pockets.append(Vector4(ap.x, hover_y + rad * 0.35, ap.z, rad * 0.92))
			counts["air_pockets"] = air_pockets.size()
			# Warm alkaline travertine vent cones
			for vx_sp: float in [-10.0, 16.0]:
				var vy_sp := float(sampler.call("terrain_h", vx_sp, 2.0))
				var vm_sp := OrganicLoft.build_bevelled_rock_mesh(Vector3(2.4, 3.8, 2.4), 0.22, mats["brucite_alk"], 811 + int(absf(vx_sp)))
				var vmi_sp := MeshInstance3D.new()
				vmi_sp.mesh = vm_sp
				vmi_sp.position = Vector3(vx_sp, vy_sp - 0.4, 2.0)
				root.add_child(vmi_sp)
				counts["landforms"] = int(counts["landforms"]) + 1
				_make_plume_particles(root, Vector3(vx_sp, vy_sp + 3.3, 2.0), Color(0.85, 0.96, 0.94, 0.50), Color(0.75, 0.90, 0.88, 0.16), 24, 4.5, 2.4, 0.45, 1.4)
			if spawn_trade_good(root, "chitin_scute_bale.glb", Vector3(-14.0, float(sampler.call("terrain_h", -14.0, -18.0)) + 0.05, -18.0), 0.4, 1.45) != null:
				counts["trade_goods"] = int(counts["trade_goods"]) + 1
			add_hz.call("spider_vent_warmth", Vector3(16.0, -24.0, 2.0), {"kind": "heat", "danger": 0.45, "dose": 0.55, "shape": {"type": "cyl", "r": 6.5, "h": 10.0}, "look": false})

		"sunless_alph":
			# Enclosed Dark-Marble Subterranean Vault Dome + Drowned Fluted Xanadui Pleasure-Dome Colonnades + Roaring Alph Plunge-Jet!
			var alph_floor_y := float(sampler.call("terrain_h", 0.0, -8.0))
			add_enclosed_cavern_vault(root, alph_floor_y + 24.0, 56.0, 220.0, marble_mat)
			counts["landforms"] = int(counts["landforms"]) + 1
			# Drowned Xanadui fluted marble pleasure-pavilion rotunda & colonnade arches
			for col_i: int in range(10):
				var ca2 := float(col_i) / 10.0 * TAU
				var cx3 := 4.0 + cos(ca2) * 14.5
				var cz3 := -6.0 + sin(ca2) * 14.5
				var cy3 := float(sampler.call("terrain_h", cx3, cz3))
				var col_h := 11.5 if col_i % 3 != 0 else 6.8 # Broken vs standing fluted marble columns
				var cm_p := CylinderMesh.new()
				cm_p.top_radius = 0.72
				cm_p.bottom_radius = 0.86
				cm_p.height = col_h
				cm_p.radial_segments = 16
				cm_p.material = marble_mat
				var cmi_p := MeshInstance3D.new()
				cmi_p.name = "DrownedXanaduPleasureColumn_%d" % col_i
				cmi_p.mesh = cm_p
				cmi_p.position = Vector3(cx3, cy3 + col_h * 0.5 - 0.4, cz3)
				root.add_child(cmi_p)
				counts["structures"] = int(counts["structures"]) + 1
			# Underwater Alph swallow-hole cataract bubble plunge-jet descending from cavern throat!
			_make_plume_particles(root, Vector3(0.0, alph_floor_y + 4.0, -24.0), Color(0.76, 0.98, 0.94, 0.78), Color(0.45, 0.82, 0.78, 0.30), 64, 4.2, 7.5, 1.8, 5.6)
			var alph_bell_y := float(sampler.call("terrain_h", -16.0, 18.0)) + 8.0
			build_paktong_diving_bell(root, Vector3(-16.0, alph_bell_y, 18.0), 54.0, mats, air_pockets)
			counts["structures"] = int(counts["structures"]) + 1
			counts["air_pockets"] = air_pockets.size()
			_add_spotlight(root, Vector3(-12.0, alph_bell_y + 2.5, 12.0), Vector3(0.32, 0.14, -0.93), Color(0.84, 0.98, 0.94), 22.0, 165.0, 56.0)
			if spawn_trade_good(root, "pearl_nacre_ambergris_strongbox.glb", Vector3(4.0, float(sampler.call("terrain_h", 4.0, -6.0)) + 0.05, -6.0), 0.5, 1.5) != null:
				counts["trade_goods"] = int(counts["trade_goods"]) + 1
			add_hz.call("alph_cataract_downdraft", Vector3(0.0, -24.0, -34.0), {"kind": "drown", "danger": 0.88, "dose": 0.9, "move": {"speed": 0.4, "pull": [0.0, -3.6, 0.0]}, "shape": {"type": "cyl", "r": 18.0, "h": 48.0}, "look": false})

		"phreatic_karst":
			# Enclosed Phreatic Conduit & Active 55 C Flooded Naica Hall of 14 m (0.75 g) Translucent Selenite Megacrystals + KScript Stele!
			var pk_floor_y := float(sampler.call("terrain_h", 0.0, 6.0))
			add_enclosed_cavern_vault(root, pk_floor_y + 21.0, 52.0, 210.0, marble_mat)
			counts["landforms"] = int(counts["landforms"]) + 1
			var sel_mat := StandardMaterial3D.new()
			sel_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			sel_mat.albedo_color = Color(0.84, 0.95, 1.0, 0.78)
			sel_mat.roughness = 0.10
			sel_mat.metallic = 0.12
			sel_mat.rim_enabled = true
			sel_mat.rim = 0.75
			sel_mat.emission_enabled = false
			for xi: int in range(16):
				var xa := float(xi) * 2.39996
				var xr := 6.5 + float(xi % 5) * 6.8
				var xx := cos(xa) * xr * 0.95
				var xz := 4.0 + sin(xa) * xr
				var xy := float(sampler.call("terrain_h", xx, xz))
				var beam_len := 10.5 + float(xi % 4) * 1.8 # Up to 15.9 m cris-crossing Naica beams at 0.75 g!
				var tilt_dir := Vector3(cos(xa + 1.55) * 0.82, 0.72, sin(xa + 1.55) * 0.82).normalized()
				var st_s := SurfaceTool.new()
				st_s.begin(Mesh.PRIMITIVE_TRIANGLES)
				OrganicLoft.append_tube_to_st(
					st_s,
					[Vector3(0, -1.0, 0), tilt_dir * (beam_len * 0.5), tilt_dir * beam_len],
					[0.92, 0.78, 0.18],
					[Color(0.75, 0.88, 0.94), Color(0.92, 0.97, 1.0), Color(0.98, 0.99, 1.0)],
					6, 1
				)
				st_s.generate_tangents()
				var smi_b := MeshInstance3D.new()
				smi_b.name = "FloodedNaicaSeleniteBeam_%d" % xi
				smi_b.mesh = st_s.commit()
				smi_b.material_override = sel_mat
				smi_b.position = Vector3(xx, xy, xz)
				root.add_child(smi_b)
				counts["landforms"] = int(counts["landforms"]) + 1
			# Carved Hykkousoi non-ASCII `KScript` phreatic way-marker stele (`0` English Label3Ds!)
			var st_y := float(sampler.call("terrain_h", -6.0, -24.0))
			var stele_m := OrganicLoft.build_bevelled_rock_mesh(Vector3(0.85, 2.8, 0.42), 0.04, marble_mat, 881)
			var stele_mi := MeshInstance3D.new()
			stele_mi.name = "HykkousoiPhreaticWayStele"
			stele_mi.mesh = stele_m
			stele_mi.position = Vector3(-6.0, st_y - 0.2, -24.0)
			root.add_child(stele_mi)
			var plaque_bm := BoxMesh.new()
			plaque_bm.size = Vector3(0.76, 0.42, 0.05)
			var plaque := MeshInstance3D.new()
			plaque.name = "HykkousoiScriptInscribedPlaque"
			plaque.mesh = plaque_bm
			plaque.material_override = KScript.vothic_plaque_mat("Amfitriton", "marble")
			plaque.position = Vector3(0.0, 1.65, 0.42)
			stele_mi.add_child(plaque)
			counts["structures"] = int(counts["structures"]) + 1
			_add_spotlight(root, Vector3(-10.0, st_y + 6.5, -34.0), Vector3(0.22, 0.10, 0.97), Color(0.78, 0.95, 1.0), 24.0, 165.0, 56.0)
			if spawn_trade_good(root, "kautoa_shell_money_pearl_chest.glb", Vector3(-4.0, st_y + 0.05, -22.0), 0.3, 1.45) != null:
				counts["trade_goods"] = int(counts["trade_goods"]) + 1
			add_hz.call("naica_55c_thermal_sump", Vector3(0.0, -14.0, 28.0), {"kind": "heat", "danger": 0.72, "dose": 1.1, "shape": {"type": "cyl", "r": 46.0, "h": 28.0}, "look": false})

		"galvanic_maar":
			# Ferric pH 2.1 Electrolyte Maar: Giant 6-11 m Native-Copper & Magnetite Cathode Dendrite Pillars + CO2 Patera Vents!
			var sm_gm := add_chemocline_sheet(root, -46.0, 0, Color(0.72, 0.36, 0.14), Color(0.38, 0.14, 0.06), 1.2, 0.78)
			chemocline_mats.append(sm_gm)
			for di: int in range(10):
				var da := float(di) * 2.39996
				var dr := 8.5 + float(di) * 5.8
				var dx := cos(da) * dr
				var dz := sin(da) * dr
				var dy := float(sampler.call("terrain_h", dx, dz))
				var dh := 6.8 + float(di % 3) * 2.4
				var st_d := SurfaceTool.new()
				st_d.begin(Mesh.PRIMITIVE_TRIANGLES)
				OrganicLoft.append_tube_to_st(
					st_d,
					[Vector3(0, -0.6, 0), Vector3(0, dh * 0.5, 0), Vector3(0, dh, 0)],
					[0.95, 0.58, 0.18],
					[Color(0.22, 0.18, 0.18), Color(0.88, 0.48, 0.22), Color(0.28, 0.76, 0.58)],
					10, 2
				)
				for fk: int in range(11):
					var fa := float(fk) * 2.39996 + float(di) * 0.5
					var fy := dh * (0.20 + 0.072 * float(fk))
					var fd := Vector3(cos(fa), 0.68, sin(fa)).normalized()
					var b_tip := fd * (3.1 - 0.12 * float(fk)) + Vector3(0, fy, 0)
					OrganicLoft.append_tube_to_st(st_d, [Vector3(0, fy, 0), b_tip], [0.36, 0.09], [Color(0.88, 0.48, 0.22), Color(0.28, 0.76, 0.58)], 7, 1)
					# Secondary dendritic crystal spurs!
					var sd_dir := Vector3(cos(fa + 0.8), 0.88, sin(fa + 0.8)).normalized()
					var mid_b := Vector3(0, fy, 0).lerp(b_tip, 0.55)
					OrganicLoft.append_tube_to_st(st_d, [mid_b, mid_b + sd_dir * 1.35], [0.18, 0.05], [Color(0.88, 0.52, 0.24), Color(0.36, 0.84, 0.64)], 6, 1)
				st_d.generate_tangents()
				var dmi2 := MeshInstance3D.new()
				dmi2.name = "GalvanicCopperCathodePillar_%d" % di
				dmi2.mesh = st_d.commit()
				dmi2.material_override = mats["copper_dend"]
				dmi2.position = Vector3(dx, dy, dz)
				root.add_child(dmi2)
				counts["landforms"] = int(counts["landforms"]) + 1
			var gm_bell_y := float(sampler.call("terrain_h", -14.0, -18.0)) + 5.5
			build_paktong_diving_bell(root, Vector3(-14.0, gm_bell_y, -18.0), 0.0, mats, air_pockets)
			counts["structures"] = int(counts["structures"]) + 1
			counts["air_pockets"] = air_pockets.size()
			if spawn_trade_good(root, "copper_ingot_oxhide_stack.glb", Vector3(-14.0, float(sampler.call("terrain_h", -14.0, -18.0)) + 0.05, -18.0), 0.6, 1.5) != null:
				counts["trade_goods"] = int(counts["trade_goods"]) + 1
			add_hz.call("galvanic_electrolyte_acid", Vector3(0.0, -35.0, 0.0), {"kind": "acid", "danger": 0.85, "dose": 1.3, "shape": {"type": "cyl", "r": 160.0, "h": 75.0}, "look": false})

		"outlands_subglacial":
			# +6,116 m Subglacial Blue-Ice Cathedral: 35 m Translucent Sapphire Glacier Ceiling + 9 Full-Span Frost Brinicles!
			var sg_center_bed := float(sampler.call("terrain_h", 0.0, 0.0))
			var ice_ceil_y := sg_center_bed + 22.0
			var sm_ice := add_chemocline_sheet(root, ice_ceil_y, 2, Color(0.36, 0.78, 0.96), Color(0.08, 0.30, 0.52), 2.8, 0.95)
			chemocline_mats.append(sm_ice)
			var brin_mat := StandardMaterial3D.new()
			brin_mat.albedo_color = Color(0.74, 0.92, 0.99, 1.0)
			brin_mat.roughness = 0.22
			brin_mat.metallic = 0.08
			brin_mat.rim_enabled = true
			brin_mat.rim = 0.78
			brin_mat.vertex_color_use_as_albedo = true
			brin_mat.emission_enabled = false
			var brin_sites := [
				Vector2(-12.0, -6.0), Vector2(14.0, -10.0), Vector2(-22.0, 12.0),
				Vector2(22.0, 8.0), Vector2(-6.0, -20.0), Vector2(8.0, 26.0),
				Vector2(-30.0, -16.0), Vector2(28.0, -20.0), Vector2(0.0, 4.0),
			]
			for bi3: int in range(brin_sites.size()):
				var bxz: Vector2 = brin_sites[bi3]
				var bed_y := float(sampler.call("terrain_h", bxz.x, bxz.y))
				var touch_bed := (bi3 % 2 == 0)
				var top_y_b := ice_ceil_y + 1.2
				var bot_y := (bed_y - 0.3) if touch_bed else lerpf(top_y_b, bed_y, 0.72)
				var st_b := SurfaceTool.new()
				st_b.begin(Mesh.PRIMITIVE_TRIANGLES)
				OrganicLoft.append_tube_to_st(
					st_b,
					[Vector3(0, top_y_b, 0), Vector3(0.35, lerpf(top_y_b, bot_y, 0.5), -0.25), Vector3(0, bot_y, 0)],
					[2.2, 0.88, 0.52 if touch_bed else 0.14],
					[Color(0.55, 0.84, 0.96), Color(0.82, 0.95, 1.0), Color(0.92, 0.98, 1.0)],
					12, 2
				)
				if touch_bed:
					# Frozen benthic star-ice apron spreading across the seabed around the brinicle foot!
					OrganicLoft._append_organic_spheroid(st_b, Vector3(0, bed_y + 0.12, 0), 3.6, 0.26, Color(0.72, 0.90, 0.98), Color(0.94, 0.98, 1.0), 14, 5, 920 + bi3)
				st_b.generate_tangents()
				var bmi4 := MeshInstance3D.new()
				bmi4.name = "SubglacialFrostBrinicle_%d" % bi3
				bmi4.mesh = st_b.commit()
				bmi4.material_override = brin_mat
				bmi4.position = Vector3(bxz.x, 0.0, bxz.y)
				root.add_child(bmi4)
				counts["landforms"] = int(counts["landforms"]) + 1
				add_hz.call("brinicle_freeze_%d" % bi3, Vector3(bxz.x, 0.5 * (top_y_b + bot_y), bxz.y), {"kind": "cold", "danger": 0.88, "dose": 1.5, "shape": {"type": "cyl", "r": 3.8, "h": maxf(4.0, top_y_b - bot_y)}, "look": false})
			# Warm subglacial volcanic oasis mound at `(0, 18)`
			var oas_y := float(sampler.call("terrain_h", 0.0, 18.0))
			_make_plume_particles(root, Vector3(0.0, oas_y + 0.4, 18.0), Color(0.76, 0.94, 0.96, 0.58), Color(0.56, 0.82, 0.90, 0.22), 34, 5.0, 2.8, 0.9, 3.0)
			var sub_ic := float(sampler.call("terrain_h", 16.0, -14.0)) + 7.5
			build_dalab_bathysphere(root, Vector3(16.0, sub_ic, -14.0), -0.52, mats, air_pockets)
			counts["structures"] = int(counts["structures"]) + 1
			counts["air_pockets"] = air_pockets.size()
			_add_spotlight(root, Vector3(-18.0, sub_ic + 1.5, -24.0), Vector3(0.38, 0.16, 0.91), Color(0.88, 0.96, 1.0), 22.0, 165.0, 54.0)
			if spawn_trade_good(root, "frost_coral_brine_carboy.glb", Vector3(-6.0, oas_y + 0.05, 18.0), 0.5, 1.55) != null:
				counts["trade_goods"] = int(counts["trade_goods"]) + 1

	return counts
